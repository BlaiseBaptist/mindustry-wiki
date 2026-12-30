from lib import *
from stock import L
ZZ='h_z(h)'; EE='h_e(h)'
from board import bd,VAL
# a: smelter 0 brings its silicon in from the side, 15 more visits to go; b: smelter 1 from behind.
LN={'a':dict(v='e_u',c=12,j=28,j2=15,base=4,i=4),'b':dict(v='e_u',c=12,j=28,j2=28,base=17,i=4)}
out='''
# ---- Silicon on its way out ----

# A belt that says yes holds the item now.
def Taken(+free: Bool, +load: M.Load, +item: M.Item, +y: U32, +low: U32) -> Data:
  Sigma<&2, &2, M.Load, +next => M.Both({M.push(load, item, y) == Some{next} : Maybe<&2, M.Load>}, {B.belt_in(free, load, item, y, low) == Some{B.Belt{next, low, 0n}} : Maybe<&2, B.Cell>})>

def pushed(got: Maybe<&2, M.Load>, +low: U32, +h: {B.taken(B.belted(got, low)) == True{} : Bool}) ->
    Sigma<&2, &2, M.Load, +next => M.Both({got == Some{next} : Maybe<&2, M.Load>}, {B.belted(got, low) == Some{B.Belt{next, low, 0n}} : Maybe<&2, B.Cell>})>:
  match got:
    case None{}:
      Empty.absurd(Sigma<&2, &2, M.Load, +next => M.Both({None{} == Some{next} : Maybe<&2, M.Load>}, {B.belted(None{}, low) == Some{B.Belt{next, low, 0n}} : Maybe<&2, B.Cell>})>, A.false_true(h))
    case Some{+next}:
      (next, ({==}, {==}))

def belt_got(free: Bool, +load: M.Load, +item: M.Item, +y: U32, +low: U32, +h: {B.taken(B.belt_in(free, load, item, y, low)) == True{} : Bool}) -> Taken(free, load, item, y, low):
  match free:
    case False{}:
      Empty.absurd(Taken(False{}, load, item, y, low), A.false_true(h))
    case True{}:
      pushed(M.push(load, item, y), low, h)

'''
GP='+o: U32, +v: Nat, +c: Nat, +j: Nat, +j2: Nat, +it: M.Item, +d: Dr.Due, +load: M.Load'
_f=[('row','Dr.Row(o, v, c, it, En.added(d, c, j2), load)'),('many','{Dr.many(En.added(d, c, j2)) == 1n+Dr.many(d) : Nat}'),('tall','T.Le(Dr.rear(En.added(d, c, j2)), 1n+Dr.roof(Dr.many(En.added(d, c, j2)), j, c))'),('grown','En.Grown(c, j2, Dr.rear(d), Dr.rear(En.added(d, c, j2)))')]
GOT=''
for _i,(_n,_t) in enumerate(_f): GOT+=f"def got_{_n}({GP}, x: Gd.Comes(o, v, c, it, j, j2, d, load)) -> {_t}:\n  (x0, (x1, (x2, x3))) = x\n  x{_i}\n\n"
GOT+='''# room goes up as the deadline does.
def rise(+c: Nat, +j2: Nat, +r: Nat) -> Nat:
  En.greater(1n+j2, Nat.add(r, c))

def rise_of(+c: Nat, +j2: Nat, +r: Nat) -> M.Both(M.Both(T.Le(1n+j2, rise(c, j2, r)), T.Le(Nat.add(r, c), rise(c, j2, r))), Either<&2, &2, {rise(c, j2, r) == 1n+j2 : Nat}, {rise(c, j2, r) == Nat.add(r, c) : Nat}>):
  En.greater_of(Nat.is_le(1n+j2, Nat.add(r, c)), 1n+j2, Nat.add(r, c), {==})

def rise_grown(+c: Nat, +j2: Nat, +r: Nat) -> En.Grown(c, j2, r, rise(c, j2, r)):
  En.grown(c, j2, r, rise(c, j2, r), rise_of(c, j2, r))

def rise_least(+c: Nat, +j2: Nat, +r: Nat) -> T.Le(1n+j2, rise(c, j2, r)):
  En.over_a(1n+j2, Nat.add(r, c), rise_of(c, j2, r))

def rise_more(+c: Nat, +j2: Nat, +r: Nat) -> T.Le(r, rise(c, j2, r)):
  A.le_trans(r, Nat.add(r, c), rise(c, j2, r), A.le_add_r(r, c), En.over_b(1n+j2, Nat.add(r, c), rise_of(c, j2, r)))

def rise_fit(+c: Nat, +j2: Nat, +r: Nat, +e: Nat, +f: Nat, +le: T.Le(e, r), g: En.Grown(c, j2, e, f)) -> T.Le(f, rise(c, j2, r)):
  match g:
    case Inl{h}:
      A.le_trans(f, 1n+j2, rise(c, j2, r), h, rise_least(c, j2, r))
    case Inr{h}:
      A.le_trans(f, Nat.add(e, c), rise(c, j2, r), h, A.le_trans(Nat.add(e, c), Nat.add(r, c), rise(c, j2, r), A.add_le_add_r(e, r, c, le), En.over_b(1n+j2, Nat.add(r, c), rise_of(c, j2, r))))

def from_start(+o: U32, +y: U32, +w: Nat, h: T.Le(T.val(o), w)) -> Dr.Near(o, y, w):
  '''+L('o <= y+w',[('o <= w','h')],dict(o='T.val(o)',y='T.val(y)'))+'''

# A side that is shut takes nothing.
def sealed_no(b: Bool, +load: M.Load, +y: U32, +low: U32, +no: {b == False{} : Bool}, +tk: {B.taken(B.belt_in(Bool.and(b, True{}), load, M.Silicon{}, y, low)) == True{} : Bool}) -> Empty:
  match b:
    case False{}:
      A.false_true(tk)
    case True{}:
      A.true_false(no)

'''
def lane(ln):
    D=LN[ln]; c,j,base,i,j2=D['c'],D['j'],D['base'],D['i'],D['j2']; N=ln.capitalize()
    o=f'''# Belt {i} was s0 and is s after n items of smelter {ln}'s. woke: it is on the list again.
'''
    P='+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool'; A_='o, v, n, s0, s, woke'
    o+=bundle(f'{N}New',P,A_,[('lane',f'Lane(o, v, {c}n, {j}n, M.Silicon{{}}, s)'),('many','{Dr.many(s_due(s)) == Nat.add(Dr.many(s_due(s0)), n) : Nat}'),
      ('rear',f'St.OneOf(T.Le(s_room(s), Nat.add({base}n, Nat.mul({c}n, n))), T.Le(s_room(s), Nat.add(s_room(s0), Nat.mul({c}n, n))))'),
      ('far','T.Le(10n, s_room(s))'),('more','T.Le(s_room(s0), s_room(s))'),('fit','T.Le(Dr.rear(s_due(s)), s_room(s))'),('nap','{s_nap(s) == 0n : Nat}'),('woke','{woke == Nat.is_eq(s_nap(s0), 60n) : Bool}')])
    o+=f'''def {N}Grew(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool) -> Data:
  match n:
    case 0n:
      M.Both({{s == s0 : Strip}}, {{woke == False{{}} : Bool}})
    case 1n++m:
      {N}New(o, v, 1n+m, s0, s, woke)

def {ln}_next(+s: Strip, +load: M.Load) -> Strip:
  Strip{{load, s_low(s), 0n, En.added(s_due(s), {c}n, {j2}n), rise({c}n, {j2}n, s_room(s))}}

# One item more, and the list with it.
def {N}Step(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +rest: +List<Nat>, +next: M.Load) -> Data:
  Sigma<&2, &2, Bool, +w2 => M.Both({{M.wake(Nat.is_eq(s_nap(s), 60n), {i}n, M.wake(woke, {i}n, rest)) == M.wake(w2, {i}n, rest) : +List<Nat>}}, {N}Grew(o, v, 1n+n, s0, {ln}_next(s, next), w2))>

'''
    EN=f'Gd.Comes(o, v, {c}n, M.Silicon{{}}, {j}n, {j2}n, s_due(s), next)'
    RA=f'rise({c}n, {j2}n, s_room(s))'
    o+=f'''def {ln}_rear_a(+r: Nat, +r0: Nat, g: En.Grown({c}n, {j2}n, r0, r)) -> St.OneOf(T.Le(r, Nat.add({base}n, Nat.mul({c}n, 1n))), T.Le(r, Nat.add(r0, Nat.mul({c}n, 1n)))):
  match g:
    case Inl{{h}}:
      Inl{{h}}
    case Inr{{h}}:
      Inr{{h}}

def {ln}_rear_b(+m: Nat, +r: Nat, +q: Nat, +r0: Nat, g: En.Grown({c}n, {j2}n, q, r), old: St.OneOf(T.Le(q, Nat.add({base}n, Nat.mul({c}n, 1n+m))), T.Le(q, Nat.add(r0, Nat.mul({c}n, 1n+m))))) ->
    St.OneOf(T.Le(r, Nat.add({base}n, Nat.mul({c}n, 2n+m))), T.Le(r, Nat.add(r0, Nat.mul({c}n, 2n+m)))):
  match g old:
    case Inl{{h}} x:
      Inl{{{L(f'r <= {base}+{c}*(2+m)',[(f'r <= 1+{j2}','h')],{})}}}
    case Inr{{h}} Inl{{x}}:
      Inl{{{L(f'r <= {base}+{c}*(2+m)',[(f'r <= q+{c}','h'),(f'q <= {base}+{c}*(1+m)','x')],{})}}}
    case Inr{{h}} Inr{{x}}:
      Inr{{{L(f'r <= r0+{c}*(2+m)',[(f'r <= q+{c}','h'),(f'q <= r0+{c}*(1+m)','x')],{})}}}

def {ln}_put_a(+o: U32, +v: Nat, +s: Strip, +rest: +List<Nat>, +next: M.Load, +fit: T.Le(Dr.rear(s_due(s)), s_room(s)), +x: {EN}) -> {N}Step(o, v, 0n, s, s, False{{}}, rest, next):
  +row = got_row(o, v, {c}n, {j}n, {j2}n, M.Silicon{{}}, s_due(s), next, x)
  +many = got_many(o, v, {c}n, {j}n, {j2}n, M.Silicon{{}}, s_due(s), next, x)
  +tall = got_tall(o, v, {c}n, {j}n, {j2}n, M.Silicon{{}}, s_due(s), next, x)
  +gr = got_grown(o, v, {c}n, {j}n, {j2}n, M.Silicon{{}}, s_due(s), next, x)
  (Nat.is_eq(s_nap(s), 60n), ({{==}}, ((row, (tall, Inr{{{{==}}}})), (Equal.trans(Nat, Dr.many(En.added(s_due(s), {c}n, {j2}n)), 1n+Dr.many(s_due(s)), Nat.add(Dr.many(s_due(s)), 1n), many, plus_one(Dr.many(s_due(s)))),
    ({ln}_rear_a({RA}, s_room(s), rise_grown({c}n, {j2}n, s_room(s))), (A.le_trans(10n, {1+j2}n, {RA}, {{==}}, rise_least({c}n, {j2}n, s_room(s))), (rise_more({c}n, {j2}n, s_room(s)), (rise_fit({c}n, {j2}n, s_room(s), Dr.rear(s_due(s)), Dr.rear(En.added(s_due(s), {c}n, {j2}n)), fit, gr), ({{==}}, {{==}})))))))))

def {ln}_put_b(+o: U32, +v: Nat, +m: Nat, +s0: Strip, +s: Strip, +woke: Bool, +rest: +List<Nat>, +next: M.Load, +x: {EN}, +was: {N}New(o, v, 1n+m, s0, s, woke)) -> {N}Step(o, v, 1n+m, s0, s, woke, rest, next):
  +row = got_row(o, v, {c}n, {j}n, {j2}n, M.Silicon{{}}, s_due(s), next, x)
  +many = got_many(o, v, {c}n, {j}n, {j2}n, M.Silicon{{}}, s_due(s), next, x)
  +tall = got_tall(o, v, {c}n, {j}n, {j2}n, M.Silicon{{}}, s_due(s), next, x)
  +gr = got_grown(o, v, {c}n, {j}n, {j2}n, M.Silicon{{}}, s_due(s), next, x)
  +nap = {{{N.lower()}new_nap(o, v, 1n+m, s0, s, woke, was) : {{s_nap(s) == 0n : Nat}}}}
  (woke, ((%Equal.sym(Nat, s_nap(s), 0n, nap) : {{M.wake(Nat.is_eq(_, 60n), {i}n, M.wake(woke, {i}n, rest)) == M.wake(woke, {i}n, rest) : +List<Nat>}}
      {{==}}), ((row, (tall, Inr{{{{==}}}})), (more_many(Dr.many(En.added(s_due(s), {c}n, {j2}n)), Dr.many(s_due(s)), Dr.many(s_due(s0)), 1n+m, many, {N.lower()}new_many(o, v, 1n+m, s0, s, woke, was)),
    ({ln}_rear_b(m, {RA}, s_room(s), s_room(s0), rise_grown({c}n, {j2}n, s_room(s)), {N.lower()}new_rear(o, v, 1n+m, s0, s, woke, was)), (A.le_trans(10n, {1+j2}n, {RA}, {{==}}, rise_least({c}n, {j2}n, s_room(s))), (A.le_trans(s_room(s0), s_room(s), {RA}, {N.lower()}new_more(o, v, 1n+m, s0, s, woke, was), rise_more({c}n, {j2}n, s_room(s))), (rise_fit({c}n, {j2}n, s_room(s), Dr.rear(s_due(s)), Dr.rear(En.added(s_due(s), {c}n, {j2}n)), {N.lower()}new_fit(o, v, 1n+m, s0, s, woke, was), gr), ({{==}}, {N.lower()}new_woke(o, v, 1n+m, s0, s, woke, was))))))))))

def {ln}_put(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +rest: +List<Nat>, +next: M.Load, +y: U32, +wide: Dr.Near(o, y, Nat.mul({1+j2}n, v)), +ty: T.Below(y, M.one()),
  +la: Lane(o, v, {c}n, {j}n, M.Silicon{{}}, s0), +fit: T.Le(Dr.rear(s_due(s0)), s_room(s0)), +gr: {N}Grew(o, v, n, s0, s, woke), +in: {{M.push(s_load(s), M.Silicon{{}}, y) == Some{{next}} : Maybe<&2, M.Load>}}) -> {N}Step(o, v, n, s0, s, woke, rest, next):
  match n:
    case 0n:
      +es = {{M.fst({{s == s0 : Strip}}, {{woke == False{{}} : Bool}}, gr) : {{s == s0 : Strip}}}}
      +ew = {{M.snd({{s == s0 : Strip}}, {{woke == False{{}} : Bool}}, gr) : {{woke == False{{}} : Bool}}}}
      %Equal.sym(Bool, woke, False{{}}, ew) : {N}Step(o, v, 0n, s0, s, _, rest, next)
      %es : {N}Step(o, v, 0n, _, s, False{{}}, rest, next)
      {ln}_put_a(o, v, s, rest, next, (%Equal.sym(Strip, s, s0, es) : T.Le(Dr.rear(s_due(_)), s_room(_))
        fit), Gd.comes_is(s_load(s), s_due(s), next, o, v, {c}n, {j}n, {j2}n, M.Silicon{{}}, y, ty, wide, {{==}},
        (%Equal.sym(Strip, s, s0, es) : Dr.Row(o, v, {c}n, M.Silicon{{}}, s_due(_), s_load(_))
          lane_row(o, v, {c}n, {j}n, M.Silicon{{}}, s0, la)),
        (%Equal.sym(Strip, s, s0, es) : T.Le(Dr.rear(s_due(_)), 1n+Dr.roof(Dr.many(s_due(_)), {j}n, {c}n))
          lane_tall(o, v, {c}n, {j}n, M.Silicon{{}}, s0, la)), in))
    case 1n++m:
      +ls = {{{N.lower()}new_lane(o, v, 1n+m, s0, s, woke, gr) : Lane(o, v, {c}n, {j}n, M.Silicon{{}}, s)}}
      {ln}_put_b(o, v, m, s0, s, woke, rest, next, Gd.comes_is(s_load(s), s_due(s), next, o, v, {c}n, {j}n, {j2}n, M.Silicon{{}}, y, ty, wide, {{==}},
        lane_row(o, v, {c}n, {j}n, M.Silicon{{}}, s, ls), lane_tall(o, v, {c}n, {j}n, M.Silicon{{}}, s, ls), in), gr)

'''
    return o
