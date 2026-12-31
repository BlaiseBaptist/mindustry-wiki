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

# ==== f1k20a: F1 K20 12 B End-GateUnder-Inert-GateOver-Link-GateOver ====

def f1k20a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, B.bool_at(o, 1n), True{}, True{}, B.bool_at(o, 4n), B.bool_at(o, 5n), True{}, True{}, B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f1k20a_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{5n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{8n, Game.West{}}]}, B.Gate{B.Over{}, None{}, B.Four{Some{5n}, Some{11n}, Some{9n}, Some{2n}}}, B.Span{True{}, True{}, Some{B.Way{3n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{4n, Game.North{}}, B.Way{6n, Game.East{}}, B.Way{7n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{6n}, Some{12n}, Some{7n}, Some{3n}}}, B.Gate{B.Over{}, None{}, B.Four{Some{0n}, Some{10n}, Some{1n}, Some{8n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{4n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.East{}}, B.Way{2n, Game.East{}}]}, B.Track{43003360, False{}, Game.South{}, Some{5n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{1n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f1k20a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 4n, 0n, e0), Open.tile(B.Overflow{}, 2n, 1n, e1), Open.phase(2n, 0n, Some{Game.Link{8n, 0n}}, e2), Open.phase(8n, 0n, None{}, e3), Open.tile(B.Underflow{}, 8n, 1n, e4), Open.tile(B.Overflow{}, 3n, 1n, e5), Open.tile(B.Smelter{}, 9n, 0n, e6), Open.tile(B.Smelter{}, 6n, 0n, e7), Open.tile(B.Node{}, 3n, 0n, e8), Open.tile(B.Smelter{}, 0n, 0n, e9)]}, [P.Inlet{3n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 1n, Game.North{}}], [Game.Link{3n, 0n}]}

def f1k20a_start(+c1: B.Cell, +c4: B.Cell, +c5: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, c1, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c4, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f1k20a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k20a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), Blank.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f2k20a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 5n, e0), Open.tile(B.Overflow{}, 1n, 8n, e1), Open.phase(0n, 8n, Some{Game.Link{0n, 2n}}, e2), Open.phase(0n, 2n, None{}, e3), Open.tile(B.Underflow{}, 1n, 2n, e4), Open.tile(B.Overflow{}, 1n, 7n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Smelter{}, 0n, 3n, e7), Open.tile(B.Node{}, 0n, 7n, e8), Open.tile(B.Smelter{}, 0n, 9n, e9)]}, [P.Inlet{1n, 7n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 8n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 2n, Game.East{}}], [Game.Link{0n, 7n}]}

def f2k20a_start(+c1: B.Cell, +c4: B.Cell, +c5: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, c1, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c4, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f2k20a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k20a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k20a_plant()), f2k20a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), BlankN.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f1k20a_flat() -> M.Yes(Turn.flat_plant(f1k20a_plant())):
  {==}

# ---- f1k20a_000: a leak after 159 ticks. e1 at 2, 1 starts with False{}, e4 at 8, 1 starts with False{}, e5 at 3, 1 starts with False{} ----

def f1k20a_000_at0() -> B.State:
  f1k20a_start(Open.turned(False{}), Open.turned(False{}), Open.turned(False{}))

def f1k20a_000_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k20a_000_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f1k20a_000_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k20a_000_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k20a_plant(), f1k20a_000_at135()}))):
  {==}

def f1k20a_000_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k20a_plant(), f1k20a_000_at90()}) == B.Live{f1k20a_plant(), f1k20a_000_at135()} : B.Live}:
  {==}

def f1k20a_000_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k20a_plant(), f1k20a_000_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k20a_plant(), f1k20a_000_at90()}, B.Live{f1k20a_plant(), f1k20a_000_at135()}, f1k20a_000_stage90(), f1k20a_000_from135())

def f1k20a_000_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k20a_plant(), f1k20a_000_at45()}) == B.Live{f1k20a_plant(), f1k20a_000_at90()} : B.Live}:
  {==}

def f1k20a_000_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k20a_plant(), f1k20a_000_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k20a_plant(), f1k20a_000_at45()}, B.Live{f1k20a_plant(), f1k20a_000_at90()}, f1k20a_000_stage45(), f1k20a_000_from90())

def f1k20a_000_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k20a_plant(), f1k20a_000_at0()}) == B.Live{f1k20a_plant(), f1k20a_000_at45()} : B.Live}:
  {==}

def f1k20a_000_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k20a_plant(), f1k20a_000_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k20a_plant(), f1k20a_000_at0()}, B.Live{f1k20a_plant(), f1k20a_000_at45()}, f1k20a_000_stage0(), f1k20a_000_from45())

def f1k20a_000_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_000_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_start(_, Open.turned(False{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f1k20a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k20a_000_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k20a_000_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k20a_plant(), f1k20a_000_at0()}, f1k20a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k20a_000_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k20a_000_from0())

def f2k20a_000_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k20a_plant(), f1k20a_000_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k20a_plant()), f2k20a_start(_, OpenT.turned(False{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k20a_plant()), f2k20a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k20a_plant()), f2k20a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f2k20a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k20a_000_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k20a_000_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k20a_plant(), f1k20a_000_at0()}, f2k20a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k20a_flat(), f2k20a_000_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k20a_000_from0())

# ---- f1k20a_001: a leak after 159 ticks. e1 at 2, 1 starts with True{}, e4 at 8, 1 starts with False{}, e5 at 3, 1 starts with False{} ----

def f1k20a_001_at0() -> B.State:
  f1k20a_start(Open.turned(True{}), Open.turned(False{}), Open.turned(False{}))

def f1k20a_001_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k20a_001_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f1k20a_001_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k20a_001_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k20a_plant(), f1k20a_001_at135()}))):
  {==}

def f1k20a_001_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k20a_plant(), f1k20a_001_at90()}) == B.Live{f1k20a_plant(), f1k20a_001_at135()} : B.Live}:
  {==}

def f1k20a_001_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k20a_plant(), f1k20a_001_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k20a_plant(), f1k20a_001_at90()}, B.Live{f1k20a_plant(), f1k20a_001_at135()}, f1k20a_001_stage90(), f1k20a_001_from135())

def f1k20a_001_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k20a_plant(), f1k20a_001_at45()}) == B.Live{f1k20a_plant(), f1k20a_001_at90()} : B.Live}:
  {==}

def f1k20a_001_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k20a_plant(), f1k20a_001_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k20a_plant(), f1k20a_001_at45()}, B.Live{f1k20a_plant(), f1k20a_001_at90()}, f1k20a_001_stage45(), f1k20a_001_from90())

def f1k20a_001_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k20a_plant(), f1k20a_001_at0()}) == B.Live{f1k20a_plant(), f1k20a_001_at45()} : B.Live}:
  {==}

def f1k20a_001_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k20a_plant(), f1k20a_001_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k20a_plant(), f1k20a_001_at0()}, B.Live{f1k20a_plant(), f1k20a_001_at45()}, f1k20a_001_stage0(), f1k20a_001_from45())

def f1k20a_001_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_001_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_start(_, Open.turned(False{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f1k20a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k20a_001_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k20a_001_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k20a_plant(), f1k20a_001_at0()}, f1k20a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k20a_001_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k20a_001_from0())

def f2k20a_001_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k20a_plant(), f1k20a_001_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k20a_plant()), f2k20a_start(_, OpenT.turned(False{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k20a_plant()), f2k20a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k20a_plant()), f2k20a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f2k20a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k20a_001_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k20a_001_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k20a_plant(), f1k20a_001_at0()}, f2k20a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k20a_flat(), f2k20a_001_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k20a_001_from0())

# ---- f1k20a_010: a leak after 159 ticks. e1 at 2, 1 starts with False{}, e4 at 8, 1 starts with False{}, e5 at 3, 1 starts with True{} ----

def f1k20a_010_at0() -> B.State:
  f1k20a_start(Open.turned(False{}), Open.turned(False{}), Open.turned(True{}))

def f1k20a_010_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k20a_010_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f1k20a_010_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k20a_010_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k20a_plant(), f1k20a_010_at135()}))):
  {==}

def f1k20a_010_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k20a_plant(), f1k20a_010_at90()}) == B.Live{f1k20a_plant(), f1k20a_010_at135()} : B.Live}:
  {==}

def f1k20a_010_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k20a_plant(), f1k20a_010_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k20a_plant(), f1k20a_010_at90()}, B.Live{f1k20a_plant(), f1k20a_010_at135()}, f1k20a_010_stage90(), f1k20a_010_from135())

def f1k20a_010_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k20a_plant(), f1k20a_010_at45()}) == B.Live{f1k20a_plant(), f1k20a_010_at90()} : B.Live}:
  {==}

def f1k20a_010_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k20a_plant(), f1k20a_010_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k20a_plant(), f1k20a_010_at45()}, B.Live{f1k20a_plant(), f1k20a_010_at90()}, f1k20a_010_stage45(), f1k20a_010_from90())

def f1k20a_010_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k20a_plant(), f1k20a_010_at0()}) == B.Live{f1k20a_plant(), f1k20a_010_at45()} : B.Live}:
  {==}

def f1k20a_010_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k20a_plant(), f1k20a_010_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k20a_plant(), f1k20a_010_at0()}, B.Live{f1k20a_plant(), f1k20a_010_at45()}, f1k20a_010_stage0(), f1k20a_010_from45())

def f1k20a_010_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_010_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_start(_, Open.turned(False{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f1k20a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k20a_010_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k20a_010_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k20a_plant(), f1k20a_010_at0()}, f1k20a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k20a_010_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k20a_010_from0())

def f2k20a_010_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k20a_plant(), f1k20a_010_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k20a_plant()), f2k20a_start(_, OpenT.turned(False{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k20a_plant()), f2k20a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k20a_plant()), f2k20a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f2k20a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k20a_010_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k20a_010_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k20a_plant(), f1k20a_010_at0()}, f2k20a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k20a_flat(), f2k20a_010_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k20a_010_from0())

