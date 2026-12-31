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

# ==== f1k70a: F1 K70 36 B GateUnder-End-GateUnder-Inert-GateOver-Link ====

def f1k70a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, True{}, B.bool_at(o, 4n), True{}, True{}, B.bool_at(o, 7n), B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f1k70a_plant() -> B.Plant:
  B.Plant{[B.Gate{B.Under{}, None{}, B.Four{Some{6n}, Some{9n}, Some{3n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{9n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{4n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{1n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{1n}, Some{4n}, Some{8n}, Some{10n}}}, B.Gate{B.Over{}, None{}, B.Four{Some{7n}, Some{2n}, Some{5n}, Some{11n}}}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{0n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{6n, Game.East{}}]}, B.Track{43003360, False{}, Game.North{}, Some{7n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{8n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f1k70a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 8n, 0n, e0), Open.tile(B.Smelter{}, 4n, 0n, e1), Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e2), Open.tile(B.Smelter{}, 6n, 0n, e3), Open.tile(B.Node{}, 3n, 1n, e4), Open.tile(B.Smelter{}, 0n, 0n, e5), Open.tile(B.Smelter{}, 9n, 0n, e6), Open.tile(B.Underflow{}, 3n, 0n, e7), Open.tile(B.Overflow{}, 2n, 0n, e8), Open.phase(8n, 1n, None{}, e9)]}, [P.Inlet{3n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}], [Game.Link{3n, 1n}]}

def f1k70a_start(+c0: B.Cell, +c7: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c7, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f1k70a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k70a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), Blank.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f2k70a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 0n, 2n, e0), Open.tile(B.Smelter{}, 0n, 5n, e1), Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e2), Open.tile(B.Smelter{}, 0n, 3n, e3), Open.tile(B.Node{}, 1n, 7n, e4), Open.tile(B.Smelter{}, 0n, 9n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Underflow{}, 0n, 7n, e7), Open.tile(B.Overflow{}, 0n, 8n, e8), Open.phase(1n, 2n, None{}, e9)]}, [P.Inlet{0n, 7n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 8n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}], [Game.Link{1n, 7n}]}

def f2k70a_start(+c0: B.Cell, +c7: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c7, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f2k70a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k70a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k70a_plant()), f2k70a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), BlankN.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f1k70a_flat() -> M.Yes(Turn.flat_plant(f1k70a_plant())):
  {==}

# ---- f1k70a_000: a leak after 159 ticks. e0 at 8, 0 starts with False{}, e7 at 3, 0 starts with False{}, e8 at 2, 0 starts with False{} ----

def f1k70a_000_at0() -> B.State:
  f1k70a_start(Open.turned(False{}), Open.turned(False{}), Open.turned(False{}))

def f1k70a_000_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k70a_000_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f1k70a_000_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 10n, 0n, 6, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k70a_000_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k70a_plant(), f1k70a_000_at135()}))):
  {==}

def f1k70a_000_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k70a_plant(), f1k70a_000_at90()}) == B.Live{f1k70a_plant(), f1k70a_000_at135()} : B.Live}:
  {==}

def f1k70a_000_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k70a_plant(), f1k70a_000_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k70a_plant(), f1k70a_000_at90()}, B.Live{f1k70a_plant(), f1k70a_000_at135()}, f1k70a_000_stage90(), f1k70a_000_from135())

def f1k70a_000_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k70a_plant(), f1k70a_000_at45()}) == B.Live{f1k70a_plant(), f1k70a_000_at90()} : B.Live}:
  {==}

def f1k70a_000_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k70a_plant(), f1k70a_000_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k70a_plant(), f1k70a_000_at45()}, B.Live{f1k70a_plant(), f1k70a_000_at90()}, f1k70a_000_stage45(), f1k70a_000_from90())

def f1k70a_000_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k70a_plant(), f1k70a_000_at0()}) == B.Live{f1k70a_plant(), f1k70a_000_at45()} : B.Live}:
  {==}

def f1k70a_000_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k70a_plant(), f1k70a_000_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k70a_plant(), f1k70a_000_at0()}, B.Live{f1k70a_plant(), f1k70a_000_at45()}, f1k70a_000_stage0(), f1k70a_000_from45())

def f1k70a_000_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_000_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_start(_, Open.turned(False{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f1k70a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k70a_000_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k70a_000_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k70a_plant(), f1k70a_000_at0()}, f1k70a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k70a_000_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k70a_000_from0())

def f2k70a_000_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k70a_plant(), f1k70a_000_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k70a_plant()), f2k70a_start(_, OpenT.turned(False{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k70a_plant()), f2k70a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k70a_plant()), f2k70a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f2k70a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k70a_000_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k70a_000_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k70a_plant(), f1k70a_000_at0()}, f2k70a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k70a_flat(), f2k70a_000_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k70a_000_from0())

# ---- f1k70a_001: a leak after 159 ticks. e0 at 8, 0 starts with False{}, e7 at 3, 0 starts with False{}, e8 at 2, 0 starts with True{} ----

def f1k70a_001_at0() -> B.State:
  f1k70a_start(Open.turned(False{}), Open.turned(False{}), Open.turned(True{}))

def f1k70a_001_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k70a_001_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f1k70a_001_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 10n, 0n, 6, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k70a_001_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k70a_plant(), f1k70a_001_at135()}))):
  {==}

def f1k70a_001_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k70a_plant(), f1k70a_001_at90()}) == B.Live{f1k70a_plant(), f1k70a_001_at135()} : B.Live}:
  {==}

def f1k70a_001_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k70a_plant(), f1k70a_001_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k70a_plant(), f1k70a_001_at90()}, B.Live{f1k70a_plant(), f1k70a_001_at135()}, f1k70a_001_stage90(), f1k70a_001_from135())

def f1k70a_001_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k70a_plant(), f1k70a_001_at45()}) == B.Live{f1k70a_plant(), f1k70a_001_at90()} : B.Live}:
  {==}

def f1k70a_001_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k70a_plant(), f1k70a_001_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k70a_plant(), f1k70a_001_at45()}, B.Live{f1k70a_plant(), f1k70a_001_at90()}, f1k70a_001_stage45(), f1k70a_001_from90())

def f1k70a_001_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k70a_plant(), f1k70a_001_at0()}) == B.Live{f1k70a_plant(), f1k70a_001_at45()} : B.Live}:
  {==}

def f1k70a_001_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k70a_plant(), f1k70a_001_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k70a_plant(), f1k70a_001_at0()}, B.Live{f1k70a_plant(), f1k70a_001_at45()}, f1k70a_001_stage0(), f1k70a_001_from45())

def f1k70a_001_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_001_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_start(_, Open.turned(False{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f1k70a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k70a_001_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k70a_001_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k70a_plant(), f1k70a_001_at0()}, f1k70a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k70a_001_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k70a_001_from0())

def f2k70a_001_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k70a_plant(), f1k70a_001_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k70a_plant()), f2k70a_start(_, OpenT.turned(False{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k70a_plant()), f2k70a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k70a_plant()), f2k70a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f2k70a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k70a_001_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k70a_001_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k70a_plant(), f1k70a_001_at0()}, f2k70a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k70a_flat(), f2k70a_001_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k70a_001_from0())

# ---- f1k70a_010: a leak after 159 ticks. e0 at 8, 0 starts with False{}, e7 at 3, 0 starts with True{}, e8 at 2, 0 starts with False{} ----

def f1k70a_010_at0() -> B.State:
  f1k70a_start(Open.turned(False{}), Open.turned(True{}), Open.turned(False{}))

def f1k70a_010_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k70a_010_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f1k70a_010_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 10n, 0n, 6, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k70a_010_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k70a_plant(), f1k70a_010_at135()}))):
  {==}

def f1k70a_010_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k70a_plant(), f1k70a_010_at90()}) == B.Live{f1k70a_plant(), f1k70a_010_at135()} : B.Live}:
  {==}

def f1k70a_010_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k70a_plant(), f1k70a_010_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k70a_plant(), f1k70a_010_at90()}, B.Live{f1k70a_plant(), f1k70a_010_at135()}, f1k70a_010_stage90(), f1k70a_010_from135())

def f1k70a_010_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k70a_plant(), f1k70a_010_at45()}) == B.Live{f1k70a_plant(), f1k70a_010_at90()} : B.Live}:
  {==}

def f1k70a_010_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k70a_plant(), f1k70a_010_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k70a_plant(), f1k70a_010_at45()}, B.Live{f1k70a_plant(), f1k70a_010_at90()}, f1k70a_010_stage45(), f1k70a_010_from90())

def f1k70a_010_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k70a_plant(), f1k70a_010_at0()}) == B.Live{f1k70a_plant(), f1k70a_010_at45()} : B.Live}:
  {==}

def f1k70a_010_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k70a_plant(), f1k70a_010_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k70a_plant(), f1k70a_010_at0()}, B.Live{f1k70a_plant(), f1k70a_010_at45()}, f1k70a_010_stage0(), f1k70a_010_from45())

def f1k70a_010_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_010_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_start(_, Open.turned(True{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f1k70a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k70a_010_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k70a_010_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k70a_plant(), f1k70a_010_at0()}, f1k70a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k70a_010_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k70a_010_from0())

def f2k70a_010_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k70a_plant(), f1k70a_010_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k70a_plant()), f2k70a_start(_, OpenT.turned(True{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k70a_plant()), f2k70a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k70a_plant()), f2k70a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f2k70a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k70a_010_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k70a_010_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k70a_plant(), f1k70a_010_at0()}, f2k70a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k70a_flat(), f2k70a_010_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k70a_010_from0())

# ---- f1k70a_011: a leak after 159 ticks. e0 at 8, 0 starts with False{}, e7 at 3, 0 starts with True{}, e8 at 2, 0 starts with True{} ----

