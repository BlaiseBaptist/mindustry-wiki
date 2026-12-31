# Made from explore/pyratite (claude/bend2-pyratite 1697f3a6) by port_loop.py.
# Writes explore/phase/src_bend/WeaverLoop.bend (then fill.py makes model/WeaverLoop.bend):
# the invariant of the update loop of the 4x2 and that every visit keeps it.
import os
HERE = os.path.dirname(os.path.abspath(__file__))
ST = [('a','Nat'),('s','Nat'),('p','U32'),('tn','Nat'),('S','On.Bt'),('O','On.Bt'),('L','On.Bt'),('x','Nat'),('y','Nat'),
      ('done','+List<Nat>'),('todo','+List<Nat>'),('sold','Nat'),('r','Nat'),('lag','Nat'),('lagS','Nat'),('wk','Nat'),('u0','Nat'),('u1','Nat'),('u2','Nat'),('u3','Nat')]
ENV = [('tm','M.Timing'),('late','Bool'),('codes','+List<Nat>'),('t','B.Tick')]
PG = '+List<Ta.Page>'
NUM = [('rsI',PG),('rsS',PG),('rsO',PG)] + [(n,'Nat') for n in 'N D q qc C1 C2 V top E0 E1'.split()] + [('p0','U32'),('sum0','Nat'),('lag0','Nat')]
Z = 'Ta.Ix{0n, 0n}'
FACT = [('mI','Nat'),('mS','Nat'),('mO','Nat'),
  ('okI','M.Yes(Ta.pages_fine(rsI, rsI, On.quick(), mI, True{}))'),('okS','M.Yes(Ta.pages_fine(rsS, rsS, On.slow(), mS, True{}))'),('okO','M.Yes(Ta.pages_fine(rsO, rsO, On.slow(), mO, False{}))')] + \
  [(f'i{k}',f'M.Yes(Ta.at(rs{k}, {Z}, Li.P0{{}}, M.one()))') for k in 'ISO'] + [(f'j{k}',f'{{Ta.wait(rs{k}, {Z}) == 0n : Nat}}') for k in 'ISO'] + [
  ('fD','T.Le(N, D)'),('fE0','T.Le(E0, Nat.mul(5n, q))'),('fE1','T.Le(E1, Nat.mul(5n, qc))'),
  ('f5I','T.Le(Nat.mul(mI, N), Nat.mul(5n, q))'),('f5S','T.Le(Nat.mul(mS, N), Nat.mul(5n, qc))'),
  ('f4I','T.Le(Nat.add(top, Nat.add(N, Nat.mul(mI, N))), Nat.add(Nat.mul(36n, q), C1))'),('f4S','T.Le(Nat.add(top, Nat.add(N, Nat.mul(mS, N))), Nat.add(Nat.mul(36n, qc), C2))'),
  ('f9','T.Le(Nat.add(Nat.mul(9n, q), Nat.add(Nat.mul(8n, q), Nat.add(Nat.mul(119n, D), C1))), top)'),('f9C','T.Le(Nat.add(Nat.mul(3n, qc), Nat.add(Nat.mul(8n, qc), Nat.add(Nat.mul(119n, D), C2))), top)'),
  ('fq','T.Le(Nat.mul(10n, q), Nat.mul(120n, D))'),('fc','T.Le(Nat.mul(4n, qc), Nat.mul(120n, D))'),('fV','T.Le(Nat.mul(120n, D), V)'),('fO','T.Le(mO, 119n)')]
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
    return f"On.work(On.Mx{{{', '.join(g(n) for n in ('a','s','p','tn'))}}}, {', '.join(g(n) for n in ('S','O','L','x','y','done','todo','sold'))})"
def vis(i, **k): return f'Se.visit(tm, late, codes, t, {i}n, {work(**k)})'
NAPS = lambda **k: f"naps({', '.join(k.get(n, n) for n in 'SOLxy')})"
out = f'''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./WeaverBeat.bend as Be
import ./PyraIn.bend as In
import ./PyraLine.bend as Li
import ./WeaverOne.bend as On
import ./WeaverOrder.bend as Or
import ./WeaverSteps.bend as Se
import ./PyraSums.bend as Su
import ./WeaverStep.bend as Sp
import ./PyraTable.bend as Ta
import ./PyraTurns.bend as Tu
import ./Timing.bend as T

# The invariant of the update loop of the 4x2 of WeaverOne.bend, and that every visit
# keeps it, whatever the neighbour order (codes) and the timing (tm).
# Written by explore/phase/gen_loop.py and fill.py.
#
# N: the work asked in a tick. D: a step of work. q, qc: what a sand item
# and a thorium item are worth. lag: the work asked and not done. lagS: the same for
# what is sold. top: the most the weaver may be behind. r: steps left of the craft.
# u0 to u3: visits still to come of the weaver and the three belts.

def nap(x: On.Bt) -> Nat:
  match x:
    case On.Bt{{b, low, n}}:
      n

def held(x: On.Bt) -> Nat:
  match x:
    case On.Bt{{b, low, n}}:
      Li.count(b)

def naps(S: On.Bt, O: On.Bt, L: On.Bt, x: Nat, y: Nat) -> Nat:
  Nat.add(Or.slept(nap(S)), Nat.add(Or.slept(nap(O)), Nat.add(Or.slept(nap(L)), Nat.add(Or.slept(x), Or.slept(y)))))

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

# wk: the weaver has worked in this tick.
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
      T.Le(Nat.add(lagS, Nat.mul(r, D)), Nat.add(lag, Nat.add(Nat.mul(n, V), Nat.mul(119n, D))))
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
  M.Both(Or.Ord(f, done, todo, u0, u1, u2, u3, Or.awake(nap(S)), Or.awake(nap(L)), Or.awake(nap(O)), {NAPS()}, Or.slept(nap(O))),
    M.Both(In_b(L, rsI, N, q, C1, E0, Nat.mul(r, D), lag, a, u2),
      M.Both(In_b(S, rsS, N, qc, C2, E1, Nat.mul(r, D), lag, s, u1),
          M.Both(Be.Left(tm, r, p),
            M.Both(Out(O, rsO, r, u0, u3),
              M.Both(T.Le(lag, Nat.add(top, Nat.mul(u0, N))),
                M.Both(Cold(power(late, t), lag, top),
                  M.Both(Sell(tm, lagS, r, D, lag, held(O), V),
                    M.Both(T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V))),
                      M.Both(T.Le(lag0, Nat.add(lag, Nat.mul(wk, D))), Did(u0, wk, p, p0, tm)))))))))))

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

def ord_less(+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +s: Nat, +o: Nat, +s2: Nat, +o2: Nat, h: Or.Ord(f, done, todo, u0, u1, u2, u3, v1, v2, v3, s, o), +g: T.Le(s2, s), +k: T.Le(o2, o)) ->
    Or.Ord(f, done, todo, u0, u1, u2, u3, v1, v2, v3, s2, o2):
  (h0, r0) = h
  (h1, r1) = r0
  (h2, r2) = r1
  (h3, r3) = r2
  (hp, r7) = r3
  (hr, hf) = r7
  (h0, (h1, (h2, (h3, (hp, (@lin{{{{ d + (e + s2) <= 7 ||| d + (e + s) <= 7 :: hr ||| s2 <= s :: g ||| d := Tu.tally(done, Tu.Each{{}}) ||| e := Tu.tally(todo, Tu.Each{{}}) }}}},
    @lin{{{{ e + (e + 0) + o2 <= f ||| e + (e + 0) + o <= f :: hf ||| o2 <= o :: k ||| e := Tu.tally(todo, Tu.Each{{}}) }}}}))))))

'''
COMP = ['vo','vl','vs','vk','vu','vw','vh','ve','vm','vn','vd']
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
US = {k: f'u{k}' for k in range(4)}
def ordargs(**k):
    g = lambda n, d=None: k.get(n, d or n)
    return ', '.join([g('u0'), g('u1'), g('u2'), g('u3')])
AW = lambda **k: ', '.join(f"Or.awake(nap({k.get(n, n)}))" for n in 'SLO')
# ---- blocks that do nothing ----
for i in (4, 7):
    out += f'''def vis_{i}({CTX}, +f: Nat, {SD}, inv: {inv('1n+f', todo=f'{i}n <> todo')}) -> {RES(vis(i))}:
{split()}  (St{{{S_(done=f'{i}n <> done')}}}, (Se.still_{i}({arg(ENV)}, a, s, p, tn, S, O, L, x, y, done, todo, sold),
    {pack(vo=f'Or.ord_go({i}n, f, done, todo, {ordargs()}, {ordargs()}, {AW()}, {NAPS()}, Or.slept(nap(O)), vo, {{==}}, {{==}}, {{==}}, {{==}}, {{==}})')}))

'''
# ---- supply belts ----
for i, X in ((5, 'x'), (6, 'y')):
    T_ = f'Se.tire({X})'
    lin = lambda v, extra: '@lin{{ ' + v + ' ||| ' + extra + ' ||| oS := Or.slept(nap(S)) ||| oO := Or.slept(nap(O)) ||| oL := Or.slept(nap(L)) ||| ox := Or.slept(x) ||| oy := Or.slept(y) ||| nw := Or.slept(' + T_ + ') }}'
    su = lambda k: 'oS + (oO + (oL + (%s + %s)))' % tuple('nw' if (n == X and k) else 'o' + n for n in 'xy')
    out += f'''def vis_{i}.at(cc: Bool, {CTX}, +f: Nat, {SD}, inv: {inv('1n+f', todo=f'{i}n <> todo')}, +g: {{Nat.is_eq({T_}, 60n) == cc : Bool}}) -> {RES(vis(i))}:
  match cc:
    case True{{}}:
{split('      ')}      (St{{{S_(**{X: T_, 'todo': 'M.swap(todo)'})}}}, (Se.sleep_{i}({arg(ENV)}, a, s, p, tn, S, O, L, x, y, done, todo, sold, g),
        {pack(vo=f"Or.ord_nap({i}n, f, done, todo, {ordargs()}, {ordargs()}, {AW()}, {AW()}, {NAPS()}, Or.slept(nap(O)), {NAPS(**{X: T_})}, Or.slept(nap(O)), vo, " + '{==}, ' * 9 + lin(su(1) + ' <= 1 + (' + su(0) + ')', f'nw <= 1 :: slept_most(Nat.is_eq({T_}, 60n))') + ', A.le_succ(Or.slept(nap(O))))')}))
    case False{{}}:
{split('      ')}      (St{{{S_(**{X: T_, 'done': f'{i}n <> done'})}}}, (Se.idle_{i}({arg(ENV)}, a, s, p, tn, S, O, L, x, y, done, todo, sold, g),
        {pack(vo=f"ord_less(f, {i}n <> done, todo, {ordargs()}, {AW()}, {NAPS()}, Or.slept(nap(O)), {NAPS(**{X: T_})}, Or.slept(nap(O)), Or.ord_go({i}n, f, done, todo, {ordargs()}, {ordargs()}, {AW()}, {NAPS()}, Or.slept(nap(O)), vo, " + ', '.join(['{==}'] * 5) + '), ' + lin(su(1) + ' <= ' + su(0), f'nw <= 0 :: ones_of(Nat.is_eq({T_}, 60n), False{{}}, g, 0n, {{==}})') + ', A.le_refl(Or.slept(nap(O))))')}))

def vis_{i}({CTX}, +f: Nat, {SD}, inv: {inv('1n+f', todo=f'{i}n <> todo')}) -> {RES(vis(i))}:
  vis_{i}.at(Nat.is_eq({T_}, 60n), {CTXA}, f, {SA}, inv, {{==}})

'''


