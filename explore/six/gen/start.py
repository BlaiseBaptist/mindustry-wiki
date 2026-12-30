"""Writes model/SixBoard.bend (what six() compiles to) and model/SixStart.bend (the proof), after explore/four/gen/start.py."""
import re,subprocess
R='/home/user/mindustry-wiki/'
src=open(R+'explore/four/gen/start.py').read()
# block, x, y, size, rest of the tile
T=[('Smelter',4,4),('Smelter',7,4),('Smelter',9,5),('Smelter',6,6),('Smelter',4,7),('Smelter',8,7),('Phase',6,4),('Phase',7,8),
 ('Unloader',6,5,'Sand'),('Unloader',10,7,'Sand'),('Unloader',5,6,'Coal'),('Unloader',8,6,'Coal'),('Unloader',4,6,'Silicon'),('Unloader',10,8,'Silicon'),
 ('Inverted',6,8,'Coal'),('Underflow',9,4),('Node',10,4),('Phase',6,2,'N'),('Phase',7,10,'S'),('Conveyor',9,3,'S'),('Conveyor',3,6,'W'),('Conveyor',6,9,'N'),
 ('Conveyor',10,9,'N'),('Conveyor',6,1,'N'),('Conveyor',7,11,'S'),('Void',9,2,'S'),('Void',2,6,'W'),('Void',6,10,'N'),('Void',10,10,'N')]
N=len(T); W={'E':'East','N':'North','W':'West','S':'South'}; D={'E':(1,0),'N':(0,1),'W':(-1,0),'S':(0,-1)}
sm=[(4,4),(7,4),(9,5),(6,6),(4,7),(8,7)]
def cellsof(t): s=2 if t[0]=='Smelter' else 1; return {(t[1]+i,t[2]+j) for i in range(s) for j in range(s)}
tiles=[]
for t in T:
    b=t[0]; rot='East'; it='None{}'; to='None{}'; ln='[]'
    if b in('Unloader','Inverted'): it='Some{M.%s{}}'%t[3]
    if b in('Conveyor','Void') or (b=='Phase' and len(t)>3): rot=W[t[3]]
    if b=='Phase' and len(t)>3: to='Some{Game.Link{%dn, %dn}}'%(t[1]+2*D[t[3]][0],t[2]+2*D[t[3]][1])
    if b=='Node': ln='[%s]'%', '.join('Game.Link{%dn, %dn}'%s for s in sm if s!=(9,5))
    tiles.append('B.Tile{B.%s{}, %dn, %dn, Game.%s{}, %s, %s, %s}'%(b,t[1],t[2],rot,it,to,ln))
near={}
for i,t in enumerate(T):
    r=[]
    for j,u in enumerate(T):
        for d,(dx,dy) in D.items():
            if i!=j and any((x+dx,y+dy) in cellsof(u) for x,y in cellsof(t)): r.append((j,d))
    near[i]=r
def ways(k): return '['+', '.join('B.Way{%dn, Game.%s{}}'%(j,W[d]) for j,d in near[k])+']'
ACT={0:'oven',**{k:'oven' for k in range(1,6)}}
def part(k):
    t=T[k]; b=t[0]; NE='near(l, %dn, ways%d())'%(k,k); FO='B.four(ways%d())'%k
    if b=='Smelter': return 'oven(t, %s)'%NE
    if b=='Phase' and len(t)==3: return 'end(%s, %s)'%('En.open3()' if k==6 else 'open_down()',NE)
    if b=='Phase': return 'link(B.Way{%dn, Game.%s{}}, %s)'%(k-11,W[t[3]],NE)
    if b=='Unloader': return 'B.lifter_part(t, Some{M.%s{}})'%t[3]
    if b=='Inverted': return 'B.Gate{B.Invert{}, Some{M.Coal{}}, %s}'%FO
    if b=='Underflow': return 'B.Gate{B.Under{}, None{}, %s}'%FO
    if b=='Conveyor': return 'road(slow(), Game.%s{}, %s)'%(W[t[3]],FO)
    if b=='Void': return 'B.Sink{}'
    return 'B.Fixed{}'
