# For model/KilnTick.bend, after loop.py of FourRuns.bend: what holds between two visits of the update loop, and that every visit keeps it.
import re
from linarith import lin, le, nat
from const import K
from line import pack, both, unpack, F1, F2, F3
import lists

CONST = [('t', 'M.Timing'), ('dem', 'Bool'), ('sg0', 'Nat'), ('cc0', 'Nat'), ('ta1', 'Nat'), ('ta2', 'Nat'), ('sz0', 'Nat')]
FLAG = [('vs', 'Nat'), ('v1', 'Nat'), ('v2', 'Nat'), ('v3', 'Nat')]
GHOST = [('cc', 'Nat'), ('sg', 'Nat'), ('t1', 'Nat'), ('t2', 'Nat'), ('dl1', 'Dl'), ('dl2', 'Dl'), ('d3', 'Nat')]
STATE = [('a', 'Nat'), ('s', 'Nat'), ('pr', 'U32'), ('b1', 'Pos'), ('lo1', 'U32'), ('n1', 'Nat'), ('b2', 'Pos'), ('lo2', 'U32'), ('n2', 'Nat'),
         ('b3', 'Pos'), ('lo3', 'U32'), ('n3', 'Nat'), ('done', '+List<Nat>'), ('todo', '+List<Nat>'), ('sold', 'Nat')]
FUEL = [('f', 'Nat')]
TY = dict(CONST + FLAG + GHOST + STATE + FUEL)
TY.update(tn='Nat', n5='Nat', n6='Nat', rs='+List<Nat>', ks='+List<Which>', open='Bool', fire='Bool', c0='Nat', sq='Nat')

TPL = dict(
    s1='Sch30(Nat.add(cc, sg), a, vs, v1, t1, b1, dl1)', l1='Lo(v1, b1, dl1, lo1)', z1='Nz(b1, n1)',
    s2='Sch30(Nat.add(cc, sg), s, vs, v2, t2, b2, dl2)', l2='Lo(v2, b2, dl2, lo2)', z2='Nz(b2, n2)',
    o3='Out3(b3, d3, lo3, cc, vs, v3)', z3='Nz(b3, n3)', ck='Clk(t, cc, pr)',
    sr='SR(vs, dem, sg0, cc0, ta1, ta2, sz0, sold, sz(b3), sg, cc, t1, t2)',
    mu='Le(Nat.add(cf(~any, todo), cf(~at0, todo)), f)', cn='Cn(todo, done, n1, n2, n3)')
CL = [c for c in TPL if c != 'mu']

def sub(text, env):
    return re.sub(r'(?<![.~\w])[a-z][a-z0-9]*\b(?![({.])', lambda g: env.get(g.group(0), g.group(0)), text)

def ty(name, **env):
    return sub(TPL[name], env)

def flags(done):
    return dict(vs='cf(~at0, %s)' % done, v1='cf(~at1, %s)' % done, v2='cf(~at2, %s)' % done, v3='cf(~at3, %s)' % done)

AC = '30*sz0 <= 30*sold + 30*n'

def names(group):
    return [n for n, _ in group]

def params(ns):
    return ', '.join('+%s: %s' % (n, TY[n]) for n in ns)

def args(ns, **env):
    return ', '.join(env.get(n, n) for n in ns)

JNV = names(CONST) + names(FLAG) + names(GHOST) + names(STATE)
JGV = names(CONST) + names(FLAG) + names(STATE)
CV = names(CONST) + ['f']

def jn(**env): return 'JN(%s)' % args(JNV, **env)
def jg(**env): return 'JG(%s)' % args(JGV, **env)
def js(st, **env): return 'JS(%s, %s)' % (args(CV, **env), st)

def cnlist(todo, done, n1='n1', n2='n2', n3='n3'):
    fs = ['~at0', '~at1', '~at2', '~at3', '~big', '~any']
    return ['cf(%s, %s)' % (g, todo) for g in fs] + ['cf(%s, %s)' % (g, done) for g in fs] + ['zz(%s)' % n for n in (n1, n2, n3)]

def cnargs(todo, done, n1='n1', n2='n2', n3='n3'):
    return ', '.join(cnlist(todo, done, n1, n2, n3))

def cn_fact(name, pre, goal):
    at = {v: v for v in lists.NUMS}
    hyps = [(lists.sub(c, pre), 'c%d' % i) for i, c in enumerate(lists.CLAUSES)]
    return f'''
def {name}({', '.join('+%s: Nat' % v for v in lists.NUMS)}, +cn: CnN({', '.join(nat(pre.get(v, v), at) for v in lists.NUMS)})) -> {le(goal, None, at)}:
{lists.unpack('cn', ['c%d' % i for i in range(len(lists.CLAUSES))], '  ')}
  {lin(goal, hyps, at)}
'''

BP = ['P0{}', 'P1{+p}', 'P2{+p, +q}', 'P3{+p, +q, +r}']
BV = ['P0{}', 'P1{p}', 'P2{p, q}', 'P3{p, q, r}']
DP = ['D0{}', 'D1{+d}', 'D2{+d, +e}', 'D3{+d, +e, +f}']
FS = [None, F1, F2, F3]

def defs():
    t = f'''
# ---- Between two visits of the update loop ----

# Items on a belt.
def sz(b: Pos) -> Nat:
  match b:
    case P0{{}}:
      0n
    case P1{{p}}:
      1n
    case P2{{p, q}}:
      2n
    case P3{{p, q, r}}:
      3n

# The entrance of an empty belt is open.
def LoP(b: Pos, +lo: U32) -> Data:
  match b:
    case P0{{}}:
      T.Below(M.gap(), lo)
    case P1{{p}}:
      Unit
    case P2{{p, q}}:
      Unit
    case P3{{p, q, r}}:
      Unit

# What the entrance knows: all of it once the belt was visited in this tick.
def Lo(vb: Nat, +b: Pos, +dl: Dl, +lo: U32) -> Data:
  match vb:
    case 0n:
      LoP(b, lo)
    case 1n+k:
      LoF(b, dl, lo)

# The outlet belt: empty with an open entrance, or one item that leaves before the craft ends. Between the kiln's
# visit and the belt's own there can be two, the first of them about to leave.
def Out3(b: Pos, +d3: Nat, +lo: U32, +cc: Nat, +vs: Nat, +vb: Nat) -> Data:
  match b:
    case P0{{}}:
      M.Both(T.Below(M.gap(), lo), T.Below(lo, M.one()))
    case P1{{+p}}:
      M.Both(T.Below(p, M.one()), M.Both(pos(d3, p), M.Both(Le(1n, d3), M.Both({le('d3 + vb <= cc + vs')}, M.Both(T.Below(lo, M.one()), pos(d3, lo))))))
    case P2{{+p, +q}}:
      M.Both(T.Below(p, M.one()), M.Both(pos(1n, p), M.Both({{q == 0 : U32}}, M.Both(Le(1n, vs), M.Both(Le(vb, 0n), Le(29n, cc))))))
    case P3{{p, q, r}}:
      Empty

# The demand of this tick taken off a count, and the count of a worked tick.
def dn(dem: Bool, +x: Nat) -> Nat:
  match dem:
    case True{{}}:
      A.pred(x)
    case False{{}}:
      x

def up(dem: Bool, +x: Nat) -> Nat:
  match dem:
    case True{{}}:
      x
    case False{{}}:
      1n+x

def dn_up(dem: Bool, +x: Nat) -> Le(x, Nat.add(dn(dem, x), M.ones(dem))):
  match dem:
    case True{{}}:
      {lin('x <= dp + 1', [('x <= 1 + dp', 'le_succ_pred(x)')], dict(dp='A.pred(x)'))}
    case False{{}}:
      {lin('x <= x + 0', [])}

def dn_dn(dem: Bool, +x: Nat, +h: Le(1n, x)) -> Le(Nat.add(dn(dem, x), M.ones(dem)), x):
  match dem:
    case True{{}}:
      {lin('dp + 1 <= x', [('1 + dp <= x', 'pred_step(x, h)')], dict(dp='A.pred(x)'))}
    case False{{}}:
      {lin('x + 0 <= x', [])}

def up_le(dem: Bool, +x: Nat) -> Le(Nat.add(up(dem, x), M.ones(dem)), Nat.add(x, 1n)):
  match dem:
    case True{{}}:
      {lin('x + 1 <= x + 1', [])}
    case False{{}}:
      {lin('1 + x + 0 <= x + 1', [])}

def up_ge(dem: Bool, +x: Nat) -> Le(Nat.add(x, 1n), Nat.add(up(dem, x), M.ones(dem))):
  match dem:
    case True{{}}:
      {lin('x + 1 <= x + 1', [])}
    case False{{}}:
      {lin('x + 1 <= 1 + x + 0', [])}

# Before the kiln's visit nothing of it has changed in this tick; after it, the tick is accounted for: a tick's demand
# is paid by the craft clock, by the allowance sigma or by an item that left, and the feeds' clocks fall only with demand.
def SR(vs: Nat, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +sold: Nat, +n: Nat, +sg: Nat, +cc: Nat, +t1: Nat, +t2: Nat) -> Data:
  match vs:
    case 0n:
      {both(['Le(sg, sg0)', 'Le(sg0, sg)', 'Le(cc, cc0)', 'Le(ta1, t1)', 'Le(ta2, t2)', le(AC)])}
    case 1n+k:
      {both([le('od + sg + 30*sz0 + cc <= 30*sold + 30*n + sg0 + cc0', None, dict(od='M.ones(dem)')),
             le('ta1 <= t1 + od', None, dict(od='M.ones(dem)')), le('ta2 <= t2 + od', None, dict(od='M.ones(dem)'))])}

# A cold kiln (before the power is on) still has allowance.
def Cold(rd: Bool, +sg: Nat) -> Data:
  match rd:
    case True{{}}:
      Unit
    case False{{}}:
      Le(1n, sg)

def cold_up(rd: Bool, +sg0: Nat, +sg: Nat, +h: Le(sg0, sg), +c: Cold(rd, sg0)) -> Cold(rd, sg):
  match rd:
    case True{{}}:
      Unit{{}}
    case False{{}}:
      A.le_trans(1n, sg0, sg, c, h)

def JN({params(JNV)}) -> Data:
  {both([ty(c) for c in CL])}

def JG({params(JGV)}) -> Data:
  {''.join('Sigma<&2, &2, %s, %s => ' % (T_, n) for n, T_ in GHOST)}{jn()}{'>' * len(GHOST)}

# The invariant of the update loop, on the cells and the lists.
def JZ({params(names(CONST))}, lost: Bool, z: Z, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat) -> Data:
  match lost:
    case True{{}}:
      Empty
    case False{{}}:
      match z:
        case Z{{+a, +s, m, +pr, tn, +b1, +lo1, +n1, +b2, +lo2, +n2, +b3, +lo3, +n3, n5, n6}}:
          match m:
            case 0n:
              {jg(**flags('done'))}
            case 1n+k:
              Empty

# With f, a bound on the visits that are left.
def JS({params(CV)}, st: St) -> Data:
  match st:
    case St{{+z, +done, +todo, +sold, +lost}}:
      M.Both({ty('mu')}, JZ({args(names(CONST))}, lost, z, done, todo, sold))
'''
    t += cn_fact('cn_h0', {'t0': '1 + t0', 'tl': '1 + tl'}, 'd0 <= 0')
    t += cn_fact('cn_v3', {}, 'd3 <= 1')
    for k in '123':
        t += cn_fact('cn_h' + k, {'t' + k: '1 + t' + k, 'tl': '1 + tl'}, 'd%s <= 0' % k)
        t += cn_fact('cn_z' + k, {'t' + k: '1 + t' + k, 'tl': '1 + tl'}, 'z%s <= 0' % k)
    return t

