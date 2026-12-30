"""Writes model/SixPrint.bend from explore/six/k6-7x5.json. usage: print.py COST"""
import json,sys
p=json.load(open('explore/six/k6-7x5.json'))
N={'silicon-smelter':'Smelter','phase-conveyor':'Phase','underflow-gate':'Underflow','sorter':'Sorter','inverted-sorter':'Inverted','unloader':'Unloader','power-node':'Node'}
order=[(0,0),(3,0),(5,1),(2,2),(0,3),(4,3),(2,0),(3,4),(2,1),(6,3),(1,2),(4,2),(0,2),(6,4),(2,4),(5,0),(6,0)]
d={(t['x'],t['y']):t for t in p['tiles']}
assert set(order)==set(d)
T=[]
for q in order:
    t=d[q]; it='Some{M.%s{}}'%t['item'].capitalize() if t.get('item') else 'None{}'
    T.append('      B.Tile{B.%s{}, %dn, %dn, Game.East{}, %s, None{}, [%s]}'%(N[t['block']],t['x'],t['y'],it,', '.join('Game.Link{%dn, %dn}'%tuple(l) for l in t.get('links',[]))))
I=',\n     '.join('P.Inlet{%dn, %dn, Game.%s{}, M.%s{}, R.Rate{0n, 0n}}'%(i['x'],i['y'],i['from'].capitalize(),i['item'].capitalize()) for i in p['inlets'])
O=',\n     '.join('P.Outlet{%dn, %dn, Game.%s{}}'%(i['x'],i['y'],i['side'].capitalize()) for i in p['outlets'])
old=open('model/FourPrint.bend').read()
head='''
# Six smelters on 7x5 = 35 tiles, for up to 9 silicon a second. Coal comes in at P from
# below, sand at Q from above, both ends of phase conveyors.
#
#     E E i Q F F v     A to F: the smelters 0 to 5 (2x2 each)
#     E E D D F F s     s: unloaders set to sand: of A, B, D and of C, F
#     u c D D c C C     c: unloaders set to coal: of A, D, E and of B, C, D, F
#     A A s B B C C     u, v: unloaders set to silicon: of A, E and of F
#     A A P B B g N     i: inverted sorter for coal: sand goes left to E, silicon of D up
#                       g: underflow gate: silicon of B and C down. N: power node
# Sand: Q feeds D, E, F. Coal: P feeds A, B.

'''
s=old[:old.index('def four()')].rstrip()+'\n'+head+'def six() -> Tb.Print:\n  Tb.Print{35n, %sn, B.Design{B.Layout{7n, 5n, [\n'%sys.argv[1]+',\n'.join(T)+']},\n    ['+I+'],\n    ['+O+'],\n    [Game.Link{%dn, %dn}]}}\n\n'%tuple(p['nodes'][0])+old[old.index('def tiles()'):].replace('4n, four()','6n, six()').replace('four()','six()')
open('model/SixPrint.bend','w').write(s)
