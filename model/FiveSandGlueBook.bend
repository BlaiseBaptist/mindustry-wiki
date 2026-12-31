import Base
import ./Arith.bend as A
import ./FiveDusk.bend as Du
import ./FiveEnd.bend as En5
import ./FiveFacts.bend as Ff
import ./FiveSand.bend as S
import ./FiveSandGlue.bend as G
import ./FiveSandGlueClock.bend as C
import ./FiveSandGlueFine.bend as N
import ./FiveSandGlueHeld.bend as H
import ./FiveSandGlueVisit.bend as Vi
import ./FiveSeam.bend as Sm
import ./FiveState.bend as F
import ./Law.bend as L
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The sand half as a predicate on the seam of the print with five smelters (FiveSeam.Spot), and that each visit keeps it.
# lag counts in parts, p of them a smelter-tick. dd: ticks that sand leaves to coal on top of FiveSand's 1025.
# Written by explore/other/bend/gluez.py.

# ---- The books ----

# n: FiveSand's number. v: the smelters visited, x: 20 for each sand in the print, and the steps left. l: the lag, g: the parts of the sand due.
# w: whole sands in g. The lag is about n + 5 + dd - v ticks, and is covered by the sand in the print and the sand due.
def BookOn(+dd: Nat, +p: Nat, +l: Nat, +g: Nat, +n: Nat, +v: Nat, +x: Nat, +w: Nat) -> Data:
  M.Both(T.Le(Nat.add(l, Nat.mul(v, p)), Nat.add(Nat.add(Nat.mul(n, p), Nat.mul(5n, p)), Nat.mul(dd, p))), M.Both(T.Le(l, Nat.add(Nat.add(Nat.add(Nat.mul(x, p), Nat.mul(25n, p)), Nat.mul(dd, p)), g)), M.Both(St.OneOf(T.Le(n, v), T.Le(Nat.add(Nat.add(Nat.mul(n, p), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(l, Nat.mul(v, p)), p))), M.Both(T.Le(Nat.mul(w, Nat.mul(p, 20n)), g), M.Both(T.Le(Nat.add(1n, g), Nat.add(Nat.mul(w, Nat.mul(p, 20n)), Nat.mul(p, 20n))), T.Le(g, Nat.mul(5n, Nat.mul(p, 20n))))))))

def Book(+dd: Nat, +p: Nat, +l: Nat, +g: Nat, m: G.Mem, s: G.See) -> Data:
  match m s:
    case G.Mem{+n, +c, +x6, +x8, +u6, +u8, +w} G.See{+sl, +fl, +vl, +sh, +fh, +vh, +sa, +fa, +va, +sr, +fr, +vr, +se, +fe, +ve, +q, +y, +vy, +vp, +et, +u, +vu, +o, +vo}:
      BookOn(dd, p, l, g, n, Nat.add(Nat.add(Nat.add(Nat.add(vl, vh), va), vr), ve), Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, sl), fl), Nat.mul(20n, sh)), fh), Nat.mul(20n, sa)), fa), Nat.mul(20n, sr)), fr), Nat.mul(20n, se)), fe), Nat.mul(20n, q)), Nat.mul(20n, y)), w)

# ---- Products ----

def mul22(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +p: Nat, +h: T.Le(Nat.add(a, b), Nat.add(c, d))) -> T.Le(Nat.add(Nat.mul(a, p), Nat.mul(b, p)), Nat.add(Nat.mul(c, p), Nat.mul(d, p))):
  %A.add_mul(a, b, p) : T.Le(_, Nat.add(Nat.mul(c, p), Nat.mul(d, p)))
  %A.add_mul(c, d, p) : T.Le(Nat.mul(Nat.add(a, b), p), _)
  A.mul_le_mul_r(Nat.add(a, b), Nat.add(c, d), p, h)

def mul12(+a: Nat, +c: Nat, +d: Nat, +p: Nat, +h: T.Le(a, Nat.add(c, d))) -> T.Le(Nat.mul(a, p), Nat.add(Nat.mul(c, p), Nat.mul(d, p))):
  %A.add_mul(c, d, p) : T.Le(Nat.mul(a, p), _)
  A.mul_le_mul_r(a, Nat.add(c, d), p, h)

def mul21(+a: Nat, +b: Nat, +c: Nat, +p: Nat, +h: T.Le(Nat.add(a, b), c)) -> T.Le(Nat.add(Nat.mul(a, p), Nat.mul(b, p)), Nat.mul(c, p)):
  %A.add_mul(a, b, p) : T.Le(_, Nat.mul(c, p))
  A.mul_le_mul_r(Nat.add(a, b), c, p, h)

# ---- A lag is cut off at 0 ----

def cut_up(+a: Nat, +s: Nat, +b: Nat, +h0: T.Le(a, Nat.add(s, b)), +h1: T.Le(Nat.add(s, b), a)) -> M.Both(T.Le(Nat.add(1n, a), Nat.add(s, Nat.add(1n, b))), T.Le(Nat.add(s, Nat.add(1n, b)), Nat.add(1n, a))):
  (T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}], [a, s, b], (h0, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}], [s, b, a], (h1, Unit{}), {==}))

def cut_0(+a: Nat, +h0: T.Le(a, a)) -> M.Both(T.Le(Nat.add(1n, a), Nat.add(Nat.add(1n, a), 0n)), T.Le(Nat.add(Nat.add(1n, a), 0n), Nat.add(1n, a))):
  (T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{0n}}}, [], [a], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{0n}}, T.Plus{T.K{1n}, T.V{0n}}}, [], [a], Unit{}, {==}))

def cut_step2(+a: Nat, +b: Nat, +h: M.Both(T.Le(a, Nat.add(Nat.sub(a, b), b)), T.Le(Nat.add(Nat.sub(a, b), b), a))) -> M.Both(T.Le(1n+a, Nat.add(Nat.sub(a, b), 1n+b)), T.Le(Nat.add(Nat.sub(a, b), 1n+b), 1n+a)):
  (+h0, +h1) = h
  cut_up(a, Nat.sub(a, b), b, h0, h1)

def cut_step(+a: Nat, +b: Nat, h: St.OneOf(M.Both(T.Le(a, Nat.add(Nat.sub(a, b), b)), T.Le(Nat.add(Nat.sub(a, b), b), a)), M.Both(T.Le(Nat.sub(a, b), 0n), T.Le(a, b)))) -> St.OneOf(M.Both(T.Le(1n+a, Nat.add(Nat.sub(1n+a, 1n+b), 1n+b)), T.Le(Nat.add(Nat.sub(1n+a, 1n+b), 1n+b), 1n+a)), M.Both(T.Le(Nat.sub(1n+a, 1n+b), 0n), T.Le(1n+a, 1n+b))):
  match h:
    case Inl{+w}:
      Inl{cut_step2(a, b, w)}
    case Inr{+w}:
      Inr{w}

