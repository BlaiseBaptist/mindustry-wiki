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

# Line 28 of explore/rest/orders/cases.txt: 14 B End-GateUnder-Inert-GateOver-Link-GateOver
# Written by explore/rest/orders/built_gen.py.

def tiles() -> +List<B.Tile>:
  [B.Tile{B.Smelter{}, 5n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Overflow{}, 8n, 1n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 0n}}, []},
    B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Underflow{}, 2n, 1n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Overflow{}, 7n, 1n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Node{}, 7n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{5n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}]},
    B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []}]

# Its ports, with any rates of its own.
def inlets(a: Rate.Rate, b: Rate.Rate) -> +List<P.Inlet>:
  [P.Inlet{7n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{8n, 1n, Game.North{}, M.Coal{}, b}]

def outlets() -> +List<P.Outlet>:
  [P.Outlet{2n, 1n, Game.North{}}]

def print(ts: +List<B.Tile>, vs: +List<P.Inlet>, ws: +List<P.Outlet>) -> B.Design:
  B.Design{B.Layout{11n, 2n, ts}, vs, ws, [Game.Link{7n, 0n}]}

def luck() -> B.Luck:
  B.Luck{Nil{}, Nil{}}

def full() -> B.Design:
  B.Design{B.Layout{11n, 2n, [B.Tile{B.Smelter{}, 5n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Overflow{}, 8n, 1n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 0n}}, []}, B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Underflow{}, 2n, 1n, Game.East{}, None{}, None{}, []}, B.Tile{B.Overflow{}, 7n, 1n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Node{}, 7n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{5n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}]}, B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []}]}, [P.Inlet{7n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 1n, Game.North{}}], [Game.Link{7n, 0n}]}

def site() -> B.Site:
  B.Site{[B.Tile{B.Smelter{}, 9n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Overflow{}, 12n, 5n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 12n, 4n, Game.East{}, None{}, Some{Game.Link{6n, 4n}}, []}, B.Tile{B.Phase{}, 6n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Underflow{}, 6n, 5n, Game.East{}, None{}, None{}, []}, B.Tile{B.Overflow{}, 11n, 5n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 7n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Node{}, 11n, 4n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{7n, 4n}, Game.Link{9n, 4n}, Game.Link{13n, 4n}, Game.Link{6n, 4n}, Game.Link{12n, 4n}]}, B.Tile{B.Smelter{}, 13n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Titanium{}, 11n, 6n, Game.South{}, None{}, None{}, []}, B.Tile{B.Titanium{}, 12n, 6n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 6n, 6n, Game.North{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 11n, 7n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 12n, 7n, Game.South{}, None{}, None{}, []}, B.Tile{B.Void{}, 6n, 7n, Game.North{}, None{}, None{}, []}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}], [8n], []}

