#!/usr/bin/env python3
"""Writes model/TwoRuns.bend: head.bend (by hand), the generated short machine, then tail.bend
(by hand, if there). Run from anywhere: python3 explore/two/gen.py [OUTPUT]"""
import itertools, os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__))
R={'E':'Game.East{}','N':'Game.North{}','W':'Game.West{}','S':'Game.South{}'}
rings={2:[(0,'S'),(3,'E'),(4,'N'),(6,'W')],3:[(0,'S'),(2,'W'),(5,'N'),(10,'E')],4:[(1,'N'),(2,'S'),(5,'E'),(7,'W')],
 6:[(2,'E'),(7,'N'),(8,'W')],7:[(4,'E'),(6,'S'),(9,'W')],8:[(6,'E'),(9,'N')],9:[(7,'E'),(8,'S')]}
L=lambda k:'['+', '.join('way(%dn, %s)'%(i,R[d]) for i,d in rings[k])+']'
ks=[2,3,4,6,7,8,9]
PM=lambda k:'B.four(B.permute(B.row_at(o, %dn), %s))'%(k,L(k)); FX=lambda k:'B.four(%s)'%L(k)
O1='B.permute(B.row_at(o, 0n), [way(2n, Game.North{}), way(3n, Game.North{})])'
O2='B.permute(B.row_at(o, 1n), [way(4n, Game.South{}), way(5n, Game.South{})])'
P1='pair(turned(B.row_at(o, 0n)), way(2n, Game.North{}), way(3n, Game.North{}))'
P2='pair(turned(B.row_at(o, 1n)), way(4n, Game.South{}), way(5n, Game.South{}))'
out='''
# ---- The plant ----

def way(to: Nat, d: Game.Rot) -> B.Way:
  B.Way{to, d}

def outside(b: B.Block, x: Nat, y: Nat) -> B.Tile:
  B.Tile{b, x, y, Game.East{}, None{}, None{}, []}

def places() -> +List<B.Tile>:
  [outside(B.Smelter{}, 4n, 4n), outside(B.Smelter{}, 4n, 8n),
   B.Tile{B.Sorter{}, 4n, 6n, Game.East{}, Some{M.Sand{}}, None{}, []}, outside(B.Conveyor{}, 5n, 6n),
   B.Tile{B.Inverted{}, 4n, 7n, Game.East{}, Some{M.Sand{}}, None{}, []},
   B.Tile{B.Node{}, 5n, 7n, Game.East{}, None{}, None{}, [Game.Link{4n, 4n}]},
   outside(B.Titanium{}, 3n, 6n), outside(B.Titanium{}, 3n, 7n), outside(B.Conveyor{}, 2n, 6n),
   outside(B.Conveyor{}, 2n, 7n), outside(B.Void{}, 6n, 6n)]

def feeds2(r1: R.Rate, r2: R.Rate) -> +List<B.Feed>:
  [B.Feed{Some{6n}, Game.East{}, 8n, M.Coal{}, r1}, B.Feed{Some{7n}, Game.East{}, 9n, M.Sand{}, r2}]

def belt(speed: U32, x: B.Four) -> B.Part:
  B.track(speed, False{}, Game.East{}, B.pick4(x, Game.East{}), places())

def raw(v1: B.Part, v2: B.Part, x2: B.Four, x3: B.Four, x4: B.Four, x6: B.Four, x7: B.Four, x8: B.Four, x9: B.Four,
  fs: +List<B.Feed>) -> B.Plant:
  B.Plant{[v1, v2, B.Gate{B.Sort{}, Some{M.Sand{}}, x2}, belt(18790482, x3), B.Gate{B.Invert{}, Some{M.Sand{}}, x4}, B.Fixed{},
    belt(43003360, x6), belt(43003360, x7), belt(18790482, x8), belt(18790482, x9), B.Sink{}], fs}

# g, fu: a craft's gain per tick and its full mark. e1, e2: whether S1 and S2
# see their two neighbours in the other order.
def near1(e: Bool) -> +List<B.Way>:
  pair(e, way(2n, Game.North{}), way(3n, Game.North{}))

def near2(e: Bool) -> +List<B.Way>:
  pair(e, way(4n, Game.South{}), way(5n, Game.South{}))

def parts(+g: U32, +fu: U32, e1: Bool, e2: Bool) -> +List<B.Part>:
  [B.Oven{True{}, g, fu, near1(e1)}, B.Oven{True{}, g, fu, near2(e2)},
   B.Gate{B.Sort{}, Some{M.Sand{}}, B.Four{Some{3n}, Some{4n}, Some{6n}, Some{0n}}},
   B.Track{18790482, False{}, Game.East{}, Some{10n}, False{}},
   B.Gate{B.Invert{}, Some{M.Sand{}}, B.Four{Some{5n}, Some{1n}, Some{7n}, Some{2n}}}, B.Fixed{},
   B.Track{43003360, False{}, Game.East{}, Some{2n}, False{}}, B.Track{43003360, False{}, Game.East{}, Some{4n}, False{}},
   B.Track{18790482, False{}, Game.East{}, Some{6n}, True{}}, B.Track{18790482, False{}, Game.East{}, Some{7n}, True{}},
   B.Sink{}]

def gain_of(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      13421773
    case M.Nominal{}:
      1

def full_of(t: M.Timing) -> U32:
  match t:
    case M.Float{}:
      M.one()
    case M.Nominal{}:
      40

def turn1(l: B.Luck) -> Bool:
  match l:
    case B.Luck{o, u}:
      turned(B.row_at(o, 0n))

def turn2(l: B.Luck) -> Bool:
  match l:
    case B.Luck{o, u}:
      turned(B.row_at(o, 1n))

def ovens_same(t: M.Timing, e: Bool, +f: Bool, +r1: R.Rate, +r2: R.Rate) ->
    {raw(B.oven(t, True{}, near1(e)), B.oven(t, True{}, near2(f)), %s, feeds2(r1, r2)) ==
     B.Plant{parts(gain_of(t), full_of(t), e, f), feeds2(r1, r2)} : B.Plant}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

# compile, for every timing, luck and supply.
def compiled(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) ->
    {B.compile(B.Job{two_fed(c, s), t, l}) ==
     B.Plant{parts(gain_of(t), full_of(t), turn1(l), turn2(l)), feeds2(R.per_tick(c), R.per_tick(s))} : B.Plant}:
  match l:
    case B.Luck{+o, u}:
''' % ', '.join(FX(k) for k in ks)
G='B.Plant{parts(gain_of(t), full_of(t), turned(B.row_at(o, 0n)), turned(B.row_at(o, 1n))), feeds2(R.per_tick(c), R.per_tick(s))}'
for n,k in enumerate(ks):
    args=[FX(j) for j in ks[:n]]+['_']+[PM(j) for j in ks[n+1:]]
    out+=f'''      %Equal.sym(B.Four, {PM(k)}, {FX(k)}, sides_same(B.row_at(o, {k}n), {L(k)}, {{==}})) :
        {{raw(B.oven(t, True{{}}, {O1}), B.oven(t, True{{}}, {O2}), {', '.join(args)}, feeds2(R.per_tick(c), R.per_tick(s))) == {G} : B.Plant}}
'''
A=', '.join(FX(j) for j in ks)
out+=f'''      %Equal.sym(+List<B.Way>, {O1}, {P1}, permute_two(B.row_at(o, 0n), way(2n, Game.North{{}}), way(3n, Game.North{{}}))) :
        {{raw(B.oven(t, True{{}}, _), B.oven(t, True{{}}, {O2}), {A}, feeds2(R.per_tick(c), R.per_tick(s))) == {G} : B.Plant}}
      %Equal.sym(+List<B.Way>, {O2}, {P2}, permute_two(B.row_at(o, 1n), way(4n, Game.South{{}}), way(5n, Game.South{{}}))) :
        {{raw(B.oven(t, True{{}}, {P1}), B.oven(t, True{{}}, _), {A}, feeds2(R.per_tick(c), R.per_tick(s))) == {G} : B.Plant}}
      ovens_same(t, turned(B.row_at(o, 0n)), turned(B.row_at(o, 1n)), R.per_tick(c), R.per_tick(s))
'''
PLANT=out
out=[]
def emit(s): out.append(s.strip('\n')+'\n')
FL=['a1','a2','f','s1','s2','h','m1','p1','t1','m2','p2','t2','bo','lo','no','bc','lc','nc','bs','ls','ns','n8','n9']
TY={k:'Nat' for k in FL}; TY.update(f='Bool',h='Bool',p1='U32',p2='U32',lo='U32',lc='U32',ls='U32',bo='Pos',bc='Pos',bs='Pos')
ZF=['kc','ks']+FL[6:]
def Z(**k):
    v=lambda f:k.get(f,f)
    kc=k.get('kc','Sk{%s, %s, %s}'%(v('a1'),v('a2'),v('f'))); ks=k.get('ks','Sk{%s, %s, %s}'%(v('s1'),v('s2'),v('h')))
    return 'Z{'+', '.join([kc,ks]+[v(f) for f in FL[6:]])+'}'
def zp(*skip): return ', '.join('+%s: %s'%(f,TY[f]) for f in FL if f not in skip)
def za(*skip,**k): return ', '.join(k.get(f,f) for f in FL if f not in skip)
def zpat(): return 'Z{Sk{+a1, +a2, +f}, Sk{+s1, +s2, +h}, '+', '.join('+'+f for f in FL[6:])+'}'
ENV='+g: U32, +fu: U32, +e1: Bool, +e2: Bool, +t: B.Tick'; ENVA='g, fu, e1, e2, t'
WP='+done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool'; WA='done, todo, sold, lost'
PK='parts(g, fu, e1, e2)'
def W(z=None,done='done',todo='todo',sold='sold',lost='lost'): return 'work(%s, %s, %s, %s, %s)'%(z or Z(),done,todo,sold,lost)
emit('''
# ---- The state, in short ----

# The items of a belt are of one kind, so their positions say all, front first.
type Pos is Data:
  P0{}
  P1{p: U32}
  P2{p: U32, q: U32}
  P3{p: U32, q: U32, r: U32}

def load(+i: M.Item, b: Pos) -> M.Load:
  match b:
    case P0{}:
      M.Empty{}
    case P1{p}:
      M.One{i, p}
    case P2{p, q}:
      M.Two{i, p, i, q}
    case P3{p, q, r}:
      M.Three{i, p, i, q, i, r}

# What S1 and S2 hold of an item, and whether its gate serves S2 next.
type Sk is Data:
  Sk{x: Nat, y: Nat, f: Bool}

# kc, ks: coal and sand. m, p, t: a smelter's silicon, progress and where its
# next search of the neighbours starts. b, l, n: items, lowest position and
# idle ticks of the outlet belt (o), the coal belt (c) and the sand belt (s).
# n8, n9: idle ticks of the two empty belts the supply stands on.
type Z is Data:
  Z{kc: Sk, ks: Sk, m1: Nat, p1: U32, t1: Nat, m2: Nat, p2: U32, t2: Nat, bo: Pos, lo: U32, no: Nat,
    bc: Pos, lc: U32, nc: Nat, bs: Pos, ls: U32, ns: Nat, n8: Nat, n9: Nat}

def flips(f: Bool) -> B.Cell:
  B.Flips{f, False{}, False{}, False{}}

def cells(z: Z) -> +List<B.Cell>:
  match z:
    case Z{Sk{a1, a2, f}, Sk{s1, s2, h}, m1, p1, t1, m2, p2, t2, bo, lo, no, bc, lc, nc, bs, ls, ns, n8, n9}:
      [B.Smelt{a1, s1, m1, p1, t1}, B.Smelt{a2, s2, m2, p2, t2}, flips(f), B.Belt{load(M.Silicon{}, bo), lo, no}, flips(h),
       B.Still{}, B.Belt{load(M.Coal{}, bc), lc, nc}, B.Belt{load(M.Sand{}, bs), ls, ns}, B.Belt{M.Empty{}, M.one(), n8},
       B.Belt{M.Empty{}, M.one(), n9}, B.Still{}]

# The work of a tick: no wrong item has left.
def work(z: Z, done: +List<Nat>, todo: +List<Nat>, sold: Nat, lost: Bool) -> B.Work:
  B.Work{cells(z), done, todo, sold, False{}, lost}

type St is Data:
  St{z: Z, done: +List<Nat>, todo: +List<Nat>, sold: Nat, lost: Bool}

def wk(x: St) -> B.Work:
  match x:
    case St{z, done, todo, sold, lost}:
      work(z, done, todo, sold, lost)

def fast() -> U32:
  43003360

def slow() -> U32:
  18790482

# ---- An item at the end of a supply belt, in short ----

# r1, r2: S1 and S2 have room. With room in both they take turns.
def takes(r1: Bool, r2: Bool, k: Sk) -> Maybe<&2, Sk>:
  match r1 r2 k:
    case True{} True{} Sk{x, y, False{}}:
      Some{Sk{1n+x, y, True{}}}
    case True{} True{} Sk{x, y, True{}}:
      Some{Sk{x, 1n+y, False{}}}
    case True{} False{} Sk{x, y, f}:
      Some{Sk{1n+x, y, f}}
    case False{} True{} Sk{x, y, f}:
      Some{Sk{x, 1n+y, f}}
    case False{} False{} Sk{x, y, f}:
      None{}

def through(+k: Sk) -> Maybe<&2, Sk>:
  match k:
    case Sk{+x, +y, f}:
      takes(Nat.is_lt(x, 10n), Nat.is_lt(y, 10n), Sk{x, y, f})

# ---- A supply belt, in short ----

type Out is Data:
  Out{k: Sk, b: Pos, lo: U32}

def at1(end: Bool, g: Maybe<&2, Sk>, k: Sk, +p: U32) -> Out:
  match end g:
    case True{} Some{j}:
      Out{j, P0{}, M.one()}
    case _ _:
      Out{k, P1{p}, p}

def mv1(+k: Sk, +p: U32) -> Out:
  at1(U32.is_le(M.one(), p), through(k), k, p)

def stay2(k: Sk, +p: U32, +q: U32) -> Out:
  Out{k, P2{p, q}, M.lower(p, q)}

def at2(end: Bool, g: Maybe<&2, Sk>, k: Sk, +p: U32, +q: U32) -> Out:
  match end g:
    case True{} Some{j}:
      mv1(j, M.lead(q, fast(), M.one()))
    case _ _:
      stay2(k, p, M.follow(q, p, fast(), M.one()))

def mv2(+k: Sk, +p: U32, +q: U32) -> Out:
  at2(U32.is_le(M.one(), p), through(k), k, p, q)

def stay3(k: Sk, +p: U32, +q: U32, +r: U32) -> Out:
  Out{k, P3{p, q, r}, M.lower(M.lower(p, q), r)}

def stay3q(k: Sk, +p: U32, +q: U32, +r: U32) -> Out:
  stay3(k, p, q, M.follow(r, q, fast(), M.one()))

def at3(end: Bool, g: Maybe<&2, Sk>, k: Sk, +p: U32, +q: U32, +r: U32) -> Out:
  match end g:
    case True{} Some{j}:
      mv2(j, M.lead(q, fast(), M.one()), r)
    case _ _:
      stay3q(k, p, M.follow(q, p, fast(), M.one()), r)

def mv3(+k: Sk, +p: U32, +q: U32, +r: U32) -> Out:
  at3(U32.is_le(M.one(), p), through(k), k, p, q, r)

# The order after a belt's update: a belt that fell asleep leaves it.
def rest(gone: Bool, z: Z, k: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat, lost: Bool) -> St:
  match gone:
    case True{}:
      St{z, done, M.swap(todo), sold, lost}
    case False{}:
      St{z, k <> done, todo, sold, lost}

def nap(+n: Nat) -> Nat:
  M.doze(Nat.is_lt(n, 60n), n)
''')
# ---- gates and supply belts ----
GT={'c':dict(I=6,G=2,IT='M.Coal{}',x='a1',y='a2',f='f',kk='kc',FN='Some{2n}'),'s':dict(I=7,G=4,IT='M.Sand{}',x='s1',y='s2',f='h',kk='ks',FN='Some{4n}')}
N1='B.Four{Some{3n}, Some{4n}, Some{6n}, Some{0n}}'; N4='B.Four{Some{5n}, Some{1n}, Some{7n}, Some{2n}}'
RT={'E':'Game.East{}','N':'Game.North{}','W':'Game.West{}','S':'Game.South{}'}
def smelt(i,c,plus=False):
    a,s='a%d'%i,'s%d'%i
    if plus: a,s=(('1n+'+a),s) if c=='c' else (a,'1n+'+s)
    return 'B.Smelt{%s, %s, m%d, p%d, t%d}'%(a,s,i,i,i)
