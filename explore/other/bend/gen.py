#!/usr/bin/env python3
"""Writes model/FiveSand*.bend: gen.py [groups]. From explore/other/bend. events.py says what is claimed, prover.py finds the proofs."""
import sys,os
from events import *;from prover import *;from tree import setup,order,primed
ROOT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','..','model')
GROUPS=dict(Idle=('smelters',['calm','idle','pause']),Tick=('the change to the next tick',['tick']),Six=('the unloader 6',['six']),
  Eight=('the unloader 8',['eight']),End=('the phase end P and the conveyor O outside',['end','out']),More=('blocks that make nothing worse',['more']))
SA=['s'+x for x in 'lhare']
TITLE=dict(more='A smelter works, or a clock runs on, and the smelters hold no less than before.',calm='A smelter works, or a clock runs on: nothing gets worse.',idle='A smelter without sand stands still.',pause='A smelter stands still for another reason; the main line has to allow it.',
 tick='The next tick: everyone waits for a visit again, up to 5 more is asked, items come. If items are thrown away, O and the inlet are full.',
 six_no='6 has its turn and moves nothing.',eight_no='8 has its turn and moves nothing.',six='6 moves one sand.',eight='8 moves one sand.',
 end_no='P keeps its sand: it has none, or nobody takes it.',end='P gives one sand.',out_send='O sends one sand to P.',out_wait='O sends nothing.')
HEAD='''import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T
'''
GEN='# Written by explore/other/bend/gen.py; explore/other/sand/INVARIANT.md explains the lines.\n'
def params(vs):return ', '.join('+%s: Nat'%v for v in vs)
def base():
    pf={'c <= 120':'hc','x6 <= 17':'h6','x8 <= 11':'h8'};g=['195 + c <= 1225','195 + c + x6 <= 1165 + 39','195 + c + x8 <= 1165 + 39','195 + c + x6 + x8 <= 1105 + 39 + 39']
    START=pair([lin(l,cert(list(pf),l),pf) for l in g])
    I=inv();o=HEAD+'''
# The sand half of the print with five smelters (FiveBelt.five): the invariant, on plain numbers.
# Every event of a tick keeps it: FiveSandIdle, FiveSandTick, FiveSandSix, FiveSandEight, FiveSandEnd.
'''+GEN+'''#
# l h a r e: for each smelter 20 * sand + steps left of its craft + (1 once it is visited in this tick).
# n: 200 + the smelter-ticks behind - (the smelters not visited yet), rounded up. c: room that the coal half may use.
# x6, x8: visits until 6 and 8 surely have a turn for sand, counted after this tick's visit. u6, u8: their visits of rest
# after a move, one more once visited. q: items in P. k: items in O and waiting before it. t: 1 if E is next at P.
# p: tens that O brings, 1 on average: before its visit 2 if it sends now, 0 if it should but is empty, else 1; after
# it 1 if it sends in the next tick, else 0. z: the tens of P's sand that count, 4, or 2 once P is visited.

'''
    for k,t in (('main','n is at most 1225 (1025 ticks behind), less what A and R may still lack until 6 and 8 have their turns.'),('small','Ranges.'),('count','No sand gets lost: what is behind is in the print or was asked for just now, but for 40.'),
                ('arm','While P isn\'t full O brings enough. This is what the count becomes when items are thrown away.'),('mode','Open: P gives sand away as fast as it comes; or full: E, H, both and L are supplied.')):
        o+='# %s\ndef %s(%s) -> Data:\n  %s\n\n'%(t,k.capitalize(),params(NUM),typ(I[k]))
    al=', '.join(NUM);o+='def Inv(%s) -> Data:\n  %s\n\n'%(params(NUM),conj(['%s(%s)'%(k.capitalize(),al) for k in I]))
    o+='# sl sh sa sr se: the sand in the smelters. L and A never lose sand but to their craft, so 39 steps are left without it.\ndef Stock(%s) -> Data:\n  %s\n\n'%(params(list('lhare')+SA),conj([le(l) for l in STOCK]))
    o+='''def cmp_go(+a: Nat, +b: Nat, x: {Nat.is_le(a, b) == True{} : Bool} | {Nat.is_lt(b, a) == True{} : Bool}) -> St.OneOf(T.Le(a, b), T.Le(1n+b, a)):
  match x:
    case Inl{+e}:
      Inl{e}
    case Inr{+e}:
      Inr{A.succ_le_of_lt(b, a, e)}

def cmp(+a: Nat, +b: Nat) -> St.OneOf(T.Le(a, b), T.Le(Nat.add(1n, b), a)):
  cmp_go(a, b, A.le_or_gt(a, b))

# The empty print before the first visit: no sand, 39 steps left everywhere, nobody visited, so n is 200 - 5.
def start(+c: Nat, +x6: Nat, +x8: Nat, +t: Nat, +hc: T.Le(c, 120n), +h6: T.Le(x6, 17n), +h8: T.Le(x8, 11n), +ht: T.Le(t, 1n)) -> Inv(39n, 39n, 39n, 39n, 39n, 195n, c, x6, x8, 0n, 0n, 0n, 0n, 1n, 4n, t):
  (@START, ((h6, (h8, ({==}, ({==}, ({==}, ({==}, ({==}, (ht, {==})))))))), ({==}, (Inr{({==}, {==})}, Inl{({==}, {==})}))))
'''
    return o.replace('@START',START)
