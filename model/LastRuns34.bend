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

# ==== f0k94a: F0 K94 47 B GateUnder-End-Sort6-Inert-GateOver-Link ====

def f0k94a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, True{}, B.bool_at(o, 4n), True{}, True{}, B.bool_at(o, 7n), B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f0k94a_plant() -> B.Plant:
  B.Plant{[B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{9n}, Some{6n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{4n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Span{True{}, True{}, Some{B.Way{9n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{4n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.South{}}, B.Way{13n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Gate{B.Invert{}, Some{M.Coal{}}, B.Four{Some{8n}, Some{4n}, Some{1n}, Some{10n}}}, B.Gate{B.Over{}, None{}, B.Four{Some{5n}, Some{2n}, Some{7n}, Some{11n}}}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{6n, Game.West{}}]}, B.Track{43003360, False{}, Game.North{}, Some{7n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{8n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 15n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f0k94a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 2n, 0n, e0), Open.tile(B.Smelter{}, 5n, 0n, e1), Open.phase(8n, 1n, Some{Game.Link{2n, 1n}}, e2), Open.tile(B.Smelter{}, 3n, 0n, e3), Open.tile(B.Node{}, 7n, 1n, e4), Open.tile(B.Smelter{}, 9n, 0n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.picks(B.Inverted{}, 7n, 0n, Some{M.Coal{}}, e7), Open.tile(B.Overflow{}, 8n, 0n, e8), Open.phase(2n, 1n, None{}, e9)]}, [P.Inlet{7n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{8n, 1n, Game.North{}}], [Game.Link{7n, 1n}]}

def f0k94a_start(+c0: B.Cell, +c7: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c7, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f0k94a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k94a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), Blank.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f3k94a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 0n, 8n, e0), Open.tile(B.Smelter{}, 0n, 4n, e1), Open.phase(1n, 2n, Some{Game.Link{1n, 8n}}, e2), Open.tile(B.Smelter{}, 0n, 6n, e3), Open.tile(B.Node{}, 1n, 3n, e4), Open.tile(B.Smelter{}, 0n, 0n, e5), Open.tile(B.Smelter{}, 0n, 9n, e6), Open.picks(B.Inverted{}, 0n, 3n, Some{M.Coal{}}, e7), Open.tile(B.Overflow{}, 0n, 2n, e8), Open.phase(1n, 8n, None{}, e9)]}, [P.Inlet{0n, 3n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}, P.Outlet{1n, 2n, Game.East{}}], [Game.Link{1n, 3n}]}

def f3k94a_start(+c0: B.Cell, +c7: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c7, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f3k94a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k94a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k94a_plant()), f3k94a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), BlankN.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f0k94a_flat() -> M.Yes(Turn.flat_plant(f0k94a_plant())):
  {==}

# ---- f0k94a_000: a leak after 159 ticks. e0 at 2, 0 starts with False{}, e7 at 7, 0 starts with False{}, e8 at 8, 0 starts with False{} ----

def f0k94a_000_at0() -> B.State:
  f0k94a_start(Open.turned(False{}), Open.turned(False{}), Open.turned(False{}))

def f0k94a_000_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k94a_000_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f0k94a_000_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 10n, 0n, 6, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k94a_000_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f0k94a_plant(), f0k94a_000_at135()}))):
  {==}

def f0k94a_000_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k94a_plant(), f0k94a_000_at90()}) == B.Live{f0k94a_plant(), f0k94a_000_at135()} : B.Live}:
  {==}

def f0k94a_000_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f0k94a_plant(), f0k94a_000_at90()}))):
  Open.onward(45n, 24n, B.Live{f0k94a_plant(), f0k94a_000_at90()}, B.Live{f0k94a_plant(), f0k94a_000_at135()}, f0k94a_000_stage90(), f0k94a_000_from135())

def f0k94a_000_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k94a_plant(), f0k94a_000_at45()}) == B.Live{f0k94a_plant(), f0k94a_000_at90()} : B.Live}:
  {==}

def f0k94a_000_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k94a_plant(), f0k94a_000_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f0k94a_plant(), f0k94a_000_at45()}, B.Live{f0k94a_plant(), f0k94a_000_at90()}, f0k94a_000_stage45(), f0k94a_000_from90())

def f0k94a_000_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k94a_plant(), f0k94a_000_at0()}) == B.Live{f0k94a_plant(), f0k94a_000_at45()} : B.Live}:
  {==}

def f0k94a_000_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k94a_plant(), f0k94a_000_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k94a_plant(), f0k94a_000_at0()}, B.Live{f0k94a_plant(), f0k94a_000_at45()}, f0k94a_000_stage0(), f0k94a_000_from45())

def f0k94a_000_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_000_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_start(_, Open.turned(False{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f0k94a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k94a_000_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k94a_000_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k94a_plant(), f0k94a_000_at0()}, f0k94a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k94a_000_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f0k94a_000_from0())

def f3k94a_000_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k94a_plant(), f0k94a_000_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k94a_plant()), f3k94a_start(_, OpenT.turned(False{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k94a_plant()), f3k94a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k94a_plant()), f3k94a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f3k94a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k94a_000_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k94a_000_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k94a_plant(), f0k94a_000_at0()}, f3k94a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k94a_flat(), f3k94a_000_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f0k94a_000_from0())

# ---- f0k94a_001: a leak after 159 ticks. e0 at 2, 0 starts with False{}, e7 at 7, 0 starts with False{}, e8 at 8, 0 starts with True{} ----

def f0k94a_001_at0() -> B.State:
  f0k94a_start(Open.turned(False{}), Open.turned(False{}), Open.turned(True{}))

def f0k94a_001_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k94a_001_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f0k94a_001_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 10n, 0n, 6, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k94a_001_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f0k94a_plant(), f0k94a_001_at135()}))):
  {==}

def f0k94a_001_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k94a_plant(), f0k94a_001_at90()}) == B.Live{f0k94a_plant(), f0k94a_001_at135()} : B.Live}:
  {==}

def f0k94a_001_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f0k94a_plant(), f0k94a_001_at90()}))):
  Open.onward(45n, 24n, B.Live{f0k94a_plant(), f0k94a_001_at90()}, B.Live{f0k94a_plant(), f0k94a_001_at135()}, f0k94a_001_stage90(), f0k94a_001_from135())

def f0k94a_001_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k94a_plant(), f0k94a_001_at45()}) == B.Live{f0k94a_plant(), f0k94a_001_at90()} : B.Live}:
  {==}

def f0k94a_001_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k94a_plant(), f0k94a_001_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f0k94a_plant(), f0k94a_001_at45()}, B.Live{f0k94a_plant(), f0k94a_001_at90()}, f0k94a_001_stage45(), f0k94a_001_from90())

def f0k94a_001_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k94a_plant(), f0k94a_001_at0()}) == B.Live{f0k94a_plant(), f0k94a_001_at45()} : B.Live}:
  {==}

def f0k94a_001_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k94a_plant(), f0k94a_001_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k94a_plant(), f0k94a_001_at0()}, B.Live{f0k94a_plant(), f0k94a_001_at45()}, f0k94a_001_stage0(), f0k94a_001_from45())

def f0k94a_001_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_001_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_start(_, Open.turned(False{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f0k94a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k94a_001_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k94a_001_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k94a_plant(), f0k94a_001_at0()}, f0k94a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k94a_001_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f0k94a_001_from0())

def f3k94a_001_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k94a_plant(), f0k94a_001_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k94a_plant()), f3k94a_start(_, OpenT.turned(False{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k94a_plant()), f3k94a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k94a_plant()), f3k94a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f3k94a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k94a_001_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k94a_001_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k94a_plant(), f0k94a_001_at0()}, f3k94a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k94a_flat(), f3k94a_001_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f0k94a_001_from0())

# ---- f0k94a_010: a leak after 159 ticks. e0 at 2, 0 starts with False{}, e7 at 7, 0 starts with True{}, e8 at 8, 0 starts with False{} ----

def f0k94a_010_at0() -> B.State:
  f0k94a_start(Open.turned(False{}), Open.turned(True{}), Open.turned(False{}))

def f0k94a_010_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k94a_010_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f0k94a_010_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 10n, 0n, 6, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k94a_010_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f0k94a_plant(), f0k94a_010_at135()}))):
  {==}

def f0k94a_010_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k94a_plant(), f0k94a_010_at90()}) == B.Live{f0k94a_plant(), f0k94a_010_at135()} : B.Live}:
  {==}

def f0k94a_010_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f0k94a_plant(), f0k94a_010_at90()}))):
  Open.onward(45n, 24n, B.Live{f0k94a_plant(), f0k94a_010_at90()}, B.Live{f0k94a_plant(), f0k94a_010_at135()}, f0k94a_010_stage90(), f0k94a_010_from135())

def f0k94a_010_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k94a_plant(), f0k94a_010_at45()}) == B.Live{f0k94a_plant(), f0k94a_010_at90()} : B.Live}:
  {==}

def f0k94a_010_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k94a_plant(), f0k94a_010_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f0k94a_plant(), f0k94a_010_at45()}, B.Live{f0k94a_plant(), f0k94a_010_at90()}, f0k94a_010_stage45(), f0k94a_010_from90())

def f0k94a_010_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k94a_plant(), f0k94a_010_at0()}) == B.Live{f0k94a_plant(), f0k94a_010_at45()} : B.Live}:
  {==}

def f0k94a_010_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k94a_plant(), f0k94a_010_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k94a_plant(), f0k94a_010_at0()}, B.Live{f0k94a_plant(), f0k94a_010_at45()}, f0k94a_010_stage0(), f0k94a_010_from45())

def f0k94a_010_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_010_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_start(_, Open.turned(True{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f0k94a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k94a_010_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k94a_010_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k94a_plant(), f0k94a_010_at0()}, f0k94a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k94a_010_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f0k94a_010_from0())

def f3k94a_010_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k94a_plant(), f0k94a_010_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k94a_plant()), f3k94a_start(_, OpenT.turned(True{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k94a_plant()), f3k94a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k94a_plant()), f3k94a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f3k94a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k94a_010_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k94a_010_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k94a_plant(), f0k94a_010_at0()}, f3k94a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k94a_flat(), f3k94a_010_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f0k94a_010_from0())

# ---- f0k94a_011: a leak after 159 ticks. e0 at 2, 0 starts with False{}, e7 at 7, 0 starts with True{}, e8 at 8, 0 starts with True{} ----

def f0k94a_011_at0() -> B.State:
  f0k94a_start(Open.turned(False{}), Open.turned(True{}), Open.turned(True{}))

def f0k94a_011_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k94a_011_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f0k94a_011_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 10n, 0n, 6, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k94a_011_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f0k94a_plant(), f0k94a_011_at135()}))):
  {==}

def f0k94a_011_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k94a_plant(), f0k94a_011_at90()}) == B.Live{f0k94a_plant(), f0k94a_011_at135()} : B.Live}:
  {==}

def f0k94a_011_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f0k94a_plant(), f0k94a_011_at90()}))):
  Open.onward(45n, 24n, B.Live{f0k94a_plant(), f0k94a_011_at90()}, B.Live{f0k94a_plant(), f0k94a_011_at135()}, f0k94a_011_stage90(), f0k94a_011_from135())

def f0k94a_011_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k94a_plant(), f0k94a_011_at45()}) == B.Live{f0k94a_plant(), f0k94a_011_at90()} : B.Live}:
  {==}

def f0k94a_011_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k94a_plant(), f0k94a_011_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f0k94a_plant(), f0k94a_011_at45()}, B.Live{f0k94a_plant(), f0k94a_011_at90()}, f0k94a_011_stage45(), f0k94a_011_from90())

def f0k94a_011_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k94a_plant(), f0k94a_011_at0()}) == B.Live{f0k94a_plant(), f0k94a_011_at45()} : B.Live}:
  {==}

def f0k94a_011_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k94a_plant(), f0k94a_011_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k94a_plant(), f0k94a_011_at0()}, B.Live{f0k94a_plant(), f0k94a_011_at45()}, f0k94a_011_stage0(), f0k94a_011_from45())

def f0k94a_011_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_011_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_start(_, Open.turned(True{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f0k94a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k94a_011_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k94a_011_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k94a_plant(), f0k94a_011_at0()}, f0k94a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k94a_011_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f0k94a_011_from0())

def f3k94a_011_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k94a_plant(), f0k94a_011_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k94a_plant()), f3k94a_start(_, OpenT.turned(True{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k94a_plant()), f3k94a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k94a_plant()), f3k94a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f3k94a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k94a_011_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k94a_011_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k94a_plant(), f0k94a_011_at0()}, f3k94a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k94a_flat(), f3k94a_011_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f0k94a_011_from0())

# ---- f0k94a_100: a leak after 159 ticks. e0 at 2, 0 starts with True{}, e7 at 7, 0 starts with False{}, e8 at 8, 0 starts with False{} ----

def f0k94a_100_at0() -> B.State:
  f0k94a_start(Open.turned(True{}), Open.turned(False{}), Open.turned(False{}))

def f0k94a_100_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k94a_100_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f0k94a_100_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 10n, 0n, 6, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k94a_100_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f0k94a_plant(), f0k94a_100_at135()}))):
  {==}

def f0k94a_100_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k94a_plant(), f0k94a_100_at90()}) == B.Live{f0k94a_plant(), f0k94a_100_at135()} : B.Live}:
  {==}

def f0k94a_100_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f0k94a_plant(), f0k94a_100_at90()}))):
  Open.onward(45n, 24n, B.Live{f0k94a_plant(), f0k94a_100_at90()}, B.Live{f0k94a_plant(), f0k94a_100_at135()}, f0k94a_100_stage90(), f0k94a_100_from135())

def f0k94a_100_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k94a_plant(), f0k94a_100_at45()}) == B.Live{f0k94a_plant(), f0k94a_100_at90()} : B.Live}:
  {==}

def f0k94a_100_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k94a_plant(), f0k94a_100_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f0k94a_plant(), f0k94a_100_at45()}, B.Live{f0k94a_plant(), f0k94a_100_at90()}, f0k94a_100_stage45(), f0k94a_100_from90())

def f0k94a_100_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k94a_plant(), f0k94a_100_at0()}) == B.Live{f0k94a_plant(), f0k94a_100_at45()} : B.Live}:
  {==}

def f0k94a_100_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k94a_plant(), f0k94a_100_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k94a_plant(), f0k94a_100_at0()}, B.Live{f0k94a_plant(), f0k94a_100_at45()}, f0k94a_100_stage0(), f0k94a_100_from45())

def f0k94a_100_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_100_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_start(_, Open.turned(False{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f0k94a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k94a_100_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k94a_100_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k94a_plant(), f0k94a_100_at0()}, f0k94a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k94a_100_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f0k94a_100_from0())

def f3k94a_100_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k94a_plant(), f0k94a_100_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k94a_plant()), f3k94a_start(_, OpenT.turned(False{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k94a_plant()), f3k94a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k94a_plant()), f3k94a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f3k94a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k94a_100_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k94a_100_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k94a_plant(), f0k94a_100_at0()}, f3k94a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k94a_flat(), f3k94a_100_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f0k94a_100_from0())

# ---- f0k94a_101: a leak after 159 ticks. e0 at 2, 0 starts with True{}, e7 at 7, 0 starts with False{}, e8 at 8, 0 starts with True{} ----

def f0k94a_101_at0() -> B.State:
  f0k94a_start(Open.turned(True{}), Open.turned(False{}), Open.turned(True{}))

def f0k94a_101_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k94a_101_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f0k94a_101_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 10n, 0n, 6, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k94a_101_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f0k94a_plant(), f0k94a_101_at135()}))):
  {==}

def f0k94a_101_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k94a_plant(), f0k94a_101_at90()}) == B.Live{f0k94a_plant(), f0k94a_101_at135()} : B.Live}:
  {==}

def f0k94a_101_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f0k94a_plant(), f0k94a_101_at90()}))):
  Open.onward(45n, 24n, B.Live{f0k94a_plant(), f0k94a_101_at90()}, B.Live{f0k94a_plant(), f0k94a_101_at135()}, f0k94a_101_stage90(), f0k94a_101_from135())

def f0k94a_101_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k94a_plant(), f0k94a_101_at45()}) == B.Live{f0k94a_plant(), f0k94a_101_at90()} : B.Live}:
  {==}

def f0k94a_101_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k94a_plant(), f0k94a_101_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f0k94a_plant(), f0k94a_101_at45()}, B.Live{f0k94a_plant(), f0k94a_101_at90()}, f0k94a_101_stage45(), f0k94a_101_from90())

def f0k94a_101_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k94a_plant(), f0k94a_101_at0()}) == B.Live{f0k94a_plant(), f0k94a_101_at45()} : B.Live}:
  {==}

def f0k94a_101_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k94a_plant(), f0k94a_101_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k94a_plant(), f0k94a_101_at0()}, B.Live{f0k94a_plant(), f0k94a_101_at45()}, f0k94a_101_stage0(), f0k94a_101_from45())

def f0k94a_101_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_101_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_start(_, Open.turned(False{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f0k94a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k94a_101_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k94a_101_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k94a_plant(), f0k94a_101_at0()}, f0k94a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k94a_101_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f0k94a_101_from0())

def f3k94a_101_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k94a_plant(), f0k94a_101_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k94a_plant()), f3k94a_start(_, OpenT.turned(False{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k94a_plant()), f3k94a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k94a_plant()), f3k94a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f3k94a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k94a_101_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k94a_101_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k94a_plant(), f0k94a_101_at0()}, f3k94a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k94a_flat(), f3k94a_101_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f0k94a_101_from0())

# ---- f0k94a_110: a leak after 159 ticks. e0 at 2, 0 starts with True{}, e7 at 7, 0 starts with True{}, e8 at 8, 0 starts with False{} ----

def f0k94a_110_at0() -> B.State:
  f0k94a_start(Open.turned(True{}), Open.turned(True{}), Open.turned(False{}))

def f0k94a_110_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k94a_110_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f0k94a_110_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 10n, 0n, 6, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k94a_110_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f0k94a_plant(), f0k94a_110_at135()}))):
  {==}

def f0k94a_110_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k94a_plant(), f0k94a_110_at90()}) == B.Live{f0k94a_plant(), f0k94a_110_at135()} : B.Live}:
  {==}

def f0k94a_110_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f0k94a_plant(), f0k94a_110_at90()}))):
  Open.onward(45n, 24n, B.Live{f0k94a_plant(), f0k94a_110_at90()}, B.Live{f0k94a_plant(), f0k94a_110_at135()}, f0k94a_110_stage90(), f0k94a_110_from135())

def f0k94a_110_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k94a_plant(), f0k94a_110_at45()}) == B.Live{f0k94a_plant(), f0k94a_110_at90()} : B.Live}:
  {==}

def f0k94a_110_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k94a_plant(), f0k94a_110_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f0k94a_plant(), f0k94a_110_at45()}, B.Live{f0k94a_plant(), f0k94a_110_at90()}, f0k94a_110_stage45(), f0k94a_110_from90())

def f0k94a_110_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k94a_plant(), f0k94a_110_at0()}) == B.Live{f0k94a_plant(), f0k94a_110_at45()} : B.Live}:
  {==}

def f0k94a_110_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k94a_plant(), f0k94a_110_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k94a_plant(), f0k94a_110_at0()}, B.Live{f0k94a_plant(), f0k94a_110_at45()}, f0k94a_110_stage0(), f0k94a_110_from45())

def f0k94a_110_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_110_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_start(_, Open.turned(True{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f0k94a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k94a_110_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k94a_110_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k94a_plant(), f0k94a_110_at0()}, f0k94a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k94a_110_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f0k94a_110_from0())

def f3k94a_110_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k94a_plant(), f0k94a_110_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k94a_plant()), f3k94a_start(_, OpenT.turned(True{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k94a_plant()), f3k94a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k94a_plant()), f3k94a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f3k94a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k94a_110_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k94a_110_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k94a_plant(), f0k94a_110_at0()}, f3k94a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k94a_flat(), f3k94a_110_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f0k94a_110_from0())

# ---- f0k94a_111: a leak after 159 ticks. e0 at 2, 0 starts with True{}, e7 at 7, 0 starts with True{}, e8 at 8, 0 starts with True{} ----

def f0k94a_111_at0() -> B.State:
  f0k94a_start(Open.turned(True{}), Open.turned(True{}), Open.turned(True{}))

def f0k94a_111_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k94a_111_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f0k94a_111_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 0n, 0n, 0, 0n}, B.Smelt{2n, 10n, 0n, 6, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k94a_111_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 24n, B.Live{f0k94a_plant(), f0k94a_111_at135()}))):
  {==}

def f0k94a_111_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k94a_plant(), f0k94a_111_at90()}) == B.Live{f0k94a_plant(), f0k94a_111_at135()} : B.Live}:
  {==}

def f0k94a_111_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 24n), B.Live{f0k94a_plant(), f0k94a_111_at90()}))):
  Open.onward(45n, 24n, B.Live{f0k94a_plant(), f0k94a_111_at90()}, B.Live{f0k94a_plant(), f0k94a_111_at135()}, f0k94a_111_stage90(), f0k94a_111_from135())

def f0k94a_111_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k94a_plant(), f0k94a_111_at45()}) == B.Live{f0k94a_plant(), f0k94a_111_at90()} : B.Live}:
  {==}

def f0k94a_111_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k94a_plant(), f0k94a_111_at45()}))):
  Open.onward(45n, Nat.add(45n, 24n), B.Live{f0k94a_plant(), f0k94a_111_at45()}, B.Live{f0k94a_plant(), f0k94a_111_at90()}, f0k94a_111_stage45(), f0k94a_111_from90())

def f0k94a_111_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k94a_plant(), f0k94a_111_at0()}) == B.Live{f0k94a_plant(), f0k94a_111_at45()} : B.Live}:
  {==}

