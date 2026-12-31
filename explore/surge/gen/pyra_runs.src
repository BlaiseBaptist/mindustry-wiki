# Writes explore/pyratite/src_bend/PyraRuns.bend: the 4x2 over any arrivals.
import os
HERE = os.path.dirname(os.path.abspath(__file__))
g = {'__file__': f'{HERE}/gen_next.py'}
exec(open(f'{HERE}/gen_next.py').read(), g)
for k in ('A', 'NUM', 'ENV', 'EW', 'GU', 'GUA', 'GD', 'CD', 'FACTS2', 'GF', 'HM', 'ALLA', 'QD', 'NG', 'BE', 'names', 'TK', 'TICK', 'owe', 'ALL', 'PARTS'): globals()[k] = g[k] if k in g else g['g'][k]
s = open(f'{HERE}/src_bend/PyraNext.bend').read()
s = s[:s.index('# A tick of the 4x2 from')].replace('import ./Rate', 'import ./PyraNext.bend as Ne\nimport ./Rate') + '''# The 4x2 over any arrivals that keep the guarantee: what it sells under Nominal
# timing and what the mixer works under Float never fall behind by more than a constant.
# Written by explore/pyratite/gen_runs.py and fill.py.

def b0_of(h: S.Haul) -> Bool:
  S.head_bool(S.brings_of(h))

def b1_of(h: S.Haul) -> Bool:
  S.head_bool(S.tail_bool(S.brings_of(h)))

def b2_of(h: S.Haul) -> Bool:
  S.head_bool(S.tail_bool(S.tail_bool(S.brings_of(h))))

def bits(+bs: +List<Bool>) -> M.Both({S.nth_bool(bs, 0n) == S.head_bool(bs) : Bool}, M.Both({S.nth_bool(bs, 1n) == S.head_bool(S.tail_bool(bs)) : Bool}, {S.nth_bool(bs, 2n) == S.head_bool(S.tail_bool(S.tail_bool(bs))) : Bool})):
  match bs:
    case Nil{}:
      ({==}, ({==}, {==}))
    case Con{a, Nil{}}:
      ({==}, ({==}, {==}))
    case Con{a, Con{b, Nil{}}}:
      ({==}, ({==}, {==}))
    case Con{a, Con{b, Con{c, r}}}:
      ({==}, ({==}, {==}))

# What an inlet's count says about the first tick and about the rest.
def split(e: G.After, h: S.Haul, +i: Nat, +c: Bool, +gn: Nat, +gp: Nat, +g: Nat, +mt: G.Plant, +m: G.Plant, +rest: +List<S.Haul>, +ec: {S.nth_bool(S.brings_of(h), i) == c : Bool},
  +y: M.Yes(S.settles(L.look(i, h, L.live_state(G.after(mt, e))) <> L.seen(rest, i, m, L.live_state(G.after(mt, e))), R.Rate{gn, gp}, g))) ->
    M.Both(T.Le(Wh.owes(Ne.lev(e, i), gn, gp, c, g), gp), M.Yes(S.settles(L.seen(rest, i, m, L.live_state(G.after(mt, e))), R.Rate{gn, gp}, Wh.owes(Ne.lev(e, i), gn, gp, c, g)))):
  match e h:
    case G.After{+q, sold} S.Haul{+bs}:
      +z = {(%ec : M.Yes(Nat.is_le(Wh.owes(S.nth_nat(L.levels_of(q), i), gn, gp, _, g), gp) && S.settles(L.seen(rest, i, m, q), R.Rate{gn, gp}, Wh.owes(S.nth_nat(L.levels_of(q), i), gn, gp, _, g))); y) : M.Yes(Nat.is_le(Wh.owes(S.nth_nat(L.levels_of(q), i), gn, gp, c, g), gp) && S.settles(L.seen(rest, i, m, q), R.Rate{gn, gp}, Wh.owes(S.nth_nat(L.levels_of(q), i), gn, gp, c, g)))}
      (M.left(Nat.is_le(Wh.owes(S.nth_nat(L.levels_of(q), i), gn, gp, c, g), gp), S.settles(L.seen(rest, i, m, q), R.Rate{gn, gp}, Wh.owes(S.nth_nat(L.levels_of(q), i), gn, gp, c, g)), z),
        M.right(Nat.is_le(Wh.owes(S.nth_nat(L.levels_of(q), i), gn, gp, c, g), gp), S.settles(L.seen(rest, i, m, q), R.Rate{gn, gp}, Wh.owes(S.nth_nat(L.levels_of(q), i), gn, gp, c, g)), z))

# In the very first tick a mixer visited before its node has no power.
def cold_of(late: Bool, warm: Bool, +clock: Nat, +lag: Nat, +top: Nat, h: Lo.Cold(warm, lag, top)) -> Lo.Cold(Lo.power(late, B.tick_of(B.later(clock), warm)), lag, top):
  match late:
    case False{}:
      Unit{}
    case True{}:
      match warm:
        case True{}:
          Unit{}
        case False{}:
          h

# A tick that took a full craft step counts.
def counts(wk: Nat, +p: U32, +p0: U32, h: Lo.Did(0n, wk, p, p0, M.Float{})) -> T.Le(wk, M.ones(U32.is_eq(p, L.paced(13421773, 1073741824, p0)))):
  match wk:
    case 0n:
      A.zero_le(M.ones(U32.is_eq(p, L.paced(13421773, 1073741824, p0))))
    case 1n++k:
      (h1, +h2) = h
      %Equal.sym(Nat, k, 0n, h1) : T.Le(1n+_, M.ones(U32.is_eq(p, L.paced(13421773, 1073741824, p0))))
      %Equal.sym(U32, p, L.paced(13421773, 1073741824, p0), h2) : T.Le(1n, M.ones(U32.is_eq(_, L.paced(13421773, 1073741824, p0))))
      %Equal.sym(Bool, U32.is_eq(L.paced(13421773, 1073741824, p0), L.paced(13421773, 1073741824, p0)), True{}, M.u32_same(L.paced(13421773, 1073741824, p0))) : T.Le(1n, M.ones(_))
      {==}

'''
RD = '+r0: R.Rate, +r1: R.Rate, +r2: R.Rate'
FEEDS = '[' + ', '.join(f'G.Feed{{Some{{{b[1]}n}}, Game.{b[3]}{{}}, {b[4]}n, {b[2]}n, r{b[2]}}}' for b in BE) + ']'
s += f'''# The print as a plant, whatever rates its inlets are connected for. nm: the maker that is counted.
def plant(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, {RD}, +nm: Nat) -> G.Plant:
  G.Plant{{{PARTS}, {FEEDS}, nm}}

'''
MA = lambda tm, nm: f'plant({tm}, late, codes, r0, r1, r2, {nm})'
MT = lambda tm, nm: f'G.Plant{{Se.parts({tm}, late, codes), Tk.feeds(b0_of(h), b1_of(h), b2_of(h)), {nm}}}'
FX = f'{ENV}, {NUM}, {EW}, {GU}, {RD}, {FACTS2}, {GF}, {HM}'
def kind(nm, tm, gauge, out, unit, tail, start, konst, doc):
    fx = FX.replace('+tm: M.Timing, ', ''); fa = A(fx)
    NN = NUM_A = A(NUM)
    st = 'Wh.state_of(u, clock, warm)'
    m = MA(tm, gauge)
    q = lambda u, gs: f'Wh.Quiet_id({tm}, {NN}, ew0, ew1, ew2, {gs}, {u})'
    seen = lambda w, x: ', '.join(f'+e{i}: M.Yes(S.settles(L.seen({w}, {i}n, {m}, {x}), R.Rate{{gn{i}, gp{i}}}, g{i}))' for i in range(3))
    claim = lambda w, u, x: f'T.Le(Nat.add({start}({u}), Nat.mul(N, S.ticks({w}))), Nat.add(Nat.mul({unit}, L.gained(~{out}, {w}, {m}, {x})), {konst}))'
    # the opened state
    OP = 'Wh.Id{a, s, c, p, tn, On.Bt{b1, low1, n1}, O, On.Bt{b0, low0, n0}, On.Bt{b2, low2, n2}, x, y, z, order, r, lag, lagS, l0, l1, l2}'
    OPD = 'Wh.Id{+a, +s, +c, +p, +tn, On.Bt{+b1, +low1, +n1}, +O, On.Bt{+b0, +low0, +n0}, On.Bt{+b2, +low2, +n2}, +x, +y, +z, +order, +r, +lag, +lagS, +l0, +l1, +l2}'
    sub = lambda t: t.replace('c0', 'b0_of(h)').replace('c1', 'b1_of(h)').replace('c2', 'b2_of(h)')
    def tick(gauge):  # the tick's result, gauge doesn't matter
        t = TICK
        for i in range(3): t = t.replace(f'c{i}', f'b{i}_of(h)')
        return t.replace('Se.parts(tm,', f'Se.parts({tm},').replace(', 0n}, G.State', f', {gauge}}}, G.State')
    EE = tick(gauge)
    args = ', '.join({'tm': tm, 'c0': 'b0_of(h)', 'c1': 'b1_of(h)', 'c2': 'b2_of(h)'}.get(n, n) for n in names(ALL))
    G_ = [f'Wh.owes(Ne.lev({EE}, {i}n), gn{i}, gp{i}, b{i}_of(h), g{i})' for i in range(3)]
    mt = MT(tm, gauge)
    def Good(i): return f'M.Both(T.Le({G_[i]}, gp{i}), M.Yes(S.settles(L.seen(rest, {i}n, {m}, L.live_state(G.after({mt}, {EE}))), R.Rate{{gn{i}, gp{i}}}, {G_[i]})))'
    BT = '+h: S.Haul, +rest: +List<S.Haul>'
    SDX = g['SD'] + ', +r: Nat, +lag: Nat, +lagS: Nat'
    opened = f'Wh.state_of({OP}, clock, warm)'
    P = f'{fx}, {GD}, +clock: Nat, +warm: Bool'
    nxt = f"Ne.On_it({tm}, {NN}, ew0, ew1, ew2, {GUA}, b0_of(h), b1_of(h), b2_of(h), g0, g1, g2, B.later(clock), p, Nat.add(lagS, N), Nat.add(lag, N), {EE})"
    k = f'''# ---- {doc} ----

'''
    k += f'''def {nm}(w: +List<S.Haul>, {P}, u: Wh.Id, +qu: {q('u', 'g0, g1, g2')}, +cw: Lo.Cold(warm, Nat.add(Wh.lag_of(u), N), top), {seen('w', st)}) ->
    {claim('w', 'u', st)}:
  match w:
    case Nil{{}}:
      {nm}_end({fa}, g0, g1, g2, u, qu)
    case Con{{+h, +rest}}:
      match u:
        case {OPD}:
          +bt = {{bits(S.brings_of(h)) : M.Both({{S.nth_bool(S.brings_of(h), 0n) == b0_of(h) : Bool}}, M.Both({{S.nth_bool(S.brings_of(h), 1n) == b1_of(h) : Bool}}, {{S.nth_bool(S.brings_of(h), 2n) == b2_of(h) : Bool}}))}}
''' + ''.join(f'''          +t{i} = {{split({EE}, h, {i}n, b{i}_of(h), gn{i}, gp{i}, g{i}, {mt}, {m}, rest, bit{i}(S.brings_of(h), bt), e{i}) : {Good(i)}}}
''' for i in range(3)) + ''.join(f'''          +s{i} = {{M.snd(T.Le({G_[i]}, gp{i}), M.Yes(S.settles(L.seen(rest, {i}n, {m}, L.live_state(G.after({mt}, {EE}))), R.Rate{{gn{i}, gp{i}}}, {G_[i]})), t{i}) : M.Yes(S.settles(L.seen(rest, {i}n, {m}, L.live_state(G.after({mt}, {EE}))), R.Rate{{gn{i}, gp{i}}}, {G_[i]}))}}
''' for i in range(3)) + f'''          {nm}_step({args}, h, rest, r0, r1, r2, Ne.next({args}, qu, cold_of(late, warm, clock, Nat.add(lag, N), top, cw), ({', '.join(('(' if i == 1 else '') + f"M.fst(T.Le({G_[i]}, gp{i}), M.Yes(S.settles(L.seen(rest, {i}n, {m}, L.live_state(G.after({mt}, {EE}))), R.Rate{{gn{i}, gp{i}}}, {G_[i]})), t{i})" for i in range(3))}))),
            u2 => q2 => sold => wk => eq => {nm}(rest, {fa}, {', '.join(G_)}, B.later(clock), True{{}}, u2, q2, Unit{{}}, ''' + ', '.join(f'''(%eq : M.Yes(S.settles(L.seen(rest, {i}n, {m}, L.live_state(G.after({mt}, _))), R.Rate{{gn{i}, gp{i}}}, {G_[i]})); s{i})''' for i in range(3)) + '''))

'''
    ALLX = ', '.join(p for p in [ALL.replace('+tm: M.Timing, ', '').replace(', ' + CD, '')])
    EA = ', '.join(n for n in names(ALL) if n not in ('tm', 'c0', 'c1', 'c2'))
    args2 = args
    return k, dict(q=q, G_=G_, EE=EE, m=m, mt=mt, nxt=nxt, fa=fa, fx=fx, claim=claim, OP=OP, opened=opened, ALLX=ALLX, EA=EA, args=args)
