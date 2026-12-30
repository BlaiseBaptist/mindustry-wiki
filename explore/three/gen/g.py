from lib import *
ZZ='h_z(h)'; EE='h_e(h)'
VAL='('+', ('.join(['Unit{}']*15)+', Unit{}'+')'*15
LN={'out':dict(v='e_v',c=5,j=12,base=8,i=6,wide='wide'),'side':dict(v='e_u',c=12,j=28,base=17,i=10,wide='broad')}
out='''
# ---- Silicon on its way out ----

def added_far(d: Dr.Due, +c: Nat, +j: Nat, +h: {Dr.many(En.added(d, c, j)) == 1n+Dr.many(d) : Nat}) -> T.Le(1n, Dr.rear(En.added(d, c, j))):
  match d:
    case Dr.D0{}:
      A.zero_le(j)
    case Dr.D1{+e}:
      A.le_trans(1n, 1n+j, En.greater(1n+j, Nat.add(e, c)), A.zero_le(j), En.over_a(1n+j, Nat.add(e, c), En.greater_of(Nat.is_le(1n+j, Nat.add(e, c)), 1n+j, Nat.add(e, c), {==})))
    case Dr.D2{+e, +f}:
      A.le_trans(1n, 1n+j, En.greater(1n+j, Nat.add(f, c)), A.zero_le(j), En.over_a(1n+j, Nat.add(f, c), En.greater_of(Nat.is_le(1n+j, Nat.add(f, c)), 1n+j, Nat.add(f, c), {==})))
    case Dr.D3{+e, +f, +h2}:
      Empty.absurd(T.Le(1n, h2), A.false_true(Equal.cong(Nat, Bool, x => Nat.is_eq(x, 4n), 3n, 4n, h)))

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
GP='+o: U32, +v: Nat, +c: Nat, +j: Nat, +it: M.Item, +d: Dr.Due, +load: M.Load'
_f=[('row','Dr.Row(o, v, c, it, En.added(d, c, j), load)'),('many','{Dr.many(En.added(d, c, j)) == 1n+Dr.many(d) : Nat}'),('tall','T.Le(Dr.rear(En.added(d, c, j)), 1n+Dr.roof(Dr.many(En.added(d, c, j)), j, c))'),('grown','En.Grown(c, j, Dr.rear(d), Dr.rear(En.added(d, c, j)))')]
GOT=''
for _i,(_n,_t) in enumerate(_f): GOT+=f"def got_{_n}({GP}, x: En.Entered(o, v, c, j, it, d, load)) -> {_t}:\n  (x0, (x1, (x2, x3))) = x\n  x{_i}\n\n"
def lane(ln):
    D=LN[ln]; c,j,base,i=D['c'],D['j'],D['base'],D['i']; N=ln.capitalize()
    o=f'''# Belt {i} was s0 and is s after n items. woke: it is on the list again.
'''
    P='+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool'; A_='o, v, n, s0, s, woke'
    o+=bundle(f'{N}New',P,A_,[('lane',f'Lane(o, v, {c}n, {j}n, M.Silicon{{}}, s)'),('many','{Dr.many(s_due(s)) == Nat.add(Dr.many(s_due(s0)), n) : Nat}'),
      ('rear',f'St.OneOf(T.Le(Dr.rear(s_due(s)), Nat.add({base}n, Nat.mul({c}n, n))), T.Le(Dr.rear(s_due(s)), Nat.add(Dr.rear(s_due(s0)), Nat.mul({c}n, n))))'),
      ('far','T.Le(1n, Dr.rear(s_due(s)))'),('nap','{s_nap(s) == 0n : Nat}'),('woke','{woke == Nat.is_eq(s_nap(s0), 60n) : Bool}')])
    o+=f'''def {N}Grew(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool) -> Data:
  match n:
    case 0n:
      M.Both({{s == s0 : Strip}}, {{woke == False{{}} : Bool}})
    case 1n++m:
      {N}New(o, v, 1n+m, s0, s, woke)

