import Base
import ./Arith.bend as A
import ./Drift.bend as D
import ./GenLaw.bend as GL
import ./Machine.bend as M
import ./PlastClock.bend as C
import ./PlastSums.bend as S
import ./Timing.bend as T

# What two plastanium compressors have done for what was asked.
# Written by explore/plast/proof/pre.py from cash.src.
#
# k: a tick's work of one of them. base: all that was asked for so far. d: how much of it
# isn't worked off. la, lb: ticks left of the crafts. s: plastanium made. ws: ticks worked
# up to the last tick, both counted. q, p: a craft's progress before the tick and now.
# f: 1 if the compressor still has its turn in this tick, else 0.

def Paid(+k: Nat, +base: Nat, +la: Nat, +lb: Nat, +d: Nat, +s: Nat) -> Data:
  T.Le(Nat.add(base, Nat.add(Nat.mul(la, k), Nat.mul(lb, k))), Nat.add(d, Nat.add(Nat.mul(60n, Nat.mul(s, k)), Nat.mul(120n, k))))

# What it worked in this tick.
def part(f: Nat, +q: U32, +p: U32) -> Nat:
  match f:
    case 0n:
      C.worked(q, p)
    case 1n+x:
      0n

def Same(f: Nat, +q: U32, +p: U32) -> Data:
  match f:
    case 0n:
      Unit
    case 1n+x:
      {q == p : U32}

def Toiled(+k: Nat, +base: Nat, +d: Nat, +x: Nat, +y: Nat, +ws: Nat) -> Data:
  T.Le(base, Nat.add(d, Nat.mul(Nat.add(x, Nat.add(y, ws)), k)))

def Pay(t: M.Timing, +k: Nat, +base: Nat, +la: Nat, +lb: Nat, +d: Nat, +s: Nat, +ws: Nat, +q: U32, +p: U32, +f: Nat, +q1: U32, +p1: U32, +f1: Nat) -> Data:
  match t:
    case M.Nominal{}:
      Paid(k, base, la, lb, d, s)
    case M.Float{}:
      M.Both(M.Both(Same(f, q, p), Same(f1, q1, p1)), Toiled(k, base, d, part(f, q, p), part(f1, q1, p1), ws))

def toil_open(+k: Nat, +x: Nat, +y: Nat, +ws: Nat) -> {Nat.mul(Nat.add(x, Nat.add(y, ws)), k) == Nat.add(Nat.mul(x, k), Nat.add(Nat.mul(y, k), Nat.mul(ws, k))) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.add(x, Nat.add(y, ws)), k), Nat.add(Nat.mul(x, k), Nat.mul(Nat.add(y, ws), k)), Nat.add(Nat.mul(x, k), Nat.add(Nat.mul(y, k), Nat.mul(ws, k))),
    D.times_add(x, Nat.add(y, ws), k), (%D.times_add(y, ws, k) : {Nat.add(Nat.mul(x, k), Nat.mul(Nat.add(y, ws), k)) == Nat.add(Nat.mul(x, k), _) : Nat}
      {==}))

def toil_in(+k: Nat, +base: Nat, +d: Nat, +x: Nat, +y: Nat, +ws: Nat, h: Toiled(k, base, d, x, y, ws)) -> T.Le(base, Nat.add(d, Nat.add(Nat.mul(x, k), Nat.add(Nat.mul(y, k), Nat.mul(ws, k))))):
  %toil_open(k, x, y, ws) : T.Le(base, Nat.add(d, _))
  h

def toil_out(+k: Nat, +base: Nat, +d: Nat, +x: Nat, +y: Nat, +ws: Nat, h: T.Le(base, Nat.add(d, Nat.add(Nat.mul(x, k), Nat.add(Nat.mul(y, k), Nat.mul(ws, k)))))) -> Toiled(k, base, d, x, y, ws):
  %Equal.sym(Nat, Nat.mul(Nat.add(x, Nat.add(y, ws)), k), Nat.add(Nat.mul(x, k), Nat.add(Nat.mul(y, k), Nat.mul(ws, k))), toil_open(k, x, y, ws)) : T.Le(base, Nat.add(d, _))
  h

def toil_swap(+k: Nat, +base: Nat, +d: Nat, +x: Nat, +y: Nat, +ws: Nat, h: Toiled(k, base, d, x, y, ws)) -> Toiled(k, base, d, y, x, ws):
  toil_out(k, base, d, y, x, ws, T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{3n}, T.Plus{T.V{2n}, T.V{4n}}}}}], [base, d, Nat.mul(y, k), Nat.mul(x, k), Nat.mul(ws, k)], (toil_in(k, base, d, x, y, ws, h), Unit{}), {==}))

