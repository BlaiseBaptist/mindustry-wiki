import Base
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

def tile(b: G.Block, x: Nat, y: Nat, d: Game.Rot) -> G.Tile:
  G.Tile{b, x, y, d, None{}, None{}, []}

def three_fed(+lead: R.Rate, +sand: R.Rate) -> G.Design:
  G.Design{G.Layout{6n, 3n, [
      tile(G.Factory{Rs.blast_mixer()}, 0n, 0n, Game.East{}),
      tile(G.Factory{Rs.blast_mixer()}, 2n, 1n, Game.East{}),
      tile(G.Factory{Rs.blast_mixer()}, 4n, 0n, Game.East{}),
      tile(G.Conveyor{}, 0n, 2n, Game.North{}),
      tile(G.Titanium{}, 4n, 2n, Game.North{}),
      tile(G.Overflow{}, 2n, 0n, Game.East{}),
      G.Tile{G.Sorter{}, 3n, 0n, Game.East{}, Some{2n}, None{}, []},
      G.Tile{G.Node{}, 1n, 2n, Game.East{}, None{}, None{}, [Game.Link{4n, 0n}]}]},
    [G.Inlet{3n, 0n, Game.South{}, 0n, lead},
     G.Inlet{2n, 0n, Game.South{}, 2n, sand}],
    [P.Outlet{0n, 2n, Game.North{}}, P.Outlet{4n, 2n, Game.North{}}],
    [Game.Link{1n, 2n}]}

# The site: the print, 4 up and 4 right of the layout's origin, and what stands outside.
def places() -> +List<G.Tile>:
  [tile(G.Factory{Rs.blast_mixer()}, 4n, 4n, Game.East{}), tile(G.Factory{Rs.blast_mixer()}, 6n, 5n, Game.East{}), tile(G.Factory{Rs.blast_mixer()}, 8n, 4n, Game.East{}),
   tile(G.Conveyor{}, 4n, 6n, Game.North{}), tile(G.Titanium{}, 8n, 6n, Game.North{}), tile(G.Overflow{}, 6n, 4n, Game.East{}),
   G.Tile{G.Sorter{}, 7n, 4n, Game.East{}, Some{2n}, None{}, []}, G.Tile{G.Node{}, 5n, 6n, Game.East{}, None{}, None{}, [Game.Link{8n, 4n}]},
   tile(G.Titanium{}, 7n, 3n, Game.North{}), tile(G.Titanium{}, 6n, 3n, Game.North{}), tile(G.Conveyor{}, 7n, 2n, Game.North{}),
   tile(G.Conveyor{}, 6n, 2n, Game.North{}), tile(G.Void{}, 4n, 7n, Game.North{}), tile(G.Void{}, 8n, 7n, Game.North{})]

def feeds2(r1: R.Rate, r2: R.Rate) -> +List<G.Feed>:
  [G.Feed{Some{8n}, Game.North{}, 10n, 0n, r1}, G.Feed{Some{9n}, Game.North{}, 11n, 2n, r2}]

# ---- A mixer's neighbours, by names ----

# Neighbour c of mixer k: 0 is its outlet belt, the only one that takes blast compound.
def way_at(k: Nat, c: Nat) -> B.Way:
  match k:
    case 0n:
      match c:
        case 0n:
          B.Way{3n, Game.North{}}
        case 1n:
          B.Way{1n, Game.East{}}
        case 2n:
          B.Way{5n, Game.East{}}
        case _:
          B.Way{7n, Game.North{}}
    case 1n:
      match c:
        case 0n:
          B.Way{4n, Game.East{}}
        case 1n:
          B.Way{0n, Game.West{}}
        case 2n:
          B.Way{2n, Game.East{}}
        case 3n:
          B.Way{5n, Game.South{}}
        case 4n:
          B.Way{6n, Game.South{}}
        case _:
          B.Way{7n, Game.West{}}
    case _:
      match c:
        case 0n:
          B.Way{4n, Game.North{}}
        case 1n:
          B.Way{1n, Game.West{}}
        case _:
          B.Way{6n, Game.West{}}

def ways_of(+k: Nat, cs: +List<Nat>) -> +List<B.Way>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{c, r}:
      way_at(k, c) <> ways_of(k, r)

def nth_n(cs: +List<Nat>, n: Nat) -> Maybe<&2, Nat>:
  match cs:
    case Nil{}:
      None{}
    case Con{h, Nil{}}:
      Some{h}
    case Con{h, t}:
      match n:
        case 0n:
          Some{h}
        case 1n+p:
          nth_n(t, p)

def drop_n(cs: +List<Nat>, n: Nat) -> +List<Nat>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{h, Nil{}}:
      Nil{}
    case Con{h, t}:
      match n:
        case 0n:
          t
        case 1n+p:
          h <> drop_n(t, p)

def cons_n(w: Maybe<&2, Nat>, cs: +List<Nat>) -> +List<Nat>:
  match w:
    case None{}:
      cs
    case Some{x}:
      x <> cs

def perm(codes: +List<Nat>, +cs: +List<Nat>) -> +List<Nat>:
  match codes:
    case Nil{}:
      cs
    case Con{+c, r}:
      cons_n(nth_n(cs, c), perm(r, drop_n(cs, c)))

def mway(+k: Nat, w: Maybe<&2, Nat>) -> Maybe<&2, B.Way>:
  match w:
    case None{}:
      None{}
    case Some{c}:
      Some{way_at(k, c)}

def nth_ways(r: +List<Nat>, n: Nat, +k: Nat, +c: Nat) -> {B.nth(ways_of(k, c <> r), n) == mway(k, nth_n(c <> r, n)) : Maybe<&2, B.Way>}:
  match r:
    case Nil{}:
      {==}
    case Con{c2, r2}:
      match n:
        case 0n:
          {==}
        case 1n+p:
          nth_ways(r2, p, k, c2)

def drop_ways(r: +List<Nat>, n: Nat, +k: Nat, +c: Nat) -> {B.drop(ways_of(k, c <> r), n) == ways_of(k, drop_n(c <> r, n)) : +List<B.Way>}:
  match r:
    case Nil{}:
      {==}
    case Con{+c2, +r2}:
      match n:
        case 0n:
          {==}
        case 1n+(+p):
          %Equal.sym(+List<B.Way>, B.drop(ways_of(k, c2 <> r2), p), ways_of(k, drop_n(c2 <> r2, p)), drop_ways(r2, p, k, c2)) :
            {way_at(k, c) <> _ == way_at(k, c) <> ways_of(k, drop_n(c2 <> r2, p)) : +List<B.Way>}
          {==}

def cons_ways(x: Maybe<&2, Nat>, +k: Nat, +ys: +List<Nat>) -> {B.cons_way(mway(k, x), ways_of(k, ys)) == ways_of(k, cons_n(x, ys)) : +List<B.Way>}:
  match x:
    case None{}:
      {==}
    case Some{c}:
      {==}

# permute on a mixer's neighbours is perm on their names.
def perm_ways(cs: +List<Nat>, +k: Nat, ks: +List<Nat>) -> {B.permute(cs, ways_of(k, ks)) == ways_of(k, perm(cs, ks)) : +List<B.Way>}:
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      match ks:
        case Nil{}:
          perm_ways(r, k, Nil{})
        case Con{+h, +t}:
          %Equal.sym(Maybe<&2, B.Way>, B.nth(ways_of(k, h <> t), c), mway(k, nth_n(h <> t, c)), nth_ways(t, c, k, h)) :
            {B.cons_way(_, B.permute(r, B.drop(ways_of(k, h <> t), c))) == ways_of(k, cons_n(nth_n(h <> t, c), perm(r, drop_n(h <> t, c)))) : +List<B.Way>}
          %Equal.sym(+List<B.Way>, B.drop(ways_of(k, h <> t), c), ways_of(k, drop_n(h <> t, c)), drop_ways(t, c, k, h)) :
            {B.cons_way(mway(k, nth_n(h <> t, c)), B.permute(r, _)) == ways_of(k, cons_n(nth_n(h <> t, c), perm(r, drop_n(h <> t, c)))) : +List<B.Way>}
          %Equal.sym(+List<B.Way>, B.permute(r, ways_of(k, drop_n(h <> t, c))), ways_of(k, perm(r, drop_n(h <> t, c))), perm_ways(r, k, drop_n(h <> t, c))) :
            {B.cons_way(mway(k, nth_n(h <> t, c)), _) == ways_of(k, cons_n(nth_n(h <> t, c), perm(r, drop_n(h <> t, c)))) : +List<B.Way>}
          cons_ways(nth_n(h <> t, c), k, perm(r, drop_n(h <> t, c)))

# ---- The blocks ----

# What stays fixed: the craft clock's gain and full mark, and the order in which each mixer sees its neighbours.
type Gear is Data:
  Gear{g: U32, fu: U32, ka: +List<Nat>, kb: +List<Nat>, kc: +List<Nat>}

def fast() -> U32:
  43003360

def slow() -> U32:
  18790482

def track(+s: U32, to: Nat, al: Bool) -> G.Part:
  G.Track{s, False{}, Game.North{}, Some{to}, al}

def near_o() -> B.Four:
  B.Four{Some{6n}, Some{1n}, Some{0n}, Some{9n}}

def near_s() -> B.Four:
  B.Four{Some{2n}, Some{1n}, Some{5n}, Some{8n}}

def gain(e: Gear) -> U32:
  match e:
    case Gear{g, fu, ka, kb, kc}:
      g

def mark(e: Gear) -> U32:
  match e:
    case Gear{g, fu, ka, kb, kc}:
      fu

def nest_a(e: Gear) -> +List<Nat>:
  match e:
    case Gear{g, fu, ka, kb, kc}:
      ka

def nest_b(e: Gear) -> +List<Nat>:
  match e:
    case Gear{g, fu, ka, kb, kc}:
      kb

def nest_c(e: Gear) -> +List<Nat>:
  match e:
    case Gear{g, fu, ka, kb, kc}:
      kc

def oven_at(+e: Gear, near: +List<B.Way>) -> G.Part:
  G.Oven{True{}, True{}, gain(e), mark(e), near}

def parts(+e: Gear) -> +List<G.Part>:
  [oven_at(e, ways_of(0n, nest_a(e))), oven_at(e, ways_of(1n, nest_b(e))), oven_at(e, ways_of(2n, nest_c(e))),
   track(18790482, 12n, False{}), track(43003360, 13n, False{}), G.Gate{B.Over{}, None{}, near_o()}, G.Gate{B.Sort{}, Some{2n}, near_s()}, G.Fixed{},
   track(43003360, 6n, False{}), track(43003360, 5n, False{}), track(18790482, 8n, True{}), track(18790482, 9n, True{}), G.Sink{1n}, G.Sink{1n}]

def gear(t: M.Timing, l: B.Luck) -> Gear:
  match t l:
    case M.Float{} B.Luck{+o, u}:
      Gear{13421773, 1073741824, perm(B.row_at(o, 0n), [1n, 0n, 2n, 3n]), perm(B.row_at(o, 1n), [1n, 2n, 0n, 3n, 4n, 5n]), perm(B.row_at(o, 2n), [1n, 0n, 2n])}
    case M.Nominal{} B.Luck{+o, u}:
      Gear{1, 80, perm(B.row_at(o, 0n), [1n, 0n, 2n, 3n]), perm(B.row_at(o, 1n), [1n, 2n, 0n, 3n, 4n, 5n]), perm(B.row_at(o, 2n), [1n, 0n, 2n])}

def belt(speed: U32, x: B.Four) -> G.Part:
  G.track(speed, False{}, Game.North{}, B.pick4(x, Game.North{}), places())

def raw(v1: G.Part, v2: G.Part, v3: G.Part, x3: B.Four, x4: B.Four, x5: B.Four, x6: B.Four, x8: B.Four, x9: B.Four, x10: B.Four, x11: B.Four, fs: +List<G.Feed>) -> G.Plant:
  G.Plant{[v1, v2, v3, belt(18790482, x3), belt(43003360, x4), G.Gate{B.Over{}, None{}, x5}, G.Gate{B.Sort{}, Some{2n}, x6}, G.Fixed{},
    belt(43003360, x8), belt(43003360, x9), belt(18790482, x10), belt(18790482, x11), G.Sink{1n}, G.Sink{1n}], fs, 0n}

