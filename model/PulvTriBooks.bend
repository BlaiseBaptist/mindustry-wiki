import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PulvManyCook.bend as Co
import ./PulvPool.bend as Po
import ./PulvSums.bend as S
import ./Timing.bend as T

# The sums of PulvPool with the scrap and the crafts of each of the three pulverizers, and
# what each turn in the print of PulvTri does to them. No machine here. Written by
# explore/pulver/proof/tribooks.py and pre.py.
#
# a0 to a2: scrap in the pulverizers. w0 to w2: ticks in which their crafts surely don't end.
# n: scrap on the belt. l: at the inlet. base: work asked for so far, got: ticks of work done.

def sum3(a: Nat, b: Nat, c: Nat) -> Nat:
  Nat.add(a, Nat.add(b, c))

# The first two get their scrap from the sorter, the third from the unloader.
def modes(b0: Bool, b1: Bool, b2: Bool) -> Po.Mode:
  match b0 b1 b2:
    case True{} b1 b2:
      Po.Open{}
    case False{} True{} b2:
      Po.Open{}
    case False{} False{} True{}:
      Po.Shut{}
    case False{} False{} False{}:
      Po.Full{}

def mode(+a0: Nat, +a1: Nat, +a2: Nat) -> Po.Mode:
  modes(Nat.is_lt(a0, 10n), Nat.is_lt(a1, 10n), Nat.is_lt(a2, 10n))

def rest(+a0: Nat, +a1: Nat, +a2: Nat, +w0: Nat, +w1: Nat, +w2: Nat) -> Nat:
  Nat.add(Nat.mul(40n, sum3(a0, a1, a2)), sum3(w0, w1, w2))

def Books(+k: Nat, +g: Nat, +l: Nat, +base: Nat, +a0: Nat, +a1: Nat, +a2: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +d: Nat, +n: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat, +u: Nat, +got: Nat) -> Data:
  M.Both(Po.Pool(k, g, Nat.add(n, l), mode(a0, a1, a2), rest(a0, a1, a2, w0, w1, w2), d, e, v, u, f, h), S.Done(k, base, got, d))

# In the very first tick nothing works yet, but then there is only this tick's work to do.
def Cold(warm: Bool, +k: Nat, +d: Nat) -> Data:
  match warm:
    case True{}:
      Unit
    case False{}:
      T.Le(d, Nat.mul(3n, k))

def Lim(+a: Nat, +w: Nat) -> Data:
  M.Both(T.Le(a, 10n), T.Le(w, 39n))

def not_lt(+a: Nat, +e: {Nat.is_lt(a, 10n) == False{} : Bool}) -> T.Le(10n, a):
  A.le_of_lt_false(a, 10n, e)

# ---- What a print full of scrap has ----

def forty(+c: Nat, +a: Nat, +h: T.Le(c, a)) -> T.Le(Nat.mul(40n, c), Nat.mul(40n, a)):
  A.mul_le_mul_l(40n, c, a, h)

def brim(b0: Bool, b1: Bool, b2: Bool, +a0: Nat, +a1: Nat, +a2: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +e0: {Nat.is_lt(a0, 10n) == b0 : Bool}, +e1: {Nat.is_lt(a1, 10n) == b1 : Bool}, +e2: {Nat.is_lt(a2, 10n) == b2 : Bool}) -> Po.Brim(modes(b0, b1, b2), rest(a0, a1, a2, w0, w1, w2)):
  match b0 b1 b2:
    case True{} b1 b2:
      Unit{}
    case False{} True{} b2:
      Unit{}
    case False{} False{} True{}:
      Unit{}
    case False{} False{} False{}:
      T.lin(T.Claim{T.K{1200n}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, [T.Claim{T.K{400n}, T.Times{40n, T.V{0n}}}, T.Claim{T.K{400n}, T.Times{40n, T.V{1n}}}, T.Claim{T.K{400n}, T.Times{40n, T.V{2n}}}], [a0, a1, a2, w0, w1, w2], (forty(10n, a0, not_lt(a0, e0)), (forty(10n, a1, not_lt(a1, e1)), (forty(10n, a2, not_lt(a2, e2)), Unit{}))), {==})

def brims(+a0: Nat, +a1: Nat, +a2: Nat, +w0: Nat, +w1: Nat, +w2: Nat) -> Po.Brim(mode(a0, a1, a2), rest(a0, a1, a2, w0, w1, w2)):
  brim(Nat.is_lt(a0, 10n), Nat.is_lt(a1, 10n), Nat.is_lt(a2, 10n), a0, a1, a2, w0, w1, w2, {==}, {==}, {==})

# ---- A pulverizer's turn ----

# With less scrap it still has less than ten.
def Keeps(b: Bool, c: Bool) -> Data:
  match b c:
    case True{} False{}:
      M.Yes(False{})
    case b c:
      Unit

def keeps(b: Bool, c: Bool, +a: Nat, +x: Nat, +le: T.Le(x, a), +e: {Nat.is_lt(a, 10n) == b : Bool}, +i: {Nat.is_lt(x, 10n) == c : Bool}) -> Keeps(b, c):
  match b c:
    case True{} False{}:
      Empty.absurd(M.Yes(False{}), M.clash(A.le_trans(10n, x, 9n, not_lt(x, i), A.le_trans(x, a, 9n, le, A.succ_le_of_lt(a, 10n, e)))))
    case True{} True{}:
      Unit{}
    case False{} True{}:
      Unit{}
    case False{} False{}:
      Unit{}

# Its first tick of work off what is behind.
def Turn(+warm: Bool, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +a0: Nat, +a1: Nat, +a2: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +d: Nat, +n: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat, +u: Nat, +got: Nat) -> Type:
  &c:Nat -> M.Both(Books(k, g, l, base, a0, a1, a2, w0, w1, w2, c, n, e, v, f, h, u, got), Cold(warm, k, c))

def warm_cold(warm: Bool, +k: Nat, +d: Nat, +on: M.Yes(warm)) -> Cold(warm, k, d):
  match warm:
    case True{}:
      Unit{}
    case False{}:
      Empty.absurd(Cold(False{}, k, d), M.clash(on))

def worked(+warm: Bool, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +a0: Nat, +a1: Nat, +a2: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +d: Nat, +n: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat, +u: Nat, +got: Nat, +on: M.Yes(warm), +dn: S.Done(k, base, got, d), x: Po.Worked(k, g, Nat.add(n, l), mode(a0, a1, a2), rest(a0, a1, a2, w0, w1, w2), d, e, v, u, f, h)) -> Turn(warm, k, g, l, base, a0, a1, a2, w0, w1, w2, d, n, e, v, f, h, u, 1n+got):
  (+c, both) = x
  (+le, pool) = both
  (c, ((pool, S.done_work(k, base, got, d, c, le, dn)), warm_cold(warm, k, c, on)))

def behind(warm: Bool, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +a0: Nat, +a1: Nat, +a2: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +d: Nat, +n: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat, +u: Nat, +got: Nat, +g40: T.Le(g, Nat.mul(40n, k)), +f1: T.Le(f, 1n), few: T.Le(Nat.add(Nat.mul(40n, sum3(a0, a1, a2)), sum3(w0, w1, w2)), 917n) | M.No(warm), +cold: Cold(warm, k, d), +h0: Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, n, e, v, f, h, u, got)) -> T.Le(d, Nat.mul(1000n, k)):
  match warm few:
    case False{} few:
      T.lin(T.Claim{T.V{0n}, T.Times{1000n, T.V{1n}}}, [T.Claim{T.V{0n}, T.Times{3n, T.V{1n}}}], [d, k], (cold, Unit{}), {==})
    case True{} Inl{few}:
      (pool, dn) = h0
      Po.low(k, g, Nat.add(n, l), mode(a0, a1, a2), rest(a0, a1, a2, w0, w1, w2), d, e, v, u, f, h, few, g40, f1, brims(a0, a1, a2, w0, w1, w2), pool)
    case True{} Inr{no}:
      Empty.absurd(T.Le(d, Nat.mul(1000n, k)), A.true_false(no))

