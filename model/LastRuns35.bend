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

# ==== f0k108a: F0 K108 60 C Unl-Link-Inert-Unl-GateUnder-End ====

def f0k108a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, True{}, B.bool_at(o, 4n), True{}, True{}, B.bool_at(o, 7n), B.bool_at(o, 8n), True{}, True{}, True{}, B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k108a_plant() -> B.Plant:
  B.Plant{[B.Lifter{None{}, 11, 60}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, False{}, False{}, True{}}, [B.Way{1n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{4n, Game.East{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Lifter{None{}, 11, 60}, B.Gate{B.Under{}, None{}, B.Four{Some{5n}, Some{2n}, Some{1n}, Some{12n}}}, B.Span{True{}, True{}, Some{B.Way{2n, Game.East{}}}, B.Sides{True{}, False{}, True{}, True{}}, [B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{6n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{9n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.North{}}]}, B.Span{True{}, True{}, Some{B.Way{2n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.North{}}]}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, False{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Coal{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Sand{}, Rate.Rate{30n, 59n}}]}

def f0k108a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.picks(B.Unloader{}, 2n, 0n, None{}, e0), Open.tile(B.Smelter{}, 6n, 0n, e1), Open.phase(8n, 1n, None{}, e2), Open.tile(B.Smelter{}, 3n, 0n, e3), Open.tile(B.Node{}, 5n, 0n, e4), Open.tile(B.Smelter{}, 9n, 0n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.picks(B.Unloader{}, 5n, 1n, None{}, e7), Open.tile(B.Underflow{}, 8n, 0n, e8), Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e9)]}, [P.Inlet{2n, 1n, Game.North{}, M.Coal{}, Rate.Rate{30n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{30n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}], [Game.Link{5n, 0n}]}

def f0k108a_start(+c8: B.Cell) -> B.State:
  B.State{[B.Lift{0, M.Silicon{}, [B.Partner{3n, Game.East{}, 0n}, B.Partner{6n, Game.West{}, 0n}, B.Partner{9n, Game.North{}, 0n}]}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.East{}, 0n}, B.Partner{3n, Game.West{}, 0n}, B.Partner{4n, Game.South{}, 0n}]}, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k108a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k108a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k108a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k108a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k108a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k108a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k108a_plant(), f0k108a_start(Blank.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f3k108a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.picks(B.Unloader{}, 0n, 8n, None{}, e0), Open.tile(B.Smelter{}, 0n, 3n, e1), Open.phase(1n, 2n, None{}, e2), Open.tile(B.Smelter{}, 0n, 6n, e3), Open.tile(B.Node{}, 0n, 5n, e4), Open.tile(B.Smelter{}, 0n, 0n, e5), Open.tile(B.Smelter{}, 0n, 9n, e6), Open.picks(B.Unloader{}, 1n, 5n, None{}, e7), Open.tile(B.Underflow{}, 0n, 2n, e8), Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e9)]}, [P.Inlet{1n, 8n, Game.East{}, M.Coal{}, Rate.Rate{30n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Sand{}, Rate.Rate{30n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}], [Game.Link{0n, 5n}]}

def f3k108a_start(+c8: B.Cell) -> B.State:
  B.State{[B.Lift{0, M.Silicon{}, [B.Partner{3n, Game.South{}, 0n}, B.Partner{6n, Game.North{}, 0n}, B.Partner{9n, Game.East{}, 0n}]}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.South{}, 0n}, B.Partner{3n, Game.North{}, 0n}, B.Partner{4n, Game.West{}, 0n}]}, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k108a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k108a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k108a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k108a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k108a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k108a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k108a_plant()), f3k108a_start(BlankN.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f0k108a_flat() -> M.Yes(Turn.flat_plant(f0k108a_plant())):
  {==}

# ---- f0k108a_0: a leak after 74 ticks. e8 at 8, 0 starts with False{} ----

def f0k108a_0_at0() -> B.State:
  f0k108a_start(Open.turned(False{}))

def f0k108a_0_at45() -> B.State:
  B.State{[B.Lift{47, M.Sand{}, [B.Partner{9n, Game.North{}, 0n}, B.Partner{6n, Game.West{}, 2n}, B.Partner{3n, Game.East{}, 0n}]}, B.Smelt{4n, 10n, 0n, 8, 0n}, B.Stock{1n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 10n, 0n, 39, 0n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Lift{58, M.Sand{}, [B.Partner{3n, Game.West{}, 0n}, B.Partner{4n, Game.South{}, 2n}, B.Partner{1n, Game.East{}, 0n}]}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 6n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k108a_0_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 29n, B.Live{f0k108a_plant(), f0k108a_0_at45()}))):
  {==}

def f0k108a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k108a_plant(), f0k108a_0_at0()}) == B.Live{f0k108a_plant(), f0k108a_0_at45()} : B.Live}:
  {==}

def f0k108a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 29n), B.Live{f0k108a_plant(), f0k108a_0_at0()}))):
  Open.onward(45n, 29n, B.Live{f0k108a_plant(), f0k108a_0_at0()}, B.Live{f0k108a_plant(), f0k108a_0_at45()}, f0k108a_0_stage0(), f0k108a_0_from45())

def f0k108a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k108a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k108a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k108a_plant(), f0k108a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f0k108a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k108a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k108a_plant(), f0k108a_start(_)} : B.Live}
  f0k108a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k108a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f0k108a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k108a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k108a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8):
  Sure.open_sure(f0k108a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k108a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k108a_plant(), f0k108a_0_at0()}, f0k108a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k108a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8), f0k108a_0_from0())

def f3k108a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k108a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k108a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k108a_plant(), f0k108a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f3k108a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k108a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k108a_plant()), f3k108a_start(_)} : B.Live}
  f3k108a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k108a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f3k108a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k108a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k108a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8):
  Sure.turned_sure(f3k108a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k108a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k108a_plant(), f0k108a_0_at0()}, f3k108a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k108a_flat(), f3k108a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8), f0k108a_0_from0())

# ==== f0k108b: F0 K108 60 C Unl-Link-Inert-Unl-GateUnder-End ====

def f0k108b_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, True{}, True{}, True{}, B.bool_at(o, 4n), True{}, B.bool_at(o, 6n), B.bool_at(o, 7n), True{}, B.bool_at(o, 9n), True{}, True{}, B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k108b_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{5n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{7n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Lifter{None{}, 11, 60}, B.Span{True{}, True{}, Some{B.Way{8n, Game.East{}}}, B.Sides{True{}, False{}, True{}, True{}}, [B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{4n, Game.South{}}]}, B.Lifter{None{}, 11, 60}, B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{8n}, Some{2n}, Some{12n}}}, B.Span{True{}, True{}, None{}, B.Sides{True{}, False{}, False{}, True{}}, [B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{7n, Game.South{}}]}, B.Fixed{}, B.Span{True{}, True{}, Some{B.Way{5n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.North{}}]}, B.Span{True{}, True{}, Some{B.Way{8n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.North{}}]}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, False{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Coal{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Sand{}, Rate.Rate{30n, 59n}}]}

def f0k108b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 0n, e0), Open.tile(B.Smelter{}, 3n, 0n, e1), Open.tile(B.Smelter{}, 6n, 0n, e2), Open.tile(B.Smelter{}, 9n, 0n, e3), Open.picks(B.Unloader{}, 2n, 0n, None{}, e4), Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e5), Open.picks(B.Unloader{}, 5n, 1n, None{}, e6), Open.tile(B.Underflow{}, 8n, 0n, e7), Open.phase(8n, 1n, None{}, e8), Open.tile(B.Node{}, 5n, 0n, e9)]}, [P.Inlet{2n, 1n, Game.North{}, M.Coal{}, Rate.Rate{30n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{30n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}], [Game.Link{5n, 0n}]}

def f0k108b_start(+c7: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.West{}, 0n}, B.Partner{1n, Game.East{}, 0n}, B.Partner{5n, Game.North{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.West{}, 0n}, B.Partner{2n, Game.East{}, 0n}, B.Partner{9n, Game.South{}, 0n}]}, c7, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k108b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k108b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k108b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k108b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k108b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k108b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k108b_plant(), f0k108b_start(Blank.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f3k108b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 9n, e0), Open.tile(B.Smelter{}, 0n, 6n, e1), Open.tile(B.Smelter{}, 0n, 3n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.picks(B.Unloader{}, 0n, 8n, None{}, e4), Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e5), Open.picks(B.Unloader{}, 1n, 5n, None{}, e6), Open.tile(B.Underflow{}, 0n, 2n, e7), Open.phase(1n, 2n, None{}, e8), Open.tile(B.Node{}, 0n, 5n, e9)]}, [P.Inlet{1n, 8n, Game.East{}, M.Coal{}, Rate.Rate{30n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Sand{}, Rate.Rate{30n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}], [Game.Link{0n, 5n}]}

def f3k108b_start(+c7: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.North{}, 0n}, B.Partner{1n, Game.South{}, 0n}, B.Partner{5n, Game.East{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.North{}, 0n}, B.Partner{2n, Game.South{}, 0n}, B.Partner{9n, Game.West{}, 0n}]}, c7, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k108b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k108b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k108b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k108b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k108b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k108b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k108b_plant()), f3k108b_start(BlankN.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f0k108b_flat() -> M.Yes(Turn.flat_plant(f0k108b_plant())):
  {==}

# ---- f0k108b_1: a leak after 73 ticks. e7 at 8, 0 starts with True{} ----

def f0k108b_1_at0() -> B.State:
  f0k108b_start(Open.turned(True{}))

def f0k108b_1_at45() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{5n, 10n, 0n, 19, 0n}, B.Smelt{10n, 10n, 0n, 38, 0n}, B.Lift{1, M.Sand{}, [B.Partner{5n, Game.North{}, 0n}, B.Partner{0n, Game.West{}, 2n}, B.Partner{1n, Game.East{}, 0n}]}, B.Stock{0n, 5n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Lift{8, M.Coal{}, [B.Partner{9n, Game.South{}, 2n}, B.Partner{1n, Game.West{}, 0n}, B.Partner{2n, Game.East{}, 0n}]}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Belt{M.One{M.Sand{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k108b_1_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 28n, B.Live{f0k108b_plant(), f0k108b_1_at45()}))):
  {==}

def f0k108b_1_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k108b_plant(), f0k108b_1_at0()}) == B.Live{f0k108b_plant(), f0k108b_1_at45()} : B.Live}:
  {==}

def f0k108b_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 28n), B.Live{f0k108b_plant(), f0k108b_1_at0()}))):
  Open.onward(45n, 28n, B.Live{f0k108b_plant(), f0k108b_1_at0()}, B.Live{f0k108b_plant(), f0k108b_1_at45()}, f0k108b_1_stage0(), f0k108b_1_from45())

def f0k108b_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k108b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k108b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k108b_plant(), f0k108b_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f0k108b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k108b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k108b_plant(), f0k108b_start(_)} : B.Live}
  f0k108b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k108b_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h7: {Open.half(Open.rot(e7)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f0k108b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k108b_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k108b_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7):
  Sure.open_sure(f0k108b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k108b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k108b_plant(), f0k108b_1_at0()}, f0k108b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k108b_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7), f0k108b_1_from0())

def f3k108b_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k108b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k108b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k108b_plant(), f0k108b_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f3k108b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k108b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k108b_plant()), f3k108b_start(_)} : B.Live}
  f3k108b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k108b_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f3k108b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k108b_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k108b_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7):
  Sure.turned_sure(f3k108b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k108b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k108b_plant(), f0k108b_1_at0()}, f3k108b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k108b_flat(), f3k108b_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7), f0k108b_1_from0())

# ==== f0k109a: F0 K109 61 C Unl-Link-Inert-Unl-GateUnder-End ====

def f0k109a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, True{}, True{}, True{}, B.bool_at(o, 4n), True{}, B.bool_at(o, 6n), B.bool_at(o, 7n), True{}, B.bool_at(o, 9n), True{}, True{}, B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k109a_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{5n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{7n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Lifter{None{}, 11, 60}, B.Span{True{}, True{}, Some{B.Way{8n, Game.East{}}}, B.Sides{True{}, False{}, True{}, True{}}, [B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{4n, Game.South{}}]}, B.Lifter{None{}, 11, 60}, B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{8n}, Some{2n}, Some{12n}}}, B.Span{True{}, True{}, None{}, B.Sides{True{}, False{}, False{}, True{}}, [B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{7n, Game.South{}}]}, B.Fixed{}, B.Span{True{}, True{}, Some{B.Way{5n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.North{}}]}, B.Span{True{}, True{}, Some{B.Way{8n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.North{}}]}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, False{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Sand{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Coal{}, Rate.Rate{30n, 59n}}]}

def f0k109a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 0n, e0), Open.tile(B.Smelter{}, 3n, 0n, e1), Open.tile(B.Smelter{}, 6n, 0n, e2), Open.tile(B.Smelter{}, 9n, 0n, e3), Open.picks(B.Unloader{}, 2n, 0n, None{}, e4), Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e5), Open.picks(B.Unloader{}, 5n, 1n, None{}, e6), Open.tile(B.Underflow{}, 8n, 0n, e7), Open.phase(8n, 1n, None{}, e8), Open.tile(B.Node{}, 5n, 0n, e9)]}, [P.Inlet{2n, 1n, Game.North{}, M.Sand{}, Rate.Rate{30n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Coal{}, Rate.Rate{30n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}], [Game.Link{5n, 0n}]}

def f0k109a_start(+c7: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.West{}, 0n}, B.Partner{1n, Game.East{}, 0n}, B.Partner{5n, Game.North{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.West{}, 0n}, B.Partner{2n, Game.East{}, 0n}, B.Partner{9n, Game.South{}, 0n}]}, c7, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k109a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k109a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k109a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k109a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k109a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k109a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k109a_plant(), f0k109a_start(Blank.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f3k109a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 9n, e0), Open.tile(B.Smelter{}, 0n, 6n, e1), Open.tile(B.Smelter{}, 0n, 3n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.picks(B.Unloader{}, 0n, 8n, None{}, e4), Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e5), Open.picks(B.Unloader{}, 1n, 5n, None{}, e6), Open.tile(B.Underflow{}, 0n, 2n, e7), Open.phase(1n, 2n, None{}, e8), Open.tile(B.Node{}, 0n, 5n, e9)]}, [P.Inlet{1n, 8n, Game.East{}, M.Sand{}, Rate.Rate{30n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Coal{}, Rate.Rate{30n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}], [Game.Link{0n, 5n}]}

def f3k109a_start(+c7: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.North{}, 0n}, B.Partner{1n, Game.South{}, 0n}, B.Partner{5n, Game.East{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.North{}, 0n}, B.Partner{2n, Game.South{}, 0n}, B.Partner{9n, Game.West{}, 0n}]}, c7, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k109a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k109a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k109a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k109a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k109a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k109a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k109a_plant()), f3k109a_start(BlankN.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f0k109a_flat() -> M.Yes(Turn.flat_plant(f0k109a_plant())):
  {==}

# ---- f0k109a_0: a leak after 74 ticks. e7 at 8, 0 starts with False{} ----

def f0k109a_0_at0() -> B.State:
  f0k109a_start(Open.turned(False{}))

def f0k109a_0_at45() -> B.State:
  B.State{[B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 2, 0n}, B.Smelt{10n, 5n, 0n, 13, 0n}, B.Smelt{10n, 10n, 0n, 36, 0n}, B.Lift{34, M.Coal{}, [B.Partner{0n, Game.West{}, 0n}, B.Partner{5n, Game.North{}, 2n}, B.Partner{1n, Game.East{}, 0n}]}, B.Stock{4n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Lift{46, M.Sand{}, [B.Partner{9n, Game.South{}, 2n}, B.Partner{1n, Game.West{}, 0n}, B.Partner{2n, Game.East{}, 0n}]}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k109a_0_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 29n, B.Live{f0k109a_plant(), f0k109a_0_at45()}))):
  {==}

def f0k109a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k109a_plant(), f0k109a_0_at0()}) == B.Live{f0k109a_plant(), f0k109a_0_at45()} : B.Live}:
  {==}

def f0k109a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 29n), B.Live{f0k109a_plant(), f0k109a_0_at0()}))):
  Open.onward(45n, 29n, B.Live{f0k109a_plant(), f0k109a_0_at0()}, B.Live{f0k109a_plant(), f0k109a_0_at45()}, f0k109a_0_stage0(), f0k109a_0_from45())

def f0k109a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k109a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k109a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k109a_plant(), f0k109a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f0k109a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k109a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k109a_plant(), f0k109a_start(_)} : B.Live}
  f0k109a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k109a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h7: {Open.half(Open.rot(e7)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f0k109a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k109a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k109a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7):
  Sure.open_sure(f0k109a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k109a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k109a_plant(), f0k109a_0_at0()}, f0k109a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k109a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7), f0k109a_0_from0())

def f3k109a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k109a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k109a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k109a_plant(), f0k109a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f3k109a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k109a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k109a_plant()), f3k109a_start(_)} : B.Live}
  f3k109a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k109a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f3k109a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k109a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k109a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7):
  Sure.turned_sure(f3k109a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k109a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k109a_plant(), f0k109a_0_at0()}, f3k109a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k109a_flat(), f3k109a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7), f0k109a_0_from0())

# ---- f0k109a_1: a leak after 73 ticks. e7 at 8, 0 starts with True{} ----

def f0k109a_1_at0() -> B.State:
  f0k109a_start(Open.turned(True{}))

def f0k109a_1_at45() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 1, 0n}, B.Smelt{10n, 5n, 0n, 11, 0n}, B.Smelt{10n, 10n, 0n, 34, 0n}, B.Lift{1, M.Coal{}, [B.Partner{5n, Game.North{}, 0n}, B.Partner{0n, Game.West{}, 2n}, B.Partner{1n, Game.East{}, 0n}]}, B.Stock{5n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Lift{8, M.Sand{}, [B.Partner{9n, Game.South{}, 2n}, B.Partner{1n, Game.West{}, 0n}, B.Partner{2n, Game.East{}, 0n}]}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Belt{M.One{M.Coal{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k109a_1_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 28n, B.Live{f0k109a_plant(), f0k109a_1_at45()}))):
  {==}

def f0k109a_1_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k109a_plant(), f0k109a_1_at0()}) == B.Live{f0k109a_plant(), f0k109a_1_at45()} : B.Live}:
  {==}

def f0k109a_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 28n), B.Live{f0k109a_plant(), f0k109a_1_at0()}))):
  Open.onward(45n, 28n, B.Live{f0k109a_plant(), f0k109a_1_at0()}, B.Live{f0k109a_plant(), f0k109a_1_at45()}, f0k109a_1_stage0(), f0k109a_1_from45())

def f0k109a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k109a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k109a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k109a_plant(), f0k109a_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f0k109a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k109a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k109a_plant(), f0k109a_start(_)} : B.Live}
  f0k109a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k109a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h7: {Open.half(Open.rot(e7)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f0k109a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k109a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k109a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7):
  Sure.open_sure(f0k109a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k109a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k109a_plant(), f0k109a_1_at0()}, f0k109a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k109a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7), f0k109a_1_from0())

