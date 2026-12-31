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

# ==== f1k17a: F1 K17 10 B End-GateUnder-Inert-GateUnder-Link-Hub ====

def f1k17a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, True{}, B.bool_at(o, 4n), True{}, True{}, True{}, B.bool_at(o, 8n), B.bool_at(o, 9n), B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f1k17a_plant() -> B.Plant:
  B.Plant{[B.Hub{[B.Way{5n, Game.South{}}, B.Way{6n, Game.West{}}, B.Way{9n, Game.East{}}, B.Way{11n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{1n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.North{}}]}, B.Fixed{}, B.Span{True{}, True{}, Some{B.Way{3n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{0n, Game.North{}}, B.Way{4n, Game.East{}}, B.Way{6n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{5n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{1n}, Some{12n}, Some{7n}, Some{3n}}}, B.Gate{B.Under{}, None{}, B.Four{Some{2n}, Some{10n}, Some{0n}, Some{4n}}}, B.Track{43003360, False{}, Game.South{}, Some{9n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{0n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}]}

def f1k17a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 2n, 1n, e0), Open.tile(B.Smelter{}, 9n, 0n, e1), Open.tile(B.Smelter{}, 4n, 0n, e2), Open.phase(8n, 0n, None{}, e3), Open.tile(B.Node{}, 3n, 0n, e4), Open.phase(2n, 0n, Some{Game.Link{8n, 0n}}, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Smelter{}, 6n, 0n, e7), Open.tile(B.Underflow{}, 8n, 1n, e8), Open.tile(B.Underflow{}, 3n, 1n, e9)]}, [P.Inlet{3n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 1n, Game.North{}}], [Game.Link{3n, 0n}]}

def f1k17a_start(+c8: B.Cell, +c9: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c8, c9, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f1k17a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k17a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k17a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k17a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k17a_plant(), f1k17a_start(Blank.e_Cell(B.flips_of(Open.rot(e8))), Blank.e_Cell(B.flips_of(Open.rot(e9))))} : B.Live}:
  {==}

def f2k17a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 1n, 8n, e0), Open.tile(B.Smelter{}, 0n, 0n, e1), Open.tile(B.Smelter{}, 0n, 5n, e2), Open.phase(0n, 2n, None{}, e3), Open.tile(B.Node{}, 0n, 7n, e4), Open.phase(0n, 8n, Some{Game.Link{0n, 2n}}, e5), Open.tile(B.Smelter{}, 0n, 9n, e6), Open.tile(B.Smelter{}, 0n, 3n, e7), Open.tile(B.Underflow{}, 1n, 2n, e8), Open.tile(B.Underflow{}, 1n, 7n, e9)]}, [P.Inlet{1n, 7n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 8n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 2n, Game.East{}}], [Game.Link{0n, 7n}]}

def f2k17a_start(+c8: B.Cell, +c9: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c8, c9, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f2k17a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k17a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k17a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k17a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k17a_plant()), f2k17a_start(BlankN.e_Cell(B.flips_of(Open.rot(e8))), BlankN.e_Cell(B.flips_of(Open.rot(e9))))} : B.Live}:
  {==}

def f1k17a_flat() -> M.Yes(Turn.flat_plant(f1k17a_plant())):
  {==}

# ---- f1k17a_00: a leak after 407 ticks. e8 at 8, 1 starts with False{}, e9 at 3, 1 starts with False{} ----

def f1k17a_00_at0() -> B.State:
  f1k17a_start(Open.turned(False{}), Open.turned(False{}))

def f1k17a_00_at45() -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{1n, 4n, 0n, 9, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k17a_00_at90() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 11n, False{}, 4n, 1n, 2n, 1n}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Smelt{2n, 9n, 0n, 14, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 244276256}, 244276256, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [30n, 90n], 10n, True{}, False{}}

def f1k17a_00_at135() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 1n, 1n, 1n}, B.Smelt{6n, 2n, 0n, 21, 0n}, B.Smelt{4n, 10n, 0n, 19, 3n}, B.Stock{0n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Smelt{5n, 1n, 0n, 0, 1n}, B.Smelt{1n, 2n, 0n, 2, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 365125920, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 338228704}, 338228704, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [45n, 165n], 15n, True{}, False{}}

def f1k17a_00_at180() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 11n, False{}, 6n, 2n, 2n, 1n}, B.Smelt{7n, 1n, 0n, 0, 2n}, B.Smelt{5n, 10n, 0n, 24, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{7n, 2n, 0n, 3, 2n}, B.Smelt{0n, 1n, 1n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Silicon{}, 507343168, M.Silicon{}, 281857216, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [120n, 180n], 0n, True{}, False{}}

def f1k17a_00_at225() -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 1n}, B.Smelt{8n, 2n, 1n, 1, 2n}, B.Smelt{7n, 10n, 0n, 29, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{9n, 3n, 0n, 8, 2n}, B.Smelt{1n, 1n, 0n, 0, 3n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Sand{}, 451401088, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 408397728, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Silicon{}, 357019200, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [195n, 255n], 5n, True{}, False{}}

def f1k17a_00_at270() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 11n, False{}, 6n, 1n, 2n, 1n}, B.Smelt{8n, 3n, 1n, 6, 2n}, B.Smelt{8n, 10n, 0n, 34, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{10n, 3n, 0n, 13, 1n}, B.Smelt{2n, 1n, 0n, 0, 3n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 450971680, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [210n, 263n], 10n, True{}, False{}}

def f1k17a_00_at315() -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 1n}, B.Smelt{9n, 4n, 0n, 11, 2n}, B.Smelt{10n, 10n, 0n, 39, 3n}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 4n, 0n, 18, 2n}, B.Smelt{4n, 1n, 0n, 0, 3n}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 263066736, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [225n, 285n], 15n, True{}, False{}}

def f1k17a_00_at360() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 11n, False{}, 3n, 1n, 1n, 1n}, B.Smelt{10n, 5n, 0n, 16, 2n}, B.Smelt{9n, 9n, 0n, 4, 3n}, B.Stock{0n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{10n, 5n, 0n, 23, 1n}, B.Smelt{8n, 1n, 0n, 0, 3n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [240n, 232n], 0n, True{}, False{}}

def f1k17a_00_at405() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 11n, False{}, 5n, 2n, 1n, 1n}, B.Smelt{10n, 6n, 1n, 21, 2n}, B.Smelt{9n, 9n, 0n, 9, 3n}, B.Stock{0n, 1n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Smelt{10n, 7n, 0n, 28, 2n}, B.Smelt{10n, 1n, 0n, 0, 3n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Coal{}, 507343168, M.Silicon{}, 281857216, M.Coal{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [195n, 238n], 5n, True{}, False{}}

def f1k17a_00_from405() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 2n, B.Live{f1k17a_plant(), f1k17a_00_at405()}))):
  {==}

def f1k17a_00_stage360() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17a_plant(), f1k17a_00_at360()}) == B.Live{f1k17a_plant(), f1k17a_00_at405()} : B.Live}:
  {==}

def f1k17a_00_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 2n), B.Live{f1k17a_plant(), f1k17a_00_at360()}))):
  Open.onward(45n, 2n, B.Live{f1k17a_plant(), f1k17a_00_at360()}, B.Live{f1k17a_plant(), f1k17a_00_at405()}, f1k17a_00_stage360(), f1k17a_00_from405())

def f1k17a_00_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17a_plant(), f1k17a_00_at315()}) == B.Live{f1k17a_plant(), f1k17a_00_at360()} : B.Live}:
  {==}

def f1k17a_00_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 2n)), B.Live{f1k17a_plant(), f1k17a_00_at315()}))):
  Open.onward(45n, Nat.add(45n, 2n), B.Live{f1k17a_plant(), f1k17a_00_at315()}, B.Live{f1k17a_plant(), f1k17a_00_at360()}, f1k17a_00_stage315(), f1k17a_00_from360())

def f1k17a_00_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17a_plant(), f1k17a_00_at270()}) == B.Live{f1k17a_plant(), f1k17a_00_at315()} : B.Live}:
  {==}

def f1k17a_00_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))), B.Live{f1k17a_plant(), f1k17a_00_at270()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 2n)), B.Live{f1k17a_plant(), f1k17a_00_at270()}, B.Live{f1k17a_plant(), f1k17a_00_at315()}, f1k17a_00_stage270(), f1k17a_00_from315())

def f1k17a_00_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17a_plant(), f1k17a_00_at225()}) == B.Live{f1k17a_plant(), f1k17a_00_at270()} : B.Live}:
  {==}

def f1k17a_00_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n)))), B.Live{f1k17a_plant(), f1k17a_00_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))), B.Live{f1k17a_plant(), f1k17a_00_at225()}, B.Live{f1k17a_plant(), f1k17a_00_at270()}, f1k17a_00_stage225(), f1k17a_00_from270())

def f1k17a_00_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17a_plant(), f1k17a_00_at180()}) == B.Live{f1k17a_plant(), f1k17a_00_at225()} : B.Live}:
  {==}

def f1k17a_00_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))), B.Live{f1k17a_plant(), f1k17a_00_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n)))), B.Live{f1k17a_plant(), f1k17a_00_at180()}, B.Live{f1k17a_plant(), f1k17a_00_at225()}, f1k17a_00_stage180(), f1k17a_00_from225())

def f1k17a_00_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17a_plant(), f1k17a_00_at135()}) == B.Live{f1k17a_plant(), f1k17a_00_at180()} : B.Live}:
  {==}

def f1k17a_00_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n)))))), B.Live{f1k17a_plant(), f1k17a_00_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))), B.Live{f1k17a_plant(), f1k17a_00_at135()}, B.Live{f1k17a_plant(), f1k17a_00_at180()}, f1k17a_00_stage135(), f1k17a_00_from180())

def f1k17a_00_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17a_plant(), f1k17a_00_at90()}) == B.Live{f1k17a_plant(), f1k17a_00_at135()} : B.Live}:
  {==}

def f1k17a_00_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))), B.Live{f1k17a_plant(), f1k17a_00_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n)))))), B.Live{f1k17a_plant(), f1k17a_00_at90()}, B.Live{f1k17a_plant(), f1k17a_00_at135()}, f1k17a_00_stage90(), f1k17a_00_from135())

def f1k17a_00_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17a_plant(), f1k17a_00_at45()}) == B.Live{f1k17a_plant(), f1k17a_00_at90()} : B.Live}:
  {==}

def f1k17a_00_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n)))))))), B.Live{f1k17a_plant(), f1k17a_00_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))), B.Live{f1k17a_plant(), f1k17a_00_at45()}, B.Live{f1k17a_plant(), f1k17a_00_at90()}, f1k17a_00_stage45(), f1k17a_00_from90())

def f1k17a_00_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17a_plant(), f1k17a_00_at0()}) == B.Live{f1k17a_plant(), f1k17a_00_at45()} : B.Live}:
  {==}

def f1k17a_00_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))))), B.Live{f1k17a_plant(), f1k17a_00_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n)))))))), B.Live{f1k17a_plant(), f1k17a_00_at0()}, B.Live{f1k17a_plant(), f1k17a_00_at45()}, f1k17a_00_stage0(), f1k17a_00_from45())

def f1k17a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}, +h9: {Open.half(Open.rot(e9)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k17a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k17a_plant(), f1k17a_00_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f1k17a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k17a_plant(), f1k17a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e9), False{}, h9) : {Blank.e_Live(Canon.fresh(f1k17a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k17a_plant(), f1k17a_start(Blank.e_Cell(B.flips_of(Open.rot(e8))), _)} : B.Live}
  f1k17a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k17a_00_sure:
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
  for +h9: {Open.half(Open.rot(e9)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))))), Canon.fresh(f1k17a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k17a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8, h9):
  Sure.open_sure(f1k17a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))))), B.Live{f1k17a_plant(), f1k17a_00_at0()}, f1k17a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k17a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8, h9), f1k17a_00_from0())

def f2k17a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}, +h9: {OpenT.half(Open.rot(e9)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k17a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k17a_plant(), f1k17a_00_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f2k17a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k17a_plant()), f2k17a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e9), False{}, h9) : {BlankN.e_Live(Canon.fresh(f2k17a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k17a_plant()), f2k17a_start(BlankN.e_Cell(B.flips_of(Open.rot(e8))), _)} : B.Live}
  f2k17a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k17a_00_sure:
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
  for +h9: {OpenT.half(Open.rot(e9)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))))), Canon.fresh(f2k17a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k17a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8, h9):
  Sure.turned_sure(f2k17a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))))), B.Live{f1k17a_plant(), f1k17a_00_at0()}, f2k17a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k17a_flat(), f2k17a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8, h9), f1k17a_00_from0())

# ==== f1k17b: F1 K17 10 B End-GateUnder-Inert-GateUnder-Link-Hub ====

