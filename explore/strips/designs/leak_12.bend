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

def leak_12(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 1n, Game.East{}, None{}, Some{Game.Link{8n, 1n}}, []},
      B.Tile{B.Unloader{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 1n, Game.East{}, None{}, Some{Game.Link{8n, 0n}}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{8n, 0n}, Game.Link{2n, 1n}, Game.Link{8n, 1n}]}]},
    [P.Inlet{2n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{8n, 1n, Game.North{}, M.Coal{}, b}], [P.Outlet{8n, 0n, Game.South{}}], [Game.Link{5n, 0n}]}

def leak_12_full() -> B.Design:
  B.Design{B.Layout{11n, 2n, [B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 2n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 2n, 1n, Game.East{}, None{}, Some{Game.Link{8n, 1n}}, []}, B.Tile{B.Unloader{}, 5n, 1n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 8n, 1n, Game.East{}, None{}, Some{Game.Link{8n, 0n}}, []}, B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{8n, 0n}, Game.Link{2n, 1n}, Game.Link{8n, 1n}]}]}, [P.Inlet{2n, 1n, Game.North{}, M.Sand{}, R.Rate{30n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Coal{}, R.Rate{30n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}], [Game.Link{5n, 0n}]}

def leak_12_site() -> B.Site:
  B.Site{[B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 7n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 10n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 13n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 6n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 12n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 6n, 5n, Game.East{}, None{}, Some{Game.Link{12n, 5n}}, []}, B.Tile{B.Unloader{}, 9n, 5n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 12n, 5n, Game.East{}, None{}, Some{Game.Link{12n, 4n}}, []}, B.Tile{B.Node{}, 9n, 4n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{7n, 4n}, Game.Link{10n, 4n}, Game.Link{13n, 4n}, Game.Link{12n, 4n}, Game.Link{6n, 5n}, Game.Link{12n, 5n}]}, B.Tile{B.Phase{}, 6n, 7n, Game.South{}, None{}, Some{Game.Link{6n, 5n}}, []}, B.Tile{B.Phase{}, 12n, 7n, Game.South{}, None{}, Some{Game.Link{12n, 5n}}, []}, B.Tile{B.Conveyor{}, 12n, 3n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 6n, 8n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 12n, 8n, Game.South{}, None{}, None{}, []}, B.Tile{B.Void{}, 12n, 2n, Game.South{}, None{}, None{}, []}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Sand{}, R.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Coal{}, R.Rate{30n, 59n}}], [9n], [10n, 11n]}

def leak_12_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{6n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Lifter{None{}, 11, 60}, B.Span{True{}, True{}, None{}, B.Sides{True{}, False{}, True{}, True{}}, [B.Way{12n, Game.South{}}, B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{8n, Game.North{}}]}, B.Span{True{}, True{}, Some{B.Way{8n, Game.East{}}}, B.Sides{True{}, False{}, True{}, True{}}, [B.Way{4n, Game.South{}}, B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}]}, B.Lifter{None{}, 11, 60}, B.Span{True{}, True{}, Some{B.Way{5n, Game.South{}}}, B.Sides{True{}, False{}, False{}, True{}}, [B.Way{5n, Game.South{}}, B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}]}, B.Fixed{}, B.Span{True{}, True{}, Some{B.Way{6n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.North{}}]}, B.Span{True{}, True{}, Some{B.Way{8n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.North{}}]}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, False{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Sand{}, R.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Coal{}, R.Rate{30n, 59n}}]}

