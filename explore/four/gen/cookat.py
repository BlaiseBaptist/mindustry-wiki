import sys; sys.path.insert(0,'/root/w/gen')
import lia
from lia import *
import facts as X
from facts import hb,hf,idx,four,FACTS,ordargs
import sums_defs
OUT.clear()
raw('''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./FourBelt.bend as Fb
import ./FourBoard.bend as F
import ./FourCook.bend as Co
import ./FourFacts.bend as Ff
import ./FourMoves.bend as Fm
import ./FourOrder.bend as Fo
import ./FourSums.bend as Su
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Order.bend as Or
import ./Stock.bend as St
import ./Timing.bend as T

# A visit of a smelter in the 24-tile print keeps the facts of FourFacts.bend.

# ---- The belt after the smelter's silicon ----

# It slept on or was awake, or it is awake now and listed again if it slept.
def Woken(+n0: Nat, +n1: Nat, +woke: Bool) -> Data:
  St.OneOf(M.Both({n1 == n0 : Nat}, {woke == False{} : Bool}), M.Both({n1 == 0n : Nat}, {woke == Nat.is_eq(n0, 60n) : Bool}))
''')
raw(X.conj('Got','+o: U32, +v: Nat, +n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool','o, v, n, s0, s, woke',[('lane','Fb.Lane(o, v, s)'),('many','{Dr.many(F.s_due(s)) == Nat.add(n, Dr.many(F.s_due(s0))) : Nat}'),('rear','T.Le(Dr.rear(F.s_due(s)), Nat.add(Nat.mul(15n, n), Dr.rear(F.s_due(s0))))'),('some','St.OneOf({n == 0n : Nat}, T.Le(1n, n))'),('nap','Woken(F.s_nap(s0), F.s_nap(s), woke)')],'got'))
raw('''def got_same(+o: U32, +v: Nat, +s0: F.Strip, +la: Fb.Lane(o, v, s0)) -> Got(o, v, 0n, s0, s0, False{}):
  (la, ({==}, (A.le_refl(Dr.rear(F.s_due(s0))), (Inl{{==}}, Inl{({==}, {==})}))))

def got_none(+o: U32, +v: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, +la: Fb.Lane(o, v, s0), +es: {s == s0 : F.Strip}, +ew: {woke == False{} : Bool}) -> Got(o, v, 0n, s0, s, woke):
  %Equal.sym(Bool, woke, False{}, ew) : Got(o, v, 0n, s0, s, _)
  %Equal.sym(F.Strip, s, s0, es) : Got(o, v, 0n, s0, _, False{})
  got_same(o, v, s0, la)

def got_more(+o: U32, +v: Nat, +m: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, x: Fb.More(o, v, 1n+m, s0, s, woke)) -> Got(o, v, 1n+m, s0, s, woke):
  (la, (mn, (re, (nz, wk)))) = x
  (la, (mn, (re, (Inr{A.zero_le(m)}, Inr{(nz, wk)}))))

def got(+o: U32, +v: Nat, n: Nat, +s0: F.Strip, +s: F.Strip, +woke: Bool, +la: Fb.Lane(o, v, s0), +f: Fb.Filled(o, v, n, s0, s, woke)) -> Got(o, v, n, s0, s, woke):
  match n:
    case 0n:
      got_none(o, v, s0, s, woke, la, M.fst({s == s0 : F.Strip}, {woke == False{} : Bool}, f), M.snd({s == s0 : F.Strip}, {woke == False{} : Bool}, f))
    case 1n++m:
      got_more(o, v, m, s0, s, woke, f)
''')
seats=[0,1,2,3,4,5,11,12]; sn=[f's{i}' for i in seats]; nn=['n8','n9','n13','n14']
sig=', '.join(f'+{x}: Nat' for x in sn+nn)
def O(todo,N): return f'Fo.Ord({todo}, done, {", ".join(sn+N)})'
lemma('fuel_same','a b c d t n: Nat',[('h','T.Le(Nat.add(Nat.add(a, Nat.add(b, Nat.add(c, d))), Nat.mul(2n, 1n+t)), 1n+n)')],'T.Le(Nat.add(Nat.add(a, Nat.add(b, Nat.add(c, d))), Nat.mul(2n, t)), n)')
for h,i in ((0,8),(1,9)):
    N1=[('m1' if j==h else x) for j,x in enumerate(nn)]
    W=f'M.wake(woke, {i}n, todo)'
    N0=[('0n' if j==h else x) for j,x in enumerate(nn)]
    raw(f'''def ord_woke{i}(+todo: +List<Nat>, +done: +List<Nat>, {sig}, +m1: Nat, +woke: Bool, +o: {O("todo",nn)}, x: Woken(n{i}, m1, woke)) -> {O(W,N1)}:
  match x:
    case Inl{{y}}:
      (+a, b) = y
      %Equal.sym(Nat, m1, n{i}, a) : {O(W,["_" if y=="m1" else y for y in N1])}
      %Equal.sym(Bool, woke, False{{}}, b) : {O(f"M.wake(_, {i}n, todo)",nn)}
      o
    case Inr{{y}}:
      (+a, b) = y
      %Equal.sym(Nat, m1, 0n, a) : {O(W,["_" if y=="m1" else y for y in N1])}
      Fo.wake{i}(todo, done, {", ".join(sn+nn)}, woke, o, b)''')
    aa=['a','b','c','d']; q=aa[h]; bb=list(aa); bb[h]='0n'
    lemma(f'fuel_num{i}','a b c d t n w y: Nat',[('h','T.Le(Nat.add(Nat.add(a, Nat.add(b, Nat.add(c, d))), Nat.mul(2n, 1n+t)), 1n+n)'),('yy','{y == Nat.add(w, t) : Nat}'),('ww',f'{{{q} == w : Nat}}'),('le','T.Le(w, 1n)')],f'T.Le(Nat.add(Nat.add({bb[0]}, Nat.add({bb[1]}, Nat.add(c, d))), Nat.mul(2n, y)), n)')
    fu=lambda N,l: f'Nat.add(Nat.add(Fo.asleep({N[0]}), Nat.add(Fo.asleep({N[1]}), Nat.add(Fo.asleep({N[2]}), Fo.asleep({N[3]})))), Nat.mul(2n, {l}))'
    args=', '.join(f'Fo.asleep({x})' for x in nn)
    raw(f'''def fuel_woke{i}({", ".join(f"+{x}: Nat" for x in nn)}, +todo: +List<Nat>, +n: Nat, +m1: Nat, +woke: Bool, +h: T.Le({fu(nn,"1n+M.len(todo)")}, 1n+n), x: Woken(n{i}, m1, woke)) -> T.Le({fu(N1,f"M.len({W})")}, n):
  match x:
    case Inl{{y}}:
      (+a, b) = y
      %Equal.sym(Nat, m1, n{i}, a) : T.Le({fu(["_" if y=="m1" else y for y in N1],f"M.len({W})")}, n)
      %Equal.sym(Bool, woke, False{{}}, b) : T.Le({fu(nn,f"M.len(M.wake(_, {i}n, todo))")}, n)
      fuel_same({args}, M.len(todo), n, h)
    case Inr{{y}}:
      (+a, b) = y
      %Equal.sym(Nat, m1, 0n, a) : T.Le({fu(["_" if y=="m1" else y for y in N1],f"M.len({W})")}, n)
      fuel_num{i}({args}, M.len(todo), n, M.ones(woke), M.len({W}), h, Fo.len_woke(woke, {i}n, todo), Fo.woke_one(woke, n{i}, b), ones_le(woke))''')
