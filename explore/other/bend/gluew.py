#!/usr/bin/env python3
"""The books of the sand half and three's statements about it, model/FiveSandGlue*.bend: gluew.py NAME... From explore/other/bend."""
import sys
from gluev import *
IMP.update(Du='FiveDusk',Bk='FiveSandGlueBook',Vi='FiveSandGlueVisit',Nw='FiveNew',Tk='FiveTick',Ex='FiveSandGlueRest',Tu='FiveTurns')
AT=dict(VP='Nat.mul(v, p)',NP='Nat.mul(n, p)',XP='Nat.mul(x, p)',DP='Nat.mul(dd, p)',WQ='Nat.mul(w, Nat.mul(p, 20n))',Q='Nat.mul(p, 20n)')
def put(t,m): return re.sub(r'(?<![\w.])(%s)(?![\w(])'%'|'.join(sorted(m,key=len,reverse=True)),lambda g:m[g.group(1)],t)
LAWS={}
def LA(name,hyps,goals,note=''):
    """a law about plain numbers: every goal line from the lines hyps"""
    vs=[]
    for l in hyps+goals:
        for v in re.findall(r'[a-z]\w*',l):
            if v not in vs:vs.append(v)
    pf={h:'h%d'%i for i,h in enumerate(hyps)};b=prove_lines(goals,pf)
    LAWS[name]=(vs,hyps)
    return (note and '# %s\n'%note)+'def %s(%s, %s) -> %s:\n  %s\n\n'%(name,al('+%s: Nat'%v for v in vs),al('+h%d: %s'%(i,le(h)) for i,h in enumerate(hyps)),conj([le(g) for g in goals]),b)
def USE(name,m,pf):
    vs,hyps=LAWS[name]
    return '%s(%s, %s)'%(name,al(m.get(v,v) for v in vs),al(pf[i] if isinstance(pf,(list,tuple)) else pf[h] for i,h in enumerate(hyps)))
AT.update(CP='Nat.mul(c, p)')
BOOK=['l + VP <= NP + 5*p + DP','l <= XP + 25*p + DP + g',None,'WQ <= g','1 + g <= WQ + Q','g <= 5*Q','l + VP + r <= NP + CP + 5*p + DP']
UPL='1 + NP + 5*p + DP <= l + VP + p'
BT=lambda m={}:conj([put('St.OneOf(%s, %s)'%(le('n <= v'),le(UPL)) if l is None else le(l),AT) for l in BOOK])
BV='dd p l g r n c v x w'.split()
nats=lambda vs:al('+%s: Nat'%v for v in vs)
IMP.update(R='FiveSandGlueRoom')
def base_book():
    t=heads('A C Du En5 F Ff G H L M N Ov R S Sm St T Vi',"""# The sand half as a predicate on the seam of the print with five smelters (FiveSeam.Spot), and that each visit keeps it.
# lag counts in parts, p of them a smelter-tick. dd: ticks that sand leaves to coal on top of FiveSand's 1025.
# r: the room that the coal half keeps, in parts.
""")
    t+="""# ---- The books ----

# n, c: FiveSand's numbers. v: the smelters visited, x: 20 for each sand in the print, and the steps left. l: the lag, g: the parts of the sand due.
# w: whole sands in g. The lag is about n + 5 + dd - v ticks, with the room n + c + 5 + dd - v, and it is covered by the sand in the print and the sand due.
def BookOn(%s) -> Data:
  %s

def Book(+dd: Nat, +p: Nat, +l: Nat, +g: Nat, +r: Nat, m: G.Mem, s: G.See) -> Data:
  match m s:
    case G.Mem{%s} G.See{%s}:
      BookOn(dd, p, l, g, r, n, c, %s, %s, w)

# ---- Products ----

def mul22(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +p: Nat, +h: T.Le(Nat.add(a, b), Nat.add(c, d))) -> T.Le(Nat.add(Nat.mul(a, p), Nat.mul(b, p)), Nat.add(Nat.mul(c, p), Nat.mul(d, p))):
  %%A.add_mul(a, b, p) : T.Le(_, Nat.add(Nat.mul(c, p), Nat.mul(d, p)))
  %%A.add_mul(c, d, p) : T.Le(Nat.mul(Nat.add(a, b), p), _)
  A.mul_le_mul_r(Nat.add(a, b), Nat.add(c, d), p, h)

def mul12(+a: Nat, +c: Nat, +d: Nat, +p: Nat, +h: T.Le(a, Nat.add(c, d))) -> T.Le(Nat.mul(a, p), Nat.add(Nat.mul(c, p), Nat.mul(d, p))):
  %%A.add_mul(c, d, p) : T.Le(Nat.mul(a, p), _)
  A.mul_le_mul_r(a, Nat.add(c, d), p, h)

def mul21(+a: Nat, +b: Nat, +c: Nat, +p: Nat, +h: T.Le(Nat.add(a, b), c)) -> T.Le(Nat.add(Nat.mul(a, p), Nat.mul(b, p)), Nat.mul(c, p)):
  %%A.add_mul(a, b, p) : T.Le(_, Nat.mul(c, p))
  A.mul_le_mul_r(Nat.add(a, b), c, p, h)

"""%(nats(BV),BT(),al('+'+v for v in MEM),al('+'+('et' if v=='t' else v) for v in SEE),nat(VIS),nat(XS))
    return t
def least_laws():
    """the least number of ticks that covers some parts"""
    SG=lambda j:'Sigma<&2, &2, Nat, +c1 => M.Both(T.Le(c1, %s), M.Both(T.Le(g, Nat.add(Nat.mul(c1, p), a)), St.OneOf(T.Le(c1, 0n), T.Le(Nat.add(1n, Nat.add(Nat.mul(c1, p), a)), Nat.add(g, p)))))>'%j
    LS=lambda j:'St.OneOf(T.Le(Nat.add(1n, Nat.add(Nat.mul(%s, p), a)), g), %s)'%(j,SG(j))
    t='# ---- The least number of ticks that covers g parts, with a given ----\n\n'
    t+=LA('step_up',['1 + jp + a <= g'],['1 + (p + jp) + a <= g + p'])
    t+='def least_0(+p: Nat, +a: Nat, +g: Nat, h: St.OneOf(T.Le(g, a), T.Le(Nat.add(1n, a), g))) -> %s:\n  match h:\n    case Inl{+h1}:\n      Inr{(0n, ({==}, (h1, Inl{{==}})))}\n    case Inr{+h1}:\n      Inl{h1}\n\n'%LS('0n')
    t+='def least_keep(+j: Nat, +p: Nat, +a: Nat, +g: Nat, +h: %s) -> %s:\n  (+c1, +r0) = h\n  (+h0, +r1) = r0\n  (c1, (A.le_trans(c1, j, 1n+j, h0, A.le_succ(j)), r1))\n\n'%(SG('j'),SG('1n+j'))
    t+='def least_1(+j: Nat, +p: Nat, +a: Nat, +g: Nat, h: St.OneOf(T.Le(g, Nat.add(Nat.mul(1n+j, p), a)), T.Le(Nat.add(1n, Nat.add(Nat.mul(1n+j, p), a)), g)), rec: %s) -> %s:\n  match h rec:\n    case Inr{+h1} +q:\n      Inl{h1}\n    case Inl{+h1} Inl{+h2}:\n      Inr{(1n+j, (A.le_refl(1n+j), (h1, Inr{step_up(Nat.mul(j, p), a, g, p, h2)})))}\n    case Inl{+h1} Inr{+h2}:\n      Inr{least_keep(j, p, a, g, h2)}\n\n'%(LS('j'),LS('1n+j'))
    t+='def least(j: Nat, +p: Nat, +a: Nat, +g: Nat) -> %s:\n  match j:\n    case 0n:\n      least_0(p, a, g, S.cmp(g, a))\n    case 1n++i:\n      least_1(i, p, a, g, S.cmp(g, Nat.add(Nat.mul(1n+i, p), a)), least(i, p, a, g))\n\n'%LS('j')
    t+='def least_get(+j: Nat, +p: Nat, +a: Nat, +g: Nat, +h: T.Le(g, Nat.add(Nat.mul(j, p), a)), q: %s) -> %s:\n  match q:\n    case Inl{+h1}:\n      Empty.absurd(%s, U.never(Nat.add(Nat.mul(j, p), a), A.le_trans(Nat.add(1n, Nat.add(Nat.mul(j, p), a)), g, Nat.add(Nat.mul(j, p), a), h1, h)))\n    case Inr{+h1}:\n      h1\n\n'%(LS('j'),SG('j'),SG('j'))
    t+='def least_at(+j: Nat, +p: Nat, +a: Nat, +g: Nat, +h: T.Le(g, Nat.add(Nat.mul(j, p), a))) -> %s:\n  least_get(j, p, a, g, h, least(j, p, a, g))\n\n'%SG('j')
    return t,SG
