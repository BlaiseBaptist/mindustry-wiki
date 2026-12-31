import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./FloorNeed.bend as N
import ./FloorSite.bend as V
import ./FluidLone.bend as Lo
import ./FluidMade.bend as Md
import ./FluidClock.bend as C
import ./FluidRoom.bend as X
import ./FluidSize.bend as Fz
import ./FluidTwinSize.bend as Tw
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenLiquids.bend as W
import ./GenPour.bend as Gp
import ./GenWetRecipes.bend as Rs
import ./KilnSize.bend as Z
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Timing.bend as T

# A single print that makes more than 200/11 oil a second (18.18) has 12 tiles or
# more. One spore press makes 18 a second, in the game's floats a hair more; between
# 18 and 200/11 nothing is said here.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- What one press makes ----


def sum_high(+a: U32, +b: U32, +c: U32, +e: {(a + b : U32) == c : U32}, +ta: M.No(T.tall32(a)), +tb: M.No(T.tall32(b))) -> T.Le(T.val(c), Nat.add(T.val(a), T.val(b))):
  %e : T.Le(T.val(_), Nat.add(T.val(a), T.val(b)))
  T.add_most(a, b, ta, tb)

def sum_low(+a: U32, +b: U32, +c: U32, +e: {(a + b : U32) == c : U32}, +ta: M.No(T.tall32(a)), +tb: M.No(T.tall32(b))) -> T.Le(Nat.add(T.val(a), T.val(b)), T.val(c)):
  %e : T.Le(Nat.add(T.val(a), T.val(b)), T.val(_))
  T.add_least(a, b, ta, tb)

def low_32() -> T.Le(32n, T.val(32)):
  {==}

def double(+a: Nat, +u: Nat, +h: T.Le(a, Nat.add(u, u))) -> T.Le(Nat.add(a, a), Nat.mul(4n, u)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{0n}}, T.Times{4n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{1n}}}, T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{1n}}}], [a, u], (h, (h, Unit{})), {==})

def one_up(+u: Nat) -> T.Le(Nat.mul(1n, u), u):
  A.le_of_eq(Nat.mul(1n, u), u, A.one_mul(u))

def twice(+n: Nat, +u: Nat, +a: Nat, +b: Nat, +h: T.Le(Nat.mul(n, u), a), +k: T.Le(Nat.add(a, a), b)) -> T.Le(Nat.mul(Nat.add(n, n), u), b):
  %Equal.sym(Nat, Nat.mul(Nat.add(n, n), u), Nat.add(Nat.mul(n, u), Nat.mul(n, u)), A.add_mul(n, n, u)) : T.Le(_, b)
  A.le_trans(Nat.add(Nat.mul(n, u), Nat.mul(n, u)), Nat.add(a, a), b, A.add_le_add(Nat.mul(n, u), a, Nat.mul(n, u), a, h, h), k)

def five_go(+u: Nat, +u2: Nat, +u4: Nat, +u5: Nat, +g: Nat, +o: Nat, +s: Nat, +a: T.Le(u2, Nat.add(u, u)), +b: T.Le(u4, Nat.add(u2, u2)), +c: T.Le(u5, Nat.add(u4, u)), +d: T.Le(Nat.add(g, o), s), +e: T.Le(s, u5)) -> T.Le(Nat.add(g, o), Nat.mul(5n, u)):
  +y = {A.le_trans(u4, Nat.add(u2, u2), Nat.mul(4n, u), b, double(u2, u, a)) : T.Le(u4, Nat.mul(4n, u))}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{5n, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{4n}, T.Plus{T.V{5n}, T.V{2n}}}, T.Claim{T.V{5n}, T.Times{4n, T.V{2n}}}], [g, o, u, s, u5, u4], (d, (e, (c, (y, Unit{})))), {==})

