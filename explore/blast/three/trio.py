#!/usr/bin/env python3
"""After explore/metaglass/three of claude/bend2-metaglass e94cdde3, which has it for kilns. Writes model/BlastTrio.bend: the 6x3 with three blast mixers as a short machine of the general model, step for step.
The way there is that of model/TwoRuns.bend; new are the two gates in a row, the third kiln and the second outlet."""
import itertools, os, re, sys
HERE=os.path.dirname(os.path.abspath(__file__)); ROOT=os.environ.get('ROOT') or os.path.abspath(os.path.join(HERE,'..','..','..'))
D={'E':'Game.East{}','N':'Game.North{}','W':'Game.West{}','S':'Game.South{}'}
K='Rs.blast_mixer()'
out=[]
def emit(s): out.append(s.strip('\n')+'\n')
HEAD='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./BlastPair.bend as Q
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./TwoRuns.bend as Two

# The 6x3 print with three blast mixers (tests/fixtures/banks/blast/k3-6x3-fast.json) as
# a short machine: a tick of GenBlocks on it is a tick of the short one (step_eq), for
# every luck, timing, supply and update order. Written by explore/blast/three/trio.py.
#
#     1 N . . 2 .     A, B, C  blast mixers
#     A A B B C C     O  overflow gate, S  sorter set to pyratite: pyratite comes up into O, spore pods into S
#     A A O S C C     1  conveyor for A, 2  titanium conveyor for B and C, both to the north
#         p s         N  power node
#
# Pyratite goes to B, and to A and C in turn when B is full. Spore pods go to C and to O in turn, and
# from O to A, or to B when A is full. The blocks have these numbers: A 0, B 1, C 2, the
# outlets 3 and 4, O 5, S 6, the node 7, the belts outside 8 (spore pods) and 9 (pyratite), behind
# them 10 and 11, and the sinks 12 and 13.
'''
# ---- the plant ----
NEAR={0:[(1,'E'),(3,'N'),(5,'E'),(7,'N')],1:[(0,'W'),(2,'E'),(4,'E'),(5,'S'),(6,'S'),(7,'W')],2:[(1,'W'),(4,'N'),(6,'W')]}
OUT={0:(3,'N'),1:(4,'E'),2:(4,'N')}
code={i:{w:(0 if w==OUT[i] else 1+[x for x in NEAR[i] if x!=OUT[i]].index(w)) for w in NEAR[i]} for i in NEAR}
BASE={i:'['+', '.join('%dn'%code[i][w] for w in NEAR[i])+']' for i in NEAR}
RING={3:[(0,'S'),(7,'E'),(12,'N')],4:[(1,'W'),(2,'S'),(13,'N')],5:[(0,'W'),(1,'N'),(6,'E'),(9,'S')],6:[(1,'N'),(2,'E'),(5,'W'),(8,'S')],
 8:[(6,'N'),(9,'W'),(10,'S')],9:[(5,'N'),(8,'E'),(11,'S')],10:[(8,'N'),(11,'W')],11:[(9,'N'),(10,'E')]}
L=lambda r:'['+', '.join('B.Way{%dn, %s}'%(i,D[d]) for i,d in r)+']'
KS=[3,4,5,6,8,9,10,11]
PM=lambda k:'B.four(B.permute(B.row_at(o, %dn), %s))'%(k,L(RING[k])); FX=lambda k:'B.four(%s)'%L(RING[k])
KA=['ka','kb','kc']
def fourt(k):
    m={d:i for i,d in RING[k]}; return 'B.Four{'+', '.join('Some{%dn}'%m[d] if d in m else 'None{}' for d in 'ENWS')+'}'
ways=''
for i in NEAR:
    inv={c:w for w,c in code[i].items()}; n=len(inv)
    ways+='    case %s:\n      match c:\n'%('%dn'%i if i<2 else '_')
    for c in range(n): 
        pat='%dn'%c if c<n-1 else '_'
        ways+='        case %s:\n          B.Way{%dn, %s}\n'%(pat,inv[c][0],D[inv[c][1]])
emit(f'''
def tile(b: G.Block, x: Nat, y: Nat, d: Game.Rot) -> G.Tile:
  G.Tile{{b, x, y, d, None{{}}, None{{}}, []}}