def stepdef(nm, tm, d, unit, start, konst, out, body):
    # in the step the arrivals are h, the caller passes every value of ALL (without the timing) with c_i = b_i_of(h)
    q, G_, EE, m, mt = d['q'], d['G_'], d['EE'], d['m'], d['mt']
    st2 = 'Wh.state_of(u2, B.later(clock), True{})'
    return f'''def {nm}_step({ALL.replace('+tm: M.Timing', '+tm0: M.Timing').replace(CD, '+c0: Bool, +c1: Bool, +c2: Bool')}, +h: S.Haul, +rest: +List<S.Haul>, {RD}, nx: {d['nxt']},
  k: @+u2: Wh.Id -> @+q2: {q('u2', ', '.join(G_))} -> @+sold: Nat -> @+wk: Nat -> @+eq: {{{EE} == G.After{{{st2}, sold}} : G.After}} -> {d['claim']('rest', 'u2', st2)}) ->
    {d['claim']('Con{h, rest}', d['OP'], d['opened'])}:
  (+u2, r0a) = nx
  (+sold, r1a) = r0a
  (+wk, r2a) = r1a
  (+eq, r3a) = r2a
  (+q2, r4a) = r3a
  (+hs, r5a) = r4a
  (+hl, di) = r5a
{body(d, st2)}

'''
s += ''.join(f'''def bit{i}(+bs: +List<Bool>, b: M.Both({{S.nth_bool(bs, 0n) == S.head_bool(bs) : Bool}}, M.Both({{S.nth_bool(bs, 1n) == S.head_bool(S.tail_bool(bs)) : Bool}}, {{S.nth_bool(bs, 2n) == S.head_bool(S.tail_bool(S.tail_bool(bs))) : Bool}}))) -> {{S.nth_bool(bs, {i}n) == S.head_bool({['bs', 'S.tail_bool(bs)', 'S.tail_bool(S.tail_bool(bs))'][i]}) : Bool}}:
  (x0, r) = b
  (x1, x2) = r
  x{i}

''' for i in range(3))
XS = 'Nat.add(top, Nat.add(Nat.mul(3n, V), Nat.mul(79n, D)))'
def body_s(d, st2):
    return f'''  %Equal.sym(G.After, {d['EE']}, G.After{{{st2}, sold}}, eq) :
    T.Le(Nat.add(lagS, Nat.mul(N, S.ticks(Con{{h, rest}}))), Nat.add(Nat.mul(V, Nat.add(G.report_of(_), L.gained(~G.report, rest, {d['m']}, L.live_state(G.after({d['mt']}, _))))), {XS}))
  sells_sum(N, S.ticks(rest), V, sold, L.gained(~G.report, rest, {d['m']}, {st2}), {XS}, lagS, Wh.lagS_of(u2), hs, k(u2, q2, sold, wk, eq))'''
