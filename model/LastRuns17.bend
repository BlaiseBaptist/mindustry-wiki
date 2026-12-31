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

# ==== f0k46a: F0 K46 23 B End-GateUnder-Inert-Sort6-Link-GateOver ====

def f0k46a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, B.bool_at(o, 1n), True{}, True{}, B.bool_at(o, 4n), B.bool_at(o, 5n), True{}, True{}, B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f0k46a_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{5n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}]}, B.Gate{B.Over{}, None{}, B.Four{Some{9n}, Some{11n}, Some{5n}, Some{2n}}}, B.Span{True{}, True{}, Some{B.Way{3n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{9n, Game.East{}}, B.Way{13n, Game.South{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{4n, Game.North{}}, B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{7n}, Some{12n}, Some{6n}, Some{3n}}}, B.Gate{B.Invert{}, Some{M.Coal{}}, B.Four{Some{1n}, Some{10n}, Some{0n}, Some{8n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{4n, Game.West{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{2n, Game.West{}}]}, B.Track{43003360, False{}, Game.South{}, Some{5n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{1n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 15n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f0k46a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 5n, 0n, e0), Open.tile(B.Overflow{}, 8n, 1n, e1), Open.phase(8n, 0n, Some{Game.Link{2n, 0n}}, e2), Open.phase(2n, 0n, None{}, e3), Open.tile(B.Underflow{}, 2n, 1n, e4), Open.picks(B.Inverted{}, 7n, 1n, Some{M.Coal{}}, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Smelter{}, 3n, 0n, e7), Open.tile(B.Node{}, 7n, 0n, e8), Open.tile(B.Smelter{}, 9n, 0n, e9)]}, [P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 1n, Game.North{}}, P.Outlet{8n, 0n, Game.South{}}], [Game.Link{7n, 0n}]}

def f0k46a_start(+c1: B.Cell, +c4: B.Cell, +c5: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, c1, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c4, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f0k46a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k46a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), Blank.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f3k46a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 4n, e0), Open.tile(B.Overflow{}, 1n, 2n, e1), Open.phase(0n, 2n, Some{Game.Link{0n, 8n}}, e2), Open.phase(0n, 8n, None{}, e3), Open.tile(B.Underflow{}, 1n, 8n, e4), Open.picks(B.Inverted{}, 1n, 3n, Some{M.Coal{}}, e5), Open.tile(B.Smelter{}, 0n, 9n, e6), Open.tile(B.Smelter{}, 0n, 6n, e7), Open.tile(B.Node{}, 0n, 3n, e8), Open.tile(B.Smelter{}, 0n, 0n, e9)]}, [P.Inlet{1n, 3n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 8n, Game.East{}}, P.Outlet{0n, 2n, Game.West{}}], [Game.Link{0n, 3n}]}

def f3k46a_start(+c1: B.Cell, +c4: B.Cell, +c5: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, c1, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c4, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f3k46a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k46a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k46a_plant()), f3k46a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), BlankN.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f0k46a_flat() -> M.Yes(Turn.flat_plant(f0k46a_plant())):
  {==}

# ---- f0k46a_000: a leak after 159 ticks. e1 at 8, 1 starts with False{}, e4 at 2, 1 starts with False{}, e5 at 7, 1 starts with False{} ----

def f0k46a_000_at0() -> B.State:
  f0k46a_start(Open.turned(False{}), Open.turned(False{}), Open.turned(False{}))

def f0k46a_000_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k46a_000_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f0k46a_000_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k46a_000_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f0k46a_plant(), f0k46a_000_at135()}))):
  {==}

def f0k46a_000_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k46a_plant(), f0k46a_000_at90()}) == B.Live{f0k46a_plant(), f0k46a_000_at135()} : B.Live}:
  {==}

def f0k46a_000_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f0k46a_plant(), f0k46a_000_at90()}))):
  Open.onward(45n, 24n, B.Live{f0k46a_plant(), f0k46a_000_at90()}, B.Live{f0k46a_plant(), f0k46a_000_at135()}, f0k46a_000_stage90(), f0k46a_000_from135())

def f0k46a_000_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k46a_plant(), f0k46a_000_at45()}) == B.Live{f0k46a_plant(), f0k46a_000_at90()} : B.Live}:
  {==}

def f0k46a_000_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k46a_plant(), f0k46a_000_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f0k46a_plant(), f0k46a_000_at45()}, B.Live{f0k46a_plant(), f0k46a_000_at90()}, f0k46a_000_stage45(), f0k46a_000_from90())

def f0k46a_000_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k46a_plant(), f0k46a_000_at0()}) == B.Live{f0k46a_plant(), f0k46a_000_at45()} : B.Live}:
  {==}

def f0k46a_000_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k46a_plant(), f0k46a_000_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k46a_plant(), f0k46a_000_at0()}, B.Live{f0k46a_plant(), f0k46a_000_at45()}, f0k46a_000_stage0(), f0k46a_000_from45())

def f0k46a_000_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_000_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_start(_, Open.turned(False{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f0k46a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k46a_000_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k46a_000_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k46a_plant(), f0k46a_000_at0()}, f0k46a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k46a_000_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k46a_000_from0())

def f3k46a_000_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k46a_plant(), f0k46a_000_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k46a_plant()), f3k46a_start(_, OpenT.turned(False{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k46a_plant()), f3k46a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k46a_plant()), f3k46a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f3k46a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k46a_000_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k46a_000_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k46a_plant(), f0k46a_000_at0()}, f3k46a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k46a_flat(), f3k46a_000_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k46a_000_from0())

# ---- f0k46a_001: a leak after 159 ticks. e1 at 8, 1 starts with True{}, e4 at 2, 1 starts with False{}, e5 at 7, 1 starts with False{} ----

def f0k46a_001_at0() -> B.State:
  f0k46a_start(Open.turned(True{}), Open.turned(False{}), Open.turned(False{}))

def f0k46a_001_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k46a_001_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f0k46a_001_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k46a_001_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f0k46a_plant(), f0k46a_001_at135()}))):
  {==}

def f0k46a_001_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k46a_plant(), f0k46a_001_at90()}) == B.Live{f0k46a_plant(), f0k46a_001_at135()} : B.Live}:
  {==}

def f0k46a_001_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f0k46a_plant(), f0k46a_001_at90()}))):
  Open.onward(45n, 24n, B.Live{f0k46a_plant(), f0k46a_001_at90()}, B.Live{f0k46a_plant(), f0k46a_001_at135()}, f0k46a_001_stage90(), f0k46a_001_from135())

def f0k46a_001_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k46a_plant(), f0k46a_001_at45()}) == B.Live{f0k46a_plant(), f0k46a_001_at90()} : B.Live}:
  {==}

def f0k46a_001_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k46a_plant(), f0k46a_001_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f0k46a_plant(), f0k46a_001_at45()}, B.Live{f0k46a_plant(), f0k46a_001_at90()}, f0k46a_001_stage45(), f0k46a_001_from90())

def f0k46a_001_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k46a_plant(), f0k46a_001_at0()}) == B.Live{f0k46a_plant(), f0k46a_001_at45()} : B.Live}:
  {==}

def f0k46a_001_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k46a_plant(), f0k46a_001_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k46a_plant(), f0k46a_001_at0()}, B.Live{f0k46a_plant(), f0k46a_001_at45()}, f0k46a_001_stage0(), f0k46a_001_from45())

def f0k46a_001_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_001_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_start(_, Open.turned(False{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f0k46a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k46a_001_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k46a_001_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k46a_plant(), f0k46a_001_at0()}, f0k46a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k46a_001_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k46a_001_from0())

def f3k46a_001_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k46a_plant(), f0k46a_001_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k46a_plant()), f3k46a_start(_, OpenT.turned(False{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k46a_plant()), f3k46a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k46a_plant()), f3k46a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f3k46a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k46a_001_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k46a_001_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k46a_plant(), f0k46a_001_at0()}, f3k46a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k46a_flat(), f3k46a_001_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k46a_001_from0())

# ---- f0k46a_010: a leak after 159 ticks. e1 at 8, 1 starts with False{}, e4 at 2, 1 starts with False{}, e5 at 7, 1 starts with True{} ----

def f0k46a_010_at0() -> B.State:
  f0k46a_start(Open.turned(False{}), Open.turned(False{}), Open.turned(True{}))

def f0k46a_010_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k46a_010_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f0k46a_010_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k46a_010_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f0k46a_plant(), f0k46a_010_at135()}))):
  {==}

def f0k46a_010_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k46a_plant(), f0k46a_010_at90()}) == B.Live{f0k46a_plant(), f0k46a_010_at135()} : B.Live}:
  {==}

def f0k46a_010_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f0k46a_plant(), f0k46a_010_at90()}))):
  Open.onward(45n, 24n, B.Live{f0k46a_plant(), f0k46a_010_at90()}, B.Live{f0k46a_plant(), f0k46a_010_at135()}, f0k46a_010_stage90(), f0k46a_010_from135())

def f0k46a_010_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k46a_plant(), f0k46a_010_at45()}) == B.Live{f0k46a_plant(), f0k46a_010_at90()} : B.Live}:
  {==}

def f0k46a_010_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k46a_plant(), f0k46a_010_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f0k46a_plant(), f0k46a_010_at45()}, B.Live{f0k46a_plant(), f0k46a_010_at90()}, f0k46a_010_stage45(), f0k46a_010_from90())

def f0k46a_010_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k46a_plant(), f0k46a_010_at0()}) == B.Live{f0k46a_plant(), f0k46a_010_at45()} : B.Live}:
  {==}

def f0k46a_010_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k46a_plant(), f0k46a_010_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k46a_plant(), f0k46a_010_at0()}, B.Live{f0k46a_plant(), f0k46a_010_at45()}, f0k46a_010_stage0(), f0k46a_010_from45())

def f0k46a_010_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_010_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_start(_, Open.turned(False{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f0k46a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k46a_010_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k46a_010_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k46a_plant(), f0k46a_010_at0()}, f0k46a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k46a_010_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k46a_010_from0())

def f3k46a_010_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k46a_plant(), f0k46a_010_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k46a_plant()), f3k46a_start(_, OpenT.turned(False{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k46a_plant()), f3k46a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k46a_plant()), f3k46a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f3k46a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k46a_010_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k46a_010_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k46a_plant(), f0k46a_010_at0()}, f3k46a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k46a_flat(), f3k46a_010_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k46a_010_from0())

# ---- f0k46a_011: a leak after 159 ticks. e1 at 8, 1 starts with True{}, e4 at 2, 1 starts with False{}, e5 at 7, 1 starts with True{} ----

def f0k46a_011_at0() -> B.State:
  f0k46a_start(Open.turned(True{}), Open.turned(False{}), Open.turned(True{}))

def f0k46a_011_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k46a_011_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f0k46a_011_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k46a_011_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f0k46a_plant(), f0k46a_011_at135()}))):
  {==}

def f0k46a_011_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k46a_plant(), f0k46a_011_at90()}) == B.Live{f0k46a_plant(), f0k46a_011_at135()} : B.Live}:
  {==}

def f0k46a_011_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f0k46a_plant(), f0k46a_011_at90()}))):
  Open.onward(45n, 24n, B.Live{f0k46a_plant(), f0k46a_011_at90()}, B.Live{f0k46a_plant(), f0k46a_011_at135()}, f0k46a_011_stage90(), f0k46a_011_from135())

def f0k46a_011_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k46a_plant(), f0k46a_011_at45()}) == B.Live{f0k46a_plant(), f0k46a_011_at90()} : B.Live}:
  {==}

def f0k46a_011_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k46a_plant(), f0k46a_011_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f0k46a_plant(), f0k46a_011_at45()}, B.Live{f0k46a_plant(), f0k46a_011_at90()}, f0k46a_011_stage45(), f0k46a_011_from90())

def f0k46a_011_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k46a_plant(), f0k46a_011_at0()}) == B.Live{f0k46a_plant(), f0k46a_011_at45()} : B.Live}:
  {==}

def f0k46a_011_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k46a_plant(), f0k46a_011_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k46a_plant(), f0k46a_011_at0()}, B.Live{f0k46a_plant(), f0k46a_011_at45()}, f0k46a_011_stage0(), f0k46a_011_from45())

def f0k46a_011_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_011_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_start(_, Open.turned(False{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f0k46a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k46a_011_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k46a_011_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k46a_plant(), f0k46a_011_at0()}, f0k46a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k46a_011_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k46a_011_from0())

def f3k46a_011_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k46a_plant(), f0k46a_011_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k46a_plant()), f3k46a_start(_, OpenT.turned(False{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k46a_plant()), f3k46a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k46a_plant()), f3k46a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f3k46a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k46a_011_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k46a_011_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k46a_plant(), f0k46a_011_at0()}, f3k46a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k46a_flat(), f3k46a_011_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k46a_011_from0())

# ---- f0k46a_100: a leak after 159 ticks. e1 at 8, 1 starts with False{}, e4 at 2, 1 starts with True{}, e5 at 7, 1 starts with False{} ----

def f0k46a_100_at0() -> B.State:
  f0k46a_start(Open.turned(False{}), Open.turned(True{}), Open.turned(False{}))

def f0k46a_100_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k46a_100_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f0k46a_100_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k46a_100_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f0k46a_plant(), f0k46a_100_at135()}))):
  {==}

def f0k46a_100_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k46a_plant(), f0k46a_100_at90()}) == B.Live{f0k46a_plant(), f0k46a_100_at135()} : B.Live}:
  {==}

