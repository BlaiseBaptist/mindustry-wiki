import Base
import ./Arith.bend as A
import ./FiveDusk.bend as Du
import ./FiveEnd.bend as En5
import ./FiveFacts.bend as Ff
import ./FiveOven.bend as Ov
import ./FiveSand.bend as S
import ./FiveSandGlue.bend as G
import ./FiveSandGlueClock.bend as C
import ./FiveSandGlueFine.bend as N
import ./FiveSandGlueHeld.bend as H
import ./FiveSandGlueRoom.bend as R
import ./FiveSandGlueLift.bend as U
import ./FiveSandGlueVisit.bend as Vi
import ./FiveSeam.bend as Sm
import ./FiveState.bend as F
import ./Law.bend as L
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The sand half as a predicate on the seam of the print with five smelters (FiveSeam.Spot), and that each visit keeps it.
# lag counts in parts, p of them a smelter-tick. dd: ticks that sand leaves to coal on top of FiveSand's 1025.
# r: the room that the coal half keeps, in parts.
# Written by explore/other/bend/gluez.py.

# ---- The books ----

# n, c: FiveSand's numbers. v: the smelters visited, x: 20 for each sand in the print, and the steps left. l: the lag, g: the parts of the sand due.
# w: whole sands in g. The lag is about n + 5 + dd - v ticks, with the room n + c + 5 + dd - v, and it is covered by the sand in the print and the sand due.
def BookOn(+dd: Nat, +p: Nat, +l: Nat, +g: Nat, +r: Nat, +n: Nat, +c: Nat, +v: Nat, +x: Nat, +w: Nat) -> Data:
  M.Both(T.Le(Nat.add(l, Nat.mul(v, p)), Nat.add(Nat.add(Nat.mul(n, p), Nat.mul(5n, p)), Nat.mul(dd, p))), M.Both(T.Le(l, Nat.add(Nat.add(Nat.add(Nat.mul(x, p), Nat.mul(25n, p)), Nat.mul(dd, p)), g)), M.Both(St.OneOf(T.Le(n, v), T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(n, p)), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(l, Nat.mul(v, p)), p))), M.Both(T.Le(Nat.mul(w, Nat.mul(p, 20n)), g), M.Both(T.Le(Nat.add(1n, g), Nat.add(Nat.mul(w, Nat.mul(p, 20n)), Nat.mul(p, 20n))), M.Both(T.Le(g, Nat.mul(5n, Nat.mul(p, 20n))), T.Le(Nat.add(Nat.add(l, Nat.mul(v, p)), r), Nat.add(Nat.add(Nat.add(Nat.mul(n, p), Nat.mul(c, p)), Nat.mul(5n, p)), Nat.mul(dd, p)))))))))

def Book(+dd: Nat, +p: Nat, +l: Nat, +g: Nat, +r: Nat, m: G.Mem, s: G.See) -> Data:
  match m s:
    case G.Mem{+n, +c, +x6, +x8, +u6, +u8, +w} G.See{+sl, +fl, +vl, +sh, +fh, +vh, +sa, +fa, +va, +sr, +fr, +vr, +se, +fe, +ve, +q, +y, +vy, +vp, +et, +u, +vu, +o, +vo}:
      BookOn(dd, p, l, g, r, n, c, Nat.add(Nat.add(Nat.add(Nat.add(vl, vh), va), vr), ve), Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, sl), fl), Nat.mul(20n, sh)), fh), Nat.mul(20n, sa)), fa), Nat.mul(20n, sr)), fr), Nat.mul(20n, se)), fe), Nat.mul(20n, q)), Nat.mul(20n, y)), w)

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

# ---- The least number of ticks that covers g parts, with a given ----

def step_up(+jp: Nat, +a: Nat, +g: Nat, +p: Nat, +h0: T.Le(Nat.add(Nat.add(1n, jp), a), g)) -> T.Le(Nat.add(Nat.add(1n, Nat.add(p, jp)), a), Nat.add(g, p)):
  T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{0n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}, T.V{3n}}], [p, jp, a, g], (h0, Unit{}), {==})

def least_0(+p: Nat, +a: Nat, +g: Nat, h: St.OneOf(T.Le(g, a), T.Le(Nat.add(1n, a), g))) -> St.OneOf(T.Le(Nat.add(1n, Nat.add(Nat.mul(0n, p), a)), g), Sigma<&2, &2, Nat, +c1 => M.Both(T.Le(c1, 0n), M.Both(T.Le(g, Nat.add(Nat.mul(c1, p), a)), St.OneOf(T.Le(c1, 0n), T.Le(Nat.add(1n, Nat.add(Nat.mul(c1, p), a)), Nat.add(g, p)))))>):
  match h:
    case Inl{+h1}:
      Inr{(0n, ({==}, (h1, Inl{{==}})))}
    case Inr{+h1}:
      Inl{h1}

def least_keep(+j: Nat, +p: Nat, +a: Nat, +g: Nat, +h: Sigma<&2, &2, Nat, +c1 => M.Both(T.Le(c1, j), M.Both(T.Le(g, Nat.add(Nat.mul(c1, p), a)), St.OneOf(T.Le(c1, 0n), T.Le(Nat.add(1n, Nat.add(Nat.mul(c1, p), a)), Nat.add(g, p)))))>) -> Sigma<&2, &2, Nat, +c1 => M.Both(T.Le(c1, 1n+j), M.Both(T.Le(g, Nat.add(Nat.mul(c1, p), a)), St.OneOf(T.Le(c1, 0n), T.Le(Nat.add(1n, Nat.add(Nat.mul(c1, p), a)), Nat.add(g, p)))))>:
  (+c1, +r0) = h
  (+h0, +r1) = r0
  (c1, (A.le_trans(c1, j, 1n+j, h0, A.le_succ(j)), r1))

def least_1(+j: Nat, +p: Nat, +a: Nat, +g: Nat, h: St.OneOf(T.Le(g, Nat.add(Nat.mul(1n+j, p), a)), T.Le(Nat.add(1n, Nat.add(Nat.mul(1n+j, p), a)), g)), rec: St.OneOf(T.Le(Nat.add(1n, Nat.add(Nat.mul(j, p), a)), g), Sigma<&2, &2, Nat, +c1 => M.Both(T.Le(c1, j), M.Both(T.Le(g, Nat.add(Nat.mul(c1, p), a)), St.OneOf(T.Le(c1, 0n), T.Le(Nat.add(1n, Nat.add(Nat.mul(c1, p), a)), Nat.add(g, p)))))>)) -> St.OneOf(T.Le(Nat.add(1n, Nat.add(Nat.mul(1n+j, p), a)), g), Sigma<&2, &2, Nat, +c1 => M.Both(T.Le(c1, 1n+j), M.Both(T.Le(g, Nat.add(Nat.mul(c1, p), a)), St.OneOf(T.Le(c1, 0n), T.Le(Nat.add(1n, Nat.add(Nat.mul(c1, p), a)), Nat.add(g, p)))))>):
  match h rec:
    case Inr{+h1} +q:
      Inl{h1}
    case Inl{+h1} Inl{+h2}:
      Inr{(1n+j, (A.le_refl(1n+j), (h1, Inr{step_up(Nat.mul(j, p), a, g, p, h2)})))}
    case Inl{+h1} Inr{+h2}:
      Inr{least_keep(j, p, a, g, h2)}

def least(j: Nat, +p: Nat, +a: Nat, +g: Nat) -> St.OneOf(T.Le(Nat.add(1n, Nat.add(Nat.mul(j, p), a)), g), Sigma<&2, &2, Nat, +c1 => M.Both(T.Le(c1, j), M.Both(T.Le(g, Nat.add(Nat.mul(c1, p), a)), St.OneOf(T.Le(c1, 0n), T.Le(Nat.add(1n, Nat.add(Nat.mul(c1, p), a)), Nat.add(g, p)))))>):
  match j:
    case 0n:
      least_0(p, a, g, S.cmp(g, a))
    case 1n++i:
      least_1(i, p, a, g, S.cmp(g, Nat.add(Nat.mul(1n+i, p), a)), least(i, p, a, g))

