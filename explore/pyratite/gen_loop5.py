# The mixer's visit and the loop of gen_loop.py (run by it).
WM = work()
INV0 = inv('1n+f', todo='0n <> todo'); vv0 = vis(0)
RD = f'Se.ready(late, t, a, s, c)'
BASE = f'{CA}, f, {SA}, inv, o2'
SAI = S_(todo='0n <> todo')
out += f'''# ---- The mixer ----

def works_b(x: On.Bt, +rs: {PG}, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, +D: Nat, +old: Nat, +old_a: Nat, i: In_b(x, rs, N, q, C, E, old, lag, old_a, u), +g: T.Le(Nat.add(Nat.mul(old_a, q), old), Nat.add(D, Nat.add(Nat.mul(a, q), R)))) -> In_b(x, rs, N, q, C, E, R, Nat.sub(lag, D), a, u):
  match x:
    case On.Bt{{+b, +low, +n}}:
      In.in_work(rs, N, q, C, E, R, lag, a, u, b, low, n, D, old, old_a, i, g)

def idle_b(x: On.Bt, +rs: {PG}, +N: Nat, +q: Nat, +C: Nat, +E: Nat, +R: Nat, +lag: Nat, +a: Nat, +u: Nat, i: In_b(x, rs, N, q, C, E, R, lag, a, u), +e: T.Le(E, Nat.mul(5n, q)), +few: Nat, +top: Nat, +most: Nat, +ha: T.Le(a, few), +hr: T.Le(R, most),
  +h: T.Le(Nat.add(Nat.mul(few, q), Nat.add(Nat.mul(8n, q), Nat.add(most, C))), top)) -> T.Le(lag, top):
  match x:
    case On.Bt{{+b, +low, +n}}:
      In.in_idle(rs, N, q, C, E, R, lag, a, u, b, low, n, i, e, few, top, most, ha, hr, h)

def step_on(r: Nat, +a: Nat, +q: Nat, +D: Nat) -> T.Le(Nat.add(Nat.mul(a, q), Nat.mul(r, D)), Nat.add(D, Nat.add(Nat.mul(a, q), Nat.mul(A.pred(r), D)))):
  match r:
    case 0n:
      @lin{{{{ aq + 0 <= D + (aq + 0) ||| aq := Nat.mul(a, q) }}}}
    case 1n++k:
      @lin{{{{ aq + (D + x) <= D + (aq + x) ||| aq := Nat.mul(a, q) ||| x := Nat.mul(k, D) }}}}

# A craft pays with k items of worth q what its 79 steps to come are worth.
def pay(+a: Nat, +k: Nat, +q: Nat, +D: Nat, +h: T.Le(k, a), +g: T.Le(Nat.mul(k, q), Nat.mul(80n, D))) -> T.Le(Nat.add(Nat.mul(a, q), Nat.mul(0n, D)), Nat.add(D, Nat.add(Nat.mul(Nat.sub(a, k), q), Nat.mul(79n, D)))):
  +e = {{(%A.add_mul(k, Nat.sub(a, k), q) : T.Le(Nat.mul(a, q), _); A.mul_le_mul_r(a, Nat.add(k, Nat.sub(a, k)), q, A.le_of_eq(a, Nat.add(k, Nat.sub(a, k)), Su.sub_yes(a, k, h)))) : T.Le(Nat.mul(a, q), Nat.add(Nat.mul(k, q), Nat.mul(Nat.sub(a, k), q)))}}
  @lin{{{{ aq + 0 <= D + (x + 79*D) ||| aq <= kq + x :: e ||| kq <= 80*D :: g ||| aq := Nat.mul(a, q) ||| kq := Nat.mul(k, q) ||| x := Nat.mul(Nat.sub(a, k), q) }}}}

def out_done(x: On.Bt, +rs: {PG}, +r: Nat, +u3: Nat, o: Out(x, rs, r, 1n, u3), +z: Nat, +h: T.Le(r, 1n+z)) -> Out(x, rs, z, 0n, u3):
  match x:
    case On.Bt{{Li.P0{{}}, +low, +n}}:
      o
''' + ''.join(f'''    case On.Bt{{Li.P{k}{{{', '.join('+h%d' % j for j in range(k))}}}, +low, +n}}:
      out_fewer(Li.P{k}{{{', '.join('h%d' % j for j in range(k))}}}, low, n, rs, r, u3, z, h, o)
''' for k in (1, 2, 3)) + f'''
def flat(+u0: Nat, +N: Nat, +lag: Nat, +top: Nat, +h: T.Le(lag, top)) -> T.Le(lag, Nat.add(top, Nat.mul(0n, N))):
  @lin{{{{ lag <= top + 0 ||| lag <= top :: h }}}}

def did_none(wk: Nat, +p: U32, +p0: U32, +tm: M.Timing, d: Did(1n, wk, p, p0, tm)) -> Did(0n, wk, p, p0, tm):
  (+z, +e) = d
  %Equal.sym(Nat, wk, 0n, z) : Did(0n, _, p, p0, tm)
  Unit{{}}

def did_step(+wk: Nat, +p: U32, +p0: U32, +tm: M.Timing, d: Did(1n, wk, p, p0, tm)) -> Did(0n, 1n, wind(tm, Be.after(tm, p)), p0, tm):
  (+z, +e) = d
  ({{==}}, (%Equal.sym(U32, p, p0, e) : {{wind(tm, Be.after(tm, _)) == wind(tm, Be.after(tm, p0)) : U32}}; {{==}}))

def did_more(+wk: Nat, +p: U32, +p0: U32, +tm: M.Timing, d: Did(1n, wk, p, p0, tm), +lag0: Nat, +lag: Nat, +D: Nat, +h: T.Le(lag0, Nat.add(lag, Nat.mul(wk, D)))) -> T.Le(lag0, Nat.add(Nat.sub(lag, D), Nat.mul(1n, D))):
  (+z, +e) = d
  +g = {{(%z : T.Le(lag0, Nat.add(lag, Nat.mul(_, D))); h) : T.Le(lag0, Nat.add(lag, 0n))}}
  +k = {{Su.up(lag, D) : T.Le(lag, Nat.add(Nat.sub(lag, D), D))}}
  @lin{{{{ lag0 <= w + (D + 0) ||| lag0 <= lag + 0 :: g ||| lag <= w + D :: k ||| w := Nat.sub(lag, D) }}}}

def wind_yes(+tm: M.Timing, +x: U32, +h: {{U32.is_lt(x, Be.full(tm)) == True{{}} : Bool}}) -> {{wind(tm, x) == M.lower(x, Be.whole()) : U32}}:
  %Equal.sym(Bool, U32.is_lt(x, Be.full(tm)), True{{}}, h) : {{M.lower(M.pick(_, x, (x - Be.full(tm) : U32)), Be.whole()) == M.lower(x, Be.whole()) : U32}}
  {{==}}

def wind_no(+tm: M.Timing, +x: U32, +h: {{U32.is_lt(x, Be.full(tm)) == False{{}} : Bool}}) -> {{wind(tm, x) == M.lower((x - Be.full(tm) : U32), Be.whole()) : U32}}:
  %Equal.sym(Bool, U32.is_lt(x, Be.full(tm)), False{{}}, h) : {{M.lower(M.pick(_, x, (x - Be.full(tm) : U32)), Be.whole()) == M.lower((x - Be.full(tm) : U32), Be.whole()) : U32}}
  {{==}}

def sell_step(tm: M.Timing, +lagS: Nat, r: Nat, +D: Nat, +lag: Nat, +n: Nat, +V: Nat, +h: Be.Real(tm, r), +s: Sell(tm, lagS, r, D, lag, n, V)) -> Sell(tm, lagS, A.pred(r), D, Nat.sub(lag, D), n, V):
  match tm r:
    case M.Nominal{{}} 0n:
      Empty.absurd(Sell(M.Nominal{{}}, lagS, 0n, D, Nat.sub(lag, D), n, V), M.clash(h))
    case M.Nominal{{}} 1n++k:
      +e = {{Su.up(lag, D) : T.Le(lag, Nat.add(Nat.sub(lag, D), D))}}
      @lin{{{{ lagS + x <= w + (nV + 79*D) ||| lagS + (D + x) <= lag + (nV + 79*D) :: s ||| lag <= w + D :: e ||| x := Nat.mul(k, D) ||| w := Nat.sub(lag, D) ||| nV := Nat.mul(n, V) }}}}
    case M.Float{{}} r:
      Unit{{}}

def sell_over(tm: M.Timing, +lagS: Nat, +D: Nat, +lag: Nat, +V: Nat, +h: T.Le(Nat.mul(80n, D), V), +s: Sell(tm, lagS, 0n, D, lag, 0n, V)) -> Sell(tm, lagS, 79n, D, Nat.sub(lag, D), 1n, V):
  match tm:
    case M.Nominal{{}}:
      +e = {{Su.up(lag, D) : T.Le(lag, Nat.add(Nat.sub(lag, D), D))}}
      @lin{{{{ lagS + 79*D <= w + (V + 0 + 79*D) ||| lagS + 0 <= lag + (0 + 79*D) :: s ||| lag <= w + D :: e ||| 80*D <= V :: h ||| w := Nat.sub(lag, D) }}}}
    case M.Float{{}}:
      Unit{{}}

def ready_is(+late: Bool, +t: B.Tick, +a: Nat, +s: Nat, +c: Nat, +cp: Bool, +ca: Bool, +cs: Bool, +cc: Bool, +ep: {{power(late, t) == cp : Bool}}, +ea: {{Nat.is_le(2n, a) == ca : Bool}}, +es: {{Nat.is_le(2n, s) == cs : Bool}}, +ec: {{Nat.is_le(1n, c) == cc : Bool}}) ->
    {{{RD} == ((cp && True{{}}) && (ca && (cs && (cc && True{{}})))) : Bool}}:
  %Equal.sym(Bool, power(late, t), cp, ep) : {{((_ && True{{}}) && (Nat.is_le(2n, a) && (Nat.is_le(2n, s) && (Nat.is_le(1n, c) && True{{}})))) == ((cp && True{{}}) && (ca && (cs && (cc && True{{}})))) : Bool}}
  %Equal.sym(Bool, Nat.is_le(2n, a), ca, ea) : {{((cp && True{{}}) && (_ && (Nat.is_le(2n, s) && (Nat.is_le(1n, c) && True{{}})))) == ((cp && True{{}}) && (ca && (cs && (cc && True{{}})))) : Bool}}
  %Equal.sym(Bool, Nat.is_le(2n, s), cs, es) : {{((cp && True{{}}) && (ca && (_ && (Nat.is_le(1n, c) && True{{}})))) == ((cp && True{{}}) && (ca && (cs && (cc && True{{}})))) : Bool}}
  %Equal.sym(Bool, Nat.is_le(1n, c), cc, ec) : {{((cp && True{{}}) && (ca && (cs && (_ && True{{}})))) == ((cp && True{{}}) && (ca && (cs && (cc && True{{}})))) : Bool}}
  {{==}}

def few(+k: Nat, +a: Nat, +h: {{Nat.is_le(1n+k, a) == False{{}} : Bool}}) -> T.Le(a, k):
  A.succ_le_of_lt(a, 1n+k, A.lt_of_le_false(1n+k, a, h))

def cold_of({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> Cold(power(late, t), lag, top):
{split()}  vh

# It stands still in this tick.
def mix_idle({CD}, +f: Nat, {SD}, inv: {INV0}, +o2: {{u0 == 1n : Nat}}, +rd: {{{RD} == False{{}} : Bool}}, +lw: T.Le(lag, top)) -> {RES(vv0)}:
{split()}  (St{{{S_(done='0n <> done', u0='0n')}}}, (Se.mix_rest({arg(ENV)}, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, rd),
    {pack(vo=f"Or.ord_go(0n, f, done, todo, {ordargs()}, {ordargs(u0='0n')}, {AW()}, {NAPS()}, Or.slept(nap(O)), vo, o2, {{==}}, {{==}}, {{==}}, {{==}}, {{==}})",
          vu='out_done(O, rsO, r, u3, (%o2 : Out(O, rsO, r, _, u3); vu), r, A.le_succ(r))', vw='flat(u0, N, lag, top, lw)', vd='did_none(wk, p, p0, tm, (%o2 : Did(_, wk, p, p0, tm); vd))')}))

def did_of({CTX}, +f: Nat, {SD}, inv: {inv('f')}) -> Did(u0, wk, p, p0, tm):
{split()}  vd

# It works and the craft goes on.
@def P2 = M.lower(Be.after(tm, p), Be.whole())
def mix_step({CD}, +f: Nat, {SD}, inv: {INV0}, +o2: {{u0 == 1n : Nat}}, +rd: {{{RD} == True{{}} : Bool}}, +ep: {{power(late, t) == True{{}} : Bool}}, +el: {{U32.is_lt(Be.after(tm, p), Be.full(tm)) == True{{}} : Bool}}, bt: M.Both(Be.Real(tm, r), Be.Left(tm, A.pred(r), @P2)), +tt: T.Le(lag, Nat.add(top, N)), +dd: Did(1n, wk, p, p0, tm)) -> {RES(vv0)}:
{split()}  (br, bl) = bt
  (St{{{S_(done='0n <> done', u0='0n', p='@P2', r='A.pred(r)', lag='Nat.sub(lag, D)', wk='1n')}}}, (Se.mix_on({arg(ENV)}, a, s, c, p, tn, S, O, L, C, x, y, z, done, todo, sold, rd, el),
    {pack(vo=f"Or.ord_go(0n, f, done, todo, {ordargs()}, {ordargs(u0='0n')}, {AW()}, {NAPS()}, Or.slept(nap(O)), vo, o2, {{==}}, {{==}}, {{==}}, {{==}}, {{==}})",
          vl='works_b(L, rsI, N, q, C1, E0, Nat.mul(A.pred(r), D), lag, a, u5, D, Nat.mul(r, D), a, vl, step_on(r, a, q, D))',
          vs='works_b(S, rsS, N, q, C1, E1, Nat.mul(A.pred(r), D), lag, s, u1, D, Nat.mul(r, D), s, vs, step_on(r, s, q, D))',
          vc='works_b(C, rsI, N, qc, C2, E2, Nat.mul(A.pred(r), D), lag, c, u6, D, Nat.mul(r, D), c, vc, step_on(r, c, qc, D))',
          vk='bl', vu='out_done(O, rsO, r, u3, (%o2 : Out(O, rsO, r, _, u3); vu), A.pred(r), pred_up(r))',
          vw='flat(u0, N, Nat.sub(lag, D), top, less_top(lag, D, N, top, tt, fD))', vh='(%Equal.sym(Bool, power(late, t), True{}, ep) : Cold(_, Nat.sub(lag, D), top); Unit{})',
          ve='sell_step(tm, lagS, r, D, lag, held(O), V, br, ve)', vn='did_more(wk, p, p0, tm, dd, lag0, lag, D, vn)',
          vd='(%wind_yes(tm, Be.after(tm, p), el) : Did(0n, 1n, _, p0, tm); did_step(wk, p, p0, tm, dd))')}))

'''
helpers = f'''def pred_up(r: Nat) -> T.Le(r, 1n+A.pred(r)):
  match r:
    case 0n:
      {{==}}
    case 1n++k:
      A.le_refl(k)

def less_top(+lag: Nat, +D: Nat, +N: Nat, +top: Nat, +h: T.Le(lag, Nat.add(top, N)), +g: T.Le(N, D)) -> T.Le(Nat.sub(lag, D), top):
  Su.down(lag, D, top, @lin{{{{ lag <= D + top ||| lag <= top + N :: h ||| N <= D :: g }}}})

def fewer_step(+rs: {PG}, +b: Li.Pos, +low: U32, +r: Nat, +u3: Nat, +z: Nat, +h: T.Le(r, 1n+z), o: Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 1n), Nat.add(r, u3)))>) -> Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 0n), Nat.add(z, u3)))>:
  (+v, kg) = o
  (k, +g) = kg
  (v, (k, @lin{{{{ v + 0 <= z + u3 ||| v + 1 <= r + u3 :: g ||| r <= 1 + z :: h }}}}))

def fewer_pair(b: Li.Pos, +low: U32, +n: Nat, +rs: {PG}, +r: Nat, +u3: Nat, o: M.Both({{n == 0n : Nat}}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 0n), Nat.add(r, u3)))>), +so: M.Yes(Li.some(b))) -> Out(On.Bt{{b, low, n}}, rs, r, 0n, u3):
  match b:
    case Li.P0{{}}:
      Empty.absurd(Out(On.Bt{{Li.P0{{}}, low, n}}, rs, r, 0n, u3), M.clash(so))
{CASES.replace('BODY', 'o')}
def fewer_at(+b: Li.Pos, +low: U32, +n: Nat, +rs: {PG}, +r: Nat, +u3: Nat, +z: Nat, +h: T.Le(r, 1n+z), +so: M.Yes(Li.some(b)), o: M.Both({{n == 0n : Nat}}, Sigma<&2, &2, Nat, v => M.Both(Ta.K(rs, b, low, v), T.Le(Nat.add(v, 1n), Nat.add(r, u3)))>)) -> Out(On.Bt{{b, low, n}}, rs, z, 0n, u3):
  (e, sg) = o
  fewer_pair(b, low, n, rs, z, u3, (e, fewer_step(rs, b, low, r, u3, z, h, sg)), so)

'''
out = out.replace('def out_done(', helpers + 'def out_done(', 1)
import re as _re
out = _re.sub(r'out_fewer\((Li\.P\d\{[^}]*\}), low, n, rs, r, u3, z, h, o\)', r'fewer_at(\1, low, n, rs, r, u3, z, h, {==}, o)', out)
exec(open(f'{HERE}/gen_loop6.py').read()) if os.path.exists(f'{HERE}/gen_loop6.py') else None
