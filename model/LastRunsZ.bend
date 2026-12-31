import Base
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./LastBlank.bend as Blank
import ./LastBlankN.bend as BlankN
import ./LastCanon.bend as Canon
import ./LastOpen.bend as Open
import ./LastOpenT.bend as OpenT
import ./LastQuick.bend as Quick
import ./LastTurn.bend as Turn
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# Runs of prints with one coal and one sand inlet at full supply, each up to a leak. Written by explore/rest/orders/runs_gen.py.
# f0k16a_01_leaks is about line 16 of explore/rest/orders/cases.txt in frame 0 (frames.py), in the first of the tile orders chosen for it, when its
# gates and sorters start with the bits 0 and 1. The law with f3 is about the same print after a quarter turn and rests on the same run (f1 and
# f2 likewise). Open are the box, what a tile stores without using it, and the power of the blocks that need none.

# ==== f0k16a: F0 K16 10 B End-GateUnder-Inert-GateOver-Link-Hub ====

def f0k16a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, True{}, True{}, B.bool_at(o, 3n), True{}, B.bool_at(o, 5n), True{}, B.bool_at(o, 7n), True{}, B.bool_at(o, 9n), B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k16a_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Fixed{}, B.Span{True{}, True{}, Some{B.Way{8n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{0n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{9n, Game.North{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{2n}, Some{12n}, Some{6n}, Some{8n}}}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Gate{B.Over{}, None{}, B.Four{Some{9n}, Some{10n}, Some{1n}, Some{3n}}}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{2n, Game.East{}}, B.Way{5n, Game.North{}}, B.Way{6n, Game.West{}}]}, B.Hub{[B.Way{0n, Game.East{}}, B.Way{4n, Game.South{}}, B.Way{7n, Game.West{}}, B.Way{11n, Game.North{}}]}, B.Track{43003360, False{}, Game.South{}, Some{7n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{9n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}]}

def f0k16a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 9n, 0n, e0), Open.tile(B.Smelter{}, 5n, 0n, e1), Open.tile(B.Smelter{}, 3n, 0n, e2), Open.tile(B.Node{}, 7n, 0n, e3), Open.phase(8n, 0n, Some{Game.Link{2n, 0n}}, e4), Open.tile(B.Underflow{}, 2n, 1n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Overflow{}, 7n, 1n, e7), Open.phase(2n, 0n, None{}, e8), Open.tile(B.Router{}, 8n, 1n, e9)]}, [P.Inlet{7n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 1n, Game.North{}}], [Game.Link{7n, 0n}]}

def f0k16a_start(+c5: B.Cell, +c7: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, c7, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k16a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k16a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k16a_plant(), f0k16a_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), Blank.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f3k16a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 0n, e0), Open.tile(B.Smelter{}, 0n, 4n, e1), Open.tile(B.Smelter{}, 0n, 6n, e2), Open.tile(B.Node{}, 0n, 3n, e3), Open.phase(0n, 2n, Some{Game.Link{0n, 8n}}, e4), Open.tile(B.Underflow{}, 1n, 8n, e5), Open.tile(B.Smelter{}, 0n, 9n, e6), Open.tile(B.Overflow{}, 1n, 3n, e7), Open.phase(0n, 8n, None{}, e8), Open.tile(B.Router{}, 1n, 2n, e9)]}, [P.Inlet{1n, 3n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 8n, Game.East{}}], [Game.Link{0n, 3n}]}

def f3k16a_start(+c5: B.Cell, +c7: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, c7, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k16a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k16a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k16a_plant()), f3k16a_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), BlankN.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f0k16a_flat() -> M.Yes(Turn.flat_plant(f0k16a_plant())):
  {==}

# ---- f0k16a_00: a leak after 397 ticks. e5 at 2, 1 starts with False{}, e7 at 7, 1 starts with False{} ----

def f0k16a_00_at0() -> B.State:
  f0k16a_start(Open.turned(False{}), Open.turned(False{}))

