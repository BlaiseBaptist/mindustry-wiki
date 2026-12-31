import Base
import ./Arith.bend as A
import ./GenLaw.bend as GL
import ./Machine.bend as M
import ./PressClock.bend as C
import ./PressRound.bend as Rd
import ./Timing.bend as T

# FluidPodClock with a longer pause after a craft, for two makers at one belt.
# The clocks of the makers that take no item: the coal centrifuge and the
# cultivator, N under Nominal timing, F in the game's 32-bit floats. The cultivator
# now and then takes a tick longer than its 100 for a craft in floats, so there its
# ticks of work are counted. As FluidClock; written by explore/fluids/proof/twin.py.
#
# mark(z, c): the least progress when at most c ticks are left.
# brim(z, j): the most progress when at least j ticks more don't end the craft.

type Pod is Data:
  CoalN{}
  CoalF{}
  SporeN{}
  SporeF{}

# After a craft this many ticks go by before the next can end: two items are off the belt by then.
def soon() -> Nat:
  25n

# The game keeps progress below a whole craft of this size.
def whole() -> U32:
  536870912

def by_tick(z: Pod) -> Bool:
  match z:
    case CoalN{}:
      False{}
    case CoalF{}:
      False{}
    case SporeN{}:
      False{}
    case SporeF{}:
      True{}

def gain(z: Pod) -> U32:
  match z:
    case CoalN{}:
      1
    case CoalF{}:
      17895698
    case SporeN{}:
      1
    case SporeF{}:
      5368709

def full(z: Pod) -> U32:
  match z:
    case CoalN{}:
      30
    case CoalF{}:
      536870912
    case SporeN{}:
      100
    case SporeF{}:
      536870912

# craftTime.
def span(z: Pod) -> Nat:
  match z:
    case CoalN{}:
      30n
    case CoalF{}:
      30n
    case SporeN{}:
      100n
    case SporeF{}:
      100n

def marks(z: Pod) -> +List<U32>:
  match z:
    case CoalN{}:
      [30, 29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19,
    18, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7,
    6, 5, 4, 3, 2, 1, 0]
    case CoalF{}:
      [536871104, 518975424, 501079712, 483184000, 465288288, 447392576, 429496864, 411601152, 393705440, 375809728, 357914016, 340018304,
    322122592, 304226880, 286331168, 268435456, 250539760, 232644064, 214748368, 196852672, 178956976, 161061280, 143165584, 125269880,
    107374184, 89478488, 71582792, 53687092, 35791396, 17895698, 0]
    case SporeN{}:
      [100, 99, 98, 97, 96, 95, 94, 93, 92, 91, 90, 89,
    88, 87, 86, 85, 84, 83, 82, 81, 80, 79, 78, 77,
    76, 75, 74, 73, 72, 71, 70, 69, 68, 67, 66, 65,
    64, 63, 62, 61, 60, 59, 58, 57, 56, 55, 54, 53,
    52, 51, 50, 49, 48, 47, 46, 45, 44, 43, 42, 41,
    40, 39, 38, 37, 36, 35, 34, 33, 32, 31, 30, 29,
    28, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18, 17,
    16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5,
    4, 3, 2, 1, 0]
    case SporeF{}:
      [0]

def brims(z: Pod) -> +List<U32>:
  match z:
    case CoalN{}:
      [26, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15,
    14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3,
    2, 1]
    case CoalF{}:
      [465288288, 447392576, 429496864, 411601152, 393705440, 375809728, 357914016, 340018304, 322122592, 304226880, 286331168, 268435456,
    250539760, 232644064, 214748368, 196852672, 178956976, 161061280, 143165584, 125269880, 107374184, 89478488, 71582792, 53687096,
    35791396, 17895698]
    case SporeN{}:
      [26, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15,
    14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3,
    2, 1]
    case SporeF{}:
      [139586464, 134217760, 128849048, 123480336, 118111624, 112742912, 107374200, 102005488, 96636776, 91268064, 85899352, 80530640,
    75161928, 69793216, 64424504, 59055796, 53687088, 48318380, 42949672, 37580964, 32212256, 26843546, 21474836, 16106127,
    10737418, 5368709]

def mark(+z: Pod, +c: Nat) -> U32:
  C.at(marks(z), c)

def brim(+z: Pod, +j: Nat) -> U32:
  C.at(brims(z), j)

def stepped(+z: Pod, +p: U32) -> U32:
  M.rounded((p + gain(z) : U32))

def cut(+x: U32) -> U32:
  M.lower(x, whole())

