import Base
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Last.bend as Last
import ./LastAnyBuild.bend as X
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Yield.bend as Y

# Line 96 of explore/rest/orders/cases.txt: 48 C End-GateUnder-Inert-Unl-Link-Unl
# Written by explore/rest/orders/built_gen.py.

def tiles() -> +List<B.Tile>:
  [B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}]},
    B.Tile{B.Underflow{}, 2n, 1n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Unloader{}, 5n, 1n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 0n}}, []},
    B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Unloader{}, 8n, 1n, Game.East{}, None{}, None{}, []}]

# Its ports, with any rates of its own.
def inlets(a: Rate.Rate, b: Rate.Rate) -> +List<P.Inlet>:
  [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, a}, P.Inlet{8n, 0n, Game.South{}, M.Sand{}, b}]

def outlets() -> +List<P.Outlet>:
  [P.Outlet{2n, 1n, Game.North{}}]

def print(ts: +List<B.Tile>, vs: +List<P.Inlet>, ws: +List<P.Outlet>) -> B.Design:
  B.Design{B.Layout{11n, 2n, ts}, vs, ws, [Game.Link{5n, 0n}]}

def luck() -> B.Luck:
  B.Luck{Nil{}, Nil{}}

def full() -> B.Design:
  B.Design{B.Layout{11n, 2n, [B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}]}, B.Tile{B.Underflow{}, 2n, 1n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 5n, 1n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 0n}}, []}, B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 8n, 1n, Game.East{}, None{}, None{}, []}]}, [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, Rate.Rate{30n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Sand{}, Rate.Rate{30n, 0n}}], [P.Outlet{2n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}

def site() -> B.Site:
  B.Site{[B.Tile{B.Node{}, 9n, 4n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{7n, 4n}, Game.Link{10n, 4n}, Game.Link{13n, 4n}, Game.Link{6n, 4n}, Game.Link{12n, 4n}]}, B.Tile{B.Underflow{}, 6n, 5n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 13n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 10n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 9n, 5n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 7n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 12n, 4n, Game.East{}, None{}, Some{Game.Link{6n, 4n}}, []}, B.Tile{B.Phase{}, 6n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 12n, 5n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 6n, 2n, Game.North{}, None{}, Some{Game.Link{6n, 4n}}, []}, B.Tile{B.Phase{}, 12n, 2n, Game.North{}, None{}, Some{Game.Link{12n, 4n}}, []}, B.Tile{B.Conveyor{}, 6n, 6n, Game.North{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 6n, 1n, Game.North{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 12n, 1n, Game.North{}, None{}, None{}, []}, B.Tile{B.Void{}, 6n, 7n, Game.North{}, None{}, None{}, []}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Coal{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Sand{}, Rate.Rate{30n, 59n}}], [0n], [10n, 11n]}

def parts() -> +List<B.Part>:
  [B.Fixed{}, B.Gate{B.Under{}, None{}, B.Four{Some{6n}, Some{12n}, Some{4n}, Some{8n}}}, B.Oven{True{}, 1, 40, [B.Way{7n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{5n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Lifter{None{}, 11, 60}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{1n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{8n, Game.West{}}}, B.Sides{True{}, True{}, True{}, False{}}, [B.Way{2n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{9n, Game.North{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, False{}}, [B.Way{1n, Game.North{}}, B.Way{4n, Game.West{}}, B.Way{6n, Game.East{}}]}, B.Lifter{None{}, 11, 60}, B.Span{True{}, True{}, Some{B.Way{8n, Game.North{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.South{}}]}, B.Span{True{}, True{}, Some{B.Way{7n, Game.North{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.South{}}]}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}]

def feeds() -> +List<B.Feed>:
  [B.Feed{Some{10n}, Game.North{}, 13n, M.Coal{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Sand{}, Rate.Rate{30n, 59n}}]

def state() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.South{}, 0n}, B.Partner{3n, Game.East{}, 0n}, B.Partner{6n, Game.West{}, 0n}]}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{2n, Game.East{}, 0n}, B.Partner{3n, Game.West{}, 0n}, B.Partner{7n, Game.South{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def at_full(+a: Rate.Rate, +b: Rate.Rate) -> {Last.filled(print(tiles(), inlets(a, b), outlets())) == full() : B.Design}:
  {==}

def begun() -> {B.init(B.Job{full(), M.Nominal{}, luck()}) == B.Live{B.Plant{parts(), feeds()}, state()} : B.Live}:
  Last.begun(full(), luck(), site(), B.Plant{parts(), feeds()}, state(), {==}, {==}, {==}, {==}, {==})

def at8() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{2n, 2n, 0n, 1, 0n}, B.Lift{22, M.Coal{}, [B.Partner{3n, Game.East{}, 0n}, B.Partner{0n, Game.South{}, 2n}, B.Partner{6n, Game.West{}, 0n}]}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Lift{22, M.Coal{}, [B.Partner{2n, Game.East{}, 0n}, B.Partner{7n, Game.South{}, 2n}, B.Partner{3n, Game.West{}, 0n}]}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Belt{M.Empty{}, 536870912, 8n}, B.Belt{M.Empty{}, 536870912, 8n}, B.Belt{M.Empty{}, 536870912, 8n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 8n, True{}, False{}}

def at16() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{5n, 5n, 0n, 9, 0n}, B.Lift{50, M.Coal{}, [B.Partner{3n, Game.East{}, 0n}, B.Partner{0n, Game.South{}, 2n}, B.Partner{6n, Game.West{}, 0n}]}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{2n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Lift{50, M.Coal{}, [B.Partner{7n, Game.South{}, 0n}, B.Partner{2n, Game.East{}, 2n}, B.Partner{3n, Game.West{}, 0n}]}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Belt{M.Empty{}, 536870912, 16n}, B.Belt{M.Empty{}, 536870912, 16n}, B.Belt{M.Empty{}, 536870912, 16n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 16n, True{}, False{}}

def at24() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{8n, 8n, 0n, 17, 0n}, B.Lift{18, M.Coal{}, [B.Partner{3n, Game.East{}, 0n}, B.Partner{0n, Game.South{}, 2n}, B.Partner{6n, Game.West{}, 0n}]}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{3n, 1n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Lift{18, M.Coal{}, [B.Partner{7n, Game.South{}, 0n}, B.Partner{2n, Game.East{}, 2n}, B.Partner{3n, Game.West{}, 0n}]}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Belt{M.Empty{}, 536870912, 24n}, B.Belt{M.Empty{}, 536870912, 24n}, B.Belt{M.Empty{}, 536870912, 24n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 4n, True{}, False{}}

def at32() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{10n, 10n, 0n, 25, 0n}, B.Lift{46, M.Coal{}, [B.Partner{3n, Game.East{}, 0n}, B.Partner{0n, Game.South{}, 2n}, B.Partner{6n, Game.West{}, 0n}]}, B.Smelt{4n, 0n, 0n, 0, 0n}, B.Stock{5n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Lift{46, M.Coal{}, [B.Partner{7n, Game.South{}, 0n}, B.Partner{2n, Game.East{}, 2n}, B.Partner{3n, Game.West{}, 0n}]}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Belt{M.Empty{}, 536870912, 32n}, B.Belt{M.Empty{}, 536870912, 32n}, B.Belt{M.Empty{}, 536870912, 32n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 12n, True{}, False{}}

def at40() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{10n, 10n, 0n, 33, 0n}, B.Lift{14, M.Coal{}, [B.Partner{3n, Game.East{}, 0n}, B.Partner{0n, Game.South{}, 2n}, B.Partner{6n, Game.West{}, 0n}]}, B.Smelt{7n, 3n, 0n, 3, 0n}, B.Stock{5n, 1n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Lift{14, M.Coal{}, [B.Partner{7n, Game.South{}, 0n}, B.Partner{2n, Game.East{}, 2n}, B.Partner{3n, Game.West{}, 0n}]}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Belt{M.Empty{}, 536870912, 40n}, B.Belt{M.Empty{}, 536870912, 40n}, B.Belt{M.Empty{}, 536870912, 40n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, True{}, False{}}

def at48() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{10n, 9n, 1n, 1, 0n}, B.Lift{42, M.Sand{}, [B.Partner{3n, Game.East{}, 0n}, B.Partner{0n, Game.South{}, 2n}, B.Partner{6n, Game.West{}, 0n}]}, B.Smelt{10n, 4n, 0n, 11, 0n}, B.Stock{7n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Lift{42, M.Sand{}, [B.Partner{7n, Game.South{}, 0n}, B.Partner{2n, Game.East{}, 2n}, B.Partner{3n, Game.West{}, 0n}]}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Belt{M.One{M.Coal{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 48n}, B.Belt{M.Empty{}, 536870912, 48n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 8n, True{}, False{}}

def at56() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{10n, 10n, 1n, 9, 0n}, B.Lift{10, M.Sand{}, [B.Partner{3n, Game.East{}, 0n}, B.Partner{0n, Game.South{}, 2n}, B.Partner{6n, Game.West{}, 0n}]}, B.Smelt{10n, 5n, 0n, 19, 0n}, B.Stock{9n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 4n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Lift{10, M.Sand{}, [B.Partner{7n, Game.South{}, 0n}, B.Partner{2n, Game.East{}, 2n}, B.Partner{3n, Game.West{}, 0n}]}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Belt{M.One{M.Coal{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 56n}, B.Belt{M.Empty{}, 536870912, 56n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 16n, True{}, False{}}

def at64() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{10n, 10n, 1n, 17, 0n}, B.Lift{38, M.Coal{}, [B.Partner{3n, Game.East{}, 0n}, B.Partner{0n, Game.South{}, 2n}, B.Partner{6n, Game.West{}, 0n}]}, B.Smelt{10n, 8n, 0n, 27, 0n}, B.Stock{10n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 7n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Lift{38, M.Coal{}, [B.Partner{7n, Game.South{}, 0n}, B.Partner{2n, Game.East{}, 2n}, B.Partner{3n, Game.West{}, 0n}]}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Belt{M.Two{M.Coal{}, 357019200, M.Coal{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 15n], [0n, 0n], 4n, True{}, False{}}

def at72() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Smelt{10n, 10n, 0n, 25, 1n}, B.Lift{6, M.Coal{}, [B.Partner{0n, Game.South{}, 2n}, B.Partner{3n, Game.East{}, 0n}, B.Partner{6n, Game.West{}, 0n}]}, B.Smelt{10n, 10n, 0n, 35, 0n}, B.Stock{10n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 9n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Lift{60, M.Sand{}, [B.Partner{3n, Game.West{}, 0n}, B.Partner{2n, Game.East{}, 0n}, B.Partner{7n, Game.South{}, 2n}]}, B.Stock{0n, 2n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{2n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Belt{M.Three{M.Coal{}, 507343168, M.Coal{}, 281857216, M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 15n], [0n, 0n], 12n, True{}, False{}}

def from72() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, 2n, B.Live{B.Plant{parts(), feeds()}, at72()}))):
  {==}

def from64() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, 2n), B.Live{B.Plant{parts(), feeds()}, at64()}))):
  Last.onward(8n, 2n, B.Live{B.Plant{parts(), feeds()}, at64()}, B.Live{B.Plant{parts(), feeds()}, at72()}, {==}, from72())

def from56() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, 2n)), B.Live{B.Plant{parts(), feeds()}, at56()}))):
  Last.onward(8n, Nat.add(8n, 2n), B.Live{B.Plant{parts(), feeds()}, at56()}, B.Live{B.Plant{parts(), feeds()}, at64()}, {==}, from64())

def from48() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, 2n))), B.Live{B.Plant{parts(), feeds()}, at48()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, 2n)), B.Live{B.Plant{parts(), feeds()}, at48()}, B.Live{B.Plant{parts(), feeds()}, at56()}, {==}, from56())

def from40() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 2n)))), B.Live{B.Plant{parts(), feeds()}, at40()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 2n))), B.Live{B.Plant{parts(), feeds()}, at40()}, B.Live{B.Plant{parts(), feeds()}, at48()}, {==}, from48())

