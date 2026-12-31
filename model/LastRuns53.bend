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
import ./LastSure.bend as Sure
import ./LastTurn.bend as Turn
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# Runs of prints with one coal and one sand inlet at full supply, each up to a leak. Written by explore/rest/orders/runs_gen.py.
# f0k16a_01_sure is about line 16 of explore/rest/orders/cases.txt in frame 0 (frames.py), in the first of the tile orders chosen for it, when its
# gates and sorters start with the bits 0 and 1. The law with f3 is about the same print after a quarter turn and rests on the same run (f1 and
# f2 likewise). Open are the box, what a tile stores without using it, and the power of the blocks that need none.

# ==== f1k50a: F1 K50 26 B GateUnder-End-Hub-Inert-Hub-Link ====

def f1k50a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, B.bool_at(o, 2n), True{}, B.bool_at(o, 4n), True{}, True{}, B.bool_at(o, 7n), True{}, True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f1k50a_plant() -> B.Plant:
  B.Plant{[B.Hub{[B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{7n, Game.North{}}, B.Way{10n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Hub{[B.Way{0n, Game.East{}}, B.Way{6n, Game.West{}}, B.Way{8n, Game.North{}}, B.Way{11n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{1n}, Some{9n}, Some{5n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{4n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Fixed{}, B.Span{True{}, True{}, Some{B.Way{9n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{2n, Game.South{}}, B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{1n, Game.East{}}, B.Way{4n, Game.South{}}, B.Way{5n, Game.West{}}]}, B.Track{43003360, False{}, Game.North{}, Some{0n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{2n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}]}

def f1k50a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 3n, 0n, e0), Open.tile(B.Smelter{}, 9n, 0n, e1), Open.tile(B.Router{}, 2n, 0n, e2), Open.tile(B.Smelter{}, 4n, 0n, e3), Open.tile(B.Underflow{}, 8n, 0n, e4), Open.tile(B.Smelter{}, 6n, 0n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Node{}, 3n, 1n, e7), Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e8), Open.phase(8n, 1n, None{}, e9)]}, [P.Inlet{3n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}], [Game.Link{3n, 1n}]}

def f1k50a_start(+c4: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c4, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f1k50a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k50a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k50a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k50a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k50a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k50a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k50a_plant(), f1k50a_start(Blank.e_Cell(B.flips_of(Open.rot(e4))))} : B.Live}:
  {==}

def f2k50a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 0n, 7n, e0), Open.tile(B.Smelter{}, 0n, 0n, e1), Open.tile(B.Router{}, 0n, 8n, e2), Open.tile(B.Smelter{}, 0n, 5n, e3), Open.tile(B.Underflow{}, 0n, 2n, e4), Open.tile(B.Smelter{}, 0n, 3n, e5), Open.tile(B.Smelter{}, 0n, 9n, e6), Open.tile(B.Node{}, 1n, 7n, e7), Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e8), Open.phase(1n, 2n, None{}, e9)]}, [P.Inlet{0n, 7n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 8n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}], [Game.Link{1n, 7n}]}

def f2k50a_start(+c4: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c4, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f2k50a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k50a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k50a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k50a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k50a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k50a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k50a_plant()), f2k50a_start(BlankN.e_Cell(B.flips_of(Open.rot(e4))))} : B.Live}:
  {==}

def f1k50a_flat() -> M.Yes(Turn.flat_plant(f1k50a_plant())):
  {==}

# ---- f1k50a_0: a leak after 233 ticks. e4 at 8, 0 starts with False{} ----

def f1k50a_0_at0() -> B.State:
  f1k50a_start(Open.turned(False{}))

def f1k50a_0_at45() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 2n, 2n, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 2n, 0n}, B.Smelt{2n, 5n, 0n, 19, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 75n], 5n, True{}, False{}}

def f1k50a_0_at90() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 1n, 2n, 2n, 1n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 0n, 2n, 3n}, B.Smelt{2n, 9n, 0n, 24, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.One{M.Silicon{}, 37580964}, 37580964, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [150n, 90n], 10n, True{}, False{}}

def f1k50a_0_at135() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 1n, 2n, 1n}, B.Smelt{8n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 0n, False{}, 1n, 3n, 3n, 3n}, B.Smelt{1n, 10n, 0n, 29, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{9n, 1n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 281857216}, 281857216, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [285n, 45n], 15n, True{}, False{}}

def f1k50a_0_at180() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 5n, 1n, 2n, 1n}, B.Smelt{10n, 2n, 0n, 5, 0n}, B.Held{None{}, 0n, False{}, 0n, 3n, 2n, 3n}, B.Smelt{0n, 10n, 0n, 0, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Smelt{10n, 1n, 0n, 0, 1n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [273n, 60n], 0n, True{}, False{}}

def f1k50a_0_at225() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 2n, 1n, 2n, 1n}, B.Smelt{10n, 3n, 1n, 10, 0n}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 3n, 3n, 3n}, B.Smelt{0n, 10n, 0n, 0, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Smelt{9n, 2n, 0n, 2, 2n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 1n, 1n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [300n, 15n], 5n, True{}, False{}}

def f1k50a_0_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 8n, B.Live{f1k50a_plant(), f1k50a_0_at225()}))):
  {==}

def f1k50a_0_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k50a_plant(), f1k50a_0_at180()}) == B.Live{f1k50a_plant(), f1k50a_0_at225()} : B.Live}:
  {==}

def f1k50a_0_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 8n), B.Live{f1k50a_plant(), f1k50a_0_at180()}))):
  Open.onward(45n, 8n, B.Live{f1k50a_plant(), f1k50a_0_at180()}, B.Live{f1k50a_plant(), f1k50a_0_at225()}, f1k50a_0_stage180(), f1k50a_0_from225())

def f1k50a_0_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k50a_plant(), f1k50a_0_at135()}) == B.Live{f1k50a_plant(), f1k50a_0_at180()} : B.Live}:
  {==}

def f1k50a_0_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 8n)), B.Live{f1k50a_plant(), f1k50a_0_at135()}))):
  Open.onward(45n, Nat.add(45n, 8n), B.Live{f1k50a_plant(), f1k50a_0_at135()}, B.Live{f1k50a_plant(), f1k50a_0_at180()}, f1k50a_0_stage135(), f1k50a_0_from180())

def f1k50a_0_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k50a_plant(), f1k50a_0_at90()}) == B.Live{f1k50a_plant(), f1k50a_0_at135()} : B.Live}:
  {==}

def f1k50a_0_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))), B.Live{f1k50a_plant(), f1k50a_0_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 8n)), B.Live{f1k50a_plant(), f1k50a_0_at90()}, B.Live{f1k50a_plant(), f1k50a_0_at135()}, f1k50a_0_stage90(), f1k50a_0_from135())

def f1k50a_0_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k50a_plant(), f1k50a_0_at45()}) == B.Live{f1k50a_plant(), f1k50a_0_at90()} : B.Live}:
  {==}

def f1k50a_0_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n)))), B.Live{f1k50a_plant(), f1k50a_0_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))), B.Live{f1k50a_plant(), f1k50a_0_at45()}, B.Live{f1k50a_plant(), f1k50a_0_at90()}, f1k50a_0_stage45(), f1k50a_0_from90())

def f1k50a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k50a_plant(), f1k50a_0_at0()}) == B.Live{f1k50a_plant(), f1k50a_0_at45()} : B.Live}:
  {==}

def f1k50a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))))), B.Live{f1k50a_plant(), f1k50a_0_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n)))), B.Live{f1k50a_plant(), f1k50a_0_at0()}, B.Live{f1k50a_plant(), f1k50a_0_at45()}, f1k50a_0_stage0(), f1k50a_0_from45())

def f1k50a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k50a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k50a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k50a_plant(), f1k50a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f1k50a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k50a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k50a_plant(), f1k50a_start(_)} : B.Live}
  f1k50a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k50a_0_sure:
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
  for +h4: {Open.half(Open.rot(e4)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))))), Canon.fresh(f1k50a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k50a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k50a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4):
  Sure.open_sure(f1k50a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k50a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))))), B.Live{f1k50a_plant(), f1k50a_0_at0()}, f1k50a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k50a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4), f1k50a_0_from0())

def f2k50a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k50a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k50a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k50a_plant(), f1k50a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f2k50a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k50a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k50a_plant()), f2k50a_start(_)} : B.Live}
  f2k50a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k50a_0_sure:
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
  for +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))))), Canon.fresh(f2k50a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k50a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k50a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4):
  Sure.turned_sure(f2k50a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k50a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))))), B.Live{f1k50a_plant(), f1k50a_0_at0()}, f2k50a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k50a_flat(), f2k50a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4), f1k50a_0_from0())

# ==== f1k50b: F1 K50 26 B GateUnder-End-Hub-Inert-Hub-Link ====

def f1k50b_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, True{}, True{}, B.bool_at(o, 5n), True{}, B.bool_at(o, 7n), True{}, B.bool_at(o, 9n), B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f1k50b_plant() -> B.Plant:
  B.Plant{[B.Hub{[B.Way{4n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{9n, Game.North{}}, B.Way{10n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{8n}, Some{2n}, Some{12n}}}, B.Span{True{}, True{}, Some{B.Way{8n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.West{}}, B.Way{7n, Game.South{}}, B.Way{9n, Game.East{}}]}, B.Hub{[B.Way{0n, Game.East{}}, B.Way{1n, Game.West{}}, B.Way{6n, Game.North{}}, B.Way{11n, Game.South{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{5n, Game.South{}}]}, B.Fixed{}, B.Track{43003360, False{}, Game.North{}, Some{0n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{7n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}]}

def f1k50b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 3n, 0n, e0), Open.tile(B.Smelter{}, 0n, 0n, e1), Open.tile(B.Smelter{}, 6n, 0n, e2), Open.tile(B.Smelter{}, 9n, 0n, e3), Open.tile(B.Smelter{}, 4n, 0n, e4), Open.tile(B.Underflow{}, 8n, 0n, e5), Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e6), Open.tile(B.Router{}, 2n, 0n, e7), Open.phase(8n, 1n, None{}, e8), Open.tile(B.Node{}, 3n, 1n, e9)]}, [P.Inlet{3n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}], [Game.Link{3n, 1n}]}

def f1k50b_start(+c5: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f1k50b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k50b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k50b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k50b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k50b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k50b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k50b_plant(), f1k50b_start(Blank.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f2k50b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 0n, 7n, e0), Open.tile(B.Smelter{}, 0n, 9n, e1), Open.tile(B.Smelter{}, 0n, 3n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.tile(B.Smelter{}, 0n, 5n, e4), Open.tile(B.Underflow{}, 0n, 2n, e5), Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e6), Open.tile(B.Router{}, 0n, 8n, e7), Open.phase(1n, 2n, None{}, e8), Open.tile(B.Node{}, 1n, 7n, e9)]}, [P.Inlet{0n, 7n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 8n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}], [Game.Link{1n, 7n}]}

def f2k50b_start(+c5: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f2k50b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k50b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k50b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k50b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k50b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k50b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k50b_plant()), f2k50b_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f1k50b_flat() -> M.Yes(Turn.flat_plant(f1k50b_plant())):
  {==}

# ---- f1k50b_1: a leak after 235 ticks. e5 at 8, 0 starts with True{} ----

def f1k50b_1_at0() -> B.State:
  f1k50b_start(Open.turned(True{}))

def f1k50b_1_at45() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 1n, 1n, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{2n, 5n, 0n, 19, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 2n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 75n], 5n, True{}, False{}}

def f1k50b_1_at90() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 1n, 1n, 1n, 2n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{2n, 9n, 0n, 24, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Silicon{}, 0n, [], 1n, True{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 0n, 2n, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 15n], [150n, 90n], 10n, True{}, False{}}

def f1k50b_1_at135() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 2n, 1n, 2n}, B.Smelt{9n, 1n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Smelt{1n, 10n, 0n, 29, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Held{Some{M.Sand{}}, 0n, False{}, 1n, 3n, 3n, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 281857216}, 281857216, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [285n, 45n], 15n, True{}, False{}}

def f1k50b_1_at180() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 5n, 2n, 1n, 2n}, B.Smelt{10n, 1n, 0n, 0, 1n}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Smelt{10n, 2n, 0n, 1, 0n}, B.Smelt{0n, 10n, 0n, 0, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Held{None{}, 0n, False{}, 0n, 3n, 2n, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [273n, 60n], 0n, True{}, False{}}

def f1k50b_1_at225() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 2n, 2n, 1n, 2n}, B.Smelt{9n, 2n, 0n, 1, 2n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Smelt{10n, 2n, 0n, 6, 1n}, B.Smelt{0n, 10n, 0n, 0, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 3n, 3n, 3n}, B.Stock{0n, 2n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 357019200, M.Silicon{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [300n, 15n], 5n, True{}, False{}}

def f1k50b_1_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 10n, B.Live{f1k50b_plant(), f1k50b_1_at225()}))):
  {==}

def f1k50b_1_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k50b_plant(), f1k50b_1_at180()}) == B.Live{f1k50b_plant(), f1k50b_1_at225()} : B.Live}:
  {==}

def f1k50b_1_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 10n), B.Live{f1k50b_plant(), f1k50b_1_at180()}))):
  Open.onward(45n, 10n, B.Live{f1k50b_plant(), f1k50b_1_at180()}, B.Live{f1k50b_plant(), f1k50b_1_at225()}, f1k50b_1_stage180(), f1k50b_1_from225())

def f1k50b_1_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k50b_plant(), f1k50b_1_at135()}) == B.Live{f1k50b_plant(), f1k50b_1_at180()} : B.Live}:
  {==}

def f1k50b_1_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f1k50b_plant(), f1k50b_1_at135()}))):
  Open.onward(45n, Nat.add(45n, 10n), B.Live{f1k50b_plant(), f1k50b_1_at135()}, B.Live{f1k50b_plant(), f1k50b_1_at180()}, f1k50b_1_stage135(), f1k50b_1_from180())

def f1k50b_1_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k50b_plant(), f1k50b_1_at90()}) == B.Live{f1k50b_plant(), f1k50b_1_at135()} : B.Live}:
  {==}

def f1k50b_1_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f1k50b_plant(), f1k50b_1_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f1k50b_plant(), f1k50b_1_at90()}, B.Live{f1k50b_plant(), f1k50b_1_at135()}, f1k50b_1_stage90(), f1k50b_1_from135())

