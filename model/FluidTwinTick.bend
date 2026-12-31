import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FluidTwinClock.bend as C
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PressClock.bend as K
import ./Timing.bend as T

# One tick of the print with two makers that take no item (coal centrifuges,
# cultivators) on both sides of a conveyor that takes their items out. They start
# together, so they are always at the same point of their craft and give their items
# in the same tick. The belt takes both at once; the first leaves after 14 ticks, the
# second after 25, and no craft ends within 25 of the one before.
# Written by explore/fluids/proof/twin.py and pre.py; as FluidPodTick.

def name(z: C.Pod) -> Nat:
  match z:
    case C.CoalN{}:
      16n
    case C.CoalF{}:
      16n
    case C.SporeN{}:
      18n
    case C.SporeF{}:
      18n

def cost(z: C.Pod) -> Nat:
  match z:
    case C.CoalN{}:
      90n
    case C.CoalF{}:
      90n
    case C.SporeN{}:
      60n
    case C.SporeF{}:
      60n

# The gain in floats, whatever the timing.
def pace(z: C.Pod) -> U32:
  match z:
    case C.CoalN{}:
      17895698
    case C.CoalF{}:
      17895698
    case C.SporeN{}:
      5368709
    case C.SporeF{}:
      5368709

def maker(+z: C.Pod) -> G.Maker:
  G.Maker{name(z), 2n, cost(z), True{}, C.span(z), pace(z), C.whole(), 10n, 3n, [0n], 0n, 1n}

def near_a() -> +List<B.Way>:
  [B.Way{2n, Game.East{}}]

def near_b() -> +List<B.Way>:
  [B.Way{2n, Game.West{}}]

def parts(+z: C.Pod) -> +List<G.Part>:
  [G.Oven{True{}, True{}, C.gain(z), C.full(z), near_a()}, G.Oven{True{}, True{}, C.gain(z), C.full(z), near_b()}, G.Track{18790482, False{}, Game.North{}, Some{4n}, False{}}, G.Fixed{}, G.Sink{0n}]

# The belt: the items i ticks after a craft, empty for nap ticks, or asleep.
type Ph is Data:
  On{i: Nat}
  Off{nap: Nat}
  Asleep{}

# The front item and the one behind it, for the first 14 ticks; then the one that is left.
def last() -> +List<U32>:
  [335544512, 354335008, 373125504, 391916000, 410706496, 429496992, 448287488, 467077984, 485868480, 504658976, 523449472]

def laid(i: Nat) -> G.Cell:
  match i:
    case 0n:
      G.Belt{G.Two{0n, 287225952, 0n, 268435456}, 268435456, 0n}
    case 1n:
      G.Belt{G.Two{0n, 306016448, 0n, 268435456}, 268435456, 0n}
    case 2n:
      G.Belt{G.Two{0n, 324806944, 0n, 268435456}, 268435456, 0n}
    case 3n:
      G.Belt{G.Two{0n, 343597440, 0n, 268435456}, 268435456, 0n}
    case 4n:
      G.Belt{G.Two{0n, 362387936, 0n, 268435456}, 268435456, 0n}
    case 5n:
      G.Belt{G.Two{0n, 381178432, 0n, 268435456}, 268435456, 0n}
    case 6n:
      G.Belt{G.Two{0n, 399968928, 0n, 268435456}, 268435456, 0n}
    case 7n:
      G.Belt{G.Two{0n, 418759424, 0n, 268435456}, 268435456, 0n}
    case 8n:
      G.Belt{G.Two{0n, 437549920, 0n, 268435456}, 268435456, 0n}
    case 9n:
      G.Belt{G.Two{0n, 456340416, 0n, 268435456}, 268435456, 0n}
    case 10n:
      G.Belt{G.Two{0n, 475130912, 0n, 268435456}, 268435456, 0n}
    case 11n:
      G.Belt{G.Two{0n, 493921408, 0n, 279173056}, 279173056, 0n}
    case 12n:
      G.Belt{G.Two{0n, 512711904, 0n, 297963520}, 297963520, 0n}
    case 13n:
      G.Belt{G.Two{0n, 531502400, 0n, 316754016}, 316754016, 0n}
    case 14n++k:
      G.Belt{G.One{0n, K.at(last(), k)}, K.at(last(), k), 0n}

def belt(ph: Ph) -> G.Cell:
  match ph:
    case On{i}:
      laid(i)
    case Off{nap}:
      G.Belt{G.Empty{}, M.one(), nap}
    case Asleep{}:
      G.Belt{G.Empty{}, M.one(), 60n}

# Once the belt has slept its turn comes last.
def row(woke: Bool) -> +List<Nat>:
  match woke:
    case False{}:
      [0n, 1n, 2n, 4n]
    case True{}:
      [0n, 1n, 4n, 2n]

def order(ph: Ph, woke: Bool) -> +List<Nat>:
  match ph:
    case On{i}:
      row(woke)
    case Off{nap}:
      row(woke)
    case Asleep{}:
      [0n, 1n, 4n]

# p: the first maker's progress, q: the second's.
def pair(+z: C.Pod, +p: U32, +q: U32, +j: Nat, +k: Nat, b: G.Cell) -> +List<G.Cell>:
  [G.Craft{maker(z), [0n], p, j}, G.Craft{maker(z), [0n], q, k}, b, G.Still{}, G.Still{}]

def cells(+z: C.Pod, +p: U32, +turn: Bool, ph: Ph) -> +List<G.Cell>:
  pair(z, p, p, M.ones(turn), M.ones(turn), belt(ph))

def state(+z: C.Pod, +p: U32, turn: Bool, +ph: Ph, woke: Bool, clock: Nat, warm: Bool) -> G.State:
  G.State{cells(z, p, turn, ph), order(ph, woke), [], clock, warm, False{}}

def plant(+z: C.Pod, gauge: Nat) -> G.Plant:
  G.Plant{parts(z), [], gauge}

