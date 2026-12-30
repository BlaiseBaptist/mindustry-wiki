import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FourRuns.bend as F
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ../Inventory.bend as I
import ./KilnClock.bend as K
import ./KilnLine.bend as N
import ./KilnRuns.bend as Q
import ./KilnTick.bend as T1
import ./Machine.bend as M
import ./Rate.bend as R
import ./Timing.bend as T

# The best print for one kiln, the 4x2 of 8 tiles and cost 131, keeps up at every
# rate up to the kiln's 2 metaglass a second, whatever pattern lead and sand come
# in, for every luck, and delivers under both timings (AnyUp of GenUp for the
# recipe metaglass). It never falls more than 4 items behind. Written by
# explore/metaglass/gen/gen_any.py after OneAny.bend.

# ---- For ever ----

# Between two ticks the outlet holds one item at most.
def o3_sz(b: F.Pos, +d3: Nat, +lo: U32, +cc: Nat, +o3: T1.Out3(b, d3, lo, cc, 0n, 0n)) -> K.Le(F.sz(b), 1n):
  match b:
    case F.P0{}:
      {==}
    case F.P1{p}:
      {==}
    case F.P2{+p, +q}:
      (+ip, +x0) = o3
      (+pp, +x1) = x0
      (+q0, +x2) = x1
      (+v1, +x3) = x2
      Empty.absurd(K.Le(2n, 1n), M.clash(v1))
    case F.P3{+p, +q, +r}:
      Empty.absurd(K.Le(3n, 1n), o3)

def inv_rl(u: F.U, +t: M.Timing, +md: Nat, +u1: Nat, +u2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +inv: T1.Inv(t, md, u1, u2, g1, g2, cc, sg, rc, u)) -> K.Le(1n+rc, md):
  match u:
    case F.U{z, +order, +l1, +l2, clock, +warm, fault}:
      match z:
        case F.Z{+a, +s, m, +pr, tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, n5, n6}:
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
                  rl
                case True{}:
                  Empty.absurd(K.Le(1n+rc, md), inv)
            case 1n+(+mm):
              Empty.absurd(K.Le(1n+rc, md), inv)

def inv_sz(u: F.U, +t: M.Timing, +md: Nat, +u1: Nat, +u2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +inv: T1.Inv(t, md, u1, u2, g1, g2, cc, sg, rc, u)) -> K.Le(F.usz(u), 1n):
  match u:
    case F.U{z, +order, +l1, +l2, clock, +warm, fault}:
      match z:
        case F.Z{+a, +s, m, +pr, tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, n5, n6}:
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
                  o3_sz(b3, d3, lo3, cc, o3)
                case True{}:
                  Empty.absurd(K.Le(F.sz(b3), 1n), inv)
            case 1n+(+mm):
              Empty.absurd(K.Le(F.sz(b3), 1n), inv)

# The start: 29 steps of the first craft left, an allowance of 60, feeds a full interval away.
def inv0(t: M.Timing, +md: Nat, +u1: Nat, +u2: Nat, +md1: K.Le(1n, md)) -> T1.Inv(t, md, u1, u2, 0n, 0n, 29n, 60n, 0n, F.u0()):
  (30n, (30n, (F.D0{}, (F.D0{}, (0n, (T.lin(T.Claim{T.Plus{T.K{89n}, T.K{30n}}, T.Plus{T.Plus{T.K{29n}, T.K{60n}}, T.Times{30n, T.Plus{T.Plus{T.K{0n}, T.K{0n}}, T.K{1n}}}}}, [], [], Unit{}, {==}), ({==}, ({==}, (T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.K{0n}}, T.Plus{T.Times{30n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.V{2n}}], [Nat.mul(md, u1), Nat.mul(md, 0n), Nat.mul(Nat.mul(md, u1), 30n)], (A.le_of_eq(Nat.mul(30n, Nat.mul(md, u1)), Nat.mul(Nat.mul(md, u1), 30n), A.mul_comm(30n, Nat.mul(md, u1))), Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.K{89n}, T.K{30n}}, T.Plus{T.Plus{T.K{29n}, T.K{60n}}, T.Times{30n, T.Plus{T.Plus{T.K{0n}, T.K{0n}}, T.K{1n}}}}}, [], [], Unit{}, {==}), ({==}, ({==}, (T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.K{0n}}, T.Plus{T.Times{30n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.Times{30n, T.V{0n}}, T.V{2n}}], [Nat.mul(md, u2), Nat.mul(md, 0n), Nat.mul(Nat.mul(md, u2), 30n)], (A.le_of_eq(Nat.mul(30n, Nat.mul(md, u2)), Nat.mul(Nat.mul(md, u2), 30n), A.mul_comm(30n, Nat.mul(md, u2))), Unit{}), {==}), (({==}, {==}), ({==}, (K.clk0(t), (md1, ({==}, F.cn_start()))))))))))))))))))

# What the inlets bring in a tick.
def b1_of(h: S.Haul) -> Bool:
  S.head_bool(S.brings_of(h))

def b2_of(h: S.Haul) -> Bool:
  S.head_bool(S.tail_bool(S.brings_of(h)))

# A tick of the short machine with these arrivals.
def tock(+t: M.Timing, +ks: +List<F.Which>, +h: S.Haul, +u: F.U) -> Q.Tk:
  Q.mtick(ks, K.gain_of(t), K.full_of(t), N.rb(b1_of(h)), N.rb(b2_of(h)), u)

# What a tick delivers.
def dv(k: Q.Tk) -> Nat:
  match k:
    case Q.Tk{+u, sold}:
      M.deliver(F.fault_of(u), sold)

# The metaglass in the ticks of w.
def sells(w: +List<S.Haul>, +t: M.Timing, +ks: +List<F.Which>, +u: F.U) -> Nat:
  match w:
    case Nil{}:
      0n
    case Con{+h, rest}:
      Nat.add(dv(tock(t, ks, h, u)), sells(rest, t, ks, Q.u_of(tock(t, ks, h, u))))

# Neither inlet ever owes a whole item.
def Owes(w: +List<S.Haul>, +t: M.Timing, +ks: +List<F.Which>, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +u: F.U) -> Data:
  match w:
    case Nil{}:
      Unit
    case Con{+h, rest}:
      M.Both(K.Le(N.owe(Nat.is_le(5n, T1.l1_of(Q.u_of(tock(t, ks, h, u)))), gn1, gp1, b1_of(h), g1), gp1), M.Both(K.Le(N.owe(Nat.is_le(5n, T1.l2_of(Q.u_of(tock(t, ks, h, u)))), gn2, gp2, b2_of(h), g2), gp2),
        Owes(rest, t, ks, gn1, gp1, gn2, gp2, N.owe(Nat.is_le(5n, T1.l1_of(Q.u_of(tock(t, ks, h, u)))), gn1, gp1, b1_of(h), g1), N.owe(Nat.is_le(5n, T1.l2_of(Q.u_of(tock(t, ks, h, u)))), gn2, gp2, b2_of(h), g2), Q.u_of(tock(t, ks, h, u)))))

# ---- What the count says about an inlet with nothing at hand ----

def l1_mt3(st: F.St, +lv1: Nat, +lv2: Nat, +now: Nat, +fault: Bool) -> {T1.l1_of(Q.u_of(Q.mt3(st, lv1, lv2, now, fault))) == lv1 : Nat}:
  match st:
    case F.St{z, done, todo, sold, lost}:
      {==}

def l2_mt3(st: F.St, +lv1: Nat, +lv2: Nat, +now: Nat, +fault: Bool) -> {T1.l2_of(Q.u_of(Q.mt3(st, lv1, lv2, now, fault))) == lv2 : Nat}:
  match st:
    case F.St{z, done, todo, sold, lost}:
      {==}

def l1_mt2(f2: F.Fd, +lv1: Nat, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +b1: F.Pos, +lo1: U32, +n1: Nat, +lo2: U32, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +ks: +List<F.Which>, +g: U32, +fu: U32, +t: B.Tick, +now: Nat, +fault: Bool) ->
    {T1.l1_of(Q.u_of(Q.mt2(f2, lv1, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, ks, g, fu, t, now, fault))) == lv1 : Nat}:
  match f2:
    case F.Fd{+level, +count, +b2, +n2, +todo}:
      l1_mt3(Q.mrun(32n, ks, g, fu, t, F.St{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}}), lv1, level, now, fault)

def l2_mt1(f1: F.Fd, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, +lo1: U32, +b2: F.Pos, +lo2: U32, +n2: Nat, +b3: F.Pos, +lo3: U32, +n3: Nat, +n5: Nat, +n6: Nat, +ks: +List<F.Which>, +g: U32, +fu: U32, +t: B.Tick, +now: Nat, +fault: Bool) ->
    {T1.l2_of(Q.u_of(Q.mt1(f1, a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, ks, g, fu, N.rb(False{}), 0n, t, now, fault))) == 0n : Nat}:
  match f1:
    case F.Fd{+level, +count, +b1, +n1, +todo}:
      l2_mt3(Q.mrun(32n, ks, g, fu, t, F.St{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, Nil{}, todo, 0n, False{}}), level, 0n, now, fault)