def f0k46a_100_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f0k46a_plant(), f0k46a_100_at90()}))):
  Open.onward(45n, 24n, B.Live{f0k46a_plant(), f0k46a_100_at90()}, B.Live{f0k46a_plant(), f0k46a_100_at135()}, f0k46a_100_stage90(), f0k46a_100_from135())

def f0k46a_100_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k46a_plant(), f0k46a_100_at45()}) == B.Live{f0k46a_plant(), f0k46a_100_at90()} : B.Live}:
  {==}

def f0k46a_100_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k46a_plant(), f0k46a_100_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f0k46a_plant(), f0k46a_100_at45()}, B.Live{f0k46a_plant(), f0k46a_100_at90()}, f0k46a_100_stage45(), f0k46a_100_from90())

def f0k46a_100_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k46a_plant(), f0k46a_100_at0()}) == B.Live{f0k46a_plant(), f0k46a_100_at45()} : B.Live}:
  {==}

def f0k46a_100_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k46a_plant(), f0k46a_100_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k46a_plant(), f0k46a_100_at0()}, B.Live{f0k46a_plant(), f0k46a_100_at45()}, f0k46a_100_stage0(), f0k46a_100_from45())

def f0k46a_100_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_100_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_start(_, Open.turned(True{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f0k46a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k46a_100_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k46a_100_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k46a_plant(), f0k46a_100_at0()}, f0k46a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k46a_100_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k46a_100_from0())

def f3k46a_100_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k46a_plant(), f0k46a_100_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k46a_plant()), f3k46a_start(_, OpenT.turned(True{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k46a_plant()), f3k46a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k46a_plant()), f3k46a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f3k46a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k46a_100_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k46a_100_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k46a_plant(), f0k46a_100_at0()}, f3k46a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k46a_flat(), f3k46a_100_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k46a_100_from0())

# ---- f0k46a_101: a leak after 159 ticks. e1 at 8, 1 starts with True{}, e4 at 2, 1 starts with True{}, e5 at 7, 1 starts with False{} ----

def f0k46a_101_at0() -> B.State:
  f0k46a_start(Open.turned(True{}), Open.turned(True{}), Open.turned(False{}))

def f0k46a_101_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k46a_101_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f0k46a_101_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k46a_101_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f0k46a_plant(), f0k46a_101_at135()}))):
  {==}

def f0k46a_101_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k46a_plant(), f0k46a_101_at90()}) == B.Live{f0k46a_plant(), f0k46a_101_at135()} : B.Live}:
  {==}

def f0k46a_101_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f0k46a_plant(), f0k46a_101_at90()}))):
  Open.onward(45n, 24n, B.Live{f0k46a_plant(), f0k46a_101_at90()}, B.Live{f0k46a_plant(), f0k46a_101_at135()}, f0k46a_101_stage90(), f0k46a_101_from135())

def f0k46a_101_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k46a_plant(), f0k46a_101_at45()}) == B.Live{f0k46a_plant(), f0k46a_101_at90()} : B.Live}:
  {==}

def f0k46a_101_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k46a_plant(), f0k46a_101_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f0k46a_plant(), f0k46a_101_at45()}, B.Live{f0k46a_plant(), f0k46a_101_at90()}, f0k46a_101_stage45(), f0k46a_101_from90())

def f0k46a_101_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k46a_plant(), f0k46a_101_at0()}) == B.Live{f0k46a_plant(), f0k46a_101_at45()} : B.Live}:
  {==}

def f0k46a_101_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k46a_plant(), f0k46a_101_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k46a_plant(), f0k46a_101_at0()}, B.Live{f0k46a_plant(), f0k46a_101_at45()}, f0k46a_101_stage0(), f0k46a_101_from45())

def f0k46a_101_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_101_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_start(_, Open.turned(True{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f0k46a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k46a_101_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k46a_101_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k46a_plant(), f0k46a_101_at0()}, f0k46a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k46a_101_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k46a_101_from0())

def f3k46a_101_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k46a_plant(), f0k46a_101_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k46a_plant()), f3k46a_start(_, OpenT.turned(True{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k46a_plant()), f3k46a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k46a_plant()), f3k46a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f3k46a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k46a_101_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k46a_101_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k46a_plant(), f0k46a_101_at0()}, f3k46a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k46a_flat(), f3k46a_101_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k46a_101_from0())

# ---- f0k46a_110: a leak after 159 ticks. e1 at 8, 1 starts with False{}, e4 at 2, 1 starts with True{}, e5 at 7, 1 starts with True{} ----

def f0k46a_110_at0() -> B.State:
  f0k46a_start(Open.turned(False{}), Open.turned(True{}), Open.turned(True{}))

def f0k46a_110_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k46a_110_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f0k46a_110_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k46a_110_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f0k46a_plant(), f0k46a_110_at135()}))):
  {==}

def f0k46a_110_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k46a_plant(), f0k46a_110_at90()}) == B.Live{f0k46a_plant(), f0k46a_110_at135()} : B.Live}:
  {==}

def f0k46a_110_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f0k46a_plant(), f0k46a_110_at90()}))):
  Open.onward(45n, 24n, B.Live{f0k46a_plant(), f0k46a_110_at90()}, B.Live{f0k46a_plant(), f0k46a_110_at135()}, f0k46a_110_stage90(), f0k46a_110_from135())

def f0k46a_110_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k46a_plant(), f0k46a_110_at45()}) == B.Live{f0k46a_plant(), f0k46a_110_at90()} : B.Live}:
  {==}

def f0k46a_110_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k46a_plant(), f0k46a_110_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f0k46a_plant(), f0k46a_110_at45()}, B.Live{f0k46a_plant(), f0k46a_110_at90()}, f0k46a_110_stage45(), f0k46a_110_from90())

def f0k46a_110_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k46a_plant(), f0k46a_110_at0()}) == B.Live{f0k46a_plant(), f0k46a_110_at45()} : B.Live}:
  {==}

def f0k46a_110_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k46a_plant(), f0k46a_110_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k46a_plant(), f0k46a_110_at0()}, B.Live{f0k46a_plant(), f0k46a_110_at45()}, f0k46a_110_stage0(), f0k46a_110_from45())

def f0k46a_110_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_110_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_start(_, Open.turned(True{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f0k46a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k46a_110_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k46a_110_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k46a_plant(), f0k46a_110_at0()}, f0k46a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k46a_110_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k46a_110_from0())

def f3k46a_110_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k46a_plant(), f0k46a_110_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k46a_plant()), f3k46a_start(_, OpenT.turned(True{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k46a_plant()), f3k46a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k46a_plant()), f3k46a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f3k46a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k46a_110_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k46a_110_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k46a_plant(), f0k46a_110_at0()}, f3k46a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k46a_flat(), f3k46a_110_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k46a_110_from0())

# ---- f0k46a_111: a leak after 159 ticks. e1 at 8, 1 starts with True{}, e4 at 2, 1 starts with True{}, e5 at 7, 1 starts with True{} ----

def f0k46a_111_at0() -> B.State:
  f0k46a_start(Open.turned(True{}), Open.turned(True{}), Open.turned(True{}))

def f0k46a_111_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k46a_111_at90() -> B.State:
  B.State{[B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f0k46a_111_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{2n, 10n, 0n, 7, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k46a_111_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f0k46a_plant(), f0k46a_111_at135()}))):
  {==}

def f0k46a_111_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k46a_plant(), f0k46a_111_at90()}) == B.Live{f0k46a_plant(), f0k46a_111_at135()} : B.Live}:
  {==}

def f0k46a_111_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f0k46a_plant(), f0k46a_111_at90()}))):
  Open.onward(45n, 24n, B.Live{f0k46a_plant(), f0k46a_111_at90()}, B.Live{f0k46a_plant(), f0k46a_111_at135()}, f0k46a_111_stage90(), f0k46a_111_from135())

def f0k46a_111_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k46a_plant(), f0k46a_111_at45()}) == B.Live{f0k46a_plant(), f0k46a_111_at90()} : B.Live}:
  {==}

def f0k46a_111_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k46a_plant(), f0k46a_111_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f0k46a_plant(), f0k46a_111_at45()}, B.Live{f0k46a_plant(), f0k46a_111_at90()}, f0k46a_111_stage45(), f0k46a_111_from90())

def f0k46a_111_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k46a_plant(), f0k46a_111_at0()}) == B.Live{f0k46a_plant(), f0k46a_111_at45()} : B.Live}:
  {==}

def f0k46a_111_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k46a_plant(), f0k46a_111_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k46a_plant(), f0k46a_111_at0()}, B.Live{f0k46a_plant(), f0k46a_111_at45()}, f0k46a_111_stage0(), f0k46a_111_from45())

def f0k46a_111_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_111_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_start(_, Open.turned(True{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k46a_plant(), f0k46a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f0k46a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k46a_111_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k46a_111_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f0k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k46a_plant(), f0k46a_111_at0()}, f0k46a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k46a_111_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k46a_111_from0())

def f3k46a_111_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k46a_plant(), f0k46a_111_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k46a_plant()), f3k46a_start(_, OpenT.turned(True{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k46a_plant()), f3k46a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k46a_plant()), f3k46a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f3k46a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k46a_111_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k46a_111_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f3k46a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k46a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k46a_plant(), f0k46a_111_at0()}, f3k46a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k46a_flat(), f3k46a_111_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k46a_111_from0())

# ==== f0k47a: F0 K47 23 B End-GateUnder-Inert-Sort6-Link-GateUnder ====

def f0k47a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, B.bool_at(o, 2n), True{}, True{}, True{}, True{}, B.bool_at(o, 7n), B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f0k47a_plant() -> B.Plant:
  B.Plant{[B.Fixed{}, B.Span{True{}, True{}, Some{B.Way{3n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{0n, Game.West{}}, B.Way{2n, Game.North{}}, B.Way{5n, Game.East{}}, B.Way{13n, Game.South{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{5n}, Some{11n}, Some{7n}, Some{1n}}}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{4n, Game.West{}}, B.Way{6n, Game.East{}}, B.Way{8n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{2n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{8n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Gate{B.Invert{}, Some{M.Coal{}}, B.Four{Some{2n}, Some{10n}, Some{9n}, Some{0n}}}, B.Gate{B.Under{}, None{}, B.Four{Some{6n}, Some{12n}, Some{4n}, Some{3n}}}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}]}, B.Track{43003360, False{}, Game.South{}, Some{7n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{2n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 15n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f0k47a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Node{}, 7n, 0n, e0), Open.phase(8n, 0n, Some{Game.Link{2n, 0n}}, e1), Open.tile(B.Underflow{}, 8n, 1n, e2), Open.phase(2n, 0n, None{}, e3), Open.tile(B.Smelter{}, 0n, 0n, e4), Open.tile(B.Smelter{}, 9n, 0n, e5), Open.tile(B.Smelter{}, 3n, 0n, e6), Open.picks(B.Inverted{}, 7n, 1n, Some{M.Coal{}}, e7), Open.tile(B.Underflow{}, 2n, 1n, e8), Open.tile(B.Smelter{}, 5n, 0n, e9)]}, [P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 1n, Game.North{}}, P.Outlet{8n, 0n, Game.South{}}], [Game.Link{7n, 0n}]}

def f0k47a_start(+c2: B.Cell, +c7: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c2, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c7, c8, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f0k47a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k47a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47a_plant(), f0k47a_start(Blank.e_Cell(B.flips_of(Open.rot(e2))), Blank.e_Cell(B.flips_of(Open.rot(e7))), Blank.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f3k47a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Node{}, 0n, 3n, e0), Open.phase(0n, 2n, Some{Game.Link{0n, 8n}}, e1), Open.tile(B.Underflow{}, 1n, 2n, e2), Open.phase(0n, 8n, None{}, e3), Open.tile(B.Smelter{}, 0n, 9n, e4), Open.tile(B.Smelter{}, 0n, 0n, e5), Open.tile(B.Smelter{}, 0n, 6n, e6), Open.picks(B.Inverted{}, 1n, 3n, Some{M.Coal{}}, e7), Open.tile(B.Underflow{}, 1n, 8n, e8), Open.tile(B.Smelter{}, 0n, 4n, e9)]}, [P.Inlet{1n, 3n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 8n, Game.East{}}, P.Outlet{0n, 2n, Game.West{}}], [Game.Link{0n, 3n}]}

def f3k47a_start(+c2: B.Cell, +c7: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c2, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c7, c8, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f3k47a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k47a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k47a_plant()), f3k47a_start(BlankN.e_Cell(B.flips_of(Open.rot(e2))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), BlankN.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f0k47a_flat() -> M.Yes(Turn.flat_plant(f0k47a_plant())):
  {==}

# ---- f0k47a_000: a leak after 237 ticks. e2 at 8, 1 starts with False{}, e7 at 7, 1 starts with False{}, e8 at 2, 1 starts with False{} ----

def f0k47a_000_at0() -> B.State:
  f0k47a_start(Open.turned(False{}), Open.turned(False{}), Open.turned(False{}))

def f0k47a_000_at45() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{3n, 3n, 0n, 11, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k47a_000_at90() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 5n, 0n, 16, 3n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 30n], 10n, True{}, False{}}

def f0k47a_000_at135() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{9n, 8n, 0n, 21, 3n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k47a_000_at180() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 3n, 0n, 8, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 26, 3n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 488552672}, 488552672, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [0n, 0n], 0n, True{}, False{}}

def f0k47a_000_at225() -> B.State:
  B.State{[B.Still{}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 7n, 1n, 13, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{10n, 10n, 0n, 31, 3n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [15n, 15n], 5n, True{}, False{}}

def f0k47a_000_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 12n, B.Live{f0k47a_plant(), f0k47a_000_at225()}))):
  {==}