# ---- What a tick does to the belt ----

def nodded(g: Bool, nap: Nat) -> Ph:
  match g:
    case True{}:
      Asleep{}
    case False{}:
      Off{1n+nap}

def gone(b: Bool, i: Nat) -> Ph:
  match b:
    case True{}:
      Off{0n}
    case False{}:
      On{1n+i}

def next(ph: Ph) -> Ph:
  match ph:
    case On{+i}:
      gone(Nat.is_eq(i, 24n), i)
    case Off{+nap}:
      nodded(Nat.is_eq(1n+nap, 60n), nap)
    case Asleep{}:
      Asleep{}

def sells(ph: Ph) -> Nat:
  match ph:
    case On{+i}:
      Nat.add(M.ones(Nat.is_eq(i, 13n)), M.ones(Nat.is_eq(i, 24n)))
    case o:
      0n

# j: the ticks in which no craft ends.
def Fits(ph: Ph, +j: Nat) -> Data:
  match ph:
    case On{+i}:
      M.Both(T.Le(i, 24n), T.Le(25n, Nat.add(i, j)))
    case Off{+nap}:
      M.Yes(Nat.is_lt(nap, 60n))
    case Asleep{}:
      Unit

# ---- The tick with the end of a craft left open ----

def after(woke: Bool) -> +List<Nat>:
  match woke:
    case False{}:
      [1n, 2n, 4n]
    case True{}:
      [1n, 4n, 2n]

# Who comes after the first maker.
def rest(ph: Ph, woke: Bool) -> +List<Nat>:
  match ph:
    case On{i}:
      after(woke)
    case Off{nap}:
      after(woke)
    case Asleep{}:
      [1n, 4n]

# go: this tick doesn't end the craft. The first maker's part of the tick.
def cooked(go: Bool, +t: B.Tick, +z: C.Pod, +p: U32, +turn: Bool, +ph: Ph, +woke: Bool) -> G.Work:
  G.settle(0n, G.dump(B.fire_of(t), parts(z), t, 0n, near_a(), G.heat(go, maker(z), [0n], C.stepped(z, p), C.full(z), M.ones(turn), parts(z), t, 0n, near_a(),
    G.Work{cells(z, p, turn, ph), [], rest(ph, woke), 0n, False{}, False{}})))

def tail(xs: +List<Nat>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      r

# The second maker's part, after the work w.
def second(go: Bool, +t: B.Tick, +z: C.Pod, +p: U32, +turn: Bool, w: G.Work) -> G.Work:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      G.settle(1n, G.dump(B.fire_of(t), parts(z), t, 1n, near_b(), G.heat(go, maker(z), [0n], C.stepped(z, p), C.full(z), M.ones(turn), parts(z), t, 1n, near_b(),
        G.Work{cells, done, tail(todo), sold, wrong, lost})))

def then(+t: B.Tick, +z: C.Pod, now: Nat, w: G.Work) -> G.After:
  G.close(G.Pour{[], G.run(19n, parts(z), t, w)}, now, False{})

def late(+t: B.Tick, +z: C.Pod, now: Nat, w: G.Work) -> G.After:
  G.close(G.Pour{[], G.run(18n, parts(z), t, w)}, now, False{})

def both(go: Bool, +t: B.Tick, +z: C.Pod, +p: U32, +turn: Bool, +now: Nat, +w: G.Work, +r: G.After, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == go : Bool}, h: {late(t, z, now, second(go, t, z, p, turn, w)) == r : G.After}) ->
    {late(t, z, now, second(U32.is_lt(C.stepped(z, p), C.full(z)), t, z, p, turn, w)) == r : G.After}:
  %Equal.sym(Bool, U32.is_lt(C.stepped(z, p), C.full(z)), go, e) : {late(t, z, now, second(_, t, z, p, turn, w)) == r : G.After}
  h

def opened(+z: C.Pod, +gauge: Nat, +p: U32, +turn: Bool, +ph: Ph, +woke: Bool, +clock: Nat) ->
    {G.tick(plant(z, gauge), state(z, p, turn, ph, woke, clock, True{})) == then(B.tick_of(B.later(clock), True{}), z, B.later(clock), cooked(U32.is_lt(C.stepped(z, p), C.full(z)), B.tick_of(B.later(clock), True{}), z, p, turn, ph, woke)) : G.After}:
  match ph woke:
    case On{+i} False{}:
      {==}
    case On{+i} True{}:
      {==}
    case Off{+nap} False{}:
      {==}
    case Off{+nap} True{}:
      {==}
    case Asleep{} False{}:
      {==}
    case Asleep{} True{}:
      {==}

# ---- A tick that goes on ----

def lazy(nap: Nat, w: G.Work) -> G.Work:
  G.settle(2n, G.Moved{G.Belt{G.Empty{}, M.one(), nap}, w})

def nods(g: Bool, +nap: Nat, +w: G.Work, +a: {Nat.is_lt(nap, 60n) == True{} : Bool}, +b: {Nat.is_eq(1n+nap, 60n) == g : Bool}) -> {lazy(M.doze(Nat.is_lt(nap, 60n), nap), w) == G.requeue(g, belt(nodded(g, nap)), 2n, w) : G.Work}:
  match g:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, a) : {lazy(M.doze(_, nap), w) == G.requeue(True{}, belt(nodded(True{}, nap)), 2n, w) : G.Work}
      %Equal.sym(Nat, 1n+nap, 60n, A.eq_of_is_eq(1n+nap, 60n, b)) : {lazy(_, w) == G.requeue(True{}, belt(Asleep{}), 2n, w) : G.Work}
      {==}
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, a) : {lazy(M.doze(_, nap), w) == G.requeue(False{}, belt(nodded(False{}, nap)), 2n, w) : G.Work}
      %Equal.sym(Bool, Nat.is_eq(1n+nap, 60n), False{}, b) : {G.requeue(_, belt(Off{1n+nap}), 2n, w) == G.requeue(False{}, belt(Off{1n+nap}), 2n, w) : G.Work}
      {==}