def low1(came: Bool, u: F.U, +ks: +List<F.Which>, +g: U32, +fu: U32, +r2: R.Rate, +gn: Nat, +gp: Nat, +g1: Nat,
  +ow: K.Le(N.owe(Nat.is_le(5n, T1.l1_of(Q.u_of(Q.mtick(ks, g, fu, N.rb(came), r2, u)))), gn, gp, came, g1), gp)) -> N.Low(Nat.add(M.ones(came), T1.l1_of(u)), 1n+gp, N.owe(False{}, gn, gp, came, g1)):
  match came:
    case True{}:
      Unit{}
    case False{}:
      match u:
        case F.U{F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}, +order, l1, +l2, +clock, +warm, +fault}:
          match l1:
            case 1n+l:
              Unit{}
            case 0n:
              +e = {l1_mt2(F.mfill(2n, U32.is_le(M.gap(), lo2), R.num(r2), R.den(r2), l2, b2, n2, order), 0n, a, s, m, pr, tn, b1, lo1, n1, lo2, b3, lo3, n3, n5, n6, ks, g, fu, B.tick_of(B.later(clock), warm), B.later(clock), fault) :
                {T1.l1_of(Q.u_of(Q.mtick(ks, g, fu, N.rb(False{}), r2, F.U{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, 0n, l2, clock, warm, fault}))) == 0n : Nat}}
              (%e : K.Le(N.owe(Nat.is_le(5n, _), gn, gp, False{}, g1), gp); ow)

def low2(came: Bool, u: F.U, +ks: +List<F.Which>, +g: U32, +fu: U32, +r1: R.Rate, +gn: Nat, +gp: Nat, +g2: Nat,
  +ow: K.Le(N.owe(Nat.is_le(5n, T1.l2_of(Q.u_of(Q.mtick(ks, g, fu, r1, N.rb(came), u)))), gn, gp, came, g2), gp)) -> N.Low(Nat.add(M.ones(came), T1.l2_of(u)), 1n+gp, N.owe(False{}, gn, gp, came, g2)):
  match came:
    case True{}:
      Unit{}
    case False{}:
      match u:
        case F.U{F.Z{+a, +s, +m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}, +order, +l1, l2, +clock, +warm, +fault}:
          match l2:
            case 1n+l:
              Unit{}
            case 0n:
              +e = {l2_mt1(F.mfill(1n, U32.is_le(M.gap(), lo1), R.num(r1), R.den(r1), l1, b1, n1, order), a, s, m, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, ks, g, fu, B.tick_of(B.later(clock), warm), B.later(clock), fault) :
                {T1.l2_of(Q.u_of(Q.mtick(ks, g, fu, r1, N.rb(False{}), F.U{F.Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}, order, l1, 0n, clock, warm, fault}))) == 0n : Nat}}
              (%e : K.Le(N.owe(Nat.is_le(5n, _), gn, gp, False{}, g2), gp); ow)

# ---- From tick to tick ----

# Post without opening the tick's result.
def Next(+t: M.Timing, +kd: Nat, +md: Nat, +c1: Bool, +c2: Bool, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: F.U, +k: Q.Tk) -> Data:
  Sigma<&2, &2, Nat, cc2 => Sigma<&2, &2, Nat, sg2 => Sigma<&2, &2, Nat, rc2 => M.Both(T1.Inv(t, md, 1n+gp1, 1n+gp2, N.owe(Nat.is_le(5n, T1.l1_of(Q.u_of(k))), gn1, gp1, c1, g1), N.owe(Nat.is_le(5n, T1.l2_of(Q.u_of(k))), gn2, gp2, c2, g2), cc2, sg2, rc2, Q.u_of(k)),
    T1.Paid(kd, md, rc, rc2, Nat.mul(30n, F.usz(u)), Nat.add(sg2, cc2), Nat.mul(30n, dv(k)), Nat.mul(30n, F.usz(Q.u_of(k))), Nat.add(sg, cc)))>>>

def next_of(k: Q.Tk, +t: M.Timing, +kd: Nat, +md: Nat, +c1: Bool, +c2: Bool, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: F.U,
  +post: T1.Post(t, kd, md, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u, k)) -> Next(t, kd, md, c1, c2, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u, k):
  match k:
    case Q.Tk{+v, +sold}:
      post

def goes(+t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +h: S.Haul, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: F.U, +h3: M.Yes(F.has3(ks)), +sup1: K.Le(Nat.mul(kd, 1n+gp1), Nat.mul(30n, Nat.mul(md, gn1))), +sup2: K.Le(Nat.mul(kd, 1n+gp2), Nat.mul(30n, Nat.mul(md, gn2))), +md1: K.Le(1n, md), +kdmd: K.Le(kd, md),
  +w1: K.Le(N.owe(Nat.is_le(5n, T1.l1_of(Q.u_of(tock(t, ks, h, u)))), gn1, gp1, b1_of(h), g1), gp1), +w2: K.Le(N.owe(Nat.is_le(5n, T1.l2_of(Q.u_of(tock(t, ks, h, u)))), gn2, gp2, b2_of(h), g2), gp2), +inv: T1.Inv(t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, u)) -> Next(t, kd, md, b1_of(h), b2_of(h), gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u, tock(t, ks, h, u)):
  next_of(tock(t, ks, h, u), t, kd, md, b1_of(h), b2_of(h), gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u,
    T1.keep(t, kd, md, ks, b1_of(h), b2_of(h), gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u, h3, sup1, sup2, md1, kdmd,
      low1(b1_of(h), u, ks, K.gain_of(t), K.full_of(t), N.rb(b2_of(h)), gn1, gp1, g1, w1), low2(b2_of(h), u, ks, K.gain_of(t), K.full_of(t), N.rb(b1_of(h)), gn2, gp2, g2, w2), inv))

def Step(w: +List<S.Haul>, +t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: F.U) -> Data:
  match w:
    case Nil{}:
      Unit
    case Con{+h, rest}:
      Next(t, kd, md, b1_of(h), b2_of(h), gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u, tock(t, ks, h, u))

def step_of_w(w: +List<S.Haul>, +t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: F.U, +h3: M.Yes(F.has3(ks)), +sup1: K.Le(Nat.mul(kd, 1n+gp1), Nat.mul(30n, Nat.mul(md, gn1))), +sup2: K.Le(Nat.mul(kd, 1n+gp2), Nat.mul(30n, Nat.mul(md, gn2))), +md1: K.Le(1n, md), +kdmd: K.Le(kd, md),
  +inv: T1.Inv(t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, u), +ow: Owes(w, t, ks, gn1, gp1, gn2, gp2, g1, g2, u)) -> Step(w, t, kd, md, ks, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u):
  match w:
    case Nil{}:
      Unit{}
    case Con{+h, +rest}:
      (+w1, +ow1) = ow
      (+w2, +ow2) = ow1
      goes(t, kd, md, ks, h, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u, h3, sup1, sup2, md1, kdmd, w1, w2, inv)

def two_mul(+md: Nat, +x: Nat, +y: Nat) -> K.Le(Nat.add(Nat.mul(md, Nat.mul(30n, x)), Nat.mul(md, Nat.mul(30n, y))), Nat.mul(md, Nat.mul(30n, Nat.add(x, y)))):
  A.le_trans(Nat.add(Nat.mul(md, Nat.mul(30n, x)), Nat.mul(md, Nat.mul(30n, y))), Nat.mul(md, Nat.add(Nat.mul(30n, x), Nat.mul(30n, y))), Nat.mul(md, Nat.mul(30n, Nat.add(x, y))),
    A.le_of_eq(Nat.add(Nat.mul(md, Nat.mul(30n, x)), Nat.mul(md, Nat.mul(30n, y))), Nat.mul(md, Nat.add(Nat.mul(30n, x), Nat.mul(30n, y))), Equal.sym(Nat, Nat.mul(md, Nat.add(Nat.mul(30n, x), Nat.mul(30n, y))), Nat.add(Nat.mul(md, Nat.mul(30n, x)), Nat.mul(md, Nat.mul(30n, y))), A.mul_add(md, Nat.mul(30n, x), Nat.mul(30n, y)))),
    A.mul_le_mul_l(md, Nat.add(Nat.mul(30n, x), Nat.mul(30n, y)), Nat.mul(30n, Nat.add(x, y)), T.lin(T.Claim{T.Plus{T.Times{30n, T.V{0n}}, T.Times{30n, T.V{1n}}}, T.Times{30n, T.Plus{T.V{0n}, T.V{1n}}}}, [], [x, y], Unit{}, {==})))

