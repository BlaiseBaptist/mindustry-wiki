import Base
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./LastBlankN.bend as Blank
import ./LastCanon.bend as Canon
import ./LastQuick.bend as Quick
import ./LastTurn.bend as Turn
import ./Machine.bend as M

# LastOpen for the print after a quarter turn (LastTurn): the closed run is that of the print before it. After the turn the dull block of
# a gate or sorter stands east or west of it, and it is the other turn bit that counts.

# Whether the first item that comes from the east or west goes to the second side.
def half(r: Game.Rot) -> Bool:
  match r:
    case Game.East{}:
      False{}
    case Game.North{}:
      True{}
    case Game.West{}:
      False{}
    case Game.South{}:
      True{}

# What is left of the turns that a gate or sorter stores.
def turned(b: Bool) -> B.Cell:
  B.Flips{b, False{}, False{}, False{}}

def turn_is(r: Game.Rot, +b: Bool, +e: {half(r) == b : Bool}) -> {Blank.e_Cell(B.flips_of(r)) == turned(b) : B.Cell}:
  match r:
    case Game.East{}:
      Equal.cong(Bool, B.Cell, z => turned(z), False{}, b, e)
    case Game.North{}:
      Equal.cong(Bool, B.Cell, z => turned(z), True{}, b, e)
    case Game.West{}:
      Equal.cong(Bool, B.Cell, z => turned(z), False{}, b, e)
    case Game.South{}:
      Equal.cong(Bool, B.Cell, z => turned(z), True{}, b, e)

def fault_same(x: B.Live) -> {Canon.faulted(Blank.e_Live(x)) == Canon.faulted(x) : Bool}:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      {==}

def turn_fault(x: B.Live) -> {Canon.faulted(Turn.e_Live(x)) == Canon.faulted(x) : Bool}:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      {==}

# y: the written-out start of the print before the turn.
law turned_leaks:
  for +d: B.Design
  for +on: +List<Bool>
  for +l: B.Luck
  for +k: Nat
  for +y: B.Live
  for +ok: M.Yes(Canon.stands(d, l))
  for +lit: {Canon.lights(B.site(d)) == on : +List<Bool>}
  for +even: M.Yes(Blank.even_live(Canon.fresh(d, on, l)))
  for +flat: M.Yes(Turn.flat_live(y))
  for +e: {Blank.e_Live(Canon.fresh(d, on, l)) == Turn.e_Live(y) : B.Live}
  for +f: M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, k, y)))
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, k, B.init(B.Job{d, M.Nominal{}, l}))))

def turned_leaks(d, on, l, k, y, ok, lit, even, flat, e, f):
  +x = {Canon.fresh(d, on, l) : B.Live}
  +z = {C.run(~B.Live, ~B.step, k, y) : B.Live}
  Canon.leaks_on(d, on, l, k, ok, lit,
    (%fault_same(C.run(~B.Live, ~B.step, k, x)) : M.Yes(_)
     %Blank.forget_run(k, x, even) : M.Yes(Canon.faulted(_))
     %Equal.sym(B.Live, Blank.e_Live(x), Turn.e_Live(y), e) : M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, k, _)))
     %Equal.sym(B.Live, C.run(~B.Live, ~B.step, k, Turn.e_Live(y)), Turn.e_Live(z), Turn.turn_run(k, y, flat)) : M.Yes(Canon.faulted(_))
     %Equal.sym(Bool, Canon.faulted(Turn.e_Live(z)), Canon.faulted(z), turn_fault(z)) : M.Yes(_)
     %Quick.steps_same(k, y) : M.Yes(Canon.faulted(_))
     f))
