import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorNeed.bend as N
import ./FloorRoom.bend as R
import ./FloorSite.bend as S
import ./FloorTouch.bend as Tc
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./KilnSize.bend as Z
import ./Machine.bend as M
import ./Ports.bend as P
import ./PressAim.bend as Am
import ./Rate.bend as Rate
import ./Timing.bend as T

# A print of one press and one conveyor. The conveyor has to be inlet and outlet, so it
# points out of the box, and nothing hands coal to the press. Written by
# explore/graphite/proof/lone.py and pre.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- What a belt points at ----

def side_of(rot: Game.Rot, +e: Bool, +n: Bool, +w: Bool, +s: Bool) -> Bool:
  match rot:
    case Game.East{}:
      e
    case Game.North{}:
      n
    case Game.West{}:
      w
    case Game.South{}:
      s

def side_hit(e: Bool, n: Bool, w: Bool, s: Bool, rot: Game.Rot, h: Yes(Am.aims_side(M.toward(e, n, w, s), rot))) -> Yes(side_of(rot, e, n, w, s)):
  match e n w s rot:
    case False{} False{} False{} False{} Game.East{}:
      h
    case False{} False{} False{} False{} Game.North{}:
      h
    case False{} False{} False{} False{} Game.West{}:
      h
    case False{} False{} False{} False{} Game.South{}:
      h
    case True{} False{} False{} False{} Game.East{}:
      {==}
    case True{} False{} False{} False{} Game.North{}:
      h
    case True{} False{} False{} False{} Game.West{}:
      h
    case True{} False{} False{} False{} Game.South{}:
      h
    case False{} True{} False{} False{} Game.East{}:
      h
    case False{} True{} False{} False{} Game.North{}:
      {==}
    case False{} True{} False{} False{} Game.West{}:
      h
    case False{} True{} False{} False{} Game.South{}:
      h
    case True{} True{} False{} False{} Game.East{}:
      {==}
    case True{} True{} False{} False{} Game.North{}:
      {==}
    case True{} True{} False{} False{} Game.West{}:
      h
    case True{} True{} False{} False{} Game.South{}:
      h
    case False{} False{} True{} False{} Game.East{}:
      h
    case False{} False{} True{} False{} Game.North{}:
      h
    case False{} False{} True{} False{} Game.West{}:
      {==}
    case False{} False{} True{} False{} Game.South{}:
      h
    case True{} False{} True{} False{} Game.East{}:
      {==}
    case True{} False{} True{} False{} Game.North{}:
      h
    case True{} False{} True{} False{} Game.West{}:
      {==}
    case True{} False{} True{} False{} Game.South{}:
      h
    case False{} True{} True{} False{} Game.East{}:
      h
    case False{} True{} True{} False{} Game.North{}:
      {==}
    case False{} True{} True{} False{} Game.West{}:
      {==}
    case False{} True{} True{} False{} Game.South{}:
      h
    case True{} True{} True{} False{} Game.East{}:
      {==}
    case True{} True{} True{} False{} Game.North{}:
      {==}
    case True{} True{} True{} False{} Game.West{}:
      {==}
    case True{} True{} True{} False{} Game.South{}:
      h
    case False{} False{} False{} True{} Game.East{}:
      h
    case False{} False{} False{} True{} Game.North{}:
      h
    case False{} False{} False{} True{} Game.West{}:
      h
    case False{} False{} False{} True{} Game.South{}:
      {==}
    case True{} False{} False{} True{} Game.East{}:
      {==}
    case True{} False{} False{} True{} Game.North{}:
      h
    case True{} False{} False{} True{} Game.West{}:
      h
    case True{} False{} False{} True{} Game.South{}:
      {==}
    case False{} True{} False{} True{} Game.East{}:
      h
    case False{} True{} False{} True{} Game.North{}:
      {==}
    case False{} True{} False{} True{} Game.West{}:
      h
    case False{} True{} False{} True{} Game.South{}:
      {==}
    case True{} True{} False{} True{} Game.East{}:
      {==}
    case True{} True{} False{} True{} Game.North{}:
      {==}
    case True{} True{} False{} True{} Game.West{}:
      h
    case True{} True{} False{} True{} Game.South{}:
      {==}
    case False{} False{} True{} True{} Game.East{}:
      h
    case False{} False{} True{} True{} Game.North{}:
      h
    case False{} False{} True{} True{} Game.West{}:
      {==}
    case False{} False{} True{} True{} Game.South{}:
      {==}
    case True{} False{} True{} True{} Game.East{}:
      {==}
    case True{} False{} True{} True{} Game.North{}:
      h
    case True{} False{} True{} True{} Game.West{}:
      {==}
    case True{} False{} True{} True{} Game.South{}:
      {==}
    case False{} True{} True{} True{} Game.East{}:
      h
    case False{} True{} True{} True{} Game.North{}:
      {==}
    case False{} True{} True{} True{} Game.West{}:
      {==}
    case False{} True{} True{} True{} Game.South{}:
      {==}
    case True{} True{} True{} True{} Game.East{}:
      {==}
    case True{} True{} True{} True{} Game.North{}:
      {==}
    case True{} True{} True{} True{} Game.West{}:
      {==}
    case True{} True{} True{} True{} Game.South{}:
      {==}

