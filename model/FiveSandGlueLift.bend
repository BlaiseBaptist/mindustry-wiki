import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveBoard.bend as P
import ./FiveEightGo.bend as E8
import ./FiveEnd.bend as En5
import ./FiveFacts.bend as Ff
import ./FiveLift.bend as Li
import ./FiveSandGlue.bend as G
import ./FiveSandGlueClock.bend as C
import ./FiveSandGlueHeld.bend as H
import ./FiveSixGo.bend as S6
import ./FiveSixOre.bend as So
import ./FiveSixSi.bend as Si
import ./FiveState.bend as F
import ./FiveTurns.bend as Tn
import ./Law.bend as L
import ./Machine.bend as M
import ./PhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# A visit of the unloaders 6 and 8, for the sand half.
# Written by explore/other/bend/gluez.py.

# ---- Small steps ----

def mark(i: M.Item) -> Nat:
  match i:
    case M.Coal{}:
      0n
    case M.Silicon{}:
      1n
    case M.Sand{}:
      2n

def coal_silicon(e: {M.Coal{} == M.Silicon{} : M.Item}) -> Empty:
  M.clash((%e : T.Le(mark(_), 0n)
    {==}))

def coal_sand(e: {M.Coal{} == M.Sand{} : M.Item}) -> Empty:
  M.clash((%e : T.Le(mark(_), 0n)
    {==}))

def silicon_sand(e: {M.Silicon{} == M.Sand{} : M.Item}) -> Empty:
  M.clash((%e : T.Le(mark(_), 1n)
    {==}))

def run_up(u: Nat) -> T.Le(u, C.run_on(u)):
  match u:
    case 0n:
      {==}
    case 1n++p:
      A.le_refl(1n+p)

def run_top(u: Nat, h: T.Le(u, 5n)) -> T.Le(C.run_on(u), 5n):
  match u:
    case 0n:
      {==}
    case 1n+p:
      h

def rest_top(moved: Bool) -> T.Le(C.rest_after(moved), 5n):
  match moved:
    case True{}:
      {==}
    case False{}:
      {==}

def sub_a(s: Nat, h: T.Le(1n, s)) -> T.Le(s, Nat.add(1n, Nat.sub(s, 1n))):
  match s:
    case 0n:
      Empty.absurd(T.Le(0n, Nat.add(1n, Nat.sub(0n, 1n))), M.clash(h))
    case 1n+0n:
      {==}
    case 1n+1n++p:
      A.le_refl(2n+p)

def sub_b(s: Nat, h: T.Le(1n, s)) -> T.Le(Nat.add(1n, Nat.sub(s, 1n)), s):
  match s:
    case 0n:
      Empty.absurd(T.Le(Nat.add(1n, Nat.sub(0n, 1n)), 0n), M.clash(h))
    case 1n+0n:
      {==}
    case 1n+1n++p:
      A.le_refl(2n+p)

def one_of_more(+a: Nat, +b: Nat, +h: T.Le(Nat.add(1n, a), b)) -> T.Le(1n, b):
  A.le_trans(1n, 1n+a, b, A.zero_le(a), h)

def never(+a: Nat, +h: T.Le(Nat.add(1n, a), a)) -> Empty:
  M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{0n}}], [a], (h, Unit{}), {==}))

def some_no(n: Nat, e: {Li.some(n) == False{} : Bool}) -> T.Le(n, 0n):
  match n:
    case 0n:
      {==}
    case 1n+k:
      Empty.absurd(T.Le(1n+k, 0n), A.false_true(Equal.sym(Bool, True{}, False{}, e)))

def on_arm(+three: Bool, +unit: U32, +full: U32, +m: F.Arm, +time: U32, +last: M.Item, +v: Nat, +x: Nat, +u: Nat, +mt: {F.m_time(m) == time : U32}, +ml: {F.m_last(m) == last : M.Item},
    c: C.Clock(three, unit, full, time, last, v, x, u)) -> C.Clock(three, unit, full, F.m_time(m), F.m_last(m), v, x, u):
  %Equal.sym(U32, F.m_time(m), time, mt) : C.Clock(three, unit, full, _, F.m_last(m), v, x, u)
  %Equal.sym(M.Item, F.m_last(m), last, ml) : C.Clock(three, unit, full, time, _, v, x, u)
  c

# Nothing goes from a full or empty place to another: then x isn't above y.
def below(+x: Nat, +y: Nat, +hx: T.Le(x, 10n), p: St.OneOf({x == 0n : Nat}, T.Le(10n, y))) -> T.Le(x, y):
  match p:
    case Inl{+e}:
      %Equal.sym(Nat, x, 0n, e) : T.Le(_, y)
      A.zero_le(y)
    case Inr{+h}:
      A.le_trans(x, 10n, y, hx, h)

# ---- What the invariant says of the sizes ----

def tops_in(+sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +u6: Nat, +u8: Nat, +bins: H.Bins(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve), +hu: T.Le(u6, 5n), +hv: T.Le(u8, 5n)) -> M.Both(T.Le(sh, 10n), M.Both(T.Le(sr, 10n), M.Both(T.Le(se, 10n), M.Both(T.Le(u6, 5n), T.Le(u8, 5n))))):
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
  (b3, (b9, (b12, (hu, hv))))

def pick_h(+sh: Nat, +sr: Nat, +se: Nat, +u6: Nat, +u8: Nat, +p: M.Both(T.Le(sh, 10n), M.Both(T.Le(sr, 10n), M.Both(T.Le(se, 10n), M.Both(T.Le(u6, 5n), T.Le(u8, 5n)))))) -> T.Le(sh, 10n):
  (+a0, +r0) = p
  (+a1, +r1) = r0
  (+a2, +r2) = r1
  (+a3, +r3) = r2
  a0

def top_h(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +held: H.Held(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, k, p, z, t)) -> T.Le(sh, 10n):
  (+inv, +bh) = held
  (+bins, +tl) = bh
  (+hc, +tl0) = tl
  (+hu, +hv) = tl0
  pick_h(sh, sr, se, u6, u8, tops_in(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, u6, u8, bins, hu, hv))

def pick_r(+sh: Nat, +sr: Nat, +se: Nat, +u6: Nat, +u8: Nat, +p: M.Both(T.Le(sh, 10n), M.Both(T.Le(sr, 10n), M.Both(T.Le(se, 10n), M.Both(T.Le(u6, 5n), T.Le(u8, 5n)))))) -> T.Le(sr, 10n):
  (+a0, +r0) = p
  (+a1, +r1) = r0
  (+a2, +r2) = r1
  (+a3, +r3) = r2
  a1

def top_r(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +held: H.Held(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, k, p, z, t)) -> T.Le(sr, 10n):
  (+inv, +bh) = held
  (+bins, +tl) = bh
  (+hc, +tl0) = tl
  (+hu, +hv) = tl0
  pick_r(sh, sr, se, u6, u8, tops_in(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, u6, u8, bins, hu, hv))