def cut(a: Nat, b: Nat) -> St.OneOf(M.Both(T.Le(a, Nat.add(Nat.sub(a, b), b)), T.Le(Nat.add(Nat.sub(a, b), b), a)), M.Both(T.Le(Nat.sub(a, b), 0n), T.Le(a, b))):
  match a b:
    case 0n 0n:
      Inr{({==}, {==})}
    case 0n 1n+q:
      Inr{({==}, {==})}
    case 1n++a2 0n:
      Inl{cut_0(a2, A.le_refl(a2))}
    case 1n++a2 1n++q:
      cut_step(a2, q, cut(a2, q))

# ---- A visit ----

def low_on(+n2p: Nat, +dp: Nat, +np: Nat, +kp: Nat, +v2p: Nat, +vp: Nat, +xp: Nat, +x2p: Nat, +dq: Nat, +p: Nat, +l: Nat, +ddp: Nat, +g: Nat, +l2: Nat, +h0: T.Le(Nat.add(n2p, dp), Nat.add(np, kp)), +h1: T.Le(Nat.add(np, kp), Nat.add(n2p, dp)), +h2: T.Le(v2p, Nat.add(kp, vp)), +h3: T.Le(Nat.add(kp, vp), v2p), +h4: T.Le(xp, Nat.add(x2p, dp)), +h5: T.Le(dq, dp), +h6: T.Le(dp, dq), +h7: T.Le(v2p, Nat.mul(5n, p)), +h8: T.Le(Nat.add(l, vp), Nat.add(Nat.add(np, Nat.mul(5n, p)), ddp)), +h9: T.Le(l, Nat.add(Nat.add(Nat.add(xp, Nat.mul(25n, p)), ddp), g)), +h10: T.Le(l, Nat.add(l2, dq)), +h11: T.Le(Nat.add(l2, dq), l)) -> M.Both(T.Le(Nat.add(l2, v2p), Nat.add(Nat.add(n2p, Nat.mul(5n, p)), ddp)), T.Le(l2, Nat.add(Nat.add(Nat.add(x2p, Nat.mul(25n, p)), ddp), g))):
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Times{5n, T.V{3n}}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.Times{5n, T.V{3n}}}, T.V{4n}}, T.V{6n}}}, T.Claim{T.Plus{T.V{0n}, T.V{6n}}, T.V{5n}}], [l2, v2p, n2p, p, ddp, l, dq], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.Times{5n, T.V{3n}}}, T.V{4n}}, T.V{5n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{6n}}, T.Plus{T.Plus{T.V{2n}, T.V{7n}}, T.V{5n}}}, T.Claim{T.Plus{T.V{1n}, T.V{7n}}, T.Plus{T.Plus{T.V{6n}, T.Times{5n, T.V{3n}}}, T.V{4n}}}], [v2p, l, n2p, p, ddp, dq, np, vp], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{5n}}, T.V{3n}}}, T.Claim{T.V{5n}, T.V{4n}}], [v2p, np, n2p, vp, dq, dp], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.V{4n}}}], [v2p, np, n2p, dp, vp, kp], (h1, (h2, Unit{})), {==}) : T.Le(Nat.add(v2p, np), Nat.add(Nat.add(n2p, dp), vp))}, (h6, Unit{})), {==}) : T.Le(Nat.add(v2p, np), Nat.add(Nat.add(n2p, vp), dq))}, (h8, Unit{})), {==}) : T.Le(Nat.add(v2p, l), Nat.add(Nat.add(Nat.add(n2p, Nat.mul(5n, p)), ddp), dq))}, (h11, Unit{})), {==}), T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.Times{25n, T.V{2n}}}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.V{5n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{1n}, T.Times{25n, T.V{2n}}}, T.V{3n}}, T.V{4n}}, T.V{6n}}}, T.Claim{T.Plus{T.V{0n}, T.V{6n}}, T.V{5n}}], [l2, x2p, p, ddp, g, l, dq], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{1n}, T.Times{25n, T.V{2n}}}, T.V{3n}}, T.V{4n}}, T.V{5n}}}, [T.Claim{T.V{6n}, T.Plus{T.V{1n}, T.V{5n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{6n}, T.Times{25n, T.V{2n}}}, T.V{3n}}, T.V{4n}}}], [l, x2p, p, ddp, g, dq, xp], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.V{2n}}], [xp, x2p, dq, dp], (h4, (h6, Unit{})), {==}) : T.Le(xp, Nat.add(x2p, dq))}, (h9, Unit{})), {==}) : T.Le(l, Nat.add(Nat.add(Nat.add(Nat.add(x2p, Nat.mul(25n, p)), ddp), g), dq))}, (h11, Unit{})), {==}))

def low_off(+n2p: Nat, +dp: Nat, +np: Nat, +kp: Nat, +v2p: Nat, +vp: Nat, +xp: Nat, +x2p: Nat, +dq: Nat, +p: Nat, +l: Nat, +ddp: Nat, +g: Nat, +l2: Nat, +h0: T.Le(Nat.add(n2p, dp), Nat.add(np, kp)), +h1: T.Le(Nat.add(np, kp), Nat.add(n2p, dp)), +h2: T.Le(v2p, Nat.add(kp, vp)), +h3: T.Le(Nat.add(kp, vp), v2p), +h4: T.Le(xp, Nat.add(x2p, dp)), +h5: T.Le(dq, dp), +h6: T.Le(dp, dq), +h7: T.Le(v2p, Nat.mul(5n, p)), +h8: T.Le(Nat.add(l, vp), Nat.add(Nat.add(np, Nat.mul(5n, p)), ddp)), +h9: T.Le(l, Nat.add(Nat.add(Nat.add(xp, Nat.mul(25n, p)), ddp), g)), +h10: T.Le(l2, 0n), +h11: T.Le(l, dq)) -> M.Both(T.Le(Nat.add(l2, v2p), Nat.add(Nat.add(n2p, Nat.mul(5n, p)), ddp)), T.Le(l2, Nat.add(Nat.add(Nat.add(x2p, Nat.mul(25n, p)), ddp), g))):
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Times{5n, T.V{3n}}}, T.V{4n}}}, [T.Claim{T.V{1n}, T.Times{5n, T.V{3n}}}, T.Claim{T.V{0n}, T.K{0n}}], [l2, v2p, n2p, p, ddp], (h7, (h10, Unit{})), {==}), T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.Times{25n, T.V{2n}}}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.V{0n}, T.K{0n}}], [l2, x2p, p, ddp, g], (h10, Unit{}), {==}))

