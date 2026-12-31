import Base
import ./Arith.bend as A
import ./FiveBoard.bend as P
import ./FiveEnd.bend as En5
import ./FiveLink.bend as Lk
import ./FiveSand.bend as S
import ./FiveSandGlue.bend as G
import ./FiveSandGlueHeld.bend as H
import ./FiveState.bend as F
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# A visit of the phase conveyor O outside and of the phase end P, for the sand half.
# Written by explore/other/bend/gluez.py.

def yes_room(+n: Nat, +e: {Nat.is_lt(n, 10n) == True{} : Bool}) -> T.Le(Nat.add(1n, n), 10n):
  A.succ_le_of_lt(n, 10n, e)

def no_room(+n: Nat, +e: {Nat.is_lt(n, 10n) == False{} : Bool}) -> T.Le(10n, n):
  A.le_of_lt_false(n, 10n, e)

def plus_if(ok: Bool, n: Nat) -> Nat:
  match ok:
    case True{}:
      1n+n
    case False{}:
      n

# ---- The conveyor O ----

def sends(+b: F.Beat, +y: Nat, +q: Nat) -> Bool:
  Lk.is_go(b) && (Lk.some(y) && Nat.is_lt(q, 10n))

def link_wait(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, 0n, vp, t, u, vu, o, vo}), +why: St.OneOf(M.Both(T.Le(G.tens(b, 1n+vy, y), G.tens(b, 0n, y)), T.Le(G.tens(b, 0n, y), G.tens(b, 1n+vy, y))), M.Both(T.Le(10n, q), T.Le(G.tens(b, 1n+vy, y), 0n)))) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, 1n+vy, vp, t, u, vu, o, vo}, 0n, 0n):
  (+held, +kk) = know
  (+k6, +k8) = kk
  (G.Mem{n, c, x6, x8, u6, u8, w}, ((H.out_wait(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, 0n, y), G.heap(vp), t, G.tens(b, 1n+vy, y), held, why), (k6, k8)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.K{0n}}}, [], [sl, fl, sh, fh, sa, fa, sr, fr, se, fe, q, y], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==}), T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==})))))))))))

def link_send(+tm: M.Timing, +j: Nat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +know: G.Know(tm, F.Go{}, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, 1n+j, 0n, vp, t, u, vu, o, vo}), +h: T.Le(Nat.add(1n, q), 10n)) -> G.Step(tm, F.Go{}, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, 1n+j, vy, vp, t, u, vu, o, vo}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, 1n+q, j, 1n+vy, vp, t, u, vu, o, vo}, 0n, 0n):
  (+held, +kk) = know
  (+k6, +k8) = kk
  (G.Mem{n, c, x6, x8, u6, u8, w}, ((H.out_send(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(1n+j, w), 2n, G.heap(vp), t, Nat.add(j, w), 0n, held, A.le_refl(1n+Nat.add(j, w)), A.le_refl(1n+Nat.add(j, w)), h, {==}, {==}), (k6, k8)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.Plus{T.K{1n}, T.V{11n}}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.Plus{T.K{1n}, T.V{10n}}}}, T.Times{20n, T.V{11n}}}, T.K{0n}}}, [], [sl, fl, sh, fh, sa, fa, sr, fr, se, fe, q, j], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==}), T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==})))))))))))

def link_go(r: Bool, +tm: M.Timing, +j: Nat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +know: G.Know(tm, F.Go{}, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, 1n+j, 0n, vp, t, u, vu, o, vo}), +e: {Nat.is_lt(q, 10n) == r : Bool}) -> G.Step(tm, F.Go{}, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, 1n+j, vy, vp, t, u, vu, o, vo}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, plus_if(r, q), Lk.less(r, 1n+j), 1n+vy, vp, t, u, vu, o, vo}, 0n, 0n):
  match r:
    case True{}:
      link_send(tm, j, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, vy, vp, t, u, vu, o, vo, know, yes_room(q, e))
    case False{}:
      link_wait(tm, F.Go{}, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, 1n+j, vy, vp, t, u, vu, o, vo, know, Inr{(no_room(q, e), {==})})