# The press's corner is (a, b), the conveyor's place (u, v), the box from (l, d) to (r, t).

def eq_up(+x: Nat, +y: Nat, +e: Yes(Nat.is_eq(x, y))) -> T.Le(x, y):
  A.le_of_eq(x, y, A.eq_of_is_eq(x, y, e))

def eq_dn(+x: Nat, +y: Nat, +e: Yes(Nat.is_eq(x, y))) -> T.Le(y, x):
  A.le_of_eq(y, x, Equal.sym(Nat, x, y, A.eq_of_is_eq(x, y, e)))

def lt_up(+x: Nat, +y: Nat, +e: Yes(Nat.is_lt(x, y))) -> T.Le(1n+x, y):
  A.succ_le_of_lt(x, y, e)

def held(+u: Nat, +a: Nat, +lo: T.Le(a, u), +hi: T.Le(1n+u, Nat.add(a, 2n))) -> Yes(M.inside(u, a, 2n)):
  Z.both(Nat.is_le(a, u), Nat.is_lt(u, Nat.add(a, 2n)), lo, A.lt_of_succ_le(u, Nat.add(a, 2n), hi))

def taken(+a: Nat, +b: Nat, +u: Nat, +v: Nat, +f: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), +x: Yes(M.inside(u, a, 2n)), +y: Yes(M.inside(v, b, 2n))) -> Empty:
  A.false_true(Equal.trans(Bool, False{}, M.inside(u, a, 2n) && M.inside(v, b, 2n), True{}, Equal.sym(Bool, M.inside(u, a, 2n) && M.inside(v, b, 2n), False{}, f), Z.both(M.inside(u, a, 2n), M.inside(v, b, 2n), x, y)))

# The four tests of touching, for a block of size 1 at (x, y) and the press.
def off_by(+a: Nat, +b: Nat, +u: Nat, +v: Nat, +x: Nat, +y: Nat, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>,
  no: Yes(side_of(rot, Nat.is_lt(y, Nat.add(4n+b, 2n)) && Nat.is_lt(4n+b, Nat.add(y, 1n)) && Nat.is_eq(4n+a, Nat.add(x, 1n)), Nat.is_lt(x, Nat.add(4n+a, 2n)) && Nat.is_lt(4n+a, Nat.add(x, 1n)) && Nat.is_eq(4n+b, Nat.add(y, 1n)), Nat.is_lt(y, Nat.add(4n+b, 2n)) && Nat.is_lt(4n+b, Nat.add(y, 1n)) && Nat.is_eq(Nat.add(4n+a, 2n), x), Nat.is_lt(x, Nat.add(4n+a, 2n)) && Nat.is_lt(4n+a, Nat.add(x, 1n)) && Nat.is_eq(Nat.add(4n+b, 2n), y))) -> Empty) ->
    Yes(Am.off_tile(G.Tile{G.Conveyor{}, x, y, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, pt, pl})):
  Tc.or_r(S.misses(G.Tile{G.Conveyor{}, x, y, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, pt, pl}), Bool.not(Am.aims(G.Tile{G.Conveyor{}, x, y, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, pt, pl}, rot)), Tc.not_i(Am.aims(G.Tile{G.Conveyor{}, x, y, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, pt, pl}, rot), h =>
    no(side_hit(Nat.is_lt(y, Nat.add(4n+b, 2n)) && Nat.is_lt(4n+b, Nat.add(y, 1n)) && Nat.is_eq(4n+a, Nat.add(x, 1n)), Nat.is_lt(x, Nat.add(4n+a, 2n)) && Nat.is_lt(4n+a, Nat.add(x, 1n)) && Nat.is_eq(4n+b, Nat.add(y, 1n)), Nat.is_lt(y, Nat.add(4n+b, 2n)) && Nat.is_lt(4n+b, Nat.add(y, 1n)) && Nat.is_eq(Nat.add(4n+a, 2n), x), Nat.is_lt(x, Nat.add(4n+a, 2n)) && Nat.is_lt(4n+a, Nat.add(x, 1n)) && Nat.is_eq(Nat.add(4n+b, 2n), y), rot, h))))

