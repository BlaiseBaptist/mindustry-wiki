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

def leak_15(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 8n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 1n, Game.East{}, None{}, Some{Game.Link{8n, 1n}}, []},
      B.Tile{B.Phase{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 1n, Game.East{}, None{}, Some{Game.Link{5n, 1n}}, []},
      B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 1n}, Game.Link{5n, 1n}, Game.Link{8n, 1n}]}]},
    [P.Inlet{2n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{8n, 1n, Game.North{}, M.Coal{}, b}], [P.Outlet{5n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}

def leak_15_full() -> B.Design:
  B.Design{B.Layout{11n, 2n, [B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 2n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 8n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 2n, 1n, Game.East{}, None{}, Some{Game.Link{8n, 1n}}, []}, B.Tile{B.Phase{}, 5n, 1n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 8n, 1n, Game.East{}, None{}, Some{Game.Link{5n, 1n}}, []}, B.Tile{B.Node{}, 5n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{6n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 1n}, Game.Link{5n, 1n}, Game.Link{8n, 1n}]}]}, [P.Inlet{2n, 1n, Game.North{}, M.Sand{}, R.Rate{30n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Coal{}, R.Rate{30n, 0n}}], [P.Outlet{5n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}

def leak_15_site() -> B.Site:
  B.Site{[B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 7n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 10n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 13n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 6n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Unloader{}, 12n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 6n, 5n, Game.East{}, None{}, Some{Game.Link{12n, 5n}}, []}, B.Tile{B.Phase{}, 9n, 5n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 12n, 5n, Game.East{}, None{}, Some{Game.Link{9n, 5n}}, []}, B.Tile{B.Node{}, 9n, 4n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{7n, 4n}, Game.Link{10n, 4n}, Game.Link{13n, 4n}, Game.Link{6n, 5n}, Game.Link{9n, 5n}, Game.Link{12n, 5n}]}, B.Tile{B.Phase{}, 6n, 7n, Game.South{}, None{}, Some{Game.Link{6n, 5n}}, []}, B.Tile{B.Phase{}, 12n, 7n, Game.South{}, None{}, Some{Game.Link{12n, 5n}}, []}, B.Tile{B.Conveyor{}, 9n, 6n, Game.North{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 6n, 8n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 12n, 8n, Game.South{}, None{}, None{}, []}, B.Tile{B.Void{}, 9n, 7n, Game.North{}, None{}, None{}, []}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Sand{}, R.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Coal{}, R.Rate{30n, 59n}}], [9n], [10n, 11n]}

def leak_15_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{6n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Lifter{None{}, 11, 60}, B.Lifter{None{}, 11, 60}, B.Span{True{}, True{}, Some{B.Way{8n, Game.East{}}}, B.Sides{True{}, False{}, True{}, True{}}, [B.Way{4n, Game.South{}}, B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{12n, Game.North{}}, B.Way{1n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{9n, Game.South{}}]}, B.Span{True{}, True{}, Some{B.Way{7n, Game.West{}}}, B.Sides{True{}, False{}, False{}, True{}}, [B.Way{5n, Game.South{}}, B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}]}, B.Fixed{}, B.Span{True{}, True{}, Some{B.Way{6n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.North{}}]}, B.Span{True{}, True{}, Some{B.Way{8n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.North{}}]}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, False{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Sand{}, R.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Coal{}, R.Rate{30n, 59n}}]}