def link_by(b: F.Beat, y: Nat, +tm: M.Timing, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, 0n, vp, t, u, vu, o, vo})) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, plus_if(sends(b, y, q), q), Lk.less(sends(b, y, q), y), 1n+vy, vp, t, u, vu, o, vo}, 0n, 0n):
  match b y:
    case F.Cold{} +y:
      link_wait(tm, F.Cold{}, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo, know, Inl{({==}, {==})})
    case F.Rest{} +y:
      link_wait(tm, F.Rest{}, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo, know, Inl{({==}, {==})})
    case F.Go{} 0n:
      link_wait(tm, F.Go{}, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, 0n, vy, vp, t, u, vu, o, vo, know, Inl{({==}, {==})})
    case F.Go{} 1n++j:
      link_go(Nat.is_lt(q, 10n), tm, j, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, vy, vp, t, u, vu, o, vo, know, {==})

# O is visited.
def link(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +e: {vy == 0n : Nat}) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, plus_if(sends(b, y, q), q), Lk.less(sends(b, y, q), y), 1n+vy, vp, t, u, vu, o, vo}, 0n, 0n):
  link_by(b, y, tm, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, vy, vp, t, u, vu, o, vo, (%e : G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, _, vp, t, u, vu, o, vo})
    know))

# ---- The phase end P ----

def eat_e(x: En5.Went) -> Bool:
  match x:
    case En5.East{}:
      True{}
    case o:
      False{}

def eat_h(x: En5.Went, rh: Bool) -> Bool:
  match x rh:
    case En5.Gate{} True{}:
      True{}
    case _ _:
      False{}

def eat_l(x: En5.Went, rh: Bool) -> Bool:
  match x rh:
    case En5.Gate{} False{}:
      True{}
    case _ _:
      False{}

def fed(x: En5.Went, +rh: Bool) -> Bool:
  match x:
    case En5.Kept{}:
      False{}
    case o:
      True{}

def end_none(+tm: M.Timing, +b: F.Beat, +q: Nat, +first: Bool, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +y: Nat, +vy: Nat, +vp: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, 0n, M.ones(first), u, vu, o, vo}), +why: St.OneOf(T.Le(q, 0n), M.Both(T.Le(10n, sh), M.Both(T.Le(10n, sl), T.Le(10n, se))))) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, M.ones(first), u, vu, o, vo}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, 1n+vp, M.ones(first), u, vu, o, vo}, 0n, 0n):
  (+held, +kk) = know
  (+k6, +k8) = kk
  (G.Mem{n, c, x6, x8, u6, u8, w}, ((H.end_no(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), 4n, M.ones(first), 2n, held, {==}, {==}, {==}, why), (k6, k8)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.K{0n}}}, [], [sl, fl, sh, fh, sa, fa, sr, fr, se, fe, q, y], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==}), T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==})))))))))))

def end_to_e(+tm: M.Timing, +b: F.Beat, +j: Nat, +first: Bool, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +y: Nat, +vy: Nat, +vp: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, 1n+j, y, vy, 0n, M.ones(first), u, vu, o, vo}), +room: T.Le(Nat.add(1n, se), 10n), +why: St.OneOf(T.Le(1n, M.ones(first)), M.Both(T.Le(10n, sh), T.Le(10n, sl)))) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, 1n+j, y, vy, vp, M.ones(first), u, vu, o, vo}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, 1n+se, fe, ve, j, y, vy, 1n+vp, M.ones(False{}), u, vu, o, vo}, 0n, 0n):
  (+held, +kk) = know
  (+k6, +k8) = kk
  (G.Mem{n, c, x6, x8, u6, u8, w}, ((H.end_e(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, 1n+j, Nat.add(y, w), G.tens(b, vy, y), 4n, M.ones(first), j, 2n, 0n, held, A.le_refl(1n+j), A.le_refl(1n+j), {==}, {==}, {==}, room, {==}, why), (k6, k8)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.Plus{T.K{1n}, T.V{10n}}}}, T.Times{20n, T.V{11n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.Plus{T.K{1n}, T.V{8n}}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.K{0n}}}, [], [sl, fl, sh, fh, sa, fa, sr, fr, se, fe, j, y], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==}), T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==})))))))))))