def f0k16a_00_at60() -> B.State:
  B.State{[B.Smelt{3n, 2n, 0n, 14, 0n}, B.Smelt{2n, 5n, 0n, 22, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 1n, 2n, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 365394368, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 15n], [0n, 60n], 0n, True{}, False{}}

def f0k16a_00_at120() -> B.State:
  B.State{[B.Smelt{5n, 1n, 0n, 0, 1n}, B.Smelt{3n, 9n, 1n, 2, 3n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{4n, 0n, 0n, 0, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 5n, 2n, 2n, 2n}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Three{M.Coal{}, 516040320, M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 526133664, M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [60n, 60n], 0n, True{}, False{}}

def f0k16a_00_at180() -> B.State:
  B.State{[B.Smelt{8n, 3n, 0n, 12, 1n}, B.Smelt{6n, 10n, 0n, 22, 3n}, B.Smelt{1n, 2n, 0n, 29, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{7n, 2n, 0n, 11, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 1n, 1n, 2n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 322391008, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 263066736, M.Silicon{}, 37580964}, 37580964, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [120n, 120n], 0n, True{}, False{}}

def f0k16a_00_at240() -> B.State:
  B.State{[B.Smelt{10n, 5n, 0n, 32, 1n}, B.Smelt{7n, 8n, 1n, 2, 3n}, B.Smelt{1n, 1n, 0n, 0, 2n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{9n, 3n, 0n, 31, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 2n, 1n, 2n, 2n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Silicon{}, 488552672, M.Silicon{}, 263066736}, 263066736, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [180n, 180n], 0n, True{}, False{}}

def f0k16a_00_at300() -> B.State:
  B.State{[B.Smelt{10n, 4n, 0n, 12, 1n}, B.Smelt{10n, 10n, 0n, 22, 3n}, B.Smelt{2n, 1n, 0n, 0, 2n}, B.Still{}, B.Stock{0n, 1n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{10n, 3n, 1n, 7, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 2n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 344026880, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Three{M.Silicon{}, 526133664, M.Silicon{}, 300647712, M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [120n, 240n], 0n, True{}, False{}}

def f0k16a_00_at360() -> B.State:
  B.State{[B.Smelt{10n, 7n, 0n, 32, 1n}, B.Smelt{9n, 8n, 1n, 2, 3n}, B.Smelt{10n, 2n, 0n, 21, 2n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 5n, 0n, 27, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 2n, 2n, 2n, 2n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [60n, 240n], 0n, True{}, False{}}

def f0k16a_00_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 37n, B.Live{f0k16a_plant(), f0k16a_00_at360()}))):
  {==}

def f0k16a_00_stage300() -> {C.run(~B.Live, ~Quick.step, 60n, B.Live{f0k16a_plant(), f0k16a_00_at300()}) == B.Live{f0k16a_plant(), f0k16a_00_at360()} : B.Live}:
  {==}

def f0k16a_00_from300() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(60n, 37n), B.Live{f0k16a_plant(), f0k16a_00_at300()}))):
  Open.onward(60n, 37n, B.Live{f0k16a_plant(), f0k16a_00_at300()}, B.Live{f0k16a_plant(), f0k16a_00_at360()}, f0k16a_00_stage300(), f0k16a_00_from360())

def f0k16a_00_stage240() -> {C.run(~B.Live, ~Quick.step, 60n, B.Live{f0k16a_plant(), f0k16a_00_at240()}) == B.Live{f0k16a_plant(), f0k16a_00_at300()} : B.Live}:
  {==}

def f0k16a_00_from240() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(60n, Nat.add(60n, 37n)), B.Live{f0k16a_plant(), f0k16a_00_at240()}))):
  Open.onward(60n, Nat.add(60n, 37n), B.Live{f0k16a_plant(), f0k16a_00_at240()}, B.Live{f0k16a_plant(), f0k16a_00_at300()}, f0k16a_00_stage240(), f0k16a_00_from300())

def f0k16a_00_stage180() -> {C.run(~B.Live, ~Quick.step, 60n, B.Live{f0k16a_plant(), f0k16a_00_at180()}) == B.Live{f0k16a_plant(), f0k16a_00_at240()} : B.Live}:
  {==}

def f0k16a_00_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(60n, Nat.add(60n, Nat.add(60n, 37n))), B.Live{f0k16a_plant(), f0k16a_00_at180()}))):
  Open.onward(60n, Nat.add(60n, Nat.add(60n, 37n)), B.Live{f0k16a_plant(), f0k16a_00_at180()}, B.Live{f0k16a_plant(), f0k16a_00_at240()}, f0k16a_00_stage180(), f0k16a_00_from240())

def f0k16a_00_stage120() -> {C.run(~B.Live, ~Quick.step, 60n, B.Live{f0k16a_plant(), f0k16a_00_at120()}) == B.Live{f0k16a_plant(), f0k16a_00_at180()} : B.Live}:
  {==}

def f0k16a_00_from120() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 37n)))), B.Live{f0k16a_plant(), f0k16a_00_at120()}))):
  Open.onward(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 37n))), B.Live{f0k16a_plant(), f0k16a_00_at120()}, B.Live{f0k16a_plant(), f0k16a_00_at180()}, f0k16a_00_stage120(), f0k16a_00_from180())

def f0k16a_00_stage60() -> {C.run(~B.Live, ~Quick.step, 60n, B.Live{f0k16a_plant(), f0k16a_00_at60()}) == B.Live{f0k16a_plant(), f0k16a_00_at120()} : B.Live}:
  {==}

def f0k16a_00_from60() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 37n))))), B.Live{f0k16a_plant(), f0k16a_00_at60()}))):
  Open.onward(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 37n)))), B.Live{f0k16a_plant(), f0k16a_00_at60()}, B.Live{f0k16a_plant(), f0k16a_00_at120()}, f0k16a_00_stage60(), f0k16a_00_from120())

def f0k16a_00_stage0() -> {C.run(~B.Live, ~Quick.step, 60n, B.Live{f0k16a_plant(), f0k16a_00_at0()}) == B.Live{f0k16a_plant(), f0k16a_00_at60()} : B.Live}:
  {==}

def f0k16a_00_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 37n)))))), B.Live{f0k16a_plant(), f0k16a_00_at0()}))):
  Open.onward(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 37n))))), B.Live{f0k16a_plant(), f0k16a_00_at0()}, B.Live{f0k16a_plant(), f0k16a_00_at60()}, f0k16a_00_stage0(), f0k16a_00_from60())

def f0k16a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k16a_plant(), f0k16a_00_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f0k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k16a_plant(), f0k16a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f0k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k16a_plant(), f0k16a_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f0k16a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k16a_00_leaks:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h5: {Open.half(Open.rot(e5)) == False{} : Bool}
  for +h7: {Open.half(Open.rot(e7)) == False{} : Bool}
  for +lit: {Canon.lights(B.site(f0k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k16a_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 37n)))))), B.init(B.Job{f0k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f0k16a_00_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7, lit):
  Open.open_leaks(f0k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 37n)))))), B.Live{f0k16a_plant(), f0k16a_00_at0()}, {==}, lit, f0k16a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k16a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f0k16a_00_from0())

def f3k16a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k16a_plant(), f0k16a_00_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f3k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k16a_plant()), f3k16a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f3k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k16a_plant()), f3k16a_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f3k16a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k16a_00_leaks:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}
  for +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}
  for +lit: {Canon.lights(B.site(f3k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k16a_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 37n)))))), B.init(B.Job{f3k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f3k16a_00_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7, lit):
  OpenT.turned_leaks(f3k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 37n)))))), B.Live{f0k16a_plant(), f0k16a_00_at0()}, {==}, lit, f3k16a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k16a_flat(), f3k16a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f0k16a_00_from0())

# ==== f0k16b: F0 K16 10 B End-GateUnder-Inert-GateOver-Link-Hub ====

