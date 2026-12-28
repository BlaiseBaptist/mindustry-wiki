# Part 2d of model/FourRuns.bend: the feed of an inlet belt keeps the schedule and the backlog clause K.
from linarith import lin, le, nat
from belts import K
from line import F1, F2, F3, unpack, pack, both
from lists import NUMS

BP = ['P0{}', 'P1{+p}', 'P2{+p, +q}', 'P3{+p, +q, +r}']
BV = ['P0{}', 'P1{p}', 'P2{p, q}', 'P3{p, q, r}']
DP = ['D0{}', 'D1{+d}', 'D2{+d, +e}', 'D3{+d, +e, +f}']
DV = ['D0{}', 'D1{d}', 'D2{d, e}', 'D3{d, e, f}']
FS = ['~at0', '~at1', '~at2', '~at3', '~big', '~any']

def cn_args(todo, done, n1, n2, n3, z=None):
    """The fifteen arguments of CnN behind Cn(todo, done, n1, n2, n3); z overrides the three sleep numbers."""
    zs = z or ['zz(%s)' % n for n in (n1, n2, n3)]
    return ['cf(%s, %s)' % (f, todo) for f in FS] + ['cf(%s, %s)' % (f, done) for f in FS] + zs

def unpack_p(src, names, ta, tb, ind):
    """Like unpack, but the last pair is taken apart with T.first and T.second (its second part is a record)."""
    out = []; cur = src
    for i, n in enumerate(names[:-2]):
        nxt = 'w%d' % i
        out.append('%s(+%s, +%s) = %s' % (ind, n, nxt, cur)); cur = nxt
    out.append('%s+%s = {T.first(%s, %s, %s) : %s}' % (ind, names[-2], ta, tb, cur, ta))
    out.append('%s+%s = {T.second(%s, %s, %s) : %s}' % (ind, names[-1], ta, tb, cur, tb))
    return '\n'.join(out)

