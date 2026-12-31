#include pair.inc
import ./PressPair.bend as Q
import ./PressSide.bend as Sd
#use Q: parts cells oven belt load_of nap_of low_of more west east around next_turn lets_in sent_if
#= Env = $Plant, +o1: U32, +gp: U32, +v: Nat, +vf: Nat, +mid: U32, +k: Nat, +j: Nat
#= env = $plant, o1, gp, v, vf, mid, k, j
#= Sup = +g: Nat, +l: Nat, +base: Nat, +was: Nat
#= sup = g, l, base, was
#= Count0 = +left0: Nat, +wait0: Nat, +d0: Nat, +c0: Nat
#= count0 = left0, wait0, d0, c0
#= Count1 = +left1: Nat, +wait1: Nat, +d1: Nat, +c1: Nat
#= count1 = left1, wait1, d1, c1
#= Way = +e: Nat, +eo: Nat, +z: Nat, +tag: Nat
#= way = e, eo, z, tag
#= Turns = +f0: Nat, +f1: Nat, +f3: Nat, +f4: Nat, +h5: Nat, +f6: Nat
#= turns = f0, f1, f3, f4, h5, f6
#= Ghosts = $Count0, $Count1, $Way, $Turns
#= ghosts = $count0, $count1, $way, $turns
#= Naps = [0n, 0n, 60n, nap_of(u, n3), nap_of(r, n4), n5, 0n]
#= Fs = [f0, f1, 0n, f3, f4, h5, f6]