def f0k94a_111_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k94a_plant(), f0k94a_111_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 24n)), B.Live{f0k94a_plant(), f0k94a_111_at0()}, B.Live{f0k94a_plant(), f0k94a_111_at45()}, f0k94a_111_stage0(), f0k94a_111_from45())

def f0k94a_111_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_111_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_start(_, Open.turned(True{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k94a_plant(), f0k94a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f0k94a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k94a_111_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k94a_111_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f0k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k94a_plant(), f0k94a_111_at0()}, f0k94a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k94a_111_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f0k94a_111_from0())

def f3k94a_111_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k94a_plant(), f0k94a_111_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k94a_plant()), f3k94a_start(_, OpenT.turned(True{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k94a_plant()), f3k94a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k94a_plant()), f3k94a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f3k94a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k94a_111_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), Canon.fresh(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k94a_111_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f3k94a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k94a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 24n))), B.Live{f0k94a_plant(), f0k94a_111_at0()}, f3k94a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k94a_flat(), f3k94a_111_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f0k94a_111_from0())

# ==== f0k95a: F0 K95 47 B GateUnder-End-Sort6-Inert-GateUnder-Link ====

def f0k95a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, True{}, B.bool_at(o, 4n), True{}, True{}, B.bool_at(o, 7n), B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f0k95a_plant() -> B.Plant:
  B.Plant{[B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{9n}, Some{6n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{4n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Span{True{}, True{}, Some{B.Way{9n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{4n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.South{}}, B.Way{13n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Gate{B.Invert{}, Some{M.Coal{}}, B.Four{Some{8n}, Some{4n}, Some{1n}, Some{10n}}}, B.Gate{B.Under{}, None{}, B.Four{Some{5n}, Some{2n}, Some{7n}, Some{11n}}}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{6n, Game.West{}}]}, B.Track{43003360, False{}, Game.North{}, Some{7n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{8n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 15n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f0k95a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 2n, 0n, e0), Open.tile(B.Smelter{}, 5n, 0n, e1), Open.phase(8n, 1n, Some{Game.Link{2n, 1n}}, e2), Open.tile(B.Smelter{}, 3n, 0n, e3), Open.tile(B.Node{}, 7n, 1n, e4), Open.tile(B.Smelter{}, 9n, 0n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.picks(B.Inverted{}, 7n, 0n, Some{M.Coal{}}, e7), Open.tile(B.Underflow{}, 8n, 0n, e8), Open.phase(2n, 1n, None{}, e9)]}, [P.Inlet{7n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{8n, 1n, Game.North{}}], [Game.Link{7n, 1n}]}

def f0k95a_start(+c0: B.Cell, +c7: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c7, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f0k95a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k95a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95a_plant(), f0k95a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), Blank.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f3k95a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 0n, 8n, e0), Open.tile(B.Smelter{}, 0n, 4n, e1), Open.phase(1n, 2n, Some{Game.Link{1n, 8n}}, e2), Open.tile(B.Smelter{}, 0n, 6n, e3), Open.tile(B.Node{}, 1n, 3n, e4), Open.tile(B.Smelter{}, 0n, 0n, e5), Open.tile(B.Smelter{}, 0n, 9n, e6), Open.picks(B.Inverted{}, 0n, 3n, Some{M.Coal{}}, e7), Open.tile(B.Underflow{}, 0n, 2n, e8), Open.phase(1n, 8n, None{}, e9)]}, [P.Inlet{0n, 3n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}, P.Outlet{1n, 2n, Game.East{}}], [Game.Link{1n, 3n}]}

def f3k95a_start(+c0: B.Cell, +c7: B.Cell, +c8: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c7, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f3k95a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k95a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k95a_plant()), f3k95a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), BlankN.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f0k95a_flat() -> M.Yes(Turn.flat_plant(f0k95a_plant())):
  {==}

# ---- f0k95a_000: a leak after 235 ticks. e0 at 2, 0 starts with False{}, e7 at 7, 0 starts with False{}, e8 at 8, 0 starts with False{} ----

def f0k95a_000_at0() -> B.State:
  f0k95a_start(Open.turned(False{}), Open.turned(False{}), Open.turned(False{}))

def f0k95a_000_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 3n, 0n, 16, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k95a_000_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 5n, 0n, 21, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 413390688}, 413390688, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 30n], 10n, True{}, False{}}

def f0k95a_000_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{9n, 8n, 0n, 26, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{8n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 507343168}, 507343168, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k95a_000_at180() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 31, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 3n, 0n, 7, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 3n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [0n, 0n], 0n, True{}, False{}}

def f0k95a_000_at225() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 36, 3n}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 7n, 1n, 12, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 357019200, M.Coal{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [15n, 15n], 5n, True{}, False{}}

def f0k95a_000_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 10n, B.Live{f0k95a_plant(), f0k95a_000_at225()}))):
  {==}

def f0k95a_000_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95a_plant(), f0k95a_000_at180()}) == B.Live{f0k95a_plant(), f0k95a_000_at225()} : B.Live}:
  {==}

def f0k95a_000_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 10n), B.Live{f0k95a_plant(), f0k95a_000_at180()}))):
  Open.onward(45n, 10n, B.Live{f0k95a_plant(), f0k95a_000_at180()}, B.Live{f0k95a_plant(), f0k95a_000_at225()}, f0k95a_000_stage180(), f0k95a_000_from225())

def f0k95a_000_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95a_plant(), f0k95a_000_at135()}) == B.Live{f0k95a_plant(), f0k95a_000_at180()} : B.Live}:
  {==}

def f0k95a_000_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f0k95a_plant(), f0k95a_000_at135()}))):
  Open.onward(45n, Nat.add(45n, 10n), B.Live{f0k95a_plant(), f0k95a_000_at135()}, B.Live{f0k95a_plant(), f0k95a_000_at180()}, f0k95a_000_stage135(), f0k95a_000_from180())

def f0k95a_000_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95a_plant(), f0k95a_000_at90()}) == B.Live{f0k95a_plant(), f0k95a_000_at135()} : B.Live}:
  {==}

def f0k95a_000_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f0k95a_plant(), f0k95a_000_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f0k95a_plant(), f0k95a_000_at90()}, B.Live{f0k95a_plant(), f0k95a_000_at135()}, f0k95a_000_stage90(), f0k95a_000_from135())

def f0k95a_000_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95a_plant(), f0k95a_000_at45()}) == B.Live{f0k95a_plant(), f0k95a_000_at90()} : B.Live}:
  {==}

def f0k95a_000_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f0k95a_plant(), f0k95a_000_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f0k95a_plant(), f0k95a_000_at45()}, B.Live{f0k95a_plant(), f0k95a_000_at90()}, f0k95a_000_stage45(), f0k95a_000_from90())

def f0k95a_000_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95a_plant(), f0k95a_000_at0()}) == B.Live{f0k95a_plant(), f0k95a_000_at45()} : B.Live}:
  {==}

def f0k95a_000_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f0k95a_plant(), f0k95a_000_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f0k95a_plant(), f0k95a_000_at0()}, B.Live{f0k95a_plant(), f0k95a_000_at45()}, f0k95a_000_stage0(), f0k95a_000_from45())

def f0k95a_000_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95a_plant(), f0k95a_000_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f0k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95a_plant(), f0k95a_start(_, Open.turned(False{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f0k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95a_plant(), f0k95a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f0k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95a_plant(), f0k95a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f0k95a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k95a_000_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f0k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k95a_000_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f0k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f0k95a_plant(), f0k95a_000_at0()}, f0k95a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k95a_000_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f0k95a_000_from0())

def f3k95a_000_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k95a_plant(), f0k95a_000_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f3k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k95a_plant()), f3k95a_start(_, OpenT.turned(False{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f3k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k95a_plant()), f3k95a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f3k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k95a_plant()), f3k95a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f3k95a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k95a_000_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f3k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k95a_000_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f3k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f0k95a_plant(), f0k95a_000_at0()}, f3k95a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k95a_flat(), f3k95a_000_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f0k95a_000_from0())

# ---- f0k95a_001: a leak after 235 ticks. e0 at 2, 0 starts with False{}, e7 at 7, 0 starts with False{}, e8 at 8, 0 starts with True{} ----

def f0k95a_001_at0() -> B.State:
  f0k95a_start(Open.turned(False{}), Open.turned(False{}), Open.turned(True{}))

def f0k95a_001_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 3n, 0n, 16, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k95a_001_at90() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 5n, 0n, 21, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 413390688}, 413390688, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 30n], 10n, True{}, False{}}

def f0k95a_001_at135() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{9n, 8n, 0n, 26, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{8n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 507343168}, 507343168, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k95a_001_at180() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 31, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 3n, 0n, 7, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 3n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [0n, 0n], 0n, True{}, False{}}

def f0k95a_001_at225() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 36, 3n}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 7n, 1n, 12, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 357019200, M.Coal{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [15n, 15n], 5n, True{}, False{}}

def f0k95a_001_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 10n, B.Live{f0k95a_plant(), f0k95a_001_at225()}))):
  {==}

def f0k95a_001_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95a_plant(), f0k95a_001_at180()}) == B.Live{f0k95a_plant(), f0k95a_001_at225()} : B.Live}:
  {==}

def f0k95a_001_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 10n), B.Live{f0k95a_plant(), f0k95a_001_at180()}))):
  Open.onward(45n, 10n, B.Live{f0k95a_plant(), f0k95a_001_at180()}, B.Live{f0k95a_plant(), f0k95a_001_at225()}, f0k95a_001_stage180(), f0k95a_001_from225())

def f0k95a_001_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95a_plant(), f0k95a_001_at135()}) == B.Live{f0k95a_plant(), f0k95a_001_at180()} : B.Live}:
  {==}

def f0k95a_001_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f0k95a_plant(), f0k95a_001_at135()}))):
  Open.onward(45n, Nat.add(45n, 10n), B.Live{f0k95a_plant(), f0k95a_001_at135()}, B.Live{f0k95a_plant(), f0k95a_001_at180()}, f0k95a_001_stage135(), f0k95a_001_from180())

def f0k95a_001_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95a_plant(), f0k95a_001_at90()}) == B.Live{f0k95a_plant(), f0k95a_001_at135()} : B.Live}:
  {==}

def f0k95a_001_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f0k95a_plant(), f0k95a_001_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f0k95a_plant(), f0k95a_001_at90()}, B.Live{f0k95a_plant(), f0k95a_001_at135()}, f0k95a_001_stage90(), f0k95a_001_from135())

def f0k95a_001_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95a_plant(), f0k95a_001_at45()}) == B.Live{f0k95a_plant(), f0k95a_001_at90()} : B.Live}:
  {==}

def f0k95a_001_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f0k95a_plant(), f0k95a_001_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f0k95a_plant(), f0k95a_001_at45()}, B.Live{f0k95a_plant(), f0k95a_001_at90()}, f0k95a_001_stage45(), f0k95a_001_from90())

def f0k95a_001_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95a_plant(), f0k95a_001_at0()}) == B.Live{f0k95a_plant(), f0k95a_001_at45()} : B.Live}:
  {==}

def f0k95a_001_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f0k95a_plant(), f0k95a_001_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f0k95a_plant(), f0k95a_001_at0()}, B.Live{f0k95a_plant(), f0k95a_001_at45()}, f0k95a_001_stage0(), f0k95a_001_from45())

def f0k95a_001_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95a_plant(), f0k95a_001_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f0k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95a_plant(), f0k95a_start(_, Open.turned(False{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f0k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95a_plant(), f0k95a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f0k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95a_plant(), f0k95a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f0k95a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k95a_001_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f0k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k95a_001_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f0k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f0k95a_plant(), f0k95a_001_at0()}, f0k95a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k95a_001_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f0k95a_001_from0())

def f3k95a_001_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k95a_plant(), f0k95a_001_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f3k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k95a_plant()), f3k95a_start(_, OpenT.turned(False{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f3k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k95a_plant()), f3k95a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f3k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k95a_plant()), f3k95a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f3k95a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k95a_001_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f3k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k95a_001_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f3k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f0k95a_plant(), f0k95a_001_at0()}, f3k95a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k95a_flat(), f3k95a_001_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f0k95a_001_from0())

# ---- f0k95a_010: a leak after 235 ticks. e0 at 2, 0 starts with False{}, e7 at 7, 0 starts with True{}, e8 at 8, 0 starts with False{} ----

def f0k95a_010_at0() -> B.State:
  f0k95a_start(Open.turned(False{}), Open.turned(True{}), Open.turned(False{}))

def f0k95a_010_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 3n, 0n, 16, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k95a_010_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 5n, 0n, 21, 3n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Smelt{4n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 413390688}, 413390688, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 30n], 10n, True{}, False{}}

def f0k95a_010_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{9n, 8n, 0n, 26, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{8n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 507343168}, 507343168, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k95a_010_at180() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 31, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 3n, 0n, 7, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 3n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [0n, 0n], 0n, True{}, False{}}

def f0k95a_010_at225() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 36, 3n}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 7n, 1n, 12, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 357019200, M.Coal{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [15n, 15n], 5n, True{}, False{}}

def f0k95a_010_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 10n, B.Live{f0k95a_plant(), f0k95a_010_at225()}))):
  {==}

def f0k95a_010_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95a_plant(), f0k95a_010_at180()}) == B.Live{f0k95a_plant(), f0k95a_010_at225()} : B.Live}:
  {==}

def f0k95a_010_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 10n), B.Live{f0k95a_plant(), f0k95a_010_at180()}))):
  Open.onward(45n, 10n, B.Live{f0k95a_plant(), f0k95a_010_at180()}, B.Live{f0k95a_plant(), f0k95a_010_at225()}, f0k95a_010_stage180(), f0k95a_010_from225())

def f0k95a_010_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95a_plant(), f0k95a_010_at135()}) == B.Live{f0k95a_plant(), f0k95a_010_at180()} : B.Live}:
  {==}

def f0k95a_010_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f0k95a_plant(), f0k95a_010_at135()}))):
  Open.onward(45n, Nat.add(45n, 10n), B.Live{f0k95a_plant(), f0k95a_010_at135()}, B.Live{f0k95a_plant(), f0k95a_010_at180()}, f0k95a_010_stage135(), f0k95a_010_from180())

def f0k95a_010_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95a_plant(), f0k95a_010_at90()}) == B.Live{f0k95a_plant(), f0k95a_010_at135()} : B.Live}:
  {==}

def f0k95a_010_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f0k95a_plant(), f0k95a_010_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f0k95a_plant(), f0k95a_010_at90()}, B.Live{f0k95a_plant(), f0k95a_010_at135()}, f0k95a_010_stage90(), f0k95a_010_from135())

def f0k95a_010_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95a_plant(), f0k95a_010_at45()}) == B.Live{f0k95a_plant(), f0k95a_010_at90()} : B.Live}:
  {==}

def f0k95a_010_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f0k95a_plant(), f0k95a_010_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f0k95a_plant(), f0k95a_010_at45()}, B.Live{f0k95a_plant(), f0k95a_010_at90()}, f0k95a_010_stage45(), f0k95a_010_from90())

def f0k95a_010_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95a_plant(), f0k95a_010_at0()}) == B.Live{f0k95a_plant(), f0k95a_010_at45()} : B.Live}:
  {==}

def f0k95a_010_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f0k95a_plant(), f0k95a_010_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f0k95a_plant(), f0k95a_010_at0()}, B.Live{f0k95a_plant(), f0k95a_010_at45()}, f0k95a_010_stage0(), f0k95a_010_from45())

def f0k95a_010_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95a_plant(), f0k95a_010_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f0k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95a_plant(), f0k95a_start(_, Open.turned(True{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f0k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95a_plant(), f0k95a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f0k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95a_plant(), f0k95a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f0k95a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k95a_010_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f0k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k95a_010_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f0k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f0k95a_plant(), f0k95a_010_at0()}, f0k95a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k95a_010_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f0k95a_010_from0())

def f3k95a_010_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k95a_plant(), f0k95a_010_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f3k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k95a_plant()), f3k95a_start(_, OpenT.turned(True{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f3k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k95a_plant()), f3k95a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f3k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k95a_plant()), f3k95a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f3k95a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k95a_010_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f3k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k95a_010_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f3k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f0k95a_plant(), f0k95a_010_at0()}, f3k95a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k95a_flat(), f3k95a_010_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f0k95a_010_from0())

# ---- f0k95a_011: a leak after 235 ticks. e0 at 2, 0 starts with False{}, e7 at 7, 0 starts with True{}, e8 at 8, 0 starts with True{} ----

def f0k95a_011_at0() -> B.State:
  f0k95a_start(Open.turned(False{}), Open.turned(True{}), Open.turned(True{}))

def f0k95a_011_at45() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{3n, 3n, 0n, 16, 0n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k95a_011_at90() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 5n, 0n, 21, 3n}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Smelt{4n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 413390688}, 413390688, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 30n], 10n, True{}, False{}}

def f0k95a_011_at135() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{9n, 8n, 0n, 26, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{8n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 507343168}, 507343168, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k95a_011_at180() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 31, 3n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 3n, 0n, 7, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 3n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [0n, 0n], 0n, True{}, False{}}

def f0k95a_011_at225() -> B.State:
  B.State{[B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 10n, 0n, 36, 3n}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 7n, 1n, 12, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 357019200, M.Coal{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 9n, 10n, 11n, 17n, 16n, 12n], [15n, 15n], 5n, True{}, False{}}

def f0k95a_011_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 10n, B.Live{f0k95a_plant(), f0k95a_011_at225()}))):
  {==}

def f0k95a_011_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95a_plant(), f0k95a_011_at180()}) == B.Live{f0k95a_plant(), f0k95a_011_at225()} : B.Live}:
  {==}

def f0k95a_011_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 10n), B.Live{f0k95a_plant(), f0k95a_011_at180()}))):
  Open.onward(45n, 10n, B.Live{f0k95a_plant(), f0k95a_011_at180()}, B.Live{f0k95a_plant(), f0k95a_011_at225()}, f0k95a_011_stage180(), f0k95a_011_from225())

def f0k95a_011_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95a_plant(), f0k95a_011_at135()}) == B.Live{f0k95a_plant(), f0k95a_011_at180()} : B.Live}:
  {==}

def f0k95a_011_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f0k95a_plant(), f0k95a_011_at135()}))):
  Open.onward(45n, Nat.add(45n, 10n), B.Live{f0k95a_plant(), f0k95a_011_at135()}, B.Live{f0k95a_plant(), f0k95a_011_at180()}, f0k95a_011_stage135(), f0k95a_011_from180())

def f0k95a_011_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95a_plant(), f0k95a_011_at90()}) == B.Live{f0k95a_plant(), f0k95a_011_at135()} : B.Live}:
  {==}

def f0k95a_011_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f0k95a_plant(), f0k95a_011_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f0k95a_plant(), f0k95a_011_at90()}, B.Live{f0k95a_plant(), f0k95a_011_at135()}, f0k95a_011_stage90(), f0k95a_011_from135())

def f0k95a_011_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95a_plant(), f0k95a_011_at45()}) == B.Live{f0k95a_plant(), f0k95a_011_at90()} : B.Live}:
  {==}

def f0k95a_011_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f0k95a_plant(), f0k95a_011_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f0k95a_plant(), f0k95a_011_at45()}, B.Live{f0k95a_plant(), f0k95a_011_at90()}, f0k95a_011_stage45(), f0k95a_011_from90())

def f0k95a_011_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95a_plant(), f0k95a_011_at0()}) == B.Live{f0k95a_plant(), f0k95a_011_at45()} : B.Live}:
  {==}

def f0k95a_011_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f0k95a_plant(), f0k95a_011_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f0k95a_plant(), f0k95a_011_at0()}, B.Live{f0k95a_plant(), f0k95a_011_at45()}, f0k95a_011_stage0(), f0k95a_011_from45())

