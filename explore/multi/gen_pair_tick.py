#!/usr/bin/env python3
"""Writes src/MultiPairTick.bend: a whole tick of the 6x4 with two multi-presses, up to their turns, and
src/MultiPairNext.bend: from the state before a tick to the one after it."""
import os, re
from gen_duo_next import o as duo
H = os.path.dirname(os.path.abspath(__file__))
IMP = '''import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./MultiClock.bend as Ck
import ./MultiCruBelt.bend as Be
import ./MultiDuoFill.bend as Fi
import ./MultiDuoRounds.bend as Fe
import ./MultiLoop.bend as Lo
import ./MultiOne.bend as On
import ./MultiOutlet.bend as Ou
import ./MultiPairFeed.bend as Fd
import ./MultiPairLoop.bend as Lc
import ./MultiPairOne.bend as D
import ./MultiPairOrder.bend as Or
import ./MultiPairSteps.bend as Sd
import ./MultiPairTurnA.bend as Ta1
import ./MultiPairTurnB.bend as Tb1
import ./MultiPress.bend as Pr
import ./MultiRows.bend as Ro
import ./MultiTick.bend as Tk
import ./PyraCredit.bend as Cr
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOrder.bend as Po
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Rate.bend as R
import ./Timing.bend as T
'''
DEFS = '''@def C = +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +q: Nat, +V: Nat, +top: Nat, +ew: Nat, +gn: Nat, +gp: Nat
@def CA = tm, late, na, nb, nm, rs, ro, N, D, q, V, top, ew, gn, gp
@def H = +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{})), +okN: Fe.Rises(rs), +iI: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jI: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +okO: M.Yes(Ro.pages(~Ro.fair, ro, ro)), +iO: M.Yes(Ta.at(ro, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +jO: {Ta.wait(ro, Ta.Ix{0n, 0n}) == 0n : Nat}, +fq: T.Le(q, Nat.mul(1n+gp, ew)), +fg: T.Le(Nat.mul(1n+gp, ew), q), +fn: T.Le(N, Nat.mul(gn, ew)), +nu: Nums(N, D, q, V, top)
@def HA = okI, okN, iI, jI, okO, iO, jO, fq, fg, fn, nu
@def ID = a0: Nat, p0: U32, t0: Nat, a1: Nat, p1: U32, t1: Nat, O: On.Bt, Q: On.Bt, C: On.Bt, z: Nat, rest: +List<Nat>, lag: Nat, ca: Nat, ra: Nat, cb: Nat, rb: Nat, level: Nat
@def IDA = a0, p0, t0, a1, p1, t1, O, Q, C, z, rest, lag, ca, ra, cb, rb, level
@def SC = +came: Bool, +g: Nat, +clock: Nat, +warm: Bool, +a0: Nat, +p0: U32, +t0: Nat, +a1: Nat, +p1: U32, +t1: Nat, +O: On.Bt, +Q: On.Bt, +b: Li.Pos, +low: U32, +n: Nat, +z: Nat, +rest: +List<Nat>, +lag: Nat, +ca: Nat, +ra: Nat, +cb: Nat, +rb: Nat, +level: Nat
@def SCA = came, g, clock, warm, a0, p0, t0, a1, p1, t1, O, Q, b, low, n, z, rest, lag, ca, ra, cb, rb, level
@def T = B.tick_of(B.later(clock), warm)
@def KT = D.Kt{a0, p0, t0}, D.Kt{a1, p1, t1}
@def PT = D.parts(tm, late, na, nb)
@def LV = Nat.min(Fe.level_of(x), 5n)
@def R1 = M.wake(Fe.woke(Fe.went(x), n), 6n, rest)
@def U0 = Id{a0, p0, t0, a1, p1, t1, O, Q, On.Bt{b, low, n}, z, rest, lag, ca, ra, cb, rb, level}
@def TICK = G.tick(plant(tm, late, na, nb, nm, came), G.State{D.cells(@KT, O, Q, On.Bt{b, low, n}, z), 0n <> (1n <> rest), [level], clock, warm, False{}})
@def WF = D.work(@KT, O, Q, Fe.belt_of(x), z, Nil{}, 0n <> (1n <> @R1), 0n)
@def RUN = G.run(40n, @PT, @T, @WF)
@def DONE = G.close(G.Pour{[@LV], @RUN}, B.later(clock), False{})
@def E0 = Cr.credit(level, g, q, ew)
@def OW = Tk.owes(Tk.lev(@TICK), gn, gp, came, g)
@def ZZ = Cr.credit(@LV, Tk.owes(@LV, gn, gp, came, g), q, ew)
@def WT = Nat.add(Nat.mul(1n+ca, D), Nat.mul(1n+cb, D))
'''
PLAIN = lambda s: s.replace('+', '')
cn = ['Tu.Of{4n}', 'Tu.Of{5n}', 'Tu.Of{6n}', 'Tu.Of{0n}', 'Tu.Of{1n}', 'Tu.Past{10n}']; va = [f'Po.awake(n{i})' for i in (4, 5, 6)] + ['0n'] * 3
SL = 'Nat.add(Po.slept(n4), Nat.add(Po.slept(n5), Po.slept(n6)))'; d3 = '+n4: Nat, +n5: Nat, +n6: Nat'; a3 = 'n4, n5, n6'; BK = 'List.reverse.go(&2, Nat, ds, Nil{})'
opn = ''.join(f'  (c{i}, r{i}) = {"or" if not i else f"r{i-1}"}\n' for i in range(6))
GO = 'G.fill.go(6n, @PT, @T, Some{6n}, Game.South{}, 7n, 1n, 1n, G.Fill{Nat.add(M.ones(came), level), 0n, D.work(@KT, O, Q, On.Bt{b, low, n}, C0, 0n <> (1n <> rest), 0n)})'.replace('C0', 'z, Nil{}')
GR = lambda td: f'G.Fill{{Fe.level_of(x), Fe.count_of(x), D.work(@KT, O, Q, Fe.belt_of(x), z, Nil{{}}, {td}, 0n)}}'
tick = IMP + '''
# A whole tick of the 6x4 with two multi-presses (MultiPairOne.bend): coal may come,
# each press has its turn, then the belts. Here the state between two ticks and the
# feed. Written by explore/multi/gen_pair_tick.py and fill.py.

# ---- What the numbers must be ----

def Nums(+N: Nat, +D: Nat, +q: Nat, +V: Nat, +top: Nat) -> Data:
  M.Both(T.Le(N, Nat.mul(2n, D)), M.Both(T.Le(N, q), M.Both(T.Le(Nat.mul(5n, N), q), M.Both(T.Le(Nat.mul(15n, N), Nat.mul(5n, q)), M.Both(T.Le(Nat.add(top, Nat.add(N, Nat.mul(15n, N))), Nat.add(Nat.mul(45n, q), 0n)),
    M.Both(T.Le(Nat.mul(3n, q), Nat.mul(30n, D)), M.Both(T.Le(Nat.mul(30n, D), Nat.mul(2n, V)), T.Le(Nat.add(Nat.mul(22n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(60n, D), 0n))), top))))))))

''' + DEFS + '''
# ---- The state between two ticks ----

# ca, ra of press A, cb, rb of B: its craft ends within 1 + c ticks of work and not in
# the next r of them.
type Id is Data:
  Id{@ID}

def state_of(u: Id, clock: Nat, warm: Bool) -> G.State:
  match u:
    case Id{@IDA}:
      G.State{D.cells(@KT, O, Q, C, z), 0n <> (1n <> rest), [level], clock, warm, False{}}

def lag_of(u: Id) -> Nat:
  match u:
    case Id{@IDA}:
      lag

def left_of(u: Id, +D: Nat) -> Nat:
  match u:
    case Id{@IDA}:
      @WT

def out_of(u: Id) -> Nat:
  match u:
    case Id{@IDA}:
      Nat.add(Lo.held(O), Lo.held(Q))

# The invariant between two ticks. g: what the supply owes.
def Quiet(u: Id, @C, +g: Nat) -> Data:
  match u:
    case Id{''' + ', '.join('+' + x for x in 'a0, p0, t0, a1, p1, t1, O, Q, C, z, rest, lag, ca, ra, cb, rb, level'.split(', ')) + '''}:
      M.Both(Be.In_b(C, rs, N, q, 0n, @E0, @WT, lag, Nat.add(a0, a1), 0n), M.Both(M.Both(T.Le(a0, 20n), T.Le(a1, 20n)), M.Both(M.Both(Ou.Out_b(O, ro, ra, 0n), Ou.Out_b(Q, ro, rb, 0n)),
        M.Both(M.Both(M.Both(Ck.Wound(tm, 1n+ca, ra, p0), T.Le(1n+ca, 30n)), M.Both(Ck.Wound(tm, 1n+cb, rb, p1), T.Le(1n+cb, 30n))), M.Both(Or.Ord(Nil{}, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(C)), M.Both(T.Le(lag, top), T.Le(@E0, Nat.mul(5n, q))))))))

def plant(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +nm: Nat, +came: Bool) -> G.Plant:
  G.Plant{@PT, [G.Feed{Some{6n}, Game.South{}, 7n, 1n, R.Rate{M.ones(came), 0n}}], nm}

# The books of a tick.
def Books(+u: Id, +u2: Id, +sold: Nat, +N: Nat, +D: Nat, +V: Nat) -> Data:
  T.Le(Nat.add(Nat.add(lag_of(u), N), Nat.add(Nat.mul(out_of(u), V), left_of(u2, D))), Nat.add(lag_of(u2), Nat.add(left_of(u, D), Nat.mul(Nat.add(sold, out_of(u2)), V))))

@def TKU = G.tick(plant(tm, late, na, nb, nm, came), state_of(u, clock, warm))
def Next(@C, +came: Bool, +u: Id, +clock: Nat, +warm: Bool, +g: Nat) -> Data:
  Sigma<&2, &2, Id, u2 => Sigma<&2, &2, Nat, sold => M.Both({@TKU == G.After{state_of(u2, B.later(clock), True{}), sold} : G.After},
    M.Both(Quiet(u2, @CA, Tk.owes(Tk.lev(@TKU), gn, gp, came, g)), Books(u, u2, sold, N, D, V)))>>

# ---- The order ----

def wake_past(w: Bool, +i: Nat, +rest: +List<Nat>) -> {M.wake(w, i, 0n <> (1n <> rest)) == 0n <> (1n <> M.wake(w, i, rest)) : +List<Nat>}:
  match w:
    case True{}:
      {==}
    case False{}:
      {==}

def ord_fed(x: Fe.Fr, +rs: +List<Ta.Page>, +wt: Nat, +level: Nat, +b: Li.Pos, +low: U32, +n: Nat, +rest: +List<Nat>, +n4: Nat, +n5: Nat, w: Fe.Went(rs, wt, level, b, low, n, x), or: Or.Ord(Nil{}, rest, n4, n5, n)) -> Or.Ord(Nil{}, @R1, n4, n5, Lo.nap(Fe.belt_of(x))):
  match x:
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 0n}:
      (e, st) = w
      (e1, r1) = e
      (e2, r2) = r1
      (e3, e4) = r2
      %Equal.sym(Nat, n2, n, e4) : Or.Ord(Nil{}, rest, n4, n5, _)
      or
    case Fe.Fr{+lv, +count, +b2, +low2, +n2, 1n++k}:
      (e, st) = w
      (e1, r1) = e
      (cs, r2) = r1
      (kk, e4) = r2
      %Equal.sym(Nat, n2, 0n, e4) : Or.Ord(Nil{}, M.wake(Nat.is_eq(n, 60n), 6n, rest), n4, n5, _)
      Or.ord_wake_6(Nil{}, rest, n4, n5, n, or)

''' + f'''def room_back(+ds: +List<Nat>, +s: Nat, +h: Po.Room(ds, Nil{{}}, s, 6n)) -> Po.Room(Nil{{}}, {BK}, s, 6n):
  %Equal.sym(Nat, Tu.tally({BK}, Tu.Each{{}}), Nat.add(Tu.tally(ds, Tu.Each{{}}), 0n), Tk.tally_back(ds, Tu.Each{{}})) : T.Le(Nat.add(0n, Nat.add(_, s)), 6n)
  +l = {{Tu.tally(ds, Tu.Each{{}}) : Nat}}
  @lin{{{{ 0 + ((l + 0) + s) <= 6 ||| l + (0 + s) <= 6 :: h ||| l := Tu.tally(ds, Tu.Each{{}}) }}}}

def ord_back(+ds: +List<Nat>, {d3}, or: Or.Ord(ds, Nil{{}}, {a3})) -> Or.Ord(Nil{{}}, {BK}, {a3}):
{opn}  ''' + '('.join([''] + [f'Equal.trans(Nat, Tu.tally({BK}, {m}), Nat.add(Tu.tally(ds, {m}), 0n), {v}, Tk.tally_back(ds, {m}), c{i}), ' for i, (m, v) in enumerate(zip(cn, va))]) + f'room_back(ds, {SL}, r5)' + ')' * 6 + f'''

def few_room(+l: Nat, +s: Nat, +h: T.Le(Nat.add(0n, Nat.add(l, s)), 6n)) -> T.Le(l, 38n):
  @lin{{{{ l <= 38 ||| 0 + (l + s) <= 6 :: h }}}}

def few_left(+rest: +List<Nat>, {d3}, or: Or.Ord(Nil{{}}, rest, {a3})) -> T.Le(Tu.tally(rest, Tu.Each{{}}), 38n):
{opn}  few_room(Tu.tally(rest, Tu.Each{{}}), {SL}, r5)

# ---- The feed ----

# The whole tick is the feed, the turns and the loop.
def tick_is(@C, @SC, +x: Fe.Fr, +h: {{{GO} == {GR("M.wake(Fe.woke(Fe.went(x), n), 6n, 0n <> (1n <> rest))")} : G.Fill}}) -> {{@TICK == @DONE : G.After}}:
  %Equal.sym(G.Fill, {GO}, {GR("M.wake(Fe.woke(Fe.went(x), n), 6n, 0n <> (1n <> rest))")}, h) :
    {{G.close(G.ran(@PT, @T, G.absorb(G.capped(1n, _), G.Pour{{Nil{{}}, D.work(@KT, O, Q, On.Bt{{b, low, n}}, z, Nil{{}}, 0n <> (1n <> rest), 0n)}})), B.later(clock), False{{}}) == @DONE : G.After}}
  %Equal.sym(+List<Nat>, M.wake(Fe.woke(Fe.went(x), n), 6n, 0n <> (1n <> rest)), 0n <> (1n <> @R1), wake_past(Fe.woke(Fe.went(x), n), 6n, rest)) :
    {{G.close(G.ran(@PT, @T, G.absorb(G.capped(1n, {GR("_")}), G.Pour{{Nil{{}}, D.work(@KT, O, Q, On.Bt{{b, low, n}}, z, Nil{{}}, 0n <> (1n <> rest), 0n)}})), B.later(clock), False{{}}) == @DONE : G.After}}
  {{==}}

def lev_is(@C, @SC, +x: Fe.Fr, +h: {{@TICK == @DONE : G.After}}) -> {{Tk.lev(@TICK) == @LV : Nat}}:
  %Equal.sym(G.After, @TICK, @DONE, h) : {{Tk.lev(_) == @LV : Nat}}
  Tk.lev_eq(@RUN, @LV, B.later(clock))

# What the feed leaves for the belt: PyraIn.In again, with the new debt.
def owed(x: Fe.Fr, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +g: Nat, +came: Bool, +W: Nat, +lag: Nat, +a: Nat, +rest2: +List<Nat>, i: Fi.In_of(x, rs, N, q, 0n, ew, gn, gp, g, came, W, lag, a), +e: {{Tu.tally(rest2, Tu.Of{{6n}}) == Po.awake(Lo.nap(Fe.belt_of(x))) : Nat}}) ->
    M.Both(Be.In_b(Fe.belt_of(x), rs, N, q, 0n, @ZZ, W, lag, a, Tu.tally(rest2, Tu.Of{{6n}})), T.Le(@ZZ, Nat.mul(5n, q))):
  match x:
    case Fe.Fr{{+lv, +count, +b2, +low2, +n2, +k}}:
      (i1, i2) = i
      (Be.in_as(On.Bt{{b2, low2, n2}}, rs, N, q, 0n, Cr.credit(Nat.min(lv, 5n), Cr.acct(lv, gn, gp, came, g), q, ew), W, lag, a, Po.awake(n2), Tu.tally(rest2, Tu.Of{{6n}}), Equal.sym(Nat, Tu.tally(rest2, Tu.Of{{6n}}), Po.awake(n2), e), i1), i2)
'''
tick = tick.replace('@ID}', '@ID}').replace('case Id{@IDA}', 'case Id{@IDA}')

