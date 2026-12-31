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

# ==== f0k14a: F0 K14 9 B End-GateUnder-Inert-GateOver-Link-Hub ====

def f0k14a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), B.bool_at(o, 1n), True{}, True{}, True{}, True{}, True{}, True{}, B.bool_at(o, 8n), B.bool_at(o, 9n), B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f0k14a_plant() -> B.Plant:
  B.Plant{[B.Hub{[B.Way{2n, Game.South{}}, B.Way{5n, Game.East{}}, B.Way{9n, Game.West{}}, B.Way{11n, Game.North{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{7n}, Some{12n}, Some{4n}, Some{3n}}}, B.Span{True{}, True{}, Some{B.Way{3n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{0n, Game.North{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.West{}}, B.Way{13n, Game.South{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{1n, Game.North{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.East{}}, B.Way{3n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{2n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{3n, Game.West{}}, B.Way{6n, Game.East{}}]}, B.Fixed{}, B.Gate{B.Over{}, None{}, B.Four{Some{0n}, Some{10n}, Some{6n}, Some{8n}}}, B.Track{43003360, False{}, Game.South{}, Some{9n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{0n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 15n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f0k14a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 8n, 1n, e0), Open.tile(B.Underflow{}, 2n, 1n, e1), Open.phase(8n, 0n, Some{Game.Link{2n, 0n}}, e2), Open.phase(2n, 0n, None{}, e3), Open.tile(B.Smelter{}, 0n, 0n, e4), Open.tile(B.Smelter{}, 9n, 0n, e5), Open.tile(B.Smelter{}, 5n, 0n, e6), Open.tile(B.Smelter{}, 3n, 0n, e7), Open.tile(B.Node{}, 7n, 0n, e8), Open.tile(B.Overflow{}, 7n, 1n, e9)]}, [P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 1n, Game.North{}}, P.Outlet{8n, 0n, Game.South{}}], [Game.Link{7n, 0n}]}

def f0k14a_start(+c1: B.Cell, +c9: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, c1, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, c9, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f0k14a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k14a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k14a_plant(), f0k14a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e9))))} : B.Live}:
  {==}

def f3k14a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 1n, 2n, e0), Open.tile(B.Underflow{}, 1n, 8n, e1), Open.phase(0n, 2n, Some{Game.Link{0n, 8n}}, e2), Open.phase(0n, 8n, None{}, e3), Open.tile(B.Smelter{}, 0n, 9n, e4), Open.tile(B.Smelter{}, 0n, 0n, e5), Open.tile(B.Smelter{}, 0n, 4n, e6), Open.tile(B.Smelter{}, 0n, 6n, e7), Open.tile(B.Node{}, 0n, 3n, e8), Open.tile(B.Overflow{}, 1n, 3n, e9)]}, [P.Inlet{1n, 3n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 8n, Game.East{}}, P.Outlet{0n, 2n, Game.West{}}], [Game.Link{0n, 3n}]}

def f3k14a_start(+c1: B.Cell, +c9: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, c1, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, c9, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f3k14a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k14a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k14a_plant()), f3k14a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e9))))} : B.Live}:
  {==}

def f0k14a_flat() -> M.Yes(Turn.flat_plant(f0k14a_plant())):
  {==}

# ---- f0k14a_00: a leak after 416 ticks. e1 at 2, 1 starts with False{}, e9 at 7, 1 starts with False{} ----

def f0k14a_00_at0() -> B.State:
  f0k14a_start(Open.turned(False{}), Open.turned(False{}))

def f0k14a_00_at45() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 9n, True{}, 0n, 2n, 2n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{1n, 2n, 0n, 3, 0n}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 451401088, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 75n], 5n, True{}, False{}}

def f0k14a_00_at90() -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{2n, 3n, 0n, 34, 0n}, B.Smelt{1n, 2n, 0n, 8, 2n}, B.Smelt{9n, 4n, 0n, 36, 0n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.One{M.Silicon{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [30n, 90n], 10n, True{}, False{}}

def f0k14a_00_at135() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 2n, 2n, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{2n, 4n, 0n, 39, 1n}, B.Smelt{3n, 3n, 0n, 13, 2n}, B.Smelt{10n, 2n, 0n, 1, 3n}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 344026880, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Silicon{}, 488552672, M.Silicon{}, 244276256, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [45n, 105n], 15n, True{}, False{}}

def f0k14a_00_at180() -> B.State:
  B.State{[B.Held{Some{M.Silicon{}}, 9n, True{}, 0n, 3n, 2n, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{2n, 2n, 0n, 4, 1n}, B.Smelt{5n, 3n, 0n, 18, 1n}, B.Smelt{10n, 3n, 0n, 6, 3n}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Three{M.Coal{}, 516040320, M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 338228704, M.Silicon{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [60n, 180n], 0n, True{}, False{}}

def f0k14a_00_at225() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 9n, True{}, 0n, 2n, 1n, 1n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 1n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{4n, 3n, 0n, 9, 1n}, B.Smelt{7n, 4n, 0n, 23, 2n}, B.Smelt{10n, 3n, 0n, 11, 3n}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 322391008, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 451401088, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 432181184, M.Silicon{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [75n, 255n], 5n, True{}, False{}}

def f0k14a_00_at270() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 6n, 2n, 1n, 1n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{5n, 3n, 0n, 14, 1n}, B.Smelt{9n, 4n, 0n, 28, 1n}, B.Smelt{10n, 3n, 0n, 16, 3n}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Silicon{}, 526133664, M.Silicon{}, 300647712, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [150n, 263n], 10n, True{}, False{}}

def f0k14a_00_at315() -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 2n, 1n, 1n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{7n, 4n, 0n, 19, 1n}, B.Smelt{10n, 5n, 0n, 33, 2n}, B.Smelt{10n, 4n, 0n, 21, 3n}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 451401088, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 408397728, M.Sand{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [225n, 284n], 15n, True{}, False{}}

def f0k14a_00_at360() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 7n, 2n, 1n, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{9n, 4n, 0n, 24, 1n}, B.Smelt{10n, 5n, 0n, 38, 2n}, B.Smelt{10n, 4n, 0n, 26, 3n}, B.Smelt{9n, 1n, 0n, 0, 0n}, B.Still{}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 488552672, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [240n, 274n], 0n, True{}, False{}}

def f0k14a_00_at405() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 1n, 2n, 1n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 1n, 2n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{10n, 5n, 0n, 29, 1n}, B.Smelt{10n, 3n, 0n, 3, 2n}, B.Smelt{10n, 5n, 0n, 31, 3n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 365394368, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 322391008, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 338228704, M.Coal{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [255n, 262n], 5n, True{}, False{}}

def f0k14a_00_from405() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 11n, B.Live{f0k14a_plant(), f0k14a_00_at405()}))):
  {==}

def f0k14a_00_stage360() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14a_plant(), f0k14a_00_at360()}) == B.Live{f0k14a_plant(), f0k14a_00_at405()} : B.Live}:
  {==}

def f0k14a_00_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 11n), B.Live{f0k14a_plant(), f0k14a_00_at360()}))):
  Open.onward(45n, 11n, B.Live{f0k14a_plant(), f0k14a_00_at360()}, B.Live{f0k14a_plant(), f0k14a_00_at405()}, f0k14a_00_stage360(), f0k14a_00_from405())

def f0k14a_00_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14a_plant(), f0k14a_00_at315()}) == B.Live{f0k14a_plant(), f0k14a_00_at360()} : B.Live}:
  {==}

def f0k14a_00_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 11n)), B.Live{f0k14a_plant(), f0k14a_00_at315()}))):
  Open.onward(45n, Nat.add(45n, 11n), B.Live{f0k14a_plant(), f0k14a_00_at315()}, B.Live{f0k14a_plant(), f0k14a_00_at360()}, f0k14a_00_stage315(), f0k14a_00_from360())

def f0k14a_00_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14a_plant(), f0k14a_00_at270()}) == B.Live{f0k14a_plant(), f0k14a_00_at315()} : B.Live}:
  {==}

def f0k14a_00_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))), B.Live{f0k14a_plant(), f0k14a_00_at270()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 11n)), B.Live{f0k14a_plant(), f0k14a_00_at270()}, B.Live{f0k14a_plant(), f0k14a_00_at315()}, f0k14a_00_stage270(), f0k14a_00_from315())

def f0k14a_00_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14a_plant(), f0k14a_00_at225()}) == B.Live{f0k14a_plant(), f0k14a_00_at270()} : B.Live}:
  {==}

def f0k14a_00_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))), B.Live{f0k14a_plant(), f0k14a_00_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))), B.Live{f0k14a_plant(), f0k14a_00_at225()}, B.Live{f0k14a_plant(), f0k14a_00_at270()}, f0k14a_00_stage225(), f0k14a_00_from270())

def f0k14a_00_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14a_plant(), f0k14a_00_at180()}) == B.Live{f0k14a_plant(), f0k14a_00_at225()} : B.Live}:
  {==}

def f0k14a_00_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))), B.Live{f0k14a_plant(), f0k14a_00_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))), B.Live{f0k14a_plant(), f0k14a_00_at180()}, B.Live{f0k14a_plant(), f0k14a_00_at225()}, f0k14a_00_stage180(), f0k14a_00_from225())

def f0k14a_00_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14a_plant(), f0k14a_00_at135()}) == B.Live{f0k14a_plant(), f0k14a_00_at180()} : B.Live}:
  {==}

def f0k14a_00_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))))), B.Live{f0k14a_plant(), f0k14a_00_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))), B.Live{f0k14a_plant(), f0k14a_00_at135()}, B.Live{f0k14a_plant(), f0k14a_00_at180()}, f0k14a_00_stage135(), f0k14a_00_from180())

def f0k14a_00_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14a_plant(), f0k14a_00_at90()}) == B.Live{f0k14a_plant(), f0k14a_00_at135()} : B.Live}:
  {==}

def f0k14a_00_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))), B.Live{f0k14a_plant(), f0k14a_00_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))))), B.Live{f0k14a_plant(), f0k14a_00_at90()}, B.Live{f0k14a_plant(), f0k14a_00_at135()}, f0k14a_00_stage90(), f0k14a_00_from135())

def f0k14a_00_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14a_plant(), f0k14a_00_at45()}) == B.Live{f0k14a_plant(), f0k14a_00_at90()} : B.Live}:
  {==}

def f0k14a_00_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))))))), B.Live{f0k14a_plant(), f0k14a_00_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))), B.Live{f0k14a_plant(), f0k14a_00_at45()}, B.Live{f0k14a_plant(), f0k14a_00_at90()}, f0k14a_00_stage45(), f0k14a_00_from90())

def f0k14a_00_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14a_plant(), f0k14a_00_at0()}) == B.Live{f0k14a_plant(), f0k14a_00_at45()} : B.Live}:
  {==}

def f0k14a_00_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), B.Live{f0k14a_plant(), f0k14a_00_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))))))), B.Live{f0k14a_plant(), f0k14a_00_at0()}, B.Live{f0k14a_plant(), f0k14a_00_at45()}, f0k14a_00_stage0(), f0k14a_00_from45())

