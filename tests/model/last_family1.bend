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

# (7, 0) rot0 [Span(true, 99), Span(true, 0), Gate(false), Router, Router] [(2, 1, Exit), (3, 1, In(1)), (4, 1, In(0))], shuffled
def d(+a: Rate.Rate, +b: Rate.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [B.Tile{B.Router{}, 2n, 0n, Game.West{}, None{}, None{}, []}, B.Tile{B.Node{}, 3n, 1n, Game.West{}, None{}, None{}, [Game.Link{9n, 0n}, Game.Link{6n, 0n}, Game.Link{4n, 0n}, Game.Link{0n, 0n}, Game.Link{8n, 1n}, Game.Link{2n, 1n}]}, B.Tile{B.Smelter{}, 9n, 0n, Game.West{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 4n, 0n, Game.West{}, None{}, None{}, []}, B.Tile{B.Phase{}, 2n, 1n, Game.West{}, None{}, Some{Game.Link{8n, 1n}}, []}, B.Tile{B.Smelter{}, 0n, 0n, Game.West{}, None{}, None{}, []}, B.Tile{B.Overflow{}, 8n, 0n, Game.West{}, None{}, None{}, []}, B.Tile{B.Phase{}, 8n, 1n, Game.West{}, None{}, None{}, []}, B.Tile{B.Router{}, 3n, 0n, Game.West{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 6n, 0n, Game.West{}, None{}, None{}, []}]}, [P.Inlet{2n, 0n, Game.South{}, M.Sand{}, a}, P.Inlet{3n, 0n, Game.South{}, M.Coal{}, b}], [P.Outlet{8n, 0n, Game.South{}}], [Game.Link{3n, 1n}]}

def trail() -> S.Trail:
  S.Trail{B.Luck{[B.Row{[0n]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[3n]}, B.Row{[]}, B.Row{[]}, B.Row{[1n]}, B.Row{[]}, B.Row{[]}, B.Row{[3n]}, B.Row{[]}, B.Row{[0n]}], []}, 0n, [10n, 0n, 4n, 7n, 12n]}

def full() -> B.Design:
  B.Design{B.Layout{11n, 2n, [B.Tile{B.Router{}, 2n, 0n, Game.West{}, None{}, None{}, []}, B.Tile{B.Node{}, 3n, 1n, Game.West{}, None{}, None{}, [Game.Link{9n, 0n}, Game.Link{6n, 0n}, Game.Link{4n, 0n}, Game.Link{0n, 0n}, Game.Link{8n, 1n}, Game.Link{2n, 1n}]}, B.Tile{B.Smelter{}, 9n, 0n, Game.West{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 4n, 0n, Game.West{}, None{}, None{}, []}, B.Tile{B.Phase{}, 2n, 1n, Game.West{}, None{}, Some{Game.Link{8n, 1n}}, []}, B.Tile{B.Smelter{}, 0n, 0n, Game.West{}, None{}, None{}, []}, B.Tile{B.Overflow{}, 8n, 0n, Game.West{}, None{}, None{}, []}, B.Tile{B.Phase{}, 8n, 1n, Game.West{}, None{}, None{}, []}, B.Tile{B.Router{}, 3n, 0n, Game.West{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 6n, 0n, Game.West{}, None{}, None{}, []}]}, [P.Inlet{2n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{3n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}], [Game.Link{3n, 1n}]}

def site() -> B.Site:
  B.Site{[B.Tile{B.Router{}, 6n, 4n, Game.West{}, None{}, None{}, []}, B.Tile{B.Node{}, 7n, 5n, Game.West{}, None{}, None{}, [Game.Link{13n, 4n}, Game.Link{10n, 4n}, Game.Link{8n, 4n}, Game.Link{4n, 4n}, Game.Link{12n, 5n}, Game.Link{6n, 5n}]}, B.Tile{B.Smelter{}, 13n, 4n, Game.West{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 8n, 4n, Game.West{}, None{}, None{}, []}, B.Tile{B.Phase{}, 6n, 5n, Game.West{}, None{}, Some{Game.Link{12n, 5n}}, []}, B.Tile{B.Smelter{}, 4n, 4n, Game.West{}, None{}, None{}, []}, B.Tile{B.Overflow{}, 12n, 4n, Game.West{}, None{}, None{}, []}, B.Tile{B.Phase{}, 12n, 5n, Game.West{}, None{}, None{}, []}, B.Tile{B.Router{}, 7n, 4n, Game.West{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 10n, 4n, Game.West{}, None{}, None{}, []}, B.Tile{B.Titanium{}, 6n, 3n, Game.North{}, None{}, None{}, []}, B.Tile{B.Titanium{}, 7n, 3n, Game.North{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 12n, 3n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 6n, 2n, Game.North{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 7n, 2n, Game.North{}, None{}, None{}, []}, B.Tile{B.Void{}, 12n, 2n, Game.South{}, None{}, None{}, []}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}], [1n], []}

def plant() -> B.Plant:
  B.Plant{[B.Hub{[B.Way{4n, Game.North{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.East{}}, B.Way{10n, Game.South{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.West{}}, B.Way{7n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{8n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Span{True{}, True{}, Some{B.Way{7n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{5n, Game.West{}}, B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{4n, Game.East{}}]}, B.Gate{B.Over{}, None{}, B.Four{Some{2n}, Some{7n}, Some{9n}, Some{12n}}}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{6n, Game.South{}}, B.Way{2n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Hub{[B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{3n, Game.East{}}, B.Way{11n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{6n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Track{43003360, False{}, Game.North{}, Some{0n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{8n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}]}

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
