#!/usr/bin/env python3
"""board.py: writes the first part of model/FiveBoard.bend, what the print of five smelters compiles to. Taken from the answers of Bend itself
(B.site, B.near, B.parts, B.cells). Only saves typing: what counts is the text in model/. Run from the top of the repository."""
import re
R={'E':'East','N':'North','W':'West','S':'South'}
near={0:'1E 5E 7N',2:'1W 3E 5N',3:'2W 4E 5W 6E 8N 9N',5:'0W 1S 2S 3E 7W 8E 10N 11N',7:'0S 5E 10E',8:'3S 5W 9E 12N',9:'3S 6S 8W 12W',12:'8S 9E 11W',14:'17W 18N'}
name={0:'a',2:'six',3:'r',5:'h',7:'l',8:'eight',9:'e',12:'p',14:'y'}
def ways(s): return '['+', '.join('B.Way{%sn, Game.%s{}}'%(w[:-1],R[w[-1]]) for w in s.split())+']'
def T(b,x,y,r='E',item='None{}',to='None{}',links='[]'):
    return f'B.Tile{{B.{b}{{}}, {x}n, {y}n, Game.{R[r]}{{}}, {item}, {to}, {links}}}'
SI='Some{M.Silicon{}}'
tiles=[T('Smelter',4,4),T('Inverted',6,4,item=SI),T('Unloader',7,4),T('Smelter',8,4),
 T('Node',10,4,links='[Game.Link{4n, 4n}, Game.Link{6n, 5n}, Game.Link{4n, 6n}, Game.Link{9n, 6n}]'),T('Smelter',6,5),T('Conveyor',10,5),T('Smelter',4,6),
 T('Unloader',8,6),T('Smelter',9,6),T('Inverted',6,7,item=SI),T('Underflow',7,7),T('Phase',8,7),T('Titanium',7,8,'S'),T('Phase',8,9,'S',to='Some{Game.Link{8n, 7n}}'),
 T('Conveyor',6,3,'S'),T('Conveyor',6,8,'N'),T('Conveyor',7,9,'S'),T('Conveyor',8,10,'S'),T('Void',6,2,'S'),T('Void',11,5,'E'),T('Void',6,9,'N')]
order='[0n, 2n, 3n, 5n, 6n, 7n, 8n, 9n, 12n, 13n, 14n, 15n, 16n, 17n, 18n, 19n, 20n, 21n]'
part={0:'oven(t, NE)',1:'sorter(2n, 5n, 0n, 15n)',2:'lifter(t)',3:'oven(t, NE)',4:'B.Fixed{}',5:'oven(t, NE)',6:'belt(slow(), Game.East{}, 20n, False{})',7:'oven(t, NE)',
 8:'lifter(t)',9:'oven(t, NE)',10:'sorter(11n, 16n, 7n, 5n)',11:'gate(12n, 13n, 10n, 5n)',12:'end(NE)',13:'belt(fast(), Game.South{}, 11n, False{})',14:'link(12n, NE)',
 15:'belt(slow(), Game.South{}, 19n, False{})',16:'belt(slow(), Game.North{}, 21n, False{})',17:'belt(slow(), Game.South{}, 13n, True{})',18:'belt(slow(), Game.South{}, 14n, False{})',
 19:'B.Sink{}',20:'B.Sink{}',21:'B.Sink{}'}
cell={0:'new_smelt()',1:'new_flips()',2:'new_lift(L, 2n, base_six())',3:'new_smelt()',4:'B.Still{}',5:'new_smelt()',6:'new_belt()',7:'new_smelt()',8:'new_lift(L, 8n, base_eight())',9:'new_smelt()',
 10:'new_flips()',11:'new_flips()',12:'new_span()',13:'new_belt()',14:'new_span()',15:'new_belt()',16:'new_belt()',17:'new_belt()',18:'new_belt()',19:'B.Still{}',20:'B.Still{}',21:'B.Still{}'}
N=22
def wrap(xs,ind='   ',w=150):
    out,line=[], ''
    for i,x in enumerate(xs):
        x+=', ' if i<len(xs)-1 else ''
        if line and len(line)+len(x)>w: out.append(line.rstrip()); line=''
        line+=x
    return ('\n'+ind).join(out+[line])
