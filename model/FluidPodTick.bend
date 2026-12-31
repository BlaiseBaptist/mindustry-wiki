import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FluidPodClock.bend as C
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PressClock.bend as K
import ./Timing.bend as T

# One tick of the print with one maker that takes no item (coal centrifuge,
# cultivator) and a conveyor that takes its items out. An item needs 15 ticks to
# leave the belt, and no craft ends within 14 of the one before.
# Written by explore/fluids/proof/pre.py from podtick.src.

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

def near() -> +List<B.Way>:
  [B.Way{1n, Game.East{}}]

def parts(+z: C.Pod) -> +List<G.Part>:
  [G.Oven{True{}, True{}, C.gain(z), C.full(z), near()}, G.Track{18790482, False{}, Game.North{}, Some{3n}, False{}}, G.Fixed{}, G.Sink{0n}]

# The belt: an item i ticks after it was laid, empty for nap ticks, or asleep.
type Ph is Data:
  On{i: Nat}
  Off{nap: Nat}
  Asleep{}

def spots() -> +List<U32>:
  [287225952, 306016448, 324806944, 343597440, 362387936, 381178432, 399968928, 418759424, 437549920, 456340416, 475130912, 493921408, 512711904, 531502400]

def belt(ph: Ph) -> G.Cell:
  match ph:
    case On{+i}:
      G.Belt{G.One{0n, K.at(spots(), i)}, K.at(spots(), i), 0n}
    case Off{nap}:
      G.Belt{G.Empty{}, M.one(), nap}
    case Asleep{}:
      G.Belt{G.Empty{}, M.one(), 60n}

# Once the belt has slept its turn comes last.
def row(woke: Bool) -> +List<Nat>:
  match woke:
    case False{}:
      [0n, 1n, 3n]
    case True{}:
      [0n, 3n, 1n]

def order(ph: Ph, woke: Bool) -> +List<Nat>:
  match ph:
    case On{i}:
      row(woke)
    case Off{nap}:
      row(woke)
    case Asleep{}:
      [0n, 3n]

def cells(+z: C.Pod, +p: U32, turn: Bool, ph: Ph) -> +List<G.Cell>:
  [G.Craft{maker(z), [0n], p, M.ones(turn)}, belt(ph), G.Still{}, G.Still{}]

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
      gone(Nat.is_eq(i, 13n), i)
    case Off{+nap}:
      nodded(Nat.is_eq(1n+nap, 60n), nap)
    case Asleep{}:
      Asleep{}

def sells(ph: Ph) -> Nat:
  match ph:
    case On{i}:
      M.ones(Nat.is_eq(i, 13n))
    case o:
      0n

# j: the ticks in which no craft ends.
def Fits(ph: Ph, +j: Nat) -> Data:
  match ph:
    case On{+i}:
      M.Both(T.Le(i, 13n), T.Le(14n, Nat.add(i, j)))
    case Off{+nap}:
      M.Yes(Nat.is_lt(nap, 60n))
    case Asleep{}:
      Unit

# ---- The tick with the end of a craft left open ----

def after(woke: Bool) -> +List<Nat>:
  match woke:
    case False{}:
      [1n, 3n]
    case True{}:
      [3n, 1n]

# Who comes after the maker.
def rest(ph: Ph, woke: Bool) -> +List<Nat>:
  match ph:
    case On{i}:
      after(woke)
    case Off{nap}:
      after(woke)
    case Asleep{}:
      [3n]

# go: this tick doesn't end the craft.
def cooked(go: Bool, +t: B.Tick, +z: C.Pod, +p: U32, +turn: Bool, +ph: Ph, +woke: Bool) -> G.Work:
  G.settle(0n, G.dump(B.fire_of(t), parts(z), t, 0n, near(), G.heat(go, maker(z), [0n], C.stepped(z, p), C.full(z), M.ones(turn), parts(z), t, 0n, near(),
    G.Work{cells(z, p, turn, ph), [], rest(ph, woke), 0n, False{}, False{}})))

