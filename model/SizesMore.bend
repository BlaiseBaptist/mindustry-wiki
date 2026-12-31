import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Flow.bend as W
import ./Game.bend as Game
import ./Machine.bend as M
import ./NoCross.bend as N
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./SharedSize.bend as S
import ./SizesDraw.bend as D
import ./SizesFits.bend as Fi
import ./Timing.bend as T

# One smelter more than has to work: then at most one stands idle, so no two may be shut in.

# ---- A smelter that works has a free cell beside it ----

def some_hit(cs: +List<S.Cell>, +tiles: +List<B.Tile>, +q: B.Tile, y: D.Yes(Nat.is_le(1n, W.hits(cs, tiles, q)))) -> D.Yes(S.some(cs)):
  match cs:
    case Nil{}:
      y
    case Con{c, r}:
      {==}

def fed_from(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +v: S.Cell, +a: D.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: D.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: D.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: D.Yes(PF.sm(ti)),
    +g: Nat, +l: Nat, +kc: D.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), f: N.FirstIn(tiles, ins, os, i, ti, M.Coal{})) -> D.Yes(S.some(S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v))):
  (+j, f1) = f
  (+d, f2) = f1
  (+n1, f3) = f2
  (+q, f4) = f3
  (+ej, h0) = f4
  +hq = {h0 : M.Yes(C.hopped(q, ti, C.ground(tiles, ins, os), M.Coal{}, C.Stop{j, d, n1}, i, C.body(i)))}
  some_hit(S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), tiles, q,
    W.meet_hit(tiles, ins, os, v, a, ok, nv, i, ti, ei, S.Cell{g, l}, kc, j, q, W.up_tile(tiles, ins, os, j, q, ej), N.own_in(tiles, j, q, ej), W.how_meets(q, ti, si, C.ground(tiles, ins, os), j, N.coal_how(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, j, d, n1, q, ej, hq)),
      W.no_plain(q, ti, si, C.ground(tiles, ins, os), j, N.coal_how(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, j, d, n1, q, ej, hq), Pl.decide(W.plain(q)))))

def fed_trail(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +v: S.Cell, +a: D.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: D.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: D.Yes(S.node_in(tiles, v)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +si: D.Yes(PF.sm(ti)),
    +g: Nat, +l: Nat, +kc: D.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l})), +wo: C.World(tiles, ins, os), x: C.Trailed(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, i)) -> D.Yes(S.some(S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v))):
  (x1, r) = x
  (+cr, l1) = x1
  fed_from(tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, N.first_in(cr, tiles, ins, os, v, a, ok, nv, i, ti, ei, si, g, l, kc, wo, M.Coal{}, l1))

# So a shut in smelter doesn't work.
def idle(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +lg: D.Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +v: S.Cell, +a: D.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: D.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: D.Yes(S.node_in(tiles, v)), s: S.Cell, +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +kc: D.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), s)),
    y: D.Yes(D.lonely(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, s))) -> D.Yes(Bool.not(C.maker(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, i))):
  match s:
    case S.Cell{+g, +l}:
      Pl.not_i(C.maker(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, i), +m => Pl.not_yes(S.some(S.frees(S.ring(S.Cell{g, l}), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)), y,
        fed_trail(w, h, tiles, ins, os, grid, v, a, ok, nv, i, ti, ei, W.corner_sm(ti, S.base_x(tiles), S.base_y(tiles), S.Cell{g, l}, kc), g, l, kc, C.world_of(w, h, tiles, ins, os, grid, q, lg), C.trailed(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, i, m))))

# ---- Counting the idle ones ----

def one_of(a: Bool, b: Bool, y: D.Yes(b), n: D.Yes(Bool.not(a))) -> D.Yes(Nat.is_le(Nat.add(1n, M.ones(a)), M.ones(b))):
  match a b:
    case True{} b:
      Empty.absurd(D.Yes(Nat.is_le(2n, M.ones(b))), A.false_true(n))
    case False{} True{}:
      {==}
    case False{} False{}:
      y

