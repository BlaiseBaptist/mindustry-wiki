# Writes explore/blast/src_bend/BlastWhole.bend (from between two ticks to the next, through the update
# loop) and BlastNext.bend (with the supply): a tick takes a quiet state to a quiet state.
import contextlib, io, os, re
HERE = os.path.dirname(os.path.abspath(__file__))
g = {'__file__': f'{HERE}/gen_loop.py'}; exec(open(f'{HERE}/gen_loop.py').read(), g)
f_ = {'__file__': f'{HERE}/gen_feed.py'}; exec(open(f'{HERE}/gen_feed.py').read(), f_)
FEEDB = f_['FEEDB']; PG = g['PG']; FACT = g['FACT']
def names(d): return re.findall(r'(?:^|, )\+?(\w+):', d)
A = lambda d: ', '.join(names(d))
NUML = [z for z in g['NUM'] if z[0] not in ('E0', 'E1', 'p0', 'sum0', 'lag0')]
NUM = g['dec'](NUML); ENV = '+tm: M.Timing, +late: Bool, +codes: +List<Nat>'; CTX = f'{ENV}, +t: B.Tick, {NUM}'
FACTS2 = g['dec'](FACT, ('fE0', 'fE1')); LOOPN = [n for n, _ in g['ENV'] + g['NUM'] + FACT]
HEAD = '''import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./BlastFeed.bend as Bf
import ./BlastLoop.bend as Bp
import ./BlastOne.bend as Bl
import ./BlastOrder.bend as Bo
import ./BlastSteps.bend as Se
IMPORTS
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./PyraBeat.bend as Be
import ./PyraCredit.bend as Cr
import ./PyraFeed.bend as Fe
import ./PyraFill.bend as Fi
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraLoop.bend as Lo
import ./PyraNext.bend as Pn
import ./PyraOne.bend as On
import ./PyraOrder.bend as Or
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTick.bend as Tk
import ./PyraTurns.bend as Tu
import ./PyraWhole.bend as Pw
import ./Rate.bend as R
import ./Timing.bend as T

'''
s = HEAD.replace('IMPORTS\n', '') + '''# From the state of the 4x2 of BlastOne.bend between two ticks to the state after the
# next one, and what the tick made. Written by explore/blast/gen_whole.py and fill.py.

'''
MX = '+s: Nat, +c: Nat, +p: U32, +tn: Nat'; REST = '+x: Nat, +y: Nat, +order: +List<Nat>, +r: Nat, +lag: Nat, +lagS: Nat, +l0: Nat, +l1: Nat'
QD = f'{MX}, +S: On.Bt, +C: On.Bt, +O: On.Bt, {REST}'; MXV = 'Bl.Mx{s, c, p, tn}'
W = lambda S, C, todo, sold='0n', done='Nil{}': f'Bl.work({MXV}, {S}, {C}, O, x, y, {done}, {todo}, {sold})'
cells = lambda S='S', C='C': f'Bl.cells({MXV}, {S}, {C}, O, x, y)'
AW = lambda S='S', C='C': f'Or.awake(Lo.nap({S})), Or.awake(Lo.nap({C})), Or.awake(Lo.nap(O))'
NAPS = lambda S='S', C='C': f'Bp.naps({S}, {C}, O, x, y)'
SLO = 'Or.slept(Lo.nap(O))'
ORD = lambda todo, S='S', C='C': f'Bo.Ord(32n, Nil{{}}, {todo}, 1n, {AW(S, C)}, {AW(S, C)}, {NAPS(S, C)}, {SLO})'
EW = '+ew0: Nat, +ew1: Nat'; GD = '+g0: Nat, +g1: Nat'
CR = [f'Cr.credit(l{i}, g{i}, q, ew{i})' for i in range(2)]; Q5 = 'Nat.mul(5n, q)'
INB = lambda X, h, e, lag, u: f'Lo.In_b({X}, rsS, N, q, C1, {e}, Nat.mul(r, D), {lag}, {h}, {u})'
both = g['both']
def nest(l): return l[0] if len(l) == 1 else f'({l[0]}, {nest(l[1:])})'
def opn(var, ns, ind='  ', plus=''):
    o, pv = '', var
    for j, n in enumerate(ns[:-1]):
        nx = ns[-1] if j == len(ns) - 2 else f'x{j}'
        o += f'{ind}({n}, {nx}) = {pv}\n'; pv = nx
    return o