def f1k17b_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), B.bool_at(o, 1n), True{}, True{}, True{}, B.bool_at(o, 5n), True{}, True{}, B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f1k17b_plant() -> B.Plant:
  B.Plant{[B.Fixed{}, B.Hub{[B.Way{2n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.South{}}, B.Way{11n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.East{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{6n, Game.West{}}, B.Way{8n, Game.North{}}, B.Way{9n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{10n}, Some{1n}, Some{0n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{4n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Span{True{}, True{}, Some{B.Way{4n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{0n, Game.East{}}, B.Way{1n, Game.North{}}, B.Way{2n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{9n}, Some{12n}, Some{6n}, Some{4n}}}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Track{43003360, False{}, Game.South{}, Some{5n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{1n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}]}

def f1k17b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Node{}, 3n, 0n, e0), Open.tile(B.Router{}, 2n, 1n, e1), Open.tile(B.Smelter{}, 0n, 0n, e2), Open.tile(B.Smelter{}, 4n, 0n, e3), Open.phase(8n, 0n, None{}, e4), Open.tile(B.Underflow{}, 3n, 1n, e5), Open.tile(B.Smelter{}, 6n, 0n, e6), Open.phase(2n, 0n, Some{Game.Link{8n, 0n}}, e7), Open.tile(B.Underflow{}, 8n, 1n, e8), Open.tile(B.Smelter{}, 9n, 0n, e9)]}, [P.Inlet{3n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 1n, Game.North{}}], [Game.Link{3n, 0n}]}

def f1k17b_start(+c5: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[B.Still{}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c8, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f1k17b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k17b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k17b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k17b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k17b_plant(), f1k17b_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), Blank.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f2k17b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Node{}, 0n, 7n, e0), Open.tile(B.Router{}, 1n, 8n, e1), Open.tile(B.Smelter{}, 0n, 9n, e2), Open.tile(B.Smelter{}, 0n, 5n, e3), Open.phase(0n, 2n, None{}, e4), Open.tile(B.Underflow{}, 1n, 7n, e5), Open.tile(B.Smelter{}, 0n, 3n, e6), Open.phase(0n, 8n, Some{Game.Link{0n, 2n}}, e7), Open.tile(B.Underflow{}, 1n, 2n, e8), Open.tile(B.Smelter{}, 0n, 0n, e9)]}, [P.Inlet{1n, 7n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 8n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 2n, Game.East{}}], [Game.Link{0n, 7n}]}

def f2k17b_start(+c5: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[B.Still{}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c8, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f2k17b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k17b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k17b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k17b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k17b_plant()), f2k17b_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), BlankN.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f1k17b_flat() -> M.Yes(Turn.flat_plant(f1k17b_plant())):
  {==}

# ---- f1k17b_01: a leak after 427 ticks. e5 at 3, 1 starts with True{}, e8 at 8, 1 starts with False{} ----

def f1k17b_01_at0() -> B.State:
  f1k17b_start(Open.turned(True{}), Open.turned(False{}))

def f1k17b_01_at45() -> B.State:
  B.State{[B.Still{}, B.Held{None{}, 0n, False{}, 0n, 2n, 1n, 0n}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Smelt{1n, 5n, 0n, 15, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 75n], 5n, True{}, False{}}

def f1k17b_01_at90() -> B.State:
  B.State{[B.Still{}, B.Held{Some{M.Sand{}}, 5n, False{}, 1n, 1n, 3n, 3n}, B.Smelt{4n, 2n, 0n, 18, 0n}, B.Smelt{3n, 8n, 0n, 20, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.One{M.Silicon{}, 244276256}, 244276256, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [30n, 150n], 10n, True{}, False{}}

def f1k17b_01_at135() -> B.State:
  B.State{[B.Still{}, B.Held{None{}, 0n, False{}, 0n, 1n, 3n, 3n}, B.Smelt{5n, 2n, 0n, 2, 1n}, B.Smelt{4n, 10n, 0n, 25, 2n}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{4n, 2n, 0n, 10, 0n}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Silicon{}, 450971680, M.Silicon{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [105n, 285n], 15n, True{}, False{}}

def f1k17b_01_at180() -> B.State:
  B.State{[B.Still{}, B.Held{Some{M.Coal{}}, 11n, False{}, 2n, 1n, 1n, 3n}, B.Smelt{7n, 3n, 0n, 7, 2n}, B.Smelt{5n, 10n, 0n, 30, 2n}, B.Stock{0n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{5n, 3n, 0n, 15, 2n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Silicon{}, 432181184, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [120n, 279n], 0n, True{}, False{}}

def f1k17b_01_at225() -> B.State:
  B.State{[B.Still{}, B.Held{None{}, 0n, False{}, 0n, 3n, 3n, 3n}, B.Smelt{8n, 3n, 0n, 12, 1n}, B.Smelt{7n, 10n, 0n, 35, 2n}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{5n, 4n, 0n, 20, 2n}, B.Belt{M.Three{M.Sand{}, 494136000, M.Sand{}, 279387648, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Silicon{}, 300647712, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [135n, 300n], 5n, True{}, False{}}

def f1k17b_01_at270() -> B.State:
  B.State{[B.Still{}, B.Held{Some{M.Coal{}}, 11n, False{}, 3n, 3n, 1n, 3n}, B.Smelt{10n, 4n, 0n, 17, 2n}, B.Smelt{7n, 8n, 1n, 0, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{5n, 5n, 0n, 25, 2n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Silicon{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [150n, 290n], 10n, True{}, False{}}

def f1k17b_01_at315() -> B.State:
  B.State{[B.Still{}, B.Held{Some{M.Coal{}}, 11n, False{}, 4n, 1n, 3n, 3n}, B.Smelt{10n, 5n, 0n, 22, 1n}, B.Smelt{9n, 10n, 0n, 5, 2n}, B.Stock{0n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{6n, 5n, 0n, 30, 2n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Silicon{}, 169114336}, 169114336, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [165n, 246n], 15n, True{}, False{}}

def f1k17b_01_at360() -> B.State:
  B.State{[B.Still{}, B.Held{Some{M.Coal{}}, 11n, False{}, 6n, 1n, 3n, 3n}, B.Smelt{10n, 6n, 0n, 27, 2n}, B.Smelt{9n, 10n, 0n, 10, 2n}, B.Stock{0n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{8n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{9n, 6n, 0n, 35, 2n}, B.Belt{M.Three{M.Sand{}, 516040320, M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [120n, 249n], 0n, True{}, False{}}

def f1k17b_01_at405() -> B.State:
  B.State{[B.Still{}, B.Held{Some{M.Coal{}}, 11n, False{}, 5n, 2n, 3n, 3n}, B.Smelt{10n, 7n, 0n, 32, 1n}, B.Smelt{9n, 10n, 0n, 15, 2n}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 2n, 0n, 32, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{9n, 4n, 1n, 0, 2n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 357019200, M.Coal{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [135n, 273n], 5n, True{}, False{}}

def f1k17b_01_from405() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k17b_plant(), f1k17b_01_at405()}))):
  {==}

def f1k17b_01_stage360() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17b_plant(), f1k17b_01_at360()}) == B.Live{f1k17b_plant(), f1k17b_01_at405()} : B.Live}:
  {==}

def f1k17b_01_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k17b_plant(), f1k17b_01_at360()}))):
  Open.onward(45n, 22n, B.Live{f1k17b_plant(), f1k17b_01_at360()}, B.Live{f1k17b_plant(), f1k17b_01_at405()}, f1k17b_01_stage360(), f1k17b_01_from405())

def f1k17b_01_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17b_plant(), f1k17b_01_at315()}) == B.Live{f1k17b_plant(), f1k17b_01_at360()} : B.Live}:
  {==}

def f1k17b_01_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k17b_plant(), f1k17b_01_at315()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k17b_plant(), f1k17b_01_at315()}, B.Live{f1k17b_plant(), f1k17b_01_at360()}, f1k17b_01_stage315(), f1k17b_01_from360())

def f1k17b_01_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17b_plant(), f1k17b_01_at270()}) == B.Live{f1k17b_plant(), f1k17b_01_at315()} : B.Live}:
  {==}

def f1k17b_01_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k17b_plant(), f1k17b_01_at270()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k17b_plant(), f1k17b_01_at270()}, B.Live{f1k17b_plant(), f1k17b_01_at315()}, f1k17b_01_stage270(), f1k17b_01_from315())

def f1k17b_01_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17b_plant(), f1k17b_01_at225()}) == B.Live{f1k17b_plant(), f1k17b_01_at270()} : B.Live}:
  {==}

def f1k17b_01_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))), B.Live{f1k17b_plant(), f1k17b_01_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k17b_plant(), f1k17b_01_at225()}, B.Live{f1k17b_plant(), f1k17b_01_at270()}, f1k17b_01_stage225(), f1k17b_01_from270())

def f1k17b_01_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17b_plant(), f1k17b_01_at180()}) == B.Live{f1k17b_plant(), f1k17b_01_at225()} : B.Live}:
  {==}

def f1k17b_01_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))), B.Live{f1k17b_plant(), f1k17b_01_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))), B.Live{f1k17b_plant(), f1k17b_01_at180()}, B.Live{f1k17b_plant(), f1k17b_01_at225()}, f1k17b_01_stage180(), f1k17b_01_from225())

def f1k17b_01_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17b_plant(), f1k17b_01_at135()}) == B.Live{f1k17b_plant(), f1k17b_01_at180()} : B.Live}:
  {==}

def f1k17b_01_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))))), B.Live{f1k17b_plant(), f1k17b_01_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))), B.Live{f1k17b_plant(), f1k17b_01_at135()}, B.Live{f1k17b_plant(), f1k17b_01_at180()}, f1k17b_01_stage135(), f1k17b_01_from180())

def f1k17b_01_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17b_plant(), f1k17b_01_at90()}) == B.Live{f1k17b_plant(), f1k17b_01_at135()} : B.Live}:
  {==}

def f1k17b_01_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), B.Live{f1k17b_plant(), f1k17b_01_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))))), B.Live{f1k17b_plant(), f1k17b_01_at90()}, B.Live{f1k17b_plant(), f1k17b_01_at135()}, f1k17b_01_stage90(), f1k17b_01_from135())

def f1k17b_01_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17b_plant(), f1k17b_01_at45()}) == B.Live{f1k17b_plant(), f1k17b_01_at90()} : B.Live}:
  {==}

def f1k17b_01_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))))))), B.Live{f1k17b_plant(), f1k17b_01_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), B.Live{f1k17b_plant(), f1k17b_01_at45()}, B.Live{f1k17b_plant(), f1k17b_01_at90()}, f1k17b_01_stage45(), f1k17b_01_from90())

def f1k17b_01_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17b_plant(), f1k17b_01_at0()}) == B.Live{f1k17b_plant(), f1k17b_01_at45()} : B.Live}:
  {==}

def f1k17b_01_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))))), B.Live{f1k17b_plant(), f1k17b_01_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))))))), B.Live{f1k17b_plant(), f1k17b_01_at0()}, B.Live{f1k17b_plant(), f1k17b_01_at45()}, f1k17b_01_stage0(), f1k17b_01_from45())

def f1k17b_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k17b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k17b_plant(), f1k17b_01_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k17b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k17b_plant(), f1k17b_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f1k17b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k17b_plant(), f1k17b_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f1k17b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k17b_01_sure:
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
  for +h8: {Open.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))))), Canon.fresh(f1k17b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17b_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k17b_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h8):
  Sure.open_sure(f1k17b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))))), B.Live{f1k17b_plant(), f1k17b_01_at0()}, f1k17b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k17b_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h8), f1k17b_01_from0())

def f2k17b_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k17b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k17b_plant(), f1k17b_01_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k17b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k17b_plant()), f2k17b_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f2k17b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k17b_plant()), f2k17b_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f2k17b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k17b_01_sure:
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
  for +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))))), Canon.fresh(f2k17b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17b_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k17b_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h8):
  Sure.turned_sure(f2k17b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))))), B.Live{f1k17b_plant(), f1k17b_01_at0()}, f2k17b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k17b_flat(), f2k17b_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h8), f1k17b_01_from0())

# ---- f1k17a_10: a leak after 407 ticks. e8 at 8, 1 starts with True{}, e9 at 3, 1 starts with False{} ----

def f1k17a_10_at0() -> B.State:
  f1k17a_start(Open.turned(True{}), Open.turned(False{}))

def f1k17a_10_at45() -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{1n, 4n, 0n, 9, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k17a_10_at90() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 11n, False{}, 4n, 1n, 2n, 1n}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Smelt{2n, 9n, 0n, 14, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 244276256}, 244276256, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [30n, 90n], 10n, True{}, False{}}

def f1k17a_10_at135() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 1n, 1n, 1n}, B.Smelt{6n, 2n, 0n, 21, 0n}, B.Smelt{4n, 10n, 0n, 19, 3n}, B.Stock{0n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Smelt{5n, 1n, 0n, 0, 1n}, B.Smelt{1n, 2n, 0n, 2, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 365125920, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 338228704}, 338228704, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [45n, 165n], 15n, True{}, False{}}

def f1k17a_10_at180() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 11n, False{}, 6n, 2n, 2n, 1n}, B.Smelt{7n, 1n, 0n, 0, 2n}, B.Smelt{5n, 10n, 0n, 24, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{7n, 2n, 0n, 3, 2n}, B.Smelt{0n, 1n, 1n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Silicon{}, 507343168, M.Silicon{}, 281857216, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [120n, 180n], 0n, True{}, False{}}

def f1k17a_10_at225() -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 1n}, B.Smelt{8n, 2n, 1n, 1, 2n}, B.Smelt{7n, 10n, 0n, 29, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{9n, 3n, 0n, 8, 2n}, B.Smelt{1n, 1n, 0n, 0, 3n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Sand{}, 451401088, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 408397728, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Silicon{}, 357019200, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [195n, 255n], 5n, True{}, False{}}

def f1k17a_10_at270() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 11n, False{}, 6n, 1n, 2n, 1n}, B.Smelt{8n, 3n, 1n, 6, 2n}, B.Smelt{8n, 10n, 0n, 34, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{10n, 3n, 0n, 13, 1n}, B.Smelt{2n, 1n, 0n, 0, 3n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 450971680, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [210n, 263n], 10n, True{}, False{}}

def f1k17a_10_at315() -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 1n}, B.Smelt{9n, 4n, 0n, 11, 2n}, B.Smelt{10n, 10n, 0n, 39, 3n}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 4n, 0n, 18, 2n}, B.Smelt{4n, 1n, 0n, 0, 3n}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 263066736, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [225n, 285n], 15n, True{}, False{}}

def f1k17a_10_at360() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 11n, False{}, 3n, 1n, 1n, 1n}, B.Smelt{10n, 5n, 0n, 16, 2n}, B.Smelt{9n, 9n, 0n, 4, 3n}, B.Stock{0n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{10n, 5n, 0n, 23, 1n}, B.Smelt{8n, 1n, 0n, 0, 3n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [240n, 232n], 0n, True{}, False{}}

def f1k17a_10_at405() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 11n, False{}, 5n, 2n, 1n, 1n}, B.Smelt{10n, 6n, 1n, 21, 2n}, B.Smelt{9n, 9n, 0n, 9, 3n}, B.Stock{0n, 1n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Smelt{10n, 7n, 0n, 28, 2n}, B.Smelt{10n, 1n, 0n, 0, 3n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Coal{}, 507343168, M.Silicon{}, 281857216, M.Coal{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [195n, 238n], 5n, True{}, False{}}

def f1k17a_10_from405() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 2n, B.Live{f1k17a_plant(), f1k17a_10_at405()}))):
  {==}

def f1k17a_10_stage360() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17a_plant(), f1k17a_10_at360()}) == B.Live{f1k17a_plant(), f1k17a_10_at405()} : B.Live}:
  {==}

def f1k17a_10_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 2n), B.Live{f1k17a_plant(), f1k17a_10_at360()}))):
  Open.onward(45n, 2n, B.Live{f1k17a_plant(), f1k17a_10_at360()}, B.Live{f1k17a_plant(), f1k17a_10_at405()}, f1k17a_10_stage360(), f1k17a_10_from405())

def f1k17a_10_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17a_plant(), f1k17a_10_at315()}) == B.Live{f1k17a_plant(), f1k17a_10_at360()} : B.Live}:
  {==}

def f1k17a_10_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 2n)), B.Live{f1k17a_plant(), f1k17a_10_at315()}))):
  Open.onward(45n, Nat.add(45n, 2n), B.Live{f1k17a_plant(), f1k17a_10_at315()}, B.Live{f1k17a_plant(), f1k17a_10_at360()}, f1k17a_10_stage315(), f1k17a_10_from360())

def f1k17a_10_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17a_plant(), f1k17a_10_at270()}) == B.Live{f1k17a_plant(), f1k17a_10_at315()} : B.Live}:
  {==}

def f1k17a_10_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))), B.Live{f1k17a_plant(), f1k17a_10_at270()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 2n)), B.Live{f1k17a_plant(), f1k17a_10_at270()}, B.Live{f1k17a_plant(), f1k17a_10_at315()}, f1k17a_10_stage270(), f1k17a_10_from315())

def f1k17a_10_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17a_plant(), f1k17a_10_at225()}) == B.Live{f1k17a_plant(), f1k17a_10_at270()} : B.Live}:
  {==}

def f1k17a_10_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n)))), B.Live{f1k17a_plant(), f1k17a_10_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))), B.Live{f1k17a_plant(), f1k17a_10_at225()}, B.Live{f1k17a_plant(), f1k17a_10_at270()}, f1k17a_10_stage225(), f1k17a_10_from270())

def f1k17a_10_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17a_plant(), f1k17a_10_at180()}) == B.Live{f1k17a_plant(), f1k17a_10_at225()} : B.Live}:
  {==}

def f1k17a_10_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))), B.Live{f1k17a_plant(), f1k17a_10_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n)))), B.Live{f1k17a_plant(), f1k17a_10_at180()}, B.Live{f1k17a_plant(), f1k17a_10_at225()}, f1k17a_10_stage180(), f1k17a_10_from225())

def f1k17a_10_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17a_plant(), f1k17a_10_at135()}) == B.Live{f1k17a_plant(), f1k17a_10_at180()} : B.Live}:
  {==}

def f1k17a_10_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n)))))), B.Live{f1k17a_plant(), f1k17a_10_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))), B.Live{f1k17a_plant(), f1k17a_10_at135()}, B.Live{f1k17a_plant(), f1k17a_10_at180()}, f1k17a_10_stage135(), f1k17a_10_from180())

def f1k17a_10_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17a_plant(), f1k17a_10_at90()}) == B.Live{f1k17a_plant(), f1k17a_10_at135()} : B.Live}:
  {==}

def f1k17a_10_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))), B.Live{f1k17a_plant(), f1k17a_10_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n)))))), B.Live{f1k17a_plant(), f1k17a_10_at90()}, B.Live{f1k17a_plant(), f1k17a_10_at135()}, f1k17a_10_stage90(), f1k17a_10_from135())

