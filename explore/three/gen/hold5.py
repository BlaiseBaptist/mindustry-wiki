#!/usr/bin/env python3
"""Writes model/FiveHold.bend: every kind of visit keeps the facts of FiveFacts.bend, in terms of the core of the state."""
from facts5 import F_,N,AT,PLACES,P
out=[];w=out.append
C=lambda **k:'Ff.Core{'+', '.join(k.get(a,a) for a in N)+'}'
VARS=', '.join(f'+{a}: {t}' for a,t in F_)
ARGS=', '.join(N)
CNT=lambda d,i:f'L.count({d}, {i}n)'
def sn(todo,done='done',over={},v={}):
    return 'Sa.Sn{'+', '.join([over.get(a,a) for a in N[:18]]+[v.get(x,CNT(done,AT[x])) for x in P]+[v.get('t'+x,CNT(todo,i)) for x,i in (('c',6),('j',15),('i',16))])+'}'
HS='Ff.e_t(e), Ff.e_fire(e), Ff.e_phi(e), Ff.e_q(e)'
SF=lambda s:f'Sa.Facts({HS}, {s})'
w('''import Base
import ./Arith.bend as A
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./FiveFacts.bend as Ff
import ./FiveLanes.bend as Fl
import ./FiveMoves.bend as Fm
import ./FiveOpen.bend as Op
import ./FiveOrder.bend as Od
import ./FiveShip.bend as Sh
import ./FiveSilica.bend as Sa
import ./FiveSilicaMore.bend as Sm
import ./FiveState.bend as F
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./Stock.bend as St
import ./Timing.bend as T

# Every kind of visit keeps the facts of FiveFacts.bend: the order, the silicon,
# the coal belt, and what is left of the updates. In terms of the core of the state.
# Written by explore/three/gen/hold5.py.

# ---- What the order says of one block ----

def one_zero(b: Bool, +s: Nat, +x: Nat, +y: Nat, +h: {Nat.add(s, Nat.add(Nat.add(M.ones(b), x), y)) == 1n : Nat}) -> Od.At(b, s, 0n):
  match b:
    case False{}:
      Unit{}
    case True{}:
      A.le_zero(s, T.lin(T.Claim{T.V{0n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}, T.K{1n}}], [s, x, y], (A.le_of_eq(Nat.add(s, Nat.add(Nat.add(1n, x), y)), 1n, h), Unit{}), {==}))

# Who is listed is awake.
def awake(ps: +List<Od.Place>, +i: Nat, +rest: +List<Nat>, +done: +List<Nat>, h: Od.Ord(ps, Con{i, rest}, done)) -> Od.Slept(ps, i, 0n):
  match ps:
    case Nil{}:
      Unit{}
    case Con{Od.Place{+j, +s}, r}:
      (e, t) = h
      (one_zero(Nat.is_eq(i, j), s, L.count(rest, j), L.count(done, j), e), awake(r, i, rest, done, t))

def one_most(b: Bool, +i: Nat, +j: Nat, +s: Nat, +todo: +List<Nat>, +done: +List<Nat>, +e: {Nat.is_eq(i, j) == b : Bool}, +h: {Nat.add(s, Nat.add(L.count(todo, j), L.count(done, j))) == 1n : Nat}, +l: {(b || False{}) == True{} : Bool}) -> T.Le(Nat.add(L.count(todo, i), L.count(done, i)), 1n):
  match b:
    case False{}:
      Empty.absurd(T.Le(Nat.add(L.count(todo, i), L.count(done, i)), 1n), A.false_true(l))
    case True{}:
      %Equal.sym(Nat, i, j, A.eq_of_is_eq(i, j, e)) : T.Le(Nat.add(L.count(todo, _), L.count(done, _)), 1n)
      A.le_trans(Nat.add(L.count(todo, j), L.count(done, j)), Nat.add(s, Nat.add(L.count(todo, j), L.count(done, j))), 1n, A.le_add_l(s, Nat.add(L.count(todo, j), L.count(done, j))), A.le_of_eq(Nat.add(s, Nat.add(L.count(todo, j), L.count(done, j))), 1n, h))

def most_or(b: Bool, +i: Nat, +j: Nat, +s: Nat, +todo: +List<Nat>, +done: +List<Nat>, +e: {Nat.is_eq(i, j) == b : Bool}, +h: {Nat.add(s, Nat.add(L.count(todo, j), L.count(done, j))) == 1n : Nat}, +c: Bool, +l: {(b || c) == True{} : Bool}, more: {c == True{} : Bool} -> T.Le(Nat.add(L.count(todo, i), L.count(done, i)), 1n)) -> T.Le(Nat.add(L.count(todo, i), L.count(done, i)), 1n):
  match b:
    case False{}:
      more(l)
    case True{}:
      one_most(True{}, i, j, s, todo, done, e, h, {==})

# A block of the print is once in the lists at most.
def most(ps: +List<Od.Place>, +i: Nat, +todo: +List<Nat>, +done: +List<Nat>, h: Od.Ord(ps, todo, done), +l: M.Yes(Od.listed(ps, i))) -> T.Le(Nat.add(L.count(todo, i), L.count(done, i)), 1n):
  match ps:
    case Nil{}:
      Empty.absurd(T.Le(Nat.add(L.count(todo, i), L.count(done, i)), 1n), A.false_true(l))
    case Con{Od.Place{+j, +s}, +r}:
      (+e, t) = h
      most_or(Nat.is_eq(i, j), i, j, s, todo, done, {==}, e, Od.listed(r, i), l, m => most(r, i, todo, done, t, m))

def most_todo(+a: Nat, +b: Nat, +h: T.Le(Nat.add(a, b), 1n)) -> T.Le(a, 1n):
  A.le_trans(a, Nat.add(a, b), 1n, A.le_add_r(a, b), h)

def most_done(+a: Nat, +b: Nat, +h: T.Le(Nat.add(a, b), 1n)) -> T.Le(b, 1n):
  A.le_trans(b, Nat.add(a, b), 1n, A.le_add_l(a, b), h)

def self_eq(n: Nat) -> {Nat.is_eq(n, n) == True{} : Bool}:
  match n:
    case 0n:
      {==}
    case 1n+m:
      self_eq(m)

def fresh_of(+b: Bool, +x: Nat, +y: Nat, +e: {b == True{} : Bool}, +h: T.Le(Nat.add(Nat.add(M.ones(b), x), y), 1n)) -> {y == 0n : Nat}:
  A.le_zero(y, T.lin(T.Claim{T.V{1n}, T.K{0n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.K{1n}}], [x, y], ((%e : T.Le(Nat.add(Nat.add(M.ones(_), x), y), 1n)
    h), Unit{}), {==}))

# Who is listed wasn't visited.
def fresh(+ps: +List<Od.Place>, +i: Nat, +rest: +List<Nat>, +done: +List<Nat>, +h: Od.Ord(ps, Con{i, rest}, done), +l: M.Yes(Od.listed(ps, i))) -> {L.count(done, i) == 0n : Nat}:
  fresh_of(Nat.is_eq(i, i), L.count(rest, i), L.count(done, i), self_eq(i), most(ps, i, Con{i, rest}, done, h, l))

# ---- The order after a visit ----

def Listed(+ps: +List<Od.Place>, +todo: +List<Nat>, +done: +List<Nat>) -> Data:
  M.Both(Od.Ord(ps, todo, done), Od.Only(ps, todo))

def plain(+ps: +List<Od.Place>, +i: Nat, +rest: +List<Nat>, +done: +List<Nat>, +h: Od.Ord(ps, Con{i, rest}, done), +o: Od.Only(ps, Con{i, rest})) -> Listed(ps, rest, Con{i, done}):
  (Od.ord_on(ps, i, rest, done, h), M.snd(M.Yes(Od.listed(ps, i)), Od.Only(ps, rest), o))

# A visited belt sleeps now (off) or is awake.
def belt(off: Bool, +ps: +List<Od.Place>, +i: Nat, +rest: +List<Nat>, +done: +List<Nat>, +h: Od.Ord(ps, Con{i, rest}, done), +o: Od.Only(ps, Con{i, rest})) -> Listed(Od.put(ps, i, M.ones(off)), Sh.todo_of(off, rest), Sh.done_of(off, i, done)):
  match off:
    case True{}:
      (Od.ord_off(ps, i, rest, done, h), Od.only_put(M.swap(rest), ps, i, 1n, Od.only_swap(rest, ps, M.snd(M.Yes(Od.listed(ps, i)), Od.Only(ps, rest), o))))
    case False{}:
      (Od.ord_wake(False{}, ps, i, rest, Con{i, done}, awake(ps, i, rest, done, h), Od.ord_on(ps, i, rest, done, h)), Od.only_put(rest, ps, i, 0n, M.snd(M.Yes(Od.listed(ps, i)), Od.Only(ps, rest), o)))

# A visited block puts items on belt j.
def woken(+b: Bool, +ps: +List<Od.Place>, +i: Nat, +j: Nat, +rest: +List<Nat>, +done: +List<Nat>, +h: Od.Ord(ps, Con{i, rest}, done), +o: Od.Only(ps, Con{i, rest}), +a: Od.Slept(ps, j, M.ones(b)), +l: M.Yes(Od.listed(ps, j))) -> Listed(Od.put(ps, j, 0n), M.wake(b, j, rest), Con{i, done}):
  (Od.ord_wake(b, ps, j, rest, Con{i, done}, a, Od.ord_on(ps, i, rest, done, h)), Od.only_put(M.wake(b, j, rest), ps, j, 0n, Od.only_wake(b, ps, j, rest, M.snd(M.Yes(Od.listed(ps, i)), Od.Only(ps, rest), o), l)))

# ---- The lists' counts ----

def count_woke(b: Bool, +j: Nat, +rest: +List<Nat>, +k: Nat) -> T.Le(L.count(rest, k), L.count(M.wake(b, j, rest), k)):
  match b:
    case False{}:
      A.le_refl(L.count(rest, k))
    case True{}:
      %Equal.sym(Nat, L.count(List.append(&2, Nat, rest, [j]), k), Nat.add(M.ones(Nat.is_eq(j, k)), L.count(rest, k)), Od.count_end(rest, j, k)) : T.Le(L.count(rest, k), _)
      A.le_add_l(M.ones(Nat.is_eq(j, k)), L.count(rest, k))

def count_off(b: Bool, +rest: +List<Nat>, +k: Nat) -> T.Le(L.count(rest, k), L.count(Sh.todo_of(b, rest), k)):
  match b:
    case False{}:
      A.le_refl(L.count(rest, k))
    case True{}:
      %Equal.sym(Nat, L.count(M.swap(rest), k), L.count(rest, k), Or.count_swap(rest, k)) : T.Le(L.count(rest, k), _)
      A.le_refl(L.count(rest, k))

def done_off(b: Bool, +i: Nat, +done: +List<Nat>, +k: Nat, +e: {Nat.is_eq(i, k) == False{} : Bool}) -> {L.count(Sh.done_of(b, i, done), k) == L.count(done, k) : Nat}:
  match b:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Bool, Nat.is_eq(i, k), False{}, e) : {Nat.add(M.ones(_), L.count(done, k)) == L.count(done, k) : Nat}
      {==}

def known_off(b: Bool, +i: Nat, +done: +List<Nat>, +e: M.Yes(Od.listed(Ff.names(), i)), +h: Od.Only(Ff.names(), done)) -> Od.Only(Ff.names(), Sh.done_of(b, i, done)):
  match b:
    case True{}:
      h
    case False{}:
      (e, h)

def late_up(+s: F.Strip, +n: Nat, +m: Nat, +le: T.Le(n, m), h: Ff.Late(s, n)) -> Ff.Late(s, m):
  match h:
    case Inl{a}:
      Inl{A.le_trans(1n, n, m, a, le)}
    case Inr{b}:
      Inr{b}

def len_off(b: Bool, +rest: +List<Nat>) -> {M.len(Sh.todo_of(b, rest)) == M.len(rest) : Nat}:
  match b:
    case True{}:
      Od.len_swap(rest)
    case False{}:
      {==}

def ones_most(b: Bool) -> T.Le(M.ones(b), 1n):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}
''')
# silicon: relist
SV=[(a,t) for a,t in F_[:18]]+[(f'v{x}','Nat') for x in P]
SN0=[a for a,_ in SV]
def Sn(tc,tj,ti,**k): return 'Sa.Sn{'+', '.join([k.get(a,a) for a in SN0]+[tc,tj,ti])+'}'
w(f'''
# ---- The silicon when the lists get longer ----

def relist(+e: Ff.Env, {", ".join(f"+{a}: {t}" for a,t in SV)}, +tc: Nat, +tj: Nat, +ti: Nat, +t1: Nat, +t2: Nat, +t3: Nat, +c1: T.Le(tc, t1), +c2: T.Le(tj, t2), +c3: T.Le(ti, t3), +h: {SF(Sn('tc','tj','ti'))}) -> {SF(Sn('t1','t2','t3'))}:
  Sm.list_i({HS}, {", ".join(SN0)}, t1, t2, ti, t3, c3, Sm.list_j({HS}, {", ".join(SN0)}, t1, tj, ti, t2, c2, Sm.list_c({HS}, {", ".join(SN0)}, tc, tj, ti, t1, c1, h)))
''')
FA=lambda c,d,t:f'Ff.Facts(e, {c}, {d}, {t})'
def law(name,doc,i,hyps,new,done1,todo1,ord_,sil,kay='ka',arms='ar',ys=None,k0={},lq=None,kn=None):
    """ord_: term for Listed; sil: term for Sa.Facts(sn(new)); """
    hs=''.join(f', +{a}: {t}' for a,t in hyps)
    ps=f'Ff.places({C(**k0)})'
    tod=f'Con{{{i}n, rest}}' if isinstance(i,int) else f'Con{{{i}, rest}}'
    c0=C(**k0); c1=C(**{**k0,**new})
    H=[('od',f'Od.Ord({ps}, {tod}, done)'),('on',f'Od.Only({ps}, {tod})'),('hsi',SF(f'Ff.sn({c0}, done, {tod})')),('ka',f'Ff.Kay(Ff.e_d(e), sk)'),('ar',f'Ff.Arms({k0.get("u","u")}, {k0.get("v","v")})'),('yq',f'{{M.ones(ys) == {CNT("done",14)} : Nat}}'),('lq',f'Ff.Late(sk, L.count({tod}, 13n))'),('kn','Od.Only(Ff.names(), done)')]
    w(f'\ndef {name}_in(+e: Ff.Env, {VARS}, +done: +List<Nat>, +rest: +List<Nat>{hs}, '+', '.join(f'+{a}: {t}' for a,t in H)+f') -> {FA(c1,done1,todo1)}:\n')
    w(f'  +lo = {{{ord_} : Listed(Ff.places({c1}), {todo1}, {done1})}}\n')
    w(f'  (M.fst(Od.Ord(Ff.places({c1}), {todo1}, {done1}), Od.Only(Ff.places({c1}), {todo1}), lo), (M.snd(Od.Ord(Ff.places({c1}), {todo1}, {done1}), Od.Only(Ff.places({c1}), {todo1}), lo), ({sil}, ({kay}, ({arms}, ({ys or "yq"}, ({lq or "lq"}, {kn or "({==}, kn)"})))))))\n')
    w(f'\n# {doc}\nlaw {name}:\n  for +e: Ff.Env\n'+''.join(f'  for +{a}: {t}\n' for a,t in F_)+'  for +done: +List<Nat>\n  for +rest: +List<Nat>\n'+''.join(f'  for +{a}: {t}\n' for a,t in hyps)+f'  for h: {FA(c0,"done",tod)}\n  {FA(c1,done1,todo1)}\n')
    hn=''.join(', '+a for a,_ in hyps)
    w(f'\ndef {name}(e, {ARGS}, done, rest{hn}, h):\n  (+od, h1) = h\n  (+on, h2) = h1\n  (+hsi, h3) = h2\n  (+ka, h4) = h3\n  (+ar, h5) = h4\n  (+yq, h6) = h5\n  (+lq, kn) = h6\n  {name}_in(e, {ARGS}, done, rest{hn}, od, on, hsi, ka, ar, yq, lq, kn)\n')
