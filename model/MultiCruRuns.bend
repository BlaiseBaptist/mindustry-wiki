import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./MultiCruBelt.bend as Be
import ./MultiCruFeed.bend as Fd
import ./MultiCruLoop.bend as Lc
import ./MultiCruOne.bend as Cu
import ./MultiCruOrder.bend as Or
import ./MultiCruSteps.bend as Sc
import ./MultiCruStock.bend as St
import ./MultiCruTurn.bend as Tn
import ./MultiFeed.bend as Fe
import ./MultiFill.bend as Fi
import ./MultiLoop.bend as Lo
import ./MultiOne.bend as On
import ./MultiRows.bend as Ro
import ./MultiCruNext.bend as Nx
import ./MultiCruTick.bend as Tc
import ./MultiRuns.bend as Ru
import ./MultiTick.bend as Tk
import ./PressClock.bend as Ck
import ./PyraCredit.bend as Cr
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Po
import ./PyraPairExit.bend as Ex
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Rate.bend as R
import ./Timing.bend as T

# The 3x4 for one crucible over any arrivals that keep the guarantee: what it
# sells never falls behind by more than a constant, under both timings.
# Written by explore/multi/gen_cru_runs.py.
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

def plant(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +nm: Nat, +r0: R.Rate, +r1: R.Rate, +r2: R.Rate) -> G.Plant:
  G.Plant{Sc.parts(tm, late, codes), [G.Feed{Some{4n}, Game.South{}, 8n, 0n, r0}, G.Feed{Some{5n}, Game.South{}, 9n, 1n, r1}, G.Feed{Some{6n}, Game.West{}, 10n, 3n, r2}], nm}

# What an inlet's count says about the first tick and about the rest.
def split(e: G.After, h: S.Haul, +i: Nat, +c: Bool, +gn: Nat, +gp: Nat, +g: Nat, +mt: G.Plant, +m: G.Plant, +rest: +List<S.Haul>, +ec: {S.nth_bool(S.brings_of(h), i) == c : Bool},
  +y: M.Yes(S.settles(L.look(i, h, L.live_state(G.after(mt, e))) <> L.seen(rest, i, m, L.live_state(G.after(mt, e))), R.Rate{gn, gp}, g))) ->
    M.Both(T.Le(Tk.owes(Tc.lev(e, i), gn, gp, c, g), gp), M.Yes(S.settles(L.seen(rest, i, m, L.live_state(G.after(mt, e))), R.Rate{gn, gp}, Tk.owes(Tc.lev(e, i), gn, gp, c, g)))):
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

# At the end little is left inside: the store is worth at most Kp and a craft.
def rest_of(+lag: Nat, +k: Nat, +h: Nat, +V: Nat, +dn: Nat, +N: Nat, +D: Nat, +g: Nat, +top: Nat, +Kp: Nat, +lt: T.Le(lag, top), +hm: T.Le(h, 3n), +g90: T.Le(1n+g, 90n), +psi: T.Le(Nat.add(Nat.add(lag, N), Nat.add(Nat.add(Nat.mul(k, V), dn), Nat.mul(90n, D))), Nat.add(Kp, Nat.mul(1n+g, D)))) ->
    T.Le(Nat.add(Nat.add(lag, Nat.mul(N, 0n)), Nat.mul(Nat.add(k, h), V)), Nat.add(Nat.mul(V, 0n), Nat.add(Nat.mul(1n+g, D), Nat.add(top, Nat.add(Nat.add(Kp, Nat.mul(90n, D)), Nat.mul(3n, V)))))):
  +m = {A.mul_le_mul_r(h, 3n, V, hm) : T.Le(Nat.mul(h, V), Nat.mul(3n, V))}
  +l = {A.mul_le_mul_r(1n+g, 90n, D, g90) : T.Le(Nat.mul(1n+g, D), Nat.mul(90n, D))}
  +e = {A.le_of_eq(Nat.mul(Nat.add(k, h), V), Nat.add(Nat.mul(k, V), Nat.mul(h, V)), A.add_mul(k, h, V)) : T.Le(Nat.mul(Nat.add(k, h), V), Nat.add(Nat.mul(k, V), Nat.mul(h, V)))}
  %Equal.sym(Nat, Nat.mul(N, 0n), 0n, A.mul_zero(N)) : T.Le(Nat.add(Nat.add(lag, _), Nat.mul(Nat.add(k, h), V)), Nat.add(Nat.mul(V, 0n), Nat.add(Nat.mul(1n+g, D), Nat.add(top, Nat.add(Nat.add(Kp, Nat.mul(90n, D)), Nat.mul(3n, V))))))
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.V{4n}, T.Plus{T.Plus{T.V{5n}, T.Times{90n, T.V{6n}}}, T.Times{3n, T.V{7n}}}}}}}, [T.Claim{T.V{1n}, T.Plus{T.V{8n}, T.V{9n}}}, T.Claim{T.V{9n}, T.Times{3n, T.V{7n}}}, T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{10n}}, T.Plus{T.Plus{T.V{8n}, T.V{11n}}, T.Times{90n, T.V{6n}}}}, T.Plus{T.V{5n}, T.V{3n}}}], [lag, Nat.mul(Nat.add(k, h), V), Nat.mul(V, 0n), Nat.mul(1n+g, D), top, Kp, D, V, Nat.mul(k, V), Nat.mul(h, V), N, dn], (e, (m, (psi, Unit{}))), {==})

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

