import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R

def base() -> G.Design:
  G.Design{G.Layout{4n, 2n, [
      G.Tile{G.Factory{Rs.pyratite_mixer()}, 1n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Inverted{}, 0n, 1n, Game.East{}, Some{2n}, None{}, []},
      G.Tile{G.Conveyor{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}]}]},
    [G.Inlet{0n, 1n, Game.West{}, 0n, R.Rate{4n, 0n}},
     G.Inlet{0n, 0n, Game.West{}, 1n, R.Rate{4n, 0n}},
     G.Inlet{0n, 1n, Game.North{}, 2n, R.Rate{4n, 0n}}],
    [P.Outlet{3n, 0n, Game.East{}}],
    [Game.Link{3n, 1n}]}

def main() -> G.Live:
  L.start(G.Job{Rs.pyratite(), base(), M.Nominal{}, B.Luck{[], []}})