def book():
    t=base_book().replace('import ./FiveSandGlueVisit.bend as Vi\n','import ./FiveSandGlueLift.bend as U\nimport ./FiveSandGlueVisit.bend as Vi\n')
    CUT=lambda a,b:'St.OneOf(M.Both(T.Le(%s, Nat.add(Nat.sub(%s, %s), %s)), T.Le(Nat.add(Nat.sub(%s, %s), %s), %s)), M.Both(T.Le(Nat.sub(%s, %s), 0n), T.Le(%s, %s)))'%(a,a,b,b,a,b,b,a,a,b,a,b)
    t+='# ---- A lag is cut off at 0 ----\n\n'
    t+=LA('cut_up',['a <= s + b','s + b <= a'],['1 + a <= s + (1 + b)','s + (1 + b) <= 1 + a'])+LA('cut_0',[ 'a <= a'],['1 + a <= (1 + a) + 0','(1 + a) + 0 <= 1 + a'])
    t+='def cut_step2(+a: Nat, +b: Nat, +h: M.Both(T.Le(a, Nat.add(Nat.sub(a, b), b)), T.Le(Nat.add(Nat.sub(a, b), b), a))) -> M.Both(T.Le(1n+a, Nat.add(Nat.sub(a, b), 1n+b)), T.Le(Nat.add(Nat.sub(a, b), 1n+b), 1n+a)):\n  (+h0, +h1) = h\n  cut_up(a, Nat.sub(a, b), b, h0, h1)\n\n'
    t+='def cut_step(+a: Nat, +b: Nat, h: %s) -> %s:\n  match h:\n    case Inl{+w}:\n      Inl{cut_step2(a, b, w)}\n    case Inr{+w}:\n      Inr{w}\n\n'%(CUT('a','b'),CUT('1n+a','1n+b'))
    t+='def cut(a: Nat, b: Nat) -> %s:\n  match a b:\n    case 0n 0n:\n      Inr{({==}, {==})}\n    case 0n 1n+q:\n      Inr{({==}, {==})}\n    case 1n++a2 0n:\n      Inl{cut_0(a2, A.le_refl(a2))}\n    case 1n++a2 1n++q:\n      cut_step(a2, q, cut(a2, q))\n\n'%CUT('a','b')
    lt,SG=least_laws();t+=lt
    # ---- a visit: n, v and the lag
    ln=['n2p + dp <= np + kp','np + kp <= n2p + dp','v2p <= kp + vp','kp + vp <= v2p','xp <= x2p + dp','dq <= dp','dp <= dq','v2p <= 5*p','l + vp <= np + 5*p + ddp','l <= xp + 25*p + ddp + g']
    on=['l <= l2 + dq','l2 + dq <= l'];off=['l2 <= 0','l <= dq']
    g01=['l2 + v2p <= n2p + 5*p + ddp','l2 <= x2p + 25*p + ddp + g'];up='1 + np + 5*p + ddp <= l + vp + p';gu='1 + n2p + 5*p + ddp <= l2 + v2p + p'
    t+='# ---- A visit ----\n\n'+LA('low_on',ln+on,g01)+LA('low_off',ln+off,g01)+LA('up_on',ln+on+[up],[gu])+LA('up_off',ln+off+[up],[gu])+LA('up_nat',['n2 + d <= n + k','k + v <= v2','n <= v'],['n2 <= v2'])
    nl=['n2 + d <= n + k','n + k <= n2 + d','v2 <= k + v','k + v <= v2','x <= x2 + d']
    vs2='dd p l g n v x n2 v2 x2 d k'.split()
    m=dict(n2p='Nat.mul(n2, p)',dp='Nat.mul(d, p)',np='Nat.mul(n, p)',kp='Nat.mul(k, p)',v2p='Nat.mul(v2, p)',vp='Nat.mul(v, p)',xp='Nat.mul(x, p)',x2p='Nat.mul(x2, p)',dq='Nat.mul(p, d)',ddp='Nat.mul(dd, p)',l2='Nat.sub(l, Nat.mul(p, d))')
    pr=['mul22(n2, d, n, k, p, a0)','mul22(n, k, n2, d, p, a1)','mul12(v2, k, v, p, a2)','mul21(k, v, v2, p, a3)','mul12(x, x2, d, p, a4)','A.le_of_eq(Nat.mul(p, d), Nat.mul(d, p), A.mul_comm(p, d))','A.le_of_eq(Nat.mul(d, p), Nat.mul(p, d), A.mul_comm(d, p))','A.mul_le_mul_r(v2, 5n, p, five)','b0','b1']
    hd='%s, +five: T.Le(v2, 5n), %s, +b0: %s, +b1: %s'%(nats(vs2),al('+a%d: %s'%(i,le(l)) for i,l in enumerate(nl)),put(le(BOOK[0]),AT),put(le(BOOK[1]),AT))
    N2=dict(l='Nat.sub(l, Nat.mul(p, d))',n='n2',v='v2',x='x2',w='w2',c='c2',r='r2')
    nb=lambda l:put(put(le(l),AT),N2)
    args=al(vs2+['five']+['a%d'%i for i in range(5)]+['b0','b1'])
    C=CUT('l','Nat.mul(p, d)');M_=conj([nb(BOOK[0]),nb(BOOK[1])])
    for nm,goal,ex in(('low',M_,[]),('up',nb(UPL),['b2'])):
        xh=', +b2: '+put(le(UPL),AT) if ex else ''
        for kind in('on','off'):
            t+='def %s_%s_at(%s%s, +c: M.Both(%s, %s)) -> %s:\n  (+c0, +c1) = c\n  %s\n\n'%(nm,kind,hd,xh,*[put(le(q),{'l2':m['l2'],'dq':m['dq']}) for q in(on if kind=='on' else off)],goal,USE(nm+'_'+kind,m,pr+['c0','c1']+ex))
        t+='def %s_at(%s%s, c: %s) -> %s:\n  match c:\n    case Inl{+w9}:\n      %s_on_at(%s%s, w9)\n    case Inr{+w9}:\n      %s_off_at(%s%s, w9)\n\n'%(nm,hd,xh,C,goal,nm,args,', b2' if ex else '',nm,args,', b2' if ex else '')
    O1='St.OneOf(%s, %s)'%(le('n <= v'),put(le(UPL),AT));O2=put(O1,N2)
    t+='def top_at(%s, h: %s) -> %s:\n  match h:\n    case Inl{+w9}:\n      Inl{up_nat(n2, d, n, k, v, v2, a0, a3, w9)}\n    case Inr{+w9}:\n      Inr{up_at(%s, w9, cut(l, Nat.mul(p, d)))}\n\n'%(hd,O1,O2,args)
    t+=LA('due_same',['wq <= g','1 + g <= wq + q','w2q <= wq','wq <= w2q'],['w2q <= g','1 + g <= w2q + q'])
    vs3=BV+'n2 c2 v2 x2 w2 d k r2'.split()
    t+='def low_join(%s, +lo: %s, +hi: %s, +du: M.Both(%s, %s), +b5: %s, +b6: %s) -> %s:\n  (+c0, +c1) = lo\n  (+d0, +d1) = du\n  (c0, (c1, (hi, (d0, (d1, (b5, b6))))))\n\n'%(nats(vs3),M_,O2,nb(BOOK[3]),nb(BOOK[4]),nb(BOOK[5]),nb(BOOK[6]),put(BT(),N2))
    WQ='Nat.mul(%s, Nat.mul(p, 20n))'
    al5=al(['a%d: %s'%(i,le(l)) for i,l in enumerate(nl)]).replace('a','+a',1)
    lh=al('+a%d: %s'%(i,le(l)) for i,l in enumerate(nl))
    t+='# The books after a visit in which d smelters worked and k were visited. r2: the new room.\ndef book_visit(%s, +five: T.Le(v2, 5n), %s, +e0: T.Le(w2, w), +e1: T.Le(w, w2), +b: BookOn(%s), +b6n: %s) -> BookOn(dd, p, Nat.sub(l, Nat.mul(p, d)), g, r2, n2, c2, v2, x2, w2):\n'%(nats(vs3),lh,al(BV),nb(BOOK[6]))
    t+='  (+b0, +r0) = b\n  (+b1, +r1) = r0\n  (+b2, +r9) = r1\n  (+b3, +r3) = r9\n  (+b4, +r4) = r3\n  (+b5, +b6) = r4\n'
    t+='  low_join(%s, low_at(%s, cut(l, Nat.mul(p, d))), top_at(%s, b2),\n    %s, b5, b6n)\n\n'%(al(vs3),args,args,USE('due_same',dict(wq=WQ%'w',w2q=WQ%'w2',q='Nat.mul(p, 20n)'),['b3','b4','A.mul_le_mul_r(w2, w, Nat.mul(p, 20n), e0)','A.mul_le_mul_r(w, w2, Nat.mul(p, 20n), e1)']))
    # ---- the new room
    PA='Nat.add(Nat.add(Nat.mul(nn, p), Nat.mul(5n, p)), Nat.mul(dd, p))'
    GG='Nat.add(Nat.add(l2, Nat.mul(vk, p)), r2)'
    COV='T.Le(%s, Nat.add(Nat.mul(c1, p), %s))'%(GG,PA)
    ap=dict(nnp='Nat.mul(nn, p)',vkp='Nat.mul(vk, p)',ddp='Nat.mul(dd, p)',c1p='Nat.mul(c1, p)',cp='Nat.mul(c, p)',np='Nat.mul(n, p)',vp='Nat.mul(v, p)')
    e_=lambda l:put(le(l),ap)
    b0n='l2 + vkp <= nnp + 5*p + ddp';upn='1 + nnp + 5*p + ddp <= l2 + vkp + p';lowq='l2 + r2 <= 1116*p + ddp'
    t+='# ---- The new room ----\n\n# While the lag is low it is what it wants to be.\n'
    t+=LA('fit_120',[b0n,'r2 <= 120*p'],['(l2 + vkp) + r2 <= 120*p + ((nnp + 5*p) + ddp)'])
    t+=LA('low_a',['nn <= vk','vk <= 5'],['nn <= 1116'])
    big='1117*p <= sp'
    t+=LA('low_b',[upn,'l2 + r2 <= 1116*p + ddp','vkp <= 5*p','1117*p <= nnp'],['1 <= 0'])
    t+=LA('low_c',['1 + c1p + ((nnp + 5*p) + ddp) <= ((l2 + vkp) + r2) + p',lowq,'vkp <= 5*p','1117*p <= nnp + c1p'],['1 <= 0'])
    vn='dd p l2 vk r2 nn'.split()
    lh=nats(vn)+', +b0: %s, +hr: %s, +lo: %s, +five: T.Le(vk, 5n)'%(e_(b0n),le('r2 <= 120*p'),e_(lowq));la=al(vn+['b0','hr','lo','five'])
    U2='St.OneOf(T.Le(nn, vk), %s)'%e_(upn)
    t+='def low_n_by(%s, +up: %s, h: St.OneOf(T.Le(nn, 1116n), T.Le(Nat.add(1n, 1116n), nn))) -> T.Le(nn, 1116n):\n  match h:\n    case Inl{+w}:\n      w\n    case Inr{+w}:\n      Empty.absurd(T.Le(nn, 1116n), M.clash(%s))\n\n'%(lh,e_(upn),USE('low_b',ap,['up','lo','A.mul_le_mul_r(vk, 5n, p, five)','A.mul_le_mul_r(1117n, nn, p, w)']))
    t+='def low_n(%s, h: %s) -> T.Le(nn, 1116n):\n  match h:\n    case Inl{+w}:\n      low_a(nn, vk, w, five)\n    case Inr{+w}:\n      low_n_by(%s, w, S.cmp(nn, 1116n))\n\n'%(lh,U2,la)
    S1='T.Le(Nat.add(nn, c1), 1116n)';STR='T.Le(Nat.add(1n, Nat.add(Nat.mul(c1, p), %s)), Nat.add(%s, p))'%(PA,GG)
    t+=LA('no_more',['nn <= 1116','c1 <= 0'],['nn + c1 <= 1116'])
    t+='def low_c_by(%s, +c1: Nat, +st: %s, h: St.OneOf(%s, T.Le(Nat.add(1n, 1116n), Nat.add(nn, c1)))) -> %s:\n  match h:\n    case Inl{+w}:\n      w\n    case Inr{+w}:\n      Empty.absurd(%s, M.clash(%s))\n\n'%(lh,STR,S1,S1,S1,USE('low_c',ap,['st','lo','A.mul_le_mul_r(vk, 5n, p, five)','mul12(1117n, nn, c1, p, w)']))
    t+='def low_sum(%s, +c1: Nat, +hn: T.Le(nn, 1116n), h: St.OneOf(T.Le(c1, 0n), %s)) -> %s:\n  match h:\n    case Inl{+w}:\n      no_more(nn, c1, hn, w)\n    case Inr{+w}:\n      low_c_by(%s, c1, w, S.cmp(Nat.add(nn, c1), 1116n))\n\n'%(lh,STR,S1,la)
    PL='Sigma<&2, &2, Nat, +c1 => M.Both(%s, M.Both(%s, T.Le(c1, 120n)))>'%(COV,S1)
    t+='def pick_low_in(%s, +hn: T.Le(nn, 1116n), +h: %s) -> %s:\n  (+c1, +r0) = h\n  (+h0, +r1) = r0\n  (+h1, +h2) = r1\n  (c1, (h1, (low_sum(%s, c1, hn, h2), h0)))\n\n'%(lh,SG('120n').replace('T.Le(g,','T.Le(%s,'%GG).replace('Nat.add(g, p)','Nat.add(%s, p)'%GG).replace(', a)',', %s)'%PA),PL,la)
    t+='def pick_low(%s, +up: %s) -> %s:\n  pick_low_in(%s, low_n(%s, up), least_at(120n, p, %s, %s, %s))\n\n'%(lh,U2,PL,la,la,PA,GG,USE('fit_120',ap,['b0','hr']))
    PKK=lambda j:'Sigma<&2, &2, Nat, +c1 => M.Both(%s, T.Le(c1, %s))>'%(COV,j)
    fit=lambda j:'T.Le(%s, Nat.add(Nat.mul(%s, p), %s))'%(GG,j,PA)
    t+='def pick_keep_in(%s, +c: Nat, +h: %s) -> %s:\n  (+c1, +r0) = h\n  (+h0, +r1) = r0\n  (+h1, +h2) = r1\n  (c1, (h1, h0))\n\n'%(nats(vn),SG('c').replace('T.Le(g,','T.Le(%s,'%GG).replace('Nat.add(g, p)','Nat.add(%s, p)'%GG).replace(', a)',', %s)'%PA),PKK('c'))
    t+='def pick_keep(%s, +c: Nat, +h: %s) -> %s:\n  pick_keep_in(%s, c, least_at(c, p, %s, %s, h))\n\n'%(nats(vn),fit('c'),PKK('c'),al(vn),PA,GG)
    # the fits
    t+=LA('fit_keep',['l + vp + r <= np + cp + 5*p + ddp','vkp <= kp + vp','np + kp <= nnp + dp','l2 + dq <= l','dp <= dq','r2 <= r'],['(l2 + vkp) + r2 <= cp + ((nnp + 5*p) + ddp)'])
    t+=LA('fit_stall',['l + vp + r <= np + (p + jp) + 5*p + ddp','vkp <= kp + vp','np + kp <= nnp + dp','kp <= p','dp <= 0','l2 <= l','r2 + p <= r'],['(l2 + vkp) + r2 <= jp + ((nnp + 5*p) + ddp)'])
    t+=LA('no_stall',['l + vp + r <= np + 0 + 5*p + ddp','1 + np + 5*p + ddp <= l + vp + p','r2 + p <= r'],['1 <= 0'])
    t+=LA('off_low',['l2 <= 0','r2 <= 120*p'],[lowq])
    t+=LA('early',['nn + d <= n + k','k <= 1','n <= v','v <= 5','c1 <= 120'],['nn + c1 <= 1116'])
    t+=LA('less_on',['l2 + dq <= l'],['l2 <= l'])+LA('less_off',['l2 <= 0'],['l2 <= l'])
    ct=CUT('l','q')
    t+='def cut_less(+l: Nat, +q: Nat, h: %s) -> T.Le(Nat.sub(l, q), l):\n  match h:\n    case Inl{+w}:\n      less_on(Nat.sub(l, q), q, l, M.snd(T.Le(l, Nat.add(Nat.sub(l, q), q)), T.Le(Nat.add(Nat.sub(l, q), q), l), w))\n    case Inr{+w}:\n      less_off(Nat.sub(l, q), l, M.fst(T.Le(Nat.sub(l, q), 0n), T.Le(l, q), w))\n\n'%ct
    write('FiveSandGlueBook',t)
