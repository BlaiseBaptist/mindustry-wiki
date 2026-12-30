from zed import *
from g import LN
out='''
# ---- What a smelter's update does to the facts ----

def Honest(t: M.Timing, +x: Nat, +y: Nat) -> Data:
  match t:
    case M.Float{}:
      Unit
    case M.Nominal{}:
      T.Le(x, y)

def forty(+m: Nat, +h: T.Le(m, 0n)) -> T.Le(Nat.mul(40n, m), 0n):
  A.mul_le_mul_l(40n, m, 0n, h)

def few(m: Nat, +h: T.Le(Nat.mul(40n, m), 144n)) -> T.Le(m, 3n):
  match m:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n++r:
      Empty.absurd(T.Le(4n+r, 3n), A.false_true(A.le_trans(160n, Nat.mul(40n, 4n+r), 144n, A.mul_le_mul_l(40n, 4n, 4n+r, A.zero_le(r)), h)))

def heavy_c(+x: Nat, +l: Nat, +h: T.Le(x, 13n), +k: T.Le(l, 78n)) -> T.Le(Nat.add(Nat.mul(40n, x), l), 598n):
  A.add_le_add(Nat.mul(40n, x), 520n, l, 78n, A.mul_le_mul_l(40n, x, 13n, h), k)

def heavy_s(+x: Nat, +l: Nat, +h: T.Le(x, 14n), +k: T.Le(l, 78n)) -> T.Le(Nat.add(Nat.mul(20n, x), l), 358n):
  A.add_le_add(Nat.mul(20n, x), 280n, l, 78n, A.mul_le_mul_l(20n, x, 14n, h), k)

def cold(warm: Bool, +m: Nat, +cx: Nat, +e: {Bool.and(warm, Nat.is_lt(m, 10n)) == False{} : Bool}, +le: T.Le(m, 3n), w: St.OneOf({warm == True{} : Bool}, T.Le(cx, 598n))) -> T.Le(cx, 598n):
  match warm w:
    case False{} Inl{x}:
      Empty.absurd(T.Le(cx, 598n), A.false_true(x))
    case False{} Inr{x}:
      x
    case True{} Inr{x}:
      x
    case True{} Inl{x}:
      Empty.absurd(T.Le(cx, 598n), A.false_true(A.le_trans(10n, m, 3n, A.le_of_lt_false(m, 10n, e), le)))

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

def draw_on(+e: Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +y2: Nat, +d: Nat, +s: Strip, +ah: Nat, +ah2: Nat, +le: T.Le(y, y2), +at: T.Le(ah, ah2), x: Drawing(e, p, full, a, h, y, d, s, ah)) -> Drawing(e, p, full, a, h, y2, d, s, ah2):
  match x:
    case Inl{z}:
      (g, low) = z
      Inl{(St.line_grows(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, d, Dr.rear(s_due(s)), y2, le, g), low)}
    case Inr{z}:
      (g, some) = z
      Inr{(St.line_grows(e_m(e), e_owed(e), Nat.mul(e_m(e), p), p, full, a, h, y, 1n+d, Dr.rear(s_due(s)), y2, le, g), A.le_trans(1n, ah, ah2, some, at))}

def kept_on(t: M.Timing, +h0: Nat, +did: Nat, +left: Nat, +si: Nat, +did2: Nat, +left2: Nat, +si2: Nat, +fin: Nat, +a: Honest(t, Nat.add(did2, left2), Nat.add(Nat.add(did, left), Nat.mul(40n, fin))), +b: T.Le(Nat.add(si, fin), si2),
  +x: Kept(t, h0, did, left, si)) -> Kept(t, h0, did2, left2, si2):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      +m = {A.mul_le_mul_l(40n, Nat.add(si, fin), si2, b) : T.Le(Nat.mul(40n, Nat.add(si, fin)), Nat.mul(40n, si2))}
      '''+L('h0+(did2+left2) <= 40*(si2)+78',[('h0+(did+left) <= 40*(si)+78','x'),('did2+left2 <= (did+left)+40*(fin)','a'),('40*(si+fin) <= 40*(si2)','m')],{})+'''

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

MADE=lambda a,b: f'Nat.add(Nat.mul(40n, {a}), Nat.mul(80n, {b}))'
WT=lambda m,r: f'St.OneOf({{{m} == 0n : Nat}}, T.Le(9n, Nat.add({r}, Nat.add(ov, lg))))'
out+="""# ---- The outlet's belt after a smelter ----

def soft(fire: Bool, seen: Bool, +made: Nat, +v: Bool, +lag: Nat, +room: Nat, x: Wait(fire, seen, made, v, lag, room)) -> St.OneOf({made == 0n : Nat}, T.Le(9n, Nat.add(room, Nat.add(M.ones(v), lag)))):
  match fire seen x:
    case True{} True{} Inl{y}:
      Inl{y}
    case True{} True{} Inr{y}:
      Inr{"""+L('9 <= r+(v+l)',[('9 <= r+v','y')],dict(r='room',v='M.ones(v)',l='lag'))+"""}
    case True{} False{} y:
      y
    case False{} True{} y:
      y
    case False{} False{} y:
      y

def more_two(+a: Nat, +b: Nat, +x: Nat, +y: T.Le(9n, Nat.add(a, x)), +le: T.Le(a, b)) -> T.Le(9n, Nat.add(b, x)):
  A.le_trans(9n, Nat.add(a, x), Nat.add(b, x), y, A.add_le_add_r(a, b, x, le))

def one_wait(+made: Nat, +a: Nat, +b: Nat, +x: Nat, +le: T.Le(a, b), y: St.OneOf({made == 0n : Nat}, T.Le(9n, Nat.add(a, x)))) -> St.OneOf({made == 0n : Nat}, T.Le(9n, Nat.add(b, x))):
  match y:
    case Inl{z}:
      Inl{z}
    case Inr{+z}:
      Inr{more_two(a, b, x, z, le)}

def wait_on(fire: Bool, seen: Bool, +made: Nat, +v: Bool, +lag: Nat, +a: Nat, +b: Nat, +le: T.Le(a, b), x: Wait(fire, seen, made, v, lag, a)) -> Wait(fire, seen, made, v, lag, b):
  match fire seen:
    case True{} True{}:
      one_wait(made, a, b, M.ones(v), le, x)
    case True{} False{}:
      one_wait(made, a, b, Nat.add(M.ones(v), lag), le, x)
    case False{} True{}:
      one_wait(made, a, b, Nat.add(M.ones(v), lag), le, x)
    case False{} False{}:
      one_wait(made, a, b, Nat.add(M.ones(v), lag), le, x)

def far_wait(fire: Bool, +made: Nat, +v: Bool, +lag: Nat, +b: Nat, +far: T.Le(9n, b)) -> Wait(fire, True{}, made, v, lag, b):
  match fire:
    case True{}:
      Inr{A.le_trans(9n, b, Nat.add(b, M.ones(v)), far, A.le_add_r(b, M.ones(v)))}
    case False{}:
      Inr{A.le_trans(9n, b, Nat.add(b, Nat.add(M.ones(v), lag)), far, A.le_add_r(b, Nat.add(M.ones(v), lag)))}

def none_wait(fire: Bool, +made: Nat, +v: Bool, +lag: Nat, +b: Nat, +no: {made == 0n : Nat}) -> Wait(fire, True{}, made, v, lag, b):
  match fire:
    case True{}:
      Inl{no}
    case False{}:
      Inl{no}

def less_none(m: Nat, +k: Nat, +le: T.Le(m, k), +no: {k == 0n : Nat}) -> {m == 0n : Nat}:
  match m:
    case 0n:
      {==}
    case 1n+r:
      Empty.absurd({1n+r == 0n : Nat}, A.false_true((%no : T.Le(1n+r, _)
        le)))

def old_wait(+made: Nat, +m: Nat, +x: Nat, +a: Nat, +b: Nat, +up: T.Le(a, b), +le: T.Le(m, made), y: St.OneOf({made == 0n : Nat}, T.Le(9n, Nat.add(a, x)))) -> St.OneOf({m == 0n : Nat}, T.Le(9n, Nat.add(b, x))):
  match y:
    case Inl{z}:
      Inl{less_none(m, made, le, z)}
    case Inr{+z}:
      Inr{more_two(a, b, x, z, up)}

# Why silicon waits after a visit: it did before, or the belt has a while to go.
def Why(+fire: Bool, +made: Nat, +m: Nat, +far: Nat) -> Data:
  St.OneOf(M.Both({fire == False{} : Bool}, T.Le(m, made)), St.OneOf({m == 0n : Nat}, T.Le(9n, far)))

def wait_new(fire: Bool, +made: Nat, +m: Nat, +v: Bool, +lag: Nat, +a: Nat, +b: Nat, +up: T.Le(a, b), +was: St.OneOf({made == 0n : Nat}, T.Le(9n, Nat.add(a, Nat.add(M.ones(v), lag)))), x: Why(fire, made, m, b)) -> Wait(fire, True{}, m, v, lag, b):
  match fire x:
    case False{} Inl{y}:
      (e, le) = y
      old_wait(made, m, Nat.add(M.ones(v), lag), a, b, up, le, was)
    case True{} Inl{y}:
      (e, le) = y
      Empty.absurd(Wait(True{}, True{}, m, v, lag, b), A.true_false(e))
    case True{} Inr{Inl{y}}:
      none_wait(True{}, m, v, lag, b, y)
    case False{} Inr{Inl{y}}:
      none_wait(False{}, m, v, lag, b, y)
    case True{} Inr{Inr{y}}:
      far_wait(True{}, m, v, lag, b, y)
    case False{} Inr{Inr{y}}:
      far_wait(False{}, m, v, lag, b, y)

def once_on(+v: Bool, b: Bool, +ah: Nat, +ah2: Nat, +room: Nat, +at: {ah2 == Nat.add(ah, M.ones(b)) : Nat}, +no: {b == False{} : Bool}, x: St.OneOf({v == False{} : Bool}, St.OneOf({ah == 0n : Nat}, T.Le(10n, room)))) -> St.OneOf({v == False{} : Bool}, St.OneOf({ah2 == 0n : Nat}, T.Le(10n, room))):
  match b x:
    case False{} Inl{y}:
      Inl{y}
    case False{} Inr{Inl{y}}:
      Inr{Inl{Equal.trans(Nat, ah2, Nat.add(ah, 0n), 0n, at, Equal.trans(Nat, Nat.add(ah, 0n), ah, 0n, A.add_zero(ah), y))}}
    case False{} Inr{Inr{y}}:
      Inr{Inr{y}}
    case True{} y:
      Empty.absurd(St.OneOf({v == False{} : Bool}, St.OneOf({ah2 == 0n : Nat}, T.Le(10n, room))), A.true_false(no))

"""
for ln,D in LN.items():
    N=ln.capitalize(); c,j,base,j2=D['c'],D['j'],D['base'],D['j2']; w8=40 if ln=='a' else 80
    PG=f'+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool'
    GR=f'{N}Grew(o, v, n, s0, s, woke)'
    ES='M.fst({s == s0 : Strip}, {woke == False{} : Bool}, gr)'; EW='M.snd({s == s0 : Strip}, {woke == False{} : Bool}, gr)'
    AR='o, v, 1n+m, s0, s, woke, gr'; low=N.lower()+'new'
    out+=f"""def {ln}_lane_on({PG}, +la: Lane(o, v, {c}n, {j}n, M.Silicon{{}}, s0), +gr: {GR}) -> Lane(o, v, {c}n, {j}n, M.Silicon{{}}, s):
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

def {ln}_more({PG}, +gr: {GR}) -> T.Le(s_room(s0), s_room(s)):
  match n:
    case 0n:
      %Equal.sym(Strip, s, s0, {ES}) : T.Le(s_room(s0), s_room(_))
      A.le_refl(s_room(s0))
    case 1n++m:
      {low}_more({AR})

def {ln}_gives({PG}, +gr: {GR}, +some: T.Le(1n, n)) -> T.Le(9n, s_room(s)):
  match n:
    case 0n:
      Empty.absurd(T.Le(9n, s_room(s)), A.false_true(some))
    case 1n++m:
      A.le_trans(9n, 10n, s_room(s), {{==}}, {low}_far({AR}))

"""
    ma,mb,mo=('m','mb','mb') if ln=='a' else ('ma','m','ma')
    HELD2=f'40*({ma})+80*({mb})'; H2=MADE(ma,mb)
    old=('3*(r)+((40*(ma)+80*(mb))+3*(ov)) <= sp+24','pot')
    fl=(f'{w8}*(m+(1+w)) <= {w8}*(m{ln}+fin)','flow'); gw=(f'sp+{w8}*(fin) <= sp2','grow')
    GOAL=f'3*(r2)+(({HELD2})+3*(ov)) <= sp2+24'
    P1=f'+w: Nat, +r2: Nat, +r: Nat, +ov: Nat, +lg: Nat, +ma: Nat, +mb: Nat, +m: Nat, +sp: Nat, +sp2: Nat, +fin: Nat, +flow: T.Le(Nat.mul({w8}n, Nat.add(m, 1n+w)), Nat.mul({w8}n, Nat.add(m{ln}, fin))), +grow: T.Le(Nat.add(sp, Nat.mul({w8}n, fin)), sp2),\n  +pot: T.Le(Nat.add(Nat.mul(3n, r), Nat.add({MADE("ma","mb")}, Nat.mul(3n, ov))), Nat.add(sp, 24n)), +o1: T.Le(ov, 1n), +l5: T.Le(lg, 5n)'
    PA1='w, r2, r, ov, lg, ma, mb, m, sp, sp2, fin, flow, grow, pot, o1, l5'
    RG=f'T.Le(Nat.add(Nat.mul(3n, r2), Nat.add({H2}, Nat.mul(3n, ov))), Nat.add(sp2, 24n))'
    FR=(f'r2 <= {base}+12*(1+w)','g')
    out+=f"""def {ln}_pot_late({P1}, +g: T.Le(r2, Nat.add({base}n, Nat.mul(12n, 1n+w))), +wt: T.Le(9n, Nat.add(r, Nat.add(ov, lg)))) -> {RG}:
  {L(GOAL,[FR,fl,gw,old,('9 <= r+(ov+lg)','wt'),('ov <= 1','o1'),('lg <= 5','l5')],{})}

def {ln}_pot_new({P1}, +g: T.Le(r2, Nat.add({base}n, Nat.mul(12n, 1n+w))), +na: T.Le(Nat.mul(40n, ma), 0n), +nb: T.Le(Nat.mul(80n, mb), 0n)) -> {RG}:
  {L(GOAL,[FR,fl,gw,(f'40*(ma) <= 0','na'),(f'80*(mb) <= 0','nb'),('ov <= 1','o1')],{})}

def {ln}_pot({P1}, wa: {WT('ma','r')}, wb: {WT('mb','r')}, rear: St.OneOf(T.Le(r2, Nat.add({base}n, Nat.mul(12n, 1n+w))), T.Le(r2, Nat.add(r, Nat.mul(12n, 1n+w))))) -> {RG}:
  match wa wb rear:
    case Inl{{+x}} Inl{{+y}} Inl{{+g}}:
      {ln}_pot_new({PA1}, g, A.mul_le_mul_l(40n, ma, 0n, A.le_of_eq(ma, 0n, x)), A.mul_le_mul_l(80n, mb, 0n, A.le_of_eq(mb, 0n, y)))
    case Inr{{+x}} y Inl{{+g}}:
      {ln}_pot_late({PA1}, g, x)
    case Inl{{+x}} Inr{{+y}} Inl{{+g}}:
      {ln}_pot_late({PA1}, g, y)
    case x y Inr{{+g}}:
      {L(GOAL,[('r2 <= r+12*(1+w)','g'),fl,gw,old],{})}

"""
    H1=MADE('ma','mb')
    OUT=lambda s,h,sp,ah: f'Outlet({s}, v, {h}, {sp}, {ah}, pa)'
    oo=lambda f: f'outlet_{f}(s0, v, {H1}, sp, ah, pa, old)'
    AR2='o, u, 1n+w, s0, s, woke, gr'
    out+=f"""def {ln}_outlet(+o: U32, +u: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +v: Bool, +lg: Nat, +ma: Nat, +mb: Nat, +sp: Nat, +ah: Nat, +pa: Nat, +m: Nat, +sp2: Nat, +ah2: Nat, +fin: Nat, +gr: {N}Grew(o, u, n, s0, s, woke), +l5: T.Le(lg, 5n),
  +flow: T.Le(Nat.mul({w8}n, Nat.add(m, n)), Nat.mul({w8}n, Nat.add(m{ln}, fin))), +grow: T.Le(Nat.add(sp, Nat.mul({w8}n, fin)), sp2), +at: {{ah2 == Nat.add(ah, M.ones(woke)) : Nat}}, +wa: {WT('ma','s_room(s0)').replace('ov,','M.ones(v),')}, +wb: {WT('mb','s_room(s0)').replace('ov,','M.ones(v),')}, +old: {OUT('s0',H1,'sp','ah')}) -> {OUT('s',H2,'sp2','ah2')}:
  match n:
    case 0n:
      %Equal.sym(Strip, s, s0, {ES}) : {OUT('_',H2,'sp2','ah2')}
      ({oo('fit')}, ({oo('low')}, ({L(f'3*(r)+(({HELD2})+3*(ov)) <= sp2+24',[(f'{w8}*(m+0) <= {w8}*(m{ln}+fin)','flow'),gw,(old[0],oo('pot'))],dict(r='s_room(s0)',ov='M.ones(v)'))}, ({oo('past')}, once_on(v, woke, ah, ah2, s_room(s0), at, {EW}, {oo('once')})))))
    case 1n++w:
      ({low}_fit({AR2}), (Inl{{((%Equal.sym(Nat, Dr.many(s_due(s)), Nat.add(Dr.many(s_due(s0)), 1n+w), {low}_many({AR2})) : T.Le(1n, _)
          A.le_trans(1n, 1n+w, Nat.add(Dr.many(s_due(s0)), 1n+w), A.zero_le(w), A.le_add_l(Dr.many(s_due(s0)), 1n+w))), A.le_trans(9n, 10n, s_room(s), {{==}}, {low}_far({AR2})))}}, ({ln}_pot(w, s_room(s), s_room(s0), M.ones(v), lg, ma, mb, m, sp, sp2, fin, flow, grow, {oo('pot')}, T.bit_le(v), l5, wa, wb, {low}_rear({AR2})),
        ({oo('past')}, Inr{{Inr{{{low}_far({AR2})}}}}))))

"""
if __name__=='__main__': open('p.bend','w').write(out)
