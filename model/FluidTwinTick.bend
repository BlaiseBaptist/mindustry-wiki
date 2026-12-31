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

# The node touches the second maker too. o: the belt comes first in its list.
def near_b(o: Bool) -> +List<B.Way>:
  match o:
    case True{}:
      [B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}]
    case False{}:
      [B.Way{3n, Game.East{}}, B.Way{2n, Game.West{}}]

# Whose turn it is there, once it has given something.
def seat(turn: Bool, o: Bool) -> Nat:
  match turn o:
    case False{} o:
      0n
    case True{} True{}:
      1n
    case True{} False{}:
      2n

def parts(+z: C.Pod, +o: Bool) -> +List<G.Part>:
  [G.Oven{True{}, True{}, C.gain(z), C.full(z), near_a()}, G.Oven{True{}, True{}, C.gain(z), C.full(z), near_b(o)}, G.Track{18790482, False{}, Game.North{}, Some{4n}, False{}}, G.Fixed{}, G.Sink{0n}]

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
def pair(+z: C.Pod, +o: Bool, +p: U32, +q: U32, +j: Nat, +k: Nat, b: G.Cell) -> +List<G.Cell>:
  [G.Craft{maker(z), [0n], p, j}, G.Craft{maker(z), [0n], q, k}, b, G.Still{}, G.Still{}]

def cells(+z: C.Pod, +o: Bool, +p: U32, +turn: Bool, ph: Ph) -> +List<G.Cell>:
  pair(z, o, p, p, M.ones(turn), seat(turn, o), belt(ph))

def state(+z: C.Pod, +o: Bool, +p: U32, turn: Bool, +ph: Ph, woke: Bool, clock: Nat, warm: Bool) -> G.State:
  G.State{cells(z, o, p, turn, ph), order(ph, woke), [], clock, warm, False{}}

def plant(+z: C.Pod, +o: Bool, gauge: Nat) -> G.Plant:
  G.Plant{parts(z, o), [], gauge}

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
def cooked(go: Bool, +t: B.Tick, +z: C.Pod, +o: Bool, +p: U32, +turn: Bool, +ph: Ph, +woke: Bool) -> G.Work:
  G.settle(0n, G.dump(B.fire_of(t), parts(z, o), t, 0n, near_a(), G.heat(go, maker(z), [0n], C.stepped(z, p), C.full(z), M.ones(turn), parts(z, o), t, 0n, near_a(),
    G.Work{cells(z, o, p, turn, ph), [], rest(ph, woke), 0n, False{}, False{}})))

def tail(xs: +List<Nat>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      r

# The second maker's part, after the work w.
def second(go: Bool, +t: B.Tick, +z: C.Pod, +o: Bool, +p: U32, +turn: Bool, w: G.Work) -> G.Work:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      G.settle(1n, G.dump(B.fire_of(t), parts(z, o), t, 1n, near_b(o), G.heat(go, maker(z), [0n], C.stepped(z, p), C.full(z), seat(turn, o), parts(z, o), t, 1n, near_b(o),
        G.Work{cells, done, tail(todo), sold, wrong, lost})))

def then(+t: B.Tick, +z: C.Pod, +o: Bool, now: Nat, w: G.Work) -> G.After:
  G.close(G.Pour{[], G.run(19n, parts(z, o), t, w)}, now, False{})

def late(+t: B.Tick, +z: C.Pod, +o: Bool, now: Nat, w: G.Work) -> G.After:
  G.close(G.Pour{[], G.run(18n, parts(z, o), t, w)}, now, False{})

def turned(+fire: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +p: U32, +turn: Bool, +now: Nat, +a: U32, +j: Nat, +b: G.Cell, +more: +List<Nat>) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, G.Work{pair(z, o, a, p, j, seat(turn, o), b), [0n], 1n <> more, 0n, False{}, False{}}) == late(B.Tick{fire, beat, tock, True{}}, z, o, now, second(U32.is_lt(C.stepped(z, p), C.full(z)), B.Tick{fire, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, a, p, j, seat(turn, o), b), [0n], 1n <> more, 0n, False{}, False{}})) : G.After}:
  {==}

# go: the second maker's craft goes on as well, for it is where the first one is.
# a, j: the first one after its part. b: the belt then. more: whose turn it is after the second.
def both(go: Bool, +fire: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +p: U32, +turn: Bool, +now: Nat, +a: U32, +j: Nat, +b: G.Cell, +more: +List<Nat>, +r: G.After, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == go : Bool}, h: {late(B.Tick{fire, beat, tock, True{}}, z, o, now, second(go, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, a, p, j, seat(turn, o), b), [0n], 1n <> more, 0n, False{}, False{}})) == r : G.After}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, G.Work{pair(z, o, a, p, j, seat(turn, o), b), [0n], 1n <> more, 0n, False{}, False{}}) == r : G.After}:
  %Equal.sym(G.After, then(B.Tick{fire, beat, tock, True{}}, z, o, now, G.Work{pair(z, o, a, p, j, seat(turn, o), b), [0n], 1n <> more, 0n, False{}, False{}}), late(B.Tick{fire, beat, tock, True{}}, z, o, now, second(U32.is_lt(C.stepped(z, p), C.full(z)), B.Tick{fire, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, a, p, j, seat(turn, o), b), [0n], 1n <> more, 0n, False{}, False{}})), turned(fire, beat, tock, z, o, p, turn, now, a, j, b, more)) : {_ == r : G.After}
  %Equal.sym(Bool, U32.is_lt(C.stepped(z, p), C.full(z)), go, e) : {late(B.Tick{fire, beat, tock, True{}}, z, o, now, second(_, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, a, p, j, seat(turn, o), b), [0n], 1n <> more, 0n, False{}, False{}})) == r : G.After}
  h

def opened(+z: C.Pod, +o: Bool, +gauge: Nat, +p: U32, +turn: Bool, +ph: Ph, +woke: Bool, +clock: Nat) ->
    {G.tick(plant(z, o, gauge), state(z, o, p, turn, ph, woke, clock, True{})) == then(B.tick_of(B.later(clock), True{}), z, o, B.later(clock), cooked(U32.is_lt(C.stepped(z, p), C.full(z)), B.tick_of(B.later(clock), True{}), z, o, p, turn, ph, woke)) : G.After}:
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

def dozing(g: Bool, +nap: Nat, fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}, +a: {Nat.is_lt(nap, 60n) == True{} : Bool}, +b: {Nat.is_eq(1n+nap, 60n) == g : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, Off{nap}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, nodded(g, nap), woke, now, True{}), 0n} : G.After}:
  match g fire woke:
    case True{} True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}, [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, nodded(True{}, nap), True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, lazy(M.doze(Nat.is_lt(nap, 60n), nap), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), G.Belt{G.Empty{}, M.one(), nap}), [4n, 1n, 0n], [], 0n, False{}, False{}}), G.requeue(True{}, belt(nodded(True{}, nap)), 2n, G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), G.Belt{G.Empty{}, M.one(), nap}), [4n, 1n, 0n], [], 0n, False{}, False{}}), nods(True{}, nap, G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), G.Belt{G.Empty{}, M.one(), nap}), [4n, 1n, 0n], [], 0n, False{}, False{}}, a, b)) :
          {G.close(G.Pour{[], G.run(16n, parts(z, o), B.Tick{True{}, beat, tock, True{}}, _)}, now, False{}) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, nodded(True{}, nap), True{}, now, True{}), 0n} : G.After}
          {==}))
    case True{} True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}, [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, nodded(True{}, nap), False{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, lazy(M.doze(Nat.is_lt(nap, 60n), nap), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), G.Belt{G.Empty{}, M.one(), nap}), [1n, 0n], [4n], 0n, False{}, False{}}), G.requeue(True{}, belt(nodded(True{}, nap)), 2n, G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), G.Belt{G.Empty{}, M.one(), nap}), [1n, 0n], [4n], 0n, False{}, False{}}), nods(True{}, nap, G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), G.Belt{G.Empty{}, M.one(), nap}), [1n, 0n], [4n], 0n, False{}, False{}}, a, b)) :
          {G.close(G.Pour{[], G.run(17n, parts(z, o), B.Tick{True{}, beat, tock, True{}}, _)}, now, False{}) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, nodded(True{}, nap), False{}, now, True{}), 0n} : G.After}
          {==}))
    case True{} False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}, [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, nodded(True{}, nap), True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, lazy(M.doze(Nat.is_lt(nap, 60n), nap), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), G.Belt{G.Empty{}, M.one(), nap}), [4n, 1n, 0n], [], 0n, False{}, False{}}), G.requeue(True{}, belt(nodded(True{}, nap)), 2n, G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), G.Belt{G.Empty{}, M.one(), nap}), [4n, 1n, 0n], [], 0n, False{}, False{}}), nods(True{}, nap, G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), G.Belt{G.Empty{}, M.one(), nap}), [4n, 1n, 0n], [], 0n, False{}, False{}}, a, b)) :
          {G.close(G.Pour{[], G.run(16n, parts(z, o), B.Tick{False{}, beat, tock, True{}}, _)}, now, False{}) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, nodded(True{}, nap), True{}, now, True{}), 0n} : G.After}
          {==}))
    case True{} False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}, [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, nodded(True{}, nap), False{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, lazy(M.doze(Nat.is_lt(nap, 60n), nap), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), G.Belt{G.Empty{}, M.one(), nap}), [1n, 0n], [4n], 0n, False{}, False{}}), G.requeue(True{}, belt(nodded(True{}, nap)), 2n, G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), G.Belt{G.Empty{}, M.one(), nap}), [1n, 0n], [4n], 0n, False{}, False{}}), nods(True{}, nap, G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), G.Belt{G.Empty{}, M.one(), nap}), [1n, 0n], [4n], 0n, False{}, False{}}, a, b)) :
          {G.close(G.Pour{[], G.run(17n, parts(z, o), B.Tick{False{}, beat, tock, True{}}, _)}, now, False{}) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, nodded(True{}, nap), False{}, now, True{}), 0n} : G.After}
          {==}))
    case False{} True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}, [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, nodded(False{}, nap), True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, lazy(M.doze(Nat.is_lt(nap, 60n), nap), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), G.Belt{G.Empty{}, M.one(), nap}), [4n, 1n, 0n], [], 0n, False{}, False{}}), G.requeue(False{}, belt(nodded(False{}, nap)), 2n, G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), G.Belt{G.Empty{}, M.one(), nap}), [4n, 1n, 0n], [], 0n, False{}, False{}}), nods(False{}, nap, G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), G.Belt{G.Empty{}, M.one(), nap}), [4n, 1n, 0n], [], 0n, False{}, False{}}, a, b)) :
          {G.close(G.Pour{[], G.run(16n, parts(z, o), B.Tick{True{}, beat, tock, True{}}, _)}, now, False{}) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, nodded(False{}, nap), True{}, now, True{}), 0n} : G.After}
          {==}))
    case False{} True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}, [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, nodded(False{}, nap), False{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, lazy(M.doze(Nat.is_lt(nap, 60n), nap), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), G.Belt{G.Empty{}, M.one(), nap}), [1n, 0n], [4n], 0n, False{}, False{}}), G.requeue(False{}, belt(nodded(False{}, nap)), 2n, G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), G.Belt{G.Empty{}, M.one(), nap}), [1n, 0n], [4n], 0n, False{}, False{}}), nods(False{}, nap, G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), G.Belt{G.Empty{}, M.one(), nap}), [1n, 0n], [4n], 0n, False{}, False{}}, a, b)) :
          {G.close(G.Pour{[], G.run(17n, parts(z, o), B.Tick{True{}, beat, tock, True{}}, _)}, now, False{}) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, nodded(False{}, nap), False{}, now, True{}), 0n} : G.After}
          {==}))
    case False{} False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}, [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, nodded(False{}, nap), True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, lazy(M.doze(Nat.is_lt(nap, 60n), nap), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), G.Belt{G.Empty{}, M.one(), nap}), [4n, 1n, 0n], [], 0n, False{}, False{}}), G.requeue(False{}, belt(nodded(False{}, nap)), 2n, G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), G.Belt{G.Empty{}, M.one(), nap}), [4n, 1n, 0n], [], 0n, False{}, False{}}), nods(False{}, nap, G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), G.Belt{G.Empty{}, M.one(), nap}), [4n, 1n, 0n], [], 0n, False{}, False{}}, a, b)) :
          {G.close(G.Pour{[], G.run(16n, parts(z, o), B.Tick{False{}, beat, tock, True{}}, _)}, now, False{}) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, nodded(False{}, nap), True{}, now, True{}), 0n} : G.After}
          {==}))
    case False{} False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), G.Belt{G.Empty{}, M.one(), nap}, [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, nodded(False{}, nap), False{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, lazy(M.doze(Nat.is_lt(nap, 60n), nap), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), G.Belt{G.Empty{}, M.one(), nap}), [1n, 0n], [4n], 0n, False{}, False{}}), G.requeue(False{}, belt(nodded(False{}, nap)), 2n, G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), G.Belt{G.Empty{}, M.one(), nap}), [1n, 0n], [4n], 0n, False{}, False{}}), nods(False{}, nap, G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), G.Belt{G.Empty{}, M.one(), nap}), [1n, 0n], [4n], 0n, False{}, False{}}, a, b)) :
          {G.close(G.Pour{[], G.run(17n, parts(z, o), B.Tick{False{}, beat, tock, True{}}, _)}, now, False{}) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, nodded(False{}, nap), False{}, now, True{}), 0n} : G.After}
          {==}))