def parts() -> +List<B.Part>:
  [B.Oven{True{}, 1, 40, [B.Way{5n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}]}, B.Gate{B.Over{}, None{}, B.Four{Some{9n}, Some{11n}, Some{5n}, Some{2n}}}, B.Span{True{}, True{}, Some{B.Way{3n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{4n, Game.North{}}, B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{7n}, Some{12n}, Some{6n}, Some{3n}}}, B.Gate{B.Over{}, None{}, B.Four{Some{1n}, Some{10n}, Some{0n}, Some{8n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{4n, Game.West{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{2n, Game.West{}}]}, B.Track{43003360, False{}, Game.South{}, Some{5n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{1n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}]

def feeds() -> +List<B.Feed>:
  [B.Feed{Some{10n}, Game.South{}, 13n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}]

def state() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def at_full(+a: Rate.Rate, +b: Rate.Rate) -> {Last.filled(print(tiles(), inlets(a, b), outlets())) == full() : B.Design}:
  {==}

def begun() -> {B.init(B.Job{full(), M.Nominal{}, luck()}) == B.Live{B.Plant{parts(), feeds()}, state()} : B.Live}:
  Last.begun(full(), luck(), site(), B.Plant{parts(), feeds()}, state(), {==}, {==}, {==}, {==}, {==})

def at8() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.One{M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 8n}, B.Belt{M.Empty{}, 536870912, 8n}, B.Belt{M.Empty{}, 536870912, 8n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [28n, 28n], 8n, True{}, False{}}

def at16() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 473036960, M.Sand{}, 258020160}, 258020160, 0n}, B.Belt{M.Two{M.Coal{}, 473036960, M.Coal{}, 258020160}, 258020160, 0n}, B.Belt{M.Empty{}, 536870912, 16n}, B.Belt{M.Empty{}, 536870912, 16n}, B.Belt{M.Empty{}, 536870912, 16n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [56n, 56n], 16n, True{}, False{}}

def at24() -> B.State:
  B.State{[B.Smelt{0n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 344026880, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 344026880, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 24n}, B.Belt{M.Empty{}, 536870912, 24n}, B.Belt{M.Empty{}, 536870912, 24n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [24n, 24n], 4n, True{}, False{}}

def at32() -> B.State:
  B.State{[B.Smelt{0n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 473036960, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 473036960, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Empty{}, 536870912, 32n}, B.Belt{M.Empty{}, 536870912, 32n}, B.Belt{M.Empty{}, 536870912, 32n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [52n, 52n], 12n, True{}, False{}}

def at40() -> B.State:
  B.State{[B.Smelt{0n, 2n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 344026880, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 344026880, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 40n}, B.Belt{M.Empty{}, 536870912, 40n}, B.Belt{M.Empty{}, 536870912, 40n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [20n, 20n], 0n, True{}, False{}}

def at48() -> B.State:
  B.State{[B.Smelt{0n, 3n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Empty{}, 536870912, 48n}, B.Belt{M.Empty{}, 536870912, 48n}, B.Belt{M.Empty{}, 536870912, 48n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [48n, 48n], 8n, True{}, False{}}

def at56() -> B.State:
  B.State{[B.Smelt{0n, 4n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 56n}, B.Belt{M.Empty{}, 536870912, 56n}, B.Belt{M.Empty{}, 536870912, 56n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [16n, 16n], 16n, True{}, False{}}

def at64() -> B.State:
  B.State{[B.Smelt{0n, 4n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [44n, 44n], 4n, True{}, False{}}

def at72() -> B.State:
  B.State{[B.Smelt{0n, 5n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{8n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 6n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [12n, 12n], 12n, True{}, False{}}

def at80() -> B.State:
  B.State{[B.Smelt{0n, 6n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 6n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [40n, 40n], 0n, True{}, False{}}

def at88() -> B.State:
  B.State{[B.Smelt{0n, 6n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Belt{M.Three{M.Sand{}, 516040320, M.Sand{}, 301023520, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Coal{}, 516040320, M.Coal{}, 301023520, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [8n, 8n], 8n, True{}, False{}}

def at96() -> B.State:
  B.State{[B.Smelt{0n, 7n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 8n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [36n, 36n], 16n, True{}, False{}}

def at104() -> B.State:
  B.State{[B.Smelt{0n, 8n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{6n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 8n, 0n, 0, 0n}, B.Belt{M.Three{M.Sand{}, 516040320, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Coal{}, 516040320, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [4n, 4n], 4n, True{}, False{}}

def at112() -> B.State:
  B.State{[B.Smelt{0n, 9n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [32n, 32n], 12n, True{}, False{}}

def at120() -> B.State:
  B.State{[B.Smelt{0n, 9n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [0n, 0n], 0n, True{}, False{}}

def at128() -> B.State:
  B.State{[B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [28n, 28n], 8n, True{}, False{}}

def at136() -> B.State:
  B.State{[B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 2n, 0n, 4, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 473036960, M.Sand{}, 258020160}, 258020160, 0n}, B.Belt{M.Two{M.Coal{}, 473036960, M.Coal{}, 258020160}, 258020160, 0n}, B.Belt{M.One{M.Coal{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [56n, 56n], 16n, True{}, False{}}

def at144() -> B.State:
  B.State{[B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 2n, 0n, 12, 0n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 344026880, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 344026880, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 263066736, M.Coal{}, 37580964}, 37580964, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [24n, 24n], 4n, True{}, False{}}

def at152() -> B.State:
  B.State{[B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 2n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 4n, 0n, 20, 0n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 473036960, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 473036960, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 413390688, M.Coal{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [52n, 52n], 12n, True{}, False{}}

def from152() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, 7n, B.Live{B.Plant{parts(), feeds()}, at152()}))):
  {==}

def from144() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, 7n), B.Live{B.Plant{parts(), feeds()}, at144()}))):
  Last.onward(8n, 7n, B.Live{B.Plant{parts(), feeds()}, at144()}, B.Live{B.Plant{parts(), feeds()}, at152()}, {==}, from152())

def from136() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, 7n)), B.Live{B.Plant{parts(), feeds()}, at136()}))):
  Last.onward(8n, Nat.add(8n, 7n), B.Live{B.Plant{parts(), feeds()}, at136()}, B.Live{B.Plant{parts(), feeds()}, at144()}, {==}, from144())

def from128() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n))), B.Live{B.Plant{parts(), feeds()}, at128()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, 7n)), B.Live{B.Plant{parts(), feeds()}, at128()}, B.Live{B.Plant{parts(), feeds()}, at136()}, {==}, from136())

def from120() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n)))), B.Live{B.Plant{parts(), feeds()}, at120()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n))), B.Live{B.Plant{parts(), feeds()}, at120()}, B.Live{B.Plant{parts(), feeds()}, at128()}, {==}, from128())

def from112() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n))))), B.Live{B.Plant{parts(), feeds()}, at112()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n)))), B.Live{B.Plant{parts(), feeds()}, at112()}, B.Live{B.Plant{parts(), feeds()}, at120()}, {==}, from120())

def from104() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n)))))), B.Live{B.Plant{parts(), feeds()}, at104()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n))))), B.Live{B.Plant{parts(), feeds()}, at104()}, B.Live{B.Plant{parts(), feeds()}, at112()}, {==}, from112())