for c,g in GT.items():
    I,G,IT,x,y,f,kk=g['I'],g['G'],g['IT'],g['x'],g['y'],g['f'],g['kk']
    FROM='B.From{%dn, True{}, False{}, False{}, False{}, False{}}'%I
    GIVE=lambda w: f'B.give({PK}, t, Some{{{G}n}}, Game.East{{}}, {FROM}, {IT}, {w})'
    GA=lambda j: f'gave{c}({j}, {za(x,y,f)}, {WA})'
    # right = South = S1 ; left = North = S2. direct: the smelter beside this gate; far: through the other gate
    # coal at gate 2: S1 direct, S2 through gate 4 (straight). sand at gate 4: S2 direct, S1 through gate 2 (straight).
    og=4 if c=='c' else 2
    direct=1 if c=='c' else 2
    def acc(i,hole): 
        base=f'B.taken(B.guard({hole}, {smelt(i,c,True)}))'
        d='Game.South{}' if i==1 else 'Game.North{}'
        return base if i==direct else f'B.going(B.or_front(B.Stay{{}}, {base}, {d}))'
    def pick(h1,h2): return f'B.split(Game.South{{}}, {acc(1,h1)}, Game.North{{}}, {acc(2,h2)}, Game.East{{}}, {f})'
    NR=N1 if c=='c' else N4; KIND='B.Sort{}' if c=='c' else 'B.Invert{}'
    OK={'c':'B.Invert{}','s':'B.Sort{}'}[c]
    LE='Nat.is_lt'
    r1,r2=f'Nat.is_lt({x}, 10n)',f'Nat.is_lt({y}, 10n)'
    def sentT(h1,h2): return f'B.sent(B.going({pick(h1,h2)}), {PK}, t, Some{{{G}n}}, Game.East{{}}, {FROM}, {IT}, {W()})'
    def handT(h1,h2): return f'Some{{hand{c}({pick(h1,h2)}, {ENVA}, {W()}, {f})}}'
    emit(f'''
def gave{c}(m: Maybe<&2, Sk>, {zp(x,y,f)}, {WP}) -> Maybe<&2, B.Work>:
  match m:
    case Some{{k}}:
      Some{{{W(Z(**{kk:'k'}))}}}
    case None{{}}:
      None{{}}

# What the gate does with an item once it has picked a side.
def hand{c}(+k: B.Pick, {ENV}, +w: B.Work, +f: Bool) -> B.Work:
  +v = B.flip(Some{{{G}n}}, k, B.Sides{{f, False{{}}, False{{}}, False{{}}}}, w)
  B.hand(2n, {PK}, t, B.target({NR}, k), B.part_at({PK}, B.target({NR}, k)), B.cell_at(B.cells_of(v), B.target({NR}, k)),
    B.heading(k, Game.East{{}}), B.onward(Some{{{G}n}}, {KIND}, {FROM}), {IT}, v)
''')
    # generic leaf for a chosen side i with new flip value nf
    def leaf(i,nf):
        z0=Z(**{f:nf}); w0=W(z0); xi=(x,y)[i-1]
        fin=W(Z(**{f:nf, xi:'1n+'+xi}))
        ri=(r1,r2)[i-1]; ei='er1' if i==1 else 'er2'
        idx=i-1; s=''
        if i!=direct:
            d='Game.South{}' if i==1 else 'Game.North{}'
            onr=N4 if c=='c' else N1
            pk=lambda hole: f'B.or_front(B.Stay{{}}, B.taken(B.guard({hole}, {smelt(i,c,True)})), {d})'
            H=lambda hole: f'far{c}({pk(hole)}, {ENVA}, {w0}, {'h' if c=='c' else 'f'})'
            s+=f'''          %Equal.sym(Bool, {ri}, True{{}}, {ei}) : {{Some{{{H('_')}}} == Some{{{fin}}} : Maybe<&2, B.Work>}}\n'''
        s+=f'''          %Equal.sym(Bool, {ri}, True{{}}, {ei}) : {{Some{{B.stored(B.guard(_, {smelt(i,c,True)}), False{{}}, Some{{{idx}n}}, {w0})}} == Some{{{fin}}} : Maybe<&2, B.Work>}}
          {{==}}\n'''
        return s
    d='Game.South{}' if direct==2 else 'Game.North{}'
    onr=N4 if c=='c' else N1
    emit(f'''
# The second gate hands it straight on.
def far{c}(+k: B.Pick, {ENV}, +w: B.Work, +f: Bool) -> B.Work:
  +v = B.flip(Some{{{og}n}}, k, B.Sides{{f, False{{}}, False{{}}, False{{}}}}, w)
  B.hand(1n, {PK}, t, B.target({onr}, k), B.part_at({PK}, B.target({onr}, k)), B.cell_at(B.cells_of(v), B.target({onr}, k)),
    B.heading(k, {d}), B.onward(Some{{{og}n}}, {OK}, B.onward(Some{{{G}n}}, {KIND}, {FROM})), {IT}, v)
''')
    def two_rounds(b1,b2,goal):
        return f'''      %Equal.sym(Bool, {r1}, {b1}, er1) : {{{sentT('_',r2)} == {goal} : Maybe<&2, B.Work>}}
      %Equal.sym(Bool, {r2}, {b2}, er2) : {{{sentT(b1,'_')} == {goal} : Maybe<&2, B.Work>}}
'''
    def rounds2(b1,b2,goal):
        return f'''      %Equal.sym(Bool, {r1}, {b1}, er1) : {{{handT('_',r2)} == {goal} : Maybe<&2, B.Work>}}
      %Equal.sym(Bool, {r2}, {b2}, er2) : {{{handT(b1,'_')} == {goal} : Maybe<&2, B.Work>}}
'''
    HD=lambda b1,b2: 'def gate%s.%s%s'%(c,b1[0],b2[0])
    body=''
    for b1 in ('True{}','False{}'):
        for b2 in ('True{}','False{}'):
            goal=GA(f'takes({b1}, {b2}, Sk{{{x}, {y}, {f}}})')
            s=f'''
{HD(b1,b2)}({f}: Bool, {zp(f)}, +er1: {{{r1} == {b1} : Bool}}, +er2: {{{r2} == {b2} : Bool}}, {ENV}, {WP}) ->
    {{{GIVE(W())} == {goal} : Maybe<&2, B.Work>}}:
  match {f}:
'''
            for fv in ('False{}','True{}'):
                s+=f'    case {fv}:\n'
                sub=lambda t: t
                ff=f; 
                def inst(txt):   # replace the flip variable by its value
                    import re
                    return re.sub(r'(?<![\w.{])%s(?![\w({:])'%f, fv, txt)
                if b1[0]=='F' and b2[0]=='F':
                    s+=inst(two_rounds(b1,b2,goal))+'      {==}\n'; continue
                i = (1 if fv=='False{}' else 2) if b1==b2 else (1 if b1[0]=='T' else 2)
                nf = ('True{}' if fv=='False{}' else 'False{}') if b1==b2 else fv
                s+=inst(two_rounds(b1,b2,goal))+inst(rounds2(b1,b2,goal))
                s+=leaf(i,nf).replace('          ','      ')
            emit(s)
    emit(f'''
def give{c}.at(r1: Bool, r2: Bool, {zp()}, +er1: {{{r1} == r1 : Bool}}, +er2: {{{r2} == r2 : Bool}}, {ENV}, {WP}) ->
    {{{GIVE(W())} == {GA(f'takes(r1, r2, Sk{{{x}, {y}, {f}}})')} : Maybe<&2, B.Work>}}:
  match r1 r2:
    case True{{}} True{{}}:
      gate{c}.TT({f}, {za(f)}, er1, er2, {ENVA}, {WA})
    case True{{}} False{{}}:
      gate{c}.TF({f}, {za(f)}, er1, er2, {ENVA}, {WA})
    case False{{}} True{{}}:
      gate{c}.FT({f}, {za(f)}, er1, er2, {ENVA}, {WA})
    case False{{}} False{{}}:
      gate{c}.FF({f}, {za(f)}, er1, er2, {ENVA}, {WA})

# The item goes to S1 and S2 in turn, to the one with room, or stays.
def give{c}({zp()}, {ENV}, {WP}) ->
    {{{GIVE(W())} == {GA(f'through(Sk{{{x}, {y}, {f}}})')} : Maybe<&2, B.Work>}}:
  give{c}.at({r1}, {r2}, {za()}, {{==}}, {{==}}, {ENVA}, {WA})

def give{c}.is(m: Maybe<&2, Sk>, {zp()}, e: {{through(Sk{{{x}, {y}, {f}}}) == m : Maybe<&2, Sk>}}, {ENV}, {WP}) ->
    {{{GIVE(W())} == {GA('m')} : Maybe<&2, B.Work>}}:
  %e : {{{GIVE(W())} == {GA('_')} : Maybe<&2, B.Work>}}
  give{c}({za()}, {ENVA}, {WA})
''')
SPD={'c':'fast()','s':'fast()','o':'slow()'}
for c,g in GT.items():
    I,G,IT,x,y,f,kk=g['I'],g['G'],g['IT'],g['x'],g['y'],g['f'],g['kk']
    LANE=f'B.Lane{{{I}n, Some{{{G}n}}, Game.East{{}}}}'
    FROM='B.From{%dn, True{}, False{}, False{}, False{}, False{}}'%I
    GIVE=f'B.give({PK}, t, Some{{{G}n}}, Game.East{{}}, {FROM}, {IT}, {W()})'
    KV=f'Sk{{{x}, {y}, {f}}}'; ga=lambda j: f'gave{c}({j}, {za(x,y,f)}, {WA})'
    b,l,n='b'+c,'l'+c,'n'+c
    MV=lambda o,**k: f'moved{c}({o}, {za(x,y,f,**k)}, {WA})'
    PUT=lambda o: f'put{c}({o}, {za(x,y,f,b,l,n)}, {WA})'
    emit(f'''
# ---- Belt {I} ----

# After its update, before it is put back: the work still holds its old cell.
def moved{c}(o: Out, {zp(x,y,f)}, {WP}) -> B.Moved:
  match o:
    case Out{{k, b, lo}}:
      B.Moved{{B.Belt{{load({IT}, b), lo, 0n}}, {W(Z(**{kk:'k'}))}}}
'''.replace('case Out{k, b, lo}','case Out{k, b, low}').replace('b), lo, 0n}','b), low, 0n}')+f'''
def put{c}(o: Out, {zp(x,y,f,b,l,n)}, {WP}) -> St:
  match o:
    case Out{{k, b, low}}:
      St{{{Z(**{kk:'k', b:'b', l:'low', n:'0n'})}, {I}n <> done, todo, sold, lost}}

def settled{c}(o: Out, {zp(x,y,f)}, {WP}) -> {{B.settle({I}n, {MV('o')}) == wk({PUT('o')}) : B.Work}}:
  match o:
    case Out{{Sk{{x, y, g}}, b, low}}:
      {{==}}
''')
    def level(num,name,go,mk,args,argsP,rec,stay):
        # one belt with num items
        return
    A=lambda k: za(**k)
    # one
    E=f'+er: {{through({KV}) == m : Maybe<&2, Sk>}}'
    items={1:'+p: U32',2:'+p: U32, +q: U32',3:'+p: U32, +q: U32, +r: U32'}
    itemA={1:'p',2:'p, q',3:'p, q, r'}
    GO={1:lambda x_: f'B.one.go({x_}, {IT}, p, {W()})',
        2:lambda x_: f'B.two.go({x_}, {IT}, p, {IT}, q, fast(), M.one(), {PK}, t, {LANE}, {W()})',
        3:lambda x_: f'B.three.go({x_}, {IT}, p, {IT}, q, {IT}, r, fast(), M.one(), {PK}, t, {LANE}, {W()})'}
    MOVE={1:f'B.move1({IT}, p, {PK}, t, {LANE}, {W()})',
        2:f'B.move2({IT}, p, {IT}, q, fast(), M.one(), {PK}, t, {LANE}, {W()})',
        3:f'B.move3({IT}, p, {IT}, q, {IT}, r, fast(), M.one(), {PK}, t, {LANE}, {W()})'}
    for i in (1,2,3):
        nx=za(**{x:'x',y:'y',f:'j'})
        recur={1:'{==}',2:f'move1{c}({nx}, {ENVA}, M.lead(q, fast(), M.one()), {WA})',
               3:f'move2{c}({nx}, {ENVA}, M.lead(q, fast(), M.one()), r, {WA})'}[i]
        emit(f'''
def go{i}{c}(end: Bool, m: Maybe<&2, Sk>, {zp()}, {E}, {ENV}, {items[i]}, {WP}) ->
    {{{GO[i](f'B.exits(end, {PK}, t, {LANE}, {IT}, {W()})')} == {MV(f'at{i}(end, m, {KV}, {itemA[i]})')} : B.Moved}}:
  match end m:
    case False{{}} v:
      {{==}}
    case True{{}} Some{{Sk{{+x, +y, +j}}}}:
      %Equal.sym(Maybe<&2, B.Work>, {GIVE}, {ga('Some{Sk{x, y, j}}')}, give{c}.is(Some{{Sk{{x, y, j}}}}, {za()}, er, {ENVA}, {WA})) :
        {{{GO[i]('_')} == {MV(f'at{i}(True{{}}, Some{{Sk{{x, y, j}}}}, {KV}, {itemA[i]})')} : B.Moved}}
      {recur}
    case True{{}} None{{}}:
      %Equal.sym(Maybe<&2, B.Work>, {GIVE}, {ga('None{}')}, give{c}.is(None{{}}, {za()}, er, {ENVA}, {WA})) :
        {{{GO[i]('_')} == {MV(f'at{i}(True{{}}, None{{}}, {KV}, {itemA[i]})')} : B.Moved}}
      {{==}}

def move{i}{c}({zp()}, {ENV}, {items[i]}, {WP}) -> {{{MOVE[i]} == {MV(f'mv{i}({KV}, {itemA[i]})')} : B.Moved}}:
  go{i}{c}(U32.is_le(M.one(), p), through({KV}), {za()}, {{==}}, {ENVA}, {itemA[i]}, {WA})
''')
    LD='M.lead(p, fast(), M.one())'
    def vc(i):
        pos=itemA[i]; P='P%d{%s}'%(i,pos); moved=pos.replace('p',LD,1)
        zb=W(Z(**{b:P})); mv=f'mv{i}({KV}, {moved})'
        M_={1:f'B.move1({IT}, {LD}, {PK}, t, {LANE}, {zb})',
         2:f'B.move2({IT}, {LD}, {IT}, q, fast(), M.one(), {PK}, t, {LANE}, {zb})',
         3:f'B.move3({IT}, {LD}, {IT}, q, {IT}, r, fast(), M.one(), {PK}, t, {LANE}, {zb})'}[i]
        ppos=', '.join('+'+v for v in pos.split(', '))
        return f'''    case P{i}{{{ppos}}}:
      %Equal.sym(B.Moved, {M_}, {MV(mv,**{b:P})}, move{i}{c}({za(**{b:P})}, {ENVA}, {moved}, {WA})) :
        {{B.settle({I}n, _) == wk({PUT(mv)}) : B.Work}}
      settled{c}({mv}, {za(x,y,f,**{b:P})}, {WA})
'''
    def visc(i):
        pos=itemA[i]; ppos=', '.join('+'+v for v in pos.split(', ')); moved=pos.replace('p',LD,1)
        return f'''        case P{i}{{{ppos}}}:
          {PUT(f'mv{i}({KV}, {moved})')}
'''
    emit(f'''
# The update of belt {I}, in short.
def vis{I}(z: Z, {WP}) -> St:
  match z:
    case {zpat()}:
      match {b}:
        case P0{{}}:
          rest(Nat.is_eq(nap({n}), 60n), {Z(**{b:'P0{}',l:'M.one()',n:'nap(%s)'%n})}, {I}n, {WA})
{visc(1)}{visc(2)}{visc(3)}
def idle{I}(gone: Bool, +d: Nat, {zp(b)}, {WP}) ->
    {{B.requeue(gone, B.Belt{{M.Empty{{}}, M.one(), d}}, {I}n, {W(Z(**{b:'P0{}'}))}) ==
     wk(rest(gone, {Z(**{b:'P0{}',l:'M.one()',n:'d'})}, {I}n, {WA})) : B.Work}}:
  match gone:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def visit{I}({b}: Pos, {zp(b)}, {ENV}, {WP}) ->
    {{B.visit(Some{{B.Belt{{load({IT}, {b}), {l}, {n}}}}}, Some{{B.Track{{43003360, False{{}}, Game.East{{}}, Some{{{G}n}}, False{{}}}}}}, {PK}, t, {I}n, {W()}) ==
     wk(vis{I}({Z()}, {WA})) : B.Work}}:
  match {b}:
    case P0{{}}:
      idle{I}(Nat.is_eq(nap({n}), 60n), nap({n}), {za(b)}, {WA})
{vc(1)}{vc(2)}{vc(3)}''')
# ---- outlet ----
SIL='M.Silicon{}'; LANE='B.Lane{3n, Some{10n}, Game.East{}}'
W3='done, todo, lost'; WP3='+done: +List<Nat>, +todo: +List<Nat>, +lost: Bool'
emit('''
# ---- The outlet belt, in short: every item that reaches its end is sold ----

# x: silicon sold.
type Sold is Data:
  Sold{x: Nat, b: Pos, lo: U32}

def o1(end: Bool, x: Nat, +p: U32) -> Sold:
  match end:
    case False{}:
      Sold{x, P1{p}, p}
    case True{}:
      Sold{1n+x, P0{}, M.one()}

def ov1(x: Nat, +p: U32) -> Sold:
  o1(U32.is_le(M.one(), p), x, p)

def ostay2(x: Nat, +p: U32, +q: U32) -> Sold:
  Sold{x, P2{p, q}, M.lower(p, q)}

def o2(end: Bool, x: Nat, +p: U32, +q: U32) -> Sold:
  match end:
    case False{}:
      ostay2(x, p, M.follow(q, p, slow(), M.one()))
    case True{}:
      ov1(1n+x, M.lead(q, slow(), M.one()))

def ov2(x: Nat, +p: U32, +q: U32) -> Sold:
  o2(U32.is_le(M.one(), p), x, p, q)

def ostay3(x: Nat, +p: U32, +q: U32, +r: U32) -> Sold:
  Sold{x, P3{p, q, r}, M.lower(M.lower(p, q), r)}

def ostay3q(x: Nat, +p: U32, +q: U32, +r: U32) -> Sold:
  ostay3(x, p, q, M.follow(r, q, slow(), M.one()))

def o3(end: Bool, x: Nat, +p: U32, +q: U32, +r: U32) -> Sold:
  match end:
    case False{}:
      ostay3q(x, p, M.follow(q, p, slow(), M.one()), r)
    case True{}:
      ov2(1n+x, M.lead(q, slow(), M.one()), r)

def ov3(x: Nat, +p: U32, +q: U32, +r: U32) -> Sold:
  o3(U32.is_le(M.one(), p), x, p, q, r)
''')
MV=lambda o,**k: f'movedo({o}, {za(**k)}, {W3})'
PUT=lambda o: f"puto({o}, {za('bo','lo','no')}, {W3})"
emit(f'''
def movedo(o: Sold, {zp()}, {WP3}) -> B.Moved:
  match o:
    case Sold{{x, b, low}}:
      B.Moved{{B.Belt{{load({SIL}, b), low, 0n}}, {W(sold='x')}}}

def puto(o: Sold, {zp('bo','lo','no')}, {WP3}) -> St:
  match o:
    case Sold{{x, b, low}}:
      St{{{Z(bo='b',lo='low',no='0n')}, 3n <> done, todo, x, lost}}

def settledo(o: Sold, {zp()}, {WP3}) -> {{B.settle(3n, {MV('o')}) == wk({PUT('o')}) : B.Work}}:
  match o:
    case Sold{{x, b, low}}:
      {{==}}
''')
items={1:'+p: U32',2:'+p: U32, +q: U32',3:'+p: U32, +q: U32, +r: U32'}; itemA={1:'p',2:'p, q',3:'p, q, r'}
def MVS(i,p,w):
    return {1:f'B.move1({SIL}, {p}, {PK}, t, {LANE}, {w})',2:f'B.move2({SIL}, {p}, {SIL}, q, slow(), M.one(), {PK}, t, {LANE}, {w})',
     3:f'B.move3({SIL}, {p}, {SIL}, q, {SIL}, r, slow(), M.one(), {PK}, t, {LANE}, {w})'}[i]
