import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PlastSums.bend as S
import ./Timing.bend as T

# The sums behind two plastanium compressors that share one belt in, without the machine.
# Written by explore/plast/proof/pre.py from balance.src.
#
# k is one working tick of one compressor, in a unit that makes everything whole. One
# titanium is 30 ticks of work, a craft 60. Of one compressor and the other:
#   a, b: titanium it holds. la, lb: ticks its craft has to go at most (60 without one).
#   f0, f1: 1 if it still has its turn in this tick, else 0.
# n: titanium on the belt. l: titanium that waits at the inlet. d: how far the work of
# both is behind what is asked for. i: steps until the belt has room for the next, once
# its turn of this tick is over. g: what the supply still owes.
# What both hold, what is on the belt and what is left of the crafts (Pot) is always as
# much as the lag and 90 ticks; it doesn't matter who gets the titanium.


# One compressor: a craft that can't start has all its ticks to go.
def Sure(+a: Nat, +la: Nat) -> Data:
  M.Both(S.Rest(a, la), M.Both(M.Both(T.Le(1n, la), T.Le(la, 60n)), T.Le(a, 10n)))

def Line(+k: Nat, +a: Nat, +b: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +i: Nat) -> Data:
  T.Le(Nat.add(d, Nat.add(Nat.mul(90n, k), Nat.mul(2n, Nat.mul(i, k)))), Nat.add(Nat.mul(30n, Nat.add(Nat.add(Nat.mul(a, k), Nat.mul(b, k)), Nat.mul(n, k))), Nat.add(Nat.mul(la, k), Nat.mul(lb, k))))

def Low(+k: Nat, +a: Nat, +b: Nat, +la: Nat, +lb: Nat, +n: Nat, +i: Nat, +f0: Nat, +f1: Nat) -> Data:
  T.Le(Nat.add(Nat.add(Nat.mul(90n, k), Nat.mul(2n, Nat.mul(i, k))), Nat.add(Nat.mul(f0, k), Nat.mul(f1, k))), Nat.add(Nat.mul(30n, Nat.add(Nat.add(Nat.mul(a, k), Nat.mul(b, k)), Nat.mul(n, k))), Nat.add(Nat.mul(la, k), Nat.mul(lb, k))))

def Owed(l: Nat, +k: Nat, +g: Nat, +a: Nat, +b: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat) -> Data:
  match l:
    case 0n:
      T.Le(Nat.add(d, Nat.mul(120n, k)), Nat.add(Nat.add(Nat.mul(30n, Nat.add(Nat.add(Nat.mul(a, k), Nat.mul(b, k)), Nat.mul(n, k))), Nat.add(Nat.mul(la, k), Nat.mul(lb, k))), g))
    case 1n+r:
      Unit

def Cap(+k: Nat, +d: Nat, +f0: Nat, +f1: Nat) -> Data:
  T.Le(d, Nat.add(Nat.mul(450n, k), Nat.add(Nat.mul(f0, k), Nat.mul(f1, k))))

def Bal(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +b: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +i: Nat, +f0: Nat, +f1: Nat) -> Data:
  M.Both(M.Both(Sure(a, la), Sure(b, lb)), M.Both(M.Both(Line(k, a, b, la, lb, n, d, i), Low(k, a, b, la, lb, n, i, f0, f1)), M.Both(Owed(l, k, g, a, b, la, lb, n, d), Cap(k, d, f0, f1))))

# ---- The two change places ----

def owed_swap(l: Nat, +k: Nat, +g: Nat, +a: Nat, +b: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, h: Owed(l, k, g, a, b, la, lb, n, d)) -> Owed(l, k, g, b, a, lb, la, n, d):
  match l:
    case 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{120n, T.V{1n}}}, T.Plus{T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}, T.V{7n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{120n, T.V{1n}}}, T.Plus{T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{3n}, T.V{2n}}, T.V{4n}}}, T.Plus{T.V{6n}, T.V{5n}}}, T.V{7n}}}], [d, k, Nat.mul(b, k), Nat.mul(a, k), Nat.mul(n, k), Nat.mul(lb, k), Nat.mul(la, k), g], (h, Unit{}), {==})
    case 1n+r:
      Unit{}

law swap:
  for +k: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +b: Nat
  for +la: Nat
  for +lb: Nat
  for +n: Nat
  for +d: Nat
  for +i: Nat
  for +f0: Nat
  for +f1: Nat
  for h: Bal(k, g, l, a, b, la, lb, n, d, i, f0, f1)
  Bal(k, g, l, b, a, lb, la, n, d, i, f1, f0)

def swap(k, g, l, a, b, la, lb, n, d, i, f0, f1, h):
  ((sa, sb), ((line, low), (owed, cap))) = h
  ((sb, sa), ((T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{90n, T.V{1n}}, T.Times{2n, T.V{2n}}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}, T.Plus{T.V{6n}, T.V{7n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{90n, T.V{1n}}, T.Times{2n, T.V{2n}}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{4n}, T.V{3n}}, T.V{5n}}}, T.Plus{T.V{7n}, T.V{6n}}}}], [d, k, Nat.mul(i, k), Nat.mul(b, k), Nat.mul(a, k), Nat.mul(n, k), Nat.mul(lb, k), Nat.mul(la, k)], (line, Unit{}), {==}),
    T.lin(T.Claim{T.Plus{T.Plus{T.Times{90n, T.V{0n}}, T.Times{2n, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}}, T.Plus{T.V{7n}, T.V{8n}}}}, [T.Claim{T.Plus{T.Plus{T.Times{90n, T.V{0n}}, T.Times{2n, T.V{1n}}}, T.Plus{T.V{3n}, T.V{2n}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{5n}, T.V{4n}}, T.V{6n}}}, T.Plus{T.V{8n}, T.V{7n}}}}], [k, Nat.mul(i, k), Nat.mul(f1, k), Nat.mul(f0, k), Nat.mul(b, k), Nat.mul(a, k), Nat.mul(n, k), Nat.mul(lb, k), Nat.mul(la, k)], (low, Unit{}), {==})),
      (owed_swap(l, k, g, a, b, la, lb, n, d, owed), T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{450n, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{450n, T.V{1n}}, T.Plus{T.V{3n}, T.V{2n}}}}], [d, k, Nat.mul(f1, k), Nat.mul(f0, k)], (cap, Unit{}), {==}))))

