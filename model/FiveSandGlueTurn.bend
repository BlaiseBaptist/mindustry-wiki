import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveBoard.bend as P
import ./FiveDusk.bend as Du
import ./FiveEnd.bend as En5
import ./FiveFacts.bend as Ff
import ./FiveKay.bend as Co
import ./FiveNew.bend as Nw
import ./FiveOrder.bend as Od
import ./FiveSand.bend as S
import ./FiveSandGlue.bend as G
import ./FiveSandGlueBook.bend as Bk
import ./FiveSandGlueClock.bend as C
import ./FiveSandGlueHeld.bend as H
import ./FiveSandGlueNight.bend as Ng
import ./FiveSandGlueRoom.bend as R
import ./FiveSandGlueSand.bend as Sg
import ./FiveSandIn.bend as Sd
import ./FiveSeam.bend as Sm
import ./FiveState.bend as F
import ./FiveTick.bend as Tk
import ./FiveTurns.bend as Tu
import ./Law.bend as L
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The turn of a tick and the start of the print keep the sand half: FiveSeam.Turns and FiveSeam.Starts for FiveSandGlueSand.Sand.
# Written by explore/other/bend/gluex.py.

# ---- Everyone was visited ----

def seen_in(+f: Du.Fix, +b: F.Beat, +ck: Nat, +z: F.Z, +o: Od.Ord(Ff.places(Ff.core(z)), Nil{}, F.z_done(z))) -> M.Both({L.count(F.z_done(z), 0n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 2n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 3n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 5n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 7n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 8n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 9n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 12n) == 1n : Nat}, {L.count(F.z_done(z), 14n) == 1n : Nat})))))))):
  (+o0, +r0) = o
  (+o1, +r1) = r0
  (+o2, +r2) = r1
  (+o3, +r3) = r2
  (+o4, +r4) = r3
  (+o5, +r5) = r4
  (+o6, +r6) = r5
  (+o7, +r7) = r6
  (+o8, +r8) = r7
  (+o9, +r9) = r8
  (+o10, +r10) = r9
  (o0, (o1, (o2, (o3, (o5, (o6, (o7, (o8, o10))))))))

def seen(+f: Du.Fix, +b: F.Beat, +ck: Nat, +z: F.Z, +fa: Ff.Facts(Du.env(f, b, ck), Ff.core(z), F.z_done(z), Nil{})) -> M.Both({L.count(F.z_done(z), 0n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 2n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 3n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 5n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 7n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 8n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 9n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 12n) == 1n : Nat}, {L.count(F.z_done(z), 14n) == 1n : Nat})))))))):
  (+o, +r) = fa
  seen_in(f, b, ck, z, o)

# ---- The tens that O brings ----

def Brings(+p: Nat, +p2: Nat, +y2: Nat) -> Data:
  St.OneOf(M.Both(T.Le(Nat.add(1n, p), p2), T.Le(p2, Nat.add(1n, p))), M.Both(T.Le(y2, 0n), T.Le(p2, 0n)))

def brings_1(b: F.Beat, +y: Nat, y2: Nat) -> Brings(G.tens(b, 1n, y), G.tens(F.after(b), 0n, y2), y2):
  match b y2:
    case F.Cold{} _:
      Inl{({==}, {==})}
    case F.Rest{} 0n:
      Inr{({==}, {==})}
    case F.Rest{} 1n+j:
      Inl{({==}, {==})}
    case F.Go{} _:
      Inl{({==}, {==})}

def brings(+b: F.Beat, +vy: Nat, +y: Nat, +y2: Nat, +e: {vy == 1n : Nat}) -> Brings(G.tens(b, vy, y), G.tens(F.after(b), 0n, y2), y2):
  %Equal.sym(Nat, vy, 1n, e) : Brings(G.tens(b, _, y), G.tens(F.after(b), 0n, y2), y2)
  brings_1(b, y, y2)

def tens_1(b: F.Beat, +y: Nat) -> T.Le(G.tens(b, 1n, y), 1n):
  match b:
    case F.Cold{}:
      {==}
    case F.Rest{}:
      {==}
    case F.Go{}:
      {==}

def tens_one(+b: F.Beat, +vy: Nat, +y: Nat, +e: {vy == 1n : Nat}) -> T.Le(G.tens(b, vy, y), 1n):
  %Equal.sym(Nat, vy, 1n, e) : T.Le(G.tens(b, _, y), 1n)
  tens_1(b, y)

def tens_two(b: F.Beat, y: Nat) -> T.Le(G.tens(b, 0n, y), 2n):
  match b y:
    case F.Cold{} _:
      {==}
    case F.Rest{} _:
      {==}
    case F.Go{} 0n:
      {==}
    case F.Go{} 1n+j:
      {==}

def heap_two(+vp: Nat, +e: {vp == 1n : Nat}) -> T.Le(G.heap(vp), 2n):
  %Equal.sym(Nat, vp, 1n, e) : T.Le(G.heap(_), 2n)
  {==}

def once(+v: Nat, +e: {v == 1n : Nat}) -> T.Le(1n, v):
  A.le_of_eq(1n, v, Equal.sym(Nat, v, 1n, e))

# ---- The clocks ----

def clock_1(+three: Bool, +unit: U32, +full: U32, +time: U32, +last: M.Item, +v: Nat, +x: Nat, +u: Nat, +e: {v == 1n : Nat}, +c: C.Clock(three, unit, full, time, last, v, x, u)) -> C.Clock(three, unit, full, time, last, 1n, x, u):
  %e : C.Clock(three, unit, full, time, last, _, x, u)
  c

def night_clock(+three: Bool, +unit: U32, +full: U32, +time: U32, +last: M.Item, +v: Nat, +x: Nat, +u: Nat, +e: {v == 1n : Nat}, +c: C.Clock(three, unit, full, time, last, v, x, u)) -> C.Clock(three, unit, full, time, last, 0n, A.pred(x), A.pred(u)):
  C.night(three, unit, full, time, last, 0n, x, u, clock_1(three, unit, full, time, last, v, x, u, e, c))

def left_in(+three: Bool, +unit: U32, +full: U32, +time: U32, +last: M.Item, +v: Nat, +x: Nat, +u: Nat, +c: C.Clock(three, unit, full, time, last, 1n, x, u)) -> {1n+A.pred(x) == x : Nat}:
  (+c0, +r0) = c
  (+c1, +r1) = r0
  (+c2, +r2) = r1
  C.night_x(x, c2)

