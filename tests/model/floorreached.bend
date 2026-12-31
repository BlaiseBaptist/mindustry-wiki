import Base
import ../../model/Final.bend as F
import ../../model/Game.bend as Game
import ../../model/GenBlocks.bend as G
import ../../model/GenLaw.bend as L
import ../../model/GenRecipes.bend as Re
import ../../model/Ports.bend as P
import ../../model/Rate.bend as Rate

# The best prints known, each legal for all that its machines can make and exactly
# as large as the size limit for that many machines (the tables in
# model/FloorSide*.bend). So those limits can't be raised. That these prints keep
# up is tested, not proved here. Written by explore/floor/reached.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# 47eb557:explore/finder/results/prints/graphite-k1-3x2-hardy1.00.json
def graphite_k1() -> G.Design:
  G.Design{G.Layout{12n, 12n, [G.Tile{G.Factory{Re.graphite_press()}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 2n, 0n, Game.West{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 2n, 1n, Game.North{}, None{}, None{}, []}]},
    [G.Inlet{2n, 0n, Game.East{}, 1n, Rate.Rate{4n, 2n}}], [P.Outlet{2n, 1n, Game.North{}}], []}

def graphite_k1_legal() -> Yes(L.legal(graphite_k1(), L.Request{Re.graphite(), Rate.Rate{2n, 2n}, [Rate.Rate{0n, 0n}, Rate.Rate{4n, 2n}]})):
  {==}

def graphite_k1_tiles() -> {F.area_of(L.bounds(G.tiles_of(graphite_k1()))) == 6n : Nat}:
  {==}

# 47eb557:explore/finder/results/prints/graphite-k2-5x2-hardy2.00.json
def graphite_k2() -> G.Design:
  G.Design{G.Layout{12n, 12n, [G.Tile{G.Factory{Re.graphite_press()}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Re.graphite_press()}, 3n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Sorter{}, 2n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 2n, 1n, Game.North{}, None{}, None{}, []}]},
    [G.Inlet{2n, 0n, Game.South{}, 1n, Rate.Rate{8n, 2n}}], [P.Outlet{2n, 1n, Game.North{}}], []}

def graphite_k2_legal() -> Yes(L.legal(graphite_k2(), L.Request{Re.graphite(), Rate.Rate{4n, 2n}, [Rate.Rate{0n, 0n}, Rate.Rate{8n, 2n}]})):
  {==}

def graphite_k2_tiles() -> {F.area_of(L.bounds(G.tiles_of(graphite_k2()))) == 10n : Nat}:
  {==}

# 47eb557:explore/finder/results/prints/graphite-k3-4x4-hardy3.00.json
def graphite_k3() -> G.Design:
  G.Design{G.Layout{12n, 12n, [G.Tile{G.Factory{Re.graphite_press()}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Re.graphite_press()}, 2n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Re.graphite_press()}, 1n, 2n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Inverted{}, 0n, 2n, Game.East{}, Some{0n}, None{}, []},
    G.Tile{G.Unloader{}, 3n, 2n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Router{}, 0n, 3n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Inverted{}, 3n, 3n, Game.East{}, Some{0n}, None{}, []}]},
    [G.Inlet{0n, 3n, Game.North{}, 1n, Rate.Rate{4n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}, P.Outlet{3n, 3n, Game.East{}}], []}

def graphite_k3_legal() -> Yes(L.legal(graphite_k3(), L.Request{Re.graphite(), Rate.Rate{2n, 0n}, [Rate.Rate{0n, 0n}, Rate.Rate{4n, 0n}]})):
  {==}

def graphite_k3_tiles() -> {F.area_of(L.bounds(G.tiles_of(graphite_k3()))) == 16n : Nat}:
  {==}

