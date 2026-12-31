#!/usr/bin/env python3
"""Writes model/FiveSandGlue.bend and the files for each kind of visit: gluez.py NAME... From explore/other/bend."""
import os,re,sys
sys.argv,av=[sys.argv[0]],sys.argv[1:]
import io,contextlib
with contextlib.redirect_stdout(io.StringIO()):
    import glue
from glue import *
MEM='n c x6 x8 u6 u8 w'.split()
SEE=BIN+'q y vy vp t u vu o vo'.split()
TY=lambda v:'F.Arm' if v in('u','o','u_','o_') else 'Nat'
al=', '.join
ps=lambda vs:al('+%s: %s'%(v,TY(v)) for v in vs)
VIS='vl + vh + va + vr + ve'
XS=' + '.join('20*s%s + f%s'%(x,x) for x in W)+' + 20*q + 20*y'
IMP=dict(A='Arith',B='Blocks',C='FiveSandGlueClock',Ck='FiveCook',Co='FiveKay',Du='FiveDusk',E8='FiveEightGo',En='PhaseEnd',En5='FiveEnd',F='FiveState',Ff='FiveFacts',Fg='FiveGive',G='FiveSandGlue',H='FiveSandGlueHeld',
  L='Law',Li='FiveLift',Lk='FiveLink',M='Machine',Ov='FiveOven',P='FiveBoard',Qu='FiveQuiet',S='FiveSand',S6='FiveSixGo',Sh='FiveShip',Si='FiveSixSi',So='FiveSixOre',St='Stock',T='Timing',Tn='FiveTurns',Fm='FiveMoves')
def heads(names,text): return 'import Base\n'+''.join('import ./%s.bend as %s\n'%(IMP[k],k) for k in sorted(names.split(),key=lambda k:IMP[k]))+'\n'+text+'# Written by explore/other/bend/gluez.py.\n\n'
def write(name,t):
    open(os.path.join(ROOT,name+'.bend'),'w').write(t);print(name,len(t))
def mem(m={}): return 'G.Mem{%s}'%al(nat(m.get(v,v)) for v in MEM)
def seen(m={}): return 'G.See{%s}'%al(m.get('@'+v) or nat(m.get(v,v)) for v in SEE)
KNOW='G.Know(t, b, %s, %s)'
STEP='G.Step(t, b, %s, %s, %s, %s, %s)'
LINES=['n_ + d <= n + k','n + k <= n_ + d','w_ <= w','w <= w_','V_ <= k + V','k + V <= V_','X <= X_ + d']
def num(v,m): return par(m.get(v,v))
def lines(m2,s2,d,k):
    """the facts of a step, for the new memory and the new view"""
    r={'n_':num('n',m2),'w_':num('w',m2),'d':d,'k':k,'V':'(%s)'%VIS,'X':'(%s)'%XS,'V_':'(%s)'%sub(VIS,{v:num(v,s2) for v in SEE}),'X_':'(%s)'%sub(XS,{v:num(v,s2) for v in SEE})}
    return [sub(l,r) for l in LINES]
def prove_lines(ls,pf):
    o=[]
    for l in ls:
        c=whole(list(pf),l)
        if c is None:raise SystemExit('line '+l)
        o.append(lin(l,c,pf))
    return pair(o)
def arg_held(m={}): # arguments of Held's laws from memory and view
    d={v:v for v in ARG};d.update(k='(y + w)',p='@tens',z='@heap');d.update(m)
    return [d[v] for v in ARG]