def least_get(+j: Nat, +p: Nat, +a: Nat, +g: Nat, +h: T.Le(g, Nat.add(Nat.mul(j, p), a)), q: St.OneOf(T.Le(Nat.add(1n, Nat.add(Nat.mul(j, p), a)), g), Sigma<&2, &2, Nat, +c1 => M.Both(T.Le(c1, j), M.Both(T.Le(g, Nat.add(Nat.mul(c1, p), a)), St.OneOf(T.Le(c1, 0n), T.Le(Nat.add(1n, Nat.add(Nat.mul(c1, p), a)), Nat.add(g, p)))))>)) -> Sigma<&2, &2, Nat, +c1 => M.Both(T.Le(c1, j), M.Both(T.Le(g, Nat.add(Nat.mul(c1, p), a)), St.OneOf(T.Le(c1, 0n), T.Le(Nat.add(1n, Nat.add(Nat.mul(c1, p), a)), Nat.add(g, p)))))>:
  match q:
    case Inl{+h1}:
      Empty.absurd(Sigma<&2, &2, Nat, +c1 => M.Both(T.Le(c1, j), M.Both(T.Le(g, Nat.add(Nat.mul(c1, p), a)), St.OneOf(T.Le(c1, 0n), T.Le(Nat.add(1n, Nat.add(Nat.mul(c1, p), a)), Nat.add(g, p)))))>, U.never(Nat.add(Nat.mul(j, p), a), A.le_trans(Nat.add(1n, Nat.add(Nat.mul(j, p), a)), g, Nat.add(Nat.mul(j, p), a), h1, h)))
    case Inr{+h1}:
      h1

def least_at(+j: Nat, +p: Nat, +a: Nat, +g: Nat, +h: T.Le(g, Nat.add(Nat.mul(j, p), a))) -> Sigma<&2, &2, Nat, +c1 => M.Both(T.Le(c1, j), M.Both(T.Le(g, Nat.add(Nat.mul(c1, p), a)), St.OneOf(T.Le(c1, 0n), T.Le(Nat.add(1n, Nat.add(Nat.mul(c1, p), a)), Nat.add(g, p)))))>:
  least_get(j, p, a, g, h, least(j, p, a, g))

# ---- A visit ----

def low_on(+n2p: Nat, +dp: Nat, +np: Nat, +kp: Nat, +v2p: Nat, +vp: Nat, +xp: Nat, +x2p: Nat, +dq: Nat, +p: Nat, +l: Nat, +ddp: Nat, +g: Nat, +l2: Nat, +h0: T.Le(Nat.add(n2p, dp), Nat.add(np, kp)), +h1: T.Le(Nat.add(np, kp), Nat.add(n2p, dp)), +h2: T.Le(v2p, Nat.add(kp, vp)), +h3: T.Le(Nat.add(kp, vp), v2p), +h4: T.Le(xp, Nat.add(x2p, dp)), +h5: T.Le(dq, dp), +h6: T.Le(dp, dq), +h7: T.Le(v2p, Nat.mul(5n, p)), +h8: T.Le(Nat.add(l, vp), Nat.add(Nat.add(np, Nat.mul(5n, p)), ddp)), +h9: T.Le(l, Nat.add(Nat.add(Nat.add(xp, Nat.mul(25n, p)), ddp), g)), +h10: T.Le(l, Nat.add(l2, dq)), +h11: T.Le(Nat.add(l2, dq), l)) -> M.Both(T.Le(Nat.add(l2, v2p), Nat.add(Nat.add(n2p, Nat.mul(5n, p)), ddp)), T.Le(l2, Nat.add(Nat.add(Nat.add(x2p, Nat.mul(25n, p)), ddp), g))):
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Times{5n, T.V{3n}}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.Times{5n, T.V{3n}}}, T.V{4n}}, T.V{6n}}}, T.Claim{T.Plus{T.V{0n}, T.V{6n}}, T.V{5n}}], [l2, v2p, n2p, p, ddp, l, dq], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.Times{5n, T.V{3n}}}, T.V{4n}}, T.V{5n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{6n}}, T.Plus{T.Plus{T.V{2n}, T.V{7n}}, T.V{5n}}}, T.Claim{T.Plus{T.V{1n}, T.V{7n}}, T.Plus{T.Plus{T.V{6n}, T.Times{5n, T.V{3n}}}, T.V{4n}}}], [v2p, l, n2p, p, ddp, dq, np, vp], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{5n}}, T.V{3n}}}, T.Claim{T.V{5n}, T.V{4n}}], [v2p, np, n2p, vp, dq, dp], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{5n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.V{4n}}}], [v2p, np, n2p, dp, vp, kp], (h1, (h2, Unit{})), {==}) : T.Le(Nat.add(v2p, np), Nat.add(Nat.add(n2p, dp), vp))}, (h6, Unit{})), {==}) : T.Le(Nat.add(v2p, np), Nat.add(Nat.add(n2p, vp), dq))}, (h8, Unit{})), {==}) : T.Le(Nat.add(v2p, l), Nat.add(Nat.add(Nat.add(n2p, Nat.mul(5n, p)), ddp), dq))}, (h11, Unit{})), {==}), T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.Times{25n, T.V{2n}}}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.V{5n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{1n}, T.Times{25n, T.V{2n}}}, T.V{3n}}, T.V{4n}}, T.V{6n}}}, T.Claim{T.Plus{T.V{0n}, T.V{6n}}, T.V{5n}}], [l2, x2p, p, ddp, g, l, dq], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{1n}, T.Times{25n, T.V{2n}}}, T.V{3n}}, T.V{4n}}, T.V{5n}}}, [T.Claim{T.V{6n}, T.Plus{T.V{1n}, T.V{5n}}}, T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{6n}, T.Times{25n, T.V{2n}}}, T.V{3n}}, T.V{4n}}}], [l, x2p, p, ddp, g, dq, xp], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Claim{T.V{3n}, T.V{2n}}], [xp, x2p, dq, dp], (h4, (h6, Unit{})), {==}) : T.Le(xp, Nat.add(x2p, dq))}, (h9, Unit{})), {==}) : T.Le(l, Nat.add(Nat.add(Nat.add(Nat.add(x2p, Nat.mul(25n, p)), ddp), g), dq))}, (h11, Unit{})), {==}))

def low_off(+n2p: Nat, +dp: Nat, +np: Nat, +kp: Nat, +v2p: Nat, +vp: Nat, +xp: Nat, +x2p: Nat, +dq: Nat, +p: Nat, +l: Nat, +ddp: Nat, +g: Nat, +l2: Nat, +h0: T.Le(Nat.add(n2p, dp), Nat.add(np, kp)), +h1: T.Le(Nat.add(np, kp), Nat.add(n2p, dp)), +h2: T.Le(v2p, Nat.add(kp, vp)), +h3: T.Le(Nat.add(kp, vp), v2p), +h4: T.Le(xp, Nat.add(x2p, dp)), +h5: T.Le(dq, dp), +h6: T.Le(dp, dq), +h7: T.Le(v2p, Nat.mul(5n, p)), +h8: T.Le(Nat.add(l, vp), Nat.add(Nat.add(np, Nat.mul(5n, p)), ddp)), +h9: T.Le(l, Nat.add(Nat.add(Nat.add(xp, Nat.mul(25n, p)), ddp), g)), +h10: T.Le(l2, 0n), +h11: T.Le(l, dq)) -> M.Both(T.Le(Nat.add(l2, v2p), Nat.add(Nat.add(n2p, Nat.mul(5n, p)), ddp)), T.Le(l2, Nat.add(Nat.add(Nat.add(x2p, Nat.mul(25n, p)), ddp), g))):
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.Times{5n, T.V{3n}}}, T.V{4n}}}, [T.Claim{T.V{1n}, T.Times{5n, T.V{3n}}}, T.Claim{T.V{0n}, T.K{0n}}], [l2, v2p, n2p, p, ddp], (h7, (h10, Unit{})), {==}), T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.Times{25n, T.V{2n}}}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.V{0n}, T.K{0n}}], [l2, x2p, p, ddp, g], (h10, Unit{}), {==}))

def up_on(+n2p: Nat, +dp: Nat, +np: Nat, +kp: Nat, +v2p: Nat, +vp: Nat, +xp: Nat, +x2p: Nat, +dq: Nat, +p: Nat, +l: Nat, +ddp: Nat, +g: Nat, +l2: Nat, +h0: T.Le(Nat.add(n2p, dp), Nat.add(np, kp)), +h1: T.Le(Nat.add(np, kp), Nat.add(n2p, dp)), +h2: T.Le(v2p, Nat.add(kp, vp)), +h3: T.Le(Nat.add(kp, vp), v2p), +h4: T.Le(xp, Nat.add(x2p, dp)), +h5: T.Le(dq, dp), +h6: T.Le(dp, dq), +h7: T.Le(v2p, Nat.mul(5n, p)), +h8: T.Le(Nat.add(l, vp), Nat.add(Nat.add(np, Nat.mul(5n, p)), ddp)), +h9: T.Le(l, Nat.add(Nat.add(Nat.add(xp, Nat.mul(25n, p)), ddp), g)), +h10: T.Le(l, Nat.add(l2, dq)), +h11: T.Le(Nat.add(l2, dq), l), +h12: T.Le(Nat.add(Nat.add(Nat.add(1n, np), Nat.mul(5n, p)), ddp), Nat.add(Nat.add(l, vp), p))) -> T.Le(Nat.add(Nat.add(Nat.add(1n, n2p), Nat.mul(5n, p)), ddp), Nat.add(Nat.add(l2, v2p), p)):
  T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{1n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{5n}}, T.V{6n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{7n}}}, T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{7n}}, T.Times{5n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.V{6n}, T.V{5n}}, T.V{1n}}}], [n2p, p, ddp, l2, v2p, vp, l, np], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{6n}}, T.Plus{T.V{4n}, T.V{5n}}}, T.Claim{T.V{2n}, T.Plus{T.V{3n}, T.V{6n}}}], [n2p, vp, l, l2, v2p, np, dq], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{5n}}, T.V{1n}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{2n}, T.V{5n}}], [n2p, vp, dq, v2p, np, dp], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{4n}, T.V{5n}}}, T.Claim{T.Plus{T.V{5n}, T.V{2n}}, T.V{3n}}], [n2p, dp, vp, v2p, np, kp], (h0, (h3, Unit{})), {==}) : T.Le(Nat.add(Nat.add(n2p, dp), vp), Nat.add(v2p, np))}, (h5, Unit{})), {==}) : T.Le(Nat.add(Nat.add(n2p, vp), dq), Nat.add(v2p, np))}, (h10, Unit{})), {==}) : T.Le(Nat.add(Nat.add(n2p, vp), l), Nat.add(Nat.add(l2, v2p), np))}, (h12, Unit{})), {==})