def three_fed(+lead: R.Rate, +sand: R.Rate) -> G.Design:
  G.Design{{G.Layout{{6n, 3n, [
      tile(G.Factory{{{K}}}, 0n, 0n, Game.East{{}}),
      tile(G.Factory{{{K}}}, 2n, 1n, Game.East{{}}),
      tile(G.Factory{{{K}}}, 4n, 0n, Game.East{{}}),
      tile(G.Conveyor{{}}, 0n, 2n, Game.North{{}}),
      tile(G.Titanium{{}}, 4n, 2n, Game.North{{}}),
      tile(G.Overflow{{}}, 2n, 0n, Game.East{{}}),
      G.Tile{{G.Sorter{{}}, 3n, 0n, Game.East{{}}, Some{{2n}}, None{{}}, []}},
      G.Tile{{G.Node{{}}, 1n, 2n, Game.East{{}}, None{{}}, None{{}}, [Game.Link{{4n, 0n}}]}}]}},
    [G.Inlet{{3n, 0n, Game.South{{}}, 0n, lead}},
     G.Inlet{{2n, 0n, Game.South{{}}, 2n, sand}}],
    [P.Outlet{{0n, 2n, Game.North{{}}}}, P.Outlet{{4n, 2n, Game.North{{}}}}],
    [Game.Link{{1n, 2n}}]}}

# The site: the print, 4 up and 4 right of the layout's origin, and what stands outside.
def places() -> +List<G.Tile>:
  [tile(G.Factory{{{K}}}, 4n, 4n, Game.East{{}}), tile(G.Factory{{{K}}}, 6n, 5n, Game.East{{}}), tile(G.Factory{{{K}}}, 8n, 4n, Game.East{{}}),
   tile(G.Conveyor{{}}, 4n, 6n, Game.North{{}}), tile(G.Titanium{{}}, 8n, 6n, Game.North{{}}), tile(G.Overflow{{}}, 6n, 4n, Game.East{{}}),
   G.Tile{{G.Sorter{{}}, 7n, 4n, Game.East{{}}, Some{{2n}}, None{{}}, []}}, G.Tile{{G.Node{{}}, 5n, 6n, Game.East{{}}, None{{}}, None{{}}, [Game.Link{{8n, 4n}}]}},
   tile(G.Titanium{{}}, 7n, 3n, Game.North{{}}), tile(G.Titanium{{}}, 6n, 3n, Game.North{{}}), tile(G.Conveyor{{}}, 7n, 2n, Game.North{{}}),
   tile(G.Conveyor{{}}, 6n, 2n, Game.North{{}}), tile(G.Void{{}}, 4n, 7n, Game.North{{}}), tile(G.Void{{}}, 8n, 7n, Game.North{{}})]

def feeds2(r1: R.Rate, r2: R.Rate) -> +List<G.Feed>:
  [G.Feed{{Some{{8n}}, Game.North{{}}, 10n, 0n, r1}}, G.Feed{{Some{{9n}}, Game.North{{}}, 11n, 2n, r2}}]

# ---- A mixer's neighbours, by names ----

# Neighbour c of mixer k: 0 is its outlet belt, the only one that takes blast compound.
def way_at(k: Nat, c: Nat) -> B.Way:
  match k:
{ways}
def ways_of(+k: Nat, cs: +List<Nat>) -> +List<B.Way>:
  match cs:
    case Nil{{}}:
      Nil{{}}
    case Con{{c, r}}:
      way_at(k, c) <> ways_of(k, r)

