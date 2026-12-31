import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T

# Two plastanium compressors that share one belt out: neither holds more than three
# plastanium, without the machine. Written by explore/plast/proof/pre.py from held.src.
#
# m, q: plastanium the compressors hold. c: steps until the belt has room for the next,
# once its turn of this tick is over. j: ticks until one in which the compressors hand
# out what they hold (0: this one). ready: the belt has room now, and what is held goes
# in that tick. z: ticks after which all that is held is out: each takes 17 at most, 12
# until the belt has room again and 5 to the next handing out.
# wa, wb: ticks until the craft can end, at least (59 after one ended).
# f0, f1, f: 1 if the compressors and the belt still have their turn in this tick, else 0.


# What a compressor still holds in a tick of handing out: it has its turn yet.
def Turn(m: Nat, +f0: Nat) -> Data:
  match m:
    case 0n:
      Unit
    case 1n+x:
      T.Le(1n, f0)

def Due(j: Nat, +m: Nat, +f0: Nat, +q: Nat, +f1: Nat) -> Data:
  match j:
    case 0n:
      M.Both(Turn(m, f0), Turn(q, f1))
    case 1n+i:
      Unit

# h: both together.
def Held(h: Nat, ready: Bool, +c: Nat, +z: Nat, +j: Nat, +m: Nat, +f0: Nat, +q: Nat, +f1: Nat) -> Data:
  match h ready:
    case 0n ready:
      T.Le(c, Nat.add(z, 12n))
    case 1n++g False{}:
      T.Le(Nat.add(Nat.mul(17n, g), Nat.add(c, 5n)), z)
    case 1n++g True{}:
      M.Both({c == 0n : Nat}, M.Both(T.Le(Nat.add(Nat.mul(17n, g), j), z), Due(j, m, f0, q, f1)))

def Slack(+z: Nat, +wa: Nat, +wb: Nat, +f0: Nat, +f1: Nat) -> Data:
  T.Le(Nat.add(Nat.mul(10n, z), Nat.mul(3n, Nat.add(f0, f1))), Nat.add(Nat.mul(3n, Nat.add(wa, wb)), 6n))

# y: the last one's steps to the end of the belt, at most. With 17 there is room behind it.
def late(ready: Bool, +f: Nat) -> Nat:
  match ready:
    case True{}:
      0n
    case False{}:
      f

def Behind(+ready: Bool, +c: Nat, +f: Nat, +y: Nat) -> Data:
  T.Le(y, Nat.add(17n, Nat.add(c, late(ready, f))))

# ---- The two change places ----

def due_swap(j: Nat, +m: Nat, +f0: Nat, +q: Nat, +f1: Nat, h: Due(j, m, f0, q, f1)) -> Due(j, q, f1, m, f0):
  match j:
    case 0n:
      (a, b) = h
      (b, a)
    case 1n+i:
      Unit{}

def held_same(h: Nat, ready: Bool, +c: Nat, +z: Nat, +j: Nat, +m: Nat, +f0: Nat, +q: Nat, +f1: Nat, x: Held(h, ready, c, z, j, m, f0, q, f1)) -> Held(h, ready, c, z, j, q, f1, m, f0):
  match h ready:
    case 0n ready:
      x
    case 1n++g False{}:
      x
    case 1n++g True{}:
      (a, (b, d)) = x
      (a, (b, due_swap(j, m, f0, q, f1, d)))

def held_swap(+ready: Bool, +c: Nat, +z: Nat, +j: Nat, +m: Nat, +f0: Nat, +q: Nat, +f1: Nat, x: Held(Nat.add(m, q), ready, c, z, j, m, f0, q, f1)) -> Held(Nat.add(q, m), ready, c, z, j, q, f1, m, f0):
  %A.add_comm(m, q) : Held(_, ready, c, z, j, q, f1, m, f0)
  held_same(Nat.add(m, q), ready, c, z, j, m, f0, q, f1, x)