# ---- A compressor's turn ----

# It is worth 60 ticks at least.
def worth(a: Nat, +la: Nat, +k: Nat, h: Sure(a, la)) -> T.Le(Nat.mul(60n, k), Nat.add(Nat.mul(30n, Nat.mul(a, k)), Nat.mul(la, k))):
  match a:
    case 0n:
      (rest, more) = h
      T.lin(T.Claim{T.Times{60n, T.V{0n}}, T.Plus{T.Times{30n, T.K{0n}}, T.V{1n}}}, [T.Claim{T.Times{60n, T.V{0n}}, T.V{1n}}], [k, Nat.mul(la, k)], (S.left_least(k, la, rest), Unit{}), {==})
    case 1n:
      (rest, more) = h
      T.lin(T.Claim{T.Times{60n, T.V{0n}}, T.Plus{T.Times{30n, T.Plus{T.V{0n}, T.K{0n}}}, T.V{1n}}}, [T.Claim{T.Times{60n, T.V{0n}}, T.V{1n}}], [k, Nat.mul(la, k)], (S.left_least(k, la, rest), Unit{}), {==})
    case 2n++c:
      T.lin(T.Claim{T.Times{60n, T.V{0n}}, T.Plus{T.Times{30n, T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.V{1n}}}}, T.V{2n}}}, [], [k, Nat.mul(c, k), Nat.mul(la, k)], Unit{}, {==})

def owed_less(l: Nat, +k: Nat, +g: Nat, +a: Nat, +b: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +c: Nat, +lc: Nat, +v: Nat, +less: T.Le(Nat.add(Nat.mul(30n, Nat.mul(a, k)), Nat.mul(la, k)), Nat.add(Nat.add(Nat.mul(30n, Nat.mul(c, k)), Nat.mul(lc, k)), Nat.mul(1n, k))), +le: T.Le(Nat.add(v, Nat.mul(1n, k)), d), h: Owed(l, k, g, a, b, la, lb, n, d)) -> Owed(l, k, g, c, b, lc, lb, n, v):
  match l:
    case 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{120n, T.V{1n}}}, T.Plus{T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}, T.V{7n}}}, [T.Claim{T.Plus{T.V{8n}, T.Times{120n, T.V{1n}}}, T.Plus{T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{9n}, T.V{3n}}, T.V{4n}}}, T.Plus{T.V{10n}, T.V{6n}}}, T.V{7n}}}, T.Claim{T.Plus{T.Times{30n, T.V{9n}}, T.V{10n}}, T.Plus{T.Plus{T.Times{30n, T.V{2n}}, T.V{5n}}, T.Times{1n, T.V{1n}}}}, T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{1n}}}, T.V{8n}}], [v, k, Nat.mul(c, k), Nat.mul(b, k), Nat.mul(n, k), Nat.mul(lc, k), Nat.mul(lb, k), g, d, Nat.mul(a, k), Nat.mul(la, k)], (h, (less, (le, Unit{}))), {==})
    case 1n+r:
      Unit{}

def owed_none(l: Nat, +k: Nat, +g: Nat, +n: Nat, +b: Nat, +lb: Nat, +c: Nat, +lc: Nat, +sc: T.Le(Nat.mul(60n, k), Nat.add(Nat.mul(30n, Nat.mul(c, k)), Nat.mul(lc, k))), +sb: T.Le(Nat.mul(60n, k), Nat.add(Nat.mul(30n, Nat.mul(b, k)), Nat.mul(lb, k)))) -> Owed(l, k, g, c, b, lc, lb, n, 0n):
  match l:
    case 0n:
      T.lin(T.Claim{T.Plus{T.K{0n}, T.Times{120n, T.V{0n}}}, T.Plus{T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, T.Plus{T.V{4n}, T.V{5n}}}, T.V{6n}}}, [T.Claim{T.Times{60n, T.V{0n}}, T.Plus{T.Times{30n, T.V{1n}}, T.V{4n}}}, T.Claim{T.Times{60n, T.V{0n}}, T.Plus{T.Times{30n, T.V{2n}}, T.V{5n}}}], [k, Nat.mul(c, k), Nat.mul(b, k), Nat.mul(n, k), Nat.mul(lc, k), Nat.mul(lb, k), g], (sc, (sb, Unit{})), {==})
    case 1n+r:
      Unit{}

# What is behind after its work: a tick less, or nothing.
def Worked(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +b: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +i: Nat, +f1: Nat) -> Type:
  &v:Nat -> M.Both(T.Le(d, Nat.add(v, Nat.mul(1n, k))), Bal(k, g, l, a, b, la, lb, n, v, i, 0n, f1))

# A tick of work: c and lc is what it has then, worth a tick less at most.
law works:
  for +k: Nat
  for +g: Nat
  for +l: Nat
  for +a: Nat
  for +b: Nat
  for +la: Nat
  for +lb: Nat
  for +n: Nat
  for +d: Nat
  for +i: Nat
  for +f1: Nat
  for +c: Nat
  for +lc: Nat
  for +less: T.Le(Nat.add(Nat.mul(30n, Nat.mul(a, k)), Nat.mul(la, k)), Nat.add(Nat.add(Nat.mul(30n, Nat.mul(c, k)), Nat.mul(lc, k)), Nat.mul(1n, k)))
  for +sc: Sure(c, lc)
  for h: Bal(k, g, l, a, b, la, lb, n, d, i, 1n, f1)
  Worked(k, g, l, c, b, lc, lb, n, d, i, f1)

