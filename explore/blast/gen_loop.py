# Writes explore/blast/src_bend/BlastLoop.bend (then fill.py makes model/BlastLoop.bend): the invariant of
# the update loop of the 4x2 for one blast mixer and that every visit keeps it. After the
# generators of PyraLoop.bend; what holds for any print is taken from that file (Lo).
import os
HERE = os.path.dirname(os.path.abspath(__file__))
PG = '+List<Ta.Page>'
ST = [('s','Nat'),('c','Nat'),('p','U32'),('tn','Nat'),('S','On.Bt'),('C','On.Bt'),('O','On.Bt'),('x','Nat'),('y','Nat'),
      ('done','+List<Nat>'),('todo','+List<Nat>'),('sold','Nat'),('r','Nat'),('lag','Nat'),('lagS','Nat'),('wk','Nat'),('u0','Nat'),('u1','Nat'),('u2','Nat'),('u3','Nat')]
ENV = [('tm','M.Timing'),('late','Bool'),('codes','+List<Nat>'),('t','B.Tick')]
NUM = [('rsS',PG),('rsO',PG)] + [(n,'Nat') for n in 'N D q C1 V top E0 E1'.split()] + [('p0','U32'),('sum0','Nat'),('lag0','Nat')]
ZI = 'Ta.Ix{0n, 0n}'
FACT = [('mS','Nat'),('mO','Nat'),
  ('okS','M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{}))'),('okO','M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{}))')] + \
  [(f'i{k}',f'M.Yes(Ta.at(rs{k}, {ZI}, Li.P0{{}}, M.one()))') for k in 'SO'] + [(f'j{k}',f'{{Ta.wait(rs{k}, {ZI}) == 0n : Nat}}') for k in 'SO'] + [
  ('fD','T.Le(N, D)'),('fE0','T.Le(E0, Nat.mul(5n, q))'),('fE1','T.Le(E1, Nat.mul(5n, q))'),
  ('f5','T.Le(Nat.mul(mS, N), Nat.mul(5n, q))'),
  ('f4','T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1))'),
  ('f9','T.Le(Nat.add(Nat.mul(0n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top)'),
  ('fq','T.Le(Nat.mul(1n, q), Nat.mul(80n, D))'),('fV','T.Le(Nat.mul(80n, D), V)'),('fO','T.Le(mO, 79n)')]
def dec(l, skip=()): return ', '.join(f'+{n}: {t}' for n, t in l if n not in skip)
def arg(l, **k): return ', '.join(k.get(n, n) for n, _ in l)
SD, SA = dec(ST), arg(ST)
def S_(**k): return arg(ST, **k)
CTX, CTXA = dec(ENV + NUM), arg(ENV + NUM)
def inv(f, **k): return f'Inv({CTXA}, {f}, {S_(**k)})'
RES = lambda w: f'Res({CTXA}, f, {w})'
def work(**k):
    g = lambda n: k.get(n, n)
    return f"Bl.work(Bl.Mx{{{', '.join(g(n) for n in ('s','c','p','tn'))}}}, {', '.join(g(n) for n in ('S','C','O','x','y','done','todo','sold'))})"
def vis(i, **k): return f'Se.visit(tm, late, codes, t, {i}n, {work(**k)})'
NAPS = lambda **k: f"naps({', '.join(k.get(n, n) for n in 'SCOxy')})"
AW = lambda **k: ', '.join(f"Or.awake(Lo.nap({k.get(n, n)}))" for n in 'SCO')
SLO = 'Or.slept(Lo.nap(O))'
US = ('u0', 'u1', 'u2', 'u3'); VS = ('v1', 'v2', 'v3')
def ordargs(**k): return ', '.join(k.get(n, n) for n in US)
ENVA = arg(ENV); MXA = 's, c, p, tn'
IN = lambda X, h, u, e: f'Lo.In_b({X}, rsS, N, q, C1, {e}, Nat.mul(r, D), lag, {h}, {u})'
COMP = [('vo', f'Bo.Ord(f, done, todo, {ordargs()}, {AW()}, {NAPS()}, {SLO})'), ('vs', IN('S', 's', 'u1', 'E0')), ('vc', IN('C', 'c', 'u2', 'E1')),
  ('vk', 'Be.Left(tm, r, p)'), ('vu', 'Lo.Out(O, rsO, r, u0, u3)'), ('vw', 'T.Le(lag, Nat.add(top, Nat.mul(u0, N)))'), ('vh', 'Lo.Cold(Lo.power(late, t), lag, top)'),
  ('ve', 'Lo.Sell(tm, lagS, r, D, lag, Lo.held(O), V)'), ('vm', 'T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V)))'), ('vn', 'T.Le(lag0, Nat.add(lag, Nat.mul(wk, D)))'), ('vd', 'Lo.Did(u0, wk, p, p0, tm)')]