def left(+three: Bool, +unit: U32, +full: U32, +time: U32, +last: M.Item, +v: Nat, +x: Nat, +u: Nat, +e: {v == 1n : Nat}, +c: C.Clock(three, unit, full, time, last, v, x, u)) -> {1n+A.pred(x) == x : Nat}:
  left_in(three, unit, full, time, last, v, x, u, clock_1(three, unit, full, time, last, v, x, u, e, c))

# ---- From the invariant ----

def arm_in(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +inv: S.Inv(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), n, c, x6, x8, u6, u8, q, k, p, z, t)) -> S.Arm(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), n, c, x6, x8, u6, u8, q, k, p, z, t):
  (+i0, +r0) = inv
  (+i1, +r1) = r0
  (+i2, +r2) = r1
  (+i3, +r3) = r2
  i3

def late_in(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +bins: H.Bins(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve), +hp: T.Le(p, 1n), +hz: T.Le(z, 2n), +arm: S.Arm(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), n, c, x6, x8, u6, u8, q, k, p, z, t)) -> T.Le(Nat.mul(2n, n), Nat.add(Nat.add(Nat.mul(2n, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, sl), fl), Nat.mul(20n, sh)), fh), Nat.mul(20n, sa)), fa), Nat.mul(20n, sr)), fr), Nat.mul(20n, se)), fe)), Nat.mul(40n, q)), 640n)):
  (+b0, +r0) = bins
  (+b1, +r1) = r0
  (+b2, +r2) = r1
  (+b3, +r3) = r2
  (+b4, +r4) = r3
  (+b5, +r5) = r4
  (+b6, +r6) = r5
  (+b7, +r7) = r6
  (+b8, +r8) = r7
  (+b9, +r9) = r8
  (+b10, +r10) = r9
  (+b11, +r11) = r10
  (+b12, +r12) = r11
  (+b13, +r13) = r12
  (+b14, +r14) = r13
  Ng.late(n, q, p, z, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, b2, b5, b8, b11, b14, hp, hz, arm)

def late_of(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +held: H.Held(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, k, p, z, t), +hp: T.Le(p, 1n), +hz: T.Le(z, 2n)) -> T.Le(Nat.mul(2n, n), Nat.add(Nat.add(Nat.mul(2n, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, sl), fl), Nat.mul(20n, sh)), fh), Nat.mul(20n, sa)), fa), Nat.mul(20n, sr)), fr), Nat.mul(20n, se)), fe)), Nat.mul(40n, q)), 640n)):
  (+inv, +bh) = held
  (+bins, +tl) = bh
  late_in(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, k, p, z, t, bins, hp, hz, arm_in(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, k, p, z, t, inv))

def came_kept(+m: Nat, +g: Nat, +o: Nat, +h: Nat, +n: Nat, +sl: Nat, +fl: Nat, +sh: Nat, +fh: Nat, +sa: Nat, +fa: Nat, +sr: Nat, +fr: Nat, +se: Nat, +fe: Nat, +q: Nat, +k9: Nat, +y: Nat, +k: M.Both(T.Le(Nat.add(g, o), Nat.add(h, Nat.mul(k9, Nat.mul(m, 20n)))), M.Both(St.OneOf({h == 0n : Nat}, T.Le(Nat.add(h, Nat.mul(k9, Nat.mul(m, 20n))), Nat.add(g, o))), St.OneOf(T.Le(1n+h, Nat.mul(m, 20n)), T.Le(10n, Nat.add(k9, y)))))) -> M.Both(St.OneOf(T.Le(Nat.add(g, o), Nat.add(h, Nat.mul(k9, Nat.mul(m, 20n)))), M.Both(T.Le(Nat.mul(5n, Nat.mul(m, 20n)), h), M.Both(T.Le(n, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, sl), fl), Nat.mul(20n, sh)), fh), Nat.mul(20n, sa)), fa), Nat.mul(20n, sr)), fr), Nat.mul(20n, se)), fe), Nat.mul(20n, q)), Nat.mul(20n, y)), Nat.mul(20n, k9)), 120n)), T.Le(10n, Nat.add(k9, y))))), St.OneOf(T.Le(Nat.add(1n, h), Nat.mul(m, 20n)), T.Le(10n, Nat.add(k9, y)))):
  (+k0, +r0) = k
  (+k1, +k2) = r0
  (Inl{k0}, k2)

def came_lost(+m: Nat, +g: Nat, +o: Nat, +h: Nat, +n: Nat, +sl: Nat, +fl: Nat, +sh: Nat, +fh: Nat, +sa: Nat, +fa: Nat, +sr: Nat, +fr: Nat, +se: Nat, +fe: Nat, +q: Nat, +k9: Nat, +y: Nat, +hl: T.Le(Nat.mul(2n, n), Nat.add(Nat.add(Nat.mul(2n, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, sl), fl), Nat.mul(20n, sh)), fh), Nat.mul(20n, sa)), fa), Nat.mul(20n, sr)), fr), Nat.mul(20n, se)), fe)), Nat.mul(40n, q)), 640n)), +k: M.Both({h == Nat.mul(5n, Nat.mul(m, 20n)) : Nat}, M.Both(T.Le(1n+Nat.add(Nat.mul(5n, Nat.mul(m, 20n)), Nat.mul(k9, Nat.mul(m, 20n))), Nat.add(g, o)), T.Le(10n, Nat.add(k9, y))))) -> M.Both(St.OneOf(T.Le(Nat.add(g, o), Nat.add(h, Nat.mul(k9, Nat.mul(m, 20n)))), M.Both(T.Le(Nat.mul(5n, Nat.mul(m, 20n)), h), M.Both(T.Le(n, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, sl), fl), Nat.mul(20n, sh)), fh), Nat.mul(20n, sa)), fa), Nat.mul(20n, sr)), fr), Nat.mul(20n, se)), fe), Nat.mul(20n, q)), Nat.mul(20n, y)), Nat.mul(20n, k9)), 120n)), T.Le(10n, Nat.add(k9, y))))), St.OneOf(T.Le(Nat.add(1n, h), Nat.mul(m, 20n)), T.Le(10n, Nat.add(k9, y)))):
  (+k0, +r0) = k
  (+k1, +k2) = r0
  (Inr{(A.le_of_eq(Nat.mul(5n, Nat.mul(m, 20n)), h, Equal.sym(Nat, h, Nat.mul(5n, Nat.mul(m, 20n)), k0)), (Ng.late_in(n, sl, fl, sh, fh, sa, fa, sr, fr, se, fe, q, k9, y, hl, k2), k2))}, Inr{k2})

