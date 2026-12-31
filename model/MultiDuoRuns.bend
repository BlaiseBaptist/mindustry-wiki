import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./MultiCruBelt.bend as Be
import ./MultiCruOne.bend as Cu
import ./MultiCruTick.bend as Ct
import ./MultiCruTurn.bend as Tn
import ./MultiDuoClock.bend as Dk
import ./MultiDuoFeed.bend as Fd
import ./MultiDuoFill.bend as Fi
import ./MultiDuoLoop.bend as Lc
import ./MultiDuoOne.bend as D
import ./MultiDuoOrder.bend as Or
import ./MultiDuoRounds.bend as Fe
import ./MultiDuoSteps.bend as Sc
import ./MultiDuoStockA.bend as St
import ./MultiDuoTurnA.bend as Ta1
import ./MultiDuoTurnB.bend as Tb1
import ./MultiLoop.bend as Lo
import ./MultiOne.bend as On
import ./MultiQuickUp.bend as Qu
import ./MultiDuoNext.bend as Nx
import ./MultiDuoTick.bend as Tc
import ./MultiRuns.bend as Ru
import ./MultiTick.bend as Tk
import ./PressClock.bend as Ck
import ./PyraCredit.bend as Cr
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Po
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Rate.bend as R
import ./Timing.bend as T

# The 6x4 for two crucibles over any arrivals that keep the guarantee: what it
# sells never falls behind by more than a constant, under both timings.
# Written by explore/multi/gen_duo_runs.py.
def bit0(h: S.Haul) -> Bool:
  S.head_bool(S.brings_of(h))

def bit1(h: S.Haul) -> Bool:
  S.head_bool(S.tail_bool(S.brings_of(h)))

def bit2(h: S.Haul) -> Bool:
  S.head_bool(S.tail_bool(S.tail_bool(S.brings_of(h))))

def bit_1(bs: +List<Bool>) -> {S.nth_bool(bs, 1n) == S.head_bool(S.tail_bool(bs)) : Bool}:
  match bs:
    case Nil{}:
      {==}
    case Con{a, Nil{}}:
      {==}
    case Con{a, Con{b, r}}:
      {==}

def bit_2(bs: +List<Bool>) -> {S.nth_bool(bs, 2n) == S.head_bool(S.tail_bool(S.tail_bool(bs))) : Bool}:
  match bs:
    case Nil{}:
      {==}
    case Con{a, Nil{}}:
      {==}
    case Con{a, Con{b, Nil{}}}:
      {==}
    case Con{a, Con{b, Con{c, r}}}:
      {==}

def plant(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +nm: Nat, +r0: R.Rate, +r1: R.Rate, +r2: R.Rate) -> G.Plant:
  G.Plant{D.parts(tm, late, na, nb), [G.Feed{Some{8n}, Game.South{}, 11n, 0n, r0}, G.Feed{Some{9n}, Game.North{}, 12n, 1n, r1}, G.Feed{Some{10n}, Game.North{}, 13n, 3n, r2}], nm}

# What an inlet's count says about the first tick and about the rest.
def split(e: G.After, h: S.Haul, +i: Nat, +c: Bool, +gn: Nat, +gp: Nat, +g: Nat, +mt: G.Plant, +m: G.Plant, +rest: +List<S.Haul>, +ec: {S.nth_bool(S.brings_of(h), i) == c : Bool},
  +y: M.Yes(S.settles(L.look(i, h, L.live_state(G.after(mt, e))) <> L.seen(rest, i, m, L.live_state(G.after(mt, e))), R.Rate{gn, gp}, g))) ->
    M.Both(T.Le(Tk.owes(Ct.lev(e, i), gn, gp, c, g), gp), M.Yes(S.settles(L.seen(rest, i, m, L.live_state(G.after(mt, e))), R.Rate{gn, gp}, Tk.owes(Ct.lev(e, i), gn, gp, c, g)))):
  match e h:
    case G.After{G.State{+cells, +order, +levels, +clock, +warm, +fault}, sold} S.Haul{+bs}:
      +q = {G.State{cells, order, levels, clock, warm, fault} : G.State}
      +o = {Tk.owes(S.nth_nat(levels, i), gn, gp, c, g) : Nat}
      +z = {(%ec : M.Yes(Nat.is_le(Tk.owes(S.nth_nat(levels, i), gn, gp, _, g), gp) && S.settles(L.seen(rest, i, m, q), R.Rate{gn, gp}, Tk.owes(S.nth_nat(levels, i), gn, gp, _, g))); y) : M.Yes(Nat.is_le(o, gp) && S.settles(L.seen(rest, i, m, q), R.Rate{gn, gp}, o))}
      (M.left(Nat.is_le(o, gp), S.settles(L.seen(rest, i, m, q), R.Rate{gn, gp}, o), z), M.right(Nat.is_le(o, gp), S.settles(L.seen(rest, i, m, q), R.Rate{gn, gp}, o), z))