def at_same(+d: B.Design, +i: Nat, +m: Nat, +e: {i == m : Nat}, +si: D.Yes(W.sm_at(C.places(d), i)), +ni: D.Yes(Bool.not(C.maker(d, i)))) -> D.Yes(Nat.is_le(Nat.add(1n, M.ones(C.maker(d, m))), M.ones(W.sm_at(C.places(d), m)))):
  %e : D.Yes(Nat.is_le(Nat.add(1n, M.ones(C.maker(d, _))), M.ones(W.sm_at(C.places(d), _))))
  one_of(C.maker(d, i), W.sm_at(C.places(d), i), si, ni)

def one_step(+d: B.Design, +m: Nat, +i: Nat, +si: D.Yes(W.sm_at(C.places(d), i)), +ni: D.Yes(Bool.not(C.maker(d, i))), l: {i == m : Nat} | D.Yes(Nat.is_lt(i, m)), more: D.Yes(Nat.is_lt(i, m)) -> D.Yes(Nat.is_le(1n+C.count(d, m), W.sms(C.places(d), m)))) ->
    D.Yes(Nat.is_le(1n+C.count(d, 1n+m), W.sms(C.places(d), 1n+m))):
  match l:
    case Inl{e}:
      A.add_le_add(Nat.add(1n, M.ones(C.maker(d, m))), M.ones(W.sm_at(C.places(d), m)), C.count(d, m), W.sms(C.places(d), m), at_same(d, i, m, e, si, ni), W.count_sms(d, m))
    case Inr{y}:
      T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{3n}}],
        [M.ones(C.maker(d, m)), C.count(d, m), M.ones(W.sm_at(C.places(d), m)), W.sms(C.places(d), m)], (W.ones_le(C.maker(d, m), W.sm_at(C.places(d), m), +h => W.maker_sm(d, m, h)), (more(y), Unit{})), {==})

def one_less(+d: B.Design, n: Nat, +i: Nat, +l: D.Yes(Nat.is_lt(i, n)), +si: D.Yes(W.sm_at(C.places(d), i)), +ni: D.Yes(Bool.not(C.maker(d, i)))) -> D.Yes(Nat.is_le(1n+C.count(d, n), W.sms(C.places(d), n))):
  match n:
    case 0n:
      Empty.absurd(D.Yes(Nat.is_le(1n+C.count(d, 0n), W.sms(C.places(d), 0n))), A.not_lt_zero(i, l))
    case 1n++m:
      one_step(d, m, i, si, ni, W.lt_split(i, m, l), y => one_less(d, m, i, y, si, ni))

def not_twice(+i: Nat, +j: Nat, +m: Nat, -g: Type, a: {i == m : Nat}, +b: {j == m : Nat}, n: D.Yes(Bool.not(Nat.is_eq(i, j)))) -> g:
  Empty.absurd(g, Pl.not_yes(Nat.is_eq(i, j), n, A.is_eq_of_eq(i, j, (%Equal.sym(Nat, j, m, b) : {i == _ : Nat} a))))

