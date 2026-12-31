import Base
import ./Arith.bend as A
import ./Behind.bend as H
import ./Drift.bend as Dr
import ./GateBelt.bend as Gb
import ./GateDoor.bend as Gd
import ./GatePrint.bend as Gp
import ./Machine.bend as M
import ./Rate.bend as R
import ./ThreeFeed.bend as Fe
import ./Timing.bend as T

# What GateDawn.Firm asks for: the measures of the two kinds of belt, and that the
# request is between 30/19 and 2 silicon a second. explore/gate/gen/feed.py writes this file.

# ---- Sums of steps ----
# A number never stands under T.val in a law's body: the checker would count it.

def self_low(+a: U32) -> T.Le(Nat.mul(1n, T.val(a)), T.val(a)):
  A.le_of_eq(Nat.mul(1n, T.val(a)), T.val(a), A.one_mul(T.val(a)))

def join_low(+a: U32, +b: U32, +c: U32, +v: Nat, +k: Nat, +j: Nat, +e: {(a + b : U32) == c : U32}, +ta: M.No(T.tall32(a)), +tb: M.No(T.tall32(b)), +x: T.Le(Nat.mul(k, v), T.val(a)), +y: T.Le(Nat.mul(j, v), T.val(b))) ->
    T.Le(Nat.mul(Nat.add(k, j), v), T.val(c)):
  %e : T.Le(Nat.mul(Nat.add(k, j), v), T.val(_))
  %Equal.sym(Nat, Nat.mul(Nat.add(k, j), v), Nat.add(Nat.mul(k, v), Nat.mul(j, v)), A.add_mul(k, j, v)) : T.Le(_, T.val((a + b : U32)))
  A.le_trans(Nat.add(Nat.mul(k, v), Nat.mul(j, v)), Nat.add(T.val(a), T.val(b)), T.val((a + b : U32)), A.add_le_add(Nat.mul(k, v), T.val(a), Nat.mul(j, v), T.val(b), x, y), T.add_least(a, b, ta, tb))

# k steps from p reach o.
def reach(+o: U32, +p: U32, +a: U32, +c: U32, +w: Nat, +e: {(p + a : U32) == c : U32}, +tp: M.No(T.tall32(p)), +ta: M.No(T.tall32(a)), +x: T.Le(T.val(a), w), +le: T.Below(o, c)) -> T.Le(T.val(o), Nat.add(T.val(p), w)):
  A.le_trans(T.val(o), T.val(c), Nat.add(T.val(p), w), T.le_val(o, c, le), (%e : T.Le(T.val(_), Nat.add(T.val(p), w))
    A.le_trans(T.val((p + a : U32)), Nat.add(T.val(p), T.val(a)), Nat.add(T.val(p), w), T.add_most(p, a, tp, ta), A.add_le_add_l(T.val(p), T.val(a), w, x))))

# k steps and p fit on o.
def fits(+o: U32, +p: U32, +a: U32, +c: U32, +w: Nat, +e: {(a + p : U32) == c : U32}, +ta: M.No(T.tall32(a)), +tp: M.No(T.tall32(p)), +x: T.Le(w, T.val(a)), +le: T.Below(c, o)) -> T.Le(Nat.add(w, T.val(p)), T.val(o)):
  A.le_trans(Nat.add(w, T.val(p)), T.val(c), T.val(o), (%e : T.Le(Nat.add(w, T.val(p)), T.val(_))
    A.le_trans(Nat.add(w, T.val(p)), Nat.add(T.val(a), T.val(p)), T.val((a + p : U32)), A.add_le_add_r(w, T.val(a), T.val(p), x), T.add_least(a, p, ta, tp))), T.le_val(c, o, le))

def past_96(+x: U32, +y: U32, +z: U32, +tx: M.No(T.tall32(x)), +ty: M.No(T.tall32(y)), +tz: M.No(T.tall32(z)), +h: T.Below((x + 96 : U32), (y + z : U32))) -> T.Le(Nat.add(T.val(x), 96n), Nat.add(T.val(y), T.val(z))):
  Fe.under_sum(T.val(x), 96n, T.val(96), Nat.add(T.val(y), T.val(z)), Fe.most_96(), A.le_trans(Nat.add(T.val(x), T.val(96)), T.val((x + 96 : U32)), Nat.add(T.val(y), T.val(z)), T.add_least(x, 96, tx, {==}),
    A.le_trans(T.val((x + 96 : U32)), T.val((y + z : U32)), Nat.add(T.val(y), T.val(z)), T.le_val((x + 96 : U32), (y + z : U32), h), T.add_most(y, z, ty, tz))))

