#!/usr/bin/env python3
"""The visits of the glue on the state of the print, model/FiveSandGlue*.bend: gluev.py NAME... From explore/other/bend."""
import sys
from gluez import *
from gluez import _i8
IMP.update(K='FiveSandGlueCook',Lo='FiveSandGlueLow',U='FiveSandGlueLift',N='FiveSandGlueFine',Vi='FiveSandGlueVisit',V6='FiveSandGlueArms',O='FiveSixGo')
def fine():
    t=heads('B En5 F Ff G M Ov S T P St','# What the coal half has to show of a visit for the sand half.\n')
    t+='# The main line of FiveSand after a visit in which the smelter w stood still.\ndef MainAt(w: F.Who, +tm: M.Timing, +b: F.Beat, m: G.Mem, s: G.See) -> Data:\n  match w m s:\n'
    for x in W:
        t+='    case F.%s{} G.Mem{%s} G.See{%s}:\n      %s\n'%(x.upper(),al('+'+v for v in MEM),al('+'+v for v in SEE),main_of({'v'+x:'1 + v'+x,'n':'1 + n'}))
    t+='''
# A smelter that stands still in this visit has less than two sand, or the main line holds after it.
def FineAt(+en: Ff.Env, ev: Ff.Ev, +z: F.Z, +m: G.Mem) -> Data:
  match ev:
    case Ff.Cook{+w, +o}:
      G.Fine(Ov.o_d(o), F.p_sand(F.pot(w, z)), MainAt(w, Ff.e_t(en), Ff.e_b(en), m, G.see(Ff.e_l(en), z)))
    case o:
      Unit

# 1 for a smelter.
def oven(ev: Ff.Ev) -> Nat:
  match ev:
    case Ff.Cook{w, o}:
      1n
    case o:
      0n
'''
    write('FiveSandGlueFine',t)