def f0k95a_011_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}, +h8: {Open.half(Open.rot(e8)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95a_plant(), f0k95a_011_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), False{}, h0) : {Blank.e_Live(Canon.fresh(f0k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95a_plant(), f0k95a_start(_, Open.turned(True{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f0k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95a_plant(), f0k95a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e8), True{}, h8) : {Blank.e_Live(Canon.fresh(f0k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95a_plant(), f0k95a_start(Blank.e_Cell(B.flips_of(Open.rot(e0))), Blank.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f0k95a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k95a_011_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f0k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k95a_011_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.open_sure(f0k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f0k95a_plant(), f0k95a_011_at0()}, f0k95a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k95a_011_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f0k95a_011_from0())

def f3k95a_011_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}, +h8: {OpenT.half(Open.rot(e8)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k95a_plant(), f0k95a_011_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), False{}, h0) : {BlankN.e_Live(Canon.fresh(f3k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k95a_plant()), f3k95a_start(_, OpenT.turned(True{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f3k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k95a_plant()), f3k95a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e8), True{}, h8) : {BlankN.e_Live(Canon.fresh(f3k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k95a_plant()), f3k95a_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))), BlankN.e_Cell(B.flips_of(Open.rot(e7))), _)} : B.Live}
  f3k95a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k95a_011_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f3k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k95a_011_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8):
  Sure.turned_sure(f3k95a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f0k95a_plant(), f0k95a_011_at0()}, f3k95a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k95a_flat(), f3k95a_011_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0, h7, h8), f0k95a_011_from0())

# ==== f0k95b: F0 K95 47 B GateUnder-End-Sort6-Inert-GateUnder-Link ====

def f0k95b_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, True{}, B.bool_at(o, 4n), B.bool_at(o, 5n), True{}, B.bool_at(o, 7n), True{}, True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f0k95b_plant() -> B.Plant:
  B.Plant{[B.Fixed{}, B.Span{True{}, True{}, Some{B.Way{8n, Game.West{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{7n, Game.South{}}, B.Way{13n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{7n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{5n, Game.East{}}, B.Way{6n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{6n}, Some{8n}, Some{9n}, Some{12n}}}, B.Gate{B.Invert{}, Some{M.Coal{}}, B.Four{Some{7n}, Some{0n}, Some{3n}, Some{10n}}}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{2n}, Some{1n}, Some{5n}, Some{11n}}}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, True{}}, [B.Way{4n, Game.South{}}, B.Way{6n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Track{43003360, False{}, Game.North{}, Some{5n}, False{}}, B.Track{43003360, False{}, Game.North{}, Some{7n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.North{}, 15n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f0k95b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Node{}, 7n, 1n, e0), Open.phase(8n, 1n, Some{Game.Link{2n, 1n}}, e1), Open.tile(B.Smelter{}, 9n, 0n, e2), Open.tile(B.Smelter{}, 5n, 0n, e3), Open.tile(B.Underflow{}, 2n, 0n, e4), Open.picks(B.Inverted{}, 7n, 0n, Some{M.Coal{}}, e5), Open.tile(B.Smelter{}, 3n, 0n, e6), Open.tile(B.Underflow{}, 8n, 0n, e7), Open.phase(2n, 1n, None{}, e8), Open.tile(B.Smelter{}, 0n, 0n, e9)]}, [P.Inlet{7n, 0n, Game.South{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}, P.Outlet{8n, 1n, Game.North{}}], [Game.Link{7n, 1n}]}

def f0k95b_start(+c4: B.Cell, +c5: B.Cell, +c7: B.Cell) -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c4, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, c7, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f0k95b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k95b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95b_plant(), f0k95b_start(Blank.e_Cell(B.flips_of(Open.rot(e4))), Blank.e_Cell(B.flips_of(Open.rot(e5))), Blank.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f3k95b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Node{}, 1n, 3n, e0), Open.phase(1n, 2n, Some{Game.Link{1n, 8n}}, e1), Open.tile(B.Smelter{}, 0n, 0n, e2), Open.tile(B.Smelter{}, 0n, 4n, e3), Open.tile(B.Underflow{}, 0n, 8n, e4), Open.picks(B.Inverted{}, 0n, 3n, Some{M.Coal{}}, e5), Open.tile(B.Smelter{}, 0n, 6n, e6), Open.tile(B.Underflow{}, 0n, 2n, e7), Open.phase(1n, 8n, None{}, e8), Open.tile(B.Smelter{}, 0n, 9n, e9)]}, [P.Inlet{0n, 3n, Game.West{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}, P.Outlet{1n, 2n, Game.East{}}], [Game.Link{1n, 3n}]}

def f3k95b_start(+c4: B.Cell, +c5: B.Cell, +c7: B.Cell) -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c4, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, c7, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f3k95b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k95b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k95b_plant()), f3k95b_start(BlankN.e_Cell(B.flips_of(Open.rot(e4))), BlankN.e_Cell(B.flips_of(Open.rot(e5))), BlankN.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f0k95b_flat() -> M.Yes(Turn.flat_plant(f0k95b_plant())):
  {==}

# ---- f0k95b_100: a leak after 246 ticks. e4 at 2, 0 starts with True{}, e5 at 7, 0 starts with False{}, e7 at 8, 0 starts with False{} ----

def f0k95b_100_at0() -> B.State:
  f0k95b_start(Open.turned(True{}), Open.turned(False{}), Open.turned(False{}))

def f0k95b_100_at45() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{3n, 3n, 0n, 16, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k95b_100_at90() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Smelt{6n, 5n, 0n, 21, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 375809696}, 375809696, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 30n], 10n, True{}, False{}}

def f0k95b_100_at135() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{9n, 8n, 0n, 26, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{8n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 469762176}, 469762176, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k95b_100_at180() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 10n, 0n, 31, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{10n, 4n, 0n, 14, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 1n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [0n, 0n], 0n, True{}, False{}}

def f0k95b_100_at225() -> B.State:
  B.State{[B.Still{}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 10n, 0n, 36, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 2n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 7n, 0n, 19, 1n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Coal{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [15n, 15n], 5n, True{}, False{}}

def f0k95b_100_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 21n, B.Live{f0k95b_plant(), f0k95b_100_at225()}))):
  {==}

def f0k95b_100_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95b_plant(), f0k95b_100_at180()}) == B.Live{f0k95b_plant(), f0k95b_100_at225()} : B.Live}:
  {==}

def f0k95b_100_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 21n), B.Live{f0k95b_plant(), f0k95b_100_at180()}))):
  Open.onward(45n, 21n, B.Live{f0k95b_plant(), f0k95b_100_at180()}, B.Live{f0k95b_plant(), f0k95b_100_at225()}, f0k95b_100_stage180(), f0k95b_100_from225())

def f0k95b_100_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95b_plant(), f0k95b_100_at135()}) == B.Live{f0k95b_plant(), f0k95b_100_at180()} : B.Live}:
  {==}

def f0k95b_100_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 21n)), B.Live{f0k95b_plant(), f0k95b_100_at135()}))):
  Open.onward(45n, Nat.add(45n, 21n), B.Live{f0k95b_plant(), f0k95b_100_at135()}, B.Live{f0k95b_plant(), f0k95b_100_at180()}, f0k95b_100_stage135(), f0k95b_100_from180())

def f0k95b_100_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95b_plant(), f0k95b_100_at90()}) == B.Live{f0k95b_plant(), f0k95b_100_at135()} : B.Live}:
  {==}

def f0k95b_100_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))), B.Live{f0k95b_plant(), f0k95b_100_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 21n)), B.Live{f0k95b_plant(), f0k95b_100_at90()}, B.Live{f0k95b_plant(), f0k95b_100_at135()}, f0k95b_100_stage90(), f0k95b_100_from135())

def f0k95b_100_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95b_plant(), f0k95b_100_at45()}) == B.Live{f0k95b_plant(), f0k95b_100_at90()} : B.Live}:
  {==}

def f0k95b_100_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n)))), B.Live{f0k95b_plant(), f0k95b_100_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))), B.Live{f0k95b_plant(), f0k95b_100_at45()}, B.Live{f0k95b_plant(), f0k95b_100_at90()}, f0k95b_100_stage45(), f0k95b_100_from90())

def f0k95b_100_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95b_plant(), f0k95b_100_at0()}) == B.Live{f0k95b_plant(), f0k95b_100_at45()} : B.Live}:
  {==}

def f0k95b_100_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k95b_plant(), f0k95b_100_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n)))), B.Live{f0k95b_plant(), f0k95b_100_at0()}, B.Live{f0k95b_plant(), f0k95b_100_at45()}, f0k95b_100_stage0(), f0k95b_100_from45())

def f0k95b_100_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95b_plant(), f0k95b_100_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f0k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95b_plant(), f0k95b_start(_, Open.turned(False{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f0k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95b_plant(), f0k95b_start(Blank.e_Cell(B.flips_of(Open.rot(e4))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f0k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95b_plant(), f0k95b_start(Blank.e_Cell(B.flips_of(Open.rot(e4))), Blank.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f0k95b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k95b_100_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  for +h5: {Open.half(Open.rot(e5)) == False{} : Bool}
  for +h7: {Open.half(Open.rot(e7)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), Canon.fresh(f0k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k95b_100_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4, h5, h7):
  Sure.open_sure(f0k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k95b_plant(), f0k95b_100_at0()}, f0k95b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k95b_100_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4, h5, h7), f0k95b_100_from0())

def f3k95b_100_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k95b_plant(), f0k95b_100_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f3k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k95b_plant()), f3k95b_start(_, OpenT.turned(False{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f3k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k95b_plant()), f3k95b_start(BlankN.e_Cell(B.flips_of(Open.rot(e4))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f3k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k95b_plant()), f3k95b_start(BlankN.e_Cell(B.flips_of(Open.rot(e4))), BlankN.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f3k95b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k95b_100_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  for +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}
  for +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), Canon.fresh(f3k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k95b_100_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4, h5, h7):
  Sure.turned_sure(f3k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k95b_plant(), f0k95b_100_at0()}, f3k95b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k95b_flat(), f3k95b_100_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4, h5, h7), f0k95b_100_from0())

# ---- f0k95b_101: a leak after 246 ticks. e4 at 2, 0 starts with True{}, e5 at 7, 0 starts with False{}, e7 at 8, 0 starts with True{} ----

def f0k95b_101_at0() -> B.State:
  f0k95b_start(Open.turned(True{}), Open.turned(False{}), Open.turned(True{}))

def f0k95b_101_at45() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{3n, 3n, 0n, 16, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k95b_101_at90() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Smelt{6n, 5n, 0n, 21, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 375809696}, 375809696, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 30n], 10n, True{}, False{}}

def f0k95b_101_at135() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{9n, 8n, 0n, 26, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{8n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 469762176}, 469762176, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k95b_101_at180() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 10n, 0n, 31, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{10n, 4n, 0n, 14, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 1n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [0n, 0n], 0n, True{}, False{}}

def f0k95b_101_at225() -> B.State:
  B.State{[B.Still{}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 10n, 0n, 36, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 2n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 7n, 0n, 19, 1n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Coal{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [15n, 15n], 5n, True{}, False{}}

def f0k95b_101_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 21n, B.Live{f0k95b_plant(), f0k95b_101_at225()}))):
  {==}

def f0k95b_101_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95b_plant(), f0k95b_101_at180()}) == B.Live{f0k95b_plant(), f0k95b_101_at225()} : B.Live}:
  {==}

def f0k95b_101_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 21n), B.Live{f0k95b_plant(), f0k95b_101_at180()}))):
  Open.onward(45n, 21n, B.Live{f0k95b_plant(), f0k95b_101_at180()}, B.Live{f0k95b_plant(), f0k95b_101_at225()}, f0k95b_101_stage180(), f0k95b_101_from225())

def f0k95b_101_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95b_plant(), f0k95b_101_at135()}) == B.Live{f0k95b_plant(), f0k95b_101_at180()} : B.Live}:
  {==}

def f0k95b_101_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 21n)), B.Live{f0k95b_plant(), f0k95b_101_at135()}))):
  Open.onward(45n, Nat.add(45n, 21n), B.Live{f0k95b_plant(), f0k95b_101_at135()}, B.Live{f0k95b_plant(), f0k95b_101_at180()}, f0k95b_101_stage135(), f0k95b_101_from180())

def f0k95b_101_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95b_plant(), f0k95b_101_at90()}) == B.Live{f0k95b_plant(), f0k95b_101_at135()} : B.Live}:
  {==}

def f0k95b_101_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))), B.Live{f0k95b_plant(), f0k95b_101_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 21n)), B.Live{f0k95b_plant(), f0k95b_101_at90()}, B.Live{f0k95b_plant(), f0k95b_101_at135()}, f0k95b_101_stage90(), f0k95b_101_from135())

def f0k95b_101_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95b_plant(), f0k95b_101_at45()}) == B.Live{f0k95b_plant(), f0k95b_101_at90()} : B.Live}:
  {==}

def f0k95b_101_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n)))), B.Live{f0k95b_plant(), f0k95b_101_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))), B.Live{f0k95b_plant(), f0k95b_101_at45()}, B.Live{f0k95b_plant(), f0k95b_101_at90()}, f0k95b_101_stage45(), f0k95b_101_from90())

def f0k95b_101_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95b_plant(), f0k95b_101_at0()}) == B.Live{f0k95b_plant(), f0k95b_101_at45()} : B.Live}:
  {==}

def f0k95b_101_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k95b_plant(), f0k95b_101_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n)))), B.Live{f0k95b_plant(), f0k95b_101_at0()}, B.Live{f0k95b_plant(), f0k95b_101_at45()}, f0k95b_101_stage0(), f0k95b_101_from45())

def f0k95b_101_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95b_plant(), f0k95b_101_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f0k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95b_plant(), f0k95b_start(_, Open.turned(False{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f0k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95b_plant(), f0k95b_start(Blank.e_Cell(B.flips_of(Open.rot(e4))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f0k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95b_plant(), f0k95b_start(Blank.e_Cell(B.flips_of(Open.rot(e4))), Blank.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f0k95b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k95b_101_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  for +h5: {Open.half(Open.rot(e5)) == False{} : Bool}
  for +h7: {Open.half(Open.rot(e7)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), Canon.fresh(f0k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k95b_101_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4, h5, h7):
  Sure.open_sure(f0k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k95b_plant(), f0k95b_101_at0()}, f0k95b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k95b_101_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4, h5, h7), f0k95b_101_from0())

def f3k95b_101_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k95b_plant(), f0k95b_101_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f3k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k95b_plant()), f3k95b_start(_, OpenT.turned(False{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f3k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k95b_plant()), f3k95b_start(BlankN.e_Cell(B.flips_of(Open.rot(e4))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f3k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k95b_plant()), f3k95b_start(BlankN.e_Cell(B.flips_of(Open.rot(e4))), BlankN.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f3k95b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k95b_101_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  for +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}
  for +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), Canon.fresh(f3k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k95b_101_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4, h5, h7):
  Sure.turned_sure(f3k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k95b_plant(), f0k95b_101_at0()}, f3k95b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k95b_flat(), f3k95b_101_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4, h5, h7), f0k95b_101_from0())

# ---- f0k95b_110: a leak after 246 ticks. e4 at 2, 0 starts with True{}, e5 at 7, 0 starts with True{}, e7 at 8, 0 starts with False{} ----

def f0k95b_110_at0() -> B.State:
  f0k95b_start(Open.turned(True{}), Open.turned(True{}), Open.turned(False{}))

def f0k95b_110_at45() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{3n, 3n, 0n, 16, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k95b_110_at90() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Smelt{6n, 5n, 0n, 21, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 375809696}, 375809696, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 30n], 10n, True{}, False{}}

def f0k95b_110_at135() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{9n, 8n, 0n, 26, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 469762176}, 469762176, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k95b_110_at180() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 10n, 0n, 31, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{10n, 4n, 0n, 14, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 1n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [0n, 0n], 0n, True{}, False{}}

def f0k95b_110_at225() -> B.State:
  B.State{[B.Still{}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 10n, 0n, 36, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 2n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 7n, 0n, 19, 1n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Coal{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [15n, 15n], 5n, True{}, False{}}

def f0k95b_110_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 21n, B.Live{f0k95b_plant(), f0k95b_110_at225()}))):
  {==}

def f0k95b_110_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95b_plant(), f0k95b_110_at180()}) == B.Live{f0k95b_plant(), f0k95b_110_at225()} : B.Live}:
  {==}

def f0k95b_110_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 21n), B.Live{f0k95b_plant(), f0k95b_110_at180()}))):
  Open.onward(45n, 21n, B.Live{f0k95b_plant(), f0k95b_110_at180()}, B.Live{f0k95b_plant(), f0k95b_110_at225()}, f0k95b_110_stage180(), f0k95b_110_from225())

def f0k95b_110_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95b_plant(), f0k95b_110_at135()}) == B.Live{f0k95b_plant(), f0k95b_110_at180()} : B.Live}:
  {==}

def f0k95b_110_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 21n)), B.Live{f0k95b_plant(), f0k95b_110_at135()}))):
  Open.onward(45n, Nat.add(45n, 21n), B.Live{f0k95b_plant(), f0k95b_110_at135()}, B.Live{f0k95b_plant(), f0k95b_110_at180()}, f0k95b_110_stage135(), f0k95b_110_from180())

def f0k95b_110_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95b_plant(), f0k95b_110_at90()}) == B.Live{f0k95b_plant(), f0k95b_110_at135()} : B.Live}:
  {==}

def f0k95b_110_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))), B.Live{f0k95b_plant(), f0k95b_110_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 21n)), B.Live{f0k95b_plant(), f0k95b_110_at90()}, B.Live{f0k95b_plant(), f0k95b_110_at135()}, f0k95b_110_stage90(), f0k95b_110_from135())

def f0k95b_110_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95b_plant(), f0k95b_110_at45()}) == B.Live{f0k95b_plant(), f0k95b_110_at90()} : B.Live}:
  {==}

def f0k95b_110_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n)))), B.Live{f0k95b_plant(), f0k95b_110_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))), B.Live{f0k95b_plant(), f0k95b_110_at45()}, B.Live{f0k95b_plant(), f0k95b_110_at90()}, f0k95b_110_stage45(), f0k95b_110_from90())

def f0k95b_110_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95b_plant(), f0k95b_110_at0()}) == B.Live{f0k95b_plant(), f0k95b_110_at45()} : B.Live}:
  {==}

def f0k95b_110_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k95b_plant(), f0k95b_110_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n)))), B.Live{f0k95b_plant(), f0k95b_110_at0()}, B.Live{f0k95b_plant(), f0k95b_110_at45()}, f0k95b_110_stage0(), f0k95b_110_from45())

def f0k95b_110_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95b_plant(), f0k95b_110_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f0k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95b_plant(), f0k95b_start(_, Open.turned(True{}), Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95b_plant(), f0k95b_start(Blank.e_Cell(B.flips_of(Open.rot(e4))), _, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f0k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95b_plant(), f0k95b_start(Blank.e_Cell(B.flips_of(Open.rot(e4))), Blank.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f0k95b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k95b_110_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  for +h5: {Open.half(Open.rot(e5)) == True{} : Bool}
  for +h7: {Open.half(Open.rot(e7)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), Canon.fresh(f0k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k95b_110_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4, h5, h7):
  Sure.open_sure(f0k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k95b_plant(), f0k95b_110_at0()}, f0k95b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k95b_110_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4, h5, h7), f0k95b_110_from0())

def f3k95b_110_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k95b_plant(), f0k95b_110_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f3k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k95b_plant()), f3k95b_start(_, OpenT.turned(True{}), OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k95b_plant()), f3k95b_start(BlankN.e_Cell(B.flips_of(Open.rot(e4))), _, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f3k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k95b_plant()), f3k95b_start(BlankN.e_Cell(B.flips_of(Open.rot(e4))), BlankN.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f3k95b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k95b_110_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  for +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}
  for +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), Canon.fresh(f3k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k95b_110_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4, h5, h7):
  Sure.turned_sure(f3k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k95b_plant(), f0k95b_110_at0()}, f3k95b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k95b_flat(), f3k95b_110_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4, h5, h7), f0k95b_110_from0())

# ---- f0k95b_111: a leak after 246 ticks. e4 at 2, 0 starts with True{}, e5 at 7, 0 starts with True{}, e7 at 8, 0 starts with True{} ----

def f0k95b_111_at0() -> B.State:
  f0k95b_start(Open.turned(True{}), Open.turned(True{}), Open.turned(True{}))

def f0k95b_111_at45() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{3n, 3n, 0n, 16, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 15n], 5n, True{}, False{}}

def f0k95b_111_at90() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 1n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Smelt{6n, 5n, 0n, 21, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 387030240, M.Coal{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Silicon{}, 375809696}, 375809696, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [30n, 30n], 10n, True{}, False{}}

def f0k95b_111_at135() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{9n, 8n, 0n, 26, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 469762176}, 469762176, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [45n, 45n], 15n, True{}, False{}}

def f0k95b_111_at180() -> B.State:
  B.State{[B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 10n, 0n, 31, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{7n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{10n, 4n, 0n, 14, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 1n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [0n, 0n], 0n, True{}, False{}}

def f0k95b_111_at225() -> B.State:
  B.State{[B.Still{}, B.Stock{1n, 1n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 10n, 0n, 36, 2n}, B.Flips{False{}, True{}, False{}, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 2n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{10n, 7n, 0n, 19, 1n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Coal{}, 150323856}, 150323856, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [1n, 2n, 3n, 6n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [15n, 15n], 5n, True{}, False{}}

def f0k95b_111_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 21n, B.Live{f0k95b_plant(), f0k95b_111_at225()}))):
  {==}

def f0k95b_111_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95b_plant(), f0k95b_111_at180()}) == B.Live{f0k95b_plant(), f0k95b_111_at225()} : B.Live}:
  {==}

def f0k95b_111_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 21n), B.Live{f0k95b_plant(), f0k95b_111_at180()}))):
  Open.onward(45n, 21n, B.Live{f0k95b_plant(), f0k95b_111_at180()}, B.Live{f0k95b_plant(), f0k95b_111_at225()}, f0k95b_111_stage180(), f0k95b_111_from225())

def f0k95b_111_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95b_plant(), f0k95b_111_at135()}) == B.Live{f0k95b_plant(), f0k95b_111_at180()} : B.Live}:
  {==}

def f0k95b_111_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 21n)), B.Live{f0k95b_plant(), f0k95b_111_at135()}))):
  Open.onward(45n, Nat.add(45n, 21n), B.Live{f0k95b_plant(), f0k95b_111_at135()}, B.Live{f0k95b_plant(), f0k95b_111_at180()}, f0k95b_111_stage135(), f0k95b_111_from180())

def f0k95b_111_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95b_plant(), f0k95b_111_at90()}) == B.Live{f0k95b_plant(), f0k95b_111_at135()} : B.Live}:
  {==}

def f0k95b_111_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))), B.Live{f0k95b_plant(), f0k95b_111_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 21n)), B.Live{f0k95b_plant(), f0k95b_111_at90()}, B.Live{f0k95b_plant(), f0k95b_111_at135()}, f0k95b_111_stage90(), f0k95b_111_from135())

def f0k95b_111_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95b_plant(), f0k95b_111_at45()}) == B.Live{f0k95b_plant(), f0k95b_111_at90()} : B.Live}:
  {==}

def f0k95b_111_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n)))), B.Live{f0k95b_plant(), f0k95b_111_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))), B.Live{f0k95b_plant(), f0k95b_111_at45()}, B.Live{f0k95b_plant(), f0k95b_111_at90()}, f0k95b_111_stage45(), f0k95b_111_from90())

def f0k95b_111_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k95b_plant(), f0k95b_111_at0()}) == B.Live{f0k95b_plant(), f0k95b_111_at45()} : B.Live}:
  {==}