def slack_swap(+z: Nat, +wa: Nat, +wb: Nat, +f0: Nat, +f1: Nat, h: Slack(z, wa, wb, f0, f1)) -> Slack(z, wb, wa, f1, f0):
  T.lin(T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{3n, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.Times{3n, T.Plus{T.V{3n}, T.V{4n}}}, T.K{6n}}}, [T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{3n, T.Plus{T.V{2n}, T.V{1n}}}}, T.Plus{T.Times{3n, T.Plus{T.V{4n}, T.V{3n}}}, T.K{6n}}}], [z, f1, f0, wb, wa], (h, Unit{}), {==})

# ---- They hold three at most ----

def few_of(g: Nat, +z: Nat, +zs: T.Le(z, 36n), +h: T.Le(Nat.mul(17n, g), z)) -> T.Le(1n+g, 3n):
  match g:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n++x:
      Empty.absurd(T.Le(4n+x, 3n), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Times{17n, T.Plus{T.K{3n}, T.V{0n}}}, T.V{1n}}, T.Claim{T.V{1n}, T.K{36n}}], [x, z], (h, (zs, Unit{})), {==})))

def held_least(h: Nat, ready: Bool, +c: Nat, +z: Nat, +j: Nat, +m: Nat, +f0: Nat, +q: Nat, +f1: Nat, +zs: T.Le(z, 36n), x: Held(h, ready, c, z, j, m, f0, q, f1)) -> T.Le(h, 3n):
  match h ready:
    case 0n ready:
      {==}
    case 1n++g False{}:
      few_of(g, z, zs, T.lin(T.Claim{T.Times{17n, T.V{0n}}, T.V{1n}}, [T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.V{2n}, T.K{5n}}}, T.V{1n}}], [g, z, c], (x, Unit{}), {==}))
    case 1n++g True{}:
      (a, (b, d)) = x
      few_of(g, z, zs, T.lin(T.Claim{T.Times{17n, T.V{0n}}, T.V{1n}}, [T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.V{2n}}, T.V{1n}}], [g, z, j], (b, Unit{}), {==}))

def z_most(+z: Nat, or: {Nat.is_le(z, 36n) == True{} : Bool} | {Nat.is_lt(36n, z) == True{} : Bool}, +h: T.Le(Nat.mul(10n, z), 360n)) -> T.Le(z, 36n):
  match or:
    case Inl{e}:
      e
    case Inr{e}:
      Empty.absurd(T.Le(z, 36n), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Times{10n, T.V{0n}}, T.K{360n}}, T.Claim{T.Times{10n, T.K{37n}}, T.Times{10n, T.V{0n}}}], [z], (h, (A.mul_le_mul_l(10n, 37n, z, A.succ_le_of_lt(36n, z, e)), Unit{})), {==})))

def held_few(+m: Nat, +q: Nat, +ready: Bool, +c: Nat, +z: Nat, +j: Nat, +f0: Nat, +f1: Nat, +wa: Nat, +wb: Nat, +ha: T.Le(wa, 59n), +hb: T.Le(wb, 59n), +sl: Slack(z, wa, wb, f0, f1), x: Held(Nat.add(m, q), ready, c, z, j, m, f0, q, f1)) -> T.Le(m, 3n):
  A.le_trans(m, Nat.add(m, q), 3n, A.le_add_r(m, q),
    held_least(Nat.add(m, q), ready, c, z, j, m, f0, q, f1, z_most(z, A.le_or_gt(z, 36n), T.lin(T.Claim{T.Times{10n, T.V{0n}}, T.K{360n}}, [T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{3n, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.Times{3n, T.Plus{T.V{3n}, T.V{4n}}}, T.K{6n}}}, T.Claim{T.Times{3n, T.V{3n}}, T.Times{3n, T.K{59n}}}, T.Claim{T.Times{3n, T.V{4n}}, T.Times{3n, T.K{59n}}}], [z, f0, f1, wa, wb], (sl, (A.mul_le_mul_l(3n, wa, 59n, ha), (A.mul_le_mul_l(3n, wb, 59n, hb), Unit{}))), {==})), x))

# ---- A compressor's turn: its craft ----