def then(+t: B.Tick, +z: C.Pod, now: Nat, w: G.Work) -> G.After:
  G.close(G.Pour{[], G.run(15n, parts(z), t, w)}, now, False{})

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
  G.settle(1n, G.Moved{G.Belt{G.Empty{}, M.one(), nap}, w})

def nods(g: Bool, +nap: Nat, +w: G.Work, +a: {Nat.is_lt(nap, 60n) == True{} : Bool}, +b: {Nat.is_eq(1n+nap, 60n) == g : Bool}) -> {lazy(M.doze(Nat.is_lt(nap, 60n), nap), w) == G.requeue(g, belt(nodded(g, nap)), 1n, w) : G.Work}:
  match g:
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, a) : {lazy(M.doze(_, nap), w) == G.requeue(True{}, belt(nodded(True{}, nap)), 1n, w) : G.Work}
      %Equal.sym(Nat, 1n+nap, 60n, A.eq_of_is_eq(1n+nap, 60n, b)) : {lazy(_, w) == G.requeue(True{}, belt(Asleep{}), 1n, w) : G.Work}
      {==}
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{}, a) : {lazy(M.doze(_, nap), w) == G.requeue(False{}, belt(nodded(False{}, nap)), 1n, w) : G.Work}
      %Equal.sym(Bool, Nat.is_eq(1n+nap, 60n), False{}, b) : {G.requeue(_, belt(Off{1n+nap}), 1n, w) == G.requeue(False{}, belt(Off{1n+nap}), 1n, w) : G.Work}
      {==}