def f0k95b_111_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k95b_plant(), f0k95b_111_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n)))), B.Live{f0k95b_plant(), f0k95b_111_at0()}, B.Live{f0k95b_plant(), f0k95b_111_at45()}, f0k95b_111_stage0(), f0k95b_111_from45())

def f0k95b_111_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95b_plant(), f0k95b_111_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f0k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95b_plant(), f0k95b_start(_, Open.turned(True{}), Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95b_plant(), f0k95b_start(Blank.e_Cell(B.flips_of(Open.rot(e4))), _, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f0k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k95b_plant(), f0k95b_start(Blank.e_Cell(B.flips_of(Open.rot(e4))), Blank.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f0k95b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k95b_111_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  for +h5: {Open.half(Open.rot(e5)) == True{} : Bool}
  for +h7: {Open.half(Open.rot(e7)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), Canon.fresh(f0k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k95b_111_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4, h5, h7):
  Sure.open_sure(f0k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k95b_plant(), f0k95b_111_at0()}, f0k95b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k95b_111_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4, h5, h7), f0k95b_111_from0())

def f3k95b_111_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k95b_plant(), f0k95b_111_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f3k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k95b_plant()), f3k95b_start(_, OpenT.turned(True{}), OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k95b_plant()), f3k95b_start(BlankN.e_Cell(B.flips_of(Open.rot(e4))), _, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f3k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k95b_plant()), f3k95b_start(BlankN.e_Cell(B.flips_of(Open.rot(e4))), BlankN.e_Cell(B.flips_of(Open.rot(e5))), _)} : B.Live}
  f3k95b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k95b_111_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  for +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}
  for +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), Canon.fresh(f3k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k95b_111_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4, h5, h7):
  Sure.turned_sure(f3k95b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k95b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 21n))))), B.Live{f0k95b_plant(), f0k95b_111_at0()}, f3k95b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k95b_flat(), f3k95b_111_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4, h5, h7), f0k95b_111_from0())

# ==== f0k96a: F0 K96 48 C End-GateUnder-Inert-Unl-Link-Unl ====

def f0k96a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), B.bool_at(o, 1n), True{}, True{}, True{}, B.bool_at(o, 5n), True{}, True{}, True{}, B.bool_at(o, 9n), True{}, True{}, B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k96a_plant() -> B.Plant:
  B.Plant{[B.Fixed{}, B.Gate{B.Under{}, None{}, B.Four{Some{6n}, Some{12n}, Some{4n}, Some{8n}}}, B.Oven{True{}, 1, 40, [B.Way{7n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{5n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Lifter{None{}, 11, 60}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{1n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{8n, Game.West{}}}, B.Sides{True{}, True{}, True{}, False{}}, [B.Way{2n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{9n, Game.North{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, False{}}, [B.Way{1n, Game.North{}}, B.Way{4n, Game.West{}}, B.Way{6n, Game.East{}}]}, B.Lifter{None{}, 11, 60}, B.Span{True{}, True{}, Some{B.Way{8n, Game.North{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.South{}}]}, B.Span{True{}, True{}, Some{B.Way{7n, Game.North{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.South{}}]}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Coal{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Sand{}, Rate.Rate{30n, 59n}}]}

def f0k96a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Node{}, 5n, 0n, e0), Open.tile(B.Underflow{}, 2n, 1n, e1), Open.tile(B.Smelter{}, 9n, 0n, e2), Open.tile(B.Smelter{}, 6n, 0n, e3), Open.tile(B.Smelter{}, 0n, 0n, e4), Open.picks(B.Unloader{}, 5n, 1n, None{}, e5), Open.tile(B.Smelter{}, 3n, 0n, e6), Open.phase(8n, 0n, Some{Game.Link{2n, 0n}}, e7), Open.phase(2n, 0n, None{}, e8), Open.picks(B.Unloader{}, 8n, 1n, None{}, e9)]}, [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, Rate.Rate{30n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Sand{}, Rate.Rate{30n, 0n}}], [P.Outlet{2n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}

def f0k96a_start(+c1: B.Cell) -> B.State:
  B.State{[B.Still{}, c1, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.South{}, 0n}, B.Partner{3n, Game.East{}, 0n}, B.Partner{6n, Game.West{}, 0n}]}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{2n, Game.East{}, 0n}, B.Partner{3n, Game.West{}, 0n}, B.Partner{7n, Game.South{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k96a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k96a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k96a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k96a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k96a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k96a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k96a_plant(), f0k96a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))))} : B.Live}:
  {==}

def f3k96a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Node{}, 0n, 5n, e0), Open.tile(B.Underflow{}, 1n, 8n, e1), Open.tile(B.Smelter{}, 0n, 0n, e2), Open.tile(B.Smelter{}, 0n, 3n, e3), Open.tile(B.Smelter{}, 0n, 9n, e4), Open.picks(B.Unloader{}, 1n, 5n, None{}, e5), Open.tile(B.Smelter{}, 0n, 6n, e6), Open.phase(0n, 2n, Some{Game.Link{0n, 8n}}, e7), Open.phase(0n, 8n, None{}, e8), Open.picks(B.Unloader{}, 1n, 2n, None{}, e9)]}, [P.Inlet{0n, 8n, Game.West{}, M.Coal{}, Rate.Rate{30n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Sand{}, Rate.Rate{30n, 0n}}], [P.Outlet{1n, 8n, Game.East{}}], [Game.Link{0n, 5n}]}

def f3k96a_start(+c1: B.Cell) -> B.State:
  B.State{[B.Still{}, c1, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.West{}, 0n}, B.Partner{3n, Game.South{}, 0n}, B.Partner{6n, Game.North{}, 0n}]}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{2n, Game.South{}, 0n}, B.Partner{3n, Game.North{}, 0n}, B.Partner{7n, Game.West{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k96a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k96a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k96a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k96a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k96a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k96a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k96a_plant()), f3k96a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))))} : B.Live}:
  {==}

def f0k96a_flat() -> M.Yes(Turn.flat_plant(f0k96a_plant())):
  {==}

# ---- f0k96a_0: a leak after 74 ticks. e1 at 2, 1 starts with False{} ----

def f0k96a_0_at0() -> B.State:
  f0k96a_start(Open.turned(False{}))

def f0k96a_0_at45() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{10n, 10n, 0n, 38, 0n}, B.Lift{9, M.Sand{}, [B.Partner{3n, Game.East{}, 0n}, B.Partner{0n, Game.South{}, 2n}, B.Partner{6n, Game.West{}, 0n}]}, B.Smelt{10n, 4n, 0n, 8, 0n}, B.Stock{7n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Lift{9, M.Sand{}, [B.Partner{7n, Game.South{}, 0n}, B.Partner{2n, Game.East{}, 2n}, B.Partner{3n, Game.West{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k96a_0_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 29n, B.Live{f0k96a_plant(), f0k96a_0_at45()}))):
  {==}

def f0k96a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k96a_plant(), f0k96a_0_at0()}) == B.Live{f0k96a_plant(), f0k96a_0_at45()} : B.Live}:
  {==}

def f0k96a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 29n), B.Live{f0k96a_plant(), f0k96a_0_at0()}))):
  Open.onward(45n, 29n, B.Live{f0k96a_plant(), f0k96a_0_at0()}, B.Live{f0k96a_plant(), f0k96a_0_at45()}, f0k96a_0_stage0(), f0k96a_0_from45())

def f0k96a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k96a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k96a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k96a_plant(), f0k96a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f0k96a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k96a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k96a_plant(), f0k96a_start(_)} : B.Live}
  f0k96a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k96a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f0k96a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k96a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k96a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1):
  Sure.open_sure(f0k96a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k96a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k96a_plant(), f0k96a_0_at0()}, f0k96a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k96a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1), f0k96a_0_from0())

def f3k96a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k96a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k96a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k96a_plant(), f0k96a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f3k96a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k96a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k96a_plant()), f3k96a_start(_)} : B.Live}
  f3k96a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k96a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f3k96a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k96a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k96a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1):
  Sure.turned_sure(f3k96a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k96a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k96a_plant(), f0k96a_0_at0()}, f3k96a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k96a_flat(), f3k96a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1), f0k96a_0_from0())

# ---- f0k96a_1: a leak after 74 ticks. e1 at 2, 1 starts with True{} ----

def f0k96a_1_at0() -> B.State:
  f0k96a_start(Open.turned(True{}))

def f0k96a_1_at45() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{10n, 10n, 0n, 38, 0n}, B.Lift{9, M.Sand{}, [B.Partner{3n, Game.East{}, 0n}, B.Partner{0n, Game.South{}, 2n}, B.Partner{6n, Game.West{}, 0n}]}, B.Smelt{10n, 4n, 0n, 8, 0n}, B.Stock{7n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Lift{9, M.Sand{}, [B.Partner{7n, Game.South{}, 0n}, B.Partner{2n, Game.East{}, 2n}, B.Partner{3n, Game.West{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k96a_1_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 29n, B.Live{f0k96a_plant(), f0k96a_1_at45()}))):
  {==}

def f0k96a_1_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k96a_plant(), f0k96a_1_at0()}) == B.Live{f0k96a_plant(), f0k96a_1_at45()} : B.Live}:
  {==}

def f0k96a_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 29n), B.Live{f0k96a_plant(), f0k96a_1_at0()}))):
  Open.onward(45n, 29n, B.Live{f0k96a_plant(), f0k96a_1_at0()}, B.Live{f0k96a_plant(), f0k96a_1_at45()}, f0k96a_1_stage0(), f0k96a_1_from45())

def f0k96a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k96a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k96a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k96a_plant(), f0k96a_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f0k96a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k96a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k96a_plant(), f0k96a_start(_)} : B.Live}
  f0k96a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k96a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f0k96a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k96a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k96a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1):
  Sure.open_sure(f0k96a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k96a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k96a_plant(), f0k96a_1_at0()}, f0k96a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k96a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1), f0k96a_1_from0())

def f3k96a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k96a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k96a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k96a_plant(), f0k96a_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f3k96a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k96a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k96a_plant()), f3k96a_start(_)} : B.Live}
  f3k96a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k96a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f3k96a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k96a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k96a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1):
  Sure.turned_sure(f3k96a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k96a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k96a_plant(), f0k96a_1_at0()}, f3k96a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k96a_flat(), f3k96a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1), f0k96a_1_from0())

# ==== f0k97a: F0 K97 49 C End-GateUnder-Inert-Unl-Link-Unl ====

def f0k97a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, True{}, True{}, True{}, True{}, B.bool_at(o, 5n), B.bool_at(o, 6n), True{}, B.bool_at(o, 8n), B.bool_at(o, 9n), True{}, True{}, B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k97a_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{5n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{7n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, False{}}, [B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{1n}, Some{12n}, Some{0n}, Some{4n}}}, B.Lifter{None{}, 11, 60}, B.Span{True{}, True{}, Some{B.Way{4n, Game.West{}}}, B.Sides{True{}, True{}, True{}, False{}}, [B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{8n, Game.North{}}]}, B.Lifter{None{}, 11, 60}, B.Fixed{}, B.Span{True{}, True{}, Some{B.Way{4n, Game.North{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.South{}}]}, B.Span{True{}, True{}, Some{B.Way{7n, Game.North{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.South{}}]}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Sand{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{30n, 59n}}]}

def f0k97a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 0n, e0), Open.tile(B.Smelter{}, 3n, 0n, e1), Open.tile(B.Smelter{}, 6n, 0n, e2), Open.tile(B.Smelter{}, 9n, 0n, e3), Open.phase(2n, 0n, None{}, e4), Open.tile(B.Underflow{}, 2n, 1n, e5), Open.picks(B.Unloader{}, 5n, 1n, None{}, e6), Open.phase(8n, 0n, Some{Game.Link{2n, 0n}}, e7), Open.picks(B.Unloader{}, 8n, 1n, None{}, e8), Open.tile(B.Node{}, 5n, 0n, e9)]}, [P.Inlet{2n, 0n, Game.South{}, M.Sand{}, Rate.Rate{30n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Coal{}, Rate.Rate{30n, 0n}}], [P.Outlet{2n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}

def f0k97a_start(+c5: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c5, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.West{}, 0n}, B.Partner{2n, Game.East{}, 0n}, B.Partner{9n, Game.South{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{2n, Game.West{}, 0n}, B.Partner{3n, Game.East{}, 0n}, B.Partner{7n, Game.South{}, 0n}]}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k97a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k97a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k97a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k97a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k97a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k97a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k97a_plant(), f0k97a_start(Blank.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f3k97a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 9n, e0), Open.tile(B.Smelter{}, 0n, 6n, e1), Open.tile(B.Smelter{}, 0n, 3n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.phase(0n, 8n, None{}, e4), Open.tile(B.Underflow{}, 1n, 8n, e5), Open.picks(B.Unloader{}, 1n, 5n, None{}, e6), Open.phase(0n, 2n, Some{Game.Link{0n, 8n}}, e7), Open.picks(B.Unloader{}, 1n, 2n, None{}, e8), Open.tile(B.Node{}, 0n, 5n, e9)]}, [P.Inlet{0n, 8n, Game.West{}, M.Sand{}, Rate.Rate{30n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Coal{}, Rate.Rate{30n, 0n}}], [P.Outlet{1n, 8n, Game.East{}}], [Game.Link{0n, 5n}]}

def f3k97a_start(+c5: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c5, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.North{}, 0n}, B.Partner{2n, Game.South{}, 0n}, B.Partner{9n, Game.West{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{2n, Game.North{}, 0n}, B.Partner{3n, Game.South{}, 0n}, B.Partner{7n, Game.West{}, 0n}]}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k97a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k97a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k97a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k97a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k97a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k97a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k97a_plant()), f3k97a_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f0k97a_flat() -> M.Yes(Turn.flat_plant(f0k97a_plant())):
  {==}

# ---- f0k97a_0: a leak after 74 ticks. e5 at 2, 1 starts with False{} ----

def f0k97a_0_at0() -> B.State:
  f0k97a_start(Open.turned(False{}))

def f0k97a_0_at45() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 38, 0n}, B.Smelt{4n, 10n, 0n, 8, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Stock{1n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Lift{58, M.Sand{}, [B.Partner{2n, Game.East{}, 0n}, B.Partner{9n, Game.South{}, 2n}, B.Partner{1n, Game.West{}, 0n}]}, B.Stock{0n, 6n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Lift{58, M.Sand{}, [B.Partner{7n, Game.South{}, 0n}, B.Partner{3n, Game.East{}, 2n}, B.Partner{2n, Game.West{}, 0n}]}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k97a_0_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 29n, B.Live{f0k97a_plant(), f0k97a_0_at45()}))):
  {==}

def f0k97a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k97a_plant(), f0k97a_0_at0()}) == B.Live{f0k97a_plant(), f0k97a_0_at45()} : B.Live}:
  {==}

def f0k97a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 29n), B.Live{f0k97a_plant(), f0k97a_0_at0()}))):
  Open.onward(45n, 29n, B.Live{f0k97a_plant(), f0k97a_0_at0()}, B.Live{f0k97a_plant(), f0k97a_0_at45()}, f0k97a_0_stage0(), f0k97a_0_from45())

def f0k97a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k97a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k97a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k97a_plant(), f0k97a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f0k97a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k97a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k97a_plant(), f0k97a_start(_)} : B.Live}
  f0k97a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k97a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f0k97a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k97a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k97a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.open_sure(f0k97a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k97a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k97a_plant(), f0k97a_0_at0()}, f0k97a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k97a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k97a_0_from0())

def f3k97a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k97a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k97a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k97a_plant(), f0k97a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f3k97a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k97a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k97a_plant()), f3k97a_start(_)} : B.Live}
  f3k97a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k97a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f3k97a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k97a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k97a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.turned_sure(f3k97a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k97a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k97a_plant(), f0k97a_0_at0()}, f3k97a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k97a_flat(), f3k97a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k97a_0_from0())

# ---- f0k97a_1: a leak after 74 ticks. e5 at 2, 1 starts with True{} ----

def f0k97a_1_at0() -> B.State:
  f0k97a_start(Open.turned(True{}))

def f0k97a_1_at45() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 38, 0n}, B.Smelt{4n, 10n, 0n, 8, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Stock{1n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Lift{58, M.Sand{}, [B.Partner{2n, Game.East{}, 0n}, B.Partner{9n, Game.South{}, 2n}, B.Partner{1n, Game.West{}, 0n}]}, B.Stock{0n, 6n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Lift{58, M.Sand{}, [B.Partner{7n, Game.South{}, 0n}, B.Partner{3n, Game.East{}, 2n}, B.Partner{2n, Game.West{}, 0n}]}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k97a_1_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 29n, B.Live{f0k97a_plant(), f0k97a_1_at45()}))):
  {==}

def f0k97a_1_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k97a_plant(), f0k97a_1_at0()}) == B.Live{f0k97a_plant(), f0k97a_1_at45()} : B.Live}:
  {==}

def f0k97a_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 29n), B.Live{f0k97a_plant(), f0k97a_1_at0()}))):
  Open.onward(45n, 29n, B.Live{f0k97a_plant(), f0k97a_1_at0()}, B.Live{f0k97a_plant(), f0k97a_1_at45()}, f0k97a_1_stage0(), f0k97a_1_from45())

def f0k97a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k97a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k97a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k97a_plant(), f0k97a_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k97a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k97a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k97a_plant(), f0k97a_start(_)} : B.Live}
  f0k97a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k97a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f0k97a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k97a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k97a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.open_sure(f0k97a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k97a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k97a_plant(), f0k97a_1_at0()}, f0k97a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k97a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k97a_1_from0())

def f3k97a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k97a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k97a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k97a_plant(), f0k97a_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k97a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k97a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k97a_plant()), f3k97a_start(_)} : B.Live}
  f3k97a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k97a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f3k97a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k97a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k97a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.turned_sure(f3k97a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k97a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k97a_plant(), f0k97a_1_at0()}, f3k97a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k97a_flat(), f3k97a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k97a_1_from0())

# ==== f0k98a: F0 K98 50 C End-GateUnder-Unl-Inert-Link-Unl ====

def f0k98a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), B.bool_at(o, 1n), True{}, True{}, True{}, B.bool_at(o, 5n), True{}, True{}, True{}, B.bool_at(o, 9n), True{}, True{}, B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k98a_plant() -> B.Plant:
  B.Plant{[B.Fixed{}, B.Gate{B.Under{}, None{}, B.Four{Some{6n}, Some{12n}, Some{4n}, Some{8n}}}, B.Oven{True{}, 1, 40, [B.Way{7n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{5n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.East{}}, B.Way{8n, Game.East{}}]}, B.Lifter{None{}, 11, 60}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{1n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{8n, Game.West{}}}, B.Sides{True{}, True{}, True{}, False{}}, [B.Way{2n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{9n, Game.North{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, False{}}, [B.Way{1n, Game.North{}}, B.Way{4n, Game.West{}}, B.Way{6n, Game.East{}}]}, B.Lifter{None{}, 11, 60}, B.Span{True{}, True{}, Some{B.Way{8n, Game.North{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.South{}}]}, B.Span{True{}, True{}, Some{B.Way{7n, Game.North{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.South{}}]}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Coal{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Sand{}, Rate.Rate{30n, 59n}}]}

def f0k98a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Node{}, 5n, 1n, e0), Open.tile(B.Underflow{}, 2n, 1n, e1), Open.tile(B.Smelter{}, 9n, 0n, e2), Open.tile(B.Smelter{}, 6n, 0n, e3), Open.tile(B.Smelter{}, 0n, 0n, e4), Open.picks(B.Unloader{}, 5n, 0n, None{}, e5), Open.tile(B.Smelter{}, 3n, 0n, e6), Open.phase(8n, 0n, Some{Game.Link{2n, 0n}}, e7), Open.phase(2n, 0n, None{}, e8), Open.picks(B.Unloader{}, 8n, 1n, None{}, e9)]}, [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, Rate.Rate{30n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Sand{}, Rate.Rate{30n, 0n}}], [P.Outlet{2n, 1n, Game.North{}}], [Game.Link{5n, 1n}]}

def f0k98a_start(+c1: B.Cell) -> B.State:
  B.State{[B.Still{}, c1, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.North{}, 0n}, B.Partner{3n, Game.East{}, 0n}, B.Partner{6n, Game.West{}, 0n}]}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{2n, Game.East{}, 0n}, B.Partner{3n, Game.West{}, 0n}, B.Partner{7n, Game.South{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k98a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k98a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k98a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k98a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k98a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k98a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k98a_plant(), f0k98a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))))} : B.Live}:
  {==}

def f3k98a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Node{}, 1n, 5n, e0), Open.tile(B.Underflow{}, 1n, 8n, e1), Open.tile(B.Smelter{}, 0n, 0n, e2), Open.tile(B.Smelter{}, 0n, 3n, e3), Open.tile(B.Smelter{}, 0n, 9n, e4), Open.picks(B.Unloader{}, 0n, 5n, None{}, e5), Open.tile(B.Smelter{}, 0n, 6n, e6), Open.phase(0n, 2n, Some{Game.Link{0n, 8n}}, e7), Open.phase(0n, 8n, None{}, e8), Open.picks(B.Unloader{}, 1n, 2n, None{}, e9)]}, [P.Inlet{0n, 8n, Game.West{}, M.Coal{}, Rate.Rate{30n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Sand{}, Rate.Rate{30n, 0n}}], [P.Outlet{1n, 8n, Game.East{}}], [Game.Link{1n, 5n}]}

def f3k98a_start(+c1: B.Cell) -> B.State:
  B.State{[B.Still{}, c1, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.East{}, 0n}, B.Partner{3n, Game.South{}, 0n}, B.Partner{6n, Game.North{}, 0n}]}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{2n, Game.South{}, 0n}, B.Partner{3n, Game.North{}, 0n}, B.Partner{7n, Game.West{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k98a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k98a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k98a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k98a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k98a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k98a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k98a_plant()), f3k98a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))))} : B.Live}:
  {==}