def smelt_line(P):
    S = str(P)
    AT = dict(cn='c2', xn='x2', tn='tu2')
    def L(goal, hyps): return lin(goal.replace('P*', S + '*'), [(h.replace('P*', S + '*'), p) for h, p in hyps], AT)
    H1 = 'c + P*x <= cn + P*xn + 1'; H2 = 'c + P*x + tn <= cn + P*xn + tu'
    def I(j, d): return L('%s + 60 + vb <= cn + P*(xn + %d) + 1' % (d, j), [('%s + 60 + vb <= c + P*(x + %d) + 0' % (d, j), 'i%d' % j), (H1, 'h1')])
    def Fq(n): return L('89 + tn <= cn + P*(xn + %d + 1)' % n, [('89 + tu <= c + P*(x + %d + 1)' % n, 'ff'), (H2, 'h2')])
    sig = f'+c: Nat, +x: Nat, +vb: Nat, +tu: Nat, +c2: Nat, +x2: Nat, +tu2: Nat, +h1: {le(H1.replace("P*", S + "*"), None, AT)}, +h2: {le(H2.replace("P*", S + "*"), None, AT)}'
    t = f'''
# The kiln's visit on a line: c + {S} x falls by at most one, and the feed's clock with it.
def smelt{S}(b: Pos, dl: Dl, {sig}, +sch: Sch{S}(c, x, 0n, vb, tu, b, dl)) -> Sch{S}(c2, x2, 1n, vb, tu2, b, dl):
  match b dl:
    case P0{{}} D0{{}}:
      {L('89 + tn <= cn + P*(xn + 0 + 1)', [('89 + tu <= c + P*(x + 0 + 1)', 'sch'), (H2, 'h2')])}
'''
    for n in (1, 2, 3):
        new = {'i%d' % j: I(j, 'def'[j - 1]) for j in range(1, n + 1)}; new['ff'] = Fq(n)
        t += f"    case {BP[n]} {DP[n]}:\n{unpack('sch', FS[n], '      ')}\n      {pack([new.get(x, x) for x in FS[n]])}\n"
    for i in range(4):
        for j in range(4):
            if i != j:
                t += f"    case {BP[i]} {DP[j]}:\n      Empty.absurd(Sch{S}(c2, x2, 1n, vb, tu2, {BV[i]}, {['D0{}', 'D1{d}', 'D2{d, e}', 'D3{d, e, f}'][j]}), sch)\n"
    # no stock: c is at least 40
    HX = 'P*(x + 1) <= 30'
    t += f'''
# A line that cannot feed the next craft from the kiln's stock has c >= 30.
def low{S}(b: Pos, dl: Dl, +c: Nat, +x: Nat, +vb: Nat, +tu: Nat, +hx: {le(HX.replace("P*", S + "*"))}, +sch: Sch{S}(c, x, 0n, vb, tu, b, dl)) -> Le(30n, c):
  match b dl:
    case P0{{}} D0{{}}:
      {L('30 <= c', [('89 + tu <= c + P*(x + 0 + 1)', 'sch'), (HX, 'hx')])}
'''
    for n in (1, 2, 3):
        t += f"    case {BP[n]} {DP[n]}:\n{unpack('sch', FS[n], '      ')}\n      {L('30 <= c', [('d + 60 + vb <= c + P*(x + 1) + 0', 'i1'), (HX, 'hx')])}\n"
    for i in range(4):
        for j in range(4):
            if i != j:
                t += f"    case {BP[i]} {DP[j]}:\n      Empty.absurd(Le(30n, c), sch)\n"
    return t

REST = 'b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, False{}'
STEP = 'step_of(t, pr)'
PON = 'M.within(step_of(t, pr))'
POVER = 'M.within((step_of(t, pr) - full_of(t) : U32))'

