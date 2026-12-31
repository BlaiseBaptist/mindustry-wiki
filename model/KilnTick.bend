import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FourRuns.bend as F
import ./KilnClock.bend as K
import ./KilnLine.bend as N
import ./KilnRuns.bend as Q
import ./Machine.bend as M
import ./Rate.bend as R
import ./Timing.bend as T

# One tick of the 4x2 with one kiln (KilnRuns.mtick) keeps the invariant, whatever
# comes in at the inlets, for every neighbour order and both timings, as long as
# no inlet owes more than its guarantee says. Written by
# explore/metaglass/gen/gen_tick.py after FourRuns.bend and OneAny.bend. New for the
# kiln: the outlet belt holds two items for a moment, a craft may end a tick early
# under Float, and the demand is paid by what is sold, the same for both timings.

# ---- Numbers ----

def kt1() -> T.Below(0, M.one()):
  {==}

def kt2() -> K.Le(1n, 29n):
  {==}

def kt3() -> K.Le(18n, 29n):
  {==}

def kt4() -> K.Le(1n, 1n):
  {==}

def kt5() -> {0 == 0 : U32}:
  {==}

def kt6() -> K.Le(29n, 29n):
  {==}

def kt7() -> K.Le(2n, 2n):
  {==}

def kt8() -> K.Le(Nat.mul(30n, Nat.add(0n, 1n)), 30n):
  {==}

def kt9() -> T.Below(M.gap(), M.one()):
  {==}

def kt10() -> T.Below(M.one(), M.one()):
  {==}

# The outlet belt: empty with an open entrance, or one item that leaves before the craft ends. Between the kiln's
# visit and the belt's own there can be two, the first of them about to leave.
def Out3(b: F.Pos, +d3: Nat, +lo: U32, +cc: Nat, +vs: Nat, +vb: Nat) -> Data:
  match b:
    case F.P0{}:
      M.Both(T.Below(M.gap(), lo), T.Below(lo, M.one()))
    case F.P1{+p}:
      M.Both(T.Below(p, M.one()), M.Both(F.pos(d3, p), M.Both(K.Le(1n, d3), M.Both(K.Le(Nat.add(d3, vb), Nat.add(cc, vs)), M.Both(T.Below(lo, M.one()), F.pos(d3, lo))))))
    case F.P2{+p, +q}:
      M.Both(T.Below(p, M.one()), M.Both(F.pos(1n, p), M.Both({q == 0 : U32}, M.Both(K.Le(1n, vs), M.Both(K.Le(vb, 0n), K.Le(29n, cc))))))
    case F.P3{p, q, r}:
      Empty

def dn_up(dem: Bool, +x: Nat) -> K.Le(x, Nat.add(F.dn(dem, x), M.ones(dem))):
  match dem:
    case True{}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [x, A.pred(x)], (F.le_succ_pred(x), Unit{}), {==})
    case False{}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, [], [x], Unit{}, {==})

def dn_dn(dem: Bool, +x: Nat, +h: K.Le(1n, x)) -> K.Le(Nat.add(F.dn(dem, x), M.ones(dem)), x):
  match dem:
    case True{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.V{1n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}], [A.pred(x), x], (F.pred_step(x, h), Unit{}), {==})
    case False{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.V{0n}}, [], [x], Unit{}, {==})

def up_le(dem: Bool, +x: Nat) -> K.Le(Nat.add(F.up(dem, x), M.ones(dem)), Nat.add(x, 1n)):
  match dem:
    case True{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{0n}, T.K{1n}}}, [], [x], Unit{}, {==})
    case False{}:
      T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{0n}}, T.Plus{T.V{0n}, T.K{1n}}}, [], [x], Unit{}, {==})

def up_ge(dem: Bool, +x: Nat) -> K.Le(Nat.add(x, 1n), Nat.add(F.up(dem, x), M.ones(dem))):
  match dem:
    case True{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{0n}, T.K{1n}}}, [], [x], Unit{}, {==})
    case False{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{0n}}}, [], [x], Unit{}, {==})

# Before the kiln's visit nothing of it has changed in this tick; after it, the tick is accounted for: a tick's demand
# is paid by the craft clock, by the allowance sigma or by an item that left, and the feeds' clocks fall only with demand.
def SR(vs: Nat, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +sold: Nat, +n: Nat, +sg: Nat, +cc: Nat, +t1: Nat, +t2: Nat) -> Data:
  match vs:
    case 0n:
      M.Both(K.Le(sg, sg0), M.Both(K.Le(sg0, sg), M.Both(K.Le(cc, cc0), M.Both(K.Le(ta1, t1), M.Both(K.Le(ta2, t2), K.Le(Nat.mul(30n, sz0), Nat.add(Nat.mul(30n, sold), Nat.mul(30n, n))))))))
    case 1n+k:
      M.Both(K.Le(Nat.add(Nat.add(Nat.add(M.ones(dem), sg), Nat.mul(30n, sz0)), cc), Nat.add(Nat.add(Nat.add(Nat.mul(30n, sold), Nat.mul(30n, n)), sg0), cc0)), M.Both(K.Le(ta1, Nat.add(t1, M.ones(dem))), K.Le(ta2, Nat.add(t2, M.ones(dem)))))

# A cold kiln (before the power is on) still has allowance.
def Cold(rd: Bool, +sg: Nat) -> Data:
  match rd:
    case True{}:
      Unit
    case False{}:
      K.Le(1n, sg)

def cold_up(rd: Bool, +sg0: Nat, +sg: Nat, +h: K.Le(sg0, sg), +c: Cold(rd, sg0)) -> Cold(rd, sg):
  match rd:
    case True{}:
      Unit{}
    case False{}:
      A.le_trans(1n, sg0, sg, c, h)

def JN(+t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +vs: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +cc: Nat, +sg: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +a: Nat, +s: Nat, +pr: U32, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) -> Data:
  M.Both(N.Sch30(Nat.add(cc, sg), a, vs, v1, t1, b1, dl1), M.Both(F.Lo(v1, b1, dl1, lo1), M.Both(F.Nz(b1, n1), M.Both(N.Sch30(Nat.add(cc, sg), s, vs, v2, t2, b2, dl2), M.Both(F.Lo(v2, b2, dl2, lo2), M.Both(F.Nz(b2, n2), M.Both(Out3(b3, d3, lo3, cc, vs, v3), M.Both(F.Nz(b3, n3), M.Both(K.Clk(t, cc, pr), M.Both(SR(vs, dem, sg0, cc0, ta1, ta2, sz0, sold, F.sz(b3), sg, cc, t1, t2), F.Cn(todo, done, n1, n2, n3)))))))))))

def JG(+t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +vs: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +a: Nat, +s: Nat, +pr: U32, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) -> Data:
  Sigma<&2, &2, Nat, cc => Sigma<&2, &2, Nat, sg => Sigma<&2, &2, Nat, t1 => Sigma<&2, &2, Nat, t2 => Sigma<&2, &2, F.Dl, dl1 => Sigma<&2, &2, F.Dl, dl2 => Sigma<&2, &2, Nat, d3 => JN(t, dem, sg0, cc0, ta1, ta2, sz0, vs, v1, v2, v3, cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, todo, sold)>>>>>>>

# The invariant of the update loop, on the cells and the lists.
def JZ(+t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, lost: Bool, z: F.Z, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) -> Data:
  match lost:
    case True{}:
      Empty
    case False{}:
      match z:
        case F.Z{+a, +s, m, +pr, tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, n5, n6}:
          match m:
            case 0n:
              JG(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, todo, sold)
            case 1n+k:
              Empty

# With f, a bound on the visits that are left.
def JS(+t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, st: F.St) -> Data:
  match st:
    case F.St{+z, +done, +todo, +sold, +lost}:
      M.Both(K.Le(Nat.add(F.cf(~F.any, todo), F.cf(~F.at0, todo)), f), JZ(t, dem, sg0, cc0, ta1, ta2, sz0, lost, z, done, todo, sold))

def cn_h0(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +cn: F.CnN(Nat.add(1n, t0), t1, t2, t3, tb, Nat.add(1n, tl), d0, d1, d2, d3, db, dl, z1, z2, z3)) -> K.Le(d0, 0n):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  T.lin(T.Claim{T.V{0n}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{0n}}, T.K{1n}}], [d0, t0], (c0, Unit{}), {==})

def cn_v3(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +cn: F.CnN(t0, t1, t2, t3, tb, tl, d0, d1, d2, d3, db, dl, z1, z2, z3)) -> K.Le(d3, 1n):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  T.lin(T.Claim{T.V{0n}, T.K{1n}}, [T.Claim{T.Plus{T.Plus{T.V{1n}, T.V{0n}}, T.V{2n}}, T.K{1n}}], [d3, t3, z3], (c6, Unit{}), {==})

def cn_h1(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +cn: F.CnN(t0, Nat.add(1n, t1), t2, t3, tb, Nat.add(1n, tl), d0, d1, d2, d3, db, dl, z1, z2, z3)) -> K.Le(d1, 0n):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  T.lin(T.Claim{T.V{0n}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{0n}}, T.V{2n}}, T.K{1n}}], [d1, t1, z1], (c2, Unit{}), {==})

def cn_z1(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +cn: F.CnN(t0, Nat.add(1n, t1), t2, t3, tb, Nat.add(1n, tl), d0, d1, d2, d3, db, dl, z1, z2, z3)) -> K.Le(z1, 0n):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  T.lin(T.Claim{T.V{0n}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}, T.V{0n}}, T.K{1n}}], [z1, t1, d1], (c2, Unit{}), {==})

def cn_h2(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +cn: F.CnN(t0, t1, Nat.add(1n, t2), t3, tb, Nat.add(1n, tl), d0, d1, d2, d3, db, dl, z1, z2, z3)) -> K.Le(d2, 0n):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  T.lin(T.Claim{T.V{0n}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{0n}}, T.V{2n}}, T.K{1n}}], [d2, t2, z2], (c4, Unit{}), {==})

def cn_z2(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +cn: F.CnN(t0, t1, Nat.add(1n, t2), t3, tb, Nat.add(1n, tl), d0, d1, d2, d3, db, dl, z1, z2, z3)) -> K.Le(z2, 0n):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  T.lin(T.Claim{T.V{0n}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}, T.V{0n}}, T.K{1n}}], [z2, t2, d2], (c4, Unit{}), {==})

def cn_h3(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +cn: F.CnN(t0, t1, t2, Nat.add(1n, t3), tb, Nat.add(1n, tl), d0, d1, d2, d3, db, dl, z1, z2, z3)) -> K.Le(d3, 0n):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  T.lin(T.Claim{T.V{0n}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{0n}}, T.V{2n}}, T.K{1n}}], [d3, t3, z3], (c6, Unit{}), {==})

def cn_z3(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +cn: F.CnN(t0, t1, t2, Nat.add(1n, t3), tb, Nat.add(1n, tl), d0, d1, d2, d3, db, dl, z1, z2, z3)) -> K.Le(z3, 0n):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  T.lin(T.Claim{T.V{0n}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}, T.V{0n}}, T.K{1n}}], [z3, t3, d3], (c6, Unit{}), {==})

# The kiln's visit on a line: c + 30 x falls by at most one, and the feed's clock with it.
def smelt30(b: F.Pos, dl: F.Dl, +c: Nat, +x: Nat, +vb: Nat, +tu: Nat, +c2: Nat, +x2: Nat, +tu2: Nat, +h1: K.Le(Nat.add(c, Nat.mul(30n, x)), Nat.add(Nat.add(c2, Nat.mul(30n, x2)), 1n)), +h2: K.Le(Nat.add(Nat.add(c, Nat.mul(30n, x)), tu2), Nat.add(Nat.add(c2, Nat.mul(30n, x2)), tu)), +sch: N.Sch30(c, x, 0n, vb, tu, b, dl)) -> N.Sch30(c2, x2, 1n, vb, tu2, b, dl):
  match b dl:
    case F.P0{} F.D0{}:
      T.lin(T.Claim{T.Plus{T.K{89n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.K{89n}, T.V{3n}}, T.Plus{T.V{4n}, T.Times{30n, T.Plus{T.Plus{T.V{5n}, T.K{0n}}, T.K{1n}}}}}, T.Claim{T.Plus{T.Plus{T.V{4n}, T.Times{30n, T.V{5n}}}, T.V{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.V{2n}}}, T.V{3n}}}], [tu2, c2, x2, tu, c, x], (sch, (h2, Unit{})), {==})
    case F.P1{+p} F.D1{+d}:
      (+ip, +r0) = sch
      (+pp, +r1) = r0
      (+i1, +r2) = r1
      (+ff, +bd) = r2
      (ip, (pp, (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Times{30n, T.Plus{T.V{3n}, T.K{1n}}}}, T.K{1n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.V{1n}}, T.Plus{T.Plus{T.V{4n}, T.Times{30n, T.Plus{T.V{5n}, T.K{1n}}}}, T.K{0n}}}, T.Claim{T.Plus{T.V{4n}, T.Times{30n, T.V{5n}}}, T.Plus{T.Plus{T.V{2n}, T.Times{30n, T.V{3n}}}, T.K{1n}}}], [d, vb, c2, x2, c, x], (i1, (h1, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.K{89n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.Plus{T.V{2n}, T.K{1n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.K{89n}, T.V{3n}}, T.Plus{T.V{4n}, T.Times{30n, T.Plus{T.Plus{T.V{5n}, T.K{1n}}, T.K{1n}}}}}, T.Claim{T.Plus{T.Plus{T.V{4n}, T.Times{30n, T.V{5n}}}, T.V{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.V{2n}}}, T.V{3n}}}], [tu2, c2, x2, tu, c, x], (ff, (h2, Unit{})), {==}), bd))))
    case F.P2{+p, +q} F.D2{+d, +e}:
      (+ip, +r0) = sch
      (+iq, +r1) = r0
      (+pp, +r2) = r1
      (+pq, +r3) = r2
      (+i1, +r4) = r3
      (+i2, +r5) = r4
      (+ff, +r6) = r5
      (+de, +r7) = r6
      (+e12, +r8) = r7
      (+be, +bd) = r8
      (ip, (iq, (pp, (pq, (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Times{30n, T.Plus{T.V{3n}, T.K{1n}}}}, T.K{1n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.V{1n}}, T.Plus{T.Plus{T.V{4n}, T.Times{30n, T.Plus{T.V{5n}, T.K{1n}}}}, T.K{0n}}}, T.Claim{T.Plus{T.V{4n}, T.Times{30n, T.V{5n}}}, T.Plus{T.Plus{T.V{2n}, T.Times{30n, T.V{3n}}}, T.K{1n}}}], [d, vb, c2, x2, c, x], (i1, (h1, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Times{30n, T.Plus{T.V{3n}, T.K{2n}}}}, T.K{1n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.V{1n}}, T.Plus{T.Plus{T.V{4n}, T.Times{30n, T.Plus{T.V{5n}, T.K{2n}}}}, T.K{0n}}}, T.Claim{T.Plus{T.V{4n}, T.Times{30n, T.V{5n}}}, T.Plus{T.Plus{T.V{2n}, T.Times{30n, T.V{3n}}}, T.K{1n}}}], [e, vb, c2, x2, c, x], (i2, (h1, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.K{89n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.Plus{T.V{2n}, T.K{2n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.K{89n}, T.V{3n}}, T.Plus{T.V{4n}, T.Times{30n, T.Plus{T.Plus{T.V{5n}, T.K{2n}}, T.K{1n}}}}}, T.Claim{T.Plus{T.Plus{T.V{4n}, T.Times{30n, T.V{5n}}}, T.V{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.V{2n}}}, T.V{3n}}}], [tu2, c2, x2, tu, c, x], (ff, (h2, Unit{})), {==}), (de, (e12, (be, bd))))))))))
    case F.P3{+p, +q, +r} F.D3{+d, +e, +f}:
      (+ip, +r0) = sch
      (+iq, +r1) = r0
      (+ir, +r2) = r1
      (+pp, +r3) = r2
      (+pq, +r4) = r3
      (+pr, +r5) = r4
      (+i1, +r6) = r5
      (+i2, +r7) = r6
      (+i3, +r8) = r7
      (+ff, +r9) = r8
      (+de, +r10) = r9
      (+ef, +r11) = r10
      (+e12, +r12) = r11
      (+f12, +r13) = r12
      (+bf, +r14) = r13
      (+be, +bd) = r14
      (ip, (iq, (ir, (pp, (pq, (pr, (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Times{30n, T.Plus{T.V{3n}, T.K{1n}}}}, T.K{1n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.V{1n}}, T.Plus{T.Plus{T.V{4n}, T.Times{30n, T.Plus{T.V{5n}, T.K{1n}}}}, T.K{0n}}}, T.Claim{T.Plus{T.V{4n}, T.Times{30n, T.V{5n}}}, T.Plus{T.Plus{T.V{2n}, T.Times{30n, T.V{3n}}}, T.K{1n}}}], [d, vb, c2, x2, c, x], (i1, (h1, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Times{30n, T.Plus{T.V{3n}, T.K{2n}}}}, T.K{1n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.V{1n}}, T.Plus{T.Plus{T.V{4n}, T.Times{30n, T.Plus{T.V{5n}, T.K{2n}}}}, T.K{0n}}}, T.Claim{T.Plus{T.V{4n}, T.Times{30n, T.V{5n}}}, T.Plus{T.Plus{T.V{2n}, T.Times{30n, T.V{3n}}}, T.K{1n}}}], [e, vb, c2, x2, c, x], (i2, (h1, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Times{30n, T.Plus{T.V{3n}, T.K{3n}}}}, T.K{1n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.V{1n}}, T.Plus{T.Plus{T.V{4n}, T.Times{30n, T.Plus{T.V{5n}, T.K{3n}}}}, T.K{0n}}}, T.Claim{T.Plus{T.V{4n}, T.Times{30n, T.V{5n}}}, T.Plus{T.Plus{T.V{2n}, T.Times{30n, T.V{3n}}}, T.K{1n}}}], [f, vb, c2, x2, c, x], (i3, (h1, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.K{89n}, T.V{0n}}, T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.Plus{T.V{2n}, T.K{3n}}, T.K{1n}}}}}, [T.Claim{T.Plus{T.K{89n}, T.V{3n}}, T.Plus{T.V{4n}, T.Times{30n, T.Plus{T.Plus{T.V{5n}, T.K{3n}}, T.K{1n}}}}}, T.Claim{T.Plus{T.Plus{T.V{4n}, T.Times{30n, T.V{5n}}}, T.V{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.V{2n}}}, T.V{3n}}}], [tu2, c2, x2, tu, c, x], (ff, (h2, Unit{})), {==}), (de, (ef, (e12, (f12, (bf, (be, bd))))))))))))))))
    case F.P0{} F.D1{+d}:
      Empty.absurd(N.Sch30(c2, x2, 1n, vb, tu2, F.P0{}, F.D1{d}), sch)
    case F.P0{} F.D2{+d, +e}:
      Empty.absurd(N.Sch30(c2, x2, 1n, vb, tu2, F.P0{}, F.D2{d, e}), sch)
    case F.P0{} F.D3{+d, +e, +f}:
      Empty.absurd(N.Sch30(c2, x2, 1n, vb, tu2, F.P0{}, F.D3{d, e, f}), sch)
    case F.P1{+p} F.D0{}:
      Empty.absurd(N.Sch30(c2, x2, 1n, vb, tu2, F.P1{p}, F.D0{}), sch)
    case F.P1{+p} F.D2{+d, +e}:
      Empty.absurd(N.Sch30(c2, x2, 1n, vb, tu2, F.P1{p}, F.D2{d, e}), sch)
    case F.P1{+p} F.D3{+d, +e, +f}:
      Empty.absurd(N.Sch30(c2, x2, 1n, vb, tu2, F.P1{p}, F.D3{d, e, f}), sch)
    case F.P2{+p, +q} F.D0{}:
      Empty.absurd(N.Sch30(c2, x2, 1n, vb, tu2, F.P2{p, q}, F.D0{}), sch)
    case F.P2{+p, +q} F.D1{+d}:
      Empty.absurd(N.Sch30(c2, x2, 1n, vb, tu2, F.P2{p, q}, F.D1{d}), sch)
    case F.P2{+p, +q} F.D3{+d, +e, +f}:
      Empty.absurd(N.Sch30(c2, x2, 1n, vb, tu2, F.P2{p, q}, F.D3{d, e, f}), sch)
    case F.P3{+p, +q, +r} F.D0{}:
      Empty.absurd(N.Sch30(c2, x2, 1n, vb, tu2, F.P3{p, q, r}, F.D0{}), sch)
    case F.P3{+p, +q, +r} F.D1{+d}:
      Empty.absurd(N.Sch30(c2, x2, 1n, vb, tu2, F.P3{p, q, r}, F.D1{d}), sch)
    case F.P3{+p, +q, +r} F.D2{+d, +e}:
      Empty.absurd(N.Sch30(c2, x2, 1n, vb, tu2, F.P3{p, q, r}, F.D2{d, e}), sch)

# A line that cannot feed the next craft from the kiln's stock has c >= 30.
def low30(b: F.Pos, dl: F.Dl, +c: Nat, +x: Nat, +vb: Nat, +tu: Nat, +hx: K.Le(Nat.mul(30n, Nat.add(x, 1n)), 30n), +sch: N.Sch30(c, x, 0n, vb, tu, b, dl)) -> K.Le(30n, c):
  match b dl:
    case F.P0{} F.D0{}:
      T.lin(T.Claim{T.K{30n}, T.V{0n}}, [T.Claim{T.Plus{T.K{89n}, T.V{1n}}, T.Plus{T.V{0n}, T.Times{30n, T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.K{1n}}}}}, T.Claim{T.Times{30n, T.Plus{T.V{2n}, T.K{1n}}}, T.K{30n}}], [c, tu, x], (sch, (hx, Unit{})), {==})
    case F.P1{+p} F.D1{+d}:
      (+ip, +r0) = sch
      (+pp, +r1) = r0
      (+i1, +r2) = r1
      (+ff, +bd) = r2
      T.lin(T.Claim{T.K{30n}, T.V{0n}}, [T.Claim{T.Plus{T.Plus{T.V{1n}, T.K{60n}}, T.V{2n}}, T.Plus{T.Plus{T.V{0n}, T.Times{30n, T.Plus{T.V{3n}, T.K{1n}}}}, T.K{0n}}}, T.Claim{T.Times{30n, T.Plus{T.V{3n}, T.K{1n}}}, T.K{30n}}], [c, d, vb, x], (i1, (hx, Unit{})), {==})
    case F.P2{+p, +q} F.D2{+d, +e}:
      (+ip, +r0) = sch
      (+iq, +r1) = r0
      (+pp, +r2) = r1
      (+pq, +r3) = r2
      (+i1, +r4) = r3
      (+i2, +r5) = r4
      (+ff, +r6) = r5
      (+de, +r7) = r6
      (+e12, +r8) = r7
      (+be, +bd) = r8
      T.lin(T.Claim{T.K{30n}, T.V{0n}}, [T.Claim{T.Plus{T.Plus{T.V{1n}, T.K{60n}}, T.V{2n}}, T.Plus{T.Plus{T.V{0n}, T.Times{30n, T.Plus{T.V{3n}, T.K{1n}}}}, T.K{0n}}}, T.Claim{T.Times{30n, T.Plus{T.V{3n}, T.K{1n}}}, T.K{30n}}], [c, d, vb, x], (i1, (hx, Unit{})), {==})
    case F.P3{+p, +q, +r} F.D3{+d, +e, +f}:
      (+ip, +r0) = sch
      (+iq, +r1) = r0
      (+ir, +r2) = r1
      (+pp, +r3) = r2
      (+pq, +r4) = r3
      (+pr, +r5) = r4
      (+i1, +r6) = r5
      (+i2, +r7) = r6
      (+i3, +r8) = r7
      (+ff, +r9) = r8
      (+de, +r10) = r9
      (+ef, +r11) = r10
      (+e12, +r12) = r11
      (+f12, +r13) = r12
      (+bf, +r14) = r13
      (+be, +bd) = r14
      T.lin(T.Claim{T.K{30n}, T.V{0n}}, [T.Claim{T.Plus{T.Plus{T.V{1n}, T.K{60n}}, T.V{2n}}, T.Plus{T.Plus{T.V{0n}, T.Times{30n, T.Plus{T.V{3n}, T.K{1n}}}}, T.K{0n}}}, T.Claim{T.Times{30n, T.Plus{T.V{3n}, T.K{1n}}}, T.K{30n}}], [c, d, vb, x], (i1, (hx, Unit{})), {==})
    case F.P0{} F.D1{+d}:
      Empty.absurd(K.Le(30n, c), sch)
    case F.P0{} F.D2{+d, +e}:
      Empty.absurd(K.Le(30n, c), sch)
    case F.P0{} F.D3{+d, +e, +f}:
      Empty.absurd(K.Le(30n, c), sch)
    case F.P1{+p} F.D0{}:
      Empty.absurd(K.Le(30n, c), sch)
    case F.P1{+p} F.D2{+d, +e}:
      Empty.absurd(K.Le(30n, c), sch)
    case F.P1{+p} F.D3{+d, +e, +f}:
      Empty.absurd(K.Le(30n, c), sch)
    case F.P2{+p, +q} F.D0{}:
      Empty.absurd(K.Le(30n, c), sch)
    case F.P2{+p, +q} F.D1{+d}:
      Empty.absurd(K.Le(30n, c), sch)
    case F.P2{+p, +q} F.D3{+d, +e, +f}:
      Empty.absurd(K.Le(30n, c), sch)
    case F.P3{+p, +q, +r} F.D0{}:
      Empty.absurd(K.Le(30n, c), sch)
    case F.P3{+p, +q, +r} F.D1{+d}:
      Empty.absurd(K.Le(30n, c), sch)
    case F.P3{+p, +q, +r} F.D2{+d, +e}:
      Empty.absurd(K.Le(30n, c), sch)

