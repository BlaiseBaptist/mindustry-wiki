# Writes model/BlastChainClose.bend (the claim for the 4x3, for any tables of belt rows that pass
# the check), model/BlastChainAny.bend (the same with the tables put in) and model/BlastChainOne.bend
# (the best answer without an open argument).
from gen_runs import *
QV = {'qh': 'Nat.mul(40n, J)', 'qk': 'Nat.mul(80n, J)', 'CC': 'Nat.mul(280n, J)', 'topP': 'Nat.mul(719n, J)', 'topB': 'Nat.mul(801n, J)', 'mS': '35n', 'mK': '15n', 'mO': '29n', 'late': 'True{}', 'fO': '{==}'}
QL = {'qh': '40*J', 'qk': '80*J', 'CC': '280*J', 'topP': '719*J', 'topB': '801*J'}; ML = {'S': 35, 'K': 15, 'L': 15, 'D': 15}
L_ = lambda t: '@lin{{ ' + t + ' ||| N <= J :: fD }}'; L0 = lambda t: '@lin{{ ' + t + ' }}'
for X in INL:
    q, C, tp = QL[LN[X][4]], (QL['CC'] if LN[X][5] == 'CC' else '0'), QL['top' + LN[X][7]]; ne = 2 if X in 'SL' else 1
    QV.update({f'f5{X}': L_(f'{ML[X]}*N <= 5*({q})'), f'f4{X}': L_(f'{tp} + (N + {ML[X]}*N) <= 16*({q}) + {C}'), f'f9{X}': L0(f'{ne-1}*({q}) + (8*({q}) + (79*J + {C})) <= {tp}'), f'fq{X}': L0(f'{ne}*({q}) <= 80*J')})