def fresh(i): return '+e0: {L.count(F.z_done(z), %dn) == 0n : Nat}'%i
def arms():
    """6 and 8 on the state"""
    t=heads('A B C E8 En En5 F Ff G L Li M O P S6 Si So St T Tn U','# A visit of the unloaders 6 and 8, for the sand half, in the state of the print.\n').replace('import ./FiveSixGo.bend as O\n','')
    t+='''# ---- The turns ----

# Coal goes after coal: silicon was passed over, and sand.
def coal_c3(-N: Data, -E: Data, h: M.Both(N, E)) -> N:
  (n, e) = h
  n

def coal_c2(-N: Data, -E: Data, h: St.OneOf({M.Coal{} == M.Sand{} : M.Item}, M.Both(N, E))) -> N:
  match h:
    case Inl{e}:
      Empty.absurd(N, U.coal_sand(e))
    case Inr{w}:
      coal_c3(N, E, w)

def coal_c1(-A: Data, -N: Data, -E: Data, h: M.Both(A, St.OneOf({M.Coal{} == M.Sand{} : M.Item}, M.Both(N, E)))) -> N:
  (a, b) = h
  coal_c2(N, E, b)

def coal_c(-A: Data, -N: Data, -E: Data, h: St.OneOf({M.Coal{} == M.Silicon{} : M.Item}, M.Both(A, St.OneOf({M.Coal{} == M.Sand{} : M.Item}, M.Both(N, E))))) -> N:
  match h:
    case Inl{e}:
      Empty.absurd(N, U.coal_silicon(e))
    case Inr{w}:
      coal_c1(A, N, E, w)

# Coal or silicon goes after silicon: sand was passed over.
def coal_s(-N: Data, -R: Data, h: St.OneOf({M.Coal{} == M.Sand{} : M.Item}, M.Both(N, R))) -> N:
  match h:
    case Inl{e}:
      Empty.absurd(N, U.coal_sand(e))
    case Inr{w}:
      coal_c3(N, R, w)

def silicon_s(-N: Data, -R: Data, h: St.OneOf({M.Silicon{} == M.Sand{} : M.Item}, M.Both(N, R))) -> N:
  match h:
    case Inl{e}:
      Empty.absurd(N, U.silicon_sand(e))
    case Inr{w}:
      coal_c3(N, R, w)

'''
    nr=lambda three,c,l:'T.Le(1n+Tn.away(%s, M.%s{}, M.Sand{}), Tn.away(%s, %s, M.Sand{}))'%(three,c,three,l)
    for who,three,c in(('6','True{}','Coal'),('6','True{}','Silicon'),('8','False{}','Coal')):
        Nt=lambda i:'Ff.Not%s(%s, z)'%(who,i);a1='B.after_item(last)';a2='B.after_item(B.after_item(last))'
        t+='def %s%s(last: M.Item, +z: F.Z, h: Ff.Turn(%s, %s, last, M.%s{})) -> St.OneOf(%s, %s):\n  match last:\n    case M.Sand{}:\n      Inl{{==}}\n'%(c.lower(),who,Nt(a1),Nt(a2),c,nr(three,c,'last'),Nt('M.Sand{}'))
        E='{M.%s{} == M.%%s{} : M.Item}'%c
        if c=='Coal':
            t+='    case M.Coal{}:\n      Inr{coal_c(%s, %s, %s, h)}\n'%(Nt('M.Silicon{}'),Nt('M.Sand{}'),E%'Coal')
            t+='    case M.Silicon{}:\n      Inr{coal_s(%s, St.OneOf(%s, M.Both(%s, %s)), h)}\n\n'%(Nt('M.Sand{}'),E%'Coal',Nt('M.Coal{}'),E%'Silicon')
        else:
            t+='    case M.Coal{}:\n      Inl{{==}}\n    case M.Silicon{}:\n      Inr{silicon_s(%s, St.OneOf(%s, M.Both(%s, %s)), h)}\n\n'%(Nt('M.Sand{}'),E%'Coal',Nt('M.Coal{}'),E%'Silicon')
    # ---- 6
    for who in '68':
        w=WHO[who];big='Six' if who=='6' else 'Eight';three=w['three'];ARM=SEEZ[w['arm']]
        NOW='Ff.now(en, %s)'%ARM;FULL='P.full(Ff.e_t(en))';L0='F.m_last(%s)'%ARM
        e0=fresh(w['no']);H0=ZHEAD+', +m: F.Arm';full='M.No(U32.is_lt(%s, %s))'%(NOW,FULL)
        MT=lambda e:'{F.m_time(m) == %s : U32}'%e
        ML=lambda e:'{F.m_last(m) == %s : M.Item}'%e
        rew=lambda X,f,me:'(%%Equal.sym(F.Arm, m, %s, %s) : %s\n    {==})'%(X,me,f.replace('(m)','(_)'))
        ev=lambda u:'Ff.%s{m, %s}'%(big,u);D=lambda u:'Ff.Does%s(en, z, m, %s)'%(who,u)
        RZ=zsub(w['RAW'])
        t+='# ---- Unloader %s ----\n\n'%who
        X='F.Arm{%s, %s, F.m_ps(%s)}'%(NOW,L0,ARM)
        t+='def wait%s(%s, +know: %s, %s, +h: %s) -> %s:\n  (+ok, +me) = h\n  U.wait%s(%s, m, know, e0, ok, %s, %s)\n\n'%(who,H0,ZKNOW,e0,D('Ff.Wait%s{}'%who),zgoal(ev('Ff.Wait%s{}'%who)),who,ZARGS,rew(X,MT(NOW),'me'),rew(X,ML(L0),'me'))
        X='F.Arm{M.lower(%s, %s), %s, F.m_ps(%s)}'%(NOW,FULL,L0,ARM)
        near=lambda c:nr(three,c,L0) if c else 'T.Le(1n+Tn.away(%s, %s, M.Sand{}), Tn.away(%s, %s, M.Sand{}))'%(three,L0,three,L0)
        MEQ='{m == %s : F.Arm}'%X;NO2='M.Both(Ff.Not%s(M.Coal{}, z), Ff.Not%s(M.Sand{}, z))'%(who,who);IG=zgoal(ev('Ff.Idle%s{}'%who))
        t+='def idle%sc(%s, +know: %s, %s, +g: %s, +me: %s, +h: %s) -> %s:\n  (nc, +ns) = h\n  U.other%s(%s, m, False{}, %s, know, e0, g, %s, %s, U.pass%s(%s, %s, know, Inr{ns}))\n\n'%(who,H0,ZKNOW,e0,full,MEQ,NO2,IG,who,ZARGS,L0,
            rew(X,MT('M.lower(%s, %s)'%(NOW,FULL)),'me'),rew(X,ML(L0),'me'),who,near(None),ZARGS)
        t+='def idle%sb(%s, +know: %s, %s, +g: %s, +h: M.Both(%s, %s)) -> %s:\n  (+me, +h2) = h\n  idle%sc(%s, m, know, e0, g, me, h2)\n\n'%(who,H0,ZKNOW,e0,full,MEQ,NO2,IG,who,ZARG)
        t+='def idle%s(%s, +know: %s, %s, +h: %s) -> %s:\n  (+g, +h1) = h\n  idle%sb(%s, m, know, e0, g, h1)\n\n'%(who,H0,ZKNOW,e0,D('Ff.Idle%s{}'%who),IG,who,ZARG)
        def other(mv,c,turn): return 'U.other%s(%s, m, %s{}, M.%s{}, know, e0, g, mt, ml, U.pass%s(%s, %s, know, %s%s(%s, z, %s)))'%(who,ZARGS,mv,c,who,near(c),ZARGS,c.lower(),who,L0,turn)
        TU=lambda c:'Ff.Turn(Ff.Not%s(B.after_item(%s), z), Ff.Not%s(B.after_item(B.after_item(%s)), z), %s, %s)'%(who,L0,who,L0,L0,c)
        gg='+g: %s'%full
        if who=='6':
            t+='def silicon_6(%s, +next: M.Load, +gg: Fm.Trio, +know: %s, %s, %s, +turn: %s, +mt: %s, +ml: %s) -> %s:\n  %s\n\n'%(H0,ZKNOW,e0,gg,TU('M.Silicon{}'),MT('(%s - %s : U32)'%(NOW,FULL)),ML('M.Silicon{}'),zgoal(ev('Ff.Sil6{next, gg}')),other('True','Silicon','turn'))
            t+='def silicon_at6(%s, +next: M.Load, +gg: Fm.Trio, +know: %s, %s, +h: %s) -> %s:\n  (+g, +h1) = h\n  (+t0, +h2) = h1\n  (+mt, +h3) = h2\n  (+ml, +h4) = h3\n  silicon_6(%s, m, next, gg, know, e0, g, M.snd(Unit, %s, t0), mt, ml)\n\n'%(H0,ZKNOW,e0,D('Ff.Sil6{next, gg}'),zgoal(ev('Ff.Sil6{next, gg}')),ZARG,TU('M.Silicon{}'))
        ways=[('S6.Keep{}','False'),('S6.AR{}','True'),('S6.AH{}','True'),('S6.RH{}','True'),('S6.HR{}','True')] if who=='6' else [('E8.Stay{}','False')]+[('E8.Go{E8.%s{}, E8.%s{}}'%(a,b),'True') for a in 'RHE' for b in 'RHE']
        ck='S6.clock' if who=='6' else 'E8.clock';WT='S6.Way6' if who=='6' else 'E8.Way8';split='' 
        CL=MT('%s(x, %s, %s)'%(ck,NOW,FULL))
        pat=lambda x:x.replace('E8.Stay','E8.Stay')
        t+='def coal_%s(x: %s, %s, +know: %s, %s, %s, +turn: %s, +mt: %s, +ml: %s) -> %s:\n  match x:\n'%(who,WT,H0,ZKNOW,e0,gg,TU('M.Coal{}'),CL,ML('M.Coal{}'),zgoal(ev('Ff.Ore%s{En.Coal{}, x}'%who)))
        for x,mv in ways: t+='    case %s:\n      %s\n'%(x,other(mv,'Coal','turn'))
        t+='\n'
        sa=lambda x:SEEZ['s'+x]
        sub1=lambda f,p:'Nat.sub(%s, 1n), know, e0, g, mt, ml, U.sub_a(%s, %s), U.sub_b(%s, %s)'%(sa(f),sa(f),p,sa(f),p)
        sgoal=lambda x:zgoal(ev('Ff.Ore%s{En.Sand{}, %s}'%(who,x)))
        smt=lambda x:MT('%s(%s, %s, %s)'%(ck,x,NOW,FULL))
        shd=lambda x,G_:'%s, +know: %s, %s, %s, +mt: %s, +ml: %s, +h: %s) -> %s:\n'%(H0,ZKNOW,e0,gg,smt(x),ML('M.Sand{}'),G_,sgoal(x))
        nearS='T.Le(1n+Tn.away(%s, M.Sand{}, M.Sand{}), Tn.away(%s, %s, M.Sand{}))'%(three,three,L0)
        kept=lambda why:'U.other%s(%s, m, False{}, M.Sand{}, know, e0, g, mt, ml, Inr{%s})'%(who,ZARGS,why)
        if who=='6':
            hv=lambda q:'S6.have(En.Sand{}, F.%s{}, z)'%q
            why=lambda x:'S6.Why(En.Sand{}, %s, z, ua, ur, uh)'%x
            uu='+ua: Nat, +ur: Nat, +uh: Nat, '
            eq=lambda a,b,e:'A.le_of_eq(%s, %s, %s)'%(sa(a),sa(b),e)
            t+='def keep_6(%s%s  (+w0, +r0) = h\n  (+w1, +r1) = r0\n  %s\n\n'%(uu,shd('S6.Keep{}',why('S6.Keep{}')),kept('Inr{(w0, (%s, %s))}'%(eq('h','r','Equal.sym(Nat, %s, %s, w1)'%(sa('r'),sa('h'))),eq('r','h','w1'))))
            for way,f in(('AR','r'),('AH','h')):
                t+='def go_%s(%s%s  (+w0, +r0) = h\n  (+w1, +w2) = r0\n  U.sand6_%sa(%s, m, %s, w0, w2)\n\n'%(way.lower(),uu,shd('S6.%s{}'%way,why('S6.%s{}'%way)),f,ZARGS,sub1(f,'w1'))
            for way,g,f in(('RH','r','h'),('HR','h','r')):
                Lt='S6.Late_%s(En.Sand{}, z, ua, u%s)'%(g.upper(),g)
                t+='def late_%s(+z: F.Z, +ua: Nat, +u%s: Nat, +h: %s) -> St.OneOf(T.Le(10n, %s), T.Le(%s, 0n)):\n  match h:\n    case Inl{+w}:\n      Inl{w}\n    case Inr{w}:\n      Inr{late_%s2(z, ua, u%s, w)}\n\n'%(g,g,Lt,sa('a'),sa(g),g,g)
                i=t.rindex('def late_%s('%g)
                t=t[:i]+'def late_%s2(+z: F.Z, +ua: Nat, +u%s: Nat, h: M.Both({%s == 0n : Nat}, T.Le(ua, u%s))) -> T.Le(%s, 0n):\n  (+e, +w) = h\n  A.le_of_eq(%s, 0n, e)\n\n'%(g,g,sa(g),g,sa(g),sa(g))+t[i:]
                t+='def go_%s(%s%s  (+w0, +r0) = h\n  (+w1, +w2) = r0\n  U.sand6_%s%s(%s, m, %s, w0, w1, late_%s(z, ua, u%s, w2))\n\n'%(way.lower(),uu,shd('S6.%s{}'%way,why('S6.%s{}'%way)),f,g,ZARGS,sub1(f,'U.one_of_more(%s, %s, w1)'%(sa(g),sa(f))),g,g)
            t+='def sand_6(x: S6.Way6, %s%s  match x:\n'%(uu,shd('x',why('x')))
            for x,f in(('Keep','keep_6'),('AR','go_ar'),('AH','go_ah'),('RH','go_rh'),('HR','go_hr')):
                t+='    case S6.%s{}:\n      %s(ua, ur, uh, %s, m, know, e0, g, mt, ml, h)\n'%(x,f,ZARG)
            t+='\n'
            X='F.Arm{S6.clock(x, %s, %s), En.item(o), S.trio(q, qa, qr, qh)}'%(NOW,FULL)
            WHYO='S6.Why(o, x, z, ua, ur, uh)'
            t+='def ore_6(o: En.Ore, x: S6.Way6, %s, +ua: Nat, +ur: Nat, +uh: Nat, +know: %s, %s, %s, +turn: %s, +mt: %s, +ml: %s, +h: %s) -> %s:\n  match o:\n    case En.Coal{}:\n      coal_6(x, %s, m, know, e0, g, turn, mt, ml)\n    case En.Sand{}:\n      sand_6(x, ua, ur, uh, %s, m, know, e0, g, mt, ml, h)\n\n'%(H0,ZKNOW,e0,gg,TU('En.item(o)'),CL,ML('En.item(o)'),WHYO,zgoal(ev('Ff.Ore6{o, x}')),ZARG,ZARG)
            t+='def ore_at6(+o: En.Ore, +x: S6.Way6, %s, +know: %s, %s, +h: %s) -> %s:\n  (+g, h1) = h\n  (+t0, h2) = h1\n'%(H0,ZKNOW,e0,D('Ff.Ore6{o, x}'),zgoal(ev('Ff.Ore6{o, x}')))
            prev='h2'
            for i,v in enumerate('g_ ua ur uh q qa qr qh'.split()): t+='  (+%s, s%d) = %s\n'%(v if v!='q' else 'q',i,prev);prev='s%d'%i
            t+='  (+ps, r0) = %s\n  (+me, r1) = r0\n  (+why, +me2) = r1\n'%prev
            t+='  ore_6(o, x, %s, m, ua, ur, uh, know, e0, g, M.snd(Ff.Can6(En.item(o), z), %s, t0), %s, %s, why)\n\n'%(ZARG,TU('En.item(o)'),rew(X.replace('S.trio','Sx.trio'),CL,'me'),rew(X.replace('S.trio','Sx.trio'),ML('En.item(o)'),'me'))
        else:
            hv=lambda q:sa(q.lower())
            WY=lambda x:'E8.Why(En.Sand{}, %s, z)'%x
            eq=lambda a,b,e:'A.le_of_eq(%s, %s, %s)'%(sa(a),sa(b),e);sy=lambda a,b,e:'Equal.sym(Nat, %s, %s, %s)'%(sa(a),sa(b),e)
            t+='def stay_8(%s  (+w0, +r0) = h\n  (+w1, +r1) = r0\n  %s\n\n'%(shd('E8.Stay{}',WY('E8.Stay{}')),kept('(%s, (%s, (%s, %s)))'%(eq('h','r',sy('r','h','w0')),eq('r','h','w0'),eq('r','e','w1'),eq('e','r',sy('r','e','w1')))))
            for p in 'RHE':
                for q in 'RHE':
                    x='E8.Go{E8.%s{}, E8.%s{}}'%(p,q);g,f=p.lower(),q.lower()
                    t+='def pass_%s%s(%s  (+w0, +r0) = h\n'%(f,g,shd(x,WY(x)))
                    if p==q: t+='  Empty.absurd(%s, U.never(%s, w0))\n\n'%(sgoal(x),sa(g))
                    else:
                        o=[c for c in 'rhe' if c not in(f,g)][0];ix='rhe'
                        t+='  (+w1, +r1) = r0\n  (+lo, +hi) = r1\n  pass_%s%s_in(%s, m, know, e0, g, mt, ml, w0, w1, lo, hi)\n\n'%(f,g,ZARG)
                        i=t.rindex('def pass_%s%s('%(f,g))
                        LO='E8.Lowest(En.Sand{}, E8.%s{}, z)'%p;HI='E8.Highest(En.Sand{}, E8.%s{}, z)'%q
                        u=shd(x,'@').replace(', +h: @','')
                        u=u.replace(') -> G.Step',', +w0: %s, +w1: %s, +lo: %s, +hi: %s) -> G.Step'%('T.Le(Nat.add(1n, %s), %s)'%(sa(g),sa(f)),'T.Le(Nat.add(1n, %s), 10n)'%sa(g),LO,HI),1)
                        b='  (+l0, +lr) = lo\n  (+l1, +l2) = lr\n  (+k0, +kr) = hi\n  (+k1, +k2) = kr\n'
                        b+='  U.sand8_%s%s(%s, m, %s, w1, w0, k%d, l%d)\n\n'%(f,g,ZARGS,sub1(f,'U.one_of_more(%s, %s, w0)'%(sa(g),sa(f))),ix.index(o),ix.index(o))
                        t=t[:i]+'def pass_%s%s_in(%s%s'%(f,g,u,b)+t[i:]
            t+='def sand_8(x: E8.Way8, %s  match x:\n    case E8.Stay{}:\n      stay_8(%s, m, know, e0, g, mt, ml, h)\n'%(shd('x',WY('x')),ZARG)
            for p in 'RHE':
                for q in 'RHE': t+='    case E8.Go{E8.%s{}, E8.%s{}}:\n      pass_%s%s(%s, m, know, e0, g, mt, ml, h)\n'%(p,q,q.lower(),p.lower(),ZARG)
            t+='\ndef ore_8(o: En.Ore, x: E8.Way8, %s, +know: %s, %s, %s, +turn: %s, +mt: %s, +ml: %s, +h: E8.Why(o, x, z)) -> %s:\n  match o:\n    case En.Coal{}:\n      coal_8(x, %s, m, know, e0, g, turn, mt, ml)\n    case En.Sand{}:\n      sand_8(x, %s, m, know, e0, g, mt, ml, h)\n\n'%(H0,ZKNOW,e0,gg,TU('En.item(o)'),CL,ML('En.item(o)'),zgoal(ev('Ff.Ore8{o, x}')),ZARG,ZARG)
            t+='def ore_at8(+o: En.Ore, +x: E8.Way8, %s, +know: %s, %s, +h: %s) -> %s:\n  (+g, h1) = h\n  (+turn, h2) = h1\n  (+why, h3) = h2\n  (+mt, +ml) = h3\n  ore_8(o, x, %s, m, know, e0, g, turn, mt, ml, why)\n\n'%(H0,ZKNOW,e0,D('Ff.Ore8{o, x}'),zgoal(ev('Ff.Ore8{o, x}')),ZARG)
        t+='# Unloader %s is visited.\ndef visit%s(u: Ff.Lift%s, %s, +know: %s, %s, +h: %s) -> %s:\n  match u:\n    case Ff.Wait%s{}:\n      wait%s(%s, m, know, e0, h)\n    case Ff.Idle%s{}:\n      idle%s(%s, m, know, e0, h)\n    case Ff.Ore%s{+a, +x}:\n      ore_at%s(a, x, %s, m, know, e0, h)\n'%(who,who,who,H0,ZKNOW,e0,D('u'),zgoal(ev('u')),who,who,ZARG,who,who,ZARG,who,who,ZARG)
        if who=='6': t+='    case Ff.Sil6{+next, +gg}:\n      silicon_at6(%s, m, next, gg, know, e0, h)\n'%ZARG
        t+='\n'
    t=t.replace('import ./FiveSixOre.bend as So\n','import ./FiveSixOre.bend as So\nimport ./FiveSix.bend as Sx\nimport ./FiveMoves.bend as Fm\n')
    write('FiveSandGlueArms',t)

