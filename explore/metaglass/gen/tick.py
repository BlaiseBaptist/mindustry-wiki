# For model/KilnTick.bend, after tick.py of FourRuns.bend with the supply clause of OneAny.bend: one tick keeps the invariant, and what the tick adds to the accounts.
from linarith import lin, le, nat
from const import K
from line import pack, both, unpack, F1, F2, F3
import lists, loop
import re
from loop import sub, cnargs, cnlist, cn_fact, BP, BV, DP, FS, CL, GH, JNV, jn, jg, js, flags, unghost

def uncl(src, ind, inner=None):
    # the rates are called r1 and r2 here, so the record's helper names must differ
    return re.sub(r'\br(\d+)\b', r'jr\1', loop.uncl(src, ind, inner))

ITPL = dict(
    s1='Sch30(Nat.add(cc, sg), a, 0n, 0n, t1, b1, dl1)', lf1='LoF(b1, dl1, lo1)', z1='Nz(b1, n1)', kk1='K30(md, u1, rc, hold(l1, u1, g1), t1)',
    s2='Sch30(Nat.add(cc, sg), s, 0n, 0n, t2, b2, dl2)', lf2='LoF(b2, dl2, lo2)', z2='Nz(b2, n2)', kk2='K30(md, u2, rc, hold(l2, u2, g2), t2)',
    o3='Out3(b3, d3, lo3, cc, 0n, 0n)', z3='Nz(b3, n3)', ck='Clk(t, cc, pr)', rl='Le(1n+rc, md)', wm='Warm(warm, sg)',
    cn='Cn(order, Nil{}, n1, n2, n3)')
ICL = list(ITPL)
IP = [('t', 'M.Timing'), ('md', 'Nat'), ('u1', 'Nat'), ('u2', 'Nat'), ('g1', 'Nat'), ('g2', 'Nat'), ('cc', 'Nat'), ('sg', 'Nat'), ('rc', 'Nat')]
IG = [('t1', 'Nat'), ('t2', 'Nat'), ('dl1', 'Dl'), ('dl2', 'Dl'), ('d3', 'Nat')]
IS = [('a', 'Nat'), ('s', 'Nat'), ('pr', 'U32'), ('b1', 'Pos'), ('lo1', 'U32'), ('n1', 'Nat'), ('b2', 'Pos'), ('lo2', 'U32'), ('n2', 'Nat'),
      ('b3', 'Pos'), ('lo3', 'U32'), ('n3', 'Nat'), ('order', '+List<Nat>'), ('l1', 'Nat'), ('l2', 'Nat'), ('warm', 'Bool')]
INV = [n for n, _ in IP + IG + IS]
def ity(c, **env): return sub(ITPL[c], env)
def inn(**env): return 'IN(%s)' % ', '.join(env.get(n, n) for n in INV)

GP = [('c1', 'Bool'), ('c2', 'Bool'), ('gn1', 'Nat'), ('gp1', 'Nat'), ('gn2', 'Nat'), ('gp2', 'Nat'), ('g1', 'Nat'), ('g2', 'Nat')]
GA = ', '.join(n for n, _ in GP)
TPV = [('t', 'M.Timing'), ('kd', 'Nat'), ('md', 'Nat'), ('ks', '+List<Which>')] + GP + [ ('cc', 'Nat'), ('sg', 'Nat'), ('rc', 'Nat')]
OLD = [('a', 'Nat'), ('s', 'Nat'), ('pr', 'U32'), ('tn', 'Nat'), ('b1', 'Pos'), ('lo1', 'U32'), ('n1', 'Nat'), ('b2', 'Pos'), ('lo2', 'U32'), ('n2', 'Nat'),
       ('b3', 'Pos'), ('lo3', 'U32'), ('n3', 'Nat'), ('n5', 'Nat'), ('n6', 'Nat'), ('order', '+List<Nat>'), ('l1', 'Nat'), ('l2', 'Nat'), ('clock', 'Nat'), ('warm', 'Bool')]
def P_(g, skip=()): return ', '.join('+%s: %s' % (n, T_) for n, T_ in g if n not in skip)
def A_(g, skip=(), **env): return ', '.join(env.get(n, n) for n, _ in g if n not in skip)
ZOLD = 'Z{a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}'
UOLD = 'U{%s, order, l1, l2, clock, warm, False{}}' % ZOLD
def POST(k, u=UOLD): return 'Post(t, kd, md, %s, cc, sg, rc, %s, %s)' % (GA, u, k)
TFP = ('+h3: M.Yes(has3(ks)), +sup1: Le(Nat.mul(kd, 1n+gp1), Nat.mul(30n, Nat.mul(md, gn1))), '
       '+sup2: Le(Nat.mul(kd, 1n+gp2), Nat.mul(30n, Nat.mul(md, gn2))), +md1: Le(1n, md), +kdmd: Le(kd, md)')
TFA = 'h3, sup1, sup2, md1, kdmd'
TK = 'B.tick_of(B.later(clock), warm)'; NOW = 'B.later(clock)'; G = 'gain_of(t)'; FU = 'full_of(t)'
DEM = 'Nat.is_le(md, Nat.add(rc, kd))'; C = 'Nat.add(cc, sg)'; RHO = 'Nat.add(rc, kd)'
IENV = dict(u1='1n+gp1', u2='1n+gp2')
def H(k): return 'owe(False{}, gn%d, gp%d, c%d, g%d)' % (k, k, k, k)
def HO(k, l): return 'owe(Nat.is_le(5n, %s), gn%d, gp%d, c%d, g%d)' % (l, k, k, k, k)
TWO = lin('x + y <= m + m', [('1 + x <= m', 'rl'), ('y <= m', 'kdmd')], dict(x='rc', y='kd', m='md'))
LOWS = '+w1: Low(Nat.add(M.ones(c1), %%s), 1n+gp1, %s), +w2: Low(Nat.add(M.ones(c2), %%s), 1n+gp2, %s)' % (H(1), H(2))
FON = ['sch', 'kk', 'ql', 'nz', 'fr', 'cn']

