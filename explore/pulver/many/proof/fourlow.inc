#= Low = +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +a3: Nat, +p3: U32, +t3: Nat, +ks: Pa.Kept, +kn: Pa.Kept, +e4: Bool, +n4: Bool, +w4: Bool, +s4: Bool, +e6: Bool, +n6: Bool, +w6: Bool, +s6: Bool, +e7: Bool, +n7: Bool, +w7: Bool, +s7: Bool, +b8: Li.Pos, +l8: U32, +z8: Nat, +b9: Li.Pos, +l9: U32, +z9: Nat, +b10: Li.Pos, +l10: U32, +z10: Nat, +nb: Nat, +tk: B.Tick
#= low = a0, p0, t0, a1, p1, t1, a2, p2, t2, a3, p3, t3, ks, kn, e4, n4, w4, s4, e6, n6, w6, s6, e7, n7, w7, s7, b8, l8, z8, b9, l9, z9, b10, l10, z10, nb, tk
#= Ms = Mill{a0, p0, t0}, Mill{a1, p1, t1}, Mill{a2, p2, t2}, Mill{a3, p3, t3}, ks, kn, $Fs, $Fg, $Fi, Band{b8, l8, z8}
#= Fs = B.Sides{e4, n4, w4, s4}
#= Fg = B.Sides{e6, n6, w6, s6}
#= Fi = B.Sides{e7, n7, w7, s7}
#= Cs = cells($Ms, Band{b9, l9, z9}, Band{b10, l10, z10}, nb)
#= Wk = work($Ms, Band{b9, l9, z9}, Band{b10, l10, z10}, nb, $lst)
#= Near4 = B.Four{Some{1n}, Some{6n}, Some{0n}, Some{9n}}
#= Near6 = B.Four{Some{7n}, Some{8n}, Some{2n}, Some{4n}}
#= Near7 = B.Four{Some{3n}, Some{10n}, Some{6n}, Some{1n}}