def cold_of(late: Bool, warm: Bool, +clock: Nat, +lag: Nat, +top: Nat, +h: Tn.Cold(warm, lag, top)) -> Tn.Cold(Tn.power(late, B.tick_of(B.later(clock), warm)), lag, top):
  match late warm:
    case False{} warm:
      Unit{}
    case True{} True{}:
      Unit{}
    case True{} False{}:
      h

def sum(+N: Nat, +t: Nat, +V: Nat, +sold: Nat, +g: Nat, +Z: Nat, +lag: Nat, +lag2: Nat, +ov: Nat, +o2: Nat, +l2: Nat, +l1: Nat,
  +h: T.Le(Nat.add(Nat.add(lag, N), Nat.add(ov, l2)), Nat.add(lag2, Nat.add(l1, Nat.mul(Nat.add(sold, o2), V)))),
  +i: T.Le(Nat.add(Nat.add(lag2, Nat.mul(N, t)), Nat.mul(o2, V)), Nat.add(Nat.mul(V, g), Nat.add(l2, Z)))) ->
    T.Le(Nat.add(Nat.add(lag, Nat.mul(N, 1n+t)), ov), Nat.add(Nat.mul(V, Nat.add(sold, g)), Nat.add(l1, Z))):
  +e1 = {A.le_of_eq(Nat.mul(N, 1n+t), Nat.add(N, Nat.mul(N, t)), A.mul_succ(N, t)) : T.Le(Nat.mul(N, 1n+t), Nat.add(N, Nat.mul(N, t)))}
  +e2 = {A.le_of_eq(Nat.add(Nat.mul(V, sold), Nat.mul(V, g)), Nat.mul(V, Nat.add(sold, g)), Equal.sym(Nat, Nat.mul(V, Nat.add(sold, g)), Nat.add(Nat.mul(V, sold), Nat.mul(V, g)), A.mul_add(V, sold, g))) : T.Le(Nat.add(Nat.mul(V, sold), Nat.mul(V, g)), Nat.mul(V, Nat.add(sold, g)))}
  +e3 = {A.le_of_eq(Nat.mul(Nat.add(sold, o2), V), Nat.mul(V, Nat.add(sold, o2)), A.mul_comm(Nat.add(sold, o2), V)) : T.Le(Nat.mul(Nat.add(sold, o2), V), Nat.mul(V, Nat.add(sold, o2)))}
  +e4 = {A.le_of_eq(Nat.mul(V, Nat.add(sold, o2)), Nat.add(Nat.mul(V, sold), Nat.mul(V, o2)), A.mul_add(V, sold, o2)) : T.Le(Nat.mul(V, Nat.add(sold, o2)), Nat.add(Nat.mul(V, sold), Nat.mul(V, o2)))}
  +e5 = {A.le_of_eq(Nat.mul(V, o2), Nat.mul(o2, V), A.mul_comm(V, o2)) : T.Le(Nat.mul(V, o2), Nat.mul(o2, V))}
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.V{5n}}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{6n}}, T.V{7n}}, T.Plus{T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{5n}}, T.V{8n}}}, T.Claim{T.V{8n}, T.Plus{T.V{7n}, T.V{9n}}}, T.Claim{T.V{9n}, T.V{6n}}], [lag, Nat.mul(N, 1n+t), ov, Nat.mul(V, Nat.add(sold, g)), l1, Z, Nat.mul(o2, V), Nat.mul(V, sold), Nat.mul(V, Nat.add(sold, o2)), Nat.mul(V, o2)], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.V{4n}}, T.Plus{T.Plus{T.Plus{T.V{5n}, T.V{6n}}, T.V{7n}}, T.V{8n}}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.V{9n}}, T.V{10n}}}, T.Claim{T.Plus{T.V{4n}, T.V{10n}}, T.V{5n}}, T.Claim{T.V{9n}, T.V{8n}}], [lag, Nat.mul(N, 1n+t), ov, Nat.mul(o2, V), Nat.mul(V, sold), Nat.mul(V, Nat.add(sold, g)), l1, Z, Nat.mul(V, Nat.add(sold, o2)), Nat.mul(Nat.add(sold, o2), V), Nat.mul(V, g)], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.V{6n}}, T.V{7n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{8n}}, T.Plus{T.V{2n}, T.V{9n}}}, T.Plus{T.V{10n}, T.Plus{T.V{4n}, T.V{6n}}}}, T.Claim{T.Plus{T.Plus{T.V{10n}, T.V{11n}}, T.V{3n}}, T.Plus{T.V{7n}, T.Plus{T.V{9n}, T.V{5n}}}}, T.Claim{T.V{1n}, T.Plus{T.V{8n}, T.V{11n}}}], [lag, Nat.mul(N, 1n+t), ov, Nat.mul(o2, V), l1, Z, Nat.mul(Nat.add(sold, o2), V), Nat.mul(V, g), N, l2, lag2, Nat.mul(N, t)], (h, (i, (e1, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(lag, Nat.mul(N, 1n+t)), ov), Nat.mul(o2, V)), Nat.add(Nat.add(Nat.add(l1, Z), Nat.mul(Nat.add(sold, o2), V)), Nat.mul(V, g)))}, (e2, (e3, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(Nat.add(lag, Nat.mul(N, 1n+t)), ov), Nat.mul(o2, V)), Nat.mul(V, sold)), Nat.add(Nat.add(Nat.add(Nat.mul(V, Nat.add(sold, g)), l1), Z), Nat.mul(V, Nat.add(sold, o2))))}, (e4, (e5, Unit{}))), {==})