def eases0(b0: Bool, b1: Bool, b2: Bool, c: Bool, +kp: Keeps(b0, c)) -> Po.Eases(modes(b0, b1, b2), modes(c, b1, b2)):
  match b0 b1 b2 c:
    case True{} True{} True{} True{}:
      Unit{}
    case True{} True{} True{} False{}:
      Empty.absurd(Po.Eases(modes(True{}, True{}, True{}), modes(False{}, True{}, True{})), M.clash(kp))
    case True{} True{} False{} True{}:
      Unit{}
    case True{} True{} False{} False{}:
      Empty.absurd(Po.Eases(modes(True{}, True{}, False{}), modes(False{}, True{}, False{})), M.clash(kp))
    case True{} False{} True{} True{}:
      Unit{}
    case True{} False{} True{} False{}:
      Empty.absurd(Po.Eases(modes(True{}, False{}, True{}), modes(False{}, False{}, True{})), M.clash(kp))
    case True{} False{} False{} True{}:
      Unit{}
    case True{} False{} False{} False{}:
      Empty.absurd(Po.Eases(modes(True{}, False{}, False{}), modes(False{}, False{}, False{})), M.clash(kp))
    case False{} True{} True{} True{}:
      Unit{}
    case False{} True{} True{} False{}:
      Unit{}
    case False{} True{} False{} True{}:
      Unit{}
    case False{} True{} False{} False{}:
      Unit{}
    case False{} False{} True{} True{}:
      Unit{}
    case False{} False{} True{} False{}:
      Unit{}
    case False{} False{} False{} True{}:
      Unit{}
    case False{} False{} False{} False{}:
      Unit{}

def up0(+x: Nat, +y: Nat, +z: Nat) -> {1n+sum3(x, y, z) == sum3(1n+x, y, z) : Nat}:
  {==}

def few0.at(+w: Nat, +a1: Nat, +w1: Nat, +a2: Nat, +w2: Nat, +w39: T.Le(w, 39n), lm1: Lim(a1, w1), lm2: Lim(a2, w2)) -> T.Le(rest(0n, a1, a2, w, w1, w2), 917n):
  (+x1, +x2) = lm1
  (+y1, +y2) = lm2
  T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.V{1n}}}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.K{917n}}, [T.Claim{T.V{2n}, T.K{39n}}, T.Claim{T.Times{40n, T.V{0n}}, T.K{400n}}, T.Claim{T.V{3n}, T.K{39n}}, T.Claim{T.Times{40n, T.V{1n}}, T.K{400n}}, T.Claim{T.V{4n}, T.K{39n}}], [a1, a2, w, w1, w2], (w39, (forty(a1, 10n, x1), (x2, (forty(a2, 10n, y1), (y2, Unit{}))))), {==})

def few0(warm: Bool, +a: Nat, +w: Nat, +a1: Nat, +w1: Nat, +a2: Nat, +w2: Nat, +w39: T.Le(w, 39n), +lm1: Lim(a1, w1), +lm2: Lim(a2, w2), +rested: Co.Rested(warm, a)) -> T.Le(rest(a, a1, a2, w, w1, w2), 917n) | M.No(warm):
  match warm:
    case True{}:
      Inl{(%Equal.sym(Nat, a, 0n, rested) : T.Le(rest(_, a1, a2, w, w1, w2), 917n); few0.at(w, a1, w1, a2, w2, w39, lm1, lm2))}
    case False{}:
      Inr{{==}}

def waits0(+warm: Bool, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +d: Nat, +n: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat, +a1: Nat, +w1: Nat, +u1: Nat, +g1: Nat, +a2: Nat, +w2: Nat, +u2: Nat, +g2: Nat, +a: Nat, +w: Nat, +had: Nat, +less: T.Le(d, Nat.mul(1000n, k)), +cold: Cold(warm, k, d), h0: Books(k, g, l, base, a, a1, a2, w, w1, w2, d, n, e, v, f, h, sum3(1n, u1, u2), sum3(had, g1, g2))) -> Turn(warm, k, g, l, base, a, a1, a2, w, w1, w2, d, n, e, v, f, h, sum3(0n, u1, u2), sum3(had, g1, g2)):
  (pool, dn) = h0
  (d, ((Po.waits(k, g, Nat.add(n, l), mode(a, a1, a2), rest(a, a1, a2, w, w1, w2), d, e, v, sum3(0n, u1, u2), f, h, less, (%Equal.sym(Nat, 1n+sum3(0n, u1, u2), sum3(1n, u1, u2), up0(0n, u1, u2)) : Po.Pool(k, g, Nat.add(n, l), mode(a, a1, a2), rest(a, a1, a2, w, w1, w2), d, e, v, _, f, h); pool)), dn), cold))

