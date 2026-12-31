import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PulvSums.bend as S
import ./Timing.bend as T

# The sums behind three pulverizers that one belt feeds, two through a sorter and the third
# through an unloader that draws from the second. No machine here. Written by
# explore/pulver/proof/pre.py from pool.src.
#
# k is one working tick, in a unit that makes everything whole. One scrap is a craft, 40 ticks of work.
#   r: the work the scrap in the pulverizers is good for: 40 for each scrap, and for each pulverizer
#     the ticks in which its craft surely doesn't end yet (39 without a craft).
#   m: scrap on its way, on the belt and at the inlet.
#   d: how far the work of all three together is behind what is asked for. g: what the supply owes, at most one scrap.
#   e: visits of the belt until its first scrap gets in, at most (13 for the whole belt), if a pulverizer takes it.
#   v: turns until the unloader is due, at most (6 from one to the next).
#   u: pulverizers that still have their turn in this tick. f, h: 1 if the belt, the unloader has.
# Nothing here says which pulverizer gets the scrap. The work lags at most what is in the print and
# still owed (Line). A scrap on its way is a craft for 13 ticks of the belt, more than three
# pulverizers use up in that time, so r keeps up with d (Due). If one has no scrap, the others
# hold at most ten each, so d is small (low); if all have some, they all work and d doesn't grow (Cap).


# Whether the sorter can hand on a scrap: yes; not before the unloader has drawn one; all three are full.
type Mode is Data:
  Open{}
  Shut{}
  Full{}

def Soon(+k: Nat, +r: Nat, +d: Nat, +e: Nat, +f: Nat) -> Data:
  T.Le(Nat.add(d, Nat.mul(3n, Nat.mul(e, k))), Nat.add(Nat.mul(r, k), Nat.add(Nat.mul(79n, k), Nat.mul(3n, Nat.mul(f, k)))))

def Frees(+k: Nat, +r: Nat, +d: Nat, +v: Nat, +h: Nat) -> Data:
  T.Le(Nat.add(d, Nat.mul(3n, Nat.mul(v, k))), Nat.add(Nat.mul(r, k), Nat.add(Nat.mul(76n, k), Nat.mul(3n, Nat.mul(h, k)))))

def Due(m: Nat, s: Mode, +k: Nat, +r: Nat, +d: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat) -> Data:
  match m s:
    case 0n s:
      Unit
    case 1n+n Open{}:
      Soon(k, r, d, e, f)
    case 1n+n Shut{}:
      M.Both(Frees(k, r, d, v, h), Soon(k, r, d, e, f))
    case 1n+n Full{}:
      Unit

def Line(+k: Nat, +g: Nat, +m: Nat, +r: Nat, +d: Nat) -> Data:
  T.Le(d, Nat.add(Nat.mul(r, k), Nat.add(Nat.mul(40n, Nat.mul(m, k)), g)))

def Cap(+k: Nat, +u: Nat, +d: Nat) -> Data:
  T.Le(d, Nat.add(Nat.mul(1000n, k), Nat.mul(u, k)))

def Tail(+e: Nat, +v: Nat) -> Data:
  M.Both(M.Both(T.Le(1n, e), T.Le(e, 13n)), M.Both(T.Le(1n, v), T.Le(v, 6n)))

def Pool(+k: Nat, +g: Nat, +m: Nat, +s: Mode, +r: Nat, +d: Nat, +e: Nat, +v: Nat, +u: Nat, +f: Nat, +h: Nat) -> Data:
  M.Both(M.Both(Line(k, g, m, r, d), Cap(k, u, d)), M.Both(Due(m, s, k, r, d, e, v, f, h), Tail(e, v)))

def times(+a: Nat, +c: Nat, +k: Nat, +h: T.Le(a, c)) -> T.Le(Nat.mul(a, k), Nat.mul(c, k)):
  A.mul_le_mul_r(a, c, k, h)

# ---- With so much scrap all is well ----

def rich_due(m: Nat, s: Mode, +k: Nat, +r: Nat, +d: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat, +rich: T.Le(Nat.mul(1159n, k), Nat.mul(r, k)), +cap: T.Le(d, Nat.mul(1003n, k)), +hi: T.Le(e, 13n), +six: T.Le(v, 6n)) -> Due(m, s, k, r, d, e, v, f, h):
  match m s:
    case 0n s:
      Unit{}
    case 1n+n Open{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.Times{79n, T.V{3n}}, T.Times{3n, T.V{4n}}}}}, [T.Claim{T.Times{1159n, T.V{3n}}, T.V{2n}}, T.Claim{T.V{0n}, T.Times{1003n, T.V{3n}}}, T.Claim{T.V{1n}, T.Times{13n, T.V{3n}}}, T.Claim{T.V{1n}, T.Times{13n, T.V{3n}}}, T.Claim{T.V{1n}, T.Times{13n, T.V{3n}}}], [d, Nat.mul(e, k), Nat.mul(r, k), k, Nat.mul(f, k)], (rich, (cap, (times(e, 13n, k, hi), (times(e, 13n, k, hi), (times(e, 13n, k, hi), Unit{}))))), {==})
    case 1n+n Shut{}:
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.Times{76n, T.V{3n}}, T.Times{3n, T.V{4n}}}}}, [T.Claim{T.Times{1159n, T.V{3n}}, T.V{2n}}, T.Claim{T.V{0n}, T.Times{1003n, T.V{3n}}}, T.Claim{T.V{1n}, T.Times{6n, T.V{3n}}}, T.Claim{T.V{1n}, T.Times{6n, T.V{3n}}}, T.Claim{T.V{1n}, T.Times{6n, T.V{3n}}}], [d, Nat.mul(v, k), Nat.mul(r, k), k, Nat.mul(h, k)], (rich, (cap, (times(v, 6n, k, six), (times(v, 6n, k, six), (times(v, 6n, k, six), Unit{}))))), {==}),
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.Times{79n, T.V{3n}}, T.Times{3n, T.V{4n}}}}}, [T.Claim{T.Times{1159n, T.V{3n}}, T.V{2n}}, T.Claim{T.V{0n}, T.Times{1003n, T.V{3n}}}, T.Claim{T.V{1n}, T.Times{13n, T.V{3n}}}, T.Claim{T.V{1n}, T.Times{13n, T.V{3n}}}, T.Claim{T.V{1n}, T.Times{13n, T.V{3n}}}], [d, Nat.mul(e, k), Nat.mul(r, k), k, Nat.mul(f, k)], (rich, (cap, (times(e, 13n, k, hi), (times(e, 13n, k, hi), (times(e, 13n, k, hi), Unit{}))))), {==}))
    case 1n+n Full{}:
      Unit{}

