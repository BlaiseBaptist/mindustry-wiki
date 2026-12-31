#!/usr/bin/env python3
"""Writes model/ChainNone.bend: an item that nothing in a print makes and no inlet brings is never there.
The walk through all blocks is that of ChainCrew.bend (FloorKind.bend)."""
import os,re
ROOT=os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..'))
CELLS={'Belt':'G.Belt{+load, +low, +nap}','Craft':'G.Craft{+mk, +hd, +pg, +tn}','Held':'G.Held{+it, +fr, +gt, +ag, +ts}','Lanes':'G.Lanes{+sn, +e1, +n1, +w1, +s1}',
 'Stock':'G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}','Flips':'G.Flips{+e1, +n1, +w1, +s1}','Lift':'G.Lift{+tm, +ls, +pp}','Tray':'G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}','Still':'G.Still{}'}
PARTS={'Track':'G.Track{+sp, +ar, +ro, +fr, +al}','Oven':'G.Oven{+pw, +lt, +gn, +fu, +nr}','Hub':'G.Hub{+nr}','Cross':'G.Cross{+nr}','Span':'G.Span{+ph, +pw, +tt, +op, +nr}',
 'Gate':'G.Gate{+kd, +it, +nr}','Lifter':'G.Lifter{+it, +ks, +gr, +un, +fu}','Stack':'G.Stack{+dk, +fr, +nr}','Sink':'G.Sink{+gl}','Fixed':'G.Fixed{}'}
def expand(text):
    out=[]
    for l in text.split('\n'):
        m=re.match(r'^( *)@(cells|parts|bare|moves)([\w ]*):(.*)$',l)
        if not m: out.append(l); continue
        ind,kind,ex,body=m.groups(); ex=ex.split(); body=body.strip()
        T=PARTS if kind=='parts' else CELLS
        if kind in('cells','parts') and 'None' not in ex: out+=[f'{ind}case None{{}}:',f'{ind}  '+body.replace('THIS','None{}')]
        for n,p in T.items():
            if n in ex: continue
            this=p.replace('+','')
            if kind in('cells','parts'): p='Some{'+p+'}'; this='Some{'+this+'}'
            if kind=='moves': p='G.Moved{'+p+' w}'
            out+=[f'{ind}case {p}:',f'{ind}  '+body.replace('THIS',this)]
    s='\n'.join(out)
    for a,b in (('PT','+parts: +List<G.Part>, +t: B.Tick'),('WW','+w: G.Work'),('KK','+k: Nat'),('YY','+y: Fit(w, k)'),('PS','+ps: Yes(sinks(parts, k))'),('NE','+ne: Yes(off(item, k))'),('NEAR','+near: +List<B.Way>')):
        s=re.sub(r'\b'+a+r'\b',lambda _:b,s)
    return s
HEAD='''import Base
import ./Arith.bend as A
import ./AnySupply.bend as S
import ./Blocks.bend as B
import ./FloorRoom.bend as R
import ./FloorTick.bend as K
import ./FloorTouch.bend as T
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# NOTHING COMES FROM NOTHING. k: an item. If no machine of a print makes k, no inlet
# brings it, and none is inside, then none is inside after a tick, and none has left
# (step_none), whatever comes in, under any timing (GenBlocks). So a print that
# delivers something has a machine that makes it (never).
# Written by explore/chains2/none.py; the walk is that of FloorKind.bend.
'''
if __name__=='__main__':
    here=os.path.dirname(os.path.abspath(__file__))
    open(os.path.join(ROOT,'model/ChainNone.bend'),'w').write(HEAD+expand(open(os.path.join(here,'none.txt')).read()))
