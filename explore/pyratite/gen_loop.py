# Writes explore/pyratite/src_bend/PyraLoop.bend (then fill.py makes model/PyraLoop.bend):
# the invariant of the update loop of the 4x2 and that every visit keeps it.
import os
HERE = os.path.dirname(os.path.abspath(__file__))
ST = [('a','Nat'),('s','Nat'),('c','Nat'),('p','U32'),('tn','Nat'),('S','On.Bt'),('O','On.Bt'),('L','On.Bt'),('C','On.Bt'),('x','Nat'),('y','Nat'),('z','Nat'),
      ('done','+List<Nat>'),('todo','+List<Nat>'),('sold','Nat'),('r','Nat'),('lag','Nat'),('lagS','Nat'),('wk','Nat'),('u0','Nat'),('u1','Nat'),('u3','Nat'),('u5','Nat'),('u6','Nat')]
ENV = [('tm','M.Timing'),('late','Bool'),('codes','+List<Nat>'),('t','B.Tick')]
PG = '+List<Ta.Page>'
NUM = [('rsI',PG),('rsS',PG),('rsO',PG)] + [(n,'Nat') for n in 'N D q qc C1 C2 V top E0 E1 E2'.split()] + [('p0','U32'),('sum0','Nat'),('lag0','Nat')]
Z = 'Ta.Ix{0n, 0n}'
FACT = [('mI','Nat'),('mS','Nat'),('mO','Nat'),
  ('okI','M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{}))'),('okS','M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{}))'),('okO','M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{}))')] + \
  [(f'i{k}',f'M.Yes(Ta.at(rs{k}, {Z}, Li.P0{{}}, M.one()))') for k in 'ISO'] + [(f'j{k}',f'{{Ta.wait(rs{k}, {Z}) == 0n : Nat}}') for k in 'ISO'] + [
  ('fD','T.Le(N, D)'),('fE0','T.Le(E0, Nat.mul(5n, q))'),('fE1','T.Le(E1, Nat.mul(5n, q))'),('fE2','T.Le(E2, Nat.mul(5n, qc))'),
  ('f5I','T.Le(Nat.mul(mI, N), Nat.mul(5n, q))'),('f5S','T.Le(Nat.mul(mS, N), Nat.mul(5n, q))'),('f5C','T.Le(Nat.mul(mI, N), Nat.mul(5n, qc))'),
  ('f4I','T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, q), C1))'),('f4S','T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(16n, q), C1))'),
  ('f4C','T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(16n, qc), C2))'),
  ('f9','T.Le(Nat.add(Nat.mul(1n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(79n, D), C1))), top)'),('f9C','T.Le(Nat.add(Nat.mul(0n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(79n, D), C2))), top)'),
  ('fq','T.Le(Nat.mul(2n, q), Nat.mul(80n, D))'),('fc','T.Le(Nat.mul(1n, qc), Nat.mul(80n, D))'),('fV','T.Le(Nat.mul(80n, D), V)'),('fO','T.Le(mO, 79n)')]
def dec(l, skip=()): return ', '.join(f'+{n}: {t}' for n, t in l if n not in skip)
def arg(l, **k): return ', '.join(k.get(n, n) for n, _ in l)
SD, SA = dec(ST), arg(ST)
def S_(**k): return arg(ST, **k)
CTX, CTXA = dec(ENV + NUM), arg(ENV + NUM)
def inv(f, **k): return f'Inv({CTXA}, {f}, {S_(**k)})'
RES = lambda w: f'Res({CTXA}, f, {w})'
BUF = dict(S=('On.Bt', ), )
def work(**k):
    g = lambda n: k.get(n, n)
    return f"On.work(On.Mx{{{', '.join(g(n) for n in ('a','s','c','p','tn'))}}}, {', '.join(g(n) for n in ('S','O','L','C','x','y','z','done','todo','sold'))})"