def nth_n(cs: +List<Nat>, n: Nat) -> Maybe<&2, Nat>:
  match cs:
    case Nil{{}}:
      None{{}}
    case Con{{h, Nil{{}}}}:
      Some{{h}}
    case Con{{h, t}}:
      match n:
        case 0n:
          Some{{h}}
        case 1n+p:
          nth_n(t, p)

def drop_n(cs: +List<Nat>, n: Nat) -> +List<Nat>:
  match cs:
    case Nil{{}}:
      Nil{{}}
    case Con{{h, Nil{{}}}}:
      Nil{{}}
    case Con{{h, t}}:
      match n:
        case 0n:
          t
        case 1n+p:
          h <> drop_n(t, p)

def cons_n(w: Maybe<&2, Nat>, cs: +List<Nat>) -> +List<Nat>:
  match w:
    case None{{}}:
      cs
    case Some{{x}}:
      x <> cs

def perm(codes: +List<Nat>, +cs: +List<Nat>) -> +List<Nat>:
  match codes:
    case Nil{{}}:
      cs
    case Con{{+c, r}}:
      cons_n(nth_n(cs, c), perm(r, drop_n(cs, c)))

def mway(+k: Nat, w: Maybe<&2, Nat>) -> Maybe<&2, B.Way>:
  match w:
    case None{{}}:
      None{{}}
    case Some{{c}}:
      Some{{way_at(k, c)}}

def nth_ways(r: +List<Nat>, n: Nat, +k: Nat, +c: Nat) -> {{B.nth(ways_of(k, c <> r), n) == mway(k, nth_n(c <> r, n)) : Maybe<&2, B.Way>}}:
  match r:
    case Nil{{}}:
      {{==}}
    case Con{{c2, r2}}:
      match n:
        case 0n:
          {{==}}
        case 1n+p:
          nth_ways(r2, p, k, c2)

def drop_ways(r: +List<Nat>, n: Nat, +k: Nat, +c: Nat) -> {{B.drop(ways_of(k, c <> r), n) == ways_of(k, drop_n(c <> r, n)) : +List<B.Way>}}:
  match r:
    case Nil{{}}:
      {{==}}
    case Con{{+c2, +r2}}:
      match n:
        case 0n:
          {{==}}
        case 1n+(+p):
          %Equal.sym(+List<B.Way>, B.drop(ways_of(k, c2 <> r2), p), ways_of(k, drop_n(c2 <> r2, p)), drop_ways(r2, p, k, c2)) :
            {{way_at(k, c) <> _ == way_at(k, c) <> ways_of(k, drop_n(c2 <> r2, p)) : +List<B.Way>}}
          {{==}}

def cons_ways(x: Maybe<&2, Nat>, +k: Nat, +ys: +List<Nat>) -> {{B.cons_way(mway(k, x), ways_of(k, ys)) == ways_of(k, cons_n(x, ys)) : +List<B.Way>}}:
  match x:
    case None{{}}:
      {{==}}
    case Some{{c}}:
      {{==}}

# permute on a mixer's neighbours is perm on their names.
def perm_ways(cs: +List<Nat>, +k: Nat, ks: +List<Nat>) -> {{B.permute(cs, ways_of(k, ks)) == ways_of(k, perm(cs, ks)) : +List<B.Way>}}:
  match cs:
    case Nil{{}}:
      {{==}}
    case Con{{+c, +r}}:
      match ks:
        case Nil{{}}:
          perm_ways(r, k, Nil{{}})
        case Con{{+h, +t}}:
          %Equal.sym(Maybe<&2, B.Way>, B.nth(ways_of(k, h <> t), c), mway(k, nth_n(h <> t, c)), nth_ways(t, c, k, h)) :
            {{B.cons_way(_, B.permute(r, B.drop(ways_of(k, h <> t), c))) == ways_of(k, cons_n(nth_n(h <> t, c), perm(r, drop_n(h <> t, c)))) : +List<B.Way>}}
          %Equal.sym(+List<B.Way>, B.drop(ways_of(k, h <> t), c), ways_of(k, drop_n(h <> t, c)), drop_ways(t, c, k, h)) :
            {{B.cons_way(mway(k, nth_n(h <> t, c)), B.permute(r, _)) == ways_of(k, cons_n(nth_n(h <> t, c), perm(r, drop_n(h <> t, c)))) : +List<B.Way>}}
          %Equal.sym(+List<B.Way>, B.permute(r, ways_of(k, drop_n(h <> t, c))), ways_of(k, perm(r, drop_n(h <> t, c))), perm_ways(r, k, drop_n(h <> t, c))) :
            {{B.cons_way(mway(k, nth_n(h <> t, c)), _) == ways_of(k, cons_n(nth_n(h <> t, c), perm(r, drop_n(h <> t, c)))) : +List<B.Way>}}
          cons_ways(nth_n(h <> t, c), k, perm(r, drop_n(h <> t, c)))