def f0k16b_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, True{}, B.bool_at(o, 4n), True{}, True{}, True{}, B.bool_at(o, 8n), B.bool_at(o, 9n), B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k16b_plant() -> B.Plant:
  B.Plant{[B.Gate{B.Over{}, None{}, B.Four{Some{4n}, Some{10n}, Some{6n}, Some{9n}}}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{5n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{7n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Hub{[B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{5n, Game.South{}}, B.Way{11n, Game.North{}}]}, B.Span{True{}, True{}, Some{B.Way{7n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{2n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{2n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{8n, Game.North{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{2n}, Some{12n}, Some{3n}, Some{7n}}}, B.Fixed{}, B.Track{43003360, False{}, Game.South{}, Some{0n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{4n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}]}

def f0k16b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Overflow{}, 7n, 1n, e0), Open.tile(B.Smelter{}, 9n, 0n, e1), Open.tile(B.Smelter{}, 3n, 0n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.tile(B.Router{}, 8n, 1n, e4), Open.phase(8n, 0n, Some{Game.Link{2n, 0n}}, e5), Open.tile(B.Smelter{}, 5n, 0n, e6), Open.phase(2n, 0n, None{}, e7), Open.tile(B.Underflow{}, 2n, 1n, e8), Open.tile(B.Node{}, 7n, 0n, e9)]}, [P.Inlet{7n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 1n, Game.North{}}], [Game.Link{7n, 0n}]}

def f0k16b_start(+c0: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c8, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k16b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k16b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k16b_plant(), f0k16b_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f3k16b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Overflow{}, 1n, 3n, e0), Open.tile(B.Smelter{}, 0n, 0n, e1), Open.tile(B.Smelter{}, 0n, 6n, e2), Open.tile(B.Smelter{}, 0n, 9n, e3), Open.tile(B.Router{}, 1n, 2n, e4), Open.phase(0n, 2n, Some{Game.Link{0n, 8n}}, e5), Open.tile(B.Smelter{}, 0n, 4n, e6), Open.phase(0n, 8n, None{}, e7), Open.tile(B.Underflow{}, 1n, 8n, e8), Open.tile(B.Node{}, 0n, 3n, e9)]}, [P.Inlet{1n, 3n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 8n, Game.East{}}], [Game.Link{0n, 3n}]}

def f3k16b_start(+c0: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c8, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k16b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k16b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k16b_plant()), f3k16b_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f0k16b_flat() -> M.Yes(Turn.flat_plant(f0k16b_plant())):
  {==}

# ---- f0k16b_01: a leak after 395 ticks. e0 at 7, 1 starts with True{}, e8 at 2, 1 starts with False{} ----

def f0k16b_01_at0() -> B.State:
  f0k16b_start(Open.turned(True{}), Open.turned(False{}))

def f0k16b_01_at60() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 3n, 1n, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{3n, 6n, 0n, 35, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Still{}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 365125920, M.Coal{}, 150377552}, 150377552, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 15n], [0n, 60n], 0n, True{}, False{}}

def f0k16b_01_at120() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 1n, 0n, 0, 1n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{3n, 1n, 0n, 0, 2n}, B.Held{None{}, 0n, False{}, 0n, 3n, 3n, 3n}, B.Stock{0n, 0n, 1n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{4n, 9n, 0n, 15, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Silicon{}, 338228704, M.Silicon{}, 37580964}, 37580964, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [0n, 60n], 0n, True{}, False{}}

def f0k16b_01_at180() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{7n, 3n, 0n, 10, 2n}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Smelt{5n, 1n, 1n, 0, 2n}, B.Held{Some{M.Coal{}}, 11n, False{}, 6n, 2n, 3n, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{6n, 10n, 0n, 35, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.One{M.Silicon{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [60n, 120n], 0n, True{}, False{}}

def f0k16b_01_at240() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 4n, 0n, 30, 2n}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Smelt{5n, 3n, 0n, 17, 2n}, B.Held{None{}, 0n, False{}, 0n, 3n, 3n, 3n}, B.Stock{0n, 1n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{8n, 10n, 0n, 15, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 365394368, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 338228704, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [60n, 180n], 0n, True{}, False{}}

def f0k16b_01_at300() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 5n, 0n, 10, 1n}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Smelt{8n, 5n, 0n, 37, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 3n, 3n}, B.Stock{0n, 1n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{10n, 10n, 0n, 35, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Silicon{}, 488552672, M.Silicon{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [120n, 240n], 0n, True{}, False{}}

def f0k16b_01_at360() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 7n, 0n, 30, 2n}, B.Smelt{9n, 2n, 0n, 15, 0n}, B.Smelt{10n, 4n, 0n, 17, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 3n, 3n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{10n, 10n, 0n, 15, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 365394368, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 338228704, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [60n, 240n], 0n, True{}, False{}}

def f0k16b_01_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 35n, B.Live{f0k16b_plant(), f0k16b_01_at360()}))):
  {==}

def f0k16b_01_stage300() -> {C.run(~B.Live, ~Quick.step, 60n, B.Live{f0k16b_plant(), f0k16b_01_at300()}) == B.Live{f0k16b_plant(), f0k16b_01_at360()} : B.Live}:
  {==}

def f0k16b_01_from300() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(60n, 35n), B.Live{f0k16b_plant(), f0k16b_01_at300()}))):
  Open.onward(60n, 35n, B.Live{f0k16b_plant(), f0k16b_01_at300()}, B.Live{f0k16b_plant(), f0k16b_01_at360()}, f0k16b_01_stage300(), f0k16b_01_from360())

def f0k16b_01_stage240() -> {C.run(~B.Live, ~Quick.step, 60n, B.Live{f0k16b_plant(), f0k16b_01_at240()}) == B.Live{f0k16b_plant(), f0k16b_01_at300()} : B.Live}:
  {==}

def f0k16b_01_from240() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(60n, Nat.add(60n, 35n)), B.Live{f0k16b_plant(), f0k16b_01_at240()}))):
  Open.onward(60n, Nat.add(60n, 35n), B.Live{f0k16b_plant(), f0k16b_01_at240()}, B.Live{f0k16b_plant(), f0k16b_01_at300()}, f0k16b_01_stage240(), f0k16b_01_from300())

def f0k16b_01_stage180() -> {C.run(~B.Live, ~Quick.step, 60n, B.Live{f0k16b_plant(), f0k16b_01_at180()}) == B.Live{f0k16b_plant(), f0k16b_01_at240()} : B.Live}:
  {==}

def f0k16b_01_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(60n, Nat.add(60n, Nat.add(60n, 35n))), B.Live{f0k16b_plant(), f0k16b_01_at180()}))):
  Open.onward(60n, Nat.add(60n, Nat.add(60n, 35n)), B.Live{f0k16b_plant(), f0k16b_01_at180()}, B.Live{f0k16b_plant(), f0k16b_01_at240()}, f0k16b_01_stage180(), f0k16b_01_from240())

def f0k16b_01_stage120() -> {C.run(~B.Live, ~Quick.step, 60n, B.Live{f0k16b_plant(), f0k16b_01_at120()}) == B.Live{f0k16b_plant(), f0k16b_01_at180()} : B.Live}:
  {==}