def f0k47a_000_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47a_plant(), f0k47a_000_at180()}) == B.Live{f0k47a_plant(), f0k47a_000_at225()} : B.Live}:
  {==}

def f0k47a_000_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 12n), B.Live{f0k47a_plant(), f0k47a_000_at180()}))):
  Open.onward(45n, 12n, B.Live{f0k47a_plant(), f0k47a_000_at180()}, B.Live{f0k47a_plant(), f0k47a_000_at225()}, f0k47a_000_stage180(), f0k47a_000_from225())

def f0k47a_000_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47a_plant(), f0k47a_000_at135()}) == B.Live{f0k47a_plant(), f0k47a_000_at180()} : B.Live}:
  {==}

def f0k47a_000_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f0k47a_plant(), f0k47a_000_at135()}))):
  Open.onward(45n, Nat.add(45n, 12n), B.Live{f0k47a_plant(), f0k47a_000_at135()}, B.Live{f0k47a_plant(), f0k47a_000_at180()}, f0k47a_000_stage135(), f0k47a_000_from180())

def f0k47a_000_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47a_plant(), f0k47a_000_at90()}) == B.Live{f0k47a_plant(), f0k47a_000_at135()} : B.Live}:
  {==}

def f0k47a_000_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f0k47a_plant(), f0k47a_000_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f0k47a_plant(), f0k47a_000_at90()}, B.Live{f0k47a_plant(), f0k47a_000_at135()}, f0k47a_000_stage90(), f0k47a_000_from135())

def f0k47a_000_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47a_plant(), f0k47a_000_at45()}) == B.Live{f0k47a_plant(), f0k47a_000_at90()} : B.Live}:
  {==}

def f0k47a_000_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f0k47a_plant(), f0k47a_000_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f0k47a_plant(), f0k47a_000_at45()}, B.Live{f0k47a_plant(), f0k47a_000_at90()}, f0k47a_000_stage45(), f0k47a_000_from90())

def f0k47a_000_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47a_plant(), f0k47a_000_at0()}) == B.Live{f0k47a_plant(), f0k47a_000_at45()} : B.Live}:
  {==}

def f0k47a_000_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k47a_plant(), f0k47a_000_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f0k47a_plant(), f0k47a_000_at0()}, B.Live{f0k47a_plant(), f0k47a_000_at45()}, f0k47a_000_stage0(), f0k47a_000_from45())

def f0k47a_000_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h2: {Open.half(Open.rot(e2)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47a_plant(), f0k47a_000_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e2), False{}, h2) : {Blank.e_Live(Canon.fresh(f0k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47a_plant(), f0k47a_start(_, Open.turned(False{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f0k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47a_plant(), f0k47a_start(Blank.e_Cell(B.flips_of(Open.rot(e2))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f0k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47a_plant(), f0k47a_start(Blank.e_Cell(B.flips_of(Open.rot(e2))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f0k47a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k47a_000_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f0k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k47a_000_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8):
  Sure.open_sure(f0k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k47a_plant(), f0k47a_000_at0()}, f0k47a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k47a_000_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8), f0k47a_000_from0())

def f3k47a_000_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h2: {OpenT.half(Open.rot(e2)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k47a_plant(), f0k47a_000_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e2), False{}, h2) : {BlankN.e_Live(Canon.fresh(f3k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k47a_plant()), f3k47a_start(_, OpenT.turned(False{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f3k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k47a_plant()), f3k47a_start(BlankN.e_Cell(B.flips_of(Open.rot(e2))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f3k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k47a_plant()), f3k47a_start(BlankN.e_Cell(B.flips_of(Open.rot(e2))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f3k47a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k47a_000_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f3k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k47a_000_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8):
  Sure.turned_sure(f3k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k47a_plant(), f0k47a_000_at0()}, f3k47a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k47a_flat(), f3k47a_000_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8), f0k47a_000_from0())

# ==== f0k47b: F0 K47 23 B End-GateUnder-Inert-Sort6-Link-GateUnder ====

def f0k47b_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, B.bool_at(o, 1n), True{}, True{}, B.bool_at(o, 4n), B.bool_at(o, 5n), True{}, True{}, B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f0k47b_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{5n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{9n}, Some{11n}, Some{5n}, Some{2n}}}, B.Span{True{}, True{}, Some{B.Way{3n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.North{}}, B.Way{8n, Game.West{}}, B.Way{9n, Game.East{}}, B.Way{13n, Game.South{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{4n, Game.North{}}, B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{7n}, Some{12n}, Some{6n}, Some{3n}}}, B.Gate{B.Invert{}, Some{M.Coal{}}, B.Four{Some{1n}, Some{10n}, Some{0n}, Some{8n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{4n, Game.West{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{2n, Game.West{}}]}, B.Track{43003360, False{}, Game.South{}, Some{5n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{1n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 15n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f0k47b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 5n, 0n, e0), Open.tile(B.Underflow{}, 8n, 1n, e1), Open.phase(8n, 0n, Some{Game.Link{2n, 0n}}, e2), Open.phase(2n, 0n, None{}, e3), Open.tile(B.Underflow{}, 2n, 1n, e4), Open.picks(B.Inverted{}, 7n, 1n, Some{M.Coal{}}, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Smelter{}, 3n, 0n, e7), Open.tile(B.Node{}, 7n, 0n, e8), Open.tile(B.Smelter{}, 9n, 0n, e9)]}, [P.Inlet{7n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 1n, Game.North{}}, P.Outlet{8n, 0n, Game.South{}}], [Game.Link{7n, 0n}]}

def f0k47b_start(+c1: B.Cell, +c4: B.Cell, +c5: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, c1, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c4, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f0k47b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k47b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47b_plant(), f0k47b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), Blank.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f3k47b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 4n, e0), Open.tile(B.Underflow{}, 1n, 2n, e1), Open.phase(0n, 2n, Some{Game.Link{0n, 8n}}, e2), Open.phase(0n, 8n, None{}, e3), Open.tile(B.Underflow{}, 1n, 8n, e4), Open.picks(B.Inverted{}, 1n, 3n, Some{M.Coal{}}, e5), Open.tile(B.Smelter{}, 0n, 9n, e6), Open.tile(B.Smelter{}, 0n, 6n, e7), Open.tile(B.Node{}, 0n, 3n, e8), Open.tile(B.Smelter{}, 0n, 0n, e9)]}, [P.Inlet{1n, 3n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 8n, Game.East{}}, P.Outlet{0n, 2n, Game.West{}}], [Game.Link{0n, 3n}]}

def f3k47b_start(+c1: B.Cell, +c4: B.Cell, +c5: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, c1, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c4, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f3k47b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k47b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k47b_plant()), f3k47b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), BlankN.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f0k47b_flat() -> M.Yes(Turn.flat_plant(f0k47b_plant())):
  {==}

# ---- f0k47b_001: a leak after 246 ticks. e1 at 8, 1 starts with True{}, e4 at 2, 1 starts with False{}, e5 at 7, 1 starts with False{} ----

def f0k47b_001_at0() -> B.State:
  f0k47b_start(Open.turned(True{}), Open.turned(False{}), Open.turned(False{}))

def f0k47b_001_at45() -> B.State:
  B.State{[B.Smelt{3n, 3n, 0n, 16, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k47b_001_at90() -> B.State:
  B.State{[B.Smelt{6n, 5n, 0n, 21, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 413390688}, 413390688, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 30n], 10n, True{}, False{}}

def f0k47b_001_at135() -> B.State:
  B.State{[B.Smelt{9n, 8n, 0n, 26, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 507343168}, 507343168, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k47b_001_at180() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 31, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{10n, 4n, 0n, 14, 0n}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 3n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [0n, 0n], 0n, True{}, False{}}

def f0k47b_001_at225() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 36, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 2n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{10n, 7n, 0n, 19, 2n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Coal{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [15n, 15n], 5n, True{}, False{}}

def f0k47b_001_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 21n, B.Live{f0k47b_plant(), f0k47b_001_at225()}))):
  {==}

def f0k47b_001_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47b_plant(), f0k47b_001_at180()}) == B.Live{f0k47b_plant(), f0k47b_001_at225()} : B.Live}:
  {==}

def f0k47b_001_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 21n), B.Live{f0k47b_plant(), f0k47b_001_at180()}))):
  Open.onward(45n, 21n, B.Live{f0k47b_plant(), f0k47b_001_at180()}, B.Live{f0k47b_plant(), f0k47b_001_at225()}, f0k47b_001_stage180(), f0k47b_001_from225())

def f0k47b_001_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47b_plant(), f0k47b_001_at135()}) == B.Live{f0k47b_plant(), f0k47b_001_at180()} : B.Live}:
  {==}

def f0k47b_001_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 21n)), B.Live{f0k47b_plant(), f0k47b_001_at135()}))):
  Open.onward(45n, Nat.add(45n, 21n), B.Live{f0k47b_plant(), f0k47b_001_at135()}, B.Live{f0k47b_plant(), f0k47b_001_at180()}, f0k47b_001_stage135(), f0k47b_001_from180())

def f0k47b_001_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47b_plant(), f0k47b_001_at90()}) == B.Live{f0k47b_plant(), f0k47b_001_at135()} : B.Live}:
  {==}

def f0k47b_001_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))), B.Live{f0k47b_plant(), f0k47b_001_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 21n)), B.Live{f0k47b_plant(), f0k47b_001_at90()}, B.Live{f0k47b_plant(), f0k47b_001_at135()}, f0k47b_001_stage90(), f0k47b_001_from135())

def f0k47b_001_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47b_plant(), f0k47b_001_at45()}) == B.Live{f0k47b_plant(), f0k47b_001_at90()} : B.Live}:
  {==}

def f0k47b_001_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n)))), B.Live{f0k47b_plant(), f0k47b_001_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))), B.Live{f0k47b_plant(), f0k47b_001_at45()}, B.Live{f0k47b_plant(), f0k47b_001_at90()}, f0k47b_001_stage45(), f0k47b_001_from90())

def f0k47b_001_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47b_plant(), f0k47b_001_at0()}) == B.Live{f0k47b_plant(), f0k47b_001_at45()} : B.Live}:
  {==}

def f0k47b_001_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k47b_plant(), f0k47b_001_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n)))), B.Live{f0k47b_plant(), f0k47b_001_at0()}, B.Live{f0k47b_plant(), f0k47b_001_at45()}, f0k47b_001_stage0(), f0k47b_001_from45())

def f0k47b_001_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47b_plant(), f0k47b_001_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f0k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47b_plant(), f0k47b_start(_, Open.turned(False{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f0k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47b_plant(), f0k47b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f0k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47b_plant(), f0k47b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f0k47b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k47b_001_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), Canon.fresh(f0k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k47b_001_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f0k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k47b_plant(), f0k47b_001_at0()}, f0k47b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k47b_001_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k47b_001_from0())

def f3k47b_001_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k47b_plant(), f0k47b_001_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f3k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k47b_plant()), f3k47b_start(_, OpenT.turned(False{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f3k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k47b_plant()), f3k47b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f3k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k47b_plant()), f3k47b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f3k47b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k47b_001_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), Canon.fresh(f3k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k47b_001_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f3k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k47b_plant(), f0k47b_001_at0()}, f3k47b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k47b_flat(), f3k47b_001_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k47b_001_from0())

# ---- f0k47a_010: a leak after 237 ticks. e2 at 8, 1 starts with False{}, e7 at 7, 1 starts with True{}, e8 at 2, 1 starts with False{} ----

def f0k47a_010_at0() -> B.State:
  f0k47a_start(Open.turned(False{}), Open.turned(True{}), Open.turned(False{}))

def f0k47a_010_at45() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{3n, 3n, 0n, 11, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k47a_010_at90() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 5n, 0n, 16, 3n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 30n], 10n, True{}, False{}}

def f0k47a_010_at135() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{9n, 8n, 0n, 21, 3n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k47a_010_at180() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 3n, 0n, 8, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 26, 3n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 488552672}, 488552672, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [0n, 0n], 0n, True{}, False{}}

def f0k47a_010_at225() -> B.State:
  B.State{[B.Still{}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 7n, 1n, 13, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{10n, 10n, 0n, 31, 3n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [15n, 15n], 5n, True{}, False{}}

def f0k47a_010_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 12n, B.Live{f0k47a_plant(), f0k47a_010_at225()}))):
  {==}

def f0k47a_010_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47a_plant(), f0k47a_010_at180()}) == B.Live{f0k47a_plant(), f0k47a_010_at225()} : B.Live}:
  {==}

def f0k47a_010_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 12n), B.Live{f0k47a_plant(), f0k47a_010_at180()}))):
  Open.onward(45n, 12n, B.Live{f0k47a_plant(), f0k47a_010_at180()}, B.Live{f0k47a_plant(), f0k47a_010_at225()}, f0k47a_010_stage180(), f0k47a_010_from225())

def f0k47a_010_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47a_plant(), f0k47a_010_at135()}) == B.Live{f0k47a_plant(), f0k47a_010_at180()} : B.Live}:
  {==}

def f0k47a_010_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f0k47a_plant(), f0k47a_010_at135()}))):
  Open.onward(45n, Nat.add(45n, 12n), B.Live{f0k47a_plant(), f0k47a_010_at135()}, B.Live{f0k47a_plant(), f0k47a_010_at180()}, f0k47a_010_stage135(), f0k47a_010_from180())

def f0k47a_010_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47a_plant(), f0k47a_010_at90()}) == B.Live{f0k47a_plant(), f0k47a_010_at135()} : B.Live}:
  {==}