# The second maker's turn, when its craft goes on.
def seconded(fire: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +p: U32, +turn: Bool, +a: U32, +j: Nat, +b: G.Cell, +more: +List<Nat>) ->
    {second(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, a, p, j, seat(turn, o), b), [0n], 1n <> more, 0n, False{}, False{}}) == G.Work{pair(z, o, a, C.cut(C.stepped(z, p)), j, seat(turn, o), b), [1n, 0n], more, 0n, False{}, False{}} : G.Work}:
  match fire:
    case True{}:
      {==}
    case False{}:
      {==}

# Two items on a belt that has no belt after it, a step on: the front one is not out
# yet. In variables, for on the numbers the kernel needs too many steps.
def rolled_last(+t: B.Tick, +z: C.Pod, +o: Bool, +now: Nat, +a: U32, +j: Nat, +k: Nat, +b: G.Cell, +b1: G.Cell, +r: G.After, +p: U32, +q: U32, +low0: U32, +p1: U32, +q1: U32, +low: U32,
  +e0: {G.Belt{G.Two{0n, p, 0n, q}, low0, 0n} == b : G.Cell}, +e1: {M.lead(p, 18790482, M.one()) == p1 : U32}, +e2: {U32.is_le(M.one(), p1) == False{} : Bool}, +e3: {M.follow(q, p1, 18790482, M.one()) == q1 : U32}, +e4: {M.lower(p1, q1) == low : U32}, +e5: {b1 == G.Belt{G.Two{0n, p1, 0n, q1}, low, 0n} : G.Cell},
  h: {G.close(G.Pour{[], G.run(16n, parts(z, o), t, G.settle(2n, G.Moved{b1, G.Work{pair(z, o, a, a, j, k, b), [4n, 1n, 0n], [], 0n, False{}, False{}}}))}, now, False{}) == r : G.After}) -> {late(t, z, o, now, G.Work{pair(z, o, a, a, j, k, b), [1n, 0n], [4n, 2n], 0n, False{}, False{}}) == r : G.After}:
  %e0 : {late(t, z, o, now, G.Work{pair(z, o, a, a, j, k, _), [1n, 0n], [4n, 2n], 0n, False{}, False{}}) == r : G.After}
  %Equal.sym(U32, M.lead(p, 18790482, M.one()), p1, e1) : {G.close(G.Pour{[], G.run(16n, parts(z, o), t, G.settle(2n, G.move2(0n, _, 0n, q, 18790482, M.one(), parts(z, o), t, B.Lane{2n, Some{4n}, Game.North{}}, G.Work{pair(z, o, a, a, j, k, G.Belt{G.Two{0n, p, 0n, q}, low0, 0n}), [4n, 1n, 0n], [], 0n, False{}, False{}})))}, now, False{}) == r : G.After}
  %Equal.sym(Bool, U32.is_le(M.one(), p1), False{}, e2) : {G.close(G.Pour{[], G.run(16n, parts(z, o), t, G.settle(2n, G.two.go(G.exits(_, parts(z, o), t, B.Lane{2n, Some{4n}, Game.North{}}, 0n, G.Work{pair(z, o, a, a, j, k, G.Belt{G.Two{0n, p, 0n, q}, low0, 0n}), [4n, 1n, 0n], [], 0n, False{}, False{}}), 0n, p1, 0n, q, 18790482, M.one(), parts(z, o), t, B.Lane{2n, Some{4n}, Game.North{}}, G.Work{pair(z, o, a, a, j, k, G.Belt{G.Two{0n, p, 0n, q}, low0, 0n}), [4n, 1n, 0n], [], 0n, False{}, False{}})))}, now, False{}) == r : G.After}
  %Equal.sym(U32, M.follow(q, p1, 18790482, M.one()), q1, e3) : {G.close(G.Pour{[], G.run(16n, parts(z, o), t, G.settle(2n, G.Moved{G.Belt{G.Two{0n, p1, 0n, _}, M.lower(p1, _), 0n}, G.Work{pair(z, o, a, a, j, k, G.Belt{G.Two{0n, p, 0n, q}, low0, 0n}), [4n, 1n, 0n], [], 0n, False{}, False{}}}))}, now, False{}) == r : G.After}
  %Equal.sym(U32, M.lower(p1, q1), low, e4) : {G.close(G.Pour{[], G.run(16n, parts(z, o), t, G.settle(2n, G.Moved{G.Belt{G.Two{0n, p1, 0n, q1}, _, 0n}, G.Work{pair(z, o, a, a, j, k, G.Belt{G.Two{0n, p, 0n, q}, low0, 0n}), [4n, 1n, 0n], [], 0n, False{}, False{}}}))}, now, False{}) == r : G.After}
  %e5 : {G.close(G.Pour{[], G.run(16n, parts(z, o), t, G.settle(2n, G.Moved{_, G.Work{pair(z, o, a, a, j, k, G.Belt{G.Two{0n, p, 0n, q}, low0, 0n}), [4n, 1n, 0n], [], 0n, False{}, False{}}}))}, now, False{}) == r : G.After}
  %Equal.sym(G.Cell, G.Belt{G.Two{0n, p, 0n, q}, low0, 0n}, b, e0) : {G.close(G.Pour{[], G.run(16n, parts(z, o), t, G.settle(2n, G.Moved{b1, G.Work{pair(z, o, a, a, j, k, _), [4n, 1n, 0n], [], 0n, False{}, False{}}}))}, now, False{}) == r : G.After}
  h

def rolled_first(+t: B.Tick, +z: C.Pod, +o: Bool, +now: Nat, +a: U32, +j: Nat, +k: Nat, +b: G.Cell, +b1: G.Cell, +r: G.After, +p: U32, +q: U32, +low0: U32, +p1: U32, +q1: U32, +low: U32,
  +e0: {G.Belt{G.Two{0n, p, 0n, q}, low0, 0n} == b : G.Cell}, +e1: {M.lead(p, 18790482, M.one()) == p1 : U32}, +e2: {U32.is_le(M.one(), p1) == False{} : Bool}, +e3: {M.follow(q, p1, 18790482, M.one()) == q1 : U32}, +e4: {M.lower(p1, q1) == low : U32}, +e5: {b1 == G.Belt{G.Two{0n, p1, 0n, q1}, low, 0n} : G.Cell},
  h: {G.close(G.Pour{[], G.run(17n, parts(z, o), t, G.settle(2n, G.Moved{b1, G.Work{pair(z, o, a, a, j, k, b), [1n, 0n], [4n], 0n, False{}, False{}}}))}, now, False{}) == r : G.After}) -> {late(t, z, o, now, G.Work{pair(z, o, a, a, j, k, b), [1n, 0n], [2n, 4n], 0n, False{}, False{}}) == r : G.After}:
  %e0 : {late(t, z, o, now, G.Work{pair(z, o, a, a, j, k, _), [1n, 0n], [2n, 4n], 0n, False{}, False{}}) == r : G.After}
  %Equal.sym(U32, M.lead(p, 18790482, M.one()), p1, e1) : {G.close(G.Pour{[], G.run(17n, parts(z, o), t, G.settle(2n, G.move2(0n, _, 0n, q, 18790482, M.one(), parts(z, o), t, B.Lane{2n, Some{4n}, Game.North{}}, G.Work{pair(z, o, a, a, j, k, G.Belt{G.Two{0n, p, 0n, q}, low0, 0n}), [1n, 0n], [4n], 0n, False{}, False{}})))}, now, False{}) == r : G.After}
  %Equal.sym(Bool, U32.is_le(M.one(), p1), False{}, e2) : {G.close(G.Pour{[], G.run(17n, parts(z, o), t, G.settle(2n, G.two.go(G.exits(_, parts(z, o), t, B.Lane{2n, Some{4n}, Game.North{}}, 0n, G.Work{pair(z, o, a, a, j, k, G.Belt{G.Two{0n, p, 0n, q}, low0, 0n}), [1n, 0n], [4n], 0n, False{}, False{}}), 0n, p1, 0n, q, 18790482, M.one(), parts(z, o), t, B.Lane{2n, Some{4n}, Game.North{}}, G.Work{pair(z, o, a, a, j, k, G.Belt{G.Two{0n, p, 0n, q}, low0, 0n}), [1n, 0n], [4n], 0n, False{}, False{}})))}, now, False{}) == r : G.After}
  %Equal.sym(U32, M.follow(q, p1, 18790482, M.one()), q1, e3) : {G.close(G.Pour{[], G.run(17n, parts(z, o), t, G.settle(2n, G.Moved{G.Belt{G.Two{0n, p1, 0n, _}, M.lower(p1, _), 0n}, G.Work{pair(z, o, a, a, j, k, G.Belt{G.Two{0n, p, 0n, q}, low0, 0n}), [1n, 0n], [4n], 0n, False{}, False{}}}))}, now, False{}) == r : G.After}
  %Equal.sym(U32, M.lower(p1, q1), low, e4) : {G.close(G.Pour{[], G.run(17n, parts(z, o), t, G.settle(2n, G.Moved{G.Belt{G.Two{0n, p1, 0n, q1}, _, 0n}, G.Work{pair(z, o, a, a, j, k, G.Belt{G.Two{0n, p, 0n, q}, low0, 0n}), [1n, 0n], [4n], 0n, False{}, False{}}}))}, now, False{}) == r : G.After}
  %e5 : {G.close(G.Pour{[], G.run(17n, parts(z, o), t, G.settle(2n, G.Moved{_, G.Work{pair(z, o, a, a, j, k, G.Belt{G.Two{0n, p, 0n, q}, low0, 0n}), [1n, 0n], [4n], 0n, False{}, False{}}}))}, now, False{}) == r : G.After}
  %Equal.sym(G.Cell, G.Belt{G.Two{0n, p, 0n, q}, low0, 0n}, b, e0) : {G.close(G.Pour{[], G.run(17n, parts(z, o), t, G.settle(2n, G.Moved{b1, G.Work{pair(z, o, a, a, j, k, _), [1n, 0n], [4n], 0n, False{}, False{}}}))}, now, False{}) == r : G.After}
  h

