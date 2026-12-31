import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PulvSums.bend as S
import ./Timing.bend as T

# The sums behind one pulverizer of two that share a belt through a sorter,
# without the machine. Written by explore/pulver/proof/pre.py from share.src,
# after PressShare of claude/bend2-graphite.
#
# k is one working tick, in a unit that makes everything whole. One scrap is a
# craft, 40 ticks of work.
#   a: scrap in the pulverizer. s: scrap on its way that will be for this one.
#   q: 1 if the first scrap on the way is for the other, else 0. They take turns.
#   h: 1 if the next scrap to arrive will be for this one, else 0.
#   w: the craft doesn't end in the next w ticks (39 if there is no craft).
#   e: visits of the belt until its lead item gets in, at most; 13 for the whole belt.
#   d: how far the work is behind what is asked for.
#   g: what the supply still owes both, twice as much a tick as one asks; at most one scrap.
#   u, f: 1 if the pulverizer, the belt still has its turn in this tick, else 0.
# As in PulvSums: the work lags at most what is in the print and still owed (Line),
# and before the pulverizer runs dry, the scrap it waits for comes in time (Due).
# So d never gets above 80 ticks (Cap).


def Line(+k: Nat, +g: Nat, +h: Nat, +s: Nat, +a: Nat, +w: Nat, +d: Nat) -> Data:
  T.Le(Nat.add(Nat.mul(2n, d), Nat.mul(78n, k)), Nat.add(Nat.mul(80n, Nat.add(Nat.mul(a, k), Nat.mul(s, k))), Nat.add(Nat.mul(2n, Nat.mul(w, k)), Nat.add(g, Nat.mul(40n, Nat.mul(h, k))))))

def Due(a: Nat, s: Nat, +k: Nat, +q: Nat, +e: Nat, +w: Nat, +f: Nat, +d: Nat) -> Data:
  match a s:
    case 0n 0n:
      Unit
    case 0n 1n+r:
      T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(80n, k), Nat.mul(f, k)))
    case 1n 0n:
      Unit
    case 1n 1n+r:
      T.Le(Nat.add(d, Nat.add(Nat.mul(e, k), Nat.mul(13n, Nat.mul(q, k)))), Nat.add(Nat.mul(80n, k), Nat.add(Nat.mul(w, k), Nat.mul(f, k))))
    case 2n+b s:
      Unit

# e, q and h are small.
def Tail(+q: Nat, +h: Nat, +e: Nat) -> Data:
  M.Both(M.Both(T.Le(1n, e), T.Le(e, 13n)), M.Both(T.Le(q, 1n), T.Le(h, 1n)))

def Share(+k: Nat, +g: Nat, +q: Nat, +h: Nat, +s: Nat, +a: Nat, +w: Nat, +d: Nat, +e: Nat, +u: Nat, +f: Nat) -> Data:
  M.Both(S.Rest(a, w), M.Both(M.Both(Line(k, g, h, s, a, w, d), S.Cap(a, u, k, d)), M.Both(Due(a, s, k, q, e, w, f, d), Tail(q, h, e))))

# ---- Small steps ----

def e_13(+k: Nat, +e: Nat, +h: T.Le(e, 13n)) -> T.Le(Nat.mul(e, k), Nat.mul(13n, k)):
  A.mul_le_mul_r(e, 13n, k, h)

def few_k(+k: Nat, +u: Nat, +h: T.Le(u, 1n)) -> T.Le(Nat.mul(u, k), Nat.mul(1n, k)):
  A.mul_le_mul_r(u, 1n, k, h)

# ---- The belt's turn ----

# The lead scrap comes a step closer.
def due_slide(a: Nat, s: Nat, +k: Nat, +q: Nat, +i: Nat, +w: Nat, +d: Nat, h: Due(a, s, k, q, 1n+i, w, 1n, d)) -> Due(a, s, k, q, i, w, 0n, d):
  match a s:
    case 0n 0n:
      Unit{}
    case 0n 1n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{80n, T.V{3n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{3n}, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{80n, T.V{3n}}, T.Plus{T.V{3n}, T.K{0n}}}}], [d, Nat.mul(i, k), Nat.mul(q, k), k], (h, Unit{}), {==})
    case 1n 0n:
      Unit{}
    case 1n 1n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{80n, T.V{3n}}, T.Plus{T.V{4n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{3n}, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{80n, T.V{3n}}, T.Plus{T.V{4n}, T.Plus{T.V{3n}, T.K{0n}}}}}], [d, Nat.mul(i, k), Nat.mul(q, k), k, Nat.mul(w, k)], (h, Unit{}), {==})
    case 2n+b s:
      Unit{}

def slide(+k: Nat, +g: Nat, +q: Nat, +h: Nat, +s: Nat, +a: Nat, +w: Nat, +d: Nat, +i: Nat, +u: Nat, +some: T.Le(1n, i), st: Share(k, g, q, h, s, a, w, d, 1n+i, u, 1n)) ->
    Share(k, g, q, h, s, a, w, d, i, u, 0n):
  (one, (two, (due, ((lo, hi), more)))) = st
  (one, (two, (due_slide(a, s, k, q, i, w, d, due), ((some, A.le_trans(i, 1n+i, 13n, A.le_succ(i), hi)), more))))

# Nothing on its way: the belt's turn changes nothing.
def due_dry(a: Nat, +k: Nat, +q: Nat, +e: Nat, +w: Nat, +f: Nat, +d: Nat) -> Due(a, 0n, k, q, e, w, f, d):
  match a:
    case 0n:
      Unit{}
    case 1n:
      Unit{}
    case 2n+b:
      Unit{}

def dry(+k: Nat, +g: Nat, +q: Nat, +h: Nat, +a: Nat, +w: Nat, +d: Nat, +e: Nat, +u: Nat, +f: Nat, st: Share(k, g, q, h, 0n, a, w, d, e, u, f)) ->
    Share(k, g, q, h, 0n, a, w, d, e, u, 0n):
  (one, (two, (due, more))) = st
  (one, (two, (due_dry(a, k, q, e, w, 0n, d), more)))

