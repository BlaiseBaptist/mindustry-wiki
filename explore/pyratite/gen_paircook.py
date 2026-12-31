# Writes src_bend/PyraPairCookA.bend and PyraPairCookB.bend: the first half of a mixer's turn, and the whole turn.
from gen_pairmix import *
HEAD = IMP2 + '''import ./PyraPairDump.bend as Du
import ./PyraPairInv.bend as Iv
import ./PyraPairOut.bend as Ot

# The first half of the turn of mixer %s in the 4x3 with two mixers (it cooks, and offers
# what it made), and the whole turn.
# Written by explore/pyratite/gen_paircook.py and fill.py.

'''
GEN = f'''def less_right(+x: Nat, +y: Nat, +R: Nat, +S: Nat, +D: Nat, +h: T.Le(x, y), +g: T.Le(R, Nat.add(D, S))) -> T.Le(Nat.add(x, R), Nat.add(D, Nat.add(y, S))):
  {lin('x + R <= D + (y + S)', ('x <= y','h'), ('R <= D + S','g'))}

def in_step(+a: Nat, +q: Nat, +D: Nat, +r: Nat, +r2: Nat, +h: T.Le(r, 1n+r2)) -> T.Le(Nat.add(Nat.mul(a, q), Nat.mul(r, D)), Nat.add(D, Nat.add(Nat.mul(a, q), Nat.mul(r2, D)))):
  less_right(Nat.mul(a, q), Nat.mul(a, q), Nat.mul(r, D), Nat.mul(r2, D), D, A.le_refl(Nat.mul(a, q)), A.mul_le_mul_r(r, 1n+r2, D, h))

# A craft is paid: k items worth q each, for 80 steps of work.
def in_pay(+a: Nat, +a2: Nat, +k: Nat, +q: Nat, +D: Nat, +r: Nat, +r2: Nat, +h: T.Le(a, Nat.add(k, a2)), +hr: T.Le(Nat.add(79n, r), r2), +g: T.Le(Nat.mul(k, q), Nat.mul(80n, D))) ->
    T.Le(Nat.add(Nat.mul(a, q), Nat.mul(r, D)), Nat.add(D, Nat.add(Nat.mul(a2, q), Nat.mul(r2, D)))):
  +x = {{(%A.add_mul(k, a2, q) : T.Le(Nat.mul(a, q), _); A.mul_le_mul_r(a, Nat.add(k, a2), q, h)) : T.Le(Nat.mul(a, q), Nat.add(Nat.mul(k, q), Nat.mul(a2, q)))}}
  +y = {{(%A.add_mul(79n, r, D) : T.Le(_, Nat.mul(r2, D)); A.mul_le_mul_r(Nat.add(79n, r), r2, D, hr)) : T.Le(Nat.add(Nat.mul(79n, D), Nat.mul(r, D)), Nat.mul(r2, D))}}
  {lin('aq + R <= D + (cq + S)', ('aq <= kq + cq','x'), ('79*D + R <= S','y'), ('kq <= 80*D','g'), aq='Nat.mul(a, q)', cq='Nat.mul(a2, q)', kq='Nat.mul(k, q)', R='Nat.mul(r, D)', S='Nat.mul(r2, D)')}

def less_lag(+lag: Nat, +D: Nat, +top: Nat, +u: Nat, +u2: Nat, +hu: T.Le(u, 1n+u2), +h: T.Le(lag, Nat.add(top, Nat.mul(u, D)))) -> T.Le(Nat.sub(lag, D), Nat.add(top, Nat.mul(u2, D))):
  +m = {{A.mul_le_mul_r(u, 1n+u2, D, hu) : T.Le(Nat.mul(u, D), Nat.add(D, Nat.mul(u2, D)))}}
  Su.down(lag, D, Nat.add(top, Nat.mul(u2, D)), {lin('lag <= D + (top + X)', ('lag <= top + Y','h'), ('Y <= D + X','m'), X='Nat.mul(u2, D)', Y='Nat.mul(u, D)')})

def lag_flat(+lag: Nat, +top: Nat, +u: Nat, +D: Nat, +h: T.Le(lag, top)) -> T.Le(lag, Nat.add(top, Nat.mul(u, D))):
  {lin('lag <= top + X', ('lag <= top','h'), X='Nat.mul(u, D)')}

def done_more(+lag0: Nat, +lag: Nat, +D: Nat, +w: Nat, +w2: Nat, +hw: T.Le(1n+w, w2), +h: T.Le(lag0, Nat.add(lag, Nat.mul(w, D)))) -> T.Le(lag0, Nat.add(Nat.sub(lag, D), Nat.mul(w2, D))):
  +g = {{A.mul_le_mul_r(1n+w, w2, D, hw) : T.Le(Nat.add(D, Nat.mul(w, D)), Nat.mul(w2, D))}}
  +k = {{Su.up(lag, D) : T.Le(lag, Nat.add(Nat.sub(lag, D), D))}}
  {lin('lag0 <= l + Y', ('lag0 <= lag + X','h'), ('D + X <= Y','g'), ('lag <= l + D','k'), l='Nat.sub(lag, D)', X='Nat.mul(w, D)', Y='Nat.mul(w2, D)')}

# The sales: a step of work, and the end of a craft.
def sell_work(tm: M.Timing, +lagS: Nat, +r: Nat, +r2: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat, +h: T.Le(1n+r2, r), +s: Iv.Sell(tm, lagS, r, D, lag, n, V)) -> Iv.Sell(tm, lagS, r2, D, Nat.sub(lag, D), n, V):
  match tm:
    case M.Nominal{{}}:
      +g = {{A.mul_le_mul_r(1n+r2, r, D, h) : T.Le(Nat.add(D, Nat.mul(r2, D)), Nat.mul(r, D))}}
      +k = {{Su.up(lag, D) : T.Le(lag, Nat.add(Nat.sub(lag, D), D))}}
      {lin('lagS + S <= l + (X + 158*D)', ('lagS + R <= lag + (X + 158*D)','s'), ('D + S <= R','g'), ('lag <= l + D','k'), l='Nat.sub(lag, D)', X='Nat.mul(n, V)', R='Nat.mul(r, D)', S='Nat.mul(r2, D)')}
    case M.Float{{}}:
      Unit{{}}

def sell_made(tm: M.Timing, +lagS: Nat, +r: Nat, +r2: Nat, +D: Nat, +lag: Nat, +n: Nat, +n2: Nat, +V: Nat, +hV: T.Le(Nat.mul(80n, D), V), +h: T.Le(r2, Nat.add(79n, r)), +hn: T.Le(1n+n, n2), +s: Iv.Sell(tm, lagS, r, D, lag, n, V)) -> Iv.Sell(tm, lagS, r2, D, Nat.sub(lag, D), n2, V):
  match tm:
    case M.Nominal{{}}:
      +g = {{(%A.add_mul(79n, r, D) : T.Le(Nat.mul(r2, D), _); A.mul_le_mul_r(r2, Nat.add(79n, r), D, h)) : T.Le(Nat.mul(r2, D), Nat.add(Nat.mul(79n, D), Nat.mul(r, D)))}}
      +k = {{Su.up(lag, D) : T.Le(lag, Nat.add(Nat.sub(lag, D), D))}}
      +m = {{A.mul_le_mul_r(1n+n, n2, V, hn) : T.Le(Nat.add(V, Nat.mul(n, V)), Nat.mul(n2, V))}}
      {lin('lagS + S <= l + (Y + 158*D)', ('lagS + R <= lag + (X + 158*D)','s'), ('S <= 79*D + R','g'), ('lag <= l + D','k'), ('V + X <= Y','m'), ('80*D <= V','hV'), l='Nat.sub(lag, D)', X='Nat.mul(n, V)', Y='Nat.mul(n2, V)', R='Nat.mul(r, D)', S='Nat.mul(r2, D)')}
    case M.Float{{}}:
      Unit{{}}

def step_down(r: Nat, +h: T.Le(1n, r)) -> T.Le(1n+A.pred(r), r):
  match r:
    case 0n:
      h
    case 1n++j:
      A.le_refl(1n+j)

def sell_step_0(tm: M.Timing, +lagS: Nat, +r0: Nat, +r1: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat, +h: Be.Real(tm, r0), +s: Iv.Sell(tm, lagS, Nat.add(r0, r1), D, lag, n, V)) -> Iv.Sell(tm, lagS, Nat.add(A.pred(r0), r1), D, Nat.sub(lag, D), n, V):
  match tm:
    case M.Nominal{{}}:
      +g = {{step_down(r0, h) : T.Le(1n+A.pred(r0), r0)}}
      sell_work(M.Nominal{{}}, lagS, Nat.add(r0, r1), Nat.add(A.pred(r0), r1), D, lag, n, V, {lin('1 + (k + r1) <= r0 + r1', ('1 + k <= r0','g'), k='A.pred(r0)')}, s)
    case M.Float{{}}:
      Unit{{}}

def sell_step_1(tm: M.Timing, +lagS: Nat, +r0: Nat, +r1: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat, +h: Be.Real(tm, r1), +s: Iv.Sell(tm, lagS, Nat.add(r0, r1), D, lag, n, V)) -> Iv.Sell(tm, lagS, Nat.add(r0, A.pred(r1)), D, Nat.sub(lag, D), n, V):
  match tm:
    case M.Nominal{{}}:
      +g = {{step_down(r1, h) : T.Le(1n+A.pred(r1), r1)}}
      sell_work(M.Nominal{{}}, lagS, Nat.add(r0, r1), Nat.add(r0, A.pred(r1)), D, lag, n, V, {lin('1 + (r0 + k) <= r0 + r1', ('1 + k <= r1','g'), k='A.pred(r1)')}, s)
    case M.Float{{}}:
      Unit{{}}

def unspent(+a: Nat, +k: Nat, +h: T.Le(k, a)) -> T.Le(a, Nat.add(k, Nat.sub(a, k))):
  A.le_of_eq(a, Nat.add(k, Nat.sub(a, k)), Su.sub_yes(a, k, h))

def sub_small(+a: Nat, +k: Nat, +n: Nat, +h: T.Le(a, n)) -> T.Le(Nat.sub(a, k), n):
  Su.down(a, k, n, {lin('a <= k + n', ('a <= n','h'))})

def did_first(+w: Nat, +p: U32, +p0: U32, +tm: M.Timing, h: Lo.Did(1n, w, p, p0, tm)) -> {{w == 0n : Nat}}:
  (z, e) = h
  z

def pick_1(-X: Data, -Y: Data, h: M.Both(X, Y)) -> X:
  (x, y) = h
  x

def pick_2(-X: Data, -Y: Data, h: M.Both(X, Y)) -> Y:
  (x, y) = h
  y

def able_is(+late: Bool, +t: B.Tick, +k: Nat, +a: Nat, +s: Nat, +c: Nat, +cp: Bool, +ca: Bool, +cs: Bool, +cc: Bool, +hk: {{Nat.is_lt(k, 10n) == True{{}} : Bool}}, +ep: {{Lo.power(late, t) == cp : Bool}}, +ea: {{Nat.is_le(2n, a) == ca : Bool}}, +es: {{Nat.is_le(2n, s) == cs : Bool}}, +ec: {{Nat.is_le(1n, c) == cc : Bool}}) ->
    {{St.able(late, t, k, a, s, c) == ((cp && True{{}}) && (ca && (cs && (cc && True{{}})))) : Bool}}:
  %Equal.sym(Bool, Nat.is_lt(k, 10n), True{{}}, hk) : {{((Lo.power(late, t) && _) && (Nat.is_le(2n, a) && (Nat.is_le(2n, s) && (Nat.is_le(1n, c) && (Nat.is_le(0n, k) && True{{}}))))) == ((cp && True{{}}) && (ca && (cs && (cc && True{{}})))) : Bool}}
  %Equal.sym(Bool, Nat.is_le(0n, k), True{{}}, A.zero_le(k)) : {{((Lo.power(late, t) && True{{}}) && (Nat.is_le(2n, a) && (Nat.is_le(2n, s) && (Nat.is_le(1n, c) && (_ && True{{}}))))) == ((cp && True{{}}) && (ca && (cs && (cc && True{{}})))) : Bool}}
  %Equal.sym(Bool, Lo.power(late, t), cp, ep) : {{((_ && True{{}}) && (Nat.is_le(2n, a) && (Nat.is_le(2n, s) && (Nat.is_le(1n, c) && True{{}})))) == ((cp && True{{}}) && (ca && (cs && (cc && True{{}})))) : Bool}}
  %Equal.sym(Bool, Nat.is_le(2n, a), ca, ea) : {{((cp && True{{}}) && (_ && (Nat.is_le(2n, s) && (Nat.is_le(1n, c) && True{{}})))) == ((cp && True{{}}) && (ca && (cs && (cc && True{{}})))) : Bool}}
  %Equal.sym(Bool, Nat.is_le(2n, s), cs, es) : {{((cp && True{{}}) && (ca && (_ && (Nat.is_le(1n, c) && True{{}})))) == ((cp && True{{}}) && (ca && (cs && (cc && True{{}})))) : Bool}}
  %Equal.sym(Bool, Nat.is_le(1n, c), cc, ec) : {{((cp && True{{}}) && (ca && (cs && (_ && True{{}})))) == ((cp && True{{}}) && (ca && (cs && (cc && True{{}})))) : Bool}}
  {{==}}

def not_three(+K: Nat, +k: Nat, c: Bool, +e: {{Nat.is_lt(k, 10n) == c : Bool}}, +h: T.Le(k, K), no: T.Le(3n, K) -> Empty) -> {{c == True{{}} : Bool}}:
  match c:
    case True{{}}:
      {{==}}
    case False{{}}:
      Empty.absurd({{False{{}} == True{{}} : Bool}}, no(A.le_trans(3n, k, K, A.le_trans(3n, 10n, k, {{==}}, Lo.not_ten(k, 10n, e)), h)))

'''

