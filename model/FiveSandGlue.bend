import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveBoard.bend as P
import ./FiveEnd.bend as En5
import ./FiveSand.bend as S
import ./FiveSandGlueClock.bend as C
import ./FiveSandGlueHeld.bend as H
import ./FiveState.bend as F
import ./FiveTurns.bend as Tn
import ./Law.bend as L
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The sand half on the print with five smelters. What it sees of the state (See), the numbers that it
# remembers beside it (Mem), and what it knows of both (Know): FiveSand's invariant, and that the timers of the
# unloaders 6 and 8 fit the numbers for their next turns for sand.
# Written by explore/other/bend/gluez.py.

# For the smelters L H A R E: sand, steps left before the last one, and visits in this tick. q: sand in the end P. y: sand in the
# phase conveyor outside, vy, vp: their visits. t: 1 if E is next at P. u, o: the unloaders 6 and 8, vu, vo: their visits.
type See is Data:
  See{sl: Nat, fl: Nat, vl: Nat, sh: Nat, fh: Nat, vh: Nat, sa: Nat, fa: Nat, va: Nat, sr: Nat, fr: Nat, vr: Nat, se: Nat, fe: Nat, ve: Nat, q: Nat, y: Nat, vy: Nat, vp: Nat, t: Nat, u: F.Arm, vu: Nat, o: F.Arm, vo: Nat}

# n: 200 + the smelter-ticks behind - (the smelters not visited yet), rounded up. c: the room that coal keeps. x6, x8, u6, u8: the clocks of
# FiveSandGlueClock. w: the sand that is due and not in the print, in whole items.
type Mem is Data:
  Mem{n: Nat, c: Nat, x6: Nat, x8: Nat, u6: Nat, u8: Nat, w: Nat}

def see(+l: B.Luck, +z: F.Z) -> See:
  See{F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n),
    F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(l), F.k_turn(F.z_p(z)))),
    F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n)}

# The tens that O brings, 1 on average. v: its visits in this tick, y: what it holds.
def two_if(y: Nat) -> Nat:
  match y:
    case 0n:
      0n
    case 1n+k:
      2n

def tens(b: F.Beat, v: Nat, y: Nat) -> Nat:
  match b v:
    case F.Cold{} _:
      0n
    case F.Rest{} _:
      1n
    case F.Go{} 0n:
      two_if(y)
    case F.Go{} 1n+k:
      0n

# The tens of P's sand that count.
def heap(v: Nat) -> Nat:
  match v:
    case 0n:
      4n
    case 1n+k:
      2n

def Know(+t: M.Timing, +b: F.Beat, m: Mem, s: See) -> Data:
  match m s:
    case Mem{+n, +c, +x6, +x8, +u6, +u8, +w} See{+sl, +fl, +vl, +sh, +fh, +vh, +sa, +fa, +va, +sr, +fr, +vr, +se, +fe, +ve, +q, +y, +vy, +vp, +et, +u, +vu, +o, +vo}:
      M.Both(H.Held(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), tens(b, vy, y), heap(vp), et), M.Both(C.Clock(True{}, P.unit(t), P.full(t), F.m_time(u), F.m_last(u), vu, x6, u6), C.Clock(False{}, P.unit(t), P.full(t), F.m_time(o), F.m_last(o), vo, x8, u8)))

# How the numbers go on. d: 1 if a smelter worked, k: 1 if a smelter was visited.
def Goes(+d: Nat, +k: Nat, m: Mem, s: See, m2: Mem, s2: See) -> Data:
  match m s m2 s2:
    case Mem{+n, +c, +x6, +x8, +u6, +u8, +w} See{+sl, +fl, +vl, +sh, +fh, +vh, +sa, +fa, +va, +sr, +fr, +vr, +se, +fe, +ve, +q, +y, +vy, +vp, +t, +u, +vu, +o, +vo} Mem{+n2, +c2, +x62, +x82, +u62, +u82, +w2} See{+sl2, +fl2, +vl2, +sh2, +fh2, +vh2, +sa2, +fa2, +va2, +sr2, +fr2, +vr2, +se2, +fe2, +ve2, +q2, +y2, +vy2, +vp2, +t2, +u2, +vu2, +o2, +vo2}:
      M.Both(T.Le(Nat.add(n2, d), Nat.add(n, k)), M.Both(T.Le(Nat.add(n, k), Nat.add(n2, d)), M.Both(T.Le(w2, w), M.Both(T.Le(w, w2), M.Both(T.Le(Nat.add(Nat.add(Nat.add(Nat.add(vl2, vh2), va2), vr2), ve2), Nat.add(k, Nat.add(Nat.add(Nat.add(Nat.add(vl, vh), va), vr), ve))), M.Both(T.Le(Nat.add(k, Nat.add(Nat.add(Nat.add(Nat.add(vl, vh), va), vr), ve)), Nat.add(Nat.add(Nat.add(Nat.add(vl2, vh2), va2), vr2), ve2)), M.Both(T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, sl), fl), Nat.mul(20n, sh)), fh), Nat.mul(20n, sa)), fa), Nat.mul(20n, sr)), fr), Nat.mul(20n, se)), fe), Nat.mul(20n, q)), Nat.mul(20n, y)), Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, sl2), fl2), Nat.mul(20n, sh2)), fh2), Nat.mul(20n, sa2)), fa2), Nat.mul(20n, sr2)), fr2), Nat.mul(20n, se2)), fe2), Nat.mul(20n, q2)), Nat.mul(20n, y2)), d)), M.Both(T.Le(c2, c), T.Le(c, c2)))))))))

def Step(+t: M.Timing, +b: F.Beat, +m: Mem, +s: See, +s2: See, +d: Nat, +k: Nat) -> Data:
  Sigma<&2, &2, Mem, +m2 => M.Both(Know(t, b, m2, s2), Goes(d, k, m, s, m2, s2))>

# Nothing that counts for sand happened.
def still(+t: M.Timing, +b: F.Beat, m: Mem, s: See, +know: Know(t, b, m, s)) -> Step(t, b, m, s, s, 0n, 0n):
  match m s:
    case Mem{+n, +c, +x6, +x8, +u6, +u8, +w} See{+sl, +fl, +vl, +sh, +fh, +vh, +sa, +fa, +va, +sr, +fr, +vr, +se, +fe, +ve, +q, +y, +vy, +vp, +t, +u, +vu, +o, +vo}:
      (Mem{n, c, x6, x8, u6, u8, w}, (know, (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.K{0n}}}, [], [sl, fl, sh, fh, sa, fa, sr, fr, se, fe, q, y], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==}), T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==})))))))))))

def still_as(+t: M.Timing, +b: F.Beat, +m: Mem, +s: See, +s2: See, +e: {s == s2 : See}, +know: Know(t, b, m, s)) -> Step(t, b, m, s, s2, 0n, 0n):
  %e : Step(t, b, m, s, _, 0n, 0n)
  still(t, b, m, s, know)

# What coal has to say of a visit of a smelter with this much sand, if it doesn't work (d is 0): it has less than two sand,
# or the main line of FiveSand allows it.
def Fine(d: Nat, +sand: Nat, -Main: Data) -> Data:
  match d:
    case 0n:
      St.OneOf(T.Le(sand, 1n), Main)
    case 1n+k:
      Unit
