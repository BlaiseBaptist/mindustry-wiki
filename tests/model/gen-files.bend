import Base
import ../../model/Game.bend as Game
import ../../model/GenBlocks.bend as G
import ../../model/GenFile.bend as Fl
import ../../model/GenFiles.bend as Gf
import ../../model/GenRecipes.bend as Rs

# GenFiles.bend: files of recipes other than silicon.

def at(b: G.Block, x: Nat, y: Nat, i: Maybe<&2, Nat>, to: Maybe<&2, Game.Link>, ls: +List<Game.Link>) -> G.Tile:
  G.Tile{b, x, y, Game.East{}, i, to, ls}

def some_print() -> G.Layout:
  G.Layout{9n, 3n, [at(G.Factory{Rs.kiln()}, 0n, 0n, None{}, None{}, Nil{}), at(G.Large{}, 2n, 0n, None{}, None{}, [Game.Link{0n, 0n}]),
    at(G.Unloader{}, 4n, 0n, Some{1n}, None{}, Nil{}), at(G.Bridge{}, 5n, 0n, None{}, Some{Game.Link{8n, 0n}}, Nil{}), at(G.Bridge{}, 8n, 0n, None{}, None{}, Nil{})]}

# A print with a link, a far bridge end and settings can be written.
def ready() -> {Gf.pasted_back(Rs.metaglass(), some_print()) == Some{some_print()} : Maybe<&2, G.Layout>}:
  {==}

# The far end says that it goes nowhere: 200 tiles up.
def nowhere() -> {Gf.nowhere(G.Bridge{}, None{}, 8n, 0n) == Some{Game.Link{8n, 200n}} : Maybe<&2, Game.Link>}:
  {==}

# A kiln is no maker of phase fabric, a pipe is no part of a dry print, and an
# unloader can't be set to an item the recipe doesn't have; a sorter can.
def foreign() -> {Gf.tile_of(Rs.phase_fabric(), Fl.Tile{Fl.Kiln{}, 0n, 0n, Game.East{}, None{}, None{}, Nil{}}) == None{} : Maybe<&2, G.Tile>}:
  {==}

def pipe() -> {Gf.tile_of(Rs.metaglass(), Fl.Tile{Fl.Conduit{}, 0n, 0n, Game.East{}, None{}, None{}, Nil{}}) == None{} : Maybe<&2, G.Tile>}:
  {==}

def strange() -> {Gf.tile_of(Rs.metaglass(), Fl.Tile{Fl.Unloader{}, 0n, 0n, Game.East{}, Some{15n}, None{}, Nil{}}) == None{} : Maybe<&2, G.Tile>}:
  {==}

def harmless() -> {Gf.tile_of(Rs.metaglass(), Fl.Tile{Fl.Sorter{}, 0n, 0n, Game.East{}, Some{15n}, None{}, Nil{}}) == Some{at(G.Sorter{}, 0n, 0n, None{}, None{}, Nil{})} : Maybe<&2, G.Tile>}:
  {==}