def pay_swap(t: M.Timing, +k: Nat, +base: Nat, +la: Nat, +lb: Nat, +d: Nat, +s: Nat, +ws: Nat, +q: U32, +p: U32, +f: Nat, +q1: U32, +p1: U32, +f1: Nat, h: Pay(t, k, base, la, lb, d, s, ws, q, p, f, q1, p1, f1)) -> Pay(t, k, base, lb, la, d, s, ws, q1, p1, f1, q, p, f):
  match t:
    case M.Nominal{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Times{60n, T.V{4n}}, T.Times{120n, T.V{5n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}, T.Plus{T.V{3n}, T.Plus{T.Times{60n, T.V{4n}}, T.Times{120n, T.V{5n}}}}}], [base, Nat.mul(lb, k), Nat.mul(la, k), d, Nat.mul(s, k), k], (h, Unit{}), {==})
    case M.Float{}:
      ((a, b), c) = h
      ((b, a), toil_swap(k, base, d, part(f, q, p), part(f1, q1, p1), ws, c))

# ---- A compressor's turn ----

def toil_more(+k: Nat, +base: Nat, +d: Nat, +x: Nat, +y: Nat, +ws: Nat, h: Toiled(k, base, d, 0n, y, ws)) -> Toiled(k, base, d, x, y, ws):
  toil_out(k, base, d, x, y, ws, T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{0n}, T.Plus{T.V{3n}, T.V{4n}}}}}], [base, d, Nat.mul(x, k), Nat.mul(y, k), Nat.mul(ws, k)], (toil_in(k, base, d, 0n, y, ws, h), Unit{}), {==}))

# Without work.
def pay_wait(t: M.Timing, +k: Nat, +base: Nat, +la: Nat, +lb: Nat, +d: Nat, +s: Nat, +ws: Nat, +q: U32, +p: U32, +q1: U32, +p1: U32, +f1: Nat, h: Pay(t, k, base, la, lb, d, s, ws, q, p, 1n, q1, p1, f1)) -> Pay(t, k, base, la, lb, d, s, ws, q, p, 0n, q1, p1, f1):
  match t:
    case M.Nominal{}:
      h
    case M.Float{}:
      ((same, b), c) = h
      ((Unit{}, b), toil_more(k, base, d, C.worked(q, p), part(f1, q1, p1), ws, c))