def works0(+warm: Bool, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +d: Nat, +n: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat, +a1: Nat, +w1: Nat, +u1: Nat, +g1: Nat, +a2: Nat, +w2: Nat, +u2: Nat, +g2: Nat, +a: Nat, +w: Nat, +had: Nat, +b: Nat, +x: Nat, +on: M.Yes(warm), +step: T.Le(Nat.add(Nat.mul(40n, a), w), Nat.add(Nat.add(Nat.mul(40n, b), x), 1n)), +le: T.Le(b, a), +us: T.Le(sum3(1n, u1, u2), 3n), h0: Books(k, g, l, base, a, a1, a2, w, w1, w2, d, n, e, v, f, h, sum3(1n, u1, u2), sum3(had, g1, g2))) -> Turn(warm, k, g, l, base, b, a1, a2, x, w1, w2, d, n, e, v, f, h, sum3(0n, u1, u2), sum3(1n+had, g1, g2)):
  (pool, +dn) = h0
  %up0(had, g1, g2) : Turn(warm, k, g, l, base, b, a1, a2, x, w1, w2, d, n, e, v, f, h, sum3(0n, u1, u2), _)
  worked(warm, k, g, l, base, b, a1, a2, x, w1, w2, d, n, e, v, f, h, sum3(0n, u1, u2), sum3(had, g1, g2), on, dn,
    Po.works(k, g, Nat.add(n, l), mode(a, a1, a2), mode(b, a1, a2), rest(a, a1, a2, w, w1, w2), rest(b, a1, a2, x, w1, w2), d, e, v, sum3(0n, u1, u2), f, h,
      T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.Plus{T.Times{40n, T.Plus{T.V{6n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{7n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.K{1n}}}, [T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.V{3n}}, T.Plus{T.Plus{T.Times{40n, T.V{6n}}, T.V{7n}}, T.K{1n}}}], [a, a1, a2, w, w1, w2, b, x], (step, Unit{}), {==}),
      eases0(Nat.is_lt(a, 10n), Nat.is_lt(a1, 10n), Nat.is_lt(a2, 10n), Nat.is_lt(b, 10n), keeps(Nat.is_lt(a, 10n), Nat.is_lt(b, 10n), a, b, le, {==}, {==})), brims(a, a1, a2, w, w1, w2),
      (%Equal.sym(Nat, 1n+sum3(0n, u1, u2), sum3(1n, u1, u2), up0(0n, u1, u2)) : T.Le(_, 3n); us), (%Equal.sym(Nat, 1n+sum3(0n, u1, u2), sum3(1n, u1, u2), up0(0n, u1, u2)) : Po.Pool(k, g, Nat.add(n, l), mode(a, a1, a2), rest(a, a1, a2, w, w1, w2), d, e, v, _, f, h); pool)))

def mill_turn0(y: Nat, +mk: Nat, +warm: Bool, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +d: Nat, +n: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat, +a1: Nat, +w1: Nat, +u1: Nat, +g1: Nat, +a2: Nat, +w2: Nat, +u2: Nat, +g2: Nat, +a: Nat, +w: Nat, +had: Nat, +b: Nat, +x: Nat, +g40: T.Le(g, Nat.mul(40n, k)), +f1: T.Le(f, 1n), +w39: T.Le(w, 39n), +lm1: Lim(a1, w1), +lm2: Lim(a2, w2), +us: T.Le(sum3(1n, u1, u2), 3n), +cold: Cold(warm, k, d), did: Co.Did(y, mk, warm, a, w, b, x), +h0: Books(k, g, l, base, a, a1, a2, w, w1, w2, d, n, e, v, f, h, sum3(1n, u1, u2), sum3(had, g1, g2))) -> Turn(warm, k, g, l, base, b, a1, a2, x, w1, w2, d, n, e, v, f, h, sum3(0n, u1, u2), sum3(Nat.add(y, had), g1, g2)):
  match y:
    case 0n:
      (+ea, (+ew, rested)) = did
      %Equal.sym(Nat, b, a, ea) : Turn(warm, k, g, l, base, _, a1, a2, x, w1, w2, d, n, e, v, f, h, sum3(0n, u1, u2), sum3(had, g1, g2))
      %Equal.sym(Nat, x, w, ew) : Turn(warm, k, g, l, base, a, a1, a2, _, w1, w2, d, n, e, v, f, h, sum3(0n, u1, u2), sum3(had, g1, g2))
      waits0(warm, k, g, l, base, d, n, e, v, f, h, a1, w1, u1, g1, a2, w2, u2, g2, a, w, had, behind(warm, k, g, l, base, a, a1, a2, w, w1, w2, d, n, e, v, f, h, sum3(1n, u1, u2), sum3(had, g1, g2), g40, f1, few0(warm, a, w, a1, w1, a2, w2, w39, lm1, lm2, rested), cold, h0), cold, h0)
    case 1n:
      (+on, (+step, (full, (+le, more)))) = did
      works0(warm, k, g, l, base, d, n, e, v, f, h, a1, w1, u1, g1, a2, w2, u2, g2, a, w, had, b, x, on, step, le, us, h0)
    case 2n+c:
      Empty.absurd(Turn(warm, k, g, l, base, b, a1, a2, x, w1, w2, d, n, e, v, f, h, sum3(0n, u1, u2), sum3(Nat.add(2n+c, had), g1, g2)), M.clash(did))

def eases1(b0: Bool, b1: Bool, b2: Bool, c: Bool, +kp: Keeps(b1, c)) -> Po.Eases(modes(b0, b1, b2), modes(b0, c, b2)):
  match b0 b1 b2 c:
    case True{} True{} True{} True{}:
      Unit{}
    case True{} True{} True{} False{}:
      Empty.absurd(Po.Eases(modes(True{}, True{}, True{}), modes(True{}, False{}, True{})), M.clash(kp))
    case True{} True{} False{} True{}:
      Unit{}
    case True{} True{} False{} False{}:
      Empty.absurd(Po.Eases(modes(True{}, True{}, False{}), modes(True{}, False{}, False{})), M.clash(kp))
    case True{} False{} True{} True{}:
      Unit{}
    case True{} False{} True{} False{}:
      Unit{}
    case True{} False{} False{} True{}:
      Unit{}
    case True{} False{} False{} False{}:
      Unit{}
    case False{} True{} True{} True{}:
      Unit{}
    case False{} True{} True{} False{}:
      Empty.absurd(Po.Eases(modes(False{}, True{}, True{}), modes(False{}, False{}, True{})), M.clash(kp))
    case False{} True{} False{} True{}:
      Unit{}
    case False{} True{} False{} False{}:
      Empty.absurd(Po.Eases(modes(False{}, True{}, False{}), modes(False{}, False{}, False{})), M.clash(kp))
    case False{} False{} True{} True{}:
      Unit{}
    case False{} False{} True{} False{}:
      Unit{}
    case False{} False{} False{} True{}:
      Unit{}
    case False{} False{} False{} False{}:
      Unit{}

def up1(+x: Nat, +y: Nat, +z: Nat) -> {1n+sum3(x, y, z) == sum3(x, 1n+y, z) : Nat}:
  A.le_antisym(1n+sum3(x, y, z), sum3(x, 1n+y, z), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}}, [], [x, y, z], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}}, [], [x, y, z], Unit{}, {==}))