# c after one more got onto the belt.
def lays(h: Nat, ready: Bool, +c: Nat, +z: Nat, +j: Nat, +m: Nat, +f0: Nat, +q: Nat, +f1: Nat, +g0: Nat, +g1: Nat, x: Held(h, ready, c, z, j, m, f0, q, f1)) -> Held(h, False{}, Nat.add(12n, c), Nat.add(17n, z), j, m, g0, q, g1):
  match h ready:
    case 0n ready:
      T.lin(T.Claim{T.Plus{T.K{12n}, T.V{0n}}, T.Plus{T.Plus{T.K{17n}, T.V{1n}}, T.K{12n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{12n}}}], [c, z], (x, Unit{}), {==})
    case 1n++g False{}:
      T.lin(T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.Plus{T.K{12n}, T.V{1n}}, T.K{5n}}}, T.Plus{T.K{17n}, T.V{2n}}}, [T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.V{1n}, T.K{5n}}}, T.V{2n}}], [g, c, z], (x, Unit{}), {==})
    case 1n++g True{}:
      (a, (b, d)) = x
      T.lin(T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.Plus{T.K{12n}, T.V{1n}}, T.K{5n}}}, T.Plus{T.K{17n}, T.V{2n}}}, [T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.V{3n}}, T.V{2n}}, T.Claim{T.V{1n}, T.K{0n}}], [g, c, z, j], (b, (A.le_of_eq(c, 0n, a), Unit{})), {==})

# There is no room for it: then it wasn't ready.
def keeps(h: Nat, +c: Nat, +z: Nat, +j: Nat, +m: Nat, +f0: Nat, +q: Nat, +f1: Nat, +m2: Nat, +g0: Nat, x: Held(h, False{}, c, z, j, m, f0, q, f1)) -> Held(1n+h, False{}, c, Nat.add(17n, z), j, m2, g0, q, f1):
  match h:
    case 0n:
      T.lin(T.Claim{T.Plus{T.Times{17n, T.K{0n}}, T.Plus{T.V{0n}, T.K{5n}}}, T.Plus{T.K{17n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{12n}}}], [c, z], (x, Unit{}), {==})
    case 1n++g:
      T.lin(T.Claim{T.Plus{T.Times{17n, T.Plus{T.K{1n}, T.V{0n}}}, T.Plus{T.V{1n}, T.K{5n}}}, T.Plus{T.K{17n}, T.V{2n}}}, [T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.V{1n}, T.K{5n}}}, T.V{2n}}], [g, c, z], (x, Unit{}), {==})

def slack_on(wa: Nat, +z: Nat, +wb: Nat, +f1: Nat, h: Slack(z, wa, wb, 1n, f1)) -> Slack(z, A.pred(wa), wb, 0n, f1):
  match wa:
    case 0n:
      T.lin(T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{3n, T.Plus{T.K{0n}, T.V{1n}}}}, T.Plus{T.Times{3n, T.Plus{T.K{0n}, T.V{2n}}}, T.K{6n}}}, [T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{3n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Plus{T.Times{3n, T.Plus{T.K{0n}, T.V{2n}}}, T.K{6n}}}], [z, f1, wb], (h, Unit{}), {==})
    case 1n++w:
      T.lin(T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{3n, T.Plus{T.K{0n}, T.V{1n}}}}, T.Plus{T.Times{3n, T.Plus{T.V{2n}, T.V{3n}}}, T.K{6n}}}, [T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{3n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Plus{T.Times{3n, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}}, T.K{6n}}}], [z, f1, w, wb], (h, Unit{}), {==})

def slack_rest(+wa: Nat, +z: Nat, +wb: Nat, +f1: Nat, h: Slack(z, wa, wb, 1n, f1)) -> Slack(z, wa, wb, 0n, f1):
  T.lin(T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{3n, T.Plus{T.K{0n}, T.V{1n}}}}, T.Plus{T.Times{3n, T.Plus{T.V{2n}, T.V{3n}}}, T.K{6n}}}, [T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{3n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Plus{T.Times{3n, T.Plus{T.V{2n}, T.V{3n}}}, T.K{6n}}}], [z, f1, wa, wb], (h, Unit{}), {==})