def f1k50b_1_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k50b_plant(), f1k50b_1_at45()}) == B.Live{f1k50b_plant(), f1k50b_1_at90()} : B.Live}:
  {==}

def f1k50b_1_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f1k50b_plant(), f1k50b_1_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f1k50b_plant(), f1k50b_1_at45()}, B.Live{f1k50b_plant(), f1k50b_1_at90()}, f1k50b_1_stage45(), f1k50b_1_from90())

def f1k50b_1_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k50b_plant(), f1k50b_1_at0()}) == B.Live{f1k50b_plant(), f1k50b_1_at45()} : B.Live}:
  {==}

def f1k50b_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k50b_plant(), f1k50b_1_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f1k50b_plant(), f1k50b_1_at0()}, B.Live{f1k50b_plant(), f1k50b_1_at45()}, f1k50b_1_stage0(), f1k50b_1_from45())

def f1k50b_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k50b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k50b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k50b_plant(), f1k50b_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k50b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k50b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k50b_plant(), f1k50b_start(_)} : B.Live}
  f1k50b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k50b_1_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f1k50b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k50b_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k50b_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.open_sure(f1k50b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k50b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k50b_plant(), f1k50b_1_at0()}, f1k50b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k50b_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f1k50b_1_from0())

def f2k50b_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k50b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k50b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k50b_plant(), f1k50b_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k50b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k50b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k50b_plant()), f2k50b_start(_)} : B.Live}
  f2k50b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k50b_1_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f2k50b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k50b_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k50b_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.turned_sure(f2k50b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k50b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k50b_plant(), f1k50b_1_at0()}, f2k50b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k50b_flat(), f2k50b_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f1k50b_1_from0())

# ==== f1k51a: F1 K51 27 B GateUnder-End-Hub-Inert-Hub-Link ====

def f1k51a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, B.bool_at(o, 2n), True{}, B.bool_at(o, 4n), True{}, True{}, B.bool_at(o, 7n), True{}, True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f1k51a_plant() -> B.Plant:
  B.Plant{[B.Hub{[B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{7n, Game.North{}}, B.Way{10n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Hub{[B.Way{0n, Game.East{}}, B.Way{6n, Game.West{}}, B.Way{8n, Game.North{}}, B.Way{11n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{1n}, Some{9n}, Some{5n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{4n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Fixed{}, B.Span{True{}, True{}, Some{B.Way{9n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{2n, Game.South{}}, B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{13n, Game.North{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{1n, Game.East{}}, B.Way{4n, Game.South{}}, B.Way{5n, Game.West{}}]}, B.Track{43003360, False{}, Game.North{}, Some{0n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{2n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 15n, M.Coal{}, Rate.Rate{11n, 59n}}]}

def f1k51a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 3n, 0n, e0), Open.tile(B.Smelter{}, 9n, 0n, e1), Open.tile(B.Router{}, 2n, 0n, e2), Open.tile(B.Smelter{}, 4n, 0n, e3), Open.tile(B.Underflow{}, 8n, 0n, e4), Open.tile(B.Smelter{}, 6n, 0n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Node{}, 3n, 1n, e7), Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e8), Open.phase(8n, 1n, None{}, e9)]}, [P.Inlet{3n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}], [Game.Link{3n, 1n}]}

def f1k51a_start(+c4: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c4, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f1k51a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k51a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k51a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k51a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k51a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k51a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k51a_plant(), f1k51a_start(Blank.e_Cell(B.flips_of(Open.rot(e4))))} : B.Live}:
  {==}

def f2k51a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 0n, 7n, e0), Open.tile(B.Smelter{}, 0n, 0n, e1), Open.tile(B.Router{}, 0n, 8n, e2), Open.tile(B.Smelter{}, 0n, 5n, e3), Open.tile(B.Underflow{}, 0n, 2n, e4), Open.tile(B.Smelter{}, 0n, 3n, e5), Open.tile(B.Smelter{}, 0n, 9n, e6), Open.tile(B.Node{}, 1n, 7n, e7), Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e8), Open.phase(1n, 2n, None{}, e9)]}, [P.Inlet{0n, 7n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 8n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}, P.Outlet{1n, 8n, Game.East{}}], [Game.Link{1n, 7n}]}

def f2k51a_start(+c4: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c4, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f2k51a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k51a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k51a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k51a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k51a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k51a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k51a_plant()), f2k51a_start(BlankN.e_Cell(B.flips_of(Open.rot(e4))))} : B.Live}:
  {==}

def f1k51a_flat() -> M.Yes(Turn.flat_plant(f1k51a_plant())):
  {==}

# ---- f1k51a_0: a leak after 233 ticks. e4 at 8, 0 starts with False{} ----

def f1k51a_0_at0() -> B.State:
  f1k51a_start(Open.turned(False{}))

def f1k51a_0_at45() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 2n, 2n, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 2n, 0n}, B.Smelt{2n, 5n, 0n, 19, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 75n], 5n, True{}, False{}}

def f1k51a_0_at90() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 1n, 2n, 2n, 1n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 0n, 2n, 3n}, B.Smelt{2n, 9n, 0n, 24, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.One{M.Silicon{}, 37580964}, 37580964, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [150n, 90n], 10n, True{}, False{}}

def f1k51a_0_at135() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 1n, 2n, 1n}, B.Smelt{8n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 0n, False{}, 1n, 3n, 3n, 3n}, B.Smelt{1n, 10n, 0n, 29, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{9n, 1n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 281857216}, 281857216, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [285n, 45n], 15n, True{}, False{}}

def f1k51a_0_at180() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 5n, 1n, 2n, 1n}, B.Smelt{10n, 2n, 0n, 5, 0n}, B.Held{None{}, 0n, False{}, 0n, 3n, 2n, 3n}, B.Smelt{0n, 10n, 0n, 0, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Smelt{10n, 1n, 0n, 0, 1n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [273n, 60n], 0n, True{}, False{}}

def f1k51a_0_at225() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 2n, 1n, 2n, 1n}, B.Smelt{10n, 3n, 1n, 10, 0n}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 3n, 3n, 3n}, B.Smelt{0n, 10n, 0n, 0, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Smelt{9n, 2n, 0n, 2, 2n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 1n, 1n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [300n, 15n], 5n, True{}, False{}}

def f1k51a_0_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 8n, B.Live{f1k51a_plant(), f1k51a_0_at225()}))):
  {==}

def f1k51a_0_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k51a_plant(), f1k51a_0_at180()}) == B.Live{f1k51a_plant(), f1k51a_0_at225()} : B.Live}:
  {==}

def f1k51a_0_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 8n), B.Live{f1k51a_plant(), f1k51a_0_at180()}))):
  Open.onward(45n, 8n, B.Live{f1k51a_plant(), f1k51a_0_at180()}, B.Live{f1k51a_plant(), f1k51a_0_at225()}, f1k51a_0_stage180(), f1k51a_0_from225())

def f1k51a_0_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k51a_plant(), f1k51a_0_at135()}) == B.Live{f1k51a_plant(), f1k51a_0_at180()} : B.Live}:
  {==}

def f1k51a_0_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 8n)), B.Live{f1k51a_plant(), f1k51a_0_at135()}))):
  Open.onward(45n, Nat.add(45n, 8n), B.Live{f1k51a_plant(), f1k51a_0_at135()}, B.Live{f1k51a_plant(), f1k51a_0_at180()}, f1k51a_0_stage135(), f1k51a_0_from180())

def f1k51a_0_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k51a_plant(), f1k51a_0_at90()}) == B.Live{f1k51a_plant(), f1k51a_0_at135()} : B.Live}:
  {==}

def f1k51a_0_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))), B.Live{f1k51a_plant(), f1k51a_0_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 8n)), B.Live{f1k51a_plant(), f1k51a_0_at90()}, B.Live{f1k51a_plant(), f1k51a_0_at135()}, f1k51a_0_stage90(), f1k51a_0_from135())

def f1k51a_0_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k51a_plant(), f1k51a_0_at45()}) == B.Live{f1k51a_plant(), f1k51a_0_at90()} : B.Live}:
  {==}

def f1k51a_0_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n)))), B.Live{f1k51a_plant(), f1k51a_0_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))), B.Live{f1k51a_plant(), f1k51a_0_at45()}, B.Live{f1k51a_plant(), f1k51a_0_at90()}, f1k51a_0_stage45(), f1k51a_0_from90())

def f1k51a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k51a_plant(), f1k51a_0_at0()}) == B.Live{f1k51a_plant(), f1k51a_0_at45()} : B.Live}:
  {==}

def f1k51a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))))), B.Live{f1k51a_plant(), f1k51a_0_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n)))), B.Live{f1k51a_plant(), f1k51a_0_at0()}, B.Live{f1k51a_plant(), f1k51a_0_at45()}, f1k51a_0_stage0(), f1k51a_0_from45())

def f1k51a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k51a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k51a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k51a_plant(), f1k51a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f1k51a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k51a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k51a_plant(), f1k51a_start(_)} : B.Live}
  f1k51a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k51a_0_sure:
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
  for +h4: {Open.half(Open.rot(e4)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))))), Canon.fresh(f1k51a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k51a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k51a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4):
  Sure.open_sure(f1k51a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k51a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))))), B.Live{f1k51a_plant(), f1k51a_0_at0()}, f1k51a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k51a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4), f1k51a_0_from0())

def f2k51a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k51a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k51a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k51a_plant(), f1k51a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f2k51a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k51a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k51a_plant()), f2k51a_start(_)} : B.Live}
  f2k51a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k51a_0_sure:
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
  for +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))))), Canon.fresh(f2k51a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k51a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k51a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4):
  Sure.turned_sure(f2k51a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k51a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))))), B.Live{f1k51a_plant(), f1k51a_0_at0()}, f2k51a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k51a_flat(), f2k51a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4), f1k51a_0_from0())

# ==== f1k51b: F1 K51 27 B GateUnder-End-Hub-Inert-Hub-Link ====

def f1k51b_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, True{}, True{}, B.bool_at(o, 5n), True{}, B.bool_at(o, 7n), True{}, B.bool_at(o, 9n), B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f1k51b_plant() -> B.Plant:
  B.Plant{[B.Hub{[B.Way{4n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{9n, Game.North{}}, B.Way{10n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{8n}, Some{2n}, Some{12n}}}, B.Span{True{}, True{}, Some{B.Way{8n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.West{}}, B.Way{7n, Game.South{}}, B.Way{9n, Game.East{}}, B.Way{13n, Game.North{}}]}, B.Hub{[B.Way{0n, Game.East{}}, B.Way{1n, Game.West{}}, B.Way{6n, Game.North{}}, B.Way{11n, Game.South{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{5n, Game.South{}}]}, B.Fixed{}, B.Track{43003360, False{}, Game.North{}, Some{0n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{7n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 15n, M.Coal{}, Rate.Rate{11n, 59n}}]}

def f1k51b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 3n, 0n, e0), Open.tile(B.Smelter{}, 0n, 0n, e1), Open.tile(B.Smelter{}, 6n, 0n, e2), Open.tile(B.Smelter{}, 9n, 0n, e3), Open.tile(B.Smelter{}, 4n, 0n, e4), Open.tile(B.Underflow{}, 8n, 0n, e5), Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e6), Open.tile(B.Router{}, 2n, 0n, e7), Open.phase(8n, 1n, None{}, e8), Open.tile(B.Node{}, 3n, 1n, e9)]}, [P.Inlet{3n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}], [Game.Link{3n, 1n}]}

def f1k51b_start(+c5: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f1k51b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k51b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k51b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k51b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k51b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k51b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k51b_plant(), f1k51b_start(Blank.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f2k51b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 0n, 7n, e0), Open.tile(B.Smelter{}, 0n, 9n, e1), Open.tile(B.Smelter{}, 0n, 3n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.tile(B.Smelter{}, 0n, 5n, e4), Open.tile(B.Underflow{}, 0n, 2n, e5), Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e6), Open.tile(B.Router{}, 0n, 8n, e7), Open.phase(1n, 2n, None{}, e8), Open.tile(B.Node{}, 1n, 7n, e9)]}, [P.Inlet{0n, 7n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 8n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}, P.Outlet{1n, 8n, Game.East{}}], [Game.Link{1n, 7n}]}

def f2k51b_start(+c5: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f2k51b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k51b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k51b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k51b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k51b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k51b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k51b_plant()), f2k51b_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f1k51b_flat() -> M.Yes(Turn.flat_plant(f1k51b_plant())):
  {==}

# ---- f1k51b_1: a leak after 235 ticks. e5 at 8, 0 starts with True{} ----

def f1k51b_1_at0() -> B.State:
  f1k51b_start(Open.turned(True{}))

def f1k51b_1_at45() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 1n, 1n, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{2n, 5n, 0n, 19, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 2n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 75n], 5n, True{}, False{}}

def f1k51b_1_at90() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 1n, 1n, 1n, 2n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{2n, 9n, 0n, 24, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Silicon{}, 0n, [], 1n, True{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 0n, 2n, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 17n, 16n], [150n, 90n], 10n, True{}, False{}}

def f1k51b_1_at135() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 2n, 1n, 2n}, B.Smelt{9n, 1n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Smelt{1n, 10n, 0n, 29, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Held{Some{M.Sand{}}, 0n, False{}, 1n, 3n, 3n, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 281857216}, 281857216, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 17n, 16n, 12n], [285n, 45n], 15n, True{}, False{}}

def f1k51b_1_at180() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 5n, 2n, 1n, 2n}, B.Smelt{10n, 1n, 0n, 0, 1n}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Smelt{10n, 2n, 0n, 1, 0n}, B.Smelt{0n, 10n, 0n, 0, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Held{None{}, 0n, False{}, 0n, 3n, 2n, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 17n, 16n, 12n], [273n, 60n], 0n, True{}, False{}}

def f1k51b_1_at225() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 2n, 2n, 1n, 2n}, B.Smelt{9n, 2n, 0n, 1, 2n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Smelt{10n, 2n, 0n, 6, 1n}, B.Smelt{0n, 10n, 0n, 0, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 3n, 3n, 3n}, B.Stock{0n, 2n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 357019200, M.Silicon{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 17n, 16n, 12n], [300n, 15n], 5n, True{}, False{}}

def f1k51b_1_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 10n, B.Live{f1k51b_plant(), f1k51b_1_at225()}))):
  {==}

def f1k51b_1_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k51b_plant(), f1k51b_1_at180()}) == B.Live{f1k51b_plant(), f1k51b_1_at225()} : B.Live}:
  {==}