def f1k70a_011_at0() -> B.State:
  f1k70a_start(Open.turned(False{}), Open.turned(True{}), Open.turned(True{}))

def f1k70a_011_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k70a_011_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f1k70a_011_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 10n, 0n, 6, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k70a_011_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k70a_plant(), f1k70a_011_at135()}))):
  {==}

def f1k70a_011_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k70a_plant(), f1k70a_011_at90()}) == B.Live{f1k70a_plant(), f1k70a_011_at135()} : B.Live}:
  {==}

def f1k70a_011_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k70a_plant(), f1k70a_011_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k70a_plant(), f1k70a_011_at90()}, B.Live{f1k70a_plant(), f1k70a_011_at135()}, f1k70a_011_stage90(), f1k70a_011_from135())

def f1k70a_011_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k70a_plant(), f1k70a_011_at45()}) == B.Live{f1k70a_plant(), f1k70a_011_at90()} : B.Live}:
  {==}

def f1k70a_011_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k70a_plant(), f1k70a_011_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k70a_plant(), f1k70a_011_at45()}, B.Live{f1k70a_plant(), f1k70a_011_at90()}, f1k70a_011_stage45(), f1k70a_011_from90())

def f1k70a_011_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k70a_plant(), f1k70a_011_at0()}) == B.Live{f1k70a_plant(), f1k70a_011_at45()} : B.Live}:
  {==}

def f1k70a_011_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k70a_plant(), f1k70a_011_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k70a_plant(), f1k70a_011_at0()}, B.Live{f1k70a_plant(), f1k70a_011_at45()}, f1k70a_011_stage0(), f1k70a_011_from45())

def f1k70a_011_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_011_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_start(_, Open.turned(True{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f1k70a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k70a_011_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k70a_011_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k70a_plant(), f1k70a_011_at0()}, f1k70a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k70a_011_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k70a_011_from0())

def f2k70a_011_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k70a_plant(), f1k70a_011_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k70a_plant()), f2k70a_start(_, OpenT.turned(True{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k70a_plant()), f2k70a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k70a_plant()), f2k70a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f2k70a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k70a_011_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k70a_011_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k70a_plant(), f1k70a_011_at0()}, f2k70a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k70a_flat(), f2k70a_011_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k70a_011_from0())

# ---- f1k70a_100: a leak after 159 ticks. e0 at 8, 0 starts with True{}, e7 at 3, 0 starts with False{}, e8 at 2, 0 starts with False{} ----

def f1k70a_100_at0() -> B.State:
  f1k70a_start(Open.turned(True{}), Open.turned(False{}), Open.turned(False{}))

def f1k70a_100_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k70a_100_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f1k70a_100_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 10n, 0n, 6, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k70a_100_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k70a_plant(), f1k70a_100_at135()}))):
  {==}

def f1k70a_100_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k70a_plant(), f1k70a_100_at90()}) == B.Live{f1k70a_plant(), f1k70a_100_at135()} : B.Live}:
  {==}

def f1k70a_100_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k70a_plant(), f1k70a_100_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k70a_plant(), f1k70a_100_at90()}, B.Live{f1k70a_plant(), f1k70a_100_at135()}, f1k70a_100_stage90(), f1k70a_100_from135())

def f1k70a_100_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k70a_plant(), f1k70a_100_at45()}) == B.Live{f1k70a_plant(), f1k70a_100_at90()} : B.Live}:
  {==}

def f1k70a_100_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k70a_plant(), f1k70a_100_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k70a_plant(), f1k70a_100_at45()}, B.Live{f1k70a_plant(), f1k70a_100_at90()}, f1k70a_100_stage45(), f1k70a_100_from90())

def f1k70a_100_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k70a_plant(), f1k70a_100_at0()}) == B.Live{f1k70a_plant(), f1k70a_100_at45()} : B.Live}:
  {==}

def f1k70a_100_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k70a_plant(), f1k70a_100_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k70a_plant(), f1k70a_100_at0()}, B.Live{f1k70a_plant(), f1k70a_100_at45()}, f1k70a_100_stage0(), f1k70a_100_from45())

def f1k70a_100_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_100_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_start(_, Open.turned(False{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f1k70a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k70a_100_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k70a_100_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k70a_plant(), f1k70a_100_at0()}, f1k70a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k70a_100_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k70a_100_from0())

def f2k70a_100_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k70a_plant(), f1k70a_100_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k70a_plant()), f2k70a_start(_, OpenT.turned(False{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k70a_plant()), f2k70a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k70a_plant()), f2k70a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f2k70a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k70a_100_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k70a_100_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k70a_plant(), f1k70a_100_at0()}, f2k70a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k70a_flat(), f2k70a_100_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k70a_100_from0())

# ---- f1k70a_101: a leak after 159 ticks. e0 at 8, 0 starts with True{}, e7 at 3, 0 starts with False{}, e8 at 2, 0 starts with True{} ----

def f1k70a_101_at0() -> B.State:
  f1k70a_start(Open.turned(True{}), Open.turned(False{}), Open.turned(True{}))

def f1k70a_101_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k70a_101_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f1k70a_101_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 10n, 0n, 6, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k70a_101_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k70a_plant(), f1k70a_101_at135()}))):
  {==}

def f1k70a_101_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k70a_plant(), f1k70a_101_at90()}) == B.Live{f1k70a_plant(), f1k70a_101_at135()} : B.Live}:
  {==}

def f1k70a_101_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k70a_plant(), f1k70a_101_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k70a_plant(), f1k70a_101_at90()}, B.Live{f1k70a_plant(), f1k70a_101_at135()}, f1k70a_101_stage90(), f1k70a_101_from135())

def f1k70a_101_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k70a_plant(), f1k70a_101_at45()}) == B.Live{f1k70a_plant(), f1k70a_101_at90()} : B.Live}:
  {==}

def f1k70a_101_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k70a_plant(), f1k70a_101_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k70a_plant(), f1k70a_101_at45()}, B.Live{f1k70a_plant(), f1k70a_101_at90()}, f1k70a_101_stage45(), f1k70a_101_from90())

def f1k70a_101_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k70a_plant(), f1k70a_101_at0()}) == B.Live{f1k70a_plant(), f1k70a_101_at45()} : B.Live}:
  {==}

def f1k70a_101_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k70a_plant(), f1k70a_101_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k70a_plant(), f1k70a_101_at0()}, B.Live{f1k70a_plant(), f1k70a_101_at45()}, f1k70a_101_stage0(), f1k70a_101_from45())

def f1k70a_101_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_101_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_start(_, Open.turned(False{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f1k70a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k70a_101_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k70a_101_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k70a_plant(), f1k70a_101_at0()}, f1k70a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k70a_101_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k70a_101_from0())

def f2k70a_101_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k70a_plant(), f1k70a_101_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k70a_plant()), f2k70a_start(_, OpenT.turned(False{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k70a_plant()), f2k70a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k70a_plant()), f2k70a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f2k70a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k70a_101_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k70a_101_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k70a_plant(), f1k70a_101_at0()}, f2k70a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k70a_flat(), f2k70a_101_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k70a_101_from0())

# ---- f1k70a_110: a leak after 159 ticks. e0 at 8, 0 starts with True{}, e7 at 3, 0 starts with True{}, e8 at 2, 0 starts with False{} ----

def f1k70a_110_at0() -> B.State:
  f1k70a_start(Open.turned(True{}), Open.turned(True{}), Open.turned(False{}))

def f1k70a_110_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k70a_110_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f1k70a_110_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 10n, 0n, 6, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k70a_110_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k70a_plant(), f1k70a_110_at135()}))):
  {==}

def f1k70a_110_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k70a_plant(), f1k70a_110_at90()}) == B.Live{f1k70a_plant(), f1k70a_110_at135()} : B.Live}:
  {==}

def f1k70a_110_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k70a_plant(), f1k70a_110_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k70a_plant(), f1k70a_110_at90()}, B.Live{f1k70a_plant(), f1k70a_110_at135()}, f1k70a_110_stage90(), f1k70a_110_from135())

def f1k70a_110_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k70a_plant(), f1k70a_110_at45()}) == B.Live{f1k70a_plant(), f1k70a_110_at90()} : B.Live}:
  {==}

def f1k70a_110_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k70a_plant(), f1k70a_110_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k70a_plant(), f1k70a_110_at45()}, B.Live{f1k70a_plant(), f1k70a_110_at90()}, f1k70a_110_stage45(), f1k70a_110_from90())

def f1k70a_110_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k70a_plant(), f1k70a_110_at0()}) == B.Live{f1k70a_plant(), f1k70a_110_at45()} : B.Live}:
  {==}

def f1k70a_110_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k70a_plant(), f1k70a_110_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k70a_plant(), f1k70a_110_at0()}, B.Live{f1k70a_plant(), f1k70a_110_at45()}, f1k70a_110_stage0(), f1k70a_110_from45())

def f1k70a_110_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_110_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_start(_, Open.turned(True{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f1k70a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k70a_110_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k70a_110_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k70a_plant(), f1k70a_110_at0()}, f1k70a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k70a_110_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k70a_110_from0())

def f2k70a_110_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k70a_plant(), f1k70a_110_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k70a_plant()), f2k70a_start(_, OpenT.turned(True{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k70a_plant()), f2k70a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k70a_plant()), f2k70a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f2k70a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k70a_110_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k70a_110_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k70a_plant(), f1k70a_110_at0()}, f2k70a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k70a_flat(), f2k70a_110_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k70a_110_from0())

# ---- f1k70a_111: a leak after 159 ticks. e0 at 8, 0 starts with True{}, e7 at 3, 0 starts with True{}, e8 at 2, 0 starts with True{} ----