def dozing(g: Bool, +nap: Nat, fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}, +a: {Nat.is_lt(nap, 60n) == True{} : Bool}, +b: {Nat.is_eq(1n+nap, 60n) == g : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, p, turn, Off{nap}, woke)) == G.After{state(z, C.cut(C.stepped(z, p)), turn, nodded(g, nap), woke, now, True{}), 0n} : G.After}:
  match g fire woke:
    case True{} True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, nodded(True{}, nap), True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, lazy(M.doze(Nat.is_lt(nap, 60n), nap), G.Work{pair(z, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [4n, 1n, 0n], [], 0n, False{}, False{}}), G.requeue(True{}, belt(nodded(True{}, nap)), 2n, G.Work{pair(z, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [4n, 1n, 0n], [], 0n, False{}, False{}}), nods(True{}, nap, G.Work{pair(z, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [4n, 1n, 0n], [], 0n, False{}, False{}}, a, b)) :
          {G.close(G.Pour{[], G.run(16n, parts(z), B.Tick{True{}, beat, tock, True{}}, _)}, now, False{}) == G.After{state(z, C.cut(C.stepped(z, p)), turn, nodded(True{}, nap), True{}, now, True{}), 0n} : G.After}
          {==}))
    case True{} True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, nodded(True{}, nap), False{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, lazy(M.doze(Nat.is_lt(nap, 60n), nap), G.Work{pair(z, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [1n, 0n], [4n], 0n, False{}, False{}}), G.requeue(True{}, belt(nodded(True{}, nap)), 2n, G.Work{pair(z, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [1n, 0n], [4n], 0n, False{}, False{}}), nods(True{}, nap, G.Work{pair(z, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [1n, 0n], [4n], 0n, False{}, False{}}, a, b)) :
          {G.close(G.Pour{[], G.run(17n, parts(z), B.Tick{True{}, beat, tock, True{}}, _)}, now, False{}) == G.After{state(z, C.cut(C.stepped(z, p)), turn, nodded(True{}, nap), False{}, now, True{}), 0n} : G.After}
          {==}))
    case True{} False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, nodded(True{}, nap), True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, lazy(M.doze(Nat.is_lt(nap, 60n), nap), G.Work{pair(z, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [4n, 1n, 0n], [], 0n, False{}, False{}}), G.requeue(True{}, belt(nodded(True{}, nap)), 2n, G.Work{pair(z, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [4n, 1n, 0n], [], 0n, False{}, False{}}), nods(True{}, nap, G.Work{pair(z, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [4n, 1n, 0n], [], 0n, False{}, False{}}, a, b)) :
          {G.close(G.Pour{[], G.run(16n, parts(z), B.Tick{False{}, beat, tock, True{}}, _)}, now, False{}) == G.After{state(z, C.cut(C.stepped(z, p)), turn, nodded(True{}, nap), True{}, now, True{}), 0n} : G.After}
          {==}))
    case True{} False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, nodded(True{}, nap), False{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, lazy(M.doze(Nat.is_lt(nap, 60n), nap), G.Work{pair(z, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [1n, 0n], [4n], 0n, False{}, False{}}), G.requeue(True{}, belt(nodded(True{}, nap)), 2n, G.Work{pair(z, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [1n, 0n], [4n], 0n, False{}, False{}}), nods(True{}, nap, G.Work{pair(z, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [1n, 0n], [4n], 0n, False{}, False{}}, a, b)) :
          {G.close(G.Pour{[], G.run(17n, parts(z), B.Tick{False{}, beat, tock, True{}}, _)}, now, False{}) == G.After{state(z, C.cut(C.stepped(z, p)), turn, nodded(True{}, nap), False{}, now, True{}), 0n} : G.After}
          {==}))
    case False{} True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, nodded(False{}, nap), True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, lazy(M.doze(Nat.is_lt(nap, 60n), nap), G.Work{pair(z, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [4n, 1n, 0n], [], 0n, False{}, False{}}), G.requeue(False{}, belt(nodded(False{}, nap)), 2n, G.Work{pair(z, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [4n, 1n, 0n], [], 0n, False{}, False{}}), nods(False{}, nap, G.Work{pair(z, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [4n, 1n, 0n], [], 0n, False{}, False{}}, a, b)) :
          {G.close(G.Pour{[], G.run(16n, parts(z), B.Tick{True{}, beat, tock, True{}}, _)}, now, False{}) == G.After{state(z, C.cut(C.stepped(z, p)), turn, nodded(False{}, nap), True{}, now, True{}), 0n} : G.After}
          {==}))
    case False{} True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, nodded(False{}, nap), False{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, lazy(M.doze(Nat.is_lt(nap, 60n), nap), G.Work{pair(z, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [1n, 0n], [4n], 0n, False{}, False{}}), G.requeue(False{}, belt(nodded(False{}, nap)), 2n, G.Work{pair(z, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [1n, 0n], [4n], 0n, False{}, False{}}), nods(False{}, nap, G.Work{pair(z, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [1n, 0n], [4n], 0n, False{}, False{}}, a, b)) :
          {G.close(G.Pour{[], G.run(17n, parts(z), B.Tick{True{}, beat, tock, True{}}, _)}, now, False{}) == G.After{state(z, C.cut(C.stepped(z, p)), turn, nodded(False{}, nap), False{}, now, True{}), 0n} : G.After}
          {==}))
    case False{} False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, nodded(False{}, nap), True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, lazy(M.doze(Nat.is_lt(nap, 60n), nap), G.Work{pair(z, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [4n, 1n, 0n], [], 0n, False{}, False{}}), G.requeue(False{}, belt(nodded(False{}, nap)), 2n, G.Work{pair(z, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [4n, 1n, 0n], [], 0n, False{}, False{}}), nods(False{}, nap, G.Work{pair(z, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [4n, 1n, 0n], [], 0n, False{}, False{}}, a, b)) :
          {G.close(G.Pour{[], G.run(16n, parts(z), B.Tick{False{}, beat, tock, True{}}, _)}, now, False{}) == G.After{state(z, C.cut(C.stepped(z, p)), turn, nodded(False{}, nap), True{}, now, True{}), 0n} : G.After}
          {==}))
    case False{} False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, nodded(False{}, nap), False{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, lazy(M.doze(Nat.is_lt(nap, 60n), nap), G.Work{pair(z, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [1n, 0n], [4n], 0n, False{}, False{}}), G.requeue(False{}, belt(nodded(False{}, nap)), 2n, G.Work{pair(z, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [1n, 0n], [4n], 0n, False{}, False{}}), nods(False{}, nap, G.Work{pair(z, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}), [1n, 0n], [4n], 0n, False{}, False{}}, a, b)) :
          {G.close(G.Pour{[], G.run(17n, parts(z), B.Tick{False{}, beat, tock, True{}}, _)}, now, False{}) == G.After{state(z, C.cut(C.stepped(z, p)), turn, nodded(False{}, nap), False{}, now, True{}), 0n} : G.After}
          {==}))

def going_on(+i: Nat, fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}, +le: T.Le(i, 24n)) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, p, turn, On{i}, woke)) == G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{i}), woke, now, True{}), sells(On{i})} : G.After}:
  match i fire woke:
    case 0n True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(0n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{0n}), True{}, now, True{}), sells(On{0n})}, e, {==})
    case 0n True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(0n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{0n}), False{}, now, True{}), sells(On{0n})}, e, {==})
    case 0n False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(0n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{0n}), True{}, now, True{}), sells(On{0n})}, e, {==})
    case 0n False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(0n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{0n}), False{}, now, True{}), sells(On{0n})}, e, {==})
    case 1n True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(1n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{1n}), True{}, now, True{}), sells(On{1n})}, e, {==})
    case 1n True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(1n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{1n}), False{}, now, True{}), sells(On{1n})}, e, {==})
    case 1n False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(1n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{1n}), True{}, now, True{}), sells(On{1n})}, e, {==})
    case 1n False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(1n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{1n}), False{}, now, True{}), sells(On{1n})}, e, {==})
    case 2n True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(2n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{2n}), True{}, now, True{}), sells(On{2n})}, e, {==})
    case 2n True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(2n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{2n}), False{}, now, True{}), sells(On{2n})}, e, {==})
    case 2n False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(2n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{2n}), True{}, now, True{}), sells(On{2n})}, e, {==})
    case 2n False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(2n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{2n}), False{}, now, True{}), sells(On{2n})}, e, {==})
    case 3n True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(3n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{3n}), True{}, now, True{}), sells(On{3n})}, e, {==})
    case 3n True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(3n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{3n}), False{}, now, True{}), sells(On{3n})}, e, {==})
    case 3n False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(3n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{3n}), True{}, now, True{}), sells(On{3n})}, e, {==})
    case 3n False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(3n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{3n}), False{}, now, True{}), sells(On{3n})}, e, {==})
    case 4n True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(4n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{4n}), True{}, now, True{}), sells(On{4n})}, e, {==})
    case 4n True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(4n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{4n}), False{}, now, True{}), sells(On{4n})}, e, {==})
    case 4n False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(4n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{4n}), True{}, now, True{}), sells(On{4n})}, e, {==})
    case 4n False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(4n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{4n}), False{}, now, True{}), sells(On{4n})}, e, {==})
    case 5n True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(5n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{5n}), True{}, now, True{}), sells(On{5n})}, e, {==})
    case 5n True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(5n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{5n}), False{}, now, True{}), sells(On{5n})}, e, {==})
    case 5n False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(5n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{5n}), True{}, now, True{}), sells(On{5n})}, e, {==})
    case 5n False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(5n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{5n}), False{}, now, True{}), sells(On{5n})}, e, {==})
    case 6n True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(6n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{6n}), True{}, now, True{}), sells(On{6n})}, e, {==})
    case 6n True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(6n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{6n}), False{}, now, True{}), sells(On{6n})}, e, {==})
    case 6n False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(6n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{6n}), True{}, now, True{}), sells(On{6n})}, e, {==})
    case 6n False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(6n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{6n}), False{}, now, True{}), sells(On{6n})}, e, {==})
    case 7n True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(7n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{7n}), True{}, now, True{}), sells(On{7n})}, e, {==})
    case 7n True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(7n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{7n}), False{}, now, True{}), sells(On{7n})}, e, {==})
    case 7n False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(7n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{7n}), True{}, now, True{}), sells(On{7n})}, e, {==})
    case 7n False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(7n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{7n}), False{}, now, True{}), sells(On{7n})}, e, {==})
    case 8n True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(8n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{8n}), True{}, now, True{}), sells(On{8n})}, e, {==})
    case 8n True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(8n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{8n}), False{}, now, True{}), sells(On{8n})}, e, {==})
    case 8n False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(8n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{8n}), True{}, now, True{}), sells(On{8n})}, e, {==})
    case 8n False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(8n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{8n}), False{}, now, True{}), sells(On{8n})}, e, {==})
    case 9n True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(9n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{9n}), True{}, now, True{}), sells(On{9n})}, e, {==})
    case 9n True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(9n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{9n}), False{}, now, True{}), sells(On{9n})}, e, {==})
    case 9n False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(9n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{9n}), True{}, now, True{}), sells(On{9n})}, e, {==})
    case 9n False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(9n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{9n}), False{}, now, True{}), sells(On{9n})}, e, {==})
    case 10n True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(10n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{10n}), True{}, now, True{}), sells(On{10n})}, e, {==})
    case 10n True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(10n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{10n}), False{}, now, True{}), sells(On{10n})}, e, {==})
    case 10n False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(10n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{10n}), True{}, now, True{}), sells(On{10n})}, e, {==})
    case 10n False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(10n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{10n}), False{}, now, True{}), sells(On{10n})}, e, {==})
    case 11n True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(11n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{11n}), True{}, now, True{}), sells(On{11n})}, e, {==})
    case 11n True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(11n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{11n}), False{}, now, True{}), sells(On{11n})}, e, {==})
    case 11n False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(11n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{11n}), True{}, now, True{}), sells(On{11n})}, e, {==})
    case 11n False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(11n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{11n}), False{}, now, True{}), sells(On{11n})}, e, {==})
    case 12n True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(12n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{12n}), True{}, now, True{}), sells(On{12n})}, e, {==})
    case 12n True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(12n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{12n}), False{}, now, True{}), sells(On{12n})}, e, {==})
    case 12n False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(12n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{12n}), True{}, now, True{}), sells(On{12n})}, e, {==})
    case 12n False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(12n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{12n}), False{}, now, True{}), sells(On{12n})}, e, {==})
    case 13n True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(13n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{13n}), True{}, now, True{}), sells(On{13n})}, e, {==})
    case 13n True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(13n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{13n}), False{}, now, True{}), sells(On{13n})}, e, {==})
    case 13n False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(13n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{13n}), True{}, now, True{}), sells(On{13n})}, e, {==})
    case 13n False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(13n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{13n}), False{}, now, True{}), sells(On{13n})}, e, {==})
    case 14n True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(14n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{14n}), True{}, now, True{}), sells(On{14n})}, e, {==})
    case 14n True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(14n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{14n}), False{}, now, True{}), sells(On{14n})}, e, {==})
    case 14n False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(14n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{14n}), True{}, now, True{}), sells(On{14n})}, e, {==})
    case 14n False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(14n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{14n}), False{}, now, True{}), sells(On{14n})}, e, {==})
    case 15n True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(15n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{15n}), True{}, now, True{}), sells(On{15n})}, e, {==})
    case 15n True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(15n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{15n}), False{}, now, True{}), sells(On{15n})}, e, {==})
    case 15n False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(15n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{15n}), True{}, now, True{}), sells(On{15n})}, e, {==})
    case 15n False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(15n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{15n}), False{}, now, True{}), sells(On{15n})}, e, {==})
    case 16n True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(16n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{16n}), True{}, now, True{}), sells(On{16n})}, e, {==})
    case 16n True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(16n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{16n}), False{}, now, True{}), sells(On{16n})}, e, {==})
    case 16n False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(16n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{16n}), True{}, now, True{}), sells(On{16n})}, e, {==})
    case 16n False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(16n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{16n}), False{}, now, True{}), sells(On{16n})}, e, {==})
    case 17n True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(17n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{17n}), True{}, now, True{}), sells(On{17n})}, e, {==})
    case 17n True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(17n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{17n}), False{}, now, True{}), sells(On{17n})}, e, {==})
    case 17n False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(17n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{17n}), True{}, now, True{}), sells(On{17n})}, e, {==})
    case 17n False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(17n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{17n}), False{}, now, True{}), sells(On{17n})}, e, {==})
    case 18n True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(18n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{18n}), True{}, now, True{}), sells(On{18n})}, e, {==})
    case 18n True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(18n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{18n}), False{}, now, True{}), sells(On{18n})}, e, {==})
    case 18n False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(18n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{18n}), True{}, now, True{}), sells(On{18n})}, e, {==})
    case 18n False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(18n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{18n}), False{}, now, True{}), sells(On{18n})}, e, {==})
    case 19n True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(19n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{19n}), True{}, now, True{}), sells(On{19n})}, e, {==})
    case 19n True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(19n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{19n}), False{}, now, True{}), sells(On{19n})}, e, {==})
    case 19n False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(19n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{19n}), True{}, now, True{}), sells(On{19n})}, e, {==})
    case 19n False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(19n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{19n}), False{}, now, True{}), sells(On{19n})}, e, {==})
    case 20n True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(20n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{20n}), True{}, now, True{}), sells(On{20n})}, e, {==})
    case 20n True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(20n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{20n}), False{}, now, True{}), sells(On{20n})}, e, {==})
    case 20n False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(20n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{20n}), True{}, now, True{}), sells(On{20n})}, e, {==})
    case 20n False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(20n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{20n}), False{}, now, True{}), sells(On{20n})}, e, {==})
    case 21n True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(21n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{21n}), True{}, now, True{}), sells(On{21n})}, e, {==})
    case 21n True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(21n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{21n}), False{}, now, True{}), sells(On{21n})}, e, {==})
    case 21n False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(21n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{21n}), True{}, now, True{}), sells(On{21n})}, e, {==})
    case 21n False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(21n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{21n}), False{}, now, True{}), sells(On{21n})}, e, {==})
    case 22n True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(22n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{22n}), True{}, now, True{}), sells(On{22n})}, e, {==})
    case 22n True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(22n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{22n}), False{}, now, True{}), sells(On{22n})}, e, {==})
    case 22n False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(22n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{22n}), True{}, now, True{}), sells(On{22n})}, e, {==})
    case 22n False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(22n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{22n}), False{}, now, True{}), sells(On{22n})}, e, {==})
    case 23n True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(23n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{23n}), True{}, now, True{}), sells(On{23n})}, e, {==})
    case 23n True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(23n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{23n}), False{}, now, True{}), sells(On{23n})}, e, {==})
    case 23n False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(23n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{23n}), True{}, now, True{}), sells(On{23n})}, e, {==})
    case 23n False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(23n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{23n}), False{}, now, True{}), sells(On{23n})}, e, {==})
    case 24n True{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(24n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{24n}), True{}, now, True{}), sells(On{24n})}, e, {==})
    case 24n True{} False{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(24n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{24n}), False{}, now, True{}), sells(On{24n})}, e, {==})
    case 24n False{} True{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(24n)), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{24n}), True{}, now, True{}), sells(On{24n})}, e, {==})
    case 24n False{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), laid(24n)), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{24n}), False{}, now, True{}), sells(On{24n})}, e, {==})
    case 25n++i fire woke:
      Empty.absurd({then(B.Tick{fire, beat, tock, True{}}, z, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, p, turn, On{25n+i}, woke)) == G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{25n+i}), woke, now, True{}), sells(On{25n+i})} : G.After}, M.clash(le))