def f3k109a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k109a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k109a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k109a_plant(), f0k109a_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f3k109a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k109a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k109a_plant()), f3k109a_start(_)} : B.Live}
  f3k109a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k109a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f3k109a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k109a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k109a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7):
  Sure.turned_sure(f3k109a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k109a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k109a_plant(), f0k109a_1_at0()}, f3k109a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k109a_flat(), f3k109a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7), f0k109a_1_from0())

# ==== f0k110a: F0 K110 62 C Unl-Link-Unl-Inert-GateUnder-End ====

def f0k110a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, True{}, True{}, B.bool_at(o, 4n), True{}, True{}, B.bool_at(o, 7n), B.bool_at(o, 8n), True{}, True{}, True{}, B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k110a_plant() -> B.Plant:
  B.Plant{[B.Lifter{None{}, 11, 60}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, False{}, False{}, True{}}, [B.Way{1n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{8n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{4n, Game.East{}}, B.Way{7n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Lifter{None{}, 11, 60}, B.Gate{B.Under{}, None{}, B.Four{Some{5n}, Some{2n}, Some{1n}, Some{12n}}}, B.Span{True{}, True{}, Some{B.Way{2n, Game.East{}}}, B.Sides{True{}, False{}, True{}, True{}}, [B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{6n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{9n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.North{}}]}, B.Span{True{}, True{}, Some{B.Way{2n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.North{}}]}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, False{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Coal{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Sand{}, Rate.Rate{30n, 59n}}]}

def f0k110a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.picks(B.Unloader{}, 2n, 0n, None{}, e0), Open.tile(B.Smelter{}, 6n, 0n, e1), Open.phase(8n, 1n, None{}, e2), Open.tile(B.Smelter{}, 3n, 0n, e3), Open.tile(B.Node{}, 5n, 1n, e4), Open.tile(B.Smelter{}, 9n, 0n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.picks(B.Unloader{}, 5n, 0n, None{}, e7), Open.tile(B.Underflow{}, 8n, 0n, e8), Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e9)]}, [P.Inlet{2n, 1n, Game.North{}, M.Coal{}, Rate.Rate{30n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{30n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}], [Game.Link{5n, 1n}]}

def f0k110a_start(+c8: B.Cell) -> B.State:
  B.State{[B.Lift{0, M.Silicon{}, [B.Partner{3n, Game.East{}, 0n}, B.Partner{6n, Game.West{}, 0n}, B.Partner{9n, Game.North{}, 0n}]}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.East{}, 0n}, B.Partner{3n, Game.West{}, 0n}, B.Partner{4n, Game.North{}, 0n}]}, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k110a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k110a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k110a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k110a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k110a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k110a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k110a_plant(), f0k110a_start(Blank.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f3k110a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.picks(B.Unloader{}, 0n, 8n, None{}, e0), Open.tile(B.Smelter{}, 0n, 3n, e1), Open.phase(1n, 2n, None{}, e2), Open.tile(B.Smelter{}, 0n, 6n, e3), Open.tile(B.Node{}, 1n, 5n, e4), Open.tile(B.Smelter{}, 0n, 0n, e5), Open.tile(B.Smelter{}, 0n, 9n, e6), Open.picks(B.Unloader{}, 0n, 5n, None{}, e7), Open.tile(B.Underflow{}, 0n, 2n, e8), Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e9)]}, [P.Inlet{1n, 8n, Game.East{}, M.Coal{}, Rate.Rate{30n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Sand{}, Rate.Rate{30n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}], [Game.Link{1n, 5n}]}

def f3k110a_start(+c8: B.Cell) -> B.State:
  B.State{[B.Lift{0, M.Silicon{}, [B.Partner{3n, Game.South{}, 0n}, B.Partner{6n, Game.North{}, 0n}, B.Partner{9n, Game.East{}, 0n}]}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.South{}, 0n}, B.Partner{3n, Game.North{}, 0n}, B.Partner{4n, Game.East{}, 0n}]}, c8, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k110a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k110a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k110a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k110a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k110a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k110a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k110a_plant()), f3k110a_start(BlankN.e_Cell(B.flips_of(Open.rot(e8))))} : B.Live}:
  {==}

def f0k110a_flat() -> M.Yes(Turn.flat_plant(f0k110a_plant())):
  {==}

# ---- f0k110a_0: a leak after 74 ticks. e8 at 8, 0 starts with False{} ----

def f0k110a_0_at0() -> B.State:
  f0k110a_start(Open.turned(False{}))

def f0k110a_0_at45() -> B.State:
  B.State{[B.Lift{47, M.Sand{}, [B.Partner{9n, Game.North{}, 0n}, B.Partner{6n, Game.West{}, 2n}, B.Partner{3n, Game.East{}, 0n}]}, B.Smelt{4n, 10n, 0n, 8, 0n}, B.Stock{1n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{10n, 10n, 0n, 39, 0n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Lift{58, M.Sand{}, [B.Partner{3n, Game.West{}, 0n}, B.Partner{4n, Game.North{}, 2n}, B.Partner{1n, Game.East{}, 0n}]}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 6n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k110a_0_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 29n, B.Live{f0k110a_plant(), f0k110a_0_at45()}))):
  {==}

def f0k110a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k110a_plant(), f0k110a_0_at0()}) == B.Live{f0k110a_plant(), f0k110a_0_at45()} : B.Live}:
  {==}

def f0k110a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 29n), B.Live{f0k110a_plant(), f0k110a_0_at0()}))):
  Open.onward(45n, 29n, B.Live{f0k110a_plant(), f0k110a_0_at0()}, B.Live{f0k110a_plant(), f0k110a_0_at45()}, f0k110a_0_stage0(), f0k110a_0_from45())

def f0k110a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h8: {Open.half(Open.rot(e8)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k110a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k110a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k110a_plant(), f0k110a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e8), False{}, h8) : {Blank.e_Live(Canon.fresh(f0k110a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k110a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k110a_plant(), f0k110a_start(_)} : B.Live}
  f0k110a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k110a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f0k110a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k110a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k110a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8):
  Sure.open_sure(f0k110a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k110a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k110a_plant(), f0k110a_0_at0()}, f0k110a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k110a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8), f0k110a_0_from0())

def f3k110a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h8: {OpenT.half(Open.rot(e8)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k110a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k110a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k110a_plant(), f0k110a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e8), False{}, h8) : {BlankN.e_Live(Canon.fresh(f3k110a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k110a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k110a_plant()), f3k110a_start(_)} : B.Live}
  f3k110a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k110a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f3k110a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k110a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k110a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8):
  Sure.turned_sure(f3k110a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k110a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k110a_plant(), f0k110a_0_at0()}, f3k110a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k110a_flat(), f3k110a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h8), f0k110a_0_from0())

# ==== f0k110b: F0 K110 62 C Unl-Link-Unl-Inert-GateUnder-End ====

def f0k110b_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, True{}, True{}, True{}, B.bool_at(o, 4n), True{}, B.bool_at(o, 6n), B.bool_at(o, 7n), True{}, B.bool_at(o, 9n), True{}, True{}, B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k110b_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{5n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{7n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Lifter{None{}, 11, 60}, B.Span{True{}, True{}, Some{B.Way{8n, Game.East{}}}, B.Sides{True{}, False{}, True{}, True{}}, [B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{4n, Game.South{}}]}, B.Lifter{None{}, 11, 60}, B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{8n}, Some{2n}, Some{12n}}}, B.Span{True{}, True{}, None{}, B.Sides{True{}, False{}, False{}, True{}}, [B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{7n, Game.South{}}]}, B.Fixed{}, B.Span{True{}, True{}, Some{B.Way{5n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.North{}}]}, B.Span{True{}, True{}, Some{B.Way{8n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.North{}}]}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, False{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Coal{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Sand{}, Rate.Rate{30n, 59n}}]}

def f0k110b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 0n, e0), Open.tile(B.Smelter{}, 3n, 0n, e1), Open.tile(B.Smelter{}, 6n, 0n, e2), Open.tile(B.Smelter{}, 9n, 0n, e3), Open.picks(B.Unloader{}, 2n, 0n, None{}, e4), Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e5), Open.picks(B.Unloader{}, 5n, 0n, None{}, e6), Open.tile(B.Underflow{}, 8n, 0n, e7), Open.phase(8n, 1n, None{}, e8), Open.tile(B.Node{}, 5n, 1n, e9)]}, [P.Inlet{2n, 1n, Game.North{}, M.Coal{}, Rate.Rate{30n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Sand{}, Rate.Rate{30n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}], [Game.Link{5n, 1n}]}

def f0k110b_start(+c7: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.West{}, 0n}, B.Partner{1n, Game.East{}, 0n}, B.Partner{5n, Game.North{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.West{}, 0n}, B.Partner{2n, Game.East{}, 0n}, B.Partner{9n, Game.North{}, 0n}]}, c7, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k110b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k110b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k110b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k110b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k110b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k110b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k110b_plant(), f0k110b_start(Blank.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f3k110b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 9n, e0), Open.tile(B.Smelter{}, 0n, 6n, e1), Open.tile(B.Smelter{}, 0n, 3n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.picks(B.Unloader{}, 0n, 8n, None{}, e4), Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e5), Open.picks(B.Unloader{}, 0n, 5n, None{}, e6), Open.tile(B.Underflow{}, 0n, 2n, e7), Open.phase(1n, 2n, None{}, e8), Open.tile(B.Node{}, 1n, 5n, e9)]}, [P.Inlet{1n, 8n, Game.East{}, M.Coal{}, Rate.Rate{30n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Sand{}, Rate.Rate{30n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}], [Game.Link{1n, 5n}]}

def f3k110b_start(+c7: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.North{}, 0n}, B.Partner{1n, Game.South{}, 0n}, B.Partner{5n, Game.East{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.North{}, 0n}, B.Partner{2n, Game.South{}, 0n}, B.Partner{9n, Game.East{}, 0n}]}, c7, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k110b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k110b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k110b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k110b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k110b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k110b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k110b_plant()), f3k110b_start(BlankN.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f0k110b_flat() -> M.Yes(Turn.flat_plant(f0k110b_plant())):
  {==}

# ---- f0k110b_1: a leak after 73 ticks. e7 at 8, 0 starts with True{} ----

def f0k110b_1_at0() -> B.State:
  f0k110b_start(Open.turned(True{}))

def f0k110b_1_at45() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Smelt{5n, 10n, 0n, 19, 0n}, B.Smelt{10n, 10n, 0n, 38, 0n}, B.Lift{1, M.Sand{}, [B.Partner{5n, Game.North{}, 0n}, B.Partner{0n, Game.West{}, 2n}, B.Partner{1n, Game.East{}, 0n}]}, B.Stock{0n, 5n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Lift{8, M.Coal{}, [B.Partner{9n, Game.North{}, 2n}, B.Partner{1n, Game.West{}, 0n}, B.Partner{2n, Game.East{}, 0n}]}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Belt{M.One{M.Sand{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k110b_1_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 28n, B.Live{f0k110b_plant(), f0k110b_1_at45()}))):
  {==}

def f0k110b_1_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k110b_plant(), f0k110b_1_at0()}) == B.Live{f0k110b_plant(), f0k110b_1_at45()} : B.Live}:
  {==}

def f0k110b_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 28n), B.Live{f0k110b_plant(), f0k110b_1_at0()}))):
  Open.onward(45n, 28n, B.Live{f0k110b_plant(), f0k110b_1_at0()}, B.Live{f0k110b_plant(), f0k110b_1_at45()}, f0k110b_1_stage0(), f0k110b_1_from45())

def f0k110b_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k110b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k110b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k110b_plant(), f0k110b_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f0k110b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k110b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k110b_plant(), f0k110b_start(_)} : B.Live}
  f0k110b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k110b_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h7: {Open.half(Open.rot(e7)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f0k110b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k110b_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k110b_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7):
  Sure.open_sure(f0k110b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k110b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k110b_plant(), f0k110b_1_at0()}, f0k110b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k110b_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7), f0k110b_1_from0())

def f3k110b_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k110b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k110b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k110b_plant(), f0k110b_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f3k110b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k110b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k110b_plant()), f3k110b_start(_)} : B.Live}
  f3k110b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k110b_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f3k110b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k110b_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k110b_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7):
  Sure.turned_sure(f3k110b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k110b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k110b_plant(), f0k110b_1_at0()}, f3k110b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k110b_flat(), f3k110b_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7), f0k110b_1_from0())

# ==== f0k111a: F0 K111 63 C Unl-Link-Unl-Inert-GateUnder-End ====

def f0k111a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, True{}, True{}, True{}, B.bool_at(o, 4n), True{}, B.bool_at(o, 6n), B.bool_at(o, 7n), True{}, B.bool_at(o, 9n), True{}, True{}, B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f0k111a_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{5n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.West{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{7n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Lifter{None{}, 11, 60}, B.Span{True{}, True{}, Some{B.Way{8n, Game.East{}}}, B.Sides{True{}, False{}, True{}, True{}}, [B.Way{0n, Game.West{}}, B.Way{1n, Game.East{}}, B.Way{4n, Game.South{}}]}, B.Lifter{None{}, 11, 60}, B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{8n}, Some{2n}, Some{12n}}}, B.Span{True{}, True{}, None{}, B.Sides{True{}, False{}, False{}, True{}}, [B.Way{2n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{7n, Game.South{}}]}, B.Fixed{}, B.Span{True{}, True{}, Some{B.Way{5n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{13n, Game.North{}}]}, B.Span{True{}, True{}, Some{B.Way{8n, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{14n, Game.North{}}]}, B.Track{18790482, False{}, Game.South{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, False{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Sand{}, Rate.Rate{30n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Coal{}, Rate.Rate{30n, 59n}}]}

def f0k111a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 0n, e0), Open.tile(B.Smelter{}, 3n, 0n, e1), Open.tile(B.Smelter{}, 6n, 0n, e2), Open.tile(B.Smelter{}, 9n, 0n, e3), Open.picks(B.Unloader{}, 2n, 0n, None{}, e4), Open.phase(2n, 1n, Some{Game.Link{8n, 1n}}, e5), Open.picks(B.Unloader{}, 5n, 0n, None{}, e6), Open.tile(B.Underflow{}, 8n, 0n, e7), Open.phase(8n, 1n, None{}, e8), Open.tile(B.Node{}, 5n, 1n, e9)]}, [P.Inlet{2n, 1n, Game.North{}, M.Sand{}, Rate.Rate{30n, 0n}}, P.Inlet{8n, 1n, Game.North{}, M.Coal{}, Rate.Rate{30n, 0n}}], [P.Outlet{8n, 0n, Game.South{}}], [Game.Link{5n, 1n}]}

def f0k111a_start(+c7: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.West{}, 0n}, B.Partner{1n, Game.East{}, 0n}, B.Partner{5n, Game.North{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.West{}, 0n}, B.Partner{2n, Game.East{}, 0n}, B.Partner{9n, Game.North{}, 0n}]}, c7, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f0k111a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f0k111a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k111a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f0k111a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f0k111a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k111a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k111a_plant(), f0k111a_start(Blank.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f3k111a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 9n, e0), Open.tile(B.Smelter{}, 0n, 6n, e1), Open.tile(B.Smelter{}, 0n, 3n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.picks(B.Unloader{}, 0n, 8n, None{}, e4), Open.phase(1n, 8n, Some{Game.Link{1n, 2n}}, e5), Open.picks(B.Unloader{}, 0n, 5n, None{}, e6), Open.tile(B.Underflow{}, 0n, 2n, e7), Open.phase(1n, 2n, None{}, e8), Open.tile(B.Node{}, 1n, 5n, e9)]}, [P.Inlet{1n, 8n, Game.East{}, M.Sand{}, Rate.Rate{30n, 0n}}, P.Inlet{1n, 2n, Game.East{}, M.Coal{}, Rate.Rate{30n, 0n}}], [P.Outlet{0n, 2n, Game.West{}}], [Game.Link{1n, 5n}]}

def f3k111a_start(+c7: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Lift{0, M.Silicon{}, [B.Partner{0n, Game.North{}, 0n}, B.Partner{1n, Game.South{}, 0n}, B.Partner{5n, Game.East{}, 0n}]}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Lift{0, M.Silicon{}, [B.Partner{1n, Game.North{}, 0n}, B.Partner{2n, Game.South{}, 0n}, B.Partner{9n, Game.East{}, 0n}]}, c7, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f3k111a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f3k111a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k111a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f3k111a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f3k111a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k111a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k111a_plant()), f3k111a_start(BlankN.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f0k111a_flat() -> M.Yes(Turn.flat_plant(f0k111a_plant())):
  {==}

# ---- f0k111a_0: a leak after 74 ticks. e7 at 8, 0 starts with False{} ----

def f0k111a_0_at0() -> B.State:
  f0k111a_start(Open.turned(False{}))

def f0k111a_0_at45() -> B.State:
  B.State{[B.Smelt{1n, 1n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 2, 0n}, B.Smelt{10n, 5n, 0n, 13, 0n}, B.Smelt{10n, 10n, 0n, 36, 0n}, B.Lift{34, M.Coal{}, [B.Partner{0n, Game.West{}, 0n}, B.Partner{5n, Game.North{}, 2n}, B.Partner{1n, Game.East{}, 0n}]}, B.Stock{4n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Lift{46, M.Sand{}, [B.Partner{9n, Game.North{}, 2n}, B.Partner{1n, Game.West{}, 0n}, B.Partner{2n, Game.East{}, 0n}]}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k111a_0_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 29n, B.Live{f0k111a_plant(), f0k111a_0_at45()}))):
  {==}

def f0k111a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k111a_plant(), f0k111a_0_at0()}) == B.Live{f0k111a_plant(), f0k111a_0_at45()} : B.Live}:
  {==}

def f0k111a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 29n), B.Live{f0k111a_plant(), f0k111a_0_at0()}))):
  Open.onward(45n, 29n, B.Live{f0k111a_plant(), f0k111a_0_at0()}, B.Live{f0k111a_plant(), f0k111a_0_at45()}, f0k111a_0_stage0(), f0k111a_0_from45())

def f0k111a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k111a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k111a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k111a_plant(), f0k111a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f0k111a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k111a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k111a_plant(), f0k111a_start(_)} : B.Live}
  f0k111a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k111a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h7: {Open.half(Open.rot(e7)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f0k111a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k111a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k111a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7):
  Sure.open_sure(f0k111a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k111a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k111a_plant(), f0k111a_0_at0()}, f0k111a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k111a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7), f0k111a_0_from0())

def f3k111a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k111a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k111a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k111a_plant(), f0k111a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f3k111a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k111a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k111a_plant()), f3k111a_start(_)} : B.Live}
  f3k111a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k111a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 29n), Canon.fresh(f3k111a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k111a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k111a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7):
  Sure.turned_sure(f3k111a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k111a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 29n), B.Live{f0k111a_plant(), f0k111a_0_at0()}, f3k111a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k111a_flat(), f3k111a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7), f0k111a_0_from0())

# ---- f0k111a_1: a leak after 73 ticks. e7 at 8, 0 starts with True{} ----

def f0k111a_1_at0() -> B.State:
  f0k111a_start(Open.turned(True{}))