s += f'''type Id is Data:
  Id{{{QD.replace('+List', 'LIST').replace('+', '').replace('LIST', '+List')}}}

def state_of(w: Id, clock: Nat, warm: Bool) -> G.State:
  match w:
    case Id{{{A(QD)}}}:
      G.State{{{cells()}, order, [l0, l1], clock, warm, False{{}}}}

def Quiet(+tm: M.Timing, {NUM}, {EW}, {GD}, {QD}) -> Data:
  {both([ORD('order'), INB('S', 's', CR[0], 'lag', '0n'), INB('C', 'c', CR[1], 'lag', '0n'), 'Be.Left(tm, r, p)', 'Lo.Out(O, rsO, r, 0n, 0n)', 'T.Le(lag, top)', 'Lo.Sell(tm, lagS, r, D, lag, Lo.held(O), V)', f'T.Le({CR[0]}, {Q5})', f'T.Le({CR[1]}, {Q5})'])}

def Quiet_id(+tm: M.Timing, {NUM}, {EW}, {GD}, w: Id) -> Data:
  match w:
    case Id{{{', '.join('+' + n for n in names(QD))}}}:
      Quiet(tm, {A(NUM)}, ew0, ew1, g0, g1, {A(QD)})

''' + ''.join(f'''def {nm}(w: Id) -> {ty}:
  match w:
    case Id{{{A(QD)}}}:
      {v}

''' for nm, ty, v in (('lag_of', 'Nat', 'lag'), ('lagS_of', 'Nat', 'lagS'), ('craft_of', 'U32', 'p')))
# ---- The order through the feeds ----
for X, i, *_ in FEEDB:
    o = [k for k in 'SC' if k != X][0]
    kw = {X: 'On.Bt{b, low, n}'}; kn = {X: 'Fe.belt_of(f)'}; k2 = {X: 'On.Bt{b2, low2, n2}'}; aw = 'Or.awake(Lo.nap(On.Bt{b2, low2, n2}))'
    nm = dict(S='s1', C='s2')
    summ = lambda v: ' + ('.join([v if k == X else nm[k] for k in 'SC'] + ['s3', 'sx', 'sy']) + '))))'
    s += f'''def ord_fed_{i}(f: Fe.Fr, +todo: +List<Nat>, +{o}: On.Bt, +O: On.Bt, +b: Li.Pos, +low: U32, +n: Nat, +x: Nat, +y: Nat, w: Tk.Woke(f, n), h: {ORD('todo', **kw)}) ->
    {ORD(f'M.wake(Fe.woke(Fe.went(f), n), {i}n, todo)', **kn)}:
  match f:
    case Fe.Fr{{+lv, +count, +b2, +low2, +n2, +k}}:
      (+w1, +w2) = w
      %w1 : Bo.Ord(32n, Nil{{}}, M.wake(Fe.woke(k, n), {i}n, todo), 1n, {AW(**k2).replace(aw, '_')}, {AW(**k2).replace(aw, '_')}, {NAPS(**k2)}, {SLO})
      Bf.ord_woke_{i}(Fe.woke(k, n), todo, 1n, {AW(**kw)}, {AW(**kw)}, {NAPS(**kw)}, {SLO}, {NAPS(**k2)}, h,
        @lin{{{{ o + ({summ("sn")}) <= {summ("so")} ||| o + sn <= so :: w2 ||| o := M.ones(Fe.woke(k, n)) ||| sn := Or.slept(n2) ||| so := Or.slept(n) ||| {nm[o]} := Or.slept(Lo.nap({o})) ||| s3 := {SLO} ||| sx := Or.slept(x) ||| sy := Or.slept(y) }}}}, Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n)))

'''
# ---- Into the update loop ----
AWO = 'Or.awake(Lo.nap(O))'; E2 = '+E0: Nat, +E1: Nat'
LG = 'Nat.add(lag, N)'; LS = 'Nat.add(lagS, N)'
STV = lambda S, C, todo: f'Bp.St{{s, c, p, tn, {S}, {C}, O, x, y, Nil{{}}, {todo}, 0n, r, {LG}, {LS}, 0n, 1n, {AW(S, C)}}}'
INV = lambda f, st, e='E0, E1': f'Bp.Inv_st(tm, late, codes, t, {A(NUM)}, {e}, p, {LS}, {LG}, {f}, {st})'
s += f'''# ---- Into the update loop ----

def begun({CTX}, {E2}, {MX}, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +todo: +List<Nat>, +r: Nat, +lag: Nat, +lagS: Nat,
  h: {ORD('todo')}, iS: {INB('S', 's', 'E0', LG, 'Or.awake(Lo.nap(S))')}, iC: {INB('C', 'c', 'E1', LG, 'Or.awake(Lo.nap(C))')},
  lf: Be.Left(tm, r, p), o: Lo.Out(O, rsO, r, 0n, 0n), +m: T.Le(lag, top), cold: Lo.Cold(Lo.power(late, t), {LG}, top), se: Lo.Sell(tm, lagS, r, D, lag, Lo.held(O), V)) -> {INV('32n', STV('S', 'C', 'todo'))}:
  {nest(['h', 'iS', 'iC', 'lf', 'Pw.out_up(O, rsO, r, o)', '@lin{{ lag + N <= top + (N + 0) ||| lag <= top :: m }}', 'cold', 'Pw.sell_up(tm, lagS, r, D, lag, Lo.held(O), V, N, se)', '@lin{{ lagS + N <= lagS + N + 0 }}', '@lin{{ lag + N <= lag + N + 0 }}', '({==}, {==})'])}

# ---- Out of the update loop ----

# What a tick makes of a quiet state: the next quiet state w, sold items, and wk = 1 when the
# mixer worked. g0, g1: what each inlet owes then.
def Next(tm: M.Timing, {NUM}, {EW}, {GD}, +clock: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +e: G.After) -> Data:
  Sigma<&2, &2, Id, w => Sigma<&2, &2, Nat, sold => Sigma<&2, &2, Nat, wk => {both(['{e == G.After{state_of(w, clock, True{}), sold} : G.After}', f'Quiet_id(tm, {A(NUM)}, ew0, ew1, g0, g1, w)', 'T.Le(sum0, Nat.add(lagS_of(w), Nat.mul(sold, V)))', 'T.Le(lag0, Nat.add(lag_of(w), Nat.mul(wk, D)))', 'Lo.Did(0n, wk, craft_of(w), p0, tm)'])}>>>

'''
U = f_['U']; V = f_['V']; dn = lambda l: ', '.join(f'+{u}: Nat' for u in l); REV = 'List.reverse.go(&2, Nat, done, Nil{})'
KS = [(f'Tu.Of{{{i}n}}', '1n' if i == 0 else f'v{i}', f'u{i}') for i in range(4)] + [('Tu.Past{8n}', '0n', '0n')]
seat = lambda k, v: f'Or.Seat({k}, Nil{{}}, {REV}, {v}, {v})'
s += f'''def Turned(+done: +List<Nat>, {dn(U + V)}, +s: Nat, +o: Nat) -> Data:
  M.Both(Bo.Ord(32n, Nil{{}}, {REV}, 1n, v1, v2, v3, v1, v2, v3, s, o), {both([f'{{{u} == 0n : Nat}}' for u in U])})

def ord_turned.at(+done: +List<Nat>, {dn(U + V)}, +s: Nat, +o: Nat, {', '.join(f't{i}: M.Both({seat(k, v)}, {{{u} == 0n : Nat}})' for i, (k, v, u) in enumerate(KS))}, rf: M.Both(Or.Room(Nil{{}}, {REV}, s, 7n), Or.Fuel({REV}, o, 32n))) -> Turned(done, {', '.join(U + V)}, s, o):
''' + ''.join(f'  (a{i}, b{i}) = t{i}\n' for i in range(5)) + f'''  ({nest([f'a{i}' for i in range(5)] + ['rf'])}, {nest([f'b{i}' for i in range(4)])})

def ord_turned(+f: Nat, +done: +List<Nat>, {dn(U + V)}, +s: Nat, +o: Nat, h: Bo.Ord(f, done, Nil{{}}, {', '.join(U + V)}, s, o), +go: T.Le(o, 1n)) -> Turned(done, {', '.join(U + V)}, s, o):
{opn('h', ['h0', 'h1', 'h2', 'h3', 'hp', '+hr', 'hf'])}  +room = {{(%Equal.sym(Nat, Tu.tally({REV}, Tu.Each{{}}), Nat.add(Tu.tally(done, Tu.Each{{}}), 0n), Tu.tally_turn(done, Nil{{}}, Tu.Each{{}})) : T.Le(Nat.add(_, s), 7n); @lin{{{{ d + 0 + s <= 7 ||| d + (0 + s) <= 7 :: hr ||| d := Tu.tally(done, Tu.Each{{}}) }}}}) : Or.Room(Nil{{}}, {REV}, s, 7n)}}
  ord_turned.at(done, {', '.join(U + V)}, s, o, {', '.join(f'Pw.turned({k}, done, {v}, {u}, h{i if i < 4 else "p"})' for i, (k, v, u) in enumerate(KS))}, (room, Bf.fuel_room({REV}, s, o, room, go)))

'''
P_ = '+p0: U32, +sum0: Nat, +lag0: Nat'
NEXT = lambda e: f'Next(tm, {A(NUM)}, ew0, ew1, g0, g1, clock, p0, sum0, lag0, {e})'
CL = lambda w: f'G.close(G.Pour{{[l0, l1], {w}}}, clock, False{{}})'
EE = f'+ee0: T.Le({CR[0]}, {Q5}), +ee1: T.Le({CR[1]}, {Q5})'
s += f'''def quiet_after({CTX}, {EW}, {GD}, {P_}, +clock: Nat, {MX}, +S: On.Bt, +C: On.Bt, +O: On.Bt, +x: Nat, +y: Nat, +done: +List<Nat>, +sold: Nat, +r: Nat, +lag: Nat, +lagS: Nat, +l0: Nat, +l1: Nat, +wk: Nat, {dn(U)}, {EE},
  tu: Turned(done, {', '.join(U)}, {AW()}, {NAPS()}, {SLO}), iS: {INB('S', 's', CR[0], 'lag', 'u1')}, iC: {INB('C', 'c', CR[1], 'lag', 'u2')},
  lf: Be.Left(tm, r, p), o: Lo.Out(O, rsO, r, u0, u3), m: T.Le(lag, Nat.add(top, Nat.mul(u0, N))), se: Lo.Sell(tm, lagS, r, D, lag, Lo.held(O), V), hs: T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V))), hl: T.Le(lag0, Nat.add(lag, Nat.mul(wk, D))), di: Lo.Did(u0, wk, p, p0, tm)) ->
    {NEXT(CL(W('S', 'C', 'Nil{}', 'sold', 'done')))}:
{opn('tu', ['od', 'z00', 'e1', 'e2', 'e3'])}  +e0 = {{z00 : {{u0 == 0n : Nat}}}}
  (Id{{s, c, p, tn, S, C, O, x, y, {REV}, r, lag, lagS, l0, l1}}, (sold, (wk, ({{==}}, ({nest(['od', f"(%e1 : {INB('S', 's', CR[0], 'lag', '_')}; iS)", f"(%e2 : {INB('C', 'c', CR[1], 'lag', '_')}; iC)", 'lf', '(%e3 : Lo.Out(O, rsO, r, 0n, _); %e0 : Lo.Out(O, rsO, r, _, u3); o)', 'Pw.no_more(lag, top, N, (%e0 : T.Le(lag, Nat.add(top, Nat.mul(_, N))); m))', 'se', 'ee0', 'ee1'])},
    (hs, (hl, (%e0 : Lo.Did(_, wk, p, p0, tm); di))))))))

# The loop has ended: x is its last state.
def looped({CTX}, {EW}, {GD}, {P_}, +clock: Nat, +f: Nat, +l0: Nat, +l1: Nat, {EE},
  st: Bp.St, em: M.Yes(Lo.empty(Bp.todo_of(st))), inv: Bp.Inv_st(tm, late, codes, t, {A(NUM)}, {', '.join(CR)}, p0, sum0, lag0, f, st)) -> {NEXT(CL('Bp.work_st(st)'))}:
  match st:
    case Bp.St{{+s, +c, +p, +tn, +S, +C, +O, +x, +y, +done, Nil{{}}, +sold, +r, +lag, +lagS, +wk, {', '.join('+' + u for u in U)}}}:
{opn('inv', ['od', 'iS', 'iC', 'lf', 'o', 'm', 'cold', 'se', 'hs', 'hl', 'di'], '      ')}      quiet_after({A(CTX)}, ew0, ew1, g0, g1, p0, sum0, lag0, clock, s, c, p, tn, S, C, O, x, y, done, sold, r, lag, lagS, l0, l1, wk, {', '.join(U)}, ee0, ee1,
        ord_turned(f, done, {', '.join(U)}, {AW()}, {NAPS()}, {SLO}, od, Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n))), iS, iC, lf, o, m, se, hs, hl, di)
    case Bp.St{{+s, +c, +p, +tn, +S, +C, +O, +x, +y, +done, Con{{i, rest}}, +sold, +r, +lag, +lagS, +wk, {', '.join('+' + u for u in U)}}}:
      Empty.absurd({NEXT(CL(W('S', 'C', 'i <> rest', 'sold', 'done')))}, M.clash(em))

def ended({CTX}, {EW}, {GD}, {P_}, +clock: Nat, +l0: Nat, +l1: Nat, {EE}, +w: G.Work, en: Bp.End(tm, late, codes, t, {A(NUM)}, {', '.join(CR)}, p0, sum0, lag0, w)) -> {NEXT(CL('w'))}:
  (+f, r1) = en
  (+st, r2) = r1
  (+e, r3) = r2
  (em, inv) = r3
  %Equal.sym(G.Work, w, Bp.work_st(st), e) : {NEXT(CL('_'))}
  looped({A(CTX)}, ew0, ew1, g0, g1, p0, sum0, lag0, clock, f, l0, l1, ee0, ee1, st, em, inv)
'''
open(f'{HERE}/src_bend/BlastWhole.bend', 'w').write(s)

