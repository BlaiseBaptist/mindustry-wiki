import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FluidClock.bend as C
import ./FluidOne.bend as P
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Timing.bend as T

# Two makers of oil behind an overflow gate: the print and its states.
# Written by explore/fluids/proof/pre.py from duo.src.
#
# Blocks 0 and 1 are the makers, 2 the gate (it holds nothing and has no turn), 3 the
# power node, 4 the titanium belt outside that brings the item, 5 the belt behind it
# (always empty; a feed holds the items itself). The gate hands an item to maker 0, and
# to maker 1 when 0 is full. So an item at the end of the belt has to wait only while
# both makers are full. The liquid runs off through pipes that are not in the model.

def parts(+z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>) -> +List<G.Part>:
  [G.Oven{True{}, True{}, C.gain(z), C.full(z), ws}, G.Oven{True{}, True{}, C.gain(z), C.full(z), vs}, G.Gate{B.Over{}, None{}, B.Four{Some{1n}, Some{4n}, None{}, Some{0n}}}, G.Fixed{}, G.Track{43003360, False{}, Game.South{}, Some{2n}, False{}}, G.Track{18790482, False{}, Game.South{}, Some{4n}, True{}}]

def nod(+n5: Nat) -> G.Cell:
  G.Belt{G.Empty{}, M.one(), n5}

# a, b: the items in each maker. p, q: how far their crafts are. c: the belt outside.
def cells(+z: C.Brew, +a: Nat, +b: Nat, +p: U32, +q: U32, c: G.Cell, +n5: Nat) -> +List<G.Cell>:
  [G.Craft{P.maker(z), [a, 0n], p, 0n}, G.Craft{P.maker(z), [b, 0n], q, 0n}, G.Flips{False{}, False{}, False{}, False{}}, G.Still{}, c, nod(n5)]

def work(+z: C.Brew, +a: Nat, +b: Nat, +p: U32, +q: U32, c: G.Cell, +n5: Nat, +done: +List<Nat>, +todo: +List<Nat>) -> G.Work:
  G.Work{cells(z, a, b, p, q, c, n5), done, todo, 0n, False{}, False{}}

# ---- The order of turns: the makers, then the belts that are awake ----

type Tail is Data:
  T45{}
  T54{}
  T4{}
  T5{}
  T0{}

def list(t: Tail) -> +List<Nat>:
  match t:
    case T45{}:
      [4n, 5n]
    case T54{}:
      [5n, 4n]
    case T4{}:
      [4n]
    case T5{}:
      [5n]
    case T0{}:
      []

# Belt 4 is in the order unless it fell asleep, 60 ticks after its last item.
def Awake(t: Tail, +nap: Nat) -> Data:
  match t:
    case T45{}:
      {Nat.is_eq(nap, 60n) == False{} : Bool}
    case T54{}:
      {Nat.is_eq(nap, 60n) == False{} : Bool}
    case T4{}:
      {Nat.is_eq(nap, 60n) == False{} : Bool}
    case T5{}:
      {Nat.is_eq(nap, 60n) == True{} : Bool}
    case T0{}:
      {Nat.is_eq(nap, 60n) == True{} : Bool}

# Such an order with this nap of belt 4.
def Ord(+todo: +List<Nat>, +nap: Nat) -> Type:
  &t:Tail -> M.Both({todo == 0n <> 1n <> list(t) : +List<Nat>}, Awake(t, nap))

def woke_no(b: Bool, +nap: Nat, +todo: +List<Nat>, +t: Tail, +e: {Nat.is_eq(nap, 60n) == b : Bool}, +no: {Nat.is_eq(nap, 60n) == False{} : Bool}, +l: {todo == 0n <> 1n <> list(t) : +List<Nat>}, +aw: Awake(t, 0n)) -> Ord(M.wake(b, 4n, todo), 0n):
  match b:
    case False{}:
      (t, (l, aw))
    case True{}:
      Empty.absurd(Ord(M.wake(True{}, 4n, todo), 0n), A.true_false(Equal.trans(Bool, True{}, Nat.is_eq(nap, 60n), False{}, Equal.sym(Bool, Nat.is_eq(nap, 60n), True{}, e), no)))

def woke_yes(b: Bool, +nap: Nat, +todo: +List<Nat>, +t: Tail, +t2: Tail, +e: {Nat.is_eq(nap, 60n) == b : Bool}, +yes: {Nat.is_eq(nap, 60n) == True{} : Bool}, +l: {M.wake(True{}, 4n, todo) == 0n <> 1n <> list(t2) : +List<Nat>}, +aw: Awake(t2, 0n)) -> Ord(M.wake(b, 4n, todo), 0n):
  match b:
    case True{}:
      (t2, (l, aw))
    case False{}:
      Empty.absurd(Ord(M.wake(False{}, 4n, todo), 0n), A.true_false(Equal.trans(Bool, True{}, Nat.is_eq(nap, 60n), False{}, Equal.sym(Bool, Nat.is_eq(nap, 60n), True{}, yes), e)))

def woken(t: Tail, +nap: Nat, +todo: +List<Nat>, +l: {todo == 0n <> 1n <> list(t) : +List<Nat>}, +aw: Awake(t, nap)) -> Ord(M.wake(Nat.is_eq(nap, 60n), 4n, todo), 0n):
  match t:
    case T45{}:
      woke_no(Nat.is_eq(nap, 60n), nap, todo, T45{}, {==}, aw, l, {==})
    case T54{}:
      woke_no(Nat.is_eq(nap, 60n), nap, todo, T54{}, {==}, aw, l, {==})
    case T4{}:
      woke_no(Nat.is_eq(nap, 60n), nap, todo, T4{}, {==}, aw, l, {==})
    case T5{}:
      woke_yes(Nat.is_eq(nap, 60n), nap, todo, T5{}, T54{}, {==}, aw, (%Equal.sym(+List<Nat>, todo, [0n, 1n, 5n], l) : {M.wake(True{}, 4n, _) == [0n, 1n, 5n, 4n] : +List<Nat>}; {==}), {==})
    case T0{}:
      woke_yes(Nat.is_eq(nap, 60n), nap, todo, T0{}, T4{}, {==}, aw, (%Equal.sym(+List<Nat>, todo, [0n, 1n], l) : {M.wake(True{}, 4n, _) == [0n, 1n, 4n] : +List<Nat>}; {==}), {==})

# An item came on belt 4: it is in the order now.
def ord_woke(+nap: Nat, +todo: +List<Nat>, o: Ord(todo, nap)) -> Ord(M.wake(Nat.is_eq(nap, 60n), 4n, todo), 0n):
  (+t, h) = o
  (+l, +aw) = h
  woken(t, nap, todo, l, aw)