# What a full print has.
def Brim(s: Mode, +r: Nat) -> Data:
  match s:
    case Open{}:
      Unit
    case Shut{}:
      Unit
    case Full{}:
      T.Le(1200n, r)

# Scrap leaves the pulverizers: the sorter isn't shut by that.
def Eases(s: Mode, s2: Mode) -> Data:
  match s s2:
    case Open{} Shut{}:
      M.Yes(False{})
    case s s2:
      Unit

# ---- The belt's turn ----

# Its first scrap comes a step closer.
def slide_due(m: Nat, s: Mode, +k: Nat, +r: Nat, +d: Nat, +i: Nat, +v: Nat, +h: Nat, x: Due(m, s, k, r, d, 1n+i, v, 1n, h)) -> Due(m, s, k, r, d, i, v, 0n, h):
  match m s:
    case 0n s:
      Unit{}
    case 1n+n Open{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.Times{79n, T.V{3n}}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.Plus{T.V{3n}, T.V{1n}}}}, T.Plus{T.V{2n}, T.Plus{T.Times{79n, T.V{3n}}, T.Times{3n, T.Plus{T.V{3n}, T.K{0n}}}}}}], [d, Nat.mul(i, k), Nat.mul(r, k), k], (x, Unit{}), {==})
    case 1n+n Shut{}:
      (a, b) = x
      (a, T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.Times{79n, T.V{3n}}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.Plus{T.V{3n}, T.V{1n}}}}, T.Plus{T.V{2n}, T.Plus{T.Times{79n, T.V{3n}}, T.Times{3n, T.Plus{T.V{3n}, T.K{0n}}}}}}], [d, Nat.mul(i, k), Nat.mul(r, k), k], (b, Unit{}), {==}))
    case 1n+n Full{}:
      Unit{}

def slide(+k: Nat, +g: Nat, +m: Nat, +s: Mode, +r: Nat, +d: Nat, +i: Nat, +v: Nat, +u: Nat, +h: Nat, +some: T.Le(1n, i), x: Pool(k, g, m, s, r, d, 1n+i, v, u, 1n, h)) -> Pool(k, g, m, s, r, d, i, v, u, 0n, h):
  (a, (due, ((lo, hi), more))) = x
  (a, (slide_due(m, s, k, r, d, i, v, h, due), ((some, A.le_trans(i, 1n+i, 13n, A.le_succ(i), hi)), more)))

# The sorter refuses it, so it waits at the end.
def Closed(s: Mode) -> Data:
  match s:
    case Open{}:
      M.Yes(False{})
    case Shut{}:
      Unit
    case Full{}:
      Unit

def stuck_due(m: Nat, s: Mode, +k: Nat, +r: Nat, +d: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat, +shut: Closed(s), +v1: T.Le(1n, v), +h1: T.Le(h, 1n), x: Due(m, s, k, r, d, e, v, f, h)) -> Due(m, s, k, r, d, 1n, v, 0n, h):
  match m s:
    case 0n s:
      Unit{}
    case 1n+n Open{}:
      Empty.absurd(Soon(k, r, d, 1n, 0n), M.clash(shut))
    case 1n+n Shut{}:
      (+a, b) = x
      (a, T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.Plus{T.V{1n}, T.K{0n}}}}, T.Plus{T.V{2n}, T.Plus{T.Times{79n, T.V{1n}}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{3n}}}, T.Plus{T.V{2n}, T.Plus{T.Times{76n, T.V{1n}}, T.Times{3n, T.V{4n}}}}}, T.Claim{T.Times{1n, T.V{1n}}, T.V{3n}}, T.Claim{T.Times{1n, T.V{1n}}, T.V{3n}}, T.Claim{T.Times{1n, T.V{1n}}, T.V{3n}}, T.Claim{T.V{4n}, T.Times{1n, T.V{1n}}}, T.Claim{T.V{4n}, T.Times{1n, T.V{1n}}}, T.Claim{T.V{4n}, T.Times{1n, T.V{1n}}}], [d, k, Nat.mul(r, k), Nat.mul(v, k), Nat.mul(h, k)], (a, (times(1n, v, k, v1), (times(1n, v, k, v1), (times(1n, v, k, v1), (times(h, 1n, k, h1), (times(h, 1n, k, h1), (times(h, 1n, k, h1), Unit{}))))))), {==}))
    case 1n+n Full{}:
      Unit{}

def stuck(+k: Nat, +g: Nat, +m: Nat, +s: Mode, +r: Nat, +d: Nat, +e: Nat, +v: Nat, +u: Nat, +f: Nat, +h: Nat, +shut: Closed(s), +h1: T.Le(h, 1n), x: Pool(k, g, m, s, r, d, e, v, u, f, h)) -> Pool(k, g, m, s, r, d, 1n, v, u, 0n, h):
  (a, (due, (es, (v1, v6)))) = x
  +one = {v1 : T.Le(1n, v)}
  (a, (stuck_due(m, s, k, r, d, e, v, f, h, shut, one, h1, due), (({==}, {==}), (one, v6))))

# With no scrap on its way its turn changes nothing.
def none_due(s: Mode, +k: Nat, +r: Nat, +d: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat) -> Due(0n, s, k, r, d, e, v, f, h):
  match s:
    case Open{}:
      Unit{}
    case Shut{}:
      Unit{}
    case Full{}:
      Unit{}

def dry(+k: Nat, +g: Nat, +s: Mode, +r: Nat, +d: Nat, +e: Nat, +v: Nat, +u: Nat, +f: Nat, +h: Nat, x: Pool(k, g, 0n, s, r, d, e, v, u, f, h)) -> Pool(k, g, 0n, s, r, d, e, v, u, 0n, h):
  (a, (due, more)) = x
  (a, (none_due(s, k, r, d, e, v, 0n, h), more))