def {ln}_next(+s: Strip, +load: M.Load) -> Strip:
  Strip{{load, s_low(s), 0n, En.added(s_due(s), {c}n, {j}n)}}

# One item more, and the list with it.
def {N}Step(+o: U32, +v: Nat, +n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +rest: +List<Nat>, +next: M.Load) -> Data:
  Sigma<&2, &2, Bool, +w2 => M.Both({{M.wake(Nat.is_eq(s_nap(s), 60n), {i}n, M.wake(woke, {i}n, rest)) == M.wake(w2, {i}n, rest) : +List<Nat>}}, {N}Grew(o, v, 1n+n, s0, {ln}_next(s, next), w2))>

'''
    EN=f'En.Entered(o, v, {c}n, {j}n, M.Silicon{{}}, s_due(s), next)'
    RA=f'Dr.rear(En.added(s_due(s), {c}n, {j}n))'
    o+=f'''def {ln}_rear_a(+r: Nat, +r0: Nat, g: En.Grown({c}n, {j}n, r0, r)) -> St.OneOf(T.Le(r, Nat.add({base}n, Nat.mul({c}n, 1n))), T.Le(r, Nat.add(r0, Nat.mul({c}n, 1n)))):
  match g:
    case Inl{{h}}:
      Inl{{h}}
    case Inr{{h}}:
      Inr{{h}}

def {ln}_rear_b(+m: Nat, +r: Nat, +q: Nat, +r0: Nat, g: En.Grown({c}n, {j}n, q, r), old: St.OneOf(T.Le(q, Nat.add({base}n, Nat.mul({c}n, 1n+m))), T.Le(q, Nat.add(r0, Nat.mul({c}n, 1n+m))))) ->
    St.OneOf(T.Le(r, Nat.add({base}n, Nat.mul({c}n, 2n+m))), T.Le(r, Nat.add(r0, Nat.mul({c}n, 2n+m)))):
  match g old:
    case Inl{{h}} x:
      Inl{{{L(f'r <= {base}+{c}*(2+m)',[(f'r <= 1+{j}','h')],{})}}}
    case Inr{{h}} Inl{{x}}:
      Inl{{{L(f'r <= {base}+{c}*(2+m)',[(f'r <= q+{c}','h'),(f'q <= {base}+{c}*(1+m)','x')],{})}}}
    case Inr{{h}} Inr{{x}}:
      Inr{{{L(f'r <= r0+{c}*(2+m)',[(f'r <= q+{c}','h'),(f'q <= r0+{c}*(1+m)','x')],{})}}}

def {ln}_put_a(+o: U32, +v: Nat, +s: Strip, +rest: +List<Nat>, +next: M.Load, +x: {EN}) -> {N}Step(o, v, 0n, s, s, False{{}}, rest, next):
  +row = got_row(o, v, {c}n, {j}n, M.Silicon{{}}, s_due(s), next, x)
  +many = got_many(o, v, {c}n, {j}n, M.Silicon{{}}, s_due(s), next, x)
  +tall = got_tall(o, v, {c}n, {j}n, M.Silicon{{}}, s_due(s), next, x)
  +gr = got_grown(o, v, {c}n, {j}n, M.Silicon{{}}, s_due(s), next, x)
  (Nat.is_eq(s_nap(s), 60n), ({{==}}, ((row, (tall, Inr{{{{==}}}})), (Equal.trans(Nat, Dr.many(En.added(s_due(s), {c}n, {j}n)), 1n+Dr.many(s_due(s)), Nat.add(Dr.many(s_due(s)), 1n), many, plus_one(Dr.many(s_due(s)))),
    ({ln}_rear_a({RA}, Dr.rear(s_due(s)), gr), (added_far(s_due(s), {c}n, {j}n, many), ({{==}}, {{==}})))))))