def know_c(c1): return know2('G.Mem{%s}'%al(c1 if v=='c' else v for v in MEM),S_())
def room():
    """the room of the coal half, c, may change before a visit"""
    IMP.update(R='FiveSandGlueRoom')
    t=heads('A C F G H L M N P S St T','# The number c of FiveSand, the room for coal, may be chosen anew before a visit.\n')
    hdn='+tm: M.Timing, +b: F.Beat, '+ps(MEM+SEE)+', +c1: Nat';K=know2(mem(),S_());MY=lambda c='c':'(%s)'%c
    ORD=[v for v in ARG];hs=al('+%s: Nat'%v for v in ORD)
    inv=lambda c:'S.Inv(%s)'%al(nat({**{x:Y('s'+x,'f'+x,'v'+x) for x in W},**{v:v for v in 'n x6 x8 u6 u8 q k p z t'.split()},'c':c}[v]) for v in NUM)
    yy={x:Y('s'+x,'f'+x,'v'+x) for x in W}
    main=lambda n,c,yv=yy:['%s + %s <= 1225'%(n,c),'%s + %s + x6 <= 1165 + %s'%(n,c,yv['a']),'%s + %s + x8 <= 1165 + %s'%(n,c,yv['r']),'%s + %s + x6 + x8 <= 1105 + %s + %s'%(n,c,yv['a'],yv['r'])]
    SM=['x6 <= 17','x8 <= 11'];A39='39 <= 20*sa + fa'
    def mlaw(name,extra,n,c,yv,lowq,smalls):
        """Main again, from the old one or from a low n"""
        old=main('n','c') if not lowq else SM+[A39]
        hyp=old+extra;pf={h:'m%d'%i for i,h in enumerate(hyp)}
        gs=main(n,c,yv)
        return 'def %s(%s, +c1: Nat, %s) -> %s:\n  %s\n\n'%(name,hs,al('+m%d: %s'%(i,le(h)) for i,h in enumerate(hyp)),conj([le(g) for g in gs]),prove_lines(gs,pf))
    t+='# ---- The main line ----\n\n'+mlaw('main_low',['n + c1 <= 1116'],'n','c1',yy,True,0)
    for x in W:
        yv=dict(yy);yv[x]=Y('s'+x,'f'+x,'(1 + v%s)'%x)
        t+=mlaw('main_less_'+x,['1 + c1 <= c'],'(1 + n)','c1',yv,False,0)+mlaw('main_low_'+x,['1 + n + c1 <= 1116'],'(1 + n)','c1',yv,True,0)
    # openings
    bopen='';last='bins'
    for i in range(15): bopen+='  (+b%d, +r%d) = %s\n'%(i,i,last);last='r%d'%i
    bopen+='  (+b15, +b16) = r14\n'
    H1='H.Held(%s)'%al(ORD);H2='H.Held(%s)'%al('c1' if v=='c' else v for v in ORD)
    t+='# ---- A new c while n + c is low ----\n\ndef a_full(%s, +bins: H.Bins(%s)) -> %s:\n%s  b16\n\n'%(al('+%s: Nat'%v for v in BIN),al(BIN),le(A39),bopen)
    t+='def low_inv(%s, +c1: Nat, +inv: %s, +a39: %s, +lo: %s) -> %s:\n  (+main, +r0) = inv\n  (+small, +r1) = r0\n  (+q0, +r2) = small\n  (+q1, +r3) = r2\n  (main_low(%s, c1, q0, q1, a39, lo), (small, r1))\n\n'%(hs,inv('c'),le(A39),le('n + c1 <= 1116'),inv('c1'),al(ORD))
    t=t.replace('  (main_low(%s, c1, q0, q1, a39, lo), (small, r1))'%al(ORD),'  (main_low(%s, c1, q0, q1, a39, lo), ((q0, (q1, r3)), r1))'%al(ORD))
    t+='def low_held(%s, +c1: Nat, +held: %s, +lo: %s, +hc: T.Le(c1, 120n)) -> %s:\n  (+inv, +bh) = held\n  (+bins, +tl) = bh\n  (+h0, +tl0) = tl\n  (low_inv(%s, c1, inv, a_full(%s, bins), lo), (bins, (hc, tl0)))\n\n'%(hs,H1,le('n + c1 <= 1116'),H2,al(ORD),al(BIN))
    t+='def low_know(%s, +know: %s, +lo: %s, +hc: T.Le(c1, 120n)) -> %s:\n  (+held, +kk) = know\n  (low_held(%s, c1, held, lo, hc), kk)\n\n'%(hdn,K,le('n + c1 <= 1116'),know_c('c1'),H_())
    t+='def rests(%s, +held: %s) -> M.Both(T.Le(u6, 5n), T.Le(u8, 5n)):\n  (+inv, +bh) = held\n  (+bins, +tl) = bh\n  (+h0, +tl0) = tl\n  tl0\n\n'%(hs,H1)
    t+='# A smaller c does too.\ndef less_held(%s, +c1: Nat, +held: %s, +lo: T.Le(c1, c), +uu: M.Both(T.Le(u6, 5n), T.Le(u8, 5n))) -> %s:\n  (+hu, +hv) = uu\n  H.calm(%s, n, c1, x6, x8, u6, u8, held, A.le_refl(n), lo, A.le_refl(x6), A.le_refl(x8), A.le_refl(u6), A.le_refl(u8), hu, hv)\n\n'%(hs,H1,H2,al(ORD))
    t+='def less_know(%s, +know: %s, +lo: T.Le(c1, c)) -> %s:\n  (+held, +kk) = know\n  (less_held(%s, c1, held, lo, rests(%s, held)), kk)\n\n'%(hdn,K,know_c('c1'),H_(),H_())
    # Main after a visit in which a smelter stood still
    t+='# ---- A smelter stands still for want of coal ----\n\n'
    vis1=lambda x:' + '.join('v'+w for w in ('l','h','a','r','e'))
    for x in W:
        nv={v:v for v in ORD};nv.update({'n':'1 + n','c':'c1','v'+x:'1 + v'+x})
        MA=main_of({'v'+x:'1 + v'+x,'n':'1 + n','c':'c1'})
        t+='def less_%s_in(%s, +c1: Nat, +inv: %s, +lo: %s) -> %s:\n  (+main, +r0) = inv\n  (+m0, +n0) = main\n  (+m1, +n1) = n0\n  (+m2, +m3) = n1\n  main_less_%s(%s, c1, m0, m1, m2, m3, lo)\n\n'%(x,hs,inv('c'),le('1 + c1 <= c'),conj([le(g) for g in main('(1 + n)','c1',{**yy,x:Y('s'+x,'f'+x,'(1 + v%s)'%x)})]),x,al(ORD))
        t+='def less_%s(%s, +know: %s, +lo: %s) -> %s:\n  (+held, +kk) = know\n  (+inv, +bh) = held\n  less_%s_in(%s, c1, inv, lo)\n\n'%(x,hdn,K,le('1 + c1 <= c'),MA,x,H_())
        t+='def low_%s_in(%s, +c1: Nat, +inv: %s, +a39: %s, +lo: %s) -> %s:\n  (+main, +r0) = inv\n  (+small, +r1) = r0\n  (+q0, +r2) = small\n  (+q1, +r3) = r2\n  main_low_%s(%s, c1, q0, q1, a39, lo)\n\n'%(x,hs,inv('c'),le(A39),le('1 + n + c1 <= 1116'),conj([le(g) for g in main('(1 + n)','c1',{**yy,x:Y('s'+x,'f'+x,'(1 + v%s)'%x)})]),x,al(ORD))
        t+='def low_%s(%s, +know: %s, +lo: %s) -> %s:\n  (+held, +kk) = know\n  (+inv, +bh) = held\n  (+bins, +tl) = bh\n  low_%s_in(%s, c1, inv, a_full(%s, bins), lo)\n\n'%(x,hdn,K,le('1 + n + c1 <= 1116'),MA,x,H_(),al(BIN))
        hy=['v%s <= 1'%w for w in W if w!=x]+['v%s <= 0'%x];pf={'v%s <= 1'%w:'b%d'%BIN.index('v'+w) for w in W};pf['v%s <= 0'%x]='v0'
        gl='%s + 1 <= 5'%VIS
        t+='# One more fits: it was not visited yet.\ndef seat_%s_in(%s, +bins: H.Bins(%s), +v0: %s) -> %s:\n%s  %s\n\n'%(x,al('+%s: Nat'%v for v in BIN),al(BIN),le('v%s <= 0'%x),le(gl),bopen,lin(gl,whole(hy,gl),pf))
        t+='def seat_%s(%s, +know: %s, +v0: %s) -> %s:\n  (+held, +kk) = know\n  (+inv, +bh) = held\n  (+bins, +tl) = bh\n  seat_%s_in(%s, bins, v0)\n\n'%(x,hdn.replace(', +c1: Nat',''),K,le('v%s <= 0'%x),le(gl),x,al(BIN))
    write('FiveSandGlueRoom',t)