def climbs_ok(z: Pod) -> M.Yes(C.climbs(marks(z), gain(z))):
  match z:
    case CoalN{}:
      {==}
    case CoalF{}:
      {==}
    case SporeN{}:
      {==}
    case SporeF{}:
      {==}

def stays_ok(z: Pod) -> M.Yes(C.stays(brims(z), gain(z), full(z))):
  match z:
    case CoalN{}:
      {==}
    case CoalF{}:
      {==}
    case SporeN{}:
      {==}
    case SporeF{}:
      {==}

def gain_short(z: Pod) -> M.No(T.tall32(gain(z))):
  match z:
    case CoalN{}:
      {==}
    case CoalF{}:
      {==}
    case SporeN{}:
      {==}
    case SporeF{}:
      {==}

def last_short(z: Pod) -> M.No(T.tall32((full(z) - 1 : U32))):
  match z:
    case CoalN{}:
      {==}
    case CoalF{}:
      {==}
    case SporeN{}:
      {==}
    case SporeF{}:
      {==}

def last_top(z: Pod) -> T.Under(((full(z) - 1 : U32) + gain(z) : U32), 2147483648):
  match z:
    case CoalN{}:
      {==}
    case CoalF{}:
      {==}
    case SporeN{}:
      {==}
    case SporeF{}:
      {==}

def brims_fit(z: Pod) -> T.Le(1n+soon(), C.size(brims(z))):
  match z:
    case CoalN{}:
      {==}
    case CoalF{}:
      {==}
    case SporeN{}:
      {==}
    case SporeF{}:
      {==}

def wrap_top(z: Pod) -> M.Yes(Rd.keeps(((full(z) - 1 : U32) + gain(z) : U32), (brim(z, soon()) + full(z) : U32))):
  match z:
    case CoalN{}:
      {==}
    case CoalF{}:
      {==}
    case SporeN{}:
      {==}
    case SporeF{}:
      {==}

def full_short(z: Pod) -> M.No(T.tall32(full(z))):
  match z:
    case CoalN{}:
      {==}
    case CoalF{}:
      {==}
    case SporeN{}:
      {==}
    case SporeF{}:
      {==}

def fresh_short(z: Pod) -> M.No(T.tall32(brim(z, soon()))):
  match z:
    case CoalN{}:
      {==}
    case CoalF{}:
      {==}
    case SporeN{}:
      {==}
    case SporeF{}:
      {==}

def fresh_low(z: Pod) -> T.Under(brim(z, soon()), full(z)):
  match z:
    case CoalN{}:
      {==}
    case CoalF{}:
      {==}
    case SporeN{}:
      {==}
    case SporeF{}:
      {==}

def full_whole(z: Pod) -> T.Below(full(z), whole()):
  match z:
    case CoalN{}:
      {==}
    case CoalF{}:
      {==}
    case SporeN{}:
      {==}
    case SporeF{}:
      {==}

def last_in(+z: Pod, +p: U32, +low: T.Under(p, full(z))) -> T.Below(p, (full(z) - 1 : U32)):
  T.lt_down(p, full(z), low)

def last_sum(+z: Pod, +p: U32, +low: T.Under(p, full(z))) -> T.Below((p + gain(z) : U32), ((full(z) - 1 : U32) + gain(z) : U32)):
  T.shift_le(p, (full(z) - 1 : U32), gain(z), last_short(z), gain_short(z), last_in(z, p, low))

def sum_in(+z: Pod, +p: U32, +low: T.Under(p, full(z))) -> T.Under((p + gain(z) : U32), 2147483648):
  T.lt_of((p + gain(z) : U32), ((full(z) - 1 : U32) + gain(z) : U32), 2147483648, last_sum(z, p, low), last_top(z))

# A working tick takes one off the most that is left.
def nearer(+z: Pod, +c: Nat, +p: U32, +low: T.Under(p, full(z)), +h: T.Below(mark(z, 1n+c), p)) -> T.Below(mark(z, c), stepped(z, p)):
  C.on(marks(z), c, gain(z), p, climbs_ok(z), T.small(p, (full(z) - 1 : U32), last_in(z, p, low), last_short(z)), gain_short(z), sum_in(z, p, low), h)

# A craft that has j + 1 ticks to go before it can end doesn't end in this one.
def later(+z: Pod, +j: Nat, +p: U32, +low: T.Under(p, full(z)), +fit: T.Le(1n+j, soon()), +h: T.Below(p, brim(z, 1n+j))) -> M.Both(T.Below(stepped(z, p), brim(z, j)), T.Under(stepped(z, p), full(z))):
  C.off(brims(z), j, gain(z), full(z), p, stays_ok(z), gain_short(z), sum_in(z, p, low), A.le_trans(1n+j, soon(), C.size(brims(z)), fit, A.le_trans(soon(), 1n+soon(), C.size(brims(z)), A.le_succ(soon()), brims_fit(z))), h)

