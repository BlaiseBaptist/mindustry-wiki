A4=['a1','a2','a3','a4']; S4=['s1','s2','s3','s4']
FL=A4+['fl']+S4+['fs','bl','bs','k1','k2','k3','k4','o1','o2','n11','n12']
TY={f:('Bl' if f in('bl','bs','o1','o2') else 'Kl' if f in ('k1','k2','k3','k4') else 'Bool' if f in('fl','fs') else 'Nat') for f in FL}
def zf(v): return 'Z{Pot{%s}, Pot{%s}, %s}'%(', '.join(map(v,FL[:5])),', '.join(map(v,FL[5:10])),', '.join(map(v,FL[10:])))
def Z(**k): return zf(lambda f:k.get(f,f))
def zpat(**k): return zf(lambda f:k.get(f,'+'+f))
def zp(*skip): return ', '.join('+%s: %s'%(f,TY[f]) for f in FL if f not in skip)
def za(*skip,**k): return ', '.join(k.get(f,f) for f in FL if f not in skip)
ENV='+e: Gear, +t: B.Tick'; ENVA='e, t'
WP='+done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool'; WA='done, todo, sold, lost'
PK='parts(e)'
def W(z=None,done='done',todo='todo',sold='sold',lost='lost'): return 'work(%s, %s, %s, %s, %s)'%(z or Z(),done,todo,sold,lost)
MW='Maybe<&2, G.Work>'
TF={True:'True{}',False:'False{}'}; VS=['x','y','w','v']
def side(c,r,fv):
    """Where an item goes: (kiln, the gate's next side, whether it passes both gates). c: l lead, s sand. r: room in A to D."""
    if c=='l': near,far,front=0,(3 if r[3] else 2 if r[2] else None),1
    else: near,far,front=2,(1 if r[1] else 0 if r[0] else None),3
    n=r[near]; f=far is not None
    # lead: A before the other gate, sand: the other gate before C
    if n and f:
        first=not fv; return ((near,True,False) if first==(c=='l') else (far,True,True))
    if n: return near,False,False
    if f: return far,False,True
    return (front if r[front] else None),False,False
rooms=list(itertools.product((True,False),repeat=4))
def table(c):
    s=''
    for r in rooms:
        pr=' '.join(TF[v] for v in r)
        two=side(c,r,False)[1]
        for fv in ((False,True) if two else (None,)):
            i,turn,_=side(c,r,bool(fv)); f=TF[fv] if two else 'f'
            if i is None: s+=f'    case {pr} k:\n      None{{}}\n'; continue
            nf=TF[not fv] if two else 'f'
            s+=f'    case {pr} Pot{{x, y, w, v, {f}}}:\n      Some{{Pot{{{", ".join(("1n+" if j==i else "")+VS[j] for j in N4)}, {nf}}}}}\n'
    return s
emit(f'''
# ---- The state, in short ----

# Item counts of A, B, C and D, and which side a gate serves next.
type Pot is Data:
  Pot{{x: Nat, y: Nat, w: Nat, v: Nat, f: Bool}}

# kl, ks: lead and sand in the kilns. bl, bs: their belts. n11, n12: idle ticks of the belts behind.
type Z is Data:
  Z{{kl: Pot, ks: Pot, bl: Bl, bs: Bl, k1: Kl, k2: Kl, k3: Kl, k4: Kl, o1: Bl, o2: Bl, n11: Nat, n12: Nat}}

def flip(f: Bool) -> G.Cell:
  G.Flips{{False{{}}, False{{}}, False{{}}, f}}

def cells(z: Z) -> +List<G.Cell>:
  match z:
    case {zf(lambda f:f)}:
      [craft(a1, s1, k1), craft(a2, s2, k2), craft(a3, s3, k3), craft(a4, s4, k4), strip(1n, o1), strip(1n, o2), strip(0n, bl), strip(2n, bs),
       flip(fl), flip(fs), G.Still{{}}, bare(n11), bare(n12), G.Still{{}}, G.Still{{}}]

# The work of a tick: no wrong item has left.
def work(z: Z, done: +List<Nat>, todo: +List<Nat>, sold: Nat, lost: Bool) -> G.Work:
  G.Work{{cells(z), done, todo, sold, False{{}}, lost}}

type St is Data:
  St{{z: Z, done: +List<Nat>, todo: +List<Nat>, sold: Nat, lost: Bool}}

def wk(x: St) -> G.Work:
  match x:
    case St{{z, done, todo, sold, lost}}:
      work(z, done, todo, sold, lost)

# ---- An item at the end of a supply belt, in short ----

# r1 to r4: A, B, C and D have room.
def lead_if(r1: Bool, r2: Bool, r3: Bool, r4: Bool, k: Pot) -> Maybe<&2, Pot>:
  match r1 r2 r3 r4 k:
{table('l')}
def sand_if(r1: Bool, r2: Bool, r3: Bool, r4: Bool, k: Pot) -> Maybe<&2, Pot>:
  match r1 r2 r3 r4 k:
{table('s')}
def lead_in(+k: Pot) -> Maybe<&2, Pot>:
  match k:
    case Pot{{+x, +y, +w, +v, f}}:
      lead_if(Nat.is_lt(x, 10n), Nat.is_lt(y, 10n), Nat.is_lt(w, 10n), Nat.is_lt(v, 10n), Pot{{x, y, w, v, f}})

def sand_in(+k: Pot) -> Maybe<&2, Pot>:
  match k:
    case Pot{{+x, +y, +w, +v, f}}:
      sand_if(Nat.is_lt(x, 10n), Nat.is_lt(y, 10n), Nat.is_lt(w, 10n), Nat.is_lt(v, 10n), Pot{{x, y, w, v, f}})
''')
s3=open(os.path.join(HERE,'..','three','trio_state.py')).read()
i=s3.index('# lead: the item is lead'); emit(s3[i:s3.rindex("''')")])
