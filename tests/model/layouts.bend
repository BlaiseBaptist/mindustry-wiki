import Base
import ../../Generate.bend as G
import ../../model/Game.bend as Game
import ../../model/Arith.bend as A
import ../../model/Finite.bend as F
import ../../model/Layouts.bend as L

def shown(-D: +List<Game.Tile> -> Type, -g: +List<Game.Tile> -> Bool,
  r: F.answer(+List<Game.Tile>, D, g)) -> Maybe<&2, +List<Game.Tile>>:
  match r:
    case Inl{hit}:
      (ts, d, yes) = hit
      Some{ts}
    case Inr{none}:
      None{}

def refutes(-D: +List<Game.Tile> -> Type, -g: +List<Game.Tile> -> Bool,
  r: F.answer(+List<Game.Tile>, D, g), miss: {shown(D, g, r) == None{} : Maybe<&2, +List<Game.Tile>>},
  +ts: +List<Game.Tile>, d: D(ts), yes: {g(ts) == True{} : Bool}) -> Empty:
  match r:
    case Inl{hit}:
      (us, e, y) = hit
      A.true_false(Equal.cong(Maybe<&2, +List<Game.Tile>>, Bool,
        m => Maybe.is_some(&2, +List<Game.Tile>, m), Some{us}, None{}, miss))
    case Inr{none}:
      none(ts, d, yes)

# A smelter whose neighbour cell holds a node linked to it.
def linked(t: Game.Tile) -> Bool:
  match t:
    case Game.Tile{b, x, y, r, ls}:
      match b ls:
        case Game.Node{} Con{k, more}:
          L.same(k, Game.Link{0n, 0n})
        case _ _:
          False{}

def any_linked(ts: +List<Game.Tile>) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case t <> r:
      Bool.or(linked(t), any_linked(r))

def powered(q: Unit, +ts: +List<Game.Tile>) -> Bool:
  Bool.and(L.smelts(ts), any_linked(ts))

def powered_smelts(+ts: +List<Game.Tile>, e: L.Yes(powered(Unit{}, ts))) -> L.Yes(L.smelts(ts)):
  L.and_l(L.smelts(ts), any_linked(ts), e)

# Node links here: at most one, to any cell of the 3 by 2 rectangle.
def us() -> +List<+List<Game.Link>>:
  L.upto(1n, 3n, 2n)

def power(+c: Nat) -> F.answer(+List<Game.Tile>, ts => L.Canon(3n, 2n, us(), c, ts),
    ts => powered(Unit{}, ts)):
  L.canonical_cut(~Unit, ~(q => ts => powered(q, ts)),
    ~(q => w => h => cs => placed => rem => L.unsmelted(w, h, cs, placed, rem)),
    Unit{}, 3n, 2n, us(), c,
    L.smelter_cut(Unit, q => ts => powered(q, ts), Unit{}, 3n, 2n, us(),
      +ts => e => powered_smelts(ts, e)))

def answers(+c: Nat) -> Maybe<&2, +List<Game.Tile>>:
  shown(ts => L.Canon(3n, 2n, us(), c, ts), ts => powered(Unit{}, ts), power(c))

# A smelter and a node linked to it cost 63 items.
def hit() -> {answers(63n) == Some{[Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, []},
    Game.Tile{Game.Node{}, 2n, 0n, Game.East{}, [Game.Link{0n, 0n}]}]} :
      Maybe<&2, +List<Game.Tile>>}:
  {==}

# 62 items buy no node beside a smelter, whatever the tiles are.
def no_power(+ts: +List<Game.Tile>, d: L.Canon(3n, 2n, us(), 62n, ts),
  yes: L.Yes(powered(Unit{}, ts))) -> Empty:
  refutes(ts => L.Canon(3n, 2n, us(), 62n, ts), ts => powered(Unit{}, ts), power(62n), {==},
    ts, d, yes)

# Tile order. This predicate wants the right cell listed first, so it fails on
# every canonical layout but holds for another order of the same tiles.
def right_first(q: Unit, ts: +List<Game.Tile>) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case t <> r:
      Bool.and(L.same(L.at(t), Game.Link{1n, 0n}), Bool.not(List.is_empty(&2, Game.Tile, r)))

def canon_only() -> {shown(ts => L.Canon(2n, 1n, [[]], 4n, ts), ts => right_first(Unit{}, ts),
    L.canonical(~Unit, ~right_first, Unit{}, 2n, 1n, [[]], 4n)) == None{} :
      Maybe<&2, +List<Game.Tile>>}:
  {==}

def all_orders(+c: Nat) -> F.answer(+List<Game.Tile>, ts => L.Any(2n, 1n, [[]], c, ts),
    ts => right_first(Unit{}, ts)):
  L.every_order(~Unit, ~right_first, Unit{}, 2n, 1n, [[]], c,
    L.canonical(~Unit, ~(q => ts => L.tried(~Unit, ~right_first, q, ts)), Unit{}, 2n, 1n, [[]], c))