def room_quick(+q: U32, +a2: U32, +a3: U32, +a4: U32, +a8: U32, +e2: {(q + q : U32) == a2 : U32}, +e3: {(a2 + q : U32) == a3 : U32}, +e4: {(a2 + a2 : U32) == a4 : U32}, +e8: {(a4 + a4 : U32) == a8 : U32}, +t1: M.No(T.tall32(q)), +t2: M.No(T.tall32(a2)), +t3: M.No(T.tall32(a3)), +t4: M.No(T.tall32(a4)), +t8: M.No(T.tall32(a8)), +o: U32, +g: U32, +c: U32, +ec: {(g + a8 : U32) == c : U32}, +tg: M.No(T.tall32(g)), +lec: T.Below(o, c), +pp: U32, +d: U32, +ed: {(pp + a3 : U32) == d : U32}, +tpp: M.No(T.tall32(pp)), +led: T.Below(o, d)) -> Gd.Room(o, g, pp, T.val(q), 5n, 3n, 8n):
  +x2 = {Fe.once_is(q, q, a2, T.val(q), 1n, 1n, e2, t1, t1, Fe.self(q), Fe.self(q)) : T.Le(T.val(a2), Nat.mul(2n, T.val(q)))}
  +x3 = {Fe.once_is(a2, q, a3, T.val(q), 2n, 1n, e3, t2, t1, x2, Fe.self(q)) : T.Le(T.val(a3), Nat.mul(3n, T.val(q)))}
  +x4 = {Fe.once_is(a2, a2, a4, T.val(q), 2n, 2n, e4, t2, t2, x2, x2) : T.Le(T.val(a4), Nat.mul(4n, T.val(q)))}
  +x8 = {Fe.once_is(a4, a4, a8, T.val(q), 4n, 4n, e8, t4, t4, x4, x4) : T.Le(T.val(a8), Nat.mul(8n, T.val(q)))}
  (reach(o, g, a8, c, Nat.mul(8n, T.val(q)), ec, tg, t8, x8, lec), (reach(o, pp, a3, d, Nat.mul(3n, T.val(q)), ed, tpp, t3, x3, led), {==}))

def room_slow(+q: U32, +a2: U32, +a4: U32, +a6: U32, +a8: U32, +a16: U32, +a18: U32, +e2: {(q + q : U32) == a2 : U32}, +e4: {(a2 + a2 : U32) == a4 : U32}, +e6: {(a4 + a2 : U32) == a6 : U32}, +e8: {(a4 + a4 : U32) == a8 : U32}, +e16: {(a8 + a8 : U32) == a16 : U32}, +e18: {(a16 + a2 : U32) == a18 : U32}, +t1: M.No(T.tall32(q)), +t2: M.No(T.tall32(a2)), +t4: M.No(T.tall32(a4)), +t6: M.No(T.tall32(a6)), +t8: M.No(T.tall32(a8)), +t16: M.No(T.tall32(a16)), +t18: M.No(T.tall32(a18)), +o: U32, +g: U32, +c: U32, +ec: {(g + a18 : U32) == c : U32}, +tg: M.No(T.tall32(g)), +lec: T.Below(o, c), +pp: U32, +d: U32, +ed: {(pp + a6 : U32) == d : U32}, +tpp: M.No(T.tall32(pp)), +led: T.Below(o, d)) -> Gd.Room(o, g, pp, T.val(q), 12n, 6n, 18n):
  +x2 = {Fe.once_is(q, q, a2, T.val(q), 1n, 1n, e2, t1, t1, Fe.self(q), Fe.self(q)) : T.Le(T.val(a2), Nat.mul(2n, T.val(q)))}
  +x4 = {Fe.once_is(a2, a2, a4, T.val(q), 2n, 2n, e4, t2, t2, x2, x2) : T.Le(T.val(a4), Nat.mul(4n, T.val(q)))}
  +x6 = {Fe.once_is(a4, a2, a6, T.val(q), 4n, 2n, e6, t4, t2, x4, x2) : T.Le(T.val(a6), Nat.mul(6n, T.val(q)))}
  +x8 = {Fe.once_is(a4, a4, a8, T.val(q), 4n, 4n, e8, t4, t4, x4, x4) : T.Le(T.val(a8), Nat.mul(8n, T.val(q)))}
  +x16 = {Fe.once_is(a8, a8, a16, T.val(q), 8n, 8n, e16, t8, t8, x8, x8) : T.Le(T.val(a16), Nat.mul(16n, T.val(q)))}
  +x18 = {Fe.once_is(a16, a2, a18, T.val(q), 16n, 2n, e18, t16, t2, x16, x2) : T.Le(T.val(a18), Nat.mul(18n, T.val(q)))}
  (reach(o, g, a18, c, Nat.mul(18n, T.val(q)), ec, tg, t18, x18, lec), (reach(o, pp, a6, d, Nat.mul(6n, T.val(q)), ed, tpp, t6, x6, led), {==}))

