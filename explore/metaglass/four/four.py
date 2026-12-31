#!/usr/bin/env python3
"""Writes model/KilnFour.bend: the 6x4 with four kilns as a short machine of the general model, step for step. After
../three/trio.py; what doesn't depend on the print is taken from model/KilnTrio.bend. New are the gates."""
import itertools, os, re, sys
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,os.path.join(HERE,'..','two'))
from parts import write
D={'E':'Game.East{}','N':'Game.North{}','W':'Game.West{}','S':'Game.South{}'}
K='Rs.kiln()'; V='43003360'
out=[]
def emit(s): out.append(s.strip('\n')+'\n')
NOTE='''# The 6x4 print with four kilns (tests/fixtures/banks/metaglass/k4-6x4-fast.json) as a short
# machine: a tick of GenBlocks on it is a tick of the short one (step_eq), for every luck,
# timing, supply and update order. Written by explore/metaglass/four/four.py.
#
#     N B B D D .     A, B, C, D  kilns
#     < B B D D >     1, 2  underflow gates
#     A A 1 2 C C     l, s  armored conveyors to the north: lead and sand
#     A A l s C C     <, >  titanium conveyors, one for A and B, one for C and D;  N  power node
#
# Lead goes to A and to gate 2 in turn, from there to D, or to C when D is full; to B when all
# those are full. Sand goes to gate 1 and to C in turn, from gate 1 to B, or to A when B is
# full; to D when all those are full. Block numbers: A 0, B 1, C 2, D 3, the outlets 4 and 5,
# the supply belts 6 (lead) and 7 (sand), the gates 8 and 9, the node 10, behind the supply
# belts 11 and 12, the sinks 13 and 14.'''
NK=4; N4=range(4); ABCD='ABCD'
NEAR={0:[(1,'N'),(4,'N'),(6,'E'),(8,'E')],1:[(0,'S'),(3,'E'),(4,'W'),(8,'S'),(10,'W')],2:[(3,'N'),(5,'N'),(7,'W'),(9,'W')],3:[(1,'W'),(2,'S'),(5,'E'),(9,'S')]}
OUT={0:(4,'N'),1:(4,'W'),2:(5,'N'),3:(5,'E')}
code={i:{w:(0 if w==OUT[i] else 1+[x for x in NEAR[i] if x!=OUT[i]].index(w)) for w in NEAR[i]} for i in NEAR}
BASE={i:'['+', '.join('%dn'%code[i][w] for w in NEAR[i])+']' for i in NEAR}
RING={4:[(0,'S'),(1,'E'),(10,'N'),(13,'W')],5:[(2,'S'),(3,'W'),(14,'E')],6:[(0,'W'),(7,'E'),(8,'N'),(11,'S')],7:[(2,'E'),(6,'W'),(9,'N'),(12,'S')],
 8:[(0,'W'),(1,'N'),(6,'S'),(9,'E')],9:[(2,'E'),(3,'N'),(7,'S'),(8,'W')],11:[(6,'N'),(12,'E')],12:[(7,'N'),(11,'W')]}
L=lambda r:'['+', '.join('B.Way{%dn, %s}'%(i,D[d]) for i,d in r)+']'
KS=[4,5,6,7,8,9,11,12]
PM=lambda k:'B.four(B.permute(B.row_at(o, %dn), %s))'%(k,L(RING[k])); FX=lambda k:'B.four(%s)'%L(RING[k])
def fourt(k):
    m={d:i for i,d in RING[k]}; return 'B.Four{'+', '.join('Some{%dn}'%m[d] if d in m else 'None{}' for d in 'ENWS')+'}'
ways=''
for i in NEAR:
    inv={c:w for w,c in code[i].items()}; n=len(inv)
    ways+='    case %s:\n      match c:\n'%('%dn'%i if i<3 else '_')
    for c in range(n):
        ways+='        case %s:\n          B.Way{%dn, %s}\n'%('%dn'%c if c<n-1 else '_',inv[c][0],D[inv[c][1]])