def dozing(g: Bool, +nap: Nat, fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +now: Nat, +p: U32, +turn: Bool, +a: {Nat.is_lt(nap, 60n) == True{} : Bool}, +b: {Nat.is_eq(1n+nap, 60n) == g : Bool}) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, p, turn, Off{nap}, woke)) == G.After{state(z, C.cut(C.stepped(z, p)), turn, nodded(g, nap), woke, now, True{}), 0n} : G.After}:
  match g fire woke:
    case True{} True{} False{}:
      %Equal.sym(G.Work, lazy(M.doze(Nat.is_lt(nap, 60n), nap), G.Work{[G.Craft{maker(z), [0n], C.cut(C.stepped(z, p)), M.ones(turn)}, G.Belt{G.Empty{}, M.one(), nap}, G.Still{}, G.Still{}], [0n], [3n], 0n, False{}, False{}}), G.requeue(True{}, belt(nodded(True{}, nap)), 1n, G.Work{[G.Craft{maker(z), [0n], C.cut(C.stepped(z, p)), M.ones(turn)}, G.Belt{G.Empty{}, M.one(), nap}, G.Still{}, G.Still{}], [0n], [3n], 0n, False{}, False{}}), nods(True{}, nap, G.Work{[G.Craft{maker(z), [0n], C.cut(C.stepped(z, p)), M.ones(turn)}, G.Belt{G.Empty{}, M.one(), nap}, G.Still{}, G.Still{}], [0n], [3n], 0n, False{}, False{}}, a, b)) :
        {G.close(G.Pour{[], G.run(14n, parts(z), B.Tick{True{}, beat, tock, True{}}, _)}, now, False{}) == G.After{state(z, C.cut(C.stepped(z, p)), turn, nodded(True{}, nap), False{}, now, True{}), 0n} : G.After}
      {==}
    case False{} True{} False{}:
      %Equal.sym(G.Work, lazy(M.doze(Nat.is_lt(nap, 60n), nap), G.Work{[G.Craft{maker(z), [0n], C.cut(C.stepped(z, p)), M.ones(turn)}, G.Belt{G.Empty{}, M.one(), nap}, G.Still{}, G.Still{}], [0n], [3n], 0n, False{}, False{}}), G.requeue(False{}, belt(nodded(False{}, nap)), 1n, G.Work{[G.Craft{maker(z), [0n], C.cut(C.stepped(z, p)), M.ones(turn)}, G.Belt{G.Empty{}, M.one(), nap}, G.Still{}, G.Still{}], [0n], [3n], 0n, False{}, False{}}), nods(False{}, nap, G.Work{[G.Craft{maker(z), [0n], C.cut(C.stepped(z, p)), M.ones(turn)}, G.Belt{G.Empty{}, M.one(), nap}, G.Still{}, G.Still{}], [0n], [3n], 0n, False{}, False{}}, a, b)) :
        {G.close(G.Pour{[], G.run(14n, parts(z), B.Tick{True{}, beat, tock, True{}}, _)}, now, False{}) == G.After{state(z, C.cut(C.stepped(z, p)), turn, nodded(False{}, nap), False{}, now, True{}), 0n} : G.After}
      {==}
    case True{} True{} True{}:
      %Equal.sym(G.Work, lazy(M.doze(Nat.is_lt(nap, 60n), nap), G.Work{[G.Craft{maker(z), [0n], C.cut(C.stepped(z, p)), M.ones(turn)}, G.Belt{G.Empty{}, M.one(), nap}, G.Still{}, G.Still{}], [3n, 0n], [], 0n, False{}, False{}}), G.requeue(True{}, belt(nodded(True{}, nap)), 1n, G.Work{[G.Craft{maker(z), [0n], C.cut(C.stepped(z, p)), M.ones(turn)}, G.Belt{G.Empty{}, M.one(), nap}, G.Still{}, G.Still{}], [3n, 0n], [], 0n, False{}, False{}}), nods(True{}, nap, G.Work{[G.Craft{maker(z), [0n], C.cut(C.stepped(z, p)), M.ones(turn)}, G.Belt{G.Empty{}, M.one(), nap}, G.Still{}, G.Still{}], [3n, 0n], [], 0n, False{}, False{}}, a, b)) :
        {G.close(G.Pour{[], G.run(13n, parts(z), B.Tick{True{}, beat, tock, True{}}, _)}, now, False{}) == G.After{state(z, C.cut(C.stepped(z, p)), turn, nodded(True{}, nap), True{}, now, True{}), 0n} : G.After}
      {==}
    case False{} True{} True{}:
      %Equal.sym(G.Work, lazy(M.doze(Nat.is_lt(nap, 60n), nap), G.Work{[G.Craft{maker(z), [0n], C.cut(C.stepped(z, p)), M.ones(turn)}, G.Belt{G.Empty{}, M.one(), nap}, G.Still{}, G.Still{}], [3n, 0n], [], 0n, False{}, False{}}), G.requeue(False{}, belt(nodded(False{}, nap)), 1n, G.Work{[G.Craft{maker(z), [0n], C.cut(C.stepped(z, p)), M.ones(turn)}, G.Belt{G.Empty{}, M.one(), nap}, G.Still{}, G.Still{}], [3n, 0n], [], 0n, False{}, False{}}), nods(False{}, nap, G.Work{[G.Craft{maker(z), [0n], C.cut(C.stepped(z, p)), M.ones(turn)}, G.Belt{G.Empty{}, M.one(), nap}, G.Still{}, G.Still{}], [3n, 0n], [], 0n, False{}, False{}}, a, b)) :
        {G.close(G.Pour{[], G.run(13n, parts(z), B.Tick{True{}, beat, tock, True{}}, _)}, now, False{}) == G.After{state(z, C.cut(C.stepped(z, p)), turn, nodded(False{}, nap), True{}, now, True{}), 0n} : G.After}
      {==}
    case True{} False{} False{}:
      %Equal.sym(G.Work, lazy(M.doze(Nat.is_lt(nap, 60n), nap), G.Work{[G.Craft{maker(z), [0n], C.cut(C.stepped(z, p)), M.ones(turn)}, G.Belt{G.Empty{}, M.one(), nap}, G.Still{}, G.Still{}], [0n], [3n], 0n, False{}, False{}}), G.requeue(True{}, belt(nodded(True{}, nap)), 1n, G.Work{[G.Craft{maker(z), [0n], C.cut(C.stepped(z, p)), M.ones(turn)}, G.Belt{G.Empty{}, M.one(), nap}, G.Still{}, G.Still{}], [0n], [3n], 0n, False{}, False{}}), nods(True{}, nap, G.Work{[G.Craft{maker(z), [0n], C.cut(C.stepped(z, p)), M.ones(turn)}, G.Belt{G.Empty{}, M.one(), nap}, G.Still{}, G.Still{}], [0n], [3n], 0n, False{}, False{}}, a, b)) :
        {G.close(G.Pour{[], G.run(14n, parts(z), B.Tick{False{}, beat, tock, True{}}, _)}, now, False{}) == G.After{state(z, C.cut(C.stepped(z, p)), turn, nodded(True{}, nap), False{}, now, True{}), 0n} : G.After}
      {==}
    case False{} False{} False{}:
      %Equal.sym(G.Work, lazy(M.doze(Nat.is_lt(nap, 60n), nap), G.Work{[G.Craft{maker(z), [0n], C.cut(C.stepped(z, p)), M.ones(turn)}, G.Belt{G.Empty{}, M.one(), nap}, G.Still{}, G.Still{}], [0n], [3n], 0n, False{}, False{}}), G.requeue(False{}, belt(nodded(False{}, nap)), 1n, G.Work{[G.Craft{maker(z), [0n], C.cut(C.stepped(z, p)), M.ones(turn)}, G.Belt{G.Empty{}, M.one(), nap}, G.Still{}, G.Still{}], [0n], [3n], 0n, False{}, False{}}), nods(False{}, nap, G.Work{[G.Craft{maker(z), [0n], C.cut(C.stepped(z, p)), M.ones(turn)}, G.Belt{G.Empty{}, M.one(), nap}, G.Still{}, G.Still{}], [0n], [3n], 0n, False{}, False{}}, a, b)) :
        {G.close(G.Pour{[], G.run(14n, parts(z), B.Tick{False{}, beat, tock, True{}}, _)}, now, False{}) == G.After{state(z, C.cut(C.stepped(z, p)), turn, nodded(False{}, nap), False{}, now, True{}), 0n} : G.After}
      {==}
    case True{} False{} True{}:
      %Equal.sym(G.Work, lazy(M.doze(Nat.is_lt(nap, 60n), nap), G.Work{[G.Craft{maker(z), [0n], C.cut(C.stepped(z, p)), M.ones(turn)}, G.Belt{G.Empty{}, M.one(), nap}, G.Still{}, G.Still{}], [3n, 0n], [], 0n, False{}, False{}}), G.requeue(True{}, belt(nodded(True{}, nap)), 1n, G.Work{[G.Craft{maker(z), [0n], C.cut(C.stepped(z, p)), M.ones(turn)}, G.Belt{G.Empty{}, M.one(), nap}, G.Still{}, G.Still{}], [3n, 0n], [], 0n, False{}, False{}}), nods(True{}, nap, G.Work{[G.Craft{maker(z), [0n], C.cut(C.stepped(z, p)), M.ones(turn)}, G.Belt{G.Empty{}, M.one(), nap}, G.Still{}, G.Still{}], [3n, 0n], [], 0n, False{}, False{}}, a, b)) :
        {G.close(G.Pour{[], G.run(13n, parts(z), B.Tick{False{}, beat, tock, True{}}, _)}, now, False{}) == G.After{state(z, C.cut(C.stepped(z, p)), turn, nodded(True{}, nap), True{}, now, True{}), 0n} : G.After}
      {==}
    case False{} False{} True{}:
      %Equal.sym(G.Work, lazy(M.doze(Nat.is_lt(nap, 60n), nap), G.Work{[G.Craft{maker(z), [0n], C.cut(C.stepped(z, p)), M.ones(turn)}, G.Belt{G.Empty{}, M.one(), nap}, G.Still{}, G.Still{}], [3n, 0n], [], 0n, False{}, False{}}), G.requeue(False{}, belt(nodded(False{}, nap)), 1n, G.Work{[G.Craft{maker(z), [0n], C.cut(C.stepped(z, p)), M.ones(turn)}, G.Belt{G.Empty{}, M.one(), nap}, G.Still{}, G.Still{}], [3n, 0n], [], 0n, False{}, False{}}), nods(False{}, nap, G.Work{[G.Craft{maker(z), [0n], C.cut(C.stepped(z, p)), M.ones(turn)}, G.Belt{G.Empty{}, M.one(), nap}, G.Still{}, G.Still{}], [3n, 0n], [], 0n, False{}, False{}}, a, b)) :
        {G.close(G.Pour{[], G.run(13n, parts(z), B.Tick{False{}, beat, tock, True{}}, _)}, now, False{}) == G.After{state(z, C.cut(C.stepped(z, p)), turn, nodded(False{}, nap), True{}, now, True{}), 0n} : G.After}
      {==}

