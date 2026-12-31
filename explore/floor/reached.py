#!/usr/bin/env python3
# Writes tests/model/floorreached.bend: the best prints known, each legal and exactly as large as the size limit.
# The prints: claude/bend2-finder 47eb557 (explore/finder/results/prints), graphite for six presses: claude/bend2-graphite 1735369.
import json,os,subprocess
from fractions import Fraction
top=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..')
FI='47eb557:explore/finder/results/prints/'
P=[('graphite-k1',FI+'graphite-k1-3x2-hardy1.00.json','press',6),('graphite-k2',FI+'graphite-k2-5x2-hardy2.00.json','press',10),
('graphite-k3',FI+'graphite-k3-4x4-hardy3.00.json','press',16),('graphite-k4',FI+'graphite-k4-5x4-hardy4.00.json','press',20),
('graphite-k5',FI+'graphite-k5-6x4-hardy5.00.json','press',24),('graphite-k6','1735369:tests/fixtures/banks/graphite/k6-5x6.json','press',30),
('metaglass-k1',FI+'metaglass-k1-4x2-hardy1.00.json','two',8),('metaglass-k2',FI+'metaglass-k2-6x2-hardy2.00.json','two',12),
('pyratite-k1',FI+'pyratite-k1-4x2-hardy1.00.json','mixer',8),('pyratite-k2',FI+'pyratite-k2-4x3-hardy2.00.json','mixer',12),
('phase-k1',FI+'phase-k1-4x2-hardy1.00.json','two',8),('phase-k2',FI+'phase-k2-6x2-hardy2.00.json','two',12),
('silicon-k1',FI+'silicon-k1-4x2-hardy1.00.json','two',8),('silicon-k2',FI+'silicon-k2-6x2-hardy2.00.json','two',12),
('surge-k1',FI+'surge-k1-5x3-hardy1.00.json','surge',15)]
REC={'graphite':('graphite',['graphite','coal'],0,(1,90)),'metaglass':('metaglass',['lead','metaglass','sand'],1,(1,30)),'pyratite':('pyratite',['lead','sand','coal','pyratite'],3,(1,80)),
 'phase':('phase_fabric',['sand','thorium','phase-fabric'],2,(1,120)),'silicon':('silicon',['sand','coal','silicon'],2,(1,40)),'surge':('surge_alloy',['copper','lead','titanium','silicon','surge-alloy'],4,(1,75))}
USE={'graphite':[0,2],'metaglass':[1,0,1],'pyratite':[2,2,1,0],'phase':[10,4,0],'silicon':[2,1,0],'surge':[3,4,2,3,0]}
MK={'graphite-press':'graphite_press','kiln':'kiln','pyratite-mixer':'pyratite_mixer','phase-weaver':'phase_weaver','silicon-smelter':'silicon_smelter','surge-smelter':'surge_smelter'}
BL={'conveyor':'Conveyor','titanium-conveyor':'Titanium','armored-conveyor':'Armored','plastanium-conveyor':'Plastanium','junction':'Junction','bridge-conveyor':'Bridge','phase-conveyor':'Phase','sorter':'Sorter',
 'inverted-sorter':'Inverted','router':'Router','distributor':'Distributor','overflow-gate':'Overflow','underflow-gate':'Underflow','unloader':'Unloader','power-node':'Node','power-node-large':'Large'}
ROT=['Game.East{}','Game.North{}','Game.West{}','Game.South{}']; SIDE={'east':0,'north':1,'west':2,'south':3}
rate=lambda f: f'Rate.Rate{{{f.numerator}n, {f.denominator-1}n}}'
o=['''import Base
import ../../model/Final.bend as F
import ../../model/Game.bend as Game
import ../../model/GenBlocks.bend as G
import ../../model/GenLaw.bend as L
import ../../model/GenRecipes.bend as Re
import ../../model/Ports.bend as P
import ../../model/Rate.bend as Rate

# The best prints known, each legal for all that its machines can make and exactly
# as large as the size limit for that many machines (the tables in
# model/FloorSide*.bend). So those limits can't be raised. That these prints keep
# up is tested, not proved here. Written by explore/floor/reached.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}
''']
for name,src,side,size in P:
    d=json.loads(subprocess.check_output(['git','show',src],cwd=top)); r=name.split('-')[0]; k=int(name.split('-k')[1])
    rn,items,goal,(c,t)=REC[r]; n=name.replace('-','_')
    want=Fraction(60*c*k,t); use=[want*u for u in USE[r]]
    x0=min(e['x'] for e in d['tiles']); y0=min(e['y'] for e in d['tiles'])
    ts=[]
    for e in d['tiles']:
        b=f"G.Factory{{Re.{MK[e['block']]}()}}" if e['block'] in MK else f"G.{BL[e['block']]}{{}}"
        it=f"Some{{{items.index(e['item'])}n}}" if e.get('item') else 'None{}'
        to='None{}'
        for q in ('link','to'):
            if e.get(q): to=f"Some{{Game.Link{{{e[q][0]-x0}n, {e[q][1]-y0}n}}}}"
        li=', '.join(f'Game.Link{{{a-x0}n, {b2-y0}n}}' for a,b2 in e.get('links',[]))
        ts.append(f"G.Tile{{{b}, {e['x']-x0}n, {e['y']-y0}n, {ROT[e.get('rot',0)]}, {it}, {to}, [{li}]}}")
    ni={}
    for e in d['inlets']: ni[e['item']]=ni.get(e['item'],0)+1
    ins=', '.join(f"G.Inlet{{{e['x']-x0}n, {e['y']-y0}n, {ROT[SIDE[e['from']]]}, {items.index(e['item'])}n, {rate(use[items.index(e['item'])]/ni[e['item']])}}}" for e in d['inlets'])
    outs=', '.join(f"P.Outlet{{{e['x']-x0}n, {e['y']-y0}n, {ROT[SIDE[e['side']]]}}}" for e in d['outlets'])
    nodes=', '.join(f'Game.Link{{{a-x0}n, {b2-y0}n}}' for a,b2 in d.get('nodes',[]))
    o.append(f'''
# {src}
def {n}() -> G.Design:
  G.Design{{G.Layout{{12n, 12n, [{(","+chr(10)+"    ").join(ts)}]}},
    [{ins}], [{outs}], [{nodes}]}}

def {n}_legal() -> Yes(L.legal({n}(), L.Request{{Re.{rn}(), {rate(want)}, [{', '.join(rate(u) for u in use)}]}})):
  {{==}}

def {n}_tiles() -> {{F.area_of(L.bounds(G.tiles_of({n}()))) == {size}n : Nat}}:
  {{==}}
''')
open(os.path.join(top,'tests/model/floorreached.bend'),'w').write(''.join(o))