def f1k51b_1_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 10n), B.Live{f1k51b_plant(), f1k51b_1_at180()}))):
  Open.onward(45n, 10n, B.Live{f1k51b_plant(), f1k51b_1_at180()}, B.Live{f1k51b_plant(), f1k51b_1_at225()}, f1k51b_1_stage180(), f1k51b_1_from225())

def f1k51b_1_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k51b_plant(), f1k51b_1_at135()}) == B.Live{f1k51b_plant(), f1k51b_1_at180()} : B.Live}:
  {==}

def f1k51b_1_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f1k51b_plant(), f1k51b_1_at135()}))):
  Open.onward(45n, Nat.add(45n, 10n), B.Live{f1k51b_plant(), f1k51b_1_at135()}, B.Live{f1k51b_plant(), f1k51b_1_at180()}, f1k51b_1_stage135(), f1k51b_1_from180())

def f1k51b_1_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k51b_plant(), f1k51b_1_at90()}) == B.Live{f1k51b_plant(), f1k51b_1_at135()} : B.Live}:
  {==}

def f1k51b_1_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f1k51b_plant(), f1k51b_1_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f1k51b_plant(), f1k51b_1_at90()}, B.Live{f1k51b_plant(), f1k51b_1_at135()}, f1k51b_1_stage90(), f1k51b_1_from135())

def f1k51b_1_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k51b_plant(), f1k51b_1_at45()}) == B.Live{f1k51b_plant(), f1k51b_1_at90()} : B.Live}:
  {==}

def f1k51b_1_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f1k51b_plant(), f1k51b_1_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f1k51b_plant(), f1k51b_1_at45()}, B.Live{f1k51b_plant(), f1k51b_1_at90()}, f1k51b_1_stage45(), f1k51b_1_from90())

def f1k51b_1_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k51b_plant(), f1k51b_1_at0()}) == B.Live{f1k51b_plant(), f1k51b_1_at45()} : B.Live}:
  {==}

def f1k51b_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k51b_plant(), f1k51b_1_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f1k51b_plant(), f1k51b_1_at0()}, B.Live{f1k51b_plant(), f1k51b_1_at45()}, f1k51b_1_stage0(), f1k51b_1_from45())

def f1k51b_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k51b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k51b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k51b_plant(), f1k51b_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k51b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k51b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k51b_plant(), f1k51b_start(_)} : B.Live}
  f1k51b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k51b_1_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f1k51b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k51b_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k51b_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.open_sure(f1k51b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k51b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k51b_plant(), f1k51b_1_at0()}, f1k51b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k51b_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f1k51b_1_from0())

def f2k51b_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k51b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k51b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k51b_plant(), f1k51b_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k51b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k51b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k51b_plant()), f2k51b_start(_)} : B.Live}
  f2k51b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k51b_1_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f2k51b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k51b_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k51b_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.turned_sure(f2k51b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k51b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k51b_plant(), f1k51b_1_at0()}, f2k51b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k51b_flat(), f2k51b_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f1k51b_1_from0())

# ==== f1k52a: F1 K52 28 B GateUnder-End-Hub-Inert-GateOver-Link ====

def f1k52a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, True{}, B.bool_at(o, 4n), True{}, True{}, B.bool_at(o, 7n), B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f1k52a_plant() -> B.Plant:
  B.Plant{[B.Gate{B.Under{}, None{}, B.Four{Some{6n}, Some{9n}, Some{3n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{9n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{4n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{1n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Hub{[B.Way{1n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{10n, Game.South{}}]}, B.Gate{B.Over{}, None{}, B.Four{Some{7n}, Some{2n}, Some{5n}, Some{11n}}}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{0n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{6n, Game.East{}}]}, B.Track{43003360, False{}, Game.North{}, Some{7n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{8n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f1k52a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 8n, 0n, e0), Open.tile(B.Smelter{}, 4n, 0n, e1), Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e2), Open.tile(B.Smelter{}, 6n, 0n, e3), Open.tile(B.Node{}, 3n, 1n, e4), Open.tile(B.Smelter{}, 0n, 0n, e5), Open.tile(B.Smelter{}, 9n, 0n, e6), Open.tile(B.Router{}, 3n, 0n, e7), Open.tile(B.Overflow{}, 2n, 0n, e8), Open.phase(8n, 1n, None{}, e9)]}, [P.Inlet{3n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}], [Game.Link{3n, 1n}]}

def f1k52a_start(+c0: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f1k52a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k52a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k52a_plant(), f1k52a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f2k52a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 0n, 2n, e0), Open.tile(B.Smelter{}, 0n, 5n, e1), Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e2), Open.tile(B.Smelter{}, 0n, 3n, e3), Open.tile(B.Node{}, 1n, 7n, e4), Open.tile(B.Smelter{}, 0n, 9n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Router{}, 0n, 7n, e7), Open.tile(B.Overflow{}, 0n, 8n, e8), Open.phase(1n, 2n, None{}, e9)]}, [P.Inlet{0n, 7n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 8n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}], [Game.Link{1n, 7n}]}

def f2k52a_start(+c0: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f2k52a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k52a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k52a_plant()), f2k52a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f1k52a_flat() -> M.Yes(Turn.flat_plant(f1k52a_plant())):
  {==}

# ---- f1k52a_00: a leak after 157 ticks. e0 at 8, 0 starts with False{}, e8 at 2, 0 starts with False{} ----

def f1k52a_00_at0() -> B.State:
  f1k52a_start(Open.turned(False{}), Open.turned(False{}))

def f1k52a_00_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 1n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f1k52a_00_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 0n, 1n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f1k52a_00_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 0n, 1n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [105n, 45n], 15n, True{}, False{}}

def f1k52a_00_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k52a_plant(), f1k52a_00_at135()}))):
  {==}

def f1k52a_00_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k52a_plant(), f1k52a_00_at90()}) == B.Live{f1k52a_plant(), f1k52a_00_at135()} : B.Live}:
  {==}

def f1k52a_00_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k52a_plant(), f1k52a_00_at90()}))):
  Open.onward(45n, 22n, B.Live{f1k52a_plant(), f1k52a_00_at90()}, B.Live{f1k52a_plant(), f1k52a_00_at135()}, f1k52a_00_stage90(), f1k52a_00_from135())

def f1k52a_00_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k52a_plant(), f1k52a_00_at45()}) == B.Live{f1k52a_plant(), f1k52a_00_at90()} : B.Live}:
  {==}

def f1k52a_00_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k52a_plant(), f1k52a_00_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k52a_plant(), f1k52a_00_at45()}, B.Live{f1k52a_plant(), f1k52a_00_at90()}, f1k52a_00_stage45(), f1k52a_00_from90())

def f1k52a_00_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k52a_plant(), f1k52a_00_at0()}) == B.Live{f1k52a_plant(), f1k52a_00_at45()} : B.Live}:
  {==}

def f1k52a_00_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k52a_plant(), f1k52a_00_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k52a_plant(), f1k52a_00_at0()}, B.Live{f1k52a_plant(), f1k52a_00_at45()}, f1k52a_00_stage0(), f1k52a_00_from45())

def f1k52a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k52a_plant(), f1k52a_00_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f1k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k52a_plant(), f1k52a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f1k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k52a_plant(), f1k52a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f1k52a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k52a_00_sure:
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
  for +h0: {Open.half(Open.rot(e0)) == False{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f1k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k52a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f1k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k52a_plant(), f1k52a_00_at0()}, f1k52a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k52a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k52a_00_from0())

def f2k52a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k52a_plant(), f1k52a_00_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f2k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k52a_plant()), f2k52a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f2k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k52a_plant()), f2k52a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f2k52a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k52a_00_sure:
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
  for +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f2k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k52a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f2k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k52a_plant(), f1k52a_00_at0()}, f2k52a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k52a_flat(), f2k52a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k52a_00_from0())

# ---- f1k52a_01: a leak after 157 ticks. e0 at 8, 0 starts with False{}, e8 at 2, 0 starts with True{} ----

def f1k52a_01_at0() -> B.State:
  f1k52a_start(Open.turned(False{}), Open.turned(True{}))

def f1k52a_01_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 1n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f1k52a_01_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 0n, 1n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f1k52a_01_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 0n, 1n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [105n, 45n], 15n, True{}, False{}}

def f1k52a_01_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k52a_plant(), f1k52a_01_at135()}))):
  {==}

def f1k52a_01_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k52a_plant(), f1k52a_01_at90()}) == B.Live{f1k52a_plant(), f1k52a_01_at135()} : B.Live}:
  {==}

def f1k52a_01_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k52a_plant(), f1k52a_01_at90()}))):
  Open.onward(45n, 22n, B.Live{f1k52a_plant(), f1k52a_01_at90()}, B.Live{f1k52a_plant(), f1k52a_01_at135()}, f1k52a_01_stage90(), f1k52a_01_from135())

def f1k52a_01_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k52a_plant(), f1k52a_01_at45()}) == B.Live{f1k52a_plant(), f1k52a_01_at90()} : B.Live}:
  {==}

def f1k52a_01_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k52a_plant(), f1k52a_01_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k52a_plant(), f1k52a_01_at45()}, B.Live{f1k52a_plant(), f1k52a_01_at90()}, f1k52a_01_stage45(), f1k52a_01_from90())

def f1k52a_01_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k52a_plant(), f1k52a_01_at0()}) == B.Live{f1k52a_plant(), f1k52a_01_at45()} : B.Live}:
  {==}

def f1k52a_01_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k52a_plant(), f1k52a_01_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k52a_plant(), f1k52a_01_at0()}, B.Live{f1k52a_plant(), f1k52a_01_at45()}, f1k52a_01_stage0(), f1k52a_01_from45())

def f1k52a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k52a_plant(), f1k52a_01_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f1k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k52a_plant(), f1k52a_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f1k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k52a_plant(), f1k52a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f1k52a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k52a_01_sure:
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
  for +h0: {Open.half(Open.rot(e0)) == False{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f1k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k52a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f1k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k52a_plant(), f1k52a_01_at0()}, f1k52a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k52a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k52a_01_from0())

def f2k52a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k52a_plant(), f1k52a_01_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f2k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k52a_plant()), f2k52a_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f2k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k52a_plant()), f2k52a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f2k52a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k52a_01_sure:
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
  for +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f2k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k52a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f2k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k52a_plant(), f1k52a_01_at0()}, f2k52a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k52a_flat(), f2k52a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k52a_01_from0())

# ---- f1k52a_10: a leak after 157 ticks. e0 at 8, 0 starts with True{}, e8 at 2, 0 starts with False{} ----

def f1k52a_10_at0() -> B.State:
  f1k52a_start(Open.turned(True{}), Open.turned(False{}))

def f1k52a_10_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 1n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f1k52a_10_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 0n, 1n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f1k52a_10_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 0n, 1n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [105n, 45n], 15n, True{}, False{}}

def f1k52a_10_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k52a_plant(), f1k52a_10_at135()}))):
  {==}

def f1k52a_10_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k52a_plant(), f1k52a_10_at90()}) == B.Live{f1k52a_plant(), f1k52a_10_at135()} : B.Live}:
  {==}

def f1k52a_10_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k52a_plant(), f1k52a_10_at90()}))):
  Open.onward(45n, 22n, B.Live{f1k52a_plant(), f1k52a_10_at90()}, B.Live{f1k52a_plant(), f1k52a_10_at135()}, f1k52a_10_stage90(), f1k52a_10_from135())

def f1k52a_10_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k52a_plant(), f1k52a_10_at45()}) == B.Live{f1k52a_plant(), f1k52a_10_at90()} : B.Live}:
  {==}

def f1k52a_10_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k52a_plant(), f1k52a_10_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k52a_plant(), f1k52a_10_at45()}, B.Live{f1k52a_plant(), f1k52a_10_at90()}, f1k52a_10_stage45(), f1k52a_10_from90())

def f1k52a_10_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k52a_plant(), f1k52a_10_at0()}) == B.Live{f1k52a_plant(), f1k52a_10_at45()} : B.Live}:
  {==}

def f1k52a_10_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k52a_plant(), f1k52a_10_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k52a_plant(), f1k52a_10_at0()}, B.Live{f1k52a_plant(), f1k52a_10_at45()}, f1k52a_10_stage0(), f1k52a_10_from45())

def f1k52a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k52a_plant(), f1k52a_10_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f1k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k52a_plant(), f1k52a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f1k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k52a_plant(), f1k52a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f1k52a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k52a_10_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f1k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k52a_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f1k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k52a_plant(), f1k52a_10_at0()}, f1k52a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k52a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k52a_10_from0())

def f2k52a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k52a_plant(), f1k52a_10_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f2k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k52a_plant()), f2k52a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f2k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k52a_plant()), f2k52a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f2k52a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k52a_10_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f2k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k52a_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f2k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k52a_plant(), f1k52a_10_at0()}, f2k52a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k52a_flat(), f2k52a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k52a_10_from0())

# ---- f1k52a_11: a leak after 157 ticks. e0 at 8, 0 starts with True{}, e8 at 2, 0 starts with True{} ----

def f1k52a_11_at0() -> B.State:
  f1k52a_start(Open.turned(True{}), Open.turned(True{}))

def f1k52a_11_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 1n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f1k52a_11_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 0n, 1n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f1k52a_11_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 0n, 1n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [105n, 45n], 15n, True{}, False{}}

def f1k52a_11_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k52a_plant(), f1k52a_11_at135()}))):
  {==}

def f1k52a_11_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k52a_plant(), f1k52a_11_at90()}) == B.Live{f1k52a_plant(), f1k52a_11_at135()} : B.Live}:
  {==}

def f1k52a_11_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k52a_plant(), f1k52a_11_at90()}))):
  Open.onward(45n, 22n, B.Live{f1k52a_plant(), f1k52a_11_at90()}, B.Live{f1k52a_plant(), f1k52a_11_at135()}, f1k52a_11_stage90(), f1k52a_11_from135())

def f1k52a_11_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k52a_plant(), f1k52a_11_at45()}) == B.Live{f1k52a_plant(), f1k52a_11_at90()} : B.Live}:
  {==}

def f1k52a_11_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k52a_plant(), f1k52a_11_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k52a_plant(), f1k52a_11_at45()}, B.Live{f1k52a_plant(), f1k52a_11_at90()}, f1k52a_11_stage45(), f1k52a_11_from90())

def f1k52a_11_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k52a_plant(), f1k52a_11_at0()}) == B.Live{f1k52a_plant(), f1k52a_11_at45()} : B.Live}:
  {==}