o=OUT.pop(); o2=OUT[:]; OUT.append(o)
raw('')
raw('''def tl_up(+woke: Bool, +i: Nat, +xs: +List<Nat>, +eq: {Or.one(i, i) == 1n : Nat}) -> T.Le(L.count(xs, i), L.count(M.wake(woke, i, xs), i)):
  %Equal.sym(Nat, L.count(M.wake(woke, i, xs), i), Nat.add(L.count(xs, i), M.ones(woke)), Fo.own(woke, i, xs, eq)) : T.Le(L.count(xs, i), _)
  A.le_add_r(L.count(xs, i), M.ones(woke))

# ---- The smelter ----

def seen_not(+s: Bool, +h: {M.ones(s) == 0n : Nat}, +t: {s == True{} : Bool}) -> Empty:
  A.false_true(A.le_of_eq(1n, 0n, (%t : {M.ones(_) == 0n : Nat}
    h)))

def fresh(+t: M.Timing, +p: F.Pot, +h: {M.ones(F.p_seen(p)) == 0n : Nat}, x: Ff.Track(t, p)) -> M.Both({F.p_did(p) == 0n : Nat}, {F.p_prog(p) == F.p_from(p) : U32}):
  match x:
    case Inl{y}:
      y
    case Inr{y}:
      (a, (b, c)) = y
      Empty.absurd(M.Both({F.p_did(p) == 0n : Nat}, {F.p_prog(p) == F.p_from(p) : U32}), seen_not(F.p_seen(p), h, c))

def tracked(+t: M.Timing, +ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +q: U32, +d: Nat, +m: Nat, +turn: Nat, +from: U32, +e: {p == from : U32},
  x: Co.Did(t, ready, coal, sand, made, left, p, a, s, sum, l, q, d)) -> Ff.Track(t, F.Pot{a, s, m, q, turn, l, True{}, d, from}):
  match x:
    case Inl{y}:
      (h1, (h2, (h3, (h4, (h5, (h6, no)))))) = y
      Inl{(h1, (%e : {q == _ : U32}
        h6))}
    case Inr{Inl{y}}:
      (h1, (h2, (h3, (h4, (h5, h6))))) = y
      Inr{(h1, ((%e : {q == T.pace(t, _) : U32}
        h6), {==}))}
    case Inr{Inr{y}}:
      (h1, (h2, (h3, (h4, (h5, h6))))) = y
      Inr{(h1, ((%e : {q == T.pace(t, _) : U32}
        h6), {==}))}

# With less than 10 silicon it only waits for power in the first tick.
def cold_only(+warm: Bool, +b: F.Beat, +made: Nat, +e: {warm == F.had_of(b) : Bool}, +le: T.Le(made, 9n), +h: {True{} && (warm && Nat.is_lt(made, 10n)) == False{} : Bool}) -> {F.had_of(b) == False{} : Bool}:
  %e : {_ == False{} : Bool}
  %Equal.sym(Bool, Nat.is_lt(made, 10n), True{}, A.lt_of_succ_le(made, 10n, le)) : {warm == False{} : Bool}
  and_no(warm, (%A.lt_of_succ_le(made, 10n, le) : {warm && _ == False{} : Bool}
    h))

def why_short(+warm: Bool, +b: F.Beat, +made: Nat, +coal: Nat, +sand: Nat, +e: {warm == F.had_of(b) : Bool}, +le: T.Le(made, 9n), x: Co.No(True{} && (warm && Nat.is_lt(made, 10n)), coal, sand)) ->
    St.OneOf({F.had_of(b) == False{} : Bool}, St.OneOf(T.Le(coal, 0n), T.Le(sand, 1n))):
  match x:
    case Inl{h}:
      Inl{cold_only(warm, b, made, e, le, h)}
    case Inr{h}:
      Inr{h}
''')
x=OUT.pop()
x=x.replace("  %Equal.sym(Bool, Nat.is_lt(made, 10n), True{}, A.lt_of_succ_le(made, 10n, le)) : {warm == False{} : Bool}\n","")
x=x.replace('# With less than 10','''def and_no(b: Bool, +h: {b && True{} == False{} : Bool}) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.true_false(h))

# With less than 10''')
OUT.append(x)
raw('''def Hyp(+b: F.Beat, +dd: Nat, +coal: Nat, +sand: Nat) -> Data:
  St.OneOf({dd == 1n : Nat}, St.OneOf({F.had_of(b) == False{} : Bool}, St.OneOf(T.Le(coal, 0n), T.Le(sand, 1n))))

def hyp(+warm: Bool, +b: F.Beat, +made: Nat, +coal: Nat, +sand: Nat, +dd: Nat, +e: {warm == F.had_of(b) : Bool}, +le: T.Le(made, 9n),
  x: St.OneOf({dd == 1n : Nat}, M.Both({dd == 0n : Nat}, Co.No(True{} && (warm && Nat.is_lt(made, 10n)), coal, sand)))) -> Hyp(b, dd, coal, sand):
  match x:
    case Inl{h}:
      Inl{h}
    case Inr{h}:
      (a, no) = h
      Inr{why_short(warm, b, made, coal, sand, e, le, no)}
''')
V='b: F.Beat; v d cs cp cx ss sp sx r c s v1 d1 dd cs1 ss1 r1: Nat'
lemma('stall_next',V,[('x','Su.Stall(v, d, Su.coal_all(cs, cp, cx, r), Su.sand_all(ss, sp, sx, r))'),('y','{dd == 1n : Nat}'),('e1','{v1 == 1n+v : Nat}'),('e2','{d1 == Nat.add(d, dd) : Nat}'),('l1','T.Le(Su.coal_all(cs1, cp, cx, r1), Su.coal_all(cs, cp, cx, r))'),('l2','T.Le(Su.sand_all(ss1, sp, sx, r1), Su.sand_all(ss, sp, sx, r))')],'Su.Stall(v1, d1, Su.coal_all(cs1, cp, cx, r1), Su.sand_all(ss1, sp, sx, r1))')
raw('''def stalls(+b: F.Beat, +v: Nat, +d: Nat, +cs: Nat, +cp: Nat, +cx: Nat, +ss: Nat, +sp: Nat, +sx: Nat, +r: Nat, +c: Nat, +s: Nat, +v1: Nat, +d1: Nat, +dd: Nat, +cs1: Nat, +ss1: Nat, +r1: Nat,
  +x: Su.Stall(v, d, Su.coal_all(cs, cp, cx, r), Su.sand_all(ss, sp, sx, r)), +e1: {v1 == 1n+v : Nat}, +e2: {d1 == Nat.add(d, dd) : Nat}, +l1: T.Le(Su.coal_all(cs1, cp, cx, r1), Su.coal_all(cs, cp, cx, r)), +l2: T.Le(Su.sand_all(ss1, sp, sx, r1), Su.sand_all(ss, sp, sx, r)),
  +w: Su.Early(b, Su.coal_all(cs1, cp, cx, r1)), +cc: T.Le(cs1, Nat.add(c, 30n)), +dc: T.Le(ss1, Nat.add(s, 30n)), +p: M.Both(M.Both(T.Le(cp, 10n), T.Le(cx, 10n)), M.Both(T.Le(sp, 10n), T.Le(sx, 10n))), +q: T.Le(r1, 156n), y: Hyp(b, dd, c, s)) ->
    Su.Stall(v1, d1, Su.coal_all(cs1, cp, cx, r1), Su.sand_all(ss1, sp, sx, r1)):
  match y:
    case Inl{h}:
      stall_next(b, v, d, cs, cp, cx, ss, sp, sx, r, c, s, v1, d1, dd, cs1, ss1, r1, x, h, e1, e2, l1, l2)
    case Inr{h}:
      Su.stall_idle(b, v1, d1, cs1, cp, cx, ss1, sp, sx, r1, c, s, h, w, cc, dc, p, q)
''')
# ---- glue, for each place in the sums
let='wxyz'
def s4(v): return f'Nat.add({v[0]}, Nat.add({v[1]}, Nat.add({v[2]}, {v[3]})))'
for j,w in enumerate('acde'):
    c=[f'c{i}' for i in range(4)]; l=[f'l{i}' for i in range(4)]; d=[f'd{i}' for i in range(4)]
    c1=list(c); c1[j]='a'; l1=list(l); l1[j]='k'; d1=list(d); d1[j]='dd'
    V='c0 c1 c2 c3 l0 l1 l2 l3 d0 d1 d2 d3 a k dd p x: Nat'
    for o,W in (('coal',40),('sand',20)):
        lemma(f'{o}_up_{w}',V,[('h',f'T.Le(Nat.add(Nat.mul({W}n, c{j}), l{j}), Nat.add(Nat.mul({W}n, a), Nat.add(k, dd)))'),('z',f'{{d{j} == 0n : Nat}}')],f'T.Le(Nat.add(Nat.mul({W}n, {s4(c)}), Nat.add({s4(l)}, {s4(d)})), Nat.add(Nat.mul({W}n, {s4(c1)}), Nat.add({s4(l1)}, {s4(d1)})))')
        lemma(f'{o}_down_{w}',V,[('h',f'T.Le(Nat.add(Nat.mul({W}n, a), k), Nat.add(Nat.mul({W}n, c{j}), l{j}))')],f'T.Le(Su.{o}_all({s4(c1)}, p, x, {s4(l1)}), Su.{o}_all({s4(c)}, p, x, {s4(l)}))')
    oth=[i for i in range(4) if i!=j]
    lemma(f'most_{w}','c0 c1 c2 c3 a b: Nat',[('h','T.Le(a, b)')]+[(f'm{i}',f'T.Le(c{i}, 10n)') for i in oth],f'T.Le({s4(c1)}, Nat.add(b, 30n))')
    lemma(f'more_{w}','c0 c1 c2 c3 a dd: Nat',[('z',f'{{c{j} == 0n : Nat}}'),('y','{a == dd : Nat}')],f'{{{s4(c1)} == Nat.add({s4(c)}, dd) : Nat}}')
    lemma(f'one_more_{w}','c0 c1 c2 c3 a: Nat',[('z',f'{{c{j} == 0n : Nat}}'),('y','{a == 1n : Nat}')],f'{{{s4(c1)} == 1n+{s4(c)} : Nat}}')
    lemma(f'swap_{w}','c0 c1 c2 c3 a: Nat',[],f'{{Nat.add({s4(c1)}, c{j}) == Nat.add({s4(c)}, a) : Nat}}')
    m=list(c); m1=list(c); m1[j]='a'
    H=0 if j<2 else 1
    n0=['n0','n1']; n1=list(n0); n1[H]='nn'
    hv=lambda v: (f'Nat.add({v[0]}, {v[1]})',f'Nat.add({v[2]}, {v[3]})')
    A0,A1=hv(m); B0,B1=hv(m1)
    lemma(f'silicon_{w}','c0 c1 c2 c3 a g n0 n1 nn: Nat',[('h',f'{{nn == Nat.add(g, n{H}) : Nat}}')],f'T.Le(Nat.add(Nat.add(a, g), Nat.add(Nat.add({A0}, {A1}), Nat.add(n0, n1))), Nat.add(c{j}, Nat.add(Nat.add({B0}, {B1}), Nat.add({n1[0]}, {n1[1]}))))')