def end(u: Tc.Id, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +top: Nat, +Kp: Nat, +ew0: Nat, +gn0: Nat, +gp0: Nat, +ew1: Nat, +gn1: Nat, +gp1: Nat, +ew2: Nat, +gn2: Nat, +gp2: Nat, +f: Nat, +g0: Nat, +g1: Nat, +g2: Nat, qu: Tc.Quiet(u, tm, late, codes, nm, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, top, Kp, ew0, gn0, gp0, ew1, gn1, gp1, ew2, gn2, gp2, f, g0, g1, g2)) -> T.Le(Nat.add(Nat.add(Tc.lag_of(u), Nat.mul(N, 0n)), Nat.mul(Tc.out_of(u), V)), Nat.add(Nat.mul(V, 0n), Nat.add(Nat.mul(Tc.left_of(u), D), Nat.add(top, Nat.add(Nat.add(Kp, Nat.mul(90n, D)), Nat.mul(3n, V)))))):
  match u:
    case Tc.Id{+s, +c, +k, +y, +p, +tn, +S, +C, +Y, +O, +z0, +z1, +z3, +rest, +lag, +g, +j, +l0, +l1, +l2}:
      (i0, q1) = qu
      (i1, q2) = q1
      (i2, q3) = q2
      (fr, q4) = q3
      (j7, q5) = q4
      (wg, q6) = q5
      (wd, g90) = wg
      (or, q7) = q6
      (+lt, q8) = q7
      (+psi, ee) = q8
      rest_of(lag, k, Lo.held(O), V, Nat.mul(St.due(j, f), N), N, D, g, top, Kp, lt, held_most(O), g90, psi)