def from32() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 2n))))), B.Live{B.Plant{parts(), feeds()}, at32()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 2n)))), B.Live{B.Plant{parts(), feeds()}, at32()}, B.Live{B.Plant{parts(), feeds()}, at40()}, {==}, from40())

def from24() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 2n)))))), B.Live{B.Plant{parts(), feeds()}, at24()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 2n))))), B.Live{B.Plant{parts(), feeds()}, at24()}, B.Live{B.Plant{parts(), feeds()}, at32()}, {==}, from32())

def from16() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 2n))))))), B.Live{B.Plant{parts(), feeds()}, at16()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 2n)))))), B.Live{B.Plant{parts(), feeds()}, at16()}, B.Live{B.Plant{parts(), feeds()}, at24()}, {==}, from24())

def from8() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 2n)))))))), B.Live{B.Plant{parts(), feeds()}, at8()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 2n))))))), B.Live{B.Plant{parts(), feeds()}, at8()}, B.Live{B.Plant{parts(), feeds()}, at16()}, {==}, from16())

def from0() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 2n))))))))), B.Live{B.Plant{parts(), feeds()}, state()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 2n)))))))), B.Live{B.Plant{parts(), feeds()}, state()}, B.Live{B.Plant{parts(), feeds()}, at8()}, {==}, from8())