def SZ(zz): return {v:e.replace('(z)','(%s)'%zz).replace('Ff.e_l(en)','Du.f_l(f)') for v,e in SEEZ.items()}
def Xz(e,zz='z'): return put(nat(e),SZ(zz))
PRE='dd f m b z lag gs r'.split()
PT=dict(f='Du.Fix',b='F.Beat',z='F.Z',z2='F.Z',ev='Ff.Ev')
prm=lambda vs:al('+%s: %s'%(v,PT.get(v,'Nat')) for v in vs)
def GOOD(h,z='z',lag='lag',r='r',b='b',gs='gs'): return 'Good(dd, f, m, %s, %s, %s, %s, %s, %s)'%(b,z,lag,gs,r,h)
def BOOKZ(h,z='z',lag='lag',r='r',gs='gs'): return 'Bk.Book(dd, m, %s, %s, %s, %s, G.see(Du.f_l(f), %s))'%(lag,gs,r,h,z)
def memc(c='c',o=''): return 'G.Mem{%s}'%al(c if v=='c' else v+o for v in MEM)
def KNZ(h,z='z',b='b'): return 'G.Know(Du.f_t(f), %s, %s, G.see(Du.f_l(f), %s))'%(b,h,z)
def BA(name): # the lines of the books in the state
    m=dict(VP='Nat.mul(%s, m)'%Xz(VIS),NP='Nat.mul(n, m)',XP='Nat.mul(%s, m)'%Xz(XS),DP='Nat.mul(dd, m)',CP='Nat.mul(c, m)',WQ='Nat.mul(w, Nat.mul(m, 20n))',Q='Nat.mul(m, 20n)',p='m',l='lag',g='gs')
    return put(le(name),m)