def step(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +top: Nat, +Kp: Nat, +ew0: Nat, +gn0: Nat, +gp0: Nat, +ew1: Nat, +gn1: Nat, +gp1: Nat, +ew2: Nat, +gn2: Nat, +gp2: Nat, +r0: R.Rate, +r1: R.Rate, +r2: R.Rate, +g0: Nat, +g1: Nat, +g2: Nat, +h: S.Haul, +rest: +List<S.Haul>, +u: Tc.Id, +clock: Nat, +warm: Bool, nx: Tc.Next(tm, late, codes, nm, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, top, Kp, ew0, gn0, gp0, ew1, gn1, gp1, ew2, gn2, gp2, bit0(h), bit1(h), bit2(h), u, clock, warm, g0, g1, g2),
  k: @+u2: Tc.Id -> @+sold: Nat -> @+eq: {G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)) == G.After{Tc.state_of(u2, B.later(clock), True{}), sold} : G.After} -> @+q2: Tc.Quiet(u2, tm, late, codes, nm, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, top, Kp, ew0, gn0, gp0, ew1, gn1, gp1, ew2, gn2, gp2, Tc.till(B.later(B.later(clock))), Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 0n), gn0, gp0, bit0(h), g0), Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 1n), gn1, gp1, bit1(h), g1), Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 2n), gn2, gp2, bit2(h), g2)) -> T.Le(Nat.add(Nat.add(Tc.lag_of(u2), Nat.mul(N, S.ticks(rest))), Nat.mul(Tc.out_of(u2), V)), Nat.add(Nat.mul(V, L.gained(~G.report, rest, plant(tm, late, codes, nm, r0, r1, r2), Tc.state_of(u2, B.later(clock), True{}))), Nat.add(Nat.mul(Tc.left_of(u2), D), Nat.add(top, Nat.add(Nat.add(Kp, Nat.mul(90n, D)), Nat.mul(3n, V))))))) ->
    T.Le(Nat.add(Nat.add(Tc.lag_of(u), Nat.mul(N, S.ticks(Con{h, rest}))), Nat.mul(Tc.out_of(u), V)), Nat.add(Nat.mul(V, L.gained(~G.report, Con{h, rest}, plant(tm, late, codes, nm, r0, r1, r2), Tc.state_of(u, clock, warm))), Nat.add(Nat.mul(Tc.left_of(u), D), Nat.add(top, Nat.add(Nat.add(Kp, Nat.mul(90n, D)), Nat.mul(3n, V)))))):
  (+u2, a1) = nx
  (+sold, a2) = a1
  (+eq, a3) = a2
  (+q2, bk) = a3
  %Equal.sym(G.After, G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), G.After{Tc.state_of(u2, B.later(clock), True{}), sold}, eq) :
    T.Le(Nat.add(Nat.add(Tc.lag_of(u), Nat.mul(N, S.ticks(Con{h, rest}))), Nat.mul(Tc.out_of(u), V)), Nat.add(Nat.mul(V, Nat.add(G.report_of(_), L.gained(~G.report, rest, plant(tm, late, codes, nm, r0, r1, r2), L.live_state(G.after(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), _))))), Nat.add(Nat.mul(Tc.left_of(u), D), Nat.add(top, Nat.add(Nat.add(Kp, Nat.mul(90n, D)), Nat.mul(3n, V))))))
  sum(N, S.ticks(rest), V, sold, L.gained(~G.report, rest, plant(tm, late, codes, nm, r0, r1, r2), Tc.state_of(u2, B.later(clock), True{})), Nat.add(top, Nat.add(Nat.add(Kp, Nat.mul(90n, D)), Nat.mul(3n, V))), Tc.lag_of(u), Tc.lag_of(u2), Nat.mul(Tc.out_of(u), V), Tc.out_of(u2), Nat.mul(Tc.left_of(u2), D), Nat.mul(Tc.left_of(u), D), bk, k(u2, sold, eq, q2))

def moved(+e: G.After, +i: Nat, +u2: Tc.Id, +clock: Nat, +sold: Nat, +mt: G.Plant, +m: G.Plant, +rest: +List<S.Haul>, +gn: Nat, +gp: Nat, +g: Nat, +eq: {e == G.After{Tc.state_of(u2, clock, True{}), sold} : G.After}, +y: M.Yes(S.settles(L.seen(rest, i, m, L.live_state(G.after(mt, e))), R.Rate{gn, gp}, g))) ->
    M.Yes(S.settles(L.seen(rest, i, m, Tc.state_of(u2, clock, True{})), R.Rate{gn, gp}, g)):
  %eq : M.Yes(S.settles(L.seen(rest, i, m, L.live_state(G.after(mt, _))), R.Rate{gn, gp}, g))
  y

