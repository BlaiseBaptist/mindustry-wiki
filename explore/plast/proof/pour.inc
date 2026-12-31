#include duo.inc
import ./PlastDuo.bend as W
import ./PlastSeat.bend as V
#use W: St Gh work Good Fine Few Fuel Core Inward Outward Belt6 Flat Chill Fast Slow
#= Day = +yes: Bool, +k: Nat, +g: Nat, +h: Nat, +x: Nat, +l: Nat, +a0: Nat, +a1: Nat, +la: Nat, +lb: Nat, +d: Nat, +i: Nat
#= day = yes, k, g, h, x, l, a0, a1, la, lb, d, i
#= Fixed = $PressA, $PressB, $Out, +n7: Nat, +f6: Nat, +h7: Nat, +f8: Nat
#= fixed = $pressA, $pressB, $out_, n7, f6, h7, f8
#= Line5 = +o1: U32, +v5: Nat
#= line5 = o1, v5
#= Vary = +some: Bool, +lv: Nat, $In, +todo: +List<Nat>, +f5: Nat, +e5: D.Due, +i2: Nat
#= vary = some, lv, $in_, todo, f5, e5, i2
#= FsT = [1n, 1n, 0n, 0n, 0n, f5, f6, h7, f8]
#= P0 = G.Work{cells($cell), Nil{}, todo, 0n, False{}, False{}}
#= Facts = +all: U.All($Naps, $FsT, todo, Nil{}), +row: R.Row(o1, v5, 5n, r, e5), +flat: Flat(o1, v5, r, low5, D.rear(e5)), +ph: $Ph
#= facts = all, row, flat, ph
#= Ph = Phase(some, $day, lv, P.len(r), D.rear(e5), i2)