def f0k14a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h9: {Open.half(Open.rot(e9)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k14a_plant(), f0k14a_00_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f0k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k14a_plant(), f0k14a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e9), False{}, h9) : {Blank.e_Live(Canon.fresh(f0k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k14a_plant(), f0k14a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f0k14a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k14a_00_leaks:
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
  for +h1: {Open.half(Open.rot(e1)) == False{} : Bool}
  for +h9: {Open.half(Open.rot(e9)) == False{} : Bool}
  for +lit: {Canon.lights(B.site(f0k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k14a_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), B.init(B.Job{f0k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f0k14a_00_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h9, lit):
  Open.open_leaks(f0k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), B.Live{f0k14a_plant(), f0k14a_00_at0()}, {==}, lit, f0k14a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k14a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h9), f0k14a_00_from0())

def f3k14a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h9: {OpenT.half(Open.rot(e9)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k14a_plant(), f0k14a_00_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f3k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k14a_plant()), f3k14a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e9), False{}, h9) : {BlankN.e_Live(Canon.fresh(f3k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k14a_plant()), f3k14a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f3k14a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k14a_00_leaks:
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
  for +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}
  for +h9: {OpenT.half(Open.rot(e9)) == False{} : Bool}
  for +lit: {Canon.lights(B.site(f3k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k14a_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), B.init(B.Job{f3k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f3k14a_00_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h9, lit):
  OpenT.turned_leaks(f3k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), B.Live{f0k14a_plant(), f0k14a_00_at0()}, {==}, lit, f3k14a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k14a_flat(), f3k14a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h9), f0k14a_00_from0())

# ==== f0k14b: F0 K14 9 B End-GateUnder-Inert-GateOver-Link-Hub ====

def f0k14b_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, B.bool_at(o, 3n), True{}, B.bool_at(o, 5n), True{}, True{}, B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f0k14b_plant() -> B.Plant:
  B.Plant{[B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{4n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{1n}, Some{12n}, Some{7n}, Some{4n}}}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{1n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{7n, Game.West{}}]}, B.Gate{B.Over{}, None{}, B.Four{Some{8n}, Some{10n}, Some{9n}, Some{0n}}}, B.Span{True{}, True{}, Some{B.Way{4n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{8n, Game.North{}}, B.Way{13n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}]}, B.Hub{[B.Way{2n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.South{}}, B.Way{11n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{1n, Game.West{}}, B.Way{5n, Game.East{}}]}, B.Track{43003360, False{}, Game.South{}, Some{5n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{8n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 15n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f0k14b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Node{}, 7n, 0n, e0), Open.tile(B.Smelter{}, 3n, 0n, e1), Open.tile(B.Smelter{}, 9n, 0n, e2), Open.tile(B.Underflow{}, 2n, 1n, e3), Open.phase(2n, 0n, None{}, e4), Open.tile(B.Overflow{}, 7n, 1n, e5), Open.phase(8n, 0n, Some{Game.Link{2n, 0n}}, e6), Open.tile(B.Smelter{}, 0n, 0n, e7), Open.tile(B.Router{}, 8n, 1n, e8), Open.tile(B.Smelter{}, 5n, 0n, e9)]}, [P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 1n, Game.North{}}, P.Outlet{8n, 0n, Game.South{}}], [Game.Link{7n, 0n}]}

def f0k14b_start(+c3: B.Cell, +c5: B.Cell) -> B.State:
  B.State{[B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c3, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c5, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f0k14b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k14b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k14b_plant(), f0k14b_start(Blank.e_Cell(B.flips_of(Open.rot(e3))), Blank.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f3k14b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Node{}, 0n, 3n, e0), Open.tile(B.Smelter{}, 0n, 6n, e1), Open.tile(B.Smelter{}, 0n, 0n, e2), Open.tile(B.Underflow{}, 1n, 8n, e3), Open.phase(0n, 8n, None{}, e4), Open.tile(B.Overflow{}, 1n, 3n, e5), Open.phase(0n, 2n, Some{Game.Link{0n, 8n}}, e6), Open.tile(B.Smelter{}, 0n, 9n, e7), Open.tile(B.Router{}, 1n, 2n, e8), Open.tile(B.Smelter{}, 0n, 4n, e9)]}, [P.Inlet{1n, 3n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 8n, Game.East{}}, P.Outlet{0n, 2n, Game.West{}}], [Game.Link{0n, 3n}]}

def f3k14b_start(+c3: B.Cell, +c5: B.Cell) -> B.State:
  B.State{[B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c3, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c5, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f3k14b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k14b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k14b_plant()), f3k14b_start(BlankN.e_Cell(B.flips_of(Open.rot(e3))), BlankN.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f0k14b_flat() -> M.Yes(Turn.flat_plant(f0k14b_plant())):
  {==}

# ---- f0k14b_01: a leak after 424 ticks. e3 at 2, 1 starts with False{}, e5 at 7, 1 starts with True{} ----

def f0k14b_01_at0() -> B.State:
  f0k14b_start(Open.turned(False{}), Open.turned(True{}))

def f0k14b_01_at45() -> B.State:
  B.State{[B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{1n, 2n, 0n, 8, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 11n, False{}, 4n, 1n, 3n, 0n}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k14b_01_at90() -> B.State:
  B.State{[B.Still{}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{2n, 3n, 0n, 13, 1n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{2n, 3n, 0n, 21, 0n}, B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 3n}, B.Smelt{8n, 2n, 0n, 2, 3n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 451401088, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 244276256}, 244276256, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 90n], 10n, True{}, False{}}

def f0k14b_01_at135() -> B.State:
  B.State{[B.Still{}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{3n, 3n, 0n, 18, 1n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{2n, 3n, 0n, 26, 1n}, B.Held{Some{M.Silicon{}}, 5n, True{}, 0n, 2n, 1n, 3n}, B.Smelt{10n, 3n, 0n, 7, 3n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Silicon{}, 281857216}, 281857216, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 105n], 15n, True{}, False{}}

def f0k14b_01_at180() -> B.State:
  B.State{[B.Still{}, B.Smelt{2n, 2n, 0n, 6, 0n}, B.Smelt{5n, 4n, 0n, 23, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{3n, 3n, 0n, 31, 1n}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 1n, 3n, 3n}, B.Smelt{10n, 3n, 0n, 12, 3n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 357019200, M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [120n, 120n], 0n, True{}, False{}}

def f0k14b_01_at225() -> B.State:
  B.State{[B.Still{}, B.Smelt{2n, 0n, 0n, 0, 1n}, B.Smelt{7n, 4n, 0n, 28, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Smelt{4n, 3n, 0n, 34, 1n}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 2n, 3n, 3n}, B.Smelt{10n, 4n, 0n, 17, 3n}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Silicon{}, 450971680, M.Silicon{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [195n, 195n], 5n, True{}, False{}}

def f0k14b_01_at270() -> B.State:
  B.State{[B.Still{}, B.Smelt{3n, 0n, 0n, 0, 1n}, B.Smelt{10n, 5n, 0n, 33, 1n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{6n, 4n, 0n, 39, 1n}, B.Held{Some{M.Sand{}}, 11n, False{}, 1n, 1n, 1n, 3n}, B.Smelt{10n, 4n, 0n, 22, 3n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 344026880, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Silicon{}, 169114336}, 169114336, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [150n, 210n], 10n, True{}, False{}}

def f0k14b_01_at315() -> B.State:
  B.State{[B.Still{}, B.Smelt{3n, 1n, 0n, 0, 1n}, B.Smelt{10n, 5n, 0n, 38, 1n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{8n, 1n, 0n, 0, 1n}, B.Held{None{}, 0n, False{}, 0n, 3n, 3n, 3n}, B.Smelt{10n, 5n, 0n, 27, 3n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Silicon{}, 319438208, M.Silicon{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [285n, 285n], 15n, True{}, False{}}

def f0k14b_01_at360() -> B.State:
  B.State{[B.Still{}, B.Smelt{7n, 1n, 0n, 0, 1n}, B.Smelt{10n, 4n, 0n, 3, 1n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{9n, 2n, 0n, 3, 1n}, B.Held{Some{M.Sand{}}, 11n, False{}, 2n, 1n, 1n, 3n}, B.Smelt{10n, 5n, 0n, 32, 3n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Silicon{}, 432181184, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [290n, 279n], 0n, True{}, False{}}

def f0k14b_01_at405() -> B.State:
  B.State{[B.Still{}, B.Smelt{10n, 1n, 0n, 0, 1n}, B.Smelt{10n, 4n, 0n, 8, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{9n, 2n, 1n, 8, 1n}, B.Held{None{}, 0n, False{}, 0n, 3n, 1n, 3n}, B.Smelt{10n, 6n, 0n, 37, 3n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Silicon{}, 469762176, M.Coal{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [251n, 300n], 5n, True{}, False{}}

def f0k14b_01_from405() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 19n, B.Live{f0k14b_plant(), f0k14b_01_at405()}))):
  {==}

def f0k14b_01_stage360() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14b_plant(), f0k14b_01_at360()}) == B.Live{f0k14b_plant(), f0k14b_01_at405()} : B.Live}:
  {==}

def f0k14b_01_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 19n), B.Live{f0k14b_plant(), f0k14b_01_at360()}))):
  Open.onward(45n, 19n, B.Live{f0k14b_plant(), f0k14b_01_at360()}, B.Live{f0k14b_plant(), f0k14b_01_at405()}, f0k14b_01_stage360(), f0k14b_01_from405())

def f0k14b_01_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14b_plant(), f0k14b_01_at315()}) == B.Live{f0k14b_plant(), f0k14b_01_at360()} : B.Live}:
  {==}

def f0k14b_01_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 19n)), B.Live{f0k14b_plant(), f0k14b_01_at315()}))):
  Open.onward(45n, Nat.add(45n, 19n), B.Live{f0k14b_plant(), f0k14b_01_at315()}, B.Live{f0k14b_plant(), f0k14b_01_at360()}, f0k14b_01_stage315(), f0k14b_01_from360())

def f0k14b_01_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14b_plant(), f0k14b_01_at270()}) == B.Live{f0k14b_plant(), f0k14b_01_at315()} : B.Live}:
  {==}

def f0k14b_01_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))), B.Live{f0k14b_plant(), f0k14b_01_at270()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 19n)), B.Live{f0k14b_plant(), f0k14b_01_at270()}, B.Live{f0k14b_plant(), f0k14b_01_at315()}, f0k14b_01_stage270(), f0k14b_01_from315())

def f0k14b_01_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14b_plant(), f0k14b_01_at225()}) == B.Live{f0k14b_plant(), f0k14b_01_at270()} : B.Live}:
  {==}

def f0k14b_01_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))), B.Live{f0k14b_plant(), f0k14b_01_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))), B.Live{f0k14b_plant(), f0k14b_01_at225()}, B.Live{f0k14b_plant(), f0k14b_01_at270()}, f0k14b_01_stage225(), f0k14b_01_from270())

def f0k14b_01_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14b_plant(), f0k14b_01_at180()}) == B.Live{f0k14b_plant(), f0k14b_01_at225()} : B.Live}:
  {==}

def f0k14b_01_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))), B.Live{f0k14b_plant(), f0k14b_01_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))), B.Live{f0k14b_plant(), f0k14b_01_at180()}, B.Live{f0k14b_plant(), f0k14b_01_at225()}, f0k14b_01_stage180(), f0k14b_01_from225())

def f0k14b_01_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14b_plant(), f0k14b_01_at135()}) == B.Live{f0k14b_plant(), f0k14b_01_at180()} : B.Live}:
  {==}

def f0k14b_01_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))))), B.Live{f0k14b_plant(), f0k14b_01_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))), B.Live{f0k14b_plant(), f0k14b_01_at135()}, B.Live{f0k14b_plant(), f0k14b_01_at180()}, f0k14b_01_stage135(), f0k14b_01_from180())

def f0k14b_01_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14b_plant(), f0k14b_01_at90()}) == B.Live{f0k14b_plant(), f0k14b_01_at135()} : B.Live}:
  {==}

def f0k14b_01_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))), B.Live{f0k14b_plant(), f0k14b_01_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))))), B.Live{f0k14b_plant(), f0k14b_01_at90()}, B.Live{f0k14b_plant(), f0k14b_01_at135()}, f0k14b_01_stage90(), f0k14b_01_from135())

def f0k14b_01_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14b_plant(), f0k14b_01_at45()}) == B.Live{f0k14b_plant(), f0k14b_01_at90()} : B.Live}:
  {==}

def f0k14b_01_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))))))), B.Live{f0k14b_plant(), f0k14b_01_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))), B.Live{f0k14b_plant(), f0k14b_01_at45()}, B.Live{f0k14b_plant(), f0k14b_01_at90()}, f0k14b_01_stage45(), f0k14b_01_from90())

def f0k14b_01_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14b_plant(), f0k14b_01_at0()}) == B.Live{f0k14b_plant(), f0k14b_01_at45()} : B.Live}:
  {==}

def f0k14b_01_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), B.Live{f0k14b_plant(), f0k14b_01_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))))))), B.Live{f0k14b_plant(), f0k14b_01_at0()}, B.Live{f0k14b_plant(), f0k14b_01_at45()}, f0k14b_01_stage0(), f0k14b_01_from45())

def f0k14b_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h3: {Open.half(Open.rot(e3)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k14b_plant(), f0k14b_01_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e3), False{}, h3) : {Blank.e_Live(Canon.fresh(f0k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k14b_plant(), f0k14b_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k14b_plant(), f0k14b_start(Blank.e_Cell(B.flips_of(Open.rot(e3))), _)} : B.Live}
  f0k14b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k14b_01_leaks:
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
  for +h3: {Open.half(Open.rot(e3)) == False{} : Bool}
  for +h5: {Open.half(Open.rot(e5)) == True{} : Bool}
  for +lit: {Canon.lights(B.site(f0k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k14b_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), B.init(B.Job{f0k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f0k14b_01_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h5, lit):
  Open.open_leaks(f0k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), B.Live{f0k14b_plant(), f0k14b_01_at0()}, {==}, lit, f0k14b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k14b_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h5), f0k14b_01_from0())

def f3k14b_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h3: {OpenT.half(Open.rot(e3)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k14b_plant(), f0k14b_01_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e3), False{}, h3) : {BlankN.e_Live(Canon.fresh(f3k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k14b_plant()), f3k14b_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k14b_plant()), f3k14b_start(BlankN.e_Cell(B.flips_of(Open.rot(e3))), _)} : B.Live}
  f3k14b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k14b_01_leaks:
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
  for +h3: {OpenT.half(Open.rot(e3)) == False{} : Bool}
  for +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}
  for +lit: {Canon.lights(B.site(f3k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k14b_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), B.init(B.Job{f3k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f3k14b_01_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h5, lit):
  OpenT.turned_leaks(f3k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), B.Live{f0k14b_plant(), f0k14b_01_at0()}, {==}, lit, f3k14b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k14b_flat(), f3k14b_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h5), f0k14b_01_from0())

# ---- f0k14a_10: a leak after 416 ticks. e1 at 2, 1 starts with True{}, e9 at 7, 1 starts with False{} ----

def f0k14a_10_at0() -> B.State:
  f0k14a_start(Open.turned(True{}), Open.turned(False{}))

def f0k14a_10_at45() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 9n, True{}, 0n, 2n, 2n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{1n, 2n, 0n, 3, 0n}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 451401088, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 75n], 5n, True{}, False{}}

def f0k14a_10_at90() -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{2n, 3n, 0n, 34, 0n}, B.Smelt{1n, 2n, 0n, 8, 2n}, B.Smelt{9n, 4n, 0n, 36, 0n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.One{M.Silicon{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [30n, 90n], 10n, True{}, False{}}

def f0k14a_10_at135() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 2n, 2n, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{2n, 4n, 0n, 39, 1n}, B.Smelt{3n, 3n, 0n, 13, 2n}, B.Smelt{10n, 2n, 0n, 1, 3n}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 344026880, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Silicon{}, 488552672, M.Silicon{}, 244276256, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [45n, 105n], 15n, True{}, False{}}

def f0k14a_10_at180() -> B.State:
  B.State{[B.Held{Some{M.Silicon{}}, 9n, True{}, 0n, 3n, 2n, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{2n, 2n, 0n, 4, 1n}, B.Smelt{5n, 3n, 0n, 18, 1n}, B.Smelt{10n, 3n, 0n, 6, 3n}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Three{M.Coal{}, 516040320, M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 338228704, M.Silicon{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [60n, 180n], 0n, True{}, False{}}

def f0k14a_10_at225() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 9n, True{}, 0n, 2n, 1n, 1n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 1n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{4n, 3n, 0n, 9, 1n}, B.Smelt{7n, 4n, 0n, 23, 2n}, B.Smelt{10n, 3n, 0n, 11, 3n}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 322391008, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 451401088, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 432181184, M.Silicon{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [75n, 255n], 5n, True{}, False{}}

def f0k14a_10_at270() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 6n, 2n, 1n, 1n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{5n, 3n, 0n, 14, 1n}, B.Smelt{9n, 4n, 0n, 28, 1n}, B.Smelt{10n, 3n, 0n, 16, 3n}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Silicon{}, 526133664, M.Silicon{}, 300647712, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [150n, 263n], 10n, True{}, False{}}

def f0k14a_10_at315() -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 2n, 1n, 1n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{7n, 4n, 0n, 19, 1n}, B.Smelt{10n, 5n, 0n, 33, 2n}, B.Smelt{10n, 4n, 0n, 21, 3n}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 451401088, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 408397728, M.Sand{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [225n, 284n], 15n, True{}, False{}}

def f0k14a_10_at360() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 7n, 2n, 1n, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{9n, 4n, 0n, 24, 1n}, B.Smelt{10n, 5n, 0n, 38, 2n}, B.Smelt{10n, 4n, 0n, 26, 3n}, B.Smelt{9n, 1n, 0n, 0, 0n}, B.Still{}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 488552672, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [240n, 274n], 0n, True{}, False{}}

def f0k14a_10_at405() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 1n, 2n, 1n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 1n, 2n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{10n, 5n, 0n, 29, 1n}, B.Smelt{10n, 3n, 0n, 3, 2n}, B.Smelt{10n, 5n, 0n, 31, 3n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 365394368, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 322391008, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 338228704, M.Coal{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [255n, 262n], 5n, True{}, False{}}

def f0k14a_10_from405() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 11n, B.Live{f0k14a_plant(), f0k14a_10_at405()}))):
  {==}

def f0k14a_10_stage360() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14a_plant(), f0k14a_10_at360()}) == B.Live{f0k14a_plant(), f0k14a_10_at405()} : B.Live}:
  {==}

def f0k14a_10_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 11n), B.Live{f0k14a_plant(), f0k14a_10_at360()}))):
  Open.onward(45n, 11n, B.Live{f0k14a_plant(), f0k14a_10_at360()}, B.Live{f0k14a_plant(), f0k14a_10_at405()}, f0k14a_10_stage360(), f0k14a_10_from405())

def f0k14a_10_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14a_plant(), f0k14a_10_at315()}) == B.Live{f0k14a_plant(), f0k14a_10_at360()} : B.Live}:
  {==}

def f0k14a_10_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 11n)), B.Live{f0k14a_plant(), f0k14a_10_at315()}))):
  Open.onward(45n, Nat.add(45n, 11n), B.Live{f0k14a_plant(), f0k14a_10_at315()}, B.Live{f0k14a_plant(), f0k14a_10_at360()}, f0k14a_10_stage315(), f0k14a_10_from360())