DU = lambda s: s.replace('Mid_', 'Du.Mid_')
RESV = lambda w: RES(w, 'Iv.')
def cook(j):
    L = 'ab'[j]; o = 1 - j; u = 'u' + L; v = 'u' + 'ba'[j]; kj = f'k{j}'
    INV1 = inv('1n+f', pre='Iv.', **{u: '1n', 'todo': f'{j}n <> todo'})
    CK = f"St.cook_{L}({arg(ENV)}, {arg(WST)})"
    CO = lambda w: f"Du.Cooked_{L}({CTXA}, f, {', '.join(own(j))}, {w})"
    noU = [z for z in ST if z[0] != u]; D1 = dec(noU); A1 = arg(noU)
    gs = ', '.join('{==}' for n in UN)
    GO = f"Od.ord_go({j}n, f, done, todo, {us(**{u: '1n'})}, {us(**{u: '0n'})}, {aw()}, {NAPL()}, {SL()}, {TW()}, vo, {gs}, {{==}}, Du.twice(Nat.is_eq(Lo.nap(O), 60n)))"
    pr = lambda K0, m, r0_, x: f'240*(k0 + k1) + (80*m + (16*e + 3*({x})))'
    uu = lambda x: f'{x} + ub' if j == 0 else f'ua + {x}'
    two = lambda n, x: f'{x} + {n}1' if j == 0 else f'{n}0 + {x}'
    PN = lambda K, m, r, x: f"Ex.Pend({m}, e, " + (f'{K}, k1, {r}, r1, {x}, ub)' if j == 0 else f'k0, {K}, r0, {r}, ua, {x})')
    PV = lambda K, m, r, x: f"240*({two('k', K)}) + (80*({m}) + (16*e + 3*({uu(x)}))) <= 86 + 3*({two('r', r)})"
    pa = '+m: Nat, +e: Nat, +k0: Nat, +k1: Nat, +r0: Nat, +r1: Nat, +ua: Nat, +ub: Nat'; pn = 'm, e, k0, k1, r0, r1, ua, ub'
    pa = pa.replace(f'+{u}: Nat, ', '').replace(f', +{u}: Nat', ''); pn = pn.replace(f', {u}', '')
    pa2 = pa.replace(f'+r{j}: Nat, ', ''); pn2 = pn.replace(f'r{j}, ', '').replace(f', r{j}', '')
    N2 = lambda n, x: (f'Nat.add({x}, {n}1)' if j == 0 else f'Nat.add({n}0, {x})')
    vz2 = '(Unit{}, zB)' if j == 0 else '(zA, Unit{})'
    did = lambda s: f'({s}, dB)' if j == 0 else f'(dA, {s})'
    dj = 'dA' if j == 0 else 'dB'; kjv = ('kA', 'kB')[j]
    lft = lambda s: f'({s}, kB)' if j == 0 else f'(kA, {s})'
    AF = f'Be.after(tm, p{j})'
    out = f"""def pend_rest({pa}, +h: {PN(kj, 'm', f'r{j}', '1n')}) -> {PN(kj, 'm', f'r{j}', '0n')}:
  {lin(PV(kj, 'm', f'r{j}', '0'), (PV(kj, 'm', f'r{j}', '1'), 'h'))}

def pend_work({pa}, +h: {PN(kj, 'm', f'r{j}', '1n')}) -> {PN(kj, 'm', f'A.pred(r{j})', '0n')}:
  +g = {{Lo.pred_up(r{j}) : T.Le(r{j}, 1n+A.pred(r{j}))}}
  {lin(PV(kj, 'm', 'z', '0'), (PV(kj, 'm', f'r{j}', '1'), 'h'), (f'r{j} <= 1 + z', 'g'), z=f'A.pred(r{j})')}

def pend_keep({pa2}, +h: {PN(kj, 'm', '0n', '1n')}) -> {PN(f'1n+{kj}', 'm', '79n', '0n')}:
  {lin(PV(f'(1 + {kj})', 'm', '79', '0'), (PV(kj, 'm', '0', '1'), 'h'))}

def pend_give({pa2}, +h: {PN(kj, 'm', '0n', '1n')}) -> {PN(kj, '3n+m', '79n', '0n')}:
  {lin(PV(kj, '3 + m', '79', '0'), (PV(kj, 'm', '0', '1'), 'h'))}

def rests({CTX}, +f: Nat, {D1}, inv: {INV1}, +rd: {{St.able(late, t, k{j}, a{j}, s{j}, c{j}) == False{{}} : Bool}}, +lw: T.Le(lag, top)) -> {CO(CK)}:
{split(vz=('zA', 'zB'), vd=('dA', 'dB'))}  (dA, dB) = vd
  (Iv.St{{{S_(**{u: '0n'})}}}, (St.rest_{L}({arg(ENV)}, {arg(WST)}, rd),
    {pack(vo=GO, vz=vz2, vp=f'pend_rest({pn}, vp)', vw=f"La.lag_flat(lag, top, {N2('u', '0n').replace('u1','ub').replace('u0','ua')}, D, lw)", vd=did(f'Lo.did_none(w{j}, p{j}, g{j}, tm, {dj})'))}))

"""
    pw = f'M.lower({AF}, Be.whole())'; rp = f'A.pred(r{j})'
    R2 = lambda x: N2('r', x)
    step = lambda st, q: f"La.in_step(Nat.add({st}0, {st}1), {q}, D, Nat.add(r0, r1), {R2(rp)}, {lin(f'r0 + r1 <= 1 + ({two(chr(114), chr(122))})', (f'r{j} <= 1 + z', 'pu'), z=rp)})"
    def wb(X, a2, R, proof, Ro='Nat.mul(Nat.add(r0, r1), D)', a=None):
        rs, q, C, E, st, uu_, cm = IN[X][:7]
        a = a or f'Nat.add({st}0, {st}1)'
        return f"Lo.works_b({X}, {rs}, N, {q}, {C}, {E}, Nat.mul({R}, D), lag, {a2 or a}, {uu_}, D, {Ro}, {a}, {cm}, {proof})"
    lagw = f"La.less_lag(lag, D, top, {N2('u', '1n').replace('u1','ub').replace('u0','ua')}, {N2('u', '0n').replace('u1','ub').replace('u0','ua')}, {lin(f'{uu(1)} <= 1 + ({uu(0)})')}, vw)"
    fdid = lambda law, el: f"(%Lo.{law}(tm, {AF}, {el}) : Lo.Did(0n, 1n, _, g{j}, tm); Lo.did_step(w{j}, p{j}, g{j}, tm, {dj}))"
    HOT = '(%Equal.sym(Bool, Lo.power(late, t), True{}, ep) : Lo.Cold(_, Nat.sub(lag, D), top); Unit{})'
    mored = f"La.done_more(lag0, lag, D, Nat.add(w0, w1), {N2('w', '1n')}, {lin(f'1 + (w0 + w1) <= {two(chr(119), 1)}', (f'w{j} <= 0', 'wz'))}, vn)"
    COMMON = f"+wz: T.Le(w{j}, 0n), +ep: {{Lo.power(late, t) == True{{}} : Bool}}, +rd: {{St.able(late, t, k{j}, a{j}, s{j}, c{j}) == True{{}} : Bool}}"
    out += f"""def works({CTX}, +f: Nat, {D1}, inv: {INV1}, {COMMON}, +el: {{U32.is_lt({AF}, Be.full(tm)) == True{{}} : Bool}}, bt: M.Both(Be.Real(tm, r{j}), Be.Left(tm, {rp}, {pw}))) -> {CO(CK)}:
{split(vk=('kA', 'kB'), vz=('zA', 'zB'))}  (dA, dB) = vd
  (br, bl) = bt
  +pu = {{Lo.pred_up(r{j}) : T.Le(r{j}, 1n+A.pred(r{j}))}}
  (Iv.St{{{S_(**{u: '0n', f'p{j}': pw, f'r{j}': rp, 'lag': 'Nat.sub(lag, D)', f'w{j}': '1n'})}}}, (St.work_{L}({arg(ENV)}, {arg(WST)}, rd, el),
    {pack(vo=GO, vl=wb('L', None, R2(rp), step('a','q')), vs=wb('S', None, R2(rp), step('s','q')), vc=wb('C', None, R2(rp), step('c','qc')), vk=lft('bl'), vz=vz2,
      vp=f'pend_work({pn}, vp)', vw=lagw, vh=HOT, ve=f'La.sell_step_{j}(tm, lagS, r0, r1, D, lag, Nat.add(Lo.held(O), Nat.add(k0, k1)), V, br, ve)', vn=mored, vd=did(fdid('wind_yes', 'el')))}))

"""
    # the end of a craft; r_j = 0
    r0n = {f'r{j}': '0n'}; INV0 = inv('1n+f', pre='Iv.', **{u: '1n', 'todo': f'{j}n <> todo', f'r{j}': '0n'})
    po = f'M.lower(({AF} - Be.full(tm) : U32), Be.whole())'
    noR = [z for z in noU if z[0] != f'r{j}']
    paid = {f'a{j}': f'Nat.sub(a{j}, 2n)', f's{j}': f'Nat.sub(s{j}, 2n)', f'c{j}': f'Nat.sub(c{j}, 1n)', f'p{j}': po}
    def payb(X):
        rs, q, C, E, st, uu_, cm = IN[X][:7]; k = 1 if X == 'C' else 2; a2 = N2(st, f'Nat.sub({st}{j}, {k}n)')
        pr = f"La.in_pay(Nat.add({st}0, {st}1), {a2}, {k}n, {q}, D, {R2('0n')}, {R2('79n')}, {lin(f'{st}0 + {st}1 <= {k} + ({two(st, chr(122))})', (f'{st}{j} <= {k} + z', f'La.unspent({st}{j}, {k}n, h{st})'), z=f'Nat.sub({st}{j}, {k}n)')}, {lin(f'79 + ({two(chr(114), 0)}) <= {two(chr(114), 79)}')}, {'fc' if X == 'C' else 'fq'})"
        return wb(X, a2, R2('79n'), pr, Ro=f"Nat.mul({R2('0n')}, D)")
    cp = lambda n, k: f'La.sub_small({n}{j}, {k}n, 10n, q{n})'
    capj = f"({cp('a',2)}, ({cp('s',2)}, {cp('c',1)}))"
    capo = lambda k: f'Iv.cap_{{}}(a{k}, s{k}, c{k}, cq{k})'
    OVER = f"{COMMON}, +el: {{U32.is_lt({AF}, Be.full(tm)) == False{{}} : Bool}}, +ha: T.Le(2n, a{j}), +hs: T.Le(2n, s{j}), +hc: T.Le(1n, c{j}), +bl: Be.Left(tm, 79n, {po}), +qa: T.Le(a{j}, 10n), +qs: T.Le(s{j}, 10n), +qc_: T.Le(c{j}, 10n)"
    capj = capj.replace('10n, qc)', '10n, qc_)')
    OVA = 'wz, ep, rd, el, ha, hs, hc, bl, qa, qs, qc_'
    noRO = [z for z in noR if z[0] != 'O']
    def made(n, n2, extra): return f"La.sell_made(tm, lagS, {R2('0n')}, {R2('79n')}, D, lag, {n}, {n2}, V, fV, {lin(f'{two(chr(114), 79)} <= 79 + ({two(chr(114), 0)})')}, {extra}, ve)"
    basep = dict(vl=payb('L'), vs=payb('S'), vc=payb('C'), vk=lft('bl'), vw=lagw, vh=HOT, vn=mored, vd=did(fdid('wind_no', 'el')), vq=f'({capj}, qB)' if j == 0 else f'(qA, {capj})')
    WO = work(O=OO); W2 = work(O=ON_, todo=WAKE)
    CKO = f"St.cook_{L}({arg(ENV)}, {arg(WST, O=OO)})"
    HELD0 = 'Nat.add(Li.count(vb), Nat.add(k0, k1))'
    VB = '+vb: Li.Pos, +vbw: U32, +vbn: Nat'
    INVO = INV0.replace('INV', ''); INVO = inv('1n+f', o=SL(OO), pre='Iv.', **{u: '1n', 'todo': f'{j}n <> todo', f'r{j}': '0n', 'O': OO})
    GOO = f"Od.ord_go({j}n, f, done, todo, {us(**{u: '1n'})}, {us(**{u: '0n'})}, {aw(O=OO)}, {NAPL(O=OO)}, {SL(OO)}, {TW(OO)}, vo, {gs}, {{==}}, Du.twice(Nat.is_eq(vbn, 60n)))"
    SP = split(vq=('qA', 'qB'), vk=('kA', 'kB'), vz=('zA', 'zB')) + '  (dA, dB) = vd\n'
    zq = f'(Unit{{}}, Ex.calm_more(3n+m, e, ub, k1, A.zero_le(2n+m)))' if j == 0 else f'(Ex.calm_more(3n+m, e, ua, k0, A.zero_le(2n+m)), Unit{{}})'
    crafted = lambda got: f"G.crafted({got}, Rs.pyratite_mixer(), [Nat.sub(a{j}, 2n), Nat.sub(s{j}, 2n), Nat.sub(c{j}, 1n), k{j}], {po}, tn{j}, {WO})"
    ovl = lambda got, h: f"St.over_{L}({arg(ENV)}, {arg(WST, O=OO)}, rd, el, {got}, {h})"
    out += f"""# The craft ends, and the outlet belt takes the pyratite.
def gives({CD}, +f: Nat, {dec(noRO)}, {VB}, inv: {INVO}, {OVER}, +tk: M.Yes(Li.takes(vb, vbw)), gv: Ot.Gone({WO}, {W2}, True{{}}, {UNL(j, f'tn{j}', WO)})) -> {CO(CKO)}:
{SP}  (+g, +h) = gv
  (Iv.St{{{S_(**{**paid, u: '0n', 'O': ON_, 'todo': WAKE, f'tn{j}': 'g', f'r{j}': '79n', 'm': '3n+m', 'lag': 'Nat.sub(lag, D)', f'w{j}': '1n', 'uo': UP})}}},
    (({ovl(f'Some{{G.Sent{{g, 3n, {W2}}}}}', 'h')} : {{{CKO} == {crafted(f'Some{{G.Sent{{g, 3n, {W2}}}}}')} : G.Moved}}),
    {pack(**basep, vo=f'Du.order_{L}(f, done, todo, {us(**{u: '0n'})}, L, S, C, vb, vbw, vbn, x, y, z, {GOO})', vz=zq,
      vu=f'Du.out_more({ON_}, rsO, 3n+m, e, uo, M.ones(Nat.is_eq(vbn, 60n)), Ex.out_put(rsO, On.slow(), mO, okO, jO, upO, vb, vbw, vbn, m, e, uo, vu, tk))',
      vp=f'pend_give({pn2}, vp)', ve=made(HELD0, 'Nat.add(Li.count(Li.push(vb)), Nat.add(k0, k1))', lin('1 + (n + (k0 + k1)) <= n2 + (k0 + k1)', ('1 + n <= n2', 'Du.one_more(vb, vbw, tk)'), n='Li.count(vb)', n2='Li.count(Li.push(vb))')))}))

# The craft ends, and the outlet belt is full.
def keeps({CD}, +f: Nat, {dec(noRO)}, {VB}, inv: {INVO}, {OVER}, +h: {{{UNL(j, f'tn{j}', WO)} == None{{}} : Maybe<&2, G.Sent>}}) -> {CO(CKO)}:
{SP}  (Iv.St{{{S_(**{**paid, u: '0n', 'O': OO, kj: f'1n+{kj}', f'r{j}': '79n', 'lag': 'Nat.sub(lag, D)', f'w{j}': '1n'})}}},
    (({ovl('None{}', 'h')} : {{{CKO} == {crafted('None{}')} : G.Moved}}),
    {pack(**basep, vo=GOO, vz=vz2, vp=f'pend_keep({pn2}, vp)', ve=made(HELD0, 'Nat.add(Li.count(vb), ' + N2('k', f'1n+{kj}') + ')', lin(f'1 + (n + (k0 + k1)) <= n + ({two(chr(107), "(1 + " + kj + ")")})', n='Li.count(vb)')))}))

def ends(cl: Bool, {CD}, +f: Nat, {dec(noRO)}, {VB}, inv: {INVO}, {OVER}, +tk: {{Li.takes(vb, vbw) == cl : Bool}}) -> {CO(CKO)}:
  match cl:
    case True{{}}:
      gives({CA}, f, {arg(noRO)}, vb, vbw, vbn, inv, {OVA}, tk, Du.gives_{L}(True{{}}, tn{j}, {arg(ENV)}, {arg(MX)}, L, S, C, vb, vbw, vbn, x, y, z, {arg(LISTS)}, tk))
    case False{{}}:
      keeps({CA}, f, {arg(noRO)}, vb, vbw, vbn, inv, {OVA}, Du.gives_{L}(False{{}}, tn{j}, {arg(ENV)}, {arg(MX)}, L, S, C, vb, vbw, vbn, x, y, z, {arg(LISTS)}, tk))

def over({CD}, +f: Nat, {dec(noR).replace('+O: On.Bt', 'O: On.Bt')}, inv: {INV0}, {OVER}) -> {CO(CK)}:
  match O:
    case On.Bt{{+vb, +vbw, +vbn}}:
      ends(Li.takes(vb, vbw), {CA}, f, {arg(noRO)}, vb, vbw, vbn, inv, {OVA}, {{==}})

"""
    IG = lambda w: f"Iv.get_{w}({CTXA}, 1n+f, {SL()}, {S_(**{u: '1n', 'todo': f'{j}n <> todo'})}, inv)"
    cqx = f"Iv.caps_{j}(a0, s0, c0, a1, s1, c1, {IG('vq')})"
    out += f"""def ends_0({CD}, +f: Nat, {D1}, +inv: {INV1}, {COMMON}, +el: {{U32.is_lt({AF}, Be.full(tm)) == False{{}} : Bool}}, +ha: T.Le(2n, a{j}), +hs: T.Le(2n, s{j}), +hc: T.Le(1n, c{j}), bb: M.Both({{r{j} == 0n : Nat}}, Be.Left(tm, 79n, {po})), +cq: Iv.Cap(a{j}, s{j}, c{j})) -> {CO(CK)}:
  (+re, +bl) = bb
  over({CA}, f, {arg(noR)}, (%re : {inv('1n+f', pre='Iv.', **{u: '1n', 'todo': f'{j}n <> todo', f'r{j}': '_'})}; inv), wz, ep, rd, el, ha, hs, hc, bl, Iv.cap_a(a{j}, s{j}, c{j}, cq), Iv.cap_s(a{j}, s{j}, c{j}, cq), Iv.cap_c(a{j}, s{j}, c{j}, cq))

def runs(cl: Bool, {CD}, +f: Nat, {D1}, +inv: {INV1}, {COMMON}, +ha: T.Le(2n, a{j}), +hs: T.Le(2n, s{j}), +hc: T.Le(1n, c{j}), +lf: Be.Left(tm, r{j}, p{j}), +el: {{U32.is_lt({AF}, Be.full(tm)) == cl : Bool}}) -> {CO(CK)}:
  match cl:
    case True{{}}:
      works({CTXA}, f, {A1}, inv, wz, ep, rd, el, Be.beat_on(tm, r{j}, p{j}, lf, el))
    case False{{}}:
      ends_0({CA}, f, {A1}, inv, wz, ep, rd, el, ha, hs, hc, Be.beat_over(tm, r{j}, p{j}, lf, el), {cqx})

"""
    abl = lambda *b: f"Equal.trans(Bool, St.able(late, t, k{j}, a{j}, s{j}, c{j}), {b[-1]}, {b[-1]}, La.able_is(late, t, k{j}, a{j}, s{j}, c{j}, {', '.join(b[:4])}, hk, ep, ea, es, ec), {{==}})"
    T_, F_ = 'True{}', 'False{}'
    def idle(X, few, law):
        rs, q, C, E, st, uu_, cm = IN[X][:7]; fe = IN[X][9]
        return f"Lo.idle_b({X}, {rs}, N, {q}, {C}, {E}, {RR}, lag, Nat.add({st}0, {st}1), {uu_}, {IG('get_' + cm).replace('get_get_', 'get_')}, {fe}, {few + 10}n, top, Nat.mul(158n, D), {lin(f'{st}0 + {st}1 <= {few + 10}', (f'{st}{j} <= {few}', f'Lo.few({few}n, {st}{j}, e{st})'), (f'{st}{o} <= 10', 'qc_' if st == 'c' else f'q{st}'))}, hr, {law})"
    out += f"""# What the mixer does: it waits for power, lead, sand or coal, or it works.
def cooks(cp: Bool, ca_: Bool, cs_: Bool, cc_: Bool, {CD}, +f: Nat, {D1}, +inv: {INV1}, +wz: T.Le(w{j}, 0n), +hk: {{Nat.is_lt(k{j}, 10n) == True{{}} : Bool}}, +hr: T.Le({RR}, Nat.mul(158n, D)), +qa: T.Le(a{o}, 10n), +qs: T.Le(s{o}, 10n), +qc_: T.Le(c{o}, 10n), +lf: Be.Left(tm, r{j}, p{j}),
  +ep: {{Lo.power(late, t) == cp : Bool}}, +ea: {{Nat.is_le(2n, a{j}) == ca_ : Bool}}, +es: {{Nat.is_le(2n, s{j}) == cs_ : Bool}}, +ec: {{Nat.is_le(1n, c{j}) == cc_ : Bool}}) -> {CO(CK)}:
  match cp ca_ cs_ cc_:
    case False{{}} +ca_ +cs_ +cc_:
      rests({CTXA}, f, {A1}, inv, {abl(F_, 'ca_', 'cs_', 'cc_', F_)}, (%ep : Lo.Cold(_, lag, top); {IG('vh')}))
    case True{{}} False{{}} +cs_ +cc_:
      rests({CTXA}, f, {A1}, inv, {abl(T_, F_, 'cs_', 'cc_', F_)}, {idle('L', 1, 'f9')})
    case True{{}} True{{}} False{{}} +cc_:
      rests({CTXA}, f, {A1}, inv, {abl(T_, T_, F_, 'cc_', F_)}, {idle('S', 1, 'f9')})
    case True{{}} True{{}} True{{}} False{{}}:
      rests({CTXA}, f, {A1}, inv, {abl(T_, T_, T_, F_, F_)}, {idle('C', 0, 'f9C')})
    case True{{}} True{{}} True{{}} True{{}}:
      runs(U32.is_lt({AF}, Be.full(tm)), {CA}, f, {A1}, inv, wz, ep, {abl(T_, T_, T_, T_, T_)}, ea, es, ec, lf, {{==}})

"""
    KT = f"La.not_three(Nat.add(k0, k1), k{j}, Nat.is_lt(k{j}, 10n), {{==}}, {lin(f'k{j} <= k0 + k1')}, hn => Ex.few_wait(m, e, k0, k1, r0, r1, {arg([('ua','')], ua='1n' if j == 0 else 'ua')}, {'1n' if j == 1 else 'ub'}, {IG('vp')}, h0, h1, 0n, hn))"
    kk = lambda i: f"La.pick_{i+1}(Be.Left(tm, r0, p0), Be.Left(tm, r1, p1), {IG('vk')})"
    dd = f"La.pick_{j+1}(Lo.Did({'1n' if j == 0 else 'ua'}, w0, p0, g0, tm), Lo.Did({'1n' if j == 1 else 'ub'}, w1, p1, g1, tm), {IG('vd')})"
    cqo = f"Iv.caps_{o}(a0, s0, c0, a1, s1, c1, {IG('vq')})"
    VI = VIS(j); CX = f"St.cook_{L}({arg(ENV)}, {arg(WST)})"
    out += f"""def cook_1({CD}, +f: Nat, {D1}, +inv: {INV1}, +h0: T.Le(r0, 79n), +h1: T.Le(r1, 79n)) -> {CO(CK)}:
  cooks(Lo.power(late, t), Nat.is_le(2n, a{j}), Nat.is_le(2n, s{j}), Nat.is_le(1n, c{j}), {CA}, f, {A1}, inv, A.le_of_eq(w{j}, 0n, La.did_first(w{j}, p{j}, g{j}, tm, {dd})),
    {KT}, A.mul_le_mul_r(Nat.add(r0, r1), 158n, D, {lin('r0 + r1 <= 158', ('r0 <= 79','h0'), ('r1 <= 79','h1'))}),
    {', '.join(f'Iv.cap_{n}(a{o}, s{o}, c{o}, {cqo})' for n in 'asc')}, {kk(j)}, {{==}}, {{==}}, {{==}}, {{==}})

def turn_of({CD}, +f: Nat, {dec(WST)}, +ww: G.Moved, +h: {{{CX} == ww : G.Moved}}, xx: Iv.St, i: Du.Mid_{L}_st({CTXA}, f, xx), +e2: {{ww == Du.moved_{L}({', '.join(own(j))}, xx) : G.Moved}}) -> {RESV(VI)}:
  match xx:
    case {STP.replace('+' + ', +'.join(n for n, _ in ST), ', '.join('+' + 'v' + n for n, _ in ST))}:
      %Equal.sym(G.Moved, {CX}, Du.moved_{L}({', '.join(own(j))}, Iv.St{{{', '.join('v' + n for n, _ in ST)}}}), Equal.trans(G.Moved, {CX}, ww, Du.moved_{L}({', '.join(own(j))}, Iv.St{{{', '.join('v' + n for n, _ in ST)}}}), h, e2)) : {RESV(f'G.settle({j}n, {DUMP(j, "_")})')}
      Du.dump_{L}(B.fire_of(t), {CA}, f, {', '.join(own(j))}, {', '.join('v' + n for n, _ in ST)}, i, {{==}})

def turn_go({CD}, +f: Nat, {dec(WST)}, c: {CO(CK)}) -> {RESV(VI)}:
  (+xx, p) = c
  (+e2, i) = p
  turn_of({CA}, f, {arg(WST)}, {CX}, {{==}}, xx, i, e2)

def turn_1({CD}, +f: Nat, {SD}, +inv: {inv('1n+f', pre='Iv.', todo=f'{j}n <> todo')}, own: M.Both({{Nat.is_eq(0n, 60n) == False{{}} : Bool}}, {{{u} == 1n : Nat}})) -> {RESV(VI)}:
  (o1, +o2) = own
  turn_go({CA}, f, {arg(WST)}, cook_1({CA}, f, {A1}, (%o2 : {inv('1n+f', pre='Iv.', **{u: '_', 'todo': f'{j}n <> todo'})}; inv),
    {', '.join(f'Be.left_most(tm, r{i}, p{i}, La.pick_{i+1}(Be.Left(tm, r0, p0), Be.Left(tm, r1, p1), Iv.get_vk({CTXA}, 1n+f, {SL()}, {S_(todo=f"{j}n <> todo")}, inv)))' for i in (0, 1))}))

# THE TURN OF THE MIXER KEEPS THE INVARIANT.
def vis_{j}({CD}, +f: Nat, {SD}, +inv: {inv('1n+f', pre='Iv.', todo=f'{j}n <> todo')}) -> {RESV(VI)}:
  turn_1({CA}, f, {SA}, inv, Or.seat_own({j}n, done, todo, 0n, {u}, Iv.seat_{j}({CTXA}, 1n+f, {SL()}, {S_(todo=f'{j}n <> todo')}, inv), {{==}}))
"""
    return out
if __name__ == '__main__':
    open('explore/pyratite/src_bend/PyraPairLaws.bend', 'w').write(HEAD.replace("The first half of the turn of mixer %s in the 4x3 with two mixers (it cooks, and offers\n# what it made), and the whole turn.", "Small laws for the turns of the two mixers.") + GEN)
    for j in (0, 1): open(f'explore/pyratite/src_bend/PyraPairCook{"AB"[j]}.bend', 'w').write(HEAD.replace('import ./PyraPairOut', 'import ./PyraPairLaws.bend as La\nimport ./PyraPairOut') % 'AB'[j] + cook(j))