def works_at(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +b: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +i: Nat, +f1: Nat, +c: Nat, +lc: Nat, +less: T.Le(Nat.add(Nat.mul(30n, Nat.mul(a, k)), Nat.mul(la, k)), Nat.add(Nat.add(Nat.mul(30n, Nat.mul(c, k)), Nat.mul(lc, k)), Nat.mul(1n, k))), +sc: Sure(c, lc), x: S.Lessened(d, Nat.mul(1n, k)), h: Bal(k, g, l, a, b, la, lb, n, d, i, 1n, f1)) ->
    Worked(k, g, l, c, b, lc, lb, n, d, i, f1):
  (+v, (more, or)) = x
  match or:
    case Inl{+le}:
      ((sa, sb), ((line, low), (owed, cap))) = h
      (v, (more, ((sc, sb), ((T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{90n, T.V{1n}}, T.Times{2n, T.V{2n}}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}, T.Plus{T.V{6n}, T.V{7n}}}}, [T.Claim{T.Plus{T.V{8n}, T.Plus{T.Times{90n, T.V{1n}}, T.Times{2n, T.V{2n}}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{9n}, T.V{4n}}, T.V{5n}}}, T.Plus{T.V{10n}, T.V{7n}}}}, T.Claim{T.Plus{T.Times{30n, T.V{9n}}, T.V{10n}}, T.Plus{T.Plus{T.Times{30n, T.V{3n}}, T.V{6n}}, T.Times{1n, T.V{1n}}}}, T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{1n}}}, T.V{8n}}], [v, k, Nat.mul(i, k), Nat.mul(c, k), Nat.mul(b, k), Nat.mul(n, k), Nat.mul(lc, k), Nat.mul(lb, k), d, Nat.mul(a, k), Nat.mul(la, k)], (line, (less, (le, Unit{}))), {==}),
        T.lin(T.Claim{T.Plus{T.Plus{T.Times{90n, T.V{0n}}, T.Times{2n, T.V{1n}}}, T.Plus{T.K{0n}, T.V{2n}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}, T.Plus{T.V{6n}, T.V{7n}}}}, [T.Claim{T.Plus{T.Plus{T.Times{90n, T.V{0n}}, T.Times{2n, T.V{1n}}}, T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{2n}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{8n}, T.V{4n}}, T.V{5n}}}, T.Plus{T.V{9n}, T.V{7n}}}}, T.Claim{T.Plus{T.Times{30n, T.V{8n}}, T.V{9n}}, T.Plus{T.Plus{T.Times{30n, T.V{3n}}, T.V{6n}}, T.Times{1n, T.V{0n}}}}], [k, Nat.mul(i, k), Nat.mul(f1, k), Nat.mul(c, k), Nat.mul(b, k), Nat.mul(n, k), Nat.mul(lc, k), Nat.mul(lb, k), Nat.mul(a, k), Nat.mul(la, k)], (low, (less, Unit{})), {==})),
          (owed_less(l, k, g, a, b, la, lb, n, d, c, lc, v, less, le, owed), T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{450n, T.V{1n}}, T.Plus{T.K{0n}, T.V{2n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{1n, T.V{1n}}}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.Times{450n, T.V{1n}}, T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.V{2n}}}}], [v, k, Nat.mul(f1, k), d], (le, (cap, Unit{})), {==}))))))
    case Inr{+z}:
      ((sa, sb_), ((line, low_), (owed, cap))) = h
      +sb = {sb_ : Sure(b, lb)}
      +low = {low_ : Low(k, a, b, la, lb, n, i, 1n, f1)}
      (0n, ((%z : T.Le(d, Nat.add(_, Nat.mul(1n, k))); more), ((sc, sb), ((T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Times{90n, T.V{0n}}, T.Times{2n, T.V{1n}}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}}, [T.Claim{T.Plus{T.Plus{T.Times{90n, T.V{0n}}, T.Times{2n, T.V{1n}}}, T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{7n}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{8n}, T.V{3n}}, T.V{4n}}}, T.Plus{T.V{9n}, T.V{6n}}}}, T.Claim{T.Plus{T.Times{30n, T.V{8n}}, T.V{9n}}, T.Plus{T.Plus{T.Times{30n, T.V{2n}}, T.V{5n}}, T.Times{1n, T.V{0n}}}}], [k, Nat.mul(i, k), Nat.mul(c, k), Nat.mul(b, k), Nat.mul(n, k), Nat.mul(lc, k), Nat.mul(lb, k), Nat.mul(f1, k), Nat.mul(a, k), Nat.mul(la, k)], (low, (less, Unit{})), {==}),
        T.lin(T.Claim{T.Plus{T.Plus{T.Times{90n, T.V{0n}}, T.Times{2n, T.V{1n}}}, T.Plus{T.K{0n}, T.V{2n}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}, T.Plus{T.V{6n}, T.V{7n}}}}, [T.Claim{T.Plus{T.Plus{T.Times{90n, T.V{0n}}, T.Times{2n, T.V{1n}}}, T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{2n}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{8n}, T.V{4n}}, T.V{5n}}}, T.Plus{T.V{9n}, T.V{7n}}}}, T.Claim{T.Plus{T.Times{30n, T.V{8n}}, T.V{9n}}, T.Plus{T.Plus{T.Times{30n, T.V{3n}}, T.V{6n}}, T.Times{1n, T.V{0n}}}}], [k, Nat.mul(i, k), Nat.mul(f1, k), Nat.mul(c, k), Nat.mul(b, k), Nat.mul(n, k), Nat.mul(lc, k), Nat.mul(lb, k), Nat.mul(a, k), Nat.mul(la, k)], (low, (less, Unit{})), {==})),
          (owed_none(l, k, g, n, b, lb, c, lc, worth(c, lc, k, sc), worth(b, lb, k, sb)), T.lin(T.Claim{T.K{0n}, T.Plus{T.Times{450n, T.V{0n}}, T.Plus{T.K{0n}, T.V{1n}}}}, [], [k, Nat.mul(f1, k)], Unit{}, {==}))))))

def works(k, g, l, a, b, la, lb, n, d, i, f1, c, lc, less, sc, h):
  works_at(k, g, l, a, b, la, lb, n, d, i, f1, c, lc, less, sc, S.lessen(d, Nat.mul(1n, k)), h)

