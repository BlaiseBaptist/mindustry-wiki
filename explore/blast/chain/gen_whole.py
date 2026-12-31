# Writes model/BlastChainWhole.bend: from the state of the 4x3 between two ticks, through the update loop, to the next.
from names import *
sys.path.insert(0, HERE)
import gen_loop as g
from gen_loop import LN, UN_, VS, PG, FACT, SEQ, NEED, su, both, nest, dc, ar, IDX
INL = ['K', 'L', 'S', 'D']; NO = {X: j for j, X in enumerate(INL)}         # the inlets in the order of their feeds
A = args; TK = 'B.tick_of(B.later(clock), warm)'
NUMQ = [z for z in g.NUM if z[0] in 'rsS rsK rsO N J qh qk CC topP topB'.split()]; NUM = dc(NUMQ); NA = ar(NUMQ)
ENV = '+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>'; CTX = f'{ENV}, +clock: Nat, +warm: Bool, {NUM}, +Sa: Nat, +m0: Nat'; CTXA = A(CTX)
MIXD = dec(MP + MB); GH = '+rP: Nat, +rB: Nat, +nP: Nat, +nB: Nat, +kP: Nat, +kB: Nat, +g: Nat'; LV = ', '.join(f'+l{i}: Nat' for i in range(4))
QD = f'{MIXD}, {BT}, {XS}, +order: +List<Nat>, {GH}, {LV}'
EW = ', '.join(f'+ew{i}: Nat' for i in range(4)); GD = ', '.join(f'+g{i}: Nat' for i in range(4)); EWA, GDA = A(EW), A(GD)
SN = 'Nat.add(Sa, N)'
def lag(m, S='Sa'): return f'Nat.sub({S}, Nat.mul(n{m}, J))'
def AW(**k): return ', '.join(f'Or.awake(Lo.nap({k.get(X, X)}))' for X in BELTS)
def NAPS(**k): return f"Bp.naps({', '.join(k.get(n, n) for n in SEQ)})"
SLO = 'Or.slept(Lo.nap(O))'
def ORD(todo, **k): return f'Co.Ord(60n, Nil{{}}, {todo}, 1n, 1n, {AW(**k)}, {AW(**k)}, {NAPS(**k)}, {SLO})'
def CR(X, l=None, g_=None): i = NO[X]; return f'Cr.credit(l{i}, g{i}, {LN[X][4]}, ew{i})'
def Q5(X): return f'Nat.mul(5n, {LN[X][4]})'
def INB(X, e, lg, u, x=None):
    c, rs, m, sp, q, C, E, mk = LN[X]
    return f'Lo.In_b({x or X}, {rs}, N, {q}, {C}, {e}, Nat.mul(r{mk}, J), {lg}, {c}, {u})'
GHO = [f'Ck.Ghost(tm, n{m}, k{m}, p{m}, r{m})' for m in 'PB']
def QUIET(S='Sa', m='m0', clk='clock'):
    return [ORD('order')] + [INB(X, CR(X), lag(LN[X][7], S), '0n') for X in INL] + GHO + [f'T.Le({lag(k, S)}, top{k})' for k in 'PB'] + \
      [f'T.Le(kB, Nat.add({m}, Lo.held(O)))', 'Ws.Cnt(kP, kB, y, e)', 'Ws.Pot(y, e, rB, 1n, g)', 'Lo.Out(O, rsO, rB, 0n, 0n)', f'T.Le(g, Ws.dial({clk}))'] + [f'T.Le({CR(X)}, {Q5(X)})' for X in INL]
