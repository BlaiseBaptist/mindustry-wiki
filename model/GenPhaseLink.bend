import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./GenMoves.bend as Mo
import ./GenPhaseEnd.bend as En

# What a linked phase conveyor that holds one kind of item does in an update (GenBlocks.phase_go),
# for any recipe and every plant: nothing on the tick it waits, and on the other it sends an item
# over the link, or its end refuses. Written from PhaseLink.bend by explore/genphase/ends.py.

# ---- Which item it takes next ----

def next_none(m: Nat, +k: Nat, +start: Nat, +late: Bool) -> {G.next_held(G.zeros0(m), k, start, late) == None{} : Maybe<&2, Nat>}:
  match m:
    case 0n:
      {==}
    case 1n+p:
      next_none(p, 1n+k, start, late)

def next_empty(i: Nat, +more: Nat, +k: Nat, +start: Nat, +late: Bool) -> {G.next_held(En.row(i, 0n, more), k, start, late) == None{} : Maybe<&2, Nat>}:
  match i:
    case 0n:
      next_none(more, 1n+k, start, late)
    case 1n+j:
      next_empty(j, more, 1n+k, start, late)

def when(b: Bool, i: Nat) -> Maybe<&2, Nat>:
  match b:
    case True{}:
      Some{i}
    case False{}:
      None{}

def held_when(b: Bool, +k: Nat, -rest: Unit -> Maybe<&2, Nat>, e: {rest(Unit{}) == None{} : Maybe<&2, Nat>}) -> {G.held_or(b, k, rest) == when(b, k) : Maybe<&2, Nat>}:
  match b:
    case True{}:
      {==}
    case False{}:
      e

def next_full(i: Nat, +n: Nat, +more: Nat, +k: Nat, +start: Nat, +late: Bool) ->
    {G.next_held(En.row(i, 1n+n, more), k, start, late) == when(Bool.not(Bool.xor(Nat.is_le(start, Nat.add(k, i)), late)), Nat.add(k, i)) : Maybe<&2, Nat>}:
  match i:
    case 0n:
      %Equal.sym(Nat, Nat.add(k, 0n), k, A.add_zero(k)) : {G.next_held(En.row(0n, 1n+n, more), k, start, late) == when(Bool.not(Bool.xor(Nat.is_le(start, _), late)), _) : Maybe<&2, Nat>}
      held_when(Bool.not(Bool.xor(Nat.is_le(start, k), late)), k, u => G.next_held(G.zeros0(more), 1n+k, start, late), next_none(more, 1n+k, start, late))
    case 1n++j:
      %Equal.sym(Nat, Nat.add(k, 1n+j), 1n+Nat.add(k, j), A.add_succ(k, j)) :
        {G.next_held(En.row(j, 1n+n, more), 1n+k, start, late) == when(Bool.not(Bool.xor(Nat.is_le(start, _), late)), _) : Maybe<&2, Nat>}
      next_full(j, n, more, 1n+k, start, late)

def one_of(b: Bool, +i: Nat, +xs: +List<Nat>, +take: Nat, e: {G.next_held(xs, 0n, take, False{}) == when(Bool.not(Bool.xor(b, False{})), i) : Maybe<&2, Nat>}) ->
    {G.or_before(when(Bool.not(Bool.xor(b, True{})), i), xs, take) == Some{i} : Maybe<&2, Nat>}:
  match b:
    case True{}:
      {==}
    case False{}:
      e

def length_none(m: Nat) -> {List.length(&2, Nat, G.zeros0(m)) == m : Nat}:
  match m:
    case 0n:
      {==}
    case 1n+p:
      Equal.cong(Nat, Nat, x => 1n+x, List.length(&2, Nat, G.zeros0(p)), p, length_none(p))

def length_row(i: Nat, +n: Nat, +more: Nat) -> {List.length(&2, Nat, En.row(i, n, more)) == Nat.add(i, 1n+more) : Nat}:
  match i:
    case 0n:
      Equal.cong(Nat, Nat, x => 1n+x, List.length(&2, Nat, G.zeros0(more)), more, length_none(more))
    case 1n+j:
      Equal.cong(Nat, Nat, x => 1n+x, List.length(&2, Nat, En.row(j, n, more)), Nat.add(j, 1n+more), length_row(j, n, more))

# The item taken next, once this one was taken.
def past(o: En.Ore) -> Nat:
  match o:
    case En.Ore{+at, more}:
      G.wrapped(at, Nat.add(at, 1n+more))

