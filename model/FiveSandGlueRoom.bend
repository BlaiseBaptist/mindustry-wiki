import Base
import ./Arith.bend as A
import ./FiveBoard.bend as P
import ./FiveSand.bend as S
import ./FiveSandGlue.bend as G
import ./FiveSandGlueClock.bend as C
import ./FiveSandGlueFine.bend as N
import ./FiveSandGlueHeld.bend as H
import ./FiveState.bend as F
import ./Law.bend as L
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The number c of FiveSand, the room for coal, may be chosen anew before a visit.
# Written by explore/other/bend/gluez.py.

# ---- The main line ----

def main_low(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +c1: Nat, +m0: T.Le(x6, 17n), +m1: T.Le(x8, 11n), +m2: T.Le(39n, Nat.add(Nat.mul(20n, sa), fa)), +m3: T.Le(Nat.add(n, c1), 1116n)) -> M.Both(T.Le(Nat.add(n, c1), 1225n), M.Both(T.Le(Nat.add(Nat.add(n, c1), x6), Nat.add(1165n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)))), M.Both(T.Le(Nat.add(Nat.add(n, c1), x8), Nat.add(1165n, Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), T.Le(Nat.add(Nat.add(Nat.add(n, c1), x6), x8), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr))))))):
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1225n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1116n}}], [n, c1], (m3, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, [T.Claim{T.V{2n}, T.K{17n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1116n}}], [n, c1, x6, sa, fa, va], (m0, (m3, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, [T.Claim{T.V{2n}, T.K{11n}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1116n}}], [n, c1, x8, sr, fr, vr], (m1, (m3, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.K{1105n}, T.Plus{T.Times{20n, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{20n, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}, [T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.K{11n}}, T.Plus{T.Times{20n, T.V{4n}}, T.V{5n}}}, T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1116n}}], [n, c1, x6, x8, sa, fa, va, sr, fr, vr], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{11n}}, T.Plus{T.Times{20n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{28n}}, T.Claim{T.K{39n}, T.Plus{T.Times{20n, T.V{2n}}, T.V{3n}}}], [x6, x8, sa, fa], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{28n}}, [T.Claim{T.V{0n}, T.K{17n}}, T.Claim{T.V{1n}, T.K{11n}}], [x6, x8], (m0, (m1, Unit{})), {==}) : T.Le(Nat.add(x6, x8), 28n)}, (m2, Unit{})), {==}) : T.Le(Nat.add(Nat.add(x6, x8), 11n), Nat.add(Nat.mul(20n, sa), fa))}, (m3, Unit{})), {==}))))

def main_less_l(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +c1: Nat, +m0: T.Le(Nat.add(n, c), 1225n), +m1: T.Le(Nat.add(Nat.add(n, c), x6), Nat.add(1165n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)))), +m2: T.Le(Nat.add(Nat.add(n, c), x8), Nat.add(1165n, Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), +m3: T.Le(Nat.add(Nat.add(Nat.add(n, c), x6), x8), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), +m4: T.Le(Nat.add(1n, c1), c)) -> M.Both(T.Le(Nat.add(Nat.add(1n, n), c1), 1225n), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), Nat.add(1165n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)))), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x8), Nat.add(1165n, Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), T.Le(Nat.add(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), x8), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr))))))):
  (T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1225n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.K{1225n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [n, c1, c], (m0, (m4, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{6n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{6n}}], [n, c1, x6, sa, fa, va, c], (m1, (m4, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{6n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{6n}}], [n, c1, x8, sr, fr, vr, c], (m2, (m4, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.K{1105n}, T.Plus{T.Times{20n, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{20n, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{10n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.K{1105n}, T.Plus{T.Times{20n, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{20n, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{10n}}], [n, c1, x6, x8, sa, fa, va, sr, fr, vr, c], (m3, (m4, Unit{})), {==}))))

def main_low_l(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +c1: Nat, +m0: T.Le(x6, 17n), +m1: T.Le(x8, 11n), +m2: T.Le(39n, Nat.add(Nat.mul(20n, sa), fa)), +m3: T.Le(Nat.add(Nat.add(1n, n), c1), 1116n)) -> M.Both(T.Le(Nat.add(Nat.add(1n, n), c1), 1225n), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), Nat.add(1165n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)))), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x8), Nat.add(1165n, Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), T.Le(Nat.add(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), x8), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr))))))):
  (T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1225n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1116n}}], [n, c1], (m3, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, [T.Claim{T.V{2n}, T.K{17n}}, T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1116n}}], [n, c1, x6, sa, fa, va], (m0, (m3, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, [T.Claim{T.V{2n}, T.K{11n}}, T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1116n}}], [n, c1, x8, sr, fr, vr], (m1, (m3, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.K{1105n}, T.Plus{T.Times{20n, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{20n, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}, [T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.K{11n}}, T.Plus{T.Times{20n, T.V{4n}}, T.V{5n}}}, T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1116n}}], [n, c1, x6, x8, sa, fa, va, sr, fr, vr], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{11n}}, T.Plus{T.Times{20n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{28n}}, T.Claim{T.K{39n}, T.Plus{T.Times{20n, T.V{2n}}, T.V{3n}}}], [x6, x8, sa, fa], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{28n}}, [T.Claim{T.V{0n}, T.K{17n}}, T.Claim{T.V{1n}, T.K{11n}}], [x6, x8], (m0, (m1, Unit{})), {==}) : T.Le(Nat.add(x6, x8), 28n)}, (m2, Unit{})), {==}) : T.Le(Nat.add(Nat.add(x6, x8), 11n), Nat.add(Nat.mul(20n, sa), fa))}, (m3, Unit{})), {==}))))