def up_off(+n2p: Nat, +dp: Nat, +np: Nat, +kp: Nat, +v2p: Nat, +vp: Nat, +xp: Nat, +x2p: Nat, +dq: Nat, +p: Nat, +l: Nat, +ddp: Nat, +g: Nat, +l2: Nat, +h0: T.Le(Nat.add(n2p, dp), Nat.add(np, kp)), +h1: T.Le(Nat.add(np, kp), Nat.add(n2p, dp)), +h2: T.Le(v2p, Nat.add(kp, vp)), +h3: T.Le(Nat.add(kp, vp), v2p), +h4: T.Le(xp, Nat.add(x2p, dp)), +h5: T.Le(dq, dp), +h6: T.Le(dp, dq), +h7: T.Le(v2p, Nat.mul(5n, p)), +h8: T.Le(Nat.add(l, vp), Nat.add(Nat.add(np, Nat.mul(5n, p)), ddp)), +h9: T.Le(l, Nat.add(Nat.add(Nat.add(xp, Nat.mul(25n, p)), ddp), g)), +h10: T.Le(l2, 0n), +h11: T.Le(l, dq), +h12: T.Le(Nat.add(Nat.add(Nat.add(1n, np), Nat.mul(5n, p)), ddp), Nat.add(Nat.add(l, vp), p))) -> T.Le(Nat.add(Nat.add(Nat.add(1n, n2p), Nat.mul(5n, p)), ddp), Nat.add(Nat.add(l2, v2p), p)):
  T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Times{5n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{1n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{5n}}, T.V{6n}}, T.Plus{T.V{4n}, T.V{7n}}}, T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{7n}}, T.Times{5n, T.V{1n}}}, T.V{2n}}, T.Plus{T.Plus{T.V{6n}, T.V{5n}}, T.V{1n}}}], [n2p, p, ddp, l2, v2p, vp, l, np], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{5n}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{2n}, T.V{5n}}], [n2p, vp, l, v2p, np, dq], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{5n}}, T.V{1n}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{2n}, T.V{5n}}], [n2p, vp, dq, v2p, np, dp], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{4n}, T.V{5n}}}, T.Claim{T.Plus{T.V{5n}, T.V{2n}}, T.V{3n}}], [n2p, dp, vp, v2p, np, kp], (h0, (h3, Unit{})), {==}) : T.Le(Nat.add(Nat.add(n2p, dp), vp), Nat.add(v2p, np))}, (h5, Unit{})), {==}) : T.Le(Nat.add(Nat.add(n2p, vp), dq), Nat.add(v2p, np))}, (h11, Unit{})), {==}) : T.Le(Nat.add(Nat.add(n2p, vp), l), Nat.add(v2p, np))}, (h12, Unit{})), {==})

def up_nat(+n2: Nat, +d: Nat, +n: Nat, +k: Nat, +v: Nat, +v2: Nat, +h0: T.Le(Nat.add(n2, d), Nat.add(n, k)), +h1: T.Le(Nat.add(k, v), v2), +h2: T.Le(n, v)) -> T.Le(n2, v2):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.Plus{T.V{1n}, T.V{4n}}}, T.Claim{T.V{4n}, T.V{3n}}], [n2, v2, d, v, n], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{4n}, T.V{5n}}}, T.Claim{T.Plus{T.V{5n}, T.V{2n}}, T.V{3n}}], [n2, d, v, v2, n, k], (h0, (h1, Unit{})), {==}) : T.Le(Nat.add(Nat.add(n2, d), v), Nat.add(v2, n))}, (h2, Unit{})), {==})

def low_on_at(+dd: Nat, +p: Nat, +l: Nat, +g: Nat, +n: Nat, +v: Nat, +x: Nat, +n2: Nat, +v2: Nat, +x2: Nat, +d: Nat, +k: Nat, +five: T.Le(v2, 5n), +a0: T.Le(Nat.add(n2, d), Nat.add(n, k)), +a1: T.Le(Nat.add(n, k), Nat.add(n2, d)), +a2: T.Le(v2, Nat.add(k, v)), +a3: T.Le(Nat.add(k, v), v2), +a4: T.Le(x, Nat.add(x2, d)), +b0: T.Le(Nat.add(l, Nat.mul(v, p)), Nat.add(Nat.add(Nat.mul(n, p), Nat.mul(5n, p)), Nat.mul(dd, p))), +b1: T.Le(l, Nat.add(Nat.add(Nat.add(Nat.mul(x, p), Nat.mul(25n, p)), Nat.mul(dd, p)), g)), +c: M.Both(T.Le(l, Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(p, d))), T.Le(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(p, d)), l))) -> M.Both(T.Le(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(v2, p)), Nat.add(Nat.add(Nat.mul(n2, p), Nat.mul(5n, p)), Nat.mul(dd, p))), T.Le(Nat.sub(l, Nat.mul(p, d)), Nat.add(Nat.add(Nat.add(Nat.mul(x2, p), Nat.mul(25n, p)), Nat.mul(dd, p)), g))):
  (+c0, +c1) = c
  low_on(Nat.mul(n2, p), Nat.mul(d, p), Nat.mul(n, p), Nat.mul(k, p), Nat.mul(v2, p), Nat.mul(v, p), Nat.mul(x, p), Nat.mul(x2, p), Nat.mul(p, d), p, l, Nat.mul(dd, p), g, Nat.sub(l, Nat.mul(p, d)), mul22(n2, d, n, k, p, a0), mul22(n, k, n2, d, p, a1), mul12(v2, k, v, p, a2), mul21(k, v, v2, p, a3), mul12(x, x2, d, p, a4), A.le_of_eq(Nat.mul(p, d), Nat.mul(d, p), A.mul_comm(p, d)), A.le_of_eq(Nat.mul(d, p), Nat.mul(p, d), A.mul_comm(d, p)), A.mul_le_mul_r(v2, 5n, p, five), b0, b1, c0, c1)

def low_off_at(+dd: Nat, +p: Nat, +l: Nat, +g: Nat, +n: Nat, +v: Nat, +x: Nat, +n2: Nat, +v2: Nat, +x2: Nat, +d: Nat, +k: Nat, +five: T.Le(v2, 5n), +a0: T.Le(Nat.add(n2, d), Nat.add(n, k)), +a1: T.Le(Nat.add(n, k), Nat.add(n2, d)), +a2: T.Le(v2, Nat.add(k, v)), +a3: T.Le(Nat.add(k, v), v2), +a4: T.Le(x, Nat.add(x2, d)), +b0: T.Le(Nat.add(l, Nat.mul(v, p)), Nat.add(Nat.add(Nat.mul(n, p), Nat.mul(5n, p)), Nat.mul(dd, p))), +b1: T.Le(l, Nat.add(Nat.add(Nat.add(Nat.mul(x, p), Nat.mul(25n, p)), Nat.mul(dd, p)), g)), +c: M.Both(T.Le(Nat.sub(l, Nat.mul(p, d)), 0n), T.Le(l, Nat.mul(p, d)))) -> M.Both(T.Le(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(v2, p)), Nat.add(Nat.add(Nat.mul(n2, p), Nat.mul(5n, p)), Nat.mul(dd, p))), T.Le(Nat.sub(l, Nat.mul(p, d)), Nat.add(Nat.add(Nat.add(Nat.mul(x2, p), Nat.mul(25n, p)), Nat.mul(dd, p)), g))):
  (+c0, +c1) = c
  low_off(Nat.mul(n2, p), Nat.mul(d, p), Nat.mul(n, p), Nat.mul(k, p), Nat.mul(v2, p), Nat.mul(v, p), Nat.mul(x, p), Nat.mul(x2, p), Nat.mul(p, d), p, l, Nat.mul(dd, p), g, Nat.sub(l, Nat.mul(p, d)), mul22(n2, d, n, k, p, a0), mul22(n, k, n2, d, p, a1), mul12(v2, k, v, p, a2), mul21(k, v, v2, p, a3), mul12(x, x2, d, p, a4), A.le_of_eq(Nat.mul(p, d), Nat.mul(d, p), A.mul_comm(p, d)), A.le_of_eq(Nat.mul(d, p), Nat.mul(p, d), A.mul_comm(d, p)), A.mul_le_mul_r(v2, 5n, p, five), b0, b1, c0, c1)