def few1.at(+w: Nat, +a0: Nat, +w0: Nat, +a2: Nat, +w2: Nat, +w39: T.Le(w, 39n), lm0: Lim(a0, w0), lm2: Lim(a2, w2)) -> T.Le(rest(a0, 0n, a2, w0, w, w2), 917n):
  (+x1, +x2) = lm0
  (+y1, +y2) = lm2
  T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.V{1n}}}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.K{917n}}, [T.Claim{T.V{3n}, T.K{39n}}, T.Claim{T.Times{40n, T.V{0n}}, T.K{400n}}, T.Claim{T.V{2n}, T.K{39n}}, T.Claim{T.Times{40n, T.V{1n}}, T.K{400n}}, T.Claim{T.V{4n}, T.K{39n}}], [a0, a2, w0, w, w2], (w39, (forty(a0, 10n, x1), (x2, (forty(a2, 10n, y1), (y2, Unit{}))))), {==})

def few1(warm: Bool, +a: Nat, +w: Nat, +a0: Nat, +w0: Nat, +a2: Nat, +w2: Nat, +w39: T.Le(w, 39n), +lm0: Lim(a0, w0), +lm2: Lim(a2, w2), +rested: Co.Rested(warm, a)) -> T.Le(rest(a0, a, a2, w0, w, w2), 917n) | M.No(warm):
  match warm:
    case True{}:
      Inl{(%Equal.sym(Nat, a, 0n, rested) : T.Le(rest(a0, _, a2, w0, w, w2), 917n); few1.at(w, a0, w0, a2, w2, w39, lm0, lm2))}
    case False{}:
      Inr{{==}}

def waits1(+warm: Bool, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +d: Nat, +n: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat, +a0: Nat, +w0: Nat, +u0: Nat, +g0: Nat, +a2: Nat, +w2: Nat, +u2: Nat, +g2: Nat, +a: Nat, +w: Nat, +had: Nat, +less: T.Le(d, Nat.mul(1000n, k)), +cold: Cold(warm, k, d), h0: Books(k, g, l, base, a0, a, a2, w0, w, w2, d, n, e, v, f, h, sum3(u0, 1n, u2), sum3(g0, had, g2))) -> Turn(warm, k, g, l, base, a0, a, a2, w0, w, w2, d, n, e, v, f, h, sum3(u0, 0n, u2), sum3(g0, had, g2)):
  (pool, dn) = h0
  (d, ((Po.waits(k, g, Nat.add(n, l), mode(a0, a, a2), rest(a0, a, a2, w0, w, w2), d, e, v, sum3(u0, 0n, u2), f, h, less, (%Equal.sym(Nat, 1n+sum3(u0, 0n, u2), sum3(u0, 1n, u2), up1(u0, 0n, u2)) : Po.Pool(k, g, Nat.add(n, l), mode(a0, a, a2), rest(a0, a, a2, w0, w, w2), d, e, v, _, f, h); pool)), dn), cold))

def works1(+warm: Bool, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +d: Nat, +n: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat, +a0: Nat, +w0: Nat, +u0: Nat, +g0: Nat, +a2: Nat, +w2: Nat, +u2: Nat, +g2: Nat, +a: Nat, +w: Nat, +had: Nat, +b: Nat, +x: Nat, +on: M.Yes(warm), +step: T.Le(Nat.add(Nat.mul(40n, a), w), Nat.add(Nat.add(Nat.mul(40n, b), x), 1n)), +le: T.Le(b, a), +us: T.Le(sum3(u0, 1n, u2), 3n), h0: Books(k, g, l, base, a0, a, a2, w0, w, w2, d, n, e, v, f, h, sum3(u0, 1n, u2), sum3(g0, had, g2))) -> Turn(warm, k, g, l, base, a0, b, a2, w0, x, w2, d, n, e, v, f, h, sum3(u0, 0n, u2), sum3(g0, 1n+had, g2)):
  (pool, +dn) = h0
  %up1(g0, had, g2) : Turn(warm, k, g, l, base, a0, b, a2, w0, x, w2, d, n, e, v, f, h, sum3(u0, 0n, u2), _)
  worked(warm, k, g, l, base, a0, b, a2, w0, x, w2, d, n, e, v, f, h, sum3(u0, 0n, u2), sum3(g0, had, g2), on, dn,
    Po.works(k, g, Nat.add(n, l), mode(a0, a, a2), mode(a0, b, a2), rest(a0, a, a2, w0, w, w2), rest(a0, b, a2, w0, x, w2), d, e, v, sum3(u0, 0n, u2), f, h,
      T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{6n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.Plus{T.V{7n}, T.V{5n}}}}, T.K{1n}}}, [T.Claim{T.Plus{T.Times{40n, T.V{1n}}, T.V{4n}}, T.Plus{T.Plus{T.Times{40n, T.V{6n}}, T.V{7n}}, T.K{1n}}}], [a0, a, a2, w0, w, w2, b, x], (step, Unit{}), {==}),
      eases1(Nat.is_lt(a0, 10n), Nat.is_lt(a, 10n), Nat.is_lt(a2, 10n), Nat.is_lt(b, 10n), keeps(Nat.is_lt(a, 10n), Nat.is_lt(b, 10n), a, b, le, {==}, {==})), brims(a0, a, a2, w0, w, w2),
      (%Equal.sym(Nat, 1n+sum3(u0, 0n, u2), sum3(u0, 1n, u2), up1(u0, 0n, u2)) : T.Le(_, 3n); us), (%Equal.sym(Nat, 1n+sum3(u0, 0n, u2), sum3(u0, 1n, u2), up1(u0, 0n, u2)) : Po.Pool(k, g, Nat.add(n, l), mode(a0, a, a2), rest(a0, a, a2, w0, w, w2), d, e, v, _, f, h); pool)))

def mill_turn1(y: Nat, +mk: Nat, +warm: Bool, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +d: Nat, +n: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat, +a0: Nat, +w0: Nat, +u0: Nat, +g0: Nat, +a2: Nat, +w2: Nat, +u2: Nat, +g2: Nat, +a: Nat, +w: Nat, +had: Nat, +b: Nat, +x: Nat, +g40: T.Le(g, Nat.mul(40n, k)), +f1: T.Le(f, 1n), +w39: T.Le(w, 39n), +lm0: Lim(a0, w0), +lm2: Lim(a2, w2), +us: T.Le(sum3(u0, 1n, u2), 3n), +cold: Cold(warm, k, d), did: Co.Did(y, mk, warm, a, w, b, x), +h0: Books(k, g, l, base, a0, a, a2, w0, w, w2, d, n, e, v, f, h, sum3(u0, 1n, u2), sum3(g0, had, g2))) -> Turn(warm, k, g, l, base, a0, b, a2, w0, x, w2, d, n, e, v, f, h, sum3(u0, 0n, u2), sum3(g0, Nat.add(y, had), g2)):
  match y:
    case 0n:
      (+ea, (+ew, rested)) = did
      %Equal.sym(Nat, b, a, ea) : Turn(warm, k, g, l, base, a0, _, a2, w0, x, w2, d, n, e, v, f, h, sum3(u0, 0n, u2), sum3(g0, had, g2))
      %Equal.sym(Nat, x, w, ew) : Turn(warm, k, g, l, base, a0, a, a2, w0, _, w2, d, n, e, v, f, h, sum3(u0, 0n, u2), sum3(g0, had, g2))
      waits1(warm, k, g, l, base, d, n, e, v, f, h, a0, w0, u0, g0, a2, w2, u2, g2, a, w, had, behind(warm, k, g, l, base, a0, a, a2, w0, w, w2, d, n, e, v, f, h, sum3(u0, 1n, u2), sum3(g0, had, g2), g40, f1, few1(warm, a, w, a0, w0, a2, w2, w39, lm0, lm2, rested), cold, h0), cold, h0)
    case 1n:
      (+on, (+step, (full, (+le, more)))) = did
      works1(warm, k, g, l, base, d, n, e, v, f, h, a0, w0, u0, g0, a2, w2, u2, g2, a, w, had, b, x, on, step, le, us, h0)
    case 2n+c:
      Empty.absurd(Turn(warm, k, g, l, base, a0, b, a2, w0, x, w2, d, n, e, v, f, h, sum3(u0, 0n, u2), sum3(g0, Nat.add(2n+c, had), g2)), M.clash(did))