def more_r(+r: Nat, +k: Nat) -> T.Le(Nat.add(Nat.mul(40n, k), Nat.mul(r, k)), Nat.mul(Nat.add(40n, r), k)):
  A.le_of_eq(Nat.add(Nat.mul(40n, k), Nat.mul(r, k)), Nat.mul(Nat.add(40n, r), k), Equal.sym(Nat, Nat.mul(Nat.add(40n, r), k), Nat.add(Nat.mul(40n, k), Nat.mul(r, k)), A.add_mul(40n, r, k)))

def soon_got(+k: Nat, +r: Nat, +d: Nat, +e: Nat, +f: Nat, +ek1: T.Le(Nat.mul(1n, k), Nat.mul(e, k)), +fk1: T.Le(Nat.mul(f, k), Nat.mul(1n, k)), +x: Soon(k, r, d, e, f)) -> Soon(k, Nat.add(40n, r), d, 13n, 0n):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.Times{13n, T.V{1n}}}}, T.Plus{T.V{2n}, T.Plus{T.Times{79n, T.V{1n}}, T.Times{3n, T.Times{0n, T.V{1n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{3n}}}, T.Plus{T.V{4n}, T.Plus{T.Times{79n, T.V{1n}}, T.Times{3n, T.V{5n}}}}}, T.Claim{T.Times{1n, T.V{1n}}, T.V{3n}}, T.Claim{T.Times{1n, T.V{1n}}, T.V{3n}}, T.Claim{T.Times{1n, T.V{1n}}, T.V{3n}}, T.Claim{T.V{5n}, T.Times{1n, T.V{1n}}}, T.Claim{T.V{5n}, T.Times{1n, T.V{1n}}}, T.Claim{T.V{5n}, T.Times{1n, T.V{1n}}}, T.Claim{T.Plus{T.Times{40n, T.V{1n}}, T.V{4n}}, T.V{2n}}], [d, k, Nat.mul(Nat.add(40n, r), k), Nat.mul(e, k), Nat.mul(r, k), Nat.mul(f, k)], (x, (ek1, (ek1, (ek1, (fk1, (fk1, (fk1, (more_r(r, k), Unit{})))))))), {==})

def frees_got(+k: Nat, +r: Nat, +d: Nat, +e: Nat, +f: Nat, +h: Nat, +ek1: T.Le(Nat.mul(1n, k), Nat.mul(e, k)), +fk1: T.Le(Nat.mul(f, k), Nat.mul(1n, k)), +x: Soon(k, r, d, e, f)) -> Frees(k, Nat.add(40n, r), d, 6n, h):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.Times{6n, T.V{1n}}}}, T.Plus{T.V{2n}, T.Plus{T.Times{76n, T.V{1n}}, T.Times{3n, T.V{3n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{4n}}}, T.Plus{T.V{5n}, T.Plus{T.Times{79n, T.V{1n}}, T.Times{3n, T.V{6n}}}}}, T.Claim{T.Times{1n, T.V{1n}}, T.V{4n}}, T.Claim{T.Times{1n, T.V{1n}}, T.V{4n}}, T.Claim{T.Times{1n, T.V{1n}}, T.V{4n}}, T.Claim{T.V{6n}, T.Times{1n, T.V{1n}}}, T.Claim{T.V{6n}, T.Times{1n, T.V{1n}}}, T.Claim{T.V{6n}, T.Times{1n, T.V{1n}}}, T.Claim{T.Plus{T.Times{40n, T.V{1n}}, T.V{5n}}, T.V{2n}}], [d, k, Nat.mul(Nat.add(40n, r), k), Nat.mul(h, k), Nat.mul(e, k), Nat.mul(r, k), Nat.mul(f, k)], (x, (ek1, (ek1, (ek1, (fk1, (fk1, (fk1, (more_r(r, k), Unit{})))))))), {==})

# A pulverizer gets the first scrap. After that the next may have the whole belt before it,
# and the unloader a whole round.
def give_due(m: Nat, s2: Mode, +k: Nat, +r: Nat, +d: Nat, +e: Nat, +f: Nat, +h: Nat, +ek1: T.Le(Nat.mul(1n, k), Nat.mul(e, k)), +fk1: T.Le(Nat.mul(f, k), Nat.mul(1n, k)), +x: Soon(k, r, d, e, f)) -> Due(m, s2, k, Nat.add(40n, r), d, 13n, 6n, 0n, h):
  match m s2:
    case 0n s2:
      none_due(s2, k, Nat.add(40n, r), d, 13n, 6n, 0n, h)
    case 1n+n Open{}:
      soon_got(k, r, d, e, f, ek1, fk1, x)
    case 1n+n Shut{}:
      (frees_got(k, r, d, e, f, h, ek1, fk1, x), soon_got(k, r, d, e, f, ek1, fk1, x))
    case 1n+n Full{}:
      Unit{}

def give(+k: Nat, +g: Nat, +m: Nat, +s2: Mode, +r: Nat, +d: Nat, +e: Nat, +v: Nat, +u: Nat, +f: Nat, +h: Nat, +f1: T.Le(f, 1n), x: Pool(k, g, 1n+m, Open{}, r, d, e, v, u, f, h)) -> Pool(k, g, m, s2, Nat.add(40n, r), d, 13n, 6n, u, 0n, h):
  ((line, cap), (due, ((e1, hi), more))) = x
  ((T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Times{40n, T.V{2n}}, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{4n}, T.Plus{T.Times{40n, T.Plus{T.V{5n}, T.V{2n}}}, T.V{3n}}}}, T.Claim{T.Plus{T.Times{40n, T.V{5n}}, T.V{4n}}, T.V{1n}}], [d, Nat.mul(Nat.add(40n, r), k), Nat.mul(m, k), g, Nat.mul(r, k), k], (line, (more_r(r, k), Unit{})), {==}), cap), (give_due(m, s2, k, r, d, e, f, h, times(1n, e, k, e1), times(f, 1n, k, f1), due), (({==}, {==}), ({==}, {==}))))

# ---- A pulverizer's turn ----