def both(+d: B.Design, +m: Nat, x: D.Yes(Nat.is_le(Nat.add(1n, M.ones(C.maker(d, m))), M.ones(W.sm_at(C.places(d), m)))), y: D.Yes(Nat.is_le(1n+C.count(d, m), W.sms(C.places(d), m)))) -> D.Yes(Nat.is_le(2n+C.count(d, 1n+m), W.sms(C.places(d), 1n+m))):
  T.lin(T.Claim{T.Plus{T.K{2n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{3n}}],
    [M.ones(C.maker(d, m)), C.count(d, m), M.ones(W.sm_at(C.places(d), m)), W.sms(C.places(d), m)], (x, (y, Unit{})), {==})

def two_step(+d: B.Design, +m: Nat, +i: Nat, +j: Nat, +ne: D.Yes(Bool.not(Nat.is_eq(i, j))), +si: D.Yes(W.sm_at(C.places(d), i)), +ni: D.Yes(Bool.not(C.maker(d, i))), +sj: D.Yes(W.sm_at(C.places(d), j)), +nj: D.Yes(Bool.not(C.maker(d, j))),
    l: {i == m : Nat} | D.Yes(Nat.is_lt(i, m)), k: {j == m : Nat} | D.Yes(Nat.is_lt(j, m)), more: D.Yes(Nat.is_lt(i, m)) -> D.Yes(Nat.is_lt(j, m)) -> D.Yes(Nat.is_le(2n+C.count(d, m), W.sms(C.places(d), m)))) ->
    D.Yes(Nat.is_le(2n+C.count(d, 1n+m), W.sms(C.places(d), 1n+m))):
  match l k:
    case Inl{e} Inl{f}:
      not_twice(i, j, m, D.Yes(Nat.is_le(2n+C.count(d, 1n+m), W.sms(C.places(d), 1n+m))), e, f, ne)
    case Inl{e} Inr{y}:
      both(d, m, at_same(d, i, m, e, si, ni), one_less(d, m, j, y, sj, nj))
    case Inr{y} Inl{e}:
      both(d, m, at_same(d, j, m, e, sj, nj), one_less(d, m, i, y, si, ni))
    case Inr{y} Inr{z}:
      T.lin(T.Claim{T.Plus{T.K{2n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.Plus{T.K{2n}, T.V{1n}}, T.V{3n}}],
        [M.ones(C.maker(d, m)), C.count(d, m), M.ones(W.sm_at(C.places(d), m)), W.sms(C.places(d), m)], (W.ones_le(C.maker(d, m), W.sm_at(C.places(d), m), +h => W.maker_sm(d, m, h)), (more(y)(z), Unit{})), {==})

def two_less(+d: B.Design, n: Nat, +i: Nat, +j: Nat, +l: D.Yes(Nat.is_lt(i, n)), +k: D.Yes(Nat.is_lt(j, n)), +ne: D.Yes(Bool.not(Nat.is_eq(i, j))), +si: D.Yes(W.sm_at(C.places(d), i)), +ni: D.Yes(Bool.not(C.maker(d, i))), +sj: D.Yes(W.sm_at(C.places(d), j)), +nj: D.Yes(Bool.not(C.maker(d, j)))) ->
    D.Yes(Nat.is_le(2n+C.count(d, n), W.sms(C.places(d), n))):
  match n:
    case 0n:
      Empty.absurd(D.Yes(Nat.is_le(2n+C.count(d, 0n), W.sms(C.places(d), 0n))), A.not_lt_zero(i, l))
    case 1n++m:
      two_step(d, m, i, j, ne, si, ni, sj, nj, W.lt_split(i, m, l), W.lt_split(j, m, k), y => z => two_less(d, m, i, j, y, z, ne, si, ni, sj, nj))

def two_idle(+d: B.Design, +i: Nat, +j: Nat, +l: D.Yes(Nat.is_lt(i, C.own(d))), +k: D.Yes(Nat.is_lt(j, C.own(d))), +ne: D.Yes(Bool.not(Nat.is_eq(i, j))), +si: D.Yes(W.sm_at(C.places(d), i)), +ni: D.Yes(Bool.not(C.maker(d, i))), +sj: D.Yes(W.sm_at(C.places(d), j)), +nj: D.Yes(Bool.not(C.maker(d, j)))) ->
    D.Yes(Nat.is_le(2n+C.makers(d), S.smelters_of(d))):
  %W.sms_own(d) : D.Yes(Nat.is_le(2n+C.makers(d), _))
  two_less(d, C.own(d), i, j, l, k, ne, si, ni, sj, nj)

# ---- Two shut in cells are two smelters ----

def cell_eq(+g: Nat, +l: Nat, +u: Nat, +z: Nat, e1: {g == u : Nat}, e2: {l == z : Nat}) -> D.Yes(S.same(S.Cell{g, l}, S.Cell{u, z})):
  Pl.and_i(Nat.is_eq(g, u), Nat.is_eq(l, z), A.is_eq_of_eq(g, u, e1), A.is_eq_of_eq(l, z, e2))

def place_eq(+p: Nat, +x: Nat, +g: Nat, +u: Nat, a: D.Yes(Nat.is_eq(x, Nat.add(p, g))), b: D.Yes(Nat.is_eq(x, Nat.add(p, u)))) -> {g == u : Nat}:
  A.add_cancel_l(p, g, u, (%A.eq_of_is_eq(x, Nat.add(p, g), a) : {_ == Nat.add(p, u) : Nat} A.eq_of_is_eq(x, Nat.add(p, u), b)))

def corner_one(t: B.Tile, +p: Nat, +q: Nat, s: S.Cell, c: S.Cell, +a: D.Yes(S.corner(t, p, q, s)), +b: D.Yes(S.corner(t, p, q, c))) -> D.Yes(S.same(s, c)):
  match t s c:
    case B.Tile{+bl, +x, +y, r, st, o, ls} S.Cell{+g, +l} S.Cell{+u, +z}:
      +a1 = {Pl.and_r(PF.smelts(bl), Nat.is_eq(x, Nat.add(p, g)) && Nat.is_eq(y, Nat.add(q, l)), a) : D.Yes(Nat.is_eq(x, Nat.add(p, g)) && Nat.is_eq(y, Nat.add(q, l)))}
      +b1 = {Pl.and_r(PF.smelts(bl), Nat.is_eq(x, Nat.add(p, u)) && Nat.is_eq(y, Nat.add(q, z)), b) : D.Yes(Nat.is_eq(x, Nat.add(p, u)) && Nat.is_eq(y, Nat.add(q, z)))}
      cell_eq(g, l, u, z, place_eq(p, x, g, u, Pl.and_l(Nat.is_eq(x, Nat.add(p, g)), Nat.is_eq(y, Nat.add(q, l)), a1), Pl.and_l(Nat.is_eq(x, Nat.add(p, u)), Nat.is_eq(y, Nat.add(q, z)), b1)),
        place_eq(q, y, l, z, Pl.and_r(Nat.is_eq(x, Nat.add(p, g)), Nat.is_eq(y, Nat.add(q, l)), a1), Pl.and_r(Nat.is_eq(x, Nat.add(p, u)), Nat.is_eq(y, Nat.add(q, z)), b1)))

def apart_at(+us: +List<B.Tile>, +p: Nat, +q: Nat, +s: S.Cell, +c: S.Cell, +i: Nat, +j: Nat, +ti: B.Tile, +tj: B.Tile, +ei: W.TileAt(us, i, ti), +ej: W.TileAt(us, j, tj), +ki: D.Yes(S.corner(ti, p, q, s)), +kj: D.Yes(S.corner(tj, p, q, c)),
    +ne: D.Yes(Bool.not(S.same(s, c)))) -> D.Yes(Bool.not(Nat.is_eq(i, j))):
  Pl.not_i(Nat.is_eq(i, j), +e => Pl.not_yes(S.same(s, c), ne, corner_one(ti, p, q, s, c, ki,
    (%Equal.sym(B.Tile, ti, tj, C.some_eq(ti, tj, (%ei : {_ == Some{tj} : Maybe<&2, B.Tile>} %Equal.sym(Nat, i, j, A.eq_of_is_eq(i, j, e)) : {List.get(&2, B.Tile, us, _) == Some{tj} : Maybe<&2, B.Tile>} ej))) : D.Yes(S.corner(_, p, q, c)) kj))))

def few_put(+m: Nat, +s: Nat, +k: Nat, x: D.Yes(Nat.is_le(2n+m, s)), y: D.Yes(Nat.is_le(k, m)), z: D.Yes(Nat.is_le(s, 1n+k))) -> Empty:
  A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{2n}, T.V{0n}}, T.V{1n}}, T.Claim{T.V{2n}, T.V{0n}}, T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}], [m, s, k], (x, (y, (z, Unit{}))), {==}))