def goes(ph: Ph, +j: Nat, fire: Bool, +beat: Bool, +tock: Bool, +woke: Bool, +z: C.Pod, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}, fit: Fits(ph, j)) -> {then(B.Tick{fire, beat, tock, True{}}, z, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, p, turn, ph, woke)) == G.After{state(z, C.cut(C.stepped(z, p)), turn, next(ph), woke, now, True{}), sells(ph)} : G.After}:
  match ph fire:
    case On{+i} +fire:
      (le, more) = fit
      going_on(i, fire, woke, beat, tock, z, now, p, turn, e, le)
    case Off{+nap} +fire:
      dozing(Nat.is_eq(1n+nap, 60n), nap, fire, woke, beat, tock, z, now, p, turn, e, fit, {==})
    case Asleep{} True{}:
      both(True{}, B.Tick{True{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), belt(Asleep{})), [0n], [1n, 4n], 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, Asleep{}, woke, now, True{}), 0n}, e, {==})
    case Asleep{} False{}:
      both(True{}, B.Tick{False{}, beat, tock, True{}}, z, p, turn, now, G.Work{pair(z, C.cut(C.stepped(z, p)), p, M.ones(turn), M.ones(turn), belt(Asleep{})), [0n], [1n, 4n], 0n, False{}, False{}}, G.After{state(z, C.cut(C.stepped(z, p)), turn, Asleep{}, woke, now, True{}), 0n}, e, {==})

