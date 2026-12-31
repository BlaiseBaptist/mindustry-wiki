#!/usr/bin/env python3
"""Writes model/FiveSandGlueHeld.bend: the events of FiveSand with the smelters split into sand, steps left and visits. From explore/other/bend."""
import os,re
from events import *;from prover import *
from tree import setup
from gen import params,dests,ROOT
W='lhare'
Y=lambda s,f,v:'(20*%s + (%s + %s))'%(s,f,v)
BIN=[a+x for x in W for a in 'sfv']
ARG='n c x6 x8 u6 u8'.split()+BIN+'q k p z t'.split()
BINS=sum([['s%s <= 10'%x,'f%s <= 39'%x,'v%s <= 1'%x] for x in W],[])+['39 <= 20*sl + fl','39 <= 20*sa + fa']
TAIL=['c <= 120','u6 <= 5','u8 <= 5']
par=lambda e:e if re.fullmatch(r'\w+',e) else '(%s)'%e
def sub(line,m): # variables -> expressions
    return re.sub(r"[a-zA-Z_]\w*'?",lambda g:m.get(g.group(0),g.group(0)),line)
FILE=dict(idle='Idle',pause='Idle',calm='Idle',tick='Tick',six='Six',eight='Eight',end='End',out='End',more='More')
out=[]
def whole(hyps,goal): # as cert, with whole weights
    c=cert(hyps,goal)
    if c is not None:return c
    import z3
    g=D(goal);zs=[z3.Int('w%d'%i) for i in range(len(hyps))];s=Solver();s.set('timeout',5000);s.add([w>=0 for w in zs])
    for k in {k for h in hyps for k in D(h)}|set(g):s.add(z3.Sum([D(h).get(k,0)*w for h,w in zip(hyps,zs)]+[z3.IntVal(0)])<=g.get(k,0))
    if s.check()!=sat:return None
    m=s.model();return [(h,m.eval(w,model_completion=True).as_long()) for h,w in zip(hyps,zs) if m.eval(w,model_completion=True).as_long()>0]
def held(new): return 'Held(%s)'%', '.join(nat(new[v]) for v in ARG)
def law(name,note,ev,change,hyp,given=None):
    """change: new expression of an argument; hyp: lines or disjunctions (lists of lists)"""
    ch,_,_,_=setup(ev);raw=events()[ev][1]
    new={v:change.get(v,v) for v in ARG}
    old={v:v for v in ARG}
    def nums(a):
        d={v:par(a[v]) for v in ARG}
        d.update({x:Y(par(a['s'+x]),par(a['f'+x]),par(a['v'+x])) for x in W});return d
    o,nw=nums(old),nums(new)
    m={v:o[v] for v in NUM};m.update({v+"'":nw[v] for v in NUM});m.update({'s'+x:'s'+x for x in W})
    fresh=[]
    for e in list(change.values()):
        for v in variables([e+' <= 0']):
            if v not in ARG and v not in fresh:fresh.append(v)
    single=[h for h in hyp if isinstance(h,str)];multi=[h for h in hyp if not isinstance(h,str)]
    hp=['+h%d: %s'%(i,le(h)) for i,h in enumerate(single)]+['+d%d: %s'%(i,typ(h)) for i,h in enumerate(multi)]
    pf={h:'h%d'%i for i,h in enumerate(single)};df={str(h):'d%d'%i for i,h in enumerate(multi)}
    for i,l in enumerate(BINS):pf[l]='b%d'%i
    pf.update(dict(zip(TAIL,('hc','hu','hv'))))
    def show(l):
        c=whole(list(pf),l)
        if c is None:raise SystemExit('%s: %s'%(name,l))
        return lin(l,c,pf)
    went=[];main=False
    for d in raw:
        if isinstance(d,tuple):went.append('main');main=True;continue
        d=[[sub(l,m) for l in b] for b in d]
        if len(d)>1:
            if str(d) in df:went.append(df[str(d)]);continue
            for i,b in enumerate(d):
                if all(whole(list(pf),l) is not None for l in b):went.append(inj(i,len(d),pair([show(l) for l in b])));break
            else:raise SystemExit('%s: %s'%(name,d))
        else:went.append(pair([show(l) for l in d[0]]))
    if main:hp.append('+main: S.Main(%s)'%', '.join(nat(nw[v]) for v in NUM))
    newbins=[sub(l,{v:par(new[v]) for v in ARG}) for l in BINS]
    vs=ARG+fresh;al=', '.join
    g=ev.split('_')[0]
    call='%s.%s(%s, inv, stock_of(%s, bins), %s)'%(FILE[g],ev,al([nat(o[v]) for v in NUM]+[nat(nw[v]) for v in ch]+['s'+x for x in W]),al(BIN),pair(went))
    ty=held(new);hy=''.join(', '+h for h in hp);names_=''.join(', '+h[1:].split(':')[0] for h in hp)
    out.append('def %s_in(%s, +inv: S.Inv(%s), +bins: Bins(%s), +hc: %s, +hu: %s, +hv: %s%s) -> %s:\n%s  (%s, (%s, %s))\n'%(name,params(vs),al(nat(o[v]) for v in NUM),al(BIN),*[le(l) for l in TAIL],hy,ty,
        dests(['b%d'%i for i in range(len(BINS))],'bins'),call,pair([show(l) for l in newbins]),pair([show(sub(l,{v:par(new[v]) for v in ARG})) for l in TAIL])))
    out.append('# %s\ndef %s(%s, +held: %s%s) -> %s:\n%s  %s_in(%s, inv, bins, hc, hu, hv%s)\n'%(note,name,params(vs),held(old),hy,ty,dests(['inv',('bh',['bins',('tl',['hc','hu','hv'])])],'held'),name,al(vs),names_))
