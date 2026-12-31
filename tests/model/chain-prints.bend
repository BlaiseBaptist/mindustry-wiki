import Base
import ../../model/Game.bend as Game
import ../../model/GenBlocks.bend as G
import ../../model/GenBest.bend as Best
import ../../model/GenLaw.bend as L
import ../../model/GenRecipes.bend as Rs
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R

# The chain prints of claude/bend2-chains keep every rule of GenLaw.legal at full
# rate: a node of their own, ports on carrying blocks, one item for each inlet.

def metaglass_8() -> G.Design:
  G.Design{G.Layout{4n, 2n, [
      G.Tile{G.Inverted{}, 0n, 0n, Game.East{}, Some{0n}, None{}, []},
      G.Tile{G.Factory{Rs.kiln_in_metaglass_from_scrap()}, 1n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Armored{}, 3n, 0n, Game.West{}, None{}, None{}, []},
      G.Tile{G.Factory{Rs.pulverizer_in_metaglass_from_scrap()}, 0n, 1n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}, Game.Link{0n, 1n}]}]},
    [G.Inlet{0n, 0n, Game.South{}, 3n, R.Rate{150n, 99n}},
     G.Inlet{3n, 0n, Game.South{}, 0n, R.Rate{150n, 99n}}],
    [P.Outlet{0n, 0n, Game.West{}}],
    [Game.Link{3n, 1n}]}

def metaglass_8_legal() -> M.Yes(L.legal(metaglass_8(), L.Request{Rs.metaglass_from_scrap(), R.Rate{150n, 99n}, [R.Rate{150n, 99n}, R.Rate{0n, 99n}, R.Rate{0n, 99n}, R.Rate{150n, 99n}]})):
  {==}

def metaglass_8_cheap() -> G.Design:
  G.Design{G.Layout{4n, 2n, [
      G.Tile{G.Factory{Rs.kiln_in_metaglass_from_scrap()}, 1n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Factory{Rs.pulverizer_in_metaglass_from_scrap()}, 3n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Conveyor{}, 0n, 1n, Game.West{}, None{}, None{}, []},
      G.Tile{G.Junction{}, 3n, 1n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Node{}, 0n, 0n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}, Game.Link{3n, 0n}]}]},
    [G.Inlet{3n, 1n, Game.North{}, 3n, R.Rate{150n, 99n}},
     G.Inlet{3n, 1n, Game.East{}, 0n, R.Rate{150n, 99n}}],
    [P.Outlet{0n, 1n, Game.West{}}],
    [Game.Link{0n, 0n}]}

def metaglass_8_cheap_legal() -> M.Yes(L.legal(metaglass_8_cheap(), L.Request{Rs.metaglass_from_scrap(), R.Rate{150n, 99n}, [R.Rate{150n, 99n}, R.Rate{0n, 99n}, R.Rate{0n, 99n}, R.Rate{150n, 99n}]})):
  {==}

def silicon_9() -> G.Design:
  G.Design{G.Layout{3n, 3n, [
      G.Tile{G.Inverted{}, 0n, 0n, Game.East{}, Some{3n}, None{}, []},
      G.Tile{G.Factory{Rs.pulverizer_in_silicon_from_scrap()}, 2n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Factory{Rs.silicon_smelter_in_silicon_from_scrap()}, 0n, 1n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Sorter{}, 2n, 1n, Game.East{}, Some{3n}, None{}, []},
      G.Tile{G.Factory{Rs.pulverizer_in_silicon_from_scrap()}, 2n, 2n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Node{}, 1n, 0n, Game.East{}, None{}, None{}, [Game.Link{2n, 0n}, Game.Link{0n, 1n}, Game.Link{2n, 2n}]}]},
    [G.Inlet{2n, 1n, Game.East{}, 2n, R.Rate{300n, 99n}},
     G.Inlet{0n, 0n, Game.South{}, 1n, R.Rate{150n, 99n}}],
    [P.Outlet{0n, 0n, Game.West{}}],
    [Game.Link{1n, 0n}]}

def silicon_9_legal() -> M.Yes(L.legal(silicon_9(), L.Request{Rs.silicon_from_scrap(), R.Rate{150n, 99n}, [R.Rate{0n, 99n}, R.Rate{150n, 99n}, R.Rate{300n, 99n}, R.Rate{0n, 99n}]})):
  {==}