def up_on(+n2p: Nat, +dp: Nat, +np: Nat, +kp: Nat, +v2p: Nat, +vp: Nat, +xp: Nat, +x2p: Nat, +dq: Nat, +p: Nat, +l: Nat, +ddp: Nat, +g: Nat, +l2: Nat, +h0: T.Le(Nat.add(n2p, dp), Nat.add(np, kp)), +h1: T.Le(Nat.add(np, kp), Nat.add(n2p, dp)), +h2: T.Le(v2p, Nat.add(kp, vp)), +h3: T.Le(Nat.add(kp, vp), v2p), +h4: T.Le(xp, Nat.add(x2p, dp)), +h5: T.Le(dq, dp), +h6: T.Le(dp, dq), +h7: T.Le(v2p, Nat.mul(5n, p)), +h8: T.Le(Nat.add(l, vp), Nat.add(Nat.add(np, Nat.mul(5n, p)), ddp)), +h9: T.Le(l, Nat.add(Nat.add(Nat.add(xp, Nat.mul(25n, p)), ddp), g)), +h10: T.Le(l, Nat.add(l2, dq)), +h11: T.Le(Nat.add(l2, dq), l), +h12: T.Le(Nat.add(Nat.add(np, Nat.mul(5n, p)), ddp), Nat.add(Nat.add(l, vp), p))) -> T.Le(Nat.add(Nat.add(n2p, Nat.mul(5n, p)), ddp), Nat.add(Nat.add(l2, v2p), p)):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{5n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{1n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{5n}}, T.V{6n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{7n}}}, T.Claim{T.Plus{T.Plus{T.V{7n}, T.Times{5n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.V{6n}, T.V{5n}}, T.V{1n}}}], [n2p, p, ddp, l2, v2p, vp, l, np], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{6n}}, T.Plus{T.V{4n}, T.V{5n}}}, T.Claim{T.V{2n}, T.Plus{T.V{3n}, T.V{6n}}}], [n2p, vp, l, l2, v2p, np, dq], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{5n}}, T.V{1n}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{2n}, T.V{5n}}], [n2p, vp, dq, v2p, np, dp], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{4n}, T.V{5n}}}, T.Claim{T.Plus{T.V{5n}, T.V{2n}}, T.V{3n}}], [n2p, dp, vp, v2p, np, kp], (h0, (h3, Unit{})), {==}) : T.Le(Nat.add(Nat.add(n2p, dp), vp), Nat.add(v2p, np))}, (h5, Unit{})), {==}) : T.Le(Nat.add(Nat.add(n2p, vp), dq), Nat.add(v2p, np))}, (h10, Unit{})), {==}) : T.Le(Nat.add(Nat.add(n2p, vp), l), Nat.add(Nat.add(l2, v2p), np))}, (h12, Unit{})), {==})

def up_off(+n2p: Nat, +dp: Nat, +np: Nat, +kp: Nat, +v2p: Nat, +vp: Nat, +xp: Nat, +x2p: Nat, +dq: Nat, +p: Nat, +l: Nat, +ddp: Nat, +g: Nat, +l2: Nat, +h0: T.Le(Nat.add(n2p, dp), Nat.add(np, kp)), +h1: T.Le(Nat.add(np, kp), Nat.add(n2p, dp)), +h2: T.Le(v2p, Nat.add(kp, vp)), +h3: T.Le(Nat.add(kp, vp), v2p), +h4: T.Le(xp, Nat.add(x2p, dp)), +h5: T.Le(dq, dp), +h6: T.Le(dp, dq), +h7: T.Le(v2p, Nat.mul(5n, p)), +h8: T.Le(Nat.add(l, vp), Nat.add(Nat.add(np, Nat.mul(5n, p)), ddp)), +h9: T.Le(l, Nat.add(Nat.add(Nat.add(xp, Nat.mul(25n, p)), ddp), g)), +h10: T.Le(l2, 0n), +h11: T.Le(l, dq), +h12: T.Le(Nat.add(Nat.add(np, Nat.mul(5n, p)), ddp), Nat.add(Nat.add(l, vp), p))) -> T.Le(Nat.add(Nat.add(n2p, Nat.mul(5n, p)), ddp), Nat.add(Nat.add(l2, v2p), p)):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{5n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{1n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{5n}}, T.V{6n}}, T.Plus{T.V{4n}, T.V{7n}}}, T.Claim{T.Plus{T.Plus{T.V{7n}, T.Times{5n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.V{6n}, T.V{5n}}, T.V{1n}}}], [n2p, p, ddp, l2, v2p, vp, l, np], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{5n}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{2n}, T.V{5n}}], [n2p, vp, l, v2p, np, dq], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{5n}}, T.V{1n}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{2n}, T.V{5n}}], [n2p, vp, dq, v2p, np, dp], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{4n}, T.V{5n}}}, T.Claim{T.Plus{T.V{5n}, T.V{2n}}, T.V{3n}}], [n2p, dp, vp, v2p, np, kp], (h0, (h3, Unit{})), {==}) : T.Le(Nat.add(Nat.add(n2p, dp), vp), Nat.add(v2p, np))}, (h5, Unit{})), {==}) : T.Le(Nat.add(Nat.add(n2p, vp), dq), Nat.add(v2p, np))}, (h11, Unit{})), {==}) : T.Le(Nat.add(Nat.add(n2p, vp), l), Nat.add(v2p, np))}, (h12, Unit{})), {==})

def up_nat(+n2: Nat, +d: Nat, +n: Nat, +k: Nat, +v: Nat, +v2: Nat, +h0: T.Le(Nat.add(n2, d), Nat.add(n, k)), +h1: T.Le(Nat.add(k, v), v2), +h2: T.Le(n, v)) -> T.Le(n2, v2):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{3n}}], [n2, v2, d, v, n], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{4n}, T.V{5n}}}, T.Claim{T.Plus{T.V{5n}, T.V{2n}}, T.V{3n}}], [n2, d, v, v2, n, k], (h0, (h1, Unit{})), {==}) : T.Le(Nat.add(Nat.add(n2, d), v), Nat.add(v2, n))}, (h2, Unit{})), {==})

def low_on_at(+dd: Nat, +p: Nat, +l: Nat, +g: Nat, +n: Nat, +v: Nat, +x: Nat, +w: Nat, +n2: Nat, +v2: Nat, +x2: Nat, +w2: Nat, +d: Nat, +k: Nat, +five: T.Le(v2, 5n), +a0: T.Le(Nat.add(n2, d), Nat.add(n, k)), +a1: T.Le(Nat.add(n, k), Nat.add(n2, d)), +a2: T.Le(w2, w), +a3: T.Le(w, w2), +a4: T.Le(v2, Nat.add(k, v)), +a5: T.Le(Nat.add(k, v), v2), +a6: T.Le(x, Nat.add(x2, d)), +b0: T.Le(Nat.add(l, Nat.mul(v, p)), Nat.add(Nat.add(Nat.mul(n, p), Nat.mul(5n, p)), Nat.mul(dd, p))), +b1: T.Le(l, Nat.add(Nat.add(Nat.add(Nat.mul(x, p), Nat.mul(25n, p)), Nat.mul(dd, p)), g)), +c: M.Both(T.Le(l, Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(p, d))), T.Le(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(p, d)), l))) -> M.Both(T.Le(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(v2, p)), Nat.add(Nat.add(Nat.mul(n2, p), Nat.mul(5n, p)), Nat.mul(dd, p))), T.Le(Nat.sub(l, Nat.mul(p, d)), Nat.add(Nat.add(Nat.add(Nat.mul(x2, p), Nat.mul(25n, p)), Nat.mul(dd, p)), g))):
  (+c0, +c1) = c
  low_on(Nat.mul(n2, p), Nat.mul(d, p), Nat.mul(n, p), Nat.mul(k, p), Nat.mul(v2, p), Nat.mul(v, p), Nat.mul(x, p), Nat.mul(x2, p), Nat.mul(p, d), p, l, Nat.mul(dd, p), g, Nat.sub(l, Nat.mul(p, d)), mul22(n2, d, n, k, p, a0), mul22(n, k, n2, d, p, a1), mul12(v2, k, v, p, a4), mul21(k, v, v2, p, a5), mul12(x, x2, d, p, a6), A.le_of_eq(Nat.mul(p, d), Nat.mul(d, p), A.mul_comm(p, d)), A.le_of_eq(Nat.mul(d, p), Nat.mul(p, d), A.mul_comm(d, p)), A.mul_le_mul_r(v2, 5n, p, five), b0, b1, c0, c1)