# After a scrap got in, the next may have the whole belt before it, twice.
def due_in(a: Nat, s: Nat, +k: Nat, +q: Nat, +w: Nat, +u: Nat, +d: Nat, +qf: T.Le(Nat.mul(q, k), Nat.mul(1n, k)), +rest: S.Rest(a, w), +cap: S.Cap(a, u, k, d)) -> Due(1n+a, s, k, q, 13n, w, 0n, d):
  match a s:
    case 0n 0n:
      Unit{}
    case 0n 1n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{80n, T.V{1n}}, T.Plus{T.V{3n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Times{80n, T.V{1n}}}, T.Claim{T.Times{39n, T.V{1n}}, T.V{3n}}, T.Claim{T.Times{13n, T.V{2n}}, T.Times{13n, T.Times{1n, T.V{1n}}}}], [d, k, Nat.mul(q, k), Nat.mul(w, k)], (cap, (S.w_least(k, w, rest), (A.mul_le_mul_l(13n, Nat.mul(q, k), Nat.mul(1n, k), qf), Unit{}))), {==})
    case 1n+b s:
      Unit{}


# The lead scrap gets into this pulverizer.
def mine(+k: Nat, +g: Nat, +h: Nat, +s: Nat, +a: Nat, +w: Nat, +d: Nat, +e: Nat, +u: Nat, +f: Nat, st: Share(k, g, 0n, h, 1n+s, a, w, d, e, u, f)) ->
    Share(k, g, 1n, h, s, 1n+a, w, d, 13n, u, 0n):
  (rest_, ((line_, cap_), (due_, ((lo_, hi_), (ql_, hl_))))) = st
  +rest = {rest_ : S.Rest(a, w)}
  +cap = {cap_ : S.Cap(a, u, k, d)}
  (Unit{}, ((T.lin(T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{78n, T.V{1n}}}, T.Plus{T.Times{80n, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, T.Plus{T.Times{2n, T.V{4n}}, T.Plus{T.V{5n}, T.Times{40n, T.V{6n}}}}}}, [T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{78n, T.V{1n}}}, T.Plus{T.Times{80n, T.Plus{T.V{2n}, T.Plus{T.V{1n}, T.V{3n}}}}, T.Plus{T.Times{2n, T.V{4n}}, T.Plus{T.V{5n}, T.Times{40n, T.V{6n}}}}}}], [d, k, Nat.mul(a, k), Nat.mul(s, k), Nat.mul(w, k), g, Nat.mul(h, k)], (line_, Unit{}), {==}), S.cap_give(a, u, k, d, cap)),
    (due_in(a, s, k, 1n, w, u, d, few_k(k, 1n, {==}), rest, cap), (({==}, {==}), ({==}, hl_)))))

# It gets one that was for the other, full one. How many are for this one is the same.
def more(+k: Nat, +g: Nat, +q: Nat, +s: Nat, +a: Nat, +w: Nat, +d: Nat, +e: Nat, +u: Nat, +f: Nat, st: Share(k, g, q, 1n, s, a, w, d, e, u, f)) ->
    Share(k, g, q, 0n, s, 1n+a, w, d, 13n, u, 0n):
  (rest_, ((line_, cap_), (due_, ((lo_, hi_), (ql_, hl_))))) = st
  +rest = {rest_ : S.Rest(a, w)}
  +cap = {cap_ : S.Cap(a, u, k, d)}
  +ql = {ql_ : T.Le(q, 1n)}
  (Unit{}, ((T.lin(T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{78n, T.V{1n}}}, T.Plus{T.Times{80n, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, T.Plus{T.Times{2n, T.V{4n}}, T.Plus{T.V{5n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{78n, T.V{1n}}}, T.Plus{T.Times{80n, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.Times{2n, T.V{4n}}, T.Plus{T.V{5n}, T.Times{40n, T.Plus{T.V{1n}, T.K{0n}}}}}}}], [d, k, Nat.mul(a, k), Nat.mul(s, k), Nat.mul(w, k), g], (line_, Unit{}), {==}), S.cap_give(a, u, k, d, cap)),
    (due_in(a, s, k, q, w, u, d, few_k(k, q, ql), rest, cap), (({==}, {==}), (ql, {==})))))

# The same, with one less.
def next(+k: Nat, +g: Nat, +q: Nat, +s: Nat, +a: Nat, +w: Nat, +d: Nat, +e: Nat, +u: Nat, +f: Nat, st: Share(k, g, q, 0n, 1n+s, a, w, d, e, u, f)) ->
    Share(k, g, q, 1n, s, 1n+a, w, d, 13n, u, 0n):
  (rest_, ((line_, cap_), (due_, ((lo_, hi_), (ql_, hl_))))) = st
  +rest = {rest_ : S.Rest(a, w)}
  +cap = {cap_ : S.Cap(a, u, k, d)}
  +ql = {ql_ : T.Le(q, 1n)}
  (Unit{}, ((T.lin(T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{78n, T.V{1n}}}, T.Plus{T.Times{80n, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, T.Plus{T.Times{2n, T.V{4n}}, T.Plus{T.V{5n}, T.Times{40n, T.Plus{T.V{1n}, T.K{0n}}}}}}}, [T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{78n, T.V{1n}}}, T.Plus{T.Times{80n, T.Plus{T.V{2n}, T.Plus{T.V{1n}, T.V{3n}}}}, T.Plus{T.Times{2n, T.V{4n}}, T.Plus{T.V{5n}, T.K{0n}}}}}], [d, k, Nat.mul(a, k), Nat.mul(s, k), Nat.mul(w, k), g], (line_, Unit{}), {==}), S.cap_give(a, u, k, d, cap)),
    (due_in(a, s, k, q, w, u, d, few_k(k, q, ql), rest, cap), (({==}, {==}), (ql, {==})))))

