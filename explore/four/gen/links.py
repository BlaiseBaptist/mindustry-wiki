import sys; sys.path.insert(0,'/root/w/gen')
from supply import *
OUT.clear()
raw(head([('FourEnds','Fe')])+'''# A visit of an outside phase conveyor keeps the facts of FourFacts.bend: it waits on
# one tick, and on the next it sends an ore over its link, or it has none, or its
# end is full.

def turns(b: F.Beat) -> Nat:
  match b:
    case F.Cold{}:
      0n
    case F.Rest{}:
      1n
    case F.Go{}:
      2n

def turns_go(b: F.Beat) -> {Nat.add(F.count_of(b), M.ones(F.had_of(b) && (True{} && F.had_of(b)))) == turns(b) : Nat}:
  match b:
    case F.Cold{}:
      {==}
    case F.Rest{}:
      {==}
    case F.Go{}:
      {==}

def turns_is(+s: Bool, +b: F.Beat, +warm: Bool, +e: {s == False{} : Bool}, +w: {warm == F.had_of(b) : Bool}) -> {Nat.add(F.count_of(F.now_of(s, b)), M.ones(warm && (True{} && F.had_of(F.now_of(s, b))))) == turns(b) : Nat}:
  %Equal.sym(Bool, s, False{}, e) : {Nat.add(F.count_of(F.now_of(_, b)), M.ones(warm && (True{} && F.had_of(F.now_of(_, b))))) == turns(b) : Nat}
  %Equal.sym(Bool, warm, F.had_of(b), w) : {Nat.add(F.count_of(b), M.ones(_ && (True{} && F.had_of(b)))) == turns(b) : Nat}
  turns_go(b)

def unseen(s: Bool, +h: {M.ones(s) == 0n : Nat}) -> {s == False{} : Bool}:
  match s:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(A.le_of_eq(1n, 0n, h)))

def now_is(+c: Nat, +k: Nat, +now: Bool, +ec: {c == k : Nat}, +en: {now == Nat.is_le(2n, c) : Bool}) -> {now == Nat.is_le(2n, k) : Bool}:
  %ec : {now == Nat.is_le(2n, _) : Bool}
  en

# Not on the tick it sends.
def Waits(b: F.Beat) -> Data:
  match b:
    case F.Go{}:
      Empty
    case o:
      Unit
''')
lemma('stay_or','x p: Nat',[('c','St.OneOf(T.Le(x, 9n), T.Le(10n, x))'),('h','T.Le(10n, p)')],'St.OneOf(T.Le(x, 9n), M.Both(T.Le(10n, x), T.Le(10n, p)))')
lemma('none_or','x p: Nat',[('h','{x == 0n : Nat}')],'St.OneOf(T.Le(x, 9n), M.Both(T.Le(10n, x), T.Le(10n, p)))')
for o in ('coal','sand'):
    O=o.capitalize(); V='s p x r d: Nat; fp fx: Bool; b0 rr rf n: Nat'
    lemma(f'{o}_send',V,[('h',f'Su.{O}(F.Go{{}}, s, p, n, r, d, fp, fx, b0, rr, rf)'),('u','{n == 1n+x : Nat}'),('e','T.Le(1n+p, 10n)')],f'Su.{O}(F.Go{{}}, s, 1n+p, x, r, d, fp, True{{}}, b0, rr, rf)')
    lemma(f'{o}_less','s p x r n: Nat',[('u','{n == 1n+x : Nat}')],f'T.Le(Su.{o}_all(s, 1n+p, x, r), Su.{o}_all(s, p, n, r))')
    W='s, p, x, r, d, fp, fx, b0, rr, rf'
    raw(f'''def {o}_wait(b: F.Beat, +q: Waits(b), +s: Nat, +p: Nat, +x: Nat, +r: Nat, +d: Nat, +fp: Bool, +fx: Bool, +b0: Nat, +rr: Nat, +rf: Nat, +h: Su.{O}(b, {W})) -> Su.{O}(b, s, p, x, r, d, fp, True{{}}, b0, rr, rf):
  match b:
    case F.Cold{{}}:
      Su.{o}_wait_cold({W}, h)
    case F.Rest{{}}:
      Su.{o}_wait_rest({W}, h)
    case F.Go{{}}:
      Empty.absurd(Su.{O}(F.Go{{}}, s, p, x, r, d, fp, True{{}}, b0, rr, rf), q)''')