# 47eb557:explore/finder/results/prints/graphite-k4-5x4-hardy4.00.json
def graphite_k4() -> G.Design:
  G.Design{G.Layout{12n, 12n, [G.Tile{G.Factory{Re.graphite_press()}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Re.graphite_press()}, 3n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Re.graphite_press()}, 0n, 2n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Re.graphite_press()}, 3n, 2n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Router{}, 2n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Router{}, 2n, 1n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Sorter{}, 2n, 2n, Game.East{}, Some{0n}, None{}, []},
    G.Tile{G.Conveyor{}, 2n, 3n, Game.North{}, None{}, None{}, []}]},
    [G.Inlet{2n, 0n, Game.South{}, 1n, Rate.Rate{16n, 2n}}], [P.Outlet{2n, 3n, Game.North{}}], []}

def graphite_k4_legal() -> Yes(L.legal(graphite_k4(), L.Request{Re.graphite(), Rate.Rate{8n, 2n}, [Rate.Rate{0n, 0n}, Rate.Rate{16n, 2n}]})):
  {==}

def graphite_k4_tiles() -> {F.area_of(L.bounds(G.tiles_of(graphite_k4()))) == 20n : Nat}:
  {==}

# 47eb557:explore/finder/results/prints/graphite-k5-6x4-hardy5.00.json
def graphite_k5() -> G.Design:
  G.Design{G.Layout{12n, 12n, [G.Tile{G.Factory{Re.graphite_press()}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Re.graphite_press()}, 4n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Re.graphite_press()}, 2n, 1n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Re.graphite_press()}, 0n, 2n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Re.graphite_press()}, 4n, 2n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Overflow{}, 2n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Inverted{}, 3n, 0n, Game.East{}, Some{0n}, None{}, []},
    G.Tile{G.Inverted{}, 2n, 3n, Game.East{}, Some{0n}, None{}, []},
    G.Tile{G.Unloader{}, 3n, 3n, Game.East{}, None{}, None{}, []}]},
    [G.Inlet{2n, 0n, Game.South{}, 1n, Rate.Rate{20n, 2n}}], [P.Outlet{3n, 0n, Game.South{}}, P.Outlet{2n, 3n, Game.North{}}], []}

def graphite_k5_legal() -> Yes(L.legal(graphite_k5(), L.Request{Re.graphite(), Rate.Rate{10n, 2n}, [Rate.Rate{0n, 0n}, Rate.Rate{20n, 2n}]})):
  {==}

def graphite_k5_tiles() -> {F.area_of(L.bounds(G.tiles_of(graphite_k5()))) == 24n : Nat}:
  {==}

# 1735369:tests/fixtures/banks/graphite/k6-5x6.json
def graphite_k6() -> G.Design:
  G.Design{G.Layout{12n, 12n, [G.Tile{G.Factory{Re.graphite_press()}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Re.graphite_press()}, 3n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Re.graphite_press()}, 0n, 2n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Re.graphite_press()}, 3n, 2n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Re.graphite_press()}, 0n, 4n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Re.graphite_press()}, 3n, 4n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Armored{}, 2n, 0n, Game.North{}, None{}, None{}, []},
    G.Tile{G.Router{}, 2n, 1n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Junction{}, 2n, 2n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Overflow{}, 2n, 3n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Inverted{}, 2n, 4n, Game.East{}, Some{1n}, None{}, []},
    G.Tile{G.Conveyor{}, 2n, 5n, Game.North{}, None{}, None{}, []}]},
    [G.Inlet{2n, 0n, Game.South{}, 1n, Rate.Rate{8n, 0n}}], [P.Outlet{2n, 5n, Game.North{}}], []}

def graphite_k6_legal() -> Yes(L.legal(graphite_k6(), L.Request{Re.graphite(), Rate.Rate{4n, 0n}, [Rate.Rate{0n, 0n}, Rate.Rate{8n, 0n}]})):
  {==}

def graphite_k6_tiles() -> {F.area_of(L.bounds(G.tiles_of(graphite_k6()))) == 30n : Nat}:
  {==}