for i in (1,2,3):
    ex=f'B.exits(end, {PK}, t, {LANE}, {SIL}, {W()})'
    GO={1:f'B.one.go({ex}, {SIL}, p, {W()})',2:f'B.two.go({ex}, {SIL}, p, {SIL}, q, slow(), M.one(), {PK}, t, {LANE}, {W()})',
        3:f'B.three.go({ex}, {SIL}, p, {SIL}, q, {SIL}, r, slow(), M.one(), {PK}, t, {LANE}, {W()})'}[i]
    recur={1:'{==}',2:f'move1o({za()}, {ENVA}, M.lead(q, slow(), M.one()), done, todo, 1n+sold, lost)',
           3:f'move2o({za()}, {ENVA}, M.lead(q, slow(), M.one()), r, done, todo, 1n+sold, lost)'}[i]
    emit(f'''
def go{i}o(end: Bool, {zp()}, {ENV}, {items[i]}, {WP}) -> {{{GO} == {MV(f'o{i}(end, sold, {itemA[i]})')} : B.Moved}}:
  match end:
    case False{{}}:
      {{==}}
    case True{{}}:
      {recur}

def move{i}o({zp()}, {ENV}, {items[i]}, {WP}) -> {{{MVS(i,'p',W())} == {MV(f'ov{i}(sold, {itemA[i]})')} : B.Moved}}:
  go{i}o(U32.is_le(M.one(), p), {za()}, {ENVA}, {itemA[i]}, {WA})
''')
LD='M.lead(p, slow(), M.one())'
def vc(i):
    pos=itemA[i]; P='P%d{%s}'%(i,pos); moved=pos.replace('p',LD,1); mv=f'ov{i}(sold, {moved})'
    ppos=', '.join('+'+v for v in pos.split(', '))
    return f'''    case P{i}{{{ppos}}}:
      %Equal.sym(B.Moved, {MVS(i,LD,W(Z(bo=P)))}, {MV(mv,bo=P)}, move{i}o({za(bo=P)}, {ENVA}, {moved}, {WA})) :
        {{B.settle(3n, _) == wk({PUT(mv)}) : B.Work}}
      settledo({mv}, {za(bo=P)}, {W3})
'''
def visc(i):
    pos=itemA[i]; ppos=', '.join('+'+v for v in pos.split(', ')); moved=pos.replace('p',LD,1)
    return f'''        case P{i}{{{ppos}}}:
          {PUT(f'ov{i}(sold, {moved})')}
'''
emit(f'''
def vis3(z: Z, {WP}) -> St:
  match z:
    case {zpat()}:
      match bo:
        case P0{{}}:
          rest(Nat.is_eq(nap(no), 60n), {Z(bo='P0{}',lo='M.one()',no='nap(no)')}, 3n, {WA})
{visc(1)}{visc(2)}{visc(3)}
def idle3(gone: Bool, +d: Nat, {zp('bo')}, {WP}) ->
    {{B.requeue(gone, B.Belt{{M.Empty{{}}, M.one(), d}}, 3n, {W(Z(bo='P0{}'))}) == wk(rest(gone, {Z(bo='P0{}',lo='M.one()',no='d')}, 3n, {WA})) : B.Work}}:
  match gone:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def visit3(bo: Pos, {zp('bo')}, {ENV}, {WP}) ->
    {{B.visit(Some{{B.Belt{{load({SIL}, bo), lo, no}}}}, Some{{B.Track{{18790482, False{{}}, Game.East{{}}, Some{{10n}}, False{{}}}}}}, {PK}, t, 3n, {W()}) ==
     wk(vis3({Z()}, {WA})) : B.Work}}:
  match bo:
    case P0{{}}:
      idle3(Nat.is_eq(nap(no), 60n), nap(no), {za('bo')}, {WA})
{vc(1)}{vc(2)}{vc(3)}
# ---- The two empty belts, the gates, the node and the sink ----
''')
for i,fr in ((8,6),(9,7)):
    emit(f'''
def vis{i}(z: Z, {WP}) -> St:
  match z:
    case {zpat()}:
      rest(Nat.is_eq(nap(n{i}), 60n), {Z(**{'n%d'%i:'nap(n%d)'%i})}, {i}n, {WA})

def idle{i}(gone: Bool, +d: Nat, {zp()}, {WP}) ->
    {{B.requeue(gone, B.Belt{{M.Empty{{}}, M.one(), d}}, {i}n, {W()}) == wk(rest(gone, {Z(**{'n%d'%i:'d'})}, {i}n, {WA})) : B.Work}}:
  match gone:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def visit{i}({zp()}, {ENV}, {WP}) ->
    {{B.visit(Some{{B.Belt{{M.Empty{{}}, M.one(), n{i}}}}}, Some{{B.Track{{18790482, False{{}}, Game.East{{}}, Some{{{fr}n}}, True{{}}}}}}, {PK}, t, {i}n, {W()}) == wk(vis{i}({Z()}, {WA})) : B.Work}}:
  idle{i}(Nat.is_eq(nap(n{i}), 60n), nap(n{i}), {za()}, {WA})
''')
STILL={2:('flips(f)','B.Gate{B.Sort{}, Some{M.Sand{}}, %s}'%N1),4:('flips(h)','B.Gate{B.Invert{}, Some{M.Sand{}}, %s}'%N4),5:('B.Still{}','B.Fixed{}'),10:('B.Still{}','B.Sink{}')}
for i,(c,p) in STILL.items():
    emit(f'''
def visit{i}({zp()}, {ENV}, {WP}) ->
    {{B.visit(Some{{{c}}}, Some{{{p}}}, {PK}, t, {i}n, {W()}) == wk(St{{{Z()}, {i}n <> done, todo, sold, lost}}) : B.Work}}:
  {{==}}
''')
emit(f'''
# An index past the last block: the update loop is lost.
def visit11(+i: Nat, {zp()}, {ENV}, {WP}) ->
    {{B.visit(None{{}}, None{{}}, {PK}, t, (11n+i), {W()}) == wk(St{{{Z()}, (11n+i) <> done, todo, sold, True{{}}}}) : B.Work}}:
  {{==}}
''')
SO='B.silicon_only()'
emit('''
# ---- Two neighbours searched in turn, for any print ----

# Whether a place is looked at now: those from turn on first (late), then the rest.
def now(ge: Bool, +late: Bool) -> Bool:
  Bool.not(Bool.xor(ge, late))

def wanted(h: Bool) -> Maybe<&2, M.Item>:
  match h:
    case True{}:
      Some{M.Silicon{}}
    case False{}:
      None{}

def pick1(~T: Data, h: Bool, x: T, later: Maybe<&2, T>) -> Maybe<&2, T>:
  match h:
    case True{}:
      Some{x}
    case False{}:
      later

# l0, l1: turn is at most 0, at most 1. o0, o1: the first and second neighbour take it.
def pick2(~T: Data, +l0: Bool, +l1: Bool, +o0: Bool, +o1: Bool, +x: T, +y: T) -> Maybe<&2, T>:
  pick1(~T, now(l0, True{}) && o0, x, pick1(~T, now(l1, True{}) && o1, y,
    pick1(~T, now(l0, False{}) && o0, x, pick1(~T, now(l1, False{}) && o1, y, None{}))))

def takes_it(+ps: +List<B.Part>, +cs: +List<B.Cell>, +me: Nat, +i: Nat, +d: Game.Rot) -> Bool:
  B.accepts(3n, ps, cs, Some{i}, List.get(&2, B.Part, ps, i), List.get(&2, B.Cell, cs, i), d, B.plain(me), M.Silicon{})

def first_w(ok: Bool) -> {B.first3(False{}, False{}, ok) == wanted(ok) : Maybe<&2, M.Item>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def wants_eq(+ps: +List<B.Part>, +cs: +List<B.Cell>, +me: Nat, +i: Nat, d: Game.Rot, +ok: Bool,
  +e: {takes_it(ps, cs, me, i, d) == ok : Bool}) ->
    {B.wants(ps, cs, B.plain(me), B.silicon_only(), B.Way{i, d}) == wanted(ok) : Maybe<&2, M.Item>}:
  match d:
@DIRS

def due_eq(now: Bool, +ps: +List<B.Part>, +cs: +List<B.Cell>, +me: Nat, +i: Nat, +d: Game.Rot, +ok: Bool,
  +e: {takes_it(ps, cs, me, i, d) == ok : Bool}) ->
    {B.due(now, ps, cs, B.plain(me), B.silicon_only(), B.Way{i, d}) == wanted(now && ok) : Maybe<&2, M.Item>}:
  match now:
    case True{}:
      wants_eq(ps, cs, me, i, d, ok, e)
    case False{}:
      {==}

def spot(+k: Nat, +i: Nat, +d: Game.Rot) -> B.Found:
  B.Found{k, i, d, M.Silicon{}}

def found_eq(h: Bool, +k: Nat, +i: Nat, +d: Game.Rot, later: Unit -> Maybe<&2, B.Found>) ->
    {B.found(wanted(h), B.Way{i, d}, k, later) == pick1(~B.Found, h, spot(k, i, d), later(Unit{})) : Maybe<&2, B.Found>}:
  match h:
    case True{}:
      {==}
    case False{}:
      {==}

def cong_pick(h: Bool, +x: B.Found, a: Maybe<&2, B.Found>, b: Maybe<&2, B.Found>, e: {a == b : Maybe<&2, B.Found>}) ->
    {pick1(~B.Found, h, x, a) == pick1(~B.Found, h, x, b) : Maybe<&2, B.Found>}:
  match h:
    case True{}:
      {==}
    case False{}:
      e

def seek2(+l0: Bool, +l1: Bool, +late: Bool, +turn: Nat, +ps: +List<B.Part>, +cs: +List<B.Cell>, +me: Nat, +i: Nat, +d: Game.Rot, +j: Nat, +c: Game.Rot,
  +o0: Bool, +o1: Bool, +e0: {takes_it(ps, cs, me, i, d) == o0 : Bool}, +e1: {takes_it(ps, cs, me, j, c) == o1 : Bool},
  +q0: {Nat.is_le(turn, 0n) == l0 : Bool}, +q1: {Nat.is_le(turn, 1n) == l1 : Bool}) ->
    {B.seek([B.Way{i, d}, B.Way{j, c}], 0n, turn, late, ps, cs, B.plain(me), B.silicon_only()) ==
     pick1(~B.Found, now(l0, late) && o0, spot(0n, i, d), pick1(~B.Found, now(l1, late) && o1, spot(1n, j, c), None{})) : Maybe<&2, B.Found>}:
  %q0 : {B.seek([B.Way{i, d}, B.Way{j, c}], 0n, turn, late, ps, cs, B.plain(me), B.silicon_only()) ==
     pick1(~B.Found, now(_, late) && o0, spot(0n, i, d), pick1(~B.Found, now(l1, late) && o1, spot(1n, j, c), None{})) : Maybe<&2, B.Found>}
  %q1 : {B.seek([B.Way{i, d}, B.Way{j, c}], 0n, turn, late, ps, cs, B.plain(me), B.silicon_only()) ==
     pick1(~B.Found, now(Nat.is_le(turn, 0n), late) && o0, spot(0n, i, d), pick1(~B.Found, now(_, late) && o1, spot(1n, j, c), None{})) : Maybe<&2, B.Found>}
  %Equal.sym(Maybe<&2, M.Item>, B.due(now(Nat.is_le(turn, 0n), late), ps, cs, B.plain(me), B.silicon_only(), B.Way{i, d}), wanted(now(Nat.is_le(turn, 0n), late) && o0),
      due_eq(now(Nat.is_le(turn, 0n), late), ps, cs, me, i, d, o0, e0)) :
    {B.found(_, B.Way{i, d}, 0n, u => B.seek([B.Way{j, c}], 1n, turn, late, ps, cs, B.plain(me), B.silicon_only())) ==
     pick1(~B.Found, now(Nat.is_le(turn, 0n), late) && o0, spot(0n, i, d), pick1(~B.Found, now(Nat.is_le(turn, 1n), late) && o1, spot(1n, j, c), None{})) : Maybe<&2, B.Found>}
  Equal.trans(Maybe<&2, B.Found>,
    B.found(wanted(now(Nat.is_le(turn, 0n), late) && o0), B.Way{i, d}, 0n, u => B.seek([B.Way{j, c}], 1n, turn, late, ps, cs, B.plain(me), B.silicon_only())),
    pick1(~B.Found, now(Nat.is_le(turn, 0n), late) && o0, spot(0n, i, d), B.seek([B.Way{j, c}], 1n, turn, late, ps, cs, B.plain(me), B.silicon_only())),
    pick1(~B.Found, now(Nat.is_le(turn, 0n), late) && o0, spot(0n, i, d), pick1(~B.Found, now(Nat.is_le(turn, 1n), late) && o1, spot(1n, j, c), None{})),
    found_eq(now(Nat.is_le(turn, 0n), late) && o0, 0n, i, d, u => B.seek([B.Way{j, c}], 1n, turn, late, ps, cs, B.plain(me), B.silicon_only())),
    cong_pick(now(Nat.is_le(turn, 0n), late) && o0, spot(0n, i, d), B.seek([B.Way{j, c}], 1n, turn, late, ps, cs, B.plain(me), B.silicon_only()),
      pick1(~B.Found, now(Nat.is_le(turn, 1n), late) && o1, spot(1n, j, c), None{}),
      (%Equal.sym(Maybe<&2, M.Item>, B.due(now(Nat.is_le(turn, 1n), late), ps, cs, B.plain(me), B.silicon_only(), B.Way{j, c}), wanted(now(Nat.is_le(turn, 1n), late) && o1),
          due_eq(now(Nat.is_le(turn, 1n), late), ps, cs, me, j, c, o1, e1)) :
        {B.found(_, B.Way{j, c}, 1n, u => None{}) == pick1(~B.Found, now(Nat.is_le(turn, 1n), late) && o1, spot(1n, j, c), None{}) : Maybe<&2, B.Found>}
       found_eq(now(Nat.is_le(turn, 1n), late) && o1, 1n, j, c, u => None{}))))

def early2(a: Bool, b: Bool, +turn: Nat, +ps: +List<B.Part>, +cs: +List<B.Cell>, +me: Nat, +i: Nat, +d: Game.Rot, +j: Nat, +c: Game.Rot, +x: B.Found, +y: B.Found) ->
    {B.or_early(pick1(~B.Found, a, x, pick1(~B.Found, b, y, None{})), [B.Way{i, d}, B.Way{j, c}], turn, ps, cs, B.plain(me), B.silicon_only()) ==
     pick1(~B.Found, a, x, pick1(~B.Found, b, y, B.seek([B.Way{i, d}, B.Way{j, c}], 0n, turn, False{}, ps, cs, B.plain(me), B.silicon_only()))) : Maybe<&2, B.Found>}:
  match a b:
    case True{} v:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

# The whole search over two neighbours, for any print whose answers are known.
def scan2(+turn: Nat, +ps: +List<B.Part>, +cs: +List<B.Cell>, +me: Nat, +i: Nat, +d: Game.Rot, +j: Nat, +c: Game.Rot,
  +o0: Bool, +o1: Bool, +e0: {takes_it(ps, cs, me, i, d) == o0 : Bool}, +e1: {takes_it(ps, cs, me, j, c) == o1 : Bool}) ->
    {B.scan([B.Way{i, d}, B.Way{j, c}], turn, ps, cs, B.plain(me), B.silicon_only()) ==
     pick2(~B.Found, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), o0, o1, spot(0n, i, d), spot(1n, j, c)) : Maybe<&2, B.Found>}:
  +l0 = {Nat.is_le(turn, 0n) : Bool}
  +l1 = {Nat.is_le(turn, 1n) : Bool}
  +x = {spot(0n, i, d) : B.Found}
  +y = {spot(1n, j, c) : B.Found}
  %Equal.sym(Maybe<&2, B.Found>, B.seek([B.Way{i, d}, B.Way{j, c}], 0n, turn, True{}, ps, cs, B.plain(me), B.silicon_only()),
      pick1(~B.Found, now(l0, True{}) && o0, x, pick1(~B.Found, now(l1, True{}) && o1, y, None{})),
      seek2(l0, l1, True{}, turn, ps, cs, me, i, d, j, c, o0, o1, e0, e1, {==}, {==})) :
    {B.or_early(_, [B.Way{i, d}, B.Way{j, c}], turn, ps, cs, B.plain(me), B.silicon_only()) == pick2(~B.Found, l0, l1, o0, o1, x, y) : Maybe<&2, B.Found>}
  %seek2(l0, l1, False{}, turn, ps, cs, me, i, d, j, c, o0, o1, e0, e1, {==}, {==}) :
    {B.or_early(pick1(~B.Found, now(l0, True{}) && o0, x, pick1(~B.Found, now(l1, True{}) && o1, y, None{})), [B.Way{i, d}, B.Way{j, c}], turn, ps, cs, B.plain(me), B.silicon_only()) ==
     pick1(~B.Found, now(l0, True{}) && o0, x, pick1(~B.Found, now(l1, True{}) && o1, y, _)) : Maybe<&2, B.Found>}
  early2(now(l0, True{}) && o0, now(l1, True{}) && o1, turn, ps, cs, me, i, d, j, c, x, y)

# Handing over at the place found: h0 and h1 say what happens at each of them.
def emit_pick(l0: Bool, l1: Bool, o0: Bool, o1: Bool, +x: B.Found, +y: B.Found, +a: B.Sent, +b: B.Sent,
  +ps: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work,
  h0: M.Yes(o0) -> {B.emit(Some{x}, ps, t, B.plain(me), w) == Some{a} : Maybe<&2, B.Sent>},
  h1: M.Yes(o1) -> {B.emit(Some{y}, ps, t, B.plain(me), w) == Some{b} : Maybe<&2, B.Sent>}) ->
    {B.emit(pick2(~B.Found, l0, l1, o0, o1, x, y), ps, t, B.plain(me), w) ==
     pick2(~B.Sent, l0, l1, o0, o1, a, b) : Maybe<&2, B.Sent>}:
  match l0 l1 o0 o1:
@CASES
'''.replace('@DIRS','\n'.join(f'''    case {v}:
      %Equal.sym(Bool, takes_it(ps, cs, me, i, {v}), ok, e) : {{B.first3(False{{}}, False{{}}, _) == wanted(ok) : Maybe<&2, M.Item>}}
      first_w(ok)''' for v in RT.values())).replace('@CASES','\n'.join(
 '    case %s{} %s{} %s{} %s{}:\n      %s'%(l0,l1,o0,o1, (lambda o0,o1,l0,l1: '{==}' if not(o0 or o1) else ('h0({==})' if (o0 and (l0 or not (l1 and o1))) else 'h1({==})'))(o0=='True',o1=='True',l0=='True',l1=='True'))
  for l0 in('True','False') for l1 in ('True','False') for o0 in ('True','False') for o1 in ('True','False'))))
