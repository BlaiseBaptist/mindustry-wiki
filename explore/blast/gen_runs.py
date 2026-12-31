# Writes explore/blast/src_bend/BlastRuns.bend: the 4x2 of BlastOne.bend over any arrivals.
import os
HERE = os.path.dirname(os.path.abspath(__file__))
g = {'__file__': f'{HERE}/gen_whole.py'}; exec(open(f'{HERE}/gen_whole.py').read(), g)
for k in ('A', 'NUM', 'ENV', 'EW', 'GU', 'GUA', 'GD', 'CD', 'FACTS2', 'GF', 'HM', 'QD', 'names', 'TICK', 'ALL', 'PARTS', 'HEAD', 'opn'): globals()[k] = g[k]
s = HEAD.replace('IMPORTS', 'import ./BlastNext.bend as Ne\nimport ./BlastWhole.bend as Wh\nimport ./PyraRuns.bend as Pr') + '''# The 4x2 of BlastOne.bend over any arrivals that keep the guarantee: what it sells under
# Nominal timing and what the mixer works under Float never fall behind by more than a constant.
# Written by explore/blast/gen_runs.py and fill.py.

'''
RD = '+r0: R.Rate, +r1: R.Rate'
s += f'''# The print as a plant, whatever rates its inlets are connected for. nm: the maker that is counted.
def plant(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, {RD}, +nm: Nat) -> G.Plant:
  G.Plant{{{PARTS}, [G.Feed{{Some{{1n}}, Game.East{{}}, 5n, 0n, r0}}, G.Feed{{Some{{2n}}, Game.East{{}}, 6n, 2n, r1}}], nm}}

# The mixer's step, as the law counts work.
def seen_work(u: Wh.Id, +clock: Nat, +wk: Nat, {QD}, +warm: Bool, di: Lo.Did(0n, wk, Wh.craft_of(u), p, M.Float{{}})) ->
    T.Le(wk, L.between(Wh.state_of(Wh.Id{{{A(QD)}}}, clock, warm), Wh.state_of(u, B.later(clock), True{{}}), 10n)):
  match u:
    case Wh.Id{{+s2, +c2, +p2, +tn2, +S2, +C2, +O2, +x2, +y2, +order2, +rr2, +lag2, +lagS2, +m0, +m1}}:
      match S2 C2 O2 S C O:
        case On.Bt{{+b1, +w1, +n1}} On.Bt{{+b2, +w2, +n2}} On.Bt{{b3, w3, n3}} On.Bt{{b4, w4, n4}} On.Bt{{b5, w5, n5}} On.Bt{{b6, w6, n6}}:
          %Equal.sym(Nat, Nat.add(M.ones(U32.is_eq(p2, L.paced(13421773, 1073741824, p))), 0n), M.ones(U32.is_eq(p2, L.paced(13421773, 1073741824, p))), A.add_zero(M.ones(U32.is_eq(p2, L.paced(13421773, 1073741824, p))))) : T.Le(wk, _)
          Pr.counts(wk, p2, p, di)

'''
FX = f'{ENV}, {NUM}, {EW}, {GU}, {RD}, {FACTS2}, {GF}, {HM}'
XS = 'Nat.add(top, Nat.add(Nat.mul(3n, V), Nat.mul(79n, D)))'
OP = 'Wh.Id{s, c, p, tn, On.Bt{b0, low0, n0}, On.Bt{b1, low1, n1}, O, x, y, order, r, lag, lagS, l0, l1}'
OPD = 'Wh.Id{+s, +c, +p, +tn, On.Bt{+b0, +low0, +n0}, On.Bt{+b1, +low1, +n1}, +O, +x, +y, +order, +r, +lag, +lagS, +l0, +l1}'
BI = {'c0': 'Pr.b0_of(h)', 'c1': 'Pr.b1_of(h)'}
OPQ = f'''  match u:
    case Wh.Id{{{', '.join('+' + n for n in names(QD))}}}:
{opn('qu', ['od', 'i0', 'i1', 'lf', 'o1', '+lt', 'se', 'ee'], '      ')}'''
def kind(nm, tm, gauge, out, unit, start, konst, doc, end, body):
    fa = A(FX.replace('+tm: M.Timing, ', '')); fx = FX.replace('+tm: M.Timing, ', ''); NN = A(NUM)
    st = 'Wh.state_of(u, clock, warm)'; m = f'plant({tm}, late, codes, r0, r1, {gauge})'
    q = lambda u, gs: f'Wh.Quiet_id({tm}, {NN}, ew0, ew1, {gs}, {u})'
    seen = lambda w, x: ', '.join(f'+e{i}: M.Yes(S.settles(L.seen({w}, {i}n, {m}, {x}), R.Rate{{gn{i}, gp{i}}}, g{i}))' for i in range(2))
    claim = lambda w, u, x: f'T.Le(Nat.add({start}({u}), Nat.mul(N, S.ticks({w}))), Nat.add(Nat.mul({unit}, L.gained(~{out}, {w}, {m}, {x})), {konst}))'
    EE = TICK
    for a, b in BI.items(): EE = EE.replace(a, b)
    EE = EE.replace('Se.parts(tm,', f'Se.parts({tm},').replace(', 0n}, G.State', f', {gauge}}}, G.State').replace('s, c, p', 's, c, p')
    args = ', '.join({'tm': tm, **BI}.get(n, n) for n in names(ALL))
    G_ = [f'Pw.owes(Pn.lev({EE}, {i}n), gn{i}, gp{i}, Pr.b{i}_of(h), g{i})' for i in range(2)]
    mt = f'G.Plant{{Se.parts({tm}, late, codes), Bf.feeds(Pr.b0_of(h), Pr.b1_of(h)), {gauge}}}'
    OK = lambda i, e: f'M.Yes(S.settles(L.seen(rest, {i}n, {m}, L.live_state(G.after({mt}, {e}))), R.Rate{{gn{i}, gp{i}}}, {G_[i]}))'
    LE = lambda i: f'T.Le({G_[i]}, gp{i})'
    st2 = 'Wh.state_of(u2, B.later(clock), True{})'
    d = dict(EE=EE, m=m, mt=mt, opened=f'Wh.state_of({OP}, clock, warm)', st2=st2)
    nxt = f'Ne.On_it({tm}, {NN}, ew0, ew1, {GUA}, Pr.b0_of(h), Pr.b1_of(h), g0, g1, B.later(clock), p, Nat.add(lagS, N), Nat.add(lag, N), {EE})'
    r = f'''# ---- {doc} ----

def {nm}_end({fx}, {GD}, u: Wh.Id, qu: {q('u', 'g0, g1')}) -> T.Le(Nat.add({start}(u), Nat.mul(N, 0n)), Nat.add(Nat.mul({unit}, 0n), {konst})):
{OPQ}      {end}

def {nm}_step({ALL.replace('+tm: M.Timing', '+tm0: M.Timing')}, +h: S.Haul, +rest: +List<S.Haul>, {RD}, nx: {nxt},
  k: @+u2: Wh.Id -> @+q2: {q('u2', ', '.join(G_))} -> @+sold: Nat -> @+wk: Nat -> @+eq: {{{EE} == G.After{{{st2}, sold}} : G.After}} -> {claim('rest', 'u2', st2)}) ->
    {claim('Con{h, rest}', OP, d['opened'])}:
  (+u2, r0a) = nx
  (+sold, r1a) = r0a
  (+wk, r2a) = r1a
  (+eq, r3a) = r2a
  (+q2, r4a) = r3a
  (+hs, r5a) = r4a
  (+hl, di) = r5a
{body(d)}

def {nm}(w: +List<S.Haul>, {fx}, {GD}, +clock: Nat, +warm: Bool, u: Wh.Id, +qu: {q('u', 'g0, g1')}, +cw: Lo.Cold(warm, Nat.add(Wh.lag_of(u), N), top), {seen('w', st)}) ->
    {claim('w', 'u', st)}:
  match w:
    case Nil{{}}:
      {nm}_end({fa}, g0, g1, u, qu)
    case Con{{+h, +rest}}:
      match u:
        case {OPD}:
''' + ''.join(f'''          +t{i} = {{Pr.split({EE}, h, {i}n, Pr.b{i}_of(h), gn{i}, gp{i}, g{i}, {mt}, {m}, rest, Pr.bit{i}(S.brings_of(h), Pr.bits(S.brings_of(h))), e{i}) : M.Both({LE(i)}, {OK(i, EE)})}}
          +s{i} = {{M.snd({LE(i)}, {OK(i, EE)}, t{i}) : {OK(i, EE)}}}
''' for i in range(2)).replace('s0 =', 'z0 =').replace('s1 =', 'z1 =') + f'''          {nm}_step({args}, h, rest, r0, r1, Ne.next({args}, qu, Pr.cold_of(late, warm, clock, Nat.add(lag, N), top, cw), ({', '.join(f"M.fst({LE(i)}, {OK(i, EE)}, t{i})" for i in range(2))})),
            u2 => q2 => sold => wk => eq => {nm}(rest, {fa}, {', '.join(G_)}, B.later(clock), True{{}}, u2, q2, Unit{{}}, {', '.join(f'(%eq : {OK(i, "_")}; z{i})' for i in range(2))}))

'''
    return r
