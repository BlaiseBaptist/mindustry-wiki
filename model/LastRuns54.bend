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

# ==== f1k56a: F1 K56 30 B GateUnder-End-Hub-Inert-GateOver-Link ====

def f1k56a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, True{}, B.bool_at(o, 4n), True{}, True{}, B.bool_at(o, 7n), B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f1k56a_plant() -> B.Plant:
  B.Plant{[B.Gate{B.Under{}, None{}, B.Four{Some{6n}, Some{9n}, Some{3n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{9n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{4n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{1n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Hub{[B.Way{1n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{10n, Game.South{}}]}, B.Gate{B.Over{}, None{}, B.Four{Some{7n}, Some{2n}, Some{5n}, Some{11n}}}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{0n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{6n, Game.East{}}]}, B.Track{43003360, False{}, Game.North{}, Some{7n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{8n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}]}

def f1k56a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 8n, 0n, e0), Open.tile(B.Smelter{}, 4n, 0n, e1), Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e2), Open.tile(B.Smelter{}, 6n, 0n, e3), Open.tile(B.Node{}, 3n, 1n, e4), Open.tile(B.Smelter{}, 0n, 0n, e5), Open.tile(B.Smelter{}, 9n, 0n, e6), Open.tile(B.Router{}, 3n, 0n, e7), Open.tile(B.Overflow{}, 2n, 0n, e8), Open.phase(8n, 1n, None{}, e9)]}, [P.Inlet{3n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}], [Game.Link{3n, 1n}]}

def f1k56a_start(+c0: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f1k56a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k56a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k56a_plant(), f1k56a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f2k56a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 0n, 2n, e0), Open.tile(B.Smelter{}, 0n, 5n, e1), Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e2), Open.tile(B.Smelter{}, 0n, 3n, e3), Open.tile(B.Node{}, 1n, 7n, e4), Open.tile(B.Smelter{}, 0n, 9n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Router{}, 0n, 7n, e7), Open.tile(B.Overflow{}, 0n, 8n, e8), Open.phase(1n, 2n, None{}, e9)]}, [P.Inlet{0n, 7n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 8n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}], [Game.Link{1n, 7n}]}

def f2k56a_start(+c0: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f2k56a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k56a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k56a_plant()), f2k56a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f1k56a_flat() -> M.Yes(Turn.flat_plant(f1k56a_plant())):
  {==}

# ---- f1k56a_00: a leak after 157 ticks. e0 at 8, 0 starts with False{}, e8 at 2, 0 starts with False{} ----

def f1k56a_00_at0() -> B.State:
  f1k56a_start(Open.turned(False{}), Open.turned(False{}))

def f1k56a_00_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{4n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 1n, 0n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f1k56a_00_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 6n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 10n, False{}, 7n, 1n, 0n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f1k56a_00_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 10n, False{}, 4n, 1n, 0n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 494404448, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Coal{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [105n, 45n], 15n, True{}, False{}}

def f1k56a_00_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k56a_plant(), f1k56a_00_at135()}))):
  {==}

def f1k56a_00_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k56a_plant(), f1k56a_00_at90()}) == B.Live{f1k56a_plant(), f1k56a_00_at135()} : B.Live}:
  {==}

def f1k56a_00_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k56a_plant(), f1k56a_00_at90()}))):
  Open.onward(45n, 22n, B.Live{f1k56a_plant(), f1k56a_00_at90()}, B.Live{f1k56a_plant(), f1k56a_00_at135()}, f1k56a_00_stage90(), f1k56a_00_from135())

def f1k56a_00_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k56a_plant(), f1k56a_00_at45()}) == B.Live{f1k56a_plant(), f1k56a_00_at90()} : B.Live}:
  {==}

def f1k56a_00_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k56a_plant(), f1k56a_00_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k56a_plant(), f1k56a_00_at45()}, B.Live{f1k56a_plant(), f1k56a_00_at90()}, f1k56a_00_stage45(), f1k56a_00_from90())

def f1k56a_00_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k56a_plant(), f1k56a_00_at0()}) == B.Live{f1k56a_plant(), f1k56a_00_at45()} : B.Live}:
  {==}

def f1k56a_00_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k56a_plant(), f1k56a_00_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k56a_plant(), f1k56a_00_at0()}, B.Live{f1k56a_plant(), f1k56a_00_at45()}, f1k56a_00_stage0(), f1k56a_00_from45())

def f1k56a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k56a_plant(), f1k56a_00_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f1k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k56a_plant(), f1k56a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f1k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k56a_plant(), f1k56a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f1k56a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k56a_00_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f1k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k56a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f1k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k56a_plant(), f1k56a_00_at0()}, f1k56a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k56a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k56a_00_from0())

def f2k56a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k56a_plant(), f1k56a_00_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f2k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k56a_plant()), f2k56a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f2k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k56a_plant()), f2k56a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f2k56a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k56a_00_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f2k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k56a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f2k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k56a_plant(), f1k56a_00_at0()}, f2k56a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k56a_flat(), f2k56a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k56a_00_from0())

# ---- f1k56a_01: a leak after 157 ticks. e0 at 8, 0 starts with False{}, e8 at 2, 0 starts with True{} ----

def f1k56a_01_at0() -> B.State:
  f1k56a_start(Open.turned(False{}), Open.turned(True{}))

def f1k56a_01_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{4n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 1n, 0n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f1k56a_01_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 6n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 10n, False{}, 7n, 1n, 0n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f1k56a_01_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 10n, False{}, 4n, 1n, 0n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 494404448, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Coal{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [105n, 45n], 15n, True{}, False{}}

def f1k56a_01_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k56a_plant(), f1k56a_01_at135()}))):
  {==}

def f1k56a_01_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k56a_plant(), f1k56a_01_at90()}) == B.Live{f1k56a_plant(), f1k56a_01_at135()} : B.Live}:
  {==}

def f1k56a_01_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k56a_plant(), f1k56a_01_at90()}))):
  Open.onward(45n, 22n, B.Live{f1k56a_plant(), f1k56a_01_at90()}, B.Live{f1k56a_plant(), f1k56a_01_at135()}, f1k56a_01_stage90(), f1k56a_01_from135())

def f1k56a_01_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k56a_plant(), f1k56a_01_at45()}) == B.Live{f1k56a_plant(), f1k56a_01_at90()} : B.Live}:
  {==}

def f1k56a_01_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k56a_plant(), f1k56a_01_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k56a_plant(), f1k56a_01_at45()}, B.Live{f1k56a_plant(), f1k56a_01_at90()}, f1k56a_01_stage45(), f1k56a_01_from90())

def f1k56a_01_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k56a_plant(), f1k56a_01_at0()}) == B.Live{f1k56a_plant(), f1k56a_01_at45()} : B.Live}:
  {==}

def f1k56a_01_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k56a_plant(), f1k56a_01_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k56a_plant(), f1k56a_01_at0()}, B.Live{f1k56a_plant(), f1k56a_01_at45()}, f1k56a_01_stage0(), f1k56a_01_from45())

def f1k56a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k56a_plant(), f1k56a_01_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f1k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k56a_plant(), f1k56a_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f1k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k56a_plant(), f1k56a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f1k56a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k56a_01_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f1k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k56a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f1k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k56a_plant(), f1k56a_01_at0()}, f1k56a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k56a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k56a_01_from0())

def f2k56a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k56a_plant(), f1k56a_01_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f2k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k56a_plant()), f2k56a_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f2k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k56a_plant()), f2k56a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f2k56a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k56a_01_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f2k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k56a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f2k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k56a_plant(), f1k56a_01_at0()}, f2k56a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k56a_flat(), f2k56a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k56a_01_from0())

# ---- f1k56a_10: a leak after 157 ticks. e0 at 8, 0 starts with True{}, e8 at 2, 0 starts with False{} ----

def f1k56a_10_at0() -> B.State:
  f1k56a_start(Open.turned(True{}), Open.turned(False{}))

def f1k56a_10_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 1n, 0n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f1k56a_10_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 6n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{4n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 10n, False{}, 7n, 1n, 0n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f1k56a_10_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 10n, False{}, 4n, 1n, 0n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 494404448, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Coal{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [105n, 45n], 15n, True{}, False{}}

def f1k56a_10_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k56a_plant(), f1k56a_10_at135()}))):
  {==}

def f1k56a_10_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k56a_plant(), f1k56a_10_at90()}) == B.Live{f1k56a_plant(), f1k56a_10_at135()} : B.Live}:
  {==}

def f1k56a_10_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k56a_plant(), f1k56a_10_at90()}))):
  Open.onward(45n, 22n, B.Live{f1k56a_plant(), f1k56a_10_at90()}, B.Live{f1k56a_plant(), f1k56a_10_at135()}, f1k56a_10_stage90(), f1k56a_10_from135())

def f1k56a_10_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k56a_plant(), f1k56a_10_at45()}) == B.Live{f1k56a_plant(), f1k56a_10_at90()} : B.Live}:
  {==}

def f1k56a_10_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k56a_plant(), f1k56a_10_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k56a_plant(), f1k56a_10_at45()}, B.Live{f1k56a_plant(), f1k56a_10_at90()}, f1k56a_10_stage45(), f1k56a_10_from90())

def f1k56a_10_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k56a_plant(), f1k56a_10_at0()}) == B.Live{f1k56a_plant(), f1k56a_10_at45()} : B.Live}:
  {==}

def f1k56a_10_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k56a_plant(), f1k56a_10_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k56a_plant(), f1k56a_10_at0()}, B.Live{f1k56a_plant(), f1k56a_10_at45()}, f1k56a_10_stage0(), f1k56a_10_from45())

def f1k56a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k56a_plant(), f1k56a_10_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f1k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k56a_plant(), f1k56a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f1k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k56a_plant(), f1k56a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f1k56a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k56a_10_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f1k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k56a_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f1k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k56a_plant(), f1k56a_10_at0()}, f1k56a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k56a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k56a_10_from0())

def f2k56a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k56a_plant(), f1k56a_10_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f2k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k56a_plant()), f2k56a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f2k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k56a_plant()), f2k56a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f2k56a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k56a_10_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f2k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k56a_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f2k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k56a_plant(), f1k56a_10_at0()}, f2k56a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k56a_flat(), f2k56a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k56a_10_from0())

# ---- f1k56a_11: a leak after 157 ticks. e0 at 8, 0 starts with True{}, e8 at 2, 0 starts with True{} ----

def f1k56a_11_at0() -> B.State:
  f1k56a_start(Open.turned(True{}), Open.turned(True{}))

def f1k56a_11_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 1n, 0n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f1k56a_11_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 6n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{4n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 10n, False{}, 7n, 1n, 0n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f1k56a_11_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 10n, False{}, 4n, 1n, 0n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 494404448, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Coal{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [105n, 45n], 15n, True{}, False{}}

def f1k56a_11_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k56a_plant(), f1k56a_11_at135()}))):
  {==}

def f1k56a_11_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k56a_plant(), f1k56a_11_at90()}) == B.Live{f1k56a_plant(), f1k56a_11_at135()} : B.Live}:
  {==}

def f1k56a_11_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k56a_plant(), f1k56a_11_at90()}))):
  Open.onward(45n, 22n, B.Live{f1k56a_plant(), f1k56a_11_at90()}, B.Live{f1k56a_plant(), f1k56a_11_at135()}, f1k56a_11_stage90(), f1k56a_11_from135())

def f1k56a_11_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k56a_plant(), f1k56a_11_at45()}) == B.Live{f1k56a_plant(), f1k56a_11_at90()} : B.Live}:
  {==}

def f1k56a_11_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k56a_plant(), f1k56a_11_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k56a_plant(), f1k56a_11_at45()}, B.Live{f1k56a_plant(), f1k56a_11_at90()}, f1k56a_11_stage45(), f1k56a_11_from90())

def f1k56a_11_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k56a_plant(), f1k56a_11_at0()}) == B.Live{f1k56a_plant(), f1k56a_11_at45()} : B.Live}:
  {==}

def f1k56a_11_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k56a_plant(), f1k56a_11_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k56a_plant(), f1k56a_11_at0()}, B.Live{f1k56a_plant(), f1k56a_11_at45()}, f1k56a_11_stage0(), f1k56a_11_from45())

def f1k56a_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k56a_plant(), f1k56a_11_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f1k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k56a_plant(), f1k56a_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f1k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k56a_plant(), f1k56a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f1k56a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k56a_11_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f1k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k56a_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f1k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k56a_plant(), f1k56a_11_at0()}, f1k56a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k56a_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k56a_11_from0())

def f2k56a_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k56a_plant(), f1k56a_11_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f2k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k56a_plant()), f2k56a_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f2k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k56a_plant()), f2k56a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f2k56a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k56a_11_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f2k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k56a_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f2k56a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k56a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k56a_plant(), f1k56a_11_at0()}, f2k56a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k56a_flat(), f2k56a_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k56a_11_from0())

# ==== f1k57a: F1 K57 30 B GateUnder-End-Hub-Inert-GateUnder-Link ====

def f1k57a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, B.bool_at(o, 1n), True{}, True{}, True{}, B.bool_at(o, 5n), True{}, B.bool_at(o, 7n), True{}, B.bool_at(o, 9n), B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f1k57a_plant() -> B.Plant:
  B.Plant{[B.Span{True{}, True{}, Some{B.Way{6n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{4n, Game.West{}}, B.Way{5n, Game.South{}}, B.Way{9n, Game.East{}}]}, B.Hub{[B.Way{2n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{9n, Game.North{}}, B.Way{10n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.West{}}, B.Way{7n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{5n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{1n}, Some{0n}, Some{4n}, Some{11n}}}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{3n, Game.East{}}, B.Way{7n, Game.South{}}, B.Way{8n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{6n}, Some{8n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.West{}}, B.Way{6n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Fixed{}, B.Track{43003360, False{}, Game.North{}, Some{1n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{5n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}]}

def f1k57a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e0), Open.tile(B.Router{}, 3n, 0n, e1), Open.tile(B.Smelter{}, 4n, 0n, e2), Open.tile(B.Smelter{}, 9n, 0n, e3), Open.tile(B.Smelter{}, 0n, 0n, e4), Open.tile(B.Underflow{}, 2n, 0n, e5), Open.phase(8n, 1n, None{}, e6), Open.tile(B.Underflow{}, 8n, 0n, e7), Open.tile(B.Smelter{}, 6n, 0n, e8), Open.tile(B.Node{}, 3n, 1n, e9)]}, [P.Inlet{3n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}], [Game.Link{3n, 1n}]}

def f1k57a_start(+c5: B.Cell, +c7: B.Cell) -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c7, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f1k57a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k57a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k57a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k57a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k57a_plant(), f1k57a_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), Blank.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f2k57a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e0), Open.tile(B.Router{}, 0n, 7n, e1), Open.tile(B.Smelter{}, 0n, 5n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.tile(B.Smelter{}, 0n, 9n, e4), Open.tile(B.Underflow{}, 0n, 8n, e5), Open.phase(1n, 2n, None{}, e6), Open.tile(B.Underflow{}, 0n, 2n, e7), Open.tile(B.Smelter{}, 0n, 3n, e8), Open.tile(B.Node{}, 1n, 7n, e9)]}, [P.Inlet{0n, 7n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 8n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}], [Game.Link{1n, 7n}]}

def f2k57a_start(+c5: B.Cell, +c7: B.Cell) -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c7, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f2k57a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k57a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k57a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k57a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k57a_plant()), f2k57a_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), BlankN.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f1k57a_flat() -> M.Yes(Turn.flat_plant(f1k57a_plant())):
  {==}