# One of them has no scrap: 20 scrap and three crafts at most.
def low_due(m: Nat, s: Mode, +k: Nat, +g: Nat, +r: Nat, +d: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat, +few: T.Le(r, 917n), +g40: T.Le(g, Nat.mul(40n, k)), +f1: T.Le(f, 1n), +full: Brim(s, r), +line: Line(k, g, m, r, d), x: Due(m, s, k, r, d, e, v, f, h)) -> T.Le(d, Nat.mul(1000n, k)):
  match m s:
    case 0n s:
      T.lin(T.Claim{T.V{0n}, T.Times{1000n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.Plus{T.K{0n}, T.V{3n}}}}, T.Claim{T.V{3n}, T.Times{40n, T.V{1n}}}, T.Claim{T.V{2n}, T.Times{917n, T.V{1n}}}], [d, k, Nat.mul(r, k), g], (line, (g40, (times(r, 917n, k, few), Unit{}))), {==})
    case 1n+n Open{}:
      T.lin(T.Claim{T.V{0n}, T.Times{1000n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Times{79n, T.V{1n}}, T.Times{3n, T.V{4n}}}}}, T.Claim{T.V{4n}, T.Times{1n, T.V{1n}}}, T.Claim{T.V{4n}, T.Times{1n, T.V{1n}}}, T.Claim{T.V{4n}, T.Times{1n, T.V{1n}}}, T.Claim{T.V{3n}, T.Times{917n, T.V{1n}}}], [d, k, Nat.mul(e, k), Nat.mul(r, k), Nat.mul(f, k)], (x, (times(f, 1n, k, f1), (times(f, 1n, k, f1), (times(f, 1n, k, f1), (times(r, 917n, k, few), Unit{}))))), {==})
    case 1n+n Shut{}:
      (a, b) = x
      T.lin(T.Claim{T.V{0n}, T.Times{1000n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Times{79n, T.V{1n}}, T.Times{3n, T.V{4n}}}}}, T.Claim{T.V{4n}, T.Times{1n, T.V{1n}}}, T.Claim{T.V{4n}, T.Times{1n, T.V{1n}}}, T.Claim{T.V{4n}, T.Times{1n, T.V{1n}}}, T.Claim{T.V{3n}, T.Times{917n, T.V{1n}}}], [d, k, Nat.mul(e, k), Nat.mul(r, k), Nat.mul(f, k)], (b, (times(f, 1n, k, f1), (times(f, 1n, k, f1), (times(f, 1n, k, f1), (times(r, 917n, k, few), Unit{}))))), {==})
    case 1n+n Full{}:
      Empty.absurd(T.Le(d, Nat.mul(1000n, k)), M.clash(A.le_trans(1200n, r, 917n, full, few)))

def low(+k: Nat, +g: Nat, +m: Nat, +s: Mode, +r: Nat, +d: Nat, +e: Nat, +v: Nat, +u: Nat, +f: Nat, +h: Nat, +few: T.Le(r, 917n), +g40: T.Le(g, Nat.mul(40n, k)), +f1: T.Le(f, 1n), +full: Brim(s, r), x: Pool(k, g, m, s, r, d, e, v, u, f, h)) -> T.Le(d, Nat.mul(1000n, k)):
  ((+line, cap), (due, tail)) = x
  low_due(m, s, k, g, r, d, e, v, f, h, few, g40, f1, full, line, due)

# A turn without work.
def waits(+k: Nat, +g: Nat, +m: Nat, +s: Mode, +r: Nat, +d: Nat, +e: Nat, +v: Nat, +u: Nat, +f: Nat, +h: Nat, +less: T.Le(d, Nat.mul(1000n, k)), x: Pool(k, g, m, s, r, d, e, v, 1n+u, f, h)) -> Pool(k, g, m, s, r, d, e, v, u, f, h):
  ((line, cap), more) = x
  ((line, T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{1000n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.V{0n}, T.Times{1000n, T.V{1n}}}], [d, k, Nat.mul(u, k)], (less, Unit{}), {==})), more)

# y: this turn's tick of work is off what is behind, or nothing is behind. r2: the scrap is good for one tick less.
def work_due(m: Nat, s: Mode, s2: Mode, +k: Nat, +r: Nat, +d: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat, +r2: Nat, +c: Nat, +step: T.Le(Nat.mul(r, k), Nat.add(Nat.mul(r2, k), Nat.mul(1n, k))), +le: T.Le(Nat.add(c, Nat.mul(1n, k)), d), +eases: Eases(s, s2), +full: Brim(s, r), +cap: T.Le(d, Nat.mul(1003n, k)), +hi: T.Le(e, 13n), +six: T.Le(v, 6n),
  x: Due(m, s, k, r, d, e, v, f, h)) -> Due(m, s2, k, r2, c, e, v, f, h):
  match m s s2:
    case 0n s s2:
      none_due(s2, k, r2, c, e, v, f, h)
    case 1n+n Open{} Open{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.Times{79n, T.V{3n}}, T.Times{3n, T.V{4n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{3n}}}, T.V{5n}}, T.Claim{T.V{6n}, T.Plus{T.V{2n}, T.Times{1n, T.V{3n}}}}, T.Claim{T.Plus{T.V{5n}, T.Times{3n, T.V{1n}}}, T.Plus{T.V{6n}, T.Plus{T.Times{79n, T.V{3n}}, T.Times{3n, T.V{4n}}}}}], [c, Nat.mul(e, k), Nat.mul(r2, k), k, Nat.mul(f, k), d, Nat.mul(r, k)], (le, (step, (x, Unit{}))), {==})
    case 1n+n Open{} Shut{}:
      Empty.absurd(M.Both(Frees(k, r2, c, v, h), Soon(k, r2, c, e, f)), M.clash(eases))
    case 1n+n Shut{} Open{}:
      (a, b) = x
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.Times{79n, T.V{3n}}, T.Times{3n, T.V{4n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{3n}}}, T.V{5n}}, T.Claim{T.V{6n}, T.Plus{T.V{2n}, T.Times{1n, T.V{3n}}}}, T.Claim{T.Plus{T.V{5n}, T.Times{3n, T.V{1n}}}, T.Plus{T.V{6n}, T.Plus{T.Times{79n, T.V{3n}}, T.Times{3n, T.V{4n}}}}}], [c, Nat.mul(e, k), Nat.mul(r2, k), k, Nat.mul(f, k), d, Nat.mul(r, k)], (le, (step, (b, Unit{}))), {==})
    case 1n+n Shut{} Shut{}:
      (a, b) = x
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.Times{76n, T.V{3n}}, T.Times{3n, T.V{4n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{3n}}}, T.V{5n}}, T.Claim{T.V{6n}, T.Plus{T.V{2n}, T.Times{1n, T.V{3n}}}}, T.Claim{T.Plus{T.V{5n}, T.Times{3n, T.V{1n}}}, T.Plus{T.V{6n}, T.Plus{T.Times{76n, T.V{3n}}, T.Times{3n, T.V{4n}}}}}], [c, Nat.mul(v, k), Nat.mul(r2, k), k, Nat.mul(h, k), d, Nat.mul(r, k)], (le, (step, (a, Unit{}))), {==}),
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.Times{79n, T.V{3n}}, T.Times{3n, T.V{4n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{3n}}}, T.V{5n}}, T.Claim{T.V{6n}, T.Plus{T.V{2n}, T.Times{1n, T.V{3n}}}}, T.Claim{T.Plus{T.V{5n}, T.Times{3n, T.V{1n}}}, T.Plus{T.V{6n}, T.Plus{T.Times{79n, T.V{3n}}, T.Times{3n, T.V{4n}}}}}], [c, Nat.mul(e, k), Nat.mul(r2, k), k, Nat.mul(f, k), d, Nat.mul(r, k)], (le, (step, (b, Unit{}))), {==}))
    case 1n++n Full{} +s2:
      rich_due(1n+n, s2, k, r2, c, e, v, f, h, T.lin(T.Claim{T.Times{1159n, T.V{0n}}, T.V{1n}}, [T.Claim{T.Times{1200n, T.V{0n}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.Times{1n, T.V{0n}}}}], [k, Nat.mul(r2, k), Nat.mul(r, k)], (times(1200n, r, k, full), (step, Unit{})), {==}), T.lin(T.Claim{T.V{0n}, T.Times{1003n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{1n}}}, T.V{2n}}, T.Claim{T.V{2n}, T.Times{1003n, T.V{1n}}}], [c, k, d], (le, (cap, Unit{})), {==}), hi, six)
    case 1n+n Open{} Full{}:
      Unit{}
    case 1n+n Shut{} Full{}:
      Unit{}