def from96() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n))))))), B.Live{B.Plant{parts(), feeds()}, at96()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n)))))), B.Live{B.Plant{parts(), feeds()}, at96()}, B.Live{B.Plant{parts(), feeds()}, at104()}, {==}, from104())

def from88() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n)))))))), B.Live{B.Plant{parts(), feeds()}, at88()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n))))))), B.Live{B.Plant{parts(), feeds()}, at88()}, B.Live{B.Plant{parts(), feeds()}, at96()}, {==}, from96())

def from80() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n))))))))), B.Live{B.Plant{parts(), feeds()}, at80()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n)))))))), B.Live{B.Plant{parts(), feeds()}, at80()}, B.Live{B.Plant{parts(), feeds()}, at88()}, {==}, from88())

def from72() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n)))))))))), B.Live{B.Plant{parts(), feeds()}, at72()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n))))))))), B.Live{B.Plant{parts(), feeds()}, at72()}, B.Live{B.Plant{parts(), feeds()}, at80()}, {==}, from80())

def from64() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n))))))))))), B.Live{B.Plant{parts(), feeds()}, at64()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n)))))))))), B.Live{B.Plant{parts(), feeds()}, at64()}, B.Live{B.Plant{parts(), feeds()}, at72()}, {==}, from72())

def from56() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n)))))))))))), B.Live{B.Plant{parts(), feeds()}, at56()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n))))))))))), B.Live{B.Plant{parts(), feeds()}, at56()}, B.Live{B.Plant{parts(), feeds()}, at64()}, {==}, from64())

def from48() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n))))))))))))), B.Live{B.Plant{parts(), feeds()}, at48()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n)))))))))))), B.Live{B.Plant{parts(), feeds()}, at48()}, B.Live{B.Plant{parts(), feeds()}, at56()}, {==}, from56())

def from40() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n)))))))))))))), B.Live{B.Plant{parts(), feeds()}, at40()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n))))))))))))), B.Live{B.Plant{parts(), feeds()}, at40()}, B.Live{B.Plant{parts(), feeds()}, at48()}, {==}, from48())

def from32() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n))))))))))))))), B.Live{B.Plant{parts(), feeds()}, at32()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n)))))))))))))), B.Live{B.Plant{parts(), feeds()}, at32()}, B.Live{B.Plant{parts(), feeds()}, at40()}, {==}, from40())

def from24() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n)))))))))))))))), B.Live{B.Plant{parts(), feeds()}, at24()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n))))))))))))))), B.Live{B.Plant{parts(), feeds()}, at24()}, B.Live{B.Plant{parts(), feeds()}, at32()}, {==}, from32())

def from16() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n))))))))))))))))), B.Live{B.Plant{parts(), feeds()}, at16()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n)))))))))))))))), B.Live{B.Plant{parts(), feeds()}, at16()}, B.Live{B.Plant{parts(), feeds()}, at24()}, {==}, from24())

def from8() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n)))))))))))))))))), B.Live{B.Plant{parts(), feeds()}, at8()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n))))))))))))))))), B.Live{B.Plant{parts(), feeds()}, at8()}, B.Live{B.Plant{parts(), feeds()}, at16()}, {==}, from16())

def from0() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n))))))))))))))))))), B.Live{B.Plant{parts(), feeds()}, state()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n)))))))))))))))))), B.Live{B.Plant{parts(), feeds()}, state()}, B.Live{B.Plant{parts(), feeds()}, at8()}, {==}, from8())

# All its smelters and phase conveyors have power in this order: it fails by a leak, not for want of power.
def powered() -> M.Yes(X.all_lit(parts())):
  {==}

# In this order it serves no request that needs four smelters.
def fails(+q: Rate.Request, +n: Nat, +a: Rate.Rate, +b: Rate.Rate, +four: Last.Needs_four(q, n), w: L.works(q, print(tiles(), inlets(a, b), outlets()), n)) -> Empty:
  Last.run_off(q, print(tiles(), inlets(a, b), outlets()), n, four, luck(), full(), B.Live{B.Plant{parts(), feeds()}, state()}, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 7n))))))))))))))))))), at_full(a, b), begun(), from0(), w)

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