# What is delivered falls behind the demand by no more than the allowance, the craft in progress and the item on
# the outlet, whatever comes. The same for both timings.
def beh(w: +List<S.Haul>, +t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +cc: Nat, +sg: Nat, +rc: Nat, +u: F.U, +h3: M.Yes(F.has3(ks)), +sup1: K.Le(Nat.mul(kd, 1n+gp1), Nat.mul(30n, Nat.mul(md, gn1))), +sup2: K.Le(Nat.mul(kd, 1n+gp2), Nat.mul(30n, Nat.mul(md, gn2))), +md1: K.Le(1n, md), +kdmd: K.Le(kd, md),
  +inv: T1.Inv(t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, u), +ow: Owes(w, t, ks, gn1, gp1, gn2, gp2, g1, g2, u), +st: Step(w, t, kd, md, ks, gn1, gp1, gn2, gp2, g1, g2, cc, sg, rc, u)) ->
    K.Le(Nat.add(Nat.add(Nat.mul(kd, S.ticks(w)), rc), Nat.mul(md, Nat.mul(30n, F.usz(u)))), Nat.add(Nat.add(Nat.mul(md, Nat.mul(30n, sells(w, t, ks, u))), Nat.mul(md, Nat.add(sg, cc))), Nat.mul(31n, md))):
  match w:
    case Nil{}:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Times{31n, T.V{5n}}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, T.Plus{T.V{5n}, T.V{6n}}}, T.Claim{T.V{6n}, T.Times{30n, T.V{5n}}}], [Nat.mul(kd, 0n), rc, Nat.mul(md, Nat.mul(30n, F.usz(u))), Nat.mul(md, Nat.mul(30n, 0n)), Nat.mul(md, Nat.add(sg, cc)), md, Nat.mul(md, 30n)], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{1n}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{3n}}, T.Claim{T.V{2n}, T.V{4n}}], [Nat.mul(kd, 0n), rc, Nat.mul(md, Nat.mul(30n, F.usz(u))), md, Nat.mul(md, 30n)], (A.le_of_eq(Nat.mul(kd, 0n), 0n, A.mul_zero(kd)), (inv_rl(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (A.mul_le_mul_l(md, Nat.mul(30n, F.usz(u)), 30n, T.lin(T.Claim{T.Times{30n, T.V{0n}}, T.K{30n}}, [T.Claim{T.Times{29n, T.V{0n}}, T.K{29n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{29n, T.V{0n}}, T.K{29n}}, [T.Claim{T.Times{27n, T.V{0n}}, T.K{27n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{27n, T.V{0n}}, T.K{27n}}, [T.Claim{T.Times{25n, T.V{0n}}, T.K{25n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{25n, T.V{0n}}, T.K{25n}}, [T.Claim{T.Times{23n, T.V{0n}}, T.K{23n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{23n, T.V{0n}}, T.K{23n}}, [T.Claim{T.Times{21n, T.V{0n}}, T.K{21n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{21n, T.V{0n}}, T.K{21n}}, [T.Claim{T.Times{19n, T.V{0n}}, T.K{19n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{19n, T.V{0n}}, T.K{19n}}, [T.Claim{T.Times{17n, T.V{0n}}, T.K{17n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{17n, T.V{0n}}, T.K{17n}}, [T.Claim{T.Times{15n, T.V{0n}}, T.K{15n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{15n, T.V{0n}}, T.K{15n}}, [T.Claim{T.Times{13n, T.V{0n}}, T.K{13n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{13n, T.V{0n}}, T.K{13n}}, [T.Claim{T.Times{11n, T.V{0n}}, T.K{11n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{11n, T.V{0n}}, T.K{11n}}, [T.Claim{T.Times{9n, T.V{0n}}, T.K{9n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{9n, T.V{0n}}, T.K{9n}}, [T.Claim{T.Times{7n, T.V{0n}}, T.K{7n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{7n, T.V{0n}}, T.K{7n}}, [T.Claim{T.Times{5n, T.V{0n}}, T.K{5n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.K{5n}}, [T.Claim{T.Times{3n, T.V{0n}}, T.K{3n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.K{3n}}, [T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{0n}, T.K{1n}}], [F.usz(u)], (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : K.Le(Nat.mul(3n, F.usz(u)), 3n)}, (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : K.Le(Nat.mul(5n, F.usz(u)), 5n)}, (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : K.Le(Nat.mul(7n, F.usz(u)), 7n)}, (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : K.Le(Nat.mul(9n, F.usz(u)), 9n)}, (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : K.Le(Nat.mul(11n, F.usz(u)), 11n)}, (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : K.Le(Nat.mul(13n, F.usz(u)), 13n)}, (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : K.Le(Nat.mul(15n, F.usz(u)), 15n)}, (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : K.Le(Nat.mul(17n, F.usz(u)), 17n)}, (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : K.Le(Nat.mul(19n, F.usz(u)), 19n)}, (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : K.Le(Nat.mul(21n, F.usz(u)), 21n)}, (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : K.Le(Nat.mul(23n, F.usz(u)), 23n)}, (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : K.Le(Nat.mul(25n, F.usz(u)), 25n)}, (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : K.Le(Nat.mul(27n, F.usz(u)), 27n)}, (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{}))), {==}) : K.Le(Nat.mul(29n, F.usz(u)), 29n)}, (inv_sz(u, t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, inv), Unit{})), {==})), Unit{}))), {==}) : K.Le(Nat.add(Nat.add(Nat.add(Nat.mul(kd, 0n), rc), Nat.mul(md, Nat.mul(30n, F.usz(u)))), 1n), Nat.add(md, Nat.mul(md, 30n)))}, (A.le_of_eq(Nat.mul(md, 30n), Nat.mul(30n, md), A.mul_comm(md, 30n)), Unit{})), {==})
    case Con{+h, +rest}:
      (+w1, +ow1) = ow
      (+w2, +ow2) = ow1
      (+cc2, +x0) = st
      (+sg2, +x1) = x0
      (+rc2, +x2) = x1
      (+inv2, +acc) = x2
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Times{31n, T.V{5n}}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{6n}}, T.V{7n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{8n}}, T.V{9n}}, T.V{10n}}}, T.Claim{T.Plus{T.Plus{T.V{8n}, T.V{10n}}, T.V{9n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Times{31n, T.V{5n}}}}], [Nat.mul(kd, 1n+S.ticks(rest)), rc, Nat.mul(md, Nat.mul(30n, F.usz(u))), Nat.mul(md, Nat.mul(30n, Nat.add(dv(tock(t, ks, h, u)), sells(rest, t, ks, Q.u_of(tock(t, ks, h, u)))))), Nat.mul(md, Nat.add(sg, cc)), md, Nat.mul(md, Nat.mul(30n, sells(rest, t, ks, Q.u_of(tock(t, ks, h, u))))), Nat.mul(md, Nat.add(sg2, cc2)), Nat.mul(kd, S.ticks(rest)), Nat.mul(md, Nat.mul(30n, F.usz(Q.u_of(tock(t, ks, h, u))))), rc2], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{5n}, T.V{6n}}, T.V{7n}}, T.V{8n}}, T.V{9n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{10n}, T.V{7n}}}, T.Claim{T.Plus{T.V{11n}, T.V{3n}}, T.V{5n}}, T.Claim{T.Plus{T.Plus{T.V{10n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Plus{T.Plus{T.V{11n}, T.Plus{T.V{8n}, T.V{6n}}}, T.V{9n}}}], [Nat.mul(kd, 1n+S.ticks(rest)), rc, Nat.mul(md, Nat.mul(30n, F.usz(u))), Nat.mul(md, Nat.mul(30n, sells(rest, t, ks, Q.u_of(tock(t, ks, h, u))))), Nat.mul(md, Nat.add(sg2, cc2)), Nat.mul(md, Nat.mul(30n, Nat.add(dv(tock(t, ks, h, u)), sells(rest, t, ks, Q.u_of(tock(t, ks, h, u)))))), Nat.mul(md, Nat.add(sg, cc)), Nat.mul(kd, S.ticks(rest)), Nat.mul(md, Nat.mul(30n, F.usz(Q.u_of(tock(t, ks, h, u))))), rc2, kd, Nat.mul(md, Nat.mul(30n, dv(tock(t, ks, h, u))))], (A.le_of_eq(Nat.mul(kd, 1n+S.ticks(rest)), Nat.add(kd, Nat.mul(kd, S.ticks(rest))), A.mul_succ(kd, S.ticks(rest))), (two_mul(md, dv(tock(t, ks, h, u)), sells(rest, t, ks, Q.u_of(tock(t, ks, h, u)))), (acc, Unit{}))), {==}) : K.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(kd, 1n+S.ticks(rest)), rc), Nat.mul(md, Nat.mul(30n, F.usz(u)))), Nat.mul(md, Nat.mul(30n, sells(rest, t, ks, Q.u_of(tock(t, ks, h, u)))))), Nat.mul(md, Nat.add(sg2, cc2))), Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(md, Nat.mul(30n, Nat.add(dv(tock(t, ks, h, u)), sells(rest, t, ks, Q.u_of(tock(t, ks, h, u)))))), Nat.mul(md, Nat.add(sg, cc))), Nat.mul(kd, S.ticks(rest))), Nat.mul(md, Nat.mul(30n, F.usz(Q.u_of(tock(t, ks, h, u)))))), rc2))}, (beh(rest, t, kd, md, ks, gn1, gp1, gn2, gp2, N.owe(Nat.is_le(5n, T1.l1_of(Q.u_of(tock(t, ks, h, u)))), gn1, gp1, b1_of(h), g1), N.owe(Nat.is_le(5n, T1.l2_of(Q.u_of(tock(t, ks, h, u)))), gn2, gp2, b2_of(h), g2), cc2, sg2, rc2, Q.u_of(tock(t, ks, h, u)), h3, sup1, sup2, md1, kdmd, inv2, ow2, step_of_w(rest, t, kd, md, ks, gn1, gp1, gn2, gp2, N.owe(Nat.is_le(5n, T1.l1_of(Q.u_of(tock(t, ks, h, u)))), gn1, gp1, b1_of(h), g1), N.owe(Nat.is_le(5n, T1.l2_of(Q.u_of(tock(t, ks, h, u)))), gn2, gp2, b2_of(h), g2), cc2, sg2, rc2, Q.u_of(tock(t, ks, h, u)), h3, sup1, sup2, md1, kdmd, inv2, ow2)), Unit{})), {==})