def f1k70a_111_at0() -> B.State:
  f1k70a_start(Open.turned(True{}), Open.turned(True{}), Open.turned(True{}))

def f1k70a_111_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k70a_111_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f1k70a_111_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 10n, 0n, 6, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k70a_111_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k70a_plant(), f1k70a_111_at135()}))):
  {==}

def f1k70a_111_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k70a_plant(), f1k70a_111_at90()}) == B.Live{f1k70a_plant(), f1k70a_111_at135()} : B.Live}:
  {==}

def f1k70a_111_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k70a_plant(), f1k70a_111_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k70a_plant(), f1k70a_111_at90()}, B.Live{f1k70a_plant(), f1k70a_111_at135()}, f1k70a_111_stage90(), f1k70a_111_from135())

def f1k70a_111_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k70a_plant(), f1k70a_111_at45()}) == B.Live{f1k70a_plant(), f1k70a_111_at90()} : B.Live}:
  {==}

def f1k70a_111_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k70a_plant(), f1k70a_111_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k70a_plant(), f1k70a_111_at45()}, B.Live{f1k70a_plant(), f1k70a_111_at90()}, f1k70a_111_stage45(), f1k70a_111_from90())

def f1k70a_111_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k70a_plant(), f1k70a_111_at0()}) == B.Live{f1k70a_plant(), f1k70a_111_at45()} : B.Live}:
  {==}

def f1k70a_111_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k70a_plant(), f1k70a_111_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k70a_plant(), f1k70a_111_at0()}, B.Live{f1k70a_plant(), f1k70a_111_at45()}, f1k70a_111_stage0(), f1k70a_111_from45())

def f1k70a_111_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_111_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_start(_, Open.turned(True{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k70a_plant(), f1k70a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f1k70a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k70a_111_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k70a_111_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f1k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k70a_plant(), f1k70a_111_at0()}, f1k70a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k70a_111_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k70a_111_from0())

def f2k70a_111_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k70a_plant(), f1k70a_111_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k70a_plant()), f2k70a_start(_, OpenT.turned(True{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k70a_plant()), f2k70a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k70a_plant()), f2k70a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f2k70a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k70a_111_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k70a_111_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f2k70a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k70a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k70a_plant(), f1k70a_111_at0()}, f2k70a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k70a_flat(), f2k70a_111_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k70a_111_from0())

# ==== f1k71a: F1 K71 36 B GateUnder-End-GateUnder-Inert-GateUnder-Link ====

def f1k71a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, True{}, B.bool_at(o, 4n), True{}, True{}, B.bool_at(o, 7n), B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f1k71a_plant() -> B.Plant:
  B.Plant{[B.Gate{B.Under{}, None{}, B.Four{Some{6n}, Some{9n}, Some{3n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{9n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{4n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{1n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{1n}, Some{4n}, Some{8n}, Some{10n}}}, B.Gate{B.Under{}, None{}, B.Four{Some{7n}, Some{2n}, Some{5n}, Some{11n}}}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{0n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{6n, Game.East{}}]}, B.Track{43003360, False{}, Game.North{}, Some{7n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{8n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f1k71a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 8n, 0n, e0), Open.tile(B.Smelter{}, 4n, 0n, e1), Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e2), Open.tile(B.Smelter{}, 6n, 0n, e3), Open.tile(B.Node{}, 3n, 1n, e4), Open.tile(B.Smelter{}, 0n, 0n, e5), Open.tile(B.Smelter{}, 9n, 0n, e6), Open.tile(B.Underflow{}, 3n, 0n, e7), Open.tile(B.Underflow{}, 2n, 0n, e8), Open.phase(8n, 1n, None{}, e9)]}, [P.Inlet{3n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}], [Game.Link{3n, 1n}]}

def f1k71a_start(+c0: B.Cell, +c7: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c7, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f1k71a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k71a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), Blank.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f2k71a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 0n, 2n, e0), Open.tile(B.Smelter{}, 0n, 5n, e1), Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e2), Open.tile(B.Smelter{}, 0n, 3n, e3), Open.tile(B.Node{}, 1n, 7n, e4), Open.tile(B.Smelter{}, 0n, 9n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Underflow{}, 0n, 7n, e7), Open.tile(B.Underflow{}, 0n, 8n, e8), Open.phase(1n, 2n, None{}, e9)]}, [P.Inlet{0n, 7n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 8n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}], [Game.Link{1n, 7n}]}

def f2k71a_start(+c0: B.Cell, +c7: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c7, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f2k71a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k71a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k71a_plant()), f2k71a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), BlankN.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f1k71a_flat() -> M.Yes(Turn.flat_plant(f1k71a_plant())):
  {==}

# ---- f1k71a_000: a leak after 237 ticks. e0 at 8, 0 starts with False{}, e7 at 3, 0 starts with False{}, e8 at 2, 0 starts with False{} ----

def f1k71a_000_at0() -> B.State:
  f1k71a_start(Open.turned(False{}), Open.turned(False{}), Open.turned(False{}))

def f1k71a_000_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 3n, 0n, 11, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k71a_000_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 5n, 0n, 16, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Smelt{6n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [30n, 30n], 10n, True{}, False{}}

def f1k71a_000_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{9n, 8n, 0n, 21, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k71a_000_at180() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 26, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 3n, 0n, 7, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 488552672}, 488552672, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [0n, 0n], 0n, True{}, False{}}

def f1k71a_000_at225() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 31, 3n}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 7n, 1n, 12, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [15n, 15n], 5n, True{}, False{}}

def f1k71a_000_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 12n, B.Live{f1k71a_plant(), f1k71a_000_at225()}))):
  {==}

def f1k71a_000_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_000_at180()}) == B.Live{f1k71a_plant(), f1k71a_000_at225()} : B.Live}:
  {==}

def f1k71a_000_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 12n), B.Live{f1k71a_plant(), f1k71a_000_at180()}))):
  Open.onward(45n, 12n, B.Live{f1k71a_plant(), f1k71a_000_at180()}, B.Live{f1k71a_plant(), f1k71a_000_at225()}, f1k71a_000_stage180(), f1k71a_000_from225())

def f1k71a_000_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_000_at135()}) == B.Live{f1k71a_plant(), f1k71a_000_at180()} : B.Live}:
  {==}

def f1k71a_000_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f1k71a_plant(), f1k71a_000_at135()}))):
  Open.onward(45n, Nat.add(45n, 12n), B.Live{f1k71a_plant(), f1k71a_000_at135()}, B.Live{f1k71a_plant(), f1k71a_000_at180()}, f1k71a_000_stage135(), f1k71a_000_from180())

def f1k71a_000_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_000_at90()}) == B.Live{f1k71a_plant(), f1k71a_000_at135()} : B.Live}:
  {==}

def f1k71a_000_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f1k71a_plant(), f1k71a_000_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f1k71a_plant(), f1k71a_000_at90()}, B.Live{f1k71a_plant(), f1k71a_000_at135()}, f1k71a_000_stage90(), f1k71a_000_from135())

def f1k71a_000_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_000_at45()}) == B.Live{f1k71a_plant(), f1k71a_000_at90()} : B.Live}:
  {==}

def f1k71a_000_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f1k71a_plant(), f1k71a_000_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f1k71a_plant(), f1k71a_000_at45()}, B.Live{f1k71a_plant(), f1k71a_000_at90()}, f1k71a_000_stage45(), f1k71a_000_from90())

def f1k71a_000_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_000_at0()}) == B.Live{f1k71a_plant(), f1k71a_000_at45()} : B.Live}:
  {==}

def f1k71a_000_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f1k71a_plant(), f1k71a_000_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f1k71a_plant(), f1k71a_000_at0()}, B.Live{f1k71a_plant(), f1k71a_000_at45()}, f1k71a_000_stage0(), f1k71a_000_from45())

def f1k71a_000_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_000_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_start(_, Open.turned(False{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f1k71a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k71a_000_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k71a_000_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f1k71a_plant(), f1k71a_000_at0()}, f1k71a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k71a_000_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k71a_000_from0())

def f2k71a_000_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k71a_plant(), f1k71a_000_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k71a_plant()), f2k71a_start(_, OpenT.turned(False{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k71a_plant()), f2k71a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k71a_plant()), f2k71a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f2k71a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k71a_000_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k71a_000_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f1k71a_plant(), f1k71a_000_at0()}, f2k71a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k71a_flat(), f2k71a_000_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k71a_000_from0())

# ---- f1k71a_001: a leak after 237 ticks. e0 at 8, 0 starts with False{}, e7 at 3, 0 starts with False{}, e8 at 2, 0 starts with True{} ----

def f1k71a_001_at0() -> B.State:
  f1k71a_start(Open.turned(False{}), Open.turned(False{}), Open.turned(True{}))

def f1k71a_001_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 3n, 0n, 11, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k71a_001_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 5n, 0n, 16, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Smelt{6n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [30n, 30n], 10n, True{}, False{}}

def f1k71a_001_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{9n, 8n, 0n, 21, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k71a_001_at180() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 26, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 3n, 0n, 7, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 488552672}, 488552672, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [0n, 0n], 0n, True{}, False{}}

def f1k71a_001_at225() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 31, 3n}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 7n, 1n, 12, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [15n, 15n], 5n, True{}, False{}}

def f1k71a_001_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 12n, B.Live{f1k71a_plant(), f1k71a_001_at225()}))):
  {==}

def f1k71a_001_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_001_at180()}) == B.Live{f1k71a_plant(), f1k71a_001_at225()} : B.Live}:
  {==}

