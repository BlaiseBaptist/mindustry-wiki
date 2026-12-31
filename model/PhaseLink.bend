import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./PhaseEnd.bend as En

# What a linked phase conveyor that holds one kind of ore does in an update
# (B.phase_go), for every plant: nothing on the tick it waits, and on the
# other it sends an item over the link, or its end refuses.

def links(now: Bool, o: En.Ore, n: Nat, take: M.Item, turn: Nat, +count: Nat, +parts: +List<B.Part>, +t: B.Tick, me: Nat, to: Nat, dir: Game.Rot, w: B.Work) -> B.Moved:
  match o:
    case En.Coal{}:
      B.phase_go(now, count, take, 0n, n, 0n, turn, parts, t, me, to, dir, w)
    case En.Sand{}:
      B.phase_go(now, count, take, n, 0n, 0n, turn, parts, t, me, to, dir, w)

def door(+parts: +List<B.Part>, +me: Nat, +to: Nat, +dir: Game.Rot, +o: En.Ore) -> +List<Mo.Door>:
  Mo.outs(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.linked(me), En.item(o))

def Sends(+o: En.Ore, +n: Nat, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +r: B.Moved) -> Type:
  &tk:M.Item -> (
    ({r == B.Moved{En.stock(o, n, tk, turn, count, True{}), w} : B.Moved} & ({n == 0n : Nat} | {Mo.any(door(parts, me, to, dir, o), B.cells_of(w), En.item(o)) == False{} : Bool})) |
      (&k:Nat -> &v:B.Work -> ({n == 1n+k : Nat} & ({r == B.Moved{En.stock(o, k, tk, turn, count, True{}), v} : B.Moved} &
        Mo.Landing(parts, t, En.item(o), door(parts, me, to, dir, o), w, v)))))

def back(got: Maybe<&2, B.Work>, o: En.Ore, k: Nat, tk: M.Item, turn: Nat, count: Nat, w: B.Work) -> B.Moved:
  match o:
    case En.Coal{}:
      B.phase_back(got, M.Coal{}, 0n, k, 0n, tk, turn, count, w)
    case En.Sand{}:
      B.phase_back(got, M.Sand{}, k, 0n, 0n, tk, turn, count, w)

def back_none(o: En.Ore, +k: Nat, +tk: M.Item, +turn: Nat, +count: Nat, +w: B.Work) ->
    {back(None{}, o, k, tk, turn, count, w) == B.Moved{En.stock(o, 1n+k, tk, turn, count, True{}), w} : B.Moved}:
  match o:
    case En.Coal{}:
      {==}
    case En.Sand{}:
      {==}

def back_some(o: En.Ore, +v: B.Work, +k: Nat, +tk: M.Item, +turn: Nat, +count: Nat, +w: B.Work) ->
    {back(Some{v}, o, k, tk, turn, count, w) == B.Moved{En.stock(o, k, tk, turn, count, True{}), v} : B.Moved}:
  match o:
    case En.Coal{}:
      {==}
    case En.Sand{}:
      {==}

def back_is(+got: Maybe<&2, B.Work>, +o: En.Ore, +k: Nat, +tk: M.Item, +turn: Nat, +count: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work,
  g: Mo.Given(parts, t, En.item(o), door(parts, me, to, dir, o), w, got)) -> Sends(o, 1n+k, count, turn, parts, t, me, to, dir, w, back(got, o, k, tk, turn, count, w)):
  match g:
    case Inl{x}:
      (none, no) = x
      %Equal.sym(Maybe<&2, B.Work>, got, None{}, none) : Sends(o, 1n+k, count, turn, parts, t, me, to, dir, w, back(_, o, k, tk, turn, count, w))
      (tk, Inl{(back_none(o, k, tk, turn, count, w), Inr{no})})
    case Inr{x}:
      (+v, y) = x
      (some, l) = y
      %Equal.sym(Maybe<&2, B.Work>, got, Some{v}, some) : Sends(o, 1n+k, count, turn, parts, t, me, to, dir, w, back(_, o, k, tk, turn, count, w))
      (tk, Inr{(k, (v, ({==}, (back_some(o, v, k, tk, turn, count, w), l))))})