# ---- f1k57a_00: a leak after 243 ticks. e5 at 2, 0 starts with False{}, e7 at 8, 0 starts with False{} ----

def f1k57a_00_at0() -> B.State:
  f1k57a_start(Open.turned(False{}), Open.turned(False{}))

def f1k57a_00_at45() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Held{Some{M.Coal{}}, 5n, False{}, 0n, 1n, 0n, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f1k57a_00_at90() -> B.State:
  B.State{[B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Held{Some{M.Sand{}}, 10n, False{}, 7n, 1n, 1n, 0n}, B.Smelt{0n, 4n, 1n, 0, 0n}, B.Smelt{2n, 4n, 0n, 11, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f1k57a_00_at135() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Held{Some{M.Sand{}}, 10n, False{}, 1n, 1n, 1n, 2n}, B.Smelt{1n, 7n, 0n, 3, 1n}, B.Smelt{6n, 5n, 0n, 16, 2n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 365394368, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 319438208, M.Silicon{}, 104689808}, 104689808, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 15n, 12n], [273n, 45n], 15n, True{}, False{}}

def f1k57a_00_at180() -> B.State:
  B.State{[B.Stock{0n, 0n, 1n, M.Silicon{}, 0n, [], 1n, True{}}, B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 1n, 1n, 2n}, B.Smelt{1n, 8n, 0n, 8, 1n}, B.Smelt{10n, 6n, 0n, 21, 2n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 413390688}, 413390688, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 15n, 12n], [300n, 0n], 0n, True{}, False{}}

def f1k57a_00_at225() -> B.State:
  B.State{[B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Held{Some{M.Silicon{}}, 2n, False{}, 5n, 1n, 2n, 2n}, B.Smelt{0n, 9n, 0n, 0, 1n}, B.Smelt{10n, 6n, 0n, 26, 2n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 2n, 0n, 25, 0n}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Coal{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 15n, 12n], [284n, 15n], 5n, True{}, False{}}

def f1k57a_00_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 18n, B.Live{f1k57a_plant(), f1k57a_00_at225()}))):
  {==}

def f1k57a_00_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k57a_plant(), f1k57a_00_at180()}) == B.Live{f1k57a_plant(), f1k57a_00_at225()} : B.Live}:
  {==}

def f1k57a_00_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 18n), B.Live{f1k57a_plant(), f1k57a_00_at180()}))):
  Open.onward(45n, 18n, B.Live{f1k57a_plant(), f1k57a_00_at180()}, B.Live{f1k57a_plant(), f1k57a_00_at225()}, f1k57a_00_stage180(), f1k57a_00_from225())

def f1k57a_00_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k57a_plant(), f1k57a_00_at135()}) == B.Live{f1k57a_plant(), f1k57a_00_at180()} : B.Live}:
  {==}

def f1k57a_00_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 18n)), B.Live{f1k57a_plant(), f1k57a_00_at135()}))):
  Open.onward(45n, Nat.add(45n, 18n), B.Live{f1k57a_plant(), f1k57a_00_at135()}, B.Live{f1k57a_plant(), f1k57a_00_at180()}, f1k57a_00_stage135(), f1k57a_00_from180())

def f1k57a_00_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k57a_plant(), f1k57a_00_at90()}) == B.Live{f1k57a_plant(), f1k57a_00_at135()} : B.Live}:
  {==}

def f1k57a_00_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))), B.Live{f1k57a_plant(), f1k57a_00_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 18n)), B.Live{f1k57a_plant(), f1k57a_00_at90()}, B.Live{f1k57a_plant(), f1k57a_00_at135()}, f1k57a_00_stage90(), f1k57a_00_from135())

def f1k57a_00_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k57a_plant(), f1k57a_00_at45()}) == B.Live{f1k57a_plant(), f1k57a_00_at90()} : B.Live}:
  {==}

def f1k57a_00_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n)))), B.Live{f1k57a_plant(), f1k57a_00_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))), B.Live{f1k57a_plant(), f1k57a_00_at45()}, B.Live{f1k57a_plant(), f1k57a_00_at90()}, f1k57a_00_stage45(), f1k57a_00_from90())

def f1k57a_00_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k57a_plant(), f1k57a_00_at0()}) == B.Live{f1k57a_plant(), f1k57a_00_at45()} : B.Live}:
  {==}

def f1k57a_00_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))))), B.Live{f1k57a_plant(), f1k57a_00_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n)))), B.Live{f1k57a_plant(), f1k57a_00_at0()}, B.Live{f1k57a_plant(), f1k57a_00_at45()}, f1k57a_00_stage0(), f1k57a_00_from45())

def f1k57a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k57a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k57a_plant(), f1k57a_00_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f1k57a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k57a_plant(), f1k57a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f1k57a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k57a_plant(), f1k57a_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f1k57a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k57a_00_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))))), Canon.fresh(f1k57a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k57a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7):
  Sure.open_sure(f1k57a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))))), B.Live{f1k57a_plant(), f1k57a_00_at0()}, f1k57a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k57a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f1k57a_00_from0())

def f2k57a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k57a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k57a_plant(), f1k57a_00_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f2k57a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k57a_plant()), f2k57a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f2k57a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k57a_plant()), f2k57a_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f2k57a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k57a_00_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))))), Canon.fresh(f2k57a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k57a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7):
  Sure.turned_sure(f2k57a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))))), B.Live{f1k57a_plant(), f1k57a_00_at0()}, f2k57a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k57a_flat(), f2k57a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f1k57a_00_from0())

# ---- f1k57a_01: a leak after 243 ticks. e5 at 2, 0 starts with True{}, e7 at 8, 0 starts with False{} ----

def f1k57a_01_at0() -> B.State:
  f1k57a_start(Open.turned(True{}), Open.turned(False{}))

def f1k57a_01_at45() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Held{Some{M.Coal{}}, 5n, False{}, 0n, 1n, 0n, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f1k57a_01_at90() -> B.State:
  B.State{[B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Held{Some{M.Sand{}}, 10n, False{}, 7n, 1n, 1n, 0n}, B.Smelt{0n, 4n, 1n, 0, 0n}, B.Smelt{2n, 4n, 0n, 11, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f1k57a_01_at135() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Held{Some{M.Sand{}}, 10n, False{}, 1n, 1n, 1n, 2n}, B.Smelt{1n, 7n, 0n, 3, 1n}, B.Smelt{6n, 5n, 0n, 16, 2n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 365394368, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 319438208, M.Silicon{}, 104689808}, 104689808, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 15n, 12n], [273n, 45n], 15n, True{}, False{}}

def f1k57a_01_at180() -> B.State:
  B.State{[B.Stock{0n, 0n, 1n, M.Silicon{}, 0n, [], 1n, True{}}, B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 1n, 1n, 2n}, B.Smelt{1n, 8n, 0n, 8, 1n}, B.Smelt{10n, 6n, 0n, 21, 2n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 413390688}, 413390688, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 15n, 12n], [300n, 0n], 0n, True{}, False{}}

def f1k57a_01_at225() -> B.State:
  B.State{[B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Held{Some{M.Silicon{}}, 2n, False{}, 5n, 1n, 2n, 2n}, B.Smelt{0n, 9n, 0n, 0, 1n}, B.Smelt{10n, 6n, 0n, 26, 2n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 2n, 0n, 25, 0n}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Coal{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 15n, 12n], [284n, 15n], 5n, True{}, False{}}

def f1k57a_01_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 18n, B.Live{f1k57a_plant(), f1k57a_01_at225()}))):
  {==}

def f1k57a_01_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k57a_plant(), f1k57a_01_at180()}) == B.Live{f1k57a_plant(), f1k57a_01_at225()} : B.Live}:
  {==}

def f1k57a_01_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 18n), B.Live{f1k57a_plant(), f1k57a_01_at180()}))):
  Open.onward(45n, 18n, B.Live{f1k57a_plant(), f1k57a_01_at180()}, B.Live{f1k57a_plant(), f1k57a_01_at225()}, f1k57a_01_stage180(), f1k57a_01_from225())

def f1k57a_01_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k57a_plant(), f1k57a_01_at135()}) == B.Live{f1k57a_plant(), f1k57a_01_at180()} : B.Live}:
  {==}

def f1k57a_01_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 18n)), B.Live{f1k57a_plant(), f1k57a_01_at135()}))):
  Open.onward(45n, Nat.add(45n, 18n), B.Live{f1k57a_plant(), f1k57a_01_at135()}, B.Live{f1k57a_plant(), f1k57a_01_at180()}, f1k57a_01_stage135(), f1k57a_01_from180())

def f1k57a_01_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k57a_plant(), f1k57a_01_at90()}) == B.Live{f1k57a_plant(), f1k57a_01_at135()} : B.Live}:
  {==}

def f1k57a_01_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))), B.Live{f1k57a_plant(), f1k57a_01_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 18n)), B.Live{f1k57a_plant(), f1k57a_01_at90()}, B.Live{f1k57a_plant(), f1k57a_01_at135()}, f1k57a_01_stage90(), f1k57a_01_from135())

def f1k57a_01_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k57a_plant(), f1k57a_01_at45()}) == B.Live{f1k57a_plant(), f1k57a_01_at90()} : B.Live}:
  {==}

def f1k57a_01_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n)))), B.Live{f1k57a_plant(), f1k57a_01_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))), B.Live{f1k57a_plant(), f1k57a_01_at45()}, B.Live{f1k57a_plant(), f1k57a_01_at90()}, f1k57a_01_stage45(), f1k57a_01_from90())

def f1k57a_01_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k57a_plant(), f1k57a_01_at0()}) == B.Live{f1k57a_plant(), f1k57a_01_at45()} : B.Live}:
  {==}

def f1k57a_01_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))))), B.Live{f1k57a_plant(), f1k57a_01_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n)))), B.Live{f1k57a_plant(), f1k57a_01_at0()}, B.Live{f1k57a_plant(), f1k57a_01_at45()}, f1k57a_01_stage0(), f1k57a_01_from45())

def f1k57a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k57a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k57a_plant(), f1k57a_01_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k57a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k57a_plant(), f1k57a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f1k57a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k57a_plant(), f1k57a_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f1k57a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k57a_01_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))))), Canon.fresh(f1k57a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k57a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7):
  Sure.open_sure(f1k57a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))))), B.Live{f1k57a_plant(), f1k57a_01_at0()}, f1k57a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k57a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f1k57a_01_from0())

def f2k57a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k57a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k57a_plant(), f1k57a_01_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k57a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k57a_plant()), f2k57a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f2k57a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k57a_plant()), f2k57a_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f2k57a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k57a_01_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))))), Canon.fresh(f2k57a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k57a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7):
  Sure.turned_sure(f2k57a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))))), B.Live{f1k57a_plant(), f1k57a_01_at0()}, f2k57a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k57a_flat(), f2k57a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f1k57a_01_from0())

# ==== f1k57b: F1 K57 30 B GateUnder-End-Hub-Inert-GateUnder-Link ====

def f1k57b_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, True{}, True{}, B.bool_at(o, 5n), True{}, B.bool_at(o, 7n), True{}, B.bool_at(o, 9n), B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f1k57b_plant() -> B.Plant:
  B.Plant{[B.Hub{[B.Way{4n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{9n, Game.North{}}, B.Way{10n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{8n}, Some{2n}, Some{12n}}}, B.Span{True{}, True{}, Some{B.Way{8n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.West{}}, B.Way{7n, Game.South{}}, B.Way{9n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{0n}, Some{6n}, Some{1n}, Some{11n}}}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{5n, Game.South{}}]}, B.Fixed{}, B.Track{43003360, False{}, Game.North{}, Some{0n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{7n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}]}

def f1k57b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 3n, 0n, e0), Open.tile(B.Smelter{}, 0n, 0n, e1), Open.tile(B.Smelter{}, 6n, 0n, e2), Open.tile(B.Smelter{}, 9n, 0n, e3), Open.tile(B.Smelter{}, 4n, 0n, e4), Open.tile(B.Underflow{}, 8n, 0n, e5), Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e6), Open.tile(B.Underflow{}, 2n, 0n, e7), Open.phase(8n, 1n, None{}, e8), Open.tile(B.Node{}, 3n, 1n, e9)]}, [P.Inlet{3n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}], [Game.Link{3n, 1n}]}

def f1k57b_start(+c5: B.Cell, +c7: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c7, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f1k57b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k57b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k57b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k57b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k57b_plant(), f1k57b_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), Blank.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f2k57b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 0n, 7n, e0), Open.tile(B.Smelter{}, 0n, 9n, e1), Open.tile(B.Smelter{}, 0n, 3n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.tile(B.Smelter{}, 0n, 5n, e4), Open.tile(B.Underflow{}, 0n, 2n, e5), Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e6), Open.tile(B.Underflow{}, 0n, 8n, e7), Open.phase(1n, 2n, None{}, e8), Open.tile(B.Node{}, 1n, 7n, e9)]}, [P.Inlet{0n, 7n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 8n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}], [Game.Link{1n, 7n}]}

def f2k57b_start(+c5: B.Cell, +c7: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c7, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f2k57b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k57b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k57b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k57b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k57b_plant()), f2k57b_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), BlankN.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f1k57b_flat() -> M.Yes(Turn.flat_plant(f1k57b_plant())):
  {==}

# ---- f1k57b_10: a leak after 249 ticks. e5 at 8, 0 starts with True{}, e7 at 2, 0 starts with False{} ----

def f1k57b_10_at0() -> B.State:
  f1k57b_start(Open.turned(True{}), Open.turned(False{}))

def f1k57b_10_at45() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 7n, False{}, 0n, 1n, 0n, 0n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f1k57b_10_at90() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 7n, 1n, 1n, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{2n, 3n, 0n, 11, 0n}, B.Smelt{0n, 4n, 1n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f1k57b_10_at135() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 1n, 1n, 1n, 2n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 2n, 0n, 34, 0n}, B.Smelt{7n, 4n, 0n, 16, 1n}, B.Smelt{1n, 7n, 0n, 3, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 365394368, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 319438208, M.Silicon{}, 104689808}, 104689808, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 15n, 12n], [273n, 45n], 15n, True{}, False{}}

def f1k57b_10_at180() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 1n, 1n, 2n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{4n, 0n, 0n, 0, 2n}, B.Smelt{10n, 5n, 0n, 21, 1n}, B.Smelt{1n, 8n, 0n, 8, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 413390688}, 413390688, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 15n, 12n], [300n, 0n], 0n, True{}, False{}}

def f1k57b_10_at225() -> B.State:
  B.State{[B.Held{Some{M.Silicon{}}, 4n, False{}, 5n, 1n, 2n, 2n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{10n, 0n, 0n, 0, 2n}, B.Smelt{10n, 6n, 0n, 26, 1n}, B.Smelt{0n, 9n, 0n, 0, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Coal{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 15n, 12n], [284n, 15n], 5n, True{}, False{}}

def f1k57b_10_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k57b_plant(), f1k57b_10_at225()}))):
  {==}

def f1k57b_10_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k57b_plant(), f1k57b_10_at180()}) == B.Live{f1k57b_plant(), f1k57b_10_at225()} : B.Live}:
  {==}

def f1k57b_10_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k57b_plant(), f1k57b_10_at180()}))):
  Open.onward(45n, 24n, B.Live{f1k57b_plant(), f1k57b_10_at180()}, B.Live{f1k57b_plant(), f1k57b_10_at225()}, f1k57b_10_stage180(), f1k57b_10_from225())

def f1k57b_10_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k57b_plant(), f1k57b_10_at135()}) == B.Live{f1k57b_plant(), f1k57b_10_at180()} : B.Live}:
  {==}