def pick_e(+sh: Nat, +sr: Nat, +se: Nat, +u6: Nat, +u8: Nat, +p: M.Both(T.Le(sh, 10n), M.Both(T.Le(sr, 10n), M.Both(T.Le(se, 10n), M.Both(T.Le(u6, 5n), T.Le(u8, 5n)))))) -> T.Le(se, 10n):
  (+a0, +r0) = p
  (+a1, +r1) = r0
  (+a2, +r2) = r1
  (+a3, +r3) = r2
  a2

def top_e(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +held: H.Held(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, k, p, z, t)) -> T.Le(se, 10n):
  (+inv, +bh) = held
  (+bins, +tl) = bh
  (+hc, +tl0) = tl
  (+hu, +hv) = tl0
  pick_e(sh, sr, se, u6, u8, tops_in(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, u6, u8, bins, hu, hv))

def pick_6(+sh: Nat, +sr: Nat, +se: Nat, +u6: Nat, +u8: Nat, +p: M.Both(T.Le(sh, 10n), M.Both(T.Le(sr, 10n), M.Both(T.Le(se, 10n), M.Both(T.Le(u6, 5n), T.Le(u8, 5n)))))) -> T.Le(u6, 5n):
  (+a0, +r0) = p
  (+a1, +r1) = r0
  (+a2, +r2) = r1
  (+a3, +r3) = r2
  a3

def top_6(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +held: H.Held(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, k, p, z, t)) -> T.Le(u6, 5n):
  (+inv, +bh) = held
  (+bins, +tl) = bh
  (+hc, +tl0) = tl
  (+hu, +hv) = tl0
  pick_6(sh, sr, se, u6, u8, tops_in(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, u6, u8, bins, hu, hv))

def pick_8(+sh: Nat, +sr: Nat, +se: Nat, +u6: Nat, +u8: Nat, +p: M.Both(T.Le(sh, 10n), M.Both(T.Le(sr, 10n), M.Both(T.Le(se, 10n), M.Both(T.Le(u6, 5n), T.Le(u8, 5n)))))) -> T.Le(u8, 5n):
  (+a0, +r0) = p
  (+a1, +r1) = r0
  (+a2, +r2) = r1
  (+a3, +r3) = r2
  r3

def top_8(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +held: H.Held(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, k, p, z, t)) -> T.Le(u8, 5n):
  (+inv, +bh) = held
  (+bins, +tl) = bh
  (+hc, +tl0) = tl
  (+hu, +hv) = tl0
  pick_8(sh, sr, se, u6, u8, tops_in(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, u6, u8, bins, hu, hv))

# ---- Nothing of the sort could be moved ----

def none6_by(ba: Bool, gr: Bool, br: Bool, gh: Bool, bh: Bool, +sa: Nat, +sr: Nat, +sh: Nat, +tr: T.Le(sr, 10n), +th: T.Le(sh, 10n), +ea: {Nat.is_lt(sa, 10n) == ba : Bool}, +fr: {Li.some(sr) == gr : Bool}, +er: {Nat.is_lt(sr, 10n) == br : Bool}, +fh: {Li.some(sh) == gh : Bool}, +eh: {Nat.is_lt(sh, 10n) == bh : Bool}, +no: M.No(So.can6(ba, gr, br, gh, bh))) -> St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh)))):
  match ba gr br gh bh:
    case True{} True{} True{} True{} True{}:
      Empty.absurd(St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh)))), A.false_true(Equal.sym(Bool, True{}, False{}, no)))
    case True{} True{} True{} True{} False{}:
      Empty.absurd(St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh)))), A.false_true(Equal.sym(Bool, True{}, False{}, no)))
    case True{} True{} True{} False{} True{}:
      Empty.absurd(St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh)))), A.false_true(Equal.sym(Bool, True{}, False{}, no)))
    case True{} True{} True{} False{} False{}:
      Empty.absurd(St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh)))), A.false_true(Equal.sym(Bool, True{}, False{}, no)))
    case True{} True{} False{} True{} True{}:
      Empty.absurd(St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh)))), A.false_true(Equal.sym(Bool, True{}, False{}, no)))
    case True{} True{} False{} True{} False{}:
      Empty.absurd(St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh)))), A.false_true(Equal.sym(Bool, True{}, False{}, no)))
    case True{} True{} False{} False{} True{}:
      Empty.absurd(St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh)))), A.false_true(Equal.sym(Bool, True{}, False{}, no)))
    case True{} True{} False{} False{} False{}:
      Empty.absurd(St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh)))), A.false_true(Equal.sym(Bool, True{}, False{}, no)))
    case True{} False{} True{} True{} True{}:
      Empty.absurd(St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh)))), A.false_true(Equal.sym(Bool, True{}, False{}, no)))
    case True{} False{} True{} True{} False{}:
      Empty.absurd(St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh)))), A.false_true(Equal.sym(Bool, True{}, False{}, no)))
    case True{} False{} True{} False{} True{}:
      Inl{(some_no(sh, fh), some_no(sr, fr))}
    case True{} False{} True{} False{} False{}:
      Inl{(some_no(sh, fh), some_no(sr, fr))}
    case True{} False{} False{} True{} True{}:
      Empty.absurd(St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh)))), A.false_true(Equal.sym(Bool, True{}, False{}, no)))
    case True{} False{} False{} True{} False{}:
      Empty.absurd(St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh)))), A.false_true(Equal.sym(Bool, True{}, False{}, no)))
    case True{} False{} False{} False{} True{}:
      Inl{(some_no(sh, fh), some_no(sr, fr))}
    case True{} False{} False{} False{} False{}:
      Inl{(some_no(sh, fh), some_no(sr, fr))}
    case False{} True{} True{} True{} True{}:
      Empty.absurd(St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh)))), A.false_true(Equal.sym(Bool, True{}, False{}, no)))
    case False{} True{} True{} True{} False{}:
      Empty.absurd(St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh)))), A.false_true(Equal.sym(Bool, True{}, False{}, no)))
    case False{} True{} True{} False{} True{}:
      Empty.absurd(St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh)))), A.false_true(Equal.sym(Bool, True{}, False{}, no)))
    case False{} True{} True{} False{} False{}:
      Inr{(A.le_of_lt_false(sa, 10n, ea), (A.le_trans(sh, 0n, sr, some_no(sh, fh), A.zero_le(sr)), A.le_trans(sr, 10n, sh, tr, A.le_of_lt_false(sh, 10n, eh))))}
    case False{} True{} False{} True{} True{}:
      Empty.absurd(St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh)))), A.false_true(Equal.sym(Bool, True{}, False{}, no)))
    case False{} True{} False{} True{} False{}:
      Inr{(A.le_of_lt_false(sa, 10n, ea), (A.le_trans(sh, 10n, sr, th, A.le_of_lt_false(sr, 10n, er)), A.le_trans(sr, 10n, sh, tr, A.le_of_lt_false(sh, 10n, eh))))}
    case False{} True{} False{} False{} True{}:
      Empty.absurd(St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh)))), A.false_true(Equal.sym(Bool, True{}, False{}, no)))
    case False{} True{} False{} False{} False{}:
      Inr{(A.le_of_lt_false(sa, 10n, ea), (A.le_trans(sh, 0n, sr, some_no(sh, fh), A.zero_le(sr)), A.le_trans(sr, 10n, sh, tr, A.le_of_lt_false(sh, 10n, eh))))}
    case False{} False{} True{} True{} True{}:
      Empty.absurd(St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh)))), A.false_true(Equal.sym(Bool, True{}, False{}, no)))
    case False{} False{} True{} True{} False{}:
      Empty.absurd(St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh)))), A.false_true(Equal.sym(Bool, True{}, False{}, no)))
    case False{} False{} True{} False{} True{}:
      Inl{(some_no(sh, fh), some_no(sr, fr))}
    case False{} False{} True{} False{} False{}:
      Inl{(some_no(sh, fh), some_no(sr, fr))}
    case False{} False{} False{} True{} True{}:
      Inr{(A.le_of_lt_false(sa, 10n, ea), (A.le_trans(sh, 10n, sr, th, A.le_of_lt_false(sr, 10n, er)), A.le_trans(sr, 0n, sh, some_no(sr, fr), A.zero_le(sh))))}
    case False{} False{} False{} True{} False{}:
      Inr{(A.le_of_lt_false(sa, 10n, ea), (A.le_trans(sh, 10n, sr, th, A.le_of_lt_false(sr, 10n, er)), A.le_trans(sr, 0n, sh, some_no(sr, fr), A.zero_le(sh))))}
    case False{} False{} False{} False{} True{}:
      Inl{(some_no(sh, fh), some_no(sr, fr))}
    case False{} False{} False{} False{} False{}:
      Inl{(some_no(sh, fh), some_no(sr, fr))}