# ---- MultiPairNext ----
MINE = 'Nums Id state_of lag_of left_of out_of Quiet plant Books Next few_left ord_back tick_is lev_is owed ord_fed'.split()
def q(t):
    for m in MINE: t = re.sub(rf'(?<![\w.]){m}(?=[({{])', f'Tc.{m}', t)
    return re.sub(r'(?<=[: ])Id(?=[,)])', 'Tc.Id', t)
common = [x for x in duo if 'def turned(ds' in x][0]
turned = common[common.index('def turned('):common.index('# The books: the ways out')]
books = common[common.index('def books('):common.index('def quiet_as(')]
def PV(n, w): return f'+a{n}: Nat, +p{n}: U32, +t{n}: Nat, +{w}{n}: On.Bt, +rest{n}: +List<Nat>, +lag{n}: Nat, +c{n}: Nat, +r{n}: Nat'
def PA(n, w): return f'a{n}, p{n}, t{n}, {w}{n}, rest{n}, lag{n}, c{n}, r{n}'
def FA(n, w, l, old, c): return f'+wd{n}: M.Both(Ck.Wound(tm, 1n+c{n}, r{n}, p{n}), T.Le(1n+c{n}, 30n)), +bk{n}: T.Le(Nat.add({l}, Nat.add(Nat.mul(Lo.held({old}), V), Nat.mul(1n+c{n}, D))), Nat.add(lag{n}, Nat.add(Nat.mul(1n+{c}, D), Nat.mul(Lo.held({w}{n}), V))))'
BX = 'Fe.belt_of(x)'
CB = 'tm, late, na, nb, @T, rs, ro, N, D, q, V, 0n, @ZZ, top'
SAA = f'a0, p0, t0, a1, p1, t1, Q, {BX}, O, z, Nil{{}}, @R1, Nat.add(lag, N), Nat.mul(1n+cb, D), ca, ra'
SBA = f'a1, p1, t1, a2, p2, t2, O2, {BX}, Q, z, [0n], rest2, lag2, Nat.mul(1n+c2, D), cb, rb'
fine = lambda n: f'''      (+v{n}, f1) = f
      (+i{n}, f2) = f1
      (+o{n}, f3) = f2
      (+w{n}, f4) = f3
      (cc, f5) = f4
      (+c30{n}, aa) = cc
      (+or{n}, f6) = f5
      (ll, bk{n}) = f6
      (+la{n}, +lb{n}) = ll
      +a20{n} = {{aa : T.Le(a{n}, 20n)}}
'''
def nums(ind): return ''.join(f'{ind}({a}, {b}) = {c}\n' for a, b, c in [('+n1', 'u1', 'nu'), ('+n2', 'u2', 'u1'), ('+n3', 'u3', 'u2'), ('+n4', 'u4', 'u3'), ('+n5', 'u5', 'u4'), ('+n6', 'u6', 'u5'), ('+n7', 'n8', 'u6')])
NX = 'Next(@CA, came, @U0, clock, warm, g)'
IN = lambda W, lag, a, td: f'Be.In_b({BX}, rs, N, q, 0n, @ZZ, {W}, {lag}, {a}, Tu.tally({td}, Tu.Of{{6n}}))'
END_ = f'Fd.End_6(6n, tm, late, na, nb, @T, @KT, O, Q, z, Nil{{}}, 0n <> (1n <> rest), 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, wt)'
nxt = IMP.replace('import ./MultiPairTurnA.bend as Ta1\n', 'import ./MultiPairTick.bend as Tc\nimport ./MultiPairTurnA.bend as Ta1\n') + '\n# From the state before a tick to the one after it: the 6x4 with two multi-presses.\n# Written by explore/multi/gen_pair_tick.py.\n\n' + q(DEFS + f'''@def NX = {NX}
@def TH = +x: Fe.Fr, +th: {{@TICK == @DONE : G.After}}, +e5: T.Le(@ZZ, Nat.mul(5n, q))
@def THA = x, th, e5
@def BACK = {BK}
@def ID4 = Id{{a4, p2, t2, a5, p3, t3, O4, Q4, C4, z4, @BACK, lag3, c2, r2, c3, r3, @LV}}
@def PA = {PV(2, 'O')}
@def PAA = {PA(2, 'O')}
@def PB = {PV(3, 'Q')}
@def PBA = {PA(3, 'Q')}
@def FA = {FA(2, 'O', 'Nat.add(lag, N)', 'O', 'ca')}
@def FAA = wd2, bk2
@def FB = {FA(3, 'Q', 'lag2', 'Q', 'cb')}
@def FBA = wd3, bk3
@def LCA = tm, late, na, nb, @T, rs, ro, N, q, 0n, @ZZ, Nat.add(Nat.mul(1n+c2, D), Nat.mul(1n+c3, D)), lag3, r2, r3, top, 15n, p2, t2, p3, t3, Nat.add(Lo.held(O2), Lo.held(Q3))
@def VIA = Sd.visit(tm, late, na, nb, @T, 0n, D.work(@KT, O, Q, {BX}, z, Nil{{}}, 1n <> @R1, 0n))
@def AFA = D.work(D.Kt{{a2, p2, t2}}, D.Kt{{a1, p1, t1}}, O2, Q, {BX}, z, [0n], 1n <> rest2, 0n)
@def VIB = Sd.visit(tm, late, na, nb, @T, 1n, D.work(D.Kt{{a2, p2, t2}}, D.Kt{{a1, p1, t1}}, O2, Q, {BX}, z, [0n], rest2, 0n))
@def AFB = D.work(D.Kt{{a2, p2, t2}}, D.Kt{{a3, p3, t3}}, O2, Q3, {BX}, z, [1n, 0n], rest3, 0n)
@def RN = G.run(38n, @PT, @T, @AFB)
@def WV = D.work(D.Kt{{a4, p2, t2}}, D.Kt{{a5, p3, t3}}, O4, Q4, C4, z4, Lc.tail2(ds), Nil{{}}, sold)

{turned}{books}def quiet_as(+u: Tc.Id, @C, +g: Nat, +h: Nat, +e: {{g == h : Nat}}, y: Quiet(u, @CA, g)) -> Quiet(u, @CA, h):
  %e : Quiet(u, @CA, _)
  y

def out_as(x: On.Bt, +ro: +List<Ta.Page>, +R: Nat, +u: Nat, +v: Nat, +e: {{u == v : Nat}}, i: Ou.Out_b(x, ro, R, u)) -> Ou.Out_b(x, ro, R, v):
  %e : Ou.Out_b(x, ro, R, _)
  i

def sum_le(+a: Nat, +b: Nat, +e: {{a == b : Nat}}) -> T.Le(b, a):
  A.le_of_eq(b, a, Equal.sym(Nat, a, b, e))

# What the tick leaves when the loop is over.
def closed(+a4: Nat, +p2: U32, +t2: Nat, +a5: Nat, +p3: U32, +t3: Nat, +O4: On.Bt, +Q4: On.Bt, +C4: On.Bt, +z4: Nat, +ds: +List<Nat>, +lag3: Nat, +c2: Nat, +r2: Nat, +c3: Nat, +r3: Nat, +lv: Nat, +sold: Nat, +clock: Nat) ->
    {{G.close(G.Pour{{[lv], @WV}}, clock, False{{}}) == G.After{{state_of(Id{{a4, p2, t2, a5, p3, t3, O4, Q4, C4, z4, @BACK, lag3, c2, r2, c3, r3, lv}}, clock, True{{}}), sold}} : G.After}}:
  %Equal.sym(+List<Nat>, List.reverse.go(&2, Nat, Lc.tail2(ds), Nil{{}}), 0n <> (1n <> @BACK), turned(ds, Nil{{}})) :
    {{G.After{{G.State{{D.cells(D.Kt{{a4, p2, t2}}, D.Kt{{a5, p3, t3}}, O4, Q4, C4, z4), _, [lv], clock, True{{}}, False{{}}}}, sold}} == G.After{{state_of(Id{{a4, p2, t2, a5, p3, t3, O4, Q4, C4, z4, @BACK, lag3, c2, r2, c3, r3, lv}}, clock, True{{}}), sold}} : G.After}}
  {{==}}

# After the loop: the state of the next tick.
def ends(v: Lc.St, @C, @SC, @TH, @PA, @FA, @PB, @FB, +lt: T.Le(lag3, top), +rn: {{@RUN == @RN : G.Work}}, +ye: {{@RN == Lc.work_st(v, p2, t2, p3, t3) : G.Work}}, +td: {{Lc.todo_of(v) == Nil{{}} : +List<Nat>}}, inv: Lc.Inv(v, @LCA)) -> @NX:
  match v:
    case Lc.St{{+a4, +a5, +O4, +Q4, +C4, +z4, +ds, Con{{+i, +more}}, +sold}}:
      Empty.absurd(@NX, Tk.con_nil(i, more, td))
    case Lc.St{{+a4, +a5, +O4, +Q4, +C4, +z4, +ds, Nil{{}}, +sold}}:
      (w4, r9) = inv
      (w5, r10) = r9
      (i6, r11) = r10
      (caps, r12) = r11
      (or, +sm) = r12
      +eq = {{Equal.trans(G.After, @TICK, G.close(G.Pour{{[@LV], @WV}}, B.later(clock), False{{}}), G.After{{state_of(@ID4, B.later(clock), True{{}}), sold}},
        (%Equal.trans(G.Work, @RUN, @RN, @WV, rn, ye) : {{@TICK == G.close(G.Pour{{[@LV], _}}, B.later(clock), False{{}}) : G.After}}; th),
        closed(a4, p2, t2, a5, p3, t3, O4, Q4, C4, z4, ds, lag3, c2, r2, c3, r3, @LV, sold, B.later(clock))) : {{@TICK == G.After{{state_of(@ID4, B.later(clock), True{{}}), sold}} : G.After}}}}
      (@ID4, (sold, (eq,
        (quiet_as(@ID4, @CA, Tk.owes(@LV, gn, gp, came, g), @OW, Equal.cong(Nat, Nat, m => Tk.owes(m, gn, gp, came, g), @LV, Tk.lev(@TICK), Equal.sym(Nat, Tk.lev(@TICK), @LV, lev_is(@CA, @SCA, x, th))),
            (i6, (caps, ((w4, w5), ((wd2, wd3), (ord_back(ds, Lo.nap(O4), Lo.nap(Q4), Lo.nap(C4), or), (lt, e5))))))),
          books(Nat.add(lag, N), lag2, lag3, Lo.held(O), Lo.held(Q), V, Nat.mul(1n+c2, D), Nat.mul(1n+c3, D), Nat.mul(1n+ca, D), Nat.mul(1n+cb, D), Lo.held(O2), Lo.held(Q3), Nat.add(sold, Nat.add(Lo.held(O4), Lo.held(Q4))),
            sum_le(Nat.add(sold, Nat.add(Lo.held(O4), Lo.held(Q4))), Nat.add(Lo.held(O2), Lo.held(Q3)), sm), bk2, bk3)))))

def after_loop(@C, @SC, @TH, @PA, @FA, @PB, @FB, +lt: T.Le(lag3, top), +va: {{@VIA == @AFA : G.Work}}, +vb: {{@VIB == @AFB : G.Work}}, lo: Lc.End(38n, @LCA, Lc.St{{a2, a3, O2, Q3, {BX}, z, Nil{{}}, rest3, 0n}})) -> @NX:
  (+v, r) = lo
  (+ye, r8) = r
  (inv, td) = r8
  ends(v, @CA, @SCA, @THA, @PAA, @FAA, @PBA, @FBA, lt,
    Equal.trans(G.Work, @RUN, G.run(39n, @PT, @T, @AFA), @RN, Equal.cong(G.Work, G.Work, w => G.run(39n, @PT, @T, w), @VIA, @AFA, va), Equal.cong(G.Work, G.Work, w => G.run(38n, @PT, @T, w), @VIB, @AFB, vb)), ye, td, inv)

# After B's turn.
@def OR2 = Or.Ord(Nil{{}}, rest2, Lo.nap(O2), Lo.nap(Q), Lo.nap({BX}))
def after_b(v: Tb1.Nw, @C, @H, @SC, @TH, @PA, @FA, +cap2: T.Le(a2, 20n), +way2: Ou.Out_b(O2, ro, r2, Tu.tally(rest2, Tu.Of{{4n}})), +or2: @OR2, +va: {{@VIA == @AFA : G.Work}}, f: Tb1.Fine(v, {CB}, top, {SBA})) -> @NX:
  match v:
    case Tb1.Nw{{+a3, +p3, +t3, +Q3, +rest3, +lag3, +c3, +r3}}:
{nums("      ")}{fine(3)}      +w4 = {{out_as(O2, ro, r2, Tu.tally(rest2, Tu.Of{{4n}}), Tu.tally(rest3, Tu.Of{{4n}}), Equal.trans(Nat, Tu.tally(rest2, Tu.Of{{4n}}), Po.awake(Lo.nap(O2)), Tu.tally(rest3, Tu.Of{{4n}}), Or.of_4(Nil{{}}, rest2, Lo.nap(O2), Lo.nap(Q), Lo.nap({BX}), {{==}}, or2),
        Equal.sym(Nat, Tu.tally(rest3, Tu.Of{{4n}}), Po.awake(Lo.nap(O2)), Or.of_4(Nil{{}}, rest3, Lo.nap(O2), Lo.nap(Q3), Lo.nap({BX}), {{==}}, or3))), way2) : Ou.Out_b(O2, ro, r2, Tu.tally(rest3, Tu.Of{{4n}}))}}
      after_loop(@CA, @SCA, @THA, @PAA, @FAA, @PBA, (w3, c303), bk3, la3, va, v3,
        Lc.loop(38n, @LCA, okI, iI, jI, okO, iO, jO, Tk.more_top(lag3, top, N, la3), e5, n4, n5, Lc.St{{a2, a3, O2, Q3, {BX}, z, Nil{{}}, rest3, 0n}},
          (w4, (o3, (i3, ((cap2, a203), (or3, {{==}}))))), few_left(rest3, Lo.nap(O2), Lo.nap(Q3), Lo.nap({BX}), or3)))

def after_b.of(@C, @H, @SC, @TH, @PA, @FA, +cap2: T.Le(a2, 20n), +way2: Ou.Out_b(O2, ro, r2, Tu.tally(rest2, Tu.Of{{4n}})), +or2: @OR2, +va: {{@VIA == @AFA : G.Work}}, tu: Tb1.Turn({CB}, top, {SBA})) -> @NX:
  (v, f) = tu
  after_b(v, @CA, @HA, @SCA, @THA, @PAA, @FAA, cap2, way2, or2, va, f)

def cold_less(on: Bool, +l: Nat, +l2: Nat, +top: Nat, +h: T.Le(l2, l), +c: Pr.Cold(on, l, top)) -> Pr.Cold(on, l2, top):
  match on:
    case True{{}}:
      Unit{{}}
    case False{{}}:
      A.le_trans(l2, l, top, h, c)

# What press B brings to its turn.
@def QB = +cap1: T.Le(a1, 20n), +oq: Ou.Out_b(Q, ro, rb, 0n), +wb: Ck.Wound(tm, 1n+cb, rb, p1), +cb30: T.Le(1n+cb, 30n)
@def QBA = cap1, oq, wb, cb30
@def COLD = +cold: Pr.Cold(Pr.power(late, @T), Nat.add(lag, N), top)
# After A's turn it is B's.
def after_a(v: Ta1.Nw, @C, @H, @SC, @TH, @QB, @COLD, f: Ta1.Fine(v, {CB}, Nat.add(top, D), {SAA})) -> @NX:
  match v:
    case Ta1.Nw{{+a2, +p2, +t2, +O2, +rest2, +lag2, +c2, +r2}}:
{nums("      ")}{fine(2)}      after_b.of(@CA, @HA, @SCA, @THA, @PAA, (w2, c302), bk2, a202, o2, or2, v2,
        Tb1.press({CB}, top, okO, iO, jO, e5, n6, n7, n8, A.le_refl(top), {SBA},
          i2, oq, wb, cb30, cap1, or2, @lin{{{{ lag2 <= D + top ||| lag2 <= top + D :: la2 }}}}, a202, A.mul_le_mul_r(1n+c2, 30n, D, c302), cold_less(Pr.power(late, @T), Nat.add(lag, N), lag2, top, lb2, cold)))

def after_a.of(@C, @H, @SC, @TH, @QB, @COLD, tu: Ta1.Turn({CB}, Nat.add(top, D), {SAA})) -> @NX:
  (v, f) = tu
  after_a(v, @CA, @HA, @SCA, @THA, @QBA, cold, f)

# A's turn after the feed.
@def QA = +cap0: T.Le(a0, 20n), +oo: Ou.Out_b(O, ro, ra, 0n), +wa: Ck.Wound(tm, 1n+ca, ra, p0), +ca30: T.Le(1n+ca, 30n)
@def QAA = cap0, oo, wa, ca30
@def LAST = @QA, @QB, +lt: T.Le(lag, top), @COLD
@def LASTA = @QAA, @QBA, lt, cold
def turn_a(@C, @H, @SC, @TH, @LAST, +or: Or.Ord(Nil{{}}, @R1, Lo.nap(O), Lo.nap(Q), Lo.nap({BX})), +i: {IN("@WT", "Nat.add(lag, N)", "Nat.add(a0, a1)", "@R1")}) -> @NX:
{nums("  ")}  after_a.of(@CA, @HA, @SCA, @THA, @QBA, cold,
    Ta1.press({CB}, Nat.add(top, D), okO, iO, jO, e5, n6, n7, n8, A.le_add_r(top, D), {SAA},
      i, oo, wa, ca30, cap0, or, @lin{{{{ lag + N <= D + (top + D) ||| lag <= top :: lt ||| N <= 2 * D :: n1 }}}}, cap1, A.mul_le_mul_r(1n+cb, 30n, D, cb30), cold))

def turn_a.of(@C, @H, @SC, +x: Fe.Fr, +th: {{@TICK == @DONE : G.After}}, @LAST, +or: Or.Ord(Nil{{}}, @R1, Lo.nap(O), Lo.nap(Q), Lo.nap({BX})), i: M.Both({IN("@WT", "Nat.add(lag, N)", "Nat.add(a0, a1)", "@R1")}, T.Le(@ZZ, Nat.mul(5n, q)))) -> @NX:
  (i1, e5) = i
  turn_a(@CA, @HA, @SCA, @THA, @LASTA, or, i1)

# ---- The feed ----

@def IW = +ow: T.Le(@OW, gp), +ee: T.Le(@E0, Nat.mul(5n, q)), +wt: Nat, +kw: Ta.K(rs, b, low, wt), +iw: Su.Item(N, q, 0n, @E0, @WT, Nat.add(a0, a1), Li.count(b), lag, wt, 0n), +dw: In.Dry(b, low, n)
@def IWA = ow, ee, wt, kw, iw, dw
def fed(@C, @H, @SC, +x: Fe.Fr, +th: {{@TICK == @DONE : G.After}}, @LAST, +or: Or.Ord(Nil{{}}, rest, Lo.nap(O), Lo.nap(Q), n), @IW, +wn: Fe.Went(rs, wt, Nat.add(M.ones(came), level), b, low, n, x)) -> @NX:
{nums("  ")}  +or2 = {{ord_fed(x, rs, wt, Nat.add(M.ones(came), level), b, low, n, rest, Lo.nap(O), Lo.nap(Q), wn, or) : Or.Ord(Nil{{}}, @R1, Lo.nap(O), Lo.nap(Q), Lo.nap({BX}))}}
  +ow2 = {{(%lev_is(@CA, @SCA, x, th) : T.Le(Tk.owes(_, gn, gp, came, g), gp); ow) : T.Le(Tk.owes(@LV, gn, gp, came, g), gp)}}
  turn_a.of(@CA, @HA, @SCA, x, th, @LASTA, or2,
    owed(x, rs, N, q, ew, gn, gp, g, came, @WT, Nat.add(lag, N), Nat.add(a0, a1), @R1,
      Fi.fill_in(x, rs, On.quick(), 15n, okI, iI, jI, gn, gp, g, q, ew, N, fq, fg, fn, n2, n3, n4, 0n, @WT, Nat.add(a0, a1), lag, level, came, b, low, n, ow2, ee, wt, kw, iw, dw, wn), Or.of_6(Nil{{}}, @R1, Lo.nap(O), Lo.nap(Q), Lo.nap({BX}), {{==}}, or2)))

def poured(@C, @H, @SC, @LAST, +or: Or.Ord(Nil{{}}, rest, Lo.nap(O), Lo.nap(Q), n), @IW, fr: {END_}) -> @NX:
  (+x, r) = fr
  (+h, wn) = r
  fed(@CA, @HA, @SCA, x, tick_is(@CA, @SCA, x, h), @LASTA, or, @IWA, wn)

# THE NEXT TICK, whatever arrives. ow: the supply keeps its guarantee.
def next_b(@C, @H, @SC, +ow: T.Le(@OW, gp), @COLD, qu: Quiet(@U0, @CA, g)) -> @NX:
  (i, q1) = qu
  (+wt, i1) = i
  (+kw, i2) = i1
  (+iw, dw) = i2
  (cps, q2) = q1
  (+cap0, +cap1) = cps
  (ws, q3) = q2
  (+oo, +oq) = ws
  (wds, q4) = q3
  (wd0, wd1) = wds
  (+wa, +ca30) = wd0
  (+wb, +cb30) = wd1
  (+or, q5) = q4
  (+lt, ee) = q5
  poured(@CA, @HA, @SCA, @LASTA, or, @IWA,
    Fd.rounds_6.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, na, nb, @T, @KT, O, Q, z, Nil{{}}, 0n <> (1n <> rest), 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, On.quick(), 15n, okI, okN, wt, kw, Tk.enough(b), {{==}}))

def next(u: Tc.Id, @C, @H, +came: Bool, +clock: Nat, +warm: Bool, +g: Nat, +ow: T.Le(Tk.owes(Tk.lev(G.tick(plant(tm, late, na, nb, nm, came), state_of(u, clock, warm))), gn, gp, came, g), gp), +cold: Pr.Cold(Pr.power(late, @T), Nat.add(lag_of(u), N), top), qu: Quiet(u, @CA, g)) -> Next(@CA, came, u, clock, warm, g):
  match u:
    case Tc.Id{{+a0, +p0, +t0, +a1, +p1, +t1, +O, +Q, On.Bt{{+b, +low, +n}}, +z, +rest, +lag, +ca, +ra, +cb, +rb, +level}}:
      next_b(@CA, @HA, @SCA, ow, cold, qu)
''')
def last_plus(t): return re.sub(r'^( +)\((.*), \+(\w+)\) = ', r'\1(\2, \3) = ', t, flags=re.M)
if __name__ == '__main__':
    open(f'{H}/src/MultiPairTick.bend', 'w').write(tick)
    open(f'{H}/src/MultiPairNext.bend', 'w').write(last_plus(nxt))