w('\n# ---- Visits that touch no silicon ----\n')
PS=lambda **k:f'Ff.places({C(**k)})'
# plain visits, i concrete, core unchanged except given
for name,i,new,extra,doc in (('hold_end',12,{},[], 'The phase end.'),('hold_out19',19,{},[],'A way out.'),('hold_out20',20,{},[],'A way out.'),('hold_out21',21,{},[],'A way out.'),
      ('hold_six',2,{'u':'u1'},[('ar1','Ff.Arms(u1, v)')],'The unloader 6, but for silicon.'),('hold_eight',8,{'v':'v1'},[('ar1','Ff.Arms(u, v1)')],'The unloader 8.')):
    law(name,doc,i,[(a,'F.Arm') for a in new.values()]+extra,new,f'Con{{{i}n, done}}','rest',f'plain({PS()}, {i}n, rest, done, od, on)','hsi',arms='ar1' if extra else 'ar')
law('hold_link','The phase conveyor outside.',14,[],{'ys':'True{}'},'Con{14n, done}','rest',f'plain({PS()}, 14n, rest, done, od, on)','hsi',
    ys=f'Equal.cong(Nat, Nat, n => 1n+n, 0n, {CNT("done",14)}, Equal.sym(Nat, {CNT("done",14)}, 0n, fresh({PS()}, 14n, rest, done, od, {{==}})))')
