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

# ==== f0k50a: F0 K50 26 B GateUnder-End-Hub-Inert-Hub-Link ====

def f0k50a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, True{}, True{}, B.bool_at(o, 5n), True{}, B.bool_at(o, 7n), True{}, B.bool_at(o, 9n), B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k50a_plant() -> B.Plant:
  B.Plant{[B.Hub{[B.Way{4n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.North{}}, B.Way{10n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.West{}}, B.Way{7n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{2n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{2n}, Some{8n}, Some{3n}, Some{12n}}}, B.Span{True{}, True{}, Some{B.Way{8n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.East{}}, B.Way{7n, Game.South{}}, B.Way{9n, Game.West{}}]}, B.Hub{[B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{6n, Game.North{}}, B.Way{11n, Game.South{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{2n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{5n, Game.South{}}]}, B.Fixed{}, B.Track{43003360, False{}, Game.North{}, Some{0n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{7n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}]}

def f0k50a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 7n, 0n, e0), Open.tile(B.Smelter{}, 9n, 0n, e1), Open.tile(B.Smelter{}, 3n, 0n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.tile(B.Smelter{}, 5n, 0n, e4), Open.tile(B.Underflow{}, 2n, 0n, e5), Open.phase(8n, 1n, Some{Game.Link{2n, 1n}}, e6), Open.tile(B.Router{}, 8n, 0n, e7), Open.phase(2n, 1n, None{}, e8), Open.tile(B.Node{}, 7n, 1n, e9)]}, [P.Inlet{7n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{7n, 1n}]}

def f0k50a_start(+c5: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k50a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k50a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k50a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k50a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k50a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k50a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k50a_plant(), f0k50a_start(Blank.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f3k50a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 0n, 3n, e0), Open.tile(B.Smelter{}, 0n, 0n, e1), Open.tile(B.Smelter{}, 0n, 6n, e2), Open.tile(B.Smelter{}, 0n, 9n, e3), Open.tile(B.Smelter{}, 0n, 4n, e4), Open.tile(B.Underflow{}, 0n, 8n, e5), Open.phase(1n, 2n, Some{Game.Link{1n, 8n}}, e6), Open.tile(B.Router{}, 0n, 2n, e7), Open.phase(1n, 8n, None{}, e8), Open.tile(B.Node{}, 1n, 3n, e9)]}, [P.Inlet{0n, 3n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}], [Game.Link{1n, 3n}]}

def f3k50a_start(+c5: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k50a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k50a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k50a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k50a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k50a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k50a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k50a_plant()), f3k50a_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f0k50a_flat() -> M.Yes(Turn.flat_plant(f0k50a_plant())):
  {==}

# ---- f0k50a_0: a leak after 235 ticks. e5 at 2, 0 starts with False{} ----

def f0k50a_0_at0() -> B.State:
  f0k50a_start(Open.turned(False{}))

def f0k50a_0_at45() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 1n, 1n, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{2n, 5n, 0n, 19, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 2n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 75n], 5n, True{}, False{}}

def f0k50a_0_at90() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 1n, 1n, 1n, 2n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{2n, 9n, 0n, 24, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Silicon{}, 0n, [], 1n, True{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 0n, 2n, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 15n], [150n, 90n], 10n, True{}, False{}}

def f0k50a_0_at135() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 2n, 1n, 2n}, B.Smelt{9n, 1n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Smelt{1n, 10n, 0n, 29, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Held{Some{M.Sand{}}, 0n, False{}, 1n, 3n, 3n, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 281857216}, 281857216, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [285n, 45n], 15n, True{}, False{}}

def f0k50a_0_at180() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 5n, 2n, 1n, 2n}, B.Smelt{10n, 1n, 0n, 0, 1n}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Smelt{10n, 2n, 0n, 1, 0n}, B.Smelt{0n, 10n, 0n, 0, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Held{None{}, 0n, False{}, 0n, 3n, 2n, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [273n, 60n], 0n, True{}, False{}}

def f0k50a_0_at225() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 2n, 2n, 1n, 2n}, B.Smelt{9n, 2n, 0n, 1, 2n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Smelt{10n, 2n, 0n, 6, 1n}, B.Smelt{0n, 10n, 0n, 0, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 3n, 3n, 3n}, B.Stock{0n, 2n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 357019200, M.Silicon{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [300n, 15n], 5n, True{}, False{}}

def f0k50a_0_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 10n, B.Live{f0k50a_plant(), f0k50a_0_at225()}))):
  {==}

def f0k50a_0_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k50a_plant(), f0k50a_0_at180()}) == B.Live{f0k50a_plant(), f0k50a_0_at225()} : B.Live}:
  {==}

def f0k50a_0_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 10n), B.Live{f0k50a_plant(), f0k50a_0_at180()}))):
  Open.onward(45n, 10n, B.Live{f0k50a_plant(), f0k50a_0_at180()}, B.Live{f0k50a_plant(), f0k50a_0_at225()}, f0k50a_0_stage180(), f0k50a_0_from225())

def f0k50a_0_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k50a_plant(), f0k50a_0_at135()}) == B.Live{f0k50a_plant(), f0k50a_0_at180()} : B.Live}:
  {==}

def f0k50a_0_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f0k50a_plant(), f0k50a_0_at135()}))):
  Open.onward(45n, Nat.add(45n, 10n), B.Live{f0k50a_plant(), f0k50a_0_at135()}, B.Live{f0k50a_plant(), f0k50a_0_at180()}, f0k50a_0_stage135(), f0k50a_0_from180())

def f0k50a_0_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k50a_plant(), f0k50a_0_at90()}) == B.Live{f0k50a_plant(), f0k50a_0_at135()} : B.Live}:
  {==}

def f0k50a_0_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f0k50a_plant(), f0k50a_0_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f0k50a_plant(), f0k50a_0_at90()}, B.Live{f0k50a_plant(), f0k50a_0_at135()}, f0k50a_0_stage90(), f0k50a_0_from135())

def f0k50a_0_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k50a_plant(), f0k50a_0_at45()}) == B.Live{f0k50a_plant(), f0k50a_0_at90()} : B.Live}:
  {==}

def f0k50a_0_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f0k50a_plant(), f0k50a_0_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f0k50a_plant(), f0k50a_0_at45()}, B.Live{f0k50a_plant(), f0k50a_0_at90()}, f0k50a_0_stage45(), f0k50a_0_from90())

def f0k50a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k50a_plant(), f0k50a_0_at0()}) == B.Live{f0k50a_plant(), f0k50a_0_at45()} : B.Live}:
  {==}

def f0k50a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f0k50a_plant(), f0k50a_0_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f0k50a_plant(), f0k50a_0_at0()}, B.Live{f0k50a_plant(), f0k50a_0_at45()}, f0k50a_0_stage0(), f0k50a_0_from45())

def f0k50a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k50a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k50a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k50a_plant(), f0k50a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f0k50a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k50a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k50a_plant(), f0k50a_start(_)} : B.Live}
  f0k50a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k50a_0_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f0k50a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k50a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k50a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.open_sure(f0k50a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k50a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f0k50a_plant(), f0k50a_0_at0()}, f0k50a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k50a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k50a_0_from0())

def f3k50a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k50a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k50a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k50a_plant(), f0k50a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f3k50a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k50a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k50a_plant()), f3k50a_start(_)} : B.Live}
  f3k50a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k50a_0_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f3k50a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k50a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k50a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.turned_sure(f3k50a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k50a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f0k50a_plant(), f0k50a_0_at0()}, f3k50a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k50a_flat(), f3k50a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k50a_0_from0())

# ==== f0k50b: F0 K50 26 B GateUnder-End-Hub-Inert-Hub-Link ====

def f0k50b_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, B.bool_at(o, 2n), True{}, B.bool_at(o, 4n), True{}, True{}, B.bool_at(o, 7n), True{}, True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k50b_plant() -> B.Plant:
  B.Plant{[B.Hub{[B.Way{2n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{7n, Game.North{}}, B.Way{10n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Hub{[B.Way{0n, Game.West{}}, B.Way{6n, Game.East{}}, B.Way{8n, Game.North{}}, B.Way{11n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{7n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{5n}, Some{9n}, Some{1n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Fixed{}, B.Span{True{}, True{}, Some{B.Way{9n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{2n, Game.South{}}, B.Way{6n, Game.East{}}, B.Way{7n, Game.West{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{1n, Game.West{}}, B.Way{4n, Game.South{}}, B.Way{5n, Game.East{}}]}, B.Track{43003360, False{}, Game.North{}, Some{0n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{2n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}]}

def f0k50b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 7n, 0n, e0), Open.tile(B.Smelter{}, 0n, 0n, e1), Open.tile(B.Router{}, 8n, 0n, e2), Open.tile(B.Smelter{}, 5n, 0n, e3), Open.tile(B.Underflow{}, 2n, 0n, e4), Open.tile(B.Smelter{}, 3n, 0n, e5), Open.tile(B.Smelter{}, 9n, 0n, e6), Open.tile(B.Node{}, 7n, 1n, e7), Open.phase(8n, 1n, Some{Game.Link{2n, 1n}}, e8), Open.phase(2n, 1n, None{}, e9)]}, [P.Inlet{7n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{7n, 1n}]}

def f0k50b_start(+c4: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c4, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k50b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k50b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k50b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k50b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k50b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k50b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k50b_plant(), f0k50b_start(Blank.e_Cell(B.flips_of(Open.rot(e4))))} : B.Live}:
  {==}

def f3k50b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 0n, 3n, e0), Open.tile(B.Smelter{}, 0n, 9n, e1), Open.tile(B.Router{}, 0n, 2n, e2), Open.tile(B.Smelter{}, 0n, 4n, e3), Open.tile(B.Underflow{}, 0n, 8n, e4), Open.tile(B.Smelter{}, 0n, 6n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Node{}, 1n, 3n, e7), Open.phase(1n, 2n, Some{Game.Link{1n, 8n}}, e8), Open.phase(1n, 8n, None{}, e9)]}, [P.Inlet{0n, 3n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}], [Game.Link{1n, 3n}]}

def f3k50b_start(+c4: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c4, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k50b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k50b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k50b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k50b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k50b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k50b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k50b_plant()), f3k50b_start(BlankN.e_Cell(B.flips_of(Open.rot(e4))))} : B.Live}:
  {==}

def f0k50b_flat() -> M.Yes(Turn.flat_plant(f0k50b_plant())):
  {==}

# ---- f0k50b_1: a leak after 233 ticks. e4 at 2, 0 starts with True{} ----

def f0k50b_1_at0() -> B.State:
  f0k50b_start(Open.turned(True{}))

def f0k50b_1_at45() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 2n, 2n, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 2n, 0n}, B.Smelt{2n, 5n, 0n, 19, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 75n], 5n, True{}, False{}}

def f0k50b_1_at90() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 1n, 2n, 2n, 1n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 0n, 2n, 3n}, B.Smelt{2n, 9n, 0n, 24, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.One{M.Silicon{}, 37580964}, 37580964, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [150n, 90n], 10n, True{}, False{}}

def f0k50b_1_at135() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 1n, 2n, 1n}, B.Smelt{8n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 0n, False{}, 1n, 3n, 3n, 3n}, B.Smelt{1n, 10n, 0n, 29, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{9n, 1n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 281857216}, 281857216, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [285n, 45n], 15n, True{}, False{}}

def f0k50b_1_at180() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 5n, 1n, 2n, 1n}, B.Smelt{10n, 2n, 0n, 5, 0n}, B.Held{None{}, 0n, False{}, 0n, 3n, 2n, 3n}, B.Smelt{0n, 10n, 0n, 0, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Smelt{10n, 1n, 0n, 0, 1n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [273n, 60n], 0n, True{}, False{}}

def f0k50b_1_at225() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 2n, 1n, 2n, 1n}, B.Smelt{10n, 3n, 1n, 10, 0n}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 3n, 3n, 3n}, B.Smelt{0n, 10n, 0n, 0, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Smelt{9n, 2n, 0n, 2, 2n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 1n, 1n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [300n, 15n], 5n, True{}, False{}}

def f0k50b_1_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 8n, B.Live{f0k50b_plant(), f0k50b_1_at225()}))):
  {==}

def f0k50b_1_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k50b_plant(), f0k50b_1_at180()}) == B.Live{f0k50b_plant(), f0k50b_1_at225()} : B.Live}:
  {==}

def f0k50b_1_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 8n), B.Live{f0k50b_plant(), f0k50b_1_at180()}))):
  Open.onward(45n, 8n, B.Live{f0k50b_plant(), f0k50b_1_at180()}, B.Live{f0k50b_plant(), f0k50b_1_at225()}, f0k50b_1_stage180(), f0k50b_1_from225())

def f0k50b_1_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k50b_plant(), f0k50b_1_at135()}) == B.Live{f0k50b_plant(), f0k50b_1_at180()} : B.Live}:
  {==}

def f0k50b_1_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 8n)), B.Live{f0k50b_plant(), f0k50b_1_at135()}))):
  Open.onward(45n, Nat.add(45n, 8n), B.Live{f0k50b_plant(), f0k50b_1_at135()}, B.Live{f0k50b_plant(), f0k50b_1_at180()}, f0k50b_1_stage135(), f0k50b_1_from180())

def f0k50b_1_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k50b_plant(), f0k50b_1_at90()}) == B.Live{f0k50b_plant(), f0k50b_1_at135()} : B.Live}:
  {==}

def f0k50b_1_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))), B.Live{f0k50b_plant(), f0k50b_1_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 8n)), B.Live{f0k50b_plant(), f0k50b_1_at90()}, B.Live{f0k50b_plant(), f0k50b_1_at135()}, f0k50b_1_stage90(), f0k50b_1_from135())

def f0k50b_1_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k50b_plant(), f0k50b_1_at45()}) == B.Live{f0k50b_plant(), f0k50b_1_at90()} : B.Live}:
  {==}

def f0k50b_1_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n)))), B.Live{f0k50b_plant(), f0k50b_1_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))), B.Live{f0k50b_plant(), f0k50b_1_at45()}, B.Live{f0k50b_plant(), f0k50b_1_at90()}, f0k50b_1_stage45(), f0k50b_1_from90())

def f0k50b_1_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k50b_plant(), f0k50b_1_at0()}) == B.Live{f0k50b_plant(), f0k50b_1_at45()} : B.Live}:
  {==}

def f0k50b_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))))), B.Live{f0k50b_plant(), f0k50b_1_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n)))), B.Live{f0k50b_plant(), f0k50b_1_at0()}, B.Live{f0k50b_plant(), f0k50b_1_at45()}, f0k50b_1_stage0(), f0k50b_1_from45())

def f0k50b_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k50b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k50b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k50b_plant(), f0k50b_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f0k50b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k50b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k50b_plant(), f0k50b_start(_)} : B.Live}
  f0k50b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k50b_1_sure:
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
  for +h4: {Open.half(Open.rot(e4)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))))), Canon.fresh(f0k50b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k50b_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k50b_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4):
  Sure.open_sure(f0k50b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k50b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))))), B.Live{f0k50b_plant(), f0k50b_1_at0()}, f0k50b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k50b_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4), f0k50b_1_from0())

def f3k50b_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k50b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k50b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k50b_plant(), f0k50b_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f3k50b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k50b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k50b_plant()), f3k50b_start(_)} : B.Live}
  f3k50b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k50b_1_sure:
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
  for +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))))), Canon.fresh(f3k50b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k50b_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k50b_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4):
  Sure.turned_sure(f3k50b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k50b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))))), B.Live{f0k50b_plant(), f0k50b_1_at0()}, f3k50b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k50b_flat(), f3k50b_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4), f0k50b_1_from0())

# ==== f0k51a: F0 K51 27 B GateUnder-End-Hub-Inert-Hub-Link ====