QV['fF'] = L_('801*J + N <= 719*J + 721*J'); QV['fL'] = L_('719*J + (N + 81*J) <= 801*J')
for i, X in enumerate(INL): QV[f'hq{i}'] = L_(f'N <= {QL[LN[X][4]]}'); QV[f'hm{i}'] = L_(f'{ML[X]}*N <= {QL[LN[X][4]]}')
sub = lambda t: re.sub(r'(?<![\w.])(' + '|'.join(map(re.escape, QV)) + r')(?![\w(])', lambda m: QV[m.group(1)], t)
split_top = lambda t: [x.strip() for x in re.split(r', (?=\+)', t)]
keep = lambda t, no: ', '.join(x for x in split_top(t) if x[1:].split(':')[0] not in no)
TB = '+rsS: +List<Ta.Page>, +rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, ' + sub(dc([z for z in FACTQ if z[0][:2] in ('ok', 'iS', 'iK', 'iO', 'jS', 'jK', 'jO')])).replace('mS,', '35n,').replace('mK,', '15n,').replace('mO,', '29n,')
TA_ = A(TB); GF_ = sub(keep(GF, [f'h{c}{i}' for c in 'qm' for i in R4]))
CO = '+np: +List<Nat>, +nb: +List<Nat>'
P_ = f'{TB}, {CO}, +N: Nat, +J: Nat, {EW}, {GU}, {RD}, +fD: T.Le(N, J), {GF_}'
NUMV = ', '.join(QV.get(n, n) for n in names(NUM)); ZG = '0n, 0n, 0n, 0n'
qb = lambda i: (lambda X: f"C.quiet_belt({LN[X][1]}, N, {QV[LN[X][4]]}, {QV.get(LN[X][5], '0n')}, ew{i}, Nat.mul(79n, J), i{LN[X][1][2]}, j{LN[X][1][2]})")(INL[i])
ORD0 = 'Co.Ord(60n, Nil{}, [0n, 1n, 3n, 6n, 7n, 8n, 9n, 10n, 11n, 12n, 13n, 14n], 1n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 1n, 0n, 0n)'
st = 'Wh.state_of(St.fresh(), 0n, False{})'; X_ = '1n+C.sixty(p)'
KS4 = {'sells': 14, 'workP': 719, 'workB': 801}
NUMOF = {'sells': 'a', 'workP': 'Nat.mul(80n, a)', 'workB': 'Nat.mul(80n, a)'}
pl = lambda k, rates=RATES, np='np', nb='nb': f'Ru.plant({KIND[k][0]}, True{{}}, {np}, {nb}, {rates}, {KIND[k][1]})'
PP = [f'1n+C.sixty(d{i})' for i in R4]
def prod(xs): return xs[0] if len(xs) == 1 else f'Nat.mul({xs[0]}, {prod(xs[1:])})'
UU = prod(PP); B_ = [prod([PP[j] for j in R4 if j != i]) for i in R4]
KM = [(80, 1), (40, 2), (40, 2), (80, 1)]
NN = f'Nat.mul(Nat.mul(80n, a), {UU})'; JJ = f'Nat.mul({X_}, {UU})'
EWV = [f'Nat.mul({k}n, Nat.mul({X_}, {B_[i]}))' for i, (k, m) in enumerate(KM)]
QKV = [f'Nat.mul({k}n, {JJ})' for k, m in KM]; PE = [f'Nat.mul({PP[i]}, {EWV[i]})' for i in R4]
RT = '+a: Nat, +p: Nat, ' + ', '.join(f'+e{i}: Nat, +d{i}: Nat' for i in R4)
HY = ', '.join(f'+h{i}: T.Le(Nat.mul(Nat.mul({m}n, a), 1n+d{i}), Nat.mul(e{i}, 1n+p))' for i, (k, m) in enumerate(KM)) + ', +le: R.Le(R.Rate{a, p}, R.Rate{3n, 3n})'
HV = 'h0, h1, h2, h3, le'
front = lambda i: f"front{i}({', '.join(PP)})" if i else None
if __name__ == '__main__':
    s = IMP.replace('IMPORTS', 'import ./BlastChainNext.bend as Ne\nimport ./BlastChainRuns.bend as Ru\nimport ./BlastChainStart.bend as St\nimport ./BlastChainWhole.bend as Wh\nimport ./PyraClose.bend as C\nimport ../Inventory.bend as I\nimport ./GenUp.bend as U\nimport ./GenRecipes.bend as Rs') + f'''# For any tables of belt rows that pass the check of PyraTable.bend (BlastChainAny.bend puts them
# in): THE 4x3 WITH A PYRATITE MIXER AND A BLAST MIXER (12 tiles, cost 142) KEEPS UP AT EVERY
# RATE UP TO 3/4 BLAST COMPOUND A SECOND, whatever pattern coal, lead, sand and spore pods come in,
# for every neighbour order: under Nominal timing it delivers the blast compound, under
# Float each of the two mixers does the work for it (AnyUp of GenUp.bend, recipe blast_from_coal).
# Written by explore/blast/chain/gen_any.py.

# ---- Numbers, for any four inlets ----

def front1(+a: Nat, +b: Nat, +c: Nat, +d: Nat) -> {{Nat.mul(a, Nat.mul(b, Nat.mul(c, d))) == Nat.mul(b, Nat.mul(a, Nat.mul(c, d))) : Nat}}:
  R.mul_left(a, b, Nat.mul(c, d))

def front2(+a: Nat, +b: Nat, +c: Nat, +d: Nat) -> {{Nat.mul(a, Nat.mul(b, Nat.mul(c, d))) == Nat.mul(c, Nat.mul(a, Nat.mul(b, d))) : Nat}}:
  Equal.trans(Nat, Nat.mul(a, Nat.mul(b, Nat.mul(c, d))), Nat.mul(a, Nat.mul(c, Nat.mul(b, d))), Nat.mul(c, Nat.mul(a, Nat.mul(b, d))),
    Equal.cong(Nat, Nat, z => Nat.mul(a, z), Nat.mul(b, Nat.mul(c, d)), Nat.mul(c, Nat.mul(b, d)), R.mul_left(b, c, d)), R.mul_left(a, c, Nat.mul(b, d)))

def front3(+a: Nat, +b: Nat, +c: Nat, +d: Nat) -> {{Nat.mul(a, Nat.mul(b, Nat.mul(c, d))) == Nat.mul(d, Nat.mul(a, Nat.mul(b, c))) : Nat}}:
  Equal.trans(Nat, Nat.mul(a, Nat.mul(b, Nat.mul(c, d))), Nat.mul(a, Nat.mul(d, Nat.mul(b, c))), Nat.mul(d, Nat.mul(a, Nat.mul(b, c))),
    Equal.cong(Nat, Nat, z => Nat.mul(a, z), Nat.mul(b, Nat.mul(c, d)), Nat.mul(d, Nat.mul(b, c)), C.spin2(b, c, d)), R.mul_left(a, d, Nat.mul(b, c)))

def above(+x: Nat, +y: Nat, +z: Nat, +w: Nat) -> T.Le(1n, Nat.mul(1n+x, Nat.mul(1n+y, Nat.mul(1n+z, 1n+w)))):
  A.mul_le_mul(1n, 1n+x, 1n, Nat.mul(1n+y, Nat.mul(1n+z, 1n+w)), A.zero_le(x), C.above(y, z, w))

# U is taken out of what the runs say. K: how far behind they may be, in steps of work.
def work_done(+K: Nat, +a: Nat, +X: Nat, +U: Nat, +t: Nat, +g: Nat, +pos: T.Le(1n, U), +h: T.Le(Nat.mul(Nat.mul(Nat.mul(80n, a), U), t), Nat.add(Nat.mul(Nat.mul(X, U), g), Nat.mul(K, Nat.mul(X, U))))) ->
    I.covers(Nat.mul(Nat.mul(80n, a), t), Nat.add(Nat.mul(X, Nat.mul(1n, g)), Nat.mul(K, X))):
  +g1 = {{Equal.trans(Nat, Nat.mul(Nat.mul(X, U), g), Nat.mul(Nat.mul(U, X), g), Nat.mul(U, Nat.mul(X, g)), Equal.cong(Nat, Nat, z => Nat.mul(z, g), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), A.mul_assoc(U, X, g)) : {{Nat.mul(Nat.mul(X, U), g) == Nat.mul(U, Nat.mul(X, g)) : Nat}}}}
  +l1 = {{Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul(80n, a), U), t), Nat.mul(Nat.mul(U, Nat.mul(80n, a)), t), Nat.mul(U, Nat.mul(Nat.mul(80n, a), t)), Equal.cong(Nat, Nat, z => Nat.mul(z, t), Nat.mul(Nat.mul(80n, a), U), Nat.mul(U, Nat.mul(80n, a)), A.mul_comm(Nat.mul(80n, a), U)), A.mul_assoc(U, Nat.mul(80n, a), t)) : {{Nat.mul(Nat.mul(Nat.mul(80n, a), U), t) == Nat.mul(U, Nat.mul(Nat.mul(80n, a), t)) : Nat}}}}
  +h1 = {{(%l1 : T.Le(_, Nat.add(Nat.mul(U, Nat.mul(X, g)), Nat.mul(K, Nat.mul(X, U)))); %g1 : T.Le(Nat.mul(Nat.mul(Nat.mul(80n, a), U), t), Nat.add(_, Nat.mul(K, Nat.mul(X, U)))); h) : T.Le(Nat.mul(U, Nat.mul(Nat.mul(80n, a), t)), Nat.add(Nat.mul(U, Nat.mul(X, g)), Nat.mul(K, Nat.mul(X, U))))}}
  +h2 = {{A.le_of_eq(Nat.mul(K, Nat.mul(X, U)), Nat.mul(U, Nat.mul(K, X)), Equal.trans(Nat, Nat.mul(K, Nat.mul(X, U)), Nat.mul(K, Nat.mul(U, X)), Nat.mul(U, Nat.mul(K, X)), Equal.cong(Nat, Nat, z => Nat.mul(K, z), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), R.mul_left(K, U, X))) : T.Le(Nat.mul(K, Nat.mul(X, U)), Nat.mul(U, Nat.mul(K, X)))}}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.one_mul(g)) : I.covers(Nat.mul(Nat.mul(80n, a), t), Nat.add(Nat.mul(X, _), Nat.mul(K, X)))
  A.covers_of_le(Nat.mul(Nat.mul(80n, a), t), Nat.add(Nat.mul(X, g), Nat.mul(K, X)), C.cancel_by(U, Nat.mul(Nat.mul(80n, a), t), Nat.add(Nat.mul(X, g), Nat.mul(K, X)), pos, C.sum_out(U, Nat.mul(X, g), Nat.mul(K, X), Nat.mul(U, Nat.mul(Nat.mul(80n, a), t)),
    @lin{{{{ l <= u + v ||| l <= u + w :: h1 ||| w <= v :: h2 ||| l := Nat.mul(U, Nat.mul(Nat.mul(80n, a), t)) ||| u := Nat.mul(U, Nat.mul(X, g)) ||| v := Nat.mul(U, Nat.mul(K, X)) ||| w := Nat.mul(K, Nat.mul(X, U)) }}}})))

def sold_done(+a: Nat, +X: Nat, +U: Nat, +t: Nat, +g: Nat, +pos: T.Le(1n, U), +h: T.Le(Nat.mul(Nat.mul(Nat.mul(80n, a), U), t), Nat.add(Nat.mul(Nat.mul(80n, Nat.mul(X, U)), g), Nat.add(Nat.mul(801n, Nat.mul(X, U)), Nat.mul(319n, Nat.mul(X, U)))))) ->
    I.covers(Nat.mul(a, t), Nat.add(Nat.mul(X, Nat.mul(1n, g)), Nat.mul(14n, X))):
  +h1 = {{(%C.left_side(a, U, t) : T.Le(_, Nat.add(Nat.mul(U, Nat.mul(80n, Nat.mul(X, g))), Nat.add(Nat.mul(801n, Nat.mul(X, U)), Nat.mul(319n, Nat.mul(X, U))))); %C.out_of(80n, X, U, g) : T.Le(Nat.mul(Nat.mul(Nat.mul(80n, a), U), t), Nat.add(_, Nat.add(Nat.mul(801n, Nat.mul(X, U)), Nat.mul(319n, Nat.mul(X, U))))); h) : T.Le(Nat.mul(U, Nat.mul(80n, Nat.mul(a, t))), Nat.add(Nat.mul(U, Nat.mul(80n, Nat.mul(X, g))), Nat.add(Nat.mul(801n, Nat.mul(X, U)), Nat.mul(319n, Nat.mul(X, U)))))}}
  +h2 = {{A.le_of_eq(Nat.mul(1120n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(1120n, X)), Equal.trans(Nat, Nat.mul(1120n, Nat.mul(X, U)), Nat.mul(1120n, Nat.mul(U, X)), Nat.mul(U, Nat.mul(1120n, X)), Equal.cong(Nat, Nat, z => Nat.mul(1120n, z), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), R.mul_left(1120n, U, X))) : T.Le(Nat.mul(1120n, Nat.mul(X, U)), Nat.mul(U, Nat.mul(1120n, X)))}}
  +h3 = {{C.cancel_by(U, Nat.mul(80n, Nat.mul(a, t)), Nat.add(Nat.mul(80n, Nat.mul(X, g)), Nat.mul(1120n, X)), pos, C.sum_out(U, Nat.mul(80n, Nat.mul(X, g)), Nat.mul(1120n, X), Nat.mul(U, Nat.mul(80n, Nat.mul(a, t))),
    @lin{{{{ l <= u + v ||| l <= u + (801*w + 319*w) :: h1 ||| 1120*w <= v :: h2 ||| l := Nat.mul(U, Nat.mul(80n, Nat.mul(a, t))) ||| u := Nat.mul(U, Nat.mul(80n, Nat.mul(X, g))) ||| v := Nat.mul(U, Nat.mul(1120n, X)) ||| w := Nat.mul(X, U) }}}})) : T.Le(Nat.mul(80n, Nat.mul(a, t)), Nat.add(Nat.mul(80n, Nat.mul(X, g)), Nat.mul(1120n, X)))}}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.one_mul(g)) : I.covers(Nat.mul(a, t), Nat.add(Nat.mul(X, _), Nat.mul(14n, X)))
  A.covers_of_le(Nat.mul(a, t), Nat.add(Nat.mul(X, g), Nat.mul(14n, X)), C.cancel(79n, Nat.mul(a, t), Nat.add(Nat.mul(X, g), Nat.mul(14n, X)), @lin{{{{ 80*l <= 80*(u + 14*X) ||| 80*l <= 80*u + 1120*X :: h3 ||| l := Nat.mul(a, t) ||| u := Nat.mul(X, g) }}}}, A.lt_or_ge(Nat.add(Nat.mul(X, g), Nat.mul(14n, X)), Nat.mul(a, t))))

# Fair can be used once only, so the four counts are read off it by cases.
def four_settle({', '.join(f'{v}: Bool' for v in 'abcd')}, {RD}, +w: +List<S.Haul>, +m: G.Plant, +s: G.State,
  {', '.join(f'+e{i}: {{S.settles(L.seen(w, {i}n, m, s), r{i}, 0n) == {v} : Bool}}' for i, v in enumerate('abcd'))}, fair: L.Fair([{RATES}], w, m, s)) -> {both([f'M.Yes({v})' for v in 'abcd'])}:
  match a b c d:
''' + ''.join((lambda v: f"    case {' '.join(v)}:\n      Empty.absurd({both([f'M.Yes({z})' for z in v])}, S.broke_never(r{i}, L.seen(w, {i}n, m, s), e{i}, fair({i}n)))\n")(['True{}'] * i + ['False{}'] + list('abcd')[i+1:]) for i in R4) + f'''    case True{{}} True{{}} True{{}} True{{}}:
      ({{==}}, ({{==}}, ({{==}}, {{==}})))

# ---- The start ----

def quiet_order() -> {ORD0}:
  {nest(['({==}, {==})'] * 7 + ['({==}, {==})', '({==}, {==})'])}

def quiet({TB}, +t: M.Timing, +N: Nat, +J: Nat, {EW}) -> Wh.Quiet_id(t, {NUMV}, {EWA}, {ZG}, 0n, 0n, 0n, St.fresh()):
  {nest(['quiet_order()'] + [qb(i) for i in R4] + ['quiet_ghost(t)', 'quiet_ghost(t)', 'A.zero_le(Nat.mul(719n, J))', 'A.zero_le(Nat.mul(801n, J))', '{==}', 'QCNT', 'QPOT', 'QOUT', '{==}'] + [f"A.zero_le(Nat.mul(5n, {QV[LN[X][4]]}))" for X in INL])}

# ---- For all arrivals ----

def less_none(n: Nat, k: Nat, h: T.Le(n, k)) -> T.Le(Nat.sub(n, 0n), k):
  match n:
    case 0n:
      h
    case 1n+m:
      h

'''
    for k in KIND:
        tm, gauge, out, unit, cnt, kon = KIND[k]
        es = ', '.join(f'+s{i}: M.Yes(S.settles(L.seen(w, {i}n, {pl(k)}, {st}), R.Rate{{gn{i}, gp{i}}}, 0n))' for i in R4)
        args_ = ', '.join(QV.get(n, n) for n in names(FX_))
        s += f'''def all_{k}(+w: +List<S.Haul>, {P_}, {es}) ->
    T.Le(Nat.mul(N, S.ticks(w)), Nat.add(Nat.mul({unit}, L.gained(~{out}, w, {pl(k)}, {st})), {sub(kon)})):
  Ru.{k}(w, {args_}, {ZG}, 0n, 0n, 0n, False{{}}, St.fresh(), quiet({TA_}, {tm}, N, J, {EWA}), less_none(N, Nat.mul(719n, J), @lin{{{{ N <= 719*J ||| N <= J :: fD }}}}), less_none(N, Nat.mul(801n, J), @lin{{{{ N <= 801*J ||| N <= J :: fD }}}}), s0, s1, s2, s3)

'''
    s += '# ---- The claim ----\n\n'
    lets = ''
    for i, (k, m) in enumerate(KM):
        t = f'C.turn({k}n, {X_}, {PP[i]}, {B_[i]})'
        if i: t = f'(%Equal.sym(Nat, {UU}, Nat.mul({PP[i]}, {B_[i]}), {front(i)}) : {{Nat.mul({k}n, Nat.mul({X_}, _)) == {PE[i]} : Nat}}; {t})'
        u = f'C.supply(80n, {m}n, {k}n, a, p, e{i}, d{i}, {B_[i]}, h{i}, {{==}})'
        if i: u = f'(%Equal.sym(Nat, {UU}, Nat.mul({PP[i]}, {B_[i]}), {front(i)}) : T.Le(Nat.mul(Nat.mul(80n, a), _), Nat.mul(e{i}, {EWV[i]})); {u})'
        lets += f'''def even{i}(+p: Nat, {', '.join(f'+d{j}: Nat' for j in R4)}) -> {{{QKV[i]} == {PE[i]} : Nat}}:
  {t}

def given{i}(+a: Nat, +p: Nat, +e{i}: Nat, {', '.join(f'+d{j}: Nat' for j in R4)}, +h{i}: T.Le(Nat.mul(Nat.mul({m}n, a), 1n+d{i}), Nat.mul(e{i}, 1n+p))) -> T.Le({NN}, Nat.mul(e{i}, {EWV[i]})):
  {u}

'''
    s += lets; DS = 'd0, d1, d2, d3'
    gf = ', '.join(f'A.le_of_eq({QKV[i]}, {PE[i]}, q{i}), A.le_of_eq({PE[i]}, {QKV[i]}, Equal.sym(Nat, {QKV[i]}, {PE[i]}, q{i})), given{i}(a, p, e{i}, {DS}, h{i})' for i in R4)
    s += f'''def slack4(+a: Nat, +p: Nat, {', '.join(f'+d{j}: Nat' for j in R4)}, +le: R.Le(R.Rate{{a, p}}, R.Rate{{3n, 3n}})) -> T.Le({NN}, {JJ}):
  A.mul_le_mul_r(Nat.mul(80n, a), {X_}, {UU}, C.slack(a, p, le))

'''
    CD = ', '.join(f'+c{i}: Nat, +b{i}: Nat' for i in R4); IN = ', '.join(f'R.per_tick(R.Rate{{c{i}, b{i}}})' for i in R4)
    GS = '[' + ', '.join(f'R.Rate{{e{i}, C.sixty(d{i})}}' for i in R4) + ']'; CP, CB_ = 'St.codes_P(l)', 'St.codes_B(l)'
    for k in KIND:
        tm, gauge, out, unit, cnt, kon = KIND[k]; num = NUMOF[k]; c_ = KS4[k]
        ok = lambda i, q: f'S.settles(L.seen(w, {i}n, {q}, {st}), R.Rate{{e{i}, C.sixty(d{i})}}, 0n)'
        ga = f'L.gained(~{out}, w, {pl(k)}, {st})'
        fin = 'sold_done(' if k == 'sells' else f'work_done({c_}n, '
        s += f'''def at_{k}({TB}, +w: +List<S.Haul>, {CO}, {RD}, {RT}, {HY}, {', '.join(f'+s{i}: M.Yes({ok(i, pl(k))})' for i in R4)}) ->
    I.covers(Nat.mul({num}, S.ticks(w)), Nat.add(Nat.mul({X_}, Nat.mul(1n, {ga})), Nat.mul({c_}n, {X_}))):
''' + ''.join(f'  +q{i} = {{even{i}(p, {DS}) : {{{QKV[i]} == {PE[i]} : Nat}}}}\n' for i in R4) + f'''  {fin}a, {X_}, {UU}, S.ticks(w), {ga}, above({', '.join(f'C.sixty(d{i})' for i in R4)}),
    all_{k}(w, {TA_}, np, nb, {NN}, {JJ}, {', '.join(EWV)}, {', '.join(f'e{i}, C.sixty(d{i})' for i in R4)}, {RATES}, slack4(a, p, {DS}, le), {gf}, s0, s1, s2, s3))

'''
        q1 = pl(k, IN); q2 = pl(k, IN, CP, CB_)
        s += f'''def {k}_by({TB}, +w: +List<S.Haul>, {CO}, {CD}, {RT}, {HY}, z: {both([f'M.Yes({ok(i, q1)})' for i in R4])}) ->
    I.covers(Nat.mul({num}, S.ticks(w)), Nat.add(Nat.mul({X_}, Nat.mul(1n, L.gained(~{out}, w, {q1}, {st}))), Nat.mul({c_}n, {X_}))):
  (s0, z1) = z
  (s1, z2) = z1
  (s2, s3) = z2
  at_{k}({TA_}, w, np, nb, {IN}, {A(RT)}, {HV}, s0, s1, s2, s3)

def sure_{k}({TB}, +l: B.Luck, {CD}, {RT}, {HY}) ->
    L.sure_from(~{out}, R.Rate{{{num}, C.sixty(p)}}, 1n, {GS}, G.Live{{{q2}, {st}}}):
  (Nat.mul({c_}n, {X_}), +w => fair => {k}_by({TA_}, w, {CP}, {CB_}, {A(CD)}, {A(RT)}, {HV},
    four_settle({', '.join(ok(i, q2) for i in R4)}, {', '.join(f'R.Rate{{e{i}, C.sixty(d{i})}}' for i in R4)}, w, {q2}, {st}, {{==}}, {{==}}, {{==}}, {{==}}, fair)))

'''
    RC = 'Rs.blast_from_coal()'
    JB = lambda tm: f"G.init(G.Job{{{RC}, St.p4x3({', '.join(f'R.Rate{{c{i}, b{i}}}' for i in R4)}), {tm}, l}})"
    LV_ = lambda tm: f'G.Live{{Ru.plant({tm}, True{{}}, {CP}, {CB_}, {IN}, 0n), {st}}}'
    beg = lambda tm: f'%Equal.sym(G.Live, {JB(tm)}, {LV_(tm)}, St.begin_eq({tm}, l, {A(CD)}))'
    part = lambda k: f'''({beg(KIND[k][0])} : L.sure_from(~{KIND[k][2]}, R.Rate{{{NUMOF[k]}, C.sixty(p)}}, 1n, {GS}, {'_' if k == 'sells' else f'G.aim({KIND[k][1]}, _)'})
        sure_{k}({TA_}, l, {A(CD)}, {A(RT)}, {HV}))'''
    xs = ['x0', 'x1', 'x2', 'x3']; ys = ['y0', 'y1', 'y2', 'y3']
    s += f'''# The 4x3: 12 tiles, cost 142.
def chosen() -> U.Print:
  U.Print{{12n, 142n, St.p4x3(R.Rate{{3n, 3n}}, R.Rate{{3n, 1n}}, R.Rate{{3n, 1n}}, R.Rate{{3n, 3n}})}}

def Fits(+rs: +List<R.Rate>, +r: R.Rate) -> Data:
  U.Enough(L.inlets(U.base_of(chosen())), rs, {RC}, r, G.tiles_of(U.base_of(chosen())))

def Held(+rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck) -> Type:
  L.Steady({RC}, r, 1n, L.asked(L.supplied(U.base_of(chosen()), gs)), U.begin({RC}, chosen(), rs, M.Nominal{{}}, l), U.begin({RC}, chosen(), rs, M.Float{{}}, l))

def held4({TB}, r: R.Rate, {', '.join(v + ': R.Rate' for v in xs + ys)}, +l: B.Luck, +le: R.Le(r, R.Rate{{3n, 3n}}), +h: Fits([{', '.join(xs)}], r), +g: Fits([{', '.join(ys)}], r)) -> Held([{', '.join(xs)}], [{', '.join(ys)}], r, l):
  match r {' '.join(xs + ys)}:
    case R.Rate{{+a, +p}} {' '.join(f'R.Rate{{+c{i}, +b{i}}}' for i in R4)} {' '.join(f'R.Rate{{+e{i}, +d{i}}}' for i in R4)}:
      (+g1, +t0) = g
      (+h0, +k0) = g1
      (+g2, +t1) = t0
      (+h1, +k1) = g2
      (+g3, +t2) = t1
      (+h2, +k2) = g3
      (+g4, +t3) = t2
      (+h3, +k3) = g4
      ({part('sells')},
       ({part('workB')},
       ({part('workP')}, Unit{{}})))

'''
    def cases(var, vs, ty, hh, done, goal):
        o = ''
        for n in range(6):
            if n == 4:
                pat = 'Nil{}'
                for v in reversed(vs): pat = f'Con{{{v}, {pat}}}'
                o += f'    case {pat}:\n      {done}\n'; continue
            use = vs[:min(n, 4)]; pat = 'Nil{}' if n < 4 else 'Con{z, more}'
            for v in reversed(use): pat = f'Con{{{v}, {pat}}}'
            val = pat; o += f'    case {pat}:\n'; cur = hh
            for j in range(len(use)):
                o += f'      (+{hh}{2*j+1}, +{hh}{2*j+2}) = {cur}\n'; cur = f'{hh}{2*j+2}'
            o += f'      C.no_way({goal(val)}, {cur})\n'
        return o
    XL = f"[{', '.join(xs)}]"
    s += f'''def held.gs({TB}, {', '.join(f'+{v}: R.Rate' for v in xs)}, gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{3n, 3n}}), +h: Fits({XL}, r), +g: Fits(gs, r)) -> Held({XL}, gs, r, l):
  match gs:
{cases('gs', ys, None, 'g', f"held4({TA_}, r, {', '.join(xs + ys)}, l, le, h, g)", lambda v: f'Held({XL}, {v}, r, l)')}
def held({TB}, rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, R.Rate{{3n, 3n}}), +h: Fits(rs, r), +g: Fits(gs, r)) -> Held(rs, gs, r, l):
  match rs:
{cases('rs', xs, None, 'h', f"held.gs({TA_}, {', '.join(xs)}, gs, r, l, le, h, g)", lambda v: f'Held({v}, gs, r, l)')}'''
    s = s.replace('# ---- The start ----\n', '''# ---- The start ----

def quiet_ghost(t: M.Timing) -> Ck.Ghost(t, 0n, 0n, 0, 79n):
  match t:
    case M.Nominal{}:
      QGN
    case M.Float{}:
      QGF
''', 1)
    s = s.replace('QGN', '({==}, ({==}, {==}))').replace('QGF', '({==}, ({==}, {==}))').replace('QCNT', '({==}, {==})').replace('QPOT', 'Unit{}').replace('QOUT', '({==}, {==})')
    write('BlastChainClose', s, 'Cl')
    write('BlastChainAny', '''import Base
import ./BlastChainBest.bend as Be
import ./BlastChainClose.bend as C
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./Machine.bend as M
import ./PyraBelt.bend as Tb
import ./PyraLast.bend as Tl
import ./PyraOne.bend as On
import ./PyraSlow.bend as Ts
import ./PyraTable.bend as Ta
import ./Rate.bend as R

# The tables are checked for the speeds as numbers. The kernel must not compare the two
# forms inside the check of a table (it would run the check), so the speeds are
# exchanged by equations.
def slow_is() -> {On.slow() == 18790482 : U32}:
  {==}

def quick_is() -> {On.quick() == 43003360 : U32}:
  {==}

def slow_ok() -> M.Yes(Ta.pages_fine(Ts.slow(), Ts.slow(), On.slow(), 35n, True{})):
  %Equal.sym(U32, On.slow(), 18790482, slow_is()) : M.Yes(Ta.pages_fine(Ts.slow(), Ts.slow(), _, 35n, True{}))
  Ts.slow_closed()

def quick_ok() -> M.Yes(Ta.pages_fine(Tb.ins(), Tb.ins(), On.quick(), 15n, True{})):
  %Equal.sym(U32, On.quick(), 43003360, quick_is()) : M.Yes(Ta.pages_fine(Tb.ins(), Tb.ins(), _, 15n, True{}))
  Tb.ins_closed()

def outs_ok() -> M.Yes(Ta.pages_fine(Tl.outs(), Tl.outs(), On.slow(), 29n, False{})):
  %Equal.sym(U32, On.slow(), 18790482, slow_is()) : M.Yes(Ta.pages_fine(Tl.outs(), Tl.outs(), _, 29n, False{}))
  Tl.outs_closed()

# THE 4x3 THAT MAKES ITS OWN PYRATITE (12 tiles, cost 142) KEEPS UP AT EVERY RATE UP TO 3/4
# BLAST COMPOUND A SECOND, whatever pattern coal, lead, sand and spore pods come in as long as
# they keep the guarantee, and for every neighbour order: under Nominal timing it delivers
# the blast compound, under Float the blast mixer and the pyratite mixer do the work for it.
law chain_any:
  U.AnyUp(Rs.blast_from_coal(), Be.chain(), R.Rate{3n, 3n})

def chain_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    C.held(Ts.slow(), Tb.ins(), Tl.outs(), slow_ok(), quick_ok(), outs_ok(), {==}, {==}, {==}, {==}, {==}, {==}, rs, gs, r, l, le, h, g)
''')
    write('BlastChainOne', '''import Base
import ./BlastChainAny.bend as Any
import ./BlastChainBest.bend as Be
import ./BlastChainBoth.bend as Bo
import ./GenBest.bend as X
import ./GenCopies.bend as C
import ./GenUp.bend as U
import ./Rate.bend as R

# THE BEST ANSWER FOR BLAST COMPOUND THAT MAKES ITS OWN PYRATITE, with nothing left open. w: the
# rate that is asked for, up to 3/4 a second; bs: what there is of coal, lead, sand and
# spore pods. One copy of the 4x3 (12 tiles, tests/fixtures/banks/blast/chain1-4x3.json) works, and no
# design in any number of copies that works scores less, or the same with fewer copies.
law best_chain:
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: U.positive(w)
  for +fit: C.Fits(Bo.ask(w, bs))
  for +le: R.Le(w, R.Rate{3n, 3n})
  X.Best(Bo.ask(w, bs), C.design_of(Be.chain(), Bo.ask(w, bs), 1n), 1n)

def best_chain(w, bs, want, fit, le):
  Be.one_and_one(Any.chain_any(), w, bs, want, fit, le)
''')