def f0k111a_1_at45() -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 1, 0n}, B.Smelt{10n, 5n, 0n, 11, 0n}, B.Smelt{10n, 10n, 0n, 34, 0n}, B.Lift{1, M.Coal{}, [B.Partner{5n, Game.North{}, 0n}, B.Partner{0n, Game.West{}, 2n}, B.Partner{1n, Game.East{}, 0n}]}, B.Stock{5n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Lift{8, M.Sand{}, [B.Partner{9n, Game.North{}, 2n}, B.Partner{1n, Game.West{}, 0n}, B.Partner{2n, Game.East{}, 0n}]}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Sand{}, 3n, [], 0n, False{}}, B.Still{}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Belt{M.One{M.Coal{}, 18790482}, 18790482, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 6n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [30n, 30n], 5n, True{}, False{}}

def f0k111a_1_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 28n, B.Live{f0k111a_plant(), f0k111a_1_at45()}))):
  {==}

def f0k111a_1_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f0k111a_plant(), f0k111a_1_at0()}) == B.Live{f0k111a_plant(), f0k111a_1_at45()} : B.Live}:
  {==}

def f0k111a_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 28n), B.Live{f0k111a_plant(), f0k111a_1_at0()}))):
  Open.onward(45n, 28n, B.Live{f0k111a_plant(), f0k111a_1_at0()}, B.Live{f0k111a_plant(), f0k111a_1_at45()}, f0k111a_1_stage0(), f0k111a_1_from45())

def f0k111a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f0k111a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k111a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k111a_plant(), f0k111a_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f0k111a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k111a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f0k111a_plant(), f0k111a_start(_)} : B.Live}
  f0k111a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f0k111a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h7: {Open.half(Open.rot(e7)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f0k111a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k111a_on(o), B.Luck{Nil{}, Nil{}}))))

def f0k111a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7):
  Sure.open_sure(f0k111a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k111a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k111a_plant(), f0k111a_1_at0()}, f0k111a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k111a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7), f0k111a_1_from0())

def f3k111a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f3k111a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k111a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f0k111a_plant(), f0k111a_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f3k111a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k111a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f0k111a_plant()), f3k111a_start(_)} : B.Live}
  f3k111a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f3k111a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, 28n), Canon.fresh(f3k111a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k111a_on(o), B.Luck{Nil{}, Nil{}}))))

def f3k111a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7):
  Sure.turned_sure(f3k111a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f0k111a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, 28n), B.Live{f0k111a_plant(), f0k111a_1_at0()}, f3k111a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f0k111a_flat(), f3k111a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7), f0k111a_1_from0())

# ==== f1k0a: F1 K0 0 B End-GateUnder-Inert-Hub-Link-Hub ====

def f1k0a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, B.bool_at(o, 1n), True{}, True{}, B.bool_at(o, 4n), True{}, B.bool_at(o, 6n), B.bool_at(o, 7n), True{}, True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f1k0a_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{6n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Hub{[B.Way{0n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{6n, Game.South{}}, B.Way{10n, Game.North{}}]}, B.Span{True{}, True{}, Some{B.Way{5n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{4n, Game.North{}}, B.Way{6n, Game.East{}}, B.Way{8n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.West{}}, B.Way{7n, Game.West{}}]}, B.Hub{[B.Way{1n, Game.East{}}, B.Way{2n, Game.South{}}, B.Way{8n, Game.West{}}, B.Way{11n, Game.North{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{3n, Game.East{}}, B.Way{7n, Game.North{}}, B.Way{9n, Game.West{}}]}, B.Fixed{}, B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{12n}, Some{9n}, Some{5n}}}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.East{}}, B.Way{4n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Track{43003360, False{}, Game.South{}, Some{1n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{4n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f1k0a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 4n, 0n, e0), Open.tile(B.Router{}, 3n, 1n, e1), Open.phase(2n, 0n, Some{Game.Link{8n, 0n}}, e2), Open.tile(B.Smelter{}, 9n, 0n, e3), Open.tile(B.Router{}, 2n, 1n, e4), Open.phase(8n, 0n, None{}, e5), Open.tile(B.Node{}, 3n, 0n, e6), Open.tile(B.Underflow{}, 8n, 1n, e7), Open.tile(B.Smelter{}, 0n, 0n, e8), Open.tile(B.Smelter{}, 6n, 0n, e9)]}, [P.Inlet{3n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 1n, Game.North{}}], [Game.Link{3n, 0n}]}

def f1k0a_start(+c7: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, c7, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f1k0a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k0a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k0a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k0a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k0a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k0a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k0a_plant(), f1k0a_start(Blank.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f2k0a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 5n, e0), Open.tile(B.Router{}, 1n, 7n, e1), Open.phase(0n, 8n, Some{Game.Link{0n, 2n}}, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.tile(B.Router{}, 1n, 8n, e4), Open.phase(0n, 2n, None{}, e5), Open.tile(B.Node{}, 0n, 7n, e6), Open.tile(B.Underflow{}, 1n, 2n, e7), Open.tile(B.Smelter{}, 0n, 9n, e8), Open.tile(B.Smelter{}, 0n, 3n, e9)]}, [P.Inlet{1n, 7n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 8n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 2n, Game.East{}}], [Game.Link{0n, 7n}]}

def f2k0a_start(+c7: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, c7, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f2k0a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k0a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k0a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k0a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k0a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k0a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k0a_plant()), f2k0a_start(BlankN.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f1k0a_flat() -> M.Yes(Turn.flat_plant(f1k0a_plant())):
  {==}

# ---- f1k0a_0: a leak after 337 ticks. e7 at 8, 1 starts with False{} ----

def f1k0a_0_at0() -> B.State:
  f1k0a_start(Open.turned(False{}))

def f1k0a_0_at45() -> B.State:
  B.State{[B.Smelt{5n, 2n, 0n, 1, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 0n, 1n, 1n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 2n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 75n], 5n, True{}, False{}}

def f1k0a_0_at90() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 6n, 1n, 1n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{1n, 3n, 0n, 7, 0n}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 3n, 2n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f1k0a_0_at135() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 2n, 0n}, B.Stock{0n, 1n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{2n, 5n, 0n, 12, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 0n}, B.Stock{0n, 0n, 1n, M.Sand{}, 1n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{2n, 7n, 0n, 4, 1n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 244276256}, 244276256, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 15n, 12n], [165n, 45n], 15n, True{}, False{}}

def f1k0a_0_at180() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 6n, 1n, 2n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{4n, 5n, 0n, 17, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 3n, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{4n, 9n, 0n, 9, 2n}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Silicon{}, 338228704, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 15n, 12n], [284n, 0n], 0n, True{}, False{}}

def f1k0a_0_at225() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 2n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{6n, 7n, 0n, 22, 2n}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 2n, 3n, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 9n, 0n, 14, 1n}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 432181184, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 15n, 12n], [251n, 15n], 5n, True{}, False{}}

def f1k0a_0_at270() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 8n, 1n, 2n, 0n}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{8n, 8n, 0n, 27, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{7n, 10n, 0n, 19, 2n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 526133664, M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 15n, 12n], [300n, 30n], 10n, True{}, False{}}

def f1k0a_0_at315() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 2n, 0n}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 10n, 0n, 32, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{9n, 10n, 0n, 24, 1n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Sand{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 15n, 12n], [251n, 45n], 15n, True{}, False{}}

def f1k0a_0_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k0a_plant(), f1k0a_0_at315()}))):
  {==}

def f1k0a_0_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k0a_plant(), f1k0a_0_at270()}) == B.Live{f1k0a_plant(), f1k0a_0_at315()} : B.Live}:
  {==}

def f1k0a_0_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k0a_plant(), f1k0a_0_at270()}))):
  Open.onward(45n, 22n, B.Live{f1k0a_plant(), f1k0a_0_at270()}, B.Live{f1k0a_plant(), f1k0a_0_at315()}, f1k0a_0_stage270(), f1k0a_0_from315())

def f1k0a_0_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k0a_plant(), f1k0a_0_at225()}) == B.Live{f1k0a_plant(), f1k0a_0_at270()} : B.Live}:
  {==}

def f1k0a_0_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k0a_plant(), f1k0a_0_at225()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k0a_plant(), f1k0a_0_at225()}, B.Live{f1k0a_plant(), f1k0a_0_at270()}, f1k0a_0_stage225(), f1k0a_0_from270())

def f1k0a_0_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k0a_plant(), f1k0a_0_at180()}) == B.Live{f1k0a_plant(), f1k0a_0_at225()} : B.Live}:
  {==}

def f1k0a_0_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k0a_plant(), f1k0a_0_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k0a_plant(), f1k0a_0_at180()}, B.Live{f1k0a_plant(), f1k0a_0_at225()}, f1k0a_0_stage180(), f1k0a_0_from225())

def f1k0a_0_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k0a_plant(), f1k0a_0_at135()}) == B.Live{f1k0a_plant(), f1k0a_0_at180()} : B.Live}:
  {==}

def f1k0a_0_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))), B.Live{f1k0a_plant(), f1k0a_0_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k0a_plant(), f1k0a_0_at135()}, B.Live{f1k0a_plant(), f1k0a_0_at180()}, f1k0a_0_stage135(), f1k0a_0_from180())

def f1k0a_0_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k0a_plant(), f1k0a_0_at90()}) == B.Live{f1k0a_plant(), f1k0a_0_at135()} : B.Live}:
  {==}

def f1k0a_0_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))), B.Live{f1k0a_plant(), f1k0a_0_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))), B.Live{f1k0a_plant(), f1k0a_0_at90()}, B.Live{f1k0a_plant(), f1k0a_0_at135()}, f1k0a_0_stage90(), f1k0a_0_from135())

def f1k0a_0_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k0a_plant(), f1k0a_0_at45()}) == B.Live{f1k0a_plant(), f1k0a_0_at90()} : B.Live}:
  {==}

def f1k0a_0_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))))), B.Live{f1k0a_plant(), f1k0a_0_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))), B.Live{f1k0a_plant(), f1k0a_0_at45()}, B.Live{f1k0a_plant(), f1k0a_0_at90()}, f1k0a_0_stage45(), f1k0a_0_from90())

def f1k0a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k0a_plant(), f1k0a_0_at0()}) == B.Live{f1k0a_plant(), f1k0a_0_at45()} : B.Live}:
  {==}

def f1k0a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), B.Live{f1k0a_plant(), f1k0a_0_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))))), B.Live{f1k0a_plant(), f1k0a_0_at0()}, B.Live{f1k0a_plant(), f1k0a_0_at45()}, f1k0a_0_stage0(), f1k0a_0_from45())

def f1k0a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k0a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k0a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k0a_plant(), f1k0a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f1k0a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k0a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k0a_plant(), f1k0a_start(_)} : B.Live}
  f1k0a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k0a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h7: {Open.half(Open.rot(e7)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), Canon.fresh(f1k0a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k0a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k0a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7):
  Sure.open_sure(f1k0a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k0a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), B.Live{f1k0a_plant(), f1k0a_0_at0()}, f1k0a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k0a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7), f1k0a_0_from0())

def f2k0a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k0a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k0a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k0a_plant(), f1k0a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f2k0a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k0a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k0a_plant()), f2k0a_start(_)} : B.Live}
  f2k0a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k0a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), Canon.fresh(f2k0a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k0a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k0a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7):
  Sure.turned_sure(f2k0a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k0a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), B.Live{f1k0a_plant(), f1k0a_0_at0()}, f2k0a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k0a_flat(), f2k0a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7), f1k0a_0_from0())

# ---- f1k0a_1: a leak after 337 ticks. e7 at 8, 1 starts with True{} ----

def f1k0a_1_at0() -> B.State:
  f1k0a_start(Open.turned(True{}))

def f1k0a_1_at45() -> B.State:
  B.State{[B.Smelt{5n, 2n, 0n, 1, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 0n, 1n, 1n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 2n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 75n], 5n, True{}, False{}}

def f1k0a_1_at90() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 6n, 1n, 1n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{1n, 3n, 0n, 7, 0n}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 3n, 2n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 15n], [30n, 30n], 10n, True{}, False{}}

def f1k0a_1_at135() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 2n, 0n}, B.Stock{0n, 1n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{2n, 5n, 0n, 12, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 0n}, B.Stock{0n, 0n, 1n, M.Sand{}, 1n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 7n, 0n, 4, 1n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 244276256}, 244276256, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 15n, 12n], [165n, 45n], 15n, True{}, False{}}

def f1k0a_1_at180() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 6n, 1n, 2n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{4n, 5n, 0n, 17, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 3n, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{4n, 9n, 0n, 9, 2n}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Silicon{}, 338228704, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 15n, 12n], [284n, 0n], 0n, True{}, False{}}

def f1k0a_1_at225() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 2n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{6n, 7n, 0n, 22, 2n}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 2n, 3n, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 9n, 0n, 14, 1n}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 432181184, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 15n, 12n], [251n, 15n], 5n, True{}, False{}}

def f1k0a_1_at270() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 8n, 1n, 2n, 0n}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{8n, 8n, 0n, 27, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{7n, 10n, 0n, 19, 2n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 526133664, M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 15n, 12n], [300n, 30n], 10n, True{}, False{}}

def f1k0a_1_at315() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 2n, 0n}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 10n, 0n, 32, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{9n, 10n, 0n, 24, 1n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Sand{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 15n, 12n], [251n, 45n], 15n, True{}, False{}}

def f1k0a_1_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k0a_plant(), f1k0a_1_at315()}))):
  {==}

def f1k0a_1_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k0a_plant(), f1k0a_1_at270()}) == B.Live{f1k0a_plant(), f1k0a_1_at315()} : B.Live}:
  {==}

def f1k0a_1_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k0a_plant(), f1k0a_1_at270()}))):
  Open.onward(45n, 22n, B.Live{f1k0a_plant(), f1k0a_1_at270()}, B.Live{f1k0a_plant(), f1k0a_1_at315()}, f1k0a_1_stage270(), f1k0a_1_from315())

def f1k0a_1_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k0a_plant(), f1k0a_1_at225()}) == B.Live{f1k0a_plant(), f1k0a_1_at270()} : B.Live}:
  {==}

def f1k0a_1_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k0a_plant(), f1k0a_1_at225()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k0a_plant(), f1k0a_1_at225()}, B.Live{f1k0a_plant(), f1k0a_1_at270()}, f1k0a_1_stage225(), f1k0a_1_from270())

def f1k0a_1_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k0a_plant(), f1k0a_1_at180()}) == B.Live{f1k0a_plant(), f1k0a_1_at225()} : B.Live}:
  {==}

def f1k0a_1_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k0a_plant(), f1k0a_1_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k0a_plant(), f1k0a_1_at180()}, B.Live{f1k0a_plant(), f1k0a_1_at225()}, f1k0a_1_stage180(), f1k0a_1_from225())

def f1k0a_1_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k0a_plant(), f1k0a_1_at135()}) == B.Live{f1k0a_plant(), f1k0a_1_at180()} : B.Live}:
  {==}

def f1k0a_1_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))), B.Live{f1k0a_plant(), f1k0a_1_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k0a_plant(), f1k0a_1_at135()}, B.Live{f1k0a_plant(), f1k0a_1_at180()}, f1k0a_1_stage135(), f1k0a_1_from180())

def f1k0a_1_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k0a_plant(), f1k0a_1_at90()}) == B.Live{f1k0a_plant(), f1k0a_1_at135()} : B.Live}:
  {==}

def f1k0a_1_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))), B.Live{f1k0a_plant(), f1k0a_1_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))), B.Live{f1k0a_plant(), f1k0a_1_at90()}, B.Live{f1k0a_plant(), f1k0a_1_at135()}, f1k0a_1_stage90(), f1k0a_1_from135())

def f1k0a_1_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k0a_plant(), f1k0a_1_at45()}) == B.Live{f1k0a_plant(), f1k0a_1_at90()} : B.Live}:
  {==}

def f1k0a_1_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))))), B.Live{f1k0a_plant(), f1k0a_1_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))), B.Live{f1k0a_plant(), f1k0a_1_at45()}, B.Live{f1k0a_plant(), f1k0a_1_at90()}, f1k0a_1_stage45(), f1k0a_1_from90())

def f1k0a_1_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k0a_plant(), f1k0a_1_at0()}) == B.Live{f1k0a_plant(), f1k0a_1_at45()} : B.Live}:
  {==}

def f1k0a_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), B.Live{f1k0a_plant(), f1k0a_1_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))))), B.Live{f1k0a_plant(), f1k0a_1_at0()}, B.Live{f1k0a_plant(), f1k0a_1_at45()}, f1k0a_1_stage0(), f1k0a_1_from45())

def f1k0a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k0a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k0a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k0a_plant(), f1k0a_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f1k0a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k0a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k0a_plant(), f1k0a_start(_)} : B.Live}
  f1k0a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k0a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h7: {Open.half(Open.rot(e7)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), Canon.fresh(f1k0a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k0a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k0a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7):
  Sure.open_sure(f1k0a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k0a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), B.Live{f1k0a_plant(), f1k0a_1_at0()}, f1k0a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k0a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7), f1k0a_1_from0())

def f2k0a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k0a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k0a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k0a_plant(), f1k0a_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f2k0a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k0a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k0a_plant()), f2k0a_start(_)} : B.Live}
  f2k0a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k0a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), Canon.fresh(f2k0a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k0a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k0a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7):
  Sure.turned_sure(f2k0a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k0a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), B.Live{f1k0a_plant(), f1k0a_1_at0()}, f2k0a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k0a_flat(), f2k0a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7), f1k0a_1_from0())

# ==== f1k1a: F1 K1 1 B End-GateUnder-Inert-Hub-Link-Hub ====

def f1k1a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, B.bool_at(o, 1n), True{}, True{}, B.bool_at(o, 4n), True{}, B.bool_at(o, 6n), B.bool_at(o, 7n), True{}, True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f1k1a_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{6n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Hub{[B.Way{0n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{6n, Game.South{}}, B.Way{10n, Game.North{}}]}, B.Span{True{}, True{}, Some{B.Way{5n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{4n, Game.North{}}, B.Way{6n, Game.East{}}, B.Way{8n, Game.West{}}, B.Way{13n, Game.South{}}]}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.West{}}, B.Way{7n, Game.West{}}]}, B.Hub{[B.Way{1n, Game.East{}}, B.Way{2n, Game.South{}}, B.Way{8n, Game.West{}}, B.Way{11n, Game.North{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{3n, Game.East{}}, B.Way{7n, Game.North{}}, B.Way{9n, Game.West{}}]}, B.Fixed{}, B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{12n}, Some{9n}, Some{5n}}}, B.Oven{True{}, 1, 40, [B.Way{2n, Game.East{}}, B.Way{4n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Track{43003360, False{}, Game.South{}, Some{1n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{4n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 15n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f1k1a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 4n, 0n, e0), Open.tile(B.Router{}, 3n, 1n, e1), Open.phase(2n, 0n, Some{Game.Link{8n, 0n}}, e2), Open.tile(B.Smelter{}, 9n, 0n, e3), Open.tile(B.Router{}, 2n, 1n, e4), Open.phase(8n, 0n, None{}, e5), Open.tile(B.Node{}, 3n, 0n, e6), Open.tile(B.Underflow{}, 8n, 1n, e7), Open.tile(B.Smelter{}, 0n, 0n, e8), Open.tile(B.Smelter{}, 6n, 0n, e9)]}, [P.Inlet{3n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 1n, Game.North{}}, P.Outlet{2n, 0n, Game.South{}}], [Game.Link{3n, 0n}]}

def f1k1a_start(+c7: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, c7, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f1k1a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k1a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k1a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k1a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k1a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k1a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k1a_plant(), f1k1a_start(Blank.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f2k1a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 5n, e0), Open.tile(B.Router{}, 1n, 7n, e1), Open.phase(0n, 8n, Some{Game.Link{0n, 2n}}, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.tile(B.Router{}, 1n, 8n, e4), Open.phase(0n, 2n, None{}, e5), Open.tile(B.Node{}, 0n, 7n, e6), Open.tile(B.Underflow{}, 1n, 2n, e7), Open.tile(B.Smelter{}, 0n, 9n, e8), Open.tile(B.Smelter{}, 0n, 3n, e9)]}, [P.Inlet{1n, 7n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 8n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 2n, Game.East{}}, P.Outlet{0n, 8n, Game.West{}}], [Game.Link{0n, 7n}]}

def f2k1a_start(+c7: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Still{}, c7, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f2k1a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k1a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k1a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k1a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k1a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k1a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k1a_plant()), f2k1a_start(BlankN.e_Cell(B.flips_of(Open.rot(e7))))} : B.Live}:
  {==}

