#use P: In Ride Few in_follow out St in_lead Made Gh belt2 gear_wide nap1 oven R3 O0 Riding R2 Out Good Dry len work O1 pred_step sides nap2 swap_few parts R1 Fine anywhere f0_of cells Leaving belt1 gear_speed ones_yes R0 Gear Pace Chill turned
#= Env = +t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat
#= env = t, tk, s, s2, o1, gp, v, k
#= Sup = +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat
#= sup = g, l, base, was, p0, had
#= Parts = parts(t, s, s2)
#= Rest1 = +u: Out, +low2: U32, +n2: Nat, +n3: Nat
#= Lists = +rest: +List<Nat>, +done: +List<Nat>, +m: Nat
#= ride1 = B.Lane{3n, Some{1n}, Game.South{}}
#= ride2 = B.Lane{4n, Some{6n}, Game.South{}}
#= Fields = +a: Nat, +p: U32, +turn: Nat, +r: Ride, +low1: U32, +n1: Nat, +u: Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat
#= Ghosts = +left: Nat, +w: Nat, +d: Nat, +e: Nat, +eo: Nat, +y: Nat, +f0: Nat, +f1: Nat, +f2: Nat
#= FieldsO = +a: Nat, +p: U32, +turn: Nat, +r: Ride, +low1: U32, +n1: Nat, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat
#= StO = St{a, p, turn, r, low1, n1, O0{}, low2, n2, n3, sold}
#= StX = St{a, p, turn, r, low1, n1, O1{x}, low2, n2, n3, sold}
#= NowX = G.Work{cells(a, p, turn, r, low1, n1, O1{x}, low2, n2, n3), done, rest, sold, False{}, False{}}
#= Xp = St{+a, +p, +turn, +r, +low1, +n1, +u, +low2, +n2, +n3, +sold}
#= Yp = Gh{+left, +w, +d, +e, +eo, +y, +f0, +f1, +f2}
#= MadeG = Made(t, k, g, l, base, had, a, p, left, w, d, len(r), e, y, f0, f1, Nat.add(out(u), Nat.add(sold, was)))
#= PaceG = M.Both(Pace(t, f0, y, p0, p), Chill(B.warm_of(tk), f0, k, d))
#= MoreG = M.Both($MadeG, M.Both($PaceG, M.Both(M.Both(Riding(o1, v, r, e), Dry(r, f1, l)), Leaving(o1, v, u, eo, w, f0, f2))))
#= X = St{a, p, turn, r, low1, n1, u, low2, n2, n3, sold}
#= Y = Gh{left, w, d, e, eo, y, f0, f1, f2}
#= fields = a, p, turn, r, low1, n1, u, low2, n2, n3, sold
#= ghosts = left, w, d, e, eo, y, f0, f1, f2
#= W = G.Work{cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}
#= Hyp = Good(t, tk, o1, v, k, g, l, base, was, p0, had, $X, $Y,