# The belts and the weaver of gen_loop.py (run by it).
ORDT = 'Or.Ord(f, done, todo, u0, u1, u2, u3, v1, v2, v3, s, o)'
ORDD = '+f: Nat, +done: +List<Nat>, +todo: +List<Nat>, +u0: Nat, +u1: Nat, +u2: Nat, +u3: Nat, +v1: Nat, +v2: Nat, +v3: Nat, +s: Nat, +o: Nat, h: ' + ORDT
out += '# ---- What the order says ----\n\n'
prev = 'h'
for j, (i, u, v) in enumerate(((0,'u0','1n'),(1,'u1','v1'),(2,'u2','v2'),(3,'u3','v3'))):
    body, pv = '', 'h'
    for k in range(j + 1): body += f'  (h{k}, r{k}) = {pv}\n'; pv = f'r{k}'
    out += f'def seat_{i}({ORDD}) -> Or.Seat(Tu.Of{{{i}n}}, done, todo, {v}, {u}):\n{body}  h{j}\n\n'
out += f'''def seat_most(+k: Tu.Meter, +done: +List<Nat>, +todo: +List<Nat>, +v: Nat, +u: Nat, +n: Nat, h: Or.Seat(k, done, todo, v, u), +g: T.Le(v, n)) -> T.Le(u, n):
  (+h1, +h2) = h
  %h2 : T.Le(_, n)
  +e = {{A.le_of_eq(Nat.add(Tu.tally(done, k), Tu.tally(todo, k)), v, h1) : T.Le(Nat.add(Tu.tally(done, k), Tu.tally(todo, k)), v)}}
  @lin{{{{ b <= n ||| a + b <= v :: e ||| v <= n :: g ||| a := Tu.tally(done, k) ||| b := Tu.tally(todo, k) }}}}

def below(n: Nat, m: Nat, +h: T.Le(n, m), +e: {{Nat.is_eq(n, m) == False{{}} : Bool}}) -> T.Le(1n+n, m):
  match n m:
    case 0n 0n:
      Empty.absurd(T.Le(1n, 0n), A.true_false(e))
    case 0n 1n+k:
      A.zero_le(k)
    case 1n+j 0n:
      h
    case 1n+j 1n+k:
      below(j, k, h, e)

def awake_as(+n: Nat, +m: Nat, +c: Bool, +h: {{Nat.is_eq(n, 60n) == c : Bool}}, +g: {{Nat.is_eq(m, 60n) == c : Bool}}) -> {{Or.awake(n) == Or.awake(m) : Nat}}:
  %Equal.sym(Bool, Nat.is_eq(n, 60n), c, h) : {{M.ones(Bool.not(_)) == Or.awake(m) : Nat}}
  %Equal.sym(Bool, Nat.is_eq(m, 60n), c, g) : {{M.ones(Bool.not(c)) == M.ones(Bool.not(_)) : Nat}}
  {{==}}

def awake_off(+n: Nat, +m: Nat, +h: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +g: {{Nat.is_eq(m, 60n) == True{{}} : Bool}}) -> {{Or.awake(n) == 1n+Or.awake(m) : Nat}}:
  %Equal.sym(Bool, Nat.is_eq(n, 60n), False{{}}, h) : {{M.ones(Bool.not(_)) == 1n+Or.awake(m) : Nat}}
  %Equal.sym(Bool, Nat.is_eq(m, 60n), True{{}}, g) : {{1n == 1n+M.ones(Bool.not(_)) : Nat}}
  {{==}}

def dry_le(+rs: {PG}, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +low: U32, +n: Nat, i: In.In(rs, N, q, C, E, R, lag, a, u, Li.P0{{}}, low, n)) -> T.Le(n, 60n):
  (w, r) = i
  (k, r2) = r
  (it, dr) = r2
  (lo, le) = dr
  le

def dry_zero(b: Li.Pos, +low: U32, +n: Nat, +so: M.Yes(Li.some(b)), +d: In.Dry(b, low, n)) -> {{n == 0n : Nat}}:
  match b:
    case Li.P0{{}}:
      Empty.absurd({{n == 0n : Nat}}, M.clash(so))
    case Li.P1{{p}}:
      d
    case Li.P2{{p, q}}:
      d
    case Li.P3{{p, q, r}}:
      d

def slid_b(v: Li.Slid, +rs: {PG}, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, i: In.In_s(v, rs, N, q, C, E, R, lag, a, u)) -> In_b(Se.bt(v), rs, N, q, C, E, R, lag, a, u):
  match v:
    case Li.Slid{{b, low, g}}:
      i

def slid_nap(v: Li.Slid) -> {{Nat.is_eq(nap(Se.bt(v)), 60n) == False{{}} : Bool}}:
  match v:
    case Li.Slid{{b, low, g}}:
      {{==}}

def late_most(+u0: Nat, +N: Nat, +lag: Nat, +top: Nat, +w: T.Le(lag, Nat.add(top, Nat.mul(u0, N))), +h: T.Le(u0, 1n)) -> T.Le(lag, Nat.add(top, N)):
  +m = {{A.mul_le_mul_r(u0, 1n, N, h) : T.Le(Nat.mul(u0, N), Nat.mul(1n, N))}}
  @lin{{{{ lag <= top + N ||| lag <= top + x :: w ||| x <= N + 0 :: m ||| x := Nat.mul(u0, N) }}}}

def not_ten(a: Nat, m: Nat, h: M.No(Nat.is_lt(a, m))) -> T.Le(m, a):
  match a m:
    case +a 0n:
      A.zero_le(a)
    case 0n 1n+k:
      Empty.absurd(T.Le(1n+k, 0n), A.true_false(h))
    case 1n+b 1n+k:
      not_ten(b, k, h)

'''
FA = arg(FACT); CD = f'{CTX}, {dec(FACT)}'; CA = f'{CTXA}, {FA}'
SLP = lambda **k: f"Or.slept(nap({k.get('O','O')}))"
def linnaps(X, new, le, fact):   # le: 1 for sleep, 0 else
    names = 'SOLxy'
    at = ' ||| '.join(f"o{n} := Or.slept({'nap(%s)' % OPEN if n == X else 'nap(%s)' % n if n in 'SOL' else n})" for n in names)
    su = lambda k: 'o%s + (o%s + (o%s + (o%s + o%s)))' % tuple('Z' if n == X and k else n for n in names)
    return '@lin{{ ' + su(1) + ' <= ' + ('1 + (' + su(0) + ')' if le else su(0)) + f' ||| oZ <= {le} :: {fact} ||| {at} ||| oZ := Or.slept(nap({new})) }}}}'
BELTS = [('S',1,'u1','s','vs','rsS','mS','okS','qc','C2','E1','fE1','f5S','f4S','iS','jS',1,'On.slow()',0,'East','On.offer_thorium.at','S','In.'),
         ('L',2,'u2','a','vl','rsI','mI','okI','q','C1','E0','fE0','f5I','f4I','iI','jI',0,'On.quick()',0,'East','On.offer_sand.at','L','In.')]
def noX(X): return dec(ST, (X,))
for X,i,u,st,cm,rs,m,ok,q,Cc,E,fE,f5,f4,iX,jX,it,sp,fr,ro,of,_,_ in BELTS:
    # -- empty
    OPEN = 'On.Bt{Li.P0{}, low, n}'; NEW = 'On.Bt{Li.P0{}, M.one(), 1n+n}'
    oth = ', '.join(k for k in 'SOL' if k != X)
    INV = inv('1n+f', **{X: OPEN, 'todo': f'{i}n <> todo'})
    vv = vis(i, **{X: OPEN})
    inn = f'In.in_nap({rs}, N, {q}, {Cc}, {E}, Nat.mul(r, D), lag, {st}, 0n, low, n, 1n+n, {fE}, (%o2 : In.In({rs}, N, {q}, {Cc}, {E}, Nat.mul(r, D), lag, {st}, _, Li.P0{{}}, low, n); {cm}), {iX}, {jX}, le)'
    gs = ', '.join('o2' if n == u else '{==}' for n in ('u0','u1','u2','u3'))
    vj = {'S': 1, 'O': 3, 'L': 2}
    es = ', '.join('awake_off(n, 1n+n, o1, g)' if vj[n] == i else '{==}' for n in 'SLO')
    awX = f'Or.awake(nap({OPEN}))'
    out += f'''# ---- Block {i} ----

def dry_{i}.at(cc: Bool, {CD}, +f: Nat, {noX(X)}, +low: U32, +n: Nat, inv: {INV}, +g: {{Nat.is_eq(1n+n, 60n) == cc : Bool}}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{{u} == 1n : Nat}}, +le: T.Le(1n+n, 60n)) -> {RES(vv)}:
  match cc:
    case True{{}}:
{split('      ')}      (St{{{S_(**{X: NEW, 'todo': 'M.swap(todo)', u: '0n'})}}}, (Se.sleep_{i}({arg(ENV)}, a, s, p, tn, {oth}, x, y, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), g),
        {pack(**{'vo': f"Or.ord_nap({i}n, f, done, todo, {ordargs()}, {ordargs(**{u: '0n'})}, {AW(**{X: OPEN})}, {AW(**{X: NEW})}, {NAPS(**{X: OPEN})}, Or.slept(nap(O)), {NAPS(**{X: NEW})}, Or.slept(nap(O)), vo, {gs}, {{==}}, {{==}}, {es}, {linnaps(X, NEW, 1, 'slept_most(Nat.is_eq(1n+n, 60n))')}, A.le_succ(Or.slept(nap(O))))", cm: inn})}))
    case False{{}}:
{split('      ')}      (St{{{S_(**{X: NEW, 'done': f'{i}n <> done', u: '0n'})}}}, (Se.idle_{i}({arg(ENV)}, a, s, p, tn, {oth}, x, y, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), g),
        {pack(**{'vo': f"(%awake_as(n, 1n+n, False{{}}, o1, g) : Or.Ord(f, {i}n <> done, todo, {ordargs(**{u: '0n'})}, {AW(**{X: OPEN}).replace(awX, '_')}, {NAPS(**{X: NEW})}, Or.slept(nap(O))); ord_less(f, {i}n <> done, todo, {ordargs(**{u: '0n'})}, {AW(**{X: OPEN})}, {NAPS(**{X: OPEN})}, Or.slept(nap(O)), {NAPS(**{X: NEW})}, Or.slept(nap(O)), Or.ord_go({i}n, f, done, todo, {ordargs()}, {ordargs(**{u: '0n'})}, {AW(**{X: OPEN})}, {NAPS(**{X: OPEN})}, Or.slept(nap(O)), vo, {gs}, {{==}}), {linnaps(X, NEW, 0, 'ones_of(Nat.is_eq(1n+n, 60n), False{}, g, 0n, {==})')}, A.le_refl(Or.slept(nap(O)))))", cm: inn})}))

def dry_{i}.go({CD}, +f: Nat, {noX(X)}, +low: U32, +n: Nat, inv: {INV}, own: M.Both({{Nat.is_eq(n, 60n) == False{{}} : Bool}}, {{{u} == 1n : Nat}}), +le: T.Le(n, 60n)) -> {RES(vv)}:
  (+o1, +o2) = own
  dry_{i}.at(Nat.is_eq(1n+n, 60n), {CA}, f, {arg([z for z in ST if z[0] != X])}, low, n, inv, {{==}}, o1, o2, below(n, 60n, le, o1))

def seat_of_{i}({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> Or.Seat(Tu.Of{{{i}n}}, done, todo, Or.awake(nap({X})), {u}):
{split()}  seat_{i}(f, done, todo, {ordargs()}, {AW()}, {NAPS()}, Or.slept(nap(O)), vo)

def in_of_{i}({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> In_b({X}, {rs}, N, {q}, {Cc}, {E}, Nat.mul(r, D), lag, {st}, {u}):
{split()}  {cm}

def dry_{i}({CD}, +f: Nat, {noX(X)}, +low: U32, +n: Nat, +inv: {INV}) -> {RES(vv)}:
  dry_{i}.go({CA}, f, {arg([z for z in ST if z[0] != X])}, low, n, inv,
    Or.seat_own({i}n, done, todo, n, {u}, seat_of_{i}({CTXA}, 1n+f, {S_(**{X: OPEN, 'todo': f'{i}n <> todo'})}, inv), {{==}}),
    dry_le({rs}, N, {q}, {Cc}, {E}, Nat.mul(r, D), lag, {st}, {u}, low, n, in_of_{i}({CTXA}, 1n+f, {S_(**{X: OPEN, 'todo': f'{i}n <> todo'})}, inv)))

'''