def leak_15_at0() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{0, M.Silicon{}, [B.Partner{6n, Game.North{}, 0n}, B.Partner{0n, Game.West{}, 0n}, B.Partner{1n, Game.East{}, 0n}]}, B.Lift{0, M.Silicon{}, [B.Partner{8n, Game.North{}, 0n}, B.Partner{2n, Game.West{}, 0n}, B.Partner{3n, Game.East{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def leak_15_at8() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{60, M.Silicon{}, [B.Partner{6n, Game.North{}, 0n}, B.Partner{0n, Game.West{}, 0n}, B.Partner{1n, Game.East{}, 0n}]}, B.Lift{60, M.Silicon{}, [B.Partner{8n, Game.North{}, 0n}, B.Partner{2n, Game.West{}, 0n}, B.Partner{3n, Game.East{}, 0n}]}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Stock{1n, 2n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Still{}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Belt{M.One{M.Sand{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 8n}, B.Belt{M.Empty{}, 536870912, 8n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 8n, True{}, False{}}

def leak_15_at16() -> B.State:
  B.State{[B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{28, M.Sand{}, [B.Partner{0n, Game.West{}, 0n}, B.Partner{6n, Game.North{}, 2n}, B.Partner{1n, Game.East{}, 0n}]}, B.Lift{60, M.Silicon{}, [B.Partner{8n, Game.North{}, 0n}, B.Partner{2n, Game.West{}, 0n}, B.Partner{3n, Game.East{}, 0n}]}, B.Stock{2n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Stock{2n, 5n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Still{}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Belt{M.One{M.Sand{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 16n}, B.Belt{M.Empty{}, 536870912, 16n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 16n, True{}, False{}}

def leak_15_at24() -> B.State:
  B.State{[B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{3n, 2n, 0n, 2, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{56, M.Coal{}, [B.Partner{6n, Game.North{}, 0n}, B.Partner{0n, Game.West{}, 2n}, B.Partner{1n, Game.East{}, 0n}]}, B.Lift{60, M.Silicon{}, [B.Partner{8n, Game.North{}, 0n}, B.Partner{2n, Game.West{}, 0n}, B.Partner{3n, Game.East{}, 0n}]}, B.Stock{4n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Stock{2n, 8n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Still{}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Belt{M.Two{M.Sand{}, 357019200, M.Sand{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 24n}, B.Belt{M.Empty{}, 536870912, 24n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 4n, True{}, False{}}

def leak_15_at32() -> B.State:
  B.State{[B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{4n, 2n, 0n, 9, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{24, M.Coal{}, [B.Partner{0n, Game.West{}, 0n}, B.Partner{6n, Game.North{}, 2n}, B.Partner{1n, Game.East{}, 0n}]}, B.Lift{60, M.Silicon{}, [B.Partner{8n, Game.North{}, 0n}, B.Partner{2n, Game.West{}, 0n}, B.Partner{3n, Game.East{}, 0n}]}, B.Stock{9n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Stock{0n, 10n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Still{}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Belt{M.Three{M.Sand{}, 507343168, M.Sand{}, 281857216, M.Sand{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 32n}, B.Belt{M.Empty{}, 536870912, 32n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 12n, True{}, False{}}

def leak_15_filled(+a: R.Rate, +b: R.Rate) -> {S.filled(leak_15(a, b)) == leak_15_full() : B.Design}:
  {==}

def leak_15_sited() -> {B.site(leak_15_full()) == leak_15_site() : B.Site}:
  {==}

def leak_15_placed() -> M.Yes(B.all_modelled(B.tiles_of(leak_15_full())) && B.apart(B.places_of(leak_15_site()))):
  {==}

def leak_15_docks() -> {B.dock_short(leak_15_site(), sink_first()) == False{} : Bool}:
  {==}

def leak_15_parts() -> {B.plant_of(leak_15_site(), M.Nominal{}, sink_first()) == leak_15_plant() : B.Plant}:
  {==}

def leak_15_state() -> {B.start(leak_15_site(), sink_first(), False{}) == leak_15_at0() : B.State}:
  {==}

def leak_15_begun() -> {B.init(B.Job{leak_15_full(), M.Nominal{}, sink_first()}) == B.Live{leak_15_plant(), leak_15_at0()} : B.Live}:
  S.begun(leak_15_full(), sink_first(), leak_15_site(), leak_15_plant(), leak_15_at0(), leak_15_sited(), leak_15_placed(), leak_15_docks(), leak_15_parts(), leak_15_state())

def leak_15_end32() -> M.Yes(S.faulted(C.run(~B.Live, ~B.step, 2n, B.Live{leak_15_plant(), leak_15_at32()}))):
  {==}

def leak_15_from24() -> {C.run(~B.Live, ~B.step, 8n, B.Live{leak_15_plant(), leak_15_at24()}) == B.Live{leak_15_plant(), leak_15_at32()} : B.Live}:
  {==}

def leak_15_end24() -> M.Yes(S.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, 2n), B.Live{leak_15_plant(), leak_15_at24()}))):
  S.onward(8n, 2n, B.Live{leak_15_plant(), leak_15_at24()}, B.Live{leak_15_plant(), leak_15_at32()}, leak_15_from24(), leak_15_end32())

def leak_15_from16() -> {C.run(~B.Live, ~B.step, 8n, B.Live{leak_15_plant(), leak_15_at16()}) == B.Live{leak_15_plant(), leak_15_at24()} : B.Live}:
  {==}

def leak_15_end16() -> M.Yes(S.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, 2n)), B.Live{leak_15_plant(), leak_15_at16()}))):
  S.onward(8n, Nat.add(8n, 2n), B.Live{leak_15_plant(), leak_15_at16()}, B.Live{leak_15_plant(), leak_15_at24()}, leak_15_from16(), leak_15_end24())

def leak_15_from8() -> {C.run(~B.Live, ~B.step, 8n, B.Live{leak_15_plant(), leak_15_at8()}) == B.Live{leak_15_plant(), leak_15_at16()} : B.Live}:
  {==}

def leak_15_end8() -> M.Yes(S.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, 2n))), B.Live{leak_15_plant(), leak_15_at8()}))):
  S.onward(8n, Nat.add(8n, Nat.add(8n, 2n)), B.Live{leak_15_plant(), leak_15_at8()}, B.Live{leak_15_plant(), leak_15_at16()}, leak_15_from8(), leak_15_end16())

def leak_15_from0() -> {C.run(~B.Live, ~B.step, 8n, B.Live{leak_15_plant(), leak_15_at0()}) == B.Live{leak_15_plant(), leak_15_at8()} : B.Live}:
  {==}

def leak_15_end0() -> M.Yes(S.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 2n)))), B.Live{leak_15_plant(), leak_15_at0()}))):
  S.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 2n))), B.Live{leak_15_plant(), leak_15_at0()}, B.Live{leak_15_plant(), leak_15_at8()}, leak_15_from0(), leak_15_end8())

def leak_15_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +want: H.Wanted(q), w: L.works(q, leak_15(a, b), n)) -> Empty:
  S.leak_fails(q, leak_15(a, b), n, want, sink_first(), Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 2n)))), S.leaks_from(leak_15(a, b), sink_first(), Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 2n)))), leak_15_full(), B.Live{leak_15_plant(), leak_15_at0()}, leak_15_filled(a, b), leak_15_begun(), leak_15_end0()), w)