def f1k17a_10_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17a_plant(), f1k17a_10_at45()}) == B.Live{f1k17a_plant(), f1k17a_10_at90()} : B.Live}:
  {==}

def f1k17a_10_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n)))))))), B.Live{f1k17a_plant(), f1k17a_10_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))), B.Live{f1k17a_plant(), f1k17a_10_at45()}, B.Live{f1k17a_plant(), f1k17a_10_at90()}, f1k17a_10_stage45(), f1k17a_10_from90())

def f1k17a_10_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17a_plant(), f1k17a_10_at0()}) == B.Live{f1k17a_plant(), f1k17a_10_at45()} : B.Live}:
  {==}

def f1k17a_10_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))))), B.Live{f1k17a_plant(), f1k17a_10_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n)))))))), B.Live{f1k17a_plant(), f1k17a_10_at0()}, B.Live{f1k17a_plant(), f1k17a_10_at45()}, f1k17a_10_stage0(), f1k17a_10_from45())

def f1k17a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}, +h9: {Open.half(Open.rot(e9)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k17a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k17a_plant(), f1k17a_10_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f1k17a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k17a_plant(), f1k17a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e9), False{}, h9) : {Blank.e_Live(Canon.fresh(f1k17a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k17a_plant(), f1k17a_start(Blank.e_Cell(B.flips_of(Open.rot(e8))), _)} : B.Live}
  f1k17a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k17a_10_sure:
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
  for +h8: {Open.half(Open.rot(e8)) == True{} : Bool}
  for +h9: {Open.half(Open.rot(e9)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))))), Canon.fresh(f1k17a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k17a_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8, h9):
  Sure.open_sure(f1k17a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))))), B.Live{f1k17a_plant(), f1k17a_10_at0()}, f1k17a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k17a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8, h9), f1k17a_10_from0())

def f2k17a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}, +h9: {OpenT.half(Open.rot(e9)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k17a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k17a_plant(), f1k17a_10_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f2k17a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k17a_plant()), f2k17a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e9), False{}, h9) : {BlankN.e_Live(Canon.fresh(f2k17a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k17a_plant()), f2k17a_start(BlankN.e_Cell(B.flips_of(Open.rot(e8))), _)} : B.Live}
  f2k17a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k17a_10_sure:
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
  for +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}
  for +h9: {OpenT.half(Open.rot(e9)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))))), Canon.fresh(f2k17a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k17a_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8, h9):
  Sure.turned_sure(f2k17a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))))), B.Live{f1k17a_plant(), f1k17a_10_at0()}, f2k17a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k17a_flat(), f2k17a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8, h9), f1k17a_10_from0())

# ---- f1k17b_11: a leak after 427 ticks. e5 at 3, 1 starts with True{}, e8 at 8, 1 starts with True{} ----

def f1k17b_11_at0() -> B.State:
  f1k17b_start(Open.turned(True{}), Open.turned(True{}))

def f1k17b_11_at45() -> B.State:
  B.State{[B.Still{}, B.Held{None{}, 0n, False{}, 0n, 2n, 1n, 0n}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Smelt{1n, 5n, 0n, 15, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 75n], 5n, True{}, False{}}

def f1k17b_11_at90() -> B.State:
  B.State{[B.Still{}, B.Held{Some{M.Sand{}}, 5n, False{}, 1n, 1n, 3n, 3n}, B.Smelt{4n, 2n, 0n, 18, 0n}, B.Smelt{3n, 8n, 0n, 20, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.One{M.Silicon{}, 244276256}, 244276256, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [30n, 150n], 10n, True{}, False{}}

def f1k17b_11_at135() -> B.State:
  B.State{[B.Still{}, B.Held{None{}, 0n, False{}, 0n, 1n, 3n, 3n}, B.Smelt{5n, 2n, 0n, 2, 1n}, B.Smelt{4n, 10n, 0n, 25, 2n}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{4n, 2n, 0n, 10, 0n}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Silicon{}, 450971680, M.Silicon{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [105n, 285n], 15n, True{}, False{}}

def f1k17b_11_at180() -> B.State:
  B.State{[B.Still{}, B.Held{Some{M.Coal{}}, 11n, False{}, 2n, 1n, 1n, 3n}, B.Smelt{7n, 3n, 0n, 7, 2n}, B.Smelt{5n, 10n, 0n, 30, 2n}, B.Stock{0n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 3n, 0n, 15, 2n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Silicon{}, 432181184, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [120n, 279n], 0n, True{}, False{}}

def f1k17b_11_at225() -> B.State:
  B.State{[B.Still{}, B.Held{None{}, 0n, False{}, 0n, 3n, 3n, 3n}, B.Smelt{8n, 3n, 0n, 12, 1n}, B.Smelt{7n, 10n, 0n, 35, 2n}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 4n, 0n, 20, 2n}, B.Belt{M.Three{M.Sand{}, 494136000, M.Sand{}, 279387648, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Silicon{}, 300647712, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [135n, 300n], 5n, True{}, False{}}

def f1k17b_11_at270() -> B.State:
  B.State{[B.Still{}, B.Held{Some{M.Coal{}}, 11n, False{}, 3n, 3n, 1n, 3n}, B.Smelt{10n, 4n, 0n, 17, 2n}, B.Smelt{7n, 8n, 1n, 0, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{5n, 5n, 0n, 25, 2n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Silicon{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [150n, 290n], 10n, True{}, False{}}

def f1k17b_11_at315() -> B.State:
  B.State{[B.Still{}, B.Held{Some{M.Coal{}}, 11n, False{}, 4n, 1n, 3n, 3n}, B.Smelt{10n, 5n, 0n, 22, 1n}, B.Smelt{9n, 10n, 0n, 5, 2n}, B.Stock{0n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{6n, 5n, 0n, 30, 2n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Silicon{}, 169114336}, 169114336, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [165n, 246n], 15n, True{}, False{}}

def f1k17b_11_at360() -> B.State:
  B.State{[B.Still{}, B.Held{Some{M.Coal{}}, 11n, False{}, 6n, 1n, 3n, 3n}, B.Smelt{10n, 6n, 0n, 27, 2n}, B.Smelt{9n, 10n, 0n, 10, 2n}, B.Stock{0n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{8n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{9n, 6n, 0n, 35, 2n}, B.Belt{M.Three{M.Sand{}, 516040320, M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [120n, 249n], 0n, True{}, False{}}

def f1k17b_11_at405() -> B.State:
  B.State{[B.Still{}, B.Held{Some{M.Coal{}}, 11n, False{}, 5n, 2n, 3n, 3n}, B.Smelt{10n, 7n, 0n, 32, 1n}, B.Smelt{9n, 10n, 0n, 15, 2n}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 2n, 0n, 32, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{9n, 4n, 1n, 0, 2n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 357019200, M.Coal{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [135n, 273n], 5n, True{}, False{}}

def f1k17b_11_from405() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k17b_plant(), f1k17b_11_at405()}))):
  {==}

def f1k17b_11_stage360() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17b_plant(), f1k17b_11_at360()}) == B.Live{f1k17b_plant(), f1k17b_11_at405()} : B.Live}:
  {==}

def f1k17b_11_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k17b_plant(), f1k17b_11_at360()}))):
  Open.onward(45n, 22n, B.Live{f1k17b_plant(), f1k17b_11_at360()}, B.Live{f1k17b_plant(), f1k17b_11_at405()}, f1k17b_11_stage360(), f1k17b_11_from405())

def f1k17b_11_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17b_plant(), f1k17b_11_at315()}) == B.Live{f1k17b_plant(), f1k17b_11_at360()} : B.Live}:
  {==}

def f1k17b_11_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k17b_plant(), f1k17b_11_at315()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k17b_plant(), f1k17b_11_at315()}, B.Live{f1k17b_plant(), f1k17b_11_at360()}, f1k17b_11_stage315(), f1k17b_11_from360())

def f1k17b_11_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17b_plant(), f1k17b_11_at270()}) == B.Live{f1k17b_plant(), f1k17b_11_at315()} : B.Live}:
  {==}

def f1k17b_11_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k17b_plant(), f1k17b_11_at270()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k17b_plant(), f1k17b_11_at270()}, B.Live{f1k17b_plant(), f1k17b_11_at315()}, f1k17b_11_stage270(), f1k17b_11_from315())

def f1k17b_11_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17b_plant(), f1k17b_11_at225()}) == B.Live{f1k17b_plant(), f1k17b_11_at270()} : B.Live}:
  {==}

def f1k17b_11_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))), B.Live{f1k17b_plant(), f1k17b_11_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k17b_plant(), f1k17b_11_at225()}, B.Live{f1k17b_plant(), f1k17b_11_at270()}, f1k17b_11_stage225(), f1k17b_11_from270())

def f1k17b_11_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17b_plant(), f1k17b_11_at180()}) == B.Live{f1k17b_plant(), f1k17b_11_at225()} : B.Live}:
  {==}

def f1k17b_11_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))), B.Live{f1k17b_plant(), f1k17b_11_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))), B.Live{f1k17b_plant(), f1k17b_11_at180()}, B.Live{f1k17b_plant(), f1k17b_11_at225()}, f1k17b_11_stage180(), f1k17b_11_from225())

def f1k17b_11_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17b_plant(), f1k17b_11_at135()}) == B.Live{f1k17b_plant(), f1k17b_11_at180()} : B.Live}:
  {==}

def f1k17b_11_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))))), B.Live{f1k17b_plant(), f1k17b_11_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))), B.Live{f1k17b_plant(), f1k17b_11_at135()}, B.Live{f1k17b_plant(), f1k17b_11_at180()}, f1k17b_11_stage135(), f1k17b_11_from180())

def f1k17b_11_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17b_plant(), f1k17b_11_at90()}) == B.Live{f1k17b_plant(), f1k17b_11_at135()} : B.Live}:
  {==}

def f1k17b_11_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), B.Live{f1k17b_plant(), f1k17b_11_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))))), B.Live{f1k17b_plant(), f1k17b_11_at90()}, B.Live{f1k17b_plant(), f1k17b_11_at135()}, f1k17b_11_stage90(), f1k17b_11_from135())

def f1k17b_11_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17b_plant(), f1k17b_11_at45()}) == B.Live{f1k17b_plant(), f1k17b_11_at90()} : B.Live}:
  {==}

def f1k17b_11_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))))))), B.Live{f1k17b_plant(), f1k17b_11_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), B.Live{f1k17b_plant(), f1k17b_11_at45()}, B.Live{f1k17b_plant(), f1k17b_11_at90()}, f1k17b_11_stage45(), f1k17b_11_from90())

def f1k17b_11_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k17b_plant(), f1k17b_11_at0()}) == B.Live{f1k17b_plant(), f1k17b_11_at45()} : B.Live}:
  {==}

def f1k17b_11_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))))), B.Live{f1k17b_plant(), f1k17b_11_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))))))), B.Live{f1k17b_plant(), f1k17b_11_at0()}, B.Live{f1k17b_plant(), f1k17b_11_at45()}, f1k17b_11_stage0(), f1k17b_11_from45())

def f1k17b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k17b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k17b_plant(), f1k17b_11_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k17b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k17b_plant(), f1k17b_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f1k17b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k17b_plant(), f1k17b_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f1k17b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k17b_11_sure:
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
  for +h8: {Open.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))))), Canon.fresh(f1k17b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17b_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k17b_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h8):
  Sure.open_sure(f1k17b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))))), B.Live{f1k17b_plant(), f1k17b_11_at0()}, f1k17b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k17b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h8), f1k17b_11_from0())

def f2k17b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k17b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k17b_plant(), f1k17b_11_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k17b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k17b_plant()), f2k17b_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f2k17b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k17b_plant()), f2k17b_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f2k17b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k17b_11_sure:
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
  for +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))))), Canon.fresh(f2k17b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17b_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k17b_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h8):
  Sure.turned_sure(f2k17b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k17b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))))), B.Live{f1k17b_plant(), f1k17b_11_at0()}, f2k17b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k17b_flat(), f2k17b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h8), f1k17b_11_from0())

# ==== f1k18a: F1 K18 11 B End-GateUnder-Inert-GateOver-Link-Hub ====

def f1k18a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), B.bool_at(o, 1n), True{}, True{}, True{}, B.bool_at(o, 5n), True{}, True{}, True{}, B.bool_at(o, 9n), B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f1k18a_plant() -> B.Plant:
  B.Plant{[B.Fixed{}, B.Gate{B.Under{}, None{}, B.Four{Some{4n}, Some{12n}, Some{6n}, Some{8n}}}, B.Oven{True{}, 1, 40, [B.Way{7n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Gate{B.Over{}, None{}, B.Four{Some{3n}, Some{10n}, Some{9n}, Some{0n}}}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{8n, Game.East{}}]}, B.Span{True{}, True{}, Some{B.Way{8n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{0n, Game.East{}}, B.Way{2n, Game.West{}}, B.Way{9n, Game.North{}}, B.Way{13n, Game.South{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{1n, Game.North{}}, B.Way{4n, Game.East{}}, B.Way{6n, Game.West{}}]}, B.Hub{[B.Way{2n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.South{}}, B.Way{11n, Game.North{}}]}, B.Track{43003360, False{}, Game.South{}, Some{5n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{9n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 15n, M.Coal{}, Rate.Rate{11n, 59n}}]}

def f1k18a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Node{}, 3n, 0n, e0), Open.tile(B.Underflow{}, 8n, 1n, e1), Open.tile(B.Smelter{}, 0n, 0n, e2), Open.tile(B.Smelter{}, 4n, 0n, e3), Open.tile(B.Smelter{}, 9n, 0n, e4), Open.tile(B.Overflow{}, 3n, 1n, e5), Open.tile(B.Smelter{}, 6n, 0n, e6), Open.phase(2n, 0n, Some{Game.Link{8n, 0n}}, e7), Open.phase(8n, 0n, None{}, e8), Open.tile(B.Router{}, 2n, 1n, e9)]}, [P.Inlet{3n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 1n, Game.North{}}, P.Outlet{2n, 0n, Game.South{}}], [Game.Link{3n, 0n}]}

def f1k18a_start(+c1: B.Cell, +c5: B.Cell) -> B.State:
  B.State{[B.Still{}, c1, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f1k18a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k18a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k18a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k18a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k18a_plant(), f1k18a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f2k18a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Node{}, 0n, 7n, e0), Open.tile(B.Underflow{}, 1n, 2n, e1), Open.tile(B.Smelter{}, 0n, 9n, e2), Open.tile(B.Smelter{}, 0n, 5n, e3), Open.tile(B.Smelter{}, 0n, 0n, e4), Open.tile(B.Overflow{}, 1n, 7n, e5), Open.tile(B.Smelter{}, 0n, 3n, e6), Open.phase(0n, 8n, Some{Game.Link{0n, 2n}}, e7), Open.phase(0n, 2n, None{}, e8), Open.tile(B.Router{}, 1n, 8n, e9)]}, [P.Inlet{1n, 7n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 8n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 2n, Game.East{}}, P.Outlet{0n, 8n, Game.West{}}], [Game.Link{0n, 7n}]}

def f2k18a_start(+c1: B.Cell, +c5: B.Cell) -> B.State:
  B.State{[B.Still{}, c1, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f2k18a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k18a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k18a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k18a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k18a_plant()), f2k18a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f1k18a_flat() -> M.Yes(Turn.flat_plant(f1k18a_plant())):
  {==}

# ---- f1k18a_00: a leak after 395 ticks. e1 at 8, 1 starts with False{}, e5 at 3, 1 starts with False{} ----

def f1k18a_00_at0() -> B.State:
  f1k18a_start(Open.turned(False{}), Open.turned(False{}))

def f1k18a_00_at45() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Smelt{1n, 4n, 0n, 13, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 4n, 3n, 1n, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f1k18a_00_at90() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{5n, 3n, 0n, 33, 0n}, B.Smelt{3n, 7n, 0n, 18, 2n}, B.Smelt{2n, 2n, 0n, 15, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 3n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 451401088, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 338228704}, 338228704, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 90n], 10n, True{}, False{}}