def main_less_h(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +c1: Nat, +m0: T.Le(Nat.add(n, c), 1225n), +m1: T.Le(Nat.add(Nat.add(n, c), x6), Nat.add(1165n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)))), +m2: T.Le(Nat.add(Nat.add(n, c), x8), Nat.add(1165n, Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), +m3: T.Le(Nat.add(Nat.add(Nat.add(n, c), x6), x8), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), +m4: T.Le(Nat.add(1n, c1), c)) -> M.Both(T.Le(Nat.add(Nat.add(1n, n), c1), 1225n), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), Nat.add(1165n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)))), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x8), Nat.add(1165n, Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), T.Le(Nat.add(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), x8), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr))))))):
  (T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1225n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.K{1225n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [n, c1, c], (m0, (m4, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{6n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{6n}}], [n, c1, x6, sa, fa, va, c], (m1, (m4, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{6n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{6n}}], [n, c1, x8, sr, fr, vr, c], (m2, (m4, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.K{1105n}, T.Plus{T.Times{20n, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{20n, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{10n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.K{1105n}, T.Plus{T.Times{20n, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{20n, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{10n}}], [n, c1, x6, x8, sa, fa, va, sr, fr, vr, c], (m3, (m4, Unit{})), {==}))))

def main_low_h(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +c1: Nat, +m0: T.Le(x6, 17n), +m1: T.Le(x8, 11n), +m2: T.Le(39n, Nat.add(Nat.mul(20n, sa), fa)), +m3: T.Le(Nat.add(Nat.add(1n, n), c1), 1116n)) -> M.Both(T.Le(Nat.add(Nat.add(1n, n), c1), 1225n), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), Nat.add(1165n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)))), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x8), Nat.add(1165n, Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), T.Le(Nat.add(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), x8), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr))))))):
  (T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1225n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1116n}}], [n, c1], (m3, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, [T.Claim{T.V{2n}, T.K{17n}}, T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1116n}}], [n, c1, x6, sa, fa, va], (m0, (m3, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, [T.Claim{T.V{2n}, T.K{11n}}, T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1116n}}], [n, c1, x8, sr, fr, vr], (m1, (m3, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.K{1105n}, T.Plus{T.Times{20n, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{20n, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}, [T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.K{11n}}, T.Plus{T.Times{20n, T.V{4n}}, T.V{5n}}}, T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1116n}}], [n, c1, x6, x8, sa, fa, va, sr, fr, vr], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{11n}}, T.Plus{T.Times{20n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{28n}}, T.Claim{T.K{39n}, T.Plus{T.Times{20n, T.V{2n}}, T.V{3n}}}], [x6, x8, sa, fa], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{28n}}, [T.Claim{T.V{0n}, T.K{17n}}, T.Claim{T.V{1n}, T.K{11n}}], [x6, x8], (m0, (m1, Unit{})), {==}) : T.Le(Nat.add(x6, x8), 28n)}, (m2, Unit{})), {==}) : T.Le(Nat.add(Nat.add(x6, x8), 11n), Nat.add(Nat.mul(20n, sa), fa))}, (m3, Unit{})), {==}))))