def f0k51a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, True{}, True{}, B.bool_at(o, 5n), True{}, B.bool_at(o, 7n), True{}, B.bool_at(o, 9n), B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f0k51a_plant() -> B.Plant:
  B.Plant{[B.Hub{[B.Way{4n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.North{}}, B.Way{10n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.West{}}, B.Way{7n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{2n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{2n}, Some{8n}, Some{3n}, Some{12n}}}, B.Span{True{}, True{}, Some{B.Way{8n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.East{}}, B.Way{7n, Game.South{}}, B.Way{9n, Game.West{}}, B.Way{13n, Game.North{}}]}, B.Hub{[B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{6n, Game.North{}}, B.Way{11n, Game.South{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{2n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{5n, Game.South{}}]}, B.Fixed{}, B.Track{43003360, False{}, Game.North{}, Some{0n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{7n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 15n, M.Coal{}, Rate.Rate{11n, 59n}}]}

def f0k51a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 7n, 0n, e0), Open.tile(B.Smelter{}, 9n, 0n, e1), Open.tile(B.Smelter{}, 3n, 0n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.tile(B.Smelter{}, 5n, 0n, e4), Open.tile(B.Underflow{}, 2n, 0n, e5), Open.phase(8n, 1n, Some{Game.Link{2n, 1n}}, e6), Open.tile(B.Router{}, 8n, 0n, e7), Open.phase(2n, 1n, None{}, e8), Open.tile(B.Node{}, 7n, 1n, e9)]}, [P.Inlet{7n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{8n, 1n, Game.North{}}], [Game.Link{7n, 1n}]}

def f0k51a_start(+c5: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f0k51a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k51a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k51a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k51a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k51a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k51a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k51a_plant(), f0k51a_start(Blank.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f3k51a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 0n, 3n, e0), Open.tile(B.Smelter{}, 0n, 0n, e1), Open.tile(B.Smelter{}, 0n, 6n, e2), Open.tile(B.Smelter{}, 0n, 9n, e3), Open.tile(B.Smelter{}, 0n, 4n, e4), Open.tile(B.Underflow{}, 0n, 8n, e5), Open.phase(1n, 2n, Some{Game.Link{1n, 8n}}, e6), Open.tile(B.Router{}, 0n, 2n, e7), Open.phase(1n, 8n, None{}, e8), Open.tile(B.Node{}, 1n, 3n, e9)]}, [P.Inlet{0n, 3n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}, P.Outlet{1n, 2n, Game.East{}}], [Game.Link{1n, 3n}]}

def f3k51a_start(+c5: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f3k51a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k51a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k51a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k51a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k51a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k51a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k51a_plant()), f3k51a_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f0k51a_flat() -> M.Yes(Turn.flat_plant(f0k51a_plant())):
  {==}

# ---- f0k51a_0: a leak after 235 ticks. e5 at 2, 0 starts with False{} ----

def f0k51a_0_at0() -> B.State:
  f0k51a_start(Open.turned(False{}))

def f0k51a_0_at45() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 1n, 1n, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{2n, 5n, 0n, 19, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 2n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 75n], 5n, True{}, False{}}

def f0k51a_0_at90() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 1n, 1n, 1n, 2n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{2n, 9n, 0n, 24, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Silicon{}, 0n, [], 1n, True{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 0n, 2n, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 17n, 16n], [150n, 90n], 10n, True{}, False{}}

def f0k51a_0_at135() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 2n, 1n, 2n}, B.Smelt{9n, 1n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Smelt{1n, 10n, 0n, 29, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Held{Some{M.Sand{}}, 0n, False{}, 1n, 3n, 3n, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 281857216}, 281857216, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 17n, 16n, 12n], [285n, 45n], 15n, True{}, False{}}

def f0k51a_0_at180() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 5n, 2n, 1n, 2n}, B.Smelt{10n, 1n, 0n, 0, 1n}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Smelt{10n, 2n, 0n, 1, 0n}, B.Smelt{0n, 10n, 0n, 0, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Held{None{}, 0n, False{}, 0n, 3n, 2n, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 17n, 16n, 12n], [273n, 60n], 0n, True{}, False{}}

def f0k51a_0_at225() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 2n, 2n, 1n, 2n}, B.Smelt{9n, 2n, 0n, 1, 2n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Smelt{10n, 2n, 0n, 6, 1n}, B.Smelt{0n, 10n, 0n, 0, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 3n, 3n, 3n}, B.Stock{0n, 2n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 357019200, M.Silicon{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 17n, 16n, 12n], [300n, 15n], 5n, True{}, False{}}

def f0k51a_0_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 10n, B.Live{f0k51a_plant(), f0k51a_0_at225()}))):
  {==}

def f0k51a_0_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k51a_plant(), f0k51a_0_at180()}) == B.Live{f0k51a_plant(), f0k51a_0_at225()} : B.Live}:
  {==}

def f0k51a_0_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 10n), B.Live{f0k51a_plant(), f0k51a_0_at180()}))):
  Open.onward(45n, 10n, B.Live{f0k51a_plant(), f0k51a_0_at180()}, B.Live{f0k51a_plant(), f0k51a_0_at225()}, f0k51a_0_stage180(), f0k51a_0_from225())

def f0k51a_0_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k51a_plant(), f0k51a_0_at135()}) == B.Live{f0k51a_plant(), f0k51a_0_at180()} : B.Live}:
  {==}

def f0k51a_0_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f0k51a_plant(), f0k51a_0_at135()}))):
  Open.onward(45n, Nat.add(45n, 10n), B.Live{f0k51a_plant(), f0k51a_0_at135()}, B.Live{f0k51a_plant(), f0k51a_0_at180()}, f0k51a_0_stage135(), f0k51a_0_from180())

def f0k51a_0_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k51a_plant(), f0k51a_0_at90()}) == B.Live{f0k51a_plant(), f0k51a_0_at135()} : B.Live}:
  {==}

def f0k51a_0_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f0k51a_plant(), f0k51a_0_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f0k51a_plant(), f0k51a_0_at90()}, B.Live{f0k51a_plant(), f0k51a_0_at135()}, f0k51a_0_stage90(), f0k51a_0_from135())

def f0k51a_0_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k51a_plant(), f0k51a_0_at45()}) == B.Live{f0k51a_plant(), f0k51a_0_at90()} : B.Live}:
  {==}

def f0k51a_0_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f0k51a_plant(), f0k51a_0_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f0k51a_plant(), f0k51a_0_at45()}, B.Live{f0k51a_plant(), f0k51a_0_at90()}, f0k51a_0_stage45(), f0k51a_0_from90())

def f0k51a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k51a_plant(), f0k51a_0_at0()}) == B.Live{f0k51a_plant(), f0k51a_0_at45()} : B.Live}:
  {==}

def f0k51a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f0k51a_plant(), f0k51a_0_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f0k51a_plant(), f0k51a_0_at0()}, B.Live{f0k51a_plant(), f0k51a_0_at45()}, f0k51a_0_stage0(), f0k51a_0_from45())

def f0k51a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k51a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k51a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k51a_plant(), f0k51a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f0k51a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k51a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k51a_plant(), f0k51a_start(_)} : B.Live}
  f0k51a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k51a_0_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f0k51a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k51a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k51a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.open_sure(f0k51a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k51a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f0k51a_plant(), f0k51a_0_at0()}, f0k51a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k51a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k51a_0_from0())

def f3k51a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k51a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k51a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k51a_plant(), f0k51a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f3k51a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k51a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k51a_plant()), f3k51a_start(_)} : B.Live}
  f3k51a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k51a_0_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f3k51a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k51a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k51a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.turned_sure(f3k51a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k51a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f0k51a_plant(), f0k51a_0_at0()}, f3k51a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k51a_flat(), f3k51a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k51a_0_from0())

# ==== f0k51b: F0 K51 27 B GateUnder-End-Hub-Inert-Hub-Link ====

def f0k51b_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, B.bool_at(o, 2n), True{}, B.bool_at(o, 4n), True{}, True{}, B.bool_at(o, 7n), True{}, True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f0k51b_plant() -> B.Plant:
  B.Plant{[B.Hub{[B.Way{2n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{7n, Game.North{}}, B.Way{10n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Hub{[B.Way{0n, Game.West{}}, B.Way{6n, Game.East{}}, B.Way{8n, Game.North{}}, B.Way{11n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{7n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{5n}, Some{9n}, Some{1n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Fixed{}, B.Span{True{}, True{}, Some{B.Way{9n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{2n, Game.South{}}, B.Way{6n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{13n, Game.North{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{1n, Game.West{}}, B.Way{4n, Game.South{}}, B.Way{5n, Game.East{}}]}, B.Track{43003360, False{}, Game.North{}, Some{0n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{2n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 15n, M.Coal{}, Rate.Rate{11n, 59n}}]}

def f0k51b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 7n, 0n, e0), Open.tile(B.Smelter{}, 0n, 0n, e1), Open.tile(B.Router{}, 8n, 0n, e2), Open.tile(B.Smelter{}, 5n, 0n, e3), Open.tile(B.Underflow{}, 2n, 0n, e4), Open.tile(B.Smelter{}, 3n, 0n, e5), Open.tile(B.Smelter{}, 9n, 0n, e6), Open.tile(B.Node{}, 7n, 1n, e7), Open.phase(8n, 1n, Some{Game.Link{2n, 1n}}, e8), Open.phase(2n, 1n, None{}, e9)]}, [P.Inlet{7n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{8n, 1n, Game.North{}}], [Game.Link{7n, 1n}]}

def f0k51b_start(+c4: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c4, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f0k51b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k51b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k51b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k51b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k51b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k51b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k51b_plant(), f0k51b_start(Blank.e_Cell(B.flips_of(Open.rot(e4))))} : B.Live}:
  {==}

def f3k51b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 0n, 3n, e0), Open.tile(B.Smelter{}, 0n, 9n, e1), Open.tile(B.Router{}, 0n, 2n, e2), Open.tile(B.Smelter{}, 0n, 4n, e3), Open.tile(B.Underflow{}, 0n, 8n, e4), Open.tile(B.Smelter{}, 0n, 6n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Node{}, 1n, 3n, e7), Open.phase(1n, 2n, Some{Game.Link{1n, 8n}}, e8), Open.phase(1n, 8n, None{}, e9)]}, [P.Inlet{0n, 3n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}, P.Outlet{1n, 2n, Game.East{}}], [Game.Link{1n, 3n}]}

def f3k51b_start(+c4: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c4, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f3k51b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k51b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k51b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k51b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k51b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k51b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k51b_plant()), f3k51b_start(BlankN.e_Cell(B.flips_of(Open.rot(e4))))} : B.Live}:
  {==}

def f0k51b_flat() -> M.Yes(Turn.flat_plant(f0k51b_plant())):
  {==}

# ---- f0k51b_1: a leak after 233 ticks. e4 at 2, 0 starts with True{} ----

def f0k51b_1_at0() -> B.State:
  f0k51b_start(Open.turned(True{}))

def f0k51b_1_at45() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 2n, 2n, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 2n, 0n}, B.Smelt{2n, 5n, 0n, 19, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 75n], 5n, True{}, False{}}

def f0k51b_1_at90() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 1n, 2n, 2n, 1n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 0n, 2n, 3n}, B.Smelt{2n, 9n, 0n, 24, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.One{M.Silicon{}, 37580964}, 37580964, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [150n, 90n], 10n, True{}, False{}}

def f0k51b_1_at135() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 1n, 2n, 1n}, B.Smelt{8n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 0n, False{}, 1n, 3n, 3n, 3n}, B.Smelt{1n, 10n, 0n, 29, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{9n, 1n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 281857216}, 281857216, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [285n, 45n], 15n, True{}, False{}}

def f0k51b_1_at180() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 5n, 1n, 2n, 1n}, B.Smelt{10n, 2n, 0n, 5, 0n}, B.Held{None{}, 0n, False{}, 0n, 3n, 2n, 3n}, B.Smelt{0n, 10n, 0n, 0, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Smelt{10n, 1n, 0n, 0, 1n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [273n, 60n], 0n, True{}, False{}}

def f0k51b_1_at225() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 2n, 1n, 2n, 1n}, B.Smelt{10n, 3n, 1n, 10, 0n}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 3n, 3n, 3n}, B.Smelt{0n, 10n, 0n, 0, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Smelt{9n, 2n, 0n, 2, 2n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 1n, 1n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 394600192, M.Coal{}, 169114336}, 169114336, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [300n, 15n], 5n, True{}, False{}}

def f0k51b_1_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 8n, B.Live{f0k51b_plant(), f0k51b_1_at225()}))):
  {==}

def f0k51b_1_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k51b_plant(), f0k51b_1_at180()}) == B.Live{f0k51b_plant(), f0k51b_1_at225()} : B.Live}:
  {==}

def f0k51b_1_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 8n), B.Live{f0k51b_plant(), f0k51b_1_at180()}))):
  Open.onward(45n, 8n, B.Live{f0k51b_plant(), f0k51b_1_at180()}, B.Live{f0k51b_plant(), f0k51b_1_at225()}, f0k51b_1_stage180(), f0k51b_1_from225())

def f0k51b_1_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k51b_plant(), f0k51b_1_at135()}) == B.Live{f0k51b_plant(), f0k51b_1_at180()} : B.Live}:
  {==}

def f0k51b_1_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 8n)), B.Live{f0k51b_plant(), f0k51b_1_at135()}))):
  Open.onward(45n, Nat.add(45n, 8n), B.Live{f0k51b_plant(), f0k51b_1_at135()}, B.Live{f0k51b_plant(), f0k51b_1_at180()}, f0k51b_1_stage135(), f0k51b_1_from180())

def f0k51b_1_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k51b_plant(), f0k51b_1_at90()}) == B.Live{f0k51b_plant(), f0k51b_1_at135()} : B.Live}:
  {==}

def f0k51b_1_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))), B.Live{f0k51b_plant(), f0k51b_1_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 8n)), B.Live{f0k51b_plant(), f0k51b_1_at90()}, B.Live{f0k51b_plant(), f0k51b_1_at135()}, f0k51b_1_stage90(), f0k51b_1_from135())

def f0k51b_1_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k51b_plant(), f0k51b_1_at45()}) == B.Live{f0k51b_plant(), f0k51b_1_at90()} : B.Live}:
  {==}

def f0k51b_1_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n)))), B.Live{f0k51b_plant(), f0k51b_1_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))), B.Live{f0k51b_plant(), f0k51b_1_at45()}, B.Live{f0k51b_plant(), f0k51b_1_at90()}, f0k51b_1_stage45(), f0k51b_1_from90())

def f0k51b_1_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k51b_plant(), f0k51b_1_at0()}) == B.Live{f0k51b_plant(), f0k51b_1_at45()} : B.Live}:
  {==}

def f0k51b_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))))), B.Live{f0k51b_plant(), f0k51b_1_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n)))), B.Live{f0k51b_plant(), f0k51b_1_at0()}, B.Live{f0k51b_plant(), f0k51b_1_at45()}, f0k51b_1_stage0(), f0k51b_1_from45())

def f0k51b_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k51b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k51b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k51b_plant(), f0k51b_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f0k51b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k51b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k51b_plant(), f0k51b_start(_)} : B.Live}
  f0k51b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k51b_1_sure:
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
  for +h4: {Open.half(Open.rot(e4)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))))), Canon.fresh(f0k51b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k51b_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k51b_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4):
  Sure.open_sure(f0k51b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k51b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))))), B.Live{f0k51b_plant(), f0k51b_1_at0()}, f0k51b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k51b_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4), f0k51b_1_from0())

def f3k51b_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k51b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k51b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k51b_plant(), f0k51b_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f3k51b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k51b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k51b_plant()), f3k51b_start(_)} : B.Live}
  f3k51b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k51b_1_sure:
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
  for +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))))), Canon.fresh(f3k51b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k51b_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k51b_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4):
  Sure.turned_sure(f3k51b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k51b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 8n))))), B.Live{f0k51b_plant(), f0k51b_1_at0()}, f3k51b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k51b_flat(), f3k51b_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4), f0k51b_1_from0())

# ==== f0k52a: F0 K52 28 B GateUnder-End-Hub-Inert-GateOver-Link ====

