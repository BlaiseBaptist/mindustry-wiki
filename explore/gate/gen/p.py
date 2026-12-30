from zed import *
LN={'out':dict(v='e_v',c=5,j=12,base=8,i=6,k=2,u=36,vv='z_v6',ll='z_l6',vn='v6',lnn='l6'),'side':dict(v='e_u',c=12,j=28,base=17,i=10,k=1,u=34,vv='z_v10',ll='z_l10',vn='v10',lnn='l10')}
out='''
# ---- What a smelter's update does to the facts ----

def Honest(t: M.Timing, +x: Nat, +y: Nat) -> Data:
  match t:
    case M.Float{}:
      Unit
    case M.Nominal{}:
      T.Le(x, y)

# Belt 6 or 10 was visited or got an item: n came.
def gets(n: Nat, v: Bool) -> Bool:
  match n:
    case 0n:
      v
    case 1n+k:
      True{}

def lays(n: Nat, l: Nat) -> Nat:
  match n:
    case 0n:
      l
    case 1n+k:
      0n

def few(+u: Nat, m: Nat, +le: T.Le(30n, u), +h: T.Le(Nat.mul(u, m), 88n)) -> T.Le(m, 2n):
  match m:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n++r:
      Empty.absurd(T.Le(3n+r, 2n), A.false_true(A.le_trans(90n, Nat.mul(u, 3n), 88n, A.mul_le_mul_r(30n, u, 3n, le), A.le_trans(Nat.mul(u, 3n), Nat.mul(u, 3n+r), 88n, A.mul_le_mul_l(u, 3n, 3n+r, A.zero_le(r)), h))))

def heavy_c(+x: Nat, +l: Nat, +h: T.Le(x, 23n), +k: T.Le(l, 117n)) -> T.Le(Nat.add(Nat.mul(40n, x), l), 1037n):
  A.add_le_add(Nat.mul(40n, x), 920n, l, 117n, A.mul_le_mul_l(40n, x, 23n, h), k)

def heavy_s(+x: Nat, +l: Nat, +h: T.Le(x, 24n), +k: T.Le(l, 117n)) -> T.Le(Nat.add(Nat.mul(20n, x), l), 597n):
  A.add_le_add(Nat.mul(20n, x), 480n, l, 117n, A.mul_le_mul_l(20n, x, 24n, h), k)

def cold(warm: Bool, +m: Nat, +cx: Nat, +e: {Bool.and(warm, Nat.is_lt(m, 10n)) == False{} : Bool}, +le: T.Le(m, 2n), w: St.OneOf({warm == True{} : Bool}, T.Le(cx, 1037n))) -> T.Le(cx, 1037n):
  match warm w:
    case False{} Inl{x}:
      Empty.absurd(T.Le(cx, 1037n), A.false_true(x))
    case False{} Inr{x}:
      x
    case True{} Inr{x}:
      x
    case True{} Inl{x}:
      Empty.absurd(T.Le(cx, 1037n), A.false_true(A.le_trans(10n, m, 2n, A.le_of_lt_false(m, 10n, e), le)))

def unseen(b: Bool, +x: Nat, +h: {Nat.add(1n+x, M.ones(b)) == 1n : Nat}) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 1n), 1n+Nat.add(x, 1n), 1n, (%A.add_comm(x, 1n) : {1n+_ == 1n : Nat}
        nope(x, 1n+Nat.add(x, 1n), h)))))

def shift_start(+t: M.Timing, seen: Bool, +did: Nat, +p0: U32, +p: U32, +no: {seen == False{} : Bool}, x: Shift(t, seen, did, p0, p)) -> M.Both({did == 0n : Nat}, {p == p0 : U32}):
  match seen:
    case False{}:
      x
    case True{}:
      Empty.absurd(M.Both({did == 0n : Nat}, {p == p0 : U32}), A.true_false(no))

def shift_go(+t: M.Timing, +did: Nat, +p0: U32, +p: U32, +q: U32, +e: {p == p0 : U32}, x: St.OneOf(M.Both({did == 1n : Nat}, {q == T.pace(t, p) : U32}), M.Both({did == 0n : Nat}, {q == p : U32}))) -> Shift(t, True{}, did, p0, q):
  %e : Shift(t, True{}, did, _, q)
  x

def ones_le(+b: Bool) -> T.Le(M.ones(b), 1n):
  T.bit_le(b)

def bare_row(+o: U32, +v: Nat, +c: Nat, +it: M.Item, d: Dr.Due, load: M.Load, r: Dr.Row(o, v, c, it, d, load), +none: {Dr.many(d) == 0n : Nat}) -> {load == M.Empty{} : M.Load}:
  match d load:
    case Dr.D0{} M.Empty{}:
      {==}
    case Dr.D0{} M.One{+a, +p}:
      Empty.absurd({M.One{a, p} == M.Empty{} : M.Load}, r)
    case Dr.D0{} M.Two{+a, +p, +b, +q}:
      Empty.absurd({M.Two{a, p, b, q} == M.Empty{} : M.Load}, r)
    case Dr.D0{} M.Three{+a, +p, +b, +q, +k, +w}:
      Empty.absurd({M.Three{a, p, b, q, k, w} == M.Empty{} : M.Load}, r)
    case Dr.D1{e} l:
      Empty.absurd({l == M.Empty{} : M.Load}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 0n), 1n, 0n, none)))
    case Dr.D2{e, f} l:
      Empty.absurd({l == M.Empty{} : M.Load}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 0n), 2n, 0n, none)))
    case Dr.D3{e, f, h} l:
      Empty.absurd({l == M.Empty{} : M.Load}, A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 0n), 3n, 0n, none)))

def draw_on(+e: Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +y2: Nat, +s: Strip, +ah: Nat, +ah2: Nat, +le: T.Le(y, y2), +at: T.Le(ah, ah2), x: Drawing(e, p, full, a, h, y, s, ah)) -> Drawing(e, p, full, a, h, y2, s, ah2):
  match x:
    case Inl{z}:
      (g, low) = z
      Inl{(St.line_grows(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, 7n, Dr.rear(s_due(s)), y2, le, g), low)}
    case Inr{z}:
      (g, some) = z
      Inr{(St.line_grows(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, 8n, Dr.rear(s_due(s)), y2, le, g), A.le_trans(1n, ah, ah2, some, at))}

def timer_on(fire: Bool, seen: Bool, +made: Nat, +v: Bool, n: Nat, +r: Nat, +r2: Nat, +same: St.OneOf({r2 == r : Nat}, T.Le(1n, n)), x: Timer(fire, seen, made, v, r)) -> Timer(fire, seen, made, gets(n, v), r2):
  match fire seen n same:
    case True{} True{} 1n++k +y:
      Inr{Inl{{==}}}
    case True{} True{} 0n Inl{y}:
      %Equal.sym(Nat, r2, r, y) : Timer(True{}, True{}, made, v, _)
      x
    case True{} True{} 0n Inr{y}:
      Empty.absurd(Timer(True{}, True{}, made, v, r2), A.false_true(y))
    case True{} False{} +k +y:
      Unit{}
    case False{} True{} +k +y:
      Unit{}
    case False{} False{} +k +y:
      Unit{}

def timer_new(fire: Bool, +made: Nat, +v: Bool, n: Nat, +r: Nat, +r2: Nat, +same: St.OneOf({r2 == r : Nat}, T.Le(1n, n)), x: St.OneOf({fire == False{} : Bool}, St.OneOf({made == 0n : Nat}, St.OneOf(T.Le(1n, n), T.Le(1n, r))))) -> Timer(fire, True{}, made, gets(n, v), r2):
  match fire n same x:
    case False{} +k +y +w:
      Unit{}
    case True{} 1n++k +y +w:
      Inr{Inl{{==}}}
    case True{} 0n +y Inl{w}:
      Empty.absurd(Timer(True{}, True{}, made, v, r2), A.true_false(w))
    case True{} 0n +y Inr{Inl{w}}:
      Inl{w}
    case True{} 0n +y Inr{Inr{Inl{w}}}:
      Empty.absurd(Timer(True{}, True{}, made, v, r2), A.false_true(w))
    case True{} 0n Inl{y} Inr{Inr{Inr{w}}}:
      %Equal.sym(Nat, r2, r, y) : Timer(True{}, True{}, made, v, _)
      Inr{Inr{w}}
    case True{} 0n Inr{y} Inr{Inr{Inr{w}}}:
      Empty.absurd(Timer(True{}, True{}, made, v, r2), A.false_true(y))

def kept_on(t: M.Timing, +h0: Nat, +did: Nat, +left: Nat, +si: Nat, +did2: Nat, +left2: Nat, +si2: Nat, +fin: Nat, +a: Honest(t, Nat.add(did2, left2), Nat.add(Nat.add(did, left), Nat.mul(40n, fin))), +b: T.Le(Nat.add(si, fin), si2),
  +x: Kept(t, h0, did, left, si)) -> Kept(t, h0, did2, left2, si2):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      +m = {A.mul_le_mul_l(40n, Nat.add(si, fin), si2, b) : T.Le(Nat.mul(40n, Nat.add(si, fin)), Nat.mul(40n, si2))}
      '''+L('h0+(did2+left2) <= 40*(si2)+117',[('h0+(did+left) <= 40*(si)+117','x'),('did2+left2 <= (did+left)+40*(fin)','a'),('40*(si+fin) <= 40*(si2)','m')],{})+'''

def honest_le(t: M.Timing, +x: Nat, +y: Nat, +x2: Nat, +y2: Nat, +a: T.Le(Nat.add(x2, y), Nat.add(x, y2)), +h: Honest(t, x, y)) -> Honest(t, x2, y2):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      '''+L('x2 <= y2',[('x2+y <= x+y2','a'),('x <= y','h')],{})+'''

'''
out=out.replace('''A.false_true(Equal.cong(Nat, Bool, w => Nat.is_le(w, 1n), 1n+Nat.add(x, 1n), 1n, (%A.add_comm(x, 1n) : {1n+_ == 1n : Nat}
        nope(x, 1n+Nat.add(x, 1n), h)))))''','''A.false_true(A.le_trans(2n, 2n+x, 1n, A.zero_le(x), (%A.add_comm(x, 1n) : T.Le(1n+_, 1n)
        A.le_of_eq(1n+Nat.add(x, 1n), 1n, h)))))''')