def f0k14a_10_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14a_plant(), f0k14a_10_at270()}) == B.Live{f0k14a_plant(), f0k14a_10_at315()} : B.Live}:
  {==}

def f0k14a_10_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))), B.Live{f0k14a_plant(), f0k14a_10_at270()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 11n)), B.Live{f0k14a_plant(), f0k14a_10_at270()}, B.Live{f0k14a_plant(), f0k14a_10_at315()}, f0k14a_10_stage270(), f0k14a_10_from315())

def f0k14a_10_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14a_plant(), f0k14a_10_at225()}) == B.Live{f0k14a_plant(), f0k14a_10_at270()} : B.Live}:
  {==}

def f0k14a_10_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))), B.Live{f0k14a_plant(), f0k14a_10_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))), B.Live{f0k14a_plant(), f0k14a_10_at225()}, B.Live{f0k14a_plant(), f0k14a_10_at270()}, f0k14a_10_stage225(), f0k14a_10_from270())

def f0k14a_10_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14a_plant(), f0k14a_10_at180()}) == B.Live{f0k14a_plant(), f0k14a_10_at225()} : B.Live}:
  {==}

def f0k14a_10_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))), B.Live{f0k14a_plant(), f0k14a_10_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))), B.Live{f0k14a_plant(), f0k14a_10_at180()}, B.Live{f0k14a_plant(), f0k14a_10_at225()}, f0k14a_10_stage180(), f0k14a_10_from225())

def f0k14a_10_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14a_plant(), f0k14a_10_at135()}) == B.Live{f0k14a_plant(), f0k14a_10_at180()} : B.Live}:
  {==}

def f0k14a_10_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))))), B.Live{f0k14a_plant(), f0k14a_10_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))), B.Live{f0k14a_plant(), f0k14a_10_at135()}, B.Live{f0k14a_plant(), f0k14a_10_at180()}, f0k14a_10_stage135(), f0k14a_10_from180())

def f0k14a_10_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14a_plant(), f0k14a_10_at90()}) == B.Live{f0k14a_plant(), f0k14a_10_at135()} : B.Live}:
  {==}

def f0k14a_10_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))), B.Live{f0k14a_plant(), f0k14a_10_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))))), B.Live{f0k14a_plant(), f0k14a_10_at90()}, B.Live{f0k14a_plant(), f0k14a_10_at135()}, f0k14a_10_stage90(), f0k14a_10_from135())

def f0k14a_10_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14a_plant(), f0k14a_10_at45()}) == B.Live{f0k14a_plant(), f0k14a_10_at90()} : B.Live}:
  {==}

def f0k14a_10_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))))))), B.Live{f0k14a_plant(), f0k14a_10_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))), B.Live{f0k14a_plant(), f0k14a_10_at45()}, B.Live{f0k14a_plant(), f0k14a_10_at90()}, f0k14a_10_stage45(), f0k14a_10_from90())

def f0k14a_10_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14a_plant(), f0k14a_10_at0()}) == B.Live{f0k14a_plant(), f0k14a_10_at45()} : B.Live}:
  {==}

def f0k14a_10_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), B.Live{f0k14a_plant(), f0k14a_10_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))))))), B.Live{f0k14a_plant(), f0k14a_10_at0()}, B.Live{f0k14a_plant(), f0k14a_10_at45()}, f0k14a_10_stage0(), f0k14a_10_from45())

def f0k14a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h9: {Open.half(Open.rot(e9)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k14a_plant(), f0k14a_10_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f0k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k14a_plant(), f0k14a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e9), False{}, h9) : {Blank.e_Live(Canon.fresh(f0k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k14a_plant(), f0k14a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f0k14a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k14a_10_leaks:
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
  for +h9: {Open.half(Open.rot(e9)) == False{} : Bool}
  for +lit: {Canon.lights(B.site(f0k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k14a_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), B.init(B.Job{f0k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f0k14a_10_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h9, lit):
  Open.open_leaks(f0k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), B.Live{f0k14a_plant(), f0k14a_10_at0()}, {==}, lit, f0k14a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k14a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h9), f0k14a_10_from0())

def f3k14a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h9: {OpenT.half(Open.rot(e9)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k14a_plant(), f0k14a_10_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f3k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k14a_plant()), f3k14a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e9), False{}, h9) : {BlankN.e_Live(Canon.fresh(f3k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k14a_plant()), f3k14a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f3k14a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k14a_10_leaks:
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
  for +h9: {OpenT.half(Open.rot(e9)) == False{} : Bool}
  for +lit: {Canon.lights(B.site(f3k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k14a_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), B.init(B.Job{f3k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f3k14a_10_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h9, lit):
  OpenT.turned_leaks(f3k14a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), B.Live{f0k14a_plant(), f0k14a_10_at0()}, {==}, lit, f3k14a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k14a_flat(), f3k14a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h9), f0k14a_10_from0())

# ---- f0k14b_11: a leak after 424 ticks. e3 at 2, 1 starts with True{}, e5 at 7, 1 starts with True{} ----

def f0k14b_11_at0() -> B.State:
  f0k14b_start(Open.turned(True{}), Open.turned(True{}))

def f0k14b_11_at45() -> B.State:
  B.State{[B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{1n, 2n, 0n, 8, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 11n, False{}, 4n, 1n, 3n, 0n}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k14b_11_at90() -> B.State:
  B.State{[B.Still{}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{2n, 3n, 0n, 13, 1n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{2n, 3n, 0n, 21, 0n}, B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 3n}, B.Smelt{8n, 2n, 0n, 2, 3n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 451401088, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 244276256}, 244276256, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 90n], 10n, True{}, False{}}

def f0k14b_11_at135() -> B.State:
  B.State{[B.Still{}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{3n, 3n, 0n, 18, 1n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{2n, 3n, 0n, 26, 1n}, B.Held{Some{M.Silicon{}}, 5n, True{}, 0n, 2n, 1n, 3n}, B.Smelt{10n, 3n, 0n, 7, 3n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Silicon{}, 281857216}, 281857216, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 105n], 15n, True{}, False{}}

def f0k14b_11_at180() -> B.State:
  B.State{[B.Still{}, B.Smelt{2n, 2n, 0n, 6, 0n}, B.Smelt{5n, 4n, 0n, 23, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{3n, 3n, 0n, 31, 1n}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 1n, 3n, 3n}, B.Smelt{10n, 3n, 0n, 12, 3n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 357019200, M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [120n, 120n], 0n, True{}, False{}}

def f0k14b_11_at225() -> B.State:
  B.State{[B.Still{}, B.Smelt{2n, 0n, 0n, 0, 1n}, B.Smelt{7n, 4n, 0n, 28, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Smelt{4n, 3n, 0n, 34, 1n}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 2n, 3n, 3n}, B.Smelt{10n, 4n, 0n, 17, 3n}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Silicon{}, 450971680, M.Silicon{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [195n, 195n], 5n, True{}, False{}}

def f0k14b_11_at270() -> B.State:
  B.State{[B.Still{}, B.Smelt{3n, 0n, 0n, 0, 1n}, B.Smelt{10n, 5n, 0n, 33, 1n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{6n, 4n, 0n, 39, 1n}, B.Held{Some{M.Sand{}}, 11n, False{}, 1n, 1n, 1n, 3n}, B.Smelt{10n, 4n, 0n, 22, 3n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 344026880, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Silicon{}, 169114336}, 169114336, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [150n, 210n], 10n, True{}, False{}}

def f0k14b_11_at315() -> B.State:
  B.State{[B.Still{}, B.Smelt{3n, 1n, 0n, 0, 1n}, B.Smelt{10n, 5n, 0n, 38, 1n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{8n, 1n, 0n, 0, 1n}, B.Held{None{}, 0n, False{}, 0n, 3n, 3n, 3n}, B.Smelt{10n, 5n, 0n, 27, 3n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Silicon{}, 319438208, M.Silicon{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [285n, 285n], 15n, True{}, False{}}

def f0k14b_11_at360() -> B.State:
  B.State{[B.Still{}, B.Smelt{7n, 1n, 0n, 0, 1n}, B.Smelt{10n, 4n, 0n, 3, 1n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{9n, 2n, 0n, 3, 1n}, B.Held{Some{M.Sand{}}, 11n, False{}, 2n, 1n, 1n, 3n}, B.Smelt{10n, 5n, 0n, 32, 3n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Silicon{}, 432181184, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [290n, 279n], 0n, True{}, False{}}

def f0k14b_11_at405() -> B.State:
  B.State{[B.Still{}, B.Smelt{10n, 1n, 0n, 0, 1n}, B.Smelt{10n, 4n, 0n, 8, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{9n, 2n, 1n, 8, 1n}, B.Held{None{}, 0n, False{}, 0n, 3n, 1n, 3n}, B.Smelt{10n, 6n, 0n, 37, 3n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Silicon{}, 469762176, M.Coal{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [251n, 300n], 5n, True{}, False{}}

def f0k14b_11_from405() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 19n, B.Live{f0k14b_plant(), f0k14b_11_at405()}))):
  {==}

def f0k14b_11_stage360() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14b_plant(), f0k14b_11_at360()}) == B.Live{f0k14b_plant(), f0k14b_11_at405()} : B.Live}:
  {==}

def f0k14b_11_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 19n), B.Live{f0k14b_plant(), f0k14b_11_at360()}))):
  Open.onward(45n, 19n, B.Live{f0k14b_plant(), f0k14b_11_at360()}, B.Live{f0k14b_plant(), f0k14b_11_at405()}, f0k14b_11_stage360(), f0k14b_11_from405())

def f0k14b_11_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14b_plant(), f0k14b_11_at315()}) == B.Live{f0k14b_plant(), f0k14b_11_at360()} : B.Live}:
  {==}

def f0k14b_11_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 19n)), B.Live{f0k14b_plant(), f0k14b_11_at315()}))):
  Open.onward(45n, Nat.add(45n, 19n), B.Live{f0k14b_plant(), f0k14b_11_at315()}, B.Live{f0k14b_plant(), f0k14b_11_at360()}, f0k14b_11_stage315(), f0k14b_11_from360())

def f0k14b_11_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14b_plant(), f0k14b_11_at270()}) == B.Live{f0k14b_plant(), f0k14b_11_at315()} : B.Live}:
  {==}

def f0k14b_11_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))), B.Live{f0k14b_plant(), f0k14b_11_at270()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 19n)), B.Live{f0k14b_plant(), f0k14b_11_at270()}, B.Live{f0k14b_plant(), f0k14b_11_at315()}, f0k14b_11_stage270(), f0k14b_11_from315())

def f0k14b_11_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14b_plant(), f0k14b_11_at225()}) == B.Live{f0k14b_plant(), f0k14b_11_at270()} : B.Live}:
  {==}

def f0k14b_11_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))), B.Live{f0k14b_plant(), f0k14b_11_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))), B.Live{f0k14b_plant(), f0k14b_11_at225()}, B.Live{f0k14b_plant(), f0k14b_11_at270()}, f0k14b_11_stage225(), f0k14b_11_from270())

def f0k14b_11_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14b_plant(), f0k14b_11_at180()}) == B.Live{f0k14b_plant(), f0k14b_11_at225()} : B.Live}:
  {==}

def f0k14b_11_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))), B.Live{f0k14b_plant(), f0k14b_11_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))), B.Live{f0k14b_plant(), f0k14b_11_at180()}, B.Live{f0k14b_plant(), f0k14b_11_at225()}, f0k14b_11_stage180(), f0k14b_11_from225())

def f0k14b_11_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14b_plant(), f0k14b_11_at135()}) == B.Live{f0k14b_plant(), f0k14b_11_at180()} : B.Live}:
  {==}

def f0k14b_11_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))))), B.Live{f0k14b_plant(), f0k14b_11_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))), B.Live{f0k14b_plant(), f0k14b_11_at135()}, B.Live{f0k14b_plant(), f0k14b_11_at180()}, f0k14b_11_stage135(), f0k14b_11_from180())

def f0k14b_11_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14b_plant(), f0k14b_11_at90()}) == B.Live{f0k14b_plant(), f0k14b_11_at135()} : B.Live}:
  {==}

def f0k14b_11_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))), B.Live{f0k14b_plant(), f0k14b_11_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))))), B.Live{f0k14b_plant(), f0k14b_11_at90()}, B.Live{f0k14b_plant(), f0k14b_11_at135()}, f0k14b_11_stage90(), f0k14b_11_from135())

def f0k14b_11_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14b_plant(), f0k14b_11_at45()}) == B.Live{f0k14b_plant(), f0k14b_11_at90()} : B.Live}:
  {==}

def f0k14b_11_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))))))), B.Live{f0k14b_plant(), f0k14b_11_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))), B.Live{f0k14b_plant(), f0k14b_11_at45()}, B.Live{f0k14b_plant(), f0k14b_11_at90()}, f0k14b_11_stage45(), f0k14b_11_from90())

def f0k14b_11_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k14b_plant(), f0k14b_11_at0()}) == B.Live{f0k14b_plant(), f0k14b_11_at45()} : B.Live}:
  {==}

def f0k14b_11_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), B.Live{f0k14b_plant(), f0k14b_11_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))))))), B.Live{f0k14b_plant(), f0k14b_11_at0()}, B.Live{f0k14b_plant(), f0k14b_11_at45()}, f0k14b_11_stage0(), f0k14b_11_from45())