# ==== BlastNext.bend ====
s = HEAD.replace('IMPORTS', 'import ./BlastWhole.bend as Wh') + '''# A tick of the 4x2 of BlastOne.bend from a quiet state gives a quiet state, when each
# inlet brings what it owes. Written by explore/blast/gen_whole.py and fill.py.

'''
GU = ', '.join(f'+gn{i}: Nat, +gp{i}: Nat' for i in range(2)); GUA = A(GU); CD = '+c0: Bool, +c1: Bool'
GF = ', '.join(f'+fq{i}: T.Le(q, Nat.mul(1n+gp{i}, ew{i})), +fg{i}: T.Le(Nat.mul(1n+gp{i}, ew{i}), q), +fn{i}: T.Le(N, Nat.mul(gn{i}, ew{i}))' for i in range(2))
HM = '+hq: T.Le(N, q), +hm: T.Le(Nat.mul(mS, N), q)'
owe = lambda i, e: f'Pw.owes({e}, gn{i}, gp{i}, c{i}, g{i})'
OW = lambda e: f'M.Both(T.Le({owe(0, e(0))}, gp0), T.Le({owe(1, e(1))}, gp1))'
s += f'''def Owed(+e: G.After, {GU}, {CD}, {GD}) -> Data:
  {OW(lambda i: f'Pn.lev(e, {i}n)')}

def On_it(+tm: M.Timing, {NUM}, {EW}, {GU}, {CD}, {GD}, +clock: Nat, +p0: U32, +sum0: Nat, +lag0: Nat, +e: G.After) -> Data:
  Wh.Next(tm, {A(NUM)}, ew0, ew1, {', '.join(owe(i, f'Pn.lev(e, {i}n)') for i in range(2))}, clock, p0, sum0, lag0, e)

'''
TK = 'B.tick_of(B.later(clock), warm)'; PARTS = 'Se.parts(tm, late, codes)'
BD = ', '.join(f'+b{i}: Li.Pos, +low{i}: U32, +n{i}: Nat' for i in range(2)); bt = lambda i: f'On.Bt{{b{i}, low{i}, n{i}}}'
SD = f'{MX}, +O: On.Bt, {BD}, +x: Nat, +y: Nat, +order: +List<Nat>, +l0: Nat, +l1: Nat'
FB = [f'Fe.belt_of(f{i})' for i in range(2)]
O1 = 'M.wake(Fe.woke(Fe.went(f0), n0), 1n, order)'; O2 = f'M.wake(Fe.woke(Fe.went(f1), n1), 2n, {O1})'
m = lambda i: f'Nat.min(Fe.level_of(f{i}), 5n)'
TICK = f'G.tick(G.Plant{{{PARTS}, Bf.feeds(c0, c1), 0n}}, G.State{{{cells(bt(0), bt(1))}, order, [l0, l1], clock, warm, False{{}}}})'
Wn = [W(bt(0), bt(1), 'order'), W(FB[0], bt(1), O1), W(FB[0], FB[1], O2)]
RUN = f'G.run(32n, {PARTS}, {TK}, {Wn[2]})'; LSM = f'[{m(0)}, {m(1)}]'
CLOSE = f'G.close(G.Pour{{{LSM}, {RUN}}}, B.later(clock), False{{}})'
ENVA = f'tm, late, codes, {TK}, s, c, p, tn'
FARG = [f'{ENVA}, {bt(1)}, O, x, y, order, b0, low0, n0, l0, c0, rsS', f'{ENVA}, {FB[0]}, O, x, y, {O1}, b1, low1, n1, l1, c1, rsS']
FILL = [f'Bf.Filled_{i+1}({FARG[i]}, mS)' for i in range(2)]
FD = [f'Bf.filled_{i+1}({FARG[i]}, On.slow(), mS, okS, w{i}, k{i})' for i in range(2)]
wt = lambda i: f'Fe.Went(rsS, mS, Nat.add(M.ones(c{i}), l{i}), b{i}, low{i}, n{i}, f{i})'
feed = lambda i: f'G.Feed{{Some{{{i+1}n}}, Game.East{{}}, {i+5}n, {2*i}n, R.Rate{{M.ones(c{i}), 0n}}}}'
call = lambda i: f'G.fill({feed(i)}, {PARTS}, {TK}, l{i}, {Wn[i]})'
got = lambda i: f'G.Fill{{{m(i)}, Fe.count_of(f{i}), {Wn[i + 1]}}}'
def motive(i):
    acc = f'G.Pour{{[{m(0)}], {Wn[1]}}}' if i else f'G.Pour{{Nil{{}}, {Wn[0]}}}'
    return f'{{G.close(G.ran({PARTS}, {TK}, G.pour([{", ".join(feed(j) for j in range(i+1, 2))}], {PARTS}, {TK}, [{", ".join(f"l{j}" for j in range(i+1, 2))}], G.absorb(_, {acc}))), B.later(clock), False{{}}) == {CLOSE} : G.After}}'