# What is left over when a craft ends.
def wrapped(+z: Pod, +p: U32, +low: T.Under(p, full(z)), +e: M.No(U32.is_lt(stepped(z, p), full(z)))) -> T.Below((stepped(z, p) - full(z) : U32), brim(z, soon())):
  T.drop_le(stepped(z, p), full(z), brim(z, soon()), fresh_short(z), full_short(z),
    Rd.rounded_upto((p + gain(z) : U32), ((full(z) - 1 : U32) + gain(z) : U32), (brim(z, soon()) + full(z) : U32), last_sum(z, p, low), sum_in(z, p, low), wrap_top(z)), e)

def cut_le(+x: U32) -> T.Below(cut(x), x):
  T.lower_le(x, whole(), U32.is_lt(whole(), x), {==})

def cut_ge(+m: U32, +x: U32, +a: T.Below(m, whole()), +c: T.Below(m, x)) -> T.Below(m, cut(x)):
  C.pick_low(U32.is_lt(whole(), x), x, whole(), m, a, c)

# ---- What is known of a craft ----

# j more working ticks don't end it.
def Calm(+z: Pod, j: Nat, +p: U32) -> Data:
  match j:
    case 0n:
      Unit
    case 1n++i:
      M.Both(T.Below(p, brim(z, 1n+i)), T.Le(1n+i, soon()))

# left: the most ticks it still takes. Nothing where ticks are counted.
def Left(t: Bool, +z: Pod, +left: Nat, +p: U32) -> Data:
  match t:
    case False{}:
      M.Both(T.Le(1n, left), T.Below(mark(z, left), p))
    case True{}:
      Unit

def Wound(+z: Pod, +left: Nat, +j: Nat, +p: U32) -> Data:
  M.Both(T.Under(p, full(z)), M.Both(Calm(z, j, p), Left(by_tick(z), z, left, p)))

def not_under(+x: U32, +w: U32, +le: T.Below(w, x), b: Bool, +e: {U32.is_lt(x, w) == b : Bool}) -> M.No(b):
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd(M.No(True{}), T.apart(T.val(w), T.val(x), T.lt_val(x, w, e), T.le_val(w, x, le)))

# With one tick left the craft ends in it.
def ends_full(z: Pod, +m: {by_tick(z) == False{} : Bool}) -> T.Below(full(z), mark(z, 0n)):
  match z:
    case CoalN{}:
      {==}
    case CoalF{}:
      {==}
    case SporeN{}:
      {==}
    case SporeF{}:
      Empty.absurd(T.Below(full(SporeF{}), mark(SporeF{}, 0n)), A.true_false(m))

def still_left(c: Nat, +z: Pod, +m: {by_tick(z) == False{} : Bool}, +p: U32, +low: T.Under(p, full(z)), +h: T.Below(mark(z, 1n+c), p), +e: M.Yes(U32.is_lt(stepped(z, p), full(z)))) -> T.Le(1n, c):
  match c:
    case 0n:
      Empty.absurd(T.Le(1n, 0n), M.clash(Equal.trans(Bool, False{}, U32.is_lt(stepped(z, p), full(z)), True{},
        Equal.sym(Bool, U32.is_lt(stepped(z, p), full(z)), False{}, not_under(stepped(z, p), full(z), T.below_trans(full(z), mark(z, 0n), stepped(z, p), ends_full(z, m), nearer(z, 0n, p, low, h)), U32.is_lt(stepped(z, p), full(z)), {==})), e)))
    case 1n+k:
      A.zero_le(k)

def calmer(+z: Pod, j: Nat, +p: U32, +low: T.Under(p, full(z)), h: Calm(z, j, p)) -> Calm(z, A.pred(j), cut(stepped(z, p))):
  match j:
    case 0n:
      Unit{}
    case 1n:
      Unit{}
    case 2n++i:
      (+b, +fit) = h
      +n = {later(z, 1n+i, p, low, fit, b) : M.Both(T.Below(stepped(z, p), brim(z, 1n+i)), T.Under(stepped(z, p), full(z)))}
      (T.below_trans(cut(stepped(z, p)), stepped(z, p), brim(z, 1n+i), cut_le(stepped(z, p)), T.first(T.Below(stepped(z, p), brim(z, 1n+i)), T.Under(stepped(z, p), full(z)), n)),
        A.le_trans(1n+i, 2n+i, soon(), A.le_succ(1n+i), fit))