def pair_put(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +lg: D.Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +v: S.Cell, +a: D.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: D.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: D.Yes(S.node_in(tiles, v)), +k: Nat, +hm: D.Yes(Nat.is_le(k, C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +fw: D.Yes(Nat.is_le(S.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), 1n+k)), +s: S.Cell, +c: S.Cell, +ne: D.Yes(Bool.not(S.same(s, c))), +ls: D.Yes(D.lonely(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, s)), +lc: D.Yes(D.lonely(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, c)), +i: Nat, +ti: B.Tile, +ei: W.TileAt(B.shift(tiles), i, ti), +ki: D.Yes(S.corner(ti, S.base_x(tiles), S.base_y(tiles), s)),
    +j: Nat, +tj: B.Tile, +ej: W.TileAt(B.shift(tiles), j, tj), +kj: D.Yes(S.corner(tj, S.base_x(tiles), S.base_y(tiles), c))) -> Empty:
  few_put(C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), S.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), k,
    two_idle(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, i, j, Fi.short(tiles, i, ti, ei), Fi.short(tiles, j, tj, ej), apart_at(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), s, c, i, j, ti, tj, ei, ej, ki, kj, ne),
      Fi.sm_here(tiles, ins, os, i, ti, ei, W.corner_sm(ti, S.base_x(tiles), S.base_y(tiles), s, ki)), idle(w, h, tiles, ins, os, grid, q, lg, v, a, ok, nv, s, i, ti, ei, ki, ls),
      Fi.sm_here(tiles, ins, os, j, tj, ej, W.corner_sm(tj, S.base_x(tiles), S.base_y(tiles), c, kj)), idle(w, h, tiles, ins, os, grid, q, lg, v, a, ok, nv, c, j, tj, ej, kj, lc)), hm, fw)

