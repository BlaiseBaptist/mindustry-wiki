import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./PressClock.bend as Ck
import ./Timing.bend as T

# The clock of a crucible from below: PressClock.bend says that a craft that has just
# begun isn't over for 40 ticks, this says it for 80. Both timings.
# Written by explore/multi/gen_duo_clock.py.

# The most progress when at least so many ticks more don't end the craft.
def brims(t: M.Timing) -> +List<U32>:
  match t:
    case M.Float{}:
      [966368832, 954438336, 942507840, 930577344, 918646848, 906716352, 894785856, 882855360, 870924864, 858994368, 847063872, 835133376,
    823202880, 811272384, 799341888, 787411392, 775480896, 763550400, 751619904, 739689408, 727758912, 715828416, 703897920, 691967424,
    680036928, 668106432, 656175936, 644245440, 632314944, 620384448, 608453952, 596523456, 584592960, 572662464, 560731968, 548801472,
    536870976, 524940480, 513010016, 501079552, 489149088, 477218624, 465288160, 453357696, 441427232, 429496768, 417566304, 405635840,
    393705376, 381774912, 369844448, 357913984, 345983520, 334053056, 322122592, 310192128, 298261664, 286331200, 274400736, 262470256,
    250539792, 238609328, 226678864, 214748400, 202817936, 190887472, 178957008, 167026544, 155096080, 143165616, 131235144, 119304680,
    107374216, 95443752, 83513288, 71582824, 59652356, 47721892, 35791428, 23860962, 11930496]
    case M.Nominal{}:
      [81, 80, 79, 78, 77, 76, 75, 74, 73, 72, 71, 70,
    69, 68, 67, 66, 65, 64, 63, 62, 61, 60, 59, 58,
    57, 56, 55, 54, 53, 52, 51, 50, 49, 48, 47, 46,
    45, 44, 43, 42, 41, 40, 39, 38, 37, 36, 35, 34,
    33, 32, 31, 30, 29, 28, 27, 26, 25, 24, 23, 22,
    21, 20, 19, 18, 17, 16, 15, 14, 13, 12, 11, 10,
    9, 8, 7, 6, 5, 4, 3, 2, 1]

def stays_ok(t: M.Timing) -> M.Yes(Ck.stays(brims(t), Ck.gain(t), Ck.full(t))):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def long(t: M.Timing) -> T.Le(80n, Ck.size(brims(t))):
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

def fresh_is(t: M.Timing) -> {Ck.brim(t, 40n) == Ck.at(brims(t), 80n) : U32}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

# The next r working ticks don't end the craft.
def Rest(+t: M.Timing, r: Nat, +p: U32) -> Data:
  match r:
    case 0n:
      Unit
    case 1n++j:
      M.Both(T.Below(p, Ck.at(brims(t), 1n+j)), T.Le(1n+j, 80n))

def step(+t: M.Timing, +j: Nat, +p: U32, +low: T.Under(p, Ck.full(t)), +fit: T.Le(1n+j, 80n), +h: T.Below(p, Ck.at(brims(t), 1n+j))) -> M.Both(T.Below(Ck.stepped(t, p), Ck.at(brims(t), j)), T.Under(Ck.stepped(t, p), Ck.full(t))):
  Ck.off(brims(t), j, Ck.gain(t), Ck.full(t), p, stays_ok(t), Ck.gain_short(t), Ck.sum_in(t, p, low), A.le_trans(1n+j, 80n, Ck.size(brims(t)), fit, long(t)), h)

# A working tick that doesn't end the craft.
def rest_on(+t: M.Timing, r: Nat, +p: U32, +low: T.Under(p, Ck.full(t)), h: Rest(t, r, p)) -> Rest(t, A.pred(r), Ck.cut(Ck.stepped(t, p))):
  match r:
    case 0n:
      Unit{}
    case 1n:
      Unit{}
    case 2n++j:
      (+b, +fit) = h
      (T.below_trans(Ck.cut(Ck.stepped(t, p)), Ck.stepped(t, p), Ck.at(brims(t), 1n+j), Ck.cut_le(Ck.stepped(t, p)), T.first(T.Below(Ck.stepped(t, p), Ck.at(brims(t), 1n+j)), T.Under(Ck.stepped(t, p), Ck.full(t)), step(t, 1n+j, p, low, fit, b))),
        A.le_trans(1n+j, 2n+j, 80n, A.le_succ(1n+j), fit))

# A craft ends only when nothing is left.
def rest_none(+t: M.Timing, r: Nat, +p: U32, +low: T.Under(p, Ck.full(t)), +e: M.No(U32.is_lt(Ck.stepped(t, p), Ck.full(t))), h: Rest(t, r, p)) -> {r == 0n : Nat}:
  match r:
    case 0n:
      {==}
    case 1n++j:
      (+b, +fit) = h
      Empty.absurd({1n+j == 0n : Nat}, A.true_false(Equal.trans(Bool, True{}, U32.is_lt(Ck.stepped(t, p), Ck.full(t)), False{}, Equal.sym(Bool, U32.is_lt(Ck.stepped(t, p), Ck.full(t)), True{}, T.second(T.Below(Ck.stepped(t, p), Ck.at(brims(t), j)), T.Under(Ck.stepped(t, p), Ck.full(t)), step(t, j, p, low, fit, b))), e)))

# And then there are 80 again.
def rest_new(+t: M.Timing, +p: U32, +low: T.Under(p, Ck.full(t)), +e: M.No(U32.is_lt(Ck.stepped(t, p), Ck.full(t)))) -> Rest(t, 80n, Ck.cut((Ck.stepped(t, p) - Ck.full(t) : U32))):
  +x = {(Ck.stepped(t, p) - Ck.full(t) : U32) : U32}
  ((%fresh_is(t) : T.Below(Ck.cut(x), _); T.below_trans(Ck.cut(x), x, Ck.brim(t, 40n), Ck.cut_le(x), Ck.wrapped(t, p, low, e))), {==})

def rest_most(+t: M.Timing, r: Nat, +p: U32, h: Rest(t, r, p)) -> T.Le(r, 80n):
  match r:
    case 0n:
      {==}
    case 1n++j:
      (b, fit) = h
      fit