# ---- f1k20a_011: a leak after 159 ticks. e1 at 2, 1 starts with True{}, e4 at 8, 1 starts with False{}, e5 at 3, 1 starts with True{} ----

def f1k20a_011_at0() -> B.State:
  f1k20a_start(Open.turned(True{}), Open.turned(False{}), Open.turned(True{}))

def f1k20a_011_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k20a_011_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f1k20a_011_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k20a_011_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k20a_plant(), f1k20a_011_at135()}))):
  {==}

def f1k20a_011_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k20a_plant(), f1k20a_011_at90()}) == B.Live{f1k20a_plant(), f1k20a_011_at135()} : B.Live}:
  {==}

def f1k20a_011_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k20a_plant(), f1k20a_011_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k20a_plant(), f1k20a_011_at90()}, B.Live{f1k20a_plant(), f1k20a_011_at135()}, f1k20a_011_stage90(), f1k20a_011_from135())

def f1k20a_011_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k20a_plant(), f1k20a_011_at45()}) == B.Live{f1k20a_plant(), f1k20a_011_at90()} : B.Live}:
  {==}

def f1k20a_011_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k20a_plant(), f1k20a_011_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k20a_plant(), f1k20a_011_at45()}, B.Live{f1k20a_plant(), f1k20a_011_at90()}, f1k20a_011_stage45(), f1k20a_011_from90())

def f1k20a_011_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k20a_plant(), f1k20a_011_at0()}) == B.Live{f1k20a_plant(), f1k20a_011_at45()} : B.Live}:
  {==}

def f1k20a_011_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k20a_plant(), f1k20a_011_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k20a_plant(), f1k20a_011_at0()}, B.Live{f1k20a_plant(), f1k20a_011_at45()}, f1k20a_011_stage0(), f1k20a_011_from45())

def f1k20a_011_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_011_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_start(_, Open.turned(False{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f1k20a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k20a_011_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k20a_011_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k20a_plant(), f1k20a_011_at0()}, f1k20a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k20a_011_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k20a_011_from0())

def f2k20a_011_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k20a_plant(), f1k20a_011_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k20a_plant()), f2k20a_start(_, OpenT.turned(False{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k20a_plant()), f2k20a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k20a_plant()), f2k20a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f2k20a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k20a_011_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k20a_011_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k20a_plant(), f1k20a_011_at0()}, f2k20a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k20a_flat(), f2k20a_011_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k20a_011_from0())

# ---- f1k20a_100: a leak after 159 ticks. e1 at 2, 1 starts with False{}, e4 at 8, 1 starts with True{}, e5 at 3, 1 starts with False{} ----

def f1k20a_100_at0() -> B.State:
  f1k20a_start(Open.turned(False{}), Open.turned(True{}), Open.turned(False{}))

def f1k20a_100_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k20a_100_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f1k20a_100_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k20a_100_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k20a_plant(), f1k20a_100_at135()}))):
  {==}

def f1k20a_100_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k20a_plant(), f1k20a_100_at90()}) == B.Live{f1k20a_plant(), f1k20a_100_at135()} : B.Live}:
  {==}

def f1k20a_100_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k20a_plant(), f1k20a_100_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k20a_plant(), f1k20a_100_at90()}, B.Live{f1k20a_plant(), f1k20a_100_at135()}, f1k20a_100_stage90(), f1k20a_100_from135())

def f1k20a_100_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k20a_plant(), f1k20a_100_at45()}) == B.Live{f1k20a_plant(), f1k20a_100_at90()} : B.Live}:
  {==}

def f1k20a_100_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k20a_plant(), f1k20a_100_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k20a_plant(), f1k20a_100_at45()}, B.Live{f1k20a_plant(), f1k20a_100_at90()}, f1k20a_100_stage45(), f1k20a_100_from90())

def f1k20a_100_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k20a_plant(), f1k20a_100_at0()}) == B.Live{f1k20a_plant(), f1k20a_100_at45()} : B.Live}:
  {==}

def f1k20a_100_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k20a_plant(), f1k20a_100_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k20a_plant(), f1k20a_100_at0()}, B.Live{f1k20a_plant(), f1k20a_100_at45()}, f1k20a_100_stage0(), f1k20a_100_from45())

def f1k20a_100_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_100_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_start(_, Open.turned(True{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f1k20a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k20a_100_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k20a_100_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k20a_plant(), f1k20a_100_at0()}, f1k20a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k20a_100_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k20a_100_from0())

def f2k20a_100_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k20a_plant(), f1k20a_100_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k20a_plant()), f2k20a_start(_, OpenT.turned(True{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k20a_plant()), f2k20a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k20a_plant()), f2k20a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f2k20a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k20a_100_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k20a_100_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k20a_plant(), f1k20a_100_at0()}, f2k20a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k20a_flat(), f2k20a_100_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k20a_100_from0())

# ---- f1k20a_101: a leak after 159 ticks. e1 at 2, 1 starts with True{}, e4 at 8, 1 starts with True{}, e5 at 3, 1 starts with False{} ----

def f1k20a_101_at0() -> B.State:
  f1k20a_start(Open.turned(True{}), Open.turned(True{}), Open.turned(False{}))

def f1k20a_101_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k20a_101_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f1k20a_101_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k20a_101_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k20a_plant(), f1k20a_101_at135()}))):
  {==}

def f1k20a_101_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k20a_plant(), f1k20a_101_at90()}) == B.Live{f1k20a_plant(), f1k20a_101_at135()} : B.Live}:
  {==}

def f1k20a_101_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k20a_plant(), f1k20a_101_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k20a_plant(), f1k20a_101_at90()}, B.Live{f1k20a_plant(), f1k20a_101_at135()}, f1k20a_101_stage90(), f1k20a_101_from135())

def f1k20a_101_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k20a_plant(), f1k20a_101_at45()}) == B.Live{f1k20a_plant(), f1k20a_101_at90()} : B.Live}:
  {==}

def f1k20a_101_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k20a_plant(), f1k20a_101_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k20a_plant(), f1k20a_101_at45()}, B.Live{f1k20a_plant(), f1k20a_101_at90()}, f1k20a_101_stage45(), f1k20a_101_from90())

def f1k20a_101_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k20a_plant(), f1k20a_101_at0()}) == B.Live{f1k20a_plant(), f1k20a_101_at45()} : B.Live}:
  {==}

def f1k20a_101_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k20a_plant(), f1k20a_101_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k20a_plant(), f1k20a_101_at0()}, B.Live{f1k20a_plant(), f1k20a_101_at45()}, f1k20a_101_stage0(), f1k20a_101_from45())

def f1k20a_101_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_101_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_start(_, Open.turned(True{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f1k20a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k20a_101_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k20a_101_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k20a_plant(), f1k20a_101_at0()}, f1k20a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k20a_101_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k20a_101_from0())

def f2k20a_101_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k20a_plant(), f1k20a_101_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k20a_plant()), f2k20a_start(_, OpenT.turned(True{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k20a_plant()), f2k20a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k20a_plant()), f2k20a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f2k20a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k20a_101_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k20a_101_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k20a_plant(), f1k20a_101_at0()}, f2k20a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k20a_flat(), f2k20a_101_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k20a_101_from0())

# ---- f1k20a_110: a leak after 159 ticks. e1 at 2, 1 starts with False{}, e4 at 8, 1 starts with True{}, e5 at 3, 1 starts with True{} ----

def f1k20a_110_at0() -> B.State:
  f1k20a_start(Open.turned(False{}), Open.turned(True{}), Open.turned(True{}))

def f1k20a_110_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k20a_110_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f1k20a_110_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k20a_110_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k20a_plant(), f1k20a_110_at135()}))):
  {==}

def f1k20a_110_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k20a_plant(), f1k20a_110_at90()}) == B.Live{f1k20a_plant(), f1k20a_110_at135()} : B.Live}:
  {==}

def f1k20a_110_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k20a_plant(), f1k20a_110_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k20a_plant(), f1k20a_110_at90()}, B.Live{f1k20a_plant(), f1k20a_110_at135()}, f1k20a_110_stage90(), f1k20a_110_from135())

def f1k20a_110_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k20a_plant(), f1k20a_110_at45()}) == B.Live{f1k20a_plant(), f1k20a_110_at90()} : B.Live}:
  {==}

def f1k20a_110_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k20a_plant(), f1k20a_110_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k20a_plant(), f1k20a_110_at45()}, B.Live{f1k20a_plant(), f1k20a_110_at90()}, f1k20a_110_stage45(), f1k20a_110_from90())

def f1k20a_110_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k20a_plant(), f1k20a_110_at0()}) == B.Live{f1k20a_plant(), f1k20a_110_at45()} : B.Live}:
  {==}

def f1k20a_110_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k20a_plant(), f1k20a_110_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k20a_plant(), f1k20a_110_at0()}, B.Live{f1k20a_plant(), f1k20a_110_at45()}, f1k20a_110_stage0(), f1k20a_110_from45())

def f1k20a_110_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_110_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_start(_, Open.turned(True{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f1k20a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k20a_110_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k20a_110_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k20a_plant(), f1k20a_110_at0()}, f1k20a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k20a_110_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k20a_110_from0())

def f2k20a_110_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k20a_plant(), f1k20a_110_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k20a_plant()), f2k20a_start(_, OpenT.turned(True{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k20a_plant()), f2k20a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k20a_plant()), f2k20a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f2k20a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k20a_110_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k20a_110_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k20a_plant(), f1k20a_110_at0()}, f2k20a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k20a_flat(), f2k20a_110_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k20a_110_from0())

# ---- f1k20a_111: a leak after 159 ticks. e1 at 2, 1 starts with True{}, e4 at 8, 1 starts with True{}, e5 at 3, 1 starts with True{} ----

def f1k20a_111_at0() -> B.State:
  f1k20a_start(Open.turned(True{}), Open.turned(True{}), Open.turned(True{}))