# Nothing behind: nothing is due.
def idle_due(m: Nat, s: Mode, +k: Nat, +r: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat, +hi: T.Le(e, 13n), +six: T.Le(v, 6n)) -> Due(m, s, k, r, 0n, e, v, f, h):
  match m s:
    case 0n s:
      none_due(s, k, r, 0n, e, v, f, h)
    case 1n+n Open{}:
      T.lin(T.Claim{T.Plus{T.K{0n}, T.Times{3n, T.V{0n}}}, T.Plus{T.V{1n}, T.Plus{T.Times{79n, T.V{2n}}, T.Times{3n, T.V{3n}}}}}, [T.Claim{T.V{0n}, T.Times{13n, T.V{2n}}}, T.Claim{T.V{0n}, T.Times{13n, T.V{2n}}}, T.Claim{T.V{0n}, T.Times{13n, T.V{2n}}}], [Nat.mul(e, k), Nat.mul(r, k), k, Nat.mul(f, k)], (times(e, 13n, k, hi), (times(e, 13n, k, hi), (times(e, 13n, k, hi), Unit{}))), {==})
    case 1n+n Shut{}:
      (T.lin(T.Claim{T.Plus{T.K{0n}, T.Times{3n, T.V{0n}}}, T.Plus{T.V{1n}, T.Plus{T.Times{76n, T.V{2n}}, T.Times{3n, T.V{3n}}}}}, [T.Claim{T.V{0n}, T.Times{6n, T.V{2n}}}, T.Claim{T.V{0n}, T.Times{6n, T.V{2n}}}, T.Claim{T.V{0n}, T.Times{6n, T.V{2n}}}], [Nat.mul(v, k), Nat.mul(r, k), k, Nat.mul(h, k)], (times(v, 6n, k, six), (times(v, 6n, k, six), (times(v, 6n, k, six), Unit{}))), {==}),
        T.lin(T.Claim{T.Plus{T.K{0n}, T.Times{3n, T.V{0n}}}, T.Plus{T.V{1n}, T.Plus{T.Times{79n, T.V{2n}}, T.Times{3n, T.V{3n}}}}}, [T.Claim{T.V{0n}, T.Times{13n, T.V{2n}}}, T.Claim{T.V{0n}, T.Times{13n, T.V{2n}}}, T.Claim{T.V{0n}, T.Times{13n, T.V{2n}}}], [Nat.mul(e, k), Nat.mul(r, k), k, Nat.mul(f, k)], (times(e, 13n, k, hi), (times(e, 13n, k, hi), (times(e, 13n, k, hi), Unit{}))), {==}))
    case 1n+n Full{}:
      Unit{}

# After a tick of work: at most that tick is off what is behind.
def Worked(+k: Nat, +g: Nat, +m: Nat, +s2: Mode, +r2: Nat, +d: Nat, +e: Nat, +v: Nat, +u: Nat, +f: Nat, +h: Nat) -> Type:
  &c:Nat -> M.Both(T.Le(d, Nat.add(c, Nat.mul(1n, k))), Pool(k, g, m, s2, r2, c, e, v, u, f, h))

def cap3(+k: Nat, +u: Nat, +d: Nat, +u2: T.Le(1n+u, 3n), +cap: Cap(k, 1n+u, d)) -> T.Le(d, Nat.mul(1003n, k)):
  T.lin(T.Claim{T.V{0n}, T.Times{1003n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{1000n, T.V{1n}}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.Times{3n, T.V{1n}}}], [d, k, Nat.mul(u, k)], (cap, (times(1n+u, 3n, k, u2), Unit{})), {==})