def vis(i, **k): return f'Se.visit(tm, late, codes, t, {i}n, {work(**k)})'
NAPS = lambda **k: f"naps({', '.join(k.get(n, n) for n in 'SOLCxyz')})"
out = f'''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PyraBeat.bend as Be
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./PyraOne.bend as On
import ./PyraOrder.bend as Or
import ./PyraSteps.bend as Se
import ./PyraSums.bend as Su
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The invariant of the update loop of the 4x2 of PyraOne.bend, and that every visit
# keeps it, whatever the neighbour order (codes) and the timing (tm).
# Written by explore/pyratite/gen_loop.py and fill.py.
#
# N: the work asked in a tick. D: a step of work. q, qc: what a lead or sand item
# and a coal item are worth. lag: the work asked and not done. lagS: the same for
# what is sold. top: the most the mixer may be behind. r: steps left of the craft.
# u0 to u6: visits still to come of the mixer and the four belts.

def nap(x: On.Bt) -> Nat:
  match x:
    case On.Bt{{b, low, n}}:
      n

def held(x: On.Bt) -> Nat:
  match x:
    case On.Bt{{b, low, n}}:
      Li.count(b)

def naps(S: On.Bt, O: On.Bt, L: On.Bt, C: On.Bt, x: Nat, y: Nat, z: Nat) -> Nat:
  Nat.add(Or.slept(nap(S)), Nat.add(Or.slept(nap(O)), Nat.add(Or.slept(nap(L)), Nat.add(Or.slept(nap(C)), Nat.add(Or.slept(x), Nat.add(Or.slept(y), Or.slept(z)))))))

def In_b(x: On.Bt, +rs: {PG}, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat) -> Data:
  match x:
    case On.Bt{{b, low, n}}:
      In.In(rs, N, q, C, E, R, lag, a, u, b, low, n)

# The outlet belt is empty when the craft ends.
def Out(x: On.Bt, +rs: {PG}, +r: Nat, +u0: Nat, +u3: Nat) -> Data:
  match x:
    case On.Bt{{Li.P0{{}}, low, n}}:
      M.Both({{low == M.one() : U32}}, T.Le(n, 60n))
    case On.Bt{{b, low, n}}:
      M.Both({{n == 0n : Nat}}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, u0), Nat.add(r, u3)))>)

def wind(+tm: M.Timing, +p: U32) -> U32:
  M.lower(M.pick(U32.is_lt(p, Be.full(tm)), p, (p - Be.full(tm) : U32)), Be.whole())

# wk: the mixer has worked in this tick.
def Did(u0: Nat, wk: Nat, +p: U32, +p0: U32, +tm: M.Timing) -> Data:
  match u0:
    case 1n+k:
      M.Both({{wk == 0n : Nat}}, {{p == p0 : U32}})
    case 0n:
      match wk:
        case 0n:
          Unit
        case 1n+k:
          M.Both({{k == 0n : Nat}}, {{p == wind(tm, Be.after(tm, p0)) : U32}})

def Sell(tm: M.Timing, +lagS: Nat, +r: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat) -> Data:
  match tm:
    case M.Nominal{{}}:
      T.Le(Nat.add(lagS, Nat.mul(r, D)), Nat.add(lag, Nat.add(Nat.mul(n, V), Nat.mul(79n, D))))
    case M.Float{{}}:
      Unit

# There may be no power yet.
def Cold(on: Bool, +lag: Nat, +top: Nat) -> Data:
  match on:
    case True{{}}:
      Unit
    case False{{}}:
      T.Le(lag, top)

def power(+late: Bool, +t: B.Tick) -> Bool:
  Bool.not(late) || B.warm_of(t)

def Inv({CTX}, +f: Nat, {SD}) -> Data:
  M.Both(Or.Ord(f, done, todo, u0, u1, u3, u5, u6, Or.awake(nap(S)), Or.awake(nap(O)), Or.awake(nap(L)), Or.awake(nap(C)), {NAPS()}, Or.slept(nap(O))),
    M.Both(In_b(L, rsI, N, q, C1, E0, Nat.mul(r, D), lag, a, u5),
      M.Both(In_b(S, rsS, N, q, C1, E1, Nat.mul(r, D), lag, s, u1),
        M.Both(In_b(C, rsI, N, qc, C2, E2, Nat.mul(r, D), lag, c, u6),
          M.Both(Be.Left(tm, r, p),
            M.Both(Out(O, rsO, r, u0, u3),
              M.Both(T.Le(lag, Nat.add(top, Nat.mul(u0, N))),
                M.Both(Cold(power(late, t), lag, top),
                  M.Both(Sell(tm, lagS, r, D, lag, held(O), V),
                    M.Both(T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V))),
                      M.Both(T.Le(lag0, Nat.add(lag, Nat.mul(wk, D))), Did(u0, wk, p, p0, tm))))))))))))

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

# ---- Small facts ----

def slept_most(n: Bool) -> T.Le(M.ones(n), 1n):
  match n:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def ones_of(+c: Bool, +b: Bool, +h: {{c == b : Bool}}, +n: Nat, +g: T.Le(M.ones(b), n)) -> T.Le(M.ones(c), n):
  %Equal.sym(Bool, c, b, h) : T.Le(M.ones(_), n)
  g

def ord_less(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u3: Nat, +u5: Nat, +u6: Nat, +v1: Nat, +v3: Nat, +v5: Nat, +v6: Nat, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Or.Ord(f, done, todo, u0, u1, u3, u5, u6, v1, v3, v5, v6, s, o), +g: T.Le(s2, s), +k: T.Le(o2, o)) ->
    Or.Ord(f, done, todo, u0, u1, u3, u5, u6, v1, v3, v5, v6, s2, o2):
  (h0, r0) = h
  (h1, r1) = r0
  (h3, r3) = r1
  (h5, r5) = r3
  (h6, r6) = r5
  (hp, r7) = r6
  (hr, hf) = r7
  (h0, (h1, (h3, (h5, (h6, (hp, (@lin{{{{ d + (e + s2) <= 9 ||| d + (e + s) <= 9 :: hr ||| s2 <= s :: g ||| d := Tu.tally(done, Tu.Each{{}}) ||| e := Tu.tally(todo, Tu.Each{{}}) }}}},
    @lin{{{{ e + (e + 0) + o2 <= f ||| e + (e + 0) + o <= f :: hf ||| o2 <= o :: k ||| e := Tu.tally(todo, Tu.Each{{}}) }}}})))))))

'''
COMP = ['vo','vl','vs','vc','vk','vu','vw','vh','ve','vm','vn','vd']
def split(ind='  ', plus=()):
    s, prev = '', 'inv'
    for j, n in enumerate(COMP[:-1]):
        nx = COMP[-1] if j == len(COMP) - 2 else f'r{j}'
        s += f"{ind}({'+' if n in plus else ''}{n}, {'+' if nx in plus else ''}{nx}) = {prev}\n"; prev = nx
    return s