def relisted(cnt,over={},frm=None,done1='done',si='hsi',vs={}):
    base=[over.get(a,a) for a in N[:18]]+[vs.get(x,CNT(done1,AT[x])) for x in P]
    return f'relist(e, {", ".join(base)}, '+', '.join((frm or {}).get(k,f'L.count(rest, {k}n)') for k in (6,15,16))+', '+', '.join(cnt(k)[0] for k in (6,15,16))+', '+', '.join(cnt(k)[1] for k in (6,15,16))+f', {si})'
def undone(i,term,done0='done',b=None,over={},todo='T'):
    """term: Sa.Facts with counts of done; gives it with counts of done_of(b,i,done)"""
    s=term
    for n,x in enumerate(P):
        v={y:CNT(f'Sh.done_of({b}, {i}n, done)',AT[y]) for y in P[:n]}
        v[x]='_'
        s_=f'(%Equal.sym(Nat, {CNT(f"Sh.done_of({b}, {i}n, done)",AT[x])}, {CNT("done",AT[x])}, done_off({b}, {i}n, done, {AT[x]}n, {{==}})) : {SF(sn(todo,over=over,v=v))}\n      '
        s=(s_,s)
    return s
def nest_idle(fs,a):
    r='0n'
    for q,(_,t) in reversed(list(enumerate(fs))): r=f'Nat.add(Ff.idle({"_" if q==a else t}), {r})'
    return r