# ---- The model and the short machine, with arrivals ----

def plant_of(+g: U32, +fu: U32, +ks: +List<F.Which>, +q1: R.Rate, +q2: R.Rate) -> G.Plant:
  G.Plant{Q.parts(g, fu, F.ways(ks)), Q.feeds2(q1, q2), 0n}

def run_of(+t: M.Timing, +ks: +List<F.Which>, +h: S.Haul, +u: F.U) -> F.Run:
  F.Run{F.Env{ks, K.gain_of(t), K.full_of(t), N.rb(b1_of(h)), N.rb(b2_of(h))}, u}

def after_eq(+t: M.Timing, +ks: +List<F.Which>, +q1: R.Rate, +q2: R.Rate, +h: S.Haul, +u: F.U) ->
    {L.after(plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), h, Q.state(u)) == Q.state(Q.u_of(tock(t, ks, h, u))) : G.State}:
  %Equal.sym(G.Live, G.step(Q.emb(run_of(t, ks, h, u))), Q.emb(Q.mstep(run_of(t, ks, h, u))), Q.step_eq(run_of(t, ks, h, u))) : {L.live_state(_) == Q.state(Q.u_of(tock(t, ks, h, u))) : G.State}
  {==}

# What the model reports for a tick is what the short machine delivers.
def sil_tk(k: Q.Tk) -> {G.report_of(Q.after_of(k)) == dv(k) : Nat}:
  match k:
    case Q.Tk{u, sold}:
      {==}

def sil_eq(+ks: +List<F.Which>, +g: U32, +fu: U32, +r1: R.Rate, +r2: R.Rate, +u: F.U) -> {G.report(Q.emb(F.Run{F.Env{ks, g, fu, r1, r2}, u})) == dv(Q.mtick(ks, g, fu, r1, r2, u)) : Nat}:
  %Equal.sym(G.After, G.tick(G.Plant{Q.parts(g, fu, F.ways(ks)), Q.feeds2(r1, r2), 0n}, Q.state(u)), Q.after_of(Q.mtick(ks, g, fu, r1, r2, u)), Q.tick_eq(u, ks, g, fu, r1, r2)) :
    {G.report_of(_) == dv(Q.mtick(ks, g, fu, r1, r2, u)) : Nat}
  sil_tk(Q.mtick(ks, g, fu, r1, r2, u))

def gain_sil(w: +List<S.Haul>, +t: M.Timing, +ks: +List<F.Which>, +q1: R.Rate, +q2: R.Rate, +u: F.U) ->
    {L.gained(~G.report, w, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(u)) == sells(w, t, ks, u) : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{+h, +rest}:
      %Equal.sym(G.State, L.after(plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), h, Q.state(u)), Q.state(Q.u_of(tock(t, ks, h, u))), after_eq(t, ks, q1, q2, h, u)) :
        {Nat.add(G.report(Q.emb(run_of(t, ks, h, u))), L.gained(~G.report, rest, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), _)) == sells(Con{h, rest}, t, ks, u) : Nat}
      %Equal.sym(Nat, L.gained(~G.report, rest, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(Q.u_of(tock(t, ks, h, u)))), sells(rest, t, ks, Q.u_of(tock(t, ks, h, u))), gain_sil(rest, t, ks, q1, q2, Q.u_of(tock(t, ks, h, u)))) :
        {Nat.add(G.report(Q.emb(run_of(t, ks, h, u))), _) == sells(Con{h, rest}, t, ks, u) : Nat}
      %Equal.sym(Nat, G.report(Q.emb(run_of(t, ks, h, u))), dv(tock(t, ks, h, u)), sil_eq(ks, K.gain_of(t), K.full_of(t), N.rb(b1_of(h)), N.rb(b2_of(h)), u)) :
        {Nat.add(_, sells(rest, t, ks, Q.u_of(tock(t, ks, h, u)))) == sells(Con{h, rest}, t, ks, u) : Nat}
      {==}

# ---- The guarantee on the short machine ----

def look1(h: S.Haul, v: F.U) -> {L.look(0n, h, Q.state(v)) == S.Seen{b1_of(h), Nat.is_le(5n, T1.l1_of(v))} : S.Seen}:
  match h:
    case S.Haul{bs}:
      match bs:
        case Nil{}:
          match v:
            case F.U{z, order, l1, l2, clock, warm, fault}:
              {==}
        case Con{b, r}:
          match v:
            case F.U{z, order, l1, l2, clock, warm, fault}:
              {==}

def look2(h: S.Haul, v: F.U) -> {L.look(1n, h, Q.state(v)) == S.Seen{b2_of(h), Nat.is_le(5n, T1.l2_of(v))} : S.Seen}:
  match h:
    case S.Haul{bs}:
      match bs:
        case Nil{}:
          match v:
            case F.U{z, order, l1, l2, clock, warm, fault}:
              {==}
        case Con{b, Nil{}}:
          match v:
            case F.U{z, order, l1, l2, clock, warm, fault}:
              {==}
        case Con{b, Con{b2, r}}:
          match v:
            case F.U{z, order, l1, l2, clock, warm, fault}:
              {==}

def log1(+t: M.Timing, +ks: +List<F.Which>, +q1: R.Rate, +q2: R.Rate, +h: S.Haul, +rest: +List<S.Haul>, +u: F.U) ->
    {L.seen(Con{h, rest}, 0n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(u)) == S.Seen{b1_of(h), Nat.is_le(5n, T1.l1_of(Q.u_of(tock(t, ks, h, u))))} <> L.seen(rest, 0n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(Q.u_of(tock(t, ks, h, u)))) : +List<S.Seen>}:
  %Equal.sym(G.State, L.after(plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), h, Q.state(u)), Q.state(Q.u_of(tock(t, ks, h, u))), after_eq(t, ks, q1, q2, h, u)) :
    {L.look(0n, h, _) <> L.seen(rest, 0n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), _) == S.Seen{b1_of(h), Nat.is_le(5n, T1.l1_of(Q.u_of(tock(t, ks, h, u))))} <> L.seen(rest, 0n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(Q.u_of(tock(t, ks, h, u)))) : +List<S.Seen>}
  %Equal.sym(S.Seen, L.look(0n, h, Q.state(Q.u_of(tock(t, ks, h, u)))), S.Seen{b1_of(h), Nat.is_le(5n, T1.l1_of(Q.u_of(tock(t, ks, h, u))))}, look1(h, Q.u_of(tock(t, ks, h, u)))) :
    {_ <> L.seen(rest, 0n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(Q.u_of(tock(t, ks, h, u)))) == S.Seen{b1_of(h), Nat.is_le(5n, T1.l1_of(Q.u_of(tock(t, ks, h, u))))} <> L.seen(rest, 0n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(Q.u_of(tock(t, ks, h, u)))) : +List<S.Seen>}
  {==}

def log2(+t: M.Timing, +ks: +List<F.Which>, +q1: R.Rate, +q2: R.Rate, +h: S.Haul, +rest: +List<S.Haul>, +u: F.U) ->
    {L.seen(Con{h, rest}, 1n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(u)) == S.Seen{b2_of(h), Nat.is_le(5n, T1.l2_of(Q.u_of(tock(t, ks, h, u))))} <> L.seen(rest, 1n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(Q.u_of(tock(t, ks, h, u)))) : +List<S.Seen>}:
  %Equal.sym(G.State, L.after(plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), h, Q.state(u)), Q.state(Q.u_of(tock(t, ks, h, u))), after_eq(t, ks, q1, q2, h, u)) :
    {L.look(1n, h, _) <> L.seen(rest, 1n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), _) == S.Seen{b2_of(h), Nat.is_le(5n, T1.l2_of(Q.u_of(tock(t, ks, h, u))))} <> L.seen(rest, 1n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(Q.u_of(tock(t, ks, h, u)))) : +List<S.Seen>}
  %Equal.sym(S.Seen, L.look(1n, h, Q.state(Q.u_of(tock(t, ks, h, u)))), S.Seen{b2_of(h), Nat.is_le(5n, T1.l2_of(Q.u_of(tock(t, ks, h, u))))}, look2(h, Q.u_of(tock(t, ks, h, u)))) :
    {_ <> L.seen(rest, 1n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(Q.u_of(tock(t, ks, h, u)))) == S.Seen{b2_of(h), Nat.is_le(5n, T1.l2_of(Q.u_of(tock(t, ks, h, u))))} <> L.seen(rest, 1n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(Q.u_of(tock(t, ks, h, u)))) : +List<S.Seen>}
  {==}

