import sys; sys.path.insert(0,'/root/w/gen')
from supply import *
OUT.clear()
three=open('/tmp/three_ThreeRuns.bend').read()
a=three.index('def bare_row('); b=three.index('\n\ndef ',a)
raw(head([('FourEnds','Fe')])+'''# A visit of a belt, of a conveyor outside that stays empty, or of a sink keeps the
# facts of FourFacts.bend.

# From model/ThreeRuns.bend of claude/bend2-three.
'''+three[a:b]+'''

def belt_set(+i: Nat, +load: M.Load, +low: U32, +nap: Nat, +w: B.Work) -> {B.requeue(Nat.is_eq(nap, 60n), B.Belt{load, low, nap}, i, w) == B.settle(i, B.Moved{B.Belt{load, low, nap}, w}) : B.Work}:
  {==}

def some_or(n: Nat) -> St.OneOf({n == 0n : Nat}, T.Le(1n, n)):
  match n:
    case 0n:
      Inl{{==}}
    case 1n+k:
      Inr{A.zero_le(k)}

type Here is Data:
  Here{e: Ff.Env, z: F.Z, rest: +List<Nat>}

def h_e(h: Here) -> Ff.Env:
  match h:
    case Here{e, z, rest}:
      e

def h_z(h: Here) -> F.Z:
  match h:
    case Here{e, z, rest}:
      z

def h_rest(h: Here) -> +List<Nat>:
  match h:
    case Here{e, z, rest}:
      rest

def set_here(+e: Ff.Env, +z: F.Z, +rest: +List<Nat>) -> Here:
  Here{e, z, rest}

# The board after the belt let go of all but n items.
def sale(+h: Here, +sd: Nat, +g1: B.Sides, +g2: B.Sides) -> B.Work:
  F.work_at(Ff.e_b(h_e(h)), F.with_sold(sd, F.with_flips(g1, g2, h_z(h))), h_rest(h))

def Sold(+m: Nat, +h: Here, +n: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Nat, +sd => Sigma<&2, &2, B.Sides, +g1 => Sigma<&2, &2, B.Sides, +g2 => M.Both({w == sale(h, sd, g1, g2) : B.Work}, {Nat.add(sd, n) == Nat.add(F.z_sold(h_z(h)), m) : Nat})>>>

def sold_valves(+m: Nat, +h: Here, +n: Nat, +w: B.Work, x: Sold(m, h, n, w)) -> Mo.Valves(Ff.plan(h_e(h)), B.cells_of(w)):
  (+sd, (+g1, (+g2, (+a, q)))) = x
  %Equal.sym(B.Work, w, sale(h, sd, g1, g2), a) : Mo.Valves(Ff.plan(h_e(h)), B.cells_of(_))
  F.valves(Ff.e_t(h_e(h)), Ff.e_l(h_e(h)), Ff.e_b(h_e(h)), F.with_sold(sd, F.with_flips(g1, g2, h_z(h))))
''')
lemma('one_sold','sd n t: Nat',[('h','{Nat.add(sd, 1n+n) == t : Nat}')],'{Nat.add(1n+sd, n) == t : Nat}')
lemma('zero_of','a: Nat',[('h','T.Le(a, 0n)')],'{a == 0n : Nat}')
lemma('fall_or','a b: Nat',[('h','T.Le(a, A.pred(b))')],'St.OneOf(T.Le(1n+a, b), {a == 0n : Nat})') if False else raw('''def fall_or(+a: Nat, b: Nat, +h: T.Le(a, A.pred(b))) -> St.OneOf(T.Le(1n+a, b), {a == 0n : Nat}):
  match b:
    case 0n:
      Inr{zero_of(a, h)}
    case 1n+k:
      Inl{h}''')