def slack_over(+z: Nat, +wb: Nat, +f1: Nat, h: Slack(z, 0n, wb, 1n, f1)) -> Slack(Nat.add(17n, z), 59n, wb, 0n, f1):
  T.lin(T.Claim{T.Plus{T.Times{10n, T.Plus{T.K{17n}, T.V{0n}}}, T.Times{3n, T.Plus{T.K{0n}, T.V{1n}}}}, T.Plus{T.Times{3n, T.Plus{T.K{59n}, T.V{2n}}}, T.K{6n}}}, [T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{3n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Plus{T.Times{3n, T.Plus{T.K{0n}, T.V{2n}}}, T.K{6n}}}], [z, f1, wb], (h, Unit{}), {==})

# ---- What it hands out ----

def hands(h: Nat, ready: Bool, +c: Nat, +z: Nat, +j: Nat, +m: Nat, +f0: Nat, +q: Nat, +f1: Nat, +m2: Nat, +g0: Nat, x: Held(1n+h, ready, c, z, j, m, f0, q, f1)) -> Held(h, False{}, Nat.add(12n, c), z, j, m2, g0, q, f1):
  match h ready:
    case 0n False{}:
      T.lin(T.Claim{T.Plus{T.K{12n}, T.V{0n}}, T.Plus{T.V{1n}, T.K{12n}}}, [T.Claim{T.Plus{T.Times{17n, T.K{0n}}, T.Plus{T.V{0n}, T.K{5n}}}, T.V{1n}}], [c, z], (x, Unit{}), {==})
    case 0n True{}:
      (a, (b, d)) = x
      T.lin(T.Claim{T.Plus{T.K{12n}, T.V{0n}}, T.Plus{T.V{1n}, T.K{12n}}}, [T.Claim{T.V{0n}, T.K{0n}}], [c, z], (A.le_of_eq(c, 0n, a), Unit{}), {==})
    case 1n++g False{}:
      T.lin(T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.Plus{T.K{12n}, T.V{1n}}, T.K{5n}}}, T.V{2n}}, [T.Claim{T.Plus{T.Times{17n, T.Plus{T.K{1n}, T.V{0n}}}, T.Plus{T.V{1n}, T.K{5n}}}, T.V{2n}}], [g, c, z], (x, Unit{}), {==})
    case 1n++g True{}:
      (a, (b, d)) = x
      T.lin(T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.Plus{T.K{12n}, T.V{1n}}, T.K{5n}}}, T.V{2n}}, [T.Claim{T.Plus{T.Times{17n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{3n}}, T.V{2n}}, T.Claim{T.V{1n}, T.K{0n}}], [g, c, z, j], (b, (A.le_of_eq(c, 0n, a), Unit{})), {==})

# It has nothing to hand out, or it isn't the tick for it, or the belt has no room.
def held_off(h: Nat, +c: Nat, +z: Nat, +j: Nat, +m: Nat, +f0: Nat, +q: Nat, +f1: Nat, +g0: Nat, x: Held(h, False{}, c, z, j, m, f0, q, f1)) -> Held(h, False{}, c, z, j, m, g0, q, f1):
  match h:
    case 0n:
      x
    case 1n++g:
      x

def due_bare(j: Nat, +f0: Nat, +q: Nat, +f1: Nat, +g0: Nat, h: Due(j, 0n, f0, q, f1)) -> Due(j, 0n, g0, q, f1):
  match j:
    case 0n:
      h
    case 1n+i:
      Unit{}

def held_bare(h: Nat, ready: Bool, +c: Nat, +z: Nat, +j: Nat, +f0: Nat, +q: Nat, +f1: Nat, +g0: Nat, x: Held(h, ready, c, z, j, 0n, f0, q, f1)) -> Held(h, ready, c, z, j, 0n, g0, q, f1):
  match h ready:
    case 0n ready:
      x
    case 1n++g False{}:
      x
    case 1n++g True{}:
      (a, (b, d)) = x
      (a, (b, due_bare(j, f0, q, f1, g0, d)))

def held_later(h: Nat, ready: Bool, +c: Nat, +z: Nat, +i: Nat, +m: Nat, +f0: Nat, +q: Nat, +f1: Nat, +g0: Nat, x: Held(h, ready, c, z, 1n+i, m, f0, q, f1)) -> Held(h, ready, c, z, 1n+i, m, g0, q, f1):
  match h ready:
    case 0n ready:
      x
    case 1n++g False{}:
      x
    case 1n++g True{}:
      (a, (b, d)) = x
      (a, (b, Unit{}))