def owes_of(w: +List<S.Haul>, +t: M.Timing, +ks: +List<F.Which>, +q1: R.Rate, +q2: R.Rate, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +g1: Nat, +g2: Nat, +u: F.U,
  +e1: M.Yes(S.settles(L.seen(w, 0n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(u)), R.Rate{gn1, gp1}, g1)), +e2: M.Yes(S.settles(L.seen(w, 1n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(u)), R.Rate{gn2, gp2}, g2))) ->
    Owes(w, t, ks, gn1, gp1, gn2, gp2, g1, g2, u):
  match w:
    case Nil{}:
      Unit{}
    case Con{+h, +rest}:
      +d1 = {(%log1(t, ks, q1, q2, h, rest, u) : M.Yes(S.settles(_, R.Rate{gn1, gp1}, g1)); e1) : M.Yes(Nat.is_le(N.owe(Nat.is_le(5n, T1.l1_of(Q.u_of(tock(t, ks, h, u)))), gn1, gp1, b1_of(h), g1), gp1) && S.settles(L.seen(rest, 0n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(Q.u_of(tock(t, ks, h, u)))), R.Rate{gn1, gp1}, N.owe(Nat.is_le(5n, T1.l1_of(Q.u_of(tock(t, ks, h, u)))), gn1, gp1, b1_of(h), g1)))}
      +d2 = {(%log2(t, ks, q1, q2, h, rest, u) : M.Yes(S.settles(_, R.Rate{gn2, gp2}, g2)); e2) : M.Yes(Nat.is_le(N.owe(Nat.is_le(5n, T1.l2_of(Q.u_of(tock(t, ks, h, u)))), gn2, gp2, b2_of(h), g2), gp2) && S.settles(L.seen(rest, 1n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(Q.u_of(tock(t, ks, h, u)))), R.Rate{gn2, gp2}, N.owe(Nat.is_le(5n, T1.l2_of(Q.u_of(tock(t, ks, h, u)))), gn2, gp2, b2_of(h), g2)))}
      (M.left(Nat.is_le(N.owe(Nat.is_le(5n, T1.l1_of(Q.u_of(tock(t, ks, h, u)))), gn1, gp1, b1_of(h), g1), gp1), S.settles(L.seen(rest, 0n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(Q.u_of(tock(t, ks, h, u)))), R.Rate{gn1, gp1}, N.owe(Nat.is_le(5n, T1.l1_of(Q.u_of(tock(t, ks, h, u)))), gn1, gp1, b1_of(h), g1)), d1),
        (M.left(Nat.is_le(N.owe(Nat.is_le(5n, T1.l2_of(Q.u_of(tock(t, ks, h, u)))), gn2, gp2, b2_of(h), g2), gp2), S.settles(L.seen(rest, 1n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(Q.u_of(tock(t, ks, h, u)))), R.Rate{gn2, gp2}, N.owe(Nat.is_le(5n, T1.l2_of(Q.u_of(tock(t, ks, h, u)))), gn2, gp2, b2_of(h), g2)), d2),
          owes_of(rest, t, ks, q1, q2, gn1, gp1, gn2, gp2, N.owe(Nat.is_le(5n, T1.l1_of(Q.u_of(tock(t, ks, h, u)))), gn1, gp1, b1_of(h), g1), N.owe(Nat.is_le(5n, T1.l2_of(Q.u_of(tock(t, ks, h, u)))), gn2, gp2, b2_of(h), g2), Q.u_of(tock(t, ks, h, u)),
            M.right(Nat.is_le(N.owe(Nat.is_le(5n, T1.l1_of(Q.u_of(tock(t, ks, h, u)))), gn1, gp1, b1_of(h), g1), gp1), S.settles(L.seen(rest, 0n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(Q.u_of(tock(t, ks, h, u)))), R.Rate{gn1, gp1}, N.owe(Nat.is_le(5n, T1.l1_of(Q.u_of(tock(t, ks, h, u)))), gn1, gp1, b1_of(h), g1)), d1),
            M.right(Nat.is_le(N.owe(Nat.is_le(5n, T1.l2_of(Q.u_of(tock(t, ks, h, u)))), gn2, gp2, b2_of(h), g2), gp2), S.settles(L.seen(rest, 1n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(Q.u_of(tock(t, ks, h, u)))), R.Rate{gn2, gp2}, N.owe(Nat.is_le(5n, T1.l2_of(Q.u_of(tock(t, ks, h, u)))), gn2, gp2, b2_of(h), g2)), d2))))

# Fair can be used once only, so the two counts are read off it by cases.
def both_settle(a: Bool, b: Bool, +r1: R.Rate, +r2: R.Rate, +w: +List<S.Haul>, +m: G.Plant, +s: G.State,
  +e1: {S.settles(L.seen(w, 0n, m, s), r1, 0n) == a : Bool}, +e2: {S.settles(L.seen(w, 1n, m, s), r2, 0n) == b : Bool}, fair: L.Fair([r1, r2], w, m, s)) -> M.Both(M.Yes(a), M.Yes(b)):
  match a:
    case False{}:
      Empty.absurd(M.Both(M.Yes(False{}), M.Yes(b)), S.broke_never(r1, L.seen(w, 0n, m, s), e1, fair(0n)))
    case True{}:
      match b:
        case False{}:
          Empty.absurd(M.Both(M.Yes(True{}), M.Yes(False{})), S.broke_never(r2, L.seen(w, 1n, m, s), e2, fair(1n)))
        case True{}:
          ({==}, {==})

def owes_fair(+w: +List<S.Haul>, +t: M.Timing, +ks: +List<F.Which>, +q1: R.Rate, +q2: R.Rate, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +u: F.U, fair: L.Fair([R.Rate{gn1, gp1}, R.Rate{gn2, gp2}], w, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(u))) ->
    Owes(w, t, ks, gn1, gp1, gn2, gp2, 0n, 0n, u):
  +e = {both_settle(S.settles(L.seen(w, 0n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(u)), R.Rate{gn1, gp1}, 0n), S.settles(L.seen(w, 1n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(u)), R.Rate{gn2, gp2}, 0n), R.Rate{gn1, gp1}, R.Rate{gn2, gp2}, w, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(u), {==}, {==}, fair) : M.Both(M.Yes(S.settles(L.seen(w, 0n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(u)), R.Rate{gn1, gp1}, 0n)), M.Yes(S.settles(L.seen(w, 1n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(u)), R.Rate{gn2, gp2}, 0n)))}
  owes_of(w, t, ks, q1, q2, gn1, gp1, gn2, gp2, 0n, 0n, u, T.first(M.Yes(S.settles(L.seen(w, 0n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(u)), R.Rate{gn1, gp1}, 0n)), M.Yes(S.settles(L.seen(w, 1n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(u)), R.Rate{gn2, gp2}, 0n)), e), T.second(M.Yes(S.settles(L.seen(w, 0n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(u)), R.Rate{gn1, gp1}, 0n)), M.Yes(S.settles(L.seen(w, 1n, plant_of(K.gain_of(t), K.full_of(t), ks, q1, q2), Q.state(u)), R.Rate{gn2, gp2}, 0n)), e))

# ---- From the start of the print ----

def beh0(+w: +List<S.Haul>, +t: M.Timing, +kd: Nat, +md: Nat, +ks: +List<F.Which>, +gn1: Nat, +gp1: Nat, +gn2: Nat, +gp2: Nat, +h3: M.Yes(F.has3(ks)), +sup1: K.Le(Nat.mul(kd, 1n+gp1), Nat.mul(30n, Nat.mul(md, gn1))), +sup2: K.Le(Nat.mul(kd, 1n+gp2), Nat.mul(30n, Nat.mul(md, gn2))), +md1: K.Le(1n, md), +kdmd: K.Le(kd, md), +ow: Owes(w, t, ks, gn1, gp1, gn2, gp2, 0n, 0n, F.u0())) ->
    K.Le(Nat.mul(kd, S.ticks(w)), Nat.add(Nat.mul(md, Nat.mul(30n, sells(w, t, ks, F.u0()))), Nat.mul(120n, md))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{120n, T.V{2n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{3n}}, T.Plus{T.Plus{T.V{1n}, T.V{4n}}, T.Times{31n, T.V{2n}}}}, T.Claim{T.V{4n}, T.Times{89n, T.V{2n}}}], [Nat.mul(kd, S.ticks(w)), Nat.mul(md, Nat.mul(30n, sells(w, t, ks, F.u0()))), md, Nat.mul(md, Nat.mul(30n, F.usz(F.u0()))), Nat.mul(md, 89n)], (beh(w, t, kd, md, ks, gn1, gp1, gn2, gp2, 0n, 0n, 29n, 60n, 0n, F.u0(), h3, sup1, sup2, md1, kdmd, inv0(t, md, 1n+gp1, 1n+gp2, md1), ow, step_of_w(w, t, kd, md, ks, gn1, gp1, gn2, gp2, 0n, 0n, 29n, 60n, 0n, F.u0(), h3, sup1, sup2, md1, kdmd, inv0(t, md, 1n+gp1, 1n+gp2, md1), ow)), (A.le_of_eq(Nat.mul(md, 89n), Nat.mul(89n, md), A.mul_comm(md, 89n)), Unit{})), {==})