def f0k98a_flat() -> M.Yes(Turn.flat_plant(f0k98a_plant())):
  {==}

# ---- f0k98a_0: a leak after 74 ticks. e1 at 2, 1 starts with False{} ----

def f0k98a_0_at0() -> B.State:
  f0k98a_start(Open.turned(False{}))

def f0k98a_0_at45() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{10n, 10n, 0n, 38, 0n}, B.Lift{9, M.Sand{}, [B.Partner{3n, Game.East{}, 0n}, B.Partner{0n, Game.North{}, 2n}, B.Partner{6n, Game.West{}, 0n}]}, B.Smelt{10n, 4n, 0n, 8, 0n}, B.Stock{7n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Lift{9, M.Sand{}, [B.Partner{7n, Game.South{}, 0n}, B.Partner{2n, Game.East{}, 2n}, B.Partner{3n, Game.West{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k98a_0_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 29n, B.Live{f0k98a_plant(), f0k98a_0_at45()}))):
  {==}

def f0k98a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k98a_plant(), f0k98a_0_at0()}) == B.Live{f0k98a_plant(), f0k98a_0_at45()} : B.Live}:
  {==}

def f0k98a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 29n), B.Live{f0k98a_plant(), f0k98a_0_at0()}))):
  Open.onward(45n, 29n, B.Live{f0k98a_plant(), f0k98a_0_at0()}, B.Live{f0k98a_plant(), f0k98a_0_at45()}, f0k98a_0_stage0(), f0k98a_0_from45())

def f0k98a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k98a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k98a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k98a_plant(), f0k98a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f0k98a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k98a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k98a_plant(), f0k98a_start(_)} : B.Live}
  f0k98a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k98a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f0k98a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k98a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k98a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1):
  Sure.open_sure(f0k98a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k98a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k98a_plant(), f0k98a_0_at0()}, f0k98a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k98a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1), f0k98a_0_from0())

def f3k98a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k98a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k98a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k98a_plant(), f0k98a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f3k98a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k98a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k98a_plant()), f3k98a_start(_)} : B.Live}
  f3k98a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k98a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f3k98a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k98a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k98a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1):
  Sure.turned_sure(f3k98a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k98a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k98a_plant(), f0k98a_0_at0()}, f3k98a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k98a_flat(), f3k98a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1), f0k98a_0_from0())

# ---- f0k98a_1: a leak after 74 ticks. e1 at 2, 1 starts with True{} ----

def f0k98a_1_at0() -> B.State:
  f0k98a_start(Open.turned(True{}))

def f0k98a_1_at45() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{10n, 10n, 0n, 38, 0n}, B.Lift{9, M.Sand{}, [B.Partner{3n, Game.East{}, 0n}, B.Partner{0n, Game.North{}, 2n}, B.Partner{6n, Game.West{}, 0n}]}, B.Smelt{10n, 4n, 0n, 8, 0n}, B.Stock{7n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Lift{9, M.Sand{}, [B.Partner{7n, Game.South{}, 0n}, B.Partner{2n, Game.East{}, 2n}, B.Partner{3n, Game.West{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k98a_1_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 29n, B.Live{f0k98a_plant(), f0k98a_1_at45()}))):
  {==}

def f0k98a_1_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k98a_plant(), f0k98a_1_at0()}) == B.Live{f0k98a_plant(), f0k98a_1_at45()} : B.Live}:
  {==}

def f0k98a_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 29n), B.Live{f0k98a_plant(), f0k98a_1_at0()}))):
  Open.onward(45n, 29n, B.Live{f0k98a_plant(), f0k98a_1_at0()}, B.Live{f0k98a_plant(), f0k98a_1_at45()}, f0k98a_1_stage0(), f0k98a_1_from45())

def f0k98a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k98a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k98a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k98a_plant(), f0k98a_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f0k98a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k98a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k98a_plant(), f0k98a_start(_)} : B.Live}
  f0k98a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k98a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f0k98a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k98a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k98a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1):
  Sure.open_sure(f0k98a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k98a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k98a_plant(), f0k98a_1_at0()}, f0k98a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k98a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1), f0k98a_1_from0())

def f3k98a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k98a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k98a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k98a_plant(), f0k98a_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f3k98a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k98a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k98a_plant()), f3k98a_start(_)} : B.Live}
  f3k98a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k98a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f3k98a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k98a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k98a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1):
  Sure.turned_sure(f3k98a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k98a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k98a_plant(), f0k98a_1_at0()}, f3k98a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k98a_flat(), f3k98a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1), f0k98a_1_from0())

# ==== f0k99a: F0 K99 51 C End-GateUnder-Unl-Inert-Link-Unl ====

def f0k99a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, True{}, True{}, True{}, True{}, B.bool_at(o, 5n), B.bool_at(o, 6n), True{}, B.bool_at(o, 8n), B.bool_at(o, 9n), True{}, True{}, B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k99a_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{5n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{7n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Span{True{}, True{}, None{}, B.Sides{False{}, True{}, True{}, False{}}, [B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{5n, Game.North{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{1n}, Some{12n}, Some{0n}, Some{4n}}}, B.Lifter{None{}, 11, 60}, B.Span{True{}, True{}, Some{B.Way{4n, Game.West{}}}, B.Sides{True{}, True{}, True{}, False{}}, [B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{8n, Game.North{}}]}, B.Lifter{None{}, 11, 60}, B.Fixed{}, B.Span{True{}, True{}, Some{B.Way{4n, Game.North{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.South{}}]}, B.Span{True{}, True{}, Some{B.Way{7n, Game.North{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.South{}}]}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Sand{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{30n, 59n}}]}

def f0k99a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 0n, e0), Open.tile(B.Smelter{}, 3n, 0n, e1), Open.tile(B.Smelter{}, 6n, 0n, e2), Open.tile(B.Smelter{}, 9n, 0n, e3), Open.phase(2n, 0n, None{}, e4), Open.tile(B.Underflow{}, 2n, 1n, e5), Open.picks(B.Unloader{}, 5n, 0n, None{}, e6), Open.phase(8n, 0n, Some{Game.Link{2n, 0n}}, e7), Open.picks(B.Unloader{}, 8n, 1n, None{}, e8), Open.tile(B.Node{}, 5n, 1n, e9)]}, [P.Inlet{2n, 0n, Game.South{}, M.Sand{}, Rate.Rate{30n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Coal{}, Rate.Rate{30n, 0n}}], [P.Outlet{2n, 1n, Game.North{}}], [Game.Link{5n, 1n}]}

def f0k99a_start(+c5: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c5, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.West{}, 0n}, B.Partner{2n, Game.East{}, 0n}, B.Partner{9n, Game.North{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{2n, Game.West{}, 0n}, B.Partner{3n, Game.East{}, 0n}, B.Partner{7n, Game.South{}, 0n}]}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k99a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k99a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k99a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k99a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k99a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k99a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k99a_plant(), f0k99a_start(Blank.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f3k99a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 9n, e0), Open.tile(B.Smelter{}, 0n, 6n, e1), Open.tile(B.Smelter{}, 0n, 3n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.phase(0n, 8n, None{}, e4), Open.tile(B.Underflow{}, 1n, 8n, e5), Open.picks(B.Unloader{}, 0n, 5n, None{}, e6), Open.phase(0n, 2n, Some{Game.Link{0n, 8n}}, e7), Open.picks(B.Unloader{}, 1n, 2n, None{}, e8), Open.tile(B.Node{}, 1n, 5n, e9)]}, [P.Inlet{0n, 8n, Game.West{}, M.Sand{}, Rate.Rate{30n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Coal{}, Rate.Rate{30n, 0n}}], [P.Outlet{1n, 8n, Game.East{}}], [Game.Link{1n, 5n}]}

def f3k99a_start(+c5: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c5, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.North{}, 0n}, B.Partner{2n, Game.South{}, 0n}, B.Partner{9n, Game.East{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{2n, Game.North{}, 0n}, B.Partner{3n, Game.South{}, 0n}, B.Partner{7n, Game.West{}, 0n}]}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k99a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k99a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k99a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k99a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k99a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k99a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k99a_plant()), f3k99a_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f0k99a_flat() -> M.Yes(Turn.flat_plant(f0k99a_plant())):
  {==}

# ---- f0k99a_0: a leak after 74 ticks. e5 at 2, 1 starts with False{} ----

def f0k99a_0_at0() -> B.State:
  f0k99a_start(Open.turned(False{}))

def f0k99a_0_at45() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 38, 0n}, B.Smelt{4n, 10n, 0n, 8, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Stock{1n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Lift{58, M.Sand{}, [B.Partner{2n, Game.East{}, 0n}, B.Partner{9n, Game.North{}, 2n}, B.Partner{1n, Game.West{}, 0n}]}, B.Stock{0n, 6n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Lift{58, M.Sand{}, [B.Partner{7n, Game.South{}, 0n}, B.Partner{3n, Game.East{}, 2n}, B.Partner{2n, Game.West{}, 0n}]}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k99a_0_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 29n, B.Live{f0k99a_plant(), f0k99a_0_at45()}))):
  {==}

def f0k99a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k99a_plant(), f0k99a_0_at0()}) == B.Live{f0k99a_plant(), f0k99a_0_at45()} : B.Live}:
  {==}

def f0k99a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 29n), B.Live{f0k99a_plant(), f0k99a_0_at0()}))):
  Open.onward(45n, 29n, B.Live{f0k99a_plant(), f0k99a_0_at0()}, B.Live{f0k99a_plant(), f0k99a_0_at45()}, f0k99a_0_stage0(), f0k99a_0_from45())

def f0k99a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k99a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k99a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k99a_plant(), f0k99a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f0k99a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k99a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k99a_plant(), f0k99a_start(_)} : B.Live}
  f0k99a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k99a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f0k99a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k99a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k99a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.open_sure(f0k99a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k99a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k99a_plant(), f0k99a_0_at0()}, f0k99a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k99a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k99a_0_from0())

def f3k99a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k99a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k99a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k99a_plant(), f0k99a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f3k99a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k99a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k99a_plant()), f3k99a_start(_)} : B.Live}
  f3k99a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k99a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f3k99a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k99a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k99a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.turned_sure(f3k99a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k99a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k99a_plant(), f0k99a_0_at0()}, f3k99a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k99a_flat(), f3k99a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k99a_0_from0())

# ---- f0k99a_1: a leak after 74 ticks. e5 at 2, 1 starts with True{} ----

def f0k99a_1_at0() -> B.State:
  f0k99a_start(Open.turned(True{}))

def f0k99a_1_at45() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 38, 0n}, B.Smelt{4n, 10n, 0n, 8, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Stock{1n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Lift{58, M.Sand{}, [B.Partner{2n, Game.East{}, 0n}, B.Partner{9n, Game.North{}, 2n}, B.Partner{1n, Game.West{}, 0n}]}, B.Stock{0n, 6n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Lift{58, M.Sand{}, [B.Partner{7n, Game.South{}, 0n}, B.Partner{3n, Game.East{}, 2n}, B.Partner{2n, Game.West{}, 0n}]}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k99a_1_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 29n, B.Live{f0k99a_plant(), f0k99a_1_at45()}))):
  {==}

def f0k99a_1_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k99a_plant(), f0k99a_1_at0()}) == B.Live{f0k99a_plant(), f0k99a_1_at45()} : B.Live}:
  {==}

def f0k99a_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 29n), B.Live{f0k99a_plant(), f0k99a_1_at0()}))):
  Open.onward(45n, 29n, B.Live{f0k99a_plant(), f0k99a_1_at0()}, B.Live{f0k99a_plant(), f0k99a_1_at45()}, f0k99a_1_stage0(), f0k99a_1_from45())

def f0k99a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k99a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k99a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k99a_plant(), f0k99a_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k99a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k99a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k99a_plant(), f0k99a_start(_)} : B.Live}
  f0k99a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k99a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f0k99a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k99a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k99a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.open_sure(f0k99a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k99a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k99a_plant(), f0k99a_1_at0()}, f0k99a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k99a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k99a_1_from0())

def f3k99a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k99a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k99a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k99a_plant(), f0k99a_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k99a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k99a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k99a_plant()), f3k99a_start(_)} : B.Live}
  f3k99a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k99a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f3k99a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k99a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k99a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.turned_sure(f3k99a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k99a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k99a_plant(), f0k99a_1_at0()}, f3k99a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k99a_flat(), f3k99a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k99a_1_from0())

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

def f0k100a_0_at45() -> B.State:
  B.State{[B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{10n, 5n, 0n, 11, 0n}, B.Smelt{10n, 10n, 0n, 34, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Lift{8, M.Sand{}, [B.Partner{4n, Game.South{}, 2n}, B.Partner{0n, Game.East{}, 0n}, B.Partner{1n, Game.West{}, 0n}]}, B.Lift{12, M.Coal{}, [B.Partner{7n, Game.North{}, 0n}, B.Partner{3n, Game.East{}, 2n}, B.Partner{0n, Game.West{}, 0n}]}, B.Stock{5n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Belt{M.One{M.Coal{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k100a_0_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 28n, B.Live{f0k100a_plant(), f0k100a_0_at45()}))):
  {==}

def f0k100a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k100a_plant(), f0k100a_0_at0()}) == B.Live{f0k100a_plant(), f0k100a_0_at45()} : B.Live}:
  {==}

def f0k100a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 28n), B.Live{f0k100a_plant(), f0k100a_0_at0()}))):
  Open.onward(45n, 28n, B.Live{f0k100a_plant(), f0k100a_0_at0()}, B.Live{f0k100a_plant(), f0k100a_0_at45()}, f0k100a_0_stage0(), f0k100a_0_from45())

def f0k100a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k100a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k100a_plant(), f0k100a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f0k100a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k100a_plant(), f0k100a_start(_)} : B.Live}
  f0k100a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k100a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f0k100a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k100a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8):
  Sure.open_sure(f0k100a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k100a_plant(), f0k100a_0_at0()}, f0k100a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k100a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8), f0k100a_0_from0())

def f3k100a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k100a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k100a_plant(), f0k100a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f3k100a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k100a_plant()), f3k100a_start(_)} : B.Live}
  f3k100a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k100a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f3k100a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k100a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8):
  Sure.turned_sure(f3k100a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k100a_plant(), f0k100a_0_at0()}, f3k100a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k100a_flat(), f3k100a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8), f0k100a_0_from0())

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

def f0k100b_1_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{7n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{10n, 4n, 0n, 8, 0n}, B.Still{}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{10n, 10n, 0n, 38, 0n}, B.Lift{9, M.Sand{}, [B.Partner{1n, Game.East{}, 0n}, B.Partner{4n, Game.South{}, 2n}, B.Partner{3n, Game.West{}, 0n}]}, B.Lift{9, M.Sand{}, [B.Partner{2n, Game.North{}, 0n}, B.Partner{5n, Game.East{}, 2n}, B.Partner{1n, Game.West{}, 0n}]}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k100b_1_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 29n, B.Live{f0k100b_plant(), f0k100b_1_at45()}))):
  {==}

def f0k100b_1_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k100b_plant(), f0k100b_1_at0()}) == B.Live{f0k100b_plant(), f0k100b_1_at45()} : B.Live}:
  {==}

def f0k100b_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 29n), B.Live{f0k100b_plant(), f0k100b_1_at0()}))):
  Open.onward(45n, 29n, B.Live{f0k100b_plant(), f0k100b_1_at0()}, B.Live{f0k100b_plant(), f0k100b_1_at45()}, f0k100b_1_stage0(), f0k100b_1_from45())

def f0k100b_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k100b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k100b_plant(), f0k100b_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f0k100b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k100b_plant(), f0k100b_start(_)} : B.Live}
  f0k100b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k100b_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f0k100b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100b_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k100b_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0):
  Sure.open_sure(f0k100b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k100b_plant(), f0k100b_1_at0()}, f0k100b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k100b_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0), f0k100b_1_from0())

def f3k100b_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k100b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k100b_plant(), f0k100b_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f3k100b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k100b_plant()), f3k100b_start(_)} : B.Live}
  f3k100b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k100b_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f3k100b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100b_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k100b_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0):
  Sure.turned_sure(f3k100b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k100b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k100b_plant(), f0k100b_1_at0()}, f3k100b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k100b_flat(), f3k100b_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0), f0k100b_1_from0())

# ==== f0k101a: F0 K101 53 C GateUnder-End-Inert-Unl-Unl-Link ====

def f0k101a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, True{}, True{}, True{}, B.bool_at(o, 4n), B.bool_at(o, 5n), B.bool_at(o, 6n), True{}, B.bool_at(o, 8n), True{}, True{}, True{}, B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k101a_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{8n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.West{}}, B.Way{7n, Game.West{}}]}, B.Fixed{}, B.Lifter{None{}, 11, 60}, B.Lifter{None{}, 11, 60}, B.Span{True{}, True{}, Some{B.Way{9n, Game.West{}}}, B.Sides{True{}, False{}, True{}, True{}}, [B.Way{0n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{6n, Game.South{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{1n}, Some{9n}, Some{2n}, Some{12n}}}, B.Span{True{}, True{}, None{}, B.Sides{False{}, False{}, True{}, True{}}, [B.Way{1n, Game.East{}}, B.Way{2n, Game.West{}}, B.Way{8n, Game.South{}}]}, B.Span{True{}, True{}, Some{B.Way{9n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.North{}}]}, B.Span{True{}, True{}, Some{B.Way{7n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.North{}}]}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, False{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Sand{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Coal{}, Rate.Rate{30n, 59n}}]}

def f0k101a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 6n, 0n, e0), Open.tile(B.Smelter{}, 3n, 0n, e1), Open.tile(B.Smelter{}, 0n, 0n, e2), Open.tile(B.Smelter{}, 9n, 0n, e3), Open.tile(B.Node{}, 5n, 0n, e4), Open.picks(B.Unloader{}, 5n, 1n, None{}, e5), Open.picks(B.Unloader{}, 8n, 0n, None{}, e6), Open.phase(8n, 1n, Some{Game.Link{2n, 1n}}, e7), Open.tile(B.Underflow{}, 2n, 0n, e8), Open.phase(2n, 1n, None{}, e9)]}, [P.Inlet{2n, 1n, Game.North{}, M.Sand{}, Rate.Rate{30n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Coal{}, Rate.Rate{30n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{5n, 0n}]}

def f0k101a_start(+c8: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.East{}, 0n}, B.Partner{1n, Game.West{}, 0n}, B.Partner{4n, Game.South{}, 0n}]}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.West{}, 0n}, B.Partner{3n, Game.East{}, 0n}, B.Partner{7n, Game.North{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k101a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k101a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k101a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k101a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k101a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k101a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k101a_plant(), f0k101a_start(Blank.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f3k101a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 3n, e0), Open.tile(B.Smelter{}, 0n, 6n, e1), Open.tile(B.Smelter{}, 0n, 9n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.tile(B.Node{}, 0n, 5n, e4), Open.picks(B.Unloader{}, 1n, 5n, None{}, e5), Open.picks(B.Unloader{}, 0n, 2n, None{}, e6), Open.phase(1n, 2n, Some{Game.Link{1n, 8n}}, e7), Open.tile(B.Underflow{}, 0n, 8n, e8), Open.phase(1n, 8n, None{}, e9)]}, [P.Inlet{1n, 8n, Game.East{}, M.Sand{}, Rate.Rate{30n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Coal{}, Rate.Rate{30n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}], [Game.Link{0n, 5n}]}

def f3k101a_start(+c8: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.South{}, 0n}, B.Partner{1n, Game.North{}, 0n}, B.Partner{4n, Game.West{}, 0n}]}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.North{}, 0n}, B.Partner{3n, Game.South{}, 0n}, B.Partner{7n, Game.East{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k101a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k101a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k101a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k101a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k101a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k101a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k101a_plant()), f3k101a_start(BlankN.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f0k101a_flat() -> M.Yes(Turn.flat_plant(f0k101a_plant())):
  {==}

# ---- f0k101a_0: a leak after 73 ticks. e8 at 2, 0 starts with False{} ----

def f0k101a_0_at0() -> B.State:
  f0k101a_start(Open.turned(False{}))

def f0k101a_0_at45() -> B.State:
  B.State{[B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{5n, 10n, 0n, 19, 0n}, B.Smelt{10n, 10n, 0n, 38, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Lift{8, M.Coal{}, [B.Partner{4n, Game.South{}, 2n}, B.Partner{0n, Game.East{}, 0n}, B.Partner{1n, Game.West{}, 0n}]}, B.Lift{12, M.Sand{}, [B.Partner{7n, Game.North{}, 0n}, B.Partner{3n, Game.East{}, 2n}, B.Partner{0n, Game.West{}, 0n}]}, B.Stock{0n, 5n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Belt{M.One{M.Sand{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k101a_0_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 28n, B.Live{f0k101a_plant(), f0k101a_0_at45()}))):
  {==}

def f0k101a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k101a_plant(), f0k101a_0_at0()}) == B.Live{f0k101a_plant(), f0k101a_0_at45()} : B.Live}:
  {==}

def f0k101a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 28n), B.Live{f0k101a_plant(), f0k101a_0_at0()}))):
  Open.onward(45n, 28n, B.Live{f0k101a_plant(), f0k101a_0_at0()}, B.Live{f0k101a_plant(), f0k101a_0_at45()}, f0k101a_0_stage0(), f0k101a_0_from45())

def f0k101a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k101a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k101a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k101a_plant(), f0k101a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f0k101a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k101a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k101a_plant(), f0k101a_start(_)} : B.Live}
  f0k101a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k101a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f0k101a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k101a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k101a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8):
  Sure.open_sure(f0k101a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k101a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k101a_plant(), f0k101a_0_at0()}, f0k101a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k101a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8), f0k101a_0_from0())