out+='''def plus_one(+n: Nat) -> {1n+n == Nat.add(n, 1n) : Nat}:
  A.add_comm(1n, n)

def more_many(+x: Nat, +y: Nat, +z: Nat, +n: Nat, +a: {x == 1n+y : Nat}, +b: {y == Nat.add(z, n) : Nat}) -> {x == Nat.add(z, 1n+n) : Nat}:
  Equal.trans(Nat, x, 1n+y, Nat.add(z, 1n+n), a, Equal.trans(Nat, 1n+y, 1n+Nat.add(z, n), Nat.add(z, 1n+n), Equal.cong(Nat, Nat, w => 1n+w, y, Nat.add(z, n), b),
    Equal.sym(Nat, Nat.add(z, 1n+n), 1n+Nat.add(z, n), A.add_succ(z, n))))

'''+GOT+lane('a')+lane('b')
def oven(q,idx,ways):
    """ways: [(to,dir,ndoors,taker(None or (pos,side)))]"""
    ln=q; D=LN[ln]; c,j,i,j2=D['c'],D['j'],D['i'],D['j2']; N=ln.capitalize(); Q=q.upper()
    SD='True{}' if q=='a' else 'False{}'; SN='side' if q=='a' else 'back'
    OV=f"e_o({EE}), {D['v']}({EE})"
    S0=f'z_out({ZZ})'
    o=''
    # the literal of M.entry(True{}) stays named
    YY=f'e_md({EE})' if q=='a' else 'M.entry(False{})'; MID=f'{{M.entry(True{{}}) == e_md({EE}) : U32}}' if q=='a' else 'Unit'
    WIDE=f'Dr.Near(e_o({EE}), {YY}, Nat.mul({1+j2}n, e_u({EE})))' if q=='a' else f'T.Le(T.val(e_o({EE})), Nat.mul({1+j2}n, e_u({EE})))'
    WID=f'(%Equal.sym(U32, M.entry(True{{}}), e_md({EE}), mid) : Dr.Near(e_o({EE}), _, Nat.mul(16n, e_u({EE})))\n    wide)' if q=='a' else f'from_start(e_o({EE}), M.entry(False{{}}), Nat.mul({1+j2}n, e_u({EE})), wide)'
    SEAL=f'{{M.open(s_low(z_sand({ZZ})), True{{}}) == False{{}} : Bool}}' if q=='a' else 'Unit'
    if 1:
        o+=f'''def {ln}_board(+h: Here, +s: Strip, +g: B.Sides) -> +List<B.Cell>:
  board({bd(ZZ,f='g',out='s')})

def {ln}_work(+h: Here, +s: Strip, +woke: Bool, +g: B.Sides) -> B.Work:
  B.Work{{{ln}_board(h, s, g), z_done({ZZ}), M.wake(woke, {i}n, h_rest(h)), z_sold({ZZ}), False{{}}, False{{}}}}

# n silicon of the smelter's went to belt {i}.
'''
        vs=[('s','Strip'),('woke','Bool'),('g','B.Sides')]
        o+=bundle(f'{N}At','+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g: B.Sides','h, n, w, s, woke, g',[('is','{w == %s_work(h, s, woke, g) : B.Work}'%ln),
          ('wide',WIDE),('lane','Lane(%s, %dn, %dn, M.Silicon{}, %s)'%(OV,c,j,S0)),('fit',f'T.Le(Dr.rear(s_due({S0})), s_room({S0}))'),('seal',SEAL),('mid',MID),('grew','%sGrew(%s, n, %s, s, woke)'%(N,OV,S0))])
        o+=f"""def {N}Went(+h: Here, +n: Nat, +w: B.Work) -> Data:
  {sigma(vs,'%sAt(h, n, w, s, woke, g)'%N)}

"""
    W=f'{ln}_work(h, s, woke, g)'
    PA=f'+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g: B.Sides, +wide: {WIDE}, +la: Lane({OV}, {c}n, {j}n, M.Silicon{{}}, {S0}), +fit: T.Le(Dr.rear(s_due({S0})), s_room({S0})), +seal: {SEAL}, +mid: {MID}, +gr: {N}Grew({OV}, n, {S0}, s, woke)'
    AA='h, n, s, woke, g, wide, la, fit, seal, mid, gr'
    if 1:
        for sd,nm in ((SD,SN),):
            FR=f'Bool.and(M.open(s_low(s), {sd}), True{{}})'
            BI=lambda: f'B.belt_in({FR}, s_load(s), M.Silicon{{}}, M.entry({sd}), s_low(s))'
            GO=lambda x: f'{N}Went(h, 1n+n, B.stored({x}, Nat.is_eq(s_nap(s), 60n), Some{{{i}n}}, {W}))'
            o+=f'''def {ln}_{nm}_go({PA}, +next: M.Load, +in: {{M.push(s_load(s), M.Silicon{{}}, M.entry({sd})) == Some{{next}} : Maybe<&2, M.Load>}}, +x: {N}Step({OV}, n, {S0}, s, woke, h_rest(h), next)) ->
    {GO('Some{B.Belt{next, s_low(s), 0n}}')}:
  (+w2, y0) = x
  +y = y0
  +eq = M.fst({{M.wake(Nat.is_eq(s_nap(s), 60n), {i}n, M.wake(woke, {i}n, h_rest(h))) == M.wake(w2, {i}n, h_rest(h)) : +List<Nat>}}, {N}Grew({OV}, 1n+n, {S0}, {ln}_next(s, next), w2), y)
  +gn = M.snd({{M.wake(Nat.is_eq(s_nap(s), 60n), {i}n, M.wake(woke, {i}n, h_rest(h))) == M.wake(w2, {i}n, h_rest(h)) : +List<Nat>}}, {N}Grew({OV}, 1n+n, {S0}, {ln}_next(s, next), w2), y)
  ({ln}_next(s, next), (w2, (g, ((%eq : {{B.Work{{{ln}_board(h, {ln}_next(s, next), g), z_done({ZZ}), M.wake(Nat.is_eq(s_nap(s), 60n), {i}n, M.wake(woke, {i}n, h_rest(h))), z_sold({ZZ}), False{{}}, False{{}}}} == B.Work{{{ln}_board(h, {ln}_next(s, next), g), z_done({ZZ}), _, z_sold({ZZ}), False{{}}, False{{}}}} : B.Work}}
      {{==}}), (wide, (la, (fit, (seal, (mid, gn)))))))))

def {ln}_{nm}_in({PA}, x: Taken({FR}, s_load(s), M.Silicon{{}}, M.entry({sd}), s_low(s))) -> {GO(BI())}:
  (+next, y0) = x
  +y = y0
  +in = M.fst({{M.push(s_load(s), M.Silicon{{}}, M.entry({sd})) == Some{{next}} : Maybe<&2, M.Load>}}, {{{BI()} == Some{{B.Belt{{next, s_low(s), 0n}}}} : Maybe<&2, B.Cell>}}, y)
  +is0 = M.snd({{M.push(s_load(s), M.Silicon{{}}, M.entry({sd})) == Some{{next}} : Maybe<&2, M.Load>}}, {{{BI()} == Some{{B.Belt{{next, s_low(s), 0n}}}} : Maybe<&2, B.Cell>}}, y)
  %Equal.sym(Maybe<&2, B.Cell>, {BI()}, Some{{B.Belt{{next, s_low(s), 0n}}}}, is0) : {GO('_')}
  {ln}_{nm}_go({AA}, next, in, {ln}_put({OV}, n, {S0}, s, woke, h_rest(h), next, M.entry({sd}), {WID}, {{==}}, la, fit, gr, in))

def {ln}_{nm}({PA}, +tk: {{B.taken({BI()}) == True{{}} : Bool}}) -> {GO(BI())}:
  {ln}_{nm}_in({AA}, belt_got({FR}, s_load(s), M.Silicon{{}}, M.entry({sd}), s_low(s), tk))

'''
    PL=f'plan({EE})'; KK=f'e_k({EE})'
    G=lambda w: f'{N}Went(h, 1n+n, Mo.land({w}, M.Silicon{{}}, {KK}, {W}))'
    TK=lambda w: f'{{Mo.takes({ln}_board(h, s, i1), M.Silicon{{}}, {w}) == True{{}} : Bool}}'
    BY=lambda y: f'Mo.beyond({PL}, B.plain({idx}n), M.Silicon{{}}, {y})'
    I3=', +i1: B.Sides'
    for m,(to,d,nd,tak) in enumerate(ways):
        way=f'B.Way{{{to}n, Game.{d}{{}}}}'
        o+=f'''def {q}_way_{m}({PA}{I3}, +d: Mo.Door, i: Mo.In(d, {BY(way)})) -> {TK('d')} -> {G('d')}:
  match i:
'''
        for r in range(nd):
            pat='Inl{q}'
            for _ in range(r): pat=f'Inr{{{pat}}}'
            body=f'(tk => {ln}_{tak}({AA}, tk))' if tak and tak!='seal' else f'(tk => Empty.absurd({N}Went(h, 1n+n, B.stored(B.belt_in(Bool.and(M.open(s_low(z_sand({ZZ})), True{{}}), True{{}}), s_load(z_sand({ZZ})), M.Silicon{{}}, M.entry(True{{}}), s_low(z_sand({ZZ}))), Nat.is_eq(s_nap(z_sand({ZZ})), 60n), Some{{2n}}, {W})), sealed_no(M.open(s_low(z_sand({ZZ})), True{{}}), s_load(z_sand({ZZ})), M.entry(True{{}}), s_low(z_sand({ZZ})), seal, tk)))' if tak else f'(tk => Empty.absurd({N}Went(h, 1n+n, B.lose({W})), A.false_true(tk)))'
            o+=f"    case {pat}:\n      %q : {TK('_')} -> {G('_')}\n      {body}\n"
        pat='q'
        for _ in range(nd): pat=f'Inr{{{pat}}}'
        o+=f"    case {pat}:\n      Empty.absurd({TK('d')} -> {G('d')}, q)\n\n"
    o+=f'''def {q}_way({PA}{I3}, +d: Mo.Door, +y: B.Way, near: Mo.Near(y, base_{q}())) -> Mo.In(d, {BY('y')}) -> {TK('d')} -> {G('d')}:
  match near:
'''
    for m in range(len(ways)):
        pat='Inl{q}'
        for _ in range(m): pat=f'Inr{{{pat}}}'
        o+=f"    case {pat}:\n      %q : Mo.In(d, {BY('_')}) -> {TK('d')} -> {G('d')}\n      (i => {q}_way_{m}({AA}, i1, d, i))\n"
    pat='q'
    for _ in ways: pat=f'Inr{{{pat}}}'
    BO=bd(ZZ,f='g',out='s')
    o+=f'''    case {pat}:
      Empty.absurd(Mo.In(d, {BY('y')}) -> {TK('d')} -> {G('d')}, q)

def {q}_turned({PA}, +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door, +y: B.Way, near: Mo.Near(y, base_{q}()), f: Turned({BO}, ds),
  i: Mo.In(d, {BY('y')}), tk: {TK('d').replace('i1','g')}, end: {{v == Mo.land(d, M.Silicon{{}}, {KK}, Mo.recell({W}, ds)) : B.Work}}) -> {N}Went(h, 1n+n, v):
  (+j1, eq) = f
  %Equal.sym(B.Work, v, Mo.land(d, M.Silicon{{}}, {KK}, Mo.recell({W}, ds)), end) : {N}Went(h, 1n+n, _)
  %Equal.sym(+List<B.Cell>, ds, {ln}_board(h, s, j1), eq) : {N}Went(h, 1n+n, Mo.land(d, M.Silicon{{}}, {KK}, Mo.recell({W}, _)))
  {q}_way(h, n, s, woke, j1, wide, la, fit, seal, mid, gr, g, d, y, near, i, tk)

def {q}_landed({PA}, +v: B.Work, +y: B.Way, near: Mo.Near(y, base_{q}()), l: Mo.Landing({PL}, {KK}, M.Silicon{{}}, {BY('y')}, {W}, v)) -> {N}Went(h, 1n+n, v):
  (+ds, l1) = l
  (+d, l2) = l1
  (fl, l3) = l2
  (i, l4) = l3
  (tk, end) = l4
  {q}_turned({AA}, v, ds, d, y, near, turned(e_t({EE}), e_l({EE}), {BO}, ds, fl), i, tk, end)

def {q}_oven(h: Here) -> Ov.Oven:
  +y = h
  Ov.Oven{{plan(h_e(y)), e_k(h_e(y)), {idx}n, near(e_l(h_e(y)), {idx}n, base_{q}())}}

'''
    un='''  (+s, r0) = i
  (+woke, r1) = r0
  (+g, r2) = r1
  +f = r2
'''
    for x_,g_ in (('eq','is'),('wide','wide'),('la','lane'),('fit','fit'),('seal','seal'),('mid','mid'),('gr','grew')): un+=f"  +{x_} = {{{N.lower()}at_{g_}(h, n, w, s, woke, g, f) : "+{'eq':'{w == %s : B.Work}'%W,'wide':WIDE,'fit':f'T.Le(Dr.rear(s_due({S0})), s_room({S0}))','seal':SEAL,'mid':MID,'la':f'Lane({OV}, {c}n, {j}n, M.Silicon{{}}, {S0})','gr':f'{N}Grew({OV}, n, {S0}, s, woke)'}[x_]+"}\n"
    if 1:
        o+=f'''def {ln}_sound(+h: Here, +n: Nat, +w: B.Work, +i: {N}Went(h, n, w)) -> Mo.Valves({PL}, B.cells_of(w)):
{un}  %Equal.sym(B.Work, w, {W}, eq) : Mo.Valves({PL}, B.cells_of(_))
  {VAL}

'''
    o+=f'''def {q}_valves(+h: Here, +n: Nat, +w: B.Work, +i: {N}Went(h, n, w)) -> Mo.Valves(Ov.parts_of({q}_oven(h)), B.cells_of(w)):
  {ln}_sound(h, n, w, i)

def {q}_pass_on(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, i: {N}Went(h, n, w), +y: B.Way, near: Mo.Near(y, Ov.near_of({q}_oven(h))), land: Mo.Landing({PL}, {KK}, M.Silicon{{}}, {BY('y')}, w, v)) -> {N}Went(h, 1n+n, v):
{un}  {q}_landed({AA}, v, y, Lu.from_order(y, B.row_at(B.orders_of(e_l({EE})), {idx}n), base_{q}(), near),
    (%eq : Mo.Landing({PL}, {KK}, M.Silicon{{}}, {BY('y')}, _, v)
      land))

def {q}_pass(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, +i: {N}Went(h, n, w), l: Ov.Sends({q}_oven(h), w, v)) -> {N}Went(h, 1n+n, v):
  (+y, l1) = l
  (near, land) = l1
  {q}_pass_on(h, n, w, v, i, y, near, land)

'''
    return o
out+=oven('a',0,[(1,'North',1,None),(2,'East',1,'seal'),(3,'East',3,None),(4,'North',1,'side')])
out+=oven('b',1,[(0,'South',1,None),(3,'South',3,None),(4,'West',1,'back'),(5,'West',1,None)])
if __name__=='__main__': open('g.bend','w').write(out)