# ---- The claim ----

# From kiln ticks to items: 240 (1 + p) covers what is lost.
def end_K(+a: Nat, +p: Nat, +n: Nat, +s: Nat, +h1: K.Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(2n, 1n+p), Nat.mul(30n, s)), Nat.mul(120n, Nat.mul(2n, 1n+p))))) ->
    K.Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, s)), Nat.mul(240n, 1n+p))):
  %Equal.sym(Nat, Nat.mul(1n, s), s, A.one_mul(s)) : K.Le(Nat.mul(a, n), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), _), Nat.mul(240n, 1n+p)))
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{240n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.Times{240n, T.V{2n}}, T.V{3n}}, T.Times{30n, T.V{4n}}}}, T.Claim{T.V{3n}, T.Times{30n, T.V{4n}}}, T.Claim{T.Times{60n, T.V{4n}}, T.V{1n}}], [Nat.mul(a, n), Nat.mul(Nat.mul(60n, 1n+p), s), 1n+p, Nat.mul(1n+p, Nat.mul(30n, s)), Nat.mul(1n+p, s)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Times{240n, T.V{1n}}, T.V{2n}}, T.Times{30n, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.Times{120n, T.Times{2n, T.V{1n}}}}}, T.Claim{T.V{4n}, T.Times{2n, T.V{2n}}}, T.Claim{T.V{2n}, T.Times{30n, T.V{3n}}}], [Nat.mul(a, n), 1n+p, Nat.mul(1n+p, Nat.mul(30n, s)), Nat.mul(1n+p, s), Nat.mul(Nat.mul(2n, 1n+p), Nat.mul(30n, s))], (h1, (A.le_of_eq(Nat.mul(Nat.mul(2n, 1n+p), Nat.mul(30n, s)), Nat.mul(2n, Nat.mul(1n+p, Nat.mul(30n, s))), A.mul_assoc(2n, 1n+p, Nat.mul(30n, s))), (A.le_of_eq(Nat.mul(1n+p, Nat.mul(30n, s)), Nat.mul(30n, Nat.mul(1n+p, s)), R.mul_left(1n+p, 30n, s)), Unit{}))), {==}) : K.Le(Nat.mul(a, n), Nat.add(Nat.add(Nat.mul(240n, 1n+p), Nat.mul(1n+p, Nat.mul(30n, s))), Nat.mul(30n, Nat.mul(1n+p, s))))}, (A.le_of_eq(Nat.mul(1n+p, Nat.mul(30n, s)), Nat.mul(30n, Nat.mul(1n+p, s)), R.mul_left(1n+p, 30n, s)), (A.le_of_eq(Nat.mul(60n, Nat.mul(1n+p, s)), Nat.mul(Nat.mul(60n, 1n+p), s), Equal.sym(Nat, Nat.mul(Nat.mul(60n, 1n+p), s), Nat.mul(60n, Nat.mul(1n+p, s)), A.mul_assoc(60n, 1n+p, s))), Unit{}))), {==})

# The guarantee of an inlet, its last field: per_tick(R.Rate{n, d}) is R.Rate{n, sixty(d)}.
def sixty(+d: Nat) -> Nat:
  Nat.add(d, Nat.mul(59n, 1n+d))

def guard(+cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat) -> +List<R.Rate>:
  [R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})]