def f1k20a_111_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k20a_111_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f1k20a_111_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k20a_111_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k20a_plant(), f1k20a_111_at135()}))):
  {==}

def f1k20a_111_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k20a_plant(), f1k20a_111_at90()}) == B.Live{f1k20a_plant(), f1k20a_111_at135()} : B.Live}:
  {==}

def f1k20a_111_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k20a_plant(), f1k20a_111_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k20a_plant(), f1k20a_111_at90()}, B.Live{f1k20a_plant(), f1k20a_111_at135()}, f1k20a_111_stage90(), f1k20a_111_from135())

def f1k20a_111_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k20a_plant(), f1k20a_111_at45()}) == B.Live{f1k20a_plant(), f1k20a_111_at90()} : B.Live}:
  {==}

def f1k20a_111_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k20a_plant(), f1k20a_111_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k20a_plant(), f1k20a_111_at45()}, B.Live{f1k20a_plant(), f1k20a_111_at90()}, f1k20a_111_stage45(), f1k20a_111_from90())

def f1k20a_111_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k20a_plant(), f1k20a_111_at0()}) == B.Live{f1k20a_plant(), f1k20a_111_at45()} : B.Live}:
  {==}

def f1k20a_111_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k20a_plant(), f1k20a_111_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k20a_plant(), f1k20a_111_at0()}, B.Live{f1k20a_plant(), f1k20a_111_at45()}, f1k20a_111_stage0(), f1k20a_111_from45())

def f1k20a_111_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_111_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_start(_, Open.turned(True{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k20a_plant(), f1k20a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f1k20a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k20a_111_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k20a_111_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f1k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k20a_plant(), f1k20a_111_at0()}, f1k20a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k20a_111_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k20a_111_from0())

def f2k20a_111_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k20a_plant(), f1k20a_111_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k20a_plant()), f2k20a_start(_, OpenT.turned(True{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k20a_plant()), f2k20a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k20a_plant()), f2k20a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f2k20a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k20a_111_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k20a_111_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f2k20a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k20a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k20a_plant(), f1k20a_111_at0()}, f2k20a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k20a_flat(), f2k20a_111_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k20a_111_from0())

# ==== f1k21a: F1 K21 12 B End-GateUnder-Inert-GateOver-Link-GateUnder ====

def f1k21a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, B.bool_at(o, 1n), True{}, True{}, B.bool_at(o, 4n), B.bool_at(o, 5n), True{}, True{}, B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f1k21a_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{5n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{8n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{5n}, Some{11n}, Some{9n}, Some{2n}}}, B.Span{True{}, True{}, Some{B.Way{3n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{4n, Game.North{}}, B.Way{6n, Game.East{}}, B.Way{7n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{6n}, Some{12n}, Some{7n}, Some{3n}}}, B.Gate{B.Over{}, None{}, B.Four{Some{0n}, Some{10n}, Some{1n}, Some{8n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{4n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.East{}}, B.Way{2n, Game.East{}}]}, B.Track{43003360, False{}, Game.South{}, Some{5n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{1n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f1k21a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 4n, 0n, e0), Open.tile(B.Underflow{}, 2n, 1n, e1), Open.phase(2n, 0n, Some{Game.Link{8n, 0n}}, e2), Open.phase(8n, 0n, None{}, e3), Open.tile(B.Underflow{}, 8n, 1n, e4), Open.tile(B.Overflow{}, 3n, 1n, e5), Open.tile(B.Smelter{}, 9n, 0n, e6), Open.tile(B.Smelter{}, 6n, 0n, e7), Open.tile(B.Node{}, 3n, 0n, e8), Open.tile(B.Smelter{}, 0n, 0n, e9)]}, [P.Inlet{3n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 1n, Game.North{}}], [Game.Link{3n, 0n}]}

def f1k21a_start(+c1: B.Cell, +c4: B.Cell, +c5: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, c1, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c4, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f1k21a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k21a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), Blank.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f2k21a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 5n, e0), Open.tile(B.Underflow{}, 1n, 8n, e1), Open.phase(0n, 8n, Some{Game.Link{0n, 2n}}, e2), Open.phase(0n, 2n, None{}, e3), Open.tile(B.Underflow{}, 1n, 2n, e4), Open.tile(B.Overflow{}, 1n, 7n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Smelter{}, 0n, 3n, e7), Open.tile(B.Node{}, 0n, 7n, e8), Open.tile(B.Smelter{}, 0n, 9n, e9)]}, [P.Inlet{1n, 7n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 8n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 2n, Game.East{}}], [Game.Link{0n, 7n}]}

def f2k21a_start(+c1: B.Cell, +c4: B.Cell, +c5: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, c1, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c4, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f2k21a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k21a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k21a_plant()), f2k21a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), BlankN.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f1k21a_flat() -> M.Yes(Turn.flat_plant(f1k21a_plant())):
  {==}

# ---- f1k21a_000: a leak after 235 ticks. e1 at 2, 1 starts with False{}, e4 at 8, 1 starts with False{}, e5 at 3, 1 starts with False{} ----

def f1k21a_000_at0() -> B.State:
  f1k21a_start(Open.turned(False{}), Open.turned(False{}), Open.turned(False{}))

def f1k21a_000_at45() -> B.State:
  B.State{[B.Smelt{3n, 3n, 0n, 16, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k21a_000_at90() -> B.State:
  B.State{[B.Smelt{6n, 5n, 0n, 21, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{4n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 413390688}, 413390688, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [30n, 30n], 10n, True{}, False{}}

def f1k21a_000_at135() -> B.State:
  B.State{[B.Smelt{9n, 8n, 0n, 26, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{8n, 0n, 0n, 0, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 507343168}, 507343168, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k21a_000_at180() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 31, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 3n, 0n, 8, 0n}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 3n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [0n, 0n], 0n, True{}, False{}}

def f1k21a_000_at225() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 36, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 7n, 1n, 13, 0n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 357019200, M.Coal{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [15n, 15n], 5n, True{}, False{}}

def f1k21a_000_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 10n, B.Live{f1k21a_plant(), f1k21a_000_at225()}))):
  {==}

def f1k21a_000_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_000_at180()}) == B.Live{f1k21a_plant(), f1k21a_000_at225()} : B.Live}:
  {==}

def f1k21a_000_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 10n), B.Live{f1k21a_plant(), f1k21a_000_at180()}))):
  Open.onward(45n, 10n, B.Live{f1k21a_plant(), f1k21a_000_at180()}, B.Live{f1k21a_plant(), f1k21a_000_at225()}, f1k21a_000_stage180(), f1k21a_000_from225())

def f1k21a_000_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_000_at135()}) == B.Live{f1k21a_plant(), f1k21a_000_at180()} : B.Live}:
  {==}

def f1k21a_000_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f1k21a_plant(), f1k21a_000_at135()}))):
  Open.onward(45n, Nat.add(45n, 10n), B.Live{f1k21a_plant(), f1k21a_000_at135()}, B.Live{f1k21a_plant(), f1k21a_000_at180()}, f1k21a_000_stage135(), f1k21a_000_from180())

def f1k21a_000_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_000_at90()}) == B.Live{f1k21a_plant(), f1k21a_000_at135()} : B.Live}:
  {==}

def f1k21a_000_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f1k21a_plant(), f1k21a_000_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f1k21a_plant(), f1k21a_000_at90()}, B.Live{f1k21a_plant(), f1k21a_000_at135()}, f1k21a_000_stage90(), f1k21a_000_from135())

def f1k21a_000_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_000_at45()}) == B.Live{f1k21a_plant(), f1k21a_000_at90()} : B.Live}:
  {==}

def f1k21a_000_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f1k21a_plant(), f1k21a_000_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f1k21a_plant(), f1k21a_000_at45()}, B.Live{f1k21a_plant(), f1k21a_000_at90()}, f1k21a_000_stage45(), f1k21a_000_from90())

def f1k21a_000_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_000_at0()}) == B.Live{f1k21a_plant(), f1k21a_000_at45()} : B.Live}:
  {==}

def f1k21a_000_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k21a_plant(), f1k21a_000_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f1k21a_plant(), f1k21a_000_at0()}, B.Live{f1k21a_plant(), f1k21a_000_at45()}, f1k21a_000_stage0(), f1k21a_000_from45())

def f1k21a_000_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_000_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_start(_, Open.turned(False{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f1k21a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k21a_000_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k21a_000_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k21a_plant(), f1k21a_000_at0()}, f1k21a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k21a_000_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k21a_000_from0())

def f2k21a_000_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k21a_plant(), f1k21a_000_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k21a_plant()), f2k21a_start(_, OpenT.turned(False{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k21a_plant()), f2k21a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k21a_plant()), f2k21a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f2k21a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k21a_000_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k21a_000_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k21a_plant(), f1k21a_000_at0()}, f2k21a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k21a_flat(), f2k21a_000_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k21a_000_from0())

# ---- f1k21a_001: a leak after 237 ticks. e1 at 2, 1 starts with True{}, e4 at 8, 1 starts with False{}, e5 at 3, 1 starts with False{} ----

def f1k21a_001_at0() -> B.State:
  f1k21a_start(Open.turned(True{}), Open.turned(False{}), Open.turned(False{}))

def f1k21a_001_at45() -> B.State:
  B.State{[B.Smelt{3n, 3n, 0n, 11, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k21a_001_at90() -> B.State:
  B.State{[B.Smelt{6n, 5n, 0n, 16, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{4n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [30n, 30n], 10n, True{}, False{}}

def f1k21a_001_at135() -> B.State:
  B.State{[B.Smelt{9n, 8n, 0n, 21, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{8n, 0n, 0n, 0, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k21a_001_at180() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 26, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 3n, 0n, 8, 0n}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 488552672}, 488552672, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [0n, 0n], 0n, True{}, False{}}

def f1k21a_001_at225() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 31, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 7n, 1n, 13, 0n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [15n, 15n], 5n, True{}, False{}}

def f1k21a_001_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 12n, B.Live{f1k21a_plant(), f1k21a_001_at225()}))):
  {==}

def f1k21a_001_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_001_at180()}) == B.Live{f1k21a_plant(), f1k21a_001_at225()} : B.Live}:
  {==}

