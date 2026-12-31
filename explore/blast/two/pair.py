#!/usr/bin/env python3
"""Writes model/BlastPair.bend: the short machine of the 2x6 with two mixers, from that of model/TwoRuns.bend
(the 2x6 with two smelters, same layout). What TwoRuns.bend has word for word is taken from there."""
import os, re, sys
HERE=os.path.dirname(os.path.abspath(__file__)); 
ROOT=os.environ.get('ROOT') or os.path.abspath(os.path.join(HERE,'..','..','..'))
sys.path.insert(0,HERE)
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
sub('B.Smelter{}','G.Factory{Rs.blast_mixer()}')
for k in ('G.Track','G.Gate'): pass
t=re.sub(r'(def full_of.*?)      40\n',r'\1      80\n',t,flags=re.S)
t=re.sub(r'(def full_of.*?)      M\.one\(\)\n',r'\1      1073741824\n',t,count=1,flags=re.S)
t=re.sub(r'M\.within\(p\)','M.lower(p, 1073741824)',t); t=t.replace('M.within((p - fu : U32))','M.lower((p - fu : U32), 1073741824)')
sub('B.Smelt{a1, s1, m1, p1, t1}','G.Craft{Rs.blast_mixer(), [a1, m1, s1], p1, t1}')
sub('B.Smelt{a2, s2, m2, p2, t2}','G.Craft{Rs.blast_mixer(), [a2, m2, s2], p2, t2}')
sub('B.Smelt{a, s, m, pr, tn}','G.Craft{Rs.blast_mixer(), [a, m, s], pr, tn}')
sub('G.Oven{True{}, g, fu','G.Oven{True{}, True{}, g, fu')
sub('G.Sink{}','G.Sink{1n}')
exec(open(os.path.join(HERE,'pair_fix.py')).read())
HEAD='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FourRuns.bend as F
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Timing.bend as T
import ./TwoRuns.bend as Two

# The 2x6 print with two blast mixers (tests/fixtures/banks/blast/k2-2x6.json) as a
# short machine: a tick of GenBlocks on it is a tick of the short one (step_eq),
# for every luck, timing, supply and update order. Written by
# explore/blast/two/pair.py from TwoRuns.bend, the same layout with two smelters
# (after explore/metaglass/two of claude/bend2-metaglass, 58a1dcb8, which has it for
# kilns). A craft takes one spore pod and one pyratite, and 80 ticks.
#
#     B B      the second mixer
#     B B
#     I N      I  inverted sorter for pyratite: pyratite comes in here from the west
#     O C      O  sorter for pyratite: spore pods come in here; C  the outlet belt
#     A A      the first mixer
#     A A
#
# Where names say coal, read spore pods; sand, pyratite; silicon or glass, blast compound.

'''
t='''def sub_zero(m: Nat) -> {Nat.sub(m, 0n) == m : Nat}:
  match m:
    case 0n:
      {==}
    case 1n+k:
      {==}

def paid_eq(+a: Nat, +m: Nat, +s: Nat) -> {G.paid([1n+a, m, 1n+s], [1n, 0n, 1n]) == [a, m, s] : +List<Nat>}:
  %Equal.sym(Nat, Nat.sub(a, 0n), a, sub_zero(a)) : {[_, Nat.sub(m, 0n), Nat.sub(s, 0n)] == [a, m, s] : +List<Nat>}
  %Equal.sym(Nat, Nat.sub(m, 0n), m, sub_zero(m)) : {[a, _, Nat.sub(s, 0n)] == [a, m, s] : +List<Nat>}
  %Equal.sym(Nat, Nat.sub(s, 0n), s, sub_zero(s)) : {[a, m, _] == [a, m, s] : +List<Nat>}
  {==}

def affords_no(+c: Nat, +m: Nat) -> {G.affords([1n+c, m, 0n], [1n, 0n, 1n]) == False{} : Bool}:
  %Equal.sym(Bool, Nat.is_le(0n, c), True{}, A.zero_le(c)) : {_ && (Nat.is_le(0n, m) && False{}) == False{} : Bool}
  F.and_false(Nat.is_le(0n, m))

def affords_yes(+c: Nat, +m: Nat, +s: Nat) -> {G.affords([1n+c, m, 1n+s], [1n, 0n, 1n]) == True{} : Bool}:
  %Equal.sym(Bool, Nat.is_le(0n, c), True{}, A.zero_le(c)) : {_ && (Nat.is_le(0n, m) && (Nat.is_le(0n, s) && True{})) == True{} : Bool}
  %Equal.sym(Bool, Nat.is_le(0n, m), True{}, A.zero_le(m)) : {_ && (Nat.is_le(0n, s) && True{}) == True{} : Bool}
  %Equal.sym(Bool, Nat.is_le(0n, s), True{}, A.zero_le(s)) : {_ && True{} == True{} : Bool}
  {==}

'''+t.replace('Q.','')
t=share(HEAD+t,[('Two',M('TwoRuns'))])
open(M('BlastPair'),'w').write(t.rstrip()+'\n')
print(len(t.split('\n')),'lines')