def f0k14b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h3: {Open.half(Open.rot(e3)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k14b_plant(), f0k14b_11_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e3), True{}, h3) : {Blank.e_Live(Canon.fresh(f0k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k14b_plant(), f0k14b_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k14b_plant(), f0k14b_start(Blank.e_Cell(B.flips_of(Open.rot(e3))), _)} : B.Live}
  f0k14b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k14b_11_leaks:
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
  for +h3: {Open.half(Open.rot(e3)) == True{} : Bool}
  for +h5: {Open.half(Open.rot(e5)) == True{} : Bool}
  for +lit: {Canon.lights(B.site(f0k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k14b_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), B.init(B.Job{f0k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f0k14b_11_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h5, lit):
  Open.open_leaks(f0k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), B.Live{f0k14b_plant(), f0k14b_11_at0()}, {==}, lit, f0k14b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k14b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h5), f0k14b_11_from0())

def f3k14b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h3: {OpenT.half(Open.rot(e3)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k14b_plant(), f0k14b_11_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e3), True{}, h3) : {BlankN.e_Live(Canon.fresh(f3k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k14b_plant()), f3k14b_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k14b_plant()), f3k14b_start(BlankN.e_Cell(B.flips_of(Open.rot(e3))), _)} : B.Live}
  f3k14b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k14b_11_leaks:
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
  for +h3: {OpenT.half(Open.rot(e3)) == True{} : Bool}
  for +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}
  for +lit: {Canon.lights(B.site(f3k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k14b_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), B.init(B.Job{f3k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f3k14b_11_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h5, lit):
  OpenT.turned_leaks(f3k14b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k14b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), B.Live{f0k14b_plant(), f0k14b_11_at0()}, {==}, lit, f3k14b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k14b_flat(), f3k14b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h5), f0k14b_11_from0())

# ==== f0k15a: F0 K15 9 B End-GateUnder-Inert-GateUnder-Link-Hub ====

def f0k15a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, True{}, True{}, True{}, B.bool_at(o, 4n), B.bool_at(o, 5n), True{}, B.bool_at(o, 7n), B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f0k15a_plant() -> B.Plant:
  B.Plant{[B.Span{True{}, True{}, Some{B.Way{9n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{5n, Game.West{}}, B.Way{6n, Game.East{}}, B.Way{8n, Game.North{}}, B.Way{13n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{1n}, Some{12n}, Some{2n}, Some{9n}}}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{8n}, Some{10n}, Some{3n}, Some{5n}}}, B.Hub{[B.Way{0n, Game.South{}}, B.Way{6n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{11n, Game.North{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{1n, Game.East{}}, B.Way{2n, Game.West{}}, B.Way{4n, Game.North{}}]}, B.Track{43003360, False{}, Game.South{}, Some{7n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{8n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 15n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f0k15a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.phase(8n, 0n, Some{Game.Link{2n, 0n}}, e0), Open.tile(B.Smelter{}, 3n, 0n, e1), Open.tile(B.Smelter{}, 0n, 0n, e2), Open.tile(B.Smelter{}, 5n, 0n, e3), Open.tile(B.Underflow{}, 2n, 1n, e4), Open.tile(B.Node{}, 7n, 0n, e5), Open.tile(B.Smelter{}, 9n, 0n, e6), Open.tile(B.Underflow{}, 7n, 1n, e7), Open.tile(B.Router{}, 8n, 1n, e8), Open.phase(2n, 0n, None{}, e9)]}, [P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 1n, Game.North{}}, P.Outlet{8n, 0n, Game.South{}}], [Game.Link{7n, 0n}]}

def f0k15a_start(+c4: B.Cell, +c7: B.Cell) -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c4, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, c7, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f0k15a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k15a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k15a_plant(), f0k15a_start(Blank.e_Cell(B.flips_of(Open.rot(e4))), Blank.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f3k15a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.phase(0n, 2n, Some{Game.Link{0n, 8n}}, e0), Open.tile(B.Smelter{}, 0n, 6n, e1), Open.tile(B.Smelter{}, 0n, 9n, e2), Open.tile(B.Smelter{}, 0n, 4n, e3), Open.tile(B.Underflow{}, 1n, 8n, e4), Open.tile(B.Node{}, 0n, 3n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Underflow{}, 1n, 3n, e7), Open.tile(B.Router{}, 1n, 2n, e8), Open.phase(0n, 8n, None{}, e9)]}, [P.Inlet{1n, 3n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 8n, Game.East{}}, P.Outlet{0n, 2n, Game.West{}}], [Game.Link{0n, 3n}]}

def f3k15a_start(+c4: B.Cell, +c7: B.Cell) -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c4, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, c7, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f3k15a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k15a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k15a_plant()), f3k15a_start(BlankN.e_Cell(B.flips_of(Open.rot(e4))), BlankN.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f0k15a_flat() -> M.Yes(Turn.flat_plant(f0k15a_plant())):
  {==}

# ---- f0k15a_00: a leak after 417 ticks. e4 at 2, 1 starts with False{}, e7 at 7, 1 starts with False{} ----

def f0k15a_00_at0() -> B.State:
  f0k15a_start(Open.turned(False{}), Open.turned(False{}))

def f0k15a_00_at45() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{1n, 2n, 0n, 4, 0n}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Still{}, B.Smelt{1n, 2n, 0n, 2, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Held{Some{M.Coal{}}, 7n, False{}, 0n, 2n, 2n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 451401088, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 75n], 5n, True{}, False{}}

def f0k15a_00_at90() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{1n, 1n, 0n, 0, 1n}, B.Smelt{10n, 3n, 0n, 29, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Still{}, B.Smelt{1n, 2n, 0n, 6, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Held{Some{M.Sand{}}, 11n, False{}, 3n, 2n, 2n, 0n}, B.Stock{0n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 150n], 10n, True{}, False{}}

def f0k15a_00_at135() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{4n, 3n, 0n, 18, 1n}, B.Smelt{10n, 4n, 0n, 34, 3n}, B.Flips{False{}, False{}, False{}, True{}}, B.Still{}, B.Smelt{3n, 2n, 0n, 11, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Held{Some{M.Coal{}}, 7n, False{}, 0n, 1n, 2n, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 322391008, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 494136000, M.Sand{}, 279387648, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 169114336}, 169114336, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 165n], 15n, True{}, False{}}

def f0k15a_00_at180() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{1n, 0n, 0n, 0, 2n}, B.Smelt{5n, 3n, 0n, 23, 1n}, B.Smelt{10n, 4n, 0n, 39, 3n}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Smelt{5n, 3n, 0n, 16, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Held{Some{M.Sand{}}, 11n, False{}, 4n, 2n, 1n, 1n}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 516040320, M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Silicon{}, 450971680, M.Silicon{}, 236223168, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [60n, 180n], 0n, True{}, False{}}

def f0k15a_00_at225() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{2n, 0n, 0n, 0, 2n}, B.Smelt{6n, 4n, 1n, 28, 1n}, B.Smelt{9n, 3n, 1n, 4, 3n}, B.Flips{False{}, False{}, False{}, True{}}, B.Still{}, B.Smelt{8n, 4n, 0n, 21, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 408397728, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Sand{}, 365394368, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 413390688, M.Silicon{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [135n, 255n], 5n, True{}, False{}}

def f0k15a_00_at270() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{3n, 0n, 0n, 0, 2n}, B.Smelt{7n, 4n, 0n, 33, 1n}, B.Smelt{10n, 3n, 1n, 9, 3n}, B.Flips{False{}, False{}, False{}, True{}}, B.Still{}, B.Smelt{10n, 4n, 0n, 26, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Held{Some{M.Sand{}}, 11n, False{}, 5n, 2n, 2n, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 344026880, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Three{M.Sand{}, 516040320, M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 319438208, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [150n, 252n], 10n, True{}, False{}}

def f0k15a_00_at315() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{5n, 0n, 0n, 0, 2n}, B.Smelt{9n, 5n, 0n, 38, 1n}, B.Smelt{10n, 4n, 0n, 14, 3n}, B.Flips{False{}, False{}, False{}, True{}}, B.Still{}, B.Smelt{10n, 5n, 0n, 31, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Held{Some{M.Coal{}}, 7n, False{}, 0n, 2n, 1n, 1n}, B.Stock{0n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 344026880, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 451401088, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 413390688, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [165n, 295n], 15n, True{}, False{}}

def f0k15a_00_at360() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{8n, 0n, 0n, 0, 2n}, B.Smelt{9n, 3n, 2n, 3, 1n}, B.Smelt{10n, 5n, 0n, 19, 3n}, B.Flips{False{}, False{}, False{}, True{}}, B.Still{}, B.Smelt{10n, 5n, 0n, 36, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Held{Some{M.Coal{}}, 7n, False{}, 0n, 3n, 1n, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 365125920, M.Coal{}, 150377552}, 150377552, 0n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Silicon{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [240n, 285n], 0n, True{}, False{}}

def f0k15a_00_at405() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Smelt{10n, 0n, 0n, 0, 2n}, B.Smelt{10n, 4n, 2n, 8, 1n}, B.Smelt{10n, 5n, 0n, 24, 3n}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Smelt{9n, 4n, 0n, 1, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Held{Some{M.Coal{}}, 7n, False{}, 0n, 2n, 1n, 1n}, B.Stock{0n, 1n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 494404448, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 319438208, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [255n, 246n], 5n, True{}, False{}}

def f0k15a_00_from405() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 12n, B.Live{f0k15a_plant(), f0k15a_00_at405()}))):
  {==}

def f0k15a_00_stage360() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15a_plant(), f0k15a_00_at360()}) == B.Live{f0k15a_plant(), f0k15a_00_at405()} : B.Live}:
  {==}

def f0k15a_00_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 12n), B.Live{f0k15a_plant(), f0k15a_00_at360()}))):
  Open.onward(45n, 12n, B.Live{f0k15a_plant(), f0k15a_00_at360()}, B.Live{f0k15a_plant(), f0k15a_00_at405()}, f0k15a_00_stage360(), f0k15a_00_from405())

def f0k15a_00_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15a_plant(), f0k15a_00_at315()}) == B.Live{f0k15a_plant(), f0k15a_00_at360()} : B.Live}:
  {==}

def f0k15a_00_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f0k15a_plant(), f0k15a_00_at315()}))):
  Open.onward(45n, Nat.add(45n, 12n), B.Live{f0k15a_plant(), f0k15a_00_at315()}, B.Live{f0k15a_plant(), f0k15a_00_at360()}, f0k15a_00_stage315(), f0k15a_00_from360())

def f0k15a_00_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15a_plant(), f0k15a_00_at270()}) == B.Live{f0k15a_plant(), f0k15a_00_at315()} : B.Live}:
  {==}

def f0k15a_00_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f0k15a_plant(), f0k15a_00_at270()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f0k15a_plant(), f0k15a_00_at270()}, B.Live{f0k15a_plant(), f0k15a_00_at315()}, f0k15a_00_stage270(), f0k15a_00_from315())

def f0k15a_00_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15a_plant(), f0k15a_00_at225()}) == B.Live{f0k15a_plant(), f0k15a_00_at270()} : B.Live}:
  {==}

def f0k15a_00_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f0k15a_plant(), f0k15a_00_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f0k15a_plant(), f0k15a_00_at225()}, B.Live{f0k15a_plant(), f0k15a_00_at270()}, f0k15a_00_stage225(), f0k15a_00_from270())

def f0k15a_00_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15a_plant(), f0k15a_00_at180()}) == B.Live{f0k15a_plant(), f0k15a_00_at225()} : B.Live}:
  {==}

def f0k15a_00_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k15a_plant(), f0k15a_00_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f0k15a_plant(), f0k15a_00_at180()}, B.Live{f0k15a_plant(), f0k15a_00_at225()}, f0k15a_00_stage180(), f0k15a_00_from225())

def f0k15a_00_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15a_plant(), f0k15a_00_at135()}) == B.Live{f0k15a_plant(), f0k15a_00_at180()} : B.Live}:
  {==}

def f0k15a_00_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))))), B.Live{f0k15a_plant(), f0k15a_00_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k15a_plant(), f0k15a_00_at135()}, B.Live{f0k15a_plant(), f0k15a_00_at180()}, f0k15a_00_stage135(), f0k15a_00_from180())

def f0k15a_00_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15a_plant(), f0k15a_00_at90()}) == B.Live{f0k15a_plant(), f0k15a_00_at135()} : B.Live}:
  {==}

def f0k15a_00_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))))), B.Live{f0k15a_plant(), f0k15a_00_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))))), B.Live{f0k15a_plant(), f0k15a_00_at90()}, B.Live{f0k15a_plant(), f0k15a_00_at135()}, f0k15a_00_stage90(), f0k15a_00_from135())

def f0k15a_00_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15a_plant(), f0k15a_00_at45()}) == B.Live{f0k15a_plant(), f0k15a_00_at90()} : B.Live}:
  {==}

def f0k15a_00_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))))))), B.Live{f0k15a_plant(), f0k15a_00_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))))), B.Live{f0k15a_plant(), f0k15a_00_at45()}, B.Live{f0k15a_plant(), f0k15a_00_at90()}, f0k15a_00_stage45(), f0k15a_00_from90())

def f0k15a_00_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15a_plant(), f0k15a_00_at0()}) == B.Live{f0k15a_plant(), f0k15a_00_at45()} : B.Live}:
  {==}

def f0k15a_00_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))))))), B.Live{f0k15a_plant(), f0k15a_00_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))))))), B.Live{f0k15a_plant(), f0k15a_00_at0()}, B.Live{f0k15a_plant(), f0k15a_00_at45()}, f0k15a_00_stage0(), f0k15a_00_from45())

def f0k15a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k15a_plant(), f0k15a_00_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f0k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k15a_plant(), f0k15a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f0k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k15a_plant(), f0k15a_start(Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f0k15a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k15a_00_leaks:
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
  for +h7: {Open.half(Open.rot(e7)) == False{} : Bool}
  for +lit: {Canon.lights(B.site(f0k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k15a_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))))))), B.init(B.Job{f0k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f0k15a_00_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4, h7, lit):
  Open.open_leaks(f0k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))))))), B.Live{f0k15a_plant(), f0k15a_00_at0()}, {==}, lit, f0k15a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k15a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4, h7), f0k15a_00_from0())

def f3k15a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k15a_plant(), f0k15a_00_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f3k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k15a_plant()), f3k15a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f3k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k15a_plant()), f3k15a_start(BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f3k15a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k15a_00_leaks:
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
  for +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}
  for +lit: {Canon.lights(B.site(f3k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k15a_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))))))), B.init(B.Job{f3k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f3k15a_00_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4, h7, lit):
  OpenT.turned_leaks(f3k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))))))), B.Live{f0k15a_plant(), f0k15a_00_at0()}, {==}, lit, f3k15a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k15a_flat(), f3k15a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4, h7), f0k15a_00_from0())

# ==== f0k15b: F0 K15 9 B End-GateUnder-Inert-GateUnder-Link-Hub ====

def f0k15b_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), B.bool_at(o, 1n), B.bool_at(o, 2n), True{}, True{}, B.bool_at(o, 5n), True{}, True{}, True{}, True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f0k15b_plant() -> B.Plant:
  B.Plant{[B.Gate{B.Under{}, None{}, B.Four{Some{2n}, Some{10n}, Some{7n}, Some{5n}}}, B.Gate{B.Under{}, None{}, B.Four{Some{4n}, Some{12n}, Some{9n}, Some{6n}}}, B.Hub{[B.Way{0n, Game.West{}}, B.Way{3n, Game.South{}}, B.Way{8n, Game.East{}}, B.Way{11n, Game.North{}}]}, B.Span{True{}, True{}, Some{B.Way{6n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{2n, Game.North{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.East{}}, B.Way{13n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}]}, B.Fixed{}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{1n, Game.North{}}, B.Way{4n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{5n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.West{}}, B.Way{3n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.East{}}, B.Way{6n, Game.East{}}]}, B.Track{43003360, False{}, Game.South{}, Some{0n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{2n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 15n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f0k15b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 7n, 1n, e0), Open.tile(B.Underflow{}, 2n, 1n, e1), Open.tile(B.Router{}, 8n, 1n, e2), Open.phase(8n, 0n, Some{Game.Link{2n, 0n}}, e3), Open.tile(B.Smelter{}, 3n, 0n, e4), Open.tile(B.Node{}, 7n, 0n, e5), Open.phase(2n, 0n, None{}, e6), Open.tile(B.Smelter{}, 5n, 0n, e7), Open.tile(B.Smelter{}, 9n, 0n, e8), Open.tile(B.Smelter{}, 0n, 0n, e9)]}, [P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 1n, Game.North{}}, P.Outlet{8n, 0n, Game.South{}}], [Game.Link{7n, 0n}]}

def f0k15b_start(+c0: B.Cell, +c1: B.Cell) -> B.State:
  B.State{[c0, c1, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f0k15b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k15b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k15b_plant(), f0k15b_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e1))))} : B.Live}:
  {==}