def f0k16b_01_from120() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 35n)))), B.Live{f0k16b_plant(), f0k16b_01_at120()}))):
  Open.onward(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 35n))), B.Live{f0k16b_plant(), f0k16b_01_at120()}, B.Live{f0k16b_plant(), f0k16b_01_at180()}, f0k16b_01_stage120(), f0k16b_01_from180())

def f0k16b_01_stage60() -> {C.run(~B.Live, ~Quick.step, 60n, B.Live{f0k16b_plant(), f0k16b_01_at60()}) == B.Live{f0k16b_plant(), f0k16b_01_at120()} : B.Live}:
  {==}

def f0k16b_01_from60() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 35n))))), B.Live{f0k16b_plant(), f0k16b_01_at60()}))):
  Open.onward(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 35n)))), B.Live{f0k16b_plant(), f0k16b_01_at60()}, B.Live{f0k16b_plant(), f0k16b_01_at120()}, f0k16b_01_stage60(), f0k16b_01_from120())

def f0k16b_01_stage0() -> {C.run(~B.Live, ~Quick.step, 60n, B.Live{f0k16b_plant(), f0k16b_01_at0()}) == B.Live{f0k16b_plant(), f0k16b_01_at60()} : B.Live}:
  {==}

def f0k16b_01_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 35n)))))), B.Live{f0k16b_plant(), f0k16b_01_at0()}))):
  Open.onward(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 35n))))), B.Live{f0k16b_plant(), f0k16b_01_at0()}, B.Live{f0k16b_plant(), f0k16b_01_at60()}, f0k16b_01_stage0(), f0k16b_01_from60())

def f0k16b_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k16b_plant(), f0k16b_01_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f0k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k16b_plant(), f0k16b_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f0k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k16b_plant(), f0k16b_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f0k16b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k16b_01_leaks:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h0: {Open.half(Open.rot(e0)) == True{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == False{} : Bool}
  for +lit: {Canon.lights(B.site(f0k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k16b_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 35n)))))), B.init(B.Job{f0k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f0k16b_01_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8, lit):
  Open.open_leaks(f0k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 35n)))))), B.Live{f0k16b_plant(), f0k16b_01_at0()}, {==}, lit, f0k16b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k16b_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k16b_01_from0())

def f3k16b_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k16b_plant(), f0k16b_01_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f3k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k16b_plant()), f3k16b_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f3k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k16b_plant()), f3k16b_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f3k16b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k16b_01_leaks:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}
  for +lit: {Canon.lights(B.site(f3k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k16b_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 35n)))))), B.init(B.Job{f3k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f3k16b_01_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8, lit):
  OpenT.turned_leaks(f3k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 35n)))))), B.Live{f0k16b_plant(), f0k16b_01_at0()}, {==}, lit, f3k16b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k16b_flat(), f3k16b_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k16b_01_from0())

# ---- f0k16a_10: a leak after 397 ticks. e5 at 2, 1 starts with True{}, e7 at 7, 1 starts with False{} ----

def f0k16a_10_at0() -> B.State:
  f0k16a_start(Open.turned(True{}), Open.turned(False{}))

def f0k16a_10_at60() -> B.State:
  B.State{[B.Smelt{3n, 2n, 0n, 14, 0n}, B.Smelt{2n, 5n, 0n, 22, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 1n, 2n, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 365394368, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 15n], [0n, 60n], 0n, True{}, False{}}

def f0k16a_10_at120() -> B.State:
  B.State{[B.Smelt{5n, 1n, 0n, 0, 1n}, B.Smelt{3n, 9n, 1n, 2, 3n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{4n, 0n, 0n, 0, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 5n, 2n, 2n, 2n}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Three{M.Coal{}, 516040320, M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 526133664, M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [60n, 60n], 0n, True{}, False{}}

def f0k16a_10_at180() -> B.State:
  B.State{[B.Smelt{8n, 3n, 0n, 12, 1n}, B.Smelt{6n, 10n, 0n, 22, 3n}, B.Smelt{1n, 2n, 0n, 29, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{7n, 2n, 0n, 11, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 1n, 1n, 2n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 322391008, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 263066736, M.Silicon{}, 37580964}, 37580964, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [120n, 120n], 0n, True{}, False{}}

def f0k16a_10_at240() -> B.State:
  B.State{[B.Smelt{10n, 5n, 0n, 32, 1n}, B.Smelt{7n, 8n, 1n, 2, 3n}, B.Smelt{1n, 1n, 0n, 0, 2n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{9n, 3n, 0n, 31, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 2n, 1n, 2n, 2n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Silicon{}, 488552672, M.Silicon{}, 263066736}, 263066736, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [180n, 180n], 0n, True{}, False{}}

def f0k16a_10_at300() -> B.State:
  B.State{[B.Smelt{10n, 4n, 0n, 12, 1n}, B.Smelt{10n, 10n, 0n, 22, 3n}, B.Smelt{2n, 1n, 0n, 0, 2n}, B.Still{}, B.Stock{0n, 1n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{10n, 3n, 1n, 7, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 2n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 344026880, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Three{M.Silicon{}, 526133664, M.Silicon{}, 300647712, M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [120n, 240n], 0n, True{}, False{}}

def f0k16a_10_at360() -> B.State:
  B.State{[B.Smelt{10n, 7n, 0n, 32, 1n}, B.Smelt{9n, 8n, 1n, 2, 3n}, B.Smelt{10n, 2n, 0n, 21, 2n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 5n, 0n, 27, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 2n, 2n, 2n, 2n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [60n, 240n], 0n, True{}, False{}}

def f0k16a_10_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 37n, B.Live{f0k16a_plant(), f0k16a_10_at360()}))):
  {==}

def f0k16a_10_stage300() -> {C.run(~B.Live, ~Quick.step, 60n, B.Live{f0k16a_plant(), f0k16a_10_at300()}) == B.Live{f0k16a_plant(), f0k16a_10_at360()} : B.Live}:
  {==}

def f0k16a_10_from300() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(60n, 37n), B.Live{f0k16a_plant(), f0k16a_10_at300()}))):
  Open.onward(60n, 37n, B.Live{f0k16a_plant(), f0k16a_10_at300()}, B.Live{f0k16a_plant(), f0k16a_10_at360()}, f0k16a_10_stage300(), f0k16a_10_from360())

def f0k16a_10_stage240() -> {C.run(~B.Live, ~Quick.step, 60n, B.Live{f0k16a_plant(), f0k16a_10_at240()}) == B.Live{f0k16a_plant(), f0k16a_10_at300()} : B.Live}:
  {==}

def f0k16a_10_from240() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(60n, Nat.add(60n, 37n)), B.Live{f0k16a_plant(), f0k16a_10_at240()}))):
  Open.onward(60n, Nat.add(60n, 37n), B.Live{f0k16a_plant(), f0k16a_10_at240()}, B.Live{f0k16a_plant(), f0k16a_10_at300()}, f0k16a_10_stage240(), f0k16a_10_from300())

def f0k16a_10_stage180() -> {C.run(~B.Live, ~Quick.step, 60n, B.Live{f0k16a_plant(), f0k16a_10_at180()}) == B.Live{f0k16a_plant(), f0k16a_10_at240()} : B.Live}:
  {==}

def f0k16a_10_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(60n, Nat.add(60n, Nat.add(60n, 37n))), B.Live{f0k16a_plant(), f0k16a_10_at180()}))):
  Open.onward(60n, Nat.add(60n, Nat.add(60n, 37n)), B.Live{f0k16a_plant(), f0k16a_10_at180()}, B.Live{f0k16a_plant(), f0k16a_10_at240()}, f0k16a_10_stage180(), f0k16a_10_from240())

def f0k16a_10_stage120() -> {C.run(~B.Live, ~Quick.step, 60n, B.Live{f0k16a_plant(), f0k16a_10_at120()}) == B.Live{f0k16a_plant(), f0k16a_10_at180()} : B.Live}:
  {==}

def f0k16a_10_from120() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 37n)))), B.Live{f0k16a_plant(), f0k16a_10_at120()}))):
  Open.onward(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 37n))), B.Live{f0k16a_plant(), f0k16a_10_at120()}, B.Live{f0k16a_plant(), f0k16a_10_at180()}, f0k16a_10_stage120(), f0k16a_10_from180())

