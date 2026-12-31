#!/usr/bin/env python3
"""Writes src/MultiDuoTick.bend: a whole tick of the 6x4 with two crucibles, up to their turns."""
import os
H = os.path.dirname(os.path.abspath(__file__))
F = {8: ('s', 0, 11, 0, 'South', 'S'), 9: ('c', 1, 12, 1, 'North', 'C'), 10: ('y', 2, 13, 3, 'North', 'Y')}
o = ['''import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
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

# A whole tick of the 6x4 with two crucibles (MultiDuoOne.bend): sand, coal and pyratite
# may come, each crucible has its turn, then the belts. Here the state between two ticks
# and the feeds. Written by explore/multi/gen_duo_tick.py and fill.py.

def Hop(+j: Nat, +f: Nat) -> Data:
  Sigma<&2, &2, Nat, i => M.Both(T.Le(A.pred(St.due(j, f)), St.due(i, Ct.e_on(f))), T.Le(1n+St.due(i, Ct.e_on(f)), St.due(j, f)))>

# One tick on, a way out is open one visit sooner.
def hop(j: Nat, f: Nat, +h1: T.Le(1n, St.due(j, f))) -> Hop(j, f):
  match j f:
    case 0n 0n:
      Empty.absurd(Hop(0n, 0n), M.clash(h1))
    case 1n++i 0n:
      +x = {Nat.mul(i, 5n) : Nat}
      (i, (@lin{{ 4 + (x + 0) <= x + 4 ||| x := Nat.mul(i, 5n) }}, @lin{{ 1 + (x + 4) <= 5 + (x + 0) ||| x := Nat.mul(i, 5n) }}))
    case +j 1n++e:
      +x = {Nat.mul(j, 5n) : Nat}
      +a = {A.add_succ(x, e) : {Nat.add(x, 1n+e) == 1n+Nat.add(x, e) : Nat}}
      (j, ((%Equal.sym(Nat, Nat.add(x, 1n+e), 1n+Nat.add(x, e), a) : T.Le(A.pred(_), Nat.add(x, e)); A.le_refl(Nat.add(x, e))), (%Equal.sym(Nat, Nat.add(x, 1n+e), 1n+Nat.add(x, e), a) : T.Le(1n+Nat.add(x, e), _); A.le_refl(1n+Nat.add(x, e)))))

# ---- What the numbers must be ----

def Per(+N: Nat, +D: Nat, +q: Nat, +Cq: Nat, +top: Nat, +m: Nat, +few: Nat) -> Data:
  M.Both(T.Le(N, q), M.Both(T.Le(Nat.mul(5n, N), q), M.Both(T.Le(Nat.mul(15n, N), Nat.mul(5n, q)), M.Both(T.Le(Nat.add(top, Nat.add(N, Nat.mul(15n, N))), Nat.add(Nat.mul(65n, q), Cq)), M.Both(T.Le(Nat.mul(m, q), Nat.mul(90n, D)), T.Le(Nat.add(Nat.mul(few, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(180n, D), Cq))), top))))))

def All(+N: Nat, +D: Nat, +V: Nat) -> Data:
  M.Both(T.Le(N, Nat.mul(2n, D)), T.Le(Nat.mul(90n, D), Nat.mul(8n, V)))
''']
def three(f, sep=', '): return sep.join(f(k, *F[k]) for k in F)
o.append(f'''@def C = +tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +nm: Nat, +rs: +List<Ta.Page>, +ro: +List<Ta.Page>, +N: Nat, +D: Nat, +V: Nat, +qs: Nat, +qc: Nat, +qy: Nat, +Cs: Nat, +Cc: Nat, +Cy: Nat, +top: Nat, {three(lambda k, v, i, *_: f"+ew{i}: Nat, +gn{i}: Nat, +gp{i}: Nat")}
@def CA = tm, late, na, nb, nm, rs, ro, N, D, V, qs, qc, qy, Cs, Cc, Cy, top, {three(lambda k, v, i, *_: f"ew{i}, gn{i}, gp{i}")}
@def H = +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{{}})), +okN: Fe.Rises(rs), +iI: M.Yes(Ta.at(rs, Ta.Ix{{0n, 0n}}, Li.P0{{}}, M.one())), +jI: {{Ta.wait(rs, Ta.Ix{{0n, 0n}}) == 0n : Nat}}, +okO: M.Yes(Ta.pages_fine(ro, ro, On.quick(), 15n, True{{}})), +iO: M.Yes(Ta.at(ro, Ta.Ix{{0n, 0n}}, Li.P0{{}}, M.one())), +jO: {{Ta.wait(ro, Ta.Ix{{0n, 0n}}) == 0n : Nat}}, +up: M.Yes(Qu.rises(ro, ro)), +al: All(N, D, V), +ps: Per(N, D, qs, Cs, top, 6n, 35n), +pc: Per(N, D, qc, Cc, top, 4n, 33n), +py: Per(N, D, qy, Cy, top, 1n, 30n), {three(lambda k, v, i, *_: f"+fi{i}: Ct.Fits(N, q{v}, ew{i}, gn{i}, gp{i})")}
@def HA = okI, okN, iI, jI, okO, iO, jO, up, al, ps, pc, py, fi0, fi1, fi2
''')
KV = lambda i: f's{i}: Nat, c{i}: Nat, k{i}: Nat, y{i}: Nat, p{i}: U32, t{i}: Nat'
IDV = f'{KV(0)}, {KV(1)}, O: On.Bt, Q: On.Bt, S: On.Bt, C: On.Bt, Y: On.Bt, z0: Nat, z1: Nat, z3: Nat, rest: +List<Nat>, lag: Nat, ga: Nat, ja: Nat, ra: Nat, gb: Nat, jb: Nat, rb: Nat, l0: Nat, l1: Nat, l2: Nat'
names = [x.split(':')[0] for x in IDV.split(', ')]
IDA = ', '.join(names); IDP = ', '.join('+' + n for n in names); SCP = ', '.join('+' + x for x in IDV.split(', '))
def idv(**kw): return 'Id{' + ', '.join(kw.get(n, n) for n in names) + '}'
def get(nm, ty, e, x=''): return f'def {nm}(u: Id{x}) -> {ty}:\n  match u:\n    case Id{{{IDA}}}:\n      {e}\n'
KS = lambda i: f'Cu.Kt{{s{i}, c{i}, k{i}, y{i}, p{i}, t{i}}}'
Z = 'z0, z1, z3'
o.append(f'''# ---- The state between two ticks ----

# ga, ja, ra of crucible A, gb, jb, rb of B: its craft ends within 1 + g ticks of work and
# not in the next r of them; its way out is open for sure in 5 j + f ticks.
type Id is Data:
  Id{{{IDV}}}

def state_of(u: Id, clock: Nat, warm: Bool) -> G.State:
  match u:
    case Id{{{IDA}}}:
      G.State{{D.cells({KS(0)}, {KS(1)}, O, Q, S, C, Y, {Z}), 0n <> (1n <> rest), [l0, l1, l2], clock, warm, False{{}}}}
''')
o += [get('lag_of', 'Nat', 'lag'), get('left_of', 'Nat', 'Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D))', ', +D: Nat'), get('out_of', 'Nat', 'Nat.add(Nat.add(k0, Lo.held(O)), Nat.add(k1, Lo.held(Q)))')]
def cred(i, v, l=None, g=None): return f'Cr.credit({l or f"l{i}"}, {g or f"g{i}"}, q{v}, ew{i})'
WT = 'Nat.add(Nat.mul(1n+ga, D), Nat.mul(1n+gb, D))'
SU = lambda v: f'Nat.add({v}0, {v}1)'
WND = lambda g, r, p: f'M.Both(M.Both(Ck.Wound(tm, 1n+{g}, 0n, {p}), Dk.Rest(tm, {r}, {p})), T.Le(1n+{g}, 90n))'
PSI = lambda k, j, r, f: f'T.Le(Nat.add(Nat.mul({k}, 10n), St.due({j}, {f})), 4n+{r})'
CAPS = 'M.Both(Lc.Three(s0, c0, y0), Lc.Three(s1, c1, y1))'
o.append(f'''def Free(x: On.Bt, +ro: +List<Ta.Page>, +d: Nat) -> Data:
  match x:
    case On.Bt{{+b, +low, +n}}:
      M.Both(Ta.K(ro, b, low, d), In.Dry(b, low, n))

# The invariant between two ticks. f: ticks from the next one to one with offers from
# the stores. g0, g1, g2: what the supplies of sand, coal and pyratite owe.
def Quiet(u: Id, @C, +f: Nat, +g0: Nat, +g1: Nat, +g2: Nat) -> Data:
  match u:
    case Id{{{IDP}}}:
      {three(lambda k, v, i, a, b, d, B_: f"M.Both(Be.In_b({B_}, rs, N, q{v}, C{v}, {cred(i, v)}, {WT}, lag, {SU(v)}, 0n)")},
        M.Both({CAPS}, M.Both(M.Both(Free(O, ro, St.due(ja, f)), Free(Q, ro, St.due(jb, f))), M.Both(M.Both({WND("ga", "ra", "p0")}, {WND("gb", "rb", "p1")}), M.Both(Or.Ord(Nil{{}}, rest, Lo.nap(O), Lo.nap(Q), Lo.nap(S), Lo.nap(C), Lo.nap(Y)), M.Both(T.Le(lag, top),
          M.Both(M.Both({PSI("k0", "ja", "ra", "f")}, {PSI("k1", "jb", "rb", "f")}),
            {"M.Both(" + f"T.Le({cred(0, 's')}, Nat.mul(5n, qs)), M.Both(T.Le({cred(1, 'c')}, Nat.mul(5n, qc)), T.Le({cred(2, 'y')}, Nat.mul(5n, qy)))"}))))))))))
''')
def feed(k, ca): v, i, sup, it, d, B_ = F[k]; return f'G.Feed{{Some{{{k}n}}, Game.{d}{{}}, {sup}n, {it}n, R.Rate{{M.ones({ca}), 0n}}}}'
o.append(f'''def plant(+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +nm: Nat, +a0: Bool, +a1: Bool, +a2: Bool) -> G.Plant:
  G.Plant{{D.parts(tm, late, na, nb), [{', '.join(feed(k, f'a{F[k][1]}') for k in F)}], nm}}

# The books of a tick.
def Books(+u: Id, +u2: Id, +sold: Nat, +N: Nat, +D: Nat, +V: Nat) -> Data:
  T.Le(Nat.add(Nat.add(lag_of(u), N), Nat.add(Nat.mul(out_of(u), V), left_of(u2, D))), Nat.add(lag_of(u2), Nat.add(left_of(u, D), Nat.mul(Nat.add(sold, out_of(u2)), V))))

@def TKU = G.tick(plant(tm, late, na, nb, nm, a0, a1, a2), state_of(u, clock, warm))
@def AG = +a0: Bool, +a1: Bool, +a2: Bool
@def GG = +g0: Nat, +g1: Nat, +g2: Nat
def Next(@C, @AG, +u: Id, +clock: Nat, +warm: Bool, @GG) -> Data:
  Sigma<&2, &2, Id, u2 => Sigma<&2, &2, Nat, sold => M.Both({{@TKU == G.After{{state_of(u2, B.later(clock), True{{}}), sold}} : G.After}},
    M.Both(Quiet(u2, @CA, Ct.till(B.later(B.later(clock))), {three(lambda k, v, i, *_: f"Tk.owes(Ct.lev(@TKU, {i}n), gn{i}, gp{i}, a{i}, g{i})")}), Books(u, u2, sold, N, D, V)))>>

# ---- The order ----

def wake_past(w: Bool, +i: Nat, +rest: +List<Nat>) -> {{M.wake(w, i, 0n <> (1n <> rest)) == 0n <> (1n <> M.wake(w, i, rest)) : +List<Nat>}}:
  match w:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}
''')
A5 = [f'n{i}' for i in range(6, 11)]
for k in F:
    X = lambda x: ', '.join(x if a == f'n{k}' else a for a in A5)
    dec = ', '.join(f'+{a}: Nat' for a in A5 if a != f'n{k}')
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
cn = [f'Tu.Of{{{i}n}}' for i in range(6, 11)] + ['Tu.Of{0n}', 'Tu.Of{1n}', 'Tu.Past{16n}']; va = [f'Po.awake({a})' for a in A5] + ['0n'] * 3
def tot(xs): return xs[0] if len(xs) == 1 else f'Nat.add({xs[0]}, {tot(xs[1:])})'
SL = tot([f'Po.slept({a})' for a in A5]); d5 = ', '.join(f'+{a}: Nat' for a in A5); a5 = ', '.join(A5)
BK = 'List.reverse.go(&2, Nat, ds, Nil{})'
opn = ''.join(f'  (c{i}, r{i}) = {"or" if not i else f"r{i-1}"}\n' for i in range(8))
o.append(f'''def room_back(+ds: +List<Nat>, +s: Nat, +h: Po.Room(ds, Nil{{}}, s, 10n)) -> Po.Room(Nil{{}}, {BK}, s, 10n):
  %Equal.sym(Nat, Tu.tally({BK}, Tu.Each{{}}), Nat.add(Tu.tally(ds, Tu.Each{{}}), 0n), Tk.tally_back(ds, Tu.Each{{}})) : T.Le(Nat.add(0n, Nat.add(_, s)), 10n)
  +l = {{Tu.tally(ds, Tu.Each{{}}) : Nat}}
  @lin{{{{ 0 + ((l + 0) + s) <= 10 ||| l + (0 + s) <= 10 :: h ||| l := Tu.tally(ds, Tu.Each{{}}) }}}}

def ord_back(+ds: +List<Nat>, {d5}, or: Or.Ord(ds, Nil{{}}, {a5})) -> Or.Ord(Nil{{}}, {BK}, {a5}):
{opn}  ''' + '('.join([''] + [f'Equal.trans(Nat, Tu.tally({BK}, {m}), Nat.add(Tu.tally(ds, {m}), 0n), {v}, Tk.tally_back(ds, {m}), c{i}), ' for i, (m, v) in enumerate(zip(cn, va))]) + f'room_back(ds, {SL}, r7)' + ')' * 8 + f'''

def few_room(+l: Nat, +s: Nat, +h: T.Le(Nat.add(0n, Nat.add(l, s)), 10n)) -> T.Le(l, 46n):
  @lin{{{{ l <= 46 ||| 0 + (l + s) <= 10 :: h }}}}

def few_left(+rest: +List<Nat>, {d5}, or: Or.Ord(Nil{{}}, rest, {a5})) -> T.Le(Tu.tally(rest, Tu.Each{{}}), 46n):
{opn}  few_room(Tu.tally(rest, Tu.Each{{}}), {SL}, r7)

# ---- The feeds ----
''')
RS = '0n <> (1n <> rest)'
def cw(bl, todo): return f'D.work(m, mb, O, Q, {bl}, {Z}, Nil{{}}, {todo}, 0n)'
for k in F:
    v, i, sup, it, d, B_ = F[k]
    oth = [F[q][5] for q in F if q != k]; bl = lambda x: ', '.join(x if q == k else F[q][5] for q in F)
    PA = f'+tm: M.Timing, +late: Bool, +na: +List<Nat>, +nb: +List<Nat>, +t: B.Tick, +came: Bool, +m: Cu.Kt, +mb: Cu.Kt, {", ".join(f"+{x}: On.Bt" for x in oth)}, +O: On.Bt, +Q: On.Bt, +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +b: Li.Pos, +low: U32, +n: Nat, +level: Nat'
    PN = f'tm, late, na, nb, t, came, m, mb, {", ".join(oth)}, O, Q, {Z}, rest, b, low, n, level'
    WX = lambda td: cw(bl('Fe.belt_of(x)'), td); W0 = cw(bl('On.Bt{b, low, n}'), RS)
    wk = 'Fe.woke(Fe.went(x), n)'; WR = f'0n <> (1n <> M.wake({wk}, {k}n, rest))'
    GO = f'G.fill.go(6n, D.parts(tm, late, na, nb), t, Some{{{k}n}}, Game.{d}{{}}, {sup}n, 1n, {it}n, G.Fill{{Nat.add(M.ones(came), level), 0n, {W0}}})'
    FI = f'G.fill({feed(k, "came")}, D.parts(tm, late, na, nb), t, level, {W0})'
    R1 = f'G.Fill{{Nat.min(Fe.level_of(x), 5n), Fe.count_of(x), {WX(WR)}}}'
    R0 = f'G.Fill{{Fe.level_of(x), Fe.count_of(x), {WX(f"M.wake({wk}, {k}n, {RS})")}}}'
    E = f'Fd.End_{k}(6n, tm, late, na, nb, t, m, mb, {", ".join(oth)}, O, Q, {Z}, Nil{{}}, {RS}, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, wt)'
    GOT = f'Sigma<&2, &2, Fe.Fr, x => M.Both({{{FI} == {R1} : G.Fill}}, Fe.Went(rs, wt, Nat.add(M.ones(came), level), b, low, n, x))>'
    o.append(f'''def Got_{k}({PA}, +rs: +List<Ta.Page>, +wt: Nat) -> Data:
  {GOT}

def filled_{k}({PA}, +x: Fe.Fr, +h: {{{GO} == {R0} : G.Fill}}) -> {{{FI} == {R1} : G.Fill}}:
  %Equal.sym(G.Fill, {GO}, {R0}, h) : {{G.capped(1n, _) == {R1} : G.Fill}}
  %Equal.sym(+List<Nat>, M.wake({wk}, {k}n, {RS}), {WR}, wake_past({wk}, {k}n, rest)) : {{G.capped(1n, G.Fill{{Fe.level_of(x), Fe.count_of(x), {WX("_")}}}) == {R1} : G.Fill}}
  {{==}}

def got_{k}.of({PA}, +rs: +List<Ta.Page>, +wt: Nat, e: {E}) -> Got_{k}({PN}, rs, wt):
  (+x, r) = e
  (+h, wn) = r
  (x, (filled_{k}({PN}, x, h), wn))

def got_{k}({PA}, +rs: +List<Ta.Page>, +wt: Nat, +okI: M.Yes(Ta.pages_fine(rs, rs, On.quick(), 15n, True{{}})), +okN: Fe.Rises(rs), +kw: Ta.K(rs, b, low, wt)) -> Got_{k}({PN}, rs, wt):
  got_{k}.of({PN}, rs, wt, Fd.rounds_{k}.at(6n, Fe.open(Nat.add(M.ones(came), level), b, low), tm, late, na, nb, t, m, mb, {", ".join(oth)}, O, Q, {Z}, Nil{{}}, {RS}, 0n, b, low, n, Nat.add(M.ones(came), level), 0n, rs, On.quick(), 15n, okI, okN, wt, kw, Tk.enough(b), {{==}}))

# What a feed leaves for the belt: PyraIn.In again, with the new debt.
def owed_{k}(x: Fe.Fr, +rs: +List<Ta.Page>, +N: Nat, +q: Nat, +Cq: Nat, +ew: Nat, +gn: Nat, +gp: Nat, +g: Nat, +came: Bool, +W: Nat, +lag: Nat, +a: Nat, +rest2: +List<Nat>, i: Fi.In_of(x, rs, N, q, Cq, ew, gn, gp, g, came, W, lag, a), +e: {{Tu.tally(rest2, Tu.Of{{{k}n}}) == Po.awake(Lo.nap(Fe.belt_of(x))) : Nat}}) ->
    M.Both(Be.In_b(Fe.belt_of(x), rs, N, q, Cq, Cr.credit(Nat.min(Fe.level_of(x), 5n), Tk.owes(Nat.min(Fe.level_of(x), 5n), gn, gp, came, g), q, ew), W, lag, a, Tu.tally(rest2, Tu.Of{{{k}n}})), T.Le(Cr.credit(Nat.min(Fe.level_of(x), 5n), Tk.owes(Nat.min(Fe.level_of(x), 5n), gn, gp, came, g), q, ew), Nat.mul(5n, q))):
  match x:
    case Fe.Fr{{+lv, +count, +b2, +low2, +n2, +k}}:
      (i1, i2) = i
      (Be.in_as(On.Bt{{b2, low2, n2}}, rs, N, q, Cq, Cr.credit(Nat.min(lv, 5n), Cr.acct(lv, gn, gp, came, g), q, ew), W, lag, a, Po.awake(n2), Tu.tally(rest2, Tu.Of{{{k}n}}), Equal.sym(Nat, Tu.tally(rest2, Tu.Of{{{k}n}}), Po.awake(n2), e), i1), i2)
''')
# ---- the tick with all three feeds
SCB = '@AG, @GG, +clock: Nat, +warm: Bool, ' + ', '.join('+' + x for x in (KV(0) + ', ' + KV(1)).split(', ')) + ', +O: On.Bt, +Q: On.Bt, ' + three(lambda k, v, i, *_: f'+b{i}: Li.Pos, +low{i}: U32, +n{i}: Nat') + ', +z0: Nat, +z1: Nat, +z3: Nat, +rest: +List<Nat>, +lag: Nat, +ga: Nat, +ja: Nat, +ra: Nat, +gb: Nat, +jb: Nat, +rb: Nat, +l0: Nat, +l1: Nat, +l2: Nat'
KN = lambda i: f's{i}, c{i}, k{i}, y{i}, p{i}, t{i}'
SCN = f'a0, a1, a2, g0, g1, g2, clock, warm, {KN(0)}, {KN(1)}, O, Q, ' + three(lambda k, v, i, *_: f'b{i}, low{i}, n{i}') + f', {Z}, rest, lag, ga, ja, ra, gb, jb, rb, l0, l1, l2'
BT = lambda i: f'On.Bt{{b{i}, low{i}, n{i}}}'; BX = lambda i: f'Fe.belt_of(x{i})'
WKN = lambda i: f'Fe.woke(Fe.went(x{i}), n{i})'
RR1 = f'M.wake({WKN(0)}, 8n, rest)'; RR2 = f'M.wake({WKN(1)}, 9n, {RR1})'; RR3 = f'M.wake({WKN(2)}, 10n, {RR2})'
KT = f'{KS(0)}, {KS(1)}'
U0 = idv(S=BT(0), C=BT(1), Y=BT(2)); LV = lambda i: f'Nat.min(Fe.level_of(x{i}), 5n)'
PT = 'D.parts(tm, late, na, nb)'
TD = lambda r: f'0n <> (1n <> {r})'
def w_(a, b, c, todo): return f'D.work(@KT, O, Q, {a}, {b}, {c}, {Z}, Nil{{}}, {todo}, 0n)'
W0, W1, W2, W3 = w_(BT(0), BT(1), BT(2), TD('rest')), w_(BX(0), BT(1), BT(2), TD('@R1')), w_(BX(0), BX(1), BT(2), TD('@R2')), w_(BX(0), BX(1), BX(2), TD('@R3'))
KF = list(F)
def got(k):
    i = F[k][1]; ot = [f'{BT(1)}, {BT(2)}', f'{BX(0)}, {BT(2)}', f'{BX(0)}, {BX(1)}'][i]; rs_ = ['rest', '@R1', '@R2'][i]
    return f'tm, late, na, nb, @T, a{i}, @KT, {ot}, O, Q, {Z}, {rs_}, b{i}, low{i}, n{i}, l{i}'