# ---- The kiln's visit ----

def o3_up(b: F.Pos, +d3: Nat, +lo: U32, +cc: Nat, +cc2: Nat, +vb: Nat, +h: K.Le(cc, Nat.add(cc2, 1n)), +o3: Out3(b, d3, lo, cc, 0n, vb)) -> Out3(b, d3, lo, cc2, 1n, vb):
  match b:
    case F.P0{}:
      o3
    case F.P1{+p}:
      (+ip, +r0) = o3
      (+pp, +r1) = r0
      (+d1, +r2) = r1
      (+dd, +r3) = r2
      (+ol, +pl) = r3
      (ip, (pp, (d1, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{3n}, T.K{0n}}}, T.Claim{T.V{3n}, T.Plus{T.V{2n}, T.K{1n}}}], [d3, vb, cc2, cc], (dd, (h, Unit{})), {==}), (ol, pl)))))
    case F.P2{+p, +q}:
      (+ip, +r0) = o3
      (+pp, +r1) = r0
      (+q0, +r2) = r1
      (+v1, +r3) = r2
      (+v0, +cl) = r3
      Empty.absurd(Out3(F.P2{p, q}, d3, lo, cc2, 1n, vb), M.clash(v1))
    case F.P3{+p, +q, +r}:
      Empty.absurd(Out3(F.P3{p, q, r}, d3, lo, cc2, 1n, vb), o3)

def mu_wake(woke: Bool, +rs: +List<Nat>, +f: Nat, +mu: K.Le(Nat.add(F.cf(~F.any, 0n <> rs), F.cf(~F.at0, 0n <> rs)), 1n+f)) ->
    K.Le(Nat.add(F.cf(~F.any, M.wake(woke, 3n, rs)), F.cf(~F.at0, M.wake(woke, 3n, rs))), f):
  match woke:
    case True{}:
      %Equal.sym(Nat, F.cf(~F.any, List.append(&2, Nat, rs, [3n])), Nat.add(F.cf(~F.any, rs), 1n), F.cf_app(~F.any, rs, [3n])) : K.Le(Nat.add(_, F.cf(~F.at0, List.append(&2, Nat, rs, [3n]))), f)
      %Equal.sym(Nat, F.cf(~F.at0, List.append(&2, Nat, rs, [3n])), Nat.add(F.cf(~F.at0, rs), 0n), F.cf_app(~F.at0, rs, [3n])) : K.Le(Nat.add(Nat.add(F.cf(~F.any, rs), 1n), _), f)
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.K{0n}}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}], [F.cf(~F.any, rs), F.cf(~F.at0, rs), f], (mu, Unit{}), {==})
    case False{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}], [F.cf(~F.any, rs), F.cf(~F.at0, rs), f], (mu, Unit{}), {==})

def low_pos(+cc: Nat, +sg: Nat, +h: K.Le(30n, Nat.add(cc, sg)), +k: K.Le(cc, 29n)) -> K.Le(1n, sg):
  T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.K{30n}, T.Plus{T.V{1n}, T.V{0n}}}, T.Claim{T.V{1n}, T.K{29n}}], [sg, cc], (h, (k, Unit{})), {==})

# The kiln put back with its new cell: the invariant with the kiln visited.
def sm_put(fire: Bool, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +ks: +List<F.Which>, +open: Bool, +tn: Nat, +a: Nat, +s: Nat, +pr: U32, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +cc: Nat, +sg: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat,
  +e0: {F.cf(~F.at0, done) == 0n : Nat}, +s1: N.Sch30(Nat.add(cc, sg), a, 1n, F.cf(~F.at1, done), t1, b1, dl1), +l1: F.Lo(F.cf(~F.at1, done), b1, dl1, lo1), +z1: F.Nz(b1, n1), +s2: N.Sch30(Nat.add(cc, sg), s, 1n, F.cf(~F.at2, done), t2, b2, dl2), +l2: F.Lo(F.cf(~F.at2, done), b2, dl2, lo2), +z2: F.Nz(b2, n2), +o3: Out3(b3, d3, lo3, cc, 1n, F.cf(~F.at3, done)), +z3: F.Nz(b3, n3), +ck: K.Clk(t, cc, pr), +sr: SR(1n, dem, sg0, cc0, ta1, ta2, sz0, sold, F.sz(b3), sg, cc, t1, t2), +cn: F.Cn(todo, 0n <> done, n1, n2, n3), +mu: K.Le(Nat.add(F.cf(~F.any, todo), F.cf(~F.at0, todo)), f)) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.put0(F.mdump(fire, F.Ov{a, s, 0n, pr, tn, b3, n3, todo}, ks, open), b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, False{})):
  match fire:
    case True{}:
      %Equal.sym(Nat, F.cf(~F.at0, done), 0n, e0) : M.Both(K.Le(Nat.add(F.cf(~F.any, todo), F.cf(~F.at0, todo)), f), JG(t, dem, sg0, cc0, ta1, ta2, sz0, 1n+_, F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, 0n <> done, todo, sold))
      (mu, (cc, (sg, (t1, (t2, (dl1, (dl2, (d3, (s1, (l1, (z1, (s2, (l2, (z2, (o3, (z3, (ck, (sr, cn))))))))))))))))))
    case False{}:
      %Equal.sym(Nat, F.cf(~F.at0, done), 0n, e0) : M.Both(K.Le(Nat.add(F.cf(~F.any, todo), F.cf(~F.at0, todo)), f), JG(t, dem, sg0, cc0, ta1, ta2, sz0, 1n+_, F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, 0n <> done, todo, sold))
      (mu, (cc, (sg, (t1, (t2, (dl1, (dl2, (d3, (s1, (l1, (z1, (s2, (l2, (z2, (o3, (z3, (ck, (sr, cn))))))))))))))))))

# An idle tick: nothing changes; with demand it costs one of the allowance.
def sm_idle(+t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +ks: +List<F.Which>, +open: Bool, +fire: Bool, +tn: Nat, +a: Nat, +s: Nat, +pr: U32, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +cc: Nat, +sg: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +e0: {F.cf(~F.at0, done) == 0n : Nat}, +eo: {U32.is_le(M.gap(), lo3) == open : Bool}, +sga: K.Le(sg, sg0), +sgb: K.Le(sg0, sg), +ccl: K.Le(cc, cc0), +t1l: K.Le(ta1, t1), +t2l: K.Le(ta2, t2), +ac: K.Le(Nat.mul(30n, sz0), Nat.add(Nat.mul(30n, sold), Nat.mul(30n, F.sz(b3)))), +p1: K.Le(1n, t1), +p2: K.Le(1n, t2), +s1: N.Sch30(Nat.add(cc, sg), a, 0n, F.cf(~F.at1, done), t1, b1, dl1), +l1: F.Lo(F.cf(~F.at1, done), b1, dl1, lo1), +z1: F.Nz(b1, n1), +s2: N.Sch30(Nat.add(cc, sg), s, 0n, F.cf(~F.at2, done), t2, b2, dl2), +l2: F.Lo(F.cf(~F.at2, done), b2, dl2, lo2), +z2: F.Nz(b2, n2), +o3: Out3(b3, d3, lo3, cc, 0n, F.cf(~F.at3, done)), +z3: F.Nz(b3, n3), +ck: K.Clk(t, cc, pr), +cn: F.Cn(0n <> rs, done, n1, n2, n3), +mu: K.Le(Nat.add(F.cf(~F.any, 0n <> rs), F.cf(~F.at0, 0n <> rs)), 1n+f), +pos: K.Le(1n, sg)) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.put0(F.mdump(fire, F.Ov{a, s, 0n, pr, tn, b3, n3, rs}, ks, open), b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, False{})):
  sm_put(fire, t, dem, sg0, cc0, ta1, ta2, sz0, f, ks, open, tn, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold,
    cc, F.dn(dem, sg), F.dn(dem, t1), F.dn(dem, t2), dl1, dl2, d3, e0,
    smelt30(b1, dl1, Nat.add(cc, sg), a, F.cf(~F.at1, done), t1, Nat.add(cc, F.dn(dem, sg)), a, F.dn(dem, t1), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{30n, T.V{2n}}}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{3n}}, T.Times{30n, T.V{2n}}}, T.K{1n}}}, [T.Claim{T.V{1n}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{4n}, T.K{1n}}], [cc, sg, a, F.dn(dem, sg), M.ones(dem)], (dn_up(dem, sg), (T.bit_le(dem), Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{30n, T.V{2n}}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{4n}}, T.Times{30n, T.V{2n}}}, T.V{5n}}}, [T.Claim{T.V{1n}, T.Plus{T.V{4n}, T.V{6n}}}, T.Claim{T.Plus{T.V{3n}, T.V{6n}}, T.V{5n}}], [cc, sg, a, F.dn(dem, t1), F.dn(dem, sg), t1, M.ones(dem)], (dn_up(dem, sg), (dn_dn(dem, t1, p1), Unit{})), {==}), s1), l1, z1,
    smelt30(b2, dl2, Nat.add(cc, sg), s, F.cf(~F.at2, done), t2, Nat.add(cc, F.dn(dem, sg)), s, F.dn(dem, t2), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{30n, T.V{2n}}}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{3n}}, T.Times{30n, T.V{2n}}}, T.K{1n}}}, [T.Claim{T.V{1n}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{4n}, T.K{1n}}], [cc, sg, s, F.dn(dem, sg), M.ones(dem)], (dn_up(dem, sg), (T.bit_le(dem), Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{30n, T.V{2n}}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{4n}}, T.Times{30n, T.V{2n}}}, T.V{5n}}}, [T.Claim{T.V{1n}, T.Plus{T.V{4n}, T.V{6n}}}, T.Claim{T.Plus{T.V{3n}, T.V{6n}}, T.V{5n}}], [cc, sg, s, F.dn(dem, t2), F.dn(dem, sg), t2, M.ones(dem)], (dn_up(dem, sg), (dn_dn(dem, t2, p2), Unit{})), {==}), s2), l2, z2,
    o3_up(b3, d3, lo3, cc, cc, F.cf(~F.at3, done), T.lin(T.Claim{T.V{0n}, T.Plus{T.V{0n}, T.K{1n}}}, [], [cc], Unit{}, {==}), o3), z3, ck,
    (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{30n, T.V{2n}}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.Times{30n, T.V{4n}}, T.Times{30n, T.V{5n}}}, T.V{6n}}, T.V{7n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}, T.Plus{T.V{6n}, T.V{7n}}}, T.Claim{T.Times{30n, T.V{2n}}, T.Plus{T.Times{30n, T.V{4n}}, T.Times{30n, T.V{5n}}}}], [M.ones(dem), F.dn(dem, sg), sz0, cc, sold, F.sz(b3), sg0, cc0], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.V{5n}}, T.Claim{T.V{5n}, T.V{3n}}, T.Claim{T.V{2n}, T.V{4n}}], [M.ones(dem), F.dn(dem, sg), cc, sg0, cc0, sg], (dn_dn(dem, sg, pos), (sga, (ccl, Unit{}))), {==}) : K.Le(Nat.add(Nat.add(M.ones(dem), F.dn(dem, sg)), cc), Nat.add(sg0, cc0))}, (ac, Unit{})), {==}), (T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}], [ta1, F.dn(dem, t1), M.ones(dem), t1], (t1l, (dn_up(dem, t1), Unit{})), {==}), T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}], [ta2, F.dn(dem, t2), M.ones(dem), t2], (t2l, (dn_up(dem, t2), Unit{})), {==}))),
    F.cn_pop0(F.cf(~F.at0, rs), F.cf(~F.at1, rs), F.cf(~F.at2, rs), F.cf(~F.at3, rs), F.cf(~F.big, rs), F.cf(~F.any, rs), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1), F.zz(n2), F.zz(n3), cn), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}], [F.cf(~F.any, rs), F.cf(~F.at0, rs), f], (mu, Unit{}), {==}))

# A step of work that does not end the craft.
def sm_on2(+t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +ks: +List<F.Which>, +open: Bool, +fire: Bool, +tn: Nat, +a: Nat, +s: Nat, +pr: U32, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +cc: Nat, +sg: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +e0: {F.cf(~F.at0, done) == 0n : Nat}, +eo: {U32.is_le(M.gap(), lo3) == open : Bool}, +sga: K.Le(sg, sg0), +sgb: K.Le(sg0, sg), +ccl: K.Le(cc, cc0), +t1l: K.Le(ta1, t1), +t2l: K.Le(ta2, t2), +ac: K.Le(Nat.mul(30n, sz0), Nat.add(Nat.mul(30n, sold), Nat.mul(30n, F.sz(b3)))), +p1: K.Le(1n, t1), +p2: K.Le(1n, t2), +s1: N.Sch30(Nat.add(cc, sg), a, 0n, F.cf(~F.at1, done), t1, b1, dl1), +l1: F.Lo(F.cf(~F.at1, done), b1, dl1, lo1), +z1: F.Nz(b1, n1), +s2: N.Sch30(Nat.add(cc, sg), s, 0n, F.cf(~F.at2, done), t2, b2, dl2), +l2: F.Lo(F.cf(~F.at2, done), b2, dl2, lo2), +z2: F.Nz(b2, n2), +o3: Out3(b3, d3, lo3, cc, 0n, F.cf(~F.at3, done)), +z3: F.Nz(b3, n3), +ck: K.Clk(t, cc, pr), +cn: F.Cn(0n <> rs, done, n1, n2, n3), +mu: K.Le(Nat.add(F.cf(~F.any, 0n <> rs), F.cf(~F.at0, 0n <> rs)), 1n+f), +on: K.On(t, cc, pr)) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.put0(F.mdump(fire, F.Ov{a, s, 0n, M.within(K.step_of(t, pr)), tn, b3, n3, rs}, ks, open), b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, False{})):
  (+ck2, +tight) = on
  sm_put(fire, t, dem, sg0, cc0, ta1, ta2, sz0, f, ks, open, tn, a, s, M.within(K.step_of(t, pr)), b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold,
    A.pred(cc), F.up(dem, sg), F.dn(dem, t1), F.dn(dem, t2), dl1, dl2, d3, e0,
    smelt30(b1, dl1, Nat.add(cc, sg), a, F.cf(~F.at1, done), t1, Nat.add(A.pred(cc), F.up(dem, sg)), a, F.dn(dem, t1), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{30n, T.V{2n}}}, T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Times{30n, T.V{2n}}}, T.K{1n}}}, [T.Claim{T.Plus{T.V{1n}, T.K{1n}}, T.Plus{T.V{4n}, T.V{5n}}}, T.Claim{T.V{5n}, T.K{1n}}, T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{3n}}}], [cc, sg, a, A.pred(cc), F.up(dem, sg), M.ones(dem)], (up_ge(dem, sg), (T.bit_le(dem), (F.le_succ_pred(cc), Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{30n, T.V{2n}}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Times{30n, T.V{2n}}}, T.V{6n}}}, [T.Claim{T.Plus{T.V{1n}, T.K{1n}}, T.Plus{T.V{5n}, T.V{7n}}}, T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{4n}}}, T.Claim{T.Plus{T.V{3n}, T.V{7n}}, T.V{6n}}], [cc, sg, a, F.dn(dem, t1), A.pred(cc), F.up(dem, sg), t1, M.ones(dem)], (up_ge(dem, sg), (F.le_succ_pred(cc), (dn_dn(dem, t1, p1), Unit{}))), {==}), s1), l1, z1,
    smelt30(b2, dl2, Nat.add(cc, sg), s, F.cf(~F.at2, done), t2, Nat.add(A.pred(cc), F.up(dem, sg)), s, F.dn(dem, t2), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{30n, T.V{2n}}}, T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Times{30n, T.V{2n}}}, T.K{1n}}}, [T.Claim{T.Plus{T.V{1n}, T.K{1n}}, T.Plus{T.V{4n}, T.V{5n}}}, T.Claim{T.V{5n}, T.K{1n}}, T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{3n}}}], [cc, sg, s, A.pred(cc), F.up(dem, sg), M.ones(dem)], (up_ge(dem, sg), (T.bit_le(dem), (F.le_succ_pred(cc), Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{30n, T.V{2n}}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Times{30n, T.V{2n}}}, T.V{6n}}}, [T.Claim{T.Plus{T.V{1n}, T.K{1n}}, T.Plus{T.V{5n}, T.V{7n}}}, T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{4n}}}, T.Claim{T.Plus{T.V{3n}, T.V{7n}}, T.V{6n}}], [cc, sg, s, F.dn(dem, t2), A.pred(cc), F.up(dem, sg), t2, M.ones(dem)], (up_ge(dem, sg), (F.le_succ_pred(cc), (dn_dn(dem, t2, p2), Unit{}))), {==}), s2), l2, z2,
    o3_up(b3, d3, lo3, cc, A.pred(cc), F.cf(~F.at3, done), T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [cc, A.pred(cc)], (F.le_succ_pred(cc), Unit{}), {==}), o3), z3, ck2,
    (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{30n, T.V{2n}}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.Times{30n, T.V{4n}}, T.Times{30n, T.V{5n}}}, T.V{6n}}, T.V{7n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}, T.Plus{T.V{6n}, T.V{8n}}}, T.Claim{T.V{8n}, T.V{7n}}, T.Claim{T.Times{30n, T.V{2n}}, T.Plus{T.Times{30n, T.V{4n}}, T.Times{30n, T.V{5n}}}}], [M.ones(dem), F.up(dem, sg), sz0, A.pred(cc), sold, F.sz(b3), sg0, cc0, cc], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.Plus{T.V{5n}, T.K{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{4n}}, T.Claim{T.V{5n}, T.V{3n}}], [M.ones(dem), F.up(dem, sg), A.pred(cc), sg0, cc, sg], (up_le(dem, sg), (F.pred_step(cc, tight), (sga, Unit{}))), {==}) : K.Le(Nat.add(Nat.add(M.ones(dem), F.up(dem, sg)), A.pred(cc)), Nat.add(sg0, cc))}, (ccl, (ac, Unit{}))), {==}), (T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}], [ta1, F.dn(dem, t1), M.ones(dem), t1], (t1l, (dn_up(dem, t1), Unit{})), {==}), T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}], [ta2, F.dn(dem, t2), M.ones(dem), t2], (t2l, (dn_up(dem, t2), Unit{})), {==}))),
    F.cn_pop0(F.cf(~F.at0, rs), F.cf(~F.at1, rs), F.cf(~F.at2, rs), F.cf(~F.at3, rs), F.cf(~F.big, rs), F.cf(~F.any, rs), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1), F.zz(n2), F.zz(n3), cn), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}], [F.cf(~F.any, rs), F.cf(~F.at0, rs), f], (mu, Unit{}), {==}))

def sm_on(+t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +ks: +List<F.Which>, +open: Bool, +fire: Bool, +tn: Nat, +a: Nat, +s: Nat, +pr: U32, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +cc: Nat, +sg: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +e0: {F.cf(~F.at0, done) == 0n : Nat}, +eo: {U32.is_le(M.gap(), lo3) == open : Bool}, +sga: K.Le(sg, sg0), +sgb: K.Le(sg0, sg), +ccl: K.Le(cc, cc0), +t1l: K.Le(ta1, t1), +t2l: K.Le(ta2, t2), +ac: K.Le(Nat.mul(30n, sz0), Nat.add(Nat.mul(30n, sold), Nat.mul(30n, F.sz(b3)))), +p1: K.Le(1n, t1), +p2: K.Le(1n, t2), +s1: N.Sch30(Nat.add(cc, sg), a, 0n, F.cf(~F.at1, done), t1, b1, dl1), +l1: F.Lo(F.cf(~F.at1, done), b1, dl1, lo1), +z1: F.Nz(b1, n1), +s2: N.Sch30(Nat.add(cc, sg), s, 0n, F.cf(~F.at2, done), t2, b2, dl2), +l2: F.Lo(F.cf(~F.at2, done), b2, dl2, lo2), +z2: F.Nz(b2, n2), +o3: Out3(b3, d3, lo3, cc, 0n, F.cf(~F.at3, done)), +z3: F.Nz(b3, n3), +ck: K.Clk(t, cc, pr), +cn: F.Cn(0n <> rs, done, n1, n2, n3), +mu: K.Le(Nat.add(F.cf(~F.any, 0n <> rs), F.cf(~F.at0, 0n <> rs)), 1n+f), +e: M.Yes(U32.is_lt(K.step_of(t, pr), K.full_of(t)))) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.put0(F.mdump(fire, F.Ov{a, s, 0n, M.within(K.step_of(t, pr)), tn, b3, n3, rs}, ks, open), b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, False{})):
  sm_on2(t, dem, sg0, cc0, ta1, ta2, sz0, f, ks, open, fire, tn, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, cc, sg, t1, t2, dl1, dl2, d3, e0, eo, sga, sgb, ccl, t1l, t2l, ac, p1, p2, s1, l1, z1, s2, l2, z2, o3, z3, ck, cn, mu, K.clk_on(t, cc, pr, ck, e))