def f0k47a_010_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f0k47a_plant(), f0k47a_010_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f0k47a_plant(), f0k47a_010_at90()}, B.Live{f0k47a_plant(), f0k47a_010_at135()}, f0k47a_010_stage90(), f0k47a_010_from135())

def f0k47a_010_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47a_plant(), f0k47a_010_at45()}) == B.Live{f0k47a_plant(), f0k47a_010_at90()} : B.Live}:
  {==}

def f0k47a_010_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f0k47a_plant(), f0k47a_010_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f0k47a_plant(), f0k47a_010_at45()}, B.Live{f0k47a_plant(), f0k47a_010_at90()}, f0k47a_010_stage45(), f0k47a_010_from90())

def f0k47a_010_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47a_plant(), f0k47a_010_at0()}) == B.Live{f0k47a_plant(), f0k47a_010_at45()} : B.Live}:
  {==}

def f0k47a_010_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k47a_plant(), f0k47a_010_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f0k47a_plant(), f0k47a_010_at0()}, B.Live{f0k47a_plant(), f0k47a_010_at45()}, f0k47a_010_stage0(), f0k47a_010_from45())

def f0k47a_010_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h2: {Open.half(Open.rot(e2)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47a_plant(), f0k47a_010_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e2), False{}, h2) : {Blank.e_Live(Canon.fresh(f0k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47a_plant(), f0k47a_start(_, Open.turned(True{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f0k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47a_plant(), f0k47a_start(Blank.e_Cell(B.flips_of(Open.rot(e2))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f0k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47a_plant(), f0k47a_start(Blank.e_Cell(B.flips_of(Open.rot(e2))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f0k47a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k47a_010_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f0k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k47a_010_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8):
  Sure.open_sure(f0k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k47a_plant(), f0k47a_010_at0()}, f0k47a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k47a_010_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8), f0k47a_010_from0())

def f3k47a_010_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h2: {OpenT.half(Open.rot(e2)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k47a_plant(), f0k47a_010_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e2), False{}, h2) : {BlankN.e_Live(Canon.fresh(f3k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k47a_plant()), f3k47a_start(_, OpenT.turned(True{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f3k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k47a_plant()), f3k47a_start(BlankN.e_Cell(B.flips_of(Open.rot(e2))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f3k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k47a_plant()), f3k47a_start(BlankN.e_Cell(B.flips_of(Open.rot(e2))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f3k47a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k47a_010_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f3k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k47a_010_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8):
  Sure.turned_sure(f3k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k47a_plant(), f0k47a_010_at0()}, f3k47a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k47a_flat(), f3k47a_010_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8), f0k47a_010_from0())

# ---- f0k47b_011: a leak after 246 ticks. e1 at 8, 1 starts with True{}, e4 at 2, 1 starts with False{}, e5 at 7, 1 starts with True{} ----

def f0k47b_011_at0() -> B.State:
  f0k47b_start(Open.turned(True{}), Open.turned(False{}), Open.turned(True{}))

def f0k47b_011_at45() -> B.State:
  B.State{[B.Smelt{3n, 3n, 0n, 16, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k47b_011_at90() -> B.State:
  B.State{[B.Smelt{6n, 5n, 0n, 21, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 413390688}, 413390688, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 30n], 10n, True{}, False{}}

def f0k47b_011_at135() -> B.State:
  B.State{[B.Smelt{9n, 8n, 0n, 26, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 507343168}, 507343168, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k47b_011_at180() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 31, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{10n, 4n, 0n, 14, 0n}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 3n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [0n, 0n], 0n, True{}, False{}}

def f0k47b_011_at225() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 36, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 2n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{10n, 7n, 0n, 19, 2n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Coal{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [15n, 15n], 5n, True{}, False{}}

def f0k47b_011_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 21n, B.Live{f0k47b_plant(), f0k47b_011_at225()}))):
  {==}

def f0k47b_011_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47b_plant(), f0k47b_011_at180()}) == B.Live{f0k47b_plant(), f0k47b_011_at225()} : B.Live}:
  {==}

def f0k47b_011_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 21n), B.Live{f0k47b_plant(), f0k47b_011_at180()}))):
  Open.onward(45n, 21n, B.Live{f0k47b_plant(), f0k47b_011_at180()}, B.Live{f0k47b_plant(), f0k47b_011_at225()}, f0k47b_011_stage180(), f0k47b_011_from225())

def f0k47b_011_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47b_plant(), f0k47b_011_at135()}) == B.Live{f0k47b_plant(), f0k47b_011_at180()} : B.Live}:
  {==}

def f0k47b_011_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 21n)), B.Live{f0k47b_plant(), f0k47b_011_at135()}))):
  Open.onward(45n, Nat.add(45n, 21n), B.Live{f0k47b_plant(), f0k47b_011_at135()}, B.Live{f0k47b_plant(), f0k47b_011_at180()}, f0k47b_011_stage135(), f0k47b_011_from180())

def f0k47b_011_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47b_plant(), f0k47b_011_at90()}) == B.Live{f0k47b_plant(), f0k47b_011_at135()} : B.Live}:
  {==}

def f0k47b_011_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))), B.Live{f0k47b_plant(), f0k47b_011_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 21n)), B.Live{f0k47b_plant(), f0k47b_011_at90()}, B.Live{f0k47b_plant(), f0k47b_011_at135()}, f0k47b_011_stage90(), f0k47b_011_from135())

def f0k47b_011_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47b_plant(), f0k47b_011_at45()}) == B.Live{f0k47b_plant(), f0k47b_011_at90()} : B.Live}:
  {==}

def f0k47b_011_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n)))), B.Live{f0k47b_plant(), f0k47b_011_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))), B.Live{f0k47b_plant(), f0k47b_011_at45()}, B.Live{f0k47b_plant(), f0k47b_011_at90()}, f0k47b_011_stage45(), f0k47b_011_from90())

def f0k47b_011_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47b_plant(), f0k47b_011_at0()}) == B.Live{f0k47b_plant(), f0k47b_011_at45()} : B.Live}:
  {==}

def f0k47b_011_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k47b_plant(), f0k47b_011_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n)))), B.Live{f0k47b_plant(), f0k47b_011_at0()}, B.Live{f0k47b_plant(), f0k47b_011_at45()}, f0k47b_011_stage0(), f0k47b_011_from45())

def f0k47b_011_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47b_plant(), f0k47b_011_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f0k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47b_plant(), f0k47b_start(_, Open.turned(False{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f0k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47b_plant(), f0k47b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47b_plant(), f0k47b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f0k47b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k47b_011_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), Canon.fresh(f0k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k47b_011_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f0k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k47b_plant(), f0k47b_011_at0()}, f0k47b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k47b_011_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k47b_011_from0())

def f3k47b_011_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k47b_plant(), f0k47b_011_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f3k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k47b_plant()), f3k47b_start(_, OpenT.turned(False{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f3k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k47b_plant()), f3k47b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k47b_plant()), f3k47b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f3k47b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k47b_011_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), Canon.fresh(f3k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k47b_011_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f3k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k47b_plant(), f0k47b_011_at0()}, f3k47b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k47b_flat(), f3k47b_011_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k47b_011_from0())

# ---- f0k47a_100: a leak after 237 ticks. e2 at 8, 1 starts with False{}, e7 at 7, 1 starts with False{}, e8 at 2, 1 starts with True{} ----

def f0k47a_100_at0() -> B.State:
  f0k47a_start(Open.turned(False{}), Open.turned(False{}), Open.turned(True{}))

def f0k47a_100_at45() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{3n, 3n, 0n, 11, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k47a_100_at90() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 5n, 0n, 16, 3n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 30n], 10n, True{}, False{}}

def f0k47a_100_at135() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{9n, 8n, 0n, 21, 3n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k47a_100_at180() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 3n, 0n, 8, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 26, 3n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 488552672}, 488552672, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [0n, 0n], 0n, True{}, False{}}

def f0k47a_100_at225() -> B.State:
  B.State{[B.Still{}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 7n, 1n, 13, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{10n, 10n, 0n, 31, 3n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [15n, 15n], 5n, True{}, False{}}

def f0k47a_100_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 12n, B.Live{f0k47a_plant(), f0k47a_100_at225()}))):
  {==}

def f0k47a_100_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47a_plant(), f0k47a_100_at180()}) == B.Live{f0k47a_plant(), f0k47a_100_at225()} : B.Live}:
  {==}

def f0k47a_100_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 12n), B.Live{f0k47a_plant(), f0k47a_100_at180()}))):
  Open.onward(45n, 12n, B.Live{f0k47a_plant(), f0k47a_100_at180()}, B.Live{f0k47a_plant(), f0k47a_100_at225()}, f0k47a_100_stage180(), f0k47a_100_from225())

def f0k47a_100_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47a_plant(), f0k47a_100_at135()}) == B.Live{f0k47a_plant(), f0k47a_100_at180()} : B.Live}:
  {==}

def f0k47a_100_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f0k47a_plant(), f0k47a_100_at135()}))):
  Open.onward(45n, Nat.add(45n, 12n), B.Live{f0k47a_plant(), f0k47a_100_at135()}, B.Live{f0k47a_plant(), f0k47a_100_at180()}, f0k47a_100_stage135(), f0k47a_100_from180())

def f0k47a_100_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47a_plant(), f0k47a_100_at90()}) == B.Live{f0k47a_plant(), f0k47a_100_at135()} : B.Live}:
  {==}

def f0k47a_100_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f0k47a_plant(), f0k47a_100_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f0k47a_plant(), f0k47a_100_at90()}, B.Live{f0k47a_plant(), f0k47a_100_at135()}, f0k47a_100_stage90(), f0k47a_100_from135())

def f0k47a_100_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47a_plant(), f0k47a_100_at45()}) == B.Live{f0k47a_plant(), f0k47a_100_at90()} : B.Live}:
  {==}

def f0k47a_100_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f0k47a_plant(), f0k47a_100_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f0k47a_plant(), f0k47a_100_at45()}, B.Live{f0k47a_plant(), f0k47a_100_at90()}, f0k47a_100_stage45(), f0k47a_100_from90())

def f0k47a_100_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47a_plant(), f0k47a_100_at0()}) == B.Live{f0k47a_plant(), f0k47a_100_at45()} : B.Live}:
  {==}

def f0k47a_100_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k47a_plant(), f0k47a_100_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f0k47a_plant(), f0k47a_100_at0()}, B.Live{f0k47a_plant(), f0k47a_100_at45()}, f0k47a_100_stage0(), f0k47a_100_from45())

def f0k47a_100_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h2: {Open.half(Open.rot(e2)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47a_plant(), f0k47a_100_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e2), False{}, h2) : {Blank.e_Live(Canon.fresh(f0k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47a_plant(), f0k47a_start(_, Open.turned(False{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f0k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47a_plant(), f0k47a_start(Blank.e_Cell(B.flips_of(Open.rot(e2))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f0k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47a_plant(), f0k47a_start(Blank.e_Cell(B.flips_of(Open.rot(e2))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f0k47a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k47a_100_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f0k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k47a_100_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8):
  Sure.open_sure(f0k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k47a_plant(), f0k47a_100_at0()}, f0k47a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k47a_100_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8), f0k47a_100_from0())

def f3k47a_100_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h2: {OpenT.half(Open.rot(e2)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k47a_plant(), f0k47a_100_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e2), False{}, h2) : {BlankN.e_Live(Canon.fresh(f3k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k47a_plant()), f3k47a_start(_, OpenT.turned(False{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f3k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k47a_plant()), f3k47a_start(BlankN.e_Cell(B.flips_of(Open.rot(e2))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f3k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k47a_plant()), f3k47a_start(BlankN.e_Cell(B.flips_of(Open.rot(e2))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f3k47a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k47a_100_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f3k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k47a_100_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8):
  Sure.turned_sure(f3k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k47a_plant(), f0k47a_100_at0()}, f3k47a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k47a_flat(), f3k47a_100_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8), f0k47a_100_from0())

# ---- f0k47b_101: a leak after 246 ticks. e1 at 8, 1 starts with True{}, e4 at 2, 1 starts with True{}, e5 at 7, 1 starts with False{} ----

def f0k47b_101_at0() -> B.State:
  f0k47b_start(Open.turned(True{}), Open.turned(True{}), Open.turned(False{}))

def f0k47b_101_at45() -> B.State:
  B.State{[B.Smelt{3n, 3n, 0n, 16, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k47b_101_at90() -> B.State:
  B.State{[B.Smelt{6n, 5n, 0n, 21, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 413390688}, 413390688, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 30n], 10n, True{}, False{}}

def f0k47b_101_at135() -> B.State:
  B.State{[B.Smelt{9n, 8n, 0n, 26, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 507343168}, 507343168, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k47b_101_at180() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 31, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{10n, 4n, 0n, 14, 0n}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 3n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [0n, 0n], 0n, True{}, False{}}

def f0k47b_101_at225() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 36, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 2n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{10n, 7n, 0n, 19, 2n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Coal{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [15n, 15n], 5n, True{}, False{}}

def f0k47b_101_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 21n, B.Live{f0k47b_plant(), f0k47b_101_at225()}))):
  {==}

def f0k47b_101_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47b_plant(), f0k47b_101_at180()}) == B.Live{f0k47b_plant(), f0k47b_101_at225()} : B.Live}:
  {==}

def f0k47b_101_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 21n), B.Live{f0k47b_plant(), f0k47b_101_at180()}))):
  Open.onward(45n, 21n, B.Live{f0k47b_plant(), f0k47b_101_at180()}, B.Live{f0k47b_plant(), f0k47b_101_at225()}, f0k47b_101_stage180(), f0k47b_101_from225())

def f0k47b_101_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47b_plant(), f0k47b_101_at135()}) == B.Live{f0k47b_plant(), f0k47b_101_at180()} : B.Live}:
  {==}

def f0k47b_101_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 21n)), B.Live{f0k47b_plant(), f0k47b_101_at135()}))):
  Open.onward(45n, Nat.add(45n, 21n), B.Live{f0k47b_plant(), f0k47b_101_at135()}, B.Live{f0k47b_plant(), f0k47b_101_at180()}, f0k47b_101_stage135(), f0k47b_101_from180())

