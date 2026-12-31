# Writes src_bend/WeaverPairWhole.bend: from the state of the 4x3 with two weavers between two ticks to the next one.
from pairlib import *
def lin(goal, *hy, **at): return '@lin{{ ' + ' ||| '.join([goal] + [f'{h} :: {p}' for h, p in hy] + [f'{k} := {v}' for k, v in at.items()]) + ' }}'
NUMQ = [z for z in NUM if z[0] in 'rsI rsO N D q qc C1 C2 V top tq'.split()]
EW = [(f'ew{i}', 'Nat') for i in range(2)]; GD = [(f'g{i}', 'Nat') for i in range(2)]
QD = MX + [(n, 'On.Bt') for n in 'LSO'] + [(n, 'Nat') for n in 'xy'] + [('order', '+List<Nat>')] + [(n, 'Nat') for n in 'r0 r1 m lag lagS l0 l1'.split()]
M2 = mx('0') + ', ' + mx('1')
def W(L='L', S='S', todo='order', sold='0n', done='Nil{}'): return f'Pa.work({M2}, {L}, {S}, O, x, y, {done}, {todo}, {sold})'
def cells(L='L', S='S'): return f'Pa.cells({M2}, {L}, {S}, O, x, y)'
def ORD(todo='order', **k): return f"Od.Ord(48n, Nil{{}}, {todo}, 1n, 1n, {aw(**k)}, {aw(**k)}, {naps('Iv.', **k)}, {SL()})"
CR = [f'Cr.credit(l{i}, g{i}, {q}, ew{i})' for i, q in enumerate(('q', 'qc'))]
RSUM = 'Nat.add(r0, r1)'
IB = lambda X, E, u, lag='lag', bt=None: f"Lo.In_b({bt or X}, rsI, N, {IN[X][1]}, {IN[X][2]}, {E}, Nat.mul({RSUM}, D), {lag}, Nat.add({IN[X][4]}0, {IN[X][4]}1), {u})"
IDP = 'Id{' + ', '.join('+' + n for n, _ in QD) + '}'
QP = ['T.Le(%s, Nat.mul(5n, %s))' % (c, q) for c, q in zip(CR, ('q', 'qc'))]
def both(xs):
    s = xs[-1]
    for x in reversed(xs[:-1]): s = f'M.Both({x},\n    {s})'
    return s
def tup(xs):
    s = xs[-1]
    for x in reversed(xs[:-1]): s = f'({x}, {s})'
    return s
SELL = lambda lagS='lagS', lag='lag': f'Iv.Sell(tm, {lagS}, {RSUM}, D, {lag}, Nat.add(Lo.held(O), Nat.add(k0, k1)), V)'
CAPS = 'M.Both(Iv.Cap(a0, s0), Iv.Cap(a1, s1))'; LEFTS = 'M.Both(Be.Left(tm, r0, p0), Be.Left(tm, r1, p1))'
E_ = 'till(clock)'
FRS = lambda lag='lag', ul='0n', ua='0n', ub='0n', L='L': f"M.Both({fresh(0, ua, lag=lag, L=L, ul=ul)}, {fresh(1, ub, lag=lag, L=L, ul=ul)})"
QT = [ORD(), CAPS, IB('L', CR[0], '0n'), IB('S', CR[1], '0n'), LEFTS, f'Ex.Out(O, rsO, m, {E_}, 0n)', f'Ex.Pend(m, {E_}, k0, k1, r0, r1, 0n, 0n)',
  f'M.Both(Ex.Calm(m, {E_}, 0n, k0), Ex.Calm(m, {E_}, 0n, k1))', 'T.Le(lag, top)', FRS(), SELL()] + QP