def eases2(b0: Bool, b1: Bool, b2: Bool, c: Bool, +kp: Keeps(b2, c)) -> Po.Eases(modes(b0, b1, b2), modes(b0, b1, c)):
  match b0 b1 b2 c:
    case True{} True{} True{} True{}:
      Unit{}
    case True{} True{} True{} False{}:
      Empty.absurd(Po.Eases(modes(True{}, True{}, True{}), modes(True{}, True{}, False{})), M.clash(kp))
    case True{} True{} False{} True{}:
      Unit{}
    case True{} True{} False{} False{}:
      Unit{}
    case True{} False{} True{} True{}:
      Unit{}
    case True{} False{} True{} False{}:
      Empty.absurd(Po.Eases(modes(True{}, False{}, True{}), modes(True{}, False{}, False{})), M.clash(kp))
    case True{} False{} False{} True{}:
      Unit{}
    case True{} False{} False{} False{}:
      Unit{}
    case False{} True{} True{} True{}:
      Unit{}
    case False{} True{} True{} False{}:
      Empty.absurd(Po.Eases(modes(False{}, True{}, True{}), modes(False{}, True{}, False{})), M.clash(kp))
    case False{} True{} False{} True{}:
      Unit{}
    case False{} True{} False{} False{}:
      Unit{}
    case False{} False{} True{} True{}:
      Unit{}
    case False{} False{} True{} False{}:
      Empty.absurd(Po.Eases(modes(False{}, False{}, True{}), modes(False{}, False{}, False{})), M.clash(kp))
    case False{} False{} False{} True{}:
      Unit{}
    case False{} False{} False{} False{}:
      Unit{}

def up2(+x: Nat, +y: Nat, +z: Nat) -> {1n+sum3(x, y, z) == sum3(x, y, 1n+z) : Nat}:
  A.le_antisym(1n+sum3(x, y, z), sum3(x, y, 1n+z), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}}, [], [x, y, z], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}}, T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}}, [], [x, y, z], Unit{}, {==}))

def few2.at(+w: Nat, +a0: Nat, +w0: Nat, +a1: Nat, +w1: Nat, +w39: T.Le(w, 39n), lm0: Lim(a0, w0), lm1: Lim(a1, w1)) -> T.Le(rest(a0, a1, 0n, w0, w1, w), 917n):
  (+x1, +x2) = lm0
  (+y1, +y2) = lm1
  T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{0n}}}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.K{917n}}, [T.Claim{T.V{4n}, T.K{39n}}, T.Claim{T.Times{40n, T.V{0n}}, T.K{400n}}, T.Claim{T.V{2n}, T.K{39n}}, T.Claim{T.Times{40n, T.V{1n}}, T.K{400n}}, T.Claim{T.V{3n}, T.K{39n}}], [a0, a1, w0, w1, w], (w39, (forty(a0, 10n, x1), (x2, (forty(a1, 10n, y1), (y2, Unit{}))))), {==})

def few2(warm: Bool, +a: Nat, +w: Nat, +a0: Nat, +w0: Nat, +a1: Nat, +w1: Nat, +w39: T.Le(w, 39n), +lm0: Lim(a0, w0), +lm1: Lim(a1, w1), +rested: Co.Rested(warm, a)) -> T.Le(rest(a0, a1, a, w0, w1, w), 917n) | M.No(warm):
  match warm:
    case True{}:
      Inl{(%Equal.sym(Nat, a, 0n, rested) : T.Le(rest(a0, a1, _, w0, w1, w), 917n); few2.at(w, a0, w0, a1, w1, w39, lm0, lm1))}
    case False{}:
      Inr{{==}}

def waits2(+warm: Bool, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +d: Nat, +n: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat, +a0: Nat, +w0: Nat, +u0: Nat, +g0: Nat, +a1: Nat, +w1: Nat, +u1: Nat, +g1: Nat, +a: Nat, +w: Nat, +had: Nat, +less: T.Le(d, Nat.mul(1000n, k)), +cold: Cold(warm, k, d), h0: Books(k, g, l, base, a0, a1, a, w0, w1, w, d, n, e, v, f, h, sum3(u0, u1, 1n), sum3(g0, g1, had))) -> Turn(warm, k, g, l, base, a0, a1, a, w0, w1, w, d, n, e, v, f, h, sum3(u0, u1, 0n), sum3(g0, g1, had)):
  (pool, dn) = h0
  (d, ((Po.waits(k, g, Nat.add(n, l), mode(a0, a1, a), rest(a0, a1, a, w0, w1, w), d, e, v, sum3(u0, u1, 0n), f, h, less, (%Equal.sym(Nat, 1n+sum3(u0, u1, 0n), sum3(u0, u1, 1n), up2(u0, u1, 0n)) : Po.Pool(k, g, Nat.add(n, l), mode(a0, a1, a), rest(a0, a1, a, w0, w1, w), d, e, v, _, f, h); pool)), dn), cold))