def works_at(+k: Nat, +g: Nat, +m: Nat, +s: Mode, +s2: Mode, +r: Nat, +r2: Nat, +d: Nat, +e: Nat, +v: Nat, +u: Nat, +f: Nat, +h: Nat, +step: T.Le(Nat.mul(r, k), Nat.add(Nat.mul(r2, k), Nat.mul(1n, k))), +eases: Eases(s, s2), +full: Brim(s, r), +u2: T.Le(1n+u, 3n), o: S.Lessened(d, Nat.mul(1n, k)),
  x: Pool(k, g, m, s, r, d, e, v, 1n+u, f, h)) -> Worked(k, g, m, s2, r2, d, e, v, u, f, h):
  (+c, (less, or)) = o
  match or:
    case Inl{+le}:
      ((line, cap_), (due, ((lo, hi_), (v1, v6_)))) = x
      +cap = {cap_ : Cap(k, 1n+u, d)}
      +hi = {hi_ : T.Le(e, 13n)}
      +v6 = {v6_ : T.Le(v, 6n)}
      (c, (less, ((T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Times{40n, T.V{2n}}, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{4n}}}, T.V{5n}}, T.Claim{T.V{6n}, T.Plus{T.V{1n}, T.Times{1n, T.V{4n}}}}, T.Claim{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.Times{40n, T.V{2n}}, T.V{3n}}}}], [c, Nat.mul(r2, k), Nat.mul(m, k), g, k, d, Nat.mul(r, k)], (le, (step, (line, Unit{}))), {==}), T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{1000n, T.V{1n}}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{1n}}}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.Times{1000n, T.V{1n}}, T.Plus{T.V{1n}, T.V{2n}}}}], [c, k, Nat.mul(u, k), d], (le, (cap, Unit{})), {==})),
        (work_due(m, s, s2, k, r, d, e, v, f, h, r2, c, step, le, eases, full, cap3(k, u, d, u2, cap), hi, v6, due), ((lo, hi), (v1, v6))))))
    case Inr{+z}:
      (two, (due, ((lo, hi_), (v1, v6_)))) = x
      +hi = {hi_ : T.Le(e, 13n)}
      +v6 = {v6_ : T.Le(v, 6n)}
      (0n, ((%z : T.Le(d, Nat.add(_, Nat.mul(1n, k)))
        less), ((A.zero_le(Nat.add(Nat.mul(r2, k), Nat.add(Nat.mul(40n, Nat.mul(m, k)), g))), A.zero_le(Nat.add(Nat.mul(1000n, k), Nat.mul(u, k)))),
          (idle_due(m, s2, k, r2, e, v, f, h, hi, v6), ((lo, hi), (v1, v6))))))

def works(+k: Nat, +g: Nat, +m: Nat, +s: Mode, +s2: Mode, +r: Nat, +r2: Nat, +d: Nat, +e: Nat, +v: Nat, +u: Nat, +f: Nat, +h: Nat, +step: T.Le(r, Nat.add(r2, 1n)), +eases: Eases(s, s2), +full: Brim(s, r), +u2: T.Le(1n+u, 3n),
  x: Pool(k, g, m, s, r, d, e, v, 1n+u, f, h)) -> Worked(k, g, m, s2, r2, d, e, v, u, f, h):
  works_at(k, g, m, s, s2, r, r2, d, e, v, u, f, h, (%A.add_mul(r2, 1n, k) : T.Le(Nat.mul(r, k), _); times(r, Nat.add(r2, 1n), k, step)), eases, full, u2, S.lessen(d, Nat.mul(1n, k)), x)

# ---- The unloader's turn ----

# It isn't due yet.
def near_due(m: Nat, s: Mode, +k: Nat, +r: Nat, +d: Nat, +e: Nat, +j: Nat, +f: Nat, x: Due(m, s, k, r, d, e, 1n+j, f, 1n)) -> Due(m, s, k, r, d, e, j, f, 0n):
  match m s:
    case 0n s:
      Unit{}
    case 1n+n Open{}:
      x
    case 1n+n Shut{}:
      (a, b) = x
      (T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{1n}}}, T.Plus{T.V{2n}, T.Plus{T.Times{76n, T.V{3n}}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.Plus{T.V{3n}, T.V{1n}}}}, T.Plus{T.V{2n}, T.Plus{T.Times{76n, T.V{3n}}, T.Times{3n, T.Plus{T.V{3n}, T.K{0n}}}}}}], [d, Nat.mul(j, k), Nat.mul(r, k), k], (a, Unit{}), {==}), b)
    case 1n+n Full{}:
      Unit{}

def nears(+k: Nat, +g: Nat, +m: Nat, +s: Mode, +r: Nat, +d: Nat, +e: Nat, +j: Nat, +u: Nat, +f: Nat, +some: T.Le(1n, j), x: Pool(k, g, m, s, r, d, e, 1n+j, u, f, 1n)) -> Pool(k, g, m, s, r, d, e, j, u, f, 0n):
  (a, (due, (es, (v1, v6)))) = x
  (a, (near_due(m, s, k, r, d, e, j, f, due), (es, (some, A.le_trans(j, 1n+j, 6n, A.le_succ(j), v6)))))

# It is due. If the sorter was shut, it is open now; if it shuts by that, the third had ten.
def Draws(s: Mode, s2: Mode, +r: Nat) -> Data:
  match s s2:
    case Open{} Shut{}:
      T.Le(1159n, r)
    case Shut{} Shut{}:
      M.Yes(False{})
    case Full{} s2:
      T.Le(1159n, r)
    case s s2:
      Unit

def draw_due(m: Nat, s: Mode, s2: Mode, +k: Nat, +r: Nat, +d: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat, +dr: Draws(s, s2, r), +cap: T.Le(d, Nat.mul(1003n, k)), +hi: T.Le(e, 13n), x: Due(m, s, k, r, d, e, v, f, h)) -> Due(m, s2, k, r, d, e, 6n, f, 0n):
  match m s s2:
    case 0n s s2:
      none_due(s2, k, r, d, e, 6n, f, 0n)
    case 1n+n Open{} Open{}:
      x
    case 1n++n Open{} Shut{}:
      rich_due(1n+n, Shut{}, k, r, d, e, 6n, f, 0n, times(1159n, r, k, dr), cap, hi, {==})
    case 1n+n Shut{} Open{}:
      (a, b) = x
      b
    case 1n+n Shut{} Shut{}:
      Empty.absurd(M.Both(Frees(k, r, d, 6n, 0n), Soon(k, r, d, e, f)), M.clash(dr))
    case 1n++n Full{} +s2:
      rich_due(1n+n, s2, k, r, d, e, 6n, f, 0n, times(1159n, r, k, dr), cap, hi, {==})
    case 1n+n Open{} Full{}:
      Unit{}
    case 1n+n Shut{} Full{}:
      Unit{}

def cap_most(+k: Nat, +u: Nat, +d: Nat, +u3: T.Le(u, 3n), +cap: Cap(k, u, d)) -> T.Le(d, Nat.mul(1003n, k)):
  T.lin(T.Claim{T.V{0n}, T.Times{1003n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{1000n, T.V{1n}}, T.V{2n}}}, T.Claim{T.V{2n}, T.Times{3n, T.V{1n}}}], [d, k, Nat.mul(u, k)], (cap, (times(u, 3n, k, u3), Unit{})), {==})

