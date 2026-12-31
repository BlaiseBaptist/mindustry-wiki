# Writes src_bend/SurgeCook.bend, SurgeOver.bend and SurgeLoop.bend: the smelter's visit and the loop over a tick.
from loopdefs import *
o_ = mk('Iv.'); inv, RES, ORD, NAPS, AW, SO, AWL = o_.inv, o_.RES, o_.ORD, o_.NAPS, o_.AW, o_.SO, o_.AWL
NOTE = '# Written by explore/surge/gen/gen_cook.py and fill.py.\n'
gp = f'{HERE}/pyra_loop5.src'
IM = ('A', 'B', 'G', 'Game', 'M', 'Be', 'In', 'Li', 'On', 'Oc', 'Or', 'Se', 'Iv', 'Su', 'Ta', 'Tu', 'T')
PO = 'M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole())'
P2 = 'M.lower(Be.after(tm, p), Be.whole())'
INV0 = inv('1n+f', todo='0n <> todo'); vv0 = vis(0); RD = f"Se.ready(late, t, {', '.join(AS)})"; SAI = S_(todo='0n <> todo')
CS = L('c'); STP = f"{ENVA}, {MXA}, {barg()}, {', '.join(XS)}, done, todo, sold"
def casesb(body): return ''.join(f'''    case Li.P{k}{{{', '.join('h%d' % j for j in range(k))}}}:
      {body}
''' for k in (1, 2, 3))
def conj(xs):
    r = xs[-1]
    for x in reversed(xs[:-1]): r = f'({x} && {r})'
    return r