def f1k1a_flat() -> M.Yes(Turn.flat_plant(f1k1a_plant())):
  {==}

# ---- f1k1a_0: a leak after 337 ticks. e7 at 8, 1 starts with False{} ----

def f1k1a_0_at0() -> B.State:
  f1k1a_start(Open.turned(False{}))

def f1k1a_0_at45() -> B.State:
  B.State{[B.Smelt{5n, 2n, 0n, 1, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 0n, 1n, 1n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 2n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 75n], 5n, True{}, False{}}

def f1k1a_0_at90() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 6n, 1n, 1n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{1n, 3n, 0n, 7, 0n}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 3n, 2n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f1k1a_0_at135() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 2n, 0n}, B.Stock{0n, 1n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{2n, 5n, 0n, 12, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 0n}, B.Stock{0n, 0n, 1n, M.Sand{}, 1n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{2n, 7n, 0n, 4, 1n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 244276256}, 244276256, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [165n, 45n], 15n, True{}, False{}}

def f1k1a_0_at180() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 6n, 1n, 2n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{4n, 5n, 0n, 17, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 3n, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{4n, 9n, 0n, 9, 2n}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Silicon{}, 338228704, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [284n, 0n], 0n, True{}, False{}}

def f1k1a_0_at225() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 2n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{6n, 7n, 0n, 22, 2n}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 2n, 3n, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 9n, 0n, 14, 1n}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 432181184, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [251n, 15n], 5n, True{}, False{}}

def f1k1a_0_at270() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 8n, 1n, 2n, 0n}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{8n, 8n, 0n, 27, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{7n, 10n, 0n, 19, 2n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 526133664, M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [300n, 30n], 10n, True{}, False{}}

def f1k1a_0_at315() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 2n, 0n}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 10n, 0n, 32, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{9n, 10n, 0n, 24, 1n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Sand{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [251n, 45n], 15n, True{}, False{}}

def f1k1a_0_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k1a_plant(), f1k1a_0_at315()}))):
  {==}

def f1k1a_0_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k1a_plant(), f1k1a_0_at270()}) == B.Live{f1k1a_plant(), f1k1a_0_at315()} : B.Live}:
  {==}

def f1k1a_0_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k1a_plant(), f1k1a_0_at270()}))):
  Open.onward(45n, 22n, B.Live{f1k1a_plant(), f1k1a_0_at270()}, B.Live{f1k1a_plant(), f1k1a_0_at315()}, f1k1a_0_stage270(), f1k1a_0_from315())

def f1k1a_0_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k1a_plant(), f1k1a_0_at225()}) == B.Live{f1k1a_plant(), f1k1a_0_at270()} : B.Live}:
  {==}

def f1k1a_0_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k1a_plant(), f1k1a_0_at225()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k1a_plant(), f1k1a_0_at225()}, B.Live{f1k1a_plant(), f1k1a_0_at270()}, f1k1a_0_stage225(), f1k1a_0_from270())

def f1k1a_0_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k1a_plant(), f1k1a_0_at180()}) == B.Live{f1k1a_plant(), f1k1a_0_at225()} : B.Live}:
  {==}

def f1k1a_0_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k1a_plant(), f1k1a_0_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k1a_plant(), f1k1a_0_at180()}, B.Live{f1k1a_plant(), f1k1a_0_at225()}, f1k1a_0_stage180(), f1k1a_0_from225())

def f1k1a_0_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k1a_plant(), f1k1a_0_at135()}) == B.Live{f1k1a_plant(), f1k1a_0_at180()} : B.Live}:
  {==}

def f1k1a_0_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))), B.Live{f1k1a_plant(), f1k1a_0_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k1a_plant(), f1k1a_0_at135()}, B.Live{f1k1a_plant(), f1k1a_0_at180()}, f1k1a_0_stage135(), f1k1a_0_from180())

def f1k1a_0_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k1a_plant(), f1k1a_0_at90()}) == B.Live{f1k1a_plant(), f1k1a_0_at135()} : B.Live}:
  {==}

def f1k1a_0_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))), B.Live{f1k1a_plant(), f1k1a_0_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))), B.Live{f1k1a_plant(), f1k1a_0_at90()}, B.Live{f1k1a_plant(), f1k1a_0_at135()}, f1k1a_0_stage90(), f1k1a_0_from135())

def f1k1a_0_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k1a_plant(), f1k1a_0_at45()}) == B.Live{f1k1a_plant(), f1k1a_0_at90()} : B.Live}:
  {==}

def f1k1a_0_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))))), B.Live{f1k1a_plant(), f1k1a_0_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))), B.Live{f1k1a_plant(), f1k1a_0_at45()}, B.Live{f1k1a_plant(), f1k1a_0_at90()}, f1k1a_0_stage45(), f1k1a_0_from90())

def f1k1a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k1a_plant(), f1k1a_0_at0()}) == B.Live{f1k1a_plant(), f1k1a_0_at45()} : B.Live}:
  {==}

def f1k1a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), B.Live{f1k1a_plant(), f1k1a_0_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))))), B.Live{f1k1a_plant(), f1k1a_0_at0()}, B.Live{f1k1a_plant(), f1k1a_0_at45()}, f1k1a_0_stage0(), f1k1a_0_from45())

def f1k1a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h7: {Open.half(Open.rot(e7)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k1a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k1a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k1a_plant(), f1k1a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e7), False{}, h7) : {Blank.e_Live(Canon.fresh(f1k1a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k1a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k1a_plant(), f1k1a_start(_)} : B.Live}
  f1k1a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k1a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h7: {Open.half(Open.rot(e7)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), Canon.fresh(f1k1a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k1a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k1a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7):
  Sure.open_sure(f1k1a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k1a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), B.Live{f1k1a_plant(), f1k1a_0_at0()}, f1k1a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k1a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7), f1k1a_0_from0())

def f2k1a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k1a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k1a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k1a_plant(), f1k1a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e7), False{}, h7) : {BlankN.e_Live(Canon.fresh(f2k1a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k1a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k1a_plant()), f2k1a_start(_)} : B.Live}
  f2k1a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k1a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h7: {OpenT.half(Open.rot(e7)) == False{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), Canon.fresh(f2k1a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k1a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k1a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7):
  Sure.turned_sure(f2k1a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k1a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), B.Live{f1k1a_plant(), f1k1a_0_at0()}, f2k1a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k1a_flat(), f2k1a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7), f1k1a_0_from0())

# ---- f1k1a_1: a leak after 337 ticks. e7 at 8, 1 starts with True{} ----

def f1k1a_1_at0() -> B.State:
  f1k1a_start(Open.turned(True{}))

def f1k1a_1_at45() -> B.State:
  B.State{[B.Smelt{5n, 2n, 0n, 1, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 0n, 1n, 1n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 2n, 0n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 75n], 5n, True{}, False{}}

def f1k1a_1_at90() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 6n, 1n, 1n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{1n, 3n, 0n, 7, 0n}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 3n, 2n, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 17n, 16n], [30n, 30n], 10n, True{}, False{}}

def f1k1a_1_at135() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 2n, 0n}, B.Stock{0n, 1n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{2n, 5n, 0n, 12, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 0n}, B.Stock{0n, 0n, 1n, M.Sand{}, 1n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 7n, 0n, 4, 1n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 244276256}, 244276256, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [165n, 45n], 15n, True{}, False{}}

def f1k1a_1_at180() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 6n, 1n, 2n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Smelt{4n, 5n, 0n, 17, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 3n, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{4n, 9n, 0n, 9, 2n}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Silicon{}, 338228704, M.Silicon{}, 112742888}, 112742888, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [284n, 0n], 0n, True{}, False{}}

def f1k1a_1_at225() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 2n, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Smelt{6n, 7n, 0n, 22, 2n}, B.Held{Some{M.Sand{}}, 11n, False{}, 0n, 2n, 3n, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 9n, 0n, 14, 1n}, B.Smelt{0n, 7n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Silicon{}, 432181184, M.Silicon{}, 206695296}, 206695296, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [251n, 15n], 5n, True{}, False{}}

def f1k1a_1_at270() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 8n, 1n, 2n, 0n}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Smelt{8n, 8n, 0n, 27, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{7n, 10n, 0n, 19, 2n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Silicon{}, 526133664, M.Silicon{}, 300647712}, 300647712, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [300n, 30n], 10n, True{}, False{}}

def f1k1a_1_at315() -> B.State:
  B.State{[B.Smelt{10n, 1n, 1n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 2n, 0n}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Smelt{10n, 10n, 0n, 32, 2n}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 2n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Still{}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{9n, 10n, 0n, 24, 1n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 394600192, M.Sand{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [251n, 45n], 15n, True{}, False{}}

def f1k1a_1_from315() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k1a_plant(), f1k1a_1_at315()}))):
  {==}

def f1k1a_1_stage270() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k1a_plant(), f1k1a_1_at270()}) == B.Live{f1k1a_plant(), f1k1a_1_at315()} : B.Live}:
  {==}

def f1k1a_1_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k1a_plant(), f1k1a_1_at270()}))):
  Open.onward(45n, 22n, B.Live{f1k1a_plant(), f1k1a_1_at270()}, B.Live{f1k1a_plant(), f1k1a_1_at315()}, f1k1a_1_stage270(), f1k1a_1_from315())

def f1k1a_1_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k1a_plant(), f1k1a_1_at225()}) == B.Live{f1k1a_plant(), f1k1a_1_at270()} : B.Live}:
  {==}

def f1k1a_1_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k1a_plant(), f1k1a_1_at225()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k1a_plant(), f1k1a_1_at225()}, B.Live{f1k1a_plant(), f1k1a_1_at270()}, f1k1a_1_stage225(), f1k1a_1_from270())

def f1k1a_1_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k1a_plant(), f1k1a_1_at180()}) == B.Live{f1k1a_plant(), f1k1a_1_at225()} : B.Live}:
  {==}

def f1k1a_1_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k1a_plant(), f1k1a_1_at180()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k1a_plant(), f1k1a_1_at180()}, B.Live{f1k1a_plant(), f1k1a_1_at225()}, f1k1a_1_stage180(), f1k1a_1_from225())

def f1k1a_1_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k1a_plant(), f1k1a_1_at135()}) == B.Live{f1k1a_plant(), f1k1a_1_at180()} : B.Live}:
  {==}

def f1k1a_1_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))), B.Live{f1k1a_plant(), f1k1a_1_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k1a_plant(), f1k1a_1_at135()}, B.Live{f1k1a_plant(), f1k1a_1_at180()}, f1k1a_1_stage135(), f1k1a_1_from180())

def f1k1a_1_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k1a_plant(), f1k1a_1_at90()}) == B.Live{f1k1a_plant(), f1k1a_1_at135()} : B.Live}:
  {==}

def f1k1a_1_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))), B.Live{f1k1a_plant(), f1k1a_1_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))), B.Live{f1k1a_plant(), f1k1a_1_at90()}, B.Live{f1k1a_plant(), f1k1a_1_at135()}, f1k1a_1_stage90(), f1k1a_1_from135())

def f1k1a_1_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k1a_plant(), f1k1a_1_at45()}) == B.Live{f1k1a_plant(), f1k1a_1_at90()} : B.Live}:
  {==}

def f1k1a_1_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))))), B.Live{f1k1a_plant(), f1k1a_1_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))), B.Live{f1k1a_plant(), f1k1a_1_at45()}, B.Live{f1k1a_plant(), f1k1a_1_at90()}, f1k1a_1_stage45(), f1k1a_1_from90())

def f1k1a_1_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k1a_plant(), f1k1a_1_at0()}) == B.Live{f1k1a_plant(), f1k1a_1_at45()} : B.Live}:
  {==}

def f1k1a_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), B.Live{f1k1a_plant(), f1k1a_1_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n)))))), B.Live{f1k1a_plant(), f1k1a_1_at0()}, B.Live{f1k1a_plant(), f1k1a_1_at45()}, f1k1a_1_stage0(), f1k1a_1_from45())

def f1k1a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h7: {Open.half(Open.rot(e7)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k1a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k1a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k1a_plant(), f1k1a_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e7), True{}, h7) : {Blank.e_Live(Canon.fresh(f1k1a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k1a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k1a_plant(), f1k1a_start(_)} : B.Live}
  f1k1a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k1a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h7: {Open.half(Open.rot(e7)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), Canon.fresh(f1k1a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k1a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k1a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7):
  Sure.open_sure(f1k1a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k1a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), B.Live{f1k1a_plant(), f1k1a_1_at0()}, f1k1a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k1a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7), f1k1a_1_from0())

def f2k1a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k1a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k1a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k1a_plant(), f1k1a_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e7), True{}, h7) : {BlankN.e_Live(Canon.fresh(f2k1a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k1a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k1a_plant()), f2k1a_start(_)} : B.Live}
  f2k1a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k1a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
  for +e2: Open.Rest
  for +e3: Open.Rest
  for +e4: Open.Rest
  for +e5: Open.Rest
  for +e6: Open.Rest
  for +e7: Open.Rest
  for +e8: Open.Rest
  for +e9: Open.Rest
  for +o: +List<Bool>
  for +h7: {OpenT.half(Open.rot(e7)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), Canon.fresh(f2k1a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k1a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k1a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7):
  Sure.turned_sure(f2k1a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k1a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))))))), B.Live{f1k1a_plant(), f1k1a_1_at0()}, f2k1a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k1a_flat(), f2k1a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h7), f1k1a_1_from0())

# ==== f1k2a: F1 K2 2 B End-GateUnder-Inert-Hub-Link-Hub ====

def f1k2a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, B.bool_at(o, 2n), True{}, True{}, B.bool_at(o, 5n), True{}, B.bool_at(o, 7n), True{}, True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f1k2a_plant() -> B.Plant:
  B.Plant{[B.Hub{[B.Way{2n, Game.South{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}, B.Way{10n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{9n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{7n, Game.North{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{12n}, Some{6n}, Some{9n}}}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.East{}}, B.Way{8n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Hub{[B.Way{0n, Game.East{}}, B.Way{1n, Game.West{}}, B.Way{4n, Game.South{}}, B.Way{11n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{2n, Game.West{}}, B.Way{6n, Game.East{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{3n, Game.East{}}, B.Way{5n, Game.North{}}, B.Way{6n, Game.West{}}]}, B.Track{43003360, False{}, Game.South{}, Some{0n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{7n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Coal{}, Rate.Rate{11n, 59n}}]}

def f1k2a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 3n, 1n, e0), Open.tile(B.Smelter{}, 0n, 0n, e1), Open.tile(B.Node{}, 3n, 0n, e2), Open.tile(B.Smelter{}, 9n, 0n, e3), Open.phase(2n, 0n, Some{Game.Link{8n, 0n}}, e4), Open.tile(B.Underflow{}, 8n, 1n, e5), Open.tile(B.Smelter{}, 6n, 0n, e6), Open.tile(B.Router{}, 2n, 1n, e7), Open.tile(B.Smelter{}, 4n, 0n, e8), Open.phase(8n, 0n, None{}, e9)]}, [P.Inlet{3n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 1n, Game.North{}}], [Game.Link{3n, 0n}]}

def f1k2a_start(+c5: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f1k2a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k2a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k2a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k2a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k2a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k2a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k2a_plant(), f1k2a_start(Blank.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f2k2a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 1n, 7n, e0), Open.tile(B.Smelter{}, 0n, 9n, e1), Open.tile(B.Node{}, 0n, 7n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.phase(0n, 8n, Some{Game.Link{0n, 2n}}, e4), Open.tile(B.Underflow{}, 1n, 2n, e5), Open.tile(B.Smelter{}, 0n, 3n, e6), Open.tile(B.Router{}, 1n, 8n, e7), Open.tile(B.Smelter{}, 0n, 5n, e8), Open.phase(0n, 2n, None{}, e9)]}, [P.Inlet{1n, 7n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 8n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 2n, Game.East{}}], [Game.Link{0n, 7n}]}

def f2k2a_start(+c5: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 1n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f2k2a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k2a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k2a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k2a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k2a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k2a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k2a_plant()), f2k2a_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f1k2a_flat() -> M.Yes(Turn.flat_plant(f1k2a_plant())):
  {==}

# ---- f1k2a_0: a leak after 235 ticks. e5 at 8, 1 starts with False{} ----

def f1k2a_0_at0() -> B.State:
  f1k2a_start(Open.turned(False{}))

def f1k2a_0_at45() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 3n, 3n, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 2n, 0n}, B.Smelt{2n, 5n, 0n, 19, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 75n], 5n, True{}, False{}}

def f1k2a_0_at90() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 1n, 3n, 3n, 2n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 1n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 0n, 2n, 3n}, B.Smelt{2n, 9n, 0n, 24, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 15n], [150n, 90n], 10n, True{}, False{}}

def f1k2a_0_at135() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 2n, 3n, 2n}, B.Smelt{9n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 0n, False{}, 1n, 3n, 3n, 3n}, B.Smelt{1n, 10n, 0n, 29, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 281857216}, 281857216, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 15n, 12n], [285n, 45n], 15n, True{}, False{}}

def f1k2a_0_at180() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 5n, 2n, 3n, 2n}, B.Smelt{10n, 1n, 0n, 0, 1n}, B.Still{}, B.Smelt{10n, 2n, 0n, 1, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 3n, 2n, 3n}, B.Smelt{0n, 10n, 0n, 0, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 15n, 12n], [273n, 60n], 0n, True{}, False{}}

def f1k2a_0_at225() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 2n, 2n, 3n, 2n}, B.Smelt{9n, 2n, 0n, 1, 2n}, B.Still{}, B.Smelt{10n, 2n, 0n, 6, 1n}, B.Stock{1n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 3n, 3n, 3n}, B.Smelt{0n, 10n, 0n, 0, 1n}, B.Stock{0n, 2n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 357019200, M.Silicon{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 15n, 12n], [300n, 15n], 5n, True{}, False{}}

def f1k2a_0_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 10n, B.Live{f1k2a_plant(), f1k2a_0_at225()}))):
  {==}

def f1k2a_0_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k2a_plant(), f1k2a_0_at180()}) == B.Live{f1k2a_plant(), f1k2a_0_at225()} : B.Live}:
  {==}