# ---- The belt ----

def behind_step(y: Nat, ready: Bool, +c: Nat, +some: T.Le(1n, y), h: Behind(ready, c, 1n, y)) -> Behind(ready, c, 0n, A.pred(y)):
  match y ready:
    case 0n ready:
      Empty.absurd(Behind(ready, c, 0n, 0n), M.clash(some))
    case 1n++x True{}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{17n}, T.Plus{T.V{1n}, T.K{0n}}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{17n}, T.Plus{T.V{1n}, T.K{0n}}}}], [x, c], (h, Unit{}), {==})
    case 1n++x False{}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{17n}, T.Plus{T.V{1n}, T.K{0n}}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{17n}, T.Plus{T.V{1n}, T.K{1n}}}}], [x, c], (h, Unit{}), {==})

# One more at its start: 29 steps, or 12 after the one before it.
def behind_lay(ready: Bool, +c: Nat, +f: Nat, +g: Nat, +y: Nat, +w: Nat, +more: T.Le(f, g), or: T.Le(w, Nat.add(12n, y)) | T.Le(w, 29n), h: Behind(ready, c, f, y)) -> Behind(False{}, Nat.add(12n, c), g, w):
  match ready or:
    case True{} Inl{a}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{17n}, T.Plus{T.Plus{T.K{12n}, T.V{1n}}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{3n}}}, T.Claim{T.V{3n}, T.Plus{T.K{17n}, T.Plus{T.V{1n}, T.K{0n}}}}], [w, c, g, y], (a, (h, Unit{})), {==})
    case False{} Inl{a}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{17n}, T.Plus{T.Plus{T.K{12n}, T.V{1n}}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{3n}}}, T.Claim{T.V{3n}, T.Plus{T.K{17n}, T.Plus{T.V{1n}, T.V{4n}}}}, T.Claim{T.V{4n}, T.V{2n}}], [w, c, g, y, f], (a, (h, (more, Unit{}))), {==})
    case ready Inr{a}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{17n}, T.Plus{T.Plus{T.K{12n}, T.V{1n}}, T.V{2n}}}}, [T.Claim{T.V{0n}, T.K{29n}}], [w, c, g], (a, Unit{}), {==})

# ---- A new tick ----

def after(j: Nat) -> Nat:
  match j:
    case 0n:
      4n
    case 1n+i:
      i

# The belt has its turn again, if there is anything on it.
def Dawned(+h: Nat, +c: Nat, +z: Nat, +j: Nat, +m: Nat, +q: Nat) -> Type:
  &r2:Bool -> &c2:Nat -> M.Both(Held(h, r2, c2, A.pred(z), after(j), m, 1n, q, 1n), T.Le(c, Nat.add(c2, late(r2, 1n))))

def after_four(j: Nat, +h: T.Le(j, 4n)) -> T.Le(after(j), 4n):
  match j:
    case 0n:
      {==}
    case 1n++i:
      A.le_trans(i, 1n+i, 4n, A.le_succ(i), h)

def turn_due(m: Nat) -> Turn(m, 1n):
  match m:
    case 0n:
      Unit{}
    case 1n+x:
      {==}

def turns_due(j: Nat, +m: Nat, +q: Nat) -> Due(j, m, 1n, q, 1n):
  match j:
    case 0n:
      (turn_due(m), turn_due(q))
    case 1n+i:
      Unit{}

def none_due(m: Nat, q: Nat, +g: Nat, +e: {Nat.add(m, q) == 1n+g : Nat}, a: Turn(m, 0n), b: Turn(q, 0n)) -> Empty:
  match m q:
    case 0n 0n:
      A.zero_succ(g, e)
    case 0n 1n+x:
      M.clash(b)
    case 1n+x q:
      M.clash(a)

def rise(+j: Nat, +g: Nat, +z: Nat, +j4: T.Le(j, 4n), +x: T.Le(Nat.add(Nat.mul(17n, g), Nat.add(0n, 5n)), Nat.add(1n, z))) -> T.Le(Nat.add(Nat.mul(17n, g), after(j)), z):
  T.lin(T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.K{0n}, T.K{5n}}}, T.Plus{T.K{1n}, T.V{2n}}}, T.Claim{T.V{1n}, T.K{4n}}], [g, after(j), z], (x, (after_four(j, j4), Unit{})), {==})