def f0k52a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, True{}, B.bool_at(o, 4n), True{}, True{}, B.bool_at(o, 7n), B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k52a_plant() -> B.Plant:
  B.Plant{[B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{9n}, Some{6n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{4n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Span{True{}, True{}, Some{B.Way{9n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{4n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Hub{[B.Way{1n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{10n, Game.South{}}]}, B.Gate{B.Over{}, None{}, B.Four{Some{5n}, Some{2n}, Some{7n}, Some{11n}}}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{6n, Game.West{}}]}, B.Track{43003360, False{}, Game.North{}, Some{7n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{8n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f0k52a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 2n, 0n, e0), Open.tile(B.Smelter{}, 5n, 0n, e1), Open.phase(8n, 1n, Some{Game.Link{2n, 1n}}, e2), Open.tile(B.Smelter{}, 3n, 0n, e3), Open.tile(B.Node{}, 7n, 1n, e4), Open.tile(B.Smelter{}, 9n, 0n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Router{}, 7n, 0n, e7), Open.tile(B.Overflow{}, 8n, 0n, e8), Open.phase(2n, 1n, None{}, e9)]}, [P.Inlet{7n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{7n, 1n}]}

def f0k52a_start(+c0: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k52a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k52a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k52a_plant(), f0k52a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f3k52a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 0n, 8n, e0), Open.tile(B.Smelter{}, 0n, 4n, e1), Open.phase(1n, 2n, Some{Game.Link{1n, 8n}}, e2), Open.tile(B.Smelter{}, 0n, 6n, e3), Open.tile(B.Node{}, 1n, 3n, e4), Open.tile(B.Smelter{}, 0n, 0n, e5), Open.tile(B.Smelter{}, 0n, 9n, e6), Open.tile(B.Router{}, 0n, 3n, e7), Open.tile(B.Overflow{}, 0n, 2n, e8), Open.phase(1n, 8n, None{}, e9)]}, [P.Inlet{0n, 3n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}], [Game.Link{1n, 3n}]}

def f3k52a_start(+c0: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k52a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k52a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k52a_plant()), f3k52a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f0k52a_flat() -> M.Yes(Turn.flat_plant(f0k52a_plant())):
  {==}

# ---- f0k52a_00: a leak after 157 ticks. e0 at 2, 0 starts with False{}, e8 at 8, 0 starts with False{} ----

def f0k52a_00_at0() -> B.State:
  f0k52a_start(Open.turned(False{}), Open.turned(False{}))

def f0k52a_00_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 1n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f0k52a_00_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 0n, 1n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f0k52a_00_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 0n, 1n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [105n, 45n], 15n, True{}, False{}}

def f0k52a_00_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f0k52a_plant(), f0k52a_00_at135()}))):
  {==}

def f0k52a_00_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k52a_plant(), f0k52a_00_at90()}) == B.Live{f0k52a_plant(), f0k52a_00_at135()} : B.Live}:
  {==}

def f0k52a_00_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f0k52a_plant(), f0k52a_00_at90()}))):
  Open.onward(45n, 22n, B.Live{f0k52a_plant(), f0k52a_00_at90()}, B.Live{f0k52a_plant(), f0k52a_00_at135()}, f0k52a_00_stage90(), f0k52a_00_from135())

def f0k52a_00_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k52a_plant(), f0k52a_00_at45()}) == B.Live{f0k52a_plant(), f0k52a_00_at90()} : B.Live}:
  {==}

def f0k52a_00_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f0k52a_plant(), f0k52a_00_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f0k52a_plant(), f0k52a_00_at45()}, B.Live{f0k52a_plant(), f0k52a_00_at90()}, f0k52a_00_stage45(), f0k52a_00_from90())

def f0k52a_00_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k52a_plant(), f0k52a_00_at0()}) == B.Live{f0k52a_plant(), f0k52a_00_at45()} : B.Live}:
  {==}

def f0k52a_00_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k52a_plant(), f0k52a_00_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f0k52a_plant(), f0k52a_00_at0()}, B.Live{f0k52a_plant(), f0k52a_00_at45()}, f0k52a_00_stage0(), f0k52a_00_from45())

def f0k52a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k52a_plant(), f0k52a_00_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f0k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k52a_plant(), f0k52a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f0k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k52a_plant(), f0k52a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f0k52a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k52a_00_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f0k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k52a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f0k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k52a_plant(), f0k52a_00_at0()}, f0k52a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k52a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k52a_00_from0())

def f3k52a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k52a_plant(), f0k52a_00_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f3k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k52a_plant()), f3k52a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f3k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k52a_plant()), f3k52a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f3k52a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k52a_00_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f3k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k52a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f3k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k52a_plant(), f0k52a_00_at0()}, f3k52a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k52a_flat(), f3k52a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k52a_00_from0())

# ---- f0k52a_01: a leak after 157 ticks. e0 at 2, 0 starts with False{}, e8 at 8, 0 starts with True{} ----

def f0k52a_01_at0() -> B.State:
  f0k52a_start(Open.turned(False{}), Open.turned(True{}))

def f0k52a_01_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 1n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f0k52a_01_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 0n, 1n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f0k52a_01_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 0n, 1n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [105n, 45n], 15n, True{}, False{}}

def f0k52a_01_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f0k52a_plant(), f0k52a_01_at135()}))):
  {==}

def f0k52a_01_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k52a_plant(), f0k52a_01_at90()}) == B.Live{f0k52a_plant(), f0k52a_01_at135()} : B.Live}:
  {==}

def f0k52a_01_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f0k52a_plant(), f0k52a_01_at90()}))):
  Open.onward(45n, 22n, B.Live{f0k52a_plant(), f0k52a_01_at90()}, B.Live{f0k52a_plant(), f0k52a_01_at135()}, f0k52a_01_stage90(), f0k52a_01_from135())

def f0k52a_01_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k52a_plant(), f0k52a_01_at45()}) == B.Live{f0k52a_plant(), f0k52a_01_at90()} : B.Live}:
  {==}

def f0k52a_01_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f0k52a_plant(), f0k52a_01_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f0k52a_plant(), f0k52a_01_at45()}, B.Live{f0k52a_plant(), f0k52a_01_at90()}, f0k52a_01_stage45(), f0k52a_01_from90())

def f0k52a_01_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k52a_plant(), f0k52a_01_at0()}) == B.Live{f0k52a_plant(), f0k52a_01_at45()} : B.Live}:
  {==}

def f0k52a_01_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k52a_plant(), f0k52a_01_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f0k52a_plant(), f0k52a_01_at0()}, B.Live{f0k52a_plant(), f0k52a_01_at45()}, f0k52a_01_stage0(), f0k52a_01_from45())

def f0k52a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k52a_plant(), f0k52a_01_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f0k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k52a_plant(), f0k52a_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f0k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k52a_plant(), f0k52a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f0k52a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k52a_01_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f0k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k52a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f0k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k52a_plant(), f0k52a_01_at0()}, f0k52a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k52a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k52a_01_from0())

def f3k52a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k52a_plant(), f0k52a_01_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f3k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k52a_plant()), f3k52a_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f3k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k52a_plant()), f3k52a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f3k52a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k52a_01_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f3k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k52a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f3k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k52a_plant(), f0k52a_01_at0()}, f3k52a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k52a_flat(), f3k52a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k52a_01_from0())

# ---- f0k52a_10: a leak after 157 ticks. e0 at 2, 0 starts with True{}, e8 at 8, 0 starts with False{} ----

def f0k52a_10_at0() -> B.State:
  f0k52a_start(Open.turned(True{}), Open.turned(False{}))

def f0k52a_10_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 1n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f0k52a_10_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 0n, 1n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f0k52a_10_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 0n, 1n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [105n, 45n], 15n, True{}, False{}}

def f0k52a_10_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f0k52a_plant(), f0k52a_10_at135()}))):
  {==}

def f0k52a_10_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k52a_plant(), f0k52a_10_at90()}) == B.Live{f0k52a_plant(), f0k52a_10_at135()} : B.Live}:
  {==}

def f0k52a_10_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f0k52a_plant(), f0k52a_10_at90()}))):
  Open.onward(45n, 22n, B.Live{f0k52a_plant(), f0k52a_10_at90()}, B.Live{f0k52a_plant(), f0k52a_10_at135()}, f0k52a_10_stage90(), f0k52a_10_from135())

def f0k52a_10_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k52a_plant(), f0k52a_10_at45()}) == B.Live{f0k52a_plant(), f0k52a_10_at90()} : B.Live}:
  {==}

def f0k52a_10_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f0k52a_plant(), f0k52a_10_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f0k52a_plant(), f0k52a_10_at45()}, B.Live{f0k52a_plant(), f0k52a_10_at90()}, f0k52a_10_stage45(), f0k52a_10_from90())

def f0k52a_10_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k52a_plant(), f0k52a_10_at0()}) == B.Live{f0k52a_plant(), f0k52a_10_at45()} : B.Live}:
  {==}

def f0k52a_10_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k52a_plant(), f0k52a_10_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f0k52a_plant(), f0k52a_10_at0()}, B.Live{f0k52a_plant(), f0k52a_10_at45()}, f0k52a_10_stage0(), f0k52a_10_from45())

def f0k52a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k52a_plant(), f0k52a_10_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f0k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k52a_plant(), f0k52a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f0k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k52a_plant(), f0k52a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f0k52a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k52a_10_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f0k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k52a_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f0k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k52a_plant(), f0k52a_10_at0()}, f0k52a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k52a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k52a_10_from0())

def f3k52a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k52a_plant(), f0k52a_10_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f3k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k52a_plant()), f3k52a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f3k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k52a_plant()), f3k52a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f3k52a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k52a_10_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f3k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k52a_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f3k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k52a_plant(), f0k52a_10_at0()}, f3k52a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k52a_flat(), f3k52a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k52a_10_from0())

# ---- f0k52a_11: a leak after 157 ticks. e0 at 2, 0 starts with True{}, e8 at 8, 0 starts with True{} ----

def f0k52a_11_at0() -> B.State:
  f0k52a_start(Open.turned(True{}), Open.turned(True{}))

def f0k52a_11_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 1n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f0k52a_11_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 0n, 1n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f0k52a_11_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 0n, 1n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [105n, 45n], 15n, True{}, False{}}

def f0k52a_11_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f0k52a_plant(), f0k52a_11_at135()}))):
  {==}

def f0k52a_11_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k52a_plant(), f0k52a_11_at90()}) == B.Live{f0k52a_plant(), f0k52a_11_at135()} : B.Live}:
  {==}

def f0k52a_11_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f0k52a_plant(), f0k52a_11_at90()}))):
  Open.onward(45n, 22n, B.Live{f0k52a_plant(), f0k52a_11_at90()}, B.Live{f0k52a_plant(), f0k52a_11_at135()}, f0k52a_11_stage90(), f0k52a_11_from135())

def f0k52a_11_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k52a_plant(), f0k52a_11_at45()}) == B.Live{f0k52a_plant(), f0k52a_11_at90()} : B.Live}:
  {==}

def f0k52a_11_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f0k52a_plant(), f0k52a_11_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f0k52a_plant(), f0k52a_11_at45()}, B.Live{f0k52a_plant(), f0k52a_11_at90()}, f0k52a_11_stage45(), f0k52a_11_from90())

def f0k52a_11_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k52a_plant(), f0k52a_11_at0()}) == B.Live{f0k52a_plant(), f0k52a_11_at45()} : B.Live}:
  {==}

def f0k52a_11_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k52a_plant(), f0k52a_11_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f0k52a_plant(), f0k52a_11_at0()}, B.Live{f0k52a_plant(), f0k52a_11_at45()}, f0k52a_11_stage0(), f0k52a_11_from45())

def f0k52a_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k52a_plant(), f0k52a_11_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f0k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k52a_plant(), f0k52a_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f0k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k52a_plant(), f0k52a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f0k52a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k52a_11_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f0k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k52a_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f0k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k52a_plant(), f0k52a_11_at0()}, f0k52a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k52a_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k52a_11_from0())

def f3k52a_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k52a_plant(), f0k52a_11_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f3k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k52a_plant()), f3k52a_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f3k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k52a_plant()), f3k52a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f3k52a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k52a_11_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f3k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k52a_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f3k52a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k52a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k52a_plant(), f0k52a_11_at0()}, f3k52a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k52a_flat(), f3k52a_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k52a_11_from0())

# ==== f0k53a: F0 K53 28 B GateUnder-End-Hub-Inert-GateUnder-Link ====

def f0k53a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, True{}, B.bool_at(o, 2n), B.bool_at(o, 3n), True{}, True{}, B.bool_at(o, 6n), B.bool_at(o, 7n), True{}, True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k53a_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{5n, Game.East{}}]}, B.Span{True{}, True{}, Some{B.Way{5n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{2n, Game.South{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{8n}, Some{1n}, Some{6n}, Some{11n}}}, B.Gate{B.Under{}, None{}, B.Four{Some{9n}, Some{5n}, Some{0n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.East{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{0n, Game.West{}}, B.Way{3n, Game.South{}}, B.Way{9n, Game.East{}}]}, B.Hub{[B.Way{2n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.North{}}, B.Way{10n, Game.South{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{2n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.West{}}]}, B.Track{43003360, False{}, Game.North{}, Some{6n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{2n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f0k53a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 0n, e0), Open.phase(8n, 1n, Some{Game.Link{2n, 1n}}, e1), Open.tile(B.Underflow{}, 8n, 0n, e2), Open.tile(B.Underflow{}, 2n, 0n, e3), Open.tile(B.Smelter{}, 5n, 0n, e4), Open.phase(2n, 1n, None{}, e5), Open.tile(B.Router{}, 7n, 0n, e6), Open.tile(B.Node{}, 7n, 1n, e7), Open.tile(B.Smelter{}, 9n, 0n, e8), Open.tile(B.Smelter{}, 3n, 0n, e9)]}, [P.Inlet{7n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{7n, 1n}]}

def f0k53a_start(+c2: B.Cell, +c3: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c2, c3, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k53a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k53a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k53a_plant(), f0k53a_start(Blank.e_Cell(B.flips_of(Open.rot(e2))), Blank.e_Cell(B.flips_of(Open.rot(e3))))} : B.Live}:
  {==}

def f3k53a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 9n, e0), Open.phase(1n, 2n, Some{Game.Link{1n, 8n}}, e1), Open.tile(B.Underflow{}, 0n, 2n, e2), Open.tile(B.Underflow{}, 0n, 8n, e3), Open.tile(B.Smelter{}, 0n, 4n, e4), Open.phase(1n, 8n, None{}, e5), Open.tile(B.Router{}, 0n, 3n, e6), Open.tile(B.Node{}, 1n, 3n, e7), Open.tile(B.Smelter{}, 0n, 0n, e8), Open.tile(B.Smelter{}, 0n, 6n, e9)]}, [P.Inlet{0n, 3n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}], [Game.Link{1n, 3n}]}

def f3k53a_start(+c2: B.Cell, +c3: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c2, c3, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k53a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k53a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k53a_plant()), f3k53a_start(BlankN.e_Cell(B.flips_of(Open.rot(e2))), BlankN.e_Cell(B.flips_of(Open.rot(e3))))} : B.Live}:
  {==}

def f0k53a_flat() -> M.Yes(Turn.flat_plant(f0k53a_plant())):
  {==}

# ---- f0k53a_00: a leak after 277 ticks. e2 at 8, 0 starts with False{}, e3 at 2, 0 starts with False{} ----

def f0k53a_00_at0() -> B.State:
  f0k53a_start(Open.turned(False{}), Open.turned(False{}))