# A turn that changes nothing, while the lag is small enough.
def waits(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +b: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +i: Nat, +f1: Nat, +cap2: T.Le(d, Nat.mul(450n, k)), h: Bal(k, g, l, a, b, la, lb, n, d, i, 1n, f1)) -> Bal(k, g, l, a, b, la, lb, n, d, i, 0n, f1):
  ((sa, sb), ((line, low), (owed, cap))) = h
  ((sa, sb), ((line, T.lin(T.Claim{T.Plus{T.Plus{T.Times{90n, T.V{0n}}, T.Times{2n, T.V{1n}}}, T.Plus{T.K{0n}, T.V{2n}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}, T.Plus{T.V{6n}, T.V{7n}}}}, [T.Claim{T.Plus{T.Plus{T.Times{90n, T.V{0n}}, T.Times{2n, T.V{1n}}}, T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{2n}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}, T.Plus{T.V{6n}, T.V{7n}}}}], [k, Nat.mul(i, k), Nat.mul(f1, k), Nat.mul(a, k), Nat.mul(b, k), Nat.mul(n, k), Nat.mul(la, k), Nat.mul(lb, k)], (low, Unit{}), {==})),
    (owed, T.lin(T.Claim{T.V{0n}, T.Plus{T.Times{450n, T.V{1n}}, T.Plus{T.K{0n}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Times{450n, T.V{1n}}}], [d, k, Nat.mul(f1, k)], (cap2, Unit{}), {==}))))

def most_a(+a: Nat, +la: Nat, +k: Nat, h: Sure(a, la)) -> T.Le(Nat.mul(a, k), Nat.mul(10n, k)):
  (rest, (ends, ten)) = h
  A.mul_le_mul_r(a, 10n, k, ten)

def most_l(+a: Nat, +la: Nat, +k: Nat, h: Sure(a, la)) -> T.Le(Nat.mul(la, k), Nat.mul(60n, k)):
  (rest, ((lo, hi), ten)) = h
  A.mul_le_mul_r(la, 60n, k, hi)

# Too little titanium for a craft: then the other and the belt have much, or the lag is small.
def idles(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +b: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +i: Nat, +f1: Nat, +few: T.Le(a, 1n), +three: T.Le(n, 3n), +h: Bal(k, g, l, a, b, la, lb, n, d, i, 1n, f1)) -> Bal(k, g, l, a, b, la, lb, n, d, i, 0n, f1):
  ((sa, sb_), ((line, low), more)) = h
  +sb = {sb_ : Sure(b, lb)}
  waits(k, g, l, a, b, la, lb, n, d, i, f1, T.lin(T.Claim{T.V{0n}, T.Times{450n, T.V{1n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{90n, T.V{1n}}, T.Times{2n, T.V{2n}}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}, T.Plus{T.V{6n}, T.V{7n}}}}, T.Claim{T.Times{30n, T.V{3n}}, T.Times{30n, T.Times{1n, T.V{1n}}}}, T.Claim{T.Times{30n, T.V{4n}}, T.Times{30n, T.Times{10n, T.V{1n}}}}, T.Claim{T.Times{30n, T.V{5n}}, T.Times{30n, T.Times{3n, T.V{1n}}}}, T.Claim{T.V{6n}, T.Times{60n, T.V{1n}}}, T.Claim{T.V{7n}, T.Times{60n, T.V{1n}}}], [d, k, Nat.mul(i, k), Nat.mul(a, k), Nat.mul(b, k), Nat.mul(n, k), Nat.mul(la, k), Nat.mul(lb, k)], (line, (A.mul_le_mul_l(30n, Nat.mul(a, k), Nat.mul(1n, k), A.mul_le_mul_r(a, 1n, k, few)), (A.mul_le_mul_l(30n, Nat.mul(b, k), Nat.mul(10n, k), most_a(b, lb, k, sb)), (A.mul_le_mul_l(30n, Nat.mul(n, k), Nat.mul(3n, k), A.mul_le_mul_r(n, 3n, k, three)), (most_l(a, la, k, sa), (most_l(b, lb, k, sb), Unit{})))))), {==}), h)

# No power in the first tick: nothing much was asked for yet.
def colds(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +b: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +i: Nat, +f1: Nat, +ice: T.Le(d, Nat.mul(2n, k)), h: Bal(k, g, l, a, b, la, lb, n, d, i, 1n, f1)) -> Bal(k, g, l, a, b, la, lb, n, d, i, 0n, f1):
  waits(k, g, l, a, b, la, lb, n, d, i, f1, T.lin(T.Claim{T.V{0n}, T.Times{450n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Times{2n, T.V{1n}}}], [d, k], (ice, Unit{}), {==}), h)

# ---- The belt's turn ----

def rest_more(a: Nat, +la: Nat, h: S.Rest(a, la)) -> S.Rest(1n+a, la):
  S.rest_give(a, la, h)

def owed_give(l: Nat, +k: Nat, +g: Nat, +a: Nat, +b: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, h: Owed(l, k, g, a, b, la, lb, 1n+n, d)) -> Owed(l, k, g, 1n+a, b, la, lb, n, d):
  match l:
    case 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{120n, T.V{1n}}}, T.Plus{T.Plus{T.Times{30n, T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}, T.V{7n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{120n, T.V{1n}}}, T.Plus{T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{1n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.V{6n}}}, T.V{7n}}}], [d, k, Nat.mul(a, k), Nat.mul(b, k), Nat.mul(n, k), Nat.mul(la, k), Nat.mul(lb, k), g], (h, Unit{}), {==})
    case 1n+r:
      Unit{}