# Belts with items, the outlet belt and the weaver of gen_loop.py (run by it).
PP = 'Se.parts(tm, late, codes)'
def sel(X): return arg([z for z in ST if z[0] != X])
def seq(i, X, OPEN, NEW, u, u2, vo='vo', oX=False):
    # The order after a visit that leaves block i awake; NEW's nap fact is slid_nap(v).
    awX = f'Or.awake(nap({OPEN}))'
    gs = ', '.join('o2' if n == u else '{==}' for n in ('u0','u1','u2','u3'))
    o_, o2_ = ('Or.slept(nap(O))',) * 2 if not oX else (f'Or.slept(nap({OPEN}))', f'Or.slept(nap({NEW}))')
    last = 'A.le_refl(Or.slept(nap(O)))' if not oX else f'A.le_trans({o2_}, 0n, {o_}, ones_of(Nat.is_eq(nap({NEW}), 60n), False{{}}, NF, 0n, {{==}}), A.zero_le({o_}))'
    s = f"(%awake_as(n, nap({NEW}), False{{}}, o1, NF) : Or.Ord(f, {i}n <> done, todo, {ordargs(**{u: u2})}, {AW(**{X: OPEN}).replace(awX, '_')}, {NAPS(**{X: NEW})}, {o2_}); ord_less(f, {i}n <> done, todo, {ordargs(**{u: u2})}, {AW(**{X: OPEN})}, {NAPS(**{X: OPEN})}, {o_}, {NAPS(**{X: NEW})}, {o2_}, Or.ord_go({i}n, f, done, todo, {ordargs()}, {ordargs(**{u: u2})}, {AW(**{X: OPEN})}, {NAPS(**{X: OPEN})}, {o_}, {vo}, {gs}, {{==}}), {linnaps(X, NEW, 0, f'ones_of(Nat.is_eq(nap({NEW}), 60n), False{{}}, NF, 0n, {{==}})')}, {last}))"
    return s
out += f'''def behind({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> T.Le(lag, Nat.add(top, N)):
{split()}  late_most(u0, N, lag, top, vw, seat_most(Tu.Of{{0n}}, done, todo, 1n, u0, 1n, seat_0(f, done, todo, {ordargs()}, {AW()}, {NAPS()}, Or.slept(nap(O)), vo), {{==}}))

def in_dry(+rs: {PG}, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +b: Li.Pos, +low: U32, +n: Nat, i: In.In(rs, N, q, C, E, R, lag, a, u, b, low, n)) -> In.Dry(b, low, n):
  (w, r) = i
  (k, r2) = r
  (it, dr) = r2
  dr

'''
for X,i,u,st,cm,rs,m,ok,q,Cc,E,fE,f5,f4,iX,jX,it,sp,fr,ro,of,_,_ in BELTS:
    OPEN = 'On.Bt{b, low, n}'; NEW = 'Se.bt(v)'
    INV = inv('1n+f', **{X: OPEN, 'todo': f'{i}n <> todo'}); vv = vis(i, **{X: OPEN})
    oth = ', '.join(k for k in 'SOL' if k != X)
    LN = f'On.lane({i}n, {fr}n, Game.{ro}{{}})'; W0 = work(**{X: OPEN})
    roll = f'G.roll(Li.load({it}n, b), n, {sp}, M.one(), {PP}, t, {LN}, {W0})'
    INT = lambda uu: f'In.In({rs}, N, {q}, {Cc}, {E}, Nat.mul(r, D), lag, {st}, {uu}, b, low, n)'
    m2 = ', '.join('st2' if k == st else k for k in 'as')
    BLN = '+b: Li.Pos, +low: U32, +n: Nat'
    OF = f'Li.offer({it}n, {PP}, t, {LN}, {W0})'
    ofa = f"{of}(ROOM, a, s, p, tn, {', '.join(OPEN if k == X else k for k in 'SOL')}, x, y, late, Be.gain(tm), Be.full(tm), Se.near(codes), t, done, todo, sold, e2)"
    inargs = f'{rs}, {sp}, {m}, {ok}, N, {q}, {Cc}, {E}, Nat.mul(r, D), lag, {st}, 0n, b, low, n'
    base = f'{CA}, f, {sel(X)}, b, low, n, inv, o1, o2'
    nostay = lambda: f'Li.roll_stay(b, {it}n, n, {sp}, {PP}, t, {LN}, {W0}, so, HH)'
    out += f'''def wet_{i}.end({CD}, +f: Nat, {noX(X)}, {BLN}, inv: {INV}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{{u} == 1n : Nat}}, +v: Li.Slid, +st2: Nat, +h: {{{roll} == G.Moved{{Li.cell_of({it}n, v), {work(**{X: OPEN, st: 'st2'})}}} : G.Moved}},
  +i2: In.In_s(v, {rs}, N, {q}, {Cc}, {E}, Nat.mul(r, D), lag, st2, 0n)) -> {RES(vv)}:
{split()}  (St{{{S_(**{X: NEW, 'done': f'{i}n <> done', u: '0n', st: 'st2'})}}}, (Se.rolls_{i}({arg(ENV)}, a, s, p, tn, {oth}, x, y, done, todo, sold, b, low, n, v, {m2}, sold, h),
    {pack(**{'vo': seq(i, X, OPEN, NEW, u, '0n').replace('NF', 'slid_nap(v)'), cm: f'slid_b(v, {rs}, N, {q}, {Cc}, {E}, Nat.mul(r, D), lag, st2, 0n, i2)'})}))

def wet_{i}.at(c1: Bool, c2: Bool, {CD}, +f: Nat, {noX(X)}, {BLN}, inv: {INV}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{{u} == 1n : Nat}}, +so: M.Yes(Li.some(b)), +ii: {INT('1n')}, +e1: {{Li.at_end(b, {sp}) == c1 : Bool}}, +e2: {{Nat.is_lt({st}, 30n) == c2 : Bool}}, +tt: T.Le(lag, Nat.add(top, N))) -> {RES(vv)}:
  match c1 c2:
    case False{{}} c2:
      wet_{i}.end({base}, Li.stay(b, {sp}), {st}, {nostay().replace('HH', f'(%Equal.sym(Bool, Li.at_end(b, {sp}), False{{}}, e1) : M.Yes(Bool.not(_) || Bool.not(Li.is_given({OF}))); {{==}})')},
        In.in_on({inargs}, {fE}, ii, e1))
    case True{{}} False{{}}:
      wet_{i}.end({base}, Li.stay(b, {sp}), {st}, {nostay().replace('HH', f'(%Equal.sym(Maybe<&2, G.Work>, {OF}, None{{}}, {ofa.replace("ROOM", "False{}")}) : M.Yes(Bool.not(Li.at_end(b, {sp})) || Bool.not(Li.is_given(_))); or_right(Bool.not(Li.at_end(b, {sp})), True{{}}, {{==}}))')},
        Sp.in_held({inargs}, ii, so, not_ten({st}, 30n, e2), top, tt, {f5}, {f4}))
    case True{{}} True{{}}:
      wet_{i}.end({base}, Li.pass(b, {sp}), 1n+{st}, Li.roll_pass(b, {it}n, n, {sp}, {PP}, t, {LN}, {W0}, {work(**{X: OPEN, st: '1n+' + st})}, so, two_of({rs}, {sp}, {m}, True{{}}, {ok}, N, {q}, {Cc}, {E}, Nat.mul(r, D), lag, {st}, 1n, b, low, n, ii), e1, {ofa.replace('ROOM', 'True{}')}),
        In.in_pass({inargs}, {fE}, ii, so, e1))

def wet_{i}.go({CD}, +f: Nat, {noX(X)}, {BLN}, +inv: {INV}, own: M.Both({{Nat.is_eq(n, 60n) == False{{}} : Bool}}, {{{u} == 1n : Nat}}), +so: M.Yes(Li.some(b)), +ii: {INT(u)}) -> {RES(vv)}:
  (+o1, +o2) = own
  wet_{i}.at(Li.at_end(b, {sp}), Nat.is_lt({st}, 30n), {base}, so, (%o2 : {INT('_')}; ii), {{==}}, {{==}}, behind({CTXA}, 1n+f, {S_(**{X: OPEN, 'todo': f'{i}n <> todo'})}, inv))

def wet_{i}({CD}, +f: Nat, {noX(X)}, {BLN}, +inv: {INV}, +so: M.Yes(Li.some(b))) -> {RES(vv)}:
  wet_{i}.go({CA}, f, {sel(X)}, b, low, n, inv,
    Or.seat_own({i}n, done, todo, n, {u}, seat_of_{i}({CTXA}, 1n+f, {S_(**{X: OPEN, 'todo': f'{i}n <> todo'})}, inv), {{==}}), so, in_of_{i}({CTXA}, 1n+f, {S_(**{X: OPEN, 'todo': f'{i}n <> todo'})}, inv))

def vis_{i}({CD}, +f: Nat, {SD.replace('+' + X + ': On.Bt', X + ': On.Bt')}, +inv: {inv('1n+f', todo=f'{i}n <> todo')}) -> {RES(vis(i))}:
  match {X}:
    case On.Bt{{Li.P0{{}}, +low, +n}}:
      dry_{i}({CA}, f, {sel(X)}, low, n, inv)
''' + ''.join(f'''    case On.Bt{{Li.P{k}{{{', '.join('+h%d' % j for j in range(k))}}}, +low, +n}}:
      wet_{i}({CA}, f, {sel(X)}, Li.P{k}{{{', '.join('h%d' % j for j in range(k))}}}, low, n, inv, {{==}})
''' for k in (1, 2, 3)) + '\n'
out = out.replace('def behind(', f'''def or_right(a: Bool, +b: Bool, h: M.Yes(b)) -> M.Yes(a || b):
  match a:
    case True{{}}:
      {{==}}
    case False{{}}:
      h

def two_of(+rs: {PG}, +speed: U32, +m: Nat, +jam: Bool, +ok: M.Yes(Ta.pages_fine(rs, rs, speed, m, jam)), +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +b: Li.Pos, +low: U32, +n: Nat, i: In.In(rs, N, q, C, E, R, lag, a, u, b, low, n)) -> M.No(U32.is_le(M.one(), Li.second(b, speed))):
  (+w, r) = i
  (k, r2) = r
  Ta.k_two(rs, speed, m, jam, ok, b, low, w, k)

def behind(''', 1)