def nest(i,term,b,over,todo):
    pre='';post=''
    for n,x in reversed(list(enumerate(P))):
        v={y:CNT('done',AT[y]) for y in P[:n]}; v.update({y:CNT(f"Sh.done_of({b}, {i}n, done)",AT[y]) for y in P[n+1:]})
        # outermost first: x's count replaced; those after n already replaced
        v={y:CNT(f"Sh.done_of({b}, {i}n, done)",AT[y]) for y in P[:n]}; v.update({y:CNT('done',AT[y]) for y in P[n+1:]}); v[x]='_'
        pre+=f'(%Equal.sym(Nat, {CNT(f"Sh.done_of({b}, {i}n, done)",AT[x])}, {CNT("done",AT[x])}, done_off({b}, {i}n, done, {AT[x]}n, {{==}})) : {SF(sn(todo,over=over,v=v))}\n      '; post+=')'
    return pre+term+post
OFF=lambda b:(lambda k:(f'L.count(Sh.todo_of({b}, rest), {k}n)',f'count_off({b}, rest, {k}n)'))
def beltlaw(name,doc,i,field,nap,hyps,sil,over,frm,kay='ka',lq=None):
    b=f'Nat.is_eq({nap}, 60n)'; td=f'Sh.todo_of({b}, rest)'; dn=f'Sh.done_of({b}, {i}n, done)'
    new={field:'n9' if field[0]=='n' else 's'}
    cnt=lambda k:(OFF(b)(k) if k not in (frm or {}) else (OFF(b)(k)[0],f'A.zero_le(L.count({td}, {k}n))'))
    t=relisted(cnt,over,frm,si=sil)
    law(name,doc,i,hyps,new,dn,td,f'belt({b}, {PS()}, {i}n, rest, done, od, on)',nest(i,t,b,over,td),kay=kay,
        ys=f'(%Equal.sym(Nat, {CNT(dn,14)}, {CNT("done",14)}, done_off({b}, {i}n, done, 14n, {{==}})) : {{M.ones(ys) == _ : Nat}}\n      yq)',lq=lq or f'late_up(sk, {CNT("rest",13)}, L.count({td}, 13n), count_off({b}, rest, 13n), lq)',kn=f'known_off({b}, {i}n, done, {{==}}, kn)')