lemma('up_one','a b: Nat',[('h','T.Le(a, b)')],'T.Le(a, 1n+b)')
lemma('same_total','s a b s1 c: Nat',[('h','{Nat.add(s1, c) == Nat.add(s, a) : Nat}')],'M.Both(T.Le(Nat.add(s, Nat.add(a, b)), Nat.add(s1, Nat.add(c, b))), T.Le(Nat.add(s, Nat.add(b, a)), Nat.add(s1, Nat.add(b, c))))')
lemma('no_lead','r: Nat',[],'T.Le(r, r)') if False else None
raw('''def nap_awake(+nap: Nat, +e: {nap == 0n : Nat}) -> {Nat.is_eq(nap, 60n) == False{} : Bool}:
  %Equal.sym(Nat, nap, 0n, e) : {Nat.is_eq(_, 60n) == False{} : Bool}
  {==}''')
def half(h,z,todo,rear=None):
    p,q,hn,i=('a','c','h1',8) if h=='west' else ('d','e','h2',9)
    r=rear or f'Dr.rear(F.s_due(F.z_{hn}({z})))'
    return f'Ff.e_fire(e), Ff.e_phi(e), u, F.p_made(F.z_{p}({z})), F.p_made(F.z_{q}({z})), F.p_left(F.z_{p}({z})), F.p_left(F.z_{q}({z})), M.ones(F.p_seen(F.z_{p}({z}))), M.ones(F.p_seen(F.z_{q}({z}))), {r}, L.count({todo}, {i}n)'
def swaps(h,i0,Zn):   # the halves after rest was swapped, i0 the belt that sleeps
    i=8 if h=='west' else 9
    H=f'Con{{{i0}n, rest}}'
    m=half(h,'z','rest').replace(f'L.count(rest, {i}n)','_')
    return f'(%Equal.sym(Nat, L.count(M.swap(rest), {i}n), L.count(rest, {i}n), Or.count_swap(rest, {i}n)) : Sigma<&2, &2, Nat, +u => Su.Half({m})>\n    {ff(h,H)})'
MK=lambda zz: f'Nat.add(F.p_made(F.z_a({zz})), F.p_made(F.z_c({zz}))), Nat.add(F.p_made(F.z_d({zz})), F.p_made(F.z_e({zz}))), Dr.many(F.s_due(F.z_h1({zz}))), Dr.many(F.s_due(F.z_h2({zz})))'
lemma('fuel_nap','a b c d t n k m: Nat',[('h','T.Le(Nat.add(Nat.add(a, Nat.add(b, Nat.add(c, d))), Nat.mul(2n, 1n+t)), 1n+n)'),('u','{m == t : Nat}')]+[('v','T.Le(k, 1n)')],f'M.Both(T.Le(Nat.add(Nat.add(k, Nat.add(b, Nat.add(c, d))), Nat.mul(2n, m)), n), M.Both(T.Le(Nat.add(Nat.add(a, Nat.add(k, Nat.add(c, d))), Nat.mul(2n, m)), n), M.Both(T.Le(Nat.add(Nat.add(a, Nat.add(b, Nat.add(k, d))), Nat.mul(2n, m)), n), T.Le(Nat.add(Nat.add(a, Nat.add(b, Nat.add(c, k))), Nat.mul(2n, m)), n))))')
lemma('fuel_up','a b c d t n k: Nat',[('h','T.Le(Nat.add(Nat.add(a, Nat.add(b, Nat.add(c, d))), Nat.mul(2n, 1n+t)), 1n+n)')]+[('v','T.Le(k, 1n)')],f'M.Both(T.Le(Nat.add(Nat.add(k, Nat.add(b, Nat.add(c, d))), Nat.mul(2n, t)), n), M.Both(T.Le(Nat.add(Nat.add(a, Nat.add(k, Nat.add(c, d))), Nat.mul(2n, t)), n), M.Both(T.Le(Nat.add(Nat.add(a, Nat.add(b, Nat.add(k, d))), Nat.mul(2n, t)), n), T.Le(Nat.add(Nat.add(a, Nat.add(b, Nat.add(c, k))), Nat.mul(2n, t)), n))))')
AS=', '.join(f'Fo.asleep({x})' for x in N4)
def pick(j,call,k,m):
    T4=[]
    for q in range(4):
        v=[f'Fo.asleep({x})' for x in N4]; v[q]=k
        T4.append(f'T.Le(Nat.add(Nat.add({v[0]}, Nat.add({v[1]}, Nat.add({v[2]}, {v[3]}))), Nat.mul(2n, {m})), n)')
    r=call
    for q in range(j):
        rest_=X.nest(T4[q+1:]); r=f'M.snd({T4[q]}, {rest_}, {r})'
    if j<3: r=f'M.fst({T4[j]}, {X.nest(T4[j+1:])}, {r})'
    return r