# The other one got it, as it was its turn.
def due_other(a: Nat, s: Nat, +k: Nat, +e: Nat, +w: Nat, +f: Nat, +d: Nat, +few: T.Le(Nat.mul(f, k), Nat.mul(1n, k)), +e1: T.Le(Nat.mul(1n, k), Nat.mul(e, k)), h: Due(a, s, k, 1n, e, w, f, d)) -> Due(a, s, k, 0n, 13n, w, 0n, d):
  match a s:
    case 0n 0n:
      Unit{}
    case 0n 1n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.K{0n}}}, T.Plus{T.Times{80n, T.V{1n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.Plus{T.V{1n}, T.K{0n}}}}}, T.Plus{T.Times{80n, T.V{1n}}, T.V{3n}}}, T.Claim{T.V{3n}, T.Times{1n, T.V{1n}}}, T.Claim{T.Times{1n, T.V{1n}}, T.V{2n}}], [d, k, Nat.mul(e, k), Nat.mul(f, k)], (h, (few, (e1, Unit{}))), {==})
    case 1n 0n:
      Unit{}
    case 1n 1n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{13n, T.V{1n}}, T.K{0n}}}, T.Plus{T.Times{80n, T.V{1n}}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.Times{13n, T.Plus{T.V{1n}, T.K{0n}}}}}, T.Plus{T.Times{80n, T.V{1n}}, T.Plus{T.V{2n}, T.V{4n}}}}, T.Claim{T.V{4n}, T.Times{1n, T.V{1n}}}, T.Claim{T.Times{1n, T.V{1n}}, T.V{3n}}], [d, k, Nat.mul(w, k), Nat.mul(e, k), Nat.mul(f, k)], (h, (few, (e1, Unit{}))), {==})
    case 2n+b s:
      Unit{}

def other(+k: Nat, +g: Nat, +h: Nat, +s: Nat, +a: Nat, +w: Nat, +d: Nat, +e: Nat, +u: Nat, +f: Nat, +ff: T.Le(f, 1n), st: Share(k, g, 1n, h, s, a, w, d, e, u, f)) ->
    Share(k, g, 0n, h, s, a, w, d, 13n, u, 0n):
  (one, (two, (due, ((lo, hi), (ql, hl))))) = st
  (one, (two, (due_other(a, s, k, e, w, f, d, few_k(k, f, ff), S.k_e(k, e, lo), due), (({==}, {==}), ({==}, hl)))))

# A full pulverizer doesn't care what is on its way.
def full(+k: Nat, +g: Nat, +q: Nat, +h: Nat, +s: Nat, +b: Nat, +w: Nat, +d: Nat, +e: Nat, +u: Nat, +f: Nat, +q2: Nat, +h2: Nat, +s2: Nat, +e2: Nat, +f2: Nat, +fu: T.Le(u, 1n), +tail: Tail(q2, h2, e2),
  st: Share(k, g, q, h, s, 10n+b, w, d, e, u, f)) -> Share(k, g, q2, h2, s2, 10n+b, w, d, e2, u, f2):
  (one, ((line, cap_), more)) = st
  +cap = {cap_ : S.Cap(10n+b, u, k, d)}
  (one, ((T.lin(T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{78n, T.V{1n}}}, T.Plus{T.Times{80n, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{2n}}}}}}}}}}}, T.V{3n}}}, T.Plus{T.Times{2n, T.V{4n}}, T.Plus{T.V{5n}, T.Times{40n, T.V{6n}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{80n, T.V{1n}}, T.V{7n}}}, T.Claim{T.V{0n}, T.Plus{T.Times{80n, T.V{1n}}, T.V{7n}}}, T.Claim{T.V{7n}, T.Times{1n, T.V{1n}}}, T.Claim{T.V{7n}, T.Times{1n, T.V{1n}}}], [d, k, Nat.mul(b, k), Nat.mul(s2, k), Nat.mul(w, k), g, Nat.mul(h2, k), Nat.mul(u, k)], (cap, (cap, (few_k(k, u, fu), (few_k(k, u, fu), Unit{})))), {==}), cap), (Unit{}, tail)))

# ---- The pulverizer's turn ----

# No work: no scrap, or no power yet in the first tick.
def waits(+k: Nat, +g: Nat, +q: Nat, +h: Nat, +s: Nat, +a: Nat, +w: Nat, +d: Nat, +e: Nat, +u: Nat, +f: Nat, +low: T.Le(d, Nat.mul(80n, k)), st: Share(k, g, q, h, s, a, w, d, e, u, f)) ->
    Share(k, g, q, h, s, a, w, d, e, 0n, f):
  (one, ((line, cap), more)) = st
  (one, ((line, S.cap_low(a, 0n, k, d, low)), more))

def due_work(b: Nat, s: Nat, +k: Nat, +q: Nat, +e: Nat, +w: Nat, +f: Nat, +d: Nat, +v: Nat, +le: T.Le(Nat.add(v, Nat.mul(1n, k)), d), h: Due(1n+b, s, k, q, e, w, f, d)) -> Due(1n+b, s, k, q, e, A.pred(w), f, v):
  match b s:
    case 0n 0n:
      Unit{}
    case 0n 1n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{80n, T.V{3n}}, T.Plus{T.V{4n}, T.V{5n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{3n}}}, T.V{6n}}, T.Claim{T.Plus{T.V{6n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{80n, T.V{3n}}, T.Plus{T.V{7n}, T.V{5n}}}}, T.Claim{T.V{7n}, T.Plus{T.V{4n}, T.Times{1n, T.V{3n}}}}], [v, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(A.pred(w), k), Nat.mul(f, k), d, Nat.mul(w, k)], (le, (h, (S.w_down(w, k), Unit{}))), {==})
    case 1n+r s:
      Unit{}

