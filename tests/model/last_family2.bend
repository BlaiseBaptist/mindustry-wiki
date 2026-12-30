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

# (7, 0) rot0 [Span(true, 99), Span(true, 0), Gate(false), Gate(true), Router] [(0, 3, Exit), (2, 1, Exit), (3, 1, In(0)), (4, 1, In(1))], shuffled
def d(+a: Rate.Rate, +b: Rate.Rate) -> B.Design:
  B.Design{B.Layout{2n, 11n, [B.Tile{B.Underflow{}, 0n, 3n, Game.South{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 0n, 4n, Game.South{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 0n, 0n, Game.South{}, None{}, None{}, []}, B.Tile{B.Phase{}, 1n, 8n, Game.South{}, None{}, None{}, []}, B.Tile{B.Node{}, 1n, 3n, Game.South{}, None{}, None{}, [Game.Link{0n, 9n}, Game.Link{0n, 6n}, Game.Link{0n, 4n}, Game.Link{0n, 0n}, Game.Link{1n, 8n}, Game.Link{1n, 2n}]}, B.Tile{B.Router{}, 0n, 2n, Game.South{}, None{}, None{}, []}, B.Tile{B.Phase{}, 1n, 2n, Game.South{}, None{}, Some{Game.Link{1n, 8n}}, []}, B.Tile{B.Smelter{}, 0n, 9n, Game.South{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 0n, 6n, Game.South{}, None{}, None{}, []}, B.Tile{B.Overflow{}, 0n, 8n, Game.South{}, None{}, None{}, []}]}, [P.Inlet{0n, 3n, Game.West{}, M.Sand{}, a}, P.Inlet{0n, 2n, Game.West{}, M.Coal{}, b}], [P.Outlet{1n, 8n, Game.East{}}, P.Outlet{0n, 8n, Game.West{}}], [Game.Link{1n, 3n}]}

def trail() -> S.Trail:
  S.Trail{B.Luck{[B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[3n]}, B.Row{[]}, B.Row{[2n]}, B.Row{[3n]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[3n]}, B.Row{[0n]}], []}, 1n, [11n, 5n, 6n, 3n, 12n]}

def rushed(+a: Rate.Rate, +b: Rate.Rate) -> M.Yes(S.rushed(d(a, b), trail())):
  {==}

def never(+q: Rate.Request, +n: Nat, +a: Rate.Rate, +b: Rate.Rate, +four: Last.Needs_four(q, n), w: L.works(q, d(a, b), n)) -> Empty:
  F.family_fails(q, d(a, b), n, (trail(), rushed(a, b)), four, w)