# At the end little is left inside: at most nine silicon in each store.
def few_ten(+k: Nat, +h: T.Le(Nat.mul(10n, k), 94n), o: {Nat.is_lt(9n, k) == True{} : Bool} | {Nat.is_le(k, 9n) == True{} : Bool}) -> T.Le(k, 9n):
  match o:
    case Inl{+l}:
      Empty.absurd(T.Le(k, 9n), M.clash(T.lin(T.Claim{T.K{6n}, T.K{0n}}, [T.Claim{T.K{90n}, T.Times{9n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.Times{10n, T.V{0n}}, T.K{94n}}], [k], ({T.lin(T.Claim{T.K{90n}, T.Times{9n, T.V{0n}}}, [T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [k], ({T.lin(T.Claim{T.K{70n}, T.Times{7n, T.V{0n}}}, [T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [k], ({T.lin(T.Claim{T.K{50n}, T.Times{5n, T.V{0n}}}, [T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [k], ({T.lin(T.Claim{T.K{30n}, T.Times{3n, T.V{0n}}}, [T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}, T.Claim{T.K{10n}, T.V{0n}}], [k], (A.succ_le_of_lt(9n, k, l), (A.succ_le_of_lt(9n, k, l), (A.succ_le_of_lt(9n, k, l), Unit{}))), {==}) : T.Le(30n, Nat.mul(3n, k))}, (A.succ_le_of_lt(9n, k, l), (A.succ_le_of_lt(9n, k, l), Unit{}))), {==}) : T.Le(50n, Nat.mul(5n, k))}, (A.succ_le_of_lt(9n, k, l), (A.succ_le_of_lt(9n, k, l), Unit{}))), {==}) : T.Le(70n, Nat.mul(7n, k))}, (A.succ_le_of_lt(9n, k, l), (A.succ_le_of_lt(9n, k, l), Unit{}))), {==}) : T.Le(90n, Nat.mul(9n, k))}, (A.succ_le_of_lt(9n, k, l), (h, Unit{}))), {==})))
    case Inr{l}:
      l

def few_in(+k: Nat, +d: Nat, +r: Nat, +h: Nat, +p: T.Le(Nat.add(Nat.mul(k, 10n), d), 4n+r), +m: T.Le(r, 80n), +t: T.Le(h, 3n)) -> T.Le(Nat.add(k, h), 12n):
  +l = {(%A.mul_comm(k, 10n) : T.Le(Nat.add(_, d), 4n+r); p) : T.Le(Nat.add(Nat.mul(10n, k), d), 4n+r)}
  +n = {few_ten(k, T.lin(T.Claim{T.Times{10n, T.V{0n}}, T.K{94n}}, [T.Claim{T.Plus{T.Times{10n, T.V{0n}}, T.V{1n}}, T.Plus{T.K{4n}, T.V{2n}}}, T.Claim{T.V{2n}, T.K{80n}}], [k, d, r], (l, (m, Unit{})), {==}), A.lt_or_ge(9n, k)) : T.Le(k, 9n)}
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{12n}}, [T.Claim{T.V{0n}, T.K{9n}}, T.Claim{T.V{1n}, T.K{3n}}], [k, h], (n, (t, Unit{})), {==})

def rest_of(+lag: Nat, +N: Nat, +x: Nat, +y: Nat, +V: Nat, +left: Nat, +top: Nat, +lt: T.Le(lag, top), +a: T.Le(x, 12n), +b: T.Le(y, 12n)) ->
    T.Le(Nat.add(Nat.add(lag, Nat.mul(N, 0n)), Nat.mul(Nat.add(x, y), V)), Nat.add(Nat.mul(V, 0n), Nat.add(left, Nat.add(top, Nat.mul(24n, V))))):
  +m = {A.mul_le_mul_r(Nat.add(x, y), 24n, V, T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.K{24n}}, [T.Claim{T.V{0n}, T.K{12n}}, T.Claim{T.V{1n}, T.K{12n}}], [x, y], (a, (b, Unit{})), {==})) : T.Le(Nat.mul(Nat.add(x, y), V), Nat.mul(24n, V))}
  %Equal.sym(Nat, Nat.mul(N, 0n), 0n, A.mul_zero(N)) : T.Le(Nat.add(Nat.add(lag, _), Nat.mul(Nat.add(x, y), V)), Nat.add(Nat.mul(V, 0n), Nat.add(left, Nat.add(top, Nat.mul(24n, V)))))
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Times{24n, T.V{5n}}}}}}, [T.Claim{T.V{0n}, T.V{4n}}, T.Claim{T.V{1n}, T.Times{24n, T.V{5n}}}], [lag, Nat.mul(Nat.add(x, y), V), Nat.mul(V, 0n), left, top, V], (lt, (m, Unit{})), {==})