def f1k57b_10_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k57b_plant(), f1k57b_10_at135()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k57b_plant(), f1k57b_10_at135()}, B.Live{f1k57b_plant(), f1k57b_10_at180()}, f1k57b_10_stage135(), f1k57b_10_from180())

def f1k57b_10_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k57b_plant(), f1k57b_10_at90()}) == B.Live{f1k57b_plant(), f1k57b_10_at135()} : B.Live}:
  {==}

def f1k57b_10_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k57b_plant(), f1k57b_10_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k57b_plant(), f1k57b_10_at90()}, B.Live{f1k57b_plant(), f1k57b_10_at135()}, f1k57b_10_stage90(), f1k57b_10_from135())

def f1k57b_10_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k57b_plant(), f1k57b_10_at45()}) == B.Live{f1k57b_plant(), f1k57b_10_at90()} : B.Live}:
  {==}

def f1k57b_10_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n)))), B.Live{f1k57b_plant(), f1k57b_10_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k57b_plant(), f1k57b_10_at45()}, B.Live{f1k57b_plant(), f1k57b_10_at90()}, f1k57b_10_stage45(), f1k57b_10_from90())

def f1k57b_10_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k57b_plant(), f1k57b_10_at0()}) == B.Live{f1k57b_plant(), f1k57b_10_at45()} : B.Live}:
  {==}

def f1k57b_10_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))))), B.Live{f1k57b_plant(), f1k57b_10_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n)))), B.Live{f1k57b_plant(), f1k57b_10_at0()}, B.Live{f1k57b_plant(), f1k57b_10_at45()}, f1k57b_10_stage0(), f1k57b_10_from45())

def f1k57b_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k57b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k57b_plant(), f1k57b_10_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k57b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k57b_plant(), f1k57b_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f1k57b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k57b_plant(), f1k57b_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f1k57b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k57b_10_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))))), Canon.fresh(f1k57b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57b_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k57b_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7):
  Sure.open_sure(f1k57b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))))), B.Live{f1k57b_plant(), f1k57b_10_at0()}, f1k57b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k57b_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f1k57b_10_from0())

def f2k57b_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k57b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k57b_plant(), f1k57b_10_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k57b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k57b_plant()), f2k57b_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f2k57b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k57b_plant()), f2k57b_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f2k57b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k57b_10_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))))), Canon.fresh(f2k57b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57b_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k57b_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7):
  Sure.turned_sure(f2k57b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))))), B.Live{f1k57b_plant(), f1k57b_10_at0()}, f2k57b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k57b_flat(), f2k57b_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f1k57b_10_from0())

# ---- f1k57b_11: a leak after 249 ticks. e5 at 8, 0 starts with True{}, e7 at 2, 0 starts with True{} ----

def f1k57b_11_at0() -> B.State:
  f1k57b_start(Open.turned(True{}), Open.turned(True{}))

def f1k57b_11_at45() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 7n, False{}, 0n, 1n, 0n, 0n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f1k57b_11_at90() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 7n, 1n, 1n, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{2n, 3n, 0n, 11, 0n}, B.Smelt{0n, 4n, 1n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f1k57b_11_at135() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 1n, 1n, 1n, 2n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 2n, 0n, 34, 0n}, B.Smelt{7n, 4n, 0n, 16, 1n}, B.Smelt{1n, 7n, 0n, 3, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 365394368, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 319438208, M.Silicon{}, 104689808}, 104689808, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 15n, 12n], [273n, 45n], 15n, True{}, False{}}

def f1k57b_11_at180() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 1n, 1n, 2n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{4n, 0n, 0n, 0, 2n}, B.Smelt{10n, 5n, 0n, 21, 1n}, B.Smelt{1n, 8n, 0n, 8, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 413390688}, 413390688, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 15n, 12n], [300n, 0n], 0n, True{}, False{}}

def f1k57b_11_at225() -> B.State:
  B.State{[B.Held{Some{M.Silicon{}}, 4n, False{}, 5n, 1n, 2n, 2n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{10n, 0n, 0n, 0, 2n}, B.Smelt{10n, 6n, 0n, 26, 1n}, B.Smelt{0n, 9n, 0n, 0, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Coal{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 15n, 12n], [284n, 15n], 5n, True{}, False{}}

def f1k57b_11_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k57b_plant(), f1k57b_11_at225()}))):
  {==}

def f1k57b_11_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k57b_plant(), f1k57b_11_at180()}) == B.Live{f1k57b_plant(), f1k57b_11_at225()} : B.Live}:
  {==}

def f1k57b_11_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k57b_plant(), f1k57b_11_at180()}))):
  Open.onward(45n, 24n, B.Live{f1k57b_plant(), f1k57b_11_at180()}, B.Live{f1k57b_plant(), f1k57b_11_at225()}, f1k57b_11_stage180(), f1k57b_11_from225())

def f1k57b_11_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k57b_plant(), f1k57b_11_at135()}) == B.Live{f1k57b_plant(), f1k57b_11_at180()} : B.Live}:
  {==}

def f1k57b_11_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k57b_plant(), f1k57b_11_at135()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k57b_plant(), f1k57b_11_at135()}, B.Live{f1k57b_plant(), f1k57b_11_at180()}, f1k57b_11_stage135(), f1k57b_11_from180())

def f1k57b_11_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k57b_plant(), f1k57b_11_at90()}) == B.Live{f1k57b_plant(), f1k57b_11_at135()} : B.Live}:
  {==}

def f1k57b_11_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k57b_plant(), f1k57b_11_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k57b_plant(), f1k57b_11_at90()}, B.Live{f1k57b_plant(), f1k57b_11_at135()}, f1k57b_11_stage90(), f1k57b_11_from135())

def f1k57b_11_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k57b_plant(), f1k57b_11_at45()}) == B.Live{f1k57b_plant(), f1k57b_11_at90()} : B.Live}:
  {==}

def f1k57b_11_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n)))), B.Live{f1k57b_plant(), f1k57b_11_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k57b_plant(), f1k57b_11_at45()}, B.Live{f1k57b_plant(), f1k57b_11_at90()}, f1k57b_11_stage45(), f1k57b_11_from90())

def f1k57b_11_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k57b_plant(), f1k57b_11_at0()}) == B.Live{f1k57b_plant(), f1k57b_11_at45()} : B.Live}:
  {==}

def f1k57b_11_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))))), B.Live{f1k57b_plant(), f1k57b_11_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n)))), B.Live{f1k57b_plant(), f1k57b_11_at0()}, B.Live{f1k57b_plant(), f1k57b_11_at45()}, f1k57b_11_stage0(), f1k57b_11_from45())

def f1k57b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k57b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k57b_plant(), f1k57b_11_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k57b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k57b_plant(), f1k57b_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f1k57b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k57b_plant(), f1k57b_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f1k57b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k57b_11_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))))), Canon.fresh(f1k57b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57b_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k57b_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7):
  Sure.open_sure(f1k57b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))))), B.Live{f1k57b_plant(), f1k57b_11_at0()}, f1k57b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k57b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f1k57b_11_from0())

def f2k57b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k57b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k57b_plant(), f1k57b_11_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k57b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k57b_plant()), f2k57b_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f2k57b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k57b_plant()), f2k57b_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f2k57b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k57b_11_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))))), Canon.fresh(f2k57b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57b_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k57b_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7):
  Sure.turned_sure(f2k57b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k57b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))))), B.Live{f1k57b_plant(), f1k57b_11_at0()}, f2k57b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k57b_flat(), f2k57b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f1k57b_11_from0())

# ==== f1k58a: F1 K58 31 B GateUnder-End-Hub-Inert-GateOver-Link ====

def f1k58a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, True{}, B.bool_at(o, 4n), True{}, True{}, B.bool_at(o, 7n), B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f1k58a_plant() -> B.Plant:
  B.Plant{[B.Gate{B.Under{}, None{}, B.Four{Some{6n}, Some{9n}, Some{3n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{9n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{4n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.South{}}, B.Way{13n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{1n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Hub{[B.Way{1n, Game.East{}}, B.Way{4n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{10n, Game.South{}}]}, B.Gate{B.Over{}, None{}, B.Four{Some{7n}, Some{2n}, Some{5n}, Some{11n}}}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{0n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{6n, Game.East{}}]}, B.Track{43003360, False{}, Game.North{}, Some{7n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{8n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 15n, M.Coal{}, Rate.Rate{11n, 59n}}]}

def f1k58a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 8n, 0n, e0), Open.tile(B.Smelter{}, 4n, 0n, e1), Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e2), Open.tile(B.Smelter{}, 6n, 0n, e3), Open.tile(B.Node{}, 3n, 1n, e4), Open.tile(B.Smelter{}, 0n, 0n, e5), Open.tile(B.Smelter{}, 9n, 0n, e6), Open.tile(B.Router{}, 3n, 0n, e7), Open.tile(B.Overflow{}, 2n, 0n, e8), Open.phase(8n, 1n, None{}, e9)]}, [P.Inlet{3n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}], [Game.Link{3n, 1n}]}

def f1k58a_start(+c0: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f1k58a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k58a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k58a_plant(), f1k58a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f2k58a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 0n, 2n, e0), Open.tile(B.Smelter{}, 0n, 5n, e1), Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e2), Open.tile(B.Smelter{}, 0n, 3n, e3), Open.tile(B.Node{}, 1n, 7n, e4), Open.tile(B.Smelter{}, 0n, 9n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Router{}, 0n, 7n, e7), Open.tile(B.Overflow{}, 0n, 8n, e8), Open.phase(1n, 2n, None{}, e9)]}, [P.Inlet{0n, 7n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 8n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}, P.Outlet{1n, 8n, Game.East{}}], [Game.Link{1n, 7n}]}

def f2k58a_start(+c0: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f2k58a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k58a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k58a_plant()), f2k58a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f1k58a_flat() -> M.Yes(Turn.flat_plant(f1k58a_plant())):
  {==}

# ---- f1k58a_00: a leak after 157 ticks. e0 at 8, 0 starts with False{}, e8 at 2, 0 starts with False{} ----

def f1k58a_00_at0() -> B.State:
  f1k58a_start(Open.turned(False{}), Open.turned(False{}))

def f1k58a_00_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{4n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 1n, 0n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [75n, 15n], 5n, True{}, False{}}

def f1k58a_00_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 6n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 10n, False{}, 7n, 1n, 0n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n], [90n, 30n], 10n, True{}, False{}}

def f1k58a_00_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 10n, False{}, 4n, 1n, 0n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 494404448, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Coal{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [105n, 45n], 15n, True{}, False{}}

def f1k58a_00_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k58a_plant(), f1k58a_00_at135()}))):
  {==}

def f1k58a_00_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k58a_plant(), f1k58a_00_at90()}) == B.Live{f1k58a_plant(), f1k58a_00_at135()} : B.Live}:
  {==}

def f1k58a_00_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k58a_plant(), f1k58a_00_at90()}))):
  Open.onward(45n, 22n, B.Live{f1k58a_plant(), f1k58a_00_at90()}, B.Live{f1k58a_plant(), f1k58a_00_at135()}, f1k58a_00_stage90(), f1k58a_00_from135())

def f1k58a_00_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k58a_plant(), f1k58a_00_at45()}) == B.Live{f1k58a_plant(), f1k58a_00_at90()} : B.Live}:
  {==}

def f1k58a_00_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k58a_plant(), f1k58a_00_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k58a_plant(), f1k58a_00_at45()}, B.Live{f1k58a_plant(), f1k58a_00_at90()}, f1k58a_00_stage45(), f1k58a_00_from90())

def f1k58a_00_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k58a_plant(), f1k58a_00_at0()}) == B.Live{f1k58a_plant(), f1k58a_00_at45()} : B.Live}:
  {==}

def f1k58a_00_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k58a_plant(), f1k58a_00_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k58a_plant(), f1k58a_00_at0()}, B.Live{f1k58a_plant(), f1k58a_00_at45()}, f1k58a_00_stage0(), f1k58a_00_from45())

def f1k58a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k58a_plant(), f1k58a_00_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f1k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k58a_plant(), f1k58a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f1k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k58a_plant(), f1k58a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f1k58a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k58a_00_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f1k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k58a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f1k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k58a_plant(), f1k58a_00_at0()}, f1k58a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k58a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k58a_00_from0())

def f2k58a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k58a_plant(), f1k58a_00_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f2k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k58a_plant()), f2k58a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f2k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k58a_plant()), f2k58a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f2k58a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k58a_00_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f2k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k58a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f2k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k58a_plant(), f1k58a_00_at0()}, f2k58a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k58a_flat(), f2k58a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k58a_00_from0())

# ---- f1k58a_01: a leak after 157 ticks. e0 at 8, 0 starts with False{}, e8 at 2, 0 starts with True{} ----

def f1k58a_01_at0() -> B.State:
  f1k58a_start(Open.turned(False{}), Open.turned(True{}))

def f1k58a_01_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{4n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 1n, 0n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [75n, 15n], 5n, True{}, False{}}

def f1k58a_01_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 6n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 10n, False{}, 7n, 1n, 0n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n], [90n, 30n], 10n, True{}, False{}}

def f1k58a_01_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 10n, False{}, 4n, 1n, 0n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 494404448, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Coal{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [105n, 45n], 15n, True{}, False{}}

def f1k58a_01_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k58a_plant(), f1k58a_01_at135()}))):
  {==}

def f1k58a_01_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k58a_plant(), f1k58a_01_at90()}) == B.Live{f1k58a_plant(), f1k58a_01_at135()} : B.Live}:
  {==}

def f1k58a_01_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k58a_plant(), f1k58a_01_at90()}))):
  Open.onward(45n, 22n, B.Live{f1k58a_plant(), f1k58a_01_at90()}, B.Live{f1k58a_plant(), f1k58a_01_at135()}, f1k58a_01_stage90(), f1k58a_01_from135())

def f1k58a_01_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k58a_plant(), f1k58a_01_at45()}) == B.Live{f1k58a_plant(), f1k58a_01_at90()} : B.Live}:
  {==}

def f1k58a_01_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k58a_plant(), f1k58a_01_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k58a_plant(), f1k58a_01_at45()}, B.Live{f1k58a_plant(), f1k58a_01_at90()}, f1k58a_01_stage45(), f1k58a_01_from90())

def f1k58a_01_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k58a_plant(), f1k58a_01_at0()}) == B.Live{f1k58a_plant(), f1k58a_01_at45()} : B.Live}:
  {==}

def f1k58a_01_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k58a_plant(), f1k58a_01_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k58a_plant(), f1k58a_01_at0()}, B.Live{f1k58a_plant(), f1k58a_01_at45()}, f1k58a_01_stage0(), f1k58a_01_from45())

def f1k58a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k58a_plant(), f1k58a_01_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f1k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k58a_plant(), f1k58a_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f1k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k58a_plant(), f1k58a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f1k58a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k58a_01_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f1k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k58a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f1k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k58a_plant(), f1k58a_01_at0()}, f1k58a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k58a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k58a_01_from0())

def f2k58a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k58a_plant(), f1k58a_01_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f2k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k58a_plant()), f2k58a_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f2k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k58a_plant()), f2k58a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f2k58a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k58a_01_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f2k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k58a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f2k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k58a_plant(), f1k58a_01_at0()}, f2k58a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k58a_flat(), f2k58a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k58a_01_from0())

# ---- f1k58a_10: a leak after 157 ticks. e0 at 8, 0 starts with True{}, e8 at 2, 0 starts with False{} ----

def f1k58a_10_at0() -> B.State:
  f1k58a_start(Open.turned(True{}), Open.turned(False{}))

def f1k58a_10_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 1n, 0n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [75n, 15n], 5n, True{}, False{}}