# It gets a titanium from the belt.
def gives(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +b: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +i: Nat, +f0: Nat, +f1: Nat, +room: T.Le(1n+a, 10n), h: Bal(k, g, l, a, b, la, lb, 1n+n, d, i, f0, f1)) -> Bal(k, g, l, 1n+a, b, la, lb, n, d, i, f0, f1):
  (((rest, (ends, ten)), sb), ((line, low), (owed, cap))) = h
  (((rest_more(a, la, rest), (ends, room)), sb), ((T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{90n, T.V{1n}}, T.Times{2n, T.V{2n}}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.Plus{T.V{1n}, T.V{3n}}, T.V{4n}}, T.V{5n}}}, T.Plus{T.V{6n}, T.V{7n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{90n, T.V{1n}}, T.Times{2n, T.V{2n}}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{1n}, T.V{5n}}}}, T.Plus{T.V{6n}, T.V{7n}}}}], [d, k, Nat.mul(i, k), Nat.mul(a, k), Nat.mul(b, k), Nat.mul(n, k), Nat.mul(la, k), Nat.mul(lb, k)], (line, Unit{}), {==}),
    T.lin(T.Claim{T.Plus{T.Plus{T.Times{90n, T.V{0n}}, T.Times{2n, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{4n}}, T.V{5n}}, T.V{6n}}}, T.Plus{T.V{7n}, T.V{8n}}}}, [T.Claim{T.Plus{T.Plus{T.Times{90n, T.V{0n}}, T.Times{2n, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{0n}, T.V{6n}}}}, T.Plus{T.V{7n}, T.V{8n}}}}], [k, Nat.mul(i, k), Nat.mul(f0, k), Nat.mul(f1, k), Nat.mul(a, k), Nat.mul(b, k), Nat.mul(n, k), Nat.mul(la, k), Nat.mul(lb, k)], (low, Unit{}), {==})), (owed_give(l, k, g, a, b, la, lb, n, d, owed), cap)))

# Both are full: the belt stands still, and its last titanium has up to 11 steps to go.
def four(b: Bool, +i: Nat) -> Nat:
  match b:
    case True{}:
      i
    case False{}:
      4n

def level(+i: Nat) -> Nat:
  four(Nat.is_le(4n, i), i)

def four_least(b: Bool, +i: Nat, +e: {Nat.is_le(4n, i) == b : Bool}) -> T.Le(4n, four(b, i)):
  match b:
    case True{}:
      e
    case False{}:
      {==}

def level_least(+i: Nat) -> T.Le(4n, level(i)):
  four_least(Nat.is_le(4n, i), i, {==})

def four_over(b: Bool, i: Nat, +e: {Nat.is_le(4n, i) == b : Bool}) -> T.Le(i, four(b, i)):
  match b i:
    case True{} +i:
      A.le_refl(i)
    case False{} 0n:
      {==}
    case False{} 1n:
      {==}
    case False{} 2n:
      {==}
    case False{} 3n:
      {==}
    case False{} 4n+x:
      Empty.absurd(T.Le(4n+x, 4n), A.true_false(Equal.trans(Bool, True{}, Nat.is_le(4n, 4n+x), False{}, Equal.sym(Bool, Nat.is_le(4n, 4n+x), True{}, A.zero_le(x)), e)))

def level_over(+i: Nat) -> T.Le(i, level(i)):
  four_over(Nat.is_le(4n, i), i, {==})

def stands_if(b: Bool, +k: Nat, +g: Nat, +l: Nat, +a: Nat, +b0: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +i: Nat, +f0: Nat, +f1: Nat, +ta: T.Le(10n, a), +tb: T.Le(10n, b0), +h0: T.Le(f0, 1n), +h1: T.Le(f1, 1n), h: Bal(k, g, l, a, b0, la, lb, n, d, i, f0, f1)) -> Bal(k, g, l, a, b0, la, lb, n, d, four(b, i), f0, f1):
  match b:
    case True{}:
      h
    case False{}:
      ((sa, sb), ((line, low), (owed, cap_))) = h
      +cap = {cap_ : Cap(k, d, f0, f1)}
      +u1 = {A.mul_le_mul_r(f0, 1n, k, h0) : T.Le(Nat.mul(f0, k), Nat.mul(1n, k))}
      +x1 = {A.mul_le_mul_r(f1, 1n, k, h1) : T.Le(Nat.mul(f1, k), Nat.mul(1n, k))}
      +a1 = {A.mul_le_mul_l(30n, Nat.mul(10n, k), Nat.mul(a, k), A.mul_le_mul_r(10n, a, k, ta)) : T.Le(Nat.mul(30n, Nat.mul(10n, k)), Nat.mul(30n, Nat.mul(a, k)))}
      +b1 = {A.mul_le_mul_l(30n, Nat.mul(10n, k), Nat.mul(b0, k), A.mul_le_mul_r(10n, b0, k, tb)) : T.Le(Nat.mul(30n, Nat.mul(10n, k)), Nat.mul(30n, Nat.mul(b0, k)))}
      ((sa, sb), ((T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{90n, T.V{1n}}, T.Times{2n, T.Times{4n, T.V{1n}}}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{450n, T.V{1n}}, T.Plus{T.V{7n}, T.V{8n}}}}, T.Claim{T.V{7n}, T.Times{1n, T.V{1n}}}, T.Claim{T.V{8n}, T.Times{1n, T.V{1n}}}, T.Claim{T.Times{30n, T.Times{10n, T.V{1n}}}, T.Times{30n, T.V{2n}}}, T.Claim{T.Times{30n, T.Times{10n, T.V{1n}}}, T.Times{30n, T.V{3n}}}], [d, k, Nat.mul(a, k), Nat.mul(b0, k), Nat.mul(n, k), Nat.mul(la, k), Nat.mul(lb, k), Nat.mul(f0, k), Nat.mul(f1, k)], (cap, (u1, (x1, (a1, (b1, Unit{}))))), {==}),
        T.lin(T.Claim{T.Plus{T.Plus{T.Times{90n, T.V{0n}}, T.Times{2n, T.Times{4n, T.V{0n}}}}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}, T.Plus{T.V{6n}, T.V{7n}}}}, [T.Claim{T.V{1n}, T.Times{1n, T.V{0n}}}, T.Claim{T.V{2n}, T.Times{1n, T.V{0n}}}, T.Claim{T.Times{30n, T.Times{10n, T.V{0n}}}, T.Times{30n, T.V{3n}}}, T.Claim{T.Times{30n, T.Times{10n, T.V{0n}}}, T.Times{30n, T.V{4n}}}], [k, Nat.mul(f0, k), Nat.mul(f1, k), Nat.mul(a, k), Nat.mul(b0, k), Nat.mul(n, k), Nat.mul(la, k), Nat.mul(lb, k)], (u1, (x1, (a1, (b1, Unit{})))), {==})), (owed, cap)))