def f0k47b_101_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47b_plant(), f0k47b_101_at90()}) == B.Live{f0k47b_plant(), f0k47b_101_at135()} : B.Live}:
  {==}

def f0k47b_101_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))), B.Live{f0k47b_plant(), f0k47b_101_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 21n)), B.Live{f0k47b_plant(), f0k47b_101_at90()}, B.Live{f0k47b_plant(), f0k47b_101_at135()}, f0k47b_101_stage90(), f0k47b_101_from135())

def f0k47b_101_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47b_plant(), f0k47b_101_at45()}) == B.Live{f0k47b_plant(), f0k47b_101_at90()} : B.Live}:
  {==}

def f0k47b_101_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n)))), B.Live{f0k47b_plant(), f0k47b_101_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))), B.Live{f0k47b_plant(), f0k47b_101_at45()}, B.Live{f0k47b_plant(), f0k47b_101_at90()}, f0k47b_101_stage45(), f0k47b_101_from90())

def f0k47b_101_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47b_plant(), f0k47b_101_at0()}) == B.Live{f0k47b_plant(), f0k47b_101_at45()} : B.Live}:
  {==}

def f0k47b_101_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k47b_plant(), f0k47b_101_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n)))), B.Live{f0k47b_plant(), f0k47b_101_at0()}, B.Live{f0k47b_plant(), f0k47b_101_at45()}, f0k47b_101_stage0(), f0k47b_101_from45())

def f0k47b_101_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47b_plant(), f0k47b_101_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f0k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47b_plant(), f0k47b_start(_, Open.turned(True{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f0k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47b_plant(), f0k47b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f0k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47b_plant(), f0k47b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f0k47b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k47b_101_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), Canon.fresh(f0k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k47b_101_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f0k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k47b_plant(), f0k47b_101_at0()}, f0k47b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k47b_101_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k47b_101_from0())

def f3k47b_101_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k47b_plant(), f0k47b_101_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f3k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k47b_plant()), f3k47b_start(_, OpenT.turned(True{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f3k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k47b_plant()), f3k47b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f3k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k47b_plant()), f3k47b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f3k47b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k47b_101_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), Canon.fresh(f3k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k47b_101_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f3k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k47b_plant(), f0k47b_101_at0()}, f3k47b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k47b_flat(), f3k47b_101_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k47b_101_from0())

# ---- f0k47a_110: a leak after 237 ticks. e2 at 8, 1 starts with False{}, e7 at 7, 1 starts with True{}, e8 at 2, 1 starts with True{} ----

def f0k47a_110_at0() -> B.State:
  f0k47a_start(Open.turned(False{}), Open.turned(True{}), Open.turned(True{}))

def f0k47a_110_at45() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{3n, 3n, 0n, 11, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k47a_110_at90() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 5n, 0n, 16, 3n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 30n], 10n, True{}, False{}}

def f0k47a_110_at135() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{9n, 8n, 0n, 21, 3n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k47a_110_at180() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 3n, 0n, 8, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 26, 3n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 488552672}, 488552672, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [0n, 0n], 0n, True{}, False{}}

def f0k47a_110_at225() -> B.State:
  B.State{[B.Still{}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 7n, 1n, 13, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{10n, 10n, 0n, 31, 3n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 319438208, M.Coal{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 3n, 4n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [15n, 15n], 5n, True{}, False{}}

def f0k47a_110_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 12n, B.Live{f0k47a_plant(), f0k47a_110_at225()}))):
  {==}

def f0k47a_110_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47a_plant(), f0k47a_110_at180()}) == B.Live{f0k47a_plant(), f0k47a_110_at225()} : B.Live}:
  {==}

def f0k47a_110_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 12n), B.Live{f0k47a_plant(), f0k47a_110_at180()}))):
  Open.onward(45n, 12n, B.Live{f0k47a_plant(), f0k47a_110_at180()}, B.Live{f0k47a_plant(), f0k47a_110_at225()}, f0k47a_110_stage180(), f0k47a_110_from225())

def f0k47a_110_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47a_plant(), f0k47a_110_at135()}) == B.Live{f0k47a_plant(), f0k47a_110_at180()} : B.Live}:
  {==}

def f0k47a_110_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f0k47a_plant(), f0k47a_110_at135()}))):
  Open.onward(45n, Nat.add(45n, 12n), B.Live{f0k47a_plant(), f0k47a_110_at135()}, B.Live{f0k47a_plant(), f0k47a_110_at180()}, f0k47a_110_stage135(), f0k47a_110_from180())

def f0k47a_110_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47a_plant(), f0k47a_110_at90()}) == B.Live{f0k47a_plant(), f0k47a_110_at135()} : B.Live}:
  {==}

def f0k47a_110_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f0k47a_plant(), f0k47a_110_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 12n)), B.Live{f0k47a_plant(), f0k47a_110_at90()}, B.Live{f0k47a_plant(), f0k47a_110_at135()}, f0k47a_110_stage90(), f0k47a_110_from135())

def f0k47a_110_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47a_plant(), f0k47a_110_at45()}) == B.Live{f0k47a_plant(), f0k47a_110_at90()} : B.Live}:
  {==}

def f0k47a_110_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f0k47a_plant(), f0k47a_110_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))), B.Live{f0k47a_plant(), f0k47a_110_at45()}, B.Live{f0k47a_plant(), f0k47a_110_at90()}, f0k47a_110_stage45(), f0k47a_110_from90())

def f0k47a_110_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47a_plant(), f0k47a_110_at0()}) == B.Live{f0k47a_plant(), f0k47a_110_at45()} : B.Live}:
  {==}

def f0k47a_110_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k47a_plant(), f0k47a_110_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n)))), B.Live{f0k47a_plant(), f0k47a_110_at0()}, B.Live{f0k47a_plant(), f0k47a_110_at45()}, f0k47a_110_stage0(), f0k47a_110_from45())

def f0k47a_110_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h2: {Open.half(Open.rot(e2)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47a_plant(), f0k47a_110_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e2), False{}, h2) : {Blank.e_Live(Canon.fresh(f0k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47a_plant(), f0k47a_start(_, Open.turned(True{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f0k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47a_plant(), f0k47a_start(Blank.e_Cell(B.flips_of(Open.rot(e2))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f0k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47a_plant(), f0k47a_start(Blank.e_Cell(B.flips_of(Open.rot(e2))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f0k47a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k47a_110_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f0k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k47a_110_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8):
  Sure.open_sure(f0k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k47a_plant(), f0k47a_110_at0()}, f0k47a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k47a_110_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8), f0k47a_110_from0())

def f3k47a_110_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h2: {OpenT.half(Open.rot(e2)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k47a_plant(), f0k47a_110_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e2), False{}, h2) : {BlankN.e_Live(Canon.fresh(f3k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k47a_plant()), f3k47a_start(_, OpenT.turned(True{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f3k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k47a_plant()), f3k47a_start(BlankN.e_Cell(B.flips_of(Open.rot(e2))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f3k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k47a_plant()), f3k47a_start(BlankN.e_Cell(B.flips_of(Open.rot(e2))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f3k47a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k47a_110_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), Canon.fresh(f3k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k47a_110_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8):
  Sure.turned_sure(f3k47a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 12n))))), B.Live{f0k47a_plant(), f0k47a_110_at0()}, f3k47a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k47a_flat(), f3k47a_110_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h2, h7, h8), f0k47a_110_from0())

# ---- f0k47b_111: a leak after 246 ticks. e1 at 8, 1 starts with True{}, e4 at 2, 1 starts with True{}, e5 at 7, 1 starts with True{} ----

def f0k47b_111_at0() -> B.State:
  f0k47b_start(Open.turned(True{}), Open.turned(True{}), Open.turned(True{}))

def f0k47b_111_at45() -> B.State:
  B.State{[B.Smelt{3n, 3n, 0n, 16, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k47b_111_at90() -> B.State:
  B.State{[B.Smelt{6n, 5n, 0n, 21, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 413390688}, 413390688, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 30n], 10n, True{}, False{}}

def f0k47b_111_at135() -> B.State:
  B.State{[B.Smelt{9n, 8n, 0n, 26, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 507343168}, 507343168, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k47b_111_at180() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 31, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{10n, 4n, 0n, 14, 0n}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 3n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [0n, 0n], 0n, True{}, False{}}

def f0k47b_111_at225() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 36, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 2n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{10n, 7n, 0n, 19, 2n}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Coal{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 2n, 3n, 6n, 7n, 9n, 10n, 11n, 17n, 16n, 12n], [15n, 15n], 5n, True{}, False{}}

def f0k47b_111_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 21n, B.Live{f0k47b_plant(), f0k47b_111_at225()}))):
  {==}

def f0k47b_111_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47b_plant(), f0k47b_111_at180()}) == B.Live{f0k47b_plant(), f0k47b_111_at225()} : B.Live}:
  {==}

def f0k47b_111_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 21n), B.Live{f0k47b_plant(), f0k47b_111_at180()}))):
  Open.onward(45n, 21n, B.Live{f0k47b_plant(), f0k47b_111_at180()}, B.Live{f0k47b_plant(), f0k47b_111_at225()}, f0k47b_111_stage180(), f0k47b_111_from225())

def f0k47b_111_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47b_plant(), f0k47b_111_at135()}) == B.Live{f0k47b_plant(), f0k47b_111_at180()} : B.Live}:
  {==}

def f0k47b_111_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 21n)), B.Live{f0k47b_plant(), f0k47b_111_at135()}))):
  Open.onward(45n, Nat.add(45n, 21n), B.Live{f0k47b_plant(), f0k47b_111_at135()}, B.Live{f0k47b_plant(), f0k47b_111_at180()}, f0k47b_111_stage135(), f0k47b_111_from180())

def f0k47b_111_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47b_plant(), f0k47b_111_at90()}) == B.Live{f0k47b_plant(), f0k47b_111_at135()} : B.Live}:
  {==}

def f0k47b_111_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))), B.Live{f0k47b_plant(), f0k47b_111_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 21n)), B.Live{f0k47b_plant(), f0k47b_111_at90()}, B.Live{f0k47b_plant(), f0k47b_111_at135()}, f0k47b_111_stage90(), f0k47b_111_from135())

def f0k47b_111_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47b_plant(), f0k47b_111_at45()}) == B.Live{f0k47b_plant(), f0k47b_111_at90()} : B.Live}:
  {==}

def f0k47b_111_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n)))), B.Live{f0k47b_plant(), f0k47b_111_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))), B.Live{f0k47b_plant(), f0k47b_111_at45()}, B.Live{f0k47b_plant(), f0k47b_111_at90()}, f0k47b_111_stage45(), f0k47b_111_from90())

def f0k47b_111_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k47b_plant(), f0k47b_111_at0()}) == B.Live{f0k47b_plant(), f0k47b_111_at45()} : B.Live}:
  {==}

def f0k47b_111_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k47b_plant(), f0k47b_111_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n)))), B.Live{f0k47b_plant(), f0k47b_111_at0()}, B.Live{f0k47b_plant(), f0k47b_111_at45()}, f0k47b_111_stage0(), f0k47b_111_from45())

def f0k47b_111_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47b_plant(), f0k47b_111_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f0k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47b_plant(), f0k47b_start(_, Open.turned(True{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f0k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47b_plant(), f0k47b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k47b_plant(), f0k47b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f0k47b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k47b_111_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), Canon.fresh(f0k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k47b_111_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.open_sure(f0k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k47b_plant(), f0k47b_111_at0()}, f0k47b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k47b_111_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k47b_111_from0())

def f3k47b_111_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k47b_plant(), f0k47b_111_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f3k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k47b_plant()), f3k47b_start(_, OpenT.turned(True{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f3k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k47b_plant()), f3k47b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k47b_plant()), f3k47b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))), _)} : B.Live}
  f3k47b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k47b_111_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), Canon.fresh(f3k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k47b_111_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5):
  Sure.turned_sure(f3k47b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k47b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k47b_plant(), f0k47b_111_at0()}, f3k47b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k47b_flat(), f3k47b_111_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4, h5), f0k47b_111_from0())

# ==== f0k48a: F0 K48 24 B GateUnder-End-Hub-Inert-Hub-Link ====