def low_at(+dd: Nat, +p: Nat, +l: Nat, +g: Nat, +n: Nat, +v: Nat, +x: Nat, +n2: Nat, +v2: Nat, +x2: Nat, +d: Nat, +k: Nat, +five: T.Le(v2, 5n), +a0: T.Le(Nat.add(n2, d), Nat.add(n, k)), +a1: T.Le(Nat.add(n, k), Nat.add(n2, d)), +a2: T.Le(v2, Nat.add(k, v)), +a3: T.Le(Nat.add(k, v), v2), +a4: T.Le(x, Nat.add(x2, d)), +b0: T.Le(Nat.add(l, Nat.mul(v, p)), Nat.add(Nat.add(Nat.mul(n, p), Nat.mul(5n, p)), Nat.mul(dd, p))), +b1: T.Le(l, Nat.add(Nat.add(Nat.add(Nat.mul(x, p), Nat.mul(25n, p)), Nat.mul(dd, p)), g)), c: St.OneOf(M.Both(T.Le(l, Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(p, d))), T.Le(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(p, d)), l)), M.Both(T.Le(Nat.sub(l, Nat.mul(p, d)), 0n), T.Le(l, Nat.mul(p, d))))) -> M.Both(T.Le(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(v2, p)), Nat.add(Nat.add(Nat.mul(n2, p), Nat.mul(5n, p)), Nat.mul(dd, p))), T.Le(Nat.sub(l, Nat.mul(p, d)), Nat.add(Nat.add(Nat.add(Nat.mul(x2, p), Nat.mul(25n, p)), Nat.mul(dd, p)), g))):
  match c:
    case Inl{+w9}:
      low_on_at(dd, p, l, g, n, v, x, n2, v2, x2, d, k, five, a0, a1, a2, a3, a4, b0, b1, w9)
    case Inr{+w9}:
      low_off_at(dd, p, l, g, n, v, x, n2, v2, x2, d, k, five, a0, a1, a2, a3, a4, b0, b1, w9)

def up_on_at(+dd: Nat, +p: Nat, +l: Nat, +g: Nat, +n: Nat, +v: Nat, +x: Nat, +n2: Nat, +v2: Nat, +x2: Nat, +d: Nat, +k: Nat, +five: T.Le(v2, 5n), +a0: T.Le(Nat.add(n2, d), Nat.add(n, k)), +a1: T.Le(Nat.add(n, k), Nat.add(n2, d)), +a2: T.Le(v2, Nat.add(k, v)), +a3: T.Le(Nat.add(k, v), v2), +a4: T.Le(x, Nat.add(x2, d)), +b0: T.Le(Nat.add(l, Nat.mul(v, p)), Nat.add(Nat.add(Nat.mul(n, p), Nat.mul(5n, p)), Nat.mul(dd, p))), +b1: T.Le(l, Nat.add(Nat.add(Nat.add(Nat.mul(x, p), Nat.mul(25n, p)), Nat.mul(dd, p)), g)), +b2: T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(n, p)), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(l, Nat.mul(v, p)), p)), +c: M.Both(T.Le(l, Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(p, d))), T.Le(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(p, d)), l))) -> T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(n2, p)), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(v2, p)), p)):
  (+c0, +c1) = c
  up_on(Nat.mul(n2, p), Nat.mul(d, p), Nat.mul(n, p), Nat.mul(k, p), Nat.mul(v2, p), Nat.mul(v, p), Nat.mul(x, p), Nat.mul(x2, p), Nat.mul(p, d), p, l, Nat.mul(dd, p), g, Nat.sub(l, Nat.mul(p, d)), mul22(n2, d, n, k, p, a0), mul22(n, k, n2, d, p, a1), mul12(v2, k, v, p, a2), mul21(k, v, v2, p, a3), mul12(x, x2, d, p, a4), A.le_of_eq(Nat.mul(p, d), Nat.mul(d, p), A.mul_comm(p, d)), A.le_of_eq(Nat.mul(d, p), Nat.mul(p, d), A.mul_comm(d, p)), A.mul_le_mul_r(v2, 5n, p, five), b0, b1, c0, c1, b2)

def up_off_at(+dd: Nat, +p: Nat, +l: Nat, +g: Nat, +n: Nat, +v: Nat, +x: Nat, +n2: Nat, +v2: Nat, +x2: Nat, +d: Nat, +k: Nat, +five: T.Le(v2, 5n), +a0: T.Le(Nat.add(n2, d), Nat.add(n, k)), +a1: T.Le(Nat.add(n, k), Nat.add(n2, d)), +a2: T.Le(v2, Nat.add(k, v)), +a3: T.Le(Nat.add(k, v), v2), +a4: T.Le(x, Nat.add(x2, d)), +b0: T.Le(Nat.add(l, Nat.mul(v, p)), Nat.add(Nat.add(Nat.mul(n, p), Nat.mul(5n, p)), Nat.mul(dd, p))), +b1: T.Le(l, Nat.add(Nat.add(Nat.add(Nat.mul(x, p), Nat.mul(25n, p)), Nat.mul(dd, p)), g)), +b2: T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(n, p)), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(l, Nat.mul(v, p)), p)), +c: M.Both(T.Le(Nat.sub(l, Nat.mul(p, d)), 0n), T.Le(l, Nat.mul(p, d)))) -> T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(n2, p)), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(v2, p)), p)):
  (+c0, +c1) = c
  up_off(Nat.mul(n2, p), Nat.mul(d, p), Nat.mul(n, p), Nat.mul(k, p), Nat.mul(v2, p), Nat.mul(v, p), Nat.mul(x, p), Nat.mul(x2, p), Nat.mul(p, d), p, l, Nat.mul(dd, p), g, Nat.sub(l, Nat.mul(p, d)), mul22(n2, d, n, k, p, a0), mul22(n, k, n2, d, p, a1), mul12(v2, k, v, p, a2), mul21(k, v, v2, p, a3), mul12(x, x2, d, p, a4), A.le_of_eq(Nat.mul(p, d), Nat.mul(d, p), A.mul_comm(p, d)), A.le_of_eq(Nat.mul(d, p), Nat.mul(p, d), A.mul_comm(d, p)), A.mul_le_mul_r(v2, 5n, p, five), b0, b1, c0, c1, b2)

def up_at(+dd: Nat, +p: Nat, +l: Nat, +g: Nat, +n: Nat, +v: Nat, +x: Nat, +n2: Nat, +v2: Nat, +x2: Nat, +d: Nat, +k: Nat, +five: T.Le(v2, 5n), +a0: T.Le(Nat.add(n2, d), Nat.add(n, k)), +a1: T.Le(Nat.add(n, k), Nat.add(n2, d)), +a2: T.Le(v2, Nat.add(k, v)), +a3: T.Le(Nat.add(k, v), v2), +a4: T.Le(x, Nat.add(x2, d)), +b0: T.Le(Nat.add(l, Nat.mul(v, p)), Nat.add(Nat.add(Nat.mul(n, p), Nat.mul(5n, p)), Nat.mul(dd, p))), +b1: T.Le(l, Nat.add(Nat.add(Nat.add(Nat.mul(x, p), Nat.mul(25n, p)), Nat.mul(dd, p)), g)), +b2: T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(n, p)), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(l, Nat.mul(v, p)), p)), c: St.OneOf(M.Both(T.Le(l, Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(p, d))), T.Le(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(p, d)), l)), M.Both(T.Le(Nat.sub(l, Nat.mul(p, d)), 0n), T.Le(l, Nat.mul(p, d))))) -> T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(n2, p)), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(v2, p)), p)):
  match c:
    case Inl{+w9}:
      up_on_at(dd, p, l, g, n, v, x, n2, v2, x2, d, k, five, a0, a1, a2, a3, a4, b0, b1, b2, w9)
    case Inr{+w9}:
      up_off_at(dd, p, l, g, n, v, x, n2, v2, x2, d, k, five, a0, a1, a2, a3, a4, b0, b1, b2, w9)