def other_order() -> {shown(ts => L.Any(2n, 1n, [[]], 4n, ts), ts => right_first(Unit{}, ts),
    all_orders(4n)) == Some{[Game.Tile{Game.Titanium{}, 1n, 0n, Game.East{}, []},
      Game.Tile{Game.Conveyor{}, 0n, 0n, Game.East{}, []}]} : Maybe<&2, +List<Game.Tile>>}:
  {==}

def no_order(+ts: +List<Game.Tile>, d: L.Any(2n, 1n, [[]], 5n, ts),
  yes: L.Yes(right_first(Unit{}, ts))) -> Empty:
  refutes(ts => L.Any(2n, 1n, [[]], 5n, ts), ts => right_first(Unit{}, ts), all_orders(5n), {==},
    ts, d, yes)

def ordering() -> {L.order(2n, 2n, [Game.Tile{Game.Node{}, 1n, 1n, Game.East{}, []},
      Game.Tile{Game.Conveyor{}, 1n, 0n, Game.West{}, []}]) ==
    [Game.Tile{Game.Conveyor{}, 1n, 0n, Game.West{}, []},
      Game.Tile{Game.Node{}, 1n, 1n, Game.East{}, []}] : +List<Game.Tile>}:
  {==}

# Links. A repeated target cancels out, and one off the grid is dropped.
def tidied() -> {L.tidy(L.cells(2n, 2n), [Game.Link{1n, 1n}, Game.Link{9n, 0n}, Game.Link{0n, 1n},
      Game.Link{0n, 0n}, Game.Link{0n, 1n}]) == [Game.Link{0n, 0n}, Game.Link{1n, 1n}] :
        +List<Game.Link>}:
  {==}

# Every order and every link list, for a property that meets the hypothesis.
def dear(q: Unit, ts: +List<Game.Tile>) -> Bool:
  Nat.is_lt(55n, L.total(ts))

def paid(-w: Nat, -h: Nat, -c: Nat, -ts: +List<Game.Tile>, l: L.Legal(w, h, c, ts)) ->
    {L.total(ts) == c : Nat}:
  (i, p, e) = l
  e

def dear_stable(+ts: +List<Game.Tile>, +l: L.Legal(2n, 2n, 55n, ts), s: L.Yes(dear(Unit{}, ts))) ->
    L.Yes(dear(Unit{}, L.order(2n, 2n, L.relink(2n, 2n, ts)))):
  %Equal.sym(Nat, L.total(L.order(2n, 2n, L.relink(2n, 2n, ts))), 55n,
    paid(2n, 2n, 55n, L.order(2n, 2n, L.relink(2n, 2n, ts)),
      L.order_legal(2n, 2n, 55n, L.relink(2n, 2n, ts), L.relink_legal(2n, 2n, 55n, ts, l)))) :
    L.Yes(Nat.is_lt(55n, _))
  %paid(2n, 2n, 55n, ts, l) : L.Yes(Nat.is_lt(55n, _))
  s

def no_dear() -> G.decide(&ts:+List<Game.Tile> ->
    L.Whole(2n, 2n, 55n, ts => L.Yes(dear(Unit{}, ts)), ts)):
  L.every_layout(2n, 2n, 55n, ts => L.Yes(dear(Unit{}, ts)), ts => dear(Unit{}, ts),
    ts => e => l => e, ts => l => e => e, +ts => l => s => dear_stable(ts, l, s),
    L.canonical(~Unit, ~dear, Unit{}, 2n, 2n, L.sets(2n, 2n), 55n))

def is_no(-P: Type, d: G.decide(P)) -> Bool:
  match d:
    case Inl{p}:
      False{}
    case Inr{no}:
      True{}

def refuted(-P: Type, d: G.decide(P), e: {is_no(P, d) == True{} : Bool}, p: P) -> Empty:
  match d:
    case Inl{x}:
      A.false_true(e)
    case Inr{no}:
      no(p)

def never_dear(+ts: +List<Game.Tile>, l: L.Legal(2n, 2n, 55n, ts),
  s: L.Yes(dear(Unit{}, ts))) -> Empty:
  refuted(&ts:+List<Game.Tile> -> L.Whole(2n, 2n, 55n, ts => L.Yes(dear(Unit{}, ts)), ts),
    no_dear(), {==}, (ts, l, s))

# A broken pruning rule: it values each cell left at a node, so it forgets
# smelters. Its soundness is refuted, so canonical_cut can never be given it.
def cheap(q: Unit, w: Nat, h: Nat, cs: +List<Game.Link>, placed: +List<Game.Tile>, rem: Nat) ->
    Bool:
  Nat.is_lt(Nat.mul(List.length(&2, Game.Link, cs), 8n), rem)

def always(q: Unit, ts: +List<Game.Tile>) -> Bool:
  True{}

def broken(ok: L.Cut(Unit, always, cheap, Unit{}, 2n, 2n, [[]])) -> Empty:
  ok(L.cells(2n, 2n), [Game.Tile{Game.Smelter{}, 0n, 0n, Game.East{}, []}], [], 55n, {==},
    Inr{(({==}, {==}, Inl{{==}}), {==})}, {==})