def defs():
    sig = ''.join('Sigma<&2, &2, %s, %s => ' % (T_, n) for n, T_ in IG)
    t = f'''
# ---- One tick ----

# Before the power is on the kiln does not work; the allowance covers that tick.
def Warm(warm: Bool, +sg: Nat) -> Data:
  match warm:
    case True{{}}:
      Unit
    case False{{}}:
      Le(1n, sg)

def cold_of(warm: Bool, +sg: Nat, +w: Warm(warm, sg)) -> Cold(warm && Nat.is_lt(0n, 10n), sg):
  match warm:
    case True{{}}:
      Unit{{}}
    case False{{}}:
      w

def IN({P_(IP + IG + IS)}) -> Data:
  {both([ity(c) for c in ICL])}

def IZ({P_(IP)}, z: Z, fault: Bool, +order: +List<Nat>, +l1: Nat, +l2: Nat, +warm: Bool) -> Data:
  match z:
    case Z{{+a, +s, m, +pr, tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, n5, n6}}:
      match m:
        case 0n:
          match fault:
            case False{{}}:
              {sig}{inn()}{'>' * len(IG)}
            case True{{}}:
              Empty
        case 1n+k:
          Empty

# The invariant between two ticks: cc steps of the craft left, sg the allowance, rc the demand clock.
def Inv({P_(IP)}, u: U) -> Data:
  match u:
    case U{{+z, +order, +l1, +l2, clock, +warm, +fault}}:
      IZ({A_(IP)}, z, fault, order, l1, l2, warm)

def usz(u: U) -> Nat:
  match u:
    case U{{Z{{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}}, order, l1, l2, clock, warm, fault}}:
      sz(b3)

def l1_of(u: U) -> Nat:
  match u:
    case U{{z, order, l1, l2, clock, warm, fault}}:
      l1

def l2_of(u: U) -> Nat:
  match u:
    case U{{z, order, l1, l2, clock, warm, fault}}:
      l2

# After a tick: the invariant again with what the inlets owe, and the tick's demand paid. z, y: 30 for each item on the
# outlet before and after, x: 30 for each item sold.
def Paid(+kd: Nat, +md: Nat, +rc: Nat, +rc2: Nat, +z: Nat, +c2: Nat, +x: Nat, +y: Nat, +c1: Nat) -> Data:
  Le(Nat.add(Nat.add(kd, rc), Nat.add(Nat.mul(md, z), Nat.mul(md, c2))), Nat.add(Nat.add(Nat.mul(md, x), Nat.add(Nat.mul(md, y), Nat.mul(md, c1))), rc2))

def Post({P_([g for g in TPV if g[0] != 'ks'])}, +u: U, k: Tk) -> Data:
  match k:
    case Tk{{+v, +sold}}:
      Sigma<&2, &2, Nat, cc2 => Sigma<&2, &2, Nat, sg2 => Sigma<&2, &2, Nat, rc2 => M.Both(Inv(t, md, 1n+gp1, 1n+gp2, {HO(1, 'l1_of(v)')}, {HO(2, 'l2_of(v)')}, cc2, sg2, rc2, v),
        Paid(kd, md, rc, rc2, Nat.mul(30n, usz(u)), Nat.add(sg2, cc2), Nat.mul(30n, M.deliver(fault_of(v), sold)), Nat.mul(30n, usz(v)), Nat.add(sg, cc)))>>>

# The demand clock after the tick.
def rn(dem: Bool, +md: Nat, +x: Nat) -> Nat:
  match dem:
    case True{{}}:
      Nat.sub(x, md)
    case False{{}}:
      x

def rn_ge(dem: Bool, +md: Nat, +x: Nat, +e: {{Nat.is_le(md, x) == dem : Bool}}) -> Le(x, Nat.add(rn(dem, md, x), Nat.mul(md, M.ones(dem)))):
  match dem:
    case True{{}}:
      {lin('x <= rs + m1', [('x <= md + rs', 'A.le_of_eq(x, Nat.add(md, Nat.sub(x, md)), Equal.sym(Nat, Nat.add(md, Nat.sub(x, md)), x, A.add_sub_of_le(md, x, e)))'),
                            ('md <= m1', 'A.le_of_eq(md, Nat.mul(md, 1n), Equal.sym(Nat, Nat.mul(md, 1n), md, A.mul_one(md)))')], dict(rs='Nat.sub(x, md)', m1='Nat.mul(md, 1n)'))}
    case False{{}}:
      {lin('x <= x + m0', [], dict(m0='Nat.mul(md, 0n)'))}

def rn_lt(dem: Bool, +md: Nat, +x: Nat, +e: {{Nat.is_le(md, x) == dem : Bool}}, +hx: Le(Nat.add(x, 1n), Nat.add(md, md))) -> Le(1n+rn(dem, md, x), md):
  match dem:
    case True{{}}:
      {lin('1 + rs <= md', [('md + rs <= x', 'A.le_of_eq(Nat.add(md, Nat.sub(x, md)), x, A.add_sub_of_le(md, x, e))'), ('x + 1 <= md + md', 'hx')], dict(rs='Nat.sub(x, md)'))}
    case False{{}}:
      A.succ_le_of_lt(x, md, A.lt_of_le_false(md, x, e))

def mul_le_sum(m: Nat, +o: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +e: Nat, +h: Le(Nat.add(o, Nat.add(a, b)), Nat.add(c, Nat.add(d, e)))) ->
    Le(Nat.add(Nat.mul(m, o), Nat.add(Nat.mul(m, a), Nat.mul(m, b))), Nat.add(Nat.mul(m, c), Nat.add(Nat.mul(m, d), Nat.mul(m, e)))):
  match m:
    case 0n:
      {{==}}
    case 1n+(+p):
      {lin('o + po + (a + pa + (b + pb)) <= c + pc + (d + pd + (e + pe))', [('o + (a + b) <= c + (d + e)', 'h'), ('po + (pa + pb) <= pc + (pd + pe)', 'mul_le_sum(p, o, a, b, c, d, e, h)')],
           {'p' + v: 'Nat.mul(p, %s)' % v for v in 'oabcde'})}

def zz0(+n: Nat, e: {{n == 0n : Nat}}) -> Le(zz(n), 0n):
  %Equal.sym(Nat, n, 0n, e) : Le(zz(_), 0n)
  {{==}}

# A belt with items was visited in this tick.
def VP(b: Pos, +vb: Nat) -> Data:
  match b:
    case P0{{}}:
      Unit
    case P1{{p}}:
      Le(1n, vb)
    case P2{{p, q}}:
      Le(1n, vb)
    case P3{{p, q, r}}:
      Le(1n, vb)

def vb_pos(b: Pos, +vb: Nat, +n: Nat, +nz: Nz(b, n), +h: Le(1n, Nat.add(vb, zz(n)))) -> VP(b, vb):
  match b:
    case P0{{}}:
      Unit{{}}
'''
    for i in (1, 2, 3):
        t += f"    case {BP[i]}:\n      {lin('1 <= vb', [('1 <= vb + z', 'h'), ('z <= 0', 'zz0(n, nz)')], dict(z='zz(n)'))}\n"
    t += f'''
def o3_end(b: Pos, +d3: Nat, +lo: U32, +cc: Nat, +vb: Nat, +vp: VP(b, vb), +o3: Out3(b, d3, lo, cc, 1n, vb)) -> Out3(b, d3, lo, cc, 0n, 0n):
  match b:
    case P0{{}}:
      o3
    case P1{{+p}}:
{unpack('o3', ['ip', 'pp', 'd1', 'dd', 'ol', 'pl'], '      ')}
      {pack(['ip', 'pp', 'd1', lin('d3 + 0 <= cc + 0', [('d3 + vb <= cc + 1', 'dd'), ('1 <= vb', 'vp')]), 'ol', 'pl'])}
    case P2{{+p, +q}}:
{unpack('o3', ['ip', 'pp', 'q0', 'v1', 'v0', 'cl'], '      ')}
      Empty.absurd(Out3(P2{{p, q}}, d3, lo, cc, 0n, 0n), M.clash({lin('1 <= 0', [('1 <= vb', 'vp'), ('vb <= 0', 'v0')])}))
    case P3{{+p, +q, +r}}:
      Empty.absurd(Out3(P3{{p, q, r}}, d3, lo, cc, 0n, 0n), o3)

def lop_of(b: Pos, dl: Dl, +lo: U32, +lf: LoF(b, dl, lo)) -> LoP(b, lo):
  match b:
    case P0{{}}:
      match dl:
        case D0{{}}:
          lf
        case D1{{d}}:
          Empty.absurd(LoP(P0{{}}, lo), lf)
        case D2{{d, e}}:
          Empty.absurd(LoP(P0{{}}, lo), lf)
        case D3{{d, e, f}}:
          Empty.absurd(LoP(P0{{}}, lo), lf)
    case P1{{p}}:
      Unit{{}}
    case P2{{p, q}}:
      Unit{{}}
    case P3{{p, q, r}}:
      Unit{{}}

def LoPf(f: Fd, +lo: U32) -> Data:
  match f:
    case Fd{{level, count, b, n, todo}}:
      LoP(b, lo)

def lop_pushed(b: Pos, +lo: U32) -> LoP(pushed(b), lo):
  match b:
    case P0{{}}:
      Unit{{}}
    case P1{{p}}:
      Unit{{}}
    case P2{{p, q}}:
      Unit{{}}
    case P3{{p, q, r}}:
      Unit{{}}

def lop_fed(ok: Bool, +k: Nat, +level: Nat, +unit: Nat, +count: Nat, +b: Pos, +n: Nat, +todo: +List<Nat>, +lo: U32, +lp: LoP(b, lo)) -> LoPf(mfed(ok, k, level, unit, count, b, n, todo), lo):
  match ok:
    case True{{}}:
      lop_pushed(b, lo)
    case False{{}}:
      lp

def lop_go(rounds: Nat, +k: Nat, +open: Bool, +unit: Nat, f: Fd, +lo: U32, +lp: LoPf(f, lo)) -> LoPf(mfill.go(rounds, k, open, unit, f), lo):
  match rounds:
    case 0n:
      lp
    case 1n+(+p):
      match f:
        case Fd{{+level, +count, +b, +n, +todo}}:
          lop_go(p, k, open, unit, mfed(Nat.is_le(unit, level) && can3(open, b), k, level, unit, count, b, n, todo), lo,
            lop_fed(Nat.is_le(unit, level) && can3(open, b), k, level, unit, count, b, n, todo, lo, lp))

def lop_cap(+unit: Nat, f: Fd, +lo: U32, +lp: LoPf(f, lo)) -> LoPf(mcap(unit, f), lo):
  match f:
    case Fd{{+level, +count, +b, +n, +todo}}:
      lp

# An empty belt after the feed was empty before it: its entrance is still open.
def lop_fill(+k: Nat, +open: Bool, +num: Nat, +unit: Nat, +level: Nat, +b: Pos, +n: Nat, +todo: +List<Nat>, +lo: U32, +lp: LoP(b, lo)) -> LoPf(mfill(k, open, num, unit, level, b, n, todo), lo):
  lop_cap(unit, mfill.go(6n, k, open, unit, Fd{{Nat.add(num, level), 0n, b, n, todo}}), lo, lop_go(6n, k, open, unit, Fd{{Nat.add(num, level), 0n, b, n, todo}}, lo, lp))

def jn_to_vs(+x: Nat, +y: Nat, {loop.params([v for v in JNV if v != 'vs'])}, +e: {{x == y : Nat}}, +j: {jn(vs='x')}) -> {jn(vs='y')}:
  %e : {jn(vs='_')}
  j
'''
    tz = {v: '0' for v in lists.NUMS[:6]}
    t += cn_fact('cn_e0a', tz, 'd0 <= 1') + cn_fact('cn_e0b', tz, '1 <= d0') + cn_fact('cn_mu', {}, 'tl + t0 <= 32')
    for k in '123':
        t += cn_fact('cn_vk' + k, tz, '1 <= d%s + z%s' % (k, k))
    t += lists.cn_lemma('cn_flip0', tz, {**{lists.NUMS[i]: lists.NUMS[i + 6] + ' + 0' for i in range(6)}, **{lists.NUMS[i + 6]: '0' for i in range(6)}})
    fs = ['~at0', '~at1', '~at2', '~at3', '~big', '~any']
    REV = 'List.reverse.go(&2, Nat, done, Nil{})'
    t += '\n# The update order of the next tick is the done list.\ndef cn_end(+done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +cn: Cn(Nil{}, done, n1, n2, n3)) -> Cn(%s, Nil{}, n1, n2, n3):\n' % REV
    for i, g in enumerate(fs):
        a = ['Nat.add(cf(%s, done), 0n)' % fs[j] for j in range(i)] + ['_'] + ['cf(%s, %s)' % (fs[j], REV) for j in range(i + 1, 6)]
        a += ['0n'] * 6 + ['zz(n1)', 'zz(n2)', 'zz(n3)']
        t += '  %%Equal.sym(Nat, cf(%s, %s), Nat.add(cf(%s, done), 0n), cf_rev(%s, done, Nil{})) : CnN(%s)\n' % (g, REV, g, g, ', '.join(a))
    t += '  cn_flip0(%s, cn)\n' % ', '.join(['0n'] * 6 + ['cf(%s, done)' % g for g in fs] + ['zz(n1)', 'zz(n2)', 'zz(n3)'])
    for P in (30,):
        S = str(P)
        def L(goal, hyps, at=None): return lin(goal.replace('P*', S + '*'), [(h.replace('P*', S + '*'), p) for h, p in hyps], at)
        t += f'''
def end_sch{S}(b: Pos, dl: Dl, +c: Nat, +x: Nat, +vb: Nat, +tu: Nat, +vp: VP(b, vb), +sch: Sch{S}(c, x, 1n, vb, tu, b, dl)) -> Sch{S}(c, x, 0n, 0n, tu, b, dl):
  match b dl:
    case P0{{}} D0{{}}:
      sch
'''
        for n in (1, 2, 3):
            new = {'i%d' % j: L('%s + 60 + 0 <= c + P*(x + %d) + 0' % ('def'[j - 1], j), [('%s + 60 + vb <= c + P*(x + %d) + 1' % ('def'[j - 1], j), 'i%d' % j), ('1 <= vb', 'vp')]) for j in range(1, n + 1)}
            t += f"    case {BP[n]} {DP[n]}:\n{unpack('sch', FS[n], '      ')}\n      {pack([new.get(x, x) for x in FS[n]])}\n"
        for i in range(4):
            for j in range(4):
                if i != j:
                    t += f"    case {BP[i]} {DP[j]}:\n      Empty.absurd(Sch{S}(c, x, 0n, 0n, tu, {BV[i]}, {['D0{}', 'D1{d}', 'D2{d, e}', 'D3{d, e, f}'][j]}), sch)\n"
        t += f'''
def end_lo{S}(vb: Nat, b: Pos, +dl: Dl, +c: Nat, +x: Nat, +tu: Nat, +lo: U32, +vp: VP(b, vb), +sch: Sch{S}(c, x, 1n, vb, tu, b, dl), +l: Lo(vb, b, dl, lo)) -> LoF(b, dl, lo):
  match vb:
    case 0n:
      match b:
        case P0{{}}:
          lof_p0_{S}(dl, c, x, 1n, 0n, tu, lo, l, sch)
        case P1{{+p}}:
          Empty.absurd(LoF(P1{{p}}, dl, lo), M.clash(vp))
        case P2{{+p, +q}}:
          Empty.absurd(LoF(P2{{p, q}}, dl, lo), M.clash(vp))
        case P3{{+p, +q, +r}}:
          Empty.absurd(LoF(P3{{p, q, r}}, dl, lo), M.clash(vp))
    case 1n+(+k):
      l

def k_rho{S}(+md: Nat, +u: Nat, -a: Nat, -b: Nat, +level: Nat, +tu: Nat, e: {{a == b : Nat}}, k: K{S}(md, u, a, level, tu)) -> K{S}(md, u, b, level, tu):
  %e : K{S}(md, u, _, level, tu)
  k

# The backlog clause after the tick: the demand clock wrapped exactly when the feed's clock fell.
def k_dem{S}(dem: Bool, +md: Nat, +u: Nat, +x: Nat, +level: Nat, +ta: Nat, +tb: Nat, +e: {{Nat.is_le(md, x) == dem : Bool}}, +kk: K{S}(md, u, x, level, ta),
  +h: Le(ta, Nat.add(tb, M.ones(dem)))) -> K{S}(md, u, rn(dem, md, x), level, tb):
  match dem:
    case True{{}}:
      +kq = {{k_rho{S}(md, u, x, Nat.add(md, Nat.sub(x, md)), level, ta, Equal.sym(Nat, Nat.add(md, Nat.sub(x, md)), x, A.add_sub_of_le(md, x, e)), kk) : K{S}(md, u, Nat.add(md, Nat.sub(x, md)), level, ta)}}
      {L('P*mu + rnu <= P*mL + mtb', [('P*mu + xu <= P*mL + mta', 'kq'),
          ('mu + rnu <= xu', 'A.le_of_eq(Nat.add(Nat.mul(md, u), Nat.mul(Nat.sub(x, md), u)), Nat.mul(Nat.add(md, Nat.sub(x, md)), u), Equal.sym(Nat, Nat.mul(Nat.add(md, Nat.sub(x, md)), u), Nat.add(Nat.mul(md, u), Nat.mul(Nat.sub(x, md), u)), A.add_mul(md, Nat.sub(x, md), u)))'),
          ('mta <= mt1', 'A.mul_le_mul_l(Nat.mul(md, u), ta, Nat.add(tb, 1n), h)'),
          ('mt1 <= mtb + mu1', 'A.le_of_eq(Nat.mul(Nat.mul(md, u), Nat.add(tb, 1n)), Nat.add(Nat.mul(Nat.mul(md, u), tb), Nat.mul(Nat.mul(md, u), 1n)), A.mul_add(Nat.mul(md, u), tb, 1n))'),
          ('mu1 <= mu', 'A.le_of_eq(Nat.mul(Nat.mul(md, u), 1n), Nat.mul(md, u), A.mul_one(Nat.mul(md, u)))')],
          dict(mu='Nat.mul(md, u)', rnu='Nat.mul(Nat.sub(x, md), u)', mL='Nat.mul(md, level)', mtb='Nat.mul(Nat.mul(md, u), tb)', xu='Nat.mul(Nat.add(md, Nat.sub(x, md)), u)',
               mta='Nat.mul(Nat.mul(md, u), ta)', mt1='Nat.mul(Nat.mul(md, u), Nat.add(tb, 1n))', mu1='Nat.mul(Nat.mul(md, u), 1n)'))}
    case False{{}}:
      {L('P*mu + xu <= P*mL + mtb', [('P*mu + xu <= P*mL + mta', 'kk'), ('mta <= mtb0', 'A.mul_le_mul_l(Nat.mul(md, u), ta, Nat.add(tb, 0n), h)'),
          ('mtb0 <= mtb', 'A.mul_le_mul_l(Nat.mul(md, u), Nat.add(tb, 0n), tb, %s)' % lin('tb + 0 <= tb', []))],
          dict(mu='Nat.mul(md, u)', xu='Nat.mul(x, u)', mL='Nat.mul(md, level)', mtb='Nat.mul(Nat.mul(md, u), tb)', mta='Nat.mul(Nat.mul(md, u), ta)', mtb0='Nat.mul(Nat.mul(md, u), Nat.add(tb, 0n))'))}
'''
    return t