# ---- A tick that ends a craft: the belt is empty and takes both items ----

def Bare(ph: Ph) -> Data:
  match ph:
    case On{i}:
      {True{} == False{} : Bool}
    case Off{nap}:
      {Nat.is_eq(nap, 60n) == False{} : Bool}
    case Asleep{}:
      Unit

def not_yet(b: Bool, +nap: Nat, +e: {Nat.is_eq(nap, 60n) == b : Bool}, +lt: M.Yes(Nat.is_lt(nap, 60n))) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash((%A.eq_of_is_eq(nap, 60n, e) : M.Yes(Nat.is_lt(_, 60n)); lt)))
    case False{}:
      {==}

def woken(ph: Ph, woke: Bool) -> Bool:
  match ph:
    case Asleep{}:
      True{}
    case o:
      woke

def bare_of(ph: Ph, +j: Nat, +o: {j == 0n : Nat}, fit: Fits(ph, j)) -> Bare(ph):
  match ph:
    case On{+i}:
      (+le, +more) = fit
      Empty.absurd({True{} == False{} : Bool}, M.clash(A.le_trans(25n, Nat.add(i, 0n), 24n, (%o : T.Le(25n, Nat.add(i, _)); more), (%Equal.sym(Nat, Nat.add(i, 0n), i, A.add_zero(i)) : T.Le(_, 24n); le))))
    case Off{+nap}:
      not_yet(Nat.is_eq(nap, 60n), nap, {==}, fit)
    case Asleep{}:
      Unit{}