CN = [n for n, _ in COMP]
def both(l): return l[0] if len(l) == 1 else f'M.Both({l[0]}, {both(l[1:])})'
def split(ind='  '):
    s, prev = '', 'inv'
    for j, n in enumerate(CN[:-1]):
        nx = CN[-1] if j == len(CN) - 2 else f'r{j}'
        s += f"{ind}({n}, {nx}) = {prev}\n"; prev = nx
    return s
def pack(**k):
    s = k.get('vd', 'vd')
    for n in reversed(CN[:-1]): s = f'({k.get(n, n)}, {s})'
    return s
def get(name, comp, ty):   # one part of the invariant
    return f"def {name}({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> {ty}:\n{split()}  {comp}\n\n"
def su(X=None, new='Z'):
    t = [new if n == X else 'o' + n for n in 'SCOxy']; e = t[-1]
    for q_ in reversed(t[:-1]): e = f'{q_} + ({e})'
    return e
def atoms(**k): return ' ||| '.join(f"o{n} := Or.slept({'Lo.nap(%s)' % k.get(n, n) if n in 'SCO' else n})" for n in 'SCOxy')
out = f'''import Base
import ./Arith.bend as A
import ./BlastOne.bend as Bl
import ./BlastOrder.bend as Bo
import ./BlastSteps.bend as Se
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PyraBeat.bend as Be
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraLoop.bend as Lo
import ./PyraOne.bend as On
import ./PyraOrder.bend as Or
import ./PyraSteps.bend as Ps
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The invariant of the update loop of the 4x2 of BlastOne.bend, and that every visit
# keeps it, whatever the neighbour order (codes) and the timing (tm).
# Written by explore/blast/gen_loop.py and fill.py, after PyraLoop.bend.
#
# N: the work asked in a tick. D: a step of work. q: what an item is worth. lag: the
# work asked and not done. lagS: the same for what is sold. top: the most the mixer
# may be behind. r: steps left of the craft. u0 to u3: visits still to come of the
# mixer, the spore belt, the pyratite belt and the outlet belt.

def naps(S: On.Bt, C: On.Bt, O: On.Bt, x: Nat, y: Nat) -> Nat:
  Nat.add(Or.slept(Lo.nap(S)), Nat.add(Or.slept(Lo.nap(C)), Nat.add(Or.slept(Lo.nap(O)), Nat.add(Or.slept(x), Or.slept(y)))))

def Inv({CTX}, +f: Nat, {SD}) -> Data:
  {both([c for _, c in COMP])}

type St is Data:
  St{{{', '.join(f'{n}: {t}' for n, t in ST)}}}

def work_st(x: St) -> G.Work:
  match x:
    case St{{{SA}}}:
      {work()}

def Inv_st({CTX}, +f: Nat, x: St) -> Data:
  match x:
    case St{{{', '.join('+'+n for n, _ in ST)}}}:
      {inv('f')}

# After a visit there is a state in short form again.
def Res({CTX}, +f: Nat, +w: G.Work) -> Data:
  Sigma<&2, &2, St, x => M.Both({{w == work_st(x) : G.Work}}, Inv_st({CTXA}, f, x))>

def ord_less(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, {', '.join(f'+{n}: Nat' for n in US + VS)}, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Bo.Ord(f, done, todo, {', '.join(US + VS)}, s, o), +g: T.Le(s2, s), +k: T.Le(o2, o)) ->
    Bo.Ord(f, done, todo, {', '.join(US + VS)}, s2, o2):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (hp, r7) = r3
  (hr, hf) = r7
  (h0, (h1, (h2, (h3, (hp, (@lin{{{{ d + (e + s2) <= 7 ||| d + (e + s) <= 7 :: hr ||| s2 <= s :: g ||| d := Tu.tally(done, Tu.Each{{}}) ||| e := Tu.tally(todo, Tu.Each{{}}) }}}},
    @lin{{{{ e + (e + 0) + o2 <= f ||| e + (e + 0) + o <= f :: hf ||| o2 <= o :: k ||| e := Tu.tally(todo, Tu.Each{{}}) }}}}))))))

'''
E6 = lambda n: ', '.join(['{==}'] * n)
STS = 'S, C, O, x, y, done, todo, sold'
# ---- blocks that do nothing ----
for i in (4, 7):
    out += f'''def vis_{i}({CTX}, +f: Nat, {SD}, inv: {inv('1n+f', todo=f'{i}n <> todo')}) -> {RES(vis(i))}:
{split()}  (St{{{S_(done=f'{i}n <> done')}}}, (Se.still_{i}({ENVA}, {MXA}, {STS}),
    {pack(vo=f'Bo.ord_go({i}n, f, done, todo, {ordargs()}, {ordargs()}, {AW()}, {NAPS()}, {SLO}, vo, {E6(5)})')}))

'''
# ---- supply belts ----
for i, X in ((5, 'x'), (6, 'y')):
    T_ = f'Ps.tire({X})'
    lin = lambda v, extra: '@lin{{ ' + v + ' ||| ' + extra + ' ||| ' + atoms() + ' ||| nw := Or.slept(' + T_ + ') }}'
    out += f'''def vis_{i}.at(cc: Bool, {CTX}, +f: Nat, {SD}, inv: {inv('1n+f', todo=f'{i}n <> todo')}, +g: {{Nat.is_eq({T_}, 60n) == cc : Bool}}) -> {RES(vis(i))}:
  match cc:
    case True{{}}:
{split('      ')}      (St{{{S_(**{X: T_, 'todo': 'M.swap(todo)'})}}}, (Se.sleep_{i}({ENVA}, {MXA}, {STS}, g),
        {pack(vo=f"Bo.ord_nap({i}n, f, done, todo, {ordargs()}, {ordargs()}, {AW()}, {AW()}, {NAPS()}, {SLO}, {NAPS(**{X: T_})}, {SLO}, vo, {E6(9)}, " + lin(su(X, 'nw') + ' <= 1 + (' + su() + ')', f'nw <= 1 :: Lo.slept_most(Nat.is_eq({T_}, 60n))') + f', A.le_succ({SLO}))')}))
    case False{{}}:
{split('      ')}      (St{{{S_(**{X: T_, 'done': f'{i}n <> done'})}}}, (Se.idle_{i}({ENVA}, {MXA}, {STS}, g),
        {pack(vo=f"ord_less(f, {i}n <> done, todo, {ordargs()}, {AW()}, {NAPS()}, {SLO}, {NAPS(**{X: T_})}, {SLO}, Bo.ord_go({i}n, f, done, todo, {ordargs()}, {ordargs()}, {AW()}, {NAPS()}, {SLO}, vo, {E6(5)}), " + lin(su(X, 'nw') + ' <= ' + su(), f'nw <= 0 :: Lo.ones_of(Nat.is_eq({T_}, 60n), False{{}}, g, 0n, {{==}})') + f', A.le_refl({SLO}))')}))

def vis_{i}({CTX}, +f: Nat, {SD}, inv: {inv('1n+f', todo=f'{i}n <> todo')}) -> {RES(vis(i))}:
  vis_{i}.at(Nat.is_eq({T_}, 60n), {CTXA}, f, {SA}, inv, {{==}})

'''
# ---- what the order says ----
ORDD = '+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, ' + ', '.join(f'+{n}: Nat' for n in US + VS) + ', +s: Nat, +o: Nat, h: Bo.Ord(f, done, todo, ' + ', '.join(US + VS) + ', s, o)'
out += '# ---- What the order says ----\n\n'
for i, (u, v) in enumerate((('u0','1n'),('u1','v1'),('u2','v2'),('u3','v3'))):
    body, pv = '', 'h'
    for k in range(i + 1): body += f'  (h{k}, r{k}) = {pv}\n'; pv = f'r{k}'
    out += f'def seat_{i}({ORDD}) -> Or.Seat(Tu.Of{{{i}n}}, done, todo, {v}, {u}):\n{body}  h{i}\n\n'