def low_off_at(+dd: Nat, +p: Nat, +l: Nat, +g: Nat, +n: Nat, +v: Nat, +x: Nat, +w: Nat, +n2: Nat, +v2: Nat, +x2: Nat, +w2: Nat, +d: Nat, +k: Nat, +five: T.Le(v2, 5n), +a0: T.Le(Nat.add(n2, d), Nat.add(n, k)), +a1: T.Le(Nat.add(n, k), Nat.add(n2, d)), +a2: T.Le(w2, w), +a3: T.Le(w, w2), +a4: T.Le(v2, Nat.add(k, v)), +a5: T.Le(Nat.add(k, v), v2), +a6: T.Le(x, Nat.add(x2, d)), +b0: T.Le(Nat.add(l, Nat.mul(v, p)), Nat.add(Nat.add(Nat.mul(n, p), Nat.mul(5n, p)), Nat.mul(dd, p))), +b1: T.Le(l, Nat.add(Nat.add(Nat.add(Nat.mul(x, p), Nat.mul(25n, p)), Nat.mul(dd, p)), g)), +c: M.Both(T.Le(Nat.sub(l, Nat.mul(p, d)), 0n), T.Le(l, Nat.mul(p, d)))) -> M.Both(T.Le(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(v2, p)), Nat.add(Nat.add(Nat.mul(n2, p), Nat.mul(5n, p)), Nat.mul(dd, p))), T.Le(Nat.sub(l, Nat.mul(p, d)), Nat.add(Nat.add(Nat.add(Nat.mul(x2, p), Nat.mul(25n, p)), Nat.mul(dd, p)), g))):
  (+c0, +c1) = c
  low_off(Nat.mul(n2, p), Nat.mul(d, p), Nat.mul(n, p), Nat.mul(k, p), Nat.mul(v2, p), Nat.mul(v, p), Nat.mul(x, p), Nat.mul(x2, p), Nat.mul(p, d), p, l, Nat.mul(dd, p), g, Nat.sub(l, Nat.mul(p, d)), mul22(n2, d, n, k, p, a0), mul22(n, k, n2, d, p, a1), mul12(v2, k, v, p, a4), mul21(k, v, v2, p, a5), mul12(x, x2, d, p, a6), A.le_of_eq(Nat.mul(p, d), Nat.mul(d, p), A.mul_comm(p, d)), A.le_of_eq(Nat.mul(d, p), Nat.mul(p, d), A.mul_comm(d, p)), A.mul_le_mul_r(v2, 5n, p, five), b0, b1, c0, c1)

def low_at(+dd: Nat, +p: Nat, +l: Nat, +g: Nat, +n: Nat, +v: Nat, +x: Nat, +w: Nat, +n2: Nat, +v2: Nat, +x2: Nat, +w2: Nat, +d: Nat, +k: Nat, +five: T.Le(v2, 5n), +a0: T.Le(Nat.add(n2, d), Nat.add(n, k)), +a1: T.Le(Nat.add(n, k), Nat.add(n2, d)), +a2: T.Le(w2, w), +a3: T.Le(w, w2), +a4: T.Le(v2, Nat.add(k, v)), +a5: T.Le(Nat.add(k, v), v2), +a6: T.Le(x, Nat.add(x2, d)), +b0: T.Le(Nat.add(l, Nat.mul(v, p)), Nat.add(Nat.add(Nat.mul(n, p), Nat.mul(5n, p)), Nat.mul(dd, p))), +b1: T.Le(l, Nat.add(Nat.add(Nat.add(Nat.mul(x, p), Nat.mul(25n, p)), Nat.mul(dd, p)), g)), c: St.OneOf(M.Both(T.Le(l, Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(p, d))), T.Le(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(p, d)), l)), M.Both(T.Le(Nat.sub(l, Nat.mul(p, d)), 0n), T.Le(l, Nat.mul(p, d))))) -> M.Both(T.Le(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(v2, p)), Nat.add(Nat.add(Nat.mul(n2, p), Nat.mul(5n, p)), Nat.mul(dd, p))), T.Le(Nat.sub(l, Nat.mul(p, d)), Nat.add(Nat.add(Nat.add(Nat.mul(x2, p), Nat.mul(25n, p)), Nat.mul(dd, p)), g))):
  match c:
    case Inl{+w9}:
      low_on_at(dd, p, l, g, n, v, x, w, n2, v2, x2, w2, d, k, five, a0, a1, a2, a3, a4, a5, a6, b0, b1, w9)
    case Inr{+w9}:
      low_off_at(dd, p, l, g, n, v, x, w, n2, v2, x2, w2, d, k, five, a0, a1, a2, a3, a4, a5, a6, b0, b1, w9)