def tens(+u: Nat, +u2: Nat, +u4: Nat, +u8: Nat, +u16: Nat, +u32: Nat, +u64: Nat, +u96: Nat, +u98: Nat, +u99: Nat, +w: Nat, +a: T.Le(Nat.add(u, u), u2), +b: T.Le(Nat.add(u2, u2), u4), +c: T.Le(Nat.add(u4, u4), u8), +d: T.Le(Nat.add(u8, u8), u16), +e: T.Le(Nat.add(u16, u16), u32), +f: T.Le(Nat.add(u32, u32), u64),
  +g: T.Le(Nat.add(u64, u32), u96), +h: T.Le(Nat.add(u96, u2), u98), +i: T.Le(Nat.add(u98, u), u99), +j: T.Le(u99, w)) -> T.Le(Nat.mul(99n, u), w):
  +y4 = {twice(2n, u, u2, u4, twice(1n, u, u, u2, one_up(u), a), b) : T.Le(Nat.mul(4n, u), u4)}
  +y32 = {twice(16n, u, u16, u32, twice(8n, u, u8, u16, twice(4n, u, u4, u8, y4, c), d), e) : T.Le(Nat.mul(32n, u), u32)}
  T.lin(T.Claim{T.Times{99n, T.V{0n}}, T.V{1n}}, [T.Claim{T.Times{64n, T.V{0n}}, T.V{2n}}, T.Claim{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}, T.Claim{T.Times{32n, T.V{0n}}, T.V{3n}}, T.Claim{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}, T.Claim{T.Plus{T.V{0n}, T.V{0n}}, T.V{5n}}, T.Claim{T.Plus{T.V{6n}, T.V{0n}}, T.V{7n}}, T.Claim{T.V{7n}, T.V{1n}}], [u, w, u64, u32, u96, u2, u98, u99], (twice(32n, u, u32, u64, y32, f), (g, (y32, (h, (a, (i, (j, Unit{}))))))), {==})

def ends(+u: U32, +u2: U32, +u4: U32, +u5: U32, +g: U32, +s: U32, +e1: {(u + u : U32) == u2 : U32}, +e2: {(u2 + u2 : U32) == u4 : U32}, +e3: {(u4 + u : U32) == u5 : U32}, +e4: {(g + 32 : U32) == s : U32}, +t1: M.No(T.tall32(u)), +t2: M.No(T.tall32(u2)), +t4: M.No(T.tall32(u4)), +tg: M.No(T.tall32(g)), +l: T.Below(s, u5)) -> T.Le(Nat.add(T.val(g), 32n), Nat.mul(5n, T.val(u))):
  A.le_trans(Nat.add(T.val(g), 32n), Nat.add(T.val(g), T.val(32)), Nat.mul(5n, T.val(u)), A.add_le_add_l(T.val(g), 32n, T.val(32), low_32()),
    five_go(T.val(u), T.val(u2), T.val(u4), T.val(u5), T.val(g), T.val(32), T.val(s), sum_high(u, u, u2, e1, t1, t1), sum_high(u2, u2, u4, e2, t2, t2), sum_high(u4, u, u5, e3, t4, t1), sum_low(g, 32, s, e4, tg, {==}), T.le_val(s, u5, l)))

def goes(+u: U32, +u2: U32, +u4: U32, +u8: U32, +u16: U32, +u32: U32, +u64: U32, +u96: U32, +u98: U32, +u99: U32, +w: U32, +e1: {(u + u : U32) == u2 : U32}, +e2: {(u2 + u2 : U32) == u4 : U32}, +e3: {(u4 + u4 : U32) == u8 : U32}, +e4: {(u8 + u8 : U32) == u16 : U32}, +e5: {(u16 + u16 : U32) == u32 : U32}, +e6: {(u32 + u32 : U32) == u64 : U32}, +e7: {(u64 + u32 : U32) == u96 : U32}, +e8: {(u96 + u2 : U32) == u98 : U32}, +e9: {(u98 + u : U32) == u99 : U32},
  +t1: M.No(T.tall32(u)), +t2: M.No(T.tall32(u2)), +t3: M.No(T.tall32(u4)), +t4: M.No(T.tall32(u8)), +t5: M.No(T.tall32(u16)), +t6: M.No(T.tall32(u32)), +t7: M.No(T.tall32(u64)), +t8: M.No(T.tall32(u96)), +t9: M.No(T.tall32(u98)), +l: T.Below(u99, w)) -> T.Le(Nat.mul(99n, T.val(u)), T.val(w)):
  tens(T.val(u), T.val(u2), T.val(u4), T.val(u8), T.val(u16), T.val(u32), T.val(u64), T.val(u96), T.val(u98), T.val(u99), T.val(w), sum_low(u, u, u2, e1, t1, t1), sum_low(u2, u2, u4, e2, t2, t2), sum_low(u4, u4, u8, e3, t3, t3), sum_low(u8, u8, u16, e4, t4, t4), sum_low(u16, u16, u32, e5, t5, t5), sum_low(u32, u32, u64, e6, t6, t6), sum_low(u64, u32, u96, e7, t7, t6), sum_low(u96, u2, u98, e8, t8, t2), sum_low(u98, u, u99, e9, t9, t1), T.le_val(u99, w, l))

