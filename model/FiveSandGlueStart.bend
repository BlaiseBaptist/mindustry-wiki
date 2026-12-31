import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveBoard.bend as P
import ./FiveDusk.bend as Du
import ./FiveEnd.bend as En5
import ./FiveFacts.bend as Ff
import ./FiveKay.bend as Co
import ./FiveNew.bend as Nw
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

# The start of the print meets the sand half: FiveSeam.Starts for FiveSandGlueSand.Sand.
# Written by explore/other/bend/gluex.py.

# ---- On numbers ----

# The empty print: no sand, 39 steps left everywhere, nobody visited, O brings nothing in the first tick.
def start_main(+n: Nat, +c: Nat, +h0: T.Le(n, 195n), +h1: T.Le(c, 120n)) -> M.Both(T.Le(Nat.add(n, c), 1225n), M.Both(T.Le(Nat.add(Nat.add(n, c), 16n), Nat.add(1165n, Nat.add(Nat.mul(20n, 0n), Nat.add(39n, 0n)))), M.Both(T.Le(Nat.add(Nat.add(n, c), 10n), Nat.add(1165n, Nat.add(Nat.mul(20n, 0n), Nat.add(39n, 0n)))), T.Le(Nat.add(Nat.add(Nat.add(n, c), 16n), 10n), Nat.add(Nat.add(1105n, Nat.add(Nat.mul(20n, 0n), Nat.add(39n, 0n))), Nat.add(Nat.mul(20n, 0n), Nat.add(39n, 0n))))))):
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{1225n}}, [T.Claim{T.V{0n}, T.K{195n}}, T.Claim{T.V{1n}, T.K{120n}}], [n, c], (h0, (h1, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{16n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.K{0n}}, T.Plus{T.K{39n}, T.K{0n}}}}}, [T.Claim{T.V{0n}, T.K{195n}}, T.Claim{T.V{1n}, T.K{120n}}], [n, c], (h0, (h1, Unit{})), {==}), (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{10n}}, T.Plus{T.K{1165n}, T.Plus{T.Times{20n, T.K{0n}}, T.Plus{T.K{39n}, T.K{0n}}}}}, [T.Claim{T.V{0n}, T.K{195n}}, T.Claim{T.V{1n}, T.K{120n}}], [n, c], (h0, (h1, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{16n}}, T.K{10n}}, T.Plus{T.Plus{T.K{1105n}, T.Plus{T.Times{20n, T.K{0n}}, T.Plus{T.K{39n}, T.K{0n}}}}, T.Plus{T.Times{20n, T.K{0n}}, T.Plus{T.K{39n}, T.K{0n}}}}}, [T.Claim{T.V{0n}, T.K{195n}}, T.Claim{T.V{1n}, T.K{120n}}], [n, c], (h0, (h1, Unit{})), {==}))))

def start_count(+n: Nat, +k: Nat, +h0: T.Le(n, 195n)) -> T.Le(n, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, 0n), Nat.add(39n, 0n)), Nat.add(Nat.mul(20n, 0n), Nat.add(39n, 0n))), Nat.add(Nat.mul(20n, 0n), Nat.add(39n, 0n))), Nat.add(Nat.mul(20n, 0n), Nat.add(39n, 0n))), Nat.add(Nat.mul(20n, 0n), Nat.add(39n, 0n))), Nat.mul(20n, 0n)), Nat.mul(20n, k)), 40n)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.K{0n}}, T.Plus{T.K{39n}, T.K{0n}}}, T.Plus{T.Times{20n, T.K{0n}}, T.Plus{T.K{39n}, T.K{0n}}}}, T.Plus{T.Times{20n, T.K{0n}}, T.Plus{T.K{39n}, T.K{0n}}}}, T.Plus{T.Times{20n, T.K{0n}}, T.Plus{T.K{39n}, T.K{0n}}}}, T.Plus{T.Times{20n, T.K{0n}}, T.Plus{T.K{39n}, T.K{0n}}}}, T.Times{20n, T.K{0n}}}, T.Times{20n, T.V{1n}}}, T.K{40n}}}, [T.Claim{T.V{0n}, T.K{195n}}], [n, k], (h0, Unit{}), {==})