# One lemma for each place of the items: the kernel runs out of steps on all of them at once.
def going_0(fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{0n}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{0n}), woke, now, True{}), sells(On{0n})} : G.After}:
  match fire woke:
    case True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(0n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{0n}), True{}, now, True{}), sells(On{0n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(0n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(0n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(0n), [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{0n}), True{}, now, True{}), sells(On{0n})} : G.After}
        rolled_last(B.Tick{True{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(0n), laid(1n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{0n}), True{}, now, True{}), sells(On{0n})}, 287225952, 268435456, 268435456, 306016448, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(0n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{0n}), False{}, now, True{}), sells(On{0n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(0n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(0n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(0n), [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{0n}), False{}, now, True{}), sells(On{0n})} : G.After}
        rolled_first(B.Tick{True{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(0n), laid(1n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{0n}), False{}, now, True{}), sells(On{0n})}, 287225952, 268435456, 268435456, 306016448, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(0n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{0n}), True{}, now, True{}), sells(On{0n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(0n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(0n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(0n), [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{0n}), True{}, now, True{}), sells(On{0n})} : G.After}
        rolled_last(B.Tick{False{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(0n), laid(1n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{0n}), True{}, now, True{}), sells(On{0n})}, 287225952, 268435456, 268435456, 306016448, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(0n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{0n}), False{}, now, True{}), sells(On{0n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(0n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(0n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(0n), [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{0n}), False{}, now, True{}), sells(On{0n})} : G.After}
        rolled_first(B.Tick{False{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(0n), laid(1n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{0n}), False{}, now, True{}), sells(On{0n})}, 287225952, 268435456, 268435456, 306016448, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))

def going_1(fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{1n}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{1n}), woke, now, True{}), sells(On{1n})} : G.After}:
  match fire woke:
    case True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(1n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{1n}), True{}, now, True{}), sells(On{1n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(1n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(1n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(1n), [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{1n}), True{}, now, True{}), sells(On{1n})} : G.After}
        rolled_last(B.Tick{True{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(1n), laid(2n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{1n}), True{}, now, True{}), sells(On{1n})}, 306016448, 268435456, 268435456, 324806944, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(1n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{1n}), False{}, now, True{}), sells(On{1n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(1n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(1n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(1n), [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{1n}), False{}, now, True{}), sells(On{1n})} : G.After}
        rolled_first(B.Tick{True{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(1n), laid(2n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{1n}), False{}, now, True{}), sells(On{1n})}, 306016448, 268435456, 268435456, 324806944, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(1n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{1n}), True{}, now, True{}), sells(On{1n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(1n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(1n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(1n), [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{1n}), True{}, now, True{}), sells(On{1n})} : G.After}
        rolled_last(B.Tick{False{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(1n), laid(2n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{1n}), True{}, now, True{}), sells(On{1n})}, 306016448, 268435456, 268435456, 324806944, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(1n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{1n}), False{}, now, True{}), sells(On{1n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(1n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(1n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(1n), [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{1n}), False{}, now, True{}), sells(On{1n})} : G.After}
        rolled_first(B.Tick{False{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(1n), laid(2n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{1n}), False{}, now, True{}), sells(On{1n})}, 306016448, 268435456, 268435456, 324806944, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))

def going_2(fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{2n}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{2n}), woke, now, True{}), sells(On{2n})} : G.After}:
  match fire woke:
    case True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(2n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{2n}), True{}, now, True{}), sells(On{2n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(2n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(2n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(2n), [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{2n}), True{}, now, True{}), sells(On{2n})} : G.After}
        rolled_last(B.Tick{True{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(2n), laid(3n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{2n}), True{}, now, True{}), sells(On{2n})}, 324806944, 268435456, 268435456, 343597440, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(2n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{2n}), False{}, now, True{}), sells(On{2n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(2n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(2n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(2n), [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{2n}), False{}, now, True{}), sells(On{2n})} : G.After}
        rolled_first(B.Tick{True{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(2n), laid(3n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{2n}), False{}, now, True{}), sells(On{2n})}, 324806944, 268435456, 268435456, 343597440, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(2n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{2n}), True{}, now, True{}), sells(On{2n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(2n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(2n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(2n), [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{2n}), True{}, now, True{}), sells(On{2n})} : G.After}
        rolled_last(B.Tick{False{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(2n), laid(3n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{2n}), True{}, now, True{}), sells(On{2n})}, 324806944, 268435456, 268435456, 343597440, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(2n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{2n}), False{}, now, True{}), sells(On{2n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(2n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(2n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(2n), [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{2n}), False{}, now, True{}), sells(On{2n})} : G.After}
        rolled_first(B.Tick{False{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(2n), laid(3n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{2n}), False{}, now, True{}), sells(On{2n})}, 324806944, 268435456, 268435456, 343597440, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))

def going_3(fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{3n}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{3n}), woke, now, True{}), sells(On{3n})} : G.After}:
  match fire woke:
    case True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(3n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{3n}), True{}, now, True{}), sells(On{3n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(3n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(3n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(3n), [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{3n}), True{}, now, True{}), sells(On{3n})} : G.After}
        rolled_last(B.Tick{True{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(3n), laid(4n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{3n}), True{}, now, True{}), sells(On{3n})}, 343597440, 268435456, 268435456, 362387936, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(3n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{3n}), False{}, now, True{}), sells(On{3n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(3n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(3n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(3n), [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{3n}), False{}, now, True{}), sells(On{3n})} : G.After}
        rolled_first(B.Tick{True{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(3n), laid(4n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{3n}), False{}, now, True{}), sells(On{3n})}, 343597440, 268435456, 268435456, 362387936, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(3n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{3n}), True{}, now, True{}), sells(On{3n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(3n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(3n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(3n), [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{3n}), True{}, now, True{}), sells(On{3n})} : G.After}
        rolled_last(B.Tick{False{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(3n), laid(4n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{3n}), True{}, now, True{}), sells(On{3n})}, 343597440, 268435456, 268435456, 362387936, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(3n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{3n}), False{}, now, True{}), sells(On{3n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(3n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(3n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(3n), [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{3n}), False{}, now, True{}), sells(On{3n})} : G.After}
        rolled_first(B.Tick{False{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(3n), laid(4n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{3n}), False{}, now, True{}), sells(On{3n})}, 343597440, 268435456, 268435456, 362387936, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))

def going_4(fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{4n}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{4n}), woke, now, True{}), sells(On{4n})} : G.After}:
  match fire woke:
    case True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(4n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{4n}), True{}, now, True{}), sells(On{4n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(4n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(4n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(4n), [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{4n}), True{}, now, True{}), sells(On{4n})} : G.After}
        rolled_last(B.Tick{True{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(4n), laid(5n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{4n}), True{}, now, True{}), sells(On{4n})}, 362387936, 268435456, 268435456, 381178432, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(4n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{4n}), False{}, now, True{}), sells(On{4n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(4n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(4n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(4n), [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{4n}), False{}, now, True{}), sells(On{4n})} : G.After}
        rolled_first(B.Tick{True{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(4n), laid(5n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{4n}), False{}, now, True{}), sells(On{4n})}, 362387936, 268435456, 268435456, 381178432, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(4n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{4n}), True{}, now, True{}), sells(On{4n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(4n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(4n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(4n), [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{4n}), True{}, now, True{}), sells(On{4n})} : G.After}
        rolled_last(B.Tick{False{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(4n), laid(5n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{4n}), True{}, now, True{}), sells(On{4n})}, 362387936, 268435456, 268435456, 381178432, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(4n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{4n}), False{}, now, True{}), sells(On{4n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(4n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(4n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(4n), [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{4n}), False{}, now, True{}), sells(On{4n})} : G.After}
        rolled_first(B.Tick{False{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(4n), laid(5n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{4n}), False{}, now, True{}), sells(On{4n})}, 362387936, 268435456, 268435456, 381178432, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))

def going_5(fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{5n}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{5n}), woke, now, True{}), sells(On{5n})} : G.After}:
  match fire woke:
    case True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(5n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{5n}), True{}, now, True{}), sells(On{5n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(5n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(5n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(5n), [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{5n}), True{}, now, True{}), sells(On{5n})} : G.After}
        rolled_last(B.Tick{True{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(5n), laid(6n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{5n}), True{}, now, True{}), sells(On{5n})}, 381178432, 268435456, 268435456, 399968928, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(5n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{5n}), False{}, now, True{}), sells(On{5n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(5n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(5n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(5n), [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{5n}), False{}, now, True{}), sells(On{5n})} : G.After}
        rolled_first(B.Tick{True{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(5n), laid(6n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{5n}), False{}, now, True{}), sells(On{5n})}, 381178432, 268435456, 268435456, 399968928, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(5n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{5n}), True{}, now, True{}), sells(On{5n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(5n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(5n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(5n), [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{5n}), True{}, now, True{}), sells(On{5n})} : G.After}
        rolled_last(B.Tick{False{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(5n), laid(6n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{5n}), True{}, now, True{}), sells(On{5n})}, 381178432, 268435456, 268435456, 399968928, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(5n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{5n}), False{}, now, True{}), sells(On{5n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(5n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(5n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(5n), [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{5n}), False{}, now, True{}), sells(On{5n})} : G.After}
        rolled_first(B.Tick{False{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(5n), laid(6n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{5n}), False{}, now, True{}), sells(On{5n})}, 381178432, 268435456, 268435456, 399968928, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))

def going_6(fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{6n}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{6n}), woke, now, True{}), sells(On{6n})} : G.After}:
  match fire woke:
    case True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(6n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{6n}), True{}, now, True{}), sells(On{6n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(6n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(6n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(6n), [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{6n}), True{}, now, True{}), sells(On{6n})} : G.After}
        rolled_last(B.Tick{True{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(6n), laid(7n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{6n}), True{}, now, True{}), sells(On{6n})}, 399968928, 268435456, 268435456, 418759424, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(6n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{6n}), False{}, now, True{}), sells(On{6n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(6n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(6n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(6n), [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{6n}), False{}, now, True{}), sells(On{6n})} : G.After}
        rolled_first(B.Tick{True{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(6n), laid(7n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{6n}), False{}, now, True{}), sells(On{6n})}, 399968928, 268435456, 268435456, 418759424, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(6n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{6n}), True{}, now, True{}), sells(On{6n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(6n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(6n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(6n), [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{6n}), True{}, now, True{}), sells(On{6n})} : G.After}
        rolled_last(B.Tick{False{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(6n), laid(7n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{6n}), True{}, now, True{}), sells(On{6n})}, 399968928, 268435456, 268435456, 418759424, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(6n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{6n}), False{}, now, True{}), sells(On{6n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(6n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(6n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(6n), [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{6n}), False{}, now, True{}), sells(On{6n})} : G.After}
        rolled_first(B.Tick{False{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(6n), laid(7n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{6n}), False{}, now, True{}), sells(On{6n})}, 399968928, 268435456, 268435456, 418759424, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))

def going_7(fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{7n}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{7n}), woke, now, True{}), sells(On{7n})} : G.After}:
  match fire woke:
    case True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(7n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{7n}), True{}, now, True{}), sells(On{7n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(7n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(7n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(7n), [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{7n}), True{}, now, True{}), sells(On{7n})} : G.After}
        rolled_last(B.Tick{True{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(7n), laid(8n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{7n}), True{}, now, True{}), sells(On{7n})}, 418759424, 268435456, 268435456, 437549920, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(7n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{7n}), False{}, now, True{}), sells(On{7n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(7n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(7n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(7n), [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{7n}), False{}, now, True{}), sells(On{7n})} : G.After}
        rolled_first(B.Tick{True{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(7n), laid(8n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{7n}), False{}, now, True{}), sells(On{7n})}, 418759424, 268435456, 268435456, 437549920, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(7n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{7n}), True{}, now, True{}), sells(On{7n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(7n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(7n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(7n), [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{7n}), True{}, now, True{}), sells(On{7n})} : G.After}
        rolled_last(B.Tick{False{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(7n), laid(8n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{7n}), True{}, now, True{}), sells(On{7n})}, 418759424, 268435456, 268435456, 437549920, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(7n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{7n}), False{}, now, True{}), sells(On{7n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(7n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(7n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(7n), [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{7n}), False{}, now, True{}), sells(On{7n})} : G.After}
        rolled_first(B.Tick{False{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(7n), laid(8n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{7n}), False{}, now, True{}), sells(On{7n})}, 418759424, 268435456, 268435456, 437549920, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))

def going_8(fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{8n}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{8n}), woke, now, True{}), sells(On{8n})} : G.After}:
  match fire woke:
    case True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(8n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{8n}), True{}, now, True{}), sells(On{8n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(8n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(8n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(8n), [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{8n}), True{}, now, True{}), sells(On{8n})} : G.After}
        rolled_last(B.Tick{True{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(8n), laid(9n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{8n}), True{}, now, True{}), sells(On{8n})}, 437549920, 268435456, 268435456, 456340416, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(8n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{8n}), False{}, now, True{}), sells(On{8n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(8n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(8n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(8n), [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{8n}), False{}, now, True{}), sells(On{8n})} : G.After}
        rolled_first(B.Tick{True{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(8n), laid(9n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{8n}), False{}, now, True{}), sells(On{8n})}, 437549920, 268435456, 268435456, 456340416, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(8n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{8n}), True{}, now, True{}), sells(On{8n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(8n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(8n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(8n), [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{8n}), True{}, now, True{}), sells(On{8n})} : G.After}
        rolled_last(B.Tick{False{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(8n), laid(9n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{8n}), True{}, now, True{}), sells(On{8n})}, 437549920, 268435456, 268435456, 456340416, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(8n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{8n}), False{}, now, True{}), sells(On{8n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(8n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(8n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(8n), [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{8n}), False{}, now, True{}), sells(On{8n})} : G.After}
        rolled_first(B.Tick{False{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(8n), laid(9n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{8n}), False{}, now, True{}), sells(On{8n})}, 437549920, 268435456, 268435456, 456340416, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))

def going_9(fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{9n}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{9n}), woke, now, True{}), sells(On{9n})} : G.After}:
  match fire woke:
    case True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(9n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{9n}), True{}, now, True{}), sells(On{9n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(9n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(9n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(9n), [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{9n}), True{}, now, True{}), sells(On{9n})} : G.After}
        rolled_last(B.Tick{True{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(9n), laid(10n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{9n}), True{}, now, True{}), sells(On{9n})}, 456340416, 268435456, 268435456, 475130912, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(9n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{9n}), False{}, now, True{}), sells(On{9n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(9n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(9n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(9n), [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{9n}), False{}, now, True{}), sells(On{9n})} : G.After}
        rolled_first(B.Tick{True{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(9n), laid(10n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{9n}), False{}, now, True{}), sells(On{9n})}, 456340416, 268435456, 268435456, 475130912, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(9n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{9n}), True{}, now, True{}), sells(On{9n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(9n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(9n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(9n), [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{9n}), True{}, now, True{}), sells(On{9n})} : G.After}
        rolled_last(B.Tick{False{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(9n), laid(10n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{9n}), True{}, now, True{}), sells(On{9n})}, 456340416, 268435456, 268435456, 475130912, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(9n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{9n}), False{}, now, True{}), sells(On{9n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(9n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(9n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(9n), [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{9n}), False{}, now, True{}), sells(On{9n})} : G.After}
        rolled_first(B.Tick{False{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(9n), laid(10n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{9n}), False{}, now, True{}), sells(On{9n})}, 456340416, 268435456, 268435456, 475130912, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))

def going_10(fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{10n}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{10n}), woke, now, True{}), sells(On{10n})} : G.After}:
  match fire woke:
    case True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(10n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{10n}), True{}, now, True{}), sells(On{10n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(10n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(10n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(10n), [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{10n}), True{}, now, True{}), sells(On{10n})} : G.After}
        rolled_last(B.Tick{True{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(10n), laid(11n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{10n}), True{}, now, True{}), sells(On{10n})}, 475130912, 268435456, 268435456, 493921408, 279173056, 279173056, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(10n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{10n}), False{}, now, True{}), sells(On{10n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(10n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(10n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(10n), [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{10n}), False{}, now, True{}), sells(On{10n})} : G.After}
        rolled_first(B.Tick{True{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(10n), laid(11n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{10n}), False{}, now, True{}), sells(On{10n})}, 475130912, 268435456, 268435456, 493921408, 279173056, 279173056, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(10n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{10n}), True{}, now, True{}), sells(On{10n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(10n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(10n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(10n), [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{10n}), True{}, now, True{}), sells(On{10n})} : G.After}
        rolled_last(B.Tick{False{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(10n), laid(11n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{10n}), True{}, now, True{}), sells(On{10n})}, 475130912, 268435456, 268435456, 493921408, 279173056, 279173056, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(10n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{10n}), False{}, now, True{}), sells(On{10n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(10n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(10n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(10n), [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{10n}), False{}, now, True{}), sells(On{10n})} : G.After}
        rolled_first(B.Tick{False{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(10n), laid(11n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{10n}), False{}, now, True{}), sells(On{10n})}, 475130912, 268435456, 268435456, 493921408, 279173056, 279173056, {==}, {==}, {==}, {==}, {==}, {==}, {==})))

def going_11(fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{11n}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{11n}), woke, now, True{}), sells(On{11n})} : G.After}:
  match fire woke:
    case True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(11n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{11n}), True{}, now, True{}), sells(On{11n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(11n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(11n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(11n), [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{11n}), True{}, now, True{}), sells(On{11n})} : G.After}
        rolled_last(B.Tick{True{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(11n), laid(12n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{11n}), True{}, now, True{}), sells(On{11n})}, 493921408, 279173056, 279173056, 512711904, 297963520, 297963520, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(11n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{11n}), False{}, now, True{}), sells(On{11n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(11n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(11n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(11n), [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{11n}), False{}, now, True{}), sells(On{11n})} : G.After}
        rolled_first(B.Tick{True{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(11n), laid(12n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{11n}), False{}, now, True{}), sells(On{11n})}, 493921408, 279173056, 279173056, 512711904, 297963520, 297963520, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(11n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{11n}), True{}, now, True{}), sells(On{11n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(11n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(11n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(11n), [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{11n}), True{}, now, True{}), sells(On{11n})} : G.After}
        rolled_last(B.Tick{False{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(11n), laid(12n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{11n}), True{}, now, True{}), sells(On{11n})}, 493921408, 279173056, 279173056, 512711904, 297963520, 297963520, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(11n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{11n}), False{}, now, True{}), sells(On{11n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(11n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(11n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(11n), [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{11n}), False{}, now, True{}), sells(On{11n})} : G.After}
        rolled_first(B.Tick{False{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(11n), laid(12n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{11n}), False{}, now, True{}), sells(On{11n})}, 493921408, 279173056, 279173056, 512711904, 297963520, 297963520, {==}, {==}, {==}, {==}, {==}, {==}, {==})))

def going_12(fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{12n}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{12n}), woke, now, True{}), sells(On{12n})} : G.After}:
  match fire woke:
    case True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(12n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{12n}), True{}, now, True{}), sells(On{12n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(12n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(12n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(12n), [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{12n}), True{}, now, True{}), sells(On{12n})} : G.After}
        rolled_last(B.Tick{True{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(12n), laid(13n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{12n}), True{}, now, True{}), sells(On{12n})}, 512711904, 297963520, 297963520, 531502400, 316754016, 316754016, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(12n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{12n}), False{}, now, True{}), sells(On{12n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(12n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(12n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(12n), [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{12n}), False{}, now, True{}), sells(On{12n})} : G.After}
        rolled_first(B.Tick{True{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(12n), laid(13n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{12n}), False{}, now, True{}), sells(On{12n})}, 512711904, 297963520, 297963520, 531502400, 316754016, 316754016, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(12n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{12n}), True{}, now, True{}), sells(On{12n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(12n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(12n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(12n), [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{12n}), True{}, now, True{}), sells(On{12n})} : G.After}
        rolled_last(B.Tick{False{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(12n), laid(13n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{12n}), True{}, now, True{}), sells(On{12n})}, 512711904, 297963520, 297963520, 531502400, 316754016, 316754016, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(12n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{12n}), False{}, now, True{}), sells(On{12n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(12n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(12n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(12n), [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{12n}), False{}, now, True{}), sells(On{12n})} : G.After}
        rolled_first(B.Tick{False{}, beat, tock, True{}}, z, o, now, C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(12n), laid(13n), G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{12n}), False{}, now, True{}), sells(On{12n})}, 512711904, 297963520, 297963520, 531502400, 316754016, 316754016, {==}, {==}, {==}, {==}, {==}, {==}, {==})))