w('\n# ---- The belts ----\n')
beltlaw('hold_n1','The empty belt 17.',17,'n1','n9',[('n9','Nat')],'hsi',{},None)
beltlaw('hold_n2','The empty belt 18.',18,'n2','n9',[('n9','Nat')],'hsi',{},None)
beltlaw('hold_coal','The coal belt.',13,'sk','F.s_nap(s)',[('s','F.Strip'),('ka1','Ff.Kay(Ff.e_d(e), s)'),('lo1','{F.s_low(s) == Dr.lowest(F.s_load(s)) : U32}')],'hsi',{},None,kay='ka1',lq='Inr{lo1}')
FAx=lambda s0:f'T.Le(Dr.rear(F.s_due(s)), A.pred(Dr.rear(F.s_due({s0}))))'
T1=lambda i,ps:f'most_todo({CNT("rest",i)}, {CNT("done",i)}, A.le_trans(Nat.add({CNT("rest",i)}, {CNT("done",i)}), 1n+Nat.add({CNT("rest",i)}, {CNT("done",i)}), 1n, A.le_succ(Nat.add({CNT("rest",i)}, {CNT("done",i)})), most({ps}, {i}n, Con{{{i}n, rest}}, done, od, {{==}})))'
# count of the belt's own number is 1+count(rest): the hypothesis of belt_x is at tl = 1+count(rest) ≤ 1
SIL18=', '.join(N[:18]); VS=', '.join(CNT('done',AT[x]) for x in P)
def tls(i): return ', '.join((f'1n+{CNT("rest",k)}' if k==i else CNT('rest',k)) for k in (6,15,16))
OWN=lambda i:f'most_todo(1n+{CNT("rest",i)}, {CNT("done",i)}, most({PS()}, {i}n, Con{{{i}n, rest}}, done, od, {{==}}))'
for x,lane,i in (('i','Eye',16),('j','Jay',15)):
    beltlaw(f'hold_{x}',f'The belt {x}.',i,f's{x}','F.s_nap(s)',[('s','F.Strip'),('fa',FAx('s'+x)),('la1',f'Fl.Lane(Ff.e_q(e), F.{lane}{{}}, s)')],
      f'Sa.belt_{x}({HS}, {SIL18}, {VS}, {tls(i)}, s, fa, la1, {OWN(i)}, hsi)',{f's{x}':'s'},{i:'0n'})
beltlaw('hold_c','The belt c.',6,'sc','F.s_nap(s)',[('f','Fl.Fit(Ff.e_q(e))'),('ro','Op.Room(Ff.e_q(e))'),('hr','Sh.Here'),('s','F.Strip'),('sd','Nat'),('is0','{Sh.strip(Sh.w_of(hr), Sh.z_of(hr)) == sc : F.Strip}'),('mo','Sh.Moves(Ff.e_q(e), hr, sc, s, sd)'),('fa',FAx('sc')),('la1','Fl.Lane(Ff.e_q(e), F.Cee{}, s)')],
      f'Sa.belt_c({HS}, {SIL18}, {VS}, {tls(6)}, f, ro, hr, s, sd, is0, mo, fa, la1, {OWN(6)}, hsi)',{'sc':'s'},{6:'0n'})
# ---- ovens
w('\n# ---- The smelters ----\n')
WORK=lambda m1,g,m,l,l1:f'T.Le(Nat.add(Nat.mul(40n, Nat.add({m1}, {g})), {l}), Nat.add(Nat.mul(40n, {m}), 1n+{l1}))'
SENT=lambda side,m1,g,s:f'St.OneOf({{Ff.e_fire(e) == False{{}} : Bool}}, St.OneOf({{{m1} == 0n : Nat}}, St.OneOf(T.Le(1n, {g}), Fl.Refused({side}, {s}))))'
WK=lambda j:(lambda k:(f'L.count(M.wake(woke, {j}n, rest), {k}n)',f'count_woke(woke, {j}n, rest, {k}n)'))
def slept(j,strip):
    ks=[(f'(%Equal.sym(Nat, Ff.idle(F.s_nap({strip})), M.ones(woke), sl) : {{_ == M.ones(woke) : Nat}}\n        {{==}})' if i==j else 'Unit{}') for i,_ in PLACES]
    r='Unit{}'
    for k in reversed(ks): r=f'({k}, {r})'
    return r