def own_East(+a: Nat, +b: Nat, +u: Nat, +v: Nat, +l: Nat, +d: Nat, +r: Nat, +t: Nat, +i0: Yes(Z.cell_in(B.Bounds{l, d, r, t}, a, b)), +i1: Yes(Z.cell_in(B.Bounds{l, d, r, t}, 1n+a, 1n+b)), +o: Yes(B.looks_out(B.Bounds{l, d, r, t}, u, v, Game.East{})), +eq: Yes(Nat.is_eq(4n+a, Nat.add(4n+u, 1n)))) -> Empty:
  M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.K{1n}}, T.V{0n}}, T.V{1n}}, T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}, T.Claim{T.Plus{T.Plus{T.K{4n}, T.V{2n}}, T.K{1n}}, T.Plus{T.K{4n}, T.V{0n}}}], [a, r, u], (lt_up(1n+a, r, Z.in_r(l, d, r, t, 1n+a, 1n+b, i1)), (o, (eq_dn(4n+a, Nat.add(4n+u, 1n), eq), Unit{}))), {==}))

def own_North(+a: Nat, +b: Nat, +u: Nat, +v: Nat, +l: Nat, +d: Nat, +r: Nat, +t: Nat, +i0: Yes(Z.cell_in(B.Bounds{l, d, r, t}, a, b)), +i1: Yes(Z.cell_in(B.Bounds{l, d, r, t}, 1n+a, 1n+b)), +o: Yes(B.looks_out(B.Bounds{l, d, r, t}, u, v, Game.North{})), +eq: Yes(Nat.is_eq(4n+b, Nat.add(4n+v, 1n)))) -> Empty:
  M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.K{1n}}, T.V{0n}}, T.V{1n}}, T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}, T.Claim{T.Plus{T.Plus{T.K{4n}, T.V{2n}}, T.K{1n}}, T.Plus{T.K{4n}, T.V{0n}}}], [b, t, v], (lt_up(1n+b, t, Z.in_t(l, d, r, t, 1n+a, 1n+b, i1)), (o, (eq_dn(4n+b, Nat.add(4n+v, 1n), eq), Unit{}))), {==}))

def own_West(+a: Nat, +b: Nat, +u: Nat, +v: Nat, +l: Nat, +d: Nat, +r: Nat, +t: Nat, +i0: Yes(Z.cell_in(B.Bounds{l, d, r, t}, a, b)), +i1: Yes(Z.cell_in(B.Bounds{l, d, r, t}, 1n+a, 1n+b)), +o: Yes(B.looks_out(B.Bounds{l, d, r, t}, u, v, Game.West{})), +eq: Yes(Nat.is_eq(Nat.add(4n+a, 2n), 4n+u))) -> Empty:
  M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{2n}, T.V{0n}}, T.Claim{T.Plus{T.Plus{T.K{4n}, T.V{1n}}, T.K{2n}}, T.Plus{T.K{4n}, T.V{2n}}}], [l, a, u], (Z.in_l(l, d, r, t, a, b, i0), (o, (eq_up(Nat.add(4n+a, 2n), 4n+u, eq), Unit{}))), {==}))

def own_South(+a: Nat, +b: Nat, +u: Nat, +v: Nat, +l: Nat, +d: Nat, +r: Nat, +t: Nat, +i0: Yes(Z.cell_in(B.Bounds{l, d, r, t}, a, b)), +i1: Yes(Z.cell_in(B.Bounds{l, d, r, t}, 1n+a, 1n+b)), +o: Yes(B.looks_out(B.Bounds{l, d, r, t}, u, v, Game.South{})), +eq: Yes(Nat.is_eq(Nat.add(4n+b, 2n), 4n+v))) -> Empty:
  M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{2n}, T.V{0n}}, T.Claim{T.Plus{T.Plus{T.K{4n}, T.V{1n}}, T.K{2n}}, T.Plus{T.K{4n}, T.V{2n}}}], [d, b, v], (Z.in_d(l, d, r, t, a, b, i0), (o, (eq_up(Nat.add(4n+b, 2n), 4n+v, eq), Unit{}))), {==}))