def held_most(O: On.Bt) -> T.Le(Lo.held(O), 3n):
  match O:
    case On.Bt{Li.P0{}, low, n}:
      {==}
    case On.Bt{Li.P1{x}, low, n}:
      {==}
    case On.Bt{Li.P2{x, y}, low, n}:
      {==}
    case On.Bt{Li.P3{x, y, v}, low, n}:
      {==}

def end(u: Tc.Id, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +top: Nat, +ew0: Nat, +gn0: Nat, +gp0: Nat, +ew1: Nat, +gn1: Nat, +gp1: Nat, +ew2: Nat, +gn2: Nat, +gp2: Nat, +f: Nat, +g0: Nat, +g1: Nat, +g2: Nat, qu: Tc.Quiet(u, tm, late, na, nb, nm, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, top, ew0, gn0, gp0, ew1, gn1, gp1, ew2, gn2, gp2, f, g0, g1, g2)) -> T.Le(Nat.add(Nat.add(Tc.lag_of(u), Nat.mul(N, 0n)), Nat.mul(Tc.out_of(u), V)), Nat.add(Nat.mul(V, 0n), Nat.add(Tc.left_of(u, D), Nat.add(top, Nat.mul(24n, V))))):
  match u:
    case Tc.Id{+s0, +c0, +k0, +y0, +p0, +t0, +s1, +c1, +k1, +y1, +p1, +t1, +O, +Q, +S, +C, +Y, +z0, +z1, +z3, +rest, +lag, +ga, +ja, +ra, +gb, +jb, +rb, +l0, +l1, +l2}:
      (i0, q1) = qu
      (i1, q2) = q1
      (i2, q3) = q2
      (caps, q4) = q3
      (fr, q5) = q4
      (wds, q6) = q5
      (wa, wb) = wds
      (wa1, ga90) = wa
      (wa2, rla) = wa1
      (wb1, gb90) = wb
      (wb2, rlb) = wb1
      (or, q7) = q6
      (+lt, q8) = q7
      (pss, ee) = q8
      (+psa, psb) = pss
      rest_of(lag, N, Nat.add(k0, Lo.held(O)), Nat.add(k1, Lo.held(Q)), V, Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D)), top, lt,
        few_in(k0, St.due(ja, f), ra, Lo.held(O), psa, Dk.rest_most(tm, ra, p0, rla), held_most(O)), few_in(k1, St.due(jb, f), rb, Lo.held(Q), psb, Dk.rest_most(tm, rb, p1, rlb), held_most(Q)))

