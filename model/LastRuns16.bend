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

# ==== f0k43a: F0 K43 21 B End-GateUnder-Inert-Sort6-Link-Hub ====

def f0k43a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, B.bool_at(o, 3n), True{}, B.bool_at(o, 5n), True{}, True{}, B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f0k43a_plant() -> B.Plant:
  B.Plant{[B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{4n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{1n}, Some{12n}, Some{7n}, Some{4n}}}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{1n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{7n, Game.West{}}]}, B.Gate{B.Invert{}, Some{M.Coal{}}, B.Four{Some{8n}, Some{10n}, Some{9n}, Some{0n}}}, B.Span{True{}, True{}, Some{B.Way{4n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{8n, Game.North{}}, B.Way{13n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}]}, B.Hub{[B.Way{2n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.South{}}, B.Way{11n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{1n, Game.West{}}, B.Way{5n, Game.East{}}]}, B.Track{43003360, False{}, Game.South{}, Some{5n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{8n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 15n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f0k43a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Node{}, 7n, 0n, e0), Open.tile(B.Smelter{}, 3n, 0n, e1), Open.tile(B.Smelter{}, 9n, 0n, e2), Open.tile(B.Underflow{}, 2n, 1n, e3), Open.phase(2n, 0n, None{}, e4), Open.picks(B.Inverted{}, 7n, 1n, Some{M.Coal{}}, e5), Open.phase(8n, 0n, Some{Game.Link{2n, 0n}}, e6), Open.tile(B.Smelter{}, 0n, 0n, e7), Open.tile(B.Router{}, 8n, 1n, e8), Open.tile(B.Smelter{}, 5n, 0n, e9)]}, [P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 1n, Game.North{}}, P.Outlet{8n, 0n, Game.South{}}], [Game.Link{7n, 0n}]}

def f0k43a_start(+c3: B.Cell, +c5: B.Cell) -> B.State:
  B.State{[B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c3, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c5, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f0k43a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k43a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k43a_plant(), f0k43a_start(Blank.e_Cell(B.flips_of(Open.rot(e3))), Blank.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f3k43a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Node{}, 0n, 3n, e0), Open.tile(B.Smelter{}, 0n, 6n, e1), Open.tile(B.Smelter{}, 0n, 0n, e2), Open.tile(B.Underflow{}, 1n, 8n, e3), Open.phase(0n, 8n, None{}, e4), Open.picks(B.Inverted{}, 1n, 3n, Some{M.Coal{}}, e5), Open.phase(0n, 2n, Some{Game.Link{0n, 8n}}, e6), Open.tile(B.Smelter{}, 0n, 9n, e7), Open.tile(B.Router{}, 1n, 2n, e8), Open.tile(B.Smelter{}, 0n, 4n, e9)]}, [P.Inlet{1n, 3n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 8n, Game.East{}}, P.Outlet{0n, 2n, Game.West{}}], [Game.Link{0n, 3n}]}

def f3k43a_start(+c3: B.Cell, +c5: B.Cell) -> B.State:
  B.State{[B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c3, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c5, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f3k43a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k43a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k43a_plant()), f3k43a_start(BlankN.e_Cell(B.flips_of(Open.rot(e3))), BlankN.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f0k43a_flat() -> M.Yes(Turn.flat_plant(f0k43a_plant())):
  {==}

# ---- f0k43a_00: a leak after 424 ticks. e3 at 2, 1 starts with False{}, e5 at 7, 1 starts with False{} ----

def f0k43a_00_at0() -> B.State:
  f0k43a_start(Open.turned(False{}), Open.turned(False{}))

def f0k43a_00_at45() -> B.State:
  B.State{[B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{1n, 2n, 0n, 8, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 11n, False{}, 4n, 1n, 3n, 0n}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k43a_00_at90() -> B.State:
  B.State{[B.Still{}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{2n, 3n, 0n, 13, 1n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{2n, 3n, 0n, 21, 0n}, B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 3n}, B.Smelt{8n, 2n, 0n, 2, 3n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 451401088, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 244276256}, 244276256, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 90n], 10n, True{}, False{}}

def f0k43a_00_at135() -> B.State:
  B.State{[B.Still{}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{3n, 3n, 0n, 18, 1n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{2n, 3n, 0n, 26, 1n}, B.Held{Some{M.Silicon{}}, 5n, False{}, 0n, 2n, 1n, 3n}, B.Smelt{10n, 3n, 0n, 7, 3n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Silicon{}, 281857216}, 281857216, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 105n], 15n, True{}, False{}}

def f0k43a_00_at180() -> B.State:
  B.State{[B.Still{}, B.Smelt{2n, 2n, 0n, 6, 0n}, B.Smelt{5n, 4n, 0n, 23, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{3n, 3n, 0n, 31, 1n}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 1n, 3n, 3n}, B.Smelt{10n, 3n, 0n, 12, 3n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 357019200, M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [120n, 120n], 0n, True{}, False{}}

def f0k43a_00_at225() -> B.State:
  B.State{[B.Still{}, B.Smelt{2n, 0n, 0n, 0, 1n}, B.Smelt{7n, 4n, 0n, 28, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Smelt{4n, 3n, 0n, 34, 1n}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 2n, 3n, 3n}, B.Smelt{10n, 4n, 0n, 17, 3n}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Silicon{}, 450971680, M.Silicon{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [195n, 195n], 5n, True{}, False{}}

def f0k43a_00_at270() -> B.State:
  B.State{[B.Still{}, B.Smelt{3n, 0n, 0n, 0, 1n}, B.Smelt{10n, 5n, 0n, 33, 1n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{6n, 4n, 0n, 39, 1n}, B.Held{Some{M.Sand{}}, 11n, False{}, 1n, 1n, 1n, 3n}, B.Smelt{10n, 4n, 0n, 22, 3n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 344026880, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Silicon{}, 169114336}, 169114336, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [150n, 210n], 10n, True{}, False{}}

def f0k43a_00_at315() -> B.State:
  B.State{[B.Still{}, B.Smelt{3n, 1n, 0n, 0, 1n}, B.Smelt{10n, 5n, 0n, 38, 1n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{8n, 1n, 0n, 0, 1n}, B.Held{None{}, 0n, False{}, 0n, 3n, 3n, 3n}, B.Smelt{10n, 5n, 0n, 27, 3n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Silicon{}, 319438208, M.Silicon{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [285n, 285n], 15n, True{}, False{}}

def f0k43a_00_at360() -> B.State:
  B.State{[B.Still{}, B.Smelt{7n, 1n, 0n, 0, 1n}, B.Smelt{10n, 4n, 0n, 3, 1n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{9n, 2n, 0n, 3, 1n}, B.Held{Some{M.Sand{}}, 11n, False{}, 2n, 1n, 1n, 3n}, B.Smelt{10n, 5n, 0n, 32, 3n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Silicon{}, 432181184, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [290n, 279n], 0n, True{}, False{}}

def f0k43a_00_at405() -> B.State:
  B.State{[B.Still{}, B.Smelt{10n, 1n, 0n, 0, 1n}, B.Smelt{10n, 4n, 0n, 8, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{9n, 2n, 1n, 8, 1n}, B.Held{None{}, 0n, False{}, 0n, 3n, 1n, 3n}, B.Smelt{10n, 6n, 0n, 37, 3n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Silicon{}, 469762176, M.Coal{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [251n, 300n], 5n, True{}, False{}}

def f0k43a_00_from405() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 19n, B.Live{f0k43a_plant(), f0k43a_00_at405()}))):
  {==}

def f0k43a_00_stage360() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_00_at360()}) == B.Live{f0k43a_plant(), f0k43a_00_at405()} : B.Live}:
  {==}

def f0k43a_00_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 19n), B.Live{f0k43a_plant(), f0k43a_00_at360()}))):
  Open.onward(45n, 19n, B.Live{f0k43a_plant(), f0k43a_00_at360()}, B.Live{f0k43a_plant(), f0k43a_00_at405()}, f0k43a_00_stage360(), f0k43a_00_from405())

def f0k43a_00_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_00_at315()}) == B.Live{f0k43a_plant(), f0k43a_00_at360()} : B.Live}:
  {==}

def f0k43a_00_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 19n)), B.Live{f0k43a_plant(), f0k43a_00_at315()}))):
  Open.onward(45n, Nat.add(45n, 19n), B.Live{f0k43a_plant(), f0k43a_00_at315()}, B.Live{f0k43a_plant(), f0k43a_00_at360()}, f0k43a_00_stage315(), f0k43a_00_from360())

def f0k43a_00_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_00_at270()}) == B.Live{f0k43a_plant(), f0k43a_00_at315()} : B.Live}:
  {==}

def f0k43a_00_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))), B.Live{f0k43a_plant(), f0k43a_00_at270()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 19n)), B.Live{f0k43a_plant(), f0k43a_00_at270()}, B.Live{f0k43a_plant(), f0k43a_00_at315()}, f0k43a_00_stage270(), f0k43a_00_from315())

def f0k43a_00_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_00_at225()}) == B.Live{f0k43a_plant(), f0k43a_00_at270()} : B.Live}:
  {==}

def f0k43a_00_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))), B.Live{f0k43a_plant(), f0k43a_00_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))), B.Live{f0k43a_plant(), f0k43a_00_at225()}, B.Live{f0k43a_plant(), f0k43a_00_at270()}, f0k43a_00_stage225(), f0k43a_00_from270())

def f0k43a_00_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_00_at180()}) == B.Live{f0k43a_plant(), f0k43a_00_at225()} : B.Live}:
  {==}

def f0k43a_00_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))), B.Live{f0k43a_plant(), f0k43a_00_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))), B.Live{f0k43a_plant(), f0k43a_00_at180()}, B.Live{f0k43a_plant(), f0k43a_00_at225()}, f0k43a_00_stage180(), f0k43a_00_from225())

def f0k43a_00_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_00_at135()}) == B.Live{f0k43a_plant(), f0k43a_00_at180()} : B.Live}:
  {==}

def f0k43a_00_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))))), B.Live{f0k43a_plant(), f0k43a_00_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))), B.Live{f0k43a_plant(), f0k43a_00_at135()}, B.Live{f0k43a_plant(), f0k43a_00_at180()}, f0k43a_00_stage135(), f0k43a_00_from180())

def f0k43a_00_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_00_at90()}) == B.Live{f0k43a_plant(), f0k43a_00_at135()} : B.Live}:
  {==}

def f0k43a_00_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))), B.Live{f0k43a_plant(), f0k43a_00_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))))), B.Live{f0k43a_plant(), f0k43a_00_at90()}, B.Live{f0k43a_plant(), f0k43a_00_at135()}, f0k43a_00_stage90(), f0k43a_00_from135())

def f0k43a_00_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_00_at45()}) == B.Live{f0k43a_plant(), f0k43a_00_at90()} : B.Live}:
  {==}

def f0k43a_00_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))))))), B.Live{f0k43a_plant(), f0k43a_00_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))), B.Live{f0k43a_plant(), f0k43a_00_at45()}, B.Live{f0k43a_plant(), f0k43a_00_at90()}, f0k43a_00_stage45(), f0k43a_00_from90())

def f0k43a_00_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_00_at0()}) == B.Live{f0k43a_plant(), f0k43a_00_at45()} : B.Live}:
  {==}

def f0k43a_00_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), B.Live{f0k43a_plant(), f0k43a_00_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))))))), B.Live{f0k43a_plant(), f0k43a_00_at0()}, B.Live{f0k43a_plant(), f0k43a_00_at45()}, f0k43a_00_stage0(), f0k43a_00_from45())

def f0k43a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h3: {Open.half(Open.rot(e3)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k43a_plant(), f0k43a_00_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e3), False{}, h3) : {Blank.e_Live(Canon.fresh(f0k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k43a_plant(), f0k43a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f0k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k43a_plant(), f0k43a_start(Blank.e_Cell(B.flips_of(Open.rot(e3))), _)} : B.Live}
  f0k43a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k43a_00_sure:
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
  for +h5: {Open.half(Open.rot(e5)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), Canon.fresh(f0k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k43a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h5):
  Sure.open_sure(f0k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), B.Live{f0k43a_plant(), f0k43a_00_at0()}, f0k43a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k43a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h5), f0k43a_00_from0())

def f3k43a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h3: {OpenT.half(Open.rot(e3)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k43a_plant(), f0k43a_00_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e3), False{}, h3) : {BlankN.e_Live(Canon.fresh(f3k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k43a_plant()), f3k43a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f3k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k43a_plant()), f3k43a_start(BlankN.e_Cell(B.flips_of(Open.rot(e3))), _)} : B.Live}
  f3k43a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k43a_00_sure:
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
  for +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), Canon.fresh(f3k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k43a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h5):
  Sure.turned_sure(f3k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), B.Live{f0k43a_plant(), f0k43a_00_at0()}, f3k43a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k43a_flat(), f3k43a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h5), f0k43a_00_from0())

# ---- f0k43a_01: a leak after 424 ticks. e3 at 2, 1 starts with False{}, e5 at 7, 1 starts with True{} ----

def f0k43a_01_at0() -> B.State:
  f0k43a_start(Open.turned(False{}), Open.turned(True{}))