def start_arm(+n: Nat, +h0: T.Le(n, 195n)) -> T.Le(Nat.mul(2n, n), Nat.add(Nat.add(Nat.add(Nat.mul(2n, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, 0n), Nat.add(39n, 0n)), Nat.add(Nat.mul(20n, 0n), Nat.add(39n, 0n))), Nat.add(Nat.mul(20n, 0n), Nat.add(39n, 0n))), Nat.add(Nat.mul(20n, 0n), Nat.add(39n, 0n))), Nat.add(Nat.mul(20n, 0n), Nat.add(39n, 0n)))), Nat.mul(40n, 0n)), 620n), Nat.mul(10n, 0n))):
  T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.Plus{T.Plus{T.Plus{T.Times{2n, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.K{0n}}, T.Plus{T.K{39n}, T.K{0n}}}, T.Plus{T.Times{20n, T.K{0n}}, T.Plus{T.K{39n}, T.K{0n}}}}, T.Plus{T.Times{20n, T.K{0n}}, T.Plus{T.K{39n}, T.K{0n}}}}, T.Plus{T.Times{20n, T.K{0n}}, T.Plus{T.K{39n}, T.K{0n}}}}, T.Plus{T.Times{20n, T.K{0n}}, T.Plus{T.K{39n}, T.K{0n}}}}}, T.Times{40n, T.K{0n}}}, T.K{620n}}, T.Times{10n, T.K{0n}}}}, [T.Claim{T.Times{2n, T.V{0n}}, T.Times{2n, T.K{195n}}}], [n], (A.mul_le_mul_l(2n, n, 195n, h0), Unit{}), {==})

def start_open(+n: Nat, +h0: T.Le(n, 195n)) -> T.Le(n, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, 0n), Nat.add(39n, 0n)), Nat.add(Nat.mul(20n, 0n), Nat.add(39n, 0n))), Nat.add(Nat.mul(20n, 0n), Nat.add(39n, 0n))), Nat.add(Nat.mul(20n, 0n), Nat.add(39n, 0n))), Nat.add(Nat.mul(20n, 0n), Nat.add(39n, 0n))), 40n), Nat.mul(20n, 0n)), Nat.mul(10n, 0n))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.K{0n}}, T.Plus{T.K{39n}, T.K{0n}}}, T.Plus{T.Times{20n, T.K{0n}}, T.Plus{T.K{39n}, T.K{0n}}}}, T.Plus{T.Times{20n, T.K{0n}}, T.Plus{T.K{39n}, T.K{0n}}}}, T.Plus{T.Times{20n, T.K{0n}}, T.Plus{T.K{39n}, T.K{0n}}}}, T.Plus{T.Times{20n, T.K{0n}}, T.Plus{T.K{39n}, T.K{0n}}}}, T.K{40n}}, T.Times{20n, T.K{0n}}}, T.Times{10n, T.K{0n}}}}, [T.Claim{T.V{0n}, T.K{195n}}], [n], (h0, Unit{}), {==})

def start_full(+n: Nat, +h0: T.Le(n, 195n)) -> T.Le(n, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, 0n), Nat.add(39n, 0n)), Nat.add(Nat.mul(20n, 0n), Nat.add(39n, 0n))), Nat.add(Nat.mul(20n, 0n), Nat.add(39n, 0n))), Nat.add(Nat.mul(20n, 0n), Nat.add(39n, 0n))), Nat.add(Nat.mul(20n, 0n), Nat.add(39n, 0n))), 40n), Nat.mul(10n, 4n))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.K{0n}}, T.Plus{T.K{39n}, T.K{0n}}}, T.Plus{T.Times{20n, T.K{0n}}, T.Plus{T.K{39n}, T.K{0n}}}}, T.Plus{T.Times{20n, T.K{0n}}, T.Plus{T.K{39n}, T.K{0n}}}}, T.Plus{T.Times{20n, T.K{0n}}, T.Plus{T.K{39n}, T.K{0n}}}}, T.Plus{T.Times{20n, T.K{0n}}, T.Plus{T.K{39n}, T.K{0n}}}}, T.K{40n}}, T.Times{10n, T.K{4n}}}}, [T.Claim{T.V{0n}, T.K{195n}}], [n], (h0, Unit{}), {==})