# The metaglass goes onto the outlet belt. no: the belt with it is as it should be.
def sm_craft(xm: Maybe<&2, Nat>, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +ks: +List<F.Which>, +fire: Bool, +tn: Nat, +c0: Nat, +sq: Nat, +pr: U32, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +cc: Nat, +sg: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +e0: {F.cf(~F.at0, done) == 0n : Nat}, +eo: {U32.is_le(M.gap(), lo3) == True{} : Bool}, +sga: K.Le(sg, sg0), +sgb: K.Le(sg0, sg), +ccl: K.Le(cc, cc0), +t1l: K.Le(ta1, t1), +t2l: K.Le(ta2, t2), +ac: K.Le(Nat.mul(30n, sz0), Nat.add(Nat.mul(30n, sold), Nat.mul(30n, F.sz(b3)))), +p1: K.Le(1n, t1), +p2: K.Le(1n, t2), +s1: N.Sch30(Nat.add(cc, sg), 1n+c0, 0n, F.cf(~F.at1, done), t1, b1, dl1), +l1: F.Lo(F.cf(~F.at1, done), b1, dl1, lo1), +z1: F.Nz(b1, n1), +s2: N.Sch30(Nat.add(cc, sg), 1n+sq, 0n, F.cf(~F.at2, done), t2, b2, dl2), +l2: F.Lo(F.cf(~F.at2, done), b2, dl2, lo2), +z2: F.Nz(b2, n2), +o3: Out3(b3, d3, lo3, cc, 0n, F.cf(~F.at3, done)), +z3: F.Nz(b3, n3), +ck: K.Clk(t, cc, pr), +cn: F.Cn(0n <> rs, done, n1, n2, n3), +mu: K.Le(Nat.add(F.cf(~F.any, 0n <> rs), F.cf(~F.at0, 0n <> rs)), 1n+f), +hs: M.Yes(F.is_some(xm)), +c1l: K.Le(cc, 1n), +ck2: K.Clk(t, 29n, M.within((K.step_of(t, pr) - K.full_of(t) : U32))), +no: Out3(F.pushed(b3), 29n, lo3, 29n, 1n, F.cf(~F.at3, done)), +ns: K.Le(1n+F.sz(b3), F.sz(F.pushed(b3)))) ->
    JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.put0(F.mdump(fire, F.mcrafted(xm, c0, sq, 0n, M.within((K.step_of(t, pr) - K.full_of(t) : U32)), tn, b3, n3, rs), ks, True{}), b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, False{})):
  match xm:
    case None{}:
      Empty.absurd(JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.put0(F.mdump(fire, F.mcrafted(None{}, c0, sq, 0n, M.within((K.step_of(t, pr) - K.full_of(t) : U32)), tn, b3, n3, rs), ks, True{}), b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, False{})), M.clash(hs))
    case Some{+k}:
      sm_put(fire, t, dem, sg0, cc0, ta1, ta2, sz0, f, ks, True{}, 1n+k, c0, sq, M.within((K.step_of(t, pr) - K.full_of(t) : U32)), b1, lo1, n1, b2, lo2, n2, F.pushed(b3), lo3, 0n, n5, n6, done, M.wake(Nat.is_eq(n3, 60n), 3n, rs), sold,
        29n, Nat.add(cc, F.up(dem, sg)), F.dn(dem, t1), F.dn(dem, t2), dl1, dl2, 29n, e0,
        smelt30(b1, dl1, Nat.add(cc, sg), 1n+c0, F.cf(~F.at1, done), t1, Nat.add(29n, Nat.add(cc, F.up(dem, sg))), c0, F.dn(dem, t1), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{30n, T.Plus{T.K{1n}, T.V{2n}}}}, T.Plus{T.Plus{T.Plus{T.K{29n}, T.Plus{T.V{0n}, T.V{3n}}}, T.Times{30n, T.V{2n}}}, T.K{1n}}}, [T.Claim{T.Plus{T.V{1n}, T.K{1n}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{4n}, T.K{1n}}], [cc, sg, c0, F.up(dem, sg), M.ones(dem)], (up_ge(dem, sg), (T.bit_le(dem), Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{30n, T.Plus{T.K{1n}, T.V{2n}}}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.K{29n}, T.Plus{T.V{0n}, T.V{4n}}}, T.Times{30n, T.V{2n}}}, T.V{5n}}}, [T.Claim{T.Plus{T.V{1n}, T.K{1n}}, T.Plus{T.V{4n}, T.V{6n}}}, T.Claim{T.Plus{T.V{3n}, T.V{6n}}, T.V{5n}}], [cc, sg, c0, F.dn(dem, t1), F.up(dem, sg), t1, M.ones(dem)], (up_ge(dem, sg), (dn_dn(dem, t1, p1), Unit{})), {==}), s1), l1, z1,
        smelt30(b2, dl2, Nat.add(cc, sg), 1n+sq, F.cf(~F.at2, done), t2, Nat.add(29n, Nat.add(cc, F.up(dem, sg))), sq, F.dn(dem, t2), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{30n, T.Plus{T.K{1n}, T.V{2n}}}}, T.Plus{T.Plus{T.Plus{T.K{29n}, T.Plus{T.V{0n}, T.V{3n}}}, T.Times{30n, T.V{2n}}}, T.K{1n}}}, [T.Claim{T.Plus{T.V{1n}, T.K{1n}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{4n}, T.K{1n}}], [cc, sg, sq, F.up(dem, sg), M.ones(dem)], (up_ge(dem, sg), (T.bit_le(dem), Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{30n, T.Plus{T.K{1n}, T.V{2n}}}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.K{29n}, T.Plus{T.V{0n}, T.V{4n}}}, T.Times{30n, T.V{2n}}}, T.V{5n}}}, [T.Claim{T.Plus{T.V{1n}, T.K{1n}}, T.Plus{T.V{4n}, T.V{6n}}}, T.Claim{T.Plus{T.V{3n}, T.V{6n}}, T.V{5n}}], [cc, sg, sq, F.dn(dem, t2), F.up(dem, sg), t2, M.ones(dem)], (up_ge(dem, sg), (dn_dn(dem, t2, p2), Unit{})), {==}), s2), l2, z2,
        no, F.nz_pushed(b3), ck2,
        (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Times{30n, T.V{3n}}}, T.K{29n}}, T.Plus{T.Plus{T.Plus{T.Times{30n, T.V{4n}}, T.Times{30n, T.V{5n}}}, T.V{6n}}, T.V{7n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Times{30n, T.V{8n}}}, T.K{29n}}, T.Plus{T.Plus{T.Times{30n, T.V{5n}}, T.V{6n}}, T.V{7n}}}, T.Claim{T.Times{30n, T.V{3n}}, T.Plus{T.Times{30n, T.V{4n}}, T.Times{30n, T.V{8n}}}}], [M.ones(dem), cc, F.up(dem, sg), sz0, sold, F.sz(F.pushed(b3)), sg0, cc0, F.sz(b3)], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Times{30n, T.V{3n}}}, T.K{29n}}, T.Plus{T.Plus{T.Times{30n, T.V{4n}}, T.V{5n}}, T.V{6n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.Times{30n, T.V{3n}}}, T.K{29n}}, T.Plus{T.Times{30n, T.V{4n}}, T.V{7n}}}, T.Claim{T.V{7n}, T.V{5n}}, T.Claim{T.V{1n}, T.V{6n}}], [M.ones(dem), cc, F.up(dem, sg), F.sz(b3), F.sz(F.pushed(b3)), sg0, cc0, sg], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{30n, T.V{2n}}}, T.K{29n}}, T.Plus{T.Times{30n, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{28n, T.V{2n}}}, T.K{27n}}, T.Plus{T.Times{28n, T.V{3n}}, T.V{4n}}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}], [M.ones(dem), F.up(dem, sg), F.sz(b3), F.sz(F.pushed(b3)), sg], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{28n, T.V{2n}}}, T.K{27n}}, T.Plus{T.Times{28n, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{26n, T.V{2n}}}, T.K{25n}}, T.Plus{T.Times{26n, T.V{3n}}, T.V{4n}}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}], [M.ones(dem), F.up(dem, sg), F.sz(b3), F.sz(F.pushed(b3)), sg], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{26n, T.V{2n}}}, T.K{25n}}, T.Plus{T.Times{26n, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{24n, T.V{2n}}}, T.K{23n}}, T.Plus{T.Times{24n, T.V{3n}}, T.V{4n}}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}], [M.ones(dem), F.up(dem, sg), F.sz(b3), F.sz(F.pushed(b3)), sg], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{24n, T.V{2n}}}, T.K{23n}}, T.Plus{T.Times{24n, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{22n, T.V{2n}}}, T.K{21n}}, T.Plus{T.Times{22n, T.V{3n}}, T.V{4n}}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}], [M.ones(dem), F.up(dem, sg), F.sz(b3), F.sz(F.pushed(b3)), sg], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{22n, T.V{2n}}}, T.K{21n}}, T.Plus{T.Times{22n, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.K{19n}}, T.Plus{T.Times{20n, T.V{3n}}, T.V{4n}}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}], [M.ones(dem), F.up(dem, sg), F.sz(b3), F.sz(F.pushed(b3)), sg], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.K{19n}}, T.Plus{T.Times{20n, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{18n, T.V{2n}}}, T.K{17n}}, T.Plus{T.Times{18n, T.V{3n}}, T.V{4n}}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}], [M.ones(dem), F.up(dem, sg), F.sz(b3), F.sz(F.pushed(b3)), sg], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{18n, T.V{2n}}}, T.K{17n}}, T.Plus{T.Times{18n, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{16n, T.V{2n}}}, T.K{15n}}, T.Plus{T.Times{16n, T.V{3n}}, T.V{4n}}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}], [M.ones(dem), F.up(dem, sg), F.sz(b3), F.sz(F.pushed(b3)), sg], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{16n, T.V{2n}}}, T.K{15n}}, T.Plus{T.Times{16n, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{14n, T.V{2n}}}, T.K{13n}}, T.Plus{T.Times{14n, T.V{3n}}, T.V{4n}}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}], [M.ones(dem), F.up(dem, sg), F.sz(b3), F.sz(F.pushed(b3)), sg], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{14n, T.V{2n}}}, T.K{13n}}, T.Plus{T.Times{14n, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{12n, T.V{2n}}}, T.K{11n}}, T.Plus{T.Times{12n, T.V{3n}}, T.V{4n}}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}], [M.ones(dem), F.up(dem, sg), F.sz(b3), F.sz(F.pushed(b3)), sg], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{12n, T.V{2n}}}, T.K{11n}}, T.Plus{T.Times{12n, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{10n, T.V{2n}}}, T.K{9n}}, T.Plus{T.Times{10n, T.V{3n}}, T.V{4n}}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}], [M.ones(dem), F.up(dem, sg), F.sz(b3), F.sz(F.pushed(b3)), sg], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{10n, T.V{2n}}}, T.K{9n}}, T.Plus{T.Times{10n, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{8n, T.V{2n}}}, T.K{7n}}, T.Plus{T.Times{8n, T.V{3n}}, T.V{4n}}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}], [M.ones(dem), F.up(dem, sg), F.sz(b3), F.sz(F.pushed(b3)), sg], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{8n, T.V{2n}}}, T.K{7n}}, T.Plus{T.Times{8n, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{6n, T.V{2n}}}, T.K{5n}}, T.Plus{T.Times{6n, T.V{3n}}, T.V{4n}}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}], [M.ones(dem), F.up(dem, sg), F.sz(b3), F.sz(F.pushed(b3)), sg], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{6n, T.V{2n}}}, T.K{5n}}, T.Plus{T.Times{6n, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{4n, T.V{2n}}}, T.K{3n}}, T.Plus{T.Times{4n, T.V{3n}}, T.V{4n}}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}], [M.ones(dem), F.up(dem, sg), F.sz(b3), F.sz(F.pushed(b3)), sg], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{4n, T.V{2n}}}, T.K{3n}}, T.Plus{T.Times{4n, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{2n, T.V{2n}}}, T.K{1n}}, T.Plus{T.Times{2n, T.V{3n}}, T.V{4n}}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}], [M.ones(dem), F.up(dem, sg), F.sz(b3), F.sz(F.pushed(b3)), sg], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{2n, T.V{2n}}}, T.K{1n}}, T.Plus{T.Times{2n, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.Plus{T.V{4n}, T.K{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}], [M.ones(dem), F.up(dem, sg), F.sz(b3), F.sz(F.pushed(b3)), sg], (up_le(dem, sg), (ns, (ns, Unit{}))), {==}) : K.Le(Nat.add(Nat.add(Nat.add(M.ones(dem), F.up(dem, sg)), Nat.mul(2n, F.sz(b3))), 1n), Nat.add(Nat.mul(2n, F.sz(F.pushed(b3))), sg))}, (ns, (ns, Unit{}))), {==}) : K.Le(Nat.add(Nat.add(Nat.add(M.ones(dem), F.up(dem, sg)), Nat.mul(4n, F.sz(b3))), 3n), Nat.add(Nat.mul(4n, F.sz(F.pushed(b3))), sg))}, (ns, (ns, Unit{}))), {==}) : K.Le(Nat.add(Nat.add(Nat.add(M.ones(dem), F.up(dem, sg)), Nat.mul(6n, F.sz(b3))), 5n), Nat.add(Nat.mul(6n, F.sz(F.pushed(b3))), sg))}, (ns, (ns, Unit{}))), {==}) : K.Le(Nat.add(Nat.add(Nat.add(M.ones(dem), F.up(dem, sg)), Nat.mul(8n, F.sz(b3))), 7n), Nat.add(Nat.mul(8n, F.sz(F.pushed(b3))), sg))}, (ns, (ns, Unit{}))), {==}) : K.Le(Nat.add(Nat.add(Nat.add(M.ones(dem), F.up(dem, sg)), Nat.mul(10n, F.sz(b3))), 9n), Nat.add(Nat.mul(10n, F.sz(F.pushed(b3))), sg))}, (ns, (ns, Unit{}))), {==}) : K.Le(Nat.add(Nat.add(Nat.add(M.ones(dem), F.up(dem, sg)), Nat.mul(12n, F.sz(b3))), 11n), Nat.add(Nat.mul(12n, F.sz(F.pushed(b3))), sg))}, (ns, (ns, Unit{}))), {==}) : K.Le(Nat.add(Nat.add(Nat.add(M.ones(dem), F.up(dem, sg)), Nat.mul(14n, F.sz(b3))), 13n), Nat.add(Nat.mul(14n, F.sz(F.pushed(b3))), sg))}, (ns, (ns, Unit{}))), {==}) : K.Le(Nat.add(Nat.add(Nat.add(M.ones(dem), F.up(dem, sg)), Nat.mul(16n, F.sz(b3))), 15n), Nat.add(Nat.mul(16n, F.sz(F.pushed(b3))), sg))}, (ns, (ns, Unit{}))), {==}) : K.Le(Nat.add(Nat.add(Nat.add(M.ones(dem), F.up(dem, sg)), Nat.mul(18n, F.sz(b3))), 17n), Nat.add(Nat.mul(18n, F.sz(F.pushed(b3))), sg))}, (ns, (ns, Unit{}))), {==}) : K.Le(Nat.add(Nat.add(Nat.add(M.ones(dem), F.up(dem, sg)), Nat.mul(20n, F.sz(b3))), 19n), Nat.add(Nat.mul(20n, F.sz(F.pushed(b3))), sg))}, (ns, (ns, Unit{}))), {==}) : K.Le(Nat.add(Nat.add(Nat.add(M.ones(dem), F.up(dem, sg)), Nat.mul(22n, F.sz(b3))), 21n), Nat.add(Nat.mul(22n, F.sz(F.pushed(b3))), sg))}, (ns, (ns, Unit{}))), {==}) : K.Le(Nat.add(Nat.add(Nat.add(M.ones(dem), F.up(dem, sg)), Nat.mul(24n, F.sz(b3))), 23n), Nat.add(Nat.mul(24n, F.sz(F.pushed(b3))), sg))}, (ns, (ns, Unit{}))), {==}) : K.Le(Nat.add(Nat.add(Nat.add(M.ones(dem), F.up(dem, sg)), Nat.mul(26n, F.sz(b3))), 25n), Nat.add(Nat.mul(26n, F.sz(F.pushed(b3))), sg))}, (ns, (ns, Unit{}))), {==}) : K.Le(Nat.add(Nat.add(Nat.add(M.ones(dem), F.up(dem, sg)), Nat.mul(28n, F.sz(b3))), 27n), Nat.add(Nat.mul(28n, F.sz(F.pushed(b3))), sg))}, (ns, (ns, Unit{}))), {==}) : K.Le(Nat.add(Nat.add(Nat.add(M.ones(dem), F.up(dem, sg)), Nat.mul(30n, F.sz(b3))), 29n), Nat.add(Nat.mul(30n, F.sz(F.pushed(b3))), sg))}, (sga, (ccl, Unit{}))), {==}) : K.Le(Nat.add(Nat.add(Nat.add(Nat.add(M.ones(dem), cc), F.up(dem, sg)), Nat.mul(30n, F.sz(b3))), 29n), Nat.add(Nat.add(Nat.mul(30n, F.sz(F.pushed(b3))), sg0), cc0))}, (ac, Unit{})), {==}), (T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}], [ta1, F.dn(dem, t1), M.ones(dem), t1], (t1l, (dn_up(dem, t1), Unit{})), {==}), T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}], [ta2, F.dn(dem, t2), M.ones(dem), t2], (t2l, (dn_up(dem, t2), Unit{})), {==}))),
        F.cn_push3(Nat.is_eq(n3, 60n), rs, 0n <> done, n3, n1, n2, {==}, F.cn_pop0(F.cf(~F.at0, rs), F.cf(~F.at1, rs), F.cf(~F.at2, rs), F.cf(~F.at3, rs), F.cf(~F.big, rs), F.cf(~F.any, rs), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1), F.zz(n2), F.zz(n3), cn)), mu_wake(Nat.is_eq(n3, 60n), rs, f, mu))

# The craft ends when the outlet belt is empty, or when what is on it leaves in this tick. Its entrance is open.
def sm_over3(b3: F.Pos, open: Bool, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +ks: +List<F.Which>, +fire: Bool, +tn: Nat, +c0: Nat, +sq: Nat, +pr: U32, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +cc: Nat, +sg: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +e0: {F.cf(~F.at0, done) == 0n : Nat}, +eo: {U32.is_le(M.gap(), lo3) == open : Bool}, +sga: K.Le(sg, sg0), +sgb: K.Le(sg0, sg), +ccl: K.Le(cc, cc0), +t1l: K.Le(ta1, t1), +t2l: K.Le(ta2, t2), +ac: K.Le(Nat.mul(30n, sz0), Nat.add(Nat.mul(30n, sold), Nat.mul(30n, F.sz(b3)))), +p1: K.Le(1n, t1), +p2: K.Le(1n, t2), +s1: N.Sch30(Nat.add(cc, sg), 1n+c0, 0n, F.cf(~F.at1, done), t1, b1, dl1), +l1: F.Lo(F.cf(~F.at1, done), b1, dl1, lo1), +z1: F.Nz(b1, n1), +s2: N.Sch30(Nat.add(cc, sg), 1n+sq, 0n, F.cf(~F.at2, done), t2, b2, dl2), +l2: F.Lo(F.cf(~F.at2, done), b2, dl2, lo2), +z2: F.Nz(b2, n2), +o3: Out3(b3, d3, lo3, cc, 0n, F.cf(~F.at3, done)), +z3: F.Nz(b3, n3), +ck: K.Clk(t, cc, pr), +cn: F.Cn(0n <> rs, done, n1, n2, n3), +mu: K.Le(Nat.add(F.cf(~F.any, 0n <> rs), F.cf(~F.at0, 0n <> rs)), 1n+f), +h3: M.Yes(F.has3(ks)), +c1l: K.Le(cc, 1n), +ck2: K.Clk(t, 29n, M.within((K.step_of(t, pr) - K.full_of(t) : U32)))) ->
    JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.put0(F.mdump(fire, F.mcrafted(F.mscan(ks, tn, F.can3(open, b3)), c0, sq, 0n, M.within((K.step_of(t, pr) - K.full_of(t) : U32)), tn, b3, n3, rs), ks, open), b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, False{})):
  match b3:
    case F.P0{}:
      match open:
        case True{}:
          (+og, +ol) = o3
          sm_craft(F.mscan(ks, tn, True{}), t, dem, sg0, cc0, ta1, ta2, sz0, f, ks, fire, tn, c0, sq, pr, b1, lo1, n1, b2, lo2, n2, F.P0{}, lo3, n3, n5, n6, done, rs, sold, cc, sg, t1, t2, dl1, dl2, d3, e0, eo, sga, sgb, ccl, t1l, t2l, ac, p1, p2, s1, l1, z1, s2, l2, z2, o3, z3, ck, cn, mu, F.scan_some(ks, tn, h3), c1l, ck2,
            (kt1(), (F.pos_new(), (kt2(), (T.lin(T.Claim{T.Plus{T.K{29n}, T.V{0n}}, T.Plus{T.K{29n}, T.K{1n}}}, [T.Claim{T.V{0n}, T.K{1n}}], [F.cf(~F.at3, done)], (cn_v3(F.cf(~F.at0, 0n <> rs), F.cf(~F.at1, 0n <> rs), F.cf(~F.at2, 0n <> rs), F.cf(~F.at3, 0n <> rs), F.cf(~F.big, 0n <> rs), F.cf(~F.any, 0n <> rs), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1), F.zz(n2), F.zz(n3), cn), Unit{}), {==}), (ol, F.pos_mono(18n, 29n, lo3, ol, kt3(), F.open18(lo3, ol, og))))))), kt4())
        case False{}:
          (+og, +ol) = o3
          Empty.absurd(JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.put0(F.mdump(fire, F.mcrafted(F.mscan(ks, tn, F.can3(False{}, F.P0{})), c0, sq, 0n, M.within((K.step_of(t, pr) - K.full_of(t) : U32)), tn, F.P0{}, n3, rs), ks, False{}), b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, False{})), F.yes_no(U32.is_le(M.gap(), lo3), og, eo))
    case F.P1{+p}:
      match open:
        case True{}:
          (+ip, +r0) = o3
          (+pp, +r1) = r0
          (+d1, +r2) = r1
          (+dd, +r3) = r2
          (+ol, +pl) = r3
          +le1 = {T.lin(T.Claim{T.V{0n}, T.K{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}, T.Claim{T.V{2n}, T.K{1n}}], [d3, F.cf(~F.at3, done), cc], (dd, (c1l, Unit{})), {==}) : K.Le(d3, 1n)}
          sm_craft(F.mscan(ks, tn, True{}), t, dem, sg0, cc0, ta1, ta2, sz0, f, ks, fire, tn, c0, sq, pr, b1, lo1, n1, b2, lo2, n2, F.P1{p}, lo3, n3, n5, n6, done, rs, sold, cc, sg, t1, t2, dl1, dl2, d3, e0, eo, sga, sgb, ccl, t1l, t2l, ac, p1, p2, s1, l1, z1, s2, l2, z2, o3, z3, ck, cn, mu, F.scan_some(ks, tn, h3), c1l, ck2,
            (ip, (F.pos_mono(d3, 1n, p, ip, le1, pp), (kt5(), (kt4(), (T.lin(T.Claim{T.V{0n}, T.K{0n}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.Plus{T.V{2n}, T.K{0n}}}, T.Claim{T.V{2n}, T.K{1n}}, T.Claim{T.K{1n}, T.V{1n}}], [F.cf(~F.at3, done), d3, cc], (dd, (c1l, (d1, Unit{}))), {==}), kt6()))))), kt7())
        case False{}:
          (+ip, +r0) = o3
          (+pp, +r1) = r0
          (+d1, +r2) = r1
          (+dd, +r3) = r2
          (+ol, +pl) = r3
          +le1 = {T.lin(T.Claim{T.V{0n}, T.K{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}, T.Claim{T.V{2n}, T.K{1n}}], [d3, F.cf(~F.at3, done), cc], (dd, (c1l, Unit{})), {==}) : K.Le(d3, 1n)}
          Empty.absurd(JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.put0(F.mdump(fire, F.mcrafted(F.mscan(ks, tn, F.can3(False{}, F.P1{p})), c0, sq, 0n, M.within((K.step_of(t, pr) - K.full_of(t) : U32)), tn, F.P1{p}, n3, rs), ks, False{}), b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, False{})), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.K{18n}, T.V{0n}}, T.Claim{T.V{0n}, T.K{1n}}], [d3], (F.shut18(lo3, d3, ol, eo, pl), (le1, Unit{})), {==})))
    case F.P2{+p, +q}:
      (+ip, +r0) = o3
      (+pp, +r1) = r0
      (+q0, +r2) = r1
      (+v1, +r3) = r2
      (+v0, +cl) = r3
      Empty.absurd(JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.put0(F.mdump(fire, F.mcrafted(F.mscan(ks, tn, F.can3(open, F.P2{p, q})), c0, sq, 0n, M.within((K.step_of(t, pr) - K.full_of(t) : U32)), tn, F.P2{p, q}, n3, rs), ks, open), b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, False{})), M.clash(v1))
    case F.P3{+p, +q, +r}:
      Empty.absurd(JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.put0(F.mdump(fire, F.mcrafted(F.mscan(ks, tn, F.can3(open, F.P3{p, q, r})), c0, sq, 0n, M.within((K.step_of(t, pr) - K.full_of(t) : U32)), tn, F.P3{p, q, r}, n3, rs), ks, open), b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, False{})), o3)

def sm_over2(+t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +ks: +List<F.Which>, +open: Bool, +fire: Bool, +tn: Nat, +c0: Nat, +sq: Nat, +pr: U32, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +cc: Nat, +sg: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +e0: {F.cf(~F.at0, done) == 0n : Nat}, +eo: {U32.is_le(M.gap(), lo3) == open : Bool}, +sga: K.Le(sg, sg0), +sgb: K.Le(sg0, sg), +ccl: K.Le(cc, cc0), +t1l: K.Le(ta1, t1), +t2l: K.Le(ta2, t2), +ac: K.Le(Nat.mul(30n, sz0), Nat.add(Nat.mul(30n, sold), Nat.mul(30n, F.sz(b3)))), +p1: K.Le(1n, t1), +p2: K.Le(1n, t2), +s1: N.Sch30(Nat.add(cc, sg), 1n+c0, 0n, F.cf(~F.at1, done), t1, b1, dl1), +l1: F.Lo(F.cf(~F.at1, done), b1, dl1, lo1), +z1: F.Nz(b1, n1), +s2: N.Sch30(Nat.add(cc, sg), 1n+sq, 0n, F.cf(~F.at2, done), t2, b2, dl2), +l2: F.Lo(F.cf(~F.at2, done), b2, dl2, lo2), +z2: F.Nz(b2, n2), +o3: Out3(b3, d3, lo3, cc, 0n, F.cf(~F.at3, done)), +z3: F.Nz(b3, n3), +ck: K.Clk(t, cc, pr), +cn: F.Cn(0n <> rs, done, n1, n2, n3), +mu: K.Le(Nat.add(F.cf(~F.any, 0n <> rs), F.cf(~F.at0, 0n <> rs)), 1n+f), +h3: M.Yes(F.has3(ks)), +ov: K.Over(t, cc, pr)) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.put0(F.mdump(fire, F.mcrafted(F.mscan(ks, tn, F.can3(open, b3)), c0, sq, 0n, M.within((K.step_of(t, pr) - K.full_of(t) : U32)), tn, b3, n3, rs), ks, open), b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, False{})):
  (+ck2, +c1l) = ov
  sm_over3(b3, open, t, dem, sg0, cc0, ta1, ta2, sz0, f, ks, fire, tn, c0, sq, pr, b1, lo1, n1, b2, lo2, n2, lo3, n3, n5, n6, done, rs, sold, cc, sg, t1, t2, dl1, dl2, d3, e0, eo, sga, sgb, ccl, t1l, t2l, ac, p1, p2, s1, l1, z1, s2, l2, z2, o3, z3, ck, cn, mu, h3, c1l, ck2)