P=[part(k) for k in range(N)]
def cell(k):
    b=T[k][0]
    if b=='Unloader': return 'new_lift(l, %dn, ways%d())'%(k,k)
    return {'Smelter':'new_smelt()','Phase':'new_span()','Inverted':'new_flips()','Underflow':'new_flips()','Conveyor':'new_belt()'}.get(b,'B.Still{}')
C=[cell(k) for k in range(N)]
order=[k for k in range(N) if T[k][0] not in('Node','Inverted','Underflow')]
nl=lambda xs:',\n   '.join(', '.join(xs[i:i+3]) for i in range(0,len(xs),3))
B='''import Base
import ./Behind.bend as Be
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Game.bend as Game
import ./Machine.bend as M
import ./PhaseEnd.bend as En
import ./Rate.bend as R

# The 35-tile print with six smelters: what it compiles to for every neighbour
# order, timing and supply. (SixStart.bend proves it.)
#
#           21 18        22
#     4  4  14  7  5  5  13     0 to 5: the smelters A to F
#     4  4   3  3  5  5   9     6, 7: P and Q, the ends of phase conveyors for coal and sand
#  20 12 10  3  3 11  2   2     17, 18: the phase conveyors outside that send to them
#     0  0   8  1  1  2   2     8, 9: unloaders for sand; 10, 11: for coal; 12, 13: for silicon
#     0  0   6  1  1 15  16     14: inverted sorter for coal, 15: underflow gate, 16: node
#           17       19         19 to 22: the outlet belts, 25 to 28: what takes their items
#                               23, 24: the empty belts behind 17 and 18

# ---- Who stands beside whom ----

'''
for k in range(N): B+='def ways%d() -> +List<B.Way>:\n  %s\n\n'%(k,ways(k))
B+='''# ---- The parts ----

# The neighbours of block k, in the order that luck gives.
def near(l: B.Luck, +k: Nat, +ws: +List<B.Way>) -> +List<B.Way>:
  B.permute(B.row_at(B.orders_of(l), k), ws)

def oven(+t: M.Timing, +near: +List<B.Way>) -> B.Part:
  B.Oven{True{}, Cr.gain(t), Cr.full(t), near}

# All sides but the one the items come in from.
def open_down() -> B.Sides:
  B.Sides{True{}, False{}, True{}, True{}}

def end(+open: B.Sides, +near: +List<B.Way>) -> B.Part:
  B.Span{True{}, False{}, None{}, open, near}

def link(+to: B.Way, +near: +List<B.Way>) -> B.Part:
  B.Span{True{}, True{}, Some{to}, B.Sides{True{}, True{}, True{}, True{}}, near}

def slow() -> U32:
  18790482

def site() -> +List<B.Tile>:
  ['''+',\n   '.join(tiles)+''']

def road(+s: U32, +d: Game.Rot, +x: B.Four) -> B.Part:
  B.track(s, False{}, d, B.pick4(x, d), site())

def parts(+t: M.Timing, +l: B.Luck) -> +List<B.Part>:
  ['''+nl(P)+''']

def plant_of(+ps: +List<B.Part>, +coal: R.Rate, +sand: R.Rate) -> B.Plant:
  B.Plant{ps, [B.Feed{Some{17n}, Game.North{}, 23n, M.Coal{}, coal}, B.Feed{Some{18n}, Game.South{}, 24n, M.Sand{}, sand}]}

def plant(+t: M.Timing, +l: B.Luck, +coal: R.Rate, +sand: R.Rate) -> B.Plant:
  plant_of(parts(t, l), coal, sand)

# ---- The start ----

def new_smelt() -> B.Cell:
  B.Smelt{0n, 0n, 0n, 0, 0n}

def new_flips() -> B.Cell:
  B.Flips{False{}, False{}, False{}, False{}}

def new_belt() -> B.Cell:
  B.Belt{M.Empty{}, M.one(), 0n}

def new_span() -> B.Cell:
  B.Stock{0n, 0n, 0n, M.Sand{}, 0n, Nil{}, 0n, False{}}

# Which neighbours an unloader served last is luck too.
def new_lift(l: B.Luck, +k: Nat, +ws: +List<B.Way>) -> B.Cell:
  match l:
    case B.Luck{+o, +u}:
      B.Lift{0, M.Silicon{}, B.ranks(B.partners(B.permute(B.row_at(o, k), ws), B.row_at(u, k)))}

def new_cells(+l: B.Luck) -> +List<B.Cell>:
  ['''+nl(C)+''']

def new_order() -> +List<Nat>:
  ['''+', '.join('%dn'%k for k in order)+''']

def new_state(+l: B.Luck) -> B.State:
  B.State{new_cells(l), new_order(), [0n, 0n], 0n, False{}, False{}}
'''
open(R+'model/SixBoard.bend','w').write(B)
print([ (k,near[k]) for k in (0,8,11,13,14,15)])