# 47eb557:explore/finder/results/prints/metaglass-k1-4x2-hardy1.00.json
def metaglass_k1() -> G.Design:
  G.Design{G.Layout{12n, 12n, [G.Tile{G.Factory{Re.kiln()}, 1n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 3n, 0n, Game.West{}, None{}, None{}, []},
    G.Tile{G.Node{}, 0n, 1n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 3n, 1n, Game.North{}, None{}, None{}, []}]},
    [G.Inlet{0n, 0n, Game.South{}, 0n, Rate.Rate{2n, 0n}}, G.Inlet{3n, 0n, Game.South{}, 2n, Rate.Rate{2n, 0n}}], [P.Outlet{3n, 1n, Game.North{}}], [Game.Link{0n, 1n}]}

def metaglass_k1_legal() -> Yes(L.legal(metaglass_k1(), L.Request{Re.metaglass(), Rate.Rate{2n, 0n}, [Rate.Rate{2n, 0n}, Rate.Rate{0n, 0n}, Rate.Rate{2n, 0n}]})):
  {==}

def metaglass_k1_tiles() -> {F.area_of(L.bounds(G.tiles_of(metaglass_k1()))) == 8n : Nat}:
  {==}

# 47eb557:explore/finder/results/prints/metaglass-k2-6x2-hardy2.00.json
def metaglass_k2() -> G.Design:
  G.Design{G.Layout{12n, 12n, [G.Tile{G.Factory{Re.kiln()}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Re.kiln()}, 4n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Inverted{}, 2n, 0n, Game.East{}, Some{0n}, None{}, []},
    G.Tile{G.Sorter{}, 3n, 0n, Game.East{}, Some{0n}, None{}, []},
    G.Tile{G.Node{}, 2n, 1n, Game.East{}, None{}, None{}, [Game.Link{4n, 0n}]},
    G.Tile{G.Conveyor{}, 3n, 1n, Game.North{}, None{}, None{}, []}]},
    [G.Inlet{2n, 0n, Game.South{}, 0n, Rate.Rate{4n, 0n}}, G.Inlet{3n, 0n, Game.South{}, 2n, Rate.Rate{4n, 0n}}], [P.Outlet{3n, 1n, Game.North{}}], [Game.Link{2n, 1n}]}

def metaglass_k2_legal() -> Yes(L.legal(metaglass_k2(), L.Request{Re.metaglass(), Rate.Rate{4n, 0n}, [Rate.Rate{4n, 0n}, Rate.Rate{0n, 0n}, Rate.Rate{4n, 0n}]})):
  {==}

def metaglass_k2_tiles() -> {F.area_of(L.bounds(G.tiles_of(metaglass_k2()))) == 12n : Nat}:
  {==}

# 47eb557:explore/finder/results/prints/pyratite-k1-4x2-hardy1.00.json
def pyratite_k1() -> G.Design:
  G.Design{G.Layout{12n, 12n, [G.Tile{G.Factory{Re.pyratite_mixer()}, 1n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Node{}, 3n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 0n, 1n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Sorter{}, 3n, 1n, Game.East{}, Some{1n}, None{}, []}]},
    [G.Inlet{0n, 0n, Game.South{}, 2n, Rate.Rate{3n, 3n}}, G.Inlet{0n, 1n, Game.North{}, 0n, Rate.Rate{3n, 1n}}, G.Inlet{3n, 1n, Game.East{}, 1n, Rate.Rate{3n, 1n}}], [P.Outlet{3n, 1n, Game.North{}}], [Game.Link{3n, 0n}]}

def pyratite_k1_legal() -> Yes(L.legal(pyratite_k1(), L.Request{Re.pyratite(), Rate.Rate{3n, 3n}, [Rate.Rate{3n, 1n}, Rate.Rate{3n, 1n}, Rate.Rate{3n, 3n}, Rate.Rate{0n, 0n}]})):
  {==}

def pyratite_k1_tiles() -> {F.area_of(L.bounds(G.tiles_of(pyratite_k1()))) == 8n : Nat}:
  {==}