def step(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +top: Nat, +ew0: Nat, +gn0: Nat, +gp0: Nat, +ew1: Nat, +gn1: Nat, +gp1: Nat, +ew2: Nat, +gn2: Nat, +gp2: Nat, +r0: R.Rate, +r1: R.Rate, +r2: R.Rate, +g0: Nat, +g1: Nat, +g2: Nat, +h: S.Haul, +rest: +List<S.Haul>, +u: Tc.Id, +clock: Nat, +warm: Bool, nx: Tc.Next(tm, late, na, nb, nm, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, top, ew0, gn0, gp0, ew1, gn1, gp1, ew2, gn2, gp2, bit0(h), bit1(h), bit2(h), u, clock, warm, g0, g1, g2),
  k: @+u2: Tc.Id -> @+sold: Nat -> @+eq: {G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)) == G.After{Tc.state_of(u2, B.later(clock), True{}), sold} : G.After} -> @+q2: Tc.Quiet(u2, tm, late, na, nb, nm, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, top, ew0, gn0, gp0, ew1, gn1, gp1, ew2, gn2, gp2, Ct.till(B.later(B.later(clock))), Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 0n), gn0, gp0, bit0(h), g0), Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 1n), gn1, gp1, bit1(h), g1), Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 2n), gn2, gp2, bit2(h), g2)) -> T.Le(Nat.add(Nat.add(Tc.lag_of(u2), Nat.mul(N, S.ticks(rest))), Nat.mul(Tc.out_of(u2), V)), Nat.add(Nat.mul(V, L.gained(~G.report, rest, plant(tm, late, na, nb, nm, r0, r1, r2), Tc.state_of(u2, B.later(clock), True{}))), Nat.add(Tc.left_of(u2, D), Nat.add(top, Nat.mul(24n, V)))))) ->
    T.Le(Nat.add(Nat.add(Tc.lag_of(u), Nat.mul(N, S.ticks(Con{h, rest}))), Nat.mul(Tc.out_of(u), V)), Nat.add(Nat.mul(V, L.gained(~G.report, Con{h, rest}, plant(tm, late, na, nb, nm, r0, r1, r2), Tc.state_of(u, clock, warm))), Nat.add(Tc.left_of(u, D), Nat.add(top, Nat.mul(24n, V))))):
  (+u2, a1) = nx
  (+sold, a2) = a1
  (+eq, a3) = a2
  (+q2, bk) = a3
  %Equal.sym(G.After, G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), G.After{Tc.state_of(u2, B.later(clock), True{}), sold}, eq) :
    T.Le(Nat.add(Nat.add(Tc.lag_of(u), Nat.mul(N, S.ticks(Con{h, rest}))), Nat.mul(Tc.out_of(u), V)), Nat.add(Nat.mul(V, Nat.add(G.report_of(_), L.gained(~G.report, rest, plant(tm, late, na, nb, nm, r0, r1, r2), L.live_state(G.after(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), _))))), Nat.add(Tc.left_of(u, D), Nat.add(top, Nat.mul(24n, V)))))
  sum(N, S.ticks(rest), V, sold, L.gained(~G.report, rest, plant(tm, late, na, nb, nm, r0, r1, r2), Tc.state_of(u2, B.later(clock), True{})), Nat.add(top, Nat.mul(24n, V)), Tc.lag_of(u), Tc.lag_of(u2), Nat.mul(Tc.out_of(u), V), Tc.out_of(u2), Tc.left_of(u2, D), Tc.left_of(u, D), bk, k(u2, sold, eq, q2))

def moved(+e: G.After, +i: Nat, +u2: Tc.Id, +clock: Nat, +sold: Nat, +mt: G.Plant, +m: G.Plant, +rest: +List<S.Haul>, +gn: Nat, +gp: Nat, +g: Nat, +eq: {e == G.After{Tc.state_of(u2, clock, True{}), sold} : G.After}, +y: M.Yes(S.settles(L.seen(rest, i, m, L.live_state(G.after(mt, e))), R.Rate{gn, gp}, g))) ->
    M.Yes(S.settles(L.seen(rest, i, m, Tc.state_of(u2, clock, True{})), R.Rate{gn, gp}, g)):
  %eq : M.Yes(S.settles(L.seen(rest, i, m, L.live_state(G.after(mt, _))), R.Rate{gn, gp}, g))
  y