# A craft is 99 parts of 5368716 or more, and a tick at most 5.
def tick_parts() -> T.Le(Nat.add(T.val(26843546), 32n), Nat.mul(5n, T.val(5368716))):
  ends(5368716, 10737432, 21474864, 26843580, 26843546, 26843578, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})

def craft_parts() -> T.Le(Nat.mul(99n, T.val(5368716)), T.val(536870912)):
  goes(5368716, 10737432, 21474864, 42949728, 85899456, 171798912, 343597824, 515396736, 526134168, 531502884, 536870912, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})

# ---- What it comes to a second ----

def cancel(+a: Nat, +b: Nat, u: Nat, +pos: Yes(Nat.is_lt(0n, u)), +h: T.Le(Nat.mul(a, u), Nat.mul(b, u))) -> T.Le(a, b):
  match u:
    case 0n:
      Empty.absurd(T.Le(a, b), M.clash(pos))
    case 1n+c:
      Rate.le_mul_cancel(a, b, c, h)

def nine(+n: Nat, +q: Nat, +h: T.Le(Nat.mul(n, 99n), Nat.mul(5n, Nat.mul(360n, q)))) -> T.Le(Nat.mul(n, 11n), Nat.mul(200n, q)):
  %A.mul_comm(11n, n) : T.Le(_, Nat.mul(200n, q))
  Rate.le_mul_cancel(Nat.mul(11n, n), Nat.mul(200n, q), 8n,
    (%A.mul_comm(9n, Nat.mul(11n, n)) : T.Le(_, Nat.mul(Nat.mul(200n, q), 9n))
      (%A.mul_comm(9n, Nat.mul(200n, q)) : T.Le(Nat.mul(9n, Nat.mul(11n, n)), _)
        T.lin(T.Claim{T.Times{9n, T.Times{11n, T.V{0n}}}, T.Times{9n, T.Times{200n, T.V{1n}}}}, [T.Claim{T.Times{99n, T.V{0n}}, T.Times{5n, T.Times{360n, T.V{1n}}}}], [n, q],
          ((%A.mul_comm(n, 99n) : T.Le(_, Nat.mul(5n, Nat.mul(360n, q))); h), Unit{}), {==}))))

def per_second(+n: Nat, +q: Nat, +u: Nat, +v: Nat, +p: Nat, +d: Nat, +pos: Yes(Nat.is_lt(0n, u)), +a: T.Le(Nat.mul(99n, u), v), +b: T.Le(p, Nat.mul(5n, u)), +c: T.Le(d, Nat.mul(360n, q)), +h: T.Le(Nat.mul(n, v), Nat.mul(d, Nat.mul(1n, p)))) -> T.Le(Nat.mul(n, 11n), Nat.mul(200n, q)):
  +k = {Nat.mul(360n, q) : Nat}
  +h1 = {(%A.one_mul(p) : T.Le(Nat.mul(n, v), Nat.mul(d, _)); h) : T.Le(Nat.mul(n, v), Nat.mul(d, p))}
  +h2 = {A.le_trans(Nat.mul(n, Nat.mul(99n, u)), Nat.mul(n, v), Nat.mul(k, Nat.mul(5n, u)), A.mul_le_mul_l(n, Nat.mul(99n, u), v, a), A.le_trans(Nat.mul(n, v), Nat.mul(d, p), Nat.mul(k, Nat.mul(5n, u)), h1, A.mul_le_mul(d, k, p, Nat.mul(5n, u), c, b))) : T.Le(Nat.mul(n, Nat.mul(99n, u)), Nat.mul(k, Nat.mul(5n, u)))}
  nine(n, q, (%A.mul_comm(k, 5n) : T.Le(Nat.mul(n, 99n), _)
    cancel(Nat.mul(n, 99n), Nat.mul(k, 5n), u, pos,
      (%Equal.sym(Nat, Nat.mul(Nat.mul(n, 99n), u), Nat.mul(n, Nat.mul(99n, u)), A.mul_assoc(n, 99n, u)) : T.Le(_, Nat.mul(Nat.mul(k, 5n), u))
        (%Equal.sym(Nat, Nat.mul(Nat.mul(k, 5n), u), Nat.mul(k, Nat.mul(5n, u)), A.mul_assoc(k, 5n, u)) : T.Le(Nat.mul(n, Nat.mul(99n, u)), _)
          h2)))))