def places_put(strip,j): return
def ovenlaw(x,strip,j,hyps,extra,sidehy,new,call,zero):
    i=AT[x]
    # put on the belt: idle(nap s) = 0 when something was put, or s = strip when not
    b=dict(new)
    over={**b}
    done1=f'Con{{{i}n, done}}'; td=f'M.wake(woke, {j}n, rest)'
    # silicon: hypothesis with v=0
    v0={x:'0n'}
    h0=f'(%fresh({PS()}, {i}n, rest, done, od, {{==}}) : {SF(sn("rest",v={x:"_"}))}\n      hsi)'
    vv={x:'1n'}
    t=relisted(WK(j),over,None,si=call(h0),vs=vv)
    sil=f'(%Equal.sym(Nat, {CNT("done",i)}, 0n, fresh({PS()}, {i}n, rest, done, od, {{==}})) : {SF(sn(td,over=over,v={x:"1n+_"}))}\n      {t})'
    ordr=f'laid_{x}(e, {ARGS}, done, rest, s, woke, wo, od, on)'
    pl=PS(**{strip:'s'})
    A_=f'+e: Ff.Env, {VARS}, +done: +List<Nat>, +rest: +List<Nat>, +s: F.Strip, +woke: Bool'
    w(f'''
def laid_{x}({A_}, wo: St.OneOf(M.Both({{s == {strip} : F.Strip}}, {{woke == False{{}} : Bool}}), M.Both({{F.s_nap(s) == 0n : Nat}}, {{woke == Fm.wakes({strip}) : Bool}})), +od: Od.Ord({PS()}, Con{{{i}n, rest}}, done), +on: Od.Only({PS()}, Con{{{i}n, rest}})) -> Listed({pl}, {td}, {done1}):
  match wo:
    case Inl{{(e1, e2)}}:
      %Equal.sym(F.Strip, s, {strip}, e1) : Listed({PS(**{strip:'_'})}, {td}, {done1})
      %Equal.sym(Bool, woke, False{{}}, e2) : Listed({PS()}, M.wake(_, {j}n, rest), {done1})
      plain({PS()}, {i}n, rest, done, od, on)
    case Inr{{(e1, e2)}}:
      %Equal.sym(Bool, woke, Fm.wakes({strip}), e2) : Listed({pl}, M.wake(_, {j}n, rest), {done1})
      laid_{x}_on(e, {ARGS}, done, rest, s, e1, od, on)
'''.replace(f'\ndef laid_{x}(',f'''
def laid_{x}_on({A_.replace(', +woke: Bool','')}, +e1: {{F.s_nap(s) == 0n : Nat}}, +od: Od.Ord({PS()}, Con{{{i}n, rest}}, done), +on: Od.Only({PS()}, Con{{{i}n, rest}})) -> Listed({pl}, M.wake(Fm.wakes({strip}), {j}n, rest), {done1}):
  %Equal.sym(Nat, F.s_nap(s), 0n, e1) : Listed(['''+', '.join(f'Od.Place{{{a}n, {"0n" if t is None else ("Ff.idle(_)" if a==j else f"Ff.idle({t})")}}}' for a,t in PLACES)+f'''], M.wake(Fm.wakes({strip}), {j}n, rest), {done1})
  woken(Fm.wakes({strip}), {PS()}, {i}n, {j}n, rest, done, od, on, '''+slept_plain(j)+f''', {{==}})

def laid_{x}(''',1))
    law(f'hold_{x}_pot',f'The smelter {x.upper()}.',i,lq=f'late_up(sk, L.count(rest, 13n), L.count({td}, 13n), count_woke(woke, {j}n, rest, 13n), lq)',hyps=hyps+[('wo',f'St.OneOf(M.Both({{s == {strip} : F.Strip}}, {{woke == False{{}} : Bool}}), M.Both({{F.s_nap(s) == 0n : Nat}}, {{woke == Fm.wakes({strip}) : Bool}}))')],new=new,done1=done1,todo1=td,ord_=ordr,sil=sil)
def slept_plain(j):
    r='Unit{}'
    for i,_ in reversed(PLACES): r=f'({"{==}" if i==j else "Unit{}"}, {r})'
    return r
FIT=('f','Fl.Fit(Ff.e_q(e))')
def TL3(): return ', '.join(CNT('rest',k) for k in (6,15,16))
def vs0(x): return ', '.join('0n' if y==x else CNT('done',AT[y]) for y in P)
def sa_args(x):  # oven_x's fields with v_x = the bound variable: any value; it is replaced in the head
    return f'{HS}, {SIL18}, {vs0(x)}, {TL3()}'