def f0k43a_01_at45() -> B.State:
  B.State{[B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{1n, 2n, 0n, 8, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 11n, False{}, 4n, 1n, 3n, 0n}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k43a_01_at90() -> B.State:
  B.State{[B.Still{}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{2n, 3n, 0n, 13, 1n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{2n, 3n, 0n, 21, 0n}, B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 3n}, B.Smelt{8n, 2n, 0n, 2, 3n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 451401088, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 244276256}, 244276256, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 90n], 10n, True{}, False{}}

def f0k43a_01_at135() -> B.State:
  B.State{[B.Still{}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{3n, 3n, 0n, 18, 1n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{2n, 3n, 0n, 26, 1n}, B.Held{Some{M.Silicon{}}, 5n, False{}, 0n, 2n, 1n, 3n}, B.Smelt{10n, 3n, 0n, 7, 3n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Silicon{}, 281857216}, 281857216, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 105n], 15n, True{}, False{}}

def f0k43a_01_at180() -> B.State:
  B.State{[B.Still{}, B.Smelt{2n, 2n, 0n, 6, 0n}, B.Smelt{5n, 4n, 0n, 23, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{3n, 3n, 0n, 31, 1n}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 1n, 3n, 3n}, B.Smelt{10n, 3n, 0n, 12, 3n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 357019200, M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [120n, 120n], 0n, True{}, False{}}

def f0k43a_01_at225() -> B.State:
  B.State{[B.Still{}, B.Smelt{2n, 0n, 0n, 0, 1n}, B.Smelt{7n, 4n, 0n, 28, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Smelt{4n, 3n, 0n, 34, 1n}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 2n, 3n, 3n}, B.Smelt{10n, 4n, 0n, 17, 3n}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Silicon{}, 450971680, M.Silicon{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [195n, 195n], 5n, True{}, False{}}

def f0k43a_01_at270() -> B.State:
  B.State{[B.Still{}, B.Smelt{3n, 0n, 0n, 0, 1n}, B.Smelt{10n, 5n, 0n, 33, 1n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{6n, 4n, 0n, 39, 1n}, B.Held{Some{M.Sand{}}, 11n, False{}, 1n, 1n, 1n, 3n}, B.Smelt{10n, 4n, 0n, 22, 3n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 344026880, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Silicon{}, 169114336}, 169114336, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [150n, 210n], 10n, True{}, False{}}

def f0k43a_01_at315() -> B.State:
  B.State{[B.Still{}, B.Smelt{3n, 1n, 0n, 0, 1n}, B.Smelt{10n, 5n, 0n, 38, 1n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{8n, 1n, 0n, 0, 1n}, B.Held{None{}, 0n, False{}, 0n, 3n, 3n, 3n}, B.Smelt{10n, 5n, 0n, 27, 3n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Silicon{}, 319438208, M.Silicon{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [285n, 285n], 15n, True{}, False{}}

def f0k43a_01_at360() -> B.State:
  B.State{[B.Still{}, B.Smelt{7n, 1n, 0n, 0, 1n}, B.Smelt{10n, 4n, 0n, 3, 1n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{9n, 2n, 0n, 3, 1n}, B.Held{Some{M.Sand{}}, 11n, False{}, 2n, 1n, 1n, 3n}, B.Smelt{10n, 5n, 0n, 32, 3n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Silicon{}, 432181184, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [290n, 279n], 0n, True{}, False{}}

def f0k43a_01_at405() -> B.State:
  B.State{[B.Still{}, B.Smelt{10n, 1n, 0n, 0, 1n}, B.Smelt{10n, 4n, 0n, 8, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{9n, 2n, 1n, 8, 1n}, B.Held{None{}, 0n, False{}, 0n, 3n, 1n, 3n}, B.Smelt{10n, 6n, 0n, 37, 3n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Silicon{}, 469762176, M.Coal{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [251n, 300n], 5n, True{}, False{}}

def f0k43a_01_from405() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 19n, B.Live{f0k43a_plant(), f0k43a_01_at405()}))):
  {==}

def f0k43a_01_stage360() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_01_at360()}) == B.Live{f0k43a_plant(), f0k43a_01_at405()} : B.Live}:
  {==}

def f0k43a_01_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 19n), B.Live{f0k43a_plant(), f0k43a_01_at360()}))):
  Open.onward(45n, 19n, B.Live{f0k43a_plant(), f0k43a_01_at360()}, B.Live{f0k43a_plant(), f0k43a_01_at405()}, f0k43a_01_stage360(), f0k43a_01_from405())

def f0k43a_01_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_01_at315()}) == B.Live{f0k43a_plant(), f0k43a_01_at360()} : B.Live}:
  {==}

def f0k43a_01_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 19n)), B.Live{f0k43a_plant(), f0k43a_01_at315()}))):
  Open.onward(45n, Nat.add(45n, 19n), B.Live{f0k43a_plant(), f0k43a_01_at315()}, B.Live{f0k43a_plant(), f0k43a_01_at360()}, f0k43a_01_stage315(), f0k43a_01_from360())

def f0k43a_01_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_01_at270()}) == B.Live{f0k43a_plant(), f0k43a_01_at315()} : B.Live}:
  {==}

def f0k43a_01_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))), B.Live{f0k43a_plant(), f0k43a_01_at270()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 19n)), B.Live{f0k43a_plant(), f0k43a_01_at270()}, B.Live{f0k43a_plant(), f0k43a_01_at315()}, f0k43a_01_stage270(), f0k43a_01_from315())

def f0k43a_01_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_01_at225()}) == B.Live{f0k43a_plant(), f0k43a_01_at270()} : B.Live}:
  {==}

def f0k43a_01_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))), B.Live{f0k43a_plant(), f0k43a_01_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))), B.Live{f0k43a_plant(), f0k43a_01_at225()}, B.Live{f0k43a_plant(), f0k43a_01_at270()}, f0k43a_01_stage225(), f0k43a_01_from270())

def f0k43a_01_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_01_at180()}) == B.Live{f0k43a_plant(), f0k43a_01_at225()} : B.Live}:
  {==}

def f0k43a_01_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))), B.Live{f0k43a_plant(), f0k43a_01_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))), B.Live{f0k43a_plant(), f0k43a_01_at180()}, B.Live{f0k43a_plant(), f0k43a_01_at225()}, f0k43a_01_stage180(), f0k43a_01_from225())

def f0k43a_01_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_01_at135()}) == B.Live{f0k43a_plant(), f0k43a_01_at180()} : B.Live}:
  {==}

def f0k43a_01_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))))), B.Live{f0k43a_plant(), f0k43a_01_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))), B.Live{f0k43a_plant(), f0k43a_01_at135()}, B.Live{f0k43a_plant(), f0k43a_01_at180()}, f0k43a_01_stage135(), f0k43a_01_from180())

def f0k43a_01_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_01_at90()}) == B.Live{f0k43a_plant(), f0k43a_01_at135()} : B.Live}:
  {==}

def f0k43a_01_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))), B.Live{f0k43a_plant(), f0k43a_01_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))))), B.Live{f0k43a_plant(), f0k43a_01_at90()}, B.Live{f0k43a_plant(), f0k43a_01_at135()}, f0k43a_01_stage90(), f0k43a_01_from135())

def f0k43a_01_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_01_at45()}) == B.Live{f0k43a_plant(), f0k43a_01_at90()} : B.Live}:
  {==}

def f0k43a_01_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))))))), B.Live{f0k43a_plant(), f0k43a_01_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))), B.Live{f0k43a_plant(), f0k43a_01_at45()}, B.Live{f0k43a_plant(), f0k43a_01_at90()}, f0k43a_01_stage45(), f0k43a_01_from90())

def f0k43a_01_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_01_at0()}) == B.Live{f0k43a_plant(), f0k43a_01_at45()} : B.Live}:
  {==}

def f0k43a_01_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), B.Live{f0k43a_plant(), f0k43a_01_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))))))), B.Live{f0k43a_plant(), f0k43a_01_at0()}, B.Live{f0k43a_plant(), f0k43a_01_at45()}, f0k43a_01_stage0(), f0k43a_01_from45())

def f0k43a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h3: {Open.half(Open.rot(e3)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k43a_plant(), f0k43a_01_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e3), False{}, h3) : {Blank.e_Live(Canon.fresh(f0k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k43a_plant(), f0k43a_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k43a_plant(), f0k43a_start(Blank.e_Cell(B.flips_of(Open.rot(e3))), _)} : B.Live}
  f0k43a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k43a_01_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), Canon.fresh(f0k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k43a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h5):
  Sure.open_sure(f0k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), B.Live{f0k43a_plant(), f0k43a_01_at0()}, f0k43a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k43a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h5), f0k43a_01_from0())

def f3k43a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h3: {OpenT.half(Open.rot(e3)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k43a_plant(), f0k43a_01_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e3), False{}, h3) : {BlankN.e_Live(Canon.fresh(f3k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k43a_plant()), f3k43a_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k43a_plant()), f3k43a_start(BlankN.e_Cell(B.flips_of(Open.rot(e3))), _)} : B.Live}
  f3k43a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k43a_01_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), Canon.fresh(f3k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k43a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h5):
  Sure.turned_sure(f3k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), B.Live{f0k43a_plant(), f0k43a_01_at0()}, f3k43a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k43a_flat(), f3k43a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h5), f0k43a_01_from0())

# ---- f0k43a_10: a leak after 424 ticks. e3 at 2, 1 starts with True{}, e5 at 7, 1 starts with False{} ----

def f0k43a_10_at0() -> B.State:
  f0k43a_start(Open.turned(True{}), Open.turned(False{}))

def f0k43a_10_at45() -> B.State:
  B.State{[B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{1n, 2n, 0n, 8, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 11n, False{}, 4n, 1n, 3n, 0n}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k43a_10_at90() -> B.State:
  B.State{[B.Still{}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{2n, 3n, 0n, 13, 1n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{2n, 3n, 0n, 21, 0n}, B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 3n}, B.Smelt{8n, 2n, 0n, 2, 3n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 451401088, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 244276256}, 244276256, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 90n], 10n, True{}, False{}}

def f0k43a_10_at135() -> B.State:
  B.State{[B.Still{}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{3n, 3n, 0n, 18, 1n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{2n, 3n, 0n, 26, 1n}, B.Held{Some{M.Silicon{}}, 5n, False{}, 0n, 2n, 1n, 3n}, B.Smelt{10n, 3n, 0n, 7, 3n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Silicon{}, 281857216}, 281857216, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 105n], 15n, True{}, False{}}

def f0k43a_10_at180() -> B.State:
  B.State{[B.Still{}, B.Smelt{2n, 2n, 0n, 6, 0n}, B.Smelt{5n, 4n, 0n, 23, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{3n, 3n, 0n, 31, 1n}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 1n, 3n, 3n}, B.Smelt{10n, 3n, 0n, 12, 3n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 357019200, M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [120n, 120n], 0n, True{}, False{}}

def f0k43a_10_at225() -> B.State:
  B.State{[B.Still{}, B.Smelt{2n, 0n, 0n, 0, 1n}, B.Smelt{7n, 4n, 0n, 28, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Smelt{4n, 3n, 0n, 34, 1n}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 2n, 3n, 3n}, B.Smelt{10n, 4n, 0n, 17, 3n}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Silicon{}, 450971680, M.Silicon{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [195n, 195n], 5n, True{}, False{}}

def f0k43a_10_at270() -> B.State:
  B.State{[B.Still{}, B.Smelt{3n, 0n, 0n, 0, 1n}, B.Smelt{10n, 5n, 0n, 33, 1n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{6n, 4n, 0n, 39, 1n}, B.Held{Some{M.Sand{}}, 11n, False{}, 1n, 1n, 1n, 3n}, B.Smelt{10n, 4n, 0n, 22, 3n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 344026880, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Silicon{}, 169114336}, 169114336, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [150n, 210n], 10n, True{}, False{}}

def f0k43a_10_at315() -> B.State:
  B.State{[B.Still{}, B.Smelt{3n, 1n, 0n, 0, 1n}, B.Smelt{10n, 5n, 0n, 38, 1n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{8n, 1n, 0n, 0, 1n}, B.Held{None{}, 0n, False{}, 0n, 3n, 3n, 3n}, B.Smelt{10n, 5n, 0n, 27, 3n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Silicon{}, 319438208, M.Silicon{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [285n, 285n], 15n, True{}, False{}}

def f0k43a_10_at360() -> B.State:
  B.State{[B.Still{}, B.Smelt{7n, 1n, 0n, 0, 1n}, B.Smelt{10n, 4n, 0n, 3, 1n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{9n, 2n, 0n, 3, 1n}, B.Held{Some{M.Sand{}}, 11n, False{}, 2n, 1n, 1n, 3n}, B.Smelt{10n, 5n, 0n, 32, 3n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Silicon{}, 432181184, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [290n, 279n], 0n, True{}, False{}}

def f0k43a_10_at405() -> B.State:
  B.State{[B.Still{}, B.Smelt{10n, 1n, 0n, 0, 1n}, B.Smelt{10n, 4n, 0n, 8, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{9n, 2n, 1n, 8, 1n}, B.Held{None{}, 0n, False{}, 0n, 3n, 1n, 3n}, B.Smelt{10n, 6n, 0n, 37, 3n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Silicon{}, 469762176, M.Coal{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [251n, 300n], 5n, True{}, False{}}

def f0k43a_10_from405() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 19n, B.Live{f0k43a_plant(), f0k43a_10_at405()}))):
  {==}

def f0k43a_10_stage360() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_10_at360()}) == B.Live{f0k43a_plant(), f0k43a_10_at405()} : B.Live}:
  {==}

def f0k43a_10_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 19n), B.Live{f0k43a_plant(), f0k43a_10_at360()}))):
  Open.onward(45n, 19n, B.Live{f0k43a_plant(), f0k43a_10_at360()}, B.Live{f0k43a_plant(), f0k43a_10_at405()}, f0k43a_10_stage360(), f0k43a_10_from405())

def f0k43a_10_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_10_at315()}) == B.Live{f0k43a_plant(), f0k43a_10_at360()} : B.Live}:
  {==}

def f0k43a_10_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 19n)), B.Live{f0k43a_plant(), f0k43a_10_at315()}))):
  Open.onward(45n, Nat.add(45n, 19n), B.Live{f0k43a_plant(), f0k43a_10_at315()}, B.Live{f0k43a_plant(), f0k43a_10_at360()}, f0k43a_10_stage315(), f0k43a_10_from360())

def f0k43a_10_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_10_at270()}) == B.Live{f0k43a_plant(), f0k43a_10_at315()} : B.Live}:
  {==}