def stands(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +b0: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +i: Nat, +f0: Nat, +f1: Nat, +ta: T.Le(10n, a), +tb: T.Le(10n, b0), +h0: T.Le(f0, 1n), +h1: T.Le(f1, 1n), h: Bal(k, g, l, a, b0, la, lb, n, d, i, f0, f1)) -> Bal(k, g, l, a, b0, la, lb, n, d, level(i), f0, f1):
  stands_if(Nat.is_le(4n, i), k, g, l, a, b0, la, lb, n, d, i, f0, f1, ta, tb, h0, h1, h)

# ---- A new tick ----

# x: what the tick asks of both. h: what the supply owes after it.

# Something waits.
def Waits(l: Nat) -> Data:
  match l:
    case 0n:
      {1n == 0n : Nat}
    case 1n+r:
      Unit

def owed_day(c: Bool, l: Nat, +k: Nat, +g: Nat, +h: Nat, +x: Nat, +a: Nat, +b: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +owe: S.Owing(M.ones(c), k, x, g, h), old: Owed(l, k, g, a, b, la, lb, n, d)) -> Owed(Nat.add(M.ones(c), l), k, h, a, b, la, lb, n, Nat.add(d, x)):
  match c l:
    case False{} 0n:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{120n, T.V{2n}}}, T.Plus{T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}, T.Plus{T.V{6n}, T.V{7n}}}, T.V{8n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{120n, T.V{2n}}}, T.Plus{T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}, T.Plus{T.V{6n}, T.V{7n}}}, T.V{9n}}}, T.Claim{T.Plus{T.V{9n}, T.V{1n}}, T.Plus{T.V{8n}, T.Times{30n, T.K{0n}}}}], [d, x, k, Nat.mul(a, k), Nat.mul(b, k), Nat.mul(n, k), Nat.mul(la, k), Nat.mul(lb, k), h, g], (old, (owe, Unit{})), {==})
    case False{} 1n+r:
      Unit{}
    case True{} l:
      Unit{}

# Nothing got onto the belt since it had no room.
def day_full(c: Bool, +l: Nat, +k: Nat, +g: Nat, +h: Nat, +x: Nat, +a: Nat, +b: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +i: Nat, +hx: T.Le(x, Nat.mul(2n, k)), +owe: S.Owing(M.ones(c), k, x, g, h), old: Bal(k, g, l, a, b, la, lb, n, d, 1n+i, 0n, 0n)) -> Bal(k, h, Nat.add(M.ones(c), l), a, b, la, lb, n, Nat.add(d, x), i, 1n, 1n):
  (sures, ((line, low), (owed, cap))) = old
  (sures, ((T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{90n, T.V{2n}}, T.Times{2n, T.V{3n}}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}}, T.Plus{T.V{7n}, T.V{8n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{90n, T.V{2n}}, T.Times{2n, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}}, T.Plus{T.V{7n}, T.V{8n}}}}, T.Claim{T.V{1n}, T.Times{2n, T.V{2n}}}], [d, x, k, Nat.mul(i, k), Nat.mul(a, k), Nat.mul(b, k), Nat.mul(n, k), Nat.mul(la, k), Nat.mul(lb, k)], (line, (hx, Unit{})), {==}),
    T.lin(T.Claim{T.Plus{T.Plus{T.Times{90n, T.V{0n}}, T.Times{2n, T.V{1n}}}, T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}}, [T.Claim{T.Plus{T.Plus{T.Times{90n, T.V{0n}}, T.Times{2n, T.Plus{T.V{0n}, T.V{1n}}}}, T.Plus{T.K{0n}, T.K{0n}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}}], [k, Nat.mul(i, k), Nat.mul(a, k), Nat.mul(b, k), Nat.mul(n, k), Nat.mul(la, k), Nat.mul(lb, k)], (low, Unit{}), {==})),
      (owed_day(c, l, k, g, h, x, a, b, la, lb, n, d, owe, owed), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{450n, T.V{2n}}, T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.Plus{T.V{2n}, T.K{0n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{450n, T.V{2n}}, T.Plus{T.K{0n}, T.K{0n}}}}, T.Claim{T.V{1n}, T.Times{2n, T.V{2n}}}], [d, x, k], (cap, (hx, Unit{})), {==}))))

# There was room, but nothing waits.
def day_none(+k: Nat, +g: Nat, +h: Nat, +x: Nat, +a: Nat, +b: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +i: Nat, +hx: T.Le(x, Nat.mul(2n, k)), +hh: T.Le(h, Nat.mul(30n, k)), +owe: S.Owing(0n, k, x, g, h), old: Bal(k, g, 0n, a, b, la, lb, n, d, i, 0n, 0n)) -> Bal(k, h, 0n, a, b, la, lb, n, Nat.add(d, x), 0n, 1n, 1n):
  ((sa_, sb_), ((line, low), (owed_, cap))) = old
  +sa = {sa_ : Sure(a, la)}
  +sb = {sb_ : Sure(b, lb)}
  +owed = {owed_ : Owed(0n, k, g, a, b, la, lb, n, d)}
  ((sa, sb), ((T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{90n, T.V{2n}}, T.Times{2n, T.K{0n}}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}, T.Plus{T.V{6n}, T.V{7n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{120n, T.V{2n}}}, T.Plus{T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}, T.Plus{T.V{6n}, T.V{7n}}}, T.V{8n}}}, T.Claim{T.Plus{T.V{8n}, T.V{1n}}, T.Plus{T.V{9n}, T.Times{30n, T.K{0n}}}}, T.Claim{T.V{9n}, T.Times{30n, T.V{2n}}}], [d, x, k, Nat.mul(a, k), Nat.mul(b, k), Nat.mul(n, k), Nat.mul(la, k), Nat.mul(lb, k), g, h], (owed, (owe, (hh, Unit{}))), {==}),
    T.lin(T.Claim{T.Plus{T.Plus{T.Times{90n, T.V{0n}}, T.Times{2n, T.K{0n}}}, T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, T.Plus{T.V{4n}, T.V{5n}}}}, [T.Claim{T.Times{60n, T.V{0n}}, T.Plus{T.Times{30n, T.V{1n}}, T.V{4n}}}, T.Claim{T.Times{60n, T.V{0n}}, T.Plus{T.Times{30n, T.V{2n}}, T.V{5n}}}], [k, Nat.mul(a, k), Nat.mul(b, k), Nat.mul(n, k), Nat.mul(la, k), Nat.mul(lb, k)], (worth(a, la, k, sa), (worth(b, lb, k, sb), Unit{})), {==})),
      (T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{120n, T.V{2n}}}, T.Plus{T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}, T.Plus{T.V{6n}, T.V{7n}}}, T.V{8n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{120n, T.V{2n}}}, T.Plus{T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}, T.Plus{T.V{6n}, T.V{7n}}}, T.V{9n}}}, T.Claim{T.Plus{T.V{9n}, T.V{1n}}, T.Plus{T.V{8n}, T.Times{30n, T.K{0n}}}}], [d, x, k, Nat.mul(a, k), Nat.mul(b, k), Nat.mul(n, k), Nat.mul(la, k), Nat.mul(lb, k), h, g], (owed, (owe, Unit{})), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{450n, T.V{2n}}, T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.Plus{T.V{2n}, T.K{0n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{450n, T.V{2n}}, T.Plus{T.K{0n}, T.K{0n}}}}, T.Claim{T.V{1n}, T.Times{2n, T.V{2n}}}], [d, x, k], (cap, (hx, Unit{})), {==}))))