def f3k15b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 1n, 3n, e0), Open.tile(B.Underflow{}, 1n, 8n, e1), Open.tile(B.Router{}, 1n, 2n, e2), Open.phase(0n, 2n, Some{Game.Link{0n, 8n}}, e3), Open.tile(B.Smelter{}, 0n, 6n, e4), Open.tile(B.Node{}, 0n, 3n, e5), Open.phase(0n, 8n, None{}, e6), Open.tile(B.Smelter{}, 0n, 4n, e7), Open.tile(B.Smelter{}, 0n, 0n, e8), Open.tile(B.Smelter{}, 0n, 9n, e9)]}, [P.Inlet{1n, 3n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 8n, Game.East{}}, P.Outlet{0n, 2n, Game.West{}}], [Game.Link{0n, 3n}]}

def f3k15b_start(+c0: B.Cell, +c1: B.Cell) -> B.State:
  B.State{[c0, c1, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f3k15b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k15b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k15b_plant()), f3k15b_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e1))))} : B.Live}:
  {==}

def f0k15b_flat() -> M.Yes(Turn.flat_plant(f0k15b_plant())):
  {==}

# ---- f0k15b_01: a leak after 416 ticks. e0 at 7, 1 starts with True{}, e1 at 2, 1 starts with False{} ----

def f0k15b_01_at0() -> B.State:
  f0k15b_start(Open.turned(True{}), Open.turned(False{}))

def f0k15b_01_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Held{Some{M.Sand{}}, 11n, False{}, 4n, 3n, 1n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 494404448, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 75n], 5n, True{}, False{}}

def f0k15b_01_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 2n, 3n, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{9n, 2n, 0n, 2, 1n}, B.Smelt{2n, 3n, 0n, 23, 0n}, B.Smelt{1n, 4n, 0n, 6, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.One{M.Silicon{}, 37580964}, 37580964, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 150n], 10n, True{}, False{}}

def f0k15b_01_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Held{Some{M.Sand{}}, 11n, False{}, 5n, 3n, 3n, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 2n, 0n, 7, 1n}, B.Smelt{4n, 4n, 0n, 28, 1n}, B.Smelt{3n, 3n, 0n, 11, 1n}, B.Belt{M.Two{M.Coal{}, 344026880, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Three{M.Sand{}, 516040320, M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Silicon{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 165n], 15n, True{}, False{}}

def f0k15b_01_at180() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Held{Some{M.Coal{}}, 0n, False{}, 0n, 3n, 3n, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{2n, 2n, 0n, 5, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{10n, 3n, 0n, 12, 1n}, B.Smelt{6n, 5n, 0n, 33, 2n}, B.Smelt{4n, 3n, 0n, 16, 1n}, B.Belt{M.Two{M.Coal{}, 322391008, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 451401088, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 319438208, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [60n, 240n], 0n, True{}, False{}}

def f0k15b_01_at225() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Held{Some{M.Sand{}}, 11n, False{}, 7n, 3n, 3n, 2n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{2n, 0n, 1n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{10n, 3n, 0n, 17, 1n}, B.Smelt{8n, 5n, 0n, 38, 2n}, B.Smelt{5n, 3n, 0n, 21, 1n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 413390688, M.Silicon{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [135n, 255n], 5n, True{}, False{}}

def f0k15b_01_at270() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Held{None{}, 0n, False{}, 0n, 3n, 2n, 2n}, B.Stock{0n, 0n, 1n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{3n, 0n, 0n, 0, 1n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{10n, 4n, 0n, 22, 1n}, B.Smelt{9n, 4n, 0n, 3, 2n}, B.Smelt{7n, 4n, 0n, 26, 1n}, B.Belt{M.Two{M.Coal{}, 451401088, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 408397728, M.Sand{}, 172013440}, 172013440, 0n}, B.Belt{M.Three{M.Silicon{}, 507343168, M.Silicon{}, 281857216, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [210n, 284n], 10n, True{}, False{}}

def f0k15b_01_at315() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 3n, 2n, 2n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{5n, 0n, 0n, 0, 1n}, B.Still{}, B.Stock{0n, 0n, 1n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{10n, 4n, 0n, 27, 1n}, B.Smelt{10n, 4n, 0n, 8, 1n}, B.Smelt{9n, 4n, 0n, 31, 1n}, B.Belt{M.Two{M.Coal{}, 344026880, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 413390688, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [225n, 257n], 15n, True{}, False{}}

def f0k15b_01_at360() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 1n, 2n, 2n}, B.Stock{0n, 1n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{7n, 0n, 0n, 0, 1n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{10n, 5n, 0n, 32, 1n}, B.Smelt{10n, 4n, 0n, 13, 2n}, B.Smelt{10n, 4n, 1n, 36, 1n}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Silicon{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [300n, 296n], 0n, True{}, False{}}

def f0k15b_01_at405() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 0n, False{}, 0n, 3n, 2n, 2n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 0n, 0n, 0, 1n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 5n, 0n, 37, 1n}, B.Smelt{10n, 5n, 0n, 18, 1n}, B.Smelt{10n, 3n, 2n, 1, 1n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 494404448, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 338228704, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [257n, 246n], 5n, True{}, False{}}

def f0k15b_01_from405() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 11n, B.Live{f0k15b_plant(), f0k15b_01_at405()}))):
  {==}

def f0k15b_01_stage360() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15b_plant(), f0k15b_01_at360()}) == B.Live{f0k15b_plant(), f0k15b_01_at405()} : B.Live}:
  {==}

def f0k15b_01_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 11n), B.Live{f0k15b_plant(), f0k15b_01_at360()}))):
  Open.onward(45n, 11n, B.Live{f0k15b_plant(), f0k15b_01_at360()}, B.Live{f0k15b_plant(), f0k15b_01_at405()}, f0k15b_01_stage360(), f0k15b_01_from405())

def f0k15b_01_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15b_plant(), f0k15b_01_at315()}) == B.Live{f0k15b_plant(), f0k15b_01_at360()} : B.Live}:
  {==}

def f0k15b_01_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 11n)), B.Live{f0k15b_plant(), f0k15b_01_at315()}))):
  Open.onward(45n, Nat.add(45n, 11n), B.Live{f0k15b_plant(), f0k15b_01_at315()}, B.Live{f0k15b_plant(), f0k15b_01_at360()}, f0k15b_01_stage315(), f0k15b_01_from360())

def f0k15b_01_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15b_plant(), f0k15b_01_at270()}) == B.Live{f0k15b_plant(), f0k15b_01_at315()} : B.Live}:
  {==}

def f0k15b_01_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))), B.Live{f0k15b_plant(), f0k15b_01_at270()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 11n)), B.Live{f0k15b_plant(), f0k15b_01_at270()}, B.Live{f0k15b_plant(), f0k15b_01_at315()}, f0k15b_01_stage270(), f0k15b_01_from315())

def f0k15b_01_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15b_plant(), f0k15b_01_at225()}) == B.Live{f0k15b_plant(), f0k15b_01_at270()} : B.Live}:
  {==}

def f0k15b_01_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))), B.Live{f0k15b_plant(), f0k15b_01_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))), B.Live{f0k15b_plant(), f0k15b_01_at225()}, B.Live{f0k15b_plant(), f0k15b_01_at270()}, f0k15b_01_stage225(), f0k15b_01_from270())

def f0k15b_01_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15b_plant(), f0k15b_01_at180()}) == B.Live{f0k15b_plant(), f0k15b_01_at225()} : B.Live}:
  {==}

def f0k15b_01_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))), B.Live{f0k15b_plant(), f0k15b_01_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))), B.Live{f0k15b_plant(), f0k15b_01_at180()}, B.Live{f0k15b_plant(), f0k15b_01_at225()}, f0k15b_01_stage180(), f0k15b_01_from225())

def f0k15b_01_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15b_plant(), f0k15b_01_at135()}) == B.Live{f0k15b_plant(), f0k15b_01_at180()} : B.Live}:
  {==}

def f0k15b_01_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))))), B.Live{f0k15b_plant(), f0k15b_01_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))), B.Live{f0k15b_plant(), f0k15b_01_at135()}, B.Live{f0k15b_plant(), f0k15b_01_at180()}, f0k15b_01_stage135(), f0k15b_01_from180())

def f0k15b_01_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15b_plant(), f0k15b_01_at90()}) == B.Live{f0k15b_plant(), f0k15b_01_at135()} : B.Live}:
  {==}

def f0k15b_01_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))), B.Live{f0k15b_plant(), f0k15b_01_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))))), B.Live{f0k15b_plant(), f0k15b_01_at90()}, B.Live{f0k15b_plant(), f0k15b_01_at135()}, f0k15b_01_stage90(), f0k15b_01_from135())

def f0k15b_01_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15b_plant(), f0k15b_01_at45()}) == B.Live{f0k15b_plant(), f0k15b_01_at90()} : B.Live}:
  {==}

def f0k15b_01_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))))))), B.Live{f0k15b_plant(), f0k15b_01_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))), B.Live{f0k15b_plant(), f0k15b_01_at45()}, B.Live{f0k15b_plant(), f0k15b_01_at90()}, f0k15b_01_stage45(), f0k15b_01_from90())

def f0k15b_01_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15b_plant(), f0k15b_01_at0()}) == B.Live{f0k15b_plant(), f0k15b_01_at45()} : B.Live}:
  {==}

def f0k15b_01_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), B.Live{f0k15b_plant(), f0k15b_01_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))))))), B.Live{f0k15b_plant(), f0k15b_01_at0()}, B.Live{f0k15b_plant(), f0k15b_01_at45()}, f0k15b_01_stage0(), f0k15b_01_from45())

def f0k15b_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k15b_plant(), f0k15b_01_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f0k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k15b_plant(), f0k15b_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f0k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k15b_plant(), f0k15b_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f0k15b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k15b_01_leaks:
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
  for +h1: {Open.half(Open.rot(e1)) == False{} : Bool}
  for +lit: {Canon.lights(B.site(f0k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k15b_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), B.init(B.Job{f0k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f0k15b_01_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h1, lit):
  Open.open_leaks(f0k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), B.Live{f0k15b_plant(), f0k15b_01_at0()}, {==}, lit, f0k15b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k15b_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h1), f0k15b_01_from0())

def f3k15b_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k15b_plant(), f0k15b_01_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f3k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k15b_plant()), f3k15b_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f3k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k15b_plant()), f3k15b_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f3k15b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k15b_01_leaks:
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
  for +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}
  for +lit: {Canon.lights(B.site(f3k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k15b_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), B.init(B.Job{f3k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f3k15b_01_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h1, lit):
  OpenT.turned_leaks(f3k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), B.Live{f0k15b_plant(), f0k15b_01_at0()}, {==}, lit, f3k15b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k15b_flat(), f3k15b_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h1), f0k15b_01_from0())

# ---- f0k15a_10: a leak after 417 ticks. e4 at 2, 1 starts with True{}, e7 at 7, 1 starts with False{} ----

def f0k15a_10_at0() -> B.State:
  f0k15a_start(Open.turned(True{}), Open.turned(False{}))

def f0k15a_10_at45() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{1n, 2n, 0n, 4, 0n}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Still{}, B.Smelt{1n, 2n, 0n, 2, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Held{Some{M.Coal{}}, 7n, False{}, 0n, 2n, 2n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 451401088, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 75n], 5n, True{}, False{}}

def f0k15a_10_at90() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{1n, 1n, 0n, 0, 1n}, B.Smelt{10n, 3n, 0n, 29, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Still{}, B.Smelt{1n, 2n, 0n, 6, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Held{Some{M.Sand{}}, 11n, False{}, 3n, 2n, 2n, 0n}, B.Stock{0n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 150n], 10n, True{}, False{}}

def f0k15a_10_at135() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{4n, 3n, 0n, 18, 1n}, B.Smelt{10n, 4n, 0n, 34, 3n}, B.Flips{False{}, True{}, False{}, True{}}, B.Still{}, B.Smelt{3n, 2n, 0n, 11, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Held{Some{M.Coal{}}, 7n, False{}, 0n, 1n, 2n, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 322391008, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 494136000, M.Sand{}, 279387648, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 169114336}, 169114336, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 165n], 15n, True{}, False{}}

def f0k15a_10_at180() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{1n, 0n, 0n, 0, 2n}, B.Smelt{5n, 3n, 0n, 23, 1n}, B.Smelt{10n, 4n, 0n, 39, 3n}, B.Flips{False{}, True{}, False{}, False{}}, B.Still{}, B.Smelt{5n, 3n, 0n, 16, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Held{Some{M.Sand{}}, 11n, False{}, 4n, 2n, 1n, 1n}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 516040320, M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Silicon{}, 450971680, M.Silicon{}, 236223168, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [60n, 180n], 0n, True{}, False{}}

def f0k15a_10_at225() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{2n, 0n, 0n, 0, 2n}, B.Smelt{6n, 4n, 1n, 28, 1n}, B.Smelt{9n, 3n, 1n, 4, 3n}, B.Flips{False{}, True{}, False{}, True{}}, B.Still{}, B.Smelt{8n, 4n, 0n, 21, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 408397728, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Sand{}, 365394368, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 413390688, M.Silicon{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [135n, 255n], 5n, True{}, False{}}

def f0k15a_10_at270() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{3n, 0n, 0n, 0, 2n}, B.Smelt{7n, 4n, 0n, 33, 1n}, B.Smelt{10n, 3n, 1n, 9, 3n}, B.Flips{False{}, True{}, False{}, True{}}, B.Still{}, B.Smelt{10n, 4n, 0n, 26, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Held{Some{M.Sand{}}, 11n, False{}, 5n, 2n, 2n, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 344026880, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Three{M.Sand{}, 516040320, M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 319438208, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [150n, 252n], 10n, True{}, False{}}

def f0k15a_10_at315() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{5n, 0n, 0n, 0, 2n}, B.Smelt{9n, 5n, 0n, 38, 1n}, B.Smelt{10n, 4n, 0n, 14, 3n}, B.Flips{False{}, True{}, False{}, True{}}, B.Still{}, B.Smelt{10n, 5n, 0n, 31, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Held{Some{M.Coal{}}, 7n, False{}, 0n, 2n, 1n, 1n}, B.Stock{0n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 344026880, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 451401088, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 413390688, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [165n, 295n], 15n, True{}, False{}}

def f0k15a_10_at360() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{8n, 0n, 0n, 0, 2n}, B.Smelt{9n, 3n, 2n, 3, 1n}, B.Smelt{10n, 5n, 0n, 19, 3n}, B.Flips{False{}, True{}, False{}, True{}}, B.Still{}, B.Smelt{10n, 5n, 0n, 36, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Held{Some{M.Coal{}}, 7n, False{}, 0n, 3n, 1n, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 365125920, M.Coal{}, 150377552}, 150377552, 0n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Silicon{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [240n, 285n], 0n, True{}, False{}}

def f0k15a_10_at405() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Smelt{10n, 0n, 0n, 0, 2n}, B.Smelt{10n, 4n, 2n, 8, 1n}, B.Smelt{10n, 5n, 0n, 24, 3n}, B.Flips{False{}, True{}, False{}, False{}}, B.Still{}, B.Smelt{9n, 4n, 0n, 1, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Held{Some{M.Coal{}}, 7n, False{}, 0n, 2n, 1n, 1n}, B.Stock{0n, 1n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 494404448, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 319438208, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [255n, 246n], 5n, True{}, False{}}

def f0k15a_10_from405() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 12n, B.Live{f0k15a_plant(), f0k15a_10_at405()}))):
  {==}

def f0k15a_10_stage360() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15a_plant(), f0k15a_10_at360()}) == B.Live{f0k15a_plant(), f0k15a_10_at405()} : B.Live}:
  {==}

def f0k15a_10_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 12n), B.Live{f0k15a_plant(), f0k15a_10_at360()}))):
  Open.onward(45n, 12n, B.Live{f0k15a_plant(), f0k15a_10_at360()}, B.Live{f0k15a_plant(), f0k15a_10_at405()}, f0k15a_10_stage360(), f0k15a_10_from405())

