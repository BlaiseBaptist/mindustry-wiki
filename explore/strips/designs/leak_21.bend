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

def leak_21(+a: R.Rate, +b: R.Rate) -> B.Design:
  B.Design{B.Layout{11n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 0n}}, []},
      B.Tile{B.Unloader{}, 2n, 1n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Plastanium{}, 7n, 1n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 8n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 7n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{5n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}]}]},
    [P.Inlet{8n, 1n, Game.North{}, M.Sand{}, a}, P.Inlet{7n, 1n, Game.North{}, M.Coal{}, b}], [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}], [Game.Link{7n, 0n}]}

def leak_21_full() -> B.Design:
  B.Design{B.Layout{11n, 2n, [B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 5n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 9n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 8n, 0n, Game.East{}, None{}, Some{Game.Link{2n, 0n}}, []}, B.Tile{B.Unloader{}, 2n, 1n, Game.East{}, Some{M.Silicon{}}, None{}, []}, B.Tile{B.Plastanium{}, 7n, 1n, Game.South{}, None{}, None{}, []}, B.Tile{B.Overflow{}, 8n, 1n, Game.East{}, None{}, None{}, []}, B.Tile{B.Node{}, 7n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{5n, 0n}, Game.Link{9n, 0n}, Game.Link{2n, 0n}, Game.Link{8n, 0n}]}]}, [P.Inlet{8n, 1n, Game.North{}, M.Sand{}, R.Rate{11n, 0n}}, P.Inlet{7n, 1n, Game.North{}, M.Coal{}, R.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}], [Game.Link{7n, 0n}]}

def leak_21_site() -> B.Site:
  B.Site{[B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 7n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 9n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Smelter{}, 13n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 6n, 4n, Game.East{}, None{}, None{}, []}, B.Tile{B.Phase{}, 12n, 4n, Game.East{}, None{}, Some{Game.Link{6n, 4n}}, []}, B.Tile{B.Unloader{}, 6n, 5n, Game.East{}, Some{M.Silicon{}}, None{}, []}, B.Tile{B.Plastanium{}, 11n, 5n, Game.South{}, None{}, None{}, []}, B.Tile{B.Overflow{}, 12n, 5n, Game.East{}, None{}, None{}, []}, B.Tile{B.Node{}, 11n, 4n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}, Game.Link{7n, 4n}, Game.Link{9n, 4n}, Game.Link{13n, 4n}, Game.Link{6n, 4n}, Game.Link{12n, 4n}]}, B.Tile{B.Titanium{}, 12n, 6n, Game.South{}, None{}, None{}, []}, B.Tile{B.Titanium{}, 11n, 6n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 6n, 3n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 6n, 6n, Game.North{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 12n, 7n, Game.South{}, None{}, None{}, []}, B.Tile{B.Conveyor{}, 11n, 7n, Game.South{}, None{}, None{}, []}, B.Tile{B.Void{}, 6n, 2n, Game.South{}, None{}, None{}, []}, B.Tile{B.Void{}, 6n, 7n, Game.North{}, None{}, None{}, []}], [B.Feed{Some{10n}, Game.South{}, 14n, M.Sand{}, R.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 15n, M.Coal{}, R.Rate{11n, 59n}}], [9n], []}