SIL='M.Silicon{}'
BK='U32.is_le(M.gap(), lo)'; SD='U32.is_lt(M.side_gap(), lo)'
def WP_(y,b='bo'):
    return W(Z(bo=f'pushed({b}, {y})',no='0n'),todo='M.wake(Nat.is_eq(no, 60n), 3n, todo)')
emit('''
# ---- The outlet belt takes a silicon ----

# Its entrance is open and it holds fewer than three items.
def can(open: Bool, b: Pos) -> Bool:
  match open b:
    case True{} P0{}:
      True{}
    case True{} P1{p}:
      True{}
    case True{} P2{p, q}:
      True{}
    case _ _:
      False{}

# y: where it enters, 0 from behind and the middle from the side.
def pushed(b: Pos, +y: U32) -> Pos:
  match b:
    case P0{}:
      P1{y}
    case P1{p}:
      P2{p, y}
    case P2{p, q}:
      P3{p, q, y}
    case P3{p, q, r}:
      P3{p, q, r}

# Where a smelter puts a silicon: its next search starts at turn; y as above.
type Hit is Data:
  Hit{turn: Nat, y: U32}

# two: S2 rather than S1. e: it sees its neighbours in the other order. back and
# side: the outlet belt takes an item from behind (through the sorter, for S2
# through both gates) and from the side (S1 only).
def choose(two: Bool, e: Bool, +turn: Nat, +back: Bool, +side: Bool) -> Maybe<&2, Hit>:
  match two e:
    case False{} False{}:
      pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), back, side, Hit{1n, 0}, Hit{2n, M.middle()})
    case False{} True{}:
      pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), side, back, Hit{1n, M.middle()}, Hit{2n, 0})
    case True{} False{}:
      pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), back, False{}, Hit{1n, 0}, Hit{2n, 0})
    case True{} True{}:
      pick2(~Hit, Nat.is_le(turn, 0n), Nat.is_le(turn, 1n), False{}, back, Hit{1n, 0}, Hit{2n, 0})
''')
# acceptance through the gates
Zc=lambda: f'cells({Z()})'
def beltin(hole,b,y,): return f'B.belt_in({hole} && True{{}}, load({SIL}, {b}), {SIL}, {y}, lo)'
WAYS={'sorter':(0,2,'N',BK,'0'),'side':(0,3,'N',SD,'M.middle()'),'both':(1,4,'S',BK,'0')}
def accexpr(nm,hole,b):
    y=WAYS[nm][4]; t=f'B.taken({beltin(hole,b,y)})'
    if nm=='side': return t
    s=f'B.going(B.split(Game.East{{}}, {t}, Game.West{{}}, False{{}}, Game.North{{}}, False{{}}))'
    if nm=='sorter': return s
    s=f'B.going(B.split(Game.West{{}}, False{{}}, Game.East{{}}, {t}, Game.South{{}}, False{{}}))'
    return f'B.going(B.or_front(B.Stay{{}}, {s}, Game.South{{}}))'
