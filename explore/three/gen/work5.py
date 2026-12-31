"""Writes model/FiveWork.bend: how much the smelters work in a tick, what the dials show of it and what the silicon holds."""
P='arhle'; UP=dict(zip(P,'ARHLE')); LN=dict(a='j',r='c',h='i',l='i',e='c')
IMP=open('model/FiveBook.bend').read().split('\n# The work')[0].replace('import ./FiveBook.bend as Bk\n','')
o=[]; w=o.append
w(IMP.rstrip().replace('import ./FiveCook.bend','import ./FiveBook.bend as Bk\nimport ./FiveCook.bend')+'''

# How much the smelters work in a tick. Each works once or not at all, and its
# dial shows it. The work goes into the silicon. Written by
# explore/three/gen/work5.py.

def my(+w: F.Who) -> Nat:
  Fm.src_at(Ov.src(w))

def if_same(w: F.Who, v: F.Who, d: Nat) -> Nat:
  match w v:''')
for p in P: w(f'    case F.{UP[p]}{{}} F.{UP[p]}{{}}:\n      d')
w('''    case _ _:
      0n

# What the smelter w works in one visit, and in all of them.
def one(+w: F.Who, ev: Ff.Ev) -> Nat:
  match ev:
    case Ff.Cook{v, o}:
      if_same(w, v, Ov.o_d(o))
    case c:
      0n

def by(+w: F.Who, ms: +List<Ff.Mark>) -> Nat:
  match ms:
    case Nil{}:
      0n
    case Con{Ff.Mark{ev, y}, r}:
      Nat.add(one(w, ev), by(w, r))

def works_of(ms: +List<Ff.Mark>) -> Nat:
  match ms:
    case Nil{}:
      0n
    case Con{Ff.Mark{ev, y}, r}:
      Nat.add(Se.works(ev), works_of(r))

# ---- Each smelter by itself ----

# From p0 to p by d steps of work; c: whether it was visited.
def Shown(+t: M.Timing, +p0: U32, +p: U32, +d: Nat, +c: Nat) -> Data:
  St.OneOf(M.Both({d == 0n : Nat}, {p == p0 : U32}), M.Both({d == 1n : Nat}, M.Both({p == T.pace(t, p0) : U32}, T.Le(1n, c))))

def Moved(+t: M.Timing, +p0: U32, +p: U32, +d: Nat, +c0: Nat, +c: Nat) -> Data:
  M.Both(T.Le(c0, c), St.OneOf(M.Both({d == 0n : Nat}, {p == p0 : U32}), M.Both({d == 1n : Nat}, M.Both({p == T.pace(t, p0) : U32}, M.Both({c0 == 0n : Nat}, T.Le(1n, c))))))

def one_and(+b: Nat, +d: Nat, +x: Nat, +y: Nat, +e: {b == x : Nat}, +f: {d == y : Nat}) -> {Nat.add(b, d) == Nat.add(x, y) : Nat}:
  %e : {Nat.add(b, d) == Nat.add(_, y) : Nat}
  %f : {Nat.add(b, d) == Nat.add(b, _) : Nat}
  {==}

def shown_by(+t: M.Timing, +p0: U32, +p: U32, +q: U32, +d: Nat, +b: Nat, +c0: Nat, +c: Nat, +up: T.Le(c0, c), h: Shown(t, p0, p, d, c0), x: St.OneOf(M.Both({b == 0n : Nat}, {q == p : U32}), M.Both({b == 1n : Nat}, M.Both({q == T.pace(t, p) : U32}, M.Both({c0 == 0n : Nat}, T.Le(1n, c)))))) -> Shown(t, p0, q, Nat.add(b, d), c):
  match h:
    case Inl{y}:
      (d0, pp) = y
      match x:
        case Inl{z}:
          (b0, qp) = z
          Inl{(one_and(b, d, 0n, 0n, b0, d0), Equal.trans(U32, q, p, p0, qp, pp))}
        case Inr{z}:
          (b1, z2) = z
          (qp, z3) = z2
          (c1, see) = z3
          Inr{(one_and(b, d, 1n, 0n, b1, d0), ((%pp : {q == T.pace(t, _) : U32}
            qp), see))}
    case Inr{y}:
      (d1, y2) = y
      (pp, see) = y2
      match x:
        case Inl{z}:
          (b0, qp) = z
          Inr{(one_and(b, d, 0n, 1n, b0, d1), (Equal.trans(U32, q, p, T.pace(t, p0), qp, pp), A.le_trans(1n, c0, c, see, up)))}
        case Inr{z}:
          (b1, z2) = z
          (qp, z3) = z2
          (c1, see2) = z3
          Empty.absurd(Shown(t, p0, q, Nat.add(b, d), c), A.false_true(%c1 : T.Le(1n, _)
            see))

def shown_on(+t: M.Timing, +p0: U32, +p: U32, +q: U32, +d: Nat, +b: Nat, +c0: Nat, +c: Nat, h: Shown(t, p0, p, d, c0), g: Moved(t, p, q, b, c0, c)) -> Shown(t, p0, q, Nat.add(b, d), c):
  (+up, x) = g
  shown_by(t, p0, p, q, d, b, c0, c, up, h, x)

# ---- A visit ----

def seen_more(+i: Nat, +k: Nat, +xs: +List<Nat>) -> T.Le(L.count(xs, k), L.count(Con{i, xs}, k)):
  A.le_add_l(M.ones(Nat.is_eq(i, k)), L.count(xs, k))

def seen_of(b: Bool, +i: Nat, +k: Nat, +xs: +List<Nat>) -> T.Le(L.count(xs, k), L.count(Sh.done_of(b, i, xs), k)):
  match b:
    case True{}:
      A.le_refl(L.count(xs, k))
    case False{}:
      seen_more(i, k, xs)

def seen_up(+e: Ff.Env, ev: Ff.Ev, +y: F.Z, +k: Nat) -> T.Le(L.count(F.z_done(y), k), L.count(F.z_done(Ff.after(e, ev, y)), k)):
  match ev:
    case Ff.Cook{+w, +o}:
      seen_put(w, Fm.src_at(Ov.src(w)), k, y, Ov.pot_of(F.p_from(F.pot(w, y)), o), o)
    case Ff.Coal{+s, +g}:
      seen_of(Co.off(s), 13n, k, F.z_done(y))
    case Ff.Roll{+w, +s, +sd}:
      seen_of(Sh.off(s), Sh.at(w), k, F.z_done(y))
    case Ff.End{}:
      seen_more(12n, k, F.z_done(y))
    case Ff.Link{}:
      seen_more(14n, k, F.z_done(y))
    case Ff.Six{+m, +u}:
      seen_more(2n, k, F.z_done(y))
    case Ff.Eight{+m, +u}:
      seen_more(8n, k, F.z_done(y))
    case Ff.Bare{+w}:
      seen_of(Qu.rests(w, y), Qu.no(w), k, F.z_done(y))
    case Ff.Outlet{+w}:
      seen_more(Qu.out_no(w), k, F.z_done(y))
'''.replace('seen_put(w, Fm.src_at(Ov.src(w)), k, y, Ov.pot_of(F.p_from(F.pot(w, y)), o), o)','seen_more(my(w), k, F.z_done(y))'))
OV='+a: Nat, +s: Nat, +m: Nat, +qq: U32, +turn: Nat, +left: Nat, +d: Nat, +n: Nat, +strip: F.Strip, +woke: Bool, +g: Fm.Trio'
OUT='Ov.Out{a, s, m, qq, turn, left, d, n, strip, woke, g}'
w('''
def did_which(+t: M.Timing, +ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +q: U32, +d: Nat, +c: Nat, +c1: Nat, +fr: {c == 0n : Nat}, +on: T.Le(1n, c1), h: Ck.Did(t, ready, coal, sand, made, left, p, a, s, sum, l, q, d)) ->
    St.OneOf(M.Both({d == 0n : Nat}, {q == p : U32}), M.Both({d == 1n : Nat}, M.Both({q == T.pace(t, p) : U32}, M.Both({c == 0n : Nat}, T.Le(1n, c1))))):
  match h:
    case Inl{x}:
      (d0, (x1, (x2, (x3, (x4, (qp, x5)))))) = x
      Inl{(d0, qp)}
    case Inr{Inl{x}}:
      (d1, (x1, (x2, (x3, (x4, (qp, x5)))))) = x
      Inr{(d1, (qp, (fr, on)))}
    case Inr{Inr{x}}:
      (d1, (x1, (x2, (x3, (x4, qp))))) = x
      Inr{(d1, (qp, (fr, on)))}

def did_moves(+t: M.Timing, +ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +q: U32, +d: Nat, +c: Nat, +c1: Nat, +fr: {c == 0n : Nat}, +ec: {c1 == 1n+c : Nat}, h: Ck.Did(t, ready, coal, sand, made, left, p, a, s, sum, l, q, d)) -> Moved(t, p, q, d, c, c1):
  +up = {(%Equal.sym(Nat, c1, 1n+c, ec) : T.Le(c, _)
    A.le_succ(c)) : T.Le(c, c1)}
  +on = {(%Equal.sym(Nat, c1, 1n+c, ec) : T.Le(1n, _)
    A.zero_le(c)) : T.Le(1n, c1)}
  (up, did_which(t, ready, coal, sand, made, left, p, a, s, sum, l, q, d, c, c1, fr, on, h))

''')
PT=lambda p:f'F.pot(F.{UP[p]}{{}}, y)'
DID=lambda P_,t='t':f'Ck.Did({t}, ready, F.p_coal({P_}), F.p_sand({P_}), F.p_made({P_}), F.p_left({P_}), F.p_prog({P_}), a, s, Nat.add(m, n), left, qq, d)'
def dargs(P_): return f'ready, F.p_coal({P_}), F.p_sand({P_}), F.p_made({P_}), F.p_left({P_}), F.p_prog({P_}), a, s, Nat.add(m, n), left, qq, d'
GEN='F.pot(v, y)'
goal=lambda W,V:f'Moved(t, Bk.dial({W}, Bk.till(y)), Bk.dial({W}, Bk.till(Ov.after({V}, y, {OUT}))), if_same({W}, {V}, d), L.count(F.z_done(y), my({W})), L.count(F.z_done(Ov.after({V}, y, {OUT})), my({W})))'
w(f'def cook_moves(w: F.Who, v: F.Who, +t: M.Timing, +ready: Bool, +y: F.Z, {OV}, +fr: {{L.count(F.z_done(y), my(v)) == 0n : Nat}}, h: {DID(GEN)}) -> {goal("w","v")}:\n  match w v:')
for p in P:
    for q in P:
        if p==q: w(f'    case F.{UP[p]}{{}} F.{UP[p]}{{}}:\n      did_moves(t, {dargs(PT(p))}, L.count(F.z_done(y), my(F.{UP[p]}{{}})), 1n+L.count(F.z_done(y), my(F.{UP[p]}{{}})), fr, {{==}}, h)')
        else: w(f'    case F.{UP[p]}{{}} F.{UP[q]}{{}}:\n      (A.le_refl(L.count(F.z_done(y), my(F.{UP[p]}{{}}))), Inl{{({{==}}, {{==}})}})')