def leak_21_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{6n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{6n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{12n, Game.South{}}, B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{6n, Game.North{}}]}, B.Span{True{}, True{}, Some{B.Way{4n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{9n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{8n, Game.North{}}]}, B.Lifter{Some{M.Silicon{}}, 11, 60}, B.Stack{B.Hauls{}, Some{9n}, [B.Way{11n, Game.North{}}, B.Way{2n, Game.West{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.South{}}]}, B.Gate{B.Over{}, None{}, B.Four{Some{3n}, Some{10n}, Some{7n}, Some{5n}}}, B.Fixed{}, B.Track{43003360, False{}, Game.South{}, Some{8n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{7n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 14n, M.Sand{}, R.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 15n, M.Coal{}, R.Rate{11n, 59n}}]}

def leak_21_at0() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{13n, Game.North{}, 0n}, B.Partner{0n, Game.West{}, 0n}, B.Partner{1n, Game.East{}, 0n}, B.Partner{4n, Game.South{}, 0n}]}, B.Tray{None{}, 0n, False{}, 0n, 0n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def leak_21_at8() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Lift{60, M.Silicon{}, [B.Partner{13n, Game.North{}, 0n}, B.Partner{0n, Game.West{}, 0n}, B.Partner{1n, Game.East{}, 0n}, B.Partner{4n, Game.South{}, 0n}]}, B.Tray{None{}, 0n, False{}, 0n, 0n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Belt{M.One{M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 8n}, B.Belt{M.Empty{}, 536870912, 8n}, B.Belt{M.Empty{}, 536870912, 8n}, B.Belt{M.Empty{}, 536870912, 8n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [28n, 28n], 8n, True{}, False{}}

def leak_21_at16() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Lift{60, M.Silicon{}, [B.Partner{13n, Game.North{}, 0n}, B.Partner{0n, Game.West{}, 0n}, B.Partner{1n, Game.East{}, 0n}, B.Partner{4n, Game.South{}, 0n}]}, B.Tray{None{}, 0n, False{}, 0n, 0n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 473036960, M.Sand{}, 258020160}, 258020160, 0n}, B.Belt{M.Two{M.Coal{}, 473036960, M.Coal{}, 258020160}, 258020160, 0n}, B.Belt{M.Empty{}, 536870912, 16n}, B.Belt{M.Empty{}, 536870912, 16n}, B.Belt{M.Empty{}, 536870912, 16n}, B.Belt{M.Empty{}, 536870912, 16n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [56n, 56n], 16n, True{}, False{}}

def leak_21_at24() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Lift{60, M.Silicon{}, [B.Partner{13n, Game.North{}, 0n}, B.Partner{0n, Game.West{}, 0n}, B.Partner{1n, Game.East{}, 0n}, B.Partner{4n, Game.South{}, 0n}]}, B.Tray{None{}, 0n, False{}, 0n, 0n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 344026880, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 24n}, B.Belt{M.Empty{}, 536870912, 24n}, B.Belt{M.Empty{}, 536870912, 24n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [24n, 84n], 4n, True{}, False{}}

def leak_21_at32() -> B.State:
  B.State{[B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Lift{60, M.Silicon{}, [B.Partner{13n, Game.North{}, 0n}, B.Partner{0n, Game.West{}, 0n}, B.Partner{1n, Game.East{}, 0n}, B.Partner{4n, Game.South{}, 0n}]}, B.Tray{None{}, 0n, False{}, 0n, 0n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 473036960, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 244276256, M.Sand{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 32n}, B.Belt{M.Empty{}, 536870912, 32n}, B.Belt{M.Empty{}, 536870912, 32n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [52n, 172n], 12n, True{}, False{}}

def leak_21_at40() -> B.State:
  B.State{[B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Lift{60, M.Silicon{}, [B.Partner{13n, Game.North{}, 0n}, B.Partner{0n, Game.West{}, 0n}, B.Partner{1n, Game.East{}, 0n}, B.Partner{4n, Game.South{}, 0n}]}, B.Tray{None{}, 0n, False{}, 0n, 0n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 344026880, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 394600192, M.Sand{}, 169114336}, 169114336, 0n}, B.Belt{M.Empty{}, 536870912, 40n}, B.Belt{M.Empty{}, 536870912, 40n}, B.Belt{M.Empty{}, 536870912, 40n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [20n, 260n], 0n, True{}, False{}}

def leak_21_filled(+a: R.Rate, +b: R.Rate) -> {S.filled(leak_21(a, b)) == leak_21_full() : B.Design}:
  {==}

def leak_21_sited() -> {B.site(leak_21_full()) == leak_21_site() : B.Site}:
  {==}

def leak_21_placed() -> M.Yes(B.all_modelled(B.tiles_of(leak_21_full())) && B.apart(B.places_of(leak_21_site()))):
  {==}

def leak_21_docks() -> {B.dock_short(leak_21_site(), sink_first()) == False{} : Bool}:
  {==}

def leak_21_parts() -> {B.plant_of(leak_21_site(), M.Nominal{}, sink_first()) == leak_21_plant() : B.Plant}:
  {==}

def leak_21_state() -> {B.start(leak_21_site(), sink_first(), False{}) == leak_21_at0() : B.State}:
  {==}

def leak_21_begun() -> {B.init(B.Job{leak_21_full(), M.Nominal{}, sink_first()}) == B.Live{leak_21_plant(), leak_21_at0()} : B.Live}:
  S.begun(leak_21_full(), sink_first(), leak_21_site(), leak_21_plant(), leak_21_at0(), leak_21_sited(), leak_21_placed(), leak_21_docks(), leak_21_parts(), leak_21_state())

def leak_21_end40() -> M.Yes(S.faulted(C.run(~B.Live, ~B.step, 8n, B.Live{leak_21_plant(), leak_21_at40()}))):
  {==}

def leak_21_from32() -> {C.run(~B.Live, ~B.step, 8n, B.Live{leak_21_plant(), leak_21_at32()}) == B.Live{leak_21_plant(), leak_21_at40()} : B.Live}:
  {==}

def leak_21_end32() -> M.Yes(S.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, 8n), B.Live{leak_21_plant(), leak_21_at32()}))):
  S.onward(8n, 8n, B.Live{leak_21_plant(), leak_21_at32()}, B.Live{leak_21_plant(), leak_21_at40()}, leak_21_from32(), leak_21_end40())

def leak_21_from24() -> {C.run(~B.Live, ~B.step, 8n, B.Live{leak_21_plant(), leak_21_at24()}) == B.Live{leak_21_plant(), leak_21_at32()} : B.Live}:
  {==}

def leak_21_end24() -> M.Yes(S.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, 8n)), B.Live{leak_21_plant(), leak_21_at24()}))):
  S.onward(8n, Nat.add(8n, 8n), B.Live{leak_21_plant(), leak_21_at24()}, B.Live{leak_21_plant(), leak_21_at32()}, leak_21_from24(), leak_21_end32())