def pair_at(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +lg: D.Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +v: S.Cell, +a: D.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: D.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: D.Yes(S.node_in(tiles, v)), +k: Nat, +hm: D.Yes(Nat.is_le(k, C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +fw: D.Yes(Nat.is_le(S.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), 1n+k)), +s: S.Cell, +c: S.Cell, +ne: D.Yes(Bool.not(S.same(s, c))), +ls: D.Yes(D.lonely(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, s)), +lc: D.Yes(D.lonely(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, c)), x: W.Placed(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), s), y: W.Placed(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), c)) -> Empty:
  (+i, x1) = x
  (+ti, x2) = x1
  (+ei, ki) = x2
  (+j, y1) = y
  (+tj, y2) = y1
  (+ej, kj) = y2
  pair_put(w, h, tiles, ins, os, grid, q, lg, v, a, ok, nv, k, hm, fw, s, c, ne, ls, lc, i, ti, ei, ki, j, tj, ej, kj)

def second_no(ts: +List<S.Cell>, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +lg: D.Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +v: S.Cell, +a: D.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: D.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: D.Yes(S.node_in(tiles, v)), +k: Nat, +hm: D.Yes(Nat.is_le(k, C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +fw: D.Yes(Nat.is_le(S.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), 1n+k)), +s: S.Cell, +ls: D.Yes(D.lonely(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, s)), +cs: D.Yes(S.corner_at(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), s)), +e: D.Yes(S.every(ts, B.shift(tiles), S.base_x(tiles), S.base_y(tiles))), y: D.Yes(D.lonely_too(ts, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, s))) -> Empty:
  match ts:
    case Nil{}:
      A.false_true(y)
    case Con{+c, +r}:
      S.either(Bool.not(S.same(s, c)) && D.lonely(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, c), D.lonely_too(r, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, s), Empty, y,
        +z => pair_at(w, h, tiles, ins, os, grid, q, lg, v, a, ok, nv, k, hm, fw, s, c, Pl.and_l(Bool.not(S.same(s, c)), D.lonely(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, c), z), ls, Pl.and_r(Bool.not(S.same(s, c)), D.lonely(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, c), z),
          W.corner_tile(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), s, cs), W.corner_tile(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), c, Pl.and_l(S.corner_at(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), c), S.every(r, B.shift(tiles), S.base_x(tiles), S.base_y(tiles)), e))),
        z => second_no(r, w, h, tiles, ins, os, grid, q, lg, v, a, ok, nv, k, hm, fw, s, ls, cs, Pl.and_r(S.corner_at(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), c), S.every(r, B.shift(tiles), S.base_x(tiles), S.base_y(tiles)), e), z))