def f1k2a_0_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 10n), B.Live{f1k2a_plant(), f1k2a_0_at180()}))):
  Open.onward(45n, 10n, B.Live{f1k2a_plant(), f1k2a_0_at180()}, B.Live{f1k2a_plant(), f1k2a_0_at225()}, f1k2a_0_stage180(), f1k2a_0_from225())

def f1k2a_0_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k2a_plant(), f1k2a_0_at135()}) == B.Live{f1k2a_plant(), f1k2a_0_at180()} : B.Live}:
  {==}

def f1k2a_0_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f1k2a_plant(), f1k2a_0_at135()}))):
  Open.onward(45n, Nat.add(45n, 10n), B.Live{f1k2a_plant(), f1k2a_0_at135()}, B.Live{f1k2a_plant(), f1k2a_0_at180()}, f1k2a_0_stage135(), f1k2a_0_from180())

def f1k2a_0_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k2a_plant(), f1k2a_0_at90()}) == B.Live{f1k2a_plant(), f1k2a_0_at135()} : B.Live}:
  {==}

def f1k2a_0_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f1k2a_plant(), f1k2a_0_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f1k2a_plant(), f1k2a_0_at90()}, B.Live{f1k2a_plant(), f1k2a_0_at135()}, f1k2a_0_stage90(), f1k2a_0_from135())

def f1k2a_0_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k2a_plant(), f1k2a_0_at45()}) == B.Live{f1k2a_plant(), f1k2a_0_at90()} : B.Live}:
  {==}

def f1k2a_0_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f1k2a_plant(), f1k2a_0_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f1k2a_plant(), f1k2a_0_at45()}, B.Live{f1k2a_plant(), f1k2a_0_at90()}, f1k2a_0_stage45(), f1k2a_0_from90())

def f1k2a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k2a_plant(), f1k2a_0_at0()}) == B.Live{f1k2a_plant(), f1k2a_0_at45()} : B.Live}:
  {==}

def f1k2a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k2a_plant(), f1k2a_0_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f1k2a_plant(), f1k2a_0_at0()}, B.Live{f1k2a_plant(), f1k2a_0_at45()}, f1k2a_0_stage0(), f1k2a_0_from45())

def f1k2a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k2a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k2a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k2a_plant(), f1k2a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f1k2a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k2a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k2a_plant(), f1k2a_start(_)} : B.Live}
  f1k2a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k2a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f1k2a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k2a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k2a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.open_sure(f1k2a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k2a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k2a_plant(), f1k2a_0_at0()}, f1k2a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k2a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f1k2a_0_from0())

def f2k2a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k2a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k2a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k2a_plant(), f1k2a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f2k2a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k2a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k2a_plant()), f2k2a_start(_)} : B.Live}
  f2k2a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k2a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f2k2a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k2a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k2a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.turned_sure(f2k2a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k2a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k2a_plant(), f1k2a_0_at0()}, f2k2a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k2a_flat(), f2k2a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f1k2a_0_from0())

# ---- f1k2a_1: a leak after 235 ticks. e5 at 8, 1 starts with True{} ----

def f1k2a_1_at0() -> B.State:
  f1k2a_start(Open.turned(True{}))

def f1k2a_1_at45() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 3n, 3n, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 2n, 0n}, B.Smelt{2n, 5n, 0n, 19, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 1n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [15n, 75n], 5n, True{}, False{}}

def f1k2a_1_at90() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 1n, 3n, 3n, 2n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 1n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 0n, 2n, 3n}, B.Smelt{2n, 9n, 0n, 24, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 15n], [150n, 90n], 10n, True{}, False{}}

def f1k2a_1_at135() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 2n, 3n, 2n}, B.Smelt{9n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 0n, False{}, 1n, 3n, 3n, 3n}, B.Smelt{1n, 10n, 0n, 29, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 281857216}, 281857216, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 15n, 12n], [285n, 45n], 15n, True{}, False{}}

def f1k2a_1_at180() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 5n, 2n, 3n, 2n}, B.Smelt{10n, 1n, 0n, 0, 1n}, B.Still{}, B.Smelt{10n, 2n, 0n, 1, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 3n, 2n, 3n}, B.Smelt{0n, 10n, 0n, 0, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 15n, 12n], [273n, 60n], 0n, True{}, False{}}

def f1k2a_1_at225() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 2n, 2n, 3n, 2n}, B.Smelt{9n, 2n, 0n, 1, 2n}, B.Still{}, B.Smelt{10n, 2n, 0n, 6, 1n}, B.Stock{1n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 3n, 3n, 3n}, B.Smelt{0n, 10n, 0n, 0, 1n}, B.Stock{0n, 2n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 357019200, M.Silicon{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 1n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 15n, 12n], [300n, 15n], 5n, True{}, False{}}

def f1k2a_1_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 10n, B.Live{f1k2a_plant(), f1k2a_1_at225()}))):
  {==}

def f1k2a_1_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k2a_plant(), f1k2a_1_at180()}) == B.Live{f1k2a_plant(), f1k2a_1_at225()} : B.Live}:
  {==}

def f1k2a_1_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 10n), B.Live{f1k2a_plant(), f1k2a_1_at180()}))):
  Open.onward(45n, 10n, B.Live{f1k2a_plant(), f1k2a_1_at180()}, B.Live{f1k2a_plant(), f1k2a_1_at225()}, f1k2a_1_stage180(), f1k2a_1_from225())

def f1k2a_1_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k2a_plant(), f1k2a_1_at135()}) == B.Live{f1k2a_plant(), f1k2a_1_at180()} : B.Live}:
  {==}

def f1k2a_1_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f1k2a_plant(), f1k2a_1_at135()}))):
  Open.onward(45n, Nat.add(45n, 10n), B.Live{f1k2a_plant(), f1k2a_1_at135()}, B.Live{f1k2a_plant(), f1k2a_1_at180()}, f1k2a_1_stage135(), f1k2a_1_from180())

def f1k2a_1_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k2a_plant(), f1k2a_1_at90()}) == B.Live{f1k2a_plant(), f1k2a_1_at135()} : B.Live}:
  {==}

def f1k2a_1_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f1k2a_plant(), f1k2a_1_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f1k2a_plant(), f1k2a_1_at90()}, B.Live{f1k2a_plant(), f1k2a_1_at135()}, f1k2a_1_stage90(), f1k2a_1_from135())

def f1k2a_1_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k2a_plant(), f1k2a_1_at45()}) == B.Live{f1k2a_plant(), f1k2a_1_at90()} : B.Live}:
  {==}

def f1k2a_1_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f1k2a_plant(), f1k2a_1_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f1k2a_plant(), f1k2a_1_at45()}, B.Live{f1k2a_plant(), f1k2a_1_at90()}, f1k2a_1_stage45(), f1k2a_1_from90())

def f1k2a_1_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k2a_plant(), f1k2a_1_at0()}) == B.Live{f1k2a_plant(), f1k2a_1_at45()} : B.Live}:
  {==}

def f1k2a_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k2a_plant(), f1k2a_1_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f1k2a_plant(), f1k2a_1_at0()}, B.Live{f1k2a_plant(), f1k2a_1_at45()}, f1k2a_1_stage0(), f1k2a_1_from45())

def f1k2a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k2a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k2a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k2a_plant(), f1k2a_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k2a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k2a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k2a_plant(), f1k2a_start(_)} : B.Live}
  f1k2a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k2a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f1k2a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k2a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k2a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.open_sure(f1k2a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k2a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k2a_plant(), f1k2a_1_at0()}, f1k2a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k2a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f1k2a_1_from0())

def f2k2a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k2a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k2a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k2a_plant(), f1k2a_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k2a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k2a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k2a_plant()), f2k2a_start(_)} : B.Live}
  f2k2a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k2a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f2k2a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k2a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k2a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.turned_sure(f2k2a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k2a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k2a_plant(), f1k2a_1_at0()}, f2k2a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k2a_flat(), f2k2a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f1k2a_1_from0())

# ==== f1k3a: F1 K3 3 B End-GateUnder-Inert-Hub-Link-Hub ====

def f1k3a_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), True{}, B.bool_at(o, 2n), True{}, True{}, B.bool_at(o, 5n), True{}, B.bool_at(o, 7n), True{}, True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n), B.bool_at(o, 16n), B.bool_at(o, 17n)]

def f1k3a_plant() -> B.Plant:
  B.Plant{[B.Hub{[B.Way{2n, Game.South{}}, B.Way{7n, Game.West{}}, B.Way{8n, Game.East{}}, B.Way{10n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{4n, Game.East{}}, B.Way{7n, Game.East{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.West{}}, B.Way{9n, Game.West{}}]}, B.Span{True{}, True{}, Some{B.Way{9n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{7n, Game.North{}}, B.Way{13n, Game.South{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{3n}, Some{12n}, Some{6n}, Some{9n}}}, B.Oven{True{}, 1, 40, [B.Way{5n, Game.East{}}, B.Way{8n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Hub{[B.Way{0n, Game.East{}}, B.Way{1n, Game.West{}}, B.Way{4n, Game.South{}}, B.Way{11n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{2n, Game.West{}}, B.Way{6n, Game.East{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{3n, Game.East{}}, B.Way{5n, Game.North{}}, B.Way{6n, Game.West{}}]}, B.Track{43003360, False{}, Game.South{}, Some{0n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{7n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{16n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{17n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 15n, M.Coal{}, Rate.Rate{11n, 59n}}]}

def f1k3a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 3n, 1n, e0), Open.tile(B.Smelter{}, 0n, 0n, e1), Open.tile(B.Node{}, 3n, 0n, e2), Open.tile(B.Smelter{}, 9n, 0n, e3), Open.phase(2n, 0n, Some{Game.Link{8n, 0n}}, e4), Open.tile(B.Underflow{}, 8n, 1n, e5), Open.tile(B.Smelter{}, 6n, 0n, e6), Open.tile(B.Router{}, 2n, 1n, e7), Open.tile(B.Smelter{}, 4n, 0n, e8), Open.phase(8n, 0n, None{}, e9)]}, [P.Inlet{3n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 1n, Game.North{}}, P.Outlet{2n, 0n, Game.South{}}], [Game.Link{3n, 0n}]}

def f1k3a_start(+c5: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f1k3a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k3a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k3a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k3a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k3a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k3a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k3a_plant(), f1k3a_start(Blank.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f2k3a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Router{}, 1n, 7n, e0), Open.tile(B.Smelter{}, 0n, 9n, e1), Open.tile(B.Node{}, 0n, 7n, e2), Open.tile(B.Smelter{}, 0n, 0n, e3), Open.phase(0n, 8n, Some{Game.Link{0n, 2n}}, e4), Open.tile(B.Underflow{}, 1n, 2n, e5), Open.tile(B.Smelter{}, 0n, 3n, e6), Open.tile(B.Router{}, 1n, 8n, e7), Open.tile(B.Smelter{}, 0n, 5n, e8), Open.phase(0n, 2n, None{}, e9)]}, [P.Inlet{1n, 7n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 8n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 2n, Game.East{}}, P.Outlet{0n, 8n, Game.West{}}], [Game.Link{0n, 7n}]}

def f2k3a_start(+c5: B.Cell) -> B.State:
  B.State{[B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c5, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}, B.Still{}], [0n, 1n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [0n, 0n], 0n, False{}, False{}}

def f2k3a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k3a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k3a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k3a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k3a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k3a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k3a_plant()), f2k3a_start(BlankN.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f1k3a_flat() -> M.Yes(Turn.flat_plant(f1k3a_plant())):
  {==}

# ---- f1k3a_0: a leak after 235 ticks. e5 at 8, 1 starts with False{} ----

def f1k3a_0_at0() -> B.State:
  f1k3a_start(Open.turned(False{}))

def f1k3a_0_at45() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 3n, 3n, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 2n, 0n}, B.Smelt{2n, 5n, 0n, 19, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 1n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 75n], 5n, True{}, False{}}

def f1k3a_0_at90() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 1n, 3n, 3n, 2n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 1n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 0n, 2n, 3n}, B.Smelt{2n, 9n, 0n, 24, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n], [150n, 90n], 10n, True{}, False{}}

def f1k3a_0_at135() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 2n, 3n, 2n}, B.Smelt{9n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 0n, False{}, 1n, 3n, 3n, 3n}, B.Smelt{1n, 10n, 0n, 29, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 281857216}, 281857216, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [285n, 45n], 15n, True{}, False{}}

def f1k3a_0_at180() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 5n, 2n, 3n, 2n}, B.Smelt{10n, 1n, 0n, 0, 1n}, B.Still{}, B.Smelt{10n, 2n, 0n, 1, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 3n, 2n, 3n}, B.Smelt{0n, 10n, 0n, 0, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [273n, 60n], 0n, True{}, False{}}

def f1k3a_0_at225() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 2n, 2n, 3n, 2n}, B.Smelt{9n, 2n, 0n, 1, 2n}, B.Still{}, B.Smelt{10n, 2n, 0n, 6, 1n}, B.Stock{1n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 3n, 3n, 3n}, B.Smelt{0n, 10n, 0n, 0, 1n}, B.Stock{0n, 2n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 357019200, M.Silicon{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [300n, 15n], 5n, True{}, False{}}

def f1k3a_0_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 10n, B.Live{f1k3a_plant(), f1k3a_0_at225()}))):
  {==}

def f1k3a_0_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k3a_plant(), f1k3a_0_at180()}) == B.Live{f1k3a_plant(), f1k3a_0_at225()} : B.Live}:
  {==}

def f1k3a_0_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 10n), B.Live{f1k3a_plant(), f1k3a_0_at180()}))):
  Open.onward(45n, 10n, B.Live{f1k3a_plant(), f1k3a_0_at180()}, B.Live{f1k3a_plant(), f1k3a_0_at225()}, f1k3a_0_stage180(), f1k3a_0_from225())

def f1k3a_0_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k3a_plant(), f1k3a_0_at135()}) == B.Live{f1k3a_plant(), f1k3a_0_at180()} : B.Live}:
  {==}

def f1k3a_0_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f1k3a_plant(), f1k3a_0_at135()}))):
  Open.onward(45n, Nat.add(45n, 10n), B.Live{f1k3a_plant(), f1k3a_0_at135()}, B.Live{f1k3a_plant(), f1k3a_0_at180()}, f1k3a_0_stage135(), f1k3a_0_from180())

def f1k3a_0_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k3a_plant(), f1k3a_0_at90()}) == B.Live{f1k3a_plant(), f1k3a_0_at135()} : B.Live}:
  {==}

def f1k3a_0_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f1k3a_plant(), f1k3a_0_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f1k3a_plant(), f1k3a_0_at90()}, B.Live{f1k3a_plant(), f1k3a_0_at135()}, f1k3a_0_stage90(), f1k3a_0_from135())

def f1k3a_0_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k3a_plant(), f1k3a_0_at45()}) == B.Live{f1k3a_plant(), f1k3a_0_at90()} : B.Live}:
  {==}

def f1k3a_0_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f1k3a_plant(), f1k3a_0_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f1k3a_plant(), f1k3a_0_at45()}, B.Live{f1k3a_plant(), f1k3a_0_at90()}, f1k3a_0_stage45(), f1k3a_0_from90())

def f1k3a_0_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k3a_plant(), f1k3a_0_at0()}) == B.Live{f1k3a_plant(), f1k3a_0_at45()} : B.Live}:
  {==}

def f1k3a_0_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k3a_plant(), f1k3a_0_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f1k3a_plant(), f1k3a_0_at0()}, B.Live{f1k3a_plant(), f1k3a_0_at45()}, f1k3a_0_stage0(), f1k3a_0_from45())

def f1k3a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k3a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k3a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k3a_plant(), f1k3a_0_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f1k3a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k3a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k3a_plant(), f1k3a_start(_)} : B.Live}
  f1k3a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k3a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f1k3a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k3a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k3a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.open_sure(f1k3a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k3a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k3a_plant(), f1k3a_0_at0()}, f1k3a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k3a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f1k3a_0_from0())

def f2k3a_0_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k3a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k3a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k3a_plant(), f1k3a_0_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f2k3a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k3a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k3a_plant()), f2k3a_start(_)} : B.Live}
  f2k3a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k3a_0_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f2k3a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k3a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k3a_0_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.turned_sure(f2k3a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k3a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k3a_plant(), f1k3a_0_at0()}, f2k3a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k3a_flat(), f2k3a_0_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f1k3a_0_from0())

# ---- f1k3a_1: a leak after 235 ticks. e5 at 8, 1 starts with True{} ----

def f1k3a_1_at0() -> B.State:
  f1k3a_start(Open.turned(True{}))

def f1k3a_1_at45() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 3n, 3n, 0n}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 2n, 0n}, B.Smelt{2n, 5n, 0n, 19, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}, B.Still{}], [0n, 1n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n, 16n, 17n], [15n, 75n], 5n, True{}, False{}}

def f1k3a_1_at90() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 1n, 3n, 3n, 2n}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 1n, M.Silicon{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 0n, 2n, 3n}, B.Smelt{2n, 9n, 0n, 24, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 408129280, M.Sand{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n], [150n, 90n], 10n, True{}, False{}}

def f1k3a_1_at135() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 0n, 2n, 3n, 2n}, B.Smelt{9n, 1n, 0n, 0, 0n}, B.Still{}, B.Smelt{7n, 1n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 0n, False{}, 1n, 3n, 3n, 3n}, B.Smelt{1n, 10n, 0n, 29, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 365125920, M.Sand{}, 150377552}, 150377552, 0n}, B.Belt{M.Three{M.Coal{}, 473036960, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.One{M.Silicon{}, 281857216}, 281857216, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [285n, 45n], 15n, True{}, False{}}

def f1k3a_1_at180() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 5n, 2n, 3n, 2n}, B.Smelt{10n, 1n, 0n, 0, 1n}, B.Still{}, B.Smelt{10n, 2n, 0n, 1, 0n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 3n, 2n, 3n}, B.Smelt{0n, 10n, 0n, 0, 1n}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Belt{M.Three{M.Sand{}, 536870912, M.Sand{}, 322122560, M.Sand{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Coal{}, 430033600, M.Coal{}, 215016800}, 215016800, 0n}, B.Belt{M.Two{M.Silicon{}, 375809696, M.Silicon{}, 75161928}, 75161928, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [273n, 60n], 0n, True{}, False{}}

def f1k3a_1_at225() -> B.State:
  B.State{[B.Held{Some{M.Sand{}}, 10n, False{}, 2n, 2n, 3n, 2n}, B.Smelt{9n, 2n, 0n, 1, 2n}, B.Still{}, B.Smelt{10n, 2n, 0n, 6, 1n}, B.Stock{1n, 0n, 0n, M.Sand{}, 0n, [], 0n, True{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{10n, 1n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 11n, False{}, 0n, 3n, 3n, 3n}, B.Smelt{0n, 10n, 0n, 0, 1n}, B.Stock{0n, 2n, 1n, M.Sand{}, 2n, [], 0n, False{}}, B.Belt{M.Two{M.Sand{}, 451132640, M.Sand{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Coal{}, 357019200, M.Silicon{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}, B.Still{}], [0n, 1n, 3n, 4n, 6n, 7n, 8n, 9n, 10n, 11n, 17n, 16n, 12n], [300n, 15n], 5n, True{}, False{}}

def f1k3a_1_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 10n, B.Live{f1k3a_plant(), f1k3a_1_at225()}))):
  {==}

def f1k3a_1_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k3a_plant(), f1k3a_1_at180()}) == B.Live{f1k3a_plant(), f1k3a_1_at225()} : B.Live}:
  {==}