def sm_heat(unf: Bool, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +ks: +List<F.Which>, +open: Bool, +fire: Bool, +tn: Nat, +c0: Nat, +sq: Nat, +pr: U32, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +cc: Nat, +sg: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +e0: {F.cf(~F.at0, done) == 0n : Nat}, +eo: {U32.is_le(M.gap(), lo3) == open : Bool}, +sga: K.Le(sg, sg0), +sgb: K.Le(sg0, sg), +ccl: K.Le(cc, cc0), +t1l: K.Le(ta1, t1), +t2l: K.Le(ta2, t2), +ac: K.Le(Nat.mul(30n, sz0), Nat.add(Nat.mul(30n, sold), Nat.mul(30n, F.sz(b3)))), +p1: K.Le(1n, t1), +p2: K.Le(1n, t2), +s1: N.Sch30(Nat.add(cc, sg), 1n+c0, 0n, F.cf(~F.at1, done), t1, b1, dl1), +l1: F.Lo(F.cf(~F.at1, done), b1, dl1, lo1), +z1: F.Nz(b1, n1), +s2: N.Sch30(Nat.add(cc, sg), 1n+sq, 0n, F.cf(~F.at2, done), t2, b2, dl2), +l2: F.Lo(F.cf(~F.at2, done), b2, dl2, lo2), +z2: F.Nz(b2, n2), +o3: Out3(b3, d3, lo3, cc, 0n, F.cf(~F.at3, done)), +z3: F.Nz(b3, n3), +ck: K.Clk(t, cc, pr), +cn: F.Cn(0n <> rs, done, n1, n2, n3), +mu: K.Le(Nat.add(F.cf(~F.any, 0n <> rs), F.cf(~F.at0, 0n <> rs)), 1n+f), +h3: M.Yes(F.has3(ks)), +eu: {U32.is_lt(K.step_of(t, pr), K.full_of(t)) == unf : Bool}) ->
    JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.put0(F.mdump(fire, Q.mheat(unf, c0, sq, 0n, K.step_of(t, pr), K.full_of(t), tn, ks, open, b3, n3, rs), ks, open), b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, False{})):
  match unf:
    case True{}:
      sm_on(t, dem, sg0, cc0, ta1, ta2, sz0, f, ks, open, fire, tn, 1n+c0, 1n+sq, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, cc, sg, t1, t2, dl1, dl2, d3, e0, eo, sga, sgb, ccl, t1l, t2l, ac, p1, p2, s1, l1, z1, s2, l2, z2, o3, z3, ck, cn, mu, eu)
    case False{}:
      sm_over2(t, dem, sg0, cc0, ta1, ta2, sz0, f, ks, open, fire, tn, c0, sq, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, cc, sg, t1, t2, dl1, dl2, d3, e0, eo, sga, sgb, ccl, t1l, t2l, ac, p1, p2, s1, l1, z1, s2, l2, z2, o3, z3, ck, cn, mu, h3, K.clk_over(t, cc, pr, ck, eu))

# The kiln's update keeps the invariant, for every state of its stock.
def sm_core(rd: Bool, a: Nat, s: Nat, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +ks: +List<F.Which>, +open: Bool, +fire: Bool, +tn: Nat, +pr: U32, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +cc: Nat, +sg: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +e0: {F.cf(~F.at0, done) == 0n : Nat}, +eo: {U32.is_le(M.gap(), lo3) == open : Bool}, +sga: K.Le(sg, sg0), +sgb: K.Le(sg0, sg), +ccl: K.Le(cc, cc0), +t1l: K.Le(ta1, t1), +t2l: K.Le(ta2, t2), +ac: K.Le(Nat.mul(30n, sz0), Nat.add(Nat.mul(30n, sold), Nat.mul(30n, F.sz(b3)))), +p1: K.Le(1n, t1), +p2: K.Le(1n, t2), +s1: N.Sch30(Nat.add(cc, sg), a, 0n, F.cf(~F.at1, done), t1, b1, dl1), +l1: F.Lo(F.cf(~F.at1, done), b1, dl1, lo1), +z1: F.Nz(b1, n1), +s2: N.Sch30(Nat.add(cc, sg), s, 0n, F.cf(~F.at2, done), t2, b2, dl2), +l2: F.Lo(F.cf(~F.at2, done), b2, dl2, lo2), +z2: F.Nz(b2, n2), +o3: Out3(b3, d3, lo3, cc, 0n, F.cf(~F.at3, done)), +z3: F.Nz(b3, n3), +ck: K.Clk(t, cc, pr), +cn: F.Cn(0n <> rs, done, n1, n2, n3), +mu: K.Le(Nat.add(F.cf(~F.any, 0n <> rs), F.cf(~F.at0, 0n <> rs)), 1n+f), +h3: M.Yes(F.has3(ks)), +cold: Cold(rd, sg)) ->
    JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.put0(F.mdump(fire, Q.mcook(rd, a, s, 0n, pr, tn, K.gain_of(t), K.full_of(t), ks, open, b3, n3, rs), ks, open), b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, False{})):
  match rd:
    case False{}:
      sm_idle(t, dem, sg0, cc0, ta1, ta2, sz0, f, ks, open, fire, tn, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, cc, sg, t1, t2, dl1, dl2, d3, e0, eo, sga, sgb, ccl, t1l, t2l, ac, p1, p2, s1, l1, z1, s2, l2, z2, o3, z3, ck, cn, mu, cold)
    case True{}:
      match a:
        case 0n:
          sm_idle(t, dem, sg0, cc0, ta1, ta2, sz0, f, ks, open, fire, tn, 0n, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, cc, sg, t1, t2, dl1, dl2, d3, e0, eo, sga, sgb, ccl, t1l, t2l, ac, p1, p2, s1, l1, z1, s2, l2, z2, o3, z3, ck, cn, mu, low_pos(cc, sg, low30(b1, dl1, Nat.add(cc, sg), 0n, F.cf(~F.at1, done), t1, kt8(), s1), K.clk_le(t, cc, pr, ck)))
        case 1n+(+c0):
          match s:
            case 0n:
              sm_idle(t, dem, sg0, cc0, ta1, ta2, sz0, f, ks, open, fire, tn, 1n+c0, 0n, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, cc, sg, t1, t2, dl1, dl2, d3, e0, eo, sga, sgb, ccl, t1l, t2l, ac, p1, p2, s1, l1, z1, s2, l2, z2, o3, z3, ck, cn, mu, low_pos(cc, sg, low30(b2, dl2, Nat.add(cc, sg), 0n, F.cf(~F.at2, done), t2, kt8(), s2), K.clk_le(t, cc, pr, ck)))
            case 1n+(+sq):
              sm_heat(U32.is_lt(K.step_of(t, pr), K.full_of(t)), t, dem, sg0, cc0, ta1, ta2, sz0, f, ks, open, fire, tn, c0, sq, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, cc, sg, t1, t2, dl1, dl2, d3, e0, eo, sga, sgb, ccl, t1l, t2l, ac, p1, p2, s1, l1, z1, s2, l2, z2, o3, z3, ck, cn, mu, h3, {==})

def nap_le.if(c: Bool, +n: Nat, e: {Nat.is_lt(n, 60n) == c : Bool}, h: K.Le(n, 60n)) -> K.Le(M.doze(c, n), 60n):
  match c:
    case True{}:
      A.succ_le_of_lt(n, 60n, e)
    case False{}:
      h

def nap_le(+n: Nat, h: K.Le(n, 60n)) -> K.Le(F.nap(n), 60n):
  nap_le.if(Nat.is_lt(n, 60n), n, {==}, h)

def mu_gone(+rs: +List<Nat>, +f: Nat, +mu: K.Le(Nat.add(F.cf(~F.any, rs), F.cf(~F.at0, rs)), f)) -> K.Le(Nat.add(F.cf(~F.any, M.swap(rs)), F.cf(~F.at0, M.swap(rs))), f):
  %Equal.sym(Nat, F.cf(~F.any, M.swap(rs)), F.cf(~F.any, rs), F.cf_swap(~F.any, rs)) : K.Le(Nat.add(_, F.cf(~F.at0, M.swap(rs))), f)
  %Equal.sym(Nat, F.cf(~F.at0, M.swap(rs)), F.cf(~F.at0, rs), F.cf_swap(~F.at0, rs)) : K.Le(Nat.add(F.cf(~F.any, rs), _), f)
  mu

def nb(b: Bool, +hb: M.Yes(b), +x: Nat, +y: Nat, +h: K.Le(Nat.add(Nat.add(M.ones(b), x), y), 0n)) -> Empty:
  match b:
    case True{}:
      M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{0n}}], [x, y], (h, Unit{}), {==}))
    case False{}:
      A.false_true(hb)

# No block past the seventh is in the lists.
def no_big(+j: Nat, +rs: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +cn: F.Cn((8n+j) <> rs, done, n1, n2, n3)) -> Empty:
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  nb(Nat.is_le(8n, 8n+j), F.big8(j), F.cf(~F.big, rs), F.cf(~F.big, done), c8)

def jn_cn(+t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +vs: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +cc: Nat, +sg: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +a: Nat, +s: Nat, +pr: U32, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +j: JN(t, dem, sg0, cc0, ta1, ta2, sz0, vs, v1, v2, v3, cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, todo, sold)) -> F.Cn(todo, done, n1, n2, n3):
  (+s1, +r0) = j
  (+l1, +r1) = r0
  (+z1, +r2) = r1
  (+s2, +r3) = r2
  (+l2, +r4) = r3
  (+z2, +r5) = r4
  (+o3, +r6) = r5
  (+z3, +r7) = r6
  (+ck, +r8) = r7
  (+sr, +cn) = r8
  cn

def jn_at_vs(+x: Nat, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +cc: Nat, +sg: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +a: Nat, +s: Nat, +pr: U32, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +e: {x == 0n : Nat}, +j: JN(t, dem, sg0, cc0, ta1, ta2, sz0, x, v1, v2, v3, cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, todo, sold)) -> JN(t, dem, sg0, cc0, ta1, ta2, sz0, 0n, v1, v2, v3, cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, todo, sold):
  %e : JN(t, dem, sg0, cc0, ta1, ta2, sz0, _, v1, v2, v3, cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, todo, sold)
  j

def jn_at_v1(+x: Nat, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +vs: Nat, +v2: Nat, +v3: Nat, +cc: Nat, +sg: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +a: Nat, +s: Nat, +pr: U32, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +e: {x == 0n : Nat}, +j: JN(t, dem, sg0, cc0, ta1, ta2, sz0, vs, x, v2, v3, cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, todo, sold)) -> JN(t, dem, sg0, cc0, ta1, ta2, sz0, vs, 0n, v2, v3, cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, todo, sold):
  %e : JN(t, dem, sg0, cc0, ta1, ta2, sz0, vs, _, v2, v3, cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, todo, sold)
  j

def jn_at_v2(+x: Nat, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +vs: Nat, +v1: Nat, +v3: Nat, +cc: Nat, +sg: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +a: Nat, +s: Nat, +pr: U32, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +e: {x == 0n : Nat}, +j: JN(t, dem, sg0, cc0, ta1, ta2, sz0, vs, v1, x, v3, cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, todo, sold)) -> JN(t, dem, sg0, cc0, ta1, ta2, sz0, vs, v1, 0n, v3, cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, todo, sold):
  %e : JN(t, dem, sg0, cc0, ta1, ta2, sz0, vs, v1, _, v3, cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, todo, sold)
  j

def jn_at_v3(+x: Nat, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +vs: Nat, +v1: Nat, +v2: Nat, +cc: Nat, +sg: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +a: Nat, +s: Nat, +pr: U32, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +e: {x == 0n : Nat}, +j: JN(t, dem, sg0, cc0, ta1, ta2, sz0, vs, v1, v2, x, cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, todo, sold)) -> JN(t, dem, sg0, cc0, ta1, ta2, sz0, vs, v1, v2, 0n, cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, todo, sold):
  %e : JN(t, dem, sg0, cc0, ta1, ta2, sz0, vs, v1, v2, _, cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, todo, sold)
  j

def sch_p0_30(dl: F.Dl, +c: Nat, +x: Nat, +vs: Nat, +va: Nat, +vb: Nat, +tu: Nat, +sch: N.Sch30(c, x, vs, va, tu, F.P0{}, dl)) -> N.Sch30(c, x, vs, vb, tu, F.P0{}, dl):
  match dl:
    case F.D0{}:
      sch
    case F.D1{+d}:
      Empty.absurd(N.Sch30(c, x, vs, vb, tu, F.P0{}, F.D1{d}), sch)
    case F.D2{+d, +e}:
      Empty.absurd(N.Sch30(c, x, vs, vb, tu, F.P0{}, F.D2{d, e}), sch)
    case F.D3{+d, +e, +f}:
      Empty.absurd(N.Sch30(c, x, vs, vb, tu, F.P0{}, F.D3{d, e, f}), sch)

def lof_p0_30(dl: F.Dl, +c: Nat, +x: Nat, +vs: Nat, +va: Nat, +tu: Nat, +lo: U32, +opn: T.Below(M.gap(), lo), +sch: N.Sch30(c, x, vs, va, tu, F.P0{}, dl)) -> F.LoF(F.P0{}, dl, lo):
  match dl:
    case F.D0{}:
      opn
    case F.D1{+d}:
      Empty.absurd(F.LoF(F.P0{}, F.D1{d}, lo), sch)
    case F.D2{+d, +e}:
      Empty.absurd(F.LoF(F.P0{}, F.D2{d, e}, lo), sch)
    case F.D3{+d, +e, +f}:
      Empty.absurd(F.LoF(F.P0{}, F.D3{d, e, f}, lo), sch)

# ---- Belt 1 ----

# The belt moved: its new schedule is the one of the visit lemma.
def v1_put(o: F.Out, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +cc: Nat, +sg: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +e1: {F.cf(~F.at1, done) == 0n : Nat}, +res: N.Res30(Nat.add(cc, sg), F.cf(~F.at0, done), t1, o), +mu: K.Le(Nat.add(F.cf(~F.any, 1n <> rs), F.cf(~F.at0, 1n <> rs)), 1n+f),
  +s2: N.Sch30(Nat.add(cc, sg), s, F.cf(~F.at0, done), F.cf(~F.at2, done), t2, b2, dl2), +l2: F.Lo(F.cf(~F.at2, done), b2, dl2, lo2), +z2: F.Nz(b2, n2), +o3: Out3(b3, d3, lo3, cc, F.cf(~F.at0, done), F.cf(~F.at3, done)), +z3: F.Nz(b3, n3), +ck: K.Clk(t, cc, pr), +sr: SR(F.cf(~F.at0, done), dem, sg0, cc0, ta1, ta2, sz0, sold, F.sz(b3), sg, cc, t1, t2), +cn: F.Cn(1n <> rs, done, n1, n2, n3)) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.put1(o, s, 0n, pr, tn, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, False{})):
  match o:
    case F.Out{+x, +b, +lo}:
      (+dl, +w0) = res
      (+sch, +lof) = w0
      %Equal.sym(Nat, F.cf(~F.at1, done), 0n, e1) : M.Both(K.Le(Nat.add(F.cf(~F.any, rs), F.cf(~F.at0, rs)), f), JG(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), 1n+_, F.cf(~F.at2, done), F.cf(~F.at3, done), x, s, pr, b, lo, 0n, b2, lo2, n2, b3, lo3, n3, 1n <> done, rs, sold))
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{0n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}], [F.cf(~F.any, rs), F.cf(~F.at0, rs), f], (mu, Unit{}), {==}), (cc, (sg, (t1, (t2, (dl, (dl2, (d3, (sch, (lof, (F.nz0(b), (s2, (l2, (z2, (o3, (z3, (ck, (sr, F.cn_stay1(F.cf(~F.at0, rs), F.cf(~F.at1, rs), F.cf(~F.at2, rs), F.cf(~F.at3, rs), F.cf(~F.big, rs), F.cf(~F.any, rs), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1), F.zz(n2), F.zz(n3), cn)))))))))))))))))))

# The empty belt naps, and leaves the update list once it has slept 60 ticks.
def v1_nap(gone: Bool, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +cc: Nat, +sg: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +e1: {F.cf(~F.at1, done) == 0n : Nat}, +eg: {Nat.is_eq(F.nap(n1), 60n) == gone : Bool}, +mu: K.Le(Nat.add(F.cf(~F.any, 1n <> rs), F.cf(~F.at0, 1n <> rs)), 1n+f),
  +s1: N.Sch30(Nat.add(cc, sg), a, F.cf(~F.at0, done), 0n, t1, F.P0{}, dl1), +l1: F.Lo(0n, F.P0{}, dl1, lo1), +z1: F.Nz(F.P0{}, n1), +s2: N.Sch30(Nat.add(cc, sg), s, F.cf(~F.at0, done), F.cf(~F.at2, done), t2, b2, dl2), +l2: F.Lo(F.cf(~F.at2, done), b2, dl2, lo2), +z2: F.Nz(b2, n2), +o3: Out3(b3, d3, lo3, cc, F.cf(~F.at0, done), F.cf(~F.at3, done)), +z3: F.Nz(b3, n3), +ck: K.Clk(t, cc, pr), +sr: SR(F.cf(~F.at0, done), dem, sg0, cc0, ta1, ta2, sz0, sold, F.sz(b3), sg, cc, t1, t2), +cn: F.Cn(1n <> rs, done, n1, n2, n3)) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.rest(gone, F.Z{a, s, 0n, pr, tn, F.P0{}, M.one(), F.nap(n1), b2, lo2, n2, b3, lo3, n3, n5, n6}, 1n, done, rs, sold, False{})):
  match gone:
    case True{}:
      %Equal.sym(Nat, F.cf(~F.at1, done), 0n, e1) : M.Both(K.Le(Nat.add(F.cf(~F.any, M.swap(rs)), F.cf(~F.at0, M.swap(rs))), f), JG(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), _, F.cf(~F.at2, done), F.cf(~F.at3, done), a, s, pr, F.P0{}, M.one(), F.nap(n1), b2, lo2, n2, b3, lo3, n3, done, M.swap(rs), sold))
      (mu_gone(rs, f, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{0n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}], [F.cf(~F.any, rs), F.cf(~F.at0, rs), f], (mu, Unit{}), {==})), (cc, (sg, (t1, (t2, (dl1, (dl2, (d3, (s1, (kt9(), (nap_le(n1, z1), (s2, (l2, (z2, (o3, (z3, (ck, (sr, F.cn_swap(rs, done, F.nap(n1), n2, n3, F.cn_gonez1(rs, done, n1, n2, n3, eg, cn))))))))))))))))))))
    case False{}:
      %Equal.sym(Nat, F.cf(~F.at1, done), 0n, e1) : M.Both(K.Le(Nat.add(F.cf(~F.any, rs), F.cf(~F.at0, rs)), f), JG(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), 1n+_, F.cf(~F.at2, done), F.cf(~F.at3, done), a, s, pr, F.P0{}, M.one(), F.nap(n1), b2, lo2, n2, b3, lo3, n3, 1n <> done, rs, sold))
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{0n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}], [F.cf(~F.any, rs), F.cf(~F.at0, rs), f], (mu, Unit{}), {==}), (cc, (sg, (t1, (t2, (dl1, (dl2, (d3, (sch_p0_30(dl1, Nat.add(cc, sg), a, F.cf(~F.at0, done), 0n, 1n, t1, s1), (lof_p0_30(dl1, Nat.add(cc, sg), a, F.cf(~F.at0, done), 0n, t1, M.one(), kt9(), s1), (nap_le(n1, z1), (s2, (l2, (z2, (o3, (z3, (ck, (sr, F.cn_stayz1(rs, done, n1, n2, n3, eg, cn)))))))))))))))))))

def v1_at(b1: F.Pos, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +cc: Nat, +sg: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +e1: {F.cf(~F.at1, done) == 0n : Nat}, +mu: K.Le(Nat.add(F.cf(~F.any, 1n <> rs), F.cf(~F.at0, 1n <> rs)), 1n+f), +jn: JN(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), 0n, F.cf(~F.at2, done), F.cf(~F.at3, done), cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, 1n <> rs, sold)) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.vis1(F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rs, sold, False{})):
  match b1:
    case F.P0{}:
      (+s1, +r0) = jn
      (+l1, +r1) = r0
      (+z1, +r2) = r1
      (+s2, +r3) = r2
      (+l2, +r4) = r3
      (+z2, +r5) = r4
      (+o3, +r6) = r5
      (+z3, +r7) = r6
      (+ck, +r8) = r7
      (+sr, +cn) = r8
      v1_nap(Nat.is_eq(F.nap(n1), 60n), t, dem, sg0, cc0, ta1, ta2, sz0, f, a, s, pr, tn, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, cc, sg, t1, t2, dl1, dl2, d3, e1, {==}, mu, s1, l1, z1, s2, l2, z2, o3, z3, ck, sr, cn)
    case F.P1{+p}:
      (+s1, +r0) = jn
      (+l1, +r1) = r0
      (+z1, +r2) = r1
      (+s2, +r3) = r2
      (+l2, +r4) = r3
      (+z2, +r5) = r4
      (+o3, +r6) = r5
      (+z3, +r7) = r6
      (+ck, +r8) = r7
      (+sr, +cn) = r8
      v1_put(F.moved(a, F.P1{p}), t, dem, sg0, cc0, ta1, ta2, sz0, f, a, s, pr, tn, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, cc, sg, t1, t2, dl1, dl2, d3, e1, N.visit_30(Nat.add(cc, sg), a, F.cf(~F.at0, done), t1, F.P1{p}, dl1, s1), mu, s2, l2, z2, o3, z3, ck, sr, cn)
    case F.P2{+p, +q}:
      (+s1, +r0) = jn
      (+l1, +r1) = r0
      (+z1, +r2) = r1
      (+s2, +r3) = r2
      (+l2, +r4) = r3
      (+z2, +r5) = r4
      (+o3, +r6) = r5
      (+z3, +r7) = r6
      (+ck, +r8) = r7
      (+sr, +cn) = r8
      v1_put(F.moved(a, F.P2{p, q}), t, dem, sg0, cc0, ta1, ta2, sz0, f, a, s, pr, tn, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, cc, sg, t1, t2, dl1, dl2, d3, e1, N.visit_30(Nat.add(cc, sg), a, F.cf(~F.at0, done), t1, F.P2{p, q}, dl1, s1), mu, s2, l2, z2, o3, z3, ck, sr, cn)
    case F.P3{+p, +q, +r}:
      (+s1, +r0) = jn
      (+l1, +r1) = r0
      (+z1, +r2) = r1
      (+s2, +r3) = r2
      (+l2, +r4) = r3
      (+z2, +r5) = r4
      (+o3, +r6) = r5
      (+z3, +r7) = r6
      (+ck, +r8) = r7
      (+sr, +cn) = r8
      v1_put(F.moved(a, F.P3{p, q, r}), t, dem, sg0, cc0, ta1, ta2, sz0, f, a, s, pr, tn, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, cc, sg, t1, t2, dl1, dl2, d3, e1, N.visit_30(Nat.add(cc, sg), a, F.cf(~F.at0, done), t1, F.P3{p, q, r}, dl1, s1), mu, s2, l2, z2, o3, z3, ck, sr, cn)

def v1_keeps(+t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +mu: K.Le(Nat.add(F.cf(~F.any, 1n <> rs), F.cf(~F.at0, 1n <> rs)), 1n+f), +j: JG(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, 1n <> rs, sold)) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.vis1(F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rs, sold, False{})):
  (+cc, +w0) = j
  (+sg, +w1) = w0
  (+t1, +w2) = w1
  (+t2, +w3) = w2
  (+dl1, +w4) = w3
  (+dl2, +w5) = w4
  (+d3, +w6) = w5
  +cn = {jn_cn(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, 1n <> rs, sold, w6) : F.Cn(1n <> rs, done, n1, n2, n3)}
  +e1 = {A.le_zero(F.cf(~F.at1, done), cn_h1(F.cf(~F.at0, rs), F.cf(~F.at1, rs), F.cf(~F.at2, rs), F.cf(~F.at3, rs), F.cf(~F.big, rs), F.cf(~F.any, rs), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1), F.zz(n2), F.zz(n3), cn)) : {F.cf(~F.at1, done) == 0n : Nat}}
  v1_at(b1, t, dem, sg0, cc0, ta1, ta2, sz0, f, a, s, pr, tn, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, cc, sg, t1, t2, dl1, dl2, d3, e1, mu, jn_at_v1(F.cf(~F.at1, done), t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at2, done), F.cf(~F.at3, done), cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, 1n <> rs, sold, e1, w6))

# ---- Belt 2 ----

# The belt moved: its new schedule is the one of the visit lemma.
def v2_put(o: F.Out, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +cc: Nat, +sg: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +e2: {F.cf(~F.at2, done) == 0n : Nat}, +res: N.Res30(Nat.add(cc, sg), F.cf(~F.at0, done), t2, o), +mu: K.Le(Nat.add(F.cf(~F.any, 2n <> rs), F.cf(~F.at0, 2n <> rs)), 1n+f),
  +s1: N.Sch30(Nat.add(cc, sg), a, F.cf(~F.at0, done), F.cf(~F.at1, done), t1, b1, dl1), +l1: F.Lo(F.cf(~F.at1, done), b1, dl1, lo1), +z1: F.Nz(b1, n1), +o3: Out3(b3, d3, lo3, cc, F.cf(~F.at0, done), F.cf(~F.at3, done)), +z3: F.Nz(b3, n3), +ck: K.Clk(t, cc, pr), +sr: SR(F.cf(~F.at0, done), dem, sg0, cc0, ta1, ta2, sz0, sold, F.sz(b3), sg, cc, t1, t2), +cn: F.Cn(2n <> rs, done, n1, n2, n3)) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.put2(o, a, 0n, pr, tn, b1, lo1, n1, b3, lo3, n3, n5, n6, done, rs, sold, False{})):
  match o:
    case F.Out{+x, +b, +lo}:
      (+dl, +w0) = res
      (+sch, +lof) = w0
      %Equal.sym(Nat, F.cf(~F.at2, done), 0n, e2) : M.Both(K.Le(Nat.add(F.cf(~F.any, rs), F.cf(~F.at0, rs)), f), JG(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at1, done), 1n+_, F.cf(~F.at3, done), a, x, pr, b1, lo1, n1, b, lo, 0n, b3, lo3, n3, 2n <> done, rs, sold))
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{0n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}], [F.cf(~F.any, rs), F.cf(~F.at0, rs), f], (mu, Unit{}), {==}), (cc, (sg, (t1, (t2, (dl1, (dl, (d3, (s1, (l1, (z1, (sch, (lof, (F.nz0(b), (o3, (z3, (ck, (sr, F.cn_stay2(F.cf(~F.at0, rs), F.cf(~F.at1, rs), F.cf(~F.at2, rs), F.cf(~F.at3, rs), F.cf(~F.big, rs), F.cf(~F.any, rs), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1), F.zz(n2), F.zz(n3), cn)))))))))))))))))))