def f0k43a_10_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))), B.Live{f0k43a_plant(), f0k43a_10_at270()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 19n)), B.Live{f0k43a_plant(), f0k43a_10_at270()}, B.Live{f0k43a_plant(), f0k43a_10_at315()}, f0k43a_10_stage270(), f0k43a_10_from315())

def f0k43a_10_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_10_at225()}) == B.Live{f0k43a_plant(), f0k43a_10_at270()} : B.Live}:
  {==}

def f0k43a_10_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))), B.Live{f0k43a_plant(), f0k43a_10_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))), B.Live{f0k43a_plant(), f0k43a_10_at225()}, B.Live{f0k43a_plant(), f0k43a_10_at270()}, f0k43a_10_stage225(), f0k43a_10_from270())

def f0k43a_10_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_10_at180()}) == B.Live{f0k43a_plant(), f0k43a_10_at225()} : B.Live}:
  {==}

def f0k43a_10_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))), B.Live{f0k43a_plant(), f0k43a_10_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))), B.Live{f0k43a_plant(), f0k43a_10_at180()}, B.Live{f0k43a_plant(), f0k43a_10_at225()}, f0k43a_10_stage180(), f0k43a_10_from225())

def f0k43a_10_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_10_at135()}) == B.Live{f0k43a_plant(), f0k43a_10_at180()} : B.Live}:
  {==}

def f0k43a_10_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))))), B.Live{f0k43a_plant(), f0k43a_10_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))), B.Live{f0k43a_plant(), f0k43a_10_at135()}, B.Live{f0k43a_plant(), f0k43a_10_at180()}, f0k43a_10_stage135(), f0k43a_10_from180())

def f0k43a_10_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_10_at90()}) == B.Live{f0k43a_plant(), f0k43a_10_at135()} : B.Live}:
  {==}

def f0k43a_10_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))), B.Live{f0k43a_plant(), f0k43a_10_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))))), B.Live{f0k43a_plant(), f0k43a_10_at90()}, B.Live{f0k43a_plant(), f0k43a_10_at135()}, f0k43a_10_stage90(), f0k43a_10_from135())

def f0k43a_10_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_10_at45()}) == B.Live{f0k43a_plant(), f0k43a_10_at90()} : B.Live}:
  {==}

def f0k43a_10_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))))))), B.Live{f0k43a_plant(), f0k43a_10_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))), B.Live{f0k43a_plant(), f0k43a_10_at45()}, B.Live{f0k43a_plant(), f0k43a_10_at90()}, f0k43a_10_stage45(), f0k43a_10_from90())

def f0k43a_10_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_10_at0()}) == B.Live{f0k43a_plant(), f0k43a_10_at45()} : B.Live}:
  {==}

def f0k43a_10_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), B.Live{f0k43a_plant(), f0k43a_10_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))))))), B.Live{f0k43a_plant(), f0k43a_10_at0()}, B.Live{f0k43a_plant(), f0k43a_10_at45()}, f0k43a_10_stage0(), f0k43a_10_from45())

def f0k43a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h3: {Open.half(Open.rot(e3)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k43a_plant(), f0k43a_10_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e3), True{}, h3) : {Blank.e_Live(Canon.fresh(f0k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k43a_plant(), f0k43a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f0k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k43a_plant(), f0k43a_start(Blank.e_Cell(B.flips_of(Open.rot(e3))), _)} : B.Live}
  f0k43a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k43a_10_sure:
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
  for +h5: {Open.half(Open.rot(e5)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), Canon.fresh(f0k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k43a_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h5):
  Sure.open_sure(f0k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), B.Live{f0k43a_plant(), f0k43a_10_at0()}, f0k43a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k43a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h5), f0k43a_10_from0())

def f3k43a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h3: {OpenT.half(Open.rot(e3)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k43a_plant(), f0k43a_10_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e3), True{}, h3) : {BlankN.e_Live(Canon.fresh(f3k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k43a_plant()), f3k43a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f3k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k43a_plant()), f3k43a_start(BlankN.e_Cell(B.flips_of(Open.rot(e3))), _)} : B.Live}
  f3k43a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k43a_10_sure:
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
  for +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), Canon.fresh(f3k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k43a_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h5):
  Sure.turned_sure(f3k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), B.Live{f0k43a_plant(), f0k43a_10_at0()}, f3k43a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k43a_flat(), f3k43a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h5), f0k43a_10_from0())

# ---- f0k43a_11: a leak after 424 ticks. e3 at 2, 1 starts with True{}, e5 at 7, 1 starts with True{} ----

def f0k43a_11_at0() -> B.State:
  f0k43a_start(Open.turned(True{}), Open.turned(True{}))

def f0k43a_11_at45() -> B.State:
  B.State{[B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{1n, 2n, 0n, 8, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 11n, False{}, 4n, 1n, 3n, 0n}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k43a_11_at90() -> B.State:
  B.State{[B.Still{}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{2n, 3n, 0n, 13, 1n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{2n, 3n, 0n, 21, 0n}, B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 3n}, B.Smelt{8n, 2n, 0n, 2, 3n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 451401088, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 244276256}, 244276256, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 90n], 10n, True{}, False{}}

def f0k43a_11_at135() -> B.State:
  B.State{[B.Still{}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{3n, 3n, 0n, 18, 1n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{2n, 3n, 0n, 26, 1n}, B.Held{Some{M.Silicon{}}, 5n, False{}, 0n, 2n, 1n, 3n}, B.Smelt{10n, 3n, 0n, 7, 3n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Silicon{}, 281857216}, 281857216, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 105n], 15n, True{}, False{}}

def f0k43a_11_at180() -> B.State:
  B.State{[B.Still{}, B.Smelt{2n, 2n, 0n, 6, 0n}, B.Smelt{5n, 4n, 0n, 23, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{3n, 3n, 0n, 31, 1n}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 1n, 3n, 3n}, B.Smelt{10n, 3n, 0n, 12, 3n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 357019200, M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [120n, 120n], 0n, True{}, False{}}

def f0k43a_11_at225() -> B.State:
  B.State{[B.Still{}, B.Smelt{2n, 0n, 0n, 0, 1n}, B.Smelt{7n, 4n, 0n, 28, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Smelt{4n, 3n, 0n, 34, 1n}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 2n, 3n, 3n}, B.Smelt{10n, 4n, 0n, 17, 3n}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Silicon{}, 450971680, M.Silicon{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [195n, 195n], 5n, True{}, False{}}

def f0k43a_11_at270() -> B.State:
  B.State{[B.Still{}, B.Smelt{3n, 0n, 0n, 0, 1n}, B.Smelt{10n, 5n, 0n, 33, 1n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{6n, 4n, 0n, 39, 1n}, B.Held{Some{M.Sand{}}, 11n, False{}, 1n, 1n, 1n, 3n}, B.Smelt{10n, 4n, 0n, 22, 3n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 344026880, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Silicon{}, 169114336}, 169114336, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [150n, 210n], 10n, True{}, False{}}

def f0k43a_11_at315() -> B.State:
  B.State{[B.Still{}, B.Smelt{3n, 1n, 0n, 0, 1n}, B.Smelt{10n, 5n, 0n, 38, 1n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{8n, 1n, 0n, 0, 1n}, B.Held{None{}, 0n, False{}, 0n, 3n, 3n, 3n}, B.Smelt{10n, 5n, 0n, 27, 3n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Silicon{}, 319438208, M.Silicon{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [285n, 285n], 15n, True{}, False{}}

def f0k43a_11_at360() -> B.State:
  B.State{[B.Still{}, B.Smelt{7n, 1n, 0n, 0, 1n}, B.Smelt{10n, 4n, 0n, 3, 1n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Smelt{9n, 2n, 0n, 3, 1n}, B.Held{Some{M.Sand{}}, 11n, False{}, 2n, 1n, 1n, 3n}, B.Smelt{10n, 5n, 0n, 32, 3n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Silicon{}, 432181184, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [290n, 279n], 0n, True{}, False{}}

def f0k43a_11_at405() -> B.State:
  B.State{[B.Still{}, B.Smelt{10n, 1n, 0n, 0, 1n}, B.Smelt{10n, 4n, 0n, 8, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{9n, 2n, 1n, 8, 1n}, B.Held{None{}, 0n, False{}, 0n, 3n, 1n, 3n}, B.Smelt{10n, 6n, 0n, 37, 3n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Silicon{}, 469762176, M.Coal{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [251n, 300n], 5n, True{}, False{}}

def f0k43a_11_from405() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 19n, B.Live{f0k43a_plant(), f0k43a_11_at405()}))):
  {==}

def f0k43a_11_stage360() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_11_at360()}) == B.Live{f0k43a_plant(), f0k43a_11_at405()} : B.Live}:
  {==}

def f0k43a_11_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 19n), B.Live{f0k43a_plant(), f0k43a_11_at360()}))):
  Open.onward(45n, 19n, B.Live{f0k43a_plant(), f0k43a_11_at360()}, B.Live{f0k43a_plant(), f0k43a_11_at405()}, f0k43a_11_stage360(), f0k43a_11_from405())

def f0k43a_11_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_11_at315()}) == B.Live{f0k43a_plant(), f0k43a_11_at360()} : B.Live}:
  {==}

def f0k43a_11_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 19n)), B.Live{f0k43a_plant(), f0k43a_11_at315()}))):
  Open.onward(45n, Nat.add(45n, 19n), B.Live{f0k43a_plant(), f0k43a_11_at315()}, B.Live{f0k43a_plant(), f0k43a_11_at360()}, f0k43a_11_stage315(), f0k43a_11_from360())

def f0k43a_11_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_11_at270()}) == B.Live{f0k43a_plant(), f0k43a_11_at315()} : B.Live}:
  {==}

def f0k43a_11_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))), B.Live{f0k43a_plant(), f0k43a_11_at270()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 19n)), B.Live{f0k43a_plant(), f0k43a_11_at270()}, B.Live{f0k43a_plant(), f0k43a_11_at315()}, f0k43a_11_stage270(), f0k43a_11_from315())

def f0k43a_11_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_11_at225()}) == B.Live{f0k43a_plant(), f0k43a_11_at270()} : B.Live}:
  {==}

def f0k43a_11_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))), B.Live{f0k43a_plant(), f0k43a_11_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))), B.Live{f0k43a_plant(), f0k43a_11_at225()}, B.Live{f0k43a_plant(), f0k43a_11_at270()}, f0k43a_11_stage225(), f0k43a_11_from270())

def f0k43a_11_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_11_at180()}) == B.Live{f0k43a_plant(), f0k43a_11_at225()} : B.Live}:
  {==}

def f0k43a_11_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))), B.Live{f0k43a_plant(), f0k43a_11_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))), B.Live{f0k43a_plant(), f0k43a_11_at180()}, B.Live{f0k43a_plant(), f0k43a_11_at225()}, f0k43a_11_stage180(), f0k43a_11_from225())

def f0k43a_11_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_11_at135()}) == B.Live{f0k43a_plant(), f0k43a_11_at180()} : B.Live}:
  {==}

def f0k43a_11_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))))), B.Live{f0k43a_plant(), f0k43a_11_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))), B.Live{f0k43a_plant(), f0k43a_11_at135()}, B.Live{f0k43a_plant(), f0k43a_11_at180()}, f0k43a_11_stage135(), f0k43a_11_from180())

def f0k43a_11_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_11_at90()}) == B.Live{f0k43a_plant(), f0k43a_11_at135()} : B.Live}:
  {==}

def f0k43a_11_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))), B.Live{f0k43a_plant(), f0k43a_11_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))))), B.Live{f0k43a_plant(), f0k43a_11_at90()}, B.Live{f0k43a_plant(), f0k43a_11_at135()}, f0k43a_11_stage90(), f0k43a_11_from135())

def f0k43a_11_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_11_at45()}) == B.Live{f0k43a_plant(), f0k43a_11_at90()} : B.Live}:
  {==}

def f0k43a_11_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))))))), B.Live{f0k43a_plant(), f0k43a_11_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))), B.Live{f0k43a_plant(), f0k43a_11_at45()}, B.Live{f0k43a_plant(), f0k43a_11_at90()}, f0k43a_11_stage45(), f0k43a_11_from90())

def f0k43a_11_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k43a_plant(), f0k43a_11_at0()}) == B.Live{f0k43a_plant(), f0k43a_11_at45()} : B.Live}:
  {==}

def f0k43a_11_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), B.Live{f0k43a_plant(), f0k43a_11_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n)))))))), B.Live{f0k43a_plant(), f0k43a_11_at0()}, B.Live{f0k43a_plant(), f0k43a_11_at45()}, f0k43a_11_stage0(), f0k43a_11_from45())

def f0k43a_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h3: {Open.half(Open.rot(e3)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k43a_plant(), f0k43a_11_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e3), True{}, h3) : {Blank.e_Live(Canon.fresh(f0k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k43a_plant(), f0k43a_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k43a_plant(), f0k43a_start(Blank.e_Cell(B.flips_of(Open.rot(e3))), _)} : B.Live}
  f0k43a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k43a_11_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), Canon.fresh(f0k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k43a_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h5):
  Sure.open_sure(f0k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), B.Live{f0k43a_plant(), f0k43a_11_at0()}, f0k43a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k43a_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h5), f0k43a_11_from0())