def f1k3a_1_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 10n), B.Live{f1k3a_plant(), f1k3a_1_at180()}))):
  Open.onward(45n, 10n, B.Live{f1k3a_plant(), f1k3a_1_at180()}, B.Live{f1k3a_plant(), f1k3a_1_at225()}, f1k3a_1_stage180(), f1k3a_1_from225())

def f1k3a_1_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k3a_plant(), f1k3a_1_at135()}) == B.Live{f1k3a_plant(), f1k3a_1_at180()} : B.Live}:
  {==}

def f1k3a_1_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f1k3a_plant(), f1k3a_1_at135()}))):
  Open.onward(45n, Nat.add(45n, 10n), B.Live{f1k3a_plant(), f1k3a_1_at135()}, B.Live{f1k3a_plant(), f1k3a_1_at180()}, f1k3a_1_stage135(), f1k3a_1_from180())

def f1k3a_1_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k3a_plant(), f1k3a_1_at90()}) == B.Live{f1k3a_plant(), f1k3a_1_at135()} : B.Live}:
  {==}

def f1k3a_1_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f1k3a_plant(), f1k3a_1_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 10n)), B.Live{f1k3a_plant(), f1k3a_1_at90()}, B.Live{f1k3a_plant(), f1k3a_1_at135()}, f1k3a_1_stage90(), f1k3a_1_from135())

def f1k3a_1_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k3a_plant(), f1k3a_1_at45()}) == B.Live{f1k3a_plant(), f1k3a_1_at90()} : B.Live}:
  {==}

def f1k3a_1_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f1k3a_plant(), f1k3a_1_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))), B.Live{f1k3a_plant(), f1k3a_1_at45()}, B.Live{f1k3a_plant(), f1k3a_1_at90()}, f1k3a_1_stage45(), f1k3a_1_from90())

def f1k3a_1_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k3a_plant(), f1k3a_1_at0()}) == B.Live{f1k3a_plant(), f1k3a_1_at45()} : B.Live}:
  {==}

def f1k3a_1_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k3a_plant(), f1k3a_1_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n)))), B.Live{f1k3a_plant(), f1k3a_1_at0()}, B.Live{f1k3a_plant(), f1k3a_1_at45()}, f1k3a_1_stage0(), f1k3a_1_from45())

def f1k3a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k3a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k3a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k3a_plant(), f1k3a_1_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k3a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k3a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k3a_plant(), f1k3a_start(_)} : B.Live}
  f1k3a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k3a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f1k3a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k3a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k3a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.open_sure(f1k3a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k3a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k3a_plant(), f1k3a_1_at0()}, f1k3a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k3a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f1k3a_1_from0())

def f2k3a_1_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k3a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k3a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k3a_plant(), f1k3a_1_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k3a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k3a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k3a_plant()), f2k3a_start(_)} : B.Live}
  f2k3a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k3a_1_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), Canon.fresh(f2k3a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k3a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k3a_1_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5):
  Sure.turned_sure(f2k3a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k3a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 10n))))), B.Live{f1k3a_plant(), f1k3a_1_at0()}, f2k3a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k3a_flat(), f2k3a_1_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h5), f1k3a_1_from0())

# ==== f1k4a: F1 K4 4 B End-GateUnder-Inert-Hub-Link-GateOver ====

def f1k4a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, B.bool_at(o, 1n), True{}, True{}, B.bool_at(o, 4n), B.bool_at(o, 5n), True{}, True{}, B.bool_at(o, 8n), True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f1k4a_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{5n, Game.West{}}, B.Way{7n, Game.East{}}, B.Way{8n, Game.West{}}]}, B.Gate{B.Over{}, None{}, B.Four{Some{5n}, Some{11n}, Some{9n}, Some{2n}}}, B.Span{True{}, True{}, Some{B.Way{3n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{9n, Game.West{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{4n, Game.North{}}, B.Way{6n, Game.East{}}, B.Way{7n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{6n}, Some{12n}, Some{7n}, Some{3n}}}, B.Hub{[B.Way{0n, Game.East{}}, B.Way{1n, Game.West{}}, B.Way{8n, Game.South{}}, B.Way{10n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{4n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{3n, Game.East{}}, B.Way{4n, Game.East{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.East{}}, B.Way{2n, Game.East{}}]}, B.Track{43003360, False{}, Game.South{}, Some{5n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{1n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f1k4a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 4n, 0n, e0), Open.tile(B.Overflow{}, 2n, 1n, e1), Open.phase(2n, 0n, Some{Game.Link{8n, 0n}}, e2), Open.phase(8n, 0n, None{}, e3), Open.tile(B.Underflow{}, 8n, 1n, e4), Open.tile(B.Router{}, 3n, 1n, e5), Open.tile(B.Smelter{}, 9n, 0n, e6), Open.tile(B.Smelter{}, 6n, 0n, e7), Open.tile(B.Node{}, 3n, 0n, e8), Open.tile(B.Smelter{}, 0n, 0n, e9)]}, [P.Inlet{3n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 1n, Game.North{}}], [Game.Link{3n, 0n}]}

def f1k4a_start(+c1: B.Cell, +c4: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, c1, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c4, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f1k4a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k4a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k4a_plant(), f1k4a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e4))))} : B.Live}:
  {==}

def f2k4a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 5n, e0), Open.tile(B.Overflow{}, 1n, 8n, e1), Open.phase(0n, 8n, Some{Game.Link{0n, 2n}}, e2), Open.phase(0n, 2n, None{}, e3), Open.tile(B.Underflow{}, 1n, 2n, e4), Open.tile(B.Router{}, 1n, 7n, e5), Open.tile(B.Smelter{}, 0n, 0n, e6), Open.tile(B.Smelter{}, 0n, 3n, e7), Open.tile(B.Node{}, 0n, 7n, e8), Open.tile(B.Smelter{}, 0n, 9n, e9)]}, [P.Inlet{1n, 7n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 8n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 2n, Game.East{}}], [Game.Link{0n, 7n}]}

def f2k4a_start(+c1: B.Cell, +c4: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, c1, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c4, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f2k4a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k4a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k4a_plant()), f2k4a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e4))))} : B.Live}:
  {==}

def f1k4a_flat() -> M.Yes(Turn.flat_plant(f1k4a_plant())):
  {==}

# ---- f1k4a_00: a leak after 157 ticks. e1 at 2, 1 starts with False{}, e4 at 8, 1 starts with False{} ----

def f1k4a_00_at0() -> B.State:
  f1k4a_start(Open.turned(False{}), Open.turned(False{}))

def f1k4a_00_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 1n, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f1k4a_00_at90() -> B.State:
  B.State{[B.Smelt{6n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 0n, 1n, 0n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f1k4a_00_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 0n, 1n, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [105n, 45n], 15n, True{}, False{}}

def f1k4a_00_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k4a_plant(), f1k4a_00_at135()}))):
  {==}

def f1k4a_00_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k4a_plant(), f1k4a_00_at90()}) == B.Live{f1k4a_plant(), f1k4a_00_at135()} : B.Live}:
  {==}

def f1k4a_00_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k4a_plant(), f1k4a_00_at90()}))):
  Open.onward(45n, 22n, B.Live{f1k4a_plant(), f1k4a_00_at90()}, B.Live{f1k4a_plant(), f1k4a_00_at135()}, f1k4a_00_stage90(), f1k4a_00_from135())

def f1k4a_00_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k4a_plant(), f1k4a_00_at45()}) == B.Live{f1k4a_plant(), f1k4a_00_at90()} : B.Live}:
  {==}

def f1k4a_00_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k4a_plant(), f1k4a_00_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k4a_plant(), f1k4a_00_at45()}, B.Live{f1k4a_plant(), f1k4a_00_at90()}, f1k4a_00_stage45(), f1k4a_00_from90())

def f1k4a_00_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k4a_plant(), f1k4a_00_at0()}) == B.Live{f1k4a_plant(), f1k4a_00_at45()} : B.Live}:
  {==}

def f1k4a_00_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k4a_plant(), f1k4a_00_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k4a_plant(), f1k4a_00_at0()}, B.Live{f1k4a_plant(), f1k4a_00_at45()}, f1k4a_00_stage0(), f1k4a_00_from45())

def f1k4a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k4a_plant(), f1k4a_00_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f1k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k4a_plant(), f1k4a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f1k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k4a_plant(), f1k4a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f1k4a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k4a_00_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f1k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k4a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4):
  Sure.open_sure(f1k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k4a_plant(), f1k4a_00_at0()}, f1k4a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k4a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4), f1k4a_00_from0())

def f2k4a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k4a_plant(), f1k4a_00_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f2k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k4a_plant()), f2k4a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f2k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k4a_plant()), f2k4a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f2k4a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k4a_00_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f2k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k4a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4):
  Sure.turned_sure(f2k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k4a_plant(), f1k4a_00_at0()}, f2k4a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k4a_flat(), f2k4a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4), f1k4a_00_from0())

# ---- f1k4a_01: a leak after 157 ticks. e1 at 2, 1 starts with True{}, e4 at 8, 1 starts with False{} ----

def f1k4a_01_at0() -> B.State:
  f1k4a_start(Open.turned(True{}), Open.turned(False{}))

def f1k4a_01_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 1n, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f1k4a_01_at90() -> B.State:
  B.State{[B.Smelt{6n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 0n, 1n, 0n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f1k4a_01_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 0n, 1n, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [105n, 45n], 15n, True{}, False{}}

def f1k4a_01_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k4a_plant(), f1k4a_01_at135()}))):
  {==}

def f1k4a_01_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k4a_plant(), f1k4a_01_at90()}) == B.Live{f1k4a_plant(), f1k4a_01_at135()} : B.Live}:
  {==}

def f1k4a_01_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k4a_plant(), f1k4a_01_at90()}))):
  Open.onward(45n, 22n, B.Live{f1k4a_plant(), f1k4a_01_at90()}, B.Live{f1k4a_plant(), f1k4a_01_at135()}, f1k4a_01_stage90(), f1k4a_01_from135())

def f1k4a_01_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k4a_plant(), f1k4a_01_at45()}) == B.Live{f1k4a_plant(), f1k4a_01_at90()} : B.Live}:
  {==}

def f1k4a_01_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k4a_plant(), f1k4a_01_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k4a_plant(), f1k4a_01_at45()}, B.Live{f1k4a_plant(), f1k4a_01_at90()}, f1k4a_01_stage45(), f1k4a_01_from90())

def f1k4a_01_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k4a_plant(), f1k4a_01_at0()}) == B.Live{f1k4a_plant(), f1k4a_01_at45()} : B.Live}:
  {==}

def f1k4a_01_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k4a_plant(), f1k4a_01_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k4a_plant(), f1k4a_01_at0()}, B.Live{f1k4a_plant(), f1k4a_01_at45()}, f1k4a_01_stage0(), f1k4a_01_from45())

def f1k4a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k4a_plant(), f1k4a_01_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f1k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k4a_plant(), f1k4a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), False{}, h4) : {Blank.e_Live(Canon.fresh(f1k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k4a_plant(), f1k4a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f1k4a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k4a_01_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f1k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k4a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4):
  Sure.open_sure(f1k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k4a_plant(), f1k4a_01_at0()}, f1k4a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k4a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4), f1k4a_01_from0())

def f2k4a_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k4a_plant(), f1k4a_01_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f2k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k4a_plant()), f2k4a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), False{}, h4) : {BlankN.e_Live(Canon.fresh(f2k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k4a_plant()), f2k4a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f2k4a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k4a_01_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f2k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k4a_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4):
  Sure.turned_sure(f2k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k4a_plant(), f1k4a_01_at0()}, f2k4a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k4a_flat(), f2k4a_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4), f1k4a_01_from0())

# ---- f1k4a_10: a leak after 157 ticks. e1 at 2, 1 starts with False{}, e4 at 8, 1 starts with True{} ----

def f1k4a_10_at0() -> B.State:
  f1k4a_start(Open.turned(False{}), Open.turned(True{}))

def f1k4a_10_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 1n, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f1k4a_10_at90() -> B.State:
  B.State{[B.Smelt{6n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 0n, 1n, 0n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f1k4a_10_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 0n, 1n, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [105n, 45n], 15n, True{}, False{}}

def f1k4a_10_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k4a_plant(), f1k4a_10_at135()}))):
  {==}

def f1k4a_10_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k4a_plant(), f1k4a_10_at90()}) == B.Live{f1k4a_plant(), f1k4a_10_at135()} : B.Live}:
  {==}

def f1k4a_10_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k4a_plant(), f1k4a_10_at90()}))):
  Open.onward(45n, 22n, B.Live{f1k4a_plant(), f1k4a_10_at90()}, B.Live{f1k4a_plant(), f1k4a_10_at135()}, f1k4a_10_stage90(), f1k4a_10_from135())

def f1k4a_10_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k4a_plant(), f1k4a_10_at45()}) == B.Live{f1k4a_plant(), f1k4a_10_at90()} : B.Live}:
  {==}

def f1k4a_10_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k4a_plant(), f1k4a_10_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k4a_plant(), f1k4a_10_at45()}, B.Live{f1k4a_plant(), f1k4a_10_at90()}, f1k4a_10_stage45(), f1k4a_10_from90())

def f1k4a_10_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k4a_plant(), f1k4a_10_at0()}) == B.Live{f1k4a_plant(), f1k4a_10_at45()} : B.Live}:
  {==}

def f1k4a_10_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k4a_plant(), f1k4a_10_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k4a_plant(), f1k4a_10_at0()}, B.Live{f1k4a_plant(), f1k4a_10_at45()}, f1k4a_10_stage0(), f1k4a_10_from45())

def f1k4a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k4a_plant(), f1k4a_10_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f1k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k4a_plant(), f1k4a_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f1k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k4a_plant(), f1k4a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f1k4a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k4a_10_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f1k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k4a_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4):
  Sure.open_sure(f1k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k4a_plant(), f1k4a_10_at0()}, f1k4a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k4a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4), f1k4a_10_from0())

def f2k4a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k4a_plant(), f1k4a_10_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f2k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k4a_plant()), f2k4a_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f2k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k4a_plant()), f2k4a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f2k4a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k4a_10_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f2k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k4a_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4):
  Sure.turned_sure(f2k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k4a_plant(), f1k4a_10_at0()}, f2k4a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k4a_flat(), f2k4a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4), f1k4a_10_from0())

# ---- f1k4a_11: a leak after 157 ticks. e1 at 2, 1 starts with True{}, e4 at 8, 1 starts with True{} ----

def f1k4a_11_at0() -> B.State:
  f1k4a_start(Open.turned(True{}), Open.turned(True{}))

def f1k4a_11_at45() -> B.State:
  B.State{[B.Smelt{3n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Held{None{}, 0n, False{}, 0n, 0n, 1n, 0n}, B.Smelt{0n, 3n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Still{}, B.Smelt{2n, 0n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f1k4a_11_at90() -> B.State:
  B.State{[B.Smelt{6n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 0n, 1n, 0n}, B.Smelt{0n, 9n, 0n, 0, 0n}, B.Smelt{0n, 4n, 0n, 0, 0n}, B.Still{}, B.Smelt{5n, 0n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f1k4a_11_at135() -> B.State:
  B.State{[B.Smelt{10n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{1n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 0n, 1n, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Still{}, B.Smelt{9n, 0n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 494404448, M.Coal{}, 258020160, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Sand{}, 131533368}, 131533368, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 5n, 6n, 7n, 9n, 10n, 11n, 15n, 12n], [105n, 45n], 15n, True{}, False{}}

def f1k4a_11_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 22n, B.Live{f1k4a_plant(), f1k4a_11_at135()}))):
  {==}

def f1k4a_11_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k4a_plant(), f1k4a_11_at90()}) == B.Live{f1k4a_plant(), f1k4a_11_at135()} : B.Live}:
  {==}

def f1k4a_11_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 22n), B.Live{f1k4a_plant(), f1k4a_11_at90()}))):
  Open.onward(45n, 22n, B.Live{f1k4a_plant(), f1k4a_11_at90()}, B.Live{f1k4a_plant(), f1k4a_11_at135()}, f1k4a_11_stage90(), f1k4a_11_from135())

def f1k4a_11_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k4a_plant(), f1k4a_11_at45()}) == B.Live{f1k4a_plant(), f1k4a_11_at90()} : B.Live}:
  {==}

def f1k4a_11_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k4a_plant(), f1k4a_11_at45()}))):
  Open.onward(45n, Nat.add(45n, 22n), B.Live{f1k4a_plant(), f1k4a_11_at45()}, B.Live{f1k4a_plant(), f1k4a_11_at90()}, f1k4a_11_stage45(), f1k4a_11_from90())

def f1k4a_11_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k4a_plant(), f1k4a_11_at0()}) == B.Live{f1k4a_plant(), f1k4a_11_at45()} : B.Live}:
  {==}

def f1k4a_11_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k4a_plant(), f1k4a_11_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 22n)), B.Live{f1k4a_plant(), f1k4a_11_at0()}, B.Live{f1k4a_plant(), f1k4a_11_at45()}, f1k4a_11_stage0(), f1k4a_11_from45())

def f1k4a_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h4: {Open.half(Open.rot(e4)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k4a_plant(), f1k4a_11_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f1k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k4a_plant(), f1k4a_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e4), True{}, h4) : {Blank.e_Live(Canon.fresh(f1k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k4a_plant(), f1k4a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f1k4a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k4a_11_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f1k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k4a_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4):
  Sure.open_sure(f1k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k4a_plant(), f1k4a_11_at0()}, f1k4a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k4a_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4), f1k4a_11_from0())

def f2k4a_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h4: {OpenT.half(Open.rot(e4)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k4a_plant(), f1k4a_11_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f2k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k4a_plant()), f2k4a_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e4), True{}, h4) : {BlankN.e_Live(Canon.fresh(f2k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k4a_plant()), f2k4a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f2k4a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k4a_11_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), Canon.fresh(f2k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k4a_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4):
  Sure.turned_sure(f2k4a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k4a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, 22n))), B.Live{f1k4a_plant(), f1k4a_11_at0()}, f2k4a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k4a_flat(), f2k4a_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h4), f1k4a_11_from0())

# ==== f1k5a: F1 K5 4 B End-GateUnder-Inert-Hub-Link-GateUnder ====