def f1k58a_10_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 6n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{4n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 10n, False{}, 7n, 1n, 0n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n], [90n, 30n], 10n, True{}, False{}}

def f1k58a_10_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 10n, False{}, 4n, 1n, 0n, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 494404448, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Coal{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [105n, 45n], 15n, True{}, False{}}

def f1k58a_10_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k58a_plant(), f1k58a_10_at135()}))):
  {==}

def f1k58a_10_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k58a_plant(), f1k58a_10_at90()}) == B.Live{f1k58a_plant(), f1k58a_10_at135()} : B.Live}:
  {==}

def f1k58a_10_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k58a_plant(), f1k58a_10_at90()}))):
  Open.onward(45n, 22n, B.Live{f1k58a_plant(), f1k58a_10_at90()}, B.Live{f1k58a_plant(), f1k58a_10_at135()}, f1k58a_10_stage90(), f1k58a_10_from135())

def f1k58a_10_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k58a_plant(), f1k58a_10_at45()}) == B.Live{f1k58a_plant(), f1k58a_10_at90()} : B.Live}:
  {==}

def f1k58a_10_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k58a_plant(), f1k58a_10_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k58a_plant(), f1k58a_10_at45()}, B.Live{f1k58a_plant(), f1k58a_10_at90()}, f1k58a_10_stage45(), f1k58a_10_from90())

def f1k58a_10_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k58a_plant(), f1k58a_10_at0()}) == B.Live{f1k58a_plant(), f1k58a_10_at45()} : B.Live}:
  {==}

def f1k58a_10_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k58a_plant(), f1k58a_10_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k58a_plant(), f1k58a_10_at0()}, B.Live{f1k58a_plant(), f1k58a_10_at45()}, f1k58a_10_stage0(), f1k58a_10_from45())

def f1k58a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k58a_plant(), f1k58a_10_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f1k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k58a_plant(), f1k58a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f1k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k58a_plant(), f1k58a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f1k58a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k58a_10_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f1k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k58a_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f1k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k58a_plant(), f1k58a_10_at0()}, f1k58a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k58a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k58a_10_from0())

def f2k58a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k58a_plant(), f1k58a_10_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f2k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k58a_plant()), f2k58a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f2k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k58a_plant()), f2k58a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f2k58a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k58a_10_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f2k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k58a_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f2k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k58a_plant(), f1k58a_10_at0()}, f2k58a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k58a_flat(), f2k58a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k58a_10_from0())

# ---- f1k58a_11: a leak after 157 ticks. e0 at 8, 0 starts with True{}, e8 at 2, 0 starts with True{} ----

def f1k58a_11_at0() -> B.State:
  f1k58a_start(Open.turned(True{}), Open.turned(True{}))

def f1k58a_11_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 1n, 0n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [75n, 15n], 5n, True{}, False{}}

def f1k58a_11_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 6n, 0n, 0, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{4n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 10n, False{}, 7n, 1n, 0n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n], [90n, 30n], 10n, True{}, False{}}

def f1k58a_11_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 10n, False{}, 4n, 1n, 0n, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 494404448, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Coal{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [105n, 45n], 15n, True{}, False{}}

def f1k58a_11_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k58a_plant(), f1k58a_11_at135()}))):
  {==}

def f1k58a_11_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k58a_plant(), f1k58a_11_at90()}) == B.Live{f1k58a_plant(), f1k58a_11_at135()} : B.Live}:
  {==}

def f1k58a_11_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k58a_plant(), f1k58a_11_at90()}))):
  Open.onward(45n, 22n, B.Live{f1k58a_plant(), f1k58a_11_at90()}, B.Live{f1k58a_plant(), f1k58a_11_at135()}, f1k58a_11_stage90(), f1k58a_11_from135())

def f1k58a_11_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k58a_plant(), f1k58a_11_at45()}) == B.Live{f1k58a_plant(), f1k58a_11_at90()} : B.Live}:
  {==}

def f1k58a_11_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k58a_plant(), f1k58a_11_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k58a_plant(), f1k58a_11_at45()}, B.Live{f1k58a_plant(), f1k58a_11_at90()}, f1k58a_11_stage45(), f1k58a_11_from90())

def f1k58a_11_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k58a_plant(), f1k58a_11_at0()}) == B.Live{f1k58a_plant(), f1k58a_11_at45()} : B.Live}:
  {==}

def f1k58a_11_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k58a_plant(), f1k58a_11_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k58a_plant(), f1k58a_11_at0()}, B.Live{f1k58a_plant(), f1k58a_11_at45()}, f1k58a_11_stage0(), f1k58a_11_from45())

def f1k58a_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k58a_plant(), f1k58a_11_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f1k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k58a_plant(), f1k58a_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f1k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k58a_plant(), f1k58a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f1k58a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k58a_11_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f1k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k58a_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.open_sure(f1k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k58a_plant(), f1k58a_11_at0()}, f1k58a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k58a_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k58a_11_from0())

def f2k58a_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k58a_plant(), f1k58a_11_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f2k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k58a_plant()), f2k58a_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f2k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k58a_plant()), f2k58a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _)} : B.Live}
  f2k58a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k58a_11_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f2k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k58a_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8):
  Sure.turned_sure(f2k58a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k58a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k58a_plant(), f1k58a_11_at0()}, f2k58a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k58a_flat(), f2k58a_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h8), f1k58a_11_from0())

# ==== f1k59a: F1 K59 31 B GateUnder-End-Hub-Inert-GateUnder-Link ====

def f1k59a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, B.bool_at(o, 1n), True{}, True{}, True{}, B.bool_at(o, 5n), True{}, B.bool_at(o, 7n), True{}, B.bool_at(o, 9n), B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f1k59a_plant() -> B.Plant:
  B.Plant{[B.Span{True{}, True{}, Some{B.Way{6n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{4n, Game.West{}}, B.Way{5n, Game.South{}}, B.Way{9n, Game.East{}}, B.Way{13n, Game.North{}}]}, B.Hub{[B.Way{2n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{9n, Game.North{}}, B.Way{10n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.West{}}, B.Way{7n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{5n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{1n}, Some{0n}, Some{4n}, Some{11n}}}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{3n, Game.East{}}, B.Way{7n, Game.South{}}, B.Way{8n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{6n}, Some{8n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.West{}}, B.Way{6n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Fixed{}, B.Track{43003360, False{}, Game.North{}, Some{1n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{5n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 15n, M.Coal{}, Rate.Rate{11n, 59n}}]}

def f1k59a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e0), Open.tile(B.Router{}, 3n, 0n, e1), Open.tile(B.Smelter{}, 4n, 0n, e2), Open.tile(B.Smelter{}, 9n, 0n, e3), Open.tile(B.Smelter{}, 0n, 0n, e4), Open.tile(B.Underflow{}, 2n, 0n, e5), Open.phase(8n, 1n, None{}, e6), Open.tile(B.Underflow{}, 8n, 0n, e7), Open.tile(B.Smelter{}, 6n, 0n, e8), Open.tile(B.Node{}, 3n, 1n, e9)]}, [P.Inlet{3n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}], [Game.Link{3n, 1n}]}

def f1k59a_start(+c5: B.Cell, +c7: B.Cell) -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c7, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f1k59a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k59a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k59a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k59a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k59a_plant(), f1k59a_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), Blank.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f2k59a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e0), Open.tile(B.Router{}, 0n, 7n, e1), Open.tile(B.Smelter{}, 0n, 5n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.tile(B.Smelter{}, 0n, 9n, e4), Open.tile(B.Underflow{}, 0n, 8n, e5), Open.phase(1n, 2n, None{}, e6), Open.tile(B.Underflow{}, 0n, 2n, e7), Open.tile(B.Smelter{}, 0n, 3n, e8), Open.tile(B.Node{}, 1n, 7n, e9)]}, [P.Inlet{0n, 7n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 8n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}, P.Outlet{1n, 8n, Game.East{}}], [Game.Link{1n, 7n}]}

def f2k59a_start(+c5: B.Cell, +c7: B.Cell) -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c7, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f2k59a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k59a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k59a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k59a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k59a_plant()), f2k59a_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), BlankN.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f1k59a_flat() -> M.Yes(Turn.flat_plant(f1k59a_plant())):
  {==}

# ---- f1k59a_00: a leak after 243 ticks. e5 at 2, 0 starts with False{}, e7 at 8, 0 starts with False{} ----

def f1k59a_00_at0() -> B.State:
  f1k59a_start(Open.turned(False{}), Open.turned(False{}))

def f1k59a_00_at45() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Held{Some{M.Coal{}}, 5n, False{}, 0n, 1n, 0n, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [75n, 15n], 5n, True{}, False{}}

def f1k59a_00_at90() -> B.State:
  B.State{[B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Held{Some{M.Sand{}}, 10n, False{}, 7n, 1n, 1n, 0n}, B.Smelt{0n, 4n, 1n, 0, 0n}, B.Smelt{2n, 4n, 0n, 11, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 17n, 16n], [90n, 30n], 10n, True{}, False{}}

def f1k59a_00_at135() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Held{Some{M.Sand{}}, 10n, False{}, 1n, 1n, 1n, 2n}, B.Smelt{1n, 7n, 0n, 3, 1n}, B.Smelt{6n, 5n, 0n, 16, 2n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 365394368, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 319438208, M.Silicon{}, 104689808}, 104689808, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 17n, 16n, 12n], [273n, 45n], 15n, True{}, False{}}

def f1k59a_00_at180() -> B.State:
  B.State{[B.Stock{0n, 0n, 1n, M.Silicon{}, 0n, [], 1n, True{}}, B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 1n, 1n, 2n}, B.Smelt{1n, 8n, 0n, 8, 1n}, B.Smelt{10n, 6n, 0n, 21, 2n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 413390688}, 413390688, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 17n, 16n, 12n], [300n, 0n], 0n, True{}, False{}}

def f1k59a_00_at225() -> B.State:
  B.State{[B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Held{Some{M.Silicon{}}, 2n, False{}, 5n, 1n, 2n, 2n}, B.Smelt{0n, 9n, 0n, 0, 1n}, B.Smelt{10n, 6n, 0n, 26, 2n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 2n, 0n, 25, 0n}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Coal{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 17n, 16n, 12n], [284n, 15n], 5n, True{}, False{}}

def f1k59a_00_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 18n, B.Live{f1k59a_plant(), f1k59a_00_at225()}))):
  {==}

def f1k59a_00_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k59a_plant(), f1k59a_00_at180()}) == B.Live{f1k59a_plant(), f1k59a_00_at225()} : B.Live}:
  {==}

def f1k59a_00_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 18n), B.Live{f1k59a_plant(), f1k59a_00_at180()}))):
  Open.onward(45n, 18n, B.Live{f1k59a_plant(), f1k59a_00_at180()}, B.Live{f1k59a_plant(), f1k59a_00_at225()}, f1k59a_00_stage180(), f1k59a_00_from225())

def f1k59a_00_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k59a_plant(), f1k59a_00_at135()}) == B.Live{f1k59a_plant(), f1k59a_00_at180()} : B.Live}:
  {==}

def f1k59a_00_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 18n)), B.Live{f1k59a_plant(), f1k59a_00_at135()}))):
  Open.onward(45n, Nat.add(45n, 18n), B.Live{f1k59a_plant(), f1k59a_00_at135()}, B.Live{f1k59a_plant(), f1k59a_00_at180()}, f1k59a_00_stage135(), f1k59a_00_from180())

def f1k59a_00_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k59a_plant(), f1k59a_00_at90()}) == B.Live{f1k59a_plant(), f1k59a_00_at135()} : B.Live}:
  {==}

def f1k59a_00_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))), B.Live{f1k59a_plant(), f1k59a_00_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 18n)), B.Live{f1k59a_plant(), f1k59a_00_at90()}, B.Live{f1k59a_plant(), f1k59a_00_at135()}, f1k59a_00_stage90(), f1k59a_00_from135())

def f1k59a_00_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k59a_plant(), f1k59a_00_at45()}) == B.Live{f1k59a_plant(), f1k59a_00_at90()} : B.Live}:
  {==}

def f1k59a_00_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n)))), B.Live{f1k59a_plant(), f1k59a_00_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))), B.Live{f1k59a_plant(), f1k59a_00_at45()}, B.Live{f1k59a_plant(), f1k59a_00_at90()}, f1k59a_00_stage45(), f1k59a_00_from90())

def f1k59a_00_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k59a_plant(), f1k59a_00_at0()}) == B.Live{f1k59a_plant(), f1k59a_00_at45()} : B.Live}:
  {==}

def f1k59a_00_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))))), B.Live{f1k59a_plant(), f1k59a_00_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n)))), B.Live{f1k59a_plant(), f1k59a_00_at0()}, B.Live{f1k59a_plant(), f1k59a_00_at45()}, f1k59a_00_stage0(), f1k59a_00_from45())

def f1k59a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k59a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k59a_plant(), f1k59a_00_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f1k59a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k59a_plant(), f1k59a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f1k59a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k59a_plant(), f1k59a_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f1k59a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k59a_00_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))))), Canon.fresh(f1k59a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k59a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7):
  Sure.open_sure(f1k59a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))))), B.Live{f1k59a_plant(), f1k59a_00_at0()}, f1k59a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k59a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f1k59a_00_from0())

def f2k59a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k59a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k59a_plant(), f1k59a_00_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f2k59a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k59a_plant()), f2k59a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f2k59a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k59a_plant()), f2k59a_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f2k59a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k59a_00_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))))), Canon.fresh(f2k59a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k59a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7):
  Sure.turned_sure(f2k59a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))))), B.Live{f1k59a_plant(), f1k59a_00_at0()}, f2k59a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k59a_flat(), f2k59a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f1k59a_00_from0())

# ---- f1k59a_01: a leak after 243 ticks. e5 at 2, 0 starts with True{}, e7 at 8, 0 starts with False{} ----

def f1k59a_01_at0() -> B.State:
  f1k59a_start(Open.turned(True{}), Open.turned(False{}))

def f1k59a_01_at45() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Held{Some{M.Coal{}}, 5n, False{}, 0n, 1n, 0n, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [75n, 15n], 5n, True{}, False{}}

def f1k59a_01_at90() -> B.State:
  B.State{[B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Held{Some{M.Sand{}}, 10n, False{}, 7n, 1n, 1n, 0n}, B.Smelt{0n, 4n, 1n, 0, 0n}, B.Smelt{2n, 4n, 0n, 11, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 17n, 16n], [90n, 30n], 10n, True{}, False{}}

def f1k59a_01_at135() -> B.State:
  B.State{[B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Held{Some{M.Sand{}}, 10n, False{}, 1n, 1n, 1n, 2n}, B.Smelt{1n, 7n, 0n, 3, 1n}, B.Smelt{6n, 5n, 0n, 16, 2n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 365394368, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 319438208, M.Silicon{}, 104689808}, 104689808, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 17n, 16n, 12n], [273n, 45n], 15n, True{}, False{}}

def f1k59a_01_at180() -> B.State:
  B.State{[B.Stock{0n, 0n, 1n, M.Silicon{}, 0n, [], 1n, True{}}, B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 1n, 1n, 2n}, B.Smelt{1n, 8n, 0n, 8, 1n}, B.Smelt{10n, 6n, 0n, 21, 2n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Still{}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 413390688}, 413390688, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 17n, 16n, 12n], [300n, 0n], 0n, True{}, False{}}