# What the print sells, whatever comes.
def sells(w: +List<S.Haul>, +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +top: Nat, +Kp: Nat, +ew0: Nat, +gn0: Nat, +gp0: Nat, +ew1: Nat, +gn1: Nat, +gp1: Nat, +ew2: Nat, +gn2: Nat, +gp2: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{})), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +up: M.Yes(Ex.rises(ro, ro)), +al: Tc.All(N, D, V, top, Kp), +ps: Tc.Per(N, D, qs, Cs, top, 6n, 5n), +pc: Tc.Per(N, D, qc, Cc, top, 4n, 3n), +py: Tc.Per(N, D, qy, Cy, top, 1n, 0n), +fi0: Tc.Fits(N, qs, ew0, gn0, gp0), +fi1: Tc.Fits(N, qc, ew1, gn1, gp1), +fi2: Tc.Fits(N, qy, ew2, gn2, gp2), +r0: R.Rate, +r1: R.Rate, +r2: R.Rate, +g0: Nat, +g1: Nat, +g2: Nat, +u: Tc.Id, +clock: Nat, +warm: Bool, +cold: Tn.Cold(warm, Nat.add(Tc.lag_of(u), N), top), +y0: M.Yes(S.settles(L.seen(w, 0n, plant(tm, late, codes, nm, r0, r1, r2), Tc.state_of(u, clock, warm)), R.Rate{gn0, gp0}, g0)), +y1: M.Yes(S.settles(L.seen(w, 1n, plant(tm, late, codes, nm, r0, r1, r2), Tc.state_of(u, clock, warm)), R.Rate{gn1, gp1}, g1)), +y2: M.Yes(S.settles(L.seen(w, 2n, plant(tm, late, codes, nm, r0, r1, r2), Tc.state_of(u, clock, warm)), R.Rate{gn2, gp2}, g2)), qu: Tc.Quiet(u, tm, late, codes, nm, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, top, Kp, ew0, gn0, gp0, ew1, gn1, gp1, ew2, gn2, gp2, Tc.till(B.later(clock)), g0, g1, g2)) ->
    T.Le(Nat.add(Nat.add(Tc.lag_of(u), Nat.mul(N, S.ticks(w))), Nat.mul(Tc.out_of(u), V)), Nat.add(Nat.mul(V, L.gained(~G.report, w, plant(tm, late, codes, nm, r0, r1, r2), Tc.state_of(u, clock, warm))), Nat.add(Nat.mul(Tc.left_of(u), D), Nat.add(top, Nat.add(Nat.add(Kp, Nat.mul(90n, D)), Nat.mul(3n, V)))))):
  match w:
    case Nil{}:
      end(u, tm, late, codes, nm, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, top, Kp, ew0, gn0, gp0, ew1, gn1, gp1, ew2, gn2, gp2, Tc.till(B.later(clock)), g0, g1, g2, qu)
    case Con{+h, +rest}:
      +t0 = {split(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), h, 0n, bit0(h), gn0, gp0, g0, Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), plant(tm, late, codes, nm, r0, r1, r2), rest, Ru.bit_is(S.brings_of(h)), y0) : M.Both(T.Le(Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 0n), gn0, gp0, bit0(h), g0), gp0), M.Yes(S.settles(L.seen(rest, 0n, plant(tm, late, codes, nm, r0, r1, r2), L.live_state(G.after(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm))))), R.Rate{gn0, gp0}, Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 0n), gn0, gp0, bit0(h), g0))))}
      +t1 = {split(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), h, 1n, bit1(h), gn1, gp1, g1, Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), plant(tm, late, codes, nm, r0, r1, r2), rest, bit_1(S.brings_of(h)), y1) : M.Both(T.Le(Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 1n), gn1, gp1, bit1(h), g1), gp1), M.Yes(S.settles(L.seen(rest, 1n, plant(tm, late, codes, nm, r0, r1, r2), L.live_state(G.after(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm))))), R.Rate{gn1, gp1}, Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 1n), gn1, gp1, bit1(h), g1))))}
      +t2 = {split(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), h, 2n, bit2(h), gn2, gp2, g2, Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), plant(tm, late, codes, nm, r0, r1, r2), rest, bit_2(S.brings_of(h)), y2) : M.Both(T.Le(Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 2n), gn2, gp2, bit2(h), g2), gp2), M.Yes(S.settles(L.seen(rest, 2n, plant(tm, late, codes, nm, r0, r1, r2), L.live_state(G.after(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm))))), R.Rate{gn2, gp2}, Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 2n), gn2, gp2, bit2(h), g2))))}
      step(tm, late, codes, nm, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, top, Kp, ew0, gn0, gp0, ew1, gn1, gp1, ew2, gn2, gp2, r0, r1, r2, g0, g1, g2, h, rest, u, clock, warm,
        Nx.next(u, tm, late, codes, nm, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, top, Kp, ew0, gn0, gp0, ew1, gn1, gp1, ew2, gn2, gp2, okI, okN, iI, jI, okO, iO, jO, up, al, ps, pc, py, fi0, fi1, fi2, bit0(h), bit1(h), bit2(h), clock, warm, g0, g1, g2, M.fst(T.Le(Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 0n), gn0, gp0, bit0(h), g0), gp0), M.Yes(S.settles(L.seen(rest, 0n, plant(tm, late, codes, nm, r0, r1, r2), L.live_state(G.after(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm))))), R.Rate{gn0, gp0}, Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 0n), gn0, gp0, bit0(h), g0))), t0), M.fst(T.Le(Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 1n), gn1, gp1, bit1(h), g1), gp1), M.Yes(S.settles(L.seen(rest, 1n, plant(tm, late, codes, nm, r0, r1, r2), L.live_state(G.after(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm))))), R.Rate{gn1, gp1}, Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 1n), gn1, gp1, bit1(h), g1))), t1), M.fst(T.Le(Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 2n), gn2, gp2, bit2(h), g2), gp2), M.Yes(S.settles(L.seen(rest, 2n, plant(tm, late, codes, nm, r0, r1, r2), L.live_state(G.after(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm))))), R.Rate{gn2, gp2}, Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 2n), gn2, gp2, bit2(h), g2))), t2), cold_of(late, warm, clock, Nat.add(Tc.lag_of(u), N), top, cold), qu),
        u2 => sold => eq => q2 => sells(rest, tm, late, codes, nm, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, top, Kp, ew0, gn0, gp0, ew1, gn1, gp1, ew2, gn2, gp2, okI, okN, iI, jI, okO, iO, jO, up, al, ps, pc, py, fi0, fi1, fi2, r0, r1, r2, Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 0n), gn0, gp0, bit0(h), g0), Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 1n), gn1, gp1, bit1(h), g1), Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 2n), gn2, gp2, bit2(h), g2), u2, B.later(clock), True{}, Unit{},
          moved(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 0n, u2, B.later(clock), sold, Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), plant(tm, late, codes, nm, r0, r1, r2), rest, gn0, gp0, Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 0n), gn0, gp0, bit0(h), g0), eq, M.snd(T.Le(Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 0n), gn0, gp0, bit0(h), g0), gp0), M.Yes(S.settles(L.seen(rest, 0n, plant(tm, late, codes, nm, r0, r1, r2), L.live_state(G.after(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm))))), R.Rate{gn0, gp0}, Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 0n), gn0, gp0, bit0(h), g0))), t0)), moved(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 1n, u2, B.later(clock), sold, Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), plant(tm, late, codes, nm, r0, r1, r2), rest, gn1, gp1, Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 1n), gn1, gp1, bit1(h), g1), eq, M.snd(T.Le(Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 1n), gn1, gp1, bit1(h), g1), gp1), M.Yes(S.settles(L.seen(rest, 1n, plant(tm, late, codes, nm, r0, r1, r2), L.live_state(G.after(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm))))), R.Rate{gn1, gp1}, Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 1n), gn1, gp1, bit1(h), g1))), t1)), moved(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 2n, u2, B.later(clock), sold, Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), plant(tm, late, codes, nm, r0, r1, r2), rest, gn2, gp2, Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 2n), gn2, gp2, bit2(h), g2), eq, M.snd(T.Le(Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 2n), gn2, gp2, bit2(h), g2), gp2), M.Yes(S.settles(L.seen(rest, 2n, plant(tm, late, codes, nm, r0, r1, r2), L.live_state(G.after(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm))))), R.Rate{gn2, gp2}, Tk.owes(Tc.lev(G.tick(Tc.plant(tm, late, codes, nm, bit0(h), bit1(h), bit2(h)), Tc.state_of(u, clock, warm)), 2n), gn2, gp2, bit2(h), g2))), t2)), q2))
