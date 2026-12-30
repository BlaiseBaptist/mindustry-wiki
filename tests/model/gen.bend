import Base
import ../../model/Game.bend as Game
import ../../model/GenBlocks.bend as G
import ../../model/GenLaw.bend as L
import ../../model/GenRecipes.bend as Rs
import ../../model/GenUp.bend as Up
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R

# Small checks of the general law: what is legal, and the rules for power nodes.

def tile(b: G.Block, x: Nat, y: Nat) -> G.Tile:
  G.Tile{b, x, y, Game.East{}, None{}, None{}, []}

# One maker with a belt in and a belt out, and the blocks in more.
def graphite_with(more: +List<G.Tile>, grid: +List<Game.Link>) -> G.Design:
  G.Design{G.Layout{4n, 2n, tile(G.Conveyor{}, 0n, 0n) <> tile(G.Factory{Rs.graphite_press()}, 1n, 0n) <> tile(G.Conveyor{}, 3n, 0n) <> more},
    [G.Inlet{0n, 0n, Game.West{}, 1n, R.Rate{4n, 2n}}], [P.Outlet{3n, 0n, Game.East{}}], grid}

# 2/3 graphite a second from 4/3 coal.
def graphite_ask() -> L.Request:
  L.Request{Rs.graphite(), R.Rate{2n, 2n}, [R.Rate{0n, 0n}, R.Rate{4n, 2n}]}

# A press uses no power, so its print needs no node.
def press_alone() -> M.Yes(L.legal(graphite_with([], []), graphite_ask())):
  {==}

# With less coal than that it isn't legal.
def press_short() -> {L.legal(graphite_with([], []), L.Request{Rs.graphite(), R.Rate{2n, 2n}, [R.Rate{0n, 0n}, R.Rate{1n, 0n}]}) == False{} : Bool}:
  {==}

# A maker with other numbers than the recipe's is refused.
def cheap_press() -> G.Maker:
  G.Maker{0n, 2n, 1n, False{}, 90n, 11930465, 1073741824, 10n, 3n, [0n, 2n], 0n, 1n}

def no_cheat() -> {L.all_known([tile(G.Factory{cheap_press()}, 0n, 0n)], Rs.graphite()) == False{} : Bool}:
  {==}

def turned(x: Nat, y: Nat) -> G.Tile:
  G.Tile{G.Conveyor{}, x, y, Game.South{}, None{}, None{}, []}

def kiln_print(node: G.Block, links: +List<Game.Link>, grid: +List<Game.Link>) -> G.Design:
  G.Design{G.Layout{6n, 2n, [tile(G.Titanium{}, 0n, 0n), tile(G.Titanium{}, 0n, 1n), tile(G.Factory{Rs.kiln()}, 1n, 0n), turned(3n, 0n),
      G.Tile{node, 4n, 0n, Game.East{}, None{}, None{}, links}]},
    [G.Inlet{0n, 0n, Game.West{}, 0n, R.Rate{2n, 0n}}, G.Inlet{0n, 1n, Game.West{}, 2n, R.Rate{2n, 0n}}], [P.Outlet{3n, 0n, Game.South{}}], grid}

def metaglass_ask() -> L.Request:
  L.Request{Rs.metaglass(), R.Rate{2n, 0n}, [R.Rate{2n, 0n}, R.Rate{0n, 0n}, R.Rate{2n, 0n}]}

# A kiln needs power, so the print has to have a node of its own, of either size.
def small_node() -> M.Yes(L.legal(kiln_print(G.Node{}, [Game.Link{1n, 0n}], [Game.Link{4n, 0n}]), metaglass_ask())):
  {==}

def large_node() -> M.Yes(L.legal(kiln_print(G.Large{}, [Game.Link{1n, 0n}], [Game.Link{4n, 0n}]), metaglass_ask())):
  {==}

def no_grid() -> {L.legal(kiln_print(G.Node{}, [Game.Link{1n, 0n}], []), metaglass_ask()) == False{} : Bool}:
  {==}

def node_outside() -> {L.legal(kiln_print(G.Conveyor{}, [], [Game.Link{9n, 9n}]), metaglass_ask()) == False{} : Bool}:
  {==}

# Ranges: 6 and 15 tiles from the node's centre to the target's near edge.
def far(x: Nat) -> G.Tile:
  tile(G.Factory{Rs.kiln()}, x, 0n)

def small_reach() -> {(G.laser(tile(G.Node{}, 0n, 0n), far(6n)), G.laser(tile(G.Node{}, 0n, 0n), far(7n))) == (True{}, False{}) : (Bool & Bool)}:
  {==}

def large_reach() -> {(G.laser(tile(G.Large{}, 0n, 0n), far(15n)), G.laser(tile(G.Large{}, 0n, 0n), far(16n))) == (True{}, False{}) : (Bool & Bool)}:
  {==}

def node_facts() -> {(G.size(G.Large{}), (G.cost(G.Large{}), (G.slots(G.Large{}), G.slots(G.Node{})))) == (2n, (18n, (15n, 10n))) : (Nat & (Nat & (Nat & Nat)))}:
  {==}

def link(x: Nat, y: Nat) -> Game.Link:
  Game.Link{x, y}

# What the law asks for under each timing. A kiln never takes longer for a craft
# than craftTime, so its print delivers under both; for silicon and pyratite the
# makers' work is counted under Float.
def kiln_asks(+w: R.Rate, +n: Nat, +gs: +List<R.Rate>, +x: G.Live, +y: G.Live,
  a: L.sure_from(~G.report, R.per_tick(w), n, gs, x), b: L.sure_from(~G.report, R.per_tick(w), n, gs, y)) -> L.Steady(Rs.metaglass(), w, n, gs, x, y):
  (a, b)

def press_asks(+w: R.Rate, +n: Nat, +gs: +List<R.Rate>, +x: G.Live, +y: G.Live,
  a: L.sure_from(~G.report, R.per_tick(w), n, gs, x), b: L.sure_from(~G.report, R.per_tick(w), n, gs, y)) -> L.Steady(Rs.graphite(), w, n, gs, x, y):
  (a, b)

def pyratite_asks(+w: R.Rate, +n: Nat, +gs: +List<R.Rate>, +x: G.Live, +y: G.Live,
  a: L.sure_from(~G.report, R.per_tick(w), n, gs, x),
  b: L.sure_from(~(z => L.work(z)), R.per_tick(L.times(R.Rate{80n, 0n}, w)), n, gs, G.aim(9n, y))) -> L.Steady(Rs.pyratite(), w, n, gs, x, y):
  (a, (b, Unit{}))

# How the claim about a print is used: rates for a print with one inlet.
def press_print() -> Up.Print:
  Up.Print{8n, 107n, graphite_with([], [])}

def press_rates() -> Up.Enough(L.inlets(Up.base_of(press_print())), [R.Rate{4n, 0n}], Rs.graphite(), R.Rate{2n, 2n}, G.tiles_of(Up.base_of(press_print()))):
  (({==}, {==}), Unit{})
