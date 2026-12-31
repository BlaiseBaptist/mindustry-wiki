# Writes model/GateFeed.bend: the speeds, the marks and the request.
from lib import *
LIN=lambda g,h: L(g,h,{})
o='''import Base
import ./Arith.bend as A
import ./Behind.bend as H
import ./Drift.bend as Dr
import ./GateBelt.bend as Gb
import ./GateDoor.bend as Gd
import ./GatePrint.bend as Gp
import ./Machine.bend as M
import ./Rate.bend as R
import ./ThreeFeed.bend as Fe
import ./Timing.bend as T

# What GateDawn.Firm asks for: the measures of the two kinds of belt, and that the
# request is between 30/19 and 2 silicon a second. explore/gate/gen/feed.py writes this file.

# ---- Sums of steps ----
# A number never stands under T.val in a law's body: the checker would count it.

def self_low(+a: U32) -> T.Le(Nat.mul(1n, T.val(a)), T.val(a)):
  A.le_of_eq(Nat.mul(1n, T.val(a)), T.val(a), A.one_mul(T.val(a)))

def join_low(+a: U32, +b: U32, +c: U32, +v: Nat, +k: Nat, +j: Nat, +e: {(a + b : U32) == c : U32}, +ta: M.No(T.tall32(a)), +tb: M.No(T.tall32(b)), +x: T.Le(Nat.mul(k, v), T.val(a)), +y: T.Le(Nat.mul(j, v), T.val(b))) ->
    T.Le(Nat.mul(Nat.add(k, j), v), T.val(c)):
  %e : T.Le(Nat.mul(Nat.add(k, j), v), T.val(_))
  %Equal.sym(Nat, Nat.mul(Nat.add(k, j), v), Nat.add(Nat.mul(k, v), Nat.mul(j, v)), A.add_mul(k, j, v)) : T.Le(_, T.val((a + b : U32)))
  A.le_trans(Nat.add(Nat.mul(k, v), Nat.mul(j, v)), Nat.add(T.val(a), T.val(b)), T.val((a + b : U32)), A.add_le_add(Nat.mul(k, v), T.val(a), Nat.mul(j, v), T.val(b), x, y), T.add_least(a, b, ta, tb))

# k steps from p reach o.
def reach(+o: U32, +p: U32, +a: U32, +c: U32, +w: Nat, +e: {(p + a : U32) == c : U32}, +tp: M.No(T.tall32(p)), +ta: M.No(T.tall32(a)), +x: T.Le(T.val(a), w), +le: T.Below(o, c)) -> T.Le(T.val(o), Nat.add(T.val(p), w)):
  A.le_trans(T.val(o), T.val(c), Nat.add(T.val(p), w), T.le_val(o, c, le), (%e : T.Le(T.val(_), Nat.add(T.val(p), w))
    A.le_trans(T.val((p + a : U32)), Nat.add(T.val(p), T.val(a)), Nat.add(T.val(p), w), T.add_most(p, a, tp, ta), A.add_le_add_l(T.val(p), T.val(a), w, x))))

# k steps and p fit on o.
def fits(+o: U32, +p: U32, +a: U32, +c: U32, +w: Nat, +e: {(a + p : U32) == c : U32}, +ta: M.No(T.tall32(a)), +tp: M.No(T.tall32(p)), +x: T.Le(w, T.val(a)), +le: T.Below(c, o)) -> T.Le(Nat.add(w, T.val(p)), T.val(o)):
  A.le_trans(Nat.add(w, T.val(p)), T.val(c), T.val(o), (%e : T.Le(Nat.add(w, T.val(p)), T.val(_))
    A.le_trans(Nat.add(w, T.val(p)), Nat.add(T.val(a), T.val(p)), T.val((a + p : U32)), A.add_le_add_r(w, T.val(a), T.val(p), x), T.add_least(a, p, ta, tp))), T.le_val(c, o, le))

def past_96(+x: U32, +y: U32, +z: U32, +tx: M.No(T.tall32(x)), +ty: M.No(T.tall32(y)), +tz: M.No(T.tall32(z)), +h: T.Below((x + 96 : U32), (y + z : U32))) -> T.Le(Nat.add(T.val(x), 96n), Nat.add(T.val(y), T.val(z))):
  Fe.under_sum(T.val(x), 96n, T.val(96), Nat.add(T.val(y), T.val(z)), Fe.most_96(), A.le_trans(Nat.add(T.val(x), T.val(96)), T.val((x + 96 : U32)), Nat.add(T.val(y), T.val(z)), T.add_least(x, 96, tx, {==}),
    A.le_trans(T.val((x + 96 : U32)), T.val((y + z : U32)), Nat.add(T.val(y), T.val(z)), T.le_val((x + 96 : U32), (y + z : U32), h), T.add_most(y, z, ty, tz))))

'''
def chain(name,ks,low,goal,extra,use,doc=''):
    """ks: [(k,i,j)] with k=i+j from 1; goal and use speak of a{k}, v = T.val(q)"""
    ps=['+q: U32']+[f'+a{k}: U32' for k,_,_ in ks]; A_=lambda k:'q' if k==1 else f'a{k}'
    ps+=[f'+e{k}: {{({A_(i)} + {A_(j)} : U32) == a{k} : U32}}' for k,i,j in ks]
    ps+=['+t1: M.No(T.tall32(q))']+[f'+t{k}: M.No(T.tall32(a{k}))' for k,_,_ in ks]
    b=''
    for k,i,j in ks:
        X=lambda i:('self_low(q)' if low else 'Fe.self(q)') if i==1 else f'x{i}'
        ty=f'T.Le(Nat.mul({k}n, T.val(q)), T.val(a{k}))' if low else f'T.Le(T.val(a{k}), Nat.mul({k}n, T.val(q)))'
        b+=f'  +x{k} = {{{"join_low" if low else "Fe.once_is"}({A_(i)}, {A_(j)}, a{k}, T.val(q), {i}n, {j}n, e{k}, t{i}, t{j}, {X(i)}, {X(j)}) : {ty}}}\n'
    return f'{doc}def {name}({", ".join(ps+extra)}) -> {goal}:\n{b}  {use}\n\n'