def top_at(+dd: Nat, +p: Nat, +l: Nat, +g: Nat, +n: Nat, +v: Nat, +x: Nat, +n2: Nat, +v2: Nat, +x2: Nat, +d: Nat, +k: Nat, +five: T.Le(v2, 5n), +a0: T.Le(Nat.add(n2, d), Nat.add(n, k)), +a1: T.Le(Nat.add(n, k), Nat.add(n2, d)), +a2: T.Le(v2, Nat.add(k, v)), +a3: T.Le(Nat.add(k, v), v2), +a4: T.Le(x, Nat.add(x2, d)), +b0: T.Le(Nat.add(l, Nat.mul(v, p)), Nat.add(Nat.add(Nat.mul(n, p), Nat.mul(5n, p)), Nat.mul(dd, p))), +b1: T.Le(l, Nat.add(Nat.add(Nat.add(Nat.mul(x, p), Nat.mul(25n, p)), Nat.mul(dd, p)), g)), h: St.OneOf(T.Le(n, v), T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(n, p)), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(l, Nat.mul(v, p)), p)))) -> St.OneOf(T.Le(n2, v2), T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(n2, p)), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(v2, p)), p))):
  match h:
    case Inl{+w9}:
      Inl{up_nat(n2, d, n, k, v, v2, a0, a3, w9)}
    case Inr{+w9}:
      Inr{up_at(dd, p, l, g, n, v, x, n2, v2, x2, d, k, five, a0, a1, a2, a3, a4, b0, b1, w9, cut(l, Nat.mul(p, d)))}

def due_same(+wq: Nat, +g: Nat, +q: Nat, +w2q: Nat, +h0: T.Le(wq, g), +h1: T.Le(Nat.add(1n, g), Nat.add(wq, q)), +h2: T.Le(w2q, wq), +h3: T.Le(wq, w2q)) -> M.Both(T.Le(w2q, g), T.Le(Nat.add(1n, g), Nat.add(w2q, q))):
  (T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{2n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{2n}}], [w2q, g, wq], (h0, (h2, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{3n}, T.V{2n}}}, T.Claim{T.V{3n}, T.V{1n}}], [g, w2q, q, wq], (h1, (h3, Unit{})), {==}))

def low_join(+dd: Nat, +p: Nat, +l: Nat, +g: Nat, +r: Nat, +n: Nat, +c: Nat, +v: Nat, +x: Nat, +w: Nat, +n2: Nat, +c2: Nat, +v2: Nat, +x2: Nat, +w2: Nat, +d: Nat, +k: Nat, +r2: Nat, +lo: M.Both(T.Le(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(v2, p)), Nat.add(Nat.add(Nat.mul(n2, p), Nat.mul(5n, p)), Nat.mul(dd, p))), T.Le(Nat.sub(l, Nat.mul(p, d)), Nat.add(Nat.add(Nat.add(Nat.mul(x2, p), Nat.mul(25n, p)), Nat.mul(dd, p)), g))), +hi: St.OneOf(T.Le(n2, v2), T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(n2, p)), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(v2, p)), p))), +du: M.Both(T.Le(Nat.mul(w2, Nat.mul(p, 20n)), g), T.Le(Nat.add(1n, g), Nat.add(Nat.mul(w2, Nat.mul(p, 20n)), Nat.mul(p, 20n)))), +b5: T.Le(g, Nat.mul(5n, Nat.mul(p, 20n))), +b6: T.Le(Nat.add(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(v2, p)), r2), Nat.add(Nat.add(Nat.add(Nat.mul(n2, p), Nat.mul(c2, p)), Nat.mul(5n, p)), Nat.mul(dd, p)))) -> M.Both(T.Le(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(v2, p)), Nat.add(Nat.add(Nat.mul(n2, p), Nat.mul(5n, p)), Nat.mul(dd, p))), M.Both(T.Le(Nat.sub(l, Nat.mul(p, d)), Nat.add(Nat.add(Nat.add(Nat.mul(x2, p), Nat.mul(25n, p)), Nat.mul(dd, p)), g)), M.Both(St.OneOf(T.Le(n2, v2), T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(n2, p)), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(v2, p)), p))), M.Both(T.Le(Nat.mul(w2, Nat.mul(p, 20n)), g), M.Both(T.Le(Nat.add(1n, g), Nat.add(Nat.mul(w2, Nat.mul(p, 20n)), Nat.mul(p, 20n))), M.Both(T.Le(g, Nat.mul(5n, Nat.mul(p, 20n))), T.Le(Nat.add(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(v2, p)), r2), Nat.add(Nat.add(Nat.add(Nat.mul(n2, p), Nat.mul(c2, p)), Nat.mul(5n, p)), Nat.mul(dd, p))))))))):
  (+c0, +c1) = lo
  (+d0, +d1) = du
  (c0, (c1, (hi, (d0, (d1, (b5, b6))))))

# The books after a visit in which d smelters worked and k were visited. r2: the new room.
def book_visit(+dd: Nat, +p: Nat, +l: Nat, +g: Nat, +r: Nat, +n: Nat, +c: Nat, +v: Nat, +x: Nat, +w: Nat, +n2: Nat, +c2: Nat, +v2: Nat, +x2: Nat, +w2: Nat, +d: Nat, +k: Nat, +r2: Nat, +five: T.Le(v2, 5n), +a0: T.Le(Nat.add(n2, d), Nat.add(n, k)), +a1: T.Le(Nat.add(n, k), Nat.add(n2, d)), +a2: T.Le(v2, Nat.add(k, v)), +a3: T.Le(Nat.add(k, v), v2), +a4: T.Le(x, Nat.add(x2, d)), +e0: T.Le(w2, w), +e1: T.Le(w, w2), +b: BookOn(dd, p, l, g, r, n, c, v, x, w), +b6n: T.Le(Nat.add(Nat.add(Nat.sub(l, Nat.mul(p, d)), Nat.mul(v2, p)), r2), Nat.add(Nat.add(Nat.add(Nat.mul(n2, p), Nat.mul(c2, p)), Nat.mul(5n, p)), Nat.mul(dd, p)))) -> BookOn(dd, p, Nat.sub(l, Nat.mul(p, d)), g, r2, n2, c2, v2, x2, w2):
  (+b0, +r0) = b
  (+b1, +r1) = r0
  (+b2, +r9) = r1
  (+b3, +r3) = r9
  (+b4, +r4) = r3
  (+b5, +b6) = r4
  low_join(dd, p, l, g, r, n, c, v, x, w, n2, c2, v2, x2, w2, d, k, r2, low_at(dd, p, l, g, n, v, x, n2, v2, x2, d, k, five, a0, a1, a2, a3, a4, b0, b1, cut(l, Nat.mul(p, d))), top_at(dd, p, l, g, n, v, x, n2, v2, x2, d, k, five, a0, a1, a2, a3, a4, b0, b1, b2),
    due_same(Nat.mul(w, Nat.mul(p, 20n)), g, Nat.mul(p, 20n), Nat.mul(w2, Nat.mul(p, 20n)), b3, b4, A.mul_le_mul_r(w2, w, Nat.mul(p, 20n), e0), A.mul_le_mul_r(w, w2, Nat.mul(p, 20n), e1)), b5, b6n)

# ---- The new room ----

# While the lag is low it is what it wants to be.
def fit_120(+l2: Nat, +vkp: Nat, +nnp: Nat, +p: Nat, +ddp: Nat, +r2: Nat, +h0: T.Le(Nat.add(l2, vkp), Nat.add(Nat.add(nnp, Nat.mul(5n, p)), ddp)), +h1: T.Le(r2, Nat.mul(120n, p))) -> T.Le(Nat.add(Nat.add(l2, vkp), r2), Nat.add(Nat.mul(120n, p), Nat.add(Nat.add(nnp, Nat.mul(5n, p)), ddp))):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Times{120n, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.Times{5n, T.V{3n}}}, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{4n}, T.Times{5n, T.V{3n}}}, T.V{5n}}}, T.Claim{T.V{2n}, T.Times{120n, T.V{3n}}}], [l2, vkp, r2, p, nnp, ddp], (h0, (h1, Unit{})), {==})

def low_a(+nn: Nat, +vk: Nat, +h0: T.Le(nn, vk), +h1: T.Le(vk, 5n)) -> T.Le(nn, 1116n):
  T.lin(T.Claim{T.V{0n}, T.K{1116n}}, [T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{1n}, T.K{5n}}], [nn, vk], (h0, (h1, Unit{})), {==})