def f1k52a_11_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k52a_plant(), f1k52a_11_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k52a_plant(), f1k52a_11_at0()}, B.Live{f1k52a_plant(), f1k52a_11_at45()}, f1k52a_11_stage0(), f1k52a_11_from45())

def f1k52a_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k52a_plant(), f1k52a_11_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f1k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k52a_plant(), f1k52a_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f1k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k52a_plant(), f1k52a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f1k52a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k52a_11_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f1k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k52a_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f1k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k52a_plant(), f1k52a_11_at0()}, f1k52a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k52a_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k52a_11_from0())

def f2k52a_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k52a_plant(), f1k52a_11_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f2k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k52a_plant()), f2k52a_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f2k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k52a_plant()), f2k52a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f2k52a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k52a_11_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f2k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k52a_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f2k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k52a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k52a_plant(), f1k52a_11_at0()}, f2k52a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k52a_flat(), f2k52a_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k52a_11_from0())

# ==== f1k53a: F1 K53 28 B GateUnder-End-Hub-Inert-GateUnder-Link ====

def f1k53a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, B.bool_at(o, 1n), True{}, True{}, True{}, B.bool_at(o, 5n), True{}, B.bool_at(o, 7n), True{}, B.bool_at(o, 9n), B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f1k53a_plant() -> B.Plant:
  B.Plant{[B.Span{True{}, True{}, Some{B.Way{6n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{4n, Game.West{}}, B.Way{5n, Game.South{}}, B.Way{9n, Game.East{}}]}, B.Hub{[B.Way{2n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{9n, Game.North{}}, B.Way{10n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.West{}}, B.Way{7n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{5n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{1n}, Some{0n}, Some{4n}, Some{11n}}}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{3n, Game.East{}}, B.Way{7n, Game.South{}}, B.Way{8n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{6n}, Some{8n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.West{}}, B.Way{6n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Fixed{}, B.Track{43003360, False{}, Game.North{}, Some{1n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{5n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f1k53a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e0), Open.tile(B.Router{}, 3n, 0n, e1), Open.tile(B.Smelter{}, 4n, 0n, e2), Open.tile(B.Smelter{}, 9n, 0n, e3), Open.tile(B.Smelter{}, 0n, 0n, e4), Open.tile(B.Underflow{}, 2n, 0n, e5), Open.phase(8n, 1n, None{}, e6), Open.tile(B.Underflow{}, 8n, 0n, e7), Open.tile(B.Smelter{}, 6n, 0n, e8), Open.tile(B.Node{}, 3n, 1n, e9)]}, [P.Inlet{3n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}], [Game.Link{3n, 1n}]}

def f1k53a_start(+c5: B.Cell, +c7: B.Cell) -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c7, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f1k53a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k53a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k53a_plant(), f1k53a_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), Blank.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f2k53a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e0), Open.tile(B.Router{}, 0n, 7n, e1), Open.tile(B.Smelter{}, 0n, 5n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.tile(B.Smelter{}, 0n, 9n, e4), Open.tile(B.Underflow{}, 0n, 8n, e5), Open.phase(1n, 2n, None{}, e6), Open.tile(B.Underflow{}, 0n, 2n, e7), Open.tile(B.Smelter{}, 0n, 3n, e8), Open.tile(B.Node{}, 1n, 7n, e9)]}, [P.Inlet{0n, 7n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 8n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}], [Game.Link{1n, 7n}]}

def f2k53a_start(+c5: B.Cell, +c7: B.Cell) -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c7, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f2k53a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k53a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k53a_plant()), f2k53a_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), BlankN.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f1k53a_flat() -> M.Yes(Turn.flat_plant(f1k53a_plant())):
  {==}

# ---- f1k53a_00: a leak after 287 ticks. e5 at 2, 0 starts with False{}, e7 at 8, 0 starts with False{} ----

def f1k53a_00_at0() -> B.State:
  f1k53a_start(Open.turned(False{}), Open.turned(False{}))

def f1k53a_00_at45() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Held{Some{M.Sand{}}, 5n, False{}, 0n, 0n, 1n, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f1k53a_00_at90() -> B.State:
  B.State{[B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 1n, 1n, 0n}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Smelt{4n, 2n, 0n, 5, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f1k53a_00_at135() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 0n}, B.Smelt{10n, 2n, 0n, 24, 0n}, B.Smelt{7n, 5n, 0n, 10, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{1n, 3n, 0n, 29, 0n}, B.Still{}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 15n, 12n], [225n, 45n], 15n, True{}, False{}}

def f1k53a_00_at180() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 1n, 2n, 2n}, B.Smelt{10n, 0n, 0n, 0, 1n}, B.Smelt{9n, 8n, 0n, 15, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 4n, 0n, 0, 3n}, B.Still{}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Silicon{}, 300647712, M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 15n, 12n], [262n, 0n], 0n, True{}, False{}}

def f1k53a_00_at225() -> B.State:
  B.State{[B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 1n, 1n, 2n, 2n}, B.Smelt{10n, 0n, 0n, 0, 1n}, B.Smelt{10n, 10n, 0n, 20, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{4n, 8n, 0n, 33, 3n}, B.Still{}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 15n, 12n], [300n, 15n], 5n, True{}, False{}}

def f1k53a_00_at270() -> B.State:
  B.State{[B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 6n, 1n, 2n, 2n}, B.Smelt{10n, 0n, 0n, 0, 1n}, B.Smelt{10n, 10n, 0n, 25, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{7n, 10n, 0n, 38, 3n}, B.Still{}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 488552672, M.Sand{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 15n, 12n], [284n, 30n], 10n, True{}, False{}}

def f1k53a_00_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 17n, B.Live{f1k53a_plant(), f1k53a_00_at270()}))):
  {==}

def f1k53a_00_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k53a_plant(), f1k53a_00_at225()}) == B.Live{f1k53a_plant(), f1k53a_00_at270()} : B.Live}:
  {==}

def f1k53a_00_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 17n), B.Live{f1k53a_plant(), f1k53a_00_at225()}))):
  Open.onward(45n, 17n, B.Live{f1k53a_plant(), f1k53a_00_at225()}, B.Live{f1k53a_plant(), f1k53a_00_at270()}, f1k53a_00_stage225(), f1k53a_00_from270())

def f1k53a_00_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k53a_plant(), f1k53a_00_at180()}) == B.Live{f1k53a_plant(), f1k53a_00_at225()} : B.Live}:
  {==}

def f1k53a_00_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 17n)), B.Live{f1k53a_plant(), f1k53a_00_at180()}))):
  Open.onward(45n, Nat.add(45n, 17n), B.Live{f1k53a_plant(), f1k53a_00_at180()}, B.Live{f1k53a_plant(), f1k53a_00_at225()}, f1k53a_00_stage180(), f1k53a_00_from225())

def f1k53a_00_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k53a_plant(), f1k53a_00_at135()}) == B.Live{f1k53a_plant(), f1k53a_00_at180()} : B.Live}:
  {==}

def f1k53a_00_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))), B.Live{f1k53a_plant(), f1k53a_00_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 17n)), B.Live{f1k53a_plant(), f1k53a_00_at135()}, B.Live{f1k53a_plant(), f1k53a_00_at180()}, f1k53a_00_stage135(), f1k53a_00_from180())

def f1k53a_00_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k53a_plant(), f1k53a_00_at90()}) == B.Live{f1k53a_plant(), f1k53a_00_at135()} : B.Live}:
  {==}

def f1k53a_00_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))), B.Live{f1k53a_plant(), f1k53a_00_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))), B.Live{f1k53a_plant(), f1k53a_00_at90()}, B.Live{f1k53a_plant(), f1k53a_00_at135()}, f1k53a_00_stage90(), f1k53a_00_from135())

def f1k53a_00_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k53a_plant(), f1k53a_00_at45()}) == B.Live{f1k53a_plant(), f1k53a_00_at90()} : B.Live}:
  {==}

def f1k53a_00_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))))), B.Live{f1k53a_plant(), f1k53a_00_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))), B.Live{f1k53a_plant(), f1k53a_00_at45()}, B.Live{f1k53a_plant(), f1k53a_00_at90()}, f1k53a_00_stage45(), f1k53a_00_from90())

def f1k53a_00_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k53a_plant(), f1k53a_00_at0()}) == B.Live{f1k53a_plant(), f1k53a_00_at45()} : B.Live}:
  {==}

def f1k53a_00_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k53a_plant(), f1k53a_00_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))))), B.Live{f1k53a_plant(), f1k53a_00_at0()}, B.Live{f1k53a_plant(), f1k53a_00_at45()}, f1k53a_00_stage0(), f1k53a_00_from45())

def f1k53a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k53a_plant(), f1k53a_00_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f1k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k53a_plant(), f1k53a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f1k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k53a_plant(), f1k53a_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f1k53a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k53a_00_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), Canon.fresh(f1k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k53a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7):
  Sure.open_sure(f1k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k53a_plant(), f1k53a_00_at0()}, f1k53a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k53a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f1k53a_00_from0())

def f2k53a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k53a_plant(), f1k53a_00_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f2k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k53a_plant()), f2k53a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f2k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k53a_plant()), f2k53a_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f2k53a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k53a_00_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), Canon.fresh(f2k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k53a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7):
  Sure.turned_sure(f2k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k53a_plant(), f1k53a_00_at0()}, f2k53a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k53a_flat(), f2k53a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f1k53a_00_from0())

# ---- f1k53a_01: a leak after 287 ticks. e5 at 2, 0 starts with True{}, e7 at 8, 0 starts with False{} ----

def f1k53a_01_at0() -> B.State:
  f1k53a_start(Open.turned(True{}), Open.turned(False{}))

def f1k53a_01_at45() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Held{Some{M.Sand{}}, 5n, False{}, 0n, 0n, 1n, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f1k53a_01_at90() -> B.State:
  B.State{[B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 1n, 1n, 0n}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Smelt{4n, 2n, 0n, 5, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f1k53a_01_at135() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 0n}, B.Smelt{10n, 2n, 0n, 24, 0n}, B.Smelt{7n, 5n, 0n, 10, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{1n, 3n, 0n, 29, 0n}, B.Still{}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 15n, 12n], [225n, 45n], 15n, True{}, False{}}

def f1k53a_01_at180() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 1n, 2n, 2n}, B.Smelt{10n, 0n, 0n, 0, 1n}, B.Smelt{9n, 8n, 0n, 15, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 4n, 0n, 0, 3n}, B.Still{}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Silicon{}, 300647712, M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 15n, 12n], [262n, 0n], 0n, True{}, False{}}

def f1k53a_01_at225() -> B.State:
  B.State{[B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 1n, 1n, 2n, 2n}, B.Smelt{10n, 0n, 0n, 0, 1n}, B.Smelt{10n, 10n, 0n, 20, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{4n, 8n, 0n, 33, 3n}, B.Still{}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 15n, 12n], [300n, 15n], 5n, True{}, False{}}

def f1k53a_01_at270() -> B.State:
  B.State{[B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 6n, 1n, 2n, 2n}, B.Smelt{10n, 0n, 0n, 0, 1n}, B.Smelt{10n, 10n, 0n, 25, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{7n, 10n, 0n, 38, 3n}, B.Still{}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 488552672, M.Sand{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 15n, 12n], [284n, 30n], 10n, True{}, False{}}

def f1k53a_01_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 17n, B.Live{f1k53a_plant(), f1k53a_01_at270()}))):
  {==}

def f1k53a_01_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k53a_plant(), f1k53a_01_at225()}) == B.Live{f1k53a_plant(), f1k53a_01_at270()} : B.Live}:
  {==}

def f1k53a_01_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 17n), B.Live{f1k53a_plant(), f1k53a_01_at225()}))):
  Open.onward(45n, 17n, B.Live{f1k53a_plant(), f1k53a_01_at225()}, B.Live{f1k53a_plant(), f1k53a_01_at270()}, f1k53a_01_stage225(), f1k53a_01_from270())

def f1k53a_01_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k53a_plant(), f1k53a_01_at180()}) == B.Live{f1k53a_plant(), f1k53a_01_at225()} : B.Live}:
  {==}

def f1k53a_01_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 17n)), B.Live{f1k53a_plant(), f1k53a_01_at180()}))):
  Open.onward(45n, Nat.add(45n, 17n), B.Live{f1k53a_plant(), f1k53a_01_at180()}, B.Live{f1k53a_plant(), f1k53a_01_at225()}, f1k53a_01_stage180(), f1k53a_01_from225())

def f1k53a_01_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k53a_plant(), f1k53a_01_at135()}) == B.Live{f1k53a_plant(), f1k53a_01_at180()} : B.Live}:
  {==}

def f1k53a_01_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))), B.Live{f1k53a_plant(), f1k53a_01_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 17n)), B.Live{f1k53a_plant(), f1k53a_01_at135()}, B.Live{f1k53a_plant(), f1k53a_01_at180()}, f1k53a_01_stage135(), f1k53a_01_from180())

def f1k53a_01_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k53a_plant(), f1k53a_01_at90()}) == B.Live{f1k53a_plant(), f1k53a_01_at135()} : B.Live}:
  {==}

def f1k53a_01_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))), B.Live{f1k53a_plant(), f1k53a_01_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))), B.Live{f1k53a_plant(), f1k53a_01_at90()}, B.Live{f1k53a_plant(), f1k53a_01_at135()}, f1k53a_01_stage90(), f1k53a_01_from135())

def f1k53a_01_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k53a_plant(), f1k53a_01_at45()}) == B.Live{f1k53a_plant(), f1k53a_01_at90()} : B.Live}:
  {==}

def f1k53a_01_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))))), B.Live{f1k53a_plant(), f1k53a_01_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))), B.Live{f1k53a_plant(), f1k53a_01_at45()}, B.Live{f1k53a_plant(), f1k53a_01_at90()}, f1k53a_01_stage45(), f1k53a_01_from90())

def f1k53a_01_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k53a_plant(), f1k53a_01_at0()}) == B.Live{f1k53a_plant(), f1k53a_01_at45()} : B.Live}:
  {==}

def f1k53a_01_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k53a_plant(), f1k53a_01_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))))), B.Live{f1k53a_plant(), f1k53a_01_at0()}, B.Live{f1k53a_plant(), f1k53a_01_at45()}, f1k53a_01_stage0(), f1k53a_01_from45())