def f0k53a_00_at45() -> B.State:
  B.State{[B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 0n, 1n, 1n, 0n}, B.Still{}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 365125920, M.Coal{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [135n, 15n], 5n, True{}, False{}}

def f0k53a_00_at90() -> B.State:
  B.State{[B.Smelt{5n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 5n, 2n, 2n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 15n], [150n, 30n], 10n, True{}, False{}}

def f0k53a_00_at135() -> B.State:
  B.State{[B.Smelt{9n, 5n, 0n, 32, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{9n, 2n, 0n, 23, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 15n], [285n, 45n], 15n, True{}, False{}}

def f0k53a_00_at180() -> B.State:
  B.State{[B.Smelt{9n, 10n, 0n, 37, 1n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 1n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{2n, 6n, 0n, 34, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 9n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [251n, 0n], 0n, True{}, False{}}

def f0k53a_00_at225() -> B.State:
  B.State{[B.Smelt{9n, 8n, 0n, 2, 1n}, B.Stock{1n, 1n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 0n, 1n, 1n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{4n, 10n, 0n, 39, 1n}, B.Belt{M.Two{M.Coal{}, 365125920, M.Coal{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [300n, 15n], 5n, True{}, False{}}

def f0k53a_00_at270() -> B.State:
  B.State{[B.Smelt{10n, 10n, 1n, 7, 1n}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 5n, 1n, 1n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{6n, 8n, 1n, 4, 1n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 413390688, M.Sand{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [273n, 30n], 10n, True{}, False{}}

def f0k53a_00_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 7n, B.Live{f0k53a_plant(), f0k53a_00_at270()}))):
  {==}

def f0k53a_00_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k53a_plant(), f0k53a_00_at225()}) == B.Live{f0k53a_plant(), f0k53a_00_at270()} : B.Live}:
  {==}

def f0k53a_00_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 7n), B.Live{f0k53a_plant(), f0k53a_00_at225()}))):
  Open.onward(45n, 7n, B.Live{f0k53a_plant(), f0k53a_00_at225()}, B.Live{f0k53a_plant(), f0k53a_00_at270()}, f0k53a_00_stage225(), f0k53a_00_from270())

def f0k53a_00_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k53a_plant(), f0k53a_00_at180()}) == B.Live{f0k53a_plant(), f0k53a_00_at225()} : B.Live}:
  {==}

def f0k53a_00_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 7n)), B.Live{f0k53a_plant(), f0k53a_00_at180()}))):
  Open.onward(45n, Nat.add(45n, 7n), B.Live{f0k53a_plant(), f0k53a_00_at180()}, B.Live{f0k53a_plant(), f0k53a_00_at225()}, f0k53a_00_stage180(), f0k53a_00_from225())

def f0k53a_00_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k53a_plant(), f0k53a_00_at135()}) == B.Live{f0k53a_plant(), f0k53a_00_at180()} : B.Live}:
  {==}

def f0k53a_00_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n))), B.Live{f0k53a_plant(), f0k53a_00_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 7n)), B.Live{f0k53a_plant(), f0k53a_00_at135()}, B.Live{f0k53a_plant(), f0k53a_00_at180()}, f0k53a_00_stage135(), f0k53a_00_from180())

def f0k53a_00_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k53a_plant(), f0k53a_00_at90()}) == B.Live{f0k53a_plant(), f0k53a_00_at135()} : B.Live}:
  {==}

def f0k53a_00_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))), B.Live{f0k53a_plant(), f0k53a_00_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n))), B.Live{f0k53a_plant(), f0k53a_00_at90()}, B.Live{f0k53a_plant(), f0k53a_00_at135()}, f0k53a_00_stage90(), f0k53a_00_from135())

def f0k53a_00_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k53a_plant(), f0k53a_00_at45()}) == B.Live{f0k53a_plant(), f0k53a_00_at90()} : B.Live}:
  {==}

def f0k53a_00_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n))))), B.Live{f0k53a_plant(), f0k53a_00_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))), B.Live{f0k53a_plant(), f0k53a_00_at45()}, B.Live{f0k53a_plant(), f0k53a_00_at90()}, f0k53a_00_stage45(), f0k53a_00_from90())

def f0k53a_00_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k53a_plant(), f0k53a_00_at0()}) == B.Live{f0k53a_plant(), f0k53a_00_at45()} : B.Live}:
  {==}

def f0k53a_00_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), B.Live{f0k53a_plant(), f0k53a_00_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n))))), B.Live{f0k53a_plant(), f0k53a_00_at0()}, B.Live{f0k53a_plant(), f0k53a_00_at45()}, f0k53a_00_stage0(), f0k53a_00_from45())

def f0k53a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h2: {Open.half(Open.rot(e2)) == False{} : Bool}, +h3: {Open.half(Open.rot(e3)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k53a_plant(), f0k53a_00_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e2), False{}, h2) : {Blank.e_Live(Canon.fresh(f0k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k53a_plant(), f0k53a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e3), False{}, h3) : {Blank.e_Live(Canon.fresh(f0k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k53a_plant(), f0k53a_start(Blank.e_Cell(B.flips_of(Open.rot(e2))), _)} : B.Live}
  f0k53a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k53a_00_sure:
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
  for +h2: {Open.half(Open.rot(e2)) == False{} : Bool}
  for +h3: {Open.half(Open.rot(e3)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), Canon.fresh(f0k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k53a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h3):
  Sure.open_sure(f0k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), B.Live{f0k53a_plant(), f0k53a_00_at0()}, f0k53a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k53a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h3), f0k53a_00_from0())

def f3k53a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h2: {OpenT.half(Open.rot(e2)) == False{} : Bool}, +h3: {OpenT.half(Open.rot(e3)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k53a_plant(), f0k53a_00_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e2), False{}, h2) : {BlankN.e_Live(Canon.fresh(f3k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k53a_plant()), f3k53a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e3), False{}, h3) : {BlankN.e_Live(Canon.fresh(f3k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k53a_plant()), f3k53a_start(BlankN.e_Cell(B.flips_of(Open.rot(e2))), _)} : B.Live}
  f3k53a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k53a_00_sure:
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
  for +h2: {OpenT.half(Open.rot(e2)) == False{} : Bool}
  for +h3: {OpenT.half(Open.rot(e3)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), Canon.fresh(f3k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k53a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h3):
  Sure.turned_sure(f3k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), B.Live{f0k53a_plant(), f0k53a_00_at0()}, f3k53a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k53a_flat(), f3k53a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h3), f0k53a_00_from0())

# ---- f0k53a_01: a leak after 277 ticks. e2 at 8, 0 starts with True{}, e3 at 2, 0 starts with False{} ----

def f0k53a_01_at0() -> B.State:
  f0k53a_start(Open.turned(True{}), Open.turned(False{}))

def f0k53a_01_at45() -> B.State:
  B.State{[B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 0n, 1n, 1n, 0n}, B.Still{}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 365125920, M.Coal{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [135n, 15n], 5n, True{}, False{}}

def f0k53a_01_at90() -> B.State:
  B.State{[B.Smelt{5n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 5n, 2n, 2n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 15n], [150n, 30n], 10n, True{}, False{}}

def f0k53a_01_at135() -> B.State:
  B.State{[B.Smelt{9n, 5n, 0n, 32, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{9n, 2n, 0n, 23, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 15n], [285n, 45n], 15n, True{}, False{}}

def f0k53a_01_at180() -> B.State:
  B.State{[B.Smelt{9n, 10n, 0n, 37, 1n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 1n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{2n, 6n, 0n, 34, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 9n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [251n, 0n], 0n, True{}, False{}}

def f0k53a_01_at225() -> B.State:
  B.State{[B.Smelt{9n, 8n, 0n, 2, 1n}, B.Stock{1n, 1n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 0n, 1n, 1n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{4n, 10n, 0n, 39, 1n}, B.Belt{M.Two{M.Coal{}, 365125920, M.Coal{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [300n, 15n], 5n, True{}, False{}}

def f0k53a_01_at270() -> B.State:
  B.State{[B.Smelt{10n, 10n, 1n, 7, 1n}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 5n, 1n, 1n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{6n, 8n, 1n, 4, 1n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 413390688, M.Sand{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [273n, 30n], 10n, True{}, False{}}

def f0k53a_01_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 7n, B.Live{f0k53a_plant(), f0k53a_01_at270()}))):
  {==}

def f0k53a_01_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k53a_plant(), f0k53a_01_at225()}) == B.Live{f0k53a_plant(), f0k53a_01_at270()} : B.Live}:
  {==}

def f0k53a_01_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 7n), B.Live{f0k53a_plant(), f0k53a_01_at225()}))):
  Open.onward(45n, 7n, B.Live{f0k53a_plant(), f0k53a_01_at225()}, B.Live{f0k53a_plant(), f0k53a_01_at270()}, f0k53a_01_stage225(), f0k53a_01_from270())

def f0k53a_01_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k53a_plant(), f0k53a_01_at180()}) == B.Live{f0k53a_plant(), f0k53a_01_at225()} : B.Live}:
  {==}

def f0k53a_01_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 7n)), B.Live{f0k53a_plant(), f0k53a_01_at180()}))):
  Open.onward(45n, Nat.add(45n, 7n), B.Live{f0k53a_plant(), f0k53a_01_at180()}, B.Live{f0k53a_plant(), f0k53a_01_at225()}, f0k53a_01_stage180(), f0k53a_01_from225())

def f0k53a_01_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k53a_plant(), f0k53a_01_at135()}) == B.Live{f0k53a_plant(), f0k53a_01_at180()} : B.Live}:
  {==}

def f0k53a_01_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n))), B.Live{f0k53a_plant(), f0k53a_01_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 7n)), B.Live{f0k53a_plant(), f0k53a_01_at135()}, B.Live{f0k53a_plant(), f0k53a_01_at180()}, f0k53a_01_stage135(), f0k53a_01_from180())

def f0k53a_01_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k53a_plant(), f0k53a_01_at90()}) == B.Live{f0k53a_plant(), f0k53a_01_at135()} : B.Live}:
  {==}

def f0k53a_01_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))), B.Live{f0k53a_plant(), f0k53a_01_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n))), B.Live{f0k53a_plant(), f0k53a_01_at90()}, B.Live{f0k53a_plant(), f0k53a_01_at135()}, f0k53a_01_stage90(), f0k53a_01_from135())

def f0k53a_01_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k53a_plant(), f0k53a_01_at45()}) == B.Live{f0k53a_plant(), f0k53a_01_at90()} : B.Live}:
  {==}

def f0k53a_01_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n))))), B.Live{f0k53a_plant(), f0k53a_01_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))), B.Live{f0k53a_plant(), f0k53a_01_at45()}, B.Live{f0k53a_plant(), f0k53a_01_at90()}, f0k53a_01_stage45(), f0k53a_01_from90())

def f0k53a_01_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k53a_plant(), f0k53a_01_at0()}) == B.Live{f0k53a_plant(), f0k53a_01_at45()} : B.Live}:
  {==}

def f0k53a_01_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), B.Live{f0k53a_plant(), f0k53a_01_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n))))), B.Live{f0k53a_plant(), f0k53a_01_at0()}, B.Live{f0k53a_plant(), f0k53a_01_at45()}, f0k53a_01_stage0(), f0k53a_01_from45())

def f0k53a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h2: {Open.half(Open.rot(e2)) == True{} : Bool}, +h3: {Open.half(Open.rot(e3)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k53a_plant(), f0k53a_01_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e2), True{}, h2) : {Blank.e_Live(Canon.fresh(f0k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k53a_plant(), f0k53a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e3), False{}, h3) : {Blank.e_Live(Canon.fresh(f0k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k53a_plant(), f0k53a_start(Blank.e_Cell(B.flips_of(Open.rot(e2))), _)} : B.Live}
  f0k53a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k53a_01_sure:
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
  for +h2: {Open.half(Open.rot(e2)) == True{} : Bool}
  for +h3: {Open.half(Open.rot(e3)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), Canon.fresh(f0k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k53a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h3):
  Sure.open_sure(f0k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), B.Live{f0k53a_plant(), f0k53a_01_at0()}, f0k53a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k53a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h3), f0k53a_01_from0())

def f3k53a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h2: {OpenT.half(Open.rot(e2)) == True{} : Bool}, +h3: {OpenT.half(Open.rot(e3)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k53a_plant(), f0k53a_01_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e2), True{}, h2) : {BlankN.e_Live(Canon.fresh(f3k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k53a_plant()), f3k53a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e3), False{}, h3) : {BlankN.e_Live(Canon.fresh(f3k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k53a_plant()), f3k53a_start(BlankN.e_Cell(B.flips_of(Open.rot(e2))), _)} : B.Live}
  f3k53a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k53a_01_sure:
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
  for +h2: {OpenT.half(Open.rot(e2)) == True{} : Bool}
  for +h3: {OpenT.half(Open.rot(e3)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), Canon.fresh(f3k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k53a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h3):
  Sure.turned_sure(f3k53a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), B.Live{f0k53a_plant(), f0k53a_01_at0()}, f3k53a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k53a_flat(), f3k53a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h3), f0k53a_01_from0())

# ==== f0k53b: F0 K53 28 B GateUnder-End-Hub-Inert-GateUnder-Link ====

def f0k53b_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, True{}, True{}, B.bool_at(o, 3n), True{}, B.bool_at(o, 5n), True{}, True{}, B.bool_at(o, 8n), B.bool_at(o, 9n), B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k53b_plant() -> B.Plant:
  B.Plant{[B.Span{True{}, True{}, Some{B.Way{2n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{3n, Game.West{}}, B.Way{6n, Game.East{}}, B.Way{9n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.West{}}, B.Way{5n, Game.West{}}, B.Way{7n, Game.East{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{1n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{5n, Game.South{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.East{}}, B.Way{5n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{1n}, Some{2n}, Some{4n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Hub{[B.Way{3n, Game.North{}}, B.Way{7n, Game.West{}}, B.Way{9n, Game.East{}}, B.Way{10n, Game.South{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{6n}, Some{0n}, Some{8n}, Some{11n}}}, B.Track{43003360, False{}, Game.North{}, Some{8n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{9n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f0k53b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.phase(8n, 1n, Some{Game.Link{2n, 1n}}, e0), Open.tile(B.Smelter{}, 3n, 0n, e1), Open.phase(2n, 1n, None{}, e2), Open.tile(B.Node{}, 7n, 1n, e3), Open.tile(B.Smelter{}, 0n, 0n, e4), Open.tile(B.Underflow{}, 2n, 0n, e5), Open.tile(B.Smelter{}, 9n, 0n, e6), Open.tile(B.Smelter{}, 5n, 0n, e7), Open.tile(B.Router{}, 7n, 0n, e8), Open.tile(B.Underflow{}, 8n, 0n, e9)]}, [P.Inlet{7n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{7n, 1n}]}

def f0k53b_start(+c5: B.Cell, +c9: B.Cell) -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, c9, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k53b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k53b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k53b_plant(), f0k53b_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), Blank.e_Cell(B.flips_of(Open.rot(e9))))} : B.Live}:
  {==}

def f3k53b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.phase(1n, 2n, Some{Game.Link{1n, 8n}}, e0), Open.tile(B.Smelter{}, 0n, 6n, e1), Open.phase(1n, 8n, None{}, e2), Open.tile(B.Node{}, 1n, 3n, e3), Open.tile(B.Smelter{}, 0n, 9n, e4), Open.tile(B.Underflow{}, 0n, 8n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Smelter{}, 0n, 4n, e7), Open.tile(B.Router{}, 0n, 3n, e8), Open.tile(B.Underflow{}, 0n, 2n, e9)]}, [P.Inlet{0n, 3n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}], [Game.Link{1n, 3n}]}

def f3k53b_start(+c5: B.Cell, +c9: B.Cell) -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, c9, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k53b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k53b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k53b_plant()), f3k53b_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), BlankN.e_Cell(B.flips_of(Open.rot(e9))))} : B.Live}:
  {==}

def f0k53b_flat() -> M.Yes(Turn.flat_plant(f0k53b_plant())):
  {==}

# ---- f0k53b_10: a leak after 265 ticks. e5 at 2, 0 starts with True{}, e9 at 8, 0 starts with False{} ----

def f0k53b_10_at0() -> B.State:
  f0k53b_start(Open.turned(True{}), Open.turned(False{}))

def f0k53b_10_at45() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f0k53b_10_at90() -> B.State:
  B.State{[B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 2n, 3n, 2n, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Belt{M.Two{M.Coal{}, 408397728, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 10n, 11n, 15n], [150n, 30n], 10n, True{}, False{}}

def f0k53b_10_at135() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Smelt{7n, 4n, 0n, 1, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{9n, 2n, 0n, 23, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 5n, 3n, 2n, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 37580964}, 37580964, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [225n, 45n], 15n, True{}, False{}}

def f0k53b_10_at180() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{1n, 7n, 0n, 9, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Smelt{10n, 7n, 0n, 6, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 2n, 3n, 3n, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [300n, 0n], 0n, True{}, False{}}

def f0k53b_10_at225() -> B.State:
  B.State{[B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{4n, 8n, 0n, 14, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Smelt{10n, 10n, 0n, 11, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 3n, 3n, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 281857216, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [295n, 15n], 5n, True{}, False{}}

def f0k53b_10_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 40n, B.Live{f0k53b_plant(), f0k53b_10_at225()}))):
  {==}

def f0k53b_10_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k53b_plant(), f0k53b_10_at180()}) == B.Live{f0k53b_plant(), f0k53b_10_at225()} : B.Live}:
  {==}

def f0k53b_10_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 40n), B.Live{f0k53b_plant(), f0k53b_10_at180()}))):
  Open.onward(45n, 40n, B.Live{f0k53b_plant(), f0k53b_10_at180()}, B.Live{f0k53b_plant(), f0k53b_10_at225()}, f0k53b_10_stage180(), f0k53b_10_from225())

