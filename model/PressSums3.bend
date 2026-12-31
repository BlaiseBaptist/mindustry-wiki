import Base
import ./PressSift.bend as S
import ./Timing.bend as T

# The bounds behind three presses that share a belt, a sorter and an unloader (the 8x2),
# without the machine. Written by explore/graphite/proof/sums3.py; what the letters mean is said there.

def bounds() -> +List<+List<T.Claim>>:
  [[T.Claim{T.V{0n}, T.K{10n}}],
    [T.Claim{T.V{1n}, T.K{10n}}],
    [T.Claim{T.V{2n}, T.K{10n}}],
    [T.Claim{T.V{3n}, T.K{3n}}],
    [T.Claim{T.V{4n}, T.K{5n}}],
    [T.Claim{T.V{5n}, T.K{11n}}],
    [T.Claim{T.K{1n}, T.V{6n}}],
    [T.Claim{T.V{6n}, T.K{13n}}],
    [T.Claim{T.K{1n}, T.V{10n}}],
    [T.Claim{T.V{10n}, T.K{6n}}],
    [T.Claim{T.K{1n}, T.V{11n}}],
    [T.Claim{T.V{11n}, T.K{90n}}],
    [T.Claim{T.K{1n}, T.V{12n}}],
    [T.Claim{T.V{12n}, T.K{90n}}],
    [T.Claim{T.K{1n}, T.V{13n}}],
    [T.Claim{T.V{13n}, T.K{90n}}],
    [T.Claim{T.V{7n}, T.K{1n}}],
    [T.Claim{T.V{8n}, T.K{1n}}],
    [T.Claim{T.V{9n}, T.K{1n}}],
    [T.Claim{T.V{16n}, T.K{1n}}],
    [T.Claim{T.V{17n}, T.K{1n}}],
    [T.Claim{T.V{18n}, T.K{1n}}],
    [T.Claim{T.V{19n}, T.K{1n}}],
    [T.Claim{T.V{20n}, T.K{1n}}],
    [T.Claim{T.V{5n}, T.K{6n}}, T.Claim{T.K{3n}, T.V{3n}}],
    [T.Claim{T.V{5n}, T.K{6n}}, T.Claim{T.V{5n}, T.Plus{T.K{4n}, T.V{6n}}}],
    [T.Claim{T.V{3n}, T.K{2n}}, T.Claim{T.Plus{T.K{3n}, T.V{6n}}, T.V{5n}}],
    [T.Claim{T.V{3n}, T.K{1n}}, T.Claim{T.V{6n}, T.Plus{T.K{2n}, T.V{5n}}}],
    [T.Claim{T.V{3n}, T.K{0n}}, T.Claim{T.V{6n}, T.Plus{T.K{7n}, T.V{5n}}}],
    [T.Claim{T.K{1n}, T.V{3n}}, T.Claim{T.V{5n}, T.K{0n}}],
    [T.Claim{T.K{1n}, T.V{3n}}, T.Claim{T.V{4n}, T.K{0n}}],
    [T.Claim{T.V{19n}, T.K{0n}}, T.Claim{T.V{4n}, T.K{0n}}, T.Claim{T.K{3n}, T.V{3n}}, T.Claim{T.K{1n}, T.V{5n}}],
    [T.Claim{T.K{2n}, T.V{0n}}, T.Claim{T.K{90n}, T.V{11n}}],
    [T.Claim{T.V{14n}, T.Plus{T.K{1400n}, T.Plus{T.V{16n}, T.Plus{T.V{17n}, T.V{18n}}}}}],
    [T.Claim{T.V{14n}, T.Plus{T.K{45n}, T.V{15n}}}],
    [T.Claim{T.K{5n}, T.V{4n}}, T.Claim{T.V{15n}, T.Plus{T.K{38n}, T.Plus{T.Times{45n, T.V{0n}}, T.Plus{T.Times{45n, T.V{1n}}, T.Plus{T.Times{45n, T.V{2n}}, T.Plus{T.Times{45n, T.V{3n}}, T.Plus{T.Times{45n, T.V{4n}}, T.Plus{T.V{11n}, T.Plus{T.V{12n}, T.V{13n}}}}}}}}}}],
    [T.Claim{T.V{4n}, T.K{3n}}, T.Claim{T.K{5n}, T.V{4n}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.Plus{T.V{14n}, T.Times{3n, T.V{5n}}}, T.Plus{T.K{83n}, T.Plus{T.Times{45n, T.V{0n}}, T.Plus{T.Times{45n, T.V{1n}}, T.Plus{T.Times{45n, T.V{2n}}, T.Plus{T.Times{45n, T.V{3n}}, T.Plus{T.Times{45n, T.V{4n}}, T.Plus{T.V{11n}, T.Plus{T.V{12n}, T.Plus{T.V{13n}, T.Times{3n, T.V{19n}}}}}}}}}}}}],
    [T.Claim{T.V{4n}, T.K{4n}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.Plus{T.V{14n}, T.Times{3n, T.V{5n}}}, T.Plus{T.K{38n}, T.Plus{T.Times{45n, T.V{0n}}, T.Plus{T.Times{45n, T.V{1n}}, T.Plus{T.Times{45n, T.V{2n}}, T.Plus{T.Times{45n, T.V{3n}}, T.Plus{T.Times{45n, T.V{4n}}, T.Plus{T.V{11n}, T.Plus{T.V{12n}, T.Plus{T.V{13n}, T.Times{3n, T.V{19n}}}}}}}}}}}}],
    [T.Claim{T.V{4n}, T.K{3n}}, T.Claim{T.K{5n}, T.V{4n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.Plus{T.V{14n}, T.Times{3n, T.V{5n}}}, T.Plus{T.K{83n}, T.Plus{T.Times{45n, T.V{0n}}, T.Plus{T.Times{45n, T.V{1n}}, T.Plus{T.Times{45n, T.V{2n}}, T.Plus{T.Times{45n, T.V{3n}}, T.Plus{T.Times{45n, T.V{4n}}, T.Plus{T.V{11n}, T.Plus{T.V{12n}, T.Plus{T.V{13n}, T.Times{3n, T.V{19n}}}}}}}}}}}}],
    [T.Claim{T.V{4n}, T.K{4n}}, T.Claim{T.K{10n}, T.V{1n}}, T.Claim{T.Plus{T.V{14n}, T.Times{3n, T.V{5n}}}, T.Plus{T.K{38n}, T.Plus{T.Times{45n, T.V{0n}}, T.Plus{T.Times{45n, T.V{1n}}, T.Plus{T.Times{45n, T.V{2n}}, T.Plus{T.Times{45n, T.V{3n}}, T.Plus{T.Times{45n, T.V{4n}}, T.Plus{T.V{11n}, T.Plus{T.V{12n}, T.Plus{T.V{13n}, T.Times{3n, T.V{19n}}}}}}}}}}}}],
    [T.Claim{T.V{4n}, T.K{3n}}, T.Claim{T.K{5n}, T.V{4n}}, T.Claim{T.K{3n}, T.V{3n}}, T.Claim{T.Plus{T.V{14n}, T.Times{3n, T.V{5n}}}, T.Plus{T.K{83n}, T.Plus{T.Times{45n, T.V{0n}}, T.Plus{T.Times{45n, T.V{1n}}, T.Plus{T.Times{45n, T.V{2n}}, T.Plus{T.Times{45n, T.V{3n}}, T.Plus{T.Times{45n, T.V{4n}}, T.Plus{T.V{11n}, T.Plus{T.V{12n}, T.Plus{T.V{13n}, T.Times{3n, T.V{19n}}}}}}}}}}}}],
    [T.Claim{T.V{4n}, T.K{4n}}, T.Claim{T.K{3n}, T.V{3n}}, T.Claim{T.Plus{T.V{14n}, T.Times{3n, T.V{5n}}}, T.Plus{T.K{38n}, T.Plus{T.Times{45n, T.V{0n}}, T.Plus{T.Times{45n, T.V{1n}}, T.Plus{T.Times{45n, T.V{2n}}, T.Plus{T.Times{45n, T.V{3n}}, T.Plus{T.Times{45n, T.V{4n}}, T.Plus{T.V{11n}, T.Plus{T.V{12n}, T.Plus{T.V{13n}, T.Times{3n, T.V{19n}}}}}}}}}}}}],
    [T.Claim{T.V{4n}, T.K{3n}}, T.Claim{T.K{5n}, T.V{4n}}, T.Claim{T.V{5n}, T.K{6n}}, T.Claim{T.Plus{T.V{14n}, T.Times{3n, T.V{5n}}}, T.Plus{T.K{83n}, T.Plus{T.Times{45n, T.V{0n}}, T.Plus{T.Times{45n, T.V{1n}}, T.Plus{T.Times{45n, T.V{2n}}, T.Plus{T.Times{45n, T.V{3n}}, T.Plus{T.Times{45n, T.V{4n}}, T.Plus{T.V{11n}, T.Plus{T.V{12n}, T.Plus{T.V{13n}, T.Times{3n, T.V{19n}}}}}}}}}}}}],
    [T.Claim{T.V{4n}, T.K{4n}}, T.Claim{T.V{5n}, T.K{6n}}, T.Claim{T.Plus{T.V{14n}, T.Times{3n, T.V{5n}}}, T.Plus{T.K{38n}, T.Plus{T.Times{45n, T.V{0n}}, T.Plus{T.Times{45n, T.V{1n}}, T.Plus{T.Times{45n, T.V{2n}}, T.Plus{T.Times{45n, T.V{3n}}, T.Plus{T.Times{45n, T.V{4n}}, T.Plus{T.V{11n}, T.Plus{T.V{12n}, T.Plus{T.V{13n}, T.Times{3n, T.V{19n}}}}}}}}}}}}],
    [T.Claim{T.V{3n}, T.K{0n}}, T.Claim{T.K{2n}, T.V{0n}}, T.Claim{T.Plus{T.V{14n}, T.V{6n}}, T.Plus{T.K{1361n}, T.Plus{T.V{17n}, T.Plus{T.V{18n}, T.Plus{T.V{19n}, T.Plus{T.Times{13n, T.V{7n}}, T.Times{26n, T.V{0n}}}}}}}}],
    [T.Claim{T.V{3n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.K{4n}, T.V{0n}}, T.Claim{T.Plus{T.V{14n}, T.V{6n}}, T.Plus{T.K{1309n}, T.Plus{T.V{17n}, T.Plus{T.V{18n}, T.Plus{T.V{19n}, T.Plus{T.V{11n}, T.Plus{T.Times{13n, T.V{7n}}, T.Times{26n, T.V{0n}}}}}}}}}],
    [T.Claim{T.V{4n}, T.K{0n}}, T.Claim{T.K{2n}, T.V{0n}}, T.Claim{T.Plus{T.V{14n}, T.V{6n}}, T.Plus{T.K{1361n}, T.Plus{T.V{17n}, T.Plus{T.V{18n}, T.Plus{T.V{19n}, T.Plus{T.Times{13n, T.V{7n}}, T.Times{26n, T.V{0n}}}}}}}}],
    [T.Claim{T.V{4n}, T.K{0n}}, T.Claim{T.V{0n}, T.K{1n}}, T.Claim{T.K{4n}, T.V{0n}}, T.Claim{T.Plus{T.V{14n}, T.V{6n}}, T.Plus{T.K{1309n}, T.Plus{T.V{17n}, T.Plus{T.V{18n}, T.Plus{T.V{19n}, T.Plus{T.V{11n}, T.Plus{T.Times{13n, T.V{7n}}, T.Times{26n, T.V{0n}}}}}}}}}],
    [T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.Plus{T.V{2n}, T.V{1n}}, T.K{3n}}, T.Claim{T.K{2n}, T.V{2n}}, T.Claim{T.Plus{T.V{14n}, T.Plus{T.V{10n}, T.Times{6n, T.V{9n}}}}, T.Plus{T.K{1364n}, T.Plus{T.V{16n}, T.Plus{T.V{17n}, T.Plus{T.V{20n}, T.Plus{T.Times{12n, T.V{8n}}, T.Times{24n, T.V{2n}}}}}}}}],
    [T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.Plus{T.V{2n}, T.V{1n}}, T.K{3n}}, T.Claim{T.K{1n}, T.V{2n}}, T.Claim{T.Plus{T.V{14n}, T.Plus{T.V{10n}, T.Times{6n, T.V{9n}}}}, T.Plus{T.K{1357n}, T.Plus{T.V{16n}, T.Plus{T.V{17n}, T.Plus{T.V{20n}, T.Plus{T.Times{12n, T.V{8n}}, T.Times{24n, T.V{2n}}}}}}}}],
    [T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.Plus{T.V{2n}, T.V{1n}}, T.K{3n}}, T.Claim{T.K{2n}, T.V{2n}}, T.Claim{T.K{90n}, T.V{13n}}, T.Claim{T.Plus{T.V{14n}, T.Plus{T.V{10n}, T.Times{6n, T.V{9n}}}}, T.Plus{T.K{1236n}, T.Plus{T.V{16n}, T.Plus{T.V{17n}, T.Plus{T.V{20n}, T.Plus{T.V{13n}, T.Plus{T.Times{12n, T.V{8n}}, T.Times{24n, T.V{2n}}}}}}}}}],
    [T.Claim{T.V{1n}, T.V{2n}}, T.Claim{T.Plus{T.V{2n}, T.V{1n}}, T.K{5n}}, T.Claim{T.V{2n}, T.K{1n}}, T.Claim{T.K{4n}, T.V{2n}}, T.Claim{T.Plus{T.V{14n}, T.Plus{T.V{10n}, T.Times{6n, T.V{9n}}}}, T.Plus{T.K{1316n}, T.Plus{T.V{16n}, T.Plus{T.V{17n}, T.Plus{T.V{20n}, T.Plus{T.V{13n}, T.Plus{T.Times{12n, T.V{8n}}, T.Times{24n, T.V{2n}}}}}}}}}],
    [T.Claim{T.V{2n}, T.V{1n}}, T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}, T.Claim{T.K{2n}, T.V{1n}}, T.Claim{T.Plus{T.V{14n}, T.Plus{T.V{10n}, T.Plus{T.Times{12n, T.V{8n}}, T.Times{6n, T.V{9n}}}}}, T.Plus{T.K{1376n}, T.Plus{T.V{16n}, T.Plus{T.V{18n}, T.Plus{T.V{20n}, T.Times{24n, T.V{1n}}}}}}}],
    [T.Claim{T.V{2n}, T.V{1n}}, T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.K{3n}}, T.Claim{T.K{2n}, T.V{1n}}, T.Claim{T.K{90n}, T.V{12n}}, T.Claim{T.Plus{T.V{14n}, T.Plus{T.V{10n}, T.Plus{T.Times{12n, T.V{8n}}, T.Times{6n, T.V{9n}}}}}, T.Plus{T.K{1328n}, T.Plus{T.V{16n}, T.Plus{T.V{18n}, T.Plus{T.V{20n}, T.Plus{T.V{12n}, T.Times{24n, T.V{1n}}}}}}}}],
    [T.Claim{T.V{2n}, T.V{1n}}, T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.K{5n}}, T.Claim{T.V{1n}, T.K{1n}}, T.Claim{T.K{4n}, T.V{1n}}, T.Claim{T.Plus{T.V{14n}, T.Plus{T.V{10n}, T.Plus{T.Times{12n, T.V{8n}}, T.Times{6n, T.V{9n}}}}}, T.Plus{T.K{1328n}, T.Plus{T.V{16n}, T.Plus{T.V{18n}, T.Plus{T.V{20n}, T.Plus{T.V{12n}, T.Times{24n, T.V{1n}}}}}}}}],
    [T.Claim{T.V{1n}, T.K{2n}}, T.Claim{T.V{2n}, T.K{1n}}, T.Claim{T.K{3n}, T.V{2n}}, T.Claim{T.Plus{T.K{43n}, T.Plus{T.V{10n}, T.Plus{T.Times{6n, T.V{9n}}, T.V{18n}}}}, T.Plus{T.V{13n}, T.Plus{T.V{20n}, T.Times{12n, T.V{8n}}}}}, T.Claim{T.V{14n}, T.Plus{T.K{1340n}, T.Plus{T.V{16n}, T.Plus{T.V{17n}, T.V{18n}}}}}]]