# 47eb557:explore/finder/results/prints/pyratite-k2-4x3-hardy2.00.json
def pyratite_k2() -> G.Design:
  G.Design{G.Layout{12n, 12n, [G.Tile{G.Factory{Re.pyratite_mixer()}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Re.pyratite_mixer()}, 2n, 1n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Inverted{}, 2n, 0n, Game.East{}, Some{2n}, None{}, []},
    G.Tile{G.Underflow{}, 3n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Node{}, 0n, 2n, Game.East{}, None{}, None{}, [Game.Link{2n, 1n}]},
    G.Tile{G.Conveyor{}, 1n, 2n, Game.North{}, None{}, None{}, []}]},
    [G.Inlet{2n, 0n, Game.South{}, 2n, Rate.Rate{3n, 1n}}, G.Inlet{3n, 0n, Game.East{}, 0n, Rate.Rate{3n, 0n}}, G.Inlet{3n, 0n, Game.South{}, 1n, Rate.Rate{3n, 0n}}], [P.Outlet{1n, 2n, Game.North{}}], [Game.Link{0n, 2n}]}

def pyratite_k2_legal() -> Yes(L.legal(pyratite_k2(), L.Request{Re.pyratite(), Rate.Rate{3n, 1n}, [Rate.Rate{3n, 0n}, Rate.Rate{3n, 0n}, Rate.Rate{3n, 1n}, Rate.Rate{0n, 0n}]})):
  {==}

def pyratite_k2_tiles() -> {F.area_of(L.bounds(G.tiles_of(pyratite_k2()))) == 12n : Nat}:
  {==}

# 47eb557:explore/finder/results/prints/phase-k1-4x2-hardy1.00.json
def phase_k1() -> G.Design:
  G.Design{G.Layout{12n, 12n, [G.Tile{G.Factory{Re.phase_weaver()}, 1n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 3n, 0n, Game.West{}, None{}, None{}, []},
    G.Tile{G.Node{}, 0n, 1n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Junction{}, 3n, 1n, Game.East{}, None{}, None{}, []}]},
    [G.Inlet{0n, 0n, Game.West{}, 1n, Rate.Rate{2n, 0n}}, G.Inlet{3n, 1n, Game.North{}, 0n, Rate.Rate{5n, 0n}}], [P.Outlet{3n, 1n, Game.East{}}], [Game.Link{0n, 1n}]}

def phase_k1_legal() -> Yes(L.legal(phase_k1(), L.Request{Re.phase_fabric(), Rate.Rate{1n, 1n}, [Rate.Rate{5n, 0n}, Rate.Rate{2n, 0n}, Rate.Rate{0n, 0n}]})):
  {==}

def phase_k1_tiles() -> {F.area_of(L.bounds(G.tiles_of(phase_k1()))) == 8n : Nat}:
  {==}

# 47eb557:explore/finder/results/prints/phase-k2-6x2-hardy2.00.json
def phase_k2() -> G.Design:
  G.Design{G.Layout{12n, 12n, [G.Tile{G.Factory{Re.phase_weaver()}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Re.phase_weaver()}, 4n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Inverted{}, 2n, 0n, Game.East{}, Some{1n}, None{}, []},
    G.Tile{G.Sorter{}, 3n, 0n, Game.East{}, Some{1n}, None{}, []},
    G.Tile{G.Node{}, 2n, 1n, Game.East{}, None{}, None{}, [Game.Link{4n, 0n}]},
    G.Tile{G.Conveyor{}, 3n, 1n, Game.North{}, None{}, None{}, []}]},
    [G.Inlet{2n, 0n, Game.South{}, 1n, Rate.Rate{4n, 0n}}, G.Inlet{3n, 0n, Game.South{}, 0n, Rate.Rate{10n, 0n}}], [P.Outlet{3n, 1n, Game.North{}}], [Game.Link{2n, 1n}]}

def phase_k2_legal() -> Yes(L.legal(phase_k2(), L.Request{Re.phase_fabric(), Rate.Rate{1n, 0n}, [Rate.Rate{10n, 0n}, Rate.Rate{4n, 0n}, Rate.Rate{0n, 0n}]})):
  {==}

def phase_k2_tiles() -> {F.area_of(L.bounds(G.tiles_of(phase_k2()))) == 12n : Nat}:
  {==}