def f3k43a_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h3: {OpenT.half(Open.rot(e3)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k43a_plant(), f0k43a_11_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e3), True{}, h3) : {BlankN.e_Live(Canon.fresh(f3k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k43a_plant()), f3k43a_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k43a_plant()), f3k43a_start(BlankN.e_Cell(B.flips_of(Open.rot(e3))), _)} : B.Live}
  f3k43a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k43a_11_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), Canon.fresh(f3k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k43a_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h5):
  Sure.turned_sure(f3k43a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k43a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 19n))))))))), B.Live{f0k43a_plant(), f0k43a_11_at0()}, f3k43a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k43a_flat(), f3k43a_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h5), f0k43a_11_from0())

# ==== f0k44a: F0 K44 22 B End-GateUnder-Inert-Sort6-Link-GateOver ====

def f0k44a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, B.bool_at(o, 1n), True{}, True{}, B.bool_at(o, 4n), B.bool_at(o, 5n), True{}, True{}, B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k44a_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{5n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}]}, B.Gate{B.Over{}, None{}, B.Four{Some{9n}, Some{11n}, Some{5n}, Some{2n}}}, B.Span{True{}, True{}, Some{B.Way{3n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{4n, Game.North{}}, B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{7n}, Some{12n}, Some{6n}, Some{3n}}}, B.Gate{B.Invert{}, Some{M.Coal{}}, B.Four{Some{1n}, Some{10n}, Some{0n}, Some{8n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{4n, Game.West{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{2n, Game.West{}}]}, B.Track{43003360, False{}, Game.South{}, Some{5n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{1n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f0k44a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 5n, 0n, e0), Open.tile(B.Overflow{}, 8n, 1n, e1), Open.phase(8n, 0n, Some{Game.Link{2n, 0n}}, e2), Open.phase(2n, 0n, None{}, e3), Open.tile(B.Underflow{}, 2n, 1n, e4), Open.picks(B.Inverted{}, 7n, 1n, Some{M.Coal{}}, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Smelter{}, 3n, 0n, e7), Open.tile(B.Node{}, 7n, 0n, e8), Open.tile(B.Smelter{}, 9n, 0n, e9)]}, [P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 1n, Game.North{}}], [Game.Link{7n, 0n}]}

def f0k44a_start(+c1: B.Cell, +c4: B.Cell, +c5: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, c1, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c4, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k44a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k44a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), Blank.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f3k44a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 4n, e0), Open.tile(B.Overflow{}, 1n, 2n, e1), Open.phase(0n, 2n, Some{Game.Link{0n, 8n}}, e2), Open.phase(0n, 8n, None{}, e3), Open.tile(B.Underflow{}, 1n, 8n, e4), Open.picks(B.Inverted{}, 1n, 3n, Some{M.Coal{}}, e5), Open.tile(B.Smelter{}, 0n, 9n, e6), Open.tile(B.Smelter{}, 0n, 6n, e7), Open.tile(B.Node{}, 0n, 3n, e8), Open.tile(B.Smelter{}, 0n, 0n, e9)]}, [P.Inlet{1n, 3n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 8n, Game.East{}}], [Game.Link{0n, 3n}]}

def f3k44a_start(+c1: B.Cell, +c4: B.Cell, +c5: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, c1, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c4, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k44a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k44a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k44a_plant()), f3k44a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), BlankN.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f0k44a_flat() -> M.Yes(Turn.flat_plant(f0k44a_plant())):
  {==}

# ---- f0k44a_000: a leak after 159 ticks. e1 at 8, 1 starts with False{}, e4 at 2, 1 starts with False{}, e5 at 7, 1 starts with False{} ----

def f0k44a_000_at0() -> B.State:
  f0k44a_start(Open.turned(False{}), Open.turned(False{}), Open.turned(False{}))

def f0k44a_000_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f0k44a_000_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f0k44a_000_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k44a_000_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f0k44a_plant(), f0k44a_000_at135()}))):
  {==}

def f0k44a_000_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k44a_plant(), f0k44a_000_at90()}) == B.Live{f0k44a_plant(), f0k44a_000_at135()} : B.Live}:
  {==}

def f0k44a_000_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f0k44a_plant(), f0k44a_000_at90()}))):
  Open.onward(45n, 24n, B.Live{f0k44a_plant(), f0k44a_000_at90()}, B.Live{f0k44a_plant(), f0k44a_000_at135()}, f0k44a_000_stage90(), f0k44a_000_from135())

def f0k44a_000_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k44a_plant(), f0k44a_000_at45()}) == B.Live{f0k44a_plant(), f0k44a_000_at90()} : B.Live}:
  {==}

def f0k44a_000_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k44a_plant(), f0k44a_000_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f0k44a_plant(), f0k44a_000_at45()}, B.Live{f0k44a_plant(), f0k44a_000_at90()}, f0k44a_000_stage45(), f0k44a_000_from90())

def f0k44a_000_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k44a_plant(), f0k44a_000_at0()}) == B.Live{f0k44a_plant(), f0k44a_000_at45()} : B.Live}:
  {==}

def f0k44a_000_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k44a_plant(), f0k44a_000_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k44a_plant(), f0k44a_000_at0()}, B.Live{f0k44a_plant(), f0k44a_000_at45()}, f0k44a_000_stage0(), f0k44a_000_from45())

def f0k44a_000_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_000_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_start(_, Open.turned(False{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f0k44a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k44a_000_sure:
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
  for +h4: {Open.half(Open.rot(e4)) == False{} : Bool}
  for +h5: {Open.half(Open.rot(e5)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k44a_000_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k44a_plant(), f0k44a_000_at0()}, f0k44a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k44a_000_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k44a_000_from0())

def f3k44a_000_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k44a_plant(), f0k44a_000_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k44a_plant()), f3k44a_start(_, OpenT.turned(False{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k44a_plant()), f3k44a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k44a_plant()), f3k44a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f3k44a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k44a_000_sure:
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
  for +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}
  for +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k44a_000_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k44a_plant(), f0k44a_000_at0()}, f3k44a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k44a_flat(), f3k44a_000_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k44a_000_from0())

# ---- f0k44a_001: a leak after 159 ticks. e1 at 8, 1 starts with True{}, e4 at 2, 1 starts with False{}, e5 at 7, 1 starts with False{} ----

def f0k44a_001_at0() -> B.State:
  f0k44a_start(Open.turned(True{}), Open.turned(False{}), Open.turned(False{}))

def f0k44a_001_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f0k44a_001_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f0k44a_001_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k44a_001_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f0k44a_plant(), f0k44a_001_at135()}))):
  {==}

def f0k44a_001_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k44a_plant(), f0k44a_001_at90()}) == B.Live{f0k44a_plant(), f0k44a_001_at135()} : B.Live}:
  {==}

def f0k44a_001_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f0k44a_plant(), f0k44a_001_at90()}))):
  Open.onward(45n, 24n, B.Live{f0k44a_plant(), f0k44a_001_at90()}, B.Live{f0k44a_plant(), f0k44a_001_at135()}, f0k44a_001_stage90(), f0k44a_001_from135())

def f0k44a_001_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k44a_plant(), f0k44a_001_at45()}) == B.Live{f0k44a_plant(), f0k44a_001_at90()} : B.Live}:
  {==}

def f0k44a_001_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k44a_plant(), f0k44a_001_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f0k44a_plant(), f0k44a_001_at45()}, B.Live{f0k44a_plant(), f0k44a_001_at90()}, f0k44a_001_stage45(), f0k44a_001_from90())

def f0k44a_001_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k44a_plant(), f0k44a_001_at0()}) == B.Live{f0k44a_plant(), f0k44a_001_at45()} : B.Live}:
  {==}

def f0k44a_001_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k44a_plant(), f0k44a_001_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k44a_plant(), f0k44a_001_at0()}, B.Live{f0k44a_plant(), f0k44a_001_at45()}, f0k44a_001_stage0(), f0k44a_001_from45())

def f0k44a_001_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_001_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_start(_, Open.turned(False{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f0k44a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k44a_001_sure:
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
  for +h4: {Open.half(Open.rot(e4)) == False{} : Bool}
  for +h5: {Open.half(Open.rot(e5)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k44a_001_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k44a_plant(), f0k44a_001_at0()}, f0k44a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k44a_001_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k44a_001_from0())

def f3k44a_001_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k44a_plant(), f0k44a_001_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k44a_plant()), f3k44a_start(_, OpenT.turned(False{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k44a_plant()), f3k44a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k44a_plant()), f3k44a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f3k44a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k44a_001_sure:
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
  for +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}
  for +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k44a_001_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k44a_plant(), f0k44a_001_at0()}, f3k44a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k44a_flat(), f3k44a_001_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k44a_001_from0())

# ---- f0k44a_010: a leak after 159 ticks. e1 at 8, 1 starts with False{}, e4 at 2, 1 starts with False{}, e5 at 7, 1 starts with True{} ----

def f0k44a_010_at0() -> B.State:
  f0k44a_start(Open.turned(False{}), Open.turned(False{}), Open.turned(True{}))

def f0k44a_010_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f0k44a_010_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f0k44a_010_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k44a_010_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f0k44a_plant(), f0k44a_010_at135()}))):
  {==}

def f0k44a_010_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k44a_plant(), f0k44a_010_at90()}) == B.Live{f0k44a_plant(), f0k44a_010_at135()} : B.Live}:
  {==}

def f0k44a_010_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f0k44a_plant(), f0k44a_010_at90()}))):
  Open.onward(45n, 24n, B.Live{f0k44a_plant(), f0k44a_010_at90()}, B.Live{f0k44a_plant(), f0k44a_010_at135()}, f0k44a_010_stage90(), f0k44a_010_from135())

def f0k44a_010_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k44a_plant(), f0k44a_010_at45()}) == B.Live{f0k44a_plant(), f0k44a_010_at90()} : B.Live}:
  {==}

def f0k44a_010_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k44a_plant(), f0k44a_010_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f0k44a_plant(), f0k44a_010_at45()}, B.Live{f0k44a_plant(), f0k44a_010_at90()}, f0k44a_010_stage45(), f0k44a_010_from90())

def f0k44a_010_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k44a_plant(), f0k44a_010_at0()}) == B.Live{f0k44a_plant(), f0k44a_010_at45()} : B.Live}:
  {==}

def f0k44a_010_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k44a_plant(), f0k44a_010_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k44a_plant(), f0k44a_010_at0()}, B.Live{f0k44a_plant(), f0k44a_010_at45()}, f0k44a_010_stage0(), f0k44a_010_from45())

def f0k44a_010_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_010_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_start(_, Open.turned(False{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f0k44a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k44a_010_sure:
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
  for +h4: {Open.half(Open.rot(e4)) == False{} : Bool}
  for +h5: {Open.half(Open.rot(e5)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k44a_010_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k44a_plant(), f0k44a_010_at0()}, f0k44a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k44a_010_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k44a_010_from0())

def f3k44a_010_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k44a_plant(), f0k44a_010_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k44a_plant()), f3k44a_start(_, OpenT.turned(False{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k44a_plant()), f3k44a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k44a_plant()), f3k44a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f3k44a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k44a_010_sure:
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
  for +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}
  for +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k44a_010_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k44a_plant(), f0k44a_010_at0()}, f3k44a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k44a_flat(), f3k44a_010_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k44a_010_from0())

# ---- f0k44a_011: a leak after 159 ticks. e1 at 8, 1 starts with True{}, e4 at 2, 1 starts with False{}, e5 at 7, 1 starts with True{} ----

def f0k44a_011_at0() -> B.State:
  f0k44a_start(Open.turned(True{}), Open.turned(False{}), Open.turned(True{}))

def f0k44a_011_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f0k44a_011_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f0k44a_011_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k44a_011_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f0k44a_plant(), f0k44a_011_at135()}))):
  {==}

def f0k44a_011_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k44a_plant(), f0k44a_011_at90()}) == B.Live{f0k44a_plant(), f0k44a_011_at135()} : B.Live}:
  {==}

def f0k44a_011_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f0k44a_plant(), f0k44a_011_at90()}))):
  Open.onward(45n, 24n, B.Live{f0k44a_plant(), f0k44a_011_at90()}, B.Live{f0k44a_plant(), f0k44a_011_at135()}, f0k44a_011_stage90(), f0k44a_011_from135())

def f0k44a_011_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k44a_plant(), f0k44a_011_at45()}) == B.Live{f0k44a_plant(), f0k44a_011_at90()} : B.Live}:
  {==}

def f0k44a_011_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k44a_plant(), f0k44a_011_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f0k44a_plant(), f0k44a_011_at45()}, B.Live{f0k44a_plant(), f0k44a_011_at90()}, f0k44a_011_stage45(), f0k44a_011_from90())

def f0k44a_011_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k44a_plant(), f0k44a_011_at0()}) == B.Live{f0k44a_plant(), f0k44a_011_at45()} : B.Live}:
  {==}

def f0k44a_011_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k44a_plant(), f0k44a_011_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k44a_plant(), f0k44a_011_at0()}, B.Live{f0k44a_plant(), f0k44a_011_at45()}, f0k44a_011_stage0(), f0k44a_011_from45())

def f0k44a_011_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_011_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_start(_, Open.turned(False{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f0k44a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k44a_011_sure:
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
  for +h4: {Open.half(Open.rot(e4)) == False{} : Bool}
  for +h5: {Open.half(Open.rot(e5)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k44a_011_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k44a_plant(), f0k44a_011_at0()}, f0k44a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k44a_011_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k44a_011_from0())

def f3k44a_011_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k44a_plant(), f0k44a_011_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k44a_plant()), f3k44a_start(_, OpenT.turned(False{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k44a_plant()), f3k44a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k44a_plant()), f3k44a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f3k44a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k44a_011_sure:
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
  for +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}
  for +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k44a_011_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k44a_plant(), f0k44a_011_at0()}, f3k44a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k44a_flat(), f3k44a_011_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k44a_011_from0())

