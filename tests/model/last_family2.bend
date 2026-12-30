# Law test for model/LastFamily.bend: a design with a trail never works. Written by explore/last/family_tests.py.
import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/Last.bend as Last
import ../../model/LastFamily.bend as F
import ../../model/LastGiven.bend as G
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

def full() -> B.Design:
  B.Design{B.Layout{2n, 11n, [B.Tile{B.Underflow{}, 0n, 3n, Game.South{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 0n, 4n, Game.South{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 0n, 0n, Game.South{}, None{}, None{}, []}, B.Tile{B.Phase{}, 1n, 8n, Game.South{}, None{}, None{}, []}, B.Tile{B.Node{}, 1n, 3n, Game.South{}, None{}, None{}, [Game.Link{0n, 9n}, Game.Link{0n, 6n}, Game.Link{0n, 4n}, Game.Link{0n, 0n}, Game.Link{1n, 8n}, Game.Link{1n, 2n}]}, B.Tile{B.Router{}, 0n, 2n, Game.South{}, None{}, None{}, []}, B.Tile{B.Phase{}, 1n, 2n, Game.South{}, None{}, Some{Game.Link{1n, 8n}}, []}, B.Tile{B.Smelter{}, 0n, 9n, Game.South{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 0n, 6n, Game.South{}, None{}, None{}, []}, B.Tile{B.Overflow{}, 0n, 8n, Game.South{}, None{}, None{}, []}]}, [P.Inlet{0n, 3n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 8n, Game.East{}}, P.Outlet{0n, 8n, Game.West{}}], [Game.Link{1n, 3n}]}

def site() -> B.Site:
  B.Site{[B.Tile{B.Underflow{}, 4n, 7n, Game.South{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 4n, 8n, Game.South{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 4n, 4n, Game.South{}, None{}, None{}, []}, B.Tile{B.Phase{}, 5n, 12n, Game.South{}, None{}, None{}, []}, B.Tile{B.Node{}, 5n, 7n, Game.South{}, None{}, None{}, [Game.Link{4n, 13n}, Game.Link{4n, 10n}, Game.Link{4n, 8n}, Game.Link{4n, 4n}, Game.Link{5n, 12n}, Game.Link{5n, 6n}]}, B.Tile{B.Router{}, 4n, 6n, Game.South{}, None{}, None{}, []}, B.Tile{B.Phase{}, 5n, 6n, Game.South{}, None{}, Some{Game.Link{5n, 12n}}, []}, B.Tile{B.Smelter{}, 4n, 13n, Game.South{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 4n, 10n, Game.South{}, None{}, None{}, []}, B.Tile{B.Overflow{}, 4n, 12n, Game.South{}, None{}, None{}, []}, B.Tile{B.Titanium{}, 3n, 7n, Game.East{}, None{}, None{}, []}, B.Tile{B.Titanium{}, 3n, 6n, Game.East{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 6n, 12n, Game.East{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 3n, 12n, Game.West{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 2n, 7n, Game.East{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 2n, 6n, Game.East{}, None{}, None{}, []}, B.Tile{B.Void{}, 7n, 12n, Game.East{}, None{}, None{}, []}, B.Tile{B.Void{}, 2n, 12n, Game.West{}, None{}, None{}, []}], [B.Feed{Some{10n}, Game.East{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.East{}, 15n, M.Coal{}, Rate.Rate{11n, 59n}}], [4n], []}

def plant() -> B.Plant:
  B.Plant{[B.Gate{B.Under{}, None{}, B.Four{Some{4n}, Some{1n}, Some{10n}, Some{5n}}}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.South{}}, B.Way{4n, Game.South{}}, B.Way{8n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.North{}}, B.Way{6n, Game.North{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, True{}, False{}}, [B.Way{12n, Game.East{}}, B.Way{7n, Game.North{}}, B.Way{8n, Game.South{}}, B.Way{9n, Game.West{}}]}, B.Fixed{}, B.Hub{[B.Way{6n, Game.East{}}, B.Way{0n, Game.North{}}, B.Way{2n, Game.South{}}, B.Way{11n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{3n, Game.North{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{5n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{4n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.South{}}, B.Way{9n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.South{}}, B.Way{3n, Game.North{}}, B.Way{9n, Game.North{}}]}, B.Gate{B.Over{}, None{}, B.Four{Some{3n}, Some{7n}, Some{13n}, Some{8n}}}, B.Track{43003360, False{}, Game.East{}, Some{0n}, False{}}, B.Track{43003360, False{}, Game.East{}, Some{5n}, False{}}, B.Track{18790482, False{}, Game.East{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.West{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.East{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.East{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.East{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.East{}, 15n, M.Coal{}, Rate.Rate{11n, 59n}}]}

def is_full(+a: Rate.Rate, +b: Rate.Rate) -> {full() == Last.filled(d(a, b)) : B.Design}:
  {==}

def is_site() -> {site() == B.site(full()) : B.Site}:
  {==}

def is_plant() -> {plant() == B.plant_of(site(), M.Nominal{}, S.luck_of(trail())) : B.Plant}:
  {==}

def runs() -> M.Yes(S.rushes(60n, S.parts_of(plant()), S.feeds_of(plant()), trail())):
  {==}

def never(+q: Rate.Request, +n: Nat, +a: Rate.Rate, +b: Rate.Rate, +four: Last.Needs_four(q, n), w: L.works(q, d(a, b), n)) -> Empty:
  F.family_fails(q, d(a, b), n, (trail(), G.given(d(a, b), trail(), full(), site(), plant(), is_full(a, b), is_site(), is_plant(), runs())), four, w)