def f0k53b_10_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k53b_plant(), f0k53b_10_at135()}) == B.Live{f0k53b_plant(), f0k53b_10_at180()} : B.Live}:
  {==}

def f0k53b_10_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 40n)), B.Live{f0k53b_plant(), f0k53b_10_at135()}))):
  Open.onward(45n, Nat.add(45n, 40n), B.Live{f0k53b_plant(), f0k53b_10_at135()}, B.Live{f0k53b_plant(), f0k53b_10_at180()}, f0k53b_10_stage135(), f0k53b_10_from180())

def f0k53b_10_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k53b_plant(), f0k53b_10_at90()}) == B.Live{f0k53b_plant(), f0k53b_10_at135()} : B.Live}:
  {==}

def f0k53b_10_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))), B.Live{f0k53b_plant(), f0k53b_10_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 40n)), B.Live{f0k53b_plant(), f0k53b_10_at90()}, B.Live{f0k53b_plant(), f0k53b_10_at135()}, f0k53b_10_stage90(), f0k53b_10_from135())

def f0k53b_10_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k53b_plant(), f0k53b_10_at45()}) == B.Live{f0k53b_plant(), f0k53b_10_at90()} : B.Live}:
  {==}

def f0k53b_10_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n)))), B.Live{f0k53b_plant(), f0k53b_10_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))), B.Live{f0k53b_plant(), f0k53b_10_at45()}, B.Live{f0k53b_plant(), f0k53b_10_at90()}, f0k53b_10_stage45(), f0k53b_10_from90())

def f0k53b_10_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k53b_plant(), f0k53b_10_at0()}) == B.Live{f0k53b_plant(), f0k53b_10_at45()} : B.Live}:
  {==}

def f0k53b_10_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))))), B.Live{f0k53b_plant(), f0k53b_10_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n)))), B.Live{f0k53b_plant(), f0k53b_10_at0()}, B.Live{f0k53b_plant(), f0k53b_10_at45()}, f0k53b_10_stage0(), f0k53b_10_from45())

def f0k53b_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}, +h9: {Open.half(Open.rot(e9)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k53b_plant(), f0k53b_10_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k53b_plant(), f0k53b_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e9), False{}, h9) : {Blank.e_Live(Canon.fresh(f0k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k53b_plant(), f0k53b_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f0k53b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k53b_10_sure:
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
  for +h9: {Open.half(Open.rot(e9)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))))), Canon.fresh(f0k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53b_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k53b_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h9):
  Sure.open_sure(f0k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))))), B.Live{f0k53b_plant(), f0k53b_10_at0()}, f0k53b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k53b_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h9), f0k53b_10_from0())

def f3k53b_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}, +h9: {OpenT.half(Open.rot(e9)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k53b_plant(), f0k53b_10_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k53b_plant()), f3k53b_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e9), False{}, h9) : {BlankN.e_Live(Canon.fresh(f3k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k53b_plant()), f3k53b_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f3k53b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k53b_10_sure:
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
  for +h9: {OpenT.half(Open.rot(e9)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))))), Canon.fresh(f3k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53b_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k53b_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h9):
  Sure.turned_sure(f3k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))))), B.Live{f0k53b_plant(), f0k53b_10_at0()}, f3k53b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k53b_flat(), f3k53b_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h9), f0k53b_10_from0())

# ---- f0k53b_11: a leak after 265 ticks. e5 at 2, 0 starts with True{}, e9 at 8, 0 starts with True{} ----

def f0k53b_11_at0() -> B.State:
  f0k53b_start(Open.turned(True{}), Open.turned(True{}))

def f0k53b_11_at45() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f0k53b_11_at90() -> B.State:
  B.State{[B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 2n, 3n, 2n, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Belt{M.Two{M.Coal{}, 408397728, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 10n, 11n, 15n], [150n, 30n], 10n, True{}, False{}}

def f0k53b_11_at135() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Smelt{7n, 4n, 0n, 1, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{9n, 2n, 0n, 23, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 5n, 3n, 2n, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 37580964}, 37580964, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [225n, 45n], 15n, True{}, False{}}

def f0k53b_11_at180() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{1n, 7n, 0n, 9, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Smelt{10n, 7n, 0n, 6, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 2n, 3n, 3n, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [300n, 0n], 0n, True{}, False{}}

def f0k53b_11_at225() -> B.State:
  B.State{[B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{4n, 8n, 0n, 14, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Smelt{10n, 10n, 0n, 11, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 3n, 3n, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 281857216, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [295n, 15n], 5n, True{}, False{}}

def f0k53b_11_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 40n, B.Live{f0k53b_plant(), f0k53b_11_at225()}))):
  {==}

def f0k53b_11_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k53b_plant(), f0k53b_11_at180()}) == B.Live{f0k53b_plant(), f0k53b_11_at225()} : B.Live}:
  {==}

def f0k53b_11_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 40n), B.Live{f0k53b_plant(), f0k53b_11_at180()}))):
  Open.onward(45n, 40n, B.Live{f0k53b_plant(), f0k53b_11_at180()}, B.Live{f0k53b_plant(), f0k53b_11_at225()}, f0k53b_11_stage180(), f0k53b_11_from225())

def f0k53b_11_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k53b_plant(), f0k53b_11_at135()}) == B.Live{f0k53b_plant(), f0k53b_11_at180()} : B.Live}:
  {==}

def f0k53b_11_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 40n)), B.Live{f0k53b_plant(), f0k53b_11_at135()}))):
  Open.onward(45n, Nat.add(45n, 40n), B.Live{f0k53b_plant(), f0k53b_11_at135()}, B.Live{f0k53b_plant(), f0k53b_11_at180()}, f0k53b_11_stage135(), f0k53b_11_from180())

def f0k53b_11_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k53b_plant(), f0k53b_11_at90()}) == B.Live{f0k53b_plant(), f0k53b_11_at135()} : B.Live}:
  {==}

def f0k53b_11_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))), B.Live{f0k53b_plant(), f0k53b_11_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 40n)), B.Live{f0k53b_plant(), f0k53b_11_at90()}, B.Live{f0k53b_plant(), f0k53b_11_at135()}, f0k53b_11_stage90(), f0k53b_11_from135())

def f0k53b_11_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k53b_plant(), f0k53b_11_at45()}) == B.Live{f0k53b_plant(), f0k53b_11_at90()} : B.Live}:
  {==}

def f0k53b_11_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n)))), B.Live{f0k53b_plant(), f0k53b_11_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))), B.Live{f0k53b_plant(), f0k53b_11_at45()}, B.Live{f0k53b_plant(), f0k53b_11_at90()}, f0k53b_11_stage45(), f0k53b_11_from90())

def f0k53b_11_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k53b_plant(), f0k53b_11_at0()}) == B.Live{f0k53b_plant(), f0k53b_11_at45()} : B.Live}:
  {==}

def f0k53b_11_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))))), B.Live{f0k53b_plant(), f0k53b_11_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n)))), B.Live{f0k53b_plant(), f0k53b_11_at0()}, B.Live{f0k53b_plant(), f0k53b_11_at45()}, f0k53b_11_stage0(), f0k53b_11_from45())

def f0k53b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}, +h9: {Open.half(Open.rot(e9)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k53b_plant(), f0k53b_11_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k53b_plant(), f0k53b_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e9), True{}, h9) : {Blank.e_Live(Canon.fresh(f0k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k53b_plant(), f0k53b_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f0k53b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k53b_11_sure:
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
  for +h9: {Open.half(Open.rot(e9)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))))), Canon.fresh(f0k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53b_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k53b_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h9):
  Sure.open_sure(f0k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))))), B.Live{f0k53b_plant(), f0k53b_11_at0()}, f0k53b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k53b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h9), f0k53b_11_from0())

def f3k53b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}, +h9: {OpenT.half(Open.rot(e9)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k53b_plant(), f0k53b_11_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k53b_plant()), f3k53b_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e9), True{}, h9) : {BlankN.e_Live(Canon.fresh(f3k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k53b_plant()), f3k53b_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f3k53b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k53b_11_sure:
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
  for +h9: {OpenT.half(Open.rot(e9)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))))), Canon.fresh(f3k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53b_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k53b_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h9):
  Sure.turned_sure(f3k53b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k53b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))))), B.Live{f0k53b_plant(), f0k53b_11_at0()}, f3k53b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k53b_flat(), f3k53b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h9), f0k53b_11_from0())

# ==== f0k54a: F0 K54 29 B GateUnder-End-Hub-Inert-GateOver-Link ====

def f0k54a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, True{}, B.bool_at(o, 4n), True{}, True{}, B.bool_at(o, 7n), B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f0k54a_plant() -> B.Plant:
  B.Plant{[B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{9n}, Some{6n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{4n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Span{True{}, True{}, Some{B.Way{9n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{4n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.South{}}, B.Way{13n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Hub{[B.Way{1n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{10n, Game.South{}}]}, B.Gate{B.Over{}, None{}, B.Four{Some{5n}, Some{2n}, Some{7n}, Some{11n}}}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{6n, Game.West{}}]}, B.Track{43003360, False{}, Game.North{}, Some{7n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{8n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 15n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f0k54a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 2n, 0n, e0), Open.tile(B.Smelter{}, 5n, 0n, e1), Open.phase(8n, 1n, Some{Game.Link{2n, 1n}}, e2), Open.tile(B.Smelter{}, 3n, 0n, e3), Open.tile(B.Node{}, 7n, 1n, e4), Open.tile(B.Smelter{}, 9n, 0n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Router{}, 7n, 0n, e7), Open.tile(B.Overflow{}, 8n, 0n, e8), Open.phase(2n, 1n, None{}, e9)]}, [P.Inlet{7n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{8n, 1n, Game.North{}}], [Game.Link{7n, 1n}]}

def f0k54a_start(+c0: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f0k54a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k54a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k54a_plant(), f0k54a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f3k54a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 0n, 8n, e0), Open.tile(B.Smelter{}, 0n, 4n, e1), Open.phase(1n, 2n, Some{Game.Link{1n, 8n}}, e2), Open.tile(B.Smelter{}, 0n, 6n, e3), Open.tile(B.Node{}, 1n, 3n, e4), Open.tile(B.Smelter{}, 0n, 0n, e5), Open.tile(B.Smelter{}, 0n, 9n, e6), Open.tile(B.Router{}, 0n, 3n, e7), Open.tile(B.Overflow{}, 0n, 2n, e8), Open.phase(1n, 8n, None{}, e9)]}, [P.Inlet{0n, 3n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}, P.Outlet{1n, 2n, Game.East{}}], [Game.Link{1n, 3n}]}

def f3k54a_start(+c0: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f3k54a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k54a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k54a_plant()), f3k54a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f0k54a_flat() -> M.Yes(Turn.flat_plant(f0k54a_plant())):
  {==}

# ---- f0k54a_00: a leak after 157 ticks. e0 at 2, 0 starts with False{}, e8 at 8, 0 starts with False{} ----

def f0k54a_00_at0() -> B.State:
  f0k54a_start(Open.turned(False{}), Open.turned(False{}))

def f0k54a_00_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 1n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [75n, 15n], 5n, True{}, False{}}

def f0k54a_00_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 0n, 1n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n], [90n, 30n], 10n, True{}, False{}}

def f0k54a_00_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 0n, 1n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [105n, 45n], 15n, True{}, False{}}

def f0k54a_00_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f0k54a_plant(), f0k54a_00_at135()}))):
  {==}

def f0k54a_00_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k54a_plant(), f0k54a_00_at90()}) == B.Live{f0k54a_plant(), f0k54a_00_at135()} : B.Live}:
  {==}

def f0k54a_00_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f0k54a_plant(), f0k54a_00_at90()}))):
  Open.onward(45n, 22n, B.Live{f0k54a_plant(), f0k54a_00_at90()}, B.Live{f0k54a_plant(), f0k54a_00_at135()}, f0k54a_00_stage90(), f0k54a_00_from135())

def f0k54a_00_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k54a_plant(), f0k54a_00_at45()}) == B.Live{f0k54a_plant(), f0k54a_00_at90()} : B.Live}:
  {==}

def f0k54a_00_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f0k54a_plant(), f0k54a_00_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f0k54a_plant(), f0k54a_00_at45()}, B.Live{f0k54a_plant(), f0k54a_00_at90()}, f0k54a_00_stage45(), f0k54a_00_from90())

def f0k54a_00_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k54a_plant(), f0k54a_00_at0()}) == B.Live{f0k54a_plant(), f0k54a_00_at45()} : B.Live}:
  {==}

def f0k54a_00_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k54a_plant(), f0k54a_00_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f0k54a_plant(), f0k54a_00_at0()}, B.Live{f0k54a_plant(), f0k54a_00_at45()}, f0k54a_00_stage0(), f0k54a_00_from45())

def f0k54a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k54a_plant(), f0k54a_00_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f0k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k54a_plant(), f0k54a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f0k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k54a_plant(), f0k54a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f0k54a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k54a_00_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f0k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k54a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f0k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k54a_plant(), f0k54a_00_at0()}, f0k54a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k54a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k54a_00_from0())

def f3k54a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k54a_plant(), f0k54a_00_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f3k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k54a_plant()), f3k54a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f3k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k54a_plant()), f3k54a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f3k54a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k54a_00_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f3k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k54a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f3k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k54a_plant(), f0k54a_00_at0()}, f3k54a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k54a_flat(), f3k54a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k54a_00_from0())

# ---- f0k54a_01: a leak after 157 ticks. e0 at 2, 0 starts with False{}, e8 at 8, 0 starts with True{} ----

def f0k54a_01_at0() -> B.State:
  f0k54a_start(Open.turned(False{}), Open.turned(True{}))

def f0k54a_01_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 1n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [75n, 15n], 5n, True{}, False{}}

def f0k54a_01_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 0n, 1n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n], [90n, 30n], 10n, True{}, False{}}

def f0k54a_01_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 0n, 1n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [105n, 45n], 15n, True{}, False{}}

def f0k54a_01_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f0k54a_plant(), f0k54a_01_at135()}))):
  {==}

def f0k54a_01_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k54a_plant(), f0k54a_01_at90()}) == B.Live{f0k54a_plant(), f0k54a_01_at135()} : B.Live}:
  {==}

def f0k54a_01_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f0k54a_plant(), f0k54a_01_at90()}))):
  Open.onward(45n, 22n, B.Live{f0k54a_plant(), f0k54a_01_at90()}, B.Live{f0k54a_plant(), f0k54a_01_at135()}, f0k54a_01_stage90(), f0k54a_01_from135())

def f0k54a_01_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k54a_plant(), f0k54a_01_at45()}) == B.Live{f0k54a_plant(), f0k54a_01_at90()} : B.Live}:
  {==}

def f0k54a_01_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f0k54a_plant(), f0k54a_01_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f0k54a_plant(), f0k54a_01_at45()}, B.Live{f0k54a_plant(), f0k54a_01_at90()}, f0k54a_01_stage45(), f0k54a_01_from90())

def f0k54a_01_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k54a_plant(), f0k54a_01_at0()}) == B.Live{f0k54a_plant(), f0k54a_01_at45()} : B.Live}:
  {==}

def f0k54a_01_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k54a_plant(), f0k54a_01_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f0k54a_plant(), f0k54a_01_at0()}, B.Live{f0k54a_plant(), f0k54a_01_at45()}, f0k54a_01_stage0(), f0k54a_01_from45())

def f0k54a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k54a_plant(), f0k54a_01_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f0k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k54a_plant(), f0k54a_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f0k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k54a_plant(), f0k54a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f0k54a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k54a_01_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f0k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k54a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f0k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k54a_plant(), f0k54a_01_at0()}, f0k54a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k54a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k54a_01_from0())