QH = '+tm: M.Timing, ' + dec(NUMQ) + ', ' + dec(EW + GD); QHA = 'tm, ' + arg(NUMQ) + ', ' + arg(EW + GD)
T_ = 'B.tick_of(B.later(clock), warm)'
NEXT = lambda e, clock='clock': f'Next({QHA}, {clock}, g0_, g1_, sum0, lag0, {e})'
out = IMP2 + f'''import ./WeaverFeed.bend as Fe
import ./WeaverFill.bend as Fi
import ./WeaverPairInv.bend as Iv
import ./WeaverPairLoop.bend as Pl
import ./WeaverPairTick.bend as Tk
import ./PyraCredit.bend as Cr
import ./WeaverWhole.bend as Wh
import ./AnySupply.bend as S

# From the state of the 4x3 with two weavers between two ticks to the state after the
# next one, and what the tick made.
# Written by explore/phase/gen_pairwhole.py and fill.py.

# ---- The weavers offer from their stores in every fifth tick ----

# How many ticks after the tick at this clock such a tick comes (0: it was one).
def till(clock: Nat) -> Nat:
  match clock:
''' + ''.join(f'    case {k}n:\n      {(-k) % 5}n\n' for k in range(19)) + f'''    case 19n+k:
      1n

# One tick on.
def e_on(e: Nat) -> Nat:
  match e:
    case 0n:
      4n
    case 1n+j:
      j

def m_on(m: Nat, e: Nat) -> Nat:
  match e:
    case 0n:
      A.pred(m)
    case 1n+j:
      m

def till_on(clock: Nat) -> {{till(B.later(clock)) == e_on(till(clock)) : Nat}}:
  match clock:
''' + ''.join(f'    case {k}n:\n      {{==}}\n' for k in range(19)) + f'''    case 19n+k:
      {{==}}

def till_fire(clock: Nat, +warm: Bool) -> {{B.fire_of({T_}) == Nat.is_eq(till(B.later(clock)), 0n) : Bool}}:
  match clock:
''' + ''.join(f'    case {k}n:\n      {{==}}\n' for k in range(19)) + f'''    case 19n+k:
      {{==}}

def due_on(m: Nat, e: Nat) -> T.Le(Ex.due(m, e, 0n), Ex.due(m_on(m, e), e_on(e), 1n)):
  match m e:
    case 0n 0n:
      {{==}}
    case 0n 1n++j:
      Ta.pred_le(1n+Nat.add(j, 0n), Nat.add(j, 1n), {lin('1 + (j + 0) <= j + 1')})
    case 1n++i 0n:
      Ta.pred_le(Nat.add(5n+Nat.mul(i, 5n), 0n), Nat.add(Nat.mul(i, 5n), 5n), {lin('(5 + x) + 0 <= x + 5', x='Nat.mul(i, 5n)')})
    case 1n++i 1n++j:
      Ta.pred_le(Nat.add(5n+Nat.mul(i, 5n), 1n+Nat.add(j, 0n)), Nat.add(5n+Nat.mul(i, 5n), Nat.add(j, 1n)), {lin('(5 + x) + (1 + (j + 0)) <= (5 + x) + (j + 1)', x='Nat.mul(i, 5n)')})

def way_on(+b: Li.Pos, +low: U32, +rs: {PG}, +m: Nat, +e: Nat, w: Ex.Way(b, low, rs, m, e, 0n)) -> Ex.Way(b, low, rs, m_on(m, e), e_on(e), 1n):
  (+v, kg) = w
  (k, +g) = kg
  (v, (k, A.le_trans(v, Ex.due(m, e, 0n), Ex.due(m_on(m, e), e_on(e), 1n), g, due_on(m, e))))

def awake_way(+b: Li.Pos, +low: U32, +rs: {PG}, +m: Nat, +e: Nat, +n: Nat, +z: {{n == 0n : Nat}}, w: Ex.Way(b, low, rs, m, e, 1n)) -> Ex.Way(b, low, rs, m, e, Or.awake(n)):
  %Equal.sym(Nat, n, 0n, z) : Ex.Way(b, low, rs, m, e, Or.awake(_))
  w

def out_on(O: On.Bt, +rs: {PG}, +m: Nat, +e: Nat, +i: M.Yes(Ta.at(rs, {Z}, Li.P0{{}}, M.one())), +j: {{Ta.wait(rs, {Z}) == 0n : Nat}}, o: Ex.Out(O, rs, m, e, 0n)) -> Ex.Out(O, rs, m_on(m, e), e_on(e), Or.awake(Lo.nap(O))):
  match O:
    case On.Bt{{Li.P0{{}}, +low, +n}}:
      (d, w) = o
      out_dry(low, n, rs, m_on(m, e), e_on(e), i, j, d)
''' + ''.join(f'''    case On.Bt{{Li.P{k}{{{', '.join('+h%d' % a for a in range(k))}}}, +low, +n}}:
      (+d, w) = o
      (d, awake_way(Li.P{k}{{{', '.join('h%d' % a for a in range(k))}}}, low, rs, m_on(m, e), e_on(e), n, d, way_on(Li.P{k}{{{', '.join('h%d' % a for a in range(k))}}}, low, rs, m, e, w)))
''' for k in (1, 2, 3)) + f'''
def none_held(k: Nat, +h: Ex.Calm(0n, 0n, 0n, k)) -> {{k == 0n : Nat}}:
  match k:
    case 0n:
      {{==}}
    case 1n+j:
      Empty.absurd({{1n+j == 0n : Nat}}, h)

def pend_on(m: Nat, e: Nat, +k0: Nat, +k1: Nat, +r0: Nat, +r1: Nat, +h: Ex.Pend(m, e, k0, k1, r0, r1, 0n, 0n), +ca: Ex.Calm(m, e, 0n, k0), +cb: Ex.Calm(m, e, 0n, k1)) -> Ex.Pend(m_on(m, e), e_on(e), k0, k1, r0, r1, 1n, 1n):
  match m e:
    case 0n 0n:
      %Equal.sym(Nat, k0, 0n, none_held(k0, ca)) : Ex.Pend(0n, 4n, _, k1, r0, r1, 1n, 1n)
      %Equal.sym(Nat, k1, 0n, none_held(k1, cb)) : Ex.Pend(0n, 4n, 0n, _, r0, r1, 1n, 1n)
      {lin('70 <= 86 + 3*(r0 + r1)')}
    case +m 1n++j:
      {lin('240*(k0 + k1) + (80*m + (16*j + 3*(1 + 1))) <= 86 + 3*(r0 + r1)', ('240*(k0 + k1) + (80*m + (16*(1 + j) + 3*(0 + 0))) <= 86 + 3*(r0 + r1)', 'h'))}
    case 1n++i 0n:
      {lin('240*(k0 + k1) + (80*i + (16*4 + 3*(1 + 1))) <= 86 + 3*(r0 + r1)', ('240*(k0 + k1) + (80*(1 + i) + (16*0 + 3*(0 + 0))) <= 86 + 3*(r0 + r1)', 'h'))}

def calm_new(m: Nat, e: Nat, +k: Nat) -> Ex.Calm(m, e, 1n, k):
  match m e:
    case 0n 0n:
      Unit{{}}
    case 0n 1n+j:
      Unit{{}}
    case 1n+i e:
      Unit{{}}

# ---- The state between two ticks ----

type Id is Data:
  Id{{{', '.join(f'{n}: {t}' for n, t in QD)}}}

def state_of(w: Id, clock: Nat, warm: Bool) -> G.State:
  match w:
    case Id{{{arg(QD)}}}:
      G.State{{{cells()}, order, [l0, l1], clock, warm, False{{}}}}

def Quiet({QH}, +clock: Nat, {dec(QD)}) -> Data:
  {both(QT)}

def Quiet_id({QH}, +clock: Nat, w: Id) -> Data:
  match w:
    case {IDP}:
      Quiet({QHA}, clock, {arg(QD)})

''' + ''.join(f'''def {n}_of(w: Id) -> {t}:
  match w:
    case Id{{{arg(QD)}}}:
      {v}

''' for n, t, v in (('lag', 'Nat', 'lag'), ('lagS', 'Nat', 'lagS'), ('craft_0', 'U32', 'p0'), ('craft_1', 'U32', 'p1')))
out = out.replace('def out_on(', f'''def out_dry(+low: U32, +n: Nat, +rs: {PG}, +m: Nat, +e: Nat, +i: M.Yes(Ta.at(rs, {Z}, Li.P0{{}}, M.one())), +j: {{Ta.wait(rs, {Z}) == 0n : Nat}}, d: In.Dry(Li.P0{{}}, low, n)) -> Ex.Out(On.Bt{{Li.P0{{}}, low, n}}, rs, m, e, Or.awake(n)):
  (+lo, le) = d
  ((lo, le), (%Equal.sym(U32, low, M.one(), lo) : Ex.Way(Li.P0{{}}, _, rs, m, e, Or.awake(n)); Ex.way_empty(rs, m, e, Or.awake(n), i, j)))

def out_on(''', 1)
# ---- the order through the feeds
for X, i in (('L', 6), ('S', 7)):
    o = [k for k in 'LS' if k != X]; k1, k2, kf = {X: 'On.Bt{b, low, n}'}, {X: 'On.Bt{b2, low2, n2}'}, {X: 'Fe.belt_of(f)'}
    nm = {n: f"Or.slept({'Lo.nap(%s)' % n if n in 'LSO' else n})" for n in 'LSOxy' if n != X}
    su = lambda v: 'oL + (oS + (oO + (ox + oy)))'.replace('o' + X, v)
    A2 = aw(**k2).replace('Or.awake(Lo.nap(On.Bt{b2, low2, n2}))', '_')
    out += f'''def ord_fed_{i}(f: Fe.Fr, +todo: +List<Nat>, {', '.join(f'+{k}: On.Bt' for k in o)}, +O: On.Bt, +b: Li.Pos, +low: U32, +n: Nat, +x: Nat, +y: Nat, w: Wt.Woke(f, n), h: {ORD('todo', **k1)}) ->
    {ORD(f'M.wake(Fe.woke(Fe.went(f), n), {i}n, todo)', **kf)}:
  match f:
    case Fe.Fr{{+lv, +count, +b2, +low2, +n2, +k}}:
      (+w1, +w2) = w
      %w1 : Od.Ord(48n, Nil{{}}, M.wake(Fe.woke(k, n), {i}n, todo), 1n, 1n, {A2}, {A2}, {naps('Iv.', **k2)}, {SL()})
      Tk.ord_woke_{i}(Fe.woke(k, n), todo, 1n, 1n, {aw(**k1)}, {aw(**k1)}, {naps('Iv.', **k1)}, {SL()}, {naps('Iv.', **k2)}, h,
        {lin('w + (' + su('sn') + ') <= ' + su('so'), ('w + sn <= so', 'w2'), w='M.ones(Fe.woke(k, n))', sn='Or.slept(n2)', so='Or.slept(n)', **{'o' + n: v for n, v in nm.items()})}, Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n)))

'''
# ---- into the loop
MID = [z for z in ENV if z[0] != 't'] + [('clock', 'Nat'), ('warm', 'Bool')]
EN = 'till(B.later(clock))'
def ctx(E0='E0', E1='E1', t=T_, e=EN, g0='p0', g1='p1', s='Nat.add(lagS, N)', l='Nat.add(lag, N)'):
    return arg(ENV + NUM, t=t, e=e, E0=E0, E1=E1, g0=g0, g1=g1, sum0=s, lag0=l)