def going_13(fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{13n}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{13n}), woke, now, True{}), sells(On{13n})} : G.After}:
  match fire woke:
    case True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(13n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{13n}), True{}, now, True{}), sells(On{13n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(13n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(13n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(13n), [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{13n}), True{}, now, True{}), sells(On{13n})} : G.After}
        {==}))
    case True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(13n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{13n}), False{}, now, True{}), sells(On{13n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(13n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(13n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(13n), [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{13n}), False{}, now, True{}), sells(On{13n})} : G.After}
        {==}))
    case False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(13n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{13n}), True{}, now, True{}), sells(On{13n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(13n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(13n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(13n), [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{13n}), True{}, now, True{}), sells(On{13n})} : G.After}
        {==}))
    case False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(13n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{13n}), False{}, now, True{}), sells(On{13n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(13n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(13n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(13n), [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{13n}), False{}, now, True{}), sells(On{13n})} : G.After}
        {==}))

def going_14(fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{14n}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{14n}), woke, now, True{}), sells(On{14n})} : G.After}:
  match fire woke:
    case True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(14n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{14n}), True{}, now, True{}), sells(On{14n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(14n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(14n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(14n), [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{14n}), True{}, now, True{}), sells(On{14n})} : G.After}
        {==}))
    case True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(14n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{14n}), False{}, now, True{}), sells(On{14n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(14n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(14n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(14n), [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{14n}), False{}, now, True{}), sells(On{14n})} : G.After}
        {==}))
    case False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(14n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{14n}), True{}, now, True{}), sells(On{14n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(14n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(14n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(14n), [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{14n}), True{}, now, True{}), sells(On{14n})} : G.After}
        {==}))
    case False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(14n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{14n}), False{}, now, True{}), sells(On{14n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(14n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(14n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(14n), [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{14n}), False{}, now, True{}), sells(On{14n})} : G.After}
        {==}))