def f1k21a_001_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 12n), B.Live{f1k21a_plant(), f1k21a_001_at180()}))):
  Open.onward(45n, 12n, B.Live{f1k21a_plant(), f1k21a_001_at180()}, B.Live{f1k21a_plant(), f1k21a_001_at225()}, f1k21a_001_stage180(), f1k21a_001_from225())

def f1k21a_001_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_001_at135()}) == B.Live{f1k21a_plant(), f1k21a_001_at180()} : B.Live}:
  {==}

def f1k21a_001_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f1k21a_plant(), f1k21a_001_at135()}))):
  Open.onward(45n, Nat.add(45n, 12n), B.Live{f1k21a_plant(), f1k21a_001_at135()}, B.Live{f1k21a_plant(), f1k21a_001_at180()}, f1k21a_001_stage135(), f1k21a_001_from180())

def f1k21a_001_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_001_at90()}) == B.Live{f1k21a_plant(), f1k21a_001_at135()} : B.Live}:
  {==}

def f1k21a_001_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f1k21a_plant(), f1k21a_001_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f1k21a_plant(), f1k21a_001_at90()}, B.Live{f1k21a_plant(), f1k21a_001_at135()}, f1k21a_001_stage90(), f1k21a_001_from135())

def f1k21a_001_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_001_at45()}) == B.Live{f1k21a_plant(), f1k21a_001_at90()} : B.Live}:
  {==}

def f1k21a_001_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f1k21a_plant(), f1k21a_001_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f1k21a_plant(), f1k21a_001_at45()}, B.Live{f1k21a_plant(), f1k21a_001_at90()}, f1k21a_001_stage45(), f1k21a_001_from90())

def f1k21a_001_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_001_at0()}) == B.Live{f1k21a_plant(), f1k21a_001_at45()} : B.Live}:
  {==}

def f1k21a_001_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f1k21a_plant(), f1k21a_001_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f1k21a_plant(), f1k21a_001_at0()}, B.Live{f1k21a_plant(), f1k21a_001_at45()}, f1k21a_001_stage0(), f1k21a_001_from45())

def f1k21a_001_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_001_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_start(_, Open.turned(False{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f1k21a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k21a_001_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k21a_001_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f1k21a_plant(), f1k21a_001_at0()}, f1k21a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k21a_001_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k21a_001_from0())

def f2k21a_001_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k21a_plant(), f1k21a_001_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k21a_plant()), f2k21a_start(_, OpenT.turned(False{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k21a_plant()), f2k21a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k21a_plant()), f2k21a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f2k21a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k21a_001_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k21a_001_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f1k21a_plant(), f1k21a_001_at0()}, f2k21a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k21a_flat(), f2k21a_001_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k21a_001_from0())

# ---- f1k21a_010: a leak after 235 ticks. e1 at 2, 1 starts with False{}, e4 at 8, 1 starts with False{}, e5 at 3, 1 starts with True{} ----

def f1k21a_010_at0() -> B.State:
  f1k21a_start(Open.turned(False{}), Open.turned(False{}), Open.turned(True{}))

def f1k21a_010_at45() -> B.State:
  B.State{[B.Smelt{3n, 3n, 0n, 16, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k21a_010_at90() -> B.State:
  B.State{[B.Smelt{6n, 5n, 0n, 21, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 413390688}, 413390688, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [30n, 30n], 10n, True{}, False{}}

def f1k21a_010_at135() -> B.State:
  B.State{[B.Smelt{9n, 8n, 0n, 26, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{8n, 0n, 0n, 0, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 507343168}, 507343168, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k21a_010_at180() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 31, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 3n, 0n, 8, 0n}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 3n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [0n, 0n], 0n, True{}, False{}}

def f1k21a_010_at225() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 36, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 7n, 1n, 13, 0n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 357019200, M.Coal{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [15n, 15n], 5n, True{}, False{}}

def f1k21a_010_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 10n, B.Live{f1k21a_plant(), f1k21a_010_at225()}))):
  {==}

def f1k21a_010_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_010_at180()}) == B.Live{f1k21a_plant(), f1k21a_010_at225()} : B.Live}:
  {==}

def f1k21a_010_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 10n), B.Live{f1k21a_plant(), f1k21a_010_at180()}))):
  Open.onward(45n, 10n, B.Live{f1k21a_plant(), f1k21a_010_at180()}, B.Live{f1k21a_plant(), f1k21a_010_at225()}, f1k21a_010_stage180(), f1k21a_010_from225())

def f1k21a_010_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_010_at135()}) == B.Live{f1k21a_plant(), f1k21a_010_at180()} : B.Live}:
  {==}

def f1k21a_010_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f1k21a_plant(), f1k21a_010_at135()}))):
  Open.onward(45n, Nat.add(45n, 10n), B.Live{f1k21a_plant(), f1k21a_010_at135()}, B.Live{f1k21a_plant(), f1k21a_010_at180()}, f1k21a_010_stage135(), f1k21a_010_from180())

def f1k21a_010_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_010_at90()}) == B.Live{f1k21a_plant(), f1k21a_010_at135()} : B.Live}:
  {==}

def f1k21a_010_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f1k21a_plant(), f1k21a_010_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f1k21a_plant(), f1k21a_010_at90()}, B.Live{f1k21a_plant(), f1k21a_010_at135()}, f1k21a_010_stage90(), f1k21a_010_from135())

def f1k21a_010_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_010_at45()}) == B.Live{f1k21a_plant(), f1k21a_010_at90()} : B.Live}:
  {==}

def f1k21a_010_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f1k21a_plant(), f1k21a_010_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f1k21a_plant(), f1k21a_010_at45()}, B.Live{f1k21a_plant(), f1k21a_010_at90()}, f1k21a_010_stage45(), f1k21a_010_from90())

def f1k21a_010_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_010_at0()}) == B.Live{f1k21a_plant(), f1k21a_010_at45()} : B.Live}:
  {==}

def f1k21a_010_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k21a_plant(), f1k21a_010_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f1k21a_plant(), f1k21a_010_at0()}, B.Live{f1k21a_plant(), f1k21a_010_at45()}, f1k21a_010_stage0(), f1k21a_010_from45())

def f1k21a_010_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_010_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_start(_, Open.turned(False{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f1k21a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k21a_010_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k21a_010_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k21a_plant(), f1k21a_010_at0()}, f1k21a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k21a_010_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k21a_010_from0())

def f2k21a_010_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k21a_plant(), f1k21a_010_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k21a_plant()), f2k21a_start(_, OpenT.turned(False{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k21a_plant()), f2k21a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k21a_plant()), f2k21a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f2k21a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k21a_010_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k21a_010_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k21a_plant(), f1k21a_010_at0()}, f2k21a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k21a_flat(), f2k21a_010_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k21a_010_from0())

# ---- f1k21a_011: a leak after 250 ticks. e1 at 2, 1 starts with True{}, e4 at 8, 1 starts with False{}, e5 at 3, 1 starts with True{} ----

def f1k21a_011_at0() -> B.State:
  f1k21a_start(Open.turned(True{}), Open.turned(False{}), Open.turned(True{}))

def f1k21a_011_at45() -> B.State:
  B.State{[B.Smelt{3n, 3n, 0n, 11, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k21a_011_at90() -> B.State:
  B.State{[B.Smelt{6n, 5n, 0n, 16, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [30n, 30n], 10n, True{}, False{}}

def f1k21a_011_at135() -> B.State:
  B.State{[B.Smelt{9n, 8n, 0n, 21, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{8n, 0n, 0n, 0, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k21a_011_at180() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 26, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 4n, 0n, 14, 0n}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 488552672}, 488552672, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [0n, 0n], 0n, True{}, False{}}

def f1k21a_011_at225() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 31, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 2n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 7n, 0n, 19, 2n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 300647712, M.Coal{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [15n, 15n], 5n, True{}, False{}}

def f1k21a_011_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 25n, B.Live{f1k21a_plant(), f1k21a_011_at225()}))):
  {==}

def f1k21a_011_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_011_at180()}) == B.Live{f1k21a_plant(), f1k21a_011_at225()} : B.Live}:
  {==}

def f1k21a_011_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 25n), B.Live{f1k21a_plant(), f1k21a_011_at180()}))):
  Open.onward(45n, 25n, B.Live{f1k21a_plant(), f1k21a_011_at180()}, B.Live{f1k21a_plant(), f1k21a_011_at225()}, f1k21a_011_stage180(), f1k21a_011_from225())

def f1k21a_011_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_011_at135()}) == B.Live{f1k21a_plant(), f1k21a_011_at180()} : B.Live}:
  {==}

def f1k21a_011_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 25n)), B.Live{f1k21a_plant(), f1k21a_011_at135()}))):
  Open.onward(45n, Nat.add(45n, 25n), B.Live{f1k21a_plant(), f1k21a_011_at135()}, B.Live{f1k21a_plant(), f1k21a_011_at180()}, f1k21a_011_stage135(), f1k21a_011_from180())

def f1k21a_011_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_011_at90()}) == B.Live{f1k21a_plant(), f1k21a_011_at135()} : B.Live}:
  {==}

def f1k21a_011_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))), B.Live{f1k21a_plant(), f1k21a_011_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 25n)), B.Live{f1k21a_plant(), f1k21a_011_at90()}, B.Live{f1k21a_plant(), f1k21a_011_at135()}, f1k21a_011_stage90(), f1k21a_011_from135())

def f1k21a_011_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_011_at45()}) == B.Live{f1k21a_plant(), f1k21a_011_at90()} : B.Live}:
  {==}

def f1k21a_011_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n)))), B.Live{f1k21a_plant(), f1k21a_011_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))), B.Live{f1k21a_plant(), f1k21a_011_at45()}, B.Live{f1k21a_plant(), f1k21a_011_at90()}, f1k21a_011_stage45(), f1k21a_011_from90())