# The empty belt naps, and leaves the update list once it has slept 60 ticks.
def v2_nap(gone: Bool, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +cc: Nat, +sg: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +e2: {F.cf(~F.at2, done) == 0n : Nat}, +eg: {Nat.is_eq(F.nap(n2), 60n) == gone : Bool}, +mu: K.Le(Nat.add(F.cf(~F.any, 2n <> rs), F.cf(~F.at0, 2n <> rs)), 1n+f),
  +s1: N.Sch30(Nat.add(cc, sg), a, F.cf(~F.at0, done), F.cf(~F.at1, done), t1, b1, dl1), +l1: F.Lo(F.cf(~F.at1, done), b1, dl1, lo1), +z1: F.Nz(b1, n1), +s2: N.Sch30(Nat.add(cc, sg), s, F.cf(~F.at0, done), 0n, t2, F.P0{}, dl2), +l2: F.Lo(0n, F.P0{}, dl2, lo2), +z2: F.Nz(F.P0{}, n2), +o3: Out3(b3, d3, lo3, cc, F.cf(~F.at0, done), F.cf(~F.at3, done)), +z3: F.Nz(b3, n3), +ck: K.Clk(t, cc, pr), +sr: SR(F.cf(~F.at0, done), dem, sg0, cc0, ta1, ta2, sz0, sold, F.sz(b3), sg, cc, t1, t2), +cn: F.Cn(2n <> rs, done, n1, n2, n3)) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.rest(gone, F.Z{a, s, 0n, pr, tn, b1, lo1, n1, F.P0{}, M.one(), F.nap(n2), b3, lo3, n3, n5, n6}, 2n, done, rs, sold, False{})):
  match gone:
    case True{}:
      %Equal.sym(Nat, F.cf(~F.at2, done), 0n, e2) : M.Both(K.Le(Nat.add(F.cf(~F.any, M.swap(rs)), F.cf(~F.at0, M.swap(rs))), f), JG(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at1, done), _, F.cf(~F.at3, done), a, s, pr, b1, lo1, n1, F.P0{}, M.one(), F.nap(n2), b3, lo3, n3, done, M.swap(rs), sold))
      (mu_gone(rs, f, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{0n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}], [F.cf(~F.any, rs), F.cf(~F.at0, rs), f], (mu, Unit{}), {==})), (cc, (sg, (t1, (t2, (dl1, (dl2, (d3, (s1, (l1, (z1, (s2, (kt9(), (nap_le(n2, z2), (o3, (z3, (ck, (sr, F.cn_swap(rs, done, n1, F.nap(n2), n3, F.cn_gonez2(rs, done, n1, n2, n3, eg, cn))))))))))))))))))))
    case False{}:
      %Equal.sym(Nat, F.cf(~F.at2, done), 0n, e2) : M.Both(K.Le(Nat.add(F.cf(~F.any, rs), F.cf(~F.at0, rs)), f), JG(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at1, done), 1n+_, F.cf(~F.at3, done), a, s, pr, b1, lo1, n1, F.P0{}, M.one(), F.nap(n2), b3, lo3, n3, 2n <> done, rs, sold))
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{0n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}], [F.cf(~F.any, rs), F.cf(~F.at0, rs), f], (mu, Unit{}), {==}), (cc, (sg, (t1, (t2, (dl1, (dl2, (d3, (s1, (l1, (z1, (sch_p0_30(dl2, Nat.add(cc, sg), s, F.cf(~F.at0, done), 0n, 1n, t2, s2), (lof_p0_30(dl2, Nat.add(cc, sg), s, F.cf(~F.at0, done), 0n, t2, M.one(), kt9(), s2), (nap_le(n2, z2), (o3, (z3, (ck, (sr, F.cn_stayz2(rs, done, n1, n2, n3, eg, cn)))))))))))))))))))

def v2_at(b2: F.Pos, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +cc: Nat, +sg: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +e2: {F.cf(~F.at2, done) == 0n : Nat}, +mu: K.Le(Nat.add(F.cf(~F.any, 2n <> rs), F.cf(~F.at0, 2n <> rs)), 1n+f), +jn: JN(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at1, done), 0n, F.cf(~F.at3, done), cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, 2n <> rs, sold)) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.vis2(F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rs, sold, False{})):
  match b2:
    case F.P0{}:
      (+s1, +r0) = jn
      (+l1, +r1) = r0
      (+z1, +r2) = r1
      (+s2, +r3) = r2
      (+l2, +r4) = r3
      (+z2, +r5) = r4
      (+o3, +r6) = r5
      (+z3, +r7) = r6
      (+ck, +r8) = r7
      (+sr, +cn) = r8
      v2_nap(Nat.is_eq(F.nap(n2), 60n), t, dem, sg0, cc0, ta1, ta2, sz0, f, a, s, pr, tn, b1, lo1, n1, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, cc, sg, t1, t2, dl1, dl2, d3, e2, {==}, mu, s1, l1, z1, s2, l2, z2, o3, z3, ck, sr, cn)
    case F.P1{+p}:
      (+s1, +r0) = jn
      (+l1, +r1) = r0
      (+z1, +r2) = r1
      (+s2, +r3) = r2
      (+l2, +r4) = r3
      (+z2, +r5) = r4
      (+o3, +r6) = r5
      (+z3, +r7) = r6
      (+ck, +r8) = r7
      (+sr, +cn) = r8
      v2_put(F.moved(s, F.P1{p}), t, dem, sg0, cc0, ta1, ta2, sz0, f, a, s, pr, tn, b1, lo1, n1, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, cc, sg, t1, t2, dl1, dl2, d3, e2, N.visit_30(Nat.add(cc, sg), s, F.cf(~F.at0, done), t2, F.P1{p}, dl2, s2), mu, s1, l1, z1, o3, z3, ck, sr, cn)
    case F.P2{+p, +q}:
      (+s1, +r0) = jn
      (+l1, +r1) = r0
      (+z1, +r2) = r1
      (+s2, +r3) = r2
      (+l2, +r4) = r3
      (+z2, +r5) = r4
      (+o3, +r6) = r5
      (+z3, +r7) = r6
      (+ck, +r8) = r7
      (+sr, +cn) = r8
      v2_put(F.moved(s, F.P2{p, q}), t, dem, sg0, cc0, ta1, ta2, sz0, f, a, s, pr, tn, b1, lo1, n1, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, cc, sg, t1, t2, dl1, dl2, d3, e2, N.visit_30(Nat.add(cc, sg), s, F.cf(~F.at0, done), t2, F.P2{p, q}, dl2, s2), mu, s1, l1, z1, o3, z3, ck, sr, cn)
    case F.P3{+p, +q, +r}:
      (+s1, +r0) = jn
      (+l1, +r1) = r0
      (+z1, +r2) = r1
      (+s2, +r3) = r2
      (+l2, +r4) = r3
      (+z2, +r5) = r4
      (+o3, +r6) = r5
      (+z3, +r7) = r6
      (+ck, +r8) = r7
      (+sr, +cn) = r8
      v2_put(F.moved(s, F.P3{p, q, r}), t, dem, sg0, cc0, ta1, ta2, sz0, f, a, s, pr, tn, b1, lo1, n1, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, cc, sg, t1, t2, dl1, dl2, d3, e2, N.visit_30(Nat.add(cc, sg), s, F.cf(~F.at0, done), t2, F.P3{p, q, r}, dl2, s2), mu, s1, l1, z1, o3, z3, ck, sr, cn)

def v2_keeps(+t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +mu: K.Le(Nat.add(F.cf(~F.any, 2n <> rs), F.cf(~F.at0, 2n <> rs)), 1n+f), +j: JG(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, 2n <> rs, sold)) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.vis2(F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rs, sold, False{})):
  (+cc, +w0) = j
  (+sg, +w1) = w0
  (+t1, +w2) = w1
  (+t2, +w3) = w2
  (+dl1, +w4) = w3
  (+dl2, +w5) = w4
  (+d3, +w6) = w5
  +cn = {jn_cn(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, 2n <> rs, sold, w6) : F.Cn(2n <> rs, done, n1, n2, n3)}
  +e2 = {A.le_zero(F.cf(~F.at2, done), cn_h2(F.cf(~F.at0, rs), F.cf(~F.at1, rs), F.cf(~F.at2, rs), F.cf(~F.at3, rs), F.cf(~F.big, rs), F.cf(~F.any, rs), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1), F.zz(n2), F.zz(n3), cn)) : {F.cf(~F.at2, done) == 0n : Nat}}
  v2_at(b2, t, dem, sg0, cc0, ta1, ta2, sz0, f, a, s, pr, tn, b1, lo1, n1, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, cc, sg, t1, t2, dl1, dl2, d3, e2, mu, jn_at_v2(F.cf(~F.at2, done), t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at3, done), cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, 2n <> rs, sold, e2, w6))

# ---- The outlet belt ----

# A metaglass that leaves the belt is one more sold.
def sr_sell(vs: Nat, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +sold: Nat, +n: Nat, +sg: Nat, +cc: Nat, +t1: Nat, +t2: Nat,
  +sr: SR(vs, dem, sg0, cc0, ta1, ta2, sz0, sold, 1n+n, sg, cc, t1, t2)) -> SR(vs, dem, sg0, cc0, ta1, ta2, sz0, 1n+sold, n, sg, cc, t1, t2):
  match vs:
    case 0n:
      (+a1, +r0) = sr
      (+a2, +r1) = r0
      (+a3, +r2) = r1
      (+a4, +r3) = r2
      (+a5, +ac) = r3
      (a1, (a2, (a3, (a4, (a5, T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Times{30n, T.Plus{T.K{1n}, T.V{1n}}}, T.Times{30n, T.V{2n}}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Times{30n, T.V{1n}}, T.Times{30n, T.Plus{T.K{1n}, T.V{2n}}}}}], [sz0, sold, n], (ac, Unit{}), {==}))))))
    case 1n+k:
      (+ac, +r0) = sr
      (+a4, +a5) = r0
      (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{30n, T.V{2n}}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.Times{30n, T.Plus{T.K{1n}, T.V{4n}}}, T.Times{30n, T.V{5n}}}, T.V{6n}}, T.V{7n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{30n, T.V{2n}}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.Times{30n, T.V{4n}}, T.Times{30n, T.Plus{T.K{1n}, T.V{5n}}}}, T.V{6n}}, T.V{7n}}}], [M.ones(dem), sg, sz0, cc, sold, n, sg0, cc0], (ac, Unit{}), {==}), (a4, a5))

# An item that isn't at the end has a visit to go.
def far_one(d: Nat, +p: U32, +ip: T.Below(p, M.one()), +e: M.No(U32.is_le(M.one(), p)), +h: F.pos(d, p)) -> K.Le(1n, d):
  match d:
    case 0n:
      Empty.absurd(K.Le(1n, 0n), F.yes_no(U32.is_le(M.one(), p), F.pos_end(p, ip, h), e))
    case 1n+k:
      A.zero_le(k)

# The lead item is due and leaves, and the one behind it moves on.
def two_go(+p1: U32, +q: U32, +x: Nat, +i1: T.Below(p1, M.one()), +h: F.pos(0n, p1)) -> {F.ev2(x, p1, q) == F.ev1(1n+x, M.lead(q, F.speed(), M.one())) : F.Out}:
  %Equal.sym(Bool, U32.is_le(M.one(), p1), True{}, F.pos_end(p1, i1, h)) : {F.e2(_, x, p1, q) == F.ev1(1n+x, M.lead(q, F.speed(), M.one())) : F.Out}
  {==}

def v3_end(end: Bool, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +q: U32, +cc: Nat, +sg: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +e3: {F.cf(~F.at3, done) == 0n : Nat}, +ee: {U32.is_le(M.one(), q) == end : Bool}, +iq: T.Below(q, M.one()), +pq: F.pos(A.pred(d3), q),
  +d1: K.Le(1n, d3), +dd: K.Le(Nat.add(d3, 0n), Nat.add(cc, F.cf(~F.at0, done))), +mu: K.Le(Nat.add(F.cf(~F.any, 3n <> rs), F.cf(~F.at0, 3n <> rs)), 1n+f), +s1: N.Sch30(Nat.add(cc, sg), a, F.cf(~F.at0, done), F.cf(~F.at1, done), t1, b1, dl1), +l1: F.Lo(F.cf(~F.at1, done), b1, dl1, lo1), +z1: F.Nz(b1, n1), +s2: N.Sch30(Nat.add(cc, sg), s, F.cf(~F.at0, done), F.cf(~F.at2, done), t2, b2, dl2), +l2: F.Lo(F.cf(~F.at2, done), b2, dl2, lo2), +z2: F.Nz(b2, n2), +ck: K.Clk(t, cc, pr), +sr: SR(F.cf(~F.at0, done), dem, sg0, cc0, ta1, ta2, sz0, sold, 1n, sg, cc, t1, t2), +cn: F.Cn(3n <> rs, done, n1, n2, n3)) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.put3(F.e1(end, sold, q), a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, n5, n6, done, rs, False{})):
  match end:
    case False{}:
      %Equal.sym(Nat, F.cf(~F.at3, done), 0n, e3) : M.Both(K.Le(Nat.add(F.cf(~F.any, rs), F.cf(~F.at0, rs)), f), JG(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), 1n+_, a, s, pr, b1, lo1, n1, b2, lo2, n2, F.P1{q}, q, 0n, 3n <> done, rs, sold))
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{0n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}], [F.cf(~F.any, rs), F.cf(~F.at0, rs), f], (mu, Unit{}), {==}), (cc, (sg, (t1, (t2, (dl1, (dl2, (A.pred(d3), (s1, (l1, (z1, (s2, (l2, (z2, ((iq, (pq, (far_one(A.pred(d3), q, iq, ee, pq), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{3n}, T.K{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{3n}}], [A.pred(d3), cc, F.cf(~F.at0, done), d3], (dd, (F.pred_step(d3, d1), Unit{})), {==}), (iq, pq))))), ({==}, (ck, (sr, F.cn_stay3(F.cf(~F.at0, rs), F.cf(~F.at1, rs), F.cf(~F.at2, rs), F.cf(~F.at3, rs), F.cf(~F.big, rs), F.cf(~F.any, rs), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1), F.zz(n2), F.zz(n3), cn)))))))))))))))))))
    case True{}:
      %Equal.sym(Nat, F.cf(~F.at3, done), 0n, e3) : M.Both(K.Le(Nat.add(F.cf(~F.any, rs), F.cf(~F.at0, rs)), f), JG(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), 1n+_, a, s, pr, b1, lo1, n1, b2, lo2, n2, F.P0{}, M.one(), 0n, 3n <> done, rs, 1n+sold))
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{0n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}], [F.cf(~F.any, rs), F.cf(~F.at0, rs), f], (mu, Unit{}), {==}), (cc, (sg, (t1, (t2, (dl1, (dl2, (d3, (s1, (l1, (z1, (s2, (l2, (z2, ((kt9(), kt10()), ({==}, (ck, (sr_sell(F.cf(~F.at0, done), dem, sg0, cc0, ta1, ta2, sz0, sold, 0n, sg, cc, t1, t2, sr), F.cn_stay3(F.cf(~F.at0, rs), F.cf(~F.at1, rs), F.cf(~F.at2, rs), F.cf(~F.at3, rs), F.cf(~F.big, rs), F.cf(~F.any, rs), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1), F.zz(n2), F.zz(n3), cn)))))))))))))))))))

def v3_nap(gone: Bool, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +cc: Nat, +sg: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +e3: {F.cf(~F.at3, done) == 0n : Nat}, +eg: {Nat.is_eq(F.nap(n3), 60n) == gone : Bool}, +mu: K.Le(Nat.add(F.cf(~F.any, 3n <> rs), F.cf(~F.at0, 3n <> rs)), 1n+f),
  +s1: N.Sch30(Nat.add(cc, sg), a, F.cf(~F.at0, done), F.cf(~F.at1, done), t1, b1, dl1), +l1: F.Lo(F.cf(~F.at1, done), b1, dl1, lo1), +z1: F.Nz(b1, n1), +s2: N.Sch30(Nat.add(cc, sg), s, F.cf(~F.at0, done), F.cf(~F.at2, done), t2, b2, dl2), +l2: F.Lo(F.cf(~F.at2, done), b2, dl2, lo2), +z2: F.Nz(b2, n2), +o3: Out3(F.P0{}, d3, lo3, cc, F.cf(~F.at0, done), 0n), +z3: F.Nz(F.P0{}, n3), +ck: K.Clk(t, cc, pr), +sr: SR(F.cf(~F.at0, done), dem, sg0, cc0, ta1, ta2, sz0, sold, F.sz(F.P0{}), sg, cc, t1, t2), +cn: F.Cn(3n <> rs, done, n1, n2, n3)) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.rest(gone, F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P0{}, M.one(), F.nap(n3), n5, n6}, 3n, done, rs, sold, False{})):
  match gone:
    case True{}:
      %Equal.sym(Nat, F.cf(~F.at3, done), 0n, e3) : M.Both(K.Le(Nat.add(F.cf(~F.any, M.swap(rs)), F.cf(~F.at0, M.swap(rs))), f), JG(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), _, a, s, pr, b1, lo1, n1, b2, lo2, n2, F.P0{}, M.one(), F.nap(n3), done, M.swap(rs), sold))
      (mu_gone(rs, f, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{0n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}], [F.cf(~F.any, rs), F.cf(~F.at0, rs), f], (mu, Unit{}), {==})), (cc, (sg, (t1, (t2, (dl1, (dl2, (d3, (s1, (l1, (z1, (s2, (l2, (z2, ((kt9(), kt10()), (nap_le(n3, z3), (ck, (sr, F.cn_swap(rs, done, n1, n2, F.nap(n3), F.cn_gonez3(rs, done, n1, n2, n3, eg, cn))))))))))))))))))))
    case False{}:
      %Equal.sym(Nat, F.cf(~F.at3, done), 0n, e3) : M.Both(K.Le(Nat.add(F.cf(~F.any, rs), F.cf(~F.at0, rs)), f), JG(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), 1n+_, a, s, pr, b1, lo1, n1, b2, lo2, n2, F.P0{}, M.one(), F.nap(n3), 3n <> done, rs, sold))
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{0n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}], [F.cf(~F.any, rs), F.cf(~F.at0, rs), f], (mu, Unit{}), {==}), (cc, (sg, (t1, (t2, (dl1, (dl2, (d3, (s1, (l1, (z1, (s2, (l2, (z2, ((kt9(), kt10()), (nap_le(n3, z3), (ck, (sr, F.cn_stayz3(rs, done, n1, n2, n3, eg, cn)))))))))))))))))))

def v3_at(b3: F.Pos, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +cc: Nat, +sg: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +e3: {F.cf(~F.at3, done) == 0n : Nat}, +mu: K.Le(Nat.add(F.cf(~F.any, 3n <> rs), F.cf(~F.at0, 3n <> rs)), 1n+f), +jn: JN(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), 0n, cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, 3n <> rs, sold)) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.vis3(F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rs, sold, False{})):
  match b3:
    case F.P0{}:
      (+s1, +r0) = jn
      (+l1, +r1) = r0
      (+z1, +r2) = r1
      (+s2, +r3) = r2
      (+l2, +r4) = r3
      (+z2, +r5) = r4
      (+o3, +r6) = r5
      (+z3, +r7) = r6
      (+ck, +r8) = r7
      (+sr, +cn) = r8
      v3_nap(Nat.is_eq(F.nap(n3), 60n), t, dem, sg0, cc0, ta1, ta2, sz0, f, a, s, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n3, n5, n6, done, rs, sold, cc, sg, t1, t2, dl1, dl2, d3, e3, {==}, mu, s1, l1, z1, s2, l2, z2, o3, z3, ck, sr, cn)
    case F.P1{+p}:
      (+s1, +r0) = jn
      (+l1, +r1) = r0
      (+z1, +r2) = r1
      (+s2, +r3) = r2
      (+l2, +r4) = r3
      (+z2, +r5) = r4
      (+o3, +r6) = r5
      (+ip, +r0) = o3
      (+pp, +r1) = r0
      (+d1, +r2) = r1
      (+dd, +r3) = r2
      (+ol, +pl) = r3
      (+z3, +r7) = r6
      (+ck, +r8) = r7
      (+sr, +cn) = r8
      v3_end(U32.is_le(M.one(), M.lead(p, F.speed(), M.one())), t, dem, sg0, cc0, ta1, ta2, sz0, f, a, s, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n3, n5, n6, done, rs, sold, M.lead(p, F.speed(), M.one()), cc, sg, t1, t2, dl1, dl2, d3, e3, {==}, F.in_belt(M.lead(p, F.speed(), M.one()), M.lead_ok(p, F.speed(), M.one())),
        F.lead_far(p, A.pred(d3), ip, F.pos_mono(d3, 1n+A.pred(d3), p, ip, F.le_succ_pred(d3), pp)), d1, dd, mu, s1, l1, z1, s2, l2, z2, ck, sr, cn)
    case F.P2{+p, +q}:
      (+s1, +r0) = jn
      (+l1, +r1) = r0
      (+z1, +r2) = r1
      (+s2, +r3) = r2
      (+l2, +r4) = r3
      (+z2, +r5) = r4
      (+o3, +r6) = r5
      (+ip, +r0) = o3
      (+pp, +r1) = r0
      (+q0, +r2) = r1
      (+v1, +r3) = r2
      (+v0, +cl) = r3
      (+z3, +r7) = r6
      (+ck, +r8) = r7
      (+sr, +cn) = r8
      %Equal.sym(F.Out, F.ev2(sold, M.lead(p, F.speed(), M.one()), q), F.ev1(1n+sold, M.lead(q, F.speed(), M.one())), two_go(M.lead(p, F.speed(), M.one()), q, sold, F.in_belt(M.lead(p, F.speed(), M.one()), M.lead_ok(p, F.speed(), M.one())), F.lead_far(p, 0n, ip, pp))) :
        JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.put3(_, a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, n5, n6, done, rs, False{}))
      +iq = {(%Equal.sym(U32, q, 0, q0) : T.Below(_, M.one()); kt1()) : T.Below(q, M.one())}
      +pq = {(%Equal.sym(U32, q, 0, q0) : F.pos(29n, _); F.pos_new()) : F.pos(29n, q)}
      v3_end(U32.is_le(M.one(), M.lead(q, F.speed(), M.one())), t, dem, sg0, cc0, ta1, ta2, sz0, f, a, s, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n3, n5, n6, done, rs, 1n+sold, M.lead(q, F.speed(), M.one()), cc, sg, t1, t2, dl1, dl2, 29n, e3, {==}, F.in_belt(M.lead(q, F.speed(), M.one()), M.lead_ok(q, F.speed(), M.one())),
        F.lead_far(q, 28n, iq, pq), kt2(), T.lin(T.Claim{T.Plus{T.K{29n}, T.K{0n}}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.K{29n}, T.V{0n}}], [cc, F.cf(~F.at0, done)], (cl, Unit{}), {==}), mu, s1, l1, z1, s2, l2, z2, ck, sr_sell(F.cf(~F.at0, done), dem, sg0, cc0, ta1, ta2, sz0, sold, 1n, sg, cc, t1, t2, sr), cn)
    case F.P3{+p, +q, +r}:
      (+s1, +r0) = jn
      (+l1, +r1) = r0
      (+z1, +r2) = r1
      (+s2, +r3) = r2
      (+l2, +r4) = r3
      (+z2, +r5) = r4
      (+o3, +r6) = r5
      (+z3, +r7) = r6
      (+ck, +r8) = r7
      (+sr, +cn) = r8
      Empty.absurd(JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.vis3(F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, F.P3{p, q, r}, lo3, n3, n5, n6}, done, rs, sold, False{})), o3)

def v3_keeps(+t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +mu: K.Le(Nat.add(F.cf(~F.any, 3n <> rs), F.cf(~F.at0, 3n <> rs)), 1n+f), +j: JG(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, 3n <> rs, sold)) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.vis3(F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, done, rs, sold, False{})):
  (+cc, +w0) = j
  (+sg, +w1) = w0
  (+t1, +w2) = w1
  (+t2, +w3) = w2
  (+dl1, +w4) = w3
  (+dl2, +w5) = w4
  (+d3, +w6) = w5
  +cn = {jn_cn(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, 3n <> rs, sold, w6) : F.Cn(3n <> rs, done, n1, n2, n3)}
  +e3 = {A.le_zero(F.cf(~F.at3, done), cn_h3(F.cf(~F.at0, rs), F.cf(~F.at1, rs), F.cf(~F.at2, rs), F.cf(~F.at3, rs), F.cf(~F.big, rs), F.cf(~F.any, rs), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1), F.zz(n2), F.zz(n3), cn)) : {F.cf(~F.at3, done) == 0n : Nat}}
  v3_at(b3, t, dem, sg0, cc0, ta1, ta2, sz0, f, a, s, pr, tn, b1, lo1, n1, b2, lo2, n2, lo3, n3, n5, n6, done, rs, sold, cc, sg, t1, t2, dl1, dl2, d3, e3, mu, jn_at_v3(F.cf(~F.at3, done), t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, 3n <> rs, sold, e3, w6))