def base():
    n2=lambda v:v+'2'
    t=heads('A B C F H L M P S St T Tn En5','''# The sand half on the print with five smelters. What it sees of the state (See), the numbers that it
# remembers beside it (Mem), and what it knows of both (Know): FiveSand's invariant, and that the timers of the
# unloaders 6 and 8 fit the numbers for their next turns for sand.
''')
    t+='''# For the smelters L H A R E: sand, steps left before the last one, and visits in this tick. q: sand in the end P. y: sand in the
# phase conveyor outside, vy, vp: their visits. t: 1 if E is next at P. u, o: the unloaders 6 and 8, vu, vo: their visits.
type See is Data:
  See{%s}

# n: 200 + the smelter-ticks behind - (the smelters not visited yet), rounded up. c: the room that coal keeps. x6, x8, u6, u8: the clocks of
# FiveSandGlueClock. w: the sand that is due and not in the print, in whole items.
type Mem is Data:
  Mem{%s}

'''%(al('%s: %s'%(v,TY(v)) for v in SEE),al('%s: Nat'%v for v in MEM))
    t+='''def see(+l: B.Luck, +z: F.Z) -> See:
  See{%s,
    F.k_n(F.z_p(z)), F.k_n(F.z_y(z)), L.count(F.z_done(z), 14n), L.count(F.z_done(z), 12n), M.ones(En5.east_next(En5.six(l), F.k_turn(F.z_p(z)))),
    F.z_u(z), L.count(F.z_done(z), 2n), F.z_v(z), L.count(F.z_done(z), 8n)}

'''%al('F.p_sand(F.z_%s(z)), F.p_left(F.z_%s(z)), L.count(F.z_done(z), %dn)'%(x,x,dict(a=0,r=3,h=5,l=7,e=9)[x]) for x in W)
    t+='''# The tens that O brings, 1 on average. v: its visits in this tick, y: what it holds.
def two_if(y: Nat) -> Nat:
  match y:
    case 0n:
      0n
    case 1n+k:
      2n

def tens(b: F.Beat, v: Nat, y: Nat) -> Nat:
  match b v:
    case F.Cold{} _:
      0n
    case F.Rest{} _:
      1n
    case F.Go{} 0n:
      two_if(y)
    case F.Go{} 1n+k:
      0n

# The tens of P's sand that count.
def heap(v: Nat) -> Nat:
  match v:
    case 0n:
      4n
    case 1n+k:
      2n

def Know(+t: M.Timing, +b: F.Beat, m: Mem, s: See) -> Data:
  match m s:
    case Mem{%s} See{%s}:
      M.Both(H.Held(%s), M.Both(C.Clock(True{}, P.unit(t), P.full(t), F.m_time(u), F.m_last(u), vu, x6, u6), C.Clock(False{}, P.unit(t), P.full(t), F.m_time(o), F.m_last(o), vo, x8, u8)))

'''%(al('+'+v for v in MEM),al('+'+('fe1' if v=='t' else v) for v in SEE),al('Nat.add(y, w)' if v=='k' else 'tens(b, vy, y)' if v=='p' else 'heap(vp)' if v=='z' else 'fe1' if v=='t' else v for v in ARG))
    t=t.replace('fe1','et')
    X2=lambda e:re.sub(r'[a-z]\w*',lambda g:g.group(0)+'2',e)
    ls=[l for l in LINES]
    r={'V':'(%s)'%VIS,'X':'(%s)'%XS,'V_':'(%s)'%X2(VIS),'X_':'(%s)'%X2(XS),'n_':'n2','w_':'w2'}
    ls=[sub(l,r) for l in LINES]
    t+='''# How the numbers go on. d: 1 if a smelter worked, k: 1 if a smelter was visited.
def Goes(+d: Nat, +k: Nat, m: Mem, s: See, m2: Mem, s2: See) -> Data:
  match m s m2 s2:
    case Mem{%s} See{%s} Mem{%s} See{%s}:
      %s

def Step(+t: M.Timing, +b: F.Beat, +m: Mem, +s: See, +s2: See, +d: Nat, +k: Nat) -> Data:
  Sigma<&2, &2, Mem, +m2 => M.Both(Know(t, b, m2, s2), Goes(d, k, m, s, m2, s2))>

'''%(al('+'+v for v in MEM),al('+'+v for v in SEE),al('+'+v+'2' for v in MEM),al('+'+v+'2' for v in SEE),conj([le(l) for l in ls]))
    t+='''# Nothing that counts for sand happened.
def still(+t: M.Timing, +b: F.Beat, m: Mem, s: See, +know: Know(t, b, m, s)) -> Step(t, b, m, s, s, 0n, 0n):
  match m s:
    case Mem{%s} See{%s}:
      (Mem{%s}, (know, %s))

def still_as(+t: M.Timing, +b: F.Beat, +m: Mem, +s: See, +s2: See, +e: {s == s2 : See}, +know: Know(t, b, m, s)) -> Step(t, b, m, s, s2, 0n, 0n):
  %%e : Step(t, b, m, s, _, 0n, 0n)
  still(t, b, m, s, know)

# What coal and the oven have to say of a visit of a smelter with this much sand: when it works (d is 1) it has two sand.
# When it doesn't, it has less, or the main line of FiveSand allows it.
def Fine(d: Nat, +sand: Nat, -Main: Data) -> Data:
  match d:
    case 0n:
      St.OneOf(T.Le(sand, 1n), Main)
    case 1n+k:
      T.Le(2n, sand)
'''%(al('+'+v for v in MEM),al('+'+v for v in SEE),al(MEM),prove_lines(lines({},{},'0','0'),{}))
    write('FiveSandGlue',t)