def next_East(+a: Nat, +b: Nat, +u: Nat, +v: Nat, +l: Nat, +d: Nat, +r: Nat, +t: Nat, +i0: Yes(Z.cell_in(B.Bounds{l, d, r, t}, a, b)), +i1: Yes(Z.cell_in(B.Bounds{l, d, r, t}, 1n+a, 1n+b)), +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), +o: Yes(B.looks_out(B.Bounds{l, d, r, t}, u, v, Game.East{})), +h: Yes((Nat.is_lt(4n+v, Nat.add(4n+b, 2n)) && Nat.is_lt(4n+b, Nat.add(4n+v, 1n))) && Nat.is_eq(Nat.add(4n+a, 2n), 5n+u))) -> Empty:
  +eq = {R.and_r(Nat.is_lt(4n+v, Nat.add(4n+b, 2n)) && Nat.is_lt(4n+b, Nat.add(4n+v, 1n)), Nat.is_eq(Nat.add(4n+a, 2n), 5n+u), h) : Yes(Nat.is_eq(Nat.add(4n+a, 2n), 5n+u))}
  +ov = {R.and_l(Nat.is_lt(4n+v, Nat.add(4n+b, 2n)) && Nat.is_lt(4n+b, Nat.add(4n+v, 1n)), Nat.is_eq(Nat.add(4n+a, 2n), 5n+u), h) : Yes(Nat.is_lt(4n+v, Nat.add(4n+b, 2n)) && Nat.is_lt(4n+b, Nat.add(4n+v, 1n)))}
  taken(a, b, u, v, free, held(u, a, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.Plus{T.K{4n}, T.V{0n}}, T.K{2n}}, T.Plus{T.K{5n}, T.V{1n}}}], [a, u], (eq_up(Nat.add(4n+a, 2n), 5n+u, eq), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.K{2n}}}, [T.Claim{T.Plus{T.K{5n}, T.V{0n}}, T.Plus{T.Plus{T.K{4n}, T.V{1n}}, T.K{2n}}}], [u, a], (eq_dn(Nat.add(4n+a, 2n), 5n+u, eq), Unit{}), {==})),
    held(v, b, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.K{4n}}, T.V{0n}}, T.Plus{T.Plus{T.K{4n}, T.V{1n}}, T.K{1n}}}], [b, v], (lt_up(4n+b, Nat.add(4n+v, 1n), R.and_r(Nat.is_lt(4n+v, Nat.add(4n+b, 2n)), Nat.is_lt(4n+b, Nat.add(4n+v, 1n)), ov)), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.K{2n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.K{4n}}, T.V{0n}}, T.Plus{T.Plus{T.K{4n}, T.V{1n}}, T.K{2n}}}], [v, b], (lt_up(4n+v, Nat.add(4n+b, 2n), R.and_l(Nat.is_lt(4n+v, Nat.add(4n+b, 2n)), Nat.is_lt(4n+b, Nat.add(4n+v, 1n)), ov)), Unit{}), {==})))

def next_North(+a: Nat, +b: Nat, +u: Nat, +v: Nat, +l: Nat, +d: Nat, +r: Nat, +t: Nat, +i0: Yes(Z.cell_in(B.Bounds{l, d, r, t}, a, b)), +i1: Yes(Z.cell_in(B.Bounds{l, d, r, t}, 1n+a, 1n+b)), +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), +o: Yes(B.looks_out(B.Bounds{l, d, r, t}, u, v, Game.North{})), +h: Yes((Nat.is_lt(4n+u, Nat.add(4n+a, 2n)) && Nat.is_lt(4n+a, Nat.add(4n+u, 1n))) && Nat.is_eq(Nat.add(4n+b, 2n), 5n+v))) -> Empty:
  +eq = {R.and_r(Nat.is_lt(4n+u, Nat.add(4n+a, 2n)) && Nat.is_lt(4n+a, Nat.add(4n+u, 1n)), Nat.is_eq(Nat.add(4n+b, 2n), 5n+v), h) : Yes(Nat.is_eq(Nat.add(4n+b, 2n), 5n+v))}
  +ov = {R.and_l(Nat.is_lt(4n+u, Nat.add(4n+a, 2n)) && Nat.is_lt(4n+a, Nat.add(4n+u, 1n)), Nat.is_eq(Nat.add(4n+b, 2n), 5n+v), h) : Yes(Nat.is_lt(4n+u, Nat.add(4n+a, 2n)) && Nat.is_lt(4n+a, Nat.add(4n+u, 1n)))}
  taken(a, b, u, v, free, held(u, a, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.K{4n}}, T.V{0n}}, T.Plus{T.Plus{T.K{4n}, T.V{1n}}, T.K{1n}}}], [a, u], (lt_up(4n+a, Nat.add(4n+u, 1n), R.and_r(Nat.is_lt(4n+u, Nat.add(4n+a, 2n)), Nat.is_lt(4n+a, Nat.add(4n+u, 1n)), ov)), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.K{2n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.K{4n}}, T.V{0n}}, T.Plus{T.Plus{T.K{4n}, T.V{1n}}, T.K{2n}}}], [u, a], (lt_up(4n+u, Nat.add(4n+a, 2n), R.and_l(Nat.is_lt(4n+u, Nat.add(4n+a, 2n)), Nat.is_lt(4n+a, Nat.add(4n+u, 1n)), ov)), Unit{}), {==})),
    held(v, b, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.Plus{T.K{4n}, T.V{0n}}, T.K{2n}}, T.Plus{T.K{5n}, T.V{1n}}}], [b, v], (eq_up(Nat.add(4n+b, 2n), 5n+v, eq), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.K{2n}}}, [T.Claim{T.Plus{T.K{5n}, T.V{0n}}, T.Plus{T.Plus{T.K{4n}, T.V{1n}}, T.K{2n}}}], [v, b], (eq_dn(Nat.add(4n+b, 2n), 5n+v, eq), Unit{}), {==})))