QN = ['od'] + [f'+i{X}' for X in INL] + ['+hgP', '+hgB', '+tP1', '+tB1', '+hc', '+hk', '+hp', 'ho', '+hd'] + [f'+ee{i}' for i in range(4)]
IMP = '''import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./BlastChainClock.bend as Ck
import ./BlastChainFeed.bend as Bf
import ./BlastChainLoop.bend as Bp
import ./BlastChainMix.bend as Bm
import ./BlastChainOrder.bend as Co
import ./BlastChainPlant.bend as Pl
import ./BlastChainSteps.bend as Cs
import ./BlastChainStore.bend as Ws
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
W = lambda todo, **k: work(**{'todo': todo, 'sold': '0n', 'done': 'Nil{}', **k})
LVA = A(LV)
def opn(var, ns, ind='  '):
    o, pv = '', var
    for j, n in enumerate(ns[:-1]):
        nx = ns[-1] if j == len(ns) - 2 else f'x_{j}'
        o += f'{ind}({n}, {nx}) = {pv}\n'; pv = nx
    return o
STATE = lambda clk='clock', w='warm', **k: f'G.State{{{cells(**k)}, order, [{LVA}], {clk}, {w}, False{{}}}}'
def LP(new=None, **k):   # the arguments of the loop's statements
    d = {'t': TK, 'Sa': SN, 'gd': 'Ws.dial(clock)', **{f'E{X}': CR(X) for X in INL}, **k}
    return ', '.join(d.get(n, n) for n, _ in g.ENV + g.NUM)
STARTG = dict(n0P='nP', n0B='nB', p0P='pP', p0B='pB')
def ST(todo, **k): return 'Bp.St{' + g.S_(**{'done': 'Nil{}', 'todo': todo, 'sold': '0n', 'lagP': lag('P', SN), 'lagB': lag('B', SN), 'wP': '0n', 'wB': '0n', 'u0': '1n', 'u1': '1n', **{f'u{IDX[X]}': f'Or.awake(Lo.nap({k.get(X, X)}))' for X in BELTS}, **k}) + '}'
if __name__ == '__main__':
    s = IMP.replace('IMPORTS\n', '').replace('import ./BlastChainFeed.bend as Bf\n', 'import ./BlastChainFeed.bend as Bf\n') + f'''# From the state of the 4x3 of BlastChainPlant.bend between two ticks to the state after the
# next one, and what the tick made. Written by explore/blast/chain/gen_whole.py.
#
# Between ticks a maker is behind by all that was asked (Sa) less what its steps (nP, nB) did.
# m0: the blast compound sold so far. g0 to g3: what each inlet owes.

type Id is Data:
  Id{{{QD.replace('+List', 'LIST').replace('+', '').replace('LIST', '+List')}}}

def state_of(w: Id, clock: Nat, warm: Bool) -> G.State:
  match w:
    case Id{{{A(QD)}}}:
      {STATE()}

def Quiet(+tm: M.Timing, {NUM}, {EW}, {GD}, +Sa: Nat, +m0: Nat, +clock: Nat, {QD}) -> Data:
  {both(QUIET())}

def Quiet_id(+tm: M.Timing, {NUM}, {EW}, {GD}, +Sa: Nat, +m0: Nat, +clock: Nat, w: Id) -> Data:
  match w:
    case Id{{{', '.join('+' + n for n in names(QD))}}}:
      Quiet(tm, {NA}, {EWA}, {GDA}, Sa, m0, clock, {A(QD)})

''' + ''.join(f'''def {nm}(w: Id) -> {ty}:
  match w:
    case Id{{{A(QD)}}}:
      {v}

''' for nm, ty, v in (('nP_of', 'Nat', 'nP'), ('nB_of', 'Nat', 'nB'), ('pP_of', 'U32', 'pP'), ('pB_of', 'U32', 'pB')))
    s += '# ---- The order through the feeds ----\n\n'
    for X in INL:
        i = IDX[X]; OPEN, NEW, K2 = 'On.Bt{b, low, n}', 'Fe.belt_of(f)', 'On.Bt{b2, low2, n2}'
        aw = f'Or.awake(Lo.nap({K2}))'; oth = [k for k in BELTS if k != X]
        s += f'''def ord_fed_{i}(f: Fe.Fr, +todo: +List<Nat>, {', '.join(f'+{k}: On.Bt' for k in oth)}, {XS}, +b: Li.Pos, +low: U32, +n: Nat, w: Tk.Woke(f, n), h: {ORD('todo', **{X: OPEN})}) ->
    {ORD(f'M.wake(Fe.woke(Fe.went(f), n), {i}n, todo)', **{X: NEW})}:
  match f:
    case Fe.Fr{{+lv, +count, +b2, +low2, +n2, +k}}:
      (+w1, +w2) = w
      %w1 : Co.Ord(60n, Nil{{}}, M.wake(Fe.woke(k, n), {i}n, todo), 1n, 1n, {AW(**{X: K2}).replace(aw, '_')}, {AW(**{X: K2}).replace(aw, '_')}, {NAPS(**{X: K2})}, {SLO})
      Bf.ord_woke_{i}(Fe.woke(k, n), todo, 1n, 1n, {AW(**{X: OPEN})}, {AW(**{X: OPEN})}, {NAPS(**{X: OPEN})}, {SLO}, {NAPS(**{X: K2})}, h,
        @lin{{{{ o + ({su(X, 'sn')}) <= {su(X, 'so')} ||| o + sn <= so :: w2 ||| o := M.ones(Fe.woke(k, n)) ||| sn := Or.slept(n2) ||| so := Or.slept(n) ||| {' ||| '.join(f"o{n} := Or.slept({'Lo.nap(%s)' % n if n in BELTS else n})" for n in SEQ if n != X)} }}}}, Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n)))