def f1k53a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k53a_plant(), f1k53a_01_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k53a_plant(), f1k53a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f1k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k53a_plant(), f1k53a_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f1k53a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k53a_01_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), Canon.fresh(f1k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k53a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7):
  Sure.open_sure(f1k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k53a_plant(), f1k53a_01_at0()}, f1k53a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k53a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f1k53a_01_from0())

def f2k53a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k53a_plant(), f1k53a_01_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k53a_plant()), f2k53a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f2k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k53a_plant()), f2k53a_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f2k53a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k53a_01_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), Canon.fresh(f2k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k53a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7):
  Sure.turned_sure(f2k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k53a_plant(), f1k53a_01_at0()}, f2k53a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k53a_flat(), f2k53a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f1k53a_01_from0())

# ==== f1k53b: F1 K53 28 B GateUnder-End-Hub-Inert-GateUnder-Link ====

def f1k53b_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, B.bool_at(o, 1n), B.bool_at(o, 2n), B.bool_at(o, 3n), True{}, True{}, True{}, True{}, B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f1k53b_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{4n, Game.East{}}, B.Way{8n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{6n}, Some{9n}, Some{4n}, Some{12n}}}, B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{7n}, Some{5n}, Some{11n}}}, B.Hub{[B.Way{0n, Game.East{}}, B.Way{2n, Game.West{}}, B.Way{8n, Game.North{}}, B.Way{10n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{9n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{2n, Game.South{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.East{}}]}, B.Fixed{}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{1n, Game.South{}}, B.Way{4n, Game.West{}}, B.Way{6n, Game.East{}}]}, B.Track{43003360, False{}, Game.North{}, Some{3n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{2n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f1k53b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 4n, 0n, e0), Open.tile(B.Underflow{}, 8n, 0n, e1), Open.tile(B.Underflow{}, 2n, 0n, e2), Open.tile(B.Router{}, 3n, 0n, e3), Open.tile(B.Smelter{}, 6n, 0n, e4), Open.tile(B.Smelter{}, 0n, 0n, e5), Open.tile(B.Smelter{}, 9n, 0n, e6), Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e7), Open.tile(B.Node{}, 3n, 1n, e8), Open.phase(8n, 1n, None{}, e9)]}, [P.Inlet{3n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}], [Game.Link{3n, 1n}]}

def f1k53b_start(+c1: B.Cell, +c2: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, c1, c2, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f1k53b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k53b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k53b_plant(), f1k53b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e2))))} : B.Live}:
  {==}

def f2k53b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 5n, e0), Open.tile(B.Underflow{}, 0n, 2n, e1), Open.tile(B.Underflow{}, 0n, 8n, e2), Open.tile(B.Router{}, 0n, 7n, e3), Open.tile(B.Smelter{}, 0n, 3n, e4), Open.tile(B.Smelter{}, 0n, 9n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e7), Open.tile(B.Node{}, 1n, 7n, e8), Open.phase(1n, 2n, None{}, e9)]}, [P.Inlet{0n, 7n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 8n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}], [Game.Link{1n, 7n}]}

def f2k53b_start(+c1: B.Cell, +c2: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, c1, c2, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f2k53b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k53b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k53b_plant()), f2k53b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e2))))} : B.Live}:
  {==}

def f1k53b_flat() -> M.Yes(Turn.flat_plant(f1k53b_plant())):
  {==}

# ---- f1k53b_10: a leak after 287 ticks. e1 at 8, 0 starts with True{}, e2 at 2, 0 starts with False{} ----

def f1k53b_10_at0() -> B.State:
  f1k53b_start(Open.turned(True{}), Open.turned(False{}))

def f1k53b_10_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Held{Some{M.Sand{}}, 2n, False{}, 0n, 0n, 1n, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f1k53b_10_at90() -> B.State:
  B.State{[B.Smelt{6n, 1n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 1n, 1n, 0n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f1k53b_10_at135() -> B.State:
  B.State{[B.Smelt{10n, 2n, 0n, 23, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 0n}, B.Smelt{1n, 1n, 0n, 0, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{7n, 7n, 0n, 34, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [225n, 45n], 15n, True{}, False{}}

def f1k53b_10_at180() -> B.State:
  B.State{[B.Smelt{10n, 0n, 1n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 1n, 2n, 0n}, B.Smelt{2n, 4n, 0n, 35, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{9n, 10n, 0n, 39, 1n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 7n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [262n, 0n], 0n, True{}, False{}}

def f1k53b_10_at225() -> B.State:
  B.State{[B.Smelt{10n, 0n, 1n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 1n, 1n, 2n, 0n}, B.Smelt{4n, 5n, 1n, 0, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{9n, 9n, 0n, 4, 1n}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.One{M.Silicon{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [300n, 15n], 5n, True{}, False{}}

def f1k53b_10_at270() -> B.State:
  B.State{[B.Smelt{10n, 0n, 1n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 6n, 1n, 2n, 0n}, B.Smelt{6n, 9n, 1n, 5, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 8n, 1n, 9, 1n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Sand{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [284n, 30n], 10n, True{}, False{}}

def f1k53b_10_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 17n, B.Live{f1k53b_plant(), f1k53b_10_at270()}))):
  {==}

def f1k53b_10_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k53b_plant(), f1k53b_10_at225()}) == B.Live{f1k53b_plant(), f1k53b_10_at270()} : B.Live}:
  {==}

def f1k53b_10_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 17n), B.Live{f1k53b_plant(), f1k53b_10_at225()}))):
  Open.onward(45n, 17n, B.Live{f1k53b_plant(), f1k53b_10_at225()}, B.Live{f1k53b_plant(), f1k53b_10_at270()}, f1k53b_10_stage225(), f1k53b_10_from270())

def f1k53b_10_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k53b_plant(), f1k53b_10_at180()}) == B.Live{f1k53b_plant(), f1k53b_10_at225()} : B.Live}:
  {==}

def f1k53b_10_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 17n)), B.Live{f1k53b_plant(), f1k53b_10_at180()}))):
  Open.onward(45n, Nat.add(45n, 17n), B.Live{f1k53b_plant(), f1k53b_10_at180()}, B.Live{f1k53b_plant(), f1k53b_10_at225()}, f1k53b_10_stage180(), f1k53b_10_from225())

def f1k53b_10_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k53b_plant(), f1k53b_10_at135()}) == B.Live{f1k53b_plant(), f1k53b_10_at180()} : B.Live}:
  {==}

def f1k53b_10_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))), B.Live{f1k53b_plant(), f1k53b_10_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 17n)), B.Live{f1k53b_plant(), f1k53b_10_at135()}, B.Live{f1k53b_plant(), f1k53b_10_at180()}, f1k53b_10_stage135(), f1k53b_10_from180())

def f1k53b_10_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k53b_plant(), f1k53b_10_at90()}) == B.Live{f1k53b_plant(), f1k53b_10_at135()} : B.Live}:
  {==}

def f1k53b_10_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))), B.Live{f1k53b_plant(), f1k53b_10_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))), B.Live{f1k53b_plant(), f1k53b_10_at90()}, B.Live{f1k53b_plant(), f1k53b_10_at135()}, f1k53b_10_stage90(), f1k53b_10_from135())

def f1k53b_10_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k53b_plant(), f1k53b_10_at45()}) == B.Live{f1k53b_plant(), f1k53b_10_at90()} : B.Live}:
  {==}

def f1k53b_10_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))))), B.Live{f1k53b_plant(), f1k53b_10_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))), B.Live{f1k53b_plant(), f1k53b_10_at45()}, B.Live{f1k53b_plant(), f1k53b_10_at90()}, f1k53b_10_stage45(), f1k53b_10_from90())

def f1k53b_10_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k53b_plant(), f1k53b_10_at0()}) == B.Live{f1k53b_plant(), f1k53b_10_at45()} : B.Live}:
  {==}

def f1k53b_10_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k53b_plant(), f1k53b_10_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))))), B.Live{f1k53b_plant(), f1k53b_10_at0()}, B.Live{f1k53b_plant(), f1k53b_10_at45()}, f1k53b_10_stage0(), f1k53b_10_from45())

def f1k53b_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h2: {Open.half(Open.rot(e2)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k53b_plant(), f1k53b_10_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f1k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k53b_plant(), f1k53b_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e2), False{}, h2) : {Blank.e_Live(Canon.fresh(f1k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k53b_plant(), f1k53b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f1k53b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k53b_10_sure:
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
  for +h1: {Open.half(Open.rot(e1)) == True{} : Bool}
  for +h2: {Open.half(Open.rot(e2)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), Canon.fresh(f1k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53b_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k53b_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h2):
  Sure.open_sure(f1k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k53b_plant(), f1k53b_10_at0()}, f1k53b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k53b_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h2), f1k53b_10_from0())

def f2k53b_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h2: {OpenT.half(Open.rot(e2)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k53b_plant(), f1k53b_10_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f2k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k53b_plant()), f2k53b_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e2), False{}, h2) : {BlankN.e_Live(Canon.fresh(f2k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k53b_plant()), f2k53b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f2k53b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k53b_10_sure:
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
  for +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}
  for +h2: {OpenT.half(Open.rot(e2)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), Canon.fresh(f2k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53b_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k53b_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h2):
  Sure.turned_sure(f2k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k53b_plant(), f1k53b_10_at0()}, f2k53b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k53b_flat(), f2k53b_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h2), f1k53b_10_from0())

# ---- f1k53b_11: a leak after 287 ticks. e1 at 8, 0 starts with True{}, e2 at 2, 0 starts with True{} ----

def f1k53b_11_at0() -> B.State:
  f1k53b_start(Open.turned(True{}), Open.turned(True{}))

def f1k53b_11_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Held{Some{M.Sand{}}, 2n, False{}, 0n, 0n, 1n, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f1k53b_11_at90() -> B.State:
  B.State{[B.Smelt{6n, 1n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 1n, 1n, 0n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f1k53b_11_at135() -> B.State:
  B.State{[B.Smelt{10n, 2n, 0n, 23, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 0n}, B.Smelt{1n, 1n, 0n, 0, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{7n, 7n, 0n, 34, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [225n, 45n], 15n, True{}, False{}}

def f1k53b_11_at180() -> B.State:
  B.State{[B.Smelt{10n, 0n, 1n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 1n, 2n, 0n}, B.Smelt{2n, 4n, 0n, 35, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{9n, 10n, 0n, 39, 1n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 7n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [262n, 0n], 0n, True{}, False{}}

def f1k53b_11_at225() -> B.State:
  B.State{[B.Smelt{10n, 0n, 1n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 1n, 1n, 2n, 0n}, B.Smelt{4n, 5n, 1n, 0, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{9n, 9n, 0n, 4, 1n}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.One{M.Silicon{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [300n, 15n], 5n, True{}, False{}}

def f1k53b_11_at270() -> B.State:
  B.State{[B.Smelt{10n, 0n, 1n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 6n, 1n, 2n, 0n}, B.Smelt{6n, 9n, 1n, 5, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 8n, 1n, 9, 1n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Sand{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [284n, 30n], 10n, True{}, False{}}

def f1k53b_11_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 17n, B.Live{f1k53b_plant(), f1k53b_11_at270()}))):
  {==}

def f1k53b_11_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k53b_plant(), f1k53b_11_at225()}) == B.Live{f1k53b_plant(), f1k53b_11_at270()} : B.Live}:
  {==}

def f1k53b_11_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 17n), B.Live{f1k53b_plant(), f1k53b_11_at225()}))):
  Open.onward(45n, 17n, B.Live{f1k53b_plant(), f1k53b_11_at225()}, B.Live{f1k53b_plant(), f1k53b_11_at270()}, f1k53b_11_stage225(), f1k53b_11_from270())

def f1k53b_11_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k53b_plant(), f1k53b_11_at180()}) == B.Live{f1k53b_plant(), f1k53b_11_at225()} : B.Live}:
  {==}

def f1k53b_11_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 17n)), B.Live{f1k53b_plant(), f1k53b_11_at180()}))):
  Open.onward(45n, Nat.add(45n, 17n), B.Live{f1k53b_plant(), f1k53b_11_at180()}, B.Live{f1k53b_plant(), f1k53b_11_at225()}, f1k53b_11_stage180(), f1k53b_11_from225())

def f1k53b_11_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k53b_plant(), f1k53b_11_at135()}) == B.Live{f1k53b_plant(), f1k53b_11_at180()} : B.Live}:
  {==}

def f1k53b_11_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))), B.Live{f1k53b_plant(), f1k53b_11_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 17n)), B.Live{f1k53b_plant(), f1k53b_11_at135()}, B.Live{f1k53b_plant(), f1k53b_11_at180()}, f1k53b_11_stage135(), f1k53b_11_from180())

def f1k53b_11_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k53b_plant(), f1k53b_11_at90()}) == B.Live{f1k53b_plant(), f1k53b_11_at135()} : B.Live}:
  {==}

def f1k53b_11_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))), B.Live{f1k53b_plant(), f1k53b_11_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))), B.Live{f1k53b_plant(), f1k53b_11_at90()}, B.Live{f1k53b_plant(), f1k53b_11_at135()}, f1k53b_11_stage90(), f1k53b_11_from135())

def f1k53b_11_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k53b_plant(), f1k53b_11_at45()}) == B.Live{f1k53b_plant(), f1k53b_11_at90()} : B.Live}:
  {==}

def f1k53b_11_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))))), B.Live{f1k53b_plant(), f1k53b_11_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))), B.Live{f1k53b_plant(), f1k53b_11_at45()}, B.Live{f1k53b_plant(), f1k53b_11_at90()}, f1k53b_11_stage45(), f1k53b_11_from90())

def f1k53b_11_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k53b_plant(), f1k53b_11_at0()}) == B.Live{f1k53b_plant(), f1k53b_11_at45()} : B.Live}:
  {==}

def f1k53b_11_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k53b_plant(), f1k53b_11_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))))), B.Live{f1k53b_plant(), f1k53b_11_at0()}, B.Live{f1k53b_plant(), f1k53b_11_at45()}, f1k53b_11_stage0(), f1k53b_11_from45())