def going_on(+i: Nat, fire: Bool, woke: Bool, +beat: Bool, +tock: Bool, +z: C.Pod, +now: Nat, +p: U32, +turn: Bool, +le: T.Le(i, 13n)) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, p, turn, On{i}, woke)) == G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{i}), woke, now, True{}), sells(On{i})} : G.After}:
  match i fire woke:
    case 0n True{} False{}:
      {==}
    case 0n True{} True{}:
      {==}
    case 0n False{} False{}:
      {==}
    case 0n False{} True{}:
      {==}
    case 1n True{} False{}:
      {==}
    case 1n True{} True{}:
      {==}
    case 1n False{} False{}:
      {==}
    case 1n False{} True{}:
      {==}
    case 2n True{} False{}:
      {==}
    case 2n True{} True{}:
      {==}
    case 2n False{} False{}:
      {==}
    case 2n False{} True{}:
      {==}
    case 3n True{} False{}:
      {==}
    case 3n True{} True{}:
      {==}
    case 3n False{} False{}:
      {==}
    case 3n False{} True{}:
      {==}
    case 4n True{} False{}:
      {==}
    case 4n True{} True{}:
      {==}
    case 4n False{} False{}:
      {==}
    case 4n False{} True{}:
      {==}
    case 5n True{} False{}:
      {==}
    case 5n True{} True{}:
      {==}
    case 5n False{} False{}:
      {==}
    case 5n False{} True{}:
      {==}
    case 6n True{} False{}:
      {==}
    case 6n True{} True{}:
      {==}
    case 6n False{} False{}:
      {==}
    case 6n False{} True{}:
      {==}
    case 7n True{} False{}:
      {==}
    case 7n True{} True{}:
      {==}
    case 7n False{} False{}:
      {==}
    case 7n False{} True{}:
      {==}
    case 8n True{} False{}:
      {==}
    case 8n True{} True{}:
      {==}
    case 8n False{} False{}:
      {==}
    case 8n False{} True{}:
      {==}
    case 9n True{} False{}:
      {==}
    case 9n True{} True{}:
      {==}
    case 9n False{} False{}:
      {==}
    case 9n False{} True{}:
      {==}
    case 10n True{} False{}:
      {==}
    case 10n True{} True{}:
      {==}
    case 10n False{} False{}:
      {==}
    case 10n False{} True{}:
      {==}
    case 11n True{} False{}:
      {==}
    case 11n True{} True{}:
      {==}
    case 11n False{} False{}:
      {==}
    case 11n False{} True{}:
      {==}
    case 12n True{} False{}:
      {==}
    case 12n True{} True{}:
      {==}
    case 12n False{} False{}:
      {==}
    case 12n False{} True{}:
      {==}
    case 13n True{} False{}:
      {==}
    case 13n True{} True{}:
      {==}
    case 13n False{} False{}:
      {==}
    case 13n False{} True{}:
      {==}
    case 14n++i fire woke:
      Empty.absurd({then(B.Tick{fire, beat, tock, True{}}, z, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, p, turn, On{14n+i}, woke)) == G.After{state(z, C.cut(C.stepped(z, p)), turn, next(On{14n+i}), woke, now, True{}), sells(On{14n+i})} : G.After}, M.clash(le))