def toil_work(+k: Nat, +base: Nat, +d: Nat, +v: Nat, +y: Nat, +ws: Nat, +le: T.Le(d, Nat.add(v, Nat.mul(1n, k))), h: Toiled(k, base, d, 0n, y, ws)) -> Toiled(k, base, v, 1n, y, ws):
  toil_out(k, base, v, 1n, y, ws, T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Times{1n, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.Plus{T.K{0n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Claim{T.V{5n}, T.Plus{T.V{1n}, T.Times{1n, T.V{2n}}}}], [base, v, k, Nat.mul(y, k), Nat.mul(ws, k), d], (toil_in(k, base, d, 0n, y, ws, h), (le, Unit{})), {==}))

def toil_worked(+k: Nat, +base: Nat, +d: Nat, +v: Nat, +y: Nat, +ws: Nat, +q: U32, +p: U32, +p2: U32, +le: T.Le(d, Nat.add(v, Nat.mul(1n, k))), +e: {GL.paced(8947849, 536870912, p) == p2 : U32}, +same: {q == p : U32}, h: Toiled(k, base, d, 0n, y, ws)) ->
    Toiled(k, base, v, C.worked(q, p2), y, ws):
  %Equal.sym(U32, q, p, same) : Toiled(k, base, v, C.worked(_, p2), y, ws)
  %Equal.sym(Nat, C.worked(p, p2), 1n, C.one_step(p, p2, e)) : Toiled(k, base, v, _, y, ws)
  toil_work(k, base, d, v, y, ws, le, h)

# A tick of work that doesn't end the craft, of the ticks that were left.
def pay_work(t: M.Timing, +k: Nat, +base: Nat, +c: Nat, +lb: Nat, +d: Nat, +v: Nat, +s: Nat, +ws: Nat, +q: U32, +p: U32, +q1: U32, +p1: U32, +f1: Nat, +le: T.Le(d, Nat.add(v, Nat.mul(1n, k))), +e: M.Yes(U32.is_lt(C.stepped(t, p), C.full(t))),
  h: Pay(t, k, base, 1n+c, lb, d, s, ws, q, p, 1n, q1, p1, f1)) -> Pay(t, k, base, c, lb, v, s, ws, q, C.cut(C.stepped(t, p)), 0n, q1, p1, f1):
  match t:
    case M.Nominal{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Times{60n, T.V{4n}}, T.Times{120n, T.V{5n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{5n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.V{6n}, T.Plus{T.Times{60n, T.V{4n}}, T.Times{120n, T.V{5n}}}}}, T.Claim{T.V{6n}, T.Plus{T.V{3n}, T.Times{1n, T.V{5n}}}}], [base, Nat.mul(c, k), Nat.mul(lb, k), v, Nat.mul(s, k), k, d], (h, (le, Unit{})), {==})
    case M.Float{}:
      ((same, b), c2) = h
      ((Unit{}, b), toil_worked(k, base, d, v, part(f1, q1, p1), ws, q, p, C.cut(C.stepped(M.Float{}, p)), le, C.paced_on(p, e), same, c2))

# One more than that: under Float only.
def pay_late(t: M.Timing, +k: Nat, +base: Nat, +la: Nat, +lb: Nat, +d: Nat, +v: Nat, +s: Nat, +ws: Nat, +q: U32, +p: U32, +q1: U32, +p1: U32, +f1: Nat, +le: T.Le(d, Nat.add(v, Nat.mul(1n, k))), +e: M.Yes(U32.is_lt(C.stepped(t, p), C.full(t))), +its: {t == M.Float{} : M.Timing},
  h: Pay(t, k, base, la, lb, d, s, ws, q, p, 1n, q1, p1, f1)) -> Pay(t, k, base, la, lb, v, s, ws, q, C.cut(C.stepped(t, p)), 0n, q1, p1, f1):
  match t:
    case M.Nominal{}:
      Empty.absurd(Pay(M.Nominal{}, k, base, la, lb, v, s, ws, q, C.cut(C.stepped(M.Nominal{}, p)), 0n, q1, p1, f1), A.false_true(Equal.cong(M.Timing, Bool, x => S.is_float(x), M.Nominal{}, M.Float{}, its)))
    case M.Float{}:
      ((same, b), c2) = h
      ((Unit{}, b), toil_worked(k, base, d, v, part(f1, q1, p1), ws, q, p, C.cut(C.stepped(M.Float{}, p)), le, C.paced_on(p, e), same, c2))

# The tick that ends it.
def pay_over(t: M.Timing, +k: Nat, +base: Nat, +lb: Nat, +d: Nat, +v: Nat, +s: Nat, +ws: Nat, +q: U32, +p: U32, +q1: U32, +p1: U32, +f1: Nat, +le: T.Le(d, Nat.add(v, Nat.mul(1n, k))), +e: M.No(U32.is_lt(C.stepped(t, p), C.full(t))),
  h: Pay(t, k, base, 1n, lb, d, s, ws, q, p, 1n, q1, p1, f1)) -> Pay(t, k, base, 60n, lb, v, 1n+s, ws, q, C.cut((C.stepped(t, p) - C.full(t) : U32)), 0n, q1, p1, f1):
  match t:
    case M.Nominal{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{60n, T.V{1n}}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Times{60n, T.Plus{T.V{1n}, T.V{4n}}}, T.Times{120n, T.V{1n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{1n, T.V{1n}}, T.V{2n}}}, T.Plus{T.V{5n}, T.Plus{T.Times{60n, T.V{4n}}, T.Times{120n, T.V{1n}}}}}, T.Claim{T.V{5n}, T.Plus{T.V{3n}, T.Times{1n, T.V{1n}}}}], [base, k, Nat.mul(lb, k), v, Nat.mul(s, k), d], (h, (le, Unit{})), {==})
    case M.Float{}:
      ((same, b), c2) = h
      ((Unit{}, b), toil_worked(k, base, d, v, part(f1, q1, p1), ws, q, p, C.cut((C.stepped(M.Float{}, p) - 536870912 : U32)), le, C.paced_over(p, e), same, c2))