def smelter():
    # the shared parameters of the kiln's lemmas
    SCV = names(CONST) + ['f', 'ks', 'open', 'fire', 'tn', 'a', 's', 'pr', 'b1', 'lo1', 'n1', 'b2', 'lo2', 'n2', 'b3', 'lo3', 'n3', 'n5', 'n6', 'done', 'rs', 'sold'] + names(GHOST)
    F0 = dict(flags('done'), vs='0n', todo='0n <> rs', f='1n+f')
    ACB = le('30*sz0 <= 30*sold + 30*n', None, dict(n='sz(b3)'))
    HYP = [('e0', '{cf(~at0, done) == 0n : Nat}'), ('eo', '{U32.is_le(M.gap(), lo3) == open : Bool}'), ('sga', 'Le(sg, sg0)'), ('sgb', 'Le(sg0, sg)'),
           ('ccl', 'Le(cc, cc0)'), ('t1l', 'Le(ta1, t1)'), ('t2l', 'Le(ta2, t2)'), ('ac', ACB), ('p1', 'Le(1n, t1)'), ('p2', 'Le(1n, t2)')]
    CIN = [c for c in CL if c != 'sr'] + ['mu']
    def scp(**env): return ', '.join('+%s: %s' % (n, TY[n]) for n in SCV if n not in env)
    def hp(**env):
        return ', '.join('+%s: %s' % (n, sub(T_, env)) for n, T_ in HYP) + ', ' + ', '.join('+%s: %s' % (c, ty(c, **dict(F0, **env))) for c in CIN)
    def sca(**env):
        return args(SCV, **env) + ', ' + ', '.join(env.get(n, n) for n, _ in HYP) + ', ' + ', '.join(env.get(c, c) for c in CIN)
    def goal(ov): return js('put0(mdump(fire, %s, ks, open), %s)' % (ov, REST))
    AT = dict(od='M.ones(dem)', sn='dn(dem, sg)', su='up(dem, sg)', t1n='dn(dem, t1)', t2n='dn(dem, t2)', cp='A.pred(cc)',
              ar='cf(~any, rs)', zr='cf(~at0, rs)', v3='cf(~at3, done)', n='sz(b3)', np='sz(pushed(b3))')
    def L(g, h, **more): return lin(g, h, dict(AT, **more))
    DNS = [('sg <= sn + od', 'dn_up(dem, sg)'), ('od <= 1', 'T.bit_le(dem)')]
    UPS = [('sg + 1 <= su + od', 'up_ge(dem, sg)'), ('od <= 1', 'T.bit_le(dem)')]
    T1 = ('t1n + od <= t1', 'dn_dn(dem, t1, p1)'); T2 = ('t2n + od <= t2', 'dn_dn(dem, t2, p2)')
    CP = ('cc <= 1 + cp', 'le_succ_pred(cc)')
    BASE = [('sg <= sg0', 'sga'), ('cc <= cc0', 'ccl'), ('30*sz0 <= 30*sold + 30*n', 'ac')]
    def lines(c2, a, a2, s, s2, c2t, hy):
        """The two inlet clauses after the visit: c + 30 x falls by at most one, and the feeds' clocks with it."""
        out = []
        for k, x, x2, T_ in ((1, a, a2, T1), (2, s, s2, T2)):
            xt, x2t = ('(1 + %s)' % x[3:] if x.startswith('1n+') else x), x2
            t_ = 't%d' % k
            h1 = L('cc + sg + 30*%s <= %s + 30*%s + 1' % (xt, c2t, x2t), hy)
            h2 = L('cc + sg + 30*%s + %sn <= %s + 30*%s + %s' % (xt, t_, c2t, x2t, t_), hy + [T_])
            out.append('smelt30(b%d, dl%d, Nat.add(cc, sg), %s, cf(~at%d, done), %s, %s, %s, dn(dem, %s), %s, %s, s%d)' % (k, k, x, k, t_, c2, x2, t_, h1, h2, k))
        return out
    def srt(acc): return '(%s, (%s, %s))' % (acc, L('ta1 <= t1n + od', [('ta1 <= t1', 't1l'), ('t1 <= t1n + od', 'dn_up(dem, t1)')]), L('ta2 <= t2n + od', [('ta2 <= t2', 't2l'), ('t2 <= t2n + od', 'dn_up(dem, t2)')]))
    MU = L('ar + zr <= f', [('1 + ar + (1 + zr) <= 1 + f', 'mu')])
    CNP = f"cn_pop0({cnargs('rs', 'done')}, cn)"
    putcl = dict(flags('done'), vs='1n', done='0n <> done', todo='todo')
    PUTV = names(CONST) + ['f', 'ks', 'open', 'tn', 'a', 's', 'pr', 'b1', 'lo1', 'n1', 'b2', 'lo2', 'n2', 'b3', 'lo3', 'n3', 'n5', 'n6', 'done', 'rs', 'sold']
    GOL = 'Out3(b3, d3, lo3, cc, 0n, vb)'
    P1F = ['ip', 'pp', 'd1', 'dd', 'ol', 'pl']; P2F = ['ip', 'pp', 'q0', 'v1', 'v0', 'cl']
    t = f'''
# ---- The kiln's visit ----

def o3_up(b: Pos, +d3: Nat, +lo: U32, +cc: Nat, +cc2: Nat, +vb: Nat, +h: Le(cc, Nat.add(cc2, 1n)), +o3: Out3(b, d3, lo, cc, 0n, vb)) -> Out3(b, d3, lo, cc2, 1n, vb):
  match b:
    case P0{{}}:
      o3
    case P1{{+p}}:
{unpack('o3', P1F, '      ')}
      {pack(['ip', 'pp', 'd1', lin('d3 + vb <= cc2 + 1', [('d3 + vb <= cc + 0', 'dd'), ('cc <= cc2 + 1', 'h')]), 'ol', 'pl'])}
    case P2{{+p, +q}}:
{unpack('o3', P2F, '      ')}
      Empty.absurd(Out3(P2{{p, q}}, d3, lo, cc2, 1n, vb), M.clash(v1))
    case P3{{+p, +q, +r}}:
      Empty.absurd(Out3(P3{{p, q, r}}, d3, lo, cc2, 1n, vb), o3)

def mu_wake(woke: Bool, +rs: +List<Nat>, +f: Nat, +mu: Le(Nat.add(cf(~any, 0n <> rs), cf(~at0, 0n <> rs)), 1n+f)) ->
    Le(Nat.add(cf(~any, M.wake(woke, 3n, rs)), cf(~at0, M.wake(woke, 3n, rs))), f):
  match woke:
    case True{{}}:
      %Equal.sym(Nat, cf(~any, List.append(&2, Nat, rs, [3n])), Nat.add(cf(~any, rs), 1n), cf_app(~any, rs, [3n])) : Le(Nat.add(_, cf(~at0, List.append(&2, Nat, rs, [3n]))), f)
      %Equal.sym(Nat, cf(~at0, List.append(&2, Nat, rs, [3n])), Nat.add(cf(~at0, rs), 0n), cf_app(~at0, rs, [3n])) : Le(Nat.add(Nat.add(cf(~any, rs), 1n), _), f)
      {L('ar + 1 + (zr + 0) <= f', [('1 + ar + (1 + zr) <= 1 + f', 'mu')])}
    case False{{}}:
      {MU}

def low_pos(+cc: Nat, +sg: Nat, +h: Le(30n, Nat.add(cc, sg)), +k: Le(cc, 29n)) -> Le(1n, sg):
  {lin('1 <= sg', [('30 <= cc + sg', 'h'), ('cc <= 29', 'k')])}

# The kiln put back with its new cell: the invariant with the kiln visited.
def sm_put(fire: Bool, {params([('todo' if v == 'rs' else v) for v in PUTV] + names(GHOST))},
  +e0: {{cf(~at0, done) == 0n : Nat}}, {', '.join('+%s: %s' % (c, ty(c, **putcl)) for c in CL + ['mu'])}) -> {js('put0(mdump(fire, Ov{a, s, 0n, pr, tn, b3, n3, todo}, ks, open), %s)' % REST)}:
  match fire:
    case True{{}}:
      %Equal.sym(Nat, cf(~at0, done), 0n, e0) : M.Both({ty('mu')}, {jg(**dict(flags('done'), vs='1n+_', done='0n <> done'))})
      (mu, {pack(names(GHOST) + [pack(CL)])})
    case False{{}}:
      %Equal.sym(Nat, cf(~at0, done), 0n, e0) : M.Both({ty('mu')}, {jg(**dict(flags('done'), vs='1n+_', done='0n <> done'))})
      (mu, {pack(names(GHOST) + [pack(CL)])})
'''
    l1, l2 = lines('Nat.add(cc, dn(dem, sg))', 'a', 'a', 's', 's', '(cc + sn)', DNS)
    t += f'''
# An idle tick: nothing changes; with demand it costs one of the allowance.
def sm_idle({scp()}, {hp()}, +pos: Le(1n, sg)) -> {goal('Ov{a, s, 0n, pr, tn, b3, n3, rs}')}:
  sm_put(fire, {args(PUTV)},
    cc, dn(dem, sg), dn(dem, t1), dn(dem, t2), dl1, dl2, d3, e0,
    {l1}, l1, z1,
    {l2}, l2, z2,
    o3_up(b3, d3, lo3, cc, cc, cf(~at3, done), {L('cc <= cc + 1', [])}, o3), z3, ck,
    {srt(L('od + sn + 30*sz0 + cc <= 30*sold + 30*n + sg0 + cc0', [('sn + od <= sg', 'dn_dn(dem, sg, pos)')] + BASE))},
    {CNP}, {MU})
'''
    l1, l2 = lines('Nat.add(A.pred(cc), up(dem, sg))', 'a', 'a', 's', 's', '(cp + su)', UPS + [CP])
    t += f'''
# A step of work that does not end the craft.
def sm_on2({scp()}, {hp()}, +on: On(t, cc, pr)) -> {goal('Ov{a, s, 0n, %s, tn, b3, n3, rs}' % PON)}:
  (+ck2, +tight) = on
  sm_put(fire, {args(PUTV, pr=PON)},
    A.pred(cc), up(dem, sg), dn(dem, t1), dn(dem, t2), dl1, dl2, d3, e0,
    {l1}, l1, z1,
    {l2}, l2, z2,
    o3_up(b3, d3, lo3, cc, A.pred(cc), cf(~at3, done), {L('cc <= cp + 1', [CP])}, o3), z3, ck2,
    {srt(L('od + su + 30*sz0 + cp <= 30*sold + 30*n + sg0 + cc0', [('su + od <= sg + 1', 'up_le(dem, sg)'), ('1 + cp <= cc', 'pred_step(cc, tight)')] + BASE))},
    {CNP}, {MU})

def sm_on({scp()}, {hp()}, +e: M.Yes(U32.is_lt({STEP}, full_of(t)))) -> {goal('Ov{a, s, 0n, %s, tn, b3, n3, rs}' % PON)}:
  sm_on2({sca()}, clk_on(t, cc, pr, ck, e))
'''
    # the craft ends
    OV = dict(a='1n+c0', s='1n+sq')
    def goal_over(x, b3='b3', open_='open'):
        return js('put0(mdump(fire, mcrafted(%s, c0, sq, 0n, %s, tn, %s, n3, rs), ks, %s), %s)' % (x, POVER, b3, open_, REST))
    OT = dict(OV, open='True{}')
    scv_over = [v for v in SCV if v not in ('a', 's')]; scv_over.insert(scv_over.index('pr'), 'c0'); scv_over.insert(scv_over.index('pr'), 'sq')
    def scp_o(skip=()): return ', '.join('+%s: %s' % (n, TY[n]) for n in scv_over if n not in skip)
    def sca_o(skip=(), **env): return args([v for v in scv_over if v not in skip], **env) + ', ' + ', '.join(env.get(n, n) for n, _ in HYP) + ', ' + ', '.join(env.get(c, c) for c in CIN)
    NEWTODO = 'M.wake(Nat.is_eq(n3, 60n), 3n, rs)'
    ONE = ('cc <= 1', 'c1l')
    l1, l2 = lines('Nat.add(29n, Nat.add(cc, up(dem, sg)))', '1n+c0', 'c0', '1n+sq', 'sq', '(29 + (cc + su))', UPS)
    NO = lambda b: 'Out3(pushed(%s), 29n, lo3, 29n, 1n, cf(~at3, done))' % b
    NS = lambda b: 'Le(1n+sz(%s), sz(pushed(%s)))' % (b, b)
    CK2 = '+c1l: Le(cc, 1n), +ck2: Clk(t, 29n, %s)' % POVER
    OA = lambda b, o: goal_over('mscan(ks, tn, can3(%s, %s))' % (o, b), b, o)
    t += f'''
# The metaglass goes onto the outlet belt. no: the belt with it is as it should be.
def sm_craft(xm: Maybe<&2, Nat>, {scp_o(('open',))}, {hp(**OT)}, +hs: M.Yes(is_some(xm)), {CK2}, +no: {NO('b3')}, +ns: {NS('b3')}) ->
    {goal_over('xm', 'b3', 'True{}')}:
  match xm:
    case None{{}}:
      Empty.absurd({goal_over('None{}', 'b3', 'True{}')}, M.clash(hs))
    case Some{{+k}}:
      sm_put(fire, {args(PUTV, open='True{}', tn='1n+k', a='c0', s='sq', pr=POVER, b3='pushed(b3)', n3='0n', rs=NEWTODO)},
        29n, Nat.add(cc, up(dem, sg)), dn(dem, t1), dn(dem, t2), dl1, dl2, 29n, e0,
        {l1}, l1, z1,
        {l2}, l2, z2,
        no, nz_pushed(b3), ck2,
        {srt(L('od + (cc + su) + 30*sz0 + 29 <= 30*sold + 30*np + sg0 + cc0', [('su + od <= sg + 1', 'up_le(dem, sg)'), ('1 + n <= np', 'ns')] + BASE))},
        cn_push3(Nat.is_eq(n3, 60n), rs, 0n <> done, n3, n1, n2, {{==}}, {CNP}), mu_wake(Nat.is_eq(n3, 60n), rs, f, mu))

# The craft ends when the outlet belt is empty, or when what is on it leaves in this tick. Its entrance is open.
def sm_over3(b3: Pos, open: Bool, {scp_o(('b3', 'open'))}, {hp(**OV)}, +h3: M.Yes(has3(ks)), {CK2}) ->
    {OA('b3', 'open')}:
  match b3:
    case P0{{}}:
      match open:
        case True{{}}:
          (+og, +ol) = o3
          sm_craft(mscan(ks, tn, True{{}}), {sca_o(('open',), b3='P0{}')}, scan_some(ks, tn, h3), c1l, ck2,
            {pack([K('T.Below(0, M.one())'), 'pos_new()', K('Le(1n, 29n)'), L('29 + v3 <= 29 + 1', [('v3 <= 1', 'cn_v3(%s, cn)' % cnargs('0n <> rs', 'done'))]), 'ol',
                   'pos_mono(18n, 29n, lo3, ol, %s, open18(lo3, ol, og))' % K('Le(18n, 29n)')])}, {K('Le(1n, 1n)')})
        case False{{}}:
          (+og, +ol) = o3
          Empty.absurd({OA('P0{}', 'False{}')}, yes_no(U32.is_le(M.gap(), lo3), og, eo))
    case P1{{+p}}:
      match open:
        case True{{}}:
{unpack('o3', P1F, '          ')}
          +le1 = {{{L('d3 <= 1', [('d3 + v3 <= cc + 0', 'dd'), ONE])} : Le(d3, 1n)}}
          sm_craft(mscan(ks, tn, True{{}}), {sca_o(('open',), b3='P1{p}')}, scan_some(ks, tn, h3), c1l, ck2,
            {pack(['ip', 'pos_mono(d3, 1n, p, ip, le1, pp)', K('{0 == 0 : U32}'), K('Le(1n, 1n)'), L('v3 <= 0', [('d3 + v3 <= cc + 0', 'dd'), ONE, ('1 <= d3', 'd1')]), K('Le(29n, 29n)')])}, {K('Le(2n, 2n)')})
        case False{{}}:
{unpack('o3', P1F, '          ')}
          +le1 = {{{L('d3 <= 1', [('d3 + v3 <= cc + 0', 'dd'), ONE])} : Le(d3, 1n)}}
          Empty.absurd({OA('P1{p}', 'False{}')}, M.clash({L('1 <= 0', [('18 <= d3', 'shut18(lo3, d3, ol, eo, pl)'), ('d3 <= 1', 'le1')])}))
    case P2{{+p, +q}}:
{unpack('o3', P2F, '      ')}
      Empty.absurd({OA('P2{p, q}', 'open')}, M.clash(v1))
    case P3{{+p, +q, +r}}:
      Empty.absurd({OA('P3{p, q, r}', 'open')}, o3)

def sm_over2({scp_o()}, {hp(**OV)}, +h3: M.Yes(has3(ks)), +ov: Over(t, cc, pr)) -> {OA('b3', 'open')}:
  (+ck2, +c1l) = ov
  sm_over3(b3, open, {sca_o(('b3', 'open'))}, h3, c1l, ck2)

def sm_heat(unf: Bool, {scp_o()}, {hp(**OV)}, +h3: M.Yes(has3(ks)), +eu: {{U32.is_lt({STEP}, full_of(t)) == unf : Bool}}) ->
    {js('put0(mdump(fire, mheat(unf, c0, sq, 0n, %s, full_of(t), tn, ks, open, b3, n3, rs), ks, open), %s)' % (STEP, REST))}:
  match unf:
    case True{{}}:
      sm_on({sca(**OV)}, eu)
    case False{{}}:
      sm_over2({sca_o()}, h3, clk_over(t, cc, pr, ck, eu))

# The kiln's update keeps the invariant, for every state of its stock.
def sm_core(rd: Bool, a: Nat, s: Nat, {scp(a=1, s=1)}, {hp()}, +h3: M.Yes(has3(ks)), +cold: Cold(rd, sg)) ->
    {js('put0(mdump(fire, mcook(rd, a, s, 0n, pr, tn, gain_of(t), full_of(t), ks, open, b3, n3, rs), ks, open), %s)' % REST)}:
  match rd:
    case False{{}}:
      sm_idle({sca()}, cold)
    case True{{}}:
      match a:
        case 0n:
          sm_idle({sca(a='0n')}, low_pos(cc, sg, low30(b1, dl1, Nat.add(cc, sg), 0n, cf(~at1, done), t1, {K('Le(Nat.mul(30n, Nat.add(0n, 1n)), 30n)')}, s1), clk_le(t, cc, pr, ck)))
        case 1n+(+c0):
          match s:
            case 0n:
              sm_idle({sca(a='1n+c0', s='0n')}, low_pos(cc, sg, low30(b2, dl2, Nat.add(cc, sg), 0n, cf(~at2, done), t2, {K('Le(Nat.mul(30n, Nat.add(0n, 1n)), 30n)')}, s2), clk_le(t, cc, pr, ck)))
            case 1n+(+sq):
              sm_heat(U32.is_lt({STEP}, full_of(t)), {sca_o()}, h3, {{==}})
'''
    return t