def f1k18a_00_at135() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 2n, 0n, 0, 1n}, B.Smelt{5n, 10n, 0n, 23, 2n}, B.Smelt{3n, 1n, 0n, 0, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 1n, 2n, 3n}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Coal{}, 365125920, M.Coal{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Silicon{}, 169114336}, 169114336, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [105n, 105n], 15n, True{}, False{}}

def f1k18a_00_at180() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{8n, 3n, 0n, 5, 1n}, B.Smelt{6n, 10n, 0n, 28, 2n}, B.Smelt{6n, 3n, 0n, 21, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 1n, 1n, 1n, 3n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 344026880, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 450971680, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [60n, 120n], 0n, True{}, False{}}

def f1k18a_00_at225() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{9n, 3n, 0n, 10, 1n}, B.Smelt{8n, 10n, 0n, 33, 2n}, B.Smelt{7n, 3n, 0n, 16, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 2n, 0n, 36, 0n}, B.Stock{0n, 1n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 3n, 3n, 3n}, B.Belt{M.Three{M.Sand{}, 494136000, M.Sand{}, 279387648, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Silicon{}, 300647712, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [135n, 195n], 5n, True{}, False{}}

def f1k18a_00_at270() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{10n, 4n, 0n, 15, 2n}, B.Smelt{9n, 10n, 0n, 38, 2n}, B.Smelt{7n, 4n, 0n, 21, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 1n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 7n, 3n, 1n, 3n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 413390688, M.Silicon{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [150n, 210n], 10n, True{}, False{}}

def f1k18a_00_at315() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 6n, 0n, 20, 1n}, B.Smelt{9n, 8n, 1n, 3, 2n}, B.Smelt{10n, 5n, 0n, 26, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 0n, 0n, 0, 1n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 1n, 1n, 3n, 3n}, B.Belt{M.Three{M.Sand{}, 516040320, M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Silicon{}, 338228704, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [105n, 225n], 15n, True{}, False{}}

def f1k18a_00_at360() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 7n, 0n, 25, 2n}, B.Smelt{10n, 9n, 1n, 8, 2n}, B.Smelt{10n, 6n, 0n, 31, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{9n, 0n, 0n, 0, 1n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 1n, 2n, 3n}, B.Belt{M.Three{M.Sand{}, 516040320, M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 365125920, M.Coal{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Silicon{}, 179851728}, 179851728, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [60n, 240n], 0n, True{}, False{}}

def f1k18a_00_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 35n, B.Live{f1k18a_plant(), f1k18a_00_at360()}))):
  {==}

def f1k18a_00_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18a_plant(), f1k18a_00_at315()}) == B.Live{f1k18a_plant(), f1k18a_00_at360()} : B.Live}:
  {==}

def f1k18a_00_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 35n), B.Live{f1k18a_plant(), f1k18a_00_at315()}))):
  Open.onward(45n, 35n, B.Live{f1k18a_plant(), f1k18a_00_at315()}, B.Live{f1k18a_plant(), f1k18a_00_at360()}, f1k18a_00_stage315(), f1k18a_00_from360())

def f1k18a_00_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18a_plant(), f1k18a_00_at270()}) == B.Live{f1k18a_plant(), f1k18a_00_at315()} : B.Live}:
  {==}

def f1k18a_00_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 35n)), B.Live{f1k18a_plant(), f1k18a_00_at270()}))):
  Open.onward(45n, Nat.add(45n, 35n), B.Live{f1k18a_plant(), f1k18a_00_at270()}, B.Live{f1k18a_plant(), f1k18a_00_at315()}, f1k18a_00_stage270(), f1k18a_00_from315())

def f1k18a_00_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18a_plant(), f1k18a_00_at225()}) == B.Live{f1k18a_plant(), f1k18a_00_at270()} : B.Live}:
  {==}

def f1k18a_00_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n))), B.Live{f1k18a_plant(), f1k18a_00_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 35n)), B.Live{f1k18a_plant(), f1k18a_00_at225()}, B.Live{f1k18a_plant(), f1k18a_00_at270()}, f1k18a_00_stage225(), f1k18a_00_from270())

def f1k18a_00_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18a_plant(), f1k18a_00_at180()}) == B.Live{f1k18a_plant(), f1k18a_00_at225()} : B.Live}:
  {==}

def f1k18a_00_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))), B.Live{f1k18a_plant(), f1k18a_00_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n))), B.Live{f1k18a_plant(), f1k18a_00_at180()}, B.Live{f1k18a_plant(), f1k18a_00_at225()}, f1k18a_00_stage180(), f1k18a_00_from225())

def f1k18a_00_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18a_plant(), f1k18a_00_at135()}) == B.Live{f1k18a_plant(), f1k18a_00_at180()} : B.Live}:
  {==}

def f1k18a_00_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n))))), B.Live{f1k18a_plant(), f1k18a_00_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))), B.Live{f1k18a_plant(), f1k18a_00_at135()}, B.Live{f1k18a_plant(), f1k18a_00_at180()}, f1k18a_00_stage135(), f1k18a_00_from180())

def f1k18a_00_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18a_plant(), f1k18a_00_at90()}) == B.Live{f1k18a_plant(), f1k18a_00_at135()} : B.Live}:
  {==}

def f1k18a_00_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))), B.Live{f1k18a_plant(), f1k18a_00_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n))))), B.Live{f1k18a_plant(), f1k18a_00_at90()}, B.Live{f1k18a_plant(), f1k18a_00_at135()}, f1k18a_00_stage90(), f1k18a_00_from135())

def f1k18a_00_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18a_plant(), f1k18a_00_at45()}) == B.Live{f1k18a_plant(), f1k18a_00_at90()} : B.Live}:
  {==}

def f1k18a_00_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n))))))), B.Live{f1k18a_plant(), f1k18a_00_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))), B.Live{f1k18a_plant(), f1k18a_00_at45()}, B.Live{f1k18a_plant(), f1k18a_00_at90()}, f1k18a_00_stage45(), f1k18a_00_from90())

def f1k18a_00_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18a_plant(), f1k18a_00_at0()}) == B.Live{f1k18a_plant(), f1k18a_00_at45()} : B.Live}:
  {==}

def f1k18a_00_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))))), B.Live{f1k18a_plant(), f1k18a_00_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n))))))), B.Live{f1k18a_plant(), f1k18a_00_at0()}, B.Live{f1k18a_plant(), f1k18a_00_at45()}, f1k18a_00_stage0(), f1k18a_00_from45())

def f1k18a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k18a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k18a_plant(), f1k18a_00_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f1k18a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k18a_plant(), f1k18a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f1k18a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k18a_plant(), f1k18a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f1k18a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k18a_00_sure:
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
  for +h5: {Open.half(Open.rot(e5)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))))), Canon.fresh(f1k18a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k18a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h5):
  Sure.open_sure(f1k18a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))))), B.Live{f1k18a_plant(), f1k18a_00_at0()}, f1k18a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k18a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h5), f1k18a_00_from0())

def f2k18a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k18a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k18a_plant(), f1k18a_00_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f2k18a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k18a_plant()), f2k18a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f2k18a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k18a_plant()), f2k18a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f2k18a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k18a_00_sure:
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
  for +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))))), Canon.fresh(f2k18a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k18a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h5):
  Sure.turned_sure(f2k18a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))))), B.Live{f1k18a_plant(), f1k18a_00_at0()}, f2k18a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k18a_flat(), f2k18a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h5), f1k18a_00_from0())

# ==== f1k18b: F1 K18 11 B End-GateUnder-Inert-GateOver-Link-Hub ====

def f1k18b_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, B.bool_at(o, 2n), True{}, B.bool_at(o, 4n), True{}, B.bool_at(o, 6n), True{}, True{}, True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f1k18b_plant() -> B.Plant:
  B.Plant{[B.Gate{B.Over{}, None{}, B.Four{Some{1n}, Some{10n}, Some{6n}, Some{2n}}}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{4n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{9n}, Some{12n}, Some{3n}, Some{8n}}}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Hub{[B.Way{0n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{7n, Game.South{}}, B.Way{11n, Game.North{}}]}, B.Span{True{}, True{}, Some{B.Way{8n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{2n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.North{}}, B.Way{13n, Game.South{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{3n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Track{43003360, False{}, Game.South{}, Some{0n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{6n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 15n, M.Coal{}, Rate.Rate{11n, 59n}}]}

def f1k18b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Overflow{}, 3n, 1n, e0), Open.tile(B.Smelter{}, 4n, 0n, e1), Open.tile(B.Node{}, 3n, 0n, e2), Open.tile(B.Smelter{}, 6n, 0n, e3), Open.tile(B.Underflow{}, 8n, 1n, e4), Open.tile(B.Smelter{}, 0n, 0n, e5), Open.tile(B.Router{}, 2n, 1n, e6), Open.phase(2n, 0n, Some{Game.Link{8n, 0n}}, e7), Open.phase(8n, 0n, None{}, e8), Open.tile(B.Smelter{}, 9n, 0n, e9)]}, [P.Inlet{3n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 1n, Game.North{}}, P.Outlet{2n, 0n, Game.South{}}], [Game.Link{3n, 0n}]}

def f1k18b_start(+c0: B.Cell, +c4: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, c4, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [1n, 3n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f1k18b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k18b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k18b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k18b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k18b_plant(), f1k18b_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e4))))} : B.Live}:
  {==}

def f2k18b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Overflow{}, 1n, 7n, e0), Open.tile(B.Smelter{}, 0n, 5n, e1), Open.tile(B.Node{}, 0n, 7n, e2), Open.tile(B.Smelter{}, 0n, 3n, e3), Open.tile(B.Underflow{}, 1n, 2n, e4), Open.tile(B.Smelter{}, 0n, 9n, e5), Open.tile(B.Router{}, 1n, 8n, e6), Open.phase(0n, 8n, Some{Game.Link{0n, 2n}}, e7), Open.phase(0n, 2n, None{}, e8), Open.tile(B.Smelter{}, 0n, 0n, e9)]}, [P.Inlet{1n, 7n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 8n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 2n, Game.East{}}, P.Outlet{0n, 8n, Game.West{}}], [Game.Link{0n, 7n}]}

def f2k18b_start(+c0: B.Cell, +c4: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, c4, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [1n, 3n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f2k18b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k18b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k18b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k18b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k18b_plant()), f2k18b_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e4))))} : B.Live}:
  {==}

def f1k18b_flat() -> M.Yes(Turn.flat_plant(f1k18b_plant())):
  {==}

# ---- f1k18b_01: a leak after 393 ticks. e0 at 3, 1 starts with True{}, e4 at 8, 1 starts with False{} ----

def f1k18b_01_at0() -> B.State:
  f1k18b_start(Open.turned(True{}), Open.turned(False{}))

def f1k18b_01_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 4n, 0n, 16, 0n}, B.Still{}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 3n, 2n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 3n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 75n], 5n, True{}, False{}}

def f1k18b_01_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 7n, 0n, 21, 1n}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{4n, 3n, 0n, 38, 0n}, B.Held{Some{M.Coal{}}, 11n, False{}, 3n, 2n, 3n, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{2n, 2n, 0n, 20, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 413390688}, 413390688, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 90n], 10n, True{}, False{}}

def f1k18b_01_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{5n, 10n, 0n, 26, 1n}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 2n, 0n, 5, 2n}, B.Held{None{}, 0n, False{}, 0n, 3n, 3n, 3n}, B.Stock{0n, 1n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{3n, 2n, 0n, 1, 1n}, B.Belt{M.Two{M.Sand{}, 408397728, M.Sand{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Coal{}, 365394368, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 488552672, M.Silicon{}, 263066736}, 263066736, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 105n], 15n, True{}, False{}}

def f1k18b_01_at180() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 10n, 0n, 31, 1n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{7n, 3n, 0n, 10, 2n}, B.Held{Some{M.Coal{}}, 11n, False{}, 6n, 2n, 3n, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{4n, 2n, 1n, 6, 1n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.One{M.Silicon{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [60n, 120n], 0n, True{}, False{}}

def f1k18b_01_at225() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{8n, 10n, 0n, 36, 1n}, B.Still{}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{9n, 4n, 0n, 15, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 3n, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{4n, 3n, 0n, 11, 1n}, B.Belt{M.Three{M.Sand{}, 494404448, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 451401088, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 281857216, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [75n, 195n], 5n, True{}, False{}}

def f1k18b_01_at270() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{9n, 9n, 1n, 1, 1n}, B.Still{}, B.Smelt{6n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{10n, 4n, 0n, 20, 2n}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 3n, 1n, 3n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{4n, 4n, 1n, 16, 1n}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Coal{}, 365125920, M.Coal{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Silicon{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [150n, 210n], 10n, True{}, False{}}

def f1k18b_01_at315() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{9n, 10n, 0n, 6, 1n}, B.Still{}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{10n, 5n, 0n, 25, 2n}, B.Held{Some{M.Coal{}}, 11n, False{}, 3n, 3n, 3n, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 2n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{8n, 4n, 0n, 21, 1n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 172013440}, 172013440, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Silicon{}, 450971680, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [105n, 165n], 15n, True{}, False{}}

def f1k18b_01_at360() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 11, 1n}, B.Still{}, B.Smelt{9n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 7n, 0n, 30, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 3n, 3n}, B.Stock{0n, 1n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{10n, 5n, 1n, 26, 1n}, B.Belt{M.Two{M.Sand{}, 344026880, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Silicon{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [60n, 240n], 0n, True{}, False{}}

def f1k18b_01_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 33n, B.Live{f1k18b_plant(), f1k18b_01_at360()}))):
  {==}

def f1k18b_01_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18b_plant(), f1k18b_01_at315()}) == B.Live{f1k18b_plant(), f1k18b_01_at360()} : B.Live}:
  {==}

def f1k18b_01_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 33n), B.Live{f1k18b_plant(), f1k18b_01_at315()}))):
  Open.onward(45n, 33n, B.Live{f1k18b_plant(), f1k18b_01_at315()}, B.Live{f1k18b_plant(), f1k18b_01_at360()}, f1k18b_01_stage315(), f1k18b_01_from360())

def f1k18b_01_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18b_plant(), f1k18b_01_at270()}) == B.Live{f1k18b_plant(), f1k18b_01_at315()} : B.Live}:
  {==}

def f1k18b_01_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 33n)), B.Live{f1k18b_plant(), f1k18b_01_at270()}))):
  Open.onward(45n, Nat.add(45n, 33n), B.Live{f1k18b_plant(), f1k18b_01_at270()}, B.Live{f1k18b_plant(), f1k18b_01_at315()}, f1k18b_01_stage270(), f1k18b_01_from315())

def f1k18b_01_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18b_plant(), f1k18b_01_at225()}) == B.Live{f1k18b_plant(), f1k18b_01_at270()} : B.Live}:
  {==}

def f1k18b_01_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))), B.Live{f1k18b_plant(), f1k18b_01_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 33n)), B.Live{f1k18b_plant(), f1k18b_01_at225()}, B.Live{f1k18b_plant(), f1k18b_01_at270()}, f1k18b_01_stage225(), f1k18b_01_from270())

def f1k18b_01_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18b_plant(), f1k18b_01_at180()}) == B.Live{f1k18b_plant(), f1k18b_01_at225()} : B.Live}:
  {==}

def f1k18b_01_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n)))), B.Live{f1k18b_plant(), f1k18b_01_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))), B.Live{f1k18b_plant(), f1k18b_01_at180()}, B.Live{f1k18b_plant(), f1k18b_01_at225()}, f1k18b_01_stage180(), f1k18b_01_from225())