def f3k54a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k54a_plant(), f0k54a_01_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f3k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k54a_plant()), f3k54a_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f3k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k54a_plant()), f3k54a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f3k54a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k54a_01_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f3k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k54a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f3k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k54a_plant(), f0k54a_01_at0()}, f3k54a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k54a_flat(), f3k54a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k54a_01_from0())

# ---- f0k54a_10: a leak after 157 ticks. e0 at 2, 0 starts with True{}, e8 at 8, 0 starts with False{} ----

def f0k54a_10_at0() -> B.State:
  f0k54a_start(Open.turned(True{}), Open.turned(False{}))

def f0k54a_10_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 1n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [75n, 15n], 5n, True{}, False{}}

def f0k54a_10_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 0n, 1n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n], [90n, 30n], 10n, True{}, False{}}

def f0k54a_10_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 0n, 1n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [105n, 45n], 15n, True{}, False{}}

def f0k54a_10_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f0k54a_plant(), f0k54a_10_at135()}))):
  {==}

def f0k54a_10_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k54a_plant(), f0k54a_10_at90()}) == B.Live{f0k54a_plant(), f0k54a_10_at135()} : B.Live}:
  {==}

def f0k54a_10_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f0k54a_plant(), f0k54a_10_at90()}))):
  Open.onward(45n, 22n, B.Live{f0k54a_plant(), f0k54a_10_at90()}, B.Live{f0k54a_plant(), f0k54a_10_at135()}, f0k54a_10_stage90(), f0k54a_10_from135())

def f0k54a_10_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k54a_plant(), f0k54a_10_at45()}) == B.Live{f0k54a_plant(), f0k54a_10_at90()} : B.Live}:
  {==}

def f0k54a_10_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f0k54a_plant(), f0k54a_10_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f0k54a_plant(), f0k54a_10_at45()}, B.Live{f0k54a_plant(), f0k54a_10_at90()}, f0k54a_10_stage45(), f0k54a_10_from90())

def f0k54a_10_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k54a_plant(), f0k54a_10_at0()}) == B.Live{f0k54a_plant(), f0k54a_10_at45()} : B.Live}:
  {==}

def f0k54a_10_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k54a_plant(), f0k54a_10_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f0k54a_plant(), f0k54a_10_at0()}, B.Live{f0k54a_plant(), f0k54a_10_at45()}, f0k54a_10_stage0(), f0k54a_10_from45())

def f0k54a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k54a_plant(), f0k54a_10_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f0k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k54a_plant(), f0k54a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f0k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k54a_plant(), f0k54a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f0k54a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k54a_10_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f0k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k54a_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f0k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k54a_plant(), f0k54a_10_at0()}, f0k54a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k54a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k54a_10_from0())

def f3k54a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k54a_plant(), f0k54a_10_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f3k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k54a_plant()), f3k54a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f3k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k54a_plant()), f3k54a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f3k54a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k54a_10_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f3k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k54a_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f3k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k54a_plant(), f0k54a_10_at0()}, f3k54a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k54a_flat(), f3k54a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k54a_10_from0())

# ---- f0k54a_11: a leak after 157 ticks. e0 at 2, 0 starts with True{}, e8 at 8, 0 starts with True{} ----

def f0k54a_11_at0() -> B.State:
  f0k54a_start(Open.turned(True{}), Open.turned(True{}))

def f0k54a_11_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 1n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [75n, 15n], 5n, True{}, False{}}

def f0k54a_11_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 0n, 1n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n], [90n, 30n], 10n, True{}, False{}}

def f0k54a_11_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 0n, 1n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [105n, 45n], 15n, True{}, False{}}

def f0k54a_11_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f0k54a_plant(), f0k54a_11_at135()}))):
  {==}

def f0k54a_11_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k54a_plant(), f0k54a_11_at90()}) == B.Live{f0k54a_plant(), f0k54a_11_at135()} : B.Live}:
  {==}

def f0k54a_11_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f0k54a_plant(), f0k54a_11_at90()}))):
  Open.onward(45n, 22n, B.Live{f0k54a_plant(), f0k54a_11_at90()}, B.Live{f0k54a_plant(), f0k54a_11_at135()}, f0k54a_11_stage90(), f0k54a_11_from135())

def f0k54a_11_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k54a_plant(), f0k54a_11_at45()}) == B.Live{f0k54a_plant(), f0k54a_11_at90()} : B.Live}:
  {==}

def f0k54a_11_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f0k54a_plant(), f0k54a_11_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f0k54a_plant(), f0k54a_11_at45()}, B.Live{f0k54a_plant(), f0k54a_11_at90()}, f0k54a_11_stage45(), f0k54a_11_from90())

def f0k54a_11_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k54a_plant(), f0k54a_11_at0()}) == B.Live{f0k54a_plant(), f0k54a_11_at45()} : B.Live}:
  {==}

def f0k54a_11_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k54a_plant(), f0k54a_11_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f0k54a_plant(), f0k54a_11_at0()}, B.Live{f0k54a_plant(), f0k54a_11_at45()}, f0k54a_11_stage0(), f0k54a_11_from45())

def f0k54a_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k54a_plant(), f0k54a_11_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f0k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k54a_plant(), f0k54a_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f0k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k54a_plant(), f0k54a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f0k54a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k54a_11_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f0k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k54a_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f0k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k54a_plant(), f0k54a_11_at0()}, f0k54a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k54a_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k54a_11_from0())

def f3k54a_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k54a_plant(), f0k54a_11_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f3k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k54a_plant()), f3k54a_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f3k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k54a_plant()), f3k54a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f3k54a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k54a_11_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f3k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k54a_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f3k54a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k54a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k54a_plant(), f0k54a_11_at0()}, f3k54a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k54a_flat(), f3k54a_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k54a_11_from0())

# ==== f0k55a: F0 K55 29 B GateUnder-End-Hub-Inert-GateUnder-Link ====

def f0k55a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, True{}, B.bool_at(o, 2n), B.bool_at(o, 3n), True{}, True{}, B.bool_at(o, 6n), B.bool_at(o, 7n), True{}, True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f0k55a_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{5n, Game.East{}}]}, B.Span{True{}, True{}, Some{B.Way{5n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{2n, Game.South{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}, B.Way{13n, Game.North{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{8n}, Some{1n}, Some{6n}, Some{11n}}}, B.Gate{B.Under{}, None{}, B.Four{Some{9n}, Some{5n}, Some{0n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.East{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{0n, Game.West{}}, B.Way{3n, Game.South{}}, B.Way{9n, Game.East{}}]}, B.Hub{[B.Way{2n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.North{}}, B.Way{10n, Game.South{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{2n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.West{}}]}, B.Track{43003360, False{}, Game.North{}, Some{6n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{2n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 15n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f0k55a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 0n, e0), Open.phase(8n, 1n, Some{Game.Link{2n, 1n}}, e1), Open.tile(B.Underflow{}, 8n, 0n, e2), Open.tile(B.Underflow{}, 2n, 0n, e3), Open.tile(B.Smelter{}, 5n, 0n, e4), Open.phase(2n, 1n, None{}, e5), Open.tile(B.Router{}, 7n, 0n, e6), Open.tile(B.Node{}, 7n, 1n, e7), Open.tile(B.Smelter{}, 9n, 0n, e8), Open.tile(B.Smelter{}, 3n, 0n, e9)]}, [P.Inlet{7n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{8n, 1n, Game.North{}}], [Game.Link{7n, 1n}]}

def f0k55a_start(+c2: B.Cell, +c3: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c2, c3, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f0k55a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k55a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k55a_plant(), f0k55a_start(Blank.e_Cell(B.flips_of(Open.rot(e2))), Blank.e_Cell(B.flips_of(Open.rot(e3))))} : B.Live}:
  {==}

def f3k55a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 9n, e0), Open.phase(1n, 2n, Some{Game.Link{1n, 8n}}, e1), Open.tile(B.Underflow{}, 0n, 2n, e2), Open.tile(B.Underflow{}, 0n, 8n, e3), Open.tile(B.Smelter{}, 0n, 4n, e4), Open.phase(1n, 8n, None{}, e5), Open.tile(B.Router{}, 0n, 3n, e6), Open.tile(B.Node{}, 1n, 3n, e7), Open.tile(B.Smelter{}, 0n, 0n, e8), Open.tile(B.Smelter{}, 0n, 6n, e9)]}, [P.Inlet{0n, 3n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}, P.Outlet{1n, 2n, Game.East{}}], [Game.Link{1n, 3n}]}

def f3k55a_start(+c2: B.Cell, +c3: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c2, c3, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f3k55a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k55a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k55a_plant()), f3k55a_start(BlankN.e_Cell(B.flips_of(Open.rot(e2))), BlankN.e_Cell(B.flips_of(Open.rot(e3))))} : B.Live}:
  {==}

def f0k55a_flat() -> M.Yes(Turn.flat_plant(f0k55a_plant())):
  {==}

# ---- f0k55a_00: a leak after 277 ticks. e2 at 8, 0 starts with False{}, e3 at 2, 0 starts with False{} ----

def f0k55a_00_at0() -> B.State:
  f0k55a_start(Open.turned(False{}), Open.turned(False{}))

def f0k55a_00_at45() -> B.State:
  B.State{[B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 0n, 1n, 1n, 0n}, B.Still{}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 365125920, M.Coal{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [135n, 15n], 5n, True{}, False{}}

def f0k55a_00_at90() -> B.State:
  B.State{[B.Smelt{5n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 5n, 2n, 2n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 17n, 16n], [150n, 30n], 10n, True{}, False{}}

def f0k55a_00_at135() -> B.State:
  B.State{[B.Smelt{9n, 5n, 0n, 32, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{9n, 2n, 0n, 23, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 17n, 16n], [285n, 45n], 15n, True{}, False{}}

def f0k55a_00_at180() -> B.State:
  B.State{[B.Smelt{9n, 10n, 0n, 37, 1n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 1n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{2n, 6n, 0n, 34, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 9n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [251n, 0n], 0n, True{}, False{}}

def f0k55a_00_at225() -> B.State:
  B.State{[B.Smelt{9n, 8n, 0n, 2, 1n}, B.Stock{1n, 1n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 0n, 1n, 1n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{4n, 10n, 0n, 39, 1n}, B.Belt{M.Two{M.Coal{}, 365125920, M.Coal{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [300n, 15n], 5n, True{}, False{}}

def f0k55a_00_at270() -> B.State:
  B.State{[B.Smelt{10n, 10n, 1n, 7, 1n}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 5n, 1n, 1n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{6n, 8n, 1n, 4, 1n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 413390688, M.Sand{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [273n, 30n], 10n, True{}, False{}}

def f0k55a_00_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 7n, B.Live{f0k55a_plant(), f0k55a_00_at270()}))):
  {==}

def f0k55a_00_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k55a_plant(), f0k55a_00_at225()}) == B.Live{f0k55a_plant(), f0k55a_00_at270()} : B.Live}:
  {==}

def f0k55a_00_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 7n), B.Live{f0k55a_plant(), f0k55a_00_at225()}))):
  Open.onward(45n, 7n, B.Live{f0k55a_plant(), f0k55a_00_at225()}, B.Live{f0k55a_plant(), f0k55a_00_at270()}, f0k55a_00_stage225(), f0k55a_00_from270())

def f0k55a_00_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k55a_plant(), f0k55a_00_at180()}) == B.Live{f0k55a_plant(), f0k55a_00_at225()} : B.Live}:
  {==}

def f0k55a_00_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 7n)), B.Live{f0k55a_plant(), f0k55a_00_at180()}))):
  Open.onward(45n, Nat.add(45n, 7n), B.Live{f0k55a_plant(), f0k55a_00_at180()}, B.Live{f0k55a_plant(), f0k55a_00_at225()}, f0k55a_00_stage180(), f0k55a_00_from225())

def f0k55a_00_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k55a_plant(), f0k55a_00_at135()}) == B.Live{f0k55a_plant(), f0k55a_00_at180()} : B.Live}:
  {==}

def f0k55a_00_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n))), B.Live{f0k55a_plant(), f0k55a_00_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 7n)), B.Live{f0k55a_plant(), f0k55a_00_at135()}, B.Live{f0k55a_plant(), f0k55a_00_at180()}, f0k55a_00_stage135(), f0k55a_00_from180())

def f0k55a_00_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k55a_plant(), f0k55a_00_at90()}) == B.Live{f0k55a_plant(), f0k55a_00_at135()} : B.Live}:
  {==}

def f0k55a_00_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))), B.Live{f0k55a_plant(), f0k55a_00_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n))), B.Live{f0k55a_plant(), f0k55a_00_at90()}, B.Live{f0k55a_plant(), f0k55a_00_at135()}, f0k55a_00_stage90(), f0k55a_00_from135())

def f0k55a_00_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k55a_plant(), f0k55a_00_at45()}) == B.Live{f0k55a_plant(), f0k55a_00_at90()} : B.Live}:
  {==}

def f0k55a_00_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n))))), B.Live{f0k55a_plant(), f0k55a_00_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))), B.Live{f0k55a_plant(), f0k55a_00_at45()}, B.Live{f0k55a_plant(), f0k55a_00_at90()}, f0k55a_00_stage45(), f0k55a_00_from90())

def f0k55a_00_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k55a_plant(), f0k55a_00_at0()}) == B.Live{f0k55a_plant(), f0k55a_00_at45()} : B.Live}:
  {==}

def f0k55a_00_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), B.Live{f0k55a_plant(), f0k55a_00_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n))))), B.Live{f0k55a_plant(), f0k55a_00_at0()}, B.Live{f0k55a_plant(), f0k55a_00_at45()}, f0k55a_00_stage0(), f0k55a_00_from45())

def f0k55a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h2: {Open.half(Open.rot(e2)) == False{} : Bool}, +h3: {Open.half(Open.rot(e3)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k55a_plant(), f0k55a_00_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e2), False{}, h2) : {Blank.e_Live(Canon.fresh(f0k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k55a_plant(), f0k55a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e3), False{}, h3) : {Blank.e_Live(Canon.fresh(f0k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k55a_plant(), f0k55a_start(Blank.e_Cell(B.flips_of(Open.rot(e2))), _)} : B.Live}
  f0k55a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k55a_00_sure:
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
  for +h2: {Open.half(Open.rot(e2)) == False{} : Bool}
  for +h3: {Open.half(Open.rot(e3)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), Canon.fresh(f0k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k55a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h3):
  Sure.open_sure(f0k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), B.Live{f0k55a_plant(), f0k55a_00_at0()}, f0k55a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k55a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h3), f0k55a_00_from0())

def f3k55a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h2: {OpenT.half(Open.rot(e2)) == False{} : Bool}, +h3: {OpenT.half(Open.rot(e3)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k55a_plant(), f0k55a_00_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e2), False{}, h2) : {BlankN.e_Live(Canon.fresh(f3k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k55a_plant()), f3k55a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e3), False{}, h3) : {BlankN.e_Live(Canon.fresh(f3k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k55a_plant()), f3k55a_start(BlankN.e_Cell(B.flips_of(Open.rot(e2))), _)} : B.Live}
  f3k55a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k55a_00_sure:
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
  for +h2: {OpenT.half(Open.rot(e2)) == False{} : Bool}
  for +h3: {OpenT.half(Open.rot(e3)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), Canon.fresh(f3k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k55a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h3):
  Sure.turned_sure(f3k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), B.Live{f0k55a_plant(), f0k55a_00_at0()}, f3k55a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k55a_flat(), f3k55a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h3), f0k55a_00_from0())

# ---- f0k55a_01: a leak after 277 ticks. e2 at 8, 0 starts with True{}, e3 at 2, 0 starts with False{} ----

def f0k55a_01_at0() -> B.State:
  f0k55a_start(Open.turned(True{}), Open.turned(False{}))

