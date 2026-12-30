# Law test for model/LastFamily.bend: a design with a trail never works. Written by explore/last/family_tests.py.
import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/Last.bend as Last
import ../../model/LastFamily.bend as F
import ../../model/LastSplit.bend as S
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as Rate

# (7, 0) rot0 [Span(true, 99), Span(true, 0), Gate(false), Router, Router] [(2, 1, Exit), (3, 1, In(1)), (4, 1, In(0))], shuffled
def d(+a: Rate.Rate, +b: Rate.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [B.Tile{B.Router{}, 2n, 0n, Game.West{}, None{}, None{}, []}, B.Tile{B.Node{}, 3n, 1n, Game.West{}, None{}, None{}, [Game.Link{9n, 0n}, Game.Link{6n, 0n}, Game.Link{4n, 0n}, Game.Link{0n, 0n}, Game.Link{8n, 1n}, Game.Link{2n, 1n}]}, B.Tile{B.Smelter{}, 9n, 0n, Game.West{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 4n, 0n, Game.West{}, None{}, None{}, []}, B.Tile{B.Phase{}, 2n, 1n, Game.West{}, None{}, Some{Game.Link{8n, 1n}}, []}, B.Tile{B.Smelter{}, 0n, 0n, Game.West{}, None{}, None{}, []}, B.Tile{B.Overflow{}, 8n, 0n, Game.West{}, None{}, None{}, []}, B.Tile{B.Phase{}, 8n, 1n, Game.West{}, None{}, None{}, []}, B.Tile{B.Router{}, 3n, 0n, Game.West{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 6n, 0n, Game.West{}, None{}, None{}, []}]}, [P.Inlet{2n, 0n, Game.South{}, M.Sand{}, a}, P.Inlet{3n, 0n, Game.South{}, M.Coal{}, b}], [P.Outlet{8n, 0n, Game.South{}}], [Game.Link{3n, 1n}]}

def trail() -> S.Trail:
  S.Trail{B.Luck{[B.Row{[0n]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[3n]}, B.Row{[]}, B.Row{[]}, B.Row{[1n]}, B.Row{[]}, B.Row{[]}, B.Row{[3n]}, B.Row{[]}, B.Row{[0n]}], []}, 0n, [10n, 0n, 4n, 7n, 12n]}

def rushed(+a: Rate.Rate, +b: Rate.Rate) -> M.Yes(S.rushed(d(a, b), trail())):
  {==}

def never(+q: Rate.Request, +n: Nat, +a: Rate.Rate, +b: Rate.Rate, +four: Last.Needs_four(q, n), w: L.works(q, d(a, b), n)) -> Empty:
  F.family_fails(q, d(a, b), n, (trail(), rushed(a, b)), four, w)