# What the print sells, whatever comes.
def sells(w: +List<S.Haul>, +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +top: Nat, +ew0: Nat, +gn0: Nat, +gp0: Nat, +ew1: Nat, +gn1: Nat, +gp1: Nat, +ew2: Nat, +gn2: Nat, +gp2: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: Fe.Rises(rs), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Qu.rises(ro, ro)), +al: Tc.All(N, D, V), +ps: Tc.Per(N, D, qs, Cs, top, 6n, 35n), +pc: Tc.Per(N, D, qc, Cc, top, 4n, 33n), +py: Tc.Per(N, D, qy, Cy, top, 1n, 30n), +fi0: Ct.Fits(N, qs, ew0, gn0, gp0), +fi1: Ct.Fits(N, qc, ew1, gn1, gp1), +fi2: Ct.Fits(N, qy, ew2, gn2, gp2), +r0: R.Rate, +r1: R.Rate, +r2: R.Rate, +g0: Nat, +g1: Nat, +g2: Nat, +u: Tc.Id, +clock: Nat, +warm: Bool, +cold: Tn.Cold(warm, Nat.add(Tc.lag_of(u), N), top), +y0: M.Yes(S.settles(L.seen(w, 0n, plant(tm, late, na, nb, nm, r0, r1, r2), Tc.state_of(u, clock, warm)), R.Rate{gn0, gp0}, g0)), +y1: M.Yes(S.settles(L.seen(w, 1n, plant(tm, late, na, nb, nm, r0, r1, r2), Tc.state_of(u, clock, warm)), R.Rate{gn1, gp1}, g1)), +y2: M.Yes(S.settles(L.seen(w, 2n, plant(tm, late, na, nb, nm, r0, r1, r2), Tc.state_of(u, clock, warm)), R.Rate{gn2, gp2}, g2)), qu: Tc.Quiet(u, tm, late, na, nb, nm, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, top, ew0, gn0, gp0, ew1, gn1, gp1, ew2, gn2, gp2, Ct.till(B.later(clock)), g0, g1, g2)) ->
    T.Le(Nat.add(Nat.add(Tc.lag_of(u), Nat.mul(N, S.ticks(w))), Nat.mul(Tc.out_of(u), V)), Nat.add(Nat.mul(V, L.gained(~G.report, w, plant(tm, late, na, nb, nm, r0, r1, r2), Tc.state_of(u, clock, warm))), Nat.add(Tc.left_of(u, D), Nat.add(top, Nat.mul(24n, V))))):
  match w:
    case Nil{}:
      end(u, tm, late, na, nb, nm, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, top, ew0, gn0, gp0, ew1, gn1, gp1, ew2, gn2, gp2, Ct.till(B.later(clock)), g0, g1, g2, qu)
    case Con{+h, +rest}:
      +t0 = {split(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), h, 0n, bit0(h), gn0, gp0, g0, Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), plant(tm, late, na, nb, nm, r0, r1, r2), rest, Ru.bit_is(S.brings_of(h)), y0) : M.Both(T.Le(Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 0n), gn0, gp0, bit0(h), g0), gp0), M.Yes(S.settles(L.seen(rest, 0n, plant(tm, late, na, nb, nm, r0, r1, r2), L.live_state(G.after(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm))))), R.Rate{gn0, gp0}, Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 0n), gn0, gp0, bit0(h), g0))))}
      +t1 = {split(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), h, 1n, bit1(h), gn1, gp1, g1, Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), plant(tm, late, na, nb, nm, r0, r1, r2), rest, bit_1(S.brings_of(h)), y1) : M.Both(T.Le(Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 1n), gn1, gp1, bit1(h), g1), gp1), M.Yes(S.settles(L.seen(rest, 1n, plant(tm, late, na, nb, nm, r0, r1, r2), L.live_state(G.after(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm))))), R.Rate{gn1, gp1}, Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 1n), gn1, gp1, bit1(h), g1))))}
      +t2 = {split(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), h, 2n, bit2(h), gn2, gp2, g2, Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), plant(tm, late, na, nb, nm, r0, r1, r2), rest, bit_2(S.brings_of(h)), y2) : M.Both(T.Le(Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 2n), gn2, gp2, bit2(h), g2), gp2), M.Yes(S.settles(L.seen(rest, 2n, plant(tm, late, na, nb, nm, r0, r1, r2), L.live_state(G.after(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm))))), R.Rate{gn2, gp2}, Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 2n), gn2, gp2, bit2(h), g2))))}
      step(tm, late, na, nb, nm, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, top, ew0, gn0, gp0, ew1, gn1, gp1, ew2, gn2, gp2, r0, r1, r2, g0, g1, g2, h, rest, u, clock, warm,
        Nx.next(u, tm, late, na, nb, nm, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, top, ew0, gn0, gp0, ew1, gn1, gp1, ew2, gn2, gp2, okI, okN, iI, jI, okO, iO, jO, up, al, ps, pc, py, fi0, fi1, fi2, bit0(h), bit1(h), bit2(h), clock, warm, g0, g1, g2, M.fst(T.Le(Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 0n), gn0, gp0, bit0(h), g0), gp0), M.Yes(S.settles(L.seen(rest, 0n, plant(tm, late, na, nb, nm, r0, r1, r2), L.live_state(G.after(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm))))), R.Rate{gn0, gp0}, Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 0n), gn0, gp0, bit0(h), g0))), t0), M.fst(T.Le(Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 1n), gn1, gp1, bit1(h), g1), gp1), M.Yes(S.settles(L.seen(rest, 1n, plant(tm, late, na, nb, nm, r0, r1, r2), L.live_state(G.after(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm))))), R.Rate{gn1, gp1}, Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 1n), gn1, gp1, bit1(h), g1))), t1), M.fst(T.Le(Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 2n), gn2, gp2, bit2(h), g2), gp2), M.Yes(S.settles(L.seen(rest, 2n, plant(tm, late, na, nb, nm, r0, r1, r2), L.live_state(G.after(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm))))), R.Rate{gn2, gp2}, Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 2n), gn2, gp2, bit2(h), g2))), t2), cold_of(late, warm, clock, Nat.add(Tc.lag_of(u), N), top, cold), qu),
        u2 => sold => eq => q2 => sells(rest, tm, late, na, nb, nm, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, top, ew0, gn0, gp0, ew1, gn1, gp1, ew2, gn2, gp2, okI, okN, iI, jI, okO, iO, jO, up, al, ps, pc, py, fi0, fi1, fi2, r0, r1, r2, Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 0n), gn0, gp0, bit0(h), g0), Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 1n), gn1, gp1, bit1(h), g1), Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 2n), gn2, gp2, bit2(h), g2), u2, B.later(clock), True{}, Unit{},
          moved(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 0n, u2, B.later(clock), sold, Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), plant(tm, late, na, nb, nm, r0, r1, r2), rest, gn0, gp0, Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 0n), gn0, gp0, bit0(h), g0), eq, M.snd(T.Le(Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 0n), gn0, gp0, bit0(h), g0), gp0), M.Yes(S.settles(L.seen(rest, 0n, plant(tm, late, na, nb, nm, r0, r1, r2), L.live_state(G.after(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm))))), R.Rate{gn0, gp0}, Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 0n), gn0, gp0, bit0(h), g0))), t0)), moved(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 1n, u2, B.later(clock), sold, Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), plant(tm, late, na, nb, nm, r0, r1, r2), rest, gn1, gp1, Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 1n), gn1, gp1, bit1(h), g1), eq, M.snd(T.Le(Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 1n), gn1, gp1, bit1(h), g1), gp1), M.Yes(S.settles(L.seen(rest, 1n, plant(tm, late, na, nb, nm, r0, r1, r2), L.live_state(G.after(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm))))), R.Rate{gn1, gp1}, Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 1n), gn1, gp1, bit1(h), g1))), t1)), moved(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 2n, u2, B.later(clock), sold, Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), plant(tm, late, na, nb, nm, r0, r1, r2), rest, gn2, gp2, Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 2n), gn2, gp2, bit2(h), g2), eq, M.snd(T.Le(Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 2n), gn2, gp2, bit2(h), g2), gp2), M.Yes(S.settles(L.seen(rest, 2n, plant(tm, late, na, nb, nm, r0, r1, r2), L.live_state(G.after(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm))))), R.Rate{gn2, gp2}, Tk.owes(Ct.lev(G.tick(Tc.plant(tm, late, na, nb, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 2n), gn2, gp2, bit2(h), g2))), t2)), q2))