def f1k71a_001_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 12n), B.Live{f1k71a_plant(), f1k71a_001_at180()}))):
  Open.onward(45n, 12n, B.Live{f1k71a_plant(), f1k71a_001_at180()}, B.Live{f1k71a_plant(), f1k71a_001_at225()}, f1k71a_001_stage180(), f1k71a_001_from225())

def f1k71a_001_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_001_at135()}) == B.Live{f1k71a_plant(), f1k71a_001_at180()} : B.Live}:
  {==}

def f1k71a_001_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f1k71a_plant(), f1k71a_001_at135()}))):
  Open.onward(45n, Nat.add(45n, 12n), B.Live{f1k71a_plant(), f1k71a_001_at135()}, B.Live{f1k71a_plant(), f1k71a_001_at180()}, f1k71a_001_stage135(), f1k71a_001_from180())

def f1k71a_001_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_001_at90()}) == B.Live{f1k71a_plant(), f1k71a_001_at135()} : B.Live}:
  {==}

def f1k71a_001_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f1k71a_plant(), f1k71a_001_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f1k71a_plant(), f1k71a_001_at90()}, B.Live{f1k71a_plant(), f1k71a_001_at135()}, f1k71a_001_stage90(), f1k71a_001_from135())

def f1k71a_001_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_001_at45()}) == B.Live{f1k71a_plant(), f1k71a_001_at90()} : B.Live}:
  {==}

def f1k71a_001_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f1k71a_plant(), f1k71a_001_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f1k71a_plant(), f1k71a_001_at45()}, B.Live{f1k71a_plant(), f1k71a_001_at90()}, f1k71a_001_stage45(), f1k71a_001_from90())

def f1k71a_001_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_001_at0()}) == B.Live{f1k71a_plant(), f1k71a_001_at45()} : B.Live}:
  {==}

def f1k71a_001_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f1k71a_plant(), f1k71a_001_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f1k71a_plant(), f1k71a_001_at0()}, B.Live{f1k71a_plant(), f1k71a_001_at45()}, f1k71a_001_stage0(), f1k71a_001_from45())

def f1k71a_001_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_001_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_start(_, Open.turned(False{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f1k71a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k71a_001_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k71a_001_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f1k71a_plant(), f1k71a_001_at0()}, f1k71a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k71a_001_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k71a_001_from0())

def f2k71a_001_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k71a_plant(), f1k71a_001_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k71a_plant()), f2k71a_start(_, OpenT.turned(False{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k71a_plant()), f2k71a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k71a_plant()), f2k71a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f2k71a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k71a_001_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k71a_001_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f1k71a_plant(), f1k71a_001_at0()}, f2k71a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k71a_flat(), f2k71a_001_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k71a_001_from0())

# ---- f1k71a_010: a leak after 237 ticks. e0 at 8, 0 starts with False{}, e7 at 3, 0 starts with True{}, e8 at 2, 0 starts with False{} ----

def f1k71a_010_at0() -> B.State:
  f1k71a_start(Open.turned(False{}), Open.turned(True{}), Open.turned(False{}))

def f1k71a_010_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 3n, 0n, 11, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k71a_010_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 5n, 0n, 16, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Smelt{6n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [30n, 30n], 10n, True{}, False{}}

def f1k71a_010_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{9n, 8n, 0n, 21, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k71a_010_at180() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 26, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 3n, 0n, 7, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 488552672}, 488552672, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [0n, 0n], 0n, True{}, False{}}

def f1k71a_010_at225() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 31, 3n}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 7n, 1n, 12, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [15n, 15n], 5n, True{}, False{}}

def f1k71a_010_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 12n, B.Live{f1k71a_plant(), f1k71a_010_at225()}))):
  {==}

def f1k71a_010_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_010_at180()}) == B.Live{f1k71a_plant(), f1k71a_010_at225()} : B.Live}:
  {==}

def f1k71a_010_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 12n), B.Live{f1k71a_plant(), f1k71a_010_at180()}))):
  Open.onward(45n, 12n, B.Live{f1k71a_plant(), f1k71a_010_at180()}, B.Live{f1k71a_plant(), f1k71a_010_at225()}, f1k71a_010_stage180(), f1k71a_010_from225())

def f1k71a_010_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_010_at135()}) == B.Live{f1k71a_plant(), f1k71a_010_at180()} : B.Live}:
  {==}

def f1k71a_010_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f1k71a_plant(), f1k71a_010_at135()}))):
  Open.onward(45n, Nat.add(45n, 12n), B.Live{f1k71a_plant(), f1k71a_010_at135()}, B.Live{f1k71a_plant(), f1k71a_010_at180()}, f1k71a_010_stage135(), f1k71a_010_from180())

def f1k71a_010_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_010_at90()}) == B.Live{f1k71a_plant(), f1k71a_010_at135()} : B.Live}:
  {==}

def f1k71a_010_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f1k71a_plant(), f1k71a_010_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f1k71a_plant(), f1k71a_010_at90()}, B.Live{f1k71a_plant(), f1k71a_010_at135()}, f1k71a_010_stage90(), f1k71a_010_from135())

def f1k71a_010_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_010_at45()}) == B.Live{f1k71a_plant(), f1k71a_010_at90()} : B.Live}:
  {==}

def f1k71a_010_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f1k71a_plant(), f1k71a_010_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f1k71a_plant(), f1k71a_010_at45()}, B.Live{f1k71a_plant(), f1k71a_010_at90()}, f1k71a_010_stage45(), f1k71a_010_from90())

def f1k71a_010_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_010_at0()}) == B.Live{f1k71a_plant(), f1k71a_010_at45()} : B.Live}:
  {==}

def f1k71a_010_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f1k71a_plant(), f1k71a_010_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f1k71a_plant(), f1k71a_010_at0()}, B.Live{f1k71a_plant(), f1k71a_010_at45()}, f1k71a_010_stage0(), f1k71a_010_from45())

def f1k71a_010_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_010_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_start(_, Open.turned(True{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f1k71a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k71a_010_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k71a_010_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f1k71a_plant(), f1k71a_010_at0()}, f1k71a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k71a_010_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k71a_010_from0())

def f2k71a_010_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k71a_plant(), f1k71a_010_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k71a_plant()), f2k71a_start(_, OpenT.turned(True{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k71a_plant()), f2k71a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k71a_plant()), f2k71a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f2k71a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k71a_010_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k71a_010_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f1k71a_plant(), f1k71a_010_at0()}, f2k71a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k71a_flat(), f2k71a_010_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k71a_010_from0())

# ---- f1k71a_011: a leak after 237 ticks. e0 at 8, 0 starts with False{}, e7 at 3, 0 starts with True{}, e8 at 2, 0 starts with True{} ----

def f1k71a_011_at0() -> B.State:
  f1k71a_start(Open.turned(False{}), Open.turned(True{}), Open.turned(True{}))

def f1k71a_011_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 3n, 0n, 11, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k71a_011_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 5n, 0n, 16, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Smelt{6n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [30n, 30n], 10n, True{}, False{}}

def f1k71a_011_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{9n, 8n, 0n, 21, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k71a_011_at180() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 26, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 3n, 0n, 7, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 488552672}, 488552672, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [0n, 0n], 0n, True{}, False{}}

def f1k71a_011_at225() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 31, 3n}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 7n, 1n, 12, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [15n, 15n], 5n, True{}, False{}}

def f1k71a_011_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 12n, B.Live{f1k71a_plant(), f1k71a_011_at225()}))):
  {==}

def f1k71a_011_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_011_at180()}) == B.Live{f1k71a_plant(), f1k71a_011_at225()} : B.Live}:
  {==}

def f1k71a_011_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 12n), B.Live{f1k71a_plant(), f1k71a_011_at180()}))):
  Open.onward(45n, 12n, B.Live{f1k71a_plant(), f1k71a_011_at180()}, B.Live{f1k71a_plant(), f1k71a_011_at225()}, f1k71a_011_stage180(), f1k71a_011_from225())

def f1k71a_011_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_011_at135()}) == B.Live{f1k71a_plant(), f1k71a_011_at180()} : B.Live}:
  {==}

def f1k71a_011_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f1k71a_plant(), f1k71a_011_at135()}))):
  Open.onward(45n, Nat.add(45n, 12n), B.Live{f1k71a_plant(), f1k71a_011_at135()}, B.Live{f1k71a_plant(), f1k71a_011_at180()}, f1k71a_011_stage135(), f1k71a_011_from180())

def f1k71a_011_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_011_at90()}) == B.Live{f1k71a_plant(), f1k71a_011_at135()} : B.Live}:
  {==}

def f1k71a_011_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f1k71a_plant(), f1k71a_011_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f1k71a_plant(), f1k71a_011_at90()}, B.Live{f1k71a_plant(), f1k71a_011_at135()}, f1k71a_011_stage90(), f1k71a_011_from135())

def f1k71a_011_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_011_at45()}) == B.Live{f1k71a_plant(), f1k71a_011_at90()} : B.Live}:
  {==}

def f1k71a_011_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f1k71a_plant(), f1k71a_011_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f1k71a_plant(), f1k71a_011_at45()}, B.Live{f1k71a_plant(), f1k71a_011_at90()}, f1k71a_011_stage45(), f1k71a_011_from90())

def f1k71a_011_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_011_at0()}) == B.Live{f1k71a_plant(), f1k71a_011_at45()} : B.Live}:
  {==}

def f1k71a_011_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f1k71a_plant(), f1k71a_011_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f1k71a_plant(), f1k71a_011_at0()}, B.Live{f1k71a_plant(), f1k71a_011_at45()}, f1k71a_011_stage0(), f1k71a_011_from45())