# The outlet belt and the weaver of gen_loop.py (run by it).
def sall(**k): return S_(**k)
OUTV = '+rs: ' + PG + ', +r: Nat, +u0: Nat, +u3: Nat'
CASES = ''.join(f'''    case Li.P{k}{{{', '.join('h%d' % j for j in range(k))}}}:
      BODY
''' for k in (1, 2, 3))
SIG = 'Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, u0), Nat.add(r, u3)))>'
out += f'''# ---- The outlet belt ----

def out_open(b: Li.Pos, +low: U32, +n: Nat, {OUTV}, +so: M.Yes(Li.some(b)), o: Out(On.Bt{{b, low, n}}, rs, r, u0, u3)) -> M.Both({{n == 0n : Nat}}, {SIG}):
  match b:
    case Li.P0{{}}:
      Empty.absurd(M.Both({{n == 0n : Nat}}, {SIG.replace('rs, b,', 'rs, Li.P0{}, ')}), M.clash(so))
{CASES.replace('BODY', 'o')}
def out_slid(v: Li.Slid, {OUTV}, +w: Nat, +k: Ta.Slid_k(v, rs, w), +c: In.Clear(v), +g: T.Le(Nat.add(w, u0), Nat.add(r, u3))) -> Out(Se.bt(v), rs, r, u0, u3):
  match v:
    case Li.Slid{{Li.P0{{}}, low, h}}:
      (c, {{==}})
''' + ''.join(f'''    case Li.Slid{{Li.P{k}{{{', '.join('h%d' % j for j in range(k))}}}, low, h}}:
      ({{==}}, (w, (k, g)))
''' for k in (1, 2, 3)) + f'''
def and_no(a: Bool) -> {{(a && False{{}}) == False{{}} : Bool}}:
  match a:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

# A belt with an item needs at least one more visit.
def waits(b: Li.Pos, +low: U32, +so: M.Yes(Li.some(b))) -> M.No(Li.takes(b, low) && Ta.comes(b, False{{}})):
  match b:
    case Li.P0{{}}:
      Empty.absurd(M.No(Li.takes(Li.P0{{}}, low) && True{{}}), M.clash(so))
''' + ''.join(f'''    case Li.P{k}{{{', '.join('+h%d' % j for j in range(k))}}}:
      and_no(Li.takes(Li.P{k}{{{', '.join('h%d' % j for j in range(k))}}}, low))
''' for k in (1, 2, 3)) + f'''
def one_less(+v: Nat, +u0: Nat, +r: Nat, +h: T.Le(1n, v), +g: T.Le(Nat.add(v, u0), Nat.add(r, 1n))) -> T.Le(Nat.add(Nat.sub(v, 1n), u0), Nat.add(r, 0n)):
  +e = {{A.le_of_eq(Nat.add(1n, Nat.sub(v, 1n)), v, A.add_sub_of_le(1n, v, h)) : T.Le(1n+Nat.sub(v, 1n), v)}}
  @lin{{{{ w + u0 <= r + 0 ||| 1 + w <= v :: e ||| v + u0 <= r + 1 :: g ||| w := Nat.sub(v, 1n) }}}}

def sell_off(tm: M.Timing, +lagS: Nat, +r: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat, +h: T.Le(r, 119n), +s: Sell(tm, lagS, r, D, lag, 1n+n, V)) -> Sell(tm, Nat.sub(lagS, V), r, D, lag, n, V):
  match tm:
    case M.Nominal{{}}:
      +m = {{A.mul_le_mul_r(r, 119n, D, h) : T.Le(Nat.mul(r, D), Nat.mul(119n, D))}}
      Su.down2(lagS, V, Nat.mul(r, D), Nat.add(lag, Nat.add(Nat.mul(n, V), Nat.mul(119n, D))),
        @lin{{{{ lagS + rD <= V + (lag + (nV + 119*D)) ||| lagS + rD <= lag + (V + nV + 119*D) :: s ||| rD := Nat.mul(r, D) ||| nV := Nat.mul(n, V) }}}},
        @lin{{{{ rD <= lag + (nV + 119*D) ||| rD <= 119*D :: m ||| rD := Nat.mul(r, D) ||| nV := Nat.mul(n, V) }}}})
    case M.Float{{}}:
      Unit{{}}

def sold_up(+sum0: Nat, +lagS: Nat, +sold: Nat, +V: Nat, +h: T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V)))) -> T.Le(sum0, Nat.add(Nat.sub(lagS, V), Nat.mul(1n+sold, V))):
  +e = {{Su.up(lagS, V) : T.Le(lagS, Nat.add(Nat.sub(lagS, V), V))}}
  @lin{{{{ sum0 <= w + (V + x) ||| sum0 <= lagS + x :: h ||| lagS <= w + V :: e ||| w := Nat.sub(lagS, V) ||| x := Nat.mul(sold, V) }}}}

def held_left(v: Li.Slid) -> {{In.left(v) == held(Se.bt(v)) : Nat}}:
  match v:
    case Li.Slid{{b, low, g}}:
      {{==}}

'''
X, i, u, cm = 'O', 3, 'u3', 'vu'
OPEN = 'On.Bt{Li.P0{}, low, n}'; NEW = 'On.Bt{Li.P0{}, M.one(), 1n+n}'; oth = 'S, L'
INV = inv('1n+f', O=OPEN, todo='3n <> todo'); vv = vis(3, O=OPEN)
gs = '{==}, {==}, {==}, o2'
NF = '({==} : {Nat.is_eq(1n+n, 60n) == False{} : Bool})'
out += f'''def dry_3.at(cc: Bool, {CD}, +f: Nat, {noX('O')}, +low: U32, +n: Nat, inv: {INV}, +g: {{Nat.is_eq(1n+n, 60n) == cc : Bool}}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{u3 == 1n : Nat}}, +le: T.Le(1n+n, 60n)) -> {RES(vv)}:
  match cc:
    case True{{}}:
{split('      ')}      (St{{{S_(O=NEW, todo='M.swap(todo)', u3='0n')}}}, (Se.sleep_3({arg(ENV)}, a, s, p, tn, {oth}, x, y, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), g),
        {pack(vo=f"Or.ord_nap(3n, f, done, todo, {ordargs()}, {ordargs(u3='0n')}, {AW(O=OPEN)}, {AW(O=NEW)}, {NAPS(O=OPEN)}, Or.slept(n), {NAPS(O=NEW)}, Or.slept(1n+n), vo, {gs}, {{==}}, {{==}}, {{==}}, {{==}}, awake_off(n, 1n+n, o1, g), {linnaps('O', NEW, 1, 'slept_most(Nat.is_eq(1n+n, 60n))')}, A.le_trans(Or.slept(1n+n), 1n, 1n+Or.slept(n), slept_most(Nat.is_eq(1n+n, 60n)), A.zero_le(Or.slept(n))))", vu='({==}, le)')}))
    case False{{}}:
{split('      ')}      (St{{{S_(O=NEW, done='3n <> done', u3='0n')}}}, (Se.idle_3({arg(ENV)}, a, s, p, tn, {oth}, x, y, done, todo, sold, low, n, A.lt_of_succ_le(n, 60n, le), g),
        {pack(vo=seq(3, 'O', OPEN, NEW, 'u3', '0n', oX=True).replace('NF', 'g'), vu='({==}, le)')}))

def dry_3.go({CD}, +f: Nat, {noX('O')}, +low: U32, +n: Nat, inv: {INV}, own: M.Both({{Nat.is_eq(n, 60n) == False{{}} : Bool}}, {{u3 == 1n : Nat}}), +le: M.Both({{low == M.one() : U32}}, T.Le(n, 60n))) -> {RES(vv)}:
  (+o1, +o2) = own
  (l1, +l2) = le
  dry_3.at(Nat.is_eq(1n+n, 60n), {CA}, f, {sel('O')}, low, n, inv, {{==}}, o1, o2, below(n, 60n, l2, o1))

def seat_of_3({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> Or.Seat(Tu.Of{{3n}}, done, todo, Or.awake(nap(O)), u3):
{split()}  seat_3(f, done, todo, {ordargs()}, {AW()}, {NAPS()}, Or.slept(nap(O)), vo)

def out_of({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> Out(O, rsO, r, u0, u3):
{split()}  vu

def left_of({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> Be.Left(tm, r, p):
{split()}  vk

def dry_3({CD}, +f: Nat, {noX('O')}, +low: U32, +n: Nat, +inv: {INV}) -> {RES(vv)}:
  dry_3.go({CA}, f, {sel('O')}, low, n, inv,
    Or.seat_own(3n, done, todo, n, u3, seat_of_3({CTXA}, 1n+f, {S_(O=OPEN, todo='3n <> todo')}, inv), {{==}}),
    out_of({CTXA}, 1n+f, {S_(O=OPEN, todo='3n <> todo')}, inv))

'''
OPEN = 'On.Bt{b, low, n}'; NEW = 'Se.bt(v)'
INV = inv('1n+f', O=OPEN, todo='3n <> todo'); vv = vis(3, O=OPEN)
LN = 'On.lane(3n, 7n, Game.East{})'; W0 = work(O=OPEN); sp = 'On.slow()'
roll = f'G.roll(Li.load(2n, b), n, {sp}, M.one(), {PP}, t, {LN}, {W0})'
OF = f'Li.offer(2n, {PP}, t, {LN}, {W0})'
BLN = '+b: Li.Pos, +low: U32, +n: Nat'
base = f'{CA}, f, {sel("O")}, b, low, n, inv, o1, o2'
SA3 = S_(O=OPEN, todo='3n <> todo')
out += f'''def wet_3.end({CD}, +f: Nat, {noX('O')}, {BLN}, inv: {INV}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{u3 == 1n : Nat}}, +v: Li.Slid, +sold2: Nat, +lagS2: Nat, +h: {{{roll} == G.Moved{{Li.cell_of(2n, v), {work(O=OPEN, sold='sold2')}}} : G.Moved}},
  +ou: Out(Se.bt(v), rsO, r, u0, 0n), +se: Sell(tm, lagS2, r, D, lag, held(Se.bt(v)), V), +ac: T.Le(sum0, Nat.add(lagS2, Nat.mul(sold2, V)))) -> {RES(vv)}:
{split()}  (St{{{S_(O=NEW, done='3n <> done', u3='0n', sold='sold2', lagS='lagS2')}}}, (Se.rolls_3({arg(ENV)}, a, s, p, tn, {oth}, x, y, done, todo, sold, b, low, n, v, a, s, sold2, h),
    {pack(vo=seq(3, 'O', OPEN, NEW, 'u3', '0n', oX=True).replace('NF', 'slid_nap(v)'), vu='ou', ve='se', vm='ac')}))

def sell_of({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> Sell(tm, lagS, r, D, lag, held(O), V):
{split()}  ve

def acc_of({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> T.Le(sum0, Nat.add(lagS, Nat.mul(sold, V))):
{split()}  vm

def wet_3.at(c1: Bool, {CD}, +f: Nat, {noX('O')}, {BLN}, +inv: {INV}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{u3 == 1n : Nat}}, +so: M.Yes(Li.some(b)), +e1: {{Li.at_end(b, {sp}) == c1 : Bool}}, +v: Nat, +k: Ta.K(rsO, b, low, v), +g: T.Le(Nat.add(v, u0), Nat.add(r, 1n))) -> {RES(vv)}:
  match c1:
    case False{{}}:
      wet_3.end({base}, Li.stay(b, {sp}), sold, lagS, Li.roll_stay(b, 2n, n, {sp}, {PP}, t, {LN}, {W0}, so, (%Equal.sym(Bool, Li.at_end(b, {sp}), False{{}}, e1) : M.Yes(Bool.not(_) || Bool.not(Li.is_given({OF}))); {{==}})),
        out_slid(Li.stay(b, {sp}), rsO, r, u0, 0n, Nat.sub(v, 1n), Ta.k_on(rsO, {sp}, mO, False{{}}, okO, b, low, v, k, e1), In.clear_stay(b, {sp}), one_less(v, u0, r, Ta.k_shut(rsO, {sp}, mO, False{{}}, okO, b, low, v, k, waits(b, low, so)), g)),
        (%held_left(Li.stay(b, {sp})) : Sell(tm, lagS, r, D, lag, _, V); %In.stay_left(b, {sp}) : Sell(tm, lagS, r, D, lag, _, V); sell_of({CTXA}, 1n+f, {SA3}, inv)), acc_of({CTXA}, 1n+f, {SA3}, inv))
    case True{{}}:
      wet_3.end({base}, Li.pass(b, {sp}), 1n+sold, Nat.sub(lagS, V), Li.roll_pass(b, 2n, n, {sp}, {PP}, t, {LN}, {W0}, {work(O=OPEN, sold='1n+sold')}, so, Ta.k_two(rsO, {sp}, mO, False{{}}, okO, b, low, v, k), e1, {{==}}),
        out_slid(Li.pass(b, {sp}), rsO, r, u0, 0n, Nat.sub(v, 1n), Ta.k_pass(rsO, {sp}, mO, False{{}}, okO, b, low, v, k, e1), In.clear_pass(b, {sp}), one_less(v, u0, r, Ta.k_shut(rsO, {sp}, mO, False{{}}, okO, b, low, v, k, waits(b, low, so)), g)),
        (%held_left(Li.pass(b, {sp})) : Sell(tm, Nat.sub(lagS, V), r, D, lag, _, V); %In.pass_left(b, {sp}) : Sell(tm, Nat.sub(lagS, V), r, D, lag, _, V);
          sell_off(tm, lagS, r, D, lag, A.pred(Li.count(b)), V, Be.left_most(tm, r, p, left_of({CTXA}, 1n+f, {SA3}, inv)), (%In.full_count(b, so) : Sell(tm, lagS, r, D, lag, _, V); sell_of({CTXA}, 1n+f, {SA3}, inv)))),
        sold_up(sum0, lagS, sold, V, acc_of({CTXA}, 1n+f, {SA3}, inv)))

def wet_3.go2({CD}, +f: Nat, {noX('O')}, {BLN}, +inv: {INV}, +o1: {{Nat.is_eq(n, 60n) == False{{}} : Bool}}, +o2: {{u3 == 1n : Nat}}, +so: M.Yes(Li.some(b)), sg: {SIG.replace('rs,', 'rsO,')}) -> {RES(vv)}:
  (+v, kg) = sg
  (+k, +g) = kg
  wet_3.at(Li.at_end(b, {sp}), {base}, so, {{==}}, v, k, (%o2 : T.Le(Nat.add(v, u0), Nat.add(r, _)); g))

def wet_3.go({CD}, +f: Nat, {noX('O')}, {BLN}, +inv: {INV}, own: M.Both({{Nat.is_eq(n, 60n) == False{{}} : Bool}}, {{u3 == 1n : Nat}}), +so: M.Yes(Li.some(b)), op: M.Both({{n == 0n : Nat}}, {SIG.replace('rs,', 'rsO,')})) -> {RES(vv)}:
  (+o1, +o2) = own
  (z0, sg) = op
  wet_3.go2({base}, so, sg)

def wet_3({CD}, +f: Nat, {noX('O')}, {BLN}, +inv: {INV}, +so: M.Yes(Li.some(b))) -> {RES(vv)}:
  wet_3.go({CA}, f, {sel('O')}, b, low, n, inv, Or.seat_own(3n, done, todo, n, u3, seat_of_3({CTXA}, 1n+f, {SA3}, inv), {{==}}), so,
    out_open(b, low, n, rsO, r, u0, u3, so, out_of({CTXA}, 1n+f, {SA3}, inv)))

def vis_3({CD}, +f: Nat, {SD.replace('+O: On.Bt', 'O: On.Bt')}, +inv: {inv('1n+f', todo='3n <> todo')}) -> {RES(vis(3))}:
  match O:
    case On.Bt{{Li.P0{{}}, +low, +n}}:
      dry_3({CA}, f, {sel('O')}, low, n, inv)
''' + ''.join(f'''    case On.Bt{{Li.P{k}{{{', '.join('+h%d' % j for j in range(k))}}}, +low, +n}}:
      wet_3({CA}, f, {sel('O')}, Li.P{k}{{{', '.join('h%d' % j for j in range(k))}}}, low, n, inv, {{==}})
''' for k in (1, 2, 3)) + '\n'