def draws(+k: Nat, +g: Nat, +m: Nat, +s: Mode, +r: Nat, +d: Nat, +e: Nat, +v: Nat, +s2: Mode, +u: Nat, +f: Nat, +h: Nat, +u3: T.Le(u, 3n), +dr: Draws(s, s2, r), x: Pool(k, g, m, s, r, d, e, v, u, f, h)) -> Pool(k, g, m, s2, r, d, e, 6n, u, f, 0n):
  ((line, cap_), (due, ((lo, hi_), more))) = x
  +cap = {cap_ : Cap(k, u, d)}
  +hi = {hi_ : T.Le(e, 13n)}
  ((line, cap), (draw_due(m, s, s2, k, r, d, e, v, f, h, dr, cap_most(k, u, d, u3, cap), hi, due), ((lo, hi), ({==}, {==}))))

# ---- The start of a tick ----

# A scrap is on its way from now on.
def due_new(s: Mode, +k: Nat, +g: Nat, +r: Nat, +d: Nat, +x: Nat, +e: Nat, +v: Nat, +n: Nat, +hx: T.Le(x, Nat.mul(3n, k)), +g40: T.Le(g, Nat.mul(40n, k)), +hi: T.Le(e, 13n), +six: T.Le(v, 6n), +line: Line(k, g, 0n, r, d)) -> Due(1n+n, s, k, r, Nat.add(d, x), e, v, 1n, 1n):
  match s:
    case Open{}:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{3n, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Times{79n, T.V{4n}}, T.Times{3n, T.Plus{T.V{4n}, T.K{0n}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.Plus{T.K{0n}, T.V{5n}}}}, T.Claim{T.V{1n}, T.Times{3n, T.V{4n}}}, T.Claim{T.V{5n}, T.Times{40n, T.V{4n}}}, T.Claim{T.V{2n}, T.Times{13n, T.V{4n}}}, T.Claim{T.V{2n}, T.Times{13n, T.V{4n}}}, T.Claim{T.V{2n}, T.Times{13n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(r, k), k, g], (line, (hx, (g40, (times(e, 13n, k, hi), (times(e, 13n, k, hi), (times(e, 13n, k, hi), Unit{})))))), {==})
    case Shut{}:
      (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{3n, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Times{76n, T.V{4n}}, T.Times{3n, T.Plus{T.V{4n}, T.K{0n}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.Plus{T.K{0n}, T.V{5n}}}}, T.Claim{T.V{1n}, T.Times{3n, T.V{4n}}}, T.Claim{T.V{5n}, T.Times{40n, T.V{4n}}}, T.Claim{T.V{2n}, T.Times{6n, T.V{4n}}}, T.Claim{T.V{2n}, T.Times{6n, T.V{4n}}}, T.Claim{T.V{2n}, T.Times{6n, T.V{4n}}}], [d, x, Nat.mul(v, k), Nat.mul(r, k), k, g], (line, (hx, (g40, (times(v, 6n, k, six), (times(v, 6n, k, six), (times(v, 6n, k, six), Unit{})))))), {==}),
        T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{3n, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Times{79n, T.V{4n}}, T.Times{3n, T.Plus{T.V{4n}, T.K{0n}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.Plus{T.K{0n}, T.V{5n}}}}, T.Claim{T.V{1n}, T.Times{3n, T.V{4n}}}, T.Claim{T.V{5n}, T.Times{40n, T.V{4n}}}, T.Claim{T.V{2n}, T.Times{13n, T.V{4n}}}, T.Claim{T.V{2n}, T.Times{13n, T.V{4n}}}, T.Claim{T.V{2n}, T.Times{13n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(r, k), k, g], (line, (hx, (g40, (times(e, 13n, k, hi), (times(e, 13n, k, hi), (times(e, 13n, k, hi), Unit{})))))), {==}))
    case Full{}:
      Unit{}

def due_old(m: Nat, s: Mode, +k: Nat, +r: Nat, +d: Nat, +x: Nat, +e: Nat, +v: Nat, +n: Nat, +hx: T.Le(x, Nat.mul(3n, k)), o: Due(1n+m, s, k, r, d, e, v, 0n, 0n)) -> Due(1n+n, s, k, r, Nat.add(d, x), e, v, 1n, 1n):
  match s:
    case Open{}:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{3n, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Times{79n, T.V{4n}}, T.Times{3n, T.Plus{T.V{4n}, T.K{0n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Times{79n, T.V{4n}}, T.K{0n}}}}, T.Claim{T.V{1n}, T.Times{3n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(r, k), k], (o, (hx, Unit{})), {==})
    case Shut{}:
      (a, b) = o
      (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{3n, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Times{76n, T.V{4n}}, T.Times{3n, T.Plus{T.V{4n}, T.K{0n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Times{76n, T.V{4n}}, T.K{0n}}}}, T.Claim{T.V{1n}, T.Times{3n, T.V{4n}}}], [d, x, Nat.mul(v, k), Nat.mul(r, k), k], (a, (hx, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{3n, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Times{79n, T.V{4n}}, T.Times{3n, T.Plus{T.V{4n}, T.K{0n}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{2n}}}, T.Plus{T.V{3n}, T.Plus{T.Times{79n, T.V{4n}}, T.K{0n}}}}, T.Claim{T.V{1n}, T.Times{3n, T.V{4n}}}], [d, x, Nat.mul(e, k), Nat.mul(r, k), k], (b, (hx, Unit{})), {==}))
    case Full{}:
      Unit{}

def due_day(m: Nat, b: Nat, +s: Mode, +k: Nat, +g: Nat, +r: Nat, +d: Nat, +x: Nat, +e: Nat, +v: Nat, +hx: T.Le(x, Nat.mul(3n, k)), +g40: T.Le(g, Nat.mul(40n, k)), +hi: T.Le(e, 13n), +six: T.Le(v, 6n), +line: Line(k, g, m, r, d), o: Due(m, s, k, r, d, e, v, 0n, 0n)) -> Due(Nat.add(b, m), s, k, r, Nat.add(d, x), e, v, 1n, 1n):
  match m b:
    case 0n 0n:
      none_due(s, k, r, Nat.add(d, x), e, v, 1n, 1n)
    case 0n 1n++c:
      due_new(s, k, g, r, d, x, e, v, Nat.add(c, 0n), hx, g40, hi, six, line)
    case 1n++p 0n:
      due_old(p, s, k, r, d, x, e, v, p, hx, o)
    case 1n++p 1n++c:
      due_old(p, s, k, r, d, x, e, v, Nat.add(c, 1n+p), hx, o)

# x: what all three are asked for, at most three ticks of work. b scrap came, and the supply owes g2 now.
def day(+k: Nat, +g: Nat, +m: Nat, +s: Mode, +r: Nat, +d: Nat, +e: Nat, +v: Nat, +g2: Nat, +b: Nat, +x: Nat, +hx: T.Le(x, Nat.mul(3n, k)), +g40: T.Le(g, Nat.mul(40n, k)), +owe: T.Le(Nat.add(g, x), Nat.add(g2, Nat.mul(40n, Nat.mul(b, k)))), p: Pool(k, g, m, s, r, d, e, v, 0n, 0n, 0n)) -> Pool(k, g2, Nat.add(b, m), s, r, Nat.add(d, x), e, v, 3n, 1n, 1n):
  ((line_, cap), (due, ((lo, hi_), (v1, v6_)))) = p
  +line = {line_ : Line(k, g, m, r, d)}
  +hi = {hi_ : T.Le(e, 13n)}
  +v6 = {v6_ : T.Le(v, 6n)}
  +sum = {A.le_of_eq(Nat.add(Nat.mul(b, k), Nat.mul(m, k)), Nat.mul(Nat.add(b, m), k), Equal.sym(Nat, Nat.mul(Nat.add(b, m), k), Nat.add(Nat.mul(b, k), Nat.mul(m, k)), A.add_mul(b, m, k))) : T.Le(Nat.add(Nat.mul(b, k), Nat.mul(m, k)), Nat.mul(Nat.add(b, m), k))}
  ((T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Times{40n, T.V{3n}}, T.V{4n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.Plus{T.Times{40n, T.V{5n}}, T.V{6n}}}}, T.Claim{T.Plus{T.V{6n}, T.V{1n}}, T.Plus{T.V{4n}, T.Times{40n, T.V{7n}}}}, T.Claim{T.Times{40n, T.Plus{T.V{7n}, T.V{5n}}}, T.Times{40n, T.V{3n}}}], [d, x, Nat.mul(r, k), Nat.mul(Nat.add(b, m), k), g2, Nat.mul(m, k), g, Nat.mul(b, k)], (line, (owe, (A.mul_le_mul_l(40n, Nat.add(Nat.mul(b, k), Nat.mul(m, k)), Nat.mul(Nat.add(b, m), k), sum), Unit{}))), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{1000n, T.V{2n}}, T.Times{3n, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{1000n, T.V{2n}}, T.K{0n}}}, T.Claim{T.V{1n}, T.Times{3n, T.V{2n}}}], [d, x, k], (cap, (hx, Unit{})), {==})),
    (due_day(m, b, s, k, g, r, d, x, e, v, hx, g40, hi, v6, line, due), ((lo, hi), (v1, v6))))