def takes_none(o: En.Ore, +take: Nat) -> {G.take_next(take, En.held(o, 0n)) == G.Taken{None{}, En.held(o, 0n), take} : G.Taken}:
  match o:
    case En.Ore{+at, +more}:
      +xs = {En.row(at, 0n, more) : +List<Nat>}
      %Equal.sym(Maybe<&2, Nat>, G.next_held(xs, 0n, take, True{}), None{}, next_empty(at, more, 0n, take, True{})) :
        {G.taken_at(G.or_before(_, xs, take), xs, take) == G.Taken{None{}, xs, take} : G.Taken}
      %Equal.sym(Maybe<&2, Nat>, G.next_held(xs, 0n, take, False{}), None{}, next_empty(at, more, 0n, take, False{})) :
        {G.taken_at(_, xs, take) == G.Taken{None{}, xs, take} : G.Taken}
      {==}

def takes_some(o: En.Ore, +k: Nat, +take: Nat) -> {G.take_next(take, En.held(o, 1n+k)) == G.Taken{Some{En.item(o)}, En.held(o, k), past(o)} : G.Taken}:
  match o:
    case En.Ore{+at, +more}:
      +xs = {En.row(at, 1n+k, more) : +List<Nat>}
      +end = {G.Taken{Some{at}, En.row(at, k, more), G.wrapped(at, Nat.add(at, 1n+more))} : G.Taken}
      %Equal.sym(Maybe<&2, Nat>, G.next_held(xs, 0n, take, True{}), when(Bool.not(Bool.xor(Nat.is_le(take, at), True{})), at), next_full(at, k, more, 0n, take, True{})) :
        {G.taken_at(G.or_before(_, xs, take), xs, take) == end : G.Taken}
      %Equal.sym(Maybe<&2, Nat>, G.or_before(when(Bool.not(Bool.xor(Nat.is_le(take, at), True{})), at), xs, take), Some{at},
          one_of(Nat.is_le(take, at), at, xs, take, next_full(at, k, more, 0n, take, False{}))) :
        {G.taken_at(_, xs, take) == end : G.Taken}
      %Equal.sym(+List<Nat>, G.less_at(xs, at), En.row(at, k, more), En.row_less(at, k, more)) : {G.Taken{Some{at}, _, G.wrapped(at, List.length(&2, Nat, xs))} == end : G.Taken}
      %Equal.sym(Nat, List.length(&2, Nat, xs), Nat.add(at, 1n+more), length_row(at, 1n+k, more)) : {G.Taken{Some{at}, En.row(at, k, more), G.wrapped(at, _)} == end : G.Taken}
      {==}

# ---- The update ----

def links(now: Bool, o: En.Ore, n: Nat, take: Nat, turn: Nat, +count: Nat, +parts: +List<G.Part>, +t: B.Tick, me: Nat, to: Nat, dir: Game.Rot, w: G.Work) -> G.Moved:
  G.phase_go(now, count, take, En.held(o, n), turn, parts, t, me, to, dir, w)

def door(+parts: +List<G.Part>, +me: Nat, +to: Nat, +dir: Game.Rot, +o: En.Ore) -> +List<Mo.Door>:
  Mo.outs(3n, parts, Some{to}, G.part_at(parts, Some{to}), dir, B.linked(me), En.item(o))

def Sends(+o: En.Ore, +n: Nat, +count: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +r: G.Moved) -> Type:
  &tk:Nat -> (
    ({r == G.Moved{En.stock(o, n, tk, turn, count, True{}), w} : G.Moved} & ({n == 0n : Nat} | {Mo.any(door(parts, me, to, dir, o), G.cells_of(w), En.item(o)) == False{} : Bool})) |
      (&k:Nat -> &v:G.Work -> ({n == 1n+k : Nat} & ({r == G.Moved{En.stock(o, k, tk, turn, count, True{}), v} : G.Moved} &
        Mo.Landing(parts, t, En.item(o), door(parts, me, to, dir, o), w, v)))))

def back(got: Maybe<&2, G.Work>, +o: En.Ore, k: Nat, tk: Nat, turn: Nat, count: Nat, w: G.Work) -> G.Moved:
  G.phase_back(got, En.item(o), En.held(o, k), tk, turn, count, w)

def back_none(+o: En.Ore, +k: Nat, +tk: Nat, +turn: Nat, +count: Nat, +w: G.Work) ->
    {back(None{}, o, k, tk, turn, count, w) == G.Moved{En.stock(o, 1n+k, tk, turn, count, True{}), w} : G.Moved}:
  Equal.cong(+List<Nat>, G.Moved, x => G.Moved{G.Stock{x, tk, turn, Nil{}, count, True{}}, w}, G.more_at(En.held(o, k), En.item(o)), En.held(o, 1n+k), En.held_more(o, k))

def back_some(+o: En.Ore, +v: G.Work, +k: Nat, +tk: Nat, +turn: Nat, +count: Nat, +w: G.Work) ->
    {back(Some{v}, o, k, tk, turn, count, w) == G.Moved{En.stock(o, k, tk, turn, count, True{}), v} : G.Moved}:
  {==}