# ---- The blocks ----

# What stays fixed: the craft clock's gain and full mark, and the order in which each mixer sees its neighbours.
type Gear is Data:
  Gear{{g: U32, fu: U32, ka: +List<Nat>, kb: +List<Nat>, kc: +List<Nat>}}

def fast() -> U32:
  43003360

def slow() -> U32:
  18790482

def track(+s: U32, to: Nat, al: Bool) -> G.Part:
  G.Track{{s, False{{}}, Game.North{{}}, Some{{to}}, al}}

def near_o() -> B.Four:
  {fourt(5)}

def near_s() -> B.Four:
  {fourt(6)}

def gain(e: Gear) -> U32:
  match e:
    case Gear{{g, fu, ka, kb, kc}}:
      g

def mark(e: Gear) -> U32:
  match e:
    case Gear{{g, fu, ka, kb, kc}}:
      fu

def nest_a(e: Gear) -> +List<Nat>:
  match e:
    case Gear{{g, fu, ka, kb, kc}}:
      ka

def nest_b(e: Gear) -> +List<Nat>:
  match e:
    case Gear{{g, fu, ka, kb, kc}}:
      kb

def nest_c(e: Gear) -> +List<Nat>:
  match e:
    case Gear{{g, fu, ka, kb, kc}}:
      kc

def oven_at(+e: Gear, near: +List<B.Way>) -> G.Part:
  G.Oven{{True{{}}, True{{}}, gain(e), mark(e), near}}

def parts(+e: Gear) -> +List<G.Part>:
  [oven_at(e, ways_of(0n, nest_a(e))), oven_at(e, ways_of(1n, nest_b(e))), oven_at(e, ways_of(2n, nest_c(e))),
   track(18790482, 12n, False{{}}), track(43003360, 13n, False{{}}), G.Gate{{B.Over{{}}, None{{}}, near_o()}}, G.Gate{{B.Sort{{}}, Some{{2n}}, near_s()}}, G.Fixed{{}},
   track(43003360, 6n, False{{}}), track(43003360, 5n, False{{}}), track(18790482, 8n, True{{}}), track(18790482, 9n, True{{}}), G.Sink{{1n}}, G.Sink{{1n}}]

def gear(t: M.Timing, l: B.Luck) -> Gear:
  match t l:
    case M.Float{{}} B.Luck{{+o, u}}:
      Gear{{13421773, 1073741824, perm(B.row_at(o, 0n), {BASE[0]}), perm(B.row_at(o, 1n), {BASE[1]}), perm(B.row_at(o, 2n), {BASE[2]})}}
    case M.Nominal{{}} B.Luck{{+o, u}}:
      Gear{{1, 80, perm(B.row_at(o, 0n), {BASE[0]}), perm(B.row_at(o, 1n), {BASE[1]}), perm(B.row_at(o, 2n), {BASE[2]})}}

def belt(speed: U32, x: B.Four) -> G.Part:
  G.track(speed, False{{}}, Game.North{{}}, B.pick4(x, Game.North{{}}), places())