lemma('most_left','a b c d: Nat',[(f'h{x}',f'T.Le({x}, 39n)') for x in 'abcd'],'T.Le(Nat.add(a, Nat.add(b, Nat.add(c, d))), 156n)')
for w in 'ACDE':
    i=idx[w]; H=hf[w]; hn=hb[w]; h2='h2' if H=='h1' else 'h1'; on=17-hn; P=f'F.z_{low(w)}(z)' if False else f'F.z_{w.lower()}(z)'
    lw=w.lower()
    half='west' if H=='h1' else 'east'
    T0=f'Con{{{i}n, rest}}'; T1=f'M.wake(woke, {hn}n, rest)'
    NP=f'F.Pot{{a, s, m, q, turn, k, True{{}}, d, F.p_from({P})}}'
    fl={x:f'F.z_{x}(z)' for x in 'acdepqxy'}; fl[lw]=NP
    hh={'h1':'F.z_h1(z)','h2':'F.z_h2(z)'}; hh[H]='s1'
    Z1=f'F.Z{{{", ".join(fl[x] for x in "acdepqxy")}, g1, g2, {hh["h1"]}, {hh["h2"]}, F.z_n3(z), F.z_n4(z), Con{{{i}n, F.z_done(z)}}, F.z_sold(z)}}'
    ff=lambda n: f'Ff.f_{n}(e, z, {T0}, facts)'
    ready=f'True{{}} && (B.warm_of(Ff.e_k(e)) && Nat.is_lt(F.p_made({P}), 10n))'
    DID=f'Co.Did(Ff.e_t(e), {ready}, F.p_coal({P}), F.p_sand({P}), F.p_made({P}), F.p_left({P}), F.p_prog({P}), a, s, Nat.add(m, g), k, q, d)'
    ARG=f'Ff.e_t(e), {ready}, F.p_coal({P}), F.p_sand({P}), F.p_made({P}), F.p_left({P}), F.p_prog({P}), a, s, Nat.add(m, g), k, q, d'
    LA=f'Ff.e_t(e), F.p_coal({P}), F.p_sand({P}), F.p_made({P}), F.p_left({P}), a, s, Nat.add(m, g), k, d'
    LED=['T.Le(Nat.add(Nat.mul(40n, coal), left), Nat.add(Nat.mul(40n, a), Nat.add(l, d)))']
    belt0=f'F.z_{H}(z)'
    con=f'''+e: Ff.Env, +z: F.Z, +rest: +List<Nat>, +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +k: Nat, +d: Nat, +g: Nat, +s1: F.Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides'''
    ca='e, z, rest, a, s, m, q, turn, k, d, g, s1, woke, g1, g2'
    raw(f'# ---- Smelter {w} ----\n\ndef z_{lw}({con}) -> F.Z:\n  {Z1}')
    prem=con+f''', +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, {T0}), +did: {DID}, +cr: Cr.Craft(Ff.e_t(e), k, q), +got: Got(Ff.e_o(e), Ff.e_v(e), g, {belt0}, s1, woke),
  +led: Su.Ledger({LA})'''
    pa=ca+', gear, facts, did, cr, got, led'
    Zc=f'z_{lw}({ca})'
    led=lambda n: f'led_{n}({LA}, led)'
    S=lambda f: ', '.join(f.replace('@',f'F.z_{x}(z)') for x in 'acde')
    zero=f'M.fst({{F.p_did({P}) == 0n : Nat}}, {{F.p_prog({P}) == F.p_from({P}) : U32}}, new_{lw}({pa}))'
    same=f'M.snd({{F.p_did({P}) == 0n : Nat}}, {{F.p_prog({P}) == F.p_from({P}) : U32}}, new_{lw}({pa}))'
    unseen=f'Fo.new{i}(rest, F.z_done(z), {ordargs("z")}, {ff("ord")})'
    def D(name,ty,body): raw(f'def {name}_{lw}({prem}) -> {ty}:\n  {body}')
    D('new',f'M.Both({{F.p_did({P}) == 0n : Nat}}, {{F.p_prog({P}) == F.p_from({P}) : U32}})',f'fresh(Ff.e_t(e), {P}, {unseen}, Ff.pot_track(Ff.e_t(e), {P}, {ff("p"+lw)}))')
    pc=lambda y,x: f'Ff.pot_{y}(Ff.e_t(e), F.z_{x}(z), {ff("p"+x)})'
    D('potok',f'Ff.PotOk(Ff.e_t(e), {NP})',f'(A.le_trans(a, F.p_coal({P}), 10n, {led("a")}, {pc("coal",lw)}), (A.le_trans(s, F.p_sand({P}), 10n, {led("s")}, {pc("sand",lw)}), (cr, tracked({ARG}, m, turn, F.p_from({P}), {same}, did))))')
    cl=S('F.p_left(@)'); cd=S('F.p_did(@)')
    Snew=lambda f: f'{f}({Zc})'
    for o,O_,fld,(pp,xx),bb,nm in (('coal','Coal','coals','px','c','a'),('sand','Sand','sands','qy','s','s')):
        cc=S(f'F.p_{o}(@)')
        D(o+'_ok',X.ore(O_,fld,pp,xx,bb).replace('Su.','Su.').replace('e_b(e)','Ff.e_b(e)').replace(f'e_{bb}b(e)',f'Ff.e_{bb}b(e)').replace(f'e_{bb}r(e)',f'Ff.e_{bb}r(e)').replace(f'e_{bb}f(e)',f'Ff.e_{bb}f(e)').replace(f'{fld}(z)',f'Ff.{fld}({Zc})').replace('lefts(z)',f'Ff.lefts({Zc})').replace('dids(z)',f'Ff.dids({Zc})'),
          f'Su.{o}_cook(Ff.e_b(e), Ff.{fld}(z), F.k_n(F.z_{pp}(z)), F.k_n(F.z_{xx}(z)), Ff.lefts(z), Ff.dids(z), F.k_seen(F.z_{pp}(z)), F.k_seen(F.z_{xx}(z)), Ff.e_{bb}b(e), Ff.e_{bb}r(e), Ff.e_{bb}f(e), Ff.{fld}({Zc}), Ff.lefts({Zc}), Ff.dids({Zc}), {ff(o)}, {o}_up_{lw}({cc}, {cl}, {cd}, {nm}, k, d, 0n, 0n, {led(o+"_up")}, {zero}))')
        D(o+'_less',f'T.Le(Su.{o}_all(Ff.{fld}({Zc}), F.k_n(F.z_{pp}(z)), F.k_n(F.z_{xx}(z)), Ff.lefts({Zc})), Su.{o}_all(Ff.{fld}(z), F.k_n(F.z_{pp}(z)), F.k_n(F.z_{xx}(z)), Ff.lefts(z)))',
          f'{o}_down_{lw}({cc}, {cl}, {cd}, {nm}, k, d, F.k_n(F.z_{pp}(z)), F.k_n(F.z_{xx}(z)), {led(o+"_down")})')
    CA=lambda z_: X.call(z_).replace('coals(','Ff.coals(').replace('lefts(','Ff.lefts(')
    SA=lambda z_: X.sall(z_).replace('sands(','Ff.sands(').replace('lefts(','Ff.lefts(')
    D('early_ok',f'Su.Early(Ff.e_b(e), {CA(Zc)})',f'Su.early_less(Ff.e_b(e), {CA("z")}, {CA(Zc)}, {ff("early")}, coal_less_{lw}({pa}))')
    most=lambda x: f'Cr.craft_most(Ff.e_t(e), F.p_left(F.z_{x}(z)), F.p_prog(F.z_{x}(z)), {pc("craft",x)})'
    lo=[f'F.p_left(F.z_{x}(z))' if x!=lw else 'k' for x in 'acde']; lp=[most(x) if x!=lw else 'Cr.craft_most(Ff.e_t(e), k, q, cr)' for x in 'acde']
    # half
    p1,q1=('a','c') if H=='h1' else ('d','e')
    hargs=lambda zz:f'F.p_made(F.z_{p1}({zz})), F.p_made(F.z_{q1}({zz})), F.p_left(F.z_{p1}({zz})), F.p_left(F.z_{q1}({zz})), M.ones(F.p_seen(F.z_{p1}({zz}))), M.ones(F.p_seen(F.z_{q1}({zz}))), Dr.rear(F.s_due(F.z_{H}({zz})))'
    HT=f'Su.Half(Ff.e_fire(e), Ff.e_phi(e), u, {hargs("z")}, L.count(rest, {hn}n))'
    Hal='Ff.West' if H=='h1' else 'Ff.East'; Oth='Ff.East' if H=='h1' else 'Ff.West'
    osee={'a':'b','c':'b','d':'b','e':'b'}
    raw(f'''def ten_go_{lw}(+e: Ff.Env, +z: F.Z, +rest: +List<Nat>, +facts: Ff.Facts(e, z, {T0}), x: {Hal}(e, z, {T0})) -> T.Le(F.p_made({P}), 9n):
  (+u, h) = x
  {"M.fst" if lw==p1 else "M.snd"}(T.Le(F.p_made(F.z_{p1}(z)), 9n), T.Le(F.p_made(F.z_{q1}(z)), 9n), Su.half_most(Ff.e_fire(e), Ff.e_phi(e), u, {hargs("z")}, L.count(rest, {hn}n), h, ({most(p1)}, {most(q1)}), (ones_le(F.p_seen(F.z_{p1}(z))), ones_le(F.p_seen(F.z_{q1}(z))))))''')
    D('ten',f'T.Le(F.p_made({P}), 9n)',f'ten_go_{lw}(e, z, rest, facts, {ff(half)})')
    ot=q1 if lw==p1 else p1
    first= lw==p1
    if first: call_=f'Su.half_first(Ff.e_fire(e), Ff.e_phi(e), u, F.p_made({P}), F.p_made(F.z_{ot}(z)), F.p_left({P}), F.p_left(F.z_{ot}(z)), M.ones(F.p_seen(F.z_{ot}(z))), Dr.rear(F.s_due({belt0})), L.count(rest, {hn}n), m, g, k, Dr.rear(F.s_due(s1)), L.count({T1}, {hn}n), '
    else: call_=f'Su.half_second(Ff.e_fire(e), Ff.e_phi(e), u, F.p_made({P}), F.p_made(F.z_{ot}(z)), F.p_left({P}), F.p_left(F.z_{ot}(z)), M.ones(F.p_seen(F.z_{ot}(z))), Dr.rear(F.s_due({belt0})), L.count(rest, {hn}n), m, g, k, Dr.rear(F.s_due(s1)), L.count({T1}, {hn}n), '
    hz=[f'M.ones(F.p_seen(F.z_{p1}(z)))',f'M.ones(F.p_seen(F.z_{q1}(z)))']; hz[0 if first else 1]='_'
    ha=f'Su.Half(Ff.e_fire(e), Ff.e_phi(e), u, F.p_made(F.z_{p1}(z)), F.p_made(F.z_{q1}(z)), F.p_left(F.z_{p1}(z)), F.p_left(F.z_{q1}(z)), {hz[0]}, {hz[1]}, Dr.rear(F.s_due(F.z_{H}(z))), L.count(rest, {hn}n))'
    GA=f'Ff.e_o(e), Ff.e_v(e), g, {belt0}, s1, woke, got'
    raw(f'''def half_go_{lw}({prem}, +fi: Co.Fired(Ff.e_fire(e), m, g, Dr.rear(F.s_due({belt0}))), x: {Hal}(e, z, {T0})) -> {Hal}(e, {Zc}, {T1}):
  (+u, h) = x
  (Nat.add(Nat.mul(3n, g), u), {call_}(%{unseen} : {ha}
    h), {led("half")}, got_rear({GA}), tl_up(woke, {hn}n, rest, {{==}}), fi, got_some({GA})))''')
    # other half
    hq='h2' if H=='h1' else 'h1'
    p2,q2=('d','e') if H=='h1' else ('a','c')
    ot_=f'Sigma<&2, &2, Nat, +u => Su.Half(Ff.e_fire(e), Ff.e_phi(e), u, F.p_made(F.z_{p2}(z)), F.p_made(F.z_{q2}(z)), F.p_left(F.z_{p2}(z)), F.p_left(F.z_{q2}(z)), M.ones(F.p_seen(F.z_{p2}(z))), M.ones(F.p_seen(F.z_{q2}(z))), Dr.rear(F.s_due(F.z_{hq}(z))), _)>'
    D('other',f'{Oth}(e, {Zc}, {T1})',f'%Fo.other(woke, {hn}n, rest, {on}n, {{==}}) : {ot_}\n  {ff("east" if half=="west" else "west")}')
    bks=lambda zz: X.FACTS[12][1].replace('e_t(e)','Ff.e_t(e)').replace('e_k0(e)','Ff.e_k0(e)').replace('dids(z)','Ff.dids(z)').replace('lefts(z)','Ff.lefts(z)').replace('(z)',f'({zz})')
    mk=lambda zz: f'Nat.add(F.p_made(F.z_a({zz})), F.p_made(F.z_c({zz}))), Nat.add(F.p_made(F.z_d({zz})), F.p_made(F.z_e({zz}))), Dr.many(F.s_due(F.z_h1({zz}))), Dr.many(F.s_due(F.z_h2({zz})))'
    D('books_ok',bks(Zc),f'Su.books_cook(Ff.e_t(e), Ff.e_k0(e), Ff.dids(z), Ff.lefts(z), F.z_sold(z), {mk("z")}, {mk(Zc)}, F.p_made({P}), F.p_left({P}), k, d, Nat.add(m, g), Ff.lefts({Zc}), Ff.dids({Zc}), {ff("books")}, {led("exact")}, swap_{lw}({cl}, k), more_{lw}({cd}, d, d, {zero}, {{==}}), silicon_{lw}({S("F.p_made(@)")}, m, g, Dr.many(F.s_due(F.z_h1(z))), Dr.many(F.s_due(F.z_h2(z))), Dr.many(F.s_due(s1)), got_many({GA})))')
    caps=lambda O_,s_,pp,xx,bb:f'Su.caps_{O_}(Ff.e_b(e), Ff.{s_}(z), F.k_n(F.z_{pp}(z)), F.k_n(F.z_{xx}(z)), Ff.lefts(z), Ff.dids(z), F.k_seen(F.z_{pp}(z)), F.k_seen(F.z_{xx}(z)), Ff.e_{bb}b(e), Ff.e_{bb}r(e), Ff.e_{bb}f(e), {ff("coal" if bb=="c" else "sand")})'
    caps_=lambda *a: caps(*a).replace('Su.caps_','caps_')
    oth=[x for x in 'acde' if x!=lw]
    D('stall_ok',f'Su.Stall(Ff.seens({Zc}), Ff.dids({Zc}), {CA(Zc)}, {SA(Zc)})',
      f'''stalls(Ff.e_b(e), Ff.seens(z), Ff.dids(z), Ff.coals(z), F.k_n(F.z_p(z)), F.k_n(F.z_x(z)), Ff.sands(z), F.k_n(F.z_q(z)), F.k_n(F.z_y(z)), Ff.lefts(z), F.p_coal({P}), F.p_sand({P}), Ff.seens({Zc}), Ff.dids({Zc}), d, Ff.coals({Zc}), Ff.sands({Zc}), Ff.lefts({Zc}),
    {ff("stall")}, one_more_{lw}({S("M.ones(F.p_seen(@))")}, 1n, {unseen}, {{==}}), more_{lw}({cd}, d, d, {zero}, {{==}}), coal_less_{lw}({pa}), sand_less_{lw}({pa}), early_ok_{lw}({pa}),
    most_{lw}({S("F.p_coal(@)")}, a, F.p_coal({P}), {led("a")}, {", ".join(pc("coal",x) for x in oth)}), most_{lw}({S("F.p_sand(@)")}, s, F.p_sand({P}), {led("s")}, {", ".join(pc("sand",x) for x in oth)}),
    ({caps_("Coal","coals","p","x","c")}, {caps_("Sand","sands","q","y","s")}), most_left({", ".join(lo)}, {", ".join(lp)}),
    hyp(B.warm_of(Ff.e_k(e)), Ff.e_b(e), F.p_made({P}), F.p_coal({P}), F.p_sand({P}), d, Ff.gear_warm(e, gear), ten_{lw}({pa}), Su.why({ARG}, did)))''')
    o0=ordargs('z').split(', '); o1=list(o0); o1[i]='1n'
    D('ord_ok',f'Fo.Ord({T1}, Con{{{i}n, F.z_done(z)}}, {ordargs(Zc)})',f'ord_woke{hn}(rest, Con{{{i}n, F.z_done(z)}}, {", ".join(o1)}, F.s_nap(s1), woke, Fo.visit{i}(rest, F.z_done(z), {", ".join(o0)}, {ff("ord")}), got_nap({GA}))')
    res=[]
    for n,_ in FACTS:
        if n=='p'+lw: res.append(f'potok_{lw}({pa})')
        elif n in ('coal','sand','stall','early','books','ord'): res.append(f'{n}_ok_{lw}({pa})')
        elif n==half: res.append(f'half_go_{lw}({pa}, fi, {ff(half)})')
        elif n in('west','east'): res.append(f'other_{lw}({pa})')
        elif (n=='lw')==(H=='h1') and n in('lw','le'): res.append(f'got_lane({GA})')
        else: res.append(ff(n))
    raw(f'''def facts_{lw}({prem}, +fi: Co.Fired(Ff.e_fire(e), m, g, Dr.rear(F.s_due({belt0})))) -> Ff.Facts(e, {Zc}, {T1}):
  {X.tup(res)}''')
    N=[f'F.s_nap(F.z_h1(z))','F.s_nap(F.z_h2(z))','F.z_n3(z)','F.z_n4(z)']
    # from the cook's summary
    Hand=f'Fb.Hand{{Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), F.{w}{{}}, z, rest, Ff.e_o(e), Ff.e_v(e)}}'
    raw(f'''def ends_{lw}(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, {T0}), +fuel: Ff.Fuel(1n+n, z, {T0}), +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +w: B.Work, +k: Nat, +d: Nat, +g: Nat,
  +did: {DID}, +cr: Cr.Craft(Ff.e_t(e), k, q), +fi: Co.Fired(Ff.e_fire(e), m, g, Dr.rear(F.s_due({belt0}))), x: Fb.GaveAt(Ff.e_b(e), F.{w}{{}}, z, rest, Ff.e_o(e), Ff.e_v(e), g, w)) -> Ff.Holds(e, n, B.settle({i}n, B.Moved{{B.Smelt{{a, s, m, q, turn}}, w}})):
  (wl, (+s1, (+woke, (+g1, (+g2, (+eq, f)))))) = x
  +gt = {{got(Ff.e_o(e), Ff.e_v(e), g, {belt0}, s1, woke, {ff("lw" if H=="h1" else "le")}, f) : Got(Ff.e_o(e), Ff.e_v(e), g, {belt0}, s1, woke)}}
  +led = {{Su.ledger({ARG}, did) : Su.Ledger({LA})}}
  %Equal.sym(B.Work, w, F.work_at(Ff.e_b(e), Fb.put_on(F.{w}{{}}, s1, g1, g2, z), M.wake(woke, {hn}n, rest)), eq) : Ff.Holds(e, n, B.settle({i}n, B.Moved{{B.Smelt{{a, s, m, q, turn}}, _}}))
  ({Zc}, ({T1}, ({{==}}, (gear, (facts_{lw}({ca}, gear, facts, did, cr, gt, led, fi), fuel_woke{hn}({", ".join(N)}, rest, n, F.s_nap(s1), woke, fuel, got_nap(Ff.e_o(e), Ff.e_v(e), g, {belt0}, s1, woke, gt)))))))

def cooked_{lw}(+e: Ff.Env, +n: Nat, +z: F.Z, +rest: +List<Nat>, +gear: Ff.Gear(e), +facts: Ff.Facts(e, z, {T0}), +fuel: Ff.Fuel(1n+n, z, {T0}), r: B.Moved,
  x: Co.Cooks({Hand}, Ff.e_t(e), {ready}, Ff.e_fire(e), F.p_coal({P}), F.p_sand({P}), F.p_made({P}), F.p_left({P}), F.p_prog({P}), r)) -> Ff.Holds(e, n, B.settle({i}n, r)):
  match r:
    case B.Moved{{B.Smelt{{+a, +s, +m, +q, +turn}}, +w}}:
      (+k, (+d, (+g, (+did, (+cr, (+fi, gave)))))) = x
      ends_{lw}(e, n, z, rest, gear, facts, fuel, a, s, m, q, turn, w, k, d, g, did, cr, fi, gave)
''' + '\n'.join((lambda b,al: f'    case B.Moved{{B.{c}{{{al}}}, +w}}:\n      Empty.absurd(Ff.Holds(e, n, B.settle({i}n, B.Moved{{B.{c}{{{b}}}, w}})), x)')(', '.join(f'q{j}' for j in range(nn_)),', '.join(f'+q{j}' for j in range(nn_))) for c,nn_ in [('Held',7),('Lanes',5),('Stock',8),('Flips',4),('Lift',3),('Tray',6),('Still',0),('Belt',3)]))
    COOK=f'B.dump(_, Ff.plan(e), Ff.e_k(e), {i}n, F.near(Ff.e_l(e), {i}n, F.base_{lw}()), B.cook({ready}, F.p_coal({P}), F.p_sand({P}), F.p_made({P}), F.p_prog({P}), F.p_turn({P}), Cr.gain(Ff.e_t(e)), Cr.full(Ff.e_t(e)), Ff.plan(e), Ff.e_k(e), {i}n, F.near(Ff.e_l(e), {i}n, F.base_{lw}()), F.work_at(Ff.e_b(e), z, rest)))'
    vcook=f'B.cook(True{{}} && (B.warm_of(k) && Nat.is_lt(F.p_made({P}), 10n)), F.p_coal({P}), F.p_sand({P}), F.p_made({P}), F.p_prog({P}), F.p_turn({P}), Cr.gain(t), Cr.full(t), F.parts(t, l), k, {i}n, F.near(l, {i}n, F.base_{lw}()), F.work_at(b, z, rest))'
    raw(f'''# The machine's visit of smelter {w}.
def seen_{lw}(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>) -> {{Or.next(F.parts(t, l), k, F.work_at(b, z, {T0})) == B.settle({i}n, B.dump(B.fire_of(k), F.parts(t, l), k, {i}n, F.near(l, {i}n, F.base_{lw}()), {vcook})) : B.Work}}:
  {{==}}''')
    COOKF=COOK.replace('dump(_','dump(B.fire_of(Ff.e_k(e))')
    raw(f'''law turn_{lw}:
  for +e: Ff.Env
  for +n: Nat
  for +z: F.Z
  for +rest: +List<Nat>
  for +gear: Ff.Gear(e)
  for +facts: Ff.Facts(e, z, {T0})
  for +fuel: Ff.Fuel(1n+n, z, {T0})
  Ff.Holds(e, n, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, {T0})))

def turn_{lw}(e, n, z, rest, gear, facts, fuel):
  %Equal.sym(B.Work, Or.next(Ff.plan(e), Ff.e_k(e), F.work_at(Ff.e_b(e), z, {T0})), B.settle({i}n, {COOKF}), seen_{lw}(Ff.e_t(e), Ff.e_l(e), Ff.e_b(e), Ff.e_k(e), z, rest)) : Ff.Holds(e, n, _)
  %Equal.sym(Bool, B.fire_of(Ff.e_k(e)), Ff.e_fire(e), Ff.gear_fire(e, gear)) : Ff.Holds(e, n, B.settle({i}n, {COOK}))
  cooked_{lw}(e, n, z, rest, gear, facts, fuel, {COOK.replace("dump(_","dump(Ff.e_fire(e)")},
    Co.cooks_is({Hand}, Ff.e_t(e), {ready}, Ff.e_fire(e), F.p_coal({P}), F.p_sand({P}), F.p_made({P}), F.p_left({P}), F.p_prog({P}), F.p_turn({P}), F.work_at(Ff.e_b(e), z, rest), Dr.speed_one(Ff.e_o(e), Ff.e_g(e), 43003360, Ff.e_v(e), 5n, Ff.gear_fast(e, gear)), {pc("craft",lw)},
      Fb.gave_none(Ff.e_b(e), F.{w}{{}}, z, rest, Ff.e_o(e), Ff.e_v(e), Ff.gear_wide(e, gear), {ff("lw" if H=="h1" else "le")})))''')