def f0k16a_10_stage60() -> {C.run(~B.Live, ~Quick.step, 60n, B.Live{f0k16a_plant(), f0k16a_10_at60()}) == B.Live{f0k16a_plant(), f0k16a_10_at120()} : B.Live}:
  {==}

def f0k16a_10_from60() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 37n))))), B.Live{f0k16a_plant(), f0k16a_10_at60()}))):
  Open.onward(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 37n)))), B.Live{f0k16a_plant(), f0k16a_10_at60()}, B.Live{f0k16a_plant(), f0k16a_10_at120()}, f0k16a_10_stage60(), f0k16a_10_from120())

def f0k16a_10_stage0() -> {C.run(~B.Live, ~Quick.step, 60n, B.Live{f0k16a_plant(), f0k16a_10_at0()}) == B.Live{f0k16a_plant(), f0k16a_10_at60()} : B.Live}:
  {==}

def f0k16a_10_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 37n)))))), B.Live{f0k16a_plant(), f0k16a_10_at0()}))):
  Open.onward(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 37n))))), B.Live{f0k16a_plant(), f0k16a_10_at0()}, B.Live{f0k16a_plant(), f0k16a_10_at60()}, f0k16a_10_stage0(), f0k16a_10_from60())

def f0k16a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k16a_plant(), f0k16a_10_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k16a_plant(), f0k16a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f0k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k16a_plant(), f0k16a_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f0k16a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k16a_10_leaks:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h5: {Open.half(Open.rot(e5)) == True{} : Bool}
  for +h7: {Open.half(Open.rot(e7)) == False{} : Bool}
  for +lit: {Canon.lights(B.site(f0k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k16a_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 37n)))))), B.init(B.Job{f0k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f0k16a_10_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7, lit):
  Open.open_leaks(f0k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 37n)))))), B.Live{f0k16a_plant(), f0k16a_10_at0()}, {==}, lit, f0k16a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k16a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f0k16a_10_from0())

def f3k16a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k16a_plant(), f0k16a_10_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k16a_plant()), f3k16a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f3k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k16a_plant()), f3k16a_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f3k16a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k16a_10_leaks:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}
  for +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}
  for +lit: {Canon.lights(B.site(f3k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k16a_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 37n)))))), B.init(B.Job{f3k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f3k16a_10_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7, lit):
  OpenT.turned_leaks(f3k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 37n)))))), B.Live{f0k16a_plant(), f0k16a_10_at0()}, {==}, lit, f3k16a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k16a_flat(), f3k16a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f0k16a_10_from0())

# ---- f0k16b_11: a leak after 395 ticks. e0 at 7, 1 starts with True{}, e8 at 2, 1 starts with True{} ----

def f0k16b_11_at0() -> B.State:
  f0k16b_start(Open.turned(True{}), Open.turned(True{}))

def f0k16b_11_at60() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 3n, 1n, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{3n, 6n, 0n, 35, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Still{}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 365125920, M.Coal{}, 150377552}, 150377552, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 15n], [0n, 60n], 0n, True{}, False{}}

def f0k16b_11_at120() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 1n, 0n, 0, 1n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{3n, 1n, 0n, 0, 2n}, B.Held{None{}, 0n, False{}, 0n, 3n, 3n, 3n}, B.Stock{0n, 0n, 1n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{4n, 9n, 0n, 15, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Still{}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Silicon{}, 338228704, M.Silicon{}, 37580964}, 37580964, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [0n, 60n], 0n, True{}, False{}}

