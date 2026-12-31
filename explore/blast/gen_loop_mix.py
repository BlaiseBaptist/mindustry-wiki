# The mixer's visit and the loop of gen_loop.py (run by it).
WM = work(); INV0 = inv('1n+f', todo='0n <> todo'); vv0 = vis(0); SAI = S_(todo='0n <> todo')
RD = 'Se.ready(late, t, s, c)'; PW = 'Lo.power(late, t)'
RV = lambda cp, cs, cc: f'(({cp} && True{{}}) && ({cs} && (True{{}} && ({cc} && True{{}}))))'
AFT = 'Be.after(tm, p)'; FULL = 'Be.full(tm)'
ORD0 = f"Bo.ord_go(0n, f, done, todo, {ordargs()}, {ordargs(u0='0n')}, {AW()}, {NAPS()}, {SLO}, vo, o2, {E6(4)})"
P2 = f'M.lower({AFT}, Be.whole())'
works_b = lambda X, h, u, E, new, r2, g: f'Lo.works_b({X}, rsS, N, q, C1, {E}, Nat.mul({r2}, D), lag, {new}, {u}, D, Nat.mul(OLD, D), {h}, {"vs" if X == "S" else "vc"}, {g})'
OUTU = lambda z, h: f'Lo.out_done(O, rsO, r, u3, (%o2 : Lo.Out(O, rsO, r, _, u3); vu), {z}, {h})'
PWU = f'(%Equal.sym(Bool, {PW}, True{{}}, ep) : Lo.Cold(_, Nat.sub(lag, D), top); Unit{{}})'
out += f'''# ---- The mixer ----

def ready_is(+late: Bool, +t: B.Tick, +s: Nat, +c: Nat, +cp: Bool, +cs: Bool, +cc: Bool, +ep: {{{PW} == cp : Bool}}, +es: {{Nat.is_le(1n, s) == cs : Bool}}, +ec: {{Nat.is_le(1n, c) == cc : Bool}}) ->
    {{{RD} == {RV('cp', 'cs', 'cc')} : Bool}}:
  %Equal.sym(Bool, {PW}, cp, ep) : {{{RV('_', 'Nat.is_le(1n, s)', 'Nat.is_le(1n, c)')} == {RV('cp', 'cs', 'cc')} : Bool}}
  %Equal.sym(Bool, Nat.is_le(1n, s), cs, es) : {{{RV('cp', '_', 'Nat.is_le(1n, c)')} == {RV('cp', 'cs', 'cc')} : Bool}}
  %Equal.sym(Bool, Nat.is_le(1n, c), cc, ec) : {{{RV('cp', 'cs', '_')} == {RV('cp', 'cs', 'cc')} : Bool}}
  {{==}}

''' + get('cold_of', 'vh', f'Lo.Cold({PW}, lag, top)') + get('did_of', 'vd', 'Lo.Did(u0, wk, p, p0, tm)') + f'''# It stands still in this tick.
def mix_idle({CD}, +f: Nat, {SD}, inv: {INV0}, +o2: {{u0 == 1n : Nat}}, +rd: {{{RD} == False{{}} : Bool}}, +lw: T.Le(lag, top)) -> {RES(vv0)}:
{split()}  (St{{{S_(done='0n <> done', u0='0n')}}}, (Se.mix_rest({ENVA}, {MXA}, {STS}, rd),
    {pack(vo=ORD0, vu=OUTU('r', 'A.le_succ(r)'), vw='Lo.flat(u0, N, lag, top, lw)', vd='Lo.did_none(wk, p, p0, tm, (%o2 : Lo.Did(_, wk, p, p0, tm); vd))')}))

# It works and the craft goes on.
def mix_step({CD}, +f: Nat, {SD}, inv: {INV0}, +o2: {{u0 == 1n : Nat}}, +rd: {{{RD} == True{{}} : Bool}}, +ep: {{{PW} == True{{}} : Bool}}, +el: {{U32.is_lt({AFT}, {FULL}) == True{{}} : Bool}}, bt: M.Both(Be.Real(tm, r), Be.Left(tm, A.pred(r), {P2})), +tt: T.Le(lag, Nat.add(top, N)), +dd: Lo.Did(1n, wk, p, p0, tm)) -> {RES(vv0)}:
{split()}  (br, bl) = bt
  (St{{{S_(done='0n <> done', u0='0n', p=P2, r='A.pred(r)', lag='Nat.sub(lag, D)', wk='1n')}}}, (Se.mix_on({ENVA}, {MXA}, {STS}, rd, el),
    {pack(vo=ORD0, vs=works_b('S', 's', 'u1', 'E0', 's', 'A.pred(r)', 'Lo.step_on(r, s, q, D)').replace('OLD', 'r'), vc=works_b('C', 'c', 'u2', 'E1', 'c', 'A.pred(r)', 'Lo.step_on(r, c, q, D)').replace('OLD', 'r'),
          vk='bl', vu=OUTU('A.pred(r)', 'Lo.pred_up(r)'), vw='Lo.flat(u0, N, Nat.sub(lag, D), top, Lo.less_top(lag, D, N, top, tt, fD))', vh=PWU,
          ve='Lo.sell_step(tm, lagS, r, D, lag, Lo.held(O), V, br, ve)', vn='Lo.did_more(wk, p, p0, tm, dd, lag0, lag, D, vn)',
          vd=f'(%Lo.wind_yes(tm, {AFT}, el) : Lo.Did(0n, 1n, _, p0, tm); Lo.did_step(wk, p, p0, tm, dd))')}))

'''
# ---- the end of a craft ----
OPE = 'On.Bt{Li.P0{}, M.one(), n}'; NW = 'On.Bt{Li.P1{0}, M.one(), 0n}'; WK = 'Nat.is_eq(n, 60n)'
INVE = inv('1n+f', O=OPE, todo='0n <> todo', r='0n'); vve = vis(0, O=OPE)
PO = f'M.lower(({AFT} - {FULL} : U32), Be.whole())'
OVER = f'Se.Over({ENVA}, {MXA}, S, C, n, x, y, done, todo, sold)'
LG = '@lin{{ oO + (oS + (oC + (0 + (ox + oy)))) <= ' + su() + ' ||| ' + ' ||| '.join(f"o{q_} := " + (f'M.ones({WK})' if q_ == 'O' else f'Or.slept(Lo.nap({q_}))' if q_ in 'SC' else f'Or.slept({q_})') for q_ in 'SCOxy') + ' }}'
ELF = f'+el: {{U32.is_lt({AFT}, {FULL}) == False{{}} : Bool}}'
HV = '+hs: T.Le(1n, s), +hc: T.Le(1n, c)'
FACTS2 = f'+o2: {{u0 == 1n : Nat}}, +ep: {{{PW} == True{{}} : Bool}}, {ELF}, {HV}'
nOr = sel('O', 'r')
out += f'''# The craft ends: its item goes to the outlet belt, which is empty.
def mix_over({CD}, +f: Nat, {noX('O','r')}, +n: Nat, inv: {INVE}, {FACTS2}, +bl: Be.Left(tm, 79n, {PO}), +tt: T.Le(lag, Nat.add(top, N)), +dd: Lo.Did(1n, wk, p, p0, tm), ov: {OVER}) -> {RES(vve)}:
{split()}  (+k, +h) = ov
  (St{{{S_(s='Nat.sub(s, 1n)', c='Nat.sub(c, 1n)', p=PO, tn='1n+k', O=NW, done='0n <> done', todo=f'M.wake({WK}, 3n, todo)', r='79n', lag='Nat.sub(lag, D)', wk='1n', u0='0n', u3=f'Nat.add(u3, M.ones({WK}))')}}}, (h,
    {pack(vo=f"(%Lo.ones_two({WK}) : Bo.Ord(f, 0n <> done, M.wake({WK}, 3n, todo), 0n, u1, u2, Nat.add(u3, M.ones({WK})), Or.awake(Lo.nap(S)), Or.awake(Lo.nap(C)), _, {NAPS(O=NW)}, 0n); Bo.ord_give({WK}, f, done, todo, {ordargs()}, 0n, {AW(O=OPE)}, {NAPS(O=OPE)}, Or.slept(n), {NAPS(O=NW)}, vo, o2, {LG}, A.le_refl(Or.slept(n))))",
          vs=works_b('S', 's', 'u1', 'E0', 'Nat.sub(s, 1n)', '79n', 'Lo.pay(s, 1n, q, D, hs, fq)').replace('OLD', '0n'), vc=works_b('C', 'c', 'u2', 'E1', 'Nat.sub(c, 1n)', '79n', 'Lo.pay(c, 1n, q, D, hc, fq)').replace('OLD', '0n'),
          vk='bl', vu=f'({{==}}, (mO, (Ta.k_push(rsO, On.slow(), mO, False{{}}, okO, Li.P0{{}}, M.one(), 0n, ({ZI}, (iO, A.le_of_eq(Ta.wait(rsO, {ZI}), 0n, jO))), {{==}}), Lo.full_wait(mO, Nat.add(u3, M.ones({WK})), fO))))',
          vw='Lo.flat(u0, N, Nat.sub(lag, D), top, Lo.less_top(lag, D, N, top, tt, fD))', vh=PWU,
          ve='Lo.sell_over(tm, lagS, D, lag, V, fV, ve)', vn='Lo.did_more(wk, p, p0, tm, dd, lag0, lag, D, vn)',
          vd=f'(%Lo.wind_no(tm, {AFT}, el) : Lo.Did(0n, 1n, _, p0, tm); Lo.did_step(wk, p, p0, tm, dd))')}))

'''
rdy = lambda cp, cs, cc, v, es='es', ec='ec': f'Equal.trans(Bool, {RD}, {v}, {v}, ready_is(late, t, s, c, {cp}, {cs}, {cc}, ep, {es}, {ec}), {{==}})'
Y, NO = 'True{}', 'False{}'
SAe = lambda o: S_(O=o, todo='0n <> todo', r='0n'); BLT = f'+bl: Be.Left(tm, 79n, {PO})'; DDT = '+dd: Lo.Did(1n, wk, p, p0, tm)'
iv0 = lambda o: inv('1n+f', O=o, todo='0n <> todo', r='0n')
out += f'''def over_0({CD}, +f: Nat, {noX('O','r')}, +low: U32, +n: Nat, +inv: {iv0('On.Bt{Li.P0{}, low, n}')}, {FACTS2}, {BLT}, {DDT}, +lo: {{M.one() == low : U32}}) -> {RES(vis(0, O='On.Bt{Li.P0{}, low, n}'))}:
  %lo : {RES(vis(0, O='On.Bt{Li.P0{}, _, n}'))}
  mix_over({CA}, f, {nOr}, n, (%Equal.sym(U32, M.one(), low, lo) : {iv0('On.Bt{Li.P0{}, _, n}')}; inv), o2, ep, el, hs, hc, bl, behind({CTXA}, 1n+f, {SAe('On.Bt{Li.P0{}, low, n}')}, inv), dd,
    Se.mix_over({ENVA}, {MXA}, S, C, n, x, y, done, todo, sold, {rdy(Y, Y, Y, Y, 'hs', 'hc')}, el))

''' + get('three_most', f'Lo.seat_most(Tu.Of{{3n}}, done, todo, Or.awake(Lo.nap(O)), u3, 1n, seat_3(f, done, todo, {ordargs()}, {AW()}, {NAPS()}, {SLO}, vo), Lo.slept_most(Bool.not(Nat.is_eq(Lo.nap(O), 60n))))', 'T.Le(u3, 1n)') + f'''def over({CD}, +f: Nat, {noX('O','r')}, O: On.Bt, +inv: {inv('1n+f', todo='0n <> todo', r='0n')}, {FACTS2}, {BLT}, {DDT}) -> {RES(vv0)}:
  match O:
    case On.Bt{{Li.P0{{}}, +low, +n}}:
      over_0({CA}, f, {nOr}, low, n, inv, o2, ep, el, hs, hc, bl, dd, Lo.low_one(low, n, out_of({CTXA}, 1n+f, {SAe('On.Bt{Li.P0{}, low, n}')}, inv)))
''' + ''.join(f'''    case On.Bt{{{Pk_}, +low, +n}}:
      Empty.absurd({RES(vis(0, O='On.Bt{%s, low, n}' % Pn_))}, Lo.jam_no2(rsO, {Pn_}, low, n, u3, mO, okO, {{==}}, three_most({CTXA}, 1n+f, {SAe('On.Bt{%s, low, n}' % Pn_)}, inv), (%o2 : Lo.Out(On.Bt{{{Pn_}, low, n}}, rsO, 0n, _, u3); out_of({CTXA}, 1n+f, {SAe('On.Bt{%s, low, n}' % Pn_)}, inv))))
''' for k in (1, 2, 3) for Pk_, Pn_ in [('Li.P%d{%s}' % (k, ', '.join('+h%d' % j for j in range(k))), 'Li.P%d{%s}' % (k, ', '.join('h%d' % j for j in range(k))))]) + '\n'
FC = f'+o2: {{u0 == 1n : Nat}}, {DDT}'; ATH = f'{CTXA}, 1n+f, {SAI}, inv'
R79 = f'A.mul_le_mul_r(r, 79n, D, Be.left_most(tm, r, p, left_of({ATH})))'
idle = lambda X, h, u, E, i, e: f'Lo.idle_b({X}, rsS, N, q, C1, {E}, Nat.mul(r, D), lag, {h}, {u}, in_of_{i}({ATH}), f{E}, 0n, top, Nat.mul(79n, D), Lo.few(0n, {h}, {e}), {R79}, f9)'
out += f'''def over_r({CD}, +f: Nat, {SD}, +inv: {INV0}, {FACTS2}, bb: M.Both({{r == 0n : Nat}}, Be.Left(tm, 79n, {PO})), {DDT}) -> {RES(vv0)}:
  (+re, bl) = bb
  over({CA}, f, {nOr}, O, (%re : {inv('1n+f', todo='0n <> todo', r='_')}; inv), o2, ep, el, hs, hc, bl, dd)

def works(cl: Bool, {CD}, +f: Nat, {SD}, +inv: {INV0}, {FC}, +ep: {{{PW} == True{{}} : Bool}}, {HV}, +el: {{U32.is_lt({AFT}, {FULL}) == cl : Bool}}) -> {RES(vv0)}:
  match cl:
    case True{{}}:
      mix_step({CA}, f, {SA}, inv, o2, {rdy(Y, Y, Y, Y, 'hs', 'hc')}, ep, el, Be.beat_on(tm, r, p, left_of({ATH}), el), behind({ATH}), dd)
    case False{{}}:
      over_r({CA}, f, {SA}, inv, o2, ep, el, hs, hc, Be.beat_over(tm, r, p, left_of({ATH}), el), dd)

def choose(cp: Bool, cs: Bool, cc: Bool, {CD}, +f: Nat, {SD}, +inv: {INV0}, {FC}, +ep: {{{PW} == cp : Bool}}, +es: {{Nat.is_le(1n, s) == cs : Bool}}, +ec: {{Nat.is_le(1n, c) == cc : Bool}}) -> {RES(vv0)}:
  match cp cs cc:
    case False{{}} +cs +cc:
      mix_idle({CA}, f, {SA}, inv, o2, {rdy(NO, 'cs', 'cc', NO)}, (%ep : Lo.Cold(_, lag, top); cold_of({ATH})))
    case True{{}} False{{}} +cc:
      mix_idle({CA}, f, {SA}, inv, o2, {rdy(Y, NO, 'cc', NO)}, {idle('S', 's', 'u1', 'E0', 1, 'es')})
    case True{{}} True{{}} False{{}}:
      mix_idle({CA}, f, {SA}, inv, o2, {rdy(Y, Y, NO, NO)}, {idle('C', 'c', 'u2', 'E1', 2, 'ec')})
    case True{{}} True{{}} True{{}}:
      works(U32.is_lt({AFT}, {FULL}), {CA}, f, {SA}, inv, o2, dd, ep, es, ec, {{==}})

def vis_0.go({CD}, +f: Nat, {SD}, +inv: {INV0}, own: M.Both({{Nat.is_eq(0n, 60n) == False{{}} : Bool}}, {{u0 == 1n : Nat}})) -> {RES(vv0)}:
  (o1, +o2) = own
  choose({PW}, Nat.is_le(1n, s), Nat.is_le(1n, c), {CA}, f, {SA}, inv, o2, (%o2 : Lo.Did(_, wk, p, p0, tm); did_of({ATH})), {{==}}, {{==}}, {{==}})

def vis_0({CD}, +f: Nat, {SD}, +inv: {INV0}) -> {RES(vv0)}:
  vis_0.go({CA}, f, {SA}, inv, Or.seat_own(0n, done, todo, 0n, u0, seat_of_0({ATH}), {{==}}))

# ---- The loop ----

def ord_past({ORDD}) -> Or.Cnt(Tu.Past{{8n}}, done, todo, 0n):
  (h0, z0) = h
  (h1, z1) = z0
  (h2, z2) = z1
  (h3, z3) = z2
  (hp, z7) = z3
  (g1, g2) = hp
  g1

def ord_fuel({ORDD}) -> Or.Fuel(todo, o, f):
  (h0, z0) = h
  (h1, z1) = z0
  (h2, z2) = z1
  (h3, z3) = z2
  (hp, z7) = z3
  (hr, hf) = z7
  hf

''' + get('past_of', f'ord_past(f, done, todo, {ordargs()}, {AW()}, {NAPS()}, {SLO}, vo)', 'Or.Cnt(Tu.Past{8n}, done, todo, 0n)') + get('fuel_of', f'ord_fuel(f, done, todo, {ordargs()}, {AW()}, {NAPS()}, {SLO}, vo)', f'Or.Fuel(todo, {SLO}, f)') + f'''# Whichever block is next.
def any_visit(i: Nat, {CD}, +f: Nat, {SD}, +inv: {inv('1n+f', todo='Con{i, todo}')}) -> Res({CTXA}, f, Se.visit(tm, late, codes, t, i, {WM})):
  match i:
''' + ''.join(f'''    case {i}n:
      vis_{i}({CA if i < 4 else CTXA}, f, {SA}, inv)
''' for i in range(8)) + f'''    case 8n++j:
      Empty.absurd(Res({CTXA}, f, Se.visit(tm, late, codes, t, 8n+j, {WM})), Or.in_range(8n+j, 8n, done, todo, past_of({CTXA}, 1n+f, {S_(todo='Con{8n+j, todo}')}, inv), A.zero_le(j)))

def todo_of(x: St) -> +List<Nat>:
  match x:
    case St{{{SA}}}:
      todo

# At the end of the loop nothing is left to visit.
def End({CTX}, +w: G.Work) -> Data:
  Sigma<&2, &2, Nat, f => Sigma<&2, &2, St, x => M.Both({{w == work_st(x) : G.Work}}, M.Both(M.Yes(Lo.empty(todo_of(x))), Inv_st({CTXA}, f, x)))>>

def onward({CTX}, +f: Nat, +w: G.Work, rs2: Res({CTXA}, f, w), k: @+x: St -> @+h: Inv_st({CTXA}, f, x) -> End({CTXA}, G.run(f, {PP}, t, work_st(x)))) -> End({CTXA}, G.run(f, {PP}, t, w)):
  (+x, eh) = rs2
  (+e, +h) = eh
  %Equal.sym(G.Work, w, work_st(x), e) : End({CTXA}, G.run(f, {PP}, t, _))
  k(x, h)

def loop(f: Nat, {CD}, x: St, +inv: Inv_st({CTXA}, f, x)) -> End({CTXA}, G.run(f, {PP}, t, work_st(x))):
  match f x:
    case 0n St{{{', '.join('Nil{}' if n == 'todo' else '+' + n for n, _ in ST)}}}:
      (0n, (St{{{S_(todo='Nil{}')}}}, ({{==}}, ({{==}}, inv))))
    case 0n St{{{', '.join('Con{+i, +rest}' if n == 'todo' else '+' + n for n, _ in ST)}}}:
      Empty.absurd(End({CTXA}, G.run(0n, {PP}, t, {work(todo='Con{i, rest}')})), M.clash(fuel_of({CTXA}, 0n, {S_(todo='Con{i, rest}')}, inv)))
    case 1n++g St{{{', '.join('Nil{}' if n == 'todo' else '+' + n for n, _ in ST)}}}:
      (1n+g, (St{{{S_(todo='Nil{}')}}}, ({{==}}, ({{==}}, inv))))
    case 1n++g St{{{', '.join('Con{+i, +rest}' if n == 'todo' else '+' + n for n, _ in ST)}}}:
      onward({CTXA}, g, Se.visit(tm, late, codes, t, i, {work(todo='rest')}), any_visit(i, {CA}, g, {S_(todo='rest')}, inv), x2 => h => loop(g, {CA}, x2, h))
'''