IMP.update(Sm='FiveSeam')
def visit():
    t=heads('A B Ck Co En En5 F Ff Fg Fm G K L Li Lk Lo M N Ov P Qu Sh Sm St T V6','# Every visit of a tick is one of the events of the sand half, for each order and both timings.\n').replace('import ./FiveLift.bend as Li\n','')
    bl='+l: B.Luck, ';Z2=lambda m,D: {k:v.replace('F.z_done(z)',D).replace('Ff.e_l(en)','l').replace('(z)','(%s)'%m) if k not in() else v for k,v in SEEZ.items()}
    def sw(zz,D): # the view of zz with the list D of the visited ones
        return 'seen(l, %s, %s)'%(D,zz)
    t+='# ---- Nothing that counts for sand ----\n\n# The view of z where done is the list of those visited.\ndef seen(+l: B.Luck, +done: +List<Nat>, +z: F.Z) -> G.See:\n  G.See{%s}\n\n'%al(v.replace('F.z_done(z)','done').replace('Ff.e_l(en)','l') for v in SEEZ.values())
    t=t.replace('  G.See{%s}\n\n'%al(v.replace('F.z_done(z)','done').replace('Ff.e_l(en)','l') for v in SEEZ.values()),'  G.See{%s}\n\n'%al(SEEZ[v].replace('F.z_done(z)','done').replace('Ff.e_l(en)','l') for v in SEE))
    t+="""def one_same_by(first: Bool, +l: B.Luck, +done: +List<Nat>, +z: F.Z) -> {seen(l, done, Fg.either(first, Fg.fed(En.Coal{}, F.L{}, z), Fg.fed(En.Coal{}, F.H{}, z))) == seen(l, done, z) : G.See}:
  match first:
    case True{}:
      {==}
    case False{}:
      {==}

def one_same(+l: B.Luck, +done: +List<Nat>, +z: F.Z) -> {seen(l, done, Co.one_coal(z)) == seen(l, done, z) : G.See}:
  one_same_by(Fg.room(En.Coal{}, F.L{}, z), l, done, z)

def pour_same(n: Nat, +l: B.Luck, +done: +List<Nat>, +z: F.Z) -> {seen(l, done, Co.pour(n, z)) == seen(l, done, z) : G.See}:
  match n:
    case 0n:
      {==}
    case 1n++m:
      %Equal.sym(G.See, seen(l, done, Co.one_coal(Co.pour(m, z))), seen(l, done, Co.pour(m, z)), one_same(l, done, Co.pour(m, z))) : {_ == seen(l, done, z) : G.See}
      pour_same(m, l, done, z)

"""
    ids=dict(k=13,c=6,j=15,i=16,n17=17,n18=18,o19=19,o20=20,o21=21)
    for i in sorted(ids.values()):
        t+='def list_%d(off: Bool, +l: B.Luck, +done: +List<Nat>, +z: F.Z) -> {seen(l, done, z) == seen(l, Sh.done_of(off, %dn, done), z) : G.See}:\n  match off:\n    case True{}:\n      {==}\n    case False{}:\n      {==}\n\n'%(i,i)
    H=ZHEAD+', +know: %s'%ZKNOW
    g=lambda ev,d='0n',k='0n':zgoal(ev,d,k)
    SEEN='G.see(Ff.e_l(en), z)'
    quiet=lambda ev,e:'G.still_as(Ff.e_t(en), Ff.e_b(en), %s, %s, G.see(Ff.e_l(en), Ff.after(en, %s, z)), %s, know)'%(mem(),SEEN,ev,e)
    LL='Ff.e_l(en), F.z_done(z), z'
    t+='def belt(%s, +s: F.Strip, +g: Nat) -> %s:\n'%(H,g('Ff.Coal{s, g}'))
    D='Sh.done_of(Co.off(s), 13n, F.z_done(z))'
    t+='  +e1 = {pour_same(g, Ff.e_l(en), %s, z) : {seen(Ff.e_l(en), %s, Co.pour(g, z)) == seen(Ff.e_l(en), %s, z) : G.See}}\n'%(D,D,D)
    t+='  %s\n\n'%quiet('Ff.Coal{s, g}','(%%Equal.sym(G.See, seen(Ff.e_l(en), %s, Co.pour(g, z)), seen(Ff.e_l(en), %s, z), e1) : {seen(%s) == _ : G.See}\n    list_13(Co.off(s), %s))'%(D,D,LL,LL))
    t+='def roll(w9: Sh.Ship, %s, +s: F.Strip, +sd: Nat) -> %s:\n  match w9:\n'%(H,g('Ff.Roll{w9, s, sd}'))
    for w,i in(('Cee',6),('Jay',15),('Eye',16)): t+='    case Sh.%s{}:\n      %s\n'%(w,quiet('Ff.Roll{Sh.%s{}, s, sd}'%w,'list_%d(Sh.off(s), %s)'%(i,LL)))
    t+='\ndef bare(w9: Qu.Bare, %s) -> %s:\n  match w9:\n'%(H,g('Ff.Bare{w9}'))
    for i in(17,18): t+='    case Qu.B%d{}:\n      %s\n'%(i,quiet('Ff.Bare{Qu.B%d{}}'%i,'list_%d(Qu.rests(Qu.B%d{}, z), %s)'%(i,i,LL)))
    t+='\ndef outlet(w9: Qu.Outlet, %s) -> %s:\n  match w9:\n'%(H,g('Ff.Outlet{w9}'))
    for i in(19,20,21): t+='    case Qu.O%d{}:\n      %s\n'%(i,quiet('Ff.Outlet{Qu.O%d{}}'%i,'list_%d(False{}, %s)'%(i,LL)))
    t+="""
# The same view in other words.
def as_seen(+tm: M.Timing, +b: F.Beat, +m: G.Mem, +s: G.See, +s2: G.See, +s3: G.See, +d: Nat, +k: Nat, +e: {s3 == s2 : G.See}, st: G.Step(tm, b, m, s, s2, d, k)) -> G.Step(tm, b, m, s, s3, d, k):
  %Equal.sym(G.See, s3, s2, e) : G.Step(tm, b, m, s, _, d, k)
  st

# ---- The conveyor O ----

"""
    zs=lambda raw:'G.See{%s}'%al(raw.get(v,SEEZ[v]) for v in SEE)
    ok='Lo.sends(Ff.e_b(en), %s, %s)'%(SEEZ['y'],SEEZ['q'])
    lk=lambda ok:zs({'q':'Lo.plus_if(%s, %s)'%(ok,SEEZ['q']),'y':'Lk.less(%s, %s)'%(ok,SEEZ['y']),'vy':'1n+'+SEEZ['vy']})
    LA=lambda ok:'F.set_done(Con{14n, F.z_done(z)}, F.set_link(F.Tank{Lk.less(%s, F.k_n(F.z_y(z))), Lk.take_of(Lk.is_go(Ff.e_b(en)), F.k_n(F.z_y(z)), F.k_take(F.z_y(z))), F.k_turn(F.z_y(z)), True{}}, Lk.filled(%s, z)))'%(ok,ok)
    t+='def link_same(ok: Bool, +en: Ff.Env, +z: F.Z) -> {G.see(Ff.e_l(en), %s) == %s : G.See}:\n  match ok:\n    case True{}:\n      {==}\n    case False{}:\n      {==}\n\n'%(LA('ok'),lk('ok'))
    AS=lambda ev,s2,eq,st,d='0n',k='0n':'as_seen(Ff.e_t(en), Ff.e_b(en), %s, %s, %s, G.see(Ff.e_l(en), Ff.after(en, %s, z)), %s, %s, %s,\n    %s)'%(mem(),SEEN,s2,ev,d,k,eq,st)
    t+='def link(%s, %s) -> %s:\n  %s\n\n'%(H,fresh(14),g('Ff.Link{}'),AS('Ff.Link{}',lk(ok),'link_same(Lk.sends(Ff.e_b(en), z), en, z)','Lo.link(%s, know, e0)'%ZARGS))
    rh='Nat.is_lt(%s, 10n)'%SEEZ['sh'];six='En5.six(Ff.e_l(en))';turn='F.k_turn(F.z_p(z))'
    ne=lambda x:'En5.east_next(%s, En5.turn_after(%s, %s, %s))'%(six,six,x,turn)
    eb=lambda x,r:zs({'q':'En5.less(%s, %s)'%(x,SEEZ['q']),'se':'Lo.plus_if(Lo.eat_e(%s), %s)'%(x,SEEZ['se']),'sh':'Lo.plus_if(Lo.eat_h(%s, %s), %s)'%(x,r,SEEZ['sh']),'sl':'Lo.plus_if(Lo.eat_l(%s, %s), %s)'%(x,r,SEEZ['sl']),'vp':'1n+'+SEEZ['vp'],'t':'M.ones(%s)'%ne(x)})
    ea=lambda x,eats:'F.set_done(Con{12n, F.z_done(z)}, F.set_end(F.Tank{En5.less(%s, F.k_n(F.z_p(z))), F.k_take(F.z_p(z)), En5.turn_after(%s, %s, %s), True{}}, %s))'%(x,six,x,turn,eats)
    t+='# ---- The phase end P ----\n\ndef gate_same(r: Bool, +en: Ff.Env, +z: F.Z) -> {G.see(Ff.e_l(en), %s) == %s : G.See}:\n  match r:\n    case True{}:\n      {==}\n    case False{}:\n      {==}\n\n'%(ea('En5.Gate{}','Fg.either(r, Fg.fed(En.Sand{}, F.H{}, z), Fg.fed(En.Sand{}, F.L{}, z))'),eb('En5.Gate{}','r'))
    t+='def end_same(x: En5.Went, +en: Ff.Env, +z: F.Z) -> {G.see(Ff.e_l(en), %s) == %s : G.See}:\n  match x:\n    case En5.Kept{}:\n      {==}\n    case En5.East{}:\n      {==}\n    case En5.Gate{}:\n      gate_same(%s, en, z)\n\n'%(ea('x','En5.eats(x, z)'),eb('x',rh),rh)
    x='En5.goes(Ff.e_l(en), z)';first='En5.east_next(%s, %s)'%(six,turn)
    t+='def end(%s, %s) -> %s:\n  %s\n\n'%(H,fresh(12),g('Ff.End{}'),AS('Ff.End{}',eb(x,rh),'end_same(%s, en, z)'%x,'Lo.end(Ff.e_t(en), Ff.e_b(en), %s, %s, %s, know, e0, En5.turns_round(%s, %s, %s))'%(first,ne(x),al(MEM+[SEEZ[v] for v in SEE if v!='t']),six,x,turn)))
    t+='# ---- The smelters ----\n\n'
    OUT='+a0: Nat, +s0: Nat, +m0: Nat, +q0: U32, +turn: Nat, +left: Nat, +did: Nat, +n0: Nat, +strip: F.Strip, +woke: Bool, +g0: Fm.Trio'
    OV='Ov.Out{a0, s0, m0, q0, turn, left, did, n0, strip, woke, g0}'
    for x in W:
        w='F.%s{}'%x.upper();i=dict(a=0,r=3,h=5,l=7,e=9)[x];p='F.z_%s(z)'%x;ev='Ff.Cook{%s, %s}'%(w,OV)
        t+='def cook_%s(%s, %s, %s, +fine: N.FineAt(en, %s, z, %s), +h: Ff.Does(en, %s, z)) -> %s:\n  (+h0, +h9) = h\n  K.cook_%s(%s, F.had_of(Ff.e_b(en)), F.p_coal(%s), F.p_made(%s), F.p_prog(%s), a0, s0, Nat.add(m0, n0), left, q0, did, know, A.le_of_eq(%s, 0n, e0), fine, h0)\n\n'%(x,H,OUT,fresh(i),ev,mem(),ev,g(ev,'did','1n'),x,ZARGS,p,p,p,SEEZ['v'+x])
    t+='def cook(w9: F.Who, o: Ov.Out, %s, +e0: {L.count(F.z_done(z), Fm.src_at(Ov.src(w9))) == 0n : Nat}, +fine: N.FineAt(en, Ff.Cook{w9, o}, z, %s), +h: Ff.Does(en, Ff.Cook{w9, o}, z)) -> %s:\n  match w9 o:\n'%(H,mem(),g('Ff.Cook{w9, o}','Ov.o_d(o)','1n'))
    pat=re.sub(r'(\w+)(?=[,}])',r'+\1',OV)
    for x in W: t+='    case F.%s{} %s:\n      cook_%s(%s, know, %s, e0, fine, h)\n'%(x.upper(),pat,x,ZARG,OV[7:-1])
    t+='\n# ---- All ----\n\nlaw visit:\n  for ev: Ff.Ev\n'+''.join('  for %s\n'%v for v in (H).split(', +'))[:0]
    t=t[:t.rindex('law visit:')]
    t+='# ev is what happens at a visit, m the numbers before it. The new ones are about the state after it.\ndef visit(ev: Ff.Ev, %s, +e0: {L.count(F.z_done(z), Ff.at(ev)) == 0n : Nat}, +fine: N.FineAt(en, ev, z, %s), +h: Ff.Does(en, ev, z)) -> %s:\n  match ev:\n'%(H,mem(),g('ev','Sm.works(ev)','N.oven(ev)'))
    kz=ZARG+', know'
    for pt,b in(('Ff.Cook{+a, +o}','cook(a, o, %s, e0, fine, h)'),('Ff.Coal{+s, +g}','belt(%s, s, g)'),('Ff.Roll{+a, +s, +sd}','roll(a, %s, s, sd)'),('Ff.End{}','end(%s, e0)'),('Ff.Link{}','link(%s, e0)'),('Ff.Six{+m, +a}','V6.visit6(a, %s, m, know, e0, h)'),('Ff.Eight{+m, +a}','V6.visit8(a, %s, m, know, e0, h)'),('Ff.Bare{+a}','bare(a, %s)'),('Ff.Outlet{+a}','outlet(a, %s)')):
        t+='    case %s:\n      %s\n'%(pt,b%(ZARG if 'V6' in b else kz))
    write('FiveSandGlueVisit',t)

if __name__=='__main__':
    for a in sys.argv[1:]:globals()[a]()