def f0k16b_11_at180() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{7n, 3n, 0n, 10, 2n}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Smelt{5n, 1n, 1n, 0, 2n}, B.Held{Some{M.Coal{}}, 11n, False{}, 6n, 2n, 3n, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{6n, 10n, 0n, 35, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.One{M.Silicon{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [60n, 120n], 0n, True{}, False{}}

def f0k16b_11_at240() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 4n, 0n, 30, 2n}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Smelt{5n, 3n, 0n, 17, 2n}, B.Held{None{}, 0n, False{}, 0n, 3n, 3n, 3n}, B.Stock{0n, 1n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{8n, 10n, 0n, 15, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Still{}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 365394368, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 338228704, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [60n, 180n], 0n, True{}, False{}}

def f0k16b_11_at300() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 5n, 0n, 10, 1n}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Smelt{8n, 5n, 0n, 37, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 3n, 3n}, B.Stock{0n, 1n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{10n, 10n, 0n, 35, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Silicon{}, 488552672, M.Silicon{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [120n, 240n], 0n, True{}, False{}}

def f0k16b_11_at360() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 7n, 0n, 30, 2n}, B.Smelt{9n, 2n, 0n, 15, 0n}, B.Smelt{10n, 4n, 0n, 17, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 3n, 3n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{10n, 10n, 0n, 15, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 365394368, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 338228704, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [60n, 240n], 0n, True{}, False{}}

def f0k16b_11_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 35n, B.Live{f0k16b_plant(), f0k16b_11_at360()}))):
  {==}

def f0k16b_11_stage300() -> {C.run(~B.Live, ~Quick.step, 60n, B.Live{f0k16b_plant(), f0k16b_11_at300()}) == B.Live{f0k16b_plant(), f0k16b_11_at360()} : B.Live}:
  {==}

def f0k16b_11_from300() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(60n, 35n), B.Live{f0k16b_plant(), f0k16b_11_at300()}))):
  Open.onward(60n, 35n, B.Live{f0k16b_plant(), f0k16b_11_at300()}, B.Live{f0k16b_plant(), f0k16b_11_at360()}, f0k16b_11_stage300(), f0k16b_11_from360())

def f0k16b_11_stage240() -> {C.run(~B.Live, ~Quick.step, 60n, B.Live{f0k16b_plant(), f0k16b_11_at240()}) == B.Live{f0k16b_plant(), f0k16b_11_at300()} : B.Live}:
  {==}

def f0k16b_11_from240() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(60n, Nat.add(60n, 35n)), B.Live{f0k16b_plant(), f0k16b_11_at240()}))):
  Open.onward(60n, Nat.add(60n, 35n), B.Live{f0k16b_plant(), f0k16b_11_at240()}, B.Live{f0k16b_plant(), f0k16b_11_at300()}, f0k16b_11_stage240(), f0k16b_11_from300())

def f0k16b_11_stage180() -> {C.run(~B.Live, ~Quick.step, 60n, B.Live{f0k16b_plant(), f0k16b_11_at180()}) == B.Live{f0k16b_plant(), f0k16b_11_at240()} : B.Live}:
  {==}

def f0k16b_11_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(60n, Nat.add(60n, Nat.add(60n, 35n))), B.Live{f0k16b_plant(), f0k16b_11_at180()}))):
  Open.onward(60n, Nat.add(60n, Nat.add(60n, 35n)), B.Live{f0k16b_plant(), f0k16b_11_at180()}, B.Live{f0k16b_plant(), f0k16b_11_at240()}, f0k16b_11_stage180(), f0k16b_11_from240())

def f0k16b_11_stage120() -> {C.run(~B.Live, ~Quick.step, 60n, B.Live{f0k16b_plant(), f0k16b_11_at120()}) == B.Live{f0k16b_plant(), f0k16b_11_at180()} : B.Live}:
  {==}

def f0k16b_11_from120() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 35n)))), B.Live{f0k16b_plant(), f0k16b_11_at120()}))):
  Open.onward(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 35n))), B.Live{f0k16b_plant(), f0k16b_11_at120()}, B.Live{f0k16b_plant(), f0k16b_11_at180()}, f0k16b_11_stage120(), f0k16b_11_from180())

def f0k16b_11_stage60() -> {C.run(~B.Live, ~Quick.step, 60n, B.Live{f0k16b_plant(), f0k16b_11_at60()}) == B.Live{f0k16b_plant(), f0k16b_11_at120()} : B.Live}:
  {==}

def f0k16b_11_from60() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 35n))))), B.Live{f0k16b_plant(), f0k16b_11_at60()}))):
  Open.onward(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 35n)))), B.Live{f0k16b_plant(), f0k16b_11_at60()}, B.Live{f0k16b_plant(), f0k16b_11_at120()}, f0k16b_11_stage60(), f0k16b_11_from120())

def f0k16b_11_stage0() -> {C.run(~B.Live, ~Quick.step, 60n, B.Live{f0k16b_plant(), f0k16b_11_at0()}) == B.Live{f0k16b_plant(), f0k16b_11_at60()} : B.Live}:
  {==}

def f0k16b_11_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 35n)))))), B.Live{f0k16b_plant(), f0k16b_11_at0()}))):
  Open.onward(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 35n))))), B.Live{f0k16b_plant(), f0k16b_11_at0()}, B.Live{f0k16b_plant(), f0k16b_11_at60()}, f0k16b_11_stage0(), f0k16b_11_from60())

def f0k16b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k16b_plant(), f0k16b_11_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f0k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k16b_plant(), f0k16b_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f0k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k16b_plant(), f0k16b_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f0k16b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k16b_11_leaks:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h0: {Open.half(Open.rot(e0)) == True{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == True{} : Bool}
  for +lit: {Canon.lights(B.site(f0k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k16b_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 35n)))))), B.init(B.Job{f0k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f0k16b_11_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8, lit):
  Open.open_leaks(f0k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 35n)))))), B.Live{f0k16b_plant(), f0k16b_11_at0()}, {==}, lit, f0k16b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k16b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k16b_11_from0())

def f3k16b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k16b_plant(), f0k16b_11_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f3k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k16b_plant()), f3k16b_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f3k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k16b_plant()), f3k16b_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f3k16b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k16b_11_leaks:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}
  for +lit: {Canon.lights(B.site(f3k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k16b_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 35n)))))), B.init(B.Job{f3k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f3k16b_11_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8, lit):
  OpenT.turned_leaks(f3k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, Nat.add(60n, 35n)))))), B.Live{f0k16b_plant(), f0k16b_11_at0()}, {==}, lit, f3k16b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k16b_flat(), f3k16b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k16b_11_from0())

# ==== f0k100a: F0 K100 52 C GateUnder-End-Inert-Unl-Unl-Link ====