def low_b(+nnp: Nat, +p: Nat, +ddp: Nat, +l2: Nat, +vkp: Nat, +r2: Nat, +h0: T.Le(Nat.add(Nat.add(Nat.add(1n, nnp), Nat.mul(5n, p)), ddp), Nat.add(Nat.add(l2, vkp), p)), +h1: T.Le(Nat.add(l2, r2), Nat.add(Nat.mul(1116n, p), ddp)), +h2: T.Le(vkp, Nat.mul(5n, p)), +h3: T.Le(Nat.mul(1117n, p), nnp)) -> T.Le(1n, 0n):
  T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.Times{1117n, T.V{2n}}}, T.Claim{T.Times{1117n, T.V{2n}}, T.V{0n}}], [nnp, r2, p], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.Times{1117n, T.V{2n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.Plus{T.Times{1112n, T.V{2n}}, T.V{3n}}}, T.Claim{T.V{3n}, T.Times{5n, T.V{2n}}}], [nnp, r2, p, vkp], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.Plus{T.Times{1112n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Times{5n, T.V{2n}}}, T.V{4n}}, T.Plus{T.Plus{T.V{5n}, T.V{3n}}, T.V{2n}}}, T.Claim{T.Plus{T.V{5n}, T.V{1n}}, T.Plus{T.Times{1116n, T.V{2n}}, T.V{4n}}}], [nnp, r2, p, vkp, ddp, l2], (h0, (h1, Unit{})), {==}) : T.Le(Nat.add(Nat.add(nnp, r2), 1n), Nat.add(Nat.mul(1112n, p), vkp))}, (h2, Unit{})), {==}) : T.Le(Nat.add(Nat.add(nnp, r2), 1n), Nat.mul(1117n, p))}, (h3, Unit{})), {==})

def low_c(+c1p: Nat, +nnp: Nat, +p: Nat, +ddp: Nat, +l2: Nat, +vkp: Nat, +r2: Nat, +h0: T.Le(Nat.add(Nat.add(1n, c1p), Nat.add(Nat.add(nnp, Nat.mul(5n, p)), ddp)), Nat.add(Nat.add(Nat.add(l2, vkp), r2), p)), +h1: T.Le(Nat.add(l2, r2), Nat.add(Nat.mul(1116n, p), ddp)), +h2: T.Le(vkp, Nat.mul(5n, p)), +h3: T.Le(Nat.mul(1117n, p), Nat.add(nnp, c1p))) -> T.Le(1n, 0n):
  T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.Times{1117n, T.V{2n}}}, T.Claim{T.Times{1117n, T.V{2n}}, T.Plus{T.V{1n}, T.V{0n}}}], [c1p, nnp, p], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.Times{1117n, T.V{2n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.Plus{T.Times{1112n, T.V{2n}}, T.V{3n}}}, T.Claim{T.V{3n}, T.Times{5n, T.V{2n}}}], [c1p, nnp, p, vkp], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.Plus{T.Times{1112n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.V{2n}}}, T.V{4n}}}, T.Plus{T.Plus{T.Plus{T.V{5n}, T.V{3n}}, T.V{6n}}, T.V{2n}}}, T.Claim{T.Plus{T.V{5n}, T.V{6n}}, T.Plus{T.Times{1116n, T.V{2n}}, T.V{4n}}}], [c1p, nnp, p, vkp, ddp, l2, r2], (h0, (h1, Unit{})), {==}) : T.Le(Nat.add(Nat.add(c1p, nnp), 1n), Nat.add(Nat.mul(1112n, p), vkp))}, (h2, Unit{})), {==}) : T.Le(Nat.add(Nat.add(c1p, nnp), 1n), Nat.mul(1117n, p))}, (h3, Unit{})), {==})

def low_n_by(+dd: Nat, +p: Nat, +l2: Nat, +vk: Nat, +r2: Nat, +nn: Nat, +b0: T.Le(Nat.add(l2, Nat.mul(vk, p)), Nat.add(Nat.add(Nat.mul(nn, p), Nat.mul(5n, p)), Nat.mul(dd, p))), +hr: T.Le(r2, Nat.mul(120n, p)), +lo: T.Le(Nat.add(l2, r2), Nat.add(Nat.mul(1116n, p), Nat.mul(dd, p))), +five: T.Le(vk, 5n), +up: T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(nn, p)), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(l2, Nat.mul(vk, p)), p)), h: St.OneOf(T.Le(nn, 1116n), T.Le(Nat.add(1n, 1116n), nn))) -> T.Le(nn, 1116n):
  match h:
    case Inl{+w}:
      w
    case Inr{+w}:
      Empty.absurd(T.Le(nn, 1116n), M.clash(low_b(Nat.mul(nn, p), p, Nat.mul(dd, p), l2, Nat.mul(vk, p), r2, up, lo, A.mul_le_mul_r(vk, 5n, p, five), A.mul_le_mul_r(1117n, nn, p, w))))

def low_n(+dd: Nat, +p: Nat, +l2: Nat, +vk: Nat, +r2: Nat, +nn: Nat, +b0: T.Le(Nat.add(l2, Nat.mul(vk, p)), Nat.add(Nat.add(Nat.mul(nn, p), Nat.mul(5n, p)), Nat.mul(dd, p))), +hr: T.Le(r2, Nat.mul(120n, p)), +lo: T.Le(Nat.add(l2, r2), Nat.add(Nat.mul(1116n, p), Nat.mul(dd, p))), +five: T.Le(vk, 5n), h: St.OneOf(T.Le(nn, vk), T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(nn, p)), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(l2, Nat.mul(vk, p)), p)))) -> T.Le(nn, 1116n):
  match h:
    case Inl{+w}:
      low_a(nn, vk, w, five)
    case Inr{+w}:
      low_n_by(dd, p, l2, vk, r2, nn, b0, hr, lo, five, w, S.cmp(nn, 1116n))

def no_more(+nn: Nat, +c1: Nat, +h0: T.Le(nn, 1116n), +h1: T.Le(c1, 0n)) -> T.Le(Nat.add(nn, c1), 1116n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1116n}}, [T.Claim{T.V{0n}, T.K{1116n}}, T.Claim{T.V{1n}, T.K{0n}}], [nn, c1], (h0, (h1, Unit{})), {==})

def low_c_by(+dd: Nat, +p: Nat, +l2: Nat, +vk: Nat, +r2: Nat, +nn: Nat, +b0: T.Le(Nat.add(l2, Nat.mul(vk, p)), Nat.add(Nat.add(Nat.mul(nn, p), Nat.mul(5n, p)), Nat.mul(dd, p))), +hr: T.Le(r2, Nat.mul(120n, p)), +lo: T.Le(Nat.add(l2, r2), Nat.add(Nat.mul(1116n, p), Nat.mul(dd, p))), +five: T.Le(vk, 5n), +c1: Nat, +st: T.Le(Nat.add(1n, Nat.add(Nat.mul(c1, p), Nat.add(Nat.add(Nat.mul(nn, p), Nat.mul(5n, p)), Nat.mul(dd, p)))), Nat.add(Nat.add(Nat.add(l2, Nat.mul(vk, p)), r2), p)), h: St.OneOf(T.Le(Nat.add(nn, c1), 1116n), T.Le(Nat.add(1n, 1116n), Nat.add(nn, c1)))) -> T.Le(Nat.add(nn, c1), 1116n):
  match h:
    case Inl{+w}:
      w
    case Inr{+w}:
      Empty.absurd(T.Le(Nat.add(nn, c1), 1116n), M.clash(low_c(Nat.mul(c1, p), Nat.mul(nn, p), p, Nat.mul(dd, p), l2, Nat.mul(vk, p), r2, st, lo, A.mul_le_mul_r(vk, 5n, p, five), mul12(1117n, nn, c1, p, w))))

def low_sum(+dd: Nat, +p: Nat, +l2: Nat, +vk: Nat, +r2: Nat, +nn: Nat, +b0: T.Le(Nat.add(l2, Nat.mul(vk, p)), Nat.add(Nat.add(Nat.mul(nn, p), Nat.mul(5n, p)), Nat.mul(dd, p))), +hr: T.Le(r2, Nat.mul(120n, p)), +lo: T.Le(Nat.add(l2, r2), Nat.add(Nat.mul(1116n, p), Nat.mul(dd, p))), +five: T.Le(vk, 5n), +c1: Nat, +hn: T.Le(nn, 1116n), h: St.OneOf(T.Le(c1, 0n), T.Le(Nat.add(1n, Nat.add(Nat.mul(c1, p), Nat.add(Nat.add(Nat.mul(nn, p), Nat.mul(5n, p)), Nat.mul(dd, p)))), Nat.add(Nat.add(Nat.add(l2, Nat.mul(vk, p)), r2), p)))) -> T.Le(Nat.add(nn, c1), 1116n):
  match h:
    case Inl{+w}:
      no_more(nn, c1, hn, w)
    case Inr{+w}:
      low_c_by(dd, p, l2, vk, r2, nn, b0, hr, lo, five, c1, w, S.cmp(Nat.add(nn, c1), 1116n))