def f1k21a_011_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_011_at0()}) == B.Live{f1k21a_plant(), f1k21a_011_at45()} : B.Live}:
  {==}

def f1k21a_011_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), B.Live{f1k21a_plant(), f1k21a_011_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n)))), B.Live{f1k21a_plant(), f1k21a_011_at0()}, B.Live{f1k21a_plant(), f1k21a_011_at45()}, f1k21a_011_stage0(), f1k21a_011_from45())

def f1k21a_011_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_011_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_start(_, Open.turned(False{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f1k21a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k21a_011_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k21a_011_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), B.Live{f1k21a_plant(), f1k21a_011_at0()}, f1k21a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k21a_011_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k21a_011_from0())

def f2k21a_011_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k21a_plant(), f1k21a_011_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k21a_plant()), f2k21a_start(_, OpenT.turned(False{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k21a_plant()), f2k21a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k21a_plant()), f2k21a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f2k21a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k21a_011_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k21a_011_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), B.Live{f1k21a_plant(), f1k21a_011_at0()}, f2k21a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k21a_flat(), f2k21a_011_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k21a_011_from0())

# ---- f1k21a_100: a leak after 235 ticks. e1 at 2, 1 starts with False{}, e4 at 8, 1 starts with True{}, e5 at 3, 1 starts with False{} ----

def f1k21a_100_at0() -> B.State:
  f1k21a_start(Open.turned(False{}), Open.turned(True{}), Open.turned(False{}))

def f1k21a_100_at45() -> B.State:
  B.State{[B.Smelt{3n, 3n, 0n, 16, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k21a_100_at90() -> B.State:
  B.State{[B.Smelt{6n, 5n, 0n, 21, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{4n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 413390688}, 413390688, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [30n, 30n], 10n, True{}, False{}}

def f1k21a_100_at135() -> B.State:
  B.State{[B.Smelt{9n, 8n, 0n, 26, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{8n, 0n, 0n, 0, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 507343168}, 507343168, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k21a_100_at180() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 31, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 3n, 0n, 8, 0n}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 3n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [0n, 0n], 0n, True{}, False{}}

def f1k21a_100_at225() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 36, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 7n, 1n, 13, 0n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 357019200, M.Coal{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [15n, 15n], 5n, True{}, False{}}

def f1k21a_100_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 10n, B.Live{f1k21a_plant(), f1k21a_100_at225()}))):
  {==}

def f1k21a_100_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_100_at180()}) == B.Live{f1k21a_plant(), f1k21a_100_at225()} : B.Live}:
  {==}

def f1k21a_100_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 10n), B.Live{f1k21a_plant(), f1k21a_100_at180()}))):
  Open.onward(45n, 10n, B.Live{f1k21a_plant(), f1k21a_100_at180()}, B.Live{f1k21a_plant(), f1k21a_100_at225()}, f1k21a_100_stage180(), f1k21a_100_from225())

def f1k21a_100_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_100_at135()}) == B.Live{f1k21a_plant(), f1k21a_100_at180()} : B.Live}:
  {==}

def f1k21a_100_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f1k21a_plant(), f1k21a_100_at135()}))):
  Open.onward(45n, Nat.add(45n, 10n), B.Live{f1k21a_plant(), f1k21a_100_at135()}, B.Live{f1k21a_plant(), f1k21a_100_at180()}, f1k21a_100_stage135(), f1k21a_100_from180())

def f1k21a_100_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_100_at90()}) == B.Live{f1k21a_plant(), f1k21a_100_at135()} : B.Live}:
  {==}

def f1k21a_100_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f1k21a_plant(), f1k21a_100_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f1k21a_plant(), f1k21a_100_at90()}, B.Live{f1k21a_plant(), f1k21a_100_at135()}, f1k21a_100_stage90(), f1k21a_100_from135())

def f1k21a_100_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_100_at45()}) == B.Live{f1k21a_plant(), f1k21a_100_at90()} : B.Live}:
  {==}

def f1k21a_100_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f1k21a_plant(), f1k21a_100_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f1k21a_plant(), f1k21a_100_at45()}, B.Live{f1k21a_plant(), f1k21a_100_at90()}, f1k21a_100_stage45(), f1k21a_100_from90())

def f1k21a_100_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_100_at0()}) == B.Live{f1k21a_plant(), f1k21a_100_at45()} : B.Live}:
  {==}

def f1k21a_100_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k21a_plant(), f1k21a_100_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f1k21a_plant(), f1k21a_100_at0()}, B.Live{f1k21a_plant(), f1k21a_100_at45()}, f1k21a_100_stage0(), f1k21a_100_from45())

def f1k21a_100_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_100_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_start(_, Open.turned(True{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f1k21a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k21a_100_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k21a_100_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k21a_plant(), f1k21a_100_at0()}, f1k21a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k21a_100_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k21a_100_from0())

def f2k21a_100_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k21a_plant(), f1k21a_100_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k21a_plant()), f2k21a_start(_, OpenT.turned(True{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k21a_plant()), f2k21a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k21a_plant()), f2k21a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f2k21a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k21a_100_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k21a_100_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k21a_plant(), f1k21a_100_at0()}, f2k21a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k21a_flat(), f2k21a_100_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k21a_100_from0())

# ---- f1k21a_101: a leak after 237 ticks. e1 at 2, 1 starts with True{}, e4 at 8, 1 starts with True{}, e5 at 3, 1 starts with False{} ----

def f1k21a_101_at0() -> B.State:
  f1k21a_start(Open.turned(True{}), Open.turned(True{}), Open.turned(False{}))

def f1k21a_101_at45() -> B.State:
  B.State{[B.Smelt{3n, 3n, 0n, 11, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k21a_101_at90() -> B.State:
  B.State{[B.Smelt{6n, 5n, 0n, 16, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{4n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [30n, 30n], 10n, True{}, False{}}

def f1k21a_101_at135() -> B.State:
  B.State{[B.Smelt{9n, 8n, 0n, 21, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{8n, 0n, 0n, 0, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k21a_101_at180() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 26, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 3n, 0n, 8, 0n}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 488552672}, 488552672, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [0n, 0n], 0n, True{}, False{}}

def f1k21a_101_at225() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 31, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 7n, 1n, 13, 0n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [15n, 15n], 5n, True{}, False{}}

def f1k21a_101_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 12n, B.Live{f1k21a_plant(), f1k21a_101_at225()}))):
  {==}

def f1k21a_101_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_101_at180()}) == B.Live{f1k21a_plant(), f1k21a_101_at225()} : B.Live}:
  {==}

def f1k21a_101_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 12n), B.Live{f1k21a_plant(), f1k21a_101_at180()}))):
  Open.onward(45n, 12n, B.Live{f1k21a_plant(), f1k21a_101_at180()}, B.Live{f1k21a_plant(), f1k21a_101_at225()}, f1k21a_101_stage180(), f1k21a_101_from225())

def f1k21a_101_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_101_at135()}) == B.Live{f1k21a_plant(), f1k21a_101_at180()} : B.Live}:
  {==}

def f1k21a_101_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f1k21a_plant(), f1k21a_101_at135()}))):
  Open.onward(45n, Nat.add(45n, 12n), B.Live{f1k21a_plant(), f1k21a_101_at135()}, B.Live{f1k21a_plant(), f1k21a_101_at180()}, f1k21a_101_stage135(), f1k21a_101_from180())

def f1k21a_101_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_101_at90()}) == B.Live{f1k21a_plant(), f1k21a_101_at135()} : B.Live}:
  {==}

def f1k21a_101_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f1k21a_plant(), f1k21a_101_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f1k21a_plant(), f1k21a_101_at90()}, B.Live{f1k21a_plant(), f1k21a_101_at135()}, f1k21a_101_stage90(), f1k21a_101_from135())

def f1k21a_101_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_101_at45()}) == B.Live{f1k21a_plant(), f1k21a_101_at90()} : B.Live}:
  {==}

def f1k21a_101_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f1k21a_plant(), f1k21a_101_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f1k21a_plant(), f1k21a_101_at45()}, B.Live{f1k21a_plant(), f1k21a_101_at90()}, f1k21a_101_stage45(), f1k21a_101_from90())

def f1k21a_101_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_101_at0()}) == B.Live{f1k21a_plant(), f1k21a_101_at45()} : B.Live}:
  {==}

def f1k21a_101_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f1k21a_plant(), f1k21a_101_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f1k21a_plant(), f1k21a_101_at0()}, B.Live{f1k21a_plant(), f1k21a_101_at45()}, f1k21a_101_stage0(), f1k21a_101_from45())

def f1k21a_101_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_101_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_start(_, Open.turned(True{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f1k21a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k21a_101_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k21a_101_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f1k21a_plant(), f1k21a_101_at0()}, f1k21a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k21a_101_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k21a_101_from0())

def f2k21a_101_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k21a_plant(), f1k21a_101_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k21a_plant()), f2k21a_start(_, OpenT.turned(True{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k21a_plant()), f2k21a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k21a_plant()), f2k21a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f2k21a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k21a_101_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k21a_101_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f1k21a_plant(), f1k21a_101_at0()}, f2k21a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k21a_flat(), f2k21a_101_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k21a_101_from0())

# ---- f1k21a_110: a leak after 235 ticks. e1 at 2, 1 starts with False{}, e4 at 8, 1 starts with True{}, e5 at 3, 1 starts with True{} ----

def f1k21a_110_at0() -> B.State:
  f1k21a_start(Open.turned(False{}), Open.turned(True{}), Open.turned(True{}))