def {ln}_put_b(+o: U32, +v: Nat, +m: Nat, +s0: Strip, +s: Strip, +woke: Bool, +rest: +List<Nat>, +next: M.Load, +x: {EN}, +was: {N}New(o, v, 1n+m, s0, s, woke)) -> {N}Step(o, v, 1n+m, s0, s, woke, rest, next):
  +row = got_row(o, v, {c}n, {j}n, M.Silicon{{}}, s_due(s), next, x)
  +many = got_many(o, v, {c}n, {j}n, M.Silicon{{}}, s_due(s), next, x)
  +tall = got_tall(o, v, {c}n, {j}n, M.Silicon{{}}, s_due(s), next, x)
  +gr = got_grown(o, v, {c}n, {j}n, M.Silicon{{}}, s_due(s), next, x)
  +nap = {{{N.lower()}new_nap(o, v, 1n+m, s0, s, woke, was) : {{s_nap(s) == 0n : Nat}}}}
  (woke, ((%Equal.sym(Nat, s_nap(s), 0n, nap) : {{M.wake(Nat.is_eq(_, 60n), {i}n, M.wake(woke, {i}n, rest)) == M.wake(woke, {i}n, rest) : +List<Nat>}}
      {{==}}), ((row, (tall, Inr{{{{==}}}})), (more_many(Dr.many(En.added(s_due(s), {c}n, {j}n)), Dr.many(s_due(s)), Dr.many(s_due(s0)), 1n+m, many, {N.lower()}new_many(o, v, 1n+m, s0, s, woke, was)),
    ({ln}_rear_b(m, {RA}, Dr.rear(s_due(s)), Dr.rear(s_due(s0)), gr, {N.lower()}new_rear(o, v, 1n+m, s0, s, woke, was)), (added_far(s_due(s), {c}n, {j}n, many), ({{==}}, {N.lower()}new_woke(o, v, 1n+m, s0, s, woke, was))))))))

def {ln}_put(+o: U32, +v: Nat, n: Nat, +s0: Strip, +s: Strip, +woke: Bool, +rest: +List<Nat>, +next: M.Load, +y: U32, +wide: Dr.Wide(o, v, {c}n, {j}n), +ty: T.Below(y, M.one()),
  +la: Lane(o, v, {c}n, {j}n, M.Silicon{{}}, s0), +gr: {N}Grew(o, v, n, s0, s, woke), +in: {{M.push(s_load(s), M.Silicon{{}}, y) == Some{{next}} : Maybe<&2, M.Load>}}) -> {N}Step(o, v, n, s0, s, woke, rest, next):
  match n:
    case 0n:
      +es = {{M.fst({{s == s0 : Strip}}, {{woke == False{{}} : Bool}}, gr) : {{s == s0 : Strip}}}}
      +ew = {{M.snd({{s == s0 : Strip}}, {{woke == False{{}} : Bool}}, gr) : {{woke == False{{}} : Bool}}}}
      %Equal.sym(Bool, woke, False{{}}, ew) : {N}Step(o, v, 0n, s0, s, _, rest, next)
      %es : {N}Step(o, v, 0n, _, s, False{{}}, rest, next)
      {ln}_put_a(o, v, s, rest, next, En.enter_is(s_load(s), s_due(s), next, o, v, {c}n, {j}n, M.Silicon{{}}, y, wide, ty,
        (%Equal.sym(Strip, s, s0, es) : Dr.Row(o, v, {c}n, M.Silicon{{}}, s_due(_), s_load(_))
          lane_row(o, v, {c}n, {j}n, M.Silicon{{}}, s0, la)),
        (%Equal.sym(Strip, s, s0, es) : T.Le(Dr.rear(s_due(_)), 1n+Dr.roof(Dr.many(s_due(_)), {j}n, {c}n))
          lane_tall(o, v, {c}n, {j}n, M.Silicon{{}}, s0, la)), in))
    case 1n++m:
      +ls = {{{N.lower()}new_lane(o, v, 1n+m, s0, s, woke, gr) : Lane(o, v, {c}n, {j}n, M.Silicon{{}}, s)}}
      {ln}_put_b(o, v, m, s0, s, woke, rest, next, En.enter_is(s_load(s), s_due(s), next, o, v, {c}n, {j}n, M.Silicon{{}}, y, wide, ty,
        lane_row(o, v, {c}n, {j}n, M.Silicon{{}}, s, ls), lane_tall(o, v, {c}n, {j}n, M.Silicon{{}}, s, ls), in), gr)