P=lambda i:'%dn, %dn'%[(0,0),(1,2),(4,0),(3,2),(0,2),(5,2),(2,0),(3,0),(2,1),(3,1)][i]
P4=lambda i:'%dn, %dn'%[(4,4),(5,6),(8,4),(7,6),(4,6),(9,6),(6,4),(7,4),(6,5),(7,5)][i]
KIND=[f'G.Factory{{{K}}}, {{}}, Game.East{{}}']*4+['G.Titanium{}, {}, Game.West{}','G.Titanium{}, {}, Game.East{}']+['G.Armored{}, {}, Game.North{}']*2+['G.Underflow{}, {}, Game.East{}']*2
tl=lambda i,p: 'tile('+KIND[i].replace(', {}, ',f', {p(i)}, ')+')'
NF=['ka','kb','kc','kd']; GF='g, fu, '+', '.join(NF)
def getter(n,ty,v): return f'''
def {n}(e: Gear) -> {ty}:
  match e:
    case Gear{{{GF}}}:
      {v}
'''
emit(f'''
def four_fed(+lead: R.Rate, +sand: R.Rate) -> G.Design:
  G.Design{{G.Layout{{6n, 4n, [
      {(","+chr(10)+"      ").join(tl(i,P) for i in range(10))},
      G.Tile{{G.Node{{}}, 0n, 3n, Game.East{{}}, None{{}}, None{{}}, [Game.Link{{0n, 0n}}, Game.Link{{4n, 0n}}, Game.Link{{3n, 2n}}]}}]}},
    [G.Inlet{{2n, 0n, Game.South{{}}, 0n, lead}},
     G.Inlet{{3n, 0n, Game.South{{}}, 2n, sand}}],
    [P.Outlet{{0n, 2n, Game.West{{}}}}, P.Outlet{{5n, 2n, Game.East{{}}}}],
    [Game.Link{{0n, 3n}}]}}

# The site: the print, 4 up and 4 right of the layout's origin, and what stands outside.
def places() -> +List<G.Tile>:
  [{(","+chr(10)+"   ").join(tl(i,P4) for i in range(10))},
   G.Tile{{G.Node{{}}, 4n, 7n, Game.East{{}}, None{{}}, None{{}}, [Game.Link{{4n, 4n}}, Game.Link{{8n, 4n}}, Game.Link{{7n, 6n}}]}},
   tile(G.Conveyor{{}}, 6n, 3n, Game.North{{}}), tile(G.Conveyor{{}}, 7n, 3n, Game.North{{}}), tile(G.Void{{}}, 3n, 6n, Game.West{{}}), tile(G.Void{{}}, 10n, 6n, Game.East{{}})]

def feeds2(r1: R.Rate, r2: R.Rate) -> +List<G.Feed>:
  [G.Feed{{Some{{6n}}, Game.North{{}}, 11n, 0n, r1}}, G.Feed{{Some{{7n}}, Game.North{{}}, 12n, 2n, r2}}]

# ---- A kiln's neighbours, by names ----

# Neighbour c of kiln k: 0 is its outlet belt, the only one that takes metaglass.
def way_at(k: Nat, c: Nat) -> B.Way:
  match k:
{ways}''')
three=open(os.path.join(HERE,'..','three','trio.py')).read()
i=three.index('def ways_of('); j=three.index('def nth_n(',i); emit(three[i:j].replace('{{','{').replace('}}','}'))
i=three.index('def mway('); j=three.index('# ---- The blocks ----',i); emit(three[i:j].replace('{{','{').replace('}}','}'))
G_=lambda f,k: f'G.Gate{{B.Under{{}}, None{{}}, {f}}}'
emit(f'''
# ---- The blocks ----

# What stays fixed: the craft clock's gain and full mark, and the order in which each kiln sees its neighbours.
type Gear is Data:
  Gear{{g: U32, fu: U32, {', '.join(f'{k}: +List<Nat>' for k in NF)}}}

def track(+s: U32, +arm: Bool, +d: Game.Rot, to: Nat, al: Bool) -> G.Part:
  G.Track{{s, arm, d, Some{{to}}, al}}

def near_1() -> B.Four:
  {fourt(8)}

def near_2() -> B.Four:
  {fourt(9)}
{getter('gain','U32','g')}{getter('mark','U32','fu')}{''.join(getter('nest_'+k[1],'+List<Nat>',k) for k in NF)}
def oven_at(+e: Gear, near: +List<B.Way>) -> G.Part:
  G.Oven{{True{{}}, True{{}}, gain(e), mark(e), near}}

def parts(+e: Gear) -> +List<G.Part>:
  [{', '.join(f'oven_at(e, ways_of({i}n, nest_{"abcd"[i]}(e)))' for i in N4)},
   track({V}, False{{}}, Game.West{{}}, 13n, False{{}}), track({V}, False{{}}, Game.East{{}}, 14n, False{{}}), track({V}, True{{}}, Game.North{{}}, 8n, False{{}}), track({V}, True{{}}, Game.North{{}}, 9n, False{{}}),
   {G_('near_1()',1)}, {G_('near_2()',2)}, G.Fixed{{}}, track(18790482, False{{}}, Game.North{{}}, 6n, True{{}}), track(18790482, False{{}}, Game.North{{}}, 7n, True{{}}), G.Sink{{1n}}, G.Sink{{1n}}]

def gear(t: M.Timing, l: B.Luck) -> Gear:
  match t l:
    case M.Float{{}} B.Luck{{+o, u}}:
      Gear{{17895698, M.one(), {', '.join(f'perm(B.row_at(o, {i}n), {BASE[i]})' for i in N4)}}}
    case M.Nominal{{}} B.Luck{{+o, u}}:
      Gear{{1, 30, {', '.join(f'perm(B.row_at(o, {i}n), {BASE[i]})' for i in N4)}}}

def belt(speed: U32, arm: Bool, +d: Game.Rot, x: B.Four) -> G.Part:
  G.track(speed, arm, d, B.pick4(x, d), places())

def raw({', '.join(f'v{i+1}: G.Part' for i in N4)}, {', '.join('x%d: B.Four'%k for k in KS)}, fs: +List<G.Feed>) -> G.Plant:
  G.Plant{{[v1, v2, v3, v4, belt({V}, False{{}}, Game.West{{}}, x4), belt({V}, False{{}}, Game.East{{}}, x5), belt({V}, True{{}}, Game.North{{}}, x6), belt({V}, True{{}}, Game.North{{}}, x7),
    {G_('x8',1)}, {G_('x9',2)}, G.Fixed{{}}, belt(18790482, False{{}}, Game.North{{}}, x11), belt(18790482, False{{}}, Game.North{{}}, x12), G.Sink{{1n}}, G.Sink{{1n}}], fs, 0n}}

def ovens_same(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +r1: R.Rate, +r2: R.Rate) ->
    {{raw({', '.join(f'G.oven(t, {K}, True{{}}, ways_of({i}n, perm(B.row_at(o, {i}n), {BASE[i]})))' for i in N4)}, {', '.join(FX(k) for k in KS)}, feeds2(r1, r2)) ==
     G.Plant{{parts(gear(t, B.Luck{{o, u}})), feeds2(r1, r2), 0n}} : G.Plant}}:
  match t:
    case M.Float{{}}:
      {{==}}
    case M.Nominal{{}}:
      {{==}}
''')
NB=lambda i:'B.permute(B.row_at(o, %dn), %s)'%(i,L(NEAR[i])); NW=lambda i:'ways_of(%dn, perm(B.row_at(o, %dn), %s))'%(i,i,BASE[i])
FS='feeds2(R.per_tick(c), R.per_tick(s))'; GO_='G.Plant{parts(gear(t, B.Luck{o, u})), %s, 0n}'%FS
ov=lambda x:'G.oven(t, %s, True{}, %s)'%(K,x)
s=f'''
# compile, for every timing, luck and supply.
def compiled(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) ->
    {{G.compile(G.Job{{Rs.metaglass(), four_fed(c, s), t, l}}) == G.Plant{{parts(gear(t, l)), {FS}, 0n}} : G.Plant}}:
  match l:
    case B.Luck{{+o, +u}}:
'''
for n,k in enumerate(KS):
    args=[FX(j) for j in KS[:n]]+['_']+[PM(j) for j in KS[n+1:]]
    s+=f'''      %Equal.sym(B.Four, {PM(k)}, {FX(k)}, Lu.sides_same(B.row_at(o, {k}n), {L(RING[k])}, {{==}})) :
        {{raw({', '.join(ov(NB(i)) for i in N4)}, {', '.join(args)}, {FS}) == {GO_} : G.Plant}}
'''
A_=', '.join(FX(j) for j in KS)
for i in N4:
    a=[ov(NW(j)) for j in range(i)]+[ov('_')]+[ov(NB(j)) for j in range(i+1,NK)]
    s+=f'''      %Equal.sym(+List<B.Way>, {NB(i)}, {NW(i)}, perm_ways(B.row_at(o, {i}n), {i}n, {BASE[i]})) :
        {{raw({', '.join(a)}, {A_}, {FS}) == {GO_} : G.Plant}}
'''
emit(s+'      ovens_same(t, o, u, R.per_tick(c), R.per_tick(s))\n')
for f in ('four_state','four_supply','four_kiln','four_sell','four_loop'):
    p=os.path.join(HERE,f+'.py')
    if os.path.exists(p) and (len(sys.argv)<2 or sys.argv[1]>=f): exec(open(p).read())
write('KilnFour',NOTE,[('Tr','KilnTrio')],'\n\n'.join(out),[('Two','TwoRuns'),('Rs','GenRecipes'),('Game','Game'),('P','Ports'),('Q','KilnRuns'),('Lu','Luck')])