'''
    ES = ', '.join(f'+E{X}: Nat' for X in 'SKLD')
    BGD = f'{MIXD}, {BT}, {XS}, +todo: +List<Nat>, {GH}'
    wk = lambda X: f'Or.awake(Lo.nap({X}))'
    s += f'''# ---- Into the update loop ----

def dial_start(f: Bool, +most: Nat, +g: Nat, h: T.Le(g, most)) -> Ws.Dial(f, 1n, most, g):
  match f:
    case True{{}}:
      h
    case False{{}}:
      h

def begun({CTX}, {ES}, {BGD}, h: {ORD('todo')}, {', '.join(f"i{X}: {INB(X, f'E{X}', f'Nat.add({lag(LN[X][7])}, N)', wk(X))}" for X in INL)},
  hgP: {GHO[0]}, hgB: {GHO[1]}, +tP1: T.Le({lag('P')}, topP), +tB1: T.Le({lag('B')}, topB), hcP: Lo.Cold(Lo.power(late, {TK}), {lag('P', SN)}, topP), hcB: Lo.Cold(Lo.power(late, {TK}), {lag('B', SN)}, topB),
  hc: T.Le(kB, Nat.add(m0, Lo.held(O))), hk: Ws.Cnt(kP, kB, y, e), hp: Ws.Pot(y, e, rB, 1n, g), ho: Lo.Out(O, rsO, rB, 0n, 0n), hd: T.Le(g, Ws.dial(clock))) -> Bp.Inv_st({LP(**{f'E{X}': f'E{X}' for X in INL}, **STARTG)}, 60n, {ST('todo')}):
  +uP = {{Ws.behind_tick(Sa, J, nP, N, {lag('P')}, {{==}}) : T.Le({lag('P', SN)}, Nat.add({lag('P')}, N))}}
  +uB = {{Ws.behind_tick(Sa, J, nB, N, {lag('B')}, {{==}}) : T.Le({lag('B', SN)}, Nat.add({lag('B')}, N))}}
  ({g.packc(vo='h', vgP='hgP', vgB='hgB', veP='{==}', veB='{==}', vtP='@lin{{ x <= topP + (N + 0) ||| x <= y + N :: uP ||| y <= topP :: tP1 ||| x := %s ||| y := %s }}' % (lag('P', SN), lag('P')), vtB='@lin{{ x <= topB + (N + 0) ||| x <= y + N :: uB ||| y <= topB :: tB1 ||| x := %s ||| y := %s }}' % (lag('B', SN), lag('B')),
     vhP='hcP', vhB='hcB', vc='hc', vk='hk', vp='hp', vu='Pw.out_up(O, rsO, rB, ho)', vnP='{==}', vnB='{==}', vdP='({==}, {==})', vdB='({==}, {==})',
     **{f'v{X}': f"Ws.in_less({X}, {LN[X][1]}, N, {LN[X][4]}, {LN[X][5]}, E{X}, Nat.mul(r{LN[X][7]}, J), Nat.add({lag(LN[X][7])}, N), {lag(LN[X][7], SN)}, {LN[X][0]}, {wk(X)}, i{X}, u{LN[X][7]})" for X in INL})}, dial_start(B.fire_of({TK}), Ws.dial(clock), g, hd))

'''
    P0 = '+n0P: Nat, +n0B: Nat, +p0P: U32, +p0B: U32'
    NX = ['{e == G.After{state_of(w, B.later(clock), True{}), sold} : G.After}', f'Quiet_id(tm, {NA}, {EWA}, {GDA}, {SN}, Nat.add(m0, sold), B.later(clock), w)',
          '{nP_of(w) == Nat.add(wP, n0P) : Nat}', '{nB_of(w) == Nat.add(wB, n0B) : Nat}', 'Lo.Did(0n, wP, pP_of(w), p0P, tm)', 'Lo.Did(0n, wB, pB_of(w), p0B, tm)']
    s += f'''# ---- Out of the update loop ----