def came(+m: Nat, +g: Nat, +o: Nat, +h: Nat, +n: Nat, +sl: Nat, +fl: Nat, +sh: Nat, +fh: Nat, +sa: Nat, +fa: Nat, +sr: Nat, +fr: Nat, +se: Nat, +fe: Nat, +q: Nat, +k9: Nat, +y: Nat, +hl: T.Le(Nat.mul(2n, n), Nat.add(Nat.add(Nat.mul(2n, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, sl), fl), Nat.mul(20n, sh)), fh), Nat.mul(20n, sa)), fa), Nat.mul(20n, sr)), fr), Nat.mul(20n, se)), fe)), Nat.mul(40n, q)), 640n)), k: St.OneOf(M.Both(T.Le(Nat.add(g, o), Nat.add(h, Nat.mul(k9, Nat.mul(m, 20n)))), M.Both(St.OneOf({h == 0n : Nat}, T.Le(Nat.add(h, Nat.mul(k9, Nat.mul(m, 20n))), Nat.add(g, o))), St.OneOf(T.Le(1n+h, Nat.mul(m, 20n)), T.Le(10n, Nat.add(k9, y))))), M.Both({h == Nat.mul(5n, Nat.mul(m, 20n)) : Nat}, M.Both(T.Le(1n+Nat.add(Nat.mul(5n, Nat.mul(m, 20n)), Nat.mul(k9, Nat.mul(m, 20n))), Nat.add(g, o)), T.Le(10n, Nat.add(k9, y)))))) -> M.Both(St.OneOf(T.Le(Nat.add(g, o), Nat.add(h, Nat.mul(k9, Nat.mul(m, 20n)))), M.Both(T.Le(Nat.mul(5n, Nat.mul(m, 20n)), h), M.Both(T.Le(n, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, sl), fl), Nat.mul(20n, sh)), fh), Nat.mul(20n, sa)), fa), Nat.mul(20n, sr)), fr), Nat.mul(20n, se)), fe), Nat.mul(20n, q)), Nat.mul(20n, y)), Nat.mul(20n, k9)), 120n)), T.Le(10n, Nat.add(k9, y))))), St.OneOf(T.Le(Nat.add(1n, h), Nat.mul(m, 20n)), T.Le(10n, Nat.add(k9, y)))):
  match k:
    case Inl{+k1}:
      came_kept(m, g, o, h, n, sl, fl, sh, fh, sa, fa, sr, fr, se, fe, q, k9, y, k1)
    case Inr{+k1}:
      came_lost(m, g, o, h, n, sl, fl, sh, fh, sa, fa, sr, fr, se, fe, q, k9, y, hl, k1)

def five_seen(+vl: Nat, +vh: Nat, +va: Nat, +vr: Nat, +ve: Nat, +h0: T.Le(1n, vl), +h1: T.Le(1n, vh), +h2: T.Le(1n, va), +h3: T.Le(1n, vr), +h4: T.Le(1n, ve)) -> T.Le(5n, Nat.add(Nat.add(Nat.add(Nat.add(vl, vh), va), vr), ve)):
  T.lin(T.Claim{T.K{5n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.K{4n}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}}, T.Claim{T.K{1n}, T.V{4n}}], [vl, vh, va, vr, ve], ({T.lin(T.Claim{T.K{4n}, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}}, [T.Claim{T.K{3n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, T.Claim{T.K{1n}, T.V{3n}}], [vl, vh, va, vr], ({T.lin(T.Claim{T.K{3n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, [T.Claim{T.K{2n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Claim{T.K{1n}, T.V{2n}}], [vl, vh, va], ({T.lin(T.Claim{T.K{2n}, T.Plus{T.V{0n}, T.V{1n}}}, [T.Claim{T.K{1n}, T.V{0n}}, T.Claim{T.K{1n}, T.V{1n}}], [vl, vh], (h0, (h1, Unit{})), {==}) : T.Le(2n, Nat.add(vl, vh))}, (h2, Unit{})), {==}) : T.Le(3n, Nat.add(Nat.add(vl, vh), va))}, (h3, Unit{})), {==}) : T.Le(4n, Nat.add(Nat.add(Nat.add(vl, vh), va), vr))}, (h4, Unit{})), {==})

def more_x(+sl: Nat, +fl: Nat, +sh: Nat, +fh: Nat, +sa: Nat, +fa: Nat, +sr: Nat, +fr: Nat, +se: Nat, +fe: Nat, +q: Nat, +y: Nat, +k9: Nat) -> T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, sl), fl), Nat.mul(20n, sh)), fh), Nat.mul(20n, sa)), fa), Nat.mul(20n, sr)), fr), Nat.mul(20n, se)), fe), Nat.mul(20n, q)), Nat.mul(20n, y)), Nat.mul(20n, k9)), Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, sl), fl), Nat.mul(20n, sh)), fh), Nat.mul(20n, sa)), fa), Nat.mul(20n, sr)), fr), Nat.mul(20n, se)), fe), Nat.mul(20n, q)), Nat.mul(20n, Nat.add(k9, y)))):
  T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.Times{20n, T.V{12n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.Plus{T.V{12n}, T.V{11n}}}}}, [], [sl, fl, sh, fh, sa, fa, sr, fr, se, fe, q, y, k9], Unit{}, {==})

# ---- What the coal half has to show ----

# r, r2: the room before and after the turn, lag: before it. The tick asks for owed parts, and it may cost that much less five steps, or the lag is low.
def RiseR(+dd: Nat, +m: Nat, +owed: Nat, +lag: Nat, +r: Nat, +r2: Nat) -> Data:
  M.Both(T.Le(r2, Nat.mul(120n, m)), St.OneOf(T.Le(Nat.add(r2, owed), Nat.add(r, Nat.mul(5n, m))), Sg.LowLag(dd, m, Nat.add(lag, owed), r2)))

def Rise(~room: Sm.Spot -> Nat, +dd: Nat, +x: Sm.Spot, +h: Sm.Feed) -> Data:
  RiseR(dd, Sm.s_m(x), Sm.s_owed(x), Sm.s_lag(x), room(x), room(Sm.turned(x, h)))

def rise_form(+dd: Nat, +m: Nat, +o: Nat, +l: Nat, +r: Nat, +r2: Nat, h: St.OneOf(T.Le(Nat.add(r2, o), Nat.add(r, Nat.mul(5n, m))), Sg.LowLag(dd, m, Nat.add(l, o), r2))) -> St.OneOf(T.Le(Nat.add(r2, o), Nat.add(r, Nat.mul(5n, m))), T.Le(Nat.add(Nat.add(l, o), r2), Nat.add(Nat.mul(1116n, m), Nat.mul(dd, m)))):
  match h:
    case Inl{+w}:
      Inl{w}
    case Inr{+w}:
      Inr{Sg.low_form(dd, m, Nat.add(l, o), r2, w)}

# ---- The turn ----