def pk(nm,hole,b):
    t=f'B.taken({beltin(hole,b,"0")})'
    if nm=='sorter': return f'B.split(Game.East{{}}, {t}, Game.West{{}}, False{{}}, Game.North{{}}, False{{}})'
    return f'B.split(Game.West{{}}, False{{}}, Game.East{{}}, {t}, Game.South{{}}, False{{}})'
PB={'P0':('P0{}',''),'P1':('P1{+p}','p'),'P2':('P2{+p, +q}','p, q'),'P3':('P3{+p, +q, +r}','p, q, r')}
val=lambda k: PB[k][0].replace('+','')
for nm,(me,to,d,OP,y) in WAYS.items():
    body=''
    lhs=lambda b,hole: accexpr(nm,hole,b)
    emit(f'''
def ok_{nm}(open: Bool, bo: Pos, {zp('bo')}, +er: {{{OP} == open : Bool}}, {ENV.replace(', +t: B.Tick','')}) ->
    {{takes_it({PK}, {Zc()}, {me}n, {to}n, {RT[d]}) == can(open, bo) : Bool}}:
  match open bo:
'''+'\n'.join(f'''    case {o} {PB[k][0]}:
      %Equal.sym(Bool, {OP}, {o}, er) : {{{lhs(val(k),'_')} == {'True{}' if o[0]=='T' and k!='P3' else 'False{}'} : Bool}}
      {{==}}''' for o in ('True{}','False{}') for k in PB))
    # handing over
    FROM=f'B.plain({me}n)'
    lines=''
    for o in ('True{}','False{}'):
        for k in PB:
            b=val(k); z=Z(bo=b); w=W(z)
            fin=W(Z(bo=f'pushed({b}, {y})',no='0n'),todo='M.wake(Nat.is_eq(no, 60n), 3n, todo)')
            lines+=f'    case {o} {PB[k][0]}:\n'
            GOAL=f'{{HOLE == {fin} : B.Work}}'
            if o[0]=='F' or k=='P3':
                lines+=f'      Empty.absurd({{B.hand(3n, {PK}, t, Some{{{to}n}}, B.part_at({PK}, Some{{{to}n}}), B.cell_at(cells({z}), Some{{{to}n}}), {RT[d]}, {FROM}, {SIL}, {w}) == {fin} : B.Work}}, M.clash(yes))\n'; continue
            rw=lambda X: f'      %Equal.sym(Bool, {OP}, True{{}}, er) : {{{X} == {fin} : B.Work}}\n'
            if nm=='sorter': lines+=rw(f'exit_sorter({pk(nm,"_",b)}, 2n, B.onward(Some{{2n}}, B.Sort{{}}, {FROM}), Game.North{{}}, f, {ENVA}, {w})')
            if nm=='both':
                F4=f'B.onward(Some{{4n}}, B.Invert{{}}, {FROM})'
                lines+=rw(f'exit_both(B.or_front(B.Stay{{}}, B.going({pk(nm,"_",b)}), Game.South{{}}), h, {ENVA}, {w})')
                lines+=rw(f'exit_sorter({pk(nm,"_",b)}, 1n, B.onward(Some{{2n}}, B.Sort{{}}, {F4}), Game.South{{}}, f, {ENVA}, {w})')
            lines+=rw(f'B.stored({beltin("_",b,y)}, Nat.is_eq(no, 60n), Some{{3n}}, {w})')+'      {==}\n'
    if nm=='sorter':
        emit(f'''
# The sorter hands a silicon on (n: what is left of the model's fuel).
def exit_sorter(+k: B.Pick, +n: Nat, +from: B.From, +dir: Game.Rot, +f: Bool, {ENV}, +w: B.Work) -> B.Work:
  +v = B.flip(Some{{2n}}, k, B.Sides{{f, False{{}}, False{{}}, False{{}}}}, w)
  B.hand(n, {PK}, t, B.target({N1}, k), B.part_at({PK}, B.target({N1}, k)), B.cell_at(B.cells_of(v), B.target({N1}, k)),
    B.heading(k, dir), from, {SIL}, v)
''')
    if nm=='both':
        emit(f'''
# The inverted sorter hands a silicon on to the sorter.
def exit_both(+k: B.Pick, +h: Bool, {ENV}, +w: B.Work) -> B.Work:
  +v = B.flip(Some{{4n}}, k, B.Sides{{h, False{{}}, False{{}}, False{{}}}}, w)
  B.hand(2n, {PK}, t, B.target({N4}, k), B.part_at({PK}, B.target({N4}, k)), B.cell_at(B.cells_of(v), B.target({N4}, k)),
    B.heading(k, Game.South{{}}), B.onward(Some{{4n}}, B.Invert{{}}, B.plain(1n)), {SIL}, v)
''')
    emit(f'''
def go_{nm}(open: Bool, bo: Pos, {zp('bo')}, +er: {{{OP} == open : Bool}}, yes: M.Yes(can(open, bo)), {ENV}, {WP}) ->
    {{B.hand(3n, {PK}, t, Some{{{to}n}}, B.part_at({PK}, Some{{{to}n}}), B.cell_at({Zc()}, Some{{{to}n}}), {RT[d]}, {FROM}, {SIL}, {W()}) ==
     {WP_(y)} : B.Work}}:
  match open bo:
{lines}''')
CB=f'can({BK}, bo)'; CS=f'can({SD}, bo)'
WPY=W(Z(bo='pushed(bo, y)',no='0n'),todo='M.wake(Nat.is_eq(no, 60n), 3n, todo)')
WPf=lambda y: W(Z(bo=f'pushed(bo, {y})',no='0n'),todo='M.wake(Nat.is_eq(no, 60n), 3n, todo)')
emit(f'''
# ---- A smelter offers a silicon ----

def sentm(x: Maybe<&2, Hit>, {zp()}, {WP}) -> Maybe<&2, B.Sent>:
  match x:
    case None{{}}:
      None{{}}
    case Some{{Hit{{k, y}}}}:
      Some{{B.Sent{{k, {SIL}, {WPY}}}}}

def sent_pick(l0: Bool, l1: Bool, o0: Bool, o1: Bool, +y0: U32, +y1: U32, {zp()}, {WP}) ->
    {{pick2(~B.Sent, l0, l1, o0, o1, B.Sent{{1n, {SIL}, {WPf('y0')}}}, B.Sent{{2n, {SIL}, {WPf('y1')}}}) ==
     sentm(pick2(~Hit, l0, l1, o0, o1, Hit{{1n, y0}}, Hit{{2n, y1}}), {za()}, {WA}) : Maybe<&2, B.Sent>}}:
  match l0 l1 o0 o1:
'''+'\n'.join('    case %s{} %s{} %s{} %s{}:\n      {==}'%v for v in itertools.product(('True','False'),repeat=4)))
UN={}
ACC={'sorter':CB,'side':CS,'both':CB,'node':'False{}'}
YY={'sorter':'0','side':'M.middle()','both':'0','node':'0'}
WAY2=dict(WAYS); WAY2['node']=(1,5,'S',None,'0')
for i,ch,ways in ((1,'False{}',('sorter','side')),(2,'True{}',('both','node'))):
    s=f'''
def unload{i}(e{i}: Bool, {zp()}, +turn: Nat, {ENV.replace(', +e%d: Bool'%i,'')}, {WP}) ->
    {{B.unload({PK}, t, {i-1}n, near{i}(e{i}), turn, {SO}, {W()}) ==
     sentm(choose({ch}, e{i}, turn, {CB}, {CS}), {za()}, {WA}) : Maybe<&2, B.Sent>}}:
  match e{i}:
'''
    for ev in ('False{}','True{}'):
        w0,w1=ways if ev[0]=='F' else ways[::-1]
        envA=ENVA.replace('e%d'%i,ev); pkk=PK.replace('e%d'%i,ev)
        j0,d0=WAY2[w0][1],RT[WAY2[w0][2]]; j1,d1=WAY2[w1][1],RT[WAY2[w1][2]]
        ea=envA.replace(', t','')
        def okp(w): return '{==}' if w=='node' else f'ok_{w}({WAY2[w][3]}, bo, {za("bo")}, {{==}}, {ea})'
        def hand(w,k):
            j,d,op,y=WAY2[w][1:]
            if w=='node': return f'yes => Empty.absurd({{B.emit(Some{{spot({k-1}n, {j}n, {RT[d]})}}, {pkk}, t, B.plain({i-1}n), {W()}) == Some{{B.Sent{{{k}n, {SIL}, {WPf(y)}}}}} : Maybe<&2, B.Sent>}}, M.clash(yes))'
            h=f'B.hand(3n, {pkk}, t, Some{{{j}n}}, B.part_at({pkk}, Some{{{j}n}}), B.cell_at(cells({Z()}), Some{{{j}n}}), {RT[d]}, B.plain({i-1}n), {SIL}, {W()})'
            return f'''yes => (%Equal.sym(B.Work, {h}, {WPf(y)}, go_{w}({op}, bo, {za("bo")}, {{==}}, yes, {envA}, {WA})) :
           {{Some{{B.Sent{{{k}n, {SIL}, _}}}} == Some{{B.Sent{{{k}n, {SIL}, {WPf(y)}}}}} : Maybe<&2, B.Sent>}} {{==}})'''
        l='Nat.is_le(turn, 0n), Nat.is_le(turn, 1n)'
        F0,F1=f'spot(0n, {j0}n, {d0})',f'spot(1n, {j1}n, {d1})'
        o0,o1=ACC[w0],ACC[w1]
        S0,S1=f'B.Sent{{1n, {SIL}, {WPf(YY[w0])}}}',f'B.Sent{{2n, {SIL}, {WPf(YY[w1])}}}'
        rhs=f'sentm(pick2(~Hit, {l}, {o0}, {o1}, Hit{{1n, {YY[w0]}}}, Hit{{2n, {YY[w1]}}}), {za()}, {WA})'
        s+=f'''    case {ev}:
      %Equal.sym(Maybe<&2, B.Found>, B.scan([B.Way{{{j0}n, {d0}}}, B.Way{{{j1}n, {d1}}}], turn, {pkk}, cells({Z()}), B.plain({i-1}n), {SO}), pick2(~B.Found, {l}, {o0}, {o1}, {F0}, {F1}),
          scan2(turn, {pkk}, cells({Z()}), {i-1}n, {j0}n, {d0}, {j1}n, {d1}, {o0}, {o1}, {okp(w0)}, {okp(w1)})) :
        {{B.emit(_, {pkk}, t, B.plain({i-1}n), {W()}) == {rhs} : Maybe<&2, B.Sent>}}
      %Equal.sym(Maybe<&2, B.Sent>, B.emit(pick2(~B.Found, {l}, {o0}, {o1}, {F0}, {F1}), {pkk}, t, B.plain({i-1}n), {W()}), pick2(~B.Sent, {l}, {o0}, {o1}, {S0}, {S1}),
          emit_pick({l}, {o0}, {o1}, {F0}, {F1}, {S0}, {S1}, {pkk}, t, {i-1}n, {W()},
          {hand(w0,1)},
          {hand(w1,2)})) :
        {{_ == {rhs} : Maybe<&2, B.Sent>}}
      sent_pick({l}, {o0}, {o1}, {YY[w0]}, {YY[w1]}, {za()}, {WA})
'''
    emit(s)