def f1k5a_on(+o: +List<Bool>) -> +List<Bool>:
  [True{}, B.bool_at(o, 1n), True{}, True{}, True{}, B.bool_at(o, 5n), B.bool_at(o, 6n), B.bool_at(o, 7n), True{}, True{}, B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f1k5a_plant() -> B.Plant:
  B.Plant{[B.Oven{True{}, 1, 40, [B.Way{3n, Game.West{}}, B.Way{5n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{6n}, Some{11n}, Some{8n}, Some{2n}}}, B.Span{True{}, True{}, Some{B.Way{3n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{1n, Game.North{}}, B.Way{7n, Game.East{}}, B.Way{8n, Game.West{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{0n, Game.East{}}, B.Way{5n, Game.North{}}, B.Way{9n, Game.West{}}]}, B.Oven{True{}, 1, 40, [B.Way{6n, Game.West{}}, B.Way{7n, Game.West{}}, B.Way{9n, Game.East{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{0n}, Some{12n}, Some{9n}, Some{3n}}}, B.Hub{[B.Way{1n, Game.West{}}, B.Way{4n, Game.East{}}, B.Way{7n, Game.South{}}, B.Way{10n, Game.North{}}]}, B.Fixed{}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.East{}}, B.Way{2n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{3n, Game.East{}}, B.Way{4n, Game.West{}}, B.Way{5n, Game.East{}}]}, B.Track{43003360, False{}, Game.South{}, Some{6n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{1n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f1k5a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 9n, 0n, e0), Open.tile(B.Underflow{}, 2n, 1n, e1), Open.phase(2n, 0n, Some{Game.Link{8n, 0n}}, e2), Open.phase(8n, 0n, None{}, e3), Open.tile(B.Smelter{}, 4n, 0n, e4), Open.tile(B.Underflow{}, 8n, 1n, e5), Open.tile(B.Router{}, 3n, 1n, e6), Open.tile(B.Node{}, 3n, 0n, e7), Open.tile(B.Smelter{}, 0n, 0n, e8), Open.tile(B.Smelter{}, 6n, 0n, e9)]}, [P.Inlet{3n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 1n, Game.North{}}], [Game.Link{3n, 0n}]}

def f1k5a_start(+c1: B.Cell, +c5: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, c1, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f1k5a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k5a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k5a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k5a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k5a_plant(), f1k5a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f2k5a_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Smelter{}, 0n, 0n, e0), Open.tile(B.Underflow{}, 1n, 8n, e1), Open.phase(0n, 8n, Some{Game.Link{0n, 2n}}, e2), Open.phase(0n, 2n, None{}, e3), Open.tile(B.Smelter{}, 0n, 5n, e4), Open.tile(B.Underflow{}, 1n, 2n, e5), Open.tile(B.Router{}, 1n, 7n, e6), Open.tile(B.Node{}, 0n, 7n, e7), Open.tile(B.Smelter{}, 0n, 9n, e8), Open.tile(B.Smelter{}, 0n, 3n, e9)]}, [P.Inlet{1n, 7n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 8n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 2n, Game.East{}}], [Game.Link{0n, 7n}]}

def f2k5a_start(+c1: B.Cell, +c5: B.Cell) -> B.State:
  B.State{[B.Smelt{0n, 0n, 0n, 0, 0n}, c1, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Smelt{0n, 0n, 0n, 0, 0n}, c5, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Still{}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f2k5a_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k5a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5a_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k5a_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k5a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k5a_plant()), f2k5a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e5))))} : B.Live}:
  {==}

def f1k5a_flat() -> M.Yes(Turn.flat_plant(f1k5a_plant())):
  {==}

# ---- f1k5a_00: a leak after 277 ticks. e1 at 2, 1 starts with False{}, e5 at 8, 1 starts with False{} ----

def f1k5a_00_at0() -> B.State:
  f1k5a_start(Open.turned(False{}), Open.turned(False{}))

def f1k5a_00_at45() -> B.State:
  B.State{[B.Smelt{1n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 0n, 1n, 1n, 0n}, B.Still{}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 365125920, M.Coal{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [135n, 15n], 5n, True{}, False{}}

def f1k5a_00_at90() -> B.State:
  B.State{[B.Smelt{5n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 5n, 2n, 2n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 8n, 9n, 10n, 11n, 15n], [150n, 30n], 10n, True{}, False{}}

def f1k5a_00_at135() -> B.State:
  B.State{[B.Smelt{9n, 5n, 0n, 32, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{9n, 2n, 0n, 23, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 8n, 9n, 10n, 11n, 15n], [285n, 45n], 15n, True{}, False{}}

def f1k5a_00_at180() -> B.State:
  B.State{[B.Smelt{9n, 10n, 0n, 37, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 1n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{2n, 6n, 0n, 34, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 9n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [251n, 0n], 0n, True{}, False{}}

def f1k5a_00_at225() -> B.State:
  B.State{[B.Smelt{9n, 8n, 0n, 2, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 1n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Flips{False{}, False{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 0n, 1n, 1n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{4n, 10n, 0n, 39, 3n}, B.Belt{M.Two{M.Coal{}, 365125920, M.Coal{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [300n, 15n], 5n, True{}, False{}}

def f1k5a_00_at270() -> B.State:
  B.State{[B.Smelt{10n, 10n, 1n, 7, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 5n, 1n, 1n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{6n, 8n, 1n, 4, 3n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 413390688, M.Sand{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [273n, 30n], 10n, True{}, False{}}

def f1k5a_00_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 7n, B.Live{f1k5a_plant(), f1k5a_00_at270()}))):
  {==}

def f1k5a_00_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k5a_plant(), f1k5a_00_at225()}) == B.Live{f1k5a_plant(), f1k5a_00_at270()} : B.Live}:
  {==}

def f1k5a_00_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 7n), B.Live{f1k5a_plant(), f1k5a_00_at225()}))):
  Open.onward(45n, 7n, B.Live{f1k5a_plant(), f1k5a_00_at225()}, B.Live{f1k5a_plant(), f1k5a_00_at270()}, f1k5a_00_stage225(), f1k5a_00_from270())

def f1k5a_00_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k5a_plant(), f1k5a_00_at180()}) == B.Live{f1k5a_plant(), f1k5a_00_at225()} : B.Live}:
  {==}

def f1k5a_00_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 7n)), B.Live{f1k5a_plant(), f1k5a_00_at180()}))):
  Open.onward(45n, Nat.add(45n, 7n), B.Live{f1k5a_plant(), f1k5a_00_at180()}, B.Live{f1k5a_plant(), f1k5a_00_at225()}, f1k5a_00_stage180(), f1k5a_00_from225())

def f1k5a_00_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k5a_plant(), f1k5a_00_at135()}) == B.Live{f1k5a_plant(), f1k5a_00_at180()} : B.Live}:
  {==}

def f1k5a_00_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n))), B.Live{f1k5a_plant(), f1k5a_00_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 7n)), B.Live{f1k5a_plant(), f1k5a_00_at135()}, B.Live{f1k5a_plant(), f1k5a_00_at180()}, f1k5a_00_stage135(), f1k5a_00_from180())

def f1k5a_00_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k5a_plant(), f1k5a_00_at90()}) == B.Live{f1k5a_plant(), f1k5a_00_at135()} : B.Live}:
  {==}

def f1k5a_00_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))), B.Live{f1k5a_plant(), f1k5a_00_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n))), B.Live{f1k5a_plant(), f1k5a_00_at90()}, B.Live{f1k5a_plant(), f1k5a_00_at135()}, f1k5a_00_stage90(), f1k5a_00_from135())

def f1k5a_00_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k5a_plant(), f1k5a_00_at45()}) == B.Live{f1k5a_plant(), f1k5a_00_at90()} : B.Live}:
  {==}

def f1k5a_00_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n))))), B.Live{f1k5a_plant(), f1k5a_00_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))), B.Live{f1k5a_plant(), f1k5a_00_at45()}, B.Live{f1k5a_plant(), f1k5a_00_at90()}, f1k5a_00_stage45(), f1k5a_00_from90())

def f1k5a_00_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k5a_plant(), f1k5a_00_at0()}) == B.Live{f1k5a_plant(), f1k5a_00_at45()} : B.Live}:
  {==}

def f1k5a_00_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), B.Live{f1k5a_plant(), f1k5a_00_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n))))), B.Live{f1k5a_plant(), f1k5a_00_at0()}, B.Live{f1k5a_plant(), f1k5a_00_at45()}, f1k5a_00_stage0(), f1k5a_00_from45())

def f1k5a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == False{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k5a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k5a_plant(), f1k5a_00_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f1k5a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k5a_plant(), f1k5a_start(_, Open.turned(False{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), False{}, h5) : {Blank.e_Live(Canon.fresh(f1k5a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k5a_plant(), f1k5a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f1k5a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k5a_00_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), Canon.fresh(f1k5a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k5a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h5):
  Sure.open_sure(f1k5a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), B.Live{f1k5a_plant(), f1k5a_00_at0()}, f1k5a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k5a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h5), f1k5a_00_from0())

def f2k5a_00_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == False{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k5a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k5a_plant(), f1k5a_00_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f2k5a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k5a_plant()), f2k5a_start(_, OpenT.turned(False{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), False{}, h5) : {BlankN.e_Live(Canon.fresh(f2k5a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k5a_plant()), f2k5a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f2k5a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k5a_00_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), Canon.fresh(f2k5a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k5a_00_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h5):
  Sure.turned_sure(f2k5a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), B.Live{f1k5a_plant(), f1k5a_00_at0()}, f2k5a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k5a_flat(), f2k5a_00_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h5), f1k5a_00_from0())

# ==== f1k5b: F1 K5 4 B End-GateUnder-Inert-Hub-Link-GateUnder ====

def f1k5b_on(+o: +List<Bool>) -> +List<Bool>:
  [B.bool_at(o, 0n), B.bool_at(o, 1n), True{}, True{}, True{}, B.bool_at(o, 5n), True{}, True{}, True{}, B.bool_at(o, 9n), B.bool_at(o, 10n), B.bool_at(o, 11n), B.bool_at(o, 12n), B.bool_at(o, 13n), B.bool_at(o, 14n), B.bool_at(o, 15n)]

def f1k5b_plant() -> B.Plant:
  B.Plant{[B.Fixed{}, B.Gate{B.Under{}, None{}, B.Four{Some{4n}, Some{12n}, Some{6n}, Some{8n}}}, B.Oven{True{}, 1, 40, [B.Way{7n, Game.East{}}, B.Way{9n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{0n, Game.West{}}, B.Way{5n, Game.West{}}, B.Way{6n, Game.East{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.West{}}, B.Way{8n, Game.West{}}]}, B.Hub{[B.Way{0n, Game.South{}}, B.Way{3n, Game.East{}}, B.Way{9n, Game.West{}}, B.Way{10n, Game.North{}}]}, B.Oven{True{}, 1, 40, [B.Way{1n, Game.East{}}, B.Way{3n, Game.West{}}, B.Way{8n, Game.East{}}]}, B.Span{True{}, True{}, Some{B.Way{8n, Game.East{}}}, B.Sides{True{}, True{}, True{}, True{}}, [B.Way{0n, Game.East{}}, B.Way{2n, Game.West{}}, B.Way{9n, Game.North{}}]}, B.Span{True{}, True{}, None{}, B.Sides{True{}, True{}, False{}, True{}}, [B.Way{1n, Game.North{}}, B.Way{4n, Game.East{}}, B.Way{6n, Game.West{}}]}, B.Gate{B.Under{}, None{}, B.Four{Some{5n}, Some{11n}, Some{2n}, Some{7n}}}, B.Track{43003360, False{}, Game.South{}, Some{5n}, False{}}, B.Track{43003360, False{}, Game.South{}, Some{9n}, False{}}, B.Track{18790482, False{}, Game.North{}, Some{15n}, False{}}, B.Track{18790482, False{}, Game.South{}, Some{10n}, True{}}, B.Track{18790482, False{}, Game.South{}, Some{11n}, True{}}, B.Sink{}], [B.Feed{Some{10n}, Game.South{}, 13n, M.Coal{}, Rate.Rate{11n, 59n}}, B.Feed{Some{11n}, Game.South{}, 14n, M.Sand{}, Rate.Rate{11n, 59n}}]}

def f1k5b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Node{}, 3n, 0n, e0), Open.tile(B.Underflow{}, 8n, 1n, e1), Open.tile(B.Smelter{}, 0n, 0n, e2), Open.tile(B.Smelter{}, 4n, 0n, e3), Open.tile(B.Smelter{}, 9n, 0n, e4), Open.tile(B.Router{}, 3n, 1n, e5), Open.tile(B.Smelter{}, 6n, 0n, e6), Open.phase(2n, 0n, Some{Game.Link{8n, 0n}}, e7), Open.phase(8n, 0n, None{}, e8), Open.tile(B.Underflow{}, 2n, 1n, e9)]}, [P.Inlet{3n, 1n, Game.North{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{2n, 1n, Game.North{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{8n, 1n, Game.North{}}], [Game.Link{3n, 0n}]}

def f1k5b_start(+c1: B.Cell, +c9: B.Cell) -> B.State:
  B.State{[B.Still{}, c1, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c9, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f1k5b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(Blank.even_live(Canon.fresh(f1k5b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f1k5b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {Blank.e_Live(Canon.fresh(f1k5b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k5b_plant(), f1k5b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), Blank.e_Cell(B.flips_of(Open.rot(e9))))} : B.Live}:
  {==}

def f2k5b_print(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest) -> B.Design:
  B.Design{B.Layout{w, h, [Open.tile(B.Node{}, 0n, 7n, e0), Open.tile(B.Underflow{}, 1n, 2n, e1), Open.tile(B.Smelter{}, 0n, 9n, e2), Open.tile(B.Smelter{}, 0n, 5n, e3), Open.tile(B.Smelter{}, 0n, 0n, e4), Open.tile(B.Router{}, 1n, 7n, e5), Open.tile(B.Smelter{}, 0n, 3n, e6), Open.phase(0n, 8n, Some{Game.Link{0n, 2n}}, e7), Open.phase(0n, 2n, None{}, e8), Open.tile(B.Underflow{}, 1n, 8n, e9)]}, [P.Inlet{1n, 7n, Game.East{}, M.Coal{}, Rate.Rate{11n, 0n}}, P.Inlet{1n, 8n, Game.East{}, M.Sand{}, Rate.Rate{11n, 0n}}], [P.Outlet{1n, 2n, Game.East{}}], [Game.Link{0n, 7n}]}

def f2k5b_start(+c1: B.Cell, +c9: B.Cell) -> B.State:
  B.State{[B.Still{}, c1, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Held{None{}, 0n, False{}, 0n, 0n, 0n, 0n}, B.Smelt{0n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 0n, [], 0n, False{}}, c9, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Belt{M.Empty{}, 536870912, 0n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [0n, 0n], 0n, False{}, False{}}

def f2k5b_even(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> M.Yes(BlankN.even_live(Canon.fresh(f2k5b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5b_on(o), B.Luck{Nil{}, Nil{}}))):
  {==}

def f2k5b_blank(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>) -> {BlankN.e_Live(Canon.fresh(f2k5b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k5b_plant()), f2k5b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), BlankN.e_Cell(B.flips_of(Open.rot(e9))))} : B.Live}:
  {==}

def f1k5b_flat() -> M.Yes(Turn.flat_plant(f1k5b_plant())):
  {==}

# ---- f1k5b_01: a leak after 287 ticks. e1 at 8, 1 starts with False{}, e9 at 2, 1 starts with True{} ----

def f1k5b_01_at0() -> B.State:
  f1k5b_start(Open.turned(False{}), Open.turned(True{}))

def f1k5b_01_at45() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 9n, False{}, 0n, 0n, 2n, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f1k5b_01_at90() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 2n, 2n, 0n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f1k5b_01_at135() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 2n, 0n, 23, 0n}, B.Smelt{7n, 7n, 0n, 34, 0n}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 0n}, B.Smelt{1n, 1n, 0n, 0, 1n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [225n, 45n], 15n, True{}, False{}}

def f1k5b_01_at180() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, False{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Smelt{9n, 10n, 0n, 39, 1n}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 2n, 3n, 0n}, B.Smelt{2n, 4n, 0n, 35, 1n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 7n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [262n, 0n], 0n, True{}, False{}}

def f1k5b_01_at225() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Smelt{9n, 9n, 0n, 4, 1n}, B.Held{Some{M.Coal{}}, 10n, False{}, 1n, 2n, 3n, 0n}, B.Smelt{4n, 5n, 1n, 0, 1n}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.One{M.Silicon{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [300n, 15n], 5n, True{}, False{}}

def f1k5b_01_at270() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, False{}, False{}, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Smelt{10n, 8n, 1n, 9, 1n}, B.Held{Some{M.Coal{}}, 10n, False{}, 6n, 2n, 3n, 0n}, B.Smelt{6n, 9n, 1n, 5, 1n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Sand{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [284n, 30n], 10n, True{}, False{}}

def f1k5b_01_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 17n, B.Live{f1k5b_plant(), f1k5b_01_at270()}))):
  {==}

def f1k5b_01_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k5b_plant(), f1k5b_01_at225()}) == B.Live{f1k5b_plant(), f1k5b_01_at270()} : B.Live}:
  {==}

def f1k5b_01_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 17n), B.Live{f1k5b_plant(), f1k5b_01_at225()}))):
  Open.onward(45n, 17n, B.Live{f1k5b_plant(), f1k5b_01_at225()}, B.Live{f1k5b_plant(), f1k5b_01_at270()}, f1k5b_01_stage225(), f1k5b_01_from270())

def f1k5b_01_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k5b_plant(), f1k5b_01_at180()}) == B.Live{f1k5b_plant(), f1k5b_01_at225()} : B.Live}:
  {==}

def f1k5b_01_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 17n)), B.Live{f1k5b_plant(), f1k5b_01_at180()}))):
  Open.onward(45n, Nat.add(45n, 17n), B.Live{f1k5b_plant(), f1k5b_01_at180()}, B.Live{f1k5b_plant(), f1k5b_01_at225()}, f1k5b_01_stage180(), f1k5b_01_from225())

def f1k5b_01_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k5b_plant(), f1k5b_01_at135()}) == B.Live{f1k5b_plant(), f1k5b_01_at180()} : B.Live}:
  {==}

def f1k5b_01_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))), B.Live{f1k5b_plant(), f1k5b_01_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 17n)), B.Live{f1k5b_plant(), f1k5b_01_at135()}, B.Live{f1k5b_plant(), f1k5b_01_at180()}, f1k5b_01_stage135(), f1k5b_01_from180())

def f1k5b_01_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k5b_plant(), f1k5b_01_at90()}) == B.Live{f1k5b_plant(), f1k5b_01_at135()} : B.Live}:
  {==}

def f1k5b_01_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))), B.Live{f1k5b_plant(), f1k5b_01_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))), B.Live{f1k5b_plant(), f1k5b_01_at90()}, B.Live{f1k5b_plant(), f1k5b_01_at135()}, f1k5b_01_stage90(), f1k5b_01_from135())

def f1k5b_01_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k5b_plant(), f1k5b_01_at45()}) == B.Live{f1k5b_plant(), f1k5b_01_at90()} : B.Live}:
  {==}

def f1k5b_01_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))))), B.Live{f1k5b_plant(), f1k5b_01_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))), B.Live{f1k5b_plant(), f1k5b_01_at45()}, B.Live{f1k5b_plant(), f1k5b_01_at90()}, f1k5b_01_stage45(), f1k5b_01_from90())

def f1k5b_01_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k5b_plant(), f1k5b_01_at0()}) == B.Live{f1k5b_plant(), f1k5b_01_at45()} : B.Live}:
  {==}

def f1k5b_01_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k5b_plant(), f1k5b_01_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))))), B.Live{f1k5b_plant(), f1k5b_01_at0()}, B.Live{f1k5b_plant(), f1k5b_01_at45()}, f1k5b_01_stage0(), f1k5b_01_from45())