def main_less_a(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +c1: Nat, +m0: T.Le(Nat.add(n, c), 1225n), +m1: T.Le(Nat.add(Nat.add(n, c), x6), Nat.add(1165n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)))), +m2: T.Le(Nat.add(Nat.add(n, c), x8), Nat.add(1165n, Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), +m3: T.Le(Nat.add(Nat.add(Nat.add(n, c), x6), x8), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), +m4: T.Le(Nat.add(1n, c1), c)) -> M.Both(T.Le(Nat.add(Nat.add(1n, n), c1), 1225n), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), Nat.add(1165n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, Nat.add(1n, va))))), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x8), Nat.add(1165n, Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), T.Le(Nat.add(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), x8), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, Nat.add(1n, va)))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr))))))):
  (T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1225n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.K{1225n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [n, c1, c], (m0, (m4, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.K{1n}, T.V{5n}}}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{6n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{6n}}], [n, c1, x6, sa, fa, va, c], (m1, (m4, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{6n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{6n}}], [n, c1, x8, sr, fr, vr, c], (m2, (m4, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.K{1105n}, T.Plus{T.Times{20n, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.K{1n}, T.V{6n}}}}}, T.Plus{T.Times{20n, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{10n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.K{1105n}, T.Plus{T.Times{20n, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{20n, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{10n}}], [n, c1, x6, x8, sa, fa, va, sr, fr, vr, c], (m3, (m4, Unit{})), {==}))))

def main_low_a(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +c1: Nat, +m0: T.Le(x6, 17n), +m1: T.Le(x8, 11n), +m2: T.Le(39n, Nat.add(Nat.mul(20n, sa), fa)), +m3: T.Le(Nat.add(Nat.add(1n, n), c1), 1116n)) -> M.Both(T.Le(Nat.add(Nat.add(1n, n), c1), 1225n), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), Nat.add(1165n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, Nat.add(1n, va))))), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x8), Nat.add(1165n, Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), T.Le(Nat.add(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), x8), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, Nat.add(1n, va)))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr))))))):
  (T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1225n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1116n}}], [n, c1], (m3, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.K{1n}, T.V{5n}}}}}}, [T.Claim{T.V{2n}, T.K{17n}}, T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1116n}}], [n, c1, x6, sa, fa, va], (m0, (m3, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, [T.Claim{T.V{2n}, T.K{11n}}, T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1116n}}], [n, c1, x8, sr, fr, vr], (m1, (m3, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.K{1105n}, T.Plus{T.Times{20n, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.K{1n}, T.V{6n}}}}}, T.Plus{T.Times{20n, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}, [T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.K{11n}}, T.Plus{T.Times{20n, T.V{4n}}, T.V{5n}}}, T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1116n}}], [n, c1, x6, x8, sa, fa, va, sr, fr, vr], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{11n}}, T.Plus{T.Times{20n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{28n}}, T.Claim{T.K{39n}, T.Plus{T.Times{20n, T.V{2n}}, T.V{3n}}}], [x6, x8, sa, fa], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{28n}}, [T.Claim{T.V{0n}, T.K{17n}}, T.Claim{T.V{1n}, T.K{11n}}], [x6, x8], (m0, (m1, Unit{})), {==}) : T.Le(Nat.add(x6, x8), 28n)}, (m2, Unit{})), {==}) : T.Le(Nat.add(Nat.add(x6, x8), 11n), Nat.add(Nat.mul(20n, sa), fa))}, (m3, Unit{})), {==}))))

def main_less_r(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +c1: Nat, +m0: T.Le(Nat.add(n, c), 1225n), +m1: T.Le(Nat.add(Nat.add(n, c), x6), Nat.add(1165n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)))), +m2: T.Le(Nat.add(Nat.add(n, c), x8), Nat.add(1165n, Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), +m3: T.Le(Nat.add(Nat.add(Nat.add(n, c), x6), x8), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), +m4: T.Le(Nat.add(1n, c1), c)) -> M.Both(T.Le(Nat.add(Nat.add(1n, n), c1), 1225n), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), Nat.add(1165n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)))), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x8), Nat.add(1165n, Nat.add(Nat.mul(20n, sr), Nat.add(fr, Nat.add(1n, vr))))), T.Le(Nat.add(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), x8), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, Nat.add(1n, vr)))))))):
  (T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1225n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.K{1225n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [n, c1, c], (m0, (m4, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{6n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{6n}}], [n, c1, x6, sa, fa, va, c], (m1, (m4, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.K{1n}, T.V{5n}}}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{6n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{6n}}], [n, c1, x8, sr, fr, vr, c], (m2, (m4, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.K{1105n}, T.Plus{T.Times{20n, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{20n, T.V{7n}}, T.Plus{T.V{8n}, T.Plus{T.K{1n}, T.V{9n}}}}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{10n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.K{1105n}, T.Plus{T.Times{20n, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{20n, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{10n}}], [n, c1, x6, x8, sa, fa, va, sr, fr, vr, c], (m3, (m4, Unit{})), {==}))))

def main_low_r(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +c1: Nat, +m0: T.Le(x6, 17n), +m1: T.Le(x8, 11n), +m2: T.Le(39n, Nat.add(Nat.mul(20n, sa), fa)), +m3: T.Le(Nat.add(Nat.add(1n, n), c1), 1116n)) -> M.Both(T.Le(Nat.add(Nat.add(1n, n), c1), 1225n), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), Nat.add(1165n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)))), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x8), Nat.add(1165n, Nat.add(Nat.mul(20n, sr), Nat.add(fr, Nat.add(1n, vr))))), T.Le(Nat.add(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), x8), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, Nat.add(1n, vr)))))))):
  (T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1225n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1116n}}], [n, c1], (m3, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, [T.Claim{T.V{2n}, T.K{17n}}, T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1116n}}], [n, c1, x6, sa, fa, va], (m0, (m3, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.K{1n}, T.V{5n}}}}}}, [T.Claim{T.V{2n}, T.K{11n}}, T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1116n}}], [n, c1, x8, sr, fr, vr], (m1, (m3, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.K{1105n}, T.Plus{T.Times{20n, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{20n, T.V{7n}}, T.Plus{T.V{8n}, T.Plus{T.K{1n}, T.V{9n}}}}}}, [T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.K{11n}}, T.Plus{T.Times{20n, T.V{4n}}, T.V{5n}}}, T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1116n}}], [n, c1, x6, x8, sa, fa, va, sr, fr, vr], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{11n}}, T.Plus{T.Times{20n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{28n}}, T.Claim{T.K{39n}, T.Plus{T.Times{20n, T.V{2n}}, T.V{3n}}}], [x6, x8, sa, fa], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{28n}}, [T.Claim{T.V{0n}, T.K{17n}}, T.Claim{T.V{1n}, T.K{11n}}], [x6, x8], (m0, (m1, Unit{})), {==}) : T.Le(Nat.add(x6, x8), 28n)}, (m2, Unit{})), {==}) : T.Le(Nat.add(Nat.add(x6, x8), 11n), Nat.add(Nat.mul(20n, sa), fa))}, (m3, Unit{})), {==}))))