def f0k15a_10_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15a_plant(), f0k15a_10_at315()}) == B.Live{f0k15a_plant(), f0k15a_10_at360()} : B.Live}:
  {==}

def f0k15a_10_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f0k15a_plant(), f0k15a_10_at315()}))):
  Open.onward(45n, Nat.add(45n, 12n), B.Live{f0k15a_plant(), f0k15a_10_at315()}, B.Live{f0k15a_plant(), f0k15a_10_at360()}, f0k15a_10_stage315(), f0k15a_10_from360())

def f0k15a_10_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15a_plant(), f0k15a_10_at270()}) == B.Live{f0k15a_plant(), f0k15a_10_at315()} : B.Live}:
  {==}

def f0k15a_10_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f0k15a_plant(), f0k15a_10_at270()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f0k15a_plant(), f0k15a_10_at270()}, B.Live{f0k15a_plant(), f0k15a_10_at315()}, f0k15a_10_stage270(), f0k15a_10_from315())

def f0k15a_10_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15a_plant(), f0k15a_10_at225()}) == B.Live{f0k15a_plant(), f0k15a_10_at270()} : B.Live}:
  {==}

def f0k15a_10_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f0k15a_plant(), f0k15a_10_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f0k15a_plant(), f0k15a_10_at225()}, B.Live{f0k15a_plant(), f0k15a_10_at270()}, f0k15a_10_stage225(), f0k15a_10_from270())

def f0k15a_10_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15a_plant(), f0k15a_10_at180()}) == B.Live{f0k15a_plant(), f0k15a_10_at225()} : B.Live}:
  {==}

def f0k15a_10_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k15a_plant(), f0k15a_10_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f0k15a_plant(), f0k15a_10_at180()}, B.Live{f0k15a_plant(), f0k15a_10_at225()}, f0k15a_10_stage180(), f0k15a_10_from225())

def f0k15a_10_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15a_plant(), f0k15a_10_at135()}) == B.Live{f0k15a_plant(), f0k15a_10_at180()} : B.Live}:
  {==}

def f0k15a_10_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))))), B.Live{f0k15a_plant(), f0k15a_10_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k15a_plant(), f0k15a_10_at135()}, B.Live{f0k15a_plant(), f0k15a_10_at180()}, f0k15a_10_stage135(), f0k15a_10_from180())

def f0k15a_10_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15a_plant(), f0k15a_10_at90()}) == B.Live{f0k15a_plant(), f0k15a_10_at135()} : B.Live}:
  {==}

def f0k15a_10_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))))), B.Live{f0k15a_plant(), f0k15a_10_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))))), B.Live{f0k15a_plant(), f0k15a_10_at90()}, B.Live{f0k15a_plant(), f0k15a_10_at135()}, f0k15a_10_stage90(), f0k15a_10_from135())

def f0k15a_10_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15a_plant(), f0k15a_10_at45()}) == B.Live{f0k15a_plant(), f0k15a_10_at90()} : B.Live}:
  {==}

def f0k15a_10_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))))))), B.Live{f0k15a_plant(), f0k15a_10_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))))), B.Live{f0k15a_plant(), f0k15a_10_at45()}, B.Live{f0k15a_plant(), f0k15a_10_at90()}, f0k15a_10_stage45(), f0k15a_10_from90())

def f0k15a_10_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15a_plant(), f0k15a_10_at0()}) == B.Live{f0k15a_plant(), f0k15a_10_at45()} : B.Live}:
  {==}

def f0k15a_10_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))))))), B.Live{f0k15a_plant(), f0k15a_10_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))))))), B.Live{f0k15a_plant(), f0k15a_10_at0()}, B.Live{f0k15a_plant(), f0k15a_10_at45()}, f0k15a_10_stage0(), f0k15a_10_from45())

def f0k15a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k15a_plant(), f0k15a_10_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f0k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k15a_plant(), f0k15a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f0k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k15a_plant(), f0k15a_start(Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f0k15a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k15a_10_leaks:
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
  for +h7: {Open.half(Open.rot(e7)) == False{} : Bool}
  for +lit: {Canon.lights(B.site(f0k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k15a_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))))))), B.init(B.Job{f0k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f0k15a_10_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4, h7, lit):
  Open.open_leaks(f0k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))))))), B.Live{f0k15a_plant(), f0k15a_10_at0()}, {==}, lit, f0k15a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k15a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4, h7), f0k15a_10_from0())

def f3k15a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k15a_plant(), f0k15a_10_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f3k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k15a_plant()), f3k15a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f3k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k15a_plant()), f3k15a_start(BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f3k15a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k15a_10_leaks:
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
  for +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}
  for +lit: {Canon.lights(B.site(f3k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k15a_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))))))), B.init(B.Job{f3k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f3k15a_10_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4, h7, lit):
  OpenT.turned_leaks(f3k15a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))))))), B.Live{f0k15a_plant(), f0k15a_10_at0()}, {==}, lit, f3k15a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k15a_flat(), f3k15a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4, h7), f0k15a_10_from0())

# ---- f0k15b_11: a leak after 416 ticks. e0 at 7, 1 starts with True{}, e1 at 2, 1 starts with True{} ----

def f0k15b_11_at0() -> B.State:
  f0k15b_start(Open.turned(True{}), Open.turned(True{}))

def f0k15b_11_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Held{Some{M.Sand{}}, 11n, False{}, 4n, 3n, 1n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 494404448, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 75n], 5n, True{}, False{}}

def f0k15b_11_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 2n, 3n, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{9n, 2n, 0n, 2, 1n}, B.Smelt{2n, 3n, 0n, 23, 0n}, B.Smelt{1n, 4n, 0n, 6, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.One{M.Silicon{}, 37580964}, 37580964, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 150n], 10n, True{}, False{}}

def f0k15b_11_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Held{Some{M.Sand{}}, 11n, False{}, 5n, 3n, 3n, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 2n, 0n, 7, 1n}, B.Smelt{4n, 4n, 0n, 28, 1n}, B.Smelt{3n, 3n, 0n, 11, 1n}, B.Belt{M.Two{M.Coal{}, 344026880, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Three{M.Sand{}, 516040320, M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Silicon{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 165n], 15n, True{}, False{}}

def f0k15b_11_at180() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Held{Some{M.Coal{}}, 0n, False{}, 0n, 3n, 3n, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{2n, 2n, 0n, 5, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{10n, 3n, 0n, 12, 1n}, B.Smelt{6n, 5n, 0n, 33, 2n}, B.Smelt{4n, 3n, 0n, 16, 1n}, B.Belt{M.Two{M.Coal{}, 322391008, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 451401088, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 319438208, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [60n, 240n], 0n, True{}, False{}}

def f0k15b_11_at225() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Held{Some{M.Sand{}}, 11n, False{}, 7n, 3n, 3n, 2n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{2n, 0n, 1n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{10n, 3n, 0n, 17, 1n}, B.Smelt{8n, 5n, 0n, 38, 2n}, B.Smelt{5n, 3n, 0n, 21, 1n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 413390688, M.Silicon{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [135n, 255n], 5n, True{}, False{}}

def f0k15b_11_at270() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Held{None{}, 0n, False{}, 0n, 3n, 2n, 2n}, B.Stock{0n, 0n, 1n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{3n, 0n, 0n, 0, 1n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{10n, 4n, 0n, 22, 1n}, B.Smelt{9n, 4n, 0n, 3, 2n}, B.Smelt{7n, 4n, 0n, 26, 1n}, B.Belt{M.Two{M.Coal{}, 451401088, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 408397728, M.Sand{}, 172013440}, 172013440, 0n}, B.Belt{M.Three{M.Silicon{}, 507343168, M.Silicon{}, 281857216, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [210n, 284n], 10n, True{}, False{}}

def f0k15b_11_at315() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 3n, 2n, 2n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{5n, 0n, 0n, 0, 1n}, B.Still{}, B.Stock{0n, 0n, 1n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{10n, 4n, 0n, 27, 1n}, B.Smelt{10n, 4n, 0n, 8, 1n}, B.Smelt{9n, 4n, 0n, 31, 1n}, B.Belt{M.Two{M.Coal{}, 344026880, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 413390688, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [225n, 257n], 15n, True{}, False{}}

def f0k15b_11_at360() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 1n, 2n, 2n}, B.Stock{0n, 1n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{7n, 0n, 0n, 0, 1n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{10n, 5n, 0n, 32, 1n}, B.Smelt{10n, 4n, 0n, 13, 2n}, B.Smelt{10n, 4n, 1n, 36, 1n}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Silicon{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [300n, 296n], 0n, True{}, False{}}

def f0k15b_11_at405() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 0n, False{}, 0n, 3n, 2n, 2n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 0n, 0n, 0, 1n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 5n, 0n, 37, 1n}, B.Smelt{10n, 5n, 0n, 18, 1n}, B.Smelt{10n, 3n, 2n, 1, 1n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 494404448, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 338228704, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [257n, 246n], 5n, True{}, False{}}

def f0k15b_11_from405() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 11n, B.Live{f0k15b_plant(), f0k15b_11_at405()}))):
  {==}

def f0k15b_11_stage360() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15b_plant(), f0k15b_11_at360()}) == B.Live{f0k15b_plant(), f0k15b_11_at405()} : B.Live}:
  {==}

def f0k15b_11_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 11n), B.Live{f0k15b_plant(), f0k15b_11_at360()}))):
  Open.onward(45n, 11n, B.Live{f0k15b_plant(), f0k15b_11_at360()}, B.Live{f0k15b_plant(), f0k15b_11_at405()}, f0k15b_11_stage360(), f0k15b_11_from405())

def f0k15b_11_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15b_plant(), f0k15b_11_at315()}) == B.Live{f0k15b_plant(), f0k15b_11_at360()} : B.Live}:
  {==}

def f0k15b_11_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 11n)), B.Live{f0k15b_plant(), f0k15b_11_at315()}))):
  Open.onward(45n, Nat.add(45n, 11n), B.Live{f0k15b_plant(), f0k15b_11_at315()}, B.Live{f0k15b_plant(), f0k15b_11_at360()}, f0k15b_11_stage315(), f0k15b_11_from360())

def f0k15b_11_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15b_plant(), f0k15b_11_at270()}) == B.Live{f0k15b_plant(), f0k15b_11_at315()} : B.Live}:
  {==}

def f0k15b_11_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))), B.Live{f0k15b_plant(), f0k15b_11_at270()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 11n)), B.Live{f0k15b_plant(), f0k15b_11_at270()}, B.Live{f0k15b_plant(), f0k15b_11_at315()}, f0k15b_11_stage270(), f0k15b_11_from315())

def f0k15b_11_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15b_plant(), f0k15b_11_at225()}) == B.Live{f0k15b_plant(), f0k15b_11_at270()} : B.Live}:
  {==}

def f0k15b_11_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))), B.Live{f0k15b_plant(), f0k15b_11_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))), B.Live{f0k15b_plant(), f0k15b_11_at225()}, B.Live{f0k15b_plant(), f0k15b_11_at270()}, f0k15b_11_stage225(), f0k15b_11_from270())

def f0k15b_11_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15b_plant(), f0k15b_11_at180()}) == B.Live{f0k15b_plant(), f0k15b_11_at225()} : B.Live}:
  {==}

def f0k15b_11_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))), B.Live{f0k15b_plant(), f0k15b_11_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))), B.Live{f0k15b_plant(), f0k15b_11_at180()}, B.Live{f0k15b_plant(), f0k15b_11_at225()}, f0k15b_11_stage180(), f0k15b_11_from225())

def f0k15b_11_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15b_plant(), f0k15b_11_at135()}) == B.Live{f0k15b_plant(), f0k15b_11_at180()} : B.Live}:
  {==}

def f0k15b_11_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))))), B.Live{f0k15b_plant(), f0k15b_11_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))), B.Live{f0k15b_plant(), f0k15b_11_at135()}, B.Live{f0k15b_plant(), f0k15b_11_at180()}, f0k15b_11_stage135(), f0k15b_11_from180())

def f0k15b_11_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15b_plant(), f0k15b_11_at90()}) == B.Live{f0k15b_plant(), f0k15b_11_at135()} : B.Live}:
  {==}

def f0k15b_11_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))), B.Live{f0k15b_plant(), f0k15b_11_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))))), B.Live{f0k15b_plant(), f0k15b_11_at90()}, B.Live{f0k15b_plant(), f0k15b_11_at135()}, f0k15b_11_stage90(), f0k15b_11_from135())

def f0k15b_11_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15b_plant(), f0k15b_11_at45()}) == B.Live{f0k15b_plant(), f0k15b_11_at90()} : B.Live}:
  {==}

def f0k15b_11_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))))))), B.Live{f0k15b_plant(), f0k15b_11_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))), B.Live{f0k15b_plant(), f0k15b_11_at45()}, B.Live{f0k15b_plant(), f0k15b_11_at90()}, f0k15b_11_stage45(), f0k15b_11_from90())

def f0k15b_11_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k15b_plant(), f0k15b_11_at0()}) == B.Live{f0k15b_plant(), f0k15b_11_at45()} : B.Live}:
  {==}

def f0k15b_11_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), B.Live{f0k15b_plant(), f0k15b_11_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))))))), B.Live{f0k15b_plant(), f0k15b_11_at0()}, B.Live{f0k15b_plant(), f0k15b_11_at45()}, f0k15b_11_stage0(), f0k15b_11_from45())

def f0k15b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k15b_plant(), f0k15b_11_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f0k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k15b_plant(), f0k15b_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f0k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k15b_plant(), f0k15b_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f0k15b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k15b_11_leaks:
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
  for +h1: {Open.half(Open.rot(e1)) == True{} : Bool}
  for +lit: {Canon.lights(B.site(f0k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k15b_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), B.init(B.Job{f0k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f0k15b_11_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h1, lit):
  Open.open_leaks(f0k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), B.Live{f0k15b_plant(), f0k15b_11_at0()}, {==}, lit, f0k15b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k15b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h1), f0k15b_11_from0())

def f3k15b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k15b_plant(), f0k15b_11_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f3k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k15b_plant()), f3k15b_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f3k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k15b_plant()), f3k15b_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f3k15b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k15b_11_leaks:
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
  for +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}
  for +lit: {Canon.lights(B.site(f3k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9))) == f0k15b_on(o) : +List<Bool>}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), B.init(B.Job{f3k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f3k15b_11_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h1, lit):
  OpenT.turned_leaks(f3k15b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k15b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), B.Live{f0k15b_plant(), f0k15b_11_at0()}, {==}, lit, f3k15b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k15b_flat(), f3k15b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h1), f0k15b_11_from0())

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