# ---- The other blocks, and the smelter with the record opened ----

def v4_keeps(+t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +mu: K.Le(Nat.add(F.cf(~F.any, 4n <> rs), F.cf(~F.at0, 4n <> rs)), 1n+f), +j: JG(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, 4n <> rs, sold)) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.St{F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, 4n <> done, rs, sold, False{}}):
  (+cc, +w0) = j
  (+sg, +w1) = w0
  (+t1, +w2) = w1
  (+t2, +w3) = w2
  (+dl1, +w4) = w3
  (+dl2, +w5) = w4
  (+d3, +w6) = w5
  (+s1, +r0) = w6
  (+l1, +r1) = r0
  (+z1, +r2) = r1
  (+s2, +r3) = r2
  (+l2, +r4) = r3
  (+z2, +r5) = r4
  (+o3, +r6) = r5
  (+z3, +r7) = r6
  (+ck, +r8) = r7
  (+sr, +cn) = r8
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{0n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}], [F.cf(~F.any, rs), F.cf(~F.at0, rs), f], (mu, Unit{}), {==}), (cc, (sg, (t1, (t2, (dl1, (dl2, (d3, (s1, (l1, (z1, (s2, (l2, (z2, (o3, (z3, (ck, (sr, F.cn_move(F.cf(~F.at0, rs), F.cf(~F.at1, rs), F.cf(~F.at2, rs), F.cf(~F.at3, rs), F.cf(~F.big, rs), F.cf(~F.any, rs), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1), F.zz(n2), F.zz(n3), cn)))))))))))))))))))

def v7_keeps(+t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +mu: K.Le(Nat.add(F.cf(~F.any, 7n <> rs), F.cf(~F.at0, 7n <> rs)), 1n+f), +j: JG(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, 7n <> rs, sold)) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.St{F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, 7n <> done, rs, sold, False{}}):
  (+cc, +w0) = j
  (+sg, +w1) = w0
  (+t1, +w2) = w1
  (+t2, +w3) = w2
  (+dl1, +w4) = w3
  (+dl2, +w5) = w4
  (+d3, +w6) = w5
  (+s1, +r0) = w6
  (+l1, +r1) = r0
  (+z1, +r2) = r1
  (+s2, +r3) = r2
  (+l2, +r4) = r3
  (+z2, +r5) = r4
  (+o3, +r6) = r5
  (+z3, +r7) = r6
  (+ck, +r8) = r7
  (+sr, +cn) = r8
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{0n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}], [F.cf(~F.any, rs), F.cf(~F.at0, rs), f], (mu, Unit{}), {==}), (cc, (sg, (t1, (t2, (dl1, (dl2, (d3, (s1, (l1, (z1, (s2, (l2, (z2, (o3, (z3, (ck, (sr, F.cn_move(F.cf(~F.at0, rs), F.cf(~F.at1, rs), F.cf(~F.at2, rs), F.cf(~F.at3, rs), F.cf(~F.big, rs), F.cf(~F.any, rs), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1), F.zz(n2), F.zz(n3), cn)))))))))))))))))))

def v5_nap(gone: Bool, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +mu: K.Le(Nat.add(F.cf(~F.any, 5n <> rs), F.cf(~F.at0, 5n <> rs)), 1n+f), +j: JG(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, 5n <> rs, sold)) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.rest(gone, F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, F.nap(n5), n6}, 5n, done, rs, sold, False{})):
  match gone:
    case True{}:
      (+cc, +w0) = j
      (+sg, +w1) = w0
      (+t1, +w2) = w1
      (+t2, +w3) = w2
      (+dl1, +w4) = w3
      (+dl2, +w5) = w4
      (+d3, +w6) = w5
      (+s1, +r0) = w6
      (+l1, +r1) = r0
      (+z1, +r2) = r1
      (+s2, +r3) = r2
      (+l2, +r4) = r3
      (+z2, +r5) = r4
      (+o3, +r6) = r5
      (+z3, +r7) = r6
      (+ck, +r8) = r7
      (+sr, +cn) = r8
      (mu_gone(rs, f, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{0n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}], [F.cf(~F.any, rs), F.cf(~F.at0, rs), f], (mu, Unit{}), {==})), (cc, (sg, (t1, (t2, (dl1, (dl2, (d3, (s1, (l1, (z1, (s2, (l2, (z2, (o3, (z3, (ck, (sr, F.cn_swap(rs, done, n1, n2, n3, F.cn_drop(F.cf(~F.at0, rs), F.cf(~F.at1, rs), F.cf(~F.at2, rs), F.cf(~F.at3, rs), F.cf(~F.big, rs), F.cf(~F.any, rs), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1), F.zz(n2), F.zz(n3), cn))))))))))))))))))))
    case False{}:
      (+cc, +w0) = j
      (+sg, +w1) = w0
      (+t1, +w2) = w1
      (+t2, +w3) = w2
      (+dl1, +w4) = w3
      (+dl2, +w5) = w4
      (+d3, +w6) = w5
      (+s1, +r0) = w6
      (+l1, +r1) = r0
      (+z1, +r2) = r1
      (+s2, +r3) = r2
      (+l2, +r4) = r3
      (+z2, +r5) = r4
      (+o3, +r6) = r5
      (+z3, +r7) = r6
      (+ck, +r8) = r7
      (+sr, +cn) = r8
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{0n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}], [F.cf(~F.any, rs), F.cf(~F.at0, rs), f], (mu, Unit{}), {==}), (cc, (sg, (t1, (t2, (dl1, (dl2, (d3, (s1, (l1, (z1, (s2, (l2, (z2, (o3, (z3, (ck, (sr, F.cn_move(F.cf(~F.at0, rs), F.cf(~F.at1, rs), F.cf(~F.at2, rs), F.cf(~F.at3, rs), F.cf(~F.big, rs), F.cf(~F.any, rs), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1), F.zz(n2), F.zz(n3), cn)))))))))))))))))))

def v6_nap(gone: Bool, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +mu: K.Le(Nat.add(F.cf(~F.any, 6n <> rs), F.cf(~F.at0, 6n <> rs)), 1n+f), +j: JG(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, 6n <> rs, sold)) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, F.rest(gone, F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, F.nap(n6)}, 6n, done, rs, sold, False{})):
  match gone:
    case True{}:
      (+cc, +w0) = j
      (+sg, +w1) = w0
      (+t1, +w2) = w1
      (+t2, +w3) = w2
      (+dl1, +w4) = w3
      (+dl2, +w5) = w4
      (+d3, +w6) = w5
      (+s1, +r0) = w6
      (+l1, +r1) = r0
      (+z1, +r2) = r1
      (+s2, +r3) = r2
      (+l2, +r4) = r3
      (+z2, +r5) = r4
      (+o3, +r6) = r5
      (+z3, +r7) = r6
      (+ck, +r8) = r7
      (+sr, +cn) = r8
      (mu_gone(rs, f, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{0n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}], [F.cf(~F.any, rs), F.cf(~F.at0, rs), f], (mu, Unit{}), {==})), (cc, (sg, (t1, (t2, (dl1, (dl2, (d3, (s1, (l1, (z1, (s2, (l2, (z2, (o3, (z3, (ck, (sr, F.cn_swap(rs, done, n1, n2, n3, F.cn_drop(F.cf(~F.at0, rs), F.cf(~F.at1, rs), F.cf(~F.at2, rs), F.cf(~F.at3, rs), F.cf(~F.big, rs), F.cf(~F.any, rs), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1), F.zz(n2), F.zz(n3), cn))))))))))))))))))))
    case False{}:
      (+cc, +w0) = j
      (+sg, +w1) = w0
      (+t1, +w2) = w1
      (+t2, +w3) = w2
      (+dl1, +w4) = w3
      (+dl2, +w5) = w4
      (+d3, +w6) = w5
      (+s1, +r0) = w6
      (+l1, +r1) = r0
      (+z1, +r2) = r1
      (+s2, +r3) = r2
      (+l2, +r4) = r3
      (+z2, +r5) = r4
      (+o3, +r6) = r5
      (+z3, +r7) = r6
      (+ck, +r8) = r7
      (+sr, +cn) = r8
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{0n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}], [F.cf(~F.any, rs), F.cf(~F.at0, rs), f], (mu, Unit{}), {==}), (cc, (sg, (t1, (t2, (dl1, (dl2, (d3, (s1, (l1, (z1, (s2, (l2, (z2, (o3, (z3, (ck, (sr, F.cn_move(F.cf(~F.at0, rs), F.cf(~F.at1, rs), F.cf(~F.at2, rs), F.cf(~F.at3, rs), F.cf(~F.big, rs), F.cf(~F.any, rs), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1), F.zz(n2), F.zz(n3), cn)))))))))))))))))))

def v0_at(+t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +cc: Nat, +sg: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +ks: +List<F.Which>, +tk: B.Tick, +h3: M.Yes(F.has3(ks)), +cold: Cold(F.ready(tk, 0n), sg0), +q1: K.Le(1n, ta1), +q2: K.Le(1n, ta2),
  +e0: {F.cf(~F.at0, done) == 0n : Nat}, +mu: K.Le(Nat.add(F.cf(~F.any, 0n <> rs), F.cf(~F.at0, 0n <> rs)), 1n+f), +jn: JN(t, dem, sg0, cc0, ta1, ta2, sz0, 0n, F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, 0n <> rs, sold)) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.vis0(F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, False{})):
  (+s1, +r0) = jn
  (+l1, +r1) = r0
  (+z1, +r2) = r1
  (+s2, +r3) = r2
  (+l2, +r4) = r3
  (+z2, +r5) = r4
  (+o3, +r6) = r5
  (+z3, +r7) = r6
  (+ck, +r8) = r7
  (+sr, +cn) = r8
  (+sga, +x1) = sr
  (+sgb, +x2) = x1
  (+ccl, +x3) = x2
  (+t1l, +x4) = x3
  (+t2l, +ac) = x4
  sm_core(F.ready(tk, 0n), a, s, t, dem, sg0, cc0, ta1, ta2, sz0, f, ks, U32.is_le(M.gap(), lo3), B.fire_of(tk), tn, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, cc, sg, t1, t2, dl1, dl2, d3, e0, {==}, sga, sgb, ccl, t1l, t2l, ac,
    A.le_trans(1n, ta1, t1, q1, t1l), A.le_trans(1n, ta2, t2, q2, t2l), s1, l1, z1, s2, l2, z2, o3, z3, ck, cn, mu, h3, cold_up(F.ready(tk, 0n), sg0, sg, sgb, cold))

def v0_keeps(+t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +ks: +List<F.Which>, +tk: B.Tick, +h3: M.Yes(F.has3(ks)), +cold: Cold(F.ready(tk, 0n), sg0), +q1: K.Le(1n, ta1), +q2: K.Le(1n, ta2), +mu: K.Le(Nat.add(F.cf(~F.any, 0n <> rs), F.cf(~F.at0, 0n <> rs)), 1n+f), +j: JG(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, 0n <> rs, sold)) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.vis0(F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, False{})):
  (+cc, +w0) = j
  (+sg, +w1) = w0
  (+t1, +w2) = w1
  (+t2, +w3) = w2
  (+dl1, +w4) = w3
  (+dl2, +w5) = w4
  (+d3, +w6) = w5
  +cn = {jn_cn(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, 0n <> rs, sold, w6) : F.Cn(0n <> rs, done, n1, n2, n3)}
  +e0 = {A.le_zero(F.cf(~F.at0, done), cn_h0(F.cf(~F.at0, rs), F.cf(~F.at1, rs), F.cf(~F.at2, rs), F.cf(~F.at3, rs), F.cf(~F.big, rs), F.cf(~F.any, rs), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1), F.zz(n2), F.zz(n3), cn)) : {F.cf(~F.at0, done) == 0n : Nat}}
  v0_at(t, dem, sg0, cc0, ta1, ta2, sz0, f, a, s, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, cc, sg, t1, t2, dl1, dl2, d3, ks, tk, h3, cold, q1, q2, e0, mu, jn_at_vs(F.cf(~F.at0, done), t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, 0n <> rs, sold, e0, w6))

def v8_keeps(+j8: Nat, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +j: JG(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, (8n+j8) <> rs, sold)) -> Empty:
  (+cc, +w0) = j
  (+sg, +w1) = w0
  (+t1, +w2) = w1
  (+t2, +w3) = w2
  (+dl1, +w4) = w3
  (+dl2, +w5) = w4
  (+d3, +w6) = w5
  no_big(j8, rs, done, n1, n2, n3, jn_cn(t, dem, sg0, cc0, ta1, ta2, sz0, F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, (8n+j8) <> rs, sold, w6))

# ---- The update loop ----

def vis_any0(lost: Bool, z: F.Z, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +ks: +List<F.Which>, +tk: B.Tick, +h3: M.Yes(F.has3(ks)), +cold: Cold(F.ready(tk, 0n), sg0), +q1: K.Le(1n, ta1), +q2: K.Le(1n, ta2),
  +j: JS(t, dem, sg0, cc0, ta1, ta2, sz0, 1n+f, F.St{z, done, 0n <> rs, sold, lost})) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis(0n, z, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, lost)):
  match lost:
    case True{}:
      (+mu, +jz) = j
      Empty.absurd(JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis(0n, z, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, True{})), jz)
    case False{}:
      match z:
        case F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          match m:
            case 0n:
              (+mu, +jz) = j
              v0_keeps(t, dem, sg0, cc0, ta1, ta2, sz0, f, a, s, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, ks, tk, h3, cold, q1, q2, mu, jz)
            case 1n+(+mm):
              (+mu, +jz) = j
              Empty.absurd(JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis(0n, F.Z{a, s, 1n+mm, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, False{})), jz)

def vis_any1(lost: Bool, z: F.Z, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +ks: +List<F.Which>, +tk: B.Tick, +h3: M.Yes(F.has3(ks)), +cold: Cold(F.ready(tk, 0n), sg0), +q1: K.Le(1n, ta1), +q2: K.Le(1n, ta2),
  +j: JS(t, dem, sg0, cc0, ta1, ta2, sz0, 1n+f, F.St{z, done, 1n <> rs, sold, lost})) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis(1n, z, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, lost)):
  match lost:
    case True{}:
      (+mu, +jz) = j
      Empty.absurd(JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis(1n, z, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, True{})), jz)
    case False{}:
      match z:
        case F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          match m:
            case 0n:
              (+mu, +jz) = j
              v1_keeps(t, dem, sg0, cc0, ta1, ta2, sz0, f, a, s, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, mu, jz)
            case 1n+(+mm):
              (+mu, +jz) = j
              Empty.absurd(JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis(1n, F.Z{a, s, 1n+mm, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, False{})), jz)

def vis_any2(lost: Bool, z: F.Z, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +ks: +List<F.Which>, +tk: B.Tick, +h3: M.Yes(F.has3(ks)), +cold: Cold(F.ready(tk, 0n), sg0), +q1: K.Le(1n, ta1), +q2: K.Le(1n, ta2),
  +j: JS(t, dem, sg0, cc0, ta1, ta2, sz0, 1n+f, F.St{z, done, 2n <> rs, sold, lost})) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis(2n, z, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, lost)):
  match lost:
    case True{}:
      (+mu, +jz) = j
      Empty.absurd(JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis(2n, z, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, True{})), jz)
    case False{}:
      match z:
        case F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          match m:
            case 0n:
              (+mu, +jz) = j
              v2_keeps(t, dem, sg0, cc0, ta1, ta2, sz0, f, a, s, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, mu, jz)
            case 1n+(+mm):
              (+mu, +jz) = j
              Empty.absurd(JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis(2n, F.Z{a, s, 1n+mm, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, False{})), jz)

def vis_any3(lost: Bool, z: F.Z, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +ks: +List<F.Which>, +tk: B.Tick, +h3: M.Yes(F.has3(ks)), +cold: Cold(F.ready(tk, 0n), sg0), +q1: K.Le(1n, ta1), +q2: K.Le(1n, ta2),
  +j: JS(t, dem, sg0, cc0, ta1, ta2, sz0, 1n+f, F.St{z, done, 3n <> rs, sold, lost})) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis(3n, z, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, lost)):
  match lost:
    case True{}:
      (+mu, +jz) = j
      Empty.absurd(JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis(3n, z, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, True{})), jz)
    case False{}:
      match z:
        case F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          match m:
            case 0n:
              (+mu, +jz) = j
              v3_keeps(t, dem, sg0, cc0, ta1, ta2, sz0, f, a, s, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, mu, jz)
            case 1n+(+mm):
              (+mu, +jz) = j
              Empty.absurd(JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis(3n, F.Z{a, s, 1n+mm, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, False{})), jz)

def vis_any4(lost: Bool, z: F.Z, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +ks: +List<F.Which>, +tk: B.Tick, +h3: M.Yes(F.has3(ks)), +cold: Cold(F.ready(tk, 0n), sg0), +q1: K.Le(1n, ta1), +q2: K.Le(1n, ta2),
  +j: JS(t, dem, sg0, cc0, ta1, ta2, sz0, 1n+f, F.St{z, done, 4n <> rs, sold, lost})) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis(4n, z, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, lost)):
  match lost:
    case True{}:
      (+mu, +jz) = j
      Empty.absurd(JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis(4n, z, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, True{})), jz)
    case False{}:
      match z:
        case F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          match m:
            case 0n:
              (+mu, +jz) = j
              v4_keeps(t, dem, sg0, cc0, ta1, ta2, sz0, f, a, s, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, mu, jz)
            case 1n+(+mm):
              (+mu, +jz) = j
              Empty.absurd(JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis(4n, F.Z{a, s, 1n+mm, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, False{})), jz)

def vis_any7(lost: Bool, z: F.Z, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +ks: +List<F.Which>, +tk: B.Tick, +h3: M.Yes(F.has3(ks)), +cold: Cold(F.ready(tk, 0n), sg0), +q1: K.Le(1n, ta1), +q2: K.Le(1n, ta2),
  +j: JS(t, dem, sg0, cc0, ta1, ta2, sz0, 1n+f, F.St{z, done, 7n <> rs, sold, lost})) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis(7n, z, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, lost)):
  match lost:
    case True{}:
      (+mu, +jz) = j
      Empty.absurd(JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis(7n, z, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, True{})), jz)
    case False{}:
      match z:
        case F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          match m:
            case 0n:
              (+mu, +jz) = j
              v7_keeps(t, dem, sg0, cc0, ta1, ta2, sz0, f, a, s, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, mu, jz)
            case 1n+(+mm):
              (+mu, +jz) = j
              Empty.absurd(JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis(7n, F.Z{a, s, 1n+mm, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, False{})), jz)

def vis_any5(lost: Bool, z: F.Z, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +ks: +List<F.Which>, +tk: B.Tick, +h3: M.Yes(F.has3(ks)), +cold: Cold(F.ready(tk, 0n), sg0), +q1: K.Le(1n, ta1), +q2: K.Le(1n, ta2),
  +j: JS(t, dem, sg0, cc0, ta1, ta2, sz0, 1n+f, F.St{z, done, 5n <> rs, sold, lost})) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis(5n, z, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, lost)):
  match lost:
    case True{}:
      (+mu, +jz) = j
      Empty.absurd(JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis(5n, z, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, True{})), jz)
    case False{}:
      match z:
        case F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          match m:
            case 0n:
              (+mu, +jz) = j
              v5_nap(Nat.is_eq(F.nap(n5), 60n), t, dem, sg0, cc0, ta1, ta2, sz0, f, a, s, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, mu, jz)
            case 1n+(+mm):
              (+mu, +jz) = j
              Empty.absurd(JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis(5n, F.Z{a, s, 1n+mm, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, False{})), jz)

def vis_any6(lost: Bool, z: F.Z, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +ks: +List<F.Which>, +tk: B.Tick, +h3: M.Yes(F.has3(ks)), +cold: Cold(F.ready(tk, 0n), sg0), +q1: K.Le(1n, ta1), +q2: K.Le(1n, ta2),
  +j: JS(t, dem, sg0, cc0, ta1, ta2, sz0, 1n+f, F.St{z, done, 6n <> rs, sold, lost})) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis(6n, z, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, lost)):
  match lost:
    case True{}:
      (+mu, +jz) = j
      Empty.absurd(JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis(6n, z, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, True{})), jz)
    case False{}:
      match z:
        case F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          match m:
            case 0n:
              (+mu, +jz) = j
              v6_nap(Nat.is_eq(F.nap(n6), 60n), t, dem, sg0, cc0, ta1, ta2, sz0, f, a, s, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, mu, jz)
            case 1n+(+mm):
              (+mu, +jz) = j
              Empty.absurd(JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis(6n, F.Z{a, s, 1n+mm, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, False{})), jz)

def vis_any8(+j8: Nat, lost: Bool, z: F.Z, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +ks: +List<F.Which>, +tk: B.Tick, +h3: M.Yes(F.has3(ks)), +cold: Cold(F.ready(tk, 0n), sg0), +q1: K.Le(1n, ta1), +q2: K.Le(1n, ta2),
  +j: JS(t, dem, sg0, cc0, ta1, ta2, sz0, 1n+f, F.St{z, done, (8n+j8) <> rs, sold, lost})) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis((8n+j8), z, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, lost)):
  match lost:
    case True{}:
      (+mu, +jz) = j
      Empty.absurd(JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis((8n+j8), z, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, True{})), jz)
    case False{}:
      match z:
        case F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          match m:
            case 0n:
              (+mu, +jz) = j
              Empty.absurd(JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis((8n+j8), F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, False{})), v8_keeps(j8, t, dem, sg0, cc0, ta1, ta2, sz0, a, s, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, jz))
            case 1n+(+mm):
              (+mu, +jz) = j
              Empty.absurd(JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis((8n+j8), F.Z{a, s, 1n+mm, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, False{})), jz)

# Every visit keeps the invariant.
def vis_keeps(i: Nat, +lost: Bool, +z: F.Z, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +f: Nat, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, +ks: +List<F.Which>, +tk: B.Tick, +h3: M.Yes(F.has3(ks)), +cold: Cold(F.ready(tk, 0n), sg0), +q1: K.Le(1n, ta1), +q2: K.Le(1n, ta2),
  +j: JS(t, dem, sg0, cc0, ta1, ta2, sz0, 1n+f, F.St{z, done, i <> rs, sold, lost})) -> JS(t, dem, sg0, cc0, ta1, ta2, sz0, f, Q.mvis(i, z, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, lost)):
  match i:
    case 0n:
      vis_any0(lost, z, t, dem, sg0, cc0, ta1, ta2, sz0, f, done, rs, sold, ks, tk, h3, cold, q1, q2, j)
    case 1n:
      vis_any1(lost, z, t, dem, sg0, cc0, ta1, ta2, sz0, f, done, rs, sold, ks, tk, h3, cold, q1, q2, j)
    case 2n:
      vis_any2(lost, z, t, dem, sg0, cc0, ta1, ta2, sz0, f, done, rs, sold, ks, tk, h3, cold, q1, q2, j)
    case 3n:
      vis_any3(lost, z, t, dem, sg0, cc0, ta1, ta2, sz0, f, done, rs, sold, ks, tk, h3, cold, q1, q2, j)
    case 4n:
      vis_any4(lost, z, t, dem, sg0, cc0, ta1, ta2, sz0, f, done, rs, sold, ks, tk, h3, cold, q1, q2, j)
    case 5n:
      vis_any5(lost, z, t, dem, sg0, cc0, ta1, ta2, sz0, f, done, rs, sold, ks, tk, h3, cold, q1, q2, j)
    case 6n:
      vis_any6(lost, z, t, dem, sg0, cc0, ta1, ta2, sz0, f, done, rs, sold, ks, tk, h3, cold, q1, q2, j)
    case 7n:
      vis_any7(lost, z, t, dem, sg0, cc0, ta1, ta2, sz0, f, done, rs, sold, ks, tk, h3, cold, q1, q2, j)
    case 8n+(+j8):
      vis_any8(j8, lost, z, t, dem, sg0, cc0, ta1, ta2, sz0, f, done, rs, sold, ks, tk, h3, cold, q1, q2, j)

# At the end of the loop the update list is empty.
def JE(+t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, st: F.St) -> Data:
  match st:
    case F.St{+z, +done, todo, +sold, +lost}:
      match todo:
        case Nil{}:
          JZ(t, dem, sg0, cc0, ta1, ta2, sz0, lost, z, done, Nil{}, sold)
        case Con{i, r}:
          Empty