# A titanium got onto the belt: r wait after it.
def owed_in(c: Bool, l: Nat, r: Nat, +k: Nat, +g: Nat, +h: Nat, +x: Nat, +a: Nat, +b: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +i: Nat, +its: {Nat.add(M.ones(c), l) == 1n+r : Nat}, +owe: S.Owing(M.ones(c), k, x, g, h), +line: Line(k, a, b, la, lb, n, d, i), old: Owed(l, k, g, a, b, la, lb, n, d)) ->
    Owed(r, k, h, a, b, la, lb, 1n+n, Nat.add(d, x)):
  match c l r:
    case True{} 0n 0n:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{120n, T.V{2n}}}, T.Plus{T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{2n}, T.V{5n}}}}, T.Plus{T.V{6n}, T.V{7n}}}, T.V{8n}}}, [T.Claim{T.Plus{T.V{0n}, T.Times{120n, T.V{2n}}}, T.Plus{T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}, T.Plus{T.V{6n}, T.V{7n}}}, T.V{9n}}}, T.Claim{T.Plus{T.V{9n}, T.V{1n}}, T.Plus{T.V{8n}, T.Times{30n, T.Plus{T.V{2n}, T.K{0n}}}}}], [d, x, k, Nat.mul(a, k), Nat.mul(b, k), Nat.mul(n, k), Nat.mul(la, k), Nat.mul(lb, k), h, g], (old, (owe, Unit{})), {==})
    case True{} 1n+q 0n:
      Empty.absurd(Owed(0n, k, h, a, b, la, lb, 1n+n, Nat.add(d, x)), A.succ_zero(q, A.succ_inj(1n+q, 0n, its)))
    case True{} l 1n+q:
      Unit{}
    case False{} 0n r:
      Empty.absurd(Owed(r, k, h, a, b, la, lb, 1n+n, Nat.add(d, x)), A.zero_succ(r, its))
    case False{} 1n+q 0n:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{120n, T.V{2n}}}, T.Plus{T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{2n}, T.V{5n}}}}, T.Plus{T.V{6n}, T.V{7n}}}, T.V{8n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{90n, T.V{2n}}, T.Times{2n, T.V{9n}}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}, T.Plus{T.V{6n}, T.V{7n}}}}, T.Claim{T.Plus{T.V{10n}, T.V{1n}}, T.Plus{T.V{8n}, T.Times{30n, T.K{0n}}}}], [d, x, k, Nat.mul(a, k), Nat.mul(b, k), Nat.mul(n, k), Nat.mul(la, k), Nat.mul(lb, k), h, Nat.mul(i, k), g], (line, (owe, Unit{})), {==})
    case False{} 1n+q 1n+q2:
      Unit{}

def day_in(+c: Bool, +l: Nat, +r: Nat, +k: Nat, +g: Nat, +h: Nat, +x: Nat, +a: Nat, +b: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +i: Nat, +hx: T.Le(x, Nat.mul(2n, k)), +its: {Nat.add(M.ones(c), l) == 1n+r : Nat}, +owe: S.Owing(M.ones(c), k, x, g, h), old: Bal(k, g, l, a, b, la, lb, n, d, i, 0n, 0n)) -> Bal(k, h, r, a, b, la, lb, 1n+n, Nat.add(d, x), Nat.add(5n, i), 1n, 1n):
  (sures, ((line_, low), (owed, cap))) = old
  +line = {line_ : Line(k, a, b, la, lb, n, d, i)}
  (sures, ((T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{90n, T.V{2n}}, T.Times{2n, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.Plus{T.V{2n}, T.V{3n}}}}}}}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{2n}, T.V{6n}}}}, T.Plus{T.V{7n}, T.V{8n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{90n, T.V{2n}}, T.Times{2n, T.V{3n}}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}}, T.Plus{T.V{7n}, T.V{8n}}}}, T.Claim{T.V{1n}, T.Times{2n, T.V{2n}}}], [d, x, k, Nat.mul(i, k), Nat.mul(a, k), Nat.mul(b, k), Nat.mul(n, k), Nat.mul(la, k), Nat.mul(lb, k)], (line, (hx, Unit{})), {==}),
    T.lin(T.Claim{T.Plus{T.Plus{T.Times{90n, T.V{0n}}, T.Times{2n, T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.V{1n}}}}}}}}, T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.V{0n}, T.K{0n}}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{0n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.V{6n}}}}, [T.Claim{T.Plus{T.Plus{T.Times{90n, T.V{0n}}, T.Times{2n, T.V{1n}}}, T.Plus{T.K{0n}, T.K{0n}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}}], [k, Nat.mul(i, k), Nat.mul(a, k), Nat.mul(b, k), Nat.mul(n, k), Nat.mul(la, k), Nat.mul(lb, k)], (low, Unit{}), {==})),
      (owed_in(c, l, r, k, g, h, x, a, b, la, lb, n, d, i, its, owe, line, owed), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Times{450n, T.V{2n}}, T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.Plus{T.V{2n}, T.K{0n}}}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{450n, T.V{2n}}, T.Plus{T.K{0n}, T.K{0n}}}}, T.Claim{T.V{1n}, T.Times{2n, T.V{2n}}}], [d, x, k], (cap, (hx, Unit{})), {==}))))