def body_s(d):
    return f'''  %Equal.sym(G.After, {d['EE']}, G.After{{{d['st2']}, sold}}, eq) :
    T.Le(Nat.add(lagS, Nat.mul(N, S.ticks(Con{{h, rest}}))), Nat.add(Nat.mul(V, Nat.add(G.report_of(_), L.gained(~G.report, rest, {d['m']}, L.live_state(G.after({d['mt']}, _))))), {XS}))
  Pr.sells_sum(N, S.ticks(rest), V, sold, L.gained(~G.report, rest, {d['m']}, {d['st2']}), {XS}, lagS, Wh.lagS_of(u2), hs, k(u2, q2, sold, wk, eq))'''
def body_w(d):
    WO = '~(q => L.work(q))'
    return f'''  %Equal.sym(G.After, {d['EE']}, G.After{{{d['st2']}, sold}}, eq) :
    T.Le(Nat.add(lag, Nat.mul(N, S.ticks(Con{{h, rest}}))), Nat.add(Nat.mul(D, Nat.add(L.between({d['opened']}, L.live_state(G.after({d['mt']}, _)), 10n), L.gained({WO}, rest, {d['m']}, L.live_state(G.after({d['mt']}, _))))), top))
  Pr.works_sum(N, S.ticks(rest), D, wk, L.between({d['opened']}, {d['st2']}, 10n), L.gained({WO}, rest, {d['m']}, {d['st2']}), top, lag, Wh.lag_of(u2), hl, seen_work(u2, clock, wk, s, c, p, tn, On.Bt{{b0, low0, n0}}, On.Bt{{b1, low1, n1}}, O, x, y, order, r, lag, lagS, l0, l1, warm, di), k(u2, q2, sold, wk, eq))'''
s += kind('sells', 'M.Nominal{}', '0n', 'G.report', 'V', 'Wh.lagS_of', XS, 'What is sold, under Nominal timing', 'Pr.sells_end.at(lagS, Nat.mul(r, D), lag, Lo.held(O), V, D, top, N, se, lt, Pr.held_most(O))', body_s)
s += kind('works', 'M.Float{}', '10n', '(q => L.work(q))', 'D', 'Wh.lag_of', 'top', 'What the mixer works, under Float timing', 'Pr.works_end.at(lag, D, top, N, lt)', body_w)
open(f'{HERE}/src_bend/BlastRuns.bend', 'w').write(s)