def f1k5b_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h9: {Open.half(Open.rot(e9)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k5b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k5b_plant(), f1k5b_01_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f1k5b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k5b_plant(), f1k5b_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e9), True{}, h9) : {Blank.e_Live(Canon.fresh(f1k5b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k5b_plant(), f1k5b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f1k5b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k5b_01_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  for +h9: {Open.half(Open.rot(e9)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), Canon.fresh(f1k5b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5b_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k5b_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h9):
  Sure.open_sure(f1k5b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k5b_plant(), f1k5b_01_at0()}, f1k5b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k5b_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h9), f1k5b_01_from0())

def f2k5b_01_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h9: {OpenT.half(Open.rot(e9)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k5b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k5b_plant(), f1k5b_01_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f2k5b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k5b_plant()), f2k5b_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e9), True{}, h9) : {BlankN.e_Live(Canon.fresh(f2k5b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k5b_plant()), f2k5b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f2k5b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k5b_01_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  for +h9: {OpenT.half(Open.rot(e9)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), Canon.fresh(f2k5b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5b_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k5b_01_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h9):
  Sure.turned_sure(f2k5b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k5b_plant(), f1k5b_01_at0()}, f2k5b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k5b_flat(), f2k5b_01_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h9), f1k5b_01_from0())

# ---- f1k5a_10: a leak after 277 ticks. e1 at 2, 1 starts with False{}, e5 at 8, 1 starts with True{} ----

def f1k5a_10_at0() -> B.State:
  f1k5a_start(Open.turned(False{}), Open.turned(True{}))

def f1k5a_10_at45() -> B.State:
  B.State{[B.Smelt{1n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Stock{0n, 1n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 0n, 1n, 1n, 0n}, B.Still{}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{0n, 1n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 365125920, M.Coal{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n, 15n], [135n, 15n], 5n, True{}, False{}}

def f1k5a_10_at90() -> B.State:
  B.State{[B.Smelt{5n, 0n, 0n, 0, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{5n, 1n, 0n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 5n, 2n, 2n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 2n, 0n, 0, 0n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 301023520, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 8n, 9n, 10n, 11n, 15n], [150n, 30n], 10n, True{}, False{}}

def f1k5a_10_at135() -> B.State:
  B.State{[B.Smelt{9n, 5n, 0n, 32, 0n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{9n, 2n, 0n, 23, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 8n, 9n, 10n, 11n, 15n], [285n, 45n], 15n, True{}, False{}}

def f1k5a_10_at180() -> B.State:
  B.State{[B.Smelt{9n, 10n, 0n, 37, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 3n, 1n, 1n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{2n, 6n, 0n, 34, 0n}, B.Belt{M.Three{M.Coal{}, 494136000, M.Coal{}, 279387648, M.Coal{}, 43003360}, 43003360, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 9n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [251n, 0n], 0n, True{}, False{}}

def f1k5a_10_at225() -> B.State:
  B.State{[B.Smelt{9n, 8n, 0n, 2, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 1n, 0n, M.Coal{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Flips{False{}, True{}, False{}, True{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 0n, 1n, 1n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{4n, 10n, 0n, 39, 3n}, B.Belt{M.Two{M.Coal{}, 365125920, M.Coal{}, 150377552}, 150377552, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [300n, 15n], 5n, True{}, False{}}

def f1k5a_10_at270() -> B.State:
  B.State{[B.Smelt{10n, 10n, 1n, 7, 2n}, B.Flips{False{}, False{}, False{}, False{}}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Flips{False{}, True{}, False{}, False{}}, B.Held{Some{M.Coal{}}, 10n, False{}, 5n, 1n, 1n, 0n}, B.Still{}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{6n, 8n, 1n, 4, 3n}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Two{M.Sand{}, 413390688, M.Sand{}, 187904816}, 187904816, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [0n, 2n, 3n, 4n, 6n, 8n, 9n, 10n, 11n, 15n, 12n], [273n, 30n], 10n, True{}, False{}}

def f1k5a_10_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 7n, B.Live{f1k5a_plant(), f1k5a_10_at270()}))):
  {==}

def f1k5a_10_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k5a_plant(), f1k5a_10_at225()}) == B.Live{f1k5a_plant(), f1k5a_10_at270()} : B.Live}:
  {==}

def f1k5a_10_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 7n), B.Live{f1k5a_plant(), f1k5a_10_at225()}))):
  Open.onward(45n, 7n, B.Live{f1k5a_plant(), f1k5a_10_at225()}, B.Live{f1k5a_plant(), f1k5a_10_at270()}, f1k5a_10_stage225(), f1k5a_10_from270())

def f1k5a_10_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k5a_plant(), f1k5a_10_at180()}) == B.Live{f1k5a_plant(), f1k5a_10_at225()} : B.Live}:
  {==}

def f1k5a_10_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 7n)), B.Live{f1k5a_plant(), f1k5a_10_at180()}))):
  Open.onward(45n, Nat.add(45n, 7n), B.Live{f1k5a_plant(), f1k5a_10_at180()}, B.Live{f1k5a_plant(), f1k5a_10_at225()}, f1k5a_10_stage180(), f1k5a_10_from225())

def f1k5a_10_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k5a_plant(), f1k5a_10_at135()}) == B.Live{f1k5a_plant(), f1k5a_10_at180()} : B.Live}:
  {==}

def f1k5a_10_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n))), B.Live{f1k5a_plant(), f1k5a_10_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 7n)), B.Live{f1k5a_plant(), f1k5a_10_at135()}, B.Live{f1k5a_plant(), f1k5a_10_at180()}, f1k5a_10_stage135(), f1k5a_10_from180())

def f1k5a_10_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k5a_plant(), f1k5a_10_at90()}) == B.Live{f1k5a_plant(), f1k5a_10_at135()} : B.Live}:
  {==}

def f1k5a_10_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))), B.Live{f1k5a_plant(), f1k5a_10_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n))), B.Live{f1k5a_plant(), f1k5a_10_at90()}, B.Live{f1k5a_plant(), f1k5a_10_at135()}, f1k5a_10_stage90(), f1k5a_10_from135())

def f1k5a_10_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k5a_plant(), f1k5a_10_at45()}) == B.Live{f1k5a_plant(), f1k5a_10_at90()} : B.Live}:
  {==}

def f1k5a_10_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n))))), B.Live{f1k5a_plant(), f1k5a_10_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))), B.Live{f1k5a_plant(), f1k5a_10_at45()}, B.Live{f1k5a_plant(), f1k5a_10_at90()}, f1k5a_10_stage45(), f1k5a_10_from90())

def f1k5a_10_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k5a_plant(), f1k5a_10_at0()}) == B.Live{f1k5a_plant(), f1k5a_10_at45()} : B.Live}:
  {==}

def f1k5a_10_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), B.Live{f1k5a_plant(), f1k5a_10_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n))))), B.Live{f1k5a_plant(), f1k5a_10_at0()}, B.Live{f1k5a_plant(), f1k5a_10_at45()}, f1k5a_10_stage0(), f1k5a_10_from45())

def f1k5a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == False{} : Bool}, +h5: {Open.half(Open.rot(e5)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k5a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k5a_plant(), f1k5a_10_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), False{}, h1) : {Blank.e_Live(Canon.fresh(f1k5a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k5a_plant(), f1k5a_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e5), True{}, h5) : {Blank.e_Live(Canon.fresh(f1k5a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k5a_plant(), f1k5a_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f1k5a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k5a_10_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  for +h5: {Open.half(Open.rot(e5)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), Canon.fresh(f1k5a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5a_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k5a_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h5):
  Sure.open_sure(f1k5a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), B.Live{f1k5a_plant(), f1k5a_10_at0()}, f1k5a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k5a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h5), f1k5a_10_from0())

def f2k5a_10_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == False{} : Bool}, +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k5a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5a_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k5a_plant(), f1k5a_10_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), False{}, h1) : {BlankN.e_Live(Canon.fresh(f2k5a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k5a_plant()), f2k5a_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e5), True{}, h5) : {BlankN.e_Live(Canon.fresh(f2k5a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5a_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k5a_plant()), f2k5a_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f2k5a_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k5a_10_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  for +h5: {OpenT.half(Open.rot(e5)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), Canon.fresh(f2k5a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5a_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k5a_10_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h5):
  Sure.turned_sure(f2k5a_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5a_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 7n)))))), B.Live{f1k5a_plant(), f1k5a_10_at0()}, f2k5a_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k5a_flat(), f2k5a_10_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h5), f1k5a_10_from0())

# ---- f1k5b_11: a leak after 287 ticks. e1 at 8, 1 starts with True{}, e9 at 2, 1 starts with True{} ----

def f1k5b_11_at0() -> B.State:
  f1k5b_start(Open.turned(True{}), Open.turned(True{}))

def f1k5b_11_at45() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{0n, 5n, 0n, 0, 0n}, B.Smelt{3n, 0n, 0n, 0, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Held{Some{M.Sand{}}, 9n, False{}, 0n, 0n, 2n, 0n}, B.Smelt{1n, 0n, 0n, 0, 0n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 2n, [], 0n, False{}}, B.Flips{False{}, True{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 451132640, M.Coal{}, 236384272}, 236384272, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Belt{M.Empty{}, 536870912, 45n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 12n, 13n, 14n, 15n], [75n, 15n], 5n, True{}, False{}}

def f1k5b_11_at90() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{6n, 1n, 0n, 0, 0n}, B.Smelt{4n, 1n, 0n, 0, 0n}, B.Held{Some{M.Coal{}}, 10n, False{}, 7n, 2n, 2n, 0n}, B.Smelt{1n, 1n, 0n, 0, 0n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 15n], [90n, 30n], 10n, True{}, False{}}

def f1k5b_11_at135() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 2n, 0n, 23, 0n}, B.Smelt{7n, 7n, 0n, 34, 0n}, B.Held{None{}, 0n, False{}, 0n, 2n, 2n, 0n}, B.Smelt{1n, 1n, 0n, 0, 1n}, B.Stock{0n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 430033600, M.Sand{}, 215016800}, 215016800, 0n}, B.Belt{M.One{M.Silicon{}, 56371448}, 56371448, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [225n, 45n], 15n, True{}, False{}}

def f1k5b_11_at180() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, True{}, False{}, False{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Smelt{9n, 10n, 0n, 39, 1n}, B.Held{Some{M.Coal{}}, 10n, False{}, 4n, 2n, 3n, 0n}, B.Smelt{2n, 4n, 0n, 35, 1n}, B.Stock{0n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 86006720}, 86006720, 0n}, B.Belt{M.Three{M.Sand{}, 473036960, M.Sand{}, 258020160, M.Sand{}, 43003360}, 43003360, 0n}, B.Belt{M.Empty{}, 536870912, 7n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [262n, 0n], 0n, True{}, False{}}

def f1k5b_11_at225() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Smelt{9n, 9n, 0n, 4, 1n}, B.Held{Some{M.Coal{}}, 10n, False{}, 1n, 2n, 3n, 0n}, B.Smelt{4n, 5n, 1n, 0, 1n}, B.Stock{1n, 0n, 0n, M.Silicon{}, 0n, [], 0n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Two{M.Coal{}, 408129280, M.Coal{}, 193380912}, 193380912, 0n}, B.Belt{M.Two{M.Sand{}, 301023520, M.Sand{}, 86006720}, 86006720, 0n}, B.Belt{M.One{M.Silicon{}, 93952408}, 93952408, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [300n, 15n], 5n, True{}, False{}}

def f1k5b_11_at270() -> B.State:
  B.State{[B.Still{}, B.Flips{False{}, True{}, False{}, True{}}, B.Smelt{0n, 10n, 0n, 0, 0n}, B.Smelt{10n, 0n, 1n, 0, 0n}, B.Smelt{10n, 8n, 1n, 9, 1n}, B.Held{Some{M.Coal{}}, 10n, False{}, 6n, 2n, 3n, 0n}, B.Smelt{6n, 9n, 1n, 5, 1n}, B.Stock{1n, 0n, 0n, M.Coal{}, 0n, [], 1n, True{}}, B.Stock{0n, 0n, 0n, M.Sand{}, 1n, [], 0n, False{}}, B.Flips{False{}, False{}, False{}, False{}}, B.Belt{M.Three{M.Coal{}, 536870912, M.Coal{}, 322122560, M.Coal{}, 107374192}, 107374192, 0n}, B.Belt{M.Two{M.Sand{}, 387030240, M.Sand{}, 129010080}, 129010080, 0n}, B.Belt{M.One{M.Sand{}, 225485776}, 225485776, 0n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Belt{M.Empty{}, 536870912, 60n}, B.Still{}], [2n, 3n, 4n, 5n, 6n, 7n, 8n, 10n, 11n, 15n, 12n], [284n, 30n], 10n, True{}, False{}}

def f1k5b_11_from270() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, 17n, B.Live{f1k5b_plant(), f1k5b_11_at270()}))):
  {==}

def f1k5b_11_stage225() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k5b_plant(), f1k5b_11_at225()}) == B.Live{f1k5b_plant(), f1k5b_11_at270()} : B.Live}:
  {==}

def f1k5b_11_from225() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, 17n), B.Live{f1k5b_plant(), f1k5b_11_at225()}))):
  Open.onward(45n, 17n, B.Live{f1k5b_plant(), f1k5b_11_at225()}, B.Live{f1k5b_plant(), f1k5b_11_at270()}, f1k5b_11_stage225(), f1k5b_11_from270())

def f1k5b_11_stage180() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k5b_plant(), f1k5b_11_at180()}) == B.Live{f1k5b_plant(), f1k5b_11_at225()} : B.Live}:
  {==}

def f1k5b_11_from180() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, 17n)), B.Live{f1k5b_plant(), f1k5b_11_at180()}))):
  Open.onward(45n, Nat.add(45n, 17n), B.Live{f1k5b_plant(), f1k5b_11_at180()}, B.Live{f1k5b_plant(), f1k5b_11_at225()}, f1k5b_11_stage180(), f1k5b_11_from225())

def f1k5b_11_stage135() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k5b_plant(), f1k5b_11_at135()}) == B.Live{f1k5b_plant(), f1k5b_11_at180()} : B.Live}:
  {==}

def f1k5b_11_from135() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))), B.Live{f1k5b_plant(), f1k5b_11_at135()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, 17n)), B.Live{f1k5b_plant(), f1k5b_11_at135()}, B.Live{f1k5b_plant(), f1k5b_11_at180()}, f1k5b_11_stage135(), f1k5b_11_from180())

def f1k5b_11_stage90() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k5b_plant(), f1k5b_11_at90()}) == B.Live{f1k5b_plant(), f1k5b_11_at135()} : B.Live}:
  {==}

def f1k5b_11_from90() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))), B.Live{f1k5b_plant(), f1k5b_11_at90()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))), B.Live{f1k5b_plant(), f1k5b_11_at90()}, B.Live{f1k5b_plant(), f1k5b_11_at135()}, f1k5b_11_stage90(), f1k5b_11_from135())

def f1k5b_11_stage45() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k5b_plant(), f1k5b_11_at45()}) == B.Live{f1k5b_plant(), f1k5b_11_at90()} : B.Live}:
  {==}

def f1k5b_11_from45() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))))), B.Live{f1k5b_plant(), f1k5b_11_at45()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))), B.Live{f1k5b_plant(), f1k5b_11_at45()}, B.Live{f1k5b_plant(), f1k5b_11_at90()}, f1k5b_11_stage45(), f1k5b_11_from90())

def f1k5b_11_stage0() -> {C.run(~B.Live, ~Quick.step, 45n, B.Live{f1k5b_plant(), f1k5b_11_at0()}) == B.Live{f1k5b_plant(), f1k5b_11_at45()} : B.Live}:
  {==}

def f1k5b_11_from0() -> M.Yes(Canon.faulted(C.run(~B.Live, ~Quick.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k5b_plant(), f1k5b_11_at0()}))):
  Open.onward(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n))))), B.Live{f1k5b_plant(), f1k5b_11_at0()}, B.Live{f1k5b_plant(), f1k5b_11_at45()}, f1k5b_11_stage0(), f1k5b_11_from45())

def f1k5b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {Open.half(Open.rot(e1)) == True{} : Bool}, +h9: {Open.half(Open.rot(e9)) == True{} : Bool}) -> {Blank.e_Live(Canon.fresh(f1k5b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k5b_plant(), f1k5b_11_at0()} : B.Live}:
  %Open.turn_is(Open.rot(e1), True{}, h1) : {Blank.e_Live(Canon.fresh(f1k5b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k5b_plant(), f1k5b_start(_, Open.turned(True{}))} : B.Live}
  %Open.turn_is(Open.rot(e9), True{}, h9) : {Blank.e_Live(Canon.fresh(f1k5b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{f1k5b_plant(), f1k5b_start(Blank.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f1k5b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f1k5b_11_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  for +h9: {Open.half(Open.rot(e9)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), Canon.fresh(f1k5b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5b_on(o), B.Luck{Nil{}, Nil{}}))))

def f1k5b_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h9):
  Sure.open_sure(f1k5b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k5b_plant(), f1k5b_11_at0()}, f1k5b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k5b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h9), f1k5b_11_from0())

def f2k5b_11_begin(+w: Nat, +h: Nat, +e0: Open.Rest, +e1: Open.Rest, +e2: Open.Rest, +e3: Open.Rest, +e4: Open.Rest, +e5: Open.Rest, +e6: Open.Rest, +e7: Open.Rest, +e8: Open.Rest, +e9: Open.Rest, +o: +List<Bool>, +h1: {OpenT.half(Open.rot(e1)) == True{} : Bool}, +h9: {OpenT.half(Open.rot(e9)) == True{} : Bool}) -> {BlankN.e_Live(Canon.fresh(f2k5b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5b_on(o), B.Luck{Nil{}, Nil{}})) == Turn.e_Live(B.Live{f1k5b_plant(), f1k5b_11_at0()}) : B.Live}:
  %OpenT.turn_is(Open.rot(e1), True{}, h1) : {BlankN.e_Live(Canon.fresh(f2k5b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k5b_plant()), f2k5b_start(_, OpenT.turned(True{}))} : B.Live}
  %OpenT.turn_is(Open.rot(e9), True{}, h9) : {BlankN.e_Live(Canon.fresh(f2k5b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5b_on(o), B.Luck{Nil{}, Nil{}})) == B.Live{Turn.e_Plant(f1k5b_plant()), f2k5b_start(BlankN.e_Cell(B.flips_of(Open.rot(e1))), _)} : B.Live}
  f2k5b_blank(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o)

law f2k5b_11_sure:
  for +w: Nat
  for +h: Nat
  for +e0: Open.Rest
  for +e1: Open.Rest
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
  for +h9: {OpenT.half(Open.rot(e9)) == True{} : Bool}
  M.Yes(Canon.faulted(C.run(~B.Live, ~B.step, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), Canon.fresh(f2k5b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5b_on(o), B.Luck{Nil{}, Nil{}}))))

def f2k5b_11_sure(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h9):
  Sure.turned_sure(f2k5b_print(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9), f1k5b_on(o), B.Luck{Nil{}, Nil{}}, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, Nat.add(45n, 17n)))))), B.Live{f1k5b_plant(), f1k5b_11_at0()}, f2k5b_even(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o), f1k5b_flat(), f2k5b_11_begin(w, h, e0, e1, e2, e3, e4, e5, e6, e7, e8, e9, o, h1, h9), f1k5b_11_from0())
