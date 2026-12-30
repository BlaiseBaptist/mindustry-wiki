"""Writes model/SevenPrint.bend's print from a design file: bend_print.py FILE.json NAME COST > FILE.bend"""
import sys,json
d=json.load(open(sys.argv[1])); name,cost=sys.argv[2],sys.argv[3]
K={'silicon-smelter':'Smelter','overflow-gate':'Overflow','underflow-gate':'Underflow','phase-conveyor':'Phase','unloader':'Unloader','power-node':'Node',
 'titanium-conveyor':'Titanium','armored-conveyor':'Armored','sorter':'Sorter','inverted-sorter':'Inverted'}
R=['East','North','West','South']; w,h=d['print']['width'],d['print']['height']; k=sum(t['block']=='silicon-smelter' for t in d['tiles'])
def tile(t):
    item='Some{M.%s{}}'%t['item'].capitalize() if t.get('item') else 'None{}'
    to='Some{Game.Link{%dn, %dn}}'%tuple(t['to']) if 'to' in t else 'None{}'
    return 'B.Tile{B.%s{}, %dn, %dn, Game.%s{}, %s, %s, [%s]}'%(K[t['block']],t['x'],t['y'],R[t['rot']],item,to,', '.join('Game.Link{%dn, %dn}'%tuple(l) for l in t.get('links',[])))
S=lambda s:'Game.%s{}'%s.capitalize()
print(f'''import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./KeepUp.bend as K
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Table.bend as Tb

def {name}() -> Tb.Print:
  Tb.Print{{{w*h}n, {cost}n, B.Design{{B.Layout{{{w}n, {h}n, [
      '''+',\n      '.join(map(tile,d['tiles']))+''']},
    ['''+',\n     '.join('P.Inlet{%dn, %dn, %s, M.%s{}, R.Rate{0n, 0n}}'%(i['x'],i['y'],S(i['from']),i['item'].capitalize()) for i in sorted(d['inlets'],key=lambda i:i['item']))+'''],
    ['''+',\n     '.join('P.Outlet{%dn, %dn, %s}'%(o['x'],o['y'],S(o['side'])) for o in d['outlets'])+f'''],
    [Game.Link{{{d['nodes'][0][0]}n, {d['nodes'][0][1]}n}}]}}}}

def tiles() -> Tb.Tiles({k}n, {name}()):
  ({{==}}, ({{==}}, ({{==}}, ({{==}}, ({{==}}, {{==}})))))

def lit() -> Tb.Lit({k}n, {name}()):
  coal => sand => ({{==}}, {{==}})

def sound() -> Tb.Sound({name}()):
  w => c => s => e => e

def apart() -> Tb.Apart({name}()):
  coal => sand => {{==}}

def good() -> Tb.Good({k}n, {name}()):
  (tiles(), (lit(), (sound(), apart())))

def ports() -> K.TwoPorts({name}()):
  ({{==}}, c => s => {{==}})''')