def leak_21_from16() -> {C.run(~B.Live, ~B.step, 8n, B.Live{leak_21_plant(), leak_21_at16()}) == B.Live{leak_21_plant(), leak_21_at24()} : B.Live}:
  {==}

def leak_21_end16() -> M.Yes(S.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, 8n))), B.Live{leak_21_plant(), leak_21_at16()}))):
  S.onward(8n, Nat.add(8n, Nat.add(8n, 8n)), B.Live{leak_21_plant(), leak_21_at16()}, B.Live{leak_21_plant(), leak_21_at24()}, leak_21_from16(), leak_21_end24())

def leak_21_from8() -> {C.run(~B.Live, ~B.step, 8n, B.Live{leak_21_plant(), leak_21_at8()}) == B.Live{leak_21_plant(), leak_21_at16()} : B.Live}:
  {==}

def leak_21_end8() -> M.Yes(S.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 8n)))), B.Live{leak_21_plant(), leak_21_at8()}))):
  S.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 8n))), B.Live{leak_21_plant(), leak_21_at8()}, B.Live{leak_21_plant(), leak_21_at16()}, leak_21_from8(), leak_21_end16())

def leak_21_from0() -> {C.run(~B.Live, ~B.step, 8n, B.Live{leak_21_plant(), leak_21_at0()}) == B.Live{leak_21_plant(), leak_21_at8()} : B.Live}:
  {==}

def leak_21_end0() -> M.Yes(S.faulted(C.run(~B.Live, ~B.step, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 8n))))), B.Live{leak_21_plant(), leak_21_at0()}))):
  S.onward(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 8n)))), B.Live{leak_21_plant(), leak_21_at0()}, B.Live{leak_21_plant(), leak_21_at8()}, leak_21_from0(), leak_21_end8())

def leak_21_fails(+q: R.Request, +n: Nat, +a: R.Rate, +b: R.Rate, +want: H.Wanted(q), w: L.works(q, leak_21(a, b), n)) -> Empty:
  S.leak_fails(q, leak_21(a, b), n, want, sink_first(), Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 8n))))), S.leaks_from(leak_21(a, b), sink_first(), Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, Nat.add(8n, 8n))))), leak_21_full(), B.Live{leak_21_plant(), leak_21_at0()}, leak_21_filled(a, b), leak_21_begun(), leak_21_end0()), w)