ZF = ['a', 's', 'm', 'pr', 'tn', 'b1', 'lo1', 'n1', 'b2', 'lo2', 'n2', 'b3', 'lo3', 'n3', 'n5', 'n6']
def Zc(**env):
    e = dict(m='0n'); e.update(env)
    return 'Z{' + ', '.join(e.get(f, f) for f in ZF) + '}'

VP = names(CONST) + ['f', 'a', 's', 'pr', 'tn', 'b1', 'lo1', 'n1', 'b2', 'lo2', 'n2', 'b3', 'lo3', 'n3', 'n5', 'n6', 'done', 'rs', 'sold']
GH = names(GHOST)
LAT = dict(ar='cf(~any, rs)', zr='cf(~at0, rs)', vs='cf(~at0, done)', dp='A.pred(d3)')
G1 = lambda: K('T.Below(M.gap(), M.one())')

def unghost(src, ind):
    out = []; cur = src
    for i, g in enumerate(GH):
        nxt = 'w%d' % i
        out.append('%s(+%s, +%s) = %s' % (ind, g, nxt, cur)); cur = nxt
    return '\n'.join(out), cur

def uncl(src, ind, inner=None):
    """Opens the record; inner: lines that open one clause further, placed right after it is bound (matches go in binder order)."""
    lines = unpack(src, CL, ind).split('\n')
    out = []
    for l in lines:
        out.append(l)
        for name, more in (inner or {}).items():
            if '(+%s, ' % name in l:
                out += [ind + m for m in more]
    return '\n'.join(out)