def body_w(d, st2):
    return f'''  %Equal.sym(G.After, {d['EE']}, G.After{{{st2}, sold}}, eq) :
    T.Le(Nat.add(lag, Nat.mul(N, S.ticks(Con{{h, rest}}))), Nat.add(Nat.mul(D, Nat.add(L.between({d['opened']}, L.live_state(G.after({d['mt']}, _)), 9n), L.gained(~(q => L.work(q)), rest, {d['m']}, L.live_state(G.after({d['mt']}, _))))), top))
  works_sum(N, S.ticks(rest), D, wk, L.between({d['opened']}, {st2}, 9n), L.gained(~(q => L.work(q)), rest, {d['m']}, {st2}), top, lag, Wh.lag_of(u2), hl, seen_work(u2, clock, wk, a, s, c, p, tn, On.Bt{{b1, low1, n1}}, O, On.Bt{{b0, low0, n0}}, On.Bt{{b2, low2, n2}}, x, y, z, order, r, lag, lagS, l0, l1, l2, warm, di), k(u2, q2, sold, wk, eq))'''
OPS = QD
sums = f'''def sells_sum(+N: Nat, +t: Nat, +V: Nat, +sold: Nat, +g: Nat, +X: Nat, +a: Nat, +b: Nat, +h: T.Le(Nat.add(a, N), Nat.add(b, Nat.mul(sold, V))), +i: T.Le(Nat.add(b, Nat.mul(N, t)), Nat.add(Nat.mul(V, g), X))) -> T.Le(Nat.add(a, Nat.mul(N, 1n+t)), Nat.add(Nat.mul(V, Nat.add(sold, g)), X)):
  +e1 = {{A.le_of_eq(Nat.mul(N, 1n+t), Nat.add(N, Nat.mul(N, t)), A.mul_succ(N, t)) : T.Le(Nat.mul(N, 1n+t), Nat.add(N, Nat.mul(N, t)))}}
  +e2 = {{A.le_of_eq(Nat.add(Nat.mul(V, sold), Nat.mul(V, g)), Nat.mul(V, Nat.add(sold, g)), Equal.sym(Nat, Nat.mul(V, Nat.add(sold, g)), Nat.add(Nat.mul(V, sold), Nat.mul(V, g)), A.mul_add(V, sold, g))) : T.Le(Nat.add(Nat.mul(V, sold), Nat.mul(V, g)), Nat.mul(V, Nat.add(sold, g)))}}
  +e3 = {{A.le_of_eq(Nat.mul(sold, V), Nat.mul(V, sold), A.mul_comm(sold, V)) : T.Le(Nat.mul(sold, V), Nat.mul(V, sold))}}
  @lin{{{{ a + n1 <= vs + X ||| a + N <= b + sv :: h ||| b + nt <= vg + X :: i ||| n1 <= N + nt :: e1 ||| vS + vg <= vs :: e2 ||| sv <= vS :: e3 ||| n1 := Nat.mul(N, 1n+t) ||| nt := Nat.mul(N, t) ||| vs := Nat.mul(V, Nat.add(sold, g)) ||| vS := Nat.mul(V, sold) ||| vg := Nat.mul(V, g) ||| sv := Nat.mul(sold, V) }}}}

def works_sum(+N: Nat, +t: Nat, +D: Nat, +wk: Nat, +o: Nat, +g: Nat, +X: Nat, +a: Nat, +b: Nat, +h: T.Le(Nat.add(a, N), Nat.add(b, Nat.mul(wk, D))), +w: T.Le(wk, o), +i: T.Le(Nat.add(b, Nat.mul(N, t)), Nat.add(Nat.mul(D, g), X))) -> T.Le(Nat.add(a, Nat.mul(N, 1n+t)), Nat.add(Nat.mul(D, Nat.add(o, g)), X)):
  +m = {{A.mul_le_mul_r(wk, o, D, w) : T.Le(Nat.mul(wk, D), Nat.mul(o, D))}}
  sells_sum(N, t, D, o, g, X, a, b, @lin{{{{ a + N <= b + od ||| a + N <= b + wd :: h ||| wd <= od :: m ||| wd := Nat.mul(wk, D) ||| od := Nat.mul(o, D) }}}}, i)

# The mixer's step, as the law counts work.
def seen_work(u: Wh.Id, +clock: Nat, +wk: Nat, {', '.join(OPS.split(', '))}, +warm: Bool, di: Lo.Did(0n, wk, Wh.craft_of(u), p, M.Float{{}})) ->
    T.Le(wk, L.between(Wh.state_of(Wh.Id{{{A(OPS)}}}, clock, warm), Wh.state_of(u, B.later(clock), True{{}}), 9n)):
  match u:
    case Wh.Id{{+a2, +s2, +c2, +p2, +tn2, +S2, +O2, +L2, +C2, +x2, +y2, +z2, +order2, +rr2, +lag2, +lagS2, +m0, +m1, +m2}}:
      match S2 O2 L2 C2 S O L C:
        case On.Bt{{+b1, +w1, +n1}} On.Bt{{+b2, +w2, +n2}} On.Bt{{b3, w3, n3}} On.Bt{{b4, w4, n4}} On.Bt{{b5, w5, n5}} On.Bt{{b6, w6, n6}} On.Bt{{b7, w7, n7}} On.Bt{{b8, w8, n8}}:
          %Equal.sym(Nat, Nat.add(M.ones(U32.is_eq(p2, L.paced(13421773, 1073741824, p))), 0n), M.ones(U32.is_eq(p2, L.paced(13421773, 1073741824, p))), A.add_zero(M.ones(U32.is_eq(p2, L.paced(13421773, 1073741824, p))))) : T.Le(wk, _)
          counts(wk, p2, p, di)

'''
s += sums
QX = lambda tm, fx: f'{fx}, {GD}, u: Wh.Id, qu: Wh.Quiet_id({tm}, {A(NUM)}, ew0, ew1, ew2, g0, g1, g2, u)'
OPEN_Q = '''  match u:
    case Wh.Id{+a, +s, +c, +p, +tn, +S, +O, +L, +C, +x, +y, +z, +order, +r, +lag, +lagS, +l0, +l1, +l2}:
      (od, x0) = qu
      (i0, x1) = x0
      (i1, x2) = x1
      (i2, x3) = x2
      (lf, x4) = x3
      (o1, x5) = x4
      (+lt, x6) = x5
      (se, x7) = x6
'''
k, d = kind('sells', 'M.Nominal{}', '0n', 'G.report', 'V', None, 'Wh.lagS_of', XS, 'What is sold, under Nominal timing')
s += f'''def held_most(O: On.Bt) -> T.Le(Lo.held(O), 3n):
  match O:
    case On.Bt{{Li.P0{{}}, low, n}}:
      {{==}}
@each P, vs in P1 | h0 || P2 | h0, h1 || P3 | h0, h1, h2
    case On.Bt{{Li.{{{{P}}}}{{{{{{vs}}}}}}, low, n}}:
      {{==}}
@end

def sells_end({QX('M.Nominal{}', d['fx'])}) -> T.Le(Nat.add(Wh.lagS_of(u), Nat.mul(N, 0n)), Nat.add(Nat.mul(V, 0n), {XS})):
{OPEN_Q}      sells_end.at(lagS, Nat.mul(r, D), lag, Lo.held(O), V, D, top, N, se, lt, held_most(O))

def works_end({QX('M.Float{}', d['fx'])}) -> T.Le(Nat.add(Wh.lag_of(u), Nat.mul(N, 0n)), Nat.add(Nat.mul(D, 0n), top)):
{OPEN_Q}      works_end.at(lag, D, top, N, lt)

'''
s = s.replace('def sells_end(', f'''def sells_end.at(+lagS: Nat, +rD: Nat, +lag: Nat, +n: Nat, +V: Nat, +D: Nat, +top: Nat, +N: Nat, +h: T.Le(Nat.add(lagS, rD), Nat.add(lag, Nat.add(Nat.mul(n, V), Nat.mul(79n, D)))), +lt: T.Le(lag, top), +hn: T.Le(n, 3n)) -> T.Le(Nat.add(lagS, Nat.mul(N, 0n)), Nat.add(Nat.mul(V, 0n), {XS})):
  +m = {{A.mul_le_mul_r(n, 3n, V, hn) : T.Le(Nat.mul(n, V), Nat.mul(3n, V))}}
  %Equal.sym(Nat, Nat.mul(N, 0n), 0n, A.mul_zero(N)) : T.Le(Nat.add(lagS, _), Nat.add(Nat.mul(V, 0n), {XS}))
  @lin{{{{ lagS + 0 <= v0 + (top + (3*V + 79*D)) ||| lagS + rD <= lag + (nV + 79*D) :: h ||| lag <= top :: lt ||| nV <= 3*V :: m ||| nV := Nat.mul(n, V) ||| v0 := Nat.mul(V, 0n) }}}}

def works_end.at(+lag: Nat, +D: Nat, +top: Nat, +N: Nat, +lt: T.Le(lag, top)) -> T.Le(Nat.add(lag, Nat.mul(N, 0n)), Nat.add(Nat.mul(D, 0n), top)):
  %Equal.sym(Nat, Nat.mul(N, 0n), 0n, A.mul_zero(N)) : T.Le(Nat.add(lag, _), Nat.add(Nat.mul(D, 0n), top))
  @lin{{{{ lag + 0 <= d0 + top ||| lag <= top :: lt ||| d0 := Nat.mul(D, 0n) }}}}

def sells_end(''', 1)
s += stepdef('sells', 'M.Nominal{}', d, 'V', 'Wh.lagS_of', XS, 'G.report', body_s) + k
k, d = kind('works', 'M.Float{}', '9n', '(q => L.work(q))', 'D', None, 'Wh.lag_of', 'top', 'What the mixer works, under Float timing')
s += stepdef('works', 'M.Float{}', d, 'D', 'Wh.lag_of', 'top', '(q => L.work(q))', body_w) + k
open(f'{HERE}/src_bend/PyraRuns.bend', 'w').write(s)