def start_held(+n: Nat, +c: Nat, +k: Nat, +t: Nat, +h0: T.Le(n, 195n), +h1: T.Le(c, 120n), +ht: T.Le(t, 1n)) -> H.Held(n, c, 16n, 10n, 0n, 0n, 0n, 39n, 0n, 0n, 39n, 0n, 0n, 39n, 0n, 0n, 39n, 0n, 0n, 39n, 0n, 0n, k, 0n, 4n, t):
  ((start_main(n, c, h0, h1), (({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, (ht, {==})))))))), (start_count(n, k, h0), (Inr{({==}, start_arm(n, h0))}, Inl{(start_open(n, h0), start_full(n, h0))})))), (({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, ({==}, {==})))))))))))))))), (h1, ({==}, {==}))))

def ones_low(b: Bool) -> T.Le(M.ones(b), 1n):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

# ---- The clocks ----

# The timers are empty and silicon went last.
def clock_0(+three: Bool, +unit: U32, +full: U32, +x: Nat, +s: C.Speed(unit, full), +e: T.Le(C.turns(three), 1n+x)) -> C.Clock(three, unit, full, 0, M.Silicon{}, 0n, x, 0n):
  (A.zero_le(T.val(full)), (A.le_trans(Nat.mul(1n+Tu.away(three, M.Silicon{}, M.Sand{}), T.val(full)), Nat.mul(1n+Tu.top(three), T.val(full)), Nat.mul(1n+x, T.val(unit)),
      A.mul_le_mul_r(1n+Tu.away(three, M.Silicon{}, M.Sand{}), 1n+Tu.top(three), T.val(full), Tu.away_top(three, M.Silicon{}, M.Sand{})),
      A.le_trans(Nat.mul(1n+Tu.top(three), T.val(full)), Nat.mul(C.turns(three), T.val(unit)), Nat.mul(1n+x, T.val(unit)), C.round(three, unit, full, s), A.mul_le_mul_r(C.turns(three), 1n+x, T.val(unit), e))),
    (A.zero_le(x), A.zero_le(T.val(full)))))

# ---- The books ----

def fit_195(+o: Nat, +p: Nat, +ddp: Nat, +h0: T.Le(o, Nat.mul(5n, p))) -> T.Le(Nat.add(Nat.mul(195n, p), o), Nat.add(Nat.mul(195n, p), Nat.add(Nat.mul(5n, p), ddp))):
  T.lin(T.Claim{T.Plus{T.Times{195n, T.V{0n}}, T.V{1n}}, T.Plus{T.Times{195n, T.V{0n}}, T.Plus{T.Times{5n, T.V{0n}}, T.V{2n}}}}, [T.Claim{T.V{1n}, T.Times{5n, T.V{0n}}}], [p, o, ddp], (h0, Unit{}), {==})

def due_195(+o: Nat, +p: Nat, +xp: Nat, +ddp: Nat, +h: Nat, +h0: T.Le(o, Nat.mul(5n, p)), +h1: T.Le(Nat.mul(195n, p), xp)) -> T.Le(Nat.add(Nat.mul(195n, p), o), Nat.add(Nat.add(Nat.add(xp, Nat.mul(25n, p)), ddp), h)):
  T.lin(T.Claim{T.Plus{T.Times{195n, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.Times{25n, T.V{0n}}}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.V{1n}, T.Times{5n, T.V{0n}}}, T.Claim{T.Times{195n, T.V{0n}}, T.V{2n}}], [p, o, xp, ddp, h], (h0, (h1, Unit{})), {==})