def f1k18b_01_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18b_plant(), f1k18b_01_at135()}) == B.Live{f1k18b_plant(), f1k18b_01_at180()} : B.Live}:
  {==}

def f1k18b_01_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))))), B.Live{f1k18b_plant(), f1k18b_01_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n)))), B.Live{f1k18b_plant(), f1k18b_01_at135()}, B.Live{f1k18b_plant(), f1k18b_01_at180()}, f1k18b_01_stage135(), f1k18b_01_from180())

def f1k18b_01_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18b_plant(), f1k18b_01_at90()}) == B.Live{f1k18b_plant(), f1k18b_01_at135()} : B.Live}:
  {==}

def f1k18b_01_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n)))))), B.Live{f1k18b_plant(), f1k18b_01_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))))), B.Live{f1k18b_plant(), f1k18b_01_at90()}, B.Live{f1k18b_plant(), f1k18b_01_at135()}, f1k18b_01_stage90(), f1k18b_01_from135())

def f1k18b_01_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18b_plant(), f1k18b_01_at45()}) == B.Live{f1k18b_plant(), f1k18b_01_at90()} : B.Live}:
  {==}

def f1k18b_01_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))))))), B.Live{f1k18b_plant(), f1k18b_01_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n)))))), B.Live{f1k18b_plant(), f1k18b_01_at45()}, B.Live{f1k18b_plant(), f1k18b_01_at90()}, f1k18b_01_stage45(), f1k18b_01_from90())

def f1k18b_01_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18b_plant(), f1k18b_01_at0()}) == B.Live{f1k18b_plant(), f1k18b_01_at45()} : B.Live}:
  {==}

def f1k18b_01_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n)))))))), B.Live{f1k18b_plant(), f1k18b_01_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))))))), B.Live{f1k18b_plant(), f1k18b_01_at0()}, B.Live{f1k18b_plant(), f1k18b_01_at45()}, f1k18b_01_stage0(), f1k18b_01_from45())

def f1k18b_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k18b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k18b_plant(), f1k18b_01_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f1k18b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k18b_plant(), f1k18b_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f1k18b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k18b_plant(), f1k18b_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f1k18b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k18b_01_sure:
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
  for +h4: {Open.half(Open.rot(e4)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n)))))))), Canon.fresh(f1k18b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18b_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k18b_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h4):
  Sure.open_sure(f1k18b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n)))))))), B.Live{f1k18b_plant(), f1k18b_01_at0()}, f1k18b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k18b_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h4), f1k18b_01_from0())

def f2k18b_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k18b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k18b_plant(), f1k18b_01_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f2k18b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k18b_plant()), f2k18b_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f2k18b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k18b_plant()), f2k18b_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f2k18b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k18b_01_sure:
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
  for +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n)))))))), Canon.fresh(f2k18b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18b_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k18b_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h4):
  Sure.turned_sure(f2k18b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n)))))))), B.Live{f1k18b_plant(), f1k18b_01_at0()}, f2k18b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k18b_flat(), f2k18b_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h4), f1k18b_01_from0())

# ---- f1k18a_10: a leak after 395 ticks. e1 at 8, 1 starts with True{}, e5 at 3, 1 starts with False{} ----

def f1k18a_10_at0() -> B.State:
  f1k18a_start(Open.turned(True{}), Open.turned(False{}))

def f1k18a_10_at45() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Smelt{1n, 4n, 0n, 13, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 4n, 3n, 1n, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f1k18a_10_at90() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{5n, 3n, 0n, 33, 0n}, B.Smelt{3n, 7n, 0n, 18, 2n}, B.Smelt{2n, 2n, 0n, 15, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 3n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 451401088, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 338228704}, 338228704, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 90n], 10n, True{}, False{}}

def f1k18a_10_at135() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 2n, 0n, 0, 1n}, B.Smelt{5n, 10n, 0n, 23, 2n}, B.Smelt{3n, 1n, 0n, 0, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 1n, 2n, 3n}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Coal{}, 365125920, M.Coal{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Silicon{}, 169114336}, 169114336, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [105n, 105n], 15n, True{}, False{}}

def f1k18a_10_at180() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{8n, 3n, 0n, 5, 1n}, B.Smelt{6n, 10n, 0n, 28, 2n}, B.Smelt{6n, 3n, 0n, 21, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 1n, 1n, 1n, 3n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 344026880, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 450971680, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [60n, 120n], 0n, True{}, False{}}

def f1k18a_10_at225() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{9n, 3n, 0n, 10, 1n}, B.Smelt{8n, 10n, 0n, 33, 2n}, B.Smelt{7n, 3n, 0n, 16, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 2n, 0n, 36, 0n}, B.Stock{0n, 1n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 3n, 3n, 3n}, B.Belt{M.Three{M.Sand{}, 494136000, M.Sand{}, 279387648, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Silicon{}, 300647712, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [135n, 195n], 5n, True{}, False{}}

def f1k18a_10_at270() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{10n, 4n, 0n, 15, 2n}, B.Smelt{9n, 10n, 0n, 38, 2n}, B.Smelt{7n, 4n, 0n, 21, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 1n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 7n, 3n, 1n, 3n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 413390688, M.Silicon{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [150n, 210n], 10n, True{}, False{}}

def f1k18a_10_at315() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 6n, 0n, 20, 1n}, B.Smelt{9n, 8n, 1n, 3, 2n}, B.Smelt{10n, 5n, 0n, 26, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 0n, 0n, 0, 1n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 1n, 1n, 3n, 3n}, B.Belt{M.Three{M.Sand{}, 516040320, M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Silicon{}, 338228704, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [105n, 225n], 15n, True{}, False{}}

def f1k18a_10_at360() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 7n, 0n, 25, 2n}, B.Smelt{10n, 9n, 1n, 8, 2n}, B.Smelt{10n, 6n, 0n, 31, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{9n, 0n, 0n, 0, 1n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 1n, 2n, 3n}, B.Belt{M.Three{M.Sand{}, 516040320, M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 365125920, M.Coal{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Silicon{}, 179851728}, 179851728, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [60n, 240n], 0n, True{}, False{}}

def f1k18a_10_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 35n, B.Live{f1k18a_plant(), f1k18a_10_at360()}))):
  {==}

def f1k18a_10_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18a_plant(), f1k18a_10_at315()}) == B.Live{f1k18a_plant(), f1k18a_10_at360()} : B.Live}:
  {==}

def f1k18a_10_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 35n), B.Live{f1k18a_plant(), f1k18a_10_at315()}))):
  Open.onward(45n, 35n, B.Live{f1k18a_plant(), f1k18a_10_at315()}, B.Live{f1k18a_plant(), f1k18a_10_at360()}, f1k18a_10_stage315(), f1k18a_10_from360())

def f1k18a_10_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18a_plant(), f1k18a_10_at270()}) == B.Live{f1k18a_plant(), f1k18a_10_at315()} : B.Live}:
  {==}

def f1k18a_10_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 35n)), B.Live{f1k18a_plant(), f1k18a_10_at270()}))):
  Open.onward(45n, Nat.add(45n, 35n), B.Live{f1k18a_plant(), f1k18a_10_at270()}, B.Live{f1k18a_plant(), f1k18a_10_at315()}, f1k18a_10_stage270(), f1k18a_10_from315())

def f1k18a_10_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18a_plant(), f1k18a_10_at225()}) == B.Live{f1k18a_plant(), f1k18a_10_at270()} : B.Live}:
  {==}

def f1k18a_10_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n))), B.Live{f1k18a_plant(), f1k18a_10_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 35n)), B.Live{f1k18a_plant(), f1k18a_10_at225()}, B.Live{f1k18a_plant(), f1k18a_10_at270()}, f1k18a_10_stage225(), f1k18a_10_from270())

def f1k18a_10_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18a_plant(), f1k18a_10_at180()}) == B.Live{f1k18a_plant(), f1k18a_10_at225()} : B.Live}:
  {==}

def f1k18a_10_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))), B.Live{f1k18a_plant(), f1k18a_10_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n))), B.Live{f1k18a_plant(), f1k18a_10_at180()}, B.Live{f1k18a_plant(), f1k18a_10_at225()}, f1k18a_10_stage180(), f1k18a_10_from225())

def f1k18a_10_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18a_plant(), f1k18a_10_at135()}) == B.Live{f1k18a_plant(), f1k18a_10_at180()} : B.Live}:
  {==}

def f1k18a_10_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n))))), B.Live{f1k18a_plant(), f1k18a_10_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))), B.Live{f1k18a_plant(), f1k18a_10_at135()}, B.Live{f1k18a_plant(), f1k18a_10_at180()}, f1k18a_10_stage135(), f1k18a_10_from180())

def f1k18a_10_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18a_plant(), f1k18a_10_at90()}) == B.Live{f1k18a_plant(), f1k18a_10_at135()} : B.Live}:
  {==}

def f1k18a_10_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))), B.Live{f1k18a_plant(), f1k18a_10_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n))))), B.Live{f1k18a_plant(), f1k18a_10_at90()}, B.Live{f1k18a_plant(), f1k18a_10_at135()}, f1k18a_10_stage90(), f1k18a_10_from135())

def f1k18a_10_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18a_plant(), f1k18a_10_at45()}) == B.Live{f1k18a_plant(), f1k18a_10_at90()} : B.Live}:
  {==}

def f1k18a_10_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n))))))), B.Live{f1k18a_plant(), f1k18a_10_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))), B.Live{f1k18a_plant(), f1k18a_10_at45()}, B.Live{f1k18a_plant(), f1k18a_10_at90()}, f1k18a_10_stage45(), f1k18a_10_from90())

def f1k18a_10_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18a_plant(), f1k18a_10_at0()}) == B.Live{f1k18a_plant(), f1k18a_10_at45()} : B.Live}:
  {==}

def f1k18a_10_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))))), B.Live{f1k18a_plant(), f1k18a_10_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n))))))), B.Live{f1k18a_plant(), f1k18a_10_at0()}, B.Live{f1k18a_plant(), f1k18a_10_at45()}, f1k18a_10_stage0(), f1k18a_10_from45())

def f1k18a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k18a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k18a_plant(), f1k18a_10_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f1k18a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k18a_plant(), f1k18a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f1k18a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k18a_plant(), f1k18a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f1k18a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k18a_10_sure:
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
  for +h5: {Open.half(Open.rot(e5)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))))), Canon.fresh(f1k18a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k18a_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h5):
  Sure.open_sure(f1k18a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))))), B.Live{f1k18a_plant(), f1k18a_10_at0()}, f1k18a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k18a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h5), f1k18a_10_from0())

def f2k18a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k18a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k18a_plant(), f1k18a_10_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f2k18a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k18a_plant()), f2k18a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f2k18a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k18a_plant()), f2k18a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f2k18a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k18a_10_sure:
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
  for +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))))), Canon.fresh(f2k18a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k18a_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h5):
  Sure.turned_sure(f2k18a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 35n)))))))), B.Live{f1k18a_plant(), f1k18a_10_at0()}, f2k18a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k18a_flat(), f2k18a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h5), f1k18a_10_from0())

# ---- f1k18b_11: a leak after 393 ticks. e0 at 3, 1 starts with True{}, e4 at 8, 1 starts with True{} ----

def f1k18b_11_at0() -> B.State:
  f1k18b_start(Open.turned(True{}), Open.turned(True{}))

def f1k18b_11_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 4n, 0n, 16, 0n}, B.Still{}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 3n, 2n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 3n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 75n], 5n, True{}, False{}}

def f1k18b_11_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 7n, 0n, 21, 1n}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{4n, 3n, 0n, 38, 0n}, B.Held{Some{M.Coal{}}, 11n, False{}, 3n, 2n, 3n, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{2n, 2n, 0n, 20, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 413390688}, 413390688, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 90n], 10n, True{}, False{}}

def f1k18b_11_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{5n, 10n, 0n, 26, 1n}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 2n, 0n, 5, 2n}, B.Held{None{}, 0n, False{}, 0n, 3n, 3n, 3n}, B.Stock{0n, 1n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{3n, 2n, 0n, 1, 1n}, B.Belt{M.Two{M.Sand{}, 408397728, M.Sand{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Coal{}, 365394368, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 488552672, M.Silicon{}, 263066736}, 263066736, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 105n], 15n, True{}, False{}}

def f1k18b_11_at180() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 10n, 0n, 31, 1n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{7n, 3n, 0n, 10, 2n}, B.Held{Some{M.Coal{}}, 11n, False{}, 6n, 2n, 3n, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{4n, 2n, 1n, 6, 1n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.One{M.Silicon{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [60n, 120n], 0n, True{}, False{}}

def f1k18b_11_at225() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{8n, 10n, 0n, 36, 1n}, B.Still{}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{9n, 4n, 0n, 15, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 3n, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{4n, 3n, 0n, 11, 1n}, B.Belt{M.Three{M.Sand{}, 494404448, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 451401088, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 281857216, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [75n, 195n], 5n, True{}, False{}}

def f1k18b_11_at270() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{9n, 9n, 1n, 1, 1n}, B.Still{}, B.Smelt{6n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{10n, 4n, 0n, 20, 2n}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 3n, 1n, 3n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{4n, 4n, 1n, 16, 1n}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Coal{}, 365125920, M.Coal{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Silicon{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [150n, 210n], 10n, True{}, False{}}

def f1k18b_11_at315() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{9n, 10n, 0n, 6, 1n}, B.Still{}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{10n, 5n, 0n, 25, 2n}, B.Held{Some{M.Coal{}}, 11n, False{}, 3n, 3n, 3n, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 2n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{8n, 4n, 0n, 21, 1n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 172013440}, 172013440, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Silicon{}, 450971680, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [105n, 165n], 15n, True{}, False{}}

def f1k18b_11_at360() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 11, 1n}, B.Still{}, B.Smelt{9n, 1n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 7n, 0n, 30, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 3n, 3n}, B.Stock{0n, 1n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{10n, 5n, 1n, 26, 1n}, B.Belt{M.Two{M.Sand{}, 344026880, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Silicon{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [60n, 240n], 0n, True{}, False{}}

def f1k18b_11_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 33n, B.Live{f1k18b_plant(), f1k18b_11_at360()}))):
  {==}

def f1k18b_11_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18b_plant(), f1k18b_11_at315()}) == B.Live{f1k18b_plant(), f1k18b_11_at360()} : B.Live}:
  {==}

def f1k18b_11_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 33n), B.Live{f1k18b_plant(), f1k18b_11_at315()}))):
  Open.onward(45n, 33n, B.Live{f1k18b_plant(), f1k18b_11_at315()}, B.Live{f1k18b_plant(), f1k18b_11_at360()}, f1k18b_11_stage315(), f1k18b_11_from360())

def f1k18b_11_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18b_plant(), f1k18b_11_at270()}) == B.Live{f1k18b_plant(), f1k18b_11_at315()} : B.Live}:
  {==}

def f1k18b_11_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 33n)), B.Live{f1k18b_plant(), f1k18b_11_at270()}))):
  Open.onward(45n, Nat.add(45n, 33n), B.Live{f1k18b_plant(), f1k18b_11_at270()}, B.Live{f1k18b_plant(), f1k18b_11_at315()}, f1k18b_11_stage270(), f1k18b_11_from315())

def f1k18b_11_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18b_plant(), f1k18b_11_at225()}) == B.Live{f1k18b_plant(), f1k18b_11_at270()} : B.Live}:
  {==}

def f1k18b_11_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))), B.Live{f1k18b_plant(), f1k18b_11_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 33n)), B.Live{f1k18b_plant(), f1k18b_11_at225()}, B.Live{f1k18b_plant(), f1k18b_11_at270()}, f1k18b_11_stage225(), f1k18b_11_from270())

def f1k18b_11_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18b_plant(), f1k18b_11_at180()}) == B.Live{f1k18b_plant(), f1k18b_11_at225()} : B.Live}:
  {==}