# Lead and sand are each used once for a metaglass, so one sum serves both.
def sup_one(+a: Nat, +p: Nat, +en: Nat, +ed: Nat, +h: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{en, ed})) -> K.Le(Nat.mul(a, 1n+sixty(ed)), Nat.mul(30n, Nat.mul(Nat.mul(2n, 1n+p), en))):
  +h2 = {(%A.one_mul(a) : K.Le(Nat.mul(_, 1n+ed), Nat.mul(en, 1n+p)); h) : K.Le(Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p))}
  T.lin(T.Claim{T.V{0n}, T.Times{30n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{28n, T.V{1n}}, T.Times{4n, T.V{2n}}}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{28n, T.V{1n}}, T.Times{4n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{26n, T.V{1n}}, T.Times{8n, T.V{2n}}}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{26n, T.V{1n}}, T.Times{8n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{24n, T.V{1n}}, T.Times{12n, T.V{2n}}}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{24n, T.V{1n}}, T.Times{12n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{22n, T.V{1n}}, T.Times{16n, T.V{2n}}}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{22n, T.V{1n}}, T.Times{16n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{20n, T.V{1n}}, T.Times{20n, T.V{2n}}}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{20n, T.V{1n}}, T.Times{20n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{18n, T.V{1n}}, T.Times{24n, T.V{2n}}}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{18n, T.V{1n}}, T.Times{24n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{16n, T.V{1n}}, T.Times{28n, T.V{2n}}}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{16n, T.V{1n}}, T.Times{28n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{14n, T.V{1n}}, T.Times{32n, T.V{2n}}}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{14n, T.V{1n}}, T.Times{32n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{12n, T.V{1n}}, T.Times{36n, T.V{2n}}}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{12n, T.V{1n}}, T.Times{36n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{10n, T.V{1n}}, T.Times{40n, T.V{2n}}}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{10n, T.V{1n}}, T.Times{40n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{8n, T.V{1n}}, T.Times{44n, T.V{2n}}}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{8n, T.V{1n}}, T.Times{44n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{6n, T.V{1n}}, T.Times{48n, T.V{2n}}}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{6n, T.V{1n}}, T.Times{48n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{4n, T.V{1n}}, T.Times{52n, T.V{2n}}}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{4n, T.V{1n}}, T.Times{52n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{2n, T.V{1n}}, T.Times{56n, T.V{2n}}}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{2n, T.V{1n}}, T.Times{56n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Times{60n, T.V{2n}}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}, T.Claim{T.Times{2n, T.V{2n}}, T.V{1n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Times{60n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{2n, T.V{2n}}, T.Times{58n, T.V{1n}}}}, T.Claim{T.V{2n}, T.V{1n}}, T.Claim{T.V{2n}, T.V{1n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(1n+p, en), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{2n, T.V{1n}}, T.Times{58n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{4n, T.V{1n}}, T.Times{56n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{4n, T.V{1n}}, T.Times{56n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{6n, T.V{1n}}, T.Times{54n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{6n, T.V{1n}}, T.Times{54n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{8n, T.V{1n}}, T.Times{52n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{8n, T.V{1n}}, T.Times{52n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{10n, T.V{1n}}, T.Times{50n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{10n, T.V{1n}}, T.Times{50n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{12n, T.V{1n}}, T.Times{48n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{12n, T.V{1n}}, T.Times{48n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{14n, T.V{1n}}, T.Times{46n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{14n, T.V{1n}}, T.Times{46n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{16n, T.V{1n}}, T.Times{44n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{16n, T.V{1n}}, T.Times{44n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{18n, T.V{1n}}, T.Times{42n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{18n, T.V{1n}}, T.Times{42n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{20n, T.V{1n}}, T.Times{40n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{20n, T.V{1n}}, T.Times{40n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{22n, T.V{1n}}, T.Times{38n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{22n, T.V{1n}}, T.Times{38n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{24n, T.V{1n}}, T.Times{36n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{24n, T.V{1n}}, T.Times{36n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{26n, T.V{1n}}, T.Times{34n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{26n, T.V{1n}}, T.Times{34n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{28n, T.V{1n}}, T.Times{32n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{28n, T.V{1n}}, T.Times{32n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{30n, T.V{1n}}, T.Times{30n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{30n, T.V{1n}}, T.Times{30n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{32n, T.V{1n}}, T.Times{28n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{32n, T.V{1n}}, T.Times{28n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{34n, T.V{1n}}, T.Times{26n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{34n, T.V{1n}}, T.Times{26n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{36n, T.V{1n}}, T.Times{24n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{36n, T.V{1n}}, T.Times{24n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{38n, T.V{1n}}, T.Times{22n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{38n, T.V{1n}}, T.Times{22n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{40n, T.V{1n}}, T.Times{20n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{40n, T.V{1n}}, T.Times{20n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{42n, T.V{1n}}, T.Times{18n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{42n, T.V{1n}}, T.Times{18n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{44n, T.V{1n}}, T.Times{16n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{44n, T.V{1n}}, T.Times{16n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{46n, T.V{1n}}, T.Times{14n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{46n, T.V{1n}}, T.Times{14n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{48n, T.V{1n}}, T.Times{12n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{48n, T.V{1n}}, T.Times{12n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{50n, T.V{1n}}, T.Times{10n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{50n, T.V{1n}}, T.Times{10n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{52n, T.V{1n}}, T.Times{8n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{52n, T.V{1n}}, T.Times{8n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{54n, T.V{1n}}, T.Times{6n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{54n, T.V{1n}}, T.Times{6n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{56n, T.V{1n}}, T.Times{4n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{56n, T.V{1n}}, T.Times{4n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{58n, T.V{1n}}, T.Times{2n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{58n, T.V{1n}}, T.Times{2n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Times{60n, T.V{1n}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(1n+p, en)], ({T.lin(T.Claim{T.V{0n}, T.Times{60n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{2n, T.V{2n}}, T.Times{58n, T.V{1n}}}}, T.Claim{T.V{2n}, T.V{1n}}, T.Claim{T.V{2n}, T.V{1n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(en, 1n+p), Nat.mul(a, 1n+ed)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{2n, T.V{1n}}, T.Times{58n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{4n, T.V{1n}}, T.Times{56n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{4n, T.V{1n}}, T.Times{56n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{6n, T.V{1n}}, T.Times{54n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{6n, T.V{1n}}, T.Times{54n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{8n, T.V{1n}}, T.Times{52n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{8n, T.V{1n}}, T.Times{52n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{10n, T.V{1n}}, T.Times{50n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{10n, T.V{1n}}, T.Times{50n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{12n, T.V{1n}}, T.Times{48n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{12n, T.V{1n}}, T.Times{48n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{14n, T.V{1n}}, T.Times{46n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{14n, T.V{1n}}, T.Times{46n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{16n, T.V{1n}}, T.Times{44n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{16n, T.V{1n}}, T.Times{44n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{18n, T.V{1n}}, T.Times{42n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{18n, T.V{1n}}, T.Times{42n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{20n, T.V{1n}}, T.Times{40n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{20n, T.V{1n}}, T.Times{40n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{22n, T.V{1n}}, T.Times{38n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{22n, T.V{1n}}, T.Times{38n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{24n, T.V{1n}}, T.Times{36n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{24n, T.V{1n}}, T.Times{36n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{26n, T.V{1n}}, T.Times{34n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{26n, T.V{1n}}, T.Times{34n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{28n, T.V{1n}}, T.Times{32n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{28n, T.V{1n}}, T.Times{32n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{30n, T.V{1n}}, T.Times{30n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{30n, T.V{1n}}, T.Times{30n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{32n, T.V{1n}}, T.Times{28n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{32n, T.V{1n}}, T.Times{28n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{34n, T.V{1n}}, T.Times{26n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{34n, T.V{1n}}, T.Times{26n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{36n, T.V{1n}}, T.Times{24n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{36n, T.V{1n}}, T.Times{24n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{38n, T.V{1n}}, T.Times{22n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{38n, T.V{1n}}, T.Times{22n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{40n, T.V{1n}}, T.Times{20n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{40n, T.V{1n}}, T.Times{20n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{42n, T.V{1n}}, T.Times{18n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{42n, T.V{1n}}, T.Times{18n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{44n, T.V{1n}}, T.Times{16n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{44n, T.V{1n}}, T.Times{16n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{46n, T.V{1n}}, T.Times{14n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{46n, T.V{1n}}, T.Times{14n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{48n, T.V{1n}}, T.Times{12n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{48n, T.V{1n}}, T.Times{12n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{50n, T.V{1n}}, T.Times{10n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{50n, T.V{1n}}, T.Times{10n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{52n, T.V{1n}}, T.Times{8n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{52n, T.V{1n}}, T.Times{8n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{54n, T.V{1n}}, T.Times{6n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{54n, T.V{1n}}, T.Times{6n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{56n, T.V{1n}}, T.Times{4n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{56n, T.V{1n}}, T.Times{4n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{58n, T.V{1n}}, T.Times{2n, T.V{2n}}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{58n, T.V{1n}}, T.Times{2n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Times{60n, T.V{1n}}}, T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.V{1n}, T.V{2n}}], [Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(a, 1n+ed), Nat.mul(en, 1n+p)], (A.le_of_eq(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(60n, Nat.mul(a, 1n+ed)), R.mul_left(a, 60n, 1n+ed)), (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(58n, Nat.mul(a, 1n+ed)), Nat.mul(2n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(56n, Nat.mul(a, 1n+ed)), Nat.mul(4n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(54n, Nat.mul(a, 1n+ed)), Nat.mul(6n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(52n, Nat.mul(a, 1n+ed)), Nat.mul(8n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(50n, Nat.mul(a, 1n+ed)), Nat.mul(10n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(48n, Nat.mul(a, 1n+ed)), Nat.mul(12n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(46n, Nat.mul(a, 1n+ed)), Nat.mul(14n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(44n, Nat.mul(a, 1n+ed)), Nat.mul(16n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(42n, Nat.mul(a, 1n+ed)), Nat.mul(18n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(40n, Nat.mul(a, 1n+ed)), Nat.mul(20n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(38n, Nat.mul(a, 1n+ed)), Nat.mul(22n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(36n, Nat.mul(a, 1n+ed)), Nat.mul(24n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(34n, Nat.mul(a, 1n+ed)), Nat.mul(26n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(32n, Nat.mul(a, 1n+ed)), Nat.mul(28n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(30n, Nat.mul(a, 1n+ed)), Nat.mul(30n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(28n, Nat.mul(a, 1n+ed)), Nat.mul(32n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(26n, Nat.mul(a, 1n+ed)), Nat.mul(34n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(24n, Nat.mul(a, 1n+ed)), Nat.mul(36n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(22n, Nat.mul(a, 1n+ed)), Nat.mul(38n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(20n, Nat.mul(a, 1n+ed)), Nat.mul(40n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(18n, Nat.mul(a, 1n+ed)), Nat.mul(42n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(16n, Nat.mul(a, 1n+ed)), Nat.mul(44n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(14n, Nat.mul(a, 1n+ed)), Nat.mul(46n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(12n, Nat.mul(a, 1n+ed)), Nat.mul(48n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(10n, Nat.mul(a, 1n+ed)), Nat.mul(50n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(8n, Nat.mul(a, 1n+ed)), Nat.mul(52n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(6n, Nat.mul(a, 1n+ed)), Nat.mul(54n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(4n, Nat.mul(a, 1n+ed)), Nat.mul(56n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(2n, Nat.mul(a, 1n+ed)), Nat.mul(58n, Nat.mul(en, 1n+p))))}, (h2, (h2, Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(60n, Nat.mul(en, 1n+p)))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(58n, Nat.mul(en, 1n+p)), Nat.mul(2n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(56n, Nat.mul(en, 1n+p)), Nat.mul(4n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(54n, Nat.mul(en, 1n+p)), Nat.mul(6n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(52n, Nat.mul(en, 1n+p)), Nat.mul(8n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(50n, Nat.mul(en, 1n+p)), Nat.mul(10n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(48n, Nat.mul(en, 1n+p)), Nat.mul(12n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(46n, Nat.mul(en, 1n+p)), Nat.mul(14n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(44n, Nat.mul(en, 1n+p)), Nat.mul(16n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(42n, Nat.mul(en, 1n+p)), Nat.mul(18n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(40n, Nat.mul(en, 1n+p)), Nat.mul(20n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(38n, Nat.mul(en, 1n+p)), Nat.mul(22n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(36n, Nat.mul(en, 1n+p)), Nat.mul(24n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(34n, Nat.mul(en, 1n+p)), Nat.mul(26n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(32n, Nat.mul(en, 1n+p)), Nat.mul(28n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(30n, Nat.mul(en, 1n+p)), Nat.mul(30n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(28n, Nat.mul(en, 1n+p)), Nat.mul(32n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(26n, Nat.mul(en, 1n+p)), Nat.mul(34n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(24n, Nat.mul(en, 1n+p)), Nat.mul(36n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(22n, Nat.mul(en, 1n+p)), Nat.mul(38n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(20n, Nat.mul(en, 1n+p)), Nat.mul(40n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(18n, Nat.mul(en, 1n+p)), Nat.mul(42n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(16n, Nat.mul(en, 1n+p)), Nat.mul(44n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(14n, Nat.mul(en, 1n+p)), Nat.mul(46n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(12n, Nat.mul(en, 1n+p)), Nat.mul(48n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(10n, Nat.mul(en, 1n+p)), Nat.mul(50n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(8n, Nat.mul(en, 1n+p)), Nat.mul(52n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(6n, Nat.mul(en, 1n+p)), Nat.mul(54n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(4n, Nat.mul(en, 1n+p)), Nat.mul(56n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(2n, Nat.mul(en, 1n+p)), Nat.mul(58n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), (A.le_of_eq(Nat.mul(en, 1n+p), Nat.mul(1n+p, en), A.mul_comm(en, 1n+p)), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.mul(60n, Nat.mul(1n+p, en)))}, (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(2n, Nat.mul(Nat.mul(2n, 1n+p), en)), Nat.mul(56n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(4n, Nat.mul(Nat.mul(2n, 1n+p), en)), Nat.mul(52n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(6n, Nat.mul(Nat.mul(2n, 1n+p), en)), Nat.mul(48n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(8n, Nat.mul(Nat.mul(2n, 1n+p), en)), Nat.mul(44n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(10n, Nat.mul(Nat.mul(2n, 1n+p), en)), Nat.mul(40n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(12n, Nat.mul(Nat.mul(2n, 1n+p), en)), Nat.mul(36n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(14n, Nat.mul(Nat.mul(2n, 1n+p), en)), Nat.mul(32n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(16n, Nat.mul(Nat.mul(2n, 1n+p), en)), Nat.mul(28n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(18n, Nat.mul(Nat.mul(2n, 1n+p), en)), Nat.mul(24n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(20n, Nat.mul(Nat.mul(2n, 1n+p), en)), Nat.mul(20n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(22n, Nat.mul(Nat.mul(2n, 1n+p), en)), Nat.mul(16n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(24n, Nat.mul(Nat.mul(2n, 1n+p), en)), Nat.mul(12n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(26n, Nat.mul(Nat.mul(2n, 1n+p), en)), Nat.mul(8n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), Unit{}))), {==}) : K.Le(Nat.mul(a, Nat.mul(60n, 1n+ed)), Nat.add(Nat.mul(28n, Nat.mul(Nat.mul(2n, 1n+p), en)), Nat.mul(4n, Nat.mul(1n+p, en))))}, (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), (A.le_of_eq(Nat.mul(2n, Nat.mul(1n+p, en)), Nat.mul(Nat.mul(2n, 1n+p), en), Equal.sym(Nat, Nat.mul(Nat.mul(2n, 1n+p), en), Nat.mul(2n, Nat.mul(1n+p, en)), A.mul_assoc(2n, 1n+p, en))), Unit{}))), {==})

def rate_fits(+a: Nat, +p: Nat, +le: R.Le(R.Rate{a, p}, R.Rate{2n, 0n})) -> K.Le(a, Nat.mul(2n, 1n+p)):
  %A.mul_one(a) : K.Le(_, Nat.mul(2n, 1n+p))
  le

# cn, cd, sn, sd: what the print is connected for. en, ed, fn, fd: what is guaranteed.
def runs.at(+w: +List<S.Haul>, +t: M.Timing, +l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,
  +hc: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{en, ed}), +hs: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{fn, fd}), +le: R.Le(R.Rate{a, p}, R.Rate{2n, 0n}),
  +ow: Owes(w, t, F.order_of(l), en, sixty(ed), fn, sixty(fd), 0n, 0n, F.u0())) ->
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, L.gained(~G.report, w, plant_of(K.gain_of(t), K.full_of(t), F.order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})), Q.state(F.u0())))), Nat.mul(240n, 1n+p))):
  %Equal.sym(Nat, L.gained(~G.report, w, plant_of(K.gain_of(t), K.full_of(t), F.order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd})), Q.state(F.u0())), sells(w, t, F.order_of(l), F.u0()), gain_sil(w, t, F.order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), F.u0())) :
    I.covers(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, _)), Nat.mul(240n, 1n+p)))
  A.covers_of_le(Nat.mul(a, S.ticks(w)), Nat.add(Nat.mul(Nat.mul(60n, 1n+p), Nat.mul(1n, sells(w, t, F.order_of(l), F.u0()))), Nat.mul(240n, 1n+p)), end_K(a, p, S.ticks(w), sells(w, t, F.order_of(l), F.u0()),
    beh0(w, t, a, Nat.mul(2n, 1n+p), F.order_of(l), en, sixty(ed), fn, sixty(fd), F.order_has3(l), sup_one(a, p, en, ed, hc), sup_one(a, p, fn, fd, hs), T.lin(T.Claim{T.K{1n}, T.Times{2n, T.Plus{T.K{1n}, T.V{0n}}}}, [], [p], Unit{}, {==}), rate_fits(a, p, le), ow)))

def runs(+t: M.Timing, +l: B.Luck, +a: Nat, +p: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +en: Nat, +ed: Nat, +fn: Nat, +fd: Nat,
  +hc: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{en, ed}), +hs: R.Le(R.Rate{Nat.mul(1n, a), p}, R.Rate{fn, fd}), +le: R.Le(R.Rate{a, p}, R.Rate{2n, 0n})) ->
    L.sure_from(~G.report, R.per_tick(R.Rate{a, p}), 1n, guard(en, ed, fn, fd), G.init(G.Job{Rs.metaglass(), Q.p4x2(cn, cd, sn, sd), t, l})):
  %Equal.sym(G.Live, G.init(G.Job{Rs.metaglass(), Q.p4x2(cn, cd, sn, sd), t, l}), Q.emb(Q.run0(t, l, cn, cd, sn, sd)), Q.init_eq(t, l, cn, cd, sn, sd)) : L.sure_from(~G.report, R.per_tick(R.Rate{a, p}), 1n, guard(en, ed, fn, fd), _)
  (Nat.mul(240n, 1n+p), +w => fair => runs.at(w, t, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, le,
    owes_fair(w, t, F.order_of(l), R.per_tick(R.Rate{cn, cd}), R.per_tick(R.Rate{sn, sd}), en, sixty(ed), fn, sixty(fd), F.u0(), fair)))

# The 4x2 with one kiln: 8 tiles, cost 131.
def chosen() -> U.Print:
  U.Print{8n, 131n, Q.p4x2(2n, 0n, 2n, 0n)}

def Fits(+rs: +List<R.Rate>, +r: R.Rate) -> Data:
  U.Enough(L.inlets(U.base_of(chosen())), rs, Rs.metaglass(), r, G.tiles_of(U.base_of(chosen())))

def Held(+rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck) -> Type:
  L.Steady(Rs.metaglass(), r, 1n, L.asked(L.supplied(U.base_of(chosen()), gs)), U.begin(Rs.metaglass(), chosen(), rs, M.Nominal{}, l), U.begin(Rs.metaglass(), chosen(), rs, M.Float{}, l))

def held2(r: R.Rate, x: R.Rate, y: R.Rate, v: R.Rate, w: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{2n, 0n}), +h: Fits([x, y], r), +g: Fits([v, w], r)) -> Held([x, y], [v, w], r, l):
  match r x y v w:
    case R.Rate{+a, +p} R.Rate{+cn, +cd} R.Rate{+sn, +sd} R.Rate{+en, +ed} R.Rate{+fn, +fd}:
      (+g1, +g2) = g
      (+hc, +c1) = g1
      (+g3, +g4) = g2
      (+hs, +c2) = g3
      (runs(M.Nominal{}, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, le), runs(M.Float{}, l, a, p, cn, cd, sn, sd, en, ed, fn, fd, hc, hs, le))

def no_way(-X: Type, e: {True{} == False{} : Bool}) -> X:
  Empty.absurd(X, A.true_false(e))

def held(rs: +List<R.Rate>, gs: +List<R.Rate>, r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{2n, 0n}), +h: Fits(rs, r), +g: Fits(gs, r)) -> Held(rs, gs, r, l):
  match rs:
    case Nil{}:
      no_way(Held(Nil{}, gs, r, l), h)
    case Con{x, Nil{}}:
      (+h1, +h2) = h
      no_way(Held([x], gs, r, l), h2)
    case Con{x, Con{y, Con{z, more}}}:
      (+h1, +h2) = h
      (+h3, +h4) = h2
      no_way(Held(Con{x, Con{y, Con{z, more}}}, gs, r, l), h4)
    case Con{x, Con{y, Nil{}}}:
      match gs:
        case Nil{}:
          no_way(Held([x, y], Nil{}, r, l), g)
        case Con{v, Nil{}}:
          (+g1, +g2) = g
          no_way(Held([x, y], [v], r, l), g2)
        case Con{v, Con{w, Con{z, more}}}:
          (+g1, +g2) = g
          (+g3, +g4) = g2
          no_way(Held([x, y], Con{v, Con{w, Con{z, more}}}, r, l), g4)
        case Con{v, Con{w, Nil{}}}:
          held2(r, x, y, v, w, l, le, h, g)

# The 4x2 with one kiln, at any rate up to 2 metaglass a second, keeps up for
# every arrival pattern of lead and sand that keeps the guarantee, for every
# luck, and delivers under both timings.
law kiln_any:
  U.AnyUp(Rs.metaglass(), chosen(), R.Rate{2n, 0n})

def kiln_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    held(rs, gs, r, l, le, h, g)