for x,side,strip,j in (('l','False{}','si',16),('h','False{}','si',16),('a','False{}','sj',15),('e','True{}','sc',6)):
    hyps=[FIT,('m1','Nat'),('g','Nat'),('l1','Nat'),('p1','U32'),('s','F.Strip'),('woke','Bool'),('c1','Cr.Craft(Ff.e_t(e), l1, p1)'),('w1',WORK('m1','g',f'm{x}',f'l{x}','l1')),('o',SENT(side,'m1','g',strip)),('fi',f'Fl.Filled(Ff.e_q(e), Fm.{x.upper()}{{}}, g, {strip}, s, woke)')]
    new={f'm{x}':'m1',f'l{x}':'l1',f'p{x}':'p1',strip:'s'}
    more=''
    if x=='e':
        more=f', most_done({CNT("rest",3)}, {CNT("done",3)}, most({PS()}, 3n, Con{{9n, rest}}, done, od, {{==}})), most_todo({CNT("rest",6)}, {CNT("done",6)}, most({PS()}, 6n, Con{{9n, rest}}, done, od, {{==}}))'
    ovenlaw(x,strip,j,hyps,None,None,new,lambda h,x=x,more=more:f'Sa.oven_{x}({sa_args(x)}, f, m1, g, l1, p1, s, woke, c1, w1, o, fi{more}, {h})',None)