# The weaver's visit and the loop of gen_loop.py (run by it).
WM = work()
INV0 = inv('1n+f', todo='0n <> todo'); vv0 = vis(0)
RD = f'Se.ready(late, t, a, s)'
BASE = f'{CA}, f, {SA}, inv, o2'
SAI = S_(todo='0n <> todo')
out += f'''# ---- The weaver ----

def works_b(x: On.Bt, +rs: {PG}, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +D: Nat, +old: Nat, +old_a: Nat, i: In_b(x, rs, N, q, C, E, old, lag, old_a, u), +g: T.Le(Nat.add(Nat.mul(old_a, q), old), Nat.add(D, Nat.add(Nat.mul(a, q), R)))) -> In_b(x, rs, N, q, C, E, R, Nat.sub(lag, D), a, u):
  match x:
    case On.Bt{{+b, +low, +n}}:
      In.in_work(rs, N, q, C, E, R, lag, a, u, b, low, n, D, old, old_a, i, g)

def idle_b(x: On.Bt, +rs: {PG}, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, i: In_b(x, rs, N, q, C, E, R, lag, a, u), +e: T.Le(E, Nat.mul(5n, q)), +few: Nat, +top: Nat, +most: Nat, +ha: T.Le(a, few), +hr: T.Le(R, most),
  +h: T.Le(Nat.add(Nat.mul(few, q), Nat.add(Nat.mul(8n, q), Nat.add(most, C))), top)) -> T.Le(lag, top):
  match x:
    case On.Bt{{+b, +low, +n}}:
      In.in_idle(rs, N, q, C, E, R, lag, a, u, b, low, n, i, e, few, top, most, ha, hr, h)

def step_on(r: Nat, +a: Nat, +q: Nat, +D: Nat) -> T.Le(Nat.add(Nat.mul(a, q), Nat.mul(r, D)), Nat.add(D, Nat.add(Nat.mul(a, q), Nat.mul(A.pred(r), D)))):
  match r:
    case 0n:
      @lin{{{{ aq + 0 <= D + (aq + 0) ||| aq := Nat.mul(a, q) }}}}
    case 1n++k:
      @lin{{{{ aq + (D + x) <= D + (aq + x) ||| aq := Nat.mul(a, q) ||| x := Nat.mul(k, D) }}}}

# A craft pays with k items of worth q what its 119 steps to come are worth.
def pay(+a: Nat, +k: Nat, +q: Nat, +D: Nat, +h: T.Le(k, a), +g: T.Le(Nat.mul(k, q), Nat.mul(120n, D))) -> T.Le(Nat.add(Nat.mul(a, q), Nat.mul(0n, D)), Nat.add(D, Nat.add(Nat.mul(Nat.sub(a, k), q), Nat.mul(119n, D)))):
  +e = {{(%A.add_mul(k, Nat.sub(a, k), q) : T.Le(Nat.mul(a, q), _); A.mul_le_mul_r(a, Nat.add(k, Nat.sub(a, k)), q, A.le_of_eq(a, Nat.add(k, Nat.sub(a, k)), Su.sub_yes(a, k, h)))) : T.Le(Nat.mul(a, q), Nat.add(Nat.mul(k, q), Nat.mul(Nat.sub(a, k), q)))}}
  @lin{{{{ aq + 0 <= D + (x + 119*D) ||| aq <= kq + x :: e ||| kq <= 120*D :: g ||| aq := Nat.mul(a, q) ||| kq := Nat.mul(k, q) ||| x := Nat.mul(Nat.sub(a, k), q) }}}}

def out_done(x: On.Bt, +rs: {PG}, +r: Nat, +u3: Nat, o: Out(x, rs, r, 1n, u3), +z: Nat, +h: T.Le(r, 1n+z)) -> Out(x, rs, z, 0n, u3):
  match x:
    case On.Bt{{Li.P0{{}}, +low, +n}}:
      o
''' + ''.join(f'''    case On.Bt{{Li.P{k}{{{', '.join('+h%d' % j for j in range(k))}}}, +low, +n}}:
      out_fewer(Li.P{k}{{{', '.join('h%d' % j for j in range(k))}}}, low, n, rs, r, u3, z, h, o)
''' for k in (1, 2, 3)) + f'''
def flat(+u0: Nat, +N: Nat, +lag: Nat, +top: Nat, +h: T.Le(lag, top)) -> T.Le(lag, Nat.add(top, Nat.mul(0n, N))):
  @lin{{{{ lag <= top + 0 ||| lag <= top :: h }}}}

def did_none(wk: Nat, +p: U32, +p0: U32, +tm: M.Timing, d: Did(1n, wk, p, p0, tm)) -> Did(0n, wk, p, p0, tm):
  (+z, +e) = d
  %Equal.sym(Nat, wk, 0n, z) : Did(0n, _, p, p0, tm)
  Unit{{}}

def did_step(+wk: Nat, +p: U32, +p0: U32, +tm: M.Timing, d: Did(1n, wk, p, p0, tm)) -> Did(0n, 1n, wind(tm, Be.after(tm, p)), p0, tm):
  (+z, +e) = d
  ({{==}}, (%Equal.sym(U32, p, p0, e) : {{wind(tm, Be.after(tm, _)) == wind(tm, Be.after(tm, p0)) : U32}}; {{==}}))

def did_more(+wk: Nat, +p: U32, +p0: U32, +tm: M.Timing, d: Did(1n, wk, p, p0, tm), +lag0: Nat, +lag: Nat, +D: Nat, +h: T.Le(lag0, Nat.add(lag, Nat.mul(wk, D)))) -> T.Le(lag0, Nat.add(Nat.sub(lag, D), Nat.mul(1n, D))):
  (+z, +e) = d
  +g = {{(%z : T.Le(lag0, Nat.add(lag, Nat.mul(_, D))); h) : T.Le(lag0, Nat.add(lag, 0n))}}
  +k = {{Su.up(lag, D) : T.Le(lag, Nat.add(Nat.sub(lag, D), D))}}
  @lin{{{{ lag0 <= w + (D + 0) ||| lag0 <= lag + 0 :: g ||| lag <= w + D :: k ||| w := Nat.sub(lag, D) }}}}

def wind_yes(+tm: M.Timing, +x: U32, +h: {{U32.is_lt(x, Be.full(tm)) == True{{}} : Bool}}) -> {{wind(tm, x) == M.lower(x, Be.whole()) : U32}}:
  %Equal.sym(Bool, U32.is_lt(x, Be.full(tm)), True{{}}, h) : {{M.lower(M.pick(_, x, (x - Be.full(tm) : U32)), Be.whole()) == M.lower(x, Be.whole()) : U32}}
  {{==}}

def wind_no(+tm: M.Timing, +x: U32, +h: {{U32.is_lt(x, Be.full(tm)) == False{{}} : Bool}}) -> {{wind(tm, x) == M.lower((x - Be.full(tm) : U32), Be.whole()) : U32}}:
  %Equal.sym(Bool, U32.is_lt(x, Be.full(tm)), False{{}}, h) : {{M.lower(M.pick(_, x, (x - Be.full(tm) : U32)), Be.whole()) == M.lower((x - Be.full(tm) : U32), Be.whole()) : U32}}
  {{==}}

def sell_step(tm: M.Timing, +lagS: Nat, r: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat, +h: Be.Real(tm, r), +s: Sell(tm, lagS, r, D, lag, n, V)) -> Sell(tm, lagS, A.pred(r), D, Nat.sub(lag, D), n, V):
  match tm r:
    case M.Nominal{{}} 0n:
      Empty.absurd(Sell(M.Nominal{{}}, lagS, 0n, D, Nat.sub(lag, D), n, V), M.clash(h))
    case M.Nominal{{}} 1n++k:
      +e = {{Su.up(lag, D) : T.Le(lag, Nat.add(Nat.sub(lag, D), D))}}
      @lin{{{{ lagS + x <= w + (nV + 119*D) ||| lagS + (D + x) <= lag + (nV + 119*D) :: s ||| lag <= w + D :: e ||| x := Nat.mul(k, D) ||| w := Nat.sub(lag, D) ||| nV := Nat.mul(n, V) }}}}
    case M.Float{{}} r:
      Unit{{}}

def sell_over(tm: M.Timing, +lagS: Nat, +D: Nat, +lag: Nat, +V: Nat, +h: T.Le(Nat.mul(120n, D), V), +s: Sell(tm, lagS, 0n, D, lag, 0n, V)) -> Sell(tm, lagS, 119n, D, Nat.sub(lag, D), 1n, V):
  match tm:
    case M.Nominal{{}}:
      +e = {{Su.up(lag, D) : T.Le(lag, Nat.add(Nat.sub(lag, D), D))}}
      @lin{{{{ lagS + 119*D <= w + (V + 0 + 119*D) ||| lagS + 0 <= lag + (0 + 119*D) :: s ||| lag <= w + D :: e ||| 120*D <= V :: h ||| w := Nat.sub(lag, D) }}}}
    case M.Float{{}}:
      Unit{{}}

def ready_is(+late: Bool, +t: B.Tick, +a: Nat, +s: Nat, +cp: Bool, +ca: Bool, +cs: Bool, +ep: {{power(late, t) == cp : Bool}}, +ea: {{Nat.is_le(10n, a) == ca : Bool}}, +es: {{Nat.is_le(4n, s) == cs : Bool}}) ->
    {{{RD} == ((cp && True{{}}) && (ca && (cs && True{{}}))) : Bool}}:
  %Equal.sym(Bool, power(late, t), cp, ep) : {{((_ && True{{}}) && (Nat.is_le(10n, a) && (Nat.is_le(4n, s) && True{{}}))) == ((cp && True{{}}) && (ca && (cs && True{{}}))) : Bool}}
  %Equal.sym(Bool, Nat.is_le(10n, a), ca, ea) : {{((cp && True{{}}) && (_ && (Nat.is_le(4n, s) && True{{}}))) == ((cp && True{{}}) && (ca && (cs && True{{}}))) : Bool}}
  %Equal.sym(Bool, Nat.is_le(4n, s), cs, es) : {{((cp && True{{}}) && (ca && (_ && True{{}}))) == ((cp && True{{}}) && (ca && (cs && True{{}}))) : Bool}}
  {{==}}

def few(+k: Nat, +a: Nat, +h: {{Nat.is_le(1n+k, a) == False{{}} : Bool}}) -> T.Le(a, k):
  A.succ_le_of_lt(a, 1n+k, A.lt_of_le_false(1n+k, a, h))

def cold_of({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> Cold(power(late, t), lag, top):
{split()}  vh

# It stands still in this tick.
def mix_idle({CD}, +f: Nat, {SD}, inv: {INV0}, +o2: {{u0 == 1n : Nat}}, +rd: {{{RD} == False{{}} : Bool}}, +lw: T.Le(lag, top)) -> {RES(vv0)}:
{split()}  (St{{{S_(done='0n <> done', u0='0n')}}}, (Se.mix_rest({arg(ENV)}, a, s, p, tn, S, O, L, x, y, done, todo, sold, rd),
    {pack(vo=f"Or.ord_go(0n, f, done, todo, {ordargs()}, {ordargs(u0='0n')}, {AW()}, {NAPS()}, Or.slept(nap(O)), vo, o2, {{==}}, {{==}}, {{==}}, {{==}})",
          vu='out_done(O, rsO, r, u3, (%o2 : Out(O, rsO, r, _, u3); vu), r, A.le_succ(r))', vw='flat(u0, N, lag, top, lw)', vd='did_none(wk, p, p0, tm, (%o2 : Did(_, wk, p, p0, tm); vd))')}))

def did_of({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> Did(u0, wk, p, p0, tm):
{split()}  vd

# It works and the craft goes on.
@def P2 = M.lower(Be.after(tm, p), Be.whole())
def mix_step({CD}, +f: Nat, {SD}, inv: {INV0}, +o2: {{u0 == 1n : Nat}}, +rd: {{{RD} == True{{}} : Bool}}, +ep: {{power(late, t) == True{{}} : Bool}}, +el: {{U32.is_lt(Be.after(tm, p), Be.full(tm)) == True{{}} : Bool}}, bt: M.Both(Be.Real(tm, r), Be.Left(tm, A.pred(r), @P2)), +tt: T.Le(lag, Nat.add(top, N)), +dd: Did(1n, wk, p, p0, tm)) -> {RES(vv0)}:
{split()}  (br, bl) = bt
  (St{{{S_(done='0n <> done', u0='0n', p='@P2', r='A.pred(r)', lag='Nat.sub(lag, D)', wk='1n')}}}, (Se.mix_on({arg(ENV)}, a, s, p, tn, S, O, L, x, y, done, todo, sold, rd, el),
    {pack(vo=f"Or.ord_go(0n, f, done, todo, {ordargs()}, {ordargs(u0='0n')}, {AW()}, {NAPS()}, Or.slept(nap(O)), vo, o2, {{==}}, {{==}}, {{==}}, {{==}})",
          vl='works_b(L, rsI, N, q, C1, E0, Nat.mul(A.pred(r), D), lag, a, u2, D, Nat.mul(r, D), a, vl, step_on(r, a, q, D))',
          vs='works_b(S, rsS, N, qc, C2, E1, Nat.mul(A.pred(r), D), lag, s, u1, D, Nat.mul(r, D), s, vs, step_on(r, s, qc, D))',
          vk='bl', vu='out_done(O, rsO, r, u3, (%o2 : Out(O, rsO, r, _, u3); vu), A.pred(r), pred_up(r))',
          vw='flat(u0, N, Nat.sub(lag, D), top, less_top(lag, D, N, top, tt, fD))', vh='(%Equal.sym(Bool, power(late, t), True{}, ep) : Cold(_, Nat.sub(lag, D), top); Unit{})',
          ve='sell_step(tm, lagS, r, D, lag, held(O), V, br, ve)', vn='did_more(wk, p, p0, tm, dd, lag0, lag, D, vn)',
          vd='(%wind_yes(tm, Be.after(tm, p), el) : Did(0n, 1n, _, p0, tm); did_step(wk, p, p0, tm, dd))')}))

'''
helpers = f'''def pred_up(r: Nat) -> T.Le(r, 1n+A.pred(r)):
  match r:
    case 0n:
      {{==}}
    case 1n++k:
      A.le_refl(k)

def less_top(+lag: Nat, +D: Nat, +N: Nat, +top: Nat, +h: T.Le(lag, Nat.add(top, N)), +g: T.Le(N, D)) -> T.Le(Nat.sub(lag, D), top):
  Su.down(lag, D, top, @lin{{{{ lag <= D + top ||| lag <= top + N :: h ||| N <= D :: g }}}})

def fewer_step(+rs: {PG}, +b: Li.Pos, +low: U32, +r: Nat, +u3: Nat, +z: Nat, +h: T.Le(r, 1n+z), o: Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 1n), Nat.add(r, u3)))>) -> Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 0n), Nat.add(z, u3)))>:
  (+v, kg) = o
  (k, +g) = kg
  (v, (k, @lin{{{{ v + 0 <= z + u3 ||| v + 1 <= r + u3 :: g ||| r <= 1 + z :: h }}}}))

def fewer_pair(b: Li.Pos, +low: U32, +n: Nat, +rs: {PG}, +r: Nat, +u3: Nat, o: M.Both({{n == 0n : Nat}}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 0n), Nat.add(r, u3)))>), +so: M.Yes(Li.some(b))) -> Out(On.Bt{{b, low, n}}, rs, r, 0n, u3):
  match b:
    case Li.P0{{}}:
      Empty.absurd(Out(On.Bt{{Li.P0{{}}, low, n}}, rs, r, 0n, u3), M.clash(so))
{CASES.replace('BODY', 'o')}
def fewer_at(+b: Li.Pos, +low: U32, +n: Nat, +rs: {PG}, +r: Nat, +u3: Nat, +z: Nat, +h: T.Le(r, 1n+z), +so: M.Yes(Li.some(b)), o: M.Both({{n == 0n : Nat}}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 1n), Nat.add(r, u3)))>)) -> Out(On.Bt{{b, low, n}}, rs, z, 0n, u3):
  (e, sg) = o
  fewer_pair(b, low, n, rs, z, u3, (e, fewer_step(rs, b, low, r, u3, z, h, sg)), so)

'''
out = out.replace('def out_done(', helpers + 'def out_done(', 1)
import re as _re
out = _re.sub(r'out_fewer\((Li\.P\d\{[^}]*\}), low, n, rs, r, u3, z, h, o\)', r'fewer_at(\1, low, n, rs, r, u3, z, h, {==}, o)', out)