def den_is(+p: Nat) -> T.Le(1n+Nat.add(Nat.add(Nat.mul(5n, 1n+p), p), Nat.mul(59n, 1n+Nat.add(Nat.mul(5n, 1n+p), p))), Nat.mul(360n, 1n+p)):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.Plus{T.Times{5n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{0n}}, T.Times{59n, T.Plus{T.K{1n}, T.Plus{T.Times{5n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{0n}}}}}}, T.Times{360n, T.Plus{T.K{1n}, T.V{0n}}}}, [], [p], Unit{}, {==})

# What one press can never pass: 200/11 a second.
def most() -> Rate.Rate:
  Rate.Rate{200n, 10n}

def some_parts(+u: U32, +l: T.Below(32, u)) -> Yes(Nat.is_lt(0n, T.val(u))):
  A.lt_of_succ_le(0n, T.val(u), A.le_trans(1n, 32n, T.val(u), {==}, A.le_trans(32n, T.val(32), T.val(u), low_32(), T.le_val(32, u, l))))

def in_rate_of(w: Rate.Rate, +gain: U32, +whole: U32, +u: U32, +l: T.Below(32, u), +a: T.Le(Nat.mul(99n, T.val(u)), T.val(whole)), +b: T.Le(Nat.add(T.val(gain), 32n), Nat.mul(5n, T.val(u))),
  h: Lo.Fits(Rate.per_tick(L.times(Gp.crafts_for(Rs.oil()), w)), 1n, Lo.Gear{gain, whole})) -> Yes(Rate.is_le(w, most())):
  match w:
    case Rate.Rate{+n, +p}:
      +d = {1n+Nat.add(Nat.add(Nat.mul(5n, 1n+p), p), Nat.mul(59n, 1n+Nat.add(Nat.mul(5n, 1n+p), p))) : Nat}
      per_second(n, 1n+p, T.val(u), T.val(whole), Nat.add(T.val(gain), 32n), d, some_parts(u, l), a, b, den_is(p),
        (%A.one_mul(n) : T.Le(Nat.mul(_, T.val(whole)), Nat.mul(d, Nat.mul(1n, Nat.add(T.val(gain), 32n))))
          h))

def in_rate(w: Rate.Rate, h: Lo.Fits(Rate.per_tick(L.times(Gp.crafts_for(Rs.oil()), w)), 1n, Lo.Gear{26843546, 536870912})) -> Yes(Rate.is_le(w, most())):
  in_rate_of(w, 26843546, 536870912, 5368716, {==}, craft_parts(), tick_parts(), h)

# ---- The design's own rates are an offer ----

def kept(+q: L.Request, +d: G.Design, +n: Nat, +l: B.Luck, k: Gp.keeps_any(q, d, n)) -> Gp.holds(q, n, d, L.asked(d), l):
  +e = {N.supplied_none(d) : {L.supplied(d, Nil{}) == d : G.Design}}
  %e : Gp.holds(q, n, _, L.asked(_), l)
  k(Nil{}, Nil{}, N.offer_none(L.inlets(d), Nil{}, G.tiles_of(d), L.split(q, Nat.sub(n, 1n))), N.offer_none(L.inlets(d), Nil{}, G.tiles_of(d), L.split(q, Nat.sub(n, 1n))),
    N.suits_self(L.inlets(L.supplied(d, Nil{}))), l)