# All its smelters and phase conveyors have power in this order: it fails by a leak, not for want of power.
def powered() -> M.Yes(X.all_lit(parts())):
  {==}

# In this order it serves no request that needs four smelters.
def fails(+q: Rate.Request, +n: Nat, +a: Rate.Rate, +b: Rate.Rate, +four: Last.Needs_four(q, n), w: L.works(q, print(tiles(), inlets(a, b), outlets()), n)) -> Empty:
  Last.run_off(q, print(tiles(), inlets(a, b), outlets()), n, four, luck(), full(), B.Live{B.Plant{parts(), feeds()}, state()}, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 2n))))))))), at_full(a, b), begun(), from0(), w)

# So whatever the order of its tiles, inlets and outlets: it doesn't work in every order its blocks and the belts outside may be built in.
law never_built:
  for +q: Rate.Request
  for +n: Nat
  for +ts: +List<B.Tile>
  for +vs: +List<P.Inlet>
  for +ws: +List<P.Outlet>
  for +a: Rate.Rate
  for +b: Rate.Rate
  for +same: M.Yes(X.rearranged(ts, tiles()))
  for +ins: M.Yes(X.inlets_mixed(vs, inlets(a, b)))
  for +outs: M.Yes(X.outlets_mixed(ws, outlets()))
  for +four: Last.Needs_four(q, n)
  for w: X.Built(q, print(ts, vs, ws), n)
  Empty

def never_built(q, n, ts, vs, ws, a, b, same, ins, outs, four, w):
  X.one_order_fails(q, print(ts, vs, ws), n, tiles(), inlets(a, b), outlets(), same, ins, outs, v => fails(q, n, a, b, four, v), w)