FA = arg(FACT); CD = f'{CTX}, {dec(FACT)}'; CA = f'{CTXA}, {FA}'
def linnaps(X, new, le, fact, OPEN):
    return '@lin{{ ' + su(X, 'oZ') + ' <= ' + ('1 + (' + su() + ')' if le else su()) + f' ||| oZ <= {le} :: {fact} ||| {atoms(**{X: OPEN})} ||| oZ := Or.slept(Lo.nap({new})) }}}}'
VJ = {'S': 1, 'C': 2, 'O': 3}
PP = 'Se.parts(tm, late, codes)'
sel = lambda *X: arg([z for z in ST if z[0] not in X])
def noX(*X): return dec(ST, X)
def seq(i, X, OPEN, NEW, NF):
    # The order after a visit that leaves block i awake; NF: NEW doesn't sleep.
    u = f'u{i}'; awX = f'Or.awake(Lo.nap({OPEN}))'; oX = X == 'O'
    gs = ', '.join('o2' if n == u else '{==}' for n in US)
    o_, o2_ = (SLO, SLO) if not oX else (f'Or.slept(Lo.nap({OPEN}))', f'Or.slept(Lo.nap({NEW}))')
    last = f'A.le_refl({SLO})' if not oX else f'A.le_trans({o2_}, 0n, {o_}, Lo.ones_of(Nat.is_eq(Lo.nap({NEW}), 60n), False{{}}, {NF}, 0n, {{==}}), A.zero_le({o_}))'
    U2 = ordargs(**{u: '0n'})
    return f"(%Lo.awake_as(n, Lo.nap({NEW}), False{{}}, o1, {NF}) : Bo.Ord(f, {i}n <> done, todo, {U2}, {AW(**{X: OPEN}).replace(awX, '_')}, {NAPS(**{X: NEW})}, {o2_}); ord_less(f, {i}n <> done, todo, {U2}, {AW(**{X: OPEN})}, {NAPS(**{X: OPEN})}, {o_}, {NAPS(**{X: NEW})}, {o2_}, Bo.ord_go({i}n, f, done, todo, {ordargs()}, {U2}, {AW(**{X: OPEN})}, {NAPS(**{X: OPEN})}, {o_}, vo, {gs}, {{==}}), {linnaps(X, NEW, 0, f'Lo.ones_of(Nat.is_eq(Lo.nap({NEW}), 60n), False{{}}, {NF}, 0n, {{==}})', OPEN)}, {last}))"