# Nothing behind: nothing is due.
def due_none(a: Nat, s: Nat, +k: Nat, +q: Nat, +e: Nat, +w: Nat, +f: Nat, +hi: T.Le(e, 13n), +ql: T.Le(q, 1n)) -> Due(a, s, k, q, e, w, f, 0n):
  match a s:
    case 0n 0n:
      Unit{}
    case 0n 1n+r:
      T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Times{13n, T.V{1n}}}}, T.Plus{T.Times{80n, T.V{2n}}, T.V{3n}}}, [T.Claim{T.V{0n}, T.Times{13n, T.V{2n}}}, T.Claim{T.Times{13n, T.V{1n}}, T.Times{13n, T.Times{1n, T.V{2n}}}}], [Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(f, k)], (e_13(k, e, hi), (A.mul_le_mul_l(13n, Nat.mul(q, k), Nat.mul(1n, k), few_k(k, q, ql)), Unit{})), {==})
    case 1n 0n:
      Unit{}
    case 1n 1n+r:
      T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Times{13n, T.V{1n}}}}, T.Plus{T.Times{80n, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Times{13n, T.V{2n}}}, T.Claim{T.Times{13n, T.V{1n}}, T.Times{13n, T.Times{1n, T.V{2n}}}}], [Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(w, k), Nat.mul(f, k)], (e_13(k, e, hi), (A.mul_le_mul_l(13n, Nat.mul(q, k), Nat.mul(1n, k), few_k(k, q, ql)), Unit{})), {==})
    case 2n+b s:
      Unit{}

# After a tick of work: at most that tick is off what is behind.
def Worked(+k: Nat, +g: Nat, +q: Nat, +h: Nat, +s: Nat, +a: Nat, +w: Nat, +d: Nat, +e: Nat, +f: Nat) -> Type:
  &v:Nat -> M.Both(T.Le(d, Nat.add(v, Nat.mul(1n, k))), Share(k, g, q, h, s, a, w, v, e, 0n, f))

def works_at(+k: Nat, +g: Nat, +q: Nat, +h: Nat, +s: Nat, +b: Nat, +w: Nat, +d: Nat, +e: Nat, +f: Nat, x: S.Lessened(d, Nat.mul(1n, k)), st: Share(k, g, q, h, s, 1n+b, w, d, e, 1n, f)) ->
    Worked(k, g, q, h, s, 1n+b, A.pred(w), d, e, f):
  (+v, (less, or)) = x
  match or:
    case Inl{+le}:
      (rest, ((line, cap), (due, more))) = st
      (v, (less, (Unit{}, ((T.lin(T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{78n, T.V{1n}}}, T.Plus{T.Times{80n, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, T.Plus{T.Times{2n, T.V{4n}}, T.Plus{T.V{5n}, T.Times{40n, T.V{6n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{1n}}}, T.V{7n}}, T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{1n}}}, T.V{7n}}, T.Claim{T.Plus{T.Times{2n, T.V{7n}}, T.Times{78n, T.V{1n}}}, T.Plus{T.Times{80n, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, T.Plus{T.Times{2n, T.V{8n}}, T.Plus{T.V{5n}, T.Times{40n, T.V{6n}}}}}}, T.Claim{T.V{8n}, T.Plus{T.V{4n}, T.Times{1n, T.V{1n}}}}, T.Claim{T.V{8n}, T.Plus{T.V{4n}, T.Times{1n, T.V{1n}}}}], [v, k, Nat.mul(b, k), Nat.mul(s, k), Nat.mul(A.pred(w), k), g, Nat.mul(h, k), d, Nat.mul(w, k)], (le, (le, (line, (S.w_down(w, k), (S.w_down(w, k), Unit{}))))), {==}),
        T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{80n, T.V{1n}}, T.K{0n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{1n}}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.Times{80n, T.V{1n}}, T.Plus{T.V{1n}, T.K{0n}}}}], [v, k, d], (le, (cap, Unit{})), {==})), (due_work(b, s, k, q, e, w, f, d, v, le, due), more)))))
    case Inr{+z}:
      (rest, (two, (due, ((lo, hi_), (ql_, hl))))) = st
      +hi = {hi_ : T.Le(e, 13n)}
      +ql = {ql_ : T.Le(q, 1n)}
      (0n, ((%z : T.Le(d, Nat.add(_, Nat.mul(1n, k)))
        less), (Unit{}, ((T.lin(T.Claim{T.Plus{T.K{0n}, T.Times{78n, T.V{0n}}}, T.Plus{T.Times{80n, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.Times{2n, T.V{3n}}, T.Plus{T.V{4n}, T.Times{40n, T.V{5n}}}}}}, [], [k, Nat.mul(b, k), Nat.mul(s, k), Nat.mul(A.pred(w), k), g, Nat.mul(h, k)], Unit{}, {==}), T.lin(T.Claim{T.K{0n}, T.Plus{T.Times{80n, T.V{0n}}, T.K{0n}}}, [], [k], Unit{}, {==})),
          (due_none(1n+b, s, k, q, e, A.pred(w), f, hi, ql), ((lo, hi), (ql, hl)))))))

# A tick of work inside a craft.
def works(+k: Nat, +g: Nat, +q: Nat, +h: Nat, +s: Nat, +b: Nat, +w: Nat, +d: Nat, +e: Nat, +f: Nat, st: Share(k, g, q, h, s, 1n+b, w, d, e, 1n, f)) ->
    Worked(k, g, q, h, s, 1n+b, A.pred(w), d, e, f):
  works_at(k, g, q, h, s, b, w, d, e, f, S.lessen(d, Nat.mul(1n, k)), st)

def due_over(b: Nat, s: Nat, +k: Nat, +q: Nat, +e: Nat, +f: Nat, +d: Nat, +v: Nat, +le: T.Le(Nat.add(v, Nat.mul(1n, k)), d), +low: T.Le(v, Nat.mul(80n, k)), +hi: T.Le(e, 13n), +ql: T.Le(q, 1n), h: Due(1n+b, s, k, q, e, 0n, f, d)) ->
    Due(b, s, k, q, e, 39n, f, v):
  match b s:
    case 0n 0n:
      Unit{}
    case 0n 1n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{80n, T.V{3n}}, T.V{4n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{3n}}}, T.V{5n}}, T.Claim{T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{80n, T.V{3n}}, T.Plus{T.K{0n}, T.V{4n}}}}], [v, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(f, k), d], (le, (h, Unit{})), {==})
    case 1n 0n:
      Unit{}
    case 1n 1n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Times{13n, T.V{2n}}}}, T.Plus{T.Times{80n, T.V{3n}}, T.Plus{T.Times{39n, T.V{3n}}, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Times{80n, T.V{3n}}}, T.Claim{T.V{1n}, T.Times{13n, T.V{3n}}}, T.Claim{T.Times{13n, T.V{2n}}, T.Times{13n, T.Times{1n, T.V{3n}}}}], [v, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(f, k)], (low, (e_13(k, e, hi), (A.mul_le_mul_l(13n, Nat.mul(q, k), Nat.mul(1n, k), few_k(k, q, ql)), Unit{}))), {==})
    case 2n+r s:
      Unit{}