def f1k21a_110_at45() -> B.State:
  B.State{[B.Smelt{3n, 3n, 0n, 16, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k21a_110_at90() -> B.State:
  B.State{[B.Smelt{6n, 5n, 0n, 21, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 413390688}, 413390688, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [30n, 30n], 10n, True{}, False{}}

def f1k21a_110_at135() -> B.State:
  B.State{[B.Smelt{9n, 8n, 0n, 26, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{8n, 0n, 0n, 0, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 507343168}, 507343168, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k21a_110_at180() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 31, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 3n, 0n, 8, 0n}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 3n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [0n, 0n], 0n, True{}, False{}}

def f1k21a_110_at225() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 36, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 7n, 1n, 13, 0n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 357019200, M.Coal{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [15n, 15n], 5n, True{}, False{}}

def f1k21a_110_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 10n, B.Live{f1k21a_plant(), f1k21a_110_at225()}))):
  {==}

def f1k21a_110_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_110_at180()}) == B.Live{f1k21a_plant(), f1k21a_110_at225()} : B.Live}:
  {==}

def f1k21a_110_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 10n), B.Live{f1k21a_plant(), f1k21a_110_at180()}))):
  Open.onward(45n, 10n, B.Live{f1k21a_plant(), f1k21a_110_at180()}, B.Live{f1k21a_plant(), f1k21a_110_at225()}, f1k21a_110_stage180(), f1k21a_110_from225())

def f1k21a_110_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_110_at135()}) == B.Live{f1k21a_plant(), f1k21a_110_at180()} : B.Live}:
  {==}

def f1k21a_110_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f1k21a_plant(), f1k21a_110_at135()}))):
  Open.onward(45n, Nat.add(45n, 10n), B.Live{f1k21a_plant(), f1k21a_110_at135()}, B.Live{f1k21a_plant(), f1k21a_110_at180()}, f1k21a_110_stage135(), f1k21a_110_from180())

def f1k21a_110_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_110_at90()}) == B.Live{f1k21a_plant(), f1k21a_110_at135()} : B.Live}:
  {==}

def f1k21a_110_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f1k21a_plant(), f1k21a_110_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f1k21a_plant(), f1k21a_110_at90()}, B.Live{f1k21a_plant(), f1k21a_110_at135()}, f1k21a_110_stage90(), f1k21a_110_from135())

def f1k21a_110_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_110_at45()}) == B.Live{f1k21a_plant(), f1k21a_110_at90()} : B.Live}:
  {==}

def f1k21a_110_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f1k21a_plant(), f1k21a_110_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f1k21a_plant(), f1k21a_110_at45()}, B.Live{f1k21a_plant(), f1k21a_110_at90()}, f1k21a_110_stage45(), f1k21a_110_from90())

def f1k21a_110_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_110_at0()}) == B.Live{f1k21a_plant(), f1k21a_110_at45()} : B.Live}:
  {==}

def f1k21a_110_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k21a_plant(), f1k21a_110_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f1k21a_plant(), f1k21a_110_at0()}, B.Live{f1k21a_plant(), f1k21a_110_at45()}, f1k21a_110_stage0(), f1k21a_110_from45())

def f1k21a_110_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_110_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_start(_, Open.turned(True{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f1k21a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k21a_110_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k21a_110_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k21a_plant(), f1k21a_110_at0()}, f1k21a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k21a_110_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k21a_110_from0())

def f2k21a_110_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k21a_plant(), f1k21a_110_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k21a_plant()), f2k21a_start(_, OpenT.turned(True{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k21a_plant()), f2k21a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k21a_plant()), f2k21a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f2k21a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k21a_110_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k21a_110_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k21a_plant(), f1k21a_110_at0()}, f2k21a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k21a_flat(), f2k21a_110_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k21a_110_from0())

# ---- f1k21a_111: a leak after 250 ticks. e1 at 2, 1 starts with True{}, e4 at 8, 1 starts with True{}, e5 at 3, 1 starts with True{} ----

def f1k21a_111_at0() -> B.State:
  f1k21a_start(Open.turned(True{}), Open.turned(True{}), Open.turned(True{}))

def f1k21a_111_at45() -> B.State:
  B.State{[B.Smelt{3n, 3n, 0n, 11, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k21a_111_at90() -> B.State:
  B.State{[B.Smelt{6n, 5n, 0n, 16, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [30n, 30n], 10n, True{}, False{}}

def f1k21a_111_at135() -> B.State:
  B.State{[B.Smelt{9n, 8n, 0n, 21, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{8n, 0n, 0n, 0, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k21a_111_at180() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 26, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 4n, 0n, 14, 0n}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 488552672}, 488552672, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [0n, 0n], 0n, True{}, False{}}

def f1k21a_111_at225() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 31, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 2n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 7n, 0n, 19, 2n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 300647712, M.Coal{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [15n, 15n], 5n, True{}, False{}}

def f1k21a_111_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 25n, B.Live{f1k21a_plant(), f1k21a_111_at225()}))):
  {==}

def f1k21a_111_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_111_at180()}) == B.Live{f1k21a_plant(), f1k21a_111_at225()} : B.Live}:
  {==}

def f1k21a_111_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 25n), B.Live{f1k21a_plant(), f1k21a_111_at180()}))):
  Open.onward(45n, 25n, B.Live{f1k21a_plant(), f1k21a_111_at180()}, B.Live{f1k21a_plant(), f1k21a_111_at225()}, f1k21a_111_stage180(), f1k21a_111_from225())

def f1k21a_111_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_111_at135()}) == B.Live{f1k21a_plant(), f1k21a_111_at180()} : B.Live}:
  {==}

def f1k21a_111_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 25n)), B.Live{f1k21a_plant(), f1k21a_111_at135()}))):
  Open.onward(45n, Nat.add(45n, 25n), B.Live{f1k21a_plant(), f1k21a_111_at135()}, B.Live{f1k21a_plant(), f1k21a_111_at180()}, f1k21a_111_stage135(), f1k21a_111_from180())

def f1k21a_111_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_111_at90()}) == B.Live{f1k21a_plant(), f1k21a_111_at135()} : B.Live}:
  {==}

def f1k21a_111_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))), B.Live{f1k21a_plant(), f1k21a_111_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 25n)), B.Live{f1k21a_plant(), f1k21a_111_at90()}, B.Live{f1k21a_plant(), f1k21a_111_at135()}, f1k21a_111_stage90(), f1k21a_111_from135())

def f1k21a_111_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_111_at45()}) == B.Live{f1k21a_plant(), f1k21a_111_at90()} : B.Live}:
  {==}

def f1k21a_111_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n)))), B.Live{f1k21a_plant(), f1k21a_111_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))), B.Live{f1k21a_plant(), f1k21a_111_at45()}, B.Live{f1k21a_plant(), f1k21a_111_at90()}, f1k21a_111_stage45(), f1k21a_111_from90())

def f1k21a_111_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k21a_plant(), f1k21a_111_at0()}) == B.Live{f1k21a_plant(), f1k21a_111_at45()} : B.Live}:
  {==}

def f1k21a_111_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), B.Live{f1k21a_plant(), f1k21a_111_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n)))), B.Live{f1k21a_plant(), f1k21a_111_at0()}, B.Live{f1k21a_plant(), f1k21a_111_at45()}, f1k21a_111_stage0(), f1k21a_111_from45())

def f1k21a_111_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_111_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_start(_, Open.turned(True{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k21a_plant(), f1k21a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f1k21a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k21a_111_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), Canon.fresh(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k21a_111_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f1k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), B.Live{f1k21a_plant(), f1k21a_111_at0()}, f1k21a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k21a_111_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k21a_111_from0())

def f2k21a_111_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k21a_plant(), f1k21a_111_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k21a_plant()), f2k21a_start(_, OpenT.turned(True{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k21a_plant()), f2k21a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k21a_plant()), f2k21a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f2k21a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k21a_111_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), Canon.fresh(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k21a_111_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f2k21a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k21a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 25n))))), B.Live{f1k21a_plant(), f1k21a_111_at0()}, f2k21a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k21a_flat(), f2k21a_111_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k21a_111_from0())

# ==== f1k22a: F1 K22 12 B End-GateUnder-Inert-GateUnder-Link-GateOver ====

def f1k22a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, B.bool_at(o, 1n), True{}, True{}, B.bool_at(o, 4n), B.bool_at(o, 5n), True{}, True{}, B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f1k22a_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{5n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{8n, Game.West{}}]}, B.Gate{B.Over{}, None{}, B.Four{Some{5n}, Some{11n}, Some{9n}, Some{2n}}}, B.Span{True{}, True{}, Some{B.Way{3n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{4n, Game.North{}}, B.Way{6n, Game.East{}}, B.Way{7n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{6n}, Some{12n}, Some{7n}, Some{3n}}}, B.Gate{B.Under{}, None{}, B.Four{Some{0n}, Some{10n}, Some{1n}, Some{8n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{4n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.East{}}, B.Way{2n, Game.East{}}]}, B.Track{43003360, False{}, Game.South{}, Some{5n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{1n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f1k22a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 4n, 0n, e0), Open.tile(B.Overflow{}, 2n, 1n, e1), Open.phase(2n, 0n, Some{Game.Link{8n, 0n}}, e2), Open.phase(8n, 0n, None{}, e3), Open.tile(B.Underflow{}, 8n, 1n, e4), Open.tile(B.Underflow{}, 3n, 1n, e5), Open.tile(B.Smelter{}, 9n, 0n, e6), Open.tile(B.Smelter{}, 6n, 0n, e7), Open.tile(B.Node{}, 3n, 0n, e8), Open.tile(B.Smelter{}, 0n, 0n, e9)]}, [P.Inlet{3n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 1n, Game.North{}}], [Game.Link{3n, 0n}]}

def f1k22a_start(+c1: B.Cell, +c4: B.Cell, +c5: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, c1, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c4, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f1k22a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k22a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), Blank.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f2k22a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 5n, e0), Open.tile(B.Overflow{}, 1n, 8n, e1), Open.phase(0n, 8n, Some{Game.Link{0n, 2n}}, e2), Open.phase(0n, 2n, None{}, e3), Open.tile(B.Underflow{}, 1n, 2n, e4), Open.tile(B.Underflow{}, 1n, 7n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Smelter{}, 0n, 3n, e7), Open.tile(B.Node{}, 0n, 7n, e8), Open.tile(B.Smelter{}, 0n, 9n, e9)]}, [P.Inlet{1n, 7n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 8n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 2n, Game.East{}}], [Game.Link{0n, 7n}]}