def up_on_at(+dd: Nat, +p: Nat, +l: Nat, +g: Nat, +n: Nat, +v: Nat, +x: Nat, +w: Nat, +n2: Nat, +v2: Nat, +x2: Nat, +w2: Nat, +d: Nat, +k: Nat, +five: T.Le(v2, 5n), +a0: T.Le(Nat.add(n2, d), Nat.add(n, k)), +a1: T.Le(Nat.add(n, k), Nat.add(n2, d)), +a2: T.Le(w2, w), +a3: T.Le(w, w2), +a4: T.Le(v2, Nat.add(k, v)), +a5: T.Le(Nat.add(k, v), v2), +a6: T.Le(x, Nat.add(x2, d)), +b0: T.Le(Nat.add(l, Nat.mul(v, p)), Nat.add(Nat.add(Nat.mul(n, p), Nat.mul(5n, p)), Nat.mul(dd, p))), +b1: T.Le(l, Nat.add(Nat.add(Nat.add(Nat.mul(x, p), Nat.mul(25n, p)), Nat.mul(dd, p)), g)), +b2: T.Le(Nat.add(Nat.add(Nat.mul(n, p), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(l, Nat.mul(v, p)), p)), +c: M.Both(T.Le(l, Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(p, d))), T.Le(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(p, d)), l))) -> T.Le(Nat.add(Nat.add(Nat.mul(n2, p), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(v2, p)), p)):
  (+c0, +c1) = c
  up_on(Nat.mul(n2, p), Nat.mul(d, p), Nat.mul(n, p), Nat.mul(k, p), Nat.mul(v2, p), Nat.mul(v, p), Nat.mul(x, p), Nat.mul(x2, p), Nat.mul(p, d), p, l, Nat.mul(dd, p), g, Nat.sub(l, Nat.mul(p, d)), mul22(n2, d, n, k, p, a0), mul22(n, k, n2, d, p, a1), mul12(v2, k, v, p, a4), mul21(k, v, v2, p, a5), mul12(x, x2, d, p, a6), A.le_of_eq(Nat.mul(p, d), Nat.mul(d, p), A.mul_comm(p, d)), A.le_of_eq(Nat.mul(d, p), Nat.mul(p, d), A.mul_comm(d, p)), A.mul_le_mul_r(v2, 5n, p, five), b0, b1, c0, c1, b2)

def up_off_at(+dd: Nat, +p: Nat, +l: Nat, +g: Nat, +n: Nat, +v: Nat, +x: Nat, +w: Nat, +n2: Nat, +v2: Nat, +x2: Nat, +w2: Nat, +d: Nat, +k: Nat, +five: T.Le(v2, 5n), +a0: T.Le(Nat.add(n2, d), Nat.add(n, k)), +a1: T.Le(Nat.add(n, k), Nat.add(n2, d)), +a2: T.Le(w2, w), +a3: T.Le(w, w2), +a4: T.Le(v2, Nat.add(k, v)), +a5: T.Le(Nat.add(k, v), v2), +a6: T.Le(x, Nat.add(x2, d)), +b0: T.Le(Nat.add(l, Nat.mul(v, p)), Nat.add(Nat.add(Nat.mul(n, p), Nat.mul(5n, p)), Nat.mul(dd, p))), +b1: T.Le(l, Nat.add(Nat.add(Nat.add(Nat.mul(x, p), Nat.mul(25n, p)), Nat.mul(dd, p)), g)), +b2: T.Le(Nat.add(Nat.add(Nat.mul(n, p), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(l, Nat.mul(v, p)), p)), +c: M.Both(T.Le(Nat.sub(l, Nat.mul(p, d)), 0n), T.Le(l, Nat.mul(p, d)))) -> T.Le(Nat.add(Nat.add(Nat.mul(n2, p), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(v2, p)), p)):
  (+c0, +c1) = c
  up_off(Nat.mul(n2, p), Nat.mul(d, p), Nat.mul(n, p), Nat.mul(k, p), Nat.mul(v2, p), Nat.mul(v, p), Nat.mul(x, p), Nat.mul(x2, p), Nat.mul(p, d), p, l, Nat.mul(dd, p), g, Nat.sub(l, Nat.mul(p, d)), mul22(n2, d, n, k, p, a0), mul22(n, k, n2, d, p, a1), mul12(v2, k, v, p, a4), mul21(k, v, v2, p, a5), mul12(x, x2, d, p, a6), A.le_of_eq(Nat.mul(p, d), Nat.mul(d, p), A.mul_comm(p, d)), A.le_of_eq(Nat.mul(d, p), Nat.mul(p, d), A.mul_comm(d, p)), A.mul_le_mul_r(v2, 5n, p, five), b0, b1, c0, c1, b2)

def up_at(+dd: Nat, +p: Nat, +l: Nat, +g: Nat, +n: Nat, +v: Nat, +x: Nat, +w: Nat, +n2: Nat, +v2: Nat, +x2: Nat, +w2: Nat, +d: Nat, +k: Nat, +five: T.Le(v2, 5n), +a0: T.Le(Nat.add(n2, d), Nat.add(n, k)), +a1: T.Le(Nat.add(n, k), Nat.add(n2, d)), +a2: T.Le(w2, w), +a3: T.Le(w, w2), +a4: T.Le(v2, Nat.add(k, v)), +a5: T.Le(Nat.add(k, v), v2), +a6: T.Le(x, Nat.add(x2, d)), +b0: T.Le(Nat.add(l, Nat.mul(v, p)), Nat.add(Nat.add(Nat.mul(n, p), Nat.mul(5n, p)), Nat.mul(dd, p))), +b1: T.Le(l, Nat.add(Nat.add(Nat.add(Nat.mul(x, p), Nat.mul(25n, p)), Nat.mul(dd, p)), g)), +b2: T.Le(Nat.add(Nat.add(Nat.mul(n, p), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(l, Nat.mul(v, p)), p)), c: St.OneOf(M.Both(T.Le(l, Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(p, d))), T.Le(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(p, d)), l)), M.Both(T.Le(Nat.sub(l, Nat.mul(p, d)), 0n), T.Le(l, Nat.mul(p, d))))) -> T.Le(Nat.add(Nat.add(Nat.mul(n2, p), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(v2, p)), p)):
  match c:
    case Inl{+w9}:
      up_on_at(dd, p, l, g, n, v, x, w, n2, v2, x2, w2, d, k, five, a0, a1, a2, a3, a4, a5, a6, b0, b1, b2, w9)
    case Inr{+w9}:
      up_off_at(dd, p, l, g, n, v, x, w, n2, v2, x2, w2, d, k, five, a0, a1, a2, a3, a4, a5, a6, b0, b1, b2, w9)

def top_at(+dd: Nat, +p: Nat, +l: Nat, +g: Nat, +n: Nat, +v: Nat, +x: Nat, +w: Nat, +n2: Nat, +v2: Nat, +x2: Nat, +w2: Nat, +d: Nat, +k: Nat, +five: T.Le(v2, 5n), +a0: T.Le(Nat.add(n2, d), Nat.add(n, k)), +a1: T.Le(Nat.add(n, k), Nat.add(n2, d)), +a2: T.Le(w2, w), +a3: T.Le(w, w2), +a4: T.Le(v2, Nat.add(k, v)), +a5: T.Le(Nat.add(k, v), v2), +a6: T.Le(x, Nat.add(x2, d)), +b0: T.Le(Nat.add(l, Nat.mul(v, p)), Nat.add(Nat.add(Nat.mul(n, p), Nat.mul(5n, p)), Nat.mul(dd, p))), +b1: T.Le(l, Nat.add(Nat.add(Nat.add(Nat.mul(x, p), Nat.mul(25n, p)), Nat.mul(dd, p)), g)), h: St.OneOf(T.Le(n, v), T.Le(Nat.add(Nat.add(Nat.mul(n, p), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(l, Nat.mul(v, p)), p)))) -> St.OneOf(T.Le(n2, v2), T.Le(Nat.add(Nat.add(Nat.mul(n2, p), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(v2, p)), p))):
  match h:
    case Inl{+w9}:
      Inl{up_nat(n2, d, n, k, v, v2, a0, a5, w9)}
    case Inr{+w9}:
      Inr{up_at(dd, p, l, g, n, v, x, w, n2, v2, x2, w2, d, k, five, a0, a1, a2, a3, a4, a5, a6, b0, b1, w9, cut(l, Nat.mul(p, d)))}

def due_same(+wq: Nat, +g: Nat, +q: Nat, +w2q: Nat, +h0: T.Le(wq, g), +h1: T.Le(Nat.add(1n, g), Nat.add(wq, q)), +h2: T.Le(w2q, wq), +h3: T.Le(wq, w2q)) -> M.Both(T.Le(w2q, g), T.Le(Nat.add(1n, g), Nat.add(w2q, q))):
  (T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{2n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{2n}}], [w2q, g, wq], (h0, (h2, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.V{1n}}], [g, w2q, q, wq], (h1, (h3, Unit{})), {==}))