HEAD='''import Base
import ./Arith.bend as A
import ./FiveSand.bend as S
'''+''.join('import ./FiveSand%s.bend as %s\n'%(x,x) for x in('Eight','End','Idle','More','Six','Tick'))+'''import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The events of FiveSand, with each smelter's number taken apart: its sand s, the steps left of
# its craft before the last one f, and how often it was visited in this tick v (0 or 1).
# Written by explore/other/bend/glue.py.

'''
def main():
    bins=conj([le(l) for l in BINS]);al=', '.join
    d={v:v for v in ARG};d.update({x:Y('s'+x,'f'+x,'v'+x) for x in W})
    s='def Bins(%s) -> Data:\n  %s\n\n'%(params(BIN),bins)
    s+='# The invariant between two visits: FiveSand.Inv, small stocks, and little enough room kept for coal.\ndef Held(%s) -> Data:\n  M.Both(S.Inv(%s), M.Both(Bins(%s), %s))\n\n'%(params(ARG),al(nat(d[v]) for v in NUM),al(BIN),conj([le(l) for l in TAIL]))
    pf={l:'b%d'%i for i,l in enumerate(BINS)}
    st=[sub(l,{x:Y('s'+x,'f'+x,'v'+x) for x in W}) for l in STOCK]
    s+='def stock_of(%s, +bins: Bins(%s)) -> S.Stock(%s):\n%s  %s\n\n'%(params(BIN),al(BIN),al([nat(d[x]) for x in W]+['s'+x for x in W]),dests(list(pf.values()),'bins'),pair([lin(l,cert(list(pf),l),pf) for l in st]))
    keep=['1 <= 1'][:0]
    for x in W:
        X=x.upper();v={'v'+x:'1 + v'+x}
        law('idle_'+x,'%s has too little sand and stands still.'%X,'idle_'+x,dict(v,n='1 + n'),['s%s <= 1'%x,'v%s <= 0'%x])
        law('pause_'+x,'%s stands still for another reason.'%X,'pause_'+x,dict(v,n='1 + n'),['v%s <= 0'%x])
        law('steps_'+x,'%s works, and its craft goes on. Its last step may take longer.'%X,'more',dict(v,**{'f'+x:'f_'}),['v%s <= 0'%x,'2 <= s'+x,'f%s <= 1 + f_'%x,'f_ <= f'+x])
        law('ends_'+x,'%s works, and its craft ends.'%X,'more',dict(v,**{'f'+x:'f_','s'+x:'s_'}),['v%s <= 0'%x,'s%s <= 2 + s_'%x,'2 + s_ <= s'+x,'f%s <= 0'%x,'f_ <= 39','39 <= f_'])
    law('calm','The clocks run on, and less room is kept for coal, or the count is lower.','calm',dict(n='n_',c='c_',x6='x6_',x8='x8_',u6='u6_',u8='u8_'),["n_ <= n","c_ <= c","x6_ <= x6","x8_ <= x8","u6 <= u6_","u8 <= u8_","u6_ <= 5","u8_ <= 5"])
    law('six_no','6 has its turn for sand and moves nothing.','six_no',dict(x6='x6_'),['x6_ <= 17',[['sh <= 0','sr <= 0'],['10 <= sa','sh <= sr','sr <= sh']]])
    mv=lambda f,g:({'s'+f:'g_','s'+g:'1 + s'+g},['s%s <= 1 + g_'%f,'1 + g_ <= s'+f,'1 + s%s <= 10'%g])
    for f,g,more in (('h','a',['sr <= sh']),('r','a',['sh <= sr']),('h','r',['1 + sr <= sh',[['10 <= sa'],['sr <= 0']]]),('r','h',['1 + sh <= sr',[['10 <= sa'],['sh <= 0']]])):
        c,h=mv(f,g);law('six_%s%s'%(f,g),'6 moves one sand from %s to %s.'%(f.upper(),g.upper()),'six_%s%s'%(f,g),dict(c,x6='17',u6='5'),h+more+['u6 <= 0'])
    law('eight_no','8 has its turn for sand and moves nothing.','eight_no',dict(x8='x8_'),['x8_ <= 11','sh <= sr','sr <= sh','sr <= se','se <= sr'])
    for f in 'hre':
        for g in 'hre':
            if f!=g:
                o=[w for w in 'hre' if w not in(f,g)][0];c,h=mv(f,g)
                law('eight_%s%s'%(f,g),'8 moves one sand from %s to %s.'%(f.upper(),g.upper()),'eight_%s%s'%(f,g),dict(c,x8='11',u8='5'),h+['1 + s%s <= s%s'%(g,f),'s%s <= s%s'%(o,f),'s%s <= s%s'%(g,o),'u8 <= 0'])
    z=['4 <= z','z_ <= 2','2 <= z_']
    law('end_no','P keeps its sand: it has none, or nobody takes it.','end_no',dict(z='z_'),z+[[['q <= 0'],['10 <= sh','10 <= sl','10 <= se']]])
    q=['q <= 1 + q_','1 + q_ <= q']+z
    for g,t,m in (('e','t_ <= 0',[[['1 <= t'],['10 <= sh','10 <= sl']]]),('h','1 <= t_',[[['t <= 0'],['10 <= se']]]),('l','1 <= t_',[[['t <= 0'],['10 <= se']],'10 <= sh'])):
        law('end_'+g,'P gives one sand to %s.'%g.upper(),'end_'+g,{'s'+g:'1 + s'+g,'q':'q_','z':'z_','t':'t_'},q+['1 + s%s <= 10'%g,t]+(['t_ <= 1'] if g!='e' else [])+m)
    law('out_send','O sends one sand to P.','out_send',dict(q='1 + q',k='k_',p='p_'),['k <= 1 + k_','1 + k_ <= k','1 + q <= 10','2 <= p','p_ <= 0'])
    law('out_wait','O sends nothing.','out_wait',dict(p='p_'),[[['p_ <= p','p <= p_'],['10 <= q','p_ <= 0']]])
    S5='(20*sl + (fl + 0)) + (20*sh + (fh + 0)) + (20*sa + (fa + 0)) + (20*sr + (fr + 0)) + (20*se + (fe + 0))'
    law('night','The next tick: nobody is visited yet, and items came.','tick',dict({'v'+x:'0' for x in W},n='n_',x6='x6_',x8='x8_',u6='u6_',u8='u8_',k='k_',p='p_',z='z_'),
        sum([['v%s <= 1'%x,'1 <= v'+x] for x in W],[])[1::2]+sum([['%s <= 1 + %s_'%(x,x),'1 + %s_ <= %s'%(x,x)] for x in('x6','x8','u6','u8')],[])
        +['n_ <= n','k <= k_','z <= 2','p_ <= 2','4 <= z_','z_ <= 4',[['1 + p <= p_','p_ <= 1 + p'],['k_ <= 0','p_ <= 0']],[['15 <= k_'],['n_ <= %s + 20*q + 20*k_ + 40'%S5]]])
    f=os.path.join(ROOT,'FiveSandGlueHeld.bend');t=HEAD+s+'\n'.join(out);open(f,'w').write(t);print(len(t),len(out))
if __name__=='__main__':main()