def ends(ph: Ph, fire: Bool, +beat: Bool, +tock: Bool, woke: Bool, +z: C.Pod, +now: Nat, +p: U32, turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == False{} : Bool}, bare: Bare(ph)) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, now, cooked(False{}, B.Tick{fire, beat, tock, True{}}, z, p, turn, ph, woke)) == G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, woken(ph, woke), now, True{}), 0n} : G.After}:
  match ph fire woke turn:
    case On{i} fire woke turn:
      Empty.absurd({then(B.Tick{fire, beat, tock, True{}}, z, now, cooked(False{}, B.Tick{fire, beat, tock, True{}}, z, p, turn, On{i}, woke)) == G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, woke, now, True{}), 0n} : G.After}, A.true_false(bare))
    case Off{+nap} True{} True{} True{}:
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) : {then(B.Tick{True{}, beat, tock, True{}}, z, now, G.Work{pair(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, M.ones(True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(_, 2n, after(True{})), 0n, False{}, False{}}) == G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, B.Tick{True{}, beat, tock, True{}}, z, p, True{}, now, G.Work{pair(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, M.ones(True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e, {==})
    case Off{+nap} True{} True{} False{}:
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) : {then(B.Tick{True{}, beat, tock, True{}}, z, now, G.Work{pair(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, M.ones(False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(_, 2n, after(True{})), 0n, False{}, False{}}) == G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, B.Tick{True{}, beat, tock, True{}}, z, p, False{}, now, G.Work{pair(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, M.ones(False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e, {==})
    case Off{+nap} True{} False{} True{}:
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) : {then(B.Tick{True{}, beat, tock, True{}}, z, now, G.Work{pair(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, M.ones(True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(_, 2n, after(False{})), 0n, False{}, False{}}) == G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
      both(False{}, B.Tick{True{}, beat, tock, True{}}, z, p, True{}, now, G.Work{pair(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, M.ones(True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n}, e, {==})
    case Off{+nap} True{} False{} False{}:
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) : {then(B.Tick{True{}, beat, tock, True{}}, z, now, G.Work{pair(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, M.ones(False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(_, 2n, after(False{})), 0n, False{}, False{}}) == G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
      both(False{}, B.Tick{True{}, beat, tock, True{}}, z, p, False{}, now, G.Work{pair(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, M.ones(False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n}, e, {==})
    case Off{+nap} False{} True{} True{}:
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) : {then(B.Tick{False{}, beat, tock, True{}}, z, now, G.Work{pair(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, M.ones(True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(_, 2n, after(True{})), 0n, False{}, False{}}) == G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, B.Tick{False{}, beat, tock, True{}}, z, p, True{}, now, G.Work{pair(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, M.ones(True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e, {==})
    case Off{+nap} False{} True{} False{}:
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) : {then(B.Tick{False{}, beat, tock, True{}}, z, now, G.Work{pair(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, M.ones(False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(_, 2n, after(True{})), 0n, False{}, False{}}) == G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, B.Tick{False{}, beat, tock, True{}}, z, p, False{}, now, G.Work{pair(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, M.ones(False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], after(True{}), 0n, False{}, False{}}, G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e, {==})
    case Off{+nap} False{} False{} True{}:
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) : {then(B.Tick{False{}, beat, tock, True{}}, z, now, G.Work{pair(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, M.ones(True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(_, 2n, after(False{})), 0n, False{}, False{}}) == G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
      both(False{}, B.Tick{False{}, beat, tock, True{}}, z, p, True{}, now, G.Work{pair(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, M.ones(True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n}, e, {==})
    case Off{+nap} False{} False{} False{}:
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) : {then(B.Tick{False{}, beat, tock, True{}}, z, now, G.Work{pair(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, M.ones(False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(_, 2n, after(False{})), 0n, False{}, False{}}) == G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
      both(False{}, B.Tick{False{}, beat, tock, True{}}, z, p, False{}, now, G.Work{pair(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, M.ones(False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], after(False{}), 0n, False{}, False{}}, G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n}, e, {==})
    case Asleep{} True{} True{} True{}:
      both(False{}, B.Tick{True{}, beat, tock, True{}}, z, p, True{}, now, G.Work{pair(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, M.ones(True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}}, G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e, {==})
    case Asleep{} True{} True{} False{}:
      both(False{}, B.Tick{True{}, beat, tock, True{}}, z, p, False{}, now, G.Work{pair(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, M.ones(False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}}, G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e, {==})
    case Asleep{} True{} False{} True{}:
      both(False{}, B.Tick{True{}, beat, tock, True{}}, z, p, True{}, now, G.Work{pair(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, M.ones(True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}}, G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e, {==})
    case Asleep{} True{} False{} False{}:
      both(False{}, B.Tick{True{}, beat, tock, True{}}, z, p, False{}, now, G.Work{pair(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, M.ones(False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}}, G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e, {==})
    case Asleep{} False{} True{} True{}:
      both(False{}, B.Tick{False{}, beat, tock, True{}}, z, p, True{}, now, G.Work{pair(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, M.ones(True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}}, G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e, {==})
    case Asleep{} False{} True{} False{}:
      both(False{}, B.Tick{False{}, beat, tock, True{}}, z, p, False{}, now, G.Work{pair(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, M.ones(False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}}, G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e, {==})
    case Asleep{} False{} False{} True{}:
      both(False{}, B.Tick{False{}, beat, tock, True{}}, z, p, True{}, now, G.Work{pair(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, M.ones(True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}}, G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e, {==})
    case Asleep{} False{} False{} False{}:
      both(False{}, B.Tick{False{}, beat, tock, True{}}, z, p, False{}, now, G.Work{pair(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, M.ones(False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}}, G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e, {==})

# ---- Both, for the law ----

def on_tick(+z: C.Pod, +gauge: Nat, +p: U32, +turn: Bool, +ph: Ph, +woke: Bool, +clock: Nat, +j: Nat, +fit: Fits(ph, j), +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {G.tick(plant(z, gauge), state(z, p, turn, ph, woke, clock, True{})) == G.After{state(z, C.cut(C.stepped(z, p)), turn, next(ph), woke, B.later(clock), True{}), sells(ph)} : G.After}:
  %Equal.sym(G.After, G.tick(plant(z, gauge), state(z, p, turn, ph, woke, clock, True{})), then(B.tick_of(B.later(clock), True{}), z, B.later(clock), cooked(U32.is_lt(C.stepped(z, p), C.full(z)), B.tick_of(B.later(clock), True{}), z, p, turn, ph, woke)), opened(z, gauge, p, turn, ph, woke, clock)) :
    {_ == G.After{state(z, C.cut(C.stepped(z, p)), turn, next(ph), woke, B.later(clock), True{}), sells(ph)} : G.After}
  %Equal.sym(Bool, U32.is_lt(C.stepped(z, p), C.full(z)), True{}, e) : {then(B.tick_of(B.later(clock), True{}), z, B.later(clock), cooked(_, B.tick_of(B.later(clock), True{}), z, p, turn, ph, woke)) == G.After{state(z, C.cut(C.stepped(z, p)), turn, next(ph), woke, B.later(clock), True{}), sells(ph)} : G.After}
  goes(ph, j, Nat.is_eq(B.rem5(B.later(clock)), 0n), Nat.is_eq(B.rem4(B.later(clock)), 0n), Nat.is_eq(B.rem2(B.later(clock)), 0n), woke, z, B.later(clock), p, turn, e, fit)

def over_tick(+z: C.Pod, +gauge: Nat, +p: U32, +turn: Bool, +ph: Ph, +woke: Bool, +clock: Nat, +bare: Bare(ph), +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == False{} : Bool}) ->
    {G.tick(plant(z, gauge), state(z, p, turn, ph, woke, clock, True{})) == G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, woken(ph, woke), B.later(clock), True{}), 0n} : G.After}:
  %Equal.sym(G.After, G.tick(plant(z, gauge), state(z, p, turn, ph, woke, clock, True{})), then(B.tick_of(B.later(clock), True{}), z, B.later(clock), cooked(U32.is_lt(C.stepped(z, p), C.full(z)), B.tick_of(B.later(clock), True{}), z, p, turn, ph, woke)), opened(z, gauge, p, turn, ph, woke, clock)) :
    {_ == G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, woken(ph, woke), B.later(clock), True{}), 0n} : G.After}
  %Equal.sym(Bool, U32.is_lt(C.stepped(z, p), C.full(z)), False{}, e) : {then(B.tick_of(B.later(clock), True{}), z, B.later(clock), cooked(_, B.tick_of(B.later(clock), True{}), z, p, turn, ph, woke)) == G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, woken(ph, woke), B.later(clock), True{}), 0n} : G.After}
  ends(ph, Nat.is_eq(B.rem5(B.later(clock)), 0n), Nat.is_eq(B.rem4(B.later(clock)), 0n), Nat.is_eq(B.rem2(B.later(clock)), 0n), woke, z, B.later(clock), p, turn, e, bare)

# The first tick, before there is power: nothing happens.
def first_tick(+z: C.Pod, +gauge: Nat) -> {G.tick(plant(z, gauge), state(z, 0, False{}, Off{0n}, False{}, 0n, False{})) == G.After{state(z, 0, False{}, Off{1n}, False{}, 1n, True{}), 0n} : G.After}:
  {==}

# ---- What the belt fits after it ----

def below_go(+a: Nat, +n: Nat, +le: T.Le(a, n), +e: {Nat.is_eq(a, n) == False{} : Bool}, o: {Nat.is_lt(a, n) == True{} : Bool} | {Nat.is_le(n, a) == True{} : Bool}) -> T.Le(1n+a, n):
  match o:
    case Inl{lt}:
      A.succ_le_of_lt(a, n, lt)
    case Inr{ge}:
      Empty.absurd(T.Le(1n+a, n), A.true_false(Equal.trans(Bool, True{}, Nat.is_eq(a, n), False{}, Equal.sym(Bool, Nat.is_eq(a, n), True{}, A.is_eq_of_eq(a, n, A.le_antisym(a, n, le, ge))), e)))

def below(+a: Nat, +n: Nat, +le: T.Le(a, n), +e: {Nat.is_eq(a, n) == False{} : Bool}) -> T.Le(1n+a, n):
  below_go(a, n, le, e, A.lt_or_ge(a, n))

def on_next(b: Bool, +i: Nat, +j: Nat, +e: {Nat.is_eq(i, 24n) == b : Bool}, +le: T.Le(i, 24n), +more: T.Le(25n, Nat.add(i, 1n+j))) -> Fits(gone(b, i), j):
  match b:
    case True{}:
      {==}
    case False{}:
      (below(i, 24n, le, e), (%A.add_succ(i, j) : T.Le(25n, _); more))

def nap_next(b: Bool, +nap: Nat, +j: Nat, +e: {Nat.is_eq(1n+nap, 60n) == b : Bool}, +a: T.Le(1n+nap, 60n)) -> Fits(nodded(b, nap), j):
  match b:
    case True{}:
      Unit{}
    case False{}:
      A.lt_of_succ_le(1n+nap, 60n, below(1n+nap, 60n, a, e))

def fits_next(ph: Ph, j: Nat, fit: Fits(ph, j)) -> Fits(next(ph), A.pred(j)):
  match ph j:
    case On{+i} 0n:
      (+le, +more) = fit
      Empty.absurd(Fits(next(On{i}), 0n), M.clash(A.le_trans(25n, Nat.add(i, 0n), 24n, more, (%Equal.sym(Nat, Nat.add(i, 0n), i, A.add_zero(i)) : T.Le(_, 24n); le))))
    case On{+i} 1n++k:
      (+le, +more) = fit
      on_next(Nat.is_eq(i, 24n), i, k, {==}, le, more)
    case Off{+nap} +j:
      nap_next(Nat.is_eq(1n+nap, 60n), nap, A.pred(j), {==}, A.succ_le_of_lt(nap, 60n, fit))
    case Asleep{} j:
      Unit{}

# An item on the belt is there or was sold.
def some(i: Nat) -> Nat:
  match i:
    case 14n+k:
      1n
    case k:
      2n

def kept(ph: Ph) -> Nat:
  match ph:
    case On{i}:
      some(i)
    case o:
      0n

def kept_nod(b: Bool, +nap: Nat) -> {0n == kept(nodded(b, nap)) : Nat}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def kept_on(+i: Nat, +le: T.Le(i, 24n)) -> {some(i) == Nat.add(sells(On{i}), kept(next(On{i}))) : Nat}:
  match i:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n:
      {==}
    case 12n:
      {==}
    case 13n:
      {==}
    case 14n:
      {==}
    case 15n:
      {==}
    case 16n:
      {==}
    case 17n:
      {==}
    case 18n:
      {==}
    case 19n:
      {==}
    case 20n:
      {==}
    case 21n:
      {==}
    case 22n:
      {==}
    case 23n:
      {==}
    case 24n:
      {==}
    case 25n++k:
      Empty.absurd({some(25n+k) == Nat.add(sells(On{25n+k}), kept(next(On{25n+k}))) : Nat}, M.clash(le))

def kept_next(ph: Ph, +j: Nat, fit: Fits(ph, j)) -> {kept(ph) == Nat.add(sells(ph), kept(next(ph))) : Nat}:
  match ph:
    case On{+i}:
      (le, more) = fit
      kept_on(i, le)
    case Off{+nap}:
      kept_nod(Nat.is_eq(1n+nap, 60n), nap)
    case Asleep{}:
      {==}

def two(i: Nat) -> T.Le(some(i), 2n):
  match i:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n:
      {==}
    case 12n:
      {==}
    case 13n:
      {==}
    case 14n+k:
      {==}

def kept_two(ph: Ph) -> T.Le(kept(ph), 2n):
  match ph:
    case On{i}:
      two(i)
    case Off{nap}:
      {==}
    case Asleep{}:
      {==}

def kept_bare(ph: Ph, bare: Bare(ph)) -> {kept(ph) == 0n : Nat}:
  match ph:
    case On{i}:
      Empty.absurd({some(i) == 0n : Nat}, A.true_false(bare))
    case Off{nap}:
      {==}
    case Asleep{}:
      {==}