def first_no(ts: +List<S.Cell>, +w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +lg: D.Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +v: S.Cell, +a: D.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: D.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: D.Yes(S.node_in(tiles, v)), +k: Nat, +hm: D.Yes(Nat.is_le(k, C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +fw: D.Yes(Nat.is_le(S.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), 1n+k)), +e: D.Yes(S.every(ts, B.shift(tiles), S.base_x(tiles), S.base_y(tiles))), y: D.Yes(D.two_lonely(ts, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v))) -> Empty:
  match ts:
    case Nil{}:
      A.false_true(y)
    case Con{+s, +r}:
      S.either(D.lonely(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, s) && D.lonely_too(S.drawing(tiles), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, s), D.two_lonely(r, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), Empty, y,
        +z => second_no(S.drawing(tiles), w, h, tiles, ins, os, grid, q, lg, v, a, ok, nv, k, hm, fw, s, Pl.and_l(D.lonely(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, s), D.lonely_too(S.drawing(tiles), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, s), z), Pl.and_l(S.corner_at(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), s), S.every(r, B.shift(tiles), S.base_x(tiles), S.base_y(tiles)), e), S.drawn(tiles), Pl.and_r(D.lonely(S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, s), D.lonely_too(S.drawing(tiles), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, s), z)),
        z => first_no(r, w, h, tiles, ins, os, grid, q, lg, v, a, ok, nv, k, hm, fw, Pl.and_r(S.corner_at(B.shift(tiles), S.base_x(tiles), S.base_y(tiles), s), S.every(r, B.shift(tiles), S.base_x(tiles), S.base_y(tiles)), e), z))

# ---- The node fits though one stands idle ----

def len_gather(cs: +List<S.Cell>, +us: +List<B.Tile>, +p: Nat, +q: Nat, +acc: +List<S.Cell>) -> {Nat.add(S.cnt(cs, us, p, q), S.len(acc)) == S.len(S.gather(cs, us, p, q, acc)) : Nat}:
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      +b = {S.corner_at(us, p, q, c) : Bool}
      %len_gather(r, us, p, q, S.keep(b, c, acc)) : {Nat.add(Nat.add(PF.bit(b), S.cnt(r, us, p, q)), S.len(acc)) == _ : Nat}
      S.len_keep(b, c, S.cnt(r, us, p, q), acc)

# No smelter is missing on the drawing.
def drawn_all(+tiles: +List<B.Tile>, +a: D.Yes(B.apart(B.shift(tiles)))) -> D.Yes(Nat.is_le(PF.smelter_count(tiles), S.len(S.drawing(tiles)))):
  +cs = {S.cells(A.pred(S.box_w(tiles)), A.pred(S.box_h(tiles))) : +List<S.Cell>}
  %len_gather(cs, B.shift(tiles), S.base_x(tiles), S.base_y(tiles), Nil{}) : D.Yes(Nat.is_le(PF.smelter_count(tiles), _))
  %Equal.sym(Nat, Nat.add(S.cnt(cs, B.shift(tiles), S.base_x(tiles), S.base_y(tiles)), 0n), S.cnt(cs, B.shift(tiles), S.base_x(tiles), S.base_y(tiles)), A.add_zero(S.cnt(cs, B.shift(tiles), S.base_x(tiles), S.base_y(tiles)))) : D.Yes(Nat.is_le(PF.smelter_count(tiles), _))
  %S.count_shift(tiles) : D.Yes(Nat.is_le(_, S.cnt(cs, B.shift(tiles), S.base_x(tiles), S.base_y(tiles))))
  S.cnt_all(B.shift(tiles), cs, S.base_x(tiles), S.base_y(tiles), a, S.fits_all(tiles, B.bounds(tiles), S.boxed_all(tiles)))