# ---- f0k44a_100: a leak after 159 ticks. e1 at 8, 1 starts with False{}, e4 at 2, 1 starts with True{}, e5 at 7, 1 starts with False{} ----

def f0k44a_100_at0() -> B.State:
  f0k44a_start(Open.turned(False{}), Open.turned(True{}), Open.turned(False{}))

def f0k44a_100_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f0k44a_100_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f0k44a_100_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k44a_100_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f0k44a_plant(), f0k44a_100_at135()}))):
  {==}

def f0k44a_100_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k44a_plant(), f0k44a_100_at90()}) == B.Live{f0k44a_plant(), f0k44a_100_at135()} : B.Live}:
  {==}

def f0k44a_100_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f0k44a_plant(), f0k44a_100_at90()}))):
  Open.onward(45n, 24n, B.Live{f0k44a_plant(), f0k44a_100_at90()}, B.Live{f0k44a_plant(), f0k44a_100_at135()}, f0k44a_100_stage90(), f0k44a_100_from135())

def f0k44a_100_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k44a_plant(), f0k44a_100_at45()}) == B.Live{f0k44a_plant(), f0k44a_100_at90()} : B.Live}:
  {==}

def f0k44a_100_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k44a_plant(), f0k44a_100_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f0k44a_plant(), f0k44a_100_at45()}, B.Live{f0k44a_plant(), f0k44a_100_at90()}, f0k44a_100_stage45(), f0k44a_100_from90())

def f0k44a_100_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k44a_plant(), f0k44a_100_at0()}) == B.Live{f0k44a_plant(), f0k44a_100_at45()} : B.Live}:
  {==}

def f0k44a_100_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k44a_plant(), f0k44a_100_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k44a_plant(), f0k44a_100_at0()}, B.Live{f0k44a_plant(), f0k44a_100_at45()}, f0k44a_100_stage0(), f0k44a_100_from45())

def f0k44a_100_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_100_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_start(_, Open.turned(True{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f0k44a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k44a_100_sure:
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
  for +h4: {Open.half(Open.rot(e4)) == True{} : Bool}
  for +h5: {Open.half(Open.rot(e5)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k44a_100_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k44a_plant(), f0k44a_100_at0()}, f0k44a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k44a_100_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k44a_100_from0())

def f3k44a_100_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k44a_plant(), f0k44a_100_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k44a_plant()), f3k44a_start(_, OpenT.turned(True{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k44a_plant()), f3k44a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k44a_plant()), f3k44a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f3k44a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k44a_100_sure:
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
  for +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}
  for +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k44a_100_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k44a_plant(), f0k44a_100_at0()}, f3k44a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k44a_flat(), f3k44a_100_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k44a_100_from0())

# ---- f0k44a_101: a leak after 159 ticks. e1 at 8, 1 starts with True{}, e4 at 2, 1 starts with True{}, e5 at 7, 1 starts with False{} ----

def f0k44a_101_at0() -> B.State:
  f0k44a_start(Open.turned(True{}), Open.turned(True{}), Open.turned(False{}))

def f0k44a_101_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f0k44a_101_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f0k44a_101_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k44a_101_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f0k44a_plant(), f0k44a_101_at135()}))):
  {==}

def f0k44a_101_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k44a_plant(), f0k44a_101_at90()}) == B.Live{f0k44a_plant(), f0k44a_101_at135()} : B.Live}:
  {==}

def f0k44a_101_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f0k44a_plant(), f0k44a_101_at90()}))):
  Open.onward(45n, 24n, B.Live{f0k44a_plant(), f0k44a_101_at90()}, B.Live{f0k44a_plant(), f0k44a_101_at135()}, f0k44a_101_stage90(), f0k44a_101_from135())

def f0k44a_101_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k44a_plant(), f0k44a_101_at45()}) == B.Live{f0k44a_plant(), f0k44a_101_at90()} : B.Live}:
  {==}

def f0k44a_101_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k44a_plant(), f0k44a_101_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f0k44a_plant(), f0k44a_101_at45()}, B.Live{f0k44a_plant(), f0k44a_101_at90()}, f0k44a_101_stage45(), f0k44a_101_from90())

def f0k44a_101_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k44a_plant(), f0k44a_101_at0()}) == B.Live{f0k44a_plant(), f0k44a_101_at45()} : B.Live}:
  {==}

def f0k44a_101_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k44a_plant(), f0k44a_101_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k44a_plant(), f0k44a_101_at0()}, B.Live{f0k44a_plant(), f0k44a_101_at45()}, f0k44a_101_stage0(), f0k44a_101_from45())

def f0k44a_101_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_101_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_start(_, Open.turned(True{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f0k44a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k44a_101_sure:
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
  for +h4: {Open.half(Open.rot(e4)) == True{} : Bool}
  for +h5: {Open.half(Open.rot(e5)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k44a_101_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k44a_plant(), f0k44a_101_at0()}, f0k44a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k44a_101_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k44a_101_from0())

def f3k44a_101_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k44a_plant(), f0k44a_101_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k44a_plant()), f3k44a_start(_, OpenT.turned(True{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k44a_plant()), f3k44a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k44a_plant()), f3k44a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f3k44a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k44a_101_sure:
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
  for +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}
  for +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k44a_101_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k44a_plant(), f0k44a_101_at0()}, f3k44a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k44a_flat(), f3k44a_101_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k44a_101_from0())

# ---- f0k44a_110: a leak after 159 ticks. e1 at 8, 1 starts with False{}, e4 at 2, 1 starts with True{}, e5 at 7, 1 starts with True{} ----

def f0k44a_110_at0() -> B.State:
  f0k44a_start(Open.turned(False{}), Open.turned(True{}), Open.turned(True{}))

def f0k44a_110_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f0k44a_110_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f0k44a_110_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k44a_110_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f0k44a_plant(), f0k44a_110_at135()}))):
  {==}

def f0k44a_110_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k44a_plant(), f0k44a_110_at90()}) == B.Live{f0k44a_plant(), f0k44a_110_at135()} : B.Live}:
  {==}

def f0k44a_110_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f0k44a_plant(), f0k44a_110_at90()}))):
  Open.onward(45n, 24n, B.Live{f0k44a_plant(), f0k44a_110_at90()}, B.Live{f0k44a_plant(), f0k44a_110_at135()}, f0k44a_110_stage90(), f0k44a_110_from135())

def f0k44a_110_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k44a_plant(), f0k44a_110_at45()}) == B.Live{f0k44a_plant(), f0k44a_110_at90()} : B.Live}:
  {==}

def f0k44a_110_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k44a_plant(), f0k44a_110_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f0k44a_plant(), f0k44a_110_at45()}, B.Live{f0k44a_plant(), f0k44a_110_at90()}, f0k44a_110_stage45(), f0k44a_110_from90())

def f0k44a_110_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k44a_plant(), f0k44a_110_at0()}) == B.Live{f0k44a_plant(), f0k44a_110_at45()} : B.Live}:
  {==}

def f0k44a_110_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k44a_plant(), f0k44a_110_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k44a_plant(), f0k44a_110_at0()}, B.Live{f0k44a_plant(), f0k44a_110_at45()}, f0k44a_110_stage0(), f0k44a_110_from45())

def f0k44a_110_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_110_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_start(_, Open.turned(True{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f0k44a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k44a_110_sure:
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
  for +h4: {Open.half(Open.rot(e4)) == True{} : Bool}
  for +h5: {Open.half(Open.rot(e5)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k44a_110_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k44a_plant(), f0k44a_110_at0()}, f0k44a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k44a_110_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k44a_110_from0())

def f3k44a_110_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k44a_plant(), f0k44a_110_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k44a_plant()), f3k44a_start(_, OpenT.turned(True{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k44a_plant()), f3k44a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k44a_plant()), f3k44a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f3k44a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k44a_110_sure:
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
  for +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}
  for +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k44a_110_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k44a_plant(), f0k44a_110_at0()}, f3k44a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k44a_flat(), f3k44a_110_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k44a_110_from0())

# ---- f0k44a_111: a leak after 159 ticks. e1 at 8, 1 starts with True{}, e4 at 2, 1 starts with True{}, e5 at 7, 1 starts with True{} ----

def f0k44a_111_at0() -> B.State:
  f0k44a_start(Open.turned(True{}), Open.turned(True{}), Open.turned(True{}))

def f0k44a_111_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f0k44a_111_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f0k44a_111_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k44a_111_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f0k44a_plant(), f0k44a_111_at135()}))):
  {==}

def f0k44a_111_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k44a_plant(), f0k44a_111_at90()}) == B.Live{f0k44a_plant(), f0k44a_111_at135()} : B.Live}:
  {==}

def f0k44a_111_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f0k44a_plant(), f0k44a_111_at90()}))):
  Open.onward(45n, 24n, B.Live{f0k44a_plant(), f0k44a_111_at90()}, B.Live{f0k44a_plant(), f0k44a_111_at135()}, f0k44a_111_stage90(), f0k44a_111_from135())

def f0k44a_111_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k44a_plant(), f0k44a_111_at45()}) == B.Live{f0k44a_plant(), f0k44a_111_at90()} : B.Live}:
  {==}

def f0k44a_111_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k44a_plant(), f0k44a_111_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f0k44a_plant(), f0k44a_111_at45()}, B.Live{f0k44a_plant(), f0k44a_111_at90()}, f0k44a_111_stage45(), f0k44a_111_from90())

def f0k44a_111_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k44a_plant(), f0k44a_111_at0()}) == B.Live{f0k44a_plant(), f0k44a_111_at45()} : B.Live}:
  {==}

def f0k44a_111_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k44a_plant(), f0k44a_111_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k44a_plant(), f0k44a_111_at0()}, B.Live{f0k44a_plant(), f0k44a_111_at45()}, f0k44a_111_stage0(), f0k44a_111_from45())

def f0k44a_111_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_111_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_start(_, Open.turned(True{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k44a_plant(), f0k44a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f0k44a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k44a_111_sure:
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
  for +h4: {Open.half(Open.rot(e4)) == True{} : Bool}
  for +h5: {Open.half(Open.rot(e5)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k44a_111_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f0k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k44a_plant(), f0k44a_111_at0()}, f0k44a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k44a_111_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k44a_111_from0())

def f3k44a_111_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k44a_plant(), f0k44a_111_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k44a_plant()), f3k44a_start(_, OpenT.turned(True{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k44a_plant()), f3k44a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k44a_plant()), f3k44a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f3k44a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k44a_111_sure:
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
  for +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}
  for +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k44a_111_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f3k44a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k44a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k44a_plant(), f0k44a_111_at0()}, f3k44a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k44a_flat(), f3k44a_111_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k44a_111_from0())

# ==== f0k45a: F0 K45 22 B End-GateUnder-Inert-Sort6-Link-GateUnder ====

def f0k45a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, B.bool_at(o, 2n), True{}, True{}, True{}, True{}, B.bool_at(o, 7n), B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k45a_plant() -> B.Plant:
  B.Plant{[B.Fixed{}, B.Span{True{}, True{}, Some{B.Way{3n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{0n, Game.West{}}, B.Way{2n, Game.North{}}, B.Way{5n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{5n}, Some{11n}, Some{7n}, Some{1n}}}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{4n, Game.West{}}, B.Way{6n, Game.East{}}, B.Way{8n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{2n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{8n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Gate{B.Invert{}, Some{M.Coal{}}, B.Four{Some{2n}, Some{10n}, Some{9n}, Some{0n}}}, B.Gate{B.Under{}, None{}, B.Four{Some{6n}, Some{12n}, Some{4n}, Some{3n}}}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}]}, B.Track{43003360, False{}, Game.South{}, Some{7n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{2n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f0k45a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Node{}, 7n, 0n, e0), Open.phase(8n, 0n, Some{Game.Link{2n, 0n}}, e1), Open.tile(B.Underflow{}, 8n, 1n, e2), Open.phase(2n, 0n, None{}, e3), Open.tile(B.Smelter{}, 0n, 0n, e4), Open.tile(B.Smelter{}, 9n, 0n, e5), Open.tile(B.Smelter{}, 3n, 0n, e6), Open.picks(B.Inverted{}, 7n, 1n, Some{M.Coal{}}, e7), Open.tile(B.Underflow{}, 2n, 1n, e8), Open.tile(B.Smelter{}, 5n, 0n, e9)]}, [P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 1n, Game.North{}}], [Game.Link{7n, 0n}]}

def f0k45a_start(+c2: B.Cell, +c7: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c2, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c7, c8, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k45a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k45a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45a_plant(), f0k45a_start(Blank.e_Cell(B.flips_of(Open.rot(e2))), Blank.e_Cell(B.flips_of(Open.rot(e7))), Blank.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f3k45a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Node{}, 0n, 3n, e0), Open.phase(0n, 2n, Some{Game.Link{0n, 8n}}, e1), Open.tile(B.Underflow{}, 1n, 2n, e2), Open.phase(0n, 8n, None{}, e3), Open.tile(B.Smelter{}, 0n, 9n, e4), Open.tile(B.Smelter{}, 0n, 0n, e5), Open.tile(B.Smelter{}, 0n, 6n, e6), Open.picks(B.Inverted{}, 1n, 3n, Some{M.Coal{}}, e7), Open.tile(B.Underflow{}, 1n, 8n, e8), Open.tile(B.Smelter{}, 0n, 4n, e9)]}, [P.Inlet{1n, 3n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 8n, Game.East{}}], [Game.Link{0n, 3n}]}