EG='Moved(Ff.e_t(e), Bk.dial(w, Bk.till(y)), Bk.dial(w, Bk.till(Ff.after(e, {0}, y))), one(w, {0}), L.count(F.z_done(y), my(w)), L.count(F.z_done(Ff.after(e, {0}, y)), my(w)))'
w(f'''
def still_moves(+e: Ff.Env, +ev: Ff.Ev, +w: F.Who, +y: F.Z, +q: {{one(w, ev) == 0n : Nat}}, +n: {{Bk.at_still(ev) == True{{}} : Bool}}, +does: Ff.Does(e, ev, y)) -> {EG.format('ev')}:
  (seen_up(e, ev, y, my(w)), Inl{{(q, Equal.cong(Bk.Till, U32, x => Bk.dial(w, x), Bk.till(Ff.after(e, ev, y)), Bk.till(y), Bk.quiet(e, ev, y, n, does)))}})

def moves(+e: Ff.Env, ev: Ff.Ev, +w: F.Who, +y: F.Z, +fr: {{L.count(F.z_done(y), Ff.at(ev)) == 0n : Nat}}, +does: Ff.Does(e, ev, y)) -> {EG.format('ev')}:
  match ev:
    case Ff.Cook{{+v, Ov.Out{{+a, +s, +m, +qq, +turn, +left, +d, +n, +strip, +woke, +g}}}}:
      cook_moves(w, v, Ff.e_t(e), F.had_of(Ff.e_b(e)), y, a, s, m, qq, turn, left, d, n, strip, woke, g, fr, M.fst({DID(GEN,'Ff.e_t(e)').replace('ready','F.had_of(Ff.e_b(e))')}, {{Dr.many(F.s_due(strip)) == Nat.add(n, Dr.many(F.s_due(Fm.my_lane(Ov.src(v), y)))) : Nat}}, does))''')