# in every fact below the beat is c, and c == e_b(e)
for o,Oc,i,t,seat,srcw in (('coal','En.Coal{}',11,'x',6,'p'),('sand','En.Sand{}',12,'y',7,'q')):
    O=o.capitalize(); fld,pp,xx,bb=oreargs(o); H=f'Con{{{i}n, rest}}'; K=f'F.z_{t}(z)'; E_=f'F.z_{pp}(z)'
    pre=PRE.replace('{H}',H); to=i-7
    CNT=lambda s,b,k: f'Nat.add(F.count_of(F.now_of({s}, {b})), M.ones(B.warm_of({k}) && (True{{}} && F.had_of(F.now_of({s}, {b})))))'
    links=lambda N,ps,k,w: f'Li.links(Nat.is_le(2n, {N}), {Oc}, F.k_n({K}), F.k_take({K}), F.k_turn({K}), {N}, {ps}, {k}, {i}n, {to}n, Game.North{{}}, {w})'
    c0,c1=CA('z'),SA('z')
    W0='F.work_at(Ff.e_b(e), z, rest)'
    fa=f'Ff.{fld}(z), F.k_n({E_}), F.k_n({K}), Ff.lefts(z), Ff.dids(z), F.k_seen({E_}), F.k_seen({K}), Ff.e_{bb}b(e), Ff.e_{bb}r(e), Ff.e_{bb}f(e)'
    Z0=Zt(**{t:f'F.Tank{{F.k_n({K}), tk, F.k_turn({K}), True{{}}}}','done':f'Con{{{i}n, F.z_done(z)}}'})
    gob=lambda x,p,q: f'Su.{O}(_, Ff.{fld}(z), {p}, {x}, Ff.lefts(z), Ff.dids(z), F.k_seen({E_}), {q}, Ff.e_{bb}b(e), Ff.e_{bb}r(e), Ff.e_{bb}f(e))'
    atgo=f'(%eb : {gob(f"F.k_n({K})",f"F.k_n({E_})",f"F.k_seen({K})")}\n    {ff(o,H)})'
    back=lambda x,p,body: f'(%Equal.sym(F.Beat, Ff.e_b(e), F.Go{{}}, eb) : {gob(x,p,"True{}")}\n    {body})'
    n1=f'F.k_n({E_})'
    nall=f'Su.{o}_all(Ff.{fld}(z), 1n+{n1}, j, Ff.lefts(z))'
    less=f'{o}_less(Ff.{fld}(z), {n1}, j, Ff.lefts(z), F.k_n({K}), ne)'
    st=f'Su.stall_less(Ff.seens(z), Ff.dids(z), {c0}, {c1}, {nall if o=="coal" else c0}, {nall if o=="sand" else c1}, {ff("stall",H)}, {less if o=="coal" else f"A.le_refl({c0})"}, {less if o=="sand" else f"A.le_refl({c1})"})'
    ov={o:back('j',f'1n+{n1}',f'{o}_send(Ff.{fld}(z), {n1}, j, Ff.lefts(z), Ff.dids(z), F.k_seen({E_}), F.k_seen({K}), Ff.e_{bb}b(e), Ff.e_{bb}r(e), Ff.e_{bb}f(e), F.k_n({K}), {atgo}, ne, le)'),'stall':st,'ord':ordv(i,H)}
    if o=='coal': ov['early']=f'Su.early_less(Ff.e_b(e), {c0}, {nall}, {ff("early",H)}, {less})'
    Z1=Zt(**{t:f'F.Tank{{j, tk, F.k_turn({K}), True{{}}}}',pp:f'Fm.up({E_})','f1':'g1','f2':'g2','done':f'Con{{{i}n, F.z_done(z)}}'})
    STK=lambda n_,tk,c: f'En.stock({Oc}, {n_}, {tk}, F.k_turn({K}), {c}, True{{}})'
    VW=lambda b:f'F.work_at({b}, F.set_tail({Oc}, Fm.up(F.tail({Oc}, z)), F.with_flips(g1, g2, z)), rest)'
    gmot=lambda w:f'Ff.Holds(e, n, B.settle({i}n, {w}))'
    hold=lambda Z_,f: f'({Z_}, (rest, ((%Equal.sym(F.Beat, Ff.e_b(e), {{B}}, eb) : {{B.settle({i}n, {{R}}) == F.work_at(_, {Z_}, rest) : B.Work}}\n        {{==}}), (gear, ({f}, {fuel_same()})))))'
    def hd(Z_,f,Bt,R): return f'({Z_}, (rest, ((%Equal.sym(F.Beat, Ff.e_b(e), {Bt}, eb) : {{B.settle({i}n, {R}) == F.work_at(_, {Z_}, rest) : B.Work}}\n        {{==}}), (gear, ({f}, {fuel_same()})))))'
    LV=lambda now,c,w: f'Li.links({now}, {Oc}, F.k_n({K}), F.k_take({K}), F.k_turn({K}), {c}, Ff.plan(e), Ff.e_k(e), {i}n, {to}n, Game.North{{}}, {w})'
    NOW=lambda B_,N,T: f'%Equal.sym(Bool, now, {T}, (%ec : {{now == {T} : Bool}}\n        en)) : '
    def opens(B_,N,T): return f"""      %Equal.sym(Bool, now, {T}, now_is(c, {N}, now, ec, en)) : {gmot(LV('_','c',f'F.work_at(F.{B_}{{}}, z, rest)'))}
      %Equal.sym(Nat, c, {N}, ec) : {gmot(LV(T,'_',f'F.work_at(F.{B_}{{}}, z, rest)'))}
"""
    raw(f'''# ---- The outside conveyor of {o} ----

def seen_{t}(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>) ->
    {{Or.next(F.parts(t, l), k, F.work_at(b, z, {H})) == B.settle({i}n, {links(CNT(f"F.k_seen({K})","b","k"),"F.parts(t, l)","k","F.work_at(b, z, rest)")}) : B.Work}}:
  {{==}}

def new_{t}({pre}) -> {{F.k_seen({K}) == False{{}} : Bool}}:
  unseen(F.k_seen({K}), Fo.new{i}(rest, F.z_done(z), {ordargs("z")}, {ff("ord",H)}))

def waited_{t}({pre}, +tk: M.Item, +q: Waits(Ff.e_b(e))) -> Ff.Facts(e, {Z0}, rest):
  {fall(H,{o:f'{o}_wait(Ff.e_b(e), q, {fa}, {ff(o,H)})',"ord":ordv(i,H)})}

def held_{t}({pre}, +tk: M.Item, +eb: {{Ff.e_b(e) == F.Go{{}} : F.Beat}}, +why: St.OneOf(T.Le(F.k_n({K}), 9n), M.Both(T.Le(10n, F.k_n({K})), T.Le(10n, {n1})))) -> Ff.Facts(e, {Z0}, rest):
  {fall(H,{o:back(f"F.k_n({K})",n1,f"Su.{o}_stay({fa}, (%new_{t}({PA}) : Su.{O}(F.Go{{}}, Ff.{fld}(z), {n1}, F.k_n({K}), Ff.lefts(z), Ff.dids(z), F.k_seen({E_}), _, Ff.e_{bb}b(e), Ff.e_{bb}r(e), Ff.e_{bb}f(e)){chr(10)}    {atgo}), why)"),"ord":ordv(i,H)})}

def sent_{t}({pre}, +tk: M.Item, +j: Nat, +g1: B.Sides, +g2: B.Sides, +eb: {{Ff.e_b(e) == F.Go{{}} : F.Beat}}, +ne: {{F.k_n({K}) == 1n+j : Nat}}, +le: T.Le(1n+{n1}, 10n)) -> Ff.Facts(e, {Z1}, rest):
  {fall(H,ov)}

def why_{t}(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, x: ({{F.k_n({K}) == 0n : Nat}} | {{Mo.any(Fm.link_door(t, l, {Oc}), F.cells(b, z), En.item({Oc})) == False{{}} : Bool}})) -> St.OneOf(T.Le(F.k_n({K}), 9n), M.Both(T.Le(10n, F.k_n({K})), T.Le(10n, {n1}))):
  match x:
    case Inl{{+h}}:
      none_or(F.k_n({K}), {n1}, h)
    case Inr{{+no}}:
      stay_or(F.k_n({K}), {n1}, Fe.cut9(F.k_n({K})), Fm.link_full({Oc}, t, l, b, z, no))

def put_{t}({pre}, +tk: M.Item, +j: Nat, +eb: {{Ff.e_b(e) == F.Go{{}} : F.Beat}}, +ne: {{F.k_n({K}) == 1n+j : Nat}}, +v: B.Work, x: Fm.TailIn({Oc}, F.Go{{}}, z, rest, v)) -> {gmot(f"B.Moved{{{STK('j','tk','0n')}, v}}")}:
  (+g1, (+g2, (+le, ev))) = x
  %Equal.sym(B.Work, v, {VW("F.Go{}")}, ev) : {gmot(f"B.Moved{{{STK('j','tk','0n')}, _}}")}
  {hd(Z1,f"sent_{t}({PA}, tk, j, g1, g2, eb, ne, le)","F.Go{}",f"B.Moved{{{STK('j','tk','0n')}, {VW('F.Go{}')}}}")}

def sends_{t}({pre}, +eb: {{Ff.e_b(e) == F.Go{{}} : F.Beat}}, +r: B.Moved, x: Li.Sends({Oc}, F.k_n({K}), 0n, F.k_turn({K}), Ff.plan(e), Ff.e_k(e), {i}n, {to}n, Game.North{{}}, F.work_at(F.Go{{}}, z, rest), r)) -> {gmot("r")}:
  (+tk, y) = x
  sent_or_{t}({PA}, eb, r, tk, y)

def beat_{t}({pre}, b: F.Beat, +eb: {{Ff.e_b(e) == b : F.Beat}}, +c: Nat, +now: Bool, +ec: {{c == turns(b) : Nat}}, +en: {{now == Nat.is_le(2n, c) : Bool}}) -> {gmot(LV("now","c","F.work_at(b, z, rest)"))}:
  match b:
''')
    x=OUT.pop()
    a=x.index(f'def sends_{t}('); 
    R0=f"B.Moved{{{STK(f'F.k_n({K})','tk','0n')}, F.work_at(F.Go{{}}, z, rest)}}"; R1=f"B.Moved{{{STK('j','tk','0n')}, v}}"
    LD=f'Li.door(Ff.plan(e), {i}n, {to}n, Game.North{{}}, {Oc})'
    x=x[:a]+f'''def sent_or_{t}({pre}, +eb: {{Ff.e_b(e) == F.Go{{}} : F.Beat}}, +r: B.Moved, +tk: M.Item, x: (
    ({{r == {R0} : B.Moved}} & ({{F.k_n({K}) == 0n : Nat}} | {{Mo.any({LD}, F.cells(F.Go{{}}, z), En.item({Oc})) == False{{}} : Bool}})) |
      (&j:Nat -> &v:B.Work -> ({{F.k_n({K}) == 1n+j : Nat}} & ({{r == {R1} : B.Moved}} & Mo.Landing(Ff.plan(e), Ff.e_k(e), En.item({Oc}), {LD}, F.work_at(F.Go{{}}, z, rest), v)))))) -> {gmot("r")}:
  match x:
    case Inl{{y}}:
      (+a, no) = y
      %Equal.sym(B.Moved, r, {R0}, a) : {gmot("_")}
      {hd(Z0,f"held_{t}({PA}, tk, eb, why_{t}(Ff.e_t(e), Ff.e_l(e), F.Go{{}}, z, no))","F.Go{}",R0)}
    case Inr{{y}}:
      (+j, (+v, (+ne, (+a, land)))) = y
      %Equal.sym(B.Moved, r, {R1}, a) : {gmot("_")}
      put_{t}({PA}, tk, j, eb, ne, v, Fm.link_lands({Oc}, Ff.e_t(e), Ff.e_l(e), F.Go{{}}, z, rest, Ff.e_k(e), v, land))

'''+x[a:].rstrip('\n')+'\n'
    for b,N in (('Cold','0n'),('Rest','1n')):
        R=f"B.Moved{{{STK(f'F.k_n({K})',f'F.k_take({K})',N)}, F.work_at(F.{b}{{}}, z, rest)}}"
        lk=f'Li.links(False{{}}, {Oc}, F.k_n({K}), F.k_take({K}), F.k_turn({K}), {N}, Ff.plan(e), Ff.e_k(e), {i}n, {to}n, Game.North{{}}, F.work_at(F.{b}{{}}, z, rest))'
        x+=f'''    case F.{b}{{}}:
{opens(b,N,'False{}')}      %Equal.sym(B.Moved, {lk}, {R}, Li.waits({Oc}, F.k_n({K}), F.k_take({K}), F.k_turn({K}), {N}, Ff.plan(e), Ff.e_k(e), {i}n, {to}n, Game.North{{}}, F.work_at(F.{b}{{}}, z, rest))) : {gmot("_")}
      {hd(Z0.replace("tk,",f"F.k_take({K}),"),f"waited_{t}({PA}, F.k_take({K}), (%Equal.sym(F.Beat, Ff.e_b(e), F.{b}{{}}, eb) : Waits(_){chr(10)}        Unit{{}}))",f"F.{b}{{}}",R)}
'''
    lk=f'Li.links(True{{}}, {Oc}, F.k_n({K}), F.k_take({K}), F.k_turn({K}), 2n, Ff.plan(e), Ff.e_k(e), {i}n, {to}n, Game.North{{}}, F.work_at(F.Go{{}}, z, rest))'
    TN=CNT(f"F.k_seen({K})","Ff.e_b(e)","Ff.e_k(e)")
    x+=f'''    case F.Go{{}}:
{opens('Go','2n','True{}')}      sends_{t}({PA}, eb, {lk}, Li.sends_is({Oc}, F.k_n({K}), F.k_take({K}), F.k_turn({K}), 2n, Ff.plan(e), Ff.e_k(e), {i}n, {to}n, Game.North{{}}, F.work_at(F.Go{{}}, z, rest), F.valves(Ff.e_t(e), Ff.e_l(e), F.Go{{}}, z)))

def turn_{t}({pre}) -> Ff.Holds(e, n, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, {H}))):
  %Equal.sym(B.Work, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, {H})), B.settle({i}n, {links(TN,"Ff.plan(e)","Ff.e_k(e)",W0)}), seen_{t}(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest)) : Ff.Holds(e, n, _)
  beat_{t}({PA}, Ff.e_b(e), {{==}}, {TN}, Nat.is_le(2n, {TN}), turns_is(F.k_seen({K}), Ff.e_b(e), B.warm_of(Ff.e_k(e)), new_{t}({PA}), Ff.gear_warm(e, gear)), {{==}})

'''
    OUT.append(x)
open(D_+'FourLinks.bend','w').write(''.join(OUT))
