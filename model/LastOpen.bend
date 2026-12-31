import Base
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./LastBlank.bend as Blank
import ./LastCanon.bend as Canon
import ./LastQuick.bend as Quick
import ./Machine.bend as M

# One closed run covers a design with open parts. The kernel can run about seventy ticks of a print in one law if nothing in it is open,
# and none to speak of with an open argument. So the design's start is first brought to a written-out state by forgetting what doesn't
# matter (LastBlank), and the run is one of that state, with LastQuick's step.

# ---- What stays open in a print ----

# The rotation, item, link and links stored on a tile.
type Rest is Data:
  Rest{rot: Game.Rot, item: Maybe<&2, M.Item>, to: Maybe<&2, Game.Link>, links: +List<Game.Link>}

def rot(r: Rest) -> Game.Rot:
  match r:
    case Rest{a, b, c, d}:
      a

def item(r: Rest) -> Maybe<&2, M.Item>:
  match r:
    case Rest{a, b, c, d}:
      b

def to(r: Rest) -> Maybe<&2, Game.Link>:
  match r:
    case Rest{a, b, c, d}:
      c

def links(r: Rest) -> +List<Game.Link>:
  match r:
    case Rest{a, b, c, d}:
      d

# A block that uses none of them but, if it is a gate, the rotation.
def tile(b: B.Block, x: Nat, y: Nat, +r: Rest) -> B.Tile:
  B.Tile{b, x, y, rot(r), item(r), to(r), links(r)}

# A block with an item: an unloader or a sorter.
def picks(b: B.Block, x: Nat, y: Nat, i: Maybe<&2, M.Item>, +r: Rest) -> B.Tile:
  B.Tile{b, x, y, rot(r), i, to(r), links(r)}

# A phase conveyor with its link.
def phase(x: Nat, y: Nat, l: Maybe<&2, Game.Link>, +r: Rest) -> B.Tile:
  B.Tile{B.Phase{}, x, y, rot(r), item(r), l, links(r)}

# ---- The run ----

# Whether the first item that comes from the north or south goes to the second side.
def half(r: Game.Rot) -> Bool:
  match r:
    case Game.East{}:
      False{}
    case Game.North{}:
      False{}
    case Game.West{}:
      True{}
    case Game.South{}:
      True{}

# What is left of the turns that a gate or sorter stores.
def turned(b: Bool) -> B.Cell:
  B.Flips{False{}, b, False{}, False{}}

def turn_is(r: Game.Rot, +b: Bool, +e: {half(r) == b : Bool}) -> {Blank.e_Cell(B.flips_of(r)) == turned(b) : B.Cell}:
  match r:
    case Game.East{}:
      Equal.cong(Bool, B.Cell, z => turned(z), False{}, b, e)
    case Game.North{}:
      Equal.cong(Bool, B.Cell, z => turned(z), False{}, b, e)
    case Game.West{}:
      Equal.cong(Bool, B.Cell, z => turned(z), True{}, b, e)
    case Game.South{}:
      Equal.cong(Bool, B.Cell, z => turned(z), True{}, b, e)

def fault_same(x: B.Live) -> {Canon.faulted(Blank.e_Live(x)) == Canon.faulted(x) : Bool}:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      {==}

# A run in stages.
def onward(+a: Nat, +b: Nat, +x: B.Live, +y: B.Live, e: {C.run(~B.Live, ~Quick.step, a, x) == y : B.Live}, f: M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, b, y)))) ->
    M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(a, b), x))):
  %Equal.sym(B.Live, C.run(~B.Live, ~Quick.step, Nat.add(a, b), x), C.run(~B.Live, ~Quick.step, b, C.run(~B.Live, ~Quick.step, a, x)), C.run_add(~B.Live, ~Quick.step, a, b, x)) : M.Yes(Canon.faulted(_))
  %Equal.sym(B.Live, C.run(~B.Live, ~Quick.step, a, x), y, e) : M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, b, _)))
  f

# y: the written-out start.
law open_leaks:
  for +d: B.Design
  for +on: +List<Bool>
  for +l: B.Luck
  for +k: Nat
  for +y: B.Live
  for +ok: M.Yes(Canon.stands(d, l))
  for +lit: {Canon.lights(B.site(d)) == on : +List<Bool>}
  for +even: M.Yes(Blank.even_live(Canon.fresh(d, on, l)))
  for +e: {Blank.e_Live(Canon.fresh(d, on, l)) == y : B.Live}
  for +f: M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, k, y)))
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, k, B.init(B.Job{d, M.Nominal{}, l}))))

def open_leaks(d, on, l, k, y, ok, lit, even, e, f):
  +x = {Canon.fresh(d, on, l) : B.Live}
  Canon.leaks_on(d, on, l, k, ok, lit,
    (%fault_same(C.run(~B.Live, ~B.step, k, x)) : M.Yes(_)
     %Blank.forget_run(k, x, even) : M.Yes(Canon.faulted(_))
     %Equal.sym(B.Live, Blank.e_Live(x), y, e) : M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, k, _)))
     %Quick.steps_same(k, y) : M.Yes(Canon.faulted(_))
     f))