def parts_text(pre=''): return wrap([part[k].replace('NE',f'near(l, {k}n, base_{name.get(k)}())') for k in range(N)])
S='''import Base
import ./Behind.bend as Be
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Game.bend as Game
import ./Machine.bend as M
import ./Rate.bend as R

# The 28-tile print with five smelters (FiveBelt.bend): what it compiles to for
# every neighbour order, timing and supply.
#
#     L L i g P E E     smelters: 0 = A, 3 = R, 5 = H, 7 = L, 9 = E (2x2 each)
#     L L H H 8 E E     2, 8: the unloaders 6 and 8     1, 10: the sorters j and i, for all but silicon
#     A A H H R R c     11: the underflow gate g     12: the phase end P     6: the conveyor c     4: the node N
#     A A j 6 R R N     13: the coal belt above g     14: the phase conveyor outside, to P, with the sand
#                       15, 6, 16: the ways out below j, right of c and above i, to the sinks 19, 20, 21
#                       17, 18: the empty belts behind 13 and 14

'''
for k in near: S+=f'def base_{name[k]}() -> +List<B.Way>:\n  {ways(near[k])}\n\n'
S+='''# The neighbours of block k, in the order that luck gives.
def near(l: B.Luck, +k: Nat, +ws: +List<B.Way>) -> +List<B.Way>:
  B.permute(B.row_at(B.orders_of(l), k), ws)

def oven(+t: M.Timing, +near: +List<B.Way>) -> B.Part:
  B.Oven{True{}, Cr.gain(t), Cr.full(t), near}

# The phase end takes from the north only, and hands to the other sides.
def end(+near: +List<B.Way>) -> B.Part:
  B.Span{True{}, False{}, None{}, B.Sides{True{}, False{}, True{}, True{}}, near}

def link(+to: Nat, +near: +List<B.Way>) -> B.Part:
  B.Span{True{}, True{}, Some{B.Way{to, Game.South{}}}, B.Sides{True{}, True{}, True{}, True{}}, near}

def gate(+e: Nat, +n: Nat, +w: Nat, +s: Nat) -> B.Part:
  B.Gate{B.Under{}, None{}, B.Four{Some{e}, Some{n}, Some{w}, Some{s}}}

def sorter(+e: Nat, +n: Nat, +w: Nat, +s: Nat) -> B.Part:
  B.Gate{B.Invert{}, Some{M.Silicon{}}, B.Four{Some{e}, Some{n}, Some{w}, Some{s}}}

def belt(+speed: U32, +rot: Game.Rot, +to: Nat, +even: Bool) -> B.Part:
  B.Track{speed, False{}, rot, Some{to}, even}

def fast() -> U32:
  43003360

def slow() -> U32:
  18790482

# What a visit adds to an unloader's timer, and a full one.
def unit(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      2097152
    case M.Nominal{}:
      11

def full(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      11439011
    case M.Nominal{}:
      60

def lifter(+t: M.Timing) -> B.Part:
  B.Lifter{None{}, unit(t), full(t)}

def parts(+t: M.Timing, +l: B.Luck) -> +List<B.Part>:
  [PARTS]

def plant_of(+ps: +List<B.Part>, +coal: R.Rate, +sand: R.Rate) -> B.Plant:
  Be.fed_plant(ps, Some{13n}, Game.South{}, 17n, coal, Some{14n}, Game.South{}, 18n, sand)

def plant(+t: M.Timing, +l: B.Luck, +coal: R.Rate, +sand: R.Rate) -> B.Plant:
  plant_of(parts(t, l), coal, sand)

def new_smelt() -> B.Cell:
  B.Smelt{0n, 0n, 0n, 0, 0n}

def new_flips() -> B.Cell:
  B.Flips{False{}, False{}, False{}, False{}}

def new_belt() -> B.Cell:
  B.Belt{M.Empty{}, M.one(), 0n}

def new_span() -> B.Cell:
  B.Stock{0n, 0n, 0n, M.Sand{}, 0n, Nil{}, 0n, False{}}

def used_of(l: B.Luck) -> +List<B.Row>:
  match l:
    case B.Luck{orders, used}:
      used

# An unloader starts as if it had moved silicon last; luck says how long each neighbour is unused.
def new_lift(+l: B.Luck, +k: Nat, +ws: +List<B.Way>) -> B.Cell:
  B.Lift{0, M.Silicon{}, B.ranks(B.partners(near(l, k, ws), B.row_at(used_of(l), k)))}

def new_cells(+l: B.Luck) -> +List<B.Cell>:
  [CELLS]

def new_state(+l: B.Luck) -> B.State:
  B.State{new_cells(l), ORDER, [0n, 0n], 0n, False{}, False{}}

# The site: the print, 4 up and 4 right of the layout's origin, and what stands outside.
def site() -> +List<B.Tile>:
  [SITE]

def road(+s: U32, +d: Game.Rot, +x: B.Four) -> B.Part:
  B.track(s, False{}, d, B.pick4(x, d), site())
'''.replace('PARTS',parts_text()).replace('CELLS',wrap([cell[k].replace('L','l') if 'new_lift(L' in cell[k] else cell[k] for k in range(N)])).replace('SITE',wrap(tiles)).replace('ORDER',order)
if __name__=='__main__': open('model/FiveBoard.bend','w').write(S)