def f0k55a_01_at45() -> B.State:
  B.State{[B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 0n, 1n, 1n, 0n}, B.Still{}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 365125920, M.Coal{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [135n, 15n], 5n, True{}, False{}}

def f0k55a_01_at90() -> B.State:
  B.State{[B.Smelt{5n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 5n, 2n, 2n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 17n, 16n], [150n, 30n], 10n, True{}, False{}}

def f0k55a_01_at135() -> B.State:
  B.State{[B.Smelt{9n, 5n, 0n, 32, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{9n, 2n, 0n, 23, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 17n, 16n], [285n, 45n], 15n, True{}, False{}}

def f0k55a_01_at180() -> B.State:
  B.State{[B.Smelt{9n, 10n, 0n, 37, 1n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 1n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{2n, 6n, 0n, 34, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 9n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [251n, 0n], 0n, True{}, False{}}

def f0k55a_01_at225() -> B.State:
  B.State{[B.Smelt{9n, 8n, 0n, 2, 1n}, B.Stock{1n, 1n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 0n, 1n, 1n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{4n, 10n, 0n, 39, 1n}, B.Belt{M.Two{M.Coal{}, 365125920, M.Coal{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [300n, 15n], 5n, True{}, False{}}

def f0k55a_01_at270() -> B.State:
  B.State{[B.Smelt{10n, 10n, 1n, 7, 1n}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 5n, 1n, 1n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{6n, 8n, 1n, 4, 1n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 413390688, M.Sand{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 4n, 5n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [273n, 30n], 10n, True{}, False{}}

def f0k55a_01_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 7n, B.Live{f0k55a_plant(), f0k55a_01_at270()}))):
  {==}

def f0k55a_01_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k55a_plant(), f0k55a_01_at225()}) == B.Live{f0k55a_plant(), f0k55a_01_at270()} : B.Live}:
  {==}

def f0k55a_01_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 7n), B.Live{f0k55a_plant(), f0k55a_01_at225()}))):
  Open.onward(45n, 7n, B.Live{f0k55a_plant(), f0k55a_01_at225()}, B.Live{f0k55a_plant(), f0k55a_01_at270()}, f0k55a_01_stage225(), f0k55a_01_from270())

def f0k55a_01_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k55a_plant(), f0k55a_01_at180()}) == B.Live{f0k55a_plant(), f0k55a_01_at225()} : B.Live}:
  {==}

def f0k55a_01_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 7n)), B.Live{f0k55a_plant(), f0k55a_01_at180()}))):
  Open.onward(45n, Nat.add(45n, 7n), B.Live{f0k55a_plant(), f0k55a_01_at180()}, B.Live{f0k55a_plant(), f0k55a_01_at225()}, f0k55a_01_stage180(), f0k55a_01_from225())

def f0k55a_01_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k55a_plant(), f0k55a_01_at135()}) == B.Live{f0k55a_plant(), f0k55a_01_at180()} : B.Live}:
  {==}

def f0k55a_01_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n))), B.Live{f0k55a_plant(), f0k55a_01_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 7n)), B.Live{f0k55a_plant(), f0k55a_01_at135()}, B.Live{f0k55a_plant(), f0k55a_01_at180()}, f0k55a_01_stage135(), f0k55a_01_from180())

def f0k55a_01_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k55a_plant(), f0k55a_01_at90()}) == B.Live{f0k55a_plant(), f0k55a_01_at135()} : B.Live}:
  {==}

def f0k55a_01_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))), B.Live{f0k55a_plant(), f0k55a_01_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n))), B.Live{f0k55a_plant(), f0k55a_01_at90()}, B.Live{f0k55a_plant(), f0k55a_01_at135()}, f0k55a_01_stage90(), f0k55a_01_from135())

def f0k55a_01_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k55a_plant(), f0k55a_01_at45()}) == B.Live{f0k55a_plant(), f0k55a_01_at90()} : B.Live}:
  {==}

def f0k55a_01_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n))))), B.Live{f0k55a_plant(), f0k55a_01_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))), B.Live{f0k55a_plant(), f0k55a_01_at45()}, B.Live{f0k55a_plant(), f0k55a_01_at90()}, f0k55a_01_stage45(), f0k55a_01_from90())

def f0k55a_01_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k55a_plant(), f0k55a_01_at0()}) == B.Live{f0k55a_plant(), f0k55a_01_at45()} : B.Live}:
  {==}

def f0k55a_01_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), B.Live{f0k55a_plant(), f0k55a_01_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n))))), B.Live{f0k55a_plant(), f0k55a_01_at0()}, B.Live{f0k55a_plant(), f0k55a_01_at45()}, f0k55a_01_stage0(), f0k55a_01_from45())

def f0k55a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h2: {Open.half(Open.rot(e2)) == True{} : Bool}, +h3: {Open.half(Open.rot(e3)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k55a_plant(), f0k55a_01_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e2), True{}, h2) : {Blank.e_Live(Canon.fresh(f0k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k55a_plant(), f0k55a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e3), False{}, h3) : {Blank.e_Live(Canon.fresh(f0k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k55a_plant(), f0k55a_start(Blank.e_Cell(B.flips_of(Open.rot(e2))), _)} : B.Live}
  f0k55a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k55a_01_sure:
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
  for +h2: {Open.half(Open.rot(e2)) == True{} : Bool}
  for +h3: {Open.half(Open.rot(e3)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), Canon.fresh(f0k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k55a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h3):
  Sure.open_sure(f0k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), B.Live{f0k55a_plant(), f0k55a_01_at0()}, f0k55a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k55a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h3), f0k55a_01_from0())

def f3k55a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h2: {OpenT.half(Open.rot(e2)) == True{} : Bool}, +h3: {OpenT.half(Open.rot(e3)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k55a_plant(), f0k55a_01_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e2), True{}, h2) : {BlankN.e_Live(Canon.fresh(f3k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k55a_plant()), f3k55a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e3), False{}, h3) : {BlankN.e_Live(Canon.fresh(f3k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k55a_plant()), f3k55a_start(BlankN.e_Cell(B.flips_of(Open.rot(e2))), _)} : B.Live}
  f3k55a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k55a_01_sure:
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
  for +h2: {OpenT.half(Open.rot(e2)) == True{} : Bool}
  for +h3: {OpenT.half(Open.rot(e3)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), Canon.fresh(f3k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k55a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h3):
  Sure.turned_sure(f3k55a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), B.Live{f0k55a_plant(), f0k55a_01_at0()}, f3k55a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k55a_flat(), f3k55a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h3), f0k55a_01_from0())

# ==== f0k55b: F0 K55 29 B GateUnder-End-Hub-Inert-GateUnder-Link ====

def f0k55b_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, True{}, True{}, B.bool_at(o, 3n), True{}, B.bool_at(o, 5n), True{}, True{}, B.bool_at(o, 8n), B.bool_at(o, 9n), B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f0k55b_plant() -> B.Plant:
  B.Plant{[B.Span{True{}, True{}, Some{B.Way{2n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{3n, Game.West{}}, B.Way{6n, Game.East{}}, B.Way{9n, Game.South{}}, B.Way{13n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.West{}}, B.Way{5n, Game.West{}}, B.Way{7n, Game.East{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{1n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{5n, Game.South{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.East{}}, B.Way{5n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{1n}, Some{2n}, Some{4n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Hub{[B.Way{3n, Game.North{}}, B.Way{7n, Game.West{}}, B.Way{9n, Game.East{}}, B.Way{10n, Game.South{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{6n}, Some{0n}, Some{8n}, Some{11n}}}, B.Track{43003360, False{}, Game.North{}, Some{8n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{9n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 15n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f0k55b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.phase(8n, 1n, Some{Game.Link{2n, 1n}}, e0), Open.tile(B.Smelter{}, 3n, 0n, e1), Open.phase(2n, 1n, None{}, e2), Open.tile(B.Node{}, 7n, 1n, e3), Open.tile(B.Smelter{}, 0n, 0n, e4), Open.tile(B.Underflow{}, 2n, 0n, e5), Open.tile(B.Smelter{}, 9n, 0n, e6), Open.tile(B.Smelter{}, 5n, 0n, e7), Open.tile(B.Router{}, 7n, 0n, e8), Open.tile(B.Underflow{}, 8n, 0n, e9)]}, [P.Inlet{7n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{8n, 1n, Game.North{}}], [Game.Link{7n, 1n}]}

def f0k55b_start(+c5: B.Cell, +c9: B.Cell) -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, c9, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f0k55b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k55b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k55b_plant(), f0k55b_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), Blank.e_Cell(B.flips_of(Open.rot(e9))))} : B.Live}:
  {==}

def f3k55b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.phase(1n, 2n, Some{Game.Link{1n, 8n}}, e0), Open.tile(B.Smelter{}, 0n, 6n, e1), Open.phase(1n, 8n, None{}, e2), Open.tile(B.Node{}, 1n, 3n, e3), Open.tile(B.Smelter{}, 0n, 9n, e4), Open.tile(B.Underflow{}, 0n, 8n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Smelter{}, 0n, 4n, e7), Open.tile(B.Router{}, 0n, 3n, e8), Open.tile(B.Underflow{}, 0n, 2n, e9)]}, [P.Inlet{0n, 3n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}, P.Outlet{1n, 2n, Game.East{}}], [Game.Link{1n, 3n}]}

def f3k55b_start(+c5: B.Cell, +c9: B.Cell) -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, c9, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f3k55b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k55b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k55b_plant()), f3k55b_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), BlankN.e_Cell(B.flips_of(Open.rot(e9))))} : B.Live}:
  {==}

def f0k55b_flat() -> M.Yes(Turn.flat_plant(f0k55b_plant())):
  {==}

# ---- f0k55b_10: a leak after 265 ticks. e5 at 2, 0 starts with True{}, e9 at 8, 0 starts with False{} ----

def f0k55b_10_at0() -> B.State:
  f0k55b_start(Open.turned(True{}), Open.turned(False{}))

def f0k55b_10_at45() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [75n, 15n], 5n, True{}, False{}}

def f0k55b_10_at90() -> B.State:
  B.State{[B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 2n, 3n, 2n, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Belt{M.Two{M.Coal{}, 408397728, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 10n, 11n, 17n, 16n], [150n, 30n], 10n, True{}, False{}}

def f0k55b_10_at135() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Smelt{7n, 4n, 0n, 1, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{9n, 2n, 0n, 23, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 5n, 3n, 2n, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 37580964}, 37580964, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 10n, 11n, 17n, 16n, 12n], [225n, 45n], 15n, True{}, False{}}

def f0k55b_10_at180() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{1n, 7n, 0n, 9, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Smelt{10n, 7n, 0n, 6, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 2n, 3n, 3n, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 10n, 11n, 17n, 16n, 12n], [300n, 0n], 0n, True{}, False{}}

def f0k55b_10_at225() -> B.State:
  B.State{[B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{4n, 8n, 0n, 14, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Smelt{10n, 10n, 0n, 11, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 3n, 3n, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 281857216, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 10n, 11n, 17n, 16n, 12n], [295n, 15n], 5n, True{}, False{}}

def f0k55b_10_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 40n, B.Live{f0k55b_plant(), f0k55b_10_at225()}))):
  {==}

def f0k55b_10_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k55b_plant(), f0k55b_10_at180()}) == B.Live{f0k55b_plant(), f0k55b_10_at225()} : B.Live}:
  {==}

def f0k55b_10_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 40n), B.Live{f0k55b_plant(), f0k55b_10_at180()}))):
  Open.onward(45n, 40n, B.Live{f0k55b_plant(), f0k55b_10_at180()}, B.Live{f0k55b_plant(), f0k55b_10_at225()}, f0k55b_10_stage180(), f0k55b_10_from225())

def f0k55b_10_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k55b_plant(), f0k55b_10_at135()}) == B.Live{f0k55b_plant(), f0k55b_10_at180()} : B.Live}:
  {==}

def f0k55b_10_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 40n)), B.Live{f0k55b_plant(), f0k55b_10_at135()}))):
  Open.onward(45n, Nat.add(45n, 40n), B.Live{f0k55b_plant(), f0k55b_10_at135()}, B.Live{f0k55b_plant(), f0k55b_10_at180()}, f0k55b_10_stage135(), f0k55b_10_from180())

def f0k55b_10_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k55b_plant(), f0k55b_10_at90()}) == B.Live{f0k55b_plant(), f0k55b_10_at135()} : B.Live}:
  {==}

def f0k55b_10_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))), B.Live{f0k55b_plant(), f0k55b_10_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 40n)), B.Live{f0k55b_plant(), f0k55b_10_at90()}, B.Live{f0k55b_plant(), f0k55b_10_at135()}, f0k55b_10_stage90(), f0k55b_10_from135())

def f0k55b_10_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k55b_plant(), f0k55b_10_at45()}) == B.Live{f0k55b_plant(), f0k55b_10_at90()} : B.Live}:
  {==}

def f0k55b_10_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n)))), B.Live{f0k55b_plant(), f0k55b_10_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))), B.Live{f0k55b_plant(), f0k55b_10_at45()}, B.Live{f0k55b_plant(), f0k55b_10_at90()}, f0k55b_10_stage45(), f0k55b_10_from90())

def f0k55b_10_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k55b_plant(), f0k55b_10_at0()}) == B.Live{f0k55b_plant(), f0k55b_10_at45()} : B.Live}:
  {==}

def f0k55b_10_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))))), B.Live{f0k55b_plant(), f0k55b_10_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n)))), B.Live{f0k55b_plant(), f0k55b_10_at0()}, B.Live{f0k55b_plant(), f0k55b_10_at45()}, f0k55b_10_stage0(), f0k55b_10_from45())

def f0k55b_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}, +h9: {Open.half(Open.rot(e9)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k55b_plant(), f0k55b_10_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k55b_plant(), f0k55b_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e9), False{}, h9) : {Blank.e_Live(Canon.fresh(f0k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k55b_plant(), f0k55b_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f0k55b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k55b_10_sure:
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
  for +h9: {Open.half(Open.rot(e9)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))))), Canon.fresh(f0k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55b_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k55b_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h9):
  Sure.open_sure(f0k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))))), B.Live{f0k55b_plant(), f0k55b_10_at0()}, f0k55b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k55b_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h9), f0k55b_10_from0())

def f3k55b_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}, +h9: {OpenT.half(Open.rot(e9)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k55b_plant(), f0k55b_10_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k55b_plant()), f3k55b_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e9), False{}, h9) : {BlankN.e_Live(Canon.fresh(f3k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k55b_plant()), f3k55b_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f3k55b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k55b_10_sure:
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
  for +h9: {OpenT.half(Open.rot(e9)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))))), Canon.fresh(f3k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55b_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k55b_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h9):
  Sure.turned_sure(f3k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))))), B.Live{f0k55b_plant(), f0k55b_10_at0()}, f3k55b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k55b_flat(), f3k55b_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h9), f0k55b_10_from0())

# ---- f0k55b_11: a leak after 265 ticks. e5 at 2, 0 starts with True{}, e9 at 8, 0 starts with True{} ----

def f0k55b_11_at0() -> B.State:
  f0k55b_start(Open.turned(True{}), Open.turned(True{}))

def f0k55b_11_at45() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [75n, 15n], 5n, True{}, False{}}

def f0k55b_11_at90() -> B.State:
  B.State{[B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 2n, 3n, 2n, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Belt{M.Two{M.Coal{}, 408397728, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 10n, 11n, 17n, 16n], [150n, 30n], 10n, True{}, False{}}

def f0k55b_11_at135() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Smelt{7n, 4n, 0n, 1, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{9n, 2n, 0n, 23, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 5n, 3n, 2n, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 37580964}, 37580964, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 10n, 11n, 17n, 16n, 12n], [225n, 45n], 15n, True{}, False{}}

def f0k55b_11_at180() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{1n, 7n, 0n, 9, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Smelt{10n, 7n, 0n, 6, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 2n, 3n, 3n, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 10n, 11n, 17n, 16n, 12n], [300n, 0n], 0n, True{}, False{}}

def f0k55b_11_at225() -> B.State:
  B.State{[B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{4n, 8n, 0n, 14, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Smelt{10n, 10n, 0n, 11, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 3n, 3n, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 281857216, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 7n, 8n, 10n, 11n, 17n, 16n, 12n], [295n, 15n], 5n, True{}, False{}}

def f0k55b_11_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 40n, B.Live{f0k55b_plant(), f0k55b_11_at225()}))):
  {==}

def f0k55b_11_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k55b_plant(), f0k55b_11_at180()}) == B.Live{f0k55b_plant(), f0k55b_11_at225()} : B.Live}:
  {==}

def f0k55b_11_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 40n), B.Live{f0k55b_plant(), f0k55b_11_at180()}))):
  Open.onward(45n, 40n, B.Live{f0k55b_plant(), f0k55b_11_at180()}, B.Live{f0k55b_plant(), f0k55b_11_at225()}, f0k55b_11_stage180(), f0k55b_11_from225())