def f3k101a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k101a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k101a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k101a_plant(), f0k101a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f3k101a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k101a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k101a_plant()), f3k101a_start(_)} : B.Live}
  f3k101a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k101a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f3k101a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k101a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k101a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8):
  Sure.turned_sure(f3k101a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k101a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k101a_plant(), f0k101a_0_at0()}, f3k101a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k101a_flat(), f3k101a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8), f0k101a_0_from0())

# ==== f0k101b: F0 K101 53 C GateUnder-End-Inert-Unl-Unl-Link ====

def f0k101b_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, True{}, True{}, True{}, B.bool_at(o, 4n), True{}, B.bool_at(o, 6n), B.bool_at(o, 7n), True{}, B.bool_at(o, 9n), True{}, True{}, B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k101b_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{5n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{7n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{1n}, Some{5n}, Some{0n}, Some{12n}}}, B.Span{True{}, True{}, None{}, B.Sides{False{}, False{}, True{}, True{}}, [B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{4n, Game.South{}}]}, B.Lifter{None{}, 11, 60}, B.Lifter{None{}, 11, 60}, B.Span{True{}, True{}, Some{B.Way{5n, Game.West{}}}, B.Sides{True{}, False{}, True{}, True{}}, [B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{7n, Game.South{}}]}, B.Fixed{}, B.Span{True{}, True{}, Some{B.Way{5n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.North{}}]}, B.Span{True{}, True{}, Some{B.Way{8n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.North{}}]}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, False{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Sand{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Coal{}, Rate.Rate{30n, 59n}}]}

def f0k101b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 0n, e0), Open.tile(B.Smelter{}, 3n, 0n, e1), Open.tile(B.Smelter{}, 6n, 0n, e2), Open.tile(B.Smelter{}, 9n, 0n, e3), Open.tile(B.Underflow{}, 2n, 0n, e4), Open.phase(2n, 1n, None{}, e5), Open.picks(B.Unloader{}, 5n, 1n, None{}, e6), Open.picks(B.Unloader{}, 8n, 0n, None{}, e7), Open.phase(8n, 1n, Some{Game.Link{2n, 1n}}, e8), Open.tile(B.Node{}, 5n, 0n, e9)]}, [P.Inlet{2n, 1n, Game.North{}, M.Sand{}, Rate.Rate{30n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Coal{}, Rate.Rate{30n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{5n, 0n}]}

def f0k101b_start(+c4: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c4, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.West{}, 0n}, B.Partner{2n, Game.East{}, 0n}, B.Partner{9n, Game.South{}, 0n}]}, B.Lift{0, M.Silicon{}, [B.Partner{2n, Game.West{}, 0n}, B.Partner{3n, Game.East{}, 0n}, B.Partner{8n, Game.North{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k101b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k101b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k101b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k101b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k101b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k101b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k101b_plant(), f0k101b_start(Blank.e_Cell(B.flips_of(Open.rot(e4))))} : B.Live}:
  {==}

def f3k101b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 9n, e0), Open.tile(B.Smelter{}, 0n, 6n, e1), Open.tile(B.Smelter{}, 0n, 3n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.tile(B.Underflow{}, 0n, 8n, e4), Open.phase(1n, 8n, None{}, e5), Open.picks(B.Unloader{}, 1n, 5n, None{}, e6), Open.picks(B.Unloader{}, 0n, 2n, None{}, e7), Open.phase(1n, 2n, Some{Game.Link{1n, 8n}}, e8), Open.tile(B.Node{}, 0n, 5n, e9)]}, [P.Inlet{1n, 8n, Game.East{}, M.Sand{}, Rate.Rate{30n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Coal{}, Rate.Rate{30n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}], [Game.Link{0n, 5n}]}

def f3k101b_start(+c4: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c4, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.North{}, 0n}, B.Partner{2n, Game.South{}, 0n}, B.Partner{9n, Game.West{}, 0n}]}, B.Lift{0, M.Silicon{}, [B.Partner{2n, Game.North{}, 0n}, B.Partner{3n, Game.South{}, 0n}, B.Partner{8n, Game.East{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k101b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k101b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k101b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k101b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k101b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k101b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k101b_plant()), f3k101b_start(BlankN.e_Cell(B.flips_of(Open.rot(e4))))} : B.Live}:
  {==}

def f0k101b_flat() -> M.Yes(Turn.flat_plant(f0k101b_plant())):
  {==}

# ---- f0k101b_1: a leak after 74 ticks. e4 at 2, 0 starts with True{} ----

def f0k101b_1_at0() -> B.State:
  f0k101b_start(Open.turned(True{}))

def f0k101b_1_at45() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 38, 0n}, B.Smelt{4n, 10n, 0n, 8, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Lift{58, M.Sand{}, [B.Partner{2n, Game.East{}, 0n}, B.Partner{9n, Game.South{}, 2n}, B.Partner{1n, Game.West{}, 0n}]}, B.Lift{58, M.Sand{}, [B.Partner{8n, Game.North{}, 0n}, B.Partner{3n, Game.East{}, 2n}, B.Partner{2n, Game.West{}, 0n}]}, B.Stock{0n, 6n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k101b_1_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 29n, B.Live{f0k101b_plant(), f0k101b_1_at45()}))):
  {==}

def f0k101b_1_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k101b_plant(), f0k101b_1_at0()}) == B.Live{f0k101b_plant(), f0k101b_1_at45()} : B.Live}:
  {==}

def f0k101b_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 29n), B.Live{f0k101b_plant(), f0k101b_1_at0()}))):
  Open.onward(45n, 29n, B.Live{f0k101b_plant(), f0k101b_1_at0()}, B.Live{f0k101b_plant(), f0k101b_1_at45()}, f0k101b_1_stage0(), f0k101b_1_from45())

def f0k101b_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k101b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k101b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k101b_plant(), f0k101b_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f0k101b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k101b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k101b_plant(), f0k101b_start(_)} : B.Live}
  f0k101b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k101b_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f0k101b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k101b_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k101b_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4):
  Sure.open_sure(f0k101b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k101b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k101b_plant(), f0k101b_1_at0()}, f0k101b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k101b_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4), f0k101b_1_from0())

def f3k101b_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k101b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k101b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k101b_plant(), f0k101b_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f3k101b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k101b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k101b_plant()), f3k101b_start(_)} : B.Live}
  f3k101b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k101b_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f3k101b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k101b_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k101b_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4):
  Sure.turned_sure(f3k101b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k101b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k101b_plant(), f0k101b_1_at0()}, f3k101b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k101b_flat(), f3k101b_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4), f0k101b_1_from0())

# ==== f0k102a: F0 K102 54 C GateUnder-End-Unl-Inert-Unl-Link ====

def f0k102a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, True{}, True{}, True{}, B.bool_at(o, 4n), B.bool_at(o, 5n), B.bool_at(o, 6n), True{}, B.bool_at(o, 8n), True{}, True{}, True{}, B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k102a_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{8n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.West{}}, B.Way{7n, Game.West{}}]}, B.Fixed{}, B.Lifter{None{}, 11, 60}, B.Lifter{None{}, 11, 60}, B.Span{True{}, True{}, Some{B.Way{9n, Game.West{}}}, B.Sides{True{}, False{}, True{}, True{}}, [B.Way{0n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{6n, Game.South{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{1n}, Some{9n}, Some{2n}, Some{12n}}}, B.Span{True{}, True{}, None{}, B.Sides{False{}, False{}, True{}, True{}}, [B.Way{1n, Game.East{}}, B.Way{2n, Game.West{}}, B.Way{8n, Game.South{}}]}, B.Span{True{}, True{}, Some{B.Way{9n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.North{}}]}, B.Span{True{}, True{}, Some{B.Way{7n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.North{}}]}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, False{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Coal{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Sand{}, Rate.Rate{30n, 59n}}]}

def f0k102a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 6n, 0n, e0), Open.tile(B.Smelter{}, 3n, 0n, e1), Open.tile(B.Smelter{}, 0n, 0n, e2), Open.tile(B.Smelter{}, 9n, 0n, e3), Open.tile(B.Node{}, 5n, 1n, e4), Open.picks(B.Unloader{}, 5n, 0n, None{}, e5), Open.picks(B.Unloader{}, 8n, 0n, None{}, e6), Open.phase(8n, 1n, Some{Game.Link{2n, 1n}}, e7), Open.tile(B.Underflow{}, 2n, 0n, e8), Open.phase(2n, 1n, None{}, e9)]}, [P.Inlet{2n, 1n, Game.North{}, M.Coal{}, Rate.Rate{30n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{30n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{5n, 1n}]}

def f0k102a_start(+c8: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.East{}, 0n}, B.Partner{1n, Game.West{}, 0n}, B.Partner{4n, Game.North{}, 0n}]}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.West{}, 0n}, B.Partner{3n, Game.East{}, 0n}, B.Partner{7n, Game.North{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k102a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k102a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k102a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k102a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k102a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k102a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k102a_plant(), f0k102a_start(Blank.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f3k102a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 3n, e0), Open.tile(B.Smelter{}, 0n, 6n, e1), Open.tile(B.Smelter{}, 0n, 9n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.tile(B.Node{}, 1n, 5n, e4), Open.picks(B.Unloader{}, 0n, 5n, None{}, e5), Open.picks(B.Unloader{}, 0n, 2n, None{}, e6), Open.phase(1n, 2n, Some{Game.Link{1n, 8n}}, e7), Open.tile(B.Underflow{}, 0n, 8n, e8), Open.phase(1n, 8n, None{}, e9)]}, [P.Inlet{1n, 8n, Game.East{}, M.Coal{}, Rate.Rate{30n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Sand{}, Rate.Rate{30n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}], [Game.Link{1n, 5n}]}

def f3k102a_start(+c8: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.South{}, 0n}, B.Partner{1n, Game.North{}, 0n}, B.Partner{4n, Game.East{}, 0n}]}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.North{}, 0n}, B.Partner{3n, Game.South{}, 0n}, B.Partner{7n, Game.East{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k102a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k102a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k102a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k102a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k102a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k102a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k102a_plant()), f3k102a_start(BlankN.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f0k102a_flat() -> M.Yes(Turn.flat_plant(f0k102a_plant())):
  {==}

# ---- f0k102a_0: a leak after 73 ticks. e8 at 2, 0 starts with False{} ----

def f0k102a_0_at0() -> B.State:
  f0k102a_start(Open.turned(False{}))

def f0k102a_0_at45() -> B.State:
  B.State{[B.Smelt{0n, 2n, 0n, 0, 0n}, B.Smelt{10n, 5n, 0n, 11, 0n}, B.Smelt{10n, 10n, 0n, 34, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Lift{8, M.Sand{}, [B.Partner{4n, Game.North{}, 2n}, B.Partner{0n, Game.East{}, 0n}, B.Partner{1n, Game.West{}, 0n}]}, B.Lift{12, M.Coal{}, [B.Partner{7n, Game.North{}, 0n}, B.Partner{3n, Game.East{}, 2n}, B.Partner{0n, Game.West{}, 0n}]}, B.Stock{5n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Belt{M.One{M.Coal{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k102a_0_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 28n, B.Live{f0k102a_plant(), f0k102a_0_at45()}))):
  {==}

def f0k102a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k102a_plant(), f0k102a_0_at0()}) == B.Live{f0k102a_plant(), f0k102a_0_at45()} : B.Live}:
  {==}

def f0k102a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 28n), B.Live{f0k102a_plant(), f0k102a_0_at0()}))):
  Open.onward(45n, 28n, B.Live{f0k102a_plant(), f0k102a_0_at0()}, B.Live{f0k102a_plant(), f0k102a_0_at45()}, f0k102a_0_stage0(), f0k102a_0_from45())

def f0k102a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k102a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k102a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k102a_plant(), f0k102a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f0k102a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k102a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k102a_plant(), f0k102a_start(_)} : B.Live}
  f0k102a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k102a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f0k102a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k102a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k102a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8):
  Sure.open_sure(f0k102a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k102a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k102a_plant(), f0k102a_0_at0()}, f0k102a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k102a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8), f0k102a_0_from0())

def f3k102a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k102a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k102a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k102a_plant(), f0k102a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f3k102a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k102a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k102a_plant()), f3k102a_start(_)} : B.Live}
  f3k102a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k102a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f3k102a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k102a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k102a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8):
  Sure.turned_sure(f3k102a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k102a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k102a_plant(), f0k102a_0_at0()}, f3k102a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k102a_flat(), f3k102a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8), f0k102a_0_from0())

# ==== f0k102b: F0 K102 54 C GateUnder-End-Unl-Inert-Unl-Link ====

def f0k102b_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, True{}, B.bool_at(o, 4n), True{}, True{}, B.bool_at(o, 7n), B.bool_at(o, 8n), True{}, True{}, True{}, B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k102b_plant() -> B.Plant:
  B.Plant{[B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{9n}, Some{6n}, Some{12n}}}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}]}, B.Span{True{}, True{}, Some{B.Way{9n, Game.West{}}}, B.Sides{True{}, False{}, True{}, True{}}, [B.Way{1n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{4n, Game.East{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Lifter{None{}, 11, 60}, B.Lifter{None{}, 11, 60}, B.Span{True{}, True{}, None{}, B.Sides{False{}, False{}, True{}, True{}}, [B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{6n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{9n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.North{}}]}, B.Span{True{}, True{}, Some{B.Way{2n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.North{}}]}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, False{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Coal{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Sand{}, Rate.Rate{30n, 59n}}]}

def f0k102b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 2n, 0n, e0), Open.tile(B.Smelter{}, 6n, 0n, e1), Open.phase(8n, 1n, Some{Game.Link{2n, 1n}}, e2), Open.tile(B.Smelter{}, 3n, 0n, e3), Open.tile(B.Node{}, 5n, 1n, e4), Open.tile(B.Smelter{}, 9n, 0n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.picks(B.Unloader{}, 5n, 0n, None{}, e7), Open.picks(B.Unloader{}, 8n, 0n, None{}, e8), Open.phase(2n, 1n, None{}, e9)]}, [P.Inlet{2n, 1n, Game.North{}, M.Coal{}, Rate.Rate{30n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{30n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{5n, 1n}]}

def f0k102b_start(+c0: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.East{}, 0n}, B.Partner{3n, Game.West{}, 0n}, B.Partner{4n, Game.North{}, 0n}]}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.West{}, 0n}, B.Partner{2n, Game.North{}, 0n}, B.Partner{5n, Game.East{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k102b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k102b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k102b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k102b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k102b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k102b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k102b_plant(), f0k102b_start(Blank.e_Cell(B.flips_of(Open.rot(e0))))} : B.Live}:
  {==}

def f3k102b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Underflow{}, 0n, 8n, e0), Open.tile(B.Smelter{}, 0n, 3n, e1), Open.phase(1n, 2n, Some{Game.Link{1n, 8n}}, e2), Open.tile(B.Smelter{}, 0n, 6n, e3), Open.tile(B.Node{}, 1n, 5n, e4), Open.tile(B.Smelter{}, 0n, 0n, e5), Open.tile(B.Smelter{}, 0n, 9n, e6), Open.picks(B.Unloader{}, 0n, 5n, None{}, e7), Open.picks(B.Unloader{}, 0n, 2n, None{}, e8), Open.phase(1n, 8n, None{}, e9)]}, [P.Inlet{1n, 8n, Game.East{}, M.Coal{}, Rate.Rate{30n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Sand{}, Rate.Rate{30n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}], [Game.Link{1n, 5n}]}

def f3k102b_start(+c0: B.Cell) -> B.State:
  B.State{[c0, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.South{}, 0n}, B.Partner{3n, Game.North{}, 0n}, B.Partner{4n, Game.East{}, 0n}]}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.North{}, 0n}, B.Partner{2n, Game.East{}, 0n}, B.Partner{5n, Game.South{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k102b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k102b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k102b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k102b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k102b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k102b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k102b_plant()), f3k102b_start(BlankN.e_Cell(B.flips_of(Open.rot(e0))))} : B.Live}:
  {==}

def f0k102b_flat() -> M.Yes(Turn.flat_plant(f0k102b_plant())):
  {==}

# ---- f0k102b_1: a leak after 74 ticks. e0 at 2, 0 starts with True{} ----

def f0k102b_1_at0() -> B.State:
  f0k102b_start(Open.turned(True{}))

def f0k102b_1_at45() -> B.State:
  B.State{[B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{7n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{10n, 4n, 0n, 8, 0n}, B.Still{}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{10n, 10n, 0n, 38, 0n}, B.Lift{9, M.Sand{}, [B.Partner{1n, Game.East{}, 0n}, B.Partner{4n, Game.North{}, 2n}, B.Partner{3n, Game.West{}, 0n}]}, B.Lift{9, M.Sand{}, [B.Partner{2n, Game.North{}, 0n}, B.Partner{5n, Game.East{}, 2n}, B.Partner{1n, Game.West{}, 0n}]}, B.Stock{0n, 1n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [1n, 2n, 3n, 5n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k102b_1_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 29n, B.Live{f0k102b_plant(), f0k102b_1_at45()}))):
  {==}

def f0k102b_1_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k102b_plant(), f0k102b_1_at0()}) == B.Live{f0k102b_plant(), f0k102b_1_at45()} : B.Live}:
  {==}

def f0k102b_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 29n), B.Live{f0k102b_plant(), f0k102b_1_at0()}))):
  Open.onward(45n, 29n, B.Live{f0k102b_plant(), f0k102b_1_at0()}, B.Live{f0k102b_plant(), f0k102b_1_at45()}, f0k102b_1_stage0(), f0k102b_1_from45())

def f0k102b_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {Open.half(Open.rot(e0)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k102b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k102b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k102b_plant(), f0k102b_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e0), True{}, h0) : {Blank.e_Live(Canon.fresh(f0k102b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k102b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k102b_plant(), f0k102b_start(_)} : B.Live}
  f0k102b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k102b_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f0k102b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k102b_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k102b_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0):
  Sure.open_sure(f0k102b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k102b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k102b_plant(), f0k102b_1_at0()}, f0k102b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k102b_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0), f0k102b_1_from0())

def f3k102b_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h0: {OpenT.half(Open.rot(e0)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k102b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k102b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k102b_plant(), f0k102b_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e0), True{}, h0) : {BlankN.e_Live(Canon.fresh(f3k102b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k102b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k102b_plant()), f3k102b_start(_)} : B.Live}
  f3k102b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k102b_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f3k102b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k102b_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k102b_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0):
  Sure.turned_sure(f3k102b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k102b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k102b_plant(), f0k102b_1_at0()}, f3k102b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k102b_flat(), f3k102b_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h0), f0k102b_1_from0())

# ==== f0k103a: F0 K103 55 C GateUnder-End-Unl-Inert-Unl-Link ====

def f0k103a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, True{}, True{}, True{}, B.bool_at(o, 4n), B.bool_at(o, 5n), B.bool_at(o, 6n), True{}, B.bool_at(o, 8n), True{}, True{}, True{}, B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k103a_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{8n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.West{}}, B.Way{7n, Game.West{}}]}, B.Fixed{}, B.Lifter{None{}, 11, 60}, B.Lifter{None{}, 11, 60}, B.Span{True{}, True{}, Some{B.Way{9n, Game.West{}}}, B.Sides{True{}, False{}, True{}, True{}}, [B.Way{0n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{6n, Game.South{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{1n}, Some{9n}, Some{2n}, Some{12n}}}, B.Span{True{}, True{}, None{}, B.Sides{False{}, False{}, True{}, True{}}, [B.Way{1n, Game.East{}}, B.Way{2n, Game.West{}}, B.Way{8n, Game.South{}}]}, B.Span{True{}, True{}, Some{B.Way{9n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.North{}}]}, B.Span{True{}, True{}, Some{B.Way{7n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.North{}}]}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, False{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Sand{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Coal{}, Rate.Rate{30n, 59n}}]}

def f0k103a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 6n, 0n, e0), Open.tile(B.Smelter{}, 3n, 0n, e1), Open.tile(B.Smelter{}, 0n, 0n, e2), Open.tile(B.Smelter{}, 9n, 0n, e3), Open.tile(B.Node{}, 5n, 1n, e4), Open.picks(B.Unloader{}, 5n, 0n, None{}, e5), Open.picks(B.Unloader{}, 8n, 0n, None{}, e6), Open.phase(8n, 1n, Some{Game.Link{2n, 1n}}, e7), Open.tile(B.Underflow{}, 2n, 0n, e8), Open.phase(2n, 1n, None{}, e9)]}, [P.Inlet{2n, 1n, Game.North{}, M.Sand{}, Rate.Rate{30n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Coal{}, Rate.Rate{30n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{5n, 1n}]}

def f0k103a_start(+c8: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.East{}, 0n}, B.Partner{1n, Game.West{}, 0n}, B.Partner{4n, Game.North{}, 0n}]}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.West{}, 0n}, B.Partner{3n, Game.East{}, 0n}, B.Partner{7n, Game.North{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k103a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k103a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k103a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k103a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k103a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k103a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k103a_plant(), f0k103a_start(Blank.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f3k103a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 3n, e0), Open.tile(B.Smelter{}, 0n, 6n, e1), Open.tile(B.Smelter{}, 0n, 9n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.tile(B.Node{}, 1n, 5n, e4), Open.picks(B.Unloader{}, 0n, 5n, None{}, e5), Open.picks(B.Unloader{}, 0n, 2n, None{}, e6), Open.phase(1n, 2n, Some{Game.Link{1n, 8n}}, e7), Open.tile(B.Underflow{}, 0n, 8n, e8), Open.phase(1n, 8n, None{}, e9)]}, [P.Inlet{1n, 8n, Game.East{}, M.Sand{}, Rate.Rate{30n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Coal{}, Rate.Rate{30n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}], [Game.Link{1n, 5n}]}

def f3k103a_start(+c8: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.South{}, 0n}, B.Partner{1n, Game.North{}, 0n}, B.Partner{4n, Game.East{}, 0n}]}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.North{}, 0n}, B.Partner{3n, Game.South{}, 0n}, B.Partner{7n, Game.East{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k103a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k103a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k103a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k103a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k103a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k103a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k103a_plant()), f3k103a_start(BlankN.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f0k103a_flat() -> M.Yes(Turn.flat_plant(f0k103a_plant())):
  {==}

# ---- f0k103a_0: a leak after 73 ticks. e8 at 2, 0 starts with False{} ----

def f0k103a_0_at0() -> B.State:
  f0k103a_start(Open.turned(False{}))

def f0k103a_0_at45() -> B.State:
  B.State{[B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{5n, 10n, 0n, 19, 0n}, B.Smelt{10n, 10n, 0n, 38, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Lift{8, M.Coal{}, [B.Partner{4n, Game.North{}, 2n}, B.Partner{0n, Game.East{}, 0n}, B.Partner{1n, Game.West{}, 0n}]}, B.Lift{12, M.Sand{}, [B.Partner{7n, Game.North{}, 0n}, B.Partner{3n, Game.East{}, 2n}, B.Partner{0n, Game.West{}, 0n}]}, B.Stock{0n, 5n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Belt{M.One{M.Sand{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k103a_0_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 28n, B.Live{f0k103a_plant(), f0k103a_0_at45()}))):
  {==}

def f0k103a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k103a_plant(), f0k103a_0_at0()}) == B.Live{f0k103a_plant(), f0k103a_0_at45()} : B.Live}:
  {==}

def f0k103a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 28n), B.Live{f0k103a_plant(), f0k103a_0_at0()}))):
  Open.onward(45n, 28n, B.Live{f0k103a_plant(), f0k103a_0_at0()}, B.Live{f0k103a_plant(), f0k103a_0_at45()}, f0k103a_0_stage0(), f0k103a_0_from45())

