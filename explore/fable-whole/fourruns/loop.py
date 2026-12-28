# Part 2f of model/FourRuns.bend: what holds between two visits of the update loop, and that every visit keeps it.
import re
from linarith import lin, le, nat
from belts import K
from line import pack, both, unpack, F1, F2, F3
import lists

CONST = [('t', 'M.Timing'), ('dem', 'Bool'), ('pr0', 'U32'), ('sg0', 'Nat'), ('cc0', 'Nat'), ('ta1', 'Nat'), ('ta2', 'Nat'), ('sz0', 'Nat')]
FLAG = [('vs', 'Nat'), ('v1', 'Nat'), ('v2', 'Nat'), ('v3', 'Nat')]
GHOST = [('cc', 'Nat'), ('sg', 'Nat'), ('t1', 'Nat'), ('t2', 'Nat'), ('dl1', 'Dl'), ('dl2', 'Dl'), ('d3', 'Nat')]
STATE = [('a', 'Nat'), ('s', 'Nat'), ('pr', 'U32'), ('b1', 'Pos'), ('lo1', 'U32'), ('n1', 'Nat'), ('b2', 'Pos'), ('lo2', 'U32'), ('n2', 'Nat'),
         ('b3', 'Pos'), ('lo3', 'U32'), ('n3', 'Nat'), ('done', '+List<Nat>'), ('todo', '+List<Nat>'), ('sold', 'Nat')]
FUEL = [('f', 'Nat')]
TY = dict(CONST + FLAG + GHOST + STATE + FUEL)
TY.update(tn='Nat', n5='Nat', n6='Nat', rs='+List<Nat>', ks='+List<Which>', open='Bool', fire='Bool', c0='Nat', sq='Nat')

TPL = dict(
    s1='Sch40(Nat.add(cc, sg), a, vs, v1, t1, b1, dl1)', l1='Lo(v1, b1, dl1, lo1)', z1='Nz(b1, n1)',
    s2='Sch20(Nat.add(cc, sg), s, vs, v2, t2, b2, dl2)', l2='Lo(v2, b2, dl2, lo2)', z2='Nz(b2, n2)',
    o3='Out3(b3, d3, lo3, cc, vs, v3)', z3='Nz(b3, n3)', ck='Clk(t, cc, pr)',
    sr='SR(vs, t, dem, pr0, sg0, cc0, ta1, ta2, pr, sg, cc, t1, t2)', sl='Sl(t, vs, sz0, cc0, pr0, sold, sz(b3), cc, pr)',
    mu='Le(Nat.add(cf(~any, todo), cf(~at0, todo)), f)', cn='Cn(todo, done, n1, n2, n3)')
CL = [c for c in TPL if c != 'mu']

def sub(text, env):
    return re.sub(r'(?<![.~\w])[a-z][a-z0-9]*\b(?![({.])', lambda g: env.get(g.group(0), g.group(0)), text)

def ty(name, **env):
    return sub(TPL[name], env)

def flags(done):
    return dict(vs='cf(~at0, %s)' % done, v1='cf(~at1, %s)' % done, v2='cf(~at2, %s)' % done, v3='cf(~at3, %s)' % done)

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

# The outlet belt: empty with an open entrance, or one item that leaves before the craft ends.
def Out3(b: Pos, +d3: Nat, +lo: U32, +cc: Nat, +vs: Nat, +vb: Nat) -> Data:
  match b:
    case P0{{}}:
      T.Below(M.gap(), lo)
    case P1{{+p}}:
      M.Both(T.Below(p, M.one()), M.Both(pos(d3, p), {le('d3 + 1 + vb <= cc + vs')}))
    case P2{{p, q}}:
      Empty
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

# Before the smelter's visit nothing of it has changed in this tick; after it, the tick is accounted for:
# sigma falls only on an idle tick with demand, and the feeds' clocks fall only with demand.
def SR(vs: Nat, +t: M.Timing, +dem: Bool, +pr0: U32, +sg0: Nat, +cc0: Nat, +ta1: Nat, +ta2: Nat, +pr: U32, +sg: Nat, +cc: Nat, +t1: Nat, +t2: Nat) -> Data:
  match vs:
    case 0n:
      {both(['{pr0 == pr : U32}', 'Le(sg, sg0)', 'Le(sg0, sg)', 'Le(cc, cc0)', 'Le(ta1, t1)', 'Le(ta2, t2)'])}
    case 1n+k:
      {both([le('od + sg <= w + sg0', None, dict(od='M.ones(dem)', w='M.ones(U32.is_eq(pr, T.pace(t, pr0)))')),
             le('ta1 <= t1 + od', None, dict(od='M.ones(dem)')), le('ta2 <= t2 + od', None, dict(od='M.ones(dem)'))])}