def run_keeps(fuel: Nat, st: F.St, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +ks: +List<F.Which>, +tk: B.Tick, +h3: M.Yes(F.has3(ks)), +cold: Cold(F.ready(tk, 0n), sg0), +q1: K.Le(1n, ta1), +q2: K.Le(1n, ta2), +j: JS(t, dem, sg0, cc0, ta1, ta2, sz0, fuel, st)) -> JE(t, dem, sg0, cc0, ta1, ta2, sz0, Q.mrun(fuel, ks, K.gain_of(t), K.full_of(t), tk, st)):
  match fuel:
    case 0n:
      match st:
        case F.St{+z, +done, todo, +sold, +lost}:
          match todo:
            case Nil{}:
              (+mu, +jz) = j
              jz
            case Con{+i, +rs}:
              (+mu, +jz) = j
              M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{0n}}], [F.cf(~F.any, rs), F.cf(~F.at0, i <> rs)], (mu, Unit{}), {==}))
    case 1n+(+f):
      match st:
        case F.St{+z, +done, todo, +sold, +lost}:
          match todo:
            case Nil{}:
              (+mu, +jz) = j
              jz
            case Con{+i, +rs}:
              run_keeps(f, Q.mvis(i, z, ks, K.gain_of(t), K.full_of(t), tk, done, rs, sold, lost), t, dem, sg0, cc0, ta1, ta2, sz0, ks, tk, h3, cold, q1, q2,
                vis_keeps(i, lost, z, t, dem, sg0, cc0, ta1, ta2, sz0, f, done, rs, sold, ks, tk, h3, cold, q1, q2, j))

# ---- One tick ----

# Before the power is on the kiln does not work; the allowance covers that tick.
def Warm(warm: Bool, +sg: Nat) -> Data:
  match warm:
    case True{}:
      Unit
    case False{}:
      K.Le(1n, sg)

def cold_of(warm: Bool, +sg: Nat, +w: Warm(warm, sg)) -> Cold(warm && Nat.is_lt(0n, 10n), sg):
  match warm:
    case True{}:
      Unit{}
    case False{}:
      w

def IN(+t: M.Timing, +md: Nat, +u1: Nat, +u2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +a: Nat, +s: Nat, +pr: U32, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +order: +List<Nat>, +l1: Nat, +l2: Nat, +warm: Bool) -> Data:
  M.Both(N.Sch30(Nat.add(cc, sg), a, 0n, 0n, t1, b1, dl1), M.Both(F.LoF(b1, dl1, lo1), M.Both(F.Nz(b1, n1), M.Both(N.K30(md, u1, rc, N.hold(l1, u1, g1), t1), M.Both(N.Sch30(Nat.add(cc, sg), s, 0n, 0n, t2, b2, dl2), M.Both(F.LoF(b2, dl2, lo2), M.Both(F.Nz(b2, n2), M.Both(N.K30(md, u2, rc, N.hold(l2, u2, g2), t2), M.Both(Out3(b3, d3, lo3, cc, 0n, 0n), M.Both(F.Nz(b3, n3), M.Both(K.Clk(t, cc, pr), M.Both(K.Le(1n+rc, md), M.Both(Warm(warm, sg), F.Cn(order, Nil{}, n1, n2, n3))))))))))))))

def IZ(+t: M.Timing, +md: Nat, +u1: Nat, +u2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, z: F.Z, fault: Bool, +order: +List<Nat>, +l1: Nat, +l2: Nat, +warm: Bool) -> Data:
  match z:
    case F.Z{+a, +s, m, +pr, tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, n5, n6}:
      match m:
        case 0n:
          match fault:
            case False{}:
              Sigma<&2, &2, Nat, t1 => Sigma<&2, &2, Nat, t2 => Sigma<&2, &2, F.Dl, dl1 => Sigma<&2, &2, F.Dl, dl2 => Sigma<&2, &2, Nat, d3 => IN(t, md, u1, u2, g1, g2, cc, sg, rc, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, order, l1, l2, warm)>>>>>
            case True{}:
              Empty
        case 1n+k:
          Empty

# The invariant between two ticks: cc steps of the craft left, sg the allowance, rc the demand clock.
def Inv(+t: M.Timing, +md: Nat, +u1: Nat, +u2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, u: F.U) -> Data:
  match u:
    case F.U{+z, +order, +l1, +l2, clock, +warm, +fault}:
      IZ(t, md, u1, u2, g1, g2, cc, sg, rc, z, fault, order, l1, l2, warm)

def l1_of(u: F.U) -> Nat:
  match u:
    case F.U{z, order, l1, l2, clock, warm, fault}:
      l1

def l2_of(u: F.U) -> Nat:
  match u:
    case F.U{z, order, l1, l2, clock, warm, fault}:
      l2

# After a tick: the invariant again with what the inlets owe, and the tick's demand paid. z, y: 30 for each item on the
# outlet before and after, x: 30 for each item sold.
def Paid(+kd: Nat, +md: Nat, +rc: Nat, +rc2: Nat, +z: Nat, +c2: Nat, +x: Nat, +y: Nat, +c1: Nat) -> Data:
  K.Le(Nat.add(Nat.add(kd, rc), Nat.add(Nat.mul(md, z), Nat.mul(md, c2))), Nat.add(Nat.add(Nat.mul(md, x), Nat.add(Nat.mul(md, y), Nat.mul(md, c1))), rc2))

def Post(+t: M.Timing, +kd: Nat, +md: Nat, +c1: Bool, +c2: Bool, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: F.U, k: Q.Tk) -> Data:
  match k:
    case Q.Tk{+v, +sold}:
      Sigma<&2, &2, Nat, cc2 => Sigma<&2, &2, Nat, sg2 => Sigma<&2, &2, Nat, rc2 => M.Both(Inv(t, md, 1n+gp1, 1n+gp2, N.owe(Nat.is_le(5n, l1_of(v)), gn1, gp1, c1, g1), N.owe(Nat.is_le(5n, l2_of(v)), gn2, gp2, c2, g2), cc2, sg2, rc2, v),
        Paid(kd, md, rc, rc2, Nat.mul(30n, F.usz(u)), Nat.add(sg2, cc2), Nat.mul(30n, M.deliver(F.fault_of(v), sold)), Nat.mul(30n, F.usz(v)), Nat.add(sg, cc)))>>>

def rn_ge(dem: Bool, +md: Nat, +x: Nat, +e: {Nat.is_le(md, x) == dem : Bool}) -> K.Le(x, Nat.add(F.rn(dem, md, x), Nat.mul(md, M.ones(dem)))):
  match dem:
    case True{}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{1n}}}, T.Claim{T.V{3n}, T.V{2n}}], [x, Nat.sub(x, md), Nat.mul(md, 1n), md], (A.le_of_eq(x, Nat.add(md, Nat.sub(x, md)), Equal.sym(Nat, Nat.add(md, Nat.sub(x, md)), x, A.add_sub_of_le(md, x, e))), (A.le_of_eq(md, Nat.mul(md, 1n), Equal.sym(Nat, Nat.mul(md, 1n), md, A.mul_one(md))), Unit{})), {==})
    case False{}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{0n}, T.V{1n}}}, [], [x, Nat.mul(md, 0n)], Unit{}, {==})

def rn_lt(dem: Bool, +md: Nat, +x: Nat, +e: {Nat.is_le(md, x) == dem : Bool}, +hx: K.Le(Nat.add(x, 1n), Nat.add(md, md))) -> K.Le(1n+F.rn(dem, md, x), md):
  match dem:
    case True{}:
      T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.V{2n}}, T.Claim{T.Plus{T.V{2n}, T.K{1n}}, T.Plus{T.V{1n}, T.V{1n}}}], [Nat.sub(x, md), md, x], (A.le_of_eq(Nat.add(md, Nat.sub(x, md)), x, A.add_sub_of_le(md, x, e)), (hx, Unit{})), {==})
    case False{}:
      A.succ_le_of_lt(x, md, A.lt_of_le_false(md, x, e))

def mul_le_sum(m: Nat, +o: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +h: K.Le(Nat.add(o, Nat.add(a, b)), Nat.add(c, Nat.add(d, e)))) ->
    K.Le(Nat.add(Nat.mul(m, o), Nat.add(Nat.mul(m, a), Nat.mul(m, b))), Nat.add(Nat.mul(m, c), Nat.add(Nat.mul(m, d), Nat.mul(m, e)))):
  match m:
    case 0n:
      {==}
    case 1n+(+p):
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.Plus{T.V{8n}, T.V{9n}}, T.Plus{T.V{10n}, T.V{11n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{4n}}}, T.Plus{T.V{6n}, T.Plus{T.V{8n}, T.V{10n}}}}, T.Claim{T.Plus{T.V{1n}, T.Plus{T.V{3n}, T.V{5n}}}, T.Plus{T.V{7n}, T.Plus{T.V{9n}, T.V{11n}}}}], [o, Nat.mul(p, o), a, Nat.mul(p, a), b, Nat.mul(p, b), c, Nat.mul(p, c), d, Nat.mul(p, d), e, Nat.mul(p, e)], (h, (mul_le_sum(p, o, a, b, c, d, e, h), Unit{})), {==})

def zz0(+n: Nat, e: {n == 0n : Nat}) -> K.Le(F.zz(n), 0n):
  %Equal.sym(Nat, n, 0n, e) : K.Le(F.zz(_), 0n)
  {==}

# A belt with items was visited in this tick.
def VP(b: F.Pos, +vb: Nat) -> Data:
  match b:
    case F.P0{}:
      Unit
    case F.P1{p}:
      K.Le(1n, vb)
    case F.P2{p, q}:
      K.Le(1n, vb)
    case F.P3{p, q, r}:
      K.Le(1n, vb)

def vb_pos(b: F.Pos, +vb: Nat, +n: Nat, +nz: F.Nz(b, n), +h: K.Le(1n, Nat.add(vb, F.zz(n)))) -> VP(b, vb):
  match b:
    case F.P0{}:
      Unit{}
    case F.P1{+p}:
      T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}], [vb, F.zz(n)], (h, (zz0(n, nz), Unit{})), {==})
    case F.P2{+p, +q}:
      T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}], [vb, F.zz(n)], (h, (zz0(n, nz), Unit{})), {==})
    case F.P3{+p, +q, +r}:
      T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Claim{T.V{1n}, T.K{0n}}], [vb, F.zz(n)], (h, (zz0(n, nz), Unit{})), {==})

def o3_end(b: F.Pos, +d3: Nat, +lo: U32, +cc: Nat, +vb: Nat, +vp: VP(b, vb), +o3: Out3(b, d3, lo, cc, 1n, vb)) -> Out3(b, d3, lo, cc, 0n, 0n):
  match b:
    case F.P0{}:
      o3
    case F.P1{+p}:
      (+ip, +r0) = o3
      (+pp, +r1) = r0
      (+d1, +r2) = r1
      (+dd, +r3) = r2
      (+ol, +pl) = r3
      (ip, (pp, (d1, (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{1n}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{1n}, T.K{1n}}}, T.Claim{T.K{1n}, T.V{2n}}], [d3, cc, vb], (dd, (vp, Unit{})), {==}), (ol, pl)))))
    case F.P2{+p, +q}:
      (+ip, +r0) = o3
      (+pp, +r1) = r0
      (+q0, +r2) = r1
      (+v1, +r3) = r2
      (+v0, +cl) = r3
      Empty.absurd(Out3(F.P2{p, q}, d3, lo, cc, 0n, 0n), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.K{1n}, T.V{0n}}, T.Claim{T.V{0n}, T.K{0n}}], [vb], (vp, (v0, Unit{})), {==})))
    case F.P3{+p, +q, +r}:
      Empty.absurd(Out3(F.P3{p, q, r}, d3, lo, cc, 0n, 0n), o3)

def jn_to_vs(+x: Nat, +y: Nat, +t: M.Timing, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +cc: Nat, +sg: Nat, +t1: Nat, +t2: Nat, +dl1: F.Dl, +dl2: F.Dl, +d3: Nat, +a: Nat, +s: Nat, +pr: U32, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +e: {x == y : Nat}, +j: JN(t, dem, sg0, cc0, ta1, ta2, sz0, x, v1, v2, v3, cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, todo, sold)) -> JN(t, dem, sg0, cc0, ta1, ta2, sz0, y, v1, v2, v3, cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, todo, sold):
  %e : JN(t, dem, sg0, cc0, ta1, ta2, sz0, _, v1, v2, v3, cc, sg, t1, t2, dl1, dl2, d3, a, s, pr, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, done, todo, sold)
  j

def cn_e0a(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +cn: F.CnN(0n, 0n, 0n, 0n, 0n, 0n, d0, d1, d2, d3, db, dl, z1, z2, z3)) -> K.Le(d0, 1n):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  T.lin(T.Claim{T.V{0n}, T.K{1n}}, [T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.K{1n}}], [d0], (c0, Unit{}), {==})

def cn_e0b(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +cn: F.CnN(0n, 0n, 0n, 0n, 0n, 0n, d0, d1, d2, d3, db, dl, z1, z2, z3)) -> K.Le(1n, d0):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  T.lin(T.Claim{T.K{1n}, T.V{0n}}, [T.Claim{T.K{1n}, T.Plus{T.K{0n}, T.V{0n}}}], [d0], (c1, Unit{}), {==})

def cn_mu(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +cn: F.CnN(t0, t1, t2, t3, tb, tl, d0, d1, d2, d3, db, dl, z1, z2, z3)) -> K.Le(Nat.add(tl, t0), 32n):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{32n}}, [T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.K{1n}}, T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{3n}}, T.V{4n}}, T.V{5n}}, T.V{6n}}, T.K{7n}}], [tl, t0, d0, dl, z1, z2, z3], (c0, (c9, Unit{})), {==})

def cn_vk1(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +cn: F.CnN(0n, 0n, 0n, 0n, 0n, 0n, d0, d1, d2, d3, db, dl, z1, z2, z3)) -> K.Le(1n, Nat.add(d1, z1)):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.K{0n}, T.V{0n}}, T.V{1n}}}], [d1, z1], (c3, Unit{}), {==})

def cn_vk2(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +cn: F.CnN(0n, 0n, 0n, 0n, 0n, 0n, d0, d1, d2, d3, db, dl, z1, z2, z3)) -> K.Le(1n, Nat.add(d2, z2)):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.K{0n}, T.V{0n}}, T.V{1n}}}], [d2, z2], (c5, Unit{}), {==})

def cn_vk3(+t0: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +tb: Nat, +tl: Nat, +d0: Nat, +d1: Nat, +d2: Nat, +d3: Nat, +db: Nat, +dl: Nat, +z1: Nat, +z2: Nat, +z3: Nat, +cn: F.CnN(0n, 0n, 0n, 0n, 0n, 0n, d0, d1, d2, d3, db, dl, z1, z2, z3)) -> K.Le(1n, Nat.add(d3, z3)):
  (+c0, +u0) = cn
  (+c1, +u1) = u0
  (+c2, +u2) = u1
  (+c3, +u3) = u2
  (+c4, +u4) = u3
  (+c5, +u5) = u4
  (+c6, +u6) = u5
  (+c7, +u7) = u6
  (+c8, +c9) = u7
  T.lin(T.Claim{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.K{1n}, T.Plus{T.Plus{T.K{0n}, T.V{0n}}, T.V{1n}}}], [d3, z3], (c7, Unit{}), {==})

def end_sch30(b: F.Pos, dl: F.Dl, +c: Nat, +x: Nat, +vb: Nat, +tu: Nat, +vp: VP(b, vb), +sch: N.Sch30(c, x, 1n, vb, tu, b, dl)) -> N.Sch30(c, x, 0n, 0n, tu, b, dl):
  match b dl:
    case F.P0{} F.D0{}:
      sch
    case F.P1{+p} F.D1{+d}:
      (+ip, +r0) = sch
      (+pp, +r1) = r0
      (+i1, +r2) = r1
      (+ff, +bd) = r2
      (ip, (pp, (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{1n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.V{3n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{1n}}}}, T.K{1n}}}, T.Claim{T.K{1n}, T.V{3n}}], [d, c, x, vb], (i1, (vp, Unit{})), {==}), (ff, bd))))
    case F.P2{+p, +q} F.D2{+d, +e}:
      (+ip, +r0) = sch
      (+iq, +r1) = r0
      (+pp, +r2) = r1
      (+pq, +r3) = r2
      (+i1, +r4) = r3
      (+i2, +r5) = r4
      (+ff, +r6) = r5
      (+de, +r7) = r6
      (+e12, +r8) = r7
      (+be, +bd) = r8
      (ip, (iq, (pp, (pq, (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{1n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.V{3n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{1n}}}}, T.K{1n}}}, T.Claim{T.K{1n}, T.V{3n}}], [d, c, x, vb], (i1, (vp, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{2n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.V{3n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{2n}}}}, T.K{1n}}}, T.Claim{T.K{1n}, T.V{3n}}], [e, c, x, vb], (i2, (vp, Unit{})), {==}), (ff, (de, (e12, (be, bd))))))))))
    case F.P3{+p, +q, +r} F.D3{+d, +e, +f}:
      (+ip, +r0) = sch
      (+iq, +r1) = r0
      (+ir, +r2) = r1
      (+pp, +r3) = r2
      (+pq, +r4) = r3
      (+pr, +r5) = r4
      (+i1, +r6) = r5
      (+i2, +r7) = r6
      (+i3, +r8) = r7
      (+ff, +r9) = r8
      (+de, +r10) = r9
      (+ef, +r11) = r10
      (+e12, +r12) = r11
      (+f12, +r13) = r12
      (+bf, +r14) = r13
      (+be, +bd) = r14
      (ip, (iq, (ir, (pp, (pq, (pr, (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{1n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.V{3n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{1n}}}}, T.K{1n}}}, T.Claim{T.K{1n}, T.V{3n}}], [d, c, x, vb], (i1, (vp, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{2n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.V{3n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{2n}}}}, T.K{1n}}}, T.Claim{T.K{1n}, T.V{3n}}], [e, c, x, vb], (i2, (vp, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{3n}}}}, T.K{0n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{60n}}, T.V{3n}}, T.Plus{T.Plus{T.V{1n}, T.Times{30n, T.Plus{T.V{2n}, T.K{3n}}}}, T.K{1n}}}, T.Claim{T.K{1n}, T.V{3n}}], [f, c, x, vb], (i3, (vp, Unit{})), {==}), (ff, (de, (ef, (e12, (f12, (bf, (be, bd))))))))))))))))
    case F.P0{} F.D1{+d}:
      Empty.absurd(N.Sch30(c, x, 0n, 0n, tu, F.P0{}, F.D1{d}), sch)
    case F.P0{} F.D2{+d, +e}:
      Empty.absurd(N.Sch30(c, x, 0n, 0n, tu, F.P0{}, F.D2{d, e}), sch)
    case F.P0{} F.D3{+d, +e, +f}:
      Empty.absurd(N.Sch30(c, x, 0n, 0n, tu, F.P0{}, F.D3{d, e, f}), sch)
    case F.P1{+p} F.D0{}:
      Empty.absurd(N.Sch30(c, x, 0n, 0n, tu, F.P1{p}, F.D0{}), sch)
    case F.P1{+p} F.D2{+d, +e}:
      Empty.absurd(N.Sch30(c, x, 0n, 0n, tu, F.P1{p}, F.D2{d, e}), sch)
    case F.P1{+p} F.D3{+d, +e, +f}:
      Empty.absurd(N.Sch30(c, x, 0n, 0n, tu, F.P1{p}, F.D3{d, e, f}), sch)
    case F.P2{+p, +q} F.D0{}:
      Empty.absurd(N.Sch30(c, x, 0n, 0n, tu, F.P2{p, q}, F.D0{}), sch)
    case F.P2{+p, +q} F.D1{+d}:
      Empty.absurd(N.Sch30(c, x, 0n, 0n, tu, F.P2{p, q}, F.D1{d}), sch)
    case F.P2{+p, +q} F.D3{+d, +e, +f}:
      Empty.absurd(N.Sch30(c, x, 0n, 0n, tu, F.P2{p, q}, F.D3{d, e, f}), sch)
    case F.P3{+p, +q, +r} F.D0{}:
      Empty.absurd(N.Sch30(c, x, 0n, 0n, tu, F.P3{p, q, r}, F.D0{}), sch)
    case F.P3{+p, +q, +r} F.D1{+d}:
      Empty.absurd(N.Sch30(c, x, 0n, 0n, tu, F.P3{p, q, r}, F.D1{d}), sch)
    case F.P3{+p, +q, +r} F.D2{+d, +e}:
      Empty.absurd(N.Sch30(c, x, 0n, 0n, tu, F.P3{p, q, r}, F.D2{d, e}), sch)

def end_lo30(vb: Nat, b: F.Pos, +dl: F.Dl, +c: Nat, +x: Nat, +tu: Nat, +lo: U32, +vp: VP(b, vb), +sch: N.Sch30(c, x, 1n, vb, tu, b, dl), +l: F.Lo(vb, b, dl, lo)) -> F.LoF(b, dl, lo):
  match vb:
    case 0n:
      match b:
        case F.P0{}:
          lof_p0_30(dl, c, x, 1n, 0n, tu, lo, l, sch)
        case F.P1{+p}:
          Empty.absurd(F.LoF(F.P1{p}, dl, lo), M.clash(vp))
        case F.P2{+p, +q}:
          Empty.absurd(F.LoF(F.P2{p, q}, dl, lo), M.clash(vp))
        case F.P3{+p, +q, +r}:
          Empty.absurd(F.LoF(F.P3{p, q, r}, dl, lo), M.clash(vp))
    case 1n+(+k):
      l

def k_rho30(+md: Nat, +u: Nat, -a: Nat, -b: Nat, +level: Nat, +tu: Nat, e: {a == b : Nat}, k: N.K30(md, u, a, level, tu)) -> N.K30(md, u, b, level, tu):
  %e : N.K30(md, u, _, level, tu)
  k

# The backlog clause after the tick: the demand clock wrapped exactly when the feed's clock fell.
def k_dem30(dem: Bool, +md: Nat, +u: Nat, +x: Nat, +level: Nat, +ta: Nat, +tb: Nat, +e: {Nat.is_le(md, x) == dem : Bool}, +kk: N.K30(md, u, x, level, ta),
  +h: K.Le(ta, Nat.add(tb, M.ones(dem)))) -> N.K30(md, u, F.rn(dem, md, x), level, tb):
  match dem:
    case True{}:
      +kq = {k_rho30(md, u, x, Nat.add(md, Nat.sub(x, md)), level, ta, Equal.sym(Nat, Nat.add(md, Nat.sub(x, md)), x, A.add_sub_of_le(md, x, e)), kk) : N.K30(md, u, Nat.add(md, Nat.sub(x, md)), level, ta)}
      T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{30n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.Times{31n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{30n, T.V{2n}}, T.V{4n}}}, T.Claim{T.V{4n}, T.Plus{T.V{3n}, T.V{5n}}}, T.Claim{T.V{5n}, T.V{0n}}], [Nat.mul(md, u), Nat.mul(Nat.sub(x, md), u), Nat.mul(md, level), Nat.mul(Nat.mul(md, u), tb), Nat.mul(Nat.mul(md, u), Nat.add(tb, 1n)), Nat.mul(Nat.mul(md, u), 1n)], ({T.lin(T.Claim{T.Plus{T.Times{31n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{30n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.V{4n}}, T.Plus{T.Times{30n, T.V{2n}}, T.V{5n}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}, T.Claim{T.V{5n}, T.V{3n}}], [Nat.mul(md, u), Nat.mul(Nat.sub(x, md), u), Nat.mul(md, level), Nat.mul(Nat.mul(md, u), Nat.add(tb, 1n)), Nat.mul(Nat.add(md, Nat.sub(x, md)), u), Nat.mul(Nat.mul(md, u), ta)], (kq, (A.le_of_eq(Nat.add(Nat.mul(md, u), Nat.mul(Nat.sub(x, md), u)), Nat.mul(Nat.add(md, Nat.sub(x, md)), u), Equal.sym(Nat, Nat.mul(Nat.add(md, Nat.sub(x, md)), u), Nat.add(Nat.mul(md, u), Nat.mul(Nat.sub(x, md), u)), A.add_mul(md, Nat.sub(x, md), u))), (A.mul_le_mul_l(Nat.mul(md, u), ta, Nat.add(tb, 1n), h), Unit{}))), {==}) : K.Le(Nat.add(Nat.mul(31n, Nat.mul(md, u)), Nat.mul(Nat.sub(x, md), u)), Nat.add(Nat.mul(30n, Nat.mul(md, level)), Nat.mul(Nat.mul(md, u), Nat.add(tb, 1n))))}, (A.le_of_eq(Nat.mul(Nat.mul(md, u), Nat.add(tb, 1n)), Nat.add(Nat.mul(Nat.mul(md, u), tb), Nat.mul(Nat.mul(md, u), 1n)), A.mul_add(Nat.mul(md, u), tb, 1n)), (A.le_of_eq(Nat.mul(Nat.mul(md, u), 1n), Nat.mul(md, u), A.mul_one(Nat.mul(md, u))), Unit{}))), {==})
    case False{}:
      T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{30n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{30n, T.V{2n}}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{5n}}, T.Claim{T.V{5n}, T.V{3n}}], [Nat.mul(md, u), Nat.mul(x, u), Nat.mul(md, level), Nat.mul(Nat.mul(md, u), tb), Nat.mul(Nat.mul(md, u), ta), Nat.mul(Nat.mul(md, u), Nat.add(tb, 0n))], (kk, (A.mul_le_mul_l(Nat.mul(md, u), ta, Nat.add(tb, 0n), h), (A.mul_le_mul_l(Nat.mul(md, u), Nat.add(tb, 0n), tb, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.V{0n}}, [], [tb], Unit{}, {==})), Unit{}))), {==})