def idle_or(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +lg: D.Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +v: S.Cell, +a: D.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: D.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +nv: D.Yes(S.node_in(tiles, v)), +k: Nat, +hm: D.Yes(Nat.is_le(k, C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))),
    c: D.Yes(Nat.is_le(2n+k, S.len(S.drawing(tiles)))) | D.Yes(Nat.is_lt(S.len(S.drawing(tiles)), 2n+k))) -> D.Yes(Nat.is_le(2n+k, S.len(S.drawing(tiles))) || Bool.not(D.two_lonely(S.drawing(tiles), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v))):
  match c:
    case Inl{y}:
      PF.or_l(Nat.is_le(2n+k, S.len(S.drawing(tiles))), Bool.not(D.two_lonely(S.drawing(tiles), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)), y)
    case Inr{+y}:
      PF.or_r(Nat.is_le(2n+k, S.len(S.drawing(tiles))), Bool.not(D.two_lonely(S.drawing(tiles), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)), Pl.not_i(D.two_lonely(S.drawing(tiles), S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v), z => first_no(S.drawing(tiles), w, h, tiles, ins, os, grid, q, lg, v, a, ok, nv, k, hm, 
        A.le_trans(S.smelters_of(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), S.len(S.drawing(tiles)), 1n+k, (%Equal.sym(Nat, B.smelters(tiles), PF.smelter_count(tiles), PF.smelters_are(tiles)) : D.Yes(Nat.is_le(_, S.len(S.drawing(tiles)))) drawn_all(tiles, PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a))), PF.lt_succ_e(S.len(S.drawing(tiles)), 1n+k, y)), S.drawn(tiles), z)))

def not_spare(vs: +List<S.Cell>, +k: Nat, +w: Nat, +h: Nat, +ss: +List<S.Cell>, +v: S.Cell, y: D.Yes(S.has(vs, v)), +f: D.Yes(D.spare_fits(k, w, h, ss, v)), +n: D.Yes(D.no_spare(vs, k, w, h, ss))) -> Empty:
  match vs:
    case Nil{}:
      A.false_true(y)
    case Con{+c, +r}:
      S.either(S.same(c, v), S.has(r, v), Empty, y,
        +e => Pl.not_yes(D.spare_fits(k, w, h, ss, c), Pl.and_l(Bool.not(D.spare_fits(k, w, h, ss, c)), D.no_spare(r, k, w, h, ss), n), (%Equal.sym(S.Cell, c, v, S.same_eq(c, v, e)) : D.Yes(D.spare_fits(k, w, h, ss, _)) f)),
        e => not_spare(r, k, w, h, ss, v, e, f, Pl.and_r(Bool.not(D.spare_fits(k, w, h, ss, c)), D.no_spare(r, k, w, h, ss), n)))

def spare_node(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +lg: D.Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +v: S.Cell, +a: D.Yes(B.apart(PF.ground(tiles, ins, os))), +ok: D.Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +ov: D.Yes(B.outlets_ok(os, tiles, B.bounds(tiles))), +nv: D.Yes(S.node_in(tiles, v)), +k: Nat, +hm: D.Yes(Nat.is_le(k, C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +wx: D.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles)))), +wy: D.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles)))), +so: D.Yes(B.some_outlet(os)), +cc: D.Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Coal{}))), +cs: D.Yes(Nat.is_lt(0n, B.inlets_of(ins, M.Sand{})))) -> D.Yes(D.spare_fits(1n+k, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v)):
  +w1 = {S.box_w(tiles) : Nat}
  +h1 = {S.box_h(tiles) : Nat}
  +ss = {S.drawing(tiles) : +List<S.Cell>}
  +o = {Nat.is_le(2n+k, S.len(ss)) || Bool.not(D.two_lonely(ss, w1, h1, ss, v)) : Bool}
  Pl.and_i(Bool.not(S.taken(ss, v)), D.two_rims(w1, h1, ss, v) && o, Pl.not_i(S.taken(ss, v), z => S.node_free(tiles, v, PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a), nv, z)),
    Pl.and_i(D.two_rims(w1, h1, ss, v), o, S.rims_all(tiles, ins, os, v, a, nv, wx, wy, so, ok, ov, cc, cs), idle_or(w, h, tiles, ins, os, grid, q, lg, v, a, ok, nv, k, hm, A.le_or_gt(2n+k, S.len(ss)))))