def x_195(+k9: Nat) -> T.Le(195n, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, 0n), 39n), Nat.mul(20n, 0n)), 39n), Nat.mul(20n, 0n)), 39n), Nat.mul(20n, 0n)), 39n), Nat.mul(20n, 0n)), 39n), Nat.mul(20n, 0n)), Nat.mul(20n, Nat.add(k9, 0n)))):
  T.lin(T.Claim{T.K{195n}, T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Plus{T.Times{20n, T.K{0n}}, T.K{39n}}, T.Times{20n, T.K{0n}}}, T.K{39n}}, T.Times{20n, T.K{0n}}}, T.K{39n}}, T.Times{20n, T.K{0n}}}, T.K{39n}}, T.Times{20n, T.K{0n}}}, T.K{39n}}, T.Times{20n, T.K{0n}}}, T.Times{20n, T.Plus{T.V{0n}, T.K{0n}}}}}, [], [k9], Unit{}, {==})

def start_3(+dd: Nat, +f: Du.Fix, +m: Nat, +o: Nat, +s: F.Strip, +k9: Nat, +hs: Nat, +r: Nat, +m1: T.Le(1n, m), +ho: T.Le(o, Nat.mul(5n, m)), +h5: T.Le(hs, Nat.mul(5n, Nat.mul(m, 20n))), +hr: T.Le(r, Nat.mul(120n, m)), +n2: Nat, +hn: T.Le(n2, 195n), +nc: T.Le(Nat.add(Nat.mul(195n, m), o), Nat.add(Nat.mul(n2, m), Nat.add(Nat.mul(5n, m), Nat.mul(dd, m)))), +ns: St.OneOf(T.Le(n2, 0n), T.Le(Nat.add(1n, Nat.add(Nat.mul(n2, m), Nat.add(Nat.mul(5n, m), Nat.mul(dd, m)))), Nat.add(Nat.add(Nat.mul(195n, m), o), m))), +w2: Nat, +wa: T.Le(Nat.mul(w2, Nat.mul(m, 20n)), hs), +wb: T.Le(Nat.add(1n, hs), Nat.add(Nat.mul(w2, Nat.mul(m, 20n)), Nat.mul(m, 20n))), +k: Sigma<&2, &2, Nat, +c2 => M.Both(T.Le(c2, 120n), M.Both(T.Le(Nat.add(Nat.add(Nat.mul(195n, m), o), r), Nat.add(Nat.mul(c2, m), Nat.add(Nat.mul(n2, m), Nat.add(Nat.mul(5n, m), Nat.mul(dd, m))))), St.OneOf(T.Le(c2, 0n), T.Le(Nat.add(1n, Nat.add(Nat.mul(c2, m), Nat.add(Nat.mul(n2, m), Nat.add(Nat.mul(5n, m), Nat.mul(dd, m))))), Nat.add(Nat.add(Nat.add(Nat.mul(195n, m), o), r), m)))))>) -> Sigma<&2, &2, G.Mem, +h => Sg.Good(dd, f, m, F.Cold{}, Tk.z_in(Nw.new_z(Du.f_l(f)), s, k9), Nat.add(Nat.mul(195n, m), o), hs, r, h)>:
  (+c2, +k0) = k
  (+hc, +k1) = k0
  (+cc, +k2) = k1
  (G.Mem{n2, c2, 16n, 10n, 0n, 0n, w2}, ((start_held(n2, c2, Nat.add(Nat.add(k9, 0n), w2), M.ones(En5.east_next(En5.six(Du.f_l(f)), 0n)), hn, hc, ones_low(En5.east_next(En5.six(Du.f_l(f)), 0n))), (clock_0(True{}, P.unit(Du.f_t(f)), P.full(Du.f_t(f)), 16n, C.speed(Du.f_t(f)), {==}), clock_0(False{}, P.unit(Du.f_t(f)), P.full(Du.f_t(f)), 10n, C.speed(Du.f_t(f)), {==}))),
    (Ng.open_a(Nat.mul(195n, m), o, Nat.mul(n2, m), m, Nat.mul(dd, m), nc), (due_195(o, m, Nat.mul(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, 0n), 39n), Nat.mul(20n, 0n)), 39n), Nat.mul(20n, 0n)), 39n), Nat.mul(20n, 0n)), 39n), Nat.mul(20n, 0n)), 39n), Nat.mul(20n, 0n)), Nat.mul(20n, Nat.add(k9, 0n))), m), Nat.mul(dd, m), hs, ho, A.mul_le_mul_r(195n, Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.add(Nat.mul(20n, 0n), 39n), Nat.mul(20n, 0n)), 39n), Nat.mul(20n, 0n)), 39n), Nat.mul(20n, 0n)), 39n), Nat.mul(20n, 0n)), 39n), Nat.mul(20n, 0n)), Nat.mul(20n, Nat.add(k9, 0n))), m, x_195(k9))), (Ng.open_e(dd, m, Nat.mul(195n, m), o, n2, ns), (wa, (wb, (h5, Ng.open_c(Nat.mul(195n, m), o, r, Nat.mul(c2, m), Nat.mul(n2, m), m, Nat.mul(dd, m), cc)))))))))