'''
    return o
out+='''def plus_one(+n: Nat) -> {1n+n == Nat.add(n, 1n) : Nat}:
  A.add_comm(1n, n)

def more_many(+x: Nat, +y: Nat, +z: Nat, +n: Nat, +a: {x == 1n+y : Nat}, +b: {y == Nat.add(z, n) : Nat}) -> {x == Nat.add(z, 1n+n) : Nat}:
  Equal.trans(Nat, x, 1n+y, Nat.add(z, 1n+n), a, Equal.trans(Nat, 1n+y, 1n+Nat.add(z, n), Nat.add(z, 1n+n), Equal.cong(Nat, Nat, w => 1n+w, y, Nat.add(z, n), b),
    Equal.sym(Nat, Nat.add(z, 1n+n), 1n+Nat.add(z, n), A.add_succ(z, n))))

'''+GOT+lane('out')+lane('side')
def oven(q,ln,idx,ways):
    """ways: [(to,dir,ndoors,taker(None or (pos,side)))]"""
    D=LN[ln]; c,j,i=D['c'],D['j'],D['i']; N=ln.capitalize(); Q=q.upper()
    OV=f"e_o({EE}), {D['v']}({EE})"
    S0=f'z_{ln}({ZZ})'
    st=dict(coal=f'z_coal({ZZ})',sand=f'z_sand({ZZ})',out=f'z_out({ZZ})',side=f'z_side({ZZ})')
    def strips(s): d=dict(st); d[ln]=s; return ', '.join(d[x] for x in ('coal','sand','out','side'))
    pots=f'z_a({ZZ}), z_b({ZZ}), z_c({ZZ})'
    o=''
    if q in 'ac':
        o+=f'''def {ln}_board(+h: Here, +s: Strip, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides) -> +List<B.Cell>:
  board({pots}, g1, g2, g7, {strips('s')}, z_n11({ZZ}), z_n12({ZZ}))

def {ln}_work(+h: Here, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides) -> B.Work:
  B.Work{{{ln}_board(h, s, g1, g2, g7), z_done({ZZ}), M.wake(woke, {i}n, h_rest(h)), z_sold({ZZ}), False{{}}, False{{}}}}