def f2k22a_start(+c1: B.Cell, +c4: B.Cell, +c5: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, c1, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c4, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f2k22a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k22a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k22a_plant()), f2k22a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), BlankN.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f1k22a_flat() -> M.Yes(Turn.flat_plant(f1k22a_plant())):
  {==}

# ---- f1k22a_000: a leak after 159 ticks. e1 at 2, 1 starts with False{}, e4 at 8, 1 starts with False{}, e5 at 3, 1 starts with False{} ----

def f1k22a_000_at0() -> B.State:
  f1k22a_start(Open.turned(False{}), Open.turned(False{}), Open.turned(False{}))

def f1k22a_000_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k22a_000_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f1k22a_000_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k22a_000_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k22a_plant(), f1k22a_000_at135()}))):
  {==}

def f1k22a_000_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k22a_plant(), f1k22a_000_at90()}) == B.Live{f1k22a_plant(), f1k22a_000_at135()} : B.Live}:
  {==}

def f1k22a_000_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k22a_plant(), f1k22a_000_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k22a_plant(), f1k22a_000_at90()}, B.Live{f1k22a_plant(), f1k22a_000_at135()}, f1k22a_000_stage90(), f1k22a_000_from135())

def f1k22a_000_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k22a_plant(), f1k22a_000_at45()}) == B.Live{f1k22a_plant(), f1k22a_000_at90()} : B.Live}:
  {==}

def f1k22a_000_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k22a_plant(), f1k22a_000_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k22a_plant(), f1k22a_000_at45()}, B.Live{f1k22a_plant(), f1k22a_000_at90()}, f1k22a_000_stage45(), f1k22a_000_from90())

def f1k22a_000_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k22a_plant(), f1k22a_000_at0()}) == B.Live{f1k22a_plant(), f1k22a_000_at45()} : B.Live}:
  {==}

def f1k22a_000_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k22a_plant(), f1k22a_000_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k22a_plant(), f1k22a_000_at0()}, B.Live{f1k22a_plant(), f1k22a_000_at45()}, f1k22a_000_stage0(), f1k22a_000_from45())

def f1k22a_000_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_000_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_start(_, Open.turned(False{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f1k22a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k22a_000_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k22a_000_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k22a_plant(), f1k22a_000_at0()}, f1k22a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k22a_000_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k22a_000_from0())

def f2k22a_000_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k22a_plant(), f1k22a_000_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k22a_plant()), f2k22a_start(_, OpenT.turned(False{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k22a_plant()), f2k22a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k22a_plant()), f2k22a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f2k22a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k22a_000_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k22a_000_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k22a_plant(), f1k22a_000_at0()}, f2k22a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k22a_flat(), f2k22a_000_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k22a_000_from0())

# ---- f1k22a_001: a leak after 159 ticks. e1 at 2, 1 starts with True{}, e4 at 8, 1 starts with False{}, e5 at 3, 1 starts with False{} ----

def f1k22a_001_at0() -> B.State:
  f1k22a_start(Open.turned(True{}), Open.turned(False{}), Open.turned(False{}))

def f1k22a_001_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k22a_001_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f1k22a_001_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k22a_001_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k22a_plant(), f1k22a_001_at135()}))):
  {==}

def f1k22a_001_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k22a_plant(), f1k22a_001_at90()}) == B.Live{f1k22a_plant(), f1k22a_001_at135()} : B.Live}:
  {==}

def f1k22a_001_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k22a_plant(), f1k22a_001_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k22a_plant(), f1k22a_001_at90()}, B.Live{f1k22a_plant(), f1k22a_001_at135()}, f1k22a_001_stage90(), f1k22a_001_from135())

def f1k22a_001_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k22a_plant(), f1k22a_001_at45()}) == B.Live{f1k22a_plant(), f1k22a_001_at90()} : B.Live}:
  {==}

def f1k22a_001_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k22a_plant(), f1k22a_001_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k22a_plant(), f1k22a_001_at45()}, B.Live{f1k22a_plant(), f1k22a_001_at90()}, f1k22a_001_stage45(), f1k22a_001_from90())

def f1k22a_001_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k22a_plant(), f1k22a_001_at0()}) == B.Live{f1k22a_plant(), f1k22a_001_at45()} : B.Live}:
  {==}

def f1k22a_001_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k22a_plant(), f1k22a_001_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k22a_plant(), f1k22a_001_at0()}, B.Live{f1k22a_plant(), f1k22a_001_at45()}, f1k22a_001_stage0(), f1k22a_001_from45())

def f1k22a_001_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_001_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_start(_, Open.turned(False{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f1k22a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k22a_001_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k22a_001_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k22a_plant(), f1k22a_001_at0()}, f1k22a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k22a_001_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k22a_001_from0())

def f2k22a_001_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k22a_plant(), f1k22a_001_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k22a_plant()), f2k22a_start(_, OpenT.turned(False{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k22a_plant()), f2k22a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k22a_plant()), f2k22a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f2k22a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k22a_001_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k22a_001_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k22a_plant(), f1k22a_001_at0()}, f2k22a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k22a_flat(), f2k22a_001_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k22a_001_from0())

# ---- f1k22a_010: a leak after 159 ticks. e1 at 2, 1 starts with False{}, e4 at 8, 1 starts with False{}, e5 at 3, 1 starts with True{} ----

def f1k22a_010_at0() -> B.State:
  f1k22a_start(Open.turned(False{}), Open.turned(False{}), Open.turned(True{}))

def f1k22a_010_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k22a_010_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f1k22a_010_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k22a_010_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k22a_plant(), f1k22a_010_at135()}))):
  {==}

def f1k22a_010_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k22a_plant(), f1k22a_010_at90()}) == B.Live{f1k22a_plant(), f1k22a_010_at135()} : B.Live}:
  {==}

def f1k22a_010_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k22a_plant(), f1k22a_010_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k22a_plant(), f1k22a_010_at90()}, B.Live{f1k22a_plant(), f1k22a_010_at135()}, f1k22a_010_stage90(), f1k22a_010_from135())

def f1k22a_010_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k22a_plant(), f1k22a_010_at45()}) == B.Live{f1k22a_plant(), f1k22a_010_at90()} : B.Live}:
  {==}

def f1k22a_010_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k22a_plant(), f1k22a_010_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k22a_plant(), f1k22a_010_at45()}, B.Live{f1k22a_plant(), f1k22a_010_at90()}, f1k22a_010_stage45(), f1k22a_010_from90())

def f1k22a_010_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k22a_plant(), f1k22a_010_at0()}) == B.Live{f1k22a_plant(), f1k22a_010_at45()} : B.Live}:
  {==}

def f1k22a_010_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k22a_plant(), f1k22a_010_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k22a_plant(), f1k22a_010_at0()}, B.Live{f1k22a_plant(), f1k22a_010_at45()}, f1k22a_010_stage0(), f1k22a_010_from45())

def f1k22a_010_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_010_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_start(_, Open.turned(False{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f1k22a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k22a_010_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k22a_010_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k22a_plant(), f1k22a_010_at0()}, f1k22a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k22a_010_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k22a_010_from0())

def f2k22a_010_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k22a_plant(), f1k22a_010_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k22a_plant()), f2k22a_start(_, OpenT.turned(False{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k22a_plant()), f2k22a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k22a_plant()), f2k22a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f2k22a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k22a_010_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k22a_010_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k22a_plant(), f1k22a_010_at0()}, f2k22a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k22a_flat(), f2k22a_010_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k22a_010_from0())

# ---- f1k22a_011: a leak after 159 ticks. e1 at 2, 1 starts with True{}, e4 at 8, 1 starts with False{}, e5 at 3, 1 starts with True{} ----

def f1k22a_011_at0() -> B.State:
  f1k22a_start(Open.turned(True{}), Open.turned(False{}), Open.turned(True{}))

def f1k22a_011_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k22a_011_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f1k22a_011_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k22a_011_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k22a_plant(), f1k22a_011_at135()}))):
  {==}

def f1k22a_011_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k22a_plant(), f1k22a_011_at90()}) == B.Live{f1k22a_plant(), f1k22a_011_at135()} : B.Live}:
  {==}

def f1k22a_011_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k22a_plant(), f1k22a_011_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k22a_plant(), f1k22a_011_at90()}, B.Live{f1k22a_plant(), f1k22a_011_at135()}, f1k22a_011_stage90(), f1k22a_011_from135())

def f1k22a_011_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k22a_plant(), f1k22a_011_at45()}) == B.Live{f1k22a_plant(), f1k22a_011_at90()} : B.Live}:
  {==}

def f1k22a_011_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k22a_plant(), f1k22a_011_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k22a_plant(), f1k22a_011_at45()}, B.Live{f1k22a_plant(), f1k22a_011_at90()}, f1k22a_011_stage45(), f1k22a_011_from90())

def f1k22a_011_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k22a_plant(), f1k22a_011_at0()}) == B.Live{f1k22a_plant(), f1k22a_011_at45()} : B.Live}:
  {==}

def f1k22a_011_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k22a_plant(), f1k22a_011_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k22a_plant(), f1k22a_011_at0()}, B.Live{f1k22a_plant(), f1k22a_011_at45()}, f1k22a_011_stage0(), f1k22a_011_from45())

def f1k22a_011_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_011_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_start(_, Open.turned(False{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f1k22a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k22a_011_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k22a_011_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k22a_plant(), f1k22a_011_at0()}, f1k22a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k22a_011_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k22a_011_from0())

def f2k22a_011_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k22a_plant(), f1k22a_011_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k22a_plant()), f2k22a_start(_, OpenT.turned(False{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k22a_plant()), f2k22a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k22a_plant()), f2k22a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f2k22a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k22a_011_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k22a_011_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k22a_plant(), f1k22a_011_at0()}, f2k22a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k22a_flat(), f2k22a_011_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k22a_011_from0())