def fuel_up(j,nap): return pick(j,f'fuel_up({AS}, M.len(rest), n, Fo.asleep({nap}), fuel, Ck.ones_le(Nat.is_eq({nap}, 60n)))',f'Fo.asleep({nap})','M.len(rest)')
def fuel_nap(j,nap): return pick(j,f'fuel_nap({AS}, M.len(rest), n, Fo.asleep({nap}), M.len(M.swap(rest)), fuel, Fo.swap_len(rest), Ck.ones_le(Nat.is_eq({nap}, 60n)))',f'Fo.asleep({nap})','M.len(M.swap(rest))')
A16=ordargs('z')
for i,h,hn,Hf,Rot,sink,j in ((8,'west','h1','West','West',15,0),(9,'east','h2','East','East',16,1)):
    H=f'Con{{{i}n, rest}}'; pre=PRE.replace('{H}',H); S0=f'F.z_{hn}(z)'; m0=f'Dr.many(F.s_due({S0}))'; W0='F.work_at(Ff.e_b(e), z, rest)'
    site=f'Fm.belt_site(Ff.e_t(e), Ff.e_l(e), F.{Hf}{{}}, Ff.e_k(e))'
    lane=ff('lw' if j==0 else 'le',H); ln='lw' if j==0 else 'le'
    ROLL=lambda ld,np,ps,k,w: f'B.roll({ld}, {np}, 43003360, M.one(), {ps}, {k}, B.Lane{{{i}n, Some{{{sink}n}}, Game.{Rot}{{}}}}, {w})'
    H0='set_here(e, z, rest)'
    LEFT=lambda r: f'Dr.Left(~Here, ~h => n => w => Sold(Dr.many(F.s_due(F.z_{hn}(h_z(h)))), h, n, w), ~h => site_{h}(h), {H0}, Ff.e_o(e), Ff.e_v(e), 5n, 12n, A.pred(Dr.rear(F.s_due({S0}))), {r})'
    LEFT=lambda r: f'Dr.Left(~Here, ~h => n => w => Sold_{h}(h, n, w), ~h => site_{h}(h), {H0}, Ff.e_o(e), Ff.e_v(e), 5n, 12n, A.pred(Dr.rear(F.s_due({S0}))), {r})'
    s1='F.Strip{load, low, nap, d}'
    Z1=Zt(**{hn:s1,'f1':'g1','f2':'g2','done':f'Con{{{i}n, F.z_done(z)}}','sold':'sd'})
    hal=lambda rear1,todo1,why: f'half_{h}(e, z, rest, {rear1}, {todo1}, {why}, {{==}}, {ff(h,H)})'
    u_go=f'Su.half_belt(Ff.e_fire(e), Ff.e_phi(e), u, {half(h,"z","X").split("u, ",1)[1].rsplit(", L.count",1)[0]}, L.count({H}, {i}n), rear1, L.count(todo1, {i}n), x, r, ce)'
    raw(f'''# ---- Belt {i} ----

def site_{h}(h: Here) -> Dr.Site:
  +y = h
  Dr.Site{{Ff.plan(h_e(y)), Ff.e_k(h_e(y)), {i}n, Some{{{sink}n}}, Game.{Rot}{{}}, M.Silicon{{}}}}

def Sold_{h}(+h: Here, +n: Nat, +w: B.Work) -> Data:
  Sold(Dr.many(F.s_due(F.z_{hn}(h_z(h)))), h, n, w)

def landed_{h}(+h: Here, +n: Nat, +sd: Nat, +g1: B.Sides, +g2: B.Sides, +q: {{Nat.add(sd, 1n+n) == Nat.add(F.z_sold(h_z(h)), Dr.many(F.s_due(F.z_{hn}(h_z(h))))) : Nat}}, +v: B.Work,
  x: Fm.Sold(Ff.e_b(h_e(h)), F.with_sold(sd, F.with_flips(g1, g2, h_z(h))), h_rest(h), v)) -> Sold_{h}(h, n, v):
  (+k1, (+k2, ev)) = x
  (1n+sd, (k1, (k2, (ev, one_sold(sd, n, Nat.add(F.z_sold(h_z(h)), Dr.many(F.s_due(F.z_{hn}(h_z(h))))), q)))))

def pass_{h}(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, i: Sold_{h}(h, 1n+n, w), l: Dr.Passes(site_{h}(h), w, v)) -> Sold_{h}(h, n, v):
  (+sd, (+g1, (+g2, (eq, q)))) = i
  landed_{h}(h, n, sd, g1, g2, q, v, Fm.sold_lands(F.{Hf}{{}}, Ff.e_t(h_e(h)), Ff.e_l(h_e(h)), Ff.e_b(h_e(h)), F.with_sold(sd, F.with_flips(g1, g2, h_z(h))), h_rest(h), Ff.e_k(h_e(h)), v,
    (%eq : Dr.Passes(site_{h}(h), _, v)
      l)))

def half_{h}(+e: Ff.Env, +z: F.Z, +rest: +List<Nat>, +rear1: Nat, +todo1: +List<Nat>, +r: St.OneOf(T.Le(1n+rear1, Dr.rear(F.s_due({S0}))), {{rear1 == 0n : Nat}}), +ce: T.Le(L.count({H}, {i}n), 1n+L.count(todo1, {i}n)), x: Ff.{Hf}(e, z, {H})) ->
    Sigma<&2, &2, Nat, +u => Su.Half({half(h,"z","todo1","rear1")})>:
  (+u, x1) = x
  (u, {u_go.replace(", x, r, ce",", x1, r, ce")})

def seen_{h}(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>) ->
    {{Or.next(F.parts(t, l), k, F.work_at(b, z, {H})) == B.settle({i}n, {ROLL(f"F.s_load({S0})",f"F.s_nap({S0})","F.parts(t, l)","k","F.work_at(b, z, rest)")}) : B.Work}}:
  {{==}}
''')
    AF=lambda a,b_: f'T.Le(Nat.add(F.z_sold(z), Nat.add({a}, {b_})), Nat.add(sd, Nat.add('
    ot='F.z_h2(z)' if j==0 else 'F.z_h1(z)'; mo=f'Dr.many(F.s_due({ot}))'
    T1=f'T.Le(Nat.add(F.z_sold(z), Nat.add({m0}, {mo})), Nat.add(sd, Nat.add(Dr.many(d), {mo})))'; T2=f'T.Le(Nat.add(F.z_sold(z), Nat.add({mo}, {m0})), Nat.add(sd, Nat.add({mo}, Dr.many(d))))'
    bk=f'Su.books_sell(Ff.e_t(e), Ff.e_k0(e), Ff.dids(z), Ff.lefts(z), F.z_sold(z), {MK("z")}, sd, {f"Dr.many(d), {mo}" if j==0 else f"{mo}, Dr.many(d)"}, {ff("books",H)}, M.{"fst" if j==0 else "snd"}({T1}, {T2}, same_total(F.z_sold(z), {m0}, {mo}, sd, Dr.many(d), q)))'
    par=f'+load: M.Load, +low: U32, +nap: Nat, +d: Dr.Due, +row: Dr.Row(Ff.e_o(e), Ff.e_v(e), 5n, M.Silicon{{}}, d, load), +lw: {{low == Dr.lowest(load) : U32}}, +nz: {{nap == 0n : Nat}}, +top: T.Le(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n))'
    LN='(row, (up_one(Dr.rear(d), Dr.roof(Dr.many(d), 12n, 5n), top), (Inr{nz}, Inl{lw})))'
    raw(f'''def rolled_{h}({pre}, {par}, +sd: Nat, +g1: B.Sides, +g2: B.Sides, +q: {{Nat.add(sd, Dr.many(d)) == Nat.add(F.z_sold(z), {m0}) : Nat}}, +fall: T.Le(Dr.rear(d), A.pred(Dr.rear(F.s_due({S0}))))) -> Ff.Facts(e, {Z1}, rest):
  {fall(H,{ln:LN,h:f"half_{h}(e, z, rest, Dr.rear(d), rest, fall_or(Dr.rear(d), Dr.rear(F.s_due({S0})), fall), A.le_refl(L.count({H}, {i}n)), {ff(h,H)})","books":bk,"ord":f"Fo.visit{i}(rest, F.z_done(z), {A16}, nap, {ff('ord',H)}, nap_awake(nap, nz))"})}

def ends_{h}({pre}, {par}, +sd: Nat, +g1: B.Sides, +g2: B.Sides, +q: {{Nat.add(sd, Dr.many(d)) == Nat.add(F.z_sold(z), {m0}) : Nat}}, x: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(F.s_due({S0})))), Dr.Alive(d)), Dr.Held(site_{h}({H0}), 5n, 12n, d, sale({H0}, sd, g1, g2))>) ->
    Ff.Holds(e, n, B.requeue(Nat.is_eq(nap, 60n), B.Belt{{load, low, nap}}, {i}n, sale({H0}, sd, g1, g2))):
  match x:
    case Inl{{y}}:
      (+fall, al) = y
      %Equal.sym(Bool, Nat.is_eq(nap, 60n), False{{}}, nap_awake(nap, nz)) : Ff.Holds(e, n, B.requeue(_, B.Belt{{load, low, nap}}, {i}n, sale({H0}, sd, g1, g2)))
      ({Z1}, (rest, ({{==}}, (gear, (rolled_{h}({PA}, load, low, nap, d, row, lw, nz, top, sd, g1, g2, q, fall), {fuel_up(j,"nap")})))))
    case Inr{{y}}:
      (jm, (sm, no)) = y
      Empty.absurd(Ff.Holds(e, n, B.requeue(Nat.is_eq(nap, 60n), B.Belt{{load, low, nap}}, {i}n, sale({H0}, sd, g1, g2))), Fm.never_stuck(F.{Hf}{{}}, Ff.e_t(e), Ff.e_l(e), Ff.e_k(e), F.cells(Ff.e_b(e), F.with_sold(sd, F.with_flips(g1, g2, z))), no))

def open_{h}({pre}, {par}, +w: B.Work, i: Sold_{h}({H0}, Dr.many(d), w), x: Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(F.s_due({S0})))), Dr.Alive(d)), Dr.Held(site_{h}({H0}), 5n, 12n, d, w)>) ->
    Ff.Holds(e, n, B.requeue(Nat.is_eq(nap, 60n), B.Belt{{load, low, nap}}, {i}n, w)):
  (+sd, (+g1, (+g2, (+eq, s0)))) = i
  %Equal.sym(B.Work, w, sale({H0}, sd, g1, g2), eq) : Ff.Holds(e, n, B.requeue(Nat.is_eq(nap, 60n), B.Belt{{load, low, nap}}, {i}n, _))
  ends_{h}({PA}, load, low, nap, d, row, lw, nz, top, sd, g1, g2, s0,
    (%eq : Either<&1, &1, M.Both(T.Le(Dr.rear(d), A.pred(Dr.rear(F.s_due({S0})))), Dr.Alive(d)), Dr.Held(site_{h}({H0}), 5n, 12n, d, _)>
      x))

def split_{h}({pre}, +load: M.Load, +low: U32, +nap: Nat, +w: B.Work, x: {LEFT("B.Moved{B.Belt{load, low, nap}, w}")}) -> Ff.Holds(e, n, B.settle({i}n, B.Moved{{B.Belt{{load, low, nap}}, w}})):
  (+d, x1) = x
  (row, x2) = x1
  (lw, x3) = x2
  (nz, x4) = x3
  (i, x5) = x4
  (top, x6) = x5
  %belt_set({i}n, load, low, nap, w) : Ff.Holds(e, n, _)
  open_{h}({PA}, load, low, nap, d, row, lw, nz, top, w, i, x6)

def left_{h}({pre}, r: B.Moved, x: {LEFT("r")}) -> Ff.Holds(e, n, B.settle({i}n, r)):
  match r x:
    case B.Moved{{B.Belt{{+load, +low, +nap}}, +w}} y:
      split_{h}({PA}, load, low, nap, w, y)
'''+'\n'.join((lambda b,al,c: f'    case B.Moved{{B.{c}{{{al}}}, +w}} y:\n      Empty.absurd(Ff.Holds(e, n, B.settle({i}n, B.Moved{{B.{c}{{{b}}}, w}})), y)')(', '.join(f'q{j_}' for j_ in range(nn_)),', '.join(f'+q{j_}' for j_ in range(nn_)),c) for c,nn_ in [('Smelt',5),('Held',7),('Lanes',5),('Stock',8),('Flips',4),('Lift',3),('Tray',6),('Still',0)])+'\n')
    s2=f'F.Strip{{M.Empty{{}}, M.one(), dz, F.s_due({S0})}}'
    bz=f'{{Nat.is_eq(dz, 60n) == '
    BR=f'(%bare_row(Ff.e_o(e), Ff.e_v(e), 5n, M.Silicon{{}}, F.s_due({S0}), F.s_load({S0}), Fb.lane_row(Ff.e_o(e), Ff.e_v(e), {S0}, {lane}), no) : Dr.Row(Ff.e_o(e), Ff.e_v(e), 5n, M.Silicon{{}}, F.s_due({S0}), _)\n    Fb.lane_row(Ff.e_o(e), Ff.e_v(e), {S0}, {lane}))'
    LN2=f'({BR}, (Fb.lane_tall(Ff.e_o(e), Ff.e_v(e), {S0}, {lane}), (Inl{{no}}, Inl{{{{==}}}})))'
    Zu=Zt(**{hn:s2,'done':f'Con{{{i}n, F.z_done(z)}}'}); Zn=Zt(**{hn:s2})
    bh=lambda todo: f'half_{h}(e, z, rest, Dr.rear(F.s_due({S0})), {todo}, Inr{{none_rear(F.s_due({S0}), no)}}, '
    oth='east' if h=='west' else 'west'
    dz=f'M.doze(Nat.is_lt(F.s_nap({S0}), 60n), F.s_nap({S0}))'
    raw(f'''def up_{h}({pre}, +no: {{{m0} == 0n : Nat}}, +dz: Nat, +zz: {bz}False{{}} : Bool}}) -> Ff.Facts(e, {Zu}, rest):
  {fall(H,{ln:LN2,h:bh("rest")+f"A.le_refl(L.count({H}, {i}n)), {ff(h,H)})","ord":f"Fo.visit{i}(rest, F.z_done(z), {A16}, dz, {ff('ord',H)}, zz)"})}

def nap_{h}({pre}, +no: {{{m0} == 0n : Nat}}, +dz: Nat, +zz: {bz}True{{}} : Bool}}) -> Ff.Facts(e, {Zn}, M.swap(rest)):
  {fall(H,{ln:LN2,h:bh("M.swap(rest)")+f"(%Equal.sym(Nat, L.count(M.swap(rest), {i}n), L.count(rest, {i}n), Or.count_swap(rest, {i}n)) : T.Le(L.count({H}, {i}n), 1n+_){chr(10)}    A.le_refl(L.count({H}, {i}n))), {ff(h,H)})",oth:swaps(oth,i,Zn),"ord":f"Fo.nap{i}(rest, F.z_done(z), {A16}, dz, {ff('ord',H)}, zz)"})}

def empty_{h}({pre}, +no: {{{m0} == 0n : Nat}}, +dz: Nat, b: Bool, +zz: {bz}b : Bool}}) -> Ff.Holds(e, n, B.requeue(b, B.Belt{{M.Empty{{}}, M.one(), dz}}, {i}n, {W0})):
  match b:
    case False{{}}:
      ({Zu}, (rest, ({{==}}, (gear, (up_{h}({PA}, no, dz, zz), {fuel_up(j,"dz")})))))
    case True{{}}:
      ({Zn}, (M.swap(rest), ({{==}}, (gear, (nap_{h}({PA}, no, dz, zz), {fuel_nap(j,"dz")})))))

def bare_{h}(+e: Ff.Env, +z: F.Z, +rest: +List<Nat>) -> {{B.requeue(Nat.is_eq({dz}, 60n), B.Belt{{M.Empty{{}}, M.one(), {dz}}}, {i}n, {W0}) == B.settle({i}n, {ROLL("M.Empty{}",f"F.s_nap({S0})","Ff.plan(e)","Ff.e_k(e)",W0)}) : B.Work}}:
  {{==}}

def rolls_{h}({pre}, x: St.OneOf({{{m0} == 0n : Nat}}, T.Le(1n, {m0}))) -> Ff.Holds(e, n, B.settle({i}n, {ROLL(f"F.s_load({S0})",f"F.s_nap({S0})","Ff.plan(e)","Ff.e_k(e)",W0)})):
  match x:
    case Inl{{+no}}:
      %Equal.sym(M.Load, F.s_load({S0}), M.Empty{{}}, bare_row(Ff.e_o(e), Ff.e_v(e), 5n, M.Silicon{{}}, F.s_due({S0}), F.s_load({S0}), Fb.lane_row(Ff.e_o(e), Ff.e_v(e), {S0}, {lane}), no)) : Ff.Holds(e, n, B.settle({i}n, {ROLL("_",f"F.s_nap({S0})","Ff.plan(e)","Ff.e_k(e)",W0)}))
      %bare_{h}(e, z, rest) : Ff.Holds(e, n, _)
      empty_{h}({PA}, no, {dz}, Nat.is_eq({dz}, 60n), {{==}})
    case Inr{{+some}}:
      left_{h}({PA}, {ROLL(f"F.s_load({S0})",f"F.s_nap({S0})","Ff.plan(e)","Ff.e_k(e)",W0)},
        Dr.roll_is(~Here, ~h => n => w => Sold_{h}(h, n, w), ~h => site_{h}(h), ~+h => +n => +w => +i => sold_valves(Dr.many(F.s_due(F.z_{hn}(h_z(h)))), h, n, w, i), ~+h => +n => +w => +v => +i => l => pass_{h}(h, n, w, v, i, l), F.s_load({S0}), F.s_due({S0}), Ff.e_o(e), Ff.e_g(e), 43003360, Ff.e_v(e), 5n, 12n, Ff.gear_fast(e, gear), Ff.gear_wide(e, gear), {H0}, F.s_nap({S0}), {W0}, some,
          Fb.lane_row(Ff.e_o(e), Ff.e_v(e), {S0}, {lane}), Fb.lane_tall(Ff.e_o(e), Ff.e_v(e), {S0}, {lane}), (F.z_sold(z), (F.z_f1(z), (F.z_f2(z), ({{==}}, {{==}}))))))

def turn_{h}({pre}) -> Ff.Holds(e, n, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, {H}))):
  %Equal.sym(B.Work, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, {H})), B.settle({i}n, {ROLL(f"F.s_load({S0})",f"F.s_nap({S0})","Ff.plan(e)","Ff.e_k(e)",W0)}), seen_{h}(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest)) : Ff.Holds(e, n, _)
  rolls_{h}({PA}, some_or({m0}))
''')
for i,f,j,s in ((13,'n3',2,'slow'),(14,'n4',3,'slow')):
    H=f'Con{{{i}n, rest}}'; pre=PRE.replace('{H}',H); N_=f'F.z_{f}(z)'; W0='F.work_at(Ff.e_b(e), z, rest)'
    dz=f'M.doze(Nat.is_lt({N_}, 60n), {N_})'
    Zu=Zt(**{f:'dz','done':f'Con{{{i}n, F.z_done(z)}}'}); Zn=Zt(**{f:'dz'})
    raw(f'''# ---- The empty conveyor {i} ----

def seen_{i}(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>) ->
    {{Or.next(F.parts(t, l), k, F.work_at(b, z, {H})) == B.requeue(Nat.is_eq({dz}, 60n), B.Belt{{M.Empty{{}}, M.one(), {dz}}}, {i}n, F.work_at(b, z, rest)) : B.Work}}:
  {{==}}

def up_{i}({pre}, +dz: Nat, +zz: {{Nat.is_eq(dz, 60n) == False{{}} : Bool}}) -> Ff.Facts(e, {Zu}, rest):
  {fall(H,{"ord":f"Fo.visit{i}(rest, F.z_done(z), {A16}, dz, {ff('ord',H)}, zz)"})}

def nap_{i}({pre}, +dz: Nat, +zz: {{Nat.is_eq(dz, 60n) == True{{}} : Bool}}) -> Ff.Facts(e, {Zn}, M.swap(rest)):
  {fall(H,{"west":swaps("west",i,Zn),"east":swaps("east",i,Zn),"ord":f"Fo.nap{i}(rest, F.z_done(z), {A16}, dz, {ff('ord',H)}, zz)"})}

def empty_{i}({pre}, +dz: Nat, b: Bool, +zz: {{Nat.is_eq(dz, 60n) == b : Bool}}) -> Ff.Holds(e, n, B.requeue(b, B.Belt{{M.Empty{{}}, M.one(), dz}}, {i}n, {W0})):
  match b:
    case False{{}}:
      ({Zu}, (rest, ({{==}}, (gear, (up_{i}({PA}, dz, zz), {fuel_up(j,"dz")})))))
    case True{{}}:
      ({Zn}, (M.swap(rest), ({{==}}, (gear, (nap_{i}({PA}, dz, zz), {fuel_nap(j,"dz")})))))

def turn_{i}({pre}) -> Ff.Holds(e, n, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, {H}))):
  %Equal.sym(B.Work, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, {H})), B.requeue(Nat.is_eq({dz}, 60n), B.Belt{{M.Empty{{}}, M.one(), {dz}}}, {i}n, {W0}), seen_{i}(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest)) : Ff.Holds(e, n, _)
  empty_{i}({PA}, {dz}, Nat.is_eq({dz}, 60n), {{==}})
''')
for i in (15,16):
    H=f'Con{{{i}n, rest}}'; pre=PRE.replace('{H}',H); Zu=Zt(done=f'Con{{{i}n, F.z_done(z)}}')
    raw(f'''def turn_{i}({pre}) -> Ff.Holds(e, n, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, {H}))):
  ({Zu}, (rest, ({{==}}, (gear, ({fall(H,{"ord":f"Fo.visit{i}(rest, F.z_done(z), {A16}, {ff('ord',H)})"})}, {fuel_same()})))))''')
s=''.join(OUT)
s=s.replace('# ---- Belt 8 ----','''def none_rear(d: Dr.Due, +h: {Dr.many(d) == 0n : Nat}) -> {Dr.rear(d) == 0n : Nat}:
  match d:
    case Dr.D0{}:
      {==}
    case Dr.D1{a}:
      Empty.absurd({a == 0n : Nat}, A.false_true(A.le_of_eq(1n, 0n, h)))
    case Dr.D2{a, b}:
      Empty.absurd({b == 0n : Nat}, A.false_true(A.le_of_eq(2n, 0n, h)))
    case Dr.D3{a, b, c}:
      Empty.absurd({c == 0n : Nat}, A.false_true(A.le_of_eq(3n, 0n, h)))

# ---- Belt 8 ----''')
open(D_+'FourRoll.bend','w').write(s)