# n silicon of the smelter's went to belt {i}.
'''
        vs=[('s','Strip'),('woke','Bool'),('g1','B.Sides'),('g2','B.Sides'),('g7','B.Sides')]
        o+=bundle(f'{N}At','+h: Here, +n: Nat, +w: B.Work, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides','h, n, w, s, woke, g1, g2, g7',[('is','{w == %s_work(h, s, woke, g1, g2, g7) : B.Work}'%ln),
          ('wide','Dr.Wide(%s, %dn, %dn)'%(OV,c,j)),('lane','Lane(%s, %dn, %dn, M.Silicon{}, %s)'%(OV,c,j,S0)),('grew','%sGrew(%s, n, %s, s, woke)'%(N,OV,S0))])
        o+=f"""def {N}Went(+h: Here, +n: Nat, +w: B.Work) -> Data:
  {sigma(vs,'%sAt(h, n, w, s, woke, g1, g2, g7)'%N)}

"""
    W=f'{ln}_work(h, s, woke, g1, g2, g7)'
    PA=f'+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +wide: Dr.Wide({OV}, {c}n, {j}n), +la: Lane({OV}, {c}n, {j}n, M.Silicon{{}}, {S0}), +gr: {N}Grew({OV}, n, {S0}, s, woke)'
    AA='h, n, s, woke, g1, g2, g7, wide, la, gr'
    if q in 'ac':
        for sd in (['False{}','True{}'] if ln=='out' else ['False{}']):
            nm='side' if sd[0]=='T' else 'back'
            FR=f'Bool.and(M.open(s_low(s), {sd}), True{{}})'
            BI=lambda: f'B.belt_in({FR}, s_load(s), M.Silicon{{}}, M.entry({sd}), s_low(s))'
            GO=lambda x: f'{N}Went(h, 1n+n, B.stored({x}, Nat.is_eq(s_nap(s), 60n), Some{{{i}n}}, {W}))'
            o+=f'''def {ln}_{nm}_go({PA}, +next: M.Load, +in: {{M.push(s_load(s), M.Silicon{{}}, M.entry({sd})) == Some{{next}} : Maybe<&2, M.Load>}}, +x: {N}Step({OV}, n, {S0}, s, woke, h_rest(h), next)) ->
    {GO('Some{B.Belt{next, s_low(s), 0n}}')}:
  (+w2, y0) = x
  +y = y0
  +eq = M.fst({{M.wake(Nat.is_eq(s_nap(s), 60n), {i}n, M.wake(woke, {i}n, h_rest(h))) == M.wake(w2, {i}n, h_rest(h)) : +List<Nat>}}, {N}Grew({OV}, 1n+n, {S0}, {ln}_next(s, next), w2), y)
  +g = M.snd({{M.wake(Nat.is_eq(s_nap(s), 60n), {i}n, M.wake(woke, {i}n, h_rest(h))) == M.wake(w2, {i}n, h_rest(h)) : +List<Nat>}}, {N}Grew({OV}, 1n+n, {S0}, {ln}_next(s, next), w2), y)
  ({ln}_next(s, next), (w2, (g1, (g2, (g7, ((%eq : {{B.Work{{{ln}_board(h, {ln}_next(s, next), g1, g2, g7), z_done({ZZ}), M.wake(Nat.is_eq(s_nap(s), 60n), {i}n, M.wake(woke, {i}n, h_rest(h))), z_sold({ZZ}), False{{}}, False{{}}}} == B.Work{{{ln}_board(h, {ln}_next(s, next), g1, g2, g7), z_done({ZZ}), _, z_sold({ZZ}), False{{}}, False{{}}}} : B.Work}}
      {{==}}), (wide, (la, g))))))))

def {ln}_{nm}_in({PA}, x: Taken({FR}, s_load(s), M.Silicon{{}}, M.entry({sd}), s_low(s))) -> {GO(BI())}:
  (+next, y0) = x
  +y = y0
  +in = M.fst({{M.push(s_load(s), M.Silicon{{}}, M.entry({sd})) == Some{{next}} : Maybe<&2, M.Load>}}, {{{BI()} == Some{{B.Belt{{next, s_low(s), 0n}}}} : Maybe<&2, B.Cell>}}, y)
  +is0 = M.snd({{M.push(s_load(s), M.Silicon{{}}, M.entry({sd})) == Some{{next}} : Maybe<&2, M.Load>}}, {{{BI()} == Some{{B.Belt{{next, s_low(s), 0n}}}} : Maybe<&2, B.Cell>}}, y)
  %Equal.sym(Maybe<&2, B.Cell>, {BI()}, Some{{B.Belt{{next, s_low(s), 0n}}}}, is0) : {GO('_')}
  {ln}_{nm}_go({AA}, next, in, {ln}_put({OV}, n, {S0}, s, woke, h_rest(h), next, M.entry({sd}), wide, {{==}}, la, gr, in))

def {ln}_{nm}({PA}, +tk: {{B.taken({BI()}) == True{{}} : Bool}}) -> {GO(BI())}:
  {ln}_{nm}_in({AA}, belt_got({FR}, s_load(s), M.Silicon{{}}, M.entry({sd}), s_low(s), tk))