def mid_slow(+q: U32, +a2: U32, +a4: U32, +a8: U32, +a16: U32, +e2: {(q + q : U32) == a2 : U32}, +e4: {(a2 + a2 : U32) == a4 : U32}, +e8: {(a4 + a4 : U32) == a8 : U32}, +e16: {(a8 + a8 : U32) == a16 : U32}, +t1: M.No(T.tall32(q)), +t2: M.No(T.tall32(a2)), +t4: M.No(T.tall32(a4)), +t8: M.No(T.tall32(a8)), +t16: M.No(T.tall32(a16)), +o: U32, +md: U32, +c: U32, +ec: {(md + a16 : U32) == c : U32}, +tmd: M.No(T.tall32(md)), +lec: T.Below(o, c)) -> Dr.Near(o, md, Nat.mul(16n, T.val(q))):
  +x2 = {Fe.once_is(q, q, a2, T.val(q), 1n, 1n, e2, t1, t1, Fe.self(q), Fe.self(q)) : T.Le(T.val(a2), Nat.mul(2n, T.val(q)))}
  +x4 = {Fe.once_is(a2, a2, a4, T.val(q), 2n, 2n, e4, t2, t2, x2, x2) : T.Le(T.val(a4), Nat.mul(4n, T.val(q)))}
  +x8 = {Fe.once_is(a4, a4, a8, T.val(q), 4n, 4n, e8, t4, t4, x4, x4) : T.Le(T.val(a8), Nat.mul(8n, T.val(q)))}
  +x16 = {Fe.once_is(a8, a8, a16, T.val(q), 8n, 8n, e16, t8, t8, x8, x8) : T.Le(T.val(a16), Nat.mul(16n, T.val(q)))}
  reach(o, md, a16, c, Nat.mul(16n, T.val(q)), ec, tmd, t16, x16, lec)

def teen_slow(+q: U32, +a2: U32, +a4: U32, +a8: U32, +a16: U32, +a17: U32, +e2: {(q + q : U32) == a2 : U32}, +e4: {(a2 + a2 : U32) == a4 : U32}, +e8: {(a4 + a4 : U32) == a8 : U32}, +e16: {(a8 + a8 : U32) == a16 : U32}, +e17: {(a16 + q : U32) == a17 : U32}, +t1: M.No(T.tall32(q)), +t2: M.No(T.tall32(a2)), +t4: M.No(T.tall32(a4)), +t8: M.No(T.tall32(a8)), +t16: M.No(T.tall32(a16)), +t17: M.No(T.tall32(a17)), +o: U32, +g: U32, +c: U32, +ec: {(a17 + g : U32) == c : U32}, +tg: M.No(T.tall32(g)), +lec: T.Below(c, o)) -> T.Le(Nat.add(Nat.mul(17n, T.val(q)), T.val(g)), T.val(o)):
  +x2 = {join_low(q, q, a2, T.val(q), 1n, 1n, e2, t1, t1, self_low(q), self_low(q)) : T.Le(Nat.mul(2n, T.val(q)), T.val(a2))}
  +x4 = {join_low(a2, a2, a4, T.val(q), 2n, 2n, e4, t2, t2, x2, x2) : T.Le(Nat.mul(4n, T.val(q)), T.val(a4))}
  +x8 = {join_low(a4, a4, a8, T.val(q), 4n, 4n, e8, t4, t4, x4, x4) : T.Le(Nat.mul(8n, T.val(q)), T.val(a8))}
  +x16 = {join_low(a8, a8, a16, T.val(q), 8n, 8n, e16, t8, t8, x8, x8) : T.Le(Nat.mul(16n, T.val(q)), T.val(a16))}
  +x17 = {join_low(a16, q, a17, T.val(q), 16n, 1n, e17, t16, t1, x16, self_low(q)) : T.Le(Nat.mul(17n, T.val(q)), T.val(a17))}
  fits(o, g, a17, c, Nat.mul(17n, T.val(q)), ec, t17, tg, x17, lec)

