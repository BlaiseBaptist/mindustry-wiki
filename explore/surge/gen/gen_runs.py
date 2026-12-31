# Writes src_bend/SurgeRuns.bend: the 5x3 over any arrivals.
import io, contextlib
from loopdefs import *
import re
import gen_tick as g
from gen_tick import NUM, NUMA, EW, EWA, GD, GA, GU, GUA, FACTS2, GF, HM, ALL, ALLA, QD, QA, QL, TICK, topnames, kwk, IM, CB
src = open(f'{HERE}/pyra_runs.src').read()
def tl(i): # the i-th arrival, from the list bs
    t = 'bs'
    for _ in range(i - 1): t = f'S.tail_bool({t})'
    return f'S.head_bool({t})'
BITS = nest([f'{{S.nth_bool(bs, {i - 1}n) == {tl(i)} : Bool}}' for i in I])
ALLEQ = nest(['{==}'] * 4, '')
s = imports(*IM, 'Tk', 'Wh', 'Ne') + '''
# The 5x3 over any arrivals that keep the guarantee: what it sells under Nominal
# timing and what the smelter works under Float never fall behind by more than a constant.
# Written by explore/surge/gen/gen_runs.py and fill.py.

''' + ''.join(f"def b{i}_of(h: S.Haul) -> Bool:\n  {tl(i).replace('bs', 'S.brings_of(h)')}\n\n" for i in I) + f'''def bits(+bs: +List<Bool>) -> {BITS}:
  match bs:
''' + ''.join(f"    case {p}:\n      {ALLEQ}\n" for p in ('Nil{}', 'Con{a, Nil{}}', 'Con{a, Con{b, Nil{}}}', 'Con{a, Con{b, Con{c, Nil{}}}}', 'Con{a, Con{b, Con{c, Con{d, r}}}}')) + '\n'
s += src[src.index("# What an inlet's count says"):src.index("'''\nRD = ")].replace('A mixer', 'A smelter').replace('Lo.Cold', 'Iv.Cold').replace('Lo.power', 'Iv.power').replace('Lo.Did', 'Iv.Did').replace('13421773', '7158279').replace('1073741824', '536870912').replace('a mixer', 'a smelter')
for i in I:
    s += f"def bit{i}(+bs: +List<Bool>, b: {BITS}) -> {{S.nth_bool(bs, {i - 1}n) == {tl(i)} : Bool}}:\n"
    pv = 'b'
    for j in I[:i]:
        if j < 4: s += f'  (y{j}, z{j}) = {pv}\n'; pv = f'z{j}'
    s += f"  {'y%d' % i if i < 4 else 'z3'}\n\n"
