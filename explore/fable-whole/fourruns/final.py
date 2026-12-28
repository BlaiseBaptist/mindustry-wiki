# Part 2h of model/FourRuns.bend: the invariant holds for ever, and the claim that KeepUp.bend asks of the 4x2.
import re
from linarith import lin, le
from line import pack, unpack
import loop, tick
from tick import ITPL, ICL, IP, IG, IS, P_, A_, TPV, TFP, TFA

TIM = [('N', 'M.Nominal{}'), ('F', 'M.Float{}')]
def X(t, u='u'): return 'Run{Env{ks, gain_of(%s), full_of(%s), r1, r2}, %s}' % (t, t, u)
def MW(t, n, live): return 'C.made(~B.Live, ~B.step, ~(z => H.labour_in(~%s, z)), %s, %s)' % (t, n, live)
def MS(n, live): return 'C.made(~B.Live, ~B.step, ~B.silicon, %s, %s)' % (n, live)
def MT(t, u='u'): return 'mtick(ks, gain_of(%s), full_of(%s), r1, r2, %s)' % (t, t, u)
HP = '+kd: Nat, +md: Nat, +ks: +List<Which>, +r1: R.Rate, +r2: R.Rate, +cc: Nat, +sg: Nat, +rc: Nat'
HA = 'kd, md, ks, r1, r2, cc, sg, rc'
def INVT(t, u='u', cc='cc', sg='sg', rc='rc'): return 'Inv(%s, md, R.den(r1), R.den(r2), %s, %s, %s, %s)' % (t, cc, sg, rc, u)
def leq(a, b, e): return 'A.le_of_eq(%s, %s, %s)' % (a, b, e)
def sym(T_, a, b, e): return 'Equal.sym(%s, %s, %s, %s)' % (T_, a, b, e)

def opener(name, extra, goal, result):
    """A lemma that opens Inv for any state and returns `result`."""
    ind = '                  '
    lines = []; cur = 'inv'
    for i, (g, _) in enumerate(IG):
        lines.append('%s(+%s, +v%d) = %s' % (ind, g, i, cur)); cur = 'v%d' % i
    lines.append(re.sub(r'\br(\d+)\b', r'jr\1', unpack(cur, ICL, ind)))
    return f'''
def {name}(u: U, {P_(IP)}, +inv: Inv({A_(IP)}, u)) -> {goal}:
  match u:
    case U{{z, +order, +l1, +l2, clock, +warm, fault}}:
      match z:
        case Z{{+a, +s, m, +pr, tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, n5, n6}}:
          match m:
            case 0n:
              match fault:
                case False{{}}:
{chr(10).join(lines)}
                  {result}
                case True{{}}:
                  Empty.absurd({extra}, inv)
            case 1n+(+mm):
              Empty.absurd({extra}, inv)
'''

