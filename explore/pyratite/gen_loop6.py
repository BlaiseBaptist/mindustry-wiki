# The end of a craft, the choice between the mixer's cases, and the loop.
OPE = 'On.Bt{Li.P0{}, M.one(), n}'; NW = 'On.Bt{Li.P1{0}, M.one(), 0n}'
WK = 'Nat.is_eq(n, 60n)'
INVE = inv('1n+f', O=OPE, todo='0n <> todo', r='0n'); vve = vis(0, O=OPE)
PO = 'M.lower((Be.after(tm, p) - Be.full(tm) : U32), Be.whole())'
OVER = f'Se.Over({arg(ENV)}, a, s, c, p, tn, S, n, L, C, x, y, z, done, todo, sold)'
nm = 'SOLCxyz'
su6 = lambda k: 'o%s + (o%s + (o%s + (o%s + (o%s + (o%s + o%s)))))' % tuple('Z' if (q_ == 'O' and k) else q_ for q_ in nm)
LG = '@lin{{ oO + (oS + (0 + (oL + (oC + (ox + (oy + oz)))))) <= ' + su6(0) + ' ||| ' + ' ||| '.join(f"o{q_} := " + ('M.ones(%s)' % WK if q_ == 'O' else f'Or.slept(nap({q_}))' if q_ in 'SLC' else f'Or.slept({q_})') for q_ in nm) + ' }}'
out += f'''def ones_two(c: Bool) -> {{Nat.add(M.ones(Bool.not(c)), M.ones(c)) == 1n : Nat}}:
  match c:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

# The craft ends: its item goes to the outlet belt, which is empty.
def mix_over({CD}, +f: Nat, {dec(ST, ('O','r'))}, +n: Nat, inv: {INVE}, +o2: {{u0 == 1n : Nat}}, +ep: {{power(late, t) == True{{}} : Bool}}, +el: {{U32.is_lt(Be.after(tm, p), Be.full(tm)) == False{{}} : Bool}}, +ha: T.Le(2n, a), +hs: T.Le(2n, s), +hc: T.Le(1n, c), +bl: Be.Left(tm, 79n, {PO}), +tt: T.Le(lag, Nat.add(top, N)), +dd: Did(1n, wk, p, p0, tm), ov: {OVER}) -> {RES(vve)}:
{split()}  (+k, +h) = ov
  (St{{{S_(a='Nat.sub(a, 2n)', s='Nat.sub(s, 2n)', c='Nat.sub(c, 1n)', p=PO, tn='1n+k', O=NW, done='0n <> done', todo=f'M.wake({WK}, 3n, todo)', r='79n', lag='Nat.sub(lag, D)', wk='1n', u0='0n', u3=f'Nat.add(u3, M.ones({WK}))')}}}, (h,
    {pack(vo=f"(%ones_two({WK}) : Or.Ord(f, 0n <> done, M.wake({WK}, 3n, todo), 0n, u1, Nat.add(u3, M.ones({WK})), u5, u6, Or.awake(nap(S)), _, Or.awake(nap(L)), Or.awake(nap(C)), {NAPS(O=NW)}, 0n); Or.ord_give({WK}, f, done, todo, {ordargs()}, 0n, {AW(O=OPE)}, {NAPS(O=OPE)}, Or.slept(n), {NAPS(O=NW)}, vo, o2, {LG}, A.le_refl(Or.slept(n))))",
          vl='works_b(L, rsI, N, q, C1, E0, Nat.mul(79n, D), lag, Nat.sub(a, 2n), u5, D, Nat.mul(0n, D), a, vl, pay(a, 2n, q, D, ha, fq))',
          vs='works_b(S, rsS, N, q, C1, E1, Nat.mul(79n, D), lag, Nat.sub(s, 2n), u1, D, Nat.mul(0n, D), s, vs, pay(s, 2n, q, D, hs, fq))',
          vc='works_b(C, rsI, N, qc, C2, E2, Nat.mul(79n, D), lag, Nat.sub(c, 1n), u6, D, Nat.mul(0n, D), c, vc, pay(c, 1n, qc, D, hc, fc))',
          vk='bl', vu=f'({{==}}, (mO, (Ta.k_push(rsO, On.slow(), mO, False{{}}, okO, Li.P0{{}}, M.one(), 0n, ({Z}, (iO, A.le_of_eq(Ta.wait(rsO, {Z}), 0n, jO))), {{==}}), full_wait(mO, Nat.add(u3, M.ones({WK})), fO))))',
          vw='flat(u0, N, Nat.sub(lag, D), top, less_top(lag, D, N, top, tt, fD))', vh='(%Equal.sym(Bool, power(late, t), True{}, ep) : Cold(_, Nat.sub(lag, D), top); Unit{})',
          ve='sell_over(tm, lagS, D, lag, V, fV, ve)', vn='did_more(wk, p, p0, tm, dd, lag0, lag, D, vn)',
          vd='(%wind_no(tm, Be.after(tm, p), el) : Did(0n, 1n, _, p0, tm); did_step(wk, p, p0, tm, dd))')}))

'''
out = out.replace('def ones_two(', '''def full_wait(+m: Nat, +u: Nat, +h: T.Le(m, 79n)) -> T.Le(Nat.add(m, 0n), Nat.add(79n, u)):
  @lin{{ m + 0 <= 79 + u ||| m <= 79 :: h }}

def ones_two(''', 1)
BLN = '+b: Li.Pos, +low: U32, +n: Nat'
# Not empty: can't be.
out += f'''# The outlet belt can't hold an item when a craft ends.
def jam_no(+rs: {PG}, +b: Li.Pos, +low: U32, +u3: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), mO, False{{}})), +so: M.Yes(Li.some(b)), +h: T.Le(u3, 1n), +mO: Nat, o: Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 1n), Nat.add(0n, u3)))>) -> Empty:
  (+v, kg) = o
  (k, +g) = kg
  +w = {{Ta.k_shut(rs, On.slow(), mO, False{{}}, ok, b, low, v, k, waits(b, low, so)) : T.Le(1n, v)}}
  M.clash(@lin{{{{ 1 <= 0 ||| v + 1 <= 0 + u3 :: g ||| u3 <= 1 :: h ||| 1 <= v :: w }}}})

def jam_no2(+rs: {PG}, +b: Li.Pos, +low: U32, +n: Nat, +u3: Nat, +mO: Nat, +ok: M.Yes(Ta.pages_fine(rs, rs, On.slow(), mO, False{{}})), +so: M.Yes(Li.some(b)), +h: T.Le(u3, 1n), o: M.Both({{n == 0n : Nat}}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 1n), Nat.add(0n, u3)))>)) -> Empty:
  (e, sg) = o
  jam_no(rs, b, low, u3, ok, so, h, mO, sg)

'''.replace('+u3: Nat, +ok: M.Yes', '+u3: Nat, +mO: Nat, +ok: M.Yes').replace('+h: T.Le(u3, 1n), +mO: Nat, o:', '+h: T.Le(u3, 1n), o:').replace('ok, so, h, mO, sg)', 'mO, ok, so, h, sg)')
FACTS2 = f'+o2: {{u0 == 1n : Nat}}, +ep: {{power(late, t) == True{{}} : Bool}}, +el: {{U32.is_lt(Be.after(tm, p), Be.full(tm)) == False{{}} : Bool}}, +ha: T.Le(2n, a), +hs: T.Le(2n, s), +hc: T.Le(1n, c)'
INVO = inv('1n+f', todo='0n <> todo', r='0n')
INVB = inv('1n+f', O='On.Bt{b, low, n}', todo='0n <> todo', r='0n')
nOr = arg([z for z in ST if z[0] not in ('O','r')])
SAe = lambda o: S_(O=o, todo='0n <> todo', r='0n')
out += f'''def over_0({CD}, +f: Nat, {dec(ST, ('O','r'))}, +low: U32, +n: Nat, +inv: {inv('1n+f', O='On.Bt{Li.P0{}, low, n}', todo='0n <> todo', r='0n')}, {FACTS2}, +bl: Be.Left(tm, 79n, {PO}), +dd: Did(1n, wk, p, p0, tm), +lo: {{M.one() == low : U32}}) -> {RES(vis(0, O='On.Bt{Li.P0{}, low, n}'))}:
  %lo : {RES(vis(0, O='On.Bt{Li.P0{}, _, n}'))}
  mix_over({CA}, f, {nOr}, n, (%Equal.sym(U32, M.one(), low, lo) : {inv('1n+f', O='On.Bt{Li.P0{}, _, n}', todo='0n <> todo', r='0n')}; inv), o2, ep, el, ha, hs, hc, bl, behind({CTXA}, 1n+f, {SAe('On.Bt{Li.P0{}, low, n}')}, inv), dd,
    Se.mix_over({arg(ENV)}, a, s, c, p, tn, S, n, L, C, x, y, z, done, todo, sold, Equal.trans(Bool, {RD}, True{{}}, True{{}}, ready_is(late, t, a, s, c, True{{}}, True{{}}, True{{}}, True{{}}, ep, ha, hs, hc), {{==}}), el))

def low_one(+low: U32, +n: Nat, o: M.Both({{low == M.one() : U32}}, T.Le(n, 60n))) -> {{M.one() == low : U32}}:
  (e, g) = o
  Equal.sym(U32, low, M.one(), e)

def three_most({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> T.Le(u3, 1n):
{split()}  seat_most(Tu.Of{{3n}}, done, todo, Or.awake(nap(O)), u3, 1n, seat_3(f, done, todo, {ordargs()}, {AW()}, {NAPS()}, Or.slept(nap(O)), vo), slept_most(Bool.not(Nat.is_eq(nap(O), 60n))))

def over({CD}, +f: Nat, {dec(ST, ('O','r'))}, O: On.Bt, +inv: {INVO}, {FACTS2}, +bl: Be.Left(tm, 79n, {PO}), +dd: Did(1n, wk, p, p0, tm)) -> {RES(vis(0))}:
  match O:
    case On.Bt{{Li.P0{{}}, +low, +n}}:
      over_0({CA}, f, {nOr}, low, n, inv, o2, ep, el, ha, hs, hc, bl, dd, low_one(low, n, out_of({CTXA}, 1n+f, {SAe('On.Bt{Li.P0{}, low, n}')}, inv)))
''' + ''.join(f'''    case On.Bt{{{Pk_}, +low, +n}}:
      Empty.absurd({RES(vis(0, O='On.Bt{%s, low, n}' % Pn_))}, jam_no2(rsO, {Pn_}, low, n, u3, mO, okO, {{==}}, three_most({CTXA}, 1n+f, {SAe('On.Bt{%s, low, n}' % Pn_)}, inv), (%o2 : Out(On.Bt{{{Pn_}, low, n}}, rsO, 0n, _, u3); out_of({CTXA}, 1n+f, {SAe('On.Bt{%s, low, n}' % Pn_)}, inv))))
''' for k in (1, 2, 3) for Pk_, Pn_ in [('Li.P%d{%s}' % (k, ', '.join('+h%d' % j for j in range(k))), 'Li.P%d{%s}' % (k, ', '.join('h%d' % j for j in range(k))))]) + '\n'
exec(open(f'{HERE}/gen_loop7.py').read()) if os.path.exists(f'{HERE}/gen_loop7.py') else None