OVF='a, s, m, pr, tn, bo, no, todo'
CHA='two, e, back, side'; CHP='+two: Bool, +e: Bool, +back: Bool, +side: Bool'
emit(f'''
# ---- A smelter's update, in short ----

# What it changes: its own cell, the outlet belt's items and idle ticks, and the
# update order (a sleeping outlet belt is woken).
type Ov is Data:
  Ov{{a: Nat, s: Nat, m: Nat, pr: U32, tn: Nat, bo: Pos, no: Nat, todo: +List<Nat>}}

# The silicon goes to the outlet belt or into the buffer.
def mcrafted(x: Maybe<&2, Hit>, a: Nat, s: Nat, m: Nat, pr: U32, tn: Nat, bo: Pos, +no: Nat, todo: +List<Nat>) -> Ov:
  match x:
    case Some{{Hit{{k, y}}}}:
      Ov{{a, s, m, pr, k, pushed(bo, y), 0n, M.wake(Nat.is_eq(no, 60n), 3n, todo)}}
    case None{{}}:
      Ov{{a, s, 1n+m, pr, tn, bo, no, todo}}

def offered({CHP}, +tn: Nat, +bo: Pos) -> Maybe<&2, Hit>:
  choose(two, e, tn, can(back, bo), can(side, bo))

def mheat(unfinished: Bool, c: Nat, s2: Nat, m: Nat, +p: U32, fu: U32, +tn: Nat, {CHP}, +bo: Pos, +no: Nat, todo: +List<Nat>) -> Ov:
  match unfinished:
    case True{{}}:
      Ov{{1n+c, 2n+s2, m, M.within(p), tn, bo, no, todo}}
    case False{{}}:
      mcrafted(offered({CHA}, tn, bo), c, s2, m, M.within((p - fu : U32)), tn, bo, no, todo)

def mcook(ready: Bool, a: Nat, s: Nat, m: Nat, +pr: U32, +tn: Nat, +g: U32, +fu: U32, {CHP}, +bo: Pos, +no: Nat, todo: +List<Nat>) -> Ov:
  match ready a s:
    case True{{}} 1n+c 2n+s2:
      mheat(U32.is_lt(M.rounded((pr + g : U32)), fu), c, s2, m, M.rounded((pr + g : U32)), fu, tn, {CHA}, bo, no, todo)
    case _ c s2:
      Ov{{c, s2, m, pr, tn, bo, no, todo}}

def mdump(fire: Bool, o: Ov, {CHP}) -> Ov:
  match fire o:
    case True{{}} Ov{{a, s, 1n+made, pr, +tn, +bo, +no, todo}}:
      mcrafted(offered({CHA}, tn, bo), a, s, made, pr, tn, bo, no, todo)
    case _ v:
      v

def ready(+t: B.Tick, m: Nat) -> Bool:
  B.warm_of(t) && Nat.is_lt(m, 10n)

def msmelt(+t: B.Tick, a: Nat, s: Nat, +m: Nat, +pr: U32, +tn: Nat, +g: U32, +fu: U32, {CHP}, +bo: Pos, +no: Nat, todo: +List<Nat>) -> Ov:
  mdump(B.fire_of(t), mcook(ready(t, m), a, s, m, pr, tn, g, fu, {CHA}, bo, no, todo), {CHA})
''')
for i,ch in ((1,'False{}'),(2,'True{}')):
    own=('a%d'%i,'s%d'%i,'m%d'%i,'p%d'%i,'t%d'%i); idx=i-1; ei='e%d'%i
    OLDP='+x1: Nat, +x2: Nat, +x3: Nat, +x4: U32, +x5: Nat'; OLDA='x1, x2, x3, x4, x5'
    oth=[f for f in FL if f not in own+('bo','no')]; OTHP=', '.join('+%s: %s'%(f,TY[f]) for f in oth); OTHA=', '.join(oth)
    old=dict(zip(own,('x1','x2','x3','x4','x5'))); new=dict(zip(own,('a','s','m','pr','tn')))
    Wold=W(Z(**old)); 
    DP='+done: +List<Nat>, +sold: Nat, +lost: Bool'; DA='done, sold, lost'
    MO=lambda o: f'movedh{i}({o}, {OLDA}, {OTHA}, {DA})'
    MOs=lambda o: f'movedh{i}({o}, {", ".join(own)}, {OTHA}, {DA})'
    CC=f'{ch}, {ei}, {BK}, {SD}'
    OFF=f'offered({CC}, tn, bo)'
    SENT=lambda x: f'sentm({x}, {za(**old)}, {WA})'
    UNL=f'B.unload({PK}, t, {idx}n, near{i}({ei}), tn, {SO}, {Wold})'
    UNLP=f'unload{i}({ei}, {za(**old)}, tn, {ENVA.replace(ei+", ","")}, {WA})'
    SIX='+a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat'
    MS=f'msmelt(t, {", ".join(own)}, g, fu, {CC}, bo, no, todo)'
    MC=f'mcook(ready(t, m{i}), {", ".join(own)}, g, fu, {CC}, bo, no, todo)'
    Ws=W()
    emit(f'''
# ---- S{i} ----

# After its update, before it is put back: the work still holds its old cell.
def movedh{i}(o: Ov, {OLDP}, {OTHP}, {DP}) -> B.Moved:
  match o:
    case Ov{{{OVF}}}:
      B.Moved{{B.Smelt{{a, s, m, pr, tn}}, {Wold}}}

def puth{i}(o: Ov, {OTHP}, {DP}) -> St:
  match o:
    case Ov{{{OVF}}}:
      St{{{Z(**new)}, {idx}n <> done, todo, sold, lost}}

def settledh{i}(o: Ov, {OLDP}, {OTHP}, {DP}) -> {{B.settle({idx}n, {MO('o')}) == wk(puth{i}(o, {OTHA}, {DA})) : B.Work}}:
  match o:
    case Ov{{{OVF}}}:
      {{==}}

def crafted{i}(x: Maybe<&2, Hit>, {SIX}, {OLDP}, {OTHP}, +bo: Pos, +no: Nat, {WP}) ->
    {{B.crafted({SENT('x')}, a, s, m, pr, tn, {Wold}) == {MO(f'mcrafted(x, {OVF})')} : B.Moved}}:
  match x:
    case Some{{Hit{{k, y}}}}:
      {{==}}
    case None{{}}:
      {{==}}

def dumped{i}(x: Maybe<&2, Hit>, {SIX}, {OLDP}, {OTHP}, +bo: Pos, +no: Nat, {WP}) ->
    {{B.dumped({SENT('x')}, a, s, m, pr, tn, {Wold}) == {MO(f'mcrafted(x, {OVF})')} : B.Moved}}:
  match x:
    case Some{{Hit{{k, y}}}}:
      {{==}}
    case None{{}}:
      {{==}}

def heat{i}(unfinished: Bool, +c: Nat, +s: Nat, +m: Nat, +p: U32, +tn: Nat, {OLDP}, {OTHP}, +bo: Pos, +no: Nat, {ENV}, {WP}) ->
    {{B.heat(unfinished, c, s, m, p, fu, tn, {PK}, t, {idx}n, near{i}({ei}), {Wold}) == {MO(f'mheat(unfinished, c, s, m, p, fu, tn, {CC}, bo, no, todo)')} : B.Moved}}:
  match unfinished:
    case True{{}}:
      {{==}}
    case False{{}}:
      %Equal.sym(Maybe<&2, B.Sent>, {UNL}, {SENT(OFF)}, {UNLP}) :
        {{B.crafted(_, c, s, m, M.within((p - fu : U32)), tn, {Wold}) == {MO(f'mheat(False{{}}, c, s, m, p, fu, tn, {CC}, bo, no, todo)')} : B.Moved}}
      crafted{i}({OFF}, c, s, m, M.within((p - fu : U32)), tn, {OLDA}, {OTHA}, bo, no, {WA})

def cook{i}(ready: Bool, {zp()}, {ENV}, {WP}) ->
    {{B.cook(ready, {', '.join(own)}, g, fu, {PK}, t, {idx}n, near{i}({ei}), {Ws}) ==
     {MOs(f"mcook(ready, {', '.join(own)}, g, fu, {CC}, bo, no, todo)")} : B.Moved}}:
  match ready:
    case False{{}}:
      {{==}}
    case True{{}}:
      match a{i}:
        case 0n:
          {{==}}
        case 1n+(+c):
          match s{i}:
            case 0n:
              {{==}}
            case 1n:
              {{==}}
            case 2n+(+d):
              heat{i}(U32.is_lt(M.rounded((p{i} + g : U32)), fu), c, d, m{i}, M.rounded((p{i} + g : U32)), t{i}, 1n+c, 2n+d, m{i}, p{i}, t{i}, {OTHA}, bo, no, {ENVA}, {WA})

def dump{i}(fire: Bool, o: Ov, {OLDP}, {OTHP}, {ENV}, {DP}) ->
    {{B.dump(fire, {PK}, t, {idx}n, near{i}({ei}), {MO('o')}) == {MO(f'mdump(fire, o, {CC})')} : B.Moved}}:
  match fire o:
    case False{{}} Ov{{{OVF}}}:
      {{==}}
    case True{{}} Ov{{a, s, 0n, pr, tn, bo, no, todo}}:
      {{==}}
    case True{{}} Ov{{+a, +s, 1n+(+made), +pr, +tn, +bo, +no, +todo}}:
      %Equal.sym(Maybe<&2, B.Sent>, {UNL}, {SENT(OFF)}, {UNLP}) :
        {{B.dumped(_, a, s, made, pr, tn, {Wold}) == {MO(f'mcrafted({OFF}, a, s, made, pr, tn, bo, no, todo)')} : B.Moved}}
      dumped{i}({OFF}, a, s, made, pr, tn, {OLDA}, {OTHA}, bo, no, {WA})

def vis{idx}(z: Z, {ENV}, {WP}) -> St:
  match z:
    case {zpat()}:
      puth{i}({MS}, {OTHA}, {DA})

def visit{idx}({zp()}, {ENV}, {WP}) ->
    {{B.visit(Some{{{smelt(i,'c')}}}, Some{{B.Oven{{True{{}}, g, fu, near{i}({ei})}}}}, {PK}, t, {idx}n, {W()}) == wk(vis{idx}({Z()}, {ENVA}, {WA})) : B.Work}}:
  %Equal.sym(B.Moved, B.cook(ready(t, m{i}), {', '.join(own)}, g, fu, {PK}, t, {idx}n, near{i}({ei}), {Ws}), {MOs(MC)}, cook{i}(ready(t, m{i}), {za()}, {ENVA}, {WA})) :
    {{B.settle({idx}n, B.dump(B.fire_of(t), {PK}, t, {idx}n, near{i}({ei}), _)) == wk(vis{idx}({Z()}, {ENVA}, {WA})) : B.Work}}
  %Equal.sym(B.Moved, B.dump(B.fire_of(t), {PK}, t, {idx}n, near{i}({ei}), {MOs(MC)}), {MOs(MS)},
      dump{i}(B.fire_of(t), {MC}, {', '.join(own)}, {OTHA}, {ENVA}, {DA})) :
    {{B.settle({idx}n, _) == wk(vis{idx}({Z()}, {ENVA}, {WA})) : B.Work}}
  settledh{i}({MS}, {', '.join(own)}, {OTHA}, {DA})
''')
fd='''# ---- A feed's six rounds, in short ----

# Backlog, items placed, the belt's items and idle ticks, the update order.
type Fd is Data:
  Fd{level: Nat, count: Nat, b: Pos, n: Nat, todo: +List<Nat>}

def mfed(ok: Bool, k: Nat, level: Nat, unit: Nat, count: Nat, b: Pos, +n: Nat, todo: +List<Nat>) -> Fd:
  match ok:
    case True{}:
      Fd{Nat.sub(level, unit), 1n+count, pushed(b, 0), 0n, M.wake(Nat.is_eq(n, 60n), k, todo)}
    case False{}:
      Fd{level, count, b, n, todo}

def mfill.go(rounds: Nat, +k: Nat, +open: Bool, +unit: Nat, f: Fd) -> Fd:
  match rounds:
    case 0n:
      f
    case 1n+p:
      match f:
        case Fd{+level, count, +b, n, todo}:
          mfill.go(p, k, open, unit, mfed(Nat.is_le(unit, level) && can(open, b), k, level, unit, count, b, n, todo))

def mcap(unit: Nat, f: Fd) -> Fd:
  match f:
    case Fd{level, count, b, n, todo}:
      Fd{Nat.min(level, Nat.mul(5n, unit)), count, b, n, todo}

def mfill(+k: Nat, +open: Bool, +num: Nat, +unit: Nat, level: Nat, b: Pos, n: Nat, todo: +List<Nat>) -> Fd:
  mcap(unit, mfill.go(6n, k, open, unit, Fd{Nat.add(num, level), 0n, b, n, todo}))
'''
emit('# From explore/fable-whole/fourruns/sections.py, like the shape of the whole file.\n\n'+fd)
BACK={'c':8,'s':9}
for c,g in GT.items():
    I,IT=g['I'],g['IT']; b,l,n='b'+c,'l'+c,'n'+c; OP=f'U32.is_le(M.gap(), {l})'; BK_=BACK[c]
    WPu=lambda bb: W(Z(**{b:f'pushed({bb}, 0)',n:'0n'}),todo=f'M.wake(Nat.is_eq({n}, 60n), {I}n, todo)')
    SUP=f'B.supply({BK_}n)'
    GIVE=f'B.give({PK}, t, Some{{{I}n}}, Game.East{{}}, {SUP}, {IT}, {W()})'
    gv=lambda m: f'given{c}({m}, {za()}, {WA})'
    s=f'''
def given{c}(ok: Bool, {zp()}, {WP}) -> Maybe<&2, B.Work>:
  match ok:
    case True{{}}:
      Some{{{WPu(b)}}}
    case False{{}}:
      None{{}}

# The feed hands an item to belt {I} when its entrance is open and it holds fewer than three.
def feed{c}.at(open: Bool, {b}: Pos, {zp(b)}, +er: {{{OP} == open : Bool}}, {ENV}, {WP}) ->
    {{{GIVE} == {gv(f'can(open, {b})')} : Maybe<&2, B.Work>}}:
  match open {b}:
'''
    for o in ('True{}','False{}'):
        for k in PB:
            bb=val(k); w=W(Z(**{b:bb})); G_=f'given{c}({"True{}" if o[0]=="T" and k!="P3" else "False{}"}, {za(**{b:bb})}, {WA})'
            bi=f'B.belt_in(_ && True{{}}, load({IT}, {bb}), {IT}, 0, {l})'
            s+=f'''    case {o} {PB[k][0]}:
      %Equal.sym(Bool, {OP}, {o}, er) : {{B.sent(B.taken({bi}), {PK}, t, Some{{{I}n}}, Game.East{{}}, {SUP}, {IT}, {w}) == {G_} : Maybe<&2, B.Work>}}
'''
            if o[0]=='T' and k!='P3': s+=f'''      %Equal.sym(Bool, {OP}, {o}, er) : {{Some{{B.stored({bi}, Nat.is_eq({n}, 60n), Some{{{I}n}}, {w})}} == {G_} : Maybe<&2, B.Work>}}
'''
            s+='      {==}\n'
    OTHP=zp(b,n); OTHA=za(b,n); DP='+done: +List<Nat>, +sold: Nat, +lost: Bool'; DA='done, sold, lost'
    FO=lambda f_: f'fill_of{c}({f_}, {OTHA}, {DA})'
    MF=f'mfed(Nat.is_le(unit, level) && can({OP}, {b}), {I}n, level, unit, count, {b}, {n}, todo)'
    GO=f'{PK}, t, Some{{{I}n}}, Game.East{{}}, {BK_}n, unit, {IT}'
    F0=f'Fd{{Nat.add(R.num(rate), level), 0n, {b}, {n}, todo}}'
    RG=f'B.ripe_give(RIPE, {PK}, t, Some{{{I}n}}, Game.East{{}}, {SUP}, {IT}, {W()})'
    s+=f'''
def feed{c}({zp()}, {ENV}, {WP}) -> {{{GIVE} == {gv(f'can({OP}, {b})')} : Maybe<&2, B.Work>}}:
  feed{c}.at({OP}, {b}, {za(b)}, {{==}}, {ENVA}, {WA})

def fill_of{c}(f_: Fd, {OTHP}, {DP}) -> B.Fill:
  match f_:
    case Fd{{level, count, b, n, todo}}:
      B.Fill{{level, count, {W(Z(**{b:'b',n:'n'}))}}}

def fed_gave{c}(ok: Bool, +level: Nat, +unit: Nat, +count: Nat, {zp()}, {WP}) ->
    {{B.fed({gv('ok')}, level, unit, count, {W()}) == {FO(f'mfed(ok, {I}n, level, unit, count, {b}, {n}, todo)')} : B.Fill}}:
  match ok:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def fed{c}(ripe: Bool, +level: Nat, +unit: Nat, +count: Nat, {zp()}, {ENV}, {WP}) ->
    {{B.fed({RG.replace('RIPE','ripe')}, level, unit, count, {W()}) ==
     {FO(f'mfed(ripe && can({OP}, {b}), {I}n, level, unit, count, {b}, {n}, todo)')} : B.Fill}}:
  match ripe:
    case False{{}}:
      {{==}}
    case True{{}}:
      %Equal.sym(Maybe<&2, B.Work>, {GIVE}, {gv(f'can({OP}, {b})')}, feed{c}({za()}, {ENVA}, {WA})) :
        {{B.fed(_, level, unit, count, {W()}) == {FO(f'mfed(can({OP}, {b}), {I}n, level, unit, count, {b}, {n}, todo)')} : B.Fill}}
      fed_gave{c}(can({OP}, {b}), level, unit, count, {za()}, {WA})

def fillgo{c}(k: Nat, f_: Fd, {OTHP}, {ENV}, +unit: Nat, {DP}) ->
    {{B.fill.go(k, {GO}, {FO('f_')}) == {FO(f'mfill.go(k, {I}n, {OP}, unit, f_)')} : B.Fill}}:
  match k:
    case 0n:
      {{==}}
    case 1n+k2:
      match f_:
        case Fd{{+level, +count, +{b}, +{n}, +todo}}:
          %Equal.sym(B.Fill, B.fed({RG.replace('RIPE','Nat.is_le(unit, level)')}, level, unit, count, {W()}), {FO(MF)},
            fed{c}(Nat.is_le(unit, level), level, unit, count, {za()}, {ENVA}, {WA})) :
            {{B.fill.go(k2, {GO}, _) == {FO(f'mfill.go(k2, {I}n, {OP}, unit, {MF})')} : B.Fill}}
          fillgo{c}(k2, {MF}, {OTHA}, {ENVA}, unit, {DA})

def capped{c}(f_: Fd, +unit: Nat, {OTHP}, {DP}) -> {{B.capped(unit, {FO('f_')}) == {FO('mcap(unit, f_)')} : B.Fill}}:
  match f_:
    case Fd{{level, count, b, n, todo}}:
      {{==}}

# The whole feed: the backlog grows by the rate, up to six items go in, the backlog is capped.
def fill{c}(+rate: R.Rate, +level: Nat, {zp()}, {ENV}, {WP}) ->
    {{B.fill(B.Feed{{Some{{{I}n}}, Game.East{{}}, {BK_}n, {IT}, rate}}, {PK}, t, level, {W()}) ==
     {FO(f'mfill({I}n, {OP}, R.num(rate), R.den(rate), level, {b}, {n}, todo)')} : B.Fill}}:
  +unit = {{R.den(rate) : Nat}}
  %Equal.sym(B.Fill, B.fill.go(6n, {GO}, {FO(F0)}), {FO(f'mfill.go(6n, {I}n, {OP}, unit, {F0})')}, fillgo{c}(6n, {F0}, {OTHA}, {ENVA}, unit, {DA})) :
    {{B.capped(unit, _) == {FO(f'mfill({I}n, {OP}, R.num(rate), unit, level, {b}, {n}, todo)')} : B.Fill}}
  capped{c}(mfill.go(6n, {I}n, {OP}, unit, {F0}), unit, {OTHA}, {DA})
'''
    emit(s)