def f3k45a_start(+c2: B.Cell, +c7: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c2, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c7, c8, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k45a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k45a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k45a_plant()), f3k45a_start(BlankN.e_Cell(B.flips_of(Open.rot(e2))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), BlankN.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f0k45a_flat() -> M.Yes(Turn.flat_plant(f0k45a_plant())):
  {==}

# ---- f0k45a_000: a leak after 237 ticks. e2 at 8, 1 starts with False{}, e7 at 7, 1 starts with False{}, e8 at 2, 1 starts with False{} ----

def f0k45a_000_at0() -> B.State:
  f0k45a_start(Open.turned(False{}), Open.turned(False{}), Open.turned(False{}))

def f0k45a_000_at45() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{3n, 3n, 0n, 11, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f0k45a_000_at90() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 5n, 0n, 16, 3n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [30n, 30n], 10n, True{}, False{}}

def f0k45a_000_at135() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{9n, 8n, 0n, 21, 3n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k45a_000_at180() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 3n, 0n, 8, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 26, 3n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 488552672}, 488552672, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [0n, 0n], 0n, True{}, False{}}

def f0k45a_000_at225() -> B.State:
  B.State{[B.Still{}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 7n, 1n, 13, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{10n, 10n, 0n, 31, 3n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [15n, 15n], 5n, True{}, False{}}

def f0k45a_000_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 12n, B.Live{f0k45a_plant(), f0k45a_000_at225()}))):
  {==}

def f0k45a_000_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45a_plant(), f0k45a_000_at180()}) == B.Live{f0k45a_plant(), f0k45a_000_at225()} : B.Live}:
  {==}

def f0k45a_000_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 12n), B.Live{f0k45a_plant(), f0k45a_000_at180()}))):
  Open.onward(45n, 12n, B.Live{f0k45a_plant(), f0k45a_000_at180()}, B.Live{f0k45a_plant(), f0k45a_000_at225()}, f0k45a_000_stage180(), f0k45a_000_from225())

def f0k45a_000_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45a_plant(), f0k45a_000_at135()}) == B.Live{f0k45a_plant(), f0k45a_000_at180()} : B.Live}:
  {==}

def f0k45a_000_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f0k45a_plant(), f0k45a_000_at135()}))):
  Open.onward(45n, Nat.add(45n, 12n), B.Live{f0k45a_plant(), f0k45a_000_at135()}, B.Live{f0k45a_plant(), f0k45a_000_at180()}, f0k45a_000_stage135(), f0k45a_000_from180())

def f0k45a_000_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45a_plant(), f0k45a_000_at90()}) == B.Live{f0k45a_plant(), f0k45a_000_at135()} : B.Live}:
  {==}

def f0k45a_000_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f0k45a_plant(), f0k45a_000_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f0k45a_plant(), f0k45a_000_at90()}, B.Live{f0k45a_plant(), f0k45a_000_at135()}, f0k45a_000_stage90(), f0k45a_000_from135())

def f0k45a_000_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45a_plant(), f0k45a_000_at45()}) == B.Live{f0k45a_plant(), f0k45a_000_at90()} : B.Live}:
  {==}

def f0k45a_000_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f0k45a_plant(), f0k45a_000_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f0k45a_plant(), f0k45a_000_at45()}, B.Live{f0k45a_plant(), f0k45a_000_at90()}, f0k45a_000_stage45(), f0k45a_000_from90())

def f0k45a_000_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45a_plant(), f0k45a_000_at0()}) == B.Live{f0k45a_plant(), f0k45a_000_at45()} : B.Live}:
  {==}

def f0k45a_000_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k45a_plant(), f0k45a_000_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f0k45a_plant(), f0k45a_000_at0()}, B.Live{f0k45a_plant(), f0k45a_000_at45()}, f0k45a_000_stage0(), f0k45a_000_from45())

def f0k45a_000_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h2: {Open.half(Open.rot(e2)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45a_plant(), f0k45a_000_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e2), False{}, h2) : {Blank.e_Live(Canon.fresh(f0k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45a_plant(), f0k45a_start(_, Open.turned(False{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f0k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45a_plant(), f0k45a_start(Blank.e_Cell(B.flips_of(Open.rot(e2))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f0k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45a_plant(), f0k45a_start(Blank.e_Cell(B.flips_of(Open.rot(e2))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f0k45a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k45a_000_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f0k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k45a_000_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8):
  Sure.open_sure(f0k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k45a_plant(), f0k45a_000_at0()}, f0k45a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k45a_000_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8), f0k45a_000_from0())

def f3k45a_000_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h2: {OpenT.half(Open.rot(e2)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k45a_plant(), f0k45a_000_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e2), False{}, h2) : {BlankN.e_Live(Canon.fresh(f3k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k45a_plant()), f3k45a_start(_, OpenT.turned(False{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f3k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k45a_plant()), f3k45a_start(BlankN.e_Cell(B.flips_of(Open.rot(e2))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f3k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k45a_plant()), f3k45a_start(BlankN.e_Cell(B.flips_of(Open.rot(e2))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f3k45a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k45a_000_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f3k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k45a_000_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8):
  Sure.turned_sure(f3k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k45a_plant(), f0k45a_000_at0()}, f3k45a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k45a_flat(), f3k45a_000_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8), f0k45a_000_from0())

# ==== f0k45b: F0 K45 22 B End-GateUnder-Inert-Sort6-Link-GateUnder ====

def f0k45b_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, B.bool_at(o, 1n), True{}, True{}, B.bool_at(o, 4n), B.bool_at(o, 5n), True{}, True{}, B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k45b_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{5n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{9n}, Some{11n}, Some{5n}, Some{2n}}}, B.Span{True{}, True{}, Some{B.Way{3n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{4n, Game.North{}}, B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{7n}, Some{12n}, Some{6n}, Some{3n}}}, B.Gate{B.Invert{}, Some{M.Coal{}}, B.Four{Some{1n}, Some{10n}, Some{0n}, Some{8n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{4n, Game.West{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{2n, Game.West{}}]}, B.Track{43003360, False{}, Game.South{}, Some{5n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{1n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f0k45b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 5n, 0n, e0), Open.tile(B.Underflow{}, 8n, 1n, e1), Open.phase(8n, 0n, Some{Game.Link{2n, 0n}}, e2), Open.phase(2n, 0n, None{}, e3), Open.tile(B.Underflow{}, 2n, 1n, e4), Open.picks(B.Inverted{}, 7n, 1n, Some{M.Coal{}}, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Smelter{}, 3n, 0n, e7), Open.tile(B.Node{}, 7n, 0n, e8), Open.tile(B.Smelter{}, 9n, 0n, e9)]}, [P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 1n, Game.North{}}], [Game.Link{7n, 0n}]}

def f0k45b_start(+c1: B.Cell, +c4: B.Cell, +c5: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, c1, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c4, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k45b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k45b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45b_plant(), f0k45b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), Blank.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f3k45b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 4n, e0), Open.tile(B.Underflow{}, 1n, 2n, e1), Open.phase(0n, 2n, Some{Game.Link{0n, 8n}}, e2), Open.phase(0n, 8n, None{}, e3), Open.tile(B.Underflow{}, 1n, 8n, e4), Open.picks(B.Inverted{}, 1n, 3n, Some{M.Coal{}}, e5), Open.tile(B.Smelter{}, 0n, 9n, e6), Open.tile(B.Smelter{}, 0n, 6n, e7), Open.tile(B.Node{}, 0n, 3n, e8), Open.tile(B.Smelter{}, 0n, 0n, e9)]}, [P.Inlet{1n, 3n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 8n, Game.East{}}], [Game.Link{0n, 3n}]}

def f3k45b_start(+c1: B.Cell, +c4: B.Cell, +c5: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, c1, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c4, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k45b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k45b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k45b_plant()), f3k45b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), BlankN.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f0k45b_flat() -> M.Yes(Turn.flat_plant(f0k45b_plant())):
  {==}

# ---- f0k45b_001: a leak after 246 ticks. e1 at 8, 1 starts with True{}, e4 at 2, 1 starts with False{}, e5 at 7, 1 starts with False{} ----

def f0k45b_001_at0() -> B.State:
  f0k45b_start(Open.turned(True{}), Open.turned(False{}), Open.turned(False{}))

def f0k45b_001_at45() -> B.State:
  B.State{[B.Smelt{3n, 3n, 0n, 16, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f0k45b_001_at90() -> B.State:
  B.State{[B.Smelt{6n, 5n, 0n, 21, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 413390688}, 413390688, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [30n, 30n], 10n, True{}, False{}}

def f0k45b_001_at135() -> B.State:
  B.State{[B.Smelt{9n, 8n, 0n, 26, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 507343168}, 507343168, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k45b_001_at180() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 31, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{10n, 4n, 0n, 14, 0n}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 3n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [0n, 0n], 0n, True{}, False{}}

def f0k45b_001_at225() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 36, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 2n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{10n, 7n, 0n, 19, 2n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Coal{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [15n, 15n], 5n, True{}, False{}}

def f0k45b_001_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 21n, B.Live{f0k45b_plant(), f0k45b_001_at225()}))):
  {==}

def f0k45b_001_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45b_plant(), f0k45b_001_at180()}) == B.Live{f0k45b_plant(), f0k45b_001_at225()} : B.Live}:
  {==}

def f0k45b_001_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 21n), B.Live{f0k45b_plant(), f0k45b_001_at180()}))):
  Open.onward(45n, 21n, B.Live{f0k45b_plant(), f0k45b_001_at180()}, B.Live{f0k45b_plant(), f0k45b_001_at225()}, f0k45b_001_stage180(), f0k45b_001_from225())

def f0k45b_001_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45b_plant(), f0k45b_001_at135()}) == B.Live{f0k45b_plant(), f0k45b_001_at180()} : B.Live}:
  {==}

def f0k45b_001_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 21n)), B.Live{f0k45b_plant(), f0k45b_001_at135()}))):
  Open.onward(45n, Nat.add(45n, 21n), B.Live{f0k45b_plant(), f0k45b_001_at135()}, B.Live{f0k45b_plant(), f0k45b_001_at180()}, f0k45b_001_stage135(), f0k45b_001_from180())

def f0k45b_001_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45b_plant(), f0k45b_001_at90()}) == B.Live{f0k45b_plant(), f0k45b_001_at135()} : B.Live}:
  {==}

def f0k45b_001_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))), B.Live{f0k45b_plant(), f0k45b_001_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 21n)), B.Live{f0k45b_plant(), f0k45b_001_at90()}, B.Live{f0k45b_plant(), f0k45b_001_at135()}, f0k45b_001_stage90(), f0k45b_001_from135())

def f0k45b_001_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45b_plant(), f0k45b_001_at45()}) == B.Live{f0k45b_plant(), f0k45b_001_at90()} : B.Live}:
  {==}

def f0k45b_001_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n)))), B.Live{f0k45b_plant(), f0k45b_001_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))), B.Live{f0k45b_plant(), f0k45b_001_at45()}, B.Live{f0k45b_plant(), f0k45b_001_at90()}, f0k45b_001_stage45(), f0k45b_001_from90())

def f0k45b_001_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45b_plant(), f0k45b_001_at0()}) == B.Live{f0k45b_plant(), f0k45b_001_at45()} : B.Live}:
  {==}

def f0k45b_001_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k45b_plant(), f0k45b_001_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n)))), B.Live{f0k45b_plant(), f0k45b_001_at0()}, B.Live{f0k45b_plant(), f0k45b_001_at45()}, f0k45b_001_stage0(), f0k45b_001_from45())

def f0k45b_001_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45b_plant(), f0k45b_001_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f0k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45b_plant(), f0k45b_start(_, Open.turned(False{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f0k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45b_plant(), f0k45b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f0k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45b_plant(), f0k45b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f0k45b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k45b_001_sure:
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
  for +h4: {Open.half(Open.rot(e4)) == False{} : Bool}
  for +h5: {Open.half(Open.rot(e5)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), Canon.fresh(f0k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k45b_001_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f0k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k45b_plant(), f0k45b_001_at0()}, f0k45b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k45b_001_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k45b_001_from0())

def f3k45b_001_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k45b_plant(), f0k45b_001_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f3k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k45b_plant()), f3k45b_start(_, OpenT.turned(False{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f3k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k45b_plant()), f3k45b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f3k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k45b_plant()), f3k45b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f3k45b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k45b_001_sure:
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
  for +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}
  for +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), Canon.fresh(f3k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k45b_001_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f3k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k45b_plant(), f0k45b_001_at0()}, f3k45b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k45b_flat(), f3k45b_001_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k45b_001_from0())

# ---- f0k45a_010: a leak after 237 ticks. e2 at 8, 1 starts with False{}, e7 at 7, 1 starts with True{}, e8 at 2, 1 starts with False{} ----

def f0k45a_010_at0() -> B.State:
  f0k45a_start(Open.turned(False{}), Open.turned(True{}), Open.turned(False{}))

def f0k45a_010_at45() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{3n, 3n, 0n, 11, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f0k45a_010_at90() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 5n, 0n, 16, 3n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [30n, 30n], 10n, True{}, False{}}

def f0k45a_010_at135() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{9n, 8n, 0n, 21, 3n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k45a_010_at180() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 3n, 0n, 8, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 26, 3n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 488552672}, 488552672, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [0n, 0n], 0n, True{}, False{}}

def f0k45a_010_at225() -> B.State:
  B.State{[B.Still{}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 7n, 1n, 13, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{10n, 10n, 0n, 31, 3n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [15n, 15n], 5n, True{}, False{}}

def f0k45a_010_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 12n, B.Live{f0k45a_plant(), f0k45a_010_at225()}))):
  {==}

def f0k45a_010_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45a_plant(), f0k45a_010_at180()}) == B.Live{f0k45a_plant(), f0k45a_010_at225()} : B.Live}:
  {==}

