#!/usr/bin/env python3
"""Writes model/KilnFourOven.bend: a kiln's update in the 6x4 with four kilns. The laws of ../three/kiln.py for kilns that
share an outlet belt, with that belt's place in the update order left open (to), as there are two such pairs here."""
import os, re, sys
HERE=os.path.dirname(os.path.abspath(__file__)); T3=os.path.join(HERE,'..','three'); sys.path.insert(0,os.path.join(HERE,'..','two'))
from parts import write
t=open(os.path.join(T3,'kiln.py')).read(); t=t[:t.index("if __name__")]
for a,b in (("TO='4n' if two else '3n'","TO='to' if two else '3n'"),("Woken({3 if not two else 4}n,","Woken({'3n' if not two else 'to'},")):
    assert t.count(a)==1; t=t.replace(a,b)
g={'__file__':os.path.join(T3,'kiln.py'),'__name__':'kiln3'}; exec(compile(t,'kiln3','exec'),g)
o='\n\n'.join(x.strip('\n') for x in g['o'])+'\n'
i=o.rindex("# After a kiln's update:"); s=o[i:]
# what the other file has already
gone=[p for p in re.split(r'\n(?=(?:# |def ))',s) if re.match(r'def (shut_b\.if|few_of|eq_60)\b',p)]
for p in gone: s=s.replace(p,'')
s=re.sub(r'(?<!Work\()(?<![\w.])t, warm\b','to, t, warm',s); s=re.sub(r'(?<!Work\()(?<![\w.])t, B\.warm_of\(tk\)','to, t, B.warm_of(tk)',s)
s=s.replace('work_push(to, t','work_push(t')
s=s.replace('+t: M.Timing, +warm: Bool','+to: Nat, +t: M.Timing, +warm: Bool').replace('def kiln_b(','def kiln_b(+to: Nat, ')
if __name__=='__main__':
    write('KilnFourOven','''# A kiln's update in the 6x4 with four kilns: what it uses and makes, and that the metaglass is
# out before the next craft ends. Each titanium outlet belt has two kilns, one at its side and
# one behind it; to is the belt's number. The rest is in model/KilnTrioOven.bend.
# Written by explore/metaglass/four/kiln.py.''',[('Od','KilnFourOrder'),('Ov3','KilnTrioOven'),('Bt','KilnTrioBelt'),('Ov1','KilnPairOven'),('Tr','KilnTrio'),('Two','TwoRuns')],s,[('K','KilnClock')])