def f0k103a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k103a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k103a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k103a_plant(), f0k103a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f0k103a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k103a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k103a_plant(), f0k103a_start(_)} : B.Live}
  f0k103a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k103a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f0k103a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k103a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k103a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8):
  Sure.open_sure(f0k103a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k103a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k103a_plant(), f0k103a_0_at0()}, f0k103a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k103a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8), f0k103a_0_from0())

def f3k103a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k103a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k103a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k103a_plant(), f0k103a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f3k103a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k103a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k103a_plant()), f3k103a_start(_)} : B.Live}
  f3k103a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k103a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f3k103a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k103a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k103a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8):
  Sure.turned_sure(f3k103a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k103a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k103a_plant(), f0k103a_0_at0()}, f3k103a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k103a_flat(), f3k103a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8), f0k103a_0_from0())

# ==== f0k103b: F0 K103 55 C GateUnder-End-Unl-Inert-Unl-Link ====

def f0k103b_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, True{}, True{}, True{}, B.bool_at(o, 4n), True{}, B.bool_at(o, 6n), B.bool_at(o, 7n), True{}, B.bool_at(o, 9n), True{}, True{}, B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k103b_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{5n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{7n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{1n}, Some{5n}, Some{0n}, Some{12n}}}, B.Span{True{}, True{}, None{}, B.Sides{False{}, False{}, True{}, True{}}, [B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{4n, Game.South{}}]}, B.Lifter{None{}, 11, 60}, B.Lifter{None{}, 11, 60}, B.Span{True{}, True{}, Some{B.Way{5n, Game.West{}}}, B.Sides{True{}, False{}, True{}, True{}}, [B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{7n, Game.South{}}]}, B.Fixed{}, B.Span{True{}, True{}, Some{B.Way{5n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.North{}}]}, B.Span{True{}, True{}, Some{B.Way{8n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.North{}}]}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, False{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Sand{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Coal{}, Rate.Rate{30n, 59n}}]}

def f0k103b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 0n, e0), Open.tile(B.Smelter{}, 3n, 0n, e1), Open.tile(B.Smelter{}, 6n, 0n, e2), Open.tile(B.Smelter{}, 9n, 0n, e3), Open.tile(B.Underflow{}, 2n, 0n, e4), Open.phase(2n, 1n, None{}, e5), Open.picks(B.Unloader{}, 5n, 0n, None{}, e6), Open.picks(B.Unloader{}, 8n, 0n, None{}, e7), Open.phase(8n, 1n, Some{Game.Link{2n, 1n}}, e8), Open.tile(B.Node{}, 5n, 1n, e9)]}, [P.Inlet{2n, 1n, Game.North{}, M.Sand{}, Rate.Rate{30n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Coal{}, Rate.Rate{30n, 0n}}], [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{5n, 1n}]}

def f0k103b_start(+c4: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c4, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.West{}, 0n}, B.Partner{2n, Game.East{}, 0n}, B.Partner{9n, Game.North{}, 0n}]}, B.Lift{0, M.Silicon{}, [B.Partner{2n, Game.West{}, 0n}, B.Partner{3n, Game.East{}, 0n}, B.Partner{8n, Game.North{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k103b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k103b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k103b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k103b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k103b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k103b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k103b_plant(), f0k103b_start(Blank.e_Cell(B.flips_of(Open.rot(e4))))} : B.Live}:
  {==}

def f3k103b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 9n, e0), Open.tile(B.Smelter{}, 0n, 6n, e1), Open.tile(B.Smelter{}, 0n, 3n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.tile(B.Underflow{}, 0n, 8n, e4), Open.phase(1n, 8n, None{}, e5), Open.picks(B.Unloader{}, 0n, 5n, None{}, e6), Open.picks(B.Unloader{}, 0n, 2n, None{}, e7), Open.phase(1n, 2n, Some{Game.Link{1n, 8n}}, e8), Open.tile(B.Node{}, 1n, 5n, e9)]}, [P.Inlet{1n, 8n, Game.East{}, M.Sand{}, Rate.Rate{30n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Coal{}, Rate.Rate{30n, 0n}}], [P.Outlet{0n, 8n, Game.West{}}], [Game.Link{1n, 5n}]}

def f3k103b_start(+c4: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, c4, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.North{}, 0n}, B.Partner{2n, Game.South{}, 0n}, B.Partner{9n, Game.East{}, 0n}]}, B.Lift{0, M.Silicon{}, [B.Partner{2n, Game.North{}, 0n}, B.Partner{3n, Game.South{}, 0n}, B.Partner{8n, Game.East{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k103b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k103b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k103b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k103b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k103b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k103b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k103b_plant()), f3k103b_start(BlankN.e_Cell(B.flips_of(Open.rot(e4))))} : B.Live}:
  {==}

def f0k103b_flat() -> M.Yes(Turn.flat_plant(f0k103b_plant())):
  {==}

# ---- f0k103b_1: a leak after 74 ticks. e4 at 2, 0 starts with True{} ----

def f0k103b_1_at0() -> B.State:
  f0k103b_start(Open.turned(True{}))

def f0k103b_1_at45() -> B.State:
  B.State{[B.Smelt{10n, 10n, 0n, 38, 0n}, B.Smelt{4n, 10n, 0n, 8, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Lift{58, M.Sand{}, [B.Partner{2n, Game.East{}, 0n}, B.Partner{9n, Game.North{}, 2n}, B.Partner{1n, Game.West{}, 0n}]}, B.Lift{58, M.Sand{}, [B.Partner{8n, Game.North{}, 0n}, B.Partner{3n, Game.East{}, 2n}, B.Partner{2n, Game.West{}, 0n}]}, B.Stock{0n, 6n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k103b_1_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 29n, B.Live{f0k103b_plant(), f0k103b_1_at45()}))):
  {==}

def f0k103b_1_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k103b_plant(), f0k103b_1_at0()}) == B.Live{f0k103b_plant(), f0k103b_1_at45()} : B.Live}:
  {==}

def f0k103b_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 29n), B.Live{f0k103b_plant(), f0k103b_1_at0()}))):
  Open.onward(45n, 29n, B.Live{f0k103b_plant(), f0k103b_1_at0()}, B.Live{f0k103b_plant(), f0k103b_1_at45()}, f0k103b_1_stage0(), f0k103b_1_from45())

def f0k103b_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k103b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k103b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k103b_plant(), f0k103b_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f0k103b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k103b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k103b_plant(), f0k103b_start(_)} : B.Live}
  f0k103b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k103b_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f0k103b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k103b_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k103b_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4):
  Sure.open_sure(f0k103b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k103b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k103b_plant(), f0k103b_1_at0()}, f0k103b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k103b_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4), f0k103b_1_from0())

def f3k103b_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k103b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k103b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k103b_plant(), f0k103b_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f3k103b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k103b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k103b_plant()), f3k103b_start(_)} : B.Live}
  f3k103b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k103b_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f3k103b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k103b_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k103b_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4):
  Sure.turned_sure(f3k103b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k103b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k103b_plant(), f0k103b_1_at0()}, f3k103b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k103b_flat(), f3k103b_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h4), f0k103b_1_from0())

# ==== f0k104a: F0 K104 56 C Link-Unl-Inert-Unl-End-GateUnder ====

def f0k104a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), B.bool_at(o, 1n), True{}, True{}, B.bool_at(o, 4n), B.bool_at(o, 5n), True{}, True{}, True{}, True{}, True{}, True{}, B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k104a_plant() -> B.Plant:
  B.Plant{[B.Lifter{None{}, 11, 60}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.West{}}, B.Way{7n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{7n, Game.East{}}}, B.Sides{True{}, True{}, True{}, False{}}, [B.Way{0n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Lifter{None{}, 11, 60}, B.Gate{B.Under{}, None{}, B.Four{Some{2n}, Some{12n}, Some{6n}, Some{7n}}}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{4n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, False{}}, [B.Way{2n, Game.East{}}, B.Way{5n, Game.North{}}, B.Way{6n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{4n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{3n, Game.East{}}]}, B.Span{True{}, True{}, Some{B.Way{3n, Game.North{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.South{}}]}, B.Span{True{}, True{}, Some{B.Way{7n, Game.North{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.South{}}]}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Coal{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Sand{}, Rate.Rate{30n, 59n}}]}

def f0k104a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.picks(B.Unloader{}, 2n, 1n, None{}, e0), Open.tile(B.Node{}, 5n, 0n, e1), Open.tile(B.Smelter{}, 9n, 0n, e2), Open.phase(2n, 0n, Some{Game.Link{8n, 0n}}, e3), Open.picks(B.Unloader{}, 5n, 1n, None{}, e4), Open.tile(B.Underflow{}, 8n, 1n, e5), Open.tile(B.Smelter{}, 6n, 0n, e6), Open.phase(8n, 0n, None{}, e7), Open.tile(B.Smelter{}, 3n, 0n, e8), Open.tile(B.Smelter{}, 0n, 0n, e9)]}, [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, Rate.Rate{30n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Sand{}, Rate.Rate{30n, 0n}}], [P.Outlet{8n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}

def f0k104a_start(+c5: B.Cell) -> B.State:
  B.State{[B.Lift{0, M.Silicon{}, [B.Partner{3n, Game.South{}, 0n}, B.Partner{8n, Game.East{}, 0n}, B.Partner{9n, Game.West{}, 0n}]}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.South{}, 0n}, B.Partner{6n, Game.East{}, 0n}, B.Partner{8n, Game.West{}, 0n}]}, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k104a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k104a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k104a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k104a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k104a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k104a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k104a_plant(), f0k104a_start(Blank.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f3k104a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.picks(B.Unloader{}, 1n, 8n, None{}, e0), Open.tile(B.Node{}, 0n, 5n, e1), Open.tile(B.Smelter{}, 0n, 0n, e2), Open.phase(0n, 8n, Some{Game.Link{0n, 2n}}, e3), Open.picks(B.Unloader{}, 1n, 5n, None{}, e4), Open.tile(B.Underflow{}, 1n, 2n, e5), Open.tile(B.Smelter{}, 0n, 3n, e6), Open.phase(0n, 2n, None{}, e7), Open.tile(B.Smelter{}, 0n, 6n, e8), Open.tile(B.Smelter{}, 0n, 9n, e9)]}, [P.Inlet{0n, 8n, Game.West{}, M.Coal{}, Rate.Rate{30n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Sand{}, Rate.Rate{30n, 0n}}], [P.Outlet{1n, 2n, Game.East{}}], [Game.Link{0n, 5n}]}

def f3k104a_start(+c5: B.Cell) -> B.State:
  B.State{[B.Lift{0, M.Silicon{}, [B.Partner{3n, Game.West{}, 0n}, B.Partner{8n, Game.South{}, 0n}, B.Partner{9n, Game.North{}, 0n}]}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.West{}, 0n}, B.Partner{6n, Game.South{}, 0n}, B.Partner{8n, Game.North{}, 0n}]}, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k104a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k104a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k104a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k104a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k104a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k104a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k104a_plant()), f3k104a_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f0k104a_flat() -> M.Yes(Turn.flat_plant(f0k104a_plant())):
  {==}

# ---- f0k104a_0: a leak after 73 ticks. e5 at 8, 1 starts with False{} ----

def f0k104a_0_at0() -> B.State:
  f0k104a_start(Open.turned(False{}))

def f0k104a_0_at45() -> B.State:
  B.State{[B.Lift{1, M.Sand{}, [B.Partner{3n, Game.South{}, 0n}, B.Partner{9n, Game.West{}, 2n}, B.Partner{8n, Game.East{}, 0n}]}, B.Still{}, B.Smelt{10n, 10n, 0n, 38, 0n}, B.Stock{0n, 5n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Lift{8, M.Coal{}, [B.Partner{1n, Game.South{}, 2n}, B.Partner{8n, Game.West{}, 0n}, B.Partner{6n, Game.East{}, 0n}]}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{5n, 10n, 0n, 18, 0n}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Belt{M.One{M.Sand{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k104a_0_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 28n, B.Live{f0k104a_plant(), f0k104a_0_at45()}))):
  {==}

def f0k104a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k104a_plant(), f0k104a_0_at0()}) == B.Live{f0k104a_plant(), f0k104a_0_at45()} : B.Live}:
  {==}

def f0k104a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 28n), B.Live{f0k104a_plant(), f0k104a_0_at0()}))):
  Open.onward(45n, 28n, B.Live{f0k104a_plant(), f0k104a_0_at0()}, B.Live{f0k104a_plant(), f0k104a_0_at45()}, f0k104a_0_stage0(), f0k104a_0_from45())

def f0k104a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k104a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k104a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k104a_plant(), f0k104a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f0k104a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k104a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k104a_plant(), f0k104a_start(_)} : B.Live}
  f0k104a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k104a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f0k104a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k104a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k104a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.open_sure(f0k104a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k104a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k104a_plant(), f0k104a_0_at0()}, f0k104a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k104a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k104a_0_from0())

def f3k104a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k104a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k104a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k104a_plant(), f0k104a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f3k104a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k104a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k104a_plant()), f3k104a_start(_)} : B.Live}
  f3k104a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k104a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f3k104a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k104a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k104a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.turned_sure(f3k104a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k104a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k104a_plant(), f0k104a_0_at0()}, f3k104a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k104a_flat(), f3k104a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k104a_0_from0())

# ---- f0k104a_1: a leak after 73 ticks. e5 at 8, 1 starts with True{} ----

def f0k104a_1_at0() -> B.State:
  f0k104a_start(Open.turned(True{}))

def f0k104a_1_at45() -> B.State:
  B.State{[B.Lift{1, M.Sand{}, [B.Partner{3n, Game.South{}, 0n}, B.Partner{9n, Game.West{}, 2n}, B.Partner{8n, Game.East{}, 0n}]}, B.Still{}, B.Smelt{10n, 10n, 0n, 38, 0n}, B.Stock{0n, 5n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Lift{8, M.Coal{}, [B.Partner{1n, Game.South{}, 2n}, B.Partner{8n, Game.West{}, 0n}, B.Partner{6n, Game.East{}, 0n}]}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 10n, 0n, 18, 0n}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Belt{M.One{M.Sand{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k104a_1_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 28n, B.Live{f0k104a_plant(), f0k104a_1_at45()}))):
  {==}

def f0k104a_1_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k104a_plant(), f0k104a_1_at0()}) == B.Live{f0k104a_plant(), f0k104a_1_at45()} : B.Live}:
  {==}

def f0k104a_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 28n), B.Live{f0k104a_plant(), f0k104a_1_at0()}))):
  Open.onward(45n, 28n, B.Live{f0k104a_plant(), f0k104a_1_at0()}, B.Live{f0k104a_plant(), f0k104a_1_at45()}, f0k104a_1_stage0(), f0k104a_1_from45())

def f0k104a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k104a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k104a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k104a_plant(), f0k104a_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k104a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k104a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k104a_plant(), f0k104a_start(_)} : B.Live}
  f0k104a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k104a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f0k104a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k104a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k104a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.open_sure(f0k104a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k104a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k104a_plant(), f0k104a_1_at0()}, f0k104a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k104a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k104a_1_from0())

def f3k104a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k104a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k104a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k104a_plant(), f0k104a_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k104a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k104a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k104a_plant()), f3k104a_start(_)} : B.Live}
  f3k104a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k104a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f3k104a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k104a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k104a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.turned_sure(f3k104a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k104a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k104a_plant(), f0k104a_1_at0()}, f3k104a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k104a_flat(), f3k104a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k104a_1_from0())

# ==== f0k105a: F0 K105 57 C Link-Unl-Inert-Unl-End-GateUnder ====

def f0k105a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), B.bool_at(o, 1n), True{}, True{}, B.bool_at(o, 4n), B.bool_at(o, 5n), True{}, True{}, True{}, True{}, True{}, True{}, B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k105a_plant() -> B.Plant:
  B.Plant{[B.Lifter{None{}, 11, 60}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.West{}}, B.Way{7n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{7n, Game.East{}}}, B.Sides{True{}, True{}, True{}, False{}}, [B.Way{0n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Lifter{None{}, 11, 60}, B.Gate{B.Under{}, None{}, B.Four{Some{2n}, Some{12n}, Some{6n}, Some{7n}}}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{4n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, False{}}, [B.Way{2n, Game.East{}}, B.Way{5n, Game.North{}}, B.Way{6n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{4n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{3n, Game.East{}}]}, B.Span{True{}, True{}, Some{B.Way{3n, Game.North{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.South{}}]}, B.Span{True{}, True{}, Some{B.Way{7n, Game.North{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.South{}}]}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Sand{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{30n, 59n}}]}

def f0k105a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.picks(B.Unloader{}, 2n, 1n, None{}, e0), Open.tile(B.Node{}, 5n, 0n, e1), Open.tile(B.Smelter{}, 9n, 0n, e2), Open.phase(2n, 0n, Some{Game.Link{8n, 0n}}, e3), Open.picks(B.Unloader{}, 5n, 1n, None{}, e4), Open.tile(B.Underflow{}, 8n, 1n, e5), Open.tile(B.Smelter{}, 6n, 0n, e6), Open.phase(8n, 0n, None{}, e7), Open.tile(B.Smelter{}, 3n, 0n, e8), Open.tile(B.Smelter{}, 0n, 0n, e9)]}, [P.Inlet{2n, 0n, Game.South{}, M.Sand{}, Rate.Rate{30n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Coal{}, Rate.Rate{30n, 0n}}], [P.Outlet{8n, 1n, Game.North{}}], [Game.Link{5n, 0n}]}

def f0k105a_start(+c5: B.Cell) -> B.State:
  B.State{[B.Lift{0, M.Silicon{}, [B.Partner{3n, Game.South{}, 0n}, B.Partner{8n, Game.East{}, 0n}, B.Partner{9n, Game.West{}, 0n}]}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.South{}, 0n}, B.Partner{6n, Game.East{}, 0n}, B.Partner{8n, Game.West{}, 0n}]}, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k105a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k105a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k105a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k105a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k105a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k105a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k105a_plant(), f0k105a_start(Blank.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f3k105a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.picks(B.Unloader{}, 1n, 8n, None{}, e0), Open.tile(B.Node{}, 0n, 5n, e1), Open.tile(B.Smelter{}, 0n, 0n, e2), Open.phase(0n, 8n, Some{Game.Link{0n, 2n}}, e3), Open.picks(B.Unloader{}, 1n, 5n, None{}, e4), Open.tile(B.Underflow{}, 1n, 2n, e5), Open.tile(B.Smelter{}, 0n, 3n, e6), Open.phase(0n, 2n, None{}, e7), Open.tile(B.Smelter{}, 0n, 6n, e8), Open.tile(B.Smelter{}, 0n, 9n, e9)]}, [P.Inlet{0n, 8n, Game.West{}, M.Sand{}, Rate.Rate{30n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Coal{}, Rate.Rate{30n, 0n}}], [P.Outlet{1n, 2n, Game.East{}}], [Game.Link{0n, 5n}]}

def f3k105a_start(+c5: B.Cell) -> B.State:
  B.State{[B.Lift{0, M.Silicon{}, [B.Partner{3n, Game.West{}, 0n}, B.Partner{8n, Game.South{}, 0n}, B.Partner{9n, Game.North{}, 0n}]}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.West{}, 0n}, B.Partner{6n, Game.South{}, 0n}, B.Partner{8n, Game.North{}, 0n}]}, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k105a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k105a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k105a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k105a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k105a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k105a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k105a_plant()), f3k105a_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f0k105a_flat() -> M.Yes(Turn.flat_plant(f0k105a_plant())):
  {==}

# ---- f0k105a_0: a leak after 73 ticks. e5 at 8, 1 starts with False{} ----

def f0k105a_0_at0() -> B.State:
  f0k105a_start(Open.turned(False{}))