def f1k53b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h2: {Open.half(Open.rot(e2)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k53b_plant(), f1k53b_11_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f1k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k53b_plant(), f1k53b_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e2), True{}, h2) : {Blank.e_Live(Canon.fresh(f1k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k53b_plant(), f1k53b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f1k53b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k53b_11_sure:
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
  for +h1: {Open.half(Open.rot(e1)) == True{} : Bool}
  for +h2: {Open.half(Open.rot(e2)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), Canon.fresh(f1k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53b_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k53b_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h2):
  Sure.open_sure(f1k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k53b_plant(), f1k53b_11_at0()}, f1k53b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k53b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h2), f1k53b_11_from0())

def f2k53b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h2: {OpenT.half(Open.rot(e2)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k53b_plant(), f1k53b_11_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f2k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k53b_plant()), f2k53b_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e2), True{}, h2) : {BlankN.e_Live(Canon.fresh(f2k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k53b_plant()), f2k53b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f2k53b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k53b_11_sure:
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
  for +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}
  for +h2: {OpenT.half(Open.rot(e2)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), Canon.fresh(f2k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53b_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k53b_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h2):
  Sure.turned_sure(f2k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k53b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k53b_plant(), f1k53b_11_at0()}, f2k53b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k53b_flat(), f2k53b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h2), f1k53b_11_from0())

# ==== f1k54a: F1 K54 29 B GateUnder-End-Hub-Inert-GateOver-Link ====

def f1k54a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, True{}, B.bool_at(o, 4n), True{}, True{}, B.bool_at(o, 7n), B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f1k54a_plant() -> B.Plant:
  B.Plant{[B.Gate{B.Under{}, None{}, B.Four{Some{6n}, Some{9n}, Some{3n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{9n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{4n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.South{}}, B.Way{13n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{1n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Hub{[B.Way{1n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{10n, Game.South{}}]}, B.Gate{B.Over{}, None{}, B.Four{Some{7n}, Some{2n}, Some{5n}, Some{11n}}}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{0n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{6n, Game.East{}}]}, B.Track{43003360, False{}, Game.North{}, Some{7n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{8n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 15n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f1k54a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 8n, 0n, e0), Open.tile(B.Smelter{}, 4n, 0n, e1), Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e2), Open.tile(B.Smelter{}, 6n, 0n, e3), Open.tile(B.Node{}, 3n, 1n, e4), Open.tile(B.Smelter{}, 0n, 0n, e5), Open.tile(B.Smelter{}, 9n, 0n, e6), Open.tile(B.Router{}, 3n, 0n, e7), Open.tile(B.Overflow{}, 2n, 0n, e8), Open.phase(8n, 1n, None{}, e9)]}, [P.Inlet{3n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}], [Game.Link{3n, 1n}]}

def f1k54a_start(+c0: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f1k54a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k54a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k54a_plant(), f1k54a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f2k54a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 0n, 2n, e0), Open.tile(B.Smelter{}, 0n, 5n, e1), Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e2), Open.tile(B.Smelter{}, 0n, 3n, e3), Open.tile(B.Node{}, 1n, 7n, e4), Open.tile(B.Smelter{}, 0n, 9n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Router{}, 0n, 7n, e7), Open.tile(B.Overflow{}, 0n, 8n, e8), Open.phase(1n, 2n, None{}, e9)]}, [P.Inlet{0n, 7n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 8n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}, P.Outlet{1n, 8n, Game.East{}}], [Game.Link{1n, 7n}]}

def f2k54a_start(+c0: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f2k54a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k54a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k54a_plant()), f2k54a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f1k54a_flat() -> M.Yes(Turn.flat_plant(f1k54a_plant())):
  {==}

# ---- f1k54a_00: a leak after 157 ticks. e0 at 8, 0 starts with False{}, e8 at 2, 0 starts with False{} ----

def f1k54a_00_at0() -> B.State:
  f1k54a_start(Open.turned(False{}), Open.turned(False{}))

def f1k54a_00_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 1n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [75n, 15n], 5n, True{}, False{}}

def f1k54a_00_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 0n, 1n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n], [90n, 30n], 10n, True{}, False{}}

def f1k54a_00_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 0n, 1n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [105n, 45n], 15n, True{}, False{}}

def f1k54a_00_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k54a_plant(), f1k54a_00_at135()}))):
  {==}

def f1k54a_00_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k54a_plant(), f1k54a_00_at90()}) == B.Live{f1k54a_plant(), f1k54a_00_at135()} : B.Live}:
  {==}

def f1k54a_00_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k54a_plant(), f1k54a_00_at90()}))):
  Open.onward(45n, 22n, B.Live{f1k54a_plant(), f1k54a_00_at90()}, B.Live{f1k54a_plant(), f1k54a_00_at135()}, f1k54a_00_stage90(), f1k54a_00_from135())

def f1k54a_00_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k54a_plant(), f1k54a_00_at45()}) == B.Live{f1k54a_plant(), f1k54a_00_at90()} : B.Live}:
  {==}

def f1k54a_00_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k54a_plant(), f1k54a_00_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k54a_plant(), f1k54a_00_at45()}, B.Live{f1k54a_plant(), f1k54a_00_at90()}, f1k54a_00_stage45(), f1k54a_00_from90())

def f1k54a_00_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k54a_plant(), f1k54a_00_at0()}) == B.Live{f1k54a_plant(), f1k54a_00_at45()} : B.Live}:
  {==}

def f1k54a_00_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k54a_plant(), f1k54a_00_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k54a_plant(), f1k54a_00_at0()}, B.Live{f1k54a_plant(), f1k54a_00_at45()}, f1k54a_00_stage0(), f1k54a_00_from45())

def f1k54a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k54a_plant(), f1k54a_00_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f1k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k54a_plant(), f1k54a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f1k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k54a_plant(), f1k54a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f1k54a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k54a_00_sure:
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
  for +h0: {Open.half(Open.rot(e0)) == False{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f1k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k54a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f1k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k54a_plant(), f1k54a_00_at0()}, f1k54a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k54a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k54a_00_from0())

def f2k54a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k54a_plant(), f1k54a_00_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f2k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k54a_plant()), f2k54a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f2k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k54a_plant()), f2k54a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f2k54a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k54a_00_sure:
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
  for +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f2k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k54a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f2k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k54a_plant(), f1k54a_00_at0()}, f2k54a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k54a_flat(), f2k54a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k54a_00_from0())

# ---- f1k54a_01: a leak after 157 ticks. e0 at 8, 0 starts with False{}, e8 at 2, 0 starts with True{} ----

def f1k54a_01_at0() -> B.State:
  f1k54a_start(Open.turned(False{}), Open.turned(True{}))

def f1k54a_01_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 1n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [75n, 15n], 5n, True{}, False{}}

def f1k54a_01_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 0n, 1n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n], [90n, 30n], 10n, True{}, False{}}

def f1k54a_01_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 0n, 1n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [105n, 45n], 15n, True{}, False{}}

def f1k54a_01_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k54a_plant(), f1k54a_01_at135()}))):
  {==}

def f1k54a_01_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k54a_plant(), f1k54a_01_at90()}) == B.Live{f1k54a_plant(), f1k54a_01_at135()} : B.Live}:
  {==}

def f1k54a_01_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k54a_plant(), f1k54a_01_at90()}))):
  Open.onward(45n, 22n, B.Live{f1k54a_plant(), f1k54a_01_at90()}, B.Live{f1k54a_plant(), f1k54a_01_at135()}, f1k54a_01_stage90(), f1k54a_01_from135())

def f1k54a_01_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k54a_plant(), f1k54a_01_at45()}) == B.Live{f1k54a_plant(), f1k54a_01_at90()} : B.Live}:
  {==}

def f1k54a_01_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k54a_plant(), f1k54a_01_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k54a_plant(), f1k54a_01_at45()}, B.Live{f1k54a_plant(), f1k54a_01_at90()}, f1k54a_01_stage45(), f1k54a_01_from90())

def f1k54a_01_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k54a_plant(), f1k54a_01_at0()}) == B.Live{f1k54a_plant(), f1k54a_01_at45()} : B.Live}:
  {==}

def f1k54a_01_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k54a_plant(), f1k54a_01_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k54a_plant(), f1k54a_01_at0()}, B.Live{f1k54a_plant(), f1k54a_01_at45()}, f1k54a_01_stage0(), f1k54a_01_from45())

def f1k54a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k54a_plant(), f1k54a_01_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f1k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k54a_plant(), f1k54a_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f1k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k54a_plant(), f1k54a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f1k54a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k54a_01_sure:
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
  for +h0: {Open.half(Open.rot(e0)) == False{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f1k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k54a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f1k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k54a_plant(), f1k54a_01_at0()}, f1k54a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k54a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k54a_01_from0())

def f2k54a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k54a_plant(), f1k54a_01_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f2k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k54a_plant()), f2k54a_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f2k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k54a_plant()), f2k54a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f2k54a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k54a_01_sure:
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
  for +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f2k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k54a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f2k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k54a_plant(), f1k54a_01_at0()}, f2k54a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k54a_flat(), f2k54a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k54a_01_from0())

# ---- f1k54a_10: a leak after 157 ticks. e0 at 8, 0 starts with True{}, e8 at 2, 0 starts with False{} ----

def f1k54a_10_at0() -> B.State:
  f1k54a_start(Open.turned(True{}), Open.turned(False{}))

def f1k54a_10_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 1n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [75n, 15n], 5n, True{}, False{}}

def f1k54a_10_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 0n, 1n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n], [90n, 30n], 10n, True{}, False{}}

def f1k54a_10_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 0n, 1n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [105n, 45n], 15n, True{}, False{}}

def f1k54a_10_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k54a_plant(), f1k54a_10_at135()}))):
  {==}

def f1k54a_10_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k54a_plant(), f1k54a_10_at90()}) == B.Live{f1k54a_plant(), f1k54a_10_at135()} : B.Live}:
  {==}

def f1k54a_10_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k54a_plant(), f1k54a_10_at90()}))):
  Open.onward(45n, 22n, B.Live{f1k54a_plant(), f1k54a_10_at90()}, B.Live{f1k54a_plant(), f1k54a_10_at135()}, f1k54a_10_stage90(), f1k54a_10_from135())

def f1k54a_10_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k54a_plant(), f1k54a_10_at45()}) == B.Live{f1k54a_plant(), f1k54a_10_at90()} : B.Live}:
  {==}

def f1k54a_10_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k54a_plant(), f1k54a_10_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k54a_plant(), f1k54a_10_at45()}, B.Live{f1k54a_plant(), f1k54a_10_at90()}, f1k54a_10_stage45(), f1k54a_10_from90())

def f1k54a_10_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k54a_plant(), f1k54a_10_at0()}) == B.Live{f1k54a_plant(), f1k54a_10_at45()} : B.Live}:
  {==}

def f1k54a_10_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k54a_plant(), f1k54a_10_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k54a_plant(), f1k54a_10_at0()}, B.Live{f1k54a_plant(), f1k54a_10_at45()}, f1k54a_10_stage0(), f1k54a_10_from45())

def f1k54a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k54a_plant(), f1k54a_10_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f1k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k54a_plant(), f1k54a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f1k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k54a_plant(), f1k54a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f1k54a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k54a_10_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f1k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k54a_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f1k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k54a_plant(), f1k54a_10_at0()}, f1k54a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k54a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k54a_10_from0())

def f2k54a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k54a_plant(), f1k54a_10_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f2k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k54a_plant()), f2k54a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f2k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k54a_plant()), f2k54a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f2k54a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k54a_10_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f2k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k54a_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f2k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k54a_plant(), f1k54a_10_at0()}, f2k54a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k54a_flat(), f2k54a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k54a_10_from0())

# ---- f1k54a_11: a leak after 157 ticks. e0 at 8, 0 starts with True{}, e8 at 2, 0 starts with True{} ----

def f1k54a_11_at0() -> B.State:
  f1k54a_start(Open.turned(True{}), Open.turned(True{}))

def f1k54a_11_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 1n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [75n, 15n], 5n, True{}, False{}}

def f1k54a_11_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 0n, 1n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n], [90n, 30n], 10n, True{}, False{}}

def f1k54a_11_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 0n, 1n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [105n, 45n], 15n, True{}, False{}}

def f1k54a_11_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k54a_plant(), f1k54a_11_at135()}))):
  {==}

def f1k54a_11_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k54a_plant(), f1k54a_11_at90()}) == B.Live{f1k54a_plant(), f1k54a_11_at135()} : B.Live}:
  {==}

def f1k54a_11_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k54a_plant(), f1k54a_11_at90()}))):
  Open.onward(45n, 22n, B.Live{f1k54a_plant(), f1k54a_11_at90()}, B.Live{f1k54a_plant(), f1k54a_11_at135()}, f1k54a_11_stage90(), f1k54a_11_from135())

def f1k54a_11_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k54a_plant(), f1k54a_11_at45()}) == B.Live{f1k54a_plant(), f1k54a_11_at90()} : B.Live}:
  {==}

def f1k54a_11_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k54a_plant(), f1k54a_11_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k54a_plant(), f1k54a_11_at45()}, B.Live{f1k54a_plant(), f1k54a_11_at90()}, f1k54a_11_stage45(), f1k54a_11_from90())

def f1k54a_11_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k54a_plant(), f1k54a_11_at0()}) == B.Live{f1k54a_plant(), f1k54a_11_at45()} : B.Live}:
  {==}

def f1k54a_11_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k54a_plant(), f1k54a_11_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k54a_plant(), f1k54a_11_at0()}, B.Live{f1k54a_plant(), f1k54a_11_at45()}, f1k54a_11_stage0(), f1k54a_11_from45())

def f1k54a_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k54a_plant(), f1k54a_11_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f1k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k54a_plant(), f1k54a_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f1k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k54a_plant(), f1k54a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f1k54a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k54a_11_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f1k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k54a_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f1k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k54a_plant(), f1k54a_11_at0()}, f1k54a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k54a_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k54a_11_from0())

def f2k54a_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k54a_plant(), f1k54a_11_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f2k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k54a_plant()), f2k54a_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f2k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k54a_plant()), f2k54a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f2k54a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k54a_11_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f2k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k54a_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f2k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k54a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k54a_plant(), f1k54a_11_at0()}, f2k54a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k54a_flat(), f2k54a_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k54a_11_from0())

# ==== f1k55a: F1 K55 29 B GateUnder-End-Hub-Inert-GateUnder-Link ====