def back_is(+got: Maybe<&2, G.Work>, +o: En.Ore, +k: Nat, +tk: Nat, +turn: Nat, +count: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work,
  g: Mo.Given(parts, t, En.item(o), door(parts, me, to, dir, o), w, got)) -> Sends(o, 1n+k, count, turn, parts, t, me, to, dir, w, back(got, o, k, tk, turn, count, w)):
  match g:
    case Inl{x}:
      (none, no) = x
      %Equal.sym(Maybe<&2, G.Work>, got, None{}, none) : Sends(o, 1n+k, count, turn, parts, t, me, to, dir, w, back(_, o, k, tk, turn, count, w))
      (tk, Inl{(back_none(o, k, tk, turn, count, w), Inr{no})})
    case Inr{x}:
      (+v, y) = x
      (some, l) = y
      %Equal.sym(Maybe<&2, G.Work>, got, Some{v}, some) : Sends(o, 1n+k, count, turn, parts, t, me, to, dir, w, back(_, o, k, tk, turn, count, w))
      (tk, Inr{(k, (v, ({==}, (back_some(o, v, k, tk, turn, count, w), l))))})

def go_none(+o: En.Ore, +take: Nat, +turn: Nat, +count: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work) ->
    {links(True{}, o, 0n, take, turn, count, parts, t, me, to, dir, w) == G.Moved{En.stock(o, 0n, take, turn, Nat.sub(count, 2n), True{}), w} : G.Moved}:
  %Equal.sym(G.Taken, G.take_next(take, En.held(o, 0n)), G.Taken{None{}, En.held(o, 0n), take}, takes_none(o, take)) :
    {G.phase_sent(_, Nat.sub(count, 2n), turn, parts, t, me, to, dir, w) == G.Moved{En.stock(o, 0n, take, turn, Nat.sub(count, 2n), True{}), w} : G.Moved}
  {==}

def go_some(+o: En.Ore, +take: Nat, +k: Nat, +turn: Nat, +count: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work) ->
    {links(True{}, o, 1n+k, take, turn, count, parts, t, me, to, dir, w) ==
      back(G.give(parts, t, Some{to}, dir, B.linked(me), En.item(o), w), o, k, past(o), turn, Nat.sub(count, 2n), w) : G.Moved}:
  %Equal.sym(G.Taken, G.take_next(take, En.held(o, 1n+k)), G.Taken{Some{En.item(o)}, En.held(o, k), past(o)}, takes_some(o, k, take)) :
    {G.phase_sent(_, Nat.sub(count, 2n), turn, parts, t, me, to, dir, w) ==
      back(G.give(parts, t, Some{to}, dir, B.linked(me), En.item(o), w), o, k, past(o), turn, Nat.sub(count, 2n), w) : G.Moved}
  {==}

def waits(+o: En.Ore, +n: Nat, +take: Nat, +turn: Nat, +count: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work) ->
    {links(False{}, o, n, take, turn, count, parts, t, me, to, dir, w) == G.Moved{En.stock(o, n, take, turn, count, True{}), w} : G.Moved}:
  {==}

law sends_is:
  for +o: En.Ore
  for n: Nat
  for +take: Nat
  for +turn: Nat
  for +count: Nat
  for +parts: +List<G.Part>
  for +t: B.Tick
  for +me: Nat
  for +to: Nat
  for +dir: Game.Rot
  for +w: G.Work
  for +v: Mo.Valves(parts, G.cells_of(w))
  Sends(o, n, Nat.sub(count, 2n), turn, parts, t, me, to, dir, w, links(True{}, o, n, take, turn, count, parts, t, me, to, dir, w))

def sends_is(o, n, take, turn, count, parts, t, me, to, dir, w, v):
  match n:
    case 0n:
      (take, Inl{(go_none(o, take, turn, count, parts, t, me, to, dir, w), Inl{{==}})})
    case 1n++k:
      %Equal.sym(G.Moved, links(True{}, o, 1n+k, take, turn, count, parts, t, me, to, dir, w),
          back(G.give(parts, t, Some{to}, dir, B.linked(me), En.item(o), w), o, k, past(o), turn, Nat.sub(count, 2n), w),
          go_some(o, take, k, turn, count, parts, t, me, to, dir, w)) : Sends(o, 1n+k, Nat.sub(count, 2n), turn, parts, t, me, to, dir, w, _)
      back_is(G.give(parts, t, Some{to}, dir, B.linked(me), En.item(o), w), o, k, past(o), turn, Nat.sub(count, 2n), parts, t, me, to, dir, w,
        Mo.give_is(parts, t, Some{to}, dir, B.linked(me), En.item(o), w, v))