def dry(X, i, inn, cm, leT, le, own):
    # an empty belt: it dozes, or falls asleep
    u = f'u{i}'; OPEN = 'On.Bt{Li.P0{}, low, n}'; NEW = 'On.Bt{Li.P0{}, M.one(), 1n+n}'
    oth = ', '.join(k for k in 'SCO' if k != X); INV = inv('1n+f', **{X: OPEN, 'todo': f'{i}n <> todo'}); vv = vis(i, **{X: OPEN})
    gs = ', '.join('o2' if n == u else '{==}' for n in US)
    es = ', '.join('Lo.awake_off(n, 1n+n, o1, g)' if n == X else '{==}' for n in 'SCO')
    oo, on = (SLO, SLO) if X != 'O' else ('Or.slept(n)', 'Or.slept(1n+n)')
    last = f'A.le_succ({SLO})' if X != 'O' else 'A.le_trans(Or.slept(1n+n), 1n, 1n+Or.slept(n), Lo.slept_most(Nat.is_eq(1n+n, 60n)), A.zero_le(Or.slept(n)))'
    OPA = f"{S_(**{X: OPEN, 'todo': f'{i}n <> todo'})}"
    return f'''def dry_{i}.at(cc: Bool, {CD}, +f: Nat, {noX(X)}, +low: U32, +n: Nat, inv: {INV}, +g: {{Nat.is_eq(1n+n, 60n) == cc : Bool}}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{{u} == 1n : Nat}}, +le: T.Le(1n+n, 60n)) -> {RES(vv)}:
  match cc:
    case True{{}}:
{split('      ')}      (St{{{S_(**{X: NEW, 'todo': 'M.swap(todo)', u: '0n'})}}}, (Se.sleep_{i}({ENVA}, {MXA}, {oth}, x, y, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), g),
        {pack(**{'vo': f"Bo.ord_nap({i}n, f, done, todo, {ordargs()}, {ordargs(**{u: '0n'})}, {AW(**{X: OPEN})}, {AW(**{X: NEW})}, {NAPS(**{X: OPEN})}, {oo}, {NAPS(**{X: NEW})}, {on}, vo, {gs}, {{==}}, {{==}}, {es}, {linnaps(X, NEW, 1, 'Lo.slept_most(Nat.is_eq(1n+n, 60n))', OPEN)}, {last})", cm: inn})}))
    case False{{}}:
{split('      ')}      (St{{{S_(**{X: NEW, 'done': f'{i}n <> done', u: '0n'})}}}, (Se.idle_{i}({ENVA}, {MXA}, {oth}, x, y, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), g),
        {pack(**{'vo': seq(i, X, OPEN, NEW, 'g'), cm: inn})}))

def dry_{i}.go({CD}, +f: Nat, {noX(X)}, +low: U32, +n: Nat, inv: {INV}, own: M.Both({{Nat.is_eq(n, 60n) == False{{}} : Bool}}, {{{u} == 1n : Nat}}), {leT}) -> {RES(vv)}:
  (+o1, +o2) = own
{le}  dry_{i}.at(Nat.is_eq(1n+n, 60n), {CA}, f, {sel(X)}, low, n, inv, {{==}}, o1, o2, Lo.below(n, 60n, l2, o1))

''' + get(f'seat_of_{i}', f'seat_{i}(f, done, todo, {ordargs()}, {AW()}, {NAPS()}, {SLO}, vo)', f'Or.Seat(Tu.Of{{{i}n}}, done, todo, Or.awake(Lo.nap({X})), {u})') + own + f'''def dry_{i}({CD}, +f: Nat, {noX(X)}, +low: U32, +n: Nat, +inv: {INV}) -> {RES(vv)}:
  dry_{i}.go({CA}, f, {sel(X)}, low, n, inv,
    Or.seat_own({i}n, done, todo, n, {u}, seat_of_{i}({CTXA}, 1n+f, {OPA}, inv), {{==}}),
    ''' + (f'''Lo.dry_le(rsS, N, q, C1, E{i-1}, Nat.mul(r, D), lag, {'sc'[i-1]}, {u}, low, n, in_of_{i}({CTXA}, 1n+f, {OPA}, inv)))''' if X != 'O' else f'out_of({CTXA}, 1n+f, {OPA}, inv))') + '\n\n'