def ends_at(+k: Nat, +g: Nat, +q: Nat, +h: Nat, +s: Nat, +b: Nat, +d: Nat, +e: Nat, +f: Nat, x: S.Lessened(d, Nat.mul(1n, k)), st: Share(k, g, q, h, s, 1n+b, 0n, d, e, 1n, f)) ->
    Worked(k, g, q, h, s, b, 39n, d, e, f):
  (+v, (less, or)) = x
  match or:
    case Inl{+le}:
      (rest, ((line, cap_), (due, ((lo, hi_), (ql_, hl))))) = st
      +cap = {cap_ : S.Cap(1n+b, 1n, k, d)}
      +hi = {hi_ : T.Le(e, 13n)}
      +ql = {ql_ : T.Le(q, 1n)}
      +low = {T.lin(T.Claim{T.V{0n}, T.Times{80n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{1n}}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.Times{80n, T.V{1n}}, T.Plus{T.V{1n}, T.K{0n}}}}], [v, k, d], (le, (cap, Unit{})), {==}) : T.Le(v, Nat.mul(80n, k))}
      (v, (less, (S.rest_new(b), ((T.lin(T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{78n, T.V{1n}}}, T.Plus{T.Times{80n, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.Times{2n, T.Times{39n, T.V{1n}}}, T.Plus{T.V{4n}, T.Times{40n, T.V{5n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{1n}}}, T.V{6n}}, T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{1n}}}, T.V{6n}}, T.Claim{T.Plus{T.Times{2n, T.V{6n}}, T.Times{78n, T.V{1n}}}, T.Plus{T.Times{80n, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, T.Plus{T.Times{2n, T.K{0n}}, T.Plus{T.V{4n}, T.Times{40n, T.V{5n}}}}}}], [v, k, Nat.mul(b, k), Nat.mul(s, k), g, Nat.mul(h, k), d], (le, (le, (line, Unit{}))), {==}),
        S.cap_low(b, 0n, k, v, low)), (due_over(b, s, k, q, e, f, d, v, le, low, hi, ql, due), ((lo, hi), (ql, hl)))))))
    case Inr{+z}:
      (rest, (two, (due, ((lo, hi_), (ql_, hl))))) = st
      +hi = {hi_ : T.Le(e, 13n)}
      +ql = {ql_ : T.Le(q, 1n)}
      (0n, ((%z : T.Le(d, Nat.add(_, Nat.mul(1n, k)))
        less), (S.rest_new(b), ((T.lin(T.Claim{T.Plus{T.K{0n}, T.Times{78n, T.V{0n}}}, T.Plus{T.Times{80n, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Times{2n, T.Times{39n, T.V{0n}}}, T.Plus{T.V{3n}, T.Times{40n, T.V{4n}}}}}}, [], [k, Nat.mul(b, k), Nat.mul(s, k), g, Nat.mul(h, k)], Unit{}, {==}), S.cap_low(b, 0n, k, 0n, A.zero_le(Nat.mul(80n, k)))),
          (due_none(b, s, k, q, e, 39n, f, hi, ql), ((lo, hi), (ql, hl)))))))

# The tick that ends the craft.
def ends(+k: Nat, +g: Nat, +q: Nat, +h: Nat, +s: Nat, +b: Nat, +d: Nat, +e: Nat, +f: Nat, st: Share(k, g, q, h, s, 1n+b, 0n, d, e, 1n, f)) ->
    Worked(k, g, q, h, s, b, 39n, d, e, f):
  ends_at(k, g, q, h, s, b, d, e, f, S.lessen(d, Nat.mul(1n, k)), st)

# ---- The start of a tick ----

def halve_if(+x: Nat, +y: Nat, +h: T.Le(Nat.mul(2n, x), Nat.mul(2n, y)), or: {Nat.is_le(x, y) == True{} : Bool} | {Nat.is_lt(y, x) == True{} : Bool}) -> T.Le(x, y):
  match or:
    case Inl{e}:
      e
    case Inr{e}:
      +gt = {A.succ_le_of_lt(y, x, e) : T.Le(1n+y, x)}
      Empty.absurd(T.Le(x, y), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Times{2n, T.V{1n}}, T.Times{2n, T.V{0n}}}], [y, x], (gt, (gt, (h, Unit{}))), {==})))

def halve(+x: Nat, +y: Nat, +h: T.Le(Nat.mul(2n, x), Nat.mul(2n, y))) -> T.Le(x, y):
  halve_if(x, y, h, A.le_or_gt(x, y))

# With no scrap on its way the work isn't far behind.
def low_0(+k: Nat, +g: Nat, +h: Nat, +w: Nat, +d: Nat, +hg: T.Le(g, Nat.mul(40n, k)), +hl: T.Le(Nat.mul(h, k), Nat.mul(1n, k)), +rest: S.Rest(0n, w), +line: Line(k, g, h, 0n, 0n, w, d)) -> T.Le(d, Nat.mul(40n, k)):
  halve(d, Nat.mul(40n, k), T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.Times{2n, T.Times{40n, T.V{1n}}}}, [T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{78n, T.V{1n}}}, T.Plus{T.Times{80n, T.Plus{T.K{0n}, T.K{0n}}}, T.Plus{T.Times{2n, T.V{2n}}, T.Plus{T.V{3n}, T.Times{40n, T.V{4n}}}}}}, T.Claim{T.V{3n}, T.Times{40n, T.V{1n}}}, T.Claim{T.Times{40n, T.V{4n}}, T.Times{40n, T.Times{1n, T.V{1n}}}}, T.Claim{T.V{2n}, T.Times{39n, T.V{1n}}}, T.Claim{T.V{2n}, T.Times{39n, T.V{1n}}}], [d, k, Nat.mul(w, k), g, Nat.mul(h, k)], (line, (hg, (A.mul_le_mul_l(40n, Nat.mul(h, k), Nat.mul(1n, k), hl), (S.w_most(k, w, rest), (S.w_most(k, w, rest), Unit{}))))), {==}))

