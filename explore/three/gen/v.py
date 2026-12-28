from zed import *
from p import LN
out='''
# ---- A visit to a smelter keeps the facts ----

def low_same(+x: Nat, +y: Nat, +b: Bool, +e: {x == Nat.add(y, M.ones(b)) : Nat}) -> T.Le(y, x):
  %Equal.sym(Nat, x, Nat.add(y, M.ones(b)), e) : T.Le(y, _)
  '''+L('y <= y+b1',[],dict(b1='M.ones(b)'))+'''

def is_same(+x: Nat, +y: Nat, +e: {x == y : Nat}) -> T.Le(y, x):
  A.le_of_eq(y, x, Equal.sym(Nat, x, y, e))

'''
FIN={}
def heavy(k,it,top,_,h1,h2,goal,most,env):
    ts=[env[t] for t in it.split('+')]
    return f"heavy_{'c' if k==40 else 's'}(items({', '.join(ts)}), lefts(z), {L(f'{it} <= {top}',h1,env)}, {L('la+lb+lc <= 117',h2,env)})"
O3='abc'
def coal(xa,la,w='w8'): # x-atoms dict
    return f"40*({xa['a']}+{xa['b']}+{xa['c']}+{w})+({la['a']}+{la['b']}+{la['c']})"
def sand(xa,la,w='w9'):
    return f"20*({xa['a']}+{xa['b']}+{xa['c']}+{w})+({la['a']}+{la['b']}+{la['c']})"