# No sand could be moved.
def none6(+sa: Nat, +sr: Nat, +sh: Nat, +tr: T.Le(sr, 10n), +th: T.Le(sh, 10n), +no: M.No(So.can6(Nat.is_lt(sa, 10n), Li.some(sr), Nat.is_lt(sr, 10n), Li.some(sh), Nat.is_lt(sh, 10n)))) -> St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh)))):
  none6_by(Nat.is_lt(sa, 10n), Li.some(sr), Nat.is_lt(sr, 10n), Li.some(sh), Nat.is_lt(sh, 10n), sa, sr, sh, tr, th, {==}, {==}, {==}, {==}, {==}, no)

def none8(+sh: Nat, +sr: Nat, +se: Nat, +tr: T.Le(sr, 10n), +th: T.Le(sh, 10n), +te: T.Le(se, 10n), +no: M.Both(St.OneOf({sr == 0n : Nat}, T.Le(10n, sh)), M.Both(St.OneOf({sr == 0n : Nat}, T.Le(10n, se)), M.Both(St.OneOf({sh == 0n : Nat}, T.Le(10n, sr)), M.Both(St.OneOf({sh == 0n : Nat}, T.Le(10n, se)), M.Both(St.OneOf({se == 0n : Nat}, T.Le(10n, sr)), St.OneOf({se == 0n : Nat}, T.Le(10n, sh)))))))) -> M.Both(T.Le(sh, sr), M.Both(T.Le(sr, sh), M.Both(T.Le(sr, se), T.Le(se, sr)))):
  (+i0, +r0) = no
  (+i1, +r1) = r0
  (+i2, +r2) = r1
  (+i3, +r3) = r2
  (+i4, +i5) = r3
  (below(sh, sr, th, i2), (below(sr, sh, tr, i0), (below(sr, se, tr, i1), below(se, sr, te, i4))))

# ---- Unloader 6, on numbers ----

def wait6(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +m: F.Arm, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +e0: {vu == 0n : Nat}, +ok: M.Yes(U32.is_lt((F.m_time(u) + P.unit(tm) : U32), P.full(tm))), +mt: {F.m_time(m) == (F.m_time(u) + P.unit(tm) : U32) : U32}, +ml: {F.m_last(m) == F.m_last(u) : M.Item}) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, m, 1n+vu, o, vo}, 0n, 0n):
  (+held, +kk) = know
  (+k6, +k8) = kk
  +k0 = {(%e0 : C.Clock(True{}, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), _, x6, u6)
    k6) : C.Clock(True{}, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), 0n, x6, u6)}
  (G.Mem{n, c, x6, x8, C.run_on(u6), u8, w}, ((H.calm(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, n, c, x6, x8, C.run_on(u6), u8, held, A.le_refl(n), A.le_refl(c), A.le_refl(x6), A.le_refl(x8), run_up(u6), A.le_refl(u8), run_top(u6, top_6(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, held)), top_8(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, held)), (on_arm(True{}, P.unit(tm), P.full(tm), m, (F.m_time(u) + P.unit(tm) : U32), F.m_last(u), 1n+vu, x6, C.run_on(u6), mt, ml, C.waits(True{}, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), x6, u6, vu, C.speed(tm), k0, ok)), k8)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.K{0n}}}, [], [sl, fl, sh, fh, sa, fa, sr, fr, se, fe, q, y], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==}), T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==})))))))))))

def near6(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +m: F.Arm, +moved: Bool, +next: M.Item, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +e0: {vu == 0n : Nat}, +g: M.No(U32.is_lt((F.m_time(u) + P.unit(tm) : U32), P.full(tm))), +mt: {F.m_time(m) == C.left_on(moved, (F.m_time(u) + P.unit(tm) : U32), P.full(tm)) : U32}, +ml: {F.m_last(m) == next : M.Item}, +why: T.Le(1n+Tn.away(True{}, next, M.Sand{}), Tn.away(True{}, F.m_last(u), M.Sand{}))) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, m, 1n+vu, o, vo}, 0n, 0n):
  (+held, +kk) = know
  (+k6, +k8) = kk
  +k0 = {(%e0 : C.Clock(True{}, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), _, x6, u6)
    k6) : C.Clock(True{}, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), 0n, x6, u6)}
  (G.Mem{n, c, x6, x8, C.rest_after(moved), u8, w}, ((H.calm(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, n, c, x6, x8, C.rest_after(moved), u8, held, A.le_refl(n), A.le_refl(c), A.le_refl(x6), A.le_refl(x8), A.le_trans(u6, 0n, C.rest_after(moved), C.rested(True{}, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), x6, u6, C.speed(tm), k0, g), A.zero_le(C.rest_after(moved))), A.le_refl(u8), rest_top(moved), top_8(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, held)), (on_arm(True{}, P.unit(tm), P.full(tm), m, C.left_on(moved, (F.m_time(u) + P.unit(tm) : U32), P.full(tm)), next, 1n+vu, x6, C.rest_after(moved), mt, ml, C.nearer(True{}, moved, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), next, x6, u6, vu, C.speed(tm), k0, g, why)), k8)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.K{0n}}}, [], [sl, fl, sh, fh, sa, fa, sr, fr, se, fe, q, y], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==}), T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==})))))))))))