# The inlet is full: six or more are on their way, and the supply owes nothing.
def full_line(s: Mode, +k: Nat, +n: Nat, +r: Nat, +d: Nat, +e: Nat, +v: Nat, +n2: Nat, +full: Brim(s, r), +cap: T.Le(d, Nat.mul(1003n, k)), o: Due(6n+n, s, k, r, d, e, v, 1n, 1n)) -> Line(k, 0n, 6n+n2, r, d):
  match s:
    case Open{}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.V{3n}}}}}}}}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{4n}}}, T.Plus{T.V{1n}, T.Plus{T.Times{79n, T.V{2n}}, T.Times{3n, T.Plus{T.V{2n}, T.K{0n}}}}}}], [d, Nat.mul(r, k), k, Nat.mul(n2, k), Nat.mul(e, k)], (o, Unit{}), {==})
    case Shut{}:
      (a, b) = o
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.V{3n}}}}}}}}, T.K{0n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.V{4n}}}, T.Plus{T.V{1n}, T.Plus{T.Times{79n, T.V{2n}}, T.Times{3n, T.Plus{T.V{2n}, T.K{0n}}}}}}], [d, Nat.mul(r, k), k, Nat.mul(n2, k), Nat.mul(e, k)], (b, Unit{}), {==})
    case Full{}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.Times{40n, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.V{3n}}}}}}}}, T.K{0n}}}}, [T.Claim{T.V{0n}, T.Times{1003n, T.V{2n}}}, T.Claim{T.Times{1200n, T.V{2n}}, T.V{1n}}], [d, Nat.mul(r, k), k, Nat.mul(n2, k)], (cap, (times(1200n, r, k, full), Unit{})), {==})

def full_due(s: Mode, +n: Nat, +n2: Nat, +k: Nat, +r: Nat, +d: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat, o: Due(1n+n, s, k, r, d, e, v, f, h)) -> Due(1n+n2, s, k, r, d, e, v, f, h):
  match s:
    case Open{}:
      o
    case Shut{}:
      o
    case Full{}:
      Unit{}

def brims(+k: Nat, +g: Nat, +n: Nat, +n2: Nat, +s: Mode, +r: Nat, +d: Nat, +e: Nat, +v: Nat, +full: Brim(s, r), x: Pool(k, g, 6n+n, s, r, d, e, v, 3n, 1n, 1n)) -> Pool(k, 0n, 6n+n2, s, r, d, e, v, 3n, 1n, 1n):
  ((line, cap_), (due_, tail)) = x
  +cap = {cap_ : Cap(k, 3n, d)}
  +due = {due_ : Due(6n+n, s, k, r, d, e, v, 1n, 1n)}
  ((full_line(s, k, n, r, d, e, v, n2, full, cap_most(k, 3n, d, {==}, cap), due), cap), (full_due(s, 5n+n, 5n+n2, k, r, d, e, v, 1n, 1n, due), tail))

# Nothing done, nothing asked.
def begins(+k: Nat, +s: Mode, +r: Nat) -> Pool(k, 0n, 0n, s, r, 0n, 13n, 6n, 0n, 0n, 0n):
  ((A.zero_le(Nat.add(Nat.mul(r, k), Nat.add(Nat.mul(40n, Nat.mul(0n, k)), 0n))), A.zero_le(Nat.add(Nat.mul(1000n, k), Nat.mul(0n, k)))), (none_due(s, k, r, 0n, 13n, 6n, 0n, 0n), (({==}, {==}), ({==}, {==}))))