def keep():
    E = [('ae', 'Nat'), ('se', 'Nat'), ('pre', 'U32'), ('tne', 'Nat'), ('b1e', 'Pos'), ('lo1e', 'U32'), ('n1e', 'Nat'), ('b2e', 'Pos'), ('lo2e', 'U32'), ('n2e', 'Nat'),
         ('b3e', 'Pos'), ('lo3e', 'U32'), ('n3e', 'Nat'), ('n5e', 'Nat'), ('n6e', 'Nat')]
    ZE = 'Z{ae, se, %s, pre, tne, b1e, lo1e, n1e, b2e, lo2e, n2e, b3e, lo3e, n3e, n5e, n6e}'
    MID = [('lv1', 'Nat'), ('lv2', 'Nat'), ('t1a', 'Nat'), ('t2a', 'Nat')]
    CENV = dict(t='t', dem=DEM, sg0='sg', cc0='cc', ta1='t1a', ta2='t2a', sz0='sz(b3)')
    EENV = dict(CENV, cc='cc2', sg='sg2', t1='t1e', t2='t2e', dl1='dl1e', dl2='dl2e', d3='d3e', a='ae', s='se', pr='pre', b1='b1e', lo1='lo1e', n1='n1e',
                b2='b2e', lo2='lo2e', n2='n2e', b3='b3e', lo3='lo3e', n3='n3e', done='done', todo='Nil{}', sold='sold')
    CARG = ', '.join(CENV[n] for n in ['t', 'dem', 'sg0', 'cc0', 'ta1', 'ta2', 'sz0'])
    UNEW = 'U{%s, List.reverse.go(&2, Nat, done, Nil{}), lv1, lv2, B.later(clock), True{}, False{}}' % (ZE % '0n')
    K1A = '+kk1a: K30(md, 1n+gp1, %s, hold(lv1, 1n+gp1, %s), t1a), +kk2a: K30(md, 1n+gp2, %s, hold(lv2, 1n+gp2, %s), t2a), +rl: Le(1n+rc, md), +kdmd: Le(kd, md)' % (RHO, H(1), RHO, H(2))
    GE = [('cc2', 'Nat'), ('sg2', 'Nat'), ('t1e', 'Nat'), ('t2e', 'Nat'), ('dl1e', 'Dl'), ('dl2e', 'Dl'), ('d3e', 'Nat')]
    jn4 = jn(**dict(EENV, vs='1n', v1='cf(~at1, done)', v2='cf(~at2, done)', v3='cf(~at3, done)'))
    Z0 = 'Nat.mul(30n, sz(b3))'; Z1 = 'Nat.mul(30n, sz(b3e))'; X_ = 'Nat.mul(30n, sold)'; OD = 'M.ones(%s)' % DEM
    AT = dict(rnn='rn(%s, md, %s)' % (DEM, RHO), mod='Nat.mul(md, %s)' % OD, mz='Nat.mul(md, %s)' % Z0, mc2='Nat.mul(md, Nat.add(sg2, cc2))', mx='Nat.mul(md, %s)' % X_, my='Nat.mul(md, %s)' % Z1,
              mc='Nat.mul(md, Nat.add(sg, cc))')
    step = lin('od + (30*n0 + (sg2 + cc2)) <= 30*sold + (30*n1 + (sg + cc))', [('od + sg2 + 30*n0 + cc2 <= 30*sold + 30*n1 + sg + cc', 'sr1')], dict(od=OD, n0='sz(b3)', n1='sz(b3e)'))
    acc = lin('kd + rc + (mz + mc2) <= mx + (my + mc) + rnn', [('mod + (mz + mc2) <= mx + (my + mc)', 'mul_le_sum(md, %s, %s, Nat.add(sg2, cc2), %s, %s, Nat.add(sg, cc), %s)' % (OD, Z0, X_, Z1, step)),
                                                                ('rc + kd <= rnn + mod', 'rn_ge(%s, md, %s, {==})' % (DEM, RHO))], AT)
    hx = lin('rc + kd + 1 <= md + md', [('1 + rc <= md', 'rl'), ('kd <= md', 'kdmd')])
    C2 = 'Nat.add(cc2, sg2)'
    inv4 = ['end_sch30(b1e, dl1e, %s, ae, cf(~at1, done), t1e, vp1, s1)' % C2, 'end_lo30(cf(~at1, done), b1e, dl1e, %s, ae, t1e, lo1e, vp1, s1, l1)' % C2, 'z1',
            'k_dem30(%s, md, 1n+gp1, %s, hold(lv1, 1n+gp1, %s), t1a, t1e, {==}, own30(Nat.is_le(5n, lv1), md, gn1, gp1, %s, lv1, t1a, c1, g1, {==}, kk1a, %s), sr2)' % (DEM, RHO, HO(1, 'lv1'), RHO, TWO),
            'end_sch30(b2e, dl2e, %s, se, cf(~at2, done), t2e, vp2, s2)' % C2, 'end_lo30(cf(~at2, done), b2e, dl2e, %s, se, t2e, lo2e, vp2, s2, l2)' % C2, 'z2',
            'k_dem30(%s, md, 1n+gp2, %s, hold(lv2, 1n+gp2, %s), t2a, t2e, {==}, own30(Nat.is_le(5n, lv2), md, gn2, gp2, %s, lv2, t2a, c2, g2, {==}, kk2a, %s), sr3)' % (DEM, RHO, HO(2, 'lv2'), RHO, TWO),
            'o3_end(b3e, d3e, lo3e, cc2, cf(~at3, done), vp3, o3)', 'z3', 'ck', 'rn_lt(%s, md, %s, {==}, %s)' % (DEM, RHO, hx), 'Unit{}', 'cn_end(done, n1e, n2e, n3e, cn)']
    t = f'''
# The end of the tick: the flags fall, the feeds' clocks and the demand clock are settled.
def keep4({P_(TPV)}, {P_(OLD)}, {P_(MID)}, {P_(E)}, +done: +List<Nat>, +sold: Nat, {P_(GE)}, +cn: Cn(Nil{{}}, done, n1e, n2e, n3e), +jn: {jn4}, {K1A}) ->
    {POST('Tk{%s, sold}' % UNEW)}:
{uncl('jn', '  ', dict(sr=['(+sr1, +x0) = sr', '(+sr2, +sr3) = x0']))}
  +vp1 = {{vb_pos(b1e, cf(~at1, done), n1e, z1, cn_vk1({cnargs('Nil{}', 'done', 'n1e', 'n2e', 'n3e')}, cn)) : VP(b1e, cf(~at1, done))}}
  +vp2 = {{vb_pos(b2e, cf(~at2, done), n2e, z2, cn_vk2({cnargs('Nil{}', 'done', 'n1e', 'n2e', 'n3e')}, cn)) : VP(b2e, cf(~at2, done))}}
  +vp3 = {{vb_pos(b3e, cf(~at3, done), n3e, z3, cn_vk3({cnargs('Nil{}', 'done', 'n1e', 'n2e', 'n3e')}, cn)) : VP(b3e, cf(~at3, done))}}
  (cc2, (sg2, (rn({DEM}, md, {RHO}), ((t1e, (t2e, (dl1e, (dl2e, (d3e, {pack(inv4)}))))),
    {acc}))))
'''
    # keep3: the result of the loop
    je = 'JE(%s, st)' % CARG
    def g3(z, todo, lost): return POST('mt3(St{%s, done, %s, sold, %s}, lv1, lv2, %s, False{})' % (z, todo, lost, NOW))
    zpat = 'Z{+ae, +se, m, +pre, +tne, +b1e, +lo1e, +n1e, +b2e, +lo2e, +n2e, +b3e, +lo3e, +n3e, +n5e, +n6e}'
    body, last = unghost('je', '                  ')
    body = body.replace('+cc,', '+cc2,').replace('+sg,', '+sg2,').replace('+t1,', '+t1e,').replace('+t2,', '+t2e,').replace('+dl1,', '+dl1e,').replace('+dl2,', '+dl2e,').replace('+d3,', '+d3e,')
    jne = dict(EENV, **flags('done'))
    t += f'''
def keep3(st: St, {P_(TPV)}, {P_(OLD)}, {P_(MID)}, +je: {je}, {K1A}) -> {POST('mt3(st, lv1, lv2, %s, False{})' % NOW)}:
  match st:
    case St{{z, +done, todo, +sold, lost}}:
      match z:
        case {zpat}:
          match m:
            case 0n:
              match todo:
                case Nil{{}}:
                  match lost:
                    case False{{}}:
{body}
                      +cn = {{jn_cn({loop.args(JNV, **jne)}, {last}) : Cn(Nil{{}}, done, n1e, n2e, n3e)}}
                      +evs = {{A.le_antisym(cf(~at0, done), 1n, cn_e0a({cnargs('Nil{}', 'done', 'n1e', 'n2e', 'n3e')}, cn), cn_e0b({cnargs('Nil{}', 'done', 'n1e', 'n2e', 'n3e')}, cn)) : {{cf(~at0, done) == 1n : Nat}}}}
                      keep4({A_(TPV)}, {A_(OLD)}, {A_(MID)}, {A_(E)}, done, sold, {A_(GE)}, cn,
                        jn_to_vs(cf(~at0, done), 1n, {loop.args([v for v in JNV if v != 'vs'], **jne)}, evs, {last}), kk1a, kk2a, rl, kdmd)
                    case True{{}}:
                      Empty.absurd({g3(ZE % '0n', 'Nil{}', 'True{}')}, je)
                case Con{{+i, +r}}:
                  Empty.absurd({g3(ZE % '0n', 'Con{i, r}', 'lost')}, je)
            case 1n+(+mm):
              match todo:
                case Nil{{}}:
                  match lost:
                    case False{{}}:
                      Empty.absurd({g3(ZE % '1n+mm', 'Nil{}', 'False{}')}, je)
                    case True{{}}:
                      Empty.absurd({g3(ZE % '1n+mm', 'Nil{}', 'True{}')}, je)
                case Con{{+i, +r}}:
                  Empty.absurd({g3(ZE % '1n+mm', 'Con{i, r}', 'lost')}, je)
'''
    # keep2: after the second feed, run the loop
    ST0 = 'St{Z{a, s, 0n, pr, tn, b1n, lo1, n1n, b2n, lo2, n2n, b3, lo3, n3, n5, n6}, Nil{}, todo2, 0n, False{}}'
    SR0 = '(A.le_refl(sg), (A.le_refl(sg), (A.le_refl(cc), (A.le_refl(t1a), (A.le_refl(t2a), %s)))))' % lin('30*n <= 30*0 + 30*n', [], dict(n='sz(b3)'))
    jt = pack(['cn_mu(%s, cn2)' % cnargs('todo2', 'Nil{}', 'n1n', 'n2n', 'n3'), pack(['cc', 'sg', 't1a', 't2a', 'dl1a', 'dl2a', 'd3',
               pack(['s1a', 'lp1', 'z1a', 's2a', 'lp2', 'z2a', 'o3', 'z3', 'ck', SR0, 'cn2'])])])
    def unfo(src, sfx, ind):
        out = ['%s(+t%sa, +w0) = %s' % (ind, sfx, src), '%s(+dl%sa, +w1) = w0' % (ind, sfx)]
        nm = ['s%sa' % sfx, 'kk%sa' % sfx, 'q%sa' % sfx, 'z%sa' % sfx, 'cn%s' % sfx]
        cur = 'w1'
        for i, n in enumerate(nm[:-1]):
            nxt = nm[-1] if i == len(nm) - 2 else 'y%d' % i
            out.append('%s(+%s, +%s) = %s' % (ind, n, nxt, cur)); cur = nxt
        return '\n'.join(out)
    B1 = '+lv1: Nat, +b1n: Pos, +n1n: Nat, +t1a: Nat, +dl1a: Dl'
    H1 = f'+s1a: Sch30({C}, a, 0n, 0n, t1a, b1n, dl1a), +kk1a: K30(md, 1n+gp1, {RHO}, hold(lv1, 1n+gp1, {H(1)}), t1a), +q1a: Le(1n, t1a), +z1a: Nz(b1n, n1n), +lp1: LoP(b1n, lo1)'
    REST3 = f"+d3: Nat, +o3: {ity('o3')}, +z3: {ity('z3')}, +ck: {ity('ck')}, +rl: {ity('rl')}, +wm: {ity('wm')}"
    t += f'''
def keep2(f2: Fd, {P_(TPV)}, {P_(OLD)}, {B1}, +fo2: FO2({C}, s, md, 1n+gp2, {H(2)}, {RHO}, Nil{{}}, n1n, n3, f2), +lp2: LoPf(f2, lo2),
  {H1}, {REST3}, {TFP}) ->
    {POST('mt2(f2, lv1, a, s, 0n, pr, tn, b1n, lo1, n1n, lo2, b3, lo3, n3, n5, n6, ks, %s, %s, %s, %s, False{})' % (G, FU, TK, NOW))}:
  match f2:
    case Fd{{+lv2, +ct2, +b2n, +n2n, +todo2}}:
{unfo('fo2', '2', '      ')}
      keep3(mrun(32n, ks, {G}, {FU}, {TK}, {ST0}), {A_(TPV)}, {A_(OLD)}, lv1, lv2, t1a, t2a,
        run_keeps(32n, {ST0}, {CARG}, ks, {TK}, h3, cold_of(warm, sg, wm), q1a, q2a, {jt}),
        kk1a, kk2a, rl, kdmd)

def keep1(f1: Fd, {P_(TPV)}, {P_(OLD)}, +fo1: FO1({C}, a, md, 1n+gp1, {H(1)}, {RHO}, Nil{{}}, n2, n3, f1), +lp1: LoPf(f1, lo1),
  +t2: Nat, +dl2: Dl, +s2: {ity('s2')}, +lf2: {ity('lf2')}, +z2: {ity('z2')}, +kk2: {ity('kk2', **IENV)}, {LOWS % ('l1', 'l2')}, {REST3}, {TFP}) ->
    {POST('mt1(f1, a, s, 0n, pr, tn, lo1, b2, lo2, n2, b3, lo3, n3, n5, n6, ks, %s, %s, rb(c2), l2, %s, %s, False{})' % (G, FU, TK, NOW))}:
  match f1:
    case Fd{{+lv1, +ct1, +b1n, +n1n, +todo1}}:
{unfo('fo1', '1', '      ')}
      keep2(mfill(2n, U32.is_le(M.gap(), lo2), M.ones(c2), 1n, l2, b2, n2, todo1), {A_(TPV)}, {A_(OLD)}, lv1, b1n, n1n, t1a, dl1a,
        feed2(U32.is_le(M.gap(), lo2), {C}, s, t2, b2, dl2, lo2, n2, todo1, Nil{{}}, n1n, n3, md, gn2, gp2, c2, g2, rc, kd, l2, {{==}}, s2, lf2, kk2, z2, cn1, sup2, w2, md1,
          {lin('rc + kd <= md + md', [('1 + rc <= md', 'rl'), ('kd <= md', 'kdmd')])}),
        lop_fill(2n, U32.is_le(M.gap(), lo2), M.ones(c2), 1n, l2, b2, n2, todo1, lo2, lop_of(b2, dl2, lo2, lf2)),
        s1a, kk1a, q1a, z1a, lp1, d3, o3, z3, ck, rl, wm, {TFA})
'''
    # keep: open the invariant and feed belt 1
    def gk(z, fault): return 'Post(t, kd, md, %s, cc, sg, rc, U{%s, order, l1, l2, clock, warm, %s}, mtick(ks, %s, %s, rb(c1), rb(c2), U{%s, order, l1, l2, clock, warm, %s}))' % (GA, z, fault, G, FU, z, fault)
    zp = 'Z{+a, +s, m, +pr, +tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, +n5, +n6}'
    zv = 'Z{a, s, %s, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}'
    ind = '                  '
    lines = []; cur = 'inv'
    for i, (g, _) in enumerate(IG):
        lines.append('%s(+%s, +v%d) = %s' % (ind, g, i, cur)); cur = 'v%d' % i
    lines.append(re.sub(r'\br(\d+)\b', r'jr\1', unpack(cur, ICL, ind)))
    t += f'''
# One tick of the short machine keeps the invariant.
def keep({P_(TPV)}, u: U, {TFP}, {LOWS % ('l1_of(u)', 'l2_of(u)')}, +inv: Inv(t, md, 1n+gp1, 1n+gp2, g1, g2, cc, sg, rc, u)) -> Post(t, kd, md, {GA}, cc, sg, rc, u, mtick(ks, {G}, {FU}, rb(c1), rb(c2), u)):
  match u:
    case U{{z, +order, +l1, +l2, +clock, +warm, fault}}:
      match z:
        case {zp}:
          match m:
            case 0n:
              match fault:
                case False{{}}:
{chr(10).join(lines)}
                  keep1(mfill(1n, U32.is_le(M.gap(), lo1), M.ones(c1), 1n, l1, b1, n1, order), {A_(TPV)}, {A_(OLD)},
                    feed1(U32.is_le(M.gap(), lo1), {C}, a, t1, b1, dl1, lo1, n1, order, Nil{{}}, n2, n3, md, gn1, gp1, c1, g1, rc, kd, l1, {{==}}, s1, lf1, kk1, z1, cn, sup1, w1, md1,
                      {lin('rc + kd <= md + md', [('1 + rc <= md', 'rl'), ('kd <= md', 'kdmd')])}),
                    lop_fill(1n, U32.is_le(M.gap(), lo1), M.ones(c1), 1n, l1, b1, n1, order, lo1, lop_of(b1, dl1, lo1, lf1)),
                    t2, dl2, s2, lf2, z2, kk2, w1, w2, d3, o3, z3, ck, rl, wm, {TFA})
                case True{{}}:
                  Empty.absurd({gk(zv % '0n', 'True{}')}, inv)
            case 1n+(+mm):
              Empty.absurd({gk(zv % '1n+mm', 'fault')}, inv)
'''
    return t

def text():
    return defs() + keep()