def low_1(+k: Nat, +g: Nat, +h: Nat, +w: Nat, +d: Nat, +hg: T.Le(g, Nat.mul(40n, k)), +hl: T.Le(Nat.mul(h, k), Nat.mul(1n, k)), +line: Line(k, g, h, 0n, 1n, w, d)) -> T.Le(d, Nat.add(Nat.mul(41n, k), Nat.mul(w, k))):
  halve(d, Nat.add(Nat.mul(41n, k), Nat.mul(w, k)), T.lin(T.Claim{T.Times{2n, T.V{0n}}, T.Times{2n, T.Plus{T.Times{41n, T.V{1n}}, T.V{2n}}}}, [T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{78n, T.V{1n}}}, T.Plus{T.Times{80n, T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.K{0n}}}, T.Plus{T.Times{2n, T.V{2n}}, T.Plus{T.V{3n}, T.Times{40n, T.V{4n}}}}}}, T.Claim{T.V{3n}, T.Times{40n, T.V{1n}}}, T.Claim{T.Times{40n, T.V{4n}}, T.Times{40n, T.Times{1n, T.V{1n}}}}], [d, k, Nat.mul(w, k), g, Nat.mul(h, k)], (line, (hg, (A.mul_le_mul_l(40n, Nat.mul(h, k), Nat.mul(1n, k), hl), Unit{}))), {==}))