def f0k100a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, True{}, True{}, True{}, B.bool_at(o, 4n), B.bool_at(o, 5n), B.bool_at(o, 6n), True{}, B.bool_at(o, 8n), True{}, True{}, True{}, B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k100a_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{8n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.West{}}, B.Way{7n, Game.West{}}]}, B.Fixed{}, B.Lifter{None{}, 11, 60}, B.Lifter{None{}, 11, 60}, B.Span{True{}, True{}, Some{B.Way{9n, Game.West{}}}, B.Sides{True{}, False{}, True{}, True{}}, [B.Way{0n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{6n, Game.South{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{1n}, Some{9n}, Some{2n}, Some{12n}}}, B.Span{True{}, True{}, None{}, B.Sides{False{}, False{}, True{}, True{}}, [B.Way{1n, Game.East{}}, B.Way{2n, Game.West{}}, B.Way{8n, Game.South{}}]}, B.Span{True{}, True{}, Some{B.Way{9n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.North{}}]}, B.Span{True{}, True{}, Some{B.Way{7n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.North{}}]}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, False{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Coal{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Sand{}, Rate.Rate{30n, 59n}}]}

def f0k100a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 6n, 0n, e0), Open.tile(B.Smelter{}, 3n, 0n, e1), Open.tile(B.Smelter{}, 0n, 0n, e2), Open.tile(B.Smelter{}, 9n, 0n, e3), Open.tile(B.Node{}, 5n, 0n, e4), Open.picks(B.Unloader{}, 5n, 1n, None{}, e5), Open.picks(B.Unloader{}, 8n, 0n, None{}, e6), Open.phase(8n, 1n, Some{Game.Link{2n, 1n}}, e7), Open.tile(B.Underflow{}, 2n, 0n, e8), Open.phase(2n, 1n, None{}, e9)]}, [P.Inlet{2n, 1n, Game.North{}, M.Coal{}, Rate.Rate{30n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{30n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{5n, 0n}]}

def f0k100a_start(+c8: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.East{}, 0n}, B.Partner{1n, Game.West{}, 0n}, B.Partner{4n, Game.South{}, 0n}]}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.West{}, 0n}, B.Partner{3n, Game.East{}, 0n}, B.Partner{7n, Game.North{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k100a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k100a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k100a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k100a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k100a_plant(), f0k100a_start(Blank.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f3k100a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 3n, e0), Open.tile(B.Smelter{}, 0n, 6n, e1), Open.tile(B.Smelter{}, 0n, 9n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.tile(B.Node{}, 0n, 5n, e4), Open.picks(B.Unloader{}, 1n, 5n, None{}, e5), Open.picks(B.Unloader{}, 0n, 2n, None{}, e6), Open.phase(1n, 2n, Some{Game.Link{1n, 8n}}, e7), Open.tile(B.Underflow{}, 0n, 8n, e8), Open.phase(1n, 8n, None{}, e9)]}, [P.Inlet{1n, 8n, Game.East{}, M.Coal{}, Rate.Rate{30n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Sand{}, Rate.Rate{30n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}], [Game.Link{0n, 5n}]}

def f3k100a_start(+c8: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.South{}, 0n}, B.Partner{1n, Game.North{}, 0n}, B.Partner{4n, Game.West{}, 0n}]}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.North{}, 0n}, B.Partner{3n, Game.South{}, 0n}, B.Partner{7n, Game.East{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k100a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k100a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k100a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k100a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k100a_plant()), f3k100a_start(BlankN.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f0k100a_flat() -> M.Yes(Turn.flat_plant(f0k100a_plant())):
  {==}

# ---- f0k100a_0: a leak after 73 ticks. e8 at 2, 0 starts with False{} ----

def f0k100a_0_at0() -> B.State:
  f0k100a_start(Open.turned(False{}))

def f0k100a_0_at60() -> B.State:
  B.State{[B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{10n, 8n, 0n, 26, 0n}, B.Smelt{10n, 10n, 1n, 9, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Lift{53, M.Sand{}, [B.Partner{4n, Game.South{}, 2n}, B.Partner{0n, Game.East{}, 0n}, B.Partner{1n, Game.West{}, 0n}]}, B.Lift{57, M.Coal{}, [B.Partner{7n, Game.North{}, 0n}, B.Partner{3n, Game.East{}, 2n}, B.Partner{0n, Game.West{}, 0n}]}, B.Stock{6n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 6n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Belt{M.Two{M.Coal{}, 300647712, M.Coal{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 15n], [0n, 0n], 0n, True{}, False{}}

def f0k100a_0_from60() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 13n, B.Live{f0k100a_plant(), f0k100a_0_at60()}))):
  {==}

def f0k100a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 60n, B.Live{f0k100a_plant(), f0k100a_0_at0()}) == B.Live{f0k100a_plant(), f0k100a_0_at60()} : B.Live}:
  {==}

def f0k100a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(60n, 13n), B.Live{f0k100a_plant(), f0k100a_0_at0()}))):
  Open.onward(60n, 13n, B.Live{f0k100a_plant(), f0k100a_0_at0()}, B.Live{f0k100a_plant(), f0k100a_0_at60()}, f0k100a_0_stage0(), f0k100a_0_from60())

