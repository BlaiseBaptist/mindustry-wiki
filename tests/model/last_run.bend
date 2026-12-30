# Law tests for model/Last.bend: four needed smelters in 11 x 2. Written by explore/last/tests.py.
import Base
import ../../model/Blocks.bend as B
import ../../model/Cycle.bend as C
import ../../model/Game.bend as Game
import ../../model/Handover.bend as H
import ../../model/Last.bend as Last
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as Rate
import ../../model/SharedSize.bend as S
import ../../model/Yield.bend as Y

# (5, 0) rot0 [Span(true, 99), Span(true, 0), Gate(false), Unl(3), Unl(3)] [(0, 3, In(1)), (1, 3, In(0)), (2, 1, Exit)], placement 6
def d5(+a: Rate.Rate, +b: Rate.Rate) -> B.Design:
  B.Design{B.Layout{2n, 11n, [
    B.Tile{B.Phase{}, 1n, 8n, Game.North{}, None{}, Some{Game.Link{1n, 2n}}, []}, 
    B.Tile{B.Unloader{}, 0n, 8n, Game.North{}, None{}, None{}, []}, 
    B.Tile{B.Smelter{}, 0n, 3n, Game.North{}, None{}, None{}, []}, 
    B.Tile{B.Phase{}, 1n, 2n, Game.North{}, None{}, None{}, []}, 
    B.Tile{B.Unloader{}, 0n, 5n, Game.North{}, None{}, None{}, []}, 
    B.Tile{B.Smelter{}, 0n, 0n, Game.North{}, None{}, None{}, []}, 
    B.Tile{B.Smelter{}, 0n, 9n, Game.North{}, None{}, None{}, []}, 
    B.Tile{B.Overflow{}, 0n, 2n, Game.North{}, None{}, None{}, []}, 
    B.Tile{B.Node{}, 1n, 5n, Game.North{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{0n, 3n}, Game.Link{0n, 6n}, Game.Link{0n, 9n}, Game.Link{1n, 2n}, Game.Link{1n, 8n}]}, 
    B.Tile{B.Smelter{}, 0n, 6n, Game.North{}, None{}, None{}, []}]},
    [P.Inlet{1n, 8n, Game.East{}, M.Sand{}, a}, P.Inlet{1n, 2n, Game.East{}, M.Coal{}, b}], [P.Outlet{0n, 2n, Game.West{}}], [Game.Link{1n, 5n}]}

def d5_luck() -> B.Luck:
  B.Luck{[B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}], []}