def f0k45a_010_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 12n), B.Live{f0k45a_plant(), f0k45a_010_at180()}))):
  Open.onward(45n, 12n, B.Live{f0k45a_plant(), f0k45a_010_at180()}, B.Live{f0k45a_plant(), f0k45a_010_at225()}, f0k45a_010_stage180(), f0k45a_010_from225())

def f0k45a_010_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45a_plant(), f0k45a_010_at135()}) == B.Live{f0k45a_plant(), f0k45a_010_at180()} : B.Live}:
  {==}

def f0k45a_010_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f0k45a_plant(), f0k45a_010_at135()}))):
  Open.onward(45n, Nat.add(45n, 12n), B.Live{f0k45a_plant(), f0k45a_010_at135()}, B.Live{f0k45a_plant(), f0k45a_010_at180()}, f0k45a_010_stage135(), f0k45a_010_from180())

def f0k45a_010_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45a_plant(), f0k45a_010_at90()}) == B.Live{f0k45a_plant(), f0k45a_010_at135()} : B.Live}:
  {==}

def f0k45a_010_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f0k45a_plant(), f0k45a_010_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f0k45a_plant(), f0k45a_010_at90()}, B.Live{f0k45a_plant(), f0k45a_010_at135()}, f0k45a_010_stage90(), f0k45a_010_from135())

def f0k45a_010_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45a_plant(), f0k45a_010_at45()}) == B.Live{f0k45a_plant(), f0k45a_010_at90()} : B.Live}:
  {==}

def f0k45a_010_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f0k45a_plant(), f0k45a_010_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f0k45a_plant(), f0k45a_010_at45()}, B.Live{f0k45a_plant(), f0k45a_010_at90()}, f0k45a_010_stage45(), f0k45a_010_from90())

def f0k45a_010_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45a_plant(), f0k45a_010_at0()}) == B.Live{f0k45a_plant(), f0k45a_010_at45()} : B.Live}:
  {==}

def f0k45a_010_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k45a_plant(), f0k45a_010_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f0k45a_plant(), f0k45a_010_at0()}, B.Live{f0k45a_plant(), f0k45a_010_at45()}, f0k45a_010_stage0(), f0k45a_010_from45())

def f0k45a_010_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h2: {Open.half(Open.rot(e2)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45a_plant(), f0k45a_010_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e2), False{}, h2) : {Blank.e_Live(Canon.fresh(f0k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45a_plant(), f0k45a_start(_, Open.turned(True{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f0k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45a_plant(), f0k45a_start(Blank.e_Cell(B.flips_of(Open.rot(e2))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f0k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45a_plant(), f0k45a_start(Blank.e_Cell(B.flips_of(Open.rot(e2))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f0k45a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k45a_010_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f0k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k45a_010_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8):
  Sure.open_sure(f0k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k45a_plant(), f0k45a_010_at0()}, f0k45a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k45a_010_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8), f0k45a_010_from0())

def f3k45a_010_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h2: {OpenT.half(Open.rot(e2)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k45a_plant(), f0k45a_010_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e2), False{}, h2) : {BlankN.e_Live(Canon.fresh(f3k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k45a_plant()), f3k45a_start(_, OpenT.turned(True{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f3k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k45a_plant()), f3k45a_start(BlankN.e_Cell(B.flips_of(Open.rot(e2))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f3k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k45a_plant()), f3k45a_start(BlankN.e_Cell(B.flips_of(Open.rot(e2))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f3k45a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k45a_010_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f3k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k45a_010_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8):
  Sure.turned_sure(f3k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k45a_plant(), f0k45a_010_at0()}, f3k45a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k45a_flat(), f3k45a_010_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8), f0k45a_010_from0())

# ---- f0k45b_011: a leak after 246 ticks. e1 at 8, 1 starts with True{}, e4 at 2, 1 starts with False{}, e5 at 7, 1 starts with True{} ----

def f0k45b_011_at0() -> B.State:
  f0k45b_start(Open.turned(True{}), Open.turned(False{}), Open.turned(True{}))

def f0k45b_011_at45() -> B.State:
  B.State{[B.Smelt{3n, 3n, 0n, 16, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f0k45b_011_at90() -> B.State:
  B.State{[B.Smelt{6n, 5n, 0n, 21, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 413390688}, 413390688, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [30n, 30n], 10n, True{}, False{}}

def f0k45b_011_at135() -> B.State:
  B.State{[B.Smelt{9n, 8n, 0n, 26, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 507343168}, 507343168, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k45b_011_at180() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 31, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{10n, 4n, 0n, 14, 0n}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 3n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [0n, 0n], 0n, True{}, False{}}

def f0k45b_011_at225() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 36, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 2n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{10n, 7n, 0n, 19, 2n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Coal{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [15n, 15n], 5n, True{}, False{}}

def f0k45b_011_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 21n, B.Live{f0k45b_plant(), f0k45b_011_at225()}))):
  {==}

def f0k45b_011_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45b_plant(), f0k45b_011_at180()}) == B.Live{f0k45b_plant(), f0k45b_011_at225()} : B.Live}:
  {==}

def f0k45b_011_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 21n), B.Live{f0k45b_plant(), f0k45b_011_at180()}))):
  Open.onward(45n, 21n, B.Live{f0k45b_plant(), f0k45b_011_at180()}, B.Live{f0k45b_plant(), f0k45b_011_at225()}, f0k45b_011_stage180(), f0k45b_011_from225())

def f0k45b_011_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45b_plant(), f0k45b_011_at135()}) == B.Live{f0k45b_plant(), f0k45b_011_at180()} : B.Live}:
  {==}

def f0k45b_011_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 21n)), B.Live{f0k45b_plant(), f0k45b_011_at135()}))):
  Open.onward(45n, Nat.add(45n, 21n), B.Live{f0k45b_plant(), f0k45b_011_at135()}, B.Live{f0k45b_plant(), f0k45b_011_at180()}, f0k45b_011_stage135(), f0k45b_011_from180())

def f0k45b_011_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45b_plant(), f0k45b_011_at90()}) == B.Live{f0k45b_plant(), f0k45b_011_at135()} : B.Live}:
  {==}

def f0k45b_011_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))), B.Live{f0k45b_plant(), f0k45b_011_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 21n)), B.Live{f0k45b_plant(), f0k45b_011_at90()}, B.Live{f0k45b_plant(), f0k45b_011_at135()}, f0k45b_011_stage90(), f0k45b_011_from135())

def f0k45b_011_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45b_plant(), f0k45b_011_at45()}) == B.Live{f0k45b_plant(), f0k45b_011_at90()} : B.Live}:
  {==}

def f0k45b_011_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n)))), B.Live{f0k45b_plant(), f0k45b_011_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))), B.Live{f0k45b_plant(), f0k45b_011_at45()}, B.Live{f0k45b_plant(), f0k45b_011_at90()}, f0k45b_011_stage45(), f0k45b_011_from90())

def f0k45b_011_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45b_plant(), f0k45b_011_at0()}) == B.Live{f0k45b_plant(), f0k45b_011_at45()} : B.Live}:
  {==}

def f0k45b_011_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k45b_plant(), f0k45b_011_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n)))), B.Live{f0k45b_plant(), f0k45b_011_at0()}, B.Live{f0k45b_plant(), f0k45b_011_at45()}, f0k45b_011_stage0(), f0k45b_011_from45())

def f0k45b_011_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45b_plant(), f0k45b_011_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f0k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45b_plant(), f0k45b_start(_, Open.turned(False{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f0k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45b_plant(), f0k45b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45b_plant(), f0k45b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f0k45b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k45b_011_sure:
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
  for +h4: {Open.half(Open.rot(e4)) == False{} : Bool}
  for +h5: {Open.half(Open.rot(e5)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), Canon.fresh(f0k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k45b_011_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f0k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k45b_plant(), f0k45b_011_at0()}, f0k45b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k45b_011_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k45b_011_from0())

def f3k45b_011_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k45b_plant(), f0k45b_011_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f3k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k45b_plant()), f3k45b_start(_, OpenT.turned(False{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f3k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k45b_plant()), f3k45b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k45b_plant()), f3k45b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f3k45b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k45b_011_sure:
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
  for +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}
  for +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), Canon.fresh(f3k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k45b_011_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f3k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k45b_plant(), f0k45b_011_at0()}, f3k45b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k45b_flat(), f3k45b_011_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k45b_011_from0())

# ---- f0k45a_100: a leak after 237 ticks. e2 at 8, 1 starts with False{}, e7 at 7, 1 starts with False{}, e8 at 2, 1 starts with True{} ----

def f0k45a_100_at0() -> B.State:
  f0k45a_start(Open.turned(False{}), Open.turned(False{}), Open.turned(True{}))

def f0k45a_100_at45() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{3n, 3n, 0n, 11, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f0k45a_100_at90() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 5n, 0n, 16, 3n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [30n, 30n], 10n, True{}, False{}}

def f0k45a_100_at135() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{9n, 8n, 0n, 21, 3n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k45a_100_at180() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 3n, 0n, 8, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 26, 3n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 488552672}, 488552672, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [0n, 0n], 0n, True{}, False{}}

def f0k45a_100_at225() -> B.State:
  B.State{[B.Still{}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 7n, 1n, 13, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{10n, 10n, 0n, 31, 3n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [15n, 15n], 5n, True{}, False{}}

def f0k45a_100_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 12n, B.Live{f0k45a_plant(), f0k45a_100_at225()}))):
  {==}

def f0k45a_100_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45a_plant(), f0k45a_100_at180()}) == B.Live{f0k45a_plant(), f0k45a_100_at225()} : B.Live}:
  {==}

def f0k45a_100_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 12n), B.Live{f0k45a_plant(), f0k45a_100_at180()}))):
  Open.onward(45n, 12n, B.Live{f0k45a_plant(), f0k45a_100_at180()}, B.Live{f0k45a_plant(), f0k45a_100_at225()}, f0k45a_100_stage180(), f0k45a_100_from225())

def f0k45a_100_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45a_plant(), f0k45a_100_at135()}) == B.Live{f0k45a_plant(), f0k45a_100_at180()} : B.Live}:
  {==}

def f0k45a_100_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f0k45a_plant(), f0k45a_100_at135()}))):
  Open.onward(45n, Nat.add(45n, 12n), B.Live{f0k45a_plant(), f0k45a_100_at135()}, B.Live{f0k45a_plant(), f0k45a_100_at180()}, f0k45a_100_stage135(), f0k45a_100_from180())

def f0k45a_100_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45a_plant(), f0k45a_100_at90()}) == B.Live{f0k45a_plant(), f0k45a_100_at135()} : B.Live}:
  {==}

def f0k45a_100_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f0k45a_plant(), f0k45a_100_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f0k45a_plant(), f0k45a_100_at90()}, B.Live{f0k45a_plant(), f0k45a_100_at135()}, f0k45a_100_stage90(), f0k45a_100_from135())

def f0k45a_100_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45a_plant(), f0k45a_100_at45()}) == B.Live{f0k45a_plant(), f0k45a_100_at90()} : B.Live}:
  {==}

def f0k45a_100_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f0k45a_plant(), f0k45a_100_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f0k45a_plant(), f0k45a_100_at45()}, B.Live{f0k45a_plant(), f0k45a_100_at90()}, f0k45a_100_stage45(), f0k45a_100_from90())

def f0k45a_100_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45a_plant(), f0k45a_100_at0()}) == B.Live{f0k45a_plant(), f0k45a_100_at45()} : B.Live}:
  {==}

def f0k45a_100_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k45a_plant(), f0k45a_100_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f0k45a_plant(), f0k45a_100_at0()}, B.Live{f0k45a_plant(), f0k45a_100_at45()}, f0k45a_100_stage0(), f0k45a_100_from45())

def f0k45a_100_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h2: {Open.half(Open.rot(e2)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45a_plant(), f0k45a_100_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e2), False{}, h2) : {Blank.e_Live(Canon.fresh(f0k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45a_plant(), f0k45a_start(_, Open.turned(False{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f0k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45a_plant(), f0k45a_start(Blank.e_Cell(B.flips_of(Open.rot(e2))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f0k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45a_plant(), f0k45a_start(Blank.e_Cell(B.flips_of(Open.rot(e2))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f0k45a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k45a_100_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f0k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k45a_100_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8):
  Sure.open_sure(f0k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k45a_plant(), f0k45a_100_at0()}, f0k45a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k45a_100_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8), f0k45a_100_from0())

def f3k45a_100_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h2: {OpenT.half(Open.rot(e2)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k45a_plant(), f0k45a_100_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e2), False{}, h2) : {BlankN.e_Live(Canon.fresh(f3k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k45a_plant()), f3k45a_start(_, OpenT.turned(False{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f3k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k45a_plant()), f3k45a_start(BlankN.e_Cell(B.flips_of(Open.rot(e2))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f3k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k45a_plant()), f3k45a_start(BlankN.e_Cell(B.flips_of(Open.rot(e2))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f3k45a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k45a_100_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f3k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k45a_100_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8):
  Sure.turned_sure(f3k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k45a_plant(), f0k45a_100_at0()}, f3k45a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k45a_flat(), f3k45a_100_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8), f0k45a_100_from0())

# ---- f0k45b_101: a leak after 246 ticks. e1 at 8, 1 starts with True{}, e4 at 2, 1 starts with True{}, e5 at 7, 1 starts with False{} ----

def f0k45b_101_at0() -> B.State:
  f0k45b_start(Open.turned(True{}), Open.turned(True{}), Open.turned(False{}))

def f0k45b_101_at45() -> B.State:
  B.State{[B.Smelt{3n, 3n, 0n, 16, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f0k45b_101_at90() -> B.State:
  B.State{[B.Smelt{6n, 5n, 0n, 21, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 413390688}, 413390688, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [30n, 30n], 10n, True{}, False{}}

def f0k45b_101_at135() -> B.State:
  B.State{[B.Smelt{9n, 8n, 0n, 26, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 507343168}, 507343168, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k45b_101_at180() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 31, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{10n, 4n, 0n, 14, 0n}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 3n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [0n, 0n], 0n, True{}, False{}}

def f0k45b_101_at225() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 36, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 2n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{10n, 7n, 0n, 19, 2n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Coal{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [15n, 15n], 5n, True{}, False{}}

def f0k45b_101_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 21n, B.Live{f0k45b_plant(), f0k45b_101_at225()}))):
  {==}

def f0k45b_101_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45b_plant(), f0k45b_101_at180()}) == B.Live{f0k45b_plant(), f0k45b_101_at225()} : B.Live}:
  {==}

def f0k45b_101_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 21n), B.Live{f0k45b_plant(), f0k45b_101_at180()}))):
  Open.onward(45n, 21n, B.Live{f0k45b_plant(), f0k45b_101_at180()}, B.Live{f0k45b_plant(), f0k45b_101_at225()}, f0k45b_101_stage180(), f0k45b_101_from225())

def f0k45b_101_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45b_plant(), f0k45b_101_at135()}) == B.Live{f0k45b_plant(), f0k45b_101_at180()} : B.Live}:
  {==}

def f0k45b_101_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 21n)), B.Live{f0k45b_plant(), f0k45b_101_at135()}))):
  Open.onward(45n, Nat.add(45n, 21n), B.Live{f0k45b_plant(), f0k45b_101_at135()}, B.Live{f0k45b_plant(), f0k45b_101_at180()}, f0k45b_101_stage135(), f0k45b_101_from180())