# The end of the tick: the flags fall, the feeds' clocks and the demand clock are settled.
def keep4(+t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +c1: Bool, +c2: Bool, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +order: +List<Nat>, +l1: Nat, +l2: Nat, +clock: Nat, +warm: Bool, +lv1: Nat, +lv2: Nat, +t1a: Nat, +t2a: Nat, +ae: Nat, +se: Nat, +pre: U32, +tne: Nat, +b1e: F.Pos, +lo1e: U32, +n1e: Nat, +b2e: F.Pos, +lo2e: U32, +n2e: Nat, +b3e: F.Pos, +lo3e: U32, +n3e: Nat, +n5e: Nat, +n6e: Nat, +done: +List<Nat>, +sold: Nat, +cc2: Nat, +sg2: Nat, +t1e: Nat, +t2e: Nat, +dl1e: F.Dl, +dl2e: F.Dl, +d3e: Nat, +cn: F.Cn(Nil{}, done, n1e, n2e, n3e), +jn: JN(t, Nat.is_le(md, Nat.add(rc, kd)), sg, cc, t1a, t2a, F.sz(b3), 1n, F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), cc2, sg2, t1e, t2e, dl1e, dl2e, d3e, ae, se, pre, b1e, lo1e, n1e, b2e, lo2e, n2e, b3e, lo3e, n3e, done, Nil{}, sold), +kk1a: N.K30(md, 1n+gp1, Nat.add(rc, kd), N.hold(lv1, 1n+gp1, N.owe(False{}, gn1, gp1, c1, g1)), t1a), +kk2a: N.K30(md, 1n+gp2, Nat.add(rc, kd), N.hold(lv2, 1n+gp2, N.owe(False{}, gn2, gp2, c2, g2)), t2a), +rl: K.Le(1n+rc, md), +kdmd: K.Le(kd, md)) ->
    Post(t, kd, md, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, F.U{F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, False{}}, Q.Tk{F.U{F.Z{ae, se, 0n, pre, tne, b1e, lo1e, n1e, b2e, lo2e, n2e, b3e, lo3e, n3e, n5e, n6e}, List.reverse.go(&2, Nat, done, Nil{}), lv1, lv2, B.later(clock), True{}, False{}}, sold}):
  (+s1, +jr0) = jn
  (+l1, +jr1) = jr0
  (+z1, +jr2) = jr1
  (+s2, +jr3) = jr2
  (+l2, +jr4) = jr3
  (+z2, +jr5) = jr4
  (+o3, +jr6) = jr5
  (+z3, +jr7) = jr6
  (+ck, +jr8) = jr7
  (+sr, +cn) = jr8
  (+sr1, +x0) = sr
  (+sr2, +sr3) = x0
  +vp1 = {vb_pos(b1e, F.cf(~F.at1, done), n1e, z1, cn_vk1(F.cf(~F.at0, Nil{}), F.cf(~F.at1, Nil{}), F.cf(~F.at2, Nil{}), F.cf(~F.at3, Nil{}), F.cf(~F.big, Nil{}), F.cf(~F.any, Nil{}), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1e), F.zz(n2e), F.zz(n3e), cn)) : VP(b1e, F.cf(~F.at1, done))}
  +vp2 = {vb_pos(b2e, F.cf(~F.at2, done), n2e, z2, cn_vk2(F.cf(~F.at0, Nil{}), F.cf(~F.at1, Nil{}), F.cf(~F.at2, Nil{}), F.cf(~F.at3, Nil{}), F.cf(~F.big, Nil{}), F.cf(~F.any, Nil{}), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1e), F.zz(n2e), F.zz(n3e), cn)) : VP(b2e, F.cf(~F.at2, done))}
  +vp3 = {vb_pos(b3e, F.cf(~F.at3, done), n3e, z3, cn_vk3(F.cf(~F.at0, Nil{}), F.cf(~F.at1, Nil{}), F.cf(~F.at2, Nil{}), F.cf(~F.at3, Nil{}), F.cf(~F.big, Nil{}), F.cf(~F.any, Nil{}), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1e), F.zz(n2e), F.zz(n3e), cn)) : VP(b3e, F.cf(~F.at3, done))}
  (cc2, (sg2, (F.rn(Nat.is_le(md, Nat.add(rc, kd)), md, Nat.add(rc, kd)), ((t1e, (t2e, (dl1e, (dl2e, (d3e, (end_sch30(b1e, dl1e, Nat.add(cc2, sg2), ae, F.cf(~F.at1, done), t1e, vp1, s1), (end_lo30(F.cf(~F.at1, done), b1e, dl1e, Nat.add(cc2, sg2), ae, t1e, lo1e, vp1, s1, l1), (z1, (k_dem30(Nat.is_le(md, Nat.add(rc, kd)), md, 1n+gp1, Nat.add(rc, kd), N.hold(lv1, 1n+gp1, N.owe(Nat.is_le(5n, lv1), gn1, gp1, c1, g1)), t1a, t1e, {==}, N.own30(Nat.is_le(5n, lv1), md, gn1, gp1, Nat.add(rc, kd), lv1, t1a, c1, g1, {==}, kk1a, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [rc, kd, md], (rl, (kdmd, Unit{})), {==})), sr2), (end_sch30(b2e, dl2e, Nat.add(cc2, sg2), se, F.cf(~F.at2, done), t2e, vp2, s2), (end_lo30(F.cf(~F.at2, done), b2e, dl2e, Nat.add(cc2, sg2), se, t2e, lo2e, vp2, s2, l2), (z2, (k_dem30(Nat.is_le(md, Nat.add(rc, kd)), md, 1n+gp2, Nat.add(rc, kd), N.hold(lv2, 1n+gp2, N.owe(Nat.is_le(5n, lv2), gn2, gp2, c2, g2)), t2a, t2e, {==}, N.own30(Nat.is_le(5n, lv2), md, gn2, gp2, Nat.add(rc, kd), lv2, t2a, c2, g2, {==}, kk2a, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [rc, kd, md], (rl, (kdmd, Unit{})), {==})), sr3), (o3_end(b3e, d3e, lo3e, cc2, F.cf(~F.at3, done), vp3, o3), (z3, (ck, (rn_lt(Nat.is_le(md, Nat.add(rc, kd)), md, Nat.add(rc, kd), {==}, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.Plus{T.V{2n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [rc, kd, md], (rl, (kdmd, Unit{})), {==})), (Unit{}, F.cn_end(done, n1e, n2e, n3e, cn))))))))))))))))))),
    T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}, T.V{7n}}}, [T.Claim{T.Plus{T.V{8n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.V{4n}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.Plus{T.V{7n}, T.V{8n}}}], [kd, rc, Nat.mul(md, Nat.mul(30n, F.sz(b3))), Nat.mul(md, Nat.add(sg2, cc2)), Nat.mul(md, Nat.mul(30n, sold)), Nat.mul(md, Nat.mul(30n, F.sz(b3e))), Nat.mul(md, Nat.add(sg, cc)), F.rn(Nat.is_le(md, Nat.add(rc, kd)), md, Nat.add(rc, kd)), Nat.mul(md, M.ones(Nat.is_le(md, Nat.add(rc, kd))))], (mul_le_sum(md, M.ones(Nat.is_le(md, Nat.add(rc, kd))), Nat.mul(30n, F.sz(b3)), Nat.add(sg2, cc2), Nat.mul(30n, sold), Nat.mul(30n, F.sz(b3e)), Nat.add(sg, cc), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{30n, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}}, T.Plus{T.Times{30n, T.V{4n}}, T.Plus{T.Times{30n, T.V{5n}}, T.Plus{T.V{6n}, T.V{7n}}}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.Times{30n, T.V{1n}}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.Times{30n, T.V{4n}}, T.Times{30n, T.V{5n}}}, T.V{6n}}, T.V{7n}}}], [M.ones(Nat.is_le(md, Nat.add(rc, kd))), F.sz(b3), sg2, cc2, sold, F.sz(b3e), sg, cc], (sr1, Unit{}), {==})), (rn_ge(Nat.is_le(md, Nat.add(rc, kd)), md, Nat.add(rc, kd), {==}), Unit{})), {==})))))

def keep3(st: F.St, +t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +c1: Bool, +c2: Bool, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +order: +List<Nat>, +l1: Nat, +l2: Nat, +clock: Nat, +warm: Bool, +lv1: Nat, +lv2: Nat, +t1a: Nat, +t2a: Nat, +je: JE(t, Nat.is_le(md, Nat.add(rc, kd)), sg, cc, t1a, t2a, F.sz(b3), st), +kk1a: N.K30(md, 1n+gp1, Nat.add(rc, kd), N.hold(lv1, 1n+gp1, N.owe(False{}, gn1, gp1, c1, g1)), t1a), +kk2a: N.K30(md, 1n+gp2, Nat.add(rc, kd), N.hold(lv2, 1n+gp2, N.owe(False{}, gn2, gp2, c2, g2)), t2a), +rl: K.Le(1n+rc, md), +kdmd: K.Le(kd, md)) -> Post(t, kd, md, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, F.U{F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, False{}}, Q.mt3(st, lv1, lv2, B.later(clock), False{})):
  match st:
    case F.St{z, +done, todo, +sold, lost}:
      match z:
        case F.Z{+ae, +se, m, +pre, +tne, +b1e, +lo1e, +n1e, +b2e, +lo2e, +n2e, +b3e, +lo3e, +n3e, +n5e, +n6e}:
          match m:
            case 0n:
              match todo:
                case Nil{}:
                  match lost:
                    case False{}:
                  (+cc2, +w0) = je
                  (+sg2, +w1) = w0
                  (+t1e, +w2) = w1
                  (+t2e, +w3) = w2
                  (+dl1e, +w4) = w3
                  (+dl2e, +w5) = w4
                  (+d3e, +w6) = w5
                      +cn = {jn_cn(t, Nat.is_le(md, Nat.add(rc, kd)), sg, cc, t1a, t2a, F.sz(b3), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), cc2, sg2, t1e, t2e, dl1e, dl2e, d3e, ae, se, pre, b1e, lo1e, n1e, b2e, lo2e, n2e, b3e, lo3e, n3e, done, Nil{}, sold, w6) : F.Cn(Nil{}, done, n1e, n2e, n3e)}
                      +evs = {A.le_antisym(F.cf(~F.at0, done), 1n, cn_e0a(F.cf(~F.at0, Nil{}), F.cf(~F.at1, Nil{}), F.cf(~F.at2, Nil{}), F.cf(~F.at3, Nil{}), F.cf(~F.big, Nil{}), F.cf(~F.any, Nil{}), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1e), F.zz(n2e), F.zz(n3e), cn), cn_e0b(F.cf(~F.at0, Nil{}), F.cf(~F.at1, Nil{}), F.cf(~F.at2, Nil{}), F.cf(~F.at3, Nil{}), F.cf(~F.big, Nil{}), F.cf(~F.any, Nil{}), F.cf(~F.at0, done), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), F.cf(~F.big, done), F.cf(~F.any, done), F.zz(n1e), F.zz(n2e), F.zz(n3e), cn)) : {F.cf(~F.at0, done) == 1n : Nat}}
                      keep4(t, kd, md, ks, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, a, s, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, order, l1, l2, clock, warm, lv1, lv2, t1a, t2a, ae, se, pre, tne, b1e, lo1e, n1e, b2e, lo2e, n2e, b3e, lo3e, n3e, n5e, n6e, done, sold, cc2, sg2, t1e, t2e, dl1e, dl2e, d3e, cn,
                        jn_to_vs(F.cf(~F.at0, done), 1n, t, Nat.is_le(md, Nat.add(rc, kd)), sg, cc, t1a, t2a, F.sz(b3), F.cf(~F.at1, done), F.cf(~F.at2, done), F.cf(~F.at3, done), cc2, sg2, t1e, t2e, dl1e, dl2e, d3e, ae, se, pre, b1e, lo1e, n1e, b2e, lo2e, n2e, b3e, lo3e, n3e, done, Nil{}, sold, evs, w6), kk1a, kk2a, rl, kdmd)
                    case True{}:
                      Empty.absurd(Post(t, kd, md, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, F.U{F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, False{}}, Q.mt3(F.St{F.Z{ae, se, 0n, pre, tne, b1e, lo1e, n1e, b2e, lo2e, n2e, b3e, lo3e, n3e, n5e, n6e}, done, Nil{}, sold, True{}}, lv1, lv2, B.later(clock), False{})), je)
                case Con{+i, +r}:
                  Empty.absurd(Post(t, kd, md, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, F.U{F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, False{}}, Q.mt3(F.St{F.Z{ae, se, 0n, pre, tne, b1e, lo1e, n1e, b2e, lo2e, n2e, b3e, lo3e, n3e, n5e, n6e}, done, Con{i, r}, sold, lost}, lv1, lv2, B.later(clock), False{})), je)
            case 1n+(+mm):
              match todo:
                case Nil{}:
                  match lost:
                    case False{}:
                      Empty.absurd(Post(t, kd, md, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, F.U{F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, False{}}, Q.mt3(F.St{F.Z{ae, se, 1n+mm, pre, tne, b1e, lo1e, n1e, b2e, lo2e, n2e, b3e, lo3e, n3e, n5e, n6e}, done, Nil{}, sold, False{}}, lv1, lv2, B.later(clock), False{})), je)
                    case True{}:
                      Empty.absurd(Post(t, kd, md, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, F.U{F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, False{}}, Q.mt3(F.St{F.Z{ae, se, 1n+mm, pre, tne, b1e, lo1e, n1e, b2e, lo2e, n2e, b3e, lo3e, n3e, n5e, n6e}, done, Nil{}, sold, True{}}, lv1, lv2, B.later(clock), False{})), je)
                case Con{+i, +r}:
                  Empty.absurd(Post(t, kd, md, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, F.U{F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, False{}}, Q.mt3(F.St{F.Z{ae, se, 1n+mm, pre, tne, b1e, lo1e, n1e, b2e, lo2e, n2e, b3e, lo3e, n3e, n5e, n6e}, done, Con{i, r}, sold, lost}, lv1, lv2, B.later(clock), False{})), je)

def keep2(f2: F.Fd, +t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +c1: Bool, +c2: Bool, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +order: +List<Nat>, +l1: Nat, +l2: Nat, +clock: Nat, +warm: Bool, +lv1: Nat, +b1n: F.Pos, +n1n: Nat, +t1a: Nat, +dl1a: F.Dl, +fo2: N.FO2(Nat.add(cc, sg), s, md, 1n+gp2, N.owe(False{}, gn2, gp2, c2, g2), Nat.add(rc, kd), Nil{}, n1n, n3, f2), +lp2: F.LoPf(f2, lo2),
  +s1a: N.Sch30(Nat.add(cc, sg), a, 0n, 0n, t1a, b1n, dl1a), +kk1a: N.K30(md, 1n+gp1, Nat.add(rc, kd), N.hold(lv1, 1n+gp1, N.owe(False{}, gn1, gp1, c1, g1)), t1a), +q1a: K.Le(1n, t1a), +z1a: F.Nz(b1n, n1n), +lp1: F.LoP(b1n, lo1), +d3: Nat, +o3: Out3(b3, d3, lo3, cc, 0n, 0n), +z3: F.Nz(b3, n3), +ck: K.Clk(t, cc, pr), +rl: K.Le(1n+rc, md), +wm: Warm(warm, sg), +h3: M.Yes(F.has3(ks)), +sup1: K.Le(Nat.mul(kd, 1n+gp1), Nat.mul(30n, Nat.mul(md, gn1))), +sup2: K.Le(Nat.mul(kd, 1n+gp2), Nat.mul(30n, Nat.mul(md, gn2))), +md1: K.Le(1n, md), +kdmd: K.Le(kd, md)) ->
    Post(t, kd, md, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, F.U{F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, False{}}, Q.mt2(f2, lv1, a, s, 0n, pr, tn, b1n, lo1, n1n, lo2, b3, lo3, n3, n5, n6, ks, K.gain_of(t), K.full_of(t), B.tick_of(B.later(clock), warm), B.later(clock), False{})):
  match f2:
    case F.Fd{+lv2, +ct2, +b2n, +n2n, +todo2}:
      (+t2a, +w0) = fo2
      (+dl2a, +w1) = w0
      (+s2a, +y0) = w1
      (+kk2a, +y1) = y0
      (+q2a, +y2) = y1
      (+z2a, +cn2) = y2
      keep3(Q.mrun(32n, ks, K.gain_of(t), K.full_of(t), B.tick_of(B.later(clock), warm), F.St{F.Z{a, s, 0n, pr, tn, b1n, lo1, n1n, b2n, lo2, n2n, b3, lo3, n3, n5, n6}, Nil{}, todo2, 0n, False{}}), t, kd, md, ks, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, a, s, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, order, l1, l2, clock, warm, lv1, lv2, t1a, t2a,
        run_keeps(32n, F.St{F.Z{a, s, 0n, pr, tn, b1n, lo1, n1n, b2n, lo2, n2n, b3, lo3, n3, n5, n6}, Nil{}, todo2, 0n, False{}}, t, Nat.is_le(md, Nat.add(rc, kd)), sg, cc, t1a, t2a, F.sz(b3), ks, B.tick_of(B.later(clock), warm), h3, cold_of(warm, sg, wm), q1a, q2a, (cn_mu(F.cf(~F.at0, todo2), F.cf(~F.at1, todo2), F.cf(~F.at2, todo2), F.cf(~F.at3, todo2), F.cf(~F.big, todo2), F.cf(~F.any, todo2), F.cf(~F.at0, Nil{}), F.cf(~F.at1, Nil{}), F.cf(~F.at2, Nil{}), F.cf(~F.at3, Nil{}), F.cf(~F.big, Nil{}), F.cf(~F.any, Nil{}), F.zz(n1n), F.zz(n2n), F.zz(n3), cn2), (cc, (sg, (t1a, (t2a, (dl1a, (dl2a, (d3, (s1a, (lp1, (z1a, (s2a, (lp2, (z2a, (o3, (z3, (ck, ((A.le_refl(sg), (A.le_refl(sg), (A.le_refl(cc), (A.le_refl(t1a), (A.le_refl(t2a), T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.Plus{T.Times{30n, T.K{0n}}, T.Times{30n, T.V{0n}}}}, [], [F.sz(b3)], Unit{}, {==})))))), cn2))))))))))))))))))),
        kk1a, kk2a, rl, kdmd)

def keep1(f1: F.Fd, +t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +c1: Bool, +c2: Bool, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +order: +List<Nat>, +l1: Nat, +l2: Nat, +clock: Nat, +warm: Bool, +fo1: N.FO1(Nat.add(cc, sg), a, md, 1n+gp1, N.owe(False{}, gn1, gp1, c1, g1), Nat.add(rc, kd), Nil{}, n2, n3, f1), +lp1: F.LoPf(f1, lo1),
  +t2: Nat, +dl2: F.Dl, +s2: N.Sch30(Nat.add(cc, sg), s, 0n, 0n, t2, b2, dl2), +lf2: F.LoF(b2, dl2, lo2), +z2: F.Nz(b2, n2), +kk2: N.K30(md, 1n+gp2, rc, N.hold(l2, 1n+gp2, g2), t2), +w1: N.Low(Nat.add(M.ones(c1), l1), 1n+gp1, N.owe(False{}, gn1, gp1, c1, g1)), +w2: N.Low(Nat.add(M.ones(c2), l2), 1n+gp2, N.owe(False{}, gn2, gp2, c2, g2)), +d3: Nat, +o3: Out3(b3, d3, lo3, cc, 0n, 0n), +z3: F.Nz(b3, n3), +ck: K.Clk(t, cc, pr), +rl: K.Le(1n+rc, md), +wm: Warm(warm, sg), +h3: M.Yes(F.has3(ks)), +sup1: K.Le(Nat.mul(kd, 1n+gp1), Nat.mul(30n, Nat.mul(md, gn1))), +sup2: K.Le(Nat.mul(kd, 1n+gp2), Nat.mul(30n, Nat.mul(md, gn2))), +md1: K.Le(1n, md), +kdmd: K.Le(kd, md)) ->
    Post(t, kd, md, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, F.U{F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, False{}}, Q.mt1(f1, a, s, 0n, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, ks, K.gain_of(t), K.full_of(t), N.rb(c2), l2, B.tick_of(B.later(clock), warm), B.later(clock), False{})):
  match f1:
    case F.Fd{+lv1, +ct1, +b1n, +n1n, +todo1}:
      (+t1a, +w0) = fo1
      (+dl1a, +w1) = w0
      (+s1a, +y0) = w1
      (+kk1a, +y1) = y0
      (+q1a, +y2) = y1
      (+z1a, +cn1) = y2
      keep2(F.mfill(2n, U32.is_le(M.gap(), lo2), M.ones(c2), 1n, l2, b2, n2, todo1), t, kd, md, ks, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, a, s, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, order, l1, l2, clock, warm, lv1, b1n, n1n, t1a, dl1a,
        N.feed2(U32.is_le(M.gap(), lo2), Nat.add(cc, sg), s, t2, b2, dl2, lo2, n2, todo1, Nil{}, n1n, n3, md, gn2, gp2, c2, g2, rc, kd, l2, {==}, s2, lf2, kk2, z2, cn1, sup2, w2, md1,
          T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [rc, kd, md], (rl, (kdmd, Unit{})), {==})),
        F.lop_fill(2n, U32.is_le(M.gap(), lo2), M.ones(c2), 1n, l2, b2, n2, todo1, lo2, F.lop_of(b2, dl2, lo2, lf2)),
        s1a, kk1a, q1a, z1a, lp1, d3, o3, z3, ck, rl, wm, h3, sup1, sup2, md1, kdmd)

# One tick of the short machine keeps the invariant.
def keep(+t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +c1: Bool, +c2: Bool, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, u: F.U, +h3: M.Yes(F.has3(ks)), +sup1: K.Le(Nat.mul(kd, 1n+gp1), Nat.mul(30n, Nat.mul(md, gn1))), +sup2: K.Le(Nat.mul(kd, 1n+gp2), Nat.mul(30n, Nat.mul(md, gn2))), +md1: K.Le(1n, md), +kdmd: K.Le(kd, md), +w1: N.Low(Nat.add(M.ones(c1), l1_of(u)), 1n+gp1, N.owe(False{}, gn1, gp1, c1, g1)), +w2: N.Low(Nat.add(M.ones(c2), l2_of(u)), 1n+gp2, N.owe(False{}, gn2, gp2, c2, g2)), +inv: Inv(t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, u)) -> Post(t, kd, md, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u, Q.mtick(ks, K.gain_of(t), K.full_of(t), N.rb(c1), N.rb(c2), u)):
  match u:
    case F.U{z, +order, +l1, +l2, +clock, +warm, fault}:
      match z:
        case F.Z{+a, +s, m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}:
          match m:
            case 0n:
              match fault:
                case False{}:
                  (+t1, +v0) = inv
                  (+t2, +v1) = v0
                  (+dl1, +v2) = v1
                  (+dl2, +v3) = v2
                  (+d3, +v4) = v3
                  (+s1, +jr0) = v4
                  (+lf1, +jr1) = jr0
                  (+z1, +jr2) = jr1
                  (+kk1, +jr3) = jr2
                  (+s2, +jr4) = jr3
                  (+lf2, +jr5) = jr4
                  (+z2, +jr6) = jr5
                  (+kk2, +jr7) = jr6
                  (+o3, +jr8) = jr7
                  (+z3, +jr9) = jr8
                  (+ck, +jr10) = jr9
                  (+rl, +jr11) = jr10
                  (+wm, +cn) = jr11
                  keep1(F.mfill(1n, U32.is_le(M.gap(), lo1), M.ones(c1), 1n, l1, b1, n1, order), t, kd, md, ks, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, a, s, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6, order, l1, l2, clock, warm,
                    N.feed1(U32.is_le(M.gap(), lo1), Nat.add(cc, sg), a, t1, b1, dl1, lo1, n1, order, Nil{}, n2, n3, md, gn1, gp1, c1, g1, rc, kd, l1, {==}, s1, lf1, kk1, z1, cn, sup1, w1, md1,
                      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [rc, kd, md], (rl, (kdmd, Unit{})), {==})),
                    F.lop_fill(1n, U32.is_le(M.gap(), lo1), M.ones(c1), 1n, l1, b1, n1, order, lo1, F.lop_of(b1, dl1, lo1, lf1)),
                    t2, dl2, s2, lf2, z2, kk2, w1, w2, d3, o3, z3, ck, rl, wm, h3, sup1, sup2, md1, kdmd)
                case True{}:
                  Empty.absurd(Post(t, kd, md, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, F.U{F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, True{}}, Q.mtick(ks, K.gain_of(t), K.full_of(t), N.rb(c1), N.rb(c2), F.U{F.Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, True{}})), inv)
            case 1n+(+mm):
              Empty.absurd(Post(t, kd, md, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, F.U{F.Z{a, s, 1n+mm, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, fault}, Q.mtick(ks, K.gain_of(t), K.full_of(t), N.rb(c1), N.rb(c2), F.U{F.Z{a, s, 1n+mm, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, l2, clock, warm, fault})), inv)