def far_slow(+q: U32, +a2: U32, +a4: U32, +a8: U32, +e2: {(q + q : U32) == a2 : U32}, +e4: {(a2 + a2 : U32) == a4 : U32}, +e8: {(a4 + a4 : U32) == a8 : U32}, +t1: M.No(T.tall32(q)), +t2: M.No(T.tall32(a2)), +t4: M.No(T.tall32(a4)), +t8: M.No(T.tall32(a8)), +o: U32, +s2: U32, +c: U32, +ec: {(a8 + s2 : U32) == c : U32}, +ts2: M.No(T.tall32(s2)), +lec: T.Below(c, o), +sg: U32, +lt: T.Under(sg, s2)) -> T.Le(Nat.add(1n+T.val(sg), Nat.mul(8n, T.val(q))), T.val(o)):
  +x2 = {join_low(q, q, a2, T.val(q), 1n, 1n, e2, t1, t1, self_low(q), self_low(q)) : T.Le(Nat.mul(2n, T.val(q)), T.val(a2))}
  +x4 = {join_low(a2, a2, a4, T.val(q), 2n, 2n, e4, t2, t2, x2, x2) : T.Le(Nat.mul(4n, T.val(q)), T.val(a4))}
  +x8 = {join_low(a4, a4, a8, T.val(q), 4n, 4n, e8, t4, t4, x4, x4) : T.Le(Nat.mul(8n, T.val(q)), T.val(a8))}
  T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{3n}}, T.Claim{T.Plus{T.V{1n}, T.V{3n}}, T.V{2n}}], [T.val(sg), Nat.mul(8n, T.val(q)), T.val(o), T.val(s2)], (T.lt_val(sg, s2, lt), (fits(o, s2, a8, c, Nat.mul(8n, T.val(q)), ec, t8, ts2, x8, lec), Unit{})), {==})

# ---- The numbers ----

# How far apart the items of a full belt lie: see GateBelt.Marks.
def g_low() -> U32:
  214748336

def g_mid() -> U32:
  322122656

def g_far() -> U32:
  429496608

def marks_by(+o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32, +eo: {M.one() == o : U32}, +eg: {M.gap() == g : U32}, +c1: M.Yes(T.capped(gg, gg)), +c2: M.Yes(T.capped(qq, qq)), +u1: T.Under(gg, 1073741824), +u2: T.Under(qq, 1073741824), +to: M.No(T.tall32(o)), +tg: M.No(T.tall32(g)), +t1: M.No(T.tall32(gg)), +t2: M.No(T.tall32(qq)), +t3: M.No(T.tall32(pp)),
  +h1: T.Below((pp + 96 : U32), (gg + g : U32)), +h2: T.Below((o + 96 : U32), (qq + g : U32)), +h3: T.Below((qq + 96 : U32), (gg + g : U32)), +h4: T.Under(gg, g), +h5: T.Below(gg, qq), +h6: T.Below(0, gg)) -> Gb.Marks(o, g, gg, qq, pp):
  (eo, (eg, (c1, (c2, (u1, (u2, (past_96(pp, gg, g, t3, t1, tg, h1), (past_96(o, qq, g, to, t2, tg, h2), (past_96(qq, gg, g, t2, t1, tg, h3), (T.lt_val(gg, g, h4), (h5, h6)))))))))))

def the_marks() -> Gb.Marks(M.one(), M.gap(), g_low(), g_mid(), g_far()):
  marks_by(M.one(), M.gap(), g_low(), g_mid(), g_far(), {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==})

def the_quick_room() -> Gd.Room(M.one(), M.gap(), g_far(), T.val(43003328), 5n, 3n, 8n):
  room_quick(43003328, 86006656, 129009984, 172013312, 344026624, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, M.one(), M.gap(), 558774992, {==}, {==}, {==}, g_far(), 558506592, {==}, {==}, {==})