# ---- loop ----
WR=W(todo='rest'); WRA='done, rest, sold, lost'
trk=lambda sp,fr,al: f'Some{{B.Track{{{sp}, False{{}}, Game.East{{}}, Some{{{fr}n}}, {al}}}}}'
VIS={}
for i in (0,1):
    VIS[i]=(f'vis{i}({Z()}, {ENVA}, {WRA})',f'Some{{{smelt(i+1,"c")}}}',f'Some{{B.Oven{{True{{}}, g, fu, near{i+1}(e{i+1})}}}}',f'visit{i}({za()}, {ENVA}, {WRA})')
for i,(c,p) in STILL.items(): VIS[i]=(f'St{{{Z()}, {i}n <> done, rest, sold, lost}}',f'Some{{{c}}}',f'Some{{{p}}}',f'visit{i}({za()}, {ENVA}, {WRA})')
for i,c,it,sp,fr in ((3,'o',SIL,18790482,10),(6,'c','M.Coal{}',43003360,2),(7,'s','M.Sand{}',43003360,4)):
    VIS[i]=(f'vis{i}({Z()}, {WRA})',f'Some{{B.Belt{{load({it}, b{c}), l{c}, n{c}}}}}',trk(sp,fr,'False{}'),f'visit{i}(b{c}, {za("b"+c)}, {ENVA}, {WRA})')
for i,fr in ((8,6),(9,7)): VIS[i]=(f'vis{i}({Z()}, {WRA})',f'Some{{B.Belt{{M.Empty{{}}, M.one(), n{i}}}}}',trk(18790482,fr,'True{}'),f'visit{i}({za()}, {ENVA}, {WRA})')
VIS[11]=(f'St{{{Z()}, (11n+j) <> done, rest, sold, True{{}}}}','None{}','None{}',f'visit11(j, {za()}, {ENVA}, {WRA})')
pt=lambda i: '11n+(+j)' if i==11 else '%dn'%i
ix=lambda i: '(11n+j)' if i==11 else '%dn'%i
KS=sorted(VIS)
emit(f'''
# ---- The update loop, in short ----

def mvis(i: Nat, z: Z, {ENV}, {WP}) -> St:
  match i z:
'''+'\n'.join(f'    case {pt(i)} {zpat()}:\n      {VIS[i][0].replace("rest","todo")}' for i in KS)+f'''

def mrun(fuel: Nat, {ENV}, st: St) -> St:
  match fuel:
    case 0n:
      match st:
        case St{{z, done, Nil{{}}, sold, lost}}:
          St{{z, done, Nil{{}}, sold, lost}}
        case St{{z, done, todo, sold, lost}}:
          St{{z, done, todo, sold, True{{}}}}
    case 1n+k:
      match st:
        case St{{z, done, Nil{{}}, sold, lost}}:
          St{{z, done, Nil{{}}, sold, lost}}
        case St{{z, done, Con{{i, rest}}, sold, lost}}:
          mrun(k, {ENVA}, mvis(i, z, {ENVA}, done, rest, sold, lost))

# The model's update loop on this print is the short loop, for every order and fuel.
def run_eq(fuel: Nat, st: St, {ENV}) -> {{B.run(fuel, {PK}, t, wk(st)) == wk(mrun(fuel, {ENVA}, st)) : B.Work}}:
  match fuel:
    case 0n:
      match st:
        case St{{z, done, Nil{{}}, sold, lost}}:
          {{==}}
        case St{{z, done, Con{{i, rest}}, sold, lost}}:
          {{==}}
    case 1n+(+k):
      match st:
        case St{{z, +done, Nil{{}}, +sold, +lost}}:
          {{==}}
'''+'\n'.join(f'''        case St{{{zpat()}, +done, Con{{{pt(i)}, +rest}}, +sold, +lost}}:
          %Equal.sym(B.Work, B.visit({VIS[i][1]}, {VIS[i][2]}, {PK}, t, {ix(i)}, {WR}), wk({VIS[i][0]}), {VIS[i][3]}) :
            {{B.run(k, {PK}, t, _) == wk(mrun(k, {ENVA}, {VIS[i][0]})) : B.Work}}
          run_eq(k, {VIS[i][0]}, {ENVA})''' for i in KS))