def turn_end(+dd: Nat, +f: Du.Fix, +m: Nat, +o: Nat, +b: F.Beat, +ck: Nat, +z: F.Z, +l: Nat, +gs: Nat, +r: Nat, +r2: Nat, +s: F.Strip, +k9: Nat, +hs: Nat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +e0: {L.count(F.z_done(z), 0n) == 1n : Nat}, +e2: {L.count(F.z_done(z), 2n) == 1n : Nat}, +e3: {L.count(F.z_done(z), 3n) == 1n : Nat}, +e5: {L.count(F.z_done(z), 5n) == 1n : Nat}, +e7: {L.count(F.z_done(z), 7n) == 1n : Nat}, +e8: {L.count(F.z_done(z), 8n) == 1n : Nat}, +e9: {L.count(F.z_done(z), 9n) == 1n : Nat}, +e12: {L.count(F.z_done(z), 12n) == 1n : Nat}, +e14: {L.count(F.z_done(z), 14n) == 1n : Nat}, +held: H.Held(n, c, x6, x8, u6, u8, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), Nat.add(F.k_n(F.z_y(z)), w), G.tens(b, L.count(F.z_done(z), 14n), F.k_n(F.z_y(z))), G.heap(L.count(F.z_done(z), 12n)), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z))))), +k6: C.Clock(True{}, P.unit(Du.f_t(f)), P.full(Du.f_t(f)), F.m_time(F.z_u(z)), F.m_last(F.z_u(z)), L.count(F.z_done(z), 2n), x6, u6), +k8: C.Clock(False{}, P.unit(Du.f_t(f)), P.full(Du.f_t(f)), F.m_time(F.z_v(z)), F.m_last(F.z_v(z)), L.count(F.z_done(z), 8n), x8, u8), +nu: Sigma<&2, &2, Nat, +n2 => Sigma<&2, &2, Nat, +c2 => Sigma<&2, &2, Nat, +w2 => Ng.Nums(dd, m, l, o, hs, r2, n, c, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, F.p_sand(F.z_l(z))), F.p_left(F.z_l(z))), Nat.mul(20n, F.p_sand(F.z_h(z)))), F.p_left(F.z_h(z))), Nat.mul(20n, F.p_sand(F.z_a(z)))), F.p_left(F.z_a(z))), Nat.mul(20n, F.p_sand(F.z_r(z)))), F.p_left(F.z_r(z))), Nat.mul(20n, F.p_sand(F.z_e(z)))), F.p_left(F.z_e(z))), Nat.mul(20n, F.k_n(F.z_p(z)))), Nat.mul(20n, F.k_n(F.z_y(z)))), w, k9, Nat.add(k9, F.k_n(F.z_y(z))), Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, F.p_sand(F.z_l(z))), F.p_left(F.z_l(z))), Nat.mul(20n, F.p_sand(F.z_h(z)))), F.p_left(F.z_h(z))), Nat.mul(20n, F.p_sand(F.z_a(z)))), F.p_left(F.z_a(z))), Nat.mul(20n, F.p_sand(F.z_r(z)))), F.p_left(F.z_r(z))), Nat.mul(20n, F.p_sand(F.z_e(z)))), F.p_left(F.z_e(z))), Nat.mul(20n, F.k_n(F.z_p(z)))), Nat.mul(20n, Nat.add(k9, F.k_n(F.z_y(z))))), n2, c2, w2)>>>) -> Sigma<&2, &2, G.Mem, +h2 => Sg.Good(dd, f, m, F.after(b), Tk.z_in(z, s, k9), Nat.add(l, o), hs, r2, h2)>:
  (+n2, +a0) = nu
  (+c2, +a1) = a0
  (+w2, +a2) = a1
  (+nn, +a3) = a2
  (+hc, +a4) = a3
  (+may, +a5) = a4
  (+ww, +a6) = a5
  (+outs, +a7) = a6
  (+cnt, +bk) = a7
  (G.Mem{n2, c2, A.pred(x6), A.pred(x8), A.pred(u6), A.pred(u8), w2}, ((Ng.night_held(n, c, x6, x8, u6, u8, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), G.tens(b, L.count(F.z_done(z), 14n), F.k_n(F.z_y(z))), G.heap(L.count(F.z_done(z), 12n)), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.k_n(F.z_y(z)), w, k9, n2, c2, w2, G.tens(F.after(b), 0n, Nat.add(k9, F.k_n(F.z_y(z)))), held, nn, hc, may, ww, cnt, once(L.count(F.z_done(z), 7n), e7), once(L.count(F.z_done(z), 5n), e5), once(L.count(F.z_done(z), 0n), e0), once(L.count(F.z_done(z), 3n), e3), once(L.count(F.z_done(z), 9n), e9), left(True{}, P.unit(Du.f_t(f)), P.full(Du.f_t(f)), F.m_time(F.z_u(z)), F.m_last(F.z_u(z)), L.count(F.z_done(z), 2n), x6, u6, e2, k6), left(False{}, P.unit(Du.f_t(f)), P.full(Du.f_t(f)), F.m_time(F.z_v(z)), F.m_last(F.z_v(z)), L.count(F.z_done(z), 8n), x8, u8, e8, k8), heap_two(L.count(F.z_done(z), 12n), e12), tens_two(F.after(b), Nat.add(k9, F.k_n(F.z_y(z)))), Ng.tens_in(k9, F.k_n(F.z_y(z)), w2, G.tens(b, L.count(F.z_done(z), 14n), F.k_n(F.z_y(z))), G.tens(F.after(b), 0n, Nat.add(k9, F.k_n(F.z_y(z)))), brings(b, L.count(F.z_done(z), 14n), F.k_n(F.z_y(z)), Nat.add(k9, F.k_n(F.z_y(z))), e14), outs)), (night_clock(True{}, P.unit(Du.f_t(f)), P.full(Du.f_t(f)), F.m_time(F.z_u(z)), F.m_last(F.z_u(z)), L.count(F.z_done(z), 2n), x6, u6, e2, k6), night_clock(False{}, P.unit(Du.f_t(f)), P.full(Du.f_t(f)), F.m_time(F.z_v(z)), F.m_last(F.z_v(z)), L.count(F.z_done(z), 8n), x8, u8, e8, k8))), bk))