def works2(+warm: Bool, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +d: Nat, +n: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat, +a0: Nat, +w0: Nat, +u0: Nat, +g0: Nat, +a1: Nat, +w1: Nat, +u1: Nat, +g1: Nat, +a: Nat, +w: Nat, +had: Nat, +b: Nat, +x: Nat, +on: M.Yes(warm), +step: T.Le(Nat.add(Nat.mul(40n, a), w), Nat.add(Nat.add(Nat.mul(40n, b), x), 1n)), +le: T.Le(b, a), +us: T.Le(sum3(u0, u1, 1n), 3n), h0: Books(k, g, l, base, a0, a1, a, w0, w1, w, d, n, e, v, f, h, sum3(u0, u1, 1n), sum3(g0, g1, had))) -> Turn(warm, k, g, l, base, a0, a1, b, w0, w1, x, d, n, e, v, f, h, sum3(u0, u1, 0n), sum3(g0, g1, 1n+had)):
  (pool, +dn) = h0
  %up2(g0, g1, had) : Turn(warm, k, g, l, base, a0, a1, b, w0, w1, x, d, n, e, v, f, h, sum3(u0, u1, 0n), _)
  worked(warm, k, g, l, base, a0, a1, b, w0, w1, x, d, n, e, v, f, h, sum3(u0, u1, 0n), sum3(g0, g1, had), on, dn,
    Po.works(k, g, Nat.add(n, l), mode(a0, a1, a), mode(a0, a1, b), rest(a0, a1, a, w0, w1, w), rest(a0, a1, b, w0, w1, x), d, e, v, sum3(u0, u1, 0n), f, h,
      T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{6n}}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{7n}}}}, T.K{1n}}}, [T.Claim{T.Plus{T.Times{40n, T.V{2n}}, T.V{5n}}, T.Plus{T.Plus{T.Times{40n, T.V{6n}}, T.V{7n}}, T.K{1n}}}], [a0, a1, a, w0, w1, w, b, x], (step, Unit{}), {==}),
      eases2(Nat.is_lt(a0, 10n), Nat.is_lt(a1, 10n), Nat.is_lt(a, 10n), Nat.is_lt(b, 10n), keeps(Nat.is_lt(a, 10n), Nat.is_lt(b, 10n), a, b, le, {==}, {==})), brims(a0, a1, a, w0, w1, w),
      (%Equal.sym(Nat, 1n+sum3(u0, u1, 0n), sum3(u0, u1, 1n), up2(u0, u1, 0n)) : T.Le(_, 3n); us), (%Equal.sym(Nat, 1n+sum3(u0, u1, 0n), sum3(u0, u1, 1n), up2(u0, u1, 0n)) : Po.Pool(k, g, Nat.add(n, l), mode(a0, a1, a), rest(a0, a1, a, w0, w1, w), d, e, v, _, f, h); pool)))

def mill_turn2(y: Nat, +mk: Nat, +warm: Bool, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +d: Nat, +n: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat, +a0: Nat, +w0: Nat, +u0: Nat, +g0: Nat, +a1: Nat, +w1: Nat, +u1: Nat, +g1: Nat, +a: Nat, +w: Nat, +had: Nat, +b: Nat, +x: Nat, +g40: T.Le(g, Nat.mul(40n, k)), +f1: T.Le(f, 1n), +w39: T.Le(w, 39n), +lm0: Lim(a0, w0), +lm1: Lim(a1, w1), +us: T.Le(sum3(u0, u1, 1n), 3n), +cold: Cold(warm, k, d), did: Co.Did(y, mk, warm, a, w, b, x), +h0: Books(k, g, l, base, a0, a1, a, w0, w1, w, d, n, e, v, f, h, sum3(u0, u1, 1n), sum3(g0, g1, had))) -> Turn(warm, k, g, l, base, a0, a1, b, w0, w1, x, d, n, e, v, f, h, sum3(u0, u1, 0n), sum3(g0, g1, Nat.add(y, had))):
  match y:
    case 0n:
      (+ea, (+ew, rested)) = did
      %Equal.sym(Nat, b, a, ea) : Turn(warm, k, g, l, base, a0, a1, _, w0, w1, x, d, n, e, v, f, h, sum3(u0, u1, 0n), sum3(g0, g1, had))
      %Equal.sym(Nat, x, w, ew) : Turn(warm, k, g, l, base, a0, a1, a, w0, w1, _, d, n, e, v, f, h, sum3(u0, u1, 0n), sum3(g0, g1, had))
      waits2(warm, k, g, l, base, d, n, e, v, f, h, a0, w0, u0, g0, a1, w1, u1, g1, a, w, had, behind(warm, k, g, l, base, a0, a1, a, w0, w1, w, d, n, e, v, f, h, sum3(u0, u1, 1n), sum3(g0, g1, had), g40, f1, few2(warm, a, w, a0, w0, a1, w1, w39, lm0, lm1, rested), cold, h0), cold, h0)
    case 1n:
      (+on, (+step, (full, (+le, more)))) = did
      works2(warm, k, g, l, base, d, n, e, v, f, h, a0, w0, u0, g0, a1, w1, u1, g1, a, w, had, b, x, on, step, le, us, h0)
    case 2n+c:
      Empty.absurd(Turn(warm, k, g, l, base, a0, a1, b, w0, w1, x, d, n, e, v, f, h, sum3(u0, u1, 0n), sum3(g0, g1, Nat.add(2n+c, had))), M.clash(did))

# ---- The belt's turn ----

# Its first scrap comes closer.
def slides(+k: Nat, +g: Nat, +l: Nat, +base: Nat, +a0: Nat, +a1: Nat, +a2: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +d: Nat, +n: Nat, +i: Nat, +v: Nat, +h: Nat, +u: Nat, +got: Nat, +some: T.Le(1n, i), h0: Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, n, 1n+i, v, 1n, h, u, got)) -> Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, n, i, v, 0n, h, u, got):
  (pool, dn) = h0
  (Po.slide(k, g, Nat.add(n, l), mode(a0, a1, a2), rest(a0, a1, a2, w0, w1, w2), d, i, v, u, h, some, pool), dn)

# The belt is empty, and so is the inlet then.
def dries(+k: Nat, +g: Nat, +l: Nat, +base: Nat, +a0: Nat, +a1: Nat, +a2: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +d: Nat, +n: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat, +u: Nat, +got: Nat, +n0: {n == 0n : Nat}, +l0: {l == 0n : Nat}, h0: Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, n, e, v, f, h, u, got)) -> Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, n, e, v, 0n, h, u, got):
  (pool, dn) = h0
  +z = {(%Equal.sym(Nat, n, 0n, n0) : {Nat.add(_, l) == 0n : Nat}; l0) : {Nat.add(n, l) == 0n : Nat}}
  ((%Equal.sym(Nat, Nat.add(n, l), 0n, z) : Po.Pool(k, g, _, mode(a0, a1, a2), rest(a0, a1, a2, w0, w1, w2), d, e, v, u, 0n, h);
    Po.dry(k, g, mode(a0, a1, a2), rest(a0, a1, a2, w0, w1, w2), d, e, v, u, f, h, (%z : Po.Pool(k, g, _, mode(a0, a1, a2), rest(a0, a1, a2, w0, w1, w2), d, e, v, u, f, h); pool))), dn)

def closed_at(b2: Bool) -> Po.Closed(modes(False{}, False{}, b2)):
  match b2:
    case True{}:
      Unit{}
    case False{}:
      Unit{}