def next_West(+a: Nat, +b: Nat, +u: Nat, +v: Nat, +l: Nat, +d: Nat, +r: Nat, +t: Nat, +i0: Yes(Z.cell_in(B.Bounds{l, d, r, t}, a, b)), +i1: Yes(Z.cell_in(B.Bounds{l, d, r, t}, 1n+a, 1n+b)), +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), +o: Yes(B.looks_out(B.Bounds{l, d, r, t}, u, v, Game.West{})), +h: Yes((Nat.is_lt(4n+v, Nat.add(4n+b, 2n)) && Nat.is_lt(4n+b, Nat.add(4n+v, 1n))) && Nat.is_eq(4n+a, Nat.add(3n+u, 1n)))) -> Empty:
  +eq = {R.and_r(Nat.is_lt(4n+v, Nat.add(4n+b, 2n)) && Nat.is_lt(4n+b, Nat.add(4n+v, 1n)), Nat.is_eq(4n+a, Nat.add(3n+u, 1n)), h) : Yes(Nat.is_eq(4n+a, Nat.add(3n+u, 1n)))}
  +ov = {R.and_l(Nat.is_lt(4n+v, Nat.add(4n+b, 2n)) && Nat.is_lt(4n+b, Nat.add(4n+v, 1n)), Nat.is_eq(4n+a, Nat.add(3n+u, 1n)), h) : Yes(Nat.is_lt(4n+v, Nat.add(4n+b, 2n)) && Nat.is_lt(4n+b, Nat.add(4n+v, 1n)))}
  taken(a, b, u, v, free, held(u, a, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{4n}, T.V{0n}}, T.Plus{T.Plus{T.K{3n}, T.V{1n}}, T.K{1n}}}], [a, u], (eq_up(4n+a, Nat.add(3n+u, 1n), eq), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.K{2n}}}, [T.Claim{T.Plus{T.Plus{T.K{3n}, T.V{0n}}, T.K{1n}}, T.Plus{T.K{4n}, T.V{1n}}}], [u, a], (eq_dn(4n+a, Nat.add(3n+u, 1n), eq), Unit{}), {==})),
    held(v, b, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.K{4n}}, T.V{0n}}, T.Plus{T.Plus{T.K{4n}, T.V{1n}}, T.K{1n}}}], [b, v], (lt_up(4n+b, Nat.add(4n+v, 1n), R.and_r(Nat.is_lt(4n+v, Nat.add(4n+b, 2n)), Nat.is_lt(4n+b, Nat.add(4n+v, 1n)), ov)), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.K{2n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.K{4n}}, T.V{0n}}, T.Plus{T.Plus{T.K{4n}, T.V{1n}}, T.K{2n}}}], [v, b], (lt_up(4n+v, Nat.add(4n+b, 2n), R.and_l(Nat.is_lt(4n+v, Nat.add(4n+b, 2n)), Nat.is_lt(4n+b, Nat.add(4n+v, 1n)), ov)), Unit{}), {==})))

