from zed import *
from p import LN
import v as V
src=open('../../../model/Blocks.bend').read()
import re
blk=src[src.index('type Cell is Data:'):].split('\n\n')[0]
ctrs=[]
for l in blk.split('\n')[1:]:
    m=re.match(r'(\w+)\{(.*)\}$',l.strip())
    if m and m[1]!='Smelt': ctrs.append(f"B.{m[1]}{{{', '.join('+q%d'%i for i in range(len(m[2].split(':'))-1))}}}")
ZZ='h_z(h)'
out='''
# ---- Visits to the smelters ----

def going_no(b: Bool, +h: {B.going(B.or_front(B.Stay{}, b, Game.North{})) == False{} : Bool}) -> {b == False{} : Bool}:
  match b:
    case False{}:
      {==}
    case True{}:
      h

'''
for q in 'abc':
    ln='side' if q=='c' else 'out'; D=LN[ln]; N=ln.capitalize(); i=POT[q]; bi=D['i']; Q=q.upper()
    way={'a':'B.Way{6n, Game.North{}}','b':'B.Way{6n, Game.West{}}','c':'B.Way{7n, Game.North{}}'}[q]; ix={'a':3,'b':4,'c':2}[q]
    at='Inl{{==}}'
    for _ in range(ix): at=f'Inr{{{at}}}'
    sd='True{}' if q=='b' else 'False{}'
    EE='h_e(h)'; S0=f'z_{ln}({ZZ})'; OV=f"e_o({EE}), {D['v']}({EE})"
    W=f'{ln}_work(h, s, woke, g1, g2, g7)'
    BI=lambda low,load: f'B.belt_in(Bool.and(M.open({low}, {sd}), True{{}}), {load}, M.Silicon{{}}, M.entry({sd}), {low})'
    LOWT='St.OneOf(M.Both(T.Le(1n, Dr.many(s_due(%s))), T.Le(1n, Dr.rear(s_due(%s)))), M.Both({Dr.many(s_due(%s)) == 0n : Nat}, {s_low(%s) == M.one() : U32}))'%(S0,S0,S0,S0)
    LA=f"Lane({OV}, {D['c']}n, {D['j']}n, M.Silicon{{}}, {S0})"
    pre_=f"going_no(B.taken({BI('s_low(s)','s_load(s)')}), " if q=='c' else ''; post_=')' if q=='c' else ''
    RES=f'St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due({S0}))))'; R0=RES.replace('1n, n)','1n, 0n)')
    out+=f'''# An empty belt would take the silicon.
def {q}_refused(+h: Here, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +same: {{s == {S0} : Strip}}, +la: {LA}, +dry: Ov.Stuck({q}_oven(h), {W}), low: {LOWT}) -> T.Le(1n, Dr.rear(s_due({S0}))):
  match low:
    case Inl{{x}}:
      (m, r) = x
      r
    case Inr{{+x}}:
      +none = {{M.fst({{Dr.many(s_due({S0})) == 0n : Nat}}, {{s_low({S0}) == M.one() : U32}}, x) : {{Dr.many(s_due({S0})) == 0n : Nat}}}}
      +one = {{M.snd({{Dr.many(s_due({S0})) == 0n : Nat}}, {{s_low({S0}) == M.one() : U32}}, x) : {{s_low({S0}) == M.one() : U32}}}}
      +bare = {{bare_row({OV}, {D['c']}n, M.Silicon{{}}, s_due({S0}), s_load({S0}), lane_row({OV}, {D['c']}n, {D['j']}n, M.Silicon{{}}, {S0}, la), none) : {{s_load({S0}) == M.Empty{{}} : M.Load}}}}
      +no = {{{pre_}Lu.not_one({way}, near(e_l({EE}), {i}n, base_{q}()), plan({EE}), B.cells_of({W}), B.plain({i}n), M.Silicon{{}},
        Lu.in_order({way}, B.row_at(B.orders_of(e_l({EE})), {i}n), base_{q}(), {at}), dry){post_} : {{B.taken({BI('s_low(s)','s_load(s)')}) == False{{}} : Bool}}}}
      +no1 = {{(%same : {{B.taken({BI('s_low(_)','s_load(_)')}) == False{{}} : Bool}}
        no) : {{B.taken({BI(f's_low({S0})',f's_load({S0})')}) == False{{}} : Bool}}}}
      +no2 = {{(%one : {{B.taken({BI('_',f's_load({S0})')}) == False{{}} : Bool}}
        no1) : {{B.taken({BI('M.one()',f's_load({S0})')}) == False{{}} : Bool}}}}
      Empty.absurd(T.Le(1n, Dr.rear(s_due({S0}))), A.true_false((%bare : {{B.taken({BI('M.one()','_')}) == False{{}} : Bool}}
        no2)))

def {q}_held(+h: Here, n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gr: {N}Grew({OV}, n, {S0}, s, woke), +la: {LA}, +low: {LOWT}, dry: St.OneOf(T.Le(1n, n), Ov.Stuck({q}_oven(h), {W}))) -> {RES}:
  match n dry:
    case 0n Inl{{x}}:
      Empty.absurd({R0}, A.false_true(x))
    case 0n Inr{{+x}}:
      Inr{{{q}_refused(h, s, woke, g1, g2, g7, M.fst({{s == {S0} : Strip}}, {{woke == False{{}} : Bool}}, gr), la, x, low)}}
    case 1n++m x:
      Inl{{A.zero_le(m)}}

def {q}_wait(+h: Here, +n: Nat, +s: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides, +gr: {N}Grew({OV}, n, {S0}, s, woke), +la: {LA}, +low: {LOWT}, +fire: Bool, +m: Nat,
  x: St.OneOf({{fire == False{{}} : Bool}}, St.OneOf({{m == 0n : Nat}}, St.OneOf(T.Le(1n, n), Ov.Stuck({q}_oven(h), {W}))))) -> St.OneOf({{fire == False{{}} : Bool}}, St.OneOf({{m == 0n : Nat}}, {RES})):
  match x:
    case Inl{{y}}:
      Inl{{y}}
    case Inr{{Inl{{y}}}}:
      Inr{{Inl{{y}}}}
    case Inr{{Inr{{y}}}}:
      Inr{{Inr{{{q}_held(h, n, s, woke, g1, g2, g7, gr, la, low, y)}}}}

'''
    T3=f'Con{{{i}n, rest}}'; H=f'set_out(e, z, rest)'; p=f'z_{q}(z)'
    READY=f'Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made({p}), 10n))'
    BK=f'Books(e_t(e), {p}, {READY}, n, lf, did, fin, a, s, m, q)'
    GO=lambda w:f'Holds(e, f, B.settle({i}n, B.Moved{{B.Smelt{{a, s, m, q, turn}}, {w}}}))'
    HD=f'+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, {T3})'
    NUM='+a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat'
    oo={'out':(2,"Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z))))","Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z)))))",'o6'),'side':(1,'Nat.mul(34n, p_made(z_c(z)))','Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z))))','o10')}[ln]
    LOW=f"outlet_low(e, {oo[0]}n, z_{ln}(z), {D['vv']}(z), {D['ll']}(z), {oo[1]}, {oo[2]}, Or.tally({T3}, {bi}n), facts_{oo[3]}(e, 1n+f, z, {T3}, facts))"
    WAIT=lambda w: f'St.OneOf({{B.fire_of(e_k(e)) == False{{}} : Bool}}, St.OneOf({{m == 0n : Nat}}, St.OneOf(T.Le(1n, n), Ov.Stuck({q}_oven({H}), {w}))))'
    WW=f'{ln}_work({H}, st, woke, g1, g2, g7)'
    AT=f'{H}, n, w, st, woke, g1, g2, g7, x'
    z2=V.FIN[q]['z2'].replace('ca, sn, ma, qa, tu','a, s, m, q, turn'); 
    PARA=V.FIN[q]['PARA'].replace('ca, sn, ma, qa, tu','a, s, m, q, turn')
    OV_=f"e_o(e), {D['v']}(e)"
    out+=f'''def {q}_closes({HD}, {NUM}, +w: B.Work, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +b: {BK}, i: {N}Went({H}, n, w), +wait: {WAIT('w')}) -> {GO('w')}:
  (+st, i1) = i
  (+woke, i2) = i1
  (+g1, i3) = i2
  (+g2, i4) = i3
  (+g7, x0) = i4
  +x = x0
  +ew = {{{N.lower()}at_is({AT}) : {{w == {WW} : B.Work}}}}
  +gr = {{{N.lower()}at_grew({AT}) : {N}Grew({OV_}, n, z_{ln}(z), st, woke)}}
  +wait1 = {{(%ew : {WAIT('_')}
    wait) : {WAIT(WW)}}}
  %Equal.sym(B.Work, w, {WW}, ew) : {GO('_')}
  ({z2}, (M.wake(woke, {bi}n, rest), ({{==}}, (gear, {q}_facts({PARA}, gear, facts, b, gr,
    {q}_wait({H}, n, st, woke, g1, g2, g7, gr, facts_{ln}(e, 1n+f, z, {T3}, facts), {LOW}, B.fire_of(e_k(e)), m, wait1))))))

def {q}_opens({HD}, {NUM}, +w: B.Work, x: {Q}Done({H}, {p}, {READY}, B.fire_of(e_k(e)), B.Moved{{B.Smelt{{a, s, m, q, turn}}, w}})) -> {GO('w')}:
  (+n, x1) = x
  (+lf, x2) = x1
  (+did, x3) = x2
  (+fin, x4) = x3
  (b, x5) = x4
  (i, wait) = x5
  {q}_closes(e, f, z, rest, gear, facts, a, s, m, q, turn, w, n, lf, did, fin, b, i, wait)

def {q}_ends({HD}, r: B.Moved, x: {Q}Done({H}, {p}, {READY}, B.fire_of(e_k(e)), r)) -> Holds(e, f, B.settle({i}n, r)):
  match r x:
    case B.Moved{{B.Smelt{{+a, +s, +m, +q, +turn}}, +w}} y:
      {q}_opens(e, f, z, rest, gear, facts, a, s, m, q, turn, w, y)
'''+''.join(f"    case B.Moved{{{c}, +w}} y:\n      Empty.absurd(Holds(e, f, B.settle({i}n, B.Moved{{{c.replace('+','')}, w}})), y)\n" for c in ctrs)+'\n'
    OA=f'plan(e), e_k(e), {i}n, near(e_l(e), {i}n, base_{q}())'; G='Cr.gain(e_t(e))'; F='Cr.full(e_t(e))'
    W0=f'B.Work{{cells(z), z_done(z), rest, z_sold(z), False{{}}, False{{}}}}'
    wide={'out':'gear_wide(e, gear)','side':'gear_broad(e, gear)'}[ln]
    COOK=f'B.dump(B.fire_of(e_k(e)), {OA}, B.cook({READY}, p_coal({p}), p_sand({p}), p_made({p}), p_prog({p}), p_turn({p}), {G}, {F}, {OA}, {W0}))'
    OAh='Ov.parts_of(%s_oven(h)), Ov.tick_of(%s_oven(h)), Ov.me_of(%s_oven(h)), Ov.near_of(%s_oven(h))'%(q,q,q,q); TT='e_t(h_e(h))'
    out+=f'''def {q}_fires(+h: Here, +ready: Bool, +fire: Bool, p: Pot, +c: Cr.Craft({TT}, p_left(p), p_prog(p)), +w: B.Work, +i: {N}Went(h, 0n, w)) ->
    {Q}Done(h, p, ready, fire, B.dump(fire, {OAh}, B.cook(ready, p_coal(p), p_sand(p), p_made(p), p_prog(p), p_turn(p), Cr.gain({TT}), Cr.full({TT}), {OAh}, w))):
  match p:
    case Pot{{+x, +y, +k, +g, +u, +l, +sn, +dd}}:
      {q}_burns(h, ready, fire, x, y, k, g, u, l, sn, dd, c, w, i)

def {q}_seen({HD.replace(f', +gear: Gear(e), +facts: Facts(e, 1n+f, z, {T3})','')}) -> {{B.settle({i}n, {COOK}) == B.visit(List.get(&2, B.Cell, cells(z), {i}n), List.get(&2, B.Part, plan(e), {i}n), plan(e), e_k(e), {i}n, {W0}) : B.Work}}:
  {{==}}

def {q}_visit({HD}) -> Holds(e, f, B.visit(List.get(&2, B.Cell, cells(z), {i}n), List.get(&2, B.Part, plan(e), {i}n), plan(e), e_k(e), {i}n, {W0})):
  %{q}_seen(e, f, z, rest) : Holds(e, f, _)
  {q}_ends(e, f, z, rest, gear, facts, {COOK},
    {q}_fires({H}, {READY}, B.fire_of(e_k(e)), {p},
      potok_craft(e_t(e), e_p{q}(e), {p}, facts_{q}(e, 1n+f, z, {T3}, facts)), {W0},
      (z_{ln}(z), (False{{}}, (z_f1(z), (z_f2(z), (z_f7(z), ({{==}}, ({wide}, (facts_{ln}(e, 1n+f, z, {T3}, facts), ({{==}}, {{==}})))))))))))

'''
open('w.bend','w').write(out)