def f0k48a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, True{}, True{}, True{}, B.bool_at(o, 4n), True{}, B.bool_at(o, 6n), B.bool_at(o, 7n), B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k48a_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{1n, Game.East{}}, B.Way{6n, Game.East{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{0n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{6n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{4n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{6n, Game.West{}}]}, B.Hub{[B.Way{2n, Game.West{}}, B.Way{7n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{10n, Game.South{}}]}, B.Span{True{}, True{}, Some{B.Way{1n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{7n, Game.West{}}, B.Way{8n, Game.South{}}, B.Way{9n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{1n}, Some{0n}, Some{12n}}}, B.Fixed{}, B.Hub{[B.Way{4n, Game.West{}}, B.Way{5n, Game.North{}}, B.Way{9n, Game.East{}}, B.Way{11n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Track{43003360, False{}, Game.North{}, Some{4n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{8n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f0k48a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 0n, e0), Open.phase(2n, 1n, None{}, e1), Open.tile(B.Smelter{}, 5n, 0n, e2), Open.tile(B.Smelter{}, 3n, 0n, e3), Open.tile(B.Router{}, 7n, 0n, e4), Open.phase(8n, 1n, Some{Game.Link{2n, 1n}}, e5), Open.tile(B.Underflow{}, 2n, 0n, e6), Open.tile(B.Node{}, 7n, 1n, e7), Open.tile(B.Router{}, 8n, 0n, e8), Open.tile(B.Smelter{}, 9n, 0n, e9)]}, [P.Inlet{7n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{7n, 1n}]}

def f0k48a_start(+c6: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c6, B.Still{}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k48a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k48a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k48a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k48a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k48a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k48a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k48a_plant(), f0k48a_start(Blank.e_Cell(B.flips_of(Open.rot(e6))))} : B.Live}:
  {==}

def f3k48a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 9n, e0), Open.phase(1n, 8n, None{}, e1), Open.tile(B.Smelter{}, 0n, 4n, e2), Open.tile(B.Smelter{}, 0n, 6n, e3), Open.tile(B.Router{}, 0n, 3n, e4), Open.phase(1n, 2n, Some{Game.Link{1n, 8n}}, e5), Open.tile(B.Underflow{}, 0n, 8n, e6), Open.tile(B.Node{}, 1n, 3n, e7), Open.tile(B.Router{}, 0n, 2n, e8), Open.tile(B.Smelter{}, 0n, 0n, e9)]}, [P.Inlet{0n, 3n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}], [Game.Link{1n, 3n}]}

def f3k48a_start(+c6: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c6, B.Still{}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k48a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k48a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k48a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k48a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k48a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k48a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k48a_plant()), f3k48a_start(BlankN.e_Cell(B.flips_of(Open.rot(e6))))} : B.Live}:
  {==}

def f0k48a_flat() -> M.Yes(Turn.flat_plant(f0k48a_plant())):
  {==}

# ---- f0k48a_0: a leak after 338 ticks. e6 at 2, 0 starts with False{} ----

def f0k48a_0_at0() -> B.State:
  f0k48a_start(Open.turned(False{}))

def f0k48a_0_at45() -> B.State:
  B.State{[B.Smelt{0n, 1n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{5n, 2n, 0n, 1, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 0n, 1n, 1n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Held{None{}, 0n, False{}, 0n, 2n, 0n, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 75n], 5n, True{}, False{}}

def f0k48a_0_at90() -> B.State:
  B.State{[B.Smelt{1n, 3n, 0n, 6, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 1n, 1n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 6n, 1n, 1n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Still{}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 3n, 2n, 0n}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f0k48a_0_at135() -> B.State:
  B.State{[B.Smelt{2n, 4n, 0n, 11, 2n}, B.Stock{1n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 1n, 1n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 3n, 0n}, B.Stock{0n, 1n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 0n}, B.Smelt{2n, 7n, 0n, 4, 1n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 15n, 12n], [165n, 45n], 15n, True{}, False{}}

def f0k48a_0_at180() -> B.State:
  B.State{[B.Smelt{4n, 5n, 0n, 16, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{10n, 1n, 1n, 0, 0n}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 6n, 1n, 3n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Still{}, B.Held{None{}, 0n, False{}, 0n, 2n, 3n, 2n}, B.Smelt{4n, 9n, 0n, 9, 2n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Silicon{}, 319438208, M.Silicon{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 15n, 12n], [284n, 0n], 0n, True{}, False{}}

def f0k48a_0_at225() -> B.State:
  B.State{[B.Smelt{6n, 7n, 0n, 21, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 1n, 1n, 0, 0n}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 3n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 2n, 3n, 2n}, B.Smelt{6n, 9n, 0n, 14, 1n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 413390688, M.Silicon{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 15n, 12n], [251n, 15n], 5n, True{}, False{}}

def f0k48a_0_at270() -> B.State:
  B.State{[B.Smelt{8n, 8n, 0n, 26, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 1n, 1n, 0, 0n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 8n, 1n, 3n, 0n}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 2n}, B.Smelt{7n, 10n, 0n, 19, 2n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Silicon{}, 281857216}, 281857216, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 15n, 12n], [300n, 30n], 10n, True{}, False{}}

def f0k48a_0_at315() -> B.State:
  B.State{[B.Smelt{9n, 10n, 0n, 31, 2n}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 1n, 1n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 3n, 0n}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Still{}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 2n}, B.Smelt{9n, 10n, 0n, 24, 1n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Sand{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 15n, 12n], [251n, 45n], 15n, True{}, False{}}

def f0k48a_0_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 23n, B.Live{f0k48a_plant(), f0k48a_0_at315()}))):
  {==}

def f0k48a_0_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k48a_plant(), f0k48a_0_at270()}) == B.Live{f0k48a_plant(), f0k48a_0_at315()} : B.Live}:
  {==}

def f0k48a_0_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 23n), B.Live{f0k48a_plant(), f0k48a_0_at270()}))):
  Open.onward(45n, 23n, B.Live{f0k48a_plant(), f0k48a_0_at270()}, B.Live{f0k48a_plant(), f0k48a_0_at315()}, f0k48a_0_stage270(), f0k48a_0_from315())

def f0k48a_0_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k48a_plant(), f0k48a_0_at225()}) == B.Live{f0k48a_plant(), f0k48a_0_at270()} : B.Live}:
  {==}

def f0k48a_0_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 23n)), B.Live{f0k48a_plant(), f0k48a_0_at225()}))):
  Open.onward(45n, Nat.add(45n, 23n), B.Live{f0k48a_plant(), f0k48a_0_at225()}, B.Live{f0k48a_plant(), f0k48a_0_at270()}, f0k48a_0_stage225(), f0k48a_0_from270())

def f0k48a_0_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k48a_plant(), f0k48a_0_at180()}) == B.Live{f0k48a_plant(), f0k48a_0_at225()} : B.Live}:
  {==}

def f0k48a_0_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 23n))), B.Live{f0k48a_plant(), f0k48a_0_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 23n)), B.Live{f0k48a_plant(), f0k48a_0_at180()}, B.Live{f0k48a_plant(), f0k48a_0_at225()}, f0k48a_0_stage180(), f0k48a_0_from225())

def f0k48a_0_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k48a_plant(), f0k48a_0_at135()}) == B.Live{f0k48a_plant(), f0k48a_0_at180()} : B.Live}:
  {==}

def f0k48a_0_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 23n)))), B.Live{f0k48a_plant(), f0k48a_0_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 23n))), B.Live{f0k48a_plant(), f0k48a_0_at135()}, B.Live{f0k48a_plant(), f0k48a_0_at180()}, f0k48a_0_stage135(), f0k48a_0_from180())

def f0k48a_0_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k48a_plant(), f0k48a_0_at90()}) == B.Live{f0k48a_plant(), f0k48a_0_at135()} : B.Live}:
  {==}

def f0k48a_0_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 23n))))), B.Live{f0k48a_plant(), f0k48a_0_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 23n)))), B.Live{f0k48a_plant(), f0k48a_0_at90()}, B.Live{f0k48a_plant(), f0k48a_0_at135()}, f0k48a_0_stage90(), f0k48a_0_from135())

def f0k48a_0_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k48a_plant(), f0k48a_0_at45()}) == B.Live{f0k48a_plant(), f0k48a_0_at90()} : B.Live}:
  {==}

def f0k48a_0_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 23n)))))), B.Live{f0k48a_plant(), f0k48a_0_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 23n))))), B.Live{f0k48a_plant(), f0k48a_0_at45()}, B.Live{f0k48a_plant(), f0k48a_0_at90()}, f0k48a_0_stage45(), f0k48a_0_from90())

def f0k48a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k48a_plant(), f0k48a_0_at0()}) == B.Live{f0k48a_plant(), f0k48a_0_at45()} : B.Live}:
  {==}

def f0k48a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 23n))))))), B.Live{f0k48a_plant(), f0k48a_0_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 23n)))))), B.Live{f0k48a_plant(), f0k48a_0_at0()}, B.Live{f0k48a_plant(), f0k48a_0_at45()}, f0k48a_0_stage0(), f0k48a_0_from45())

def f0k48a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h6: {Open.half(Open.rot(e6)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k48a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k48a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k48a_plant(), f0k48a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e6), False{}, h6) : {Blank.e_Live(Canon.fresh(f0k48a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k48a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k48a_plant(), f0k48a_start(_)} : B.Live}
  f0k48a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k48a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h6: {Open.half(Open.rot(e6)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 23n))))))), Canon.fresh(f0k48a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k48a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k48a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h6):
  Sure.open_sure(f0k48a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k48a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 23n))))))), B.Live{f0k48a_plant(), f0k48a_0_at0()}, f0k48a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k48a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h6), f0k48a_0_from0())

def f3k48a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h6: {OpenT.half(Open.rot(e6)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k48a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k48a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k48a_plant(), f0k48a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e6), False{}, h6) : {BlankN.e_Live(Canon.fresh(f3k48a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k48a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k48a_plant()), f3k48a_start(_)} : B.Live}
  f3k48a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k48a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h6: {OpenT.half(Open.rot(e6)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 23n))))))), Canon.fresh(f3k48a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k48a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k48a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h6):
  Sure.turned_sure(f3k48a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k48a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 23n))))))), B.Live{f0k48a_plant(), f0k48a_0_at0()}, f3k48a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k48a_flat(), f3k48a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h6), f0k48a_0_from0())

# ==== f0k48b: F0 K48 24 B GateUnder-End-Hub-Inert-Hub-Link ====

def f0k48b_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, True{}, B.bool_at(o, 2n), True{}, B.bool_at(o, 4n), True{}, B.bool_at(o, 6n), B.bool_at(o, 7n), True{}, True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k48b_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{2n, Game.East{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{3n, Game.West{}}, B.Way{6n, Game.South{}}, B.Way{9n, Game.East{}}]}, B.Hub{[B.Way{0n, Game.West{}}, B.Way{4n, Game.East{}}, B.Way{7n, Game.North{}}, B.Way{10n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.East{}}, B.Way{6n, Game.East{}}]}, B.Hub{[B.Way{2n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.North{}}, B.Way{11n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{9n}, Some{1n}, Some{3n}, Some{12n}}}, B.Fixed{}, B.Span{True{}, True{}, Some{B.Way{1n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{4n, Game.South{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{1n, Game.West{}}, B.Way{6n, Game.West{}}]}, B.Track{43003360, False{}, Game.North{}, Some{2n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{4n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f0k48b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 5n, 0n, e0), Open.phase(2n, 1n, None{}, e1), Open.tile(B.Router{}, 7n, 0n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.tile(B.Router{}, 8n, 0n, e4), Open.tile(B.Smelter{}, 9n, 0n, e5), Open.tile(B.Underflow{}, 2n, 0n, e6), Open.tile(B.Node{}, 7n, 1n, e7), Open.phase(8n, 1n, Some{Game.Link{2n, 1n}}, e8), Open.tile(B.Smelter{}, 3n, 0n, e9)]}, [P.Inlet{7n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{7n, 1n}]}

def f0k48b_start(+c6: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c6, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k48b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k48b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k48b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k48b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k48b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k48b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k48b_plant(), f0k48b_start(Blank.e_Cell(B.flips_of(Open.rot(e6))))} : B.Live}:
  {==}

def f3k48b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 4n, e0), Open.phase(1n, 8n, None{}, e1), Open.tile(B.Router{}, 0n, 3n, e2), Open.tile(B.Smelter{}, 0n, 9n, e3), Open.tile(B.Router{}, 0n, 2n, e4), Open.tile(B.Smelter{}, 0n, 0n, e5), Open.tile(B.Underflow{}, 0n, 8n, e6), Open.tile(B.Node{}, 1n, 3n, e7), Open.phase(1n, 2n, Some{Game.Link{1n, 8n}}, e8), Open.tile(B.Smelter{}, 0n, 6n, e9)]}, [P.Inlet{0n, 3n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}], [Game.Link{1n, 3n}]}

def f3k48b_start(+c6: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c6, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k48b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k48b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k48b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k48b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k48b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k48b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k48b_plant()), f3k48b_start(BlankN.e_Cell(B.flips_of(Open.rot(e6))))} : B.Live}:
  {==}

def f0k48b_flat() -> M.Yes(Turn.flat_plant(f0k48b_plant())):
  {==}

# ---- f0k48b_1: a leak after 348 ticks. e6 at 2, 0 starts with True{} ----

def f0k48b_1_at0() -> B.State:
  f0k48b_start(Open.turned(True{}))

def f0k48b_1_at45() -> B.State:
  B.State{[B.Smelt{5n, 2n, 0n, 1, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 0n, 1n, 1n, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 2n, 0n, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 75n], 5n, True{}, False{}}

def f0k48b_1_at90() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 6n, 1n, 1n, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 3n, 2n, 0n}, B.Smelt{1n, 5n, 0n, 10, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f0k48b_1_at135() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 2n, 0n}, B.Smelt{2n, 4n, 0n, 2, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 3n}, B.Smelt{3n, 8n, 0n, 15, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 263066736, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 15n, 12n], [165n, 45n], 15n, True{}, False{}}