# The end of a craft, the choice between the weaver's cases, and the loop.
OPE = 'On.Bt{Li.P0{}, M.one(), n}'; NW = 'On.Bt{Li.P1{0}, M.one(), 0n}'
WK = 'Nat.is_eq(n, 60n)'
INVE = inv('1n+f', O=OPE, todo='0n <> todo', r='0n'); vve = vis(0, O=OPE)
PO = 'M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole())'
OVER = f'Se.Over({arg(ENV)}, a, s, p, tn, S, n, L, x, y, done, todo, sold)'
nm = 'SOLxy'
su6 = lambda k: 'o%s + (o%s + (o%s + (o%s + o%s)))' % tuple('Z' if (q_ == 'O' and k) else q_ for q_ in nm)
LG = '@lin{{ oO + (oS + (0 + (oL + (ox + oy)))) <= ' + su6(0) + ' ||| ' + ' ||| '.join(f"o{q_} := " + ('M.ones(%s)' % WK if q_ == 'O' else f'Or.slept(nap({q_}))' if q_ in 'SL' else f'Or.slept({q_})') for q_ in nm) + ' }}'
out += f'''def ones_two(c: Bool) -> {{Nat.add(M.ones(Bool.not(c)), M.ones(c)) == 1n : Nat}}:
  match c:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

# The craft ends: its item goes to the outlet belt, which is empty.
def mix_over({CD}, +f: Nat, {dec(ST, ('O','r'))}, +n: Nat, inv: {INVE}, +o2: {{u0 == 1n : Nat}}, +ep: {{power(late, t) == True{{}} : Bool}}, +el: {{U32.is_lt(Be.after(tm, p), Be.full(tm)) == False{{}} : Bool}}, +ha: T.Le(10n, a), +hs: T.Le(4n, s), +bl: Be.Left(tm, 119n, {PO}), +tt: T.Le(lag, Nat.add(top, N)), +dd: Did(1n, wk, p, p0, tm), ov: {OVER}) -> {RES(vve)}:
{split()}  (+k, +h) = ov
  (St{{{S_(a='Nat.sub(a, 10n)', s='Nat.sub(s, 4n)', p=PO, tn='1n+k', O=NW, done='0n <> done', todo=f'M.wake({WK}, 3n, todo)', r='119n', lag='Nat.sub(lag, D)', wk='1n', u0='0n', u3=f'Nat.add(u3, M.ones({WK}))')}}}, (h,
    {pack(vo=f"(%ones_two({WK}) : Or.Ord(f, 0n <> done, M.wake({WK}, 3n, todo), 0n, u1, u2, Nat.add(u3, M.ones({WK})), Or.awake(nap(S)), Or.awake(nap(L)), _, {NAPS(O=NW)}, 0n); Or.ord_give({WK}, f, done, todo, {ordargs()}, 0n, {AW(O=OPE)}, {NAPS(O=OPE)}, Or.slept(n), {NAPS(O=NW)}, vo, o2, {LG}, A.le_refl(Or.slept(n))))",
          vl='works_b(L, rsI, N, q, C1, E0, Nat.mul(119n, D), lag, Nat.sub(a, 10n), u2, D, Nat.mul(0n, D), a, vl, pay(a, 10n, q, D, ha, fq))',
          vs='works_b(S, rsS, N, qc, C2, E1, Nat.mul(119n, D), lag, Nat.sub(s, 4n), u1, D, Nat.mul(0n, D), s, vs, pay(s, 4n, qc, D, hs, fc))',
          vk='bl', vu=f'({{==}}, (mO, (Ta.k_push(rsO, On.slow(), mO, False{{}}, okO, Li.P0{{}}, M.one(), 0n, ({Z}, (iO, A.le_of_eq(Ta.wait(rsO, {Z}), 0n, jO))), {{==}}), full_wait(mO, Nat.add(u3, M.ones({WK})), fO))))',
          vw='flat(u0, N, Nat.sub(lag, D), top, less_top(lag, D, N, top, tt, fD))', vh='(%Equal.sym(Bool, power(late, t), True{}, ep) : Cold(_, Nat.sub(lag, D), top); Unit{})',
          ve='sell_over(tm, lagS, D, lag, V, fV, ve)', vn='did_more(wk, p, p0, tm, dd, lag0, lag, D, vn)',
          vd='(%wind_no(tm, Be.after(tm, p), el) : Did(0n, 1n, _, p0, tm); did_step(wk, p, p0, tm, dd))')}))

'''
out = out.replace('def ones_two(', '''def full_wait(+m: Nat, +u: Nat, +h: T.Le(m, 119n)) -> T.Le(Nat.add(m, 0n), Nat.add(119n, u)):
  @lin{{ m + 0 <= 119 + u ||| m <= 119 :: h }}

def ones_two(''', 1)
BLN = '+b: Li.Pos, +low: U32, +n: Nat'
# Not empty: can't be.
out += f'''# The outlet belt can't hold an item when a craft ends.
def jam_no(+rs: {PG}, +b: Li.Pos, +low: U32, +u3: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), mO, False{{}})), +so: M.Yes(Li.some(b)), +h: T.Le(u3, 1n), +mO: Nat, o: Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 1n), Nat.add(0n, u3)))>) -> Empty:
  (+v, kg) = o
  (k, +g) = kg
  +w = {{Ta.k_shut(rs, On.slow(), mO, False{{}}, ok, b, low, v, k, waits(b, low, so)) : T.Le(1n, v)}}
  M.clash(@lin{{{{ 1 <= 0 ||| v + 1 <= 0 + u3 :: g ||| u3 <= 1 :: h ||| 1 <= v :: w }}}})

def jam_no2(+rs: {PG}, +b: Li.Pos, +low: U32, +n: Nat, +u3: Nat, +mO: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), mO, False{{}})), +so: M.Yes(Li.some(b)), +h: T.Le(u3, 1n), o: M.Both({{n == 0n : Nat}}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 1n), Nat.add(0n, u3)))>)) -> Empty:
  (e, sg) = o
  jam_no(rs, b, low, u3, ok, so, h, mO, sg)

'''.replace('+u3: Nat, +ok: M.Yes', '+u3: Nat, +mO: Nat, +ok: M.Yes').replace('+h: T.Le(u3, 1n), +mO: Nat, o:', '+h: T.Le(u3, 1n), o:').replace('ok, so, h, mO, sg)', 'mO, ok, so, h, sg)')
FACTS2 = f'+o2: {{u0 == 1n : Nat}}, +ep: {{power(late, t) == True{{}} : Bool}}, +el: {{U32.is_lt(Be.after(tm, p), Be.full(tm)) == False{{}} : Bool}}, +ha: T.Le(10n, a), +hs: T.Le(4n, s)'
INVO = inv('1n+f', todo='0n <> todo', r='0n')
INVB = inv('1n+f', O='On.Bt{b, low, n}', todo='0n <> todo', r='0n')
nOr = arg([z for z in ST if z[0] not in ('O','r')])
SAe = lambda o: S_(O=o, todo='0n <> todo', r='0n')
out += f'''def over_0({CD}, +f: Nat, {dec(ST, ('O','r'))}, +low: U32, +n: Nat, +inv: {inv('1n+f', O='On.Bt{Li.P0{}, low, n}', todo='0n <> todo', r='0n')}, {FACTS2}, +bl: Be.Left(tm, 119n, {PO}), +dd: Did(1n, wk, p, p0, tm), +lo: {{M.one() == low : U32}}) -> {RES(vis(0, O='On.Bt{Li.P0{}, low, n}'))}:
  %lo : {RES(vis(0, O='On.Bt{Li.P0{}, _, n}'))}
  mix_over({CA}, f, {nOr}, n, (%Equal.sym(U32, M.one(), low, lo) : {inv('1n+f', O='On.Bt{Li.P0{}, _, n}', todo='0n <> todo', r='0n')}; inv), o2, ep, el, ha, hs, bl, behind({CTXA}, 1n+f, {SAe('On.Bt{Li.P0{}, low, n}')}, inv), dd,
    Se.mix_over({arg(ENV)}, a, s, p, tn, S, n, L, x, y, done, todo, sold, Equal.trans(Bool, {RD}, True{{}}, True{{}}, ready_is(late, t, a, s, True{{}}, True{{}}, True{{}}, ep, ha, hs), {{==}}), el))

def low_one(+low: U32, +n: Nat, o: M.Both({{low == M.one() : U32}}, T.Le(n, 60n))) -> {{M.one() == low : U32}}:
  (e, g) = o
  Equal.sym(U32, low, M.one(), e)

def three_most({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> T.Le(u3, 1n):
{split()}  seat_most(Tu.Of{{3n}}, done, todo, Or.awake(nap(O)), u3, 1n, seat_3(f, done, todo, {ordargs()}, {AW()}, {NAPS()}, Or.slept(nap(O)), vo), slept_most(Bool.not(Nat.is_eq(nap(O), 60n))))

def over({CD}, +f: Nat, {dec(ST, ('O','r'))}, O: On.Bt, +inv: {INVO}, {FACTS2}, +bl: Be.Left(tm, 119n, {PO}), +dd: Did(1n, wk, p, p0, tm)) -> {RES(vis(0))}:
  match O:
    case On.Bt{{Li.P0{{}}, +low, +n}}:
      over_0({CA}, f, {nOr}, low, n, inv, o2, ep, el, ha, hs, bl, dd, low_one(low, n, out_of({CTXA}, 1n+f, {SAe('On.Bt{Li.P0{}, low, n}')}, inv)))
''' + ''.join(f'''    case On.Bt{{{Pk_}, +low, +n}}:
      Empty.absurd({RES(vis(0, O='On.Bt{%s, low, n}' % Pn_))}, jam_no2(rsO, {Pn_}, low, n, u3, mO, okO, {{==}}, three_most({CTXA}, 1n+f, {SAe('On.Bt{%s, low, n}' % Pn_)}, inv), (%o2 : Out(On.Bt{{{Pn_}, low, n}}, rsO, 0n, _, u3); out_of({CTXA}, 1n+f, {SAe('On.Bt{%s, low, n}' % Pn_)}, inv))))
''' for k in (1, 2, 3) for Pk_, Pn_ in [('Li.P%d{%s}' % (k, ', '.join('+h%d' % j for j in range(k))), 'Li.P%d{%s}' % (k, ', '.join('h%d' % j for j in range(k))))]) + '\n'