def goes(ph: Ph, +j: Nat, +fire: Bool, +beat: Bool, +tock: Bool, +woke: Bool, +z: C.Pod, +now: Nat, +p: U32, +turn: Bool, fit: Fits(ph, j)) -> {then(B.Tick{fire, beat, tock, True{}}, z, now, cooked(True{}, B.Tick{fire, beat, tock, True{}}, z, p, turn, ph, woke)) == G.After{state(z, C.cut(C.stepped(z, p)), turn, next(ph), woke, now, True{}), sells(ph)} : G.After}:
  match ph:
    case On{+i}:
      (le, more) = fit
      going_on(i, fire, woke, beat, tock, z, now, p, turn, le)
    case Off{+nap}:
      dozing(Nat.is_eq(1n+nap, 60n), nap, fire, woke, beat, tock, z, now, p, turn, fit, {==})
    case Asleep{}:
      match fire:
        case True{}:
          {==}
        case False{}:
          {==}

# ---- A tick that ends a craft: the belt is empty and takes the item ----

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
      Empty.absurd({True{} == False{} : Bool}, M.clash(A.le_trans(14n, Nat.add(i, 0n), 13n, (%o : T.Le(14n, Nat.add(i, _)); more), (%Equal.sym(Nat, Nat.add(i, 0n), i, A.add_zero(i)) : T.Le(_, 13n); le))))
    case Off{+nap}:
      not_yet(Nat.is_eq(nap, 60n), nap, {==}, fit)
    case Asleep{}:
      Unit{}