def start_2(+dd: Nat, +f: Du.Fix, +m: Nat, +o: Nat, +s: F.Strip, +k9: Nat, +hs: Nat, +r: Nat, +m1: T.Le(1n, m), +ho: T.Le(o, Nat.mul(5n, m)), +h5: T.Le(hs, Nat.mul(5n, Nat.mul(m, 20n))), +hr: T.Le(r, Nat.mul(120n, m)), +n2: Nat, +hn: T.Le(n2, 195n), +nc: T.Le(Nat.add(Nat.mul(195n, m), o), Nat.add(Nat.mul(n2, m), Nat.add(Nat.mul(5n, m), Nat.mul(dd, m)))), +ns: St.OneOf(T.Le(n2, 0n), T.Le(Nat.add(1n, Nat.add(Nat.mul(n2, m), Nat.add(Nat.mul(5n, m), Nat.mul(dd, m)))), Nat.add(Nat.add(Nat.mul(195n, m), o), m))), +k: Sigma<&2, &2, Nat, +w2 => M.Both(T.Le(w2, 5n), M.Both(T.Le(Nat.mul(w2, Nat.mul(m, 20n)), hs), T.Le(Nat.add(1n, hs), Nat.add(Nat.mul(w2, Nat.mul(m, 20n)), Nat.mul(m, 20n)))))>) -> Sigma<&2, &2, G.Mem, +h => Sg.Good(dd, f, m, F.Cold{}, Tk.z_in(Nw.new_z(Du.f_l(f)), s, k9), Nat.add(Nat.mul(195n, m), o), hs, r, h)>:
  (+w2, +k0) = k
  (+k1, +k2) = k0
  (+wa, +wb) = k2
  start_3(dd, f, m, o, s, k9, hs, r, m1, ho, h5, hr, n2, hn, nc, ns, w2, wa, wb, Bk.least_at(120n, m, Nat.add(Nat.mul(n2, m), Nat.add(Nat.mul(5n, m), Nat.mul(dd, m))), Nat.add(Nat.add(Nat.mul(195n, m), o), r), Ng.fit_c(Nat.mul(195n, m), o, Nat.mul(n2, m), m, Nat.mul(dd, m), r, nc, hr)))

def start_1(+dd: Nat, +f: Du.Fix, +m: Nat, +o: Nat, +s: F.Strip, +k9: Nat, +hs: Nat, +r: Nat, +m1: T.Le(1n, m), +ho: T.Le(o, Nat.mul(5n, m)), +h5: T.Le(hs, Nat.mul(5n, Nat.mul(m, 20n))), +hr: T.Le(r, Nat.mul(120n, m)), +k: Sigma<&2, &2, Nat, +n2 => M.Both(T.Le(n2, 195n), M.Both(T.Le(Nat.add(Nat.mul(195n, m), o), Nat.add(Nat.mul(n2, m), Nat.add(Nat.mul(5n, m), Nat.mul(dd, m)))), St.OneOf(T.Le(n2, 0n), T.Le(Nat.add(1n, Nat.add(Nat.mul(n2, m), Nat.add(Nat.mul(5n, m), Nat.mul(dd, m)))), Nat.add(Nat.add(Nat.mul(195n, m), o), m)))))>) -> Sigma<&2, &2, G.Mem, +h => Sg.Good(dd, f, m, F.Cold{}, Tk.z_in(Nw.new_z(Du.f_l(f)), s, k9), Nat.add(Nat.mul(195n, m), o), hs, r, h)>:
  (+n2, +k0) = k
  (+hn, +k1) = k0
  (+nc, +ns) = k1
  start_2(dd, f, m, o, s, k9, hs, r, m1, ho, h5, hr, n2, hn, nc, ns, Ng.floor(m, hs, m1, h5))