def main_less_e(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +c1: Nat, +m0: T.Le(Nat.add(n, c), 1225n), +m1: T.Le(Nat.add(Nat.add(n, c), x6), Nat.add(1165n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)))), +m2: T.Le(Nat.add(Nat.add(n, c), x8), Nat.add(1165n, Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), +m3: T.Le(Nat.add(Nat.add(Nat.add(n, c), x6), x8), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), +m4: T.Le(Nat.add(1n, c1), c)) -> M.Both(T.Le(Nat.add(Nat.add(1n, n), c1), 1225n), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), Nat.add(1165n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)))), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x8), Nat.add(1165n, Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), T.Le(Nat.add(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), x8), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr))))))):
  (T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1225n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.K{1225n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [n, c1, c], (m0, (m4, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{6n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{6n}}], [n, c1, x6, sa, fa, va, c], (m1, (m4, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{6n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{6n}}], [n, c1, x8, sr, fr, vr, c], (m2, (m4, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.K{1105n}, T.Plus{T.Times{20n, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{20n, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{10n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.K{1105n}, T.Plus{T.Times{20n, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{20n, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{10n}}], [n, c1, x6, x8, sa, fa, va, sr, fr, vr, c], (m3, (m4, Unit{})), {==}))))

def main_low_e(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +c1: Nat, +m0: T.Le(x6, 17n), +m1: T.Le(x8, 11n), +m2: T.Le(39n, Nat.add(Nat.mul(20n, sa), fa)), +m3: T.Le(Nat.add(Nat.add(1n, n), c1), 1116n)) -> M.Both(T.Le(Nat.add(Nat.add(1n, n), c1), 1225n), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), Nat.add(1165n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)))), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x8), Nat.add(1165n, Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), T.Le(Nat.add(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), x8), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr))))))):
  (T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1225n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1116n}}], [n, c1], (m3, Unit{}), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, [T.Claim{T.V{2n}, T.K{17n}}, T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1116n}}], [n, c1, x6, sa, fa, va], (m0, (m3, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}}, [T.Claim{T.V{2n}, T.K{11n}}, T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1116n}}], [n, c1, x8, sr, fr, vr], (m1, (m3, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.K{1105n}, T.Plus{T.Times{20n, T.V{4n}}, T.Plus{T.V{5n}, T.V{6n}}}}, T.Plus{T.Times{20n, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}, [T.Claim{T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.K{11n}}, T.Plus{T.Times{20n, T.V{4n}}, T.V{5n}}}, T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1116n}}], [n, c1, x6, x8, sa, fa, va, sr, fr, vr], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{11n}}, T.Plus{T.Times{20n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{28n}}, T.Claim{T.K{39n}, T.Plus{T.Times{20n, T.V{2n}}, T.V{3n}}}], [x6, x8, sa, fa], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{28n}}, [T.Claim{T.V{0n}, T.K{17n}}, T.Claim{T.V{1n}, T.K{11n}}], [x6, x8], (m0, (m1, Unit{})), {==}) : T.Le(Nat.add(x6, x8), 28n)}, (m2, Unit{})), {==}) : T.Le(Nat.add(Nat.add(x6, x8), 11n), Nat.add(Nat.mul(20n, sa), fa))}, (m3, Unit{})), {==}))))

# ---- A new c while n + c is low ----

def a_full(+sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +bins: H.Bins(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve)) -> T.Le(39n, Nat.add(Nat.mul(20n, sa), fa)):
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
  (+b15, +b16) = r14
  b16

def low_inv(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +c1: Nat, +inv: S.Inv(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), n, c, x6, x8, u6, u8, q, k, p, z, t), +a39: T.Le(39n, Nat.add(Nat.mul(20n, sa), fa)), +lo: T.Le(Nat.add(n, c1), 1116n)) -> S.Inv(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), n, c1, x6, x8, u6, u8, q, k, p, z, t):
  (+main, +r0) = inv
  (+small, +r1) = r0
  (+q0, +r2) = small
  (+q1, +r3) = r2
  (main_low(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, k, p, z, t, c1, q0, q1, a39, lo), ((q0, (q1, r3)), r1))

def low_held(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +c1: Nat, +held: H.Held(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, k, p, z, t), +lo: T.Le(Nat.add(n, c1), 1116n), +hc: T.Le(c1, 120n)) -> H.Held(n, c1, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, k, p, z, t):
  (+inv, +bh) = held
  (+bins, +tl) = bh
  (+h0, +tl0) = tl
  (low_inv(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, k, p, z, t, c1, inv, a_full(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, bins), lo), (bins, (hc, tl0)))