def pick_low_in(+dd: Nat, +p: Nat, +l2: Nat, +vk: Nat, +r2: Nat, +nn: Nat, +b0: T.Le(Nat.add(l2, Nat.mul(vk, p)), Nat.add(Nat.add(Nat.mul(nn, p), Nat.mul(5n, p)), Nat.mul(dd, p))), +hr: T.Le(r2, Nat.mul(120n, p)), +lo: T.Le(Nat.add(l2, r2), Nat.add(Nat.mul(1116n, p), Nat.mul(dd, p))), +five: T.Le(vk, 5n), +hn: T.Le(nn, 1116n), +h: Sigma<&2, &2, Nat, +c1 => M.Both(T.Le(c1, 120n), M.Both(T.Le(Nat.add(Nat.add(l2, Nat.mul(vk, p)), r2), Nat.add(Nat.mul(c1, p), Nat.add(Nat.add(Nat.mul(nn, p), Nat.mul(5n, p)), Nat.mul(dd, p)))), St.OneOf(T.Le(c1, 0n), T.Le(Nat.add(1n, Nat.add(Nat.mul(c1, p), Nat.add(Nat.add(Nat.mul(nn, p), Nat.mul(5n, p)), Nat.mul(dd, p)))), Nat.add(Nat.add(Nat.add(l2, Nat.mul(vk, p)), r2), p)))))>) -> Sigma<&2, &2, Nat, +c1 => M.Both(T.Le(Nat.add(Nat.add(l2, Nat.mul(vk, p)), r2), Nat.add(Nat.mul(c1, p), Nat.add(Nat.add(Nat.mul(nn, p), Nat.mul(5n, p)), Nat.mul(dd, p)))), M.Both(T.Le(Nat.add(nn, c1), 1116n), T.Le(c1, 120n)))>:
  (+c1, +r0) = h
  (+h0, +r1) = r0
  (+h1, +h2) = r1
  (c1, (h1, (low_sum(dd, p, l2, vk, r2, nn, b0, hr, lo, five, c1, hn, h2), h0)))

def pick_low(+dd: Nat, +p: Nat, +l2: Nat, +vk: Nat, +r2: Nat, +nn: Nat, +b0: T.Le(Nat.add(l2, Nat.mul(vk, p)), Nat.add(Nat.add(Nat.mul(nn, p), Nat.mul(5n, p)), Nat.mul(dd, p))), +hr: T.Le(r2, Nat.mul(120n, p)), +lo: T.Le(Nat.add(l2, r2), Nat.add(Nat.mul(1116n, p), Nat.mul(dd, p))), +five: T.Le(vk, 5n), +up: St.OneOf(T.Le(nn, vk), T.Le(Nat.add(Nat.add(Nat.add(1n, Nat.mul(nn, p)), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(l2, Nat.mul(vk, p)), p)))) -> Sigma<&2, &2, Nat, +c1 => M.Both(T.Le(Nat.add(Nat.add(l2, Nat.mul(vk, p)), r2), Nat.add(Nat.mul(c1, p), Nat.add(Nat.add(Nat.mul(nn, p), Nat.mul(5n, p)), Nat.mul(dd, p)))), M.Both(T.Le(Nat.add(nn, c1), 1116n), T.Le(c1, 120n)))>:
  pick_low_in(dd, p, l2, vk, r2, nn, b0, hr, lo, five, low_n(dd, p, l2, vk, r2, nn, b0, hr, lo, five, up), least_at(120n, p, Nat.add(Nat.add(Nat.mul(nn, p), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(l2, Nat.mul(vk, p)), r2), fit_120(l2, Nat.mul(vk, p), Nat.mul(nn, p), p, Nat.mul(dd, p), r2, b0, hr)))

def pick_keep_in(+dd: Nat, +p: Nat, +l2: Nat, +vk: Nat, +r2: Nat, +nn: Nat, +c: Nat, +h: Sigma<&2, &2, Nat, +c1 => M.Both(T.Le(c1, c), M.Both(T.Le(Nat.add(Nat.add(l2, Nat.mul(vk, p)), r2), Nat.add(Nat.mul(c1, p), Nat.add(Nat.add(Nat.mul(nn, p), Nat.mul(5n, p)), Nat.mul(dd, p)))), St.OneOf(T.Le(c1, 0n), T.Le(Nat.add(1n, Nat.add(Nat.mul(c1, p), Nat.add(Nat.add(Nat.mul(nn, p), Nat.mul(5n, p)), Nat.mul(dd, p)))), Nat.add(Nat.add(Nat.add(l2, Nat.mul(vk, p)), r2), p)))))>) -> Sigma<&2, &2, Nat, +c1 => M.Both(T.Le(Nat.add(Nat.add(l2, Nat.mul(vk, p)), r2), Nat.add(Nat.mul(c1, p), Nat.add(Nat.add(Nat.mul(nn, p), Nat.mul(5n, p)), Nat.mul(dd, p)))), T.Le(c1, c))>:
  (+c1, +r0) = h
  (+h0, +r1) = r0
  (+h1, +h2) = r1
  (c1, (h1, h0))

def pick_keep(+dd: Nat, +p: Nat, +l2: Nat, +vk: Nat, +r2: Nat, +nn: Nat, +c: Nat, +h: T.Le(Nat.add(Nat.add(l2, Nat.mul(vk, p)), r2), Nat.add(Nat.mul(c, p), Nat.add(Nat.add(Nat.mul(nn, p), Nat.mul(5n, p)), Nat.mul(dd, p))))) -> Sigma<&2, &2, Nat, +c1 => M.Both(T.Le(Nat.add(Nat.add(l2, Nat.mul(vk, p)), r2), Nat.add(Nat.mul(c1, p), Nat.add(Nat.add(Nat.mul(nn, p), Nat.mul(5n, p)), Nat.mul(dd, p)))), T.Le(c1, c))>:
  pick_keep_in(dd, p, l2, vk, r2, nn, c, least_at(c, p, Nat.add(Nat.add(Nat.mul(nn, p), Nat.mul(5n, p)), Nat.mul(dd, p)), Nat.add(Nat.add(l2, Nat.mul(vk, p)), r2), h))

def fit_keep(+l: Nat, +vp: Nat, +r: Nat, +np: Nat, +cp: Nat, +p: Nat, +ddp: Nat, +vkp: Nat, +kp: Nat, +nnp: Nat, +dp: Nat, +l2: Nat, +dq: Nat, +r2: Nat, +h0: T.Le(Nat.add(Nat.add(l, vp), r), Nat.add(Nat.add(Nat.add(np, cp), Nat.mul(5n, p)), ddp)), +h1: T.Le(vkp, Nat.add(kp, vp)), +h2: T.Le(Nat.add(np, kp), Nat.add(nnp, dp)), +h3: T.Le(Nat.add(l2, dq), l), +h4: T.Le(dp, dq), +h5: T.Le(r2, r)) -> T.Le(Nat.add(Nat.add(l2, vkp), r2), Nat.add(cp, Nat.add(Nat.add(nnp, Nat.mul(5n, p)), ddp))):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{4n}, T.Times{5n, T.V{5n}}}, T.V{6n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{7n}}, T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Times{5n, T.V{5n}}}, T.V{6n}}}, T.Claim{T.V{2n}, T.V{7n}}], [l2, vkp, r2, cp, nnp, p, ddp, r], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Times{5n, T.V{5n}}}, T.V{6n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{7n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Times{5n, T.V{5n}}}, T.V{6n}}, T.V{8n}}}, T.Claim{T.V{8n}, T.V{7n}}], [l2, vkp, r, cp, nnp, p, ddp, dq, dp], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Times{5n, T.V{6n}}}, T.V{7n}}, T.V{8n}}}, [T.Claim{T.Plus{T.Plus{T.V{1n}, T.V{9n}}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Times{5n, T.V{6n}}}, T.V{7n}}, T.V{8n}}}, T.Claim{T.Plus{T.V{0n}, T.V{3n}}, T.V{9n}}], [l2, vkp, r, dq, cp, nnp, p, ddp, dp, l], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Times{5n, T.V{5n}}}, T.V{6n}}, T.V{7n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{3n}, T.Times{5n, T.V{5n}}}, T.V{6n}}, T.V{8n}}, T.V{9n}}}, T.Claim{T.Plus{T.V{8n}, T.V{9n}}, T.Plus{T.V{4n}, T.V{7n}}}], [vkp, l, r, cp, nnp, p, ddp, dp, np, kp], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{3n}, T.Times{5n, T.V{4n}}}, T.V{5n}}, T.V{6n}}, T.V{7n}}}, [T.Claim{T.Plus{T.Plus{T.V{1n}, T.V{8n}}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.V{6n}, T.V{3n}}, T.Times{5n, T.V{4n}}}, T.V{5n}}}, T.Claim{T.V{0n}, T.Plus{T.V{7n}, T.V{8n}}}], [vkp, l, r, cp, p, ddp, np, kp, vp], (h0, (h1, Unit{})), {==}) : T.Le(Nat.add(Nat.add(vkp, l), r), Nat.add(Nat.add(Nat.add(Nat.add(cp, Nat.mul(5n, p)), ddp), np), kp))}, (h2, Unit{})), {==}) : T.Le(Nat.add(Nat.add(vkp, l), r), Nat.add(Nat.add(Nat.add(Nat.add(cp, nnp), Nat.mul(5n, p)), ddp), dp))}, (h3, Unit{})), {==}) : T.Le(Nat.add(Nat.add(Nat.add(l2, vkp), r), dq), Nat.add(Nat.add(Nat.add(Nat.add(cp, nnp), Nat.mul(5n, p)), ddp), dp))}, (h4, Unit{})), {==}) : T.Le(Nat.add(Nat.add(l2, vkp), r), Nat.add(Nat.add(Nat.add(cp, nnp), Nat.mul(5n, p)), ddp))}, (h5, Unit{})), {==})