# ---- SixStart ----
st=src[src.index("S='''import Base")+4:]
head=st[:st.index("def tile") ] if False else None
import json
lits='0 1 2 3 4 5 6 7 16 17 18'.split()
def bl(f): return '['+', '.join('True{}' if f(k) else 'False{}' for k in range(N))+']'
hd=src[src.index("S='''import Base")+5:]; hd=hd[:hd.index("'''.replace('ROWS'")]
adj=json.load(open('/tmp/rows.json')) if False else ROWS if 'ROWS' in globals() else None
rows='ROWSHERE'
def fix(s):
    s=s.replace('FourBoard','SixBoard').replace('FourPrint','SixPrint').replace('Four.four()','Six.six()').replace('as Four','as Six').replace('24-tile print with four smelters','35-tile print with six smelters')
    s=s.replace('[10n], [11n, 12n]','[16n], [17n, 18n]')
    s=s.replace('B.Feed{Some{11n}, Game.North{}, 13n','B.Feed{Some{17n}, Game.North{}, 23n').replace('B.Feed{Some{12n}, Game.North{}, 14n','B.Feed{Some{18n}, Game.South{}, 24n')
    return s
wired={0:[16],1:[16],3:[16],4:[16],5:[16],16:[0,1,3,4,5]}
rows='['+', '.join('B.Row{[%s]}'%', '.join('%dn'%j for j in wired.get(k,[])) for k in range(N))+']'
on0=bl(lambda k:k in(16,17,18)); on1=bl(lambda k:k in(0,1,2,3,4,5,16,17,18))
MEM=11
S=fix(hd).replace('ROWS',rows).replace('ON0',on0).replace('ON1',on1).replace('== 9n : Nat}','== %dn : Nat}'%MEM).replace('B.members(F.site()), 9n, members_are()','B.members(F.site()), %dn, members_are()'%MEM).replace('spreads(8n)','spreads(%dn)'%(MEM-1))
F_=lambda s:re.sub(r'\b(oven|end|open_down|link|road|slow|near|ways\d+|new_\w+)\(',r'F.\1(',s)
P2=[F_(p) for p in P]; C2=[F_(c) for c in C]
S=S.replace('+l','+l')
for k in range(N): S+='def tile%d() -> B.Tile:\n  %s\n\n'%(k,tiles[k])
for k in range(N): S+='def near%d() -> {B.near(F.site(), 0n, tile%d()) == F.ways%d() : +List<B.Way>}:\n  {==}\n\n'%(k,k,k)
L='B.Luck{o, u}'
P2=[p.replace('F.near(l, ','F.near(%s, '%L) for p in P2]; C2=[c.replace('(l, ','(%s, '%L) for c in C2]
for k in range(N):
    p=P2[k]; fo='B.four(F.ways%d())'%k
    S+='def part%d(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {part(tile%d(), %dn, t, o, F.ways%d()) == %s : B.Part}:\n'%(k,k,k,k,p)
    if fo in p: S+='  %%Lu.sides_same(B.row_at(o, %dn), F.ways%d(), {==}) : {part(tile%d(), %dn, t, o, F.ways%d()) == %s : B.Part}\n  {==}\n\n'%(k,k,k,k,k,p.replace(fo,'_'))
    elif 'oven' in p: S+='  match t:\n    case M.Float{}:\n      {==}\n    case M.Nominal{}:\n      {==}\n\n'
    else: S+='  {==}\n\n'
ts=lambda k:'['+', '.join('tile%d()'%j for j in range(k,N))+']'
for k in range(N): S+='def tiles%d() -> +List<B.Tile>:\n  %s\n\n'%(k,ts(k))
S+='def tiles%d() -> +List<B.Tile>:\n  []\n\n'%N
for k in range(N,-1,-1):
    S+='def ps%d(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Part>:\n  %s\n\n'%(k,'[]' if k==N else '%s <> ps%d(t, o, u)'%(P2[k],k+1))
    S+='def cs%d(+o: +List<B.Row>, +u: +List<B.Row>) -> +List<B.Cell>:\n  %s\n\n'%(k,'[]' if k==N else '%s <> cs%d(o, u)'%(C2[k],k+1))