def f1k55a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, B.bool_at(o, 1n), True{}, True{}, True{}, B.bool_at(o, 5n), True{}, B.bool_at(o, 7n), True{}, B.bool_at(o, 9n), B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f1k55a_plant() -> B.Plant:
  B.Plant{[B.Span{True{}, True{}, Some{B.Way{6n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{4n, Game.West{}}, B.Way{5n, Game.South{}}, B.Way{9n, Game.East{}}, B.Way{13n, Game.North{}}]}, B.Hub{[B.Way{2n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{9n, Game.North{}}, B.Way{10n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.West{}}, B.Way{7n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{5n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{1n}, Some{0n}, Some{4n}, Some{11n}}}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{3n, Game.East{}}, B.Way{7n, Game.South{}}, B.Way{8n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{6n}, Some{8n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.West{}}, B.Way{6n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Fixed{}, B.Track{43003360, False{}, Game.North{}, Some{1n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{5n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 15n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f1k55a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e0), Open.tile(B.Router{}, 3n, 0n, e1), Open.tile(B.Smelter{}, 4n, 0n, e2), Open.tile(B.Smelter{}, 9n, 0n, e3), Open.tile(B.Smelter{}, 0n, 0n, e4), Open.tile(B.Underflow{}, 2n, 0n, e5), Open.phase(8n, 1n, None{}, e6), Open.tile(B.Underflow{}, 8n, 0n, e7), Open.tile(B.Smelter{}, 6n, 0n, e8), Open.tile(B.Node{}, 3n, 1n, e9)]}, [P.Inlet{3n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}], [Game.Link{3n, 1n}]}

def f1k55a_start(+c5: B.Cell, +c7: B.Cell) -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c7, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f1k55a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k55a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k55a_plant(), f1k55a_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), Blank.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f2k55a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e0), Open.tile(B.Router{}, 0n, 7n, e1), Open.tile(B.Smelter{}, 0n, 5n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.tile(B.Smelter{}, 0n, 9n, e4), Open.tile(B.Underflow{}, 0n, 8n, e5), Open.phase(1n, 2n, None{}, e6), Open.tile(B.Underflow{}, 0n, 2n, e7), Open.tile(B.Smelter{}, 0n, 3n, e8), Open.tile(B.Node{}, 1n, 7n, e9)]}, [P.Inlet{0n, 7n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 8n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}, P.Outlet{1n, 8n, Game.East{}}], [Game.Link{1n, 7n}]}

def f2k55a_start(+c5: B.Cell, +c7: B.Cell) -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c7, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f2k55a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k55a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k55a_plant()), f2k55a_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), BlankN.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f1k55a_flat() -> M.Yes(Turn.flat_plant(f1k55a_plant())):
  {==}

# ---- f1k55a_00: a leak after 287 ticks. e5 at 2, 0 starts with False{}, e7 at 8, 0 starts with False{} ----

def f1k55a_00_at0() -> B.State:
  f1k55a_start(Open.turned(False{}), Open.turned(False{}))

def f1k55a_00_at45() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Held{Some{M.Sand{}}, 5n, False{}, 0n, 0n, 1n, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [75n, 15n], 5n, True{}, False{}}

def f1k55a_00_at90() -> B.State:
  B.State{[B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 1n, 1n, 0n}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Smelt{4n, 2n, 0n, 5, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 17n, 16n], [90n, 30n], 10n, True{}, False{}}

def f1k55a_00_at135() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 0n}, B.Smelt{10n, 2n, 0n, 24, 0n}, B.Smelt{7n, 5n, 0n, 10, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{1n, 3n, 0n, 29, 0n}, B.Still{}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 17n, 16n, 12n], [225n, 45n], 15n, True{}, False{}}

def f1k55a_00_at180() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 1n, 2n, 2n}, B.Smelt{10n, 0n, 0n, 0, 1n}, B.Smelt{9n, 8n, 0n, 15, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 4n, 0n, 0, 3n}, B.Still{}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Silicon{}, 300647712, M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 17n, 16n, 12n], [262n, 0n], 0n, True{}, False{}}

def f1k55a_00_at225() -> B.State:
  B.State{[B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 1n, 1n, 2n, 2n}, B.Smelt{10n, 0n, 0n, 0, 1n}, B.Smelt{10n, 10n, 0n, 20, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{4n, 8n, 0n, 33, 3n}, B.Still{}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 17n, 16n, 12n], [300n, 15n], 5n, True{}, False{}}

def f1k55a_00_at270() -> B.State:
  B.State{[B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 6n, 1n, 2n, 2n}, B.Smelt{10n, 0n, 0n, 0, 1n}, B.Smelt{10n, 10n, 0n, 25, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{7n, 10n, 0n, 38, 3n}, B.Still{}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 488552672, M.Sand{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 17n, 16n, 12n], [284n, 30n], 10n, True{}, False{}}

def f1k55a_00_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 17n, B.Live{f1k55a_plant(), f1k55a_00_at270()}))):
  {==}

def f1k55a_00_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k55a_plant(), f1k55a_00_at225()}) == B.Live{f1k55a_plant(), f1k55a_00_at270()} : B.Live}:
  {==}

def f1k55a_00_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 17n), B.Live{f1k55a_plant(), f1k55a_00_at225()}))):
  Open.onward(45n, 17n, B.Live{f1k55a_plant(), f1k55a_00_at225()}, B.Live{f1k55a_plant(), f1k55a_00_at270()}, f1k55a_00_stage225(), f1k55a_00_from270())

def f1k55a_00_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k55a_plant(), f1k55a_00_at180()}) == B.Live{f1k55a_plant(), f1k55a_00_at225()} : B.Live}:
  {==}

def f1k55a_00_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 17n)), B.Live{f1k55a_plant(), f1k55a_00_at180()}))):
  Open.onward(45n, Nat.add(45n, 17n), B.Live{f1k55a_plant(), f1k55a_00_at180()}, B.Live{f1k55a_plant(), f1k55a_00_at225()}, f1k55a_00_stage180(), f1k55a_00_from225())

def f1k55a_00_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k55a_plant(), f1k55a_00_at135()}) == B.Live{f1k55a_plant(), f1k55a_00_at180()} : B.Live}:
  {==}

def f1k55a_00_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))), B.Live{f1k55a_plant(), f1k55a_00_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 17n)), B.Live{f1k55a_plant(), f1k55a_00_at135()}, B.Live{f1k55a_plant(), f1k55a_00_at180()}, f1k55a_00_stage135(), f1k55a_00_from180())

def f1k55a_00_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k55a_plant(), f1k55a_00_at90()}) == B.Live{f1k55a_plant(), f1k55a_00_at135()} : B.Live}:
  {==}

def f1k55a_00_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))), B.Live{f1k55a_plant(), f1k55a_00_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))), B.Live{f1k55a_plant(), f1k55a_00_at90()}, B.Live{f1k55a_plant(), f1k55a_00_at135()}, f1k55a_00_stage90(), f1k55a_00_from135())

def f1k55a_00_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k55a_plant(), f1k55a_00_at45()}) == B.Live{f1k55a_plant(), f1k55a_00_at90()} : B.Live}:
  {==}

def f1k55a_00_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))))), B.Live{f1k55a_plant(), f1k55a_00_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))), B.Live{f1k55a_plant(), f1k55a_00_at45()}, B.Live{f1k55a_plant(), f1k55a_00_at90()}, f1k55a_00_stage45(), f1k55a_00_from90())

def f1k55a_00_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k55a_plant(), f1k55a_00_at0()}) == B.Live{f1k55a_plant(), f1k55a_00_at45()} : B.Live}:
  {==}

def f1k55a_00_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k55a_plant(), f1k55a_00_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))))), B.Live{f1k55a_plant(), f1k55a_00_at0()}, B.Live{f1k55a_plant(), f1k55a_00_at45()}, f1k55a_00_stage0(), f1k55a_00_from45())

def f1k55a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k55a_plant(), f1k55a_00_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f1k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k55a_plant(), f1k55a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f1k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k55a_plant(), f1k55a_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f1k55a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k55a_00_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), Canon.fresh(f1k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k55a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7):
  Sure.open_sure(f1k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k55a_plant(), f1k55a_00_at0()}, f1k55a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k55a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f1k55a_00_from0())

def f2k55a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k55a_plant(), f1k55a_00_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f2k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k55a_plant()), f2k55a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f2k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k55a_plant()), f2k55a_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f2k55a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k55a_00_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), Canon.fresh(f2k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k55a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7):
  Sure.turned_sure(f2k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k55a_plant(), f1k55a_00_at0()}, f2k55a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k55a_flat(), f2k55a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f1k55a_00_from0())

# ---- f1k55a_01: a leak after 287 ticks. e5 at 2, 0 starts with True{}, e7 at 8, 0 starts with False{} ----

def f1k55a_01_at0() -> B.State:
  f1k55a_start(Open.turned(True{}), Open.turned(False{}))

def f1k55a_01_at45() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Held{Some{M.Sand{}}, 5n, False{}, 0n, 0n, 1n, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [75n, 15n], 5n, True{}, False{}}

def f1k55a_01_at90() -> B.State:
  B.State{[B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 1n, 1n, 0n}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Smelt{4n, 2n, 0n, 5, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 17n, 16n], [90n, 30n], 10n, True{}, False{}}

def f1k55a_01_at135() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 0n}, B.Smelt{10n, 2n, 0n, 24, 0n}, B.Smelt{7n, 5n, 0n, 10, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{1n, 3n, 0n, 29, 0n}, B.Still{}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 17n, 16n, 12n], [225n, 45n], 15n, True{}, False{}}

def f1k55a_01_at180() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 1n, 2n, 2n}, B.Smelt{10n, 0n, 0n, 0, 1n}, B.Smelt{9n, 8n, 0n, 15, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 4n, 0n, 0, 3n}, B.Still{}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Silicon{}, 300647712, M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 17n, 16n, 12n], [262n, 0n], 0n, True{}, False{}}

def f1k55a_01_at225() -> B.State:
  B.State{[B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 1n, 1n, 2n, 2n}, B.Smelt{10n, 0n, 0n, 0, 1n}, B.Smelt{10n, 10n, 0n, 20, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{4n, 8n, 0n, 33, 3n}, B.Still{}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 17n, 16n, 12n], [300n, 15n], 5n, True{}, False{}}

def f1k55a_01_at270() -> B.State:
  B.State{[B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 6n, 1n, 2n, 2n}, B.Smelt{10n, 0n, 0n, 0, 1n}, B.Smelt{10n, 10n, 0n, 25, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{7n, 10n, 0n, 38, 3n}, B.Still{}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 488552672, M.Sand{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 17n, 16n, 12n], [284n, 30n], 10n, True{}, False{}}

def f1k55a_01_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 17n, B.Live{f1k55a_plant(), f1k55a_01_at270()}))):
  {==}

def f1k55a_01_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k55a_plant(), f1k55a_01_at225()}) == B.Live{f1k55a_plant(), f1k55a_01_at270()} : B.Live}:
  {==}

def f1k55a_01_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 17n), B.Live{f1k55a_plant(), f1k55a_01_at225()}))):
  Open.onward(45n, 17n, B.Live{f1k55a_plant(), f1k55a_01_at225()}, B.Live{f1k55a_plant(), f1k55a_01_at270()}, f1k55a_01_stage225(), f1k55a_01_from270())

def f1k55a_01_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k55a_plant(), f1k55a_01_at180()}) == B.Live{f1k55a_plant(), f1k55a_01_at225()} : B.Live}:
  {==}

def f1k55a_01_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 17n)), B.Live{f1k55a_plant(), f1k55a_01_at180()}))):
  Open.onward(45n, Nat.add(45n, 17n), B.Live{f1k55a_plant(), f1k55a_01_at180()}, B.Live{f1k55a_plant(), f1k55a_01_at225()}, f1k55a_01_stage180(), f1k55a_01_from225())

def f1k55a_01_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k55a_plant(), f1k55a_01_at135()}) == B.Live{f1k55a_plant(), f1k55a_01_at180()} : B.Live}:
  {==}

def f1k55a_01_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))), B.Live{f1k55a_plant(), f1k55a_01_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 17n)), B.Live{f1k55a_plant(), f1k55a_01_at135()}, B.Live{f1k55a_plant(), f1k55a_01_at180()}, f1k55a_01_stage135(), f1k55a_01_from180())

def f1k55a_01_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k55a_plant(), f1k55a_01_at90()}) == B.Live{f1k55a_plant(), f1k55a_01_at135()} : B.Live}:
  {==}

def f1k55a_01_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))), B.Live{f1k55a_plant(), f1k55a_01_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))), B.Live{f1k55a_plant(), f1k55a_01_at90()}, B.Live{f1k55a_plant(), f1k55a_01_at135()}, f1k55a_01_stage90(), f1k55a_01_from135())

def f1k55a_01_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k55a_plant(), f1k55a_01_at45()}) == B.Live{f1k55a_plant(), f1k55a_01_at90()} : B.Live}:
  {==}

def f1k55a_01_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))))), B.Live{f1k55a_plant(), f1k55a_01_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))), B.Live{f1k55a_plant(), f1k55a_01_at45()}, B.Live{f1k55a_plant(), f1k55a_01_at90()}, f1k55a_01_stage45(), f1k55a_01_from90())

def f1k55a_01_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k55a_plant(), f1k55a_01_at0()}) == B.Live{f1k55a_plant(), f1k55a_01_at45()} : B.Live}:
  {==}

def f1k55a_01_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k55a_plant(), f1k55a_01_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))))), B.Live{f1k55a_plant(), f1k55a_01_at0()}, B.Live{f1k55a_plant(), f1k55a_01_at45()}, f1k55a_01_stage0(), f1k55a_01_from45())

def f1k55a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k55a_plant(), f1k55a_01_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k55a_plant(), f1k55a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f1k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k55a_plant(), f1k55a_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f1k55a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k55a_01_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), Canon.fresh(f1k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k55a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7):
  Sure.open_sure(f1k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k55a_plant(), f1k55a_01_at0()}, f1k55a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k55a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f1k55a_01_from0())

def f2k55a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k55a_plant(), f1k55a_01_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k55a_plant()), f2k55a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f2k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k55a_plant()), f2k55a_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f2k55a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k55a_01_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), Canon.fresh(f2k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k55a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7):
  Sure.turned_sure(f2k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k55a_plant(), f1k55a_01_at0()}, f2k55a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k55a_flat(), f2k55a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f1k55a_01_from0())

# ==== f1k55b: F1 K55 29 B GateUnder-End-Hub-Inert-GateUnder-Link ====