def result(k, add, state, ghosts, proofs, mu, todo='rs', ind='      '):
    """The last lines of a visit lemma: the invariant for the new state, the flag of block k known to be 0 before."""
    fl = flags('done')
    done2 = 'done'
    if k is not None:
        fl[['vs', 'v1', 'v2', 'v3'][k]] = '1n+_' if add else '_'
        if add: done2 = '%dn <> done' % k
    ann = 'M.Both(%s, %s)' % (ty('mu', todo=todo), jg(**dict(fl, done=done2, todo=todo, **state)))
    tup = pack([mu, pack([ghosts.get(g, g) for g in GH] + [pack([proofs.get(c, c) for c in CL])])])
    head = '' if k is None else '%s%%Equal.sym(Nat, cf(~at%d, done), 0n, e%d) : %s\n' % (ind, k, k, ann)
    return head + ind + tup

def MUK(k):
    return lin('ar + zr <= f', [('1 + ar + (%d + zr) <= 1 + f' % (1 if k == 0 else 0), 'mu')], LAT)

def clp(skip=(), **env):
    return ', '.join('+%s: %s' % (c, ty(c, **env)) for c in CL if c not in skip)

def visits():
    t = f"""
# ---- The visits of the belts ----

def nz0(b: Pos) -> Nz(b, 0n):
  match b:
    case P0{{}}:
      {{==}}
    case P1{{p}}:
      {{==}}
    case P2{{p, q}}:
      {{==}}
    case P3{{p, q, r}}:
      {{==}}

def nap_le.if(c: Bool, +n: Nat, e: {{Nat.is_lt(n, 60n) == c : Bool}}, h: Le(n, 60n)) -> Le(M.doze(c, n), 60n):
  match c:
    case True{{}}:
      A.succ_le_of_lt(n, 60n, e)
    case False{{}}:
      h

def nap_le(+n: Nat, h: Le(n, 60n)) -> Le(nap(n), 60n):
  nap_le.if(Nat.is_lt(n, 60n), n, {{==}}, h)

def mu_gone(+rs: +List<Nat>, +f: Nat, +mu: Le(Nat.add(cf(~any, rs), cf(~at0, rs)), f)) -> Le(Nat.add(cf(~any, M.swap(rs)), cf(~at0, M.swap(rs))), f):
  %Equal.sym(Nat, cf(~any, M.swap(rs)), cf(~any, rs), cf_swap(~any, rs)) : Le(Nat.add(_, cf(~at0, M.swap(rs))), f)
  %Equal.sym(Nat, cf(~at0, M.swap(rs)), cf(~at0, rs), cf_swap(~at0, rs)) : Le(Nat.add(cf(~any, rs), _), f)
  mu

def cn_swap(+todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +cn: Cn(todo, done, n1, n2, n3)) -> Cn(M.swap(todo), done, n1, n2, n3):
"""
    fs = ['~at0', '~at1', '~at2', '~at3', '~big', '~any']
    for i, g in enumerate(fs):
        a = ['cf(%s, todo)' % fs[j] for j in range(i)] + ['_'] + ['cf(%s, M.swap(todo))' % fs[j] for j in range(i + 1, 6)]
        a += ['cf(%s, done)' % h for h in fs] + ['zz(n1)', 'zz(n2)', 'zz(n3)']
        t += '  %%Equal.sym(Nat, cf(%s, M.swap(todo)), cf(%s, todo), cf_swap(%s, todo)) : CnN(%s)\n' % (g, g, g, ', '.join(a))
    t += '  cn\n'
    t += f"""
def nb(b: Bool, +hb: M.Yes(b), +x: Nat, +y: Nat, +h: Le(Nat.add(Nat.add(M.ones(b), x), y), 0n)) -> Empty:
  match b:
    case True{{}}:
      M.clash({lin('1 <= 0', [('1 + x + y <= 0', 'h')])})
    case False{{}}:
      A.false_true(hb)

# No block past the seventh is in the lists.
def no_big(+j: Nat, +rs: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +cn: Cn((8n+j) <> rs, done, n1, n2, n3)) -> Empty:
{lists.unpack('cn', ['c%d' % i for i in range(len(lists.CLAUSES))], '  ')}
  nb(Nat.is_le(8n, 8n+j), big8(j), cf(~big, rs), cf(~big, done), c8)

def jn_cn({params(JNV)}, +j: {jn()}) -> Cn(todo, done, n1, n2, n3):
{uncl('j', '  ')}
  cn
"""
    for fl in names(FLAG):
        rest_ = [v for v in JNV if v != fl]
        t += f"""
def jn_at_{fl}(+x: Nat, {params(rest_)}, +e: {{x == 0n : Nat}}, +j: {jn(**{fl: 'x'})}) -> {jn(**{fl: '0n'})}:
  %e : {jn(**{fl: '_'})}
  j
"""
    for P in (30,):
        t += f"""
def sch_p0_{P}(dl: Dl, +c: Nat, +x: Nat, +vs: Nat, +va: Nat, +vb: Nat, +tu: Nat, +sch: Sch{P}(c, x, vs, va, tu, P0{{}}, dl)) -> Sch{P}(c, x, vs, vb, tu, P0{{}}, dl):
  match dl:
    case D0{{}}:
      sch
    case D1{{+d}}:
      Empty.absurd(Sch{P}(c, x, vs, vb, tu, P0{{}}, D1{{d}}), sch)
    case D2{{+d, +e}}:
      Empty.absurd(Sch{P}(c, x, vs, vb, tu, P0{{}}, D2{{d, e}}), sch)
    case D3{{+d, +e, +f}}:
      Empty.absurd(Sch{P}(c, x, vs, vb, tu, P0{{}}, D3{{d, e, f}}), sch)

def lof_p0_{P}(dl: Dl, +c: Nat, +x: Nat, +vs: Nat, +va: Nat, +tu: Nat, +lo: U32, +opn: T.Below(M.gap(), lo), +sch: Sch{P}(c, x, vs, va, tu, P0{{}}, dl)) -> LoF(P0{{}}, dl, lo):
  match dl:
    case D0{{}}:
      opn
    case D1{{+d}}:
      Empty.absurd(LoF(P0{{}}, D1{{d}}, lo), sch)
    case D2{{+d, +e}}:
      Empty.absurd(LoF(P0{{}}, D2{{d, e}}, lo), sch)
    case D3{{+d, +e, +f}}:
      Empty.absurd(LoF(P0{{}}, D3{{d, e, f}}, lo), sch)
"""
    for k in (1, 2, 3):
        ns = ['n1', 'n2', 'n3']; nk = ns[k - 1]
        nn = list(ns); nn[k - 1] = 'nap(%s)' % nk
        hole = cnlist('rs', 'done'); hole[11 + k] = 'M.ones(_)'
        hole2 = cnlist('rs', '%dn <> done' % k); hole2[11 + k] = 'M.ones(_)'
        t += f"""
def cn_gonez{k}(+rs: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +eg: {{Nat.is_eq(nap({nk}), 60n) == True{{}} : Bool}},
  +cn: Cn({k}n <> rs, done, n1, n2, n3)) -> Cn(rs, done, {', '.join(nn)}):
  %Equal.sym(Bool, Nat.is_eq(nap({nk}), 60n), True{{}}, eg) : CnN({', '.join(hole)})
  cn_gone{k}({cnargs('rs', 'done')}, cn)

def cn_stayz{k}(+rs: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat, +eg: {{Nat.is_eq(nap({nk}), 60n) == False{{}} : Bool}},
  +cn: Cn({k}n <> rs, done, n1, n2, n3)) -> Cn(rs, {k}n <> done, {', '.join(nn)}):
  %Equal.sym(Bool, Nat.is_eq(nap({nk}), 60n), False{{}}, eg) : CnN({', '.join(hole2)})
  cn_stay{k}({cnargs('rs', 'done')}, cn)
"""
    for k in (1, 2):
        t += belt(k)
    t += belt3() + others() + loop()
    return t