'''
    PL=f'plan({EE})'; KK=f'e_k({EE})'
    G=lambda w: f'{N}Went(h, 1n+n, Mo.land({w}, M.Silicon{{}}, {KK}, {W}))'
    TK=lambda w: f'{{Mo.takes({ln}_board(h, s, i1, i2, i7), M.Silicon{{}}, {w}) == True{{}} : Bool}}'
    BY=lambda y: f'Mo.beyond({PL}, B.plain({idx}n), M.Silicon{{}}, {y})'
    I3=', +i1: B.Sides, +i2: B.Sides, +i7: B.Sides'
    for m,(to,d,nd,tak) in enumerate(ways):
        way=f'B.Way{{{to}n, Game.{d}{{}}}}'
        o+=f'''def {q}_way_{m}({PA}{I3}, +d: Mo.Door, i: Mo.In(d, {BY(way)})) -> {TK('d')} -> {G('d')}:
  match i:
'''
        for r in range(nd):
            pat='Inl{q}'
            for _ in range(r): pat=f'Inr{{{pat}}}'
            body=f'(tk => {ln}_{tak}({AA}, tk))' if tak else f'(tk => Empty.absurd({N}Went(h, 1n+n, B.lose({W})), A.false_true(tk)))'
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
        o+=f"    case {pat}:\n      %q : Mo.In(d, {BY('_')}) -> {TK('d')} -> {G('d')}\n      (i => {q}_way_{m}({AA}, i1, i2, i7, d, i))\n"
    pat='q'
    for _ in ways: pat=f'Inr{{{pat}}}'
    BO=f'{pots}, g1, g2, g7, {strips("s")}, z_n11({ZZ}), z_n12({ZZ})'
    o+=f'''    case {pat}:
      Empty.absurd(Mo.In(d, {BY('y')}) -> {TK('d')} -> {G('d')}, q)

def {q}_turned({PA}, +v: B.Work, +ds: +List<B.Cell>, +d: Mo.Door, +y: B.Way, near: Mo.Near(y, base_{q}()), f: Turned({BO}, ds),
  i: Mo.In(d, {BY('y')}), tk: {TK('d').replace('i1, i2, i7','g1, g2, g7')}, end: {{v == Mo.land(d, M.Silicon{{}}, {KK}, Mo.recell({W}, ds)) : B.Work}}) -> {N}Went(h, 1n+n, v):
  (+j1, f1) = f
  (+j2, f2) = f1
  (+j7, eq) = f2
  %Equal.sym(B.Work, v, Mo.land(d, M.Silicon{{}}, {KK}, Mo.recell({W}, ds)), end) : {N}Went(h, 1n+n, _)
  %Equal.sym(+List<B.Cell>, ds, {ln}_board(h, s, j1, j2, j7), eq) : {N}Went(h, 1n+n, Mo.land(d, M.Silicon{{}}, {KK}, Mo.recell({W}, _)))
  {q}_way(h, n, s, woke, j1, j2, j7, wide, la, gr, g1, g2, g7, d, y, near, i, tk)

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
  (+g1, r2) = r1
  (+g2, r3) = r2
  (+g7, r4) = r3
  +f = r4
'''
    for x_,g_ in (('eq','is'),('wide','wide'),('la','lane'),('gr','grew')): un+=f"  +{x_} = {{{N.lower()}at_{g_}(h, n, w, s, woke, g1, g2, g7, f) : "+{'eq':'{w == %s : B.Work}'%W,'wide':f'Dr.Wide({OV}, {c}n, {j}n)','la':f'Lane({OV}, {c}n, {j}n, M.Silicon{{}}, {S0})','gr':f'{N}Grew({OV}, n, {S0}, s, woke)'}[x_]+"}\n"
    if q in 'ac': 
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
out+=oven('a','out',0,[(1,'East',5,None),(4,'East',1,None),(5,'North',1,None),(6,'North',1,'back')])
out+=oven('b','out',4,[(0,'West',1,None),(1,'South',5,None),(2,'South',5,None),(3,'East',1,None),(6,'West',1,'side'),(7,'East',1,None)])
out+=oven('c','side',3,[(2,'West',5,None),(4,'West',1,None),(7,'North',1,'back')])
open('g.bend','w').write(out)