FIX=lambda s:s.replace('@tens','G.tens(b, vy, y)').replace('@heap','G.heap(vp)')
def hargs(m={}): return FIX(al(a if a[0]=='@' else nat(a) for a in arg_held(m)))
def main_of(m):
    d={v:v for v in ARG};d.update(m);k=dict(zip(ARG,arg_held()))
    d.update({x:Y(par(d['s'+x]),par(d['f'+x]),par(d['v'+x])) for x in W});d.update(k=k['k'],p=k['p'],z=k['z'])
    return FIX('S.Main(%s)'%al(d[v] if d[v][0]=='@' else nat(d[v]) for v in NUM))
OPEN='  (+held, +kk) = know\n  (+k6, +k8) = kk\n'
def cook():
    t=heads('A C Ck F G H M P S St T','# A visit of a smelter, for the sand half.\n')
    DP='+ready: Bool, +coal: Nat, +made: Nat, +p: U32, +a: Nat, +s_: Nat, +sum: Nat, +f_: Nat, +qq: U32, +d: Nat';DA='ready, coal, made, p, a, s_, sum, f_, qq, d'
    vs=MEM+SEE;hd='+t: M.Timing, +b: F.Beat, '.replace('+t:','+tm:')
    K=KNOW.replace('t, b','tm, b')%(mem(),seen())
    for x in W:
        new={'s'+x:'s_','f'+x:'f_','v'+x:'1 + v'+x}
        S1=STEP.replace('t, b','tm, b')
        goal=lambda s,f,d:S1%(mem(),seen(),seen({'s'+x:s,'f'+x:f,'v'+x:'1 + v'+x}),d,'1n')
        mainT=main_of({'v'+x:'1 + v'+x,'n':'1 + n'})
        didargs='tm, ready, coal, s%s, made, f%s, p, a, s_, sum, f_, qq, d'%(x,x)
        v0='+v0: %s'%le('v%s <= 0'%x)
        dd=lambda m,m2,d,pf:prove_lines(lines(m2,m,d,'1'),pf)
        # stands still
        for kind,ty in (('idle',le('s%s <= 1'%x)),('pause',mainT)):
            t+='def %s_%s(%s%s, +know: %s, %s, +why: %s) -> %s:\n%s  (%s, ((H.%s_%s(%s, held, %s), (k6, k8)), %s))\n\n'%(kind,x,hd,ps(vs),K,v0,ty,goal('s'+x,'f'+x,'0n'),OPEN,mem({'n':'1 + n'}),kind,x,hargs(),'why, v0' if kind=='idle' else 'v0, why',
                dd({'v'+x:'1 + v'+x},{'n':'1 + n'},'0',{}))
        t+='def still_%s(%s%s, +know: %s, %s, why: St.OneOf(%s, %s)) -> %s:\n  match why:\n    case Inl{+w1}:\n      idle_%s(tm, b, %s, know, v0, w1)\n    case Inr{+w1}:\n      pause_%s(tm, b, %s, know, v0, w1)\n\n'%(x,hd,ps(vs),K,v0,le('s%s <= 1'%x),mainT,goal('s'+x,'f'+x,'0n'),x,al(vs),x,al(vs))
        fine='+fine: G.Fine(d, s%s, %s)'%(x,mainT)
        G2=lambda s,f,d:goal('\0S','\0F','\0D')
        def g3(s,f,d): return S1%(mem(),seen(),'G.See{%s}'%al({'s'+x:s,'f'+x:f,'v'+x:'1n+v'+x}.get(v,v) for v in SEE),d,'1n')
        t+='def stays_%s(%s%s, %s, +know: %s, %s, %s, h: Ck.Stays(%s)) -> %s:\n'%(x,hd,ps(vs),DP,K,v0,fine,'ready, coal, s%s, made, f%s, p, a, s_, sum, f_, qq, d'%(x,x),g3('s_','f_','d'))
        t+='  (+e0, h1) = h\n  (+e1, h2) = h1\n  (+e2, h3) = h2\n  (+e3, h4) = h3\n'
        t+='  %%Equal.sym(Nat, d, 0n, e0) : %s\n  %%Equal.sym(Nat, s_, s%s, e2) : %s\n  %%Equal.sym(Nat, f_, f%s, e3) : %s\n'%(g3('s_','f_','_'),x,g3('_','f_','0n'),x,g3('s'+x,'_','0n'))
        t+='  still_%s(tm, b, %s, know, v0, (%%e0 : G.Fine(_, s%s, %s)\n    fine))\n\n'%(x,al(vs),x,mainT)
        # works
        pf={'f%s <= 1 + f_'%x:'g0'}
        t+='def on_%s(%s%s, +f_: Nat, +know: %s, %s, +two: %s, +g0: %s, +g1: %s) -> %s:\n%s  (%s, ((H.steps_%s(%s, f_, held, v0, two, g0, g1), (k6, k8)), %s))\n\n'%(x,hd,ps(vs),K,v0,le('2 <= s'+x),le('f%s <= 1 + f_'%x),le('f_ <= f'+x),g3('s'+x,'f_','1n'),OPEN,mem(),x,hargs(),
            dd({'v'+x:'1 + v'+x,'f'+x:'f_'},{},'1',pf))
        t+='def steps_%s(%s%s, %s, +know: %s, %s, %s, h: Ck.Steps(%s)) -> %s:\n'%(x,hd,ps(vs),DP,K,v0,fine,didargs,g3('s_','f_','d'))
        t+='  (+e0, h1) = h\n  (+e1, h2) = h1\n  (+e2, h3) = h2\n  (+e3, h4) = h3\n'
        t+='  %%Equal.sym(Nat, d, 1n, e0) : %s\n  %%Equal.sym(Nat, s_, s%s, e2) : %s\n'%(g3('s_','f_','_'),x,g3('_','f_','1n'))
        t+='  on_%s(tm, b, %s, f_, know, v0, (%%e0 : G.Fine(_, s%s, %s)\n    fine), down_a(tm, f%s, f_, e3), down_b(tm, f%s, f_, e3))\n\n'%(x,al(vs),x,mainT,x,x)
        h6=['s%s <= 2 + s_'%x,'2 + s_ <= s'+x,'f%s <= 0'%x,'f_ <= 39','39 <= f_'];pf={l:'g%d'%i for i,l in enumerate(h6)}
        t+='def over_%s(%s%s, +s_: Nat, +f_: Nat, +know: %s, %s, %s) -> %s:\n%s  (%s, ((H.ends_%s(%s, f_, s_, held, v0, %s), (k6, k8)), %s))\n\n'%(x,hd,ps(vs),K,v0,al('+g%d: %s'%(i,le(l)) for i,l in enumerate(h6)),g3('s_','f_','1n'),OPEN,mem(),x,hargs(),al(pf.values()),
            dd({'v'+x:'1 + v'+x,'f'+x:'f_','s'+x:'s_'},{},'1',pf))
        t+='def ends_%s(%s%s, %s, +know: %s, %s, h: Ck.Ends(%s)) -> %s:\n'%(x,hd,ps(vs),DP,K,v0,didargs,g3('s_','f_','d'))
        t+='  (+e0, h1) = h\n  (+e1, h2) = h1\n  (+e2, h3) = h2\n  (+e3, h4) = h3\n  (+e5, +e6) = e3\n'
        t+='  %%Equal.sym(Nat, d, 1n, e0) : %s\n'%g3('s_','f_','_')
        eq=lambda a,b,e:'A.le_of_eq(%s, %s, %s), A.le_of_eq(%s, %s, Equal.sym(Nat, %s, %s, %s))'%(a,b,e,b,a,a,b,e)
        t+='  over_%s(tm, b, %s, s_, f_, know, v0, %s, A.le_of_eq(f%s, 0n, e5), %s)\n\n'%(x,al(vs),eq('s'+x,'2n+s_','e2'),x,eq('f_','39n','e6'))
        t+='# %s.\ndef cook_%s(%s%s, %s, +know: %s, %s, %s, h: Ck.Did(%s)) -> %s:\n  match h:\n    case Inl{h1}:\n      stays_%s(tm, b, %s, %s, know, v0, fine, h1)\n    case Inr{h1}:\n      match h1:\n        case Inl{h2}:\n          steps_%s(tm, b, %s, %s, know, v0, fine, h2)\n        case Inr{h2}:\n          ends_%s(tm, b, %s, %s, know, v0, h2)\n\n'%(
            x.upper(),x,hd,ps(vs),DP,K,v0,fine,didargs,g3('s_','f_','d'),x,al(vs),DA,x,al(vs),DA,x,al(vs),DA)
    dn='''def down_a(t: M.Timing, +left: Nat, +l: Nat, h: Ck.Down(t, left, l)) -> T.Le(left, Nat.add(1n, l)):
  match t:
    case M.Nominal{}:
      A.le_of_eq(left, 1n+l, h)
    case M.Float{}:
      match h:
        case Inl{e}:
          A.le_of_eq(left, 1n+l, e)
        case Inr{+w}:
          zero_a(left, l, w)

def down_b(t: M.Timing, +left: Nat, +l: Nat, h: Ck.Down(t, left, l)) -> T.Le(l, left):
  match t:
    case M.Nominal{}:
      one_b(left, l, h)
    case M.Float{}:
      match h:
        case Inl{+e}:
          one_b(left, l, e)
        case Inr{+w}:
          zero_b(left, l, w)

'''
    pre='''def one_b(+left: Nat, +l: Nat, +e: {left == 1n+l : Nat}) -> T.Le(l, left):
  %Equal.sym(Nat, left, 1n+l, e) : T.Le(l, _)
  A.le_succ(l)

def zero_a(+left: Nat, +l: Nat, h: M.Both({left == 0n : Nat}, {l == 0n : Nat})) -> T.Le(left, Nat.add(1n, l)):
  (+a, b) = h
  %Equal.sym(Nat, left, 0n, a) : T.Le(_, Nat.add(1n, l))
  {==}

def zero_b(+left: Nat, +l: Nat, h: M.Both({left == 0n : Nat}, {l == 0n : Nat})) -> T.Le(l, left):
  (a, +b) = h
  %Equal.sym(Nat, l, 0n, b) : T.Le(_, left)
  A.zero_le(left)

'''
    i=t.index('def ');t=t[:i]+'# ---- One step nearer ----\n\n'+pre+dn+'# ---- The smelters ----\n\n'+t[i:]
    write('FiveSandGlueCook',t)
if __name__=='__main__':
    for a in av:globals()[a]()