def going_15(fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{15n}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{15n}), woke, now, True{}), sells(On{15n})} : G.After}:
  match fire woke:
    case True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(15n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{15n}), True{}, now, True{}), sells(On{15n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(15n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(15n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(15n), [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{15n}), True{}, now, True{}), sells(On{15n})} : G.After}
        {==}))
    case True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(15n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{15n}), False{}, now, True{}), sells(On{15n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(15n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(15n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(15n), [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{15n}), False{}, now, True{}), sells(On{15n})} : G.After}
        {==}))
    case False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(15n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{15n}), True{}, now, True{}), sells(On{15n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(15n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(15n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(15n), [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{15n}), True{}, now, True{}), sells(On{15n})} : G.After}
        {==}))
    case False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(15n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{15n}), False{}, now, True{}), sells(On{15n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(15n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(15n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(15n), [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{15n}), False{}, now, True{}), sells(On{15n})} : G.After}
        {==}))

def going_16(fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{16n}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{16n}), woke, now, True{}), sells(On{16n})} : G.After}:
  match fire woke:
    case True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(16n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{16n}), True{}, now, True{}), sells(On{16n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(16n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(16n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(16n), [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{16n}), True{}, now, True{}), sells(On{16n})} : G.After}
        {==}))
    case True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(16n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{16n}), False{}, now, True{}), sells(On{16n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(16n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(16n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(16n), [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{16n}), False{}, now, True{}), sells(On{16n})} : G.After}
        {==}))
    case False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(16n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{16n}), True{}, now, True{}), sells(On{16n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(16n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(16n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(16n), [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{16n}), True{}, now, True{}), sells(On{16n})} : G.After}
        {==}))
    case False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(16n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{16n}), False{}, now, True{}), sells(On{16n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(16n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(16n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(16n), [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{16n}), False{}, now, True{}), sells(On{16n})} : G.After}
        {==}))

def going_17(fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{17n}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{17n}), woke, now, True{}), sells(On{17n})} : G.After}:
  match fire woke:
    case True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(17n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{17n}), True{}, now, True{}), sells(On{17n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(17n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(17n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(17n), [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{17n}), True{}, now, True{}), sells(On{17n})} : G.After}
        {==}))
    case True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(17n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{17n}), False{}, now, True{}), sells(On{17n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(17n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(17n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(17n), [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{17n}), False{}, now, True{}), sells(On{17n})} : G.After}
        {==}))
    case False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(17n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{17n}), True{}, now, True{}), sells(On{17n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(17n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(17n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(17n), [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{17n}), True{}, now, True{}), sells(On{17n})} : G.After}
        {==}))
    case False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(17n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{17n}), False{}, now, True{}), sells(On{17n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(17n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(17n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(17n), [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{17n}), False{}, now, True{}), sells(On{17n})} : G.After}
        {==}))

def going_18(fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{18n}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{18n}), woke, now, True{}), sells(On{18n})} : G.After}:
  match fire woke:
    case True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(18n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{18n}), True{}, now, True{}), sells(On{18n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(18n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(18n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(18n), [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{18n}), True{}, now, True{}), sells(On{18n})} : G.After}
        {==}))
    case True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(18n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{18n}), False{}, now, True{}), sells(On{18n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(18n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(18n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(18n), [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{18n}), False{}, now, True{}), sells(On{18n})} : G.After}
        {==}))
    case False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(18n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{18n}), True{}, now, True{}), sells(On{18n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(18n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(18n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(18n), [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{18n}), True{}, now, True{}), sells(On{18n})} : G.After}
        {==}))
    case False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(18n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{18n}), False{}, now, True{}), sells(On{18n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(18n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(18n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(18n), [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{18n}), False{}, now, True{}), sells(On{18n})} : G.After}
        {==}))

def going_19(fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{19n}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{19n}), woke, now, True{}), sells(On{19n})} : G.After}:
  match fire woke:
    case True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(19n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{19n}), True{}, now, True{}), sells(On{19n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(19n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(19n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(19n), [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{19n}), True{}, now, True{}), sells(On{19n})} : G.After}
        {==}))
    case True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(19n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{19n}), False{}, now, True{}), sells(On{19n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(19n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(19n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(19n), [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{19n}), False{}, now, True{}), sells(On{19n})} : G.After}
        {==}))
    case False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(19n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{19n}), True{}, now, True{}), sells(On{19n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(19n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(19n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(19n), [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{19n}), True{}, now, True{}), sells(On{19n})} : G.After}
        {==}))
    case False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(19n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{19n}), False{}, now, True{}), sells(On{19n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(19n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(19n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(19n), [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{19n}), False{}, now, True{}), sells(On{19n})} : G.After}
        {==}))

def going_20(fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{20n}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{20n}), woke, now, True{}), sells(On{20n})} : G.After}:
  match fire woke:
    case True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(20n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{20n}), True{}, now, True{}), sells(On{20n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(20n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(20n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(20n), [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{20n}), True{}, now, True{}), sells(On{20n})} : G.After}
        {==}))
    case True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(20n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{20n}), False{}, now, True{}), sells(On{20n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(20n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(20n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(20n), [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{20n}), False{}, now, True{}), sells(On{20n})} : G.After}
        {==}))
    case False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(20n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{20n}), True{}, now, True{}), sells(On{20n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(20n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(20n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(20n), [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{20n}), True{}, now, True{}), sells(On{20n})} : G.After}
        {==}))
    case False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(20n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{20n}), False{}, now, True{}), sells(On{20n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(20n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(20n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(20n), [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{20n}), False{}, now, True{}), sells(On{20n})} : G.After}
        {==}))

def going_21(fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{21n}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{21n}), woke, now, True{}), sells(On{21n})} : G.After}:
  match fire woke:
    case True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(21n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{21n}), True{}, now, True{}), sells(On{21n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(21n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(21n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(21n), [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{21n}), True{}, now, True{}), sells(On{21n})} : G.After}
        {==}))
    case True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(21n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{21n}), False{}, now, True{}), sells(On{21n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(21n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(21n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(21n), [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{21n}), False{}, now, True{}), sells(On{21n})} : G.After}
        {==}))
    case False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(21n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{21n}), True{}, now, True{}), sells(On{21n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(21n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(21n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(21n), [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{21n}), True{}, now, True{}), sells(On{21n})} : G.After}
        {==}))
    case False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(21n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{21n}), False{}, now, True{}), sells(On{21n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(21n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(21n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(21n), [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{21n}), False{}, now, True{}), sells(On{21n})} : G.After}
        {==}))

def going_22(fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{22n}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{22n}), woke, now, True{}), sells(On{22n})} : G.After}:
  match fire woke:
    case True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(22n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{22n}), True{}, now, True{}), sells(On{22n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(22n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(22n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(22n), [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{22n}), True{}, now, True{}), sells(On{22n})} : G.After}
        {==}))
    case True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(22n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{22n}), False{}, now, True{}), sells(On{22n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(22n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(22n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(22n), [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{22n}), False{}, now, True{}), sells(On{22n})} : G.After}
        {==}))
    case False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(22n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{22n}), True{}, now, True{}), sells(On{22n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(22n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(22n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(22n), [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{22n}), True{}, now, True{}), sells(On{22n})} : G.After}
        {==}))
    case False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(22n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{22n}), False{}, now, True{}), sells(On{22n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(22n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(22n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(22n), [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{22n}), False{}, now, True{}), sells(On{22n})} : G.After}
        {==}))

def going_23(fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{23n}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{23n}), woke, now, True{}), sells(On{23n})} : G.After}:
  match fire woke:
    case True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(23n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{23n}), True{}, now, True{}), sells(On{23n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(23n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(23n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(23n), [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{23n}), True{}, now, True{}), sells(On{23n})} : G.After}
        {==}))
    case True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(23n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{23n}), False{}, now, True{}), sells(On{23n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(23n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(23n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(23n), [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{23n}), False{}, now, True{}), sells(On{23n})} : G.After}
        {==}))
    case False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(23n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{23n}), True{}, now, True{}), sells(On{23n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(23n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(23n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(23n), [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{23n}), True{}, now, True{}), sells(On{23n})} : G.After}
        {==}))
    case False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(23n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{23n}), False{}, now, True{}), sells(On{23n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(23n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(23n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(23n), [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{23n}), False{}, now, True{}), sells(On{23n})} : G.After}
        {==}))

def going_24(fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{24n}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{24n}), woke, now, True{}), sells(On{24n})} : G.After}:
  match fire woke:
    case True{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(24n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{24n}), True{}, now, True{}), sells(On{24n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(24n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(24n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(24n), [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{24n}), True{}, now, True{}), sells(On{24n})} : G.After}
        {==}))
    case True{} False{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(24n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{24n}), False{}, now, True{}), sells(On{24n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{True{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(24n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(24n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(True{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(24n), [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{24n}), False{}, now, True{}), sells(On{24n})} : G.After}
        {==}))
    case False{} True{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(24n), [4n, 2n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{24n}), True{}, now, True{}), sells(On{24n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(24n)), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(24n)), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(24n), [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{24n}), True{}, now, True{}), sells(On{24n})} : G.After}
        {==}))
    case False{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), laid(24n), [2n, 4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{24n}), False{}, now, True{}), sells(On{24n})}, e,
        (%Equal.sym(G.Work, second(True{}, B.Tick{False{}, beat, tock, True{}}, z, o, p, turn, G.Work{pair(z, o, C.cut(C.stepped(z, p)), p, M.ones(turn), seat(turn, o), laid(24n)), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, o, C.cut(C.stepped(z, p)), C.cut(C.stepped(z, p)), M.ones(turn), seat(turn, o), laid(24n)), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, seconded(False{}, beat, tock, z, o, p, turn, C.cut(C.stepped(z, p)), M.ones(turn), laid(24n), [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, o, now, _) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{24n}), False{}, now, True{}), sells(On{24n})} : G.After}
        {==}))