for pat in ['Coal{+s, +g}','Roll{+v, +s, +sd}','End{}','Link{}','Six{+m, +u}','Eight{+m, +u}','Bare{+v}','Outlet{+v}']:
    w(f'    case Ff.{pat}:\n      still_moves(e, Ff.{pat.replace("+","")}, w, y, {{==}}, {{==}}, does)')
w('''
def shown(ms: +List<Ff.Mark>, +w: F.Who, +e: Ff.Env, +z0: F.Z, +z: F.Z, runs: Ff.Runs(e, ms, z0, z)) -> Shown(Ff.e_t(e), Bk.dial(w, Bk.till(z0)), Bk.dial(w, Bk.till(z)), by(w, ms), L.count(F.z_done(z), my(w))):
  match ms:
    case Nil{}:
      %Equal.sym(F.Z, z, z0, runs) : Shown(Ff.e_t(e), Bk.dial(w, Bk.till(z0)), Bk.dial(w, Bk.till(_)), 0n, L.count(F.z_done(_), my(w)))
      Inl{({==}, {==})}
    case Con{Ff.Mark{+ev, +y}, +r}:
      (eq, (does, (fr, (fa, more)))) = runs
      %Equal.sym(F.Z, z, Ff.after(e, ev, y), eq) : Shown(Ff.e_t(e), Bk.dial(w, Bk.till(z0)), Bk.dial(w, Bk.till(_)), by(w, Con{Ff.Mark{ev, y}, r}), L.count(F.z_done(_), my(w)))
      shown_on(Ff.e_t(e), Bk.dial(w, Bk.till(z0)), Bk.dial(w, Bk.till(y)), Bk.dial(w, Bk.till(Ff.after(e, ev, y))), by(w, r), one(w, ev), L.count(F.z_done(y), my(w)), L.count(F.z_done(Ff.after(e, ev, y)), my(w)),
        shown(r, w, e, z0, y, more), moves(e, ev, w, y, fr, does))

# ---- The work goes into the silicon ----

def did_paid(+ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +q: U32, +d: Nat, h: Ck.Did(M.Nominal{}, ready, coal, sand, made, left, p, a, s, sum, l, q, d)) -> T.Le(Nat.add(Nat.mul(40n, made), Nat.add(l, d)), Nat.add(Nat.mul(40n, sum), left)):
  match h:
    case Inl{x}:
      (d0, (x1, (x2, (ll, (sm, (qp, x5)))))) = x
      %Equal.sym(Nat, d, 0n, d0) : T.Le(Nat.add(Nat.mul(40n, made), Nat.add(l, _)), Nat.add(Nat.mul(40n, sum), left))
      %Equal.sym(Nat, l, left, ll) : T.Le(Nat.add(Nat.mul(40n, made), Nat.add(_, 0n)), Nat.add(Nat.mul(40n, sum), left))
      %Equal.sym(Nat, sum, made, sm) : T.Le(Nat.add(Nat.mul(40n, made), Nat.add(left, 0n)), Nat.add(Nat.mul(40n, _), left))
      T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Plus{T.V{1n}, T.K{0n}}}, T.Plus{T.Times{40n, T.V{0n}}, T.V{1n}}}, [], [made, left], Unit{}, {==})
    case Inr{Inl{x}}:
      (d1, (x1, (x2, (dn, (sm, qp))))) = x
      %Equal.sym(Nat, d, 1n, d1) : T.Le(Nat.add(Nat.mul(40n, made), Nat.add(l, _)), Nat.add(Nat.mul(40n, sum), left))
      %Equal.sym(Nat, left, 1n+l, dn) : T.Le(Nat.add(Nat.mul(40n, made), Nat.add(l, 1n)), Nat.add(Nat.mul(40n, sum), _))
      %Equal.sym(Nat, sum, made, sm) : T.Le(Nat.add(Nat.mul(40n, made), Nat.add(l, 1n)), Nat.add(Nat.mul(40n, _), 1n+l))
      T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Plus{T.V{1n}, T.K{1n}}}, T.Plus{T.Times{40n, T.V{0n}}, T.Plus{T.K{1n}, T.V{1n}}}}, [], [made, l], Unit{}, {==})
    case Inr{Inr{x}}:
      (d1, (x1, (x2, ((l0, l39), (sm, qp))))) = x
      %Equal.sym(Nat, d, 1n, d1) : T.Le(Nat.add(Nat.mul(40n, made), Nat.add(l, _)), Nat.add(Nat.mul(40n, sum), left))
      %Equal.sym(Nat, left, 0n, l0) : T.Le(Nat.add(Nat.mul(40n, made), Nat.add(l, 1n)), Nat.add(Nat.mul(40n, sum), _))
      %Equal.sym(Nat, l, 39n, l39) : T.Le(Nat.add(Nat.mul(40n, made), Nat.add(_, 1n)), Nat.add(Nat.mul(40n, sum), 0n))
      %Equal.sym(Nat, sum, 1n+made, sm) : T.Le(Nat.add(Nat.mul(40n, made), Nat.add(39n, 1n)), Nat.add(Nat.mul(40n, _), 0n))
      T.lin(T.Claim{T.Plus{T.Times{40n, T.V{0n}}, T.Plus{T.K{39n}, T.K{1n}}}, T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.K{0n}}}, [], [made], Unit{}, {==})

# d steps of work, from the till x to y.
def Paid(+d: Nat, +x: Bk.Till, +y: Bk.Till) -> Data:
  T.Le(Nat.add(d, Nat.add(Nat.mul(40n, Bk.t_s(x)), Bk.t_n(y))), Nat.add(Nat.mul(40n, Bk.t_s(y)), Bk.t_n(x)))

def paid_still(+x: Bk.Till) -> Paid(0n, x, x):
  A.le_refl(Nat.add(Nat.mul(40n, Bk.t_s(x)), Bk.t_n(x)))

def paid_on(+d: Nat, +b: Nat, +x: Bk.Till, +y: Bk.Till, +u: Bk.Till, +h: Paid(d, x, y), +g: Paid(b, y, u)) -> Paid(Nat.add(b, d), x, u):
  +sx = {Nat.mul(40n, Bk.t_s(x)) : Nat}
  +sy = {Nat.mul(40n, Bk.t_s(y)) : Nat}
  +su = {Nat.mul(40n, Bk.t_s(u)) : Nat}
  T.lin(T.Claim{T.Plus{T.Plus{T.V{1n}, T.V{0n}}, T.Plus{T.V{2n}, T.V{7n}}}, T.Plus{T.V{4n}, T.V{5n}}},
    [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{6n}}}, T.Plus{T.V{3n}, T.V{5n}}}, T.Claim{T.Plus{T.V{1n}, T.Plus{T.V{3n}, T.V{7n}}}, T.Plus{T.V{4n}, T.V{6n}}}],
    [d, b, sx, sy, su, Bk.t_n(x), Bk.t_n(y), Bk.t_n(u)], (h, (g, Unit{})), {==})
''')
V=['x','a','r','h','l','e','c','j','i']
PRJ=dict(x='F.z_sold(y)',c='Bk.many(F.z_c(y))',j='Bk.many(F.z_j(y))',i='Bk.many(F.z_i(y))',**{p:f'F.p_made(F.z_{p}(y))' for p in P})
for p in P:
    vs=V+['m','n','left','d']+['o'+q for q in P]   # o?: lefts
    ix={v:i for i,v in enumerate(vs)}; v_=lambda n:f'T.V{{{ix[n]}n}}'
    pl=lambda a,b:f'T.Plus{{{a}, {b}}}'
    def G(d={}):
        t=lambda n:d.get(n) or v_(n)
        return pl(t('x'),pl(pl(t('a'),pl(t('r'),pl(t('h'),pl(t('l'),t('e'))))),pl(t('c'),pl(t('j'),t('i')))))
    def Lf(d={}):
        t=lambda n:d.get(n) or v_('o'+n)
        return pl(t('a'),pl(t('r'),pl(t('h'),pl(t('l'),t('e')))))
    k=LN[p]
    def g(d={}): return 'Bk.goods('+', '.join(d.get(v,v) for v in V)+')'
    def lf(d={}): return 'Bk.lefts('+', '.join(d.get(q,'o'+q) for q in P)+')'
    args=', '.join(f'+{v}: Nat' for v in vs)
    w(f'''def pay_{p}({args}, +q: T.Le(Nat.add(Nat.mul(40n, {p}), Nat.add(left, d)), Nat.add(Nat.mul(40n, Nat.add(m, n)), o{p}))) -> T.Le(Nat.add(d, Nat.add(Nat.mul(40n, {g()}), {lf({p:'left'})})), Nat.add(Nat.mul(40n, {g({p:'m',k:f'Nat.add(n, {k})'})}), {lf()})):
  T.lin(T.Claim{{{pl(v_('d'),pl('T.Times{40n, '+G()+'}',Lf({p:v_('left')})))}, {pl('T.Times{40n, '+G({p:v_('m'),k:pl(v_('n'),v_(k))})+'}',Lf())}}},
    [T.Claim{{{pl('T.Times{40n, '+v_(p)+'}',pl(v_('left'),v_('d')))}, {pl('T.Times{40n, '+pl(v_('m'),v_('n'))+'}',v_('o'+p))}}}], [{', '.join(vs)}], (q, Unit{{}}), {{==}})
''')
ALLP=', '.join(PRJ[v] for v in V)+', m, n, left, d, '+', '.join(f'F.p_left(F.z_{p}(y))' for p in P)
MANY=lambda v:f'{{Dr.many(F.s_due(strip)) == Nat.add(n, Dr.many(F.s_due(Fm.my_lane(Ov.src({v}), y)))) : Nat}}'
w(f'def cook_paid(v: F.Who, +ready: Bool, +y: F.Z, {OV}, +h: {DID(GEN,"M.Nominal{}")}, +mo: {MANY("v")}) -> Paid(d, Bk.till(y), Bk.till(Ov.after(v, y, {OUT}))):\n  match v:')
for p in P:
    k=LN[p]
    gs='Bk.goods('+', '.join({p:'m',k:'_'}.get(v,PRJ[v]) for v in V)+')'
    lf='Bk.lefts('+', '.join('left' if q==p else f'F.p_left(F.z_{q}(y))' for q in P)+')'
    w(f'''    case F.{UP[p]}{{}}:
      %Equal.sym(Nat, Bk.many(strip), Nat.add(n, {PRJ[k]}), mo) : T.Le(Nat.add(d, Nat.add(Nat.mul(40n, Bk.t_s(Bk.till(y))), {lf})), Nat.add(Nat.mul(40n, {gs}), Bk.t_n(Bk.till(y))))
      pay_{p}({ALLP}, did_paid({dargs(PT(p))}, h))''')