def closed(+a0: Nat, +a1: Nat, +a2: Nat, +e0: M.No(Nat.is_lt(a0, 10n)), +e1: M.No(Nat.is_lt(a1, 10n))) -> Po.Closed(mode(a0, a1, a2)):
  %Equal.sym(Bool, Nat.is_lt(a0, 10n), False{}, e0) : Po.Closed(modes(_, Nat.is_lt(a1, 10n), Nat.is_lt(a2, 10n)))
  %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, e1) : Po.Closed(modes(False{}, _, Nat.is_lt(a2, 10n)))
  closed_at(Nat.is_lt(a2, 10n))

# The first two are full, so it stays.
def refused(+k: Nat, +g: Nat, +l: Nat, +base: Nat, +a0: Nat, +a1: Nat, +a2: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +d: Nat, +n: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat, +u: Nat, +got: Nat, +e0: M.No(Nat.is_lt(a0, 10n)), +e1: M.No(Nat.is_lt(a1, 10n)), +h1: T.Le(h, 1n), h0: Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, n, e, v, f, h, u, got)) -> Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, n, 1n, v, 0n, h, u, got):
  (pool, dn) = h0
  (Po.stuck(k, g, Nat.add(n, l), mode(a0, a1, a2), rest(a0, a1, a2, w0, w1, w2), d, e, v, u, f, h, closed(a0, a1, a2, e0, e1), h1, pool), dn)

# One of the first two gets it.
def open0(+a0: Nat, +a1: Nat, +a2: Nat, +e0: M.Yes(Nat.is_lt(a0, 10n))) -> {mode(a0, a1, a2) == Po.Open{} : Po.Mode}:
  %Equal.sym(Bool, Nat.is_lt(a0, 10n), True{}, e0) : {modes(_, Nat.is_lt(a1, 10n), Nat.is_lt(a2, 10n)) == Po.Open{} : Po.Mode}
  {==}

def open1.at(b0: Bool, +b2: Bool) -> {modes(b0, True{}, b2) == Po.Open{} : Po.Mode}:
  match b0:
    case True{}:
      {==}
    case False{}:
      {==}

def open1(+a0: Nat, +a1: Nat, +a2: Nat, +e1: M.Yes(Nat.is_lt(a1, 10n))) -> {mode(a0, a1, a2) == Po.Open{} : Po.Mode}:
  %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {modes(Nat.is_lt(a0, 10n), _, Nat.is_lt(a2, 10n)) == Po.Open{} : Po.Mode}
  open1.at(Nat.is_lt(a0, 10n), Nat.is_lt(a2, 10n))

def more0(+a0: Nat, +a1: Nat, +a2: Nat, +w0: Nat, +w1: Nat, +w2: Nat) -> {Nat.add(40n, rest(a0, a1, a2, w0, w1, w2)) == rest(1n+a0, a1, a2, w0, w1, w2) : Nat}:
  A.le_antisym(Nat.add(40n, rest(a0, a1, a2, w0, w1, w2)), rest(1n+a0, a1, a2, w0, w1, w2), T.lin(T.Claim{T.Plus{T.K{40n}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.Times{40n, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, [], [a0, a1, a2, w0, w1, w2], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.K{40n}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, [], [a0, a1, a2, w0, w1, w2], Unit{}, {==}))

def handed0(+k: Nat, +g: Nat, +l: Nat, +base: Nat, +a0: Nat, +a1: Nat, +a2: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +d: Nat, +n: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat, +u: Nat, +got: Nat, +room: M.Yes(Nat.is_lt(a0, 10n)), +f1: T.Le(f, 1n), h0: Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, 1n+n, e, v, f, h, u, got)) -> Books(k, g, l, base, 1n+a0, a1, a2, w0, w1, w2, d, n, 13n, 6n, 0n, h, u, got):
  (pool, dn) = h0
  ((%more0(a0, a1, a2, w0, w1, w2) : Po.Pool(k, g, Nat.add(n, l), mode(1n+a0, a1, a2), _, d, 13n, 6n, u, 0n, h);
    Po.give(k, g, Nat.add(n, l), mode(1n+a0, a1, a2), rest(a0, a1, a2, w0, w1, w2), d, e, v, u, f, h, f1, (%open0(a0, a1, a2, room) : Po.Pool(k, g, 1n+Nat.add(n, l), _, rest(a0, a1, a2, w0, w1, w2), d, e, v, u, f, h); pool))), dn)

def more1(+a0: Nat, +a1: Nat, +a2: Nat, +w0: Nat, +w1: Nat, +w2: Nat) -> {Nat.add(40n, rest(a0, a1, a2, w0, w1, w2)) == rest(a0, 1n+a1, a2, w0, w1, w2) : Nat}:
  A.le_antisym(Nat.add(40n, rest(a0, a1, a2, w0, w1, w2)), rest(a0, 1n+a1, a2, w0, w1, w2), T.lin(T.Claim{T.Plus{T.K{40n}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, [], [a0, a1, a2, w0, w1, w2], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, T.Plus{T.K{40n}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}}, [], [a0, a1, a2, w0, w1, w2], Unit{}, {==}))

def handed1(+k: Nat, +g: Nat, +l: Nat, +base: Nat, +a0: Nat, +a1: Nat, +a2: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +d: Nat, +n: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat, +u: Nat, +got: Nat, +room: M.Yes(Nat.is_lt(a1, 10n)), +f1: T.Le(f, 1n), h0: Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, 1n+n, e, v, f, h, u, got)) -> Books(k, g, l, base, a0, 1n+a1, a2, w0, w1, w2, d, n, 13n, 6n, 0n, h, u, got):
  (pool, dn) = h0
  ((%more1(a0, a1, a2, w0, w1, w2) : Po.Pool(k, g, Nat.add(n, l), mode(a0, 1n+a1, a2), _, d, 13n, 6n, u, 0n, h);
    Po.give(k, g, Nat.add(n, l), mode(a0, 1n+a1, a2), rest(a0, a1, a2, w0, w1, w2), d, e, v, u, f, h, f1, (%open1(a0, a1, a2, room) : Po.Pool(k, g, 1n+Nat.add(n, l), _, rest(a0, a1, a2, w0, w1, w2), d, e, v, u, f, h); pool))), dn)

# ---- The unloader's turn ----

def comes_near(+k: Nat, +g: Nat, +l: Nat, +base: Nat, +a0: Nat, +a1: Nat, +a2: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +d: Nat, +n: Nat, +e: Nat, +j: Nat, +f: Nat, +u: Nat, +got: Nat, +some: T.Le(1n, j), h0: Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, n, e, 1n+j, f, 1n, u, got)) -> Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, n, e, j, f, 0n, u, got):
  (pool, dn) = h0
  (Po.nears(k, g, Nat.add(n, l), mode(a0, a1, a2), rest(a0, a1, a2, w0, w1, w2), d, e, j, u, f, some, pool), dn)