def going_on(+i: Nat, +fire: Bool, +woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}, +le: T.Le(i, 24n)) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{i}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{i}), woke, now, True{}), sells(On{i})} : G.After}:
  match i:
    case 0n:
      going_0(fire, woke, beat, tock, z, o, now, p, turn, e)
    case 1n:
      going_1(fire, woke, beat, tock, z, o, now, p, turn, e)
    case 2n:
      going_2(fire, woke, beat, tock, z, o, now, p, turn, e)
    case 3n:
      going_3(fire, woke, beat, tock, z, o, now, p, turn, e)
    case 4n:
      going_4(fire, woke, beat, tock, z, o, now, p, turn, e)
    case 5n:
      going_5(fire, woke, beat, tock, z, o, now, p, turn, e)
    case 6n:
      going_6(fire, woke, beat, tock, z, o, now, p, turn, e)
    case 7n:
      going_7(fire, woke, beat, tock, z, o, now, p, turn, e)
    case 8n:
      going_8(fire, woke, beat, tock, z, o, now, p, turn, e)
    case 9n:
      going_9(fire, woke, beat, tock, z, o, now, p, turn, e)
    case 10n:
      going_10(fire, woke, beat, tock, z, o, now, p, turn, e)
    case 11n:
      going_11(fire, woke, beat, tock, z, o, now, p, turn, e)
    case 12n:
      going_12(fire, woke, beat, tock, z, o, now, p, turn, e)
    case 13n:
      going_13(fire, woke, beat, tock, z, o, now, p, turn, e)
    case 14n:
      going_14(fire, woke, beat, tock, z, o, now, p, turn, e)
    case 15n:
      going_15(fire, woke, beat, tock, z, o, now, p, turn, e)
    case 16n:
      going_16(fire, woke, beat, tock, z, o, now, p, turn, e)
    case 17n:
      going_17(fire, woke, beat, tock, z, o, now, p, turn, e)
    case 18n:
      going_18(fire, woke, beat, tock, z, o, now, p, turn, e)
    case 19n:
      going_19(fire, woke, beat, tock, z, o, now, p, turn, e)
    case 20n:
      going_20(fire, woke, beat, tock, z, o, now, p, turn, e)
    case 21n:
      going_21(fire, woke, beat, tock, z, o, now, p, turn, e)
    case 22n:
      going_22(fire, woke, beat, tock, z, o, now, p, turn, e)
    case 23n:
      going_23(fire, woke, beat, tock, z, o, now, p, turn, e)
    case 24n:
      going_24(fire, woke, beat, tock, z, o, now, p, turn, e)
    case 25n++i:
      Empty.absurd({then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{25n+i}, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(On{25n+i}), woke, now, True{}), sells(On{25n+i})} : G.After}, M.clash(le))

def goes(ph: Ph, +j: Nat, fire: Bool, +beat: Bool, +tock: Bool, +woke: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, +turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}, fit: Fits(ph, j)) -> {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, ph, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(ph), woke, now, True{}), sells(ph)} : G.After}:
  match ph fire:
    case On{+i} +fire:
      (le, more) = fit
      going_on(i, fire, woke, beat, tock, z, o, now, p, turn, e, le)
    case Off{+nap} +fire:
      dozing(Nat.is_eq(1n+nap, 60n), nap, fire, woke, beat, tock, z, o, now, p, turn, e, fit, {==})
    case Asleep{} True{}:
      both(True{}, True{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), belt(Asleep{}), [4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, Asleep{}, woke, now, True{}), 0n}, e, {==})
    case Asleep{} False{}:
      both(True{}, False{}, beat, tock, z, o, p, turn, now, C.cut(C.stepped(z, p)), M.ones(turn), belt(Asleep{}), [4n], G.After{state(z, o, C.cut(C.stepped(z, p)), turn, Asleep{}, woke, now, True{}), 0n}, e, {==})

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

# Each maker's turn when its craft ends, by itself, or the kernel runs out of steps.
def begun_ttt(+beat: Bool, +tock: Bool, +woke: Bool, +z: C.Pod, +o: Bool, +p: U32, +nap: Nat) -> {cooked(False{}, B.Tick{True{}, beat, tock, True{}}, z, True{}, p, True{}, Off{nap}, woke) == G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(Nat.is_eq(nap, 60n), 2n, after(woke)), 0n, False{}, False{}} : G.Work}:
  {==}

def woken_ttt(+beat: Bool, +tock: Bool, +woke: Bool, +z: C.Pod, +o: Bool, +p: U32) -> {cooked(False{}, B.Tick{True{}, beat, tock, True{}}, z, True{}, p, True{}, Asleep{}, woke) == G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}} : G.Work}:
  {==}

def filled_ttt(+beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +p: U32, +more: +List<Nat>) -> {second(False{}, B.Tick{True{}, beat, tock, True{}}, z, True{}, p, True{}, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> more, 0n, False{}, False{}}) == G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], more, 0n, False{}, False{}} : G.Work}:
  {==}

def begun_ttf(+beat: Bool, +tock: Bool, +woke: Bool, +z: C.Pod, +o: Bool, +p: U32, +nap: Nat) -> {cooked(False{}, B.Tick{True{}, beat, tock, True{}}, z, False{}, p, True{}, Off{nap}, woke) == G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(Nat.is_eq(nap, 60n), 2n, after(woke)), 0n, False{}, False{}} : G.Work}:
  {==}

def woken_ttf(+beat: Bool, +tock: Bool, +woke: Bool, +z: C.Pod, +o: Bool, +p: U32) -> {cooked(False{}, B.Tick{True{}, beat, tock, True{}}, z, False{}, p, True{}, Asleep{}, woke) == G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}} : G.Work}:
  {==}

def filled_ttf(+beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +p: U32, +more: +List<Nat>) -> {second(False{}, B.Tick{True{}, beat, tock, True{}}, z, False{}, p, True{}, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> more, 0n, False{}, False{}}) == G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], more, 0n, False{}, False{}} : G.Work}:
  {==}

def begun_tft(+beat: Bool, +tock: Bool, +woke: Bool, +z: C.Pod, +o: Bool, +p: U32, +nap: Nat) -> {cooked(False{}, B.Tick{True{}, beat, tock, True{}}, z, True{}, p, False{}, Off{nap}, woke) == G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(Nat.is_eq(nap, 60n), 2n, after(woke)), 0n, False{}, False{}} : G.Work}:
  {==}

def woken_tft(+beat: Bool, +tock: Bool, +woke: Bool, +z: C.Pod, +o: Bool, +p: U32) -> {cooked(False{}, B.Tick{True{}, beat, tock, True{}}, z, True{}, p, False{}, Asleep{}, woke) == G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}} : G.Work}:
  {==}

def filled_tft(+beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +p: U32, +more: +List<Nat>) -> {second(False{}, B.Tick{True{}, beat, tock, True{}}, z, True{}, p, False{}, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> more, 0n, False{}, False{}}) == G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], more, 0n, False{}, False{}} : G.Work}:
  {==}

def begun_tff(+beat: Bool, +tock: Bool, +woke: Bool, +z: C.Pod, +o: Bool, +p: U32, +nap: Nat) -> {cooked(False{}, B.Tick{True{}, beat, tock, True{}}, z, False{}, p, False{}, Off{nap}, woke) == G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(Nat.is_eq(nap, 60n), 2n, after(woke)), 0n, False{}, False{}} : G.Work}:
  {==}

def woken_tff(+beat: Bool, +tock: Bool, +woke: Bool, +z: C.Pod, +o: Bool, +p: U32) -> {cooked(False{}, B.Tick{True{}, beat, tock, True{}}, z, False{}, p, False{}, Asleep{}, woke) == G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}} : G.Work}:
  {==}

def filled_tff(+beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +p: U32, +more: +List<Nat>) -> {second(False{}, B.Tick{True{}, beat, tock, True{}}, z, False{}, p, False{}, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> more, 0n, False{}, False{}}) == G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], more, 0n, False{}, False{}} : G.Work}:
  {==}

def begun_ftt(+beat: Bool, +tock: Bool, +woke: Bool, +z: C.Pod, +o: Bool, +p: U32, +nap: Nat) -> {cooked(False{}, B.Tick{False{}, beat, tock, True{}}, z, True{}, p, True{}, Off{nap}, woke) == G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(Nat.is_eq(nap, 60n), 2n, after(woke)), 0n, False{}, False{}} : G.Work}:
  {==}

def woken_ftt(+beat: Bool, +tock: Bool, +woke: Bool, +z: C.Pod, +o: Bool, +p: U32) -> {cooked(False{}, B.Tick{False{}, beat, tock, True{}}, z, True{}, p, True{}, Asleep{}, woke) == G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}} : G.Work}:
  {==}

def filled_ftt(+beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +p: U32, +more: +List<Nat>) -> {second(False{}, B.Tick{False{}, beat, tock, True{}}, z, True{}, p, True{}, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> more, 0n, False{}, False{}}) == G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], more, 0n, False{}, False{}} : G.Work}:
  {==}

def begun_ftf(+beat: Bool, +tock: Bool, +woke: Bool, +z: C.Pod, +o: Bool, +p: U32, +nap: Nat) -> {cooked(False{}, B.Tick{False{}, beat, tock, True{}}, z, False{}, p, True{}, Off{nap}, woke) == G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(Nat.is_eq(nap, 60n), 2n, after(woke)), 0n, False{}, False{}} : G.Work}:
  {==}

def woken_ftf(+beat: Bool, +tock: Bool, +woke: Bool, +z: C.Pod, +o: Bool, +p: U32) -> {cooked(False{}, B.Tick{False{}, beat, tock, True{}}, z, False{}, p, True{}, Asleep{}, woke) == G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}} : G.Work}:
  {==}

def filled_ftf(+beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +p: U32, +more: +List<Nat>) -> {second(False{}, B.Tick{False{}, beat, tock, True{}}, z, False{}, p, True{}, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> more, 0n, False{}, False{}}) == G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], more, 0n, False{}, False{}} : G.Work}:
  {==}

def begun_fft(+beat: Bool, +tock: Bool, +woke: Bool, +z: C.Pod, +o: Bool, +p: U32, +nap: Nat) -> {cooked(False{}, B.Tick{False{}, beat, tock, True{}}, z, True{}, p, False{}, Off{nap}, woke) == G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(Nat.is_eq(nap, 60n), 2n, after(woke)), 0n, False{}, False{}} : G.Work}:
  {==}

def woken_fft(+beat: Bool, +tock: Bool, +woke: Bool, +z: C.Pod, +o: Bool, +p: U32) -> {cooked(False{}, B.Tick{False{}, beat, tock, True{}}, z, True{}, p, False{}, Asleep{}, woke) == G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}} : G.Work}:
  {==}

def filled_fft(+beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +p: U32, +more: +List<Nat>) -> {second(False{}, B.Tick{False{}, beat, tock, True{}}, z, True{}, p, False{}, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> more, 0n, False{}, False{}}) == G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], more, 0n, False{}, False{}} : G.Work}:
  {==}

def begun_fff(+beat: Bool, +tock: Bool, +woke: Bool, +z: C.Pod, +o: Bool, +p: U32, +nap: Nat) -> {cooked(False{}, B.Tick{False{}, beat, tock, True{}}, z, False{}, p, False{}, Off{nap}, woke) == G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(Nat.is_eq(nap, 60n), 2n, after(woke)), 0n, False{}, False{}} : G.Work}:
  {==}

def woken_fff(+beat: Bool, +tock: Bool, +woke: Bool, +z: C.Pod, +o: Bool, +p: U32) -> {cooked(False{}, B.Tick{False{}, beat, tock, True{}}, z, False{}, p, False{}, Asleep{}, woke) == G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}} : G.Work}:
  {==}

def filled_fff(+beat: Bool, +tock: Bool, +z: C.Pod, +o: Bool, +p: U32, +more: +List<Nat>) -> {second(False{}, B.Tick{False{}, beat, tock, True{}}, z, False{}, p, False{}, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> more, 0n, False{}, False{}}) == G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], more, 0n, False{}, False{}} : G.Work}:
  {==}