# Under Nominal every counted step of work is a step of the craft clock, and 40 of them are one silicon.
def Sl(t: M.Timing, vs: Nat, +sz0: Nat, +cc0: Nat, +pr0: U32, +sold: Nat, +n: Nat, +cc: Nat, +pr: U32) -> Data:
  match t:
    case M.Float{{}}:
      Unit
    case M.Nominal{{}}:
      match vs:
        case 0n:
          {le('40*sz0 <= 40*sold + 40*n')}
        case 1n+k:
          {le('w + 40*sz0 + cc <= 40*sold + 40*n + cc0', None, dict(w='M.ones(U32.is_eq(pr, T.pace(M.Nominal{}, pr0)))'))}

# A cold smelter (before the power is on) still has allowance.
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
    def I(j, d): return L('%s + 80 + vb <= cn + P*(xn + %d) + 1' % (d, j), [('%s + 80 + vb <= c + P*(x + %d) + 0' % (d, j), 'i%d' % j), (H1, 'h1')])
    def Fq(n): return L('109 + tn <= cn + P*(xn + %d + 1)' % n, [('109 + tu <= c + P*(x + %d + 1)' % n, 'ff'), (H2, 'h2')])
    sig = f'+c: Nat, +x: Nat, +vb: Nat, +tu: Nat, +c2: Nat, +x2: Nat, +tu2: Nat, +h1: {le(H1.replace("P*", S + "*"), None, AT)}, +h2: {le(H2.replace("P*", S + "*"), None, AT)}'
    t = f'''
# The smelter's visit on a line: c + {S} x falls by at most one, and the feed's clock with it.
def smelt{S}(b: Pos, dl: Dl, {sig}, +sch: Sch{S}(c, x, 0n, vb, tu, b, dl)) -> Sch{S}(c2, x2, 1n, vb, tu2, b, dl):
  match b dl:
    case P0{{}} D0{{}}:
      {L('109 + tn <= cn + P*(xn + 0 + 1)', [('109 + tu <= c + P*(x + 0 + 1)', 'sch'), (H2, 'h2')])}
'''
    for n in (1, 2, 3):
        new = {'i%d' % j: I(j, 'def'[j - 1]) for j in range(1, n + 1)}; new['ff'] = Fq(n)
        t += f"    case {BP[n]} {DP[n]}:\n{unpack('sch', FS[n], '      ')}\n      {pack([new.get(x, x) for x in FS[n]])}\n"
    for i in range(4):
        for j in range(4):
            if i != j:
                t += f"    case {BP[i]} {DP[j]}:\n      Empty.absurd(Sch{S}(c2, x2, 1n, vb, tu2, {BV[i]}, {['D0{}', 'D1{d}', 'D2{d, e}', 'D3{d, e, f}'][j]}), sch)\n"
    # no stock: c is at least 40
    HX = 'P*(x + 1) <= 40'
    t += f'''
# A line that cannot feed the next craft from the smelter's stock has c >= 40.
def low{S}(b: Pos, dl: Dl, +c: Nat, +x: Nat, +vb: Nat, +tu: Nat, +hx: {le(HX.replace("P*", S + "*"))}, +sch: Sch{S}(c, x, 0n, vb, tu, b, dl)) -> Le(40n, c):
  match b dl:
    case P0{{}} D0{{}}:
      {L('40 <= c', [('109 + tu <= c + P*(x + 0 + 1)', 'sch'), (HX, 'hx')])}
'''
    for n in (1, 2, 3):
        t += f"    case {BP[n]} {DP[n]}:\n{unpack('sch', FS[n], '      ')}\n      {L('40 <= c', [('d + 80 + vb <= c + P*(x + 1) + 0', 'i1'), (HX, 'hx')])}\n"
    for i in range(4):
        for j in range(4):
            if i != j:
                t += f"    case {BP[i]} {DP[j]}:\n      Empty.absurd(Le(40n, c), sch)\n"
    return t

REST = 'b1, lo1, n1, b2, lo2, n2, lo3, n5, n6, done, sold, False{}'
STEP = 'step_of(t, pr)'
PON = 'M.within(step_of(t, pr))'
POVER = 'M.within((step_of(t, pr) - full_of(t) : U32))'