def keeps_head(k, goal):
    """vK_keeps: opens the record, finds the block's flag at 0 and hands over to vK_at."""
    kn = '%dn' % k; fl = 'v%d' % k if k else 'vs'
    in_env = dict(flags('done'), todo='%s <> rs' % kn)
    body, last = unghost('j', '  ')
    extra_p = ', +ks: +List<Which>, +tk: B.Tick, +h3: M.Yes(has3(ks)), +cold: Cold(ready(tk, 0n), sg0), +q1: Le(1n, ta1), +q2: Le(1n, ta2)' if k == 0 else ''
    extra_a = ', ks, tk, h3, cold, q1, q2' if k == 0 else ''
    bk = '' if k == 0 else 'b%d, ' % k
    vp = [v for v in VP if k == 0 or v != 'b%d' % k]
    return f"""
def v{k}_keeps({params(VP)}{extra_p}, +mu: {ty('mu', todo='%s <> rs' % kn, f='1n+f')}, +j: {jg(**in_env)}) -> {goal}:
{body}
  +cn = {{jn_cn({args(JNV, **in_env)}, {last}) : Cn({kn} <> rs, done, n1, n2, n3)}}
  +e{k} = {{A.le_zero(cf(~at{k}, done), cn_h{k}({cnargs('rs', 'done')}, cn)) : {{cf(~at{k}, done) == 0n : Nat}}}}
  v{k}_at({bk}{args(vp)}, {', '.join(GH)}{extra_a}, e{k}, mu, jn_at_{fl}(cf(~at{k}, done), {args([v for v in JNV if v != fl], **in_env)}, e{k}, {last}))
"""

def belt(k):
    P = 30
    x = 'a' if k == 1 else 's'; b = 'b%d' % k; lo = 'lo%d' % k; n = 'n%d' % k; dl = 'dl%d' % k; tu = 't%d' % k
    sk = 's%d' % k; lk = 'l%d' % k; zk = 'z%d' % k; fl = 'v%d' % k; kn = '%dn' % k
    put = ('put1(%s, s, 0n, pr, tn, b2, lo2, n2, b3, lo3, n3, n5, n6, done, rs, sold, False{})' if k == 1 else
           'put2(%s, a, 0n, pr, tn, b1, lo1, n1, b3, lo3, n3, n5, n6, done, rs, sold, False{})')
    in_env = dict(flags('done'), todo='%s <> rs' % kn); in_env[fl] = '0n'
    mut = ty('mu', todo='%s <> rs' % kn, f='1n+f')
    vp = [v for v in VP if v != b]
    ns = ['n1', 'n2', 'n3']; nn = list(ns); nn[k - 1] = 'nap(%s)' % n
    c = 'Nat.add(cc, sg)'
    p0 = {b: 'P0{}'}
    st_nap = {b: 'P0{}', lo: 'M.one()', n: 'nap(%s)' % n}
    t = f"""
# ---- Belt {k} ----

# The belt moved: its new schedule is the one of the visit lemma.
def v{k}_put(o: Out, {params(vp)}, {params(GH)}, +e{k}: {{cf(~at{k}, done) == 0n : Nat}}, +res: Res{P}({c}, cf(~at0, done), {tu}, o), +mu: {mut},
  {clp((sk, lk, zk), **in_env)}) -> {js(put % 'o')}:
  match o:
    case Out{{+x, +b, +lo}}:
      (+dl, +w0) = res
      (+sch, +lof) = w0
{result(k, True, {x: 'x', b: 'b', lo: 'lo', n: '0n'}, {dl: 'dl'}, {sk: 'sch', lk: 'lof', zk: 'nz0(b)', 'cn': 'cn_stay%d(%s, cn)' % (k, cnargs('rs', 'done'))}, MUK(k))}

# The empty belt naps, and leaves the update list once it has slept 60 ticks.
def v{k}_nap(gone: Bool, {params(vp)}, {params(GH)}, +e{k}: {{cf(~at{k}, done) == 0n : Nat}}, +eg: {{Nat.is_eq(nap({n}), 60n) == gone : Bool}}, +mu: {mut},
  {clp((), **dict(in_env, **p0))}) -> {js('rest(gone, %s, %s, done, rs, sold, False{})' % (Zc(**st_nap), kn))}:
  match gone:
    case True{{}}:
{result(k, False, st_nap, {}, {lk: G1(), zk: 'nap_le(%s, %s)' % (n, zk), 'cn': 'cn_swap(rs, done, %s, cn_gonez%d(rs, done, n1, n2, n3, eg, cn))' % (', '.join(nn), k)}, 'mu_gone(rs, f, %s)' % MUK(k), todo='M.swap(rs)')}
    case False{{}}:
{result(k, True, st_nap, {}, {sk: 'sch_p0_%d(%s, %s, %s, cf(~at0, done), 0n, 1n, %s, %s)' % (P, dl, c, x, tu, sk), lk: 'lof_p0_%d(%s, %s, %s, cf(~at0, done), 0n, %s, M.one(), %s, %s)' % (P, dl, c, x, tu, G1(), sk),
                               zk: 'nap_le(%s, %s)' % (n, zk), 'cn': 'cn_stayz%d(rs, done, n1, n2, n3, eg, cn)' % k}, MUK(k))}

def v{k}_at({b}: Pos, {params(vp)}, {params(GH)}, +e{k}: {{cf(~at{k}, done) == 0n : Nat}}, +mu: {mut}, +jn: {jn(**in_env)}) -> {js('vis%d(%s, done, rs, sold, False{})' % (k, Zc()))}:
  match {b}:
    case P0{{}}:
{uncl('jn', '      ')}
      v{k}_nap(Nat.is_eq(nap({n}), 60n), {args(vp)}, {', '.join(GH)}, e{k}, {{==}}, mu, {', '.join(CL)})
"""
    for i in (1, 2, 3):
        t += f"""    case {BP[i]}:
{uncl('jn', '      ')}
      v{k}_put(moved({x}, {BV[i]}), {args(vp)}, {', '.join(GH)}, e{k}, visit_{P}({c}, {x}, cf(~at0, done), {tu}, {BV[i]}, {dl}, {sk}), mu, {', '.join(cl for cl in CL if cl not in (sk, lk, zk))})
"""
    t += keeps_head(k, js('vis%d(%s, done, rs, sold, False{})' % (k, Zc())))
    return t

