#!/usr/bin/env python3
"""Writes model/KilnPair.bend: the short machine of the 2x6 with two kilns, from that of model/TwoRuns.bend
(the 2x6 with two smelters, same layout). What TwoRuns.bend has word for word is taken from there."""
import os, re, sys
HERE=os.path.dirname(os.path.abspath(__file__)); 
ROOT=os.environ.get('ROOT') or os.path.abspath(os.path.join(HERE,'..','..','..'))
sys.path.insert(0,os.path.join(ROOT,'explore/metaglass/gen'))
from share import share
M=lambda f: os.path.join(ROOT,'model',f+'.bend')
src=open(M('TwoRuns')).read()
i=src.index('def two_fed('); j=src.index('# ---- The dial of P8')
t=src[i:j]
gen=set(re.findall(r'^(?:def|type) ([\w.]+)',open(M('GenBlocks')).read(),re.M))|set(re.findall(r'^  (\w+)\{',open(M('GenBlocks')).read(),re.M))
old=set(re.findall(r'^(?:def|type) ([\w.]+)',open(M('Blocks')).read(),re.M))|set(re.findall(r'^  (\w+)\{',open(M('Blocks')).read(),re.M))
kin=set(re.findall(r'^(?:def|type) ([\w.]+)',open(M('Blocks')).read(),re.M))
def b(m): return ('G.' if m.group(1) in gen else 'B.')+m.group(1)
t=re.sub(r'\bB\.([A-Za-z_]\w*(?:\.\w+)*)',b,t)
def sub(a,b,n=None):
    global t
    c=t.count(a)
    if c==0 or (n and c!=n): print('??',c,a[:100])
    t=t.replace(a,b)
for a,b_ in [('M.Coal{}','0n'),('M.Sand{}','2n'),('M.Silicon{}','1n'),('M.Item','Nat'),('M.Load','G.Load'),('M.Empty{}','G.Empty{}'),('M.One{','G.One{'),('M.Two{','G.Two{'),('M.Three{','G.Three{')]: sub(a,b_)
sub('B.Smelter{}','G.Factory{Rs.kiln()}')
for k in ('G.Track','G.Gate'): pass
sub('13421773','17895698'); 
t=re.sub(r'(def full_of.*?)      40\n',r'\1      30\n',t,flags=re.S)
sub('B.Smelt{a1, s1, m1, p1, t1}','G.Craft{Rs.kiln(), [a1, m1, s1], p1, t1}')
sub('B.Smelt{a2, s2, m2, p2, t2}','G.Craft{Rs.kiln(), [a2, m2, s2], p2, t2}')
sub('B.Smelt{a, s, m, pr, tn}','G.Craft{Rs.kiln(), [a, m, s], pr, tn}')
sub('G.Oven{True{}, g, fu','G.Oven{True{}, True{}, g, fu')
sub('G.Sink{}','G.Sink{1n}')
exec(open(os.path.join(HERE,'pair_fix.py')).read())
HEAD='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./KilnClock.bend as K
import ./KilnRuns.bend as Q
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Timing.bend as T
import ./TwoRuns.bend as Two

# The 2x6 print with two kilns (tests/fixtures/banks/metaglass/k2-2x6.json) as a
# short machine: a tick of GenBlocks on it is a tick of the short one (step_eq),
# for every luck, timing, supply and update order. Written by
# explore/metaglass/two/pair.py from TwoRuns.bend, the same layout with two
# smelters; most of the short machine is taken from there. New is the kiln: a
# craft takes one lead and one sand, and 30 ticks.
#
#     K K      K2, the second kiln
#     K K
#     I N      I  inverted sorter set to sand: sand comes in here from the west
#     O C      O  sorter set to sand: lead comes in here; C  the outlet belt
#     K K      K1, the first kiln
#     K K
#
# Where names say coal, read lead; where they say silicon, metaglass.

'''
t=share(HEAD+t,[('Two',M('TwoRuns'))])
open(M('KilnPair'),'w').write(t.rstrip()+'\n')
print(len(t.split('\n')),'lines')