def tri(d): return f"({d['a']}+{d['b']}+{d['c']})"
for q in 'abc':
    ln='side' if q=='c' else 'out'; D=LN[ln]; N=ln.capitalize(); i=POT[q]; bi=D['i']; other=[x for x in 'abc' if x!=q]
    T3=f'Con{{{i}n, rest}}'; FA=f'e, 1n+f, z, {T3}, facts'
    ff=lambda x: f'facts_{x}({FA})'
    od=lambda x: f'ord_{x}(1n+f, z, {T3}, od)'
    p=f'z_{q}(z)'; READY=f'Bool.and(B.warm_of(e_k(e)), Nat.is_lt(p_made({p}), 10n))'
    BA=f'e_t(e), {p}, {READY}, n, lf, did, fin, ca, sn, ma, qa'; bk=lambda x: f'books_{x}({BA}, b)'
    OV=f"e_o(e), {D['v']}(e)"; S0=f'z_{ln}(z)'
    NEWP='Pot{ca, sn, ma, qa, tu, lf, True{}, did}'
    v0=f"{D['vv']}(z)"; l0=f"{D['ll']}(z)"
    z2=zw(**{q:NEWP,'f1':'g1','f2':'g2','f7':'g7',ln:'st','done':f'Con{{{i}n, z_done(z)}}',D['vn']:f'gets(n, {v0})',D['lnn']:f'lays(n, {l0})'})
    T2=f'M.wake(woke, {bi}n, rest)'
    PAR=f'+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +n: Nat, +lf: Nat, +did: Nat, +fin: Nat, +ca: Nat, +sn: Nat, +ma: Nat, +qa: U32, +tu: Nat, +st: Strip, +woke: Bool, +g1: B.Sides, +g2: B.Sides, +g7: B.Sides'
    PARA='e, f, z, rest, n, lf, did, fin, ca, sn, ma, qa, tu, st, woke, g1, g2, g7'
    # atoms
    X={x:'x'+x for x in O3}; Y={x:'y'+x for x in O3}; Lf={x:'l'+x for x in O3}; Dd={x:'d'+x for x in O3}; Mm={x:'m'+x for x in O3}; Ss={x:'s'+x for x in O3}
    env={}
    for x in O3:
        P=f'z_{x}(z)'
        env.update({'x'+x:f'p_coal({P})','y'+x:f'p_sand({P})','l'+x:f'p_left({P})','d'+x:f'p_did({P})','m'+x:f'p_made({P})','s'+x:f'M.ones(p_seen({P}))'})
    env.update(w8='Dr.many(s_due(z_coal(z)))',w9='Dr.many(s_due(z_sand(z)))',w6='Dr.many(s_due(z_out(z)))',w10='Dr.many(s_due(z_side(z)))',sd='z_sold(z)',w2='Dr.many(s_due(st))')
    X2=dict(X);X2[q]='ca';Y2=dict(Y);Y2[q]='sn';L2=dict(Lf);L2[q]='lf';D2=dict(Dd);D2[q]='did';M2=dict(Mm);M2[q]='ma';S2=dict(Ss);S2[q]='1'
    dq,lq,xq,yq,mq,sq='d'+q,'l'+q,'x'+q,'y'+q,'m'+q,'s'+q
    cx,sx=coal(X,Lf),sand(Y,Lf); cx2,sx2=coal(X2,L2),sand(Y2,L2)
    W,W2_=tri(Dd),tri(D2)
    z0=('%s <= 0'%dq,'dz'); s0z=('%s <= 0'%sq,'sz')
    pre=f'''  +od = {{{ff('ord')} : Ord(1n+f, z, {T3})}}
  +un = {{unseen(p_seen({p}), Or.tally(rest, {i}n), {od('q'+q)}) : {{p_seen({p}) == False{{}} : Bool}}}}
  +pk = {{{ff(q)} : PotOk(e_t(e), e_p{q}(e), {p})}}
  +ss = {{shift_start(e_t(e), p_seen({p}), p_did({p}), e_p{q}(e), p_prog({p}), un, potok_shift(e_t(e), e_p{q}(e), {p}, pk)) : M.Both({{p_did({p}) == 0n : Nat}}, {{p_prog({p}) == e_p{q}(e) : U32}})}}
  +dz = {{A.le_of_eq(p_did({p}), 0n, M.fst({{p_did({p}) == 0n : Nat}}, {{p_prog({p}) == e_p{q}(e) : U32}}, ss)) : T.Le(p_did({p}), 0n)}}
  +sz = {{(%Equal.sym(Bool, p_seen({p}), False{{}}, un) : T.Le(M.ones(_), 0n)
    {{==}}) : T.Le(M.ones(p_seen({p})), 0n)}}
'''
    G='gear_%s(e, gear)'
    cdn=L(f'{cx2} <= {cx}',[(f'40*(ca)+lf <= 40*({xq})+{lq}','books_cy(%s, b)'%BA)],env)
    sdn=L(f'{sx2} <= {sx}',[(f'20*(sn)+lf <= 20*({yq})+{lq}','books_sy(%s, b)'%BA)],env)
    cup=L(f'({cx})+{W} <= ({cx2})+{W2_}',[(f'40*({xq})+{lq} <= 40*(ca)+(lf+did)','books_cx(%s, b)'%BA),z0],env)
    sup=L(f'({sx})+{W} <= ({sx2})+{W2_}',[(f'20*({yq})+{lq} <= 20*(sn)+(lf+did)','books_sx(%s, b)'%BA),z0],env)
    HX=lambda: f'+facts: Facts(e, 1n+f, z, {T3}), +b: Books({BA})'
    # small lemmas on the state
    lim=lambda x: f'Cr.craft_most(e_t(e), p_left(z_{x}(z)), p_prog(z_{x}(z)), potok_craft(e_t(e), e_p{x}(e), z_{x}(z), {ff(x)}))'
    pc=lambda x,w: f'potok_{w}(e_t(e), e_p{x}(e), z_{x}(z), {ff(x)})'
    lane=lambda b,it,vv,c,j: f'three_most(e_o(e), {vv}(e), {c}n, M.{it}{{}}, s_due(z_{b}(z)), s_load(z_{b}(z)), lane_row(e_o(e), {vv}(e), {c}n, {j}n, M.{it}{{}}, z_{b}(z), {ff(b)}))'
    limits=lambda g: L(g,[],env)
    CXN='coal_x(z)'; SXN='sand_x(z)'
    o1,o2=other
    if ln=='out':
        R1=f"2*(r)+(36*(ma+mb)+2*(ov)) <= ((la+lb)+(sa+sb))+2*(l0)"; 
        fewp=L('36*(ma+mb) <= 88',[(R1,f"outlet_pot(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally({T3}, 6n), {ff('o6')})"),('la <= 39',lim('a')),('lb <= 39',lim('b')),('sa <= 1','ones_le(p_seen(z_a(z)))'),('sb <= 1','ones_le(p_seen(z_b(z)))'),
          ('l0 <= lg',f"outlet_lag(e, 2n, z_out(z), z_v6(z), z_l6(z), Nat.mul(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z)))), Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z))))), Or.tally({T3}, 6n), {ff('o6')})"),('lg <= 4',G%'lag')],dict(env,r='Dr.rear(s_due(z_out(z)))',ov='M.ones(z_v6(z))',l0='z_l6(z)',lg='e_lag(e)'))
        FEW=L(f'{mq} <= 2',[('ma+mb <= 2',f'few(36n, Nat.add(p_made(z_a(z)), p_made(z_b(z))), {{==}}, {fewp})')],env)
    else:
        OA=f"e, 1n, z_side(z), z_v10(z), z_l10(z), Nat.mul(34n, p_made(z_c(z))), Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z)))), Or.tally({T3}, 10n), {ff('o10')}"
        fewp=L('34*(mc) <= 88',[("1*(r)+(34*(mc)+1*(ov)) <= (lc+sc)+1*(l0)",f'outlet_pot({OA})'),('lc <= 39',lim('c')),('sc <= 1','ones_le(p_seen(z_c(z)))'),('l0 <= lg',f'outlet_lag({OA})'),('lg <= 4',G%'lag')],dict(env,r='Dr.rear(s_due(z_side(z)))',ov='M.ones(z_v10(z))',l0='z_l10(z)',lg='e_lag(e)'))
        FEW=f'few(34n, p_made(z_c(z)), {{==}}, {fewp})'
    out+=f'''def {q}_few(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, {T3})) -> T.Le(p_made({p}), 2n):
  {FEW}

'''
    three=[(f'x{o1} <= 10',pc(o1,'coal')),(f'x{o2} <= 10',pc(o2,'coal')),('w8 <= 3',lane('coal','Coal','e_v',5,12))]+[(f'l{x} <= 39',lim(x)) for x in O3]
    threes=[(f'y{o1} <= 10',pc(o1,'sand')),(f'y{o2} <= 10',pc(o2,'sand')),('w9 <= 3',lane('sand','Sand','e_v',5,12))]+[(f'l{x} <= 39',lim(x)) for x in O3]
    STN=f'Stall({tri(S2)}, works2, cx2, sx2)'
    CX2=f'coal_x({z2})'; SX2=f'sand_x({z2})'
    def nadd(t): return ''
    out+=f'''def {q}_short(+e: Env, +f: Nat, +z: Z, +rest: +List<Nat>, +gear: Gear(e), +facts: Facts(e, 1n+f, z, {T3}), +did: Nat,
  why: St.OneOf({{did == 1n : Nat}}, St.OneOf({{{READY} == False{{}} : Bool}}, St.OneOf(T.Le(p_coal({p}), 0n), T.Le(p_sand({p}), 1n))))) -> Stall(1n, did, {CXN}, {SXN}):
  match why:
    case Inl{{h}}:
      Inl{{is_same(did, 1n, h)}}
    case Inr{{Inl{{h}}}}:
      Inr{{Inl{{cold(B.warm_of(e_k(e)), p_made({p}), {CXN}, h, {q}_few(e, f, z, rest, gear, facts), {ff('warm')})}}}}
    case Inr{{Inr{{Inl{{h}}}}}}:
      Inr{{Inl{{{heavy(40,'xa+xb+xc+w8',23,'(la+lb+lc) <= 117',[(f'{xq} <= 0','h')]+three[:3],three[3:],cx,1037,env)}}}}}
    case Inr{{Inr{{Inr{{h}}}}}}:
      Inr{{Inr{{{heavy(20,'ya+yb+yc+w9',24,'',[(f'{yq} <= 1','h')]+threes[:3],threes[3:],sx,597,env)}}}}}

'''
    def ty(ts): return None
    TA=lambda d: 'three('+', '.join({'1':'1n'}.get(d[x],env.get(d[x],d[x])) for x in O3)+')'
    out+=f'''def stall_{q}(+z: Z, +did: Nat, +cx2: Nat, +sx2: Nat, +dz: T.Le(p_did({p}), 0n), +sz: T.Le(M.ones(p_seen({p})), 0n), +c: T.Le(cx2, {CXN}), +s: T.Le(sx2, {SXN}),
  one: Stall(1n, did, {CXN}, {SXN}), all: Stall(seens(z), works(z), {CXN}, {SXN})) -> Stall({TA(S2)}, {TA(D2)}, cx2, sx2):
  match one all:
    case Inl{{h}} Inl{{k}}:
      Inl{{{L(f'{tri(S2)} <= {tri(D2)}',[(f'{tri(Ss)} <= {tri(Dd)}','k'),('1 <= did','h'),z0],env)}}}
    case Inr{{Inl{{h}}}} k:
      Inr{{Inl{{A.le_trans(cx2, {CXN}, 1037n, c, h)}}}}
    case Inr{{Inr{{h}}}} k:
      Inr{{Inr{{A.le_trans(sx2, {SXN}, 597n, s, h)}}}}
    case Inl{{h}} Inr{{Inl{{k}}}}:
      Inr{{Inl{{A.le_trans(cx2, {CXN}, 1037n, c, k)}}}}
    case Inl{{h}} Inr{{Inr{{k}}}}:
      Inr{{Inr{{A.le_trans(sx2, {SXN}, 597n, s, k)}}}}

'''
    MO=f'{ln}_many_on({OV}, n, {S0}, st, woke, gr)'
    TI=lambda j: f'Or.tally({T2}, {j}n)'
    ATS=lambda j: f'is_same({TI(j)}, Or.tally(rest, {j}n), wake_same(woke, rest, {bi}n, {j}n, {{==}}))' if j!=bi else f'low_same({TI(j)}, Or.tally(rest, {j}n), woke, wake_more(woke, rest, {j}n, {{==}}))'
    fc={x:ff(x) for x in FN}
    fc[q]='('+f"A.le_trans(ca, p_coal({p}), 10n, {bk('ca')}, {pc(q,'coal')}), (A.le_trans(sn, p_sand({p}), 10n, {bk('sa')}, {pc(q,'sand')}), ({bk('craft')}, shift_go(e_t(e), did, e_p{q}(e), p_prog({p}), qa, M.snd({{p_did({p}) == 0n : Nat}}, {{p_prog({p}) == e_p{q}(e) : U32}}, ss), {bk('shift')}))))"
    fc['stall']=f"stall_{q}(z, did, {CX2}, {SX2}, dz, sz, cdn, sdn, {q}_short(e, f, z, rest, gear, facts, did, {bk('stall')}), {ff('stall')})"
    fc['warm']=f'warm_on({{B.warm_of(e_k(e)) == True{{}} : Bool}}, {CX2}, {CXN}, cdn, {ff("warm")})'
    fc[ln]=f"{ln}_lane_on({OV}, n, {S0}, st, woke, {ff(ln)}, gr)"
    for nm,en,pp,full,aa,hh,up,xx,xx2,j in (('ci','coal',40,1237,'e_ac','e_hc',cup,CXN,CX2,8),('si','sand',20,697,'e_as_','e_hs',sup,SXN,SX2,9)):
        fc[nm]=f'draw_on(e, {pp}n, {full}n, {aa}(e), {hh}(e), Nat.add({xx}, works(z)), Nat.add({xx2}, works({z2})), z_{en}(z), Or.tally({T3}, {j}n), {TI(j)}, {up}, {ATS(j)}, {ff(nm)})'
    # outlets
    for o_,Dn in (('o6','out'),('o10','side')):
        DD=LN[Dn]; k,u,bj=DD['k'],DD['u'],DD['i']
        MT='Nat.add(p_made(z_a(z)), p_made(z_b(z)))' if Dn=='out' else 'p_made(z_c(z))'
        ST='Nat.add(Nat.add(p_left(z_a(z)), p_left(z_b(z))), Nat.add(M.ones(p_seen(z_a(z))), M.ones(p_seen(z_b(z)))))' if Dn=='out' else 'Nat.add(p_left(z_c(z)), M.ones(p_seen(z_c(z))))'
        v_,l_=DD['vv']+'(z)',DD['ll']+'(z)'
        if Dn==ln:
            s_=lambda t: t.replace(f'p_made({p})','ma').replace(f'p_left({p})','lf').replace(f'M.ones(p_seen({p}))','1n')
            MM2,ST2=s_(MT),s_(ST)
            if Dn=='out':
                me=dict(m1='p_made(z_a(z))',m2='p_made(z_b(z))')
                fl=L("(ma+m2)+n <= (m1+m2)+fin",[('ma+n <= m1+fin',bk('out'))],me) if q=='a' else L("(m1+ma)+n <= (m1+m2)+fin",[('ma+n <= m2+fin',bk('out'))],me)
                sp=lambda l,s:f"(({l['a']}+{l['b']})+({s['a']}+{s['b']}))"
                gw=L(f"{sp(Lf,Ss)}+40*(fin) <= {sp(L2,S2)}",[(f'{lq}+40*(fin) <= 1+lf',bk('grow')),s0z],env)
            else:
                fl=bk('out'); gw=L("(lc+sc)+40*(fin) <= lf+1",[(f'{lq}+40*(fin) <= 1+lf',bk('grow')),s0z],env)
            fc[o_]=f'{ln}_outlet(e, n, {S0}, st, woke, {v_}, {l_}, {MT}, {ST}, Or.tally({T3}, {bj}n), {MM2}, {ST2}, {TI(bj)}, fin, gr, {G%"lag"}, A.mul_le_mul_l({u}n, Nat.add({MM2}, n), Nat.add({MT}, fin), {fl}), {gw}, {ATS(bj)}, {ff(o_)})'
        else:
            oa=f'e, {k}n, z_{Dn}(z), {v_}, {l_}, Nat.mul({u}n, {MT}), {ST}, Or.tally({T3}, {bj}n), {ff(o_)}'
            fc[o_]=f'(outlet_low({oa}), (outlet_pot({oa}), (phase_on({v_}, {l_}, Dr.many(s_due(z_{Dn}(z))), Or.tally({T3}, {bj}n), {TI(bj)}, {ATS(bj)}, outlet_phase({oa})), outlet_lag({oa}))))'
    SAME=f'{ln}_same({OV}, n, {S0}, st, woke, gr)'
    RR=f'Dr.rear(s_due({S0})), Dr.rear(s_due(st))'
    fc['t'+q]=f'timer_new(B.fire_of(e_k(e)), ma, {v0}, n, {RR}, {SAME}, ev)'
    if ln=='out':
        o=other[0] if other[0]!='c' else other[1]; o='b' if q=='a' else 'a'
        fc['t'+o]=f'timer_on(B.fire_of(e_k(e)), p_seen(z_{o}(z)), p_made(z_{o}(z)), {v0}, n, {RR}, {SAME}, {ff("t"+o)})'
    w6n,w10n=('w2','w10') if ln=='out' else ('w6','w2'); wk='w6' if ln=='out' else 'w10'
    env3=dict(env); env3[mq]=f'p_made({p})'
    # rename made atoms to avoid clash with new ma
    MA={x:'k'+x for x in O3}; 
    for x in O3: env3['k'+x]=f'p_made(z_{x}(z))'
    env3['ma']='ma'; MB=dict(MA); MB[q]='ma'
    si=f"({tri(MA)}+(w6+w10+sd))"; si2=f"({tri(MB)}+({w6n}+{w10n}+sd))"
    pass
    siT=f'silicon({z2})'
    fc['kept']=(f'kept_on(e_t(e), e_h0(e), works(z), lefts(z), silicon(z), works({z2}), lefts({z2}), {siT}, fin, honest_le(e_t(e), Nat.add(did, lf), Nat.add(p_left({p}), Nat.mul(40n, fin)), Nat.add(works({z2}), lefts({z2})), Nat.add(Nat.add(works(z), lefts(z)), Nat.mul(40n, fin)), '
      + L(f'({tri(D2)}+{tri(L2)})+({lq}+40*(fin)) <= (did+lf)+(({tri(Dd)}+{tri(Lf)})+40*(fin))',[],env)+f", {bk('true')}), "
      + L(f'{si}+fin <= {si2}',[(f'k{q}+fin <= ma+n',bk('all')),(f'{wk}+n <= w2',f'A.le_of_eq(Nat.add(Dr.many(s_due({S0})), n), Dr.many(s_due(st)), Equal.sym(Nat, Dr.many(s_due(st)), Nat.add(Dr.many(s_due({S0})), n), {MO}))')],env3)+f', {ff("kept")})')
    NE=f'{ln}_nap_on({OV}, n, {S0}, st, woke, gr)'; NS=f'Nat.add(nods(s_nap(st)), M.ones(woke))'
    POTL='Pot{ca, sn, ma, qa, tu, lf, True{}, did}'
    fc['ord']=f'cooked_{q}(f, z, rest, {POTL}, st, woke, od, {{==}}, A.le_of_eq({NS}, nods(s_nap({S0})), {NE}), is_same({NS}, nods(s_nap({S0})), {NE}))'
    HEAD=f'''({PAR}, +gear: Gear(e), {HX()}, +gr: {N}Grew({OV}, n, {S0}, st, woke),
  +ev: St.OneOf({{B.fire_of(e_k(e)) == False{{}} : Bool}}, St.OneOf({{ma == 0n : Nat}}, St.OneOf(T.Le(1n, n), T.Le(1n, Dr.rear(s_due({S0}))))))) -> '''
    CDN=f'''  +cdn = {{{cdn} : T.Le({CX2}, {CXN})}}
  +sdn = {{{sdn} : T.Le({SX2}, {SXN})}}
'''
    import re
    def at_new(t): return re.sub(r'\b(z|todo|n)\b',lambda m:{'z':z2,'todo':T2,'n':'f'}[m[1]],t)
    for x in FN:
        if fc[x]==ff(x): continue
        body=fc[x]; bind=pre if any(w in body for w in ('dz','sz','ss','un)','od')) else ''
        if 'cdn' in body or 'sdn' in body: bind+=CDN
        out+=f'def {q}_new_{x}'+HEAD+at_new(dict(C.FACTS)[x])+':\n'+bind+'  '+body+'\n\n'
        fc[x]=f'{q}_new_{x}({PARA}, gear, facts, b, gr, ev)'
    out+=f'def {q}_facts'+HEAD+f'Facts(e, f, {z2}, {T2}):\n  '+tup([fc[x] for x in FN])+'\n\n'
    FIN[q]=dict(z2=z2,T2=T2,PARA=PARA)
out=out.replace('def low_same(','''def warm_on(-W: Data, +x: Nat, +y: Nat, +le: T.Le(x, y), h: St.OneOf(W, T.Le(y, 1037n))) -> St.OneOf(W, T.Le(x, 1037n)):
  match h:
    case Inl{k}:
      Inl{k}
    case Inr{k}:
      Inr{A.le_trans(x, y, 1037n, le, k)}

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

def low_same(''',1)
if __name__=='__main__': open('v.bend','w').write(out)
