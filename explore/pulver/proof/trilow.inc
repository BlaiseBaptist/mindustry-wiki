#= Low = +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +a2: Nat, +p2: U32, +t2: Nat, +ks: Pa.Kept, +e3: Bool, +n3: Bool, +w3: Bool, +s3: Bool, +lf: Lift, +bc: Band, +b7: Li.Pos, +l7: U32, +z7: Nat, +b8: Li.Pos, +l8: U32, +z8: Nat, +nb: Nat, +tk: B.Tick
#= low = a0, p0, t0, a1, p1, t1, a2, p2, t2, ks, e3, n3, w3, s3, lf, bc, b7, l7, z7, b8, l8, z8, nb, tk
#= M0 = Mill{a0, p0, t0}
#= M1 = Mill{a1, p1, t1}
#= M2 = Mill{a2, p2, t2}
#= Fs = B.Sides{e3, n3, w3, s3}
#= Ms = $M0, $M1, $M2, ks, $Fs, lf, bc, Band{b7, l7, z7}
#= Cs = cells($Ms, Band{b8, l8, z8}, nb)
#= Wk = work($Ms, Band{b8, l8, z8}, nb, $lst)
#= Near3 = B.Four{Some{1n}, Some{7n}, Some{0n}, Some{8n}}