def filleq(k):
    i = F[k][1]; a = [W0, W1, W2][i]; b = [W1, W2, W3][i]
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
@def TICK = G.tick(plant(tm, late, na, nb, nm, a0, a1, a2), G.State{{D.cells(@KT, O, Q, {BT(0)}, {BT(1)}, {BT(2)}, {Z}), {TD("rest")}, [l0, l1, l2], clock, warm, False{{}}}})
@def RUN = G.run(64n, {PT}, @T, {W3})
@def DONE = G.close(G.Pour{{[{LV(0)}, {LV(1)}, {LV(2)}], @RUN}}, B.later(clock), False{{}})
def tick_is(@C, @SC, +x0: Fe.Fr, +x1: Fe.Fr, +x2: Fe.Fr, +h0: {EQ[8]}, +h1: {EQ[9]}, +h2: {EQ[10]}) -> {{@TICK == @DONE : G.After}}:''')
f4, f5, f6 = [filleq(k) for k in KF]
CL = lambda x: f'{{G.close(G.ran({PT}, @T, {x}), B.later(clock), False{{}}) == @DONE : G.After}}'
fd5, fd6 = feed(9, 'a1'), feed(10, 'a2')
o[-1] += f'''
  %Equal.sym(G.Fill, {f4[0]}, {f4[1]}, h0) : {CL(f"G.pour([{fd5}, {fd6}], {PT}, @T, [l1, l2], G.absorb(_, G.Pour{{Nil{{}}, {W0}}}))")}
  %Equal.sym(G.Fill, {f5[0]}, {f5[1]}, h1) : {CL(f"G.pour([{fd6}], {PT}, @T, [l2], G.absorb(_, G.Pour{{[{LV(0)}], {W1}}}))")}
  %Equal.sym(G.Fill, {f6[0]}, {f6[1]}, h2) : {CL(f"G.absorb(_, G.Pour{{[{LV(0)}, {LV(1)}], {W2}}})")}
  {{==}}
'''
o.append(f'''def lev_is(@C, @SC, +x0: Fe.Fr, +x1: Fe.Fr, +x2: Fe.Fr, +i: Nat, +h: {{@TICK == @DONE : G.After}}) -> {{Ct.lev(@TICK, i) == S.nth_nat([{LV(0)}, {LV(1)}, {LV(2)}], i) : Nat}}:
  %Equal.sym(G.After, @TICK, @DONE, h) : {{Ct.lev(_, i) == S.nth_nat([{LV(0)}, {LV(1)}, {LV(2)}], i) : Nat}}
  Ct.lev_eq(@RUN, i, {LV(0)}, {LV(1)}, {LV(2)}, B.later(clock))
''')
if __name__ == '__main__': open(f'{H}/src/MultiDuoTick.bend', 'w').write('\n'.join(o))