def text():
    G1 = loop.G1()
    t = f'''
# ---- For ever ----

def o3_sz(b: Pos, +d3: Nat, +lo: U32, +cc: Nat, +o3: Out3(b, d3, lo, cc, 0n, 0n)) -> Le(sz(b), 1n):
  match b:
    case P0{{}}:
      {{==}}
    case P1{{p}}:
      {{==}}
    case P2{{+p, +q}}:
      Empty.absurd(Le(2n, 1n), o3)
    case P3{{+p, +q, +r}}:
      Empty.absurd(Le(3n, 1n), o3)
'''
    t += opener('inv_rl', 'Le(1n+rc, md)', 'Le(1n+rc, md)', 'rl')
    t += opener('inv_sz', 'Le(sz(b3), 1n)', 'Le(usz(u), 1n)', 'o3_sz(b3, d3, lo3, cc, o3)')
    # the start
    def kst(P, u):
        return lin('%d*mu + 0 <= %d*mz + mup' % (P, P), [('%d*mu <= mup' % P, leq('Nat.mul(%dn, Nat.mul(md, %s))' % (P, u), 'Nat.mul(Nat.mul(md, %s), %dn)' % (u, P), 'A.mul_comm(%dn, Nat.mul(md, %s))' % (P, u)))],
                   dict(mu='Nat.mul(md, %s)' % u, mz='Nat.mul(md, 0n)', mup='Nat.mul(Nat.mul(md, %s), %dn)' % (u, P)))
    start = [lin('109 + 40 <= 39 + 70 + 40*(0 + 0 + 1)', []), G1, '{==}', kst(40, 'u1'), lin('109 + 20 <= 39 + 70 + 20*(0 + 0 + 1)', []), G1, '{==}', kst(20, 'u2'),
             G1, '{==}', 'clk0(t)', 'md1', '{==}', 'cn_start()']
    t += f'''
def cn_start() -> Cn([0n, 1n, 2n, 3n, 5n, 6n, 7n], Nil{{}}, 0n, 0n, 0n):
  {pack(['{==}'] * 10)}

# The start: 39 steps of the first craft left, an allowance of 70, feeds a full interval away.
def inv0(t: M.Timing, +md: Nat, +u1: Nat, +u2: Nat, +md1: Le(1n, md)) -> Inv(t, md, u1, u2, 39n, 70n, 0n, u0()):
  (40n, (20n, (D0{{}}, (D0{{}}, (0n, {pack(start)})))))

def ldial_emb(x: Run) -> {{L.dial(emb(x)) == mdial(x) : T.Dial}}:
  match x:
    case Run{{Env{{ks, g, fu, r1, r2}}, U{{Z{{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}}, order, l1, l2, clock, warm, fault}}}}:
      {{==}}

# What a tick delivers.
def dv(k: Tk) -> Nat:
  match k:
    case Tk{{+u, sold, coal, sand}}:
      M.deliver(fault_of(u), sold)

def sil_tk(k: Tk) -> {{M.silicon_in(B.report_of(after_of(k))) == dv(k) : Nat}}:
  match k:
    case Tk{{u, sold, coal, sand}}:
      {{==}}

def sil_eq(+ks: +List<Which>, +g: U32, +fu: U32, +r1: R.Rate, +r2: R.Rate, +u: U) -> {{B.silicon(emb(Run{{Env{{ks, g, fu, r1, r2}}, u}})) == dv(mtick(ks, g, fu, r1, r2, u)) : Nat}}:
  %Equal.sym(B.After, B.tick(B.Plant{{parts(g, fu, ways(ks)), feeds2(r1, r2)}}, state(u)), after_of(mtick(ks, g, fu, r1, r2, u)), tick_eq(u, ks, g, fu, r1, r2)) :
    {{M.silicon_in(B.report_of(_)) == dv(mtick(ks, g, fu, r1, r2, u)) : Nat}}
  sil_tk(mtick(ks, g, fu, r1, r2, u))
'''
    for n, T in TIM:
        x = X(T); mt = MT(T)
        t += f'''
def lab_eq_{n}(+x: Run) -> {{H.labour_in(~{T}, emb(x)) == T.between({T}, mdial(x), mdial(mstep(x))) : Nat}}:
  %Equal.sym(B.Live, B.step(emb(x)), emb(mstep(x)), step_eq(x)) : {{T.between({T}, L.dial(emb(x)), L.dial(_)) == T.between({T}, mdial(x), mdial(mstep(x))) : Nat}}
  %Equal.sym(T.Dial, L.dial(emb(mstep(x))), mdial(mstep(x)), ldial_emb(mstep(x))) : {{T.between({T}, L.dial(emb(x)), _) == T.between({T}, mdial(x), mdial(mstep(x))) : Nat}}
  %Equal.sym(T.Dial, L.dial(emb(x)), mdial(x), ldial_emb(x)) : {{T.between({T}, _, mdial(mstep(x))) == T.between({T}, mdial(x), mdial(mstep(x))) : Nat}}
  {{==}}

# The work of 1 + p ticks: this tick's and the rest's.
def wm_{n}(+ks: +List<Which>, +r1: R.Rate, +r2: R.Rate, +p: Nat, +u: U, k: Tk) -> Nat:
  match k:
    case Tk{{+v, sold, coal, sand}}:
      Nat.add(mw({T}, ks, r1, r2, u, v), {MW(T, 'p', 'emb(%s)' % X(T, 'v'))})

def wm_eta_{n}(+ks: +List<Which>, +r1: R.Rate, +r2: R.Rate, +p: Nat, +u: U, k: Tk) ->
    {{Nat.add(mw({T}, ks, r1, r2, u, u_of(k)), {MW(T, 'p', 'emb(%s)' % X(T, 'u_of(k)'))}) == wm_{n}(ks, r1, r2, p, u, k) : Nat}}:
  match k:
    case Tk{{v, sold, coal, sand}}:
      {{==}}

def madew_{n}(+ks: +List<Which>, +r1: R.Rate, +r2: R.Rate, +p: Nat, +u: U) -> {{{MW(T, '1n+p', 'emb(%s)' % x)} == wm_{n}(ks, r1, r2, p, u, {mt}) : Nat}}:
  %Equal.sym(Nat, H.labour_in(~{T}, emb({x})), T.between({T}, mdial({x}), mdial(mstep({x}))), lab_eq_{n}({x})) :
    {{Nat.add(_, {MW(T, 'p', 'B.step(emb(%s))' % x)}) == wm_{n}(ks, r1, r2, p, u, {mt}) : Nat}}
  %Equal.sym(B.Live, B.step(emb({x})), emb(mstep({x})), step_eq({x})) :
    {{Nat.add(T.between({T}, mdial({x}), mdial(mstep({x}))), {MW(T, 'p', '_')}) == wm_{n}(ks, r1, r2, p, u, {mt}) : Nat}}
  wm_eta_{n}(ks, r1, r2, p, u, {mt})
'''
        AT = dict(kp1='Nat.mul(kd, 1n+p)', kp='Nat.mul(kd, p)', k0='Nat.mul(kd, 0n)', m0='Nat.mul(md, 0n)', msg='Nat.mul(md, sg)', msg2='Nat.mul(md, sg2)',
                  w='mw(%s, ks, r1, r2, u, v)' % T, M=MW(T, 'p', 'emb(%s)' % X(T, 'v')))
        AT['mwm'] = 'Nat.mul(md, Nat.add(%s, %s))' % (AT['w'], AT['M']); AT['mw_'] = 'Nat.mul(md, %s)' % AT['w']; AT['mM'] = 'Nat.mul(md, %s)' % AT['M']
        goal = lambda nn, hole=None: 'Le(Nat.add(Nat.mul(kd, %s), rc), Nat.add(Nat.add(Nat.mul(md, %s), Nat.mul(md, sg)), md))' % (nn, hole or MW(T, nn, 'emb(%s)' % x))
        ih = f"beh_{n}(p, {MT(T, 'v')}, v, kd, md, ks, r1, r2, cc2, sg2, rc2, {TFA}, {{==}}, inv2, keep({T}, kd, md, ks, r1, r2, cc2, sg2, rc2, v, {TFA}, inv2))"
        t += f'''
# The smelter falls behind the demand by no more than the allowance: kd n <= md work(n) + md sg + md.
def beh_{n}(n: Nat, k: Tk, +u: U, {HP}, {TFP}, +e: {{k == {mt} : Tk}}, +inv: {INVT(T)}, +post: Post({T}, {HA}, u, k)) -> {goal('n')}:
  match n:
    case 0n:
      {lin('k0 + rc <= m0 + msg + md', [('k0 <= 0', leq('Nat.mul(kd, 0n)', '0n', 'A.mul_zero(kd)')), ('1 + rc <= md', 'inv_rl(u, %s, md, R.den(r1), R.den(r2), cc, sg, rc, inv)' % T)], AT)}
    case 1n+(+p):
      match k:
        case Tk{{+v, +sold, coal, sand}}:
          (+cc2, +w0) = post
          (+sg2, +w1) = w0
          (+rc2, +w2) = w1
          (+inv2, +w3) = w2
          (+acc, +slt) = w3
          %Equal.sym(Nat, {MW(T, '1n+p', 'emb(%s)' % x)}, wm_{n}(ks, r1, r2, p, u, {mt}), madew_{n}(ks, r1, r2, p, u)) : {goal('1n+p', '_')}
          %e : {goal('1n+p', 'wm_%s(ks, r1, r2, p, u, _)' % n)}
          {lin('kp1 + rc <= mwm + msg + md', [('kp1 <= kd + kp', leq(AT['kp1'], 'Nat.add(kd, Nat.mul(kd, p))', 'A.mul_succ(kd, p)')),
                ('mw_ + mM <= mwm', leq('Nat.add(%s, %s)' % (AT['mw_'], AT['mM']), AT['mwm'], sym('Nat', AT['mwm'], 'Nat.add(%s, %s)' % (AT['mw_'], AT['mM']), 'A.mul_add(md, %s, %s)' % (AT['w'], AT['M'])))),
                ('kd + rc + msg2 <= mw_ + msg + rc2', 'acc'), ('kp + rc2 <= mM + msg2 + md', ih)], AT)}
'''
    # Nominal: work becomes silicon
    T = 'M.Nominal{}'; x = X(T); mt = MT(T)
    def sg_(nn, a=None, b=None):
        return 'Le(Nat.add(%s, Nat.mul(40n, usz(u))), Nat.add(Nat.add(Nat.mul(40n, %s), 40n), cc))' % (a or MW(T, nn, 'emb(%s)' % x), b or MS(nn, 'emb(%s)' % x))
    AT = dict(w='mw(%s, ks, r1, r2, u, v)' % T, MW=MW(T, 'p', 'emb(%s)' % X(T, 'v')), MS=MS('p', 'emb(%s)' % X(T, 'v')), zu='usz(u)', zv='usz(v)', dv='M.deliver(fault_of(v), sold)')
    ih = f"sel(p, {MT(T, 'v')}, v, kd, md, ks, r1, r2, cc2, sg2, rc2, {TFA}, {{==}}, inv2, keep({T}, kd, md, ks, r1, r2, cc2, sg2, rc2, v, {TFA}, inv2))"
    t += f'''
# The silicon of 1 + p ticks.
def sm(+ks: +List<Which>, +r1: R.Rate, +r2: R.Rate, +p: Nat, k: Tk) -> Nat:
  match k:
    case Tk{{+v, +sold, coal, sand}}:
      Nat.add(M.deliver(fault_of(v), sold), {MS('p', 'emb(%s)' % X(T, 'v'))})

def sm_eta(+ks: +List<Which>, +r1: R.Rate, +r2: R.Rate, +p: Nat, k: Tk) -> {{Nat.add(dv(k), {MS('p', 'emb(%s)' % X(T, 'u_of(k)'))}) == sm(ks, r1, r2, p, k) : Nat}}:
  match k:
    case Tk{{v, sold, coal, sand}}:
      {{==}}

def mades(+ks: +List<Which>, +r1: R.Rate, +r2: R.Rate, +p: Nat, +u: U) -> {{{MS('1n+p', 'emb(%s)' % x)} == sm(ks, r1, r2, p, {mt}) : Nat}}:
  %Equal.sym(Nat, B.silicon(emb({x})), dv({mt}), sil_eq(ks, gain_of({T}), full_of({T}), r1, r2, u)) :
    {{Nat.add(_, {MS('p', 'B.step(emb(%s))' % x)}) == sm(ks, r1, r2, p, {mt}) : Nat}}
  %Equal.sym(B.Live, B.step(emb({x})), emb(mstep({x})), step_eq({x})) :
    {{Nat.add(dv({mt}), {MS('p', '_')}) == sm(ks, r1, r2, p, {mt}) : Nat}}
  sm_eta(ks, r1, r2, p, {mt})

# Under Nominal every 40 steps of work become a silicon, but for the craft in progress and the item on the outlet.
def sel(n: Nat, k: Tk, +u: U, {HP}, {TFP}, +e: {{k == {mt} : Tk}}, +inv: {INVT(T)}, +post: Post({T}, {HA}, u, k)) -> {sg_('n')}:
  match n:
    case 0n:
      {lin('0 + 40*zu <= 0 + 40 + cc', [('zu <= 1', 'inv_sz(u, %s, md, R.den(r1), R.den(r2), cc, sg, rc, inv)' % T)], AT)}
    case 1n+(+p):
      match k:
        case Tk{{+v, +sold, coal, sand}}:
          (+cc2, +w0) = post
          (+sg2, +w1) = w0
          (+rc2, +w2) = w1
          (+inv2, +w3) = w2
          (+acc, +slt) = w3
          %Equal.sym(Nat, {MW(T, '1n+p', 'emb(%s)' % x)}, wm_N(ks, r1, r2, p, u, {mt}), madew_N(ks, r1, r2, p, u)) : {sg_('1n+p', '_')}
          %e : {sg_('1n+p', 'wm_N(ks, r1, r2, p, u, _)')}
          %Equal.sym(Nat, {MS('1n+p', 'emb(%s)' % x)}, sm(ks, r1, r2, p, {mt}), mades(ks, r1, r2, p, u)) : {sg_('1n+p', 'Nat.add(%s, %s)' % (AT['w'], AT['MW']), '_')}
          %e : {sg_('1n+p', 'Nat.add(%s, %s)' % (AT['w'], AT['MW']), 'sm(ks, r1, r2, p, _)')}
          {lin('w + MW + 40*zu <= 40*(dv + MS) + 40 + cc', [('w + 40*zu + cc2 <= 40*dv + 40*zv + cc', 'slt'), ('MW + 40*zv <= 40*MS + 40 + cc2', ih)], AT)}
'''
    # from the start of the print
    R1 = 'R.per_tick(R.Rate{cn, cd})'; R2 = 'R.per_tick(R.Rate{sn, sd})'
    SP = (f'+kd: Nat, +md: Nat, +cn: Nat, +cd: Nat, +sn: Nat, +sd: Nat, +l: B.Luck, +sup1: Le(Nat.mul(kd, R.den({R1})), Nat.mul(40n, Nat.mul(md, R.num({R1})))), '
          f'+sup2: Le(Nat.mul(kd, R.den({R2})), Nat.mul(20n, Nat.mul(md, R.num({R2})))), +md1: Le(1n, md), +kdmd: Le(kd, md)')
    SA = 'kd, md, cn, cd, sn, sd, l, sup1, sup2, md1, kdmd'
    def JOB(T): return 'B.init(B.Job{p4x2(cn, cd, sn, sd), %s, l})' % T
    def R0(T): return 'emb(run0(%s, l, cn, cd, sn, sd))' % T
    def call(f, T):
        hy = 'order_has3(l), sup1, sup2, md1, kdmd'
        i0 = 'inv0(%s, md, R.den(%s), R.den(%s), md1)' % (T, R1, R2)
        return (f"{f}(t, mtick(order_of(l), gain_of({T}), full_of({T}), {R1}, {R2}, u0()), u0(), kd, md, order_of(l), {R1}, {R2}, 39n, 70n, 0n, {hy}, {{==}}, {i0}, "
                f"keep({T}, kd, md, order_of(l), {R1}, {R2}, 39n, 70n, 0n, u0(), {hy}, {i0}))")
    for n, T in TIM:
        bg = lambda hole: 'Le(Nat.mul(kd, t), Nat.add(Nat.mul(md, %s), Nat.add(Nat.mul(md, 70n), md)))' % MW(T, 't', hole)
        t += f'''
def beh_at_{n}(+t: Nat, {SP}) -> {bg(JOB(T))}:
  %Equal.sym(B.Live, {JOB(T)}, {R0(T)}, init_eq({T}, l, cn, cd, sn, sd)) : {bg('_')}
  {lin('kt <= mm + (m70 + md)', [('kt + 0 <= mm + m70 + md', call('beh_' + n, T))], dict(kt='Nat.mul(kd, t)', mm='Nat.mul(md, %s)' % MW(T, 't', R0(T)), m70='Nat.mul(md, 70n)'))}
'''
    T = 'M.Nominal{}'
    sg2 = lambda a, b: 'Le(%s, Nat.add(Nat.mul(40n, %s), 79n))' % (MW(T, 't', a), MS('t', b))
    t += f'''
def sel_at(+t: Nat, {SP}) -> {sg2(JOB(T), JOB(T))}:
  %Equal.sym(B.Live, {JOB(T)}, {R0(T)}, init_eq({T}, l, cn, cd, sn, sd)) : {sg2('_', JOB(T))}
  %Equal.sym(B.Live, {JOB(T)}, {R0(T)}, init_eq({T}, l, cn, cd, sn, sd)) : {sg2(R0(T), '_')}
  {lin('MW <= 40*MS + 79', [('MW + 0 <= 40*MS + 40 + 39', call('sel', T))], dict(MW=MW(T, 't', R0(T)), MS=MS('t', R0(T))))}
'''
    # the rates
    KD = 'Nat.mul(2n, a)'; MD = 'Nat.mul(3n, 1n+p)'
    def sup(nm, P, half, hyp, cn, cd):
        e = '1n+%s' % cd
        at = dict(L='Nat.mul(%s, Nat.mul(60n, %s))' % (KD, e), W='Nat.mul(%s, %s)' % (KD, e), X='Nat.mul(a, %s)' % e, Y='Nat.mul(%s, 1n+p)' % cn, FC='Nat.mul(1n+p, %s)' % cn,
                  M='Nat.mul(%s, %s)' % (MD, cn))
        hy = [('L <= 60*W', leq(at['L'], 'Nat.mul(60n, %s)' % at['W'], 'R.mul_left(%s, 60n, %s)' % (KD, e)))]
        if half:
            hy += [('60*W <= 60*(2*X)', 'A.mul_le_mul_l(60n, %s, Nat.mul(2n, %s), %s)' % (at['W'], at['X'], leq(at['W'], 'Nat.mul(2n, %s)' % at['X'], 'A.mul_assoc(2n, a, %s)' % e))),
                   ('120*X <= 120*Y', 'A.mul_le_mul_l(120n, %s, %s, h)' % (at['X'], at['Y'])), ('120*Y <= 120*FC', 'A.mul_le_mul_l(120n, %s, %s, %s)' % (at['Y'], at['FC'], leq(at['Y'], at['FC'], 'A.mul_comm(%s, 1n+p)' % cn)))]
        else:
            hy += [('60*W <= 60*Y', 'A.mul_le_mul_l(60n, %s, %s, h)' % (at['W'], at['Y'])), ('60*Y <= 60*FC', 'A.mul_le_mul_l(60n, %s, %s, %s)' % (at['Y'], at['FC'], leq(at['Y'], at['FC'], 'A.mul_comm(%s, 1n+p)' % cn)))]
        hy += [('%d*(3*FC) <= %d*M' % (P, P), 'A.mul_le_mul_l(%dn, Nat.mul(3n, %s), %s, %s)' % (P, at['FC'], at['M'], leq('Nat.mul(3n, %s)' % at['FC'], at['M'], sym('Nat', at['M'], 'Nat.mul(3n, %s)' % at['FC'], 'A.mul_assoc(3n, 1n+p, %s)' % cn))))]
        rt = 'R.per_tick(R.Rate{%s, %s})' % (cn, cd)
        return f'''
def {nm}(+a: Nat, +p: Nat, +{cn}: Nat, +{cd}: Nat, +h: {hyp}) -> Le(Nat.mul({KD}, R.den({rt})), Nat.mul({P}n, Nat.mul({MD}, R.num({rt})))):
  {lin('L <= %d*M' % P, hy, at)}
'''
    t += '\n# ---- The claim for the 4x2 ----\n'
    t += sup('sup_coal', 40, True, 'R.Le(R.Rate{a, p}, R.Rate{cn, cd})', 'cn', 'cd')
    t += sup('sup_sand', 20, False, 'R.Le(R.scale(2n, R.Rate{a, p}), R.Rate{sn, sd})', 'sn', 'sd')
    PR = 'Tb.chosen(1n)'
    def BG(T): return 'KU.begin(%s, c, s, %s, l)' % (PR, T)
    sa = f"{KD}, {MD}, cn, cd, sn, sd, l, sup_coal(a, p, cn, cd, hc), sup_sand(a, p, sn, sd, hs), {lin('1 <= 3*(1 + p)', [])}, rate_fits(a, p, le)"
    t += f'''
def rate_fits(+a: Nat, +p: Nat, le: R.Le(R.Rate{{a, p}}, Tb.most(1n))) -> Le({KD}, {MD}):
  A.le_trans({KD}, Nat.mul(a, 2n), {MD}, {leq(KD, 'Nat.mul(a, 2n)', 'A.mul_comm(2n, a)')}, le)

def steady4(r: R.Rate, c: R.Rate, s: R.Rate, +l: B.Luck, +le: R.Le(r, Tb.most(1n)), +h: KU.Enough(Tb.base_of({PR}), r, c, s)) -> H.Steady({BG('M.Nominal{}')}, {BG('M.Float{}')}, r):
  match r c s:
    case R.Rate{{+a, +p}} R.Rate{{+cn, +cd}} R.Rate{{+sn, +sd}}:
      (+h1, +h2) = h
      (+hc, +hs) = h1
      ((Nat.add(Nat.mul({MD}, 70n), {MD}), +t => beh_at_N(t, {sa})),
        ((79n, +t => sel_at(t, {sa})),
          (Nat.add(Nat.mul({MD}, 70n), {MD}), +t => beh_at_F(t, {sa}))))

# At any rate up to 1.5 silicon a second, with at least the coal and sand that rate uses, for every luck:
# the 4x2 falls behind by a bounded amount under both timings, and under Nominal its work becomes silicon.
def four_keeps() -> KU.KeepUp({PR}, Tb.most(1n)):
  +r => +some => +le => +c => +s => +h => +l => steady4(r, c, s, l, le, h)

# The table's first row runs and keeps running, for every request that wants something and fits.
def four_runs(+q: R.Request, +want: Y.Wants(q), fit: Supply.Fits(q)) -> Tb.Runs(1n, q):
  KU.row_run(1n, four_keeps(), four_keeps(), q, {{==}}, want, fit)

def yes2(x: Bool, y: Bool, a: M.Yes(x), b: M.Yes(y)) -> (M.Yes(x) & M.Yes(y)) & (M.Yes(x) & M.Yes(y)):
  match x y:
    case True{{}} True{{}}:
      (({{==}}, {{==}}), ({{==}}, {{==}}))
    case True{{}} False{{}}:
      Empty.absurd((M.Yes(True{{}}) & M.Yes(False{{}})) & (M.Yes(True{{}}) & M.Yes(False{{}})), A.false_true(b))
    case False{{}} True{{}}:
      Empty.absurd((M.Yes(False{{}}) & M.Yes(True{{}})) & (M.Yes(False{{}}) & M.Yes(True{{}})), A.false_true(a))
    case False{{}} False{{}}:
      Empty.absurd((M.Yes(False{{}}) & M.Yes(False{{}})) & (M.Yes(False{{}}) & M.Yes(False{{}})), A.false_true(a))

# The proof that the request fits is used twice.
def fits2(q: R.Request, fit: Supply.Fits(q)) -> Supply.Fits(q) & Supply.Fits(q):
  match q:
    case R.Request{{+w, +c, +s}}:
      (a, b) = fit
      yes2(R.is_le(w, c), R.is_le(R.scale(2n, w), s), a, b)

def four_works2(+q: R.Request, +want: Y.Wants(q), ff: Supply.Fits(q) & Supply.Fits(q)) -> L.works(q, Tb.design(1n, q, Tb.copies(1n, q)), Tb.copies(1n, q)):
  (f1, f2) = ff
  (Tb.legal(1n, q, Tb.copies(1n, q), {{==}}, want, f1, Tb.copies_enough(1n, q, {{==}}, want)), four_runs(q, want, f2))

# Law.works for the table's 4x2 and its number of copies: legal (from Table.legal), runs and keeps.
def four_works(+q: R.Request, +want: Y.Wants(q), fit: Supply.Fits(q)) -> L.works(q, Tb.design(1n, q, Tb.copies(1n, q)), Tb.copies(1n, q)):
  four_works2(q, want, fits2(q, fit))

def four_served2(-Works: F.Rule(), mild: Tb.Milder(Works), +q: R.Request, +want: Y.Wants(q), ff: Supply.Fits(q) & Supply.Fits(q)) -> F.Served(Works, q, F.row(1n, Tb.area_at(1n))):
  (f1, f2) = ff
  Tb.served(Works, mild, 1n, q, {{==}}, want, f1, four_runs(q, want, f2))

# What Final.bend asks of the table's first row, for any rule no stricter than Law.works with separate port tiles.
def four_served(-Works: F.Rule(), mild: Tb.Milder(Works), +q: R.Request, +want: Y.Wants(q), fit: Supply.Fits(q)) -> F.Served(Works, q, F.row(1n, Tb.area_at(1n))):
  four_served2(Works, mild, q, want, fits2(q, fit))
'''
    return t
