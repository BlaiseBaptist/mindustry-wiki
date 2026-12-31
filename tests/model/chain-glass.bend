import Base
import ../../model/Game.bend as Game
import ../../model/GenBlocks.bend as G
import ../../model/GenLaw.bend as L
import ../../model/GenRecipes.bend as Rs
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R

# The 4x2 for metaglass from lead and scrap whose lead comes through a sorter: legal at the full rate.
def print() -> G.Design:
  G.Design{G.Layout{4n, 2n, [
      G.Tile{G.Factory{Rs.pulverizer_in_metaglass_from_scrap()}, 0n, 1n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Factory{Rs.kiln_in_metaglass_from_scrap()}, 1n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Inverted{}, 0n, 0n, Game.East{}, Some{0n}, None{}, []},
      G.Tile{G.Sorter{}, 3n, 0n, Game.East{}, Some{0n}, None{}, []},
      G.Tile{G.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{0n, 1n}, Game.Link{1n, 0n}]}]},
    [G.Inlet{0n, 0n, Game.South{}, 3n, R.Rate{150n, 99n}},
     G.Inlet{3n, 0n, Game.East{}, 0n, R.Rate{150n, 99n}}],
    [P.Outlet{0n, 0n, Game.West{}}],
    [Game.Link{3n, 1n}]}

def print_legal() -> M.Yes(L.legal(print(), L.Request{Rs.metaglass_from_scrap(), R.Rate{150n, 99n}, [R.Rate{150n, 99n}, R.Rate{0n, 99n}, R.Rate{0n, 99n}, R.Rate{150n, 99n}]})):
  {==}