def ends(ph: Ph, fire: Bool, +beat: Bool, +tock: Bool, woke: Bool, +z: C.Pod, +now: Nat, +p: U32, turn: Bool, bare: Bare(ph)) ->
    {then(B.Tick{fire, beat, tock, True{}}, z, now, cooked(False{}, B.Tick{fire, beat, tock, True{}}, z, p, turn, ph, woke)) == G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, woken(ph, woke), now, True{}), 0n} : G.After}:
  match ph fire woke turn:
    case On{i} fire woke turn:
      Empty.absurd({then(B.Tick{fire, beat, tock, True{}}, z, now, cooked(False{}, B.Tick{fire, beat, tock, True{}}, z, p, turn, On{i}, woke)) == G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, woke, now, True{}), 0n} : G.After}, A.true_false(bare))
    case Off{+nap} True{} False{} False{}:
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) :
        {G.close(G.Pour{[], G.run(15n, parts(z), B.Tick{True{}, beat, tock, True{}}, G.Work{[G.Craft{maker(z), [0n], C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n}, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, G.Still{}, G.Still{}], [0n], M.wake(_, 1n, [1n, 3n]), 0n, False{}, False{}})}, now, False{}) == G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
      {==}
    case Off{+nap} True{} False{} True{}:
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) :
        {G.close(G.Pour{[], G.run(15n, parts(z), B.Tick{True{}, beat, tock, True{}}, G.Work{[G.Craft{maker(z), [0n], C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n}, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, G.Still{}, G.Still{}], [0n], M.wake(_, 1n, [1n, 3n]), 0n, False{}, False{}})}, now, False{}) == G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
      {==}
    case Off{+nap} True{} True{} False{}:
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) :
        {G.close(G.Pour{[], G.run(15n, parts(z), B.Tick{True{}, beat, tock, True{}}, G.Work{[G.Craft{maker(z), [0n], C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n}, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, G.Still{}, G.Still{}], [0n], M.wake(_, 1n, [3n, 1n]), 0n, False{}, False{}})}, now, False{}) == G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      {==}
    case Off{+nap} True{} True{} True{}:
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) :
        {G.close(G.Pour{[], G.run(15n, parts(z), B.Tick{True{}, beat, tock, True{}}, G.Work{[G.Craft{maker(z), [0n], C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n}, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, G.Still{}, G.Still{}], [0n], M.wake(_, 1n, [3n, 1n]), 0n, False{}, False{}})}, now, False{}) == G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      {==}
    case Off{+nap} False{} False{} False{}:
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) :
        {G.close(G.Pour{[], G.run(15n, parts(z), B.Tick{False{}, beat, tock, True{}}, G.Work{[G.Craft{maker(z), [0n], C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n}, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, G.Still{}, G.Still{}], [0n], M.wake(_, 1n, [1n, 3n]), 0n, False{}, False{}})}, now, False{}) == G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
      {==}
    case Off{+nap} False{} False{} True{}:
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) :
        {G.close(G.Pour{[], G.run(15n, parts(z), B.Tick{False{}, beat, tock, True{}}, G.Work{[G.Craft{maker(z), [0n], C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n}, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, G.Still{}, G.Still{}], [0n], M.wake(_, 1n, [1n, 3n]), 0n, False{}, False{}})}, now, False{}) == G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, False{}, now, True{}), 0n} : G.After}
      {==}
    case Off{+nap} False{} True{} False{}:
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) :
        {G.close(G.Pour{[], G.run(15n, parts(z), B.Tick{False{}, beat, tock, True{}}, G.Work{[G.Craft{maker(z), [0n], C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n}, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, G.Still{}, G.Still{}], [0n], M.wake(_, 1n, [3n, 1n]), 0n, False{}, False{}})}, now, False{}) == G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      {==}
    case Off{+nap} False{} True{} True{}:
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{}, bare) :
        {G.close(G.Pour{[], G.run(15n, parts(z), B.Tick{False{}, beat, tock, True{}}, G.Work{[G.Craft{maker(z), [0n], C.cut((C.stepped(z, p) - C.full(z) : U32)), 1n}, G.Belt{G.One{0n, 268435456}, M.one(), 0n}, G.Still{}, G.Still{}], [0n], M.wake(_, 1n, [3n, 1n]), 0n, False{}, False{}})}, now, False{}) == G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, True{}, now, True{}), 0n} : G.After}
      {==}
    case Asleep{} True{} False{} False{}:
      {==}
    case Asleep{} True{} False{} True{}:
      {==}
    case Asleep{} True{} True{} False{}:
      {==}
    case Asleep{} True{} True{} True{}:
      {==}
    case Asleep{} False{} False{} False{}:
      {==}
    case Asleep{} False{} False{} True{}:
      {==}
    case Asleep{} False{} True{} False{}:
      {==}
    case Asleep{} False{} True{} True{}:
      {==}