def low_know(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +c1: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +lo: T.Le(Nat.add(n, c1), 1116n), +hc: T.Le(c1, 120n)) -> G.Know(tm, b, G.Mem{n, c1, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}):
  (+held, +kk) = know
  (low_held(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, c1, held, lo, hc), kk)

def rests(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +held: H.Held(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, k, p, z, t)) -> M.Both(T.Le(u6, 5n), T.Le(u8, 5n)):
  (+inv, +bh) = held
  (+bins, +tl) = bh
  (+h0, +tl0) = tl
  tl0

# A smaller c does too.
def less_held(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +c1: Nat, +held: H.Held(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, k, p, z, t), +lo: T.Le(c1, c), +uu: M.Both(T.Le(u6, 5n), T.Le(u8, 5n))) -> H.Held(n, c1, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, k, p, z, t):
  (+hu, +hv) = uu
  H.calm(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, k, p, z, t, n, c1, x6, x8, u6, u8, held, A.le_refl(n), lo, A.le_refl(x6), A.le_refl(x8), A.le_refl(u6), A.le_refl(u8), hu, hv)

def less_know(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +c1: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +lo: T.Le(c1, c)) -> G.Know(tm, b, G.Mem{n, c1, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}):
  (+held, +kk) = know
  (less_held(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, c1, held, lo, rests(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, held)), kk)

# ---- A smelter stands still for want of coal ----

def less_l_in(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +c1: Nat, +inv: S.Inv(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), n, c, x6, x8, u6, u8, q, k, p, z, t), +lo: T.Le(Nat.add(1n, c1), c)) -> M.Both(T.Le(Nat.add(Nat.add(1n, n), c1), 1225n), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), Nat.add(1165n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)))), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x8), Nat.add(1165n, Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), T.Le(Nat.add(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), x8), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr))))))):
  (+main, +r0) = inv
  (+m0, +n0) = main
  (+m1, +n1) = n0
  (+m2, +m3) = n1
  main_less_l(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, k, p, z, t, c1, m0, m1, m2, m3, lo)

def less_l(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +c1: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +lo: T.Le(Nat.add(1n, c1), c)) -> S.Main(Nat.add(Nat.mul(20n, sl), Nat.add(fl, Nat.add(1n, vl))), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), Nat.add(1n, n), c1, x6, x8, u6, u8, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t):
  (+held, +kk) = know
  (+inv, +bh) = held
  less_l_in(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, c1, inv, lo)

def low_l_in(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +c1: Nat, +inv: S.Inv(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), n, c, x6, x8, u6, u8, q, k, p, z, t), +a39: T.Le(39n, Nat.add(Nat.mul(20n, sa), fa)), +lo: T.Le(Nat.add(Nat.add(1n, n), c1), 1116n)) -> M.Both(T.Le(Nat.add(Nat.add(1n, n), c1), 1225n), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), Nat.add(1165n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)))), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x8), Nat.add(1165n, Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), T.Le(Nat.add(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), x8), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr))))))):
  (+main, +r0) = inv
  (+small, +r1) = r0
  (+q0, +r2) = small
  (+q1, +r3) = r2
  main_low_l(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, k, p, z, t, c1, q0, q1, a39, lo)

def low_l(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +c1: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +lo: T.Le(Nat.add(Nat.add(1n, n), c1), 1116n)) -> S.Main(Nat.add(Nat.mul(20n, sl), Nat.add(fl, Nat.add(1n, vl))), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), Nat.add(1n, n), c1, x6, x8, u6, u8, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t):
  (+held, +kk) = know
  (+inv, +bh) = held
  (+bins, +tl) = bh
  low_l_in(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, c1, inv, a_full(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, bins), lo)

# One more fits: it was not visited yet.
def seat_l_in(+sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +bins: H.Bins(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve), +v0: T.Le(vl, 0n)) -> T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(vl, vh), va), vr), ve), 1n), 5n):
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
  (+b15, +b16) = r14
  T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.K{1n}}, T.K{5n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.K{4n}}, T.Claim{T.V{0n}, T.K{0n}}], [vl, vh, va, vr, ve], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.K{4n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{3n}}, T.Claim{T.V{3n}, T.K{1n}}], [vh, va, vr, ve], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{3n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{2n}}, T.Claim{T.V{2n}, T.K{1n}}], [vh, va, vr], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{2n}}, [T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}], [vh, va], (b5, (b8, Unit{})), {==}) : T.Le(Nat.add(vh, va), 2n)}, (b11, Unit{})), {==}) : T.Le(Nat.add(Nat.add(vh, va), vr), 3n)}, (b14, Unit{})), {==}) : T.Le(Nat.add(Nat.add(Nat.add(vh, va), vr), ve), 4n)}, (v0, Unit{})), {==})

def seat_l(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +v0: T.Le(vl, 0n)) -> T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(vl, vh), va), vr), ve), 1n), 5n):
  (+held, +kk) = know
  (+inv, +bh) = held
  (+bins, +tl) = bh
  seat_l_in(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, bins, v0)