def pack(**k):
    s = k.get('vd', 'vd')
    for n in reversed(COMP[:-1]): s = f'({k.get(n, n)}, {s})'
    return s
US = {0: 'u0', 1: 'u1', 3: 'u3', 5: 'u5', 6: 'u6'}
def ordargs(**k):
    g = lambda n, d=None: k.get(n, d or n)
    return ', '.join([g('u0'), g('u1'), g('u3'), g('u5'), g('u6')])
AW = lambda **k: ', '.join(f"Or.awake(nap({k.get(n, n)}))" for n in 'SOLC')
# ---- blocks that do nothing ----
for i in (2, 4, 10):
    out += f'''def vis_{i}({CTX}, +f: Nat, {SD}, inv: {inv('1n+f', todo=f'{i}n <> todo')}) -> {RES(vis(i))}:
{split()}  (St{{{S_(done=f'{i}n <> done')}}}, (Se.still_{i}({arg(ENV)}, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold),
    {pack(vo=f'Or.ord_go({i}n, f, done, todo, {ordargs()}, {ordargs()}, {AW()}, {NAPS()}, Or.slept(nap(O)), vo, {{==}}, {{==}}, {{==}}, {{==}}, {{==}}, {{==}})')}))

'''
# ---- supply belts ----
for i, X in ((7, 'x'), (8, 'y'), (9, 'z')):
    T_ = f'Se.tire({X})'
    lin = lambda v, extra: '@lin{{ ' + v + ' ||| ' + extra + ' ||| oS := Or.slept(nap(S)) ||| oO := Or.slept(nap(O)) ||| oL := Or.slept(nap(L)) ||| oC := Or.slept(nap(C)) ||| ox := Or.slept(x) ||| oy := Or.slept(y) ||| oz := Or.slept(z) ||| nw := Or.slept(' + T_ + ') }}'
    su = lambda k: 'oS + (oO + (oL + (oC + (%s + (%s + %s)))))' % tuple('nw' if (n == X and k) else 'o' + n for n in 'xyz')
    out += f'''def vis_{i}.at(cc: Bool, {CTX}, +f: Nat, {SD}, inv: {inv('1n+f', todo=f'{i}n <> todo')}, +g: {{Nat.is_eq({T_}, 60n) == cc : Bool}}) -> {RES(vis(i))}:
  match cc:
    case True{{}}:
{split('      ')}      (St{{{S_(**{X: T_, 'todo': 'M.swap(todo)'})}}}, (Se.sleep_{i}({arg(ENV)}, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, g),
        {pack(vo=f"Or.ord_nap({i}n, f, done, todo, {ordargs()}, {ordargs()}, {AW()}, {AW()}, {NAPS()}, Or.slept(nap(O)), {NAPS(**{X: T_})}, Or.slept(nap(O)), vo, " + '{==}, ' * 11 + lin(su(1) + ' <= 1 + (' + su(0) + ')', f'nw <= 1 :: slept_most(Nat.is_eq({T_}, 60n))') + ', A.le_succ(Or.slept(nap(O))))')}))
    case False{{}}:
{split('      ')}      (St{{{S_(**{X: T_, 'done': f'{i}n <> done'})}}}, (Se.idle_{i}({arg(ENV)}, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, g),
        {pack(vo=f"ord_less(f, {i}n <> done, todo, {ordargs()}, {AW()}, {NAPS()}, Or.slept(nap(O)), {NAPS(**{X: T_})}, Or.slept(nap(O)), Or.ord_go({i}n, f, done, todo, {ordargs()}, {ordargs()}, {AW()}, {NAPS()}, Or.slept(nap(O)), vo, " + ', '.join(['{==}'] * 6) + '), ' + lin(su(1) + ' <= ' + su(0), f'nw <= 0 :: ones_of(Nat.is_eq({T_}, 60n), False{{}}, g, 0n, {{==}})') + ', A.le_refl(Or.slept(nap(O))))')}))

def vis_{i}({CTX}, +f: Nat, {SD}, inv: {inv('1n+f', todo=f'{i}n <> todo')}) -> {RES(vis(i))}:
  vis_{i}.at(Nat.is_eq({T_}, 60n), {CTXA}, f, {SA}, inv, {{==}})

'''
exec(open(f'{HERE}/gen_loop2.py').read()) if os.path.exists(f'{HERE}/gen_loop2.py') else None
open(f'{HERE}/src_bend/PyraLoop.bend', 'w').write(out)