def none_at6(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +held: H.Held(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t), +why: St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh))))) -> H.Held(n, c, 17n, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t):
  H.six_no(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, 17n, held, {==}, why)

def over6(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +m: F.Arm, +moved: Bool, +next: M.Item, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +e0: {vu == 0n : Nat}, +g: M.No(U32.is_lt((F.m_time(u) + P.unit(tm) : U32), P.full(tm))), +mt: {F.m_time(m) == C.left_on(moved, (F.m_time(u) + P.unit(tm) : U32), P.full(tm)) : U32}, +ml: {F.m_last(m) == next : M.Item}, +why: St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh))))) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, m, 1n+vu, o, vo}, 0n, 0n):
  (+held, +kk) = know
  (+k6, +k8) = kk
  +k0 = {(%e0 : C.Clock(True{}, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), _, x6, u6)
    k6) : C.Clock(True{}, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), 0n, x6, u6)}
  +h2 = {none_at6(tm, b, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo, held, why) : H.Held(n, c, 17n, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t)}
  (G.Mem{n, c, 17n, x8, C.rest_after(moved), u8, w}, ((H.calm(n, c, 17n, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, n, c, 17n, x8, C.rest_after(moved), u8, h2, A.le_refl(n), A.le_refl(c), A.le_refl(17n), A.le_refl(x8), A.le_trans(u6, 0n, C.rest_after(moved), C.rested(True{}, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), x6, u6, C.speed(tm), k0, g), A.zero_le(C.rest_after(moved))), A.le_refl(u8), rest_top(moved), top_8(n, c, 17n, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, h2)), (on_arm(True{}, P.unit(tm), P.full(tm), m, C.left_on(moved, (F.m_time(u) + P.unit(tm) : U32), P.full(tm)), next, 1n+vu, C.turns(True{}), C.rest_after(moved), mt, ml, C.again(True{}, moved, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), next, x6, u6, vu, C.speed(tm), k0, g)), k8)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.K{0n}}}, [], [sl, fl, sh, fh, sa, fa, sr, fr, se, fe, q, y], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==}), T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==})))))))))))

# A step that left the sand alone: sand is nearer, or it had its turn and there was none to move.
def other6(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +m: F.Arm, +moved: Bool, +next: M.Item, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +e0: {vu == 0n : Nat}, +g: M.No(U32.is_lt((F.m_time(u) + P.unit(tm) : U32), P.full(tm))), +mt: {F.m_time(m) == C.left_on(moved, (F.m_time(u) + P.unit(tm) : U32), P.full(tm)) : U32}, +ml: {F.m_last(m) == next : M.Item}, why: St.OneOf(T.Le(1n+Tn.away(True{}, next, M.Sand{}), Tn.away(True{}, F.m_last(u), M.Sand{})), St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh)))))) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, m, 1n+vu, o, vo}, 0n, 0n):
  match why:
    case Inl{+ok}:
      near6(tm, b, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo, m, moved, next, know, e0, g, mt, ml, ok)
    case Inr{+ok}:
      over6(tm, b, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo, m, moved, next, know, e0, g, mt, ml, ok)

def pass6_in(-Near: Data, +sa: Nat, +sh: Nat, +sr: Nat, +se: Nat, +th: T.Le(sh, 10n), +tr: T.Le(sr, 10n), +te: T.Le(se, 10n), h: St.OneOf(Near, M.No(So.can6(Nat.is_lt(sa, 10n), Li.some(sr), Nat.is_lt(sr, 10n), Li.some(sh), Nat.is_lt(sh, 10n))))) -> St.OneOf(Near, St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh))))):
  match h:
    case Inl{w}:
      Inl{w}
    case Inr{+w}:
      Inr{none6(sa, sr, sh, tr, th, w)}

def pass6(-Near: Data, +tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), h: St.OneOf(Near, M.No(So.can6(Nat.is_lt(sa, 10n), Li.some(sr), Nat.is_lt(sr, 10n), Li.some(sh), Nat.is_lt(sh, 10n))))) -> St.OneOf(Near, St.OneOf(M.Both(T.Le(sh, 0n), T.Le(sr, 0n)), M.Both(T.Le(10n, sa), M.Both(T.Le(sh, sr), T.Le(sr, sh))))):
  (+held, +kk) = know
  (+k6, +k8) = kk
  pass6_in(Near, sa, sh, sr, se, top_h(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, held), top_r(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, held), top_e(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, held), h)

# 6 moves one sand from H to A.
def sand6_ha(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +m: F.Arm, +g_: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +e0: {vu == 0n : Nat}, +g: M.No(U32.is_lt((F.m_time(u) + P.unit(tm) : U32), P.full(tm))), +mt: {F.m_time(m) == C.left_on(True{}, (F.m_time(u) + P.unit(tm) : U32), P.full(tm)) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +g0: T.Le(sh, Nat.add(1n, g_)), +g1: T.Le(Nat.add(1n, g_), sh), +h0: T.Le(Nat.add(1n, sa), 10n), +h1: T.Le(sr, sh)) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}, G.See{sl, fl, vl, g_, fh, vh, Nat.add(1n, sa), fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, m, 1n+vu, o, vo}, 0n, 0n):
  (+held, +kk) = know
  (+k6, +k8) = kk
  +k0 = {(%e0 : C.Clock(True{}, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), _, x6, u6)
    k6) : C.Clock(True{}, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), 0n, x6, u6)}
  (G.Mem{n, c, 17n, x8, 5n, u8, w}, ((H.six_ha(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, g_, held, g0, g1, h0, h1, C.rested(True{}, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), x6, u6, C.speed(tm), k0, g)), (on_arm(True{}, P.unit(tm), P.full(tm), m, C.left_on(True{}, (F.m_time(u) + P.unit(tm) : U32), P.full(tm)), M.Sand{}, 1n+vu, C.turns(True{}), 5n, mt, ml, C.again(True{}, True{}, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), M.Sand{}, x6, u6, vu, C.speed(tm), k0, g)), k8)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{12n}}}, T.V{3n}}, T.Times{20n, T.Plus{T.K{1n}, T.V{4n}}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.K{0n}}}, [T.Claim{T.Times{20n, T.V{2n}}, T.Times{20n, T.Plus{T.K{1n}, T.V{12n}}}}], [sl, fl, sh, fh, sa, fa, sr, fr, se, fe, q, y, g_], (A.mul_le_mul_l(20n, sh, Nat.add(1n, g_), g0), Unit{}), {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==}), T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==})))))))))))