def fit_stall(+l: Nat, +vp: Nat, +r: Nat, +np: Nat, +p: Nat, +jp: Nat, +ddp: Nat, +vkp: Nat, +kp: Nat, +nnp: Nat, +dp: Nat, +l2: Nat, +r2: Nat, +h0: T.Le(Nat.add(Nat.add(l, vp), r), Nat.add(Nat.add(Nat.add(np, Nat.add(p, jp)), Nat.mul(5n, p)), ddp)), +h1: T.Le(vkp, Nat.add(kp, vp)), +h2: T.Le(Nat.add(np, kp), Nat.add(nnp, dp)), +h3: T.Le(kp, p), +h4: T.Le(dp, 0n), +h5: T.Le(l2, l), +h6: T.Le(Nat.add(r2, p), r)) -> T.Le(Nat.add(Nat.add(l2, vkp), r2), Nat.add(jp, Nat.add(Nat.add(nnp, Nat.mul(5n, p)), ddp))):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{4n}, T.Times{5n, T.V{5n}}}, T.V{6n}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{7n}}, T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Times{6n, T.V{5n}}}, T.V{6n}}}, T.Claim{T.Plus{T.V{2n}, T.V{5n}}, T.V{7n}}], [l2, vkp, r2, jp, nnp, p, ddp, r], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Times{6n, T.V{5n}}}, T.V{6n}}}, [T.Claim{T.Plus{T.Plus{T.V{1n}, T.V{7n}}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Times{6n, T.V{5n}}}, T.V{6n}}}, T.Claim{T.V{0n}, T.V{7n}}], [l2, vkp, r, jp, nnp, p, ddp, l], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Times{6n, T.V{5n}}}, T.V{6n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Times{6n, T.V{5n}}}, T.V{6n}}, T.V{7n}}}, T.Claim{T.V{7n}, T.K{0n}}], [vkp, l, r, jp, nnp, p, ddp, dp], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Times{6n, T.V{5n}}}, T.V{6n}}, T.V{7n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{3n}, T.Times{6n, T.V{5n}}}, T.V{6n}}, T.V{8n}}, T.V{9n}}}, T.Claim{T.Plus{T.V{8n}, T.V{9n}}, T.Plus{T.V{4n}, T.V{7n}}}], [vkp, l, r, jp, nnp, p, ddp, dp, np, kp], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.Plus{T.V{3n}, T.Times{6n, T.V{4n}}}, T.V{5n}}, T.V{6n}}, T.V{7n}}}, [T.Claim{T.Plus{T.Plus{T.V{1n}, T.V{8n}}, T.V{2n}}, T.Plus{T.Plus{T.Plus{T.V{6n}, T.Plus{T.V{4n}, T.V{3n}}}, T.Times{5n, T.V{4n}}}, T.V{5n}}}, T.Claim{T.V{0n}, T.Plus{T.V{7n}, T.V{8n}}}], [vkp, l, r, jp, p, ddp, np, kp, vp], (h0, (h1, Unit{})), {==}) : T.Le(Nat.add(Nat.add(vkp, l), r), Nat.add(Nat.add(Nat.add(Nat.add(jp, Nat.mul(6n, p)), ddp), np), kp))}, (h2, Unit{})), {==}) : T.Le(Nat.add(Nat.add(vkp, l), r), Nat.add(Nat.add(Nat.add(Nat.add(jp, nnp), Nat.mul(6n, p)), ddp), dp))}, (h4, Unit{})), {==}) : T.Le(Nat.add(Nat.add(vkp, l), r), Nat.add(Nat.add(Nat.add(jp, nnp), Nat.mul(6n, p)), ddp))}, (h5, Unit{})), {==}) : T.Le(Nat.add(Nat.add(l2, vkp), r), Nat.add(Nat.add(Nat.add(jp, nnp), Nat.mul(6n, p)), ddp))}, (h6, Unit{})), {==})

def no_stall(+l: Nat, +vp: Nat, +r: Nat, +np: Nat, +p: Nat, +ddp: Nat, +r2: Nat, +h0: T.Le(Nat.add(Nat.add(l, vp), r), Nat.add(Nat.add(Nat.add(np, 0n), Nat.mul(5n, p)), ddp)), +h1: T.Le(Nat.add(Nat.add(Nat.add(1n, np), Nat.mul(5n, p)), ddp), Nat.add(Nat.add(l, vp), p)), +h2: T.Le(Nat.add(r2, p), r)) -> T.Le(1n, 0n):
  T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.V{1n}}, T.Claim{T.Plus{T.V{2n}, T.V{1n}}, T.V{0n}}], [r, p, r2], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.V{1n}}, [T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{0n}}, T.Plus{T.Plus{T.Plus{T.V{4n}, T.K{0n}}, T.Times{5n, T.V{1n}}}, T.V{5n}}}, T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{4n}}, T.Times{5n, T.V{1n}}}, T.V{5n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{1n}}}], [r, p, l, vp, np, ddp], (h0, (h1, Unit{})), {==}) : T.Le(Nat.add(r, 1n), p)}, (h2, Unit{})), {==})

def off_low(+l2: Nat, +r2: Nat, +p: Nat, +ddp: Nat, +h0: T.Le(l2, 0n), +h1: T.Le(r2, Nat.mul(120n, p))) -> T.Le(Nat.add(l2, r2), Nat.add(Nat.mul(1116n, p), ddp)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{1116n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.V{1n}, T.Times{120n, T.V{2n}}}], [l2, r2, p, ddp], (h0, (h1, Unit{})), {==})

def early(+nn: Nat, +d: Nat, +n: Nat, +k: Nat, +v: Nat, +c1: Nat, +h0: T.Le(Nat.add(nn, d), Nat.add(n, k)), +h1: T.Le(k, 1n), +h2: T.Le(n, v), +h3: T.Le(v, 5n), +h4: T.Le(c1, 120n)) -> T.Le(Nat.add(nn, c1), 1116n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1116n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.K{6n}}, T.Claim{T.V{1n}, T.K{120n}}], [nn, c1, d], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{6n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{1n}}}, T.Claim{T.V{2n}, T.K{5n}}], [nn, d, v], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{3n}, T.K{1n}}}, T.Claim{T.V{3n}, T.V{2n}}], [nn, d, v, n], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{3n}, T.K{1n}}], [nn, d, n, k], (h0, (h1, Unit{})), {==}) : T.Le(Nat.add(nn, d), Nat.add(n, 1n))}, (h2, Unit{})), {==}) : T.Le(Nat.add(nn, d), Nat.add(v, 1n))}, (h3, Unit{})), {==}) : T.Le(Nat.add(nn, d), 6n)}, (h4, Unit{})), {==})

def less_on(+l2: Nat, +dq: Nat, +l: Nat, +h0: T.Le(Nat.add(l2, dq), l)) -> T.Le(l2, l):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{1n}}], [l2, l, dq], (h0, Unit{}), {==})

def less_off(+l2: Nat, +l: Nat, +h0: T.Le(l2, 0n)) -> T.Le(l2, l):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.V{0n}, T.K{0n}}], [l2, l], (h0, Unit{}), {==})

def cut_less(+l: Nat, +q: Nat, h: St.OneOf(M.Both(T.Le(l, Nat.add(Nat.sub(l, q), q)), T.Le(Nat.add(Nat.sub(l, q), q), l)), M.Both(T.Le(Nat.sub(l, q), 0n), T.Le(l, q)))) -> T.Le(Nat.sub(l, q), l):
  match h:
    case Inl{+w}:
      less_on(Nat.sub(l, q), q, l, M.snd(T.Le(l, Nat.add(Nat.sub(l, q), q)), T.Le(Nat.add(Nat.sub(l, q), q), l), w))
    case Inr{+w}:
      less_off(Nat.sub(l, q), l, M.fst(T.Le(Nat.sub(l, q), 0n), T.Le(l, q), w))