def due_old(a: Nat, s: Nat, +k: Nat, +q: Nat, +e: Nat, +w: Nat, +d: Nat, +x: Nat, +hx: T.Le(x, Nat.mul(1n, k)), h: Due(a, s, k, q, e, w, 0n, d)) -> Due(a, s, k, q, e, w, 1n, Nat.add(d, x)):
  match a s:
    case 0n 0n:
      Unit{}
    case 0n 1n+r:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{80n, T.V{4n}}, T.Plus{T.V{4n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{80n, T.V{4n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k], (h, (hx, Unit{})), {==})
    case 1n 0n:
      Unit{}
    case 1n 1n+r:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{80n, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.V{4n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{80n, T.V{4n}}, T.Plus{T.V{5n}, T.K{0n}}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(w, k)], (h, (hx, Unit{})), {==})
    case 2n+b s:
      Unit{}

def due_new(a: Nat, s: Nat, +k: Nat, +g: Nat, +q: Nat, +h: Nat, +e: Nat, +w: Nat, +d: Nat, +x: Nat, +hx: T.Le(x, Nat.mul(1n, k)), +hg: T.Le(g, Nat.mul(40n, k)), +hl: T.Le(Nat.mul(h, k), Nat.mul(1n, k)), +rest: S.Rest(a, w), +hi: T.Le(e, 13n), +ql: T.Le(q, 1n), +line: Line(k, g, h, s, a, w, d), due: Due(a, s, k, q, e, w, 0n, d)) ->
    Due(a, 1n+s, k, q, e, w, 1n, Nat.add(d, x)):
  match a s:
    case 0n 0n:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{80n, T.V{4n}}, T.Plus{T.V{4n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Times{40n, T.V{4n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}, T.Claim{T.V{2n}, T.Times{13n, T.V{4n}}}, T.Claim{T.Times{13n, T.V{3n}}, T.Times{13n, T.Times{1n, T.V{4n}}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k], (low_0(k, g, h, w, d, hg, hl, rest, line), (hx, (e_13(k, e, hi), (A.mul_le_mul_l(13n, Nat.mul(q, k), Nat.mul(1n, k), few_k(k, q, ql)), Unit{})))), {==})
    case 0n 1n+r:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{80n, T.V{4n}}, T.Plus{T.V{4n}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{80n, T.V{4n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k], (due, (hx, Unit{})), {==})
    case 1n 0n:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{80n, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.V{4n}, T.K{0n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{41n, T.V{4n}}, T.V{5n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}, T.Claim{T.V{2n}, T.Times{13n, T.V{4n}}}, T.Claim{T.Times{13n, T.V{3n}}, T.Times{13n, T.Times{1n, T.V{4n}}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(w, k)], (low_1(k, g, h, w, d, hg, hl, line), (hx, (e_13(k, e, hi), (A.mul_le_mul_l(13n, Nat.mul(q, k), Nat.mul(1n, k), few_k(k, q, ql)), Unit{})))), {==})
    case 1n 1n+r:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{80n, T.V{4n}}, T.Plus{T.V{5n}, T.Plus{T.V{4n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Times{13n, T.V{3n}}}}, T.Plus{T.Times{80n, T.V{4n}}, T.Plus{T.V{5n}, T.K{0n}}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(q, k), k, Nat.mul(w, k)], (due, (hx, Unit{})), {==})
    case 2n+b s:
      Unit{}

def cap_day(a: Nat, s: Nat, +k: Nat, +g: Nat, +q: Nat, +h: Nat, +e: Nat, +w: Nat, +d: Nat, +x: Nat, +hx: T.Le(x, Nat.mul(1n, k)), +hg: T.Le(g, Nat.mul(40n, k)), +hl: T.Le(Nat.mul(h, k), Nat.mul(1n, k)), +rest: S.Rest(a, w), +lo: T.Le(1n, e), +line: Line(k, g, h, s, a, w, d), +cap: S.Cap(a, 0n, k, d), due: Due(a, s, k, q, e, w, 0n, d)) ->
    S.Cap(a, 1n, k, Nat.add(d, x)):
  match a s:
    case 0n 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{80n, T.V{2n}}}, [T.Claim{T.V{0n}, T.Times{40n, T.V{2n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{2n}}}], [d, x, k], (low_0(k, g, h, w, d, hg, hl, rest, line), (hx, Unit{})), {==})
    case 0n 1n+r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Times{80n, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.Times{13n, T.V{4n}}}}, T.Plus{T.Times{80n, T.V{2n}}, T.K{0n}}}, T.Claim{T.Times{1n, T.V{2n}}, T.V{3n}}, T.Claim{T.V{1n}, T.Times{1n, T.V{2n}}}], [d, x, k, Nat.mul(e, k), Nat.mul(q, k)], (due, (S.k_e(k, e, lo), (hx, Unit{}))), {==})
    case 1n+b s:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{80n, T.V{2n}}, T.Plus{T.V{2n}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{80n, T.V{2n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{1n, T.V{2n}}}], [d, x, k], (cap, (hx, Unit{})), {==})


# Each asks for x, at most a tick of work, so the supply owes 2x more. No scrap came.
def quiet(+k: Nat, +g: Nat, +g2: Nat, +x: Nat, +q: Nat, +h: Nat, +s: Nat, +a: Nat, +w: Nat, +d: Nat, +e: Nat, +hx: T.Le(x, Nat.mul(1n, k)), +hg: T.Le(g, Nat.mul(40n, k)), +owe: T.Le(Nat.add(g, Nat.mul(2n, x)), g2), st: Share(k, g, q, h, s, a, w, d, e, 0n, 0n)) ->
    Share(k, g2, q, h, s, a, w, Nat.add(d, x), e, 1n, 1n):
  (rest_, ((line_, cap_), (due_, ((lo_, hi_), (ql_, hl_))))) = st
  +rest = {rest_ : S.Rest(a, w)}
  +line = {line_ : Line(k, g, h, s, a, w, d)}
  +due = {due_ : Due(a, s, k, q, e, w, 0n, d)}
  +lo = {lo_ : T.Le(1n, e)}
  +hl = {hl_ : T.Le(h, 1n)}
  (rest, ((T.lin(T.Claim{T.Plus{T.Times{2n, T.Plus{T.V{0n}, T.V{1n}}}, T.Times{78n, T.V{2n}}}, T.Plus{T.Times{80n, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Times{2n, T.V{5n}}, T.Plus{T.V{6n}, T.Times{40n, T.V{7n}}}}}}, [T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{78n, T.V{2n}}}, T.Plus{T.Times{80n, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Times{2n, T.V{5n}}, T.Plus{T.V{8n}, T.Times{40n, T.V{7n}}}}}}, T.Claim{T.Plus{T.V{8n}, T.Times{2n, T.V{1n}}}, T.V{6n}}], [d, x, k, Nat.mul(a, k), Nat.mul(s, k), Nat.mul(w, k), g2, Nat.mul(h, k), g], (line, (owe, Unit{})), {==}),
    cap_day(a, s, k, g, q, h, e, w, d, x, hx, hg, few_k(k, h, hl), rest, lo, line, cap_, due)), (due_old(a, s, k, q, e, w, d, x, hx, due), ((lo, hi_), (ql_, hl)))))

# A scrap came, for this pulverizer.
def came(+k: Nat, +g: Nat, +g2: Nat, +x: Nat, +q: Nat, +s: Nat, +a: Nat, +w: Nat, +d: Nat, +e: Nat, +hx: T.Le(x, Nat.mul(1n, k)), +hg: T.Le(g, Nat.mul(40n, k)), +owe: T.Le(Nat.add(g, Nat.mul(2n, x)), Nat.add(g2, Nat.mul(40n, k))), st: Share(k, g, q, 1n, s, a, w, d, e, 0n, 0n)) ->
    Share(k, g2, q, 0n, 1n+s, a, w, Nat.add(d, x), e, 1n, 1n):
  (rest_, ((line_, cap_), (due_, ((lo_, hi_), (ql_, hl_))))) = st
  +rest = {rest_ : S.Rest(a, w)}
  +line = {line_ : Line(k, g, 1n, s, a, w, d)}
  +due = {due_ : Due(a, s, k, q, e, w, 0n, d)}
  +lo = {lo_ : T.Le(1n, e)}
  +hi = {hi_ : T.Le(e, 13n)}
  +ql = {ql_ : T.Le(q, 1n)}
  (rest, ((T.lin(T.Claim{T.Plus{T.Times{2n, T.Plus{T.V{0n}, T.V{1n}}}, T.Times{78n, T.V{2n}}}, T.Plus{T.Times{80n, T.Plus{T.V{3n}, T.Plus{T.V{2n}, T.V{4n}}}}, T.Plus{T.Times{2n, T.V{5n}}, T.Plus{T.V{6n}, T.K{0n}}}}}, [T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{78n, T.V{2n}}}, T.Plus{T.Times{80n, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Times{2n, T.V{5n}}, T.Plus{T.V{7n}, T.Times{40n, T.Plus{T.V{2n}, T.K{0n}}}}}}}, T.Claim{T.Plus{T.V{7n}, T.Times{2n, T.V{1n}}}, T.Plus{T.V{6n}, T.Times{40n, T.V{2n}}}}], [d, x, k, Nat.mul(a, k), Nat.mul(s, k), Nat.mul(w, k), g2, g], (line, (owe, Unit{})), {==}),
    cap_day(a, s, k, g, q, 1n, e, w, d, x, hx, hg, few_k(k, 1n, {==}), rest, lo, line, cap_, due)),
    (due_new(a, s, k, g, q, 1n, e, w, d, x, hx, hg, few_k(k, 1n, {==}), rest, hi, ql, line, due), ((lo, hi), (ql, {==})))))