def f1k71a_011_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_011_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_start(_, Open.turned(True{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f1k71a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k71a_011_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k71a_011_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f1k71a_plant(), f1k71a_011_at0()}, f1k71a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k71a_011_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k71a_011_from0())

def f2k71a_011_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k71a_plant(), f1k71a_011_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k71a_plant()), f2k71a_start(_, OpenT.turned(True{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k71a_plant()), f2k71a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k71a_plant()), f2k71a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f2k71a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k71a_011_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k71a_011_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f1k71a_plant(), f1k71a_011_at0()}, f2k71a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k71a_flat(), f2k71a_011_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k71a_011_from0())

# ---- f1k71a_100: a leak after 250 ticks. e0 at 8, 0 starts with True{}, e7 at 3, 0 starts with False{}, e8 at 2, 0 starts with False{} ----

def f1k71a_100_at0() -> B.State:
  f1k71a_start(Open.turned(True{}), Open.turned(False{}), Open.turned(False{}))

def f1k71a_100_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 3n, 0n, 11, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k71a_100_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 5n, 0n, 16, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [30n, 30n], 10n, True{}, False{}}

def f1k71a_100_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{9n, 8n, 0n, 21, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{8n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k71a_100_at180() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 26, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 4n, 0n, 13, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 488552672}, 488552672, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [0n, 0n], 0n, True{}, False{}}

def f1k71a_100_at225() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 31, 3n}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 7n, 0n, 18, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 2n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 300647712, M.Coal{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [15n, 15n], 5n, True{}, False{}}

def f1k71a_100_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 25n, B.Live{f1k71a_plant(), f1k71a_100_at225()}))):
  {==}

def f1k71a_100_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_100_at180()}) == B.Live{f1k71a_plant(), f1k71a_100_at225()} : B.Live}:
  {==}

def f1k71a_100_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 25n), B.Live{f1k71a_plant(), f1k71a_100_at180()}))):
  Open.onward(45n, 25n, B.Live{f1k71a_plant(), f1k71a_100_at180()}, B.Live{f1k71a_plant(), f1k71a_100_at225()}, f1k71a_100_stage180(), f1k71a_100_from225())

def f1k71a_100_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_100_at135()}) == B.Live{f1k71a_plant(), f1k71a_100_at180()} : B.Live}:
  {==}

def f1k71a_100_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 25n)), B.Live{f1k71a_plant(), f1k71a_100_at135()}))):
  Open.onward(45n, Nat.add(45n, 25n), B.Live{f1k71a_plant(), f1k71a_100_at135()}, B.Live{f1k71a_plant(), f1k71a_100_at180()}, f1k71a_100_stage135(), f1k71a_100_from180())

def f1k71a_100_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_100_at90()}) == B.Live{f1k71a_plant(), f1k71a_100_at135()} : B.Live}:
  {==}

def f1k71a_100_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))), B.Live{f1k71a_plant(), f1k71a_100_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 25n)), B.Live{f1k71a_plant(), f1k71a_100_at90()}, B.Live{f1k71a_plant(), f1k71a_100_at135()}, f1k71a_100_stage90(), f1k71a_100_from135())

def f1k71a_100_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_100_at45()}) == B.Live{f1k71a_plant(), f1k71a_100_at90()} : B.Live}:
  {==}

def f1k71a_100_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n)))), B.Live{f1k71a_plant(), f1k71a_100_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))), B.Live{f1k71a_plant(), f1k71a_100_at45()}, B.Live{f1k71a_plant(), f1k71a_100_at90()}, f1k71a_100_stage45(), f1k71a_100_from90())

def f1k71a_100_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_100_at0()}) == B.Live{f1k71a_plant(), f1k71a_100_at45()} : B.Live}:
  {==}

def f1k71a_100_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), B.Live{f1k71a_plant(), f1k71a_100_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n)))), B.Live{f1k71a_plant(), f1k71a_100_at0()}, B.Live{f1k71a_plant(), f1k71a_100_at45()}, f1k71a_100_stage0(), f1k71a_100_from45())

def f1k71a_100_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_100_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_start(_, Open.turned(False{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f1k71a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k71a_100_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k71a_100_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), B.Live{f1k71a_plant(), f1k71a_100_at0()}, f1k71a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k71a_100_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k71a_100_from0())

def f2k71a_100_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k71a_plant(), f1k71a_100_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k71a_plant()), f2k71a_start(_, OpenT.turned(False{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k71a_plant()), f2k71a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k71a_plant()), f2k71a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f2k71a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k71a_100_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k71a_100_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), B.Live{f1k71a_plant(), f1k71a_100_at0()}, f2k71a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k71a_flat(), f2k71a_100_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k71a_100_from0())

# ---- f1k71a_101: a leak after 250 ticks. e0 at 8, 0 starts with True{}, e7 at 3, 0 starts with False{}, e8 at 2, 0 starts with True{} ----

def f1k71a_101_at0() -> B.State:
  f1k71a_start(Open.turned(True{}), Open.turned(False{}), Open.turned(True{}))

def f1k71a_101_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 3n, 0n, 11, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k71a_101_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 5n, 0n, 16, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [30n, 30n], 10n, True{}, False{}}

def f1k71a_101_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{9n, 8n, 0n, 21, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{8n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k71a_101_at180() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 26, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 4n, 0n, 13, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 488552672}, 488552672, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [0n, 0n], 0n, True{}, False{}}

def f1k71a_101_at225() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 31, 3n}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 7n, 0n, 18, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 2n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 300647712, M.Coal{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [15n, 15n], 5n, True{}, False{}}

def f1k71a_101_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 25n, B.Live{f1k71a_plant(), f1k71a_101_at225()}))):
  {==}

def f1k71a_101_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_101_at180()}) == B.Live{f1k71a_plant(), f1k71a_101_at225()} : B.Live}:
  {==}

def f1k71a_101_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 25n), B.Live{f1k71a_plant(), f1k71a_101_at180()}))):
  Open.onward(45n, 25n, B.Live{f1k71a_plant(), f1k71a_101_at180()}, B.Live{f1k71a_plant(), f1k71a_101_at225()}, f1k71a_101_stage180(), f1k71a_101_from225())

def f1k71a_101_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_101_at135()}) == B.Live{f1k71a_plant(), f1k71a_101_at180()} : B.Live}:
  {==}

def f1k71a_101_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 25n)), B.Live{f1k71a_plant(), f1k71a_101_at135()}))):
  Open.onward(45n, Nat.add(45n, 25n), B.Live{f1k71a_plant(), f1k71a_101_at135()}, B.Live{f1k71a_plant(), f1k71a_101_at180()}, f1k71a_101_stage135(), f1k71a_101_from180())

def f1k71a_101_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_101_at90()}) == B.Live{f1k71a_plant(), f1k71a_101_at135()} : B.Live}:
  {==}

def f1k71a_101_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))), B.Live{f1k71a_plant(), f1k71a_101_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 25n)), B.Live{f1k71a_plant(), f1k71a_101_at90()}, B.Live{f1k71a_plant(), f1k71a_101_at135()}, f1k71a_101_stage90(), f1k71a_101_from135())

def f1k71a_101_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_101_at45()}) == B.Live{f1k71a_plant(), f1k71a_101_at90()} : B.Live}:
  {==}

def f1k71a_101_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n)))), B.Live{f1k71a_plant(), f1k71a_101_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))), B.Live{f1k71a_plant(), f1k71a_101_at45()}, B.Live{f1k71a_plant(), f1k71a_101_at90()}, f1k71a_101_stage45(), f1k71a_101_from90())

def f1k71a_101_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_101_at0()}) == B.Live{f1k71a_plant(), f1k71a_101_at45()} : B.Live}:
  {==}

def f1k71a_101_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), B.Live{f1k71a_plant(), f1k71a_101_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n)))), B.Live{f1k71a_plant(), f1k71a_101_at0()}, B.Live{f1k71a_plant(), f1k71a_101_at45()}, f1k71a_101_stage0(), f1k71a_101_from45())

def f1k71a_101_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_101_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_start(_, Open.turned(False{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f1k71a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k71a_101_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k71a_101_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), B.Live{f1k71a_plant(), f1k71a_101_at0()}, f1k71a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k71a_101_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k71a_101_from0())

def f2k71a_101_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k71a_plant(), f1k71a_101_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k71a_plant()), f2k71a_start(_, OpenT.turned(False{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k71a_plant()), f2k71a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k71a_plant()), f2k71a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f2k71a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k71a_101_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k71a_101_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), B.Live{f1k71a_plant(), f1k71a_101_at0()}, f2k71a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k71a_flat(), f2k71a_101_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k71a_101_from0())

# ---- f1k71a_110: a leak after 250 ticks. e0 at 8, 0 starts with True{}, e7 at 3, 0 starts with True{}, e8 at 2, 0 starts with False{} ----

def f1k71a_110_at0() -> B.State:
  f1k71a_start(Open.turned(True{}), Open.turned(True{}), Open.turned(False{}))

def f1k71a_110_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 3n, 0n, 11, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k71a_110_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 5n, 0n, 16, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [30n, 30n], 10n, True{}, False{}}

def f1k71a_110_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{9n, 8n, 0n, 21, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{8n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k71a_110_at180() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 26, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 4n, 0n, 13, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 488552672}, 488552672, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [0n, 0n], 0n, True{}, False{}}

def f1k71a_110_at225() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 31, 3n}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 7n, 0n, 18, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Stock{0n, 2n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 300647712, M.Coal{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [15n, 15n], 5n, True{}, False{}}

def f1k71a_110_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 25n, B.Live{f1k71a_plant(), f1k71a_110_at225()}))):
  {==}

def f1k71a_110_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_110_at180()}) == B.Live{f1k71a_plant(), f1k71a_110_at225()} : B.Live}:
  {==}