def print_twelve(+w: Rate.Rate, +bs: +List<Rate.Rate>, +wide: Nat, +high: Nat, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +ps: +List<W.Pipes>, +ss: +List<W.Source>, +d: P.Outlet, +want: Yes(Nat.is_lt(0n, Rate.num(w))), +off: Yes(Gp.drained(Gp.Well{W.Wet{G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, ps, ss}, d})),
  +laid: Yes(W.laid(Rs.oil_drinks(), W.Wet{G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, ps, ss})), +h: Yes(Gp.legal(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, L.Request{Rs.oil(), w, bs})), +both: T.Le(2n, X.held(0n, ts))) -> T.Le(12n, F.area_of(W.around_all(ps, L.bounds(ts)))):
  +rec = {Rs.oil() : G.Recipe}
  +q = {L.Request{Rs.oil(), w, bs} : L.Request}
  +b = {L.bounds(ts) : B.Bounds}
  +sup = {L.supplied_ok(G.kinds_of(rec), 0n, ins, q) : Bool}
  +front = {Z.left(L.all_known(ts, rec) && G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), Gp.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q) && sup, h) : Yes(L.all_known(ts, rec) && G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}))}
  +rest = {Z.right(L.all_known(ts, rec) && G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), Gp.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q) && sup, h) : Yes(Gp.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q) && sup)}
  +kn = {Z.left(L.all_known(ts, rec), G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), front) : Yes(L.all_known(ts, rec))}
  +G5 = {P.distinct(grid) && L.all_nodes(grid, ts) : Bool}
  +G4 = {(B.some_link(grid) || Bool.not(L.needs_power(ts))) && G5 : Bool}
  +G3 = {L.outlets_ok(outs, ts, b) && G4 : Bool}
  +G2 = {L.inlets_ok(ins, rec, ts, b) && G3 : Bool}
  +G1 = {Bool.not(B.some_outlet(outs)) && G2 : Bool}
  +G0 = {Nat.is_lt(0n, L.makers(ts)) && G1 : Bool}
  +p0 = {Z.right(B.box_ok(b), G0, Z.left(Gp.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q), sup, rest)) : Yes(G0)}
  +p1 = {Z.right(Nat.is_lt(0n, L.makers(ts)), G1, p0) : Yes(G1)}
  +p2 = {Z.right(Bool.not(B.some_outlet(outs)), G2, p1) : Yes(G2)}
  +p3 = {Z.right(L.inlets_ok(ins, rec, ts, b), G3, p2) : Yes(G3)}
  +p4 = {Z.right(L.outlets_ok(outs, ts, b), G4, p3) : Yes(G4)}
  +p5 = {Z.right(B.some_link(grid) || Bool.not(L.needs_power(ts)), G5, p4) : Yes(G5)}
  +some = {Z.left(Nat.is_lt(0n, L.makers(ts)), G1, p0) : Yes(Nat.is_lt(0n, L.makers(ts)))}
  +sd = {Fz.sides(ts, C.Oil{}, kn) : Yes(X.all_sided(ts, 2n))}
  +pw = {Fz.powers(ts, C.Oil{}, kn, some) : M.Both(T.Le(1n, X.held(0n, ts)), Yes(L.needs_power(ts)))}
  +node = {Fz.node_there(ts, Z.linked(grid, ts, Z.granted(B.some_link(grid), L.needs_power(ts), M.snd(T.Le(1n, X.held(0n, ts)), Yes(L.needs_power(ts)), pw), Z.left(B.some_link(grid) || Bool.not(L.needs_power(ts)), G5, p4)), Z.right(P.distinct(grid), L.all_nodes(grid, ts), p5))) : T.Le(1n, X.held(1n, ts))}
  +port = {Fz.port_there(ins, ts, b, Z.supply(ins, ts, q, 0n, Z.left(L.inlets_ok(ins, rec, ts, b), G3, p2), Fz.needs(C.Oil{}, w, bs, want), Fz.comes(C.Oil{}, w, bs, ins, Z.right(Gp.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q), sup, rest)))) : T.Le(1n, X.held(2n, ts))}
  +A2 = {G.apart(List.append(&2, G.Tile, G.shift(W.feet(ps)), G.places_of(G.site(G.Design{G.Layout{wide, high, ts}, ins, outs, grid})))) : Bool}
  +A3 = {W.drinks_ok(Rs.oil_drinks(), ss, ps, ts, W.around_all(ps, L.bounds(ts))) : Bool}
  +in = {Z.right(B.box_ok(W.around_all(ps, L.bounds(ts))) && W.ports_out(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, W.around_all(ps, L.bounds(ts))), (A2 && W.links_ok(ps, ps)) && A3, laid) : Yes((A2 && W.links_ok(ps, ps)) && A3)}
  +ap = {Z.left(A2, W.links_ok(ps, ps), Z.left(A2 && W.links_ok(ps, ps), A3, in)) : Yes(A2)}
  +ld = {G.leads(ins, G.shift(ts), G.tlen(G.shift(ts))) : G.Leads}
  +dr = {G.drains(outs, G.shift(ts)) : G.Drains}
  +all = {X.whole(ps, ts, List.append(&2, G.Tile, G.extra_of(ld), List.append(&2, G.Tile, G.drain_extra(dr), List.append(&2, G.Tile, G.backs(G.grouped(G.leads_of(ld))), G.voids_of(dr)))), ap) : T.Le(Nat.add(X.mass(W.feet(ps)), X.mass(ts)), F.area_of(W.around_all(ps, L.bounds(ts))))}
  +sum = {Tw.summed(ts, ps, F.area_of(W.around_all(ps, L.bounds(ts))), sd, both, node, port, X.one_pipe(ps, Fz.piped(ps, G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, ss, d, some, off)), all) : T.Le(11n, F.area_of(W.around_all(ps, L.bounds(ts))))}
  +rm = {Fz.roomy(ts, 2n, W.around_all(ps, L.bounds(ts)), X.tiles_in(ps, ts, L.bounds(ts), X.in_bounds(ts)), sd, some) : Fz.Roomy(W.around_all(ps, L.bounds(ts)), 2n)}
  %X.area_is(W.around_all(ps, L.bounds(ts))) : T.Le(12n, _)
  Tw.eleven(X.wide(W.around_all(ps, L.bounds(ts))), X.high(W.around_all(ps, L.bounds(ts))), M.fst(T.Le(2n, X.wide(W.around_all(ps, L.bounds(ts)))), T.Le(2n, X.high(W.around_all(ps, L.bounds(ts)))), rm), M.snd(T.Le(2n, X.wide(W.around_all(ps, L.bounds(ts)))), T.Le(2n, X.high(W.around_all(ps, L.bounds(ts)))), rm),
    (%Equal.sym(Nat, Nat.mul(X.wide(W.around_all(ps, L.bounds(ts))), X.high(W.around_all(ps, L.bounds(ts)))), F.area_of(W.around_all(ps, L.bounds(ts))), X.area_is(W.around_all(ps, L.bounds(ts)))) : T.Le(11n, _)
      sum))