def the_slow_room() -> Gd.Room(M.one(), M.gap(), g_far(), T.val(18790450), 12n, 6n, 18n):
  room_slow(18790450, 37580900, 75161800, 112742700, 150323600, 300647200, 338228100, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, M.one(), M.gap(), 552976468, {==}, {==}, {==}, g_far(), 542239308, {==}, {==}, {==})

def the_mid() -> Dr.Near(M.one(), M.entry(True{}), Nat.mul(16n, T.val(18790450))):
  mid_slow(18790450, 37580900, 75161800, 150323600, 300647200, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, M.one(), M.entry(True{}), 569082656, {==}, {==}, {==})

def the_teen() -> T.Le(Nat.add(Nat.mul(17n, T.val(18790450)), T.val(M.gap())), T.val(M.one())):
  teen_slow(18790450, 37580900, 75161800, 150323600, 300647200, 319437650, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, M.one(), M.gap(), 534186018, {==}, {==}, {==})

def the_far() -> T.Le(Nat.add(1n+T.val(M.side_gap()), Nat.mul(8n, T.val(18790450))), T.val(M.one())):
  far_slow(18790450, 37580900, 75161800, 150323600, {==}, {==}, {==}, {==}, {==}, {==}, {==}, M.one(), 375809664, 526133264, {==}, {==}, {==}, M.side_gap(), {==})

# All measures of the belts, with names for the numbers.
def Kit(+o: U32, +g: U32, +v: Nat, +u: Nat, +sg: U32, +md: U32, +gg: U32, +qq: U32, +pp: U32) -> Data:
  M.Both(Fe.Belt(o, g, 43003360, v, 5n, 12n), M.Both(Fe.Belt(o, g, 18790482, u, 12n, 28n), M.Both(Gb.Marks(o, g, gg, qq, pp), M.Both({M.side_gap() == sg : U32}, M.Both(T.Le(Nat.add(1n+T.val(sg), Nat.mul(8n, u)), T.val(o)), M.Both(M.Both({M.entry(True{}) == md : U32}, Dr.Near(o, md, Nat.mul(16n, u))), M.Both(T.Le(Nat.add(Nat.mul(7n, v), T.val(g)), T.val(o)), M.Both(T.Le(Nat.add(Nat.mul(17n, u), T.val(g)), T.val(o)), M.Both(Gd.Room(o, g, pp, v, 5n, 3n, 8n), Gd.Room(o, g, pp, u, 12n, 6n, 18n))))))))))

def kit_quick(+o: U32, +g: U32, +v: Nat, +u: Nat, +sg: U32, +md: U32, +gg: U32, +qq: U32, +pp: U32, all: Kit(o, g, v, u, sg, md, gg, qq, pp)) -> Fe.Belt(o, g, 43003360, v, 5n, 12n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, x9))))))))) = all
  x0

def kit_slow(+o: U32, +g: U32, +v: Nat, +u: Nat, +sg: U32, +md: U32, +gg: U32, +qq: U32, +pp: U32, all: Kit(o, g, v, u, sg, md, gg, qq, pp)) -> Fe.Belt(o, g, 18790482, u, 12n, 28n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, x9))))))))) = all
  x1

def kit_marks(+o: U32, +g: U32, +v: Nat, +u: Nat, +sg: U32, +md: U32, +gg: U32, +qq: U32, +pp: U32, all: Kit(o, g, v, u, sg, md, gg, qq, pp)) -> Gb.Marks(o, g, gg, qq, pp):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, x9))))))))) = all
  x2

def kit_side(+o: U32, +g: U32, +v: Nat, +u: Nat, +sg: U32, +md: U32, +gg: U32, +qq: U32, +pp: U32, all: Kit(o, g, v, u, sg, md, gg, qq, pp)) -> {M.side_gap() == sg : U32}:
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, x9))))))))) = all
  x3

def kit_far(+o: U32, +g: U32, +v: Nat, +u: Nat, +sg: U32, +md: U32, +gg: U32, +qq: U32, +pp: U32, all: Kit(o, g, v, u, sg, md, gg, qq, pp)) -> T.Le(Nat.add(1n+T.val(sg), Nat.mul(8n, u)), T.val(o)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, x9))))))))) = all
  x4

