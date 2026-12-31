FL=['a1','a2','a3','fl','s1','s2','s3','fs','bl','bs','k1','k2','k3','o1','o2','n10','n11']
TY={f:('Bl' if f in('bl','bs','o1','o2') else 'Kl' if f in ('k1','k2','k3') else 'Bool' if f in('fl','fs') else 'Nat') for f in FL}
def Z(**k):
    v=lambda f:k.get(f,f)
    return 'Z{Pot{%s}, Pot{%s}, %s}'%(', '.join(map(v,FL[:4])),', '.join(map(v,FL[4:8])),', '.join(map(v,FL[8:])))
def zp(*skip): return ', '.join('+%s: %s'%(f,TY[f]) for f in FL if f not in skip)
def za(*skip,**k): return ', '.join(k.get(f,f) for f in FL if f not in skip)
def zpat(**k):
    v=lambda f:k.get(f,'+'+f)
    return 'Z{Pot{%s}, Pot{%s}, %s}'%(', '.join(map(v,FL[:4])),', '.join(map(v,FL[4:8])),', '.join(map(v,FL[8:])))
ENV='+e: Gear, +t: B.Tick'; ENVA='e, t'
WP='+done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool'; WA='done, todo, sold, lost'
PK='parts(e)'
def W(z=None,done='done',todo='todo',sold='sold',lost='lost'): return 'work(%s, %s, %s, %s, %s)'%(z or Z(),done,todo,sold,lost)
MW='Maybe<&2, G.Work>'
emit('''
# ---- The state, in short ----

# Item counts of A, B and C, and which side a gate serves next.
type Pot is Data:
  Pot{x: Nat, y: Nat, w: Nat, f: Bool}

# A mixer's blast compound, progress, and where its next search of the neighbours starts.
type Kl is Data:
  Kl{m: Nat, p: U32, t: Nat}

# A belt's items, lowest position and idle ticks.
type Bl is Data:
  Bl{b: Two.Pos, lo: U32, n: Nat}

def kl_m(k: Kl) -> Nat:
  match k:
    case Kl{m, p, t}:
      m

def kl_p(k: Kl) -> U32:
  match k:
    case Kl{m, p, t}:
      p

def kl_t(k: Kl) -> Nat:
  match k:
    case Kl{m, p, t}:
      t

def bl_b(k: Bl) -> Two.Pos:
  match k:
    case Bl{b, lo, n}:
      b

def bl_lo(k: Bl) -> U32:
  match k:
    case Bl{b, lo, n}:
      lo

def bl_n(k: Bl) -> Nat:
  match k:
    case Bl{b, lo, n}:
      n

# kl, ks: lead and sand in the mixers. bl, bs: their belts. n10, n11: idle ticks of the belts behind.
type Z is Data:
  Z{kl: Pot, ks: Pot, bl: Bl, bs: Bl, k1: Kl, k2: Kl, k3: Kl, o1: Bl, o2: Bl, n10: Nat, n11: Nat}

def load(+i: Nat, b: Two.Pos) -> G.Load:
  match b:
    case Two.P0{}:
      G.Empty{}
    case Two.P1{p}:
      G.One{i, p}
    case Two.P2{p, q}:
      G.Two{i, p, i, q}
    case Two.P3{p, q, r}:
      G.Three{i, p, i, q, i, r}

def craft(a: Nat, s: Nat, +k: Kl) -> G.Cell:
  G.Craft{Rs.blast_mixer(), [a, kl_m(k), s], kl_p(k), kl_t(k)}

def strip(+i: Nat, +b: Bl) -> G.Cell:
  G.Belt{load(i, bl_b(b)), bl_lo(b), bl_n(b)}

def bare(n: Nat) -> G.Cell:
  G.Belt{G.Empty{}, M.one(), n}

def flip_o(f: Bool) -> G.Cell:
  G.Flips{False{}, False{}, False{}, f}

def flip_s(f: Bool) -> G.Cell:
  G.Flips{False{}, f, False{}, False{}}

def cells(z: Z) -> +List<G.Cell>:
  match z:
    case Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}:
      [craft(a1, s1, k1), craft(a2, s2, k2), craft(a3, s3, k3), strip(1n, o1), strip(1n, o2), flip_o(fs), flip_s(fl), G.Still{},
       strip(0n, bl), strip(2n, bs), bare(n10), bare(n11), G.Still{}, G.Still{}]

# The work of a tick: no wrong item has left.
def work(z: Z, done: +List<Nat>, todo: +List<Nat>, sold: Nat, lost: Bool) -> G.Work:
  G.Work{cells(z), done, todo, sold, False{}, lost}

type St is Data:
  St{z: Z, done: +List<Nat>, todo: +List<Nat>, sold: Nat, lost: Bool}

def wk(x: St) -> G.Work:
  match x:
    case St{z, done, todo, sold, lost}:
      work(z, done, todo, sold, lost)

# ---- An item at the end of a supply belt, in short ----

# r1, r2, r3: A, B and C have room.
def lead_o(r1: Bool, r2: Bool, k: Pot, f: Bool) -> Maybe<&2, Pot>:
  match r1 r2 k:
    case True{} v Pot{x, y, w, g}:
      Some{Pot{1n+x, y, w, f}}
    case False{} True{} Pot{x, y, w, g}:
      Some{Pot{x, 1n+y, w, f}}
    case False{} False{} k:
      None{}

def lead_if(r1: Bool, r2: Bool, r3: Bool, k: Pot) -> Maybe<&2, Pot>:
  match r1 r2 r3 k:
    case v1 v2 False{} Pot{x, y, w, +f}:
      lead_o(v1, v2, Pot{x, y, w, f}, f)
    case False{} False{} True{} Pot{x, y, w, f}:
      Some{Pot{x, y, 1n+w, f}}
    case v1 v2 True{} Pot{x, y, w, False{}}:
      Some{Pot{x, y, 1n+w, True{}}}
    case v1 v2 True{} Pot{x, y, w, True{}}:
      lead_o(v1, v2, Pot{x, y, w, True{}}, False{})

def sand_if(r1: Bool, r2: Bool, r3: Bool, k: Pot) -> Maybe<&2, Pot>:
  match r1 r2 r3 k:
    case v1 True{} v3 Pot{x, y, w, f}:
      Some{Pot{x, 1n+y, w, f}}
    case True{} False{} True{} Pot{x, y, w, False{}}:
      Some{Pot{1n+x, y, w, True{}}}
    case True{} False{} True{} Pot{x, y, w, True{}}:
      Some{Pot{x, y, 1n+w, False{}}}
    case True{} False{} False{} Pot{x, y, w, f}:
      Some{Pot{1n+x, y, w, f}}
    case False{} False{} True{} Pot{x, y, w, f}:
      Some{Pot{x, y, 1n+w, f}}
    case False{} False{} False{} k:
      None{}

def lead_in(+k: Pot) -> Maybe<&2, Pot>:
  match k:
    case Pot{+x, +y, +w, f}:
      lead_if(Nat.is_lt(x, 10n), Nat.is_lt(y, 10n), Nat.is_lt(w, 10n), Pot{x, y, w, f})

def sand_in(+k: Pot) -> Maybe<&2, Pot>:
  match k:
    case Pot{+x, +y, +w, f}:
      sand_if(Nat.is_lt(x, 10n), Nat.is_lt(y, 10n), Nat.is_lt(w, 10n), Pot{x, y, w, f})

# lead: the item is lead, not sand.
def through(lead: Bool, +k: Pot) -> Maybe<&2, Pot>:
  match lead:
    case True{}:
      lead_in(k)
    case False{}:
      sand_in(k)

# ---- A supply belt, in short ----

type Out is Data:
  Out{k: Pot, b: Two.Pos, lo: U32}

def at1(end: Bool, g: Maybe<&2, Pot>, k: Pot, +p: U32) -> Out:
  match end g:
    case True{} Some{j}:
      Out{j, Two.P0{}, M.one()}
    case _ _:
      Out{k, Two.P1{p}, p}

def mv1(+l: Bool, +k: Pot, +p: U32) -> Out:
  at1(U32.is_le(M.one(), p), through(l, k), k, p)

def stay2(k: Pot, +p: U32, +q: U32) -> Out:
  Out{k, Two.P2{p, q}, M.lower(p, q)}

def at2(+l: Bool, end: Bool, g: Maybe<&2, Pot>, k: Pot, +p: U32, +q: U32) -> Out:
  match end g:
    case True{} Some{j}:
      mv1(l, j, M.lead(q, 43003360, M.one()))
    case _ _:
      stay2(k, p, M.follow(q, p, 43003360, M.one()))

def mv2(+l: Bool, +k: Pot, +p: U32, +q: U32) -> Out:
  at2(l, U32.is_le(M.one(), p), through(l, k), k, p, q)

def stay3(k: Pot, +p: U32, +q: U32, +r: U32) -> Out:
  Out{k, Two.P3{p, q, r}, M.lower(M.lower(p, q), r)}

def stay3q(k: Pot, +p: U32, +q: U32, +r: U32) -> Out:
  stay3(k, p, q, M.follow(r, q, 43003360, M.one()))

def at3(+l: Bool, end: Bool, g: Maybe<&2, Pot>, k: Pot, +p: U32, +q: U32, +r: U32) -> Out:
  match end g:
    case True{} Some{j}:
      mv2(l, j, M.lead(q, 43003360, M.one()), r)
    case _ _:
      stay3q(k, p, M.follow(q, p, 43003360, M.one()), r)

def mv3(+l: Bool, +k: Pot, +p: U32, +q: U32, +r: U32) -> Out:
  at3(l, U32.is_le(M.one(), p), through(l, k), k, p, q, r)

# The order after a belt's update: a belt that fell asleep leaves it.
def rest(gone: Bool, z: Z, k: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat, lost: Bool) -> St:
  match gone:
    case True{}:
      St{z, done, M.swap(todo), sold, lost}
    case False{}:
      St{z, k <> done, todo, sold, lost}
''')