def f0k100a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k100a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k100a_plant(), f0k100a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f0k100a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k100a_plant(), f0k100a_start(_)} : B.Live}
  f0k100a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k100a_0_leaks:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h8: {Open.half(Open.rot(e8)) == False{} : Bool}
  for +lit: {Canon.lights(B.site(f0k100a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k100a_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(60n, 13n), B.init(B.Job{f0k100a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f0k100a_0_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8, lit):
  Open.open_leaks(f0k100a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(60n, 13n), B.Live{f0k100a_plant(), f0k100a_0_at0()}, {==}, lit, f0k100a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k100a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8), f0k100a_0_from0())

def f3k100a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k100a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k100a_plant(), f0k100a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f3k100a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k100a_plant()), f3k100a_start(_)} : B.Live}
  f3k100a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k100a_0_leaks:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}
  for +lit: {Canon.lights(B.site(f3k100a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k100a_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(60n, 13n), B.init(B.Job{f3k100a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f3k100a_0_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8, lit):
  OpenT.turned_leaks(f3k100a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(60n, 13n), B.Live{f0k100a_plant(), f0k100a_0_at0()}, {==}, lit, f3k100a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k100a_flat(), f3k100a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8), f0k100a_0_from0())

# ==== f0k100b: F0 K100 52 C GateUnder-End-Inert-Unl-Unl-Link ====

def f0k100b_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, True{}, B.bool_at(o, 4n), True{}, True{}, B.bool_at(o, 7n), B.bool_at(o, 8n), True{}, True{}, True{}, B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k100b_plant() -> B.Plant:
  B.Plant{[B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{9n}, Some{6n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}]}, B.Span{True{}, True{}, Some{B.Way{9n, Game.West{}}}, B.Sides{True{}, False{}, True{}, True{}}, [B.Way{1n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{4n, Game.East{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Lifter{None{}, 11, 60}, B.Lifter{None{}, 11, 60}, B.Span{True{}, True{}, None{}, B.Sides{False{}, False{}, True{}, True{}}, [B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{6n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{9n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.North{}}]}, B.Span{True{}, True{}, Some{B.Way{2n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.North{}}]}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, False{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Coal{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Sand{}, Rate.Rate{30n, 59n}}]}

def f0k100b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 2n, 0n, e0), Open.tile(B.Smelter{}, 6n, 0n, e1), Open.phase(8n, 1n, Some{Game.Link{2n, 1n}}, e2), Open.tile(B.Smelter{}, 3n, 0n, e3), Open.tile(B.Node{}, 5n, 0n, e4), Open.tile(B.Smelter{}, 9n, 0n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.picks(B.Unloader{}, 5n, 1n, None{}, e7), Open.picks(B.Unloader{}, 8n, 0n, None{}, e8), Open.phase(2n, 1n, None{}, e9)]}, [P.Inlet{2n, 1n, Game.North{}, M.Coal{}, Rate.Rate{30n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{30n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{5n, 0n}]}

def f0k100b_start(+c0: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.East{}, 0n}, B.Partner{3n, Game.West{}, 0n}, B.Partner{4n, Game.South{}, 0n}]}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.West{}, 0n}, B.Partner{2n, Game.North{}, 0n}, B.Partner{5n, Game.East{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k100b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k100b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k100b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k100b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k100b_plant(), f0k100b_start(Blank.e_Cell(B.flips_of(Open.rot(e0))))} : B.Live}:
  {==}

def f3k100b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 0n, 8n, e0), Open.tile(B.Smelter{}, 0n, 3n, e1), Open.phase(1n, 2n, Some{Game.Link{1n, 8n}}, e2), Open.tile(B.Smelter{}, 0n, 6n, e3), Open.tile(B.Node{}, 0n, 5n, e4), Open.tile(B.Smelter{}, 0n, 0n, e5), Open.tile(B.Smelter{}, 0n, 9n, e6), Open.picks(B.Unloader{}, 1n, 5n, None{}, e7), Open.picks(B.Unloader{}, 0n, 2n, None{}, e8), Open.phase(1n, 8n, None{}, e9)]}, [P.Inlet{1n, 8n, Game.East{}, M.Coal{}, Rate.Rate{30n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Sand{}, Rate.Rate{30n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}], [Game.Link{0n, 5n}]}

def f3k100b_start(+c0: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.South{}, 0n}, B.Partner{3n, Game.North{}, 0n}, B.Partner{4n, Game.West{}, 0n}]}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.North{}, 0n}, B.Partner{2n, Game.East{}, 0n}, B.Partner{5n, Game.South{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k100b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k100b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k100b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k100b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k100b_plant()), f3k100b_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))))} : B.Live}:
  {==}

def f0k100b_flat() -> M.Yes(Turn.flat_plant(f0k100b_plant())):
  {==}

# ---- f0k100b_1: a leak after 74 ticks. e0 at 2, 0 starts with True{} ----

def f0k100b_1_at0() -> B.State:
  f0k100b_start(Open.turned(True{}))

def f0k100b_1_at60() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{9n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{10n, 7n, 0n, 23, 0n}, B.Still{}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{10n, 10n, 1n, 13, 0n}, B.Lift{54, M.Sand{}, [B.Partner{1n, Game.East{}, 0n}, B.Partner{4n, Game.South{}, 2n}, B.Partner{3n, Game.West{}, 0n}]}, B.Lift{54, M.Sand{}, [B.Partner{2n, Game.North{}, 0n}, B.Partner{5n, Game.East{}, 2n}, B.Partner{1n, Game.West{}, 0n}]}, B.Stock{0n, 5n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Belt{M.Two{M.Coal{}, 281857216, M.Coal{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 15n], [0n, 0n], 0n, True{}, False{}}

def f0k100b_1_from60() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 14n, B.Live{f0k100b_plant(), f0k100b_1_at60()}))):
  {==}

def f0k100b_1_stage0() -> {C.run(~B.Live, ~Quick.step, 60n, B.Live{f0k100b_plant(), f0k100b_1_at0()}) == B.Live{f0k100b_plant(), f0k100b_1_at60()} : B.Live}:
  {==}

def f0k100b_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(60n, 14n), B.Live{f0k100b_plant(), f0k100b_1_at0()}))):
  Open.onward(60n, 14n, B.Live{f0k100b_plant(), f0k100b_1_at0()}, B.Live{f0k100b_plant(), f0k100b_1_at60()}, f0k100b_1_stage0(), f0k100b_1_from60())

def f0k100b_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k100b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k100b_plant(), f0k100b_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f0k100b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k100b_plant(), f0k100b_start(_)} : B.Live}
  f0k100b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k100b_1_leaks:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h0: {Open.half(Open.rot(e0)) == True{} : Bool}
  for +lit: {Canon.lights(B.site(f0k100b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k100b_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(60n, 14n), B.init(B.Job{f0k100b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f0k100b_1_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, lit):
  Open.open_leaks(f0k100b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(60n, 14n), B.Live{f0k100b_plant(), f0k100b_1_at0()}, {==}, lit, f0k100b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k100b_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0), f0k100b_1_from0())

def f3k100b_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k100b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k100b_plant(), f0k100b_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f3k100b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k100b_plant()), f3k100b_start(_)} : B.Live}
  f3k100b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k100b_1_leaks:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}
  for +lit: {Canon.lights(B.site(f3k100b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k100b_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(60n, 14n), B.init(B.Job{f3k100b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f3k100b_1_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, lit):
  OpenT.turned_leaks(f3k100b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(60n, 14n), B.Live{f0k100b_plant(), f0k100b_1_at0()}, {==}, lit, f3k100b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k100b_flat(), f3k100b_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0), f0k100b_1_from0())
