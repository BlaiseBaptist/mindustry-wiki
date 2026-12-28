import Base
import ../../model/Arith.bend as A
import ../../model/Blocks.bend as B
import ../../model/FourUp.bend as F
import ../../model/Game.bend as Game
import ../../model/Machine.bend as M
import ../../model/Moves.bend as V

# An unloader (block 0) between a smelter in the east (1), one in the west (2) and an outlet in the north (3).
def oven() -> B.Part:
  B.Oven{True{}, 1, 40, Nil{}}

def parts() -> +List<B.Part>:
  [B.Lifter{None{}, 11, 60}, oven(), oven(), B.Sink{}]

def ps() -> +List<B.Partner>:
  [B.Partner{1n, Game.East{}, 0n}, B.Partner{2n, Game.West{}, 0n}]

def ps3() -> +List<B.Partner>:
  [B.Partner{1n, Game.East{}, 0n}, B.Partner{2n, Game.West{}, 0n}, B.Partner{3n, Game.North{}, 0n}]

def cells(+a: Nat, +b: Nat) -> +List<B.Cell>:
  [B.Lift{55, M.Sand{}, ps()}, B.Smelt{a, 0n, 1n, 0, 0n}, B.Smelt{b, 0n, 0n, 0, 0n}, B.Still{}]

def work(+a: Nat, +b: Nat) -> B.Work:
  B.Work{cells(a, b), Nil{}, Nil{}, 0n, False{}, False{}}

def tick() -> B.Tick:
  B.Tick{False{}, False{}, False{}, True{}}

def rest_after(cell: B.Cell, cells: +List<B.Cell>) -> +List<B.Cell>:
  match cells:
    case Nil{}:
      [cell]
    case Con{c, rest}:
      cell <> rest

def out(m: B.Moved) -> +List<B.Cell>:
  match m:
    case B.Moved{cell, B.Work{cells, done, todo, sold, wrong, lost}}:
      rest_after(cell, cells)

def step(+timer: U32, +a: Nat, +b: Nat) -> +List<B.Cell>:
  out(B.lifter(None{}, 11, 60, timer, M.Sand{}, ps(), parts(), tick(), 0n, work(a, b)))

# From the fuller to the emptier, whichever comes first in the list.
def evens_out() -> {step(55, 2n, 7n) ==
    [B.Lift{6, M.Coal{}, [B.Partner{1n, Game.East{}, 0n}, B.Partner{2n, Game.West{}, 0n}]}, B.Smelt{3n, 0n, 1n, 0, 0n}, B.Smelt{6n, 0n, 0n, 0, 0n}, B.Still{}] :
    +List<B.Cell>}:
  {==}

def and_back() -> {step(55, 7n, 2n) ==
    [B.Lift{6, M.Coal{}, [B.Partner{2n, Game.West{}, 0n}, B.Partner{1n, Game.East{}, 0n}]}, B.Smelt{6n, 0n, 1n, 0, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Still{}] :
    +List<B.Cell>}:
  {==}

# The timer still runs.
def waits() -> {step(40, 2n, 7n) == [B.Lift{51, M.Sand{}, ps()}, B.Smelt{2n, 0n, 1n, 0, 0n}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Still{}] : +List<B.Cell>}:
  {==}

# The laws for this plant: no gate, so every state is sound.
def laws(+timer: U32, +a: Nat, +b: Nat) ->
    F.Lifted(None{}, 11, 60, timer, M.Sand{}, ps(), parts(), tick(), 0n, work(a, b),
      B.lifter(None{}, 11, 60, timer, M.Sand{}, ps(), parts(), tick(), 0n, work(a, b))):
  F.lifter_is(None{}, 11, 60, timer, M.Sand{}, ps(), parts(), tick(), 0n, work(a, b), (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))

def coal_in_turn() -> F.Served(M.Coal{}, M.Coal{}, ps3(), parts(), cells(2n, 7n), 0n, B.choose(None{}, M.Coal{}, ps3(), parts(), cells(2n, 7n), 0n)):
  F.turn_comes(M.Coal{}, M.Coal{}, ps3(), parts(), cells(2n, 7n), 0n, {==})

# ---- Broken variants ----

def item_of(c: Maybe<&2, B.Chosen>) -> Bool:
  match c:
    case None{}:
      False{}
    case Some{B.Chosen{i, ss}}:
      M.same_item(i, M.Coal{})

# "An item that can be moved goes at once": here the smelter's silicon goes first.
def at_once(claim: @+last:M.Item -> @+i:M.Item -> @e:M.Yes(F.can(ps3(), parts(), cells(2n, 7n), 0n, i)) ->
    {B.choose(None{}, last, ps3(), parts(), cells(2n, 7n), 0n) == F.picked(ps3(), parts(), cells(2n, 7n), 0n, i) : Maybe<&2, B.Chosen>}) -> Empty:
  A.false_true(Equal.cong(Maybe<&2, B.Chosen>, Bool, c => item_of(c), B.choose(None{}, M.Coal{}, ps3(), parts(), cells(2n, 7n), 0n),
    F.picked(ps3(), parts(), cells(2n, 7n), 0n, M.Coal{}), claim(M.Coal{}, M.Coal{}, {==})))

# "The emptier smelter need not come first."
def any_order(claim: @+a:B.Stat -> @+b:B.Stat -> F.Fore(a, b)) -> Empty:
  A.true_false(claim(F.look(parts(), cells(2n, 7n), 0n, M.Coal{}, B.Partner{2n, Game.West{}, 0n}),
    F.look(parts(), cells(2n, 7n), 0n, M.Coal{}, B.Partner{1n, Game.East{}, 0n})))
