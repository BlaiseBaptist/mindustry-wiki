import Base
import ../../model/AnySupply.bend as S
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R

# What the law's rules for inlets let through and what they don't. None of it is
# a fault of a proof; explore/audit/README.md says what each means for a player.

def rate(n: Nat) -> R.Rate:
  R.Rate{n, 0n}

# ---- Two inlets of one item (Law.offer) ----
# Law.offer compares an inlet's new rate with the design's own rates of the
# others, not with their new ones. So both may drop at once.

def two_coal(+a: Nat, +b: Nat) -> B.Design:
  B.Design{B.Layout{2n, 1n, [B.Tile{B.Phase{}, 0n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 1n, 0n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{0n, 0n, Game.South{}, M.Coal{}, rate(a)}, P.Inlet{1n, 0n, Game.South{}, M.Coal{}, rate(b)}], [], []}

# 40 silicon a second takes 40 coal.
def forty() -> R.Request:
  R.Request{rate(40n), rate(60n), rate(80n)}

def own_rates_fit() -> {L.enough(L.inlets(two_coal(30n, 30n)), M.Coal{}, L.use(forty(), M.Coal{})) == True{} : Bool}:
  {==}

# 10 and 10, half of what is used: no design does that, so none works with these
# own rates.
def both_drop() -> {L.offers(two_coal(30n, 30n), [rate(10n), rate(10n)], forty()) == True{} : Bool}:
  {==}

# The same layout with own rates that add up to the use is legal and is asked
# for nothing below them.
def exact_fits() -> {L.enough(L.inlets(two_coal(30n, 10n)), M.Coal{}, L.use(forty(), M.Coal{})) == True{} : Bool}:
  {==}

def exact_holds() -> {L.offers(two_coal(30n, 10n), [rate(10n), rate(10n)], forty()) == False{} : Bool}:
  {==}

def exact_more() -> {L.offers(two_coal(30n, 10n), [rate(30n), rate(30n)], forty()) == True{} : Bool}:
  {==}

# ---- One inlet for each item up to 30 a second (Blocks.minimal) ----
# 4 silicon a second takes 8 sand. Two inlets of 4 are refused, one of 8 isn't.

def two_sand() -> +List<P.Inlet>:
  [P.Inlet{0n, 0n, Game.West{}, M.Sand{}, rate(4n)}, P.Inlet{0n, 1n, Game.West{}, M.Sand{}, rate(4n)}]

def two_refused() -> {L.enough(two_sand(), M.Sand{}, rate(8n)) == False{} : Bool}:
  {==}

def one_fits() -> {L.enough([P.Inlet{0n, 0n, Game.West{}, M.Sand{}, rate(8n)}], M.Sand{}, rate(8n)) == True{} : Bool}:
  {==}

# ---- What an inlet block carries, whatever stands outside (Blocks.carries) ----
# 5.6 silicon a second takes 11.2 sand: more than 11, so it has to come in by a
# phase conveyor.

def sorter_eleven() -> {R.is_le(R.Rate{112n, 9n}, B.carries(B.Sorter{})) == False{} : Bool}:
  {==}

def tray_eleven() -> {R.is_le(R.Rate{112n, 9n}, B.carries(B.Plastanium{})) == False{} : Bool}:
  {==}

def phase_more() -> {R.is_le(R.Rate{112n, 9n}, B.carries(B.Phase{})) == True{} : Bool}:
  {==}

# ---- A fast connection with a slow guarantee (AnySupply.suits) ----
# Connected for 12 a second and guaranteed 10: the law asks nothing. It doesn't
# look at the block either, so this holds for an inlet without a link too.

def at(+r: Nat) -> +List<P.Inlet>:
  [P.Inlet{0n, 0n, Game.West{}, M.Sand{}, rate(r)}]

def not_asked() -> {S.suits(at(12n), at(10n)) == False{} : Bool}:
  {==}

def asked() -> {S.suits(at(11n), at(1n)) == True{} : Bool}:
  {==}

# ---- One item for each inlet (Ports.Inlet, Blocks.distinct) ----
# 2x3 with one smelter and its own node. An inverted sorter set to silicon lets
# coal and sand from the north through to the smelter and turns the silicon out
# to the west. In the game it makes 1.5 a second from one belt that carries one
# coal for two sand (explore/audit/cases/mixed.txt), on 6 tiles.

def mixed() -> B.Design:
  B.Design{B.Layout{2n, 3n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 0n, 2n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Node{}, 1n, 2n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}]}]},
    [P.Inlet{0n, 2n, Game.North{}, M.Coal{}, R.Rate{3n, 1n}}, P.Inlet{0n, 2n, Game.North{}, M.Sand{}, rate(3n)}],
    [P.Outlet{0n, 2n, Game.West{}}],
    [Game.Link{1n, 2n}]}

def one_and_a_half() -> R.Request:
  R.Request{R.Rate{3n, 1n}, R.Rate{3n, 1n}, rate(3n)}

# The ports are as the law wants them, but coal and sand would each need a belt of
# their own on the one tile in the north, so the design can't be placed.
def mixed_ports() -> {B.ports_ok(mixed(), one_and_a_half()) == True{} : Bool}:
  {==}

def mixed_overlaps() -> {B.placed(mixed()) == False{} : Bool}:
  {==}

def mixed_refused() -> {L.legal(mixed(), one_and_a_half()) == False{} : Bool}:
  {==}