def belt3():
    k = 3; kn = '3n'; fl = 'v3'
    in_env = dict(flags('done'), todo='3n <> rs'); in_env[fl] = '0n'
    mut = ty('mu', todo='3n <> rs', f='1n+f')
    vp = [v for v in VP if v != 'b3']
    put = 'put3(%s, a, s, 0n, pr, tn, b1, lo1, n1, b2, lo2, n2, n5, n6, done, rs, False{})'
    st_nap = dict(b3='P0{}', lo3='M.one()', n3='nap(n3)')
    LEAD = lambda p: 'M.lead(%s, speed(), M.one())' % p
    SRN = lambda sold, n: 'SR(cf(~at0, done), dem, sg0, cc0, ta1, ta2, sz0, %s, %s, sg, cc, t1, t2)' % (sold, n)
    cl_end = ', '.join('+%s: %s' % (c, SRN('sold', '1n') if c == 'sr' else ty(c, **in_env)) for c in CL if c not in ('o3', 'z3'))
    CLN = [c for c in CL if c not in ('o3', 'z3')]
    SELL = lambda sold, n, sr: 'sr_sell(cf(~at0, done), dem, sg0, cc0, ta1, ta2, sz0, %s, %s, sg, cc, t1, t2, %s)' % (sold, n, sr)
    P1F = ['ip', 'pp', 'd1', 'dd', 'ol', 'pl']; P2F = ['ip', 'pp', 'q0', 'v1', 'v0', 'cl']
    OPEN = '(%s, %s)' % (G1(), K('T.Below(M.one(), M.one())'))
    SV = ['a1', 'a2', 'a3', 'a4', 'a5', 'ac']
    INB = lambda p: 'in_belt(%s, M.lead_ok(%s, speed(), M.one()))' % (LEAD(p), p)
    FAR = lambda p, d, i, h: 'lead_far(%s, A.pred(%s), %s, pos_mono(%s, 1n+A.pred(%s), %s, %s, le_succ_pred(%s), %s))' % (p, d, i, d, d, p, i, d, h)
    vis = lambda b: js('vis3(%s, done, rs, sold, False{})' % Zc(b3=b))
    t = f"""
# ---- The outlet belt ----

# A metaglass that leaves the belt is one more sold.
def sr_sell(vs: Nat, +dem: Bool, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +sz0: Nat, +sold: Nat, +n: Nat, +sg: Nat, +cc: Nat, +t1: Nat, +t2: Nat,
  +sr: SR(vs, dem, sg0, cc0, ta1, ta2, sz0, sold, 1n+n, sg, cc, t1, t2)) -> SR(vs, dem, sg0, cc0, ta1, ta2, sz0, 1n+sold, n, sg, cc, t1, t2):
  match vs:
    case 0n:
{unpack('sr', SV, '      ')}
      {pack(SV[:5] + [lin('30*sz0 <= 30*(1 + sold) + 30*n', [('30*sz0 <= 30*sold + 30*(1 + n)', 'ac')])])}
    case 1n+k:
{unpack('sr', ['ac', 'a4', 'a5'], '      ')}
      {pack([lin('od + sg + 30*sz0 + cc <= 30*(1 + sold) + 30*n + sg0 + cc0', [('od + sg + 30*sz0 + cc <= 30*sold + 30*(1 + n) + sg0 + cc0', 'ac')], dict(od='M.ones(dem)')), 'a4', 'a5'])}

# An item that isn't at the end has a visit to go.
def far_one(d: Nat, +p: U32, +ip: T.Below(p, M.one()), +e: M.No(U32.is_le(M.one(), p)), +h: pos(d, p)) -> Le(1n, d):
  match d:
    case 0n:
      Empty.absurd(Le(1n, 0n), yes_no(U32.is_le(M.one(), p), pos_end(p, ip, h), e))
    case 1n+k:
      A.zero_le(k)

# The lead item is due and leaves, and the one behind it moves on.
def two_go(+p1: U32, +q: U32, +x: Nat, +i1: T.Below(p1, M.one()), +h: pos(0n, p1)) -> {{ev2(x, p1, q) == ev1(1n+x, {LEAD('q')}) : Out}}:
  %Equal.sym(Bool, U32.is_le(M.one(), p1), True{{}}, pos_end(p1, i1, h)) : {{e2(_, x, p1, q) == ev1(1n+x, {LEAD('q')}) : Out}}
  {{==}}

def v3_end(end: Bool, {params(vp)}, +q: U32, {params(GH)}, +e3: {{cf(~at3, done) == 0n : Nat}}, +ee: {{U32.is_le(M.one(), q) == end : Bool}}, +iq: T.Below(q, M.one()), +pq: pos(A.pred(d3), q),
  +d1: Le(1n, d3), +dd: {le('d3 + 0 <= cc + vs', None, LAT)}, +mu: {mut}, {cl_end}) -> {js(put % 'e1(end, sold, q)')}:
  match end:
    case False{{}}:
{result(3, True, dict(b3='P1{q}', lo3='q', n3='0n'), dict(d3='A.pred(d3)'), dict(o3=pack(['iq', 'pq', 'far_one(A.pred(d3), q, iq, ee, pq)', lin('dp + 1 <= cc + vs', [('d3 + 0 <= cc + vs', 'dd'), ('1 + dp <= d3', 'pred_step(d3, d1)')], LAT), 'iq', 'pq']),
                                 z3='{==}', cn='cn_stay3(%s, cn)' % cnargs('rs', 'done')), MUK(3))}
    case True{{}}:
{result(3, True, dict(b3='P0{}', lo3='M.one()', n3='0n', sold='1n+sold'), {}, dict(o3=OPEN, z3='{==}', sr=SELL('sold', '0n', 'sr'), cn='cn_stay3(%s, cn)' % cnargs('rs', 'done')), MUK(3))}

def v3_nap(gone: Bool, {params(vp)}, {params(GH)}, +e3: {{cf(~at3, done) == 0n : Nat}}, +eg: {{Nat.is_eq(nap(n3), 60n) == gone : Bool}}, +mu: {mut},
  {clp((), **dict(in_env, b3='P0{}'))}) -> {js('rest(gone, %s, 3n, done, rs, sold, False{})' % Zc(**st_nap))}:
  match gone:
    case True{{}}:
{result(3, False, st_nap, {}, dict(o3=OPEN, z3='nap_le(n3, z3)', cn='cn_swap(rs, done, n1, n2, nap(n3), cn_gonez3(rs, done, n1, n2, n3, eg, cn))'), 'mu_gone(rs, f, %s)' % MUK(3), todo='M.swap(rs)')}
    case False{{}}:
{result(3, True, st_nap, {}, dict(o3=OPEN, z3='nap_le(n3, z3)', cn='cn_stayz3(rs, done, n1, n2, n3, eg, cn)'), MUK(3))}

def v3_at(b3: Pos, {params(vp)}, {params(GH)}, +e3: {{cf(~at3, done) == 0n : Nat}}, +mu: {mut}, +jn: {jn(**in_env)}) -> {js('vis3(%s, done, rs, sold, False{})' % Zc())}:
  match b3:
    case P0{{}}:
{uncl('jn', '      ')}
      v3_nap(Nat.is_eq(nap(n3), 60n), {args(vp)}, {', '.join(GH)}, e3, {{==}}, mu, {', '.join(CL)})
    case P1{{+p}}:
{uncl('jn', '      ', dict(o3=unpack('o3', P1F, '').split(chr(10))))}
      v3_end(U32.is_le(M.one(), {LEAD('p')}), {args(vp)}, {LEAD('p')}, {', '.join(GH)}, e3, {{==}}, {INB('p')},
        {FAR('p', 'd3', 'ip', 'pp')}, d1, dd, mu, {', '.join(CLN)})
    case P2{{+p, +q}}:
{uncl('jn', '      ', dict(o3=unpack('o3', P2F, '').split(chr(10))))}
      %Equal.sym(Out, ev2(sold, {LEAD('p')}, q), ev1(1n+sold, {LEAD('q')}), two_go({LEAD('p')}, q, sold, {INB('p')}, lead_far(p, 0n, ip, pp))) :
        {js(put % '_')}
      +iq = {{(%Equal.sym(U32, q, 0, q0) : T.Below(_, M.one()); {K('T.Below(0, M.one())')}) : T.Below(q, M.one())}}
      +pq = {{(%Equal.sym(U32, q, 0, q0) : pos(29n, _); pos_new()) : pos(29n, q)}}
      v3_end(U32.is_le(M.one(), {LEAD('q')}), {args(vp, sold='1n+sold')}, {LEAD('q')}, {', '.join('29n' if g == 'd3' else g for g in GH)}, e3, {{==}}, {INB('q')},
        lead_far(q, 28n, iq, pq), {K('Le(1n, 29n)')}, {lin('29 + 0 <= cc + vs', [('29 <= cc', 'cl')], LAT)}, mu, {', '.join(SELL('sold', '1n', 'sr') if c == 'sr' else c for c in CLN)})
    case P3{{+p, +q, +r}}:
{uncl('jn', '      ')}
      Empty.absurd({vis('P3{p, q, r}')}, o3)
"""
    t += keeps_head(3, js('vis3(%s, done, rs, sold, False{})' % Zc()))
    return t