def rdt(cp, xs): return f"(({cp} && True{{}}) && {conj(list(xs) + ['True{}'])})"
lead = [f'Nat.is_le({NEED[i]}n, a{i})' for i in I]
SG = lambda e, z='r': f'Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, {e}), Nat.add({z}, u5)))>'
s = imports(*IM) + f'''
# What the smelter's visit does to the invariant of SurgeInv.bend while no craft ends.
{NOTE}
def pred_up(r: Nat) -> T.Le(r, 1n+A.pred(r)):
  match r:
    case 0n:
      {{==}}
    case 1n+k:
      A.le_refl(k)

def less_top(+lag: Nat, +D: Nat, +N: Nat, +top: Nat, +h: T.Le(lag, Nat.add(top, N)), +g: T.Le(N, D)) -> T.Le(Nat.sub(lag, D), top):
  Su.down(lag, D, top, @lin{{{{ lag <= D + top ||| lag <= top + N :: h ||| N <= D :: g }}}})

def works_b(x: On.Bt, +rs: {PG}, +N: Nat, +q: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +D: Nat, +old: Nat, +old_a: Nat, i: Iv.In_b(x, rs, N, q, E, old, lag, old_a, u), +g: T.Le(Nat.add(Nat.mul(old_a, q), old), Nat.add(D, Nat.add(Nat.mul(a, q), R)))) -> Iv.In_b(x, rs, N, q, E, R, Nat.sub(lag, D), a, u):
  match x:
    case On.Bt{{+b, +low, +n}}:
      In.in_work(rs, N, q, 0n, E, R, lag, a, u, b, low, n, D, old, old_a, i, g)

def idle_b(x: On.Bt, +rs: {PG}, +N: Nat, +q: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, i: Iv.In_b(x, rs, N, q, E, R, lag, a, u), +e: T.Le(E, Nat.mul(5n, q)), +few: Nat, +top: Nat, +most: Nat, +ha: T.Le(a, few), +hr: T.Le(R, most),
  +h: T.Le(Nat.add(Nat.mul(few, q), Nat.add(Nat.mul(8n, q), Nat.add(most, 0n))), top)) -> T.Le(lag, top):
  match x:
    case On.Bt{{+b, +low, +n}}:
      In.in_idle(rs, N, q, 0n, E, R, lag, a, u, b, low, n, i, e, few, top, most, ha, hr, h)

def step_on(r: Nat, +a: Nat, +q: Nat, +D: Nat) -> T.Le(Nat.add(Nat.mul(a, q), Nat.mul(r, D)), Nat.add(D, Nat.add(Nat.mul(a, q), Nat.mul(A.pred(r), D)))):
  match r:
    case 0n:
      @lin{{{{ aq + 0 <= D + (aq + 0) ||| aq := Nat.mul(a, q) }}}}
    case 1n+k:
      @lin{{{{ aq + (D + x) <= D + (aq + x) ||| aq := Nat.mul(a, q) ||| x := Nat.mul(k, D) }}}}

# A craft pays with k items of worth q what its 74 steps to come are worth.
def pay(+a: Nat, +k: Nat, +q: Nat, +D: Nat, +h: T.Le(k, a), +g: T.Le(Nat.mul(k, q), Nat.mul(75n, D))) -> T.Le(Nat.add(Nat.mul(a, q), Nat.mul(0n, D)), Nat.add(D, Nat.add(Nat.mul(Nat.sub(a, k), q), Nat.mul(74n, D)))):
  +e = {{(%A.add_mul(k, Nat.sub(a, k), q) : T.Le(Nat.mul(a, q), _); A.mul_le_mul_r(a, Nat.add(k, Nat.sub(a, k)), q, A.le_of_eq(a, Nat.add(k, Nat.sub(a, k)), Su.sub_yes(a, k, h)))) : T.Le(Nat.mul(a, q), Nat.add(Nat.mul(k, q), Nat.mul(Nat.sub(a, k), q)))}}
  @lin{{{{ aq + 0 <= D + (x + 74*D) ||| aq <= kq + x :: e ||| kq <= 75*D :: g ||| aq := Nat.mul(a, q) ||| kq := Nat.mul(k, q) ||| x := Nat.mul(Nat.sub(a, k), q) }}}}

def fewer_step(+rs: {PG}, +b: Li.Pos, +low: U32, +r: Nat, +u5: Nat, +z: Nat, +h: T.Le(r, 1n+z), o: {SG('1n')}) -> {SG('0n', 'z')}:
  (+v, kg) = o
  (k, +g) = kg
  (v, (k, @lin{{{{ v + 0 <= z + u5 ||| v + 1 <= r + u5 :: g ||| r <= 1 + z :: h }}}}))

def fewer_pair(b: Li.Pos, +low: U32, +n: Nat, +rs: {PG}, +r: Nat, +u5: Nat, o: M.Both({{n == 0n : Nat}}, {SG('0n')}), +so: M.Yes(Li.some(b))) -> Iv.Out(On.Bt{{b, low, n}}, rs, r, 0n, u5):
  match b:
    case Li.P0{{}}:
      Empty.absurd(Iv.Out(On.Bt{{Li.P0{{}}, low, n}}, rs, r, 0n, u5), M.clash(so))
{casesb('o')}
def fewer_at(+b: Li.Pos, +low: U32, +n: Nat, +rs: {PG}, +r: Nat, +u5: Nat, +z: Nat, +h: T.Le(r, 1n+z), +so: M.Yes(Li.some(b)), o: M.Both({{n == 0n : Nat}}, {SG('1n')})) -> Iv.Out(On.Bt{{b, low, n}}, rs, z, 0n, u5):
  (e, sg) = o
  fewer_pair(b, low, n, rs, z, u5, (e, fewer_step(rs, b, low, r, u5, z, h, sg)), so)

def out_done(x: On.Bt, +rs: {PG}, +r: Nat, +u5: Nat, o: Iv.Out(x, rs, r, 1n, u5), +z: Nat, +h: T.Le(r, 1n+z)) -> Iv.Out(x, rs, z, 0n, u5):
  match x:
    case On.Bt{{Li.P0{{}}, +low, +n}}:
      o
''' + ''.join(f'''    case On.Bt{{Li.P{k}{{{', '.join('+h%d' % j for j in range(k))}}}, +low, +n}}:
      fewer_at(Li.P{k}{{{', '.join('h%d' % j for j in range(k))}}}, low, n, rs, r, u5, z, h, {{==}}, o)
''' for k in (1, 2, 3)) + '\n'
old = open(gp).read()
h = old[old.index('def flat('):old.index('def ready_is(')].replace('{{', '{').replace('}}', '}')
import re
h = h.replace('80n', '75n').replace('79n', '74n').replace('80*', '75*').replace('79*', '74*').replace('1n++k', '1n+k')
h = re.sub(r'(?<![\w.])(Did|Sell|wind)\(', r'Iv.\1(', h)
s += h
RT = lambda k: rdt('_' if k == 0 else 'cp', ['_' if j == k else (f'k{j}' if j < k else lead[j - 1]) for j in I])
ALLC = rdt('cp', L('k'))
s += f'''def ready_is(+late: Bool, +t: B.Tick, {nat(AS)}, +cp: Bool, {', '.join(f'+k{i}: Bool' for i in I)}, +ep: {{Iv.power(late, t) == cp : Bool}}, {', '.join(f'+e{i}: {{{lead[i - 1]} == k{i} : Bool}}' for i in I)}) ->
    {{{RD} == {ALLC} : Bool}}:
  %Equal.sym(Bool, Iv.power(late, t), cp, ep) : {{{RT(0)} == {ALLC} : Bool}}
''' + ''.join(f'  %Equal.sym(Bool, {lead[i - 1]}, k{i}, e{i}) : {{{RT(i)} == {ALLC} : Bool}}\n' for i in I) + f'''  {{==}}

def few(+k: Nat, +a: Nat, +h: {{Nat.is_le(1n+k, a) == False{{}} : Bool}}) -> T.Le(a, k):
  A.succ_le_of_lt(a, 1n+k, A.lt_of_le_false(1n+k, a, h))

'''
O2 = '+o2: {u0 == 1n : Nat}'; VO0 = f"Or.ord_go(0n, f, done, todo, {uargs()}, {uargs(u0='0n')}, {AW()}, {NAPS()}, {SO()}, vo, o2, " + '{==}, ' * 5 + '{==})'
VU = lambda z, h_: f'out_done(O, rsO, r, u5, (%o2 : Iv.Out(O, rsO, r, _, u5); vu), {z}, {h_})'
s += f'''# It stands still in this tick.
def mix_idle({CD}, +f: Nat, {SD}, inv: {INV0}, {O2}, +rd: {{{RD} == False{{}} : Bool}}, +lw: T.Le(lag, top)) -> {RES(vv0)}:
{split()}  (Iv.St{{{S_(done='0n <> done', u0='0n')}}}, (Se.mix_rest({STP}, rd),
    {pack(vo=VO0, vu=VU('r', 'A.le_succ(r)'), vw='flat(u0, N, lag, top, lw)', vd='did_none(wk, p, p0, tm, (%o2 : Iv.Did(_, wk, p, p0, tm); vd))')}))

# It works and the craft goes on.
def mix_step({CD}, +f: Nat, {SD}, inv: {INV0}, {O2}, +rd: {{{RD} == True{{}} : Bool}}, +ep: {{Iv.power(late, t) == True{{}} : Bool}}, +el: {{U32.is_lt(Be.after(tm, p), Be.full(tm)) == True{{}} : Bool}}, bt: M.Both(Be.Real(tm, r), Be.Left(tm, A.pred(r), {P2})), +tt: T.Le(lag, Nat.add(top, N)), +dd: Iv.Did(1n, wk, p, p0, tm)) -> {RES(vv0)}:
{split()}  (br, bl) = bt
  (Iv.St{{{S_(done='0n <> done', u0='0n', p=P2, r='A.pred(r)', lag='Nat.sub(lag, D)', wk='1n')}}}, (Se.mix_on({STP}, rd, el),
    {pack(vo=VO0, **{f'i{i}': f'works_b(B{i}, rs, N, q{i}, E{i}, Nat.mul(A.pred(r), D), lag, a{i}, u{i}, D, Nat.mul(r, D), a{i}, i{i}, step_on(r, a{i}, q{i}, D))' for i in I},
          vk='bl', vu=VU('A.pred(r)', 'pred_up(r)'), vw='flat(u0, N, Nat.sub(lag, D), top, less_top(lag, D, N, top, tt, fD))', vh='(%Equal.sym(Bool, Iv.power(late, t), True{}, ep) : Iv.Cold(_, Nat.sub(lag, D), top); Unit{})',
          ve='sell_step(tm, lagS, r, D, lag, Iv.held(O), V, br, ve)', vn='did_more(wk, p, p0, tm, dd, lag0, lag, D, vn)',
          vd='(%wind_yes(tm, Be.after(tm, p), el) : Iv.Did(0n, 1n, _, p0, tm); did_step(wk, p, p0, tm, dd))')}))
'''
write('SurgeCook', s)
# ---- the end of a craft ----
OPE = 'On.Bt{Li.P0{}, M.one(), n}'; NW = 'On.Bt{Li.P1{0}, M.one(), 0n}'; WK = 'Nat.is_eq(n, 60n)'; WAKE = f'M.wake({WK}, 5n, todo)'
INVE = inv('1n+f', O=OPE, todo='0n <> todo', r='0n'); vve = vis(0, O=OPE)
OVER = f"Se.Over({ENVA}, {MXA}, {', '.join(BS)}, n, {', '.join(XS)}, done, todo, sold)"
nm = BS + ['O'] + XS
su = lambda k: ' + ('.join(('0' if k else 'oO') if q == 'O' else f'o{q}' for q in nm) + ')' * (len(nm) - 1)
LG = '@lin{{ oO + (' + su(1) + ') <= ' + su(0) + ' ||| ' + ' ||| '.join(f"o{q} := " + (f'M.ones({WK})' if q == 'O' else f'Oc.slept(Iv.nap({q}))' if q[0] == 'B' else f'Oc.slept({q})') for q in nm) + ' }}'
NOr = ('O', 'r'); dOr = dec(ST, NOr); sOr = sel(*NOr)
LE = ', '.join(f'+h{i}: T.Le({NEED[i]}n, a{i})' for i in I); LEA = ', '.join(L('h'))
FACTS2 = f'{O2}, +ep: {{Iv.power(late, t) == True{{}} : Bool}}, +el: {{U32.is_lt(Be.after(tm, p), Be.full(tm)) == False{{}} : Bool}}, {LE}'
F2A = f'o2, ep, el, {LEA}'; BLD = f'+bl: Be.Left(tm, 74n, {PO})'; DD = '+dd: Iv.Did(1n, wk, p, p0, tm)'
aw5 = AWL(O=OPE); aw5[4] = '_'
u5w = f'Nat.add(u5, M.ones({WK}))'
s = imports(*IM, 'Co', 'Ex') + f'''
# What the smelter's visit does to the invariant of SurgeInv.bend when a craft ends.
{NOTE}
def full_wait(+m: Nat, +u: Nat, +h: T.Le(m, 74n)) -> T.Le(Nat.add(m, 0n), Nat.add(74n, u)):
  @lin{{{{ m + 0 <= 74 + u ||| m <= 74 :: h }}}}

def ones_two(c: Bool) -> {{Nat.add(M.ones(Bool.not(c)), M.ones(c)) == 1n : Nat}}:
  match c:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

# Its item goes to the outlet belt, which is empty.
def mix_over({CD}, +f: Nat, {dOr}, +n: Nat, inv: {INVE}, {FACTS2}, {BLD}, +tt: T.Le(lag, Nat.add(top, N)), {DD}, ov: {OVER}) -> {RES(vve)}:
{split()}  (+k, +h) = ov
  (Iv.St{{{S_(**{f'a{i}': f'Nat.sub(a{i}, {NEED[i]}n)' for i in I}, p=PO, tn='1n+k', O=NW, done='0n <> done', todo=WAKE, r='74n', lag='Nat.sub(lag, D)', wk='1n', u0='0n', u5=u5w)}}}, (h,
    {pack(vo=f"(%ones_two({WK}) : Or.Ord(f, 0n <> done, {WAKE}, {uargs(u0='0n', u5=u5w)}, {', '.join(aw5)}, {NAPS(O=NW)}, 0n); Or.ord_give({WK}, f, done, todo, {uargs()}, 0n, {AW(O=OPE)}, {NAPS(O=OPE)}, Oc.slept(n), {NAPS(O=NW)}, vo, o2, {LG}, A.le_refl(Oc.slept(n))))",
          **{f'i{i}': f'Co.works_b(B{i}, rs, N, q{i}, E{i}, Nat.mul(74n, D), lag, Nat.sub(a{i}, {NEED[i]}n), u{i}, D, Nat.mul(0n, D), a{i}, i{i}, Co.pay(a{i}, {NEED[i]}n, q{i}, D, h{i}, fq{i}))' for i in I},
          vk='bl', vu=f'({{==}}, (mO, (Ta.k_push(rsO, On.slow(), mO, False{{}}, okO, Li.P0{{}}, M.one(), 0n, ({Z0}, (iO, A.le_of_eq(Ta.wait(rsO, {Z0}), 0n, jO))), {{==}}), full_wait(mO, {u5w}, fO))))',
          vw='Co.flat(u0, N, Nat.sub(lag, D), top, Co.less_top(lag, D, N, top, tt, fD))', vh='(%Equal.sym(Bool, Iv.power(late, t), True{}, ep) : Iv.Cold(_, Nat.sub(lag, D), top); Unit{})',
          ve='Co.sell_over(tm, lagS, D, lag, V, fV, ve)', vn='Co.did_more(wk, p, p0, tm, dd, lag0, lag, D, vn)',
          vd='(%Co.wind_no(tm, Be.after(tm, p), el) : Iv.Did(0n, 1n, _, p0, tm); Co.did_step(wk, p, p0, tm, dd))')}))

# The outlet belt can't hold an item when a craft ends.
def jam_no(+rs: {PG}, +b: Li.Pos, +low: U32, +u5: Nat, +mO: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), mO, False{{}})), +so: M.Yes(Li.some(b)), +h: T.Le(u5, 1n), o: {SG('1n', '0n')}) -> Empty:
  (+v, kg) = o
  (k, +g) = kg
  +w = {{Ta.k_shut(rs, On.slow(), mO, False{{}}, ok, b, low, v, k, Ex.waits(b, low, so)) : T.Le(1n, v)}}
  M.clash(@lin{{{{ 1 <= 0 ||| v + 1 <= 0 + u5 :: g ||| u5 <= 1 :: h ||| 1 <= v :: w }}}})

def jam_no2(+rs: {PG}, +b: Li.Pos, +low: U32, +n: Nat, +u5: Nat, +mO: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), mO, False{{}})), +so: M.Yes(Li.some(b)), +h: T.Le(u5, 1n), o: M.Both({{n == 0n : Nat}}, {SG('1n', '0n')})) -> Empty:
  (e, sg) = o
  jam_no(rs, b, low, u5, mO, ok, so, h, sg)

'''
E0 = 'On.Bt{Li.P0{}, low, n}'; E_ = 'On.Bt{Li.P0{}, _, n}'
SAe = lambda o: S_(O=o, todo='0n <> todo', r='0n')
TT = '{==}'
s += f'''def over_0({CD}, +f: Nat, {dOr}, +low: U32, +n: Nat, +inv: {inv('1n+f', O=E0, todo='0n <> todo', r='0n')}, {FACTS2}, {BLD}, {DD}, +lo: {{M.one() == low : U32}}) -> {RES(vis(0, O=E0))}:
  %lo : {RES(vis(0, O=E_))}
  mix_over({CA}, f, {sOr}, n, (%Equal.sym(U32, M.one(), low, lo) : {inv('1n+f', O=E_, todo='0n <> todo', r='0n')}; inv), {F2A}, bl, Iv.behind({CTXA}, 1n+f, {SAe(E0)}, inv), dd,
    Se.mix_over({ENVA}, {MXA}, {', '.join(BS)}, n, {', '.join(XS)}, done, todo, sold, Equal.trans(Bool, {RD}, True{{}}, True{{}}, Co.ready_is(late, t, {', '.join(AS)}, True{{}}, True{{}}, True{{}}, True{{}}, True{{}}, ep, {LEA}), {{==}}), el))

def low_one(+low: U32, +n: Nat, o: M.Both({{low == M.one() : U32}}, T.Le(n, 60n))) -> {{M.one() == low : U32}}:
  (e, g) = o
  Equal.sym(U32, low, M.one(), e)

def over({CD}, +f: Nat, {dOr}, O: On.Bt, +inv: {inv('1n+f', todo='0n <> todo', r='0n')}, {FACTS2}, {BLD}, {DD}) -> {RES(vis(0))}:
  match O:
    case On.Bt{{Li.P0{{}}, +low, +n}}:
      over_0({CA}, f, {sOr}, low, n, inv, {F2A}, bl, dd, low_one(low, n, Iv.out_of({CTXA}, 1n+f, {SAe(E0)}, inv)))
'''
for k in (1, 2, 3):
    a, b = [f"Li.P{k}{{{', '.join(q + 'h%d' % j for j in range(k))}}}" for q in ('+', '')]; o = f'On.Bt{{{b}, low, n}}'
    s += f'''    case On.Bt{{{a}, +low, +n}}:
      Empty.absurd({RES(vis(0, O=o))}, jam_no2(rsO, {b}, low, n, u5, mO, okO, {{==}}, Iv.five_most({CTXA}, 1n+f, {SAe(o)}, inv), (%o2 : Iv.Out({o}, rsO, 0n, _, u5); Iv.out_of({CTXA}, 1n+f, {SAe(o)}, inv))))
'''
s = s.replace('+h1: T.Le', '+l1: T.Le').replace('+h2: T.Le', '+l2: T.Le').replace('+h3: T.Le', '+l3: T.Le').replace('+h4: T.Le', '+l4: T.Le').replace('h1, h2, h3, h4', 'l1, l2, l3, l4')
for i in I: s = s.replace(f'q{i}, D, h{i}, fq{i}', f'q{i}, D, l{i}, fq{i}')
write('SurgeOver', s)
# ---- the choice and the loop ----
ATH = f'{CTXA}, 1n+f, {SAI}, inv'; FC = f'{O2}, {DD}'
R74 = f'A.mul_le_mul_r(r, 74n, D, Be.left_most(tm, r, p, Iv.left_of({ATH})))'
def rdy(ks, v, es=None):
    es = es or L('e')
    return f"Equal.trans(Bool, {RD}, {v}, {v}, Co.ready_is(late, t, {', '.join(AS)}, {', '.join(ks)}, ep, {', '.join(es)}), {{==}})"