# ---- Both, for the law ----

def on_tick(+z: C.Pod, +gauge: Nat, +p: U32, +turn: Bool, +ph: Ph, +woke: Bool, +clock: Nat, +j: Nat, +fit: Fits(ph, j), +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == True{} : Bool}) ->
    {G.tick(plant(z, gauge), state(z, p, turn, ph, woke, clock, True{})) == G.After{state(z, C.cut(C.stepped(z, p)), turn, next(ph), woke, B.later(clock), True{}), sells(ph)} : G.After}:
  %Equal.sym(G.After, G.tick(plant(z, gauge), state(z, p, turn, ph, woke, clock, True{})), then(B.tick_of(B.later(clock), True{}), z, B.later(clock), cooked(U32.is_lt(C.stepped(z, p), C.full(z)), B.tick_of(B.later(clock), True{}), z, p, turn, ph, woke)), opened(z, gauge, p, turn, ph, woke, clock)) :
    {_ == G.After{state(z, C.cut(C.stepped(z, p)), turn, next(ph), woke, B.later(clock), True{}), sells(ph)} : G.After}
  %Equal.sym(Bool, U32.is_lt(C.stepped(z, p), C.full(z)), True{}, e) : {then(B.tick_of(B.later(clock), True{}), z, B.later(clock), cooked(_, B.tick_of(B.later(clock), True{}), z, p, turn, ph, woke)) == G.After{state(z, C.cut(C.stepped(z, p)), turn, next(ph), woke, B.later(clock), True{}), sells(ph)} : G.After}
  goes(ph, j, Nat.is_eq(B.rem5(B.later(clock)), 0n), Nat.is_eq(B.rem4(B.later(clock)), 0n), Nat.is_eq(B.rem2(B.later(clock)), 0n), woke, z, B.later(clock), p, turn, fit)

