from zed import *
from p import LN
import re
out='''
# ---- A visit to a smelter keeps the facts ----

def warm_on(-W: Data, +x: Nat, +y: Nat, +le: T.Le(x, y), h: St.OneOf(W, T.Le(y, 598n))) -> St.OneOf(W, T.Le(x, 598n)):
  match h:
    case Inl{k}:
      Inl{k}
    case Inr{k}:
      Inr{A.le_trans(x, y, 598n, le, k)}

def three_most(+o: U32, +v: Nat, +c: Nat, +it: M.Item, d: Dr.Due, load: M.Load, r: Dr.Row(o, v, c, it, d, load)) -> T.Le(Dr.many(d), 3n):
  match d:
    case Dr.D0{}:
      {==}
    case Dr.D1{e}:
      {==}
    case Dr.D2{e, f}:
      {==}
    case Dr.D3{e, f, h}:
      {==}

def is_same(+x: Nat, +y: Nat, +e: {x == y : Nat}) -> T.Le(y, x):
  A.le_of_eq(y, x, Equal.sym(Nat, x, y, e))

'''
FIN={}
OUTARGS=lambda t: f"z_out(z), z_v(z), {C.MADE}, {C.SPARE}, Or.tally({t}, 4n), Or.tally(z_done(z), 4n)"
def two(d): return f"({d['a']}+{d['b']})"
def heavy(k,it,top,h1,h2,env):
    ts=[env[t] for t in it.split('+')]
    return f"heavy_{'c' if k==40 else 's'}(items({', '.join(ts)}), lefts(z), {L(f'{it} <= {top}',h1,env)}, {L('la+lb <= 78',h2,env)})"