# Counted another way.
def pay_count(t: M.Timing, +k: Nat, +base: Nat, +la: Nat, +lb: Nat, +d: Nat, +s: Nat, +ws: Nat, +q: U32, +p: U32, +f: Nat, +q1: U32, +p1: U32, +f1: Nat, +s2: Nat, +le: T.Le(s, s2), h: Pay(t, k, base, la, lb, d, s, ws, q, p, f, q1, p1, f1)) -> Pay(t, k, base, la, lb, d, s2, ws, q, p, f, q1, p1, f1):
  match t:
    case M.Nominal{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Times{60n, T.V{4n}}, T.Times{120n, T.V{5n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Times{60n, T.V{6n}}, T.Times{120n, T.V{5n}}}}}, T.Claim{T.Times{60n, T.V{6n}}, T.Times{60n, T.V{4n}}}], [base, Nat.mul(la, k), Nat.mul(lb, k), d, Nat.mul(s2, k), k, Nat.mul(s, k)], (h, (A.mul_le_mul_l(60n, Nat.mul(s, k), Nat.mul(s2, k), A.mul_le_mul_r(s, s2, k, le)), Unit{})), {==})
    case M.Float{}:
      h

# ---- From tick to tick ----

def toil_day(+k: Nat, +base: Nat, +d: Nat, +x: Nat, +w: Nat, h: T.Le(base, Nat.add(d, Nat.mul(w, k)))) -> T.Le(Nat.add(base, x), Nat.add(Nat.add(d, x), Nat.mul(w, k))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{1n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}], [base, x, d, Nat.mul(w, k)], (h, Unit{}), {==})

def pay_day(t: M.Timing, +k: Nat, +base: Nat, +la: Nat, +lb: Nat, +d: Nat, +s: Nat, +ws: Nat, +x: Nat, +q: U32, +p: U32, +q1: U32, +p1: U32, h: Pay(t, k, base, la, lb, d, s, ws, q, p, 0n, q1, p1, 0n)) -> Pay(t, k, Nat.add(base, x), la, lb, Nat.add(d, x), s, Nat.add(C.worked(q, p), Nat.add(C.worked(q1, p1), ws)), p, p, 1n, p1, p1, 1n):
  match t:
    case M.Nominal{}:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.Plus{T.V{4n}, T.V{1n}}, T.Plus{T.Times{60n, T.V{5n}}, T.Times{120n, T.V{6n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.V{4n}, T.Plus{T.Times{60n, T.V{5n}}, T.Times{120n, T.V{6n}}}}}], [base, x, Nat.mul(la, k), Nat.mul(lb, k), d, Nat.mul(s, k), k], (h, Unit{}), {==})
    case M.Float{}:
      (a, c) = h
      (({==}, {==}), toil_day(k, base, d, x, Nat.add(C.worked(q, p), Nat.add(C.worked(q1, p1), ws)), c))

def pay_start(t: M.Timing, +k: Nat) -> Pay(t, k, 0n, 60n, 60n, 0n, 0n, 0n, 0, 0, 0n, 0, 0, 0n):
  match t:
    case M.Nominal{}:
      T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Times{60n, T.V{0n}}, T.Times{60n, T.V{0n}}}}, T.Plus{T.K{0n}, T.Plus{T.Times{60n, T.K{0n}}, T.Times{120n, T.V{0n}}}}}, [], [k], Unit{}, {==})
    case M.Float{}:
      ((Unit{}, Unit{}), A.zero_le(Nat.mul(Nat.add(C.worked(0, 0), Nat.add(C.worked(0, 0), 0n)), k)))

# At the end: all that was asked for, but for 570 ticks of work, is out.
def paid_end(+k: Nat, +base: Nat, +la: Nat, +lb: Nat, +d: Nat, +s: Nat, +cap: T.Le(d, Nat.mul(450n, k)), h: Paid(k, base, la, lb, d, s)) -> T.Le(base, Nat.add(Nat.mul(60n, Nat.mul(s, k)), Nat.mul(570n, k))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{60n, T.V{1n}}, T.Times{570n, T.V{2n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.V{5n}, T.Plus{T.Times{60n, T.V{1n}}, T.Times{120n, T.V{2n}}}}}, T.Claim{T.V{5n}, T.Times{450n, T.V{2n}}}], [base, Nat.mul(s, k), k, Nat.mul(la, k), Nat.mul(lb, k), d], (h, (cap, Unit{})), {==})

def toil_end(+k: Nat, +base: Nat, +d: Nat, +w: Nat, +cap: T.Le(d, Nat.mul(450n, k)), h: T.Le(base, Nat.add(d, Nat.mul(w, k)))) -> T.Le(base, Nat.add(Nat.mul(w, k), Nat.mul(450n, k))):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Times{450n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{1n}}}, T.Claim{T.V{3n}, T.Times{450n, T.V{2n}}}], [base, Nat.mul(w, k), k, d], (h, (cap, Unit{})), {==})
