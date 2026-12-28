import sys,re
import os
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from sim import *
from fractions import Fraction as F
src=open(os.path.join(HERE, '../../tests/model/machine.bend')).read()
tiles=[('smelter',1,0,0),('conveyor',0,0,0),('conveyor',0,1,0),('conveyor',3,0,0),('node',3,1,0)]
m=Machine(tiles,[(1,'c',F(1,40),False),(2,'a',F(1,20),False)],links={4:[0]},timing='float')
def fmt(st):
    out=[]
    for c in st['cells']:
        if c[0]=='belt':
            L=c[1]; nm={0:'Empty{}',1:'One',2:'Two',3:'Three'}[len(L)]
            it={'c':'M.Coal{}','a':'M.Sand{}','s':'M.Silicon{}'}
            if L: nm+='{'+', '.join('%s, %d'%(it[a],p) for a,p in L)+'}'
            out.append('M.Belt{M.%s, %d, %dn}'%(nm,c[2],c[3]))
        elif c[0]=='smelt':
            out.append('M.Smelt{%dn, %dn, %dn, %d, %dn}'%tuple(c[1:]))
        else: out.append('M.Still{}')
    return '['+', '.join(out)+'], ['+', '.join('%dn'%i for i in st['order'])+']'
st=m.start(); sil=0; co=0; sa=0
for t in range(1,138):
    s,tk=m.tick(st); sil+=s; co+=tk[0]; sa+=tk[1]
    mm=re.search(r'def at%d\(\).*?V\.Tally\{(\d+)n, (\d+)n, (\d+)n,.*?M\.State\{(.*?), \d+n, \d+n, \d+n, False'%t,src,re.S)
    if mm:
        exp=' '.join(mm.group(4).split())
        got=fmt(st)
        print(t, (int(mm.group(1)),int(mm.group(2)),int(mm.group(3)))==(sil,co,sa), exp==got)
        if exp!=got: print(' exp',exp,'\n got',got)
# Nominal: MACHINE.md says the first repeat is at tick 108 with period 40 and
# 1 silicon a period; the reversed print (outlet facing west) never delivers.
m = Machine(tiles, [(1, 'c', F(1, 40), False), (2, 'a', F(1, 20), False)], links={4: [0]})
print('nominal', m.run(1))
rev = [('smelter', 1, 0, 0), ('conveyor', 0, 0, 0), ('conveyor', 0, 1, 0), ('conveyor', 3, 0, 2), ('node', 3, 1, 0)]
m = Machine(rev, [(1, 'c', F(1, 40), False), (2, 'a', F(1, 20), False)], links={4: [0]})
print('reversed', m.run(1))