def f1k55b_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, B.bool_at(o, 1n), B.bool_at(o, 2n), B.bool_at(o, 3n), True{}, True{}, True{}, True{}, B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f1k55b_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{4n, Game.East{}}, B.Way{8n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{6n}, Some{9n}, Some{4n}, Some{12n}}}, B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{7n}, Some{5n}, Some{11n}}}, B.Hub{[B.Way{0n, Game.East{}}, B.Way{2n, Game.West{}}, B.Way{8n, Game.North{}}, B.Way{10n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{9n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{2n, Game.South{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.East{}}, B.Way{13n, Game.North{}}]}, B.Fixed{}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{1n, Game.South{}}, B.Way{4n, Game.West{}}, B.Way{6n, Game.East{}}]}, B.Track{43003360, False{}, Game.North{}, Some{3n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{2n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 15n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f1k55b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 4n, 0n, e0), Open.tile(B.Underflow{}, 8n, 0n, e1), Open.tile(B.Underflow{}, 2n, 0n, e2), Open.tile(B.Router{}, 3n, 0n, e3), Open.tile(B.Smelter{}, 6n, 0n, e4), Open.tile(B.Smelter{}, 0n, 0n, e5), Open.tile(B.Smelter{}, 9n, 0n, e6), Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e7), Open.tile(B.Node{}, 3n, 1n, e8), Open.phase(8n, 1n, None{}, e9)]}, [P.Inlet{3n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}], [Game.Link{3n, 1n}]}

def f1k55b_start(+c1: B.Cell, +c2: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, c1, c2, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f1k55b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k55b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k55b_plant(), f1k55b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e2))))} : B.Live}:
  {==}

def f2k55b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 5n, e0), Open.tile(B.Underflow{}, 0n, 2n, e1), Open.tile(B.Underflow{}, 0n, 8n, e2), Open.tile(B.Router{}, 0n, 7n, e3), Open.tile(B.Smelter{}, 0n, 3n, e4), Open.tile(B.Smelter{}, 0n, 9n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e7), Open.tile(B.Node{}, 1n, 7n, e8), Open.phase(1n, 2n, None{}, e9)]}, [P.Inlet{0n, 7n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 8n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}, P.Outlet{1n, 8n, Game.East{}}], [Game.Link{1n, 7n}]}

def f2k55b_start(+c1: B.Cell, +c2: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, c1, c2, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f2k55b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k55b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k55b_plant()), f2k55b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e2))))} : B.Live}:
  {==}

def f1k55b_flat() -> M.Yes(Turn.flat_plant(f1k55b_plant())):
  {==}

# ---- f1k55b_10: a leak after 287 ticks. e1 at 8, 0 starts with True{}, e2 at 2, 0 starts with False{} ----

def f1k55b_10_at0() -> B.State:
  f1k55b_start(Open.turned(True{}), Open.turned(False{}))

def f1k55b_10_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Held{Some{M.Sand{}}, 2n, False{}, 0n, 0n, 1n, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [75n, 15n], 5n, True{}, False{}}

def f1k55b_10_at90() -> B.State:
  B.State{[B.Smelt{6n, 1n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 1n, 1n, 0n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n], [90n, 30n], 10n, True{}, False{}}

def f1k55b_10_at135() -> B.State:
  B.State{[B.Smelt{10n, 2n, 0n, 23, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 0n}, B.Smelt{1n, 1n, 0n, 0, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{7n, 7n, 0n, 34, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [225n, 45n], 15n, True{}, False{}}

def f1k55b_10_at180() -> B.State:
  B.State{[B.Smelt{10n, 0n, 1n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 1n, 2n, 0n}, B.Smelt{2n, 4n, 0n, 35, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{9n, 10n, 0n, 39, 1n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 7n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [262n, 0n], 0n, True{}, False{}}

def f1k55b_10_at225() -> B.State:
  B.State{[B.Smelt{10n, 0n, 1n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 1n, 1n, 2n, 0n}, B.Smelt{4n, 5n, 1n, 0, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{9n, 9n, 0n, 4, 1n}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.One{M.Silicon{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [300n, 15n], 5n, True{}, False{}}

def f1k55b_10_at270() -> B.State:
  B.State{[B.Smelt{10n, 0n, 1n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 6n, 1n, 2n, 0n}, B.Smelt{6n, 9n, 1n, 5, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 8n, 1n, 9, 1n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Sand{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [284n, 30n], 10n, True{}, False{}}

def f1k55b_10_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 17n, B.Live{f1k55b_plant(), f1k55b_10_at270()}))):
  {==}

def f1k55b_10_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k55b_plant(), f1k55b_10_at225()}) == B.Live{f1k55b_plant(), f1k55b_10_at270()} : B.Live}:
  {==}

def f1k55b_10_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 17n), B.Live{f1k55b_plant(), f1k55b_10_at225()}))):
  Open.onward(45n, 17n, B.Live{f1k55b_plant(), f1k55b_10_at225()}, B.Live{f1k55b_plant(), f1k55b_10_at270()}, f1k55b_10_stage225(), f1k55b_10_from270())

def f1k55b_10_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k55b_plant(), f1k55b_10_at180()}) == B.Live{f1k55b_plant(), f1k55b_10_at225()} : B.Live}:
  {==}

def f1k55b_10_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 17n)), B.Live{f1k55b_plant(), f1k55b_10_at180()}))):
  Open.onward(45n, Nat.add(45n, 17n), B.Live{f1k55b_plant(), f1k55b_10_at180()}, B.Live{f1k55b_plant(), f1k55b_10_at225()}, f1k55b_10_stage180(), f1k55b_10_from225())

def f1k55b_10_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k55b_plant(), f1k55b_10_at135()}) == B.Live{f1k55b_plant(), f1k55b_10_at180()} : B.Live}:
  {==}

def f1k55b_10_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))), B.Live{f1k55b_plant(), f1k55b_10_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 17n)), B.Live{f1k55b_plant(), f1k55b_10_at135()}, B.Live{f1k55b_plant(), f1k55b_10_at180()}, f1k55b_10_stage135(), f1k55b_10_from180())

def f1k55b_10_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k55b_plant(), f1k55b_10_at90()}) == B.Live{f1k55b_plant(), f1k55b_10_at135()} : B.Live}:
  {==}

def f1k55b_10_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))), B.Live{f1k55b_plant(), f1k55b_10_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))), B.Live{f1k55b_plant(), f1k55b_10_at90()}, B.Live{f1k55b_plant(), f1k55b_10_at135()}, f1k55b_10_stage90(), f1k55b_10_from135())

def f1k55b_10_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k55b_plant(), f1k55b_10_at45()}) == B.Live{f1k55b_plant(), f1k55b_10_at90()} : B.Live}:
  {==}

def f1k55b_10_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))))), B.Live{f1k55b_plant(), f1k55b_10_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))), B.Live{f1k55b_plant(), f1k55b_10_at45()}, B.Live{f1k55b_plant(), f1k55b_10_at90()}, f1k55b_10_stage45(), f1k55b_10_from90())

def f1k55b_10_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k55b_plant(), f1k55b_10_at0()}) == B.Live{f1k55b_plant(), f1k55b_10_at45()} : B.Live}:
  {==}

def f1k55b_10_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k55b_plant(), f1k55b_10_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))))), B.Live{f1k55b_plant(), f1k55b_10_at0()}, B.Live{f1k55b_plant(), f1k55b_10_at45()}, f1k55b_10_stage0(), f1k55b_10_from45())

def f1k55b_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h2: {Open.half(Open.rot(e2)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k55b_plant(), f1k55b_10_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f1k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k55b_plant(), f1k55b_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e2), False{}, h2) : {Blank.e_Live(Canon.fresh(f1k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k55b_plant(), f1k55b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f1k55b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k55b_10_sure:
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
  for +h1: {Open.half(Open.rot(e1)) == True{} : Bool}
  for +h2: {Open.half(Open.rot(e2)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), Canon.fresh(f1k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55b_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k55b_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h2):
  Sure.open_sure(f1k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k55b_plant(), f1k55b_10_at0()}, f1k55b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k55b_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h2), f1k55b_10_from0())

def f2k55b_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h2: {OpenT.half(Open.rot(e2)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k55b_plant(), f1k55b_10_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f2k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k55b_plant()), f2k55b_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e2), False{}, h2) : {BlankN.e_Live(Canon.fresh(f2k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k55b_plant()), f2k55b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f2k55b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k55b_10_sure:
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
  for +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}
  for +h2: {OpenT.half(Open.rot(e2)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), Canon.fresh(f2k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55b_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k55b_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h2):
  Sure.turned_sure(f2k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k55b_plant(), f1k55b_10_at0()}, f2k55b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k55b_flat(), f2k55b_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h2), f1k55b_10_from0())

# ---- f1k55b_11: a leak after 287 ticks. e1 at 8, 0 starts with True{}, e2 at 2, 0 starts with True{} ----

def f1k55b_11_at0() -> B.State:
  f1k55b_start(Open.turned(True{}), Open.turned(True{}))

def f1k55b_11_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Held{Some{M.Sand{}}, 2n, False{}, 0n, 0n, 1n, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [75n, 15n], 5n, True{}, False{}}

def f1k55b_11_at90() -> B.State:
  B.State{[B.Smelt{6n, 1n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 1n, 1n, 0n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n], [90n, 30n], 10n, True{}, False{}}

def f1k55b_11_at135() -> B.State:
  B.State{[B.Smelt{10n, 2n, 0n, 23, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 0n}, B.Smelt{1n, 1n, 0n, 0, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{7n, 7n, 0n, 34, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [225n, 45n], 15n, True{}, False{}}

def f1k55b_11_at180() -> B.State:
  B.State{[B.Smelt{10n, 0n, 1n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 1n, 2n, 0n}, B.Smelt{2n, 4n, 0n, 35, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{9n, 10n, 0n, 39, 1n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 7n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [262n, 0n], 0n, True{}, False{}}

def f1k55b_11_at225() -> B.State:
  B.State{[B.Smelt{10n, 0n, 1n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 1n, 1n, 2n, 0n}, B.Smelt{4n, 5n, 1n, 0, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{9n, 9n, 0n, 4, 1n}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.One{M.Silicon{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [300n, 15n], 5n, True{}, False{}}

def f1k55b_11_at270() -> B.State:
  B.State{[B.Smelt{10n, 0n, 1n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 6n, 1n, 2n, 0n}, B.Smelt{6n, 9n, 1n, 5, 2n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 8n, 1n, 9, 1n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Sand{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 3n, 4n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [284n, 30n], 10n, True{}, False{}}

def f1k55b_11_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 17n, B.Live{f1k55b_plant(), f1k55b_11_at270()}))):
  {==}

def f1k55b_11_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k55b_plant(), f1k55b_11_at225()}) == B.Live{f1k55b_plant(), f1k55b_11_at270()} : B.Live}:
  {==}

def f1k55b_11_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 17n), B.Live{f1k55b_plant(), f1k55b_11_at225()}))):
  Open.onward(45n, 17n, B.Live{f1k55b_plant(), f1k55b_11_at225()}, B.Live{f1k55b_plant(), f1k55b_11_at270()}, f1k55b_11_stage225(), f1k55b_11_from270())

def f1k55b_11_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k55b_plant(), f1k55b_11_at180()}) == B.Live{f1k55b_plant(), f1k55b_11_at225()} : B.Live}:
  {==}

def f1k55b_11_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 17n)), B.Live{f1k55b_plant(), f1k55b_11_at180()}))):
  Open.onward(45n, Nat.add(45n, 17n), B.Live{f1k55b_plant(), f1k55b_11_at180()}, B.Live{f1k55b_plant(), f1k55b_11_at225()}, f1k55b_11_stage180(), f1k55b_11_from225())

def f1k55b_11_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k55b_plant(), f1k55b_11_at135()}) == B.Live{f1k55b_plant(), f1k55b_11_at180()} : B.Live}:
  {==}

def f1k55b_11_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))), B.Live{f1k55b_plant(), f1k55b_11_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 17n)), B.Live{f1k55b_plant(), f1k55b_11_at135()}, B.Live{f1k55b_plant(), f1k55b_11_at180()}, f1k55b_11_stage135(), f1k55b_11_from180())

def f1k55b_11_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k55b_plant(), f1k55b_11_at90()}) == B.Live{f1k55b_plant(), f1k55b_11_at135()} : B.Live}:
  {==}

def f1k55b_11_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))), B.Live{f1k55b_plant(), f1k55b_11_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))), B.Live{f1k55b_plant(), f1k55b_11_at90()}, B.Live{f1k55b_plant(), f1k55b_11_at135()}, f1k55b_11_stage90(), f1k55b_11_from135())

def f1k55b_11_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k55b_plant(), f1k55b_11_at45()}) == B.Live{f1k55b_plant(), f1k55b_11_at90()} : B.Live}:
  {==}

def f1k55b_11_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))))), B.Live{f1k55b_plant(), f1k55b_11_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))), B.Live{f1k55b_plant(), f1k55b_11_at45()}, B.Live{f1k55b_plant(), f1k55b_11_at90()}, f1k55b_11_stage45(), f1k55b_11_from90())

def f1k55b_11_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k55b_plant(), f1k55b_11_at0()}) == B.Live{f1k55b_plant(), f1k55b_11_at45()} : B.Live}:
  {==}

def f1k55b_11_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k55b_plant(), f1k55b_11_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))))), B.Live{f1k55b_plant(), f1k55b_11_at0()}, B.Live{f1k55b_plant(), f1k55b_11_at45()}, f1k55b_11_stage0(), f1k55b_11_from45())

def f1k55b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h2: {Open.half(Open.rot(e2)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k55b_plant(), f1k55b_11_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f1k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k55b_plant(), f1k55b_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e2), True{}, h2) : {Blank.e_Live(Canon.fresh(f1k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k55b_plant(), f1k55b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f1k55b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k55b_11_sure:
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
  for +h1: {Open.half(Open.rot(e1)) == True{} : Bool}
  for +h2: {Open.half(Open.rot(e2)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), Canon.fresh(f1k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55b_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k55b_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h2):
  Sure.open_sure(f1k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k55b_plant(), f1k55b_11_at0()}, f1k55b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k55b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h2), f1k55b_11_from0())

def f2k55b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h2: {OpenT.half(Open.rot(e2)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k55b_plant(), f1k55b_11_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f2k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k55b_plant()), f2k55b_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e2), True{}, h2) : {BlankN.e_Live(Canon.fresh(f2k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k55b_plant()), f2k55b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f2k55b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k55b_11_sure:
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
  for +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}
  for +h2: {OpenT.half(Open.rot(e2)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), Canon.fresh(f2k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55b_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k55b_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h2):
  Sure.turned_sure(f2k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k55b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k55b_plant(), f1k55b_11_at0()}, f2k55b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k55b_flat(), f2k55b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h2), f1k55b_11_from0())