def f1k59a_01_at225() -> B.State:
  B.State{[B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Held{Some{M.Silicon{}}, 2n, False{}, 5n, 1n, 2n, 2n}, B.Smelt{0n, 9n, 0n, 0, 1n}, B.Smelt{10n, 6n, 0n, 26, 2n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 2n, 0n, 25, 0n}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Coal{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 17n, 16n, 12n], [284n, 15n], 5n, True{}, False{}}

def f1k59a_01_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 18n, B.Live{f1k59a_plant(), f1k59a_01_at225()}))):
  {==}

def f1k59a_01_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k59a_plant(), f1k59a_01_at180()}) == B.Live{f1k59a_plant(), f1k59a_01_at225()} : B.Live}:
  {==}

def f1k59a_01_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 18n), B.Live{f1k59a_plant(), f1k59a_01_at180()}))):
  Open.onward(45n, 18n, B.Live{f1k59a_plant(), f1k59a_01_at180()}, B.Live{f1k59a_plant(), f1k59a_01_at225()}, f1k59a_01_stage180(), f1k59a_01_from225())

def f1k59a_01_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k59a_plant(), f1k59a_01_at135()}) == B.Live{f1k59a_plant(), f1k59a_01_at180()} : B.Live}:
  {==}

def f1k59a_01_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 18n)), B.Live{f1k59a_plant(), f1k59a_01_at135()}))):
  Open.onward(45n, Nat.add(45n, 18n), B.Live{f1k59a_plant(), f1k59a_01_at135()}, B.Live{f1k59a_plant(), f1k59a_01_at180()}, f1k59a_01_stage135(), f1k59a_01_from180())

def f1k59a_01_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k59a_plant(), f1k59a_01_at90()}) == B.Live{f1k59a_plant(), f1k59a_01_at135()} : B.Live}:
  {==}

def f1k59a_01_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))), B.Live{f1k59a_plant(), f1k59a_01_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 18n)), B.Live{f1k59a_plant(), f1k59a_01_at90()}, B.Live{f1k59a_plant(), f1k59a_01_at135()}, f1k59a_01_stage90(), f1k59a_01_from135())

def f1k59a_01_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k59a_plant(), f1k59a_01_at45()}) == B.Live{f1k59a_plant(), f1k59a_01_at90()} : B.Live}:
  {==}

def f1k59a_01_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n)))), B.Live{f1k59a_plant(), f1k59a_01_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))), B.Live{f1k59a_plant(), f1k59a_01_at45()}, B.Live{f1k59a_plant(), f1k59a_01_at90()}, f1k59a_01_stage45(), f1k59a_01_from90())

def f1k59a_01_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k59a_plant(), f1k59a_01_at0()}) == B.Live{f1k59a_plant(), f1k59a_01_at45()} : B.Live}:
  {==}

def f1k59a_01_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))))), B.Live{f1k59a_plant(), f1k59a_01_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n)))), B.Live{f1k59a_plant(), f1k59a_01_at0()}, B.Live{f1k59a_plant(), f1k59a_01_at45()}, f1k59a_01_stage0(), f1k59a_01_from45())

def f1k59a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k59a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k59a_plant(), f1k59a_01_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k59a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k59a_plant(), f1k59a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f1k59a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k59a_plant(), f1k59a_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f1k59a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k59a_01_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))))), Canon.fresh(f1k59a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k59a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7):
  Sure.open_sure(f1k59a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))))), B.Live{f1k59a_plant(), f1k59a_01_at0()}, f1k59a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k59a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f1k59a_01_from0())

def f2k59a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k59a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k59a_plant(), f1k59a_01_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k59a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k59a_plant()), f2k59a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f2k59a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k59a_plant()), f2k59a_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f2k59a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k59a_01_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))))), Canon.fresh(f2k59a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k59a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7):
  Sure.turned_sure(f2k59a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 18n))))), B.Live{f1k59a_plant(), f1k59a_01_at0()}, f2k59a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k59a_flat(), f2k59a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f1k59a_01_from0())

# ==== f1k59b: F1 K59 31 B GateUnder-End-Hub-Inert-GateUnder-Link ====

def f1k59b_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, True{}, True{}, B.bool_at(o, 5n), True{}, B.bool_at(o, 7n), True{}, B.bool_at(o, 9n), B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f1k59b_plant() -> B.Plant:
  B.Plant{[B.Hub{[B.Way{4n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{9n, Game.North{}}, B.Way{10n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{8n}, Some{2n}, Some{12n}}}, B.Span{True{}, True{}, Some{B.Way{8n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.West{}}, B.Way{7n, Game.South{}}, B.Way{9n, Game.East{}}, B.Way{13n, Game.North{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{0n}, Some{6n}, Some{1n}, Some{11n}}}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{5n, Game.South{}}]}, B.Fixed{}, B.Track{43003360, False{}, Game.North{}, Some{0n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{7n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 15n, M.Coal{}, Rate.Rate{11n, 59n}}]}

def f1k59b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 3n, 0n, e0), Open.tile(B.Smelter{}, 0n, 0n, e1), Open.tile(B.Smelter{}, 6n, 0n, e2), Open.tile(B.Smelter{}, 9n, 0n, e3), Open.tile(B.Smelter{}, 4n, 0n, e4), Open.tile(B.Underflow{}, 8n, 0n, e5), Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e6), Open.tile(B.Underflow{}, 2n, 0n, e7), Open.phase(8n, 1n, None{}, e8), Open.tile(B.Node{}, 3n, 1n, e9)]}, [P.Inlet{3n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}], [Game.Link{3n, 1n}]}

def f1k59b_start(+c5: B.Cell, +c7: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c7, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f1k59b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k59b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k59b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k59b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k59b_plant(), f1k59b_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), Blank.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f2k59b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 0n, 7n, e0), Open.tile(B.Smelter{}, 0n, 9n, e1), Open.tile(B.Smelter{}, 0n, 3n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.tile(B.Smelter{}, 0n, 5n, e4), Open.tile(B.Underflow{}, 0n, 2n, e5), Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e6), Open.tile(B.Underflow{}, 0n, 8n, e7), Open.phase(1n, 2n, None{}, e8), Open.tile(B.Node{}, 1n, 7n, e9)]}, [P.Inlet{0n, 7n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 8n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}, P.Outlet{1n, 8n, Game.East{}}], [Game.Link{1n, 7n}]}

def f2k59b_start(+c5: B.Cell, +c7: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c7, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f2k59b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k59b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k59b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k59b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k59b_plant()), f2k59b_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), BlankN.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f1k59b_flat() -> M.Yes(Turn.flat_plant(f1k59b_plant())):
  {==}

# ---- f1k59b_10: a leak after 249 ticks. e5 at 8, 0 starts with True{}, e7 at 2, 0 starts with False{} ----

def f1k59b_10_at0() -> B.State:
  f1k59b_start(Open.turned(True{}), Open.turned(False{}))

def f1k59b_10_at45() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 7n, False{}, 0n, 1n, 0n, 0n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [75n, 15n], 5n, True{}, False{}}

def f1k59b_10_at90() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 7n, 1n, 1n, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{2n, 3n, 0n, 11, 0n}, B.Smelt{0n, 4n, 1n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 17n, 16n], [90n, 30n], 10n, True{}, False{}}

def f1k59b_10_at135() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 1n, 1n, 1n, 2n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 2n, 0n, 34, 0n}, B.Smelt{7n, 4n, 0n, 16, 1n}, B.Smelt{1n, 7n, 0n, 3, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 365394368, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 319438208, M.Silicon{}, 104689808}, 104689808, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 17n, 16n, 12n], [273n, 45n], 15n, True{}, False{}}

def f1k59b_10_at180() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 1n, 1n, 2n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{4n, 0n, 0n, 0, 2n}, B.Smelt{10n, 5n, 0n, 21, 1n}, B.Smelt{1n, 8n, 0n, 8, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 413390688}, 413390688, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 17n, 16n, 12n], [300n, 0n], 0n, True{}, False{}}

def f1k59b_10_at225() -> B.State:
  B.State{[B.Held{Some{M.Silicon{}}, 4n, False{}, 5n, 1n, 2n, 2n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{10n, 0n, 0n, 0, 2n}, B.Smelt{10n, 6n, 0n, 26, 1n}, B.Smelt{0n, 9n, 0n, 0, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Coal{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 17n, 16n, 12n], [284n, 15n], 5n, True{}, False{}}

def f1k59b_10_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k59b_plant(), f1k59b_10_at225()}))):
  {==}

def f1k59b_10_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k59b_plant(), f1k59b_10_at180()}) == B.Live{f1k59b_plant(), f1k59b_10_at225()} : B.Live}:
  {==}

def f1k59b_10_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k59b_plant(), f1k59b_10_at180()}))):
  Open.onward(45n, 24n, B.Live{f1k59b_plant(), f1k59b_10_at180()}, B.Live{f1k59b_plant(), f1k59b_10_at225()}, f1k59b_10_stage180(), f1k59b_10_from225())

def f1k59b_10_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k59b_plant(), f1k59b_10_at135()}) == B.Live{f1k59b_plant(), f1k59b_10_at180()} : B.Live}:
  {==}

def f1k59b_10_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k59b_plant(), f1k59b_10_at135()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k59b_plant(), f1k59b_10_at135()}, B.Live{f1k59b_plant(), f1k59b_10_at180()}, f1k59b_10_stage135(), f1k59b_10_from180())

def f1k59b_10_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k59b_plant(), f1k59b_10_at90()}) == B.Live{f1k59b_plant(), f1k59b_10_at135()} : B.Live}:
  {==}

def f1k59b_10_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k59b_plant(), f1k59b_10_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k59b_plant(), f1k59b_10_at90()}, B.Live{f1k59b_plant(), f1k59b_10_at135()}, f1k59b_10_stage90(), f1k59b_10_from135())

def f1k59b_10_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k59b_plant(), f1k59b_10_at45()}) == B.Live{f1k59b_plant(), f1k59b_10_at90()} : B.Live}:
  {==}

def f1k59b_10_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n)))), B.Live{f1k59b_plant(), f1k59b_10_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k59b_plant(), f1k59b_10_at45()}, B.Live{f1k59b_plant(), f1k59b_10_at90()}, f1k59b_10_stage45(), f1k59b_10_from90())

def f1k59b_10_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k59b_plant(), f1k59b_10_at0()}) == B.Live{f1k59b_plant(), f1k59b_10_at45()} : B.Live}:
  {==}

def f1k59b_10_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))))), B.Live{f1k59b_plant(), f1k59b_10_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n)))), B.Live{f1k59b_plant(), f1k59b_10_at0()}, B.Live{f1k59b_plant(), f1k59b_10_at45()}, f1k59b_10_stage0(), f1k59b_10_from45())

def f1k59b_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k59b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k59b_plant(), f1k59b_10_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k59b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k59b_plant(), f1k59b_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f1k59b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k59b_plant(), f1k59b_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f1k59b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k59b_10_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))))), Canon.fresh(f1k59b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59b_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k59b_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7):
  Sure.open_sure(f1k59b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))))), B.Live{f1k59b_plant(), f1k59b_10_at0()}, f1k59b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k59b_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f1k59b_10_from0())

def f2k59b_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k59b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k59b_plant(), f1k59b_10_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k59b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k59b_plant()), f2k59b_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f2k59b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k59b_plant()), f2k59b_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f2k59b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k59b_10_sure:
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))))), Canon.fresh(f2k59b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59b_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k59b_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7):
  Sure.turned_sure(f2k59b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))))), B.Live{f1k59b_plant(), f1k59b_10_at0()}, f2k59b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k59b_flat(), f2k59b_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f1k59b_10_from0())

# ---- f1k59b_11: a leak after 249 ticks. e5 at 8, 0 starts with True{}, e7 at 2, 0 starts with True{} ----

def f1k59b_11_at0() -> B.State:
  f1k59b_start(Open.turned(True{}), Open.turned(True{}))

def f1k59b_11_at45() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 7n, False{}, 0n, 1n, 0n, 0n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [75n, 15n], 5n, True{}, False{}}

def f1k59b_11_at90() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 7n, 1n, 1n, 0n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{2n, 3n, 0n, 11, 0n}, B.Smelt{0n, 4n, 1n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 17n, 16n], [90n, 30n], 10n, True{}, False{}}

def f1k59b_11_at135() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 1n, 1n, 1n, 2n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 2n, 0n, 34, 0n}, B.Smelt{7n, 4n, 0n, 16, 1n}, B.Smelt{1n, 7n, 0n, 3, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 365394368, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 319438208, M.Silicon{}, 104689808}, 104689808, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 17n, 16n, 12n], [273n, 45n], 15n, True{}, False{}}

def f1k59b_11_at180() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 1n, 1n, 2n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{4n, 0n, 0n, 0, 2n}, B.Smelt{10n, 5n, 0n, 21, 1n}, B.Smelt{1n, 8n, 0n, 8, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 413390688}, 413390688, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 17n, 16n, 12n], [300n, 0n], 0n, True{}, False{}}

def f1k59b_11_at225() -> B.State:
  B.State{[B.Held{Some{M.Silicon{}}, 4n, False{}, 5n, 1n, 2n, 2n}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{10n, 0n, 0n, 0, 2n}, B.Smelt{10n, 6n, 0n, 26, 1n}, B.Smelt{0n, 9n, 0n, 0, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Coal{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 8n, 10n, 11n, 17n, 16n, 12n], [284n, 15n], 5n, True{}, False{}}

def f1k59b_11_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k59b_plant(), f1k59b_11_at225()}))):
  {==}

def f1k59b_11_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k59b_plant(), f1k59b_11_at180()}) == B.Live{f1k59b_plant(), f1k59b_11_at225()} : B.Live}:
  {==}

def f1k59b_11_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k59b_plant(), f1k59b_11_at180()}))):
  Open.onward(45n, 24n, B.Live{f1k59b_plant(), f1k59b_11_at180()}, B.Live{f1k59b_plant(), f1k59b_11_at225()}, f1k59b_11_stage180(), f1k59b_11_from225())

def f1k59b_11_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k59b_plant(), f1k59b_11_at135()}) == B.Live{f1k59b_plant(), f1k59b_11_at180()} : B.Live}:
  {==}

def f1k59b_11_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k59b_plant(), f1k59b_11_at135()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k59b_plant(), f1k59b_11_at135()}, B.Live{f1k59b_plant(), f1k59b_11_at180()}, f1k59b_11_stage135(), f1k59b_11_from180())

def f1k59b_11_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k59b_plant(), f1k59b_11_at90()}) == B.Live{f1k59b_plant(), f1k59b_11_at135()} : B.Live}:
  {==}

def f1k59b_11_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k59b_plant(), f1k59b_11_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k59b_plant(), f1k59b_11_at90()}, B.Live{f1k59b_plant(), f1k59b_11_at135()}, f1k59b_11_stage90(), f1k59b_11_from135())

def f1k59b_11_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k59b_plant(), f1k59b_11_at45()}) == B.Live{f1k59b_plant(), f1k59b_11_at90()} : B.Live}:
  {==}

def f1k59b_11_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n)))), B.Live{f1k59b_plant(), f1k59b_11_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k59b_plant(), f1k59b_11_at45()}, B.Live{f1k59b_plant(), f1k59b_11_at90()}, f1k59b_11_stage45(), f1k59b_11_from90())

def f1k59b_11_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k59b_plant(), f1k59b_11_at0()}) == B.Live{f1k59b_plant(), f1k59b_11_at45()} : B.Live}:
  {==}

def f1k59b_11_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))))), B.Live{f1k59b_plant(), f1k59b_11_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n)))), B.Live{f1k59b_plant(), f1k59b_11_at0()}, B.Live{f1k59b_plant(), f1k59b_11_at45()}, f1k59b_11_stage0(), f1k59b_11_from45())