# One more in the same tick.
def owed_too(r: Nat, +k: Nat, +g: Nat, +a: Nat, +b: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +i: Nat, +line: Line(k, a, b, la, lb, n, d, i)) -> Owed(r, k, g, a, b, la, lb, 1n+n, d):
  match r:
    case 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{120n, T.V{1n}}}, T.Plus{T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.V{1n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.V{6n}}}, T.V{7n}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{90n, T.V{1n}}, T.Times{2n, T.V{8n}}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, T.Plus{T.V{5n}, T.V{6n}}}}], [d, k, Nat.mul(a, k), Nat.mul(b, k), Nat.mul(n, k), Nat.mul(la, k), Nat.mul(lb, k), g, Nat.mul(i, k)], (line, Unit{}), {==})
    case 1n+q:
      Unit{}

def day_too(+r: Nat, +k: Nat, +g: Nat, +l: Nat, +a: Nat, +b: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +i: Nat, +f0: Nat, +f1: Nat, old: Bal(k, g, l, a, b, la, lb, n, d, i, f0, f1)) -> Bal(k, g, r, a, b, la, lb, 1n+n, d, Nat.add(5n, i), f0, f1):
  (sures, ((line_, low), (owed, cap))) = old
  +line = {line_ : Line(k, a, b, la, lb, n, d, i)}
  (sures, ((T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{90n, T.V{1n}}, T.Times{2n, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.Plus{T.V{1n}, T.V{2n}}}}}}}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.Plus{T.V{1n}, T.V{5n}}}}, T.Plus{T.V{6n}, T.V{7n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Times{90n, T.V{1n}}, T.Times{2n, T.V{2n}}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}}, T.Plus{T.V{6n}, T.V{7n}}}}], [d, k, Nat.mul(i, k), Nat.mul(a, k), Nat.mul(b, k), Nat.mul(n, k), Nat.mul(la, k), Nat.mul(lb, k)], (line, Unit{}), {==}),
    T.lin(T.Claim{T.Plus{T.Plus{T.Times{90n, T.V{0n}}, T.Times{2n, T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.Plus{T.V{0n}, T.V{1n}}}}}}}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.V{0n}, T.V{6n}}}}, T.Plus{T.V{7n}, T.V{8n}}}}, [T.Claim{T.Plus{T.Plus{T.Times{90n, T.V{0n}}, T.Times{2n, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}}, T.Plus{T.V{7n}, T.V{8n}}}}], [k, Nat.mul(i, k), Nat.mul(f0, k), Nat.mul(f1, k), Nat.mul(a, k), Nat.mul(b, k), Nat.mul(n, k), Nat.mul(la, k), Nat.mul(lb, k)], (low, Unit{}), {==})),
      (owed_too(r, k, g, a, b, la, lb, n, d, i, line), cap)))

# At most five wait, and the supply owes nothing then.
def owed_five(+k: Nat, +g: Nat, +h: Nat, +q: Nat, +a: Nat, +b: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +i: Nat, +f0: Nat, +f1: Nat, old: Bal(k, h, 5n+q, a, b, la, lb, n, d, i, f0, f1)) -> Bal(k, g, 5n, a, b, la, lb, n, d, i, f0, f1):
  (sures, (lines, (owed, cap))) = old
  (sures, (lines, (Unit{}, cap)))



# ---- The start and the end ----

def start(+k: Nat) -> Bal(k, 0n, 0n, 0n, 0n, 60n, 60n, 0n, 0n, 0n, 0n, 0n):
  ((({==}, (({==}, {==}), {==})), ({==}, (({==}, {==}), {==}))), ((T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Times{90n, T.V{0n}}, T.Times{2n, T.K{0n}}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.K{0n}, T.K{0n}}, T.K{0n}}}, T.Plus{T.Times{60n, T.V{0n}}, T.Times{60n, T.V{0n}}}}}, [], [k], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Plus{T.Times{90n, T.V{0n}}, T.Times{2n, T.K{0n}}}, T.Plus{T.K{0n}, T.K{0n}}}, T.Plus{T.Times{30n, T.Plus{T.Plus{T.K{0n}, T.K{0n}}, T.K{0n}}}, T.Plus{T.Times{60n, T.V{0n}}, T.Times{60n, T.V{0n}}}}}, [], [k], Unit{}, {==})),
    (T.lin(T.Claim{T.Plus{T.K{0n}, T.Times{120n, T.V{0n}}}, T.Plus{T.Plus{T.Times{30n, T.Plus{T.Plus{T.K{0n}, T.K{0n}}, T.K{0n}}}, T.Plus{T.Times{60n, T.V{0n}}, T.Times{60n, T.V{0n}}}}, T.K{0n}}}, [], [k], Unit{}, {==}), T.lin(T.Claim{T.K{0n}, T.Plus{T.Times{450n, T.V{0n}}, T.Plus{T.K{0n}, T.K{0n}}}}, [], [k], Unit{}, {==}))))

def end(+k: Nat, +g: Nat, +l: Nat, +a: Nat, +b: Nat, +la: Nat, +lb: Nat, +n: Nat, +d: Nat, +i: Nat, h: Bal(k, g, l, a, b, la, lb, n, d, i, 0n, 0n)) -> T.Le(d, Nat.mul(450n, k)):
  (sures, (lines, (owed, cap))) = h
  T.lin(T.Claim{T.V{0n}, T.Times{450n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.Times{450n, T.V{1n}}, T.Plus{T.K{0n}, T.K{0n}}}}], [d, k], (cap, Unit{}), {==})