def coal(xa,la): return f"40*({xa['a']}+{xa['b']}+w6)+({la['a']}+{la['b']})"
def sand(xa,la): return f"20*({xa['a']}+{xa['b']}+w2)+({la['a']}+{la['b']})"
for q in POT:
    D=LN[q]; N=q.upper(); i=POT[q]; o1='b' if q=='a' else 'a'
    T3=f'Con{{{i}n, rest}}'; FA=f'e, 1n+f, z, {T3}, facts'
    ff=lambda x: f'facts_{x}({FA})'
    od=lambda x: f'ord_{x}(1n+f, z, {T3}, od)'
    p=f'z_{q}(z)'; READY=f'Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made({p}), 10n))'
    BA=f'e_t(e), {p}, {READY}, n, lf, did, fin, ca, sn, ma, qa'; bk=lambda x: f'books_{x}({BA}, b)'
    OV='e_o(e), e_u(e)'; S0='z_out(z)'
    NEWP='Pot{ca, sn, ma, qa, tu, lf, True{}, did}'
    z2=zw(**{q:NEWP,'f':'g','out':'st','done':f'Con{{{i}n, z_done(z)}}'})
    T2='M.wake(woke, 4n, rest)'
    PAR='+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g: B.Sides'
    PARA='e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g'
    O3='ab'
    X,Y,Lf,Dd,Mm,Ss=[{x:c+x for x in O3} for c in 'xyldks']
    env={}
    for x in O3:
        P=f'z_{x}(z)'
        env.update({'x'+x:f'p_coal({P})','y'+x:f'p_sand({P})','l'+x:f'p_left({P})','d'+x:f'p_did({P})','k'+x:f'p_made({P})','s'+x:f'M.ones(p_seen({P}))'})
    env.update(w6='Dr.many(s_due(z_coal(z)))',w2='Dr.many(s_due(z_sand(z)))',w4='Dr.many(s_due(z_out(z)))',sd='z_sold(z)',wn='Dr.many(s_due(st))')
    X2=dict(X);X2[q]='ca';Y2=dict(Y);Y2[q]='sn';L2=dict(Lf);L2[q]='lf';D2=dict(Dd);D2[q]='did';M2=dict(Mm);M2[q]='ma';S2=dict(Ss);S2[q]='1'
    dq,lq,xq,yq,mq,sq=[c+q for c in 'dlxyks']
    cx,sx=coal(X,Lf),sand(Y,Lf); cx2,sx2=coal(X2,L2),sand(Y2,L2)
    W,W2_=two(Dd),two(D2)
    z0=('%s <= 0'%dq,'dz'); s0z=('%s <= 0'%sq,'sz')
    pre=f'''  +od = {{{ff('ord')} : Ord(1n+f, z, {T3})}}
  +un = {{unseen(p_seen({p}), Or.tally(rest, {i}n), {od('q'+q)}) : {{p_seen({p}) == False{{}} : Bool}}}}
  +pk = {{{ff(q)} : PotOk(e_t(e), e_p{q}(e), {p})}}
  +ss = {{shift_start(e_t(e), p_seen({p}), p_did({p}), e_p{q}(e), p_prog({p}), un, potok_shift(e_t(e), e_p{q}(e), {p}, pk)) : M.Both({{p_did({p}) == 0n : Nat}}, {{p_prog({p}) == e_p{q}(e) : U32}})}}
  +dz = {{A.le_of_eq(p_did({p}), 0n, M.fst({{p_did({p}) == 0n : Nat}}, {{p_prog({p}) == e_p{q}(e) : U32}}, ss)) : T.Le(p_did({p}), 0n)}}
  +sz = {{(%Equal.sym(Bool, p_seen({p}), False{{}}, un) : T.Le(M.ones(_), 0n)
    {{==}}) : T.Le(M.ones(p_seen({p})), 0n)}}
'''
    cdn=L(f'{cx2} <= {cx}',[(f'40*(ca)+lf <= 40*({xq})+{lq}',bk('cy'))],env)
    sdn=L(f'{sx2} <= {sx}',[(f'20*(sn)+lf <= 20*({yq})+{lq}',bk('sy'))],env)
    cup=L(f'({cx})+{W} <= ({cx2})+{W2_}',[(f'40*({xq})+{lq} <= 40*(ca)+(lf+did)',bk('cx')),z0],env)
    sup=L(f'({sx})+{W} <= ({sx2})+{W2_}',[(f'20*({yq})+{lq} <= 20*(sn)+(lf+did)',bk('sx')),z0],env)
    WHY=f'Why(B.fire_of(e_k(e)), p_made({p}), ma, s_room(st))'
    SLT=f', +sl: Seal({NEWP}, z_sand(z))' if q=='a' else ''; SLA=', sl' if q=='a' else ''
    lim=lambda x: f'Cr.craft_most(e_t(e), p_left(z_{x}(z)), p_prog(z_{x}(z)), potok_craft(e_t(e), e_p{x}(e), z_{x}(z), {ff(x)}))'
    pc=lambda x,w: f'potok_{w}(e_t(e), e_p{x}(e), z_{x}(z), {ff(x)})'
    lane=lambda b,it,vv,c,j: f'three_most(e_o(e), {vv}(e), {c}n, M.{it}{{}}, s_due(z_{b}(z)), s_load(z_{b}(z)), lane_row(e_o(e), {vv}(e), {c}n, {j}n, M.{it}{{}}, z_{b}(z), {ff(b)}))'
    CXN='coal_x(z)'; SXN='sand_x(z)'
    OA=f'{OUTARGS(T3)}, {ff("o4")}'
    few=L(f'40*({mq}) <= 144',[('3*(r)+((40*(ka)+80*(kb))+3*(ov)) <= ((la+sa)+2*(lb+sb))+24',f'outlet_pot({OA})'),('la <= 39',lim('a')),('lb <= 39',lim('b')),('sa <= 1','ones_le(p_seen(z_a(z)))'),('sb <= 1','ones_le(p_seen(z_b(z)))')],dict(env,r='s_room(z_out(z))',ov='M.ones(z_v(z))'))
    out+=f'''def {q}_few(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, {T3})) -> T.Le(p_made({p}), 3n):
  few(p_made({p}), {few})

'''
    thr=[(f'x{o1} <= 10',pc(o1,'coal')),('w6 <= 3',lane('coal','Coal','e_v',5,12))]; ths=[(f'y{o1} <= 10',pc(o1,'sand')),('w2 <= 3',lane('sand','Sand','e_u',12,28))]
    lms=[(f'l{x} <= 39',lim(x)) for x in O3]
    CX2=f'coal_x({z2})'; SX2=f'sand_x({z2})'
    out+=f'''def {q}_short(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +facts: Facts(e, 1n+f, z, {T3}), +did: Nat,
  why: St.OneOf({{did == 1n : Nat}}, St.OneOf({{{READY} == False{{}} : Bool}}, St.OneOf(T.Le(p_coal({p}), 0n), T.Le(p_sand({p}), 1n))))) -> Stall(1n, did, {CXN}, {SXN}):
  match why:
    case Inl{{h}}:
      Inl{{is_same(did, 1n, h)}}
    case Inr{{Inl{{h}}}}:
      Inr{{Inl{{cold(B.warm_of(e_k(e)), p_made({p}), {CXN}, h, {q}_few(e, f, z, rest, facts), {ff('warm')})}}}}
    case Inr{{Inr{{Inl{{h}}}}}}:
      Inr{{Inl{{{heavy(40,'xa+xb+w6',13,[(f'{xq} <= 0','h')]+thr,lms,env)}}}}}
    case Inr{{Inr{{Inr{{h}}}}}}:
      Inr{{Inr{{{heavy(20,'ya+yb+w2',14,[(f'{yq} <= 1','h')]+ths,lms,env)}}}}}

'''
    TA=lambda d: 'Nat.add('+', '.join({'1':'1n'}.get(d[x],env.get(d[x],d[x])) for x in O3)+')'
    out+=f'''def stall_{q}(+z: Z, +did: Nat, +cx2: Nat, +sx2: Nat, +dz: T.Le(p_did({p}), 0n), +sz: T.Le(M.ones(p_seen({p})), 0n), +c: T.Le(cx2, {CXN}), +s: T.Le(sx2, {SXN}),
  one: Stall(1n, did, {CXN}, {SXN}), all: Stall(seens(z), works(z), {CXN}, {SXN})) -> Stall({TA(S2)}, {TA(D2)}, cx2, sx2):
  match one all:
    case Inl{{h}} Inl{{k}}:
      Inl{{{L(f'{two(S2)} <= {two(D2)}',[(f'{two(Ss)} <= {two(Dd)}','k'),('1 <= did','h'),z0],env)}}}
    case Inr{{Inl{{h}}}} k:
      Inr{{Inl{{A.le_trans(cx2, {CXN}, 598n, c, h)}}}}
    case Inr{{Inr{{h}}}} k:
      Inr{{Inr{{A.le_trans(sx2, {SXN}, 358n, s, h)}}}}
    case Inl{{h}} Inr{{Inl{{k}}}}:
      Inr{{Inl{{A.le_trans(cx2, {CXN}, 598n, c, k)}}}}
    case Inl{{h}} Inr{{Inr{{k}}}}:
      Inr{{Inr{{A.le_trans(sx2, {SXN}, 358n, s, k)}}}}

'''
    GRA=f'{OV}, n, {S0}, st, woke, gr'
    TI=lambda j: f'Or.tally({T2}, {j}n)'
    WS=lambda j: f'wake_same(woke, rest, 4n, {j}n, {{==}})'
    ATS=lambda j: f'is_same({TI(j)}, Or.tally(rest, {j}n), {WS(j)})'
    fc={x:ff(x) for x in FN}
    fc[q]='('+f"A.le_trans(ca, p_coal({p}), 10n, {bk('ca')}, {pc(q,'coal')}), (A.le_trans(sn, p_sand({p}), 10n, {bk('sa')}, {pc(q,'sand')}), ({bk('craft')}, shift_go(e_t(e), did, e_p{q}(e), p_prog({p}), qa, M.snd({{p_did({p}) == 0n : Nat}}, {{p_prog({p}) == e_p{q}(e) : U32}}, ss), {bk('shift')}))))"
    fc['stall']=f"stall_{q}(z, did, {CX2}, {SX2}, dz, sz, cdn, sdn, {q}_short(e, f, z, rest, facts, did, {bk('stall')}), {ff('stall')})"
    fc['warm']=f'warm_on({{B.warm_of(e_k(e)) == True{{}} : Bool}}, {CX2}, {CXN}, cdn, {ff("warm")})'
    fc['out']=f"{q}_lane_on({OV}, n, {S0}, st, woke, {ff('out')}, gr)"
    for nm,en,pp,full,aa,hh,up,xx,xx2,j,d in (('ci','coal',40,798,'e_ac','e_hc',cup,CXN,CX2,6,7),('si','sand',20,458,'e_as_','e_hs',sup,SXN,SX2,2,17)):
        fc[nm]=f'draw_on(e, {pp}n, {full}n, {aa}(e), {hh}(e), Nat.add({xx}, works(z)), Nat.add({xx2}, works({z2})), {d}n, z_{en}(z), Or.tally({T3}, {j}n), {TI(j)}, {up}, {ATS(j)}, {ff(nm)})'
    fc['age']=f'(%Equal.sym(Nat, {TI(2)}, Or.tally(rest, 2n), {WS(2)}) : Age(e_y0(e), e_y1(e), z_sand(z), _)\n    {ff("age")})'
    if q=='a': fc['seal']='sl'
    ROOM=f's_room({S0}), s_room(st)'
    SOFT=lambda x: f'soft(B.fire_of(e_k(e)), p_seen(z_{x}(z)), p_made(z_{x}(z)), z_v(z), e_lag(e), s_room({S0}), {ff("t"+x)})'
    SP2=C.SPARE.replace(f'p_left({p})','lf').replace(f'M.ones(p_seen({p}))','1n'); w8=40 if q=='a' else 80
    sp=lambda l,s:f"(({l['a']}+{s['a']})+2*({l['b']}+{s['b']}))"
    gw=L(f"{sp(Lf,Ss)}+{w8}*(fin) <= {sp(L2,S2)}",[(f'{lq}+40*(fin) <= 1+lf',bk('grow')),s0z],env)
    fc['o4']=(f'{q}_outlet({OV}, n, {S0}, st, woke, z_v(z), e_lag(e), p_made(z_a(z)), p_made(z_b(z)), {C.SPARE}, Or.tally(rest, 4n), Or.tally(z_done(z), 4n), ma, {SP2}, {TI(4)}, fin, gr, gear_lag(e, gear), '
      f'A.mul_le_mul_l({w8}n, Nat.add(ma, n), Nat.add(p_made({p}), fin), {bk("out")}), {gw}, wake_more(woke, rest, 4n, {{==}}), {SOFT("a")}, {SOFT("b")}, {ff("o4")})')
    fc['t'+q]=f'wait_new(B.fire_of(e_k(e)), p_made({p}), ma, z_v(z), e_lag(e), {ROOM}, {q}_more({GRA}), {SOFT(q)}, ev)'
    fc['t'+o1]=f'wait_on(B.fire_of(e_k(e)), p_seen(z_{o1}(z)), p_made(z_{o1}(z)), z_v(z), e_lag(e), {ROOM}, {q}_more({GRA}), {ff("t"+o1)})'
    si=f"({two(Mm)}+(w4+sd))"; si2=f"({two(M2)}+(wn+sd))"; siT=f'silicon({z2})'
    fc['kept']=(f'kept_on(e_t(e), e_h0(e), works(z), lefts(z), silicon(z), works({z2}), lefts({z2}), {siT}, fin, honest_le(e_t(e), Nat.add(did, lf), Nat.add(p_left({p}), Nat.mul(40n, fin)), Nat.add(works({z2}), lefts({z2})), Nat.add(Nat.add(works(z), lefts(z)), Nat.mul(40n, fin)), '
      + L(f'({two(D2)}+{two(L2)})+({lq}+40*(fin)) <= (did+lf)+(({two(Dd)}+{two(Lf)})+40*(fin))',[z0],env)+f", {bk('true')}), "
      + L(f'{si}+fin <= {si2}',[(f'{mq}+fin <= ma+n',bk('all')),('w4+n <= wn',f'is_same(Dr.many(s_due(st)), Nat.add(Dr.many(s_due({S0})), n), {q}_many_on({GRA}))')],env)+f', {ff("kept")})')
    NE=f'{q}_nap_on({GRA})'; NS='Nat.add(nods(s_nap(st)), M.ones(woke))'
    fc['ord']=f'cooked_{q}(f, z, rest, {NEWP}, st, woke, od, {{==}}, A.le_of_eq({NS}, nods(s_nap({S0})), {NE}), is_same({NS}, nods(s_nap({S0})), {NE}))'
    HEAD=f'''({PAR}, +gear: Gear(e), +facts: Facts(e, 1n+f, z, {T3}), +b: Books({BA}), +gr: {N}Grew({OV}, n, {S0}, st, woke), +ev: {WHY}{SLT}) -> '''
    CDN=f'''  +cdn = {{{cdn} : T.Le({CX2}, {CXN})}}
  +sdn = {{{sdn} : T.Le({SX2}, {SXN})}}
'''
    def at_new(t): return re.sub(r'\b(z|todo|n)\b',lambda m:{'z':z2,'todo':T2,'n':'f'}[m[1]],t)
    for x in FN:
        if fc[x]==ff(x): continue
        body=fc[x]; bind=''
        used=lambda w: re.search(r'\b%s\b'%w,body)
        if any(used(w) for w in ('dz','sz','ss','od')): bind=pre
        if used('cdn') or used('sdn'): bind+=CDN
        out+=f'def {q}_new_{x}'+HEAD+at_new(dict(C.FACTS)[x])+':\n'+bind+'  '+body+'\n\n'
        fc[x]=f'{q}_new_{x}({PARA}, gear, facts, b, gr, ev{SLA})'
    out+=f'def {q}_facts'+HEAD+f'Facts(e, f, {z2}, {T2}):\n  '+tup([fc[x] for x in FN])+'\n\n'
    FIN[q]=dict(z2=z2,T2=T2,PARA=PARA,WHY=WHY)
if __name__=='__main__': open('v.bend','w').write(out)