def f1k71a_110_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 25n), B.Live{f1k71a_plant(), f1k71a_110_at180()}))):
  Open.onward(45n, 25n, B.Live{f1k71a_plant(), f1k71a_110_at180()}, B.Live{f1k71a_plant(), f1k71a_110_at225()}, f1k71a_110_stage180(), f1k71a_110_from225())

def f1k71a_110_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_110_at135()}) == B.Live{f1k71a_plant(), f1k71a_110_at180()} : B.Live}:
  {==}

def f1k71a_110_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 25n)), B.Live{f1k71a_plant(), f1k71a_110_at135()}))):
  Open.onward(45n, Nat.add(45n, 25n), B.Live{f1k71a_plant(), f1k71a_110_at135()}, B.Live{f1k71a_plant(), f1k71a_110_at180()}, f1k71a_110_stage135(), f1k71a_110_from180())

def f1k71a_110_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_110_at90()}) == B.Live{f1k71a_plant(), f1k71a_110_at135()} : B.Live}:
  {==}

def f1k71a_110_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))), B.Live{f1k71a_plant(), f1k71a_110_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 25n)), B.Live{f1k71a_plant(), f1k71a_110_at90()}, B.Live{f1k71a_plant(), f1k71a_110_at135()}, f1k71a_110_stage90(), f1k71a_110_from135())

def f1k71a_110_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_110_at45()}) == B.Live{f1k71a_plant(), f1k71a_110_at90()} : B.Live}:
  {==}

def f1k71a_110_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n)))), B.Live{f1k71a_plant(), f1k71a_110_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))), B.Live{f1k71a_plant(), f1k71a_110_at45()}, B.Live{f1k71a_plant(), f1k71a_110_at90()}, f1k71a_110_stage45(), f1k71a_110_from90())

def f1k71a_110_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_110_at0()}) == B.Live{f1k71a_plant(), f1k71a_110_at45()} : B.Live}:
  {==}

def f1k71a_110_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), B.Live{f1k71a_plant(), f1k71a_110_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n)))), B.Live{f1k71a_plant(), f1k71a_110_at0()}, B.Live{f1k71a_plant(), f1k71a_110_at45()}, f1k71a_110_stage0(), f1k71a_110_from45())

def f1k71a_110_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_110_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_start(_, Open.turned(True{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f1k71a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k71a_110_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k71a_110_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), B.Live{f1k71a_plant(), f1k71a_110_at0()}, f1k71a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k71a_110_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k71a_110_from0())

def f2k71a_110_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k71a_plant(), f1k71a_110_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k71a_plant()), f2k71a_start(_, OpenT.turned(True{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k71a_plant()), f2k71a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k71a_plant()), f2k71a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f2k71a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k71a_110_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k71a_110_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), B.Live{f1k71a_plant(), f1k71a_110_at0()}, f2k71a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k71a_flat(), f2k71a_110_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k71a_110_from0())

# ---- f1k71a_111: a leak after 250 ticks. e0 at 8, 0 starts with True{}, e7 at 3, 0 starts with True{}, e8 at 2, 0 starts with True{} ----

def f1k71a_111_at0() -> B.State:
  f1k71a_start(Open.turned(True{}), Open.turned(True{}), Open.turned(True{}))

def f1k71a_111_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 3n, 0n, 11, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k71a_111_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 5n, 0n, 16, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [30n, 30n], 10n, True{}, False{}}

def f1k71a_111_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{9n, 8n, 0n, 21, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{8n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k71a_111_at180() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 26, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 4n, 0n, 13, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 488552672}, 488552672, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [0n, 0n], 0n, True{}, False{}}

def f1k71a_111_at225() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 31, 3n}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 7n, 0n, 18, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Stock{0n, 2n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 300647712, M.Coal{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 15n, 12n], [15n, 15n], 5n, True{}, False{}}

def f1k71a_111_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 25n, B.Live{f1k71a_plant(), f1k71a_111_at225()}))):
  {==}

def f1k71a_111_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_111_at180()}) == B.Live{f1k71a_plant(), f1k71a_111_at225()} : B.Live}:
  {==}

def f1k71a_111_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 25n), B.Live{f1k71a_plant(), f1k71a_111_at180()}))):
  Open.onward(45n, 25n, B.Live{f1k71a_plant(), f1k71a_111_at180()}, B.Live{f1k71a_plant(), f1k71a_111_at225()}, f1k71a_111_stage180(), f1k71a_111_from225())

def f1k71a_111_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_111_at135()}) == B.Live{f1k71a_plant(), f1k71a_111_at180()} : B.Live}:
  {==}

def f1k71a_111_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 25n)), B.Live{f1k71a_plant(), f1k71a_111_at135()}))):
  Open.onward(45n, Nat.add(45n, 25n), B.Live{f1k71a_plant(), f1k71a_111_at135()}, B.Live{f1k71a_plant(), f1k71a_111_at180()}, f1k71a_111_stage135(), f1k71a_111_from180())

def f1k71a_111_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_111_at90()}) == B.Live{f1k71a_plant(), f1k71a_111_at135()} : B.Live}:
  {==}

def f1k71a_111_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))), B.Live{f1k71a_plant(), f1k71a_111_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 25n)), B.Live{f1k71a_plant(), f1k71a_111_at90()}, B.Live{f1k71a_plant(), f1k71a_111_at135()}, f1k71a_111_stage90(), f1k71a_111_from135())

def f1k71a_111_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_111_at45()}) == B.Live{f1k71a_plant(), f1k71a_111_at90()} : B.Live}:
  {==}

def f1k71a_111_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n)))), B.Live{f1k71a_plant(), f1k71a_111_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))), B.Live{f1k71a_plant(), f1k71a_111_at45()}, B.Live{f1k71a_plant(), f1k71a_111_at90()}, f1k71a_111_stage45(), f1k71a_111_from90())

def f1k71a_111_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k71a_plant(), f1k71a_111_at0()}) == B.Live{f1k71a_plant(), f1k71a_111_at45()} : B.Live}:
  {==}

def f1k71a_111_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), B.Live{f1k71a_plant(), f1k71a_111_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n)))), B.Live{f1k71a_plant(), f1k71a_111_at0()}, B.Live{f1k71a_plant(), f1k71a_111_at45()}, f1k71a_111_stage0(), f1k71a_111_from45())

def f1k71a_111_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_111_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_start(_, Open.turned(True{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k71a_plant(), f1k71a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f1k71a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k71a_111_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), Canon.fresh(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k71a_111_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f1k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), B.Live{f1k71a_plant(), f1k71a_111_at0()}, f1k71a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k71a_111_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k71a_111_from0())

def f2k71a_111_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k71a_plant(), f1k71a_111_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k71a_plant()), f2k71a_start(_, OpenT.turned(True{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k71a_plant()), f2k71a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k71a_plant()), f2k71a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f2k71a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k71a_111_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), Canon.fresh(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k71a_111_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f2k71a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k71a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), B.Live{f1k71a_plant(), f1k71a_111_at0()}, f2k71a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k71a_flat(), f2k71a_111_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k71a_111_from0())

# ==== f1k72a: F1 K72 37 B GateUnder-End-GateOver-Inert-GateOver-Link ====

def f1k72a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, True{}, B.bool_at(o, 4n), True{}, True{}, B.bool_at(o, 7n), B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f1k72a_plant() -> B.Plant:
  B.Plant{[B.Gate{B.Under{}, None{}, B.Four{Some{6n}, Some{9n}, Some{3n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{9n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{4n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.South{}}, B.Way{13n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{1n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Gate{B.Over{}, None{}, B.Four{Some{1n}, Some{4n}, Some{8n}, Some{10n}}}, B.Gate{B.Over{}, None{}, B.Four{Some{7n}, Some{2n}, Some{5n}, Some{11n}}}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{0n, Game.South{}}, B.Way{3n, Game.West{}}, B.Way{6n, Game.East{}}]}, B.Track{43003360, False{}, Game.North{}, Some{7n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{8n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 15n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f1k72a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 8n, 0n, e0), Open.tile(B.Smelter{}, 4n, 0n, e1), Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e2), Open.tile(B.Smelter{}, 6n, 0n, e3), Open.tile(B.Node{}, 3n, 1n, e4), Open.tile(B.Smelter{}, 0n, 0n, e5), Open.tile(B.Smelter{}, 9n, 0n, e6), Open.tile(B.Overflow{}, 3n, 0n, e7), Open.tile(B.Overflow{}, 2n, 0n, e8), Open.phase(8n, 1n, None{}, e9)]}, [P.Inlet{3n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}], [Game.Link{3n, 1n}]}

def f1k72a_start(+c0: B.Cell, +c7: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c7, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f1k72a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k72a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), Blank.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f2k72a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 0n, 2n, e0), Open.tile(B.Smelter{}, 0n, 5n, e1), Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e2), Open.tile(B.Smelter{}, 0n, 3n, e3), Open.tile(B.Node{}, 1n, 7n, e4), Open.tile(B.Smelter{}, 0n, 9n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Overflow{}, 0n, 7n, e7), Open.tile(B.Overflow{}, 0n, 8n, e8), Open.phase(1n, 2n, None{}, e9)]}, [P.Inlet{0n, 7n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 8n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}, P.Outlet{1n, 8n, Game.East{}}], [Game.Link{1n, 7n}]}

def f2k72a_start(+c0: B.Cell, +c7: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c7, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f2k72a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k72a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k72a_plant()), f2k72a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), BlankN.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f1k72a_flat() -> M.Yes(Turn.flat_plant(f1k72a_plant())):
  {==}

# ---- f1k72a_000: a leak after 159 ticks. e0 at 8, 0 starts with False{}, e7 at 3, 0 starts with False{}, e8 at 2, 0 starts with False{} ----