def ovens_same(t: M.Timing, +o: +List<B.Row>, +u: +List<B.Row>, +r1: R.Rate, +r2: R.Rate) ->
    {raw(G.oven(t, Rs.blast_mixer(), True{}, ways_of(0n, perm(B.row_at(o, 0n), [1n, 0n, 2n, 3n]))), G.oven(t, Rs.blast_mixer(), True{}, ways_of(1n, perm(B.row_at(o, 1n), [1n, 2n, 0n, 3n, 4n, 5n]))),
      G.oven(t, Rs.blast_mixer(), True{}, ways_of(2n, perm(B.row_at(o, 2n), [1n, 0n, 2n]))), B.four([B.Way{0n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{12n, Game.North{}}]), B.four([B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{13n, Game.North{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{6n, Game.East{}}, B.Way{9n, Game.South{}}]), B.four([B.Way{1n, Game.North{}}, B.Way{2n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{6n, Game.North{}}, B.Way{9n, Game.West{}}, B.Way{10n, Game.South{}}]), B.four([B.Way{5n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{11n, Game.South{}}]), B.four([B.Way{8n, Game.North{}}, B.Way{11n, Game.West{}}]), B.four([B.Way{9n, Game.North{}}, B.Way{10n, Game.East{}}]), feeds2(r1, r2)) ==
     G.Plant{parts(gear(t, B.Luck{o, u})), feeds2(r1, r2), 0n} : G.Plant}:
  match t:
    case M.Float{}:
      {==}
    case M.Nominal{}:
      {==}

# compile, for every timing, luck and supply.
def compiled(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) ->
    {G.compile(G.Job{Rs.blast_compound(), three_fed(c, s), t, l}) == G.Plant{parts(gear(t, l)), feeds2(R.per_tick(c), R.per_tick(s)), 0n} : G.Plant}:
  match l:
    case B.Luck{+o, +u}:
      %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 3n), [B.Way{0n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{12n, Game.North{}}])), B.four([B.Way{0n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{12n, Game.North{}}]), Lu.sides_same(B.row_at(o, 3n), [B.Way{0n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{12n, Game.North{}}], {==})) :
        {raw(G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 0n), [B.Way{1n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.North{}}])), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 1n), [B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.South{}}, B.Way{7n, Game.West{}}])), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 2n), [B.Way{1n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{6n, Game.West{}}])), _, B.four(B.permute(B.row_at(o, 4n), [B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{13n, Game.North{}}])), B.four(B.permute(B.row_at(o, 5n), [B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{6n, Game.East{}}, B.Way{9n, Game.South{}}])), B.four(B.permute(B.row_at(o, 6n), [B.Way{1n, Game.North{}}, B.Way{2n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.South{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{6n, Game.North{}}, B.Way{9n, Game.West{}}, B.Way{10n, Game.South{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{5n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{11n, Game.South{}}])), B.four(B.permute(B.row_at(o, 10n), [B.Way{8n, Game.North{}}, B.Way{11n, Game.West{}}])), B.four(B.permute(B.row_at(o, 11n), [B.Way{9n, Game.North{}}, B.Way{10n, Game.East{}}])), feeds2(R.per_tick(c), R.per_tick(s))) == G.Plant{parts(gear(t, B.Luck{o, u})), feeds2(R.per_tick(c), R.per_tick(s)), 0n} : G.Plant}
      %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 4n), [B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{13n, Game.North{}}])), B.four([B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{13n, Game.North{}}]), Lu.sides_same(B.row_at(o, 4n), [B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{13n, Game.North{}}], {==})) :
        {raw(G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 0n), [B.Way{1n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.North{}}])), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 1n), [B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.South{}}, B.Way{7n, Game.West{}}])), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 2n), [B.Way{1n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{6n, Game.West{}}])), B.four([B.Way{0n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{12n, Game.North{}}]), _, B.four(B.permute(B.row_at(o, 5n), [B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{6n, Game.East{}}, B.Way{9n, Game.South{}}])), B.four(B.permute(B.row_at(o, 6n), [B.Way{1n, Game.North{}}, B.Way{2n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.South{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{6n, Game.North{}}, B.Way{9n, Game.West{}}, B.Way{10n, Game.South{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{5n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{11n, Game.South{}}])), B.four(B.permute(B.row_at(o, 10n), [B.Way{8n, Game.North{}}, B.Way{11n, Game.West{}}])), B.four(B.permute(B.row_at(o, 11n), [B.Way{9n, Game.North{}}, B.Way{10n, Game.East{}}])), feeds2(R.per_tick(c), R.per_tick(s))) == G.Plant{parts(gear(t, B.Luck{o, u})), feeds2(R.per_tick(c), R.per_tick(s)), 0n} : G.Plant}
      %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 5n), [B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{6n, Game.East{}}, B.Way{9n, Game.South{}}])), B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{6n, Game.East{}}, B.Way{9n, Game.South{}}]), Lu.sides_same(B.row_at(o, 5n), [B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{6n, Game.East{}}, B.Way{9n, Game.South{}}], {==})) :
        {raw(G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 0n), [B.Way{1n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.North{}}])), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 1n), [B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.South{}}, B.Way{7n, Game.West{}}])), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 2n), [B.Way{1n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{6n, Game.West{}}])), B.four([B.Way{0n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{12n, Game.North{}}]), B.four([B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{13n, Game.North{}}]), _, B.four(B.permute(B.row_at(o, 6n), [B.Way{1n, Game.North{}}, B.Way{2n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.South{}}])), B.four(B.permute(B.row_at(o, 8n), [B.Way{6n, Game.North{}}, B.Way{9n, Game.West{}}, B.Way{10n, Game.South{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{5n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{11n, Game.South{}}])), B.four(B.permute(B.row_at(o, 10n), [B.Way{8n, Game.North{}}, B.Way{11n, Game.West{}}])), B.four(B.permute(B.row_at(o, 11n), [B.Way{9n, Game.North{}}, B.Way{10n, Game.East{}}])), feeds2(R.per_tick(c), R.per_tick(s))) == G.Plant{parts(gear(t, B.Luck{o, u})), feeds2(R.per_tick(c), R.per_tick(s)), 0n} : G.Plant}
      %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 6n), [B.Way{1n, Game.North{}}, B.Way{2n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.South{}}])), B.four([B.Way{1n, Game.North{}}, B.Way{2n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.South{}}]), Lu.sides_same(B.row_at(o, 6n), [B.Way{1n, Game.North{}}, B.Way{2n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.South{}}], {==})) :
        {raw(G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 0n), [B.Way{1n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.North{}}])), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 1n), [B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.South{}}, B.Way{7n, Game.West{}}])), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 2n), [B.Way{1n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{6n, Game.West{}}])), B.four([B.Way{0n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{12n, Game.North{}}]), B.four([B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{13n, Game.North{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{6n, Game.East{}}, B.Way{9n, Game.South{}}]), _, B.four(B.permute(B.row_at(o, 8n), [B.Way{6n, Game.North{}}, B.Way{9n, Game.West{}}, B.Way{10n, Game.South{}}])), B.four(B.permute(B.row_at(o, 9n), [B.Way{5n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{11n, Game.South{}}])), B.four(B.permute(B.row_at(o, 10n), [B.Way{8n, Game.North{}}, B.Way{11n, Game.West{}}])), B.four(B.permute(B.row_at(o, 11n), [B.Way{9n, Game.North{}}, B.Way{10n, Game.East{}}])), feeds2(R.per_tick(c), R.per_tick(s))) == G.Plant{parts(gear(t, B.Luck{o, u})), feeds2(R.per_tick(c), R.per_tick(s)), 0n} : G.Plant}
      %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 8n), [B.Way{6n, Game.North{}}, B.Way{9n, Game.West{}}, B.Way{10n, Game.South{}}])), B.four([B.Way{6n, Game.North{}}, B.Way{9n, Game.West{}}, B.Way{10n, Game.South{}}]), Lu.sides_same(B.row_at(o, 8n), [B.Way{6n, Game.North{}}, B.Way{9n, Game.West{}}, B.Way{10n, Game.South{}}], {==})) :
        {raw(G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 0n), [B.Way{1n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.North{}}])), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 1n), [B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.South{}}, B.Way{7n, Game.West{}}])), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 2n), [B.Way{1n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{6n, Game.West{}}])), B.four([B.Way{0n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{12n, Game.North{}}]), B.four([B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{13n, Game.North{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{6n, Game.East{}}, B.Way{9n, Game.South{}}]), B.four([B.Way{1n, Game.North{}}, B.Way{2n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.South{}}]), _, B.four(B.permute(B.row_at(o, 9n), [B.Way{5n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{11n, Game.South{}}])), B.four(B.permute(B.row_at(o, 10n), [B.Way{8n, Game.North{}}, B.Way{11n, Game.West{}}])), B.four(B.permute(B.row_at(o, 11n), [B.Way{9n, Game.North{}}, B.Way{10n, Game.East{}}])), feeds2(R.per_tick(c), R.per_tick(s))) == G.Plant{parts(gear(t, B.Luck{o, u})), feeds2(R.per_tick(c), R.per_tick(s)), 0n} : G.Plant}
      %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 9n), [B.Way{5n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{11n, Game.South{}}])), B.four([B.Way{5n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{11n, Game.South{}}]), Lu.sides_same(B.row_at(o, 9n), [B.Way{5n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{11n, Game.South{}}], {==})) :
        {raw(G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 0n), [B.Way{1n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.North{}}])), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 1n), [B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.South{}}, B.Way{7n, Game.West{}}])), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 2n), [B.Way{1n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{6n, Game.West{}}])), B.four([B.Way{0n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{12n, Game.North{}}]), B.four([B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{13n, Game.North{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{6n, Game.East{}}, B.Way{9n, Game.South{}}]), B.four([B.Way{1n, Game.North{}}, B.Way{2n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{6n, Game.North{}}, B.Way{9n, Game.West{}}, B.Way{10n, Game.South{}}]), _, B.four(B.permute(B.row_at(o, 10n), [B.Way{8n, Game.North{}}, B.Way{11n, Game.West{}}])), B.four(B.permute(B.row_at(o, 11n), [B.Way{9n, Game.North{}}, B.Way{10n, Game.East{}}])), feeds2(R.per_tick(c), R.per_tick(s))) == G.Plant{parts(gear(t, B.Luck{o, u})), feeds2(R.per_tick(c), R.per_tick(s)), 0n} : G.Plant}
      %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 10n), [B.Way{8n, Game.North{}}, B.Way{11n, Game.West{}}])), B.four([B.Way{8n, Game.North{}}, B.Way{11n, Game.West{}}]), Lu.sides_same(B.row_at(o, 10n), [B.Way{8n, Game.North{}}, B.Way{11n, Game.West{}}], {==})) :
        {raw(G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 0n), [B.Way{1n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.North{}}])), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 1n), [B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.South{}}, B.Way{7n, Game.West{}}])), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 2n), [B.Way{1n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{6n, Game.West{}}])), B.four([B.Way{0n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{12n, Game.North{}}]), B.four([B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{13n, Game.North{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{6n, Game.East{}}, B.Way{9n, Game.South{}}]), B.four([B.Way{1n, Game.North{}}, B.Way{2n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{6n, Game.North{}}, B.Way{9n, Game.West{}}, B.Way{10n, Game.South{}}]), B.four([B.Way{5n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{11n, Game.South{}}]), _, B.four(B.permute(B.row_at(o, 11n), [B.Way{9n, Game.North{}}, B.Way{10n, Game.East{}}])), feeds2(R.per_tick(c), R.per_tick(s))) == G.Plant{parts(gear(t, B.Luck{o, u})), feeds2(R.per_tick(c), R.per_tick(s)), 0n} : G.Plant}
      %Equal.sym(B.Four, B.four(B.permute(B.row_at(o, 11n), [B.Way{9n, Game.North{}}, B.Way{10n, Game.East{}}])), B.four([B.Way{9n, Game.North{}}, B.Way{10n, Game.East{}}]), Lu.sides_same(B.row_at(o, 11n), [B.Way{9n, Game.North{}}, B.Way{10n, Game.East{}}], {==})) :
        {raw(G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 0n), [B.Way{1n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.North{}}])), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 1n), [B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.South{}}, B.Way{7n, Game.West{}}])), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 2n), [B.Way{1n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{6n, Game.West{}}])), B.four([B.Way{0n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{12n, Game.North{}}]), B.four([B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{13n, Game.North{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{6n, Game.East{}}, B.Way{9n, Game.South{}}]), B.four([B.Way{1n, Game.North{}}, B.Way{2n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{6n, Game.North{}}, B.Way{9n, Game.West{}}, B.Way{10n, Game.South{}}]), B.four([B.Way{5n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{11n, Game.South{}}]), B.four([B.Way{8n, Game.North{}}, B.Way{11n, Game.West{}}]), _, feeds2(R.per_tick(c), R.per_tick(s))) == G.Plant{parts(gear(t, B.Luck{o, u})), feeds2(R.per_tick(c), R.per_tick(s)), 0n} : G.Plant}
      %Equal.sym(+List<B.Way>, B.permute(B.row_at(o, 0n), [B.Way{1n, Game.East{}}, B.Way{3n, Game.North{}}, B.Way{5n, Game.East{}}, B.Way{7n, Game.North{}}]), ways_of(0n, perm(B.row_at(o, 0n), [1n, 0n, 2n, 3n])), perm_ways(B.row_at(o, 0n), 0n, [1n, 0n, 2n, 3n])) :
        {raw(G.oven(t, Rs.blast_mixer(), True{}, _), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 1n), [B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.South{}}, B.Way{7n, Game.West{}}])), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 2n), [B.Way{1n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{6n, Game.West{}}])), B.four([B.Way{0n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{12n, Game.North{}}]), B.four([B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{13n, Game.North{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{6n, Game.East{}}, B.Way{9n, Game.South{}}]), B.four([B.Way{1n, Game.North{}}, B.Way{2n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{6n, Game.North{}}, B.Way{9n, Game.West{}}, B.Way{10n, Game.South{}}]), B.four([B.Way{5n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{11n, Game.South{}}]), B.four([B.Way{8n, Game.North{}}, B.Way{11n, Game.West{}}]), B.four([B.Way{9n, Game.North{}}, B.Way{10n, Game.East{}}]), feeds2(R.per_tick(c), R.per_tick(s))) == G.Plant{parts(gear(t, B.Luck{o, u})), feeds2(R.per_tick(c), R.per_tick(s)), 0n} : G.Plant}
      %Equal.sym(+List<B.Way>, B.permute(B.row_at(o, 1n), [B.Way{0n, Game.West{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.East{}}, B.Way{5n, Game.South{}}, B.Way{6n, Game.South{}}, B.Way{7n, Game.West{}}]), ways_of(1n, perm(B.row_at(o, 1n), [1n, 2n, 0n, 3n, 4n, 5n])), perm_ways(B.row_at(o, 1n), 1n, [1n, 2n, 0n, 3n, 4n, 5n])) :
        {raw(G.oven(t, Rs.blast_mixer(), True{}, ways_of(0n, perm(B.row_at(o, 0n), [1n, 0n, 2n, 3n]))), G.oven(t, Rs.blast_mixer(), True{}, _), G.oven(t, Rs.blast_mixer(), True{}, B.permute(B.row_at(o, 2n), [B.Way{1n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{6n, Game.West{}}])), B.four([B.Way{0n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{12n, Game.North{}}]), B.four([B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{13n, Game.North{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{6n, Game.East{}}, B.Way{9n, Game.South{}}]), B.four([B.Way{1n, Game.North{}}, B.Way{2n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{6n, Game.North{}}, B.Way{9n, Game.West{}}, B.Way{10n, Game.South{}}]), B.four([B.Way{5n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{11n, Game.South{}}]), B.four([B.Way{8n, Game.North{}}, B.Way{11n, Game.West{}}]), B.four([B.Way{9n, Game.North{}}, B.Way{10n, Game.East{}}]), feeds2(R.per_tick(c), R.per_tick(s))) == G.Plant{parts(gear(t, B.Luck{o, u})), feeds2(R.per_tick(c), R.per_tick(s)), 0n} : G.Plant}
      %Equal.sym(+List<B.Way>, B.permute(B.row_at(o, 2n), [B.Way{1n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{6n, Game.West{}}]), ways_of(2n, perm(B.row_at(o, 2n), [1n, 0n, 2n])), perm_ways(B.row_at(o, 2n), 2n, [1n, 0n, 2n])) :
        {raw(G.oven(t, Rs.blast_mixer(), True{}, ways_of(0n, perm(B.row_at(o, 0n), [1n, 0n, 2n, 3n]))), G.oven(t, Rs.blast_mixer(), True{}, ways_of(1n, perm(B.row_at(o, 1n), [1n, 2n, 0n, 3n, 4n, 5n]))), G.oven(t, Rs.blast_mixer(), True{}, _), B.four([B.Way{0n, Game.South{}}, B.Way{7n, Game.East{}}, B.Way{12n, Game.North{}}]), B.four([B.Way{1n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{13n, Game.North{}}]), B.four([B.Way{0n, Game.West{}}, B.Way{1n, Game.North{}}, B.Way{6n, Game.East{}}, B.Way{9n, Game.South{}}]), B.four([B.Way{1n, Game.North{}}, B.Way{2n, Game.East{}}, B.Way{5n, Game.West{}}, B.Way{8n, Game.South{}}]), B.four([B.Way{6n, Game.North{}}, B.Way{9n, Game.West{}}, B.Way{10n, Game.South{}}]), B.four([B.Way{5n, Game.North{}}, B.Way{8n, Game.East{}}, B.Way{11n, Game.South{}}]), B.four([B.Way{8n, Game.North{}}, B.Way{11n, Game.West{}}]), B.four([B.Way{9n, Game.North{}}, B.Way{10n, Game.East{}}]), feeds2(R.per_tick(c), R.per_tick(s))) == G.Plant{parts(gear(t, B.Luck{o, u})), feeds2(R.per_tick(c), R.per_tick(s)), 0n} : G.Plant}
      ovens_same(t, o, u, R.per_tick(c), R.per_tick(s))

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

# ---- Lead at the gates ----

def gave_l(m: Maybe<&2, Pot>, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> Maybe<&2, G.Work>:
  match m:
    case Some{Pot{a1, a2, a3, fl}}:
      Some{work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)}
    case None{}:
      None{}

# What the first gate does with an item once it has picked a side, and the second one.
def hand1_l(+k: B.Pick, +e: Gear, +t: B.Tick, +w: G.Work, +f: Bool) -> G.Work:
  +v = G.flip(Some{6n}, k, B.Sides{False{}, f, False{}, False{}}, w)
  G.hand(2n, parts(e), t, B.target(near_s(), k), G.part_at(parts(e), B.target(near_s(), k)), G.cell_at(G.cells_of(v), B.target(near_s(), k)),
    B.heading(k, Game.North{}), B.onward(Some{6n}, B.Sort{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}), 0n, v)

def hand2_l(+k: B.Pick, +e: Gear, +t: B.Tick, +w: G.Work, +f: Bool) -> G.Work:
  +v = G.flip(Some{5n}, k, B.Sides{False{}, False{}, False{}, f}, w)
  G.hand(1n, parts(e), t, B.target(near_o(), k), G.part_at(parts(e), B.target(near_o(), k)), G.cell_at(G.cells_of(v), B.target(near_o(), k)),
    B.heading(k, Game.West{}), B.onward(Some{5n}, B.Over{}, B.onward(Some{6n}, B.Sort{}, B.From{8n, True{}, False{}, False{}, False{}, False{}})), 0n, v)

def gate_lTTT(fl: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e1: {Nat.is_lt(a1, 10n) == True{} : Bool}, +e2: {Nat.is_lt(a2, 10n) == True{} : Bool}, +e3: {Nat.is_lt(a3, 10n) == True{} : Bool}, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, True{}, True{}, Pot{a1, a2, a3, fl}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match fl:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, True{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, e2) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, True{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), True{}, e3) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(True{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, True{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_l(lead_if(True{}, True{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, e2) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_l(lead_if(True{}, True{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), True{}, e3) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(True{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_l(lead_if(True{}, True{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), True{}, e3) : {Some{G.stored(G.guard(_, craft(1n+a3, s3, k3)), False{}, Some{2n}, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_l(lead_if(True{}, True{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, True{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, e2) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, True{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), True{}, e3) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(True{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, True{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_l(lead_if(True{}, True{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, e2) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_l(lead_if(True{}, True{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), True{}, e3) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(True{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_l(lead_if(True{}, True{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {Some{hand2_l(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), fs)} == gave_l(lead_if(True{}, True{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, e2) : {Some{hand2_l(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), fs)} == gave_l(lead_if(True{}, True{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {Some{G.stored(G.guard(_, craft(1n+a1, s1, k1)), False{}, Some{0n}, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_l(lead_if(True{}, True{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}

def gate_lTTF(fl: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e1: {Nat.is_lt(a1, 10n) == True{} : Bool}, +e2: {Nat.is_lt(a2, 10n) == True{} : Bool}, +e3: {Nat.is_lt(a3, 10n) == False{} : Bool}, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, True{}, False{}, Pot{a1, a2, a3, fl}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match fl:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, True{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, e2) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, True{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), False{}, e3) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(True{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, True{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_l(lead_if(True{}, True{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, e2) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_l(lead_if(True{}, True{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), False{}, e3) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(True{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_l(lead_if(True{}, True{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {Some{hand2_l(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), fs)} == gave_l(lead_if(True{}, True{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, e2) : {Some{hand2_l(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), fs)} == gave_l(lead_if(True{}, True{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {Some{G.stored(G.guard(_, craft(1n+a1, s1, k1)), False{}, Some{0n}, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_l(lead_if(True{}, True{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, True{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, e2) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, True{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), False{}, e3) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(True{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, True{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_l(lead_if(True{}, True{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, e2) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_l(lead_if(True{}, True{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), False{}, e3) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(True{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_l(lead_if(True{}, True{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {Some{hand2_l(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), fs)} == gave_l(lead_if(True{}, True{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, e2) : {Some{hand2_l(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), fs)} == gave_l(lead_if(True{}, True{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {Some{G.stored(G.guard(_, craft(1n+a1, s1, k1)), False{}, Some{0n}, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_l(lead_if(True{}, True{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}

def gate_lTFT(fl: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e1: {Nat.is_lt(a1, 10n) == True{} : Bool}, +e2: {Nat.is_lt(a2, 10n) == False{} : Bool}, +e3: {Nat.is_lt(a3, 10n) == True{} : Bool}, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, False{}, True{}, Pot{a1, a2, a3, fl}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match fl:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, False{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, e2) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, False{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), True{}, e3) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(False{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, False{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_l(lead_if(True{}, False{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, e2) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_l(lead_if(True{}, False{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), True{}, e3) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(False{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_l(lead_if(True{}, False{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), True{}, e3) : {Some{G.stored(G.guard(_, craft(1n+a3, s3, k3)), False{}, Some{2n}, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_l(lead_if(True{}, False{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, False{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, e2) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, False{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), True{}, e3) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(False{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, False{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_l(lead_if(True{}, False{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, e2) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_l(lead_if(True{}, False{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), True{}, e3) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(False{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_l(lead_if(True{}, False{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {Some{hand2_l(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), fs)} == gave_l(lead_if(True{}, False{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, e2) : {Some{hand2_l(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), fs)} == gave_l(lead_if(True{}, False{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {Some{G.stored(G.guard(_, craft(1n+a1, s1, k1)), False{}, Some{0n}, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_l(lead_if(True{}, False{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}

def gate_lTFF(fl: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e1: {Nat.is_lt(a1, 10n) == True{} : Bool}, +e2: {Nat.is_lt(a2, 10n) == False{} : Bool}, +e3: {Nat.is_lt(a3, 10n) == False{} : Bool}, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, False{}, False{}, Pot{a1, a2, a3, fl}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match fl:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, False{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, e2) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, False{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), False{}, e3) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(False{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, False{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_l(lead_if(True{}, False{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, e2) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_l(lead_if(True{}, False{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), False{}, e3) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(False{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_l(lead_if(True{}, False{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {Some{hand2_l(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), fs)} == gave_l(lead_if(True{}, False{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, e2) : {Some{hand2_l(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), fs)} == gave_l(lead_if(True{}, False{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {Some{G.stored(G.guard(_, craft(1n+a1, s1, k1)), False{}, Some{0n}, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_l(lead_if(True{}, False{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, False{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, e2) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, False{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), False{}, e3) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(False{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(True{}, False{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_l(lead_if(True{}, False{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, e2) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_l(lead_if(True{}, False{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), False{}, e3) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(False{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_l(lead_if(True{}, False{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {Some{hand2_l(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), fs)} == gave_l(lead_if(True{}, False{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, e2) : {Some{hand2_l(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(True{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), fs)} == gave_l(lead_if(True{}, False{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), True{}, e1) : {Some{G.stored(G.guard(_, craft(1n+a1, s1, k1)), False{}, Some{0n}, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_l(lead_if(True{}, False{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}

def gate_lFTT(fl: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e1: {Nat.is_lt(a1, 10n) == False{} : Bool}, +e2: {Nat.is_lt(a2, 10n) == True{} : Bool}, +e3: {Nat.is_lt(a3, 10n) == True{} : Bool}, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, True{}, True{}, Pot{a1, a2, a3, fl}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match fl:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, e1) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, True{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, e2) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, True{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), True{}, e3) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(True{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, True{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, e1) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_l(lead_if(False{}, True{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, e2) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_l(lead_if(False{}, True{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), True{}, e3) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(True{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_l(lead_if(False{}, True{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), True{}, e3) : {Some{G.stored(G.guard(_, craft(1n+a3, s3, k3)), False{}, Some{2n}, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_l(lead_if(False{}, True{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, e1) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, True{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, e2) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, True{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), True{}, e3) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(True{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, True{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, e1) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_l(lead_if(False{}, True{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, e2) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_l(lead_if(False{}, True{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), True{}, e3) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(True{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_l(lead_if(False{}, True{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, e1) : {Some{hand2_l(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), fs)} == gave_l(lead_if(False{}, True{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, e2) : {Some{hand2_l(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), fs)} == gave_l(lead_if(False{}, True{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, e2) : {Some{G.stored(G.guard(_, craft(1n+a2, s2, k2)), False{}, Some{1n}, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_l(lead_if(False{}, True{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}

def gate_lFTF(fl: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e1: {Nat.is_lt(a1, 10n) == False{} : Bool}, +e2: {Nat.is_lt(a2, 10n) == True{} : Bool}, +e3: {Nat.is_lt(a3, 10n) == False{} : Bool}, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, True{}, False{}, Pot{a1, a2, a3, fl}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match fl:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, e1) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, True{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, e2) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, True{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), False{}, e3) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(True{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, True{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, e1) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_l(lead_if(False{}, True{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, e2) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_l(lead_if(False{}, True{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), False{}, e3) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(True{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_l(lead_if(False{}, True{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, e1) : {Some{hand2_l(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), fs)} == gave_l(lead_if(False{}, True{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, e2) : {Some{hand2_l(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), fs)} == gave_l(lead_if(False{}, True{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, e2) : {Some{G.stored(G.guard(_, craft(1n+a2, s2, k2)), False{}, Some{1n}, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_l(lead_if(False{}, True{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, e1) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, True{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, e2) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, True{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), False{}, e3) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(True{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, True{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, e1) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_l(lead_if(False{}, True{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, e2) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_l(lead_if(False{}, True{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), False{}, e3) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(True{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_l(lead_if(False{}, True{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, e1) : {Some{hand2_l(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), fs)} == gave_l(lead_if(False{}, True{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, e2) : {Some{hand2_l(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), fs)} == gave_l(lead_if(False{}, True{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), True{}, e2) : {Some{G.stored(G.guard(_, craft(1n+a2, s2, k2)), False{}, Some{1n}, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_l(lead_if(False{}, True{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}

def gate_lFFT(fl: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e1: {Nat.is_lt(a1, 10n) == False{} : Bool}, +e2: {Nat.is_lt(a2, 10n) == False{} : Bool}, +e3: {Nat.is_lt(a3, 10n) == True{} : Bool}, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, False{}, True{}, Pot{a1, a2, a3, fl}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match fl:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, e1) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, False{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, e2) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, False{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), True{}, e3) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(False{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, False{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, e1) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_l(lead_if(False{}, False{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, e2) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_l(lead_if(False{}, False{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), True{}, e3) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(False{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_l(lead_if(False{}, False{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), True{}, e3) : {Some{G.stored(G.guard(_, craft(1n+a3, s3, k3)), False{}, Some{2n}, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_l(lead_if(False{}, False{}, True{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, e1) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, False{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, e2) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, False{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), True{}, e3) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(False{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, False{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, e1) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_l(lead_if(False{}, False{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, e2) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_l(lead_if(False{}, False{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), True{}, e3) : {Some{hand1_l(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(False{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_l(lead_if(False{}, False{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), True{}, e3) : {Some{G.stored(G.guard(_, craft(1n+a3, s3, k3)), False{}, Some{2n}, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_l(lead_if(False{}, False{}, True{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}

def gate_lFFF(fl: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e1: {Nat.is_lt(a1, 10n) == False{} : Bool}, +e2: {Nat.is_lt(a2, 10n) == False{} : Bool}, +e3: {Nat.is_lt(a3, 10n) == False{} : Bool}, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, False{}, False{}, Pot{a1, a2, a3, fl}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match fl:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, e1) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, False{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, e2) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, False{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), False{}, e3) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(False{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, False{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, False{}, False{}, Pot{a1, a2, a3, False{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(a1, 10n), False{}, e1) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(_, craft(1n+a1, s1, k1))), G.taken(G.guard(Nat.is_lt(a2, 10n), craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, False{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a2, 10n), False{}, e2) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(Nat.is_lt(a3, 10n), craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(_, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, False{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(a3, 10n), False{}, e3) : {G.sent(B.going(B.plan(B.Sort{}, False{}, Game.North{}, False{}, G.taken(G.guard(_, craft(1n+a3, s3, k3))), B.going(B.plan(B.Over{}, False{}, Game.West{}, G.taken(G.guard(False{}, craft(1n+a1, s1, k1))), G.taken(G.guard(False{}, craft(1n+a2, s2, k2))), False{}, B.Sides{False{}, False{}, False{}, fs})), B.Sides{False{}, True{}, False{}, False{}})), parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, True{}}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(False{}, False{}, False{}, Pot{a1, a2, a3, True{}}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}

def give_l.at(r1: Bool, r2: Bool, r3: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e1: {Nat.is_lt(a1, 10n) == r1 : Bool}, +e2: {Nat.is_lt(a2, 10n) == r2 : Bool}, +e3: {Nat.is_lt(a3, 10n) == r3 : Bool}, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(lead_if(r1, r2, r3, Pot{a1, a2, a3, fl}), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match r1 r2 r3:
    case True{} True{} True{}:
      gate_lTTT(fl, a1, a2, a3, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e1, e2, e3, e, t, done, todo, sold, lost)
    case True{} True{} False{}:
      gate_lTTF(fl, a1, a2, a3, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e1, e2, e3, e, t, done, todo, sold, lost)
    case True{} False{} True{}:
      gate_lTFT(fl, a1, a2, a3, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e1, e2, e3, e, t, done, todo, sold, lost)
    case True{} False{} False{}:
      gate_lTFF(fl, a1, a2, a3, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e1, e2, e3, e, t, done, todo, sold, lost)
    case False{} True{} True{}:
      gate_lFTT(fl, a1, a2, a3, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e1, e2, e3, e, t, done, todo, sold, lost)
    case False{} True{} False{}:
      gate_lFTF(fl, a1, a2, a3, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e1, e2, e3, e, t, done, todo, sold, lost)
    case False{} False{} True{}:
      gate_lFFT(fl, a1, a2, a3, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e1, e2, e3, e, t, done, todo, sold, lost)
    case False{} False{} False{}:
      gate_lFFF(fl, a1, a2, a3, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e1, e2, e3, e, t, done, todo, sold, lost)

def give_l(m: Maybe<&2, Pot>, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +q: {through(True{}, Pot{a1, a2, a3, fl}) == m : Maybe<&2, Pot>}, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(m, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  %q : {G.give(parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_l(_, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
  give_l.at(Nat.is_lt(a1, 10n), Nat.is_lt(a2, 10n), Nat.is_lt(a3, 10n), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, {==}, {==}, {==}, e, t, done, todo, sold, lost)

# ---- Sand at the gates ----

def gave_s(m: Maybe<&2, Pot>, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> Maybe<&2, G.Work>:
  match m:
    case Some{Pot{s1, s2, s3, fs}}:
      Some{work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)}
    case None{}:
      None{}

# What the first gate does with an item once it has picked a side, and the second one.
def hand1_s(+k: B.Pick, +e: Gear, +t: B.Tick, +w: G.Work, +f: Bool) -> G.Work:
  +v = G.flip(Some{5n}, k, B.Sides{False{}, False{}, False{}, f}, w)
  G.hand(2n, parts(e), t, B.target(near_o(), k), G.part_at(parts(e), B.target(near_o(), k)), G.cell_at(G.cells_of(v), B.target(near_o(), k)),
    B.heading(k, Game.North{}), B.onward(Some{5n}, B.Over{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}), 2n, v)

def hand2_s(+k: B.Pick, +e: Gear, +t: B.Tick, +w: G.Work, +f: Bool) -> G.Work:
  +v = G.flip(Some{6n}, k, B.Sides{False{}, f, False{}, False{}}, w)
  G.hand(1n, parts(e), t, B.target(near_s(), k), G.part_at(parts(e), B.target(near_s(), k)), G.cell_at(G.cells_of(v), B.target(near_s(), k)),
    B.heading(k, Game.East{}), B.onward(Some{6n}, B.Sort{}, B.onward(Some{5n}, B.Over{}, B.From{9n, True{}, False{}, False{}, False{}, False{}})), 2n, v)

def gate_sTTT(fs: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e1: {Nat.is_lt(s1, 10n) == True{} : Bool}, +e2: {Nat.is_lt(s2, 10n) == True{} : Bool}, +e3: {Nat.is_lt(s3, 10n) == True{} : Bool}, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, True{}, True{}, Pot{s1, s2, s3, fs}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match fs:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, e1) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, True{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, e2) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, True{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), True{}, e3) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(True{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, True{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, e1) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_s(sand_if(True{}, True{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, e2) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_s(sand_if(True{}, True{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), True{}, e3) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(True{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_s(sand_if(True{}, True{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, e2) : {Some{G.stored(G.guard(_, craft(a2, 1n+s2, k2)), False{}, Some{1n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_s(sand_if(True{}, True{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, e1) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, True{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, e2) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, True{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), True{}, e3) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(True{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, True{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, e1) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_s(sand_if(True{}, True{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, e2) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_s(sand_if(True{}, True{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), True{}, e3) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(True{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_s(sand_if(True{}, True{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, e2) : {Some{G.stored(G.guard(_, craft(a2, 1n+s2, k2)), False{}, Some{1n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_s(sand_if(True{}, True{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}

def gate_sTTF(fs: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e1: {Nat.is_lt(s1, 10n) == True{} : Bool}, +e2: {Nat.is_lt(s2, 10n) == True{} : Bool}, +e3: {Nat.is_lt(s3, 10n) == False{} : Bool}, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, True{}, False{}, Pot{s1, s2, s3, fs}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match fs:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, e1) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, True{}, False{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, e2) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, True{}, False{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), False{}, e3) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(True{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, True{}, False{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, e1) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_s(sand_if(True{}, True{}, False{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, e2) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_s(sand_if(True{}, True{}, False{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), False{}, e3) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(True{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_s(sand_if(True{}, True{}, False{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, e2) : {Some{G.stored(G.guard(_, craft(a2, 1n+s2, k2)), False{}, Some{1n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_s(sand_if(True{}, True{}, False{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, e1) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, True{}, False{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, e2) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, True{}, False{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), False{}, e3) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(True{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, True{}, False{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, e1) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_s(sand_if(True{}, True{}, False{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, e2) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_s(sand_if(True{}, True{}, False{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), False{}, e3) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(True{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_s(sand_if(True{}, True{}, False{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, e2) : {Some{G.stored(G.guard(_, craft(a2, 1n+s2, k2)), False{}, Some{1n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_s(sand_if(True{}, True{}, False{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}

def gate_sTFT(fs: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e1: {Nat.is_lt(s1, 10n) == True{} : Bool}, +e2: {Nat.is_lt(s2, 10n) == False{} : Bool}, +e3: {Nat.is_lt(s3, 10n) == True{} : Bool}, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, False{}, True{}, Pot{s1, s2, s3, fs}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match fs:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, e1) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, False{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), False{}, e2) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, False{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), True{}, e3) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(False{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, False{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, e1) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_s(sand_if(True{}, False{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), False{}, e2) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_s(sand_if(True{}, False{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), True{}, e3) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(False{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_s(sand_if(True{}, False{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, e1) : {Some{G.stored(G.guard(_, craft(a1, 1n+s1, k1)), False{}, Some{0n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_s(sand_if(True{}, False{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, e1) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, False{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), False{}, e2) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, False{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), True{}, e3) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(False{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, False{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, e1) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_s(sand_if(True{}, False{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), False{}, e2) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_s(sand_if(True{}, False{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), True{}, e3) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(False{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_s(sand_if(True{}, False{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), True{}, e3) : {Some{hand2_s(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), fl)} == gave_s(sand_if(True{}, False{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), True{}, e3) : {Some{G.stored(G.guard(_, craft(a3, 1n+s3, k3)), False{}, Some{2n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_s(sand_if(True{}, False{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}

def gate_sTFF(fs: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e1: {Nat.is_lt(s1, 10n) == True{} : Bool}, +e2: {Nat.is_lt(s2, 10n) == False{} : Bool}, +e3: {Nat.is_lt(s3, 10n) == False{} : Bool}, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, False{}, False{}, Pot{s1, s2, s3, fs}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match fs:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, e1) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, False{}, False{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), False{}, e2) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, False{}, False{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), False{}, e3) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(False{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, False{}, False{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, e1) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_s(sand_if(True{}, False{}, False{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), False{}, e2) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_s(sand_if(True{}, False{}, False{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), False{}, e3) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(False{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_s(sand_if(True{}, False{}, False{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, e1) : {Some{G.stored(G.guard(_, craft(a1, 1n+s1, k1)), False{}, Some{0n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_s(sand_if(True{}, False{}, False{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, e1) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, False{}, False{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), False{}, e2) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, False{}, False{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), False{}, e3) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(False{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(True{}, False{}, False{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, e1) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_s(sand_if(True{}, False{}, False{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), False{}, e2) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_s(sand_if(True{}, False{}, False{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), False{}, e3) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(False{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(True{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_s(sand_if(True{}, False{}, False{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), True{}, e1) : {Some{G.stored(G.guard(_, craft(a1, 1n+s1, k1)), False{}, Some{0n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_s(sand_if(True{}, False{}, False{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}

def gate_sFTT(fs: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e1: {Nat.is_lt(s1, 10n) == False{} : Bool}, +e2: {Nat.is_lt(s2, 10n) == True{} : Bool}, +e3: {Nat.is_lt(s3, 10n) == True{} : Bool}, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, True{}, True{}, Pot{s1, s2, s3, fs}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match fs:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), False{}, e1) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, True{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, e2) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, True{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), True{}, e3) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(True{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, True{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), False{}, e1) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_s(sand_if(False{}, True{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, e2) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_s(sand_if(False{}, True{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), True{}, e3) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(True{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_s(sand_if(False{}, True{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, e2) : {Some{G.stored(G.guard(_, craft(a2, 1n+s2, k2)), False{}, Some{1n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_s(sand_if(False{}, True{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), False{}, e1) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, True{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, e2) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, True{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), True{}, e3) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(True{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, True{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), False{}, e1) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_s(sand_if(False{}, True{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, e2) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_s(sand_if(False{}, True{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), True{}, e3) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(True{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_s(sand_if(False{}, True{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, e2) : {Some{G.stored(G.guard(_, craft(a2, 1n+s2, k2)), False{}, Some{1n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_s(sand_if(False{}, True{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}

def gate_sFTF(fs: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e1: {Nat.is_lt(s1, 10n) == False{} : Bool}, +e2: {Nat.is_lt(s2, 10n) == True{} : Bool}, +e3: {Nat.is_lt(s3, 10n) == False{} : Bool}, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, True{}, False{}, Pot{s1, s2, s3, fs}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match fs:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), False{}, e1) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, True{}, False{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, e2) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, True{}, False{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), False{}, e3) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(True{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, True{}, False{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), False{}, e1) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_s(sand_if(False{}, True{}, False{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, e2) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_s(sand_if(False{}, True{}, False{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), False{}, e3) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(True{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_s(sand_if(False{}, True{}, False{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, e2) : {Some{G.stored(G.guard(_, craft(a2, 1n+s2, k2)), False{}, Some{1n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_s(sand_if(False{}, True{}, False{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), False{}, e1) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, True{}, False{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, e2) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, True{}, False{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), False{}, e3) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(True{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, True{}, False{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), False{}, e1) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_s(sand_if(False{}, True{}, False{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, e2) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_s(sand_if(False{}, True{}, False{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), False{}, e3) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(True{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_s(sand_if(False{}, True{}, False{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), True{}, e2) : {Some{G.stored(G.guard(_, craft(a2, 1n+s2, k2)), False{}, Some{1n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_s(sand_if(False{}, True{}, False{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}

def gate_sFFT(fs: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e1: {Nat.is_lt(s1, 10n) == False{} : Bool}, +e2: {Nat.is_lt(s2, 10n) == False{} : Bool}, +e3: {Nat.is_lt(s3, 10n) == True{} : Bool}, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, False{}, True{}, Pot{s1, s2, s3, fs}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match fs:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), False{}, e1) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, False{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), False{}, e2) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, False{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), True{}, e3) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(False{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, False{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), False{}, e1) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_s(sand_if(False{}, False{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), False{}, e2) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_s(sand_if(False{}, False{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), True{}, e3) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(False{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), False{})} == gave_s(sand_if(False{}, False{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), True{}, e3) : {Some{hand2_s(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), fl)} == gave_s(sand_if(False{}, False{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), True{}, e3) : {Some{G.stored(G.guard(_, craft(a3, 1n+s3, k3)), False{}, Some{2n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_s(sand_if(False{}, False{}, True{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), False{}, e1) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, False{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), False{}, e2) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, False{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), True{}, e3) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(False{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, False{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), False{}, e1) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_s(sand_if(False{}, False{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), False{}, e2) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_s(sand_if(False{}, False{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), True{}, e3) : {Some{hand1_s(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(False{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), True{})} == gave_s(sand_if(False{}, False{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), True{}, e3) : {Some{hand2_s(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}}), e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost), fl)} == gave_s(sand_if(False{}, False{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), True{}, e3) : {Some{G.stored(G.guard(_, craft(a3, 1n+s3, k3)), False{}, Some{2n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == gave_s(sand_if(False{}, False{}, True{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}

def gate_sFFF(fs: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e1: {Nat.is_lt(s1, 10n) == False{} : Bool}, +e2: {Nat.is_lt(s2, 10n) == False{} : Bool}, +e3: {Nat.is_lt(s3, 10n) == False{} : Bool}, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, False{}, False{}, Pot{s1, s2, s3, fs}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match fs:
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), False{}, e1) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, False{}, False{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), False{}, e2) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, False{}, False{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), False{}, e3) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(False{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, False{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, False{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, False{}, False{}, Pot{s1, s2, s3, False{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{}:
      %Equal.sym(Bool, Nat.is_lt(s1, 10n), False{}, e1) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(Nat.is_lt(s2, 10n), craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(_, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, False{}, False{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s2, 10n), False{}, e2) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(_, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(Nat.is_lt(s3, 10n), craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, False{}, False{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, Nat.is_lt(s3, 10n), False{}, e3) : {G.sent(B.going(B.plan(B.Over{}, False{}, Game.North{}, G.taken(G.guard(False{}, craft(a2, 1n+s2, k2))), B.going(B.plan(B.Sort{}, True{}, Game.East{}, G.taken(G.guard(_, craft(a3, 1n+s3, k3))), False{}, False{}, B.Sides{False{}, fl, False{}, False{}})), G.taken(G.guard(False{}, craft(a1, 1n+s1, k1))), B.Sides{False{}, False{}, False{}, True{}})), parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, True{}}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(False{}, False{}, False{}, Pot{s1, s2, s3, True{}}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}

def give_s.at(r1: Bool, r2: Bool, r3: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e1: {Nat.is_lt(s1, 10n) == r1 : Bool}, +e2: {Nat.is_lt(s2, 10n) == r2 : Bool}, +e3: {Nat.is_lt(s3, 10n) == r3 : Bool}, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(sand_if(r1, r2, r3, Pot{s1, s2, s3, fs}), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match r1 r2 r3:
    case True{} True{} True{}:
      gate_sTTT(fs, a1, a2, a3, fl, s1, s2, s3, bl, bs, k1, k2, k3, o1, o2, n10, n11, e1, e2, e3, e, t, done, todo, sold, lost)
    case True{} True{} False{}:
      gate_sTTF(fs, a1, a2, a3, fl, s1, s2, s3, bl, bs, k1, k2, k3, o1, o2, n10, n11, e1, e2, e3, e, t, done, todo, sold, lost)
    case True{} False{} True{}:
      gate_sTFT(fs, a1, a2, a3, fl, s1, s2, s3, bl, bs, k1, k2, k3, o1, o2, n10, n11, e1, e2, e3, e, t, done, todo, sold, lost)
    case True{} False{} False{}:
      gate_sTFF(fs, a1, a2, a3, fl, s1, s2, s3, bl, bs, k1, k2, k3, o1, o2, n10, n11, e1, e2, e3, e, t, done, todo, sold, lost)
    case False{} True{} True{}:
      gate_sFTT(fs, a1, a2, a3, fl, s1, s2, s3, bl, bs, k1, k2, k3, o1, o2, n10, n11, e1, e2, e3, e, t, done, todo, sold, lost)
    case False{} True{} False{}:
      gate_sFTF(fs, a1, a2, a3, fl, s1, s2, s3, bl, bs, k1, k2, k3, o1, o2, n10, n11, e1, e2, e3, e, t, done, todo, sold, lost)
    case False{} False{} True{}:
      gate_sFFT(fs, a1, a2, a3, fl, s1, s2, s3, bl, bs, k1, k2, k3, o1, o2, n10, n11, e1, e2, e3, e, t, done, todo, sold, lost)
    case False{} False{} False{}:
      gate_sFFF(fs, a1, a2, a3, fl, s1, s2, s3, bl, bs, k1, k2, k3, o1, o2, n10, n11, e1, e2, e3, e, t, done, todo, sold, lost)

def give_s(m: Maybe<&2, Pot>, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +q: {through(False{}, Pot{s1, s2, s3, fs}) == m : Maybe<&2, Pot>}, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(m, a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  %q : {G.give(parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == gave_s(_, a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
  give_s.at(Nat.is_lt(s1, 10n), Nat.is_lt(s2, 10n), Nat.is_lt(s3, 10n), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, {==}, {==}, {==}, e, t, done, todo, sold, lost)

# ---- Belt 8 ----

# After its update, before it is put back: the work still holds its old cell.
def moved_l(o: Out, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> G.Moved:
  match o:
    case Out{Pot{a1, a2, a3, fl}, b, low}:
      G.Moved{G.Belt{load(0n, b), low, 0n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)}

def put_l(o: Out, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match o:
    case Out{Pot{a1, a2, a3, fl}, b, low}:
      St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{b, low, 0n}, bs, k1, k2, k3, o1, o2, n10, n11}, 8n <> done, todo, sold, lost}

def settled_l(o: Out, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.settle(8n, moved_l(o, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)) == wk(put_l(o, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)) : G.Work}:
  match o:
    case Out{Pot{a1, a2, a3, fl}, b, low}:
      {==}

def go1_l(end: Bool, m: Maybe<&2, Pot>, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +er: {through(True{}, Pot{a1, a2, a3, fl}) == m : Maybe<&2, Pot>}, +e: Gear, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.one.go(G.exits(end, parts(e), t, B.Lane{8n, Some{6n}, Game.North{}}, 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), 0n, p, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_l(at1(end, m, Pot{a1, a2, a3, fl}, p), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : G.Moved}:
  match end m:
    case False{} v:
      {==}
    case True{} Some{Pot{+x1, +x2, +x3, +j}}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), gave_l(Some{Pot{x1, x2, x3, j}}, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost), give_l(Some{Pot{x1, x2, x3, j}}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, er, e, t, done, todo, sold, lost)) :
        {G.one.go(_, 0n, p, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_l(at1(True{}, Some{Pot{x1, x2, x3, j}}, Pot{a1, a2, a3, fl}, p), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : G.Moved}
      {==}
    case True{} None{}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), gave_l(None{}, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost), give_l(None{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, er, e, t, done, todo, sold, lost)) :
        {G.one.go(_, 0n, p, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_l(at1(True{}, None{}, Pot{a1, a2, a3, fl}, p), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : G.Moved}
      {==}

def move1_l(+a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.move1(0n, p, parts(e), t, B.Lane{8n, Some{6n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_l(mv1(True{}, Pot{a1, a2, a3, fl}, p), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : G.Moved}:
  go1_l(U32.is_le(M.one(), p), through(True{}, Pot{a1, a2, a3, fl}), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, {==}, e, t, p, done, todo, sold, lost)

def go2_l(end: Bool, m: Maybe<&2, Pot>, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +er: {through(True{}, Pot{a1, a2, a3, fl}) == m : Maybe<&2, Pot>}, +e: Gear, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.two.go(G.exits(end, parts(e), t, B.Lane{8n, Some{6n}, Game.North{}}, 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), 0n, p, 0n, q, 43003360, M.one(), parts(e), t, B.Lane{8n, Some{6n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_l(at2(True{}, end, m, Pot{a1, a2, a3, fl}, p, q), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : G.Moved}:
  match end m:
    case False{} v:
      {==}
    case True{} Some{Pot{+x1, +x2, +x3, +j}}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), gave_l(Some{Pot{x1, x2, x3, j}}, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost), give_l(Some{Pot{x1, x2, x3, j}}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, er, e, t, done, todo, sold, lost)) :
        {G.two.go(_, 0n, p, 0n, q, 43003360, M.one(), parts(e), t, B.Lane{8n, Some{6n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_l(at2(True{}, True{}, Some{Pot{x1, x2, x3, j}}, Pot{a1, a2, a3, fl}, p, q), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : G.Moved}
      move1_l(x1, x2, x3, j, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, t, M.lead(q, 43003360, M.one()), done, todo, sold, lost)
    case True{} None{}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), gave_l(None{}, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost), give_l(None{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, er, e, t, done, todo, sold, lost)) :
        {G.two.go(_, 0n, p, 0n, q, 43003360, M.one(), parts(e), t, B.Lane{8n, Some{6n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_l(at2(True{}, True{}, None{}, Pot{a1, a2, a3, fl}, p, q), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : G.Moved}
      {==}

def move2_l(+a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.move2(0n, p, 0n, q, 43003360, M.one(), parts(e), t, B.Lane{8n, Some{6n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_l(mv2(True{}, Pot{a1, a2, a3, fl}, p, q), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : G.Moved}:
  go2_l(U32.is_le(M.one(), p), through(True{}, Pot{a1, a2, a3, fl}), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, {==}, e, t, p, q, done, todo, sold, lost)

def go3_l(end: Bool, m: Maybe<&2, Pot>, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +er: {through(True{}, Pot{a1, a2, a3, fl}) == m : Maybe<&2, Pot>}, +e: Gear, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.three.go(G.exits(end, parts(e), t, B.Lane{8n, Some{6n}, Game.North{}}, 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), 0n, p, 0n, q, 0n, r, 43003360, M.one(), parts(e), t, B.Lane{8n, Some{6n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_l(at3(True{}, end, m, Pot{a1, a2, a3, fl}, p, q, r), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : G.Moved}:
  match end m:
    case False{} v:
      {==}
    case True{} Some{Pot{+x1, +x2, +x3, +j}}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), gave_l(Some{Pot{x1, x2, x3, j}}, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost), give_l(Some{Pot{x1, x2, x3, j}}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, er, e, t, done, todo, sold, lost)) :
        {G.three.go(_, 0n, p, 0n, q, 0n, r, 43003360, M.one(), parts(e), t, B.Lane{8n, Some{6n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_l(at3(True{}, True{}, Some{Pot{x1, x2, x3, j}}, Pot{a1, a2, a3, fl}, p, q, r), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : G.Moved}
      move2_l(x1, x2, x3, j, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, t, M.lead(q, 43003360, M.one()), r, done, todo, sold, lost)
    case True{} None{}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(e), t, Some{6n}, Game.North{}, B.From{8n, True{}, False{}, False{}, False{}, False{}}, 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), gave_l(None{}, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost), give_l(None{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, er, e, t, done, todo, sold, lost)) :
        {G.three.go(_, 0n, p, 0n, q, 0n, r, 43003360, M.one(), parts(e), t, B.Lane{8n, Some{6n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_l(at3(True{}, True{}, None{}, Pot{a1, a2, a3, fl}, p, q, r), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : G.Moved}
      {==}

def move3_l(+a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.move3(0n, p, 0n, q, 0n, r, 43003360, M.one(), parts(e), t, B.Lane{8n, Some{6n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_l(mv3(True{}, Pot{a1, a2, a3, fl}, p, q, r), s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : G.Moved}:
  go3_l(U32.is_le(M.one(), p), through(True{}, Pot{a1, a2, a3, fl}), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, {==}, e, t, p, q, r, done, todo, sold, lost)

# The update of belt 8, in short.
def turn_l(b: Two.Pos, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match b:
    case Two.P0{}:
      rest(Nat.is_eq(Two.nap(n), 60n), Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{Two.P0{}, M.one(), Two.nap(n)}, bs, k1, k2, k3, o1, o2, n10, n11}, 8n, done, todo, sold, lost)
    case Two.P1{+p}:
      put_l(mv1(True{}, Pot{a1, a2, a3, fl}, M.lead(p, 43003360, M.one())), s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)
    case Two.P2{+p, +q}:
      put_l(mv2(True{}, Pot{a1, a2, a3, fl}, M.lead(p, 43003360, M.one()), q), s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)
    case Two.P3{+p, +q, +r}:
      put_l(mv3(True{}, Pot{a1, a2, a3, fl}, M.lead(p, 43003360, M.one()), q, r), s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)

def idle_l(gone: Bool, +d: Nat, +lo: U32, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.requeue(gone, bare(d), 8n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{Two.P0{}, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == wk(rest(gone, Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{Two.P0{}, M.one(), d}, bs, k1, k2, k3, o1, o2, n10, n11}, 8n, done, todo, sold, lost)) : G.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def visit8(b: Two.Pos, +lo: U32, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{G.Belt{load(0n, b), lo, n}}, Some{track(43003360, 6n, False{})}, parts(e), t, 8n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{b, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == wk(turn_l(b, n, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)) : G.Work}:
  match b:
    case Two.P0{}:
      idle_l(Nat.is_eq(Two.nap(n), 60n), Two.nap(n), lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)
    case Two.P1{+p}:
      %Equal.sym(G.Moved, G.move1(0n, M.lead(p, 43003360, M.one()), parts(e), t, B.Lane{8n, Some{6n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{Two.P1{p}, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), moved_l(mv1(True{}, Pot{a1, a2, a3, fl}, M.lead(p, 43003360, M.one())), s1, s2, s3, fs, Bl{Two.P1{p}, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost), move1_l(a1, a2, a3, fl, s1, s2, s3, fs, Bl{Two.P1{p}, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11, e, t, M.lead(p, 43003360, M.one()), done, todo, sold, lost)) :
        {G.settle(8n, _) == wk(put_l(mv1(True{}, Pot{a1, a2, a3, fl}, M.lead(p, 43003360, M.one())), s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)) : G.Work}
      settled_l(mv1(True{}, Pot{a1, a2, a3, fl}, M.lead(p, 43003360, M.one())), s1, s2, s3, fs, Bl{Two.P1{p}, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)
    case Two.P2{+p, +q}:
      %Equal.sym(G.Moved, G.move2(0n, M.lead(p, 43003360, M.one()), 0n, q, 43003360, M.one(), parts(e), t, B.Lane{8n, Some{6n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{Two.P2{p, q}, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), moved_l(mv2(True{}, Pot{a1, a2, a3, fl}, M.lead(p, 43003360, M.one()), q), s1, s2, s3, fs, Bl{Two.P2{p, q}, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost), move2_l(a1, a2, a3, fl, s1, s2, s3, fs, Bl{Two.P2{p, q}, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11, e, t, M.lead(p, 43003360, M.one()), q, done, todo, sold, lost)) :
        {G.settle(8n, _) == wk(put_l(mv2(True{}, Pot{a1, a2, a3, fl}, M.lead(p, 43003360, M.one()), q), s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)) : G.Work}
      settled_l(mv2(True{}, Pot{a1, a2, a3, fl}, M.lead(p, 43003360, M.one()), q), s1, s2, s3, fs, Bl{Two.P2{p, q}, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)
    case Two.P3{+p, +q, +r}:
      %Equal.sym(G.Moved, G.move3(0n, M.lead(p, 43003360, M.one()), 0n, q, 0n, r, 43003360, M.one(), parts(e), t, B.Lane{8n, Some{6n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{Two.P3{p, q, r}, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), moved_l(mv3(True{}, Pot{a1, a2, a3, fl}, M.lead(p, 43003360, M.one()), q, r), s1, s2, s3, fs, Bl{Two.P3{p, q, r}, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost), move3_l(a1, a2, a3, fl, s1, s2, s3, fs, Bl{Two.P3{p, q, r}, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11, e, t, M.lead(p, 43003360, M.one()), q, r, done, todo, sold, lost)) :
        {G.settle(8n, _) == wk(put_l(mv3(True{}, Pot{a1, a2, a3, fl}, M.lead(p, 43003360, M.one()), q, r), s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)) : G.Work}
      settled_l(mv3(True{}, Pot{a1, a2, a3, fl}, M.lead(p, 43003360, M.one()), q, r), s1, s2, s3, fs, Bl{Two.P3{p, q, r}, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)

# ---- Belt 9 ----

# After its update, before it is put back: the work still holds its old cell.
def moved_s(o: Out, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> G.Moved:
  match o:
    case Out{Pot{s1, s2, s3, fs}, b, low}:
      G.Moved{G.Belt{load(2n, b), low, 0n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)}

def put_s(o: Out, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +bl: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match o:
    case Out{Pot{s1, s2, s3, fs}, b, low}:
      St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{b, low, 0n}, k1, k2, k3, o1, o2, n10, n11}, 9n <> done, todo, sold, lost}

def settled_s(o: Out, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.settle(9n, moved_s(o, a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)) == wk(put_s(o, a1, a2, a3, fl, bl, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)) : G.Work}:
  match o:
    case Out{Pot{s1, s2, s3, fs}, b, low}:
      {==}

def go1_s(end: Bool, m: Maybe<&2, Pot>, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +er: {through(False{}, Pot{s1, s2, s3, fs}) == m : Maybe<&2, Pot>}, +e: Gear, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.one.go(G.exits(end, parts(e), t, B.Lane{9n, Some{5n}, Game.North{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), 2n, p, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_s(at1(end, m, Pot{s1, s2, s3, fs}, p), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : G.Moved}:
  match end m:
    case False{} v:
      {==}
    case True{} Some{Pot{+x1, +x2, +x3, +j}}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), gave_s(Some{Pot{x1, x2, x3, j}}, a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost), give_s(Some{Pot{x1, x2, x3, j}}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, er, e, t, done, todo, sold, lost)) :
        {G.one.go(_, 2n, p, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_s(at1(True{}, Some{Pot{x1, x2, x3, j}}, Pot{s1, s2, s3, fs}, p), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : G.Moved}
      {==}
    case True{} None{}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), gave_s(None{}, a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost), give_s(None{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, er, e, t, done, todo, sold, lost)) :
        {G.one.go(_, 2n, p, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_s(at1(True{}, None{}, Pot{s1, s2, s3, fs}, p), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : G.Moved}
      {==}

def move1_s(+a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.move1(2n, p, parts(e), t, B.Lane{9n, Some{5n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_s(mv1(False{}, Pot{s1, s2, s3, fs}, p), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : G.Moved}:
  go1_s(U32.is_le(M.one(), p), through(False{}, Pot{s1, s2, s3, fs}), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, {==}, e, t, p, done, todo, sold, lost)

def go2_s(end: Bool, m: Maybe<&2, Pot>, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +er: {through(False{}, Pot{s1, s2, s3, fs}) == m : Maybe<&2, Pot>}, +e: Gear, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.two.go(G.exits(end, parts(e), t, B.Lane{9n, Some{5n}, Game.North{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), 2n, p, 2n, q, 43003360, M.one(), parts(e), t, B.Lane{9n, Some{5n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_s(at2(False{}, end, m, Pot{s1, s2, s3, fs}, p, q), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : G.Moved}:
  match end m:
    case False{} v:
      {==}
    case True{} Some{Pot{+x1, +x2, +x3, +j}}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), gave_s(Some{Pot{x1, x2, x3, j}}, a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost), give_s(Some{Pot{x1, x2, x3, j}}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, er, e, t, done, todo, sold, lost)) :
        {G.two.go(_, 2n, p, 2n, q, 43003360, M.one(), parts(e), t, B.Lane{9n, Some{5n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_s(at2(False{}, True{}, Some{Pot{x1, x2, x3, j}}, Pot{s1, s2, s3, fs}, p, q), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : G.Moved}
      move1_s(a1, a2, a3, fl, x1, x2, x3, j, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, t, M.lead(q, 43003360, M.one()), done, todo, sold, lost)
    case True{} None{}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), gave_s(None{}, a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost), give_s(None{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, er, e, t, done, todo, sold, lost)) :
        {G.two.go(_, 2n, p, 2n, q, 43003360, M.one(), parts(e), t, B.Lane{9n, Some{5n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_s(at2(False{}, True{}, None{}, Pot{s1, s2, s3, fs}, p, q), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : G.Moved}
      {==}

def move2_s(+a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.move2(2n, p, 2n, q, 43003360, M.one(), parts(e), t, B.Lane{9n, Some{5n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_s(mv2(False{}, Pot{s1, s2, s3, fs}, p, q), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : G.Moved}:
  go2_s(U32.is_le(M.one(), p), through(False{}, Pot{s1, s2, s3, fs}), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, {==}, e, t, p, q, done, todo, sold, lost)

def go3_s(end: Bool, m: Maybe<&2, Pot>, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +er: {through(False{}, Pot{s1, s2, s3, fs}) == m : Maybe<&2, Pot>}, +e: Gear, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.three.go(G.exits(end, parts(e), t, B.Lane{9n, Some{5n}, Game.North{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), 2n, p, 2n, q, 2n, r, 43003360, M.one(), parts(e), t, B.Lane{9n, Some{5n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_s(at3(False{}, end, m, Pot{s1, s2, s3, fs}, p, q, r), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : G.Moved}:
  match end m:
    case False{} v:
      {==}
    case True{} Some{Pot{+x1, +x2, +x3, +j}}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), gave_s(Some{Pot{x1, x2, x3, j}}, a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost), give_s(Some{Pot{x1, x2, x3, j}}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, er, e, t, done, todo, sold, lost)) :
        {G.three.go(_, 2n, p, 2n, q, 2n, r, 43003360, M.one(), parts(e), t, B.Lane{9n, Some{5n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_s(at3(False{}, True{}, Some{Pot{x1, x2, x3, j}}, Pot{s1, s2, s3, fs}, p, q, r), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : G.Moved}
      move2_s(a1, a2, a3, fl, x1, x2, x3, j, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, t, M.lead(q, 43003360, M.one()), r, done, todo, sold, lost)
    case True{} None{}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(e), t, Some{5n}, Game.North{}, B.From{9n, True{}, False{}, False{}, False{}, False{}}, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), gave_s(None{}, a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost), give_s(None{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, er, e, t, done, todo, sold, lost)) :
        {G.three.go(_, 2n, p, 2n, q, 2n, r, 43003360, M.one(), parts(e), t, B.Lane{9n, Some{5n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_s(at3(False{}, True{}, None{}, Pot{s1, s2, s3, fs}, p, q, r), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : G.Moved}
      {==}

def move3_s(+a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.move3(2n, p, 2n, q, 2n, r, 43003360, M.one(), parts(e), t, B.Lane{9n, Some{5n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_s(mv3(False{}, Pot{s1, s2, s3, fs}, p, q, r), a1, a2, a3, fl, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : G.Moved}:
  go3_s(U32.is_le(M.one(), p), through(False{}, Pot{s1, s2, s3, fs}), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, {==}, e, t, p, q, r, done, todo, sold, lost)

# The update of belt 9, in short.
def turn_s(b: Two.Pos, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match b:
    case Two.P0{}:
      rest(Nat.is_eq(Two.nap(n), 60n), Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{Two.P0{}, M.one(), Two.nap(n)}, k1, k2, k3, o1, o2, n10, n11}, 9n, done, todo, sold, lost)
    case Two.P1{+p}:
      put_s(mv1(False{}, Pot{s1, s2, s3, fs}, M.lead(p, 43003360, M.one())), a1, a2, a3, fl, bl, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)
    case Two.P2{+p, +q}:
      put_s(mv2(False{}, Pot{s1, s2, s3, fs}, M.lead(p, 43003360, M.one()), q), a1, a2, a3, fl, bl, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)
    case Two.P3{+p, +q, +r}:
      put_s(mv3(False{}, Pot{s1, s2, s3, fs}, M.lead(p, 43003360, M.one()), q, r), a1, a2, a3, fl, bl, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)

def idle_s(gone: Bool, +d: Nat, +lo: U32, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.requeue(gone, bare(d), 9n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{Two.P0{}, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == wk(rest(gone, Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{Two.P0{}, M.one(), d}, k1, k2, k3, o1, o2, n10, n11}, 9n, done, todo, sold, lost)) : G.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def visit9(b: Two.Pos, +lo: U32, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{G.Belt{load(2n, b), lo, n}}, Some{track(43003360, 5n, False{})}, parts(e), t, 9n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{b, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == wk(turn_s(b, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)) : G.Work}:
  match b:
    case Two.P0{}:
      idle_s(Nat.is_eq(Two.nap(n), 60n), Two.nap(n), lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)
    case Two.P1{+p}:
      %Equal.sym(G.Moved, G.move1(2n, M.lead(p, 43003360, M.one()), parts(e), t, B.Lane{9n, Some{5n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{Two.P1{p}, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), moved_s(mv1(False{}, Pot{s1, s2, s3, fs}, M.lead(p, 43003360, M.one())), a1, a2, a3, fl, bl, Bl{Two.P1{p}, lo, n}, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost), move1_s(a1, a2, a3, fl, s1, s2, s3, fs, bl, Bl{Two.P1{p}, lo, n}, k1, k2, k3, o1, o2, n10, n11, e, t, M.lead(p, 43003360, M.one()), done, todo, sold, lost)) :
        {G.settle(9n, _) == wk(put_s(mv1(False{}, Pot{s1, s2, s3, fs}, M.lead(p, 43003360, M.one())), a1, a2, a3, fl, bl, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)) : G.Work}
      settled_s(mv1(False{}, Pot{s1, s2, s3, fs}, M.lead(p, 43003360, M.one())), a1, a2, a3, fl, bl, Bl{Two.P1{p}, lo, n}, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)
    case Two.P2{+p, +q}:
      %Equal.sym(G.Moved, G.move2(2n, M.lead(p, 43003360, M.one()), 2n, q, 43003360, M.one(), parts(e), t, B.Lane{9n, Some{5n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{Two.P2{p, q}, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), moved_s(mv2(False{}, Pot{s1, s2, s3, fs}, M.lead(p, 43003360, M.one()), q), a1, a2, a3, fl, bl, Bl{Two.P2{p, q}, lo, n}, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost), move2_s(a1, a2, a3, fl, s1, s2, s3, fs, bl, Bl{Two.P2{p, q}, lo, n}, k1, k2, k3, o1, o2, n10, n11, e, t, M.lead(p, 43003360, M.one()), q, done, todo, sold, lost)) :
        {G.settle(9n, _) == wk(put_s(mv2(False{}, Pot{s1, s2, s3, fs}, M.lead(p, 43003360, M.one()), q), a1, a2, a3, fl, bl, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)) : G.Work}
      settled_s(mv2(False{}, Pot{s1, s2, s3, fs}, M.lead(p, 43003360, M.one()), q), a1, a2, a3, fl, bl, Bl{Two.P2{p, q}, lo, n}, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)
    case Two.P3{+p, +q, +r}:
      %Equal.sym(G.Moved, G.move3(2n, M.lead(p, 43003360, M.one()), 2n, q, 2n, r, 43003360, M.one(), parts(e), t, B.Lane{9n, Some{5n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{Two.P3{p, q, r}, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), moved_s(mv3(False{}, Pot{s1, s2, s3, fs}, M.lead(p, 43003360, M.one()), q, r), a1, a2, a3, fl, bl, Bl{Two.P3{p, q, r}, lo, n}, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost), move3_s(a1, a2, a3, fl, s1, s2, s3, fs, bl, Bl{Two.P3{p, q, r}, lo, n}, k1, k2, k3, o1, o2, n10, n11, e, t, M.lead(p, 43003360, M.one()), q, r, done, todo, sold, lost)) :
        {G.settle(9n, _) == wk(put_s(mv3(False{}, Pot{s1, s2, s3, fs}, M.lead(p, 43003360, M.one()), q, r), a1, a2, a3, fl, bl, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)) : G.Work}
      settled_s(mv3(False{}, Pot{s1, s2, s3, fs}, M.lead(p, 43003360, M.one()), q, r), a1, a2, a3, fl, bl, Bl{Two.P3{p, q, r}, lo, n}, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)

# ---- A mixer looks for its outlet belt ----

def pick1(h: Bool, k: Nat, later: Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match h:
    case True{}:
      Some{k}
    case False{}:
      later

# The outlet belt's place in the list, if it takes an item (ok). late: from turn on, else before it.
def wseek(cs: +List<Nat>, +k: Nat, +turn: Nat, +late: Bool, +ok: Bool) -> Maybe<&2, Nat>:
  match cs:
    case Nil{}:
      None{}
    case Con{0n, r}:
      pick1(Bool.not(Bool.xor(Nat.is_le(turn, k), late)) && ok, k, wseek(r, 1n+k, turn, late, ok))
    case Con{1n+c, r}:
      wseek(r, 1n+k, turn, late, ok)

def either(x: Maybe<&2, Nat>, y: Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match x:
    case Some{k}:
      Some{k}
    case None{}:
      y

def wscan(+cs: +List<Nat>, +turn: Nat, +ok: Bool) -> Maybe<&2, Nat>:
  either(wseek(cs, 0n, turn, True{}, ok), wseek(cs, 0n, turn, False{}, ok))

def none_picked(b: Bool, +k: Nat, x: Maybe<&2, Nat>, +e: {x == None{} : Maybe<&2, Nat>}) -> {pick1(b && False{}, k, x) == None{} : Maybe<&2, Nat>}:
  match b:
    case True{}:
      e
    case False{}:
      e

def wseek_no(cs: +List<Nat>, +k: Nat, +turn: Nat, +late: Bool) -> {wseek(cs, k, turn, late, False{}) == None{} : Maybe<&2, Nat>}:
  match cs:
    case Nil{}:
      {==}
    case Con{0n, +r}:
      none_picked(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), k, wseek(r, 1n+k, turn, late, False{}), wseek_no(r, 1n+k, turn, late))
    case Con{1n+c, +r}:
      wseek_no(r, 1n+k, turn, late)

def wscan_no(+cs: +List<Nat>, +turn: Nat) -> {wscan(cs, turn, False{}) == None{} : Maybe<&2, Nat>}:
  %Equal.sym(Maybe<&2, Nat>, wseek(cs, 0n, turn, True{}, False{}), None{}, wseek_no(cs, 0n, turn, True{})) :
    {either(_, wseek(cs, 0n, turn, False{}, False{})) == None{} : Maybe<&2, Nat>}
  wseek_no(cs, 0n, turn, False{})

def glass() -> G.Offer:
  G.only(1n, None{})

def first_w(ok: Bool) -> {G.first_taken(ok, 1n, u => None{}) == Two.pick1(~Nat, ok, 1n, None{}) : Maybe<&2, Nat>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def sought(+to: Nat, +d: Game.Rot, x: Maybe<&2, Nat>) -> Maybe<&2, G.Found>:
  match x:
    case None{}:
      None{}
    case Some{k}:
      Some{G.Found{k, to, d, 1n}}

def found_w(h: Bool, +to: Nat, +d: Game.Rot, +k: Nat, rest: Unit -> Maybe<&2, G.Found>, later: Maybe<&2, Nat>,
  e: {rest(Unit{}) == sought(to, d, later) : Maybe<&2, G.Found>}) ->
    {G.found(Two.pick1(~Nat, h, 1n, None{}), B.Way{to, d}, k, rest) == sought(to, d, pick1(h, k, later)) : Maybe<&2, G.Found>}:
  match h:
    case True{}:
      {==}
    case False{}:
      e

def sentz(x: Maybe<&2, Nat>, w: G.Work) -> Maybe<&2, G.Sent>:
  match x:
    case None{}:
      None{}
    case Some{k}:
      Some{G.Sent{1n+k, 1n, w}}

# side: the mixer stands beside the belt, not behind it.
def open_at(side: Bool, +lo: U32) -> Bool:
  match side:
    case True{}:
      U32.is_lt(M.side_gap(), lo)
    case False{}:
      U32.is_le(M.gap(), lo)

def put_on(+o: Bl, +y: U32) -> Bl:
  Bl{Two.pushed(bl_b(o), y), bl_lo(o), 0n}

def wakes(+o: Bl, +to: Nat, todo: +List<Nat>) -> +List<Nat>:
  M.wake(Nat.is_eq(bl_n(o), 60n), to, todo)

def offer(+cs: +List<Nat>, +t: Nat, +side: Bool, +o: Bl) -> Maybe<&2, Nat>:
  wscan(cs, t, Two.can(open_at(side, bl_lo(o)), bl_b(o)))

# ---- A mixer's update, in short ----

# What it changes: its lead and sand, itself, its outlet belt and the update order.
type Kv is Data:
  Kv{a: Nat, s: Nat, k: Kl, o: Bl, todo: +List<Nat>}

def mcraft(x: Maybe<&2, Nat>, a: Nat, s: Nat, m: Nat, p: U32, t: Nat, +o: Bl, todo: +List<Nat>, +y: U32, +to: Nat) -> Kv:
  match x:
    case Some{k}:
      Kv{a, s, Kl{m, p, 1n+k}, put_on(o, y), wakes(o, to, todo)}
    case None{}:
      Kv{a, s, Kl{1n+m, p, t}, o, todo}

def mheat(unfinished: Bool, c: Nat, s: Nat, m: Nat, +p: U32, fu: U32, +t: Nat, +cs: +List<Nat>, +side: Bool, +o: Bl, todo: +List<Nat>, +y: U32, +to: Nat) -> Kv:
  match unfinished:
    case True{}:
      Kv{1n+c, 1n+s, Kl{m, M.lower(p, 1073741824), t}, o, todo}
    case False{}:
      mcraft(offer(cs, t, side, o), c, s, m, M.lower((p - fu : U32), 1073741824), t, o, todo, y, to)

def mcook(ready: Bool, a: Nat, s: Nat, k: Kl, +g: U32, +fu: U32, +cs: +List<Nat>, +side: Bool, +o: Bl, todo: +List<Nat>, +y: U32, +to: Nat) -> Kv:
  match ready a s k:
    case True{} 1n+c 1n+d Kl{m, +p, +t}:
      mheat(U32.is_lt(M.rounded((p + g : U32)), fu), c, d, m, M.rounded((p + g : U32)), fu, t, cs, side, o, todo, y, to)
    case _ c d v:
      Kv{c, d, v, o, todo}

def mdump(fire: Bool, v: Kv, +cs: +List<Nat>, +side: Bool, +y: U32, +to: Nat) -> Kv:
  match fire v:
    case True{} Kv{a, s, Kl{1n+m, p, +t}, +o, todo}:
      mcraft(offer(cs, t, side, o), a, s, m, p, t, o, todo, y, to)
    case _ v:
      v

def ready(+t: B.Tick, m: Nat) -> Bool:
  B.warm_of(t) && Nat.is_lt(m, 10n)

def mkiln(+t: B.Tick, a: Nat, s: Nat, +k: Kl, +g: U32, +fu: U32, +cs: +List<Nat>, +side: Bool, +o: Bl, todo: +List<Nat>, +y: U32, +to: Nat) -> Kv:
  mdump(B.fire_of(t), mcook(ready(t, kl_m(k)), a, s, k, g, fu, cs, side, o, todo, y, to), cs, side, y, to)

# ---- Kiln A: where its blast compound goes ----

def other_A(now: Bool, c: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear) -> {G.due(now, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(0n), glass(), way_at(0n, 1n+c)) == None{} : Maybe<&2, Nat>}:
  match now c:
    case False{} _:
      {==}
    case True{} 0n:
      {==}
    case True{} 1n:
      {==}
    case True{} 2n+v:
      {==}

def own_A(now: Bool, +ok: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +ea: {G.accepts(3n, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), Some{3n}, G.part_at(parts(e), Some{3n}), Some{strip(1n, o1)}, Game.North{}, B.plain(0n), 1n) == ok : Bool}) -> {G.due(now, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(0n), glass(), way_at(0n, 0n)) == Two.pick1(~Nat, now && ok, 1n, None{}) : Maybe<&2, Nat>}:
  match now:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Bool, G.accepts(3n, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), Some{3n}, G.part_at(parts(e), Some{3n}), Some{strip(1n, o1)}, Game.North{}, B.plain(0n), 1n), ok, ea) : {G.first_taken(_, 1n, u => None{}) == Two.pick1(~Nat, ok, 1n, None{}) : Maybe<&2, Nat>}
      first_w(ok)

def seek_A(cs: +List<Nat>, +k: Nat, +turn: Nat, +late: Bool, +ok: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +ea: {G.accepts(3n, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), Some{3n}, G.part_at(parts(e), Some{3n}), Some{strip(1n, o1)}, Game.North{}, B.plain(0n), 1n) == ok : Bool}) ->
    {G.seek(ways_of(0n, cs), k, turn, late, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(0n), glass()) == sought(3n, Game.North{}, wseek(cs, k, turn, late, ok)) : Maybe<&2, G.Found>}:
  match cs:
    case Nil{}:
      {==}
    case Con{0n, +r}:
      %Equal.sym(Maybe<&2, Nat>, G.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(0n), glass(), way_at(0n, 0n)), Two.pick1(~Nat, Bool.not(Bool.xor(Nat.is_le(turn, k), late)) && ok, 1n, None{}), own_A(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), ok, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, ea)) :
        {G.found(_, way_at(0n, 0n), k, u => G.seek(ways_of(0n, r), 1n+k, turn, late, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(0n), glass())) == sought(3n, Game.North{}, pick1(Bool.not(Bool.xor(Nat.is_le(turn, k), late)) && ok, k, wseek(r, 1n+k, turn, late, ok))) : Maybe<&2, G.Found>}
      found_w(Bool.not(Bool.xor(Nat.is_le(turn, k), late)) && ok, 3n, Game.North{}, k, u => G.seek(ways_of(0n, r), 1n+k, turn, late, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(0n), glass()), wseek(r, 1n+k, turn, late, ok), seek_A(r, 1n+k, turn, late, ok, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, ea))
    case Con{1n+(+c), +r}:
      %Equal.sym(Maybe<&2, Nat>, G.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(0n), glass(), way_at(0n, 1n+c)), None{}, other_A(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), c, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e)) :
        {G.found(_, way_at(0n, 1n+c), k, u => G.seek(ways_of(0n, r), 1n+k, turn, late, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(0n), glass())) == sought(3n, Game.North{}, wseek(r, 1n+k, turn, late, ok)) : Maybe<&2, G.Found>}
      seek_A(r, 1n+k, turn, late, ok, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, ea)

def early_A(x: Maybe<&2, Nat>, +cs: +List<Nat>, +turn: Nat, +ok: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +ea: {G.accepts(3n, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), Some{3n}, G.part_at(parts(e), Some{3n}), Some{strip(1n, o1)}, Game.North{}, B.plain(0n), 1n) == ok : Bool}) ->
    {G.or_early(sought(3n, Game.North{}, x), ways_of(0n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(0n), glass()) == sought(3n, Game.North{}, either(x, wseek(cs, 0n, turn, False{}, ok))) : Maybe<&2, G.Found>}:
  match x:
    case Some{k}:
      {==}
    case None{}:
      seek_A(cs, 0n, turn, False{}, ok, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, ea)

def scan_A(+cs: +List<Nat>, +turn: Nat, +ok: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +ea: {G.accepts(3n, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), Some{3n}, G.part_at(parts(e), Some{3n}), Some{strip(1n, o1)}, Game.North{}, B.plain(0n), 1n) == ok : Bool}) ->
    {G.scan(ways_of(0n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(0n), glass()) == sought(3n, Game.North{}, wscan(cs, turn, ok)) : Maybe<&2, G.Found>}:
  %Equal.sym(Maybe<&2, G.Found>, G.seek(ways_of(0n, cs), 0n, turn, True{}, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(0n), glass()), sought(3n, Game.North{}, wseek(cs, 0n, turn, True{}, ok)), seek_A(cs, 0n, turn, True{}, ok, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, ea)) :
    {G.or_early(_, ways_of(0n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(0n), glass()) == sought(3n, Game.North{}, wscan(cs, turn, ok)) : Maybe<&2, G.Found>}
  early_A(wseek(cs, 0n, turn, True{}, ok), cs, turn, ok, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, ea)

def emit_A(x: Maybe<&2, Nat>, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +w: G.Work, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool,
  +h: {G.hand(3n, parts(e), t, Some{3n}, G.part_at(parts(e), Some{3n}), Some{strip(1n, o1)}, Game.North{}, B.plain(0n), 1n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == w : G.Work}) ->
    {G.emit(sought(3n, Game.North{}, x), parts(e), t, B.plain(0n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == sentz(x, w) : Maybe<&2, G.Sent>}:
  match x:
    case None{}:
      {==}
    case Some{k}:
      %Equal.sym(G.Work, G.hand(3n, parts(e), t, Some{3n}, G.part_at(parts(e), Some{3n}), Some{strip(1n, o1)}, Game.North{}, B.plain(0n), 1n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), w, h) :
        {Some{G.Sent{1n+k, 1n, _}} == Some{G.Sent{1n+k, 1n, w}} : Maybe<&2, G.Sent>}
      {==}

def unload_A.at(open: Bool, b: Two.Pos, +lo: U32, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o2: Bl, +n10: Nat, +n11: Nat, +cs: +List<Nat>, +turn: Nat, +er: {open_at(False{}, lo) == open : Bool}, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.unload(parts(e), t, 0n, ways_of(0n, cs), turn, glass(), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{b, lo, n}, o2, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, Two.can(open, b)), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, put_on(Bl{b, lo, n}, 0), o2, n10, n11}, done, wakes(Bl{b, lo, n}, 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}:
  match open b:
    case True{} Two.P0{}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan(ways_of(0n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P0{}, lo, n}, o2, n10, n11}), B.plain(0n), glass()), sought(3n, Game.North{}, wscan(cs, turn, True{})), scan_A(cs, turn, True{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, Bl{Two.P0{}, lo, n}, o2, n10, n11, e, (%Equal.sym(Bool, open_at(False{}, lo), True{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P0{}), 1n, 0, lo)) == True{} : Bool} {==}))) :
        {G.emit(_, parts(e), t, B.plain(0n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P0{}, lo, n}, o2, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, True{}), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, put_on(Bl{Two.P0{}, lo, n}, 0), o2, n10, n11}, done, wakes(Bl{Two.P0{}, lo, n}, 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      emit_A(wscan(cs, turn, True{}), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, Bl{Two.P0{}, lo, n}, o2, n10, n11, e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, put_on(Bl{Two.P0{}, lo, n}, 0), o2, n10, n11}, done, wakes(Bl{Two.P0{}, lo, n}, 3n, todo), sold, lost), done, todo, sold, lost,
        (%Equal.sym(Bool, open_at(False{}, lo), True{}, er) : {G.stored(G.belt_in(_ && True{}, load(1n, Two.P0{}), 1n, 0, lo), Nat.is_eq(n, 60n), Some{3n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P0{}, lo, n}, o2, n10, n11}, done, todo, sold, lost)) == work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, put_on(Bl{Two.P0{}, lo, n}, 0), o2, n10, n11}, done, wakes(Bl{Two.P0{}, lo, n}, 3n, todo), sold, lost) : G.Work} {==}))
    case True{} Two.P1{+p}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan(ways_of(0n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P1{p}, lo, n}, o2, n10, n11}), B.plain(0n), glass()), sought(3n, Game.North{}, wscan(cs, turn, True{})), scan_A(cs, turn, True{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, Bl{Two.P1{p}, lo, n}, o2, n10, n11, e, (%Equal.sym(Bool, open_at(False{}, lo), True{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P1{p}), 1n, 0, lo)) == True{} : Bool} {==}))) :
        {G.emit(_, parts(e), t, B.plain(0n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P1{p}, lo, n}, o2, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, True{}), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, put_on(Bl{Two.P1{p}, lo, n}, 0), o2, n10, n11}, done, wakes(Bl{Two.P1{p}, lo, n}, 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      emit_A(wscan(cs, turn, True{}), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, Bl{Two.P1{p}, lo, n}, o2, n10, n11, e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, put_on(Bl{Two.P1{p}, lo, n}, 0), o2, n10, n11}, done, wakes(Bl{Two.P1{p}, lo, n}, 3n, todo), sold, lost), done, todo, sold, lost,
        (%Equal.sym(Bool, open_at(False{}, lo), True{}, er) : {G.stored(G.belt_in(_ && True{}, load(1n, Two.P1{p}), 1n, 0, lo), Nat.is_eq(n, 60n), Some{3n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P1{p}, lo, n}, o2, n10, n11}, done, todo, sold, lost)) == work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, put_on(Bl{Two.P1{p}, lo, n}, 0), o2, n10, n11}, done, wakes(Bl{Two.P1{p}, lo, n}, 3n, todo), sold, lost) : G.Work} {==}))
    case True{} Two.P2{+p, +q}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan(ways_of(0n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P2{p, q}, lo, n}, o2, n10, n11}), B.plain(0n), glass()), sought(3n, Game.North{}, wscan(cs, turn, True{})), scan_A(cs, turn, True{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, Bl{Two.P2{p, q}, lo, n}, o2, n10, n11, e, (%Equal.sym(Bool, open_at(False{}, lo), True{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P2{p, q}), 1n, 0, lo)) == True{} : Bool} {==}))) :
        {G.emit(_, parts(e), t, B.plain(0n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P2{p, q}, lo, n}, o2, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, True{}), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, put_on(Bl{Two.P2{p, q}, lo, n}, 0), o2, n10, n11}, done, wakes(Bl{Two.P2{p, q}, lo, n}, 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      emit_A(wscan(cs, turn, True{}), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, Bl{Two.P2{p, q}, lo, n}, o2, n10, n11, e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, put_on(Bl{Two.P2{p, q}, lo, n}, 0), o2, n10, n11}, done, wakes(Bl{Two.P2{p, q}, lo, n}, 3n, todo), sold, lost), done, todo, sold, lost,
        (%Equal.sym(Bool, open_at(False{}, lo), True{}, er) : {G.stored(G.belt_in(_ && True{}, load(1n, Two.P2{p, q}), 1n, 0, lo), Nat.is_eq(n, 60n), Some{3n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P2{p, q}, lo, n}, o2, n10, n11}, done, todo, sold, lost)) == work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, put_on(Bl{Two.P2{p, q}, lo, n}, 0), o2, n10, n11}, done, wakes(Bl{Two.P2{p, q}, lo, n}, 3n, todo), sold, lost) : G.Work} {==}))
    case True{} Two.P3{+p, +q, +r}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan(ways_of(0n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P3{p, q, r}, lo, n}, o2, n10, n11}), B.plain(0n), glass()), sought(3n, Game.North{}, wscan(cs, turn, False{})), scan_A(cs, turn, False{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, Bl{Two.P3{p, q, r}, lo, n}, o2, n10, n11, e, (%Equal.sym(Bool, open_at(False{}, lo), True{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P3{p, q, r}), 1n, 0, lo)) == False{} : Bool} {==}))) :
        {G.emit(_, parts(e), t, B.plain(0n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P3{p, q, r}, lo, n}, o2, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, False{}), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, put_on(Bl{Two.P3{p, q, r}, lo, n}, 0), o2, n10, n11}, done, wakes(Bl{Two.P3{p, q, r}, lo, n}, 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      %Equal.sym(Maybe<&2, Nat>, wscan(cs, turn, False{}), None{}, wscan_no(cs, turn)) :
        {G.emit(sought(3n, Game.North{}, _), parts(e), t, B.plain(0n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P3{p, q, r}, lo, n}, o2, n10, n11}, done, todo, sold, lost)) == sentz(_, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, put_on(Bl{Two.P3{p, q, r}, lo, n}, 0), o2, n10, n11}, done, wakes(Bl{Two.P3{p, q, r}, lo, n}, 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      {==}
    case False{} Two.P0{}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan(ways_of(0n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P0{}, lo, n}, o2, n10, n11}), B.plain(0n), glass()), sought(3n, Game.North{}, wscan(cs, turn, False{})), scan_A(cs, turn, False{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, Bl{Two.P0{}, lo, n}, o2, n10, n11, e, (%Equal.sym(Bool, open_at(False{}, lo), False{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P0{}), 1n, 0, lo)) == False{} : Bool} {==}))) :
        {G.emit(_, parts(e), t, B.plain(0n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P0{}, lo, n}, o2, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, False{}), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, put_on(Bl{Two.P0{}, lo, n}, 0), o2, n10, n11}, done, wakes(Bl{Two.P0{}, lo, n}, 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      %Equal.sym(Maybe<&2, Nat>, wscan(cs, turn, False{}), None{}, wscan_no(cs, turn)) :
        {G.emit(sought(3n, Game.North{}, _), parts(e), t, B.plain(0n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P0{}, lo, n}, o2, n10, n11}, done, todo, sold, lost)) == sentz(_, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, put_on(Bl{Two.P0{}, lo, n}, 0), o2, n10, n11}, done, wakes(Bl{Two.P0{}, lo, n}, 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      {==}
    case False{} Two.P1{+p}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan(ways_of(0n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P1{p}, lo, n}, o2, n10, n11}), B.plain(0n), glass()), sought(3n, Game.North{}, wscan(cs, turn, False{})), scan_A(cs, turn, False{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, Bl{Two.P1{p}, lo, n}, o2, n10, n11, e, (%Equal.sym(Bool, open_at(False{}, lo), False{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P1{p}), 1n, 0, lo)) == False{} : Bool} {==}))) :
        {G.emit(_, parts(e), t, B.plain(0n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P1{p}, lo, n}, o2, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, False{}), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, put_on(Bl{Two.P1{p}, lo, n}, 0), o2, n10, n11}, done, wakes(Bl{Two.P1{p}, lo, n}, 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      %Equal.sym(Maybe<&2, Nat>, wscan(cs, turn, False{}), None{}, wscan_no(cs, turn)) :
        {G.emit(sought(3n, Game.North{}, _), parts(e), t, B.plain(0n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P1{p}, lo, n}, o2, n10, n11}, done, todo, sold, lost)) == sentz(_, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, put_on(Bl{Two.P1{p}, lo, n}, 0), o2, n10, n11}, done, wakes(Bl{Two.P1{p}, lo, n}, 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      {==}
    case False{} Two.P2{+p, +q}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan(ways_of(0n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P2{p, q}, lo, n}, o2, n10, n11}), B.plain(0n), glass()), sought(3n, Game.North{}, wscan(cs, turn, False{})), scan_A(cs, turn, False{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, Bl{Two.P2{p, q}, lo, n}, o2, n10, n11, e, (%Equal.sym(Bool, open_at(False{}, lo), False{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P2{p, q}), 1n, 0, lo)) == False{} : Bool} {==}))) :
        {G.emit(_, parts(e), t, B.plain(0n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P2{p, q}, lo, n}, o2, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, False{}), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, put_on(Bl{Two.P2{p, q}, lo, n}, 0), o2, n10, n11}, done, wakes(Bl{Two.P2{p, q}, lo, n}, 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      %Equal.sym(Maybe<&2, Nat>, wscan(cs, turn, False{}), None{}, wscan_no(cs, turn)) :
        {G.emit(sought(3n, Game.North{}, _), parts(e), t, B.plain(0n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P2{p, q}, lo, n}, o2, n10, n11}, done, todo, sold, lost)) == sentz(_, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, put_on(Bl{Two.P2{p, q}, lo, n}, 0), o2, n10, n11}, done, wakes(Bl{Two.P2{p, q}, lo, n}, 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      {==}
    case False{} Two.P3{+p, +q, +r}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan(ways_of(0n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P3{p, q, r}, lo, n}, o2, n10, n11}), B.plain(0n), glass()), sought(3n, Game.North{}, wscan(cs, turn, False{})), scan_A(cs, turn, False{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, Bl{Two.P3{p, q, r}, lo, n}, o2, n10, n11, e, (%Equal.sym(Bool, open_at(False{}, lo), False{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P3{p, q, r}), 1n, 0, lo)) == False{} : Bool} {==}))) :
        {G.emit(_, parts(e), t, B.plain(0n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P3{p, q, r}, lo, n}, o2, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, False{}), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, put_on(Bl{Two.P3{p, q, r}, lo, n}, 0), o2, n10, n11}, done, wakes(Bl{Two.P3{p, q, r}, lo, n}, 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      %Equal.sym(Maybe<&2, Nat>, wscan(cs, turn, False{}), None{}, wscan_no(cs, turn)) :
        {G.emit(sought(3n, Game.North{}, _), parts(e), t, B.plain(0n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P3{p, q, r}, lo, n}, o2, n10, n11}, done, todo, sold, lost)) == sentz(_, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, put_on(Bl{Two.P3{p, q, r}, lo, n}, 0), o2, n10, n11}, done, wakes(Bl{Two.P3{p, q, r}, lo, n}, 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      {==}

def unload_A(o1: Bl, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o2: Bl, +n10: Nat, +n11: Nat, +cs: +List<Nat>, +turn: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.unload(parts(e), t, 0n, ways_of(0n, cs), turn, glass(), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == sentz(offer(cs, turn, False{}, o1), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, put_on(o1, 0), o2, n10, n11}, done, wakes(o1, 3n, todo), sold, lost)) : Maybe<&2, G.Sent>}:
  match o1:
    case Bl{+b, +lo, +n}:
      unload_A.at(open_at(False{}, lo), b, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o2, n10, n11, cs, turn, {==}, e, t, done, todo, sold, lost)

# ---- Kiln A's update ----

# Before it is put back: the work still holds its old cell.
def moved_A(v: Kv, +x1: Nat, +x2: Nat, +x3: Kl, +a2: Nat, +a3: Nat, +fl: Bool, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k2: Kl, +k3: Kl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> G.Moved:
  match v:
    case Kv{a, s, k, o, todo}:
      G.Moved{craft(a, s, k), work(Z{Pot{x1, a2, a3, fl}, Pot{x2, s2, s3, fs}, bl, bs, x3, k2, k3, o, o2, n10, n11}, done, todo, sold, lost)}

def put_A(v: Kv, +a2: Nat, +a3: Nat, +fl: Bool, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k2: Kl, +k3: Kl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match v:
    case Kv{a, s, k, o, todo}:
      St{Z{Pot{a, a2, a3, fl}, Pot{s, s2, s3, fs}, bl, bs, k, k2, k3, o, o2, n10, n11}, 0n <> done, todo, sold, lost}

def settled_A(v: Kv, +x1: Nat, +x2: Nat, +x3: Kl, +a2: Nat, +a3: Nat, +fl: Bool, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k2: Kl, +k3: Kl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.settle(0n, moved_A(v, x1, x2, x3, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, done, sold, lost)) == wk(put_A(v, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, done, sold, lost)) : G.Work}:
  match v:
    case Kv{a, s, k, o, todo}:
      {==}

def crafted_A(x: Maybe<&2, Nat>, +a: Nat, +s: Nat, +m: Nat, +p: U32, +tn: Nat, +x1: Nat, +x2: Nat, +x3: Kl, +a2: Nat, +a3: Nat, +fl: Bool, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k2: Kl, +k3: Kl, +o2: Bl, +n10: Nat, +n11: Nat, +o: Bl, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.crafted(sentz(x, work(Z{Pot{x1, a2, a3, fl}, Pot{x2, s2, s3, fs}, bl, bs, x3, k2, k3, put_on(o, 0), o2, n10, n11}, done, wakes(o, 3n, todo), sold, lost)), Rs.blast_mixer(), [a, m, s], p, tn, work(Z{Pot{x1, a2, a3, fl}, Pot{x2, s2, s3, fs}, bl, bs, x3, k2, k3, o, o2, n10, n11}, done, todo, sold, lost)) == moved_A(mcraft(x, a, s, m, p, tn, o, todo, 0, 3n), x1, x2, x3, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, done, sold, lost) : G.Moved}:
  match x:
    case Some{k}:
      {==}
    case None{}:
      {==}

def dumped_A(x: Maybe<&2, Nat>, +a: Nat, +s: Nat, +m: Nat, +p: U32, +tn: Nat, +x1: Nat, +x2: Nat, +x3: Kl, +a2: Nat, +a3: Nat, +fl: Bool, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k2: Kl, +k3: Kl, +o2: Bl, +n10: Nat, +n11: Nat, +o: Bl, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.dumped(sentz(x, work(Z{Pot{x1, a2, a3, fl}, Pot{x2, s2, s3, fs}, bl, bs, x3, k2, k3, put_on(o, 0), o2, n10, n11}, done, wakes(o, 3n, todo), sold, lost)), Rs.blast_mixer(), [a, 1n+m, s], p, tn, work(Z{Pot{x1, a2, a3, fl}, Pot{x2, s2, s3, fs}, bl, bs, x3, k2, k3, o, o2, n10, n11}, done, todo, sold, lost)) == moved_A(mcraft(x, a, s, m, p, tn, o, todo, 0, 3n), x1, x2, x3, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, done, sold, lost) : G.Moved}:
  match x:
    case Some{+k}:
      %Equal.sym(Nat, Nat.sub(m, 0n), m, Q.sub_zero(m)) :
        {G.Moved{G.Craft{Rs.blast_mixer(), [a, _, s], p, 1n+k}, work(Z{Pot{x1, a2, a3, fl}, Pot{x2, s2, s3, fs}, bl, bs, x3, k2, k3, put_on(o, 0), o2, n10, n11}, done, wakes(o, 3n, todo), sold, lost)} == moved_A(mcraft(Some{k}, a, s, m, p, tn, o, todo, 0, 3n), x1, x2, x3, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, done, sold, lost) : G.Moved}
      {==}
    case None{}:
      {==}

def heat_A(unfinished: Bool, +c: Nat, +s: Nat, +m: Nat, +p: U32, +tn: Nat, +x1: Nat, +x2: Nat, +x3: Kl, +a2: Nat, +a3: Nat, +fl: Bool, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k2: Kl, +k3: Kl, +o2: Bl, +n10: Nat, +n11: Nat, +o: Bl, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.heat(unfinished, Rs.blast_mixer(), [1n+c, m, 1n+s], p, mark(e), tn, parts(e), t, 0n, ways_of(0n, nest_a(e)), work(Z{Pot{x1, a2, a3, fl}, Pot{x2, s2, s3, fs}, bl, bs, x3, k2, k3, o, o2, n10, n11}, done, todo, sold, lost)) == moved_A(mheat(unfinished, c, s, m, p, mark(e), tn, nest_a(e), False{}, o, todo, 0, 3n), x1, x2, x3, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, done, sold, lost) : G.Moved}:
  match unfinished:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(+List<Nat>, G.paid([1n+c, m, 1n+s], [1n, 0n, 1n]), [c, m, s], Q.paid_eq(c, m, s)) :
        {G.crafted(G.unload(parts(e), t, 0n, ways_of(0n, nest_a(e)), tn, glass(), work(Z{Pot{x1, a2, a3, fl}, Pot{x2, s2, s3, fs}, bl, bs, x3, k2, k3, o, o2, n10, n11}, done, todo, sold, lost)), Rs.blast_mixer(), _, M.lower((p - mark(e) : U32), 1073741824), tn, work(Z{Pot{x1, a2, a3, fl}, Pot{x2, s2, s3, fs}, bl, bs, x3, k2, k3, o, o2, n10, n11}, done, todo, sold, lost)) == moved_A(mheat(False{}, c, s, m, p, mark(e), tn, nest_a(e), False{}, o, todo, 0, 3n), x1, x2, x3, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, done, sold, lost) : G.Moved}
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(parts(e), t, 0n, ways_of(0n, nest_a(e)), tn, glass(), work(Z{Pot{x1, a2, a3, fl}, Pot{x2, s2, s3, fs}, bl, bs, x3, k2, k3, o, o2, n10, n11}, done, todo, sold, lost)), sentz(offer(nest_a(e), tn, False{}, o), work(Z{Pot{x1, a2, a3, fl}, Pot{x2, s2, s3, fs}, bl, bs, x3, k2, k3, put_on(o, 0), o2, n10, n11}, done, wakes(o, 3n, todo), sold, lost)), unload_A(o, x1, a2, a3, fl, x2, s2, s3, fs, bl, bs, x3, k2, k3, o2, n10, n11, nest_a(e), tn, e, t, done, todo, sold, lost)) :
        {G.crafted(_, Rs.blast_mixer(), [c, m, s], M.lower((p - mark(e) : U32), 1073741824), tn, work(Z{Pot{x1, a2, a3, fl}, Pot{x2, s2, s3, fs}, bl, bs, x3, k2, k3, o, o2, n10, n11}, done, todo, sold, lost)) == moved_A(mheat(False{}, c, s, m, p, mark(e), tn, nest_a(e), False{}, o, todo, 0, 3n), x1, x2, x3, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, done, sold, lost) : G.Moved}
      crafted_A(offer(nest_a(e), tn, False{}, o), c, s, m, M.lower((p - mark(e) : U32), 1073741824), tn, x1, x2, x3, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, o, done, todo, sold, lost)

def cook_A(ready: Bool, a: Nat, s: Nat, +m: Nat, +p: U32, +tn: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k2: Kl, +k3: Kl, +o2: Bl, +n10: Nat, +n11: Nat, +o: Bl, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.cook(ready && G.affords([a, m, s], [1n, 0n, 1n]), Rs.blast_mixer(), [a, m, s], p, tn, gain(e), mark(e), parts(e), t, 0n, ways_of(0n, nest_a(e)), work(Z{Pot{a, a2, a3, fl}, Pot{s, s2, s3, fs}, bl, bs, Kl{m, p, tn}, k2, k3, o, o2, n10, n11}, done, todo, sold, lost)) == moved_A(mcook(ready, a, s, Kl{m, p, tn}, gain(e), mark(e), nest_a(e), False{}, o, todo, 0, 3n), a, s, Kl{m, p, tn}, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, done, sold, lost) : G.Moved}:
  match ready a s:
    case False{} _ _:
      {==}
    case True{} 0n _:
      {==}
    case True{} 1n+(+c) 0n:
      %Equal.sym(Bool, G.affords([1n+c, m, 0n], [1n, 0n, 1n]), False{}, Q.affords_no(c, m)) :
        {G.cook(_, Rs.blast_mixer(), [1n+c, m, 0n], p, tn, gain(e), mark(e), parts(e), t, 0n, ways_of(0n, nest_a(e)), work(Z{Pot{1n+c, a2, a3, fl}, Pot{0n, s2, s3, fs}, bl, bs, Kl{m, p, tn}, k2, k3, o, o2, n10, n11}, done, todo, sold, lost)) == moved_A(mcook(True{}, 1n+c, 0n, Kl{m, p, tn}, gain(e), mark(e), nest_a(e), False{}, o, todo, 0, 3n), 1n+c, 0n, Kl{m, p, tn}, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, done, sold, lost) : G.Moved}
      {==}
    case True{} 1n+(+c) 1n+(+d):
      %Equal.sym(Bool, G.affords([1n+c, m, 1n+d], [1n, 0n, 1n]), True{}, Q.affords_yes(c, m, d)) :
        {G.cook(_, Rs.blast_mixer(), [1n+c, m, 1n+d], p, tn, gain(e), mark(e), parts(e), t, 0n, ways_of(0n, nest_a(e)), work(Z{Pot{1n+c, a2, a3, fl}, Pot{1n+d, s2, s3, fs}, bl, bs, Kl{m, p, tn}, k2, k3, o, o2, n10, n11}, done, todo, sold, lost)) == moved_A(mcook(True{}, 1n+c, 1n+d, Kl{m, p, tn}, gain(e), mark(e), nest_a(e), False{}, o, todo, 0, 3n), 1n+c, 1n+d, Kl{m, p, tn}, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, done, sold, lost) : G.Moved}
      heat_A(U32.is_lt(M.rounded((p + gain(e) : U32)), mark(e)), c, d, m, M.rounded((p + gain(e) : U32)), tn, 1n+c, 1n+d, Kl{m, p, tn}, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, o, e, t, done, todo, sold, lost)

def dump_A(fire: Bool, v: Kv, +x1: Nat, +x2: Nat, +x3: Kl, +a2: Nat, +a3: Nat, +fl: Bool, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k2: Kl, +k3: Kl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.dump(fire, parts(e), t, 0n, ways_of(0n, nest_a(e)), moved_A(v, x1, x2, x3, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, done, sold, lost)) == moved_A(mdump(fire, v, nest_a(e), False{}, 0, 3n), x1, x2, x3, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, done, sold, lost) : G.Moved}:
  match fire v:
    case False{} Kv{a, s, k, o, todo}:
      {==}
    case True{} Kv{a, s, Kl{0n, p, tn}, o, todo}:
      {==}
    case True{} Kv{+a, +s, Kl{1n+(+m), +p, +tn}, +o, +todo}:
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(parts(e), t, 0n, ways_of(0n, nest_a(e)), tn, glass(), work(Z{Pot{x1, a2, a3, fl}, Pot{x2, s2, s3, fs}, bl, bs, x3, k2, k3, o, o2, n10, n11}, done, todo, sold, lost)), sentz(offer(nest_a(e), tn, False{}, o), work(Z{Pot{x1, a2, a3, fl}, Pot{x2, s2, s3, fs}, bl, bs, x3, k2, k3, put_on(o, 0), o2, n10, n11}, done, wakes(o, 3n, todo), sold, lost)), unload_A(o, x1, a2, a3, fl, x2, s2, s3, fs, bl, bs, x3, k2, k3, o2, n10, n11, nest_a(e), tn, e, t, done, todo, sold, lost)) :
        {G.dumped(_, Rs.blast_mixer(), [a, 1n+m, s], p, tn, work(Z{Pot{x1, a2, a3, fl}, Pot{x2, s2, s3, fs}, bl, bs, x3, k2, k3, o, o2, n10, n11}, done, todo, sold, lost)) == moved_A(mcraft(offer(nest_a(e), tn, False{}, o), a, s, m, p, tn, o, todo, 0, 3n), x1, x2, x3, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, done, sold, lost) : G.Moved}
      dumped_A(offer(nest_a(e), tn, False{}, o), a, s, m, p, tn, x1, x2, x3, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, o, done, todo, sold, lost)

def turn_A(a1: Nat, s1: Nat, +k1: Kl, +o1: Bl, +a2: Nat, +a3: Nat, +fl: Bool, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k2: Kl, +k3: Kl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  put_A(mkiln(t, a1, s1, k1, gain(e), mark(e), nest_a(e), False{}, o1, todo, 0, 3n), a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, done, sold, lost)

def visit0(k1: Kl, +a1: Nat, +s1: Nat, +o1: Bl, +a2: Nat, +a3: Nat, +fl: Bool, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k2: Kl, +k3: Kl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{craft(a1, s1, k1)}, Some{oven_at(e, ways_of(0n, nest_a(e)))}, parts(e), t, 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == wk(turn_A(a1, s1, k1, o1, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, e, t, done, todo, sold, lost)) : G.Work}:
  match k1:
    case Kl{+m, +p, +tn}:
      %Equal.sym(G.Moved, G.cook(ready(t, m) && G.affords([a1, m, s1], [1n, 0n, 1n]), Rs.blast_mixer(), [a1, m, s1], p, tn, gain(e), mark(e), parts(e), t, 0n, ways_of(0n, nest_a(e)), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, Kl{m, p, tn}, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), moved_A(mcook(ready(t, m), a1, s1, Kl{m, p, tn}, gain(e), mark(e), nest_a(e), False{}, o1, todo, 0, 3n), a1, s1, Kl{m, p, tn}, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, done, sold, lost), cook_A(ready(t, m), a1, s1, m, p, tn, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, o1, e, t, done, todo, sold, lost)) :
        {G.settle(0n, G.dump(B.fire_of(t), parts(e), t, 0n, ways_of(0n, nest_a(e)), _)) == wk(turn_A(a1, s1, Kl{m, p, tn}, o1, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, e, t, done, todo, sold, lost)) : G.Work}
      %Equal.sym(G.Moved, G.dump(B.fire_of(t), parts(e), t, 0n, ways_of(0n, nest_a(e)), moved_A(mcook(ready(t, m), a1, s1, Kl{m, p, tn}, gain(e), mark(e), nest_a(e), False{}, o1, todo, 0, 3n), a1, s1, Kl{m, p, tn}, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, done, sold, lost)), moved_A(mkiln(t, a1, s1, Kl{m, p, tn}, gain(e), mark(e), nest_a(e), False{}, o1, todo, 0, 3n), a1, s1, Kl{m, p, tn}, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, done, sold, lost), dump_A(B.fire_of(t), mcook(ready(t, m), a1, s1, Kl{m, p, tn}, gain(e), mark(e), nest_a(e), False{}, o1, todo, 0, 3n), a1, s1, Kl{m, p, tn}, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, e, t, done, sold, lost)) :
        {G.settle(0n, _) == wk(turn_A(a1, s1, Kl{m, p, tn}, o1, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, e, t, done, todo, sold, lost)) : G.Work}
      settled_A(mkiln(t, a1, s1, Kl{m, p, tn}, gain(e), mark(e), nest_a(e), False{}, o1, todo, 0, 3n), a1, s1, Kl{m, p, tn}, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, done, sold, lost)

# ---- Kiln B: where its blast compound goes ----

def other_B(now: Bool, c: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear) -> {G.due(now, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(1n), glass(), way_at(1n, 1n+c)) == None{} : Maybe<&2, Nat>}:
  match now c:
    case False{} _:
      {==}
    case True{} 0n:
      {==}
    case True{} 1n:
      {==}
    case True{} 2n:
      {==}
    case True{} 3n:
      {==}
    case True{} 4n+v:
      {==}

def own_B(now: Bool, +ok: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +ea: {G.accepts(3n, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), Some{4n}, G.part_at(parts(e), Some{4n}), Some{strip(1n, o2)}, Game.East{}, B.plain(1n), 1n) == ok : Bool}) -> {G.due(now, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(1n), glass(), way_at(1n, 0n)) == Two.pick1(~Nat, now && ok, 1n, None{}) : Maybe<&2, Nat>}:
  match now:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Bool, G.accepts(3n, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), Some{4n}, G.part_at(parts(e), Some{4n}), Some{strip(1n, o2)}, Game.East{}, B.plain(1n), 1n), ok, ea) : {G.first_taken(_, 1n, u => None{}) == Two.pick1(~Nat, ok, 1n, None{}) : Maybe<&2, Nat>}
      first_w(ok)

def seek_B(cs: +List<Nat>, +k: Nat, +turn: Nat, +late: Bool, +ok: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +ea: {G.accepts(3n, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), Some{4n}, G.part_at(parts(e), Some{4n}), Some{strip(1n, o2)}, Game.East{}, B.plain(1n), 1n) == ok : Bool}) ->
    {G.seek(ways_of(1n, cs), k, turn, late, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(1n), glass()) == sought(4n, Game.East{}, wseek(cs, k, turn, late, ok)) : Maybe<&2, G.Found>}:
  match cs:
    case Nil{}:
      {==}
    case Con{0n, +r}:
      %Equal.sym(Maybe<&2, Nat>, G.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(1n), glass(), way_at(1n, 0n)), Two.pick1(~Nat, Bool.not(Bool.xor(Nat.is_le(turn, k), late)) && ok, 1n, None{}), own_B(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), ok, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, ea)) :
        {G.found(_, way_at(1n, 0n), k, u => G.seek(ways_of(1n, r), 1n+k, turn, late, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(1n), glass())) == sought(4n, Game.East{}, pick1(Bool.not(Bool.xor(Nat.is_le(turn, k), late)) && ok, k, wseek(r, 1n+k, turn, late, ok))) : Maybe<&2, G.Found>}
      found_w(Bool.not(Bool.xor(Nat.is_le(turn, k), late)) && ok, 4n, Game.East{}, k, u => G.seek(ways_of(1n, r), 1n+k, turn, late, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(1n), glass()), wseek(r, 1n+k, turn, late, ok), seek_B(r, 1n+k, turn, late, ok, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, ea))
    case Con{1n+(+c), +r}:
      %Equal.sym(Maybe<&2, Nat>, G.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(1n), glass(), way_at(1n, 1n+c)), None{}, other_B(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), c, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e)) :
        {G.found(_, way_at(1n, 1n+c), k, u => G.seek(ways_of(1n, r), 1n+k, turn, late, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(1n), glass())) == sought(4n, Game.East{}, wseek(r, 1n+k, turn, late, ok)) : Maybe<&2, G.Found>}
      seek_B(r, 1n+k, turn, late, ok, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, ea)

def early_B(x: Maybe<&2, Nat>, +cs: +List<Nat>, +turn: Nat, +ok: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +ea: {G.accepts(3n, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), Some{4n}, G.part_at(parts(e), Some{4n}), Some{strip(1n, o2)}, Game.East{}, B.plain(1n), 1n) == ok : Bool}) ->
    {G.or_early(sought(4n, Game.East{}, x), ways_of(1n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(1n), glass()) == sought(4n, Game.East{}, either(x, wseek(cs, 0n, turn, False{}, ok))) : Maybe<&2, G.Found>}:
  match x:
    case Some{k}:
      {==}
    case None{}:
      seek_B(cs, 0n, turn, False{}, ok, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, ea)

def scan_B(+cs: +List<Nat>, +turn: Nat, +ok: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +ea: {G.accepts(3n, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), Some{4n}, G.part_at(parts(e), Some{4n}), Some{strip(1n, o2)}, Game.East{}, B.plain(1n), 1n) == ok : Bool}) ->
    {G.scan(ways_of(1n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(1n), glass()) == sought(4n, Game.East{}, wscan(cs, turn, ok)) : Maybe<&2, G.Found>}:
  %Equal.sym(Maybe<&2, G.Found>, G.seek(ways_of(1n, cs), 0n, turn, True{}, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(1n), glass()), sought(4n, Game.East{}, wseek(cs, 0n, turn, True{}, ok)), seek_B(cs, 0n, turn, True{}, ok, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, ea)) :
    {G.or_early(_, ways_of(1n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(1n), glass()) == sought(4n, Game.East{}, wscan(cs, turn, ok)) : Maybe<&2, G.Found>}
  early_B(wseek(cs, 0n, turn, True{}, ok), cs, turn, ok, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, ea)

def emit_B(x: Maybe<&2, Nat>, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +w: G.Work, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool,
  +h: {G.hand(3n, parts(e), t, Some{4n}, G.part_at(parts(e), Some{4n}), Some{strip(1n, o2)}, Game.East{}, B.plain(1n), 1n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == w : G.Work}) ->
    {G.emit(sought(4n, Game.East{}, x), parts(e), t, B.plain(1n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == sentz(x, w) : Maybe<&2, G.Sent>}:
  match x:
    case None{}:
      {==}
    case Some{k}:
      %Equal.sym(G.Work, G.hand(3n, parts(e), t, Some{4n}, G.part_at(parts(e), Some{4n}), Some{strip(1n, o2)}, Game.East{}, B.plain(1n), 1n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), w, h) :
        {Some{G.Sent{1n+k, 1n, _}} == Some{G.Sent{1n+k, 1n, w}} : Maybe<&2, G.Sent>}
      {==}

def unload_B.at(open: Bool, b: Two.Pos, +lo: U32, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +cs: +List<Nat>, +turn: Nat, +er: {open_at(True{}, lo) == open : Bool}, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.unload(parts(e), t, 1n, ways_of(1n, cs), turn, glass(), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{b, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, Two.can(open, b)), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{b, lo, n}, M.middle()), n10, n11}, done, wakes(Bl{b, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}:
  match open b:
    case True{} Two.P0{}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan(ways_of(1n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P0{}, lo, n}, n10, n11}), B.plain(1n), glass()), sought(4n, Game.East{}, wscan(cs, turn, True{})), scan_B(cs, turn, True{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P0{}, lo, n}, n10, n11, e, (%Equal.sym(Bool, open_at(True{}, lo), True{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P0{}), 1n, M.middle(), lo)) == True{} : Bool} {==}))) :
        {G.emit(_, parts(e), t, B.plain(1n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P0{}, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, True{}), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P0{}, lo, n}, M.middle()), n10, n11}, done, wakes(Bl{Two.P0{}, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      emit_B(wscan(cs, turn, True{}), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P0{}, lo, n}, n10, n11, e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P0{}, lo, n}, M.middle()), n10, n11}, done, wakes(Bl{Two.P0{}, lo, n}, 4n, todo), sold, lost), done, todo, sold, lost,
        (%Equal.sym(Bool, open_at(True{}, lo), True{}, er) : {G.stored(G.belt_in(_ && True{}, load(1n, Two.P0{}), 1n, M.middle(), lo), Nat.is_eq(n, 60n), Some{4n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P0{}, lo, n}, n10, n11}, done, todo, sold, lost)) == work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P0{}, lo, n}, M.middle()), n10, n11}, done, wakes(Bl{Two.P0{}, lo, n}, 4n, todo), sold, lost) : G.Work} {==}))
    case True{} Two.P1{+p}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan(ways_of(1n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P1{p}, lo, n}, n10, n11}), B.plain(1n), glass()), sought(4n, Game.East{}, wscan(cs, turn, True{})), scan_B(cs, turn, True{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P1{p}, lo, n}, n10, n11, e, (%Equal.sym(Bool, open_at(True{}, lo), True{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P1{p}), 1n, M.middle(), lo)) == True{} : Bool} {==}))) :
        {G.emit(_, parts(e), t, B.plain(1n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P1{p}, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, True{}), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P1{p}, lo, n}, M.middle()), n10, n11}, done, wakes(Bl{Two.P1{p}, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      emit_B(wscan(cs, turn, True{}), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P1{p}, lo, n}, n10, n11, e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P1{p}, lo, n}, M.middle()), n10, n11}, done, wakes(Bl{Two.P1{p}, lo, n}, 4n, todo), sold, lost), done, todo, sold, lost,
        (%Equal.sym(Bool, open_at(True{}, lo), True{}, er) : {G.stored(G.belt_in(_ && True{}, load(1n, Two.P1{p}), 1n, M.middle(), lo), Nat.is_eq(n, 60n), Some{4n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P1{p}, lo, n}, n10, n11}, done, todo, sold, lost)) == work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P1{p}, lo, n}, M.middle()), n10, n11}, done, wakes(Bl{Two.P1{p}, lo, n}, 4n, todo), sold, lost) : G.Work} {==}))
    case True{} Two.P2{+p, +q}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan(ways_of(1n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P2{p, q}, lo, n}, n10, n11}), B.plain(1n), glass()), sought(4n, Game.East{}, wscan(cs, turn, True{})), scan_B(cs, turn, True{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P2{p, q}, lo, n}, n10, n11, e, (%Equal.sym(Bool, open_at(True{}, lo), True{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P2{p, q}), 1n, M.middle(), lo)) == True{} : Bool} {==}))) :
        {G.emit(_, parts(e), t, B.plain(1n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P2{p, q}, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, True{}), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P2{p, q}, lo, n}, M.middle()), n10, n11}, done, wakes(Bl{Two.P2{p, q}, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      emit_B(wscan(cs, turn, True{}), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P2{p, q}, lo, n}, n10, n11, e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P2{p, q}, lo, n}, M.middle()), n10, n11}, done, wakes(Bl{Two.P2{p, q}, lo, n}, 4n, todo), sold, lost), done, todo, sold, lost,
        (%Equal.sym(Bool, open_at(True{}, lo), True{}, er) : {G.stored(G.belt_in(_ && True{}, load(1n, Two.P2{p, q}), 1n, M.middle(), lo), Nat.is_eq(n, 60n), Some{4n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P2{p, q}, lo, n}, n10, n11}, done, todo, sold, lost)) == work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P2{p, q}, lo, n}, M.middle()), n10, n11}, done, wakes(Bl{Two.P2{p, q}, lo, n}, 4n, todo), sold, lost) : G.Work} {==}))
    case True{} Two.P3{+p, +q, +r}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan(ways_of(1n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P3{p, q, r}, lo, n}, n10, n11}), B.plain(1n), glass()), sought(4n, Game.East{}, wscan(cs, turn, False{})), scan_B(cs, turn, False{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P3{p, q, r}, lo, n}, n10, n11, e, (%Equal.sym(Bool, open_at(True{}, lo), True{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P3{p, q, r}), 1n, M.middle(), lo)) == False{} : Bool} {==}))) :
        {G.emit(_, parts(e), t, B.plain(1n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P3{p, q, r}, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, False{}), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P3{p, q, r}, lo, n}, M.middle()), n10, n11}, done, wakes(Bl{Two.P3{p, q, r}, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      %Equal.sym(Maybe<&2, Nat>, wscan(cs, turn, False{}), None{}, wscan_no(cs, turn)) :
        {G.emit(sought(4n, Game.East{}, _), parts(e), t, B.plain(1n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P3{p, q, r}, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(_, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P3{p, q, r}, lo, n}, M.middle()), n10, n11}, done, wakes(Bl{Two.P3{p, q, r}, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      {==}
    case False{} Two.P0{}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan(ways_of(1n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P0{}, lo, n}, n10, n11}), B.plain(1n), glass()), sought(4n, Game.East{}, wscan(cs, turn, False{})), scan_B(cs, turn, False{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P0{}, lo, n}, n10, n11, e, (%Equal.sym(Bool, open_at(True{}, lo), False{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P0{}), 1n, M.middle(), lo)) == False{} : Bool} {==}))) :
        {G.emit(_, parts(e), t, B.plain(1n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P0{}, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, False{}), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P0{}, lo, n}, M.middle()), n10, n11}, done, wakes(Bl{Two.P0{}, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      %Equal.sym(Maybe<&2, Nat>, wscan(cs, turn, False{}), None{}, wscan_no(cs, turn)) :
        {G.emit(sought(4n, Game.East{}, _), parts(e), t, B.plain(1n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P0{}, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(_, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P0{}, lo, n}, M.middle()), n10, n11}, done, wakes(Bl{Two.P0{}, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      {==}
    case False{} Two.P1{+p}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan(ways_of(1n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P1{p}, lo, n}, n10, n11}), B.plain(1n), glass()), sought(4n, Game.East{}, wscan(cs, turn, False{})), scan_B(cs, turn, False{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P1{p}, lo, n}, n10, n11, e, (%Equal.sym(Bool, open_at(True{}, lo), False{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P1{p}), 1n, M.middle(), lo)) == False{} : Bool} {==}))) :
        {G.emit(_, parts(e), t, B.plain(1n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P1{p}, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, False{}), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P1{p}, lo, n}, M.middle()), n10, n11}, done, wakes(Bl{Two.P1{p}, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      %Equal.sym(Maybe<&2, Nat>, wscan(cs, turn, False{}), None{}, wscan_no(cs, turn)) :
        {G.emit(sought(4n, Game.East{}, _), parts(e), t, B.plain(1n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P1{p}, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(_, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P1{p}, lo, n}, M.middle()), n10, n11}, done, wakes(Bl{Two.P1{p}, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      {==}
    case False{} Two.P2{+p, +q}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan(ways_of(1n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P2{p, q}, lo, n}, n10, n11}), B.plain(1n), glass()), sought(4n, Game.East{}, wscan(cs, turn, False{})), scan_B(cs, turn, False{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P2{p, q}, lo, n}, n10, n11, e, (%Equal.sym(Bool, open_at(True{}, lo), False{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P2{p, q}), 1n, M.middle(), lo)) == False{} : Bool} {==}))) :
        {G.emit(_, parts(e), t, B.plain(1n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P2{p, q}, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, False{}), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P2{p, q}, lo, n}, M.middle()), n10, n11}, done, wakes(Bl{Two.P2{p, q}, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      %Equal.sym(Maybe<&2, Nat>, wscan(cs, turn, False{}), None{}, wscan_no(cs, turn)) :
        {G.emit(sought(4n, Game.East{}, _), parts(e), t, B.plain(1n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P2{p, q}, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(_, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P2{p, q}, lo, n}, M.middle()), n10, n11}, done, wakes(Bl{Two.P2{p, q}, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      {==}
    case False{} Two.P3{+p, +q, +r}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan(ways_of(1n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P3{p, q, r}, lo, n}, n10, n11}), B.plain(1n), glass()), sought(4n, Game.East{}, wscan(cs, turn, False{})), scan_B(cs, turn, False{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P3{p, q, r}, lo, n}, n10, n11, e, (%Equal.sym(Bool, open_at(True{}, lo), False{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P3{p, q, r}), 1n, M.middle(), lo)) == False{} : Bool} {==}))) :
        {G.emit(_, parts(e), t, B.plain(1n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P3{p, q, r}, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, False{}), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P3{p, q, r}, lo, n}, M.middle()), n10, n11}, done, wakes(Bl{Two.P3{p, q, r}, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      %Equal.sym(Maybe<&2, Nat>, wscan(cs, turn, False{}), None{}, wscan_no(cs, turn)) :
        {G.emit(sought(4n, Game.East{}, _), parts(e), t, B.plain(1n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P3{p, q, r}, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(_, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P3{p, q, r}, lo, n}, M.middle()), n10, n11}, done, wakes(Bl{Two.P3{p, q, r}, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      {==}

def unload_B(o2: Bl, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +cs: +List<Nat>, +turn: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.unload(parts(e), t, 1n, ways_of(1n, cs), turn, glass(), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == sentz(offer(cs, turn, True{}, o2), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(o2, M.middle()), n10, n11}, done, wakes(o2, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}:
  match o2:
    case Bl{+b, +lo, +n}:
      unload_B.at(open_at(True{}, lo), b, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, n10, n11, cs, turn, {==}, e, t, done, todo, sold, lost)

# ---- Kiln B's update ----

# Before it is put back: the work still holds its old cell.
def moved_B(v: Kv, +x1: Nat, +x2: Nat, +x3: Kl, +a1: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k3: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> G.Moved:
  match v:
    case Kv{a, s, k, o, todo}:
      G.Moved{craft(a, s, k), work(Z{Pot{a1, x1, a3, fl}, Pot{s1, x2, s3, fs}, bl, bs, k1, x3, k3, o1, o, n10, n11}, done, todo, sold, lost)}

def put_B(v: Kv, +a1: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k3: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match v:
    case Kv{a, s, k, o, todo}:
      St{Z{Pot{a1, a, a3, fl}, Pot{s1, s, s3, fs}, bl, bs, k1, k, k3, o1, o, n10, n11}, 1n <> done, todo, sold, lost}

def settled_B(v: Kv, +x1: Nat, +x2: Nat, +x3: Kl, +a1: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k3: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.settle(1n, moved_B(v, x1, x2, x3, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, done, sold, lost)) == wk(put_B(v, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, done, sold, lost)) : G.Work}:
  match v:
    case Kv{a, s, k, o, todo}:
      {==}

def crafted_B(x: Maybe<&2, Nat>, +a: Nat, +s: Nat, +m: Nat, +p: U32, +tn: Nat, +x1: Nat, +x2: Nat, +x3: Kl, +a1: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k3: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +o: Bl, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.crafted(sentz(x, work(Z{Pot{a1, x1, a3, fl}, Pot{s1, x2, s3, fs}, bl, bs, k1, x3, k3, o1, put_on(o, M.middle()), n10, n11}, done, wakes(o, 4n, todo), sold, lost)), Rs.blast_mixer(), [a, m, s], p, tn, work(Z{Pot{a1, x1, a3, fl}, Pot{s1, x2, s3, fs}, bl, bs, k1, x3, k3, o1, o, n10, n11}, done, todo, sold, lost)) == moved_B(mcraft(x, a, s, m, p, tn, o, todo, M.middle(), 4n), x1, x2, x3, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, done, sold, lost) : G.Moved}:
  match x:
    case Some{k}:
      {==}
    case None{}:
      {==}

def dumped_B(x: Maybe<&2, Nat>, +a: Nat, +s: Nat, +m: Nat, +p: U32, +tn: Nat, +x1: Nat, +x2: Nat, +x3: Kl, +a1: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k3: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +o: Bl, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.dumped(sentz(x, work(Z{Pot{a1, x1, a3, fl}, Pot{s1, x2, s3, fs}, bl, bs, k1, x3, k3, o1, put_on(o, M.middle()), n10, n11}, done, wakes(o, 4n, todo), sold, lost)), Rs.blast_mixer(), [a, 1n+m, s], p, tn, work(Z{Pot{a1, x1, a3, fl}, Pot{s1, x2, s3, fs}, bl, bs, k1, x3, k3, o1, o, n10, n11}, done, todo, sold, lost)) == moved_B(mcraft(x, a, s, m, p, tn, o, todo, M.middle(), 4n), x1, x2, x3, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, done, sold, lost) : G.Moved}:
  match x:
    case Some{+k}:
      %Equal.sym(Nat, Nat.sub(m, 0n), m, Q.sub_zero(m)) :
        {G.Moved{G.Craft{Rs.blast_mixer(), [a, _, s], p, 1n+k}, work(Z{Pot{a1, x1, a3, fl}, Pot{s1, x2, s3, fs}, bl, bs, k1, x3, k3, o1, put_on(o, M.middle()), n10, n11}, done, wakes(o, 4n, todo), sold, lost)} == moved_B(mcraft(Some{k}, a, s, m, p, tn, o, todo, M.middle(), 4n), x1, x2, x3, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, done, sold, lost) : G.Moved}
      {==}
    case None{}:
      {==}

def heat_B(unfinished: Bool, +c: Nat, +s: Nat, +m: Nat, +p: U32, +tn: Nat, +x1: Nat, +x2: Nat, +x3: Kl, +a1: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k3: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +o: Bl, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.heat(unfinished, Rs.blast_mixer(), [1n+c, m, 1n+s], p, mark(e), tn, parts(e), t, 1n, ways_of(1n, nest_b(e)), work(Z{Pot{a1, x1, a3, fl}, Pot{s1, x2, s3, fs}, bl, bs, k1, x3, k3, o1, o, n10, n11}, done, todo, sold, lost)) == moved_B(mheat(unfinished, c, s, m, p, mark(e), tn, nest_b(e), True{}, o, todo, M.middle(), 4n), x1, x2, x3, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, done, sold, lost) : G.Moved}:
  match unfinished:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(+List<Nat>, G.paid([1n+c, m, 1n+s], [1n, 0n, 1n]), [c, m, s], Q.paid_eq(c, m, s)) :
        {G.crafted(G.unload(parts(e), t, 1n, ways_of(1n, nest_b(e)), tn, glass(), work(Z{Pot{a1, x1, a3, fl}, Pot{s1, x2, s3, fs}, bl, bs, k1, x3, k3, o1, o, n10, n11}, done, todo, sold, lost)), Rs.blast_mixer(), _, M.lower((p - mark(e) : U32), 1073741824), tn, work(Z{Pot{a1, x1, a3, fl}, Pot{s1, x2, s3, fs}, bl, bs, k1, x3, k3, o1, o, n10, n11}, done, todo, sold, lost)) == moved_B(mheat(False{}, c, s, m, p, mark(e), tn, nest_b(e), True{}, o, todo, M.middle(), 4n), x1, x2, x3, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, done, sold, lost) : G.Moved}
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(parts(e), t, 1n, ways_of(1n, nest_b(e)), tn, glass(), work(Z{Pot{a1, x1, a3, fl}, Pot{s1, x2, s3, fs}, bl, bs, k1, x3, k3, o1, o, n10, n11}, done, todo, sold, lost)), sentz(offer(nest_b(e), tn, True{}, o), work(Z{Pot{a1, x1, a3, fl}, Pot{s1, x2, s3, fs}, bl, bs, k1, x3, k3, o1, put_on(o, M.middle()), n10, n11}, done, wakes(o, 4n, todo), sold, lost)), unload_B(o, a1, x1, a3, fl, s1, x2, s3, fs, bl, bs, k1, x3, k3, o1, n10, n11, nest_b(e), tn, e, t, done, todo, sold, lost)) :
        {G.crafted(_, Rs.blast_mixer(), [c, m, s], M.lower((p - mark(e) : U32), 1073741824), tn, work(Z{Pot{a1, x1, a3, fl}, Pot{s1, x2, s3, fs}, bl, bs, k1, x3, k3, o1, o, n10, n11}, done, todo, sold, lost)) == moved_B(mheat(False{}, c, s, m, p, mark(e), tn, nest_b(e), True{}, o, todo, M.middle(), 4n), x1, x2, x3, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, done, sold, lost) : G.Moved}
      crafted_B(offer(nest_b(e), tn, True{}, o), c, s, m, M.lower((p - mark(e) : U32), 1073741824), tn, x1, x2, x3, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, o, done, todo, sold, lost)

def cook_B(ready: Bool, a: Nat, s: Nat, +m: Nat, +p: U32, +tn: Nat, +a1: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k3: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +o: Bl, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.cook(ready && G.affords([a, m, s], [1n, 0n, 1n]), Rs.blast_mixer(), [a, m, s], p, tn, gain(e), mark(e), parts(e), t, 1n, ways_of(1n, nest_b(e)), work(Z{Pot{a1, a, a3, fl}, Pot{s1, s, s3, fs}, bl, bs, k1, Kl{m, p, tn}, k3, o1, o, n10, n11}, done, todo, sold, lost)) == moved_B(mcook(ready, a, s, Kl{m, p, tn}, gain(e), mark(e), nest_b(e), True{}, o, todo, M.middle(), 4n), a, s, Kl{m, p, tn}, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, done, sold, lost) : G.Moved}:
  match ready a s:
    case False{} _ _:
      {==}
    case True{} 0n _:
      {==}
    case True{} 1n+(+c) 0n:
      %Equal.sym(Bool, G.affords([1n+c, m, 0n], [1n, 0n, 1n]), False{}, Q.affords_no(c, m)) :
        {G.cook(_, Rs.blast_mixer(), [1n+c, m, 0n], p, tn, gain(e), mark(e), parts(e), t, 1n, ways_of(1n, nest_b(e)), work(Z{Pot{a1, 1n+c, a3, fl}, Pot{s1, 0n, s3, fs}, bl, bs, k1, Kl{m, p, tn}, k3, o1, o, n10, n11}, done, todo, sold, lost)) == moved_B(mcook(True{}, 1n+c, 0n, Kl{m, p, tn}, gain(e), mark(e), nest_b(e), True{}, o, todo, M.middle(), 4n), 1n+c, 0n, Kl{m, p, tn}, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, done, sold, lost) : G.Moved}
      {==}
    case True{} 1n+(+c) 1n+(+d):
      %Equal.sym(Bool, G.affords([1n+c, m, 1n+d], [1n, 0n, 1n]), True{}, Q.affords_yes(c, m, d)) :
        {G.cook(_, Rs.blast_mixer(), [1n+c, m, 1n+d], p, tn, gain(e), mark(e), parts(e), t, 1n, ways_of(1n, nest_b(e)), work(Z{Pot{a1, 1n+c, a3, fl}, Pot{s1, 1n+d, s3, fs}, bl, bs, k1, Kl{m, p, tn}, k3, o1, o, n10, n11}, done, todo, sold, lost)) == moved_B(mcook(True{}, 1n+c, 1n+d, Kl{m, p, tn}, gain(e), mark(e), nest_b(e), True{}, o, todo, M.middle(), 4n), 1n+c, 1n+d, Kl{m, p, tn}, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, done, sold, lost) : G.Moved}
      heat_B(U32.is_lt(M.rounded((p + gain(e) : U32)), mark(e)), c, d, m, M.rounded((p + gain(e) : U32)), tn, 1n+c, 1n+d, Kl{m, p, tn}, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, o, e, t, done, todo, sold, lost)

def dump_B(fire: Bool, v: Kv, +x1: Nat, +x2: Nat, +x3: Kl, +a1: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k3: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.dump(fire, parts(e), t, 1n, ways_of(1n, nest_b(e)), moved_B(v, x1, x2, x3, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, done, sold, lost)) == moved_B(mdump(fire, v, nest_b(e), True{}, M.middle(), 4n), x1, x2, x3, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, done, sold, lost) : G.Moved}:
  match fire v:
    case False{} Kv{a, s, k, o, todo}:
      {==}
    case True{} Kv{a, s, Kl{0n, p, tn}, o, todo}:
      {==}
    case True{} Kv{+a, +s, Kl{1n+(+m), +p, +tn}, +o, +todo}:
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(parts(e), t, 1n, ways_of(1n, nest_b(e)), tn, glass(), work(Z{Pot{a1, x1, a3, fl}, Pot{s1, x2, s3, fs}, bl, bs, k1, x3, k3, o1, o, n10, n11}, done, todo, sold, lost)), sentz(offer(nest_b(e), tn, True{}, o), work(Z{Pot{a1, x1, a3, fl}, Pot{s1, x2, s3, fs}, bl, bs, k1, x3, k3, o1, put_on(o, M.middle()), n10, n11}, done, wakes(o, 4n, todo), sold, lost)), unload_B(o, a1, x1, a3, fl, s1, x2, s3, fs, bl, bs, k1, x3, k3, o1, n10, n11, nest_b(e), tn, e, t, done, todo, sold, lost)) :
        {G.dumped(_, Rs.blast_mixer(), [a, 1n+m, s], p, tn, work(Z{Pot{a1, x1, a3, fl}, Pot{s1, x2, s3, fs}, bl, bs, k1, x3, k3, o1, o, n10, n11}, done, todo, sold, lost)) == moved_B(mcraft(offer(nest_b(e), tn, True{}, o), a, s, m, p, tn, o, todo, M.middle(), 4n), x1, x2, x3, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, done, sold, lost) : G.Moved}
      dumped_B(offer(nest_b(e), tn, True{}, o), a, s, m, p, tn, x1, x2, x3, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, o, done, todo, sold, lost)

def turn_B(a2: Nat, s2: Nat, +k2: Kl, +o2: Bl, +a1: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k3: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  put_B(mkiln(t, a2, s2, k2, gain(e), mark(e), nest_b(e), True{}, o2, todo, M.middle(), 4n), a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, done, sold, lost)

def visit1(k2: Kl, +a2: Nat, +s2: Nat, +o2: Bl, +a1: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k3: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{craft(a2, s2, k2)}, Some{oven_at(e, ways_of(1n, nest_b(e)))}, parts(e), t, 1n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == wk(turn_B(a2, s2, k2, o2, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, e, t, done, todo, sold, lost)) : G.Work}:
  match k2:
    case Kl{+m, +p, +tn}:
      %Equal.sym(G.Moved, G.cook(ready(t, m) && G.affords([a2, m, s2], [1n, 0n, 1n]), Rs.blast_mixer(), [a2, m, s2], p, tn, gain(e), mark(e), parts(e), t, 1n, ways_of(1n, nest_b(e)), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, Kl{m, p, tn}, k3, o1, o2, n10, n11}, done, todo, sold, lost)), moved_B(mcook(ready(t, m), a2, s2, Kl{m, p, tn}, gain(e), mark(e), nest_b(e), True{}, o2, todo, M.middle(), 4n), a2, s2, Kl{m, p, tn}, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, done, sold, lost), cook_B(ready(t, m), a2, s2, m, p, tn, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, o2, e, t, done, todo, sold, lost)) :
        {G.settle(1n, G.dump(B.fire_of(t), parts(e), t, 1n, ways_of(1n, nest_b(e)), _)) == wk(turn_B(a2, s2, Kl{m, p, tn}, o2, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, e, t, done, todo, sold, lost)) : G.Work}
      %Equal.sym(G.Moved, G.dump(B.fire_of(t), parts(e), t, 1n, ways_of(1n, nest_b(e)), moved_B(mcook(ready(t, m), a2, s2, Kl{m, p, tn}, gain(e), mark(e), nest_b(e), True{}, o2, todo, M.middle(), 4n), a2, s2, Kl{m, p, tn}, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, done, sold, lost)), moved_B(mkiln(t, a2, s2, Kl{m, p, tn}, gain(e), mark(e), nest_b(e), True{}, o2, todo, M.middle(), 4n), a2, s2, Kl{m, p, tn}, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, done, sold, lost), dump_B(B.fire_of(t), mcook(ready(t, m), a2, s2, Kl{m, p, tn}, gain(e), mark(e), nest_b(e), True{}, o2, todo, M.middle(), 4n), a2, s2, Kl{m, p, tn}, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, e, t, done, sold, lost)) :
        {G.settle(1n, _) == wk(turn_B(a2, s2, Kl{m, p, tn}, o2, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, e, t, done, todo, sold, lost)) : G.Work}
      settled_B(mkiln(t, a2, s2, Kl{m, p, tn}, gain(e), mark(e), nest_b(e), True{}, o2, todo, M.middle(), 4n), a2, s2, Kl{m, p, tn}, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, done, sold, lost)

# ---- Kiln C: where its blast compound goes ----

def other_C(now: Bool, c: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear) -> {G.due(now, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(2n), glass(), way_at(2n, 1n+c)) == None{} : Maybe<&2, Nat>}:
  match now c:
    case False{} _:
      {==}
    case True{} 0n:
      {==}
    case True{} 1n+v:
      {==}

def own_C(now: Bool, +ok: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +ea: {G.accepts(3n, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), Some{4n}, G.part_at(parts(e), Some{4n}), Some{strip(1n, o2)}, Game.North{}, B.plain(2n), 1n) == ok : Bool}) -> {G.due(now, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(2n), glass(), way_at(2n, 0n)) == Two.pick1(~Nat, now && ok, 1n, None{}) : Maybe<&2, Nat>}:
  match now:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Bool, G.accepts(3n, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), Some{4n}, G.part_at(parts(e), Some{4n}), Some{strip(1n, o2)}, Game.North{}, B.plain(2n), 1n), ok, ea) : {G.first_taken(_, 1n, u => None{}) == Two.pick1(~Nat, ok, 1n, None{}) : Maybe<&2, Nat>}
      first_w(ok)

def seek_C(cs: +List<Nat>, +k: Nat, +turn: Nat, +late: Bool, +ok: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +ea: {G.accepts(3n, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), Some{4n}, G.part_at(parts(e), Some{4n}), Some{strip(1n, o2)}, Game.North{}, B.plain(2n), 1n) == ok : Bool}) ->
    {G.seek(ways_of(2n, cs), k, turn, late, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(2n), glass()) == sought(4n, Game.North{}, wseek(cs, k, turn, late, ok)) : Maybe<&2, G.Found>}:
  match cs:
    case Nil{}:
      {==}
    case Con{0n, +r}:
      %Equal.sym(Maybe<&2, Nat>, G.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(2n), glass(), way_at(2n, 0n)), Two.pick1(~Nat, Bool.not(Bool.xor(Nat.is_le(turn, k), late)) && ok, 1n, None{}), own_C(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), ok, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, ea)) :
        {G.found(_, way_at(2n, 0n), k, u => G.seek(ways_of(2n, r), 1n+k, turn, late, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(2n), glass())) == sought(4n, Game.North{}, pick1(Bool.not(Bool.xor(Nat.is_le(turn, k), late)) && ok, k, wseek(r, 1n+k, turn, late, ok))) : Maybe<&2, G.Found>}
      found_w(Bool.not(Bool.xor(Nat.is_le(turn, k), late)) && ok, 4n, Game.North{}, k, u => G.seek(ways_of(2n, r), 1n+k, turn, late, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(2n), glass()), wseek(r, 1n+k, turn, late, ok), seek_C(r, 1n+k, turn, late, ok, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, ea))
    case Con{1n+(+c), +r}:
      %Equal.sym(Maybe<&2, Nat>, G.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(2n), glass(), way_at(2n, 1n+c)), None{}, other_C(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), c, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e)) :
        {G.found(_, way_at(2n, 1n+c), k, u => G.seek(ways_of(2n, r), 1n+k, turn, late, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(2n), glass())) == sought(4n, Game.North{}, wseek(r, 1n+k, turn, late, ok)) : Maybe<&2, G.Found>}
      seek_C(r, 1n+k, turn, late, ok, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, ea)

def early_C(x: Maybe<&2, Nat>, +cs: +List<Nat>, +turn: Nat, +ok: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +ea: {G.accepts(3n, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), Some{4n}, G.part_at(parts(e), Some{4n}), Some{strip(1n, o2)}, Game.North{}, B.plain(2n), 1n) == ok : Bool}) ->
    {G.or_early(sought(4n, Game.North{}, x), ways_of(2n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(2n), glass()) == sought(4n, Game.North{}, either(x, wseek(cs, 0n, turn, False{}, ok))) : Maybe<&2, G.Found>}:
  match x:
    case Some{k}:
      {==}
    case None{}:
      seek_C(cs, 0n, turn, False{}, ok, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, ea)

def scan_C(+cs: +List<Nat>, +turn: Nat, +ok: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +ea: {G.accepts(3n, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), Some{4n}, G.part_at(parts(e), Some{4n}), Some{strip(1n, o2)}, Game.North{}, B.plain(2n), 1n) == ok : Bool}) ->
    {G.scan(ways_of(2n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(2n), glass()) == sought(4n, Game.North{}, wscan(cs, turn, ok)) : Maybe<&2, G.Found>}:
  %Equal.sym(Maybe<&2, G.Found>, G.seek(ways_of(2n, cs), 0n, turn, True{}, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(2n), glass()), sought(4n, Game.North{}, wseek(cs, 0n, turn, True{}, ok)), seek_C(cs, 0n, turn, True{}, ok, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, ea)) :
    {G.or_early(_, ways_of(2n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}), B.plain(2n), glass()) == sought(4n, Game.North{}, wscan(cs, turn, ok)) : Maybe<&2, G.Found>}
  early_C(wseek(cs, 0n, turn, True{}, ok), cs, turn, ok, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, ea)

def emit_C(x: Maybe<&2, Nat>, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +w: G.Work, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool,
  +h: {G.hand(3n, parts(e), t, Some{4n}, G.part_at(parts(e), Some{4n}), Some{strip(1n, o2)}, Game.North{}, B.plain(2n), 1n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == w : G.Work}) ->
    {G.emit(sought(4n, Game.North{}, x), parts(e), t, B.plain(2n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == sentz(x, w) : Maybe<&2, G.Sent>}:
  match x:
    case None{}:
      {==}
    case Some{k}:
      %Equal.sym(G.Work, G.hand(3n, parts(e), t, Some{4n}, G.part_at(parts(e), Some{4n}), Some{strip(1n, o2)}, Game.North{}, B.plain(2n), 1n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), w, h) :
        {Some{G.Sent{1n+k, 1n, _}} == Some{G.Sent{1n+k, 1n, w}} : Maybe<&2, G.Sent>}
      {==}

def unload_C.at(open: Bool, b: Two.Pos, +lo: U32, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +cs: +List<Nat>, +turn: Nat, +er: {open_at(False{}, lo) == open : Bool}, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.unload(parts(e), t, 2n, ways_of(2n, cs), turn, glass(), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{b, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, Two.can(open, b)), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{b, lo, n}, 0), n10, n11}, done, wakes(Bl{b, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}:
  match open b:
    case True{} Two.P0{}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan(ways_of(2n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P0{}, lo, n}, n10, n11}), B.plain(2n), glass()), sought(4n, Game.North{}, wscan(cs, turn, True{})), scan_C(cs, turn, True{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P0{}, lo, n}, n10, n11, e, (%Equal.sym(Bool, open_at(False{}, lo), True{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P0{}), 1n, 0, lo)) == True{} : Bool} {==}))) :
        {G.emit(_, parts(e), t, B.plain(2n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P0{}, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, True{}), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P0{}, lo, n}, 0), n10, n11}, done, wakes(Bl{Two.P0{}, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      emit_C(wscan(cs, turn, True{}), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P0{}, lo, n}, n10, n11, e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P0{}, lo, n}, 0), n10, n11}, done, wakes(Bl{Two.P0{}, lo, n}, 4n, todo), sold, lost), done, todo, sold, lost,
        (%Equal.sym(Bool, open_at(False{}, lo), True{}, er) : {G.stored(G.belt_in(_ && True{}, load(1n, Two.P0{}), 1n, 0, lo), Nat.is_eq(n, 60n), Some{4n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P0{}, lo, n}, n10, n11}, done, todo, sold, lost)) == work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P0{}, lo, n}, 0), n10, n11}, done, wakes(Bl{Two.P0{}, lo, n}, 4n, todo), sold, lost) : G.Work} {==}))
    case True{} Two.P1{+p}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan(ways_of(2n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P1{p}, lo, n}, n10, n11}), B.plain(2n), glass()), sought(4n, Game.North{}, wscan(cs, turn, True{})), scan_C(cs, turn, True{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P1{p}, lo, n}, n10, n11, e, (%Equal.sym(Bool, open_at(False{}, lo), True{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P1{p}), 1n, 0, lo)) == True{} : Bool} {==}))) :
        {G.emit(_, parts(e), t, B.plain(2n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P1{p}, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, True{}), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P1{p}, lo, n}, 0), n10, n11}, done, wakes(Bl{Two.P1{p}, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      emit_C(wscan(cs, turn, True{}), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P1{p}, lo, n}, n10, n11, e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P1{p}, lo, n}, 0), n10, n11}, done, wakes(Bl{Two.P1{p}, lo, n}, 4n, todo), sold, lost), done, todo, sold, lost,
        (%Equal.sym(Bool, open_at(False{}, lo), True{}, er) : {G.stored(G.belt_in(_ && True{}, load(1n, Two.P1{p}), 1n, 0, lo), Nat.is_eq(n, 60n), Some{4n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P1{p}, lo, n}, n10, n11}, done, todo, sold, lost)) == work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P1{p}, lo, n}, 0), n10, n11}, done, wakes(Bl{Two.P1{p}, lo, n}, 4n, todo), sold, lost) : G.Work} {==}))
    case True{} Two.P2{+p, +q}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan(ways_of(2n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P2{p, q}, lo, n}, n10, n11}), B.plain(2n), glass()), sought(4n, Game.North{}, wscan(cs, turn, True{})), scan_C(cs, turn, True{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P2{p, q}, lo, n}, n10, n11, e, (%Equal.sym(Bool, open_at(False{}, lo), True{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P2{p, q}), 1n, 0, lo)) == True{} : Bool} {==}))) :
        {G.emit(_, parts(e), t, B.plain(2n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P2{p, q}, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, True{}), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P2{p, q}, lo, n}, 0), n10, n11}, done, wakes(Bl{Two.P2{p, q}, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      emit_C(wscan(cs, turn, True{}), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P2{p, q}, lo, n}, n10, n11, e, t, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P2{p, q}, lo, n}, 0), n10, n11}, done, wakes(Bl{Two.P2{p, q}, lo, n}, 4n, todo), sold, lost), done, todo, sold, lost,
        (%Equal.sym(Bool, open_at(False{}, lo), True{}, er) : {G.stored(G.belt_in(_ && True{}, load(1n, Two.P2{p, q}), 1n, 0, lo), Nat.is_eq(n, 60n), Some{4n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P2{p, q}, lo, n}, n10, n11}, done, todo, sold, lost)) == work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P2{p, q}, lo, n}, 0), n10, n11}, done, wakes(Bl{Two.P2{p, q}, lo, n}, 4n, todo), sold, lost) : G.Work} {==}))
    case True{} Two.P3{+p, +q, +r}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan(ways_of(2n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P3{p, q, r}, lo, n}, n10, n11}), B.plain(2n), glass()), sought(4n, Game.North{}, wscan(cs, turn, False{})), scan_C(cs, turn, False{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P3{p, q, r}, lo, n}, n10, n11, e, (%Equal.sym(Bool, open_at(False{}, lo), True{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P3{p, q, r}), 1n, 0, lo)) == False{} : Bool} {==}))) :
        {G.emit(_, parts(e), t, B.plain(2n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P3{p, q, r}, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, False{}), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P3{p, q, r}, lo, n}, 0), n10, n11}, done, wakes(Bl{Two.P3{p, q, r}, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      %Equal.sym(Maybe<&2, Nat>, wscan(cs, turn, False{}), None{}, wscan_no(cs, turn)) :
        {G.emit(sought(4n, Game.North{}, _), parts(e), t, B.plain(2n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P3{p, q, r}, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(_, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P3{p, q, r}, lo, n}, 0), n10, n11}, done, wakes(Bl{Two.P3{p, q, r}, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      {==}
    case False{} Two.P0{}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan(ways_of(2n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P0{}, lo, n}, n10, n11}), B.plain(2n), glass()), sought(4n, Game.North{}, wscan(cs, turn, False{})), scan_C(cs, turn, False{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P0{}, lo, n}, n10, n11, e, (%Equal.sym(Bool, open_at(False{}, lo), False{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P0{}), 1n, 0, lo)) == False{} : Bool} {==}))) :
        {G.emit(_, parts(e), t, B.plain(2n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P0{}, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, False{}), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P0{}, lo, n}, 0), n10, n11}, done, wakes(Bl{Two.P0{}, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      %Equal.sym(Maybe<&2, Nat>, wscan(cs, turn, False{}), None{}, wscan_no(cs, turn)) :
        {G.emit(sought(4n, Game.North{}, _), parts(e), t, B.plain(2n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P0{}, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(_, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P0{}, lo, n}, 0), n10, n11}, done, wakes(Bl{Two.P0{}, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      {==}
    case False{} Two.P1{+p}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan(ways_of(2n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P1{p}, lo, n}, n10, n11}), B.plain(2n), glass()), sought(4n, Game.North{}, wscan(cs, turn, False{})), scan_C(cs, turn, False{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P1{p}, lo, n}, n10, n11, e, (%Equal.sym(Bool, open_at(False{}, lo), False{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P1{p}), 1n, 0, lo)) == False{} : Bool} {==}))) :
        {G.emit(_, parts(e), t, B.plain(2n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P1{p}, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, False{}), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P1{p}, lo, n}, 0), n10, n11}, done, wakes(Bl{Two.P1{p}, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      %Equal.sym(Maybe<&2, Nat>, wscan(cs, turn, False{}), None{}, wscan_no(cs, turn)) :
        {G.emit(sought(4n, Game.North{}, _), parts(e), t, B.plain(2n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P1{p}, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(_, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P1{p}, lo, n}, 0), n10, n11}, done, wakes(Bl{Two.P1{p}, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      {==}
    case False{} Two.P2{+p, +q}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan(ways_of(2n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P2{p, q}, lo, n}, n10, n11}), B.plain(2n), glass()), sought(4n, Game.North{}, wscan(cs, turn, False{})), scan_C(cs, turn, False{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P2{p, q}, lo, n}, n10, n11, e, (%Equal.sym(Bool, open_at(False{}, lo), False{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P2{p, q}), 1n, 0, lo)) == False{} : Bool} {==}))) :
        {G.emit(_, parts(e), t, B.plain(2n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P2{p, q}, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, False{}), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P2{p, q}, lo, n}, 0), n10, n11}, done, wakes(Bl{Two.P2{p, q}, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      %Equal.sym(Maybe<&2, Nat>, wscan(cs, turn, False{}), None{}, wscan_no(cs, turn)) :
        {G.emit(sought(4n, Game.North{}, _), parts(e), t, B.plain(2n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P2{p, q}, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(_, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P2{p, q}, lo, n}, 0), n10, n11}, done, wakes(Bl{Two.P2{p, q}, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      {==}
    case False{} Two.P3{+p, +q, +r}:
      %Equal.sym(Maybe<&2, G.Found>, G.scan(ways_of(2n, cs), turn, parts(e), cells(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P3{p, q, r}, lo, n}, n10, n11}), B.plain(2n), glass()), sought(4n, Game.North{}, wscan(cs, turn, False{})), scan_C(cs, turn, False{}, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P3{p, q, r}, lo, n}, n10, n11, e, (%Equal.sym(Bool, open_at(False{}, lo), False{}, er) : {G.taken(G.belt_in(_ && True{}, load(1n, Two.P3{p, q, r}), 1n, 0, lo)) == False{} : Bool} {==}))) :
        {G.emit(_, parts(e), t, B.plain(2n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P3{p, q, r}, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(wscan(cs, turn, False{}), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P3{p, q, r}, lo, n}, 0), n10, n11}, done, wakes(Bl{Two.P3{p, q, r}, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      %Equal.sym(Maybe<&2, Nat>, wscan(cs, turn, False{}), None{}, wscan_no(cs, turn)) :
        {G.emit(sought(4n, Game.North{}, _), parts(e), t, B.plain(2n), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P3{p, q, r}, lo, n}, n10, n11}, done, todo, sold, lost)) == sentz(_, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(Bl{Two.P3{p, q, r}, lo, n}, 0), n10, n11}, done, wakes(Bl{Two.P3{p, q, r}, lo, n}, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}
      {==}

def unload_C(o2: Bl, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +cs: +List<Nat>, +turn: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.unload(parts(e), t, 2n, ways_of(2n, cs), turn, glass(), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == sentz(offer(cs, turn, False{}, o2), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, put_on(o2, 0), n10, n11}, done, wakes(o2, 4n, todo), sold, lost)) : Maybe<&2, G.Sent>}:
  match o2:
    case Bl{+b, +lo, +n}:
      unload_C.at(open_at(False{}, lo), b, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, n10, n11, cs, turn, {==}, e, t, done, todo, sold, lost)

# ---- Kiln C's update ----

# Before it is put back: the work still holds its old cell.
def moved_C(v: Kv, +x1: Nat, +x2: Nat, +x3: Kl, +a1: Nat, +a2: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> G.Moved:
  match v:
    case Kv{a, s, k, o, todo}:
      G.Moved{craft(a, s, k), work(Z{Pot{a1, a2, x1, fl}, Pot{s1, s2, x2, fs}, bl, bs, k1, k2, x3, o1, o, n10, n11}, done, todo, sold, lost)}

def put_C(v: Kv, +a1: Nat, +a2: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match v:
    case Kv{a, s, k, o, todo}:
      St{Z{Pot{a1, a2, a, fl}, Pot{s1, s2, s, fs}, bl, bs, k1, k2, k, o1, o, n10, n11}, 2n <> done, todo, sold, lost}

def settled_C(v: Kv, +x1: Nat, +x2: Nat, +x3: Kl, +a1: Nat, +a2: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.settle(2n, moved_C(v, x1, x2, x3, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, done, sold, lost)) == wk(put_C(v, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, done, sold, lost)) : G.Work}:
  match v:
    case Kv{a, s, k, o, todo}:
      {==}

def crafted_C(x: Maybe<&2, Nat>, +a: Nat, +s: Nat, +m: Nat, +p: U32, +tn: Nat, +x1: Nat, +x2: Nat, +x3: Kl, +a1: Nat, +a2: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +o: Bl, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.crafted(sentz(x, work(Z{Pot{a1, a2, x1, fl}, Pot{s1, s2, x2, fs}, bl, bs, k1, k2, x3, o1, put_on(o, 0), n10, n11}, done, wakes(o, 4n, todo), sold, lost)), Rs.blast_mixer(), [a, m, s], p, tn, work(Z{Pot{a1, a2, x1, fl}, Pot{s1, s2, x2, fs}, bl, bs, k1, k2, x3, o1, o, n10, n11}, done, todo, sold, lost)) == moved_C(mcraft(x, a, s, m, p, tn, o, todo, 0, 4n), x1, x2, x3, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, done, sold, lost) : G.Moved}:
  match x:
    case Some{k}:
      {==}
    case None{}:
      {==}

def dumped_C(x: Maybe<&2, Nat>, +a: Nat, +s: Nat, +m: Nat, +p: U32, +tn: Nat, +x1: Nat, +x2: Nat, +x3: Kl, +a1: Nat, +a2: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +o: Bl, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.dumped(sentz(x, work(Z{Pot{a1, a2, x1, fl}, Pot{s1, s2, x2, fs}, bl, bs, k1, k2, x3, o1, put_on(o, 0), n10, n11}, done, wakes(o, 4n, todo), sold, lost)), Rs.blast_mixer(), [a, 1n+m, s], p, tn, work(Z{Pot{a1, a2, x1, fl}, Pot{s1, s2, x2, fs}, bl, bs, k1, k2, x3, o1, o, n10, n11}, done, todo, sold, lost)) == moved_C(mcraft(x, a, s, m, p, tn, o, todo, 0, 4n), x1, x2, x3, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, done, sold, lost) : G.Moved}:
  match x:
    case Some{+k}:
      %Equal.sym(Nat, Nat.sub(m, 0n), m, Q.sub_zero(m)) :
        {G.Moved{G.Craft{Rs.blast_mixer(), [a, _, s], p, 1n+k}, work(Z{Pot{a1, a2, x1, fl}, Pot{s1, s2, x2, fs}, bl, bs, k1, k2, x3, o1, put_on(o, 0), n10, n11}, done, wakes(o, 4n, todo), sold, lost)} == moved_C(mcraft(Some{k}, a, s, m, p, tn, o, todo, 0, 4n), x1, x2, x3, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, done, sold, lost) : G.Moved}
      {==}
    case None{}:
      {==}

def heat_C(unfinished: Bool, +c: Nat, +s: Nat, +m: Nat, +p: U32, +tn: Nat, +x1: Nat, +x2: Nat, +x3: Kl, +a1: Nat, +a2: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +o: Bl, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.heat(unfinished, Rs.blast_mixer(), [1n+c, m, 1n+s], p, mark(e), tn, parts(e), t, 2n, ways_of(2n, nest_c(e)), work(Z{Pot{a1, a2, x1, fl}, Pot{s1, s2, x2, fs}, bl, bs, k1, k2, x3, o1, o, n10, n11}, done, todo, sold, lost)) == moved_C(mheat(unfinished, c, s, m, p, mark(e), tn, nest_c(e), False{}, o, todo, 0, 4n), x1, x2, x3, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, done, sold, lost) : G.Moved}:
  match unfinished:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(+List<Nat>, G.paid([1n+c, m, 1n+s], [1n, 0n, 1n]), [c, m, s], Q.paid_eq(c, m, s)) :
        {G.crafted(G.unload(parts(e), t, 2n, ways_of(2n, nest_c(e)), tn, glass(), work(Z{Pot{a1, a2, x1, fl}, Pot{s1, s2, x2, fs}, bl, bs, k1, k2, x3, o1, o, n10, n11}, done, todo, sold, lost)), Rs.blast_mixer(), _, M.lower((p - mark(e) : U32), 1073741824), tn, work(Z{Pot{a1, a2, x1, fl}, Pot{s1, s2, x2, fs}, bl, bs, k1, k2, x3, o1, o, n10, n11}, done, todo, sold, lost)) == moved_C(mheat(False{}, c, s, m, p, mark(e), tn, nest_c(e), False{}, o, todo, 0, 4n), x1, x2, x3, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, done, sold, lost) : G.Moved}
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(parts(e), t, 2n, ways_of(2n, nest_c(e)), tn, glass(), work(Z{Pot{a1, a2, x1, fl}, Pot{s1, s2, x2, fs}, bl, bs, k1, k2, x3, o1, o, n10, n11}, done, todo, sold, lost)), sentz(offer(nest_c(e), tn, False{}, o), work(Z{Pot{a1, a2, x1, fl}, Pot{s1, s2, x2, fs}, bl, bs, k1, k2, x3, o1, put_on(o, 0), n10, n11}, done, wakes(o, 4n, todo), sold, lost)), unload_C(o, a1, a2, x1, fl, s1, s2, x2, fs, bl, bs, k1, k2, x3, o1, n10, n11, nest_c(e), tn, e, t, done, todo, sold, lost)) :
        {G.crafted(_, Rs.blast_mixer(), [c, m, s], M.lower((p - mark(e) : U32), 1073741824), tn, work(Z{Pot{a1, a2, x1, fl}, Pot{s1, s2, x2, fs}, bl, bs, k1, k2, x3, o1, o, n10, n11}, done, todo, sold, lost)) == moved_C(mheat(False{}, c, s, m, p, mark(e), tn, nest_c(e), False{}, o, todo, 0, 4n), x1, x2, x3, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, done, sold, lost) : G.Moved}
      crafted_C(offer(nest_c(e), tn, False{}, o), c, s, m, M.lower((p - mark(e) : U32), 1073741824), tn, x1, x2, x3, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, o, done, todo, sold, lost)

def cook_C(ready: Bool, a: Nat, s: Nat, +m: Nat, +p: U32, +tn: Nat, +a1: Nat, +a2: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +o: Bl, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.cook(ready && G.affords([a, m, s], [1n, 0n, 1n]), Rs.blast_mixer(), [a, m, s], p, tn, gain(e), mark(e), parts(e), t, 2n, ways_of(2n, nest_c(e)), work(Z{Pot{a1, a2, a, fl}, Pot{s1, s2, s, fs}, bl, bs, k1, k2, Kl{m, p, tn}, o1, o, n10, n11}, done, todo, sold, lost)) == moved_C(mcook(ready, a, s, Kl{m, p, tn}, gain(e), mark(e), nest_c(e), False{}, o, todo, 0, 4n), a, s, Kl{m, p, tn}, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, done, sold, lost) : G.Moved}:
  match ready a s:
    case False{} _ _:
      {==}
    case True{} 0n _:
      {==}
    case True{} 1n+(+c) 0n:
      %Equal.sym(Bool, G.affords([1n+c, m, 0n], [1n, 0n, 1n]), False{}, Q.affords_no(c, m)) :
        {G.cook(_, Rs.blast_mixer(), [1n+c, m, 0n], p, tn, gain(e), mark(e), parts(e), t, 2n, ways_of(2n, nest_c(e)), work(Z{Pot{a1, a2, 1n+c, fl}, Pot{s1, s2, 0n, fs}, bl, bs, k1, k2, Kl{m, p, tn}, o1, o, n10, n11}, done, todo, sold, lost)) == moved_C(mcook(True{}, 1n+c, 0n, Kl{m, p, tn}, gain(e), mark(e), nest_c(e), False{}, o, todo, 0, 4n), 1n+c, 0n, Kl{m, p, tn}, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, done, sold, lost) : G.Moved}
      {==}
    case True{} 1n+(+c) 1n+(+d):
      %Equal.sym(Bool, G.affords([1n+c, m, 1n+d], [1n, 0n, 1n]), True{}, Q.affords_yes(c, m, d)) :
        {G.cook(_, Rs.blast_mixer(), [1n+c, m, 1n+d], p, tn, gain(e), mark(e), parts(e), t, 2n, ways_of(2n, nest_c(e)), work(Z{Pot{a1, a2, 1n+c, fl}, Pot{s1, s2, 1n+d, fs}, bl, bs, k1, k2, Kl{m, p, tn}, o1, o, n10, n11}, done, todo, sold, lost)) == moved_C(mcook(True{}, 1n+c, 1n+d, Kl{m, p, tn}, gain(e), mark(e), nest_c(e), False{}, o, todo, 0, 4n), 1n+c, 1n+d, Kl{m, p, tn}, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, done, sold, lost) : G.Moved}
      heat_C(U32.is_lt(M.rounded((p + gain(e) : U32)), mark(e)), c, d, m, M.rounded((p + gain(e) : U32)), tn, 1n+c, 1n+d, Kl{m, p, tn}, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, o, e, t, done, todo, sold, lost)

def dump_C(fire: Bool, v: Kv, +x1: Nat, +x2: Nat, +x3: Kl, +a1: Nat, +a2: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.dump(fire, parts(e), t, 2n, ways_of(2n, nest_c(e)), moved_C(v, x1, x2, x3, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, done, sold, lost)) == moved_C(mdump(fire, v, nest_c(e), False{}, 0, 4n), x1, x2, x3, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, done, sold, lost) : G.Moved}:
  match fire v:
    case False{} Kv{a, s, k, o, todo}:
      {==}
    case True{} Kv{a, s, Kl{0n, p, tn}, o, todo}:
      {==}
    case True{} Kv{+a, +s, Kl{1n+(+m), +p, +tn}, +o, +todo}:
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(parts(e), t, 2n, ways_of(2n, nest_c(e)), tn, glass(), work(Z{Pot{a1, a2, x1, fl}, Pot{s1, s2, x2, fs}, bl, bs, k1, k2, x3, o1, o, n10, n11}, done, todo, sold, lost)), sentz(offer(nest_c(e), tn, False{}, o), work(Z{Pot{a1, a2, x1, fl}, Pot{s1, s2, x2, fs}, bl, bs, k1, k2, x3, o1, put_on(o, 0), n10, n11}, done, wakes(o, 4n, todo), sold, lost)), unload_C(o, a1, a2, x1, fl, s1, s2, x2, fs, bl, bs, k1, k2, x3, o1, n10, n11, nest_c(e), tn, e, t, done, todo, sold, lost)) :
        {G.dumped(_, Rs.blast_mixer(), [a, 1n+m, s], p, tn, work(Z{Pot{a1, a2, x1, fl}, Pot{s1, s2, x2, fs}, bl, bs, k1, k2, x3, o1, o, n10, n11}, done, todo, sold, lost)) == moved_C(mcraft(offer(nest_c(e), tn, False{}, o), a, s, m, p, tn, o, todo, 0, 4n), x1, x2, x3, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, done, sold, lost) : G.Moved}
      dumped_C(offer(nest_c(e), tn, False{}, o), a, s, m, p, tn, x1, x2, x3, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, o, done, todo, sold, lost)

def turn_C(a3: Nat, s3: Nat, +k3: Kl, +o2: Bl, +a1: Nat, +a2: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  put_C(mkiln(t, a3, s3, k3, gain(e), mark(e), nest_c(e), False{}, o2, todo, 0, 4n), a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, done, sold, lost)

def visit2(k3: Kl, +a3: Nat, +s3: Nat, +o2: Bl, +a1: Nat, +a2: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{craft(a3, s3, k3)}, Some{oven_at(e, ways_of(2n, nest_c(e)))}, parts(e), t, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == wk(turn_C(a3, s3, k3, o2, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, e, t, done, todo, sold, lost)) : G.Work}:
  match k3:
    case Kl{+m, +p, +tn}:
      %Equal.sym(G.Moved, G.cook(ready(t, m) && G.affords([a3, m, s3], [1n, 0n, 1n]), Rs.blast_mixer(), [a3, m, s3], p, tn, gain(e), mark(e), parts(e), t, 2n, ways_of(2n, nest_c(e)), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, Kl{m, p, tn}, o1, o2, n10, n11}, done, todo, sold, lost)), moved_C(mcook(ready(t, m), a3, s3, Kl{m, p, tn}, gain(e), mark(e), nest_c(e), False{}, o2, todo, 0, 4n), a3, s3, Kl{m, p, tn}, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, done, sold, lost), cook_C(ready(t, m), a3, s3, m, p, tn, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, o2, e, t, done, todo, sold, lost)) :
        {G.settle(2n, G.dump(B.fire_of(t), parts(e), t, 2n, ways_of(2n, nest_c(e)), _)) == wk(turn_C(a3, s3, Kl{m, p, tn}, o2, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, e, t, done, todo, sold, lost)) : G.Work}
      %Equal.sym(G.Moved, G.dump(B.fire_of(t), parts(e), t, 2n, ways_of(2n, nest_c(e)), moved_C(mcook(ready(t, m), a3, s3, Kl{m, p, tn}, gain(e), mark(e), nest_c(e), False{}, o2, todo, 0, 4n), a3, s3, Kl{m, p, tn}, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, done, sold, lost)), moved_C(mkiln(t, a3, s3, Kl{m, p, tn}, gain(e), mark(e), nest_c(e), False{}, o2, todo, 0, 4n), a3, s3, Kl{m, p, tn}, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, done, sold, lost), dump_C(B.fire_of(t), mcook(ready(t, m), a3, s3, Kl{m, p, tn}, gain(e), mark(e), nest_c(e), False{}, o2, todo, 0, 4n), a3, s3, Kl{m, p, tn}, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, e, t, done, sold, lost)) :
        {G.settle(2n, _) == wk(turn_C(a3, s3, Kl{m, p, tn}, o2, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, e, t, done, todo, sold, lost)) : G.Work}
      settled_C(mkiln(t, a3, s3, Kl{m, p, tn}, gain(e), mark(e), nest_c(e), False{}, o2, todo, 0, 4n), a3, s3, Kl{m, p, tn}, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, done, sold, lost)

# ---- The outlet belts, in short ----

# Items sold so far this tick, the belt's items and its lowest position. v: the belt's speed.
type Sold is Data:
  Sold{x: Nat, b: Two.Pos, lo: U32}

def sl1(end: Bool, x: Nat, +p: U32) -> Sold:
  match end:
    case False{}:
      Sold{x, Two.P1{p}, p}
    case True{}:
      Sold{1n+x, Two.P0{}, M.one()}

def sv1(x: Nat, +p: U32) -> Sold:
  sl1(U32.is_le(M.one(), p), x, p)

def sstay2(x: Nat, +p: U32, +q: U32) -> Sold:
  Sold{x, Two.P2{p, q}, M.lower(p, q)}

def sl2(end: Bool, +v: U32, x: Nat, +p: U32, +q: U32) -> Sold:
  match end:
    case False{}:
      sstay2(x, p, M.follow(q, p, v, M.one()))
    case True{}:
      sv1(1n+x, M.lead(q, v, M.one()))

def sv2(+v: U32, x: Nat, +p: U32, +q: U32) -> Sold:
  sl2(U32.is_le(M.one(), p), v, x, p, q)

def sstay3(x: Nat, +p: U32, +q: U32, +r: U32) -> Sold:
  Sold{x, Two.P3{p, q, r}, M.lower(M.lower(p, q), r)}

def sstay3q(+v: U32, x: Nat, +p: U32, +q: U32, +r: U32) -> Sold:
  sstay3(x, p, q, M.follow(r, q, v, M.one()))

def sl3(end: Bool, +v: U32, x: Nat, +p: U32, +q: U32, +r: U32) -> Sold:
  match end:
    case False{}:
      sstay3q(v, x, p, M.follow(q, p, v, M.one()), r)
    case True{}:
      sv2(v, 1n+x, M.lead(q, v, M.one()), r)

def sv3(+v: U32, x: Nat, +p: U32, +q: U32, +r: U32) -> Sold:
  sl3(U32.is_le(M.one(), p), v, x, p, q, r)

# One update of an outlet belt that is awake or not empty.
def sell(+v: U32, x: Nat, b: Two.Pos) -> Sold:
  match b:
    case Two.P0{}:
      Sold{x, Two.P0{}, M.one()}
    case Two.P1{+p}:
      sv1(x, M.lead(p, v, M.one()))
    case Two.P2{+p, q}:
      sv2(v, x, M.lead(p, v, M.one()), q)
    case Two.P3{+p, q, r}:
      sv3(v, x, M.lead(p, v, M.one()), q, r)

# ---- Belt 3 ----

def moved_o1(v: Sold, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +lost: Bool) -> G.Moved:
  match v:
    case Sold{x, b, low}:
      G.Moved{G.Belt{load(1n, b), low, 0n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, x, lost)}

def put_o1(v: Sold, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +lost: Bool) -> St:
  match v:
    case Sold{x, b, low}:
      St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{b, low, 0n}, o2, n10, n11}, 3n <> done, todo, x, lost}

def settled_o1(v: Sold, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +lost: Bool) -> {G.settle(3n, moved_o1(v, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, lost)) == wk(put_o1(v, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o2, n10, n11, done, todo, lost)) : G.Work}:
  match v:
    case Sold{x, b, low}:
      {==}

def go1_o1(end: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.one.go(G.exits(end, parts(e), t, B.Lane{3n, Some{12n}, Game.North{}}, 1n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), 1n, p, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_o1(sl1(end, sold, p), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, lost) : G.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      {==}

def move1_o1(+a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.move1(1n, p, parts(e), t, B.Lane{3n, Some{12n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_o1(sv1(sold, p), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, lost) : G.Moved}:
  go1_o1(U32.is_le(M.one(), p), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, t, p, done, todo, sold, lost)

def go2_o1(end: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.two.go(G.exits(end, parts(e), t, B.Lane{3n, Some{12n}, Game.North{}}, 1n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), 1n, p, 1n, q, 18790482, M.one(), parts(e), t, B.Lane{3n, Some{12n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_o1(sl2(end, 18790482, sold, p, q), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, lost) : G.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      move1_o1(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, t, M.lead(q, 18790482, M.one()), done, todo, 1n+sold, lost)

def move2_o1(+a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.move2(1n, p, 1n, q, 18790482, M.one(), parts(e), t, B.Lane{3n, Some{12n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_o1(sv2(18790482, sold, p, q), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, lost) : G.Moved}:
  go2_o1(U32.is_le(M.one(), p), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, t, p, q, done, todo, sold, lost)

def go3_o1(end: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.three.go(G.exits(end, parts(e), t, B.Lane{3n, Some{12n}, Game.North{}}, 1n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), 1n, p, 1n, q, 1n, r, 18790482, M.one(), parts(e), t, B.Lane{3n, Some{12n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_o1(sl3(end, 18790482, sold, p, q, r), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, lost) : G.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      move2_o1(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, t, M.lead(q, 18790482, M.one()), r, done, todo, 1n+sold, lost)

def move3_o1(+a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.move3(1n, p, 1n, q, 1n, r, 18790482, M.one(), parts(e), t, B.Lane{3n, Some{12n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_o1(sv3(18790482, sold, p, q, r), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, lost) : G.Moved}:
  go3_o1(U32.is_le(M.one(), p), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, t, p, q, r, done, todo, sold, lost)

def turn_o1(b: Two.Pos, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match b:
    case Two.P0{}:
      rest(Nat.is_eq(Two.nap(n), 60n), Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P0{}, M.one(), Two.nap(n)}, o2, n10, n11}, 3n, done, todo, sold, lost)
    case Two.P1{+p}:
      put_o1(sv1(sold, M.lead(p, 18790482, M.one())), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o2, n10, n11, done, todo, lost)
    case Two.P2{+p, +q}:
      put_o1(sv2(18790482, sold, M.lead(p, 18790482, M.one()), q), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o2, n10, n11, done, todo, lost)
    case Two.P3{+p, +q, +r}:
      put_o1(sv3(18790482, sold, M.lead(p, 18790482, M.one()), q, r), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o2, n10, n11, done, todo, lost)

def idle_o1(gone: Bool, +d: Nat, +lo: U32, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.requeue(gone, bare(d), 3n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P0{}, lo, n}, o2, n10, n11}, done, todo, sold, lost)) == wk(rest(gone, Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P0{}, M.one(), d}, o2, n10, n11}, 3n, done, todo, sold, lost)) : G.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def visit3(b: Two.Pos, +lo: U32, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{G.Belt{load(1n, b), lo, n}}, Some{track(18790482, 12n, False{})}, parts(e), t, 3n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{b, lo, n}, o2, n10, n11}, done, todo, sold, lost)) == wk(turn_o1(b, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o2, n10, n11, done, todo, sold, lost)) : G.Work}:
  match b:
    case Two.P0{}:
      idle_o1(Nat.is_eq(Two.nap(n), 60n), Two.nap(n), lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o2, n10, n11, done, todo, sold, lost)
    case Two.P1{+p}:
      %Equal.sym(G.Moved, G.move1(1n, M.lead(p, 18790482, M.one()), parts(e), t, B.Lane{3n, Some{12n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P1{p}, lo, n}, o2, n10, n11}, done, todo, sold, lost)), moved_o1(sv1(sold, M.lead(p, 18790482, M.one())), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, Bl{Two.P1{p}, lo, n}, o2, n10, n11, done, todo, lost), move1_o1(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, Bl{Two.P1{p}, lo, n}, o2, n10, n11, e, t, M.lead(p, 18790482, M.one()), done, todo, sold, lost)) :
        {G.settle(3n, _) == wk(put_o1(sv1(sold, M.lead(p, 18790482, M.one())), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o2, n10, n11, done, todo, lost)) : G.Work}
      settled_o1(sv1(sold, M.lead(p, 18790482, M.one())), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, Bl{Two.P1{p}, lo, n}, o2, n10, n11, done, todo, lost)
    case Two.P2{+p, +q}:
      %Equal.sym(G.Moved, G.move2(1n, M.lead(p, 18790482, M.one()), 1n, q, 18790482, M.one(), parts(e), t, B.Lane{3n, Some{12n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P2{p, q}, lo, n}, o2, n10, n11}, done, todo, sold, lost)), moved_o1(sv2(18790482, sold, M.lead(p, 18790482, M.one()), q), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, Bl{Two.P2{p, q}, lo, n}, o2, n10, n11, done, todo, lost), move2_o1(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, Bl{Two.P2{p, q}, lo, n}, o2, n10, n11, e, t, M.lead(p, 18790482, M.one()), q, done, todo, sold, lost)) :
        {G.settle(3n, _) == wk(put_o1(sv2(18790482, sold, M.lead(p, 18790482, M.one()), q), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o2, n10, n11, done, todo, lost)) : G.Work}
      settled_o1(sv2(18790482, sold, M.lead(p, 18790482, M.one()), q), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, Bl{Two.P2{p, q}, lo, n}, o2, n10, n11, done, todo, lost)
    case Two.P3{+p, +q, +r}:
      %Equal.sym(G.Moved, G.move3(1n, M.lead(p, 18790482, M.one()), 1n, q, 1n, r, 18790482, M.one(), parts(e), t, B.Lane{3n, Some{12n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{Two.P3{p, q, r}, lo, n}, o2, n10, n11}, done, todo, sold, lost)), moved_o1(sv3(18790482, sold, M.lead(p, 18790482, M.one()), q, r), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, Bl{Two.P3{p, q, r}, lo, n}, o2, n10, n11, done, todo, lost), move3_o1(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, Bl{Two.P3{p, q, r}, lo, n}, o2, n10, n11, e, t, M.lead(p, 18790482, M.one()), q, r, done, todo, sold, lost)) :
        {G.settle(3n, _) == wk(put_o1(sv3(18790482, sold, M.lead(p, 18790482, M.one()), q, r), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o2, n10, n11, done, todo, lost)) : G.Work}
      settled_o1(sv3(18790482, sold, M.lead(p, 18790482, M.one()), q, r), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, Bl{Two.P3{p, q, r}, lo, n}, o2, n10, n11, done, todo, lost)

# ---- Belt 4 ----

def moved_o2(v: Sold, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +lost: Bool) -> G.Moved:
  match v:
    case Sold{x, b, low}:
      G.Moved{G.Belt{load(1n, b), low, 0n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, x, lost)}

def put_o2(v: Sold, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +lost: Bool) -> St:
  match v:
    case Sold{x, b, low}:
      St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{b, low, 0n}, n10, n11}, 4n <> done, todo, x, lost}

def settled_o2(v: Sold, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +lost: Bool) -> {G.settle(4n, moved_o2(v, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, lost)) == wk(put_o2(v, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, n10, n11, done, todo, lost)) : G.Work}:
  match v:
    case Sold{x, b, low}:
      {==}

def go1_o2(end: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.one.go(G.exits(end, parts(e), t, B.Lane{4n, Some{13n}, Game.North{}}, 1n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), 1n, p, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_o2(sl1(end, sold, p), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, lost) : G.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      {==}

def move1_o2(+a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +p: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.move1(1n, p, parts(e), t, B.Lane{4n, Some{13n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_o2(sv1(sold, p), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, lost) : G.Moved}:
  go1_o2(U32.is_le(M.one(), p), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, t, p, done, todo, sold, lost)

def go2_o2(end: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.two.go(G.exits(end, parts(e), t, B.Lane{4n, Some{13n}, Game.North{}}, 1n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), 1n, p, 1n, q, 43003360, M.one(), parts(e), t, B.Lane{4n, Some{13n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_o2(sl2(end, 43003360, sold, p, q), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, lost) : G.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      move1_o2(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, t, M.lead(q, 43003360, M.one()), done, todo, 1n+sold, lost)

def move2_o2(+a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +p: U32, +q: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.move2(1n, p, 1n, q, 43003360, M.one(), parts(e), t, B.Lane{4n, Some{13n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_o2(sv2(43003360, sold, p, q), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, lost) : G.Moved}:
  go2_o2(U32.is_le(M.one(), p), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, t, p, q, done, todo, sold, lost)

def go3_o2(end: Bool, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.three.go(G.exits(end, parts(e), t, B.Lane{4n, Some{13n}, Game.North{}}, 1n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), 1n, p, 1n, q, 1n, r, 43003360, M.one(), parts(e), t, B.Lane{4n, Some{13n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_o2(sl3(end, 43003360, sold, p, q, r), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, lost) : G.Moved}:
  match end:
    case False{}:
      {==}
    case True{}:
      move2_o2(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, t, M.lead(q, 43003360, M.one()), r, done, todo, 1n+sold, lost)

def move3_o2(+a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +p: U32, +q: U32, +r: U32, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.move3(1n, p, 1n, q, 1n, r, 43003360, M.one(), parts(e), t, B.Lane{4n, Some{13n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == moved_o2(sv3(43003360, sold, p, q, r), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, lost) : G.Moved}:
  go3_o2(U32.is_le(M.one(), p), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, t, p, q, r, done, todo, sold, lost)

def turn_o2(b: Two.Pos, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match b:
    case Two.P0{}:
      rest(Nat.is_eq(Two.nap(n), 60n), Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P0{}, M.one(), Two.nap(n)}, n10, n11}, 4n, done, todo, sold, lost)
    case Two.P1{+p}:
      put_o2(sv1(sold, M.lead(p, 43003360, M.one())), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, n10, n11, done, todo, lost)
    case Two.P2{+p, +q}:
      put_o2(sv2(43003360, sold, M.lead(p, 43003360, M.one()), q), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, n10, n11, done, todo, lost)
    case Two.P3{+p, +q, +r}:
      put_o2(sv3(43003360, sold, M.lead(p, 43003360, M.one()), q, r), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, n10, n11, done, todo, lost)

def idle_o2(gone: Bool, +d: Nat, +lo: U32, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.requeue(gone, bare(d), 4n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P0{}, lo, n}, n10, n11}, done, todo, sold, lost)) == wk(rest(gone, Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P0{}, M.one(), d}, n10, n11}, 4n, done, todo, sold, lost)) : G.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def visit4(b: Two.Pos, +lo: U32, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{G.Belt{load(1n, b), lo, n}}, Some{track(43003360, 13n, False{})}, parts(e), t, 4n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{b, lo, n}, n10, n11}, done, todo, sold, lost)) == wk(turn_o2(b, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, n10, n11, done, todo, sold, lost)) : G.Work}:
  match b:
    case Two.P0{}:
      idle_o2(Nat.is_eq(Two.nap(n), 60n), Two.nap(n), lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, n10, n11, done, todo, sold, lost)
    case Two.P1{+p}:
      %Equal.sym(G.Moved, G.move1(1n, M.lead(p, 43003360, M.one()), parts(e), t, B.Lane{4n, Some{13n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P1{p}, lo, n}, n10, n11}, done, todo, sold, lost)), moved_o2(sv1(sold, M.lead(p, 43003360, M.one())), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P1{p}, lo, n}, n10, n11, done, todo, lost), move1_o2(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P1{p}, lo, n}, n10, n11, e, t, M.lead(p, 43003360, M.one()), done, todo, sold, lost)) :
        {G.settle(4n, _) == wk(put_o2(sv1(sold, M.lead(p, 43003360, M.one())), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, n10, n11, done, todo, lost)) : G.Work}
      settled_o2(sv1(sold, M.lead(p, 43003360, M.one())), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P1{p}, lo, n}, n10, n11, done, todo, lost)
    case Two.P2{+p, +q}:
      %Equal.sym(G.Moved, G.move2(1n, M.lead(p, 43003360, M.one()), 1n, q, 43003360, M.one(), parts(e), t, B.Lane{4n, Some{13n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P2{p, q}, lo, n}, n10, n11}, done, todo, sold, lost)), moved_o2(sv2(43003360, sold, M.lead(p, 43003360, M.one()), q), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P2{p, q}, lo, n}, n10, n11, done, todo, lost), move2_o2(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P2{p, q}, lo, n}, n10, n11, e, t, M.lead(p, 43003360, M.one()), q, done, todo, sold, lost)) :
        {G.settle(4n, _) == wk(put_o2(sv2(43003360, sold, M.lead(p, 43003360, M.one()), q), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, n10, n11, done, todo, lost)) : G.Work}
      settled_o2(sv2(43003360, sold, M.lead(p, 43003360, M.one()), q), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P2{p, q}, lo, n}, n10, n11, done, todo, lost)
    case Two.P3{+p, +q, +r}:
      %Equal.sym(G.Moved, G.move3(1n, M.lead(p, 43003360, M.one()), 1n, q, 1n, r, 43003360, M.one(), parts(e), t, B.Lane{4n, Some{13n}, Game.North{}}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{Two.P3{p, q, r}, lo, n}, n10, n11}, done, todo, sold, lost)), moved_o2(sv3(43003360, sold, M.lead(p, 43003360, M.one()), q, r), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P3{p, q, r}, lo, n}, n10, n11, done, todo, lost), move3_o2(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P3{p, q, r}, lo, n}, n10, n11, e, t, M.lead(p, 43003360, M.one()), q, r, done, todo, sold, lost)) :
        {G.settle(4n, _) == wk(put_o2(sv3(43003360, sold, M.lead(p, 43003360, M.one()), q, r), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, n10, n11, done, todo, lost)) : G.Work}
      settled_o2(sv3(43003360, sold, M.lead(p, 43003360, M.one()), q, r), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, Bl{Two.P3{p, q, r}, lo, n}, n10, n11, done, todo, lost)

# ---- The two empty belts, the gates, the node and the sinks ----

def turn10(+a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  rest(Nat.is_eq(Two.nap(n10), 60n), Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, Two.nap(n10), n11}, 10n, done, todo, sold, lost)

def idle10(gone: Bool, +d: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.requeue(gone, bare(d), 10n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == wk(rest(gone, Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, d, n11}, 10n, done, todo, sold, lost)) : G.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def visit10(+a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{bare(n10)}, Some{track(18790482, 8n, True{})}, parts(e), t, 10n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == wk(turn10(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)) : G.Work}:
  idle10(Nat.is_eq(Two.nap(n10), 60n), Two.nap(n10), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)

def turn11(+a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  rest(Nat.is_eq(Two.nap(n11), 60n), Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, Two.nap(n11)}, 11n, done, todo, sold, lost)

def idle11(gone: Bool, +d: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.requeue(gone, bare(d), 11n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == wk(rest(gone, Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, d}, 11n, done, todo, sold, lost)) : G.Work}:
  match gone:
    case True{}:
      {==}
    case False{}:
      {==}

def visit11(+a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{bare(n11)}, Some{track(18790482, 9n, True{})}, parts(e), t, 11n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == wk(turn11(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)) : G.Work}:
  idle11(Nat.is_eq(Two.nap(n11), 60n), Two.nap(n11), a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)

def visit5(+a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{flip_o(fs)}, Some{G.Gate{B.Over{}, None{}, near_o()}}, parts(e), t, 5n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == wk(St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, 5n <> done, todo, sold, lost}) : G.Work}:
  {==}

def visit6(+a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{flip_s(fl)}, Some{G.Gate{B.Sort{}, Some{2n}, near_s()}}, parts(e), t, 6n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == wk(St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, 6n <> done, todo, sold, lost}) : G.Work}:
  {==}

def visit7(+a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{G.Still{}}, Some{G.Fixed{}}, parts(e), t, 7n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == wk(St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, 7n <> done, todo, sold, lost}) : G.Work}:
  {==}

def visit12(+a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{G.Still{}}, Some{G.Sink{1n}}, parts(e), t, 12n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == wk(St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, 12n <> done, todo, sold, lost}) : G.Work}:
  {==}

def visit13(+a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(Some{G.Still{}}, Some{G.Sink{1n}}, parts(e), t, 13n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == wk(St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, 13n <> done, todo, sold, lost}) : G.Work}:
  {==}

# An index past the last block: the update loop is lost.
def visit14(+i: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.visit(None{}, None{}, parts(e), t, (14n+i), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == wk(St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, (14n+i) <> done, todo, sold, True{}}) : G.Work}:
  {==}

# ---- The feed of belt 8 ----

def fgiven_l(ok: Bool, +b: Two.Pos, +lo: U32, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> Maybe<&2, G.Work>:
  match ok:
    case True{}:
      Some{work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{Two.pushed(b, 0), lo, 0n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, M.wake(Nat.is_eq(n, 60n), 8n, todo), sold, lost)}
    case False{}:
      None{}

def feed_l.at(open: Bool, b: Two.Pos, +lo: U32, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +er: {U32.is_le(M.gap(), lo) == open : Bool}, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(e), t, Some{8n}, Game.North{}, B.supply(10n), 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{b, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == fgiven_l(Two.can(open, b), b, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match open b:
    case True{} Two.P0{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(0n, Two.P0{}), 0n, 0, lo)), parts(e), t, Some{8n}, Game.North{}, B.supply(10n), 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{Two.P0{}, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == fgiven_l(True{}, Two.P0{}, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {Some{G.stored(G.belt_in(_ && True{}, load(0n, Two.P0{}), 0n, 0, lo), Nat.is_eq(n, 60n), Some{8n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{Two.P0{}, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == fgiven_l(True{}, Two.P0{}, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{} Two.P1{+p}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(0n, Two.P1{p}), 0n, 0, lo)), parts(e), t, Some{8n}, Game.North{}, B.supply(10n), 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{Two.P1{p}, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == fgiven_l(True{}, Two.P1{p}, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {Some{G.stored(G.belt_in(_ && True{}, load(0n, Two.P1{p}), 0n, 0, lo), Nat.is_eq(n, 60n), Some{8n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{Two.P1{p}, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == fgiven_l(True{}, Two.P1{p}, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{} Two.P2{+p, +q}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(0n, Two.P2{p, q}), 0n, 0, lo)), parts(e), t, Some{8n}, Game.North{}, B.supply(10n), 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{Two.P2{p, q}, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == fgiven_l(True{}, Two.P2{p, q}, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {Some{G.stored(G.belt_in(_ && True{}, load(0n, Two.P2{p, q}), 0n, 0, lo), Nat.is_eq(n, 60n), Some{8n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{Two.P2{p, q}, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == fgiven_l(True{}, Two.P2{p, q}, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{} Two.P3{+p, +q, +r}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(0n, Two.P3{p, q, r}), 0n, 0, lo)), parts(e), t, Some{8n}, Game.North{}, B.supply(10n), 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{Two.P3{p, q, r}, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == fgiven_l(False{}, Two.P3{p, q, r}, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case False{} Two.P0{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), False{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(0n, Two.P0{}), 0n, 0, lo)), parts(e), t, Some{8n}, Game.North{}, B.supply(10n), 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{Two.P0{}, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == fgiven_l(False{}, Two.P0{}, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case False{} Two.P1{+p}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), False{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(0n, Two.P1{p}), 0n, 0, lo)), parts(e), t, Some{8n}, Game.North{}, B.supply(10n), 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{Two.P1{p}, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == fgiven_l(False{}, Two.P1{p}, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case False{} Two.P2{+p, +q}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), False{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(0n, Two.P2{p, q}), 0n, 0, lo)), parts(e), t, Some{8n}, Game.North{}, B.supply(10n), 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{Two.P2{p, q}, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == fgiven_l(False{}, Two.P2{p, q}, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case False{} Two.P3{+p, +q, +r}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), False{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(0n, Two.P3{p, q, r}), 0n, 0, lo)), parts(e), t, Some{8n}, Game.North{}, B.supply(10n), 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{Two.P3{p, q, r}, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == fgiven_l(False{}, Two.P3{p, q, r}, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}

def feed_l(+b: Two.Pos, +lo: U32, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.give(parts(e), t, Some{8n}, Game.North{}, B.supply(10n), 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{b, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == fgiven_l(Two.can(U32.is_le(M.gap(), lo), b), b, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  feed_l.at(U32.is_le(M.gap(), lo), b, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, {==}, e, t, done, todo, sold, lost)

def fill_of_l(f_: Two.Fd, +lo: U32, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> G.Fill:
  match f_:
    case Two.Fd{level, count, b, n, todo}:
      G.Fill{level, count, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{b, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)}

def fed_gave_l(ok: Bool, +level: Nat, +unit: Nat, +count: Nat, +b: Two.Pos, +lo: U32, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.fed(fgiven_l(ok, b, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost), level, unit, count, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{b, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == fill_of_l(Two.mfed(ok, 8n, level, unit, count, b, n, todo), lo, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, sold, lost) : G.Fill}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def fed_l(ripe: Bool, +level: Nat, +unit: Nat, +count: Nat, +b: Two.Pos, +lo: U32, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.fed(G.ripe_give(ripe, parts(e), t, Some{8n}, Game.North{}, B.supply(10n), 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{b, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), level, unit, count, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{b, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) ==
     fill_of_l(Two.mfed(ripe && Two.can(U32.is_le(M.gap(), lo), b), 8n, level, unit, count, b, n, todo), lo, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, sold, lost) : G.Fill}:
  match ripe:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(e), t, Some{8n}, Game.North{}, B.supply(10n), 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{b, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), fgiven_l(Two.can(U32.is_le(M.gap(), lo), b), b, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost), feed_l(b, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, e, t, done, todo, sold, lost)) :
        {G.fed(_, level, unit, count, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{b, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == fill_of_l(Two.mfed(Two.can(U32.is_le(M.gap(), lo), b), 8n, level, unit, count, b, n, todo), lo, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, sold, lost) : G.Fill}
      fed_gave_l(Two.can(U32.is_le(M.gap(), lo), b), level, unit, count, b, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)

def fillgo_l(kn: Nat, f_: Two.Fd, +lo: U32, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +unit: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.fill.go(kn, parts(e), t, Some{8n}, Game.North{}, 10n, unit, 0n, fill_of_l(f_, lo, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, sold, lost)) == fill_of_l(Two.mfill.go(kn, 8n, U32.is_le(M.gap(), lo), unit, f_), lo, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, sold, lost) : G.Fill}:
  match kn:
    case 0n:
      {==}
    case 1n+kk:
      match f_:
        case Two.Fd{+level, +count, +b, +n, +todo}:
          %Equal.sym(G.Fill, G.fed(G.ripe_give(Nat.is_le(unit, level), parts(e), t, Some{8n}, Game.North{}, B.supply(10n), 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{b, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), level, unit, count, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{b, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), fill_of_l(Two.mfed(Nat.is_le(unit, level) && Two.can(U32.is_le(M.gap(), lo), b), 8n, level, unit, count, b, n, todo), lo, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, sold, lost),
            fed_l(Nat.is_le(unit, level), level, unit, count, b, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, e, t, done, todo, sold, lost)) :
            {G.fill.go(kk, parts(e), t, Some{8n}, Game.North{}, 10n, unit, 0n, _) == fill_of_l(Two.mfill.go(kk, 8n, U32.is_le(M.gap(), lo), unit, Two.mfed(Nat.is_le(unit, level) && Two.can(U32.is_le(M.gap(), lo), b), 8n, level, unit, count, b, n, todo)), lo, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, sold, lost) : G.Fill}
          fillgo_l(kk, Two.mfed(Nat.is_le(unit, level) && Two.can(U32.is_le(M.gap(), lo), b), 8n, level, unit, count, b, n, todo), lo, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, e, t, unit, done, sold, lost)

def capped_l(f_: Two.Fd, +unit: Nat, +lo: U32, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.capped(unit, fill_of_l(f_, lo, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, sold, lost)) == fill_of_l(Two.mcap(unit, f_), lo, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, sold, lost) : G.Fill}:
  match f_:
    case Two.Fd{level, count, b, n, todo}:
      {==}

# The whole feed: the backlog grows by the rate, up to six items go in, the backlog is capped.
def fill_l(+rate: R.Rate, +level: Nat, +b: Two.Pos, +lo: U32, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.fill(G.Feed{Some{8n}, Game.North{}, 10n, 0n, rate}, parts(e), t, level, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{b, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) ==
     fill_of_l(Two.mfill(8n, U32.is_le(M.gap(), lo), R.num(rate), R.den(rate), level, b, n, todo), lo, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, sold, lost) : G.Fill}:
  +unit = {R.den(rate) : Nat}
  %Equal.sym(G.Fill, G.fill.go(6n, parts(e), t, Some{8n}, Game.North{}, 10n, unit, 0n, fill_of_l(Two.Fd{Nat.add(R.num(rate), level), 0n, b, n, todo}, lo, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, sold, lost)), fill_of_l(Two.mfill.go(6n, 8n, U32.is_le(M.gap(), lo), unit, Two.Fd{Nat.add(R.num(rate), level), 0n, b, n, todo}), lo, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, sold, lost), fillgo_l(6n, Two.Fd{Nat.add(R.num(rate), level), 0n, b, n, todo}, lo, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, e, t, unit, done, sold, lost)) :
    {G.capped(unit, _) == fill_of_l(Two.mfill(8n, U32.is_le(M.gap(), lo), R.num(rate), unit, level, b, n, todo), lo, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, sold, lost) : G.Fill}
  capped_l(Two.mfill.go(6n, 8n, U32.is_le(M.gap(), lo), unit, Two.Fd{Nat.add(R.num(rate), level), 0n, b, n, todo}), unit, lo, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, sold, lost)

# ---- The feed of belt 9 ----

def fgiven_s(ok: Bool, +b: Two.Pos, +lo: U32, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> Maybe<&2, G.Work>:
  match ok:
    case True{}:
      Some{work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{Two.pushed(b, 0), lo, 0n}, k1, k2, k3, o1, o2, n10, n11}, done, M.wake(Nat.is_eq(n, 60n), 9n, todo), sold, lost)}
    case False{}:
      None{}

def feed_s.at(open: Bool, b: Two.Pos, +lo: U32, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +er: {U32.is_le(M.gap(), lo) == open : Bool}, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.give(parts(e), t, Some{9n}, Game.North{}, B.supply(11n), 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{b, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == fgiven_s(Two.can(open, b), b, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  match open b:
    case True{} Two.P0{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(2n, Two.P0{}), 2n, 0, lo)), parts(e), t, Some{9n}, Game.North{}, B.supply(11n), 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{Two.P0{}, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == fgiven_s(True{}, Two.P0{}, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {Some{G.stored(G.belt_in(_ && True{}, load(2n, Two.P0{}), 2n, 0, lo), Nat.is_eq(n, 60n), Some{9n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{Two.P0{}, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == fgiven_s(True{}, Two.P0{}, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{} Two.P1{+p}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(2n, Two.P1{p}), 2n, 0, lo)), parts(e), t, Some{9n}, Game.North{}, B.supply(11n), 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{Two.P1{p}, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == fgiven_s(True{}, Two.P1{p}, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {Some{G.stored(G.belt_in(_ && True{}, load(2n, Two.P1{p}), 2n, 0, lo), Nat.is_eq(n, 60n), Some{9n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{Two.P1{p}, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == fgiven_s(True{}, Two.P1{p}, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{} Two.P2{+p, +q}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(2n, Two.P2{p, q}), 2n, 0, lo)), parts(e), t, Some{9n}, Game.North{}, B.supply(11n), 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{Two.P2{p, q}, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == fgiven_s(True{}, Two.P2{p, q}, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {Some{G.stored(G.belt_in(_ && True{}, load(2n, Two.P2{p, q}), 2n, 0, lo), Nat.is_eq(n, 60n), Some{9n}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{Two.P2{p, q}, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost))} == fgiven_s(True{}, Two.P2{p, q}, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case True{} Two.P3{+p, +q, +r}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), True{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(2n, Two.P3{p, q, r}), 2n, 0, lo)), parts(e), t, Some{9n}, Game.North{}, B.supply(11n), 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{Two.P3{p, q, r}, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == fgiven_s(False{}, Two.P3{p, q, r}, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case False{} Two.P0{}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), False{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(2n, Two.P0{}), 2n, 0, lo)), parts(e), t, Some{9n}, Game.North{}, B.supply(11n), 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{Two.P0{}, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == fgiven_s(False{}, Two.P0{}, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case False{} Two.P1{+p}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), False{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(2n, Two.P1{p}), 2n, 0, lo)), parts(e), t, Some{9n}, Game.North{}, B.supply(11n), 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{Two.P1{p}, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == fgiven_s(False{}, Two.P1{p}, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case False{} Two.P2{+p, +q}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), False{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(2n, Two.P2{p, q}), 2n, 0, lo)), parts(e), t, Some{9n}, Game.North{}, B.supply(11n), 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{Two.P2{p, q}, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == fgiven_s(False{}, Two.P2{p, q}, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}
    case False{} Two.P3{+p, +q, +r}:
      %Equal.sym(Bool, U32.is_le(M.gap(), lo), False{}, er) : {G.sent(G.taken(G.belt_in(_ && True{}, load(2n, Two.P3{p, q, r}), 2n, 0, lo)), parts(e), t, Some{9n}, Game.North{}, B.supply(11n), 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{Two.P3{p, q, r}, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == fgiven_s(False{}, Two.P3{p, q, r}, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}
      {==}

def feed_s(+b: Two.Pos, +lo: U32, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.give(parts(e), t, Some{9n}, Game.North{}, B.supply(11n), 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{b, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == fgiven_s(Two.can(U32.is_le(M.gap(), lo), b), b, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost) : Maybe<&2, G.Work>}:
  feed_s.at(U32.is_le(M.gap(), lo), b, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, {==}, e, t, done, todo, sold, lost)

def fill_of_s(f_: Two.Fd, +lo: U32, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> G.Fill:
  match f_:
    case Two.Fd{level, count, b, n, todo}:
      G.Fill{level, count, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{b, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)}

def fed_gave_s(ok: Bool, +level: Nat, +unit: Nat, +count: Nat, +b: Two.Pos, +lo: U32, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.fed(fgiven_s(ok, b, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost), level, unit, count, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{b, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == fill_of_s(Two.mfed(ok, 9n, level, unit, count, b, n, todo), lo, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, sold, lost) : G.Fill}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def fed_s(ripe: Bool, +level: Nat, +unit: Nat, +count: Nat, +b: Two.Pos, +lo: U32, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.fed(G.ripe_give(ripe, parts(e), t, Some{9n}, Game.North{}, B.supply(11n), 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{b, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), level, unit, count, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{b, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) ==
     fill_of_s(Two.mfed(ripe && Two.can(U32.is_le(M.gap(), lo), b), 9n, level, unit, count, b, n, todo), lo, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, sold, lost) : G.Fill}:
  match ripe:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Maybe<&2, G.Work>, G.give(parts(e), t, Some{9n}, Game.North{}, B.supply(11n), 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{b, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), fgiven_s(Two.can(U32.is_le(M.gap(), lo), b), b, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost), feed_s(b, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, e, t, done, todo, sold, lost)) :
        {G.fed(_, level, unit, count, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{b, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) == fill_of_s(Two.mfed(Two.can(U32.is_le(M.gap(), lo), b), 9n, level, unit, count, b, n, todo), lo, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, sold, lost) : G.Fill}
      fed_gave_s(Two.can(U32.is_le(M.gap(), lo), b), level, unit, count, b, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, todo, sold, lost)

def fillgo_s(kn: Nat, f_: Two.Fd, +lo: U32, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +unit: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.fill.go(kn, parts(e), t, Some{9n}, Game.North{}, 11n, unit, 2n, fill_of_s(f_, lo, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, sold, lost)) == fill_of_s(Two.mfill.go(kn, 9n, U32.is_le(M.gap(), lo), unit, f_), lo, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, sold, lost) : G.Fill}:
  match kn:
    case 0n:
      {==}
    case 1n+kk:
      match f_:
        case Two.Fd{+level, +count, +b, +n, +todo}:
          %Equal.sym(G.Fill, G.fed(G.ripe_give(Nat.is_le(unit, level), parts(e), t, Some{9n}, Game.North{}, B.supply(11n), 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{b, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), level, unit, count, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{b, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)), fill_of_s(Two.mfed(Nat.is_le(unit, level) && Two.can(U32.is_le(M.gap(), lo), b), 9n, level, unit, count, b, n, todo), lo, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, sold, lost),
            fed_s(Nat.is_le(unit, level), level, unit, count, b, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, e, t, done, todo, sold, lost)) :
            {G.fill.go(kk, parts(e), t, Some{9n}, Game.North{}, 11n, unit, 2n, _) == fill_of_s(Two.mfill.go(kk, 9n, U32.is_le(M.gap(), lo), unit, Two.mfed(Nat.is_le(unit, level) && Two.can(U32.is_le(M.gap(), lo), b), 9n, level, unit, count, b, n, todo)), lo, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, sold, lost) : G.Fill}
          fillgo_s(kk, Two.mfed(Nat.is_le(unit, level) && Two.can(U32.is_le(M.gap(), lo), b), 9n, level, unit, count, b, n, todo), lo, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, e, t, unit, done, sold, lost)

def capped_s(f_: Two.Fd, +unit: Nat, +lo: U32, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> {G.capped(unit, fill_of_s(f_, lo, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, sold, lost)) == fill_of_s(Two.mcap(unit, f_), lo, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, sold, lost) : G.Fill}:
  match f_:
    case Two.Fd{level, count, b, n, todo}:
      {==}

# The whole feed: the backlog grows by the rate, up to six items go in, the backlog is capped.
def fill_s(+rate: R.Rate, +level: Nat, +b: Two.Pos, +lo: U32, +n: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +done: +List<Nat>, +todo: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {G.fill(G.Feed{Some{9n}, Game.North{}, 11n, 2n, rate}, parts(e), t, level, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{b, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, todo, sold, lost)) ==
     fill_of_s(Two.mfill(9n, U32.is_le(M.gap(), lo), R.num(rate), R.den(rate), level, b, n, todo), lo, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, sold, lost) : G.Fill}:
  +unit = {R.den(rate) : Nat}
  %Equal.sym(G.Fill, G.fill.go(6n, parts(e), t, Some{9n}, Game.North{}, 11n, unit, 2n, fill_of_s(Two.Fd{Nat.add(R.num(rate), level), 0n, b, n, todo}, lo, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, sold, lost)), fill_of_s(Two.mfill.go(6n, 9n, U32.is_le(M.gap(), lo), unit, Two.Fd{Nat.add(R.num(rate), level), 0n, b, n, todo}), lo, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, sold, lost), fillgo_s(6n, Two.Fd{Nat.add(R.num(rate), level), 0n, b, n, todo}, lo, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, e, t, unit, done, sold, lost)) :
    {G.capped(unit, _) == fill_of_s(Two.mfill(9n, U32.is_le(M.gap(), lo), R.num(rate), unit, level, b, n, todo), lo, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, sold, lost) : G.Fill}
  capped_s(Two.mfill.go(6n, 9n, U32.is_le(M.gap(), lo), unit, Two.Fd{Nat.add(R.num(rate), level), 0n, b, n, todo}), unit, lo, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, sold, lost)

# ---- The update loop, in short ----

def mvis(i: Nat, z: Z, +e: Gear, +t: B.Tick, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match i z:
    case 0n Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, +bs, +k1, +k2, +k3, +o1, +o2, +n10, +n11}:
      turn_A(a1, s1, k1, o1, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, e, t, done, rest, sold, lost)
    case 1n Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, +bs, +k1, +k2, +k3, +o1, +o2, +n10, +n11}:
      turn_B(a2, s2, k2, o2, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, e, t, done, rest, sold, lost)
    case 2n Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, +bs, +k1, +k2, +k3, +o1, +o2, +n10, +n11}:
      turn_C(a3, s3, k3, o2, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, e, t, done, rest, sold, lost)
    case 3n Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, +bs, +k1, +k2, +k3, Bl{+b, +lo, +n}, +o2, +n10, +n11}:
      turn_o1(b, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o2, n10, n11, done, rest, sold, lost)
    case 4n Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, +bs, +k1, +k2, +k3, +o1, Bl{+b, +lo, +n}, +n10, +n11}:
      turn_o2(b, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, n10, n11, done, rest, sold, lost)
    case 5n Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, +bs, +k1, +k2, +k3, +o1, +o2, +n10, +n11}:
      St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, 5n <> done, rest, sold, lost}
    case 6n Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, +bs, +k1, +k2, +k3, +o1, +o2, +n10, +n11}:
      St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, 6n <> done, rest, sold, lost}
    case 7n Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, +bs, +k1, +k2, +k3, +o1, +o2, +n10, +n11}:
      St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, 7n <> done, rest, sold, lost}
    case 8n Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, Bl{+b, +lo, +n}, +bs, +k1, +k2, +k3, +o1, +o2, +n10, +n11}:
      turn_l(b, n, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, rest, sold, lost)
    case 9n Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, Bl{+b, +lo, +n}, +k1, +k2, +k3, +o1, +o2, +n10, +n11}:
      turn_s(b, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, rest, sold, lost)
    case 10n Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, +bs, +k1, +k2, +k3, +o1, +o2, +n10, +n11}:
      turn10(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, rest, sold, lost)
    case 11n Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, +bs, +k1, +k2, +k3, +o1, +o2, +n10, +n11}:
      turn11(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, rest, sold, lost)
    case 12n Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, +bs, +k1, +k2, +k3, +o1, +o2, +n10, +n11}:
      St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, 12n <> done, rest, sold, lost}
    case 13n Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, +bs, +k1, +k2, +k3, +o1, +o2, +n10, +n11}:
      St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, 13n <> done, rest, sold, lost}
    case 14n+(+j) Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, +bs, +k1, +k2, +k3, +o1, +o2, +n10, +n11}:
      St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, (14n+j) <> done, rest, sold, True{}}

def mrun(fuel: Nat, +e: Gear, +t: B.Tick, st: St) -> St:
  match fuel:
    case 0n:
      match st:
        case St{z, done, Nil{}, sold, lost}:
          St{z, done, Nil{}, sold, lost}
        case St{z, done, todo, sold, lost}:
          St{z, done, todo, sold, True{}}
    case 1n+k:
      match st:
        case St{z, done, Nil{}, sold, lost}:
          St{z, done, Nil{}, sold, lost}
        case St{z, done, Con{i, rest}, sold, lost}:
          mrun(k, e, t, mvis(i, z, e, t, done, rest, sold, lost))

# The model's update loop on this print is the short loop, for every order and fuel.
def run_eq(fuel: Nat, st: St, +e: Gear, +t: B.Tick) -> {G.run(fuel, parts(e), t, wk(st)) == wk(mrun(fuel, e, t, st)) : G.Work}:
  match fuel:
    case 0n:
      match st:
        case St{z, done, Nil{}, sold, lost}:
          {==}
        case St{z, done, Con{i, rest}, sold, lost}:
          {==}
    case 1n+(+k):
      match st:
        case St{z, +done, Nil{}, +sold, +lost}:
          {==}
        case St{Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, +bs, +k1, +k2, +k3, +o1, +o2, +n10, +n11}, +done, Con{0n, +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(Some{craft(a1, s1, k1)}, Some{oven_at(e, ways_of(0n, nest_a(e)))}, parts(e), t, 0n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, rest, sold, lost)), wk(turn_A(a1, s1, k1, o1, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, e, t, done, rest, sold, lost)), visit0(k1, a1, s1, o1, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, e, t, done, rest, sold, lost)) :
            {G.run(k, parts(e), t, _) == wk(mrun(k, e, t, turn_A(a1, s1, k1, o1, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, e, t, done, rest, sold, lost))) : G.Work}
          run_eq(k, turn_A(a1, s1, k1, o1, a2, a3, fl, s2, s3, fs, bl, bs, k2, k3, o2, n10, n11, e, t, done, rest, sold, lost), e, t)
        case St{Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, +bs, +k1, +k2, +k3, +o1, +o2, +n10, +n11}, +done, Con{1n, +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(Some{craft(a2, s2, k2)}, Some{oven_at(e, ways_of(1n, nest_b(e)))}, parts(e), t, 1n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, rest, sold, lost)), wk(turn_B(a2, s2, k2, o2, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, e, t, done, rest, sold, lost)), visit1(k2, a2, s2, o2, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, e, t, done, rest, sold, lost)) :
            {G.run(k, parts(e), t, _) == wk(mrun(k, e, t, turn_B(a2, s2, k2, o2, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, e, t, done, rest, sold, lost))) : G.Work}
          run_eq(k, turn_B(a2, s2, k2, o2, a1, a3, fl, s1, s3, fs, bl, bs, k1, k3, o1, n10, n11, e, t, done, rest, sold, lost), e, t)
        case St{Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, +bs, +k1, +k2, +k3, +o1, +o2, +n10, +n11}, +done, Con{2n, +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(Some{craft(a3, s3, k3)}, Some{oven_at(e, ways_of(2n, nest_c(e)))}, parts(e), t, 2n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, rest, sold, lost)), wk(turn_C(a3, s3, k3, o2, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, e, t, done, rest, sold, lost)), visit2(k3, a3, s3, o2, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, e, t, done, rest, sold, lost)) :
            {G.run(k, parts(e), t, _) == wk(mrun(k, e, t, turn_C(a3, s3, k3, o2, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, e, t, done, rest, sold, lost))) : G.Work}
          run_eq(k, turn_C(a3, s3, k3, o2, a1, a2, fl, s1, s2, fs, bl, bs, k1, k2, o1, n10, n11, e, t, done, rest, sold, lost), e, t)
        case St{Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, +bs, +k1, +k2, +k3, Bl{+b, +lo, +n}, +o2, +n10, +n11}, +done, Con{3n, +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(Some{G.Belt{load(1n, b), lo, n}}, Some{track(18790482, 12n, False{})}, parts(e), t, 3n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, Bl{b, lo, n}, o2, n10, n11}, done, rest, sold, lost)), wk(turn_o1(b, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o2, n10, n11, done, rest, sold, lost)), visit3(b, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o2, n10, n11, e, t, done, rest, sold, lost)) :
            {G.run(k, parts(e), t, _) == wk(mrun(k, e, t, turn_o1(b, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o2, n10, n11, done, rest, sold, lost))) : G.Work}
          run_eq(k, turn_o1(b, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o2, n10, n11, done, rest, sold, lost), e, t)
        case St{Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, +bs, +k1, +k2, +k3, +o1, Bl{+b, +lo, +n}, +n10, +n11}, +done, Con{4n, +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(Some{G.Belt{load(1n, b), lo, n}}, Some{track(43003360, 13n, False{})}, parts(e), t, 4n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, Bl{b, lo, n}, n10, n11}, done, rest, sold, lost)), wk(turn_o2(b, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, n10, n11, done, rest, sold, lost)), visit4(b, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, n10, n11, e, t, done, rest, sold, lost)) :
            {G.run(k, parts(e), t, _) == wk(mrun(k, e, t, turn_o2(b, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, n10, n11, done, rest, sold, lost))) : G.Work}
          run_eq(k, turn_o2(b, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, n10, n11, done, rest, sold, lost), e, t)
        case St{Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, +bs, +k1, +k2, +k3, +o1, +o2, +n10, +n11}, +done, Con{5n, +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(Some{flip_o(fs)}, Some{G.Gate{B.Over{}, None{}, near_o()}}, parts(e), t, 5n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, rest, sold, lost)), wk(St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, 5n <> done, rest, sold, lost}), visit5(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, t, done, rest, sold, lost)) :
            {G.run(k, parts(e), t, _) == wk(mrun(k, e, t, St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, 5n <> done, rest, sold, lost})) : G.Work}
          run_eq(k, St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, 5n <> done, rest, sold, lost}, e, t)
        case St{Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, +bs, +k1, +k2, +k3, +o1, +o2, +n10, +n11}, +done, Con{6n, +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(Some{flip_s(fl)}, Some{G.Gate{B.Sort{}, Some{2n}, near_s()}}, parts(e), t, 6n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, rest, sold, lost)), wk(St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, 6n <> done, rest, sold, lost}), visit6(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, t, done, rest, sold, lost)) :
            {G.run(k, parts(e), t, _) == wk(mrun(k, e, t, St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, 6n <> done, rest, sold, lost})) : G.Work}
          run_eq(k, St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, 6n <> done, rest, sold, lost}, e, t)
        case St{Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, +bs, +k1, +k2, +k3, +o1, +o2, +n10, +n11}, +done, Con{7n, +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(Some{G.Still{}}, Some{G.Fixed{}}, parts(e), t, 7n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, rest, sold, lost)), wk(St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, 7n <> done, rest, sold, lost}), visit7(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, t, done, rest, sold, lost)) :
            {G.run(k, parts(e), t, _) == wk(mrun(k, e, t, St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, 7n <> done, rest, sold, lost})) : G.Work}
          run_eq(k, St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, 7n <> done, rest, sold, lost}, e, t)
        case St{Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, Bl{+b, +lo, +n}, +bs, +k1, +k2, +k3, +o1, +o2, +n10, +n11}, +done, Con{8n, +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(Some{G.Belt{load(0n, b), lo, n}}, Some{track(43003360, 6n, False{})}, parts(e), t, 8n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{b, lo, n}, bs, k1, k2, k3, o1, o2, n10, n11}, done, rest, sold, lost)), wk(turn_l(b, n, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, rest, sold, lost)), visit8(b, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, e, t, done, rest, sold, lost)) :
            {G.run(k, parts(e), t, _) == wk(mrun(k, e, t, turn_l(b, n, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, rest, sold, lost))) : G.Work}
          run_eq(k, turn_l(b, n, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, done, rest, sold, lost), e, t)
        case St{Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, Bl{+b, +lo, +n}, +k1, +k2, +k3, +o1, +o2, +n10, +n11}, +done, Con{9n, +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(Some{G.Belt{load(2n, b), lo, n}}, Some{track(43003360, 5n, False{})}, parts(e), t, 9n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{b, lo, n}, k1, k2, k3, o1, o2, n10, n11}, done, rest, sold, lost)), wk(turn_s(b, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, rest, sold, lost)), visit9(b, lo, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, e, t, done, rest, sold, lost)) :
            {G.run(k, parts(e), t, _) == wk(mrun(k, e, t, turn_s(b, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, rest, sold, lost))) : G.Work}
          run_eq(k, turn_s(b, n, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, done, rest, sold, lost), e, t)
        case St{Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, +bs, +k1, +k2, +k3, +o1, +o2, +n10, +n11}, +done, Con{10n, +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(Some{bare(n10)}, Some{track(18790482, 8n, True{})}, parts(e), t, 10n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, rest, sold, lost)), wk(turn10(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, rest, sold, lost)), visit10(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, t, done, rest, sold, lost)) :
            {G.run(k, parts(e), t, _) == wk(mrun(k, e, t, turn10(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, rest, sold, lost))) : G.Work}
          run_eq(k, turn10(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, rest, sold, lost), e, t)
        case St{Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, +bs, +k1, +k2, +k3, +o1, +o2, +n10, +n11}, +done, Con{11n, +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(Some{bare(n11)}, Some{track(18790482, 9n, True{})}, parts(e), t, 11n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, rest, sold, lost)), wk(turn11(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, rest, sold, lost)), visit11(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, t, done, rest, sold, lost)) :
            {G.run(k, parts(e), t, _) == wk(mrun(k, e, t, turn11(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, rest, sold, lost))) : G.Work}
          run_eq(k, turn11(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, done, rest, sold, lost), e, t)
        case St{Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, +bs, +k1, +k2, +k3, +o1, +o2, +n10, +n11}, +done, Con{12n, +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(Some{G.Still{}}, Some{G.Sink{1n}}, parts(e), t, 12n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, rest, sold, lost)), wk(St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, 12n <> done, rest, sold, lost}), visit12(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, t, done, rest, sold, lost)) :
            {G.run(k, parts(e), t, _) == wk(mrun(k, e, t, St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, 12n <> done, rest, sold, lost})) : G.Work}
          run_eq(k, St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, 12n <> done, rest, sold, lost}, e, t)
        case St{Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, +bs, +k1, +k2, +k3, +o1, +o2, +n10, +n11}, +done, Con{13n, +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(Some{G.Still{}}, Some{G.Sink{1n}}, parts(e), t, 13n, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, rest, sold, lost)), wk(St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, 13n <> done, rest, sold, lost}), visit13(a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, t, done, rest, sold, lost)) :
            {G.run(k, parts(e), t, _) == wk(mrun(k, e, t, St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, 13n <> done, rest, sold, lost})) : G.Work}
          run_eq(k, St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, 13n <> done, rest, sold, lost}, e, t)
        case St{Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, +bl, +bs, +k1, +k2, +k3, +o1, +o2, +n10, +n11}, +done, Con{14n+(+j), +rest}, +sold, +lost}:
          %Equal.sym(G.Work, G.visit(None{}, None{}, parts(e), t, (14n+j), work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, done, rest, sold, lost)), wk(St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, (14n+j) <> done, rest, sold, True{}}), visit14(j, a1, a2, a3, fl, s1, s2, s3, fs, bl, bs, k1, k2, k3, o1, o2, n10, n11, e, t, done, rest, sold, lost)) :
            {G.run(k, parts(e), t, _) == wk(mrun(k, e, t, St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, (14n+j) <> done, rest, sold, True{}})) : G.Work}
          run_eq(k, St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, (14n+j) <> done, rest, sold, True{}}, e, t)

# ---- One tick, in short ----

# The short cells, the update order, the two backlogs, the clock, whether power is on yet, and the fault flag.
type U is Data:
  U{z: Z, order: +List<Nat>, v1: Nat, v2: Nat, clock: Nat, warm: Bool, fault: Bool}

def state(u: U) -> G.State:
  match u:
    case U{z, order, v1, v2, clock, warm, fault}:
      G.State{cells(z), order, [v1, v2], clock, warm, fault}

# A tick's result: the new state and the blast compound sold.
type Tk is Data:
  Tk{u: U, sold: Nat}

def fault_of(u: U) -> Bool:
  match u:
    case U{z, order, v1, v2, clock, warm, fault}:
      fault

def after_of(k: Tk) -> G.After:
  match k:
    case Tk{+u, sold}:
      G.After{state(u), M.deliver(fault_of(u), sold)}

def mt3(st: St, lv1: Nat, lv2: Nat, now: Nat, fault: Bool) -> Tk:
  match st:
    case St{z, done, todo, sold, lost}:
      Tk{U{z, List.reverse.go(&2, Nat, done, todo), lv1, lv2, now, True{}, fault || lost}, sold}

def mt2(f2: Two.Fd, +ls: U32, lv1: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, now: Nat, fault: Bool) -> Tk:
  match f2:
    case Two.Fd{level, count, bb2, ns, todo}:
      mt3(mrun(56n, e, t, St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{bb2, ls, ns}, k1, k2, k3, o1, o2, n10, n11}, Nil{}, todo, 0n, False{}}), lv1, level, now, fault)

def mt2of(+lv1: Nat, +bs: Bl, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +r2: R.Rate, v2: Nat, todo: +List<Nat>, now: Nat, fault: Bool) -> Tk:
  match bs:
    case Bl{bb2, +ls, ns}:
      mt2(Two.mfill(9n, U32.is_le(M.gap(), ls), R.num(r2), R.den(r2), v2, bb2, ns, todo), ls, lv1, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, e, t, now, fault)

def mt1(f1: Two.Fd, +ll: U32, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +r2: R.Rate, v2: Nat, now: Nat, fault: Bool) -> Tk:
  match f1:
    case Two.Fd{level, count, bb, nl, todo}:
      mt2of(level, bs, a1, a2, a3, fl, s1, s2, s3, fs, Bl{bb, ll, nl}, k1, k2, k3, o1, o2, n10, n11, e, t, r2, v2, todo, now, fault)

def mtick(+e: Gear, +r1: R.Rate, +r2: R.Rate, u: U) -> Tk:
  match u:
    case U{Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, Bl{bb, +ll, nl}, +bs, +k1, +k2, +k3, +o1, +o2, +n10, +n11}, order, v1, v2, +clock, warm, fault}:
      mt1(Two.mfill(8n, U32.is_le(M.gap(), ll), R.num(r1), R.den(r1), v1, bb, nl, order), ll, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, e, B.tick_of(B.later(clock), warm), r2, v2, B.later(clock), fault)

def tick3(st: St, +lv1: Nat, +lv2: Nat, +now: Nat, +fault: Bool) ->
    {G.close(G.Pour{[lv1, lv2], wk(st)}, now, fault) == after_of(mt3(st, lv1, lv2, now, fault)) : G.After}:
  match st:
    case St{+z, +done, +todo, +sold, +lost}:
      %Equal.sym(Bool, lost || False{}, lost, Two.or_false(lost)) :
        {G.finish(fault || _, cells(z), List.reverse.go(&2, Nat, done, todo), [lv1, lv2], now, sold) ==
         after_of(Tk{U{z, List.reverse.go(&2, Nat, done, todo), lv1, lv2, now, True{}, fault || lost}, sold}) : G.After}
      {==}

def tick2(f2: Two.Fd, +ls: U32, +lv1: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +now: Nat, +fault: Bool, +wold: G.Work) ->
    {G.close(G.ran(parts(e), t, G.absorb(fill_of_s(f2, ls, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, Nil{}, 0n, False{}), G.Pour{[lv1], wold})), now, fault) ==
     after_of(mt2(f2, ls, lv1, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, e, t, now, fault)) : G.After}:
  match f2:
    case Two.Fd{+level, +count, +bb2, +ns, +todo}:
      %Equal.sym(G.Work, G.run(56n, parts(e), t, wk(St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{bb2, ls, ns}, k1, k2, k3, o1, o2, n10, n11}, Nil{}, todo, 0n, False{}})), wk(mrun(56n, e, t, St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{bb2, ls, ns}, k1, k2, k3, o1, o2, n10, n11}, Nil{}, todo, 0n, False{}})), run_eq(56n, St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{bb2, ls, ns}, k1, k2, k3, o1, o2, n10, n11}, Nil{}, todo, 0n, False{}}, e, t)) :
        {G.close(G.Pour{[lv1, level], _}, now, fault) == after_of(mt3(mrun(56n, e, t, St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{bb2, ls, ns}, k1, k2, k3, o1, o2, n10, n11}, Nil{}, todo, 0n, False{}}), lv1, level, now, fault)) : G.After}
      tick3(mrun(56n, e, t, St{Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{bb2, ls, ns}, k1, k2, k3, o1, o2, n10, n11}, Nil{}, todo, 0n, False{}}), lv1, level, now, fault)

def tick2of(bs: Bl, +level: Nat, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bl: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +r2: R.Rate, +v2: Nat, +todo: +List<Nat>, +now: Nat, +fault: Bool) ->
    {G.close(G.ran(parts(e), t, G.absorb(G.fill(G.Feed{Some{9n}, Game.North{}, 11n, 2n, r2}, parts(e), t, v2, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, Nil{}, todo, 0n, False{})), G.Pour{[level], work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, bs, k1, k2, k3, o1, o2, n10, n11}, Nil{}, todo, 0n, False{})})), now, fault) ==
     after_of(mt2of(level, bs, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, e, t, r2, v2, todo, now, fault)) : G.After}:
  match bs:
    case Bl{+bb2, +ls, +ns}:
      %Equal.sym(G.Fill, G.fill(G.Feed{Some{9n}, Game.North{}, 11n, 2n, r2}, parts(e), t, v2, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{bb2, ls, ns}, k1, k2, k3, o1, o2, n10, n11}, Nil{}, todo, 0n, False{})), fill_of_s(Two.mfill(9n, U32.is_le(M.gap(), ls), R.num(r2), R.den(r2), v2, bb2, ns, todo), ls, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, Nil{}, 0n, False{}), fill_s(r2, v2, bb2, ls, ns, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, e, t, Nil{}, todo, 0n, False{})) :
        {G.close(G.ran(parts(e), t, G.absorb(_, G.Pour{[level], work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{bb2, ls, ns}, k1, k2, k3, o1, o2, n10, n11}, Nil{}, todo, 0n, False{})})), now, fault) ==
         after_of(mt2(Two.mfill(9n, U32.is_le(M.gap(), ls), R.num(r2), R.den(r2), v2, bb2, ns, todo), ls, level, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, e, t, now, fault)) : G.After}
      tick2(Two.mfill(9n, U32.is_le(M.gap(), ls), R.num(r2), R.den(r2), v2, bb2, ns, todo), ls, level, a1, a2, a3, fl, s1, s2, s3, fs, bl, k1, k2, k3, o1, o2, n10, n11, e, t, now, fault, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, bl, Bl{bb2, ls, ns}, k1, k2, k3, o1, o2, n10, n11}, Nil{}, todo, 0n, False{}))

def tick1(f1: Two.Fd, +ll: U32, +a1: Nat, +a2: Nat, +a3: Nat, +fl: Bool, +s1: Nat, +s2: Nat, +s3: Nat, +fs: Bool, +bs: Bl, +k1: Kl, +k2: Kl, +k3: Kl, +o1: Bl, +o2: Bl, +n10: Nat, +n11: Nat, +e: Gear, +t: B.Tick, +r2: R.Rate, +v2: Nat, +now: Nat, +fault: Bool, +wold: G.Work) ->
    {G.close(G.ran(parts(e), t, G.pour([G.Feed{Some{9n}, Game.North{}, 11n, 2n, r2}], parts(e), t, [v2],
       G.absorb(fill_of_l(f1, ll, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, Nil{}, 0n, False{}), G.Pour{Nil{}, wold}))), now, fault) ==
     after_of(mt1(f1, ll, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, e, t, r2, v2, now, fault)) : G.After}:
  match f1:
    case Two.Fd{+level, +count, +bb, +nl, +todo}:
      tick2of(bs, level, a1, a2, a3, fl, s1, s2, s3, fs, Bl{bb, ll, nl}, k1, k2, k3, o1, o2, n10, n11, e, t, r2, v2, todo, now, fault)

# One tick of the model on this print is one tick of the short machine.
def tick_eq(u: U, +e: Gear, +r1: R.Rate, +r2: R.Rate) -> {G.tick(G.Plant{parts(e), feeds2(r1, r2), 0n}, state(u)) == after_of(mtick(e, r1, r2, u)) : G.After}:
  match u:
    case U{Z{Pot{+a1, +a2, +a3, +fl}, Pot{+s1, +s2, +s3, +fs}, Bl{+bb, +ll, +nl}, +bs, +k1, +k2, +k3, +o1, +o2, +n10, +n11}, +order, +v1, +v2, +clock, +warm, +fault}:
      +now = {B.later(clock) : Nat}
      +t = {B.tick_of(now, warm) : B.Tick}
      %Equal.sym(G.Fill, G.fill(G.Feed{Some{8n}, Game.North{}, 10n, 0n, r1}, parts(e), t, v1, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{bb, ll, nl}, bs, k1, k2, k3, o1, o2, n10, n11}, Nil{}, order, 0n, False{})), fill_of_l(Two.mfill(8n, U32.is_le(M.gap(), ll), R.num(r1), R.den(r1), v1, bb, nl, order), ll, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, Nil{}, 0n, False{}), fill_l(r1, v1, bb, ll, nl, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, e, t, Nil{}, order, 0n, False{})) :
        {G.close(G.ran(parts(e), t, G.pour([G.Feed{Some{9n}, Game.North{}, 11n, 2n, r2}], parts(e), t, [v2], G.absorb(_, G.Pour{Nil{}, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{bb, ll, nl}, bs, k1, k2, k3, o1, o2, n10, n11}, Nil{}, order, 0n, False{})}))), now, fault) ==
         after_of(mt1(Two.mfill(8n, U32.is_le(M.gap(), ll), R.num(r1), R.den(r1), v1, bb, nl, order), ll, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, e, t, r2, v2, now, fault)) : G.After}
      tick1(Two.mfill(8n, U32.is_le(M.gap(), ll), R.num(r1), R.den(r1), v1, bb, nl, order), ll, a1, a2, a3, fl, s1, s2, s3, fs, bs, k1, k2, k3, o1, o2, n10, n11, e, t, r2, v2, now, fault, work(Z{Pot{a1, a2, a3, fl}, Pot{s1, s2, s3, fs}, Bl{bb, ll, nl}, bs, k1, k2, k3, o1, o2, n10, n11}, Nil{}, order, 0n, False{}))

# ---- The short machine and the model, side by side ----

type Env is Data:
  Env{e: Gear, r1: R.Rate, r2: R.Rate}

type Run is Data:
  Run{v: Env, u: U}

def u_of(k: Tk) -> U:
  match k:
    case Tk{u, sold}:
      u

def mreport(x: Run) -> Tk:
  match x:
    case Run{Env{+e, +r1, +r2}, +u}:
      mtick(e, r1, r2, u)

def mstep(x: Run) -> Run:
  match x:
    case Run{Env{+e, +r1, +r2}, +u}:
      Run{Env{e, r1, r2}, u_of(mtick(e, r1, r2, u))}

def msold(k: Tk) -> Nat:
  match k:
    case Tk{u, sold}:
      M.deliver(fault_of(u), sold)

# The model's state for a state of the short machine.
def emb(x: Run) -> G.Live:
  match x:
    case Run{Env{e, r1, r2}, u}:
      G.Live{G.Plant{parts(e), feeds2(r1, r2), 0n}, state(u)}

def after_tk(k: Tk, +m: G.Plant) -> {G.after(m, after_of(k)) == G.Live{m, state(u_of(k))} : G.Live}:
  match k:
    case Tk{u, sold}:
      {==}

# A step of the model is a step of the short machine.
def step_eq(+x: Run) -> {G.step(emb(x)) == emb(mstep(x)) : G.Live}:
  match x:
    case Run{Env{+e, +r1, +r2}, +u}:
      %Equal.sym(G.After, G.tick(G.Plant{parts(e), feeds2(r1, r2), 0n}, state(u)), after_of(mtick(e, r1, r2, u)), tick_eq(u, e, r1, r2)) :
        {G.after(G.Plant{parts(e), feeds2(r1, r2), 0n}, _) == G.Live{G.Plant{parts(e), feeds2(r1, r2), 0n}, state(u_of(mtick(e, r1, r2, u)))} : G.Live}
      after_tk(mtick(e, r1, r2, u), G.Plant{parts(e), feeds2(r1, r2), 0n})

def glass_of(k: Tk) -> {G.report_of(after_of(k)) == msold(k) : Nat}:
  match k:
    case Tk{+u, sold}:
      {==}

def glass_eq(x: Run) -> {G.report(emb(x)) == msold(mreport(x)) : Nat}:
  match x:
    case Run{Env{+e, +r1, +r2}, +u}:
      %Equal.sym(G.After, G.tick(G.Plant{parts(e), feeds2(r1, r2), 0n}, state(u)), after_of(mtick(e, r1, r2, u)), tick_eq(u, e, r1, r2)) :
        {G.report_of(_) == msold(mtick(e, r1, r2, u)) : Nat}
      glass_of(mtick(e, r1, r2, u))

def kl0() -> Kl:
  Kl{0n, 0, 0n}

def bl0() -> Bl:
  Bl{Two.P0{}, M.one(), 0n}

def pot0() -> Pot:
  Pot{0n, 0n, 0n, False{}}

def u0() -> U:
  U{Z{pot0(), pot0(), bl0(), bl0(), kl0(), kl0(), kl0(), bl0(), bl0(), 0n, 0n}, [0n, 1n, 2n, 3n, 4n, 8n, 9n, 10n, 11n, 12n, 13n], 0n, 0n, 0n, False{}, False{}}

def run0(+t: M.Timing, +l: B.Luck, c: R.Rate, s: R.Rate) -> Run:
  Run{Env{gear(t, l), R.per_tick(c), R.per_tick(s)}, u0()}

def started(l: B.Luck, +c: R.Rate, +s: R.Rate) ->
    {G.start(Rs.blast_compound(), G.site(three_fed(c, s)), l, Bool.not(G.placed(three_fed(c, s))) || G.dock_short(G.site(three_fed(c, s)), l)) == state(u0()) : G.State}:
  match l:
    case B.Luck{o, u}:
      {==}

# The model's start state for this print, for every timing, luck and supply.
def init_eq(+t: M.Timing, +l: B.Luck, +c: R.Rate, +s: R.Rate) -> {G.init(G.Job{Rs.blast_compound(), three_fed(c, s), t, l}) == emb(run0(t, l, c, s)) : G.Live}:
  %Equal.sym(G.Plant, G.compile(G.Job{Rs.blast_compound(), three_fed(c, s), t, l}), G.Plant{parts(gear(t, l)), feeds2(R.per_tick(c), R.per_tick(s)), 0n}, compiled(t, l, c, s)) :
    {G.Live{_, G.start(Rs.blast_compound(), G.site(three_fed(c, s)), l, Bool.not(G.placed(three_fed(c, s))) || G.dock_short(G.site(three_fed(c, s)), l))} == emb(run0(t, l, c, s)) : G.Live}
  %Equal.sym(G.State, G.start(Rs.blast_compound(), G.site(three_fed(c, s)), l, Bool.not(G.placed(three_fed(c, s))) || G.dock_short(G.site(three_fed(c, s)), l)), state(u0()), started(l, c, s)) :
    {G.Live{G.Plant{parts(gear(t, l)), feeds2(R.per_tick(c), R.per_tick(s)), 0n}, _} == emb(run0(t, l, c, s)) : G.Live}
  {==}