def f1k59b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k59b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k59b_plant(), f1k59b_11_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k59b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k59b_plant(), f1k59b_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f1k59b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k59b_plant(), f1k59b_start(Blank.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f1k59b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k59b_11_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))))), Canon.fresh(f1k59b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59b_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k59b_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7):
  Sure.open_sure(f1k59b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))))), B.Live{f1k59b_plant(), f1k59b_11_at0()}, f1k59b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k59b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f1k59b_11_from0())

def f2k59b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k59b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k59b_plant(), f1k59b_11_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k59b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k59b_plant()), f2k59b_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f2k59b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k59b_plant()), f2k59b_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f2k59b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k59b_11_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))))), Canon.fresh(f2k59b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59b_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k59b_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7):
  Sure.turned_sure(f2k59b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k59b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))))), B.Live{f1k59b_plant(), f1k59b_11_at0()}, f2k59b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k59b_flat(), f2k59b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5, h7), f1k59b_11_from0())

# ==== f1k60a: F1 K60 32 B GateUnder-End-GateOver-Inert-Hub-Link ====

def f1k60a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, B.bool_at(o, 3n), True{}, True{}, True{}, True{}, B.bool_at(o, 8n), B.bool_at(o, 9n), B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f1k60a_plant() -> B.Plant:
  B.Plant{[B.Hub{[B.Way{2n, Game.North{}}, B.Way{7n, Game.West{}}, B.Way{9n, Game.East{}}, B.Way{11n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}, B.Way{6n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{4n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{0n, Game.South{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{5n}, Some{4n}, Some{1n}, Some{12n}}}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{1n, Game.West{}}, B.Way{3n, Game.South{}}, B.Way{5n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{4n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.East{}}, B.Way{8n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{2n, Game.East{}}]}, B.Fixed{}, B.Gate{B.Over{}, None{}, B.Four{Some{6n}, Some{8n}, Some{0n}, Some{10n}}}, B.Track{43003360, False{}, Game.North{}, Some{9n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{0n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f1k60a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 2n, 0n, e0), Open.tile(B.Smelter{}, 6n, 0n, e1), Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e2), Open.tile(B.Underflow{}, 8n, 0n, e3), Open.phase(8n, 1n, None{}, e4), Open.tile(B.Smelter{}, 9n, 0n, e5), Open.tile(B.Smelter{}, 4n, 0n, e6), Open.tile(B.Smelter{}, 0n, 0n, e7), Open.tile(B.Node{}, 3n, 1n, e8), Open.tile(B.Overflow{}, 3n, 0n, e9)]}, [P.Inlet{3n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}], [Game.Link{3n, 1n}]}

def f1k60a_start(+c3: B.Cell, +c9: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c3, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, c9, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 4n, 5n, 6n, 7n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f1k60a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k60a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k60a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k60a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k60a_plant(), f1k60a_start(Blank.e_Cell(B.flips_of(Open.rot(e3))), Blank.e_Cell(B.flips_of(Open.rot(e9))))} : B.Live}:
  {==}

def f2k60a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 0n, 8n, e0), Open.tile(B.Smelter{}, 0n, 3n, e1), Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e2), Open.tile(B.Underflow{}, 0n, 2n, e3), Open.phase(1n, 2n, None{}, e4), Open.tile(B.Smelter{}, 0n, 0n, e5), Open.tile(B.Smelter{}, 0n, 5n, e6), Open.tile(B.Smelter{}, 0n, 9n, e7), Open.tile(B.Node{}, 1n, 7n, e8), Open.tile(B.Overflow{}, 0n, 7n, e9)]}, [P.Inlet{0n, 7n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 8n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}], [Game.Link{1n, 7n}]}

def f2k60a_start(+c3: B.Cell, +c9: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c3, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, c9, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 4n, 5n, 6n, 7n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f2k60a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k60a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k60a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k60a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k60a_plant()), f2k60a_start(BlankN.e_Cell(B.flips_of(Open.rot(e3))), BlankN.e_Cell(B.flips_of(Open.rot(e9))))} : B.Live}:
  {==}

def f1k60a_flat() -> M.Yes(Turn.flat_plant(f1k60a_plant())):
  {==}

# ---- f1k60a_00: a leak after 416 ticks. e3 at 8, 0 starts with False{}, e9 at 3, 0 starts with False{} ----

def f1k60a_00_at0() -> B.State:
  f1k60a_start(Open.turned(False{}), Open.turned(False{}))

def f1k60a_00_at45() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 9n, True{}, 0n, 2n, 2n, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Smelt{1n, 2n, 0n, 3, 0n}, B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 451401088, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 4n, 5n, 6n, 7n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 75n], 5n, True{}, False{}}

def f1k60a_00_at90() -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 0n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{2n, 3n, 0n, 34, 0n}, B.Smelt{9n, 4n, 0n, 36, 0n}, B.Smelt{1n, 2n, 0n, 8, 2n}, B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.One{M.Silicon{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [30n, 90n], 10n, True{}, False{}}

def f1k60a_00_at135() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 2n, 2n, 1n}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{2n, 4n, 0n, 39, 1n}, B.Smelt{10n, 2n, 0n, 1, 3n}, B.Smelt{3n, 3n, 0n, 13, 2n}, B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 344026880, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Silicon{}, 488552672, M.Silicon{}, 244276256, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [45n, 105n], 15n, True{}, False{}}

def f1k60a_00_at180() -> B.State:
  B.State{[B.Held{Some{M.Silicon{}}, 9n, True{}, 0n, 3n, 2n, 1n}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{2n, 2n, 0n, 4, 1n}, B.Smelt{10n, 3n, 0n, 6, 3n}, B.Smelt{5n, 3n, 0n, 18, 1n}, B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Three{M.Coal{}, 516040320, M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 338228704, M.Silicon{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [60n, 180n], 0n, True{}, False{}}

def f1k60a_00_at225() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 9n, True{}, 0n, 2n, 1n, 1n}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{4n, 3n, 0n, 9, 1n}, B.Smelt{10n, 3n, 0n, 11, 3n}, B.Smelt{7n, 4n, 0n, 23, 2n}, B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 322391008, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 451401088, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 432181184, M.Silicon{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [75n, 255n], 5n, True{}, False{}}

def f1k60a_00_at270() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 6n, 2n, 1n, 1n}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{5n, 3n, 0n, 14, 1n}, B.Smelt{10n, 3n, 0n, 16, 3n}, B.Smelt{9n, 4n, 0n, 28, 1n}, B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Silicon{}, 526133664, M.Silicon{}, 300647712, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [150n, 263n], 10n, True{}, False{}}

def f1k60a_00_at315() -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 2n, 1n, 1n}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{7n, 4n, 0n, 19, 1n}, B.Smelt{10n, 4n, 0n, 21, 3n}, B.Smelt{10n, 5n, 0n, 33, 2n}, B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 451401088, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 408397728, M.Sand{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [225n, 284n], 15n, True{}, False{}}

def f1k60a_00_at360() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 7n, 2n, 1n, 1n}, B.Smelt{9n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{9n, 4n, 0n, 24, 1n}, B.Smelt{10n, 4n, 0n, 26, 3n}, B.Smelt{10n, 5n, 0n, 38, 2n}, B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 488552672, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [240n, 274n], 0n, True{}, False{}}

def f1k60a_00_at405() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 1n, 2n, 1n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 2n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 5n, 0n, 29, 1n}, B.Smelt{10n, 5n, 0n, 31, 3n}, B.Smelt{10n, 3n, 0n, 3, 2n}, B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Belt{M.Two{M.Coal{}, 365394368, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 322391008, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 338228704, M.Coal{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [255n, 262n], 5n, True{}, False{}}

def f1k60a_00_from405() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 11n, B.Live{f1k60a_plant(), f1k60a_00_at405()}))):
  {==}

def f1k60a_00_stage360() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60a_plant(), f1k60a_00_at360()}) == B.Live{f1k60a_plant(), f1k60a_00_at405()} : B.Live}:
  {==}

def f1k60a_00_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 11n), B.Live{f1k60a_plant(), f1k60a_00_at360()}))):
  Open.onward(45n, 11n, B.Live{f1k60a_plant(), f1k60a_00_at360()}, B.Live{f1k60a_plant(), f1k60a_00_at405()}, f1k60a_00_stage360(), f1k60a_00_from405())

def f1k60a_00_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60a_plant(), f1k60a_00_at315()}) == B.Live{f1k60a_plant(), f1k60a_00_at360()} : B.Live}:
  {==}

def f1k60a_00_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 11n)), B.Live{f1k60a_plant(), f1k60a_00_at315()}))):
  Open.onward(45n, Nat.add(45n, 11n), B.Live{f1k60a_plant(), f1k60a_00_at315()}, B.Live{f1k60a_plant(), f1k60a_00_at360()}, f1k60a_00_stage315(), f1k60a_00_from360())

def f1k60a_00_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60a_plant(), f1k60a_00_at270()}) == B.Live{f1k60a_plant(), f1k60a_00_at315()} : B.Live}:
  {==}

def f1k60a_00_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))), B.Live{f1k60a_plant(), f1k60a_00_at270()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 11n)), B.Live{f1k60a_plant(), f1k60a_00_at270()}, B.Live{f1k60a_plant(), f1k60a_00_at315()}, f1k60a_00_stage270(), f1k60a_00_from315())

def f1k60a_00_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60a_plant(), f1k60a_00_at225()}) == B.Live{f1k60a_plant(), f1k60a_00_at270()} : B.Live}:
  {==}

def f1k60a_00_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))), B.Live{f1k60a_plant(), f1k60a_00_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))), B.Live{f1k60a_plant(), f1k60a_00_at225()}, B.Live{f1k60a_plant(), f1k60a_00_at270()}, f1k60a_00_stage225(), f1k60a_00_from270())

def f1k60a_00_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60a_plant(), f1k60a_00_at180()}) == B.Live{f1k60a_plant(), f1k60a_00_at225()} : B.Live}:
  {==}

def f1k60a_00_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))), B.Live{f1k60a_plant(), f1k60a_00_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))), B.Live{f1k60a_plant(), f1k60a_00_at180()}, B.Live{f1k60a_plant(), f1k60a_00_at225()}, f1k60a_00_stage180(), f1k60a_00_from225())

def f1k60a_00_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60a_plant(), f1k60a_00_at135()}) == B.Live{f1k60a_plant(), f1k60a_00_at180()} : B.Live}:
  {==}

def f1k60a_00_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))))), B.Live{f1k60a_plant(), f1k60a_00_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))), B.Live{f1k60a_plant(), f1k60a_00_at135()}, B.Live{f1k60a_plant(), f1k60a_00_at180()}, f1k60a_00_stage135(), f1k60a_00_from180())

def f1k60a_00_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60a_plant(), f1k60a_00_at90()}) == B.Live{f1k60a_plant(), f1k60a_00_at135()} : B.Live}:
  {==}

def f1k60a_00_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))), B.Live{f1k60a_plant(), f1k60a_00_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))))), B.Live{f1k60a_plant(), f1k60a_00_at90()}, B.Live{f1k60a_plant(), f1k60a_00_at135()}, f1k60a_00_stage90(), f1k60a_00_from135())

def f1k60a_00_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60a_plant(), f1k60a_00_at45()}) == B.Live{f1k60a_plant(), f1k60a_00_at90()} : B.Live}:
  {==}

def f1k60a_00_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))))))), B.Live{f1k60a_plant(), f1k60a_00_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))), B.Live{f1k60a_plant(), f1k60a_00_at45()}, B.Live{f1k60a_plant(), f1k60a_00_at90()}, f1k60a_00_stage45(), f1k60a_00_from90())

def f1k60a_00_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60a_plant(), f1k60a_00_at0()}) == B.Live{f1k60a_plant(), f1k60a_00_at45()} : B.Live}:
  {==}

def f1k60a_00_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), B.Live{f1k60a_plant(), f1k60a_00_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))))))), B.Live{f1k60a_plant(), f1k60a_00_at0()}, B.Live{f1k60a_plant(), f1k60a_00_at45()}, f1k60a_00_stage0(), f1k60a_00_from45())

def f1k60a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h3: {Open.half(Open.rot(e3)) == False{} : Bool}, +h9: {Open.half(Open.rot(e9)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k60a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k60a_plant(), f1k60a_00_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e3), False{}, h3) : {Blank.e_Live(Canon.fresh(f1k60a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k60a_plant(), f1k60a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e9), False{}, h9) : {Blank.e_Live(Canon.fresh(f1k60a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k60a_plant(), f1k60a_start(Blank.e_Cell(B.flips_of(Open.rot(e3))), _)} : B.Live}
  f1k60a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k60a_00_sure:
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
  for +h9: {Open.half(Open.rot(e9)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), Canon.fresh(f1k60a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k60a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h9):
  Sure.open_sure(f1k60a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), B.Live{f1k60a_plant(), f1k60a_00_at0()}, f1k60a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k60a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h9), f1k60a_00_from0())

def f2k60a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h3: {OpenT.half(Open.rot(e3)) == False{} : Bool}, +h9: {OpenT.half(Open.rot(e9)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k60a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k60a_plant(), f1k60a_00_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e3), False{}, h3) : {BlankN.e_Live(Canon.fresh(f2k60a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k60a_plant()), f2k60a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e9), False{}, h9) : {BlankN.e_Live(Canon.fresh(f2k60a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k60a_plant()), f2k60a_start(BlankN.e_Cell(B.flips_of(Open.rot(e3))), _)} : B.Live}
  f2k60a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k60a_00_sure:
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
  for +h9: {OpenT.half(Open.rot(e9)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), Canon.fresh(f2k60a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k60a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h9):
  Sure.turned_sure(f2k60a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), B.Live{f1k60a_plant(), f1k60a_00_at0()}, f2k60a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k60a_flat(), f2k60a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h9), f1k60a_00_from0())

# ---- f1k60a_01: a leak after 416 ticks. e3 at 8, 0 starts with False{}, e9 at 3, 0 starts with True{} ----

def f1k60a_01_at0() -> B.State:
  f1k60a_start(Open.turned(False{}), Open.turned(True{}))

def f1k60a_01_at45() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 9n, True{}, 0n, 2n, 2n, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Smelt{1n, 2n, 0n, 3, 0n}, B.Still{}, B.Flips{False{}, True{}, False{}, True{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 451401088, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 4n, 5n, 6n, 7n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 75n], 5n, True{}, False{}}

def f1k60a_01_at90() -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 0n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{2n, 3n, 0n, 34, 0n}, B.Smelt{9n, 4n, 0n, 36, 0n}, B.Smelt{1n, 2n, 0n, 8, 2n}, B.Still{}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.One{M.Silicon{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [30n, 90n], 10n, True{}, False{}}

def f1k60a_01_at135() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 2n, 2n, 1n}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{2n, 4n, 0n, 39, 1n}, B.Smelt{10n, 2n, 0n, 1, 3n}, B.Smelt{3n, 3n, 0n, 13, 2n}, B.Still{}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 344026880, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Silicon{}, 488552672, M.Silicon{}, 244276256, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [45n, 105n], 15n, True{}, False{}}