LD = f'{ENV}, +clock: Nat, +warm: Bool, +rsS: {PG}, +mS: Nat, {CD}, {SD}'; LA = A(LD)
KD = '+w0: Nat, +w1: Nat, +k0: Ta.K(rsS, b0, low0, w0), +k1: Ta.K(rsS, b1, low1, w1)'
HD = f'{LD}, +okS: M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{{}})), {KD}'; HA = A(HD)
s += f'''# ---- The two feeds ----

# The two belts after the supply, and the tick as the update loop from there.
def Poured({LD}) -> Data:
  Sigma<&2, &2, Fe.Fr, f0 => Sigma<&2, &2, Fe.Fr, f1 => M.Both({{{TICK} == {CLOSE} : G.After}}, M.Both({wt(0)}, {wt(1)}))>>

def poured_2({LD}, +f0: Fe.Fr, +q0: {{{call(0)} == {got(0)} : G.Fill}}, +h0: {wt(0)}, z1: {FILL[1]}) -> Poured({LA}):
  (+f1, e1) = z1
  (+q1, +h1) = e1
  (f0, (f1, ((
    %Equal.sym(G.Fill, {call(0)}, {got(0)}, q0) : {motive(0)}
    %Equal.sym(G.Fill, {call(1)}, {got(1)}, q1) : {motive(1)}
    {{==}}), (h0, h1))))

def poured_1({HD}, z0: {FILL[0]}) -> Poured({LA}):
  (+f0, e0) = z0
  (+q0, +h0) = e0
  poured_2({LA}, f0, q0, h0, {FD[1]})

def poured({HD}) -> Poured({LA}):
  poured_1({HA}, {FD[0]})

'''
PRE = f'{ENV}, +clock: Nat, +warm: Bool, {NUM}, {EW}, {GU}, {CD}, {GD}'
ALL = f'{PRE}, {FACTS2}, {GF}, {HM}, {SD}, +r: Nat, +lag: Nat, +lagS: Nat'; ALLA = A(ALL); HO = 'sc'
NEW = [f'Fi.now(Fe.level_of(f{i}), gn{i}, gp{i}, c{i}, g{i}, q, ew{i})' for i in range(2)]
INN = lambda i: f'In.In(rsS, N, q, C1, {CR[i]}, Nat.mul(r, D), lag, {HO[i]}, 0n, b{i}, low{i}, n{i})'
BB = lambda i: INB(FB[i], HO[i], NEW[i], LG, f'Or.awake(Lo.nap({FB[i]}))')
LEF = lambda i: f'T.Le({NEW[i]}, {Q5})'
ORD0 = ORD('order', bt(0), bt(1))
WK = lambda i: f'Tk.woke_counts(f{i}, rsS, mS, Nat.add(M.ones(c{i}), l{i}), b{i}, low{i}, n{i}, h{i})'
GOAL = lambda e: f'On_it(tm, {A(NUM)}, ew0, ew1, {GUA}, c0, c1, g0, g1, B.later(clock), p, {LS}, {LG}, {e})'
OS = f'o1: Lo.Out(O, rsO, r, 0n, 0n), +lt: T.Le(lag, top), cold: Lo.Cold(Lo.power(late, {TK}), {LG}, top), se: Lo.Sell(tm, lagS, r, D, lag, Lo.held(O), V)'
LOOPARG = {'t': TK, 'E0': NEW[0], 'E1': NEW[1], 'p0': 'p', 'sum0': LS, 'lag0': LG, 'fE0': 'z0', 'fE1': 'z1'}
LA_ = ', '.join(LOOPARG.get(n, n) for n in LOOPN); CTXT = ', '.join(TK if n == 't' else n for n in names(CTX))
GOALM = lambda gs: f'Wh.Next(tm, {A(NUM)}, ew0, ew1, {", ".join(gs)}, B.later(clock), p, {LS}, {LG}, {CLOSE})'
NGL = [owe(i, m(i)) for i in range(2)]; LC = lambda i: f'Pn.lev({CLOSE}, {i}n)'; LQ = lambda i: f'Pn.lev_eq({RUN}, {LSM}, B.later(clock), {i}n)'
EB = f'+e0: T.Le({CR[0]}, {Q5}), +e1: T.Le({CR[1]}, {Q5})'
s += f'''# ---- The tick ----

def next_loop({ALL}, +f0: Fe.Fr, +f1: Fe.Fr, od: {ORD(O2, *FB)}, i0: M.Both({BB(0)}, {LEF(0)}), i1: M.Both({BB(1)}, {LEF(1)}), lf: Be.Left(tm, r, p), {OS}) -> {GOALM(NGL)}:
  (j0, z00) = i0
  (j1, z11) = i1
  +z0 = {{z00 : {LEF(0)}}}
  +z1 = {{z11 : {LEF(1)}}}
  Wh.ended({CTXT}, ew0, ew1, {', '.join(NGL)}, p, {LS}, {LG}, B.later(clock), {m(0)}, {m(1)}, z0, z1, {RUN},
    Bp.loop(32n, {LA_}, {STV(FB[0], FB[1], O2)},
      Wh.begun({CTXT}, {', '.join(NEW)}, s, c, p, tn, {FB[0]}, {FB[1]}, O, x, y, {O2}, r, lag, lagS, od, j0, j1, lf, o1, lt, cold, se)))

def next_from({ALL}, +f0: Fe.Fr, +f1: Fe.Fr, +h0: {wt(0)}, +h1: {wt(1)}, ow: {OW(m)},
  od: {ORD0}, i0: {INN(0)}, i1: {INN(1)}, lf: Be.Left(tm, r, p), {OS}, {EB}) -> {GOALM(NGL)}:
  (o0, oo1) = ow
  next_loop({ALLA}, f0, f1,
    Wh.ord_fed_2(f1, {O1}, {FB[0]}, O, b1, low1, n1, x, y, {WK(1)},
      Wh.ord_fed_1(f0, order, {bt(1)}, O, b0, low0, n0, x, y, {WK(0)}, od)),
''' + ''.join(f"    Pw.in_belt(f{i}, rsS, N, q, C1, ew{i}, gn{i}, gp{i}, g{i}, c{i}, Nat.mul(r, D), {LG}, {HO[i]}, Fi.fill_in(f{i}, rsS, On.slow(), mS, okS, iS, jS, gn{i}, gp{i}, g{i}, q, ew{i}, N, fq{i}, fg{i}, fn{i}, hq, hm, C1, Nat.mul(r, D), {HO[i]}, lag, l{i}, c{i}, b{i}, low{i}, n{i}, {('o0', 'oo1')[i]}, e{i}, i{i}, h{i})),\n" for i in range(2)) + f'''    lf, o1, lt, cold, se)

def next_with({ALL}, pd: Poured({LA}), ow: Owed({TICK}, {GUA}, c0, c1, g0, g1), od: {ORD0}, i0: {INN(0)}, i1: {INN(1)}, lf: Be.Left(tm, r, p), {OS}, {EB}) -> {GOAL(TICK)}:
  (+f0, r0) = pd
  (+f1, r1) = r0
  (+eq, r2) = r1
  (h0, h1) = r2
  %Equal.sym(G.After, {TICK}, {CLOSE}, eq) : {GOAL('_')}
  %Equal.sym(Nat, {LC(0)}, {m(0)}, {LQ(0)}) : {GOALM([owe(0, '_'), owe(1, LC(1))])}
  %Equal.sym(Nat, {LC(1)}, {m(1)}, {LQ(1)}) : {GOALM([owe(0, m(0)), owe(1, '_')])}
  next_from({ALLA}, f0, f1, h0, h1,
    (%{LQ(0)} : {OW(lambda i: ['_', m(1)][i])}
     %{LQ(1)} : {OW(lambda i: [LC(0), '_'][i])}
     %eq : Owed(_, {GUA}, c0, c1, g0, g1)
     ow), od, i0, i1, lf, o1, lt, cold, se, e0, e1)

# ONE TICK OF THE 4x2. The state before is quiet; every inlet owes at most gp afterwards.
def next({ALL}, +qu: Wh.Quiet(tm, {A(NUM)}, ew0, ew1, g0, g1, s, c, p, tn, {bt(0)}, {bt(1)}, O, x, y, order, r, lag, lagS, l0, l1),
  cold: Lo.Cold(Lo.power(late, {TK}), {LG}, top), ow: Owed({TICK}, {GUA}, c0, c1, g0, g1)) -> {GOAL(TICK)}:
{opn('qu', ['od', '+i0', '+i1', 'lf', 'o1', '+lt', 'se', '+e0', '+e1'])}  next_with({ALLA}, poured({LA}, okS, {', '.join(f'Pn.wait_of(b{i}, low{i}, n{i}, rsS, N, q, C1, {CR[i]}, Nat.mul(r, D), lag, {HO[i]}, i{i})' for i in range(2))},
      {', '.join(f'Pn.place_of(b{i}, low{i}, n{i}, rsS, N, q, C1, {CR[i]}, Nat.mul(r, D), lag, {HO[i]}, i{i})' for i in range(2))}),
    ow, od, i0, i1, lf, o1, lt, cold, se, e0, e1)
'''
open(f'{HERE}/src_bend/BlastNext.bend', 'w').write(s)
