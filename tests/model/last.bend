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

# Last follows for every design once it holds for those that pass the test.
def last(rest: Last.Rest()) -> Last.Last():
  Last.last_from(rest)

# (5, 0) rot0 [Span(true, 99), Unl(3), Span(true, 0), Unl(3), Span(true, 2)] [(0, 3, Exit), (2, 1, In(1)), (4, 1, In(0))], placement 5
def d0(+a: Rate.Rate, +b: Rate.Rate) -> B.Design:
  B.Design{B.Layout{2n, 11n, [
    B.Tile{B.Smelter{}, 0n, 9n, Game.South{}, None{}, None{}, []}, 
    B.Tile{B.Smelter{}, 0n, 0n, Game.South{}, None{}, None{}, []}, 
    B.Tile{B.Phase{}, 1n, 8n, Game.South{}, None{}, Some{Game.Link{0n, 8n}}, []}, 
    B.Tile{B.Node{}, 0n, 5n, Game.South{}, None{}, None{}, [Game.Link{0n, 9n}, Game.Link{0n, 6n}, Game.Link{0n, 3n}, Game.Link{0n, 0n}, Game.Link{0n, 8n}, Game.Link{1n, 8n}, Game.Link{1n, 2n}]}, 
    B.Tile{B.Smelter{}, 0n, 3n, Game.South{}, None{}, None{}, []}, 
    B.Tile{B.Unloader{}, 0n, 2n, Game.South{}, None{}, None{}, []}, 
    B.Tile{B.Phase{}, 1n, 2n, Game.South{}, None{}, Some{Game.Link{1n, 8n}}, []}, 
    B.Tile{B.Smelter{}, 0n, 6n, Game.South{}, None{}, None{}, []}, 
    B.Tile{B.Phase{}, 0n, 8n, Game.South{}, None{}, None{}, []}, 
    B.Tile{B.Unloader{}, 1n, 5n, Game.South{}, None{}, None{}, []}]},
    [P.Inlet{1n, 2n, Game.East{}, M.Sand{}, a}, P.Inlet{1n, 8n, Game.East{}, M.Coal{}, b}], [P.Outlet{0n, 8n, Game.West{}}], [Game.Link{0n, 5n}]}

def d0_luck() -> B.Luck:
  B.Luck{[B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[3n]}], []}

