import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Law.bend as L
import ../../model/Strips.bend as S

# One design for each of the 23 skeletons of explore/strips that leak, and dry ones: four smelters in
# 11x2 with the smelters at x = 0, 3, 6, 9 (node at 5, 0) or 0, 3, 5, 9 (node at 7, 0). a and b are the
# rates of the coal and the sand inlet; the proofs hold for all.

# Every block between the smelters serves its last neighbour first: the outside, if it is an outlet.
def sink_first() -> B.Luck:
  B.Luck{[B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[3n]}, B.Row{[3n]}, B.Row{[3n]}, B.Row{[3n]}, B.Row{[3n]}], []}

def leak_0(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 2n, 0n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 8n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 1n, Game.East{}, None{}, Some{Game.Link{2n, 1n}}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 1n}, Game.Link{8n, 1n}]}]},
    [P.Inlet{8n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{2n, 1n, Game.North{}, M.Coal{}, b}], [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{5n, 0n}]}

def leak_0_seen(+a: R.Rate, +b: R.Rate) -> M.Yes(S.leaks(leak_0(a, b), sink_first(), 17n)):
  {==}

def leak_0_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +four: S.Needs_four(q, n), w: L.works(q, leak_0(a, b), n)) -> Empty:
  S.leak_fails(q, leak_0(a, b), n, S.needs_wanted(q, n, four), sink_first(), 17n, leak_0_seen(a, b), w)