def low_join(+dd: Nat, +p: Nat, +l: Nat, +g: Nat, +n: Nat, +v: Nat, +x: Nat, +w: Nat, +n2: Nat, +v2: Nat, +x2: Nat, +w2: Nat, +d: Nat, +k: Nat, +lo: M.Both(T.Le(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(v2, p)), Nat.add(Nat.add(Nat.mul(n2, p), Nat.mul(5n, p)), Nat.mul(dd, p))), T.Le(Nat.sub(l, Nat.mul(p, d)), Nat.add(Nat.add(Nat.add(Nat.mul(x2, p), Nat.mul(25n, p)), Nat.mul(dd, p)), g))), +hi: St.OneOf(T.Le(n2, v2), T.Le(Nat.add(Nat.add(Nat.mul(n2, p), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(v2, p)), p))), +du: M.Both(T.Le(Nat.mul(w2, Nat.mul(p, 20n)), g), T.Le(Nat.add(1n, g), Nat.add(Nat.mul(w2, Nat.mul(p, 20n)), Nat.mul(p, 20n)))), +b5: T.Le(g, Nat.mul(5n, Nat.mul(p, 20n)))) -> M.Both(T.Le(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(v2, p)), Nat.add(Nat.add(Nat.mul(n2, p), Nat.mul(5n, p)), Nat.mul(dd, p))), M.Both(T.Le(Nat.sub(l, Nat.mul(p, d)), Nat.add(Nat.add(Nat.add(Nat.mul(x2, p), Nat.mul(25n, p)), Nat.mul(dd, p)), g)), M.Both(St.OneOf(T.Le(n2, v2), T.Le(Nat.add(Nat.add(Nat.mul(n2, p), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(v2, p)), p))), M.Both(T.Le(Nat.mul(w2, Nat.mul(p, 20n)), g), M.Both(T.Le(Nat.add(1n, g), Nat.add(Nat.mul(w2, Nat.mul(p, 20n)), Nat.mul(p, 20n))), T.Le(g, Nat.mul(5n, Nat.mul(p, 20n)))))))):
  (+c0, +c1) = lo
  (+d0, +d1) = du
  (c0, (c1, (hi, (d0, (d1, b5)))))

# The books after a visit in which d smelters worked and k were visited.
def book_visit(+dd: Nat, +p: Nat, +l: Nat, +g: Nat, +n: Nat, +v: Nat, +x: Nat, +w: Nat, +n2: Nat, +v2: Nat, +x2: Nat, +w2: Nat, +d: Nat, +k: Nat, +five: T.Le(v2, 5n), +a0: T.Le(Nat.add(n2, d), Nat.add(n, k)), +a1: T.Le(Nat.add(n, k), Nat.add(n2, d)), +a2: T.Le(w2, w), +a3: T.Le(w, w2), +a4: T.Le(v2, Nat.add(k, v)), +a5: T.Le(Nat.add(k, v), v2), +a6: T.Le(x, Nat.add(x2, d)), +b: BookOn(dd, p, l, g, n, v, x, w)) -> BookOn(dd, p, Nat.sub(l, Nat.mul(p, d)), g, n2, v2, x2, w2):
  (+b0, +r0) = b
  (+b1, +r1) = r0
  (+b2, +r2) = r1
  (+b3, +r3) = r2
  (+b4, +b5) = r3
  low_join(dd, p, l, g, n, v, x, w, n2, v2, x2, w2, d, k, low_at(dd, p, l, g, n, v, x, w, n2, v2, x2, w2, d, k, five, a0, a1, a2, a3, a4, a5, a6, b0, b1, cut(l, Nat.mul(p, d))), top_at(dd, p, l, g, n, v, x, w, n2, v2, x2, w2, d, k, five, a0, a1, a2, a3, a4, a5, a6, b0, b1, b2),
    due_same(Nat.mul(w, Nat.mul(p, 20n)), g, Nat.mul(p, 20n), Nat.mul(w2, Nat.mul(p, 20n)), b3, b4, A.mul_le_mul_r(w2, w, Nat.mul(p, 20n), a2), A.mul_le_mul_r(w, w2, Nat.mul(p, 20n), a3)), b5)

# ---- The predicate ----

def Good(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +h: G.Mem) -> Data:
  M.Both(G.Know(Du.f_t(f), b, h, G.see(Du.f_l(f), z)), Book(dd, m, lag, gs, h, G.see(Du.f_l(f), z)))

# What the sand half keeps: there are numbers that fit the print and the books.
def Sand(+dd: Nat, x: Sm.Spot) -> Data:
  match x:
    case Sm.Spot{+f, +m, +owed, +b, +c, +z, +lag, +gc, +gs}:
      Sigma<&2, &2, G.Mem, +h => Good(dd, f, m, b, z, lag, gs, h)>

# What the coal half has to show of a visit: such numbers (Sand gives them) with which a smelter that stands still is allowed to.
def Fine(+dd: Nat, +ev: Ff.Ev, x: Sm.Spot) -> Data:
  match x:
    case Sm.Spot{+f, +m, +owed, +b, +c, +z, +lag, +gc, +gs}:
      Sigma<&2, &2, G.Mem, +h => M.Both(Good(dd, f, m, b, z, lag, gs, h), N.FineAt(Du.env(f, b, c), ev, z, h))>

# At most five smelters are visited, and n is at most 1225.
def five_in(+sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +bins: H.Bins(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve)) -> T.Le(Nat.add(Nat.add(Nat.add(Nat.add(vl, vh), va), vr), ve), 5n):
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
  T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.K{5n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.K{4n}}, T.Claim{T.V{4n}, T.K{1n}}], [vl, vh, va, vr, ve], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.K{4n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{3n}}, T.Claim{T.V{3n}, T.K{1n}}], [vl, vh, va, vr], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{3n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{2n}}, T.Claim{T.V{2n}, T.K{1n}}], [vl, vh, va], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{2n}}, [T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}], [vl, vh], (b2, (b5, Unit{})), {==}) : T.Le(Nat.add(vl, vh), 2n)}, (b8, Unit{})), {==}) : T.Le(Nat.add(Nat.add(vl, vh), va), 3n)}, (b11, Unit{})), {==}) : T.Le(Nat.add(Nat.add(Nat.add(vl, vh), va), vr), 4n)}, (b14, Unit{})), {==})