# ---- Two presses ----

def slow_ins(+q: L.Request, +wide: Nat, +high: Nat, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +h: Yes(Gp.legal(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q))) -> Yes(N.calm_ins(ins)):
  +b = {L.bounds(ts) : B.Bounds}
  +r = {L.recipe_of(q) : G.Recipe}
  +G4 = {(B.some_link(grid) || Bool.not(L.needs_power(ts))) && (P.distinct(grid) && L.all_nodes(grid, ts)) : Bool}
  +G3 = {L.outlets_ok(outs, ts, b) && G4 : Bool}
  +G2 = {L.inlets_ok(ins, r, ts, b) && G3 : Bool}
  +G1 = {Bool.not(B.some_outlet(outs)) && G2 : Bool}
  +sup = {L.supplied_ok(G.kinds_of(r), 0n, ins, q) : Bool}
  N.inlets_calm(ins, r, ts, b, Z.left(L.inlets_ok(ins, r, ts, b), G3, Z.right(Bool.not(B.some_outlet(outs)), G2, Z.right(Nat.is_lt(0n, L.makers(ts)), G1, Z.right(B.box_ok(b), Nat.is_lt(0n, L.makers(ts)) && G1,
    Z.left(Gp.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q), sup, Z.right(L.all_known(ts, r) && G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), Gp.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q) && sup, h)))))))