def f0k16a_00_at45() -> B.State:
  B.State{[B.Smelt{2n, 1n, 0n, 0, 0n}, B.Smelt{1n, 3n, 0n, 7, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Sand{}}, 7n, True{}, 0n, 2n, 2n, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 451401088, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 75n], 5n, True{}, False{}}

def f0k16a_00_at90() -> B.State:
  B.State{[B.Smelt{4n, 1n, 0n, 0, 1n}, B.Smelt{3n, 7n, 0n, 12, 3n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{3n, 2n, 0n, 25, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 2n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.One{M.Silicon{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [30n, 90n], 10n, True{}, False{}}

def f0k16a_00_at135() -> B.State:
  B.State{[B.Smelt{6n, 2n, 0n, 7, 1n}, B.Smelt{4n, 10n, 0n, 17, 3n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{5n, 0n, 0n, 0, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 3n, 1n, 2n, 2n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 169114336}, 169114336, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [45n, 105n], 15n, True{}, False{}}

def f0k16a_00_at180() -> B.State:
  B.State{[B.Smelt{8n, 3n, 0n, 12, 1n}, B.Smelt{6n, 10n, 0n, 22, 3n}, B.Smelt{1n, 2n, 0n, 29, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{7n, 2n, 0n, 11, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 1n, 1n, 2n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 322391008, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 263066736, M.Silicon{}, 37580964}, 37580964, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [120n, 120n], 0n, True{}, False{}}

def f0k16a_00_at225() -> B.State:
  B.State{[B.Smelt{9n, 3n, 0n, 17, 1n}, B.Smelt{7n, 10n, 0n, 27, 3n}, B.Smelt{1n, 0n, 0n, 0, 2n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{8n, 3n, 0n, 16, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 5n, 2n, 2n, 2n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Coal{}, 516040320, M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 432181184, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [135n, 135n], 5n, True{}, False{}}

def f0k16a_00_at270() -> B.State:
  B.State{[B.Smelt{10n, 5n, 0n, 22, 2n}, B.Smelt{9n, 10n, 0n, 32, 3n}, B.Smelt{2n, 1n, 0n, 0, 2n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{9n, 3n, 0n, 17, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 1n, 1n, 2n, 2n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Silicon{}, 413390688, M.Silicon{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [150n, 210n], 10n, True{}, False{}}

def f0k16a_00_at315() -> B.State:
  B.State{[B.Smelt{10n, 6n, 0n, 27, 1n}, B.Smelt{10n, 10n, 0n, 37, 3n}, B.Smelt{5n, 1n, 0n, 0, 2n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{10n, 4n, 0n, 22, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 1n, 2n, 2n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 344026880, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 338228704, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [105n, 225n], 15n, True{}, False{}}

def f0k16a_00_at360() -> B.State:
  B.State{[B.Smelt{10n, 7n, 0n, 32, 1n}, B.Smelt{9n, 8n, 1n, 2, 3n}, B.Smelt{10n, 2n, 0n, 21, 2n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 5n, 0n, 27, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 2n, 2n, 2n, 2n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [60n, 240n], 0n, True{}, False{}}

def f0k16a_00_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 37n, B.Live{f0k16a_plant(), f0k16a_00_at360()}))):
  {==}

def f0k16a_00_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16a_plant(), f0k16a_00_at315()}) == B.Live{f0k16a_plant(), f0k16a_00_at360()} : B.Live}:
  {==}

def f0k16a_00_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 37n), B.Live{f0k16a_plant(), f0k16a_00_at315()}))):
  Open.onward(45n, 37n, B.Live{f0k16a_plant(), f0k16a_00_at315()}, B.Live{f0k16a_plant(), f0k16a_00_at360()}, f0k16a_00_stage315(), f0k16a_00_from360())

def f0k16a_00_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16a_plant(), f0k16a_00_at270()}) == B.Live{f0k16a_plant(), f0k16a_00_at315()} : B.Live}:
  {==}

def f0k16a_00_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 37n)), B.Live{f0k16a_plant(), f0k16a_00_at270()}))):
  Open.onward(45n, Nat.add(45n, 37n), B.Live{f0k16a_plant(), f0k16a_00_at270()}, B.Live{f0k16a_plant(), f0k16a_00_at315()}, f0k16a_00_stage270(), f0k16a_00_from315())

def f0k16a_00_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16a_plant(), f0k16a_00_at225()}) == B.Live{f0k16a_plant(), f0k16a_00_at270()} : B.Live}:
  {==}

def f0k16a_00_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n))), B.Live{f0k16a_plant(), f0k16a_00_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 37n)), B.Live{f0k16a_plant(), f0k16a_00_at225()}, B.Live{f0k16a_plant(), f0k16a_00_at270()}, f0k16a_00_stage225(), f0k16a_00_from270())

def f0k16a_00_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16a_plant(), f0k16a_00_at180()}) == B.Live{f0k16a_plant(), f0k16a_00_at225()} : B.Live}:
  {==}

def f0k16a_00_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n)))), B.Live{f0k16a_plant(), f0k16a_00_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n))), B.Live{f0k16a_plant(), f0k16a_00_at180()}, B.Live{f0k16a_plant(), f0k16a_00_at225()}, f0k16a_00_stage180(), f0k16a_00_from225())

def f0k16a_00_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16a_plant(), f0k16a_00_at135()}) == B.Live{f0k16a_plant(), f0k16a_00_at180()} : B.Live}:
  {==}

def f0k16a_00_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n))))), B.Live{f0k16a_plant(), f0k16a_00_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n)))), B.Live{f0k16a_plant(), f0k16a_00_at135()}, B.Live{f0k16a_plant(), f0k16a_00_at180()}, f0k16a_00_stage135(), f0k16a_00_from180())

def f0k16a_00_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16a_plant(), f0k16a_00_at90()}) == B.Live{f0k16a_plant(), f0k16a_00_at135()} : B.Live}:
  {==}

def f0k16a_00_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n)))))), B.Live{f0k16a_plant(), f0k16a_00_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n))))), B.Live{f0k16a_plant(), f0k16a_00_at90()}, B.Live{f0k16a_plant(), f0k16a_00_at135()}, f0k16a_00_stage90(), f0k16a_00_from135())

def f0k16a_00_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16a_plant(), f0k16a_00_at45()}) == B.Live{f0k16a_plant(), f0k16a_00_at90()} : B.Live}:
  {==}

def f0k16a_00_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n))))))), B.Live{f0k16a_plant(), f0k16a_00_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n)))))), B.Live{f0k16a_plant(), f0k16a_00_at45()}, B.Live{f0k16a_plant(), f0k16a_00_at90()}, f0k16a_00_stage45(), f0k16a_00_from90())

def f0k16a_00_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16a_plant(), f0k16a_00_at0()}) == B.Live{f0k16a_plant(), f0k16a_00_at45()} : B.Live}:
  {==}

def f0k16a_00_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n)))))))), B.Live{f0k16a_plant(), f0k16a_00_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n))))))), B.Live{f0k16a_plant(), f0k16a_00_at0()}, B.Live{f0k16a_plant(), f0k16a_00_at45()}, f0k16a_00_stage0(), f0k16a_00_from45())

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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n)))))))), B.init(B.Job{f0k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f0k16a_00_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7, lit):
  Open.open_leaks(f0k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n)))))))), B.Live{f0k16a_plant(), f0k16a_00_at0()}, {==}, lit, f0k16a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k16a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f0k16a_00_from0())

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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n)))))))), B.init(B.Job{f3k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f3k16a_00_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7, lit):
  OpenT.turned_leaks(f3k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n)))))))), B.Live{f0k16a_plant(), f0k16a_00_at0()}, {==}, lit, f3k16a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k16a_flat(), f3k16a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f0k16a_00_from0())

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

def f0k16b_01_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 0n, True{}, 0n, 2n, 2n, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{2n, 4n, 0n, 20, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 75n], 5n, True{}, False{}}

def f0k16b_01_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{4n, 2n, 0n, 27, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{3n, 2n, 0n, 11, 0n}, B.Held{Some{M.Coal{}}, 11n, False{}, 4n, 3n, 3n, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{3n, 8n, 0n, 25, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 450971680}, 450971680, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [30n, 30n], 10n, True{}, False{}}

def f0k16b_01_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 2n, 0n, 5, 1n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{3n, 2n, 0n, 0, 2n}, B.Held{None{}, 0n, False{}, 0n, 3n, 3n, 3n}, B.Stock{0n, 1n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{5n, 10n, 0n, 30, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 408397728, M.Sand{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Coal{}, 365394368, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 319438208, M.Silicon{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [45n, 105n], 15n, True{}, False{}}

def f0k16b_01_at180() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{7n, 3n, 0n, 10, 2n}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Smelt{5n, 1n, 1n, 0, 2n}, B.Held{Some{M.Coal{}}, 11n, False{}, 6n, 2n, 3n, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{6n, 10n, 0n, 35, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.One{M.Silicon{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [60n, 120n], 0n, True{}, False{}}

def f0k16b_01_at225() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{9n, 4n, 0n, 15, 2n}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Smelt{5n, 2n, 0n, 2, 2n}, B.Held{Some{M.Silicon{}}, 0n, True{}, 0n, 2n, 3n, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{7n, 8n, 0n, 0, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Belt{M.Three{M.Sand{}, 494404448, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 451401088, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 281857216, M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [75n, 195n], 5n, True{}, False{}}

def f0k16b_01_at270() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 4n, 0n, 20, 2n}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Smelt{6n, 3n, 0n, 7, 2n}, B.Held{Some{M.Silicon{}}, 0n, True{}, 0n, 3n, 1n, 3n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{9n, 9n, 0n, 5, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Still{}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Silicon{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [90n, 210n], 10n, True{}, False{}}

def f0k16b_01_at315() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 5n, 0n, 25, 1n}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Smelt{8n, 4n, 0n, 12, 2n}, B.Held{Some{M.Coal{}}, 11n, False{}, 6n, 3n, 3n, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Smelt{9n, 10n, 0n, 10, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Silicon{}, 469762176, M.Silicon{}, 244276256, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [105n, 225n], 15n, True{}, False{}}

def f0k16b_01_at360() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 7n, 0n, 30, 2n}, B.Smelt{9n, 2n, 0n, 15, 0n}, B.Smelt{10n, 4n, 0n, 17, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 3n, 3n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{10n, 10n, 0n, 15, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 365394368, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 338228704, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [60n, 240n], 0n, True{}, False{}}

def f0k16b_01_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 35n, B.Live{f0k16b_plant(), f0k16b_01_at360()}))):
  {==}

def f0k16b_01_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16b_plant(), f0k16b_01_at315()}) == B.Live{f0k16b_plant(), f0k16b_01_at360()} : B.Live}:
  {==}

def f0k16b_01_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 35n), B.Live{f0k16b_plant(), f0k16b_01_at315()}))):
  Open.onward(45n, 35n, B.Live{f0k16b_plant(), f0k16b_01_at315()}, B.Live{f0k16b_plant(), f0k16b_01_at360()}, f0k16b_01_stage315(), f0k16b_01_from360())

def f0k16b_01_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16b_plant(), f0k16b_01_at270()}) == B.Live{f0k16b_plant(), f0k16b_01_at315()} : B.Live}:
  {==}

def f0k16b_01_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 35n)), B.Live{f0k16b_plant(), f0k16b_01_at270()}))):
  Open.onward(45n, Nat.add(45n, 35n), B.Live{f0k16b_plant(), f0k16b_01_at270()}, B.Live{f0k16b_plant(), f0k16b_01_at315()}, f0k16b_01_stage270(), f0k16b_01_from315())

def f0k16b_01_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16b_plant(), f0k16b_01_at225()}) == B.Live{f0k16b_plant(), f0k16b_01_at270()} : B.Live}:
  {==}

def f0k16b_01_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n))), B.Live{f0k16b_plant(), f0k16b_01_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 35n)), B.Live{f0k16b_plant(), f0k16b_01_at225()}, B.Live{f0k16b_plant(), f0k16b_01_at270()}, f0k16b_01_stage225(), f0k16b_01_from270())

def f0k16b_01_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16b_plant(), f0k16b_01_at180()}) == B.Live{f0k16b_plant(), f0k16b_01_at225()} : B.Live}:
  {==}

def f0k16b_01_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))), B.Live{f0k16b_plant(), f0k16b_01_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n))), B.Live{f0k16b_plant(), f0k16b_01_at180()}, B.Live{f0k16b_plant(), f0k16b_01_at225()}, f0k16b_01_stage180(), f0k16b_01_from225())

def f0k16b_01_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16b_plant(), f0k16b_01_at135()}) == B.Live{f0k16b_plant(), f0k16b_01_at180()} : B.Live}:
  {==}

def f0k16b_01_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n))))), B.Live{f0k16b_plant(), f0k16b_01_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))), B.Live{f0k16b_plant(), f0k16b_01_at135()}, B.Live{f0k16b_plant(), f0k16b_01_at180()}, f0k16b_01_stage135(), f0k16b_01_from180())

def f0k16b_01_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16b_plant(), f0k16b_01_at90()}) == B.Live{f0k16b_plant(), f0k16b_01_at135()} : B.Live}:
  {==}

def f0k16b_01_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))), B.Live{f0k16b_plant(), f0k16b_01_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n))))), B.Live{f0k16b_plant(), f0k16b_01_at90()}, B.Live{f0k16b_plant(), f0k16b_01_at135()}, f0k16b_01_stage90(), f0k16b_01_from135())

def f0k16b_01_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16b_plant(), f0k16b_01_at45()}) == B.Live{f0k16b_plant(), f0k16b_01_at90()} : B.Live}:
  {==}

def f0k16b_01_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n))))))), B.Live{f0k16b_plant(), f0k16b_01_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))), B.Live{f0k16b_plant(), f0k16b_01_at45()}, B.Live{f0k16b_plant(), f0k16b_01_at90()}, f0k16b_01_stage45(), f0k16b_01_from90())

def f0k16b_01_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16b_plant(), f0k16b_01_at0()}) == B.Live{f0k16b_plant(), f0k16b_01_at45()} : B.Live}:
  {==}

def f0k16b_01_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))))), B.Live{f0k16b_plant(), f0k16b_01_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n))))))), B.Live{f0k16b_plant(), f0k16b_01_at0()}, B.Live{f0k16b_plant(), f0k16b_01_at45()}, f0k16b_01_stage0(), f0k16b_01_from45())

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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))))), B.init(B.Job{f0k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f0k16b_01_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8, lit):
  Open.open_leaks(f0k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))))), B.Live{f0k16b_plant(), f0k16b_01_at0()}, {==}, lit, f0k16b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k16b_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k16b_01_from0())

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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))))), B.init(B.Job{f3k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f3k16b_01_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8, lit):
  OpenT.turned_leaks(f3k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))))), B.Live{f0k16b_plant(), f0k16b_01_at0()}, {==}, lit, f3k16b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k16b_flat(), f3k16b_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k16b_01_from0())

# ---- f0k16a_10: a leak after 397 ticks. e5 at 2, 1 starts with True{}, e7 at 7, 1 starts with False{} ----

def f0k16a_10_at0() -> B.State:
  f0k16a_start(Open.turned(True{}), Open.turned(False{}))

