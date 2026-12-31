# Writes model/ChainGlassClose.bend (the claim for the 4x2, for any tables of belt rows that pass the check of PyraTable.bend)
# and model/ChainGlassAny.bend (the same with the tables put in).
# After explore/blast/chain/gen_any.py of claude/bend2-blast 53389093.
from gen_runs import *
from gen_start import FRESH, ORDER
J_ = lambda k: f'Nat.mul({k}n, J)'
MS = {'K': 15, 'O': MOST_OUT}                 # the visits of an item on a quick belt that jams, and on the outlet belt
QV = {'qk': J_(TP), 'topP': J_(TOPP), 'topB': J_(TOPB), 'idB': J_(IDB), 'mK': f"{MS['K']}n", 'mO': f"{MS['O']}n", 'late': 'True{}', 'fO': '{==}'}
QL = {'qk': f'{TP}*J', 'topP': f'{TOPP}*J', 'topB': f'{TOPB}*J', 'idB': f'{IDB}*J'}
L_ = lambda t: '@lin{{ ' + t + ' ||| N <= J :: fD }}'; L0 = lambda t: '@lin{{ ' + t + ' }}'
for X in INL:
    q, tp, idl_ = QL[LN[X][4]], QL['top' + LN[X][7]], QL[IDT[LN[X][7]]]; ne = NEED[X]; rest = f'{TP-1}*J' if RR[X] != '0n' else '0'
    QV.update({f'f5{X}': L_(f"{MS['K']}*N <= 5*({q})"), f'f4{X}': L_(f"{tp} + (N + {MS['K']}*N) <= 16*({q}) + 0"), f'f9{X}': L0(f'{ne-1}*({q}) + (8*({q}) + ({rest} + 0)) <= {idl_}')})