RE=lambda k,p,c:[f'+{p}: U32',f'+{c}: U32',f'+e{c}: {{({p} + a{k} : U32) == {c} : U32}}',f'+t{p}: M.No(T.tall32({p}))',f'+le{c}: T.Below(o, {c})']
re_=lambda k,p,c:f'reach(o, {p}, a{k}, {c}, Nat.mul({k}n, T.val(q)), e{c}, t{p}, t{k}, x{k}, le{c})'
def room(name,ks,c,e,f): return chain(name,ks,False,f'Gd.Room(o, g, pp, T.val(q), {c}n, {e}n, {f}n)',['+o: U32']+RE(f,'g','c')+RE(e,'pp','d'),f'({re_(f,"g","c")}, ({re_(e,"pp","d")}, {{==}}))')
up=lambda *ks:[(k,i,k-i) for k,i in ks]
o+=room('room_quick',up((2,1),(3,2),(4,2),(8,4)),5,3,8)+room('room_slow',up((2,1),(4,2),(6,4),(8,4),(16,8),(18,16)),12,6,18)
o+=chain('mid_slow',up((2,1),(4,2),(8,4),(16,8)),False,'Dr.Near(o, md, Nat.mul(16n, T.val(q)))',['+o: U32']+RE(16,'md','c'),re_(16,'md','c'))
FT=lambda k,p,c:['+o: U32',f'+{p}: U32',f'+{c}: U32',f'+e{c}: {{(a{k} + {p} : U32) == {c} : U32}}',f'+t{p}: M.No(T.tall32({p}))',f'+le{c}: T.Below({c}, o)']
ft=lambda k,p,c:f'fits(o, {p}, a{k}, {c}, Nat.mul({k}n, T.val(q)), e{c}, t{k}, t{p}, x{k}, le{c})'
o+=chain('teen_slow',up((2,1),(4,2),(8,4),(16,8),(17,16)),True,'T.Le(Nat.add(Nat.mul(17n, T.val(q)), T.val(g)), T.val(o))',FT(17,'g','c'),ft(17,'g','c'))
o+=chain('far_slow',up((2,1),(4,2),(8,4)),True,'T.Le(Nat.add(1n+T.val(sg), Nat.mul(8n, T.val(q))), T.val(o))',FT(8,'s2','c')+['+sg: U32','+lt: T.Under(sg, s2)'],
 LIN('(1+s)+w <= z',[('1+s <= y','T.lt_val(sg, s2, lt)'),('w+y <= z',ft(8,'s2','c'))]).replace('[s, w, z, y]','[T.val(sg), Nat.mul(8n, T.val(q)), T.val(o), T.val(s2)]'))
ONE,GAP,SG,MID=536870912,214748368,375809632,268435456; V,U=43003328,18790450
GG=214748336; QQ=322122656; PP=GG+GAP-96
nil=lambda n:', '.join(['{==}']*n)
def call(name,q,ks,rest):
    n=len(ks); return f'{name}({q}, {", ".join(str(q*k) for k,_ in ks)}, {nil(n+1+n)}, {rest})'