def after(tk: M.Item) -> M.Item:
  match tk:
    case M.Sand{}:
      M.Sand{}
    case M.Coal{}:
      M.Coal{}
    case M.Silicon{}:
      M.Silicon{}

# The item taken next, once the ore was taken.
def past(o: En.Ore) -> M.Item:
  match o:
    case En.Coal{}:
      M.Silicon{}
    case En.Sand{}:
      M.Coal{}

def go_none(o: En.Ore, take: M.Item, +turn: Nat, +count: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) ->
    {links(True{}, o, 0n, take, turn, count, parts, t, me, to, dir, w) == B.Moved{En.stock(o, 0n, after(take), turn, Nat.sub(count, 2n), True{}), w} : B.Moved}:
  match o take:
    case En.Coal{} M.Sand{}:
      {==}
    case En.Coal{} M.Coal{}:
      {==}
    case En.Coal{} M.Silicon{}:
      {==}
    case En.Sand{} M.Sand{}:
      {==}
    case En.Sand{} M.Coal{}:
      {==}
    case En.Sand{} M.Silicon{}:
      {==}

def go_some(o: En.Ore, take: M.Item, +k: Nat, +turn: Nat, +count: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) ->
    {links(True{}, o, 1n+k, take, turn, count, parts, t, me, to, dir, w) ==
      back(B.give(parts, t, Some{to}, dir, B.linked(me), En.item(o), w), o, k, past(o), turn, Nat.sub(count, 2n), w) : B.Moved}:
  match o take:
    case En.Coal{} M.Sand{}:
      {==}
    case En.Coal{} M.Coal{}:
      {==}
    case En.Coal{} M.Silicon{}:
      {==}
    case En.Sand{} M.Sand{}:
      {==}
    case En.Sand{} M.Coal{}:
      {==}
    case En.Sand{} M.Silicon{}:
      {==}

def waits(o: En.Ore, +n: Nat, +take: M.Item, +turn: Nat, +count: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work) ->
    {links(False{}, o, n, take, turn, count, parts, t, me, to, dir, w) == B.Moved{En.stock(o, n, take, turn, count, True{}), w} : B.Moved}:
  match o:
    case En.Coal{}:
      {==}
    case En.Sand{}:
      {==}

law sends_is:
  for +o: En.Ore
  for n: Nat
  for +take: M.Item
  for +turn: Nat
  for +count: Nat
  for +parts: +List<B.Part>
  for +t: B.Tick
  for +me: Nat
  for +to: Nat
  for +dir: Game.Rot
  for +w: B.Work
  for +v: Mo.Valves(parts, B.cells_of(w))
  Sends(o, n, Nat.sub(count, 2n), turn, parts, t, me, to, dir, w, links(True{}, o, n, take, turn, count, parts, t, me, to, dir, w))

def sends_is(o, n, take, turn, count, parts, t, me, to, dir, w, v):
  match n:
    case 0n:
      (after(take), Inl{(go_none(o, take, turn, count, parts, t, me, to, dir, w), Inl{{==}})})
    case 1n++k:
      %Equal.sym(B.Moved, links(True{}, o, 1n+k, take, turn, count, parts, t, me, to, dir, w),
          back(B.give(parts, t, Some{to}, dir, B.linked(me), En.item(o), w), o, k, past(o), turn, Nat.sub(count, 2n), w),
          go_some(o, take, k, turn, count, parts, t, me, to, dir, w)) : Sends(o, 1n+k, Nat.sub(count, 2n), turn, parts, t, me, to, dir, w, _)
      back_is(B.give(parts, t, Some{to}, dir, B.linked(me), En.item(o), w), o, k, past(o), turn, Nat.sub(count, 2n), parts, t, me, to, dir, w,
        Mo.give_is(parts, t, Some{to}, dir, B.linked(me), En.item(o), w, v))
