#!/usr/bin/env python3
"""Writes src/MultiCruTick.bend: a whole tick of the 3x4 with one crucible."""
import os
H = os.path.dirname(os.path.abspath(__file__))
F = {4: ('s', 0, 8, 0, 'South', 'S'), 5: ('c', 1, 9, 1, 'South', 'C'), 6: ('y', 2, 10, 3, 'West', 'Y')}
o = ['''import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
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

# A whole tick of the 3x4 with one crucible: sand, coal and pyratite may come, the
# crucible has its turn, then the belts. Whatever arrives, the state is one of the
# invariant again. Written by explore/multi/gen_cru_tick.py.

# ---- Every fifth tick ----

# Ticks to the next one with offers from the store.
def till(clock: Nat) -> Nat:
  match clock:''']
W = [0, 4, 3, 2, 1] * 4
def cases(f): return ''.join(f'\n    case {i}n{"+k" if i == 19 else ""}:\n      {f(i)}' for i in range(20)) + '\n'
o[0] += cases(lambda i: f'{W[i]}n')
o[0] += '''
def e_on(f: Nat) -> Nat:
  match f:
    case 0n:
      4n
    case 1n+e:
      e

def till_on(clock: Nat) -> {till(B.later(clock)) == e_on(till(clock)) : Nat}:
  match clock:''' + cases(lambda i: '{==}')
o[0] += '''
def till_fire(clock: Nat, +warm: Bool) -> {B.fire_of(B.tick_of(B.later(clock), warm)) == Nat.is_eq(till(B.later(clock)), 0n) : Bool}:
  match clock:''' + cases(lambda i: '{==}')
o[0] += '''
def till_four(clock: Nat) -> T.Le(till(clock), 4n):
  match clock:''' + cases(lambda i: '{==}')