o+=f'''# ---- The numbers ----

# How far apart the items of a full belt lie: see GateBelt.Marks.
def g_low() -> U32:
  {GG}

def g_mid() -> U32:
  {QQ}

def g_far() -> U32:
  {PP}

def marks_by(+o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32, +eo: {{M.one() == o : U32}}, +eg: {{M.gap() == g : U32}}, +c1: M.Yes(T.capped(gg, gg)), +c2: M.Yes(T.capped(qq, qq)), +u1: T.Under(gg, 1073741824), +u2: T.Under(qq, 1073741824), +to: M.No(T.tall32(o)), +tg: M.No(T.tall32(g)), +t1: M.No(T.tall32(gg)), +t2: M.No(T.tall32(qq)), +t3: M.No(T.tall32(pp)),
  +h1: T.Below((pp + 96 : U32), (gg + g : U32)), +h2: T.Below((o + 96 : U32), (qq + g : U32)), +h3: T.Below((qq + 96 : U32), (gg + g : U32)), +h4: T.Under(gg, g), +h5: T.Below(gg, qq), +h6: T.Below(0, gg)) -> Gb.Marks(o, g, gg, qq, pp):
  (eo, (eg, (c1, (c2, (u1, (u2, (past_96(pp, gg, g, t3, t1, tg, h1), (past_96(o, qq, g, to, t2, tg, h2), (past_96(qq, gg, g, t2, t1, tg, h3), (T.lt_val(gg, g, h4), (h5, h6)))))))))))

def the_marks() -> Gb.Marks(M.one(), M.gap(), g_low(), g_mid(), g_far()):
  marks_by(M.one(), M.gap(), g_low(), g_mid(), g_far(), {nil(17)})

def the_quick_room() -> Gd.Room(M.one(), M.gap(), g_far(), T.val({V}), 5n, 3n, 8n):
  {call('room_quick',V,((2,1),(3,2),(4,2),(8,4)),f'M.one(), M.gap(), {GAP+8*V}, {nil(3)}, g_far(), {PP+3*V}, {nil(3)}')}

def the_slow_room() -> Gd.Room(M.one(), M.gap(), g_far(), T.val({U}), 12n, 6n, 18n):
  {call('room_slow',U,((2,1),(4,2),(6,4),(8,4),(16,8),(18,16)),f'M.one(), M.gap(), {GAP+18*U}, {nil(3)}, g_far(), {PP+6*U}, {nil(3)}')}

def the_mid() -> Dr.Near(M.one(), M.entry(True{{}}), Nat.mul(16n, T.val({U}))):
  {call('mid_slow',U,((2,1),(4,2),(8,4),(16,8)),f'M.one(), M.entry(True{{}}), {MID+16*U}, {nil(3)}')}

def the_teen() -> T.Le(Nat.add(Nat.mul(17n, T.val({U})), T.val(M.gap())), T.val(M.one())):
  {call('teen_slow',U,((2,1),(4,2),(8,4),(16,8),(17,16)),f'M.one(), M.gap(), {GAP+17*U}, {nil(3)}')}

def the_far() -> T.Le(Nat.add(1n+T.val(M.side_gap()), Nat.mul(8n, T.val({U}))), T.val(M.one())):
  {call('far_slow',U,((2,1),(4,2),(8,4)),f'M.one(), {SG+32}, {SG+32+8*U}, {nil(3)}, M.side_gap(), {{==}}')}

'''
SP=lambda s,v,c:f'Dr.Speed(o, g, {s}, {v}, {c}n)'
KIT=[('quick','Fe.Belt(o, g, 43003360, v, 5n, 12n)'),('slow','Fe.Belt(o, g, 18790482, u, 12n, 28n)'),('marks','Gb.Marks(o, g, gg, qq, pp)'),('side','{M.side_gap() == sg : U32}'),('far','T.Le(Nat.add(1n+T.val(sg), Nat.mul(8n, u)), T.val(o))'),
 ('mid','M.Both({M.entry(True{}) == md : U32}, Dr.Near(o, md, Nat.mul(16n, u)))'),('seven','T.Le(Nat.add(Nat.mul(7n, v), T.val(g)), T.val(o))'),('teen','T.Le(Nat.add(Nat.mul(17n, u), T.val(g)), T.val(o))'),('rq','Gd.Room(o, g, pp, v, 5n, 3n, 8n)'),('rs','Gd.Room(o, g, pp, u, 12n, 6n, 18n)')]