def start_all(+dd: Nat, +f: Du.Fix, +m: Nat, +o: Nat, +s: F.Strip, +k9: Nat, +hs: Nat, +r: Nat, +m1: T.Le(1n, m), +ho: T.Le(o, Nat.mul(5n, m)), +h5: T.Le(hs, Nat.mul(5n, Nat.mul(m, 20n))), +hr: T.Le(r, Nat.mul(120n, m))) -> Sigma<&2, &2, G.Mem, +h => Sg.Good(dd, f, m, F.Cold{}, Tk.z_in(Nw.new_z(Du.f_l(f)), s, k9), Nat.add(Nat.mul(195n, m), o), hs, r, h)>:
  start_1(dd, f, m, o, s, k9, hs, r, m1, ho, h5, hr, Bk.least_at(195n, m, Nat.add(Nat.mul(5n, m), Nat.mul(dd, m)), Nat.add(Nat.mul(195n, m), o), fit_195(o, m, Nat.mul(dd, m), ho)))

def low_h(+f: Du.Fix, +m: Nat, +o: Nat, +b: F.Beat, +ck: Nat, +z: F.Z, +gc: Nat, +gs: Nat, +k8: Nat, +s: F.Strip, +woke: Bool, +k9: Nat, +hc: Nat, +hs: Nat, +fe: Sm.Fed(f, m, o, b, ck, z, gc, gs, Sm.Feed{k8, s, woke, k9, hc, hs})) -> T.Le(hs, Nat.mul(5n, Nat.mul(m, 20n))):
  (+f0, +r0) = fe
  (+f1, +r1) = r0
  (+f2, +f3) = r1
  (+f4, +f5) = f3
  f4

# ---- The seam ----

def starts_r(h: Sm.Feed, +dd: Nat, +r: Nat, +f: Du.Fix, +m: Nat, +owed: Nat, +p: Sm.Par(Sm.begun(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), Nat.mul(195n, m), h)), +fed: Sm.Fed(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), 0n, 0n, h), +hr: T.Le(r, Nat.mul(120n, m))) -> Sg.SandR(dd, r, Sm.begun(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), Nat.mul(195n, m), h)):
  match h:
    case Sm.Feed{+k8, +s, +woke, +k9, +hc, +hs}:
      (+firm, +p1) = p
      (+m1, +p2) = p1
      (+ho, +p3) = p2
      start_all(dd, f, m, owed, s, k9, hs, r, m1, ho, low_h(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), 0n, 0n, k8, s, woke, k9, hc, hs, fed), hr)

# FiveSeam.Starts for Sand: the room of coal is at most 120 m at the start.
def sand_starts(~room: Sm.Spot -> Nat, +dd: Nat, +f: Du.Fix, +m: Nat, +owed: Nat, +h: Sm.Feed, +p: Sm.Par(Sm.begun(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), Nat.mul(195n, m), h)), +fed: Sm.Fed(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), 0n, 0n, h), +hr: T.Le(room(Sm.begun(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), Nat.mul(195n, m), h)), Nat.mul(120n, m))) -> Sg.Sand(~room, dd, Sm.begun(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), Nat.mul(195n, m), h)):
  starts_r(h, dd, room(Sm.begun(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), Nat.mul(195n, m), h)), f, m, owed, p, fed, hr)