# The choice between the weaver's cases and the loop of gen_loop.py (run by it).
FC = f'+o2: {{u0 == 1n : Nat}}, +dd: Did(1n, wk, p, p0, tm)'
ATH = f'{CTXA}, 1n+f, {SAI}, inv'
R79 = 'A.mul_le_mul_r(r, 119n, D, Be.left_most(tm, r, p, left_of(%s)))' % ATH
def rdy(cp, ca, cs, v, ep='ep', ea='ea', es='es'): return f'Equal.trans(Bool, {RD}, {v}, {v}, ready_is(late, t, a, s, {cp}, {ca}, {cs}, {ep}, {ea}, {es}), {{==}})'
out += f'''def over_r({CD}, +f: Nat, {SD}, +inv: {INV0}, {FACTS2}, bb: M.Both({{r == 0n : Nat}}, Be.Left(tm, 119n, {PO})), +dd: Did(1n, wk, p, p0, tm)) -> {RES(vv0)}:
  (+re, bl) = bb
  over({CA}, f, {nOr}, O, (%re : {inv('1n+f', todo='0n <> todo', r='_')}; inv), o2, ep, el, ha, hs, bl, dd)

def works(cl: Bool, {CD}, +f: Nat, {SD}, +inv: {INV0}, {FC}, +ep: {{power(late, t) == True{{}} : Bool}}, +ha: T.Le(10n, a), +hs: T.Le(4n, s), +el: {{U32.is_lt(Be.after(tm, p), Be.full(tm)) == cl : Bool}}) -> {RES(vv0)}:
  match cl:
    case True{{}}:
      mix_step({CA}, f, {SA}, inv, o2, {rdy('True{}','True{}','True{}','True{}', ea='ha', es='hs')}, ep, el, Be.beat_on(tm, r, p, left_of({ATH}), el), behind({ATH}), dd)
    case False{{}}:
      over_r({CA}, f, {SA}, inv, o2, ep, el, ha, hs, Be.beat_over(tm, r, p, left_of({ATH}), el), dd)

def choose(cp: Bool, ca: Bool, cs: Bool, {CD}, +f: Nat, {SD}, +inv: {INV0}, {FC}, +ep: {{power(late, t) == cp : Bool}}, +ea: {{Nat.is_le(10n, a) == ca : Bool}}, +es: {{Nat.is_le(4n, s) == cs : Bool}}) -> {RES(vv0)}:
  match cp ca cs:
    case False{{}} +ca +cs:
      mix_idle({CA}, f, {SA}, inv, o2, {rdy('False{}','ca','cs','False{}')}, (%ep : Cold(_, lag, top); cold_of({ATH})))
    case True{{}} False{{}} +cs:
      mix_idle({CA}, f, {SA}, inv, o2, {rdy('True{}','False{}','cs','False{}')}, idle_b(L, rsI, N, q, C1, E0, Nat.mul(r, D), lag, a, u2, in_of_2({ATH}), fE0, 9n, top, Nat.mul(119n, D), few(9n, a, ea), {R79}, f9))
    case True{{}} True{{}} False{{}}:
      mix_idle({CA}, f, {SA}, inv, o2, {rdy('True{}','True{}','False{}','False{}')}, idle_b(S, rsS, N, qc, C2, E1, Nat.mul(r, D), lag, s, u1, in_of_1({ATH}), fE1, 3n, top, Nat.mul(119n, D), few(3n, s, es), {R79}, f9C))
    case True{{}} True{{}} True{{}}:
      works(U32.is_lt(Be.after(tm, p), Be.full(tm)), {CA}, f, {SA}, inv, o2, dd, ep, ea, es, {{==}})

def seat_of_0({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> Or.Seat(Tu.Of{{0n}}, done, todo, Or.awake(0n), u0):
{split()}  seat_0(f, done, todo, {ordargs()}, {AW()}, {NAPS()}, Or.slept(nap(O)), vo)

def vis_0.go({CD}, +f: Nat, {SD}, +inv: {INV0}, own: M.Both({{Nat.is_eq(0n, 60n) == False{{}} : Bool}}, {{u0 == 1n : Nat}})) -> {RES(vv0)}:
  (o1, +o2) = own
  choose(power(late, t), Nat.is_le(10n, a), Nat.is_le(4n, s), {CA}, f, {SA}, inv, o2, (%o2 : Did(_, wk, p, p0, tm); did_of({ATH})), {{==}}, {{==}}, {{==}})

def vis_0({CD}, +f: Nat, {SD}, +inv: {INV0}) -> {RES(vv0)}:
  vis_0.go({CA}, f, {SA}, inv, Or.seat_own(0n, done, todo, 0n, u0, seat_of_0({ATH}), {{==}}))

# ---- The loop ----

def ord_past({ORDD}) -> Or.Cnt(Tu.Past{{8n}}, done, todo, 0n):
  (h0, z0) = h
  (h1, z1) = z0
  (h2, z2) = z1
  (h3, z3) = z2
  (hp, z7) = z3
  (g1, g2) = hp
  g1

def ord_fuel({ORDD}) -> Or.Fuel(todo, o, f):
  (h0, z0) = h
  (h1, z1) = z0
  (h2, z2) = z1
  (h3, z3) = z2
  (hp, z7) = z3
  (hr, hf) = z7
  hf

def past_of({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> Or.Cnt(Tu.Past{{8n}}, done, todo, 0n):
{split()}  ord_past(f, done, todo, {ordargs()}, {AW()}, {NAPS()}, Or.slept(nap(O)), vo)

def fuel_of({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> Or.Fuel(todo, Or.slept(nap(O)), f):
{split()}  ord_fuel(f, done, todo, {ordargs()}, {AW()}, {NAPS()}, Or.slept(nap(O)), vo)

# Whichever block is next.
def any_visit(i: Nat, {CD}, +f: Nat, {SD}, +inv: {inv('1n+f', todo='Con{i, todo}')}) -> Res({CTXA}, f, Se.visit(tm, late, codes, t, i, {WM})):
  match i:
''' + ''.join(f'''    case {i}n:
      vis_{i}({CA if i in (0,1,2,3) else CTXA}, f, {SA}, inv)
''' for i in range(8)) + f'''    case 8n++j:
      Empty.absurd(Res({CTXA}, f, Se.visit(tm, late, codes, t, 8n+j, {WM})), Or.in_range(8n+j, 8n, done, todo, past_of({CTXA}, 1n+f, {S_(todo='Con{8n+j, todo}')}, inv), A.zero_le(j)))

def empty(xs: +List<Nat>) -> Bool:
  match xs:
    case Nil{{}}:
      True{{}}
    case Con{{x, r}}:
      False{{}}

def todo_of(x: St) -> +List<Nat>:
  match x:
    case St{{{SA}}}:
      todo

# At the end of the loop nothing is left to visit.
def End({CTX}, +w: G.Work) -> Data:
  Sigma<&2, &2, Nat, f => Sigma<&2, &2, St, x => M.Both({{w == work_st(x) : G.Work}}, M.Both(M.Yes(empty(todo_of(x))), Inv_st({CTXA}, f, x)))>>

def onward({CTX}, +f: Nat, +w: G.Work, rs2: Res({CTXA}, f, w), k: @+x: St -> @+h: Inv_st({CTXA}, f, x) -> End({CTXA}, G.run(f, {PP}, t, work_st(x)))) -> End({CTXA}, G.run(f, {PP}, t, w)):
  (+x, eh) = rs2
  (+e, +h) = eh
  %Equal.sym(G.Work, w, work_st(x), e) : End({CTXA}, G.run(f, {PP}, t, _))
  k(x, h)

def loop(f: Nat, {CD}, x: St, +inv: Inv_st({CTXA}, f, x)) -> End({CTXA}, G.run(f, {PP}, t, work_st(x))):
  match f x:
    case 0n St{{{', '.join('Nil{}' if n == 'todo' else '+' + n for n, _ in ST)}}}:
      (0n, (St{{{S_(todo='Nil{}')}}}, ({{==}}, ({{==}}, inv))))
    case 0n St{{{', '.join('Con{+i, +rest}' if n == 'todo' else '+' + n for n, _ in ST)}}}:
      Empty.absurd(End({CTXA}, G.run(0n, {PP}, t, {work(todo='Con{i, rest}')})), M.clash(fuel_of({CTXA}, 0n, {S_(todo='Con{i, rest}')}, inv)))
    case 1n++g St{{{', '.join('Nil{}' if n == 'todo' else '+' + n for n, _ in ST)}}}:
      (1n+g, (St{{{S_(todo='Nil{}')}}}, ({{==}}, ({{==}}, inv))))
    case 1n++g St{{{', '.join('Con{+i, +rest}' if n == 'todo' else '+' + n for n, _ in ST)}}}:
      onward({CTXA}, g, Se.visit(tm, late, codes, t, i, {work(todo='rest')}), any_visit(i, {CA}, g, {S_(todo='rest')}, inv), x2 => h => loop(g, {CA}, x2, h))
'''

open(f'{HERE}/src_bend/WeaverLoop.bend', 'w').write(out)