def smelter():
    # the shared parameters of the smelter lemmas
    SCV = names(CONST) + ['f', 'ks', 'open', 'fire', 'tn', 'a', 's', 'pr', 'b1', 'lo1', 'n1', 'b2', 'lo2', 'n2', 'b3', 'lo3', 'n3', 'n5', 'n6', 'done', 'rs', 'sold'] + names(GHOST)
    F0 = dict(flags('done'), vs='0n', todo='0n <> rs', f='1n+f')
    HYP = [('e0', '{cf(~at0, done) == 0n : Nat}'), ('eo', '{U32.is_le(M.gap(), lo3) == open : Bool}'), ('ep', '{pr0 == pr : U32}'), ('sga', 'Le(sg, sg0)'), ('sgb', 'Le(sg0, sg)'),
           ('ccl', 'Le(cc, cc0)'), ('t1l', 'Le(ta1, t1)'), ('t2l', 'Le(ta2, t2)'), ('p1', 'Le(1n, t1)'), ('p2', 'Le(1n, t2)')]
    CIN = [c for c in CL if c != 'sr'] + ['mu']
    def scp(**env):
        return params(SCV) if not env else ', '.join('+%s: %s' % (n, TY[n]) for n in SCV if n not in env) 
    def hp(**env):
        return ', '.join('+%s: %s' % (n, sub(T_, env)) for n, T_ in HYP) + ', ' + ', '.join('+%s: %s' % (c, ty(c, **dict(F0, **env))) for c in CIN)
    def sca(**env):
        return args(SCV, **env) + ', ' + ', '.join(env.get(n, n) for n, _ in HYP) + ', ' + ', '.join(env.get(c, c) for c in CIN)
    def goal(ov): return js('put0(mdump(fire, %s, ks, open), %s)' % (ov, REST))
    F1_ = dict(flags('done'), vs='1n', done='0n <> done')
    AT = dict(od='M.ones(dem)', sn='dn(dem, sg)', su='up(dem, sg)', t1n='dn(dem, t1)', t2n='dn(dem, t2)', cp='A.pred(cc)',
              ar='cf(~any, rs)', zr='cf(~at0, rs)', v3='cf(~at3, done)')
    def L(g, h, **more): return lin(g, h, dict(AT, **more))
    DNS = [('sg <= sn + od', 'dn_up(dem, sg)'), ('od <= 1', 'T.bit_le(dem)')]
    UPS = [('sg + 1 <= su + od', 'up_ge(dem, sg)'), ('od <= 1', 'T.bit_le(dem)')]
    T1 = ('t1n + od <= t1', 'dn_dn(dem, t1, p1)'); T2 = ('t2n + od <= t2', 'dn_dn(dem, t2, p2)')
    CP = ('cc <= 1 + cp', 'le_succ_pred(cc)')
    def sm(P, x, x2, c2, tu, tu2, h1, h2, sch):
        vb = 'cf(~at%d, done)' % (1 if P == 40 else 2); b = 'b1' if P == 40 else 'b2'; dl = 'dl1' if P == 40 else 'dl2'
        return f'smelt{P}({b}, {dl}, Nat.add(cc, sg), {x}, {vb}, {tu}, {c2}, {x2}, {tu2}, {h1}, {h2}, {sch})'
    srt = [L('ta1 <= t1n + od', [('ta1 <= t1', 't1l'), ('t1 <= t1n + od', 'dn_up(dem, t1)')]), L('ta2 <= t2n + od', [('ta2 <= t2', 't2l'), ('t2 <= t2n + od', 'dn_up(dem, t2)')])]
    MU = L('ar + zr <= f', [('1 + ar + (1 + zr) <= 1 + f', 'mu')])
    CNP = f"cn_pop0({cnargs('rs', 'done')}, cn)"
    WN = 'M.ones(U32.is_eq(x, T.pace(M.Nominal{}, pr0)))'
    putcl = dict(F1_, todo='todo')
    t = f'''
# ---- The smelter's visit ----

def dump0(fire: Bool, +a: Nat, +s: Nat, +pr: U32, +tn: Nat, +b3: Pos, +n3: Nat, +todo: +List<Nat>, +ks: +List<Which>, +open: Bool) ->
    {{mdump(fire, Ov{{a, s, 0n, pr, tn, b3, n3, todo}}, ks, open) == Ov{{a, s, 0n, pr, tn, b3, n3, todo}} : Ov}}:
  match fire:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def o3_up(b: Pos, +d3: Nat, +lo: U32, +cc: Nat, +cc2: Nat, +vb: Nat, +h: Le(cc, Nat.add(cc2, 1n)), +o3: Out3(b, d3, lo, cc, 0n, vb)) -> Out3(b, d3, lo, cc2, 1n, vb):
  match b:
    case P0{{}}:
      o3
    case P1{{+p}}:
      (+ip, +w0) = o3
      (+pp, +dd) = w0
      (ip, (pp, {lin('d3 + 1 + vb <= cc2 + 1', [('d3 + 1 + vb <= cc + 0', 'dd'), ('cc <= cc2 + 1', 'h')])}))
    case P2{{+p, +q}}:
      Empty.absurd(Out3(P2{{p, q}}, d3, lo, cc2, 1n, vb), o3)
    case P3{{+p, +q, +r}}:
      Empty.absurd(Out3(P3{{p, q, r}}, d3, lo, cc2, 1n, vb), o3)

def w_at(+t: M.Timing, -pr0: U32, -pr: U32, +x: U32, ep: {{pr0 == pr : U32}}, h: Le(1n, M.ones(U32.is_eq(x, T.pace(t, pr))))) -> Le(1n, M.ones(U32.is_eq(x, T.pace(t, pr0)))):
  %Equal.sym(U32, pr0, pr, ep) : Le(1n, M.ones(U32.is_eq(x, T.pace(t, _))))
  h

def still_at(-pr0: U32, +pr: U32, ep: {{pr0 == pr : U32}}, h: M.No(U32.is_eq(pr, T.pace(M.Nominal{{}}, pr)))) -> M.No(U32.is_eq(pr, T.pace(M.Nominal{{}}, pr0))):
  %Equal.sym(U32, pr0, pr, ep) : M.No(U32.is_eq(pr, T.pace(M.Nominal{{}}, _)))
  h

def sl_idle(t: M.Timing, +sz0: Nat, +cc0: Nat, +pr0: U32, +sold: Nat, +n: Nat, +cc: Nat, +pr: U32, +ep: {{pr0 == pr : U32}}, +ccl: Le(cc, cc0), +st: Still(t, pr),
  +sl: Sl(t, 0n, sz0, cc0, pr0, sold, n, cc, pr)) -> Sl(t, 1n, sz0, cc0, pr0, sold, n, cc, pr):
  match t:
    case M.Float{{}}:
      Unit{{}}
    case M.Nominal{{}}:
      {lin('w + 40*sz0 + cc <= 40*sold + 40*n + cc0', [('40*sz0 <= 40*sold + 40*n', 'sl'), ('cc <= cc0', 'ccl'),
            ('w <= 0', 'ones_no(U32.is_eq(pr, T.pace(M.Nominal{}, pr0)), still_at(pr0, pr, ep, st))')], dict(w='M.ones(U32.is_eq(pr, T.pace(M.Nominal{}, pr0)))'))}

def sl_on(t: M.Timing, +sz0: Nat, +cc0: Nat, +pr0: U32, +sold: Nat, +n: Nat, +cc: Nat, +pr: U32, +x: U32, +ccl: Le(cc, cc0), +tight: Tight(t, cc),
  +sl: Sl(t, 0n, sz0, cc0, pr0, sold, n, cc, pr)) -> Sl(t, 1n, sz0, cc0, pr0, sold, n, A.pred(cc), x):
  match t:
    case M.Float{{}}:
      Unit{{}}
    case M.Nominal{{}}:
      {lin('w + 40*sz0 + cp <= 40*sold + 40*n + cc0', [('40*sz0 <= 40*sold + 40*n', 'sl'), ('cc <= cc0', 'ccl'),
            ('w <= 1', 'T.bit_le(U32.is_eq(x, T.pace(M.Nominal{}, pr0)))'), ('1 + cp <= cc', 'pred_step(cc, tight)')], dict(w=WN, cp='A.pred(cc)'))}

def sl_over(t: M.Timing, +sz0: Nat, +cc0: Nat, +pr0: U32, +sold: Nat, +cc: Nat, +pr: U32, +x: U32,
  +sl: Sl(t, 0n, sz0, cc0, pr0, sold, 0n, cc, pr)) -> Sl(t, 1n, sz0, cc0, pr0, sold, 1n, 39n, x):
  match t:
    case M.Float{{}}:
      Unit{{}}
    case M.Nominal{{}}:
      {lin('w + 40*sz0 + 39 <= 40*sold + 40*1 + cc0', [('40*sz0 <= 40*sold + 40*0', 'sl'), ('w <= 1', 'T.bit_le(U32.is_eq(x, T.pace(M.Nominal{}, pr0)))')], dict(w=WN))}

def mu_wake(woke: Bool, +rs: +List<Nat>, +f: Nat, +mu: Le(Nat.add(cf(~any, 0n <> rs), cf(~at0, 0n <> rs)), 1n+f)) ->
    Le(Nat.add(cf(~any, M.wake(woke, 3n, rs)), cf(~at0, M.wake(woke, 3n, rs))), f):
  match woke:
    case True{{}}:
      %Equal.sym(Nat, cf(~any, List.append(&2, Nat, rs, [3n])), Nat.add(cf(~any, rs), 1n), cf_app(~any, rs, [3n])) : Le(Nat.add(_, cf(~at0, List.append(&2, Nat, rs, [3n]))), f)
      %Equal.sym(Nat, cf(~at0, List.append(&2, Nat, rs, [3n])), Nat.add(cf(~at0, rs), 0n), cf_app(~at0, rs, [3n])) : Le(Nat.add(Nat.add(cf(~any, rs), 1n), _), f)
      {L('ar + 1 + (zr + 0) <= f', [('1 + ar + (1 + zr) <= 1 + f', 'mu')])}
    case False{{}}:
      {MU}

def low_pos(+cc: Nat, +sg: Nat, +h: Le(40n, Nat.add(cc, sg)), +k: Le(cc, 39n)) -> Le(1n, sg):
  {lin('1 <= sg', [('40 <= cc + sg', 'h'), ('cc <= 39', 'k')])}

# The smelter put back with its new cell: the invariant with the smelter visited.
def sm_put(fire: Bool, {params(names(CONST) + ['f', 'ks', 'open', 'tn', 'a', 's', 'pr', 'b1', 'lo1', 'n1', 'b2', 'lo2', 'n2', 'b3', 'lo3', 'n3', 'n5', 'n6', 'done', 'todo', 'sold'] + names(GHOST))},
  +e0: {{cf(~at0, done) == 0n : Nat}}, {', '.join('+%s: %s' % (c, ty(c, **putcl)) for c in CL + ['mu'])}) -> {js('put0(mdump(fire, Ov{a, s, 0n, pr, tn, b3, n3, todo}, ks, open), %s)' % REST)}:
  match fire:
    case True{{}}:
      %Equal.sym(Nat, cf(~at0, done), 0n, e0) : M.Both({ty('mu')}, {jg(**dict(flags('done'), vs='1n+_', done='0n <> done'))})
      (mu, {pack(names(GHOST) + [pack(CL)])})
    case False{{}}:
      %Equal.sym(Nat, cf(~at0, done), 0n, e0) : M.Both({ty('mu')}, {jg(**dict(flags('done'), vs='1n+_', done='0n <> done'))})
      (mu, {pack(names(GHOST) + [pack(CL)])})

# An idle tick: nothing changes; with demand it costs one of the allowance.
def sm_idle({scp()}, {hp()}, +pos: Le(1n, sg)) -> {goal('Ov{a, s, 0n, pr, tn, b3, n3, rs}')}:
  sm_put(fire, {args(names(CONST) + ['f', 'ks', 'open', 'tn', 'a', 's', 'pr', 'b1', 'lo1', 'n1', 'b2', 'lo2', 'n2', 'b3', 'lo3', 'n3', 'n5', 'n6', 'done', 'rs', 'sold'])},
    cc, dn(dem, sg), dn(dem, t1), dn(dem, t2), dl1, dl2, d3, e0,
    {sm(40, 'a', 'a', 'Nat.add(cc, dn(dem, sg))', 't1', 'dn(dem, t1)', L('cc + sg + 40*a <= cc + sn + 40*a + 1', DNS), L('cc + sg + 40*a + t1n <= cc + sn + 40*a + t1', DNS + [T1]), 's1')}, l1, z1,
    {sm(20, 's', 's', 'Nat.add(cc, dn(dem, sg))', 't2', 'dn(dem, t2)', L('cc + sg + 20*s <= cc + sn + 20*s + 1', DNS), L('cc + sg + 20*s + t2n <= cc + sn + 20*s + t2', DNS + [T2]), 's2')}, l2, z2,
    o3_up(b3, d3, lo3, cc, cc, cf(~at3, done), {L('cc <= cc + 1', [])}, o3), z3, ck,
    ({L('od + sn <= w + sg0', [('sn + od <= sg', 'dn_dn(dem, sg, pos)'), ('sg <= sg0', 'sga')], w='M.ones(U32.is_eq(pr, T.pace(t, pr0)))')}, ({srt[0]}, {srt[1]})),
    sl_idle(t, sz0, cc0, pr0, sold, sz(b3), cc, pr, ep, ccl, clk_still(t, cc, pr, ck), sl),
    {CNP}, {MU})

def sm_on2({scp()}, {hp()}, +on: On(t, cc, pr)) -> {goal('Ov{a, s, 0n, %s, tn, b3, n3, rs}' % PON)}:
  (+ck2, +w0) = on
  (+pe, +tight) = w0
  sm_put(fire, {args(names(CONST) + ['f', 'ks', 'open', 'tn', 'a', 's', 'pr', 'b1', 'lo1', 'n1', 'b2', 'lo2', 'n2', 'b3', 'lo3', 'n3', 'n5', 'n6', 'done', 'rs', 'sold'], pr=PON)},
    A.pred(cc), up(dem, sg), dn(dem, t1), dn(dem, t2), dl1, dl2, d3, e0,
    {sm(40, 'a', 'a', 'Nat.add(A.pred(cc), up(dem, sg))', 't1', 'dn(dem, t1)', L('cc + sg + 40*a <= cp + su + 40*a + 1', UPS + [CP]), L('cc + sg + 40*a + t1n <= cp + su + 40*a + t1', UPS + [CP, T1]), 's1')}, l1, z1,
    {sm(20, 's', 's', 'Nat.add(A.pred(cc), up(dem, sg))', 't2', 'dn(dem, t2)', L('cc + sg + 20*s <= cp + su + 20*s + 1', UPS + [CP]), L('cc + sg + 20*s + t2n <= cp + su + 20*s + t2', UPS + [CP, T2]), 's2')}, l2, z2,
    o3_up(b3, d3, lo3, cc, A.pred(cc), cf(~at3, done), {L('cc <= cp + 1', [CP])}, o3), z3, ck2,
    ({L('od + su <= w + sg0', [('su + od <= sg + 1', 'up_le(dem, sg)'), ('sg <= sg0', 'sga'), ('1 <= w', 'w_at(t, pr0, pr, %s, ep, w_one(t, pr, %s, pe))' % (PON, PON))], w='M.ones(U32.is_eq(%s, T.pace(t, pr0)))' % PON)}, ({srt[0]}, {srt[1]})),
    sl_on(t, sz0, cc0, pr0, sold, sz(b3), cc, pr, {PON}, ccl, tight, sl),
    {CNP}, {MU})

# A step of work that does not end the craft.
def sm_on({scp()}, {hp()}, +e: M.Yes(U32.is_lt({STEP}, full_of(t)))) -> {goal('Ov{a, s, 0n, %s, tn, b3, n3, rs}' % PON)}:
  sm_on2({sca()}, clk_on(t, cc, pr, ck, e))
'''
    # the craft ends
    OV = dict(a='1n+c0', s='2n+sq')
    def goal_over(x, b3='b3', open_='open'):
        return js('put0(mdump(fire, mcrafted(%s, c0, sq, 0n, %s, tn, %s, n3, rs), ks, %s), %s)' % (x, POVER, b3, open_, REST))
    P0E = dict(OV, b3='P0{}', open='True{}')
    scv_over = [v for v in SCV if v not in ('a', 's')] ; scv_over.insert(scv_over.index('pr'), 'c0'); scv_over.insert(scv_over.index('pr'), 'sq')
    def scp_o(skip=()): return ', '.join('+%s: %s' % (n, TY[n]) for n in scv_over if n not in skip)
    def sca_o(skip=(), **env): return args([v for v in scv_over if v not in skip], **env) + ', ' + ', '.join(env.get(n, n) for n, _ in HYP) + ', ' + ', '.join(env.get(c, c) for c in CIN)
    CZ = ('cc <= 0', 'A.le_of_eq(cc, 0n, ez)')
    NEWTODO = 'M.wake(Nat.is_eq(n3, 60n), 3n, rs)'
    t += f'''
def sm_craft(xm: Maybe<&2, Nat>, {scp_o(('b3', 'open'))}, {hp(**P0E)}, +hs: M.Yes(is_some(xm)), +ez: {{cc == 0n : Nat}}, +ck2: Clk(t, 39n, {POVER}), +pe: {{T.pace(t, pr) == {POVER} : U32}}) ->
    {goal_over('xm', 'P0{}', 'True{}')}:
  match xm:
    case None{{}}:
      Empty.absurd({goal_over('None{}', 'P0{}', 'True{}')}, M.clash(hs))
    case Some{{+k}}:
      sm_put(fire, {args(names(CONST) + ['f', 'ks', 'open', 'tn', 'a', 's', 'pr', 'b1', 'lo1', 'n1', 'b2', 'lo2', 'n2', 'b3', 'lo3', 'n3', 'n5', 'n6', 'done', 'rs', 'sold'], open='True{}', tn='1n+k', a='c0', s='sq', pr=POVER, b3='P1{0}', n3='0n', rs=NEWTODO)},
        39n, up(dem, sg), dn(dem, t1), dn(dem, t2), dl1, dl2, 29n, e0,
        {sm(40, '1n+c0', 'c0', 'Nat.add(39n, up(dem, sg))', 't1', 'dn(dem, t1)', L('cc + sg + 40*(1 + c0) <= 39 + su + 40*c0 + 1', UPS + [CZ]), L('cc + sg + 40*(1 + c0) + t1n <= 39 + su + 40*c0 + t1', UPS + [CZ, T1]), 's1')}, l1, z1,
        {sm(20, '2n+sq', 'sq', 'Nat.add(39n, up(dem, sg))', 't2', 'dn(dem, t2)', L('cc + sg + 20*(2 + sq) <= 39 + su + 20*sq + 1', UPS + [CZ]), L('cc + sg + 20*(2 + sq) + t2n <= 39 + su + 20*sq + t2', UPS + [CZ, T2]), 's2')}, l2, z2,
        ({K('T.Below(0, M.one())')}, (pos_new(), {L('29 + 1 + v3 <= 39 + 1', [('v3 <= 1', 'cn_v3(%s, cn)' % cnargs('0n <> rs', 'done'))])})), {{==}}, ck2,
        ({L('od + su <= w + sg0', [('su + od <= sg + 1', 'up_le(dem, sg)'), ('sg <= sg0', 'sga'), ('1 <= w', 'w_at(t, pr0, pr, %s, ep, w_one(t, pr, %s, pe))' % (POVER, POVER))], w='M.ones(U32.is_eq(%s, T.pace(t, pr0)))' % POVER)}, ({srt[0]}, {srt[1]})),
        sl_over(t, sz0, cc0, pr0, sold, cc, pr, {POVER}, sl),
        cn_push3(Nat.is_eq(n3, 60n), rs, 0n <> done, n3, n1, n2, {{==}}, {CNP}), mu_wake(Nat.is_eq(n3, 60n), rs, f, mu))

# The craft ends only with the outlet belt empty and its entrance open.
def sm_over3(b3: Pos, open: Bool, {scp_o(('b3', 'open'))}, {hp(**OV)}, +h3: M.Yes(has3(ks)), +ez: {{cc == 0n : Nat}}, +ck2: Clk(t, 39n, {POVER}), +pe: {{T.pace(t, pr) == {POVER} : U32}}) ->
    {goal_over('mscan(ks, tn, can3(open, b3))')}:
  match b3:
    case P0{{}}:
      match open:
        case True{{}}:
          sm_craft(mscan(ks, tn, True{{}}), {sca_o(('b3', 'open'))}, scan_some(ks, tn, h3), ez, ck2, pe)
        case False{{}}:
          Empty.absurd({goal_over('mscan(ks, tn, can3(False{}, P0{}))', 'P0{}', 'False{}')}, yes_no(U32.is_le(M.gap(), lo3), o3, eo))
    case P1{{+p}}:
      (+ip, +w0) = o3
      (+pp, +dd) = w0
      Empty.absurd({goal_over('mscan(ks, tn, can3(open, P1{p}))', 'P1{p}')}, M.clash({L('1 <= 0', [('d3 + 1 + v3 <= cc + 0', 'dd'), CZ])}))
    case P2{{+p, +q}}:
      Empty.absurd({goal_over('mscan(ks, tn, can3(open, P2{p, q}))', 'P2{p, q}')}, o3)
    case P3{{+p, +q, +r}}:
      Empty.absurd({goal_over('mscan(ks, tn, can3(open, P3{p, q, r}))', 'P3{p, q, r}')}, o3)

def sm_over2({scp_o()}, {hp(**OV)}, +h3: M.Yes(has3(ks)), +ov: Over(t, cc, pr)) -> {goal_over('mscan(ks, tn, can3(open, b3))')}:
  (+ez, +w0) = ov
  (+ck2, +pe) = w0
  sm_over3(b3, open, {sca_o(('b3', 'open'))}, h3, ez, ck2, pe)

def sm_heat(unf: Bool, {scp_o()}, {hp(**OV)}, +h3: M.Yes(has3(ks)), +eu: {{U32.is_lt({STEP}, full_of(t)) == unf : Bool}}) ->
    {js('put0(mdump(fire, mheat(unf, c0, sq, 0n, %s, full_of(t), tn, ks, open, b3, n3, rs), ks, open), %s)' % (STEP, REST))}:
  match unf:
    case True{{}}:
      sm_on({sca(**OV)}, eu)
    case False{{}}:
      sm_over2({sca_o()}, h3, clk_over(t, cc, pr, ck, eu))

# The smelter's update keeps the invariant, for every state of its stock.
def sm_core(rd: Bool, a: Nat, s: Nat, {scp(a=1, s=1)}, {hp()}, +h3: M.Yes(has3(ks)), +cold: Cold(rd, sg)) ->
    {js('put0(mdump(fire, mcook(rd, a, s, 0n, pr, tn, gain_of(t), full_of(t), ks, open, b3, n3, rs), ks, open), %s)' % REST)}:
  match rd:
    case False{{}}:
      sm_idle({sca()}, cold)
    case True{{}}:
      match a:
        case 0n:
          sm_idle({sca(a='0n')}, low_pos(cc, sg, low40(b1, dl1, Nat.add(cc, sg), 0n, cf(~at1, done), t1, {K('Le(Nat.mul(40n, Nat.add(0n, 1n)), 40n)')}, s1), clk_le(t, cc, pr, ck)))
        case 1n+(+c0):
          match s:
            case 0n:
              sm_idle({sca(a='1n+c0', s='0n')}, low_pos(cc, sg, low20(b2, dl2, Nat.add(cc, sg), 0n, cf(~at2, done), t2, {K('Le(Nat.mul(20n, Nat.add(0n, 1n)), 40n)')}, s2), clk_le(t, cc, pr, ck)))
            case 1n+(+s1n):
              match s1n:
                case 0n:
                  sm_idle({sca(a='1n+c0', s='1n')}, low_pos(cc, sg, low20(b2, dl2, Nat.add(cc, sg), 1n, cf(~at2, done), t2, {K('Le(Nat.mul(20n, Nat.add(1n, 1n)), 40n)')}, s2), clk_le(t, cc, pr, ck)))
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

# A sold silicon is worth 40 steps of work.
def sl_sell(t: M.Timing, vs: Nat, +sz0: Nat, +cc0: Nat, +pr0: U32, +sold: Nat, +cc: Nat, +pr: U32, +sl: Sl(t, vs, sz0, cc0, pr0, sold, 1n, cc, pr)) -> Sl(t, vs, sz0, cc0, pr0, 1n+sold, 0n, cc, pr):
  match t:
    case M.Float{{}}:
      Unit{{}}
    case M.Nominal{{}}:
      match vs:
        case 0n:
          {lin('40*sz0 <= 40*(1 + sold) + 40*0', [('40*sz0 <= 40*sold + 40*1', 'sl')])}
        case 1n+k:
          {lin('w + 40*sz0 + cc <= 40*(1 + sold) + 40*0 + cc0', [('w + 40*sz0 + cc <= 40*sold + 40*1 + cc0', 'sl')], dict(w='M.ones(U32.is_eq(pr, T.pace(M.Nominal{}, pr0)))'))}
"""
    for fl in names(FLAG):
        rest_ = [v for v in JNV if v != fl]
        t += f"""
def jn_at_{fl}(+x: Nat, {params(rest_)}, +e: {{x == 0n : Nat}}, +j: {jn(**{fl: 'x'})}) -> {jn(**{fl: '0n'})}:
  %e : {jn(**{fl: '_'})}
  j
"""
    for P in (40, 20):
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
    P = 40 if k == 1 else 20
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
    LEAD = 'M.lead(p, speed(), M.one())'
    slt = 'Sl(t, cf(~at0, done), sz0, cc0, pr0, sold, 1n, cc, pr)'
    cl_end = ', '.join('+%s: %s' % (c, slt if c == 'sl' else ty(c, **in_env)) for c in CL if c not in ('o3', 'z3'))
    t = f"""
# ---- The outlet belt ----

def v3_end(end: Bool, {params(vp)}, +q: U32, {params(GH)}, +e3: {{cf(~at3, done) == 0n : Nat}}, +ee: {{U32.is_le(M.one(), q) == end : Bool}}, +iq: T.Below(q, M.one()), +pq: pos(A.pred(d3), q),
  +dd: {le('d3 + 1 + 0 <= cc + vs', None, LAT)}, +mu: {mut}, {cl_end}) -> {js(put % 'e1(end, sold, q)')}:
  match end:
    case False{{}}:
{result(3, True, dict(b3='P1{q}', lo3='q', n3='0n'), dict(d3='A.pred(d3)'), dict(o3='(iq, (pq, %s))' % lin('dp + 1 + 1 <= cc + vs', [('d3 + 1 + 0 <= cc + vs', 'dd'), ('1 + dp <= d3', 'not_end(d3, q, iq, ee, pq)')], LAT),
                                 z3='{==}', cn='cn_stay3(%s, cn)' % cnargs('rs', 'done')), MUK(3))}
    case True{{}}:
{result(3, True, dict(b3='P0{}', lo3='M.one()', n3='0n', sold='1n+sold'), {}, dict(o3=G1(), z3='{==}', sl='sl_sell(t, cf(~at0, done), sz0, cc0, pr0, sold, cc, pr, sl)', cn='cn_stay3(%s, cn)' % cnargs('rs', 'done')), MUK(3))}

def v3_nap(gone: Bool, {params(vp)}, {params(GH)}, +e3: {{cf(~at3, done) == 0n : Nat}}, +eg: {{Nat.is_eq(nap(n3), 60n) == gone : Bool}}, +mu: {mut},
  {clp((), **dict(in_env, b3='P0{}'))}) -> {js('rest(gone, %s, 3n, done, rs, sold, False{})' % Zc(**st_nap))}:
  match gone:
    case True{{}}:
{result(3, False, st_nap, {}, dict(o3=G1(), z3='nap_le(n3, z3)', cn='cn_swap(rs, done, n1, n2, nap(n3), cn_gonez3(rs, done, n1, n2, n3, eg, cn))'), 'mu_gone(rs, f, %s)' % MUK(3), todo='M.swap(rs)')}
    case False{{}}:
{result(3, True, st_nap, {}, dict(o3=G1(), z3='nap_le(n3, z3)', cn='cn_stayz3(rs, done, n1, n2, n3, eg, cn)'), MUK(3))}

def v3_at(b3: Pos, {params(vp)}, {params(GH)}, +e3: {{cf(~at3, done) == 0n : Nat}}, +mu: {mut}, +jn: {jn(**in_env)}) -> {js('vis3(%s, done, rs, sold, False{})' % Zc())}:
  match b3:
    case P0{{}}:
{uncl('jn', '      ')}
      v3_nap(Nat.is_eq(nap(n3), 60n), {args(vp)}, {', '.join(GH)}, e3, {{==}}, mu, {', '.join(CL)})
    case P1{{+p}}:
{uncl('jn', '      ', dict(o3=['(+ip, +x0) = o3', '(+pp, +dd) = x0']))}
      v3_end(U32.is_le(M.one(), {LEAD}), {args(vp)}, {LEAD}, {', '.join(GH)}, e3, {{==}}, in_belt({LEAD}, M.lead_ok(p, speed(), M.one())),
        lead_far(p, A.pred(d3), ip, pos_mono(d3, 1n+A.pred(d3), p, ip, le_succ_pred(d3), pp)), dd, mu, {', '.join(c for c in CL if c not in ('o3', 'z3'))})
    case P2{{+p, +q}}:
{uncl('jn', '      ')}
      Empty.absurd({js('vis3(%s, done, rs, sold, False{})' % Zc(b3='P2{p, q}'))}, o3)
    case P3{{+p, +q, +r}}:
{uncl('jn', '      ')}
      Empty.absurd({js('vis3(%s, done, rs, sold, False{})' % Zc(b3='P3{p, q, r}'))}, o3)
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
{uncl('jn', '  ', dict(sr=['(+ep, +x0) = sr', '(+sga, +x1) = x0', '(+sgb, +x2) = x1', '(+ccl, +x3) = x2', '(+t1l, +t2l) = x3']))}
  sm_core(ready(tk, 0n), a, s, {args(scv, open='U32.is_le(M.gap(), lo3)', fire='B.fire_of(tk)')}, e0, {{==}}, ep, sga, sgb, ccl, t1l, t2l,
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
    return defs() + smelt_line(40) + smelt_line(20) + smelter() + visits()