EQS = lambda ks: ', '.join(f'+e{i}: {{{lead[i - 1]} == {ks[i - 1]} : Bool}}' for i in I)
s = imports(*IM, 'Co', 'Ex', 'Bl', 'B2', 'Sl2', 'Ov') + f'''
# The loop over the updates of one tick keeps the invariant of SurgeInv.bend.
{NOTE}
def over_r({CD}, +f: Nat, {SD}, +inv: {INV0}, {FACTS2.replace('+h', '+l')}, bb: M.Both({{r == 0n : Nat}}, Be.Left(tm, 74n, {PO})), {DD}) -> {RES(vv0)}:
  (+re, bl) = bb
  Ov.over({CA}, f, {sOr}, O, (%re : {inv('1n+f', todo='0n <> todo', r='_')}; inv), o2, ep, el, l1, l2, l3, l4, bl, dd)

def works(cl: Bool, {CD}, +f: Nat, {SD}, +inv: {INV0}, {FC}, +ep: {{Iv.power(late, t) == True{{}} : Bool}}, {LE.replace('+h', '+e')}, +el: {{U32.is_lt(Be.after(tm, p), Be.full(tm)) == cl : Bool}}) -> {RES(vv0)}:
  match cl:
    case True{{}}:
      Co.mix_step({CA}, f, {SA}, inv, o2, {rdy(['True{}'] * 5, 'True{}')}, ep, el, Be.beat_on(tm, r, p, Iv.left_of({ATH}), el), Iv.behind({ATH}), dd)
    case False{{}}:
      over_r({CA}, f, {SA}, inv, o2, ep, el, e1, e2, e3, e4, Be.beat_over(tm, r, p, Iv.left_of({ATH}), el), dd)

def choose(cp: Bool, {', '.join(f'k{i}: Bool' for i in I)}, {CD}, +f: Nat, {SD}, +inv: {INV0}, {FC}, +ep: {{Iv.power(late, t) == cp : Bool}}, {EQS(L('k'))}) -> {RES(vv0)}:
  match cp k1 k2 k3 k4:
    case False{{}} +k1 +k2 +k3 +k4:
      Co.mix_idle({CA}, f, {SA}, inv, o2, {rdy(['False{}'] + L('k'), 'False{}')}, (%ep : Iv.Cold(_, lag, top); Iv.cold_of({ATH})))
'''
for i in I:
    ks = ['True{}'] * i + ['False{}'] + [f'k{j}' for j in I if j > i]
    s += f"    case {' '.join(k if k[0] != 'k' else '+' + k for k in ks)}:\n      Co.mix_idle({CA}, f, {SA}, inv, o2, {rdy(ks, 'False{}')}, Co.idle_b(B{i}, rs, N, q{i}, E{i}, Nat.mul(r, D), lag, a{i}, u{i}, Iv.in_of_{i}({ATH}), fE{i}, {NEED[i] - 1}n, top, Nat.mul(74n, D), Co.few({NEED[i] - 1}n, a{i}, e{i}), {R74}, f9{i}))\n"