def end_to_h(+tm: M.Timing, +b: F.Beat, +j: Nat, +first: Bool, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +y: Nat, +vy: Nat, +vp: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, 1n+j, y, vy, 0n, M.ones(first), u, vu, o, vo}), +room: T.Le(Nat.add(1n, sh), 10n), +why: St.OneOf(T.Le(M.ones(first), 0n), T.Le(10n, se))) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, 1n+j, y, vy, vp, M.ones(first), u, vu, o, vo}, G.See{sl, fl, vl, 1n+sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, j, y, vy, 1n+vp, M.ones(True{}), u, vu, o, vo}, 0n, 0n):
  (+held, +kk) = know
  (+k6, +k8) = kk
  (G.Mem{n, c, x6, x8, u6, u8, w}, ((H.end_h(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, 1n+j, Nat.add(y, w), G.tens(b, vy, y), 4n, M.ones(first), j, 2n, 1n, held, A.le_refl(1n+j), A.le_refl(1n+j), {==}, {==}, {==}, room, {==}, {==}, why), (k6, k8)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.Plus{T.K{1n}, T.V{10n}}}}, T.Times{20n, T.V{11n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.Plus{T.K{1n}, T.V{2n}}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.K{0n}}}, [], [sl, fl, sh, fh, sa, fa, sr, fr, se, fe, j, y], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==}), T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==})))))))))))

def end_to_l(+tm: M.Timing, +b: F.Beat, +j: Nat, +first: Bool, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +y: Nat, +vy: Nat, +vp: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, 1n+j, y, vy, 0n, M.ones(first), u, vu, o, vo}), +room: T.Le(Nat.add(1n, sl), 10n), +hh: T.Le(10n, sh), +why: St.OneOf(T.Le(M.ones(first), 0n), T.Le(10n, se))) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, 1n+j, y, vy, vp, M.ones(first), u, vu, o, vo}, G.See{1n+sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, j, y, vy, 1n+vp, M.ones(True{}), u, vu, o, vo}, 0n, 0n):
  (+held, +kk) = know
  (+k6, +k8) = kk
  (G.Mem{n, c, x6, x8, u6, u8, w}, ((H.end_l(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, 1n+j, Nat.add(y, w), G.tens(b, vy, y), 4n, M.ones(first), j, 2n, 1n, held, A.le_refl(1n+j), A.le_refl(1n+j), {==}, {==}, {==}, room, {==}, {==}, hh, why), (k6, k8)), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}, [], [n], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [w], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, [], [vl, vh, va, vr, ve], Unit{}, {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.V{0n}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.Plus{T.K{1n}, T.V{10n}}}}, T.Times{20n, T.V{11n}}}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}, T.Times{20n, T.V{2n}}}, T.V{3n}}, T.Times{20n, T.V{4n}}}, T.V{5n}}, T.Times{20n, T.V{6n}}}, T.V{7n}}, T.Times{20n, T.V{8n}}}, T.V{9n}}, T.Times{20n, T.V{10n}}}, T.Times{20n, T.V{11n}}}, T.K{0n}}}, [], [sl, fl, sh, fh, sa, fa, sr, fr, se, fe, j, y], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==}), T.lin(T.Claim{T.V{0n}, T.V{0n}}, [], [c], Unit{}, {==})))))))))))