def five_of(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo})) -> T.Le(Nat.add(Nat.add(Nat.add(Nat.add(vl, vh), va), vr), ve), 5n):
  (+held, +kk) = know
  (+inv, +bh) = held
  (+bins, +tl) = bh
  five_in(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, bins)

def no_room(+n: Nat, +c: Nat, +h0: T.Le(Nat.add(n, c), 1225n)) -> T.Le(n, 1225n):
  T.lin(T.Claim{T.V{0n}, T.K{1225n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1225n}}], [n, c], (h0, Unit{}), {==})

def most_in(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +inv: S.Inv(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), n, c, x6, x8, u6, u8, q, k, p, z, t)) -> T.Le(n, 1225n):
  (+main, +r0) = inv
  (+m0, +r1) = main
  no_room(n, c, m0)

def most_of(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo})) -> T.Le(n, 1225n):
  (+held, +kk) = know
  (+inv, +bh) = held
  most_in(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, inv)

def on_goes(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +z2: F.Z, +d: Nat, +k: Nat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +n_: Nat, +c_: Nat, +x6_: Nat, +x8_: Nat, +u6_: Nat, +u8_: Nat, +w_: Nat, +book: Book(dd, m, lag, gs, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +know2: G.Know(Du.f_t(f), b, G.Mem{n_, c_, x6_, x8_, u6_, u8_, w_}, G.see(Du.f_l(f), z2)), +goes: G.Goes(d, k, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z), G.Mem{n_, c_, x6_, x8_, u6_, u8_, w_}, G.see(Du.f_l(f), z2))) -> Sigma<&2, &2, G.Mem, +h => Good(dd, f, m, b, z2, Nat.sub(lag, Nat.mul(m, d)), gs, h)>:
  (+a0, +e0) = goes
  (+a1, +e1) = e0
  (+a2, +e2) = e1
  (+a3, +e3) = e2
  (+a4, +e4) = e3
  (+a5, +e5) = e4
  (G.Mem{n_, c_, x6_, x8_, u6_, u8_, w_}, (know2, book_visit(dd, m, lag, gs, n, Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, F.p_sand(F.z_l(z))), F.p_left(F.z_l(z))), Nat.mul(20n, F.p_sand(F.z_h(z)))), F.p_left(F.z_h(z))), Nat.mul(20n, F.p_sand(F.z_a(z)))), F.p_left(F.z_a(z))), Nat.mul(20n, F.p_sand(F.z_r(z)))), F.p_left(F.z_r(z))), Nat.mul(20n, F.p_sand(F.z_e(z)))), F.p_left(F.z_e(z))), Nat.mul(20n, F.k_n(F.z_p(z)))), Nat.mul(20n, F.k_n(F.z_y(z)))), w, n_, Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z2), 7n), L.count(F.z_done(z2), 5n)), L.count(F.z_done(z2), 0n)), L.count(F.z_done(z2), 3n)), L.count(F.z_done(z2), 9n)), Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, F.p_sand(F.z_l(z2))), F.p_left(F.z_l(z2))), Nat.mul(20n, F.p_sand(F.z_h(z2)))), F.p_left(F.z_h(z2))), Nat.mul(20n, F.p_sand(F.z_a(z2)))), F.p_left(F.z_a(z2))), Nat.mul(20n, F.p_sand(F.z_r(z2)))), F.p_left(F.z_r(z2))), Nat.mul(20n, F.p_sand(F.z_e(z2)))), F.p_left(F.z_e(z2))), Nat.mul(20n, F.k_n(F.z_p(z2)))), Nat.mul(20n, F.k_n(F.z_y(z2)))), w_, d, k, five_of(Du.f_t(f), b, n_, c_, x6_, x8_, u6_, u8_, w_, F.p_sand(F.z_l(z2)), F.p_left(F.z_l(z2)), L.count(F.z_done(z2), 7n), F.p_sand(F.z_h(z2)), F.p_left(F.z_h(z2)), L.count(F.z_done(z2), 5n), F.p_sand(F.z_a(z2)), F.p_left(F.z_a(z2)), L.count(F.z_done(z2), 0n), F.p_sand(F.z_r(z2)), F.p_left(F.z_r(z2)), L.count(F.z_done(z2), 3n), F.p_sand(F.z_e(z2)), F.p_left(F.z_e(z2)), L.count(F.z_done(z2), 9n), F.k_n(F.z_p(z2)), F.k_n(F.z_y(z2)), L.count(F.z_done(z2), 14n), L.count(F.z_done(z2), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z2)))), F.z_u(z2), L.count(F.z_done(z2), 2n), F.z_v(z2), L.count(F.z_done(z2), 8n), know2), a0, a1, a2, a3, a4, a5, e5, book)))

def on_mem(m2: G.Mem, +dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +z2: F.Z, +d: Nat, +k: Nat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +book: Book(dd, m, lag, gs, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +know2: G.Know(Du.f_t(f), b, m2, G.see(Du.f_l(f), z2)), +goes: G.Goes(d, k, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z), m2, G.see(Du.f_l(f), z2))) -> Sigma<&2, &2, G.Mem, +h => Good(dd, f, m, b, z2, Nat.sub(lag, Nat.mul(m, d)), gs, h)>:
  match m2:
    case G.Mem{+n_, +c_, +x6_, +x8_, +u6_, +u8_, +w_}:
      on_goes(dd, f, m, b, z, lag, gs, z2, d, k, n, c, x6, x8, u6, u8, w, n_, c_, x6_, x8_, u6_, u8_, w_, book, know2, goes)

def on_step(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +z2: F.Z, +d: Nat, +k: Nat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +book: Book(dd, m, lag, gs, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z)), +st: G.Step(Du.f_t(f), b, G.Mem{n, c, x6, x8, u6, u8, w}, G.see(Du.f_l(f), z), G.see(Du.f_l(f), z2), d, k)) -> Sigma<&2, &2, G.Mem, +h => Good(dd, f, m, b, z2, Nat.sub(lag, Nat.mul(m, d)), gs, h)>:
  (+m2, +r) = st
  (+know2, +goes) = r
  on_mem(m2, dd, f, m, b, z, lag, gs, z2, d, k, n, c, x6, x8, u6, u8, w, book, know2, goes)

