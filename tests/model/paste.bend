import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/PasteAny.bend as An
import ../../model/PasteGame.bend as G
import ../../model/PasteOne.bend as One
import ../../model/PasteTwo.bend as Two

# What the game links in small cases, worked out from the rules in PasteGame.
# explore/paste/edges.mjs shows the same cases in the real game.

def smelter(x: Nat, y: Nat) -> B.Tile:
  B.Tile{B.Smelter{}, x, y, Game.East{}, None{}, None{}, []}

def phase(x: Nat, y: Nat) -> B.Tile:
  B.Tile{B.Phase{}, x, y, Game.East{}, None{}, None{}, []}

def node(x: Nat, y: Nat, links: +List<Game.Link>) -> B.Tile:
  B.Tile{B.Node{}, x, y, Game.East{}, None{}, None{}, links}

# A node without links gets one, so a smelter without power in the file has it.
def adds_power() -> {G.links_made([0n, 1n], [0n, 1n], [smelter(0n, 0n), node(3n, 0n, [])]) == [B.Row{[1n]}, B.Row{[0n]}] : +List<B.Row>}:
  {==}

# Such a node is no allowed end for the file: the smelter isn't reached.
def not_reached() -> {An.allowed([smelter(0n, 0n), node(3n, 0n, [])], 1n, []) == False{} : Bool}:
  {==}

# The 4x2 in the queue's order and with its node first.
def one_queued() -> {G.links_made([0n, 1n, 2n, 3n, 4n], [0n, 1n, 2n, 3n, 4n], One.one_tiles()) ==
    [B.Row{[4n]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[0n]}] : +List<B.Row>}:
  {==}

# Node first: the smelter then touches it, so the file's link is missing, and the
# smelter has power all the same.
def one_first() -> {G.links_made([4n, 0n, 1n, 2n, 3n], [0n, 1n, 2n, 3n, 4n], One.one_tiles()) ==
    [B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}] : +List<B.Row>}:
  {==}

def one_bare() -> {An.allowed(One.one_tiles(), 4n, []) == True{} : Bool}:
  {==}

# The 2x6 needs its link.
def two_bare() -> {An.allowed(Two.two_tiles(), 5n, []) == False{} : Bool}:
  {==}

# Ten power users stand near and the node of the file comes before its smelter:
# it fills up with them, and the smelter gets no power.
def crowd() -> +List<B.Tile>:
  [phase(4n, 0n), phase(4n, 1n), phase(4n, 2n), phase(4n, 3n), phase(4n, 4n), phase(4n, 5n), phase(5n, 0n), phase(5n, 1n), phase(5n, 2n), phase(5n, 3n),
    node(2n, 3n, [Game.Link{0n, 0n}]), smelter(0n, 0n)]

def node_first() -> {B.row_at(G.links_made([0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n, 9n, 10n, 11n], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n, 9n, 10n, 11n], crowd()), 11n) == [] : +List<Nat>}:
  {==}

# With the node last, as the game queues it, the smelter is linked.
def node_last() -> {B.row_at(G.links_made([0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n, 9n, 11n, 10n], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n, 9n, 10n, 11n], crowd()), 11n) == [10n] : +List<Nat>}:
  {==}
