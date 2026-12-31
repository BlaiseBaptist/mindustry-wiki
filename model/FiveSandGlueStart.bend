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

# The timers are empty and silicon went last. On numbers: t0 is 0, w turns of others come first, f fills a timer, a visit adds u.
def clock_n(+w: Nat, +x: Nat, +t0: Nat, +f: Nat, +u: Nat, +top: Nat, +turns: Nat, +e0: {0n == t0 : Nat}, +hw: T.Le(1n+w, 1n+top), +hr: T.Le(Nat.mul(1n+top, f), Nat.mul(turns, u)), +e: T.Le(turns, 1n+x)) ->
    M.Both(T.Le(t0, f), M.Both(Tu.Due(t0, w, 1n+x, u, f), M.Both(T.Le(1n, 1n+x), T.Le(t0, f)))):
  %e0 : M.Both(T.Le(_, f), M.Both(Tu.Due(_, w, 1n+x, u, f), M.Both(T.Le(1n, 1n+x), T.Le(_, f))))
  (A.zero_le(f), (A.le_trans(Nat.mul(1n+w, f), Nat.mul(1n+top, f), Nat.mul(1n+x, u), A.mul_le_mul_r(1n+w, 1n+top, f, hw), A.le_trans(Nat.mul(1n+top, f), Nat.mul(turns, u), Nat.mul(1n+x, u), hr, A.mul_le_mul_r(turns, 1n+x, u, e))), (A.zero_le(x), A.zero_le(f))))

def val_0() -> {0n == T.val(0) : Nat}:
  {==}

# The time stays a letter here: the kernel would double 32 times to find that T.val(0) is 0.
def clock_t(+three: Bool, +unit: U32, +full: U32, +time: U32, +x: Nat, +s: C.Speed(unit, full), +e0: {0n == T.val(time) : Nat}, +e: T.Le(C.turns(three), 1n+x)) -> C.Clock(three, unit, full, time, M.Silicon{}, 0n, x, 0n):
  clock_n(Tu.away(three, M.Silicon{}, M.Sand{}), x, T.val(time), T.val(full), T.val(unit), Tu.top(three), C.turns(three), e0, Tu.away_top(three, M.Silicon{}, M.Sand{}), C.round(three, unit, full, s), e)

def clock_arm(+three: Bool, +l: M.Timing, +u: F.Arm, +tu: U32, +x: Nat, +eu: {tu == F.m_time(u) : U32}, +lu: {M.Silicon{} == F.m_last(u) : M.Item}, +zu: {0n == T.val(tu) : Nat}, +e: T.Le(C.turns(three), 1n+x)) ->
    C.Clock(three, P.unit(l), P.full(l), F.m_time(u), F.m_last(u), 0n, x, 0n):
  %eu : C.Clock(three, P.unit(l), P.full(l), _, F.m_last(u), 0n, x, 0n)
  %lu : C.Clock(three, P.unit(l), P.full(l), tu, _, 0n, x, 0n)
  clock_t(three, P.unit(l), P.full(l), tu, x, C.speed(l), zu, e)

# What is known of the empty print, for any two arms: tu, tv their times. Said for a letter in place of what is seen of the print.
def know_new(+l: M.Timing, +n: Nat, +c: Nat, +k9: Nat, +w: Nat, +t: Nat, +u: F.Arm, +v: F.Arm, +tu: U32, +tv: U32, +see: G.See,
    +e: {G.See{0n, 39n, 0n, 0n, 39n, 0n, 0n, 39n, 0n, 0n, 39n, 0n, 0n, 39n, 0n, 0n, Nat.add(k9, 0n), 0n, 0n, t, u, 0n, v, 0n} == see : G.See},
    +eu: {tu == F.m_time(u) : U32}, +ev: {tv == F.m_time(v) : U32}, +lu: {M.Silicon{} == F.m_last(u) : M.Item}, +lv: {M.Silicon{} == F.m_last(v) : M.Item}, +zu: {0n == T.val(tu) : Nat}, +zv: {0n == T.val(tv) : Nat},
    +hn: T.Le(n, 195n), +hc: T.Le(c, 120n), +ht: T.Le(t, 1n)) -> G.Know(l, F.Cold{}, G.Mem{n, c, 16n, 10n, 0n, 0n, w}, see):
  %e : G.Know(l, F.Cold{}, G.Mem{n, c, 16n, 10n, 0n, 0n, w}, _)
  (start_held(n, c, Nat.add(Nat.add(k9, 0n), w), t, hn, hc, ht), (clock_arm(True{}, l, u, tu, 16n, eu, lu, zu, {==}), clock_arm(False{}, l, v, tv, 10n, ev, lv, zv, {==})))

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
  (G.Mem{n2, c2, 16n, 10n, 0n, 0n, w2}, (know_new(Du.f_t(f), n2, c2, k9, w2, M.ones(En5.east_next(En5.six(Du.f_l(f)), 0n)), Nw.arm0(Du.f_l(f), 2n, P.base_six()), Nw.arm0(Du.f_l(f), 8n, P.base_eight()), 0, 0, G.see(Du.f_l(f), Tk.z_in(Nw.new_z(Du.f_l(f)), s, k9)), {==}, {==}, {==}, {==}, {==}, val_0(), val_0(), hn, hc, ones_low(En5.east_next(En5.six(Du.f_l(f)), 0n))),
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