E3 = '+E0: Nat, +E1: Nat'
MO = f'm_on(m, {E_})'
ST0 = lambda todo: 'Iv.St{' + arg(ST, done='Nil{}', todo=todo, sold='0n', m=MO, lag='Nat.add(lag, N)', lagS='Nat.add(lagS, N)', w0='0n', w1='0n', ua='1n', ub='1n', ul='Or.awake(Lo.nap(L))', us='Or.awake(Lo.nap(S))', uo='Or.awake(Lo.nap(O))') + '}'
FT = lambda i: f"Pc.fresh_tick(D, tq, lag, N, a{i}, r{i}, Pc.lead_of(L), Pc.lead_of(L), Or.awake(Lo.nap(L)), A.le_refl(Pc.lead_of(L)), Lo.slept_most(Bool.not(Nat.is_eq(Lo.nap(L), 60n))), fN, {'fa' if i == 0 else 'fb'})"
QB = [z for z in QD if z[0] not in ('l0', 'l1')]
out += f'''# ---- Into the update loop ----

def sell_up(tm: M.Timing, +lagS: Nat, +r: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat, +N: Nat, h: Iv.Sell(tm, lagS, r, D, lag, n, V)) -> Iv.Sell(tm, Nat.add(lagS, N), r, D, Nat.add(lag, N), n, V):
  match tm:
    case M.Nominal{{}}:
      sell_up.at(Nat.mul(r, D), Nat.mul(n, V), lagS, D, lag, N, h)
    case M.Float{{}}:
      Unit{{}}

def begun({dec(MID + NUMQ)}, {E3}, {dec(QB)}, +iO: M.Yes(Ta.at(rsO, {Z}, Li.P0{{}}, M.one())), +jO: {{Ta.wait(rsO, {Z}) == 0n : Nat}}, +fN: T.Le(N, Nat.mul(2n, D)),
  h: {ORD()}, cq: {CAPS}, iL: {IB('L', 'E0', 'Or.awake(Lo.nap(L))', 'Nat.add(lag, N)')}, iS: {IB('S', 'E1', 'Or.awake(Lo.nap(S))', 'Nat.add(lag, N)')}, fr: {FRS()},
  lf: {LEFTS}, o: Ex.Out(O, rsO, m, {E_}, 0n), +pe: Ex.Pend(m, {E_}, k0, k1, r0, r1, 0n, 0n), +ka: Ex.Calm(m, {E_}, 0n, k0), +kb: Ex.Calm(m, {E_}, 0n, k1), +lt: T.Le(lag, top), cold: Lo.Cold(Lo.power(late, {T_}), Nat.add(lag, N), tq), se: {SELL()}) ->
    Iv.Inv_st({ctx()}, 48n, {ST0('order')}):
  (fa, fb) = fr
  {tup(['h', 'cq', 'iL', 'iS', 'lf',
    f'(%Equal.sym(Nat, {EN}, e_on({E_}), till_on(clock)) : Ex.Out(O, rsO, {MO}, _, Or.awake(Lo.nap(O))); out_on(O, rsO, m, {E_}, iO, jO, o))',
    f'(%Equal.sym(Nat, {EN}, e_on({E_}), till_on(clock)) : Ex.Pend({MO}, _, k0, k1, r0, r1, 1n, 1n); pend_on(m, {E_}, k0, k1, r0, r1, pe, ka, kb))',
    f'(calm_new({MO}, {EN}, k0), calm_new({MO}, {EN}, k1))', lin('lag + N <= top + 2*D', ('lag <= top', 'lt'), ('N <= 2*D', 'fN')), '(' + FT(0) + ', ' + FT(1) + ')', 'cold',
    f'sell_up(tm, lagS, {RSUM}, D, lag, Nat.add(Lo.held(O), Nat.add(k0, k1)), V, N, se)', lin('lagS + N <= (lagS + N) + 0'), lin('lag + N <= (lag + N) + 0'), '(({==}, {==}), ({==}, {==}))'])}

# ---- Out of the update loop ----

# What a tick makes of a quiet state: the next quiet state w, sold items, and w0, w1 = 1
# where a weaver worked. h0, h1: what each inlet owed.
def Next({QH}, +clock: Nat, +g0_: U32, +g1_: U32, +sum0: Nat, +lag0: Nat, +e: G.After) -> Data:
  Sigma<&2, &2, Id, w => Sigma<&2, &2, Nat, sold => Sigma<&2, &2, Nat, w0 => Sigma<&2, &2, Nat, w1 => M.Both({{e == G.After{{state_of(w, clock, True{{}}), sold}} : G.After}}, M.Both(Quiet_id({QHA}, clock, w),
    M.Both(T.Le(sum0, Nat.add(lagS_of(w), Nat.mul(sold, V))), M.Both(T.Le(lag0, Nat.add(lag_of(w), Nat.mul(Nat.add(w0, w1), D))), M.Both(Lo.Did(0n, w0, craft_0_of(w), g0_, tm), Lo.Did(0n, w1, craft_1_of(w), g1_, tm))))))>>>>

'''.replace('def sell_up(', f'''def sell_up.at(+rD: Nat, +nV: Nat, +lagS: Nat, +D: Nat, +lag: Nat, +N: Nat, +h: T.Le(Nat.add(lagS, rD), Nat.add(lag, Nat.add(nV, Nat.mul(238n, D))))) -> T.Le(Nat.add(Nat.add(lagS, N), rD), Nat.add(Nat.add(lag, N), Nat.add(nV, Nat.mul(238n, D)))):
  {lin('lagS + N + rD <= lag + N + (nV + 238*D)', ('lagS + rD <= lag + (nV + 238*D)', 'h'))}

def sell_up(''', 1)
V4 = ['vl', 'vs', 'vo']; REV = 'List.reverse.go(&2, Nat, done, Nil{})'
KS = [('Tu.Of{0n}', '1n', 'ua'), ('Tu.Of{1n}', '1n', 'ub'), ('Tu.Of{6n}', 'vl', 'ul'), ('Tu.Of{7n}', 'vs', 'us'), ('Tu.Of{8n}', 'vo', 'uo'), ('Tu.Past{12n}', '0n', '0n')]
uv = ', '.join(f'+{u}: Nat' for u in UN + V4); uva = ', '.join(UN + V4)
seat = lambda k, v: f'Or.Seat({k}, Nil{{}}, {REV}, {v}, {v})'
out += f'''def Turned(+done: +List<Nat>, {uv}, +s: Nat, +o: Nat) -> Data:
  M.Both(Od.Ord(48n, Nil{{}}, {REV}, 1n, 1n, vl, vs, vo, vl, vs, vo, s, o), {'M.Both({ua == 0n : Nat}, M.Both({ub == 0n : Nat}, M.Both({ul == 0n : Nat}, M.Both({us == 0n : Nat}, {uo == 0n : Nat}))))'})

def ord_turned.at(+done: +List<Nat>, {uv}, +s: Nat, +o: Nat, {', '.join(f't{i}: M.Both({seat(k, v)}, {{{u} == 0n : Nat}})' for i, (k, v, u) in enumerate(KS))}, rf: M.Both(Or.Room(Nil{{}}, {REV}, s, 12n), Or.Fuel({REV}, o, 48n))) -> Turned(done, {uva}, s, o):
{''.join(f'  (a{i}, b{i}) = t{i}' + chr(10) for i in range(6))}  ({tup([f'a{i}' for i in range(6)] + ['rf'])}, {tup([f'b{i}' for i in range(5)])})

# A list with nothing left to visit: the visited blocks are the next tick's order.
def ord_turned(+f: Nat, +done: +List<Nat>, {uv}, +s: Nat, +o: Nat, h: Od.Ord(f, done, Nil{{}}, {uva}, s, o), +go: T.Le(o, 1n)) -> Turned(done, {uva}, s, o):
  (ha, r0) = h
  (hb, r1) = r0
  (hl, r2) = r1
  (hs, r3) = r2
  (ho, r5) = r3
  (hp, r6) = r5
  (+hr, hf) = r6
  +w = {{{REV} : +List<Nat>}}
  +room = {{(%Equal.sym(Nat, Tu.tally(w, Tu.Each{{}}), Nat.add(Tu.tally(done, Tu.Each{{}}), 0n), Tu.tally_turn(done, Nil{{}}, Tu.Each{{}})) : T.Le(Nat.add(_, s), 12n); {lin('d + 0 + s <= 12', ('d + (0 + s) <= 12', 'hr'), d='Tu.tally(done, Tu.Each{})')}) : Or.Room(Nil{{}}, w, s, 12n)}}
  ord_turned.at(done, {uva}, s, o, {', '.join(f'Wh.turned({k}, done, {v}, {u}, {h})' for (k, v, u), h in zip(KS, ('ha', 'hb', 'hl', 'hs', 'ho', 'hp')))}, (room, Tk.fuel_room(w, s, o, room, go)))

# ---- One tick ----

'''
XT = '+e: Nat'
PP = '+g0_: U32, +g1_: U32, +sum0: Nat, +lag0: Nat'
STQ = [z for z in ST if z[0] != 'todo']; L3 = [('l0', 'Nat'), ('l1', 'Nat')]
CX2 = arg(ENV + NUM, e='till(clock)', E0=CR[0], E1=CR[1], g0='g0_', g1='g1_')
BASE = dec(ENV + NUMQ) + ', ' + dec(EW + GD) + ', ' + PP + ', +clock: Nat'; BASEA = arg(ENV + NUMQ) + ', ' + arg(EW + GD) + ', g0_, g1_, sum0, lag0, clock'
EES = ', '.join(f'+ee{i}: {QP[i]}' for i in range(2))
CLO = lambda w: f'G.close(G.Pour{{[l0, l1], {w}}}, clock, False{{}})'
EE = 'till(clock)'
ps = body(done='done', o=SL(), pre='Iv.')
def ty(u, x): return x
INVT = {'cq': CAPS, 'iL': IB('L', CR[0], 'ul'), 'iS': IB('S', CR[1], 'us'), 'lf': LEFTS, 'o': f'Ex.Out(O, rsO, m, {EE}, uo)', 'pe': f'Ex.Pend(m, {EE}, k0, k1, r0, r1, ua, ub)', 'kz': f'M.Both(Ex.Calm(m, {EE}, ua, k0), Ex.Calm(m, {EE}, ub, k1))',
  'lt': 'T.Le(lag, Nat.add(top, Nat.mul(Nat.add(ua, ub), D)))', 'xf': FRS('lag', 'ul', 'ua', 'ub'), 'se': SELL(), 'hs': 'T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V)))', 'hl': 'T.Le(lag0, Nat.add(lag, Nat.mul(Nat.add(w0, w1), D)))', 'di': 'M.Both(Lo.Did(ua, w0, p0, g0_, tm), Lo.Did(ub, w1, p1, g1_, tm))'}