def f1k18b_11_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n)))), B.Live{f1k18b_plant(), f1k18b_11_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))), B.Live{f1k18b_plant(), f1k18b_11_at180()}, B.Live{f1k18b_plant(), f1k18b_11_at225()}, f1k18b_11_stage180(), f1k18b_11_from225())

def f1k18b_11_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18b_plant(), f1k18b_11_at135()}) == B.Live{f1k18b_plant(), f1k18b_11_at180()} : B.Live}:
  {==}

def f1k18b_11_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))))), B.Live{f1k18b_plant(), f1k18b_11_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n)))), B.Live{f1k18b_plant(), f1k18b_11_at135()}, B.Live{f1k18b_plant(), f1k18b_11_at180()}, f1k18b_11_stage135(), f1k18b_11_from180())

def f1k18b_11_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18b_plant(), f1k18b_11_at90()}) == B.Live{f1k18b_plant(), f1k18b_11_at135()} : B.Live}:
  {==}

def f1k18b_11_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n)))))), B.Live{f1k18b_plant(), f1k18b_11_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))))), B.Live{f1k18b_plant(), f1k18b_11_at90()}, B.Live{f1k18b_plant(), f1k18b_11_at135()}, f1k18b_11_stage90(), f1k18b_11_from135())

def f1k18b_11_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18b_plant(), f1k18b_11_at45()}) == B.Live{f1k18b_plant(), f1k18b_11_at90()} : B.Live}:
  {==}

def f1k18b_11_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))))))), B.Live{f1k18b_plant(), f1k18b_11_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n)))))), B.Live{f1k18b_plant(), f1k18b_11_at45()}, B.Live{f1k18b_plant(), f1k18b_11_at90()}, f1k18b_11_stage45(), f1k18b_11_from90())

def f1k18b_11_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k18b_plant(), f1k18b_11_at0()}) == B.Live{f1k18b_plant(), f1k18b_11_at45()} : B.Live}:
  {==}

def f1k18b_11_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n)))))))), B.Live{f1k18b_plant(), f1k18b_11_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))))))), B.Live{f1k18b_plant(), f1k18b_11_at0()}, B.Live{f1k18b_plant(), f1k18b_11_at45()}, f1k18b_11_stage0(), f1k18b_11_from45())

def f1k18b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k18b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k18b_plant(), f1k18b_11_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f1k18b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k18b_plant(), f1k18b_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f1k18b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k18b_plant(), f1k18b_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f1k18b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k18b_11_sure:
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
  for +h4: {Open.half(Open.rot(e4)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n)))))))), Canon.fresh(f1k18b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18b_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k18b_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h4):
  Sure.open_sure(f1k18b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n)))))))), B.Live{f1k18b_plant(), f1k18b_11_at0()}, f1k18b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k18b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h4), f1k18b_11_from0())

def f2k18b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k18b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k18b_plant(), f1k18b_11_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f2k18b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k18b_plant()), f2k18b_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f2k18b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k18b_plant()), f2k18b_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f2k18b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k18b_11_sure:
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
  for +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n)))))))), Canon.fresh(f2k18b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18b_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k18b_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h4):
  Sure.turned_sure(f2k18b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k18b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n)))))))), B.Live{f1k18b_plant(), f1k18b_11_at0()}, f2k18b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k18b_flat(), f2k18b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h4), f1k18b_11_from0())

# ==== f1k19a: F1 K19 11 B End-GateUnder-Inert-GateUnder-Link-Hub ====

def f1k19a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, True{}, B.bool_at(o, 4n), True{}, True{}, True{}, B.bool_at(o, 8n), B.bool_at(o, 9n), B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f1k19a_plant() -> B.Plant:
  B.Plant{[B.Hub{[B.Way{5n, Game.South{}}, B.Way{6n, Game.West{}}, B.Way{9n, Game.East{}}, B.Way{11n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{1n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.North{}}]}, B.Fixed{}, B.Span{True{}, True{}, Some{B.Way{3n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{0n, Game.North{}}, B.Way{4n, Game.East{}}, B.Way{6n, Game.West{}}, B.Way{13n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{5n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{1n}, Some{12n}, Some{7n}, Some{3n}}}, B.Gate{B.Under{}, None{}, B.Four{Some{2n}, Some{10n}, Some{0n}, Some{4n}}}, B.Track{43003360, False{}, Game.South{}, Some{9n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{0n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 15n, M.Coal{}, Rate.Rate{11n, 59n}}]}

def f1k19a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 2n, 1n, e0), Open.tile(B.Smelter{}, 9n, 0n, e1), Open.tile(B.Smelter{}, 4n, 0n, e2), Open.phase(8n, 0n, None{}, e3), Open.tile(B.Node{}, 3n, 0n, e4), Open.phase(2n, 0n, Some{Game.Link{8n, 0n}}, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Smelter{}, 6n, 0n, e7), Open.tile(B.Underflow{}, 8n, 1n, e8), Open.tile(B.Underflow{}, 3n, 1n, e9)]}, [P.Inlet{3n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 1n, Game.North{}}, P.Outlet{2n, 0n, Game.South{}}], [Game.Link{3n, 0n}]}

def f1k19a_start(+c8: B.Cell, +c9: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c8, c9, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f1k19a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k19a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k19a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k19a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k19a_plant(), f1k19a_start(Blank.e_Cell(B.flips_of(Open.rot(e8))), Blank.e_Cell(B.flips_of(Open.rot(e9))))} : B.Live}:
  {==}

def f2k19a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 1n, 8n, e0), Open.tile(B.Smelter{}, 0n, 0n, e1), Open.tile(B.Smelter{}, 0n, 5n, e2), Open.phase(0n, 2n, None{}, e3), Open.tile(B.Node{}, 0n, 7n, e4), Open.phase(0n, 8n, Some{Game.Link{0n, 2n}}, e5), Open.tile(B.Smelter{}, 0n, 9n, e6), Open.tile(B.Smelter{}, 0n, 3n, e7), Open.tile(B.Underflow{}, 1n, 2n, e8), Open.tile(B.Underflow{}, 1n, 7n, e9)]}, [P.Inlet{1n, 7n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 8n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 2n, Game.East{}}, P.Outlet{0n, 8n, Game.West{}}], [Game.Link{0n, 7n}]}

def f2k19a_start(+c8: B.Cell, +c9: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c8, c9, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f2k19a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k19a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k19a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k19a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k19a_plant()), f2k19a_start(BlankN.e_Cell(B.flips_of(Open.rot(e8))), BlankN.e_Cell(B.flips_of(Open.rot(e9))))} : B.Live}:
  {==}

def f1k19a_flat() -> M.Yes(Turn.flat_plant(f1k19a_plant())):
  {==}

# ---- f1k19a_00: a leak after 407 ticks. e8 at 8, 1 starts with False{}, e9 at 3, 1 starts with False{} ----

def f1k19a_00_at0() -> B.State:
  f1k19a_start(Open.turned(False{}), Open.turned(False{}))

def f1k19a_00_at45() -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{1n, 4n, 0n, 9, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f1k19a_00_at90() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 11n, False{}, 4n, 1n, 2n, 1n}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Smelt{2n, 9n, 0n, 14, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 244276256}, 244276256, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [30n, 90n], 10n, True{}, False{}}

def f1k19a_00_at135() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 1n, 1n, 1n}, B.Smelt{6n, 2n, 0n, 21, 0n}, B.Smelt{4n, 10n, 0n, 19, 3n}, B.Stock{0n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Smelt{5n, 1n, 0n, 0, 1n}, B.Smelt{1n, 2n, 0n, 2, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 365125920, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 338228704}, 338228704, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [45n, 165n], 15n, True{}, False{}}

def f1k19a_00_at180() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 11n, False{}, 6n, 2n, 2n, 1n}, B.Smelt{7n, 1n, 0n, 0, 2n}, B.Smelt{5n, 10n, 0n, 24, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{7n, 2n, 0n, 3, 2n}, B.Smelt{0n, 1n, 1n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Silicon{}, 507343168, M.Silicon{}, 281857216, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [120n, 180n], 0n, True{}, False{}}

def f1k19a_00_at225() -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 1n}, B.Smelt{8n, 2n, 1n, 1, 2n}, B.Smelt{7n, 10n, 0n, 29, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{9n, 3n, 0n, 8, 2n}, B.Smelt{1n, 1n, 0n, 0, 3n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Sand{}, 451401088, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 408397728, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Silicon{}, 357019200, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [195n, 255n], 5n, True{}, False{}}

def f1k19a_00_at270() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 11n, False{}, 6n, 1n, 2n, 1n}, B.Smelt{8n, 3n, 1n, 6, 2n}, B.Smelt{8n, 10n, 0n, 34, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{10n, 3n, 0n, 13, 1n}, B.Smelt{2n, 1n, 0n, 0, 3n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 450971680, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [210n, 263n], 10n, True{}, False{}}

def f1k19a_00_at315() -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 1n}, B.Smelt{9n, 4n, 0n, 11, 2n}, B.Smelt{10n, 10n, 0n, 39, 3n}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 4n, 0n, 18, 2n}, B.Smelt{4n, 1n, 0n, 0, 3n}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 263066736, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [225n, 285n], 15n, True{}, False{}}

def f1k19a_00_at360() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 11n, False{}, 3n, 1n, 1n, 1n}, B.Smelt{10n, 5n, 0n, 16, 2n}, B.Smelt{9n, 9n, 0n, 4, 3n}, B.Stock{0n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{10n, 5n, 0n, 23, 1n}, B.Smelt{8n, 1n, 0n, 0, 3n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [240n, 232n], 0n, True{}, False{}}

def f1k19a_00_at405() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 11n, False{}, 5n, 2n, 1n, 1n}, B.Smelt{10n, 6n, 1n, 21, 2n}, B.Smelt{9n, 9n, 0n, 9, 3n}, B.Stock{0n, 1n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Smelt{10n, 7n, 0n, 28, 2n}, B.Smelt{10n, 1n, 0n, 0, 3n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Coal{}, 507343168, M.Silicon{}, 281857216, M.Coal{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [195n, 238n], 5n, True{}, False{}}

def f1k19a_00_from405() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 2n, B.Live{f1k19a_plant(), f1k19a_00_at405()}))):
  {==}

def f1k19a_00_stage360() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19a_plant(), f1k19a_00_at360()}) == B.Live{f1k19a_plant(), f1k19a_00_at405()} : B.Live}:
  {==}

def f1k19a_00_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 2n), B.Live{f1k19a_plant(), f1k19a_00_at360()}))):
  Open.onward(45n, 2n, B.Live{f1k19a_plant(), f1k19a_00_at360()}, B.Live{f1k19a_plant(), f1k19a_00_at405()}, f1k19a_00_stage360(), f1k19a_00_from405())

def f1k19a_00_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19a_plant(), f1k19a_00_at315()}) == B.Live{f1k19a_plant(), f1k19a_00_at360()} : B.Live}:
  {==}

def f1k19a_00_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 2n)), B.Live{f1k19a_plant(), f1k19a_00_at315()}))):
  Open.onward(45n, Nat.add(45n, 2n), B.Live{f1k19a_plant(), f1k19a_00_at315()}, B.Live{f1k19a_plant(), f1k19a_00_at360()}, f1k19a_00_stage315(), f1k19a_00_from360())

def f1k19a_00_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19a_plant(), f1k19a_00_at270()}) == B.Live{f1k19a_plant(), f1k19a_00_at315()} : B.Live}:
  {==}

def f1k19a_00_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))), B.Live{f1k19a_plant(), f1k19a_00_at270()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 2n)), B.Live{f1k19a_plant(), f1k19a_00_at270()}, B.Live{f1k19a_plant(), f1k19a_00_at315()}, f1k19a_00_stage270(), f1k19a_00_from315())

def f1k19a_00_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19a_plant(), f1k19a_00_at225()}) == B.Live{f1k19a_plant(), f1k19a_00_at270()} : B.Live}:
  {==}

def f1k19a_00_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n)))), B.Live{f1k19a_plant(), f1k19a_00_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))), B.Live{f1k19a_plant(), f1k19a_00_at225()}, B.Live{f1k19a_plant(), f1k19a_00_at270()}, f1k19a_00_stage225(), f1k19a_00_from270())

def f1k19a_00_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19a_plant(), f1k19a_00_at180()}) == B.Live{f1k19a_plant(), f1k19a_00_at225()} : B.Live}:
  {==}

def f1k19a_00_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))), B.Live{f1k19a_plant(), f1k19a_00_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n)))), B.Live{f1k19a_plant(), f1k19a_00_at180()}, B.Live{f1k19a_plant(), f1k19a_00_at225()}, f1k19a_00_stage180(), f1k19a_00_from225())

def f1k19a_00_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19a_plant(), f1k19a_00_at135()}) == B.Live{f1k19a_plant(), f1k19a_00_at180()} : B.Live}:
  {==}

def f1k19a_00_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n)))))), B.Live{f1k19a_plant(), f1k19a_00_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))), B.Live{f1k19a_plant(), f1k19a_00_at135()}, B.Live{f1k19a_plant(), f1k19a_00_at180()}, f1k19a_00_stage135(), f1k19a_00_from180())

def f1k19a_00_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19a_plant(), f1k19a_00_at90()}) == B.Live{f1k19a_plant(), f1k19a_00_at135()} : B.Live}:
  {==}

def f1k19a_00_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))), B.Live{f1k19a_plant(), f1k19a_00_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n)))))), B.Live{f1k19a_plant(), f1k19a_00_at90()}, B.Live{f1k19a_plant(), f1k19a_00_at135()}, f1k19a_00_stage90(), f1k19a_00_from135())

def f1k19a_00_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19a_plant(), f1k19a_00_at45()}) == B.Live{f1k19a_plant(), f1k19a_00_at90()} : B.Live}:
  {==}

def f1k19a_00_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n)))))))), B.Live{f1k19a_plant(), f1k19a_00_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))), B.Live{f1k19a_plant(), f1k19a_00_at45()}, B.Live{f1k19a_plant(), f1k19a_00_at90()}, f1k19a_00_stage45(), f1k19a_00_from90())

def f1k19a_00_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19a_plant(), f1k19a_00_at0()}) == B.Live{f1k19a_plant(), f1k19a_00_at45()} : B.Live}:
  {==}

def f1k19a_00_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))))), B.Live{f1k19a_plant(), f1k19a_00_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n)))))))), B.Live{f1k19a_plant(), f1k19a_00_at0()}, B.Live{f1k19a_plant(), f1k19a_00_at45()}, f1k19a_00_stage0(), f1k19a_00_from45())

def f1k19a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}, +h9: {Open.half(Open.rot(e9)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k19a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k19a_plant(), f1k19a_00_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f1k19a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k19a_plant(), f1k19a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e9), False{}, h9) : {Blank.e_Live(Canon.fresh(f1k19a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k19a_plant(), f1k19a_start(Blank.e_Cell(B.flips_of(Open.rot(e8))), _)} : B.Live}
  f1k19a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k19a_00_sure:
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
  for +h9: {Open.half(Open.rot(e9)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))))), Canon.fresh(f1k19a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k19a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8, h9):
  Sure.open_sure(f1k19a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))))), B.Live{f1k19a_plant(), f1k19a_00_at0()}, f1k19a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k19a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8, h9), f1k19a_00_from0())

def f2k19a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}, +h9: {OpenT.half(Open.rot(e9)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k19a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k19a_plant(), f1k19a_00_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f2k19a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k19a_plant()), f2k19a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e9), False{}, h9) : {BlankN.e_Live(Canon.fresh(f2k19a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k19a_plant()), f2k19a_start(BlankN.e_Cell(B.flips_of(Open.rot(e8))), _)} : B.Live}
  f2k19a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k19a_00_sure:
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
  for +h9: {OpenT.half(Open.rot(e9)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))))), Canon.fresh(f2k19a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k19a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8, h9):
  Sure.turned_sure(f2k19a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))))), B.Live{f1k19a_plant(), f1k19a_00_at0()}, f2k19a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k19a_flat(), f2k19a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8, h9), f1k19a_00_from0())