w(f'''
def still_paid(+e: Ff.Env, +ev: Ff.Ev, +y: F.Z, +q: {{Se.works(ev) == 0n : Nat}}, +n: {{Bk.at_still(ev) == True{{}} : Bool}}, +does: Ff.Does(e, ev, y)) -> Paid(Se.works(ev), Bk.till(y), Bk.till(Ff.after(e, ev, y))):
  %Equal.sym(Nat, Se.works(ev), 0n, q) : Paid(_, Bk.till(y), Bk.till(Ff.after(e, ev, y)))
  %Equal.sym(Bk.Till, Bk.till(Ff.after(e, ev, y)), Bk.till(y), Bk.quiet(e, ev, y, n, does)) : Paid(0n, Bk.till(y), _)
  paid_still(Bk.till(y))

def pays(+e: Ff.Env, ev: Ff.Ev, +y: F.Z, +nm: {{Ff.e_t(e) == M.Nominal{{}} : M.Timing}}, +does: Ff.Does(e, ev, y)) -> Paid(Se.works(ev), Bk.till(y), Bk.till(Ff.after(e, ev, y))):
  match ev:
    case Ff.Cook{{+v, Ov.Out{{+a, +s, +m, +qq, +turn, +left, +d, +n, +strip, +woke, +g}}}}:
      (did, mo) = does
      cook_paid(v, F.had_of(Ff.e_b(e)), y, a, s, m, qq, turn, left, d, n, strip, woke, g, (%nm : {DID(GEN,'_').replace('ready','F.had_of(Ff.e_b(e))')}
        did), mo)''')