RAD = ', '.join(f'+ra{i}: R.Rate' for i in I); RAA = ', '.join(L('ra'))
FEEDS = '[' + ', '.join(f'G.Feed{{Some{{{i}n}}, Game.{ROT[i]}{{}}, {BACK[i]}n, {i - 1}n, ra{i}}}' for i in I) + ']'
s += f'''# The print as a plant, whatever rates its inlets are connected for. nm: the maker that is counted.
def plant(+tm: M.Timing, +late: Bool, +codes: +List<Nat>, {RAD}, +nm: Nat) -> G.Plant:
  G.Plant{{{PP}, {FEEDS}, nm}}

'''
BO = {f'c{i}': f'b{i}_of(h)' for i in I}
FX = f'+late: Bool, +codes: +List<Nat>, {NUM}, {EW}, {GU}, {RAD}, {FACTS2}, {GF}, {HM}'; fa = ', '.join(topnames(FX))
XSb = 'Nat.add(top, Nat.add(Nat.mul(3n, V), Nat.mul(74n, D)))'
k = src[src.index("sums = f'''def sells_sum") + len("sums = f'''"):src.index("# The mixer's step, as the law counts work.")].replace('{{', '{').replace('}}', '}')
s += k
OPEN = {f'B{i}': f'On.Bt{{b{i}, low{i}, n{i}}}' for i in I}
s += f'''# The smelter's step, as the law counts work.
def seen_work(u: Wh.Id, +clock: Nat, +wk: Nat, {', '.join(f"{'+' if n not in BS + ['O'] else ''}{n}: {t}" for n, t in QL)}, +warm: Bool, di: Iv.Did(0n, wk, Wh.craft_of(u), p, M.Float{{}})) ->
    T.Le(wk, L.between(Wh.state_of(Wh.Id{{{QA}}}, clock, warm), Wh.state_of(u, B.later(clock), True{{}}), 7n)):
  match u:
    case Wh.Id{{{', '.join('+' + n + '_' for n, _ in QL)}}}:
      match {' '.join(b + '_' for b in BS + ['O'])} {' '.join(BS + ['O'])}:
        case {' '.join(f'On.Bt{{+h{j}, +l_{j}, +m{j}}}' for j in range(10))}:
          %Equal.sym(Nat, Nat.add(M.ones(U32.is_eq(p_, L.paced(7158279, 536870912, p))), 0n), M.ones(U32.is_eq(p_, L.paced(7158279, 536870912, p))), A.add_zero(M.ones(U32.is_eq(p_, L.paced(7158279, 536870912, p))))) : T.Le(wk, _)
          counts(wk, p_, p, di)

def held_most(O: On.Bt) -> T.Le(Iv.held(O), 3n):
  match O:
''' + ''.join(f"    case On.Bt{{Li.P{k}{{{', '.join('h%d' % j for j in range(k))}}}, low, n}}:\n      {{==}}\n" for k in range(4)) + '\n'
ends = src[src.index("s = s.replace('def sells_end(', f'''") + len("s = s.replace('def sells_end(', f'''"):src.index("def sells_end(''', 1)")]
s += ends.replace('{XS}', XSb).replace('{{', '{').replace('}}', '}').replace('79', '74')
OPENQ = f'''  match u:
    case Wh.Id{{{', '.join('+' + n for n, _ in QL)}}}:
      (od, y0) = qu
      (i1, y1) = y0
      (i2, y2) = y1
      (i3, y3) = y2
      (i4, y4) = y3
      (lf, y5) = y4
      (o1, y6) = y5
      (+lt, y7) = y6
      (se, y8) = y7
'''
for nm, tm, start, konst, unit, fin in (('sells', 'M.Nominal{}', 'Wh.lagS_of', XSb, 'V', 'sells_end.at(lagS, Nat.mul(r, D), lag, Iv.held(O), V, D, top, N, se, lt, held_most(O))'), ('works', 'M.Float{}', 'Wh.lag_of', 'top', 'D', 'works_end.at(lag, D, top, N, lt)')):
    s += f'''def {nm}_end({FX}, {GD}, u: Wh.Id, qu: Wh.Quiet_id({tm}, {NUMA}, {EWA}, {GA}, u)) -> T.Le(Nat.add({start}(u), Nat.mul(N, 0n)), Nat.add(Nat.mul({unit}, 0n), {konst})):
{OPENQ}      {fin}

'''
def kind(nm, tm, gauge, out, unit, start, konst, doc):
    st = 'Wh.state_of(u, clock, warm)'; m = f'plant({tm}, late, codes, {RAA}, {gauge})'
    q = lambda u, gs: f'Wh.Quiet_id({tm}, {NUMA}, {EWA}, {gs}, {u})'
    seen = lambda w, x: ', '.join(f'+e{i}: M.Yes(S.settles(L.seen({w}, {i - 1}n, {m}, {x}), R.Rate{{gn{i}, gp{i}}}, g{i}))' for i in I)
    claim = lambda w, u, x: f'T.Le(Nat.add({start}({u}), Nat.mul(N, S.ticks({w}))), Nat.add(Nat.mul({unit}, L.gained(~{out}, {w}, {m}, {x})), {konst}))'
    qa = lambda pre='': ', '.join((f'On.Bt{{{pre}b{n[1]}, {pre}low{n[1]}, {pre}n{n[1]}}}' if n in BS else pre + n) for n, _ in QL)
    OP = f'Wh.Id{{{qa()}}}'; OPD = f'Wh.Id{{{qa("+")}}}'; opened = f'Wh.state_of({OP}, clock, warm)'
    t = TICK
    for i in I: t = re.sub(rf'\bc{i}\b', f'b{i}_of(h)', t)
    EE = t.replace('Se.parts(tm,', f'Se.parts({tm},').replace(', 0n}, G.State', f', {gauge}}}, G.State')
    mt = f"G.Plant{{Se.parts({tm}, late, codes), Tk.feeds({', '.join(f'b{i}_of(h)' for i in I)}), {gauge}}}"
    args = ', '.join({'tm': tm, **BO}.get(n, n) for n in topnames(ALL))
    G_ = {i: f'Wh.owes(Ne.lev({EE}, {i - 1}n), gn{i}, gp{i}, b{i}_of(h), g{i})' for i in I}; GS = ', '.join(G_[i] for i in I)
    A1 = lambda i: f'T.Le({G_[i]}, gp{i})'
    A2 = lambda i, e=EE: f'M.Yes(S.settles(L.seen(rest, {i - 1}n, {m}, L.live_state(G.after({mt}, {e}))), R.Rate{{gn{i}, gp{i}}}, {G_[i]}))'
    nxt = f"Ne.On_it({tm}, {NUMA}, {EWA}, {GUA}, {', '.join(f'b{i}_of(h)' for i in I)}, {GA}, B.later(clock), p, Nat.add(lagS, N), Nat.add(lag, N), {EE})"
    st2 = 'Wh.state_of(u2, B.later(clock), True{})'
    if nm == 'sells':
        last = f'''    T.Le(Nat.add(lagS, Nat.mul(N, S.ticks(Con{{h, rest}}))), Nat.add(Nat.mul(V, Nat.add(G.report_of(_), L.gained(~G.report, rest, {m}, L.live_state(G.after({mt}, _))))), {XSb}))
  sells_sum(N, S.ticks(rest), V, sold, L.gained(~G.report, rest, {m}, {st2}), {XSb}, lagS, Wh.lagS_of(u2), hs, k(u2, qn, sold, wk, eq))'''
    else:
        last = f'''    T.Le(Nat.add(lag, Nat.mul(N, S.ticks(Con{{h, rest}}))), Nat.add(Nat.mul(D, Nat.add(L.between({opened}, L.live_state(G.after({mt}, _)), 7n), L.gained(~(q => L.work(q)), rest, {m}, L.live_state(G.after({mt}, _))))), top))
  works_sum(N, S.ticks(rest), D, wk, L.between({opened}, {st2}, 7n), L.gained(~(q => L.work(q)), rest, {m}, {st2}), top, lag, Wh.lag_of(u2), hl, seen_work(u2, clock, wk, {qa()}, warm, di), k(u2, qn, sold, wk, eq))'''
    return f'''# ---- {doc} ----

def {nm}_step({ALL.replace('+tm: M.Timing', '+tm0: M.Timing')}, +h: S.Haul, +rest: +List<S.Haul>, {RAD}, nx: {nxt},
  k: @+u2: Wh.Id -> @+qn: {q('u2', GS)} -> @+sold: Nat -> @+wk: Nat -> @+eq: {{{EE} == G.After{{{st2}, sold}} : G.After}} -> {claim('rest', 'u2', st2)}) ->
    {claim('Con{h, rest}', OP, opened)}:
  (+u2, r0a) = nx
  (+sold, r1a) = r0a
  (+wk, r2a) = r1a
  (+eq, r3a) = r2a
  (+qn, r4a) = r3a
  (+hs, r5a) = r4a
  (+hl, di) = r5a
  %Equal.sym(G.After, {EE}, G.After{{{st2}, sold}}, eq) :
{last}

def {nm}(w: +List<S.Haul>, {FX}, {GD}, +clock: Nat, +warm: Bool, u: Wh.Id, +qu: {q('u', GA)}, +cw: Iv.Cold(warm, Nat.add(Wh.lag_of(u), N), top), {seen('w', st)}) ->
    {claim('w', 'u', st)}:
  match w:
    case Nil{{}}:
      {nm}_end({fa}, {GA}, u, qu)
    case Con{{+h, +rest}}:
      match u:
        case {OPD}:
          +bt = {{bits(S.brings_of(h)) : {BITS.replace('bs', 'S.brings_of(h)')}}}
''' + ''.join(f'''          +t{i} = {{split({EE}, h, {i - 1}n, b{i}_of(h), gn{i}, gp{i}, g{i}, {mt}, {m}, rest, bit{i}(S.brings_of(h), bt), e{i}) : M.Both({A1(i)}, {A2(i)})}}
          +s{i} = {{M.snd({A1(i)}, {A2(i)}, t{i}) : {A2(i)}}}
''' for i in I) + f'''          {nm}_step({args}, h, rest, {RAA}, Ne.next({args}, qu, cold_of(late, warm, clock, Nat.add(lag, N), top, cw), {nest([f'M.fst({A1(i)}, {A2(i)}, t{i})' for i in I], '')}),
            u2 => qn => sold => wk => eq => {nm}(rest, {fa}, {GS}, B.later(clock), True{{}}, u2, qn, Unit{{}}, {', '.join(f'(%eq : {A2(i, "_")}; s{i})' for i in I)}))

'''
s += kind('sells', 'M.Nominal{}', '0n', 'G.report', 'V', 'Wh.lagS_of', XSb, 'What is sold, under Nominal timing')
s += kind('works', 'M.Float{}', '7n', '(q => L.work(q))', 'D', 'Wh.lag_of', 'top', 'What the smelter works, under Float timing')
write('SurgeRuns', s)
