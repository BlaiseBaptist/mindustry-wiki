#use F: Mill Band mill band flips still cells work parts near0 near1 near2 near3 cook_part way
#= Prs = +t: M.Timing, +sp: U32, +s2: U32, +c0: +List<Nat>, +c1: +List<Nat>, +c2: +List<Nat>, +c3: +List<Nat>
#= prs = t, sp, s2, c0, c1, c2, c3
#= Cel = +m0: Mill, +m1: Mill, +m2: Mill, +m3: Mill, +ks: Pa.Kept, +kn: Pa.Kept, +fs: B.Sides, +fg: B.Sides, +fi: B.Sides, +bi: Band, +bs: Band, +bn: Band, +nb: Nat
#= cel = m0, m1, m2, m3, ks, kn, fs, fg, fi, bi, bs, bn, nb
#= Lst = +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat
#= lst = done, todo, sold
#= Parts = parts($prs)
#= Cells = cells($cel)