def raw(v1: G.Part, v2: G.Part, v3: G.Part, {', '.join('x%d: B.Four'%k for k in KS)}, fs: +List<G.Feed>) -> G.Plant:
  G.Plant{{[v1, v2, v3, belt(18790482, x3), belt(43003360, x4), G.Gate{{B.Over{{}}, None{{}}, x5}}, G.Gate{{B.Sort{{}}, Some{{2n}}, x6}}, G.Fixed{{}},
    belt(43003360, x8), belt(43003360, x9), belt(18790482, x10), belt(18790482, x11), G.Sink{{1n}}, G.Sink{{1n}}], fs, 0n}}

def ovens_same(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +r1: R.Rate, +r2: R.Rate) ->
    {{raw(G.oven(t, {K}, True{{}}, ways_of(0n, perm(B.row_at(o, 0n), {BASE[0]}))), G.oven(t, {K}, True{{}}, ways_of(1n, perm(B.row_at(o, 1n), {BASE[1]}))),
      G.oven(t, {K}, True{{}}, ways_of(2n, perm(B.row_at(o, 2n), {BASE[2]}))), {', '.join(FX(k) for k in KS)}, feeds2(r1, r2)) ==
     G.Plant{{parts(gear(t, B.Luck{{o, u}})), feeds2(r1, r2), 0n}} : G.Plant}}:
  match t:
    case M.Float{{}}:
      {{==}}
    case M.Nominal{{}}:
      {{==}}
''')
NB=lambda i:'B.permute(B.row_at(o, %dn), %s)'%(i,L(NEAR[i])); NW=lambda i:'ways_of(%dn, perm(B.row_at(o, %dn), %s))'%(i,i,BASE[i])
FS='feeds2(R.per_tick(c), R.per_tick(s))'; GO='G.Plant{parts(gear(t, B.Luck{o, u})), %s, 0n}'%FS
ov=lambda x:'G.oven(t, %s, True{}, %s)'%(K,x)
s=f'''
# compile, for every timing, luck and supply.
def compiled(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) ->
    {{G.compile(G.Job{{Rs.blast_compound(), three_fed(c, s), t, l}}) == G.Plant{{parts(gear(t, l)), {FS}, 0n}} : G.Plant}}:
  match l:
    case B.Luck{{+o, +u}}:
'''
for n,k in enumerate(KS):
    args=[FX(j) for j in KS[:n]]+['_']+[PM(j) for j in KS[n+1:]]
    s+=f'''      %Equal.sym(B.Four, {PM(k)}, {FX(k)}, Lu.sides_same(B.row_at(o, {k}n), {L(RING[k])}, {{==}})) :
        {{raw({', '.join(ov(NB(i)) for i in range(3))}, {', '.join(args)}, {FS}) == {GO} : G.Plant}}
'''
A_=', '.join(FX(j) for j in KS)
for i in range(3):
    a=[ov(NW(j)) for j in range(i)]+[ov('_')]+[ov(NB(j)) for j in range(i+1,3)]
    s+=f'''      %Equal.sym(+List<B.Way>, {NB(i)}, {NW(i)}, perm_ways(B.row_at(o, {i}n), {i}n, {BASE[i]})) :
        {{raw({', '.join(a)}, {A_}, {FS}) == {GO} : G.Plant}}
'''
emit(s+'      ovens_same(t, o, u, R.per_tick(c), R.per_tick(s))\n')
for f in ('trio_state','trio_supply','trio_kiln','trio_sell','trio_loop'):
    p=os.path.join(HERE,f+'.py')
    if os.path.exists(p) and (len(sys.argv)<2 or sys.argv[1]>=f): exec(open(p).read())
text=HEAD+'\n'+'\n'.join(out)
open(os.path.join(ROOT,'model','BlastTrio.bend'),'w').write(text.rstrip()+'\n'); print(len(text.split('\n')),'lines')
