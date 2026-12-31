#!/usr/bin/env python3
"""Writes src/MultiDuoRuns.bend: the 6x4 with two crucibles over any arrivals."""
import os, re
H = os.path.dirname(os.path.abspath(__file__))
from gen_duo_tick import *
defs = '\n'.join(l for l in open(f'{H}/src/MultiDuoTick.bend').read().split('\n') if re.match('@def (C|CA|H|HA) =', l))
defs = re.sub(r'\bPer\(', 'Tc.Per(', defs); defs = re.sub(r'\bAll\(', 'Tc.All(', defs); defs = defs + ''
imp = o[0][:o[0].index('# A whole tick')].replace('import ./MultiTick.bend as Tk\n', 'import ./MultiDuoNext.bend as Nx\nimport ./MultiDuoTick.bend as Tc\nimport ./MultiTick.bend as Tk\n').replace('import ./GenBlocks.bend as G\n', 'import ./GenBlocks.bend as G\nimport ./GenLaw.bend as L\n')
I3 = range(3)
BR = ['S.head_bool(S.brings_of(h))', 'S.head_bool(S.tail_bool(S.brings_of(h)))', 'S.head_bool(S.tail_bool(S.tail_bool(S.brings_of(h))))']
bits = ', '.join(f'bit{i}(h)' for i in I3)
MT = f'Tc.plant(tm, late, na, nb, nm, {bits})'
TICK = f'G.tick({MT}, Tc.state_of(u, clock, warm))'
G_ = lambda i: f'Tk.owes(Ct.lev(@TICK, {i}n), gn{i}, gp{i}, bit{i}(h), g{i})'
RR = '+r0: R.Rate, +r1: R.Rate, +r2: R.Rate'; RA = 'r0, r1, r2'; GG = '+g0: Nat, +g1: Nat, +g2: Nat'; GA_ = 'g0, g1, g2'; G2A = '@G0, @G1, @G2'
PL = f'plant(tm, late, na, nb, nm, {RA})'
LEFT = lambda u, t: f'Nat.add(Nat.add(Tc.lag_of({u}), Nat.mul(N, {t})), Nat.mul(Tc.out_of({u}), V))'
RIGHT = lambda u, g: f'Nat.add(Nat.mul(V, {g}), Nat.add(Tc.left_of({u}, D), @Z))'
F2 = 'Ct.till(B.later(clock))'; F3 = 'Ct.till(B.later(B.later(clock)))'
ST2 = 'Tc.state_of(u2, B.later(clock), True{})'
AF = f'L.live_state(G.after({MT}, @TICK))'
SE = lambda i, st, g: f'M.Yes(S.settles(L.seen(rest, {i}n, @PL, {st}), R.Rate{{gn{i}, gp{i}}}, {g}))'
SP = lambda i: f'M.Both(T.Le(@G{i}, gp{i}), {SE(i, AF, f"@G{i}")})'
fd = lambda k, r: feed(k, 'X').replace('R.Rate{M.ones(X), 0n}', r)
o = [imp + '''# The 6x4 for two crucibles over any arrivals that keep the guarantee: what it
# sells never falls behind by more than a constant, under both timings.
# Written by explore/multi/gen_duo_runs.py.
''' + defs + f'''
@def Z = Nat.add(top, Nat.mul(24n, V))
@def PL = {PL}
@def TICK = {TICK}
''' + '\n'.join(f'@def G{i} = {G_(i)}' for i in I3) + '\n' + '\n'.join(f'def bit{i}(h: S.Haul) -> Bool:\n  {BR[i]}\n' for i in I3) + '\n' +
'''def bit_1(bs: +List<Bool>) -> {S.nth_bool(bs, 1n) == S.head_bool(S.tail_bool(bs)) : Bool}:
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
''' + f'''
def plant(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +nm: Nat, {RR}) -> G.Plant:
  G.Plant{{D.parts(tm, late, na, nb), [{', '.join(fd(k, f'r{F[k][1]}') for k in F)}], nm}}

# What an inlet's count says about the first tick and about the rest.
def split(e: G.After, h: S.Haul, +i: Nat, +c: Bool, +gn: Nat, +gp: Nat, +g: Nat, +mt: G.Plant, +m: G.Plant, +rest: +List<S.Haul>, +ec: {{S.nth_bool(S.brings_of(h), i) == c : Bool}},
  +y: M.Yes(S.settles(L.look(i, h, L.live_state(G.after(mt, e))) <> L.seen(rest, i, m, L.live_state(G.after(mt, e))), R.Rate{{gn, gp}}, g))) ->
    M.Both(T.Le(Tk.owes(Ct.lev(e, i), gn, gp, c, g), gp), M.Yes(S.settles(L.seen(rest, i, m, L.live_state(G.after(mt, e))), R.Rate{{gn, gp}}, Tk.owes(Ct.lev(e, i), gn, gp, c, g)))):
  match e h:
    case G.After{{G.State{{+cells, +order, +levels, +clock, +warm, +fault}}, sold}} S.Haul{{+bs}}:
      +q = {{G.State{{cells, order, levels, clock, warm, fault}} : G.State}}
      +o = {{Tk.owes(S.nth_nat(levels, i), gn, gp, c, g) : Nat}}
      +z = {{(%ec : M.Yes(Nat.is_le(Tk.owes(S.nth_nat(levels, i), gn, gp, _, g), gp) && S.settles(L.seen(rest, i, m, q), R.Rate{{gn, gp}}, Tk.owes(S.nth_nat(levels, i), gn, gp, _, g))); y) : M.Yes(Nat.is_le(o, gp) && S.settles(L.seen(rest, i, m, q), R.Rate{{gn, gp}}, o))}}
      (M.left(Nat.is_le(o, gp), S.settles(L.seen(rest, i, m, q), R.Rate{{gn, gp}}, o), z), M.right(Nat.is_le(o, gp), S.settles(L.seen(rest, i, m, q), R.Rate{{gn, gp}}, o), z))

def cold_of(late: Bool, warm: Bool, +clock: Nat, +lag: Nat, +top: Nat, +h: Tn.Cold(warm, lag, top)) -> Tn.Cold(Tn.power(late, B.tick_of(B.later(clock), warm)), lag, top):
  match late warm:
    case False{{}} warm:
      Unit{{}}
    case True{{}} True{{}}:
      Unit{{}}
    case True{{}} False{{}}:
      h

def sum(+N: Nat, +t: Nat, +V: Nat, +sold: Nat, +g: Nat, +Z: Nat, +lag: Nat, +lag2: Nat, +ov: Nat, +o2: Nat, +l2: Nat, +l1: Nat,
  +h: T.Le(Nat.add(Nat.add(lag, N), Nat.add(ov, l2)), Nat.add(lag2, Nat.add(l1, Nat.mul(Nat.add(sold, o2), V)))),
  +i: T.Le(Nat.add(Nat.add(lag2, Nat.mul(N, t)), Nat.mul(o2, V)), Nat.add(Nat.mul(V, g), Nat.add(l2, Z)))) ->
    T.Le(Nat.add(Nat.add(lag, Nat.mul(N, 1n+t)), ov), Nat.add(Nat.mul(V, Nat.add(sold, g)), Nat.add(l1, Z))):
  +e1 = {{A.le_of_eq(Nat.mul(N, 1n+t), Nat.add(N, Nat.mul(N, t)), A.mul_succ(N, t)) : T.Le(Nat.mul(N, 1n+t), Nat.add(N, Nat.mul(N, t)))}}
  +e2 = {{A.le_of_eq(Nat.add(Nat.mul(V, sold), Nat.mul(V, g)), Nat.mul(V, Nat.add(sold, g)), Equal.sym(Nat, Nat.mul(V, Nat.add(sold, g)), Nat.add(Nat.mul(V, sold), Nat.mul(V, g)), A.mul_add(V, sold, g))) : T.Le(Nat.add(Nat.mul(V, sold), Nat.mul(V, g)), Nat.mul(V, Nat.add(sold, g)))}}
  +e3 = {{A.le_of_eq(Nat.mul(Nat.add(sold, o2), V), Nat.mul(V, Nat.add(sold, o2)), A.mul_comm(Nat.add(sold, o2), V)) : T.Le(Nat.mul(Nat.add(sold, o2), V), Nat.mul(V, Nat.add(sold, o2)))}}
  +e4 = {{A.le_of_eq(Nat.mul(V, Nat.add(sold, o2)), Nat.add(Nat.mul(V, sold), Nat.mul(V, o2)), A.mul_add(V, sold, o2)) : T.Le(Nat.mul(V, Nat.add(sold, o2)), Nat.add(Nat.mul(V, sold), Nat.mul(V, o2)))}}
  +e5 = {{A.le_of_eq(Nat.mul(V, o2), Nat.mul(o2, V), A.mul_comm(V, o2)) : T.Le(Nat.mul(V, o2), Nat.mul(o2, V))}}
  @lin{{{{ (lag + n1) + ov <= vs + (l1 + Z) ||| (lag + N) + (ov + l2) <= lag2 + (l1 + sv) :: h ||| (lag2 + nt) + ow <= vg + (l2 + Z) :: i ||| n1 <= N + nt :: e1 ||| vS + vg <= vs :: e2 ||| sv <= vT :: e3 ||| vT <= vS + vo :: e4 ||| vo <= ow :: e5
    ||| n1 := Nat.mul(N, 1n+t) ||| nt := Nat.mul(N, t) ||| vs := Nat.mul(V, Nat.add(sold, g)) ||| vS := Nat.mul(V, sold) ||| vg := Nat.mul(V, g) ||| sv := Nat.mul(Nat.add(sold, o2), V) ||| vT := Nat.mul(V, Nat.add(sold, o2)) ||| vo := Nat.mul(V, o2) ||| ow := Nat.mul(o2, V) }}}}

# At the end little is left inside: at most nine silicon in each store.
def few_ten(+k: Nat, +h: T.Le(Nat.mul(10n, k), 94n), o: {{Nat.is_lt(9n, k) == True{{}} : Bool}} | {{Nat.is_le(k, 9n) == True{{}} : Bool}}) -> T.Le(k, 9n):
  match o:
    case Inl{{+l}}:
      Empty.absurd(T.Le(k, 9n), M.clash(@lin{{{{ 6 <= 0 ||| 10 <= k :: A.succ_le_of_lt(9n, k, l) ||| 10*k <= 94 :: h }}}}))
    case Inr{{l}}:
      l

def few_in(+k: Nat, +d: Nat, +r: Nat, +h: Nat, +p: T.Le(Nat.add(Nat.mul(k, 10n), d), 4n+r), +m: T.Le(r, 80n), +t: T.Le(h, 3n)) -> T.Le(Nat.add(k, h), 12n):
  +l = {{(%A.mul_comm(k, 10n) : T.Le(Nat.add(_, d), 4n+r); p) : T.Le(Nat.add(Nat.mul(10n, k), d), 4n+r)}}
  +n = {{few_ten(k, @lin{{{{ 10*k <= 94 ||| 10*k + d <= 4 + r :: l ||| r <= 80 :: m }}}}, A.lt_or_ge(9n, k)) : T.Le(k, 9n)}}
  @lin{{{{ k + h <= 12 ||| k <= 9 :: n ||| h <= 3 :: t }}}}

def rest_of(+lag: Nat, +N: Nat, +x: Nat, +y: Nat, +V: Nat, +left: Nat, +top: Nat, +lt: T.Le(lag, top), +a: T.Le(x, 12n), +b: T.Le(y, 12n)) ->
    T.Le(Nat.add(Nat.add(lag, Nat.mul(N, 0n)), Nat.mul(Nat.add(x, y), V)), Nat.add(Nat.mul(V, 0n), Nat.add(left, Nat.add(top, Nat.mul(24n, V))))):
  +m = {{A.mul_le_mul_r(Nat.add(x, y), 24n, V, @lin{{{{ x + y <= 24 ||| x <= 12 :: a ||| y <= 12 :: b }}}}) : T.Le(Nat.mul(Nat.add(x, y), V), Nat.mul(24n, V))}}
  %Equal.sym(Nat, Nat.mul(N, 0n), 0n, A.mul_zero(N)) : T.Le(Nat.add(Nat.add(lag, _), Nat.mul(Nat.add(x, y), V)), Nat.add(Nat.mul(V, 0n), Nat.add(left, Nat.add(top, Nat.mul(24n, V)))))
  @lin{{{{ (lag + 0) + z <= v0 + (left + (top + 24*V)) ||| lag <= top :: lt ||| z <= 24*V :: m ||| z := Nat.mul(Nat.add(x, y), V) ||| v0 := Nat.mul(V, 0n) }}}}

def held_most(O: On.Bt) -> T.Le(Lo.held(O), 3n):
  match O:
    case On.Bt{{Li.P0{{}}, low, n}}:
      {{==}}
    case On.Bt{{Li.P1{{x}}, low, n}}:
      {{==}}
    case On.Bt{{Li.P2{{x, y}}, low, n}}:
      {{==}}
    case On.Bt{{Li.P3{{x, y, v}}, low, n}}:
      {{==}}

def end(u: Tc.Id, @C, +f: Nat, {GG}, qu: Tc.Quiet(u, @CA, f, {GA_})) -> T.Le({LEFT('u', '0n')}, {RIGHT('u', '0n')}):
  match u:
    case Tc.Id{{{IDP}}}:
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

@def SA = r0, r1, r2, g0, g1, g2
def step(@C, {RR}, {GG}, +h: S.Haul, +rest: +List<S.Haul>, +u: Tc.Id, +clock: Nat, +warm: Bool, nx: Tc.Next(@CA, {bits}, u, clock, warm, {GA_}),
  k: @+u2: Tc.Id -> @+sold: Nat -> @+eq: {{@TICK == G.After{{{ST2}, sold}} : G.After}} -> @+q2: Tc.Quiet(u2, @CA, {F3}, {G2A}) -> T.Le({LEFT('u2', 'S.ticks(rest)')}, {RIGHT('u2', f'L.gained(~G.report, rest, @PL, {ST2})')})) ->
    T.Le({LEFT('u', 'S.ticks(Con{h, rest})')}, {RIGHT('u', 'L.gained(~G.report, Con{h, rest}, @PL, Tc.state_of(u, clock, warm))')}):
  (+u2, a1) = nx
  (+sold, a2) = a1
  (+eq, a3) = a2
  (+q2, bk) = a3
  %Equal.sym(G.After, @TICK, G.After{{{ST2}, sold}}, eq) :
    T.Le({LEFT('u', 'S.ticks(Con{h, rest})')}, {RIGHT('u', f'Nat.add(G.report_of(_), L.gained(~G.report, rest, @PL, L.live_state(G.after({MT}, _))))')})
  sum(N, S.ticks(rest), V, sold, L.gained(~G.report, rest, @PL, {ST2}), @Z, Tc.lag_of(u), Tc.lag_of(u2), Nat.mul(Tc.out_of(u), V), Tc.out_of(u2), Tc.left_of(u2, D), Tc.left_of(u, D), bk, k(u2, sold, eq, q2))

def moved(+e: G.After, +i: Nat, +u2: Tc.Id, +clock: Nat, +sold: Nat, +mt: G.Plant, +m: G.Plant, +rest: +List<S.Haul>, +gn: Nat, +gp: Nat, +g: Nat, +eq: {{e == G.After{{Tc.state_of(u2, clock, True{{}}), sold}} : G.After}}, +y: M.Yes(S.settles(L.seen(rest, i, m, L.live_state(G.after(mt, e))), R.Rate{{gn, gp}}, g))) ->
    M.Yes(S.settles(L.seen(rest, i, m, Tc.state_of(u2, clock, True{{}})), R.Rate{{gn, gp}}, g)):
  %eq : M.Yes(S.settles(L.seen(rest, i, m, L.live_state(G.after(mt, _))), R.Rate{{gn, gp}}, g))
  y

# What the print sells, whatever comes.
def sells(w: +List<S.Haul>, @C, @H, {RR}, {GG}, +u: Tc.Id, +clock: Nat, +warm: Bool, +cold: Tn.Cold(warm, Nat.add(Tc.lag_of(u), N), top), {', '.join(f"+y{i}: M.Yes(S.settles(L.seen(w, {i}n, @PL, Tc.state_of(u, clock, warm)), R.Rate{{gn{i}, gp{i}}}, g{i}))" for i in I3)}, qu: Tc.Quiet(u, @CA, {F2}, {GA_})) ->
    T.Le({LEFT('u', 'S.ticks(w)')}, {RIGHT('u', 'L.gained(~G.report, w, @PL, Tc.state_of(u, clock, warm))')}):
  match w:
    case Nil{{}}:
      end(u, @CA, {F2}, {GA_}, qu)
    case Con{{+h, +rest}}:
''' + ''.join(f'''      +t{i} = {{split(@TICK, h, {i}n, bit{i}(h), gn{i}, gp{i}, g{i}, {MT}, @PL, rest, {['Ru.bit_is', 'bit_1', 'bit_2'][i]}(S.brings_of(h)), y{i}) : {SP(i)}}}
''' for i in I3) + f'''      step(@CA, @SA, h, rest, u, clock, warm,
        Nx.next(u, @CA, @HA, {bits}, clock, warm, {GA_}, {', '.join(f'M.fst(T.Le(@G{i}, gp{i}), {SE(i, AF, f"@G{i}")}, t{i})' for i in I3)}, cold_of(late, warm, clock, Nat.add(Tc.lag_of(u), N), top, cold), qu),
        u2 => sold => eq => q2 => sells(rest, @CA, @HA, {RA}, {G2A}, u2, B.later(clock), True{{}}, Unit{{}},
          {', '.join(f'moved(@TICK, {i}n, u2, B.later(clock), sold, {MT}, @PL, rest, gn{i}, gp{i}, @G{i}, eq, M.snd(T.Le(@G{i}, gp{i}), {SE(i, AF, f"@G{i}")}, t{i}))' for i in I3)}, q2))
''']
t = '\n'.join(o).replace('import ./MultiTick.bend as Tk\n', 'import ./MultiRuns.bend as Ru\nimport ./MultiTick.bend as Tk\n')
open(f'{H}/src/MultiDuoRuns.bend', 'w').write(t)