def d5_full() -> B.Design:
  B.Design{B.Layout{2n, 11n, [B.Tile{B.Phase{}, 1n, 8n, Game.North{}, None{}, Some{Game.Link{1n, 2n}}, []}, B.Tile{B.Unloader{}, 0n, 8n, Game.North{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 0n, 3n, Game.North{}, None{}, None{}, []}, B.Tile{B.Phase{}, 1n, 2n, Game.North{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 0n, 5n, Game.North{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 0n, 0n, Game.North{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 0n, 9n, Game.North{}, None{}, None{}, []}, B.Tile{B.Overflow{}, 0n, 2n, Game.North{}, None{}, None{}, []}, B.Tile{B.Node{}, 1n, 5n, Game.North{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{0n, 3n}, Game.Link{0n, 6n}, Game.Link{0n, 9n}, Game.Link{1n, 2n}, Game.Link{1n, 8n}]}, B.Tile{B.Smelter{}, 0n, 6n, Game.North{}, None{}, None{}, []}]}, [P.Inlet{1n, 8n, Game.East{}, M.Sand{}, Rate.Rate{30n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Coal{}, Rate.Rate{30n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}], [Game.Link{1n, 5n}]}

def d5_site() -> B.Site:
  B.Site{[B.Tile{B.Phase{}, 5n, 12n, Game.North{}, None{}, Some{Game.Link{5n, 6n}}, []}, B.Tile{B.Unloader{}, 4n, 12n, Game.North{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 4n, 7n, Game.North{}, None{}, None{}, []}, B.Tile{B.Phase{}, 5n, 6n, Game.North{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 4n, 9n, Game.North{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 4n, 4n, Game.North{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 4n, 13n, Game.North{}, None{}, None{}, []}, B.Tile{B.Overflow{}, 4n, 6n, Game.North{}, None{}, None{}, []}, B.Tile{B.Node{}, 5n, 9n, Game.North{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{4n, 7n}, Game.Link{4n, 10n}, Game.Link{4n, 13n}, Game.Link{5n, 6n}, Game.Link{5n, 12n}]}, B.Tile{B.Smelter{}, 4n, 10n, Game.North{}, None{}, None{}, []}, B.Tile{B.Phase{}, 7n, 12n, Game.West{}, None{}, Some{Game.Link{5n, 12n}}, []}, B.Tile{B.Phase{}, 7n, 6n, Game.West{}, None{}, Some{Game.Link{5n, 6n}}, []}, B.Tile{B.Conveyor{}, 3n, 6n, Game.West{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 8n, 12n, Game.West{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 8n, 6n, Game.West{}, None{}, None{}, []}, B.Tile{B.Void{}, 2n, 6n, Game.West{}, None{}, None{}, []}], [B.Feed{Some{10n}, Game.West{}, 13n, M.Sand{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.West{}, 14n, M.Coal{}, Rate.Rate{30n, 59n}}], [8n], [10n, 11n]}

def d5_parts() -> +List<B.Part>:
  [B.Span{True{}, True{}, Some{B.Way{3n, Game.South{}}}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{1n, Game.West{}}, B.Way{6n, Game.North{}}, B.Way{9n, Game.South{}}]}, B.Lifter{None{}, 11, 60}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.South{}}, B.Way{4n, Game.North{}}, B.Way{7n, Game.South{}}, B.Way{8n, Game.North{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, False{}, True{}, True{}}, [B.Way{2n, Game.North{}}, B.Way{5n, Game.South{}}, B.Way{7n, Game.West{}}]}, B.Lifter{None{}, 11, 60}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.North{}}, B.Way{7n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.South{}}, B.Way{1n, Game.South{}}]}, B.Gate{B.Over{}, None{}, B.Four{Some{3n}, Some{2n}, Some{12n}, Some{5n}}}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.North{}}, B.Way{1n, Game.North{}}, B.Way{4n, Game.South{}}, B.Way{8n, Game.South{}}]}, B.Span{True{}, True{}, Some{B.Way{0n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.East{}}]}, B.Span{True{}, True{}, Some{B.Way{3n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.East{}}]}, B.Track{18790482, False{}, Game.West{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.West{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.West{}, Some{11n}, False{}}, B.Sink{}]

def d5_feeds() -> +List<B.Feed>:
  [B.Feed{Some{10n}, Game.West{}, 13n, M.Sand{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.West{}, 14n, M.Coal{}, Rate.Rate{30n, 59n}}]

def d5_state() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.East{}, 0n}, B.Partner{6n, Game.North{}, 0n}, B.Partner{9n, Game.South{}, 0n}]}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{2n, Game.South{}, 0n}, B.Partner{8n, Game.East{}, 0n}, B.Partner{9n, Game.North{}, 0n}]}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Flips{True{}, False{}, False{}, False{}}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def d5_filled(+a: Rate.Rate, +b: Rate.Rate) -> {Last.filled(d5(a, b)) == d5_full() : B.Design}:
  {==}

def d5_begun() -> {B.init(B.Job{d5_full(), M.Nominal{}, d5_luck()}) == B.Live{B.Plant{d5_parts(), d5_feeds()}, d5_state()} : B.Live}:
  Last.begun(d5_full(), d5_luck(), d5_site(), B.Plant{d5_parts(), d5_feeds()}, d5_state(), {==}, {==}, {==}, {==}, {==})

def d5_at8() -> B.State:
  B.State{[B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Lift{11, M.Sand{}, [B.Partner{6n, Game.North{}, 0n}, B.Partner{0n, Game.East{}, 2n}, B.Partner{9n, Game.South{}, 0n}]}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Lift{22, M.Sand{}, [B.Partner{9n, Game.North{}, 0n}, B.Partner{8n, Game.East{}, 2n}, B.Partner{2n, Game.South{}, 0n}]}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Belt{M.One{M.Sand{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 8n}, B.Belt{M.Empty{}, 536870912, 8n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 8n, True{}, False{}}

def d5_at16() -> B.State:
  B.State{[B.Stock{2n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Lift{39, M.Sand{}, [B.Partner{0n, Game.East{}, 0n}, B.Partner{6n, Game.North{}, 2n}, B.Partner{9n, Game.South{}, 0n}]}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Lift{50, M.Sand{}, [B.Partner{9n, Game.North{}, 0n}, B.Partner{8n, Game.East{}, 2n}, B.Partner{2n, Game.South{}, 0n}]}, B.Smelt{7n, 2n, 0n, 4, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Belt{M.One{M.Sand{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 16n}, B.Belt{M.Empty{}, 536870912, 16n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 16n, True{}, False{}}

def d5_at24() -> B.State:
  B.State{[B.Stock{4n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Lift{7, M.Sand{}, [B.Partner{0n, Game.East{}, 0n}, B.Partner{6n, Game.North{}, 2n}, B.Partner{9n, Game.South{}, 0n}]}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Lift{18, M.Sand{}, [B.Partner{9n, Game.North{}, 0n}, B.Partner{8n, Game.East{}, 2n}, B.Partner{2n, Game.South{}, 0n}]}, B.Smelt{10n, 4n, 0n, 12, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Flips{True{}, False{}, False{}, False{}}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Belt{M.Two{M.Sand{}, 375809696, M.Sand{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 24n}, B.Belt{M.Empty{}, 536870912, 24n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 4n, True{}, False{}}

def d5_at32() -> B.State:
  B.State{[B.Stock{4n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Lift{35, M.Coal{}, [B.Partner{6n, Game.North{}, 0n}, B.Partner{0n, Game.East{}, 2n}, B.Partner{9n, Game.South{}, 0n}]}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Lift{46, M.Coal{}, [B.Partner{9n, Game.North{}, 0n}, B.Partner{8n, Game.East{}, 2n}, B.Partner{2n, Game.South{}, 0n}]}, B.Smelt{10n, 8n, 0n, 20, 0n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Flips{True{}, False{}, False{}, False{}}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Belt{M.Three{M.Sand{}, 526133664, M.Sand{}, 300647712, M.Coal{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 32n}, B.Belt{M.Empty{}, 536870912, 32n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 12n, True{}, False{}}

def d5_from32() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, 1n, B.Live{B.Plant{d5_parts(), d5_feeds()}, d5_at32()}))):
  {==}

def d5_from24() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, 1n), B.Live{B.Plant{d5_parts(), d5_feeds()}, d5_at24()}))):
  Last.onward(8n, 1n, B.Live{B.Plant{d5_parts(), d5_feeds()}, d5_at24()}, B.Live{B.Plant{d5_parts(), d5_feeds()}, d5_at32()}, {==}, d5_from32())

def d5_from16() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, 1n)), B.Live{B.Plant{d5_parts(), d5_feeds()}, d5_at16()}))):
  Last.onward(8n, Nat.add(8n, 1n), B.Live{B.Plant{d5_parts(), d5_feeds()}, d5_at16()}, B.Live{B.Plant{d5_parts(), d5_feeds()}, d5_at24()}, {==}, d5_from24())

def d5_from8() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, 1n))), B.Live{B.Plant{d5_parts(), d5_feeds()}, d5_at8()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, 1n)), B.Live{B.Plant{d5_parts(), d5_feeds()}, d5_at8()}, B.Live{B.Plant{d5_parts(), d5_feeds()}, d5_at16()}, {==}, d5_from16())

def d5_from0() -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 1n)))), B.Live{B.Plant{d5_parts(), d5_feeds()}, d5_state()}))):
  Last.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 1n))), B.Live{B.Plant{d5_parts(), d5_feeds()}, d5_state()}, B.Live{B.Plant{d5_parts(), d5_feeds()}, d5_at8()}, {==}, d5_from8())

def d5_fails(+q: Rate.Request, +n: Nat, +a: Rate.Rate, +b: Rate.Rate, +want: Y.Wants(q), +pos: M.Yes(Nat.is_lt(0n, n)), +all: Last.All_needed(q, d5(a, b), n), w: L.works(q, d5(a, b), n)) -> Empty:
  Last.run_off(q, d5(a, b), n, Last.needs_four(q, d5(a, b), n, Last.same_want(q, want), pos, all, {==}), d5_luck(), d5_full(), B.Live{B.Plant{d5_parts(), d5_feeds()}, d5_state()}, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 1n)))), d5_filled(a, b), d5_begun(), d5_from0(), w)