for pat in ['Coal{+s, +g}','Roll{+v, +s, +sd}','End{}','Link{}','Six{+m, +u}','Eight{+m, +u}','Bare{+v}','Outlet{+v}']:
    w(f'    case Ff.{pat}:\n      still_paid(e, Ff.{pat.replace("+","")}, y, {{==}}, {{==}}, does)')
w('''
def paid(ms: +List<Ff.Mark>, +e: Ff.Env, +z0: F.Z, +z: F.Z, +nm: {Ff.e_t(e) == M.Nominal{} : M.Timing}, runs: Ff.Runs(e, ms, z0, z)) -> Paid(works_of(ms), Bk.till(z0), Bk.till(z)):
  match ms:
    case Nil{}:
      %Equal.sym(F.Z, z, z0, runs) : Paid(0n, Bk.till(z0), Bk.till(_))
      paid_still(Bk.till(z0))
    case Con{Ff.Mark{+ev, +y}, +r}:
      (eq, (+does, (fr, (fa, more)))) = runs
      %Equal.sym(F.Z, z, Ff.after(e, ev, y), eq) : Paid(works_of(Con{Ff.Mark{ev, y}, r}), Bk.till(z0), Bk.till(_))
      paid_on(works_of(r), Se.works(ev), Bk.till(z0), Bk.till(y), Bk.till(Ff.after(e, ev, y)), paid(r, e, z0, y, nm, more), pays(e, ev, y, nm, does))
''')
s='\n'.join(o)
open('model/FiveWork.bend','w').write(s)