# 6 moves one sand from R to A.
def sand6_ra(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +m: F.Arm, +g_: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +e0: {vu == 0n : Nat}, +g: M.No(U32.is_lt((F.m_time(u) + P.unit(tm) : U32), P.full(tm))), +mt: {F.m_time(m) == C.left_on(True{}, (F.m_time(u) + P.unit(tm) : U32), P.full(tm)) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +g0: T.Le(sr, Nat.add(1n, g_)), +g1: T.Le(Nat.add(1n, g_), sr), +h0: T.Le(Nat.add(1n, sa), 10n), +h1: T.Le(sh, sr)) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}, G.See{sl, fl, vl, sh, fh, vh, Nat.add(1n, sa), fa, va, g_, fr, vr, se, fe, ve, q, y, vy, vp, t, m, 1n+vu, o, vo}, 0n, 0n):
  (+held, +kk) = know
  (+k6, +k8) = kk
  +k0 = {(%e0 : C.Clock(True{}, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), _, x6, u6)
    k6) : C.Clock(True{}, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), 0n, x6, u6)}
  (G.Mem{n, c, 17n, x8, 5n, u8, w}, ((H.six_ra(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, g_, held, g0, g1, h0, h1, C.rested(True{}, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), x6, u6, C.speed(tm), k0, g)), (on_arm(True{}, P.unit(tm), P.full(tm), m, C.left_on(True{}, (F.m_time(u) + P.unit(tm) : U32), P.full(tm)), M.Sand{}, 1n+vu, C.turns(True{}), 5n, mt, ml, C.again(True{}, True{}, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), M.Sand{}, x6, u6, vu, C.speed(tm), k0, g)), k8)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.Plus{T.K{1n}, T.V{4n}}}}, T.V{5n}}, T.Times{20n, T.V{12n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.K{0n}}}, [T.Claim{T.Times{20n, T.V{6n}}, T.Times{20n, T.Plus{T.K{1n}, T.V{12n}}}}], [sl, fl, sh, fh, sa, fa, sr, fr, se, fe, q, y, g_], (A.mul_le_mul_l(20n, sr, Nat.add(1n, g_), g0), Unit{}), {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==}), T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==})))))))))))

# 6 moves one sand from H to R.
def sand6_hr(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +m: F.Arm, +g_: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +e0: {vu == 0n : Nat}, +g: M.No(U32.is_lt((F.m_time(u) + P.unit(tm) : U32), P.full(tm))), +mt: {F.m_time(m) == C.left_on(True{}, (F.m_time(u) + P.unit(tm) : U32), P.full(tm)) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +g0: T.Le(sh, Nat.add(1n, g_)), +g1: T.Le(Nat.add(1n, g_), sh), +h0: T.Le(Nat.add(1n, sr), 10n), +h1: T.Le(Nat.add(1n, sr), sh), +d0: St.OneOf(T.Le(10n, sa), T.Le(sr, 0n))) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}, G.See{sl, fl, vl, g_, fh, vh, sa, fa, va, Nat.add(1n, sr), fr, vr, se, fe, ve, q, y, vy, vp, t, m, 1n+vu, o, vo}, 0n, 0n):
  (+held, +kk) = know
  (+k6, +k8) = kk
  +k0 = {(%e0 : C.Clock(True{}, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), _, x6, u6)
    k6) : C.Clock(True{}, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), 0n, x6, u6)}
  (G.Mem{n, c, 17n, x8, 5n, u8, w}, ((H.six_hr(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, g_, held, g0, g1, h0, h1, C.rested(True{}, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), x6, u6, C.speed(tm), k0, g), d0), (on_arm(True{}, P.unit(tm), P.full(tm), m, C.left_on(True{}, (F.m_time(u) + P.unit(tm) : U32), P.full(tm)), M.Sand{}, 1n+vu, C.turns(True{}), 5n, mt, ml, C.again(True{}, True{}, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), M.Sand{}, x6, u6, vu, C.speed(tm), k0, g)), k8)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{12n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.Plus{T.K{1n}, T.V{6n}}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.K{0n}}}, [T.Claim{T.Times{20n, T.V{2n}}, T.Times{20n, T.Plus{T.K{1n}, T.V{12n}}}}], [sl, fl, sh, fh, sa, fa, sr, fr, se, fe, q, y, g_], (A.mul_le_mul_l(20n, sh, Nat.add(1n, g_), g0), Unit{}), {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==}), T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==})))))))))))

# 6 moves one sand from R to H.
def sand6_rh(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +m: F.Arm, +g_: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +e0: {vu == 0n : Nat}, +g: M.No(U32.is_lt((F.m_time(u) + P.unit(tm) : U32), P.full(tm))), +mt: {F.m_time(m) == C.left_on(True{}, (F.m_time(u) + P.unit(tm) : U32), P.full(tm)) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +g0: T.Le(sr, Nat.add(1n, g_)), +g1: T.Le(Nat.add(1n, g_), sr), +h0: T.Le(Nat.add(1n, sh), 10n), +h1: T.Le(Nat.add(1n, sh), sr), +d0: St.OneOf(T.Le(10n, sa), T.Le(sh, 0n))) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}, G.See{sl, fl, vl, Nat.add(1n, sh), fh, vh, sa, fa, va, g_, fr, vr, se, fe, ve, q, y, vy, vp, t, m, 1n+vu, o, vo}, 0n, 0n):
  (+held, +kk) = know
  (+k6, +k8) = kk
  +k0 = {(%e0 : C.Clock(True{}, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), _, x6, u6)
    k6) : C.Clock(True{}, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), 0n, x6, u6)}
  (G.Mem{n, c, 17n, x8, 5n, u8, w}, ((H.six_rh(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, g_, held, g0, g1, h0, h1, C.rested(True{}, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), x6, u6, C.speed(tm), k0, g), d0), (on_arm(True{}, P.unit(tm), P.full(tm), m, C.left_on(True{}, (F.m_time(u) + P.unit(tm) : U32), P.full(tm)), M.Sand{}, 1n+vu, C.turns(True{}), 5n, mt, ml, C.again(True{}, True{}, P.unit(tm), P.full(tm), F.m_time(u), F.m_last(u), M.Sand{}, x6, u6, vu, C.speed(tm), k0, g)), k8)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.Plus{T.K{1n}, T.V{2n}}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{12n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.K{0n}}}, [T.Claim{T.Times{20n, T.V{6n}}, T.Times{20n, T.Plus{T.K{1n}, T.V{12n}}}}], [sl, fl, sh, fh, sa, fa, sr, fr, se, fe, q, y, g_], (A.mul_le_mul_l(20n, sr, Nat.add(1n, g_), g0), Unit{}), {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==}), T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==})))))))))))

# ---- Unloader 8, on numbers ----

def wait8(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +m: F.Arm, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +e0: {vo == 0n : Nat}, +ok: M.Yes(U32.is_lt((F.m_time(o) + P.unit(tm) : U32), P.full(tm))), +mt: {F.m_time(m) == (F.m_time(o) + P.unit(tm) : U32) : U32}, +ml: {F.m_last(m) == F.m_last(o) : M.Item}) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, m, 1n+vo}, 0n, 0n):
  (+held, +kk) = know
  (+k6, +k8) = kk
  +k0 = {(%e0 : C.Clock(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), _, x8, u8)
    k8) : C.Clock(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), 0n, x8, u8)}
  (G.Mem{n, c, x6, x8, u6, C.run_on(u8), w}, ((H.calm(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, n, c, x6, x8, u6, C.run_on(u8), held, A.le_refl(n), A.le_refl(c), A.le_refl(x6), A.le_refl(x8), A.le_refl(u6), run_up(u8), top_6(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, held), run_top(u8, top_8(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, held))), (k6, on_arm(False{}, P.unit(tm), P.full(tm), m, (F.m_time(o) + P.unit(tm) : U32), F.m_last(o), 1n+vo, x8, C.run_on(u8), mt, ml, C.waits(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), x8, u8, vo, C.speed(tm), k0, ok)))), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.K{0n}}}, [], [sl, fl, sh, fh, sa, fa, sr, fr, se, fe, q, y], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==}), T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==})))))))))))