def common():
    t = '''
# ---- Feeds ----

def mn(+a: Nat, +b: Nat) -> Nat:
  pk(Nat.is_le(a, b), a, b)

def mn_le_l.if(c: Bool, +a: Nat, +b: Nat, e: {Nat.is_le(a, b) == c : Bool}) -> Le(pk(c, a, b), a):
  match c:
    case True{}:
      A.le_refl(a)
    case False{}:
      A.lt_le(b, a, A.lt_of_le_false(a, b, e))

def mn_le_l(+a: Nat, +b: Nat) -> Le(mn(a, b), a):
  mn_le_l.if(Nat.is_le(a, b), a, b, {==})

def mn_le_r.if(c: Bool, +a: Nat, +b: Nat, e: {Nat.is_le(a, b) == c : Bool}) -> Le(pk(c, a, b), b):
  match c:
    case True{}:
      e
    case False{}:
      A.le_refl(b)

def mn_le_r(+a: Nat, +b: Nat) -> Le(mn(a, b), b):
  mn_le_r.if(Nat.is_le(a, b), a, b, {==})

def le_mn.if(c: Bool, -x: Nat, -a: Nat, -b: Nat, ha: Le(x, a), hb: Le(x, b)) -> Le(x, pk(c, a, b)):
  match c:
    case True{}:
      ha
    case False{}:
      hb

def le_mn(-x: Nat, +a: Nat, +b: Nat, ha: Le(x, a), hb: Le(x, b)) -> Le(x, mn(a, b)):
  le_mn.if(Nat.is_le(a, b), x, a, b, ha, hb)

def pos_mn.if(c: Bool, -d: Nat, -k: Nat, -p: U32, hd: pos(d, p), hk: pos(k, p)) -> pos(pk(c, d, k), p):
  match c:
    case True{}:
      hd
    case False{}:
      hk

def pos_mn(+d: Nat, +k: Nat, -p: U32, hd: pos(d, p), hk: pos(k, p)) -> pos(mn(d, k), p):
  pos_mn.if(Nat.is_le(d, k), d, k, p, hd, hk)

def pk_succ(c: Bool, -x: Nat, -y: Nat) -> {1n+pk(c, x, y) == pk(c, 1n+x, 1n+y) : Nat}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def min_eq(a: Nat, b: Nat) -> {Nat.min(a, b) == pk(Nat.is_le(a, b), a, b) : Nat}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+q:
      {==}
    case 1n+p 0n:
      {==}
    case 1n+(+p) 1n+(+q):
      %Equal.sym(Nat, Nat.min(p, q), pk(Nat.is_le(p, q), p, q), min_eq(p, q)) : {1n+_ == pk(Nat.is_le(p, q), 1n+p, 1n+q) : Nat}
      pk_succ(Nat.is_le(p, q), p, q)

def min_le_l(+a: Nat, +b: Nat) -> Le(Nat.min(a, b), a):
  %Equal.sym(Nat, Nat.min(a, b), pk(Nat.is_le(a, b), a, b), min_eq(a, b)) : Le(_, a)
  mn_le_l(a, b)

def and_no(a: Bool, b: Bool, e: M.No(a && b), hb: M.Yes(b)) -> M.No(a):
  match a:
    case True{}:
      Empty.absurd(M.No(True{}), yes_no(b, hb, e))
    case False{}:
      {==}

def ones_yes(b: Bool, e: M.Yes(b)) -> Le(1n, M.ones(b)):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Le(1n, 0n), M.clash(e))

def ones_no(b: Bool, e: M.No(b)) -> Le(M.ones(b), 0n):
  match b:
    case True{}:
      Empty.absurd(Le(1n, 0n), yes_no(True{}, {==}, e))
    case False{}:
      {==}

# A feed that is held back keeps at least one tick of slack.
def one_up(tu: Nat) -> Nat:
  match tu:
    case 0n:
      1n
    case 1n+j:
      1n+j

def one_up_pos(tu: Nat) -> Le(1n, one_up(tu)):
  match tu:
    case 0n:
      {==}
    case 1n+j:
      A.zero_le(j)

# An open entrance: every deadline is at most 18.
def cut(dl: Dl) -> Dl:
  match dl:
    case D0{}:
      D0{}
    case D1{+d}:
      D1{mn(d, 18n)}
    case D2{+d, +e}:
      D2{mn(d, 18n), mn(e, 18n)}
    case D3{+d, +e, +f}:
      D3{mn(d, 18n), mn(e, 18n), mn(f, 18n)}

def snoc29(dl: Dl) -> Dl:
  match dl:
    case D0{}:
      D1{29n}
    case D1{d}:
      D2{d, 29n}
    case D2{d, e}:
      D3{d, e, 29n}
    case D3{d, e, f}:
      D3{d, e, f}

def Last29(dl: Dl) -> Data:
  match dl:
    case D0{}:
      Unit
    case D1{d}:
      Le(d, 29n)
    case D2{d, e}:
      Le(e, 29n)
    case D3{d, e, f}:
      Le(f, 29n)

# A belt with items is awake; no belt naps past 60.
def Nz(b: Pos, +n: Nat) -> Data:
  match b:
    case P0{}:
      Le(n, 60n)
    case P1{p}:
      {n == 0n : Nat}
    case P2{p, q}:
      {n == 0n : Nat}
    case P3{p, q, r}:
      {n == 0n : Nat}

def nz_pushed(b: Pos) -> Nz(pushed(b), 0n):
  match b:
    case P0{}:
      {==}
    case P1{p}:
      {==}
    case P2{p, q}:
      {==}
    case P3{p, q, r}:
      {==}

def go_shut(rounds: Nat, +k: Nat, +open: Bool, +unit: Nat, +level: Nat, +count: Nat, +b: Pos, +n: Nat, +todo: +List<Nat>, +e: M.No(can3(open, b))) ->
    {mfill.go(rounds, k, open, unit, Fd{level, count, b, n, todo}) == Fd{level, count, b, n, todo} : Fd}:
  match rounds:
    case 0n:
      {==}
    case 1n+p:
      %Equal.sym(Bool, can3(open, b), False{}, e) : {mfill.go(p, k, open, unit, mfed(Nat.is_le(unit, level) && _, k, level, unit, count, b, n, todo)) == Fd{level, count, b, n, todo} : Fd}
      %Equal.sym(Bool, Nat.is_le(unit, level) && False{}, False{}, and_false(Nat.is_le(unit, level))) : {mfill.go(p, k, open, unit, mfed(_, k, level, unit, count, b, n, todo)) == Fd{level, count, b, n, todo} : Fd}
      go_shut(p, k, open, unit, level, count, b, n, todo, e)
'''
    # a push onto belt k wakes it
    for k in (1, 2, 3):
        slot = lambda v: {1: [v, 'na', 'nb'], 2: ['na', v, 'nb'], 3: ['na', 'nb', v]}[k]
        app = 'List.append(&2, Nat, todo, [%dn])' % k
        hit = [0, 0, 0, 0, 0, 1]; hit[k] = 1
        zs = slot('n'); zargs = ['zz(%s)' % v for v in zs]
        rew = ''
        for i, f in enumerate(FS):
            a = ['Nat.add(cf(%s, todo), %dn)' % (FS[j], hit[j]) for j in range(i)] + ['_'] + ['cf(%s, %s)' % (FS[j], app) for j in range(i + 1, 6)]
            a += ['cf(%s, done)' % g for g in FS] + ['zz(%s)' % v for v in slot('0n')]
            rew += '      %%Equal.sym(Nat, cf(%s, %s), Nat.add(cf(%s, todo), %dn), cf_app(%s, todo, [%dn])) : CnN(%s)\n' % (f, app, f, hit[i], f, k, ', '.join(a))
        hole = cn_args('todo', 'done', *slot('n'))
        hole[11 + k] = 'M.ones(_)'
        t += f'''
def cn_push{k}(woke: Bool, +todo: +List<Nat>, +done: +List<Nat>, +n: Nat, +na: Nat, +nb: Nat, +e: {{Nat.is_eq(n, 60n) == woke : Bool}},
  +cn: Cn(todo, done, {', '.join(slot('n'))})) -> Cn(M.wake(woke, {k}n, todo), done, {', '.join(slot('0n'))}):
  match woke:
    case True{{}}:
{rew}      cn_wake{k}({', '.join(cn_args('todo', 'done', *slot('n')))}, ones_yes(Nat.is_eq(n, 60n), e), cn)
    case False{{}}:
      %e : CnN({', '.join(hole)})
      cn
'''
    return t