# 47eb557:explore/finder/results/prints/silicon-k1-4x2-hardy1.00.json
def silicon_k1() -> G.Design:
  G.Design{G.Layout{12n, 12n, [G.Tile{G.Factory{Re.silicon_smelter()}, 1n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 3n, 0n, Game.West{}, None{}, None{}, []},
    G.Tile{G.Node{}, 0n, 1n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 3n, 1n, Game.North{}, None{}, None{}, []}]},
    [G.Inlet{0n, 0n, Game.South{}, 1n, Rate.Rate{3n, 1n}}, G.Inlet{3n, 0n, Game.South{}, 0n, Rate.Rate{3n, 0n}}], [P.Outlet{3n, 1n, Game.North{}}], [Game.Link{0n, 1n}]}

def silicon_k1_legal() -> Yes(L.legal(silicon_k1(), L.Request{Re.silicon(), Rate.Rate{3n, 1n}, [Rate.Rate{3n, 0n}, Rate.Rate{3n, 1n}, Rate.Rate{0n, 0n}]})):
  {==}

def silicon_k1_tiles() -> {F.area_of(L.bounds(G.tiles_of(silicon_k1()))) == 8n : Nat}:
  {==}

# 47eb557:explore/finder/results/prints/silicon-k2-6x2-hardy2.00.json
def silicon_k2() -> G.Design:
  G.Design{G.Layout{12n, 12n, [G.Tile{G.Factory{Re.silicon_smelter()}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Re.silicon_smelter()}, 4n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Inverted{}, 2n, 0n, Game.East{}, Some{1n}, None{}, []},
    G.Tile{G.Sorter{}, 3n, 0n, Game.East{}, Some{1n}, None{}, []},
    G.Tile{G.Node{}, 2n, 1n, Game.East{}, None{}, None{}, [Game.Link{4n, 0n}]},
    G.Tile{G.Conveyor{}, 3n, 1n, Game.North{}, None{}, None{}, []}]},
    [G.Inlet{2n, 0n, Game.South{}, 1n, Rate.Rate{3n, 0n}}, G.Inlet{3n, 0n, Game.South{}, 0n, Rate.Rate{6n, 0n}}], [P.Outlet{3n, 1n, Game.North{}}], [Game.Link{2n, 1n}]}

def silicon_k2_legal() -> Yes(L.legal(silicon_k2(), L.Request{Re.silicon(), Rate.Rate{3n, 0n}, [Rate.Rate{6n, 0n}, Rate.Rate{3n, 0n}, Rate.Rate{0n, 0n}]})):
  {==}

def silicon_k2_tiles() -> {F.area_of(L.bounds(G.tiles_of(silicon_k2()))) == 12n : Nat}:
  {==}

# 47eb557:explore/finder/results/prints/surge-k1-5x3-hardy1.00.json
def surge_k1() -> G.Design:
  G.Design{G.Layout{12n, 12n, [G.Tile{G.Factory{Re.surge_smelter()}, 1n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 4n, 0n, Game.West{}, None{}, None{}, []},
    G.Tile{G.Node{}, 0n, 1n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 4n, 1n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 0n, 2n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 4n, 2n, Game.West{}, None{}, None{}, []}]},
    [G.Inlet{0n, 0n, Game.South{}, 0n, Rate.Rate{12n, 4n}}, G.Inlet{0n, 2n, Game.West{}, 1n, Rate.Rate{16n, 4n}}, G.Inlet{4n, 2n, Game.North{}, 2n, Rate.Rate{8n, 4n}}, G.Inlet{4n, 0n, Game.South{}, 3n, Rate.Rate{12n, 4n}}], [P.Outlet{4n, 1n, Game.East{}}], [Game.Link{0n, 1n}]}

def surge_k1_legal() -> Yes(L.legal(surge_k1(), L.Request{Re.surge_alloy(), Rate.Rate{4n, 4n}, [Rate.Rate{12n, 4n}, Rate.Rate{16n, 4n}, Rate.Rate{8n, 4n}, Rate.Rate{12n, 4n}, Rate.Rate{0n, 0n}]})):
  {==}

def surge_k1_tiles() -> {F.area_of(L.bounds(G.tiles_of(surge_k1()))) == 15n : Nat}:
  {==}