# a top, b top, c top, n top, l top, w top, e low, e top, u low, u top, LA low, LA top, LB low, LB top, LC low, LC top, y bit, z bit, s bit, fa bit, fb bit, fc bit, f4 bit, f6 bit, two n, two e, e3, e2, e1, w0, l0, wet, LA whole, cap, yv, line, line4a, line5a, line4b, line5b, line4n, line5n, line4t, line5t, A1n, A2n, A1l, A2l, C1, C0, C3, C2, B1, B3, B2, C4.
def Sums(+a: Nat, +b: Nat, +c: Nat, +n: Nat, +l: Nat, +w: Nat, +e: Nat, +y: Nat, +z: Nat, +s: Nat, +u: Nat, +la: Nat, +lb: Nat, +lc: Nat, +yy: Nat, +vv: Nat, +fa: Nat, +fb: Nat, +fc: Nat, +f4: Nat, +f6: Nat) -> Data:
  S.Each(bounds(), [a, b, c, n, l, w, e, y, z, s, u, la, lb, lc, yy, vv, fa, fb, fc, f4, f6])

def held_bounds() -> +List<+List<T.Claim>>:
  [[T.Claim{T.V{0n}, T.K{3n}}],
    [T.Claim{T.V{1n}, T.K{3n}}],
    [T.Claim{T.V{2n}, T.K{40n}}],
    [T.Claim{T.V{3n}, T.K{40n}}],
    [T.Claim{T.V{4n}, T.K{12n}}],
    [T.Claim{T.K{1n}, T.V{5n}}],
    [T.Claim{T.V{5n}, T.K{6n}}],
    [T.Claim{T.V{6n}, T.K{1n}}],
    [T.Claim{T.V{7n}, T.K{1n}}],
    [T.Claim{T.V{8n}, T.K{1n}}],
    [T.Claim{T.V{9n}, T.K{1n}}],
    [T.Claim{T.V{10n}, T.K{1n}}],
    [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Plus{T.Times{40n, T.V{1n}}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.Times{2n, T.V{5n}}}}}}, T.Plus{T.K{28n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.Times{2n, T.V{9n}}, T.Times{12n, T.V{6n}}}}}}}],
    [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{0n}}, T.Claim{T.V{4n}, T.K{0n}}, T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Plus{T.Times{40n, T.V{1n}}, T.Plus{T.V{7n}, T.Plus{T.V{8n}, T.Times{2n, T.V{4n}}}}}}, T.Plus{T.K{26n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Times{2n, T.V{10n}}}}}}]]

# mb top, mc top, wb top, wc top, w top, u low, u top, s bit, fb bit, fc bit, f6 bit, f8 bit, soon, room.
def Held(+mb: Nat, +mc: Nat, +wb: Nat, +wc: Nat, +w: Nat, +u: Nat, +s: Nat, +fb: Nat, +fc: Nat, +f6: Nat, +f8: Nat) -> Data:
  S.Each(held_bounds(), [mb, mc, wb, wc, w, u, s, fb, fc, f6, f8])

def sure(b: Bool, h: S.Yes(b)) -> S.Yes(b || False{}):
  match b:
    case True{}:
      {==}
    case False{}:
      h