def f0k16a_10_at45() -> B.State:
  B.State{[B.Smelt{2n, 1n, 0n, 0, 0n}, B.Smelt{1n, 3n, 0n, 7, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Sand{}}, 7n, True{}, 0n, 2n, 2n, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 451401088, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 75n], 5n, True{}, False{}}

def f0k16a_10_at90() -> B.State:
  B.State{[B.Smelt{4n, 1n, 0n, 0, 1n}, B.Smelt{3n, 7n, 0n, 12, 3n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{3n, 2n, 0n, 25, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 2n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.One{M.Silicon{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [30n, 90n], 10n, True{}, False{}}

def f0k16a_10_at135() -> B.State:
  B.State{[B.Smelt{6n, 2n, 0n, 7, 1n}, B.Smelt{4n, 10n, 0n, 17, 3n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 0n, 0n, 0, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 3n, 1n, 2n, 2n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 169114336}, 169114336, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [45n, 105n], 15n, True{}, False{}}

def f0k16a_10_at180() -> B.State:
  B.State{[B.Smelt{8n, 3n, 0n, 12, 1n}, B.Smelt{6n, 10n, 0n, 22, 3n}, B.Smelt{1n, 2n, 0n, 29, 0n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{7n, 2n, 0n, 11, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 1n, 1n, 2n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 322391008, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 263066736, M.Silicon{}, 37580964}, 37580964, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [120n, 120n], 0n, True{}, False{}}

def f0k16a_10_at225() -> B.State:
  B.State{[B.Smelt{9n, 3n, 0n, 17, 1n}, B.Smelt{7n, 10n, 0n, 27, 3n}, B.Smelt{1n, 0n, 0n, 0, 2n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{8n, 3n, 0n, 16, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 5n, 2n, 2n, 2n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Coal{}, 516040320, M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 432181184, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [135n, 135n], 5n, True{}, False{}}

def f0k16a_10_at270() -> B.State:
  B.State{[B.Smelt{10n, 5n, 0n, 22, 2n}, B.Smelt{9n, 10n, 0n, 32, 3n}, B.Smelt{2n, 1n, 0n, 0, 2n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{9n, 3n, 0n, 17, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 1n, 1n, 2n, 2n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Silicon{}, 413390688, M.Silicon{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [150n, 210n], 10n, True{}, False{}}

def f0k16a_10_at315() -> B.State:
  B.State{[B.Smelt{10n, 6n, 0n, 27, 1n}, B.Smelt{10n, 10n, 0n, 37, 3n}, B.Smelt{5n, 1n, 0n, 0, 2n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{10n, 4n, 0n, 22, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 1n, 2n, 2n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 344026880, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 338228704, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [105n, 225n], 15n, True{}, False{}}

def f0k16a_10_at360() -> B.State:
  B.State{[B.Smelt{10n, 7n, 0n, 32, 1n}, B.Smelt{9n, 8n, 1n, 2, 3n}, B.Smelt{10n, 2n, 0n, 21, 2n}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 5n, 0n, 27, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 2n, 2n, 2n, 2n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [60n, 240n], 0n, True{}, False{}}

def f0k16a_10_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 37n, B.Live{f0k16a_plant(), f0k16a_10_at360()}))):
  {==}

def f0k16a_10_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16a_plant(), f0k16a_10_at315()}) == B.Live{f0k16a_plant(), f0k16a_10_at360()} : B.Live}:
  {==}

def f0k16a_10_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 37n), B.Live{f0k16a_plant(), f0k16a_10_at315()}))):
  Open.onward(45n, 37n, B.Live{f0k16a_plant(), f0k16a_10_at315()}, B.Live{f0k16a_plant(), f0k16a_10_at360()}, f0k16a_10_stage315(), f0k16a_10_from360())

def f0k16a_10_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16a_plant(), f0k16a_10_at270()}) == B.Live{f0k16a_plant(), f0k16a_10_at315()} : B.Live}:
  {==}

def f0k16a_10_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 37n)), B.Live{f0k16a_plant(), f0k16a_10_at270()}))):
  Open.onward(45n, Nat.add(45n, 37n), B.Live{f0k16a_plant(), f0k16a_10_at270()}, B.Live{f0k16a_plant(), f0k16a_10_at315()}, f0k16a_10_stage270(), f0k16a_10_from315())

def f0k16a_10_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16a_plant(), f0k16a_10_at225()}) == B.Live{f0k16a_plant(), f0k16a_10_at270()} : B.Live}:
  {==}

def f0k16a_10_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n))), B.Live{f0k16a_plant(), f0k16a_10_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 37n)), B.Live{f0k16a_plant(), f0k16a_10_at225()}, B.Live{f0k16a_plant(), f0k16a_10_at270()}, f0k16a_10_stage225(), f0k16a_10_from270())

def f0k16a_10_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16a_plant(), f0k16a_10_at180()}) == B.Live{f0k16a_plant(), f0k16a_10_at225()} : B.Live}:
  {==}

def f0k16a_10_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n)))), B.Live{f0k16a_plant(), f0k16a_10_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n))), B.Live{f0k16a_plant(), f0k16a_10_at180()}, B.Live{f0k16a_plant(), f0k16a_10_at225()}, f0k16a_10_stage180(), f0k16a_10_from225())

def f0k16a_10_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16a_plant(), f0k16a_10_at135()}) == B.Live{f0k16a_plant(), f0k16a_10_at180()} : B.Live}:
  {==}

def f0k16a_10_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n))))), B.Live{f0k16a_plant(), f0k16a_10_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n)))), B.Live{f0k16a_plant(), f0k16a_10_at135()}, B.Live{f0k16a_plant(), f0k16a_10_at180()}, f0k16a_10_stage135(), f0k16a_10_from180())

def f0k16a_10_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16a_plant(), f0k16a_10_at90()}) == B.Live{f0k16a_plant(), f0k16a_10_at135()} : B.Live}:
  {==}

def f0k16a_10_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n)))))), B.Live{f0k16a_plant(), f0k16a_10_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n))))), B.Live{f0k16a_plant(), f0k16a_10_at90()}, B.Live{f0k16a_plant(), f0k16a_10_at135()}, f0k16a_10_stage90(), f0k16a_10_from135())

def f0k16a_10_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16a_plant(), f0k16a_10_at45()}) == B.Live{f0k16a_plant(), f0k16a_10_at90()} : B.Live}:
  {==}

def f0k16a_10_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n))))))), B.Live{f0k16a_plant(), f0k16a_10_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n)))))), B.Live{f0k16a_plant(), f0k16a_10_at45()}, B.Live{f0k16a_plant(), f0k16a_10_at90()}, f0k16a_10_stage45(), f0k16a_10_from90())

def f0k16a_10_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16a_plant(), f0k16a_10_at0()}) == B.Live{f0k16a_plant(), f0k16a_10_at45()} : B.Live}:
  {==}

def f0k16a_10_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n)))))))), B.Live{f0k16a_plant(), f0k16a_10_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n))))))), B.Live{f0k16a_plant(), f0k16a_10_at0()}, B.Live{f0k16a_plant(), f0k16a_10_at45()}, f0k16a_10_stage0(), f0k16a_10_from45())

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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n)))))))), B.init(B.Job{f0k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f0k16a_10_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7, lit):
  Open.open_leaks(f0k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n)))))))), B.Live{f0k16a_plant(), f0k16a_10_at0()}, {==}, lit, f0k16a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k16a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f0k16a_10_from0())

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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n)))))))), B.init(B.Job{f3k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f3k16a_10_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7, lit):
  OpenT.turned_leaks(f3k16a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 37n)))))))), B.Live{f0k16a_plant(), f0k16a_10_at0()}, {==}, lit, f3k16a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k16a_flat(), f3k16a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f0k16a_10_from0())

# ---- f0k16b_11: a leak after 395 ticks. e0 at 7, 1 starts with True{}, e8 at 2, 1 starts with True{} ----

def f0k16b_11_at0() -> B.State:
  f0k16b_start(Open.turned(True{}), Open.turned(True{}))

def f0k16b_11_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 0n, True{}, 0n, 2n, 2n, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{2n, 4n, 0n, 20, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 75n], 5n, True{}, False{}}

def f0k16b_11_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{4n, 2n, 0n, 27, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{3n, 2n, 0n, 11, 0n}, B.Held{Some{M.Coal{}}, 11n, False{}, 4n, 3n, 3n, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{3n, 8n, 0n, 25, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 450971680}, 450971680, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [30n, 30n], 10n, True{}, False{}}

def f0k16b_11_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 2n, 0n, 5, 1n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{3n, 2n, 0n, 0, 2n}, B.Held{None{}, 0n, False{}, 0n, 3n, 3n, 3n}, B.Stock{0n, 1n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{5n, 10n, 0n, 30, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 408397728, M.Sand{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Coal{}, 365394368, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 319438208, M.Silicon{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [45n, 105n], 15n, True{}, False{}}

def f0k16b_11_at180() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{7n, 3n, 0n, 10, 2n}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Smelt{5n, 1n, 1n, 0, 2n}, B.Held{Some{M.Coal{}}, 11n, False{}, 6n, 2n, 3n, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{6n, 10n, 0n, 35, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.One{M.Silicon{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [60n, 120n], 0n, True{}, False{}}

def f0k16b_11_at225() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{9n, 4n, 0n, 15, 2n}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Smelt{5n, 2n, 0n, 2, 2n}, B.Held{Some{M.Silicon{}}, 0n, True{}, 0n, 2n, 3n, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{7n, 8n, 0n, 0, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Still{}, B.Belt{M.Three{M.Sand{}, 494404448, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 451401088, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 281857216, M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [75n, 195n], 5n, True{}, False{}}

def f0k16b_11_at270() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 4n, 0n, 20, 2n}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Smelt{6n, 3n, 0n, 7, 2n}, B.Held{Some{M.Silicon{}}, 0n, True{}, 0n, 3n, 1n, 3n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{9n, 9n, 0n, 5, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Still{}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Silicon{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [90n, 210n], 10n, True{}, False{}}

def f0k16b_11_at315() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 5n, 0n, 25, 1n}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Smelt{8n, 4n, 0n, 12, 2n}, B.Held{Some{M.Coal{}}, 11n, False{}, 6n, 3n, 3n, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Smelt{9n, 10n, 0n, 10, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Silicon{}, 469762176, M.Silicon{}, 244276256, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [105n, 225n], 15n, True{}, False{}}

def f0k16b_11_at360() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 7n, 0n, 30, 2n}, B.Smelt{9n, 2n, 0n, 15, 0n}, B.Smelt{10n, 4n, 0n, 17, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 3n, 3n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{10n, 10n, 0n, 15, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 365394368, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 338228704, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [60n, 240n], 0n, True{}, False{}}

def f0k16b_11_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 35n, B.Live{f0k16b_plant(), f0k16b_11_at360()}))):
  {==}

def f0k16b_11_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16b_plant(), f0k16b_11_at315()}) == B.Live{f0k16b_plant(), f0k16b_11_at360()} : B.Live}:
  {==}

def f0k16b_11_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 35n), B.Live{f0k16b_plant(), f0k16b_11_at315()}))):
  Open.onward(45n, 35n, B.Live{f0k16b_plant(), f0k16b_11_at315()}, B.Live{f0k16b_plant(), f0k16b_11_at360()}, f0k16b_11_stage315(), f0k16b_11_from360())

def f0k16b_11_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16b_plant(), f0k16b_11_at270()}) == B.Live{f0k16b_plant(), f0k16b_11_at315()} : B.Live}:
  {==}

def f0k16b_11_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 35n)), B.Live{f0k16b_plant(), f0k16b_11_at270()}))):
  Open.onward(45n, Nat.add(45n, 35n), B.Live{f0k16b_plant(), f0k16b_11_at270()}, B.Live{f0k16b_plant(), f0k16b_11_at315()}, f0k16b_11_stage270(), f0k16b_11_from315())

def f0k16b_11_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16b_plant(), f0k16b_11_at225()}) == B.Live{f0k16b_plant(), f0k16b_11_at270()} : B.Live}:
  {==}

def f0k16b_11_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n))), B.Live{f0k16b_plant(), f0k16b_11_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 35n)), B.Live{f0k16b_plant(), f0k16b_11_at225()}, B.Live{f0k16b_plant(), f0k16b_11_at270()}, f0k16b_11_stage225(), f0k16b_11_from270())

def f0k16b_11_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16b_plant(), f0k16b_11_at180()}) == B.Live{f0k16b_plant(), f0k16b_11_at225()} : B.Live}:
  {==}

def f0k16b_11_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))), B.Live{f0k16b_plant(), f0k16b_11_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n))), B.Live{f0k16b_plant(), f0k16b_11_at180()}, B.Live{f0k16b_plant(), f0k16b_11_at225()}, f0k16b_11_stage180(), f0k16b_11_from225())

def f0k16b_11_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16b_plant(), f0k16b_11_at135()}) == B.Live{f0k16b_plant(), f0k16b_11_at180()} : B.Live}:
  {==}

def f0k16b_11_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n))))), B.Live{f0k16b_plant(), f0k16b_11_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))), B.Live{f0k16b_plant(), f0k16b_11_at135()}, B.Live{f0k16b_plant(), f0k16b_11_at180()}, f0k16b_11_stage135(), f0k16b_11_from180())

def f0k16b_11_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16b_plant(), f0k16b_11_at90()}) == B.Live{f0k16b_plant(), f0k16b_11_at135()} : B.Live}:
  {==}

def f0k16b_11_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))), B.Live{f0k16b_plant(), f0k16b_11_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n))))), B.Live{f0k16b_plant(), f0k16b_11_at90()}, B.Live{f0k16b_plant(), f0k16b_11_at135()}, f0k16b_11_stage90(), f0k16b_11_from135())

def f0k16b_11_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16b_plant(), f0k16b_11_at45()}) == B.Live{f0k16b_plant(), f0k16b_11_at90()} : B.Live}:
  {==}

def f0k16b_11_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n))))))), B.Live{f0k16b_plant(), f0k16b_11_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))), B.Live{f0k16b_plant(), f0k16b_11_at45()}, B.Live{f0k16b_plant(), f0k16b_11_at90()}, f0k16b_11_stage45(), f0k16b_11_from90())

def f0k16b_11_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k16b_plant(), f0k16b_11_at0()}) == B.Live{f0k16b_plant(), f0k16b_11_at45()} : B.Live}:
  {==}

def f0k16b_11_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))))), B.Live{f0k16b_plant(), f0k16b_11_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n))))))), B.Live{f0k16b_plant(), f0k16b_11_at0()}, B.Live{f0k16b_plant(), f0k16b_11_at45()}, f0k16b_11_stage0(), f0k16b_11_from45())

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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))))), B.init(B.Job{f0k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f0k16b_11_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8, lit):
  Open.open_leaks(f0k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))))), B.Live{f0k16b_plant(), f0k16b_11_at0()}, {==}, lit, f0k16b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k16b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k16b_11_from0())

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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))))), B.init(B.Job{f3k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))))

def f3k16b_11_leaks(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8, lit):
  OpenT.turned_leaks(f3k16b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k16b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))))), B.Live{f0k16b_plant(), f0k16b_11_at0()}, {==}, lit, f3k16b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k16b_flat(), f3k16b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f0k16b_11_from0())
