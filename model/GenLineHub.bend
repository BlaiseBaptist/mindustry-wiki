import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenMoves.bend as Mo
import ./Machine.bend as M

# What a router with an item does in its update, for every print: GenBlocks.hub over GenMoves. gate: False, so it didn't get
# the item through an overflow gate.

def kept(+item: Nat, +from: Nat, +age: Nat, +turns: +List<Nat>, +w: G.Work) -> G.Moved:
  G.Moved{G.Held{Some{item}, from, False{}, age, turns}, w}

def slow_way(+parts: +List<G.Part>, y: B.Way) -> Bool:
  match y:
    case B.Way{+to, dir}:
      G.slow(List.get(&2, G.Part, parts, to))

# Nobody takes the item; or it waits for its eighth tick since a router or gate is to have it; or it lands beyond a neighbour.
def Went(+near: +List<B.Way>, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +item: Nat, +from: Nat, +age: Nat, +turns: +List<Nat>, +w: G.Work, +r: G.Moved) -> Type:
  ({r == kept(item, from, age, turns, w) : G.Moved} & Mo.Nobody(near, parts, G.cells_of(w), B.plain(me), item)) |
    (({r == kept(item, from, age, turns, w) : G.Moved} & ({Nat.is_le(8n, age) == False{} : Bool} & (&y:B.Way -> (Mo.Near(y, near) & {slow_way(parts, y) == True{} : Bool})))) |
      (&k:Nat -> &v:G.Work -> &y:B.Way -> ({r == G.Moved{G.emptied(item, k, turns), v} : G.Moved} &
        (Mo.Near(y, near) & Mo.Landing(parts, t, item, Mo.beyond(parts, B.plain(me), item, y), w, v)))))

def both_false(a: Bool, b: Bool, h: {(a || Bool.not(b)) == False{} : Bool}) -> {a == False{} : Bool} & {b == True{} : Bool}:
  match a b:
    case True{} b:
      Empty.absurd({True{} == False{} : Bool} & {b == True{} : Bool}, A.true_false(h))
    case False{} True{}:
      ({==}, {==})
    case False{} False{}:
      Empty.absurd({False{} == False{} : Bool} & {False{} == True{} : Bool}, A.true_false(h))

def waits(+near: +List<B.Way>, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +item: Nat, +from: Nat, +age: Nat, +turns: +List<Nat>, +w: G.Work, +to: Nat, +dir: Game.Rot,
  n: Mo.Near(B.Way{to, dir}, near), h: {Nat.is_le(8n, age) == False{} : Bool} & {slow_way(parts, B.Way{to, dir}) == True{} : Bool}) ->
    Went(near, parts, t, me, item, from, age, turns, w, kept(item, from, age, turns, w)):
  (a, s) = h
  Inr{Inl{({==}, (a, (B.Way{to, dir}, (n, s))))}}

def send_is(go: Bool, +near: +List<B.Way>, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +item: Nat, +from: Nat, +age: Nat, +turns: +List<Nat>, +w: G.Work,
  +j: Nat, +to: Nat, +dir: Game.Rot, +ok: Mo.Valves(parts, G.cells_of(w)), +yes: {Mo.would(parts, G.cells_of(w), B.plain(me), item, B.Way{to, dir}) == True{} : Bool},
  n: Mo.Near(B.Way{to, dir}, near), +is0: {(Nat.is_le(8n, age) || Bool.not(G.slow(List.get(&2, G.Part, parts, to)))) == go : Bool}) ->
    Went(near, parts, t, me, item, from, age, turns, w, G.hub_send(go, parts, t, me, item, from, False{}, age, turns, j, to, dir, w)):
  match go:
    case True{}:
      Inr{Inr{(1n+j, (G.hand(3n, parts, t, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, B.plain(me), item, w),
        (B.Way{to, dir}, ({==}, (n,
          Mo.hand_is(3n, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, G.cells_of(w), to), w, parts, t, Some{to}, dir, B.plain(me), item, ok, {==}, {==}, yes))))))}}
    case False{}:
      waits(near, parts, t, me, item, from, age, turns, w, to, dir, n, both_false(Nat.is_le(8n, age), G.slow(List.get(&2, G.Part, parts, to)), is0))

def go_is(got: Maybe<&2, G.Found>, +near: +List<B.Way>, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +item: Nat, +from: Nat, +age: Nat, +turns: +List<Nat>, +w: G.Work,
  +ok: Mo.Valves(parts, G.cells_of(w)), s: Mo.Scan(near, parts, G.cells_of(w), B.plain(me), item, got)) ->
    Went(near, parts, t, me, item, from, age, turns, w, G.hub_go(got, parts, t, me, item, from, False{}, age, turns, w)):
  match got:
    case None{}:
      Inl{({==}, s)}
    case Some{G.Found{+j, +to, +dir, +i}}:
      (q, r) = s
      (yes, n) = r
      send_is(Nat.is_le(8n, age) || Bool.not(G.slow(List.get(&2, G.Part, parts, to))), near, parts, t, me, item, from, age, turns, w, j, to, dir, ok, yes, n, {==})

law hub_is:
  for +near: +List<B.Way>
  for +parts: +List<G.Part>
  for +t: B.Tick
  for +me: Nat
  for +item: Nat
  for +from: Nat
  for +age: Nat
  for +turns: +List<Nat>
  for +w: G.Work
  for +ok: Mo.Valves(parts, G.cells_of(w))
  Went(near, parts, t, me, item, from, Nat.min(8n, 1n+age), turns, w, G.hub(Some{item}, from, False{}, age, turns, parts, t, me, near, w))

def hub_is(near, parts, t, me, item, from, age, turns, w, ok):
  go_is(G.scan(near, G.nth0(turns, item), parts, G.cells_of(w), B.plain(me), G.only(item, None{})), near, parts, t, me, item, from, Nat.min(8n, 1n+age), turns, w, ok,
    Mo.scan_is(near, G.nth0(turns, item), parts, G.cells_of(w), B.plain(me), item))

# Without a router or gate beside it, it never waits for its age.
def Fast(+parts: +List<G.Part>, near: +List<B.Way>) -> Data:
  match near:
    case Nil{}:
      Unit
    case Con{+y, r}:
      M.Both({slow_way(parts, y) == False{} : Bool}, Fast(parts, r))

def fast_at(+parts: +List<G.Part>, near: +List<B.Way>, +y: B.Way, +h: Fast(parts, near), i: Mo.Near(y, near)) -> {slow_way(parts, y) == False{} : Bool}:
  match near i:
    case Nil{} i:
      Empty.absurd({slow_way(parts, y) == False{} : Bool}, i)
    case Con{+x, +r} Inl{q}:
      %q : {slow_way(parts, _) == False{} : Bool}
      M.fst({slow_way(parts, x) == False{} : Bool}, Fast(parts, r), h)
    case Con{+x, +r} Inr{j}:
      fast_at(parts, r, y, M.snd({slow_way(parts, x) == False{} : Bool}, Fast(parts, r), h), j)

law fast_sends:
  for +near: +List<B.Way>
  for +parts: +List<G.Part>
  for +y: B.Way
  for +h: Fast(parts, near)
  for i: Mo.Near(y, near)
  for +s: {slow_way(parts, y) == True{} : Bool}
  Empty

def fast_sends(near, parts, y, h, i, s):
  A.true_false(Equal.trans(Bool, True{}, slow_way(parts, y), False{}, Equal.sym(Bool, slow_way(parts, y), True{}, s), fast_at(parts, near, y, h, i)))