s=''.join(OUT)
# ledger and caps getters
led_parts=['coal_up','coal_down','sand_up','sand_down','half','a','s','exact']
import re as _re
sd=open('/home/user/mindustry-wiki/model/FourSums.bend').read()
m=_re.search(r'def Ledger\((.*?)\) -> Data:\n  (.*)\n',sd); 
def parts(p):
    a=lia.call(p,'M.Both')
    return [a[0]]+parts(a[1]) if a else [p]
ps=parts(m.group(2)); assert len(ps)==8
g=''
pat='x7'
for q in range(6,-1,-1): pat=f'(x{q}, {pat})'
la='t, coal, sand, made, left, a, s, sum, l, d'
for j,(n_,p) in enumerate(zip(led_parts,ps)):
    p=p.replace('Exactly','Su.Exactly')
    g+=f'def led_{n_}({m.group(1)}, x: Su.Ledger({la})) -> {p}:\n  {pat} = x\n  x{j}\n\n'
g+='''def ones_le(b: Bool) -> T.Le(M.ones(b), 1n):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

'''
for O_ in ('Coal','Sand'):
    g+=f'def caps_{O_}(+b: F.Beat, +s: Nat, +p: Nat, +x: Nat, +r: Nat, +d: Nat, +fp: Bool, +fx: Bool, +b0: Nat, +rr: Nat, +rf: Nat, y: Su.{O_}(b, s, p, x, r, d, fp, fx, b0, rr, rf)) -> M.Both(T.Le(p, 10n), T.Le(x, 10n)):\n  (y0, y1) = y\n  y0\n\n'