def pyratite_8() -> G.Design:
  G.Design{G.Layout{4n, 2n, [
      G.Tile{G.Sorter{}, 0n, 0n, Game.East{}, Some{4n}, None{}, []},
      G.Tile{G.Factory{Rs.pyratite_mixer_in_pyratite_from_scrap()}, 1n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Sorter{}, 3n, 0n, Game.East{}, Some{0n}, None{}, []},
      G.Tile{G.Factory{Rs.pulverizer_in_pyratite_from_scrap()}, 0n, 1n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}, Game.Link{0n, 1n}]}]},
    [G.Inlet{0n, 0n, Game.West{}, 3n, R.Rate{150n, 99n}},
     G.Inlet{0n, 0n, Game.South{}, 2n, R.Rate{75n, 99n}},
     G.Inlet{3n, 0n, Game.East{}, 0n, R.Rate{150n, 99n}}],
    [P.Outlet{3n, 0n, Game.South{}}],
    [Game.Link{3n, 1n}]}

def pyratite_8_legal() -> M.Yes(L.legal(pyratite_8(), L.Request{Rs.pyratite_from_scrap(), R.Rate{75n, 99n}, [R.Rate{150n, 99n}, R.Rate{0n, 99n}, R.Rate{75n, 99n}, R.Rate{150n, 99n}, R.Rate{0n, 99n}]})):
  {==}

def pyratite_8_cheap() -> G.Design:
  G.Design{G.Layout{4n, 2n, [
      G.Tile{G.Factory{Rs.pulverizer_in_pyratite_from_scrap()}, 0n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Factory{Rs.pyratite_mixer_in_pyratite_from_scrap()}, 1n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Junction{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Sorter{}, 3n, 1n, Game.East{}, Some{0n}, None{}, []},
      G.Tile{G.Node{}, 3n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{1n, 0n}]}]},
    [G.Inlet{0n, 1n, Game.North{}, 3n, R.Rate{150n, 99n}},
     G.Inlet{0n, 1n, Game.West{}, 2n, R.Rate{75n, 99n}},
     G.Inlet{3n, 1n, Game.East{}, 0n, R.Rate{150n, 99n}}],
    [P.Outlet{3n, 1n, Game.North{}}],
    [Game.Link{3n, 0n}]}

def pyratite_8_cheap_legal() -> M.Yes(L.legal(pyratite_8_cheap(), L.Request{Rs.pyratite_from_scrap(), R.Rate{75n, 99n}, [R.Rate{150n, 99n}, R.Rate{0n, 99n}, R.Rate{75n, 99n}, R.Rate{150n, 99n}, R.Rate{0n, 99n}]})):
  {==}

def metaglass_9() -> G.Design:
  G.Design{G.Layout{3n, 3n, [
      G.Tile{G.Inverted{}, 0n, 0n, Game.East{}, Some{1n}, None{}, []},
      G.Tile{G.Factory{Rs.pulverizer_in_metaglass_from_scrap()}, 2n, 0n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Factory{Rs.kiln_in_metaglass_from_scrap()}, 0n, 1n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Sorter{}, 2n, 1n, Game.East{}, Some{1n}, None{}, []},
      G.Tile{G.Factory{Rs.pulverizer_in_metaglass_from_scrap()}, 2n, 2n, Game.East{}, None{}, None{}, []},
      G.Tile{G.Node{}, 1n, 0n, Game.East{}, None{}, None{}, [Game.Link{2n, 0n}, Game.Link{0n, 1n}, Game.Link{2n, 2n}]}]},
    [G.Inlet{2n, 1n, Game.East{}, 3n, R.Rate{200n, 99n}},
     G.Inlet{0n, 0n, Game.South{}, 0n, R.Rate{200n, 99n}}],
    [P.Outlet{0n, 0n, Game.West{}}],
    [Game.Link{1n, 0n}]}

def metaglass_9_legal() -> M.Yes(L.legal(metaglass_9(), L.Request{Rs.metaglass_from_scrap(), R.Rate{200n, 99n}, [R.Rate{200n, 99n}, R.Rate{0n, 99n}, R.Rate{0n, 99n}, R.Rate{200n, 99n}]})):
  {==}