def turn_nums(+dd: Nat, +f: Du.Fix, +m: Nat, +o: Nat, +b: F.Beat, +ck: Nat, +z: F.Z, +l: Nat, +gs: Nat, +r: Nat, +r2: Nat, +s: F.Strip, +k9: Nat, +hs: Nat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +e0: {L.count(F.z_done(z), 0n) == 1n : Nat}, +e2: {L.count(F.z_done(z), 2n) == 1n : Nat}, +e3: {L.count(F.z_done(z), 3n) == 1n : Nat}, +e5: {L.count(F.z_done(z), 5n) == 1n : Nat}, +e7: {L.count(F.z_done(z), 7n) == 1n : Nat}, +e8: {L.count(F.z_done(z), 8n) == 1n : Nat}, +e9: {L.count(F.z_done(z), 9n) == 1n : Nat}, +e12: {L.count(F.z_done(z), 12n) == 1n : Nat}, +e14: {L.count(F.z_done(z), 14n) == 1n : Nat}, +held: H.Held(n, c, x6, x8, u6, u8, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), Nat.add(F.k_n(F.z_y(z)), w), G.tens(b, L.count(F.z_done(z), 14n), F.k_n(F.z_y(z))), G.heap(L.count(F.z_done(z), 12n)), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z))))), +k6: C.Clock(True{}, P.unit(Du.f_t(f)), P.full(Du.f_t(f)), F.m_time(F.z_u(z)), F.m_last(F.z_u(z)), L.count(F.z_done(z), 2n), x6, u6), +k8: C.Clock(False{}, P.unit(Du.f_t(f)), P.full(Du.f_t(f)), F.m_time(F.z_v(z)), F.m_last(F.z_v(z)), L.count(F.z_done(z), 8n), x8, u8), +b0: T.Le(Nat.add(l, Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), m)), Nat.add(Nat.add(Nat.mul(n, m), Nat.mul(5n, m)), Nat.mul(dd, m))), +b1: T.Le(l, Nat.add(Nat.add(Nat.add(Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, F.p_sand(F.z_l(z))), F.p_left(F.z_l(z))), Nat.mul(20n, F.p_sand(F.z_h(z)))), F.p_left(F.z_h(z))), Nat.mul(20n, F.p_sand(F.z_a(z)))), F.p_left(F.z_a(z))), Nat.mul(20n, F.p_sand(F.z_r(z)))), F.p_left(F.z_r(z))), Nat.mul(20n, F.p_sand(F.z_e(z)))), F.p_left(F.z_e(z))), Nat.mul(20n, F.k_n(F.z_p(z)))), Nat.mul(20n, F.k_n(F.z_y(z)))), m), Nat.mul(25n, m)), Nat.mul(dd, m)), gs)), +b3: T.Le(Nat.mul(w, Nat.mul(m, 20n)), gs), +b5: T.Le(gs, Nat.mul(5n, Nat.mul(m, 20n))), +b6: T.Le(Nat.add(Nat.add(l, Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), m)), r), Nat.add(Nat.add(Nat.add(Nat.mul(n, m), Nat.mul(c, m)), Nat.mul(5n, m)), Nat.mul(dd, m))), +m1: T.Le(1n, m), +ho: T.Le(o, Nat.mul(5n, m)), +h5: T.Le(hs, Nat.mul(5n, Nat.mul(m, 20n))), +hr: T.Le(r2, Nat.mul(120n, m)), +rise: St.OneOf(T.Le(Nat.add(r2, o), Nat.add(r, Nat.mul(5n, m))), T.Le(Nat.add(Nat.add(l, o), r2), Nat.add(Nat.mul(1116n, m), Nat.mul(dd, m)))), +cf: M.Both(St.OneOf(T.Le(Nat.add(gs, o), Nat.add(hs, Nat.mul(k9, Nat.mul(m, 20n)))), M.Both(T.Le(Nat.mul(5n, Nat.mul(m, 20n)), hs), M.Both(T.Le(n, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, F.p_sand(F.z_l(z))), F.p_left(F.z_l(z))), Nat.mul(20n, F.p_sand(F.z_h(z)))), F.p_left(F.z_h(z))), Nat.mul(20n, F.p_sand(F.z_a(z)))), F.p_left(F.z_a(z))), Nat.mul(20n, F.p_sand(F.z_r(z)))), F.p_left(F.z_r(z))), Nat.mul(20n, F.p_sand(F.z_e(z)))), F.p_left(F.z_e(z))), Nat.mul(20n, F.k_n(F.z_p(z)))), Nat.mul(20n, F.k_n(F.z_y(z)))), Nat.mul(20n, k9)), 120n)), T.Le(10n, Nat.add(k9, F.k_n(F.z_y(z))))))), St.OneOf(T.Le(Nat.add(1n, hs), Nat.mul(m, 20n)), T.Le(10n, Nat.add(k9, F.k_n(F.z_y(z))))))) -> Sigma<&2, &2, G.Mem, +h2 => Sg.Good(dd, f, m, F.after(b), Tk.z_in(z, s, k9), Nat.add(l, o), hs, r2, h2)>:
  (+cov, +full) = cf
  turn_end(dd, f, m, o, b, ck, z, l, gs, r, r2, s, k9, hs, n, c, x6, x8, u6, u8, w, e0, e2, e3, e5, e7, e8, e9, e12, e14, held, k6, k8, Ng.nums(dd, m, l, o, gs, hs, r, r2, n, c, Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, F.p_sand(F.z_l(z))), F.p_left(F.z_l(z))), Nat.mul(20n, F.p_sand(F.z_h(z)))), F.p_left(F.z_h(z))), Nat.mul(20n, F.p_sand(F.z_a(z)))), F.p_left(F.z_a(z))), Nat.mul(20n, F.p_sand(F.z_r(z)))), F.p_left(F.z_r(z))), Nat.mul(20n, F.p_sand(F.z_e(z)))), F.p_left(F.z_e(z))), Nat.mul(20n, F.k_n(F.z_p(z)))), Nat.mul(20n, F.k_n(F.z_y(z)))), w, k9, Nat.add(k9, F.k_n(F.z_y(z))), m1, ho, five_seen(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n), L.count(F.z_done(z), 0n), L.count(F.z_done(z), 3n), L.count(F.z_done(z), 9n), once(L.count(F.z_done(z), 7n), e7), once(L.count(F.z_done(z), 5n), e5), once(L.count(F.z_done(z), 0n), e0), once(L.count(F.z_done(z), 3n), e3), once(L.count(F.z_done(z), 9n), e9)), b0, b1, b3, b5, b6, h5, cov, full, hr, rise, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, F.p_sand(F.z_l(z))), F.p_left(F.z_l(z))), Nat.mul(20n, F.p_sand(F.z_h(z)))), F.p_left(F.z_h(z))), Nat.mul(20n, F.p_sand(F.z_a(z)))), F.p_left(F.z_a(z))), Nat.mul(20n, F.p_sand(F.z_r(z)))), F.p_left(F.z_r(z))), Nat.mul(20n, F.p_sand(F.z_e(z)))), F.p_left(F.z_e(z))), Nat.mul(20n, F.k_n(F.z_p(z)))), Nat.mul(20n, Nat.add(k9, F.k_n(F.z_y(z))))), more_x(F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), k9)))