def f1k60a_01_at180() -> B.State:
  B.State{[B.Held{Some{M.Silicon{}}, 9n, True{}, 0n, 3n, 2n, 1n}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{2n, 2n, 0n, 4, 1n}, B.Smelt{10n, 3n, 0n, 6, 3n}, B.Smelt{5n, 3n, 0n, 18, 1n}, B.Still{}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Three{M.Coal{}, 516040320, M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 338228704, M.Silicon{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [60n, 180n], 0n, True{}, False{}}

def f1k60a_01_at225() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 9n, True{}, 0n, 2n, 1n, 1n}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{4n, 3n, 0n, 9, 1n}, B.Smelt{10n, 3n, 0n, 11, 3n}, B.Smelt{7n, 4n, 0n, 23, 2n}, B.Still{}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 322391008, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 451401088, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 432181184, M.Silicon{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [75n, 255n], 5n, True{}, False{}}

def f1k60a_01_at270() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 6n, 2n, 1n, 1n}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{5n, 3n, 0n, 14, 1n}, B.Smelt{10n, 3n, 0n, 16, 3n}, B.Smelt{9n, 4n, 0n, 28, 1n}, B.Still{}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Silicon{}, 526133664, M.Silicon{}, 300647712, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [150n, 263n], 10n, True{}, False{}}

def f1k60a_01_at315() -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 2n, 1n, 1n}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{7n, 4n, 0n, 19, 1n}, B.Smelt{10n, 4n, 0n, 21, 3n}, B.Smelt{10n, 5n, 0n, 33, 2n}, B.Still{}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 451401088, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 408397728, M.Sand{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [225n, 284n], 15n, True{}, False{}}

def f1k60a_01_at360() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 7n, 2n, 1n, 1n}, B.Smelt{9n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{9n, 4n, 0n, 24, 1n}, B.Smelt{10n, 4n, 0n, 26, 3n}, B.Smelt{10n, 5n, 0n, 38, 2n}, B.Still{}, B.Flips{False{}, True{}, False{}, True{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Silicon{}, 488552672, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [240n, 274n], 0n, True{}, False{}}

def f1k60a_01_at405() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 1n, 2n, 1n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 2n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 5n, 0n, 29, 1n}, B.Smelt{10n, 5n, 0n, 31, 3n}, B.Smelt{10n, 3n, 0n, 3, 2n}, B.Still{}, B.Flips{False{}, True{}, False{}, True{}}, B.Belt{M.Two{M.Coal{}, 365394368, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 322391008, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 338228704, M.Coal{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 4n, 5n, 6n, 7n, 10n, 11n, 15n, 12n], [255n, 262n], 5n, True{}, False{}}

def f1k60a_01_from405() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 11n, B.Live{f1k60a_plant(), f1k60a_01_at405()}))):
  {==}

def f1k60a_01_stage360() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60a_plant(), f1k60a_01_at360()}) == B.Live{f1k60a_plant(), f1k60a_01_at405()} : B.Live}:
  {==}

def f1k60a_01_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 11n), B.Live{f1k60a_plant(), f1k60a_01_at360()}))):
  Open.onward(45n, 11n, B.Live{f1k60a_plant(), f1k60a_01_at360()}, B.Live{f1k60a_plant(), f1k60a_01_at405()}, f1k60a_01_stage360(), f1k60a_01_from405())

def f1k60a_01_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60a_plant(), f1k60a_01_at315()}) == B.Live{f1k60a_plant(), f1k60a_01_at360()} : B.Live}:
  {==}

def f1k60a_01_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 11n)), B.Live{f1k60a_plant(), f1k60a_01_at315()}))):
  Open.onward(45n, Nat.add(45n, 11n), B.Live{f1k60a_plant(), f1k60a_01_at315()}, B.Live{f1k60a_plant(), f1k60a_01_at360()}, f1k60a_01_stage315(), f1k60a_01_from360())

def f1k60a_01_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60a_plant(), f1k60a_01_at270()}) == B.Live{f1k60a_plant(), f1k60a_01_at315()} : B.Live}:
  {==}

def f1k60a_01_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))), B.Live{f1k60a_plant(), f1k60a_01_at270()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 11n)), B.Live{f1k60a_plant(), f1k60a_01_at270()}, B.Live{f1k60a_plant(), f1k60a_01_at315()}, f1k60a_01_stage270(), f1k60a_01_from315())

def f1k60a_01_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60a_plant(), f1k60a_01_at225()}) == B.Live{f1k60a_plant(), f1k60a_01_at270()} : B.Live}:
  {==}

def f1k60a_01_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))), B.Live{f1k60a_plant(), f1k60a_01_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))), B.Live{f1k60a_plant(), f1k60a_01_at225()}, B.Live{f1k60a_plant(), f1k60a_01_at270()}, f1k60a_01_stage225(), f1k60a_01_from270())

def f1k60a_01_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60a_plant(), f1k60a_01_at180()}) == B.Live{f1k60a_plant(), f1k60a_01_at225()} : B.Live}:
  {==}

def f1k60a_01_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))), B.Live{f1k60a_plant(), f1k60a_01_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))), B.Live{f1k60a_plant(), f1k60a_01_at180()}, B.Live{f1k60a_plant(), f1k60a_01_at225()}, f1k60a_01_stage180(), f1k60a_01_from225())

def f1k60a_01_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60a_plant(), f1k60a_01_at135()}) == B.Live{f1k60a_plant(), f1k60a_01_at180()} : B.Live}:
  {==}

def f1k60a_01_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))))), B.Live{f1k60a_plant(), f1k60a_01_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))), B.Live{f1k60a_plant(), f1k60a_01_at135()}, B.Live{f1k60a_plant(), f1k60a_01_at180()}, f1k60a_01_stage135(), f1k60a_01_from180())

def f1k60a_01_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60a_plant(), f1k60a_01_at90()}) == B.Live{f1k60a_plant(), f1k60a_01_at135()} : B.Live}:
  {==}

def f1k60a_01_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))), B.Live{f1k60a_plant(), f1k60a_01_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))))), B.Live{f1k60a_plant(), f1k60a_01_at90()}, B.Live{f1k60a_plant(), f1k60a_01_at135()}, f1k60a_01_stage90(), f1k60a_01_from135())

def f1k60a_01_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60a_plant(), f1k60a_01_at45()}) == B.Live{f1k60a_plant(), f1k60a_01_at90()} : B.Live}:
  {==}

def f1k60a_01_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))))))), B.Live{f1k60a_plant(), f1k60a_01_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))), B.Live{f1k60a_plant(), f1k60a_01_at45()}, B.Live{f1k60a_plant(), f1k60a_01_at90()}, f1k60a_01_stage45(), f1k60a_01_from90())

def f1k60a_01_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60a_plant(), f1k60a_01_at0()}) == B.Live{f1k60a_plant(), f1k60a_01_at45()} : B.Live}:
  {==}

def f1k60a_01_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), B.Live{f1k60a_plant(), f1k60a_01_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n)))))))), B.Live{f1k60a_plant(), f1k60a_01_at0()}, B.Live{f1k60a_plant(), f1k60a_01_at45()}, f1k60a_01_stage0(), f1k60a_01_from45())

def f1k60a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h3: {Open.half(Open.rot(e3)) == False{} : Bool}, +h9: {Open.half(Open.rot(e9)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k60a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k60a_plant(), f1k60a_01_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e3), False{}, h3) : {Blank.e_Live(Canon.fresh(f1k60a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k60a_plant(), f1k60a_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e9), True{}, h9) : {Blank.e_Live(Canon.fresh(f1k60a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k60a_plant(), f1k60a_start(Blank.e_Cell(B.flips_of(Open.rot(e3))), _)} : B.Live}
  f1k60a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k60a_01_sure:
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
  for +h9: {Open.half(Open.rot(e9)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), Canon.fresh(f1k60a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k60a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h9):
  Sure.open_sure(f1k60a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), B.Live{f1k60a_plant(), f1k60a_01_at0()}, f1k60a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k60a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h9), f1k60a_01_from0())

def f2k60a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h3: {OpenT.half(Open.rot(e3)) == False{} : Bool}, +h9: {OpenT.half(Open.rot(e9)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k60a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k60a_plant(), f1k60a_01_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e3), False{}, h3) : {BlankN.e_Live(Canon.fresh(f2k60a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k60a_plant()), f2k60a_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e9), True{}, h9) : {BlankN.e_Live(Canon.fresh(f2k60a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k60a_plant()), f2k60a_start(BlankN.e_Cell(B.flips_of(Open.rot(e3))), _)} : B.Live}
  f2k60a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k60a_01_sure:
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
  for +h9: {OpenT.half(Open.rot(e9)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), Canon.fresh(f2k60a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k60a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h9):
  Sure.turned_sure(f2k60a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 11n))))))))), B.Live{f1k60a_plant(), f1k60a_01_at0()}, f2k60a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k60a_flat(), f2k60a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h9), f1k60a_01_from0())

# ==== f1k60b: F1 K60 32 B GateUnder-End-GateOver-Inert-Hub-Link ====

def f1k60b_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), B.bool_at(o, 1n), True{}, B.bool_at(o, 3n), True{}, True{}, True{}, True{}, True{}, B.bool_at(o, 9n), B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f1k60b_plant() -> B.Plant:
  B.Plant{[B.Hub{[B.Way{2n, Game.West{}}, B.Way{7n, Game.North{}}, B.Way{9n, Game.East{}}, B.Way{11n, Game.South{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{5n}, Some{8n}, Some{4n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{6n, Game.West{}}, B.Way{8n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{4n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{8n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{0n, Game.South{}}, B.Way{1n, Game.East{}}, B.Way{2n, Game.West{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{3n, Game.South{}}, B.Way{4n, Game.West{}}, B.Way{5n, Game.East{}}]}, B.Gate{B.Over{}, None{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{10n}}}, B.Track{43003360, False{}, Game.North{}, Some{9n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{0n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f1k60b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 2n, 0n, e0), Open.tile(B.Node{}, 3n, 1n, e1), Open.tile(B.Smelter{}, 0n, 0n, e2), Open.tile(B.Underflow{}, 8n, 0n, e3), Open.tile(B.Smelter{}, 6n, 0n, e4), Open.tile(B.Smelter{}, 9n, 0n, e5), Open.tile(B.Smelter{}, 4n, 0n, e6), Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e7), Open.phase(8n, 1n, None{}, e8), Open.tile(B.Overflow{}, 3n, 0n, e9)]}, [P.Inlet{3n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}], [Game.Link{3n, 1n}]}

def f1k60b_start(+c3: B.Cell, +c9: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, c3, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c9, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 2n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f1k60b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k60b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k60b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k60b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k60b_plant(), f1k60b_start(Blank.e_Cell(B.flips_of(Open.rot(e3))), Blank.e_Cell(B.flips_of(Open.rot(e9))))} : B.Live}:
  {==}

def f2k60b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 0n, 8n, e0), Open.tile(B.Node{}, 1n, 7n, e1), Open.tile(B.Smelter{}, 0n, 9n, e2), Open.tile(B.Underflow{}, 0n, 2n, e3), Open.tile(B.Smelter{}, 0n, 3n, e4), Open.tile(B.Smelter{}, 0n, 0n, e5), Open.tile(B.Smelter{}, 0n, 5n, e6), Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e7), Open.phase(1n, 2n, None{}, e8), Open.tile(B.Overflow{}, 0n, 7n, e9)]}, [P.Inlet{0n, 7n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 8n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}], [Game.Link{1n, 7n}]}

def f2k60b_start(+c3: B.Cell, +c9: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, c3, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c9, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 2n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f2k60b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k60b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k60b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k60b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k60b_plant()), f2k60b_start(BlankN.e_Cell(B.flips_of(Open.rot(e3))), BlankN.e_Cell(B.flips_of(Open.rot(e9))))} : B.Live}:
  {==}

def f1k60b_flat() -> M.Yes(Turn.flat_plant(f1k60b_plant())):
  {==}

# ---- f1k60b_10: a leak after 415 ticks. e3 at 8, 0 starts with True{}, e9 at 3, 0 starts with False{} ----

def f1k60b_10_at0() -> B.State:
  f1k60b_start(Open.turned(True{}), Open.turned(False{}))

def f1k60b_10_at45() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 9n, True{}, 0n, 2n, 2n, 0n}, B.Still{}, B.Smelt{1n, 2n, 0n, 7, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 451401088, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 75n], 5n, True{}, False{}}

def f1k60b_10_at90() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 3n, 1n, 2n}, B.Still{}, B.Smelt{2n, 2n, 0n, 12, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{1n, 3n, 0n, 29, 0n}, B.Smelt{9n, 4n, 0n, 36, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.One{M.Silicon{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [30n, 90n], 10n, True{}, False{}}

def f1k60b_10_at135() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 2n, 2n, 2n}, B.Still{}, B.Smelt{3n, 3n, 0n, 17, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Smelt{2n, 4n, 0n, 26, 1n}, B.Smelt{10n, 2n, 0n, 1, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Belt{M.Two{M.Coal{}, 344026880, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Silicon{}, 488552672, M.Silicon{}, 263066736, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [45n, 105n], 15n, True{}, False{}}

def f1k60b_10_at180() -> B.State:
  B.State{[B.Held{Some{M.Silicon{}}, 9n, True{}, 0n, 1n, 2n, 2n}, B.Still{}, B.Smelt{5n, 4n, 0n, 22, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Smelt{3n, 4n, 0n, 31, 1n}, B.Smelt{10n, 3n, 0n, 6, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Belt{M.Three{M.Coal{}, 516040320, M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.One{M.Silicon{}, 375809696}, 375809696, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [60n, 180n], 0n, True{}, False{}}

def f1k60b_10_at225() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 1n, 2n, 1n, 2n}, B.Still{}, B.Smelt{8n, 4n, 0n, 27, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Smelt{4n, 5n, 0n, 36, 1n}, B.Smelt{10n, 3n, 0n, 11, 3n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Sand{}, 344026880, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 357019200, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [135n, 195n], 5n, True{}, False{}}

def f1k60b_10_at270() -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 2n}, B.Still{}, B.Smelt{10n, 5n, 0n, 32, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Smelt{4n, 3n, 1n, 1, 1n}, B.Smelt{10n, 4n, 0n, 16, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Silicon{}, 450971680, M.Silicon{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [210n, 270n], 10n, True{}, False{}}

def f1k60b_10_at315() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 2n, 2n, 2n}, B.Still{}, B.Smelt{10n, 5n, 0n, 37, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{8n, 1n, 0n, 0, 0n}, B.Smelt{6n, 4n, 0n, 6, 1n}, B.Smelt{10n, 4n, 0n, 21, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 344026880, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 319438208, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [225n, 257n], 15n, True{}, False{}}

def f1k60b_10_at360() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 3n, 1n, 2n}, B.Still{}, B.Smelt{10n, 3n, 0n, 2, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{9n, 1n, 0n, 0, 0n}, B.Smelt{8n, 4n, 1n, 11, 1n}, B.Smelt{10n, 5n, 0n, 26, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Silicon{}, 263066736, M.Silicon{}, 37580964}, 37580964, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [300n, 300n], 0n, True{}, False{}}

def f1k60b_10_at405() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 1n, 2n, 2n, 2n}, B.Still{}, B.Smelt{10n, 4n, 0n, 7, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Smelt{10n, 5n, 1n, 16, 1n}, B.Smelt{10n, 5n, 0n, 31, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 1n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Sand{}, 344026880, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 357019200, M.Silicon{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [279n, 268n], 5n, True{}, False{}}

def f1k60b_10_from405() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 10n, B.Live{f1k60b_plant(), f1k60b_10_at405()}))):
  {==}

def f1k60b_10_stage360() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60b_plant(), f1k60b_10_at360()}) == B.Live{f1k60b_plant(), f1k60b_10_at405()} : B.Live}:
  {==}

def f1k60b_10_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 10n), B.Live{f1k60b_plant(), f1k60b_10_at360()}))):
  Open.onward(45n, 10n, B.Live{f1k60b_plant(), f1k60b_10_at360()}, B.Live{f1k60b_plant(), f1k60b_10_at405()}, f1k60b_10_stage360(), f1k60b_10_from405())

def f1k60b_10_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60b_plant(), f1k60b_10_at315()}) == B.Live{f1k60b_plant(), f1k60b_10_at360()} : B.Live}:
  {==}

