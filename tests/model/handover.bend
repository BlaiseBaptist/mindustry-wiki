import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/Handover.bend as H
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ./law.bend as K

# The check on the filed prints and on prints with one thing broken.

# The 4x2 print has one smelter that can be fed and emptied, and the marks pass.
def good_marks() -> {H.certified(K.p_4x2()) == True{} : Bool}:
  {==}

def good_count() -> {H.makers(K.p_4x2()) == 1n : Nat}:
  {==}

# The same marks pass under Float timing, so by H.job_marked they hold for ever.
def float_marks() -> {H.certifies(B.init(B.Job{K.p_4x2(), M.Float{}, B.no_luck()}), H.marks(B.init(B.job(K.p_4x2())))) == True{} : Bool}:
  {==}

def tiles(inward: Game.Rot, power: +List<Game.Link>) -> +List<B.Tile>:
  [B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Conveyor{}, 0n, 1n, inward, None{}, None{}, []},
    B.Tile{B.Conveyor{}, 3n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Node{}, 3n, 1n, Game.East{}, None{}, None{}, power}]

def variant(inward: Game.Rot, power: +List<Game.Link>, outs: +List<P.Outlet>, grid: +List<Game.Link>) -> B.Design:
  B.Design{B.Layout{4n, 2n, tiles(inward, power)},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, R.Rate{3n, 1n}}, P.Inlet{0n, 1n, Game.West{}, M.Sand{}, R.Rate{3n, 0n}}], outs, grid}

# The sand conveyor points up, past the smelter.
def no_sand() -> B.Design:
  variant(Game.North{}, [Game.Link{1n, 0n}], [P.Outlet{3n, 0n, Game.East{}}], [Game.Link{3n, 1n}])

# No outlet.
def no_way_out() -> B.Design:
  variant(Game.East{}, [Game.Link{1n, 0n}], [], [Game.Link{3n, 1n}])

# The grid is not linked.
def no_power() -> B.Design:
  variant(Game.East{}, [Game.Link{1n, 0n}], [P.Outlet{3n, 0n, Game.East{}}], [])

def no_sand_fails() -> {H.reachable(no_sand()) == False{} : Bool}:
  {==}

def no_way_out_fails() -> {H.reachable(no_way_out()) == False{} : Bool}:
  {==}

def no_power_fails() -> {H.reachable(no_power()) == False{} : Bool}:
  {==}

# So no request for silicon is ever served by any number of copies of it.
def excluded(+q: R.Request, +d: B.Design, +n: Nat, +want: H.Wanted(q), +no: {H.reachable(d) == False{} : Bool}, w: L.works(q, d, n)) -> Empty:
  M.clash(Equal.trans(Bool, False{}, H.reachable(d), True{}, Equal.sym(Bool, H.reachable(d), False{}, no), H.works_reachable(q, d, n, w, want)))

def no_sand_never(+q: R.Request, +n: Nat, +want: H.Wanted(q), w: L.works(q, no_sand(), n)) -> Empty:
  excluded(q, no_sand(), n, want, no_sand_fails(), w)

# One copy of the 4x2 print is too few for 91 a minute and enough for 90.
def one_for_91() -> {H.fed_enough(R.Request{R.Rate{91n, 59n}, R.Rate{4n, 0n}, R.Rate{8n, 0n}}, K.p_4x2(), 1n) == False{} : Bool}:
  {==}

def one_for_90() -> {H.fed_enough(R.Request{R.Rate{90n, 59n}, R.Rate{4n, 0n}, R.Rate{8n, 0n}}, K.p_4x2(), 1n) == True{} : Bool}:
  {==}

# The coal inlet at (5, 0) touches neither the first smelter nor a block that hands to it: its coal
# comes along the link. The other inlet is a bridge without a link. main runs it.
def bridged() -> B.Design:
  B.Design{B.Layout{6n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Bridge{}, 5n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 0n}}, []},
      B.Tile{B.Bridge{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 1n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Node{}, 5n, 1n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}]}]},
    [P.Inlet{5n, 0n, Game.East{}, M.Coal{}, R.Rate{3n, 0n}},
     P.Inlet{2n, 0n, Game.South{}, M.Sand{}, R.Rate{6n, 0n}}],
    [P.Outlet{2n, 1n, Game.North{}}],
    [Game.Link{5n, 1n}]}

def bridged_ask() -> R.Request:
  R.Request{R.Rate{3n, 0n}, R.Rate{3n, 0n}, R.Rate{6n, 0n}}

def bridged_legal() -> {L.legal(bridged(), bridged_ask()) == True{} : Bool}:
  {==}

def bridged_one() -> {H.makers(bridged()) == 1n : Nat}:
  {==}

# An inlet of 12 a second that is a linked phase conveyor, not an end. Only its legality is claimed.
def quick() -> B.Design:
  B.Design{B.Layout{4n, 3n, [
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 0n, 2n, Game.East{}, None{}, Some{Game.Link{2n, 2n}}, []},
      B.Tile{B.Phase{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}, Game.Link{0n, 2n}]}]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, R.Rate{6n, 0n}},
     P.Inlet{0n, 2n, Game.West{}, M.Sand{}, R.Rate{12n, 0n}}],
    [P.Outlet{3n, 0n, Game.East{}}],
    [Game.Link{3n, 1n}]}

def ask4() -> R.Request:
  R.Request{R.Rate{6n, 0n}, R.Rate{6n, 0n}, R.Rate{12n, 0n}}

def quick_legal() -> {L.legal(quick(), ask4()) == True{} : Bool}:
  {==}

def show(+name: String, +d: B.Design) -> IO(Unit):
  IO.print(name ++ (" " ++ (Nat.show(M.ones(H.certified(d))) ++ (" " ++ Nat.show(H.makers(d))))))

# First: name, 1 if the marks pass the check, smelters that can be fed and emptied
# Then K.show: name, 1 if the law asks for this supply, silicon in 3600 ticks after as many to start, fault.
def main() -> IO(Unit):
  do IO<Unit>:
    show("p_4x2", K.p_4x2())
    show("p_k2_4x3", K.p_k2_4x3())
    show("p_k2_6x2", K.p_k2_6x2())
    show("p_k3_9x2", K.p_k3_9x2())
    show("p_k3_6x3", K.p_k3_6x3())
    show("p_k4_6x4", K.p_k4_6x4())
    show("p_k5_7x4", K.p_k5_7x4())
    show("p_k6_7x5", K.p_k6_7x5())
    show("p_k7_8x5", K.p_k7_8x5())
    show("p_k8_9x5", K.p_k8_9x5())
    show("p_k9_10x5", K.p_k9_10x5())
    show("p_k10_10x6", K.p_k10_10x6())
    show("p_k2_cost126", K.p_k2_cost126())
    show("p_k2_cost127", K.p_k2_cost127())
    show("p_bridge_end", K.p_bridge_end())
    show("p_joined", K.p_joined())
    show("no_sand", no_sand())
    show("no_way_out", no_way_out())
    show("no_power", no_power())
    show("bridged", bridged())
    K.show("bridged Nominal want 180", bridged(), [R.Rate{3n, 0n}, R.Rate{6n, 0n}], bridged_ask(), M.Nominal{}, 3600n)
    K.show("bridged Float want 180", bridged(), [R.Rate{3n, 0n}, R.Rate{6n, 0n}], bridged_ask(), M.Float{}, 3600n)