def dawn(h: Nat, ready: Bool, c: Nat, z: Nat, j: Nat, +m: Nat, +q: Nat, +e: {Nat.add(m, q) == h : Nat}, +j4: T.Le(j, 4n), x: Held(h, ready, c, z, j, m, 0n, q, 0n)) -> Dawned(h, c, z, j, m, q):
  match h ready c z j:
    case 0n ready 0n +z +j:
      (False{}, (0n, (A.zero_le(Nat.add(A.pred(z), 12n)), {==})))
    case 0n ready 1n++c 0n +j:
      (False{}, (c, (T.lin(T.Claim{T.V{0n}, T.Plus{T.K{0n}, T.K{12n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.K{0n}, T.K{12n}}}], [c], (x, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{0n}, T.K{1n}}}, [], [c], Unit{}, {==}))))
    case 0n ready 1n++c 1n++z +j:
      (False{}, (c, (T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{12n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.K{12n}}}], [c, z], (x, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{0n}, T.K{1n}}}, [], [c], Unit{}, {==}))))
    case 1n++g False{} +c 0n +j:
      Empty.absurd(Dawned(1n+g, c, 0n, j, m, q), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.V{1n}, T.K{5n}}}, T.K{0n}}], [g, c], (x, Unit{}), {==})))
    case 1n++g False{} 0n 1n++z +j:
      (True{}, (0n, (({==}, (rise(j, g, z, j4, x), turns_due(after(j), m, q))), {==})))
    case 1n++g False{} 1n++c 1n++z +j:
      (False{}, (c, (T.lin(T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.V{1n}, T.K{5n}}}, T.V{2n}}, [T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.K{5n}}}, T.Plus{T.K{1n}, T.V{2n}}}], [g, c, z], (x, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{0n}, T.K{1n}}}, [], [c], Unit{}, {==}))))
    case 1n++g True{} +c +z 0n:
      (a, (b, (d0, d1))) = x
      Empty.absurd(Dawned(1n+g, c, z, 0n, m, q), none_due(m, q, g, e, d0, d1))
    case 1n++g True{} +c 0n 1n++i:
      (a, (b, d)) = x
      Empty.absurd(Dawned(1n+g, c, 0n, 1n+i, m, q), M.clash(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.K{1n}, T.V{1n}}}, T.K{0n}}], [g, i], (b, Unit{}), {==})))
    case 1n++g True{} +c 1n++z 1n++i:
      (a, (b, d)) = x
      (True{}, (0n, (({==}, (T.lin(T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.V{1n}}, T.V{2n}}, [T.Claim{T.Plus{T.Times{17n, T.V{0n}}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{1n}, T.V{2n}}}], [g, i, z], (b, Unit{}), {==}), turns_due(i, m, q))), A.le_of_eq(c, 0n, a))))

def slack_dawn(z: Nat, +wa: Nat, +wb: Nat, h: Slack(z, wa, wb, 0n, 0n)) -> Slack(A.pred(z), wa, wb, 1n, 1n):
  match z:
    case 0n:
      T.lin(T.Claim{T.Plus{T.Times{10n, T.K{0n}}, T.Times{3n, T.Plus{T.K{1n}, T.K{1n}}}}, T.Plus{T.Times{3n, T.Plus{T.V{0n}, T.V{1n}}}, T.K{6n}}}, [], [wa, wb], Unit{}, {==})
    case 1n++x:
      T.lin(T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.Times{3n, T.Plus{T.K{1n}, T.K{1n}}}}, T.Plus{T.Times{3n, T.Plus{T.V{1n}, T.V{2n}}}, T.K{6n}}}, [T.Claim{T.Plus{T.Times{10n, T.Plus{T.K{1n}, T.V{0n}}}, T.Times{3n, T.Plus{T.K{0n}, T.K{0n}}}}, T.Plus{T.Times{3n, T.Plus{T.V{1n}, T.V{2n}}}, T.K{6n}}}], [x, wa, wb], (h, Unit{}), {==})