for ln,D in LN.items():
    N=ln.capitalize(); c,j,base,i,k,u=D['c'],D['j'],D['base'],D['i'],D['k'],D['u']
    PG=f'+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool'; PA='+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool'
    GR=f'{N}Grew(o, v, n, s0, s, woke)'
    ES='M.fst({s == s0 : Strip}, {woke == False{} : Bool}, gr)'; EW='M.snd({s == s0 : Strip}, {woke == False{} : Bool}, gr)'
    AR='o, v, 1n+m, s0, s, woke, gr'; low=N.lower()+'new'
    out+=f'''def {ln}_lane_on({PG}, +la: Lane(o, v, {c}n, {j}n, M.Silicon{{}}, s0), +gr: {GR}) -> Lane(o, v, {c}n, {j}n, M.Silicon{{}}, s):
  match n:
    case 0n:
      %Equal.sym(Strip, s, s0, {ES}) : Lane(o, v, {c}n, {j}n, M.Silicon{{}}, _)
      la
    case 1n++m:
      {low}_lane({AR})

def {ln}_many_on({PG}, +gr: {GR}) -> {{Dr.many(s_due(s)) == Nat.add(Dr.many(s_due(s0)), n) : Nat}}:
  match n:
    case 0n:
      %Equal.sym(Strip, s, s0, {ES}) : {{Dr.many(s_due(_)) == Nat.add(Dr.many(s_due(s0)), 0n) : Nat}}
      Equal.sym(Nat, Nat.add(Dr.many(s_due(s0)), 0n), Dr.many(s_due(s0)), A.add_zero(Dr.many(s_due(s0))))
    case 1n++m:
      {low}_many({AR})

def {ln}_nap_on({PG}, +gr: {GR}) -> {{Nat.add(nods(s_nap(s)), M.ones(woke)) == nods(s_nap(s0)) : Nat}}:
  match n:
    case 0n:
      %Equal.sym(Strip, s, s0, {ES}) : {{Nat.add(nods(s_nap(_)), M.ones(woke)) == nods(s_nap(s0)) : Nat}}
      %Equal.sym(Bool, woke, False{{}}, {EW}) : {{Nat.add(nods(s_nap(s0)), M.ones(_)) == nods(s_nap(s0)) : Nat}}
      A.add_zero(nods(s_nap(s0)))
    case 1n++m:
      %Equal.sym(Nat, s_nap(s), 0n, {low}_nap({AR})) : {{Nat.add(nods(_), M.ones(woke)) == nods(s_nap(s0)) : Nat}}
      %Equal.sym(Bool, woke, Nat.is_eq(s_nap(s0), 60n), {low}_woke({AR})) : {{M.ones(_) == nods(s_nap(s0)) : Nat}}
      {{==}}

def {ln}_same({PG}, +gr: {GR}) -> St.OneOf({{Dr.rear(s_due(s)) == Dr.rear(s_due(s0)) : Nat}}, T.Le(1n, n)):
  match n:
    case 0n:
      Inl{{Equal.cong(Strip, Nat, w => Dr.rear(s_due(w)), s, s0, {ES})}}
    case 1n++m:
      Inr{{A.zero_le(m)}}

'''
    OUT=lambda s,v,l,m,sp,ah: f'Outlet(e, {k}n, {s}, {v}, {l}, Nat.mul({u}n, {m}), {sp}, {ah})'
    oo=lambda f: f'outlet_{f}(e, {k}n, s0, v, l, Nat.mul({u}n, m), sp, ah, old)'
    vars_=dict(r2='Dr.rear(s_due(s))',r='Dr.rear(s_due(s0))',ov='M.ones(v)',lg='e_lag(e)')
    def potn(rh):
        return L(f'{k}*(r2)+({u}*(m2)+{k}*(1)) <= sp2+{k}*(0)',[(rh,'g'),(f'{u}*(m2+(1+w)) <= {u}*(m+fin)','flow'),('sp+40*(fin) <= sp2','grow'),(f'{k}*(r)+({u}*(m)+{k}*(ov)) <= sp+{k}*(l)',oo('pot')),('l <= lg',oo('lag')),('lg <= 4','four')],vars_)
    out+=f'''def {ln}_pot(+e: Env, +w: Nat, +s0: Strip, +s: Strip, +v: Bool, +l: Nat, +m: Nat, +sp: Nat, +ah: Nat, +m2: Nat, +sp2: Nat, +fin: Nat, +four: T.Le(e_lag(e), 4n),
  +flow: T.Le(Nat.mul({u}n, Nat.add(m2, 1n+w)), Nat.mul({u}n, Nat.add(m, fin))), +grow: T.Le(Nat.add(sp, Nat.mul(40n, fin)), sp2), +old: {OUT('s0','v','l','m','sp','ah')},
  rear: St.OneOf(T.Le(Dr.rear(s_due(s)), Nat.add({base}n, Nat.mul({c}n, 1n+w))), T.Le(Dr.rear(s_due(s)), Nat.add(Dr.rear(s_due(s0)), Nat.mul({c}n, 1n+w))))) ->
    T.Le(Nat.add(Nat.mul({k}n, Dr.rear(s_due(s))), Nat.add(Nat.mul({u}n, m2), Nat.mul({k}n, 1n))), Nat.add(sp2, Nat.mul({k}n, 0n))):
  match rear:
    case Inl{{+g}}:
      {potn(f'r2 <= {base}+{c}*(1+w)')}
    case Inr{{+g}}:
      {potn(f'r2 <= r+{c}*(1+w)')}

def {ln}_outlet(+e: Env, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +v: Bool, +l: Nat, +m: Nat, +sp: Nat, +ah: Nat, +m2: Nat, +sp2: Nat, +ah2: Nat, +fin: Nat, +gr: {N}Grew(e_o(e), {D['v']}(e), n, s0, s, woke), +four: T.Le(e_lag(e), 4n),
  +flow: T.Le(Nat.mul({u}n, Nat.add(m2, n)), Nat.mul({u}n, Nat.add(m, fin))), +grow: T.Le(Nat.add(sp, Nat.mul(40n, fin)), sp2), +at: T.Le(ah, ah2), +old: {OUT('s0','v','l','m','sp','ah')}) -> {OUT('s','gets(n, v)','lays(n, l)','m2','sp2','ah2')}:
  match n:
    case 0n:
      %Equal.sym(Strip, s, s0, {ES}) : {OUT('_','v','l','m2','sp2','ah2')}
      ({oo('low')}, ({L(f'{k}*(r)+({u}*(m2)+{k}*(ov)) <= sp2+{k}*(l)',[(f'{u}*(m2+0) <= {u}*(m+fin)','flow'),('sp+40*(fin) <= sp2','grow'),(f'{k}*(r)+({u}*(m)+{k}*(ov)) <= sp+{k}*(l)',oo('pot'))],vars_)},
        (phase_on(v, l, Dr.many(s_due(s0)), ah, ah2, at, {oo('phase')}), {oo('lag')})))
    case 1n++w:
      (Inl{{({ln}_come(Dr.many(s_due(s)), Dr.many(s_due(s0)), w, {low}_many({AR.replace('o, v, 1n+m',"e_o(e), "+D['v']+"(e), 1n+w")})), {low}_far({AR.replace('o, v, 1n+m',"e_o(e), "+D['v']+"(e), 1n+w")}))}},
        ({ln}_pot(e, w, s0, s, v, l, m, sp, ah, m2, sp2, fin, four, flow, grow, old, {low}_rear({AR.replace('o, v, 1n+m',"e_o(e), "+D['v']+"(e), 1n+w")})), ({{==}}, A.zero_le(e_lag(e)))))

'''
COME='''def {ln}_come(+x: Nat, +y: Nat, +w: Nat, +e: {{x == Nat.add(y, 1n+w) : Nat}}) -> T.Le(1n, x):
  '''