# ==== f1k19b: F1 K19 11 B End-GateUnder-Inert-GateUnder-Link-Hub ====

def f1k19b_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), B.bool_at(o, 1n), True{}, True{}, True{}, B.bool_at(o, 5n), True{}, True{}, B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f1k19b_plant() -> B.Plant:
  B.Plant{[B.Fixed{}, B.Hub{[B.Way{2n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.South{}}, B.Way{11n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.East{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{6n, Game.West{}}, B.Way{8n, Game.North{}}, B.Way{9n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{10n}, Some{1n}, Some{0n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{4n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Span{True{}, True{}, Some{B.Way{4n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{0n, Game.East{}}, B.Way{1n, Game.North{}}, B.Way{2n, Game.West{}}, B.Way{13n, Game.South{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{9n}, Some{12n}, Some{6n}, Some{4n}}}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Track{43003360, False{}, Game.South{}, Some{5n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{1n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 15n, M.Coal{}, Rate.Rate{11n, 59n}}]}

def f1k19b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Node{}, 3n, 0n, e0), Open.tile(B.Router{}, 2n, 1n, e1), Open.tile(B.Smelter{}, 0n, 0n, e2), Open.tile(B.Smelter{}, 4n, 0n, e3), Open.phase(8n, 0n, None{}, e4), Open.tile(B.Underflow{}, 3n, 1n, e5), Open.tile(B.Smelter{}, 6n, 0n, e6), Open.phase(2n, 0n, Some{Game.Link{8n, 0n}}, e7), Open.tile(B.Underflow{}, 8n, 1n, e8), Open.tile(B.Smelter{}, 9n, 0n, e9)]}, [P.Inlet{3n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 1n, Game.North{}}, P.Outlet{2n, 0n, Game.South{}}], [Game.Link{3n, 0n}]}

def f1k19b_start(+c5: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[B.Still{}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c8, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f1k19b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k19b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k19b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k19b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k19b_plant(), f1k19b_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), Blank.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f2k19b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Node{}, 0n, 7n, e0), Open.tile(B.Router{}, 1n, 8n, e1), Open.tile(B.Smelter{}, 0n, 9n, e2), Open.tile(B.Smelter{}, 0n, 5n, e3), Open.phase(0n, 2n, None{}, e4), Open.tile(B.Underflow{}, 1n, 7n, e5), Open.tile(B.Smelter{}, 0n, 3n, e6), Open.phase(0n, 8n, Some{Game.Link{0n, 2n}}, e7), Open.tile(B.Underflow{}, 1n, 2n, e8), Open.tile(B.Smelter{}, 0n, 0n, e9)]}, [P.Inlet{1n, 7n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 8n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 2n, Game.East{}}, P.Outlet{0n, 8n, Game.West{}}], [Game.Link{0n, 7n}]}

def f2k19b_start(+c5: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[B.Still{}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c8, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f2k19b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k19b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k19b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k19b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k19b_plant()), f2k19b_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), BlankN.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f1k19b_flat() -> M.Yes(Turn.flat_plant(f1k19b_plant())):
  {==}

# ---- f1k19b_01: a leak after 427 ticks. e5 at 3, 1 starts with True{}, e8 at 8, 1 starts with False{} ----

def f1k19b_01_at0() -> B.State:
  f1k19b_start(Open.turned(True{}), Open.turned(False{}))

def f1k19b_01_at45() -> B.State:
  B.State{[B.Still{}, B.Held{None{}, 0n, False{}, 0n, 2n, 1n, 0n}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Smelt{1n, 5n, 0n, 15, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 75n], 5n, True{}, False{}}

def f1k19b_01_at90() -> B.State:
  B.State{[B.Still{}, B.Held{Some{M.Sand{}}, 5n, False{}, 1n, 1n, 3n, 3n}, B.Smelt{4n, 2n, 0n, 18, 0n}, B.Smelt{3n, 8n, 0n, 20, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.One{M.Silicon{}, 244276256}, 244276256, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 150n], 10n, True{}, False{}}

def f1k19b_01_at135() -> B.State:
  B.State{[B.Still{}, B.Held{None{}, 0n, False{}, 0n, 1n, 3n, 3n}, B.Smelt{5n, 2n, 0n, 2, 1n}, B.Smelt{4n, 10n, 0n, 25, 2n}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{4n, 2n, 0n, 10, 0n}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Silicon{}, 450971680, M.Silicon{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [105n, 285n], 15n, True{}, False{}}

def f1k19b_01_at180() -> B.State:
  B.State{[B.Still{}, B.Held{Some{M.Coal{}}, 11n, False{}, 2n, 1n, 1n, 3n}, B.Smelt{7n, 3n, 0n, 7, 2n}, B.Smelt{5n, 10n, 0n, 30, 2n}, B.Stock{0n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{5n, 3n, 0n, 15, 2n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Silicon{}, 432181184, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [120n, 279n], 0n, True{}, False{}}

def f1k19b_01_at225() -> B.State:
  B.State{[B.Still{}, B.Held{None{}, 0n, False{}, 0n, 3n, 3n, 3n}, B.Smelt{8n, 3n, 0n, 12, 1n}, B.Smelt{7n, 10n, 0n, 35, 2n}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{5n, 4n, 0n, 20, 2n}, B.Belt{M.Three{M.Sand{}, 494136000, M.Sand{}, 279387648, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Silicon{}, 300647712, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [135n, 300n], 5n, True{}, False{}}

def f1k19b_01_at270() -> B.State:
  B.State{[B.Still{}, B.Held{Some{M.Coal{}}, 11n, False{}, 3n, 3n, 1n, 3n}, B.Smelt{10n, 4n, 0n, 17, 2n}, B.Smelt{7n, 8n, 1n, 0, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{5n, 5n, 0n, 25, 2n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Silicon{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [150n, 290n], 10n, True{}, False{}}

def f1k19b_01_at315() -> B.State:
  B.State{[B.Still{}, B.Held{Some{M.Coal{}}, 11n, False{}, 4n, 1n, 3n, 3n}, B.Smelt{10n, 5n, 0n, 22, 1n}, B.Smelt{9n, 10n, 0n, 5, 2n}, B.Stock{0n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{6n, 5n, 0n, 30, 2n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Silicon{}, 169114336}, 169114336, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [165n, 246n], 15n, True{}, False{}}

def f1k19b_01_at360() -> B.State:
  B.State{[B.Still{}, B.Held{Some{M.Coal{}}, 11n, False{}, 6n, 1n, 3n, 3n}, B.Smelt{10n, 6n, 0n, 27, 2n}, B.Smelt{9n, 10n, 0n, 10, 2n}, B.Stock{0n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{8n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{9n, 6n, 0n, 35, 2n}, B.Belt{M.Three{M.Sand{}, 516040320, M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [120n, 249n], 0n, True{}, False{}}

def f1k19b_01_at405() -> B.State:
  B.State{[B.Still{}, B.Held{Some{M.Coal{}}, 11n, False{}, 5n, 2n, 3n, 3n}, B.Smelt{10n, 7n, 0n, 32, 1n}, B.Smelt{9n, 10n, 0n, 15, 2n}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 2n, 0n, 32, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{9n, 4n, 1n, 0, 2n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 357019200, M.Coal{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [135n, 273n], 5n, True{}, False{}}

def f1k19b_01_from405() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k19b_plant(), f1k19b_01_at405()}))):
  {==}

def f1k19b_01_stage360() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19b_plant(), f1k19b_01_at360()}) == B.Live{f1k19b_plant(), f1k19b_01_at405()} : B.Live}:
  {==}

def f1k19b_01_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k19b_plant(), f1k19b_01_at360()}))):
  Open.onward(45n, 22n, B.Live{f1k19b_plant(), f1k19b_01_at360()}, B.Live{f1k19b_plant(), f1k19b_01_at405()}, f1k19b_01_stage360(), f1k19b_01_from405())

def f1k19b_01_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19b_plant(), f1k19b_01_at315()}) == B.Live{f1k19b_plant(), f1k19b_01_at360()} : B.Live}:
  {==}

def f1k19b_01_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k19b_plant(), f1k19b_01_at315()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k19b_plant(), f1k19b_01_at315()}, B.Live{f1k19b_plant(), f1k19b_01_at360()}, f1k19b_01_stage315(), f1k19b_01_from360())

def f1k19b_01_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19b_plant(), f1k19b_01_at270()}) == B.Live{f1k19b_plant(), f1k19b_01_at315()} : B.Live}:
  {==}

def f1k19b_01_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k19b_plant(), f1k19b_01_at270()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k19b_plant(), f1k19b_01_at270()}, B.Live{f1k19b_plant(), f1k19b_01_at315()}, f1k19b_01_stage270(), f1k19b_01_from315())

def f1k19b_01_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19b_plant(), f1k19b_01_at225()}) == B.Live{f1k19b_plant(), f1k19b_01_at270()} : B.Live}:
  {==}

def f1k19b_01_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))), B.Live{f1k19b_plant(), f1k19b_01_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k19b_plant(), f1k19b_01_at225()}, B.Live{f1k19b_plant(), f1k19b_01_at270()}, f1k19b_01_stage225(), f1k19b_01_from270())

def f1k19b_01_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19b_plant(), f1k19b_01_at180()}) == B.Live{f1k19b_plant(), f1k19b_01_at225()} : B.Live}:
  {==}

def f1k19b_01_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))), B.Live{f1k19b_plant(), f1k19b_01_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))), B.Live{f1k19b_plant(), f1k19b_01_at180()}, B.Live{f1k19b_plant(), f1k19b_01_at225()}, f1k19b_01_stage180(), f1k19b_01_from225())

def f1k19b_01_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19b_plant(), f1k19b_01_at135()}) == B.Live{f1k19b_plant(), f1k19b_01_at180()} : B.Live}:
  {==}

def f1k19b_01_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))))), B.Live{f1k19b_plant(), f1k19b_01_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))), B.Live{f1k19b_plant(), f1k19b_01_at135()}, B.Live{f1k19b_plant(), f1k19b_01_at180()}, f1k19b_01_stage135(), f1k19b_01_from180())

def f1k19b_01_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19b_plant(), f1k19b_01_at90()}) == B.Live{f1k19b_plant(), f1k19b_01_at135()} : B.Live}:
  {==}

def f1k19b_01_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), B.Live{f1k19b_plant(), f1k19b_01_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))))), B.Live{f1k19b_plant(), f1k19b_01_at90()}, B.Live{f1k19b_plant(), f1k19b_01_at135()}, f1k19b_01_stage90(), f1k19b_01_from135())

def f1k19b_01_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19b_plant(), f1k19b_01_at45()}) == B.Live{f1k19b_plant(), f1k19b_01_at90()} : B.Live}:
  {==}

def f1k19b_01_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))))))), B.Live{f1k19b_plant(), f1k19b_01_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), B.Live{f1k19b_plant(), f1k19b_01_at45()}, B.Live{f1k19b_plant(), f1k19b_01_at90()}, f1k19b_01_stage45(), f1k19b_01_from90())

def f1k19b_01_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19b_plant(), f1k19b_01_at0()}) == B.Live{f1k19b_plant(), f1k19b_01_at45()} : B.Live}:
  {==}

def f1k19b_01_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))))), B.Live{f1k19b_plant(), f1k19b_01_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))))))), B.Live{f1k19b_plant(), f1k19b_01_at0()}, B.Live{f1k19b_plant(), f1k19b_01_at45()}, f1k19b_01_stage0(), f1k19b_01_from45())

def f1k19b_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k19b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k19b_plant(), f1k19b_01_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k19b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k19b_plant(), f1k19b_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f1k19b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k19b_plant(), f1k19b_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f1k19b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k19b_01_sure:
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
  for +h8: {Open.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))))), Canon.fresh(f1k19b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19b_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k19b_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h8):
  Sure.open_sure(f1k19b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))))), B.Live{f1k19b_plant(), f1k19b_01_at0()}, f1k19b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k19b_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h8), f1k19b_01_from0())

def f2k19b_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k19b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k19b_plant(), f1k19b_01_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k19b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k19b_plant()), f2k19b_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f2k19b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k19b_plant()), f2k19b_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f2k19b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k19b_01_sure:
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
  for +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))))), Canon.fresh(f2k19b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19b_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k19b_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h8):
  Sure.turned_sure(f2k19b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))))), B.Live{f1k19b_plant(), f1k19b_01_at0()}, f2k19b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k19b_flat(), f2k19b_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h8), f1k19b_01_from0())

# ---- f1k19a_10: a leak after 407 ticks. e8 at 8, 1 starts with True{}, e9 at 3, 1 starts with False{} ----

def f1k19a_10_at0() -> B.State:
  f1k19a_start(Open.turned(True{}), Open.turned(False{}))

def f1k19a_10_at45() -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{1n, 4n, 0n, 9, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f1k19a_10_at90() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 11n, False{}, 4n, 1n, 2n, 1n}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Smelt{2n, 9n, 0n, 14, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 244276256}, 244276256, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [30n, 90n], 10n, True{}, False{}}

def f1k19a_10_at135() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 1n, 1n, 1n}, B.Smelt{6n, 2n, 0n, 21, 0n}, B.Smelt{4n, 10n, 0n, 19, 3n}, B.Stock{0n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Smelt{5n, 1n, 0n, 0, 1n}, B.Smelt{1n, 2n, 0n, 2, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 365125920, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 338228704}, 338228704, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [45n, 165n], 15n, True{}, False{}}

def f1k19a_10_at180() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 11n, False{}, 6n, 2n, 2n, 1n}, B.Smelt{7n, 1n, 0n, 0, 2n}, B.Smelt{5n, 10n, 0n, 24, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{7n, 2n, 0n, 3, 2n}, B.Smelt{0n, 1n, 1n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Silicon{}, 507343168, M.Silicon{}, 281857216, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [120n, 180n], 0n, True{}, False{}}

def f1k19a_10_at225() -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 1n}, B.Smelt{8n, 2n, 1n, 1, 2n}, B.Smelt{7n, 10n, 0n, 29, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{9n, 3n, 0n, 8, 2n}, B.Smelt{1n, 1n, 0n, 0, 3n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Sand{}, 451401088, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 408397728, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Silicon{}, 357019200, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [195n, 255n], 5n, True{}, False{}}

def f1k19a_10_at270() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 11n, False{}, 6n, 1n, 2n, 1n}, B.Smelt{8n, 3n, 1n, 6, 2n}, B.Smelt{8n, 10n, 0n, 34, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{10n, 3n, 0n, 13, 1n}, B.Smelt{2n, 1n, 0n, 0, 3n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 450971680, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [210n, 263n], 10n, True{}, False{}}

def f1k19a_10_at315() -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 1n}, B.Smelt{9n, 4n, 0n, 11, 2n}, B.Smelt{10n, 10n, 0n, 39, 3n}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 4n, 0n, 18, 2n}, B.Smelt{4n, 1n, 0n, 0, 3n}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 263066736, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [225n, 285n], 15n, True{}, False{}}

def f1k19a_10_at360() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 11n, False{}, 3n, 1n, 1n, 1n}, B.Smelt{10n, 5n, 0n, 16, 2n}, B.Smelt{9n, 9n, 0n, 4, 3n}, B.Stock{0n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{10n, 5n, 0n, 23, 1n}, B.Smelt{8n, 1n, 0n, 0, 3n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [240n, 232n], 0n, True{}, False{}}

def f1k19a_10_at405() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 11n, False{}, 5n, 2n, 1n, 1n}, B.Smelt{10n, 6n, 1n, 21, 2n}, B.Smelt{9n, 9n, 0n, 9, 3n}, B.Stock{0n, 1n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Smelt{10n, 7n, 0n, 28, 2n}, B.Smelt{10n, 1n, 0n, 0, 3n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Coal{}, 507343168, M.Silicon{}, 281857216, M.Coal{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 10n, 11n, 17n, 16n, 12n], [195n, 238n], 5n, True{}, False{}}

def f1k19a_10_from405() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 2n, B.Live{f1k19a_plant(), f1k19a_10_at405()}))):
  {==}