i=s.index('# ---- The belt after'); s=s[:i]+g+s[i:]
s=s.replace('T.Le(40n',"T.Le(40n")
D_='/home/user/mindustry-wiki/model/'
j0=s.index('# ---- Smelter A ----')
open(D_+'FourCookAt.bend','w').write(s[:j0])
names=set(_re.findall(r'^(?:def|type) (\w+)',s[:j0],_re.M))
head="import Base\n"+''.join(f'import ./{a}.bend as {b}\n' for a,b in [('Arith','A'),('Blocks','B'),('Craft','Cr'),('Drift','Dr'),('FourBelt','Fb'),('FourBoard','F'),('FourCook','Co'),('FourCookAt','Ck'),('FourFacts','Ff'),('FourMoves','Fm'),('FourOrder','Fo'),('FourSums','Su'),('Game','Game'),('Law','L'),('Machine','M'),('Order','Or'),('Stock','St'),('Timing','T')])
rest=s[j0:]; ks=[rest.index(f'# ---- Smelter {w} ----') for w in 'ACDE']+[len(rest)]
for a,b,w in zip(ks,ks[1:],'ACDE'):
    body=_re.sub(r'(?<![\w.])(\w+)(?=\()',lambda m:'Ck.'+m.group(1) if m.group(1) in names else m.group(1),rest[a:b])
    t=body.index("# The machine's visit of smelter")
    open(D_+f'FourCook{w}.bend','w').write(head+f"\n# A visit of smelter {w} keeps the facts of FourFacts.bend.\n\n"+body)