IDN = 'Id{' + arg(QD, order=REV) + '}'
rw = lambda law, t, h: f'(%{law} : {t}; {h})'
out += f'''def quiet_after({BASE}, +f: Nat, {dec(STQ)}, {dec(L3)}, {EES}, tu: Turned(done, {us()}, {aw()}, {naps('Iv.')}, {SL()}), {', '.join(f'{k}: {v}' for k, v in INVT.items())}) -> {NEXT(CLO(W(todo='Nil{}', sold='sold', done='done')))}:
  (od, z0) = tu
  (+ea, z1) = z0
  (+eb, z2) = z1
  (+el, z3) = z2
  (es, eo) = z3
  ({IDN}, (sold, (w0, (w1, ({{==}}, ({tup(['od', 'cq',
    rw('el', IB('L', CR[0], '_'), 'iL'), rw('es', IB('S', CR[1], '_'), 'iS'), 'lf', rw('eo', f'Ex.Out(O, rsO, m, {EE}, _)', 'o'),
    f'(%ea : Ex.Pend(m, {EE}, k0, k1, r0, r1, _, 0n); %eb : Ex.Pend(m, {EE}, k0, k1, r0, r1, ua, _); pe)',
    f'(%ea : M.Both(Ex.Calm(m, {EE}, _, k0), Ex.Calm(m, {EE}, 0n, k1)); %eb : M.Both(Ex.Calm(m, {EE}, ua, k0), Ex.Calm(m, {EE}, _, k1)); kz)',
    '(no_more(lag, top, D, (%ea : T.Le(lag, Nat.add(top, Nat.mul(Nat.add(_, 0n), D))); %eb : T.Le(lag, Nat.add(top, Nat.mul(Nat.add(ua, _), D))); lt)))', f"(%el : {FRS('lag', '_')}; %ea : {FRS('lag', 'ul', '_')}; %eb : {FRS('lag', 'ul', 'ua', '_')}; xf)", 'se', 'ee0', 'ee1'])},
    (hs, (hl, (%ea : M.Both(Lo.Did(_, w0, p0, g0_, tm), Lo.Did(0n, w1, p1, g1_, tm)); %eb : M.Both(Lo.Did(ua, w0, p0, g0_, tm), Lo.Did(_, w1, p1, g1_, tm)); di)))))))))

# The loop has ended: xx is its last state.
def looped({BASE}, +f: Nat, {dec(L3)}, {EES}, xx: Iv.St, em: M.Yes(Pl.empty(Pl.todo_of(xx))), inv: Iv.Inv_st({CX2}, f, xx)) -> {NEXT(CLO('Iv.work_st(xx)'))}:
  match xx:
    case Iv.St{{{', '.join('Nil{}' if n == 'todo' else '+' + n for n, _ in ST)}}}:
{split('      ')}      quiet_after({BASEA}, f, {arg(STQ)}, l0, l1, ee0, ee1,
        ord_turned(f, done, {us()}, {aw()}, {naps('Iv.')}, {SL()}, vo, Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n))), vq, vl, vs, vk, vu, vp, vz, vw, vx, ve, vm, vn, vd)
    case Iv.St{{{', '.join('Con{i, rest}' if n == 'todo' else '+' + n for n, _ in ST)}}}:
      Empty.absurd({NEXT(CLO(W(todo='i <> rest', sold='sold', done='done')))}, M.clash(em))

def ended({BASE}, {dec(L3)}, {EES}, +w: G.Work, en: Pl.End({CX2}, w)) -> {NEXT(CLO('w'))}:
  (+f, r1) = en
  (+xx, r2) = r1
  (+e_, r3) = r2
  (em, inv) = r3
  %Equal.sym(G.Work, w, Iv.work_st(xx), e_) : {NEXT(CLO('_'))}
  looped({BASEA}, f, l0, l1, ee0, ee1, xx, em, inv)
'''.replace('def quiet_after(', f'''def no_more(+lag: Nat, +top: Nat, +D: Nat, +h: T.Le(lag, Nat.add(top, Nat.mul(Nat.add(0n, 0n), D)))) -> T.Le(lag, top):
  {lin('lag <= top', ('lag <= top + 0', 'h'))}

def quiet_after(''', 1)
out = out.replace('Wt.Woke', 'Tkk.Woke').replace('import ./WeaverPairTick.bend as Tk\n', 'import ./WeaverPairTick.bend as Tk\nimport ./WeaverTick.bend as Tkk\n')
if __name__ == '__main__': open('explore/phase/src_bend/WeaverPairWhole.bend', 'w').write(out)