def one_most(+w: Rate.Rate, +bs: +List<Rate.Rate>, +wide: Nat, +high: Nat, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +lg: Yes(Gp.legal(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, L.Request{Rs.oil(), M.share(w, 0n), L.shares(bs, 0n)})), keeps: Gp.keeps_any(L.Request{Rs.oil(), w, bs}, G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, 1n), +few: T.Le(X.held(0n, ts), 1n)) -> Yes(Rate.is_le(w, most())):
  +kn = {Z.left(L.all_known(ts, Rs.oil()), G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), Z.left(L.all_known(ts, Rs.oil()) && G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), Gp.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, L.Request{Rs.oil(), M.share(w, 0n), L.shares(bs, 0n)}) && L.supplied_ok(G.kinds_of(Rs.oil()), 0n, ins, L.Request{Rs.oil(), M.share(w, 0n), L.shares(bs, 0n)}), lg)) : Yes(L.all_known(ts, Rs.oil()))}
  in_rate(w, Lo.sums(Rate.per_tick(L.times(Gp.crafts_for(Rs.oil()), w)), 1n, L.asked(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), G.aim(Gp.name_in(G.makers_of(Rs.oil())), L.start(G.Job{Rs.oil(), G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, M.Float{}, B.Luck{Nil{}, Nil{}}})), Lo.place_of(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), Lo.Gear{26843546, 536870912},
    N.asked_slow(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, slow_ins(L.Request{Rs.oil(), M.share(w, 0n), L.shares(bs, 0n)}, wide, high, ts, ins, outs, grid, lg)), {==}, {==}, Lo.start_alone(Rs.oil(), G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, B.Luck{Nil{}, Nil{}}, Lo.Gear{26843546, 536870912}, Gp.name_in(G.makers_of(Rs.oil())), kn, {==}, few), kept(L.Request{Rs.oil(), w, bs}, G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, 1n, B.Luck{Nil{}, Nil{}}, keeps)))

def two_or(+w: Rate.Rate, +bs: +List<Rate.Rate>, +wide: Nat, +high: Nat, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +lg: Yes(Gp.legal(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, L.Request{Rs.oil(), M.share(w, 0n), L.shares(bs, 0n)})), keeps: Gp.keeps_any(L.Request{Rs.oil(), w, bs}, G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, 1n), +more: {Rate.is_le(w, most()) == False{} : Bool},
  o: {Nat.is_lt(X.held(0n, ts), 2n) == True{} : Bool} | {Nat.is_le(2n, X.held(0n, ts)) == True{} : Bool}) -> T.Le(2n, X.held(0n, ts)):
  match o:
    case Inr{ge}:
      ge
    case Inl{lt}:
      Empty.absurd(T.Le(2n, X.held(0n, ts)), A.true_false(Equal.trans(Bool, True{}, Rate.is_le(w, most()), False{}, Equal.sym(Bool, Rate.is_le(w, most()), True{}, one_most(w, bs, wide, high, ts, ins, outs, grid, lg, keeps, A.succ_le_of_lt(X.held(0n, ts), 2n, lt))), more)))

# A SINGLE PRINT THAT MAKES MORE THAN 200/11 OIL A SECOND HAS 12 TILES OR MORE.
# Small and large nodes are allowed.
law two_presses_size:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for +there: +List<Rate.Rate>
  for +want: Yes(Nat.is_lt(0n, Rate.num(w)))
  for +more: {Rate.is_le(w, most()) == False{} : Bool}
  for d: Gp.Well
  for h: Gp.works(W.Order{L.Request{Rs.oil(), w, bs}, Rs.oil_drinks(), there}, d, 1n)
  Yes(Nat.is_le(12n, Gp.area(d)))

def two_presses_size(w, bs, there, want, more, d, h):
  match d:
    case Gp.Well{W.Wet{G.Design{G.Layout{+wide, +high, +ts}, +ins, +outs, +grid}, +ps, +ss}, +dr}:
      (+pl, rest) = h
      (+lg, keeps) = rest
      +x = {W.Wet{G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, ps, ss} : W.Wet}
      +E1 = {W.enough(Rs.oil_drinks(), ss, there, M.share(w, 0n), 0n) : Bool}
      +E2 = {Rate.is_le(M.share(w, 0n), W.most()) : Bool}
      +a = {Z.left(W.laid(Rs.oil_drinks(), x) && E1, Gp.drained(Gp.Well{x, dr}) && E2, pl) : Yes(W.laid(Rs.oil_drinks(), x) && E1)}
      +c = {Z.right(W.laid(Rs.oil_drinks(), x) && E1, Gp.drained(Gp.Well{x, dr}) && E2, pl) : Yes(Gp.drained(Gp.Well{x, dr}) && E2)}
      print_twelve(M.share(w, 0n), L.shares(bs, 0n), wide, high, ts, ins, outs, grid, ps, ss, dr, Fz.shared_pos(w, 0n, want), Z.left(Gp.drained(Gp.Well{x, dr}), E2, c), Z.left(W.laid(Rs.oil_drinks(), x), E1, a), lg,
        two_or(w, bs, wide, high, ts, ins, outs, grid, lg, keeps, more, A.lt_or_ge(X.held(0n, ts), 2n)))