def f0k48b_1_at180() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 1n, 2n, 0n}, B.Smelt{3n, 6n, 0n, 7, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 3n, 3n}, B.Smelt{4n, 10n, 0n, 20, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{1n, 3n, 0n, 23, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Silicon{}, 357019200, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 15n, 12n], [295n, 0n], 0n, True{}, False{}}

def f0k48b_1_at225() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 2n, 0n}, B.Smelt{5n, 8n, 0n, 12, 2n}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 3n, 3n, 3n}, B.Smelt{6n, 10n, 0n, 25, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{0n, 3n, 0n, 0, 3n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 319438208, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 15n, 12n], [251n, 15n], 5n, True{}, False{}}

def f0k48b_1_at270() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 8n, 1n, 2n, 0n}, B.Smelt{6n, 9n, 0n, 17, 2n}, B.Held{None{}, 0n, False{}, 0n, 3n, 2n, 3n}, B.Smelt{8n, 10n, 0n, 30, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Still{}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 6n, 0n, 0, 3n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 15n, 12n], [300n, 30n], 10n, True{}, False{}}

def f0k48b_1_at315() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 2n, 0n}, B.Smelt{8n, 10n, 0n, 22, 2n}, B.Held{None{}, 0n, False{}, 0n, 3n, 2n, 3n}, B.Smelt{10n, 10n, 0n, 35, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 9n, 0n, 0, 3n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 15n, 12n], [251n, 45n], 15n, True{}, False{}}

def f0k48b_1_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 33n, B.Live{f0k48b_plant(), f0k48b_1_at315()}))):
  {==}

def f0k48b_1_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k48b_plant(), f0k48b_1_at270()}) == B.Live{f0k48b_plant(), f0k48b_1_at315()} : B.Live}:
  {==}

def f0k48b_1_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 33n), B.Live{f0k48b_plant(), f0k48b_1_at270()}))):
  Open.onward(45n, 33n, B.Live{f0k48b_plant(), f0k48b_1_at270()}, B.Live{f0k48b_plant(), f0k48b_1_at315()}, f0k48b_1_stage270(), f0k48b_1_from315())

def f0k48b_1_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k48b_plant(), f0k48b_1_at225()}) == B.Live{f0k48b_plant(), f0k48b_1_at270()} : B.Live}:
  {==}

def f0k48b_1_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 33n)), B.Live{f0k48b_plant(), f0k48b_1_at225()}))):
  Open.onward(45n, Nat.add(45n, 33n), B.Live{f0k48b_plant(), f0k48b_1_at225()}, B.Live{f0k48b_plant(), f0k48b_1_at270()}, f0k48b_1_stage225(), f0k48b_1_from270())

def f0k48b_1_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k48b_plant(), f0k48b_1_at180()}) == B.Live{f0k48b_plant(), f0k48b_1_at225()} : B.Live}:
  {==}

def f0k48b_1_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))), B.Live{f0k48b_plant(), f0k48b_1_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 33n)), B.Live{f0k48b_plant(), f0k48b_1_at180()}, B.Live{f0k48b_plant(), f0k48b_1_at225()}, f0k48b_1_stage180(), f0k48b_1_from225())

def f0k48b_1_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k48b_plant(), f0k48b_1_at135()}) == B.Live{f0k48b_plant(), f0k48b_1_at180()} : B.Live}:
  {==}

def f0k48b_1_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n)))), B.Live{f0k48b_plant(), f0k48b_1_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))), B.Live{f0k48b_plant(), f0k48b_1_at135()}, B.Live{f0k48b_plant(), f0k48b_1_at180()}, f0k48b_1_stage135(), f0k48b_1_from180())

def f0k48b_1_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k48b_plant(), f0k48b_1_at90()}) == B.Live{f0k48b_plant(), f0k48b_1_at135()} : B.Live}:
  {==}

def f0k48b_1_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))))), B.Live{f0k48b_plant(), f0k48b_1_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n)))), B.Live{f0k48b_plant(), f0k48b_1_at90()}, B.Live{f0k48b_plant(), f0k48b_1_at135()}, f0k48b_1_stage90(), f0k48b_1_from135())

def f0k48b_1_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k48b_plant(), f0k48b_1_at45()}) == B.Live{f0k48b_plant(), f0k48b_1_at90()} : B.Live}:
  {==}

def f0k48b_1_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n)))))), B.Live{f0k48b_plant(), f0k48b_1_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))))), B.Live{f0k48b_plant(), f0k48b_1_at45()}, B.Live{f0k48b_plant(), f0k48b_1_at90()}, f0k48b_1_stage45(), f0k48b_1_from90())

def f0k48b_1_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k48b_plant(), f0k48b_1_at0()}) == B.Live{f0k48b_plant(), f0k48b_1_at45()} : B.Live}:
  {==}

def f0k48b_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))))))), B.Live{f0k48b_plant(), f0k48b_1_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n)))))), B.Live{f0k48b_plant(), f0k48b_1_at0()}, B.Live{f0k48b_plant(), f0k48b_1_at45()}, f0k48b_1_stage0(), f0k48b_1_from45())

def f0k48b_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h6: {Open.half(Open.rot(e6)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k48b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k48b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k48b_plant(), f0k48b_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e6), True{}, h6) : {Blank.e_Live(Canon.fresh(f0k48b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k48b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k48b_plant(), f0k48b_start(_)} : B.Live}
  f0k48b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k48b_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h6: {Open.half(Open.rot(e6)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))))))), Canon.fresh(f0k48b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k48b_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k48b_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h6):
  Sure.open_sure(f0k48b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k48b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))))))), B.Live{f0k48b_plant(), f0k48b_1_at0()}, f0k48b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k48b_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h6), f0k48b_1_from0())

def f3k48b_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h6: {OpenT.half(Open.rot(e6)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k48b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k48b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k48b_plant(), f0k48b_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e6), True{}, h6) : {BlankN.e_Live(Canon.fresh(f3k48b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k48b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k48b_plant()), f3k48b_start(_)} : B.Live}
  f3k48b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k48b_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h6: {OpenT.half(Open.rot(e6)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))))))), Canon.fresh(f3k48b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k48b_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k48b_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h6):
  Sure.turned_sure(f3k48b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k48b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))))))), B.Live{f0k48b_plant(), f0k48b_1_at0()}, f3k48b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k48b_flat(), f3k48b_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h6), f0k48b_1_from0())

# ==== f0k49a: F0 K49 25 B GateUnder-End-Hub-Inert-Hub-Link ====

def f0k49a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, True{}, True{}, True{}, B.bool_at(o, 4n), True{}, B.bool_at(o, 6n), B.bool_at(o, 7n), B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f0k49a_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{1n, Game.East{}}, B.Way{6n, Game.East{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{0n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{6n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{4n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{6n, Game.West{}}]}, B.Hub{[B.Way{2n, Game.West{}}, B.Way{7n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{10n, Game.South{}}]}, B.Span{True{}, True{}, Some{B.Way{1n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{7n, Game.West{}}, B.Way{8n, Game.South{}}, B.Way{9n, Game.East{}}, B.Way{13n, Game.North{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{1n}, Some{0n}, Some{12n}}}, B.Fixed{}, B.Hub{[B.Way{4n, Game.West{}}, B.Way{5n, Game.North{}}, B.Way{9n, Game.East{}}, B.Way{11n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Track{43003360, False{}, Game.North{}, Some{4n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{8n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 15n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f0k49a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 0n, e0), Open.phase(2n, 1n, None{}, e1), Open.tile(B.Smelter{}, 5n, 0n, e2), Open.tile(B.Smelter{}, 3n, 0n, e3), Open.tile(B.Router{}, 7n, 0n, e4), Open.phase(8n, 1n, Some{Game.Link{2n, 1n}}, e5), Open.tile(B.Underflow{}, 2n, 0n, e6), Open.tile(B.Node{}, 7n, 1n, e7), Open.tile(B.Router{}, 8n, 0n, e8), Open.tile(B.Smelter{}, 9n, 0n, e9)]}, [P.Inlet{7n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{8n, 1n, Game.North{}}], [Game.Link{7n, 1n}]}

def f0k49a_start(+c6: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c6, B.Still{}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f0k49a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k49a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k49a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k49a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k49a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k49a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k49a_plant(), f0k49a_start(Blank.e_Cell(B.flips_of(Open.rot(e6))))} : B.Live}:
  {==}

def f3k49a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 9n, e0), Open.phase(1n, 8n, None{}, e1), Open.tile(B.Smelter{}, 0n, 4n, e2), Open.tile(B.Smelter{}, 0n, 6n, e3), Open.tile(B.Router{}, 0n, 3n, e4), Open.phase(1n, 2n, Some{Game.Link{1n, 8n}}, e5), Open.tile(B.Underflow{}, 0n, 8n, e6), Open.tile(B.Node{}, 1n, 3n, e7), Open.tile(B.Router{}, 0n, 2n, e8), Open.tile(B.Smelter{}, 0n, 0n, e9)]}, [P.Inlet{0n, 3n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}, P.Outlet{1n, 2n, Game.East{}}], [Game.Link{1n, 3n}]}

def f3k49a_start(+c6: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c6, B.Still{}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f3k49a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k49a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k49a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k49a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k49a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k49a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k49a_plant()), f3k49a_start(BlankN.e_Cell(B.flips_of(Open.rot(e6))))} : B.Live}:
  {==}

def f0k49a_flat() -> M.Yes(Turn.flat_plant(f0k49a_plant())):
  {==}

# ---- f0k49a_0: a leak after 338 ticks. e6 at 2, 0 starts with False{} ----

def f0k49a_0_at0() -> B.State:
  f0k49a_start(Open.turned(False{}))

def f0k49a_0_at45() -> B.State:
  B.State{[B.Smelt{0n, 1n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{5n, 2n, 0n, 1, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 0n, 1n, 1n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Held{None{}, 0n, False{}, 0n, 2n, 0n, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 75n], 5n, True{}, False{}}

def f0k49a_0_at90() -> B.State:
  B.State{[B.Smelt{1n, 3n, 0n, 6, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 1n, 1n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 6n, 1n, 1n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Still{}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 3n, 2n, 0n}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f0k49a_0_at135() -> B.State:
  B.State{[B.Smelt{2n, 4n, 0n, 11, 2n}, B.Stock{1n, 0n, 1n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 1n, 1n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 3n, 0n}, B.Stock{0n, 1n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 0n}, B.Smelt{2n, 7n, 0n, 4, 1n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [165n, 45n], 15n, True{}, False{}}

def f0k49a_0_at180() -> B.State:
  B.State{[B.Smelt{4n, 5n, 0n, 16, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{10n, 1n, 1n, 0, 0n}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 6n, 1n, 3n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Still{}, B.Held{None{}, 0n, False{}, 0n, 2n, 3n, 2n}, B.Smelt{4n, 9n, 0n, 9, 2n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Silicon{}, 319438208, M.Silicon{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [284n, 0n], 0n, True{}, False{}}

def f0k49a_0_at225() -> B.State:
  B.State{[B.Smelt{6n, 7n, 0n, 21, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 1n, 1n, 0, 0n}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 3n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 2n, 3n, 2n}, B.Smelt{6n, 9n, 0n, 14, 1n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 413390688, M.Silicon{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [251n, 15n], 5n, True{}, False{}}

def f0k49a_0_at270() -> B.State:
  B.State{[B.Smelt{8n, 8n, 0n, 26, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 1n, 1n, 0, 0n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 8n, 1n, 3n, 0n}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 2n}, B.Smelt{7n, 10n, 0n, 19, 2n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 507343168, M.Silicon{}, 281857216}, 281857216, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [300n, 30n], 10n, True{}, False{}}

def f0k49a_0_at315() -> B.State:
  B.State{[B.Smelt{9n, 10n, 0n, 31, 2n}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 1n, 1n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 3n, 0n}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Still{}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 2n}, B.Smelt{9n, 10n, 0n, 24, 1n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Sand{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [251n, 45n], 15n, True{}, False{}}

def f0k49a_0_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 23n, B.Live{f0k49a_plant(), f0k49a_0_at315()}))):
  {==}

def f0k49a_0_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k49a_plant(), f0k49a_0_at270()}) == B.Live{f0k49a_plant(), f0k49a_0_at315()} : B.Live}:
  {==}

def f0k49a_0_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 23n), B.Live{f0k49a_plant(), f0k49a_0_at270()}))):
  Open.onward(45n, 23n, B.Live{f0k49a_plant(), f0k49a_0_at270()}, B.Live{f0k49a_plant(), f0k49a_0_at315()}, f0k49a_0_stage270(), f0k49a_0_from315())

def f0k49a_0_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k49a_plant(), f0k49a_0_at225()}) == B.Live{f0k49a_plant(), f0k49a_0_at270()} : B.Live}:
  {==}

def f0k49a_0_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 23n)), B.Live{f0k49a_plant(), f0k49a_0_at225()}))):
  Open.onward(45n, Nat.add(45n, 23n), B.Live{f0k49a_plant(), f0k49a_0_at225()}, B.Live{f0k49a_plant(), f0k49a_0_at270()}, f0k49a_0_stage225(), f0k49a_0_from270())

def f0k49a_0_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k49a_plant(), f0k49a_0_at180()}) == B.Live{f0k49a_plant(), f0k49a_0_at225()} : B.Live}:
  {==}

def f0k49a_0_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 23n))), B.Live{f0k49a_plant(), f0k49a_0_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 23n)), B.Live{f0k49a_plant(), f0k49a_0_at180()}, B.Live{f0k49a_plant(), f0k49a_0_at225()}, f0k49a_0_stage180(), f0k49a_0_from225())