def f1k19a_10_stage360() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19a_plant(), f1k19a_10_at360()}) == B.Live{f1k19a_plant(), f1k19a_10_at405()} : B.Live}:
  {==}

def f1k19a_10_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 2n), B.Live{f1k19a_plant(), f1k19a_10_at360()}))):
  Open.onward(45n, 2n, B.Live{f1k19a_plant(), f1k19a_10_at360()}, B.Live{f1k19a_plant(), f1k19a_10_at405()}, f1k19a_10_stage360(), f1k19a_10_from405())

def f1k19a_10_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19a_plant(), f1k19a_10_at315()}) == B.Live{f1k19a_plant(), f1k19a_10_at360()} : B.Live}:
  {==}

def f1k19a_10_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 2n)), B.Live{f1k19a_plant(), f1k19a_10_at315()}))):
  Open.onward(45n, Nat.add(45n, 2n), B.Live{f1k19a_plant(), f1k19a_10_at315()}, B.Live{f1k19a_plant(), f1k19a_10_at360()}, f1k19a_10_stage315(), f1k19a_10_from360())

def f1k19a_10_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19a_plant(), f1k19a_10_at270()}) == B.Live{f1k19a_plant(), f1k19a_10_at315()} : B.Live}:
  {==}

def f1k19a_10_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))), B.Live{f1k19a_plant(), f1k19a_10_at270()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 2n)), B.Live{f1k19a_plant(), f1k19a_10_at270()}, B.Live{f1k19a_plant(), f1k19a_10_at315()}, f1k19a_10_stage270(), f1k19a_10_from315())

def f1k19a_10_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19a_plant(), f1k19a_10_at225()}) == B.Live{f1k19a_plant(), f1k19a_10_at270()} : B.Live}:
  {==}

def f1k19a_10_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n)))), B.Live{f1k19a_plant(), f1k19a_10_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))), B.Live{f1k19a_plant(), f1k19a_10_at225()}, B.Live{f1k19a_plant(), f1k19a_10_at270()}, f1k19a_10_stage225(), f1k19a_10_from270())

def f1k19a_10_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19a_plant(), f1k19a_10_at180()}) == B.Live{f1k19a_plant(), f1k19a_10_at225()} : B.Live}:
  {==}

def f1k19a_10_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))), B.Live{f1k19a_plant(), f1k19a_10_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n)))), B.Live{f1k19a_plant(), f1k19a_10_at180()}, B.Live{f1k19a_plant(), f1k19a_10_at225()}, f1k19a_10_stage180(), f1k19a_10_from225())

def f1k19a_10_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19a_plant(), f1k19a_10_at135()}) == B.Live{f1k19a_plant(), f1k19a_10_at180()} : B.Live}:
  {==}

def f1k19a_10_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n)))))), B.Live{f1k19a_plant(), f1k19a_10_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))), B.Live{f1k19a_plant(), f1k19a_10_at135()}, B.Live{f1k19a_plant(), f1k19a_10_at180()}, f1k19a_10_stage135(), f1k19a_10_from180())

def f1k19a_10_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19a_plant(), f1k19a_10_at90()}) == B.Live{f1k19a_plant(), f1k19a_10_at135()} : B.Live}:
  {==}

def f1k19a_10_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))), B.Live{f1k19a_plant(), f1k19a_10_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n)))))), B.Live{f1k19a_plant(), f1k19a_10_at90()}, B.Live{f1k19a_plant(), f1k19a_10_at135()}, f1k19a_10_stage90(), f1k19a_10_from135())

def f1k19a_10_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19a_plant(), f1k19a_10_at45()}) == B.Live{f1k19a_plant(), f1k19a_10_at90()} : B.Live}:
  {==}

def f1k19a_10_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n)))))))), B.Live{f1k19a_plant(), f1k19a_10_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))), B.Live{f1k19a_plant(), f1k19a_10_at45()}, B.Live{f1k19a_plant(), f1k19a_10_at90()}, f1k19a_10_stage45(), f1k19a_10_from90())

def f1k19a_10_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19a_plant(), f1k19a_10_at0()}) == B.Live{f1k19a_plant(), f1k19a_10_at45()} : B.Live}:
  {==}

def f1k19a_10_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))))), B.Live{f1k19a_plant(), f1k19a_10_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n)))))))), B.Live{f1k19a_plant(), f1k19a_10_at0()}, B.Live{f1k19a_plant(), f1k19a_10_at45()}, f1k19a_10_stage0(), f1k19a_10_from45())

def f1k19a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}, +h9: {Open.half(Open.rot(e9)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k19a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k19a_plant(), f1k19a_10_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f1k19a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k19a_plant(), f1k19a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e9), False{}, h9) : {Blank.e_Live(Canon.fresh(f1k19a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k19a_plant(), f1k19a_start(Blank.e_Cell(B.flips_of(Open.rot(e8))), _)} : B.Live}
  f1k19a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k19a_10_sure:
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
  for +h8: {Open.half(Open.rot(e8)) == True{} : Bool}
  for +h9: {Open.half(Open.rot(e9)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))))), Canon.fresh(f1k19a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k19a_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8, h9):
  Sure.open_sure(f1k19a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))))), B.Live{f1k19a_plant(), f1k19a_10_at0()}, f1k19a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k19a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8, h9), f1k19a_10_from0())

def f2k19a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}, +h9: {OpenT.half(Open.rot(e9)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k19a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k19a_plant(), f1k19a_10_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f2k19a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k19a_plant()), f2k19a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e9), False{}, h9) : {BlankN.e_Live(Canon.fresh(f2k19a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k19a_plant()), f2k19a_start(BlankN.e_Cell(B.flips_of(Open.rot(e8))), _)} : B.Live}
  f2k19a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k19a_10_sure:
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
  for +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}
  for +h9: {OpenT.half(Open.rot(e9)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))))), Canon.fresh(f2k19a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k19a_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8, h9):
  Sure.turned_sure(f2k19a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 2n))))))))), B.Live{f1k19a_plant(), f1k19a_10_at0()}, f2k19a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k19a_flat(), f2k19a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8, h9), f1k19a_10_from0())

# ---- f1k19b_11: a leak after 427 ticks. e5 at 3, 1 starts with True{}, e8 at 8, 1 starts with True{} ----

def f1k19b_11_at0() -> B.State:
  f1k19b_start(Open.turned(True{}), Open.turned(True{}))

def f1k19b_11_at45() -> B.State:
  B.State{[B.Still{}, B.Held{None{}, 0n, False{}, 0n, 2n, 1n, 0n}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Smelt{1n, 5n, 0n, 15, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 75n], 5n, True{}, False{}}

def f1k19b_11_at90() -> B.State:
  B.State{[B.Still{}, B.Held{Some{M.Sand{}}, 5n, False{}, 1n, 1n, 3n, 3n}, B.Smelt{4n, 2n, 0n, 18, 0n}, B.Smelt{3n, 8n, 0n, 20, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.One{M.Silicon{}, 244276256}, 244276256, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 150n], 10n, True{}, False{}}

def f1k19b_11_at135() -> B.State:
  B.State{[B.Still{}, B.Held{None{}, 0n, False{}, 0n, 1n, 3n, 3n}, B.Smelt{5n, 2n, 0n, 2, 1n}, B.Smelt{4n, 10n, 0n, 25, 2n}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{4n, 2n, 0n, 10, 0n}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Silicon{}, 450971680, M.Silicon{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [105n, 285n], 15n, True{}, False{}}

def f1k19b_11_at180() -> B.State:
  B.State{[B.Still{}, B.Held{Some{M.Coal{}}, 11n, False{}, 2n, 1n, 1n, 3n}, B.Smelt{7n, 3n, 0n, 7, 2n}, B.Smelt{5n, 10n, 0n, 30, 2n}, B.Stock{0n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 3n, 0n, 15, 2n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Silicon{}, 432181184, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [120n, 279n], 0n, True{}, False{}}

def f1k19b_11_at225() -> B.State:
  B.State{[B.Still{}, B.Held{None{}, 0n, False{}, 0n, 3n, 3n, 3n}, B.Smelt{8n, 3n, 0n, 12, 1n}, B.Smelt{7n, 10n, 0n, 35, 2n}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 4n, 0n, 20, 2n}, B.Belt{M.Three{M.Sand{}, 494136000, M.Sand{}, 279387648, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Silicon{}, 300647712, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [135n, 300n], 5n, True{}, False{}}

def f1k19b_11_at270() -> B.State:
  B.State{[B.Still{}, B.Held{Some{M.Coal{}}, 11n, False{}, 3n, 3n, 1n, 3n}, B.Smelt{10n, 4n, 0n, 17, 2n}, B.Smelt{7n, 8n, 1n, 0, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{5n, 5n, 0n, 25, 2n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Silicon{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [150n, 290n], 10n, True{}, False{}}

def f1k19b_11_at315() -> B.State:
  B.State{[B.Still{}, B.Held{Some{M.Coal{}}, 11n, False{}, 4n, 1n, 3n, 3n}, B.Smelt{10n, 5n, 0n, 22, 1n}, B.Smelt{9n, 10n, 0n, 5, 2n}, B.Stock{0n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{6n, 5n, 0n, 30, 2n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Silicon{}, 169114336}, 169114336, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [165n, 246n], 15n, True{}, False{}}

def f1k19b_11_at360() -> B.State:
  B.State{[B.Still{}, B.Held{Some{M.Coal{}}, 11n, False{}, 6n, 1n, 3n, 3n}, B.Smelt{10n, 6n, 0n, 27, 2n}, B.Smelt{9n, 10n, 0n, 10, 2n}, B.Stock{0n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{8n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{9n, 6n, 0n, 35, 2n}, B.Belt{M.Three{M.Sand{}, 516040320, M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [120n, 249n], 0n, True{}, False{}}

def f1k19b_11_at405() -> B.State:
  B.State{[B.Still{}, B.Held{Some{M.Coal{}}, 11n, False{}, 5n, 2n, 3n, 3n}, B.Smelt{10n, 7n, 0n, 32, 1n}, B.Smelt{9n, 10n, 0n, 15, 2n}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 2n, 0n, 32, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{9n, 4n, 1n, 0, 2n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 357019200, M.Coal{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 4n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [135n, 273n], 5n, True{}, False{}}

def f1k19b_11_from405() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k19b_plant(), f1k19b_11_at405()}))):
  {==}

def f1k19b_11_stage360() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19b_plant(), f1k19b_11_at360()}) == B.Live{f1k19b_plant(), f1k19b_11_at405()} : B.Live}:
  {==}

def f1k19b_11_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k19b_plant(), f1k19b_11_at360()}))):
  Open.onward(45n, 22n, B.Live{f1k19b_plant(), f1k19b_11_at360()}, B.Live{f1k19b_plant(), f1k19b_11_at405()}, f1k19b_11_stage360(), f1k19b_11_from405())

def f1k19b_11_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19b_plant(), f1k19b_11_at315()}) == B.Live{f1k19b_plant(), f1k19b_11_at360()} : B.Live}:
  {==}

def f1k19b_11_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k19b_plant(), f1k19b_11_at315()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k19b_plant(), f1k19b_11_at315()}, B.Live{f1k19b_plant(), f1k19b_11_at360()}, f1k19b_11_stage315(), f1k19b_11_from360())

def f1k19b_11_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19b_plant(), f1k19b_11_at270()}) == B.Live{f1k19b_plant(), f1k19b_11_at315()} : B.Live}:
  {==}

def f1k19b_11_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k19b_plant(), f1k19b_11_at270()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k19b_plant(), f1k19b_11_at270()}, B.Live{f1k19b_plant(), f1k19b_11_at315()}, f1k19b_11_stage270(), f1k19b_11_from315())

def f1k19b_11_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19b_plant(), f1k19b_11_at225()}) == B.Live{f1k19b_plant(), f1k19b_11_at270()} : B.Live}:
  {==}

def f1k19b_11_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))), B.Live{f1k19b_plant(), f1k19b_11_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k19b_plant(), f1k19b_11_at225()}, B.Live{f1k19b_plant(), f1k19b_11_at270()}, f1k19b_11_stage225(), f1k19b_11_from270())

def f1k19b_11_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19b_plant(), f1k19b_11_at180()}) == B.Live{f1k19b_plant(), f1k19b_11_at225()} : B.Live}:
  {==}

def f1k19b_11_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))), B.Live{f1k19b_plant(), f1k19b_11_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))), B.Live{f1k19b_plant(), f1k19b_11_at180()}, B.Live{f1k19b_plant(), f1k19b_11_at225()}, f1k19b_11_stage180(), f1k19b_11_from225())

def f1k19b_11_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19b_plant(), f1k19b_11_at135()}) == B.Live{f1k19b_plant(), f1k19b_11_at180()} : B.Live}:
  {==}

def f1k19b_11_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))))), B.Live{f1k19b_plant(), f1k19b_11_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))), B.Live{f1k19b_plant(), f1k19b_11_at135()}, B.Live{f1k19b_plant(), f1k19b_11_at180()}, f1k19b_11_stage135(), f1k19b_11_from180())

def f1k19b_11_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19b_plant(), f1k19b_11_at90()}) == B.Live{f1k19b_plant(), f1k19b_11_at135()} : B.Live}:
  {==}

def f1k19b_11_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), B.Live{f1k19b_plant(), f1k19b_11_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))))), B.Live{f1k19b_plant(), f1k19b_11_at90()}, B.Live{f1k19b_plant(), f1k19b_11_at135()}, f1k19b_11_stage90(), f1k19b_11_from135())

def f1k19b_11_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19b_plant(), f1k19b_11_at45()}) == B.Live{f1k19b_plant(), f1k19b_11_at90()} : B.Live}:
  {==}

def f1k19b_11_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))))))), B.Live{f1k19b_plant(), f1k19b_11_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), B.Live{f1k19b_plant(), f1k19b_11_at45()}, B.Live{f1k19b_plant(), f1k19b_11_at90()}, f1k19b_11_stage45(), f1k19b_11_from90())

def f1k19b_11_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k19b_plant(), f1k19b_11_at0()}) == B.Live{f1k19b_plant(), f1k19b_11_at45()} : B.Live}:
  {==}

def f1k19b_11_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))))), B.Live{f1k19b_plant(), f1k19b_11_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))))))), B.Live{f1k19b_plant(), f1k19b_11_at0()}, B.Live{f1k19b_plant(), f1k19b_11_at45()}, f1k19b_11_stage0(), f1k19b_11_from45())

def f1k19b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k19b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k19b_plant(), f1k19b_11_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k19b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k19b_plant(), f1k19b_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f1k19b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k19b_plant(), f1k19b_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f1k19b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k19b_11_sure:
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
  for +h8: {Open.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))))), Canon.fresh(f1k19b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19b_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k19b_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h8):
  Sure.open_sure(f1k19b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))))), B.Live{f1k19b_plant(), f1k19b_11_at0()}, f1k19b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k19b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h8), f1k19b_11_from0())

def f2k19b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k19b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k19b_plant(), f1k19b_11_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k19b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k19b_plant()), f2k19b_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f2k19b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k19b_plant()), f2k19b_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f2k19b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k19b_11_sure:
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
  for +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))))), Canon.fresh(f2k19b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19b_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k19b_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h8):
  Sure.turned_sure(f2k19b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k19b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))))), B.Live{f1k19b_plant(), f1k19b_11_at0()}, f2k19b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k19b_flat(), f2k19b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h8), f1k19b_11_from0())