def Even(+b1: Nat, +b2: Nat) -> Data:
  M.Yes(Nat.is_lt(b1, 10n) || Nat.is_le(9n, b2))

def nine(+b1: Nat, +b2: Nat, +no: {Nat.is_lt(b1, 10n) == False{} : Bool}, +ev: Even(b1, b2)) -> T.Le(9n, b2):
  (%no : M.Yes(_ || Nat.is_le(9n, b2)); ev)

# b1, b2: what the second and the third have after it.
def big(+a0: Nat, +a1: Nat, +a2: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +b1: Nat, +b2: Nat, +sum: {Nat.add(b1, b2) == Nat.add(a1, a2) : Nat}, +ev: Even(b1, b2), +n0: {Nat.is_lt(a0, 10n) == False{} : Bool}, +n1: {Nat.is_lt(b1, 10n) == False{} : Bool}) -> T.Le(1159n, rest(a0, a1, a2, w0, w1, w2)):
  %sum : T.Le(1159n, Nat.add(Nat.mul(40n, Nat.add(a0, _)), sum3(w0, w1, w2)))
  T.lin(T.Claim{T.K{1159n}, T.Plus{T.Times{40n, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}}, [T.Claim{T.K{400n}, T.Times{40n, T.V{0n}}}, T.Claim{T.K{400n}, T.Times{40n, T.V{1n}}}, T.Claim{T.K{360n}, T.Times{40n, T.V{2n}}}], [a0, b1, b2, w0, w1, w2], (forty(10n, a0, not_lt(a0, n0)), (forty(10n, b1, not_lt(b1, n1)), (forty(9n, b2, nine(b1, b2, n1, ev)), Unit{}))), {==})

def drawn(c0: Bool, c1: Bool, c2: Bool, x1: Bool, x2: Bool, +a0: Nat, +a1: Nat, +a2: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +b1: Nat, +b2: Nat, +sum: {Nat.add(b1, b2) == Nat.add(a1, a2) : Nat}, +ev: Even(b1, b2), +full: Po.Brim(modes(c0, c1, c2), rest(a0, a1, a2, w0, w1, w2)), +n0: {Nat.is_lt(a0, 10n) == c0 : Bool}, +n1: {Nat.is_lt(b1, 10n) == x1 : Bool}) -> Po.Draws(modes(c0, c1, c2), modes(c0, x1, x2), rest(a0, a1, a2, w0, w1, w2)):
  match c0 c1 c2 x1 x2:
    case True{} True{} True{} True{} True{}:
      Unit{}
    case True{} True{} True{} True{} False{}:
      Unit{}
    case True{} True{} True{} False{} True{}:
      Unit{}
    case True{} True{} True{} False{} False{}:
      Unit{}
    case True{} True{} False{} True{} True{}:
      Unit{}
    case True{} True{} False{} True{} False{}:
      Unit{}
    case True{} True{} False{} False{} True{}:
      Unit{}
    case True{} True{} False{} False{} False{}:
      Unit{}
    case True{} False{} True{} True{} True{}:
      Unit{}
    case True{} False{} True{} True{} False{}:
      Unit{}
    case True{} False{} True{} False{} True{}:
      Unit{}
    case True{} False{} True{} False{} False{}:
      Unit{}
    case True{} False{} False{} True{} True{}:
      Unit{}
    case True{} False{} False{} True{} False{}:
      Unit{}
    case True{} False{} False{} False{} True{}:
      Unit{}
    case True{} False{} False{} False{} False{}:
      Unit{}
    case False{} True{} True{} True{} True{}:
      Unit{}
    case False{} True{} True{} True{} False{}:
      Unit{}
    case False{} True{} True{} False{} True{}:
      big(a0, a1, a2, w0, w1, w2, b1, b2, sum, ev, n0, n1)
    case False{} True{} True{} False{} False{}:
      Unit{}
    case False{} True{} False{} True{} True{}:
      Unit{}
    case False{} True{} False{} True{} False{}:
      Unit{}
    case False{} True{} False{} False{} True{}:
      big(a0, a1, a2, w0, w1, w2, b1, b2, sum, ev, n0, n1)
    case False{} True{} False{} False{} False{}:
      Unit{}
    case False{} False{} True{} True{} True{}:
      Unit{}
    case False{} False{} True{} True{} False{}:
      Unit{}
    case False{} False{} True{} False{} True{}:
      big(a0, a1, a2, w0, w1, w2, b1, b2, sum, ev, n0, n1)
    case False{} False{} True{} False{} False{}:
      Unit{}
    case False{} False{} False{} True{} True{}:
      A.le_trans(1159n, 1200n, rest(a0, a1, a2, w0, w1, w2), {==}, full)
    case False{} False{} False{} True{} False{}:
      A.le_trans(1159n, 1200n, rest(a0, a1, a2, w0, w1, w2), {==}, full)
    case False{} False{} False{} False{} True{}:
      big(a0, a1, a2, w0, w1, w2, b1, b2, sum, ev, n0, n1)
    case False{} False{} False{} False{} False{}:
      big(a0, a1, a2, w0, w1, w2, b1, b2, sum, ev, n0, n1)

def moves(+k: Nat, +g: Nat, +l: Nat, +base: Nat, +a0: Nat, +a1: Nat, +a2: Nat, +w0: Nat, +w1: Nat, +w2: Nat, +d: Nat, +n: Nat, +e: Nat, +v: Nat, +f: Nat, +h: Nat, +u: Nat, +got: Nat, +b1: Nat, +b2: Nat, +u3: T.Le(u, 3n), +sum: {Nat.add(b1, b2) == Nat.add(a1, a2) : Nat}, +ev: Even(b1, b2), h0: Books(k, g, l, base, a0, a1, a2, w0, w1, w2, d, n, e, v, f, h, u, got)) -> Books(k, g, l, base, a0, b1, b2, w0, w1, w2, d, n, e, 6n, f, 0n, u, got):
  (pool, dn) = h0
  ((%Equal.sym(Nat, Nat.add(b1, b2), Nat.add(a1, a2), sum) : Po.Pool(k, g, Nat.add(n, l), mode(a0, b1, b2), Nat.add(Nat.mul(40n, Nat.add(a0, _)), sum3(w0, w1, w2)), d, e, 6n, u, f, 0n);
    Po.draws(k, g, Nat.add(n, l), mode(a0, a1, a2), rest(a0, a1, a2, w0, w1, w2), d, e, v, mode(a0, b1, b2), u, f, h, u3, drawn(Nat.is_lt(a0, 10n), Nat.is_lt(a1, 10n), Nat.is_lt(a2, 10n), Nat.is_lt(b1, 10n), Nat.is_lt(b2, 10n), a0, a1, a2, w0, w1, w2, b1, b2, sum, ev, brims(a0, a1, a2, w0, w1, w2), {==}, {==}), pool)), dn)