def less_h_in(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +c1: Nat, +inv: S.Inv(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), n, c, x6, x8, u6, u8, q, k, p, z, t), +lo: T.Le(Nat.add(1n, c1), c)) -> M.Both(T.Le(Nat.add(Nat.add(1n, n), c1), 1225n), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), Nat.add(1165n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)))), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x8), Nat.add(1165n, Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), T.Le(Nat.add(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), x8), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr))))))):
  (+main, +r0) = inv
  (+m0, +n0) = main
  (+m1, +n1) = n0
  (+m2, +m3) = n1
  main_less_h(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, k, p, z, t, c1, m0, m1, m2, m3, lo)

def less_h(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +c1: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +lo: T.Le(Nat.add(1n, c1), c)) -> S.Main(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, Nat.add(1n, vh))), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), Nat.add(1n, n), c1, x6, x8, u6, u8, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t):
  (+held, +kk) = know
  (+inv, +bh) = held
  less_h_in(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, c1, inv, lo)

def low_h_in(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +c1: Nat, +inv: S.Inv(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), n, c, x6, x8, u6, u8, q, k, p, z, t), +a39: T.Le(39n, Nat.add(Nat.mul(20n, sa), fa)), +lo: T.Le(Nat.add(Nat.add(1n, n), c1), 1116n)) -> M.Both(T.Le(Nat.add(Nat.add(1n, n), c1), 1225n), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), Nat.add(1165n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)))), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x8), Nat.add(1165n, Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), T.Le(Nat.add(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), x8), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr))))))):
  (+main, +r0) = inv
  (+small, +r1) = r0
  (+q0, +r2) = small
  (+q1, +r3) = r2
  main_low_h(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, k, p, z, t, c1, q0, q1, a39, lo)

def low_h(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +c1: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +lo: T.Le(Nat.add(Nat.add(1n, n), c1), 1116n)) -> S.Main(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, Nat.add(1n, vh))), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), Nat.add(1n, n), c1, x6, x8, u6, u8, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t):
  (+held, +kk) = know
  (+inv, +bh) = held
  (+bins, +tl) = bh
  low_h_in(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, c1, inv, a_full(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, bins), lo)

# One more fits: it was not visited yet.
def seat_h_in(+sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +bins: H.Bins(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve), +v0: T.Le(vh, 0n)) -> T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(vl, vh), va), vr), ve), 1n), 5n):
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
  (+b15, +b16) = r14
  T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.K{1n}}, T.K{5n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.K{4n}}, T.Claim{T.V{1n}, T.K{0n}}], [vl, vh, va, vr, ve], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.K{4n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{3n}}, T.Claim{T.V{3n}, T.K{1n}}], [vl, va, vr, ve], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{3n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{2n}}, T.Claim{T.V{2n}, T.K{1n}}], [vl, va, vr], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{2n}}, [T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}], [vl, va], (b2, (b8, Unit{})), {==}) : T.Le(Nat.add(vl, va), 2n)}, (b11, Unit{})), {==}) : T.Le(Nat.add(Nat.add(vl, va), vr), 3n)}, (b14, Unit{})), {==}) : T.Le(Nat.add(Nat.add(Nat.add(vl, va), vr), ve), 4n)}, (v0, Unit{})), {==})

def seat_h(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +v0: T.Le(vh, 0n)) -> T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(vl, vh), va), vr), ve), 1n), 5n):
  (+held, +kk) = know
  (+inv, +bh) = held
  (+bins, +tl) = bh
  seat_h_in(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, bins, v0)

def less_a_in(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +c1: Nat, +inv: S.Inv(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), n, c, x6, x8, u6, u8, q, k, p, z, t), +lo: T.Le(Nat.add(1n, c1), c)) -> M.Both(T.Le(Nat.add(Nat.add(1n, n), c1), 1225n), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), Nat.add(1165n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, Nat.add(1n, va))))), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x8), Nat.add(1165n, Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), T.Le(Nat.add(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), x8), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, Nat.add(1n, va)))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr))))))):
  (+main, +r0) = inv
  (+m0, +n0) = main
  (+m1, +n1) = n0
  (+m2, +m3) = n1
  main_less_a(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, k, p, z, t, c1, m0, m1, m2, m3, lo)

def less_a(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +c1: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +lo: T.Le(Nat.add(1n, c1), c)) -> S.Main(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, Nat.add(1n, va))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), Nat.add(1n, n), c1, x6, x8, u6, u8, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t):
  (+held, +kk) = know
  (+inv, +bh) = held
  less_a_in(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, c1, inv, lo)

def low_a_in(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +c1: Nat, +inv: S.Inv(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), n, c, x6, x8, u6, u8, q, k, p, z, t), +a39: T.Le(39n, Nat.add(Nat.mul(20n, sa), fa)), +lo: T.Le(Nat.add(Nat.add(1n, n), c1), 1116n)) -> M.Both(T.Le(Nat.add(Nat.add(1n, n), c1), 1225n), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), Nat.add(1165n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, Nat.add(1n, va))))), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x8), Nat.add(1165n, Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), T.Le(Nat.add(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), x8), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, Nat.add(1n, va)))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr))))))):
  (+main, +r0) = inv
  (+small, +r1) = r0
  (+q0, +r2) = small
  (+q1, +r3) = r2
  main_low_a(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, k, p, z, t, c1, q0, q1, a39, lo)