for ln in LN:
    out=out.replace(f'def {ln}_pot(',COME.format(ln=ln)+L('1 <= x',[('y+(1+w) <= x','A.le_of_eq(Nat.add(y, 1n+w), x, Equal.sym(Nat, x, Nat.add(y, 1n+w), e))')],{})+f'\n\ndef {ln}_pot(',1)
out=out.replace('def out_come(','''def phase_on(v: Bool, +l: Nat, +many: Nat, +ah: Nat, +ah2: Nat, +at: T.Le(ah, ah2), x: Phase(v, l, many, ah)) -> Phase(v, l, many, ah2):
  match v:
    case True{}:
      x
    case False{}:
      phase_late(l, many, ah, ah2, at, x)

def out_come(''',1).replace('def phase_on(','''def phase_late(+l: Nat, +many: Nat, +ah: Nat, +ah2: Nat, +at: T.Le(ah, ah2), x: St.OneOf({many == 0n : Nat}, M.Both({l == 0n : Nat}, T.Le(1n, ah)))) -> St.OneOf({many == 0n : Nat}, M.Both({l == 0n : Nat}, T.Le(1n, ah2))):
  match x:
    case Inl{y}:
      Inl{y}
    case Inr{y}:
      (z, some) = y
      Inr{(z, A.le_trans(1n, ah, ah2, some, at))}

def phase_on(''',1)
open('p.bend','w').write(out)