# What a tick makes of a quiet state: the next quiet state w, sold items, and wP, wB: 1 when
# that mixer worked. g0 to g3: what each inlet owes then.
def Next({ENV}, +clock: Nat, {NUM}, +Sa: Nat, +m0: Nat, {EW}, {GD}, {P0}, +e: G.After) -> Data:
  Sigma<&2, &2, Id, w => Sigma<&2, &2, Nat, sold => Sigma<&2, &2, Nat, wP => Sigma<&2, &2, Nat, wB => {both(NX)}>>>>

'''
    REV = 'List.reverse.go(&2, Nat, done, Nil{})'; KS = list(zip([f'Tu.Of{{{i}n}}' for i in (0, 1, 3, 6, 7, 8, 9)] + ['Tu.Past{15n}'], ['1n', '1n'] + VS + ['0n'], UN_ + ['0n']))
    seat = lambda k, v: f'Or.Seat({k}, Nil{{}}, {REV}, {v}, {v})'; UV = ', '.join(f'+{n}: Nat' for n in UN_ + VS); UVA = ', '.join(UN_ + VS); V9 = ', '.join(VS)
    TD = f'done, {UVA}, s, o'; HN = [f'h{i}' for i in range(8)]
    s += f'''def Turned(+done: +List<Nat>, {UV}, +s: Nat, +o: Nat) -> Data:
  M.Both(Co.Ord(60n, Nil{{}}, {REV}, 1n, 1n, {V9}, {V9}, s, o), {both([f'{{{u} == 0n : Nat}}' for u in UN_])})

def ord_turned.at(+done: +List<Nat>, {UV}, +s: Nat, +o: Nat, {', '.join(f't{i}: M.Both({seat(k, v)}, {{{u} == 0n : Nat}})' for i, (k, v, u) in enumerate(KS))}, rf: M.Both(Or.Room(Nil{{}}, {REV}, s, 12n), Or.Fuel({REV}, o, 60n))) -> Turned({TD}):
''' + ''.join(f'  (a{i}, b{i}) = t{i}\n' for i in range(8)) + f'''  ({nest([f'a{i}' for i in range(8)] + ['rf'])}, {nest([f'b{i}' for i in range(7)])})

def ord_turned(+f: Nat, +done: +List<Nat>, {UV}, +s: Nat, +o: Nat, h: Co.Ord(f, done, Nil{{}}, {UVA}, s, o), +go: T.Le(o, 1n)) -> Turned({TD}):
{opn('h', HN + ['+hr', 'hf'])}  +room = {{(%Equal.sym(Nat, Tu.tally({REV}, Tu.Each{{}}), Nat.add(Tu.tally(done, Tu.Each{{}}), 0n), Tu.tally_turn(done, Nil{{}}, Tu.Each{{}})) : T.Le(Nat.add(_, s), 12n); @lin{{{{ d + 0 + s <= 12 ||| d + (0 + s) <= 12 :: hr ||| d := Tu.tally(done, Tu.Each{{}}) }}}}) : Or.Room(Nil{{}}, {REV}, s, 12n)}}
  ord_turned.at({TD}, {', '.join(f'Pw.turned({k}, done, {v}, {u}, h{i})' for i, (k, v, u) in enumerate(KS))}, (room, Bf.fuel_room({REV}, s, o, room, go)))