BLN = '+b: Li.Pos, +low: U32, +n: Nat'
def visit(i, X):
    return f'''def vis_{i}({CD}, +f: Nat, {SD.replace('+' + X + ': On.Bt', X + ': On.Bt')}, +inv: {inv('1n+f', todo=f'{i}n <> todo')}) -> {RES(vis(i))}:
  match {X}:
    case On.Bt{{Li.P0{{}}, +low, +n}}:
      dry_{i}({CA}, f, {sel(X)}, low, n, inv)
''' + ''.join(f'''    case On.Bt{{Li.P{k}{{{', '.join('+h%d' % j for j in range(k))}}}, +low, +n}}:
      wet_{i}({CA}, f, {sel(X)}, Li.P{k}{{{', '.join('h%d' % j for j in range(k))}}}, low, n, inv, {{==}})
''' for k in (1, 2, 3)) + '\n'
out += get('seat_of_0', f'seat_0(f, done, todo, {ordargs()}, {AW()}, {NAPS()}, {SLO}, vo)', 'Or.Seat(Tu.Of{0n}, done, todo, Or.awake(0n), u0)')
out += f'''def behind({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> T.Le(lag, Nat.add(top, N)):
{split()}  Lo.late_most(u0, N, lag, top, vw, Lo.seat_most(Tu.Of{{0n}}, done, todo, 1n, u0, 1n, seat_0(f, done, todo, {ordargs()}, {AW()}, {NAPS()}, {SLO}, vo), {{==}}))

'''
for X, i, st, cm, it, of, E in (('S', 1, 's', 'vs', 0, 'Bl.offer_spore.at', 'E0'), ('C', 2, 'c', 'vc', 2, 'Bl.offer_pyra.at', 'E1')):
    u = f'u{i}'; fE = 'f' + E; nums = f'rsS, N, q, C1, {E}, Nat.mul(r, D), lag, {st}'
    out += f'# ---- Block {i} ----\n\n' + dry(X, i, f'In.in_nap({nums}, 0n, low, n, 1n+n, {fE}, (%o2 : In.In({nums}, _, Li.P0{{}}, low, n); {cm}), iS, jS, le)', cm, '+l2: T.Le(n, 60n)', '',
        get(f'in_of_{i}', cm, f'Lo.In_b({X}, {nums}, {u})'))
    OPEN = 'On.Bt{b, low, n}'; NEW = 'Ps.bt(v)'; OPA = S_(**{X: OPEN, 'todo': f'{i}n <> todo'})
    INV = inv('1n+f', **{X: OPEN, 'todo': f'{i}n <> todo'}); vv = vis(i, **{X: OPEN}); oth = ', '.join(k for k in 'SCO' if k != X)
    LN = f'On.lane({i}n, 0n, Game.East{{}})'; W0 = work(**{X: OPEN}); sp = 'On.slow()'
    roll = f'G.roll(Li.load({it}n, b), n, {sp}, M.one(), {PP}, t, {LN}, {W0})'
    INT = lambda uu: f'In.In({nums}, {uu}, b, low, n)'
    m2 = ', '.join('st2' if k == st else k for k in 'sc')
    OF = f'Li.offer({it}n, {PP}, t, {LN}, {W0})'
    ofa = f"{of}(ROOM, s, c, p, tn, {', '.join(OPEN if k == X else k for k in 'SCO')}, x, y, late, Be.gain(tm), Be.full(tm), Se.near(codes), t, done, todo, sold, e2)"
    ins = f'rsS, {sp}, mS, okS, N, q, C1, {E}, Nat.mul(r, D), lag, {st}, 0n, b, low, n'
    base = f'{CA}, f, {sel(X)}, b, low, n, inv, o1, o2'
    nostay = f'Li.roll_stay(b, {it}n, n, {sp}, {PP}, t, {LN}, {W0}, so, HH)'
    out += f'''def wet_{i}.end({CD}, +f: Nat, {noX(X)}, {BLN}, inv: {INV}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{{u} == 1n : Nat}}, +v: Li.Slid, +st2: Nat, +h: {{{roll} == G.Moved{{Li.cell_of({it}n, v), {work(**{X: OPEN, st: 'st2'})}}} : G.Moved}},
  +i2: In.In_s(v, rsS, N, q, C1, {E}, Nat.mul(r, D), lag, st2, 0n)) -> {RES(vv)}:
{split()}  (St{{{S_(**{X: NEW, 'done': f'{i}n <> done', u: '0n', st: 'st2'})}}}, (Se.rolls_{i}({ENVA}, {MXA}, {oth}, x, y, done, todo, sold, b, low, n, v, {m2}, sold, h),
    {pack(**{'vo': seq(i, X, OPEN, NEW, 'slid_nap(v)'), cm: f'slid_b(v, rsS, N, q, C1, {E}, Nat.mul(r, D), lag, st2, 0n, i2)'})}))

def wet_{i}.at(c1: Bool, c2: Bool, {CD}, +f: Nat, {noX(X)}, {BLN}, inv: {INV}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{{u} == 1n : Nat}}, +so: M.Yes(Li.some(b)), +ii: {INT('1n')}, +e1: {{Li.at_end(b, {sp}) == c1 : Bool}}, +e2: {{Nat.is_lt({st}, 10n) == c2 : Bool}}, +tt: T.Le(lag, Nat.add(top, N))) -> {RES(vv)}:
  match c1 c2:
    case False{{}} c2:
      wet_{i}.end({base}, Li.stay(b, {sp}), {st}, {nostay.replace('HH', f'(%Equal.sym(Bool, Li.at_end(b, {sp}), False{{}}, e1) : M.Yes(Bool.not(_) || Bool.not(Li.is_given({OF}))); {{==}})')},
        In.in_on({ins}, {fE}, ii, e1))
    case True{{}} False{{}}:
      wet_{i}.end({base}, Li.stay(b, {sp}), {st}, {nostay.replace('HH', f'(%Equal.sym(Maybe<&2, G.Work>, {OF}, None{{}}, {ofa.replace("ROOM", "False{}")}) : M.Yes(Bool.not(Li.at_end(b, {sp})) || Bool.not(Li.is_given(_))); Lo.or_right(Bool.not(Li.at_end(b, {sp})), True{{}}, {{==}}))')},
        In.in_held({ins}, ii, so, Lo.not_ten({st}, 10n, e2), top, tt, f5, f4))
    case True{{}} True{{}}:
      wet_{i}.end({base}, Li.pass(b, {sp}), 1n+{st}, Li.roll_pass(b, {it}n, n, {sp}, {PP}, t, {LN}, {W0}, {work(**{X: OPEN, st: '1n+' + st})}, so, Lo.two_of(rsS, {sp}, mS, True{{}}, okS, N, q, C1, {E}, Nat.mul(r, D), lag, {st}, 1n, b, low, n, ii), e1, {ofa.replace('ROOM', 'True{}')}),
        In.in_pass({ins}, {fE}, ii, so, e1))

def wet_{i}.go({CD}, +f: Nat, {noX(X)}, {BLN}, +inv: {INV}, own: M.Both({{Nat.is_eq(n, 60n) == False{{}} : Bool}}, {{{u} == 1n : Nat}}), +so: M.Yes(Li.some(b)), +ii: {INT(u)}) -> {RES(vv)}:
  (+o1, +o2) = own
  wet_{i}.at(Li.at_end(b, {sp}), Nat.is_lt({st}, 10n), {base}, so, (%o2 : {INT('_')}; ii), {{==}}, {{==}}, behind({CTXA}, 1n+f, {OPA}, inv))

def wet_{i}({CD}, +f: Nat, {noX(X)}, {BLN}, +inv: {INV}, +so: M.Yes(Li.some(b))) -> {RES(vv)}:
  wet_{i}.go({CA}, f, {sel(X)}, b, low, n, inv,
    Or.seat_own({i}n, done, todo, n, {u}, seat_of_{i}({CTXA}, 1n+f, {OPA}, inv), {{==}}), so, in_of_{i}({CTXA}, 1n+f, {OPA}, inv))

''' + visit(i, X)
# ---- The outlet belt ----
i, X, u = 3, 'O', 'u3'
out += '# ---- The outlet belt ----\n\n' + get('left_of', 'vk', 'Be.Left(tm, r, p)') + get('sell_of', 've', 'Lo.Sell(tm, lagS, r, D, lag, Lo.held(O), V)') + get('acc_of', 'vm', 'T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V)))')
out += dry('O', 3, '({==}, le)', 'vu', '+le: M.Both({low == M.one() : U32}, T.Le(n, 60n))', '  (l1, +l2) = le\n', get('out_of', 'vu', 'Lo.Out(O, rsO, r, u0, u3)'))
OPEN = 'On.Bt{b, low, n}'; NEW = 'Ps.bt(v)'; SA3 = S_(O=OPEN, todo='3n <> todo'); INV = inv('1n+f', O=OPEN, todo='3n <> todo'); vv = vis(3, O=OPEN)
LN = 'On.lane(3n, 7n, Game.East{})'; W0 = work(O=OPEN); sp = 'On.slow()'
roll = f'G.roll(Li.load(1n, b), n, {sp}, M.one(), {PP}, t, {LN}, {W0})'; OF = f'Li.offer(1n, {PP}, t, {LN}, {W0})'
base = f'{CA}, f, {sel("O")}, b, low, n, inv, o1, o2'
SIG = 'Sigma<&2, &2, Nat, v => M.Both(Ta.K(rsO, b, low, v), T.Le(Nat.add(v, u0), Nat.add(r, u3)))>'
KA = f'rsO, {sp}, mO, False{{}}, okO, b, low, v, k'
out += f'''def wet_3.end({CD}, +f: Nat, {noX('O')}, {BLN}, inv: {INV}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{u3 == 1n : Nat}}, +v: Li.Slid, +sold2: Nat, +lagS2: Nat, +h: {{{roll} == G.Moved{{Li.cell_of(1n, v), {work(O=OPEN, sold='sold2')}}} : G.Moved}},
  +ou: Lo.Out({NEW}, rsO, r, u0, 0n), +se: Lo.Sell(tm, lagS2, r, D, lag, Lo.held({NEW}), V), +ac: T.Le(sum0, Nat.add(lagS2, Nat.mul(sold2, V)))) -> {RES(vv)}:
{split()}  (St{{{S_(O=NEW, done='3n <> done', u3='0n', sold='sold2', lagS='lagS2')}}}, (Se.rolls_3({ENVA}, {MXA}, S, C, x, y, done, todo, sold, b, low, n, v, s, c, sold2, h),
    {pack(vo=seq(3, 'O', OPEN, NEW, 'slid_nap(v)'), vu='ou', ve='se', vm='ac')}))

def wet_3.at(c1: Bool, {CD}, +f: Nat, {noX('O')}, {BLN}, +inv: {INV}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{u3 == 1n : Nat}}, +so: M.Yes(Li.some(b)), +e1: {{Li.at_end(b, {sp}) == c1 : Bool}}, +v: Nat, +k: Ta.K(rsO, b, low, v), +g: T.Le(Nat.add(v, u0), Nat.add(r, 1n))) -> {RES(vv)}:
  match c1:
    case False{{}}:
      wet_3.end({base}, Li.stay(b, {sp}), sold, lagS, Li.roll_stay(b, 1n, n, {sp}, {PP}, t, {LN}, {W0}, so, (%Equal.sym(Bool, Li.at_end(b, {sp}), False{{}}, e1) : M.Yes(Bool.not(_) || Bool.not(Li.is_given({OF}))); {{==}})),
        out_slid(Li.stay(b, {sp}), rsO, r, u0, 0n, Nat.sub(v, 1n), Ta.k_on({KA}, e1), In.clear_stay(b, {sp}), Lo.one_less(v, u0, r, Ta.k_shut({KA}, Lo.waits(b, low, so)), g)),
        (%held_left(Li.stay(b, {sp})) : Lo.Sell(tm, lagS, r, D, lag, _, V); %In.stay_left(b, {sp}) : Lo.Sell(tm, lagS, r, D, lag, _, V); sell_of({CTXA}, 1n+f, {SA3}, inv)), acc_of({CTXA}, 1n+f, {SA3}, inv))
    case True{{}}:
      wet_3.end({base}, Li.pass(b, {sp}), 1n+sold, Nat.sub(lagS, V), Li.roll_pass(b, 1n, n, {sp}, {PP}, t, {LN}, {W0}, {work(O=OPEN, sold='1n+sold')}, so, Ta.k_two({KA}), e1, {{==}}),
        out_slid(Li.pass(b, {sp}), rsO, r, u0, 0n, Nat.sub(v, 1n), Ta.k_pass({KA}, e1), In.clear_pass(b, {sp}), Lo.one_less(v, u0, r, Ta.k_shut({KA}, Lo.waits(b, low, so)), g)),
        (%held_left(Li.pass(b, {sp})) : Lo.Sell(tm, Nat.sub(lagS, V), r, D, lag, _, V); %In.pass_left(b, {sp}) : Lo.Sell(tm, Nat.sub(lagS, V), r, D, lag, _, V);
          Lo.sell_off(tm, lagS, r, D, lag, A.pred(Li.count(b)), V, Be.left_most(tm, r, p, left_of({CTXA}, 1n+f, {SA3}, inv)), (%In.full_count(b, so) : Lo.Sell(tm, lagS, r, D, lag, _, V); sell_of({CTXA}, 1n+f, {SA3}, inv)))),
        Lo.sold_up(sum0, lagS, sold, V, acc_of({CTXA}, 1n+f, {SA3}, inv)))

def wet_3.go2({CD}, +f: Nat, {noX('O')}, {BLN}, +inv: {INV}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{u3 == 1n : Nat}}, +so: M.Yes(Li.some(b)), sg: {SIG}) -> {RES(vv)}:
  (+v, kg) = sg
  (+k, +g) = kg
  wet_3.at(Li.at_end(b, {sp}), {base}, so, {{==}}, v, k, (%o2 : T.Le(Nat.add(v, u0), Nat.add(r, _)); g))

def wet_3.go({CD}, +f: Nat, {noX('O')}, {BLN}, +inv: {INV}, own: M.Both({{Nat.is_eq(n, 60n) == False{{}} : Bool}}, {{u3 == 1n : Nat}}), +so: M.Yes(Li.some(b)), op: M.Both({{n == 0n : Nat}}, {SIG})) -> {RES(vv)}:
  (+o1, +o2) = own
  (z0, sg) = op
  wet_3.go2({base}, so, sg)

def wet_3({CD}, +f: Nat, {noX('O')}, {BLN}, +inv: {INV}, +so: M.Yes(Li.some(b))) -> {RES(vv)}:
  wet_3.go({CA}, f, {sel('O')}, b, low, n, inv, Or.seat_own(3n, done, todo, n, u3, seat_of_3({CTXA}, 1n+f, {SA3}, inv), {{==}}), so,
    Lo.out_open(b, low, n, rsO, r, u0, u3, so, out_of({CTXA}, 1n+f, {SA3}, inv)))

''' + visit(3, 'O')
exec(open(f'{HERE}/gen_loop_mix.py').read())
# Belts made by Ps.bt (PyraSteps.bend), as PyraLoop.bend says it.
out = out.replace('slid_nap(', 'Lo.slid_nap(').replace('slid_b(', 'Lo.slid_b(').replace('out_slid(', 'Lo.out_slid(').replace('held_left(', 'Lo.held_left(').replace('Lo.Lo.', 'Lo.')
open(f'{HERE}/src_bend/BlastLoop.bend', 'w').write(out)