def ends(ph: Ph, fire: Bool, +beat: Bool, +tock: Bool, woke: Bool, +z: C.Pod, +o: Bool, +now: Nat, +p: U32, turn: Bool, +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == False{} : Bool}, bare: Bare(ph)) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(False{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, ph, woke)) == G.After{state(z, o, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, woken(ph, woke), now, True{}), 0n} : G.After}:
  match ph fire woke o turn:
    case On{i} fire woke o turn:
      Empty.absurd({then(B.Tick{fire, beat, tock, True{}}, z, o, now, cooked(False{}, B.Tick{fire, beat, tock, True{}}, z, o, p, turn, On{i}, woke)) == G.After{state(z, o, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, woke, now, True{}), 0n} : G.After}, A.true_false(bare))
    case Off{+nap} True{} True{} True{} True{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{True{}, beat, tock, True{}}, z, True{}, p, True{}, Off{nap}, True{}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(Nat.is_eq(nap, 60n), 2n, after(True{})), 0n, False{}, False{}}, begun_ttt(beat, tock, True{}, z, True{}, p, nap)) : {then(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) : {then(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(_, 2n, after(True{})), 0n, False{}, False{}}) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, True{}, beat, tock, z, True{}, p, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [4n, 2n], G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{True{}, beat, tock, True{}}, z, True{}, p, True{}, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, filled_ttt(beat, tock, z, True{}, p, [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
        rolled_last(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Off{+nap} True{} True{} False{} True{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{True{}, beat, tock, True{}}, z, False{}, p, True{}, Off{nap}, True{}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(Nat.is_eq(nap, 60n), 2n, after(True{})), 0n, False{}, False{}}, begun_ttf(beat, tock, True{}, z, False{}, p, nap)) : {then(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) : {then(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(_, 2n, after(True{})), 0n, False{}, False{}}) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, True{}, beat, tock, z, False{}, p, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [4n, 2n], G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{True{}, beat, tock, True{}}, z, False{}, p, True{}, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, filled_ttf(beat, tock, z, False{}, p, [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
        rolled_last(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Off{+nap} True{} True{} True{} False{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{True{}, beat, tock, True{}}, z, True{}, p, False{}, Off{nap}, True{}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(Nat.is_eq(nap, 60n), 2n, after(True{})), 0n, False{}, False{}}, begun_tft(beat, tock, True{}, z, True{}, p, nap)) : {then(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) : {then(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(_, 2n, after(True{})), 0n, False{}, False{}}) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, True{}, beat, tock, z, True{}, p, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [4n, 2n], G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{True{}, beat, tock, True{}}, z, True{}, p, False{}, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, filled_tft(beat, tock, z, True{}, p, [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
        rolled_last(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Off{+nap} True{} True{} False{} False{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{True{}, beat, tock, True{}}, z, False{}, p, False{}, Off{nap}, True{}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(Nat.is_eq(nap, 60n), 2n, after(True{})), 0n, False{}, False{}}, begun_tff(beat, tock, True{}, z, False{}, p, nap)) : {then(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) : {then(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(_, 2n, after(True{})), 0n, False{}, False{}}) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, True{}, beat, tock, z, False{}, p, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [4n, 2n], G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{True{}, beat, tock, True{}}, z, False{}, p, False{}, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, filled_tff(beat, tock, z, False{}, p, [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
        rolled_last(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Off{+nap} True{} False{} True{} True{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{True{}, beat, tock, True{}}, z, True{}, p, True{}, Off{nap}, False{}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(Nat.is_eq(nap, 60n), 2n, after(False{})), 0n, False{}, False{}}, begun_ttt(beat, tock, False{}, z, True{}, p, nap)) : {then(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) : {then(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(_, 2n, after(False{})), 0n, False{}, False{}}) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
      both(False{}, True{}, beat, tock, z, True{}, p, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [2n, 4n], G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{True{}, beat, tock, True{}}, z, True{}, p, True{}, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, filled_ttt(beat, tock, z, True{}, p, [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
        rolled_first(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Off{+nap} True{} False{} False{} True{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{True{}, beat, tock, True{}}, z, False{}, p, True{}, Off{nap}, False{}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(Nat.is_eq(nap, 60n), 2n, after(False{})), 0n, False{}, False{}}, begun_ttf(beat, tock, False{}, z, False{}, p, nap)) : {then(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) : {then(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(_, 2n, after(False{})), 0n, False{}, False{}}) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
      both(False{}, True{}, beat, tock, z, False{}, p, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [2n, 4n], G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{True{}, beat, tock, True{}}, z, False{}, p, True{}, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, filled_ttf(beat, tock, z, False{}, p, [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
        rolled_first(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Off{+nap} True{} False{} True{} False{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{True{}, beat, tock, True{}}, z, True{}, p, False{}, Off{nap}, False{}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(Nat.is_eq(nap, 60n), 2n, after(False{})), 0n, False{}, False{}}, begun_tft(beat, tock, False{}, z, True{}, p, nap)) : {then(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) : {then(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(_, 2n, after(False{})), 0n, False{}, False{}}) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
      both(False{}, True{}, beat, tock, z, True{}, p, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [2n, 4n], G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{True{}, beat, tock, True{}}, z, True{}, p, False{}, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, filled_tft(beat, tock, z, True{}, p, [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
        rolled_first(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Off{+nap} True{} False{} False{} False{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{True{}, beat, tock, True{}}, z, False{}, p, False{}, Off{nap}, False{}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(Nat.is_eq(nap, 60n), 2n, after(False{})), 0n, False{}, False{}}, begun_tff(beat, tock, False{}, z, False{}, p, nap)) : {then(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) : {then(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(_, 2n, after(False{})), 0n, False{}, False{}}) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
      both(False{}, True{}, beat, tock, z, False{}, p, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [2n, 4n], G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{True{}, beat, tock, True{}}, z, False{}, p, False{}, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, filled_tff(beat, tock, z, False{}, p, [2n, 4n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
        rolled_first(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Off{+nap} False{} True{} True{} True{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{False{}, beat, tock, True{}}, z, True{}, p, True{}, Off{nap}, True{}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(Nat.is_eq(nap, 60n), 2n, after(True{})), 0n, False{}, False{}}, begun_ftt(beat, tock, True{}, z, True{}, p, nap)) : {then(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) : {then(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(_, 2n, after(True{})), 0n, False{}, False{}}) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, False{}, beat, tock, z, True{}, p, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [4n, 2n], G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{False{}, beat, tock, True{}}, z, True{}, p, True{}, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, filled_ftt(beat, tock, z, True{}, p, [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
        rolled_last(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Off{+nap} False{} True{} False{} True{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{False{}, beat, tock, True{}}, z, False{}, p, True{}, Off{nap}, True{}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(Nat.is_eq(nap, 60n), 2n, after(True{})), 0n, False{}, False{}}, begun_ftf(beat, tock, True{}, z, False{}, p, nap)) : {then(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) : {then(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(_, 2n, after(True{})), 0n, False{}, False{}}) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, False{}, beat, tock, z, False{}, p, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [4n, 2n], G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{False{}, beat, tock, True{}}, z, False{}, p, True{}, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, filled_ftf(beat, tock, z, False{}, p, [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
        rolled_last(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Off{+nap} False{} True{} True{} False{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{False{}, beat, tock, True{}}, z, True{}, p, False{}, Off{nap}, True{}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(Nat.is_eq(nap, 60n), 2n, after(True{})), 0n, False{}, False{}}, begun_fft(beat, tock, True{}, z, True{}, p, nap)) : {then(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) : {then(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(_, 2n, after(True{})), 0n, False{}, False{}}) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, False{}, beat, tock, z, True{}, p, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [4n, 2n], G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{False{}, beat, tock, True{}}, z, True{}, p, False{}, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, filled_fft(beat, tock, z, True{}, p, [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
        rolled_last(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Off{+nap} False{} True{} False{} False{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{False{}, beat, tock, True{}}, z, False{}, p, False{}, Off{nap}, True{}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(Nat.is_eq(nap, 60n), 2n, after(True{})), 0n, False{}, False{}}, begun_fff(beat, tock, True{}, z, False{}, p, nap)) : {then(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) : {then(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(_, 2n, after(True{})), 0n, False{}, False{}}) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, False{}, beat, tock, z, False{}, p, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [4n, 2n], G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{False{}, beat, tock, True{}}, z, False{}, p, False{}, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, filled_fff(beat, tock, z, False{}, p, [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
        rolled_last(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Off{+nap} False{} False{} True{} True{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{False{}, beat, tock, True{}}, z, True{}, p, True{}, Off{nap}, False{}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(Nat.is_eq(nap, 60n), 2n, after(False{})), 0n, False{}, False{}}, begun_ftt(beat, tock, False{}, z, True{}, p, nap)) : {then(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) : {then(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(_, 2n, after(False{})), 0n, False{}, False{}}) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
      both(False{}, False{}, beat, tock, z, True{}, p, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [2n, 4n], G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{False{}, beat, tock, True{}}, z, True{}, p, True{}, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, filled_ftt(beat, tock, z, True{}, p, [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
        rolled_first(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Off{+nap} False{} False{} False{} True{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{False{}, beat, tock, True{}}, z, False{}, p, True{}, Off{nap}, False{}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(Nat.is_eq(nap, 60n), 2n, after(False{})), 0n, False{}, False{}}, begun_ftf(beat, tock, False{}, z, False{}, p, nap)) : {then(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) : {then(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(_, 2n, after(False{})), 0n, False{}, False{}}) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
      both(False{}, False{}, beat, tock, z, False{}, p, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [2n, 4n], G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{False{}, beat, tock, True{}}, z, False{}, p, True{}, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, filled_ftf(beat, tock, z, False{}, p, [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
        rolled_first(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Off{+nap} False{} False{} True{} False{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{False{}, beat, tock, True{}}, z, True{}, p, False{}, Off{nap}, False{}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(Nat.is_eq(nap, 60n), 2n, after(False{})), 0n, False{}, False{}}, begun_fft(beat, tock, False{}, z, True{}, p, nap)) : {then(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) : {then(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(_, 2n, after(False{})), 0n, False{}, False{}}) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
      both(False{}, False{}, beat, tock, z, True{}, p, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [2n, 4n], G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{False{}, beat, tock, True{}}, z, True{}, p, False{}, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, filled_fft(beat, tock, z, True{}, p, [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
        rolled_first(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Off{+nap} False{} False{} False{} False{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{False{}, beat, tock, True{}}, z, False{}, p, False{}, Off{nap}, False{}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(Nat.is_eq(nap, 60n), 2n, after(False{})), 0n, False{}, False{}}, begun_fff(beat, tock, False{}, z, False{}, p, nap)) : {then(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) : {then(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], M.wake(_, 2n, after(False{})), 0n, False{}, False{}}) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
      both(False{}, False{}, beat, tock, z, False{}, p, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [2n, 4n], G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{False{}, beat, tock, True{}}, z, False{}, p, False{}, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [2n, 4n], 0n, False{}, False{}}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [2n, 4n], 0n, False{}, False{}}, filled_fff(beat, tock, z, False{}, p, [2n, 4n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
        rolled_first(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Asleep{} True{} True{} True{} True{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{True{}, beat, tock, True{}}, z, True{}, p, True{}, Asleep{}, True{}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}}, woken_ttt(beat, tock, True{}, z, True{}, p)) : {then(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, True{}, beat, tock, z, True{}, p, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [4n, 2n], G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{True{}, beat, tock, True{}}, z, True{}, p, True{}, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, filled_ttt(beat, tock, z, True{}, p, [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
        rolled_last(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Asleep{} True{} True{} False{} True{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{True{}, beat, tock, True{}}, z, False{}, p, True{}, Asleep{}, True{}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}}, woken_ttf(beat, tock, True{}, z, False{}, p)) : {then(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, True{}, beat, tock, z, False{}, p, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [4n, 2n], G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{True{}, beat, tock, True{}}, z, False{}, p, True{}, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, filled_ttf(beat, tock, z, False{}, p, [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
        rolled_last(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Asleep{} True{} True{} True{} False{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{True{}, beat, tock, True{}}, z, True{}, p, False{}, Asleep{}, True{}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}}, woken_tft(beat, tock, True{}, z, True{}, p)) : {then(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, True{}, beat, tock, z, True{}, p, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [4n, 2n], G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{True{}, beat, tock, True{}}, z, True{}, p, False{}, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, filled_tft(beat, tock, z, True{}, p, [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
        rolled_last(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Asleep{} True{} True{} False{} False{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{True{}, beat, tock, True{}}, z, False{}, p, False{}, Asleep{}, True{}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}}, woken_tff(beat, tock, True{}, z, False{}, p)) : {then(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, True{}, beat, tock, z, False{}, p, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [4n, 2n], G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{True{}, beat, tock, True{}}, z, False{}, p, False{}, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, filled_tff(beat, tock, z, False{}, p, [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
        rolled_last(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Asleep{} True{} False{} True{} True{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{True{}, beat, tock, True{}}, z, True{}, p, True{}, Asleep{}, False{}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}}, woken_ttt(beat, tock, False{}, z, True{}, p)) : {then(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, True{}, beat, tock, z, True{}, p, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [4n, 2n], G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{True{}, beat, tock, True{}}, z, True{}, p, True{}, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, filled_ttt(beat, tock, z, True{}, p, [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
        rolled_last(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Asleep{} True{} False{} False{} True{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{True{}, beat, tock, True{}}, z, False{}, p, True{}, Asleep{}, False{}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}}, woken_ttf(beat, tock, False{}, z, False{}, p)) : {then(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, True{}, beat, tock, z, False{}, p, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [4n, 2n], G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{True{}, beat, tock, True{}}, z, False{}, p, True{}, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, filled_ttf(beat, tock, z, False{}, p, [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
        rolled_last(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Asleep{} True{} False{} True{} False{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{True{}, beat, tock, True{}}, z, True{}, p, False{}, Asleep{}, False{}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}}, woken_tft(beat, tock, False{}, z, True{}, p)) : {then(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, True{}, beat, tock, z, True{}, p, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [4n, 2n], G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{True{}, beat, tock, True{}}, z, True{}, p, False{}, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, filled_tft(beat, tock, z, True{}, p, [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
        rolled_last(B.Tick{True{}, beat, tock, True{}}, z, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Asleep{} True{} False{} False{} False{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{True{}, beat, tock, True{}}, z, False{}, p, False{}, Asleep{}, False{}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}}, woken_tff(beat, tock, False{}, z, False{}, p)) : {then(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, True{}, beat, tock, z, False{}, p, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [4n, 2n], G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{True{}, beat, tock, True{}}, z, False{}, p, False{}, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, filled_tff(beat, tock, z, False{}, p, [4n, 2n])) : {late(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
        rolled_last(B.Tick{True{}, beat, tock, True{}}, z, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Asleep{} False{} True{} True{} True{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{False{}, beat, tock, True{}}, z, True{}, p, True{}, Asleep{}, True{}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}}, woken_ftt(beat, tock, True{}, z, True{}, p)) : {then(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, False{}, beat, tock, z, True{}, p, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [4n, 2n], G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{False{}, beat, tock, True{}}, z, True{}, p, True{}, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, filled_ftt(beat, tock, z, True{}, p, [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
        rolled_last(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Asleep{} False{} True{} False{} True{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{False{}, beat, tock, True{}}, z, False{}, p, True{}, Asleep{}, True{}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}}, woken_ftf(beat, tock, True{}, z, False{}, p)) : {then(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, False{}, beat, tock, z, False{}, p, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [4n, 2n], G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{False{}, beat, tock, True{}}, z, False{}, p, True{}, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, filled_ftf(beat, tock, z, False{}, p, [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
        rolled_last(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Asleep{} False{} True{} True{} False{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{False{}, beat, tock, True{}}, z, True{}, p, False{}, Asleep{}, True{}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}}, woken_fft(beat, tock, True{}, z, True{}, p)) : {then(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, False{}, beat, tock, z, True{}, p, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [4n, 2n], G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{False{}, beat, tock, True{}}, z, True{}, p, False{}, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, filled_fft(beat, tock, z, True{}, p, [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
        rolled_last(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Asleep{} False{} True{} False{} False{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{False{}, beat, tock, True{}}, z, False{}, p, False{}, Asleep{}, True{}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}}, woken_fff(beat, tock, True{}, z, False{}, p)) : {then(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, False{}, beat, tock, z, False{}, p, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [4n, 2n], G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{False{}, beat, tock, True{}}, z, False{}, p, False{}, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, filled_fff(beat, tock, z, False{}, p, [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
        rolled_last(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Asleep{} False{} False{} True{} True{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{False{}, beat, tock, True{}}, z, True{}, p, True{}, Asleep{}, False{}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}}, woken_ftt(beat, tock, False{}, z, True{}, p)) : {then(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, False{}, beat, tock, z, True{}, p, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [4n, 2n], G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{False{}, beat, tock, True{}}, z, True{}, p, True{}, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, filled_ftt(beat, tock, z, True{}, p, [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
        rolled_last(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Asleep{} False{} False{} False{} True{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{False{}, beat, tock, True{}}, z, False{}, p, True{}, Asleep{}, False{}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}}, woken_ftf(beat, tock, False{}, z, False{}, p)) : {then(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, False{}, beat, tock, z, False{}, p, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [4n, 2n], G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{False{}, beat, tock, True{}}, z, False{}, p, True{}, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(True{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, filled_ftf(beat, tock, z, False{}, p, [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
        rolled_last(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Asleep{} False{} False{} True{} False{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{False{}, beat, tock, True{}}, z, True{}, p, False{}, Asleep{}, False{}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}}, woken_fft(beat, tock, False{}, z, True{}, p)) : {then(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, False{}, beat, tock, z, True{}, p, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [4n, 2n], G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{False{}, beat, tock, True{}}, z, True{}, p, False{}, G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, True{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, filled_fft(beat, tock, z, True{}, p, [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, _) == G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
        rolled_last(B.Tick{False{}, beat, tock, True{}}, z, True{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, True{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, True{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))
    case Asleep{} False{} False{} False{} False{}:
      %Equal.sym(G.Work, cooked(False{}, B.Tick{False{}, beat, tock, True{}}, z, False{}, p, False{}, Asleep{}, False{}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], [1n, 4n, 2n], 0n, False{}, False{}}, woken_fff(beat, tock, False{}, z, False{}, p)) : {then(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      both(False{}, False{}, beat, tock, z, False{}, p, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, [4n, 2n], G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, e,
        (%Equal.sym(G.Work, second(False{}, B.Tick{False{}, beat, tock, True{}}, z, False{}, p, False{}, G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), p, 1n, seat(False{}, False{}), G.Belt{G.One{0n, 268435456}, M.one(), 0n}), [0n], 1n <> [4n, 2n], 0n, False{}, False{}}), G.Work{pair(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}), [1n, 0n], [4n, 2n], 0n, False{}, False{}}, filled_fff(beat, tock, z, False{}, p, [4n, 2n])) : {late(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, _) == G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
        rolled_last(B.Tick{False{}, beat, tock, True{}}, z, False{}, now, C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n, seat(True{}, False{}), G.Belt{G.Two{0n, 268435456, 0n, 268435456}, M.one(), 0n}, laid(0n), G.After{state(z, False{}, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n}, 268435456, 268435456, M.one(), 287225952, 268435456, 268435456, {==}, {==}, {==}, {==}, {==}, {==}, {==})))

# ---- Both, for the law ----

def on_tick(+z: C.Pod, +o: Bool, +gauge: Nat, +p: U32, +turn: Bool, +ph: Ph, +woke: Bool, +clock: Nat, +j: Nat, +fit: Fits(ph, j), +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {G.tick(plant(z, o, gauge), state(z, o, p, turn, ph, woke, clock, True{})) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(ph), woke, B.later(clock), True{}), sells(ph)} : G.After}:
  %Equal.sym(G.After, G.tick(plant(z, o, gauge), state(z, o, p, turn, ph, woke, clock, True{})), then(B.tick_of(B.later(clock), True{}), z, o, B.later(clock), cooked(U32.is_lt(C.stepped(z, p), C.full(z)), B.tick_of(B.later(clock), True{}), z, o, p, turn, ph, woke)), opened(z, o, gauge, p, turn, ph, woke, clock)) :
    {_ == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(ph), woke, B.later(clock), True{}), sells(ph)} : G.After}
  %Equal.sym(Bool, U32.is_lt(C.stepped(z, p), C.full(z)), True{}, e) : {then(B.tick_of(B.later(clock), True{}), z, o, B.later(clock), cooked(_, B.tick_of(B.later(clock), True{}), z, o, p, turn, ph, woke)) == G.After{state(z, o, C.cut(C.stepped(z, p)), turn, next(ph), woke, B.later(clock), True{}), sells(ph)} : G.After}
  goes(ph, j, Nat.is_eq(B.rem5(B.later(clock)), 0n), Nat.is_eq(B.rem4(B.later(clock)), 0n), Nat.is_eq(B.rem2(B.later(clock)), 0n), woke, z, o, B.later(clock), p, turn, e, fit)

def over_tick(+z: C.Pod, +o: Bool, +gauge: Nat, +p: U32, +turn: Bool, +ph: Ph, +woke: Bool, +clock: Nat, +bare: Bare(ph), +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == False{} : Bool}) ->
    {G.tick(plant(z, o, gauge), state(z, o, p, turn, ph, woke, clock, True{})) == G.After{state(z, o, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, woken(ph, woke), B.later(clock), True{}), 0n} : G.After}:
  %Equal.sym(G.After, G.tick(plant(z, o, gauge), state(z, o, p, turn, ph, woke, clock, True{})), then(B.tick_of(B.later(clock), True{}), z, o, B.later(clock), cooked(U32.is_lt(C.stepped(z, p), C.full(z)), B.tick_of(B.later(clock), True{}), z, o, p, turn, ph, woke)), opened(z, o, gauge, p, turn, ph, woke, clock)) :
    {_ == G.After{state(z, o, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, woken(ph, woke), B.later(clock), True{}), 0n} : G.After}
  %Equal.sym(Bool, U32.is_lt(C.stepped(z, p), C.full(z)), False{}, e) : {then(B.tick_of(B.later(clock), True{}), z, o, B.later(clock), cooked(_, B.tick_of(B.later(clock), True{}), z, o, p, turn, ph, woke)) == G.After{state(z, o, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, woken(ph, woke), B.later(clock), True{}), 0n} : G.After}
  ends(ph, Nat.is_eq(B.rem5(B.later(clock)), 0n), Nat.is_eq(B.rem4(B.later(clock)), 0n), Nat.is_eq(B.rem2(B.later(clock)), 0n), woke, z, o, B.later(clock), p, turn, e, bare)

# The first tick, before there is power: nothing happens.
def first_tick(+z: C.Pod, +o: Bool, +gauge: Nat) -> {G.tick(plant(z, o, gauge), state(z, o, 0, False{}, Off{0n}, False{}, 0n, False{})) == G.After{state(z, o, 0, False{}, Off{1n}, False{}, 1n, True{}), 0n} : G.After}:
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