def f1k72a_000_at0() -> B.State:
  f1k72a_start(Open.turned(False{}), Open.turned(False{}), Open.turned(False{}))

def f1k72a_000_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f1k72a_000_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f1k72a_000_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 10n, 0n, 6, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k72a_000_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k72a_plant(), f1k72a_000_at135()}))):
  {==}

def f1k72a_000_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k72a_plant(), f1k72a_000_at90()}) == B.Live{f1k72a_plant(), f1k72a_000_at135()} : B.Live}:
  {==}

def f1k72a_000_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k72a_plant(), f1k72a_000_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k72a_plant(), f1k72a_000_at90()}, B.Live{f1k72a_plant(), f1k72a_000_at135()}, f1k72a_000_stage90(), f1k72a_000_from135())

def f1k72a_000_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k72a_plant(), f1k72a_000_at45()}) == B.Live{f1k72a_plant(), f1k72a_000_at90()} : B.Live}:
  {==}

def f1k72a_000_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k72a_plant(), f1k72a_000_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k72a_plant(), f1k72a_000_at45()}, B.Live{f1k72a_plant(), f1k72a_000_at90()}, f1k72a_000_stage45(), f1k72a_000_from90())

def f1k72a_000_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k72a_plant(), f1k72a_000_at0()}) == B.Live{f1k72a_plant(), f1k72a_000_at45()} : B.Live}:
  {==}

def f1k72a_000_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k72a_plant(), f1k72a_000_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k72a_plant(), f1k72a_000_at0()}, B.Live{f1k72a_plant(), f1k72a_000_at45()}, f1k72a_000_stage0(), f1k72a_000_from45())

def f1k72a_000_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_000_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_start(_, Open.turned(False{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f1k72a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k72a_000_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k72a_000_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k72a_plant(), f1k72a_000_at0()}, f1k72a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k72a_000_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k72a_000_from0())

def f2k72a_000_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k72a_plant(), f1k72a_000_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k72a_plant()), f2k72a_start(_, OpenT.turned(False{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k72a_plant()), f2k72a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k72a_plant()), f2k72a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f2k72a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k72a_000_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k72a_000_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k72a_plant(), f1k72a_000_at0()}, f2k72a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k72a_flat(), f2k72a_000_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k72a_000_from0())

# ---- f1k72a_001: a leak after 159 ticks. e0 at 8, 0 starts with False{}, e7 at 3, 0 starts with False{}, e8 at 2, 0 starts with True{} ----

def f1k72a_001_at0() -> B.State:
  f1k72a_start(Open.turned(False{}), Open.turned(False{}), Open.turned(True{}))

def f1k72a_001_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f1k72a_001_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f1k72a_001_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 10n, 0n, 6, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k72a_001_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k72a_plant(), f1k72a_001_at135()}))):
  {==}

def f1k72a_001_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k72a_plant(), f1k72a_001_at90()}) == B.Live{f1k72a_plant(), f1k72a_001_at135()} : B.Live}:
  {==}

def f1k72a_001_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k72a_plant(), f1k72a_001_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k72a_plant(), f1k72a_001_at90()}, B.Live{f1k72a_plant(), f1k72a_001_at135()}, f1k72a_001_stage90(), f1k72a_001_from135())

def f1k72a_001_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k72a_plant(), f1k72a_001_at45()}) == B.Live{f1k72a_plant(), f1k72a_001_at90()} : B.Live}:
  {==}

def f1k72a_001_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k72a_plant(), f1k72a_001_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k72a_plant(), f1k72a_001_at45()}, B.Live{f1k72a_plant(), f1k72a_001_at90()}, f1k72a_001_stage45(), f1k72a_001_from90())

def f1k72a_001_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k72a_plant(), f1k72a_001_at0()}) == B.Live{f1k72a_plant(), f1k72a_001_at45()} : B.Live}:
  {==}

def f1k72a_001_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k72a_plant(), f1k72a_001_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k72a_plant(), f1k72a_001_at0()}, B.Live{f1k72a_plant(), f1k72a_001_at45()}, f1k72a_001_stage0(), f1k72a_001_from45())

def f1k72a_001_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_001_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_start(_, Open.turned(False{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f1k72a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k72a_001_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k72a_001_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k72a_plant(), f1k72a_001_at0()}, f1k72a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k72a_001_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k72a_001_from0())

def f2k72a_001_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k72a_plant(), f1k72a_001_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k72a_plant()), f2k72a_start(_, OpenT.turned(False{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k72a_plant()), f2k72a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k72a_plant()), f2k72a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f2k72a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k72a_001_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k72a_001_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k72a_plant(), f1k72a_001_at0()}, f2k72a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k72a_flat(), f2k72a_001_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k72a_001_from0())

# ---- f1k72a_010: a leak after 159 ticks. e0 at 8, 0 starts with False{}, e7 at 3, 0 starts with True{}, e8 at 2, 0 starts with False{} ----

def f1k72a_010_at0() -> B.State:
  f1k72a_start(Open.turned(False{}), Open.turned(True{}), Open.turned(False{}))

def f1k72a_010_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f1k72a_010_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f1k72a_010_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 10n, 0n, 6, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k72a_010_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k72a_plant(), f1k72a_010_at135()}))):
  {==}

def f1k72a_010_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k72a_plant(), f1k72a_010_at90()}) == B.Live{f1k72a_plant(), f1k72a_010_at135()} : B.Live}:
  {==}

def f1k72a_010_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k72a_plant(), f1k72a_010_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k72a_plant(), f1k72a_010_at90()}, B.Live{f1k72a_plant(), f1k72a_010_at135()}, f1k72a_010_stage90(), f1k72a_010_from135())

def f1k72a_010_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k72a_plant(), f1k72a_010_at45()}) == B.Live{f1k72a_plant(), f1k72a_010_at90()} : B.Live}:
  {==}

def f1k72a_010_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k72a_plant(), f1k72a_010_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k72a_plant(), f1k72a_010_at45()}, B.Live{f1k72a_plant(), f1k72a_010_at90()}, f1k72a_010_stage45(), f1k72a_010_from90())

def f1k72a_010_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k72a_plant(), f1k72a_010_at0()}) == B.Live{f1k72a_plant(), f1k72a_010_at45()} : B.Live}:
  {==}

def f1k72a_010_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k72a_plant(), f1k72a_010_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k72a_plant(), f1k72a_010_at0()}, B.Live{f1k72a_plant(), f1k72a_010_at45()}, f1k72a_010_stage0(), f1k72a_010_from45())

def f1k72a_010_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_010_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_start(_, Open.turned(True{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f1k72a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k72a_010_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k72a_010_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k72a_plant(), f1k72a_010_at0()}, f1k72a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k72a_010_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k72a_010_from0())

def f2k72a_010_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k72a_plant(), f1k72a_010_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k72a_plant()), f2k72a_start(_, OpenT.turned(True{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k72a_plant()), f2k72a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k72a_plant()), f2k72a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f2k72a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k72a_010_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k72a_010_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k72a_plant(), f1k72a_010_at0()}, f2k72a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k72a_flat(), f2k72a_010_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k72a_010_from0())

# ---- f1k72a_011: a leak after 159 ticks. e0 at 8, 0 starts with False{}, e7 at 3, 0 starts with True{}, e8 at 2, 0 starts with True{} ----

def f1k72a_011_at0() -> B.State:
  f1k72a_start(Open.turned(False{}), Open.turned(True{}), Open.turned(True{}))

def f1k72a_011_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f1k72a_011_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f1k72a_011_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 10n, 0n, 6, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k72a_011_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k72a_plant(), f1k72a_011_at135()}))):
  {==}

def f1k72a_011_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k72a_plant(), f1k72a_011_at90()}) == B.Live{f1k72a_plant(), f1k72a_011_at135()} : B.Live}:
  {==}

def f1k72a_011_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k72a_plant(), f1k72a_011_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k72a_plant(), f1k72a_011_at90()}, B.Live{f1k72a_plant(), f1k72a_011_at135()}, f1k72a_011_stage90(), f1k72a_011_from135())

def f1k72a_011_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k72a_plant(), f1k72a_011_at45()}) == B.Live{f1k72a_plant(), f1k72a_011_at90()} : B.Live}:
  {==}

def f1k72a_011_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k72a_plant(), f1k72a_011_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k72a_plant(), f1k72a_011_at45()}, B.Live{f1k72a_plant(), f1k72a_011_at90()}, f1k72a_011_stage45(), f1k72a_011_from90())

def f1k72a_011_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k72a_plant(), f1k72a_011_at0()}) == B.Live{f1k72a_plant(), f1k72a_011_at45()} : B.Live}:
  {==}

def f1k72a_011_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k72a_plant(), f1k72a_011_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k72a_plant(), f1k72a_011_at0()}, B.Live{f1k72a_plant(), f1k72a_011_at45()}, f1k72a_011_stage0(), f1k72a_011_from45())

def f1k72a_011_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_011_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_start(_, Open.turned(True{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f1k72a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k72a_011_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k72a_011_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k72a_plant(), f1k72a_011_at0()}, f1k72a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k72a_011_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k72a_011_from0())

def f2k72a_011_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k72a_plant(), f1k72a_011_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k72a_plant()), f2k72a_start(_, OpenT.turned(True{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k72a_plant()), f2k72a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k72a_plant()), f2k72a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f2k72a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k72a_011_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k72a_011_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k72a_plant(), f1k72a_011_at0()}, f2k72a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k72a_flat(), f2k72a_011_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k72a_011_from0())

# ---- f1k72a_100: a leak after 159 ticks. e0 at 8, 0 starts with True{}, e7 at 3, 0 starts with False{}, e8 at 2, 0 starts with False{} ----