s += f'''    case True{{}} True{{}} True{{}} True{{}} True{{}}:
      works(U32.is_lt(Be.after(tm, p), Be.full(tm)), {CA}, f, {SA}, inv, o2, dd, ep, e1, e2, e3, e4, {{==}})

def vis_0.go({CD}, +f: Nat, {SD}, +inv: {INV0}, own: M.Both({{Nat.is_eq(0n, 60n) == False{{}} : Bool}}, {{u0 == 1n : Nat}})) -> {RES(vv0)}:
  (o1, +o2) = own
  choose(Iv.power(late, t), {', '.join(lead)}, {CA}, f, {SA}, inv, o2, (%o2 : Iv.Did(_, wk, p, p0, tm); Iv.did_of({ATH})), {{==}}, {{==}}, {{==}}, {{==}}, {{==}})

def vis_0({CD}, +f: Nat, {SD}, +inv: {INV0}) -> {RES(vv0)}:
  vis_0.go({CA}, f, {SA}, inv, Oc.seat_own(0n, done, todo, 0n, u0, Iv.seat_of_0({ATH}), {{==}}))

# Whichever block is next.
def any_visit(i: Nat, {CD}, +f: Nat, {SD}, +inv: {inv('1n+f', todo='Con{i, todo}')}) -> Iv.Res({CTXA}, f, Se.visit({ENVA}, i, {work()})):
  match i:
'''
where = {0: '', 1: 'Bl.', 2: 'Bl.', 3: 'B2.', 4: 'B2.', 5: 'Ex.'}
s += ''.join(f'''    case {i}n:
      {where.get(i, 'Sl2.')}vis_{i}({CA if i < 6 else CTXA}, f, {SA}, inv)
''' for i in range(12)) + f'''    case 12n++j:
      Empty.absurd(Iv.Res({CTXA}, f, Se.visit({ENVA}, 12n+j, {work()})), Oc.in_range(12n+j, 12n, done, todo, Iv.past_of({CTXA}, 1n+f, {S_(todo='Con{12n+j, todo}')}, inv), A.zero_le(j)))

def empty(xs: +List<Nat>) -> Bool:
  match xs:
    case Nil{{}}:
      True{{}}
    case Con{{x, r}}:
      False{{}}

def todo_of(x: Iv.St) -> +List<Nat>:
  match x:
    case Iv.St{{{SA}}}:
      todo

# At the end of the loop nothing is left to visit.
def End({CTX}, +w: G.Work) -> Data:
  Sigma<&2, &2, Nat, f => Sigma<&2, &2, Iv.St, x => M.Both({{w == Iv.work_st(x) : G.Work}}, M.Both(M.Yes(empty(todo_of(x))), Iv.Inv_st({CTXA}, f, x)))>>

def onward({CTX}, +f: Nat, +w: G.Work, rs2: Iv.Res({CTXA}, f, w), k: @+x: Iv.St -> @+h: Iv.Inv_st({CTXA}, f, x) -> End({CTXA}, G.run(f, {PP}, t, Iv.work_st(x)))) -> End({CTXA}, G.run(f, {PP}, t, w)):
  (+x, eh) = rs2
  (+e, +h) = eh
  %Equal.sym(G.Work, w, Iv.work_st(x), e) : End({CTXA}, G.run(f, {PP}, t, _))
  k(x, h)

'''
pn = lambda td: ', '.join(td if n == 'todo' else '+' + n for n, _ in ST)
s += f'''def loop(f: Nat, {CD}, x: Iv.St, +inv: Iv.Inv_st({CTXA}, f, x)) -> End({CTXA}, G.run(f, {PP}, t, Iv.work_st(x))):
  match f x:
    case 0n Iv.St{{{pn('Nil{}')}}}:
      (0n, (Iv.St{{{S_(todo='Nil{}')}}}, ({{==}}, ({{==}}, inv))))
    case 0n Iv.St{{{pn('Con{+i, +rest}')}}}:
      Empty.absurd(End({CTXA}, G.run(0n, {PP}, t, {work(todo='Con{i, rest}')})), M.clash(Iv.fuel_of({CTXA}, 0n, {S_(todo='Con{i, rest}')}, inv)))
    case 1n++g Iv.St{{{pn('Nil{}')}}}:
      (1n+g, (Iv.St{{{S_(todo='Nil{}')}}}, ({{==}}, ({{==}}, inv))))
    case 1n++g Iv.St{{{pn('Con{+i, +rest}')}}}:
      onward({CTXA}, g, Se.visit({ENVA}, i, {work(todo='rest')}), any_visit(i, {CA}, g, {S_(todo='rest')}, inv), x2 => h => loop(g, {CA}, x2, h))
'''
write('SurgeLoop', s)