def next_South(+a: Nat, +b: Nat, +u: Nat, +v: Nat, +l: Nat, +d: Nat, +r: Nat, +t: Nat, +i0: Yes(Z.cell_in(B.Bounds{l, d, r, t}, a, b)), +i1: Yes(Z.cell_in(B.Bounds{l, d, r, t}, 1n+a, 1n+b)), +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), +o: Yes(B.looks_out(B.Bounds{l, d, r, t}, u, v, Game.South{})), +h: Yes((Nat.is_lt(4n+u, Nat.add(4n+a, 2n)) && Nat.is_lt(4n+a, Nat.add(4n+u, 1n))) && Nat.is_eq(4n+b, Nat.add(3n+v, 1n)))) -> Empty:
  +eq = {R.and_r(Nat.is_lt(4n+u, Nat.add(4n+a, 2n)) && Nat.is_lt(4n+a, Nat.add(4n+u, 1n)), Nat.is_eq(4n+b, Nat.add(3n+v, 1n)), h) : Yes(Nat.is_eq(4n+b, Nat.add(3n+v, 1n)))}
  +ov = {R.and_l(Nat.is_lt(4n+u, Nat.add(4n+a, 2n)) && Nat.is_lt(4n+a, Nat.add(4n+u, 1n)), Nat.is_eq(4n+b, Nat.add(3n+v, 1n)), h) : Yes(Nat.is_lt(4n+u, Nat.add(4n+a, 2n)) && Nat.is_lt(4n+a, Nat.add(4n+u, 1n)))}
  taken(a, b, u, v, free, held(u, a, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.K{4n}}, T.V{0n}}, T.Plus{T.Plus{T.K{4n}, T.V{1n}}, T.K{1n}}}], [a, u], (lt_up(4n+a, Nat.add(4n+u, 1n), R.and_r(Nat.is_lt(4n+u, Nat.add(4n+a, 2n)), Nat.is_lt(4n+a, Nat.add(4n+u, 1n)), ov)), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.K{2n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.K{4n}}, T.V{0n}}, T.Plus{T.Plus{T.K{4n}, T.V{1n}}, T.K{2n}}}], [u, a], (lt_up(4n+u, Nat.add(4n+a, 2n), R.and_l(Nat.is_lt(4n+u, Nat.add(4n+a, 2n)), Nat.is_lt(4n+a, Nat.add(4n+u, 1n)), ov)), Unit{}), {==})),
    held(v, b, T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.K{4n}, T.V{0n}}, T.Plus{T.Plus{T.K{3n}, T.V{1n}}, T.K{1n}}}], [b, v], (eq_up(4n+b, Nat.add(3n+v, 1n), eq), Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.K{2n}}}, [T.Claim{T.Plus{T.Plus{T.K{3n}, T.V{0n}}, T.K{1n}}, T.Plus{T.K{4n}, T.V{1n}}}], [v, b], (eq_dn(4n+b, Nat.add(3n+v, 1n), eq), Unit{}), {==})))

def back_East(+a: Nat, +b: Nat, +u: Nat, +v: Nat, +l: Nat, +d: Nat, +r: Nat, +t: Nat, +i0: Yes(Z.cell_in(B.Bounds{l, d, r, t}, a, b)), +i1: Yes(Z.cell_in(B.Bounds{l, d, r, t}, 1n+a, 1n+b)), +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), +o: Yes(B.looks_out(B.Bounds{l, d, r, t}, u, v, Game.East{})), +h: Yes((Nat.is_lt(4n+v, Nat.add(4n+b, 2n)) && Nat.is_lt(4n+b, Nat.add(4n+v, 1n))) && Nat.is_eq(Nat.add(4n+a, 2n), 6n+u))) -> Empty:
  +eq = {R.and_r(Nat.is_lt(4n+v, Nat.add(4n+b, 2n)) && Nat.is_lt(4n+b, Nat.add(4n+v, 1n)), Nat.is_eq(Nat.add(4n+a, 2n), 6n+u), h) : Yes(Nat.is_eq(Nat.add(4n+a, 2n), 6n+u))}
  M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.K{1n}}, T.V{0n}}, T.V{1n}}, T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}, T.Claim{T.Plus{T.K{6n}, T.V{2n}}, T.Plus{T.Plus{T.K{4n}, T.V{0n}}, T.K{2n}}}], [a, r, u], (lt_up(1n+a, r, Z.in_r(l, d, r, t, 1n+a, 1n+b, i1)), (o, (eq_dn(Nat.add(4n+a, 2n), 6n+u, eq), Unit{}))), {==}))

def back_North(+a: Nat, +b: Nat, +u: Nat, +v: Nat, +l: Nat, +d: Nat, +r: Nat, +t: Nat, +i0: Yes(Z.cell_in(B.Bounds{l, d, r, t}, a, b)), +i1: Yes(Z.cell_in(B.Bounds{l, d, r, t}, 1n+a, 1n+b)), +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), +o: Yes(B.looks_out(B.Bounds{l, d, r, t}, u, v, Game.North{})), +h: Yes((Nat.is_lt(4n+u, Nat.add(4n+a, 2n)) && Nat.is_lt(4n+a, Nat.add(4n+u, 1n))) && Nat.is_eq(Nat.add(4n+b, 2n), 6n+v))) -> Empty:
  +eq = {R.and_r(Nat.is_lt(4n+u, Nat.add(4n+a, 2n)) && Nat.is_lt(4n+a, Nat.add(4n+u, 1n)), Nat.is_eq(Nat.add(4n+b, 2n), 6n+v), h) : Yes(Nat.is_eq(Nat.add(4n+b, 2n), 6n+v))}
  M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.K{1n}}, T.V{0n}}, T.V{1n}}, T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}, T.Claim{T.Plus{T.K{6n}, T.V{2n}}, T.Plus{T.Plus{T.K{4n}, T.V{0n}}, T.K{2n}}}], [b, t, v], (lt_up(1n+b, t, Z.in_t(l, d, r, t, 1n+a, 1n+b, i1)), (o, (eq_dn(Nat.add(4n+b, 2n), 6n+v, eq), Unit{}))), {==}))

