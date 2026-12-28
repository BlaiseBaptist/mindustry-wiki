import Base
import ../../../model/Blocks.bend as B
import ../../../model/Game.bend as Game
import ../../../model/Machine.bend as M
import ../../../model/Ports.bend as P
import ../../../model/Rate.bend as R
import ../../../model/Cycle.bend as C
import ../../../model/Handover.bend as H
import ../../../model/Law.bend as L
import ../../../model/Strips.bend as S

def sink_first() -> B.Luck:
  B.Luck{[B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[]}, B.Row{[3n]}, B.Row{[3n]}, B.Row{[3n]}, B.Row{[3n]}, B.Row{[3n]}], []}

def leak_1(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, Some{Game.Link{8n, 0n}}, []},
      B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 8n, 1n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}]}]},
    [P.Inlet{8n, 0n, Game.South{}, M.Sand{}, a}, P.Inlet{2n, 0n, Game.South{}, M.Coal{}, b}], [P.Outlet{8n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}

def leak_1_full() -> B.Design:
  B.Design{B.Layout{11n, 2n, [B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, Some{Game.Link{8n, 0n}}, []}, B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 2n, 1n, Game.East{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 5n, 1n, Game.East{}, None{}, None{}, []}, B.Tile{B.Titanium{}, 8n, 1n, Game.North{}, None{}, None{}, []}, B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}]}]}, [P.Inlet{8n, 0n, Game.South{}, M.Sand{}, R.Rate{30n, 0n}}, P.Inlet{2n, 0n, Game.South{}, M.Coal{}, R.Rate{30n, 0n}}], [P.Outlet{8n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}

def leak_1_site() -> B.Site:
  B.Site{[B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 7n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 10n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 13n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 6n, 4n, Game.East{}, None{}, Some{Game.Link{12n, 4n}}, []}, B.Tile{B.Phase{}, 12n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 6n, 5n, Game.East{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 9n, 5n, Game.East{}, None{}, None{}, []}, B.Tile{B.Titanium{}, 12n, 5n, Game.North{}, None{}, None{}, []}, B.Tile{B.Node{}, 9n, 4n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{7n, 4n}, Game.Link{10n, 4n}, Game.Link{13n, 4n}, Game.Link{6n, 4n}, Game.Link{12n, 4n}]}, B.Tile{B.Phase{}, 12n, 2n, Game.North{}, None{}, Some{Game.Link{12n, 4n}}, []}, B.Tile{B.Phase{}, 6n, 2n, Game.North{}, None{}, Some{Game.Link{6n, 4n}}, []}, B.Tile{B.Conveyor{}, 12n, 1n, Game.North{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 6n, 1n, Game.North{}, None{}, None{}, []}, B.Tile{B.Void{}, 12n, 6n, Game.North{}, None{}, None{}, []}], [B.Feed{Some{10n}, Game.North{}, 12n, M.Sand{}, R.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.North{}, 13n, M.Coal{}, R.Rate{30n, 59n}}], [9n], [10n, 11n]}

def leak_1_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{6n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{5n, Game.East{}}}, B.Sides{True{}, True{}, True{}, False{}}, [B.Way{6n, Game.North{}}, B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, False{}}, [B.Way{8n, Game.North{}}, B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}]}, B.Lifter{None{}, 11, 60}, B.Lifter{None{}, 11, 60}, B.Track{43003360, False{}, Game.North{}, Some{14n}, False{}}, B.Fixed{}, B.Span{True{}, True{}, Some{B.Way{5n, Game.North{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{12n, Game.South{}}]}, B.Span{True{}, True{}, Some{B.Way{4n, Game.North{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.South{}}]}, B.Track{18790482, False{}, Game.North{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 12n, M.Sand{}, R.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.North{}, 13n, M.Coal{}, R.Rate{30n, 59n}}]}

def leak_1_at0() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{4n, Game.South{}, 0n}, B.Partner{0n, Game.West{}, 0n}, B.Partner{1n, Game.East{}, 0n}]}, B.Lift{0, M.Silicon{}, [B.Partner{9n, Game.South{}, 0n}, B.Partner{1n, Game.West{}, 0n}, B.Partner{2n, Game.East{}, 0n}]}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n], [0n, 0n], 0n, False{}, False{}}

def leak_1_at8() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{2n, 2n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Lift{60, M.Silicon{}, [B.Partner{4n, Game.South{}, 0n}, B.Partner{0n, Game.West{}, 0n}, B.Partner{1n, Game.East{}, 0n}]}, B.Lift{60, M.Silicon{}, [B.Partner{9n, Game.South{}, 0n}, B.Partner{1n, Game.West{}, 0n}, B.Partner{2n, Game.East{}, 0n}]}, B.Belt{M.One{M.Sand{}, 215016800}, 215016800, 0n}, B.Still{}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Belt{M.Empty{}, 536870912, 8n}, B.Belt{M.Empty{}, 536870912, 8n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n], [0n, 0n], 8n, True{}, False{}}

def leak_1_filled(+a: R.Rate, +b: R.Rate) -> {S.filled(leak_1(a, b)) == leak_1_full() : B.Design}:
  {==}

def leak_1_sited() -> {B.site(leak_1_full()) == leak_1_site() : B.Site}:
  {==}

def leak_1_placed() -> M.Yes(B.all_modelled(B.tiles_of(leak_1_full())) && B.apart(B.places_of(leak_1_site()))):
  {==}

def leak_1_docks() -> {B.dock_short(leak_1_site(), sink_first()) == False{} : Bool}:
  {==}

def leak_1_parts() -> {B.plant_of(leak_1_site(), M.Nominal{}, sink_first()) == leak_1_plant() : B.Plant}:
  {==}

def leak_1_state() -> {B.start(leak_1_site(), sink_first(), False{}) == leak_1_at0() : B.State}:
  {==}

def leak_1_begun() -> {B.init(B.Job{leak_1_full(), M.Nominal{}, sink_first()}) == B.Live{leak_1_plant(), leak_1_at0()} : B.Live}:
  S.begun(leak_1_full(), sink_first(), leak_1_site(), leak_1_plant(), leak_1_at0(), leak_1_sited(), leak_1_placed(), leak_1_docks(), leak_1_parts(), leak_1_state())

def leak_1_end8() -> M.Yes(S.faulted(C.run(~B.Live, ~B.step, 8n, B.Live{leak_1_plant(), leak_1_at8()}))):
  {==}

def leak_1_from0() -> {C.run(~B.Live, ~B.step, 8n, B.Live{leak_1_plant(), leak_1_at0()}) == B.Live{leak_1_plant(), leak_1_at8()} : B.Live}:
  {==}

def leak_1_end0() -> M.Yes(S.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, 8n), B.Live{leak_1_plant(), leak_1_at0()}))):
  S.onward(8n, 8n, B.Live{leak_1_plant(), leak_1_at0()}, B.Live{leak_1_plant(), leak_1_at8()}, leak_1_from0(), leak_1_end8())

def leak_1_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +want: H.Wanted(q), w: L.works(q, leak_1(a, b), n)) -> Empty:
  S.leak_fails(q, leak_1(a, b), n, want, sink_first(), Nat.add(8n, 8n), S.leaks_from(leak_1(a, b), sink_first(), Nat.add(8n, 8n), leak_1_full(), B.Live{leak_1_plant(), leak_1_at0()}, leak_1_filled(a, b), leak_1_begun(), leak_1_end0()), w)