def low_a(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +c1: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +lo: T.Le(Nat.add(Nat.add(1n, n), c1), 1116n)) -> S.Main(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, Nat.add(1n, va))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), Nat.add(1n, n), c1, x6, x8, u6, u8, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t):
  (+held, +kk) = know
  (+inv, +bh) = held
  (+bins, +tl) = bh
  low_a_in(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, c1, inv, a_full(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, bins), lo)

# One more fits: it was not visited yet.
def seat_a_in(+sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +bins: H.Bins(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve), +v0: T.Le(va, 0n)) -> T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(vl, vh), va), vr), ve), 1n), 5n):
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
  (+b15, +b16) = r14
  T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.K{1n}}, T.K{5n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}, T.V{4n}}, T.K{4n}}, T.Claim{T.V{2n}, T.K{0n}}], [vl, vh, va, vr, ve], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.K{4n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{3n}}, T.Claim{T.V{3n}, T.K{1n}}], [vl, vh, vr, ve], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{3n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{2n}}, T.Claim{T.V{2n}, T.K{1n}}], [vl, vh, vr], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{2n}}, [T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}], [vl, vh], (b2, (b5, Unit{})), {==}) : T.Le(Nat.add(vl, vh), 2n)}, (b11, Unit{})), {==}) : T.Le(Nat.add(Nat.add(vl, vh), vr), 3n)}, (b14, Unit{})), {==}) : T.Le(Nat.add(Nat.add(Nat.add(vl, vh), vr), ve), 4n)}, (v0, Unit{})), {==})

def seat_a(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +v0: T.Le(va, 0n)) -> T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(vl, vh), va), vr), ve), 1n), 5n):
  (+held, +kk) = know
  (+inv, +bh) = held
  (+bins, +tl) = bh
  seat_a_in(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, bins, v0)

def less_r_in(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +c1: Nat, +inv: S.Inv(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), n, c, x6, x8, u6, u8, q, k, p, z, t), +lo: T.Le(Nat.add(1n, c1), c)) -> M.Both(T.Le(Nat.add(Nat.add(1n, n), c1), 1225n), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), Nat.add(1165n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)))), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x8), Nat.add(1165n, Nat.add(Nat.mul(20n, sr), Nat.add(fr, Nat.add(1n, vr))))), T.Le(Nat.add(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), x8), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, Nat.add(1n, vr)))))))):
  (+main, +r0) = inv
  (+m0, +n0) = main
  (+m1, +n1) = n0
  (+m2, +m3) = n1
  main_less_r(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, k, p, z, t, c1, m0, m1, m2, m3, lo)

def less_r(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +c1: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +lo: T.Le(Nat.add(1n, c1), c)) -> S.Main(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, Nat.add(1n, vr))), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), Nat.add(1n, n), c1, x6, x8, u6, u8, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t):
  (+held, +kk) = know
  (+inv, +bh) = held
  less_r_in(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, c1, inv, lo)

def low_r_in(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +c1: Nat, +inv: S.Inv(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), n, c, x6, x8, u6, u8, q, k, p, z, t), +a39: T.Le(39n, Nat.add(Nat.mul(20n, sa), fa)), +lo: T.Le(Nat.add(Nat.add(1n, n), c1), 1116n)) -> M.Both(T.Le(Nat.add(Nat.add(1n, n), c1), 1225n), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), Nat.add(1165n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)))), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x8), Nat.add(1165n, Nat.add(Nat.mul(20n, sr), Nat.add(fr, Nat.add(1n, vr))))), T.Le(Nat.add(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), x8), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, Nat.add(1n, vr)))))))):
  (+main, +r0) = inv
  (+small, +r1) = r0
  (+q0, +r2) = small
  (+q1, +r3) = r2
  main_low_r(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, k, p, z, t, c1, q0, q1, a39, lo)

def low_r(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +c1: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +lo: T.Le(Nat.add(Nat.add(1n, n), c1), 1116n)) -> S.Main(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, Nat.add(1n, vr))), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), Nat.add(1n, n), c1, x6, x8, u6, u8, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t):
  (+held, +kk) = know
  (+inv, +bh) = held
  (+bins, +tl) = bh
  low_r_in(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, c1, inv, a_full(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, bins), lo)

# One more fits: it was not visited yet.
def seat_r_in(+sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +bins: H.Bins(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve), +v0: T.Le(vr, 0n)) -> T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(vl, vh), va), vr), ve), 1n), 5n):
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
  (+b15, +b16) = r14
  T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.K{1n}}, T.K{5n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{4n}}, T.K{4n}}, T.Claim{T.V{3n}, T.K{0n}}], [vl, vh, va, vr, ve], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.K{4n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{3n}}, T.Claim{T.V{3n}, T.K{1n}}], [vl, vh, va, ve], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{3n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{2n}}, T.Claim{T.V{2n}, T.K{1n}}], [vl, vh, va], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{2n}}, [T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}], [vl, vh], (b2, (b5, Unit{})), {==}) : T.Le(Nat.add(vl, vh), 2n)}, (b8, Unit{})), {==}) : T.Le(Nat.add(Nat.add(vl, vh), va), 3n)}, (b14, Unit{})), {==}) : T.Le(Nat.add(Nat.add(Nat.add(vl, vh), va), ve), 4n)}, (v0, Unit{})), {==})