def others():
    t = "\n# ---- The other blocks, and the smelter with the record opened ----\n"
    for i in (4, 7):
        in_env = dict(flags('done'), todo='%dn <> rs' % i)
        body, last = unghost('j', '  ')
        t += f"""
def v{i}_keeps({params(VP)}, +mu: {ty('mu', todo='%dn <> rs' % i, f='1n+f')}, +j: {jg(**in_env)}) -> {js('St{%s, %dn <> done, rs, sold, False{}}' % (Zc(), i))}:
{body}
{uncl(last, '  ')}
{result(None, False, {}, {}, dict(cn='cn_move(%s, cn)' % cnargs('rs', 'done')), MUK(i), ind='  ')}
"""
    for i in (5, 6):
        in_env = dict(flags('done'), todo='%dn <> rs' % i)
        body, last = unghost('j', '      ')
        zn = Zc(**{'n%d' % i: 'nap(n%d)' % i})
        t += f"""
def v{i}_nap(gone: Bool, {params(VP)}, +mu: {ty('mu', todo='%dn <> rs' % i, f='1n+f')}, +j: {jg(**in_env)}) -> {js('rest(gone, %s, %dn, done, rs, sold, False{})' % (zn, i))}:
  match gone:
    case True{{}}:
{body}
{uncl(last, '      ')}
{result(None, False, {}, {}, dict(cn='cn_swap(rs, done, n1, n2, n3, cn_drop(%s, cn))' % cnargs('rs', 'done')), 'mu_gone(rs, f, %s)' % MUK(i), todo='M.swap(rs)')}
    case False{{}}:
{body}
{uncl(last, '      ')}
{result(None, False, {}, {}, dict(cn='cn_move(%s, cn)' % cnargs('rs', 'done')), MUK(i))}
"""
    # the smelter
    in_env = dict(flags('done'), todo='0n <> rs'); in_env['vs'] = '0n'
    scv = names(CONST) + ['f', 'ks', 'open', 'fire', 'tn', 'pr', 'b1', 'lo1', 'n1', 'b2', 'lo2', 'n2', 'b3', 'lo3', 'n3', 'n5', 'n6', 'done', 'rs', 'sold'] + GH
    cin = [c for c in CL if c != 'sr'] + ['mu']
    t += f"""
def v0_at({params(VP)}, {params(GH)}, +ks: +List<Which>, +tk: B.Tick, +h3: M.Yes(has3(ks)), +cold: Cold(ready(tk, 0n), sg0), +q1: Le(1n, ta1), +q2: Le(1n, ta2),
  +e0: {{cf(~at0, done) == 0n : Nat}}, +mu: {ty('mu', todo='0n <> rs', f='1n+f')}, +jn: {jn(**in_env)}) -> {js('vis0(%s, ks, gain_of(t), full_of(t), tk, done, rs, sold, False{})' % Zc())}:
{uncl('jn', '  ', dict(sr=['(+sga, +x1) = sr', '(+sgb, +x2) = x1', '(+ccl, +x3) = x2', '(+t1l, +x4) = x3', '(+t2l, +ac) = x4']))}
  sm_core(ready(tk, 0n), a, s, {args(scv, open='U32.is_le(M.gap(), lo3)', fire='B.fire_of(tk)')}, e0, {{==}}, sga, sgb, ccl, t1l, t2l, ac,
    A.le_trans(1n, ta1, t1, q1, t1l), A.le_trans(1n, ta2, t2, q2, t2l), {', '.join(cin)}, h3, cold_up(ready(tk, 0n), sg0, sg, sgb, cold))
"""
    t += keeps_head(0, js('vis0(%s, ks, gain_of(t), full_of(t), tk, done, rs, sold, False{})' % Zc()))
    # a block past the seventh
    body, last = unghost('j', '  ')
    in_env = dict(flags('done'), todo='(8n+j8) <> rs')
    t += f"""
def v8_keeps(+j8: Nat, {params([v for v in VP if v != 'f'])}, +j: {jg(**in_env)}) -> Empty:
{body}
  no_big(j8, rs, done, n1, n2, n3, jn_cn({args(JNV, **in_env)}, {last}))
"""
    return t

def loop():
    TH = '+ks: +List<Which>, +tk: B.Tick, +h3: M.Yes(has3(ks)), +cold: Cold(ready(tk, 0n), sg0), +q1: Le(1n, ta1), +q2: Le(1n, ta2)'
    THA = 'ks, tk, h3, cold, q1, q2'
    zpat = 'Z{' + ', '.join('+' + f for f in ZF) + '}'
    zall = 'Z{' + ', '.join(ZF) + '}'
    def any_(i, call, j8=''):
        kn = '(8n+j8)' if i == 8 else '%dn' % i
        goal = lambda z, lost: js('mvis(%s, %s, ks, gain_of(t), full_of(t), tk, done, rs, sold, %s)' % (kn, z, lost))
        return f"""
def vis_any{i}({j8}lost: Bool, z: Z, {params(CV)}, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, {TH},
  +j: {js('St{z, done, %s <> rs, sold, lost}' % kn, f='1n+f')}) -> {goal('z', 'lost')}:
  match lost:
    case True{{}}:
      (+mu, +jz) = j
      Empty.absurd({goal('z', 'True{}')}, jz)
    case False{{}}:
      match z:
        case {zpat}:
          match m:
            case 0n:
              (+mu, +jz) = j
              {call}
            case 1n+(+mm):
              (+mu, +jz) = j
              Empty.absurd({goal(zall.replace(' m,', ' 1n+mm,'), 'False{}')}, jz)
"""
    t = "\n# ---- The update loop ----\n"
    t += any_(0, 'v0_keeps(%s, %s, mu, jz)' % (args(VP), THA))
    for i in (1, 2, 3, 4, 7):
        t += any_(i, 'v%d_keeps(%s, mu, jz)' % (i, args(VP)))
    for i in (5, 6):
        t += any_(i, 'v%d_nap(Nat.is_eq(nap(n%d), 60n), %s, mu, jz)' % (i, i, args(VP)))
    g8 = js('mvis((8n+j8), %s, ks, gain_of(t), full_of(t), tk, done, rs, sold, False{})' % Zc())
    t += any_(8, 'Empty.absurd(%s, v8_keeps(j8, %s, jz))' % (g8, args([v for v in VP if v != 'f'])), '+j8: Nat, ')
    C0 = names(CONST)
    t += f"""
# Every visit keeps the invariant.
def vis_keeps(i: Nat, +lost: Bool, +z: Z, {params(CV)}, +done: +List<Nat>, +rs: +List<Nat>, +sold: Nat, {TH},
  +j: {js('St{z, done, i <> rs, sold, lost}', f='1n+f')}) -> {js('mvis(i, z, ks, gain_of(t), full_of(t), tk, done, rs, sold, lost)')}:
  match i:
"""
    for i in range(8):
        t += f"    case {i}n:\n      vis_any{i}(lost, z, {args(CV)}, done, rs, sold, {THA}, j)\n"
    t += f"    case 8n+(+j8):\n      vis_any8(j8, lost, z, {args(CV)}, done, rs, sold, {THA}, j)\n"
    t += f"""
# At the end of the loop the update list is empty.
def JE({params(C0)}, st: St) -> Data:
  match st:
    case St{{+z, +done, todo, +sold, +lost}}:
      match todo:
        case Nil{{}}:
          JZ({args(C0)}, lost, z, done, Nil{{}}, sold)
        case Con{{i, r}}:
          Empty

def run_keeps(fuel: Nat, st: St, {params(C0)}, {TH}, +j: {js('st', f='fuel')}) -> JE({args(C0)}, mrun(fuel, ks, gain_of(t), full_of(t), tk, st)):
  match fuel:
    case 0n:
      match st:
        case St{{+z, +done, todo, +sold, +lost}}:
          match todo:
            case Nil{{}}:
              (+mu, +jz) = j
              jz
            case Con{{+i, +rs}}:
              (+mu, +jz) = j
              M.clash({lin('1 <= 0', [('1 + ar + mz <= 0', 'mu')], dict(ar='cf(~any, rs)', mz='cf(~at0, i <> rs)'))})
    case 1n+(+f):
      match st:
        case St{{+z, +done, todo, +sold, +lost}}:
          match todo:
            case Nil{{}}:
              (+mu, +jz) = j
              jz
            case Con{{+i, +rs}}:
              run_keeps(f, mvis(i, z, ks, gain_of(t), full_of(t), tk, done, rs, sold, lost), {args(C0)}, {THA},
                vis_keeps(i, lost, z, {args(CV)}, done, rs, sold, {THA}, j))
"""
    return t

def text():
    return defs() + smelt_line(30) + smelter() + visits()
