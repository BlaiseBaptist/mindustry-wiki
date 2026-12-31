# Writes model/ChainGlassRuns.bend: the 4x2 over any arrivals that keep the guarantee.
# After explore/blast/chain/gen_runs.py of claude/bend2-blast 53389093.
from gen_next import *
RD = ', '.join(f'+r{i}: R.Rate' for i in R4)
FX_ = f'+late: Bool, +np: +List<Nat>, +nb: +List<Nat>, {NUM}, {EW}, {GU}, {RD}, {dc(FACTQ)}, {GF}'; FXA = A(FX_)
OPN = {**{X: bt(i) for i, X in enumerate(INL)}, 'O': 'O'}
OP = f"Wh.Id{{{', '.join(BTS.get(n, n) for n in names(QD))}}}"
OPD = f"Wh.Id{{{', '.join({X: 'On.Bt{+b%d, +low%d, +n%d}' % (i, i, i) for i, X in enumerate(INL)}.get(n, '+' + n) for n in names(QD))}}}"
RATES = ', '.join(f'r{i}' for i in R4); QNAMES = QN
def plant(tm, nm, np='np', nb='nb', rates=RATES): return f'Ru.plant({tm}, late, {np}, {nb}, {rates}, {nm})'
KON = f'Nat.add(topB, Nat.mul({3*TP}n, J))'; NAMEP = '15n'       # NAMEP: the pulverizer's name in Works
KIND = {'sells': ('M.Nominal{}', '0n', 'G.report', f'Nat.mul({TP}n, J)', lambda u: 'm0', KON),
        'workP': ('M.Float{}', NAMEP, '(q => L.work(q))', 'J', lambda u: f'Wh.nP_of({u})', 'topP')}