def f0k105a_0_at45() -> B.State:
  B.State{[B.Lift{1, M.Coal{}, [B.Partner{3n, Game.South{}, 0n}, B.Partner{9n, Game.West{}, 2n}, B.Partner{8n, Game.East{}, 0n}]}, B.Still{}, B.Smelt{10n, 10n, 0n, 34, 0n}, B.Stock{5n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Lift{8, M.Sand{}, [B.Partner{1n, Game.South{}, 2n}, B.Partner{8n, Game.West{}, 0n}, B.Partner{6n, Game.East{}, 0n}]}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 5n, 0n, 12, 0n}, B.Stock{0n, 1n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{0n, 2n, 0n, 1, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Belt{M.One{M.Coal{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k105a_0_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 28n, B.Live{f0k105a_plant(), f0k105a_0_at45()}))):
  {==}

def f0k105a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k105a_plant(), f0k105a_0_at0()}) == B.Live{f0k105a_plant(), f0k105a_0_at45()} : B.Live}:
  {==}

def f0k105a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 28n), B.Live{f0k105a_plant(), f0k105a_0_at0()}))):
  Open.onward(45n, 28n, B.Live{f0k105a_plant(), f0k105a_0_at0()}, B.Live{f0k105a_plant(), f0k105a_0_at45()}, f0k105a_0_stage0(), f0k105a_0_from45())

def f0k105a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k105a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k105a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k105a_plant(), f0k105a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f0k105a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k105a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k105a_plant(), f0k105a_start(_)} : B.Live}
  f0k105a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k105a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f0k105a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k105a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k105a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.open_sure(f0k105a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k105a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k105a_plant(), f0k105a_0_at0()}, f0k105a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k105a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k105a_0_from0())

def f3k105a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k105a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k105a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k105a_plant(), f0k105a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f3k105a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k105a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k105a_plant()), f3k105a_start(_)} : B.Live}
  f3k105a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k105a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f3k105a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k105a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k105a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.turned_sure(f3k105a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k105a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k105a_plant(), f0k105a_0_at0()}, f3k105a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k105a_flat(), f3k105a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k105a_0_from0())

# ---- f0k105a_1: a leak after 73 ticks. e5 at 8, 1 starts with True{} ----

def f0k105a_1_at0() -> B.State:
  f0k105a_start(Open.turned(True{}))

def f0k105a_1_at45() -> B.State:
  B.State{[B.Lift{1, M.Coal{}, [B.Partner{3n, Game.South{}, 0n}, B.Partner{9n, Game.West{}, 2n}, B.Partner{8n, Game.East{}, 0n}]}, B.Still{}, B.Smelt{10n, 10n, 0n, 34, 0n}, B.Stock{5n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Lift{8, M.Sand{}, [B.Partner{1n, Game.South{}, 2n}, B.Partner{8n, Game.West{}, 0n}, B.Partner{6n, Game.East{}, 0n}]}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 5n, 0n, 12, 0n}, B.Stock{0n, 1n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{0n, 2n, 0n, 1, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Belt{M.One{M.Coal{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k105a_1_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 28n, B.Live{f0k105a_plant(), f0k105a_1_at45()}))):
  {==}

def f0k105a_1_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k105a_plant(), f0k105a_1_at0()}) == B.Live{f0k105a_plant(), f0k105a_1_at45()} : B.Live}:
  {==}

def f0k105a_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 28n), B.Live{f0k105a_plant(), f0k105a_1_at0()}))):
  Open.onward(45n, 28n, B.Live{f0k105a_plant(), f0k105a_1_at0()}, B.Live{f0k105a_plant(), f0k105a_1_at45()}, f0k105a_1_stage0(), f0k105a_1_from45())

def f0k105a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k105a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k105a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k105a_plant(), f0k105a_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k105a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k105a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k105a_plant(), f0k105a_start(_)} : B.Live}
  f0k105a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k105a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f0k105a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k105a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k105a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.open_sure(f0k105a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k105a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k105a_plant(), f0k105a_1_at0()}, f0k105a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k105a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k105a_1_from0())

def f3k105a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k105a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k105a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k105a_plant(), f0k105a_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k105a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k105a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k105a_plant()), f3k105a_start(_)} : B.Live}
  f3k105a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k105a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f3k105a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k105a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k105a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.turned_sure(f3k105a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k105a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k105a_plant(), f0k105a_1_at0()}, f3k105a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k105a_flat(), f3k105a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k105a_1_from0())

# ==== f0k106a: F0 K106 58 C Link-Unl-Unl-Inert-End-GateUnder ====

def f0k106a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), B.bool_at(o, 1n), True{}, True{}, B.bool_at(o, 4n), B.bool_at(o, 5n), True{}, True{}, True{}, True{}, True{}, True{}, B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k106a_plant() -> B.Plant:
  B.Plant{[B.Lifter{None{}, 11, 60}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.West{}}, B.Way{7n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{7n, Game.East{}}}, B.Sides{True{}, True{}, True{}, False{}}, [B.Way{0n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Lifter{None{}, 11, 60}, B.Gate{B.Under{}, None{}, B.Four{Some{2n}, Some{12n}, Some{6n}, Some{7n}}}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{4n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, False{}}, [B.Way{2n, Game.East{}}, B.Way{5n, Game.North{}}, B.Way{6n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{4n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{3n, Game.East{}}]}, B.Span{True{}, True{}, Some{B.Way{3n, Game.North{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.South{}}]}, B.Span{True{}, True{}, Some{B.Way{7n, Game.North{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.South{}}]}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Coal{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Sand{}, Rate.Rate{30n, 59n}}]}

def f0k106a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.picks(B.Unloader{}, 2n, 1n, None{}, e0), Open.tile(B.Node{}, 5n, 1n, e1), Open.tile(B.Smelter{}, 9n, 0n, e2), Open.phase(2n, 0n, Some{Game.Link{8n, 0n}}, e3), Open.picks(B.Unloader{}, 5n, 0n, None{}, e4), Open.tile(B.Underflow{}, 8n, 1n, e5), Open.tile(B.Smelter{}, 6n, 0n, e6), Open.phase(8n, 0n, None{}, e7), Open.tile(B.Smelter{}, 3n, 0n, e8), Open.tile(B.Smelter{}, 0n, 0n, e9)]}, [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, Rate.Rate{30n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Sand{}, Rate.Rate{30n, 0n}}], [P.Outlet{8n, 1n, Game.North{}}], [Game.Link{5n, 1n}]}

def f0k106a_start(+c5: B.Cell) -> B.State:
  B.State{[B.Lift{0, M.Silicon{}, [B.Partner{3n, Game.South{}, 0n}, B.Partner{8n, Game.East{}, 0n}, B.Partner{9n, Game.West{}, 0n}]}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.North{}, 0n}, B.Partner{6n, Game.East{}, 0n}, B.Partner{8n, Game.West{}, 0n}]}, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k106a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k106a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k106a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k106a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k106a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k106a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k106a_plant(), f0k106a_start(Blank.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f3k106a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.picks(B.Unloader{}, 1n, 8n, None{}, e0), Open.tile(B.Node{}, 1n, 5n, e1), Open.tile(B.Smelter{}, 0n, 0n, e2), Open.phase(0n, 8n, Some{Game.Link{0n, 2n}}, e3), Open.picks(B.Unloader{}, 0n, 5n, None{}, e4), Open.tile(B.Underflow{}, 1n, 2n, e5), Open.tile(B.Smelter{}, 0n, 3n, e6), Open.phase(0n, 2n, None{}, e7), Open.tile(B.Smelter{}, 0n, 6n, e8), Open.tile(B.Smelter{}, 0n, 9n, e9)]}, [P.Inlet{0n, 8n, Game.West{}, M.Coal{}, Rate.Rate{30n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Sand{}, Rate.Rate{30n, 0n}}], [P.Outlet{1n, 2n, Game.East{}}], [Game.Link{1n, 5n}]}

def f3k106a_start(+c5: B.Cell) -> B.State:
  B.State{[B.Lift{0, M.Silicon{}, [B.Partner{3n, Game.West{}, 0n}, B.Partner{8n, Game.South{}, 0n}, B.Partner{9n, Game.North{}, 0n}]}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.East{}, 0n}, B.Partner{6n, Game.South{}, 0n}, B.Partner{8n, Game.North{}, 0n}]}, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k106a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k106a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k106a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k106a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k106a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k106a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k106a_plant()), f3k106a_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f0k106a_flat() -> M.Yes(Turn.flat_plant(f0k106a_plant())):
  {==}

# ---- f0k106a_0: a leak after 73 ticks. e5 at 8, 1 starts with False{} ----

def f0k106a_0_at0() -> B.State:
  f0k106a_start(Open.turned(False{}))

def f0k106a_0_at45() -> B.State:
  B.State{[B.Lift{1, M.Sand{}, [B.Partner{3n, Game.South{}, 0n}, B.Partner{9n, Game.West{}, 2n}, B.Partner{8n, Game.East{}, 0n}]}, B.Still{}, B.Smelt{10n, 10n, 0n, 38, 0n}, B.Stock{0n, 5n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Lift{8, M.Coal{}, [B.Partner{1n, Game.North{}, 2n}, B.Partner{8n, Game.West{}, 0n}, B.Partner{6n, Game.East{}, 0n}]}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{5n, 10n, 0n, 18, 0n}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Belt{M.One{M.Sand{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k106a_0_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 28n, B.Live{f0k106a_plant(), f0k106a_0_at45()}))):
  {==}

def f0k106a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k106a_plant(), f0k106a_0_at0()}) == B.Live{f0k106a_plant(), f0k106a_0_at45()} : B.Live}:
  {==}

def f0k106a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 28n), B.Live{f0k106a_plant(), f0k106a_0_at0()}))):
  Open.onward(45n, 28n, B.Live{f0k106a_plant(), f0k106a_0_at0()}, B.Live{f0k106a_plant(), f0k106a_0_at45()}, f0k106a_0_stage0(), f0k106a_0_from45())

def f0k106a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k106a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k106a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k106a_plant(), f0k106a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f0k106a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k106a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k106a_plant(), f0k106a_start(_)} : B.Live}
  f0k106a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k106a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f0k106a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k106a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k106a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.open_sure(f0k106a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k106a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k106a_plant(), f0k106a_0_at0()}, f0k106a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k106a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k106a_0_from0())

def f3k106a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k106a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k106a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k106a_plant(), f0k106a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f3k106a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k106a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k106a_plant()), f3k106a_start(_)} : B.Live}
  f3k106a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k106a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f3k106a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k106a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k106a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.turned_sure(f3k106a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k106a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k106a_plant(), f0k106a_0_at0()}, f3k106a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k106a_flat(), f3k106a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k106a_0_from0())

# ---- f0k106a_1: a leak after 73 ticks. e5 at 8, 1 starts with True{} ----

def f0k106a_1_at0() -> B.State:
  f0k106a_start(Open.turned(True{}))

def f0k106a_1_at45() -> B.State:
  B.State{[B.Lift{1, M.Sand{}, [B.Partner{3n, Game.South{}, 0n}, B.Partner{9n, Game.West{}, 2n}, B.Partner{8n, Game.East{}, 0n}]}, B.Still{}, B.Smelt{10n, 10n, 0n, 38, 0n}, B.Stock{0n, 5n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Lift{8, M.Coal{}, [B.Partner{1n, Game.North{}, 2n}, B.Partner{8n, Game.West{}, 0n}, B.Partner{6n, Game.East{}, 0n}]}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{5n, 10n, 0n, 18, 0n}, B.Stock{1n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Belt{M.One{M.Sand{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k106a_1_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 28n, B.Live{f0k106a_plant(), f0k106a_1_at45()}))):
  {==}

def f0k106a_1_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k106a_plant(), f0k106a_1_at0()}) == B.Live{f0k106a_plant(), f0k106a_1_at45()} : B.Live}:
  {==}

def f0k106a_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 28n), B.Live{f0k106a_plant(), f0k106a_1_at0()}))):
  Open.onward(45n, 28n, B.Live{f0k106a_plant(), f0k106a_1_at0()}, B.Live{f0k106a_plant(), f0k106a_1_at45()}, f0k106a_1_stage0(), f0k106a_1_from45())

def f0k106a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k106a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k106a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k106a_plant(), f0k106a_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k106a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k106a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k106a_plant(), f0k106a_start(_)} : B.Live}
  f0k106a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k106a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f0k106a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k106a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k106a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.open_sure(f0k106a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k106a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k106a_plant(), f0k106a_1_at0()}, f0k106a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k106a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k106a_1_from0())

def f3k106a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k106a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k106a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k106a_plant(), f0k106a_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k106a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k106a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k106a_plant()), f3k106a_start(_)} : B.Live}
  f3k106a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k106a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f3k106a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k106a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k106a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.turned_sure(f3k106a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k106a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k106a_plant(), f0k106a_1_at0()}, f3k106a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k106a_flat(), f3k106a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k106a_1_from0())

# ==== f0k107a: F0 K107 59 C Link-Unl-Unl-Inert-End-GateUnder ====

def f0k107a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), B.bool_at(o, 1n), True{}, True{}, B.bool_at(o, 4n), B.bool_at(o, 5n), True{}, True{}, True{}, True{}, True{}, True{}, B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k107a_plant() -> B.Plant:
  B.Plant{[B.Lifter{None{}, 11, 60}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.West{}}, B.Way{7n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{7n, Game.East{}}}, B.Sides{True{}, True{}, True{}, False{}}, [B.Way{0n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Lifter{None{}, 11, 60}, B.Gate{B.Under{}, None{}, B.Four{Some{2n}, Some{12n}, Some{6n}, Some{7n}}}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{4n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, False{}}, [B.Way{2n, Game.East{}}, B.Way{5n, Game.North{}}, B.Way{6n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{4n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{3n, Game.East{}}]}, B.Span{True{}, True{}, Some{B.Way{3n, Game.North{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.South{}}]}, B.Span{True{}, True{}, Some{B.Way{7n, Game.North{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.South{}}]}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{11n}, False{}}, B.Sink{}], [B.Feed{Some{10n}, Game.North{}, 13n, M.Sand{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.North{}, 14n, M.Coal{}, Rate.Rate{30n, 59n}}]}

def f0k107a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.picks(B.Unloader{}, 2n, 1n, None{}, e0), Open.tile(B.Node{}, 5n, 1n, e1), Open.tile(B.Smelter{}, 9n, 0n, e2), Open.phase(2n, 0n, Some{Game.Link{8n, 0n}}, e3), Open.picks(B.Unloader{}, 5n, 0n, None{}, e4), Open.tile(B.Underflow{}, 8n, 1n, e5), Open.tile(B.Smelter{}, 6n, 0n, e6), Open.phase(8n, 0n, None{}, e7), Open.tile(B.Smelter{}, 3n, 0n, e8), Open.tile(B.Smelter{}, 0n, 0n, e9)]}, [P.Inlet{2n, 0n, Game.South{}, M.Sand{}, Rate.Rate{30n, 0n}}, P.Inlet{8n, 0n, Game.South{}, M.Coal{}, Rate.Rate{30n, 0n}}], [P.Outlet{8n, 1n, Game.North{}}], [Game.Link{5n, 1n}]}

def f0k107a_start(+c5: B.Cell) -> B.State:
  B.State{[B.Lift{0, M.Silicon{}, [B.Partner{3n, Game.South{}, 0n}, B.Partner{8n, Game.East{}, 0n}, B.Partner{9n, Game.West{}, 0n}]}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.North{}, 0n}, B.Partner{6n, Game.East{}, 0n}, B.Partner{8n, Game.West{}, 0n}]}, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k107a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k107a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k107a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k107a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k107a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k107a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k107a_plant(), f0k107a_start(Blank.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f3k107a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.picks(B.Unloader{}, 1n, 8n, None{}, e0), Open.tile(B.Node{}, 1n, 5n, e1), Open.tile(B.Smelter{}, 0n, 0n, e2), Open.phase(0n, 8n, Some{Game.Link{0n, 2n}}, e3), Open.picks(B.Unloader{}, 0n, 5n, None{}, e4), Open.tile(B.Underflow{}, 1n, 2n, e5), Open.tile(B.Smelter{}, 0n, 3n, e6), Open.phase(0n, 2n, None{}, e7), Open.tile(B.Smelter{}, 0n, 6n, e8), Open.tile(B.Smelter{}, 0n, 9n, e9)]}, [P.Inlet{0n, 8n, Game.West{}, M.Sand{}, Rate.Rate{30n, 0n}}, P.Inlet{0n, 2n, Game.West{}, M.Coal{}, Rate.Rate{30n, 0n}}], [P.Outlet{1n, 2n, Game.East{}}], [Game.Link{1n, 5n}]}

def f3k107a_start(+c5: B.Cell) -> B.State:
  B.State{[B.Lift{0, M.Silicon{}, [B.Partner{3n, Game.West{}, 0n}, B.Partner{8n, Game.South{}, 0n}, B.Partner{9n, Game.North{}, 0n}]}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.East{}, 0n}, B.Partner{6n, Game.South{}, 0n}, B.Partner{8n, Game.North{}, 0n}]}, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k107a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k107a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k107a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k107a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k107a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k107a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k107a_plant()), f3k107a_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f0k107a_flat() -> M.Yes(Turn.flat_plant(f0k107a_plant())):
  {==}

# ---- f0k107a_0: a leak after 73 ticks. e5 at 8, 1 starts with False{} ----

def f0k107a_0_at0() -> B.State:
  f0k107a_start(Open.turned(False{}))

def f0k107a_0_at45() -> B.State:
  B.State{[B.Lift{1, M.Coal{}, [B.Partner{3n, Game.South{}, 0n}, B.Partner{9n, Game.West{}, 2n}, B.Partner{8n, Game.East{}, 0n}]}, B.Still{}, B.Smelt{10n, 10n, 0n, 34, 0n}, B.Stock{5n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Lift{8, M.Sand{}, [B.Partner{1n, Game.North{}, 2n}, B.Partner{8n, Game.West{}, 0n}, B.Partner{6n, Game.East{}, 0n}]}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 5n, 0n, 12, 0n}, B.Stock{0n, 1n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{0n, 2n, 0n, 1, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Belt{M.One{M.Coal{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k107a_0_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 28n, B.Live{f0k107a_plant(), f0k107a_0_at45()}))):
  {==}

def f0k107a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k107a_plant(), f0k107a_0_at0()}) == B.Live{f0k107a_plant(), f0k107a_0_at45()} : B.Live}:
  {==}

def f0k107a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 28n), B.Live{f0k107a_plant(), f0k107a_0_at0()}))):
  Open.onward(45n, 28n, B.Live{f0k107a_plant(), f0k107a_0_at0()}, B.Live{f0k107a_plant(), f0k107a_0_at45()}, f0k107a_0_stage0(), f0k107a_0_from45())

def f0k107a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k107a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k107a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k107a_plant(), f0k107a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f0k107a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k107a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k107a_plant(), f0k107a_start(_)} : B.Live}
  f0k107a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k107a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f0k107a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k107a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k107a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.open_sure(f0k107a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k107a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k107a_plant(), f0k107a_0_at0()}, f0k107a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k107a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k107a_0_from0())

def f3k107a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k107a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k107a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k107a_plant(), f0k107a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f3k107a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k107a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k107a_plant()), f3k107a_start(_)} : B.Live}
  f3k107a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k107a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f3k107a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k107a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k107a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.turned_sure(f3k107a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k107a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k107a_plant(), f0k107a_0_at0()}, f3k107a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k107a_flat(), f3k107a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k107a_0_from0())

# ---- f0k107a_1: a leak after 73 ticks. e5 at 8, 1 starts with True{} ----

def f0k107a_1_at0() -> B.State:
  f0k107a_start(Open.turned(True{}))

def f0k107a_1_at45() -> B.State:
  B.State{[B.Lift{1, M.Coal{}, [B.Partner{3n, Game.South{}, 0n}, B.Partner{9n, Game.West{}, 2n}, B.Partner{8n, Game.East{}, 0n}]}, B.Still{}, B.Smelt{10n, 10n, 0n, 34, 0n}, B.Stock{5n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Lift{8, M.Sand{}, [B.Partner{1n, Game.North{}, 2n}, B.Partner{8n, Game.West{}, 0n}, B.Partner{6n, Game.East{}, 0n}]}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 5n, 0n, 12, 0n}, B.Stock{0n, 1n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{0n, 2n, 0n, 1, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Belt{M.One{M.Coal{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k107a_1_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 28n, B.Live{f0k107a_plant(), f0k107a_1_at45()}))):
  {==}

def f0k107a_1_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k107a_plant(), f0k107a_1_at0()}) == B.Live{f0k107a_plant(), f0k107a_1_at45()} : B.Live}:
  {==}

def f0k107a_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 28n), B.Live{f0k107a_plant(), f0k107a_1_at0()}))):
  Open.onward(45n, 28n, B.Live{f0k107a_plant(), f0k107a_1_at0()}, B.Live{f0k107a_plant(), f0k107a_1_at45()}, f0k107a_1_stage0(), f0k107a_1_from45())

def f0k107a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k107a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k107a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k107a_plant(), f0k107a_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f0k107a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k107a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k107a_plant(), f0k107a_start(_)} : B.Live}
  f0k107a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k107a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f0k107a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k107a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k107a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.open_sure(f0k107a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k107a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k107a_plant(), f0k107a_1_at0()}, f0k107a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k107a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k107a_1_from0())

def f3k107a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k107a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k107a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k107a_plant(), f0k107a_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f3k107a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k107a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k107a_plant()), f3k107a_start(_)} : B.Live}
  f3k107a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k107a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f3k107a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k107a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k107a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.turned_sure(f3k107a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k107a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k107a_plant(), f0k107a_1_at0()}, f3k107a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k107a_flat(), f3k107a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f0k107a_1_from0())