def f0k45b_101_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45b_plant(), f0k45b_101_at90()}) == B.Live{f0k45b_plant(), f0k45b_101_at135()} : B.Live}:
  {==}

def f0k45b_101_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))), B.Live{f0k45b_plant(), f0k45b_101_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 21n)), B.Live{f0k45b_plant(), f0k45b_101_at90()}, B.Live{f0k45b_plant(), f0k45b_101_at135()}, f0k45b_101_stage90(), f0k45b_101_from135())

def f0k45b_101_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45b_plant(), f0k45b_101_at45()}) == B.Live{f0k45b_plant(), f0k45b_101_at90()} : B.Live}:
  {==}

def f0k45b_101_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n)))), B.Live{f0k45b_plant(), f0k45b_101_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))), B.Live{f0k45b_plant(), f0k45b_101_at45()}, B.Live{f0k45b_plant(), f0k45b_101_at90()}, f0k45b_101_stage45(), f0k45b_101_from90())

def f0k45b_101_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45b_plant(), f0k45b_101_at0()}) == B.Live{f0k45b_plant(), f0k45b_101_at45()} : B.Live}:
  {==}

def f0k45b_101_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k45b_plant(), f0k45b_101_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n)))), B.Live{f0k45b_plant(), f0k45b_101_at0()}, B.Live{f0k45b_plant(), f0k45b_101_at45()}, f0k45b_101_stage0(), f0k45b_101_from45())

def f0k45b_101_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45b_plant(), f0k45b_101_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f0k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45b_plant(), f0k45b_start(_, Open.turned(True{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f0k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45b_plant(), f0k45b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f0k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45b_plant(), f0k45b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f0k45b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k45b_101_sure:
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
  for +h4: {Open.half(Open.rot(e4)) == True{} : Bool}
  for +h5: {Open.half(Open.rot(e5)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), Canon.fresh(f0k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k45b_101_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f0k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k45b_plant(), f0k45b_101_at0()}, f0k45b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k45b_101_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k45b_101_from0())

def f3k45b_101_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k45b_plant(), f0k45b_101_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f3k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k45b_plant()), f3k45b_start(_, OpenT.turned(True{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f3k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k45b_plant()), f3k45b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f3k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k45b_plant()), f3k45b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f3k45b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k45b_101_sure:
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
  for +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}
  for +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), Canon.fresh(f3k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k45b_101_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f3k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k45b_plant(), f0k45b_101_at0()}, f3k45b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k45b_flat(), f3k45b_101_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k45b_101_from0())

# ---- f0k45a_110: a leak after 237 ticks. e2 at 8, 1 starts with False{}, e7 at 7, 1 starts with True{}, e8 at 2, 1 starts with True{} ----

def f0k45a_110_at0() -> B.State:
  f0k45a_start(Open.turned(False{}), Open.turned(True{}), Open.turned(True{}))

def f0k45a_110_at45() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{3n, 3n, 0n, 11, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f0k45a_110_at90() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 5n, 0n, 16, 3n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [30n, 30n], 10n, True{}, False{}}

def f0k45a_110_at135() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{9n, 8n, 0n, 21, 3n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k45a_110_at180() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 3n, 0n, 8, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 26, 3n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 488552672}, 488552672, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [0n, 0n], 0n, True{}, False{}}

def f0k45a_110_at225() -> B.State:
  B.State{[B.Still{}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 7n, 1n, 13, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{10n, 10n, 0n, 31, 3n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [15n, 15n], 5n, True{}, False{}}

def f0k45a_110_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 12n, B.Live{f0k45a_plant(), f0k45a_110_at225()}))):
  {==}

def f0k45a_110_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45a_plant(), f0k45a_110_at180()}) == B.Live{f0k45a_plant(), f0k45a_110_at225()} : B.Live}:
  {==}

def f0k45a_110_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 12n), B.Live{f0k45a_plant(), f0k45a_110_at180()}))):
  Open.onward(45n, 12n, B.Live{f0k45a_plant(), f0k45a_110_at180()}, B.Live{f0k45a_plant(), f0k45a_110_at225()}, f0k45a_110_stage180(), f0k45a_110_from225())

def f0k45a_110_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45a_plant(), f0k45a_110_at135()}) == B.Live{f0k45a_plant(), f0k45a_110_at180()} : B.Live}:
  {==}

def f0k45a_110_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f0k45a_plant(), f0k45a_110_at135()}))):
  Open.onward(45n, Nat.add(45n, 12n), B.Live{f0k45a_plant(), f0k45a_110_at135()}, B.Live{f0k45a_plant(), f0k45a_110_at180()}, f0k45a_110_stage135(), f0k45a_110_from180())

def f0k45a_110_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45a_plant(), f0k45a_110_at90()}) == B.Live{f0k45a_plant(), f0k45a_110_at135()} : B.Live}:
  {==}

def f0k45a_110_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f0k45a_plant(), f0k45a_110_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f0k45a_plant(), f0k45a_110_at90()}, B.Live{f0k45a_plant(), f0k45a_110_at135()}, f0k45a_110_stage90(), f0k45a_110_from135())

def f0k45a_110_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45a_plant(), f0k45a_110_at45()}) == B.Live{f0k45a_plant(), f0k45a_110_at90()} : B.Live}:
  {==}

def f0k45a_110_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f0k45a_plant(), f0k45a_110_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f0k45a_plant(), f0k45a_110_at45()}, B.Live{f0k45a_plant(), f0k45a_110_at90()}, f0k45a_110_stage45(), f0k45a_110_from90())

def f0k45a_110_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45a_plant(), f0k45a_110_at0()}) == B.Live{f0k45a_plant(), f0k45a_110_at45()} : B.Live}:
  {==}

def f0k45a_110_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k45a_plant(), f0k45a_110_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f0k45a_plant(), f0k45a_110_at0()}, B.Live{f0k45a_plant(), f0k45a_110_at45()}, f0k45a_110_stage0(), f0k45a_110_from45())

def f0k45a_110_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h2: {Open.half(Open.rot(e2)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45a_plant(), f0k45a_110_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e2), False{}, h2) : {Blank.e_Live(Canon.fresh(f0k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45a_plant(), f0k45a_start(_, Open.turned(True{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f0k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45a_plant(), f0k45a_start(Blank.e_Cell(B.flips_of(Open.rot(e2))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f0k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45a_plant(), f0k45a_start(Blank.e_Cell(B.flips_of(Open.rot(e2))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f0k45a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k45a_110_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f0k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k45a_110_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8):
  Sure.open_sure(f0k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k45a_plant(), f0k45a_110_at0()}, f0k45a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k45a_110_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8), f0k45a_110_from0())

def f3k45a_110_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h2: {OpenT.half(Open.rot(e2)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k45a_plant(), f0k45a_110_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e2), False{}, h2) : {BlankN.e_Live(Canon.fresh(f3k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k45a_plant()), f3k45a_start(_, OpenT.turned(True{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f3k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k45a_plant()), f3k45a_start(BlankN.e_Cell(B.flips_of(Open.rot(e2))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f3k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k45a_plant()), f3k45a_start(BlankN.e_Cell(B.flips_of(Open.rot(e2))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f3k45a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k45a_110_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f3k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k45a_110_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8):
  Sure.turned_sure(f3k45a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k45a_plant(), f0k45a_110_at0()}, f3k45a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k45a_flat(), f3k45a_110_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8), f0k45a_110_from0())

# ---- f0k45b_111: a leak after 246 ticks. e1 at 8, 1 starts with True{}, e4 at 2, 1 starts with True{}, e5 at 7, 1 starts with True{} ----

def f0k45b_111_at0() -> B.State:
  f0k45b_start(Open.turned(True{}), Open.turned(True{}), Open.turned(True{}))

def f0k45b_111_at45() -> B.State:
  B.State{[B.Smelt{3n, 3n, 0n, 16, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f0k45b_111_at90() -> B.State:
  B.State{[B.Smelt{6n, 5n, 0n, 21, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 413390688}, 413390688, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [30n, 30n], 10n, True{}, False{}}

def f0k45b_111_at135() -> B.State:
  B.State{[B.Smelt{9n, 8n, 0n, 26, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 507343168}, 507343168, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k45b_111_at180() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 31, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{10n, 4n, 0n, 14, 0n}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 3n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [0n, 0n], 0n, True{}, False{}}

def f0k45b_111_at225() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 36, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 2n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{10n, 7n, 0n, 19, 2n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Coal{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [15n, 15n], 5n, True{}, False{}}

def f0k45b_111_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 21n, B.Live{f0k45b_plant(), f0k45b_111_at225()}))):
  {==}

def f0k45b_111_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45b_plant(), f0k45b_111_at180()}) == B.Live{f0k45b_plant(), f0k45b_111_at225()} : B.Live}:
  {==}

def f0k45b_111_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 21n), B.Live{f0k45b_plant(), f0k45b_111_at180()}))):
  Open.onward(45n, 21n, B.Live{f0k45b_plant(), f0k45b_111_at180()}, B.Live{f0k45b_plant(), f0k45b_111_at225()}, f0k45b_111_stage180(), f0k45b_111_from225())

def f0k45b_111_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45b_plant(), f0k45b_111_at135()}) == B.Live{f0k45b_plant(), f0k45b_111_at180()} : B.Live}:
  {==}

def f0k45b_111_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 21n)), B.Live{f0k45b_plant(), f0k45b_111_at135()}))):
  Open.onward(45n, Nat.add(45n, 21n), B.Live{f0k45b_plant(), f0k45b_111_at135()}, B.Live{f0k45b_plant(), f0k45b_111_at180()}, f0k45b_111_stage135(), f0k45b_111_from180())

def f0k45b_111_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45b_plant(), f0k45b_111_at90()}) == B.Live{f0k45b_plant(), f0k45b_111_at135()} : B.Live}:
  {==}

def f0k45b_111_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))), B.Live{f0k45b_plant(), f0k45b_111_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 21n)), B.Live{f0k45b_plant(), f0k45b_111_at90()}, B.Live{f0k45b_plant(), f0k45b_111_at135()}, f0k45b_111_stage90(), f0k45b_111_from135())

def f0k45b_111_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45b_plant(), f0k45b_111_at45()}) == B.Live{f0k45b_plant(), f0k45b_111_at90()} : B.Live}:
  {==}

def f0k45b_111_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n)))), B.Live{f0k45b_plant(), f0k45b_111_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))), B.Live{f0k45b_plant(), f0k45b_111_at45()}, B.Live{f0k45b_plant(), f0k45b_111_at90()}, f0k45b_111_stage45(), f0k45b_111_from90())

def f0k45b_111_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k45b_plant(), f0k45b_111_at0()}) == B.Live{f0k45b_plant(), f0k45b_111_at45()} : B.Live}:
  {==}

def f0k45b_111_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k45b_plant(), f0k45b_111_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n)))), B.Live{f0k45b_plant(), f0k45b_111_at0()}, B.Live{f0k45b_plant(), f0k45b_111_at45()}, f0k45b_111_stage0(), f0k45b_111_from45())

def f0k45b_111_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45b_plant(), f0k45b_111_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f0k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45b_plant(), f0k45b_start(_, Open.turned(True{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f0k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45b_plant(), f0k45b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k45b_plant(), f0k45b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f0k45b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k45b_111_sure:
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
  for +h4: {Open.half(Open.rot(e4)) == True{} : Bool}
  for +h5: {Open.half(Open.rot(e5)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), Canon.fresh(f0k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k45b_111_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f0k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k45b_plant(), f0k45b_111_at0()}, f0k45b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k45b_111_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k45b_111_from0())

def f3k45b_111_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k45b_plant(), f0k45b_111_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f3k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k45b_plant()), f3k45b_start(_, OpenT.turned(True{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f3k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k45b_plant()), f3k45b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k45b_plant()), f3k45b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f3k45b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k45b_111_sure:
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
  for +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}
  for +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), Canon.fresh(f3k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k45b_111_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f3k45b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k45b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k45b_plant(), f0k45b_111_at0()}, f3k45b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k45b_flat(), f3k45b_111_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k45b_111_from0())