def f1k60b_10_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f1k60b_plant(), f1k60b_10_at315()}))):
  Open.onward(45n, Nat.add(45n, 10n), B.Live{f1k60b_plant(), f1k60b_10_at315()}, B.Live{f1k60b_plant(), f1k60b_10_at360()}, f1k60b_10_stage315(), f1k60b_10_from360())

def f1k60b_10_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60b_plant(), f1k60b_10_at270()}) == B.Live{f1k60b_plant(), f1k60b_10_at315()} : B.Live}:
  {==}

def f1k60b_10_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f1k60b_plant(), f1k60b_10_at270()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f1k60b_plant(), f1k60b_10_at270()}, B.Live{f1k60b_plant(), f1k60b_10_at315()}, f1k60b_10_stage270(), f1k60b_10_from315())

def f1k60b_10_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60b_plant(), f1k60b_10_at225()}) == B.Live{f1k60b_plant(), f1k60b_10_at270()} : B.Live}:
  {==}

def f1k60b_10_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f1k60b_plant(), f1k60b_10_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f1k60b_plant(), f1k60b_10_at225()}, B.Live{f1k60b_plant(), f1k60b_10_at270()}, f1k60b_10_stage225(), f1k60b_10_from270())

def f1k60b_10_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60b_plant(), f1k60b_10_at180()}) == B.Live{f1k60b_plant(), f1k60b_10_at225()} : B.Live}:
  {==}

def f1k60b_10_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k60b_plant(), f1k60b_10_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f1k60b_plant(), f1k60b_10_at180()}, B.Live{f1k60b_plant(), f1k60b_10_at225()}, f1k60b_10_stage180(), f1k60b_10_from225())

def f1k60b_10_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60b_plant(), f1k60b_10_at135()}) == B.Live{f1k60b_plant(), f1k60b_10_at180()} : B.Live}:
  {==}

def f1k60b_10_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))))), B.Live{f1k60b_plant(), f1k60b_10_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k60b_plant(), f1k60b_10_at135()}, B.Live{f1k60b_plant(), f1k60b_10_at180()}, f1k60b_10_stage135(), f1k60b_10_from180())

def f1k60b_10_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60b_plant(), f1k60b_10_at90()}) == B.Live{f1k60b_plant(), f1k60b_10_at135()} : B.Live}:
  {==}

def f1k60b_10_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))))), B.Live{f1k60b_plant(), f1k60b_10_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))))), B.Live{f1k60b_plant(), f1k60b_10_at90()}, B.Live{f1k60b_plant(), f1k60b_10_at135()}, f1k60b_10_stage90(), f1k60b_10_from135())

def f1k60b_10_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60b_plant(), f1k60b_10_at45()}) == B.Live{f1k60b_plant(), f1k60b_10_at90()} : B.Live}:
  {==}

def f1k60b_10_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))))))), B.Live{f1k60b_plant(), f1k60b_10_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))))), B.Live{f1k60b_plant(), f1k60b_10_at45()}, B.Live{f1k60b_plant(), f1k60b_10_at90()}, f1k60b_10_stage45(), f1k60b_10_from90())

def f1k60b_10_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60b_plant(), f1k60b_10_at0()}) == B.Live{f1k60b_plant(), f1k60b_10_at45()} : B.Live}:
  {==}

def f1k60b_10_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))))))), B.Live{f1k60b_plant(), f1k60b_10_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))))))), B.Live{f1k60b_plant(), f1k60b_10_at0()}, B.Live{f1k60b_plant(), f1k60b_10_at45()}, f1k60b_10_stage0(), f1k60b_10_from45())

def f1k60b_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h3: {Open.half(Open.rot(e3)) == True{} : Bool}, +h9: {Open.half(Open.rot(e9)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k60b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k60b_plant(), f1k60b_10_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e3), True{}, h3) : {Blank.e_Live(Canon.fresh(f1k60b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k60b_plant(), f1k60b_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e9), False{}, h9) : {Blank.e_Live(Canon.fresh(f1k60b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k60b_plant(), f1k60b_start(Blank.e_Cell(B.flips_of(Open.rot(e3))), _)} : B.Live}
  f1k60b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k60b_10_sure:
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
  for +h9: {Open.half(Open.rot(e9)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))))))), Canon.fresh(f1k60b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60b_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k60b_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h9):
  Sure.open_sure(f1k60b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))))))), B.Live{f1k60b_plant(), f1k60b_10_at0()}, f1k60b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k60b_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h9), f1k60b_10_from0())

def f2k60b_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h3: {OpenT.half(Open.rot(e3)) == True{} : Bool}, +h9: {OpenT.half(Open.rot(e9)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k60b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k60b_plant(), f1k60b_10_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e3), True{}, h3) : {BlankN.e_Live(Canon.fresh(f2k60b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k60b_plant()), f2k60b_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e9), False{}, h9) : {BlankN.e_Live(Canon.fresh(f2k60b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k60b_plant()), f2k60b_start(BlankN.e_Cell(B.flips_of(Open.rot(e3))), _)} : B.Live}
  f2k60b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k60b_10_sure:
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
  for +h9: {OpenT.half(Open.rot(e9)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))))))), Canon.fresh(f2k60b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60b_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k60b_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h9):
  Sure.turned_sure(f2k60b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))))))), B.Live{f1k60b_plant(), f1k60b_10_at0()}, f2k60b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k60b_flat(), f2k60b_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h9), f1k60b_10_from0())

# ---- f1k60b_11: a leak after 415 ticks. e3 at 8, 0 starts with True{}, e9 at 3, 0 starts with True{} ----

def f1k60b_11_at0() -> B.State:
  f1k60b_start(Open.turned(True{}), Open.turned(True{}))

def f1k60b_11_at45() -> B.State:
  B.State{[B.Held{Some{M.Coal{}}, 9n, True{}, 0n, 2n, 2n, 0n}, B.Still{}, B.Smelt{1n, 2n, 0n, 7, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 451401088, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 75n], 5n, True{}, False{}}

def f1k60b_11_at90() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 3n, 1n, 2n}, B.Still{}, B.Smelt{2n, 2n, 0n, 12, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{1n, 3n, 0n, 29, 0n}, B.Smelt{9n, 4n, 0n, 36, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.One{M.Silicon{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [30n, 90n], 10n, True{}, False{}}

def f1k60b_11_at135() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 2n, 2n, 2n}, B.Still{}, B.Smelt{3n, 3n, 0n, 17, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 1n, 0n, 0, 0n}, B.Smelt{2n, 4n, 0n, 26, 1n}, B.Smelt{10n, 2n, 0n, 1, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Belt{M.Two{M.Coal{}, 344026880, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Silicon{}, 488552672, M.Silicon{}, 263066736, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [45n, 105n], 15n, True{}, False{}}

def f1k60b_11_at180() -> B.State:
  B.State{[B.Held{Some{M.Silicon{}}, 9n, True{}, 0n, 1n, 2n, 2n}, B.Still{}, B.Smelt{5n, 4n, 0n, 22, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 1n, 0n, 0, 0n}, B.Smelt{3n, 4n, 0n, 31, 1n}, B.Smelt{10n, 3n, 0n, 6, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Belt{M.Three{M.Coal{}, 516040320, M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.One{M.Silicon{}, 375809696}, 375809696, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [60n, 180n], 0n, True{}, False{}}

def f1k60b_11_at225() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 1n, 2n, 1n, 2n}, B.Still{}, B.Smelt{8n, 4n, 0n, 27, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Smelt{4n, 5n, 0n, 36, 1n}, B.Smelt{10n, 3n, 0n, 11, 3n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Sand{}, 344026880, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 357019200, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [135n, 195n], 5n, True{}, False{}}

def f1k60b_11_at270() -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 1n, 1n, 2n}, B.Still{}, B.Smelt{10n, 5n, 0n, 32, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Smelt{4n, 3n, 1n, 1, 1n}, B.Smelt{10n, 4n, 0n, 16, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Silicon{}, 450971680, M.Silicon{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [210n, 270n], 10n, True{}, False{}}

def f1k60b_11_at315() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 2n, 2n, 2n}, B.Still{}, B.Smelt{10n, 5n, 0n, 37, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{8n, 1n, 0n, 0, 0n}, B.Smelt{6n, 4n, 0n, 6, 1n}, B.Smelt{10n, 4n, 0n, 21, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 344026880, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 319438208, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [225n, 257n], 15n, True{}, False{}}

def f1k60b_11_at360() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 3n, 1n, 2n}, B.Still{}, B.Smelt{10n, 3n, 0n, 2, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{9n, 1n, 0n, 0, 0n}, B.Smelt{8n, 4n, 1n, 11, 1n}, B.Smelt{10n, 5n, 0n, 26, 3n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Silicon{}, 263066736, M.Silicon{}, 37580964}, 37580964, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [300n, 300n], 0n, True{}, False{}}

def f1k60b_11_at405() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 11n, False{}, 1n, 2n, 2n, 2n}, B.Still{}, B.Smelt{10n, 4n, 0n, 7, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Smelt{10n, 5n, 1n, 16, 1n}, B.Smelt{10n, 5n, 0n, 31, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 1n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 172013440}, 172013440, 0n}, B.Belt{M.Two{M.Sand{}, 344026880, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Coal{}, 357019200, M.Silicon{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [279n, 268n], 5n, True{}, False{}}

def f1k60b_11_from405() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 10n, B.Live{f1k60b_plant(), f1k60b_11_at405()}))):
  {==}

def f1k60b_11_stage360() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60b_plant(), f1k60b_11_at360()}) == B.Live{f1k60b_plant(), f1k60b_11_at405()} : B.Live}:
  {==}

def f1k60b_11_from360() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 10n), B.Live{f1k60b_plant(), f1k60b_11_at360()}))):
  Open.onward(45n, 10n, B.Live{f1k60b_plant(), f1k60b_11_at360()}, B.Live{f1k60b_plant(), f1k60b_11_at405()}, f1k60b_11_stage360(), f1k60b_11_from405())

def f1k60b_11_stage315() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60b_plant(), f1k60b_11_at315()}) == B.Live{f1k60b_plant(), f1k60b_11_at360()} : B.Live}:
  {==}

def f1k60b_11_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f1k60b_plant(), f1k60b_11_at315()}))):
  Open.onward(45n, Nat.add(45n, 10n), B.Live{f1k60b_plant(), f1k60b_11_at315()}, B.Live{f1k60b_plant(), f1k60b_11_at360()}, f1k60b_11_stage315(), f1k60b_11_from360())

def f1k60b_11_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60b_plant(), f1k60b_11_at270()}) == B.Live{f1k60b_plant(), f1k60b_11_at315()} : B.Live}:
  {==}

def f1k60b_11_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f1k60b_plant(), f1k60b_11_at270()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f1k60b_plant(), f1k60b_11_at270()}, B.Live{f1k60b_plant(), f1k60b_11_at315()}, f1k60b_11_stage270(), f1k60b_11_from315())

def f1k60b_11_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60b_plant(), f1k60b_11_at225()}) == B.Live{f1k60b_plant(), f1k60b_11_at270()} : B.Live}:
  {==}

def f1k60b_11_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f1k60b_plant(), f1k60b_11_at225()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f1k60b_plant(), f1k60b_11_at225()}, B.Live{f1k60b_plant(), f1k60b_11_at270()}, f1k60b_11_stage225(), f1k60b_11_from270())

def f1k60b_11_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60b_plant(), f1k60b_11_at180()}) == B.Live{f1k60b_plant(), f1k60b_11_at225()} : B.Live}:
  {==}

def f1k60b_11_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k60b_plant(), f1k60b_11_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f1k60b_plant(), f1k60b_11_at180()}, B.Live{f1k60b_plant(), f1k60b_11_at225()}, f1k60b_11_stage180(), f1k60b_11_from225())

def f1k60b_11_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60b_plant(), f1k60b_11_at135()}) == B.Live{f1k60b_plant(), f1k60b_11_at180()} : B.Live}:
  {==}

def f1k60b_11_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))))), B.Live{f1k60b_plant(), f1k60b_11_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k60b_plant(), f1k60b_11_at135()}, B.Live{f1k60b_plant(), f1k60b_11_at180()}, f1k60b_11_stage135(), f1k60b_11_from180())

def f1k60b_11_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60b_plant(), f1k60b_11_at90()}) == B.Live{f1k60b_plant(), f1k60b_11_at135()} : B.Live}:
  {==}

def f1k60b_11_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))))), B.Live{f1k60b_plant(), f1k60b_11_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))))), B.Live{f1k60b_plant(), f1k60b_11_at90()}, B.Live{f1k60b_plant(), f1k60b_11_at135()}, f1k60b_11_stage90(), f1k60b_11_from135())

def f1k60b_11_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60b_plant(), f1k60b_11_at45()}) == B.Live{f1k60b_plant(), f1k60b_11_at90()} : B.Live}:
  {==}

def f1k60b_11_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))))))), B.Live{f1k60b_plant(), f1k60b_11_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))))), B.Live{f1k60b_plant(), f1k60b_11_at45()}, B.Live{f1k60b_plant(), f1k60b_11_at90()}, f1k60b_11_stage45(), f1k60b_11_from90())

def f1k60b_11_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k60b_plant(), f1k60b_11_at0()}) == B.Live{f1k60b_plant(), f1k60b_11_at45()} : B.Live}:
  {==}

def f1k60b_11_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))))))), B.Live{f1k60b_plant(), f1k60b_11_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))))))), B.Live{f1k60b_plant(), f1k60b_11_at0()}, B.Live{f1k60b_plant(), f1k60b_11_at45()}, f1k60b_11_stage0(), f1k60b_11_from45())

def f1k60b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h3: {Open.half(Open.rot(e3)) == True{} : Bool}, +h9: {Open.half(Open.rot(e9)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k60b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k60b_plant(), f1k60b_11_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e3), True{}, h3) : {Blank.e_Live(Canon.fresh(f1k60b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k60b_plant(), f1k60b_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e9), True{}, h9) : {Blank.e_Live(Canon.fresh(f1k60b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k60b_plant(), f1k60b_start(Blank.e_Cell(B.flips_of(Open.rot(e3))), _)} : B.Live}
  f1k60b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k60b_11_sure:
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
  for +h9: {Open.half(Open.rot(e9)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))))))), Canon.fresh(f1k60b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60b_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k60b_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h9):
  Sure.open_sure(f1k60b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))))))), B.Live{f1k60b_plant(), f1k60b_11_at0()}, f1k60b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k60b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h9), f1k60b_11_from0())

def f2k60b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h3: {OpenT.half(Open.rot(e3)) == True{} : Bool}, +h9: {OpenT.half(Open.rot(e9)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k60b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k60b_plant(), f1k60b_11_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e3), True{}, h3) : {BlankN.e_Live(Canon.fresh(f2k60b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k60b_plant()), f2k60b_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e9), True{}, h9) : {BlankN.e_Live(Canon.fresh(f2k60b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k60b_plant()), f2k60b_start(BlankN.e_Cell(B.flips_of(Open.rot(e3))), _)} : B.Live}
  f2k60b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k60b_11_sure:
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
  for +h9: {OpenT.half(Open.rot(e9)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))))))), Canon.fresh(f2k60b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60b_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k60b_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h9):
  Sure.turned_sure(f2k60b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k60b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))))))), B.Live{f1k60b_plant(), f1k60b_11_at0()}, f2k60b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k60b_flat(), f2k60b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h3, h9), f1k60b_11_from0())