hyps=[FIT,('g','Nat'),('l1','Nat'),('p1','U32'),('s','F.Strip'),('woke','Bool'),('c1','Cr.Craft(Ff.e_t(e), l1, p1)'),('w1','T.Le(Nat.add(Nat.mul(40n, g), lr), 1n+l1)'),('g1','T.Le(g, 1n)'),('fi','Fl.Filled(Ff.e_q(e), Fm.R{}, g, sc, s, woke)')]
more=f', most_done({CNT("rest",9)}, {CNT("done",9)}, most({PS()}, 9n, Con{{3n, rest}}, done, od, {{==}})), most_todo({CNT("rest",6)}, {CNT("done",6)}, most({PS()}, 6n, Con{{3n, rest}}, done, od, {{==}}))'
ovenlaw('r','sc',6,hyps,None,None,{'mr':'0n','lr':'l1','pr':'p1','sc':'s'},lambda h:f'Sa.oven_r({sa_args("r")}, f, g, l1, p1, s, woke, c1, w1, g1, fi{more}, {h})',None)
head=''.join(out[:1]).split('# Every kind of visit')[0]
open('model/FiveHold.bend','w').write(''.join(out))
if 1:
    out[:]=[]
    w(head.replace('import ./FiveKept','import ./FiveKept').replace('import ./FiveLanes','import ./FiveHold.bend as Ho\nimport ./FiveLanes')+"""# The unloader 6 takes silicon from H; and what is left of the updates after
# each kind of visit. Written by explore/three/gen/hold5.py.
""")
    x='x6';strip='sj';j=15;i=2
    hyps=[FIT,('n','Nat'),('u1','F.Arm'),('ar1','Ff.Arms(u1, v)'),('s','F.Strip'),('woke','Bool'),('fi','Fl.More(Ff.e_q(e), Fm.X{}, 1n, sj, s, woke)')]
    k0={'mh':'1n+n'}; new={'mh':'n','sj':'s','u':'u1'}
    ps=PS(**k0); pl=PS(**{**k0,**new})
    over={**k0,**new}
    td='M.wake(woke, 15n, rest)'
    call=f'Sa.six_sells({HS}, '.replace('Sa.','Sm.')+', '.join(a for a in N[:18])+f', {VS}, {TL3()}, f, n, s, woke, fi, hsi)'
    CALL6=call
    w(f"""
def laid_six(+e: Ff.Env, {VARS}, +done: +List<Nat>, +rest: +List<Nat>, +n: Nat, +u1: F.Arm, +s: F.Strip, +woke: Bool, wo: M.Both({{F.s_nap(s) == 0n : Nat}}, {{woke == Fm.wakes(sj) : Bool}}), +od: Od.Ord({ps}, Con{{2n, rest}}, done), +on: Od.Only({ps}, Con{{2n, rest}})) -> Listed({pl}, {td}, Con{{2n, done}}):
  (+e1, e2) = wo
  %Equal.sym(Bool, woke, Fm.wakes(sj), e2) : Listed({pl}, M.wake(_, 15n, rest), Con{{2n, done}})
  %Equal.sym(Nat, F.s_nap(s), 0n, e1) : Listed(["""+', '.join(f'Od.Place{{{a}n, {"0n" if t is None else ("Ff.idle(_)" if a==j else f"Ff.idle({t})")}}}' for a,t in PLACES)+f"""], M.wake(Fm.wakes(sj), 15n, rest), Con{{2n, done}})
  woken(Fm.wakes(sj), {ps}, 2n, 15n, rest, done, od, on, {slept_plain(15)}, {{==}})
""")
    t=relisted(WK(15),over,None,si=call)
    law('hold_six_si','The unloader 6 takes silicon.',2,hyps,new,'Con{2n, done}',td,f'laid_six(e, {ARGS}, done, rest, n, u1, s, woke, Fl.more_awake(Ff.e_q(e), Fm.X{{}}, 1n, sj, s, woke, fi), od, on)',t,arms='ar1',k0=k0,lq='late_up(sk, L.count(rest, 13n), L.count('+td+', 13n), count_woke(woke, 15n, rest, 13n), lq)')
    w("""
# ---- What is left of the updates ----

def fuel_plain(+n: Nat, +c: Ff.Core, +i: Nat, +rest: +List<Nat>, +h: Ff.Fuel(1n+n, c, Con{i, rest})) -> Ff.Fuel(n, c, rest):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.V{1n}}}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Plus{T.K{1n}, T.V{2n}}}], [Ff.napping(c), M.len(rest), n], (h, Unit{}), {==})
""")
    fs=[('sc','F.s_nap(sc)'),('sk','F.s_nap(sk)'),('sj','F.s_nap(sj)'),('si','F.s_nap(si)'),('n1','n1'),('n2','n2')]
    def nestT(vs):
        r='T.K{0n}'
        for v in reversed(vs): r=f'T.Plus{{{v}, {r}}}'
        return r
    for a,(f,nap) in enumerate(fs):
        nw='F.s_nap(s)' if f[0]=='s' else 'n9'; nv='s' if f[0]=='s' else 'n9'; ty='F.Strip' if f[0]=='s' else 'Nat'
        b=f'Nat.is_eq({nw}, 60n)'; td=f'Sh.todo_of({b}, rest)'
        V=[f'T.V{{{q}n}}' for q in range(6)]
        V2=V[:]; V2[a]='T.V{6n}'
        ids=', '.join(f'Ff.idle({t})' for _,t in fs)
        full=lambda k,t:'Nat.add(Ff.napping(%s), Nat.mul(2n, %s))'%(C(**k),t)
        w(f"""
def fuel_{f}(+n: Nat, {VARS}, +i: Nat, +rest: +List<Nat>, +{nv}: {ty}, +h: Ff.Fuel(1n+n, {C()}, Con{{i, rest}})) -> Ff.Fuel(n, {C(**{f:nv})}, {td}):
  %Equal.sym(Nat, M.len({td}), M.len(rest), len_off({b}, rest)) : T.Le(Nat.add(Ff.napping({C(**{f:nv})}), Nat.mul(2n, _)), n)
  T.lin(T.Claim{{T.Plus{{{nestT(V2)}, T.Times{{2n, T.V{{7n}}}}}}, T.V{{8n}}}}, [T.Claim{{T.Plus{{{nestT(V)}, T.Times{{2n, T.Plus{{T.K{{1n}}, T.V{{7n}}}}}}}}, T.Plus{{T.K{{1n}}, T.V{{8n}}}}}}, T.Claim{{T.V{{6n}}, T.K{{1n}}}}], [{ids}, Ff.idle({nw}), M.len(rest), n], (h, (ones_most({b}), Unit{{}})), {{==}})
""")
        if f in ('sc','sj','si'):
            j=dict(sc=6,sj=15,si=16)[f]
            V3=V[:]; V3[a]='T.K{0n}'
            w(f"""
def fuel_put_{f}(+n: Nat, {VARS}, +i: Nat, +rest: +List<Nat>, +s: F.Strip, +woke: Bool, +h: Ff.Fuel(1n+n, {C()}, Con{{i, rest}}), wo: St.OneOf(M.Both({{s == {f} : F.Strip}}, {{woke == False{{}} : Bool}}), M.Both({{F.s_nap(s) == 0n : Nat}}, {{woke == Fm.wakes({f}) : Bool}}))) -> Ff.Fuel(n, {C(**{f:'s'})}, M.wake(woke, {j}n, rest)):
  match wo:
    case Inl{{(e1, e2)}}:
      %Equal.sym(F.Strip, s, {f}, e1) : Ff.Fuel(n, {C(**{f:'_'})}, M.wake(woke, {j}n, rest))
      %Equal.sym(Bool, woke, False{{}}, e2) : Ff.Fuel(n, {C()}, M.wake(_, {j}n, rest))
      fuel_plain(n, {C()}, i, rest, h)
    case Inr{{(e1, e2)}}:
      %Equal.sym(Bool, woke, Fm.wakes({f}), e2) : Ff.Fuel(n, {C(**{f:'s'})}, M.wake(_, {j}n, rest))
      %Equal.sym(Nat, M.len(M.wake(Fm.wakes({f}), {j}n, rest)), Nat.add(M.ones(Fm.wakes({f})), M.len(rest)), Od.len_wake(Fm.wakes({f}), {j}n, rest)) : T.Le(Nat.add(Ff.napping({C(**{f:'s'})}), Nat.mul(2n, _)), n)
      %Equal.sym(Nat, F.s_nap(s), 0n, e1) : T.Le(Nat.add({nest_idle(fs,a)}, Nat.mul(2n, Nat.add(M.ones(Fm.wakes({f})), M.len(rest)))), n)
      T.lin(T.Claim{{T.Plus{{{nestT(V3)}, T.Times{{2n, T.Plus{{{V[a]}, T.V{{7n}}}}}}}}, T.V{{6n}}}}, [T.Claim{{T.Plus{{{nestT(V)}, T.Times{{2n, T.Plus{{T.K{{1n}}, T.V{{7n}}}}}}}}, T.Plus{{T.K{{1n}}, T.V{{6n}}}}}}, T.Claim{{{V[a]}, T.K{{1n}}}}], [{ids}, n, M.len(rest)], (h, (ones_most(Fm.wakes({f})), Unit{{}})), {{==}})
""")
    import re
    z=''.join(out)
    z=re.sub(r'(?<![\w.])(Listed|plain|woken|relist|count_woke|len_off|ones_most|fresh|most|most_done|late_up|most_todo)\(',r'Ho.\1(',z)
    open('model/FiveHoldMore.bend','w').write(z)