def dests(items,var):
    """items: names, or (name, items) to open that part at once: parts have to be opened from left to right"""
    s='';cur=var
    for j,it in enumerate(items):
        nm=it if isinstance(it,str) else it[0]
        if j<len(items)-1:
            nx=(items[j+1] if isinstance(items[j+1],str) else items[j+1][0]) if j==len(items)-2 else '%s_%d'%(var,j)
            s+='  (+%s, +%s) = %s\n'%(nm,nx,cur);cur=nx
        if not isinstance(it,str):s+=dests(it[1],nm)
    return s
def group(g):
    what,pre=GROUPS[g];o=HEAD+'import ./FiveSand.bend as S\n\n# FiveSand\'s invariant is kept by every visit of %s.\n'%what+GEN;last=[]
    for n in events():
        if not any(n.startswith(p) for p in pre):continue
        ch,hy,dj,goals=setup(n);raw=events()[n][1];w=Writer();I=inv();res=[]
        new=[v+'_' if v in ch else v for v in NUM];ex=[v+'_' for v in ch]
        pf={};cf={};body='';iv=list(I);vs=NUM+ex+SA
        its=[]
        for k in iv:
            if len(I[k])==1:
                L=I[k][0]
                if len(L)==1:pf[L[0]]='i_'+k;its.append('i_'+k)
                else:
                    ns=['%sv%d'%(k[0],i) for i in range(len(L))];its.append(('i_'+k,ns));pf.update({l:a for l,a in zip(L,ns)})
            else:cf[str(I[k])]='i_'+k;its.append('i_'+k)
        body+=dests(its,'inv')
        ns=['st%d'%i for i in range(len(STOCK))];body+=dests(ns,'stock');pf.update(dict(zip(STOCK,ns)))
        ev=[]
        evn=['w%d'%i for i in range(len(raw))]
        if len(raw)==1:evn=['went']
        maingiven=False;its=[]
        for d,a in zip(raw,evn):
            if isinstance(d,tuple):
                ev.append('S.Main(%s)'%', '.join(new));L=[primed(l,ch) for l in I['main'][0]];maingiven=a
            else:
                d=[[fix(l) for l in b] for b in d];ev.append(typ(d))
                if len(d)>1:cf[str(d)]=a;its.append(a);continue
                L=d[0]
            if len(L)==1:pf[L[0]]=a;its.append(a)
            else:
                ns=['%sh%d'%(a,i) for i in range(len(L))];its.append((a,ns));pf.update(dict(zip(L,ns)))
        body+=dests(its,'went') if len(raw)>1 else dests(its[0][1],'went') if not isinstance(its[0],str) else ''
        for k,gl in goals.items():
            if gl==I[k]:res.append('i_'+k if len(I[k])>1 or len(I[k][0])==1 else pair([pf[l] for l in I[k][0]]));continue
            if k=='main' and maingiven:res.append(pair([pf[primed(l,ch)] for l in I['main'][0]]));continue
            nm=n+'_'+k;t=prove(nm,hy,order(k,dj),gl);L,C,v2=emit(w,nm,t,gl)
            res.append('%s(%s)'%(nm,', '.join(v2+[pf[l] for l in L]+[cf[str(d)] for d in C])))
        o+='\n# ---- %s ----\n\n'%n+re.sub(r'(?<!\w)cmp\(','S.cmp(','\n'.join(w.out))
        t=next(v for k,v in TITLE.items() if n.startswith(k))
        evname=''.join(p.capitalize() for p in n.split('_'));names_=[v for v in vs]
        evv=variables([l for l in hy if l not in sum([sum(I[k],[]) for k in iv],[])+STOCK]+[l for d in dj if d not in I.values() for b in d for l in b])
        if maingiven:evv=[v for v in vs if v in evv or v in new]
        evv=[v for v in vs if v in evv]
        o+='\n# %s\ndef %s(%s) -> Data:\n  %s\n\ndef %s(%s, +inv: S.Inv(%s), +stock: S.Stock(%s), +went: %s(%s)) -> S.Inv(%s):\n%s  %s\n'%(t,evname,params(evv),conj(ev),n,params(vs),', '.join(NUM),', '.join(list('lhare')+SA),evname,', '.join(evv),', '.join(new),body,pair(res))
    return o
if __name__=='__main__':
    for g in sys.argv[1:] or ['']+list(GROUPS):
        g='' if g=='base' else g
        f=os.path.join(ROOT,'FiveSand%s.bend'%g);t=base() if not g else group(g);open(f,'w').write(t);print(f[-20:],len(t))