def more_tiles(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +k: Nat, +top: Nat, +tt: D.Yes(Nat.is_le(19n, top)), +areas: +List<Nat>, +left: +List<S.Drawing>, +cl: D.Clean(top, 1n+k, False{}, areas, left), +lg: D.Yes(B.legal(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +n: D.Yes(Nat.is_le(1n+k, PF.smelter_count(tiles))),
    +hm: D.Yes(Nat.is_le(k, C.makers(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))), +m: D.Yes(B.has_nat(areas, PF.area_of(B.bounds(tiles)))), +z: D.Yes(Nat.is_le(PF.area_of(B.bounds(tiles)), 39n)), +a: D.Yes(B.apart(PF.ground(tiles, ins, os))), c: S.NodeCell(tiles), f: S.Facts(tiles, ins, os)) ->
    D.Yes(S.listed(left, S.drawing(tiles))):
  (+v, r) = c
  (+nv, i) = r
  (+sm, f1) = f
  (+so, f2) = f1
  (+ok, f3) = f2
  (+ov, f4) = f3
  (c0, s0) = f4
  +wx = {S.wide_two(tiles, Pl.X{}, sm) : D.Yes(Nat.is_le(2n+PF.lo(Pl.X{}, B.bounds(tiles)), PF.hi(Pl.X{}, B.bounds(tiles))))}
  +wy = {S.wide_two(tiles, Pl.Y{}, sm) : D.Yes(Nat.is_le(2n+PF.lo(Pl.Y{}, B.bounds(tiles)), PF.hi(Pl.Y{}, B.bounds(tiles))))}
  PF.or_no(D.no_spare(S.cells(S.box_w(tiles), S.box_h(tiles)), 1n+k, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles)), S.listed(left, S.drawing(tiles)), Pl.not_i(D.no_spare(S.cells(S.box_w(tiles), S.box_h(tiles)), 1n+k, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles)), y =>
      not_spare(S.cells(S.box_w(tiles), S.box_h(tiles)), 1n+k, S.box_w(tiles), S.box_h(tiles), S.drawing(tiles), v, i, spare_node(w, h, tiles, ins, os, grid, q, lg, v, a, ok, ov, nv, k, hm, wx, wy, so, c0, s0), y)),
    Fi.box_met(tiles, top, tt, areas, 1n+k, False{}, left, cl, wx, wy, PF.apart_pre(B.shift(tiles), PF.outer(ins, os, B.shift(tiles)), a), n, m, z))

law more_left:
  for +d: B.Design
  for +q: Rate.Request
  for +k: Nat
  for +top: Nat
  for +tt: D.Yes(Nat.is_le(19n, top))
  for +areas: +List<Nat>
  for +left: +List<S.Drawing>
  for +cl: D.Clean(top, 1n+k, False{}, areas, left)
  for +lg: D.Yes(B.legal(d, q))
  for +p: D.Yes(Nat.is_lt(0n, PF.powered(d)))
  for +s: D.Yes(Nat.is_le(1n+k, S.smelters_of(d)))
  for +hm: D.Yes(Nat.is_le(k, C.makers(d)))
  for +m: D.Yes(B.has_nat(areas, PF.area(d)))
  for +z: D.Yes(Nat.is_le(PF.area(d), 39n))
  D.Yes(S.listed(left, S.drawing_of(d)))

def more_left(d, q, k, top, tt, areas, left, cl, lg, p, s, hm, m, z):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +os, +grid}:
      +e = {B.Design{B.Layout{w, h, tiles}, ins, os, grid} : B.Design}
      +a = {Pl.and_r(B.all_modelled(tiles), B.apart(PF.ground(tiles, ins, os)), Pl.and_l(B.placed(e), B.ports_ok(e, q), lg)) : D.Yes(B.apart(PF.ground(tiles, ins, os)))}
      more_tiles(w, h, tiles, ins, os, grid, q, k, top, tt, areas, left, cl, lg, (%PF.smelters_are(tiles) : {Nat.is_le(1n+k, _) == True{} : Bool} s), hm, m, z, a,
        S.node_cell(tiles, S.node_find(tiles, S.node_some(w, h, tiles, ins, os, grid, a, p))), S.facts(w, h, tiles, ins, os, grid, q, Pl.and_r(B.placed(e), B.ports_ok(e, q), lg)))