def feed(P, k):
    S = str(P); Pn = S + 'n'; Kn = '%dn' % k
    AT = dict(mu='Nat.mul(md, u)', ru='Nat.mul(rho, u)', mL='Nat.mul(md, level)', mt='Nat.mul(Nat.mul(md, u), tu)',
              rr='Nat.mul(r, u)', ku='Nat.mul(kd, u)', mnum='Nat.mul(md, num)', X1='Nat.mul(Nat.add(r, kd), u)', X2='Nat.mul(md, Nat.add(num, level))',
              L1='Nat.sub(level, u)', mL1='Nat.mul(md, Nat.sub(level, u))', X='Nat.mul(md, Nat.add(u, Nat.sub(level, u)))',
              Y='Nat.mul(Nat.mul(md, u), Nat.add(%s, tu))' % Pn, muP='Nat.mul(Nat.mul(md, u), %s)' % Pn,
              X5='Nat.mul(md, Nat.mul(5n, u))', S2='Nat.mul(Nat.add(md, md), u)', D='Nat.mul(md, Nat.add(u, u))',
              m0='Nat.mul(Nat.mul(md, u), 0n)', m1='Nat.mul(Nat.mul(md, u), 1n)', lm='Nat.mul(level, md)', XS='Nat.mul(md, 1n+level)',
              dm='mn(d, 18n)', em='mn(e, 18n)', fm='mn(f, 18n)', cu='Nat.mul(count, u)', mnl='Nat.min(level, Nat.mul(5n, u))')
    import re
    PS = lambda e: re.sub(r'\bP\b', S, e)
    def L(goal, hyps): return lin(PS(goal), [(PS(h), p) for h, p in hyps], AT)
    def N(e): return nat(PS(e), AT)
    Sch = lambda tu, b, dl: f'Sch{S}(c, x, 0n, 0n, {tu}, {b}, {dl})'
    Kt = lambda rho, level, tu: f'K{S}(md, u, {rho}, {level}, {tu})'
    I = lambda j, d: 'I%s(c, x, %sn, %s, 0n, 0n)' % (S, j, d)
    IN = lambda p: 'T.Below(%s, M.one())' % p
    IT = lambda j, d: '%s + 80 + 0 <= c + P*(x + %d) + 0' % (d, j)
    FT = lambda n, tu: '109 + %s <= c + P*(x + %d + 1)' % (tu, n)
    KT = 'P*mu + ru <= P*mL + mt'
    slot = lambda v: {1: [v, 'na', 'nb'], 2: ['na', v, 'nb']}[k]
    CONST = 'c, x, md, u, rho, tot, done, na, nb'
    CONSTP = '+c: Nat, +x: Nat, +md: Nat, +u: Nat, +rho: Nat, +tot: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat'
    IN0 = K('T.Below(0, M.one())')
    t = f'''
# ---- The feed of belt {k} (period {S}) ----

# The backlog covers the time to the next release: {S} md unit + rho unit <= {S} md level + md unit tu.
def K{S}(+md: Nat, +u: Nat, +rho: Nat, +level: Nat, +tu: Nat) -> Data:
  {le(KT.replace('P*', S + '*'), None, AT)}

def k_cast{S}(+md: Nat, +u: Nat, +rho: Nat, -a: Nat, -b: Nat, +tu: Nat, e: {{a == b : Nat}}, k: {Kt('rho', 'a', 'tu')}) -> {Kt('rho', 'b', 'tu')}:
  %e : {Kt('rho', '_', 'tu')}
  k

# A tick's supply is at least a tick's demand.
def k_supply{S}(+md: Nat, +u: Nat, +r: Nat, +kd: Nat, +num: Nat, +level: Nat, +tu: Nat, +k: {Kt('r', 'level', 'tu')},
  +sup: Le(Nat.mul(kd, u), Nat.mul({Pn}, Nat.mul(md, num)))) -> {Kt('Nat.add(r, kd)', 'Nat.add(num, level)', 'tu')}:
  {L('P*mu + X1 <= P*X2 + mt', [('P*mu + rr <= P*mL + mt', 'k'), ('ku <= P*mnum', 'sup'),
      ('X1 <= rr + ku', 'A.le_of_eq(%s, %s, A.add_mul(r, kd, u))' % (AT['X1'], N('rr + ku'))),
      ('P*(mnum + mL) <= P*X2', 'A.mul_le_mul_l(%s, %s, %s, A.le_of_eq(%s, %s, Equal.sym(Nat, %s, %s, A.mul_add(md, num, level))))' % (Pn, N('mnum + mL'), AT['X2'], N('mnum + mL'), AT['X2'], AT['X2'], N('mnum + mL')))])}

# A release: one unit less backlog, {S} ticks more slack.
def k_round{S}(+md: Nat, +u: Nat, +rho: Nat, +level: Nat, +tu: Nat, +k: {Kt('rho', 'level', 'tu')}, +has: M.Yes(Nat.is_le(u, level))) ->
    {Kt('rho', 'Nat.sub(level, u)', 'Nat.add(%s, tu)' % Pn)}:
  +k2 = {{k_cast{S}(md, u, rho, level, Nat.add(u, Nat.sub(level, u)), tu, Equal.sym(Nat, Nat.add(u, Nat.sub(level, u)), level, A.add_sub_of_le(u, level, has)), k) : {Kt('rho', 'Nat.add(u, Nat.sub(level, u))', 'tu')}}}
  {L('P*mu + ru <= P*mL1 + Y', [('P*mu + ru <= P*X + mt', 'k2'),
      ('P*X <= P*(mu + mL1)', 'A.mul_le_mul_l(%s, %s, %s, A.le_of_eq(%s, %s, A.mul_add(md, u, Nat.sub(level, u))))' % (Pn, AT['X'], N('mu + mL1'), AT['X'], N('mu + mL1'))),
      ('muP + mt <= Y', 'A.le_of_eq(%s, %s, Equal.sym(Nat, %s, %s, A.mul_add(Nat.mul(md, u), %s, tu)))' % (N('muP + mt'), AT['Y'], AT['Y'], N('muP + mt'), Pn)),
      ('P*mu <= muP', 'A.le_of_eq(%s, %s, A.mul_comm(%s, Nat.mul(md, u)))' % (N('P*mu'), AT['muP'], Pn))])}

def k_pick{S}(c: Bool, +md: Nat, +u: Nat, +rho: Nat, -a: Nat, -b: Nat, +tu: Nat, ka: {Kt('rho', 'a', 'tu')}, kb: {Kt('rho', 'b', 'tu')}) -> {Kt('rho', 'pk(c, a, b)', 'tu')}:
  match c:
    case True{{}}:
      ka
    case False{{}}:
      kb

# The backlog is capped at five units, which is more than a tick's demand ever needs.
def k_cap{S}(+md: Nat, +u: Nat, +rho: Nat, +level: Nat, +tu: Nat, +k: {Kt('rho', 'level', 'tu')}, +rho2: Le(rho, Nat.add(md, md))) ->
    {Kt('rho', 'Nat.min(level, Nat.mul(5n, u))', 'tu')}:
  %Equal.sym(Nat, Nat.min(level, Nat.mul(5n, u)), pk(Nat.is_le(level, Nat.mul(5n, u)), level, Nat.mul(5n, u)), min_eq(level, Nat.mul(5n, u))) : {Kt('rho', '_', 'tu')}
  k_pick{S}(Nat.is_le(level, Nat.mul(5n, u)), md, u, rho, level, Nat.mul(5n, u), tu, k,
    {L('P*mu + ru <= P*X5 + mt', [('ru <= S2', 'A.mul_le_mul_r(rho, Nat.add(md, md), u, rho2)'),
      ('S2 <= mu + mu', 'A.le_of_eq(%s, %s, A.add_mul(md, md, u))' % (AT['S2'], N('mu + mu'))),
      ('P*(mu + mu) <= P*X5', 'A.mul_le_mul_l(%s, %s, %s, A.le_trans(%s, %s, %s, A.le_of_eq(%s, %s, Equal.sym(Nat, %s, %s, A.mul_add(md, u, u))), A.mul_le_mul_l(md, Nat.add(u, u), Nat.mul(5n, u), %s)))' % (
          Pn, N('mu + mu'), AT['X5'], N('mu + mu'), AT['D'], AT['X5'], N('mu + mu'), AT['D'], AT['D'], N('mu + mu'), lin('u + u <= 5*u', [], {})))])})

def k_up{S}(+md: Nat, +u: Nat, +rho: Nat, +level: Nat, tu: Nat, +k: {Kt('rho', 'level', 'tu')}) -> {Kt('rho', 'level', 'one_up(tu)')}:
  match tu:
    case 0n:
      {L('P*mu + ru <= P*mL + m1', [('P*mu + ru <= P*mL + m0', 'k'), ('m0 <= m1', 'A.mul_le_mul_l(Nat.mul(md, u), 0n, 1n, %s)' % K('Le(0n, 1n)'))])}
    case 1n+j:
      k

# A feed short of a unit still has slack: the next release is not due yet.
def k_pos{S}(+md: Nat, +u: Nat, +rho: Nat, +level: Nat, tu: Nat, +k: {Kt('rho', 'level', 'tu')}, +lt: Le(1n+level, u), +md1: Le(1n, md)) -> Le(1n, tu):
  match tu:
    case 0n:
      {L('1 <= 0', [('P*mu + ru <= P*mL + m0', 'k'), ('m0 <= 0', 'A.le_of_eq(%s, 0n, A.mul_zero(Nat.mul(md, u)))' % AT['m0']),
        ('P*(md + mL) <= P*mu', 'A.mul_le_mul_l(%s, %s, %s, %s)' % (Pn, N('md + mL'), AT['mu'],
            L('md + mL <= mu', [('md + lm <= XS', 'A.le_of_eq(%s, %s, Equal.sym(Nat, %s, Nat.mul(1n+level, md), A.mul_comm(md, 1n+level)))' % (N('md + lm'), AT['XS'], AT['XS'])),
                ('mL <= lm', 'A.le_of_eq(%s, %s, A.mul_comm(md, level))' % (AT['mL'], AT['lm'])), ('XS <= mu', 'A.mul_le_mul_l(md, 1n+level, u, lt)')]))),
        ('P <= P*md', 'A.mul_le_mul_l(%s, 1n, md, md1)' % Pn)])}
    case 1n+j:
      A.zero_le(j)
'''
    # ---- schedules ----
    def mism(goal):
        out = ''
        for i in range(4):
            for j in range(4):
                if i != j: out += f"    case {BP[i]} {DP[j]}:\n      Empty.absurd({goal(BV[i], DV[j])}, sch)\n"
        return out
    mle = lambda v: ('%sm <= %s' % (v, v), 'mn_le_l(%s, 18n)' % v)
    m18 = lambda v: ('%sm <= 18' % v, 'mn_le_r(%s, 18n)' % v)
    g = lambda p: 'T.below_trans(M.gap(), lo, %s, opn, l%s)' % (p, p)
    pm = lambda d, p: 'pos_mn(%s, 18n, %s, p%s, open18(%s, i%s, %s))' % (d, p, p, p, p, g(p))
    K1218 = K('Le(12n, 18n)')
    rgoal = lambda b, dl: 'M.Both(%s, Last29(cut(%s)))' % (Sch('tu', b, 'cut(%s)' % dl), dl)
    t += f'''
# An open entrance lets every deadline drop to 18.
def repick{S}(+c: Nat, +x: Nat, +tu: Nat, b: Pos, dl: Dl, +lo: U32, +sch: {Sch('tu', 'b', 'dl')}, +lof: LoF(b, dl, lo), +opn: T.Below(M.gap(), lo)) -> {rgoal('b', 'dl')}:
  match b dl:
    case P0{{}} D0{{}}:
      (sch, Unit{{}})
    case P1{{+p}} D1{{+d}}:
{unpack('sch', F1, '      ')}
      (+lp, +ld) = lof
      ({pack(['ip', pm('d', 'p'), L(IT(1, 'dm'), [(IT(1, 'd'), 'i1'), mle('d')]), 'ff', L('dm <= 53', [m18('d')])])}, {L('dm <= 29', [m18('d')])})
    case P2{{+p, +q}} D2{{+d, +e}}:
{unpack('sch', F2, '      ')}
      (+lp, +l0) = lof
      (+lq, +ld) = l0
      ({pack(['ip', 'iq', pm('d', 'p'), pm('e', 'q'), L(IT(1, 'dm'), [(IT(1, 'd'), 'i1'), mle('d')]), L(IT(2, 'em'), [(IT(2, 'e'), 'i2'), mle('e')]), 'ff',
          'le_mn(mn(d, 18n), e, 18n, %s, mn_le_r(d, 18n))' % L('dm <= e', [mle('d'), ('d <= e', 'de')]), 'le_mn(12n, e, 18n, e12, %s)' % K1218,
          L('em <= 53', [m18('e')]), L('dm + 12 <= 53', [m18('d')])])}, {L('em <= 29', [m18('e')])})
    case P3{{+p, +q, +r}} D3{{+d, +e, +f}}:
{unpack('sch', F3, '      ')}
      (+lp, +l0) = lof
      (+lq, +l1) = l0
      (+lr, +ld) = l1
      ({pack(['ip', 'iq', 'ir', pm('d', 'p'), pm('e', 'q'), pm('f', 'r'), L(IT(1, 'dm'), [(IT(1, 'd'), 'i1'), mle('d')]), L(IT(2, 'em'), [(IT(2, 'e'), 'i2'), mle('e')]),
          L(IT(3, 'fm'), [(IT(3, 'f'), 'i3'), mle('f')]), 'ff',
          'le_mn(mn(d, 18n), e, 18n, %s, mn_le_r(d, 18n))' % L('dm <= e', [mle('d'), ('d <= e', 'de')]),
          'le_mn(mn(e, 18n), f, 18n, %s, mn_le_r(e, 18n))' % L('em <= f', [mle('e'), ('e <= f', 'ef')]),
          'le_mn(12n, e, 18n, e12, %s)' % K1218, 'le_mn(12n, f, 18n, f12, %s)' % K1218,
          L('fm <= 53', [m18('f')]), L('em + 12 <= 53', [m18('e')]), L('dm + 24 <= 53', [m18('d')])])}, {L('fm <= 29', [m18('f')])})
{mism(rgoal)}'''
    TU2 = 'Nat.add(%s, tu)' % Pn
    agoal = lambda b, dl: 'M.Both(%s, Last29(snoc29(%s)))' % (Sch(TU2, 'pushed(%s)' % b, 'snoc29(%s)' % dl), dl)
    K2929 = K('Le(29n, 29n)'); K2953 = K('Le(29n, 53n)'); K1229 = K('Le(12n, 29n)')
    t += f'''
# A new item at the entrance, due in 29 visits; the next release is {S} ticks further away.
def add{S}(+c: Nat, +x: Nat, +tu: Nat, b: Pos, dl: Dl, +sch: {Sch('tu', 'b', 'dl')}, +l29: Last29(dl), +room: M.Yes(can3(True{{}}, b))) -> {agoal('b', 'dl')}:
  match b dl:
    case P0{{}} D0{{}}:
      ({pack([IN0, 'pos_new()', L(IT(1, '29'), [(FT(0, 'tu'), 'sch')]), L(FT(1, '(P + tu)'), [(FT(0, 'tu'), 'sch')]), K2953])}, {K2929})
    case P1{{+p}} D1{{+d}}:
{unpack('sch', F1, '      ')}
      ({pack(['ip', IN0, 'pp', 'pos_new()', 'i1', L(IT(2, '29'), [(FT(1, 'tu'), 'ff')]), L(FT(2, '(P + tu)'), [(FT(1, 'tu'), 'ff')]), 'l29', K1229, K2953, L('d + 12 <= 53', [('d <= 29', 'l29')])])}, {K2929})
    case P2{{+p, +q}} D2{{+d, +e}}:
{unpack('sch', F2, '      ')}
      ({pack(['ip', 'iq', IN0, 'pp', 'pq', 'pos_new()', 'i1', 'i2', L(IT(3, '29'), [(FT(2, 'tu'), 'ff')]), L(FT(3, '(P + tu)'), [(FT(2, 'tu'), 'ff')]), 'de', 'l29', 'e12', K1229, K2953,
          L('e + 12 <= 53', [('e <= 29', 'l29')]), L('d + 24 <= 53', [('e <= 29', 'l29'), ('d <= e', 'de')])])}, {K2929})
    case P3{{+p, +q, +r}} D3{{+d, +e, +f}}:
      Empty.absurd({agoal('P3{p, q, r}', 'D3{d, e, f}')}, M.clash(room))
{mism(agoal)}'''
    sgoal = lambda b, dl: Sch('1n', b, dl)
    t += f'''
# A shut entrance: the last item is at least 18 visits from the end, which leaves a tick of slack.
def shut{S}(tu: Nat, +c: Nat, +x: Nat, b: Pos, dl: Dl, +lo: U32, +sch: {Sch('tu', 'b', 'dl')}, +lof: LoF(b, dl, lo), +shut: M.No(U32.is_le(M.gap(), lo))) -> {Sch('one_up(tu)', 'b', 'dl')}:
  match tu:
    case 1n+j:
      sch
    case 0n:
      match b dl:
        case P0{{}} D0{{}}:
          Empty.absurd({sgoal('P0{}', 'D0{}')}, yes_no(U32.is_le(M.gap(), lo), lof, shut))
        case P1{{+p}} D1{{+d}}:
{unpack('sch', F1, '          ')}
          (+lp, +ld) = lof
          {pack(['ip', 'pp', 'i1', L(FT(1, '1'), [(IT(1, 'd'), 'i1'), ('18 <= d', 'shut18(lo, d, T.below_trans(lo, p, M.one(), lp, ip), shut, ld)')]), 'bd'])}
        case P2{{+p, +q}} D2{{+d, +e}}:
{unpack('sch', F2, '          ')}
          (+lp, +l0) = lof
          (+lq, +ld) = l0
          {pack([f if f != 'ff' else L(FT(2, '1'), [(IT(2, 'e'), 'i2'), ('18 <= e', 'shut18(lo, e, T.below_trans(lo, p, M.one(), lp, ip), shut, ld)')]) for f in F2])}
        case P3{{+p, +q, +r}} D3{{+d, +e, +f}}:
{unpack('sch', F3, '          ')}
          (+lp, +l0) = lof
          (+lq, +l1) = l0
          (+lr, +ld) = l1
          {pack([f if f != 'ff' else L(FT(3, '1'), [(IT(3, 'f'), 'i3'), ('18 <= f', 'shut18(lo, f, T.below_trans(lo, p, M.one(), lp, ip), shut, ld)')]) for f in F3])}
{mism(sgoal).replace('    case', '        case').replace('      Empty', '          Empty')}
# A full belt: the same from the third item, at least 12 visits from the end.
def full{S}(tu: Nat, +c: Nat, +x: Nat, +p: U32, +q: U32, +r: U32, dl: Dl, +sch: {Sch('tu', 'P3{p, q, r}', 'dl')}) -> {Sch('one_up(tu)', 'P3{p, q, r}', 'dl')}:
  match tu:
    case 1n+j:
      sch
    case 0n:
      match dl:
        case D3{{+d, +e, +f}}:
{unpack('sch', F3, '          ')}
          {pack([f if f != 'ff' else L(FT(3, '1'), [(IT(3, 'f'), 'i3'), ('12 <= f', 'f12')]) for f in F3])}
        case D0{{}}:
          Empty.absurd({sgoal('P3{p, q, r}', 'D0{}')}, sch)
        case D1{{+d}}:
          Empty.absurd({sgoal('P3{p, q, r}', 'D1{d}')}, sch)
        case D2{{+d, +e}}:
          Empty.absurd({sgoal('P3{p, q, r}', 'D2{d, e}')}, sch)
'''
    # ---- rounds ----
    FIb = lambda q, last: both([Sch('tu', 'b', 'dl')] + (['Last29(dl)'] if last else []) + [Kt('rho', 'level', 'tu'), 'Le(%s, tu)' % q, 'Nz(b, n)',
                                'Le(Nat.add(Nat.mul(count, u), level), tot)', 'Cn(todo, done, %s)' % ', '.join(slot('n'))])
    FI = lambda q, f: f'FI{S}({q}, {CONST}, {f})'
    FO = lambda f: f'FO{S}({CONST}, {f})'
    FIN = ['sch', 'l29', 'kk', 'ql', 'nz', 'fr', 'cn']
    OK = 'Nat.is_le(u, level) && can3(True{}, b)'
    FD = 'Fd{level, count, b, n, todo}'
    A_ = Sch(TU2, 'pushed(b)', 'snoc29(dl)'); B_ = 'Last29(snoc29(dl))'
    FRT = 'Le(Nat.add(Nat.mul(count, u), level), tot)'; CNT = 'Cn(todo, done, %s)' % ', '.join(slot('n'))
    open_fi = f'''      (+tu, +r0) = fi
      (+dl, +r1) = r0
{unpack('r1', FIN, '      ')}'''
    t += f'''
# Between the rounds of a feed: the schedule with the items released so far (tu and dl are picked by the proof).
def FI{S}(+q: Nat, {CONSTP}, f: Fd) -> Data:
  match f:
    case Fd{{+level, +count, +b, +n, +todo}}:
      Sigma<&2, &2, Nat, tu => Sigma<&2, &2, Dl, dl => {FIb('q', True)}>>

# After the feed.
def FO{S}({CONSTP}, f: Fd) -> Data:
  match f:
    case Fd{{+level, +count, +b, +n, +todo}}:
      Sigma<&2, &2, Nat, tu => Sigma<&2, &2, Dl, dl => {FIb('1n', False)}>>

def rel{S}(+q0: Nat, +q1: Nat, {CONSTP}, +level: Nat, +count: Nat, +b: Pos, +n: Nat, +todo: +List<Nat>,
  +has: M.Yes(Nat.is_le(u, level)), +room: M.Yes(can3(True{{}}, b)), +le: Le(q1, {Pn}), +fi: {FI('q0', FD)}) ->
    {FI('q1', 'Fd{Nat.sub(level, u), 1n+count, pushed(b), 0n, M.wake(Nat.is_eq(n, 60n), %s, todo)}' % Kn)}:
{open_fi.replace('      ', '  ')}
  +ad = {{add{S}(c, x, tu, b, dl, sch, l29, room) : M.Both({A_}, {B_})}}
  ({TU2}, (snoc29(dl), {pack(['T.first(%s, %s, ad)' % (A_, B_), 'T.second(%s, %s, ad)' % (A_, B_), f'k_round{S}(md, u, rho, level, tu, kk, has)',
      L('q1 <= P + tu', [('q1 <= P', 'le')]), 'nz_pushed(b)',
      L('(u + cu) + L1 <= tot', [('cu + level <= tot', 'fr'), ('u + L1 <= level', 'A.le_of_eq(Nat.add(u, Nat.sub(level, u)), level, A.add_sub_of_le(u, level, has))')]),
      f'cn_push{k}(Nat.is_eq(n, 60n), todo, done, n, na, nb, {{==}}, cn)'])}))

def round{S}(ok: Bool, +q: Nat, {CONSTP}, +level: Nat, +count: Nat, +b: Pos, +n: Nat, +todo: +List<Nat>,
  +e: {{{OK} == ok : Bool}}, +le: Le(q, {Pn}), +fi: {FI('q', FD)}) -> {FI('q', 'mfed(ok, %s, level, u, count, b, n, todo)' % Kn)}:
  match ok:
    case True{{}}:
      rel{S}(q, q, {CONST}, level, count, b, n, todo, M.left(Nat.is_le(u, level), can3(True{{}}, b), e), M.right(Nat.is_le(u, level), can3(True{{}}, b), e), le, fi)
    case False{{}}:
      fi

def go{S}(rounds: Nat, +q: Nat, {CONSTP}, f: Fd, +le: Le(q, {Pn}), +fi: {FI('q', 'f')}) -> {FI('q', 'mfill.go(rounds, %s, True{}, u, f)' % Kn)}:
  match rounds:
    case 0n:
      fi
    case 1n+p:
      match f:
        case Fd{{+level, +count, +b, +n, +todo}}:
          go{S}(p, q, {CONST}, mfed({OK}, {Kn}, level, u, count, b, n, todo), le, round{S}({OK}, q, {CONST}, level, count, b, n, todo, {{==}}, le, fi))

# The first round: either an item goes in, or the backlog is short of a unit and K gives the slack.
def first{S}(ok: Bool, {CONSTP}, +level: Nat, +count: Nat, +b: Pos, +n: Nat, +todo: +List<Nat>,
  +e: {{{OK} == ok : Bool}}, +free: M.Yes(can3(True{{}}, b)), +md1: Le(1n, md), +fi: {FI('0n', FD)}) -> {FI('1n', 'mfed(ok, %s, level, u, count, b, n, todo)' % Kn)}:
  match ok:
    case True{{}}:
      rel{S}(0n, 1n, {CONST}, level, count, b, n, todo, M.left(Nat.is_le(u, level), can3(True{{}}, b), e), M.right(Nat.is_le(u, level), can3(True{{}}, b), e), {K('Le(1n, %s)' % Pn)}, fi)
    case False{{}}:
{open_fi}
      (tu, (dl, {pack(['sch', 'l29', 'kk', f'k_pos{S}(md, u, rho, level, tu, kk, A.succ_le_of_lt(level, u, A.lt_of_le_false(u, level, and_no(Nat.is_le(u, level), can3(True{{}}, b), e, free))), md1)', 'nz', 'fr', 'cn'])}))

def fi_fo{S}({CONSTP}, f: Fd, +fi: {FI('1n', 'f')}) -> {FO('f')}:
  match f:
    case Fd{{+level, +count, +b, +n, +todo}}:
{open_fi}
      (tu, (dl, {pack(['sch', 'kk', 'ql', 'nz', 'fr', 'cn'])}))

def cap{S}({CONSTP}, f: Fd, +rho2: Le(rho, Nat.add(md, md)), +fo: {FO('f')}) -> {FO('mcap(u, f)')}:
  match f:
    case Fd{{+level, +count, +b, +n, +todo}}:
      (+tu, +r0) = fo
      (+dl, +r1) = r0
{unpack('r1', ['sch', 'kk', 'ql', 'nz', 'fr', 'cn'], '      ')}
      (tu, (dl, {pack(['sch', f'k_cap{S}(md, u, rho, level, tu, kk, rho2)', 'ql', 'nz', L('cu + mnl <= tot', [('cu + level <= tot', 'fr'), ('mnl <= level', 'min_le_l(level, Nat.mul(5n, u))')]), 'cn'])}))
'''
    # ---- the whole feed ----
    HYP = f'''+sch: {Sch('tu', 'b', 'dl')}, +lof: LoF(b, dl, lo), +kk: {Kt('rc', 'level', 'tu')}, +nz: Nz(b, n), +cn: Cn(todo, done, {', '.join(slot('n'))}),
  +sup: Le(Nat.mul(kd, u), Nat.mul({Pn}, Nat.mul(md, num))), +md1: Le(1n, md), +rho2: Le(Nat.add(rc, kd), Nat.add(md, md))'''
    PRM = '+c: Nat, +x: Nat, +tu: Nat, +b: Pos, +dl: Dl, +lo: U32, +n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +na: Nat, +nb: Nat, +md: Nat, +u: Nat, +rc: Nat, +kd: Nat, +num: Nat, +level: Nat'
    C2 = 'c, x, md, u, Nat.add(rc, kd), Nat.add(num, level), done, na, nb'
    FO2 = lambda f: f'FO{S}({C2}, {f})'
    TOT = 'Nat.add(num, level)'
    OK0 = f'Nat.is_le(u, {TOT}) && can3(True{{}}, b)'
    F1_ = f'mfed({OK0}, {Kn}, {TOT}, u, 0n, b, n, todo)'
    KS = f'k_supply{S}(md, u, rc, kd, num, level, tu, kk, sup)'
    RA = Sch('tu', 'b', 'cut(dl)'); RB = 'Last29(cut(dl))'
    FD0 = lambda b: 'Fd{%s, 0n, %s, n, todo}' % (TOT, b)
    held = lambda schp, b: f'''cap{S}({C2}, {FD0(b)}, rho2, (one_up(tu), (dl, {pack([schp, f'k_up{S}(md, u, Nat.add(rc, kd), {TOT}, tu, {KS})', 'one_up_pos(tu)', 'nz', 'A.le_refl(%s)' % TOT, 'cn'])})))'''
    ARGS = 'c, x, tu, %s, dl, lo, n, todo, done, na, nb, md, u, rc, kd, num, level, eo, sch, lof, kk, nz, cn, sup, md1, rho2, {==}'
    t += f'''
# An open entrance with room: the items go in.
def feed_open{S}({PRM}, +opn: T.Below(M.gap(), lo),
  {HYP}, +free: M.Yes(can3(True{{}}, b))) ->
    {FO2('mcap(u, mfill.go(5n, %s, True{}, u, %s))' % (Kn, F1_))}:
  +rp = {{repick{S}(c, x, tu, b, dl, lo, sch, lof, opn) : M.Both({RA}, {RB})}}
  cap{S}({C2}, mfill.go(5n, {Kn}, True{{}}, u, {F1_}), rho2,
    fi_fo{S}({C2}, mfill.go(5n, {Kn}, True{{}}, u, {F1_}),
      go{S}(5n, 1n, {C2}, {F1_}, {K('Le(1n, %s)' % Pn)},
        first{S}({OK0}, {C2}, {TOT}, 0n, b, n, todo, {{==}}, free, md1,
          (tu, (cut(dl), {pack(['T.first(%s, %s, rp)' % (RA, RB), 'T.second(%s, %s, rp)' % (RA, RB), KS, 'A.zero_le(tu)', 'nz', 'A.le_refl(%s)' % TOT, 'cn'])}))))))

# The feed of belt {k}: the schedule holds after it, with the demand of this tick added to the clock.
def feed{S}(open: Bool, +c: Nat, +x: Nat, +tu: Nat, +b: Pos, +dl: Dl, +lo: U32, +n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +na: Nat, +nb: Nat, +md: Nat, +u: Nat, +rc: Nat, +kd: Nat, +num: Nat, +level: Nat,
  +eo: {{U32.is_le(M.gap(), lo) == open : Bool}},
  {HYP}) ->
    {FO2('mfill(%s, open, num, u, level, b, n, todo)' % Kn)}:
  match open:
    case False{{}}:
      %Equal.sym(Fd, mfill.go(6n, {Kn}, False{{}}, u, {FD0('b')}), {FD0('b')}, go_shut(6n, {Kn}, False{{}}, u, {TOT}, 0n, b, n, todo, {{==}})) : {FO2('mcap(u, _)')}
      {held(f'shut{S}(tu, c, x, b, dl, lo, sch, lof, eo)', 'b')}
    case True{{}}:
      match b:
        case P0{{}}:
          feed_open{S}({ARGS % 'P0{}'})
        case P1{{+p}}:
          feed_open{S}({ARGS % 'P1{p}'})
        case P2{{+p, +q}}:
          feed_open{S}({ARGS % 'P2{p, q}'})
        case P3{{+p, +q, +r}}:
          %Equal.sym(Fd, mfill.go(6n, {Kn}, True{{}}, u, {FD0('P3{p, q, r}')}), {FD0('P3{p, q, r}')}, go_shut(6n, {Kn}, True{{}}, u, {TOT}, 0n, P3{{p, q, r}}, n, todo, {{==}})) : {FO2('mcap(u, _)')}
          {held(f'full{S}(tu, c, x, p, q, r, dl, sch)', 'P3{p, q, r}')}
'''
    return t