def kit_mid(+o: U32, +g: U32, +v: Nat, +u: Nat, +sg: U32, +md: U32, +gg: U32, +qq: U32, +pp: U32, all: Kit(o, g, v, u, sg, md, gg, qq, pp)) -> M.Both({M.entry(True{}) == md : U32}, Dr.Near(o, md, Nat.mul(16n, u))):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, x9))))))))) = all
  x5

def kit_seven(+o: U32, +g: U32, +v: Nat, +u: Nat, +sg: U32, +md: U32, +gg: U32, +qq: U32, +pp: U32, all: Kit(o, g, v, u, sg, md, gg, qq, pp)) -> T.Le(Nat.add(Nat.mul(7n, v), T.val(g)), T.val(o)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, x9))))))))) = all
  x6

def kit_teen(+o: U32, +g: U32, +v: Nat, +u: Nat, +sg: U32, +md: U32, +gg: U32, +qq: U32, +pp: U32, all: Kit(o, g, v, u, sg, md, gg, qq, pp)) -> T.Le(Nat.add(Nat.mul(17n, u), T.val(g)), T.val(o)):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, x9))))))))) = all
  x7

def kit_rq(+o: U32, +g: U32, +v: Nat, +u: Nat, +sg: U32, +md: U32, +gg: U32, +qq: U32, +pp: U32, all: Kit(o, g, v, u, sg, md, gg, qq, pp)) -> Gd.Room(o, g, pp, v, 5n, 3n, 8n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, x9))))))))) = all
  x8

def kit_rs(+o: U32, +g: U32, +v: Nat, +u: Nat, +sg: U32, +md: U32, +gg: U32, +qq: U32, +pp: U32, all: Kit(o, g, v, u, sg, md, gg, qq, pp)) -> Gd.Room(o, g, pp, u, 12n, 6n, 18n):
  (x0, (x1, (x2, (x3, (x4, (x5, (x6, (x7, (x8, x9))))))))) = all
  x9

# Put together over variables: the kernel doesn't open Kit over numbers.
def kit_of(+o: U32, +g: U32, +v: Nat, +u: Nat, +sg: U32, +md: U32, +gg: U32, +qq: U32, +pp: U32, +quick: Fe.Belt(o, g, 43003360, v, 5n, 12n), +slow: Fe.Belt(o, g, 18790482, u, 12n, 28n), +marks: Gb.Marks(o, g, gg, qq, pp), +side: {M.side_gap() == sg : U32}, +far: T.Le(Nat.add(1n+T.val(sg), Nat.mul(8n, u)), T.val(o)), +m0: {M.entry(True{}) == md : U32}, +m1: Dr.Near(o, md, Nat.mul(16n, u)), +seven: T.Le(Nat.add(Nat.mul(7n, v), T.val(g)), T.val(o)), +teen: T.Le(Nat.add(Nat.mul(17n, u), T.val(g)), T.val(o)), +rq: Gd.Room(o, g, pp, v, 5n, 3n, 8n), +rs: Gd.Room(o, g, pp, u, 12n, 6n, 18n)) -> Kit(o, g, v, u, sg, md, gg, qq, pp):
  (quick, (slow, (marks, (side, (far, ((m0, m1), (seven, (teen, (rq, rs)))))))))

def the_kit() -> Kit(M.one(), M.gap(), T.val(43003328), T.val(18790450), M.side_gap(), M.entry(True{}), g_low(), g_mid(), g_far()):
  kit_of(M.one(), M.gap(), T.val(43003328), T.val(18790450), M.side_gap(), M.entry(True{}), g_low(), g_mid(), g_far(), Fe.quick_belt(), Fe.slow_belt(), the_marks(), {==}, the_far(), {==}, the_mid(), Fe.quick_seven(), the_teen(), the_quick_room(), the_slow_room())

# ---- The request ----
# r = n / d a second: a tick owes 2 n of 3 d.

def Ask(+m: Nat, +owed: Nat) -> Data:
  M.Both(T.Le(1n, m), M.Both(T.Le(Nat.mul(3n, owed), Nat.mul(4n, m)), M.Both(T.Le(Nat.mul(6n, owed), Nat.mul(m, 40n)), M.Both(T.Le(Nat.mul(13n, owed), Nat.mul(m, 20n)), T.Le(Nat.mul(m, 20n), Nat.mul(19n, owed))))))

def ask_one(+m: Nat, +owed: Nat, all: Ask(m, owed)) -> T.Le(1n, m):
  (x0, (x1, (x2, (x3, x4)))) = all
  x0

