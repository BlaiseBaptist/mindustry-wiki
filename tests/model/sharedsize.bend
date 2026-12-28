import Base
import ../../explore/shared/idle.bend as Idle
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/PortFacts.bend as F
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/SharedSize.bend as S
import ./law.bend as Filed

# The filed 4x2 with one conveyor as coal and sand inlet (it runs and loses
# time, see portfacts.bend): two ports on the tile 0, 1.
def two_inlets() -> B.Design:
  B.Design{B.Layout{4n, 2n, [
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 3n, 0n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}]}]},
    [P.Inlet{0n, 1n, Game.West{}, M.Coal{}, R.Rate{3n, 2n}},
     P.Inlet{0n, 1n, Game.North{}, M.Sand{}, R.Rate{3n, 1n}}],
    [P.Outlet{3n, 0n, Game.South{}}],
    [Game.Link{3n, 1n}]}

def two_on() -> {S.ports_on(two_inlets(), 0n, 1n) == 2n : Nat}:
  {==}

def two_open() -> {S.open_sides(S.box_of(two_inlets()), 0n, 1n) == 2n : Nat}:
  {==}

# In the middle of an edge one side is open.
def one_open() -> {S.open_sides(S.box_of(two_inlets()), 1n, 1n) == 1n : Nat}:
  {==}

# The flow fact holds of the filed prints: shared_three, _four and _five say
# something about prints like these.
def touch_1() -> {S.touches(Filed.p_4x2()) == True{} : Bool}:
  {==}

def touch_two() -> {S.touches(two_inlets()) == True{} : Bool}:
  {==}

def touch_k2_4x3() -> {S.touches(Filed.p_k2_4x3()) == True{} : Bool}:
  {==}

def touch_k2_6x2() -> {S.touches(Filed.p_k2_6x2()) == True{} : Bool}:
  {==}

def touch_k3_9x2() -> {S.touches(Filed.p_k3_9x2()) == True{} : Bool}:
  {==}

def touch_k3_6x3() -> {S.touches(Filed.p_k3_6x3()) == True{} : Bool}:
  {==}

def touch_k4() -> {S.touches(Filed.p_k4_6x4()) == True{} : Bool}:
  {==}

def touch_k5() -> {S.touches(Filed.p_k5_7x4()) == True{} : Bool}:
  {==}

# It fails where smelters stand idle, so it can't be proved of every legal design.
def idle_no() -> {S.touches(Idle.idle_two()) == False{} : Bool}:
  {==}

def idle_smelters() -> {S.smelters_of(Idle.idle_two()) == 3n : Nat}:
  {==}

# The cells of the drawing.
def drawn_4x2() -> {S.drawing_of(Filed.p_4x2()) == [S.Cell{2n, 1n}] : +List<S.Cell>}:
  {==}