o.append('''def Hop(+j: Nat, +f: Nat) -> Data:
  Sigma<&2, &2, Nat, i => M.Both(T.Le(i, 7n), M.Both(T.Le(A.pred(St.due(j, f)), St.due(i, e_on(f))), T.Le(1n+St.due(i, e_on(f)), St.due(j, f))))>

# One tick on, the belt outside is open one visit sooner.
def hop(j: Nat, f: Nat, +h1: T.Le(1n, St.due(j, f)), +j7: T.Le(j, 7n)) -> Hop(j, f):
  match j f:
    case 0n 0n:
      Empty.absurd(Hop(0n, 0n), M.clash(h1))
    case 1n++i 0n:
      +x = {Nat.mul(i, 5n) : Nat}
      (i, (A.le_trans(i, 1n+i, 7n, A.le_succ(i), j7), (@lin{{ 4 + (x + 0) <= x + 4 ||| x := Nat.mul(i, 5n) }}, @lin{{ 1 + (x + 4) <= 5 + (x + 0) ||| x := Nat.mul(i, 5n) }})))
    case +j 1n++e:
      +x = {Nat.mul(j, 5n) : Nat}
      +a = {A.add_succ(x, e) : {Nat.add(x, 1n+e) == 1n+Nat.add(x, e) : Nat}}
      (j, (j7, ((%Equal.sym(Nat, Nat.add(x, 1n+e), 1n+Nat.add(x, e), a) : T.Le(A.pred(_), Nat.add(x, e)); A.le_refl(Nat.add(x, e))), (%Equal.sym(Nat, Nat.add(x, 1n+e), 1n+Nat.add(x, e), a) : T.Le(1n+Nat.add(x, e), _); A.le_refl(1n+Nat.add(x, e))))))
''')
T_ = '@def T = B.tick_of(B.later(clock), warm)'
o.append('''# ---- What the numbers must be ----

@def IT(q, C, m, few)
def Per(+N: Nat, +D: Nat, +q: Nat, +Cq: Nat, +top: Nat, +m: Nat, +few: Nat) -> Data:
  M.Both(T.Le(N, q), M.Both(T.Le(Nat.mul(10n, N), q), M.Both(T.Le(Nat.mul(15n, N), Nat.mul(5n, q)), M.Both(T.Le(Nat.add(top, Nat.add(N, Nat.mul(15n, N))), Nat.add(Nat.mul(35n, q), Cq)), M.Both(T.Le(Nat.mul(m, q), Nat.mul(90n, D)), T.Le(Nat.add(Nat.mul(few, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(90n, D), Cq))), top))))))

def All(+N: Nat, +D: Nat, +V: Nat, +top: Nat, +Kp: Nat) -> Data:
  M.Both(T.Le(N, D), M.Both(T.Le(Nat.mul(15n, N), V), M.Both(T.Le(Nat.mul(90n, D), Nat.mul(8n, V)), M.Both(T.Le(Nat.mul(8n, V), Nat.mul(90n, D)), M.Both(T.Le(Kp, Nat.add(Nat.mul(23n, V), top)),
    M.Both(T.Le(Nat.add(Nat.mul(30n, V), Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), Nat.add(Kp, D)), T.Le(Nat.add(top, Nat.add(Nat.mul(39n, N), Nat.mul(90n, D))), Nat.add(Kp, D))))))))
'''.replace('@def IT(q, C, m, few)\n', ''))
def three(f, sep=', '): return sep.join(f(k, *F[k]) for k in F)
o.append(f'''# What a feed's rate is worth: q an item, N a tick.
def Fits(+N: Nat, +q: Nat, +ew: Nat, +gn: Nat, +gp: Nat) -> Data:
  M.Both(T.Le(q, Nat.mul(1n+gp, ew)), M.Both(T.Le(Nat.mul(1n+gp, ew), q), T.Le(N, Nat.mul(gn, ew))))

@def C = +tm: M.Timing, +late: Bool, +codes: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +top: Nat, +Kp: Nat, {three(lambda k, v, i, *_: f"+ew{i}: Nat, +gn{i}: Nat, +gp{i}: Nat")}
@def CA = tm, late, codes, nm, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, top, Kp, {three(lambda k, v, i, *_: f"ew{i}, gn{i}, gp{i}")}
@def H = +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{{}})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +iI: M.Yes(Ta.at(rs, Ta.Ix{{0n, 0n}}, Li.P0{{}}, M.one())), +jI: {{Ta.wait(rs, Ta.Ix{{0n, 0n}}) == 0n : Nat}}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.slow(), 35n, True{{}})), +iO: M.Yes(Ta.at(ro, Ta.Ix{{0n, 0n}}, Li.P0{{}}, M.one())), +jO: {{Ta.wait(ro, Ta.Ix{{0n, 0n}}) == 0n : Nat}}, +up: M.Yes(Ex.rises(ro, ro)), +al: All(N, D, V, top, Kp), +ps: Per(N, D, qs, Cs, top, 6n, 5n), +pc: Per(N, D, qc, Cc, top, 4n, 3n), +py: Per(N, D, qy, Cy, top, 1n, 0n), {three(lambda k, v, i, *_: f"+fi{i}: Fits(N, q{v}, ew{i}, gn{i}, gp{i})")}
@def HA = okI, okN, iI, jI, okO, iO, jO, up, al, ps, pc, py, fi0, fi1, fi2
''')
IDV = 's: Nat, c: Nat, k: Nat, y: Nat, p: U32, tn: Nat, S: On.Bt, C: On.Bt, Y: On.Bt, O: On.Bt, z0: Nat, z1: Nat, z3: Nat, rest: +List<Nat>, lag: Nat, g: Nat, j: Nat, l0: Nat, l1: Nat, l2: Nat'
names = [x.split(':')[0] for x in IDV.split(', ')]
IDA = ', '.join(names); IDP = ', '.join('+' + n for n in names); SCP = ', '.join('+' + x for x in IDV.split(', '))
def idv(**kw): return 'Id{' + ', '.join(kw.get(n, n) for n in names) + '}'
def get(nm, ty, e): return f'def {nm}(u: Id) -> {ty}:\n  match u:\n    case Id{{{IDA}}}:\n      {e}\n'
o.append(f'''# ---- The state between two ticks ----

type Id is Data:
  Id{{{IDV}}}

def state_of(u: Id, clock: Nat, warm: Bool) -> G.State:
  match u:
    case Id{{{IDA}}}:
      G.State{{Cu.cells(Cu.Kt{{s, c, k, y, p, tn}}, S, C, Y, O, z0, z1, z3), 0n <> rest, [l0, l1, l2], clock, warm, False{{}}}}
''')
o += [get('lag_of', 'Nat', 'lag'), get('left_of', 'Nat', '1n+g'), get('out_of', 'Nat', 'Nat.add(k, Lo.held(O))')]
LIM = 'Nat.add(Kp, Nat.mul(1n+g, D))'
def psi(lag, k, due, g): return f'T.Le(Nat.add(Nat.add({lag}, N), Nat.add(Nat.add(Nat.mul({k}, V), Nat.mul({due}, N)), Nat.mul(90n, D))), Nat.add(Kp, Nat.mul(1n+{g}, D)))'
def cred(i, v, l=None, g=None): return f'Cr.credit({l or f"l{i}"}, {g or f"g{i}"}, q{v}, ew{i})'
o.append(f'''def Free(x: On.Bt, +ro: +List<Ta.Page>, +d: Nat) -> Data:
  match x:
    case On.Bt{{+b, +low, +n}}:
      M.Both(Ta.K(ro, b, low, d), In.Dry(b, low, n))

# The invariant between two ticks. f: ticks from the next one to one with offers from
# the store. g0, g1, g2: what the supplies of sand, coal and pyratite owe.
def Quiet(u: Id, @C, +f: Nat, +g0: Nat, +g1: Nat, +g2: Nat) -> Data:
  match u:
    case Id{{{IDP}}}:
      {three(lambda k, v, i, a, b, d, B_: f"M.Both(Be.In_b({B_}, rs, N, q{v}, C{v}, {cred(i, v)}, Nat.mul(1n+g, D), lag, {v}, 0n)")},
        M.Both(Free(O, ro, St.due(j, f)), M.Both(T.Le(j, 7n), M.Both(M.Both(Ck.Wound(tm, 1n+g, 0n, p), T.Le(1n+g, 90n)), M.Both(Or.Ord(Nil{{}}, rest, Lo.nap(S), Lo.nap(C), Lo.nap(Y), Lo.nap(O)), M.Both(T.Le(lag, top),
          M.Both({psi("lag", "k", "St.due(j, f)", "g")},
            {"M.Both(" + f"T.Le({cred(0, 's')}, Nat.mul(5n, qs)), M.Both(T.Le({cred(1, 'c')}, Nat.mul(5n, qc)), T.Le({cred(2, 'y')}, Nat.mul(5n, qy)))"}))))))))))
''')
def feed(k, ca): v, i, sup, it, d, B_ = F[k]; return f'G.Feed{{Some{{{k}n}}, Game.{d}{{}}, {sup}n, {it}n, R.Rate{{M.ones({ca}), 0n}}}}'
o.append(f'''def plant(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +nm: Nat, +a0: Bool, +a1: Bool, +a2: Bool) -> G.Plant:
  G.Plant{{Sc.parts(tm, late, codes), [{', '.join(feed(k, f'a{F[k][1]}') for k in F)}], nm}}

def lev(e: G.After, +i: Nat) -> Nat:
  match e:
    case G.After{{G.State{{cells, order, levels, clock, warm, fault}}, sold}}:
      S.nth_nat(levels, i)

# The books of a tick.
def Books(+u: Id, +u2: Id, +sold: Nat, +N: Nat, +D: Nat, +V: Nat) -> Data:
  T.Le(Nat.add(Nat.add(lag_of(u), N), Nat.add(Nat.mul(out_of(u), V), Nat.mul(left_of(u2), D))), Nat.add(lag_of(u2), Nat.add(Nat.mul(left_of(u), D), Nat.mul(Nat.add(sold, out_of(u2)), V))))

@def TKU = G.tick(plant(tm, late, codes, nm, a0, a1, a2), state_of(u, clock, warm))
@def AG = +a0: Bool, +a1: Bool, +a2: Bool
@def GG = +g0: Nat, +g1: Nat, +g2: Nat
def Next(@C, @AG, +u: Id, +clock: Nat, +warm: Bool, @GG) -> Data:
  Sigma<&2, &2, Id, u2 => Sigma<&2, &2, Nat, sold => M.Both({{@TKU == G.After{{state_of(u2, B.later(clock), True{{}}), sold}} : G.After}},
    M.Both(Quiet(u2, @CA, till(B.later(B.later(clock))), {three(lambda k, v, i, *_: f"Tk.owes(lev(@TKU, {i}n), gn{i}, gp{i}, a{i}, g{i})")}), Books(u, u2, sold, N, D, V)))>>

# ---- The order ----

def wake_past(w: Bool, +i: Nat, +rest: +List<Nat>) -> {{M.wake(w, i, 0n <> rest) == 0n <> M.wake(w, i, rest) : +List<Nat>}}:
  match w:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}
''')
# order after a feed
for k in F:
    A = ['n4', 'n5', 'n6', 'n7']; X = lambda x: ', '.join(x if a == f'n{k}' else a for a in A)
    dec = ', '.join(f'+{a}: Nat' for a in A if a != f'n{k}')
    o.append(f'''def ord_fed_{k}(x: Fe.Fr, +rs: +List<Ta.Page>, +wt: Nat, +level: Nat, +b: Li.Pos, +low: U32, +n: Nat, +rest: +List<Nat>, {dec}, w: Fe.Went(rs, wt, level, b, low, n, x), or: Or.Ord(Nil{{}}, rest, {X("n")})) -> Or.Ord(Nil{{}}, M.wake(Fe.woke(Fe.went(x), n), {k}n, rest), {X("Lo.nap(Fe.belt_of(x))")}):
  match x:
    case Fe.Fr{{+lv, +count, +b2, +low2, +n2, 0n}}:
      (e, st) = w
      (e1, r1) = e
      (e2, r2) = r1
      (e3, e4) = r2
      %Equal.sym(Nat, n2, n, e4) : Or.Ord(Nil{{}}, rest, {X("_")})
      or
    case Fe.Fr{{+lv, +count, +b2, +low2, +n2, 1n++k}}:
      (e, st) = w
      (e1, r1) = e
      (cs, r2) = r1
      (kk, e4) = r2
      %Equal.sym(Nat, n2, 0n, e4) : Or.Ord(Nil{{}}, M.wake(Nat.is_eq(n, 60n), {k}n, rest), {X("_")})
      Or.ord_wake_{k}(Nil{{}}, rest, {X("n")}, or)
''')
cn = [f'Tu.Of{{{i}n}}' for i in (4, 5, 6, 7, 0)] + ['Tu.Past{12n}']; va = ['Po.awake(n4)', 'Po.awake(n5)', 'Po.awake(n6)', 'Po.awake(n7)', '0n', '0n']
SL = 'Nat.add(Po.slept(n4), Nat.add(Po.slept(n5), Nat.add(Po.slept(n6), Po.slept(n7))))'
BK = 'List.reverse.go(&2, Nat, ds, Nil{})'
opn = ''.join(f'  (c{i}, r{i}) = {"or" if not i else f"r{i-1}"}\n' for i in range(6))
o.append(f'''def room_back(+ds: +List<Nat>, +s: Nat, +h: Po.Room(ds, Nil{{}}, s, 8n)) -> Po.Room(Nil{{}}, {BK}, s, 8n):
  %Equal.sym(Nat, Tu.tally({BK}, Tu.Each{{}}), Nat.add(Tu.tally(ds, Tu.Each{{}}), 0n), Tk.tally_back(ds, Tu.Each{{}})) : T.Le(Nat.add(0n, Nat.add(_, s)), 8n)
  +l = {{Tu.tally(ds, Tu.Each{{}}) : Nat}}
  @lin{{{{ 0 + ((l + 0) + s) <= 8 ||| l + (0 + s) <= 8 :: h ||| l := Tu.tally(ds, Tu.Each{{}}) }}}}

def ord_back(+ds: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, or: Or.Ord(ds, Nil{{}}, n4, n5, n6, n7)) -> Or.Ord(Nil{{}}, {BK}, n4, n5, n6, n7):
{opn}  ''' + '('.join([f'(Equal.trans(Nat, Tu.tally({BK}, {m}), Nat.add(Tu.tally(ds, {m}), 0n), {v}, Tk.tally_back(ds, {m}), c{i}), ' for i, (m, v) in enumerate(zip(cn, va))]).replace(', ((', ', (') + f'room_back(ds, {SL}, r5)' + ')' * 6 + f'''

def few_room(+l: Nat, +s: Nat, +h: T.Le(Nat.add(0n, Nat.add(l, s)), 8n)) -> T.Le(l, 47n):
  @lin{{{{ l <= 47 ||| 0 + (l + s) <= 8 :: h }}}}

def few_left(+rest: +List<Nat>, +n4: Nat, +n5: Nat, +n6: Nat, +n7: Nat, or: Or.Ord(Nil{{}}, rest, n4, n5, n6, n7)) -> T.Le(Tu.tally(rest, Tu.Each{{}}), 47n):
{opn}  few_room(Tu.tally(rest, Tu.Each{{}}), {SL}, r5)

# ---- The feeds ----
''')
Z = 'z0, z1, z3'
def cw(bl, todo, k=None): return f'Cu.work(m, {bl}, O, {Z}, Nil{{}}, {todo}, 0n)'
for k in F:
    v, i, sup, it, d, B_ = F[k]
    oth = [F[q][5] for q in F if q != k]; bl = lambda x: ', '.join(x if q == k else F[q][5] for q in F)
    PA = f'+tm: M.Timing, +late: Bool, +codes: +List<Nat>, +t: B.Tick, +came: Bool, +m: Cu.Kt, {", ".join(f"+{x}: On.Bt" for x in oth)}, +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat'
    PN = f'tm, late, codes, t, came, m, {", ".join(oth)}, O, {Z}, rest, b, low, n, level'
    WX = lambda td: cw(bl('Fe.belt_of(x)'), td); W0 = cw(bl('On.Bt{b, low, n}'), '0n <> rest')
    wk = f'Fe.woke(Fe.went(x), n)'
    GO = f'G.fill.go(6n, Sc.parts(tm, late, codes), t, Some{{{k}n}}, Game.{d}{{}}, {sup}n, 1n, {it}n, G.Fill{{Nat.add(M.ones(came), level), 0n, {W0}}})'
    FI = f'G.fill({feed(k, "came")}, Sc.parts(tm, late, codes), t, level, {W0})'
    R1 = f'G.Fill{{Nat.min(Fe.level_of(x), 5n), Fe.count_of(x), {WX(f"0n <> M.wake({wk}, {k}n, rest)")}}}'
    R0 = f'G.Fill{{Fe.level_of(x), Fe.count_of(x), {WX(f"M.wake({wk}, {k}n, 0n <> rest)")}}}'
    E = f'Fd.End_{k}(6n, tm, late, codes, t, m, {", ".join(oth)}, O, {Z}, Nil{{}}, 0n <> rest, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, wt)'
    GOT = f'Sigma<&2, &2, Fe.Fr, x => M.Both({{{FI} == {R1} : G.Fill}}, Fe.Went(rs, wt, Nat.add(M.ones(came), level), b, low, n, x))>'
    o.append(f'''def Got_{k}({PA}, +rs: +List<Ta.Page>, +wt: Nat) -> Data:
  {GOT}

def filled_{k}({PA}, +x: Fe.Fr, +h: {{{GO} == {R0} : G.Fill}}) -> {{{FI} == {R1} : G.Fill}}:
  %Equal.sym(G.Fill, {GO}, {R0}, h) : {{G.capped(1n, _) == {R1} : G.Fill}}
  %Equal.sym(+List<Nat>, M.wake({wk}, {k}n, 0n <> rest), 0n <> M.wake({wk}, {k}n, rest), wake_past({wk}, {k}n, rest)) : {{G.capped(1n, G.Fill{{Fe.level_of(x), Fe.count_of(x), {WX("_")}}}) == {R1} : G.Fill}}
  {{==}}

def got_{k}.of({PA}, +rs: +List<Ta.Page>, +wt: Nat, e: {E}) -> Got_{k}({PN}, rs, wt):
  (+x, r) = e
  (+h, wn) = r
  (x, (filled_{k}({PN}, x, h), wn))

def got_{k}({PA}, +rs: +List<Ta.Page>, +wt: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{{}})), +okN: M.Yes(Ro.pages(~Ro.ten, rs, rs)), +kw: Ta.K(rs, b, low, wt)) -> Got_{k}({PN}, rs, wt):
  got_{k}.of({PN}, rs, wt, Fd.rounds_{k}.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, codes, t, m, {", ".join(oth)}, O, {Z}, Nil{{}}, 0n <> rest, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, On.quick(), 15n, okI, okN, wt, kw, Tk.enough(b), {{==}}))

# What a feed leaves for the belt: PyraIn.In again, with the new debt.
def owed_{k}(x: Fe.Fr, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +Cq: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +g: Nat, +came: Bool, +W: Nat, +lag: Nat, +a: Nat, +rest2: +List<Nat>, i: Fi.In_of(x, rs, N, q, Cq, ew, gn, gp, g, came, W, lag, a), +e: {{Tu.tally(rest2, Tu.Of{{{k}n}}) == Po.awake(Lo.nap(Fe.belt_of(x))) : Nat}}) ->
    M.Both(Be.In_b(Fe.belt_of(x), rs, N, q, Cq, Cr.credit(Nat.min(Fe.level_of(x), 5n), Tk.owes(Nat.min(Fe.level_of(x), 5n), gn, gp, came, g), q, ew), W, lag, a, Tu.tally(rest2, Tu.Of{{{k}n}})), T.Le(Cr.credit(Nat.min(Fe.level_of(x), 5n), Tk.owes(Nat.min(Fe.level_of(x), 5n), gn, gp, came, g), q, ew), Nat.mul(5n, q))):
  match x:
    case Fe.Fr{{+lv, +count, +b2, +low2, +n2, +k}}:
      (i1, i2) = i
      (Be.in_as(On.Bt{{b2, low2, n2}}, rs, N, q, Cq, Cr.credit(Nat.min(lv, 5n), Cr.acct(lv, gn, gp, came, g), q, ew), W, lag, a, Po.awake(n2), Tu.tally(rest2, Tu.Of{{{k}n}}), Equal.sym(Nat, Tu.tally(rest2, Tu.Of{{{k}n}}), Po.awake(n2), e), i1), i2)
''')
# ---- the tick with all three feeds
SCB = '@AG, @GG, +clock: Nat, +warm: Bool, +s: Nat, +c: Nat, +k: Nat, +y: Nat, +p: U32, +tn: Nat, ' + three(lambda k, v, i, *_: f'+b{i}: Li.Pos, +low{i}: U32, +n{i}: Nat') + ', +O: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +lag: Nat, +g: Nat, +j: Nat, +l0: Nat, +l1: Nat, +l2: Nat'
SCN = 'a0, a1, a2, g0, g1, g2, clock, warm, s, c, k, y, p, tn, ' + three(lambda k, v, i, *_: f'b{i}, low{i}, n{i}') + ', O, z0, z1, z3, rest, lag, g, j, l0, l1, l2'
BT = lambda i: f'On.Bt{{b{i}, low{i}, n{i}}}'; BX = lambda i: f'Fe.belt_of(x{i})'
WKN = lambda i: f'Fe.woke(Fe.went(x{i}), n{i})'
RR1 = f'M.wake({WKN(0)}, 4n, rest)'; RR2 = f'M.wake({WKN(1)}, 5n, {RR1})'; RR3 = f'M.wake({WKN(2)}, 6n, {RR2})'
KT = 'Cu.Kt{s, c, k, y, p, tn}'
U0 = idv(S=BT(0), C=BT(1), Y=BT(2)); LV = lambda i: f'Nat.min(Fe.level_of(x{i}), 5n)'
PT = 'Sc.parts(tm, late, codes)'
def w_(a, b, c, todo): return f'Cu.work(@KT, {a}, {b}, {c}, O, {Z}, Nil{{}}, {todo}, 0n)'
W0, W1, W2, W3 = w_(BT(0), BT(1), BT(2), '0n <> rest'), w_(BX(0), BT(1), BT(2), '0n <> @R1'), w_(BX(0), BX(1), BT(2), '0n <> @R2'), w_(BX(0), BX(1), BX(2), '0n <> @R3')
def got(k):
    i = F[k][1]; ot = {4: f'{BT(1)}, {BT(2)}', 5: f'{BX(0)}, {BT(2)}', 6: f'{BX(0)}, {BX(1)}'}[k]; rs_ = {4: 'rest', 5: '@R1', 6: '@R2'}[k]
    return f'tm, late, codes, @T, a{i}, @KT, {ot}, O, {Z}, {rs_}, b{i}, low{i}, n{i}, l{i}'