def near8(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +m: F.Arm, +moved: Bool, +next: M.Item, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +e0: {vo == 0n : Nat}, +g: M.No(U32.is_lt((F.m_time(o) + P.unit(tm) : U32), P.full(tm))), +mt: {F.m_time(m) == C.left_on(moved, (F.m_time(o) + P.unit(tm) : U32), P.full(tm)) : U32}, +ml: {F.m_last(m) == next : M.Item}, +why: T.Le(1n+Tn.away(False{}, next, M.Sand{}), Tn.away(False{}, F.m_last(o), M.Sand{}))) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, m, 1n+vo}, 0n, 0n):
  (+held, +kk) = know
  (+k6, +k8) = kk
  +k0 = {(%e0 : C.Clock(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), _, x8, u8)
    k8) : C.Clock(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), 0n, x8, u8)}
  (G.Mem{n, c, x6, x8, u6, C.rest_after(moved), w}, ((H.calm(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, n, c, x6, x8, u6, C.rest_after(moved), held, A.le_refl(n), A.le_refl(c), A.le_refl(x6), A.le_refl(x8), A.le_refl(u6), A.le_trans(u8, 0n, C.rest_after(moved), C.rested(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), x8, u8, C.speed(tm), k0, g), A.zero_le(C.rest_after(moved))), top_6(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, held), rest_top(moved)), (k6, on_arm(False{}, P.unit(tm), P.full(tm), m, C.left_on(moved, (F.m_time(o) + P.unit(tm) : U32), P.full(tm)), next, 1n+vo, x8, C.rest_after(moved), mt, ml, C.nearer(False{}, moved, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), next, x8, u8, vo, C.speed(tm), k0, g, why)))), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.K{0n}}}, [], [sl, fl, sh, fh, sa, fa, sr, fr, se, fe, q, y], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==}), T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==})))))))))))

def none_at8(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +held: H.Held(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t), +why: M.Both(T.Le(sh, sr), M.Both(T.Le(sr, sh), M.Both(T.Le(sr, se), T.Le(se, sr))))) -> H.Held(n, c, x6, 11n, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t):
  (+w0, +z0) = why
  (+w1, +z1) = z0
  (+w2, +w3) = z1
  H.eight_no(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, 11n, held, {==}, w0, w1, w2, w3)

def over8(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +m: F.Arm, +moved: Bool, +next: M.Item, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +e0: {vo == 0n : Nat}, +g: M.No(U32.is_lt((F.m_time(o) + P.unit(tm) : U32), P.full(tm))), +mt: {F.m_time(m) == C.left_on(moved, (F.m_time(o) + P.unit(tm) : U32), P.full(tm)) : U32}, +ml: {F.m_last(m) == next : M.Item}, +why: M.Both(T.Le(sh, sr), M.Both(T.Le(sr, sh), M.Both(T.Le(sr, se), T.Le(se, sr))))) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, m, 1n+vo}, 0n, 0n):
  (+held, +kk) = know
  (+k6, +k8) = kk
  +k0 = {(%e0 : C.Clock(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), _, x8, u8)
    k8) : C.Clock(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), 0n, x8, u8)}
  +h2 = {none_at8(tm, b, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo, held, why) : H.Held(n, c, x6, 11n, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t)}
  (G.Mem{n, c, x6, 11n, u6, C.rest_after(moved), w}, ((H.calm(n, c, x6, 11n, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, n, c, x6, 11n, u6, C.rest_after(moved), h2, A.le_refl(n), A.le_refl(c), A.le_refl(x6), A.le_refl(11n), A.le_refl(u6), A.le_trans(u8, 0n, C.rest_after(moved), C.rested(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), x8, u8, C.speed(tm), k0, g), A.zero_le(C.rest_after(moved))), top_6(n, c, x6, 11n, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, h2), rest_top(moved)), (k6, on_arm(False{}, P.unit(tm), P.full(tm), m, C.left_on(moved, (F.m_time(o) + P.unit(tm) : U32), P.full(tm)), next, 1n+vo, C.turns(False{}), C.rest_after(moved), mt, ml, C.again(False{}, moved, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), next, x8, u8, vo, C.speed(tm), k0, g)))), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.K{0n}}}, [], [sl, fl, sh, fh, sa, fa, sr, fr, se, fe, q, y], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==}), T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==})))))))))))

# A step that left the sand alone: sand is nearer, or it had its turn and there was none to move.
def other8(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +m: F.Arm, +moved: Bool, +next: M.Item, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +e0: {vo == 0n : Nat}, +g: M.No(U32.is_lt((F.m_time(o) + P.unit(tm) : U32), P.full(tm))), +mt: {F.m_time(m) == C.left_on(moved, (F.m_time(o) + P.unit(tm) : U32), P.full(tm)) : U32}, +ml: {F.m_last(m) == next : M.Item}, why: St.OneOf(T.Le(1n+Tn.away(False{}, next, M.Sand{}), Tn.away(False{}, F.m_last(o), M.Sand{})), M.Both(T.Le(sh, sr), M.Both(T.Le(sr, sh), M.Both(T.Le(sr, se), T.Le(se, sr)))))) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, m, 1n+vo}, 0n, 0n):
  match why:
    case Inl{+ok}:
      near8(tm, b, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo, m, moved, next, know, e0, g, mt, ml, ok)
    case Inr{+ok}:
      over8(tm, b, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo, m, moved, next, know, e0, g, mt, ml, ok)

def pass8_in(-Near: Data, +sa: Nat, +sh: Nat, +sr: Nat, +se: Nat, +th: T.Le(sh, 10n), +tr: T.Le(sr, 10n), +te: T.Le(se, 10n), h: St.OneOf(Near, M.Both(St.OneOf({sr == 0n : Nat}, T.Le(10n, sh)), M.Both(St.OneOf({sr == 0n : Nat}, T.Le(10n, se)), M.Both(St.OneOf({sh == 0n : Nat}, T.Le(10n, sr)), M.Both(St.OneOf({sh == 0n : Nat}, T.Le(10n, se)), M.Both(St.OneOf({se == 0n : Nat}, T.Le(10n, sr)), St.OneOf({se == 0n : Nat}, T.Le(10n, sh))))))))) -> St.OneOf(Near, M.Both(T.Le(sh, sr), M.Both(T.Le(sr, sh), M.Both(T.Le(sr, se), T.Le(se, sr))))):
  match h:
    case Inl{w}:
      Inl{w}
    case Inr{+w}:
      Inr{none8(sh, sr, se, tr, th, te, w)}