# ---- f1k22a_100: a leak after 159 ticks. e1 at 2, 1 starts with False{}, e4 at 8, 1 starts with True{}, e5 at 3, 1 starts with False{} ----

def f1k22a_100_at0() -> B.State:
  f1k22a_start(Open.turned(False{}), Open.turned(True{}), Open.turned(False{}))

def f1k22a_100_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k22a_100_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f1k22a_100_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k22a_100_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k22a_plant(), f1k22a_100_at135()}))):
  {==}

def f1k22a_100_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k22a_plant(), f1k22a_100_at90()}) == B.Live{f1k22a_plant(), f1k22a_100_at135()} : B.Live}:
  {==}

def f1k22a_100_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k22a_plant(), f1k22a_100_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k22a_plant(), f1k22a_100_at90()}, B.Live{f1k22a_plant(), f1k22a_100_at135()}, f1k22a_100_stage90(), f1k22a_100_from135())

def f1k22a_100_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k22a_plant(), f1k22a_100_at45()}) == B.Live{f1k22a_plant(), f1k22a_100_at90()} : B.Live}:
  {==}

def f1k22a_100_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k22a_plant(), f1k22a_100_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k22a_plant(), f1k22a_100_at45()}, B.Live{f1k22a_plant(), f1k22a_100_at90()}, f1k22a_100_stage45(), f1k22a_100_from90())

def f1k22a_100_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k22a_plant(), f1k22a_100_at0()}) == B.Live{f1k22a_plant(), f1k22a_100_at45()} : B.Live}:
  {==}

def f1k22a_100_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k22a_plant(), f1k22a_100_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k22a_plant(), f1k22a_100_at0()}, B.Live{f1k22a_plant(), f1k22a_100_at45()}, f1k22a_100_stage0(), f1k22a_100_from45())

def f1k22a_100_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_100_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_start(_, Open.turned(True{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f1k22a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k22a_100_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k22a_100_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k22a_plant(), f1k22a_100_at0()}, f1k22a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k22a_100_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k22a_100_from0())

def f2k22a_100_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k22a_plant(), f1k22a_100_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k22a_plant()), f2k22a_start(_, OpenT.turned(True{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k22a_plant()), f2k22a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k22a_plant()), f2k22a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f2k22a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k22a_100_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k22a_100_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k22a_plant(), f1k22a_100_at0()}, f2k22a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k22a_flat(), f2k22a_100_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k22a_100_from0())

# ---- f1k22a_101: a leak after 159 ticks. e1 at 2, 1 starts with True{}, e4 at 8, 1 starts with True{}, e5 at 3, 1 starts with False{} ----

def f1k22a_101_at0() -> B.State:
  f1k22a_start(Open.turned(True{}), Open.turned(True{}), Open.turned(False{}))

def f1k22a_101_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k22a_101_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f1k22a_101_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k22a_101_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k22a_plant(), f1k22a_101_at135()}))):
  {==}

def f1k22a_101_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k22a_plant(), f1k22a_101_at90()}) == B.Live{f1k22a_plant(), f1k22a_101_at135()} : B.Live}:
  {==}

def f1k22a_101_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k22a_plant(), f1k22a_101_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k22a_plant(), f1k22a_101_at90()}, B.Live{f1k22a_plant(), f1k22a_101_at135()}, f1k22a_101_stage90(), f1k22a_101_from135())

def f1k22a_101_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k22a_plant(), f1k22a_101_at45()}) == B.Live{f1k22a_plant(), f1k22a_101_at90()} : B.Live}:
  {==}

def f1k22a_101_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k22a_plant(), f1k22a_101_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k22a_plant(), f1k22a_101_at45()}, B.Live{f1k22a_plant(), f1k22a_101_at90()}, f1k22a_101_stage45(), f1k22a_101_from90())

def f1k22a_101_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k22a_plant(), f1k22a_101_at0()}) == B.Live{f1k22a_plant(), f1k22a_101_at45()} : B.Live}:
  {==}

def f1k22a_101_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k22a_plant(), f1k22a_101_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k22a_plant(), f1k22a_101_at0()}, B.Live{f1k22a_plant(), f1k22a_101_at45()}, f1k22a_101_stage0(), f1k22a_101_from45())

def f1k22a_101_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_101_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_start(_, Open.turned(True{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f1k22a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k22a_101_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k22a_101_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k22a_plant(), f1k22a_101_at0()}, f1k22a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k22a_101_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k22a_101_from0())

def f2k22a_101_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k22a_plant(), f1k22a_101_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k22a_plant()), f2k22a_start(_, OpenT.turned(True{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k22a_plant()), f2k22a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k22a_plant()), f2k22a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f2k22a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k22a_101_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k22a_101_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k22a_plant(), f1k22a_101_at0()}, f2k22a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k22a_flat(), f2k22a_101_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k22a_101_from0())

# ---- f1k22a_110: a leak after 159 ticks. e1 at 2, 1 starts with False{}, e4 at 8, 1 starts with True{}, e5 at 3, 1 starts with True{} ----

def f1k22a_110_at0() -> B.State:
  f1k22a_start(Open.turned(False{}), Open.turned(True{}), Open.turned(True{}))

def f1k22a_110_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k22a_110_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f1k22a_110_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k22a_110_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k22a_plant(), f1k22a_110_at135()}))):
  {==}

def f1k22a_110_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k22a_plant(), f1k22a_110_at90()}) == B.Live{f1k22a_plant(), f1k22a_110_at135()} : B.Live}:
  {==}

def f1k22a_110_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k22a_plant(), f1k22a_110_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k22a_plant(), f1k22a_110_at90()}, B.Live{f1k22a_plant(), f1k22a_110_at135()}, f1k22a_110_stage90(), f1k22a_110_from135())

def f1k22a_110_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k22a_plant(), f1k22a_110_at45()}) == B.Live{f1k22a_plant(), f1k22a_110_at90()} : B.Live}:
  {==}

def f1k22a_110_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k22a_plant(), f1k22a_110_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k22a_plant(), f1k22a_110_at45()}, B.Live{f1k22a_plant(), f1k22a_110_at90()}, f1k22a_110_stage45(), f1k22a_110_from90())

def f1k22a_110_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k22a_plant(), f1k22a_110_at0()}) == B.Live{f1k22a_plant(), f1k22a_110_at45()} : B.Live}:
  {==}

def f1k22a_110_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k22a_plant(), f1k22a_110_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k22a_plant(), f1k22a_110_at0()}, B.Live{f1k22a_plant(), f1k22a_110_at45()}, f1k22a_110_stage0(), f1k22a_110_from45())

def f1k22a_110_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_110_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_start(_, Open.turned(True{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f1k22a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k22a_110_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k22a_110_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k22a_plant(), f1k22a_110_at0()}, f1k22a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k22a_110_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k22a_110_from0())

def f2k22a_110_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k22a_plant(), f1k22a_110_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k22a_plant()), f2k22a_start(_, OpenT.turned(True{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k22a_plant()), f2k22a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k22a_plant()), f2k22a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f2k22a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k22a_110_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k22a_110_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k22a_plant(), f1k22a_110_at0()}, f2k22a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k22a_flat(), f2k22a_110_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k22a_110_from0())

# ---- f1k22a_111: a leak after 159 ticks. e1 at 2, 1 starts with True{}, e4 at 8, 1 starts with True{}, e5 at 3, 1 starts with True{} ----

def f1k22a_111_at0() -> B.State:
  f1k22a_start(Open.turned(True{}), Open.turned(True{}), Open.turned(True{}))

def f1k22a_111_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 15n], 5n, True{}, False{}}

def f1k22a_111_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f1k22a_111_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [45n, 45n], 15n, True{}, False{}}

def f1k22a_111_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f1k22a_plant(), f1k22a_111_at135()}))):
  {==}

def f1k22a_111_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k22a_plant(), f1k22a_111_at90()}) == B.Live{f1k22a_plant(), f1k22a_111_at135()} : B.Live}:
  {==}

def f1k22a_111_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f1k22a_plant(), f1k22a_111_at90()}))):
  Open.onward(45n, 24n, B.Live{f1k22a_plant(), f1k22a_111_at90()}, B.Live{f1k22a_plant(), f1k22a_111_at135()}, f1k22a_111_stage90(), f1k22a_111_from135())

def f1k22a_111_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k22a_plant(), f1k22a_111_at45()}) == B.Live{f1k22a_plant(), f1k22a_111_at90()} : B.Live}:
  {==}

def f1k22a_111_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k22a_plant(), f1k22a_111_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f1k22a_plant(), f1k22a_111_at45()}, B.Live{f1k22a_plant(), f1k22a_111_at90()}, f1k22a_111_stage45(), f1k22a_111_from90())

def f1k22a_111_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k22a_plant(), f1k22a_111_at0()}) == B.Live{f1k22a_plant(), f1k22a_111_at45()} : B.Live}:
  {==}

def f1k22a_111_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k22a_plant(), f1k22a_111_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f1k22a_plant(), f1k22a_111_at0()}, B.Live{f1k22a_plant(), f1k22a_111_at45()}, f1k22a_111_stage0(), f1k22a_111_from45())

def f1k22a_111_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_111_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_start(_, Open.turned(True{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k22a_plant(), f1k22a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f1k22a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k22a_111_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k22a_111_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f1k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k22a_plant(), f1k22a_111_at0()}, f1k22a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k22a_111_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k22a_111_from0())

def f2k22a_111_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k22a_plant(), f1k22a_111_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k22a_plant()), f2k22a_start(_, OpenT.turned(True{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k22a_plant()), f2k22a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k22a_plant()), f2k22a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f2k22a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k22a_111_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k22a_111_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f2k22a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k22a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f1k22a_plant(), f1k22a_111_at0()}, f2k22a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k22a_flat(), f2k22a_111_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f1k22a_111_from0())