def back_West(+a: Nat, +b: Nat, +u: Nat, +v: Nat, +l: Nat, +d: Nat, +r: Nat, +t: Nat, +i0: Yes(Z.cell_in(B.Bounds{l, d, r, t}, a, b)), +i1: Yes(Z.cell_in(B.Bounds{l, d, r, t}, 1n+a, 1n+b)), +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), +o: Yes(B.looks_out(B.Bounds{l, d, r, t}, u, v, Game.West{})), +h: Yes((Nat.is_lt(4n+v, Nat.add(4n+b, 2n)) && Nat.is_lt(4n+b, Nat.add(4n+v, 1n))) && Nat.is_eq(4n+a, Nat.add(2n+u, 1n)))) -> Empty:
  +eq = {R.and_r(Nat.is_lt(4n+v, Nat.add(4n+b, 2n)) && Nat.is_lt(4n+b, Nat.add(4n+v, 1n)), Nat.is_eq(4n+a, Nat.add(2n+u, 1n)), h) : Yes(Nat.is_eq(4n+a, Nat.add(2n+u, 1n)))}
  M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{2n}, T.V{0n}}, T.Claim{T.Plus{T.K{4n}, T.V{1n}}, T.Plus{T.Plus{T.K{2n}, T.V{2n}}, T.K{1n}}}], [l, a, u], (Z.in_l(l, d, r, t, a, b, i0), (o, (eq_up(4n+a, Nat.add(2n+u, 1n), eq), Unit{}))), {==}))

def back_South(+a: Nat, +b: Nat, +u: Nat, +v: Nat, +l: Nat, +d: Nat, +r: Nat, +t: Nat, +i0: Yes(Z.cell_in(B.Bounds{l, d, r, t}, a, b)), +i1: Yes(Z.cell_in(B.Bounds{l, d, r, t}, 1n+a, 1n+b)), +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), +o: Yes(B.looks_out(B.Bounds{l, d, r, t}, u, v, Game.South{})), +h: Yes((Nat.is_lt(4n+u, Nat.add(4n+a, 2n)) && Nat.is_lt(4n+a, Nat.add(4n+u, 1n))) && Nat.is_eq(4n+b, Nat.add(2n+v, 1n)))) -> Empty:
  +eq = {R.and_r(Nat.is_lt(4n+u, Nat.add(4n+a, 2n)) && Nat.is_lt(4n+a, Nat.add(4n+u, 1n)), Nat.is_eq(4n+b, Nat.add(2n+v, 1n)), h) : Yes(Nat.is_eq(4n+b, Nat.add(2n+v, 1n)))}
  M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{2n}, T.V{0n}}, T.Claim{T.Plus{T.K{4n}, T.V{1n}}, T.Plus{T.Plus{T.K{2n}, T.V{2n}}, T.K{1n}}}], [d, b, v], (Z.in_d(l, d, r, t, a, b, i0), (o, (eq_up(4n+b, Nat.add(2n+v, 1n), eq), Unit{}))), {==}))

# The conveyor itself: it points out of the box.
def own_off(rot: Game.Rot, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +l: Nat, +d: Nat, +r: Nat, +t: Nat, +i0: Yes(Z.cell_in(B.Bounds{l, d, r, t}, a, b)), +i1: Yes(Z.cell_in(B.Bounds{l, d, r, t}, 1n+a, 1n+b)), +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +o: Yes(B.looks_out(B.Bounds{l, d, r, t}, u, v, rot))) ->
    Yes(Am.off_tile(G.Tile{G.Conveyor{}, 4n+u, 4n+v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, pt, pl})):
  match rot:
    case Game.East{}:
      off_by(a, b, u, v, 4n+u, 4n+v, Game.East{}, qs, qt, ql, pr, ps, pt, pl, h => own_East(a, b, u, v, l, d, r, t, i0, i1, o, R.and_r(Nat.is_lt(4n+v, Nat.add(4n+b, 2n)) && Nat.is_lt(4n+b, Nat.add(4n+v, 1n)), Nat.is_eq(4n+a, Nat.add(4n+u, 1n)), h)))
    case Game.North{}:
      off_by(a, b, u, v, 4n+u, 4n+v, Game.North{}, qs, qt, ql, pr, ps, pt, pl, h => own_North(a, b, u, v, l, d, r, t, i0, i1, o, R.and_r(Nat.is_lt(4n+u, Nat.add(4n+a, 2n)) && Nat.is_lt(4n+a, Nat.add(4n+u, 1n)), Nat.is_eq(4n+b, Nat.add(4n+v, 1n)), h)))
    case Game.West{}:
      off_by(a, b, u, v, 4n+u, 4n+v, Game.West{}, qs, qt, ql, pr, ps, pt, pl, h => own_West(a, b, u, v, l, d, r, t, i0, i1, o, R.and_r(Nat.is_lt(4n+v, Nat.add(4n+b, 2n)) && Nat.is_lt(4n+b, Nat.add(4n+v, 1n)), Nat.is_eq(Nat.add(4n+a, 2n), 4n+u), h)))
    case Game.South{}:
      off_by(a, b, u, v, 4n+u, 4n+v, Game.South{}, qs, qt, ql, pr, ps, pt, pl, h => own_South(a, b, u, v, l, d, r, t, i0, i1, o, R.and_r(Nat.is_lt(4n+u, Nat.add(4n+a, 2n)) && Nat.is_lt(4n+a, Nat.add(4n+u, 1n)), Nat.is_eq(Nat.add(4n+b, 2n), 4n+v), h)))