def pass8(-Near: Data, +tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), h: St.OneOf(Near, M.Both(St.OneOf({sr == 0n : Nat}, T.Le(10n, sh)), M.Both(St.OneOf({sr == 0n : Nat}, T.Le(10n, se)), M.Both(St.OneOf({sh == 0n : Nat}, T.Le(10n, sr)), M.Both(St.OneOf({sh == 0n : Nat}, T.Le(10n, se)), M.Both(St.OneOf({se == 0n : Nat}, T.Le(10n, sr)), St.OneOf({se == 0n : Nat}, T.Le(10n, sh))))))))) -> St.OneOf(Near, M.Both(T.Le(sh, sr), M.Both(T.Le(sr, sh), M.Both(T.Le(sr, se), T.Le(se, sr))))):
  (+held, +kk) = know
  (+k6, +k8) = kk
  pass8_in(Near, sa, sh, sr, se, top_h(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, held), top_r(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, held), top_e(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, held), h)

# 8 moves one sand from H to R.
def sand8_hr(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +m: F.Arm, +g_: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +e0: {vo == 0n : Nat}, +g: M.No(U32.is_lt((F.m_time(o) + P.unit(tm) : U32), P.full(tm))), +mt: {F.m_time(m) == C.left_on(True{}, (F.m_time(o) + P.unit(tm) : U32), P.full(tm)) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +g0: T.Le(sh, Nat.add(1n, g_)), +g1: T.Le(Nat.add(1n, g_), sh), +h0: T.Le(Nat.add(1n, sr), 10n), +h1: T.Le(Nat.add(1n, sr), sh), +h2: T.Le(se, sh), +h3: T.Le(sr, se)) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}, G.See{sl, fl, vl, g_, fh, vh, sa, fa, va, Nat.add(1n, sr), fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, m, 1n+vo}, 0n, 0n):
  (+held, +kk) = know
  (+k6, +k8) = kk
  +k0 = {(%e0 : C.Clock(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), _, x8, u8)
    k8) : C.Clock(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), 0n, x8, u8)}
  (G.Mem{n, c, x6, 11n, u6, 5n, w}, ((H.eight_hr(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, g_, held, g0, g1, h0, h1, h2, h3, C.rested(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), x8, u8, C.speed(tm), k0, g)), (k6, on_arm(False{}, P.unit(tm), P.full(tm), m, C.left_on(True{}, (F.m_time(o) + P.unit(tm) : U32), P.full(tm)), M.Sand{}, 1n+vo, C.turns(False{}), 5n, mt, ml, C.again(False{}, True{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), M.Sand{}, x8, u8, vo, C.speed(tm), k0, g)))), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{12n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.Plus{T.K{1n}, T.V{6n}}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.K{0n}}}, [T.Claim{T.Times{20n, T.V{2n}}, T.Times{20n, T.Plus{T.K{1n}, T.V{12n}}}}], [sl, fl, sh, fh, sa, fa, sr, fr, se, fe, q, y, g_], (A.mul_le_mul_l(20n, sh, Nat.add(1n, g_), g0), Unit{}), {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==}), T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==})))))))))))

# 8 moves one sand from H to E.
def sand8_he(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +m: F.Arm, +g_: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +e0: {vo == 0n : Nat}, +g: M.No(U32.is_lt((F.m_time(o) + P.unit(tm) : U32), P.full(tm))), +mt: {F.m_time(m) == C.left_on(True{}, (F.m_time(o) + P.unit(tm) : U32), P.full(tm)) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +g0: T.Le(sh, Nat.add(1n, g_)), +g1: T.Le(Nat.add(1n, g_), sh), +h0: T.Le(Nat.add(1n, se), 10n), +h1: T.Le(Nat.add(1n, se), sh), +h2: T.Le(sr, sh), +h3: T.Le(se, sr)) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}, G.See{sl, fl, vl, g_, fh, vh, sa, fa, va, sr, fr, vr, Nat.add(1n, se), fe, ve, q, y, vy, vp, t, u, vu, m, 1n+vo}, 0n, 0n):
  (+held, +kk) = know
  (+k6, +k8) = kk
  +k0 = {(%e0 : C.Clock(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), _, x8, u8)
    k8) : C.Clock(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), 0n, x8, u8)}
  (G.Mem{n, c, x6, 11n, u6, 5n, w}, ((H.eight_he(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, g_, held, g0, g1, h0, h1, h2, h3, C.rested(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), x8, u8, C.speed(tm), k0, g)), (k6, on_arm(False{}, P.unit(tm), P.full(tm), m, C.left_on(True{}, (F.m_time(o) + P.unit(tm) : U32), P.full(tm)), M.Sand{}, 1n+vo, C.turns(False{}), 5n, mt, ml, C.again(False{}, True{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), M.Sand{}, x8, u8, vo, C.speed(tm), k0, g)))), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{12n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.Plus{T.K{1n}, T.V{8n}}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.K{0n}}}, [T.Claim{T.Times{20n, T.V{2n}}, T.Times{20n, T.Plus{T.K{1n}, T.V{12n}}}}], [sl, fl, sh, fh, sa, fa, sr, fr, se, fe, q, y, g_], (A.mul_le_mul_l(20n, sh, Nat.add(1n, g_), g0), Unit{}), {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==}), T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==})))))))))))

# 8 moves one sand from R to H.
def sand8_rh(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +m: F.Arm, +g_: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +e0: {vo == 0n : Nat}, +g: M.No(U32.is_lt((F.m_time(o) + P.unit(tm) : U32), P.full(tm))), +mt: {F.m_time(m) == C.left_on(True{}, (F.m_time(o) + P.unit(tm) : U32), P.full(tm)) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +g0: T.Le(sr, Nat.add(1n, g_)), +g1: T.Le(Nat.add(1n, g_), sr), +h0: T.Le(Nat.add(1n, sh), 10n), +h1: T.Le(Nat.add(1n, sh), sr), +h2: T.Le(se, sr), +h3: T.Le(sh, se)) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}, G.See{sl, fl, vl, Nat.add(1n, sh), fh, vh, sa, fa, va, g_, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, m, 1n+vo}, 0n, 0n):
  (+held, +kk) = know
  (+k6, +k8) = kk
  +k0 = {(%e0 : C.Clock(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), _, x8, u8)
    k8) : C.Clock(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), 0n, x8, u8)}
  (G.Mem{n, c, x6, 11n, u6, 5n, w}, ((H.eight_rh(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, g_, held, g0, g1, h0, h1, h2, h3, C.rested(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), x8, u8, C.speed(tm), k0, g)), (k6, on_arm(False{}, P.unit(tm), P.full(tm), m, C.left_on(True{}, (F.m_time(o) + P.unit(tm) : U32), P.full(tm)), M.Sand{}, 1n+vo, C.turns(False{}), 5n, mt, ml, C.again(False{}, True{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), M.Sand{}, x8, u8, vo, C.speed(tm), k0, g)))), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.Plus{T.K{1n}, T.V{2n}}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{12n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.K{0n}}}, [T.Claim{T.Times{20n, T.V{6n}}, T.Times{20n, T.Plus{T.K{1n}, T.V{12n}}}}], [sl, fl, sh, fh, sa, fa, sr, fr, se, fe, q, y, g_], (A.mul_le_mul_l(20n, sr, Nat.add(1n, g_), g0), Unit{}), {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==}), T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==})))))))))))