def end_by(q: Nat, first: Bool, re: Bool, rh: Bool, rl: Bool, +tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +y: Nat, +vy: Nat, +vp: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, 0n, M.ones(first), u, vu, o, vo}), +ee: {Nat.is_lt(se, 10n) == re : Bool}, +eh: {Nat.is_lt(sh, 10n) == rh : Bool}, +el: {Nat.is_lt(sl, 10n) == rl : Bool}) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, M.ones(first), u, vu, o, vo}, G.See{plus_if(eat_l(En5.went(En5.is_some(q), first, re, rh || rl), rh), sl), fl, vl, plus_if(eat_h(En5.went(En5.is_some(q), first, re, rh || rl), rh), sh), fh, vh, sa, fa, va, sr, fr, vr, plus_if(eat_e(En5.went(En5.is_some(q), first, re, rh || rl)), se), fe, ve, En5.less(En5.went(En5.is_some(q), first, re, rh || rl), q), y, vy, 1n+vp, M.ones(En5.next_after(En5.went(En5.is_some(q), first, re, rh || rl), first)), u, vu, o, vo}, 0n, 0n):
  match q first re rh rl:
    case 0n +first +re +rh +rl:
      end_none(tm, b, 0n, first, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, y, vy, vp, u, vu, o, vo, know, Inl{{==}})
    case 1n++j True{} True{} True{} True{}:
      end_to_e(tm, b, j, True{}, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, y, vy, vp, u, vu, o, vo, know, yes_room(se, ee), Inl{{==}})
    case 1n++j True{} False{} True{} True{}:
      end_to_h(tm, b, j, True{}, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, y, vy, vp, u, vu, o, vo, know, yes_room(sh, eh), Inr{no_room(se, ee)})
    case 1n++j False{} True{} True{} True{}:
      end_to_h(tm, b, j, False{}, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, y, vy, vp, u, vu, o, vo, know, yes_room(sh, eh), Inl{{==}})
    case 1n++j False{} False{} True{} True{}:
      end_to_h(tm, b, j, False{}, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, y, vy, vp, u, vu, o, vo, know, yes_room(sh, eh), Inl{{==}})
    case 1n++j True{} True{} True{} False{}:
      end_to_e(tm, b, j, True{}, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, y, vy, vp, u, vu, o, vo, know, yes_room(se, ee), Inl{{==}})
    case 1n++j True{} False{} True{} False{}:
      end_to_h(tm, b, j, True{}, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, y, vy, vp, u, vu, o, vo, know, yes_room(sh, eh), Inr{no_room(se, ee)})
    case 1n++j False{} True{} True{} False{}:
      end_to_h(tm, b, j, False{}, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, y, vy, vp, u, vu, o, vo, know, yes_room(sh, eh), Inl{{==}})
    case 1n++j False{} False{} True{} False{}:
      end_to_h(tm, b, j, False{}, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, y, vy, vp, u, vu, o, vo, know, yes_room(sh, eh), Inl{{==}})
    case 1n++j True{} True{} False{} True{}:
      end_to_e(tm, b, j, True{}, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, y, vy, vp, u, vu, o, vo, know, yes_room(se, ee), Inl{{==}})
    case 1n++j True{} False{} False{} True{}:
      end_to_l(tm, b, j, True{}, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, y, vy, vp, u, vu, o, vo, know, yes_room(sl, el), no_room(sh, eh), Inr{no_room(se, ee)})
    case 1n++j False{} True{} False{} True{}:
      end_to_l(tm, b, j, False{}, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, y, vy, vp, u, vu, o, vo, know, yes_room(sl, el), no_room(sh, eh), Inl{{==}})
    case 1n++j False{} False{} False{} True{}:
      end_to_l(tm, b, j, False{}, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, y, vy, vp, u, vu, o, vo, know, yes_room(sl, el), no_room(sh, eh), Inl{{==}})
    case 1n++j True{} True{} False{} False{}:
      end_to_e(tm, b, j, True{}, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, y, vy, vp, u, vu, o, vo, know, yes_room(se, ee), Inl{{==}})
    case 1n++j True{} False{} False{} False{}:
      end_none(tm, b, 1n+j, True{}, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, y, vy, vp, u, vu, o, vo, know, Inr{(no_room(sh, eh), (no_room(sl, el), no_room(se, ee)))})
    case 1n++j False{} True{} False{} False{}:
      end_to_e(tm, b, j, False{}, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, y, vy, vp, u, vu, o, vo, know, yes_room(se, ee), Inr{(no_room(sh, eh), no_room(sl, el))})
    case 1n++j False{} False{} False{} False{}:
      end_none(tm, b, 1n+j, False{}, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, y, vy, vp, u, vu, o, vo, know, Inr{(no_room(sh, eh), (no_room(sl, el), no_room(se, ee)))})