def filleq(k):
    i = F[k][1]; a = {4: W0, 5: W1, 6: W2}[k]; b = {4: W1, 5: W2, 6: W3}[k]
    return f'G.fill({feed(k, f"a{i}")}, {PT}, @T, l{i}, {a})', f'G.Fill{{{LV(i)}, Fe.count_of(x{i}), {b}}}'
EQ = {k: '{%s == %s : G.Fill}' % filleq(k) for k in F}
o.append(f'''# ---- All three feeds ----

@def T = B.tick_of(B.later(clock), warm)
@def KT = {KT}
@def R1 = {RR1}
@def R2 = {RR2}
@def R3 = {RR3}
@def SC = {SCB}
@def SCA = {SCN}
@def U0 = {U0}
@def TICK = G.tick(plant(tm, late, codes, nm, a0, a1, a2), G.State{{Cu.cells(@KT, {BT(0)}, {BT(1)}, {BT(2)}, O, {Z}), 0n <> rest, [l0, l1, l2], clock, warm, False{{}}}})
@def RUN = G.run(48n, {PT}, @T, {W3})
@def DONE = G.close(G.Pour{{[{LV(0)}, {LV(1)}, {LV(2)}], @RUN}}, B.later(clock), False{{}})
def tick_is(@C, @SC, +x0: Fe.Fr, +x1: Fe.Fr, +x2: Fe.Fr, +h0: {EQ[4]}, +h1: {EQ[5]}, +h2: {EQ[6]}) -> {{@TICK == @DONE : G.After}}:''')
def poured(e4, e5, e6): return ''
f4, f5, f6 = filleq(4), filleq(5), filleq(6)
CL = lambda x: f'{{G.close(G.ran({PT}, @T, {x}), B.later(clock), False{{}}) == @DONE : G.After}}'
fd5, fd6 = feed(5, 'a1'), feed(6, 'a2')
o[-1] += f'''
  %Equal.sym(G.Fill, {f4[0]}, {f4[1]}, h0) : {CL(f"G.pour([{fd5}, {fd6}], {PT}, @T, [l1, l2], G.absorb(_, G.Pour{{Nil{{}}, {W0}}}))")}
  %Equal.sym(G.Fill, {f5[0]}, {f5[1]}, h1) : {CL(f"G.pour([{fd6}], {PT}, @T, [l2], G.absorb(_, G.Pour{{[{LV(0)}], {W1}}}))")}
  %Equal.sym(G.Fill, {f6[0]}, {f6[1]}, h2) : {CL(f"G.absorb(_, G.Pour{{[{LV(0)}, {LV(1)}], {W2}}})")}
  {{==}}
'''
o.append('''def lev_eq(w: G.Work, +i: Nat, +l0: Nat, +l1: Nat, +l2: Nat, +clock: Nat) -> {lev(G.close(G.Pour{[l0, l1, l2], w}, clock, False{}), i) == S.nth_nat([l0, l1, l2], i) : Nat}:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      {==}
''')
o.append(f'''def lev_is(@C, @SC, +x0: Fe.Fr, +x1: Fe.Fr, +x2: Fe.Fr, +i: Nat, +h: {{@TICK == @DONE : G.After}}) -> {{lev(@TICK, i) == S.nth_nat([{LV(0)}, {LV(1)}, {LV(2)}], i) : Nat}}:
  %Equal.sym(G.After, @TICK, @DONE, h) : {{lev(_, i) == S.nth_nat([{LV(0)}, {LV(1)}, {LV(2)}], i) : Nat}}
  lev_eq(@RUN, i, {LV(0)}, {LV(1)}, {LV(2)}, B.later(clock))
''')
open(f'{H}/src/MultiCruTick.bend', 'w').write('\n'.join(o))