def sand():
    t=heads('A Bk C Ck Co Du En5 F Ff G H L M N Ov P R S Sm St T Vi','''# The sand half as a predicate on the seam of the print with five smelters (FiveSeam.Spot), and that each visit keeps it (FiveSeam.SandVisits).
# dd: ticks that sand leaves to coal on top of FiveSand's 1025. room: a number that the coal half chooses, in parts, for each Spot.
''')
    hdn='+tm: M.Timing, +b: F.Beat, '+ps(MEM+SEE);K=know2(mem(),S_())
    t+='''# ---- The predicate ----

def Good(+dd: Nat, +f: Du.Fix, +m: Nat, +b: F.Beat, +z: F.Z, +lag: Nat, +gs: Nat, +r: Nat, +h: G.Mem) -> Data:
  M.Both(%s, %s)

# There are numbers that fit the print and the books. r: the room.
def SandR(+dd: Nat, +r: Nat, x: Sm.Spot) -> Data:
  match x:
    case Sm.Spot{+f, +m, +owed, +b, +c, +z, +lag, +gc, +gs}:
      Sigma<&2, &2, G.Mem, +h => %s>

def Sand(~room: Sm.Spot -> Nat, +dd: Nat, +x: Sm.Spot) -> Data:
  SandR(dd, room(x), x)

# ---- What the coal half has to show ----

# d: 1 if this smelter works in the visit, s: its sand. m parts of the room go if it stands still for want of coal.
def Moves(d: Nat, +s: Nat, +m: Nat, +r: Nat, +r2: Nat) -> Data:
  match d:
    case 0n:
      St.OneOf(M.Both(T.Le(s, 1n), T.Le(r2, r)), T.Le(Nat.add(r2, m), r))
    case 1n+j:
      T.Le(r2, r)

def Change(ev: Ff.Ev, +z: F.Z, +m: Nat, +r: Nat, +r2: Nat) -> Data:
  match ev:
    case Ff.Cook{+w, +o}:
      Moves(Ov.o_d(o), F.p_sand(F.pot(w, z)), m, r, r2)
    case o:
      T.Le(r2, r)

# The lag is low: then the room may be anything up to 120 m.
def LowLag(+dd: Nat, +m: Nat, +lag: Nat, +r: Nat) -> Data:
  T.Le(Nat.add(lag, r), Nat.mul(Nat.add(1116n, dd), m))

# r2: the room after the visit, lag2: the lag then.
def PromiseR(+dd: Nat, +ev: Ff.Ev, +m: Nat, +z: F.Z, +lag2: Nat, +r: Nat, +r2: Nat) -> Data:
  M.Both(T.Le(r2, Nat.mul(120n, m)), St.OneOf(Change(ev, z, m, r, r2), LowLag(dd, m, lag2, r2)))

# What the coal half shows of a visit: FiveSeam's Fine.
def Promise(~room: Sm.Spot -> Nat, +dd: Nat, +ev: Ff.Ev, +x: Sm.Spot) -> Data:
  PromiseR(dd, ev, Sm.s_m(x), Sm.s_z(x), Sm.s_lag(Sm.visited(ev, x)), room(x), room(Sm.visited(ev, x)))

'''%(KNZ('h'),BOOKZ('h'),GOOD('h'))
    # five, most
    t+='# ---- From the invariant ----\n\n# At most five smelters are visited, and n is at most 1225.\ndef five_in(%s, +bins: H.Bins(%s)) -> %s:\n'%(al('+%s: Nat'%v for v in BIN),al(BIN),le(VIS+' <= 5'))
    last='bins'
    for i in range(15): t+='  (+b%d, +r%d) = %s\n'%(i,i,last);last='r%d'%i
    t+='  %s\n\n'%lin(VIS+' <= 5',whole(['v%s <= 1'%x for x in W],VIS+' <= 5'),{'v%s <= 1'%x:'b%d'%(BIN.index('v'+x)) for x in W})
    t+='def five_of(%s, +know: %s) -> %s:\n  (+held, +kk) = know\n  (+inv, +bh) = held\n  (+bins, +tl) = bh\n  five_in(%s, bins)\n\n'%(hdn,K,le(VIS+' <= 5'),al(BIN))
    t+=LA('no_room',['n + c <= 1225'],['n <= 1225'])
    ii='S.Inv(%s)'%al(nat({**{x:Y('s'+x,'f'+x,'v'+x) for x in W},**{v:v for v in 'n c x6 x8 u6 u8 q k p z t'.split()}}[v]) for v in NUM)
    t+='def most_in(%s, +inv: %s) -> T.Le(n, 1225n):\n  (+main, +r0) = inv\n  (+m0, +r1) = main\n  no_room(n, c, m0)\n\n'%(nats(ARG),ii)
    t+='def most_of(%s, +know: %s) -> T.Le(n, 1225n):\n  (+held, +kk) = know\n  (+inv, +bh) = held\n  most_in(%s, inv)\n\n'%(hdn,K,H_())
    # facts of a visit
    EN='Du.env(f, b, ck)';CX=PRE+['r2','ck','ev'];za=SZ('z');NUMZ=al(['Du.f_t(f)','b']+MEM+[za[v] for v in SEE])
    NZ=lambda c1=None:al(['Du.f_t(f)','b']+MEM+[za[v] for v in SEE]+([c1] if c1 else []))
    DW='Sm.works(ev)';KO='N.oven(ev)';VZ=Xz(VIS);VK='Nat.add(%s, %s)'%(VZ,KO);NLG='Nat.sub(lag, Nat.mul(m, %s))'%DW
    DOES='+does: Ff.Does(%s, ev, z)'%EN;FRE='+fresh: {L.count(F.z_done(z), Ff.at(ev)) == 0n : Nat}'
    CXT=prm(CX)+', '+prm(MEM);CXA=al(CX+MEM)
    t+='# ---- Facts about a visit ----\n\ndef oven_one(ev: Ff.Ev) -> T.Le(N.oven(ev), 1n):\n  match ev:\n    case Ff.Cook{w, o}:\n      {==}\n    case o:\n      {==}\n\n'
    DD=al('%s'%v for v in 'tm ready coal sand made left p a s sum l q d'.split())
    t+='''def did_eq(+d: Nat, +e: Nat, +he: T.Le(e, 1n), +h: {d == e : Nat}) -> T.Le(d, 1n):
  %%Equal.sym(Nat, d, e, h) : T.Le(_, 1n)
  he

def did_low(+tm: M.Timing, +ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +q: U32, +d: Nat, h: Ck.Did(%s)) -> T.Le(d, 1n):
  match h:
    case Inl{+x}:
      did_stays(%s, x)
    case Inr{y}:
      did_low2(%s, y)

'''%(DD,DD,DD.replace('ready, ',''))
    i=t.rindex('def did_low(')
    ED=DD.replace('ready, ','');TY=al('+%s: %s'%(v,dict(tm='M.Timing',ready='Bool',p='U32',q='U32').get(v,'Nat')) for v in DD.split(', '));TE=TY.replace('+ready: Bool, ','')
    d1=''.join('def did_%s(%s, +x: Ck.%s(%s)) -> T.Le(d, 1n):\n  (+e, +r) = x\n  did_eq(d, 1n, {==}, e)\n\n'%(n,TE,N,ED) for n,N in(('steps','Steps'),('ends','Ends')))
    i=t.rindex('def did_low(')
    t=t[:i]+d1+'def did_low2(%s, y: St.OneOf(Ck.Steps(%s), Ck.Ends(%s))) -> T.Le(d, 1n):\n  match y:\n    case Inl{+x}:\n      did_steps(%s, x)\n    case Inr{+x}:\n      did_ends(%s, x)\n\n'%(TE,ED,ED,ED,ED)+t[i:]
    i=t.rindex('def did_steps(');t=t[:i]+'def did_stays(%s, +x: Ck.Stays(%s)) -> T.Le(d, 1n):\n  (+e, +r) = x\n  did_eq(d, 0n, {==}, e)\n\n'%(TY,DD.replace('tm, ',''))+t[i:]
    OUT='+a0: Nat, +s0: Nat, +m0: Nat, +q0: U32, +turn: Nat, +left: Nat, +did: Nat, +n0: Nat, +strip: F.Strip, +woke: Bool, +g0: Fm.Trio'
    OP='Ov.Out{+a0, +s0, +m0, +q0, +turn, +left, +did, +n0, +strip, +woke, +g0}';OV=OP.replace('+','')
    t+='def cook_low(o: Ov.Out, +w: F.Who, +en: Ff.Env, +z: F.Z, +h: Ff.Does(en, Ff.Cook{w, o}, z)) -> T.Le(Ov.o_d(o), 1n):\n  match o:\n    case %s:\n      (+h0, +h9) = h\n      did_low(Ff.e_t(en), F.had_of(Ff.e_b(en)), F.p_coal(F.pot(w, z)), F.p_sand(F.pot(w, z)), F.p_made(F.pot(w, z)), F.p_left(F.pot(w, z)), F.p_prog(F.pot(w, z)), a0, s0, Nat.add(m0, n0), left, q0, did, h0)\n\n'%OP
    t+='def works_low(ev: Ff.Ev, +en: Ff.Env, +z: F.Z, +h: Ff.Does(en, ev, z)) -> T.Le(Sm.works(ev), N.oven(ev)):\n  match ev:\n    case Ff.Cook{+w, +o}:\n      cook_low(o, w, en, z, h)\n    case o:\n      {==}\n\n'
    t+=LA('plus_0',['v <= 5'],['v + 0 <= 5'])
    t+='def seat(w9: F.Who, +f: Du.Fix, +b: F.Beat, +z: F.Z, %s, +know: %s, +e0: {L.count(F.z_done(z), Fm.src_at(Ov.src(w9))) == 0n : Nat}) -> T.Le(Nat.add(%s, 1n), 5n):\n  match w9:\n'%(prm(MEM),KNZ(mem()),VZ)
    for x in W: t+='    case F.%s{}:\n      R.seat_%s(%s, know, A.le_of_eq(%s, 0n, e0))\n'%(x.upper(),x,NUMZ,za['v'+x])
    t+='\ndef seats(ev: Ff.Ev, +f: Du.Fix, +b: F.Beat, +z: F.Z, %s, +know: %s, %s) -> T.Le(%s, 5n):\n  match ev:\n    case Ff.Cook{+w9, +o}:\n      seat(w9, f, b, z, %s, know, fresh)\n    case o:\n      plus_0(%s, five_of(%s, know))\n\n'%(prm(MEM),KNZ(mem()),FRE,VK,al(MEM),VZ,NUMZ)
    # Fine
    MNW=lambda w:'N.MainAt(%s, Du.f_t(f), b, %s, G.see(Du.f_l(f), z))'%(w,memc('c1'))
    FA='N.FineAt(%s, ev, z, %s)'%(EN,memc('c1'))
    t+='''# ---- With the new c the visit is allowed ----

# Every smelter that stands still has less than two sand.
def ShortAt(d: Nat, +s: Nat) -> Data:
  match d:
    case 0n:
      T.Le(s, 1n)
    case 1n+j:
      Unit

def Short(ev: Ff.Ev, +z: F.Z) -> Data:
  match ev:
    case Ff.Cook{+w, +o}:
      ShortAt(Ov.o_d(o), F.p_sand(F.pot(w, z)))
    case o:
      Unit

def fine_short_at(d: Nat, -Main: Data, +s: Nat, h: ShortAt(d, s)) -> G.Fine(d, s, Main):
  match d:
    case 0n:
      Inl{h}
    case 1n+j:
      Unit{}

def fine_main_at(d: Nat, -Main: Data, +s: Nat, h: Main) -> G.Fine(d, s, Main):
  match d:
    case 0n:
      Inr{h}
    case 1n+j:
      Unit{}

'''
    CB=prm('f b z ck'.split()+MEM+['c1']);CBA=al('f b z ck'.split()+MEM+['c1'])
    t+='def fine_short(ev: Ff.Ev, %s, h: Short(ev, z)) -> %s:\n  match ev:\n    case Ff.Cook{+w9, +o}:\n      fine_short_at(Ov.o_d(o), %s, F.p_sand(F.pot(w9, z)), h)\n    case o:\n      Unit{}\n\n'%(CB,FA,MNW('w9'))
    for nm,hy in(('less','1 + c1 <= c'),('low','1 + n + c1 <= 1116')):
        t+='def main_%s(w9: F.Who, %s, +know: %s, +lo: %s) -> %s:\n  match w9:\n'%(nm,CB,KNZ(mem()),le(hy),MNW('w9'))
        for x in W: t+='    case F.%s{}:\n      R.%s_%s(%s, know, lo)\n'%(x.upper(),nm,x,NZ('c1'))
        t+='\n'
    t+='def fine_less(ev: Ff.Ev, %s, +know: %s, +lo: %s) -> %s:\n  match ev:\n    case Ff.Cook{+w9, +o}:\n      fine_main_at(Ov.o_d(o), %s, F.p_sand(F.pot(w9, z)), main_less(w9, %s, know, lo))\n    case o:\n      Unit{}\n\n'%(CB,KNZ(mem()),le('1 + c1 <= c'),FA,MNW('w9'),CBA)
    t+=LA('one_up',['nn + c1 <= 1116','n + 1 <= nn + 0'],['1 + n + c1 <= 1116'])
    t+='def fine_low_at(d: Nat, +nn: Nat, +w9: F.Who, %s, +know: %s, +lo: %s, +a1: %s) -> G.Fine(d, F.p_sand(F.pot(w9, z)), %s):\n  match d:\n    case 0n:\n      Inr{main_low(w9, %s, know, one_up(nn, c1, n, lo, a1))}\n    case 1n+j:\n      Unit{}\n\n'%(CB,KNZ(mem()),le('nn + c1 <= 1116'),le('n + 1 <= nn + d'),MNW('w9'),CBA)
    t+='def fine_low(ev: Ff.Ev, +nn: Nat, %s, +know: %s, +lo: %s, +a1: T.Le(Nat.add(n, N.oven(ev)), Nat.add(nn, Sm.works(ev)))) -> %s:\n  match ev:\n    case Ff.Cook{+w9, +o}:\n      fine_low_at(Ov.o_d(o), nn, w9, %s, know, lo, a1)\n    case o:\n      Unit{}\n\n'%(CB,KNZ(mem()),le('nn + c1 <= 1116'),FA,CBA)
    SPL='St.OneOf(M.Both(Short(ev, z), T.Le(r2, r)), M.Both(T.Le(Sm.works(ev), 0n), T.Le(Nat.add(r2, m), r)))'
    t+='def split_at(d: Nat, +s: Nat, +m: Nat, +r: Nat, +r2: Nat, h: Moves(d, s, m, r, r2)) -> St.OneOf(M.Both(ShortAt(d, s), T.Le(r2, r)), M.Both(T.Le(d, 0n), T.Le(Nat.add(r2, m), r))):\n  match d:\n    case 0n:\n      split_0(s, m, r, r2, h)\n    case 1n+j:\n      Inl{(Unit{}, h)}\n\n'
    i=t.rindex('def split_at(')
    t=t[:i]+'def split_0(+s: Nat, +m: Nat, +r: Nat, +r2: Nat, h: St.OneOf(M.Both(T.Le(s, 1n), T.Le(r2, r)), T.Le(Nat.add(r2, m), r))) -> St.OneOf(M.Both(T.Le(s, 1n), T.Le(r2, r)), M.Both(T.Le(0n, 0n), T.Le(Nat.add(r2, m), r))):\n  match h:\n    case Inl{w}:\n      Inl{w}\n    case Inr{w}:\n      Inr{({==}, w)}\n\n'+t[i:]
    t+='def split(ev: Ff.Ev, +z: F.Z, +m: Nat, +r: Nat, +r2: Nat, h: Change(ev, z, m, r, r2)) -> %s:\n  match ev:\n    case Ff.Cook{+w, +o}:\n      split_at(Ov.o_d(o), F.p_sand(F.pot(w, z)), m, r, r2, h)\n    case o:\n      Inl{(Unit{}, h)}\n\n'%SPL
    # ready
    PA='Nat.add(Nat.add(Nat.mul(nn, m), Nat.mul(5n, m)), Nat.mul(dd, m))';GG='Nat.add(Nat.add(%s, Nat.mul(%s, m)), r2)'%(NLG,VK)
    COV=lambda c1='c1':'T.Le(%s, Nat.add(Nat.mul(%s, m), %s))'%(GG,c1,PA)
    READY='Sigma<&2, &2, Nat, +c1 => M.Both(%s, M.Both(%s, %s))>'%(KNZ(memc('c1')),FA,COV())
    ap=dict(nnp='Nat.mul(nn, m)',vkp='Nat.mul(%s, m)'%VK,ddp='Nat.mul(dd, m)',cp='Nat.mul(c, m)',np='Nat.mul(n, m)',vp='Nat.mul(%s, m)'%VZ,kp='Nat.mul(%s, m)'%KO,dp='Nat.mul(%s, m)'%DW,dq='Nat.mul(m, %s)'%DW,l2=NLG,p='m',l='lag',v=VZ,k=KO,d=DW)
    E=lambda l:put(le(l),ap)
    O_=lambda a,b:'St.OneOf(%s, %s)'%(E(a),E(b))
    FX=[('know',KNZ(mem())),('a0',E('nn + d <= n + k')),('a1',E('n + k <= nn + d')),('k1',E('k <= 1')),('fv','T.Le(%s, 5n)'%VK),('b0n',E('l2 + vkp <= nnp + 5*p + ddp')),('upn','St.OneOf(T.Le(nn, %s), %s)'%(VK,E('1 + nnp + 5*p + ddp <= l2 + vkp + p'))),('hr',E('r2 <= 120*p')),('b6',E('l + vp + r <= np + cp + 5*p + ddp'))]
    FT=al('+%s: %s'%x for x in FX);FN=al(x[0] for x in FX);hd=CXT+', +nn: Nat, '+FT;ar=CXA+', nn, '+FN
    pva=al(['dd','m',NLG,VK,'r2','nn'])
    CBv=lambda:al('f b z ck'.split()+MEM+['c1'])
    t+='# ---- A new c for the visit ----\n\n'
    t+='def fin_low(%s, h: Sigma<&2, &2, Nat, +c1 => M.Both(%s, M.Both(T.Le(Nat.add(nn, c1), 1116n), T.Le(c1, 120n)))>) -> %s:\n  (+c1, +s0) = h\n  (+s1, +s2) = s0\n  (+s3, +s4) = s2\n  (c1, (R.low_know(%s, know, %s, s4), (fine_low(ev, nn, %s, know, s3, a1), s1)))\n\n'%(hd.replace('h: Sigma','+h: Sigma'),COV(),READY,NZ('c1'),'below_nn(nn, c1, n, %s, %s, s3, a1, wo)'%(KO,DW),CBv())
    t=t.replace('def fin_low(%s, h: Sigma'%hd,LA('below_nn',['nn + c1 <= 1116','n + k <= nn + d','d <= k'],['n + c1 <= 1116'])+'def fin_low(%s, +wo: T.Le(%s, %s), +h: Sigma'%(hd,DW,KO))
    hdw=hd+', +wo: T.Le(%s, %s)'%(DW,KO);arw=ar+', wo'
    LOWE=E('l2 + r2 <= 1116*p + ddp')
    t+='def ready_low(%s, +lo: %s) -> %s:\n  fin_low(%s, Bk.pick_low(%s, b0n, hr, lo, fv, upn))\n\n'%(hdw,LOWE,READY,arw,pva)
    t+='def fin_keep(%s, +sh: Short(ev, z), +h: Sigma<&2, &2, Nat, +c1 => M.Both(%s, T.Le(c1, c))>) -> %s:\n  (+c1, +s0) = h\n  (+s1, +s2) = s0\n  (c1, (R.less_know(%s, know, s2), (fine_short(ev, %s, sh), s1)))\n\n'%(hdw,COV(),READY,NZ('c1'),CBv())
    US=lambda name,pf:'Bk.'+USE(name,ap,pf)
    PR=dict(vk='Bk.mul12(%s, %s, %s, m, swap_a(%s, %s, A.le_refl(%s)))'%(VK,KO,VZ,VZ,KO,VZ),nk='Bk.mul22(n, %s, nn, %s, m, a1)'%(KO,DW),dq='A.le_of_eq(Nat.mul(%s, m), Nat.mul(m, %s), A.mul_comm(%s, m))'%(DW,DW,DW))
    CUTL='St.OneOf(M.Both(T.Le(lag, Nat.add(%s, Nat.mul(m, %s))), T.Le(Nat.add(%s, Nat.mul(m, %s)), lag)), M.Both(T.Le(%s, 0n), T.Le(lag, Nat.mul(m, %s))))'%(NLG,DW,NLG,DW,NLG,DW)
    t+=LA('swap_a',['v <= v'],['v + k <= k + v'])+LA('swap_b',['v <= v'],['k + v <= v + k'])+LA('more_d',['x <= x'],['x <= x + d'])
    t+='def ready_keep(%s, +sh: Short(ev, z), +hk: T.Le(r2, r), h: %s) -> %s:\n  match h:\n    case Inl{+w9}:\n      fin_keep(%s, sh, Bk.pick_keep(%s, c, %s))\n    case Inr{+w9}:\n      ready_low(%s, %s)\n\n'%(hdw,CUTL,READY,arw,pva,
        US('fit_keep',['b6',PR['vk'],PR['nk'],'M.snd(T.Le(lag, Nat.add(%s, Nat.mul(m, %s))), T.Le(Nat.add(%s, Nat.mul(m, %s)), lag), w9)'%(NLG,DW,NLG,DW),PR['dq'],'hk']),arw,US('off_low',['M.fst(T.Le(%s, 0n), T.Le(lag, Nat.mul(m, %s)), w9)'%(NLG,DW),'hr']))
    # stall
    AC=lambda s:s # names
    t+='def fin_stall(%s, +j: Nat, +hj: T.Le(1n+j, c), +h: Sigma<&2, &2, Nat, +c1 => M.Both(%s, T.Le(c1, j))>) -> %s:\n  (+c1, +s0) = h\n  (+s1, +s2) = s0\n  +lo = {A.le_trans(1n+c1, 1n+j, c, s2, hj) : T.Le(1n+c1, c)}\n  (c1, (R.less_know(%s, know, A.le_trans(c1, 1n+c1, c, A.le_succ(c1), lo)), (fine_less(ev, %s, know, lo), s1)))\n\n'%(hdw,COV(),READY,NZ('c1'),CBv())
    c0=lambda s:re.sub(r'\bc\b',lambda g:'@',s)
    STALL=[('d0',E('d <= 0')),('hs',E('r2 + p <= r')),('b2s',E('1 + np + 5*p + ddp <= l + vp + p')),('ll',E('l2 <= l'))]
    ST_=al('+%s: %s'%x for x in STALL);SN=al(x[0] for x in STALL)
    ap2=dict(ap);ap2['cp']='Nat.mul(cc, m)'
    B6cc=put(le('l + vp + r <= np + cp + 5*p + ddp'),ap2)
    t+='def ready_stall_c(cc: Nat, %s, %s, +hc: T.Le(cc, c), +bc: %s) -> %s:\n  match cc:\n    case 0n:\n      Empty.absurd(%s, M.clash(%s))\n    case 1n++j:\n      fin_stall(%s, j, hc, Bk.pick_keep(%s, j, %s))\n\n'%(hdw,ST_,B6cc,READY,READY,US('no_stall',['bc','b2s','hs']),arw,pva,
        'Bk.'+USE('fit_stall',dict(ap,jp='Nat.mul(j, m)'),['bc',PR['vk'],PR['nk'],'A.mul_le_mul_r(%s, 1n, m, k1)'%KO,'A.mul_le_mul_r(%s, 0n, m, d0)'%DW,'ll','hs']))
    t=t.replace("A.mul_le_mul_r(%s, 1n, m, k1)"%KO,"one_times(%s, m, k1)"%KO)
    i=t.rindex('def ready_stall_c(')
    t=t[:i]+LA('drop_0',['k <= m + 0'],['k <= m'])+'def one_times(+k: Nat, +m: Nat, +h: T.Le(k, 1n)) -> T.Le(Nat.mul(k, m), m):\n  drop_0(Nat.mul(k, m), m, A.mul_le_mul_r(k, 1n, m, h))\n\n'+t[i:]
    SGE='Sigma<&2, &2, Nat, +c1 => M.Both(T.Le(c1, 120n), M.Both(%s, St.OneOf(T.Le(c1, 0n), T.Le(Nat.add(1n, Nat.add(Nat.mul(c1, m), %s)), Nat.add(%s, m)))))>'%(COV(),PA,GG)
    t+='def early_sum(%s, +early: %s, +h: %s) -> Sigma<&2, &2, Nat, +c1 => M.Both(%s, M.Both(T.Le(Nat.add(nn, c1), 1116n), T.Le(c1, 120n)))>:\n  (+c1, +s0) = h\n  (+s1, +s2) = s0\n  (+s3, +s4) = s2\n  (c1, (s3, (%s, s1)))\n\n'%(hdw,E('n <= v'),SGE,COV(),'Bk.'+USE('early',dict(ap),['a0','k1','early','five_of(%s, know)'%NUMZ,'s1']))
    US120=US('fit_120',['b0n','hr'])
    UPB=O_('n <= v','1 + np + 5*p + ddp <= l + vp + p')
    t+='def ready_stall(%s, +d0: %s, +hs: %s, +ll: %s, h: %s) -> %s:\n  match h:\n    case Inl{+w9}:\n      fin_low(%s, early_sum(%s, w9, Bk.least_at(120n, m, %s, %s, %s)))\n    case Inr{+w9}:\n      ready_stall_c(c, %s, d0, hs, w9, ll, A.le_refl(c), b6)\n\n'%(hdw,STALL[0][1],STALL[1][1],STALL[3][1],UPB,READY,arw,arw,PA,GG,US120,arw)
    QC='Bk.cut(lag, Nat.mul(m, %s))'%DW
    t+='def ready_split(%s, +b2: %s, h: %s) -> %s:\n  match h:\n    case Inl{+w9}:\n      ready_keep(%s, M.fst(Short(ev, z), T.Le(r2, r), w9), M.snd(Short(ev, z), T.Le(r2, r), w9), %s)\n    case Inr{+w9}:\n      ready_stall(%s, M.fst(T.Le(%s, 0n), T.Le(Nat.add(r2, m), r), w9), M.snd(T.Le(%s, 0n), T.Le(Nat.add(r2, m), r), w9), Bk.cut_less(lag, Nat.mul(m, %s), %s), b2)\n\n'%(hdw,UPB,SPL,READY,arw,QC,arw,DW,DW,DW,QC)
    t+='def low_form(+dd: Nat, +m: Nat, +l: Nat, +r: Nat, +h: LowLag(dd, m, l, r)) -> T.Le(Nat.add(l, r), Nat.add(Nat.mul(1116n, m), Nat.mul(dd, m))):\n  %%A.add_mul(1116n, dd, m) : T.Le(Nat.add(l, r), _)\n  h\n\n'.replace('%%','%')
    t+='def ready_by(%s, +b2: %s, h: St.OneOf(Change(ev, z, m, r, r2), LowLag(dd, m, %s, r2))) -> %s:\n  match h:\n    case Inl{+w9}:\n      ready_split(%s, b2, split(ev, z, m, r, r2, w9))\n    case Inr{+w9}:\n      ready_low(%s, low_form(dd, m, %s, r2, w9))\n\n'%(hdw,UPB,NLG,READY,arw,arw,NLG)
    # all facts
    NN='Nat.sub(Nat.add(n, %s), %s)'%(KO,DW)
    t+=LA('turn_a',['d + nn <= s'],['nn + d <= s'])+LA('turn_b',['s <= d + nn'],['s <= nn + d'])+LA('fits_in',['d <= k'],['d <= n + k'])
    XZ=Xz(XS)
    head2=al(['dd','m','lag','gs','n',VZ,XZ,'nn',VK,XZ,DW,KO])
    lines='a0, a1, swap_a(%s, %s, A.le_refl(%s)), swap_b(%s, %s, A.le_refl(%s)), more_d(%s, %s, A.le_refl(%s))'%(VZ,KO,VZ,VZ,KO,VZ,XZ,DW,XZ)
    B0=[E('l2 + vkp <= nnp + 5*p + ddp'),'T.Le(%s, Nat.add(Nat.add(Nat.add(Nat.mul(%s, m), Nat.mul(25n, m)), Nat.mul(dd, m)), gs))'%(NLG,XZ)]
    PROM='PromiseR(dd, ev, m, z, %s, r, r2)'%NLG
    t+='def ready_nn(%s, +nn: Nat, +know: %s, +book: %s, +wo: T.Le(%s, %s), +fv: T.Le(%s, 5n), +a0: %s, +a1: %s, +prom: %s) -> %s:\n'%(CXT,KNZ(mem()),BOOKZ(mem()),DW,KO,VK,E('nn + d <= n + k'),E('n + k <= nn + d'),PROM,READY)
    t+='  (+b0, +e1) = book\n  (+b1, +e2) = e1\n  (+b2, +e3) = e2\n  (+b3, +e4) = e3\n  (+b4, +e5) = e4\n  (+b5, +b6) = e5\n  (+hr, +hp) = prom\n'
    t+='  ready_by(%s, nn, know, a0, a1, oven_one(ev), fv, M.fst(%s, %s, Bk.low_at(%s, fv, %s, b0, b1, %s)), Bk.top_at(%s, fv, %s, b0, b1, b2), hr, b6, wo, b2, hp)\n\n'%(CXA,B0[0],B0[1],head2,lines,QC,head2,lines)
    ADD='A.add_sub_of_le(%s, Nat.add(n, %s), fits_in(%s, %s, n, wo))'%(DW,KO,DW,KO)
    SUM='Nat.add(%s, %s)'%(DW,NN);NK='Nat.add(n, %s)'%KO
    t+='def ready_go(%s, +know: %s, +book: %s, %s, +wo: T.Le(%s, %s), +prom: %s) -> Sigma<&2, &2, Nat, +nn => M.Both(M.Both(%s, %s), %s)>:\n  +e0 = {%s : {%s == %s : Nat}}\n  +a0 = {turn_a(%s, %s, %s, A.le_of_eq(%s, %s, e0)) : %s}\n  +a1 = {turn_b(%s, %s, %s, A.le_of_eq(%s, %s, Equal.sym(Nat, %s, %s, e0))) : %s}\n  (%s, ((a0, a1), ready_nn(%s, %s, know, book, wo, seats(ev, f, b, z, %s, know, fresh), a0, a1, prom)))\n\n'%(
        CXT,KNZ(mem()),BOOKZ(mem()),FRE,DW,KO,PROM,E('nn + d <= n + k'),E('n + k <= nn + d'),READY,ADD,SUM,NK,
        DW,NN,NK,SUM,NK,put(E('nn + d <= n + k'),{'nn':NN}),NK,DW,NN,NK,SUM,SUM,NK,put(E('n + k <= nn + d'),{'nn':NN}),NN,CXA,NN,al(MEM))
    # after the visit
    t+='# ---- The visit ----\n\n'
    t+=LA('new_cov',['l2 + vkp + r2 <= c1p + (nnp + 5*p + ddp)','nnp <= n2p','v2p <= vkp','c1p <= c2p'],['l2 + v2p + r2 <= n2p + c2p + 5*p + ddp'])
    t+=LA('nn_n2',['nn + d <= nk','nk <= n2 + d'],['nn <= n2'])+LA('v2_vk',['v2 <= k + v'],['v2 <= v + k'])
    AF='Ff.after(%s, ev, z)'%EN;MM='G.Mem{%s}'%al(v+'_' for v in MEM);RES=lambda z2:'Sigma<&2, &2, G.Mem, +h2 => %s>'%GOOD('h2',z2,NLG,'r2')
    GS=lambda m2:'G.Goes(%s, %s, %s, G.see(Du.f_l(f), z), %s, G.see(Du.f_l(f), z2))'%(DW,KO,memc('c1'),m2)
    H2=CXT+', +nn: Nat, +c1: Nat, +z2: F.Z, +book: %s, +a0: %s, +cov: %s'%(BOOKZ(mem()),E('nn + d <= n + k'),COV());A2=CXA+', nn, c1, z2, book, a0, cov'
    t+='def on_goes(%s, %s, +know2: %s, +goes: %s) -> %s:\n'%(H2,nats([v+'_' for v in MEM]),KNZ(MM,'z2'),GS(MM),RES('z2'))
    last='goes'
    for j in range(8): t+='  (+g%d, +t%d) = %s\n'%(j,j,last);last='t%d'%j
    V2=Xz(VIS,'z2');X2=Xz(XS,'z2')
    cov2='new_cov(%s)'%al([dict(l2=NLG,vkp='Nat.mul(%s, m)'%VK,r2='r2',c1p='Nat.mul(c1, m)',nnp='Nat.mul(nn, m)',p='m',ddp='Nat.mul(dd, m)',n2p='Nat.mul(n_, m)',v2p='Nat.mul(%s, m)'%V2,c2p='Nat.mul(c_, m)')[v] for v in LAWS['new_cov'][0]]+['cov','A.mul_le_mul_r(nn, n_, m, nn_n2(nn, %s, %s, n_, a0, g1))'%(DW,NK),'A.mul_le_mul_r(%s, %s, m, v2_vk(%s, %s, %s, g4))'%(V2,VK,V2,KO,VZ),'A.mul_le_mul_r(c1, c_, m, t7)'])
    t+='  (%s, (know2, Bk.book_visit(%s, five_of(%s, know2), g0, g1, g4, g5, g6, g2, g3, book, %s)))\n\n'%(MM,al(['dd','m','lag','gs','r','n','c',VZ,XZ,'w','n_','c_',V2,X2,'w_',DW,KO,'r2']),al(['Du.f_t(f)','b']+[v+'_' for v in MEM]+[SZ('z2')[v] for v in SEE]),cov2)
    t+='def on_mem(m2: G.Mem, %s, +know2: %s, +goes: %s) -> %s:\n  match m2:\n    case G.Mem{%s}:\n      on_goes(%s, %s, know2, goes)\n\n'%(H2,KNZ('m2','z2'),GS('m2'),RES('z2'),al('+'+v+'_' for v in MEM),A2,al(v+'_' for v in MEM))
    t+='def on_step(%s, +st: G.Step(Du.f_t(f), b, %s, G.see(Du.f_l(f), z), G.see(Du.f_l(f), z2), %s, %s)) -> %s:\n  (+m2, +e) = st\n  (+know2, +goes) = e\n  on_mem(m2, %s, know2, goes)\n\n'%(H2,memc('c1'),DW,KO,RES('z2'),A2)
    t+='def on_ready(%s, +nn: Nat, +book: %s, +a0: %s, %s, %s, +h: %s) -> %s:\n  (+c1, +e0) = h\n  (+know1, +e1) = e0\n  (+fine, +cov) = e1\n  on_step(%s, nn, c1, %s, book, a0, cov, Vi.visit(ev, %s, z, %s, know1, fresh, fine, does))\n\n'%(CXT,BOOKZ(mem()),E('nn + d <= n + k'),DOES,FRE,READY,RES(AF),CXA,AF,EN,al('c1' if v=='c' else v for v in MEM))
    t+='def on_go(%s, +book: %s, %s, %s, +h: Sigma<&2, &2, Nat, +nn => M.Both(M.Both(%s, %s), %s)>) -> %s:\n  (+nn, +e0) = h\n  (+aa, +rd) = e0\n  on_ready(%s, nn, book, M.fst(%s, %s, aa), does, fresh, rd)\n\n'%(CXT,BOOKZ(mem()),DOES,FRE,E('nn + d <= n + k'),E('n + k <= nn + d'),READY,RES(AF),CXA,E('nn + d <= n + k'),E('n + k <= nn + d'))
    t+='def on_good(%s, +good: %s, %s, %s, +prom: %s) -> %s:\n  (+know, +book) = good\n  on_go(%s, book, does, fresh, ready_go(%s, know, book, fresh, works_low(ev, %s, z, does), prom))\n\n'%(CXT,GOOD(mem()),DOES,FRE,PROM,RES(AF),CXA,CXA,EN)
    t+='def on_h(h: G.Mem, %s, +good: %s, %s, %s, +prom: %s) -> %s:\n  match h:\n    case G.Mem{%s}:\n      on_good(%s, good, does, fresh, prom)\n\n'%(prm(CX),GOOD('h'),DOES,FRE,PROM,RES(AF),al('+'+v for v in MEM),CXA)
    t+='def on_sand(%s, +s: Sigma<&2, &2, G.Mem, +h => %s>, %s, %s, +prom: %s) -> %s:\n  (+h, +good) = s\n  on_h(h, %s, good, does, fresh, prom)\n\n'%(prm(CX),GOOD('h'),DOES,FRE,PROM,RES(AF),al(CX))
    SP='Sm.Spot{+f, +m, +owed, +b, +ck, +z, +lag, +gc, +gs}'
    t+='''def visits(x: Sm.Spot, +dd: Nat, +r: Nat, +r2: Nat, +ev: Ff.Ev, +s: SandR(dd, r, x), +v: Sm.Visit(ev, x), +g: PromiseR(dd, ev, Sm.s_m(x), Sm.s_z(x), Sm.s_lag(Sm.visited(ev, x)), r, r2)) -> SandR(dd, r2, Sm.visited(ev, x)):
  match x:
    case %s:
      (+does, +e0) = v
      (+fresh, +facts) = e0
      on_sand(%s, s, does, fresh, g)

# FiveSeam.SandVisits for Sand and Promise.
def sand_visits(~room: Sm.Spot -> Nat, +dd: Nat, +x: Sm.Spot, +ev: Ff.Ev, +p: Sm.Par(x), +s: Sand(~room, dd, x), +v: Sm.Visit(ev, x), +g: Promise(~room, dd, ev, x)) -> Sand(~room, dd, Sm.visited(ev, x)):
  visits(x, dd, room(x), room(Sm.visited(ev, x)), ev, s, v, g)

'''%(SP,al(CX))
    # bounds
    t+='# ---- The bound ----\n\n'+LA('bound_on',['l + vp <= np + 5*p + ddp','np <= 1225*p'],['l <= 1230*p + ddp'])
    t+='def bound_sum(+dd: Nat, +p: Nat, +l: Nat, +h: T.Le(l, Nat.add(Nat.mul(1230n, p), Nat.mul(dd, p)))) -> T.Le(l, Nat.mul(Nat.add(1230n, dd), p)):\n  %Equal.sym(Nat, Nat.mul(Nat.add(1230n, dd), p), Nat.add(Nat.mul(1230n, p), Nat.mul(dd, p)), A.add_mul(1230n, dd, p)) : T.Le(l, _)\n  h\n\n'
    PR_=prm(PRE);PA_=al(PRE)
    t+='def bound_good(%s, %s, +good: %s) -> T.Le(lag, Nat.mul(Nat.add(1230n, dd), m)):\n  (+know, +book) = good\n  (+b0, +e0) = book\n  bound_sum(dd, m, lag, %s)\n\n'%(PR_,prm(MEM),GOOD(mem()),USE('bound_on',dict(l='lag',vp='Nat.mul(%s, m)'%VZ,np='Nat.mul(n, m)',p='m',ddp='Nat.mul(dd, m)'),['b0','A.mul_le_mul_r(n, 1225n, m, most_of(%s, know))'%NUMZ]))
    t+='def bound_h(h: G.Mem, %s, +good: %s) -> T.Le(lag, Nat.mul(Nat.add(1230n, dd), m)):\n  match h:\n    case G.Mem{%s}:\n      bound_good(%s, %s, good)\n\n'%(PR_,GOOD('h'),al('+'+v for v in MEM),PA_,al(MEM))
    t+='def bound_at(%s, +s: Sigma<&2, &2, G.Mem, +h => %s>) -> T.Le(lag, Nat.mul(Nat.add(1230n, dd), m)):\n  (+h, +good) = s\n  bound_h(h, %s, good)\n\n'%(PR_,GOOD('h'),PA_)
    t+='''def bounds_r(x: Sm.Spot, +dd: Nat, +r: Nat, +s: SandR(dd, r, x)) -> T.Le(Sm.s_lag(x), Nat.mul(Nat.add(1230n, dd), Sm.s_m(x))):
  match x:
    case %s:
      bound_at(%s, s)

# FiveSeam.Bounds, with dd ticks more.
def bounds(~room: Sm.Spot -> Nat, +dd: Nat, +x: Sm.Spot, +p: Sm.Par(x), +s: Sand(~room, dd, x)) -> T.Le(Sm.s_lag(x), Nat.mul(Nat.add(1230n, dd), Sm.s_m(x))):
  bounds_r(x, dd, room(x), s)
'''%(SP,PA_)
    t=t.replace('import ./FiveOven.bend as Ov\n','import ./FiveOven.bend as Ov\nimport ./FiveMoves.bend as Fm\n')
    ALL=['Coal{s7, g7}','Roll{w7, s7, d7}','End{}','Link{}','Six{m7, u7}','Eight{m7, u7}','Bare{w7}','Outlet{w7}']
    laws=t.split('\ndef ')
    for i,l in enumerate(laws):
        if not l.startswith(('Change','Short(')): laws[i]=re.sub(r'    case o:\n(      .*\n)',lambda g:''.join('    case Ff.%s:\n%s'%(e,g[1]) for e in ALL),l)
    t='\ndef '.join(laws)
    write('FiveSandGlueSand',t)
if __name__=='__main__':
    for a in sys.argv[1:]:globals()[a]()