def turn_know(+dd: Nat, +f: Du.Fix, +m: Nat, +o: Nat, +b: F.Beat, +ck: Nat, +z: F.Z, +l: Nat, +gs: Nat, +r: Nat, +r2: Nat, +s: F.Strip, +k9: Nat, +hs: Nat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +e0: {L.count(F.z_done(z), 0n) == 1n : Nat}, +e2: {L.count(F.z_done(z), 2n) == 1n : Nat}, +e3: {L.count(F.z_done(z), 3n) == 1n : Nat}, +e5: {L.count(F.z_done(z), 5n) == 1n : Nat}, +e7: {L.count(F.z_done(z), 7n) == 1n : Nat}, +e8: {L.count(F.z_done(z), 8n) == 1n : Nat}, +e9: {L.count(F.z_done(z), 9n) == 1n : Nat}, +e12: {L.count(F.z_done(z), 12n) == 1n : Nat}, +e14: {L.count(F.z_done(z), 14n) == 1n : Nat}, +know: G.Know(Du.f_t(f), b, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +b0: T.Le(Nat.add(l, Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), m)), Nat.add(Nat.add(Nat.mul(n, m), Nat.mul(5n, m)), Nat.mul(dd, m))), +b1: T.Le(l, Nat.add(Nat.add(Nat.add(Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, F.p_sand(F.z_l(z))), F.p_left(F.z_l(z))), Nat.mul(20n, F.p_sand(F.z_h(z)))), F.p_left(F.z_h(z))), Nat.mul(20n, F.p_sand(F.z_a(z)))), F.p_left(F.z_a(z))), Nat.mul(20n, F.p_sand(F.z_r(z)))), F.p_left(F.z_r(z))), Nat.mul(20n, F.p_sand(F.z_e(z)))), F.p_left(F.z_e(z))), Nat.mul(20n, F.k_n(F.z_p(z)))), Nat.mul(20n, F.k_n(F.z_y(z)))), m), Nat.mul(25n, m)), Nat.mul(dd, m)), gs)), +b3: T.Le(Nat.mul(w, Nat.mul(m, 20n)), gs), +b5: T.Le(gs, Nat.mul(5n, Nat.mul(m, 20n))), +b6: T.Le(Nat.add(Nat.add(l, Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), m)), r), Nat.add(Nat.add(Nat.add(Nat.mul(n, m), Nat.mul(c, m)), Nat.mul(5n, m)), Nat.mul(dd, m))), +m1: T.Le(1n, m), +ho: T.Le(o, Nat.mul(5n, m)), +h5: T.Le(hs, Nat.mul(5n, Nat.mul(m, 20n))), +hr: T.Le(r2, Nat.mul(120n, m)), +rise: St.OneOf(T.Le(Nat.add(r2, o), Nat.add(r, Nat.mul(5n, m))), T.Le(Nat.add(Nat.add(l, o), r2), Nat.add(Nat.mul(1116n, m), Nat.mul(dd, m)))), +cm: St.OneOf(M.Both(T.Le(Nat.add(gs, o), Nat.add(hs, Nat.mul(k9, Nat.mul(m, 20n)))), M.Both(St.OneOf({hs == 0n : Nat}, T.Le(Nat.add(hs, Nat.mul(k9, Nat.mul(m, 20n))), Nat.add(gs, o))), St.OneOf(T.Le(1n+hs, Nat.mul(m, 20n)), T.Le(10n, Nat.add(k9, F.k_n(F.z_y(z))))))), M.Both({hs == Nat.mul(5n, Nat.mul(m, 20n)) : Nat}, M.Both(T.Le(1n+Nat.add(Nat.mul(5n, Nat.mul(m, 20n)), Nat.mul(k9, Nat.mul(m, 20n))), Nat.add(gs, o)), T.Le(10n, Nat.add(k9, F.k_n(F.z_y(z)))))))) -> Sigma<&2, &2, G.Mem, +h2 => Sg.Good(dd, f, m, F.after(b), Tk.z_in(z, s, k9), Nat.add(l, o), hs, r2, h2)>:
  (+held, +kk) = know
  (+k6, +k8) = kk
  turn_nums(dd, f, m, o, b, ck, z, l, gs, r, r2, s, k9, hs, n, c, x6, x8, u6, u8, w, e0, e2, e3, e5, e7, e8, e9, e12, e14, held, k6, k8, b0, b1, b3, b5, b6, m1, ho, h5, hr, rise, came(m, gs, o, hs, n, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), F.k_n(F.z_p(z)), k9, F.k_n(F.z_y(z)), late_of(n, c, x6, x8, u6, u8, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), Nat.add(F.k_n(F.z_y(z)), w), G.tens(b, L.count(F.z_done(z), 14n), F.k_n(F.z_y(z))), G.heap(L.count(F.z_done(z), 12n)), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), held, tens_one(b, L.count(F.z_done(z), 14n), F.k_n(F.z_y(z)), e14), heap_two(L.count(F.z_done(z), 12n), e12)), cm))