def ask_four(+m: Nat, +owed: Nat, all: Ask(m, owed)) -> T.Le(Nat.mul(3n, owed), Nat.mul(4n, m)):
  (x0, (x1, (x2, (x3, x4)))) = all
  x1

def ask_coal(+m: Nat, +owed: Nat, all: Ask(m, owed)) -> T.Le(Nat.mul(6n, owed), Nat.mul(m, 40n)):
  (x0, (x1, (x2, (x3, x4)))) = all
  x2

def ask_sand(+m: Nat, +owed: Nat, all: Ask(m, owed)) -> T.Le(Nat.mul(13n, owed), Nat.mul(m, 20n)):
  (x0, (x1, (x2, (x3, x4)))) = all
  x3

def ask_least(+m: Nat, +owed: Nat, all: Ask(m, owed)) -> T.Le(Nat.mul(m, 20n), Nat.mul(19n, owed)):
  (x0, (x1, (x2, (x3, x4)))) = all
  x4

def ask_top(+n: Nat, +d: Nat, +k: Nat, +h: T.Le(n, Nat.mul(2n, d))) -> T.Le(Nat.mul(k, n), Nat.mul(k, Nat.mul(2n, d))):
  A.mul_le_mul_l(k, n, Nat.mul(2n, d), h)

def ask_go(+n: Nat, +d: Nat, +some: T.Le(1n, d), +h: T.Le(n, Nat.mul(2n, d)), +l: T.Le(Nat.mul(30n, d), Nat.mul(19n, n))) -> Ask(Nat.mul(3n, d), Nat.mul(2n, n)):
  (T.lin(T.Claim{T.K{1n}, T.Times{3n, T.V{0n}}}, [T.Claim{T.K{1n}, T.V{0n}}], [d], (some, Unit{}), {==}),
    (T.lin(T.Claim{T.Times{3n, T.Times{2n, T.V{0n}}}, T.Times{4n, T.Times{3n, T.V{1n}}}}, [T.Claim{T.Times{6n, T.V{0n}}, T.Times{6n, T.Times{2n, T.V{1n}}}}], [n, d], (ask_top(n, d, 6n, h), Unit{}), {==}),
      ((%A.mul_comm(40n, Nat.mul(3n, d)) : T.Le(Nat.mul(6n, Nat.mul(2n, n)), _)
          T.lin(T.Claim{T.Times{6n, T.Times{2n, T.V{0n}}}, T.Times{40n, T.Times{3n, T.V{1n}}}}, [T.Claim{T.Times{12n, T.V{0n}}, T.Times{12n, T.Times{2n, T.V{1n}}}}], [n, d], (ask_top(n, d, 12n, h), Unit{}), {==})),
        ((%A.mul_comm(20n, Nat.mul(3n, d)) : T.Le(Nat.mul(13n, Nat.mul(2n, n)), _)
            T.lin(T.Claim{T.Times{13n, T.Times{2n, T.V{0n}}}, T.Times{20n, T.Times{3n, T.V{1n}}}}, [T.Claim{T.Times{26n, T.V{0n}}, T.Times{26n, T.Times{2n, T.V{1n}}}}], [n, d], (ask_top(n, d, 26n, h), Unit{}), {==})),
          (%A.mul_comm(20n, Nat.mul(3n, d)) : T.Le(_, Nat.mul(19n, Nat.mul(2n, n)))
            T.lin(T.Claim{T.Times{20n, T.Times{3n, T.V{0n}}}, T.Times{19n, T.Times{2n, T.V{1n}}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Times{19n, T.V{1n}}}, T.Claim{T.Times{30n, T.V{0n}}, T.Times{19n, T.V{1n}}}], [d, n], (l, (l, Unit{})), {==}))))))

# r is from 30/19 to 2 a second.
def asked(r: R.Rate, +from: R.Le(Gp.least(), r), +le: R.Le(r, Gp.most())) -> Ask(H.per_of(r), H.owed_of(r)):
  match r:
    case R.Rate{+n, +p}:
      ask_go(n, 1n+p, A.zero_le(p), (%A.mul_one(n) : T.Le(_, Nat.mul(2n, 1n+p))
        le), (%A.mul_comm(n, 19n) : T.Le(Nat.mul(30n, 1n+p), _)
        from))