if __name__ == '__main__':
    ty4 = lambda bs: both(['{S.nth_bool(%s, %dn) == S.head_bool(%s%s%s) : Bool}' % (bs, i, 'S.tail_bool(' * i, bs, ')' * i) for i in R4])
    s = f'''# ---- Sums, for any two kinds of machine ----

def step_sum(+N: Nat, +t: Nat, +V: Nat, +c: Nat, +c2: Nat, +o: Nat, +g: Nat, +X: Nat, +a: Nat, +h: T.Le(c2, Nat.add(c, o)), +i: T.Le(Nat.add(Nat.add(a, N), Nat.mul(N, t)), Nat.add(Nat.mul(V, Nat.add(c2, g)), X))) ->
    T.Le(Nat.add(a, Nat.mul(N, 1n+t)), Nat.add(Nat.mul(V, Nat.add(c, Nat.add(o, g))), X)):
  +e1 = {{A.le_of_eq(Nat.mul(N, 1n+t), Nat.add(N, Nat.mul(N, t)), A.mul_succ(N, t)) : T.Le(Nat.mul(N, 1n+t), Nat.add(N, Nat.mul(N, t)))}}
  +e2 = {{A.mul_le_mul_l(V, Nat.add(c2, g), Nat.add(c, Nat.add(o, g)), @lin{{{{ c2 + g <= c + (o + g) ||| c2 <= c + o :: h }}}}) : T.Le(Nat.mul(V, Nat.add(c2, g)), Nat.mul(V, Nat.add(c, Nat.add(o, g))))}}
  @lin{{{{ a + x <= y + X ||| x <= N + z :: e1 ||| w <= y :: e2 ||| a + N + z <= w + X :: i ||| x := Nat.mul(N, 1n+t) ||| y := Nat.mul(V, Nat.add(c, Nat.add(o, g))) ||| z := Nat.mul(N, t) ||| w := Nat.mul(V, Nat.add(c2, g)) }}}}

def work_end(+N: Nat, +J: Nat, +a: Nat, +lag: Nat, +n: Nat, +top: Nat, +h: T.Le(a, Nat.add(lag, Nat.mul(n, J))), +lt: T.Le(lag, top)) -> T.Le(Nat.add(a, Nat.mul(N, 0n)), Nat.add(Nat.mul(J, Nat.add(n, 0n)), top)):
  %Equal.sym(Nat, Nat.add(n, 0n), n, A.add_zero(n)) : T.Le(Nat.add(a, Nat.mul(N, 0n)), Nat.add(Nat.mul(J, _), top))
  %A.mul_comm(n, J) : T.Le(Nat.add(a, Nat.mul(N, 0n)), Nat.add(_, top))
  @lin{{{{ a + z <= p + top ||| z <= 0 :: A.le_of_eq(Nat.mul(N, 0n), 0n, A.mul_zero(N)) ||| a <= lag + p :: h ||| lag <= top :: lt ||| z := Nat.mul(N, 0n) ||| p := Nat.mul(n, J) }}}}

def sold_end(+N: Nat, +J: Nat, +a: Nat, +lag: Nat, +x: Nat, +n: Nat, +k: Nat, +m: Nat, +o: Nat, +top: Nat, +h: T.Le(a, Nat.add(lag, Nat.mul(n, J))), +lt: T.Le(Nat.add(lag, x), top), +hn: T.Le(n, Nat.mul(k, {TP}n)), +hk: T.Le(k, Nat.add(m, o)), +ho: T.Le(o, 3n)) ->
    T.Le(Nat.add(a, Nat.mul(N, 0n)), Nat.add(Nat.mul(Nat.mul({TP}n, J), Nat.add(m, 0n)), Nat.add(top, Nat.mul({3*TP}n, J)))):
  %Equal.sym(Nat, Nat.add(m, 0n), m, A.add_zero(m)) : T.Le(Nat.add(a, Nat.mul(N, 0n)), Nat.add(Nat.mul(Nat.mul({TP}n, J), _), Nat.add(top, Nat.mul({3*TP}n, J))))
  %Equal.sym(Nat, Nat.mul(Nat.mul({TP}n, J), m), Nat.mul({TP}n, Nat.mul(J, m)), A.mul_assoc({TP}n, J, m)) : T.Le(Nat.add(a, Nat.mul(N, 0n)), Nat.add(_, Nat.add(top, Nat.mul({3*TP}n, J))))
  %A.mul_comm(m, J) : T.Le(Nat.add(a, Nat.mul(N, 0n)), Nat.add(Nat.mul({TP}n, _), Nat.add(top, Nat.mul({3*TP}n, J))))
  +hn2 = {{(%A.mul_comm(k, {TP}n) : T.Le(n, _); hn) : T.Le(n, Nat.mul({TP}n, k))}}
  +q = {{(%A.mul_assoc({TP}n, m, J) : T.Le(Nat.mul(n, J), Nat.add(Nat.mul({3*TP}n, J), _));
     %A.add_mul({3*TP}n, Nat.mul({TP}n, m), J) : T.Le(Nat.mul(n, J), _);
     A.mul_le_mul_r(n, Nat.add({3*TP}n, Nat.mul({TP}n, m)), J, @lin{{{{ n <= {3*TP} + {TP}*m ||| n <= {TP}*k :: hn2 ||| k <= m + o :: hk ||| o <= 3 :: ho }}}})) : T.Le(Nat.mul(n, J), Nat.add(Nat.mul({3*TP}n, J), Nat.mul({TP}n, Nat.mul(m, J))))}}
  @lin{{{{ a + z <= {TP}*w + (top + {3*TP}*J) ||| z <= 0 :: A.le_of_eq(Nat.mul(N, 0n), 0n, A.mul_zero(N)) ||| a <= lag + p :: h ||| lag + x <= top :: lt ||| p <= {3*TP}*J + {TP}*w :: q ||| z := Nat.mul(N, 0n) ||| p := Nat.mul(n, J) ||| w := Nat.mul(m, J) }}}}

# ---- What the inlets bring ----

''' + ''.join(f"def b{i}_of(h: S.Haul) -> Bool:\n  S.head_bool({'S.tail_bool(' * i}S.brings_of(h){')' * i})\n\n" for i in R4) + f'''def bits(+bs: +List<Bool>) -> {ty4('bs')}:
  match bs:
''' + ''.join(f"    case {''.join('Con{%s, ' % v for v in 'abcd'[:k])}{'r' if k == NI else 'Nil{}'}{'}' * k}:\n      {nest(['({==})'.strip('()')] * NI)}\n" for k in range(NI + 1)) + '\n'
    for i in R4:
        s += f"def bit{i}(+bs: +List<Bool>, b: {ty4('bs')}) -> {{S.nth_bool(bs, {i}n) == S.head_bool({'S.tail_bool(' * i}bs{')' * i}) : Bool}}:\n{opn('b', [f'x{j}' for j in R4])}  x{i}\n\n"
    s += f'''# The print as a plant, whatever rates its inlets are connected for. nm: the maker that is counted.
def plant(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, {RD}, +nm: Nat) -> G.Plant:
  G.Plant{{Cs.parts(tm, late, np, nb), [{', '.join(feedt(X, bk, f'r{i}') for i, (X, bk) in enumerate(INLETS))}], nm}}

# In the very first tick a machine visited before its node has no power.
def cold_of(late: Bool, warm: Bool, +clock: Nat, +lag: Nat, +top: Nat, h: Lo.Cold(warm, lag, top)) -> Lo.Cold(Lo.power(late, {TK}), lag, top):
  match late:
    case False{{}}:
      Unit{{}}
    case True{{}}:
      match warm:
        case True{{}}:
          Unit{{}}
        case False{{}}:
          h

# ---- P's steps, as the law counts work ----

'''
    Q2 = {n: n + '2' for n in names(QD)}
    pc = lambda p: f'L.paced(13421773, 536870912, {p})'
    s += f'''# A tick that took a full craft step counts.
def counts(wk: Nat, +p: U32, +p0: U32, h: Ti.Did(0n, wk, p, p0, M.Float{{}}, {KP})) -> T.Le(wk, M.ones(U32.is_eq(p, {pc('p0')}))):
  match wk:
    case 0n:
      A.zero_le(M.ones(U32.is_eq(p, {pc('p0')})))
    case 1n++k:
      (h1, +h2) = h
      %Equal.sym(Nat, k, 0n, h1) : T.Le(1n+_, M.ones(U32.is_eq(p, {pc('p0')})))
      %Equal.sym(U32, p, {pc('p0')}, h2) : T.Le(1n, M.ones(U32.is_eq(_, {pc('p0')})))
      %Equal.sym(Bool, U32.is_eq({pc('p0')}, {pc('p0')}), True{{}}, M.u32_same({pc('p0')})) : T.Le(1n, M.ones(_))
      {{==}}

'''
    for k, nm in (('P', NAMEP),):
        eq = lambda p2, p: f'M.ones(U32.is_eq({p2}, {pc(p)}))'
        bs = [f'On.Bt{{{pl}h{i}, {pl}v{i}, {pl}m{i}}}' for i, pl in enumerate([''] * (2 * len(BELTS)))]
        s += f'''def seen_{k}(u: Wh.Id, +clock: Nat, +wk: Nat, {QD}, +warm: Bool, di: Ti.Did(0n, wk, Wh.p{k}_of(u), p{k}, M.Float{{}}, {KP})) ->
    T.Le(wk, L.between(Wh.state_of(Wh.Id{{{A(QD)}}}, clock, warm), Wh.state_of(u, B.later(clock), True{{}}), {nm})):
  match u:
    case Wh.Id{{{', '.join('+' + Q2[n] for n in names(QD))}}}:
      match {' '.join(X + '2' for X in BELTS)} {' '.join(BELTS)}:
        case {' '.join(bs)}:
          %Equal.sym(Nat, Nat.add({eq(f'p{k}2', f'p{k}')}, 0n), {eq(f'p{k}2', f'p{k}')}, A.add_zero({eq(f'p{k}2', f'p{k}')})) : T.Le(wk, _)
          counts(wk, p{k}2, p{k}, di)

'''
    BI = {f'c{i}': f'b{i}_of(h)' for i in R4}
    for nm, (tm, gauge, out, unit, cnt, kon) in KIND.items():
        q = lambda u, gs, Sa='Sa', m0='m0', ck='clock': f'Wh.Quiet_id({tm}, {NA}, {EWA}, {gs}, {Sa}, {m0}, {ck}, {u})'
        st = 'Wh.state_of(u, clock, warm)'; m_ = plant(tm, gauge)
        rate = lambda i: f'R.Rate{{gn{i}, gp{i}}}'
        seen = lambda w, x: ', '.join(f'+e{i}: M.Yes(S.settles(L.seen({w}, {i}n, {m_}, {x}), {rate(i)}, g{i}))' for i in R4)
        claim = lambda w, u, x, Sa='Sa', c=None: f'T.Le(Nat.add({Sa}, Nat.mul(N, S.ticks({w}))), Nat.add(Nat.mul({unit}, Nat.add({c or cnt(u)}, L.gained(~{out}, {w}, {m_}, {x}))), {kon}))'
        EE_ = TICK
        for a, b in BI.items(): EE_ = re.sub(rf'(?<![\w.]){a}(?!\w)', b, EE_)
        EE_ = EE_.replace('Cs.parts(tm,', f'Cs.parts({tm},').replace(', 0n}, G.State', f', {gauge}}}, G.State')
        ag = ', '.join({'tm': tm, **BI}.get(n, n) for n in names(ALL))
        G_ = [f'Pw.owes(Pn.lev({EE_}, {i}n), gn{i}, gp{i}, b{i}_of(h), g{i})' for i in R4]; GG = ', '.join(G_)
        mt = f"G.Plant{{Cs.parts({tm}, late, np, nb), Bf.feeds({', '.join(BI.values())}), {gauge}}}"
        OK = lambda i, e: f'M.Yes(S.settles(L.seen(rest, {i}n, {m_}, L.live_state(G.after({mt}, {e}))), {rate(i)}, {G_[i]}))'
        LE = lambda i: f'T.Le({G_[i]}, gp{i})'
        st2 = 'Wh.state_of(u2, B.later(clock), True{})'; opened = f'Wh.state_of({OP}, clock, warm)'
        nxt = f"Ne.On_it({tm}, late, np, nb, clock, {NA}, Sa, m0, {EWA}, {GUA}, {', '.join(BI.values())}, {GDA}, nP, pP, {EE_})"
        cold = lambda k, u: f'+cw{k}: Lo.Cold(warm, Nat.sub({SN}, Nat.mul(Wh.{"nP" if k == "P" else "vB"}_of({u}), J)), {IDT[k]})'
        c2 = 'Nat.add(m0, sold)' if nm == 'sells' else cnt('u2')
        k2 = f'@+u2: Wh.Id -> @+sold: Nat -> @+q2: {q("u2", GG, SN, "Nat.add(m0, sold)", "B.later(clock)")} -> @+eq: {{{EE_} == G.After{{{st2}, sold}} : G.After}} -> {claim("rest", "u2", st2, SN, c2)}'
        if nm == 'sells':
            end = 'sold_end(N, J, Sa, %s, Nat.mul(cB, J), vB, kB, m0, Lo.held(O), topB, Su.up(Sa, Nat.mul(vB, J)), tB1, hv, hc, Pr.held_most(O))' % lag('B')
            rew = f'''  %Equal.sym(G.After, {EE_}, G.After{{{st2}, sold}}, eq) :
    T.Le(Nat.add(Sa, Nat.mul(N, S.ticks(Con{{h, rest}}))), Nat.add(Nat.mul({unit}, Nat.add(m0, Nat.add(G.report_of(_), L.gained(~{out}, rest, {m_}, L.live_state(G.after({mt}, _)))))), {kon}))
  step_sum(N, S.ticks(rest), {unit}, m0, Nat.add(m0, sold), sold, L.gained(~{out}, rest, {m_}, {st2}), {kon}, Sa, A.le_refl(Nat.add(m0, sold)), k(u2, sold, q2, eq))'''
        else:
            K = nm[-1]; bw = lambda x: f'L.between({opened}, {x}, {gauge})'
            end = f'work_end(N, J, Sa, {lag(K)}, n{K}, top{K}, Su.up(Sa, Nat.mul(n{K}, J)), t{K}1)'
            rew = f'''  %Equal.sym(G.After, {EE_}, G.After{{{st2}, sold}}, eq) :
    T.Le(Nat.add(Sa, Nat.mul(N, S.ticks(Con{{h, rest}}))), Nat.add(Nat.mul({unit}, Nat.add(n{K}, Nat.add(L.between({opened}, L.live_state(G.after({mt}, _)), {gauge}), L.gained(~{out}, rest, {m_}, L.live_state(G.after({mt}, _)))))), {kon}))
  +wk = {{seen_{K}(u2, clock, w{K}, {', '.join(BTS.get(n, n) for n in names(QD))}, warm, d{K}) : T.Le(w{K}, {bw(st2)})}}
  +ck = {{(%Equal.sym(Nat, Wh.n{K}_of(u2), Nat.add(w{K}, n{K}), v{K}_) : T.Le(_, Nat.add(n{K}, {bw(st2)})); @lin{{{{ w + n <= n + o ||| w <= o :: wk ||| w := w{K} ||| n := n{K} ||| o := {bw(st2)} }}}}) : T.Le(Wh.n{K}_of(u2), Nat.add(n{K}, {bw(st2)}))}}
  step_sum(N, S.ticks(rest), {unit}, n{K}, Wh.n{K}_of(u2), {bw(st2)}, L.gained(~{out}, rest, {m_}, {st2}), {kon}, Sa, ck, k(u2, sold, q2, eq))'''
        used = {'sells': ('+tB1', '+hc', '+hv'), 'workP': ('+tP1',)}[nm]
        qn = [n if n in used else n.strip('+') for n in QN]; qn[-1] = qn[-1].strip('+')
        PP2 = dict(workP=('+vP_', 'dP'), sells=('vP_', 'dP'))[nm]
        s += f'''# ---- {dict(sells='What is sold, under Nominal timing', workP='What the pulverizer works, under Float timing')[nm]} ----

def {nm}_end({FX_}, {GD}, +Sa: Nat, +m0: Nat, +clock: Nat, u: Wh.Id, qu: {q('u', GDA)}) -> T.Le(Nat.add(Sa, Nat.mul(N, 0n)), Nat.add(Nat.mul({unit}, Nat.add({cnt('u')}, 0n)), {kon})):
  match u:
    case Wh.Id{{{', '.join('+' + n for n in names(QD))}}}:
{opn('qu', qn, '      ')}      {end}

def {nm}_step({ALL.replace('+tm: M.Timing', '+tm0: M.Timing')}, +h: S.Haul, +rest: +List<S.Haul>, {RD}, nx: {nxt},
  k: {k2}) -> {claim('Con{h, rest}', OP, opened, 'Sa', None if nm == 'sells' else 'n' + nm[-1])}:
{opn('nx', ['+u2', '+sold', '+wP', '+eq', '+q2'] + list(PP2))}{rew}

def {nm}(w: +List<S.Haul>, {FX_}, {GD}, +Sa: Nat, +m0: Nat, +clock: Nat, +warm: Bool, u: Wh.Id, +qu: {q('u', GDA)}, {cold('P', 'u')}, {cold('B', 'u')}, {seen('w', st)}) ->
    {claim('w', 'u', st)}:
  match w:
    case Nil{{}}:
      {nm}_end({FXA}, {GDA}, Sa, m0, clock, u, qu)
    case Con{{+h, +rest}}:
      match u:
        case {OPD}:
''' + ''.join(f'''          +t{i} = {{Pr.split({EE_}, h, {i}n, b{i}_of(h), gn{i}, gp{i}, g{i}, {mt}, {m_}, rest, bit{i}(S.brings_of(h), bits(S.brings_of(h))), e{i}) : M.Both({LE(i)}, {OK(i, EE_)})}}
          +z{i} = {{M.snd({LE(i)}, {OK(i, EE_)}, t{i}) : {OK(i, EE_)}}}
''' for i in R4) + f'''          {nm}_step({ag}, h, rest, {RATES}, Ne.next({ag}, qu, cold_of(late, warm, clock, {lag('P', SN)}, topP, cwP), cold_of(late, warm, clock, {lag('B', SN)}, idB, cwB), {nest([f"M.fst({LE(i)}, {OK(i, EE_)}, t{i})" for i in R4])}),
            u2 => sold => q2 => eq => {nm}(rest, {FXA}, {GG}, {SN}, Nat.add(m0, sold), B.later(clock), True{{}}, u2, q2, Unit{{}}, Unit{{}}, {', '.join(f'(%eq : {OK(i, "_")}; z{i})' for i in R4)}))

'''
    write(F_ + 'Runs', '''The 4x2 of ChainGlassPlant.bend over any arrivals that keep the guarantee: what it sells under Nominal timing,
and what its pulverizer works under Float, never fall behind by more than a constant.
Written by explore/chains2/gen/gen_runs.py.''', s, 'Ru')