# A scrap came, for the other one.
def passed(+k: Nat, +g: Nat, +g2: Nat, +x: Nat, +q: Nat, +s: Nat, +a: Nat, +w: Nat, +d: Nat, +e: Nat, +hx: T.Le(x, Nat.mul(1n, k)), +hg: T.Le(g, Nat.mul(40n, k)), +owe: T.Le(Nat.add(g, Nat.mul(2n, x)), Nat.add(g2, Nat.mul(40n, k))), st: Share(k, g, q, 0n, s, a, w, d, e, 0n, 0n)) ->
    Share(k, g2, q, 1n, s, a, w, Nat.add(d, x), e, 1n, 1n):
  (rest_, ((line_, cap_), (due_, ((lo_, hi_), (ql_, hl_))))) = st
  +rest = {rest_ : S.Rest(a, w)}
  +line = {line_ : Line(k, g, 0n, s, a, w, d)}
  +due = {due_ : Due(a, s, k, q, e, w, 0n, d)}
  +lo = {lo_ : T.Le(1n, e)}
  (rest, ((T.lin(T.Claim{T.Plus{T.Times{2n, T.Plus{T.V{0n}, T.V{1n}}}, T.Times{78n, T.V{2n}}}, T.Plus{T.Times{80n, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Times{2n, T.V{5n}}, T.Plus{T.V{6n}, T.Times{40n, T.Plus{T.V{2n}, T.K{0n}}}}}}}, [T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{78n, T.V{2n}}}, T.Plus{T.Times{80n, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Times{2n, T.V{5n}}, T.Plus{T.V{7n}, T.K{0n}}}}}, T.Claim{T.Plus{T.V{7n}, T.Times{2n, T.V{1n}}}, T.Plus{T.V{6n}, T.Times{40n, T.V{2n}}}}], [d, x, k, Nat.mul(a, k), Nat.mul(s, k), Nat.mul(w, k), g2, g], (line, (owe, Unit{})), {==}),
    cap_day(a, s, k, g, q, 0n, e, w, d, x, hx, hg, few_k(k, 0n, {==}), rest, lo, line, cap_, due)), (due_old(a, s, k, q, e, w, d, x, hx, due), ((lo, hi_), (ql_, {==})))))

def brim_line(a: Nat, +k: Nat, +h2: Nat, +r2: Nat, +w: Nat, +d: Nat, +rest: S.Rest(a, w), +cap: S.Cap(a, 1n, k, d)) -> Line(k, 0n, h2, 2n+r2, a, w, d):
  match a:
    case 0n:
      T.lin(T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{78n, T.V{1n}}}, T.Plus{T.Times{80n, T.Plus{T.K{0n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{2n}}}}}, T.Plus{T.Times{2n, T.V{3n}}, T.Plus{T.K{0n}, T.Times{40n, T.V{4n}}}}}}, [T.Claim{T.V{0n}, T.Times{80n, T.V{1n}}}, T.Claim{T.V{0n}, T.Times{80n, T.V{1n}}}, T.Claim{T.Times{39n, T.V{1n}}, T.V{3n}}, T.Claim{T.Times{39n, T.V{1n}}, T.V{3n}}], [d, k, Nat.mul(r2, k), Nat.mul(w, k), Nat.mul(h2, k)], (cap, (cap, (S.w_least(k, w, rest), (S.w_least(k, w, rest), Unit{})))), {==})
    case 1n+b:
      T.lin(T.Claim{T.Plus{T.Times{2n, T.V{0n}}, T.Times{78n, T.V{1n}}}, T.Plus{T.Times{80n, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{3n}}}}}, T.Plus{T.Times{2n, T.V{4n}}, T.Plus{T.K{0n}, T.Times{40n, T.V{5n}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{80n, T.V{1n}}, T.Plus{T.V{1n}, T.K{0n}}}}, T.Claim{T.V{0n}, T.Plus{T.Times{80n, T.V{1n}}, T.Plus{T.V{1n}, T.K{0n}}}}], [d, k, Nat.mul(b, k), Nat.mul(r2, k), Nat.mul(w, k), Nat.mul(h2, k)], (cap, (cap, Unit{})), {==})

def due_same(a: Nat, +r: Nat, +r2: Nat, +k: Nat, +q: Nat, +e: Nat, +w: Nat, +f: Nat, +d: Nat, h: Due(a, 1n+r, k, q, e, w, f, d)) -> Due(a, 1n+r2, k, q, e, w, f, d):
  match a:
    case 0n:
      h
    case 1n:
      h
    case 2n+b:
      Unit{}

# The inlet is full, so the supply owes nothing. Two or more stay on their way.
def brim(+k: Nat, +g: Nat, +q: Nat, +h: Nat, +r: Nat, +h2: Nat, +r2: Nat, +a: Nat, +w: Nat, +d: Nat, +e: Nat, +hl2: T.Le(h2, 1n), st: Share(k, g, q, h, 2n+r, a, w, d, e, 1n, 1n)) ->
    Share(k, 0n, q, h2, 2n+r2, a, w, d, e, 1n, 1n):
  (rest_, ((line, cap_), (due, (so, (ql, hl))))) = st
  +rest = {rest_ : S.Rest(a, w)}
  +cap = {cap_ : S.Cap(a, 1n, k, d)}
  (rest, ((brim_line(a, k, h2, r2, w, d, rest, cap), cap), (due_same(a, 1n+r, 1n+r2, k, q, e, w, 1n, d, due), (so, (ql, hl2)))))

# Nothing done, nothing asked.
def begins(+k: Nat, +q: Nat, +h: Nat, +ql: T.Le(q, 1n), +hl: T.Le(h, 1n)) -> Share(k, 0n, q, h, 0n, 0n, 39n, 0n, 13n, 0n, 0n):
  ({==}, ((T.lin(T.Claim{T.Plus{T.K{0n}, T.Times{78n, T.V{0n}}}, T.Plus{T.Times{80n, T.Plus{T.K{0n}, T.K{0n}}}, T.Plus{T.Times{2n, T.Times{39n, T.V{0n}}}, T.Plus{T.K{0n}, T.Times{40n, T.V{1n}}}}}}, [], [k, Nat.mul(h, k)], Unit{}, {==}), A.zero_le(Nat.mul(80n, k))), (Unit{}, (({==}, {==}), (ql, hl)))))