# P is visited. next: whether E is next after it.
def end(+tm: M.Timing, +b: F.Beat, +first: Bool, +next: Bool, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, M.ones(first), u, vu, o, vo}), +e: {vp == 0n : Nat}, +en: {next == En5.next_after(En5.went(En5.is_some(q), first, Nat.is_lt(se, 10n), Nat.is_lt(sh, 10n) || Nat.is_lt(sl, 10n)), first) : Bool}) -> G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, M.ones(first), u, vu, o, vo}, G.See{plus_if(eat_l(En5.went(En5.is_some(q), first, Nat.is_lt(se, 10n), Nat.is_lt(sh, 10n) || Nat.is_lt(sl, 10n)), Nat.is_lt(sh, 10n)), sl), fl, vl, plus_if(eat_h(En5.went(En5.is_some(q), first, Nat.is_lt(se, 10n), Nat.is_lt(sh, 10n) || Nat.is_lt(sl, 10n)), Nat.is_lt(sh, 10n)), sh), fh, vh, sa, fa, va, sr, fr, vr, plus_if(eat_e(En5.went(En5.is_some(q), first, Nat.is_lt(se, 10n), Nat.is_lt(sh, 10n) || Nat.is_lt(sl, 10n))), se), fe, ve, En5.less(En5.went(En5.is_some(q), first, Nat.is_lt(se, 10n), Nat.is_lt(sh, 10n) || Nat.is_lt(sl, 10n)), q), y, vy, 1n+vp, M.ones(next), u, vu, o, vo}, 0n, 0n):
  %Equal.sym(Bool, next, En5.next_after(En5.went(En5.is_some(q), first, Nat.is_lt(se, 10n), Nat.is_lt(sh, 10n) || Nat.is_lt(sl, 10n)), first), en) : G.Step(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, M.ones(first), u, vu, o, vo}, G.See{plus_if(eat_l(En5.went(En5.is_some(q), first, Nat.is_lt(se, 10n), Nat.is_lt(sh, 10n) || Nat.is_lt(sl, 10n)), Nat.is_lt(sh, 10n)), sl), fl, vl, plus_if(eat_h(En5.went(En5.is_some(q), first, Nat.is_lt(se, 10n), Nat.is_lt(sh, 10n) || Nat.is_lt(sl, 10n)), Nat.is_lt(sh, 10n)), sh), fh, vh, sa, fa, va, sr, fr, vr, plus_if(eat_e(En5.went(En5.is_some(q), first, Nat.is_lt(se, 10n), Nat.is_lt(sh, 10n) || Nat.is_lt(sl, 10n))), se), fe, ve, En5.less(En5.went(En5.is_some(q), first, Nat.is_lt(se, 10n), Nat.is_lt(sh, 10n) || Nat.is_lt(sl, 10n)), q), y, vy, 1n+vp, M.ones(_), u, vu, o, vo}, 0n, 0n)
  end_by(q, first, Nat.is_lt(se, 10n), Nat.is_lt(sh, 10n), Nat.is_lt(sl, 10n), tm, b, n, c, x6, x8, u6, u8, w, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, y, vy, vp, u, vu, o, vo, (%e : G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, _, M.ones(first), u, vu, o, vo})
    know), {==}, {==}, {==})