def left_on(t: Bool, left: Nat, +z: Pod, +m: {by_tick(z) == t : Bool}, +p: U32, +low: T.Under(p, full(z)), +e: M.Yes(U32.is_lt(stepped(z, p), full(z))), h: Left(t, z, left, p)) ->
    Left(t, z, A.pred(left), cut(stepped(z, p))):
  match t left:
    case False{} 0n:
      (o, b) = h
      Empty.absurd(Left(False{}, z, 0n, cut(stepped(z, p))), M.clash(o))
    case False{} 1n++c:
      (o, +b) = h
      +n = {nearer(z, c, p, low, b) : T.Below(mark(z, c), stepped(z, p))}
      (still_left(c, z, m, p, low, b, e), cut_ge(mark(z, c), stepped(z, p), T.below_trans(mark(z, c), stepped(z, p), whole(), n, T.below_trans(stepped(z, p), full(z), whole(), T.lt_le(stepped(z, p), full(z), e), full_whole(z))), n))
    case True{} +left:
      Unit{}

law wound_on:
  for +z: Pod
  for +left: Nat
  for +j: Nat
  for +p: U32
  for +w: Wound(z, left, j, p)
  for +e: M.Yes(U32.is_lt(stepped(z, p), full(z)))
  Wound(z, A.pred(left), A.pred(j), cut(stepped(z, p)))

def wound_on(z, left, j, p, w, e):
  (+low, (+calm, h)) = w
  (T.lt_of(cut(stepped(z, p)), stepped(z, p), full(z), cut_le(stepped(z, p)), e), (calmer(z, j, p, low, calm), left_on(by_tick(z), left, z, {==}, p, low, e, h)))

def calm_ends(+z: Pod, j: Nat, +p: U32, +low: T.Under(p, full(z)), +e: M.No(U32.is_lt(stepped(z, p), full(z))), h: Calm(z, j, p)) -> {j == 0n : Nat}:
  match j:
    case 0n:
      {==}
    case 1n++i:
      (b, fit) = h
      Empty.absurd({1n+i == 0n : Nat}, A.true_false(Equal.trans(Bool, True{}, U32.is_lt(stepped(z, p), full(z)), False{},
        Equal.sym(Bool, U32.is_lt(stepped(z, p), full(z)), True{}, T.second(T.Below(stepped(z, p), brim(z, i)), T.Under(stepped(z, p), full(z)), later(z, i, p, low, fit, b))), e)))

def fresh_in(+z: Pod, +p: U32, +low: T.Under(p, full(z)), +e: M.No(U32.is_lt(stepped(z, p), full(z)))) -> T.Below(cut((stepped(z, p) - full(z) : U32)), brim(z, soon())):
  T.below_trans(cut((stepped(z, p) - full(z) : U32)), (stepped(z, p) - full(z) : U32), brim(z, soon()), cut_le((stepped(z, p) - full(z) : U32)), wrapped(z, p, low, e))

def begun(z: Pod, +x: U32) -> Left(by_tick(z), z, span(z), x):
  match z:
    case CoalN{}:
      ({==}, C.zero_least(x))
    case CoalF{}:
      ({==}, C.zero_least(x))
    case SporeN{}:
      ({==}, C.zero_least(x))
    case SporeF{}:
      Unit{}

# A tick that ends a craft: it was not known to go on, and a new one begins.
law wound_over:
  for +z: Pod
  for +left: Nat
  for +j: Nat
  for +p: U32
  for +w: Wound(z, left, j, p)
  for +e: M.No(U32.is_lt(stepped(z, p), full(z)))
  M.Both({j == 0n : Nat}, Wound(z, span(z), soon(), cut((stepped(z, p) - full(z) : U32))))

def wound_over(z, left, j, p, w, e):
  (+low, (+calm, h)) = w
  +b = {fresh_in(z, p, low, e) : T.Below(cut((stepped(z, p) - full(z) : U32)), brim(z, soon()))}
  (calm_ends(z, j, p, low, e, calm), (T.lt_of(cut((stepped(z, p) - full(z) : U32)), brim(z, soon()), full(z), b, fresh_low(z)), ((b, {==}), begun(z, cut((stepped(z, p) - full(z) : U32))))))

# The start: nothing done yet.
def wound_start(z: Pod) -> Wound(z, span(z), soon(), 0):
  match z:
    case CoalN{}:
      ({==}, (({==}, {==}), ({==}, {==})))
    case CoalF{}:
      ({==}, (({==}, {==}), ({==}, {==})))
    case SporeN{}:
      ({==}, (({==}, {==}), ({==}, {==})))
    case SporeF{}:
      ({==}, (({==}, {==}), Unit{}))