FEED1='B.Feed{Some{6n}, Game.East{}, 8n, M.Coal{}, r1}'; FEED2='B.Feed{Some{7n}, Game.East{}, 9n, M.Sand{}, r2}'
O1P,O1A=zp('bc','nc'),za('bc','nc'); O2P,O2A=zp('bs','ns'),za('bs','ns')
MF1='mfill(6n, U32.is_le(M.gap(), lc), R.num(r1), R.den(r1), v1, bc, nc, order)'
MF2='mfill(7n, U32.is_le(M.gap(), ls), R.num(r2), R.den(r2), v2, bs, ns, todo)'
WN=W(done='Nil{}',sold='0n',lost='False{}'); W0_=W(done='Nil{}',todo='order',sold='0n',lost='False{}')
ST0=f'St{{{Z()}, Nil{{}}, todo, 0n, False{{}}}}'; MR=f'mrun(44n, {ENVA}, {ST0})'; REV='List.reverse.go(&2, Nat, done, todo)'
E0=ENV.replace(', +t: B.Tick',''); E0A='g, fu, e1, e2'
D0='Nil{}, 0n, False{}'
PL=f'B.Plant{{{PK}, feeds2(r1, r2)}}'; MT=f'mtick({E0A}, r1, r2, u)'
emit(f'''
# ---- One tick, in short ----

# The whole state: the short cells, the update order, the two backlogs, the
# clock, whether power is on yet, and the fault flag.
type U is Data:
  U{{z: Z, order: +List<Nat>, v1: Nat, v2: Nat, clock: Nat, warm: Bool, fault: Bool}}

def state(u: U) -> B.State:
  match u:
    case U{{z, order, v1, v2, clock, warm, fault}}:
      B.State{{cells(z), order, [v1, v2], clock, warm, fault}}

# A tick's result: the new state, silicon sold, coal and sand taken in.
type Tk is Data:
  Tk{{u: U, sold: Nat, coal: Nat, sand: Nat}}

def fault_of(u: U) -> Bool:
  match u:
    case U{{z, order, v1, v2, clock, warm, fault}}:
      fault

def after_of(k: Tk) -> B.After:
  match k:
    case Tk{{+u, sold, coal, sand}}:
      B.After{{state(u), M.Report{{M.deliver(fault_of(u), sold), coal, sand}}}}

def mt3(st: St, lv1: Nat, lv2: Nat, c1: Nat, c2: Nat, now: Nat, fault: Bool) -> Tk:
  match st:
    case St{{z, done, todo, sold, lost}}:
      Tk{{U{{z, {REV}, lv1, lv2, now, True{{}}, fault || lost}}, sold, c1, c2}}

def mt2(f2: Fd, lv1: Nat, c1: Nat, {O2P}, {ENV}, now: Nat, fault: Bool) -> Tk:
  match f2:
    case Fd{{level, count, bs, ns, todo}}:
      mt3({MR}, lv1, level, c1, count, now, fault)

def mt1(f1: Fd, {O1P}, {E0}, +r2: R.Rate, v2: Nat, +t: B.Tick, now: Nat, fault: Bool) -> Tk:
  match f1:
    case Fd{{level, count, bc, nc, todo}}:
      mt2({MF2}, level, count, {O2A}, {ENVA}, now, fault)

def mtick({E0}, +r1: R.Rate, +r2: R.Rate, u: U) -> Tk:
  match u:
    case U{{{zpat()}, order, v1, v2, +clock, warm, fault}}:
      mt1({MF1}, {O1A}, {E0A}, r2, v2, B.tick_of(B.later(clock), warm), B.later(clock), fault)

def or_false(b: Bool) -> {{b || False{{}} == b : Bool}}:
  match b:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def tick3(st: St, +lv1: Nat, +lv2: Nat, +c1: Nat, +c2: Nat, +now: Nat, +fault: Bool) ->
    {{B.close(B.Pour{{[lv1, lv2], c1, c2, wk(st)}}, now, fault) == after_of(mt3(st, lv1, lv2, c1, c2, now, fault)) : B.After}}:
  match st:
    case St{{{zpat()}, +done, +todo, +sold, +lost}}:
      %Equal.sym(Bool, lost || False{{}}, lost, or_false(lost)) :
        {{B.finish(fault || _, cells({Z()}), {REV}, [lv1, lv2], now, sold, c1, c2) ==
         after_of(Tk{{U{{{Z()}, {REV}, lv1, lv2, now, True{{}}, fault || lost}}, sold, c1, c2}}) : B.After}}
      {{==}}

def tick2(f2: Fd, +lv1: Nat, +c1: Nat, {O2P}, {ENV}, +now: Nat, +fault: Bool, +wold: B.Work) ->
    {{B.close(B.ran({PK}, t, B.absorb(fill_ofs(f2, {O2A}, {D0}), B.Pour{{[lv1], c1, 0n, wold}}, M.Sand{{}})), now, fault) ==
     after_of(mt2(f2, lv1, c1, {O2A}, {ENVA}, now, fault)) : B.After}}:
  match f2:
    case Fd{{+level, +count, +bs, +ns, +todo}}:
      %Equal.sym(B.Work, B.run(44n, {PK}, t, wk({ST0})), wk({MR}), run_eq(44n, {ST0}, {ENVA})) :
        {{B.close(B.Pour{{[lv1, level], c1, count, _}}, now, fault) == after_of(mt3({MR}, lv1, level, c1, count, now, fault)) : B.After}}
      tick3({MR}, lv1, level, c1, count, now, fault)

def tick1(f1: Fd, {O1P}, {E0}, +r2: R.Rate, +v2: Nat, +t: B.Tick, +now: Nat, +fault: Bool, +wold: B.Work) ->
    {{B.close(B.ran({PK}, t, B.pour([{FEED2}], {PK}, t, [v2],
       B.absorb(fill_ofc(f1, {O1A}, {D0}), B.Pour{{Nil{{}}, 0n, 0n, wold}}, M.Coal{{}}))), now, fault) ==
     after_of(mt1(f1, {O1A}, {E0A}, r2, v2, t, now, fault)) : B.After}}:
  match f1:
    case Fd{{+level, +count, +bc, +nc, +todo}}:
      %Equal.sym(B.Fill, B.fill({FEED2}, {PK}, t, v2, {WN}), fill_ofs({MF2}, {O2A}, {D0}), fills(r2, v2, {za()}, {ENVA}, Nil{{}}, todo, 0n, False{{}})) :
        {{B.close(B.ran({PK}, t, B.absorb(_, B.Pour{{[level], count, 0n, {WN}}}, M.Sand{{}})), now, fault) ==
         after_of(mt2({MF2}, level, count, {O2A}, {ENVA}, now, fault)) : B.After}}
      tick2({MF2}, level, count, {O2A}, {ENVA}, now, fault, {WN})

# One tick of the model on this print is one tick of the short machine: for every
# order of the neighbours (e1, e2), craft clock (g, fu), supply (r1, r2) and state.
def tick_eq(u: U, {E0}, +r1: R.Rate, +r2: R.Rate) -> {{B.tick({PL}, state(u)) == after_of({MT}) : B.After}}:
  match u:
    case U{{{zpat()}, +order, +v1, +v2, +clock, +warm, +fault}}:
      +now = {{B.later(clock) : Nat}}
      +t = {{B.tick_of(now, warm) : B.Tick}}
      %Equal.sym(B.Fill, B.fill({FEED1}, {PK}, t, v1, {W0_}), fill_ofc({MF1}, {O1A}, {D0}), fillc(r1, v1, {za()}, {ENVA}, Nil{{}}, order, 0n, False{{}})) :
        {{B.close(B.ran({PK}, t, B.pour([{FEED2}], {PK}, t, [v2], B.absorb(_, B.Pour{{Nil{{}}, 0n, 0n, {W0_}}}, M.Coal{{}}))), now, fault) ==
         after_of(mt1({MF1}, {O1A}, {E0A}, r2, v2, t, now, fault)) : B.After}}
      tick1({MF1}, {O1A}, {E0A}, r2, v2, t, now, fault, {W0_})
''')
RUNP='Run{Env{+g, +fu, +e1, +e2, +r1, +r2}, +u}'
emit(f'''
# ---- The short machine and the model, side by side ----

# What stays fixed: the craft clock's gain and full mark, the neighbour orders,
# the two supplies per tick.
type Env is Data:
  Env{{g: U32, fu: U32, e1: Bool, e2: Bool, r1: R.Rate, r2: R.Rate}}

type Run is Data:
  Run{{e: Env, u: U}}

def u_of(k: Tk) -> U:
  match k:
    case Tk{{u, sold, coal, sand}}:
      u

def mreport(x: Run) -> Tk:
  match x:
    case {RUNP}:
      {MT}

def mstep(x: Run) -> Run:
  match x:
    case {RUNP}:
      Run{{Env{{{E0A}, r1, r2}}, u_of({MT})}}

def msold(k: Tk) -> Nat:
  match k:
    case Tk{{u, sold, coal, sand}}:
      M.deliver(fault_of(u), sold)

def mcoal(k: Tk) -> Nat:
  match k:
    case Tk{{u, sold, coal, sand}}:
      coal

def msand(k: Tk) -> Nat:
  match k:
    case Tk{{u, sold, coal, sand}}:
      sand

# The model's state for a state of the short machine.
def emb(x: Run) -> B.Live:
  match x:
    case Run{{Env{{{E0A}, r1, r2}}, u}}:
      B.Live{{{PL}, state(u)}}

def after_tk(k: Tk, +m: B.Plant) -> {{B.after(m, after_of(k)) == B.Live{{m, state(u_of(k))}} : B.Live}}:
  match k:
    case Tk{{u, sold, coal, sand}}:
      {{==}}

# A step of the model is a step of the short machine.
def step_eq(+x: Run) -> {{B.step(emb(x)) == emb(mstep(x)) : B.Live}}:
  match x:
    case {RUNP}:
      %Equal.sym(B.After, B.tick({PL}, state(u)), after_of({MT}), tick_eq(u, {E0A}, r1, r2)) :
        {{B.after({PL}, _) == B.Live{{{PL}, state(u_of({MT}))}} : B.Live}}
      after_tk({MT}, {PL})
''')
for nm,fn in (('silicon','msold'),('coal','mcoal'),('sand','msand')):
    emit(f'''
def {nm}_of(k: Tk) -> {{M.{nm}_in(B.report_of(after_of(k))) == {fn}(k) : Nat}}:
  match k:
    case Tk{{+u, sold, coal, sand}}:
      {{==}}

def {nm}_eq(x: Run) -> {{B.{nm}(emb(x)) == {fn}(mreport(x)) : Nat}}:
  match x:
    case {RUNP}:
      %Equal.sym(B.After, B.tick({PL}, state(u)), after_of({MT}), tick_eq(u, {E0A}, r1, r2)) :
        {{M.{nm}_in(B.report_of(_)) == {fn}({MT}) : Nat}}
      {nm}_of({MT})
''')
emit(f'''
def z0() -> Z:
  Z{{Sk{{0n, 0n, False{{}}}}, Sk{{0n, 0n, False{{}}}}, 0n, 0, 0n, 0n, 0, 0n, P0{{}}, M.one(), 0n, P0{{}}, M.one(), 0n, P0{{}}, M.one(), 0n, 0n, 0n}}

def u0() -> U:
  U{{z0(), [0n, 1n, 3n, 6n, 7n, 8n, 9n, 10n], 0n, 0n, 0n, False{{}}, False{{}}}}

def run0(+t: M.Timing, +l: B.Luck, c: R.Rate, s: R.Rate) -> Run:
  Run{{Env{{gain_of(t), full_of(t), turn1(l), turn2(l), R.per_tick(c), R.per_tick(s)}}, u0()}}

def started(l: B.Luck, +c: R.Rate, +s: R.Rate) ->
    {{B.start(B.site(two_fed(c, s)), l, Bool.not(B.placed(two_fed(c, s))) || B.dock_short(B.site(two_fed(c, s)), l)) == state(u0()) : B.State}}:
  match l:
    case B.Luck{{o, u}}:
      {{==}}

# The model's start state for this print, for every timing, luck and supply.
def init_eq(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) -> {{B.init(B.Job{{two_fed(c, s), t, l}}) == emb(run0(t, l, c, s)) : B.Live}}:
  %Equal.sym(B.Plant, B.compile(B.Job{{two_fed(c, s), t, l}}), B.Plant{{parts(gain_of(t), full_of(t), turn1(l), turn2(l)), feeds2(R.per_tick(c), R.per_tick(s))}}, compiled(t, l, c, s)) :
    {{B.Live{{_, B.start(B.site(two_fed(c, s)), l, Bool.not(B.placed(two_fed(c, s))) || B.dock_short(B.site(two_fed(c, s)), l))}} == emb(run0(t, l, c, s)) : B.Live}}
  %Equal.sym(B.State, B.start(B.site(two_fed(c, s)), l, Bool.not(B.placed(two_fed(c, s))) || B.dock_short(B.site(two_fed(c, s)), l)), state(u0()), started(l, c, s)) :
    {{B.Live{{B.Plant{{parts(gain_of(t), full_of(t), turn1(l), turn2(l)), feeds2(R.per_tick(c), R.per_tick(s))}}, _}} == emb(run0(t, l, c, s)) : B.Live}}
  {{==}}

# ---- The dial of P8 ----

def udial(u: U) -> T.Dial:
  match u:
    case U{{Z{{kc, ks, {', '.join(FL[6:])}}}, order, v1, v2, clock, warm, fault}}:
      T.Dial{{fault, [p1, p2]}}

def mdial(x: Run) -> T.Dial:
  match x:
    case Run{{e, u}}:
      udial(u)

def dial_eq(x: Run) -> {{L.dial(emb(x)) == mdial(x) : T.Dial}}:
  match x:
    case Run{{Env{{{E0A}, r1, r2}}, U{{Z{{Sk{{a1, a2, f}}, Sk{{s1, s2, h}}, {', '.join(FL[6:])}}}, order, v1, v2, clock, warm, fault}}}}:
      {{==}}

def mwork(+x: Run) -> Nat:
  T.work_on(~Run, ~mstep, ~mdial, x)

def work_eq(+x: Run) -> {{T.work_on(~B.Live, ~B.step, ~L.dial, emb(x)) == mwork(x) : Nat}}:
  %Equal.sym(B.Live, B.step(emb(x)), emb(mstep(x)), step_eq(x)) : {{T.between(M.Float{{}}, L.dial(emb(x)), L.dial(_)) == mwork(x) : Nat}}
  %Equal.sym(T.Dial, L.dial(emb(mstep(x))), mdial(mstep(x)), dial_eq(mstep(x))) : {{T.between(M.Float{{}}, L.dial(emb(x)), _) == mwork(x) : Nat}}
  %Equal.sym(T.Dial, L.dial(emb(x)), mdial(x), dial_eq(x)) : {{T.between(M.Float{{}}, _, mdial(mstep(x))) == mwork(x) : Nat}}
  {{==}}

# Whatever is counted per tick, the model's total over n ticks is the short machine's.
def made_eq(~a: B.Live -> Nat, ~b: Run -> Nat, ~same: @+x:Run -> {{a(emb(x)) == b(x) : Nat}}, n: Nat, +x: Run) ->
    {{C.made(~B.Live, ~B.step, ~a, n, emb(x)) == C.made(~Run, ~mstep, ~b, n, x) : Nat}}:
  match n:
    case 0n:
      {{==}}
    case 1n+(+p):
      %Equal.sym(Nat, a(emb(x)), b(x), same(x)) :
        {{Nat.add(_, C.made(~B.Live, ~B.step, ~a, p, B.step(emb(x)))) == Nat.add(b(x), C.made(~Run, ~mstep, ~b, p, mstep(x))) : Nat}}
      %Equal.sym(B.Live, B.step(emb(x)), emb(mstep(x)), step_eq(x)) :
        {{Nat.add(b(x), C.made(~B.Live, ~B.step, ~a, p, _)) == Nat.add(b(x), C.made(~Run, ~mstep, ~b, p, mstep(x))) : Nat}}
      Equal.cong(Nat, Nat, m => Nat.add(b(x), m), C.made(~B.Live, ~B.step, ~a, p, emb(mstep(x))), C.made(~Run, ~mstep, ~b, p, mstep(x)),
        made_eq(~a, ~b, ~same, p, mstep(x)))
''')
text = open(os.path.join(HERE, 'head.bend')).read().rstrip('\n') + '\n' + PLANT + '\n' + '\n'.join(out)
tail = os.path.join(HERE, 'tail.bend')
if os.path.exists(tail): text += '\n' + open(tail).read()
path = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, '..', '..', 'model', 'TwoRuns.bend')
open(path, 'w').write(text)
print(len(text.split('\n')), 'lines')