def turn_book(+dd: Nat, +f: Du.Fix, +m: Nat, +o: Nat, +b: F.Beat, +ck: Nat, +z: F.Z, +l: Nat, +gs: Nat, +r: Nat, +r2: Nat, +s: F.Strip, +k9: Nat, +hs: Nat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +e0: {L.count(F.z_done(z), 0n) == 1n : Nat}, +e2: {L.count(F.z_done(z), 2n) == 1n : Nat}, +e3: {L.count(F.z_done(z), 3n) == 1n : Nat}, +e5: {L.count(F.z_done(z), 5n) == 1n : Nat}, +e7: {L.count(F.z_done(z), 7n) == 1n : Nat}, +e8: {L.count(F.z_done(z), 8n) == 1n : Nat}, +e9: {L.count(F.z_done(z), 9n) == 1n : Nat}, +e12: {L.count(F.z_done(z), 12n) == 1n : Nat}, +e14: {L.count(F.z_done(z), 14n) == 1n : Nat}, +know: G.Know(Du.f_t(f), b, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +book: Bk.Book(dd, m, l, gs, r, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +m1: T.Le(1n, m), +ho: T.Le(o, Nat.mul(5n, m)), +h5: T.Le(hs, Nat.mul(5n, Nat.mul(m, 20n))), +hr: T.Le(r2, Nat.mul(120n, m)), +rise: St.OneOf(T.Le(Nat.add(r2, o), Nat.add(r, Nat.mul(5n, m))), T.Le(Nat.add(Nat.add(l, o), r2), Nat.add(Nat.mul(1116n, m), Nat.mul(dd, m)))), +cm: St.OneOf(M.Both(T.Le(Nat.add(gs, o), Nat.add(hs, Nat.mul(k9, Nat.mul(m, 20n)))), M.Both(St.OneOf({hs == 0n : Nat}, T.Le(Nat.add(hs, Nat.mul(k9, Nat.mul(m, 20n))), Nat.add(gs, o))), St.OneOf(T.Le(1n+hs, Nat.mul(m, 20n)), T.Le(10n, Nat.add(k9, F.k_n(F.z_y(z))))))), M.Both({hs == Nat.mul(5n, Nat.mul(m, 20n)) : Nat}, M.Both(T.Le(1n+Nat.add(Nat.mul(5n, Nat.mul(m, 20n)), Nat.mul(k9, Nat.mul(m, 20n))), Nat.add(gs, o)), T.Le(10n, Nat.add(k9, F.k_n(F.z_y(z)))))))) -> Sigma<&2, &2, G.Mem, +h2 => Sg.Good(dd, f, m, F.after(b), Tk.z_in(z, s, k9), Nat.add(l, o), hs, r2, h2)>:
  (+b0, +g0) = book
  (+b1, +g1) = g0
  (+b2, +g2) = g1
  (+b3, +g3) = g2
  (+b4, +g4) = g3
  (+b5, +b6) = g4
  turn_know(dd, f, m, o, b, ck, z, l, gs, r, r2, s, k9, hs, n, c, x6, x8, u6, u8, w, e0, e2, e3, e5, e7, e8, e9, e12, e14, know, b0, b1, b3, b5, b6, m1, ho, h5, hr, rise, cm)

def turn_came(+dd: Nat, +f: Du.Fix, +m: Nat, +o: Nat, +b: F.Beat, +ck: Nat, +z: F.Z, +l: Nat, +gs: Nat, +r: Nat, +r2: Nat, +s: F.Strip, +k9: Nat, +hs: Nat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +e0: {L.count(F.z_done(z), 0n) == 1n : Nat}, +e2: {L.count(F.z_done(z), 2n) == 1n : Nat}, +e3: {L.count(F.z_done(z), 3n) == 1n : Nat}, +e5: {L.count(F.z_done(z), 5n) == 1n : Nat}, +e7: {L.count(F.z_done(z), 7n) == 1n : Nat}, +e8: {L.count(F.z_done(z), 8n) == 1n : Nat}, +e9: {L.count(F.z_done(z), 9n) == 1n : Nat}, +e12: {L.count(F.z_done(z), 12n) == 1n : Nat}, +e14: {L.count(F.z_done(z), 14n) == 1n : Nat}, +know: G.Know(Du.f_t(f), b, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +book: Bk.Book(dd, m, l, gs, r, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +m1: T.Le(1n, m), +ho: T.Le(o, Nat.mul(5n, m)), +cm: Sm.Came(gs, o, Nat.mul(m, 20n), k9, hs, T.Le(10n, Nat.add(k9, F.k_n(F.z_y(z))))), +g: RiseR(dd, m, o, l, r, r2)) -> Sigma<&2, &2, G.Mem, +h2 => Sg.Good(dd, f, m, F.after(b), Tk.z_in(z, s, k9), Nat.add(l, o), hs, r2, h2)>:
  (+h5, +cc) = cm
  (+hr, +ri) = g
  turn_book(dd, f, m, o, b, ck, z, l, gs, r, r2, s, k9, hs, n, c, x6, x8, u6, u8, w, e0, e2, e3, e5, e7, e8, e9, e12, e14, know, book, m1, ho, h5, hr, rise_form(dd, m, o, l, r, r2, ri), cc)

def turn_see(+dd: Nat, +f: Du.Fix, +m: Nat, +o: Nat, +b: F.Beat, +ck: Nat, +z: F.Z, +l: Nat, +gs: Nat, +r: Nat, +r2: Nat, +s: F.Strip, +k9: Nat, +hs: Nat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +know: G.Know(Du.f_t(f), b, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +book: Bk.Book(dd, m, l, gs, r, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +see: M.Both({L.count(F.z_done(z), 0n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 2n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 3n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 5n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 7n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 8n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 9n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 12n) == 1n : Nat}, {L.count(F.z_done(z), 14n) == 1n : Nat})))))))), +m1: T.Le(1n, m), +ho: T.Le(o, Nat.mul(5n, m)), +cm: Sm.Came(gs, o, Nat.mul(m, 20n), k9, hs, T.Le(10n, Nat.add(k9, F.k_n(F.z_y(z))))), +g: RiseR(dd, m, o, l, r, r2)) -> Sigma<&2, &2, G.Mem, +h2 => Sg.Good(dd, f, m, F.after(b), Tk.z_in(z, s, k9), Nat.add(l, o), hs, r2, h2)>:
  (+e0, +y0) = see
  (+e2, +y2) = y0
  (+e3, +y3) = y2
  (+e5, +y5) = y3
  (+e7, +y7) = y5
  (+e8, +y8) = y7
  (+e9, +y9) = y8
  (+e12, +e14) = y9
  turn_came(dd, f, m, o, b, ck, z, l, gs, r, r2, s, k9, hs, n, c, x6, x8, u6, u8, w, e0, e2, e3, e5, e7, e8, e9, e12, e14, know, book, m1, ho, cm, g)

def turn_good(+dd: Nat, +f: Du.Fix, +m: Nat, +o: Nat, +b: F.Beat, +ck: Nat, +z: F.Z, +l: Nat, +gs: Nat, +r: Nat, +r2: Nat, +s: F.Strip, +k9: Nat, +hs: Nat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +good: Sg.Good(dd, f, m, b, z, l, gs, r, G.Mem{n, c, x6, x8, u6, u8, w}), +see: M.Both({L.count(F.z_done(z), 0n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 2n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 3n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 5n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 7n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 8n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 9n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 12n) == 1n : Nat}, {L.count(F.z_done(z), 14n) == 1n : Nat})))))))), +m1: T.Le(1n, m), +ho: T.Le(o, Nat.mul(5n, m)), +cm: Sm.Came(gs, o, Nat.mul(m, 20n), k9, hs, T.Le(10n, Nat.add(k9, F.k_n(F.z_y(z))))), +g: RiseR(dd, m, o, l, r, r2)) -> Sigma<&2, &2, G.Mem, +h2 => Sg.Good(dd, f, m, F.after(b), Tk.z_in(z, s, k9), Nat.add(l, o), hs, r2, h2)>:
  (+know, +book) = good
  turn_see(dd, f, m, o, b, ck, z, l, gs, r, r2, s, k9, hs, n, c, x6, x8, u6, u8, w, know, book, see, m1, ho, cm, g)