def f1k72a_100_at0() -> B.State:
  f1k72a_start(Open.turned(True{}), Open.turned(False{}), Open.turned(False{}))

def f1k72a_100_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f1k72a_100_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f1k72a_100_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 10n, 0n, 6, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k72a_100_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k72a_plant(), f1k72a_100_at135()}))):
  {==}

def f1k72a_100_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k72a_plant(), f1k72a_100_at90()}) == B.Live{f1k72a_plant(), f1k72a_100_at135()} : B.Live}:
  {==}

def f1k72a_100_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k72a_plant(), f1k72a_100_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k72a_plant(), f1k72a_100_at90()}, B.Live{f1k72a_plant(), f1k72a_100_at135()}, f1k72a_100_stage90(), f1k72a_100_from135())

def f1k72a_100_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k72a_plant(), f1k72a_100_at45()}) == B.Live{f1k72a_plant(), f1k72a_100_at90()} : B.Live}:
  {==}

def f1k72a_100_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k72a_plant(), f1k72a_100_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k72a_plant(), f1k72a_100_at45()}, B.Live{f1k72a_plant(), f1k72a_100_at90()}, f1k72a_100_stage45(), f1k72a_100_from90())

def f1k72a_100_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k72a_plant(), f1k72a_100_at0()}) == B.Live{f1k72a_plant(), f1k72a_100_at45()} : B.Live}:
  {==}

def f1k72a_100_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k72a_plant(), f1k72a_100_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k72a_plant(), f1k72a_100_at0()}, B.Live{f1k72a_plant(), f1k72a_100_at45()}, f1k72a_100_stage0(), f1k72a_100_from45())

def f1k72a_100_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_100_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_start(_, Open.turned(False{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f1k72a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k72a_100_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k72a_100_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k72a_plant(), f1k72a_100_at0()}, f1k72a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k72a_100_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k72a_100_from0())

def f2k72a_100_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k72a_plant(), f1k72a_100_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k72a_plant()), f2k72a_start(_, OpenT.turned(False{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k72a_plant()), f2k72a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k72a_plant()), f2k72a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f2k72a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k72a_100_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k72a_100_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k72a_plant(), f1k72a_100_at0()}, f2k72a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k72a_flat(), f2k72a_100_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k72a_100_from0())

# ---- f1k72a_101: a leak after 159 ticks. e0 at 8, 0 starts with True{}, e7 at 3, 0 starts with False{}, e8 at 2, 0 starts with True{} ----

def f1k72a_101_at0() -> B.State:
  f1k72a_start(Open.turned(True{}), Open.turned(False{}), Open.turned(True{}))

def f1k72a_101_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f1k72a_101_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f1k72a_101_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 10n, 0n, 6, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k72a_101_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k72a_plant(), f1k72a_101_at135()}))):
  {==}

def f1k72a_101_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k72a_plant(), f1k72a_101_at90()}) == B.Live{f1k72a_plant(), f1k72a_101_at135()} : B.Live}:
  {==}

def f1k72a_101_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k72a_plant(), f1k72a_101_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k72a_plant(), f1k72a_101_at90()}, B.Live{f1k72a_plant(), f1k72a_101_at135()}, f1k72a_101_stage90(), f1k72a_101_from135())

def f1k72a_101_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k72a_plant(), f1k72a_101_at45()}) == B.Live{f1k72a_plant(), f1k72a_101_at90()} : B.Live}:
  {==}

def f1k72a_101_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k72a_plant(), f1k72a_101_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k72a_plant(), f1k72a_101_at45()}, B.Live{f1k72a_plant(), f1k72a_101_at90()}, f1k72a_101_stage45(), f1k72a_101_from90())

def f1k72a_101_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k72a_plant(), f1k72a_101_at0()}) == B.Live{f1k72a_plant(), f1k72a_101_at45()} : B.Live}:
  {==}

def f1k72a_101_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k72a_plant(), f1k72a_101_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k72a_plant(), f1k72a_101_at0()}, B.Live{f1k72a_plant(), f1k72a_101_at45()}, f1k72a_101_stage0(), f1k72a_101_from45())

def f1k72a_101_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_101_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_start(_, Open.turned(False{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f1k72a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k72a_101_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k72a_101_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k72a_plant(), f1k72a_101_at0()}, f1k72a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k72a_101_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k72a_101_from0())

def f2k72a_101_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k72a_plant(), f1k72a_101_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k72a_plant()), f2k72a_start(_, OpenT.turned(False{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k72a_plant()), f2k72a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k72a_plant()), f2k72a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f2k72a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k72a_101_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k72a_101_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k72a_plant(), f1k72a_101_at0()}, f2k72a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k72a_flat(), f2k72a_101_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k72a_101_from0())

# ---- f1k72a_110: a leak after 159 ticks. e0 at 8, 0 starts with True{}, e7 at 3, 0 starts with True{}, e8 at 2, 0 starts with False{} ----

def f1k72a_110_at0() -> B.State:
  f1k72a_start(Open.turned(True{}), Open.turned(True{}), Open.turned(False{}))

def f1k72a_110_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f1k72a_110_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f1k72a_110_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 10n, 0n, 6, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k72a_110_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k72a_plant(), f1k72a_110_at135()}))):
  {==}

def f1k72a_110_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k72a_plant(), f1k72a_110_at90()}) == B.Live{f1k72a_plant(), f1k72a_110_at135()} : B.Live}:
  {==}

def f1k72a_110_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k72a_plant(), f1k72a_110_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k72a_plant(), f1k72a_110_at90()}, B.Live{f1k72a_plant(), f1k72a_110_at135()}, f1k72a_110_stage90(), f1k72a_110_from135())

def f1k72a_110_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k72a_plant(), f1k72a_110_at45()}) == B.Live{f1k72a_plant(), f1k72a_110_at90()} : B.Live}:
  {==}

def f1k72a_110_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k72a_plant(), f1k72a_110_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k72a_plant(), f1k72a_110_at45()}, B.Live{f1k72a_plant(), f1k72a_110_at90()}, f1k72a_110_stage45(), f1k72a_110_from90())

def f1k72a_110_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k72a_plant(), f1k72a_110_at0()}) == B.Live{f1k72a_plant(), f1k72a_110_at45()} : B.Live}:
  {==}

def f1k72a_110_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k72a_plant(), f1k72a_110_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k72a_plant(), f1k72a_110_at0()}, B.Live{f1k72a_plant(), f1k72a_110_at45()}, f1k72a_110_stage0(), f1k72a_110_from45())

def f1k72a_110_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_110_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_start(_, Open.turned(True{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f1k72a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k72a_110_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k72a_110_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k72a_plant(), f1k72a_110_at0()}, f1k72a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k72a_110_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k72a_110_from0())

def f2k72a_110_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k72a_plant(), f1k72a_110_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k72a_plant()), f2k72a_start(_, OpenT.turned(True{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k72a_plant()), f2k72a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k72a_plant()), f2k72a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f2k72a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k72a_110_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k72a_110_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k72a_plant(), f1k72a_110_at0()}, f2k72a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k72a_flat(), f2k72a_110_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k72a_110_from0())

# ---- f1k72a_111: a leak after 159 ticks. e0 at 8, 0 starts with True{}, e7 at 3, 0 starts with True{}, e8 at 2, 0 starts with True{} ----

def f1k72a_111_at0() -> B.State:
  f1k72a_start(Open.turned(True{}), Open.turned(True{}), Open.turned(True{}))

def f1k72a_111_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f1k72a_111_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f1k72a_111_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 10n, 0n, 6, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k72a_111_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k72a_plant(), f1k72a_111_at135()}))):
  {==}

def f1k72a_111_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k72a_plant(), f1k72a_111_at90()}) == B.Live{f1k72a_plant(), f1k72a_111_at135()} : B.Live}:
  {==}

def f1k72a_111_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k72a_plant(), f1k72a_111_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k72a_plant(), f1k72a_111_at90()}, B.Live{f1k72a_plant(), f1k72a_111_at135()}, f1k72a_111_stage90(), f1k72a_111_from135())

def f1k72a_111_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k72a_plant(), f1k72a_111_at45()}) == B.Live{f1k72a_plant(), f1k72a_111_at90()} : B.Live}:
  {==}

def f1k72a_111_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k72a_plant(), f1k72a_111_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k72a_plant(), f1k72a_111_at45()}, B.Live{f1k72a_plant(), f1k72a_111_at90()}, f1k72a_111_stage45(), f1k72a_111_from90())

def f1k72a_111_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k72a_plant(), f1k72a_111_at0()}) == B.Live{f1k72a_plant(), f1k72a_111_at45()} : B.Live}:
  {==}

def f1k72a_111_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k72a_plant(), f1k72a_111_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k72a_plant(), f1k72a_111_at0()}, B.Live{f1k72a_plant(), f1k72a_111_at45()}, f1k72a_111_stage0(), f1k72a_111_from45())

def f1k72a_111_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_111_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_start(_, Open.turned(True{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k72a_plant(), f1k72a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f1k72a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k72a_111_sure:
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
  for +h7: {Open.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {Open.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k72a_111_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f1k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k72a_plant(), f1k72a_111_at0()}, f1k72a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k72a_111_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k72a_111_from0())

def f2k72a_111_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k72a_plant(), f1k72a_111_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k72a_plant()), f2k72a_start(_, OpenT.turned(True{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k72a_plant()), f2k72a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k72a_plant()), f2k72a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f2k72a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k72a_111_sure:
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
  for +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}
  for +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k72a_111_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f2k72a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k72a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k72a_plant(), f1k72a_111_at0()}, f2k72a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k72a_flat(), f2k72a_111_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f1k72a_111_from0())