def f0k49a_0_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k49a_plant(), f0k49a_0_at135()}) == B.Live{f0k49a_plant(), f0k49a_0_at180()} : B.Live}:
  {==}

def f0k49a_0_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 23n)))), B.Live{f0k49a_plant(), f0k49a_0_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 23n))), B.Live{f0k49a_plant(), f0k49a_0_at135()}, B.Live{f0k49a_plant(), f0k49a_0_at180()}, f0k49a_0_stage135(), f0k49a_0_from180())

def f0k49a_0_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k49a_plant(), f0k49a_0_at90()}) == B.Live{f0k49a_plant(), f0k49a_0_at135()} : B.Live}:
  {==}

def f0k49a_0_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 23n))))), B.Live{f0k49a_plant(), f0k49a_0_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 23n)))), B.Live{f0k49a_plant(), f0k49a_0_at90()}, B.Live{f0k49a_plant(), f0k49a_0_at135()}, f0k49a_0_stage90(), f0k49a_0_from135())

def f0k49a_0_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k49a_plant(), f0k49a_0_at45()}) == B.Live{f0k49a_plant(), f0k49a_0_at90()} : B.Live}:
  {==}

def f0k49a_0_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 23n)))))), B.Live{f0k49a_plant(), f0k49a_0_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 23n))))), B.Live{f0k49a_plant(), f0k49a_0_at45()}, B.Live{f0k49a_plant(), f0k49a_0_at90()}, f0k49a_0_stage45(), f0k49a_0_from90())

def f0k49a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k49a_plant(), f0k49a_0_at0()}) == B.Live{f0k49a_plant(), f0k49a_0_at45()} : B.Live}:
  {==}

def f0k49a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 23n))))))), B.Live{f0k49a_plant(), f0k49a_0_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 23n)))))), B.Live{f0k49a_plant(), f0k49a_0_at0()}, B.Live{f0k49a_plant(), f0k49a_0_at45()}, f0k49a_0_stage0(), f0k49a_0_from45())

def f0k49a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h6: {Open.half(Open.rot(e6)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k49a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k49a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k49a_plant(), f0k49a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e6), False{}, h6) : {Blank.e_Live(Canon.fresh(f0k49a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k49a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k49a_plant(), f0k49a_start(_)} : B.Live}
  f0k49a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k49a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h6: {Open.half(Open.rot(e6)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 23n))))))), Canon.fresh(f0k49a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k49a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k49a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h6):
  Sure.open_sure(f0k49a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k49a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 23n))))))), B.Live{f0k49a_plant(), f0k49a_0_at0()}, f0k49a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k49a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h6), f0k49a_0_from0())

def f3k49a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h6: {OpenT.half(Open.rot(e6)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k49a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k49a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k49a_plant(), f0k49a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e6), False{}, h6) : {BlankN.e_Live(Canon.fresh(f3k49a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k49a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k49a_plant()), f3k49a_start(_)} : B.Live}
  f3k49a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k49a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h6: {OpenT.half(Open.rot(e6)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 23n))))))), Canon.fresh(f3k49a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k49a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k49a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h6):
  Sure.turned_sure(f3k49a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k49a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 23n))))))), B.Live{f0k49a_plant(), f0k49a_0_at0()}, f3k49a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k49a_flat(), f3k49a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h6), f0k49a_0_from0())

# ==== f0k49b: F0 K49 25 B GateUnder-End-Hub-Inert-Hub-Link ====

def f0k49b_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, True{}, B.bool_at(o, 2n), True{}, B.bool_at(o, 4n), True{}, B.bool_at(o, 6n), B.bool_at(o, 7n), True{}, True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f0k49b_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{2n, Game.East{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{3n, Game.West{}}, B.Way{6n, Game.South{}}, B.Way{9n, Game.East{}}]}, B.Hub{[B.Way{0n, Game.West{}}, B.Way{4n, Game.East{}}, B.Way{7n, Game.North{}}, B.Way{10n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.East{}}, B.Way{6n, Game.East{}}]}, B.Hub{[B.Way{2n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.North{}}, B.Way{11n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{9n}, Some{1n}, Some{3n}, Some{12n}}}, B.Fixed{}, B.Span{True{}, True{}, Some{B.Way{1n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{4n, Game.South{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.West{}}, B.Way{13n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{1n, Game.West{}}, B.Way{6n, Game.West{}}]}, B.Track{43003360, False{}, Game.North{}, Some{2n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{4n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 15n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f0k49b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 5n, 0n, e0), Open.phase(2n, 1n, None{}, e1), Open.tile(B.Router{}, 7n, 0n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.tile(B.Router{}, 8n, 0n, e4), Open.tile(B.Smelter{}, 9n, 0n, e5), Open.tile(B.Underflow{}, 2n, 0n, e6), Open.tile(B.Node{}, 7n, 1n, e7), Open.phase(8n, 1n, Some{Game.Link{2n, 1n}}, e8), Open.tile(B.Smelter{}, 3n, 0n, e9)]}, [P.Inlet{7n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{8n, 1n, Game.North{}}], [Game.Link{7n, 1n}]}

def f0k49b_start(+c6: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c6, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f0k49b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k49b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k49b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k49b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k49b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k49b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k49b_plant(), f0k49b_start(Blank.e_Cell(B.flips_of(Open.rot(e6))))} : B.Live}:
  {==}

def f3k49b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 4n, e0), Open.phase(1n, 8n, None{}, e1), Open.tile(B.Router{}, 0n, 3n, e2), Open.tile(B.Smelter{}, 0n, 9n, e3), Open.tile(B.Router{}, 0n, 2n, e4), Open.tile(B.Smelter{}, 0n, 0n, e5), Open.tile(B.Underflow{}, 0n, 8n, e6), Open.tile(B.Node{}, 1n, 3n, e7), Open.phase(1n, 2n, Some{Game.Link{1n, 8n}}, e8), Open.tile(B.Smelter{}, 0n, 6n, e9)]}, [P.Inlet{0n, 3n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}, P.Outlet{1n, 2n, Game.East{}}], [Game.Link{1n, 3n}]}

def f3k49b_start(+c6: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c6, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f3k49b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k49b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k49b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k49b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k49b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k49b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k49b_plant()), f3k49b_start(BlankN.e_Cell(B.flips_of(Open.rot(e6))))} : B.Live}:
  {==}

def f0k49b_flat() -> M.Yes(Turn.flat_plant(f0k49b_plant())):
  {==}

# ---- f0k49b_1: a leak after 348 ticks. e6 at 2, 0 starts with True{} ----

def f0k49b_1_at0() -> B.State:
  f0k49b_start(Open.turned(True{}))

def f0k49b_1_at45() -> B.State:
  B.State{[B.Smelt{5n, 2n, 0n, 1, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 0n, 1n, 1n, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 2n, 0n, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 75n], 5n, True{}, False{}}

def f0k49b_1_at90() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 6n, 1n, 1n, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 3n, 2n, 0n}, B.Smelt{1n, 5n, 0n, 10, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f0k49b_1_at135() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 2n, 0n}, B.Smelt{2n, 4n, 0n, 2, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 3n}, B.Smelt{3n, 8n, 0n, 15, 1n}, B.Flips{False{}, True{}, False{}, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 263066736, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [165n, 45n], 15n, True{}, False{}}

def f0k49b_1_at180() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 1n, 2n, 0n}, B.Smelt{3n, 6n, 0n, 7, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 3n, 3n}, B.Smelt{4n, 10n, 0n, 20, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{1n, 3n, 0n, 23, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Silicon{}, 357019200, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [295n, 0n], 0n, True{}, False{}}

def f0k49b_1_at225() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 2n, 0n}, B.Smelt{5n, 8n, 0n, 12, 2n}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 3n, 3n, 3n}, B.Smelt{6n, 10n, 0n, 25, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{0n, 3n, 0n, 0, 3n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 319438208, M.Silicon{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [251n, 15n], 5n, True{}, False{}}

def f0k49b_1_at270() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 8n, 1n, 2n, 0n}, B.Smelt{6n, 9n, 0n, 17, 2n}, B.Held{None{}, 0n, False{}, 0n, 3n, 2n, 3n}, B.Smelt{8n, 10n, 0n, 30, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Still{}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 6n, 0n, 0, 3n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [300n, 30n], 10n, True{}, False{}}

def f0k49b_1_at315() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 2n, 0n}, B.Smelt{8n, 10n, 0n, 22, 2n}, B.Held{None{}, 0n, False{}, 0n, 3n, 2n, 3n}, B.Smelt{10n, 10n, 0n, 35, 1n}, B.Flips{False{}, False{}, False{}, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 9n, 0n, 0, 3n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 394600192}, 394600192, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [251n, 45n], 15n, True{}, False{}}

def f0k49b_1_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 33n, B.Live{f0k49b_plant(), f0k49b_1_at315()}))):
  {==}

def f0k49b_1_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k49b_plant(), f0k49b_1_at270()}) == B.Live{f0k49b_plant(), f0k49b_1_at315()} : B.Live}:
  {==}

def f0k49b_1_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 33n), B.Live{f0k49b_plant(), f0k49b_1_at270()}))):
  Open.onward(45n, 33n, B.Live{f0k49b_plant(), f0k49b_1_at270()}, B.Live{f0k49b_plant(), f0k49b_1_at315()}, f0k49b_1_stage270(), f0k49b_1_from315())

def f0k49b_1_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k49b_plant(), f0k49b_1_at225()}) == B.Live{f0k49b_plant(), f0k49b_1_at270()} : B.Live}:
  {==}

def f0k49b_1_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 33n)), B.Live{f0k49b_plant(), f0k49b_1_at225()}))):
  Open.onward(45n, Nat.add(45n, 33n), B.Live{f0k49b_plant(), f0k49b_1_at225()}, B.Live{f0k49b_plant(), f0k49b_1_at270()}, f0k49b_1_stage225(), f0k49b_1_from270())

def f0k49b_1_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k49b_plant(), f0k49b_1_at180()}) == B.Live{f0k49b_plant(), f0k49b_1_at225()} : B.Live}:
  {==}

def f0k49b_1_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))), B.Live{f0k49b_plant(), f0k49b_1_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 33n)), B.Live{f0k49b_plant(), f0k49b_1_at180()}, B.Live{f0k49b_plant(), f0k49b_1_at225()}, f0k49b_1_stage180(), f0k49b_1_from225())

def f0k49b_1_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k49b_plant(), f0k49b_1_at135()}) == B.Live{f0k49b_plant(), f0k49b_1_at180()} : B.Live}:
  {==}

def f0k49b_1_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n)))), B.Live{f0k49b_plant(), f0k49b_1_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))), B.Live{f0k49b_plant(), f0k49b_1_at135()}, B.Live{f0k49b_plant(), f0k49b_1_at180()}, f0k49b_1_stage135(), f0k49b_1_from180())

def f0k49b_1_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k49b_plant(), f0k49b_1_at90()}) == B.Live{f0k49b_plant(), f0k49b_1_at135()} : B.Live}:
  {==}

def f0k49b_1_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))))), B.Live{f0k49b_plant(), f0k49b_1_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n)))), B.Live{f0k49b_plant(), f0k49b_1_at90()}, B.Live{f0k49b_plant(), f0k49b_1_at135()}, f0k49b_1_stage90(), f0k49b_1_from135())

def f0k49b_1_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k49b_plant(), f0k49b_1_at45()}) == B.Live{f0k49b_plant(), f0k49b_1_at90()} : B.Live}:
  {==}

def f0k49b_1_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n)))))), B.Live{f0k49b_plant(), f0k49b_1_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))))), B.Live{f0k49b_plant(), f0k49b_1_at45()}, B.Live{f0k49b_plant(), f0k49b_1_at90()}, f0k49b_1_stage45(), f0k49b_1_from90())

def f0k49b_1_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k49b_plant(), f0k49b_1_at0()}) == B.Live{f0k49b_plant(), f0k49b_1_at45()} : B.Live}:
  {==}

def f0k49b_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))))))), B.Live{f0k49b_plant(), f0k49b_1_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n)))))), B.Live{f0k49b_plant(), f0k49b_1_at0()}, B.Live{f0k49b_plant(), f0k49b_1_at45()}, f0k49b_1_stage0(), f0k49b_1_from45())

def f0k49b_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h6: {Open.half(Open.rot(e6)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k49b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k49b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k49b_plant(), f0k49b_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e6), True{}, h6) : {Blank.e_Live(Canon.fresh(f0k49b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k49b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k49b_plant(), f0k49b_start(_)} : B.Live}
  f0k49b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k49b_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h6: {Open.half(Open.rot(e6)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))))))), Canon.fresh(f0k49b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k49b_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k49b_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h6):
  Sure.open_sure(f0k49b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k49b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))))))), B.Live{f0k49b_plant(), f0k49b_1_at0()}, f0k49b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k49b_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h6), f0k49b_1_from0())

def f3k49b_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h6: {OpenT.half(Open.rot(e6)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k49b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k49b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k49b_plant(), f0k49b_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e6), True{}, h6) : {BlankN.e_Live(Canon.fresh(f3k49b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k49b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k49b_plant()), f3k49b_start(_)} : B.Live}
  f3k49b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k49b_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h6: {OpenT.half(Open.rot(e6)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))))))), Canon.fresh(f3k49b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k49b_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k49b_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h6):
  Sure.turned_sure(f3k49b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k49b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 33n))))))), B.Live{f0k49b_plant(), f0k49b_1_at0()}, f3k49b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k49b_flat(), f3k49b_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h6), f0k49b_1_from0())