def turn_h(h: G.Mem, +dd: Nat, +f: Du.Fix, +m: Nat, +o: Nat, +b: F.Beat, +ck: Nat, +z: F.Z, +l: Nat, +gs: Nat, +r: Nat, +r2: Nat, +s: F.Strip, +k9: Nat, +hs: Nat, +good: Sg.Good(dd, f, m, b, z, l, gs, r, h), +see: M.Both({L.count(F.z_done(z), 0n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 2n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 3n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 5n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 7n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 8n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 9n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 12n) == 1n : Nat}, {L.count(F.z_done(z), 14n) == 1n : Nat})))))))), +m1: T.Le(1n, m), +ho: T.Le(o, Nat.mul(5n, m)), +cm: Sm.Came(gs, o, Nat.mul(m, 20n), k9, hs, T.Le(10n, Nat.add(k9, F.k_n(F.z_y(z))))), +g: RiseR(dd, m, o, l, r, r2)) -> Sigma<&2, &2, G.Mem, +h2 => Sg.Good(dd, f, m, F.after(b), Tk.z_in(z, s, k9), Nat.add(l, o), hs, r2, h2)>:
  match h:
    case G.Mem{+n, +c, +x6, +x8, +u6, +u8, +w}:
      turn_good(dd, f, m, o, b, ck, z, l, gs, r, r2, s, k9, hs, n, c, x6, x8, u6, u8, w, good, see, m1, ho, cm, g)

def turn_at(+dd: Nat, +f: Du.Fix, +m: Nat, +o: Nat, +b: F.Beat, +ck: Nat, +z: F.Z, +l: Nat, +gs: Nat, +r: Nat, +r2: Nat, +s: F.Strip, +k9: Nat, +hs: Nat, +i: Sigma<&2, &2, G.Mem, +h => Sg.Good(dd, f, m, b, z, l, gs, r, h)>, +see: M.Both({L.count(F.z_done(z), 0n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 2n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 3n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 5n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 7n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 8n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 9n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 12n) == 1n : Nat}, {L.count(F.z_done(z), 14n) == 1n : Nat})))))))), +m1: T.Le(1n, m), +ho: T.Le(o, Nat.mul(5n, m)), +cm: Sm.Came(gs, o, Nat.mul(m, 20n), k9, hs, T.Le(10n, Nat.add(k9, F.k_n(F.z_y(z))))), +g: RiseR(dd, m, o, l, r, r2)) -> Sigma<&2, &2, G.Mem, +h2 => Sg.Good(dd, f, m, F.after(b), Tk.z_in(z, s, k9), Nat.add(l, o), hs, r2, h2)>:
  (+h, +good) = i
  turn_h(h, dd, f, m, o, b, ck, z, l, gs, r, r2, s, k9, hs, good, see, m1, ho, cm, g)

def fed_sand(+f: Du.Fix, +m: Nat, +o: Nat, +b: F.Beat, +ck: Nat, +z: F.Z, +gc: Nat, +gs: Nat, +k8: Nat, +s: F.Strip, +woke: Bool, +k9: Nat, +hc: Nat, +hs: Nat, +fe: Sm.Fed(f, m, o, b, ck, z, gc, gs, Sm.Feed{k8, s, woke, k9, hc, hs})) -> Sm.Came(gs, o, Nat.mul(m, 20n), k9, hs, T.Le(10n, Nat.add(k9, F.k_n(F.z_y(z))))):
  (+f0, +r0) = fe
  (+f1, +r1) = r0
  (+f2, +f3) = r1
  f3

def turn_par(+dd: Nat, +f: Du.Fix, +m: Nat, +o: Nat, +b: F.Beat, +ck: Nat, +z: F.Z, +l: Nat, +gs: Nat, +r: Nat, +r2: Nat, +s: F.Strip, +k9: Nat, +hs: Nat, +firm: Du.Firm(f), +pa: M.Both(T.Le(1n, m), M.Both(T.Le(o, Nat.mul(5n, m)), T.Le(ck, 19n))), +i: Sigma<&2, &2, G.Mem, +h => Sg.Good(dd, f, m, b, z, l, gs, r, h)>, +see: M.Both({L.count(F.z_done(z), 0n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 2n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 3n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 5n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 7n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 8n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 9n) == 1n : Nat}, M.Both({L.count(F.z_done(z), 12n) == 1n : Nat}, {L.count(F.z_done(z), 14n) == 1n : Nat})))))))), +cm: Sm.Came(gs, o, Nat.mul(m, 20n), k9, hs, T.Le(10n, Nat.add(k9, F.k_n(F.z_y(z))))), +g: RiseR(dd, m, o, l, r, r2)) -> Sigma<&2, &2, G.Mem, +h2 => Sg.Good(dd, f, m, F.after(b), Tk.z_in(z, s, k9), Nat.add(l, o), hs, r2, h2)>:
  (+m1, +r0) = pa
  (+ho, +hk) = r0
  turn_at(dd, f, m, o, b, ck, z, l, gs, r, r2, s, k9, hs, i, see, m1, ho, cm, g)

def turns_r(x: Sm.Spot, h: Sm.Feed, +dd: Nat, +r: Nat, +r2: Nat, +p: Sm.Par(x), +i: Sg.SandR(dd, r, x), +t: Sm.Turn(x, h), +g: RiseR(dd, Sm.s_m(x), Sm.s_owed(x), Sm.s_lag(x), r, r2)) -> Sg.SandR(dd, r2, Sm.turned(x, h)):
  match x h:
    case Sm.Spot{+f, +m, +o, +b, +ck, +z, +l, +gc, +gs} Sm.Feed{+k8, +s, +woke, +k9, +hc, +hs}:
      (+firm, +pa) = p
      (+fa, +fe) = t
      turn_par(dd, f, m, o, b, ck, z, l, gs, r, r2, s, k9, hs, firm, pa, i, seen(f, b, ck, z, fa), fed_sand(f, m, o, F.after(b), B.later(ck), z, gc, gs, k8, s, woke, k9, hc, hs, fe), g)

# FiveSeam.Turns for Sand, with what the coal half shows about the turn.
def sand_turns(~room: Sm.Spot -> Nat, +dd: Nat, +x: Sm.Spot, +h: Sm.Feed, +p: Sm.Par(x), +i: Sg.Sand(~room, dd, x), +t: Sm.Turn(x, h), +g: Rise(~room, dd, x, h)) -> Sg.Sand(~room, dd, Sm.turned(x, h)):
  turns_r(x, h, dd, room(x), room(Sm.turned(x, h)), p, i, t, g)