'''
    WH = f'{CTX}, {EW}, {GD}, {P0}'; WHA = A(WH)
    NEXT = lambda e: f'Next({A(ENV)}, clock, {NA}, Sa, m0, {EWA}, {GDA}, n0P, n0B, p0P, p0B, {e})'
    CL = lambda w: f'G.close(G.Pour{{[{LVA}], {w}}}, B.later(clock), False{{}})'
    EE = ', '.join(f'+ee{i}: T.Le({CR(X)}, {Q5(X)})' for i, X in enumerate(INL)); EEA = A(EE).replace(', ', ', ')
    EEA = 'ee0, ee1, ee2, ee3'
    SDN = g.noX('todo'); SNA = g.sel('todo'); LC = LP()
    zq = lambda i: '{u%d == 0n : Nat}' % i
    def inb(X, u, lg): return INB(X, CR(X), lg, u)
    def end_in(X):
        mk = LN[X][7]; return f"(%ve{mk} : {inb(X, '0n', '_')}; (%e{IDX[X]} : {inb(X, '_', 'lag' + mk)}; v{X}))"
    s += f'''def quiet_after({WH}, {LV}, {EE}, +f: Nat, {SDN},
  tu: Turned(done, {', '.join(UN_)}, {AW()}, {NAPS()}, {SLO}), inv: Bp.Inv({LC}, f, {g.S_(todo='Nil{}')})) -> {NEXT(CL(work(todo='Nil{}')))}:
{opn('tu', ['od', '+e0', '+e1', '+e3', '+e6', '+e7', '+e8', 'e9'])}  (cor, vg) = inv
{g.splitc().replace('(veP,', '(+veP,').replace('(veB,', '(+veB,').replace('(vtP,', '(+vtP,').replace('(vtB,', '(+vtB,').replace('(vc,', '(+vc,')}  (Id{{{', '.join({'order': REV, 'g': '1n+g'}.get(n, n) for n in names(QD))}}}, (sold, (wP, (wB, ({{==}}, ({nest(['od'] + [end_in(X) for X in INL] + ['vgP', 'vgB'] +
      [f"(%ve{k} : T.Le(_, top{k}); @lin{{{{ lag{k} <= top{k} ||| lag{k} <= top{k} + 0 :: (%{e} : T.Le(lag{k}, Nat.add(top{k}, Nat.mul(_, N))); vt{k}) }}}})" for k, e in (('P', 'e0'), ('B', 'e1'))] +
      ['@lin{{ kB <= m0 + sold + h ||| kB <= m0 + (sold + h) :: vc ||| h := Lo.held(O) }}', 'vk', 'Ws.pot_tick(y, e, rB, g, (%e1 : Ws.Pot(y, e, rB, _, g); vp))', '(%e9 : Lo.Out(O, rsO, rB, 0n, _); (%e1 : Lo.Out(O, rsO, rB, _, u9); vu))',
       f'Ws.dial_next(clock, g, (%e0 : Ws.Dial(B.fire_of({TK}), _, Ws.dial(clock), g); vg))'] + [f'ee{i}' for i in range(4)])},
    (vnP, (vnB, ((%e0 : Lo.Did(_, wP, pP, p0P, tm); vdP), (%e1 : Lo.Did(_, wB, pB, p0B, tm); vdB))))))))))

# The loop has ended: st is its last state.
def looped({WH}, {LV}, {EE}, +f: Nat, st: Bp.St, em: M.Yes(Lo.empty(Bm.todo_of(st))), +inv: Bp.Inv_st({LC}, f, st)) -> {NEXT(CL('Bp.work_st(st)'))}:
  match st:
    case Bp.St{{{', '.join('Nil{}' if n == 'todo' else '+' + n for n, _ in g.STL)}}}:
      quiet_after({WHA}, {LVA}, {EEA}, f, {SNA}, ord_turned(f, done, {', '.join(UN_)}, {AW()}, {NAPS()}, {SLO}, Bp.order_of({LC}, f, {g.S_(todo='Nil{}')}, inv), Lo.slept_most(Nat.is_eq(Lo.nap(O), 60n))), inv)
    case Bp.St{{{', '.join('Con{i, rest}' if n == 'todo' else '+' + n for n, _ in g.STL)}}}:
      Empty.absurd({NEXT(CL(work(todo='i <> rest')))}, M.clash(em))

def ended({WH}, {LV}, {EE}, +w: G.Work, en: Bm.End({LC}, w)) -> {NEXT(CL('w'))}:
  (+f, r1) = en
  (+st, r2) = r1
  (+e, r3) = r2
  (em, inv) = r3
  %Equal.sym(G.Work, w, Bp.work_st(st), e) : {NEXT(CL('_'))}
  looped({WHA}, {LVA}, {EEA}, f, st, em, inv)
'''
    s = s.replace('Bp.order_of(', 'order_of(')
    k = s.index('def quiet_after(')
    s = s[:k] + f"def order_of({g.CTX}, +f: Nat, {g.SD}, inv: Bp.Inv({g.CTXA}, f, {g.SA})) -> {g.COMP[0][1].replace('naps(', 'Bp.naps(').replace('Bp.Bp.', 'Bp.')}:\n{g.split()}  vo\n\n" + s[k:]
    write('BlastChainWhole', s)