QV['fq'] = L0(f'{TP}*J <= {TP}*J')
QV['fF'] = L_(f'{TOPB}*J + N <= {TOPP}*J + {10*TP}*J'); QV['fL'] = L_(f'{TOPP}*J + (N + {TP}*J) <= {IDB}*J'); QV['fT'] = L0(f'{IDB}*J + {TB}*J <= {TOPB}*J')
for i, X in enumerate(INL): QV[f'hq{i}'] = L_(f'N <= {QL[LN[X][4]]}'); QV[f'hm{i}'] = L_(f"{MS['K']}*N <= {QL[LN[X][4]]}")
sub = lambda t: re.sub(r'(?<![\w.])(' + '|'.join(map(re.escape, QV)) + r')(?![\w(:])', lambda m: QV[m.group(1)], t)
split_top = lambda t: [x.strip() for x in re.split(r', (?=\+)', t)]
keep = lambda t, no: ', '.join(x for x in split_top(t) if x[1:].split(':')[0] not in no)
TBD = '+rsK: +List<Ta.Page>, +rsO: +List<Ta.Page>, ' + sub(dc([z for z in FACTQ if z[0] in 'okK okO iK iO jK jO nO'.split()]))
TA_ = A(TBD); GF_ = sub(keep(GF, [f'h{c}{i}' for c in 'qm' for i in R4]))
CO = '+np: +List<Nat>, +nb: +List<Nat>'
P_ = f'{TBD}, {CO}, +N: Nat, +J: Nat, {EW}, {GU}, {RD}, +fD: T.Le(N, J), {GF_}'
NUMV = ', '.join(QV.get(n, n) for n in names(NUM)); ZG = ', '.join(['0n'] * NI)
qb = lambda i: (lambda X: f"Nu.quiet_belt({LN[X][1]}, N, {QV[LN[X][4]]}, 0n, ew{i}, {sub(RR[X].replace('rP', f'{TP-1}n'))}, i{LN[X][1][2]}, j{LN[X][1][2]})")(INL[i])
st = 'Wh.state_of(St.fresh(), 0n, False{})'; X_ = '1n+Nu.sixty(p)'
KT = -(-(TOPB + 3 * TP) // TP)                # so many items behind at most
KS4 = {'sells': KT, 'workP': TOPP}
NUMOF = {'sells': 'a', 'workP': f'Nat.mul({TP}n, a)'}
pl = lambda k, rates=RATES, np='np', nb='nb': f'Ru.plant({KIND[k][0]}, True{{}}, {np}, {nb}, {rates}, {KIND[k][1]})'
PP = [f'1n+Nu.sixty(d{i})' for i in R4]
def prod(xs): return xs[0] if len(xs) == 1 else f'Nat.mul({xs[0]}, {prod(xs[1:])})'
UU = prod(PP); B_ = [prod([PP[j] for j in R4 if j != i]) for i in R4]
KM = [(TP, 1)] * NI                          # what an item of each inlet is worth in ticks of work, and how many a product needs
TOPR = 'R.Rate{3n, 1n}'                       # 3/2 a second
NN = f'Nat.mul(Nat.mul({TP}n, a), {UU})'; JJ = f'Nat.mul({X_}, {UU})'
EWV = [f'Nat.mul({k}n, Nat.mul({X_}, {B_[i]}))' for i, (k, m) in enumerate(KM)]
QKV = [f'Nat.mul({k}n, {JJ})' for k, m in KM]; PE = [f'Nat.mul({PP[i]}, {EWV[i]})' for i in R4]
RT = '+a: Nat, +p: Nat, ' + ', '.join(f'+e{i}: Nat, +d{i}: Nat' for i in R4)
HY = ', '.join(f'+h{i}: T.Le(Nat.mul(Nat.mul({m}n, a), 1n+d{i}), Nat.mul(e{i}, 1n+p))' for i, (k, m) in enumerate(KM)) + ', +le: R.Le(R.Rate{a, p}, R.Rate{3n, 1n})'
HV = ', '.join([f'h{i}' for i in R4] + ['le'])
def front(i): return f"front{i}({', '.join(PP)})" if i else None
SS_ = ', '.join(f's{i}' for i in R4)
if __name__ == '__main__':
    s = f'''# ---- Numbers ----

def front1(+a: Nat, +b: Nat) -> {{Nat.mul(a, b) == Nat.mul(b, a) : Nat}}:
  A.mul_comm(a, b)

def above(+x: Nat, +y: Nat) -> T.Le(1n, Nat.mul(1n+x, 1n+y)):
  A.zero_le(Nat.add(y, Nat.mul(x, 1n+y)))

# U is taken out of what the runs say. K: how far behind they may be, in steps of work.
def work_done(+K: Nat, +a: Nat, +X: Nat, +U: Nat, +t: Nat, +g: Nat, +pos: T.Le(1n, U), +h: T.Le(Nat.mul(Nat.mul(Nat.mul({TP}n, a), U), t), Nat.add(Nat.mul(Nat.mul(X, U), g), Nat.mul(K, Nat.mul(X, U))))) ->
    I.covers(Nat.mul(Nat.mul({TP}n, a), t), Nat.add(Nat.mul(X, Nat.mul(1n, g)), Nat.mul(K, X))):
  +g1 = {{Equal.trans(Nat, Nat.mul(Nat.mul(X, U), g), Nat.mul(Nat.mul(U, X), g), Nat.mul(U, Nat.mul(X, g)), Equal.cong(Nat, Nat, z => Nat.mul(z, g), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), A.mul_assoc(U, X, g)) : {{Nat.mul(Nat.mul(X, U), g) == Nat.mul(U, Nat.mul(X, g)) : Nat}}}}
  +l1 = {{Equal.trans(Nat, Nat.mul(Nat.mul(Nat.mul({TP}n, a), U), t), Nat.mul(Nat.mul(U, Nat.mul({TP}n, a)), t), Nat.mul(U, Nat.mul(Nat.mul({TP}n, a), t)), Equal.cong(Nat, Nat, z => Nat.mul(z, t), Nat.mul(Nat.mul({TP}n, a), U), Nat.mul(U, Nat.mul({TP}n, a)), A.mul_comm(Nat.mul({TP}n, a), U)), A.mul_assoc(U, Nat.mul({TP}n, a), t)) : {{Nat.mul(Nat.mul(Nat.mul({TP}n, a), U), t) == Nat.mul(U, Nat.mul(Nat.mul({TP}n, a), t)) : Nat}}}}
  +h1 = {{(%l1 : T.Le(_, Nat.add(Nat.mul(U, Nat.mul(X, g)), Nat.mul(K, Nat.mul(X, U)))); %g1 : T.Le(Nat.mul(Nat.mul(Nat.mul({TP}n, a), U), t), Nat.add(_, Nat.mul(K, Nat.mul(X, U)))); h) : T.Le(Nat.mul(U, Nat.mul(Nat.mul({TP}n, a), t)), Nat.add(Nat.mul(U, Nat.mul(X, g)), Nat.mul(K, Nat.mul(X, U))))}}
  +h2 = {{A.le_of_eq(Nat.mul(K, Nat.mul(X, U)), Nat.mul(U, Nat.mul(K, X)), Equal.trans(Nat, Nat.mul(K, Nat.mul(X, U)), Nat.mul(K, Nat.mul(U, X)), Nat.mul(U, Nat.mul(K, X)), Equal.cong(Nat, Nat, z => Nat.mul(K, z), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), R.mul_left(K, U, X))) : T.Le(Nat.mul(K, Nat.mul(X, U)), Nat.mul(U, Nat.mul(K, X)))}}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.one_mul(g)) : I.covers(Nat.mul(Nat.mul({TP}n, a), t), Nat.add(Nat.mul(X, _), Nat.mul(K, X)))
  A.covers_of_le(Nat.mul(Nat.mul({TP}n, a), t), Nat.add(Nat.mul(X, g), Nat.mul(K, X)), Nu.cancel_by(U, Nat.mul(Nat.mul({TP}n, a), t), Nat.add(Nat.mul(X, g), Nat.mul(K, X)), pos, Nu.sum_out(U, Nat.mul(X, g), Nat.mul(K, X), Nat.mul(U, Nat.mul(Nat.mul({TP}n, a), t)),
    @lin{{{{ l <= u + v ||| l <= u + w :: h1 ||| w <= v :: h2 ||| l := Nat.mul(U, Nat.mul(Nat.mul({TP}n, a), t)) ||| u := Nat.mul(U, Nat.mul(X, g)) ||| v := Nat.mul(U, Nat.mul(K, X)) ||| w := Nat.mul(K, Nat.mul(X, U)) }}}})))

def sold_done(+a: Nat, +X: Nat, +U: Nat, +t: Nat, +g: Nat, +pos: T.Le(1n, U), +h: T.Le(Nat.mul(Nat.mul(Nat.mul({TP}n, a), U), t), Nat.add(Nat.mul(Nat.mul({TP}n, Nat.mul(X, U)), g), Nat.add(Nat.mul({TOPB}n, Nat.mul(X, U)), Nat.mul({3*TP}n, Nat.mul(X, U)))))) ->
    I.covers(Nat.mul(a, t), Nat.add(Nat.mul(X, Nat.mul(1n, g)), Nat.mul({KT}n, X))):
  +h1 = {{(%Nu.left_side({TP}n, a, U, t) : T.Le(_, Nat.add(Nat.mul(U, Nat.mul({TP}n, Nat.mul(X, g))), Nat.add(Nat.mul({TOPB}n, Nat.mul(X, U)), Nat.mul({3*TP}n, Nat.mul(X, U))))); %Nu.out_of({TP}n, X, U, g) : T.Le(Nat.mul(Nat.mul(Nat.mul({TP}n, a), U), t), Nat.add(_, Nat.add(Nat.mul({TOPB}n, Nat.mul(X, U)), Nat.mul({3*TP}n, Nat.mul(X, U))))); h) : T.Le(Nat.mul(U, Nat.mul({TP}n, Nat.mul(a, t))), Nat.add(Nat.mul(U, Nat.mul({TP}n, Nat.mul(X, g))), Nat.add(Nat.mul({TOPB}n, Nat.mul(X, U)), Nat.mul({3*TP}n, Nat.mul(X, U)))))}}
  +h2 = {{A.le_of_eq(Nat.mul({KT*TP}n, Nat.mul(X, U)), Nat.mul(U, Nat.mul({KT*TP}n, X)), Equal.trans(Nat, Nat.mul({KT*TP}n, Nat.mul(X, U)), Nat.mul({KT*TP}n, Nat.mul(U, X)), Nat.mul(U, Nat.mul({KT*TP}n, X)), Equal.cong(Nat, Nat, z => Nat.mul({KT*TP}n, z), Nat.mul(X, U), Nat.mul(U, X), A.mul_comm(X, U)), R.mul_left({KT*TP}n, U, X))) : T.Le(Nat.mul({KT*TP}n, Nat.mul(X, U)), Nat.mul(U, Nat.mul({KT*TP}n, X)))}}
  +h3 = {{Nu.cancel_by(U, Nat.mul({TP}n, Nat.mul(a, t)), Nat.add(Nat.mul({TP}n, Nat.mul(X, g)), Nat.mul({KT*TP}n, X)), pos, Nu.sum_out(U, Nat.mul({TP}n, Nat.mul(X, g)), Nat.mul({KT*TP}n, X), Nat.mul(U, Nat.mul({TP}n, Nat.mul(a, t))),
    @lin{{{{ l <= u + v ||| l <= u + ({TOPB}*w + {3*TP}*w) :: h1 ||| {KT*TP}*w <= v :: h2 ||| l := Nat.mul(U, Nat.mul({TP}n, Nat.mul(a, t))) ||| u := Nat.mul(U, Nat.mul({TP}n, Nat.mul(X, g))) ||| v := Nat.mul(U, Nat.mul({KT*TP}n, X)) ||| w := Nat.mul(X, U) }}}})) : T.Le(Nat.mul({TP}n, Nat.mul(a, t)), Nat.add(Nat.mul({TP}n, Nat.mul(X, g)), Nat.mul({KT*TP}n, X)))}}
  %Equal.sym(Nat, Nat.mul(1n, g), g, A.one_mul(g)) : I.covers(Nat.mul(a, t), Nat.add(Nat.mul(X, _), Nat.mul({KT}n, X)))
  A.covers_of_le(Nat.mul(a, t), Nat.add(Nat.mul(X, g), Nat.mul({KT}n, X)), Nu.cancel({TP-1}n, Nat.mul(a, t), Nat.add(Nat.mul(X, g), Nat.mul({KT}n, X)), @lin{{{{ {TP}*l <= {TP}*(u + {KT}*X) ||| {TP}*l <= {TP}*u + {KT*TP}*X :: h3 ||| l := Nat.mul(a, t) ||| u := Nat.mul(X, g) }}}}, A.lt_or_ge(Nat.add(Nat.mul(X, g), Nat.mul({KT}n, X)), Nat.mul(a, t))))

# Fair can be used once only, so the counts are read off it by cases.
def both_settle({', '.join(f'{v}: Bool' for v in 'abcd'[:NI])}, {RD}, +w: +List<S.Haul>, +m: G.Plant, +s: G.State,
  {', '.join(f'+e{i}: {{S.settles(L.seen(w, {i}n, m, s), r{i}, 0n) == {v} : Bool}}' for i, v in enumerate('abcd'[:NI]))}, fair: L.Fair([{RATES}], w, m, s)) -> {both([f'M.Yes({v})' for v in 'abcd'[:NI]])}:
  match {' '.join('abcd'[:NI])}:
''' + ''.join((lambda v: f"    case {' '.join(v)}:\n      Empty.absurd({both([f'M.Yes({z})' for z in v])}, S.broke_never(r{i}, L.seen(w, {i}n, m, s), e{i}, fair({i}n)))\n")(['True{}'] * i + ['False{}'] + list('abcd'[:NI])[i+1:]) for i in R4) + f'''    case {' '.join(['True{}'] * NI)}:
      {nest(['{==}'] * NI)}

# ---- The start ----

def quiet_order() -> {sub(ORD(FRESH('order'), **{X: FRESH(X) for X in BELTS}).replace('x0', '0n').replace('x1', '0n').replace('Lo.nap(O)', 'Lo.nap(' + FRESH('O') + ')'))}:
  {nest(['({==}, {==})'] * NU + ['({==}, {==})', '({==}, {==})'])}

def quiet({TBD}, +t: M.Timing, +N: Nat, +J: Nat, {EW}) -> Wh.Quiet_id(t, {NUMV}, {EWA}, {ZG}, 0n, 0n, 0n, St.fresh()):
  {nest(['quiet_order()'] + [qb(i) for i in R4] + ['quiet_P(t)', '{==}', 'quiet_B(t)', '{==}', '{==}', '{==}', f'A.zero_le({J_(TOPP)})', L0(f'0 + {TB}*J <= {TOPB}*J'),
      '{==}', '{==}', '{==}', 'Unit{}', '({==}, {==})', '{==}'] + [f"A.zero_le(Nat.mul(5n, {QV[LN[X][4]]}))" for X in INL])}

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
  Ru.{k}(w, {args_}, {ZG}, 0n, 0n, 0n, False{{}}, St.fresh(), quiet({TA_}, {tm}, N, J, {EWA}), less_none(N, {J_(TOPP)}, @lin{{{{ N <= {TOPP}*J ||| N <= J :: fD }}}}), less_none(N, {J_(IDB)}, @lin{{{{ N <= {IDB}*J ||| N <= J :: fD }}}}), {SS_})

'''
    s += '# ---- The claim ----\n\n'
    lets = ''
    for i, (k, m) in enumerate(KM):
        t = f'Nu.turn({k}n, {X_}, {PP[i]}, {B_[i]})'
        if i: t = f'(%Equal.sym(Nat, {UU}, Nat.mul({PP[i]}, {B_[i]}), {front(i)}) : {{Nat.mul({k}n, Nat.mul({X_}, _)) == {PE[i]} : Nat}}; {t})'
        u = f'Nu.supply({TP}n, {m}n, {k}n, a, p, e{i}, d{i}, {B_[i]}, h{i}, {{==}})'
        if i: u = f'(%Equal.sym(Nat, {UU}, Nat.mul({PP[i]}, {B_[i]}), {front(i)}) : T.Le(Nat.mul(Nat.mul({TP}n, a), _), Nat.mul(e{i}, {EWV[i]})); {u})'
        lets += f'''def even{i}(+p: Nat, {', '.join(f'+d{j}: Nat' for j in R4)}) -> {{{QKV[i]} == {PE[i]} : Nat}}:
  {t}

def given{i}(+a: Nat, +p: Nat, +e{i}: Nat, {', '.join(f'+d{j}: Nat' for j in R4)}, +h{i}: T.Le(Nat.mul(Nat.mul({m}n, a), 1n+d{i}), Nat.mul(e{i}, 1n+p))) -> T.Le({NN}, Nat.mul(e{i}, {EWV[i]})):
  {u}

'''
    s += lets; DS = ', '.join(f'd{i}' for i in R4)
    gf = ', '.join(f'A.le_of_eq({QKV[i]}, {PE[i]}, q{i}), A.le_of_eq({PE[i]}, {QKV[i]}, Equal.sym(Nat, {QKV[i]}, {PE[i]}, q{i})), given{i}(a, p, e{i}, {DS}, h{i})' for i in R4)
    s += f'''# At most 3/2 a second.
def slack(+a: Nat, +p: Nat, +le: R.Le(R.Rate{{a, p}}, {TOPR})) -> T.Le(Nat.mul({TP}n, a), {X_}):
  %Equal.sym(Nat, {X_}, Nat.mul(60n, 1n+p), Nu.sixty_is(p)) : T.Le(Nat.mul({TP}n, a), _)
  +l = {{(%A.mul_comm(a, 2n) : T.Le(_, Nat.mul(3n, 1n+p)); le) : T.Le(Nat.mul(2n, a), Nat.mul(3n, 1n+p))}}
  @lin{{{{ {TP}*a <= 60*(1 + p) ||| 2*a <= 3*(1 + p) :: l }}}}

def slack2(+a: Nat, +p: Nat, {', '.join(f'+d{j}: Nat' for j in R4)}, +le: R.Le(R.Rate{{a, p}}, {TOPR})) -> T.Le({NN}, {JJ}):
  A.mul_le_mul_r(Nat.mul({TP}n, a), {X_}, {UU}, slack(a, p, le))

'''
    CD = ', '.join(f'+c{i}: Nat, +b{i}: Nat' for i in R4); IN = ', '.join(f'R.per_tick(R.Rate{{c{i}, b{i}}})' for i in R4)
    GS = '[' + ', '.join(f'R.Rate{{e{i}, Nu.sixty(d{i})}}' for i in R4) + ']'; CP, CB_ = 'St.codes_P(l)', 'St.codes_B(l)'
    for k in KIND:
        tm, gauge, out, unit, cnt, kon = KIND[k]; num = NUMOF[k]; c_ = KS4[k]
        ok = lambda i, q: f'S.settles(L.seen(w, {i}n, {q}, {st}), R.Rate{{e{i}, Nu.sixty(d{i})}}, 0n)'
        ga = f'L.gained(~{out}, w, {pl(k)}, {st})'
        fin = 'sold_done(' if k == 'sells' else f'work_done({c_}n, '
        s += f'''def at_{k}({TBD}, +w: +List<S.Haul>, {CO}, {RD}, {RT}, {HY}, {', '.join(f'+s{i}: M.Yes({ok(i, pl(k))})' for i in R4)}) ->
    I.covers(Nat.mul({num}, S.ticks(w)), Nat.add(Nat.mul({X_}, Nat.mul(1n, {ga})), Nat.mul({c_}n, {X_}))):
''' + ''.join(f'  +q{i} = {{even{i}(p, {DS}) : {{{QKV[i]} == {PE[i]} : Nat}}}}\n' for i in R4) + f'''  {fin}a, {X_}, {UU}, S.ticks(w), {ga}, above({', '.join(f'Nu.sixty(d{i})' for i in R4)}),
    all_{k}(w, {TA_}, np, nb, {NN}, {JJ}, {', '.join(EWV)}, {', '.join(f'e{i}, Nu.sixty(d{i})' for i in R4)}, {RATES}, slack2(a, p, {DS}, le), {gf}, {SS_}))

'''
        q1 = pl(k, IN); q2 = pl(k, IN, CP, CB_)
        s += f'''def {k}_by({TBD}, +w: +List<S.Haul>, {CO}, {CD}, {RT}, {HY}, z: {both([f'M.Yes({ok(i, q1)})' for i in R4])}) ->
    I.covers(Nat.mul({num}, S.ticks(w)), Nat.add(Nat.mul({X_}, Nat.mul(1n, L.gained(~{out}, w, {q1}, {st}))), Nat.mul({c_}n, {X_}))):
{opn('z', [f's{i}' for i in R4])}  at_{k}({TA_}, w, np, nb, {IN}, {A(RT)}, {HV}, {SS_})

def sure_{k}({TBD}, +l: B.Luck, {CD}, {RT}, {HY}) ->
    L.sure_from(~{out}, R.Rate{{{num}, Nu.sixty(p)}}, 1n, {GS}, G.Live{{{q2}, {st}}}):
  (Nat.mul({c_}n, {X_}), +w => fair => {k}_by({TA_}, w, {CP}, {CB_}, {A(CD)}, {A(RT)}, {HV},
    both_settle({', '.join(ok(i, q2) for i in R4)}, {', '.join(f'R.Rate{{e{i}, Nu.sixty(d{i})}}' for i in R4)}, w, {q2}, {st}, {', '.join(['{==}'] * NI)}, fair)))

'''
    RC = REC
    JB = lambda tm: f"G.init(G.Job{{{RC}, St.print({', '.join(f'R.Rate{{c{i}, b{i}}}' for i in R4)}), {tm}, l}})"
    LV_ = lambda tm: f'G.Live{{Ru.plant({tm}, True{{}}, {CP}, {CB_}, {IN}, 0n), {st}}}'
    beg = lambda tm: f'%Equal.sym(G.Live, {JB(tm)}, {LV_(tm)}, St.begin_eq({tm}, l, {A(CD)}))'
    part = lambda k: f'''({beg(KIND[k][0])} : L.sure_from(~{KIND[k][2]}, R.Rate{{{NUMOF[k]}, Nu.sixty(p)}}, 1n, {GS}, {'_' if k == 'sells' else f'G.aim({KIND[k][1]}, _)'})
        sure_{k}({TA_}, l, {A(CD)}, {A(RT)}, {HV}))'''
    xs = [f'x{i}' for i in R4]; ys = [f'y{i}' for i in R4]
    HEADS = ''; pv = 'g'
    for i in R4: HEADS += f'      (+g{i}, +t{i}) = {pv}\n      (+h{i}, +k{i}) = g{i}\n'; pv = f't{i}'
    s += f'''# The 4x2: 8 tiles, cost COST.
def chosen() -> Up.Print:
  Up.Print{{8n, COSTn, St.print({', '.join([TOPR] * NI)})}}

def Fits(+rs: +List<R.Rate>, +r: R.Rate) -> Data:
  Up.Enough(L.inlets(Up.base_of(chosen())), rs, {RC}, r, G.tiles_of(Up.base_of(chosen())))

def Held(+rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck) -> Type:
  L.Steady({RC}, r, 1n, L.asked(L.supplied(Up.base_of(chosen()), gs)), Up.begin({RC}, chosen(), rs, M.Nominal{{}}, l), Up.begin({RC}, chosen(), rs, M.Float{{}}, l))

def held4({TBD}, r: R.Rate, {', '.join(v + ': R.Rate' for v in xs + ys)}, +l: B.Luck, +le: R.Le(r, {TOPR}), +h: Fits([{', '.join(xs)}], r), +g: Fits([{', '.join(ys)}], r)) -> Held([{', '.join(xs)}], [{', '.join(ys)}], r, l):
  match r {' '.join(xs + ys)}:
    case R.Rate{{+a, +p}} {' '.join(f'R.Rate{{+c{i}, +b{i}}}' for i in R4)} {' '.join(f'R.Rate{{+e{i}, +d{i}}}' for i in R4)}:
{HEADS}      ({part('sells')},
       ({part('workP')}, Unit{{}}))

'''
    def cases(var, vs, ty, hh, done, goal):
        o = ''
        for n in range(NI + 2):
            if n == NI:
                pat = 'Nil{}'
                for v in reversed(vs): pat = f'Con{{{v}, {pat}}}'
                o += f'    case {pat}:\n      {done}\n'; continue
            use = vs[:min(n, NI)]; pat = 'Nil{}' if n < NI else 'Con{z, more}'
            for v in reversed(use): pat = f'Con{{{v}, {pat}}}'
            val = pat; o += f'    case {pat}:\n'; cur = hh
            for j in range(len(use)):
                o += f'      (+{hh}{2*j+1}, +{hh}{2*j+2}) = {cur}\n'; cur = f'{hh}{2*j+2}'
            o += f'      Nu.no_way({goal(val)}, {cur})\n'
        return o
    XL = f"[{', '.join(xs)}]"
    s += f'''def held.gs({TBD}, {', '.join(f'+{v}: R.Rate' for v in xs)}, gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, {TOPR}), +h: Fits({XL}, r), +g: Fits(gs, r)) -> Held({XL}, gs, r, l):
  match gs:
{cases('gs', ys, None, 'g', f"held4({TA_}, r, {', '.join(xs + ys)}, l, le, h, g)", lambda v: f'Held({XL}, {v}, r, l)')}
def held({TBD}, rs: +List<R.Rate>, +gs: +List<R.Rate>, +r: R.Rate, +l: B.Luck, +le: R.Le(r, {TOPR}), +h: Fits(rs, r), +g: Fits(gs, r)) -> Held(rs, gs, r, l):
  match rs:
{cases('rs', xs, None, 'h', f"held.gs({TA_}, {', '.join(xs)}, gs, r, l, le, h, g)", lambda v: f'Held({v}, gs, r, l)')}'''
    s = s.replace('# ---- The start ----\n', '''# ---- The start ----
''' + ''.join(f'''
def quiet_{m}(t: M.Timing) -> Be.Timed(t, {k}, {l}, 0n, 0):
  match t:
    case M.Nominal{{}}:
      (({{==}}, ({{==}}, {{==}})), {{==}})
    case M.Float{{}}:
      (({{==}}, ({{==}}, {{==}})), {{==}})
''' for m, k, l in (('P', KP, '1n'), ('B', KB, '0n'))), 1)
    s = s.replace('COST', str(COST))
    write(F_ + 'Close', '''For any tables of belt rows that pass the check of PyraTable.bend (ChainGlassAny.bend puts them in):
THE 4x2 WITH A PULVERIZER AND A KILN (8 tiles) KEEPS UP AT EVERY RATE UP TO 3/2 METAGLASS A SECOND, whatever
pattern scrap and lead come in, for every neighbour order: under Nominal timing it delivers the metaglass, under Float
the pulverizer does the work for it (AnyUp of GenUp.bend, recipe metaglass_from_scrap).
Written by explore/chains2/gen/gen_close.py.''', s, 'Cl')
    write(F_ + 'Any', '''The tables are checked for the speeds as numbers. The kernel must not compare the two forms inside the check of
a table (it would run the check), so the speeds are exchanged by equations. Written by explore/chains2/gen/gen_close.py.''', f'''def slow_is() -> {{On.slow() == 18790482 : U32}}:
  {{==}}

def quick_is() -> {{On.quick() == 43003360 : U32}}:
  {{==}}

def quick_ok() -> M.Yes(Ta.pages_fine(Bl.ins(), Bl.ins(), On.quick(), 15n, True{{}})):
  %Equal.sym(U32, On.quick(), 43003360, quick_is()) : M.Yes(Ta.pages_fine(Bl.ins(), Bl.ins(), _, 15n, True{{}}))
  Bl.ins_closed()

def outs_ok() -> M.Yes(Ta.pages_fine(La.outs(), La.outs(), On.slow(), 29n, False{{}})):
  %Equal.sym(U32, On.slow(), 18790482, slow_is()) : M.Yes(Ta.pages_fine(La.outs(), La.outs(), _, 29n, False{{}}))
  La.outs_closed()

# THE 4x2 THAT MAKES METAGLASS FROM LEAD AND SCRAP (8 tiles, cost {COST}) KEEPS UP AT EVERY RATE UP TO 3/2 A SECOND,
# whatever pattern the two raw items come in as long as they keep the guarantee, and for every neighbour order: under
# Nominal timing it delivers the metaglass, under Float the pulverizer does the work for it.
law chain_any:
  Up.AnyUp({REC}, Cl.chosen(), {TOPR})

def chain_any():
  +r => +some => +le => +rs => +h => +gs => +g => +fit => +l =>
    Cl.held(Bl.ins(), La.outs(), quick_ok(), outs_ok(), {{==}}, {{==}}, {{==}}, {{==}}, Ot.outs_nigh(), rs, gs, r, l, le, h, g)
''', 'An')