# 8 moves one sand from R to E.
def sand8_re(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +m: F.Arm, +g_: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +e0: {vo == 0n : Nat}, +g: M.No(U32.is_lt((F.m_time(o) + P.unit(tm) : U32), P.full(tm))), +mt: {F.m_time(m) == C.left_on(True{}, (F.m_time(o) + P.unit(tm) : U32), P.full(tm)) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +g0: T.Le(sr, Nat.add(1n, g_)), +g1: T.Le(Nat.add(1n, g_), sr), +h0: T.Le(Nat.add(1n, se), 10n), +h1: T.Le(Nat.add(1n, se), sr), +h2: T.Le(sh, sr), +h3: T.Le(se, sh)) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, g_, fr, vr, Nat.add(1n, se), fe, ve, q, y, vy, vp, t, u, vu, m, 1n+vo}, 0n, 0n):
  (+held, +kk) = know
  (+k6, +k8) = kk
  +k0 = {(%e0 : C.Clock(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), _, x8, u8)
    k8) : C.Clock(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), 0n, x8, u8)}
  (G.Mem{n, c, x6, 11n, u6, 5n, w}, ((H.eight_re(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, g_, held, g0, g1, h0, h1, h2, h3, C.rested(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), x8, u8, C.speed(tm), k0, g)), (k6, on_arm(False{}, P.unit(tm), P.full(tm), m, C.left_on(True{}, (F.m_time(o) + P.unit(tm) : U32), P.full(tm)), M.Sand{}, 1n+vo, C.turns(False{}), 5n, mt, ml, C.again(False{}, True{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), M.Sand{}, x8, u8, vo, C.speed(tm), k0, g)))), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{12n}}}, T.V{7n}}, T.Times{20n, T.Plus{T.K{1n}, T.V{8n}}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.K{0n}}}, [T.Claim{T.Times{20n, T.V{6n}}, T.Times{20n, T.Plus{T.K{1n}, T.V{12n}}}}], [sl, fl, sh, fh, sa, fa, sr, fr, se, fe, q, y, g_], (A.mul_le_mul_l(20n, sr, Nat.add(1n, g_), g0), Unit{}), {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==}), T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==})))))))))))

# 8 moves one sand from E to H.
def sand8_eh(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +m: F.Arm, +g_: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +e0: {vo == 0n : Nat}, +g: M.No(U32.is_lt((F.m_time(o) + P.unit(tm) : U32), P.full(tm))), +mt: {F.m_time(m) == C.left_on(True{}, (F.m_time(o) + P.unit(tm) : U32), P.full(tm)) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +g0: T.Le(se, Nat.add(1n, g_)), +g1: T.Le(Nat.add(1n, g_), se), +h0: T.Le(Nat.add(1n, sh), 10n), +h1: T.Le(Nat.add(1n, sh), se), +h2: T.Le(sr, se), +h3: T.Le(sh, sr)) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}, G.See{sl, fl, vl, Nat.add(1n, sh), fh, vh, sa, fa, va, sr, fr, vr, g_, fe, ve, q, y, vy, vp, t, u, vu, m, 1n+vo}, 0n, 0n):
  (+held, +kk) = know
  (+k6, +k8) = kk
  +k0 = {(%e0 : C.Clock(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), _, x8, u8)
    k8) : C.Clock(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), 0n, x8, u8)}
  (G.Mem{n, c, x6, 11n, u6, 5n, w}, ((H.eight_eh(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, g_, held, g0, g1, h0, h1, h2, h3, C.rested(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), x8, u8, C.speed(tm), k0, g)), (k6, on_arm(False{}, P.unit(tm), P.full(tm), m, C.left_on(True{}, (F.m_time(o) + P.unit(tm) : U32), P.full(tm)), M.Sand{}, 1n+vo, C.turns(False{}), 5n, mt, ml, C.again(False{}, True{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), M.Sand{}, x8, u8, vo, C.speed(tm), k0, g)))), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.Plus{T.K{1n}, T.V{2n}}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{12n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.K{0n}}}, [T.Claim{T.Times{20n, T.V{8n}}, T.Times{20n, T.Plus{T.K{1n}, T.V{12n}}}}], [sl, fl, sh, fh, sa, fa, sr, fr, se, fe, q, y, g_], (A.mul_le_mul_l(20n, se, Nat.add(1n, g_), g0), Unit{}), {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==}), T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==})))))))))))

# 8 moves one sand from E to R.
def sand8_er(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +m: F.Arm, +g_: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +e0: {vo == 0n : Nat}, +g: M.No(U32.is_lt((F.m_time(o) + P.unit(tm) : U32), P.full(tm))), +mt: {F.m_time(m) == C.left_on(True{}, (F.m_time(o) + P.unit(tm) : U32), P.full(tm)) : U32}, +ml: {F.m_last(m) == M.Sand{} : M.Item}, +g0: T.Le(se, Nat.add(1n, g_)), +g1: T.Le(Nat.add(1n, g_), se), +h0: T.Le(Nat.add(1n, sr), 10n), +h1: T.Le(Nat.add(1n, sr), se), +h2: T.Le(sh, se), +h3: T.Le(sr, sh)) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, Nat.add(1n, sr), fr, vr, g_, fe, ve, q, y, vy, vp, t, u, vu, m, 1n+vo}, 0n, 0n):
  (+held, +kk) = know
  (+k6, +k8) = kk
  +k0 = {(%e0 : C.Clock(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), _, x8, u8)
    k8) : C.Clock(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), 0n, x8, u8)}
  (G.Mem{n, c, x6, 11n, u6, 5n, w}, ((H.eight_er(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, g_, held, g0, g1, h0, h1, h2, h3, C.rested(False{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), x8, u8, C.speed(tm), k0, g)), (k6, on_arm(False{}, P.unit(tm), P.full(tm), m, C.left_on(True{}, (F.m_time(o) + P.unit(tm) : U32), P.full(tm)), M.Sand{}, 1n+vo, C.turns(False{}), 5n, mt, ml, C.again(False{}, True{}, P.unit(tm), P.full(tm), F.m_time(o), F.m_last(o), M.Sand{}, x8, u8, vo, C.speed(tm), k0, g)))), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.Plus{T.K{1n}, T.V{6n}}}}, T.V{7n}}, T.Times{20n, T.V{12n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.K{0n}}}, [T.Claim{T.Times{20n, T.V{8n}}, T.Times{20n, T.Plus{T.K{1n}, T.V{12n}}}}], [sl, fl, sh, fh, sa, fa, sr, fr, se, fe, q, y, g_], (A.mul_le_mul_l(20n, se, Nat.add(1n, g_), g0), Unit{}), {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==}), T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==})))))))))))

