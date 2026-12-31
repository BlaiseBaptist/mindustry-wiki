#include duo.inc
import ./PlastDuo.bend as W
#use W: St Gh work Good Fine Few Fuel Core Inward Outward Belt6 Flat Chill Fast Slow
#= Mine = +a: Nat, +m: Nat, +p: U32, +tn: Nat
#= mine = a, m, p, tn
#= Else = +ae: Nat, +me: Nat, +pe: U32, +te: Nat
#= else_ = ae, me, pe, te
#= Rest5 = $In, $Out, +n7: Nat, +sold: Nat
#= rest5 = $in_, $out_, n7, sold
#= Supply = +g: Nat, +l: Nat, +base: Nat, +was: Nat, +ws: Nat, +q: U32, +qe: U32
#= supply = g, l, base, was, ws, q, qe
#= MadeM = Nat.add(P.len(u), Nat.add(Nat.add(m, me), Nat.add(sold, was)))
#= OldW = G.Work{duo(b, ao, mo, po, to, $else_, $in_, $out_, n7), done, rest, sold, False{}, False{}}
#= OldC = +ao: Nat, +mo: Nat, +po: U32, +to: Nat
#= oldc = ao, mo, po, to
#= NapsM = [0n, 0n, 60n, 60n, 60n, R.nap_of(r, n5), R.nap_of(u, n6), n7, 0n]
#= FsM = [sel(b, 0n, f1), sel(b, f1, 0n), 0n, 0n, 0n, f5, f6, h7, f8]
#= Low6 = U32.is_le(M.gap(), low6)