S+='def parts%d(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles%d(), %dn, F.site(), t, on(), o) == ps%d(t, o, u) : +List<B.Part>}:\n  {==}\n\n'%(N,N,N,N)
for k in range(N-1,-1,-1):
    S+='def parts%d(+t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>) -> {B.parts(tiles%d(), %dn, F.site(), t, on(), o) == ps%d(t, o, u) : +List<B.Part>}:\n  grown(tile%d(), tiles%d(), %dn, t, o, F.ways%d(), %s, ps%d(t, o, u), near%d(), part%d(t, o, u), parts%d(t, o, u))\n\n'%(k,k,k,k,k,k+1,k,k,P2[k],k+1,k,k,k+1)
S+='''def cell_on(+c: B.Cell, +d: B.Cell, +xs: +List<B.Cell>, +ys: +List<B.Cell>, +h: {c == d : B.Cell}, +r: {xs == ys : +List<B.Cell>}) -> {c <> xs == d <> ys : +List<B.Cell>}:
  %h : {c <> xs == _ <> ys : +List<B.Cell>}
  %r : {c <> xs == c <> _ : +List<B.Cell>}
  {==}

def new_at(+x: B.Tile, +k: Nat, +o: +List<B.Row>, +u: +List<B.Row>, +ws: +List<B.Way>) -> B.Cell:
  B.fresh(B.block_of(x), B.rot_of(x), B.permute(B.row_at(o, k), ws), B.row_at(u, k))

def cell_near(+x: B.Tile, +k: Nat, +o: +List<B.Row>, +u: +List<B.Row>, +ws: +List<B.Way>, +d: B.Cell, +n: {B.near(F.site(), 0n, x) == ws : +List<B.Way>},
  +h: {new_at(x, k, o, u, ws) == d : B.Cell}) -> {new_at(x, k, o, u, B.near(F.site(), 0n, x)) == d : B.Cell}:
  %Equal.sym(+List<B.Way>, B.near(F.site(), 0n, x), ws, n) : {new_at(x, k, o, u, _) == d : B.Cell}
  h

'''
S+='def cells%d(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles%d(), %dn, F.site(), o, u) == cs%d(o, u) : +List<B.Cell>}:\n  {==}\n\n'%(N,N,N,N)
for k in range(N-1,-1,-1):
    S+='def cells%d(+o: +List<B.Row>, +u: +List<B.Row>) -> {B.cells(tiles%d(), %dn, F.site(), o, u) == cs%d(o, u) : +List<B.Cell>}:\n  cell_on(new_at(tile%d(), %dn, o, u, B.near(F.site(), 0n, tile%d())), %s, B.cells(tiles%d(), %dn, F.site(), o, u), cs%d(o, u),\n    cell_near(tile%d(), %dn, o, u, F.ways%d(), %s, near%d(), {==}), cells%d(o, u))\n\n'%(k,k,k,k,k,k,k,C2[k],k+1,k+1,k+1,k,k,k,C2[k],k,k+1)
tl=src[src.index("S+='''# ---- All of it ----")+6:]; tl=tl[:tl.index("'''.replace('CELLS'")]
tl=fix(tl).replace('F.new_state()','F.new_state(LUCK)').replace('parts0(t, o)','parts0(t, o, u)').replace('CELLS','F.new_cells(LUCK)').replace('[0n, 1n, 2n, 3n, 4n, 5n, 8n, 9n, 11n, 12n, 13n, 14n, 15n, 16n]','F.new_order()')
tl=tl.replace('LUCK',L).replace('R.per_tick(s)), F.new_state(%s)} : B.Live}'%L,'R.per_tick(s)), F.new_state(l)} : B.Live}').replace('for l: B.Luck','for +l: B.Luck')
S+=tl
S=S.replace('import ./Rate.bend as R\n','import ./PhaseEnd.bend as En\nimport ./Rate.bend as R\n',1)
open(R+'model/SixStart.bend','w').write(S)