def f0k55b_11_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k55b_plant(), f0k55b_11_at135()}) == B.Live{f0k55b_plant(), f0k55b_11_at180()} : B.Live}:
  {==}

def f0k55b_11_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 40n)), B.Live{f0k55b_plant(), f0k55b_11_at135()}))):
  Open.onward(45n, Nat.add(45n, 40n), B.Live{f0k55b_plant(), f0k55b_11_at135()}, B.Live{f0k55b_plant(), f0k55b_11_at180()}, f0k55b_11_stage135(), f0k55b_11_from180())

def f0k55b_11_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k55b_plant(), f0k55b_11_at90()}) == B.Live{f0k55b_plant(), f0k55b_11_at135()} : B.Live}:
  {==}

def f0k55b_11_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))), B.Live{f0k55b_plant(), f0k55b_11_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 40n)), B.Live{f0k55b_plant(), f0k55b_11_at90()}, B.Live{f0k55b_plant(), f0k55b_11_at135()}, f0k55b_11_stage90(), f0k55b_11_from135())

def f0k55b_11_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k55b_plant(), f0k55b_11_at45()}) == B.Live{f0k55b_plant(), f0k55b_11_at90()} : B.Live}:
  {==}

def f0k55b_11_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n)))), B.Live{f0k55b_plant(), f0k55b_11_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))), B.Live{f0k55b_plant(), f0k55b_11_at45()}, B.Live{f0k55b_plant(), f0k55b_11_at90()}, f0k55b_11_stage45(), f0k55b_11_from90())

def f0k55b_11_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k55b_plant(), f0k55b_11_at0()}) == B.Live{f0k55b_plant(), f0k55b_11_at45()} : B.Live}:
  {==}

def f0k55b_11_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))))), B.Live{f0k55b_plant(), f0k55b_11_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n)))), B.Live{f0k55b_plant(), f0k55b_11_at0()}, B.Live{f0k55b_plant(), f0k55b_11_at45()}, f0k55b_11_stage0(), f0k55b_11_from45())

def f0k55b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}, +h9: {Open.half(Open.rot(e9)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k55b_plant(), f0k55b_11_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k55b_plant(), f0k55b_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e9), True{}, h9) : {Blank.e_Live(Canon.fresh(f0k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k55b_plant(), f0k55b_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f0k55b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k55b_11_sure:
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
  for +h9: {Open.half(Open.rot(e9)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))))), Canon.fresh(f0k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55b_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k55b_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h9):
  Sure.open_sure(f0k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))))), B.Live{f0k55b_plant(), f0k55b_11_at0()}, f0k55b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k55b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h9), f0k55b_11_from0())

def f3k55b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}, +h9: {OpenT.half(Open.rot(e9)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k55b_plant(), f0k55b_11_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k55b_plant()), f3k55b_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e9), True{}, h9) : {BlankN.e_Live(Canon.fresh(f3k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k55b_plant()), f3k55b_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f3k55b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k55b_11_sure:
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
  for +h9: {OpenT.half(Open.rot(e9)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))))), Canon.fresh(f3k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55b_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k55b_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h9):
  Sure.turned_sure(f3k55b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k55b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 40n))))), B.Live{f0k55b_plant(), f0k55b_11_at0()}, f3k55b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k55b_flat(), f3k55b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h9), f0k55b_11_from0())

# ==== f0k56a: F0 K56 30 B GateUnder-End-Hub-Inert-GateOver-Link ====

def f0k56a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, True{}, B.bool_at(o, 4n), True{}, True{}, B.bool_at(o, 7n), B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k56a_plant() -> B.Plant:
  B.Plant{[B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{9n}, Some{6n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{4n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Span{True{}, True{}, Some{B.Way{9n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{4n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Hub{[B.Way{1n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{10n, Game.South{}}]}, B.Gate{B.Over{}, None{}, B.Four{Some{5n}, Some{2n}, Some{7n}, Some{11n}}}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{6n, Game.West{}}]}, B.Track{43003360, False{}, Game.North{}, Some{7n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{8n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}]}

def f0k56a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 2n, 0n, e0), Open.tile(B.Smelter{}, 5n, 0n, e1), Open.phase(8n, 1n, Some{Game.Link{2n, 1n}}, e2), Open.tile(B.Smelter{}, 3n, 0n, e3), Open.tile(B.Node{}, 7n, 1n, e4), Open.tile(B.Smelter{}, 9n, 0n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Router{}, 7n, 0n, e7), Open.tile(B.Overflow{}, 8n, 0n, e8), Open.phase(2n, 1n, None{}, e9)]}, [P.Inlet{7n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{7n, 1n}]}

def f0k56a_start(+c0: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k56a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k56a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k56a_plant(), f0k56a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f3k56a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 0n, 8n, e0), Open.tile(B.Smelter{}, 0n, 4n, e1), Open.phase(1n, 2n, Some{Game.Link{1n, 8n}}, e2), Open.tile(B.Smelter{}, 0n, 6n, e3), Open.tile(B.Node{}, 1n, 3n, e4), Open.tile(B.Smelter{}, 0n, 0n, e5), Open.tile(B.Smelter{}, 0n, 9n, e6), Open.tile(B.Router{}, 0n, 3n, e7), Open.tile(B.Overflow{}, 0n, 2n, e8), Open.phase(1n, 8n, None{}, e9)]}, [P.Inlet{0n, 3n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}], [Game.Link{1n, 3n}]}

def f3k56a_start(+c0: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k56a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k56a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k56a_plant()), f3k56a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f0k56a_flat() -> M.Yes(Turn.flat_plant(f0k56a_plant())):
  {==}

# ---- f0k56a_00: a leak after 157 ticks. e0 at 2, 0 starts with False{}, e8 at 8, 0 starts with False{} ----

def f0k56a_00_at0() -> B.State:
  f0k56a_start(Open.turned(False{}), Open.turned(False{}))

def f0k56a_00_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 1n, 0n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f0k56a_00_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 6n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{4n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 10n, False{}, 7n, 1n, 0n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f0k56a_00_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 10n, False{}, 4n, 1n, 0n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 494404448, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Coal{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [105n, 45n], 15n, True{}, False{}}

def f0k56a_00_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f0k56a_plant(), f0k56a_00_at135()}))):
  {==}

def f0k56a_00_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k56a_plant(), f0k56a_00_at90()}) == B.Live{f0k56a_plant(), f0k56a_00_at135()} : B.Live}:
  {==}

def f0k56a_00_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f0k56a_plant(), f0k56a_00_at90()}))):
  Open.onward(45n, 22n, B.Live{f0k56a_plant(), f0k56a_00_at90()}, B.Live{f0k56a_plant(), f0k56a_00_at135()}, f0k56a_00_stage90(), f0k56a_00_from135())

def f0k56a_00_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k56a_plant(), f0k56a_00_at45()}) == B.Live{f0k56a_plant(), f0k56a_00_at90()} : B.Live}:
  {==}

def f0k56a_00_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f0k56a_plant(), f0k56a_00_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f0k56a_plant(), f0k56a_00_at45()}, B.Live{f0k56a_plant(), f0k56a_00_at90()}, f0k56a_00_stage45(), f0k56a_00_from90())

def f0k56a_00_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k56a_plant(), f0k56a_00_at0()}) == B.Live{f0k56a_plant(), f0k56a_00_at45()} : B.Live}:
  {==}

def f0k56a_00_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k56a_plant(), f0k56a_00_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f0k56a_plant(), f0k56a_00_at0()}, B.Live{f0k56a_plant(), f0k56a_00_at45()}, f0k56a_00_stage0(), f0k56a_00_from45())

def f0k56a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k56a_plant(), f0k56a_00_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f0k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k56a_plant(), f0k56a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f0k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k56a_plant(), f0k56a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f0k56a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k56a_00_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f0k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k56a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f0k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k56a_plant(), f0k56a_00_at0()}, f0k56a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k56a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k56a_00_from0())

def f3k56a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k56a_plant(), f0k56a_00_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f3k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k56a_plant()), f3k56a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f3k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k56a_plant()), f3k56a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f3k56a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k56a_00_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f3k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k56a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f3k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k56a_plant(), f0k56a_00_at0()}, f3k56a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k56a_flat(), f3k56a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k56a_00_from0())

# ---- f0k56a_01: a leak after 157 ticks. e0 at 2, 0 starts with False{}, e8 at 8, 0 starts with True{} ----

def f0k56a_01_at0() -> B.State:
  f0k56a_start(Open.turned(False{}), Open.turned(True{}))

def f0k56a_01_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 1n, 0n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f0k56a_01_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 6n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{4n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 10n, False{}, 7n, 1n, 0n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f0k56a_01_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 10n, False{}, 4n, 1n, 0n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 494404448, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Coal{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [105n, 45n], 15n, True{}, False{}}

def f0k56a_01_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f0k56a_plant(), f0k56a_01_at135()}))):
  {==}

def f0k56a_01_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k56a_plant(), f0k56a_01_at90()}) == B.Live{f0k56a_plant(), f0k56a_01_at135()} : B.Live}:
  {==}

def f0k56a_01_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f0k56a_plant(), f0k56a_01_at90()}))):
  Open.onward(45n, 22n, B.Live{f0k56a_plant(), f0k56a_01_at90()}, B.Live{f0k56a_plant(), f0k56a_01_at135()}, f0k56a_01_stage90(), f0k56a_01_from135())

def f0k56a_01_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k56a_plant(), f0k56a_01_at45()}) == B.Live{f0k56a_plant(), f0k56a_01_at90()} : B.Live}:
  {==}

def f0k56a_01_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f0k56a_plant(), f0k56a_01_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f0k56a_plant(), f0k56a_01_at45()}, B.Live{f0k56a_plant(), f0k56a_01_at90()}, f0k56a_01_stage45(), f0k56a_01_from90())

def f0k56a_01_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k56a_plant(), f0k56a_01_at0()}) == B.Live{f0k56a_plant(), f0k56a_01_at45()} : B.Live}:
  {==}

def f0k56a_01_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k56a_plant(), f0k56a_01_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f0k56a_plant(), f0k56a_01_at0()}, B.Live{f0k56a_plant(), f0k56a_01_at45()}, f0k56a_01_stage0(), f0k56a_01_from45())

def f0k56a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k56a_plant(), f0k56a_01_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f0k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k56a_plant(), f0k56a_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f0k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k56a_plant(), f0k56a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f0k56a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k56a_01_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f0k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k56a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f0k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k56a_plant(), f0k56a_01_at0()}, f0k56a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k56a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k56a_01_from0())

def f3k56a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k56a_plant(), f0k56a_01_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f3k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k56a_plant()), f3k56a_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f3k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k56a_plant()), f3k56a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f3k56a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k56a_01_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f3k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k56a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f3k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k56a_plant(), f0k56a_01_at0()}, f3k56a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k56a_flat(), f3k56a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k56a_01_from0())

# ---- f0k56a_10: a leak after 157 ticks. e0 at 2, 0 starts with True{}, e8 at 8, 0 starts with False{} ----

def f0k56a_10_at0() -> B.State:
  f0k56a_start(Open.turned(True{}), Open.turned(False{}))

def f0k56a_10_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{4n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 1n, 0n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f0k56a_10_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 6n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 10n, False{}, 7n, 1n, 0n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f0k56a_10_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 10n, False{}, 4n, 1n, 0n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 494404448, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Coal{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [105n, 45n], 15n, True{}, False{}}

def f0k56a_10_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f0k56a_plant(), f0k56a_10_at135()}))):
  {==}

def f0k56a_10_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k56a_plant(), f0k56a_10_at90()}) == B.Live{f0k56a_plant(), f0k56a_10_at135()} : B.Live}:
  {==}

def f0k56a_10_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f0k56a_plant(), f0k56a_10_at90()}))):
  Open.onward(45n, 22n, B.Live{f0k56a_plant(), f0k56a_10_at90()}, B.Live{f0k56a_plant(), f0k56a_10_at135()}, f0k56a_10_stage90(), f0k56a_10_from135())

def f0k56a_10_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k56a_plant(), f0k56a_10_at45()}) == B.Live{f0k56a_plant(), f0k56a_10_at90()} : B.Live}:
  {==}

def f0k56a_10_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f0k56a_plant(), f0k56a_10_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f0k56a_plant(), f0k56a_10_at45()}, B.Live{f0k56a_plant(), f0k56a_10_at90()}, f0k56a_10_stage45(), f0k56a_10_from90())

def f0k56a_10_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k56a_plant(), f0k56a_10_at0()}) == B.Live{f0k56a_plant(), f0k56a_10_at45()} : B.Live}:
  {==}

def f0k56a_10_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k56a_plant(), f0k56a_10_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f0k56a_plant(), f0k56a_10_at0()}, B.Live{f0k56a_plant(), f0k56a_10_at45()}, f0k56a_10_stage0(), f0k56a_10_from45())

def f0k56a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k56a_plant(), f0k56a_10_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f0k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k56a_plant(), f0k56a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f0k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k56a_plant(), f0k56a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f0k56a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k56a_10_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f0k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k56a_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f0k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k56a_plant(), f0k56a_10_at0()}, f0k56a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k56a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k56a_10_from0())

def f3k56a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k56a_plant(), f0k56a_10_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f3k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k56a_plant()), f3k56a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f3k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k56a_plant()), f3k56a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f3k56a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k56a_10_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f3k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k56a_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f3k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k56a_plant(), f0k56a_10_at0()}, f3k56a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k56a_flat(), f3k56a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k56a_10_from0())

# ---- f0k56a_11: a leak after 157 ticks. e0 at 2, 0 starts with True{}, e8 at 8, 0 starts with True{} ----

def f0k56a_11_at0() -> B.State:
  f0k56a_start(Open.turned(True{}), Open.turned(True{}))

def f0k56a_11_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{4n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 1n, 0n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f0k56a_11_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 6n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 10n, False{}, 7n, 1n, 0n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f0k56a_11_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 10n, False{}, 4n, 1n, 0n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 494404448, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Coal{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [105n, 45n], 15n, True{}, False{}}

def f0k56a_11_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f0k56a_plant(), f0k56a_11_at135()}))):
  {==}

def f0k56a_11_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k56a_plant(), f0k56a_11_at90()}) == B.Live{f0k56a_plant(), f0k56a_11_at135()} : B.Live}:
  {==}

def f0k56a_11_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f0k56a_plant(), f0k56a_11_at90()}))):
  Open.onward(45n, 22n, B.Live{f0k56a_plant(), f0k56a_11_at90()}, B.Live{f0k56a_plant(), f0k56a_11_at135()}, f0k56a_11_stage90(), f0k56a_11_from135())

def f0k56a_11_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k56a_plant(), f0k56a_11_at45()}) == B.Live{f0k56a_plant(), f0k56a_11_at90()} : B.Live}:
  {==}

def f0k56a_11_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f0k56a_plant(), f0k56a_11_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f0k56a_plant(), f0k56a_11_at45()}, B.Live{f0k56a_plant(), f0k56a_11_at90()}, f0k56a_11_stage45(), f0k56a_11_from90())

def f0k56a_11_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k56a_plant(), f0k56a_11_at0()}) == B.Live{f0k56a_plant(), f0k56a_11_at45()} : B.Live}:
  {==}

def f0k56a_11_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k56a_plant(), f0k56a_11_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f0k56a_plant(), f0k56a_11_at0()}, B.Live{f0k56a_plant(), f0k56a_11_at45()}, f0k56a_11_stage0(), f0k56a_11_from45())

def f0k56a_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k56a_plant(), f0k56a_11_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f0k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k56a_plant(), f0k56a_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f0k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k56a_plant(), f0k56a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f0k56a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k56a_11_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f0k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k56a_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f0k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k56a_plant(), f0k56a_11_at0()}, f0k56a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k56a_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k56a_11_from0())

def f3k56a_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k56a_plant(), f0k56a_11_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f3k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k56a_plant()), f3k56a_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f3k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k56a_plant()), f3k56a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f3k56a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k56a_11_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f3k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k56a_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f3k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k56a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f0k56a_plant(), f0k56a_11_at0()}, f3k56a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k56a_flat(), f3k56a_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k56a_11_from0())