# The belt outside, one step ahead: it points at the conveyor, which is not the press.
def next_off(f: Game.Rot, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +l: Nat, +d: Nat, +r: Nat, +t: Nat, +i0: Yes(Z.cell_in(B.Bounds{l, d, r, t}, a, b)), +i1: Yes(Z.cell_in(B.Bounds{l, d, r, t}, 1n+a, 1n+b)), +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), +o: Yes(B.looks_out(B.Bounds{l, d, r, t}, u, v, f))) -> Yes(Am.off_tile(G.outside(G.Conveyor{}, B.ahead(4n+u, 4n+v, f, 1n), B.back(f), None{}), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, pt, pl})):
  match f:
    case Game.East{}:
      off_by(a, b, u, v, 5n+u, 4n+v, Game.West{}, None{}, None{}, Nil{}, pr, ps, pt, pl, h => next_East(a, b, u, v, l, d, r, t, i0, i1, free, o, h))
    case Game.North{}:
      off_by(a, b, u, v, 4n+u, 5n+v, Game.South{}, None{}, None{}, Nil{}, pr, ps, pt, pl, h => next_North(a, b, u, v, l, d, r, t, i0, i1, free, o, h))
    case Game.West{}:
      off_by(a, b, u, v, 3n+u, 4n+v, Game.East{}, None{}, None{}, Nil{}, pr, ps, pt, pl, h => next_West(a, b, u, v, l, d, r, t, i0, i1, free, o, h))
    case Game.South{}:
      off_by(a, b, u, v, 4n+u, 3n+v, Game.North{}, None{}, None{}, Nil{}, pr, ps, pt, pl, h => next_South(a, b, u, v, l, d, r, t, i0, i1, free, o, h))

# The belt two steps ahead points at the place one step ahead, outside the box.
def back_off(f: Game.Rot, +a: Nat, +b: Nat, +u: Nat, +v: Nat, +l: Nat, +d: Nat, +r: Nat, +t: Nat, +i0: Yes(Z.cell_in(B.Bounds{l, d, r, t}, a, b)), +i1: Yes(Z.cell_in(B.Bounds{l, d, r, t}, 1n+a, 1n+b)), +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +free: M.No(M.inside(u, a, 2n) && M.inside(v, b, 2n)), +o: Yes(B.looks_out(B.Bounds{l, d, r, t}, u, v, f))) -> Yes(Am.off_tile(G.outside(G.Conveyor{}, B.ahead(4n+u, 4n+v, f, 2n), B.back(f), None{}), G.Tile{G.Factory{Rs.graphite_press()}, 4n+a, 4n+b, pr, ps, pt, pl})):
  match f:
    case Game.East{}:
      off_by(a, b, u, v, 6n+u, 4n+v, Game.West{}, None{}, None{}, Nil{}, pr, ps, pt, pl, h => back_East(a, b, u, v, l, d, r, t, i0, i1, free, o, h))
    case Game.North{}:
      off_by(a, b, u, v, 4n+u, 6n+v, Game.South{}, None{}, None{}, Nil{}, pr, ps, pt, pl, h => back_North(a, b, u, v, l, d, r, t, i0, i1, free, o, h))
    case Game.West{}:
      off_by(a, b, u, v, 2n+u, 4n+v, Game.East{}, None{}, None{}, Nil{}, pr, ps, pt, pl, h => back_West(a, b, u, v, l, d, r, t, i0, i1, free, o, h))
    case Game.South{}:
      off_by(a, b, u, v, 4n+u, 2n+v, Game.North{}, None{}, None{}, Nil{}, pr, ps, pt, pl, h => back_South(a, b, u, v, l, d, r, t, i0, i1, free, o, h))