def on_visit2(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +c: Nat, +ev: Ff.Ev, +n: Nat, +c_: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +does: Ff.Does(Du.env(f, b, c), ev, z), +fresh: {L.count(F.z_done(z), Ff.at(ev)) == 0n : Nat}, +good: Good(dd, f, m, b, z, lag, gs, G.Mem{n, c_, x6, x8, u6, u8, w}), +fine: N.FineAt(Du.env(f, b, c), ev, z, G.Mem{n, c_, x6, x8, u6, u8, w})) -> Sigma<&2, &2, G.Mem, +h2 => Good(dd, f, m, b, Ff.after(Du.env(f, b, c), ev, z), Nat.sub(lag, Nat.mul(m, Sm.works(ev))), gs, h2)>:
  (+know, +book) = good
  on_step(dd, f, m, b, z, lag, gs, Ff.after(Du.env(f, b, c), ev, z), Sm.works(ev), N.oven(ev), n, c_, x6, x8, u6, u8, w, book,
    Vi.visit(ev, Du.env(f, b, c), z, n, c_, x6, x8, u6, u8, w, know, fresh, fine, does))

def on_visit(h: G.Mem, +dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +c: Nat, +ev: Ff.Ev, +does: Ff.Does(Du.env(f, b, c), ev, z), +fresh: {L.count(F.z_done(z), Ff.at(ev)) == 0n : Nat}, +good: Good(dd, f, m, b, z, lag, gs, h), +fine: N.FineAt(Du.env(f, b, c), ev, z, h)) -> Sigma<&2, &2, G.Mem, +h2 => Good(dd, f, m, b, Ff.after(Du.env(f, b, c), ev, z), Nat.sub(lag, Nat.mul(m, Sm.works(ev))), gs, h2)>:
  match h:
    case G.Mem{+n, +c_, +x6, +x8, +u6, +u8, +w}:
      on_visit2(dd, f, m, b, z, lag, gs, c, ev, n, c_, x6, x8, u6, u8, w, does, fresh, good, fine)

def visits_at(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +c: Nat, +ev: Ff.Ev, +does: Ff.Does(Du.env(f, b, c), ev, z), +fresh: {L.count(F.z_done(z), Ff.at(ev)) == 0n : Nat}, +g: Sigma<&2, &2, G.Mem, +h => M.Both(Good(dd, f, m, b, z, lag, gs, h), N.FineAt(Du.env(f, b, c), ev, z, h))>) -> Sigma<&2, &2, G.Mem, +h2 => Good(dd, f, m, b, Ff.after(Du.env(f, b, c), ev, z), Nat.sub(lag, Nat.mul(m, Sm.works(ev))), gs, h2)>:
  (+h, +r) = g
  (+good, +fine) = r
  on_visit(h, dd, f, m, b, z, lag, gs, c, ev, does, fresh, good, fine)

# FiveSeam.SandVisits for these two.
def sand_visits(+dd: Nat, x: Sm.Spot, +ev: Ff.Ev, +p: Sm.Par(x), +s: Sand(dd, x), +v: Sm.Visit(ev, x), +g: Fine(dd, ev, x)) -> Sand(dd, Sm.visited(ev, x)):
  match x:
    case Sm.Spot{+f, +m, +owed, +b, +c, +z, +lag, +gc, +gs}:
      (+does, +r) = v
      (+fresh, +facts) = r
      visits_at(dd, f, m, b, z, lag, gs, c, ev, does, fresh, g)

# ---- The bound ----

def bound_on(+l: Nat, +vp: Nat, +np: Nat, +p: Nat, +ddp: Nat, +h0: T.Le(Nat.add(l, vp), Nat.add(Nat.add(np, Nat.mul(5n, p)), ddp)), +h1: T.Le(np, Nat.mul(1225n, p))) -> T.Le(l, Nat.add(Nat.mul(1230n, p), ddp)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{1230n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.Times{5n, T.V{1n}}}, T.V{2n}}}, T.Claim{T.V{4n}, T.Times{1225n, T.V{1n}}}], [l, p, ddp, vp, np], (h0, (h1, Unit{})), {==})

def bound_sum(+dd: Nat, +p: Nat, +l: Nat, +h: T.Le(l, Nat.add(Nat.mul(1230n, p), Nat.mul(dd, p)))) -> T.Le(l, Nat.mul(Nat.add(1230n, dd), p)):
  %Equal.sym(Nat, Nat.mul(Nat.add(1230n, dd), p), Nat.add(Nat.mul(1230n, p), Nat.mul(dd, p)), A.add_mul(1230n, dd, p)) : T.Le(l, _)
  h

def bound_good(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +good: Good(dd, f, m, b, z, lag, gs, G.Mem{n, c, x6, x8, u6, u8, w})) -> T.Le(lag, Nat.mul(Nat.add(1230n, dd), m)):
  (+know, +book) = good
  (+b0, +r0) = book
  bound_sum(dd, m, lag, bound_on(lag, Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(L.count(F.z_done(z), 7n), L.count(F.z_done(z), 5n)), L.count(F.z_done(z), 0n)), L.count(F.z_done(z), 3n)), L.count(F.z_done(z), 9n)), m), Nat.mul(n, m), m, Nat.mul(dd, m), b0, A.mul_le_mul_r(n, 1225n, m, most_of(Du.f_t(f), b, n, c, x6, x8, u6, u8, w, F.p_sand(F.z_l(z)), F.p_left(F.z_l(z)), L.count(F.z_done(z), 7n), F.p_sand(F.z_h(z)), F.p_left(F.z_h(z)), L.count(F.z_done(z), 5n), F.p_sand(F.z_a(z)), F.p_left(F.z_a(z)), L.count(F.z_done(z), 0n), F.p_sand(F.z_r(z)), F.p_left(F.z_r(z)), L.count(F.z_done(z), 3n), F.p_sand(F.z_e(z)), F.p_left(F.z_e(z)), L.count(F.z_done(z), 9n), F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(Du.f_l(f)), F.k_turn(F.z_p(z)))), F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n), know))))

def bound_mem(h: G.Mem, +dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +good: Good(dd, f, m, b, z, lag, gs, h)) -> T.Le(lag, Nat.mul(Nat.add(1230n, dd), m)):
  match h:
    case G.Mem{+n, +c, +x6, +x8, +u6, +u8, +w}:
      bound_good(dd, f, m, b, z, lag, gs, n, c, x6, x8, u6, u8, w, good)

def bound_at(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +s: Sigma<&2, &2, G.Mem, +h => Good(dd, f, m, b, z, lag, gs, h)>) -> T.Le(lag, Nat.mul(Nat.add(1230n, dd), m)):
  (+h, +good) = s
  bound_mem(h, dd, f, m, b, z, lag, gs, good)

# FiveSeam.Bounds, with dd ticks more.
def bounds(+dd: Nat, x: Sm.Spot, +p: Sm.Par(x), +s: Sand(dd, x)) -> T.Le(Sm.s_lag(x), Nat.mul(Nat.add(1230n, dd), Sm.s_m(x))):
  match x:
    case Sm.Spot{+f, +m, +owed, +b, +c, +z, +lag, +gc, +gs}:
      bound_at(dd, f, m, b, z, lag, gs, s)