def over_tick(+z: C.Pod, +gauge: Nat, +p: U32, +turn: Bool, +ph: Ph, +woke: Bool, +clock: Nat, +bare: Bare(ph), +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == False{} : Bool}) ->
    {G.tick(plant(z, gauge), state(z, p, turn, ph, woke, clock, True{})) == G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, woken(ph, woke), B.later(clock), True{}), 0n} : G.After}:
  %Equal.sym(G.After, G.tick(plant(z, gauge), state(z, p, turn, ph, woke, clock, True{})), then(B.tick_of(B.later(clock), True{}), z, B.later(clock), cooked(U32.is_lt(C.stepped(z, p), C.full(z)), B.tick_of(B.later(clock), True{}), z, p, turn, ph, woke)), opened(z, gauge, p, turn, ph, woke, clock)) :
    {_ == G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, woken(ph, woke), B.later(clock), True{}), 0n} : G.After}
  %Equal.sym(Bool, U32.is_lt(C.stepped(z, p), C.full(z)), False{}, e) : {then(B.tick_of(B.later(clock), True{}), z, B.later(clock), cooked(_, B.tick_of(B.later(clock), True{}), z, p, turn, ph, woke)) == G.After{state(z, C.cut((C.stepped(z, p) - C.full(z) : U32)), True{}, On{0n}, woken(ph, woke), B.later(clock), True{}), 0n} : G.After}
  ends(ph, Nat.is_eq(B.rem5(B.later(clock)), 0n), Nat.is_eq(B.rem4(B.later(clock)), 0n), Nat.is_eq(B.rem2(B.later(clock)), 0n), woke, z, B.later(clock), p, turn, bare)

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

def on_next(b: Bool, +i: Nat, +j: Nat, +e: {Nat.is_eq(i, 13n) == b : Bool}, +le: T.Le(i, 13n), +more: T.Le(14n, Nat.add(i, 1n+j))) -> Fits(gone(b, i), j):
  match b:
    case True{}:
      {==}
    case False{}:
      (below(i, 13n, le, e), (%A.add_succ(i, j) : T.Le(14n, _); more))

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
      Empty.absurd(Fits(next(On{i}), 0n), M.clash(A.le_trans(14n, Nat.add(i, 0n), 13n, more, (%Equal.sym(Nat, Nat.add(i, 0n), i, A.add_zero(i)) : T.Le(_, 13n); le))))
    case On{+i} 1n++k:
      (+le, +more) = fit
      on_next(Nat.is_eq(i, 13n), i, k, {==}, le, more)
    case Off{+nap} +j:
      nap_next(Nat.is_eq(1n+nap, 60n), nap, A.pred(j), {==}, A.succ_le_of_lt(nap, 60n, fit))
    case Asleep{} j:
      Unit{}

# An item on the belt is there or was sold.
def kept(ph: Ph) -> Nat:
  match ph:
    case On{i}:
      1n
    case o:
      0n

def kept_gone(b: Bool, +i: Nat) -> {1n == Nat.add(M.ones(b), kept(gone(b, i))) : Nat}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def kept_nod(b: Bool, +nap: Nat) -> {0n == kept(nodded(b, nap)) : Nat}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def kept_next(ph: Ph) -> {kept(ph) == Nat.add(sells(ph), kept(next(ph))) : Nat}:
  match ph:
    case On{+i}:
      kept_gone(Nat.is_eq(i, 13n), i)
    case Off{+nap}:
      kept_nod(Nat.is_eq(1n+nap, 60n), nap)
    case Asleep{}:
      {==}

def kept_bare(ph: Ph, bare: Bare(ph)) -> {kept(ph) == 0n : Nat}:
  match ph:
    case On{i}:
      Empty.absurd({1n == 0n : Nat}, A.true_false(bare))
    case Off{nap}:
      {==}
    case Asleep{}:
      {==}