def seat_r(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +v0: T.Le(vr, 0n)) -> T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(vl, vh), va), vr), ve), 1n), 5n):
  (+held, +kk) = know
  (+inv, +bh) = held
  (+bins, +tl) = bh
  seat_r_in(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, bins, v0)

def less_e_in(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +c1: Nat, +inv: S.Inv(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), n, c, x6, x8, u6, u8, q, k, p, z, t), +lo: T.Le(Nat.add(1n, c1), c)) -> M.Both(T.Le(Nat.add(Nat.add(1n, n), c1), 1225n), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), Nat.add(1165n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)))), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x8), Nat.add(1165n, Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), T.Le(Nat.add(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), x8), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr))))))):
  (+main, +r0) = inv
  (+m0, +n0) = main
  (+m1, +n1) = n0
  (+m2, +m3) = n1
  main_less_e(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, k, p, z, t, c1, m0, m1, m2, m3, lo)

def less_e(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +c1: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +lo: T.Le(Nat.add(1n, c1), c)) -> S.Main(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, Nat.add(1n, ve))), Nat.add(1n, n), c1, x6, x8, u6, u8, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t):
  (+held, +kk) = know
  (+inv, +bh) = held
  less_e_in(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, c1, inv, lo)

def low_e_in(+n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +k: Nat, +p: Nat, +z: Nat, +t: Nat, +c1: Nat, +inv: S.Inv(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), n, c, x6, x8, u6, u8, q, k, p, z, t), +a39: T.Le(39n, Nat.add(Nat.mul(20n, sa), fa)), +lo: T.Le(Nat.add(Nat.add(1n, n), c1), 1116n)) -> M.Both(T.Le(Nat.add(Nat.add(1n, n), c1), 1225n), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), Nat.add(1165n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)))), M.Both(T.Le(Nat.add(Nat.add(Nat.add(1n, n), c1), x8), Nat.add(1165n, Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)))), T.Le(Nat.add(Nat.add(Nat.add(Nat.add(1n, n), c1), x6), x8), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, sa), Nat.add(fa, va))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr))))))):
  (+main, +r0) = inv
  (+small, +r1) = r0
  (+q0, +r2) = small
  (+q1, +r3) = r2
  main_low_e(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, k, p, z, t, c1, q0, q1, a39, lo)

def low_e(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +c1: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +lo: T.Le(Nat.add(Nat.add(1n, n), c1), 1116n)) -> S.Main(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, Nat.add(1n, ve))), Nat.add(1n, n), c1, x6, x8, u6, u8, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t):
  (+held, +kk) = know
  (+inv, +bh) = held
  (+bins, +tl) = bh
  low_e_in(n, c, x6, x8, u6, u8, sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t, c1, inv, a_full(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, bins), lo)

# One more fits: it was not visited yet.
def seat_e_in(+sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +bins: H.Bins(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve), +v0: T.Le(ve, 0n)) -> T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(vl, vh), va), vr), ve), 1n), 5n):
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
  (+b15, +b16) = r14
  T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.K{1n}}, T.K{5n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.K{4n}}, T.Claim{T.V{4n}, T.K{0n}}], [vl, vh, va, vr, ve], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.K{4n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{3n}}, T.Claim{T.V{3n}, T.K{1n}}], [vl, vh, va, vr], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{3n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{2n}}, T.Claim{T.V{2n}, T.K{1n}}], [vl, vh, va], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{2n}}, [T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.V{1n}, T.K{1n}}], [vl, vh], (b2, (b5, Unit{})), {==}) : T.Le(Nat.add(vl, vh), 2n)}, (b8, Unit{})), {==}) : T.Le(Nat.add(Nat.add(vl, vh), va), 3n)}, (b11, Unit{})), {==}) : T.Le(Nat.add(Nat.add(Nat.add(vl, vh), va), vr), 4n)}, (v0, Unit{})), {==})

def seat_e(+tm: M.Timing, +b: F.Beat, +n: Nat, +c: Nat, +x6: Nat, +x8: Nat, +u6: Nat, +u8: Nat, +w: Nat, +sl: Nat, +fl: Nat, +vl: Nat, +sh: Nat, +fh: Nat, +vh: Nat, +sa: Nat, +fa: Nat, +va: Nat, +sr: Nat, +fr: Nat, +vr: Nat, +se: Nat, +fe: Nat, +ve: Nat, +q: Nat, +y: Nat, +vy: Nat, +vp: Nat, +t: Nat, +u: F.Arm, +vu: Nat, +o: F.Arm, +vo: Nat, +know: G.Know(tm, b, G.Mem{n, c, x6, x8, u6, u8, w}, G.See{sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, q, y, vy, vp, t, u, vu, o, vo}), +v0: T.Le(ve, 0n)) -> T.Le(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(vl, vh), va), vr), ve), 1n), 5n):
  (+held, +kk) = know
  (+inv, +bh) = held
  (+bins, +tl) = bh
  seat_e_in(sl, fl, vl, sh, fh, vh, sa, fa, va, sr, fr, vr, se, fe, ve, bins, v0)