def d0_full() -> B.Design:
  B.Design{B.Layout{2n, 11n, [B.Tile{B.Smelter{}, 0n, 9n, Game.South{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 0n, 0n, Game.South{}, None{}, None{}, []}, B.Tile{B.Phase{}, 1n, 8n, Game.South{}, None{}, Some{Game.Link{0n, 8n}}, []}, B.Tile{B.Node{}, 0n, 5n, Game.South{}, None{}, None{}, [Game.Link{0n, 9n}, Game.Link{0n, 6n}, Game.Link{0n, 3n}, Game.Link{0n, 0n}, Game.Link{0n, 8n}, Game.Link{1n, 8n}, Game.Link{1n, 2n}]}, B.Tile{B.Smelter{}, 0n, 3n, Game.South{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 0n, 2n, Game.South{}, None{}, None{}, []}, B.Tile{B.Phase{}, 1n, 2n, Game.South{}, None{}, Some{Game.Link{1n, 8n}}, []}, B.Tile{B.Smelter{}, 0n, 6n, Game.South{}, None{}, None{}, []}, B.Tile{B.Phase{}, 0n, 8n, Game.South{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 1n, 5n, Game.South{}, None{}, None{}, []}]}, [P.Inlet{1n, 2n, Game.East{}, M.Sand{}, Rate.Rate{30n, 0n}}, P.Inlet{1n, 8n, Game.East{}, M.Coal{}, Rate.Rate{30n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}], [Game.Link{0n, 5n}]}

def d0_site() -> B.Site:
  B.Site{[B.Tile{B.Smelter{}, 4n, 13n, Game.South{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 4n, 4n, Game.South{}, None{}, None{}, []}, B.Tile{B.Phase{}, 5n, 12n, Game.South{}, None{}, Some{Game.Link{4n, 12n}}, []}, B.Tile{B.Node{}, 4n, 9n, Game.South{}, None{}, None{}, [Game.Link{4n, 13n}, Game.Link{4n, 10n}, Game.Link{4n, 7n}, Game.Link{4n, 4n}, Game.Link{4n, 12n}, Game.Link{5n, 12n}, Game.Link{5n, 6n}]}, B.Tile{B.Smelter{}, 4n, 7n, Game.South{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 4n, 6n, Game.South{}, None{}, None{}, []}, B.Tile{B.Phase{}, 5n, 6n, Game.South{}, None{}, Some{Game.Link{5n, 12n}}, []}, B.Tile{B.Smelter{}, 4n, 10n, Game.South{}, None{}, None{}, []}, B.Tile{B.Phase{}, 4n, 12n, Game.South{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 5n, 9n, Game.South{}, None{}, None{}, []}, B.Tile{B.Phase{}, 7n, 6n, Game.West{}, None{}, Some{Game.Link{5n, 6n}}, []}, B.Tile{B.Phase{}, 7n, 12n, Game.West{}, None{}, Some{Game.Link{5n, 12n}}, []}, B.Tile{B.Conveyor{}, 3n, 12n, Game.West{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 8n, 6n, Game.West{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 8n, 12n, Game.West{}, None{}, None{}, []}, B.Tile{B.Void{}, 2n, 12n, Game.West{}, None{}, None{}, []}], [B.Feed{Some{10n}, Game.West{}, 13n, M.Sand{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.West{}, 14n, M.Coal{}, Rate.Rate{30n, 59n}}], [3n], [10n, 11n]}

def d0_parts() -> +List<B.Part>:
  [B.Oven{True{}, 1, 40, [B.Way{2n, Game.South{}}, B.Way{8n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.North{}}, B.Way{6n, Game.North{}}]}, B.Span{True{}, True{}, Some{B.Way{8n, Game.West{}}}, B.Sides{False{}, True{}, True{}, False{}}, [B.Way{0n, Game.North{}}, B.Way{7n, Game.South{}}, B.Way{8n, Game.West{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.North{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.South{}}, B.Way{9n, Game.North{}}]}, B.Lifter{None{}, 11, 60}, B.Span{True{}, True{}, Some{B.Way{2n, Game.North{}}}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{1n, Game.South{}}, B.Way{4n, Game.North{}}, B.Way{5n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.North{}}, B.Way{3n, Game.South{}}, B.Way{8n, Game.North{}}, B.Way{9n, Game.South{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{12n, Game.West{}}, B.Way{0n, Game.North{}}, B.Way{2n, Game.East{}}, B.Way{7n, Game.South{}}]}, B.Lifter{None{}, 11, 60}, B.Span{True{}, True{}, Some{B.Way{6n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.East{}}]}, B.Span{True{}, True{}, Some{B.Way{2n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.East{}}]}, B.Track{18790482, False{}, Game.West{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.West{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.West{}, Some{11n}, False{}}, B.Sink{}]

def d0_feeds() -> +List<B.Feed>:
  [B.Feed{Some{10n}, Game.West{}, 13n, M.Sand{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.West{}, 14n, M.Coal{}, Rate.Rate{30n, 59n}}]

def d0_state() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.South{}, 0n}, B.Partner{4n, Game.North{}, 0n}, B.Partner{6n, Game.East{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{3n, Game.West{}, 0n}, B.Partner{4n, Game.South{}, 0n}, B.Partner{7n, Game.North{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 4n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def d0_filled(+a: Rate.Rate, +b: Rate.Rate) -> {Last.filled(d0(a, b)) == d0_full() : B.Design}:
  {==}

def d0_begun() -> {B.init(B.Job{d0_full(), M.Nominal{}, d0_luck()}) == B.Live{B.Plant{d0_parts(), d0_feeds()}, d0_state()} : B.Live}:
  Last.begun(d0_full(), d0_luck(), d0_site(), B.Plant{d0_parts(), d0_feeds()}, d0_state(), {==}, {==}, {==}, {==}, {==})

def d0_marks() -> +List<H.Mark>:
  [H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]

def d0_ends() -> M.Yes(Last.loose_end(List.get(&2, B.Part, d0_parts(), 8n), d0_parts(), d0_feeds(), d0_state(), d0_marks(), 8n, 60n)):
  {==}

def d0_fails(+q: Rate.Request, +n: Nat, +a: Rate.Rate, +b: Rate.Rate, +want: Y.Wants(q), +pos: M.Yes(Nat.is_lt(0n, n)), +all: Last.All_needed(q, d0(a, b), n), w: L.works(q, d0(a, b), n)) -> Empty:
  Last.end_off(q, d0(a, b), n, Last.needs_four(q, d0(a, b), n, Last.same_want(q, want), pos, all, {==}), d0_luck(), d0_full(), d0_parts(), d0_feeds(), d0_state(), d0_marks(), 8n, 60n, d0_filled(a, b), d0_begun(), d0_ends(), w)

# (5, 0) rot0 [Span(true, 2), Span(true, 0), Span(true, 99), Unl(3), Unl(3)] [(0, 3, In(1)), (1, 3, In(0)), (2, 1, Exit)], placement 0
def d1(+a: Rate.Rate, +b: Rate.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
    B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []}, 
    B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 1n}}, []}, 
    B.Tile{B.Unloader{}, 5n, 1n, Game.East{}, None{}, None{}, []}, 
    B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []}, 
    B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []}, 
    B.Tile{B.Phase{}, 2n, 1n, Game.East{}, None{}, None{}, []}, 
    B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}, Game.Link{2n, 1n}]}, 
    B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []}, 
    B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 0n}}, []}, 
    B.Tile{B.Unloader{}, 8n, 1n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{8n, 0n, Game.South{}, M.Sand{}, a}, P.Inlet{2n, 0n, Game.South{}, M.Coal{}, b}], [P.Outlet{2n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}

def d1_luck() -> B.Luck:
  B.Luck{[B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[3n]}], []}

def d1_full() -> B.Design:
  B.Design{B.Layout{11n, 2n, [B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 1n}}, []}, B.Tile{B.Unloader{}, 5n, 1n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 2n, 1n, Game.East{}, None{}, None{}, []}, B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}, Game.Link{2n, 1n}]}, B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 0n}}, []}, B.Tile{B.Unloader{}, 8n, 1n, Game.East{}, None{}, None{}, []}]}, [P.Inlet{8n, 0n, Game.South{}, M.Sand{}, Rate.Rate{30n, 0n}}, P.Inlet{2n, 0n, Game.South{}, M.Coal{}, Rate.Rate{30n, 0n}}], [P.Outlet{2n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}

def d1_site() -> B.Site:
  B.Site{[B.Tile{B.Smelter{}, 7n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 6n, 4n, Game.East{}, None{}, Some{Game.Link{6n, 5n}}, []}, B.Tile{B.Unloader{}, 9n, 5n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 13n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 6n, 5n, Game.East{}, None{}, None{}, []}, B.Tile{B.Node{}, 9n, 4n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{7n, 4n}, Game.Link{10n, 4n}, Game.Link{13n, 4n}, Game.Link{6n, 4n}, Game.Link{12n, 4n}, Game.Link{6n, 5n}]}, B.Tile{B.Smelter{}, 10n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 12n, 4n, Game.East{}, None{}, Some{Game.Link{6n, 4n}}, []}, B.Tile{B.Unloader{}, 12n, 5n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 12n, 2n, Game.North{}, None{}, Some{Game.Link{12n, 4n}}, []}, B.Tile{B.Phase{}, 6n, 2n, Game.North{}, None{}, Some{Game.Link{6n, 4n}}, []}, B.Tile{B.Conveyor{}, 6n, 6n, Game.North{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 12n, 1n, Game.North{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 6n, 1n, Game.North{}, None{}, None{}, []}, B.Tile{B.Void{}, 6n, 7n, Game.North{}, None{}, None{}, []}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Sand{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{30n, 59n}}], [6n], [10n, 11n]}

def d1_parts() -> +List<B.Part>:
  [B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.East{}}]}, B.Span{True{}, True{}, Some{B.Way{5n, Game.North{}}}, B.Sides{False{}, True{}, True{}, False{}}, [B.Way{0n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{5n, Game.North{}}]}, B.Lifter{None{}, 11, 60}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.East{}}, B.Way{5n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{8n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, True{}, False{}}, [B.Way{12n, Game.North{}}, B.Way{0n, Game.East{}}, B.Way{1n, Game.South{}}, B.Way{3n, Game.West{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.West{}}, B.Way{6n, Game.West{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Span{True{}, True{}, Some{B.Way{1n, Game.West{}}}, B.Sides{True{}, True{}, True{}, False{}}, [B.Way{4n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{9n, Game.North{}}]}, B.Lifter{None{}, 11, 60}, B.Span{True{}, True{}, Some{B.Way{8n, Game.North{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.South{}}]}, B.Span{True{}, True{}, Some{B.Way{1n, Game.North{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.South{}}]}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}]

def d1_feeds() -> +List<B.Feed>:
  [B.Feed{Some{10n}, Game.North{}, 13n, M.Sand{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{30n, 59n}}]

def d1_state() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.West{}, 0n}, B.Partner{6n, Game.South{}, 0n}, B.Partner{7n, Game.East{}, 0n}]}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{4n, Game.East{}, 0n}, B.Partner{7n, Game.West{}, 0n}, B.Partner{8n, Game.South{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def d1_filled(+a: Rate.Rate, +b: Rate.Rate) -> {Last.filled(d1(a, b)) == d1_full() : B.Design}:
  {==}

def d1_begun() -> {B.init(B.Job{d1_full(), M.Nominal{}, d1_luck()}) == B.Live{B.Plant{d1_parts(), d1_feeds()}, d1_state()} : B.Live}:
  Last.begun(d1_full(), d1_luck(), d1_site(), B.Plant{d1_parts(), d1_feeds()}, d1_state(), {==}, {==}, {==}, {==}, {==})

def d1_marks() -> +List<H.Mark>:
  [H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]

def d1_ends() -> M.Yes(Last.loose_end(List.get(&2, B.Part, d1_parts(), 5n), d1_parts(), d1_feeds(), d1_state(), d1_marks(), 5n, 60n)):
  {==}

def d1_fails(+q: Rate.Request, +n: Nat, +a: Rate.Rate, +b: Rate.Rate, +want: Y.Wants(q), +pos: M.Yes(Nat.is_lt(0n, n)), +all: Last.All_needed(q, d1(a, b), n), w: L.works(q, d1(a, b), n)) -> Empty:
  Last.end_off(q, d1(a, b), n, Last.needs_four(q, d1(a, b), n, Last.same_want(q, want), pos, all, {==}), d1_luck(), d1_full(), d1_parts(), d1_feeds(), d1_state(), d1_marks(), 5n, 60n, d1_filled(a, b), d1_begun(), d1_ends(), w)

# (5, 0) rot0 [Span(true, 1), Span(true, 4), Unl(3), Unl(3), Span(true, 99)] [(0, 3, In(1)), (1, 3, In(0)), (4, 1, Exit)], placement 3
def d2(+a: Rate.Rate, +b: Rate.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
    B.Tile{B.Smelter{}, 3n, 0n, Game.West{}, None{}, None{}, []}, 
    B.Tile{B.Phase{}, 2n, 1n, Game.West{}, None{}, Some{Game.Link{2n, 0n}}, []}, 
    B.Tile{B.Phase{}, 2n, 0n, Game.West{}, None{}, None{}, []}, 
    B.Tile{B.Smelter{}, 6n, 0n, Game.West{}, None{}, None{}, []}, 
    B.Tile{B.Phase{}, 8n, 1n, Game.West{}, None{}, Some{Game.Link{2n, 1n}}, []}, 
    B.Tile{B.Unloader{}, 5n, 0n, Game.West{}, None{}, None{}, []}, 
    B.Tile{B.Smelter{}, 9n, 0n, Game.West{}, None{}, None{}, []}, 
    B.Tile{B.Smelter{}, 0n, 0n, Game.West{}, None{}, None{}, []}, 
    B.Tile{B.Unloader{}, 8n, 0n, Game.West{}, None{}, None{}, []}, 
    B.Tile{B.Node{}, 5n, 1n, Game.West{}, None{}, None{}, [Game.Link{9n, 0n}, Game.Link{6n, 0n}, Game.Link{3n, 0n}, Game.Link{0n, 0n}, Game.Link{8n, 1n}, Game.Link{2n, 1n}, Game.Link{2n, 0n}]}]},
    [P.Inlet{2n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{8n, 1n, Game.North{}, M.Coal{}, b}], [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{5n, 1n}]}

def d2_luck() -> B.Luck:
  B.Luck{[B.Row{[]}, B.Row{[]}, B.Row{[3n]}], []}

def d2_full() -> B.Design:
  B.Design{B.Layout{11n, 2n, [B.Tile{B.Smelter{}, 3n, 0n, Game.West{}, None{}, None{}, []}, B.Tile{B.Phase{}, 2n, 1n, Game.West{}, None{}, Some{Game.Link{2n, 0n}}, []}, B.Tile{B.Phase{}, 2n, 0n, Game.West{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 6n, 0n, Game.West{}, None{}, None{}, []}, B.Tile{B.Phase{}, 8n, 1n, Game.West{}, None{}, Some{Game.Link{2n, 1n}}, []}, B.Tile{B.Unloader{}, 5n, 0n, Game.West{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 9n, 0n, Game.West{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 0n, 0n, Game.West{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 8n, 0n, Game.West{}, None{}, None{}, []}, B.Tile{B.Node{}, 5n, 1n, Game.West{}, None{}, None{}, [Game.Link{9n, 0n}, Game.Link{6n, 0n}, Game.Link{3n, 0n}, Game.Link{0n, 0n}, Game.Link{8n, 1n}, Game.Link{2n, 1n}, Game.Link{2n, 0n}]}]}, [P.Inlet{2n, 1n, Game.North{}, M.Sand{}, Rate.Rate{30n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Coal{}, Rate.Rate{30n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{5n, 1n}]}

def d2_site() -> B.Site:
  B.Site{[B.Tile{B.Smelter{}, 7n, 4n, Game.West{}, None{}, None{}, []}, B.Tile{B.Phase{}, 6n, 5n, Game.West{}, None{}, Some{Game.Link{6n, 4n}}, []}, B.Tile{B.Phase{}, 6n, 4n, Game.West{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 10n, 4n, Game.West{}, None{}, None{}, []}, B.Tile{B.Phase{}, 12n, 5n, Game.West{}, None{}, Some{Game.Link{6n, 5n}}, []}, B.Tile{B.Unloader{}, 9n, 4n, Game.West{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 13n, 4n, Game.West{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 4n, 4n, Game.West{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 12n, 4n, Game.West{}, None{}, None{}, []}, B.Tile{B.Node{}, 9n, 5n, Game.West{}, None{}, None{}, [Game.Link{13n, 4n}, Game.Link{10n, 4n}, Game.Link{7n, 4n}, Game.Link{4n, 4n}, Game.Link{12n, 5n}, Game.Link{6n, 5n}, Game.Link{6n, 4n}]}, B.Tile{B.Phase{}, 6n, 7n, Game.South{}, None{}, Some{Game.Link{6n, 5n}}, []}, B.Tile{B.Phase{}, 12n, 7n, Game.South{}, None{}, Some{Game.Link{12n, 5n}}, []}, B.Tile{B.Conveyor{}, 6n, 3n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 6n, 8n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 12n, 8n, Game.South{}, None{}, None{}, []}, B.Tile{B.Void{}, 6n, 2n, Game.South{}, None{}, None{}, []}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Sand{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Coal{}, Rate.Rate{30n, 59n}}], [9n], [10n, 11n]}

def d2_parts() -> +List<B.Part>:
  [B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{2n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Span{True{}, True{}, Some{B.Way{2n, Game.South{}}}, B.Sides{False{}, False{}, True{}, True{}}, [B.Way{0n, Game.East{}}, B.Way{2n, Game.South{}}, B.Way{7n, Game.West{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, False{}, True{}, True{}}, [B.Way{12n, Game.South{}}, B.Way{0n, Game.East{}}, B.Way{1n, Game.North{}}, B.Way{7n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{1n, Game.West{}}}, B.Sides{True{}, False{}, True{}, True{}}, [B.Way{3n, Game.West{}}, B.Way{6n, Game.East{}}, B.Way{8n, Game.South{}}]}, B.Lifter{None{}, 11, 60}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.East{}}, B.Way{2n, Game.East{}}]}, B.Lifter{None{}, 11, 60}, B.Fixed{}, B.Span{True{}, True{}, Some{B.Way{1n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.North{}}]}, B.Span{True{}, True{}, Some{B.Way{4n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.North{}}]}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, False{}}, B.Sink{}]

def d2_feeds() -> +List<B.Feed>:
  [B.Feed{Some{10n}, Game.South{}, 13n, M.Sand{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Coal{}, Rate.Rate{30n, 59n}}]

def d2_state() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.West{}, 0n}, B.Partner{3n, Game.East{}, 0n}, B.Partner{9n, Game.North{}, 0n}]}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{0, M.Silicon{}, [B.Partner{3n, Game.West{}, 0n}, B.Partner{4n, Game.North{}, 0n}, B.Partner{6n, Game.East{}, 0n}]}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def d2_filled(+a: Rate.Rate, +b: Rate.Rate) -> {Last.filled(d2(a, b)) == d2_full() : B.Design}:
  {==}

def d2_begun() -> {B.init(B.Job{d2_full(), M.Nominal{}, d2_luck()}) == B.Live{B.Plant{d2_parts(), d2_feeds()}, d2_state()} : B.Live}:
  Last.begun(d2_full(), d2_luck(), d2_site(), B.Plant{d2_parts(), d2_feeds()}, d2_state(), {==}, {==}, {==}, {==}, {==})

def d2_marks() -> +List<H.Mark>:
  [H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]

def d2_ends() -> M.Yes(Last.loose_end(List.get(&2, B.Part, d2_parts(), 2n), d2_parts(), d2_feeds(), d2_state(), d2_marks(), 2n, 60n)):
  {==}

def d2_fails(+q: Rate.Request, +n: Nat, +a: Rate.Rate, +b: Rate.Rate, +want: Y.Wants(q), +pos: M.Yes(Nat.is_lt(0n, n)), +all: Last.All_needed(q, d2(a, b), n), w: L.works(q, d2(a, b), n)) -> Empty:
  Last.end_off(q, d2(a, b), n, Last.needs_four(q, d2(a, b), n, Last.same_want(q, want), pos, all, {==}), d2_luck(), d2_full(), d2_parts(), d2_feeds(), d2_state(), d2_marks(), 2n, 60n, d2_filled(a, b), d2_begun(), d2_ends(), w)

# (7, 0) rot0 [Span(true, 99), Span(true, 0), Belt(Titanium, 1), Router, Gate(true)] [(2, 1, Exit), (3, 1, In(1)), (4, 1, In(0))], placement 4
def d3(+a: Rate.Rate, +b: Rate.Rate) -> B.Design:
  B.Design{B.Layout{2n, 11n, [
    B.Tile{B.Smelter{}, 0n, 9n, Game.North{}, None{}, None{}, []}, 
    B.Tile{B.Titanium{}, 1n, 2n, Game.East{}, None{}, None{}, []}, 
    B.Tile{B.Node{}, 0n, 7n, Game.North{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{0n, 3n}, Game.Link{0n, 5n}, Game.Link{0n, 9n}, Game.Link{0n, 2n}, Game.Link{0n, 8n}]}, 
    B.Tile{B.Smelter{}, 0n, 5n, Game.North{}, None{}, None{}, []}, 
    B.Tile{B.Phase{}, 0n, 8n, Game.North{}, None{}, Some{Game.Link{0n, 2n}}, []}, 
    B.Tile{B.Underflow{}, 1n, 8n, Game.North{}, None{}, None{}, []}, 
    B.Tile{B.Smelter{}, 0n, 3n, Game.North{}, None{}, None{}, []}, 
    B.Tile{B.Phase{}, 0n, 2n, Game.North{}, None{}, None{}, []}, 
    B.Tile{B.Router{}, 1n, 7n, Game.North{}, None{}, None{}, []}, 
    B.Tile{B.Smelter{}, 0n, 0n, Game.North{}, None{}, None{}, []}]},
    [P.Inlet{1n, 8n, Game.East{}, M.Sand{}, a}, P.Inlet{1n, 7n, Game.East{}, M.Coal{}, b}], [P.Outlet{1n, 2n, Game.East{}}], [Game.Link{0n, 7n}]}

def d3_luck() -> B.Luck:
  B.Luck{[], []}

def d3_full() -> B.Design:
  B.Design{B.Layout{2n, 11n, [B.Tile{B.Smelter{}, 0n, 9n, Game.North{}, None{}, None{}, []}, B.Tile{B.Titanium{}, 1n, 2n, Game.East{}, None{}, None{}, []}, B.Tile{B.Node{}, 0n, 7n, Game.North{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{0n, 3n}, Game.Link{0n, 5n}, Game.Link{0n, 9n}, Game.Link{0n, 2n}, Game.Link{0n, 8n}]}, B.Tile{B.Smelter{}, 0n, 5n, Game.North{}, None{}, None{}, []}, B.Tile{B.Phase{}, 0n, 8n, Game.North{}, None{}, Some{Game.Link{0n, 2n}}, []}, B.Tile{B.Underflow{}, 1n, 8n, Game.North{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 0n, 3n, Game.North{}, None{}, None{}, []}, B.Tile{B.Phase{}, 0n, 2n, Game.North{}, None{}, None{}, []}, B.Tile{B.Router{}, 1n, 7n, Game.North{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 0n, 0n, Game.North{}, None{}, None{}, []}]}, [P.Inlet{1n, 8n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 7n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 2n, Game.East{}}], [Game.Link{0n, 7n}]}

def d3_site() -> B.Site:
  B.Site{[B.Tile{B.Smelter{}, 4n, 13n, Game.North{}, None{}, None{}, []}, B.Tile{B.Titanium{}, 5n, 6n, Game.East{}, None{}, None{}, []}, B.Tile{B.Node{}, 4n, 11n, Game.North{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{4n, 7n}, Game.Link{4n, 9n}, Game.Link{4n, 13n}, Game.Link{4n, 6n}, Game.Link{4n, 12n}]}, B.Tile{B.Smelter{}, 4n, 9n, Game.North{}, None{}, None{}, []}, B.Tile{B.Phase{}, 4n, 12n, Game.North{}, None{}, Some{Game.Link{4n, 6n}}, []}, B.Tile{B.Underflow{}, 5n, 12n, Game.North{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 4n, 7n, Game.North{}, None{}, None{}, []}, B.Tile{B.Phase{}, 4n, 6n, Game.North{}, None{}, None{}, []}, B.Tile{B.Router{}, 5n, 11n, Game.North{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 4n, 4n, Game.North{}, None{}, None{}, []}, B.Tile{B.Titanium{}, 6n, 12n, Game.West{}, None{}, None{}, []}, B.Tile{B.Titanium{}, 6n, 11n, Game.West{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 7n, 12n, Game.West{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 7n, 11n, Game.West{}, None{}, None{}, []}, B.Tile{B.Void{}, 6n, 6n, Game.East{}, None{}, None{}, []}], [B.Feed{Some{10n}, Game.West{}, 12n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.West{}, 13n, M.Coal{}, Rate.Rate{11n, 59n}}], [2n], []}

def d3_parts() -> +List<B.Part>:
  [B.Oven{True{}, 1, 40, [B.Way{4n, Game.South{}}, B.Way{5n, Game.South{}}]}, B.Track{43003360, False{}, Game.East{}, Some{14n}, False{}}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.North{}}, B.Way{6n, Game.South{}}, B.Way{8n, Game.North{}}]}, B.Span{True{}, True{}, Some{B.Way{7n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{0n, Game.North{}}, B.Way{2n, Game.South{}}, B.Way{5n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{10n}, Some{0n}, Some{4n}, Some{8n}}}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.South{}}, B.Way{3n, Game.North{}}, B.Way{7n, Game.South{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, False{}, True{}, True{}}, [B.Way{1n, Game.East{}}, B.Way{6n, Game.North{}}, B.Way{9n, Game.South{}}]}, B.Hub{[B.Way{2n, Game.West{}}, B.Way{3n, Game.South{}}, B.Way{5n, Game.North{}}, B.Way{11n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.North{}}, B.Way{7n, Game.North{}}]}, B.Track{43003360, False{}, Game.West{}, Some{5n}, False{}}, B.Track{43003360, False{}, Game.West{}, Some{8n}, False{}}, B.Track{18790482, False{}, Game.West{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.West{}, Some{11n}, True{}}, B.Sink{}]

def d3_feeds() -> +List<B.Feed>:
  [B.Feed{Some{10n}, Game.West{}, 12n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.West{}, 13n, M.Coal{}, Rate.Rate{11n, 59n}}]

def d3_state() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Flips{True{}, False{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n], [0n, 0n], 0n, False{}, False{}}

def d3_filled(+a: Rate.Rate, +b: Rate.Rate) -> {Last.filled(d3(a, b)) == d3_full() : B.Design}:
  {==}

def d3_begun() -> {B.init(B.Job{d3_full(), M.Nominal{}, d3_luck()}) == B.Live{B.Plant{d3_parts(), d3_feeds()}, d3_state()} : B.Live}:
  Last.begun(d3_full(), d3_luck(), d3_site(), B.Plant{d3_parts(), d3_feeds()}, d3_state(), {==}, {==}, {==}, {==}, {==})

def d3_marks() -> +List<H.Mark>:
  [H.Mark{H.Kinds{True{}, True{}, True{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, True{}, True{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]

def d3_closed() -> M.Yes(H.certifies(B.Live{B.Plant{d3_parts(), d3_feeds()}, d3_state()}, d3_marks())):
  {==}

def d3_few() -> M.Yes(Nat.is_le(H.makers_in(B.Live{B.Plant{d3_parts(), d3_feeds()}, d3_state()}, d3_marks()), 3n)):
  {==}

def d3_fails(+q: Rate.Request, +n: Nat, +a: Rate.Rate, +b: Rate.Rate, +want: Y.Wants(q), +pos: M.Yes(Nat.is_lt(0n, n)), +all: Last.All_needed(q, d3(a, b), n), w: L.works(q, d3(a, b), n)) -> Empty:
  Last.cut_off(q, d3(a, b), n, Last.needs_four(q, d3(a, b), n, Last.same_want(q, want), pos, all, {==}), d3_luck(), d3_full(), B.Live{B.Plant{d3_parts(), d3_feeds()}, d3_state()}, d3_marks(), d3_filled(a, b), d3_begun(), d3_closed(), d3_few(), w)

# (7, 0) rot0 [Span(true, 99), Span(true, 0), Gate(true), Gate(false), Belt(Plastanium, 3)] [(2, 1, Exit), (3, 1, In(1)), (4, 1, In(0))], placement 2
def d4(+a: Rate.Rate, +b: Rate.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
    B.Tile{B.Phase{}, 2n, 1n, Game.East{}, None{}, None{}, []}, 
    B.Tile{B.Overflow{}, 7n, 0n, Game.East{}, None{}, None{}, []}, 
    B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []}, 
    B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []}, 
    B.Tile{B.Underflow{}, 2n, 0n, Game.East{}, None{}, None{}, []}, 
    B.Tile{B.Node{}, 7n, 1n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{5n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 1n}, Game.Link{8n, 1n}]}, 
    B.Tile{B.Smelter{}, 5n, 0n, Game.East{}, None{}, None{}, []}, 
    B.Tile{B.Phase{}, 8n, 1n, Game.East{}, None{}, Some{Game.Link{2n, 1n}}, []}, 
    B.Tile{B.Plastanium{}, 8n, 0n, Game.North{}, None{}, None{}, []}, 
    B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{8n, 0n, Game.South{}, M.Sand{}, a}, P.Inlet{7n, 0n, Game.South{}, M.Coal{}, b}], [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{7n, 1n}]}

def d4_luck() -> B.Luck:
  B.Luck{[], []}

def d4_full() -> B.Design:
  B.Design{B.Layout{11n, 2n, [B.Tile{B.Phase{}, 2n, 1n, Game.East{}, None{}, None{}, []}, B.Tile{B.Overflow{}, 7n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Underflow{}, 2n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Node{}, 7n, 1n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{5n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 1n}, Game.Link{8n, 1n}]}, B.Tile{B.Smelter{}, 5n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 8n, 1n, Game.East{}, None{}, Some{Game.Link{2n, 1n}}, []}, B.Tile{B.Plastanium{}, 8n, 0n, Game.North{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []}]}, [P.Inlet{8n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{7n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{7n, 1n}]}

def d4_site() -> B.Site:
  B.Site{[B.Tile{B.Phase{}, 6n, 5n, Game.East{}, None{}, None{}, []}, B.Tile{B.Overflow{}, 11n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 13n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Underflow{}, 6n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Node{}, 11n, 5n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{7n, 4n}, Game.Link{9n, 4n}, Game.Link{13n, 4n}, Game.Link{6n, 5n}, Game.Link{12n, 5n}]}, B.Tile{B.Smelter{}, 9n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 12n, 5n, Game.East{}, None{}, Some{Game.Link{6n, 5n}}, []}, B.Tile{B.Plastanium{}, 12n, 4n, Game.North{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 7n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Titanium{}, 12n, 3n, Game.North{}, None{}, None{}, []}, B.Tile{B.Titanium{}, 11n, 3n, Game.North{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 6n, 3n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 12n, 2n, Game.North{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 11n, 2n, Game.North{}, None{}, None{}, []}, B.Tile{B.Void{}, 6n, 2n, Game.South{}, None{}, None{}, []}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}], [5n], []}

def d4_parts() -> +List<B.Part>:
  [B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{2n, Game.West{}}, B.Way{4n, Game.South{}}, B.Way{9n, Game.East{}}]}, B.Gate{B.Over{}, None{}, B.Four{Some{8n}, Some{5n}, Some{6n}, Some{11n}}}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{4n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{7n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{9n}, Some{0n}, Some{2n}, Some{12n}}}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.East{}}, B.Way{5n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{0n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{3n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.South{}}]}, B.Stack{B.Hauls{}, Some{7n}, [B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{7n, Game.North{}}, B.Way{10n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{4n, Game.West{}}, B.Way{6n, Game.East{}}]}, B.Track{43003360, False{}, Game.North{}, Some{8n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{1n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}]

def d4_feeds() -> +List<B.Feed>:
  [B.Feed{Some{10n}, Game.North{}, 13n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}]

def d4_state() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Tray{None{}, 0n, False{}, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def d4_filled(+a: Rate.Rate, +b: Rate.Rate) -> {Last.filled(d4(a, b)) == d4_full() : B.Design}:
  {==}

def d4_begun() -> {B.init(B.Job{d4_full(), M.Nominal{}, d4_luck()}) == B.Live{B.Plant{d4_parts(), d4_feeds()}, d4_state()} : B.Live}:
  Last.begun(d4_full(), d4_luck(), d4_site(), B.Plant{d4_parts(), d4_feeds()}, d4_state(), {==}, {==}, {==}, {==}, {==})

def d4_marks() -> +List<H.Mark>:
  [H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, True{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{True{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, False{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}, H.Mark{H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}, H.Kinds{False{}, False{}, False{}, True{}}}]

def d4_closed() -> M.Yes(H.certifies(B.Live{B.Plant{d4_parts(), d4_feeds()}, d4_state()}, d4_marks())):
  {==}

def d4_few() -> M.Yes(Nat.is_le(H.makers_in(B.Live{B.Plant{d4_parts(), d4_feeds()}, d4_state()}, d4_marks()), 3n)):
  {==}

def d4_fails(+q: Rate.Request, +n: Nat, +a: Rate.Rate, +b: Rate.Rate, +want: Y.Wants(q), +pos: M.Yes(Nat.is_lt(0n, n)), +all: Last.All_needed(q, d4(a, b), n), w: L.works(q, d4(a, b), n)) -> Empty:
  Last.cut_off(q, d4(a, b), n, Last.needs_four(q, d4(a, b), n, Last.same_want(q, want), pos, all, {==}), d4_luck(), d4_full(), B.Live{B.Plant{d4_parts(), d4_feeds()}, d4_state()}, d4_marks(), d4_filled(a, b), d4_begun(), d4_closed(), d4_few(), w)