o+=bundle('Kit','+o: U32, +g: U32, +v: Nat, +u: Nat, +sg: U32, +md: U32, +gg: U32, +qq: U32, +pp: U32','o, g, v, u, sg, md, gg, qq, pp',KIT,'# All measures of the belts, with names for the numbers.\n')
KA='+o: U32, +g: U32, +v: Nat, +u: Nat, +sg: U32, +md: U32, +gg: U32, +qq: U32, +pp: U32'
KM=[('quick',KIT[0][1]),('slow',KIT[1][1]),('marks',KIT[2][1]),('side',KIT[3][1]),('far',KIT[4][1]),('m0','{M.entry(True{}) == md : U32}'),('m1','Dr.Near(o, md, Nat.mul(16n, u))')]+KIT[6:]
o+=f'''# Put together over variables: the kernel doesn't open Kit over numbers.
def kit_of({KA}, {", ".join(f"+{n}: {t}" for n,t in KM)}) -> Kit(o, g, v, u, sg, md, gg, qq, pp):
  {tup(['quick','slow','marks','side','far','(m0, m1)','seven','teen','rq','rs'])}

def the_kit() -> Kit(M.one(), M.gap(), T.val({V}), T.val({U}), M.side_gap(), M.entry(True{{}}), g_low(), g_mid(), g_far()):
  kit_of(M.one(), M.gap(), T.val({V}), T.val({U}), M.side_gap(), M.entry(True{{}}), g_low(), g_mid(), g_far(), Fe.quick_belt(), Fe.slow_belt(), the_marks(), {{==}}, the_far(), {{==}}, the_mid(), Fe.quick_seven(), the_teen(), the_quick_room(), the_slow_room())

'''
ASK=[('one','T.Le(1n, m)'),('four','T.Le(Nat.mul(3n, owed), Nat.mul(4n, m))'),('coal','T.Le(Nat.mul(6n, owed), Nat.mul(m, 40n))'),('sand','T.Le(Nat.mul(13n, owed), Nat.mul(m, 20n))'),('least','T.Le(Nat.mul(m, 20n), Nat.mul(19n, owed))')]
o+=bundle('Ask','+m: Nat, +owed: Nat','m, owed',ASK,'# ---- The request ----\n# r = n / d a second: a tick owes 2 n of 3 d.\n\n')
def tw(goal,hy): return LIN(goal,hy)
o+=f'''def ask_top(+n: Nat, +d: Nat, +k: Nat, +h: T.Le(n, Nat.mul(2n, d))) -> T.Le(Nat.mul(k, n), Nat.mul(k, Nat.mul(2n, d))):
  A.mul_le_mul_l(k, n, Nat.mul(2n, d), h)

def ask_go(+n: Nat, +d: Nat, +some: T.Le(1n, d), +h: T.Le(n, Nat.mul(2n, d)), +l: T.Le(Nat.mul(30n, d), Nat.mul(19n, n))) -> Ask(Nat.mul(3n, d), Nat.mul(2n, n)):
  ({LIN('1 <= 3*(d)',[('1 <= d','some')])},
    ({LIN('3*(2*(n)) <= 4*(3*(d))',[('6*(n) <= 6*(2*(d))','ask_top(n, d, 6n, h)')])},
      ((%A.mul_comm(40n, Nat.mul(3n, d)) : T.Le(Nat.mul(6n, Nat.mul(2n, n)), _)
          {LIN('6*(2*(n)) <= 40*(3*(d))',[('12*(n) <= 12*(2*(d))','ask_top(n, d, 12n, h)')])}),
        ((%A.mul_comm(20n, Nat.mul(3n, d)) : T.Le(Nat.mul(13n, Nat.mul(2n, n)), _)
            {LIN('13*(2*(n)) <= 20*(3*(d))',[('26*(n) <= 26*(2*(d))','ask_top(n, d, 26n, h)')])}),
          (%A.mul_comm(20n, Nat.mul(3n, d)) : T.Le(_, Nat.mul(19n, Nat.mul(2n, n)))
            {LIN('20*(3*(d)) <= 19*(2*(n))',[('30*(d) <= 19*(n)','l')])})))))

# r is from 30/19 to 2 a second.
def asked(r: R.Rate, +from: R.Le(Gp.least(), r), +le: R.Le(r, Gp.most())) -> Ask(H.per_of(r), H.owed_of(r)):
  match r:
    case R.Rate{{+n, +p}}:
      ask_go(n, 1n+p, A.zero_le(p), (%A.mul_one(n) : T.Le(_, Nat.mul(2n, 1n+p))
        le), (%A.mul_comm(n, 19n) : T.Le(Nat.mul(30n, 1n+p), _)
        from))
'''
open('../../../model/GateFeed.bend','w').write(o)