def leak_12_at0() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{0, M.Silicon{}, [B.Partner{6n, Game.North{}, 0n}, B.Partner{0n, Game.West{}, 0n}, B.Partner{1n, Game.East{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{9n, Game.South{}, 0n}, B.Partner{1n, Game.West{}, 0n}, B.Partner{2n, Game.East{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def leak_12_at8() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{60, M.Silicon{}, [B.Partner{6n, Game.North{}, 0n}, B.Partner{0n, Game.West{}, 0n}, B.Partner{1n, Game.East{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Lift{11, M.Coal{}, [B.Partner{1n, Game.West{}, 0n}, B.Partner{9n, Game.South{}, 2n}, B.Partner{2n, Game.East{}, 0n}]}, B.Stock{1n, 2n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Still{}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Belt{M.One{M.Sand{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 8n}, B.Belt{M.Empty{}, 536870912, 8n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 8n, True{}, False{}}

def leak_12_at16() -> B.State:
  B.State{[B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Lift{28, M.Coal{}, [B.Partner{0n, Game.West{}, 0n}, B.Partner{6n, Game.North{}, 2n}, B.Partner{1n, Game.East{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Stock{2n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Lift{39, M.Coal{}, [B.Partner{1n, Game.West{}, 0n}, B.Partner{9n, Game.South{}, 2n}, B.Partner{2n, Game.East{}, 0n}]}, B.Stock{2n, 5n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Still{}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Belt{M.One{M.Sand{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 16n}, B.Belt{M.Empty{}, 536870912, 16n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 16n, True{}, False{}}

def leak_12_at24() -> B.State:
  B.State{[B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{1n, 3n, 0n, 0, 0n}, B.Lift{56, M.Coal{}, [B.Partner{6n, Game.North{}, 0n}, B.Partner{0n, Game.West{}, 2n}, B.Partner{1n, Game.East{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Stock{4n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Lift{7, M.Sand{}, [B.Partner{1n, Game.West{}, 0n}, B.Partner{9n, Game.South{}, 2n}, B.Partner{2n, Game.East{}, 0n}]}, B.Stock{2n, 8n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Still{}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Belt{M.Two{M.Sand{}, 357019200, M.Coal{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 24n}, B.Belt{M.Empty{}, 536870912, 24n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 4n, True{}, False{}}

def leak_12_at32() -> B.State:
  B.State{[B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{3n, 3n, 0n, 8, 0n}, B.Lift{24, M.Coal{}, [B.Partner{6n, Game.North{}, 0n}, B.Partner{1n, Game.East{}, 2n}, B.Partner{0n, Game.West{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Stock{8n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Lift{35, M.Sand{}, [B.Partner{1n, Game.West{}, 0n}, B.Partner{9n, Game.South{}, 2n}, B.Partner{2n, Game.East{}, 0n}]}, B.Stock{0n, 10n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Still{}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Belt{M.Two{M.Sand{}, 507343168, M.Coal{}, 244276256}, 244276256, 0n}, B.Belt{M.Empty{}, 536870912, 32n}, B.Belt{M.Empty{}, 536870912, 32n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 12n, True{}, False{}}

def leak_12_filled(+a: R.Rate, +b: R.Rate) -> {S.filled(leak_12(a, b)) == leak_12_full() : B.Design}:
  {==}

def leak_12_sited() -> {B.site(leak_12_full()) == leak_12_site() : B.Site}:
  {==}

def leak_12_placed() -> M.Yes(B.all_modelled(B.tiles_of(leak_12_full())) && B.apart(B.places_of(leak_12_site()))):
  {==}

def leak_12_docks() -> {B.dock_short(leak_12_site(), sink_first()) == False{} : Bool}:
  {==}

def leak_12_parts() -> {B.plant_of(leak_12_site(), M.Nominal{}, sink_first()) == leak_12_plant() : B.Plant}:
  {==}

def leak_12_state() -> {B.start(leak_12_site(), sink_first(), False{}) == leak_12_at0() : B.State}:
  {==}

def leak_12_begun() -> {B.init(B.Job{leak_12_full(), M.Nominal{}, sink_first()}) == B.Live{leak_12_plant(), leak_12_at0()} : B.Live}:
  S.begun(leak_12_full(), sink_first(), leak_12_site(), leak_12_plant(), leak_12_at0(), leak_12_sited(), leak_12_placed(), leak_12_docks(), leak_12_parts(), leak_12_state())

def leak_12_end32() -> M.Yes(S.faulted(C.run(~B.Live, ~B.step, 2n, B.Live{leak_12_plant(), leak_12_at32()}))):
  {==}

def leak_12_from24() -> {C.run(~B.Live, ~B.step, 8n, B.Live{leak_12_plant(), leak_12_at24()}) == B.Live{leak_12_plant(), leak_12_at32()} : B.Live}:
  {==}

def leak_12_end24() -> M.Yes(S.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, 2n), B.Live{leak_12_plant(), leak_12_at24()}))):
  S.onward(8n, 2n, B.Live{leak_12_plant(), leak_12_at24()}, B.Live{leak_12_plant(), leak_12_at32()}, leak_12_from24(), leak_12_end32())

def leak_12_from16() -> {C.run(~B.Live, ~B.step, 8n, B.Live{leak_12_plant(), leak_12_at16()}) == B.Live{leak_12_plant(), leak_12_at24()} : B.Live}:
  {==}

def leak_12_end16() -> M.Yes(S.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, 2n)), B.Live{leak_12_plant(), leak_12_at16()}))):
  S.onward(8n, Nat.add(8n, 2n), B.Live{leak_12_plant(), leak_12_at16()}, B.Live{leak_12_plant(), leak_12_at24()}, leak_12_from16(), leak_12_end24())

def leak_12_from8() -> {C.run(~B.Live, ~B.step, 8n, B.Live{leak_12_plant(), leak_12_at8()}) == B.Live{leak_12_plant(), leak_12_at16()} : B.Live}:
  {==}

def leak_12_end8() -> M.Yes(S.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, 2n))), B.Live{leak_12_plant(), leak_12_at8()}))):
  S.onward(8n, Nat.add(8n, Nat.add(8n, 2n)), B.Live{leak_12_plant(), leak_12_at8()}, B.Live{leak_12_plant(), leak_12_at16()}, leak_12_from8(), leak_12_end16())

def leak_12_from0() -> {C.run(~B.Live, ~B.step, 8n, B.Live{leak_12_plant(), leak_12_at0()}) == B.Live{leak_12_plant(), leak_12_at8()} : B.Live}:
  {==}

def leak_12_end0() -> M.Yes(S.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 2n)))), B.Live{leak_12_plant(), leak_12_at0()}))):
  S.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 2n))), B.Live{leak_12_plant(), leak_12_at0()}, B.Live{leak_12_plant(), leak_12_at8()}, leak_12_from0(), leak_12_end8())

def leak_12_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +want: H.Wanted(q), w: L.works(q, leak_12(a, b), n)) -> Empty:
  S.leak_fails(q, leak_12(a, b), n, want, sink_first(), Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 2n)))), S.leaks_from(leak_12(a, b), sink_first(), Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 2n)))), leak_12_full(), B.Live{leak_12_plant(), leak_12_at0()}, leak_12_filled(a, b), leak_12_begun(), leak_12_end0()), w)
