import Base
import ./Game.bend as Game
import ./Arith.bend as A
import ./Place.bend as Pl
import ./FloorTight.bend as F
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Blocks.bend as B
import ./Timing.bend as T
import ./Law.bend as L
import ./Handover.bend as H
import ./PortFacts.bend as O
import ./Final.bend as Fin
import ./Service.bend as Service
import ./Supply.bend as Supply
import ./Yield.bend as Y

# A limit on the area of a print that grows by 4 + 1/14 + 4/9 tiles a smelter.
#
# A smelter counts if it has power, coal or sand can reach it from an inlet and
# its silicon can reach an outlet. Two forests say so: how the raw items reach
# each block, and how silicon leaves it. A block is a mover if it is neither a
# smelter, a node nor a mass driver. Every counted smelter hangs on one mover
# for its raw items (weight 3) and on one for its silicon (weight 1), and a
# mover carries at most 9 for each of its tiles: it needs a side for its own
# way in and one for its own way out. So 4 u <= 9 * (tiles of movers).

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- Tests and sums over the places of a list ----

def Here(-all: +List<B.Tile>, -i: Nat, -t: B.Tile) -> Data:
  {O.at(all, i) == Some{t} : Maybe<&2, B.Tile>}

# e: whatever the test looks at besides.
def each(~E: Data, ~f: @+e:E -> @+i:Nat -> @+t:B.Tile -> Bool, +e: E, ts: +List<B.Tile>, +k: Nat) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      f(e, k, t) && each(~E, ~f, e, r, 1n+k)

def some(~E: Data, ~f: @+e:E -> @+i:Nat -> @+t:B.Tile -> Bool, +e: E, ts: +List<B.Tile>, +k: Nat) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case Con{t, r}:
      f(e, k, t) || some(~E, ~f, e, r, 1n+k)

def sum(~E: Data, ~f: @+e:E -> @+i:Nat -> @+t:B.Tile -> Nat, +e: E, ts: +List<B.Tile>, +k: Nat) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(f(e, k, t), sum(~E, ~f, e, r, 1n+k))

def is_none(m: Maybe<&2, B.Tile>) -> Type:
  match m:
    case None{}:
      Unit
    case Some{t}:
      Empty

def none_some(-t: B.Tile, e: {None{} == Some{t} : Maybe<&2, B.Tile>}) -> Empty:
  %e : is_none(_)
  Unit{}

def tile_or(m: Maybe<&2, B.Tile>, t: B.Tile) -> B.Tile:
  match m:
    case None{}:
      t
    case Some{u}:
      u

def some_is(-t: B.Tile, -u: B.Tile, e: {Some{t} == Some{u} : Maybe<&2, B.Tile>}) -> {t == u : B.Tile}:
  Equal.cong(Maybe<&2, B.Tile>, B.Tile, m => tile_or(m, t), Some{t}, Some{u}, e)

def each_get(~E: Data, ~f: @+e:E -> @+i:Nat -> @+t:B.Tile -> Bool, +e: E, ts: +List<B.Tile>, +k: Nat, i: Nat, +t: B.Tile, h: Here(ts, i, t),
    y: Yes(each(~E, ~f, e, ts, k))) -> Yes(f(e, Nat.add(i, k), t)):
  match ts i:
    case Nil{} i:
      Empty.absurd(Yes(f(e, Nat.add(i, k), t)), none_some(t, h))
    case Con{+u, +r} 0n:
      %some_is(u, t, h) : Yes(f(e, k, _))
      Pl.and_l(f(e, k, u), each(~E, ~f, e, r, 1n+k), y)
    case Con{+u, +r} 1n++p:
      %A.add_succ(p, k) : Yes(f(e, _, t))
      each_get(~E, ~f, e, r, 1n+k, p, t, h, Pl.and_r(f(e, k, u), each(~E, ~f, e, r, 1n+k), y))

def each_at(~E: Data, ~f: @+e:E -> @+i:Nat -> @+t:B.Tile -> Bool, +e: E, +all: +List<B.Tile>, +i: Nat, +t: B.Tile, h: Here(all, i, t),
    y: Yes(each(~E, ~f, e, all, 0n))) -> Yes(f(e, i, t)):
  %A.add_zero(i) : Yes(f(e, _, t))
  each_get(~E, ~f, e, all, 0n, i, t, h, y)

def some_get(~E: Data, ~f: @+e:E -> @+i:Nat -> @+t:B.Tile -> Bool, +e: E, ts: +List<B.Tile>, +k: Nat, i: Nat, +t: B.Tile, h: Here(ts, i, t),
    y: Yes(f(e, Nat.add(i, k), t))) -> Yes(some(~E, ~f, e, ts, k)):
  match ts i:
    case Nil{} i:
      Empty.absurd(Yes(False{}), none_some(t, h))
    case Con{+u, +r} 0n:
      O.or_l(f(e, k, u), some(~E, ~f, e, r, 1n+k), (%Equal.sym(B.Tile, u, t, some_is(u, t, h)) : Yes(f(e, k, _))
        y))
    case Con{+u, +r} 1n++p:
      O.or_r(f(e, k, u), some(~E, ~f, e, r, 1n+k), some_get(~E, ~f, e, r, 1n+k, p, t, h,
        (%Equal.sym(Nat, Nat.add(p, 1n+k), 1n+Nat.add(p, k), A.add_succ(p, k)) : Yes(f(e, _, t))
         y)))

def some_at(~E: Data, ~f: @+e:E -> @+i:Nat -> @+t:B.Tile -> Bool, +e: E, +all: +List<B.Tile>, +i: Nat, +t: B.Tile, h: Here(all, i, t),
    y: Yes(f(e, i, t))) -> Yes(some(~E, ~f, e, all, 0n)):
  some_get(~E, ~f, e, all, 0n, i, t, h, (%Equal.sym(Nat, Nat.add(i, 0n), i, A.add_zero(i)) : Yes(f(e, _, t))
    y))

# The place that passes a test.
def Found(~E: Data, ~f: @+e:E -> @+i:Nat -> @+t:B.Tile -> Bool, -e: E, -all: +List<B.Tile>) -> Type:
  &i:Nat -> &t:B.Tile -> Here(all, i, t) & Yes(f(e, i, t))

def some_or(~E: Data, ~f: @+e:E -> @+i:Nat -> @+t:B.Tile -> Bool, -e: E, -all: +List<B.Tile>, +k: Nat, +t: B.Tile, -b: Bool, h: Here(all, k, t),
    y: Yes(f(e, k, t)) | Yes(b), more: Yes(b) -> Found(~E, ~f, e, all)) -> Found(~E, ~f, e, all):
  match y:
    case Inl{z}:
      (k, (t, (h, z)))
    case Inr{z}:
      more(z)

def some_e(~E: Data, ~f: @+e:E -> @+i:Nat -> @+t:B.Tile -> Bool, +e: E, +all: +List<B.Tile>, ts: +List<B.Tile>, +k: Nat, +s: {O.from(all, k) == ts : +List<B.Tile>},
    y: Yes(some(~E, ~f, e, ts, k))) -> Found(~E, ~f, e, all):
  match ts:
    case Nil{}:
      Empty.absurd(Found(~E, ~f, e, all), A.false_true(y))
    case Con{+t, +r}:
      some_or(~E, ~f, e, all, k, t, some(~E, ~f, e, r, 1n+k), O.here(all, k, t, r, s),
        O.or_e(f(e, k, t), some(~E, ~f, e, r, 1n+k), y), z => some_e(~E, ~f, e, all, r, 1n+k, O.next(all, k, t, r, s), z))

# ---- What a block does with its sides ----

# Beam: a bridge with a link. End: one without. Load, Haul, Drop: plastanium
# conveyors. Open: everything that takes and gives on every side.
type Role is Data:
  Belt{}
  Oven{}
  Open{}
  Beam{}
  End{}
  Load{}
  Haul{}
  Drop{}
  Sink{}
  Dead{}

def kind_dock(d: B.Dock) -> Role:
  match d:
    case B.Loads{}:
      Load{}
    case B.Hauls{}:
      Haul{}
    case B.Unloads{}:
      Drop{}

def kind_link(w: Maybe<&2, B.Way>) -> Role:
  match w:
    case Some{x}:
      Beam{}
    case None{}:
      End{}

def role(b: B.Block, d: B.Dock, w: Maybe<&2, B.Way>) -> Role:
  match b:
    case B.Smelter{}:
      Oven{}
    case B.Node{}:
      Dead{}
    case B.Conveyor{}:
      Belt{}
    case B.Titanium{}:
      Belt{}
    case B.Armored{}:
      Belt{}
    case B.Plastanium{}:
      kind_dock(d)
    case B.Junction{}:
      Open{}
    case B.Bridge{}:
      kind_link(w)
    case B.Phase{}:
      kind_link(w)
    case B.Sorter{}:
      Open{}
    case B.Inverted{}:
      Open{}
    case B.Router{}:
      Open{}
    case B.Distributor{}:
      Open{}
    case B.Overflow{}:
      Open{}
    case B.Underflow{}:
      Open{}
    case B.Unloader{}:
      Open{}
    case B.Driver{}:
      Dead{}
    case B.Void{}:
      Sink{}

def is_oven(k: Role) -> Bool:
  match k:
    case Oven{}:
      True{}
    case o:
      False{}

def is_open(k: Role) -> Bool:
  match k:
    case Open{}:
      True{}
    case o:
      False{}

def is_unl(b: B.Block) -> Bool:
  match b:
    case B.Unloader{}:
      True{}
    case o:
      False{}

# The site: its blocks, and what each plastanium conveyor does.
type Site is Data:
  Site{all: +List<B.Tile>, ds: +List<B.Dock>}

def all_of(m: Site) -> +List<B.Tile>:
  match m:
    case Site{all, ds}:
      all

def link(m: Site, p: B.Tile) -> Maybe<&2, B.Way>:
  match m:
    case Site{all, ds}:
      B.link_way(all, p)

def kd(m: Site, +i: Nat, +p: B.Tile) -> Role:
  match m:
    case Site{+all, ds}:
      role(B.block_of(p), B.dock_at(ds, Some{i}), B.link_way(all, p))

def open_at(m: Site, +i: Nat) -> B.Sides:
  match m:
    case Site{+all, ds}:
      B.open_sides(all, i)

# Whether a block may hand something out on its side d. r: its rotation, unl:
# whether an unloader stands there.
def gives(k: Role, +d: Game.Rot, r: Game.Rot, o: B.Sides, unl: Bool) -> Bool:
  match k:
    case Belt{}:
      P.same_rot(r, d)
    case Oven{}:
      True{}
    case Open{}:
      True{}
    case Beam{}:
      False{}
    case End{}:
      B.bit(o, d)
    case Load{}:
      P.same_rot(r, d)
    case Haul{}:
      unl || P.same_rot(r, d)
    case Drop{}:
      True{}
    case Sink{}:
      False{}
    case Dead{}:
      False{}

# Whether a block may take something that moves in direction d.
def takes(k: Role, d: Game.Rot, r: Game.Rot) -> Bool:
  match k:
    case Belt{}:
      Bool.not(P.same_rot(r, B.back(d)))
    case Oven{}:
      True{}
    case Open{}:
      True{}
    case Beam{}:
      True{}
    case End{}:
      False{}
    case Load{}:
      True{}
    case Haul{}:
      False{}
    case Drop{}:
      False{}
    case Sink{}:
      True{}
    case Dead{}:
      False{}

def is_tray(k: Role) -> Bool:
  match k:
    case Load{}:
      True{}
    case Haul{}:
      True{}
    case o:
      False{}

# A plastanium conveyor pushes its stack ahead.
def shoves(k: Role, d: Game.Rot, r: Game.Rot) -> Bool:
  is_tray(k) && P.same_rot(r, d)

def aside(m: Maybe<&2, Game.Rot>, +kp: Role, +rp: Game.Rot, o: B.Sides, kq: Role, rq: Game.Rot, unl: Bool) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{+d}:
      (gives(kp, d, rp, o, unl) && takes(kq, d, rq)) || shoves(kp, d, rp)

def beamed(w: Maybe<&2, B.Way>, j: Nat) -> Bool:
  match w:
    case None{}:
      False{}
    case Some{B.Way{k, d}}:
      Nat.is_eq(k, j)

# Whether block i, the tile p, may ever hand something to block j, the tile q.
def hands(+m: Site, +i: Nat, +p: B.Tile, +j: Nat, +q: B.Tile) -> Bool:
  aside(B.touching(p, q), kd(m, i, p), B.rot_of(p), open_at(m, i), kd(m, j, q), B.rot_of(q), is_unl(B.block_of(q))) ||
    beamed(link(m, p), j)

# The steps of the two forests, from a block to one that comes later. up:
# raw items, handed from i to j. Otherwise silicon, handed from j to i. A
# smelter hands no raw items to a smelter, and takes no silicon (the stack a
# plastanium conveyor pushes is not looked at).
def edge(up: Bool, +m: Site, +i: Nat, +p: B.Tile, +j: Nat, +q: B.Tile) -> Bool:
  match up:
    case True{}:
      hands(m, i, p, j, q) && Bool.not(is_oven(kd(m, i, p)) && is_oven(kd(m, j, q)))
    case False{}:
      hands(m, j, q, i, p) && (Bool.not(is_oven(kd(m, i, p))) || is_tray(kd(m, j, q)))

# ---- Ranks: how far a block is from the start of its forest ----

# 0: not reached.
def rank_or(m: Maybe<&2, Nat>) -> Nat:
  match m:
    case None{}:
      0n
    case Some{x}:
      x

def rk(xs: +List<Nat>, i: Nat) -> Nat:
  rank_or(List.get(&2, Nat, xs, i))

def pos(n: Nat) -> Bool:
  match n:
    case 0n:
      False{}
    case 1n+p:
      True{}

def is_belt(k: Role) -> Bool:
  match k:
    case Belt{}:
      True{}
    case o:
      False{}

# Blocks outside the print, and belts, start with rank 1.
def seed(+m: Site, +n: Nat, +i: Nat, +p: B.Tile) -> Bool:
  Nat.is_le(n, i) || is_belt(kd(m, i, p))

# A search under way. up: which forest. n: the number of blocks of the print.
# c: the next rank.
type Hunt is Data:
  Hunt{up: Bool, m: Site, n: Nat, xs: +List<Nat>, c: Nat}

# Block i, of a rank from 1 to below c, leads to j.
type Goal is Data:
  Goal{up: Bool, m: Site, xs: +List<Nat>, c: Nat, j: Nat, q: B.Tile}

def leads(+g: Goal, +i: Nat, +p: B.Tile) -> Bool:
  match g:
    case Goal{up, m, +xs, c, j, q}:
      (pos(rk(xs, i)) && Nat.is_lt(rk(xs, i), c)) && edge(up, m, i, p, j, q)

def led(+all: +List<B.Tile>, +g: Goal) -> Bool:
  some(~Goal, ~leads, g, all, 0n)

def led_to(h: Hunt, +j: Nat, +q: B.Tile) -> Bool:
  match h:
    case Hunt{up, +m, n, xs, c}:
      led(all_of(m), Goal{up, m, xs, c, j, q})

def xs_of(h: Hunt) -> +List<Nat>:
  match h:
    case Hunt{up, m, n, xs, c}:
      xs

def new_rank(old: Nat, yes: Bool, c: Nat) -> Nat:
  match old:
    case 0n:
      match yes:
        case True{}:
          c
        case False{}:
          0n
    case 1n+p:
      1n+p

def c_of(h: Hunt) -> Nat:
  match h:
    case Hunt{up, m, n, xs, c}:
      c

def turn(ts: +List<B.Tile>, +k: Nat, +h: Hunt) -> +List<Nat>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{+q, r}:
      new_rank(rk(xs_of(h), k), led_to(h, k, q), c_of(h)) <> turn(r, 1n+k, h)

# Nothing more to reach.
def still(+h: Hunt, +j: Nat, +q: B.Tile) -> Bool:
  Bool.not(led_to(h, j, q)) || pos(rk(xs_of(h), j))

def stop(+h: Hunt, +all: +List<B.Tile>) -> Bool:
  each(~Hunt, ~still, h, all, 0n)

def after(+h: Hunt, +all: +List<B.Tile>) -> Hunt:
  match h:
    case Hunt{+up, +m, +n, +xs, +c}:
      Hunt{up, m, n, turn(all, 0n, Hunt{up, m, n, xs, c}), 1n+c}

def hunt(fuel: Nat, done: Bool, +h: Hunt, +all: +List<B.Tile>) -> +List<Nat>:
  match fuel done:
    case 0n _:
      xs_of(h)
    case 1n+f True{}:
      xs_of(h)
    case 1n+f False{}:
      +g = after(h, all)
      hunt(f, stop(g, all), g, all)

def begin(ts: +List<B.Tile>, +k: Nat, +m: Site, +n: Nat) -> +List<Nat>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{p, r}:
      O.bit(seed(m, n, k, p)) <> begin(r, 1n+k, m, n)

def first(up: Bool, +m: Site, +n: Nat) -> Hunt:
  Hunt{up, m, n, begin(all_of(m), 0n, m, n), 2n}

# n: the number of blocks of the print.
def ranks(+up: Bool, +m: Site, +n: Nat) -> +List<Nat>:
  +all = all_of(m)
  +h = first(up, m, n)
  hunt(B.tlen(all), stop(h, all), h, all)

# ---- The marks for Handover ----

def mark(raw: Bool, +out: Bool) -> H.Mark:
  +r = raw
  +k = {H.Kinds{r, r, True{}, Bool.not(out)} : H.Kinds}
  H.Mark{k, k, k, k}

def marks_go(ts: +List<B.Tile>, +k: Nat, +rs: +List<Nat>, +ls: +List<Nat>) -> +List<H.Mark>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      mark(pos(rk(rs, k)), pos(rk(ls, k))) <> marks_go(r, 1n+k, rs, ls)

def marks_in(+m: Site, +n: Nat) -> +List<H.Mark>:
  marks_go(all_of(m), 0n, ranks(True{}, m, n), ranks(False{}, m, n))

def map_of(ps: +List<B.Tile>) -> Site:
  +all = ps
  Site{all, B.docks_of(B.docks(all, Nil{}))}

def marks(d: B.Design) -> +List<H.Mark>:
  +e = d
  marks_in(map_of(B.places_of(B.site(e))), B.tlen(B.tiles_of(e)))

# The smelters of a print that can work for ever: they have power, raw items
# can reach them and their silicon can leave.
def usable(d: B.Design) -> Nat:
  +e = d
  H.makers_in(B.init(B.job(e)), marks(e))

def is_driver(b: B.Block) -> Bool:
  match b:
    case B.Driver{}:
      True{}
    case o:
      False{}

# The tiles that the movers of a print take.
def movers(ts: +List<B.Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{+t, r}:
      Nat.add(F.gate(Bool.not(O.sm(t) || (O.nd(t) || is_driver(B.block_of(t)))), O.tiles4(t)), movers(r))

# ---- What the search finds ----

def each_or(~E: Data, ~f: @+e:E -> @+i:Nat -> @+t:B.Tile -> Bool, -e: E, -all: +List<B.Tile>, a: Bool, +k: Nat, +t: B.Tile, -b: Bool, h: Here(all, k, t),
    +s: {f(e, k, t) == a : Bool}, y: Yes(Bool.not(a && b)), more: Yes(Bool.not(b)) -> Found(~E, ~(+e => +i => +t => Bool.not(f(e, i, t))), e, all)) ->
    Found(~E, ~(+e => +i => +t => Bool.not(f(e, i, t))), e, all):
  match a:
    case True{}:
      more(y)
    case False{}:
      (k, (t, (h, (%Equal.sym(Bool, f(e, k, t), False{}, s) : Yes(Bool.not(_))
        {==}))))

# A place that fails a test which some place fails.
def each_e(~E: Data, ~f: @+e:E -> @+i:Nat -> @+t:B.Tile -> Bool, +e: E, +all: +List<B.Tile>, ts: +List<B.Tile>, +k: Nat, +s: {O.from(all, k) == ts : +List<B.Tile>},
    y: Yes(Bool.not(each(~E, ~f, e, ts, k)))) -> Found(~E, ~(+e => +i => +t => Bool.not(f(e, i, t))), e, all):
  match ts:
    case Nil{}:
      Empty.absurd(Found(~E, ~(+e => +i => +t => Bool.not(f(e, i, t))), e, all), A.false_true(y))
    case Con{+t, +r}:
      each_or(~E, ~f, e, all, f(e, k, t), k, t, each(~E, ~f, e, r, 1n+k), O.here(all, k, t, r, s), {==}, y,
        z => each_e(~E, ~f, e, all, r, 1n+k, O.next(all, k, t, r, s), z))

def turn_get(ts: +List<B.Tile>, +k: Nat, +h: Hunt, i: Nat, +q: B.Tile, a: Here(ts, i, q)) ->
    {rk(turn(ts, k, h), i) == new_rank(rk(xs_of(h), Nat.add(i, k)), led_to(h, Nat.add(i, k), q), c_of(h)) : Nat}:
  match ts i:
    case Nil{} +i:
      Empty.absurd({rk(Nil{}, i) == new_rank(rk(xs_of(h), Nat.add(i, k)), led_to(h, Nat.add(i, k), q), c_of(h)) : Nat}, none_some(q, a))
    case Con{+u, +r} 0n:
      %some_is(u, q, a) : {new_rank(rk(xs_of(h), k), led_to(h, k, u), c_of(h)) == new_rank(rk(xs_of(h), k), led_to(h, k, _), c_of(h)) : Nat}
      {==}
    case Con{+u, +r} 1n++p:
      %A.add_succ(p, k) : {rk(turn(r, 1n+k, h), p) == new_rank(rk(xs_of(h), _), led_to(h, _, q), c_of(h)) : Nat}
      turn_get(r, 1n+k, h, p, q, a)

def turn_at(+all: +List<B.Tile>, +h: Hunt, +i: Nat, +q: B.Tile, a: Here(all, i, q)) ->
    {rk(turn(all, 0n, h), i) == new_rank(rk(xs_of(h), i), led_to(h, i, q), c_of(h)) : Nat}:
  %A.add_zero(i) : {rk(turn(all, 0n, h), i) == new_rank(rk(xs_of(h), _), led_to(h, _, q), c_of(h)) : Nat}
  turn_get(all, 0n, h, i, q, a)

def begin_get(ts: +List<B.Tile>, +k: Nat, +m: Site, +n: Nat, i: Nat, +q: B.Tile, a: Here(ts, i, q)) ->
    {rk(begin(ts, k, m, n), i) == O.bit(seed(m, n, Nat.add(i, k), q)) : Nat}:
  match ts i:
    case Nil{} +i:
      Empty.absurd({rk(Nil{}, i) == O.bit(seed(m, n, Nat.add(i, k), q)) : Nat}, none_some(q, a))
    case Con{+u, +r} 0n:
      %some_is(u, q, a) : {O.bit(seed(m, n, k, u)) == O.bit(seed(m, n, k, _)) : Nat}
      {==}
    case Con{+u, +r} 1n++p:
      %A.add_succ(p, k) : {rk(begin(r, 1n+k, m, n), p) == O.bit(seed(m, n, _, q)) : Nat}
      begin_get(r, 1n+k, m, n, p, q, a)

def begin_at(+all: +List<B.Tile>, +m: Site, +n: Nat, +i: Nat, +q: B.Tile, a: Here(all, i, q)) ->
    {rk(begin(all, 0n, m, n), i) == O.bit(seed(m, n, i, q)) : Nat}:
  %A.add_zero(i) : {rk(begin(all, 0n, m, n), i) == O.bit(seed(m, n, _, q)) : Nat}
  begin_get(all, 0n, m, n, i, q, a)

# Every rank is below the next one.
def low(+h: Hunt, +j: Nat, +q: B.Tile) -> Bool:
  Nat.is_lt(rk(xs_of(h), j), c_of(h))

# What has a rank is a start, or hangs on a block of a lower rank.
def rooted(+h: Hunt, +j: Nat, +q: B.Tile) -> Bool:
  match h:
    case Hunt{+up, +m, +n, +xs, +c}:
      Bool.not(pos(rk(xs, j))) || (seed(m, n, j, q) || led(all_of(m), Goal{up, m, xs, rk(xs, j), j, q}))

def lack(+h: Hunt, +j: Nat, +q: B.Tile) -> Nat:
  O.bit(Bool.not(pos(rk(xs_of(h), j))))

def lacks(+h: Hunt, +all: +List<B.Tile>) -> Nat:
  sum(~Hunt, ~lack, h, all, 0n)

def new_lt(r: Nat, y: Bool, +c: Nat, +h: Yes(Nat.is_lt(r, c))) -> Yes(Nat.is_lt(new_rank(r, y, c), 1n+c)):
  match r y:
    case 0n True{}:
      A.lt_succ(c)
    case 0n False{}:
      {==}
    case 1n++p _:
      A.lt_trans(1n+p, c, 1n+c, h, A.lt_succ(c))

def new_keep(r: Nat, -y: Bool, -c: Nat, h: Yes(pos(r))) -> {new_rank(r, y, c) == r : Nat}:
  match r:
    case 0n:
      Empty.absurd({new_rank(0n, y, c) == 0n : Nat}, A.false_true(h))
    case 1n+p:
      {==}

# What was handed on stays so in the next round.
def leads_on(+up: Bool, +m: Site, +n: Nat, +xs: +List<Nat>, +c: Nat, +b: Nat, +j: Nat, +q: B.Tile, +i: Nat, +p: B.Tile,
    a: Here(all_of(m), i, p), +y: Yes(leads(Goal{up, m, xs, b, j, q}, i, p))) ->
    Yes(leads(Goal{up, m, turn(all_of(m), 0n, Hunt{up, m, n, xs, c}), b, j, q}, i, p)):
  +h = {Hunt{up, m, n, xs, c} : Hunt}
  +x = {Pl.and_l(pos(rk(xs, i)) && Nat.is_lt(rk(xs, i), b), edge(up, m, i, p, j, q), y) : Yes(pos(rk(xs, i)) && Nat.is_lt(rk(xs, i), b))}
  +s = {Equal.trans(Nat, rk(turn(all_of(m), 0n, h), i), new_rank(rk(xs, i), led_to(h, i, p), c), rk(xs, i), turn_at(all_of(m), h, i, p, a),
    new_keep(rk(xs, i), led_to(h, i, p), c, Pl.and_l(pos(rk(xs, i)), Nat.is_lt(rk(xs, i), b), x))) : {rk(turn(all_of(m), 0n, h), i) == rk(xs, i) : Nat}}
  %Equal.sym(Nat, rk(turn(all_of(m), 0n, h), i), rk(xs, i), s) : Yes((pos(_) && Nat.is_lt(_, b)) && edge(up, m, i, p, j, q))
  y

def led_on_go(+up: Bool, +m: Site, +n: Nat, +xs: +List<Nat>, +c: Nat, +b: Nat, +j: Nat, +q: B.Tile,
    f: Found(~Goal, ~leads, Goal{up, m, xs, b, j, q}, all_of(m))) ->
    Yes(led(all_of(m), Goal{up, m, turn(all_of(m), 0n, Hunt{up, m, n, xs, c}), b, j, q})):
  (+i, x) = f
  (+p, z) = x
  (+a, y) = z
  some_at(~Goal, ~leads, Goal{up, m, turn(all_of(m), 0n, Hunt{up, m, n, xs, c}), b, j, q}, all_of(m), i, p, a,
    leads_on(up, m, n, xs, c, b, j, q, i, p, a, y))

def led_on(+up: Bool, +m: Site, +n: Nat, +xs: +List<Nat>, +c: Nat, +b: Nat, +j: Nat, +q: B.Tile,
    y: Yes(led(all_of(m), Goal{up, m, xs, b, j, q}))) -> Yes(led(all_of(m), Goal{up, m, turn(all_of(m), 0n, Hunt{up, m, n, xs, c}), b, j, q})):
  led_on_go(up, m, n, xs, c, b, j, q, some_e(~Goal, ~leads, Goal{up, m, xs, b, j, q}, all_of(m), all_of(m), 0n, {==}, y))


def site_of(h: Hunt) -> +List<B.Tile>:
  match h:
    case Hunt{up, m, n, xs, c}:
      all_of(m)

def Low(h: Hunt) -> Data:
  +g = h
  Yes(each(~Hunt, ~low, g, site_of(g), 0n))

def Rooted(h: Hunt) -> Data:
  +g = h
  Yes(each(~Hunt, ~rooted, g, site_of(g), 0n))

def low_step(+h: Hunt, +i: Nat, +q: B.Tile, g: Low(h), +a: Here(site_of(h), i, q)) -> Yes(low(after(h, site_of(h)), i, q)):
  match h:
    case Hunt{+up, +m, +n, +xs, +c}:
      +h = {Hunt{up, m, n, xs, c} : Hunt}
      %Equal.sym(Nat, rk(turn(all_of(m), 0n, h), i), new_rank(rk(xs, i), led_to(h, i, q), c), turn_at(all_of(m), h, i, q, a)) : Yes(Nat.is_lt(_, 1n+c))
      new_lt(rk(xs, i), led_to(h, i, q), c, each_at(~Hunt, ~low, h, all_of(m), i, q, a, g))

def low_all(+h: Hunt, ts: +List<B.Tile>, +k: Nat, +g: Low(h), +s: {O.from(site_of(h), k) == ts : +List<B.Tile>}) ->
    Yes(each(~Hunt, ~low, after(h, site_of(h)), ts, k)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      Pl.and_i(low(after(h, site_of(h)), k, t), each(~Hunt, ~low, after(h, site_of(h)), r, 1n+k), low_step(h, k, t, g, O.here(site_of(h), k, t, r, s)),
        low_all(h, r, 1n+k, g, O.next(site_of(h), k, t, r, s)))

# The three ways to a rank after a round: it was there, it is new, or there is none.
def rooted_go(+up: Bool, +m: Site, +n: Nat, +xs: +List<Nat>, +c: Nat, +i: Nat, +q: B.Tile, r: Nat, y: Bool,
    +er: {rk(xs, i) == r : Nat}, +ey: {led_to(Hunt{up, m, n, xs, c}, i, q) == y : Bool},
    +old: Yes(rooted(Hunt{up, m, n, xs, c}, i, q))) ->
    Yes(Bool.not(pos(new_rank(r, y, c))) || (seed(m, n, i, q) || led(all_of(m), Goal{up, m, turn(all_of(m), 0n, Hunt{up, m, n, xs, c}), new_rank(r, y, c), i, q}))):
  match r y:
    case 0n False{}:
      {==}
    case 0n True{}:
      O.or_r(Bool.not(pos(c)), seed(m, n, i, q) || led(all_of(m), Goal{up, m, turn(all_of(m), 0n, Hunt{up, m, n, xs, c}), c, i, q}),
        O.or_r(seed(m, n, i, q), led(all_of(m), Goal{up, m, turn(all_of(m), 0n, Hunt{up, m, n, xs, c}), c, i, q}), led_on(up, m, n, xs, c, c, i, q, ey)))
    case 1n++p +y:
      +z = {(%er : Yes(Bool.not(pos(_)) || (seed(m, n, i, q) || led(all_of(m), Goal{up, m, xs, _, i, q})))
        old) : Yes(Bool.not(pos(1n+p)) || (seed(m, n, i, q) || led(all_of(m), Goal{up, m, xs, 1n+p, i, q})))}
      O.or_map(seed(m, n, i, q), led(all_of(m), Goal{up, m, xs, 1n+p, i, q}), led(all_of(m), Goal{up, m, turn(all_of(m), 0n, Hunt{up, m, n, xs, c}), 1n+p, i, q}),
        w => led_on(up, m, n, xs, c, 1n+p, i, q, w), z)

def rooted_step(+h: Hunt, +i: Nat, +q: B.Tile, g: Rooted(h), +a: Here(site_of(h), i, q)) -> Yes(rooted(after(h, site_of(h)), i, q)):
  match h:
    case Hunt{+up, +m, +n, +xs, +c}:
      +h = {Hunt{up, m, n, xs, c} : Hunt}
      %Equal.sym(Nat, rk(turn(all_of(m), 0n, h), i), new_rank(rk(xs, i), led_to(h, i, q), c), turn_at(all_of(m), h, i, q, a)) :
        Yes(Bool.not(pos(_)) || (seed(m, n, i, q) || led(all_of(m), Goal{up, m, turn(all_of(m), 0n, h), _, i, q})))
      rooted_go(up, m, n, xs, c, i, q, rk(xs, i), led_to(h, i, q), {==}, {==}, each_at(~Hunt, ~rooted, h, all_of(m), i, q, a, g))

def rooted_all(+h: Hunt, ts: +List<B.Tile>, +k: Nat, +g: Rooted(h), +s: {O.from(site_of(h), k) == ts : +List<B.Tile>}) ->
    Yes(each(~Hunt, ~rooted, after(h, site_of(h)), ts, k)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      Pl.and_i(rooted(after(h, site_of(h)), k, t), each(~Hunt, ~rooted, after(h, site_of(h)), r, 1n+k), rooted_step(h, k, t, g, O.here(site_of(h), k, t, r, s)),
        rooted_all(h, r, 1n+k, g, O.next(site_of(h), k, t, r, s)))

# Each round before the last reaches something.
def lack_new(r: Nat, y: Bool, c: Nat) -> Yes(Nat.is_le(O.bit(Bool.not(pos(new_rank(r, y, c)))), O.bit(Bool.not(pos(r))))):
  match r y c:
    case 0n True{} 0n:
      {==}
    case 0n True{} 1n+d:
      {==}
    case 0n False{} _:
      {==}
    case 1n+p _ _:
      {==}

def lack_less(r: Nat, y: Bool, c: Nat, pc: Yes(pos(c)), h: Yes(Bool.not(Bool.not(y) || pos(r)))) ->
    Yes(Nat.is_le(1n+O.bit(Bool.not(pos(new_rank(r, y, c)))), O.bit(Bool.not(pos(r))))):
  match r y c:
    case 0n True{} 0n:
      pc
    case 0n True{} 1n+d:
      {==}
    case 0n False{} _:
      h
    case 1n+p True{} _:
      h
    case 1n+p False{} _:
      h

def lack_le(+h: Hunt, +i: Nat, +q: B.Tile, +a: Here(site_of(h), i, q)) -> Yes(Nat.is_le(lack(after(h, site_of(h)), i, q), lack(h, i, q))):
  match h:
    case Hunt{+up, +m, +n, +xs, +c}:
      +h = {Hunt{up, m, n, xs, c} : Hunt}
      %Equal.sym(Nat, rk(turn(all_of(m), 0n, h), i), new_rank(rk(xs, i), led_to(h, i, q), c), turn_at(all_of(m), h, i, q, a)) :
        Yes(Nat.is_le(O.bit(Bool.not(pos(_))), O.bit(Bool.not(pos(rk(xs, i))))))
      lack_new(rk(xs, i), led_to(h, i, q), c)

def lack_lt(+h: Hunt, +i: Nat, +q: B.Tile, +a: Here(site_of(h), i, q), +pc: Yes(pos(c_of(h))), +y: Yes(Bool.not(still(h, i, q)))) ->
    Yes(Nat.is_le(1n+lack(after(h, site_of(h)), i, q), lack(h, i, q))):
  match h:
    case Hunt{+up, +m, +n, +xs, +c}:
      +h = {Hunt{up, m, n, xs, c} : Hunt}
      %Equal.sym(Nat, rk(turn(all_of(m), 0n, h), i), new_rank(rk(xs, i), led_to(h, i, q), c), turn_at(all_of(m), h, i, q, a)) :
        Yes(Nat.is_le(1n+O.bit(Bool.not(pos(_))), O.bit(Bool.not(pos(rk(xs, i))))))
      lack_less(rk(xs, i), led_to(h, i, q), c, pc, y)

def lacks_le(+h: Hunt, ts: +List<B.Tile>, +k: Nat, +s: {O.from(site_of(h), k) == ts : +List<B.Tile>}) ->
    Yes(Nat.is_le(sum(~Hunt, ~lack, after(h, site_of(h)), ts, k), sum(~Hunt, ~lack, h, ts, k))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      A.add_le_add(lack(after(h, site_of(h)), k, t), lack(h, k, t), sum(~Hunt, ~lack, after(h, site_of(h)), r, 1n+k), sum(~Hunt, ~lack, h, r, 1n+k),
        lack_le(h, k, t, O.here(site_of(h), k, t, r, s)), lacks_le(h, r, 1n+k, O.next(site_of(h), k, t, r, s)))

def lacks_lt(+h: Hunt, ts: +List<B.Tile>, i: Nat, +k: Nat, +s: {O.from(site_of(h), k) == ts : +List<B.Tile>}, +t: B.Tile, a: Here(ts, i, t),
    z: Yes(Nat.is_le(1n+lack(after(h, site_of(h)), Nat.add(i, k), t), lack(h, Nat.add(i, k), t)))) ->
    Yes(Nat.is_le(1n+sum(~Hunt, ~lack, after(h, site_of(h)), ts, k), sum(~Hunt, ~lack, h, ts, k))):
  match ts i:
    case Nil{} i:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), none_some(t, a))
    case Con{+u, +r} 0n:
      A.add_le_add(1n+lack(after(h, site_of(h)), k, u), lack(h, k, u), sum(~Hunt, ~lack, after(h, site_of(h)), r, 1n+k), sum(~Hunt, ~lack, h, r, 1n+k),
        (%Equal.sym(B.Tile, u, t, some_is(u, t, a)) : Yes(Nat.is_le(1n+lack(after(h, site_of(h)), k, _), lack(h, k, _)))
         z), lacks_le(h, r, 1n+k, O.next(site_of(h), k, u, r, s)))
    case Con{+u, +r} 1n++p:
      %A.add_succ(lack(after(h, site_of(h)), k, u), sum(~Hunt, ~lack, after(h, site_of(h)), r, 1n+k)) :
        Yes(Nat.is_le(_, Nat.add(lack(h, k, u), sum(~Hunt, ~lack, h, r, 1n+k))))
      A.add_le_add(lack(after(h, site_of(h)), k, u), lack(h, k, u), 1n+sum(~Hunt, ~lack, after(h, site_of(h)), r, 1n+k), sum(~Hunt, ~lack, h, r, 1n+k),
        lack_le(h, k, u, O.here(site_of(h), k, u, r, s)),
        lacks_lt(h, r, p, 1n+k, O.next(site_of(h), k, u, r, s), t, a,
          (%Equal.sym(Nat, Nat.add(p, 1n+k), 1n+Nat.add(p, k), A.add_succ(p, k)) : Yes(Nat.is_le(1n+lack(after(h, site_of(h)), _, t), lack(h, _, t)))
           z)))

def Tired(+h: Hunt) -> Data:
  Yes(Nat.is_le(1n+lacks(after(h, site_of(h)), site_of(h)), lacks(h, site_of(h))))

def moving(+h: Hunt, +j: Nat, +q: B.Tile) -> Bool:
  Bool.not(still(h, j, q))

def tired_go(+h: Hunt, +pc: Yes(pos(c_of(h))), f: Found(~Hunt, ~moving, h, site_of(h))) -> Tired(h):
  (+i, x) = f
  (+q, z) = x
  (+a, +y) = z
  lacks_lt(h, site_of(h), i, 0n, {==}, q, a, (%Equal.sym(Nat, Nat.add(i, 0n), i, A.add_zero(i)) :
    Yes(Nat.is_le(1n+lack(after(h, site_of(h)), _, q), lack(h, _, q)))
    lack_lt(h, i, q, a, pc, y)))

def tired(+h: Hunt, +pc: Yes(pos(c_of(h))), e: {stop(h, site_of(h)) == False{} : Bool}) -> Tired(h):
  tired_go(h, pc, each_e(~Hunt, ~still, h, site_of(h), site_of(h), 0n, {==}, (%Equal.sym(Bool, stop(h, site_of(h)), False{}, e) : Yes(Bool.not(_))
    {==})))

# The end of a search.
def Done(-up: Bool, -m: Site, -n: Nat, -xs: +List<Nat>) -> Type:
  &c:Nat -> Low(Hunt{up, m, n, xs, c}) & (Rooted(Hunt{up, m, n, xs, c}) & Yes(stop(Hunt{up, m, n, xs, c}, all_of(m))))

def hunt_ok(fuel: Nat, done: Bool, +up: Bool, +m: Site, +n: Nat, +xs: +List<Nat>, +d: Nat, +e: {stop(Hunt{up, m, n, xs, 1n+d}, all_of(m)) == done : Bool},
    +lo: Low(Hunt{up, m, n, xs, 1n+d}), +ro: Rooted(Hunt{up, m, n, xs, 1n+d}), +f: Yes(Nat.is_le(lacks(Hunt{up, m, n, xs, 1n+d}, all_of(m)), fuel))) ->
    Done(up, m, n, hunt(fuel, done, Hunt{up, m, n, xs, 1n+d}, all_of(m))):
  match fuel done:
    case 0n True{}:
      (1n+d, (lo, (ro, e)))
    case 0n False{}:
      +h = {Hunt{up, m, n, xs, 1n+d} : Hunt}
      Empty.absurd(Done(up, m, n, xs), A.false_true(A.le_trans(1n+lacks(after(h, all_of(m)), all_of(m)), lacks(h, all_of(m)), 0n, tired(h, {==}, e), f)))
    case 1n+p True{}:
      (1n+d, (lo, (ro, e)))
    case 1n++p False{}:
      +h = {Hunt{up, m, n, xs, 1n+d} : Hunt}
      hunt_ok(p, stop(after(h, all_of(m)), all_of(m)), up, m, n, turn(all_of(m), 0n, h), 1n+d, {==}, low_all(h, all_of(m), 0n, lo, {==}), rooted_all(h, all_of(m), 0n, ro, {==}),
        A.le_trans(1n+lacks(after(h, all_of(m)), all_of(m)), lacks(h, all_of(m)), 1n+p, tired(h, {==}, e), f))

def bit_two(b: Bool) -> Yes(Nat.is_lt(O.bit(b), 2n)):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def bit_seed(b: Bool, -l: Bool) -> Yes(Bool.not(pos(O.bit(b))) || (b || l)):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def first_low(+up: Bool, +m: Site, +n: Nat, ts: +List<B.Tile>, +k: Nat, +s: {O.from(all_of(m), k) == ts : +List<B.Tile>}) ->
    Yes(each(~Hunt, ~low, first(up, m, n), ts, k)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      Pl.and_i(low(first(up, m, n), k, t), each(~Hunt, ~low, first(up, m, n), r, 1n+k),
        (%Equal.sym(Nat, rk(begin(all_of(m), 0n, m, n), k), O.bit(seed(m, n, k, t)), begin_at(all_of(m), m, n, k, t, O.here(all_of(m), k, t, r, s))) : Yes(Nat.is_lt(_, 2n))
         bit_two(seed(m, n, k, t))), first_low(up, m, n, r, 1n+k, O.next(all_of(m), k, t, r, s)))

def first_rooted(+up: Bool, +m: Site, +n: Nat, ts: +List<B.Tile>, +k: Nat, +s: {O.from(all_of(m), k) == ts : +List<B.Tile>}) ->
    Yes(each(~Hunt, ~rooted, first(up, m, n), ts, k)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +xs = {begin(all_of(m), 0n, m, n) : +List<Nat>}
      Pl.and_i(rooted(first(up, m, n), k, t), each(~Hunt, ~rooted, first(up, m, n), r, 1n+k),
        (%Equal.sym(Nat, rk(xs, k), O.bit(seed(m, n, k, t)), begin_at(all_of(m), m, n, k, t, O.here(all_of(m), k, t, r, s))) :
          Yes(Bool.not(pos(_)) || (seed(m, n, k, t) || led(all_of(m), Goal{up, m, xs, _, k, t})))
         bit_seed(seed(m, n, k, t), led(all_of(m), Goal{up, m, xs, O.bit(seed(m, n, k, t)), k, t}))), first_rooted(up, m, n, r, 1n+k, O.next(all_of(m), k, t, r, s)))

def bit_one(b: Bool) -> Yes(Nat.is_le(O.bit(b), 1n)):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def lacks_len(+h: Hunt, ts: +List<B.Tile>, +k: Nat) -> Yes(Nat.is_le(sum(~Hunt, ~lack, h, ts, k), B.tlen(ts))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      A.add_le_add(lack(h, k, t), 1n, sum(~Hunt, ~lack, h, r, 1n+k), B.tlen(r), bit_one(Bool.not(pos(rk(xs_of(h), k)))), lacks_len(h, r, 1n+k))

def ranks_ok(+up: Bool, +m: Site, +n: Nat) -> Done(up, m, n, ranks(up, m, n)):
  hunt_ok(B.tlen(all_of(m)), stop(first(up, m, n), all_of(m)), up, m, n, begin(all_of(m), 0n, m, n), 1n, {==}, first_low(up, m, n, all_of(m), 0n, {==}),
    first_rooted(up, m, n, all_of(m), 0n, {==}), lacks_len(first(up, m, n), all_of(m), 0n))

# ---- The two forests of a print ----

def grown(+h: Hunt, +all: +List<B.Tile>) -> Bool:
  each(~Hunt, ~low, h, all, 0n) && (each(~Hunt, ~rooted, h, all, 0n) && stop(h, all))

def Grown(+up: Bool, +m: Site, +n: Nat, +xs: +List<Nat>, +c: Nat) -> Data:
  Yes(grown(Hunt{up, m, n, xs, c}, all_of(m)))

def Forest(+up: Bool, +m: Site, +n: Nat, +xs: +List<Nat>) -> Type:
  &c:Nat -> Grown(up, m, n, xs, c)

def forest_go(+up: Bool, +m: Site, +n: Nat, +xs: +List<Nat>, d: Done(up, m, n, xs)) -> Forest(up, m, n, xs):
  (+c, x) = d
  (lo, y) = x
  (ro, st) = y
  +h = {Hunt{up, m, n, xs, c} : Hunt}
  (c, Pl.and_i(each(~Hunt, ~low, h, all_of(m), 0n), each(~Hunt, ~rooted, h, all_of(m), 0n) && stop(h, all_of(m)), lo,
    Pl.and_i(each(~Hunt, ~rooted, h, all_of(m), 0n), stop(h, all_of(m)), ro, st)))

def forest(+up: Bool, +m: Site, +n: Nat) -> Forest(up, m, n, ranks(up, m, n)):
  forest_go(up, m, n, ranks(up, m, n), ranks_ok(up, m, n))

def grown_low(+up: Bool, +m: Site, +n: Nat, +xs: +List<Nat>, +c: Nat, g: Grown(up, m, n, xs, c), +i: Nat, +p: B.Tile, a: Here(all_of(m), i, p)) ->
    Yes(Nat.is_lt(rk(xs, i), c)):
  +h = {Hunt{up, m, n, xs, c} : Hunt}
  each_at(~Hunt, ~low, h, all_of(m), i, p, a, Pl.and_l(each(~Hunt, ~low, h, all_of(m), 0n), each(~Hunt, ~rooted, h, all_of(m), 0n) && stop(h, all_of(m)), g))

def grown_root(+up: Bool, +m: Site, +n: Nat, +xs: +List<Nat>, +c: Nat, g: Grown(up, m, n, xs, c), +i: Nat, +p: B.Tile, a: Here(all_of(m), i, p)) ->
    Yes(Bool.not(pos(rk(xs, i))) || (seed(m, n, i, p) || led(all_of(m), Goal{up, m, xs, rk(xs, i), i, p}))):
  +h = {Hunt{up, m, n, xs, c} : Hunt}
  each_at(~Hunt, ~rooted, h, all_of(m), i, p, a, Pl.and_l(each(~Hunt, ~rooted, h, all_of(m), 0n), stop(h, all_of(m)),
    Pl.and_r(each(~Hunt, ~low, h, all_of(m), 0n), each(~Hunt, ~rooted, h, all_of(m), 0n) && stop(h, all_of(m)), g)))

def grown_stop(+up: Bool, +m: Site, +n: Nat, +xs: +List<Nat>, +c: Nat, g: Grown(up, m, n, xs, c), +i: Nat, +p: B.Tile, a: Here(all_of(m), i, p)) ->
    Yes(Bool.not(led(all_of(m), Goal{up, m, xs, c, i, p})) || pos(rk(xs, i))):
  +h = {Hunt{up, m, n, xs, c} : Hunt}
  each_at(~Hunt, ~still, h, all_of(m), i, p, a, Pl.and_r(each(~Hunt, ~rooted, h, all_of(m), 0n), stop(h, all_of(m)),
    Pl.and_r(each(~Hunt, ~low, h, all_of(m), 0n), each(~Hunt, ~rooted, h, all_of(m), 0n) && stop(h, all_of(m)), g)))

# A forest is closed: whatever a block of it leads to is in it.
def grows(+up: Bool, +m: Site, +n: Nat, +xs: +List<Nat>, +c: Nat, +g: Grown(up, m, n, xs, c), +i: Nat, +p: B.Tile, +j: Nat, +q: B.Tile,
    +a: Here(all_of(m), i, p), +b: Here(all_of(m), j, q), r: Yes(pos(rk(xs, i))), e: Yes(edge(up, m, i, p, j, q))) -> Yes(pos(rk(xs, j))):
  O.imp_e(led(all_of(m), Goal{up, m, xs, c, j, q}), pos(rk(xs, j)), grown_stop(up, m, n, xs, c, g, j, q, b),
    some_at(~Goal, ~leads, Goal{up, m, xs, c, j, q}, all_of(m), i, p, a,
      Pl.and_i(pos(rk(xs, i)) && Nat.is_lt(rk(xs, i), c), edge(up, m, i, p, j, q),
        Pl.and_i(pos(rk(xs, i)), Nat.is_lt(rk(xs, i), c), r, grown_low(up, m, n, xs, c, g, i, p, a)), e)))

# The first place that passes a test.
def when(b: Bool, k: Nat, rest: Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match b:
    case True{}:
      Some{k}
    case False{}:
      rest

def pick(~E: Data, ~f: @+e:E -> @+i:Nat -> @+t:B.Tile -> Bool, +e: E, ts: +List<B.Tile>, +k: Nat) -> Maybe<&2, Nat>:
  match ts:
    case Nil{}:
      None{}
    case Con{t, r}:
      when(f(e, k, t), k, pick(~E, ~f, e, r, 1n+k))

def is_it(m: Maybe<&2, Nat>, i: Nat) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{x}:
      Nat.is_eq(x, i)

def got(m: Maybe<&2, Nat>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{x}:
      True{}

def when_got(b: Bool, -k: Nat, -r: Maybe<&2, Nat>, -s: Bool, e: {got(r) == s : Bool}) -> {got(when(b, k, r)) == (b || s) : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      e

def pick_some(~E: Data, ~f: @+e:E -> @+i:Nat -> @+t:B.Tile -> Bool, +e: E, ts: +List<B.Tile>, +k: Nat) ->
    {got(pick(~E, ~f, e, ts, k)) == some(~E, ~f, e, ts, k) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      when_got(f(e, k, t), k, pick(~E, ~f, e, r, 1n+k), some(~E, ~f, e, r, 1n+k), pick_some(~E, ~f, e, r, 1n+k))

def Placed(~E: Data, ~f: @+e:E -> @+i:Nat -> @+t:B.Tile -> Bool, -e: E, -all: +List<B.Tile>, -i: Nat) -> Type:
  &t:B.Tile -> Here(all, i, t) & Yes(f(e, i, t))

# What the picked place is.
def Picked(~E: Data, ~f: @+e:E -> @+i:Nat -> @+t:B.Tile -> Bool, -e: E, -all: +List<B.Tile>, m: Maybe<&2, Nat>) -> Type:
  match m:
    case None{}:
      Unit
    case Some{x}:
      +i = x
      Placed(~E, ~f, e, all, i)

def pick_when(~E: Data, ~f: @+e:E -> @+i:Nat -> @+t:B.Tile -> Bool, -e: E, -all: +List<B.Tile>, b: Bool, +k: Nat, +t: B.Tile, -r: Maybe<&2, Nat>, h: Here(all, k, t),
    s: {f(e, k, t) == b : Bool}, more: Picked(~E, ~f, e, all, r)) -> Picked(~E, ~f, e, all, when(b, k, r)):
  match b:
    case True{}:
      (t, (h, s))
    case False{}:
      more

def pick_ok(~E: Data, ~f: @+e:E -> @+i:Nat -> @+t:B.Tile -> Bool, +e: E, +all: +List<B.Tile>, ts: +List<B.Tile>, +k: Nat, +s: {O.from(all, k) == ts : +List<B.Tile>}) ->
    Picked(~E, ~f, e, all, pick(~E, ~f, e, ts, k)):
  match ts:
    case Nil{}:
      Unit{}
    case Con{+t, +r}:
      pick_when(~E, ~f, e, all, f(e, k, t), k, t, pick(~E, ~f, e, r, 1n+k), O.here(all, k, t, r, s), {==}, pick_ok(~E, ~f, e, all, r, 1n+k, O.next(all, k, t, r, s)))

def same_here(+all: +List<B.Tile>, +x: Nat, +i: Nat, +t: B.Tile, +p: B.Tile, h: Here(all, x, t), +a: Here(all, i, p), +e: {x == i : Nat}) -> {t == p : B.Tile}:
  some_is(t, p, Equal.trans(Maybe<&2, B.Tile>, Some{t}, O.at(all, i), Some{p},
    Equal.sym(Maybe<&2, B.Tile>, O.at(all, i), Some{t}, (%e : Here(all, _, t)
      h)), a))

def is_go(~E: Data, ~f: @+e:E -> @+i:Nat -> @+t:B.Tile -> Bool, -e: E, +all: +List<B.Tile>, +x: Nat, +i: Nat, +p: B.Tile, +a: Here(all, i, p),
    +y: {x == i : Nat}, s: Placed(~E, ~f, e, all, x)) -> Yes(f(e, i, p)):
  (+t, z) = s
  (h, w) = z
  %same_here(all, x, i, t, p, h, a, y) : Yes(f(e, i, _))
  %y : Yes(f(e, _, t))
  w

# The picked place passes the test.
def is_e(~E: Data, ~f: @+e:E -> @+i:Nat -> @+t:B.Tile -> Bool, -e: E, +all: +List<B.Tile>, m: Maybe<&2, Nat>, +i: Nat, +p: B.Tile, +a: Here(all, i, p),
    s: Picked(~E, ~f, e, all, m), y: Yes(is_it(m, i))) -> Yes(f(e, i, p)):
  match m:
    case None{}:
      Empty.absurd(Yes(f(e, i, p)), A.false_true(y))
    case Some{+x}:
      is_go(~E, ~f, e, all, x, i, p, a, O.same_nat(x, i, y), s)

# n: the blocks of the print. rs, ls: the ranks for raw items and for silicon.
type World is Data:
  World{m: Site, n: Nat, rs: +List<Nat>, ls: +List<Nat>}

def places(w: World) -> +List<B.Tile>:
  match w:
    case World{m, n, rs, ls}:
      all_of(m)

# The block that j gets raw items from, and the one it hands silicon to.
def source(w: World, +j: Nat, +q: B.Tile) -> Maybe<&2, Nat>:
  match w:
    case World{+m, n, +rs, ls}:
      pick(~Goal, ~leads, Goal{True{}, m, rs, rk(rs, j), j, q}, all_of(m), 0n)

def way_out(w: World, +j: Nat, +q: B.Tile) -> Maybe<&2, Nat>:
  match w:
    case World{+m, n, rs, +ls}:
      pick(~Goal, ~leads, Goal{False{}, m, ls, rk(ls, j), j, q}, all_of(m), 0n)

def source_e(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +j: Nat, +q: B.Tile, +a: Here(all_of(m), i, p),
    y: Yes(is_it(source(World{m, n, rs, ls}, j, q), i))) -> Yes(leads(Goal{True{}, m, rs, rk(rs, j), j, q}, i, p)):
  is_e(~Goal, ~leads, Goal{True{}, m, rs, rk(rs, j), j, q}, all_of(m), source(World{m, n, rs, ls}, j, q), i, p, a,
    pick_ok(~Goal, ~leads, Goal{True{}, m, rs, rk(rs, j), j, q}, all_of(m), all_of(m), 0n, {==}), y)

def way_out_e(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +j: Nat, +q: B.Tile, +a: Here(all_of(m), i, p),
    y: Yes(is_it(way_out(World{m, n, rs, ls}, j, q), i))) -> Yes(leads(Goal{False{}, m, ls, rk(ls, j), j, q}, i, p)):
  is_e(~Goal, ~leads, Goal{False{}, m, ls, rk(ls, j), j, q}, all_of(m), way_out(World{m, n, rs, ls}, j, q), i, p, a,
    pick_ok(~Goal, ~leads, Goal{False{}, m, ls, rk(ls, j), j, q}, all_of(m), all_of(m), 0n, {==}), y)

def leads_edge(+up: Bool, +m: Site, +xs: +List<Nat>, +c: Nat, +j: Nat, +q: B.Tile, +i: Nat, +p: B.Tile, y: Yes(leads(Goal{up, m, xs, c, j, q}, i, p))) ->
    Yes(edge(up, m, i, p, j, q)):
  Pl.and_r(pos(rk(xs, i)) && Nat.is_lt(rk(xs, i), c), edge(up, m, i, p, j, q), y)

def leads_lt(+up: Bool, +m: Site, +xs: +List<Nat>, +c: Nat, +j: Nat, +q: B.Tile, +i: Nat, +p: B.Tile, y: Yes(leads(Goal{up, m, xs, c, j, q}, i, p))) ->
    Yes(Nat.is_lt(rk(xs, i), c)):
  Pl.and_r(pos(rk(xs, i)), Nat.is_lt(rk(xs, i), c), Pl.and_l(pos(rk(xs, i)) && Nat.is_lt(rk(xs, i), c), edge(up, m, i, p, j, q), y))

def leads_pos(+up: Bool, +m: Site, +xs: +List<Nat>, +c: Nat, +j: Nat, +q: B.Tile, +i: Nat, +p: B.Tile, y: Yes(leads(Goal{up, m, xs, c, j, q}, i, p))) ->
    Yes(pos(rk(xs, i))):
  Pl.and_l(pos(rk(xs, i)), Nat.is_lt(rk(xs, i), c), Pl.and_l(pos(rk(xs, i)) && Nat.is_lt(rk(xs, i), c), edge(up, m, i, p, j, q), y))

# Two blocks don't lead to each other.
def no_ring(+up: Bool, +m: Site, +xs: +List<Nat>, +i: Nat, +p: B.Tile, +j: Nat, +q: B.Tile, y: Yes(leads(Goal{up, m, xs, rk(xs, j), j, q}, i, p)),
    z: Yes(leads(Goal{up, m, xs, rk(xs, i), i, p}, j, q))) -> Empty:
  A.false_true(Equal.trans(Bool, False{}, Nat.is_lt(rk(xs, i), rk(xs, i)), True{}, Equal.sym(Bool, Nat.is_lt(rk(xs, i), rk(xs, i)), False{}, A.lt_irrefl(rk(xs, i))),
    A.lt_trans(rk(xs, i), rk(xs, j), rk(xs, i), leads_lt(up, m, xs, rk(xs, j), j, q, i, p, y), leads_lt(up, m, xs, rk(xs, i), i, p, j, q, z))))

# A block of the print that is reached, and is no belt, has a block it hangs on.
def rooted_e(+up: Bool, +m: Site, +n: Nat, +xs: +List<Nat>, +c: Nat, g: Grown(up, m, n, xs, c), +i: Nat, +p: B.Tile, a: Here(all_of(m), i, p),
    +r: Yes(pos(rk(xs, i))), s: Yes(Bool.not(seed(m, n, i, p)))) -> Yes(got(pick(~Goal, ~leads, Goal{up, m, xs, rk(xs, i), i, p}, all_of(m), 0n))):
  %Equal.sym(Bool, got(pick(~Goal, ~leads, Goal{up, m, xs, rk(xs, i), i, p}, all_of(m), 0n)), led(all_of(m), Goal{up, m, xs, rk(xs, i), i, p}),
    pick_some(~Goal, ~leads, Goal{up, m, xs, rk(xs, i), i, p}, all_of(m), 0n)) : Yes(_)
  O.or_no(seed(m, n, i, p), led(all_of(m), Goal{up, m, xs, rk(xs, i), i, p}), s,
    O.imp_e(pos(rk(xs, i)), seed(m, n, i, p) || led(all_of(m), Goal{up, m, xs, rk(xs, i), i, p}), grown_root(up, m, n, xs, c, g, i, p, a), r))

# ---- Which side ----

def is_dir(m: Maybe<&2, Game.Rot>, d: Game.Rot) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{e}:
      P.same_rot(e, d)

def comp(a: Bool, b: Bool, c: Bool, d: Bool, r: Game.Rot) -> Bool:
  match r:
    case Game.East{}:
      a
    case Game.North{}:
      b
    case Game.West{}:
      c
    case Game.South{}:
      d

def dir_e(a: Bool, b: Bool, c: Bool, d: Bool, r: Game.Rot, y: Yes(is_dir(M.toward(a, b, c, d), r))) -> Yes(comp(a, b, c, d, r)):
  match a b c d r:
    case True{} True{} True{} True{} Game.East{}:
      {==}
    case True{} True{} True{} True{} Game.North{}:
      {==}
    case True{} True{} True{} True{} Game.West{}:
      {==}
    case True{} True{} True{} True{} Game.South{}:
      {==}
    case True{} True{} True{} False{} Game.East{}:
      {==}
    case True{} True{} True{} False{} Game.North{}:
      {==}
    case True{} True{} True{} False{} Game.West{}:
      {==}
    case True{} True{} True{} False{} Game.South{}:
      y
    case True{} True{} False{} True{} Game.East{}:
      {==}
    case True{} True{} False{} True{} Game.North{}:
      {==}
    case True{} True{} False{} True{} Game.West{}:
      y
    case True{} True{} False{} True{} Game.South{}:
      {==}
    case True{} True{} False{} False{} Game.East{}:
      {==}
    case True{} True{} False{} False{} Game.North{}:
      {==}
    case True{} True{} False{} False{} Game.West{}:
      y
    case True{} True{} False{} False{} Game.South{}:
      y
    case True{} False{} True{} True{} Game.East{}:
      {==}
    case True{} False{} True{} True{} Game.North{}:
      y
    case True{} False{} True{} True{} Game.West{}:
      {==}
    case True{} False{} True{} True{} Game.South{}:
      {==}
    case True{} False{} True{} False{} Game.East{}:
      {==}
    case True{} False{} True{} False{} Game.North{}:
      y
    case True{} False{} True{} False{} Game.West{}:
      {==}
    case True{} False{} True{} False{} Game.South{}:
      y
    case True{} False{} False{} True{} Game.East{}:
      {==}
    case True{} False{} False{} True{} Game.North{}:
      y
    case True{} False{} False{} True{} Game.West{}:
      y
    case True{} False{} False{} True{} Game.South{}:
      {==}
    case True{} False{} False{} False{} Game.East{}:
      {==}
    case True{} False{} False{} False{} Game.North{}:
      y
    case True{} False{} False{} False{} Game.West{}:
      y
    case True{} False{} False{} False{} Game.South{}:
      y
    case False{} True{} True{} True{} Game.East{}:
      y
    case False{} True{} True{} True{} Game.North{}:
      {==}
    case False{} True{} True{} True{} Game.West{}:
      {==}
    case False{} True{} True{} True{} Game.South{}:
      {==}
    case False{} True{} True{} False{} Game.East{}:
      y
    case False{} True{} True{} False{} Game.North{}:
      {==}
    case False{} True{} True{} False{} Game.West{}:
      {==}
    case False{} True{} True{} False{} Game.South{}:
      y
    case False{} True{} False{} True{} Game.East{}:
      y
    case False{} True{} False{} True{} Game.North{}:
      {==}
    case False{} True{} False{} True{} Game.West{}:
      y
    case False{} True{} False{} True{} Game.South{}:
      {==}
    case False{} True{} False{} False{} Game.East{}:
      y
    case False{} True{} False{} False{} Game.North{}:
      {==}
    case False{} True{} False{} False{} Game.West{}:
      y
    case False{} True{} False{} False{} Game.South{}:
      y
    case False{} False{} True{} True{} Game.East{}:
      y
    case False{} False{} True{} True{} Game.North{}:
      y
    case False{} False{} True{} True{} Game.West{}:
      {==}
    case False{} False{} True{} True{} Game.South{}:
      {==}
    case False{} False{} True{} False{} Game.East{}:
      y
    case False{} False{} True{} False{} Game.North{}:
      y
    case False{} False{} True{} False{} Game.West{}:
      {==}
    case False{} False{} True{} False{} Game.South{}:
      y
    case False{} False{} False{} True{} Game.East{}:
      y
    case False{} False{} False{} True{} Game.North{}:
      y
    case False{} False{} False{} True{} Game.West{}:
      y
    case False{} False{} False{} True{} Game.South{}:
      {==}
    case False{} False{} False{} False{} Game.East{}:
      y
    case False{} False{} False{} False{} Game.North{}:
      y
    case False{} False{} False{} False{} Game.West{}:
      y
    case False{} False{} False{} False{} Game.South{}:
      y

def clean(a: Bool, b: Bool, c: Bool, d: Bool, r: Game.Rot) -> Bool:
  match r:
    case Game.East{}:
      a
    case Game.North{}:
      Bool.not(a) && b
    case Game.West{}:
      Bool.not(a) && (Bool.not(b) && c)
    case Game.South{}:
      Bool.not(a) && (Bool.not(b) && (Bool.not(c) && d))

# The sides tried before have to fail.
def dir_i(a: Bool, b: Bool, c: Bool, d: Bool, r: Game.Rot, y: Yes(clean(a, b, c, d, r))) -> Yes(is_dir(M.toward(a, b, c, d), r)):
  match a b c d r:
    case True{} True{} True{} True{} Game.East{}:
      {==}
    case True{} True{} True{} True{} Game.North{}:
      y
    case True{} True{} True{} True{} Game.West{}:
      y
    case True{} True{} True{} True{} Game.South{}:
      y
    case True{} True{} True{} False{} Game.East{}:
      {==}
    case True{} True{} True{} False{} Game.North{}:
      y
    case True{} True{} True{} False{} Game.West{}:
      y
    case True{} True{} True{} False{} Game.South{}:
      y
    case True{} True{} False{} True{} Game.East{}:
      {==}
    case True{} True{} False{} True{} Game.North{}:
      y
    case True{} True{} False{} True{} Game.West{}:
      y
    case True{} True{} False{} True{} Game.South{}:
      y
    case True{} True{} False{} False{} Game.East{}:
      {==}
    case True{} True{} False{} False{} Game.North{}:
      y
    case True{} True{} False{} False{} Game.West{}:
      y
    case True{} True{} False{} False{} Game.South{}:
      y
    case True{} False{} True{} True{} Game.East{}:
      {==}
    case True{} False{} True{} True{} Game.North{}:
      y
    case True{} False{} True{} True{} Game.West{}:
      y
    case True{} False{} True{} True{} Game.South{}:
      y
    case True{} False{} True{} False{} Game.East{}:
      {==}
    case True{} False{} True{} False{} Game.North{}:
      y
    case True{} False{} True{} False{} Game.West{}:
      y
    case True{} False{} True{} False{} Game.South{}:
      y
    case True{} False{} False{} True{} Game.East{}:
      {==}
    case True{} False{} False{} True{} Game.North{}:
      y
    case True{} False{} False{} True{} Game.West{}:
      y
    case True{} False{} False{} True{} Game.South{}:
      y
    case True{} False{} False{} False{} Game.East{}:
      {==}
    case True{} False{} False{} False{} Game.North{}:
      y
    case True{} False{} False{} False{} Game.West{}:
      y
    case True{} False{} False{} False{} Game.South{}:
      y
    case False{} True{} True{} True{} Game.East{}:
      y
    case False{} True{} True{} True{} Game.North{}:
      {==}
    case False{} True{} True{} True{} Game.West{}:
      y
    case False{} True{} True{} True{} Game.South{}:
      y
    case False{} True{} True{} False{} Game.East{}:
      y
    case False{} True{} True{} False{} Game.North{}:
      {==}
    case False{} True{} True{} False{} Game.West{}:
      y
    case False{} True{} True{} False{} Game.South{}:
      y
    case False{} True{} False{} True{} Game.East{}:
      y
    case False{} True{} False{} True{} Game.North{}:
      {==}
    case False{} True{} False{} True{} Game.West{}:
      y
    case False{} True{} False{} True{} Game.South{}:
      y
    case False{} True{} False{} False{} Game.East{}:
      y
    case False{} True{} False{} False{} Game.North{}:
      {==}
    case False{} True{} False{} False{} Game.West{}:
      y
    case False{} True{} False{} False{} Game.South{}:
      y
    case False{} False{} True{} True{} Game.East{}:
      y
    case False{} False{} True{} True{} Game.North{}:
      y
    case False{} False{} True{} True{} Game.West{}:
      {==}
    case False{} False{} True{} True{} Game.South{}:
      y
    case False{} False{} True{} False{} Game.East{}:
      y
    case False{} False{} True{} False{} Game.North{}:
      y
    case False{} False{} True{} False{} Game.West{}:
      {==}
    case False{} False{} True{} False{} Game.South{}:
      y
    case False{} False{} False{} True{} Game.East{}:
      y
    case False{} False{} False{} True{} Game.North{}:
      y
    case False{} False{} False{} True{} Game.West{}:
      y
    case False{} False{} False{} True{} Game.South{}:
      {==}
    case False{} False{} False{} False{} Game.East{}:
      y
    case False{} False{} False{} False{} Game.North{}:
      y
    case False{} False{} False{} False{} Game.West{}:
      y
    case False{} False{} False{} False{} Game.South{}:
      y

def past(+u: Nat, +r: Nat, +v: Nat, +s: Nat, e: Yes(Nat.is_eq(u, Nat.add(v, s))), y: Yes(O.level(u, r, v, s))) -> Empty:
  A.false_true(Equal.trans(Bool, False{}, Nat.is_lt(u, u), True{}, Equal.sym(Bool, Nat.is_lt(u, u), False{}, A.lt_irrefl(u)),
    (%Equal.sym(Nat, u, Nat.add(v, s), O.same_nat(u, Nat.add(v, s), e)) : Yes(Nat.is_lt(u, _))
     Pl.and_l(Nat.is_lt(u, Nat.add(v, s)), Nat.is_lt(v, Nat.add(u, r)), y))))

def short(+u: Nat, +r: Nat, +v: Nat, +s: Nat, e: Yes(Nat.is_eq(Nat.add(u, r), v)), y: Yes(O.level(u, r, v, s))) -> Empty:
  A.false_true(Equal.trans(Bool, False{}, Nat.is_lt(v, v), True{}, Equal.sym(Bool, Nat.is_lt(v, v), False{}, A.lt_irrefl(v)),
    (%O.same_nat(Nat.add(u, r), v, e) : Yes(Nat.is_lt(v, _))
     Pl.and_r(Nat.is_lt(u, Nat.add(v, s)), Nat.is_lt(v, Nat.add(u, r)), y))))

# q starts where p ends, so p doesn't start where q ends.
def loop(+p: Nat, +s: Nat, +q: Nat, +r: Nat, zr: Yes(Nat.is_lt(0n, r)), e: Yes(Nat.is_eq(q, Nat.add(p, s))), y: Yes(Nat.is_eq(p, Nat.add(q, r)))) -> Empty:
  +a = {(%Equal.sym(Nat, p, Nat.add(q, r), O.same_nat(p, Nat.add(q, r), y)) : Yes(Nat.is_lt(q, _))
    Pl.add_pos(q, r, zr)) : Yes(Nat.is_lt(q, p))}
  +b = {(%Equal.sym(Nat, q, Nat.add(p, s), O.same_nat(q, Nat.add(p, s), e)) : Yes(Nat.is_le(p, _))
    A.le_add_r(p, s)) : Yes(Nat.is_le(p, q))}
  A.false_true(Equal.trans(Bool, False{}, Nat.is_lt(q, q), True{}, Equal.sym(Bool, Nat.is_lt(q, q), False{}, A.lt_irrefl(q)), A.lt_le_trans(q, p, q, a, b)))

def not_i(b: Bool, no: Yes(b) -> Empty) -> Yes(Bool.not(b)):
  match b:
    case True{}:
      Empty.absurd(Yes(False{}), no({==}))
    case False{}:
      {==}

def flip_rot(+px: Nat, +py: Nat, +s: Nat, +qx: Nat, +qy: Nat, +r: Nat, +zr: Yes(Nat.is_lt(0n, r)), d: Game.Rot,
    y: Yes(is_dir(M.toward(O.level(py, s, qy, r) && Nat.is_eq(qx, Nat.add(px, s)), O.level(px, s, qx, r) && Nat.is_eq(qy, Nat.add(py, s)),
      O.level(py, s, qy, r) && Nat.is_eq(Nat.add(qx, r), px), O.level(px, s, qx, r) && Nat.is_eq(Nat.add(qy, r), py)), d))) ->
    Yes(is_dir(M.toward(O.level(qy, r, py, s) && Nat.is_eq(px, Nat.add(qx, r)), O.level(qx, r, px, s) && Nat.is_eq(py, Nat.add(qy, r)),
      O.level(qy, r, py, s) && Nat.is_eq(Nat.add(px, s), qx), O.level(qx, r, px, s) && Nat.is_eq(Nat.add(py, s), qy)), B.back(d))):
  match d:
    case Game.East{}:
      +oy = O.level(py, s, qy, r)
      +ox = O.level(px, s, qx, r)
      +vy = O.level(qy, r, py, s)
      +vx = O.level(qx, r, px, s)
      +z = {dir_e(oy && Nat.is_eq(qx, Nat.add(px, s)), ox && Nat.is_eq(qy, Nat.add(py, s)), oy && Nat.is_eq(Nat.add(qx, r), px), ox && Nat.is_eq(Nat.add(qy, r), py), Game.East{}, y) :
        Yes(oy && Nat.is_eq(qx, Nat.add(px, s)))}
      +e = {Pl.and_r(oy, Nat.is_eq(qx, Nat.add(px, s)), z) : Yes(Nat.is_eq(qx, Nat.add(px, s)))}
      dir_i(vy && Nat.is_eq(px, Nat.add(qx, r)), vx && Nat.is_eq(py, Nat.add(qy, r)), vy && Nat.is_eq(Nat.add(px, s), qx), vx && Nat.is_eq(Nat.add(py, s), qy), Game.West{},
        Pl.and_i(Bool.not(vy && Nat.is_eq(px, Nat.add(qx, r))), Bool.not(vx && Nat.is_eq(py, Nat.add(qy, r))) && (vy && Nat.is_eq(Nat.add(px, s), qx)),
          not_i(vy && Nat.is_eq(px, Nat.add(qx, r)), w => loop(px, s, qx, r, zr, e, Pl.and_r(vy, Nat.is_eq(px, Nat.add(qx, r)), w))),
          Pl.and_i(Bool.not(vx && Nat.is_eq(py, Nat.add(qy, r))), vy && Nat.is_eq(Nat.add(px, s), qx),
            not_i(vx && Nat.is_eq(py, Nat.add(qy, r)), w => past(qx, r, px, s, e, Pl.and_l(vx, Nat.is_eq(py, Nat.add(qy, r)), w))),
            O.turned(oy, Nat.is_lt(py, Nat.add(qy, r)), Nat.is_lt(qy, Nat.add(py, s)), qx, Nat.add(px, s), {==}, z))))
    case Game.North{}:
      +oy = O.level(py, s, qy, r)
      +ox = O.level(px, s, qx, r)
      +vy = O.level(qy, r, py, s)
      +vx = O.level(qx, r, px, s)
      +z = {dir_e(oy && Nat.is_eq(qx, Nat.add(px, s)), ox && Nat.is_eq(qy, Nat.add(py, s)), oy && Nat.is_eq(Nat.add(qx, r), px), ox && Nat.is_eq(Nat.add(qy, r), py), Game.North{}, y) :
        Yes(ox && Nat.is_eq(qy, Nat.add(py, s)))}
      +e = {Pl.and_r(ox, Nat.is_eq(qy, Nat.add(py, s)), z) : Yes(Nat.is_eq(qy, Nat.add(py, s)))}
      dir_i(vy && Nat.is_eq(px, Nat.add(qx, r)), vx && Nat.is_eq(py, Nat.add(qy, r)), vy && Nat.is_eq(Nat.add(px, s), qx), vx && Nat.is_eq(Nat.add(py, s), qy), Game.South{},
        Pl.and_i(Bool.not(vy && Nat.is_eq(px, Nat.add(qx, r))), Bool.not(vx && Nat.is_eq(py, Nat.add(qy, r))) && (Bool.not(vy && Nat.is_eq(Nat.add(px, s), qx)) && (vx && Nat.is_eq(Nat.add(py, s), qy))),
          not_i(vy && Nat.is_eq(px, Nat.add(qx, r)), w => past(qy, r, py, s, e, Pl.and_l(vy, Nat.is_eq(px, Nat.add(qx, r)), w))),
          Pl.and_i(Bool.not(vx && Nat.is_eq(py, Nat.add(qy, r))), Bool.not(vy && Nat.is_eq(Nat.add(px, s), qx)) && (vx && Nat.is_eq(Nat.add(py, s), qy)),
            not_i(vx && Nat.is_eq(py, Nat.add(qy, r)), w => loop(py, s, qy, r, zr, e, Pl.and_r(vx, Nat.is_eq(py, Nat.add(qy, r)), w))),
            Pl.and_i(Bool.not(vy && Nat.is_eq(Nat.add(px, s), qx)), vx && Nat.is_eq(Nat.add(py, s), qy),
              not_i(vy && Nat.is_eq(Nat.add(px, s), qx), w => past(qy, r, py, s, e, Pl.and_l(vy, Nat.is_eq(Nat.add(px, s), qx), w))),
              O.turned(ox, Nat.is_lt(px, Nat.add(qx, r)), Nat.is_lt(qx, Nat.add(px, s)), qy, Nat.add(py, s), {==}, z)))))
    case Game.West{}:
      +oy = O.level(py, s, qy, r)
      +ox = O.level(px, s, qx, r)
      +vy = O.level(qy, r, py, s)
      +vx = O.level(qx, r, px, s)
      +z = {dir_e(oy && Nat.is_eq(qx, Nat.add(px, s)), ox && Nat.is_eq(qy, Nat.add(py, s)), oy && Nat.is_eq(Nat.add(qx, r), px), ox && Nat.is_eq(Nat.add(qy, r), py), Game.West{}, y) :
        Yes(oy && Nat.is_eq(Nat.add(qx, r), px))}
      dir_i(vy && Nat.is_eq(px, Nat.add(qx, r)), vx && Nat.is_eq(py, Nat.add(qy, r)), vy && Nat.is_eq(Nat.add(px, s), qx), vx && Nat.is_eq(Nat.add(py, s), qy), Game.East{},
        O.turned(oy, Nat.is_lt(py, Nat.add(qy, r)), Nat.is_lt(qy, Nat.add(py, s)), Nat.add(qx, r), px, {==}, z))
    case Game.South{}:
      +oy = O.level(py, s, qy, r)
      +ox = O.level(px, s, qx, r)
      +vy = O.level(qy, r, py, s)
      +vx = O.level(qx, r, px, s)
      +z = {dir_e(oy && Nat.is_eq(qx, Nat.add(px, s)), ox && Nat.is_eq(qy, Nat.add(py, s)), oy && Nat.is_eq(Nat.add(qx, r), px), ox && Nat.is_eq(Nat.add(qy, r), py), Game.South{}, y) :
        Yes(ox && Nat.is_eq(Nat.add(qy, r), py))}
      +e = {Pl.and_r(ox, Nat.is_eq(Nat.add(qy, r), py), z) : Yes(Nat.is_eq(Nat.add(qy, r), py))}
      dir_i(vy && Nat.is_eq(px, Nat.add(qx, r)), vx && Nat.is_eq(py, Nat.add(qy, r)), vy && Nat.is_eq(Nat.add(px, s), qx), vx && Nat.is_eq(Nat.add(py, s), qy), Game.North{},
        Pl.and_i(Bool.not(vy && Nat.is_eq(px, Nat.add(qx, r))), vx && Nat.is_eq(py, Nat.add(qy, r)),
          not_i(vy && Nat.is_eq(px, Nat.add(qx, r)), w => short(qy, r, py, s, e, Pl.and_l(vy, Nat.is_eq(px, Nat.add(qx, r)), w))),
          O.turned(ox, Nat.is_lt(px, Nat.add(qx, r)), Nat.is_lt(qx, Nat.add(px, s)), Nat.add(qy, r), py, {==}, z)))

# If p touches q on side d, q touches p on the other.
def flip_dir(p: B.Tile, q: B.Tile, d: Game.Rot, y: Yes(is_dir(B.touching(p, q), d))) -> Yes(is_dir(B.touching(q, p), B.back(d))):
  match p:
    case B.Tile{+pb, +px, +py, pr, pi, pt, pl}:
      match q:
        case B.Tile{+qb, +qx, +qy, qr, qi, qt, ql}:
          flip_rot(px, py, B.size(pb), qx, qy, B.size(qb), O.size_pos(qb), d, y)

# ---- At most one block on a side of a tile, and two on a side of a 2x2 ----

def side_of(+px: Nat, +py: Nat, +s: Nat, +qx: Nat, +qy: Nat, +r: Nat) -> Maybe<&2, Game.Rot>:
  M.toward(O.level(py, s, qy, r) && Nat.is_eq(qx, Nat.add(px, s)), O.level(px, s, qx, r) && Nat.is_eq(qy, Nat.add(py, s)),
    O.level(py, s, qy, r) && Nat.is_eq(Nat.add(qx, r), px), O.level(px, s, qx, r) && Nat.is_eq(Nat.add(qy, r), py))

# The cell o places along side d.
def cx(d: Game.Rot, +px: Nat, s: Nat, o: Nat) -> Nat:
  match d:
    case Game.East{}:
      Nat.add(px, s)
    case Game.North{}:
      Nat.add(o, px)
    case Game.West{}:
      A.pred(px)
    case Game.South{}:
      Nat.add(o, px)

def cy(d: Game.Rot, +py: Nat, s: Nat, o: Nat) -> Nat:
  match d:
    case Game.East{}:
      Nat.add(o, py)
    case Game.North{}:
      Nat.add(py, s)
    case Game.West{}:
      Nat.add(o, py)
    case Game.South{}:
      A.pred(py)

def begins(+p: Nat, +s: Nat, +q: Nat, +r: Nat, z: Yes(Nat.is_lt(0n, r)), e: Yes(Nat.is_eq(q, Nat.add(p, s)))) -> Yes(M.inside(Nat.add(p, s), q, r)):
  %O.same_nat(q, Nat.add(p, s), e) : Yes(M.inside(_, q, r))
  Pl.and_i(Nat.is_le(q, q), Nat.is_lt(q, Nat.add(q, r)), A.le_refl(q), Pl.add_pos(q, r, z))

# One of the o below s is on both.
def Along(-p: Nat, -s: Nat, -q: Nat, -r: Nat) -> Type:
  Yes(M.inside(p, q, r)) | (Yes(Nat.is_lt(1n, s)) & Yes(M.inside(1n+p, q, r)))

def along_go(+p: Nat, +q: Nat, +r: Nat, +y: Yes(O.level(p, 2n, q, r)), +z: Yes(Nat.is_lt(0n, r)), c: Yes(Nat.is_le(q, p)) | Yes(Nat.is_lt(p, q))) -> Along(p, 2n, q, r):
  match c:
    case Inl{a}:
      Inl{Pl.and_i(Nat.is_le(q, p), Nat.is_lt(p, Nat.add(q, r)), a, Pl.and_l(Nat.is_lt(p, Nat.add(q, r)), Nat.is_lt(q, Nat.add(p, 2n)), y))}
    case Inr{a}:
      Inr{({==}, Pl.and_i(Nat.is_le(q, 1n+p), Nat.is_lt(1n+p, Nat.add(q, r)),
        O.lt_succ_e(q, 1n+p, (%A.add_comm(p, 2n) : Yes(Nat.is_lt(q, _))
          Pl.and_r(Nat.is_lt(p, Nat.add(q, r)), Nat.is_lt(q, Nat.add(p, 2n)), y))),
        A.le_lt_trans(1n+p, q, Nat.add(q, r), A.succ_le_of_lt(p, q, a), Pl.add_pos(q, r, z))))}

def along(s: Nat, +p: Nat, +q: Nat, +r: Nat, +y: Yes(O.level(p, s, q, r)), +z: Yes(Nat.is_lt(0n, r)), k: Yes(Nat.is_lt(0n, s) && Nat.is_le(s, 2n))) -> Along(p, s, q, r):
  match s:
    case 0n:
      Empty.absurd(Along(p, 0n, q, r), A.false_true(k))
    case 1n:
      Inl{O.level_in(p, q, r, y)}
    case 2n:
      along_go(p, q, r, y, z, A.le_or_gt(q, p))
    case 3n+t:
      Empty.absurd(Along(p, 3n+t, q, r), A.false_true(k))

def cell_in(+qx: Nat, +qy: Nat, +r: Nat, +x: Nat, +y: Nat) -> Bool:
  M.inside(x, qx, r) && M.inside(y, qy, r)

def Cells(-d: Game.Rot, -px: Nat, -py: Nat, -s: Nat, -qx: Nat, -qy: Nat, -r: Nat) -> Type:
  Yes(cell_in(qx, qy, r, cx(d, px, s, 0n), cy(d, py, s, 0n))) | (Yes(Nat.is_lt(1n, s)) & Yes(cell_in(qx, qy, r, cx(d, px, s, 1n), cy(d, py, s, 1n))))

def on_x(+qx: Nat, +qy: Nat, +r: Nat, +x: Nat, +p: Nat, -s: Nat, a: Yes(M.inside(x, qx, r)), l: Along(p, s, qy, r)) ->
    Yes(cell_in(qx, qy, r, x, p)) | (Yes(Nat.is_lt(1n, s)) & Yes(cell_in(qx, qy, r, x, 1n+p))):
  match l:
    case Inl{b}:
      Inl{Pl.and_i(M.inside(x, qx, r), M.inside(p, qy, r), a, b)}
    case Inr{(k, b)}:
      Inr{(k, Pl.and_i(M.inside(x, qx, r), M.inside(1n+p, qy, r), a, b))}

def on_y(+qx: Nat, +qy: Nat, +r: Nat, +y: Nat, +p: Nat, -s: Nat, a: Yes(M.inside(y, qy, r)), l: Along(p, s, qx, r)) ->
    Yes(cell_in(qx, qy, r, p, y)) | (Yes(Nat.is_lt(1n, s)) & Yes(cell_in(qx, qy, r, 1n+p, y))):
  match l:
    case Inl{b}:
      Inl{Pl.and_i(M.inside(p, qx, r), M.inside(y, qy, r), b, a)}
    case Inr{(k, b)}:
      Inr{(k, Pl.and_i(M.inside(1n+p, qx, r), M.inside(y, qy, r), b, a))}

def cells_of(+px: Nat, +py: Nat, +s: Nat, +qx: Nat, +qy: Nat, +r: Nat, +zr: Yes(Nat.is_lt(0n, r)), +k: Yes(Nat.is_lt(0n, s) && Nat.is_le(s, 2n)), d: Game.Rot,
    y: Yes(is_dir(side_of(px, py, s, qx, qy, r), d))) -> Cells(d, px, py, s, qx, qy, r):
  match d:
    case Game.East{}:
      +a = {O.level(py, s, qy, r) && Nat.is_eq(qx, Nat.add(px, s)) : Bool}
      +z = {dir_e(a, O.level(px, s, qx, r) && Nat.is_eq(qy, Nat.add(py, s)), O.level(py, s, qy, r) && Nat.is_eq(Nat.add(qx, r), px), O.level(px, s, qx, r) && Nat.is_eq(Nat.add(qy, r), py), Game.East{}, y) : Yes(a)}
      on_x(qx, qy, r, Nat.add(px, s), py, s, begins(px, s, qx, r, zr, Pl.and_r(O.level(py, s, qy, r), Nat.is_eq(qx, Nat.add(px, s)), z)),
        along(s, py, qy, r, Pl.and_l(O.level(py, s, qy, r), Nat.is_eq(qx, Nat.add(px, s)), z), zr, k))
    case Game.North{}:
      +b = {O.level(px, s, qx, r) && Nat.is_eq(qy, Nat.add(py, s)) : Bool}
      +z = {dir_e(O.level(py, s, qy, r) && Nat.is_eq(qx, Nat.add(px, s)), b, O.level(py, s, qy, r) && Nat.is_eq(Nat.add(qx, r), px), O.level(px, s, qx, r) && Nat.is_eq(Nat.add(qy, r), py), Game.North{}, y) : Yes(b)}
      on_y(qx, qy, r, Nat.add(py, s), px, s, begins(py, s, qy, r, zr, Pl.and_r(O.level(px, s, qx, r), Nat.is_eq(qy, Nat.add(py, s)), z)),
        along(s, px, qx, r, Pl.and_l(O.level(px, s, qx, r), Nat.is_eq(qy, Nat.add(py, s)), z), zr, k))
    case Game.West{}:
      +c = {O.level(py, s, qy, r) && Nat.is_eq(Nat.add(qx, r), px) : Bool}
      +z = {dir_e(O.level(py, s, qy, r) && Nat.is_eq(qx, Nat.add(px, s)), O.level(px, s, qx, r) && Nat.is_eq(qy, Nat.add(py, s)), c, O.level(px, s, qx, r) && Nat.is_eq(Nat.add(qy, r), py), Game.West{}, y) : Yes(c)}
      on_x(qx, qy, r, A.pred(px), py, s, O.before_in(px, qx, r, zr, Pl.and_r(O.level(py, s, qy, r), Nat.is_eq(Nat.add(qx, r), px), z)),
        along(s, py, qy, r, Pl.and_l(O.level(py, s, qy, r), Nat.is_eq(Nat.add(qx, r), px), z), zr, k))
    case Game.South{}:
      +e = {O.level(px, s, qx, r) && Nat.is_eq(Nat.add(qy, r), py) : Bool}
      +z = {dir_e(O.level(py, s, qy, r) && Nat.is_eq(qx, Nat.add(px, s)), O.level(px, s, qx, r) && Nat.is_eq(qy, Nat.add(py, s)), O.level(py, s, qy, r) && Nat.is_eq(Nat.add(qx, r), px), e, Game.South{}, y) : Yes(e)}
      on_y(qx, qy, r, A.pred(py), px, s, O.before_in(py, qy, r, zr, Pl.and_r(O.level(px, s, qx, r), Nat.is_eq(Nat.add(qy, r), py), z)),
        along(s, px, qx, r, Pl.and_l(O.level(px, s, qx, r), Nat.is_eq(Nat.add(qy, r), py), z), zr, k))

# The blocks on side d of p.
def beside(ts: +List<B.Tile>, +p: B.Tile, +d: Game.Rot) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(O.bit(is_dir(B.touching(p, t), d)), beside(r, p, d))

# Cells counted twice for a wide block, once for a small one.
def reach(+ts: +List<B.Tile>, +px: Nat, +py: Nat, +s: Nat, +d: Game.Rot) -> Nat:
  Nat.add(O.cover(ts, cx(d, px, s, 0n), cy(d, py, s, 0n)), F.gate(Nat.is_lt(1n, s), O.cover(ts, cx(d, px, s, 1n), cy(d, py, s, 1n))))

def reach_go(w: Bool, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +n: Nat, +k: Nat, x: Yes(Nat.is_le(k, Nat.add(a, F.gate(w, b)))), y: Yes(Nat.is_le(n, Nat.add(c, F.gate(w, d))))) ->
    Yes(Nat.is_le(Nat.add(k, n), Nat.add(Nat.add(a, c), F.gate(w, Nat.add(b, d))))):
  match w:
    case True{}:
      %Pl.swap4(a, b, c, d) : Yes(Nat.is_le(Nat.add(k, n), _))
      A.add_le_add(k, Nat.add(a, b), n, Nat.add(c, d), x, y)
    case False{}:
      %Pl.swap4(a, 0n, c, 0n) : Yes(Nat.is_le(Nat.add(k, n), _))
      A.add_le_add(k, Nat.add(a, 0n), n, Nat.add(c, 0n), x, y)

def cells_two(+u: Bool, w: Bool, +v: Bool, f: Yes(u) | (Yes(w) & Yes(v))) -> Yes(Nat.is_le(1n, Nat.add(O.bit(u), F.gate(w, O.bit(v))))):
  match w f:
    case +w Inl{y}:
      A.le_trans(1n, O.bit(u), Nat.add(O.bit(u), F.gate(w, O.bit(v))), O.bit_i(u, y), A.le_add_r(O.bit(u), F.gate(w, O.bit(v))))
    case True{} Inr{(k, y)}:
      A.le_trans(1n, O.bit(v), Nat.add(O.bit(u), O.bit(v)), O.bit_i(v, y), A.le_add_l(O.bit(u), O.bit(v)))
    case False{} Inr{(k, y)}:
      Empty.absurd(Yes(Nat.is_le(1n, Nat.add(O.bit(u), 0n))), A.false_true(k))

def cells_one(b: Bool, +u: Bool, w: Bool, +v: Bool, f: Yes(b) -> Yes(u) | (Yes(w) & Yes(v))) -> Yes(Nat.is_le(O.bit(b), Nat.add(O.bit(u), F.gate(w, O.bit(v))))):
  match b:
    case False{}:
      A.zero_le(Nat.add(O.bit(u), F.gate(w, O.bit(v))))
    case True{}:
      cells_two(u, w, v, f({==}))

def side_reach(+px: Nat, +py: Nat, +pb: B.Block, +pr: Game.Rot, +pi: Maybe<&2, M.Item>, +po: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +k: Yes(Nat.is_le(B.size(pb), 2n)), +d: Game.Rot, t: B.Tile) ->
    Yes(Nat.is_le(O.bit(is_dir(B.touching(B.Tile{pb, px, py, pr, pi, po, pl}, t), d)),
      Nat.add(O.bit(B.covers(t, cx(d, px, B.size(pb), 0n), cy(d, py, B.size(pb), 0n))), F.gate(Nat.is_lt(1n, B.size(pb)), O.bit(B.covers(t, cx(d, px, B.size(pb), 1n), cy(d, py, B.size(pb), 1n))))))):
  match t:
    case B.Tile{+qb, +qx, +qy, qr, qi, qt, ql}:
      cells_one(is_dir(side_of(px, py, B.size(pb), qx, qy, B.size(qb)), d), cell_in(qx, qy, B.size(qb), cx(d, px, B.size(pb), 0n), cy(d, py, B.size(pb), 0n)),
        Nat.is_lt(1n, B.size(pb)), cell_in(qx, qy, B.size(qb), cx(d, px, B.size(pb), 1n), cy(d, py, B.size(pb), 1n)),
        y => cells_of(px, py, B.size(pb), qx, qy, B.size(qb), O.size_pos(qb), Pl.and_i(Nat.is_lt(0n, B.size(pb)), Nat.is_le(B.size(pb), 2n), O.size_pos(pb), k), d, y))

def beside_reach(ts: +List<B.Tile>, +px: Nat, +py: Nat, +pb: B.Block, +pr: Game.Rot, +pi: Maybe<&2, M.Item>, +po: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +k: Yes(Nat.is_le(B.size(pb), 2n)), +d: Game.Rot) ->
    Yes(Nat.is_le(beside(ts, B.Tile{pb, px, py, pr, pi, po, pl}, d), reach(ts, px, py, B.size(pb), d))):
  match ts:
    case Nil{}:
      A.zero_le(reach(Nil{}, px, py, B.size(pb), d))
    case Con{+t, +r}:
      +s = B.size(pb)
      reach_go(Nat.is_lt(1n, s), O.bit(B.covers(t, cx(d, px, s, 0n), cy(d, py, s, 0n))), O.bit(B.covers(t, cx(d, px, s, 1n), cy(d, py, s, 1n))),
        O.cover(r, cx(d, px, s, 0n), cy(d, py, s, 0n)), O.cover(r, cx(d, px, s, 1n), cy(d, py, s, 1n)), beside(r, B.Tile{pb, px, py, pr, pi, po, pl}, d),
        O.bit(is_dir(B.touching(B.Tile{pb, px, py, pr, pi, po, pl}, t), d)), side_reach(px, py, pb, pr, pi, po, pl, k, d, t), beside_reach(r, px, py, pb, pr, pi, po, pl, k, d))

def size_two(s: Nat, +a: Nat, +b: Nat, z: Yes(Nat.is_lt(0n, s)), x: Yes(Nat.is_le(a, 1n)), y: Yes(Nat.is_le(b, 1n))) -> Yes(Nat.is_le(Nat.add(a, F.gate(Nat.is_lt(1n, s), b)), s)):
  match s:
    case 0n:
      Empty.absurd(Yes(Nat.is_le(Nat.add(a, 0n), 0n)), A.false_true(z))
    case 1n:
      A.add_le_add(a, 1n, 0n, 0n, x, {==})
    case 2n++t:
      A.add_le_add(a, 1n, b, 1n+t, x, A.le_trans(b, 1n, 1n+t, y, A.zero_le(t)))

# Blocks that don't overlap: no more on a side of p than p is wide.
def beside_most(+ts: +List<B.Tile>, +a: Yes(B.apart(ts)), p: B.Tile, +d: Game.Rot, k: Yes(Nat.is_le(B.size(B.block_of(p)), 2n))) -> Yes(Nat.is_le(beside(ts, p, d), B.size(B.block_of(p)))):
  match p:
    case B.Tile{+pb, +px, +py, +pr, +pi, +po, +pl}:
      +s = B.size(pb)
      A.le_trans(beside(ts, B.Tile{pb, px, py, pr, pi, po, pl}, d), reach(ts, px, py, s, d), s, beside_reach(ts, px, py, pb, pr, pi, po, pl, k, d),
        size_two(s, O.cover(ts, cx(d, px, s, 0n), cy(d, py, s, 0n)), O.cover(ts, cx(d, px, s, 1n), cy(d, py, s, 1n)), O.size_pos(pb),
          O.cover_one(ts, cx(d, px, s, 0n), cy(d, py, s, 0n), a), O.cover_one(ts, cx(d, px, s, 1n), cy(d, py, s, 1n), a)))

# ---- Load and room ----

# Room for load on the sides of a block.
type Caps is Data:
  Caps{e: Nat, n: Nat, w: Nat, s: Nat}

def cap(c: Caps, d: Game.Rot) -> Nat:
  match c:
    case Caps{e, n, w, s}:
      match d:
        case Game.East{}:
          e
        case Game.North{}:
          n
        case Game.West{}:
          w
        case Game.South{}:
          s

def capm(c: Caps, m: Maybe<&2, Game.Rot>) -> Nat:
  match m:
    case None{}:
      0n
    case Some{d}:
      cap(c, d)

def caps_all(c: Caps) -> Nat:
  match c:
    case Caps{e, n, w, s}:
      Nat.add(Nat.add(e, n), Nat.add(w, s))

# What a tile hangs on a block with its raw items (a) and with its silicon (b).
def weight(k: Role, a: Bool, b: Bool) -> Nat:
  match k:
    case Oven{}:
      Nat.add(Nat.mul(3n, O.bit(a)), O.bit(b))
    case Open{}:
      Nat.mul(3n, O.bit(a && b))
    case o:
      0n

# A block i of the world w, the tile p. x: the block it hands its silicon to,
# taken to weigh kx, z: the one its raw items come from, taken to weigh kz.
type View is Data:
  View{w: World, i: Nat, p: B.Tile, c: Caps, kx: Nat, x: Maybe<&2, Nat>, kz: Nat, z: Maybe<&2, Nat>}

def site_in(w: World) -> Site:
  match w:
    case World{m, n, rs, ls}:
      m

def wt(+w: World, +i: Nat, +j: Nat, +q: B.Tile) -> Nat:
  weight(kd(site_in(w), j, q), is_it(source(w, j, q), i), is_it(way_out(w, j, q), i))

def extra(+kx: Nat, x: Maybe<&2, Nat>, +kz: Nat, z: Maybe<&2, Nat>, +j: Nat) -> Nat:
  Nat.add(F.gate(is_it(x, j), kx), F.gate(is_it(z, j), kz))

def load(+v: View, +j: Nat, +q: B.Tile) -> Nat:
  match v:
    case View{w, i, p, c, kx, x, kz, z}:
      Nat.add(wt(w, i, j, q), extra(kx, x, kz, z, j))

def room(+v: View, +j: Nat, +q: B.Tile) -> Nat:
  match v:
    case View{w, i, p, c, kx, x, kz, z}:
      capm(c, B.touching(p, q))

def viewed(v: View) -> +List<B.Tile>:
  match v:
    case View{w, i, p, c, kx, x, kz, z}:
      places(w)

def four_of(+e: Nat, +n: Nat, +w: Nat, +s: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat) -> Nat:
  Nat.add(Nat.add(Nat.mul(e, a), Nat.mul(n, b)), Nat.add(Nat.mul(w, c), Nat.mul(s, d)))

def four_add(+e: Nat, +n: Nat, +w: Nat, +s: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +a2: Nat, +b2: Nat, +c2: Nat, +d2: Nat) ->
    {Nat.add(four_of(e, n, w, s, a, b, c, d), four_of(e, n, w, s, a2, b2, c2, d2)) == four_of(e, n, w, s, Nat.add(a, a2), Nat.add(b, b2), Nat.add(c, c2), Nat.add(d, d2)) : Nat}:
  %Equal.sym(Nat, Nat.mul(e, Nat.add(a, a2)), Nat.add(Nat.mul(e, a), Nat.mul(e, a2)), A.mul_add(e, a, a2)) :
    {Nat.add(four_of(e, n, w, s, a, b, c, d), four_of(e, n, w, s, a2, b2, c2, d2)) == Nat.add(Nat.add(_, Nat.mul(n, Nat.add(b, b2))), Nat.add(Nat.mul(w, Nat.add(c, c2)), Nat.mul(s, Nat.add(d, d2)))) : Nat}
  %Equal.sym(Nat, Nat.mul(n, Nat.add(b, b2)), Nat.add(Nat.mul(n, b), Nat.mul(n, b2)), A.mul_add(n, b, b2)) :
    {Nat.add(four_of(e, n, w, s, a, b, c, d), four_of(e, n, w, s, a2, b2, c2, d2)) == Nat.add(Nat.add(Nat.add(Nat.mul(e, a), Nat.mul(e, a2)), _), Nat.add(Nat.mul(w, Nat.add(c, c2)), Nat.mul(s, Nat.add(d, d2)))) : Nat}
  %Equal.sym(Nat, Nat.mul(w, Nat.add(c, c2)), Nat.add(Nat.mul(w, c), Nat.mul(w, c2)), A.mul_add(w, c, c2)) :
    {Nat.add(four_of(e, n, w, s, a, b, c, d), four_of(e, n, w, s, a2, b2, c2, d2)) == Nat.add(Nat.add(Nat.add(Nat.mul(e, a), Nat.mul(e, a2)), Nat.add(Nat.mul(n, b), Nat.mul(n, b2))), Nat.add(_, Nat.mul(s, Nat.add(d, d2)))) : Nat}
  %Equal.sym(Nat, Nat.mul(s, Nat.add(d, d2)), Nat.add(Nat.mul(s, d), Nat.mul(s, d2)), A.mul_add(s, d, d2)) :
    {Nat.add(four_of(e, n, w, s, a, b, c, d), four_of(e, n, w, s, a2, b2, c2, d2)) == Nat.add(Nat.add(Nat.add(Nat.mul(e, a), Nat.mul(e, a2)), Nat.add(Nat.mul(n, b), Nat.mul(n, b2))), Nat.add(Nat.add(Nat.mul(w, c), Nat.mul(w, c2)), _)) : Nat}
  O.eight(Nat.mul(e, a), Nat.mul(n, b), Nat.mul(w, c), Nat.mul(s, d), Nat.mul(e, a2), Nat.mul(n, b2), Nat.mul(w, c2), Nat.mul(s, d2))

def four_ge(+e: Nat, +n: Nat, +w: Nat, +s: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +g: Nat,
    y: (Yes(Nat.is_le(g, Nat.mul(e, a))) | Yes(Nat.is_le(g, Nat.mul(n, b)))) | (Yes(Nat.is_le(g, Nat.mul(w, c))) | Yes(Nat.is_le(g, Nat.mul(s, d))))) -> Yes(Nat.is_le(g, four_of(e, n, w, s, a, b, c, d))):
  match y:
    case Inl{z}:
      O.le_sum(Nat.add(Nat.mul(e, a), Nat.mul(n, b)), Nat.add(Nat.mul(w, c), Nat.mul(s, d)), g, Inl{O.le_sum(Nat.mul(e, a), Nat.mul(n, b), g, z)})
    case Inr{z}:
      O.le_sum(Nat.add(Nat.mul(e, a), Nat.mul(n, b)), Nat.add(Nat.mul(w, c), Nat.mul(s, d)), g, Inr{O.le_sum(Nat.mul(w, c), Nat.mul(s, d), g, z)})

def cap_four(m: Maybe<&2, Game.Rot>, +e: Nat, +n: Nat, +w: Nat, +s: Nat) ->
    Yes(Nat.is_le(capm(Caps{e, n, w, s}, m), four_of(e, n, w, s, O.bit(is_dir(m, Game.East{})), O.bit(is_dir(m, Game.North{})), O.bit(is_dir(m, Game.West{})), O.bit(is_dir(m, Game.South{}))))):
  match m:
    case None{}:
      A.zero_le(four_of(e, n, w, s, 0n, 0n, 0n, 0n))
    case Some{d}:
      match d:
        case Game.East{}:
          four_ge(e, n, w, s, 1n, 0n, 0n, 0n, e, Inl{Inl{A.le_of_eq(e, Nat.mul(e, 1n), Equal.sym(Nat, Nat.mul(e, 1n), e, A.mul_one(e)))}})
        case Game.North{}:
          four_ge(e, n, w, s, 0n, 1n, 0n, 0n, n, Inl{Inr{A.le_of_eq(n, Nat.mul(n, 1n), Equal.sym(Nat, Nat.mul(n, 1n), n, A.mul_one(n)))}})
        case Game.West{}:
          four_ge(e, n, w, s, 0n, 0n, 1n, 0n, w, Inr{Inl{A.le_of_eq(w, Nat.mul(w, 1n), Equal.sym(Nat, Nat.mul(w, 1n), w, A.mul_one(w)))}})
        case Game.South{}:
          four_ge(e, n, w, s, 0n, 0n, 0n, 1n, s, Inr{Inr{A.le_of_eq(s, Nat.mul(s, 1n), Equal.sym(Nat, Nat.mul(s, 1n), s, A.mul_one(s)))}})

def room_sides(ts: +List<B.Tile>, +k: Nat, +o: World, +i: Nat, +p: B.Tile, +e: Nat, +n: Nat, +w: Nat, +s: Nat, +kx: Nat, +x: Maybe<&2, Nat>, +kz: Nat, +z: Maybe<&2, Nat>) ->
    Yes(Nat.is_le(sum(~View, ~room, View{o, i, p, Caps{e, n, w, s}, kx, x, kz, z}, ts, k),
      four_of(e, n, w, s, beside(ts, p, Game.East{}), beside(ts, p, Game.North{}), beside(ts, p, Game.West{}), beside(ts, p, Game.South{})))):
  match ts:
    case Nil{}:
      A.zero_le(four_of(e, n, w, s, 0n, 0n, 0n, 0n))
    case Con{+t, +r}:
      +m = B.touching(p, t)
      %four_add(e, n, w, s, O.bit(is_dir(m, Game.East{})), O.bit(is_dir(m, Game.North{})), O.bit(is_dir(m, Game.West{})), O.bit(is_dir(m, Game.South{})),
        beside(r, p, Game.East{}), beside(r, p, Game.North{}), beside(r, p, Game.West{}), beside(r, p, Game.South{})) :
        Yes(Nat.is_le(Nat.add(capm(Caps{e, n, w, s}, m), sum(~View, ~room, View{o, i, p, Caps{e, n, w, s}, kx, x, kz, z}, r, 1n+k)), _))
      A.add_le_add(capm(Caps{e, n, w, s}, m), four_of(e, n, w, s, O.bit(is_dir(m, Game.East{})), O.bit(is_dir(m, Game.North{})), O.bit(is_dir(m, Game.West{})), O.bit(is_dir(m, Game.South{}))),
        sum(~View, ~room, View{o, i, p, Caps{e, n, w, s}, kx, x, kz, z}, r, 1n+k), four_of(e, n, w, s, beside(r, p, Game.East{}), beside(r, p, Game.North{}), beside(r, p, Game.West{}), beside(r, p, Game.South{})),
        cap_four(m, e, n, w, s), room_sides(r, 1n+k, o, i, p, e, n, w, s, kx, x, kz, z))

def four_le(+e: Nat, +n: Nat, +w: Nat, +s: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +g: Nat, x: Yes(Nat.is_le(a, g)), y: Yes(Nat.is_le(b, g)), z: Yes(Nat.is_le(c, g)), t: Yes(Nat.is_le(d, g))) ->
    Yes(Nat.is_le(four_of(e, n, w, s, a, b, c, d), Nat.mul(caps_all(Caps{e, n, w, s}), g))):
  %Equal.sym(Nat, Nat.mul(Nat.add(Nat.add(e, n), Nat.add(w, s)), g), Nat.add(Nat.mul(Nat.add(e, n), g), Nat.mul(Nat.add(w, s), g)), A.add_mul(Nat.add(e, n), Nat.add(w, s), g)) :
    Yes(Nat.is_le(four_of(e, n, w, s, a, b, c, d), _))
  %Equal.sym(Nat, Nat.mul(Nat.add(e, n), g), Nat.add(Nat.mul(e, g), Nat.mul(n, g)), A.add_mul(e, n, g)) :
    Yes(Nat.is_le(four_of(e, n, w, s, a, b, c, d), Nat.add(_, Nat.mul(Nat.add(w, s), g))))
  %Equal.sym(Nat, Nat.mul(Nat.add(w, s), g), Nat.add(Nat.mul(w, g), Nat.mul(s, g)), A.add_mul(w, s, g)) :
    Yes(Nat.is_le(four_of(e, n, w, s, a, b, c, d), Nat.add(Nat.add(Nat.mul(e, g), Nat.mul(n, g)), _)))
  A.add_le_add(Nat.add(Nat.mul(e, a), Nat.mul(n, b)), Nat.add(Nat.mul(e, g), Nat.mul(n, g)), Nat.add(Nat.mul(w, c), Nat.mul(s, d)), Nat.add(Nat.mul(w, g), Nat.mul(s, g)),
    A.add_le_add(Nat.mul(e, a), Nat.mul(e, g), Nat.mul(n, b), Nat.mul(n, g), A.mul_le_mul_l(e, a, g, x), A.mul_le_mul_l(n, b, g, y)),
    A.add_le_add(Nat.mul(w, c), Nat.mul(w, g), Nat.mul(s, d), Nat.mul(s, g), A.mul_le_mul_l(w, c, g, z), A.mul_le_mul_l(s, d, g, t)))

def room_most(+w: World, +i: Nat, +p: B.Tile, c: Caps, +kx: Nat, +x: Maybe<&2, Nat>, +kz: Nat, +z: Maybe<&2, Nat>, +a: Yes(B.apart(places(w))), +k: Yes(Nat.is_le(B.size(B.block_of(p)), 2n))) ->
    Yes(Nat.is_le(sum(~View, ~room, View{w, i, p, c, kx, x, kz, z}, places(w), 0n), Nat.mul(caps_all(c), B.size(B.block_of(p))))):
  match c:
    case Caps{+e, +n, +u, +s}:
      +ts = places(w)
      A.le_trans(sum(~View, ~room, View{w, i, p, Caps{e, n, u, s}, kx, x, kz, z}, ts, 0n),
        four_of(e, n, u, s, beside(ts, p, Game.East{}), beside(ts, p, Game.North{}), beside(ts, p, Game.West{}), beside(ts, p, Game.South{})),
        Nat.mul(caps_all(Caps{e, n, u, s}), B.size(B.block_of(p))), room_sides(ts, 0n, w, i, p, e, n, u, s, kx, x, kz, z),
        four_le(e, n, u, s, beside(ts, p, Game.East{}), beside(ts, p, Game.North{}), beside(ts, p, Game.West{}), beside(ts, p, Game.South{}), B.size(B.block_of(p)),
          beside_most(ts, a, p, Game.East{}, k), beside_most(ts, a, p, Game.North{}, k), beside_most(ts, a, p, Game.West{}, k), beside_most(ts, a, p, Game.South{}, k)))

# The block a forest names is there.
def there(+all: +List<B.Tile>, m: Maybe<&2, Nat>) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{x}:
      O.some(O.at(all, x))

def there_go(~E: Data, ~f: @+e:E -> @+i:Nat -> @+t:B.Tile -> Bool, -e: E, +all: +List<B.Tile>, +x: Nat, s: Placed(~E, ~f, e, all, x)) -> Yes(O.some(O.at(all, x))):
  (+t, z) = s
  (h, w) = z
  %Equal.sym(Maybe<&2, B.Tile>, O.at(all, x), Some{t}, h) : Yes(O.some(_))
  {==}

def there_i(~E: Data, ~f: @+e:E -> @+i:Nat -> @+t:B.Tile -> Bool, -e: E, +all: +List<B.Tile>, m: Maybe<&2, Nat>, s: Picked(~E, ~f, e, all, m)) -> Yes(there(all, m)):
  match m:
    case None{}:
      {==}
    case Some{+x}:
      there_go(~E, ~f, e, all, x, s)

# How often a named block shows up in the list: once is enough.
def named(ts: +List<B.Tile>, +k: Nat, +m: Maybe<&2, Nat>, +g: Nat) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(F.gate(is_it(m, k), g), named(r, 1n+k, m, g))

def named_get(ts: +List<B.Tile>, +k: Nat, x: Nat, +g: Nat, y: Yes(O.some(O.at(ts, x)))) -> Yes(Nat.is_le(g, named(ts, k, Some{Nat.add(x, k)}, g))):
  match ts x:
    case Nil{} x:
      Empty.absurd(Yes(Nat.is_le(g, 0n)), A.false_true(y))
    case Con{t, +r} 0n:
      %Equal.sym(Bool, Nat.is_eq(k, k), True{}, A.is_eq_refl(k)) : Yes(Nat.is_le(g, Nat.add(F.gate(_, g), named(r, 1n+k, Some{k}, g))))
      A.le_add_r(g, named(r, 1n+k, Some{k}, g))
    case Con{t, +r} 1n++p:
      A.le_trans(g, named(r, 1n+k, Some{1n+Nat.add(p, k)}, g), Nat.add(F.gate(Nat.is_eq(1n+Nat.add(p, k), k), g), named(r, 1n+k, Some{1n+Nat.add(p, k)}, g)),
        (%A.add_succ(p, k) : Yes(Nat.is_le(g, named(r, 1n+k, Some{_}, g)))
         named_get(r, 1n+k, p, g, y)), A.le_add_l(F.gate(Nat.is_eq(1n+Nat.add(p, k), k), g), named(r, 1n+k, Some{1n+Nat.add(p, k)}, g)))

def named_all(+all: +List<B.Tile>, m: Maybe<&2, Nat>, +g: Nat, y: Yes(there(all, m))) -> Yes(Nat.is_le(F.gate(got(m), g), named(all, 0n, m, g))):
  match m:
    case None{}:
      A.zero_le(named(all, 0n, None{}, g))
    case Some{+x}:
      %A.add_zero(x) : Yes(Nat.is_le(g, named(all, 0n, Some{_}, g)))
      named_get(all, 0n, x, g, y)

# All that hangs on block i.
def hung(+w: World, +i: Nat, ts: +List<B.Tile>, +k: Nat) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{+t, r}:
      Nat.add(wt(w, i, k, t), hung(w, i, r, 1n+k))

def three_sums(+a: Nat, +b: Nat, +c: Nat, +x: Nat, +y: Nat, +z: Nat) ->
    {Nat.add(Nat.add(a, Nat.add(b, c)), Nat.add(x, Nat.add(y, z))) == Nat.add(Nat.add(a, x), Nat.add(Nat.add(b, y), Nat.add(c, z))) : Nat}:
  O.three_swap(a, b, c, x, y, z)

def load_sum(ts: +List<B.Tile>, +k: Nat, +w: World, +i: Nat, +p: B.Tile, +c: Caps, +kx: Nat, +x: Maybe<&2, Nat>, +kz: Nat, +z: Maybe<&2, Nat>) ->
    {sum(~View, ~load, View{w, i, p, c, kx, x, kz, z}, ts, k) == Nat.add(hung(w, i, ts, k), Nat.add(named(ts, k, x, kx), named(ts, k, z, kz))) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %three_sums(wt(w, i, k, t), F.gate(is_it(x, k), kx), F.gate(is_it(z, k), kz), hung(w, i, r, 1n+k), named(r, 1n+k, x, kx), named(r, 1n+k, z, kz)) :
        {sum(~View, ~load, View{w, i, p, c, kx, x, kz, z}, t <> r, k) == _ : Nat}
      Equal.cong(Nat, Nat, s => Nat.add(Nat.add(wt(w, i, k, t), extra(kx, x, kz, z, k)), s), sum(~View, ~load, View{w, i, p, c, kx, x, kz, z}, r, 1n+k),
        Nat.add(hung(w, i, r, 1n+k), Nat.add(named(r, 1n+k, x, kx), named(r, 1n+k, z, kz))), load_sum(r, 1n+k, w, i, p, c, kx, x, kz, z))

# If on every side the load fits the room, all of it does.
def fits(+w: World, +i: Nat, +p: B.Tile, +c: Caps, +kx: Nat, +x: Maybe<&2, Nat>, +kz: Nat, +z: Maybe<&2, Nat>, +a: Yes(B.apart(places(w))), +k: Yes(Nat.is_le(B.size(B.block_of(p)), 2n)),
    tx: Yes(there(places(w), x)), tz: Yes(there(places(w), z)),
    y: Yes(Nat.is_le(sum(~View, ~load, View{w, i, p, c, kx, x, kz, z}, places(w), 0n), sum(~View, ~room, View{w, i, p, c, kx, x, kz, z}, places(w), 0n)))) ->
    Yes(Nat.is_le(Nat.add(hung(w, i, places(w), 0n), Nat.add(F.gate(got(x), kx), F.gate(got(z), kz))), Nat.mul(caps_all(c), B.size(B.block_of(p))))):
  A.le_trans(Nat.add(hung(w, i, places(w), 0n), Nat.add(F.gate(got(x), kx), F.gate(got(z), kz))), sum(~View, ~load, View{w, i, p, c, kx, x, kz, z}, places(w), 0n), Nat.mul(caps_all(c), B.size(B.block_of(p))),
    (%Equal.sym(Nat, sum(~View, ~load, View{w, i, p, c, kx, x, kz, z}, places(w), 0n), Nat.add(hung(w, i, places(w), 0n), Nat.add(named(places(w), 0n, x, kx), named(places(w), 0n, z, kz))),
      load_sum(places(w), 0n, w, i, p, c, kx, x, kz, z)) : Yes(Nat.is_le(Nat.add(hung(w, i, places(w), 0n), Nat.add(F.gate(got(x), kx), F.gate(got(z), kz))), _))
     A.add_le_add_l(hung(w, i, places(w), 0n), Nat.add(F.gate(got(x), kx), F.gate(got(z), kz)), Nat.add(named(places(w), 0n, x, kx), named(places(w), 0n, z, kz)),
       A.add_le_add(F.gate(got(x), kx), named(places(w), 0n, x, kx), F.gate(got(z), kz), named(places(w), 0n, z, kz), named_all(places(w), x, kx, tx), named_all(places(w), z, kz, tz)))),
    A.le_trans(sum(~View, ~load, View{w, i, p, c, kx, x, kz, z}, places(w), 0n), sum(~View, ~room, View{w, i, p, c, kx, x, kz, z}, places(w), 0n), Nat.mul(caps_all(c), B.size(B.block_of(p))),
      y, room_most(w, i, p, c, kx, x, kz, z, a, k)))

# ---- What may hand what to what ----

def is_span(b: B.Block) -> Bool:
  match b:
    case B.Bridge{}:
      True{}
    case B.Phase{}:
      True{}
    case o:
      False{}

def span_both(b: B.Block, c: B.Block, y: Yes(B.same_span(b, c))) -> Yes(is_span(b) && is_span(c)):
  match b:
    case B.Smelter{}:
      Empty.absurd(Yes(False{}), A.false_true(y))
    case B.Node{}:
      Empty.absurd(Yes(False{}), A.false_true(y))
    case B.Conveyor{}:
      Empty.absurd(Yes(False{}), A.false_true(y))
    case B.Titanium{}:
      Empty.absurd(Yes(False{}), A.false_true(y))
    case B.Armored{}:
      Empty.absurd(Yes(False{}), A.false_true(y))
    case B.Plastanium{}:
      Empty.absurd(Yes(False{}), A.false_true(y))
    case B.Junction{}:
      Empty.absurd(Yes(False{}), A.false_true(y))
    case B.Sorter{}:
      Empty.absurd(Yes(False{}), A.false_true(y))
    case B.Inverted{}:
      Empty.absurd(Yes(False{}), A.false_true(y))
    case B.Router{}:
      Empty.absurd(Yes(False{}), A.false_true(y))
    case B.Distributor{}:
      Empty.absurd(Yes(False{}), A.false_true(y))
    case B.Overflow{}:
      Empty.absurd(Yes(False{}), A.false_true(y))
    case B.Underflow{}:
      Empty.absurd(Yes(False{}), A.false_true(y))
    case B.Unloader{}:
      Empty.absurd(Yes(False{}), A.false_true(y))
    case B.Driver{}:
      Empty.absurd(Yes(False{}), A.false_true(y))
    case B.Void{}:
      Empty.absurd(Yes(False{}), A.false_true(y))
    case B.Bridge{}:
      match c:
        case B.Smelter{}:
          Empty.absurd(Yes(is_span(B.Smelter{})), A.false_true(y))
        case B.Node{}:
          Empty.absurd(Yes(is_span(B.Node{})), A.false_true(y))
        case B.Conveyor{}:
          Empty.absurd(Yes(is_span(B.Conveyor{})), A.false_true(y))
        case B.Titanium{}:
          Empty.absurd(Yes(is_span(B.Titanium{})), A.false_true(y))
        case B.Armored{}:
          Empty.absurd(Yes(is_span(B.Armored{})), A.false_true(y))
        case B.Plastanium{}:
          Empty.absurd(Yes(is_span(B.Plastanium{})), A.false_true(y))
        case B.Junction{}:
          Empty.absurd(Yes(is_span(B.Junction{})), A.false_true(y))
        case B.Phase{}:
          Empty.absurd(Yes(is_span(B.Phase{})), A.false_true(y))
        case B.Sorter{}:
          Empty.absurd(Yes(is_span(B.Sorter{})), A.false_true(y))
        case B.Inverted{}:
          Empty.absurd(Yes(is_span(B.Inverted{})), A.false_true(y))
        case B.Router{}:
          Empty.absurd(Yes(is_span(B.Router{})), A.false_true(y))
        case B.Distributor{}:
          Empty.absurd(Yes(is_span(B.Distributor{})), A.false_true(y))
        case B.Overflow{}:
          Empty.absurd(Yes(is_span(B.Overflow{})), A.false_true(y))
        case B.Underflow{}:
          Empty.absurd(Yes(is_span(B.Underflow{})), A.false_true(y))
        case B.Unloader{}:
          Empty.absurd(Yes(is_span(B.Unloader{})), A.false_true(y))
        case B.Driver{}:
          Empty.absurd(Yes(is_span(B.Driver{})), A.false_true(y))
        case B.Void{}:
          Empty.absurd(Yes(is_span(B.Void{})), A.false_true(y))
        case B.Bridge{}:
          {==}
    case B.Phase{}:
      match c:
        case B.Smelter{}:
          Empty.absurd(Yes(is_span(B.Smelter{})), A.false_true(y))
        case B.Node{}:
          Empty.absurd(Yes(is_span(B.Node{})), A.false_true(y))
        case B.Conveyor{}:
          Empty.absurd(Yes(is_span(B.Conveyor{})), A.false_true(y))
        case B.Titanium{}:
          Empty.absurd(Yes(is_span(B.Titanium{})), A.false_true(y))
        case B.Armored{}:
          Empty.absurd(Yes(is_span(B.Armored{})), A.false_true(y))
        case B.Plastanium{}:
          Empty.absurd(Yes(is_span(B.Plastanium{})), A.false_true(y))
        case B.Junction{}:
          Empty.absurd(Yes(is_span(B.Junction{})), A.false_true(y))
        case B.Bridge{}:
          Empty.absurd(Yes(is_span(B.Bridge{})), A.false_true(y))
        case B.Sorter{}:
          Empty.absurd(Yes(is_span(B.Sorter{})), A.false_true(y))
        case B.Inverted{}:
          Empty.absurd(Yes(is_span(B.Inverted{})), A.false_true(y))
        case B.Router{}:
          Empty.absurd(Yes(is_span(B.Router{})), A.false_true(y))
        case B.Distributor{}:
          Empty.absurd(Yes(is_span(B.Distributor{})), A.false_true(y))
        case B.Overflow{}:
          Empty.absurd(Yes(is_span(B.Overflow{})), A.false_true(y))
        case B.Underflow{}:
          Empty.absurd(Yes(is_span(B.Underflow{})), A.false_true(y))
        case B.Unloader{}:
          Empty.absurd(Yes(is_span(B.Unloader{})), A.false_true(y))
        case B.Driver{}:
          Empty.absurd(Yes(is_span(B.Driver{})), A.false_true(y))
        case B.Void{}:
          Empty.absurd(Yes(is_span(B.Void{})), A.false_true(y))
        case B.Phase{}:
          {==}

def way_or_e(b: Bool, -k: Nat, -d: Game.Rot, -j: Nat, y: Yes(beamed(B.way_or(b, B.Way{k, d}), j))) -> Yes(b) & Yes(Nat.is_eq(k, j)):
  match b:
    case True{}:
      ({==}, y)
    case False{}:
      Empty.absurd(Yes(False{}) & Yes(Nat.is_eq(k, j)), A.false_true(y))

def beam_at(+all: +List<B.Tile>, +j: Nat, +q: B.Tile, +a: Here(all, j, q), +k: Nat, +t: B.Tile, h: Here(all, k, t), +b: B.Block, z: Yes(B.same_span(b, B.block_of(t))) & Yes(Nat.is_eq(k, j))) ->
    Yes(B.same_span(b, B.block_of(q))):
  (y, e) = z
  %same_here(all, k, j, t, q, h, a, O.same_nat(k, j, e)) : Yes(B.same_span(b, B.block_of(_)))
  y

def beam_first(+b: Bool, -c: Bool, -e: Bool, z: Yes(b && c) & Yes(e)) -> Yes(b) & Yes(e):
  (x, y) = z
  (Pl.and_l(b, c, x), y)

def beam_hit(+all: +List<B.Tile>, s: Maybe<&2, B.Spot>, +tx: Nat, +ty: Nat, f: O.Found(all, s, tx, ty), +b: B.Block, +x: Nat, +y: Nat, +j: Nat, +q: B.Tile, +a: Here(all, j, q),
    z: Yes(beamed(B.link_hit(s, b, x, y, tx, ty), j))) -> Yes(B.same_span(b, B.block_of(q))):
  match s:
    case None{}:
      Empty.absurd(Yes(B.same_span(b, B.block_of(q))), A.false_true(z))
    case Some{B.Spot{+k, B.Tile{+qb, +qx, +qy, +qrot, +qitem, +qto, +qlinks}}}:
      (h, c) = f
      +rest = {Nat.is_eq(qx, tx) && (Nat.is_eq(qy, ty) &&
        ((Nat.is_eq(x, tx) || Nat.is_eq(y, ty)) && (Nat.is_le(B.dist(x, tx), B.reach(b)) &&
        (Nat.is_le(B.dist(y, ty), B.reach(b)) && Bool.not(B.points_at(qto, x, y)))))) : Bool}
      beam_at(all, j, q, a, k, B.Tile{qb, qx, qy, qrot, qitem, qto, qlinks}, h, b,
        beam_first(B.same_span(b, qb), rest, Nat.is_eq(k, j), way_or_e(B.same_span(b, qb) && rest, k, B.link_dir(x, y, tx, ty), j, z)))

# A link goes from a bridge to a bridge.
def beam_span(+all: +List<B.Tile>, p: B.Tile, +j: Nat, +q: B.Tile, +a: Here(all, j, q), z: Yes(beamed(B.link_way(all, p), j))) -> Yes(is_span(B.block_of(p)) && is_span(B.block_of(q))):
  match p:
    case B.Tile{+b, +x, +y, r, i, o, l}:
      match o:
        case None{}:
          Empty.absurd(Yes(is_span(b) && is_span(B.block_of(q))), A.false_true(z))
        case Some{Game.Link{+tx, +ty}}:
          span_both(b, B.block_of(q), beam_hit(all, B.find(all, 0n, tx, ty), tx, ty, O.found(all, 0n, all, tx, ty, {==}), b, x, y, j, q, a, z))

# Blocks that hang things on others: smelters and the open blocks.
def heavy(+k: Role) -> Bool:
  is_oven(k) || is_open(k)

def light_link(w: Maybe<&2, B.Way>) -> Yes(Bool.not(heavy(kind_link(w)))):
  match w:
    case None{}:
      {==}
    case Some{x}:
      {==}

def light_dock(w: B.Dock) -> Yes(Bool.not(heavy(kind_dock(w)))):
  match w:
    case B.Loads{}:
      {==}
    case B.Hauls{}:
      {==}
    case B.Unloads{}:
      {==}

def span_light(b: B.Block, d: B.Dock, w: Maybe<&2, B.Way>, y: Yes(is_span(b))) -> Yes(Bool.not(heavy(role(b, d, w)))):
  match b:
    case B.Smelter{}:
      Empty.absurd(Yes(Bool.not(heavy(role(B.Smelter{}, d, w)))), A.false_true(y))
    case B.Node{}:
      Empty.absurd(Yes(Bool.not(heavy(role(B.Node{}, d, w)))), A.false_true(y))
    case B.Conveyor{}:
      Empty.absurd(Yes(Bool.not(heavy(role(B.Conveyor{}, d, w)))), A.false_true(y))
    case B.Titanium{}:
      Empty.absurd(Yes(Bool.not(heavy(role(B.Titanium{}, d, w)))), A.false_true(y))
    case B.Armored{}:
      Empty.absurd(Yes(Bool.not(heavy(role(B.Armored{}, d, w)))), A.false_true(y))
    case B.Plastanium{}:
      Empty.absurd(Yes(Bool.not(heavy(role(B.Plastanium{}, d, w)))), A.false_true(y))
    case B.Junction{}:
      Empty.absurd(Yes(Bool.not(heavy(role(B.Junction{}, d, w)))), A.false_true(y))
    case B.Sorter{}:
      Empty.absurd(Yes(Bool.not(heavy(role(B.Sorter{}, d, w)))), A.false_true(y))
    case B.Inverted{}:
      Empty.absurd(Yes(Bool.not(heavy(role(B.Inverted{}, d, w)))), A.false_true(y))
    case B.Router{}:
      Empty.absurd(Yes(Bool.not(heavy(role(B.Router{}, d, w)))), A.false_true(y))
    case B.Distributor{}:
      Empty.absurd(Yes(Bool.not(heavy(role(B.Distributor{}, d, w)))), A.false_true(y))
    case B.Overflow{}:
      Empty.absurd(Yes(Bool.not(heavy(role(B.Overflow{}, d, w)))), A.false_true(y))
    case B.Underflow{}:
      Empty.absurd(Yes(Bool.not(heavy(role(B.Underflow{}, d, w)))), A.false_true(y))
    case B.Unloader{}:
      Empty.absurd(Yes(Bool.not(heavy(role(B.Unloader{}, d, w)))), A.false_true(y))
    case B.Driver{}:
      Empty.absurd(Yes(Bool.not(heavy(role(B.Driver{}, d, w)))), A.false_true(y))
    case B.Void{}:
      Empty.absurd(Yes(Bool.not(heavy(role(B.Void{}, d, w)))), A.false_true(y))
    case B.Bridge{}:
      light_link(w)
    case B.Phase{}:
      light_link(w)

def yes_no(b: Bool, y: Yes(b), n: Yes(Bool.not(b))) -> Empty:
  match b:
    case True{}:
      A.false_true(n)
    case False{}:
      A.false_true(y)

# ---- Both ways ----

def same_rot_refl(d: Game.Rot) -> Yes(P.same_rot(d, d)):
  match d:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def same_rot_e(d: Game.Rot, e: Game.Rot, y: Yes(P.same_rot(d, e))) -> {d == e : Game.Rot}:
  match d e:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      Empty.absurd({Game.East{} == Game.North{} : Game.Rot}, A.false_true(y))
    case Game.East{} Game.West{}:
      Empty.absurd({Game.East{} == Game.West{} : Game.Rot}, A.false_true(y))
    case Game.East{} Game.South{}:
      Empty.absurd({Game.East{} == Game.South{} : Game.Rot}, A.false_true(y))
    case Game.North{} Game.East{}:
      Empty.absurd({Game.North{} == Game.East{} : Game.Rot}, A.false_true(y))
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      Empty.absurd({Game.North{} == Game.West{} : Game.Rot}, A.false_true(y))
    case Game.North{} Game.South{}:
      Empty.absurd({Game.North{} == Game.South{} : Game.Rot}, A.false_true(y))
    case Game.West{} Game.East{}:
      Empty.absurd({Game.West{} == Game.East{} : Game.Rot}, A.false_true(y))
    case Game.West{} Game.North{}:
      Empty.absurd({Game.West{} == Game.North{} : Game.Rot}, A.false_true(y))
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      Empty.absurd({Game.West{} == Game.South{} : Game.Rot}, A.false_true(y))
    case Game.South{} Game.East{}:
      Empty.absurd({Game.South{} == Game.East{} : Game.Rot}, A.false_true(y))
    case Game.South{} Game.North{}:
      Empty.absurd({Game.South{} == Game.North{} : Game.Rot}, A.false_true(y))
    case Game.South{} Game.West{}:
      Empty.absurd({Game.South{} == Game.West{} : Game.Rot}, A.false_true(y))
    case Game.South{} Game.South{}:
      {==}

def mback(m: Maybe<&2, Game.Rot>) -> Maybe<&2, Game.Rot>:
  match m:
    case None{}:
      None{}
    case Some{d}:
      Some{B.back(d)}

def back_go(m: Maybe<&2, Game.Rot>, n: Maybe<&2, Game.Rot>, f: @d: Game.Rot -> Yes(is_dir(m, d)) -> Yes(is_dir(n, B.back(d))),
    g: @d: Game.Rot -> Yes(is_dir(n, d)) -> Yes(is_dir(m, B.back(d)))) -> {n == mback(m) : Maybe<&2, Game.Rot>}:
  match m n:
    case None{} None{}:
      {==}
    case None{} Some{+d}:
      Empty.absurd({Some{d} == None{} : Maybe<&2, Game.Rot>}, A.false_true(g(d, same_rot_refl(d))))
    case Some{+d} None{}:
      Empty.absurd({None{} == Some{B.back(d)} : Maybe<&2, Game.Rot>}, A.false_true(f(d, same_rot_refl(d))))
    case Some{+d} Some{+e}:
      Equal.cong(Game.Rot, Maybe<&2, Game.Rot>, x => Some{x}, e, B.back(d), same_rot_e(e, B.back(d), f(d, same_rot_refl(d))))

def back_touch(+p: B.Tile, +q: B.Tile) -> {B.touching(q, p) == mback(B.touching(p, q)) : Maybe<&2, Game.Rot>}:
  back_go(B.touching(p, q), B.touching(q, p), d => y => flip_dir(p, q, d, y), d => y => flip_dir(q, p, d, y))

# What a block p may hand to one beside it on side m, and take from there.
def out(k: Role, +r: Game.Rot, o: B.Sides, u: Bool, m: Maybe<&2, Game.Rot>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{+d}:
      +l = k
      gives(l, d, r, o, u) || shoves(l, d, r)

def inn(k: Role, r: Game.Rot, m: Maybe<&2, Game.Rot>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{d}:
      takes(k, B.back(d), r)

def out_go(+a: Bool, b: Bool, c: Bool, y: Yes((a && b) || c)) -> Yes(a || c):
  match a b c:
    case a b True{}:
      O.or_r(a, True{}, {==})
    case True{} True{} False{}:
      {==}
    case True{} False{} False{}:
      {==}
    case False{} True{} False{}:
      y
    case False{} False{} False{}:
      y

def aside_out(m: Maybe<&2, Game.Rot>, +kp: Role, +rp: Game.Rot, +o: B.Sides, +kq: Role, +rq: Game.Rot, +u: Bool, y: Yes(aside(m, kp, rp, o, kq, rq, u))) -> Yes(out(kp, rp, o, u, m)):
  match m:
    case None{}:
      y
    case Some{+d}:
      out_go(gives(kp, d, rp, o, u), takes(kq, d, rq), shoves(kp, d, rp), y)

def or_false(b: Bool, y: Yes(b || False{})) -> Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      y

def in_go(a: Bool, +b: Bool, t: Bool, c: Bool, y: Yes((a && b) || (t && c)), n: Yes(Bool.not(t))) -> Yes(b):
  match a t:
    case a True{}:
      Empty.absurd(Yes(b), A.false_true(n))
    case True{} False{}:
      or_false(b, y)
    case False{} False{}:
      Empty.absurd(Yes(b), A.false_true(y))

def aside_in(m: Maybe<&2, Game.Rot>, +kp: Role, +rp: Game.Rot, +o: B.Sides, +kq: Role, +rq: Game.Rot, +u: Bool, n: Yes(Bool.not(is_tray(kq))), y: Yes(aside(mback(m), kq, rq, o, kp, rp, u))) -> Yes(inn(kp, rp, m)):
  match m:
    case None{}:
      y
    case Some{+d}:
      in_go(gives(kq, B.back(d), rq, o, u), takes(kp, B.back(d), rp), is_tray(kq), P.same_rot(rq, B.back(d)), y, n)

def heavy_tray(k: Role, y: Yes(heavy(k))) -> Yes(Bool.not(is_tray(k))):
  match k:
    case Belt{}:
      {==}
    case Oven{}:
      {==}
    case Open{}:
      {==}
    case Beam{}:
      {==}
    case End{}:
      {==}
    case Load{}:
      y
    case Haul{}:
      y
    case Drop{}:
      {==}
    case Sink{}:
      {==}
    case Dead{}:
      {==}

def kd_span(m: Site, +i: Nat, +p: B.Tile, y: Yes(is_span(B.block_of(p)))) -> Yes(Bool.not(heavy(kd(m, i, p)))):
  match m:
    case Site{+all, ds}:
      span_light(B.block_of(p), B.dock_at(ds, Some{i}), B.link_way(all, p), y)

def link_span(m: Site, +p: B.Tile, +j: Nat, +q: B.Tile, a: Here(all_of(m), j, q), y: Yes(beamed(link(m, p), j))) -> Yes(is_span(B.block_of(p)) && is_span(B.block_of(q))):
  match m:
    case Site{+all, ds}:
      beam_span(all, p, j, q, a, y)

# To a heavy block things go over a side only, and from one too.
def out_case(+m: Site, +i: Nat, +p: B.Tile, +j: Nat, +q: B.Tile, a: Here(all_of(m), j, q), h: Yes(heavy(kd(m, j, q))),
    y: Yes(aside(B.touching(p, q), kd(m, i, p), B.rot_of(p), open_at(m, i), kd(m, j, q), B.rot_of(q), is_unl(B.block_of(q)))) | Yes(beamed(link(m, p), j))) ->
    Yes(out(kd(m, i, p), B.rot_of(p), open_at(m, i), is_unl(B.block_of(q)), B.touching(p, q))):
  match y:
    case Inl{z}:
      aside_out(B.touching(p, q), kd(m, i, p), B.rot_of(p), open_at(m, i), kd(m, j, q), B.rot_of(q), is_unl(B.block_of(q)), z)
    case Inr{z}:
      Empty.absurd(Yes(out(kd(m, i, p), B.rot_of(p), open_at(m, i), is_unl(B.block_of(q)), B.touching(p, q))),
        yes_no(heavy(kd(m, j, q)), h, kd_span(m, j, q, Pl.and_r(is_span(B.block_of(p)), is_span(B.block_of(q)), link_span(m, p, j, q, a, z)))))

def hands_out(+m: Site, +i: Nat, +p: B.Tile, +j: Nat, +q: B.Tile, a: Here(all_of(m), j, q), h: Yes(heavy(kd(m, j, q))), y: Yes(hands(m, i, p, j, q))) ->
    Yes(out(kd(m, i, p), B.rot_of(p), open_at(m, i), is_unl(B.block_of(q)), B.touching(p, q))):
  out_case(m, i, p, j, q, a, h, O.or_e(aside(B.touching(p, q), kd(m, i, p), B.rot_of(p), open_at(m, i), kd(m, j, q), B.rot_of(q), is_unl(B.block_of(q))), beamed(link(m, p), j), y))

def in_case(+m: Site, +i: Nat, +p: B.Tile, +j: Nat, +q: B.Tile, a: Here(all_of(m), i, p), +h: Yes(heavy(kd(m, j, q))),
    y: Yes(aside(B.touching(q, p), kd(m, j, q), B.rot_of(q), open_at(m, j), kd(m, i, p), B.rot_of(p), is_unl(B.block_of(p)))) | Yes(beamed(link(m, q), i))) ->
    Yes(inn(kd(m, i, p), B.rot_of(p), B.touching(p, q))):
  match y:
    case Inl{z}:
      aside_in(B.touching(p, q), kd(m, i, p), B.rot_of(p), open_at(m, j), kd(m, j, q), B.rot_of(q), is_unl(B.block_of(p)), heavy_tray(kd(m, j, q), h),
        (%back_touch(p, q) : Yes(aside(_, kd(m, j, q), B.rot_of(q), open_at(m, j), kd(m, i, p), B.rot_of(p), is_unl(B.block_of(p))))
         z))
    case Inr{z}:
      Empty.absurd(Yes(inn(kd(m, i, p), B.rot_of(p), B.touching(p, q))),
        yes_no(heavy(kd(m, j, q)), h, kd_span(m, j, q, Pl.and_l(is_span(B.block_of(q)), is_span(B.block_of(p)), link_span(m, q, i, p, a, z)))))


def hands_in(+m: Site, +i: Nat, +p: B.Tile, +j: Nat, +q: B.Tile, a: Here(all_of(m), i, p), +h: Yes(heavy(kd(m, j, q))), y: Yes(hands(m, j, q, i, p))) ->
    Yes(inn(kd(m, i, p), B.rot_of(p), B.touching(p, q))):
  in_case(m, i, p, j, q, a, h, O.or_e(aside(B.touching(q, p), kd(m, j, q), B.rot_of(q), open_at(m, j), kd(m, i, p), B.rot_of(p), is_unl(B.block_of(p))), beamed(link(m, q), i), y))
# ---- Load against room, kind by kind ----

def both_most(kq: Role, a: Bool, b: Bool, x: Bool, z: Bool, m: Maybe<&2, Game.Rot>,
    fa: Yes(heavy(kq)) -> Yes(a) -> Yes(B.is_side(m)), fb: Yes(heavy(kq)) -> Yes(b) -> Yes(B.is_side(m)), fx: Yes(x) -> Yes(B.is_side(m)), fo: Yes(x) -> Yes(Bool.not(is_oven(kq))), fz: Yes(z) -> Yes(B.is_side(m)), ra: Yes(a) -> Yes(z) -> Empty, rb: Yes(b) -> Yes(x) -> Empty, dd: Yes(x) -> Yes(z) -> Empty) ->
    Yes(Nat.is_le(Nat.add(weight(kq, a, b), Nat.add(F.gate(x, 4n), F.gate(z, 3n))), capm(Caps{4n, 4n, 4n, 4n}, m))):
  match kq a b x z m:
    case Belt{} a b True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(7n, 0n)), A.false_true(fx({==})))
    case Belt{} a b True{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Belt{} a b True{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Belt{} a b True{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Belt{} a b True{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Belt{} a b True{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fx({==})))
    case Belt{} a b True{} False{} Some{Game.East{}}:
      {==}
    case Belt{} a b True{} False{} Some{Game.North{}}:
      {==}
    case Belt{} a b True{} False{} Some{Game.West{}}:
      {==}
    case Belt{} a b True{} False{} Some{Game.South{}}:
      {==}
    case Belt{} a b False{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fz({==})))
    case Belt{} a b False{} True{} Some{Game.East{}}:
      {==}
    case Belt{} a b False{} True{} Some{Game.North{}}:
      {==}
    case Belt{} a b False{} True{} Some{Game.West{}}:
      {==}
    case Belt{} a b False{} True{} Some{Game.South{}}:
      {==}
    case Belt{} a b False{} False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Oven{} True{} True{} True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(11n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} True{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(11n, 4n)), A.false_true(fo({==})))
    case Oven{} True{} True{} True{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(11n, 4n)), A.false_true(fo({==})))
    case Oven{} True{} True{} True{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(11n, 4n)), A.false_true(fo({==})))
    case Oven{} True{} True{} True{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(11n, 4n)), A.false_true(fo({==})))
    case Oven{} True{} True{} True{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(8n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} True{} False{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(8n, 4n)), A.false_true(fo({==})))
    case Oven{} True{} True{} True{} False{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(8n, 4n)), A.false_true(fo({==})))
    case Oven{} True{} True{} True{} False{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(8n, 4n)), A.false_true(fo({==})))
    case Oven{} True{} True{} True{} False{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(8n, 4n)), A.false_true(fo({==})))
    case Oven{} True{} True{} False{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(7n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} False{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), ra({==}, {==}))
    case Oven{} True{} True{} False{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), ra({==}, {==}))
    case Oven{} True{} True{} False{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), ra({==}, {==}))
    case Oven{} True{} True{} False{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), ra({==}, {==}))
    case Oven{} True{} True{} False{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} False{} False{} Some{Game.East{}}:
      {==}
    case Oven{} True{} True{} False{} False{} Some{Game.North{}}:
      {==}
    case Oven{} True{} True{} False{} False{} Some{Game.West{}}:
      {==}
    case Oven{} True{} True{} False{} False{} Some{Game.South{}}:
      {==}
    case Oven{} True{} False{} True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(10n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} True{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(10n, 4n)), A.false_true(fo({==})))
    case Oven{} True{} False{} True{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(10n, 4n)), A.false_true(fo({==})))
    case Oven{} True{} False{} True{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(10n, 4n)), A.false_true(fo({==})))
    case Oven{} True{} False{} True{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(10n, 4n)), A.false_true(fo({==})))
    case Oven{} True{} False{} True{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(7n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} True{} False{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), A.false_true(fo({==})))
    case Oven{} True{} False{} True{} False{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), A.false_true(fo({==})))
    case Oven{} True{} False{} True{} False{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), A.false_true(fo({==})))
    case Oven{} True{} False{} True{} False{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), A.false_true(fo({==})))
    case Oven{} True{} False{} False{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(6n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} False{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(6n, 4n)), ra({==}, {==}))
    case Oven{} True{} False{} False{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(6n, 4n)), ra({==}, {==}))
    case Oven{} True{} False{} False{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(6n, 4n)), ra({==}, {==}))
    case Oven{} True{} False{} False{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(6n, 4n)), ra({==}, {==}))
    case Oven{} True{} False{} False{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} False{} False{} Some{Game.East{}}:
      {==}
    case Oven{} True{} False{} False{} False{} Some{Game.North{}}:
      {==}
    case Oven{} True{} False{} False{} False{} Some{Game.West{}}:
      {==}
    case Oven{} True{} False{} False{} False{} Some{Game.South{}}:
      {==}
    case Oven{} False{} True{} True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(8n, 0n)), A.false_true(fb({==}, {==})))
    case Oven{} False{} True{} True{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(8n, 4n)), A.false_true(fo({==})))
    case Oven{} False{} True{} True{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(8n, 4n)), A.false_true(fo({==})))
    case Oven{} False{} True{} True{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(8n, 4n)), A.false_true(fo({==})))
    case Oven{} False{} True{} True{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(8n, 4n)), A.false_true(fo({==})))
    case Oven{} False{} True{} True{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(5n, 0n)), A.false_true(fb({==}, {==})))
    case Oven{} False{} True{} True{} False{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(5n, 4n)), A.false_true(fo({==})))
    case Oven{} False{} True{} True{} False{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(5n, 4n)), A.false_true(fo({==})))
    case Oven{} False{} True{} True{} False{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(5n, 4n)), A.false_true(fo({==})))
    case Oven{} False{} True{} True{} False{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(5n, 4n)), A.false_true(fo({==})))
    case Oven{} False{} True{} False{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fb({==}, {==})))
    case Oven{} False{} True{} False{} True{} Some{Game.East{}}:
      {==}
    case Oven{} False{} True{} False{} True{} Some{Game.North{}}:
      {==}
    case Oven{} False{} True{} False{} True{} Some{Game.West{}}:
      {==}
    case Oven{} False{} True{} False{} True{} Some{Game.South{}}:
      {==}
    case Oven{} False{} True{} False{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(fb({==}, {==})))
    case Oven{} False{} True{} False{} False{} Some{Game.East{}}:
      {==}
    case Oven{} False{} True{} False{} False{} Some{Game.North{}}:
      {==}
    case Oven{} False{} True{} False{} False{} Some{Game.West{}}:
      {==}
    case Oven{} False{} True{} False{} False{} Some{Game.South{}}:
      {==}
    case Oven{} False{} False{} True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(7n, 0n)), A.false_true(fx({==})))
    case Oven{} False{} False{} True{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), A.false_true(fo({==})))
    case Oven{} False{} False{} True{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), A.false_true(fo({==})))
    case Oven{} False{} False{} True{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), A.false_true(fo({==})))
    case Oven{} False{} False{} True{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), A.false_true(fo({==})))
    case Oven{} False{} False{} True{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fx({==})))
    case Oven{} False{} False{} True{} False{} Some{Game.East{}}:
      {==}
    case Oven{} False{} False{} True{} False{} Some{Game.North{}}:
      {==}
    case Oven{} False{} False{} True{} False{} Some{Game.West{}}:
      {==}
    case Oven{} False{} False{} True{} False{} Some{Game.South{}}:
      {==}
    case Oven{} False{} False{} False{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fz({==})))
    case Oven{} False{} False{} False{} True{} Some{Game.East{}}:
      {==}
    case Oven{} False{} False{} False{} True{} Some{Game.North{}}:
      {==}
    case Oven{} False{} False{} False{} True{} Some{Game.West{}}:
      {==}
    case Oven{} False{} False{} False{} True{} Some{Game.South{}}:
      {==}
    case Oven{} False{} False{} False{} False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Open{} True{} True{} True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(10n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} True{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(10n, 4n)), ra({==}, {==}))
    case Open{} True{} True{} True{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(10n, 4n)), ra({==}, {==}))
    case Open{} True{} True{} True{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(10n, 4n)), ra({==}, {==}))
    case Open{} True{} True{} True{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(10n, 4n)), ra({==}, {==}))
    case Open{} True{} True{} True{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(7n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} True{} False{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), rb({==}, {==}))
    case Open{} True{} True{} True{} False{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), rb({==}, {==}))
    case Open{} True{} True{} True{} False{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), rb({==}, {==}))
    case Open{} True{} True{} True{} False{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), rb({==}, {==}))
    case Open{} True{} True{} False{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(6n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} False{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(6n, 4n)), ra({==}, {==}))
    case Open{} True{} True{} False{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(6n, 4n)), ra({==}, {==}))
    case Open{} True{} True{} False{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(6n, 4n)), ra({==}, {==}))
    case Open{} True{} True{} False{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(6n, 4n)), ra({==}, {==}))
    case Open{} True{} True{} False{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} False{} False{} Some{Game.East{}}:
      {==}
    case Open{} True{} True{} False{} False{} Some{Game.North{}}:
      {==}
    case Open{} True{} True{} False{} False{} Some{Game.West{}}:
      {==}
    case Open{} True{} True{} False{} False{} Some{Game.South{}}:
      {==}
    case Open{} True{} False{} True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(7n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} False{} True{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), ra({==}, {==}))
    case Open{} True{} False{} True{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), ra({==}, {==}))
    case Open{} True{} False{} True{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), ra({==}, {==}))
    case Open{} True{} False{} True{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), ra({==}, {==}))
    case Open{} True{} False{} True{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} False{} True{} False{} Some{Game.East{}}:
      {==}
    case Open{} True{} False{} True{} False{} Some{Game.North{}}:
      {==}
    case Open{} True{} False{} True{} False{} Some{Game.West{}}:
      {==}
    case Open{} True{} False{} True{} False{} Some{Game.South{}}:
      {==}
    case Open{} True{} False{} False{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} False{} False{} True{} Some{Game.East{}}:
      {==}
    case Open{} True{} False{} False{} True{} Some{Game.North{}}:
      {==}
    case Open{} True{} False{} False{} True{} Some{Game.West{}}:
      {==}
    case Open{} True{} False{} False{} True{} Some{Game.South{}}:
      {==}
    case Open{} True{} False{} False{} False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Open{} False{} True{} True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(7n, 0n)), A.false_true(fb({==}, {==})))
    case Open{} False{} True{} True{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), rb({==}, {==}))
    case Open{} False{} True{} True{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), rb({==}, {==}))
    case Open{} False{} True{} True{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), rb({==}, {==}))
    case Open{} False{} True{} True{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), rb({==}, {==}))
    case Open{} False{} True{} True{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fb({==}, {==})))
    case Open{} False{} True{} True{} False{} Some{Game.East{}}:
      {==}
    case Open{} False{} True{} True{} False{} Some{Game.North{}}:
      {==}
    case Open{} False{} True{} True{} False{} Some{Game.West{}}:
      {==}
    case Open{} False{} True{} True{} False{} Some{Game.South{}}:
      {==}
    case Open{} False{} True{} False{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fb({==}, {==})))
    case Open{} False{} True{} False{} True{} Some{Game.East{}}:
      {==}
    case Open{} False{} True{} False{} True{} Some{Game.North{}}:
      {==}
    case Open{} False{} True{} False{} True{} Some{Game.West{}}:
      {==}
    case Open{} False{} True{} False{} True{} Some{Game.South{}}:
      {==}
    case Open{} False{} True{} False{} False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Open{} False{} False{} True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(7n, 0n)), A.false_true(fx({==})))
    case Open{} False{} False{} True{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Open{} False{} False{} True{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Open{} False{} False{} True{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Open{} False{} False{} True{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Open{} False{} False{} True{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fx({==})))
    case Open{} False{} False{} True{} False{} Some{Game.East{}}:
      {==}
    case Open{} False{} False{} True{} False{} Some{Game.North{}}:
      {==}
    case Open{} False{} False{} True{} False{} Some{Game.West{}}:
      {==}
    case Open{} False{} False{} True{} False{} Some{Game.South{}}:
      {==}
    case Open{} False{} False{} False{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fz({==})))
    case Open{} False{} False{} False{} True{} Some{Game.East{}}:
      {==}
    case Open{} False{} False{} False{} True{} Some{Game.North{}}:
      {==}
    case Open{} False{} False{} False{} True{} Some{Game.West{}}:
      {==}
    case Open{} False{} False{} False{} True{} Some{Game.South{}}:
      {==}
    case Open{} False{} False{} False{} False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Beam{} a b True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(7n, 0n)), A.false_true(fx({==})))
    case Beam{} a b True{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Beam{} a b True{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Beam{} a b True{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Beam{} a b True{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Beam{} a b True{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fx({==})))
    case Beam{} a b True{} False{} Some{Game.East{}}:
      {==}
    case Beam{} a b True{} False{} Some{Game.North{}}:
      {==}
    case Beam{} a b True{} False{} Some{Game.West{}}:
      {==}
    case Beam{} a b True{} False{} Some{Game.South{}}:
      {==}
    case Beam{} a b False{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fz({==})))
    case Beam{} a b False{} True{} Some{Game.East{}}:
      {==}
    case Beam{} a b False{} True{} Some{Game.North{}}:
      {==}
    case Beam{} a b False{} True{} Some{Game.West{}}:
      {==}
    case Beam{} a b False{} True{} Some{Game.South{}}:
      {==}
    case Beam{} a b False{} False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case End{} a b True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(7n, 0n)), A.false_true(fx({==})))
    case End{} a b True{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case End{} a b True{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case End{} a b True{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case End{} a b True{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case End{} a b True{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fx({==})))
    case End{} a b True{} False{} Some{Game.East{}}:
      {==}
    case End{} a b True{} False{} Some{Game.North{}}:
      {==}
    case End{} a b True{} False{} Some{Game.West{}}:
      {==}
    case End{} a b True{} False{} Some{Game.South{}}:
      {==}
    case End{} a b False{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fz({==})))
    case End{} a b False{} True{} Some{Game.East{}}:
      {==}
    case End{} a b False{} True{} Some{Game.North{}}:
      {==}
    case End{} a b False{} True{} Some{Game.West{}}:
      {==}
    case End{} a b False{} True{} Some{Game.South{}}:
      {==}
    case End{} a b False{} False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Load{} a b True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(7n, 0n)), A.false_true(fx({==})))
    case Load{} a b True{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Load{} a b True{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Load{} a b True{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Load{} a b True{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Load{} a b True{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fx({==})))
    case Load{} a b True{} False{} Some{Game.East{}}:
      {==}
    case Load{} a b True{} False{} Some{Game.North{}}:
      {==}
    case Load{} a b True{} False{} Some{Game.West{}}:
      {==}
    case Load{} a b True{} False{} Some{Game.South{}}:
      {==}
    case Load{} a b False{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fz({==})))
    case Load{} a b False{} True{} Some{Game.East{}}:
      {==}
    case Load{} a b False{} True{} Some{Game.North{}}:
      {==}
    case Load{} a b False{} True{} Some{Game.West{}}:
      {==}
    case Load{} a b False{} True{} Some{Game.South{}}:
      {==}
    case Load{} a b False{} False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Haul{} a b True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(7n, 0n)), A.false_true(fx({==})))
    case Haul{} a b True{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Haul{} a b True{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Haul{} a b True{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Haul{} a b True{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Haul{} a b True{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fx({==})))
    case Haul{} a b True{} False{} Some{Game.East{}}:
      {==}
    case Haul{} a b True{} False{} Some{Game.North{}}:
      {==}
    case Haul{} a b True{} False{} Some{Game.West{}}:
      {==}
    case Haul{} a b True{} False{} Some{Game.South{}}:
      {==}
    case Haul{} a b False{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fz({==})))
    case Haul{} a b False{} True{} Some{Game.East{}}:
      {==}
    case Haul{} a b False{} True{} Some{Game.North{}}:
      {==}
    case Haul{} a b False{} True{} Some{Game.West{}}:
      {==}
    case Haul{} a b False{} True{} Some{Game.South{}}:
      {==}
    case Haul{} a b False{} False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Drop{} a b True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(7n, 0n)), A.false_true(fx({==})))
    case Drop{} a b True{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Drop{} a b True{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Drop{} a b True{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Drop{} a b True{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Drop{} a b True{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fx({==})))
    case Drop{} a b True{} False{} Some{Game.East{}}:
      {==}
    case Drop{} a b True{} False{} Some{Game.North{}}:
      {==}
    case Drop{} a b True{} False{} Some{Game.West{}}:
      {==}
    case Drop{} a b True{} False{} Some{Game.South{}}:
      {==}
    case Drop{} a b False{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fz({==})))
    case Drop{} a b False{} True{} Some{Game.East{}}:
      {==}
    case Drop{} a b False{} True{} Some{Game.North{}}:
      {==}
    case Drop{} a b False{} True{} Some{Game.West{}}:
      {==}
    case Drop{} a b False{} True{} Some{Game.South{}}:
      {==}
    case Drop{} a b False{} False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Sink{} a b True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(7n, 0n)), A.false_true(fx({==})))
    case Sink{} a b True{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Sink{} a b True{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Sink{} a b True{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Sink{} a b True{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Sink{} a b True{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fx({==})))
    case Sink{} a b True{} False{} Some{Game.East{}}:
      {==}
    case Sink{} a b True{} False{} Some{Game.North{}}:
      {==}
    case Sink{} a b True{} False{} Some{Game.West{}}:
      {==}
    case Sink{} a b True{} False{} Some{Game.South{}}:
      {==}
    case Sink{} a b False{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fz({==})))
    case Sink{} a b False{} True{} Some{Game.East{}}:
      {==}
    case Sink{} a b False{} True{} Some{Game.North{}}:
      {==}
    case Sink{} a b False{} True{} Some{Game.West{}}:
      {==}
    case Sink{} a b False{} True{} Some{Game.South{}}:
      {==}
    case Sink{} a b False{} False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Dead{} a b True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(7n, 0n)), A.false_true(fx({==})))
    case Dead{} a b True{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Dead{} a b True{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Dead{} a b True{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Dead{} a b True{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), dd({==}, {==}))
    case Dead{} a b True{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fx({==})))
    case Dead{} a b True{} False{} Some{Game.East{}}:
      {==}
    case Dead{} a b True{} False{} Some{Game.North{}}:
      {==}
    case Dead{} a b True{} False{} Some{Game.West{}}:
      {==}
    case Dead{} a b True{} False{} Some{Game.South{}}:
      {==}
    case Dead{} a b False{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fz({==})))
    case Dead{} a b False{} True{} Some{Game.East{}}:
      {==}
    case Dead{} a b False{} True{} Some{Game.North{}}:
      {==}
    case Dead{} a b False{} True{} Some{Game.West{}}:
      {==}
    case Dead{} a b False{} True{} Some{Game.South{}}:
      {==}
    case Dead{} a b False{} False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))

def leaf_most(kq: Role, a: Bool, b: Bool, x: Bool, m: Maybe<&2, Game.Rot>,
    fa: Yes(heavy(kq)) -> Yes(a) -> Yes(B.is_side(m)), fb: Yes(heavy(kq)) -> Yes(b) -> Yes(B.is_side(m)), fx: Yes(x) -> Yes(B.is_side(m)), fo: Yes(x) -> Yes(Bool.not(is_oven(kq))), rb: Yes(b) -> Yes(x) -> Empty) ->
    Yes(Nat.is_le(Nat.add(weight(kq, a, b), Nat.add(F.gate(x, 4n), 0n)), capm(Caps{4n, 4n, 4n, 4n}, m))):
  match kq a b x m:
    case Belt{} a b True{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fx({==})))
    case Belt{} a b True{} Some{Game.East{}}:
      {==}
    case Belt{} a b True{} Some{Game.North{}}:
      {==}
    case Belt{} a b True{} Some{Game.West{}}:
      {==}
    case Belt{} a b True{} Some{Game.South{}}:
      {==}
    case Belt{} a b False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Oven{} True{} True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(8n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(8n, 4n)), A.false_true(fo({==})))
    case Oven{} True{} True{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(8n, 4n)), A.false_true(fo({==})))
    case Oven{} True{} True{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(8n, 4n)), A.false_true(fo({==})))
    case Oven{} True{} True{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(8n, 4n)), A.false_true(fo({==})))
    case Oven{} True{} True{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} False{} Some{Game.East{}}:
      {==}
    case Oven{} True{} True{} False{} Some{Game.North{}}:
      {==}
    case Oven{} True{} True{} False{} Some{Game.West{}}:
      {==}
    case Oven{} True{} True{} False{} Some{Game.South{}}:
      {==}
    case Oven{} True{} False{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(7n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), A.false_true(fo({==})))
    case Oven{} True{} False{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), A.false_true(fo({==})))
    case Oven{} True{} False{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), A.false_true(fo({==})))
    case Oven{} True{} False{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), A.false_true(fo({==})))
    case Oven{} True{} False{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} False{} Some{Game.East{}}:
      {==}
    case Oven{} True{} False{} False{} Some{Game.North{}}:
      {==}
    case Oven{} True{} False{} False{} Some{Game.West{}}:
      {==}
    case Oven{} True{} False{} False{} Some{Game.South{}}:
      {==}
    case Oven{} False{} True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(5n, 0n)), A.false_true(fb({==}, {==})))
    case Oven{} False{} True{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(5n, 4n)), A.false_true(fo({==})))
    case Oven{} False{} True{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(5n, 4n)), A.false_true(fo({==})))
    case Oven{} False{} True{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(5n, 4n)), A.false_true(fo({==})))
    case Oven{} False{} True{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(5n, 4n)), A.false_true(fo({==})))
    case Oven{} False{} True{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(fb({==}, {==})))
    case Oven{} False{} True{} False{} Some{Game.East{}}:
      {==}
    case Oven{} False{} True{} False{} Some{Game.North{}}:
      {==}
    case Oven{} False{} True{} False{} Some{Game.West{}}:
      {==}
    case Oven{} False{} True{} False{} Some{Game.South{}}:
      {==}
    case Oven{} False{} False{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fx({==})))
    case Oven{} False{} False{} True{} Some{Game.East{}}:
      {==}
    case Oven{} False{} False{} True{} Some{Game.North{}}:
      {==}
    case Oven{} False{} False{} True{} Some{Game.West{}}:
      {==}
    case Oven{} False{} False{} True{} Some{Game.South{}}:
      {==}
    case Oven{} False{} False{} False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Open{} True{} True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(7n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), rb({==}, {==}))
    case Open{} True{} True{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), rb({==}, {==}))
    case Open{} True{} True{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), rb({==}, {==}))
    case Open{} True{} True{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 4n)), rb({==}, {==}))
    case Open{} True{} True{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} False{} Some{Game.East{}}:
      {==}
    case Open{} True{} True{} False{} Some{Game.North{}}:
      {==}
    case Open{} True{} True{} False{} Some{Game.West{}}:
      {==}
    case Open{} True{} True{} False{} Some{Game.South{}}:
      {==}
    case Open{} True{} False{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} False{} True{} Some{Game.East{}}:
      {==}
    case Open{} True{} False{} True{} Some{Game.North{}}:
      {==}
    case Open{} True{} False{} True{} Some{Game.West{}}:
      {==}
    case Open{} True{} False{} True{} Some{Game.South{}}:
      {==}
    case Open{} True{} False{} False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Open{} False{} True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fb({==}, {==})))
    case Open{} False{} True{} True{} Some{Game.East{}}:
      {==}
    case Open{} False{} True{} True{} Some{Game.North{}}:
      {==}
    case Open{} False{} True{} True{} Some{Game.West{}}:
      {==}
    case Open{} False{} True{} True{} Some{Game.South{}}:
      {==}
    case Open{} False{} True{} False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Open{} False{} False{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fx({==})))
    case Open{} False{} False{} True{} Some{Game.East{}}:
      {==}
    case Open{} False{} False{} True{} Some{Game.North{}}:
      {==}
    case Open{} False{} False{} True{} Some{Game.West{}}:
      {==}
    case Open{} False{} False{} True{} Some{Game.South{}}:
      {==}
    case Open{} False{} False{} False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Beam{} a b True{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fx({==})))
    case Beam{} a b True{} Some{Game.East{}}:
      {==}
    case Beam{} a b True{} Some{Game.North{}}:
      {==}
    case Beam{} a b True{} Some{Game.West{}}:
      {==}
    case Beam{} a b True{} Some{Game.South{}}:
      {==}
    case Beam{} a b False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case End{} a b True{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fx({==})))
    case End{} a b True{} Some{Game.East{}}:
      {==}
    case End{} a b True{} Some{Game.North{}}:
      {==}
    case End{} a b True{} Some{Game.West{}}:
      {==}
    case End{} a b True{} Some{Game.South{}}:
      {==}
    case End{} a b False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Load{} a b True{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fx({==})))
    case Load{} a b True{} Some{Game.East{}}:
      {==}
    case Load{} a b True{} Some{Game.North{}}:
      {==}
    case Load{} a b True{} Some{Game.West{}}:
      {==}
    case Load{} a b True{} Some{Game.South{}}:
      {==}
    case Load{} a b False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Haul{} a b True{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fx({==})))
    case Haul{} a b True{} Some{Game.East{}}:
      {==}
    case Haul{} a b True{} Some{Game.North{}}:
      {==}
    case Haul{} a b True{} Some{Game.West{}}:
      {==}
    case Haul{} a b True{} Some{Game.South{}}:
      {==}
    case Haul{} a b False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Drop{} a b True{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fx({==})))
    case Drop{} a b True{} Some{Game.East{}}:
      {==}
    case Drop{} a b True{} Some{Game.North{}}:
      {==}
    case Drop{} a b True{} Some{Game.West{}}:
      {==}
    case Drop{} a b True{} Some{Game.South{}}:
      {==}
    case Drop{} a b False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Sink{} a b True{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fx({==})))
    case Sink{} a b True{} Some{Game.East{}}:
      {==}
    case Sink{} a b True{} Some{Game.North{}}:
      {==}
    case Sink{} a b True{} Some{Game.West{}}:
      {==}
    case Sink{} a b True{} Some{Game.South{}}:
      {==}
    case Sink{} a b False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Dead{} a b True{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fx({==})))
    case Dead{} a b True{} Some{Game.East{}}:
      {==}
    case Dead{} a b True{} Some{Game.North{}}:
      {==}
    case Dead{} a b True{} Some{Game.West{}}:
      {==}
    case Dead{} a b True{} Some{Game.South{}}:
      {==}
    case Dead{} a b False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))

def in_most(kq: Role, a: Bool, b: Bool, z: Bool, m: Maybe<&2, Game.Rot>,
    fa: Yes(heavy(kq)) -> Yes(a) -> Yes(B.is_side(m)), nb: Yes(heavy(kq)) -> Yes(b) -> Empty, fz: Yes(z) -> Yes(B.is_side(m)), ra: Yes(a) -> Yes(z) -> Empty) ->
    Yes(Nat.is_le(Nat.add(weight(kq, a, b), Nat.add(0n, F.gate(z, 3n))), capm(Caps{3n, 3n, 3n, 3n}, m))):
  match kq a b z m:
    case Belt{} a b True{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fz({==})))
    case Belt{} a b True{} Some{Game.East{}}:
      {==}
    case Belt{} a b True{} Some{Game.North{}}:
      {==}
    case Belt{} a b True{} Some{Game.West{}}:
      {==}
    case Belt{} a b True{} Some{Game.South{}}:
      {==}
    case Belt{} a b False{} m:
      A.zero_le(capm(Caps{3n, 3n, 3n, 3n}, m))
    case Oven{} True{} True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(7n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 3n)), nb({==}, {==}))
    case Oven{} True{} True{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 3n)), nb({==}, {==}))
    case Oven{} True{} True{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 3n)), nb({==}, {==}))
    case Oven{} True{} True{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(7n, 3n)), nb({==}, {==}))
    case Oven{} True{} True{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} False{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(4n, 3n)), nb({==}, {==}))
    case Oven{} True{} True{} False{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(4n, 3n)), nb({==}, {==}))
    case Oven{} True{} True{} False{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(4n, 3n)), nb({==}, {==}))
    case Oven{} True{} True{} False{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(4n, 3n)), nb({==}, {==}))
    case Oven{} True{} False{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(6n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(6n, 3n)), ra({==}, {==}))
    case Oven{} True{} False{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(6n, 3n)), ra({==}, {==}))
    case Oven{} True{} False{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(6n, 3n)), ra({==}, {==}))
    case Oven{} True{} False{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(6n, 3n)), ra({==}, {==}))
    case Oven{} True{} False{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} False{} Some{Game.East{}}:
      {==}
    case Oven{} True{} False{} False{} Some{Game.North{}}:
      {==}
    case Oven{} True{} False{} False{} Some{Game.West{}}:
      {==}
    case Oven{} True{} False{} False{} Some{Game.South{}}:
      {==}
    case Oven{} False{} True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), nb({==}, {==}))
    case Oven{} False{} True{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(4n, 3n)), nb({==}, {==}))
    case Oven{} False{} True{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(4n, 3n)), nb({==}, {==}))
    case Oven{} False{} True{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(4n, 3n)), nb({==}, {==}))
    case Oven{} False{} True{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(4n, 3n)), nb({==}, {==}))
    case Oven{} False{} True{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), nb({==}, {==}))
    case Oven{} False{} True{} False{} Some{Game.East{}}:
      {==}
    case Oven{} False{} True{} False{} Some{Game.North{}}:
      {==}
    case Oven{} False{} True{} False{} Some{Game.West{}}:
      {==}
    case Oven{} False{} True{} False{} Some{Game.South{}}:
      {==}
    case Oven{} False{} False{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fz({==})))
    case Oven{} False{} False{} True{} Some{Game.East{}}:
      {==}
    case Oven{} False{} False{} True{} Some{Game.North{}}:
      {==}
    case Oven{} False{} False{} True{} Some{Game.West{}}:
      {==}
    case Oven{} False{} False{} True{} Some{Game.South{}}:
      {==}
    case Oven{} False{} False{} False{} m:
      A.zero_le(capm(Caps{3n, 3n, 3n, 3n}, m))
    case Open{} True{} True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(6n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(6n, 3n)), nb({==}, {==}))
    case Open{} True{} True{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(6n, 3n)), nb({==}, {==}))
    case Open{} True{} True{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(6n, 3n)), nb({==}, {==}))
    case Open{} True{} True{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(6n, 3n)), nb({==}, {==}))
    case Open{} True{} True{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} False{} Some{Game.East{}}:
      {==}
    case Open{} True{} True{} False{} Some{Game.North{}}:
      {==}
    case Open{} True{} True{} False{} Some{Game.West{}}:
      {==}
    case Open{} True{} True{} False{} Some{Game.South{}}:
      {==}
    case Open{} True{} False{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} False{} True{} Some{Game.East{}}:
      {==}
    case Open{} True{} False{} True{} Some{Game.North{}}:
      {==}
    case Open{} True{} False{} True{} Some{Game.West{}}:
      {==}
    case Open{} True{} False{} True{} Some{Game.South{}}:
      {==}
    case Open{} True{} False{} False{} m:
      A.zero_le(capm(Caps{3n, 3n, 3n, 3n}, m))
    case Open{} False{} True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), nb({==}, {==}))
    case Open{} False{} True{} True{} Some{Game.East{}}:
      {==}
    case Open{} False{} True{} True{} Some{Game.North{}}:
      {==}
    case Open{} False{} True{} True{} Some{Game.West{}}:
      {==}
    case Open{} False{} True{} True{} Some{Game.South{}}:
      {==}
    case Open{} False{} True{} False{} m:
      A.zero_le(capm(Caps{3n, 3n, 3n, 3n}, m))
    case Open{} False{} False{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fz({==})))
    case Open{} False{} False{} True{} Some{Game.East{}}:
      {==}
    case Open{} False{} False{} True{} Some{Game.North{}}:
      {==}
    case Open{} False{} False{} True{} Some{Game.West{}}:
      {==}
    case Open{} False{} False{} True{} Some{Game.South{}}:
      {==}
    case Open{} False{} False{} False{} m:
      A.zero_le(capm(Caps{3n, 3n, 3n, 3n}, m))
    case Beam{} a b True{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fz({==})))
    case Beam{} a b True{} Some{Game.East{}}:
      {==}
    case Beam{} a b True{} Some{Game.North{}}:
      {==}
    case Beam{} a b True{} Some{Game.West{}}:
      {==}
    case Beam{} a b True{} Some{Game.South{}}:
      {==}
    case Beam{} a b False{} m:
      A.zero_le(capm(Caps{3n, 3n, 3n, 3n}, m))
    case End{} a b True{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fz({==})))
    case End{} a b True{} Some{Game.East{}}:
      {==}
    case End{} a b True{} Some{Game.North{}}:
      {==}
    case End{} a b True{} Some{Game.West{}}:
      {==}
    case End{} a b True{} Some{Game.South{}}:
      {==}
    case End{} a b False{} m:
      A.zero_le(capm(Caps{3n, 3n, 3n, 3n}, m))
    case Load{} a b True{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fz({==})))
    case Load{} a b True{} Some{Game.East{}}:
      {==}
    case Load{} a b True{} Some{Game.North{}}:
      {==}
    case Load{} a b True{} Some{Game.West{}}:
      {==}
    case Load{} a b True{} Some{Game.South{}}:
      {==}
    case Load{} a b False{} m:
      A.zero_le(capm(Caps{3n, 3n, 3n, 3n}, m))
    case Haul{} a b True{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fz({==})))
    case Haul{} a b True{} Some{Game.East{}}:
      {==}
    case Haul{} a b True{} Some{Game.North{}}:
      {==}
    case Haul{} a b True{} Some{Game.West{}}:
      {==}
    case Haul{} a b True{} Some{Game.South{}}:
      {==}
    case Haul{} a b False{} m:
      A.zero_le(capm(Caps{3n, 3n, 3n, 3n}, m))
    case Drop{} a b True{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fz({==})))
    case Drop{} a b True{} Some{Game.East{}}:
      {==}
    case Drop{} a b True{} Some{Game.North{}}:
      {==}
    case Drop{} a b True{} Some{Game.West{}}:
      {==}
    case Drop{} a b True{} Some{Game.South{}}:
      {==}
    case Drop{} a b False{} m:
      A.zero_le(capm(Caps{3n, 3n, 3n, 3n}, m))
    case Sink{} a b True{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fz({==})))
    case Sink{} a b True{} Some{Game.East{}}:
      {==}
    case Sink{} a b True{} Some{Game.North{}}:
      {==}
    case Sink{} a b True{} Some{Game.West{}}:
      {==}
    case Sink{} a b True{} Some{Game.South{}}:
      {==}
    case Sink{} a b False{} m:
      A.zero_le(capm(Caps{3n, 3n, 3n, 3n}, m))
    case Dead{} a b True{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fz({==})))
    case Dead{} a b True{} Some{Game.East{}}:
      {==}
    case Dead{} a b True{} Some{Game.North{}}:
      {==}
    case Dead{} a b True{} Some{Game.West{}}:
      {==}
    case Dead{} a b True{} Some{Game.South{}}:
      {==}
    case Dead{} a b False{} m:
      A.zero_le(capm(Caps{3n, 3n, 3n, 3n}, m))

def out_most(kq: Role, a: Bool, b: Bool, m: Maybe<&2, Game.Rot>,
    na: Yes(heavy(kq)) -> Yes(a) -> Empty, fb: Yes(heavy(kq)) -> Yes(b) -> Yes(B.is_side(m))) ->
    Yes(Nat.is_le(Nat.add(weight(kq, a, b), Nat.add(0n, 0n)), capm(Caps{1n, 1n, 1n, 1n}, m))):
  match kq a b m:
    case Belt{} a b m:
      A.zero_le(capm(Caps{1n, 1n, 1n, 1n}, m))
    case Oven{} True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), na({==}, {==}))
    case Oven{} True{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), na({==}, {==}))
    case Oven{} True{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), na({==}, {==}))
    case Oven{} True{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), na({==}, {==}))
    case Oven{} True{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), na({==}, {==}))
    case Oven{} True{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), na({==}, {==}))
    case Oven{} True{} False{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), na({==}, {==}))
    case Oven{} True{} False{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), na({==}, {==}))
    case Oven{} True{} False{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), na({==}, {==}))
    case Oven{} True{} False{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), na({==}, {==}))
    case Oven{} False{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(fb({==}, {==})))
    case Oven{} False{} True{} Some{Game.East{}}:
      {==}
    case Oven{} False{} True{} Some{Game.North{}}:
      {==}
    case Oven{} False{} True{} Some{Game.West{}}:
      {==}
    case Oven{} False{} True{} Some{Game.South{}}:
      {==}
    case Oven{} False{} False{} m:
      A.zero_le(capm(Caps{1n, 1n, 1n, 1n}, m))
    case Open{} True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), na({==}, {==}))
    case Open{} True{} True{} Some{Game.East{}}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), na({==}, {==}))
    case Open{} True{} True{} Some{Game.North{}}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), na({==}, {==}))
    case Open{} True{} True{} Some{Game.West{}}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), na({==}, {==}))
    case Open{} True{} True{} Some{Game.South{}}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), na({==}, {==}))
    case Open{} True{} False{} m:
      A.zero_le(capm(Caps{1n, 1n, 1n, 1n}, m))
    case Open{} False{} True{} m:
      A.zero_le(capm(Caps{1n, 1n, 1n, 1n}, m))
    case Open{} False{} False{} m:
      A.zero_le(capm(Caps{1n, 1n, 1n, 1n}, m))
    case Beam{} a b m:
      A.zero_le(capm(Caps{1n, 1n, 1n, 1n}, m))
    case End{} a b m:
      A.zero_le(capm(Caps{1n, 1n, 1n, 1n}, m))
    case Load{} a b m:
      A.zero_le(capm(Caps{1n, 1n, 1n, 1n}, m))
    case Haul{} a b m:
      A.zero_le(capm(Caps{1n, 1n, 1n, 1n}, m))
    case Drop{} a b m:
      A.zero_le(capm(Caps{1n, 1n, 1n, 1n}, m))
    case Sink{} a b m:
      A.zero_le(capm(Caps{1n, 1n, 1n, 1n}, m))
    case Dead{} a b m:
      A.zero_le(capm(Caps{1n, 1n, 1n, 1n}, m))

def wide_most(kq: Role, a: Bool, b: Bool, m: Maybe<&2, Game.Rot>,
    fa: Yes(heavy(kq)) -> Yes(a) -> Yes(B.is_side(m)), fb: Yes(heavy(kq)) -> Yes(b) -> Yes(B.is_side(m))) ->
    Yes(Nat.is_le(Nat.add(weight(kq, a, b), Nat.add(0n, 0n)), capm(Caps{4n, 4n, 4n, 4n}, m))):
  match kq a b m:
    case Belt{} a b m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Oven{} True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.East{}}:
      {==}
    case Oven{} True{} True{} Some{Game.North{}}:
      {==}
    case Oven{} True{} True{} Some{Game.West{}}:
      {==}
    case Oven{} True{} True{} Some{Game.South{}}:
      {==}
    case Oven{} True{} False{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.East{}}:
      {==}
    case Oven{} True{} False{} Some{Game.North{}}:
      {==}
    case Oven{} True{} False{} Some{Game.West{}}:
      {==}
    case Oven{} True{} False{} Some{Game.South{}}:
      {==}
    case Oven{} False{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(fb({==}, {==})))
    case Oven{} False{} True{} Some{Game.East{}}:
      {==}
    case Oven{} False{} True{} Some{Game.North{}}:
      {==}
    case Oven{} False{} True{} Some{Game.West{}}:
      {==}
    case Oven{} False{} True{} Some{Game.South{}}:
      {==}
    case Oven{} False{} False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Open{} True{} True{} None{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.East{}}:
      {==}
    case Open{} True{} True{} Some{Game.North{}}:
      {==}
    case Open{} True{} True{} Some{Game.West{}}:
      {==}
    case Open{} True{} True{} Some{Game.South{}}:
      {==}
    case Open{} True{} False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Open{} False{} True{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Open{} False{} False{} m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Beam{} a b m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case End{} a b m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Load{} a b m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Haul{} a b m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Drop{} a b m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Sink{} a b m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))
    case Dead{} a b m:
      A.zero_le(capm(Caps{4n, 4n, 4n, 4n}, m))

# Room for one block ahead and one step to each side.
def ahead(r: Game.Rot) -> Caps:
  match r:
    case Game.East{}:
      Caps{4n, 1n, 1n, 1n}
    case Game.North{}:
      Caps{1n, 4n, 1n, 1n}
    case Game.West{}:
      Caps{1n, 1n, 4n, 1n}
    case Game.South{}:
      Caps{1n, 1n, 1n, 4n}

def belt_most(kq: Role, a: Bool, b: Bool, m: Maybe<&2, Game.Rot>, r: Game.Rot, u: Bool, -o: B.Sides,
    fa: Yes(heavy(kq)) -> Yes(a) -> Yes(out(Belt{}, r, o, u, m)), fb: Yes(heavy(kq)) -> Yes(b) -> Yes(inn(Belt{}, r, m)), fu: Yes(is_oven(kq)) -> Yes(Bool.not(u))) ->
    Yes(Nat.is_le(Nat.add(weight(kq, a, b), Nat.add(0n, 0n)), capm(ahead(r), m))):
  match kq a b m r u:
    case Belt{} a b m r u:
      A.zero_le(capm(ahead(r), m))
    case Oven{} True{} True{} None{} Game.East{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} None{} Game.North{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} None{} Game.West{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} None{} Game.South{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.East{}} Game.East{} u:
      {==}
    case Oven{} True{} True{} Some{Game.East{}} Game.North{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.East{}} Game.West{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.East{}} Game.South{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.North{}} Game.East{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.North{}} Game.North{} u:
      {==}
    case Oven{} True{} True{} Some{Game.North{}} Game.West{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.North{}} Game.South{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.West{}} Game.East{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.West{}} Game.North{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.West{}} Game.West{} u:
      {==}
    case Oven{} True{} True{} Some{Game.West{}} Game.South{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.South{}} Game.East{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.South{}} Game.North{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.South{}} Game.West{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.South{}} Game.South{} u:
      {==}
    case Oven{} True{} False{} None{} Game.East{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} None{} Game.North{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} None{} Game.West{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} None{} Game.South{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.East{}} Game.East{} u:
      {==}
    case Oven{} True{} False{} Some{Game.East{}} Game.North{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.East{}} Game.West{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.East{}} Game.South{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.North{}} Game.East{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.North{}} Game.North{} u:
      {==}
    case Oven{} True{} False{} Some{Game.North{}} Game.West{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.North{}} Game.South{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.West{}} Game.East{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.West{}} Game.North{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.West{}} Game.West{} u:
      {==}
    case Oven{} True{} False{} Some{Game.West{}} Game.South{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.South{}} Game.East{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.South{}} Game.North{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.South{}} Game.West{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.South{}} Game.South{} u:
      {==}
    case Oven{} False{} True{} None{} Game.East{} u:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(fb({==}, {==})))
    case Oven{} False{} True{} None{} Game.North{} u:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(fb({==}, {==})))
    case Oven{} False{} True{} None{} Game.West{} u:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(fb({==}, {==})))
    case Oven{} False{} True{} None{} Game.South{} u:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(fb({==}, {==})))
    case Oven{} False{} True{} Some{Game.East{}} Game.East{} u:
      {==}
    case Oven{} False{} True{} Some{Game.East{}} Game.North{} u:
      {==}
    case Oven{} False{} True{} Some{Game.East{}} Game.West{} u:
      {==}
    case Oven{} False{} True{} Some{Game.East{}} Game.South{} u:
      {==}
    case Oven{} False{} True{} Some{Game.North{}} Game.East{} u:
      {==}
    case Oven{} False{} True{} Some{Game.North{}} Game.North{} u:
      {==}
    case Oven{} False{} True{} Some{Game.North{}} Game.West{} u:
      {==}
    case Oven{} False{} True{} Some{Game.North{}} Game.South{} u:
      {==}
    case Oven{} False{} True{} Some{Game.West{}} Game.East{} u:
      {==}
    case Oven{} False{} True{} Some{Game.West{}} Game.North{} u:
      {==}
    case Oven{} False{} True{} Some{Game.West{}} Game.West{} u:
      {==}
    case Oven{} False{} True{} Some{Game.West{}} Game.South{} u:
      {==}
    case Oven{} False{} True{} Some{Game.South{}} Game.East{} u:
      {==}
    case Oven{} False{} True{} Some{Game.South{}} Game.North{} u:
      {==}
    case Oven{} False{} True{} Some{Game.South{}} Game.West{} u:
      {==}
    case Oven{} False{} True{} Some{Game.South{}} Game.South{} u:
      {==}
    case Oven{} False{} False{} m r u:
      A.zero_le(capm(ahead(r), m))
    case Open{} True{} True{} None{} Game.East{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} None{} Game.North{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} None{} Game.West{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} None{} Game.South{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.East{}} Game.East{} u:
      {==}
    case Open{} True{} True{} Some{Game.East{}} Game.North{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.East{}} Game.West{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.East{}} Game.South{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.North{}} Game.East{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.North{}} Game.North{} u:
      {==}
    case Open{} True{} True{} Some{Game.North{}} Game.West{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.North{}} Game.South{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.West{}} Game.East{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.West{}} Game.North{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.West{}} Game.West{} u:
      {==}
    case Open{} True{} True{} Some{Game.West{}} Game.South{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.South{}} Game.East{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.South{}} Game.North{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.South{}} Game.West{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.South{}} Game.South{} u:
      {==}
    case Open{} True{} False{} m r u:
      A.zero_le(capm(ahead(r), m))
    case Open{} False{} True{} m r u:
      A.zero_le(capm(ahead(r), m))
    case Open{} False{} False{} m r u:
      A.zero_le(capm(ahead(r), m))
    case Beam{} a b m r u:
      A.zero_le(capm(ahead(r), m))
    case End{} a b m r u:
      A.zero_le(capm(ahead(r), m))
    case Load{} a b m r u:
      A.zero_le(capm(ahead(r), m))
    case Haul{} a b m r u:
      A.zero_le(capm(ahead(r), m))
    case Drop{} a b m r u:
      A.zero_le(capm(ahead(r), m))
    case Sink{} a b m r u:
      A.zero_le(capm(ahead(r), m))
    case Dead{} a b m r u:
      A.zero_le(capm(ahead(r), m))

def load_most(kq: Role, a: Bool, b: Bool, m: Maybe<&2, Game.Rot>, r: Game.Rot, u: Bool, -o: B.Sides,
    fa: Yes(heavy(kq)) -> Yes(a) -> Yes(out(Load{}, r, o, u, m)), fb: Yes(heavy(kq)) -> Yes(b) -> Yes(inn(Load{}, r, m)), fu: Yes(is_oven(kq)) -> Yes(Bool.not(u))) ->
    Yes(Nat.is_le(Nat.add(weight(kq, a, b), Nat.add(0n, 0n)), capm(ahead(r), m))):
  match kq a b m r u:
    case Belt{} a b m r u:
      A.zero_le(capm(ahead(r), m))
    case Oven{} True{} True{} None{} Game.East{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} None{} Game.North{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} None{} Game.West{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} None{} Game.South{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.East{}} Game.East{} u:
      {==}
    case Oven{} True{} True{} Some{Game.East{}} Game.North{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.East{}} Game.West{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.East{}} Game.South{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.North{}} Game.East{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.North{}} Game.North{} u:
      {==}
    case Oven{} True{} True{} Some{Game.North{}} Game.West{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.North{}} Game.South{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.West{}} Game.East{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.West{}} Game.North{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.West{}} Game.West{} u:
      {==}
    case Oven{} True{} True{} Some{Game.West{}} Game.South{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.South{}} Game.East{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.South{}} Game.North{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.South{}} Game.West{} u:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.South{}} Game.South{} u:
      {==}
    case Oven{} True{} False{} None{} Game.East{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} None{} Game.North{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} None{} Game.West{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} None{} Game.South{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.East{}} Game.East{} u:
      {==}
    case Oven{} True{} False{} Some{Game.East{}} Game.North{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.East{}} Game.West{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.East{}} Game.South{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.North{}} Game.East{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.North{}} Game.North{} u:
      {==}
    case Oven{} True{} False{} Some{Game.North{}} Game.West{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.North{}} Game.South{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.West{}} Game.East{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.West{}} Game.North{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.West{}} Game.West{} u:
      {==}
    case Oven{} True{} False{} Some{Game.West{}} Game.South{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.South{}} Game.East{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.South{}} Game.North{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.South{}} Game.West{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.South{}} Game.South{} u:
      {==}
    case Oven{} False{} True{} None{} Game.East{} u:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(fb({==}, {==})))
    case Oven{} False{} True{} None{} Game.North{} u:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(fb({==}, {==})))
    case Oven{} False{} True{} None{} Game.West{} u:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(fb({==}, {==})))
    case Oven{} False{} True{} None{} Game.South{} u:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(fb({==}, {==})))
    case Oven{} False{} True{} Some{Game.East{}} Game.East{} u:
      {==}
    case Oven{} False{} True{} Some{Game.East{}} Game.North{} u:
      {==}
    case Oven{} False{} True{} Some{Game.East{}} Game.West{} u:
      {==}
    case Oven{} False{} True{} Some{Game.East{}} Game.South{} u:
      {==}
    case Oven{} False{} True{} Some{Game.North{}} Game.East{} u:
      {==}
    case Oven{} False{} True{} Some{Game.North{}} Game.North{} u:
      {==}
    case Oven{} False{} True{} Some{Game.North{}} Game.West{} u:
      {==}
    case Oven{} False{} True{} Some{Game.North{}} Game.South{} u:
      {==}
    case Oven{} False{} True{} Some{Game.West{}} Game.East{} u:
      {==}
    case Oven{} False{} True{} Some{Game.West{}} Game.North{} u:
      {==}
    case Oven{} False{} True{} Some{Game.West{}} Game.West{} u:
      {==}
    case Oven{} False{} True{} Some{Game.West{}} Game.South{} u:
      {==}
    case Oven{} False{} True{} Some{Game.South{}} Game.East{} u:
      {==}
    case Oven{} False{} True{} Some{Game.South{}} Game.North{} u:
      {==}
    case Oven{} False{} True{} Some{Game.South{}} Game.West{} u:
      {==}
    case Oven{} False{} True{} Some{Game.South{}} Game.South{} u:
      {==}
    case Oven{} False{} False{} m r u:
      A.zero_le(capm(ahead(r), m))
    case Open{} True{} True{} None{} Game.East{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} None{} Game.North{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} None{} Game.West{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} None{} Game.South{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.East{}} Game.East{} u:
      {==}
    case Open{} True{} True{} Some{Game.East{}} Game.North{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.East{}} Game.West{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.East{}} Game.South{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.North{}} Game.East{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.North{}} Game.North{} u:
      {==}
    case Open{} True{} True{} Some{Game.North{}} Game.West{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.North{}} Game.South{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.West{}} Game.East{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.West{}} Game.North{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.West{}} Game.West{} u:
      {==}
    case Open{} True{} True{} Some{Game.West{}} Game.South{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.South{}} Game.East{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.South{}} Game.North{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.South{}} Game.West{} u:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.South{}} Game.South{} u:
      {==}
    case Open{} True{} False{} m r u:
      A.zero_le(capm(ahead(r), m))
    case Open{} False{} True{} m r u:
      A.zero_le(capm(ahead(r), m))
    case Open{} False{} False{} m r u:
      A.zero_le(capm(ahead(r), m))
    case Beam{} a b m r u:
      A.zero_le(capm(ahead(r), m))
    case End{} a b m r u:
      A.zero_le(capm(ahead(r), m))
    case Load{} a b m r u:
      A.zero_le(capm(ahead(r), m))
    case Haul{} a b m r u:
      A.zero_le(capm(ahead(r), m))
    case Drop{} a b m r u:
      A.zero_le(capm(ahead(r), m))
    case Sink{} a b m r u:
      A.zero_le(capm(ahead(r), m))
    case Dead{} a b m r u:
      A.zero_le(capm(ahead(r), m))

def haul_most(kq: Role, a: Bool, b: Bool, m: Maybe<&2, Game.Rot>, r: Game.Rot, u: Bool, -o: B.Sides,
    fa: Yes(heavy(kq)) -> Yes(a) -> Yes(out(Haul{}, r, o, u, m)), fb: Yes(heavy(kq)) -> Yes(b) -> Yes(inn(Haul{}, r, m)), fu: Yes(is_oven(kq)) -> Yes(Bool.not(u))) ->
    Yes(Nat.is_le(Nat.add(weight(kq, a, b), Nat.add(0n, 0n)), capm(ahead(r), m))):
  match kq a b m r u:
    case Belt{} a b m r u:
      A.zero_le(capm(ahead(r), m))
    case Oven{} True{} True{} None{} Game.East{} True{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} None{} Game.East{} False{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} None{} Game.North{} True{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} None{} Game.North{} False{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} None{} Game.West{} True{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} None{} Game.West{} False{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} None{} Game.South{} True{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} None{} Game.South{} False{}:
      Empty.absurd(Yes(Nat.is_le(4n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.East{}} Game.East{} True{}:
      {==}
    case Oven{} True{} True{} Some{Game.East{}} Game.East{} False{}:
      {==}
    case Oven{} True{} True{} Some{Game.East{}} Game.North{} True{}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fb({==}, {==})))
    case Oven{} True{} True{} Some{Game.East{}} Game.North{} False{}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.East{}} Game.West{} True{}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fb({==}, {==})))
    case Oven{} True{} True{} Some{Game.East{}} Game.West{} False{}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.East{}} Game.South{} True{}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fb({==}, {==})))
    case Oven{} True{} True{} Some{Game.East{}} Game.South{} False{}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.North{}} Game.East{} True{}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fb({==}, {==})))
    case Oven{} True{} True{} Some{Game.North{}} Game.East{} False{}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.North{}} Game.North{} True{}:
      {==}
    case Oven{} True{} True{} Some{Game.North{}} Game.North{} False{}:
      {==}
    case Oven{} True{} True{} Some{Game.North{}} Game.West{} True{}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fb({==}, {==})))
    case Oven{} True{} True{} Some{Game.North{}} Game.West{} False{}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.North{}} Game.South{} True{}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fb({==}, {==})))
    case Oven{} True{} True{} Some{Game.North{}} Game.South{} False{}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.West{}} Game.East{} True{}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fb({==}, {==})))
    case Oven{} True{} True{} Some{Game.West{}} Game.East{} False{}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.West{}} Game.North{} True{}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fb({==}, {==})))
    case Oven{} True{} True{} Some{Game.West{}} Game.North{} False{}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.West{}} Game.West{} True{}:
      {==}
    case Oven{} True{} True{} Some{Game.West{}} Game.West{} False{}:
      {==}
    case Oven{} True{} True{} Some{Game.West{}} Game.South{} True{}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fb({==}, {==})))
    case Oven{} True{} True{} Some{Game.West{}} Game.South{} False{}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.South{}} Game.East{} True{}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fb({==}, {==})))
    case Oven{} True{} True{} Some{Game.South{}} Game.East{} False{}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.South{}} Game.North{} True{}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fb({==}, {==})))
    case Oven{} True{} True{} Some{Game.South{}} Game.North{} False{}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.South{}} Game.West{} True{}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fb({==}, {==})))
    case Oven{} True{} True{} Some{Game.South{}} Game.West{} False{}:
      Empty.absurd(Yes(Nat.is_le(4n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} True{} Some{Game.South{}} Game.South{} True{}:
      {==}
    case Oven{} True{} True{} Some{Game.South{}} Game.South{} False{}:
      {==}
    case Oven{} True{} False{} None{} Game.East{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} None{} Game.East{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} None{} Game.North{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} None{} Game.North{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} None{} Game.West{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} None{} Game.West{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} None{} Game.South{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} None{} Game.South{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.East{}} Game.East{} True{}:
      {==}
    case Oven{} True{} False{} Some{Game.East{}} Game.East{} False{}:
      {==}
    case Oven{} True{} False{} Some{Game.East{}} Game.North{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fu({==})))
    case Oven{} True{} False{} Some{Game.East{}} Game.North{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.East{}} Game.West{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fu({==})))
    case Oven{} True{} False{} Some{Game.East{}} Game.West{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.East{}} Game.South{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fu({==})))
    case Oven{} True{} False{} Some{Game.East{}} Game.South{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.North{}} Game.East{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fu({==})))
    case Oven{} True{} False{} Some{Game.North{}} Game.East{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.North{}} Game.North{} True{}:
      {==}
    case Oven{} True{} False{} Some{Game.North{}} Game.North{} False{}:
      {==}
    case Oven{} True{} False{} Some{Game.North{}} Game.West{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fu({==})))
    case Oven{} True{} False{} Some{Game.North{}} Game.West{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.North{}} Game.South{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fu({==})))
    case Oven{} True{} False{} Some{Game.North{}} Game.South{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.West{}} Game.East{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fu({==})))
    case Oven{} True{} False{} Some{Game.West{}} Game.East{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.West{}} Game.North{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fu({==})))
    case Oven{} True{} False{} Some{Game.West{}} Game.North{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.West{}} Game.West{} True{}:
      {==}
    case Oven{} True{} False{} Some{Game.West{}} Game.West{} False{}:
      {==}
    case Oven{} True{} False{} Some{Game.West{}} Game.South{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fu({==})))
    case Oven{} True{} False{} Some{Game.West{}} Game.South{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.South{}} Game.East{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fu({==})))
    case Oven{} True{} False{} Some{Game.South{}} Game.East{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.South{}} Game.North{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fu({==})))
    case Oven{} True{} False{} Some{Game.South{}} Game.North{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.South{}} Game.West{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fu({==})))
    case Oven{} True{} False{} Some{Game.South{}} Game.West{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Oven{} True{} False{} Some{Game.South{}} Game.South{} True{}:
      {==}
    case Oven{} True{} False{} Some{Game.South{}} Game.South{} False{}:
      {==}
    case Oven{} False{} True{} None{} Game.East{} True{}:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(fb({==}, {==})))
    case Oven{} False{} True{} None{} Game.East{} False{}:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(fb({==}, {==})))
    case Oven{} False{} True{} None{} Game.North{} True{}:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(fb({==}, {==})))
    case Oven{} False{} True{} None{} Game.North{} False{}:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(fb({==}, {==})))
    case Oven{} False{} True{} None{} Game.West{} True{}:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(fb({==}, {==})))
    case Oven{} False{} True{} None{} Game.West{} False{}:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(fb({==}, {==})))
    case Oven{} False{} True{} None{} Game.South{} True{}:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(fb({==}, {==})))
    case Oven{} False{} True{} None{} Game.South{} False{}:
      Empty.absurd(Yes(Nat.is_le(1n, 0n)), A.false_true(fb({==}, {==})))
    case Oven{} False{} True{} Some{Game.East{}} Game.East{} True{}:
      {==}
    case Oven{} False{} True{} Some{Game.East{}} Game.East{} False{}:
      {==}
    case Oven{} False{} True{} Some{Game.East{}} Game.North{} True{}:
      {==}
    case Oven{} False{} True{} Some{Game.East{}} Game.North{} False{}:
      {==}
    case Oven{} False{} True{} Some{Game.East{}} Game.West{} True{}:
      {==}
    case Oven{} False{} True{} Some{Game.East{}} Game.West{} False{}:
      {==}
    case Oven{} False{} True{} Some{Game.East{}} Game.South{} True{}:
      {==}
    case Oven{} False{} True{} Some{Game.East{}} Game.South{} False{}:
      {==}
    case Oven{} False{} True{} Some{Game.North{}} Game.East{} True{}:
      {==}
    case Oven{} False{} True{} Some{Game.North{}} Game.East{} False{}:
      {==}
    case Oven{} False{} True{} Some{Game.North{}} Game.North{} True{}:
      {==}
    case Oven{} False{} True{} Some{Game.North{}} Game.North{} False{}:
      {==}
    case Oven{} False{} True{} Some{Game.North{}} Game.West{} True{}:
      {==}
    case Oven{} False{} True{} Some{Game.North{}} Game.West{} False{}:
      {==}
    case Oven{} False{} True{} Some{Game.North{}} Game.South{} True{}:
      {==}
    case Oven{} False{} True{} Some{Game.North{}} Game.South{} False{}:
      {==}
    case Oven{} False{} True{} Some{Game.West{}} Game.East{} True{}:
      {==}
    case Oven{} False{} True{} Some{Game.West{}} Game.East{} False{}:
      {==}
    case Oven{} False{} True{} Some{Game.West{}} Game.North{} True{}:
      {==}
    case Oven{} False{} True{} Some{Game.West{}} Game.North{} False{}:
      {==}
    case Oven{} False{} True{} Some{Game.West{}} Game.West{} True{}:
      {==}
    case Oven{} False{} True{} Some{Game.West{}} Game.West{} False{}:
      {==}
    case Oven{} False{} True{} Some{Game.West{}} Game.South{} True{}:
      {==}
    case Oven{} False{} True{} Some{Game.West{}} Game.South{} False{}:
      {==}
    case Oven{} False{} True{} Some{Game.South{}} Game.East{} True{}:
      {==}
    case Oven{} False{} True{} Some{Game.South{}} Game.East{} False{}:
      {==}
    case Oven{} False{} True{} Some{Game.South{}} Game.North{} True{}:
      {==}
    case Oven{} False{} True{} Some{Game.South{}} Game.North{} False{}:
      {==}
    case Oven{} False{} True{} Some{Game.South{}} Game.West{} True{}:
      {==}
    case Oven{} False{} True{} Some{Game.South{}} Game.West{} False{}:
      {==}
    case Oven{} False{} True{} Some{Game.South{}} Game.South{} True{}:
      {==}
    case Oven{} False{} True{} Some{Game.South{}} Game.South{} False{}:
      {==}
    case Oven{} False{} False{} m r u:
      A.zero_le(capm(ahead(r), m))
    case Open{} True{} True{} None{} Game.East{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} None{} Game.East{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} None{} Game.North{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} None{} Game.North{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} None{} Game.West{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} None{} Game.West{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} None{} Game.South{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} None{} Game.South{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 0n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.East{}} Game.East{} True{}:
      {==}
    case Open{} True{} True{} Some{Game.East{}} Game.East{} False{}:
      {==}
    case Open{} True{} True{} Some{Game.East{}} Game.North{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fb({==}, {==})))
    case Open{} True{} True{} Some{Game.East{}} Game.North{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.East{}} Game.West{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fb({==}, {==})))
    case Open{} True{} True{} Some{Game.East{}} Game.West{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.East{}} Game.South{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fb({==}, {==})))
    case Open{} True{} True{} Some{Game.East{}} Game.South{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.North{}} Game.East{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fb({==}, {==})))
    case Open{} True{} True{} Some{Game.North{}} Game.East{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.North{}} Game.North{} True{}:
      {==}
    case Open{} True{} True{} Some{Game.North{}} Game.North{} False{}:
      {==}
    case Open{} True{} True{} Some{Game.North{}} Game.West{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fb({==}, {==})))
    case Open{} True{} True{} Some{Game.North{}} Game.West{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.North{}} Game.South{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fb({==}, {==})))
    case Open{} True{} True{} Some{Game.North{}} Game.South{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.West{}} Game.East{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fb({==}, {==})))
    case Open{} True{} True{} Some{Game.West{}} Game.East{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.West{}} Game.North{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fb({==}, {==})))
    case Open{} True{} True{} Some{Game.West{}} Game.North{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.West{}} Game.West{} True{}:
      {==}
    case Open{} True{} True{} Some{Game.West{}} Game.West{} False{}:
      {==}
    case Open{} True{} True{} Some{Game.West{}} Game.South{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fb({==}, {==})))
    case Open{} True{} True{} Some{Game.West{}} Game.South{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.South{}} Game.East{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fb({==}, {==})))
    case Open{} True{} True{} Some{Game.South{}} Game.East{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.South{}} Game.North{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fb({==}, {==})))
    case Open{} True{} True{} Some{Game.South{}} Game.North{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.South{}} Game.West{} True{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fb({==}, {==})))
    case Open{} True{} True{} Some{Game.South{}} Game.West{} False{}:
      Empty.absurd(Yes(Nat.is_le(3n, 1n)), A.false_true(fa({==}, {==})))
    case Open{} True{} True{} Some{Game.South{}} Game.South{} True{}:
      {==}
    case Open{} True{} True{} Some{Game.South{}} Game.South{} False{}:
      {==}
    case Open{} True{} False{} m r u:
      A.zero_le(capm(ahead(r), m))
    case Open{} False{} True{} m r u:
      A.zero_le(capm(ahead(r), m))
    case Open{} False{} False{} m r u:
      A.zero_le(capm(ahead(r), m))
    case Beam{} a b m r u:
      A.zero_le(capm(ahead(r), m))
    case End{} a b m r u:
      A.zero_le(capm(ahead(r), m))
    case Load{} a b m r u:
      A.zero_le(capm(ahead(r), m))
    case Haul{} a b m r u:
      A.zero_le(capm(ahead(r), m))
    case Drop{} a b m r u:
      A.zero_le(capm(ahead(r), m))
    case Sink{} a b m r u:
      A.zero_le(capm(ahead(r), m))
    case Dead{} a b m r u:
      A.zero_le(capm(ahead(r), m))

# ---- Load against room in a print ----

# i, p: a block. j, q: another.
def out_step(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +j: Nat, +q: B.Tile, +b: Here(all_of(m), j, q),
    h: Yes(heavy(kd(m, j, q))), y: Yes(is_it(source(World{m, n, rs, ls}, j, q), i))) -> Yes(out(kd(m, i, p), B.rot_of(p), open_at(m, i), is_unl(B.block_of(q)), B.touching(p, q))):
  hands_out(m, i, p, j, q, b, h, Pl.and_l(hands(m, i, p, j, q), Bool.not(is_oven(kd(m, i, p)) && is_oven(kd(m, j, q))),
    leads_edge(True{}, m, rs, rk(rs, j), j, q, i, p, source_e(m, n, rs, ls, i, p, j, q, a, y))))

def in_step(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +j: Nat, +q: B.Tile,
    h: Yes(heavy(kd(m, j, q))), y: Yes(is_it(way_out(World{m, n, rs, ls}, j, q), i))) -> Yes(inn(kd(m, i, p), B.rot_of(p), B.touching(p, q))):
  hands_in(m, i, p, j, q, a, h, Pl.and_l(hands(m, j, q, i, p), Bool.not(is_oven(kd(m, i, p))) || is_tray(kd(m, j, q)),
    leads_edge(False{}, m, ls, rk(ls, j), j, q, i, p, way_out_e(m, n, rs, ls, i, p, j, q, a, y))))

def out_side(k: Role, +r: Game.Rot, o: B.Sides, u: Bool, m: Maybe<&2, Game.Rot>, y: Yes(out(k, r, o, u, m))) -> Yes(B.is_side(m)):
  match m:
    case None{}:
      y
    case Some{d}:
      {==}

def inn_side(k: Role, r: Game.Rot, m: Maybe<&2, Game.Rot>, y: Yes(inn(k, r, m))) -> Yes(B.is_side(m)):
  match m:
    case None{}:
      y
    case Some{d}:
      {==}

def oven_unl(b: B.Block, d: B.Dock, w: Maybe<&2, B.Way>, y: Yes(is_oven(role(b, d, w)))) -> Yes(Bool.not(is_unl(b))):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}
    case B.Unloader{}:
      y

def kd_unl(m: Site, +j: Nat, +q: B.Tile, y: Yes(is_oven(kd(m, j, q)))) -> Yes(Bool.not(is_unl(B.block_of(q)))):
  match m:
    case Site{+all, ds}:
      oven_unl(B.block_of(q), B.dock_at(ds, Some{j}), B.link_way(all, q), y)

# No block is above itself.
def ring_raw(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +j: Nat, +q: B.Tile, +b: Here(all_of(m), j, q),
    y: Yes(is_it(source(World{m, n, rs, ls}, j, q), i)), z: Yes(is_it(source(World{m, n, rs, ls}, i, p), j))) -> Empty:
  no_ring(True{}, m, rs, i, p, j, q, source_e(m, n, rs, ls, i, p, j, q, a, y), source_e(m, n, rs, ls, j, q, i, p, b, z))

def ring_out(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +j: Nat, +q: B.Tile, +b: Here(all_of(m), j, q),
    y: Yes(is_it(way_out(World{m, n, rs, ls}, j, q), i)), z: Yes(is_it(way_out(World{m, n, rs, ls}, i, p), j))) -> Empty:
  no_ring(False{}, m, ls, i, p, j, q, way_out_e(m, n, rs, ls, i, p, j, q, a, y), way_out_e(m, n, rs, ls, j, q, i, p, b, z))

# Beside a block that takes no links.
def no_link(+m: Site, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +q: B.Tile, n: Yes(Bool.not(is_span(B.block_of(p)))), y: Yes(beamed(link(m, q), i))) -> Empty:
  yes_no(is_span(B.block_of(p)), Pl.and_r(is_span(B.block_of(q)), is_span(B.block_of(p)), link_span(m, q, i, p, a, y)), n)

def aside_side(m: Maybe<&2, Game.Rot>, +kp: Role, +rp: Game.Rot, o: B.Sides, kq: Role, rq: Game.Rot, u: Bool, y: Yes(aside(m, kp, rp, o, kq, rq, u))) -> Yes(B.is_side(m)):
  match m:
    case None{}:
      y
    case Some{d}:
      {==}

def or_left(a: Bool, b: Bool, y: Yes(a || b), n: Yes(Bool.not(b))) -> Yes(a):
  match a b:
    case True{} b:
      {==}
    case False{} True{}:
      n
    case False{} False{}:
      y

def hands_side(+m: Site, +i: Nat, +p: B.Tile, +j: Nat, +q: B.Tile, y: Yes(aside(B.touching(p, q), kd(m, i, p), B.rot_of(p), open_at(m, i), kd(m, j, q), B.rot_of(q), is_unl(B.block_of(q)))) | Yes(beamed(link(m, p), j)),
    n: Yes(beamed(link(m, p), j)) -> Empty) -> Yes(O.side(p, q)):
  match y:
    case Inl{z}:
      aside_side(B.touching(p, q), kd(m, i, p), B.rot_of(p), open_at(m, i), kd(m, j, q), B.rot_of(q), is_unl(B.block_of(q)), z)
    case Inr{z}:
      Empty.absurd(Yes(O.side(p, q)), n(z))

def hands_or(+m: Site, +i: Nat, +p: B.Tile, +j: Nat, +q: B.Tile, y: Yes(hands(m, i, p, j, q))) ->
    Yes(aside(B.touching(p, q), kd(m, i, p), B.rot_of(p), open_at(m, i), kd(m, j, q), B.rot_of(q), is_unl(B.block_of(q)))) | Yes(beamed(link(m, p), j)):
  O.or_e(aside(B.touching(p, q), kd(m, i, p), B.rot_of(p), open_at(m, i), kd(m, j, q), B.rot_of(q), is_unl(B.block_of(q))), beamed(link(m, p), j), y)

# The block that i hands its silicon to, when i is no bridge.
def x_side(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +j: Nat, +q: B.Tile, +b: Here(all_of(m), j, q), +s: Yes(Bool.not(is_span(B.block_of(p)))),
    y: Yes(is_it(way_out(World{m, n, rs, ls}, i, p), j))) -> Yes(O.side(p, q)):
  hands_side(m, i, p, j, q, hands_or(m, i, p, j, q, Pl.and_l(hands(m, i, p, j, q), Bool.not(is_oven(kd(m, j, q))) || is_tray(kd(m, i, p)),
    leads_edge(False{}, m, ls, rk(ls, i), i, p, j, q, way_out_e(m, n, rs, ls, j, q, i, p, b, y)))),
    z => yes_no(is_span(B.block_of(p)), Pl.and_l(is_span(B.block_of(p)), is_span(B.block_of(q)), link_span(m, p, j, q, b, z)), s))

def x_oven(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +j: Nat, +q: B.Tile, +b: Here(all_of(m), j, q), t: Yes(Bool.not(is_tray(kd(m, i, p)))),
    y: Yes(is_it(way_out(World{m, n, rs, ls}, i, p), j))) -> Yes(Bool.not(is_oven(kd(m, j, q)))):
  or_left(Bool.not(is_oven(kd(m, j, q))), is_tray(kd(m, i, p)), Pl.and_r(hands(m, i, p, j, q), Bool.not(is_oven(kd(m, j, q))) || is_tray(kd(m, i, p)),
    leads_edge(False{}, m, ls, rk(ls, i), i, p, j, q, way_out_e(m, n, rs, ls, j, q, i, p, b, y))), t)

# The block that i gets its raw items from, if no link brings them.
def z_side(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +j: Nat, +q: B.Tile, +b: Here(all_of(m), j, q), s: Yes(beamed(link(m, q), i)) -> Empty,
    y: Yes(is_it(source(World{m, n, rs, ls}, i, p), j))) -> Yes(O.side(p, q)):
  O.side_flip(q, p, hands_side(m, j, q, i, p, hands_or(m, j, q, i, p, Pl.and_l(hands(m, j, q, i, p), Bool.not(is_oven(kd(m, j, q)) && is_oven(kd(m, i, p))),
    leads_edge(True{}, m, rs, rk(rs, i), i, p, j, q, source_e(m, n, rs, ls, j, q, i, p, b, y)))), s))

# ---- All that hangs on a block, kind by kind ----

def meet(x: Maybe<&2, Nat>, z: Maybe<&2, Nat>) -> Bool:
  match x z:
    case None{} z:
      False{}
    case Some{u} None{}:
      False{}
    case Some{u} Some{v}:
      Nat.is_eq(u, v)

def meet_i(x: Maybe<&2, Nat>, z: Maybe<&2, Nat>, +j: Nat, y: Yes(is_it(x, j)), w: Yes(is_it(z, j))) -> Yes(meet(x, z)):
  match x z:
    case None{} z:
      y
    case Some{u} None{}:
      w
    case Some{+u} Some{+v}:
      %Equal.sym(Nat, u, j, O.same_nat(u, j, y)) : Yes(Nat.is_eq(_, v))
      %Equal.sym(Nat, v, j, O.same_nat(v, j, w)) : Yes(Nat.is_eq(j, _))
      A.is_eq_refl(j)

# A block that a link comes to.
type Target is Data:
  Target{m: Site, i: Nat}

def linked(+g: Target, +j: Nat, +q: B.Tile) -> Bool:
  match g:
    case Target{m, i}:
      beamed(link(m, q), i)

def fed(+m: Site, +i: Nat) -> Bool:
  some(~Target, ~linked, Target{m, i}, all_of(m), 0n)

def not_fed(+m: Site, +i: Nat, +j: Nat, +q: B.Tile, +b: Here(all_of(m), j, q), n: Yes(Bool.not(fed(m, i))), y: Yes(beamed(link(m, q), i))) -> Empty:
  yes_no(fed(m, i), some_at(~Target, ~linked, Target{m, i}, all_of(m), j, q, b, y), n)

# Kinds that take nothing from a heavy block, and that hand nothing to one.
def deaf(k: Role) -> Bool:
  match k:
    case End{}:
      True{}
    case Haul{}:
      True{}
    case Drop{}:
      True{}
    case Dead{}:
      True{}
    case o:
      False{}

def mute(k: Role) -> Bool:
  match k:
    case Beam{}:
      True{}
    case Sink{}:
      True{}
    case Dead{}:
      True{}
    case o:
      False{}

def deaf_e(k: Role, r: Game.Rot, m: Maybe<&2, Game.Rot>, d: Yes(deaf(k)), y: Yes(inn(k, r, m))) -> Empty:
  match k m:
    case Belt{} m:
      A.false_true(d)
    case Oven{} m:
      A.false_true(d)
    case Open{} m:
      A.false_true(d)
    case Beam{} m:
      A.false_true(d)
    case End{} None{}:
      A.false_true(y)
    case End{} Some{e}:
      A.false_true(y)
    case Load{} m:
      A.false_true(d)
    case Haul{} None{}:
      A.false_true(y)
    case Haul{} Some{e}:
      A.false_true(y)
    case Drop{} None{}:
      A.false_true(y)
    case Drop{} Some{e}:
      A.false_true(y)
    case Sink{} m:
      A.false_true(d)
    case Dead{} None{}:
      A.false_true(y)
    case Dead{} Some{e}:
      A.false_true(y)

def mute_e(k: Role, +r: Game.Rot, o: B.Sides, u: Bool, m: Maybe<&2, Game.Rot>, d: Yes(mute(k)), y: Yes(out(k, r, o, u, m))) -> Empty:
  match k m:
    case Belt{} m:
      A.false_true(d)
    case Oven{} m:
      A.false_true(d)
    case Open{} m:
      A.false_true(d)
    case Beam{} None{}:
      A.false_true(y)
    case Beam{} Some{e}:
      A.false_true(y)
    case End{} m:
      A.false_true(d)
    case Load{} m:
      A.false_true(d)
    case Haul{} m:
      A.false_true(d)
    case Drop{} m:
      A.false_true(d)
    case Sink{} None{}:
      A.false_true(y)
    case Sink{} Some{e}:
      A.false_true(y)
    case Dead{} None{}:
      A.false_true(y)
    case Dead{} Some{e}:
      A.false_true(y)

def no_in(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +j: Nat, +q: B.Tile,
    +h: Yes(heavy(kd(m, j, q))), +y: Yes(is_it(way_out(World{m, n, rs, ls}, j, q), i)), z: Yes(Bool.not(pos(rk(ls, i)))) | Yes(deaf(kd(m, i, p)))) -> Empty:
  match z:
    case Inl{c}:
      yes_no(pos(rk(ls, i)), leads_pos(False{}, m, ls, rk(ls, j), j, q, i, p, way_out_e(m, n, rs, ls, i, p, j, q, a, y)), c)
    case Inr{c}:
      deaf_e(kd(m, i, p), B.rot_of(p), B.touching(p, q), c, in_step(m, n, rs, ls, i, p, a, j, q, h, y))

def no_out(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +j: Nat, +q: B.Tile, +b: Here(all_of(m), j, q),
    +h: Yes(heavy(kd(m, j, q))), +y: Yes(is_it(source(World{m, n, rs, ls}, j, q), i)), z: Yes(Bool.not(pos(rk(rs, i)))) | Yes(mute(kd(m, i, p)))) -> Empty:
  match z:
    case Inl{c}:
      yes_no(pos(rk(rs, i)), leads_pos(True{}, m, rs, rk(rs, j), j, q, i, p, source_e(m, n, rs, ls, i, p, j, q, a, y)), c)
    case Inr{c}:
      mute_e(kd(m, i, p), B.rot_of(p), open_at(m, i), is_unl(B.block_of(q)), B.touching(p, q), c, out_step(m, n, rs, ls, i, p, a, j, q, b, h, y))

def both_at(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +sp: Yes(Bool.not(is_span(B.block_of(p)))), +tr: Yes(Bool.not(is_tray(kd(m, i, p)))), +nl: Yes(Bool.not(fed(m, i))), +df: Yes(Bool.not(meet(way_out(World{m, n, rs, ls}, i, p), source(World{m, n, rs, ls}, i, p)))), +j: Nat, +q: B.Tile, +b: Here(all_of(m), j, q)) -> Yes(Nat.is_le(load(View{World{m, n, rs, ls}, i, p, Caps{4n, 4n, 4n, 4n}, 4n, way_out(World{m, n, rs, ls}, i, p), 3n, source(World{m, n, rs, ls}, i, p)}, j, q), room(View{World{m, n, rs, ls}, i, p, Caps{4n, 4n, 4n, 4n}, 4n, way_out(World{m, n, rs, ls}, i, p), 3n, source(World{m, n, rs, ls}, i, p)}, j, q))):
  both_most(kd(m, j, q), is_it(source(World{m, n, rs, ls}, j, q), i), is_it(way_out(World{m, n, rs, ls}, j, q), i), is_it(way_out(World{m, n, rs, ls}, i, p), j), is_it(source(World{m, n, rs, ls}, i, p), j), B.touching(p, q),
    h => y => out_side(kd(m, i, p), B.rot_of(p), open_at(m, i), is_unl(B.block_of(q)), B.touching(p, q), out_step(m, n, rs, ls, i, p, a, j, q, b, h, y)),
    h => y => inn_side(kd(m, i, p), B.rot_of(p), B.touching(p, q), in_step(m, n, rs, ls, i, p, a, j, q, h, y)),
    y => x_side(m, n, rs, ls, i, p, j, q, b, sp, y), y => x_oven(m, n, rs, ls, i, p, j, q, b, tr, y),
    y => z_side(m, n, rs, ls, i, p, j, q, b, w => not_fed(m, i, j, q, b, nl, w), y),
    y => z => ring_raw(m, n, rs, ls, i, p, a, j, q, b, y, z), y => z => ring_out(m, n, rs, ls, i, p, a, j, q, b, y, z),
    y => z => yes_no(meet(way_out(World{m, n, rs, ls}, i, p), source(World{m, n, rs, ls}, i, p)), meet_i(way_out(World{m, n, rs, ls}, i, p), source(World{m, n, rs, ls}, i, p), j, y, z), df))

def both_sum(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +sp: Yes(Bool.not(is_span(B.block_of(p)))), +tr: Yes(Bool.not(is_tray(kd(m, i, p)))), +nl: Yes(Bool.not(fed(m, i))), +df: Yes(Bool.not(meet(way_out(World{m, n, rs, ls}, i, p), source(World{m, n, rs, ls}, i, p)))), ts: +List<B.Tile>, +k: Nat, +s: {O.from(all_of(m), k) == ts : +List<B.Tile>}) ->
    Yes(Nat.is_le(sum(~View, ~load, View{World{m, n, rs, ls}, i, p, Caps{4n, 4n, 4n, 4n}, 4n, way_out(World{m, n, rs, ls}, i, p), 3n, source(World{m, n, rs, ls}, i, p)}, ts, k), sum(~View, ~room, View{World{m, n, rs, ls}, i, p, Caps{4n, 4n, 4n, 4n}, 4n, way_out(World{m, n, rs, ls}, i, p), 3n, source(World{m, n, rs, ls}, i, p)}, ts, k))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +v = {View{World{m, n, rs, ls}, i, p, Caps{4n, 4n, 4n, 4n}, 4n, way_out(World{m, n, rs, ls}, i, p), 3n, source(World{m, n, rs, ls}, i, p)} : View}
      A.add_le_add(load(v, k, t), room(v, k, t), sum(~View, ~load, v, r, 1n+k), sum(~View, ~room, v, r, 1n+k), both_at(m, n, rs, ls, i, p, a, sp, tr, nl, df, k, t, O.here(all_of(m), k, t, r, s)),
        both_sum(m, n, rs, ls, i, p, a, sp, tr, nl, df, r, 1n+k, O.next(all_of(m), k, t, r, s)))

def both_hung(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +sp: Yes(Bool.not(is_span(B.block_of(p)))), +tr: Yes(Bool.not(is_tray(kd(m, i, p)))), +nl: Yes(Bool.not(fed(m, i))), +df: Yes(Bool.not(meet(way_out(World{m, n, rs, ls}, i, p), source(World{m, n, rs, ls}, i, p)))), +ap: Yes(B.apart(all_of(m))), +z2: Yes(Nat.is_le(B.size(B.block_of(p)), 2n))) ->
    Yes(Nat.is_le(Nat.add(hung(World{m, n, rs, ls}, i, all_of(m), 0n), Nat.add(F.gate(got(way_out(World{m, n, rs, ls}, i, p)), 4n), F.gate(got(source(World{m, n, rs, ls}, i, p)), 3n))), Nat.mul(caps_all(Caps{4n, 4n, 4n, 4n}), B.size(B.block_of(p))))):
  fits(World{m, n, rs, ls}, i, p, Caps{4n, 4n, 4n, 4n}, 4n, way_out(World{m, n, rs, ls}, i, p), 3n, source(World{m, n, rs, ls}, i, p), ap, z2, there_i(~Goal, ~leads, Goal{False{}, m, ls, rk(ls, i), i, p}, all_of(m), way_out(World{m, n, rs, ls}, i, p), pick_ok(~Goal, ~leads, Goal{False{}, m, ls, rk(ls, i), i, p}, all_of(m), all_of(m), 0n, {==})), there_i(~Goal, ~leads, Goal{True{}, m, rs, rk(rs, i), i, p}, all_of(m), source(World{m, n, rs, ls}, i, p), pick_ok(~Goal, ~leads, Goal{True{}, m, rs, rk(rs, i), i, p}, all_of(m), all_of(m), 0n, {==})),
    both_sum(m, n, rs, ls, i, p, a, sp, tr, nl, df, all_of(m), 0n, {==}))

def leaf_at(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +sp: Yes(Bool.not(is_span(B.block_of(p)))), +tr: Yes(Bool.not(is_tray(kd(m, i, p)))), +j: Nat, +q: B.Tile, +b: Here(all_of(m), j, q)) -> Yes(Nat.is_le(load(View{World{m, n, rs, ls}, i, p, Caps{4n, 4n, 4n, 4n}, 4n, way_out(World{m, n, rs, ls}, i, p), 0n, None{}}, j, q), room(View{World{m, n, rs, ls}, i, p, Caps{4n, 4n, 4n, 4n}, 4n, way_out(World{m, n, rs, ls}, i, p), 0n, None{}}, j, q))):
  leaf_most(kd(m, j, q), is_it(source(World{m, n, rs, ls}, j, q), i), is_it(way_out(World{m, n, rs, ls}, j, q), i), is_it(way_out(World{m, n, rs, ls}, i, p), j), B.touching(p, q),
    h => y => out_side(kd(m, i, p), B.rot_of(p), open_at(m, i), is_unl(B.block_of(q)), B.touching(p, q), out_step(m, n, rs, ls, i, p, a, j, q, b, h, y)),
    h => y => inn_side(kd(m, i, p), B.rot_of(p), B.touching(p, q), in_step(m, n, rs, ls, i, p, a, j, q, h, y)),
    y => x_side(m, n, rs, ls, i, p, j, q, b, sp, y), y => x_oven(m, n, rs, ls, i, p, j, q, b, tr, y), y => z => ring_out(m, n, rs, ls, i, p, a, j, q, b, y, z))

def leaf_sum(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +sp: Yes(Bool.not(is_span(B.block_of(p)))), +tr: Yes(Bool.not(is_tray(kd(m, i, p)))), ts: +List<B.Tile>, +k: Nat, +s: {O.from(all_of(m), k) == ts : +List<B.Tile>}) ->
    Yes(Nat.is_le(sum(~View, ~load, View{World{m, n, rs, ls}, i, p, Caps{4n, 4n, 4n, 4n}, 4n, way_out(World{m, n, rs, ls}, i, p), 0n, None{}}, ts, k), sum(~View, ~room, View{World{m, n, rs, ls}, i, p, Caps{4n, 4n, 4n, 4n}, 4n, way_out(World{m, n, rs, ls}, i, p), 0n, None{}}, ts, k))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +v = {View{World{m, n, rs, ls}, i, p, Caps{4n, 4n, 4n, 4n}, 4n, way_out(World{m, n, rs, ls}, i, p), 0n, None{}} : View}
      A.add_le_add(load(v, k, t), room(v, k, t), sum(~View, ~load, v, r, 1n+k), sum(~View, ~room, v, r, 1n+k), leaf_at(m, n, rs, ls, i, p, a, sp, tr, k, t, O.here(all_of(m), k, t, r, s)),
        leaf_sum(m, n, rs, ls, i, p, a, sp, tr, r, 1n+k, O.next(all_of(m), k, t, r, s)))

def leaf_hung(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +sp: Yes(Bool.not(is_span(B.block_of(p)))), +tr: Yes(Bool.not(is_tray(kd(m, i, p)))), +ap: Yes(B.apart(all_of(m))), +z2: Yes(Nat.is_le(B.size(B.block_of(p)), 2n))) ->
    Yes(Nat.is_le(Nat.add(hung(World{m, n, rs, ls}, i, all_of(m), 0n), Nat.add(F.gate(got(way_out(World{m, n, rs, ls}, i, p)), 4n), F.gate(got(None{}), 0n))), Nat.mul(caps_all(Caps{4n, 4n, 4n, 4n}), B.size(B.block_of(p))))):
  fits(World{m, n, rs, ls}, i, p, Caps{4n, 4n, 4n, 4n}, 4n, way_out(World{m, n, rs, ls}, i, p), 0n, None{}, ap, z2, there_i(~Goal, ~leads, Goal{False{}, m, ls, rk(ls, i), i, p}, all_of(m), way_out(World{m, n, rs, ls}, i, p), pick_ok(~Goal, ~leads, Goal{False{}, m, ls, rk(ls, i), i, p}, all_of(m), all_of(m), 0n, {==})), {==},
    leaf_sum(m, n, rs, ls, i, p, a, sp, tr, all_of(m), 0n, {==}))

def in_at(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +nl: Yes(Bool.not(fed(m, i))), +nb: Yes(Bool.not(pos(rk(ls, i))) || deaf(kd(m, i, p))), +j: Nat, +q: B.Tile, +b: Here(all_of(m), j, q)) -> Yes(Nat.is_le(load(View{World{m, n, rs, ls}, i, p, Caps{3n, 3n, 3n, 3n}, 0n, None{}, 3n, source(World{m, n, rs, ls}, i, p)}, j, q), room(View{World{m, n, rs, ls}, i, p, Caps{3n, 3n, 3n, 3n}, 0n, None{}, 3n, source(World{m, n, rs, ls}, i, p)}, j, q))):
  in_most(kd(m, j, q), is_it(source(World{m, n, rs, ls}, j, q), i), is_it(way_out(World{m, n, rs, ls}, j, q), i), is_it(source(World{m, n, rs, ls}, i, p), j), B.touching(p, q),
    h => y => out_side(kd(m, i, p), B.rot_of(p), open_at(m, i), is_unl(B.block_of(q)), B.touching(p, q), out_step(m, n, rs, ls, i, p, a, j, q, b, h, y)),
    h => y => no_in(m, n, rs, ls, i, p, a, j, q, h, y, O.or_e(Bool.not(pos(rk(ls, i))), deaf(kd(m, i, p)), nb)),
    y => z_side(m, n, rs, ls, i, p, j, q, b, w => not_fed(m, i, j, q, b, nl, w), y), y => z => ring_raw(m, n, rs, ls, i, p, a, j, q, b, y, z))

def in_sum(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +nl: Yes(Bool.not(fed(m, i))), +nb: Yes(Bool.not(pos(rk(ls, i))) || deaf(kd(m, i, p))), ts: +List<B.Tile>, +k: Nat, +s: {O.from(all_of(m), k) == ts : +List<B.Tile>}) ->
    Yes(Nat.is_le(sum(~View, ~load, View{World{m, n, rs, ls}, i, p, Caps{3n, 3n, 3n, 3n}, 0n, None{}, 3n, source(World{m, n, rs, ls}, i, p)}, ts, k), sum(~View, ~room, View{World{m, n, rs, ls}, i, p, Caps{3n, 3n, 3n, 3n}, 0n, None{}, 3n, source(World{m, n, rs, ls}, i, p)}, ts, k))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +v = {View{World{m, n, rs, ls}, i, p, Caps{3n, 3n, 3n, 3n}, 0n, None{}, 3n, source(World{m, n, rs, ls}, i, p)} : View}
      A.add_le_add(load(v, k, t), room(v, k, t), sum(~View, ~load, v, r, 1n+k), sum(~View, ~room, v, r, 1n+k), in_at(m, n, rs, ls, i, p, a, nl, nb, k, t, O.here(all_of(m), k, t, r, s)),
        in_sum(m, n, rs, ls, i, p, a, nl, nb, r, 1n+k, O.next(all_of(m), k, t, r, s)))

def in_hung(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +nl: Yes(Bool.not(fed(m, i))), +nb: Yes(Bool.not(pos(rk(ls, i))) || deaf(kd(m, i, p))), +ap: Yes(B.apart(all_of(m))), +z2: Yes(Nat.is_le(B.size(B.block_of(p)), 2n))) ->
    Yes(Nat.is_le(Nat.add(hung(World{m, n, rs, ls}, i, all_of(m), 0n), Nat.add(F.gate(got(None{}), 0n), F.gate(got(source(World{m, n, rs, ls}, i, p)), 3n))), Nat.mul(caps_all(Caps{3n, 3n, 3n, 3n}), B.size(B.block_of(p))))):
  fits(World{m, n, rs, ls}, i, p, Caps{3n, 3n, 3n, 3n}, 0n, None{}, 3n, source(World{m, n, rs, ls}, i, p), ap, z2, {==}, there_i(~Goal, ~leads, Goal{True{}, m, rs, rk(rs, i), i, p}, all_of(m), source(World{m, n, rs, ls}, i, p), pick_ok(~Goal, ~leads, Goal{True{}, m, rs, rk(rs, i), i, p}, all_of(m), all_of(m), 0n, {==})),
    in_sum(m, n, rs, ls, i, p, a, nl, nb, all_of(m), 0n, {==}))

def out_at(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +na: Yes(Bool.not(pos(rk(rs, i))) || mute(kd(m, i, p))), +j: Nat, +q: B.Tile, +b: Here(all_of(m), j, q)) -> Yes(Nat.is_le(load(View{World{m, n, rs, ls}, i, p, Caps{1n, 1n, 1n, 1n}, 0n, None{}, 0n, None{}}, j, q), room(View{World{m, n, rs, ls}, i, p, Caps{1n, 1n, 1n, 1n}, 0n, None{}, 0n, None{}}, j, q))):
  out_most(kd(m, j, q), is_it(source(World{m, n, rs, ls}, j, q), i), is_it(way_out(World{m, n, rs, ls}, j, q), i), B.touching(p, q),
    h => y => no_out(m, n, rs, ls, i, p, a, j, q, b, h, y, O.or_e(Bool.not(pos(rk(rs, i))), mute(kd(m, i, p)), na)),
    h => y => inn_side(kd(m, i, p), B.rot_of(p), B.touching(p, q), in_step(m, n, rs, ls, i, p, a, j, q, h, y)))

def out_sum(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +na: Yes(Bool.not(pos(rk(rs, i))) || mute(kd(m, i, p))), ts: +List<B.Tile>, +k: Nat, +s: {O.from(all_of(m), k) == ts : +List<B.Tile>}) ->
    Yes(Nat.is_le(sum(~View, ~load, View{World{m, n, rs, ls}, i, p, Caps{1n, 1n, 1n, 1n}, 0n, None{}, 0n, None{}}, ts, k), sum(~View, ~room, View{World{m, n, rs, ls}, i, p, Caps{1n, 1n, 1n, 1n}, 0n, None{}, 0n, None{}}, ts, k))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +v = {View{World{m, n, rs, ls}, i, p, Caps{1n, 1n, 1n, 1n}, 0n, None{}, 0n, None{}} : View}
      A.add_le_add(load(v, k, t), room(v, k, t), sum(~View, ~load, v, r, 1n+k), sum(~View, ~room, v, r, 1n+k), out_at(m, n, rs, ls, i, p, a, na, k, t, O.here(all_of(m), k, t, r, s)),
        out_sum(m, n, rs, ls, i, p, a, na, r, 1n+k, O.next(all_of(m), k, t, r, s)))

def out_hung(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +na: Yes(Bool.not(pos(rk(rs, i))) || mute(kd(m, i, p))), +ap: Yes(B.apart(all_of(m))), +z2: Yes(Nat.is_le(B.size(B.block_of(p)), 2n))) ->
    Yes(Nat.is_le(Nat.add(hung(World{m, n, rs, ls}, i, all_of(m), 0n), Nat.add(F.gate(got(None{}), 0n), F.gate(got(None{}), 0n))), Nat.mul(caps_all(Caps{1n, 1n, 1n, 1n}), B.size(B.block_of(p))))):
  fits(World{m, n, rs, ls}, i, p, Caps{1n, 1n, 1n, 1n}, 0n, None{}, 0n, None{}, ap, z2, {==}, {==},
    out_sum(m, n, rs, ls, i, p, a, na, all_of(m), 0n, {==}))

def wide_at(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +j: Nat, +q: B.Tile, +b: Here(all_of(m), j, q)) -> Yes(Nat.is_le(load(View{World{m, n, rs, ls}, i, p, Caps{4n, 4n, 4n, 4n}, 0n, None{}, 0n, None{}}, j, q), room(View{World{m, n, rs, ls}, i, p, Caps{4n, 4n, 4n, 4n}, 0n, None{}, 0n, None{}}, j, q))):
  wide_most(kd(m, j, q), is_it(source(World{m, n, rs, ls}, j, q), i), is_it(way_out(World{m, n, rs, ls}, j, q), i), B.touching(p, q),
    h => y => out_side(kd(m, i, p), B.rot_of(p), open_at(m, i), is_unl(B.block_of(q)), B.touching(p, q), out_step(m, n, rs, ls, i, p, a, j, q, b, h, y)),
    h => y => inn_side(kd(m, i, p), B.rot_of(p), B.touching(p, q), in_step(m, n, rs, ls, i, p, a, j, q, h, y)))

def wide_sum(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), ts: +List<B.Tile>, +k: Nat, +s: {O.from(all_of(m), k) == ts : +List<B.Tile>}) ->
    Yes(Nat.is_le(sum(~View, ~load, View{World{m, n, rs, ls}, i, p, Caps{4n, 4n, 4n, 4n}, 0n, None{}, 0n, None{}}, ts, k), sum(~View, ~room, View{World{m, n, rs, ls}, i, p, Caps{4n, 4n, 4n, 4n}, 0n, None{}, 0n, None{}}, ts, k))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +v = {View{World{m, n, rs, ls}, i, p, Caps{4n, 4n, 4n, 4n}, 0n, None{}, 0n, None{}} : View}
      A.add_le_add(load(v, k, t), room(v, k, t), sum(~View, ~load, v, r, 1n+k), sum(~View, ~room, v, r, 1n+k), wide_at(m, n, rs, ls, i, p, a, k, t, O.here(all_of(m), k, t, r, s)),
        wide_sum(m, n, rs, ls, i, p, a, r, 1n+k, O.next(all_of(m), k, t, r, s)))

def wide_hung(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +ap: Yes(B.apart(all_of(m))), +z2: Yes(Nat.is_le(B.size(B.block_of(p)), 2n))) ->
    Yes(Nat.is_le(Nat.add(hung(World{m, n, rs, ls}, i, all_of(m), 0n), Nat.add(F.gate(got(None{}), 0n), F.gate(got(None{}), 0n))), Nat.mul(caps_all(Caps{4n, 4n, 4n, 4n}), B.size(B.block_of(p))))):
  fits(World{m, n, rs, ls}, i, p, Caps{4n, 4n, 4n, 4n}, 0n, None{}, 0n, None{}, ap, z2, {==}, {==},
    wide_sum(m, n, rs, ls, i, p, a, all_of(m), 0n, {==}))

def on_belt_at(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +ek: {kd(m, i, p) == Belt{} : Role}, +j: Nat, +q: B.Tile, +b: Here(all_of(m), j, q)) -> Yes(Nat.is_le(load(View{World{m, n, rs, ls}, i, p, ahead(B.rot_of(p)), 0n, None{}, 0n, None{}}, j, q), room(View{World{m, n, rs, ls}, i, p, ahead(B.rot_of(p)), 0n, None{}, 0n, None{}}, j, q))):
  belt_most(kd(m, j, q), is_it(source(World{m, n, rs, ls}, j, q), i), is_it(way_out(World{m, n, rs, ls}, j, q), i), B.touching(p, q), B.rot_of(p), is_unl(B.block_of(q)), open_at(m, i),
    h => y => (%ek : Yes(out(_, B.rot_of(p), open_at(m, i), is_unl(B.block_of(q)), B.touching(p, q)))
      out_step(m, n, rs, ls, i, p, a, j, q, b, h, y)), h => y => (%ek : Yes(inn(_, B.rot_of(p), B.touching(p, q)))
      in_step(m, n, rs, ls, i, p, a, j, q, h, y)), y => kd_unl(m, j, q, y))

def on_belt_sum(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +ek: {kd(m, i, p) == Belt{} : Role}, ts: +List<B.Tile>, +k: Nat, +s: {O.from(all_of(m), k) == ts : +List<B.Tile>}) ->
    Yes(Nat.is_le(sum(~View, ~load, View{World{m, n, rs, ls}, i, p, ahead(B.rot_of(p)), 0n, None{}, 0n, None{}}, ts, k), sum(~View, ~room, View{World{m, n, rs, ls}, i, p, ahead(B.rot_of(p)), 0n, None{}, 0n, None{}}, ts, k))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +v = {View{World{m, n, rs, ls}, i, p, ahead(B.rot_of(p)), 0n, None{}, 0n, None{}} : View}
      A.add_le_add(load(v, k, t), room(v, k, t), sum(~View, ~load, v, r, 1n+k), sum(~View, ~room, v, r, 1n+k), on_belt_at(m, n, rs, ls, i, p, a, ek, k, t, O.here(all_of(m), k, t, r, s)),
        on_belt_sum(m, n, rs, ls, i, p, a, ek, r, 1n+k, O.next(all_of(m), k, t, r, s)))

def on_belt_hung(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +ek: {kd(m, i, p) == Belt{} : Role}, +ap: Yes(B.apart(all_of(m))), +z2: Yes(Nat.is_le(B.size(B.block_of(p)), 2n))) ->
    Yes(Nat.is_le(Nat.add(hung(World{m, n, rs, ls}, i, all_of(m), 0n), Nat.add(F.gate(got(None{}), 0n), F.gate(got(None{}), 0n))), Nat.mul(caps_all(ahead(B.rot_of(p))), B.size(B.block_of(p))))):
  fits(World{m, n, rs, ls}, i, p, ahead(B.rot_of(p)), 0n, None{}, 0n, None{}, ap, z2, {==}, {==},
    on_belt_sum(m, n, rs, ls, i, p, a, ek, all_of(m), 0n, {==}))

def on_load_at(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +ek: {kd(m, i, p) == Load{} : Role}, +j: Nat, +q: B.Tile, +b: Here(all_of(m), j, q)) -> Yes(Nat.is_le(load(View{World{m, n, rs, ls}, i, p, ahead(B.rot_of(p)), 0n, None{}, 0n, None{}}, j, q), room(View{World{m, n, rs, ls}, i, p, ahead(B.rot_of(p)), 0n, None{}, 0n, None{}}, j, q))):
  load_most(kd(m, j, q), is_it(source(World{m, n, rs, ls}, j, q), i), is_it(way_out(World{m, n, rs, ls}, j, q), i), B.touching(p, q), B.rot_of(p), is_unl(B.block_of(q)), open_at(m, i),
    h => y => (%ek : Yes(out(_, B.rot_of(p), open_at(m, i), is_unl(B.block_of(q)), B.touching(p, q)))
      out_step(m, n, rs, ls, i, p, a, j, q, b, h, y)), h => y => (%ek : Yes(inn(_, B.rot_of(p), B.touching(p, q)))
      in_step(m, n, rs, ls, i, p, a, j, q, h, y)), y => kd_unl(m, j, q, y))

def on_load_sum(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +ek: {kd(m, i, p) == Load{} : Role}, ts: +List<B.Tile>, +k: Nat, +s: {O.from(all_of(m), k) == ts : +List<B.Tile>}) ->
    Yes(Nat.is_le(sum(~View, ~load, View{World{m, n, rs, ls}, i, p, ahead(B.rot_of(p)), 0n, None{}, 0n, None{}}, ts, k), sum(~View, ~room, View{World{m, n, rs, ls}, i, p, ahead(B.rot_of(p)), 0n, None{}, 0n, None{}}, ts, k))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +v = {View{World{m, n, rs, ls}, i, p, ahead(B.rot_of(p)), 0n, None{}, 0n, None{}} : View}
      A.add_le_add(load(v, k, t), room(v, k, t), sum(~View, ~load, v, r, 1n+k), sum(~View, ~room, v, r, 1n+k), on_load_at(m, n, rs, ls, i, p, a, ek, k, t, O.here(all_of(m), k, t, r, s)),
        on_load_sum(m, n, rs, ls, i, p, a, ek, r, 1n+k, O.next(all_of(m), k, t, r, s)))

def on_load_hung(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +ek: {kd(m, i, p) == Load{} : Role}, +ap: Yes(B.apart(all_of(m))), +z2: Yes(Nat.is_le(B.size(B.block_of(p)), 2n))) ->
    Yes(Nat.is_le(Nat.add(hung(World{m, n, rs, ls}, i, all_of(m), 0n), Nat.add(F.gate(got(None{}), 0n), F.gate(got(None{}), 0n))), Nat.mul(caps_all(ahead(B.rot_of(p))), B.size(B.block_of(p))))):
  fits(World{m, n, rs, ls}, i, p, ahead(B.rot_of(p)), 0n, None{}, 0n, None{}, ap, z2, {==}, {==},
    on_load_sum(m, n, rs, ls, i, p, a, ek, all_of(m), 0n, {==}))

def on_haul_at(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +ek: {kd(m, i, p) == Haul{} : Role}, +j: Nat, +q: B.Tile, +b: Here(all_of(m), j, q)) -> Yes(Nat.is_le(load(View{World{m, n, rs, ls}, i, p, ahead(B.rot_of(p)), 0n, None{}, 0n, None{}}, j, q), room(View{World{m, n, rs, ls}, i, p, ahead(B.rot_of(p)), 0n, None{}, 0n, None{}}, j, q))):
  haul_most(kd(m, j, q), is_it(source(World{m, n, rs, ls}, j, q), i), is_it(way_out(World{m, n, rs, ls}, j, q), i), B.touching(p, q), B.rot_of(p), is_unl(B.block_of(q)), open_at(m, i),
    h => y => (%ek : Yes(out(_, B.rot_of(p), open_at(m, i), is_unl(B.block_of(q)), B.touching(p, q)))
      out_step(m, n, rs, ls, i, p, a, j, q, b, h, y)), h => y => (%ek : Yes(inn(_, B.rot_of(p), B.touching(p, q)))
      in_step(m, n, rs, ls, i, p, a, j, q, h, y)), y => kd_unl(m, j, q, y))

def on_haul_sum(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +ek: {kd(m, i, p) == Haul{} : Role}, ts: +List<B.Tile>, +k: Nat, +s: {O.from(all_of(m), k) == ts : +List<B.Tile>}) ->
    Yes(Nat.is_le(sum(~View, ~load, View{World{m, n, rs, ls}, i, p, ahead(B.rot_of(p)), 0n, None{}, 0n, None{}}, ts, k), sum(~View, ~room, View{World{m, n, rs, ls}, i, p, ahead(B.rot_of(p)), 0n, None{}, 0n, None{}}, ts, k))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +v = {View{World{m, n, rs, ls}, i, p, ahead(B.rot_of(p)), 0n, None{}, 0n, None{}} : View}
      A.add_le_add(load(v, k, t), room(v, k, t), sum(~View, ~load, v, r, 1n+k), sum(~View, ~room, v, r, 1n+k), on_haul_at(m, n, rs, ls, i, p, a, ek, k, t, O.here(all_of(m), k, t, r, s)),
        on_haul_sum(m, n, rs, ls, i, p, a, ek, r, 1n+k, O.next(all_of(m), k, t, r, s)))

def on_haul_hung(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +ek: {kd(m, i, p) == Haul{} : Role}, +ap: Yes(B.apart(all_of(m))), +z2: Yes(Nat.is_le(B.size(B.block_of(p)), 2n))) ->
    Yes(Nat.is_le(Nat.add(hung(World{m, n, rs, ls}, i, all_of(m), 0n), Nat.add(F.gate(got(None{}), 0n), F.gate(got(None{}), 0n))), Nat.mul(caps_all(ahead(B.rot_of(p))), B.size(B.block_of(p))))):
  fits(World{m, n, rs, ls}, i, p, ahead(B.rot_of(p)), 0n, None{}, 0n, None{}, ap, z2, {==}, {==},
    on_haul_sum(m, n, rs, ls, i, p, a, ek, all_of(m), 0n, {==}))

# The end of a bridge gives on its open sides.
def shut(o: B.Sides) -> Caps:
  match o:
    case B.Sides{e, n, w, s}:
      Caps{Nat.mul(3n, O.bit(e)), Nat.mul(3n, O.bit(n)), Nat.mul(3n, O.bit(w)), Nat.mul(3n, O.bit(s))}

def three_i(b: Bool, y: Yes(b || False{})) -> Yes(Nat.is_le(3n, Nat.mul(3n, O.bit(b)))):
  match b:
    case True{}:
      {==}
    case False{}:
      y

def end_out(o: B.Sides, r: Game.Rot, u: Bool, m: Maybe<&2, Game.Rot>, y: Yes(out(End{}, r, o, u, m))) -> Yes(Nat.is_le(3n, capm(shut(o), m))):
  match o:
    case B.Sides{e, n, w, s}:
      match m:
        case None{}:
          y
        case Some{Game.East{}}:
          three_i(e, y)
        case Some{Game.North{}}:
          three_i(n, y)
        case Some{Game.West{}}:
          three_i(w, y)
        case Some{Game.South{}}:
          three_i(s, y)

def end_most(kq: Role, a: Bool, b: Bool, +c: Nat, fa: Yes(heavy(kq)) -> Yes(a) -> Yes(Nat.is_le(3n, c)), nb: Yes(heavy(kq)) -> Yes(b) -> Empty) ->
    Yes(Nat.is_le(Nat.add(weight(kq, a, b), Nat.add(0n, 0n)), c)):
  match kq a b:
    case Belt{} a b:
      A.zero_le(c)
    case Beam{} a b:
      A.zero_le(c)
    case End{} a b:
      A.zero_le(c)
    case Load{} a b:
      A.zero_le(c)
    case Haul{} a b:
      A.zero_le(c)
    case Drop{} a b:
      A.zero_le(c)
    case Sink{} a b:
      A.zero_le(c)
    case Dead{} a b:
      A.zero_le(c)
    case Oven{} a True{}:
      Empty.absurd(Yes(Nat.is_le(Nat.add(weight(Oven{}, a, True{}), Nat.add(0n, 0n)), c)), nb({==}, {==}))
    case Oven{} True{} False{}:
      fa({==}, {==})
    case Oven{} False{} False{}:
      A.zero_le(c)
    case Open{} a True{}:
      Empty.absurd(Yes(Nat.is_le(Nat.add(weight(Open{}, a, True{}), Nat.add(0n, 0n)), c)), nb({==}, {==}))
    case Open{} True{} False{}:
      A.zero_le(c)
    case Open{} False{} False{}:
      A.zero_le(c)

def end_at(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +ek: {kd(m, i, p) == End{} : Role}, +j: Nat, +q: B.Tile, +b: Here(all_of(m), j, q)) -> Yes(Nat.is_le(load(View{World{m, n, rs, ls}, i, p, shut(open_at(m, i)), 0n, None{}, 0n, None{}}, j, q), room(View{World{m, n, rs, ls}, i, p, shut(open_at(m, i)), 0n, None{}, 0n, None{}}, j, q))):
  end_most(kd(m, j, q), is_it(source(World{m, n, rs, ls}, j, q), i), is_it(way_out(World{m, n, rs, ls}, j, q), i), capm(shut(open_at(m, i)), B.touching(p, q)),
    h => y => end_out(open_at(m, i), B.rot_of(p), is_unl(B.block_of(q)), B.touching(p, q), (%ek : Yes(out(_, B.rot_of(p), open_at(m, i), is_unl(B.block_of(q)), B.touching(p, q)))
      out_step(m, n, rs, ls, i, p, a, j, q, b, h, y))), h => y => deaf_e(End{}, B.rot_of(p), B.touching(p, q), {==}, (%ek : Yes(inn(_, B.rot_of(p), B.touching(p, q)))
      in_step(m, n, rs, ls, i, p, a, j, q, h, y))))

def end_sum(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +ek: {kd(m, i, p) == End{} : Role}, ts: +List<B.Tile>, +k: Nat, +s: {O.from(all_of(m), k) == ts : +List<B.Tile>}) ->
    Yes(Nat.is_le(sum(~View, ~load, View{World{m, n, rs, ls}, i, p, shut(open_at(m, i)), 0n, None{}, 0n, None{}}, ts, k), sum(~View, ~room, View{World{m, n, rs, ls}, i, p, shut(open_at(m, i)), 0n, None{}, 0n, None{}}, ts, k))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +v = {View{World{m, n, rs, ls}, i, p, shut(open_at(m, i)), 0n, None{}, 0n, None{}} : View}
      A.add_le_add(load(v, k, t), room(v, k, t), sum(~View, ~load, v, r, 1n+k), sum(~View, ~room, v, r, 1n+k), end_at(m, n, rs, ls, i, p, a, ek, k, t, O.here(all_of(m), k, t, r, s)),
        end_sum(m, n, rs, ls, i, p, a, ek, r, 1n+k, O.next(all_of(m), k, t, r, s)))

def end_hung(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +ek: {kd(m, i, p) == End{} : Role}, +ap: Yes(B.apart(all_of(m))), +z2: Yes(Nat.is_le(B.size(B.block_of(p)), 2n))) ->
    Yes(Nat.is_le(Nat.add(hung(World{m, n, rs, ls}, i, all_of(m), 0n), Nat.add(F.gate(got(None{}), 0n), F.gate(got(None{}), 0n))), Nat.mul(caps_all(shut(open_at(m, i))), B.size(B.block_of(p))))):
  fits(World{m, n, rs, ls}, i, p, shut(open_at(m, i)), 0n, None{}, 0n, None{}, ap, z2, {==}, {==},
    end_sum(m, n, rs, ls, i, p, a, ek, all_of(m), 0n, {==}))

# ---- No block carries more than nine for each of its tiles ----

def drop_e(+h: Nat, +e: Nat, +c: Nat, +q: Nat, x: Yes(Nat.is_le(Nat.add(h, e), c)), y: Yes(Nat.is_le(c, Nat.add(q, e)))) -> Yes(Nat.is_le(h, q)):
  T.lin(T.Claim{T.V{0n}, T.V{3n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.V{3n}, T.V{1n}}}], [h, e, c, q], (x, (y, Unit{})), {==})

def fed_go(+m: Site, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +sp: Yes(Bool.not(is_span(B.block_of(p)))), f: Found(~Target, ~linked, Target{m, i}, all_of(m))) -> Empty:
  (+j, x) = f
  (+q, z) = x
  (h, y) = z
  no_link(m, i, p, a, q, sp, y)

def unfed(+m: Site, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +sp: Yes(Bool.not(is_span(B.block_of(p))))) -> Yes(Bool.not(fed(m, i))):
  not_i(fed(m, i), y => fed_go(m, i, p, a, sp, some_e(~Target, ~linked, Target{m, i}, all_of(m), all_of(m), 0n, {==}, y)))

# A block that hangs on nothing is not reached.
def no_raw(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +c: Nat, +g: Grown(True{}, m, n, rs, c), +sd: Yes(Bool.not(seed(m, n, i, p))), +e: {got(source(World{m, n, rs, ls}, i, p)) == False{} : Bool}) -> Yes(Bool.not(pos(rk(rs, i)))):
  not_i(pos(rk(rs, i)), r => A.false_true(Equal.trans(Bool, False{}, got(source(World{m, n, rs, ls}, i, p)), True{}, Equal.sym(Bool, got(source(World{m, n, rs, ls}, i, p)), False{}, e), rooted_e(True{}, m, n, rs, c, g, i, p, a, r, sd))))

def no_way(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +c: Nat, +g: Grown(False{}, m, n, ls, c), +sd: Yes(Bool.not(seed(m, n, i, p))), +e: {got(way_out(World{m, n, rs, ls}, i, p)) == False{} : Bool}) -> Yes(Bool.not(pos(rk(ls, i)))):
  not_i(pos(rk(ls, i)), r => A.false_true(Equal.trans(Bool, False{}, got(way_out(World{m, n, rs, ls}, i, p)), True{}, Equal.sym(Bool, got(way_out(World{m, n, rs, ls}, i, p)), False{}, e), rooted_e(False{}, m, n, ls, c, g, i, p, a, r, sd))))

def out_ok(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +ap: Yes(B.apart(all_of(m))), +s1: {B.size(B.block_of(p)) == 1n : Nat}, +na: Yes(Bool.not(pos(rk(rs, i))) || mute(kd(m, i, p)))) -> Yes(Nat.is_le(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 9n)):
  drop_e(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 0n, 4n, 9n, (%s1 : Yes(Nat.is_le(Nat.add(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 0n), Nat.mul(4n, _)))
    out_hung(m, n, rs, ls, i, p, a, na, ap, (%Equal.sym(Nat, B.size(B.block_of(p)), 1n, s1) : Yes(Nat.is_le(_, 2n))
      {==}))), {==})

def take_go(gz: Bool, +m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +cr: Nat, +gr: Grown(True{}, m, n, rs, cr), +cl: Nat, +gl: Grown(False{}, m, n, ls, cl), +ap: Yes(B.apart(all_of(m))), +s1: {B.size(B.block_of(p)) == 1n : Nat}, +sd: Yes(Bool.not(seed(m, n, i, p))), +nl: Yes(Bool.not(fed(m, i))), +nb: Yes(Bool.not(pos(rk(ls, i))) || deaf(kd(m, i, p))),
    +e: {got(source(World{m, n, rs, ls}, i, p)) == gz : Bool}) -> Yes(Nat.is_le(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 9n)):
  match gz:
    case True{}:
      drop_e(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 3n, 12n, 9n, (%s1 : Yes(Nat.is_le(Nat.add(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 3n), Nat.mul(12n, _)))
        %e : Yes(Nat.is_le(Nat.add(hung(World{m, n, rs, ls}, i, all_of(m), 0n), F.gate(_, 3n)), Nat.mul(12n, B.size(B.block_of(p)))))
        in_hung(m, n, rs, ls, i, p, a, nl, nb, ap, (%Equal.sym(Nat, B.size(B.block_of(p)), 1n, s1) : Yes(Nat.is_le(_, 2n))
          {==}))), {==})
    case False{}:
      out_ok(m, n, rs, ls, i, p, a, ap, s1, O.or_l(Bool.not(pos(rk(rs, i))), mute(kd(m, i, p)), no_raw(m, n, rs, ls, i, p, a, cr, gr, sd, e)))

def take_ok(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +cr: Nat, +gr: Grown(True{}, m, n, rs, cr), +cl: Nat, +gl: Grown(False{}, m, n, ls, cl), +ap: Yes(B.apart(all_of(m))), +s1: {B.size(B.block_of(p)) == 1n : Nat}, +sd: Yes(Bool.not(seed(m, n, i, p))), +nl: Yes(Bool.not(fed(m, i))), +nb: Yes(Bool.not(pos(rk(ls, i))) || deaf(kd(m, i, p)))) -> Yes(Nat.is_le(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 9n)):
  take_go(got(source(World{m, n, rs, ls}, i, p)), m, n, rs, ls, i, p, a, cr, gr, cl, gl, ap, s1, sd, nl, nb, {==})

def meet_got(x: Maybe<&2, Nat>, -z: Maybe<&2, Nat>, y: Yes(meet(x, z))) -> Yes(got(x)):
  match x:
    case None{}:
      y
    case Some{u}:
      {==}

def nine_more(+h: Nat, +l: Nat, x: Yes(Nat.is_le(h, 9n))) -> Yes(Nat.is_le(h, Nat.add(9n, l))):
  A.le_trans(h, 9n, Nat.add(9n, l), x, A.le_add_r(9n, l))

def open_go(mt: Bool, gx: Bool, gz: Bool, +m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +cr: Nat, +gr: Grown(True{}, m, n, rs, cr), +cl: Nat, +gl: Grown(False{}, m, n, ls, cl), +ap: Yes(B.apart(all_of(m))), +s1: {B.size(B.block_of(p)) == 1n : Nat}, +sd: Yes(Bool.not(seed(m, n, i, p))), +sp: Yes(Bool.not(is_span(B.block_of(p)))), +tr: Yes(Bool.not(is_tray(kd(m, i, p)))),
    +e: {meet(way_out(World{m, n, rs, ls}, i, p), source(World{m, n, rs, ls}, i, p)) == mt : Bool}, +ex: {got(way_out(World{m, n, rs, ls}, i, p)) == gx : Bool}, +ez: {got(source(World{m, n, rs, ls}, i, p)) == gz : Bool}) ->
    Yes(Nat.is_le(hung(World{m, n, rs, ls}, i, all_of(m), 0n), Nat.add(9n, Nat.mul(3n, O.bit(mt))))):
  match mt gx gz:
    case True{} False{} gz:
      Empty.absurd(Yes(Nat.is_le(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 12n)), A.false_true(Equal.trans(Bool, False{}, got(way_out(World{m, n, rs, ls}, i, p)), True{}, Equal.sym(Bool, got(way_out(World{m, n, rs, ls}, i, p)), False{}, ex), meet_got(way_out(World{m, n, rs, ls}, i, p), source(World{m, n, rs, ls}, i, p), e))))
    case True{} True{} gz:
      drop_e(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 4n, 16n, 12n, (%s1 : Yes(Nat.is_le(Nat.add(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 4n), Nat.mul(16n, _)))
        %ex : Yes(Nat.is_le(Nat.add(hung(World{m, n, rs, ls}, i, all_of(m), 0n), Nat.add(F.gate(_, 4n), 0n)), Nat.mul(16n, B.size(B.block_of(p)))))
        leaf_hung(m, n, rs, ls, i, p, a, sp, tr, ap, (%Equal.sym(Nat, B.size(B.block_of(p)), 1n, s1) : Yes(Nat.is_le(_, 2n))
          {==}))), {==})
    case False{} False{} gz:
      nine_more(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 0n, take_ok(m, n, rs, ls, i, p, a, cr, gr, cl, gl, ap, s1, sd, unfed(m, i, p, a, sp), O.or_l(Bool.not(pos(rk(ls, i))), deaf(kd(m, i, p)), no_way(m, n, rs, ls, i, p, a, cl, gl, sd, ex))))
    case False{} True{} False{}:
      nine_more(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 0n, out_ok(m, n, rs, ls, i, p, a, ap, s1, O.or_l(Bool.not(pos(rk(rs, i))), mute(kd(m, i, p)), no_raw(m, n, rs, ls, i, p, a, cr, gr, sd, ez))))
    case False{} True{} True{}:
      drop_e(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 7n, 16n, 9n, (%s1 : Yes(Nat.is_le(Nat.add(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 7n), Nat.mul(16n, _)))
        %ex : Yes(Nat.is_le(Nat.add(hung(World{m, n, rs, ls}, i, all_of(m), 0n), Nat.add(F.gate(_, 4n), 3n)), Nat.mul(16n, B.size(B.block_of(p)))))
        %ez : Yes(Nat.is_le(Nat.add(hung(World{m, n, rs, ls}, i, all_of(m), 0n), Nat.add(F.gate(got(way_out(World{m, n, rs, ls}, i, p)), 4n), F.gate(_, 3n))), Nat.mul(16n, B.size(B.block_of(p)))))
        both_hung(m, n, rs, ls, i, p, a, sp, tr, unfed(m, i, p, a, sp), (%Equal.sym(Bool, meet(way_out(World{m, n, rs, ls}, i, p), source(World{m, n, rs, ls}, i, p)), False{}, e) : Yes(Bool.not(_))
          {==}), ap, (%Equal.sym(Nat, B.size(B.block_of(p)), 1n, s1) : Yes(Nat.is_le(_, 2n))
          {==}))), {==})

def open_ok(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +cr: Nat, +gr: Grown(True{}, m, n, rs, cr), +cl: Nat, +gl: Grown(False{}, m, n, ls, cl), +ap: Yes(B.apart(all_of(m))), +s1: {B.size(B.block_of(p)) == 1n : Nat}, +sd: Yes(Bool.not(seed(m, n, i, p))), +sp: Yes(Bool.not(is_span(B.block_of(p)))), +tr: Yes(Bool.not(is_tray(kd(m, i, p))))) ->
    Yes(Nat.is_le(hung(World{m, n, rs, ls}, i, all_of(m), 0n), Nat.add(9n, Nat.mul(3n, O.bit(meet(way_out(World{m, n, rs, ls}, i, p), source(World{m, n, rs, ls}, i, p))))))):
  open_go(meet(way_out(World{m, n, rs, ls}, i, p), source(World{m, n, rs, ls}, i, p)), got(way_out(World{m, n, rs, ls}, i, p)), got(source(World{m, n, rs, ls}, i, p)), m, n, rs, ls, i, p, a, cr, gr, cl, gl, ap, s1, sd, sp, tr, {==}, {==}, {==})

def ahead_seven(r: Game.Rot) -> {caps_all(ahead(r)) == 7n : Nat}:
  match r:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def on_belt_ok(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +ap: Yes(B.apart(all_of(m))), +s1: {B.size(B.block_of(p)) == 1n : Nat}, +ek: {kd(m, i, p) == Belt{} : Role}) -> Yes(Nat.is_le(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 9n)):
  drop_e(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 0n, 7n, 9n, (%s1 : Yes(Nat.is_le(Nat.add(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 0n), Nat.mul(7n, _)))
    %ahead_seven(B.rot_of(p)) : Yes(Nat.is_le(Nat.add(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 0n), Nat.mul(_, B.size(B.block_of(p)))))
    on_belt_hung(m, n, rs, ls, i, p, a, ek, ap, (%Equal.sym(Nat, B.size(B.block_of(p)), 1n, s1) : Yes(Nat.is_le(_, 2n))
      {==}))), {==})

def on_load_ok(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +ap: Yes(B.apart(all_of(m))), +s1: {B.size(B.block_of(p)) == 1n : Nat}, +ek: {kd(m, i, p) == Load{} : Role}) -> Yes(Nat.is_le(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 9n)):
  drop_e(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 0n, 7n, 9n, (%s1 : Yes(Nat.is_le(Nat.add(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 0n), Nat.mul(7n, _)))
    %ahead_seven(B.rot_of(p)) : Yes(Nat.is_le(Nat.add(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 0n), Nat.mul(_, B.size(B.block_of(p)))))
    on_load_hung(m, n, rs, ls, i, p, a, ek, ap, (%Equal.sym(Nat, B.size(B.block_of(p)), 1n, s1) : Yes(Nat.is_le(_, 2n))
      {==}))), {==})

def on_haul_ok(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +ap: Yes(B.apart(all_of(m))), +s1: {B.size(B.block_of(p)) == 1n : Nat}, +ek: {kd(m, i, p) == Haul{} : Role}) -> Yes(Nat.is_le(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 9n)):
  drop_e(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 0n, 7n, 9n, (%s1 : Yes(Nat.is_le(Nat.add(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 0n), Nat.mul(7n, _)))
    %ahead_seven(B.rot_of(p)) : Yes(Nat.is_le(Nat.add(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 0n), Nat.mul(_, B.size(B.block_of(p)))))
    on_haul_hung(m, n, rs, ls, i, p, a, ek, ap, (%Equal.sym(Nat, B.size(B.block_of(p)), 1n, s1) : Yes(Nat.is_le(_, 2n))
      {==}))), {==})

# ---- The end of a bridge that a link comes to ----

def shut_nine(a: Bool, b: Bool, c: Bool, d: Bool, r: Game.Rot, y: Yes(comp(a, b, c, d, r))) ->
    Yes(Nat.is_le(caps_all(shut(B.Sides{Bool.not(a), Bool.not(b), Bool.not(c), Bool.not(d)})), 9n)):
  match a b c d r:
    case True{} True{} True{} True{} Game.East{}:
      {==}
    case True{} True{} True{} True{} Game.North{}:
      {==}
    case True{} True{} True{} True{} Game.West{}:
      {==}
    case True{} True{} True{} True{} Game.South{}:
      {==}
    case True{} True{} True{} False{} Game.East{}:
      {==}
    case True{} True{} True{} False{} Game.North{}:
      {==}
    case True{} True{} True{} False{} Game.West{}:
      {==}
    case True{} True{} True{} False{} Game.South{}:
      Empty.absurd(Yes(Nat.is_le(3n, 9n)), A.false_true(y))
    case True{} True{} False{} True{} Game.East{}:
      {==}
    case True{} True{} False{} True{} Game.North{}:
      {==}
    case True{} True{} False{} True{} Game.West{}:
      Empty.absurd(Yes(Nat.is_le(3n, 9n)), A.false_true(y))
    case True{} True{} False{} True{} Game.South{}:
      {==}
    case True{} True{} False{} False{} Game.East{}:
      {==}
    case True{} True{} False{} False{} Game.North{}:
      {==}
    case True{} True{} False{} False{} Game.West{}:
      Empty.absurd(Yes(Nat.is_le(6n, 9n)), A.false_true(y))
    case True{} True{} False{} False{} Game.South{}:
      Empty.absurd(Yes(Nat.is_le(6n, 9n)), A.false_true(y))
    case True{} False{} True{} True{} Game.East{}:
      {==}
    case True{} False{} True{} True{} Game.North{}:
      Empty.absurd(Yes(Nat.is_le(3n, 9n)), A.false_true(y))
    case True{} False{} True{} True{} Game.West{}:
      {==}
    case True{} False{} True{} True{} Game.South{}:
      {==}
    case True{} False{} True{} False{} Game.East{}:
      {==}
    case True{} False{} True{} False{} Game.North{}:
      Empty.absurd(Yes(Nat.is_le(6n, 9n)), A.false_true(y))
    case True{} False{} True{} False{} Game.West{}:
      {==}
    case True{} False{} True{} False{} Game.South{}:
      Empty.absurd(Yes(Nat.is_le(6n, 9n)), A.false_true(y))
    case True{} False{} False{} True{} Game.East{}:
      {==}
    case True{} False{} False{} True{} Game.North{}:
      Empty.absurd(Yes(Nat.is_le(6n, 9n)), A.false_true(y))
    case True{} False{} False{} True{} Game.West{}:
      Empty.absurd(Yes(Nat.is_le(6n, 9n)), A.false_true(y))
    case True{} False{} False{} True{} Game.South{}:
      {==}
    case True{} False{} False{} False{} Game.East{}:
      {==}
    case True{} False{} False{} False{} Game.North{}:
      Empty.absurd(Yes(Nat.is_le(9n, 9n)), A.false_true(y))
    case True{} False{} False{} False{} Game.West{}:
      Empty.absurd(Yes(Nat.is_le(9n, 9n)), A.false_true(y))
    case True{} False{} False{} False{} Game.South{}:
      Empty.absurd(Yes(Nat.is_le(9n, 9n)), A.false_true(y))
    case False{} True{} True{} True{} Game.East{}:
      Empty.absurd(Yes(Nat.is_le(3n, 9n)), A.false_true(y))
    case False{} True{} True{} True{} Game.North{}:
      {==}
    case False{} True{} True{} True{} Game.West{}:
      {==}
    case False{} True{} True{} True{} Game.South{}:
      {==}
    case False{} True{} True{} False{} Game.East{}:
      Empty.absurd(Yes(Nat.is_le(6n, 9n)), A.false_true(y))
    case False{} True{} True{} False{} Game.North{}:
      {==}
    case False{} True{} True{} False{} Game.West{}:
      {==}
    case False{} True{} True{} False{} Game.South{}:
      Empty.absurd(Yes(Nat.is_le(6n, 9n)), A.false_true(y))
    case False{} True{} False{} True{} Game.East{}:
      Empty.absurd(Yes(Nat.is_le(6n, 9n)), A.false_true(y))
    case False{} True{} False{} True{} Game.North{}:
      {==}
    case False{} True{} False{} True{} Game.West{}:
      Empty.absurd(Yes(Nat.is_le(6n, 9n)), A.false_true(y))
    case False{} True{} False{} True{} Game.South{}:
      {==}
    case False{} True{} False{} False{} Game.East{}:
      Empty.absurd(Yes(Nat.is_le(9n, 9n)), A.false_true(y))
    case False{} True{} False{} False{} Game.North{}:
      {==}
    case False{} True{} False{} False{} Game.West{}:
      Empty.absurd(Yes(Nat.is_le(9n, 9n)), A.false_true(y))
    case False{} True{} False{} False{} Game.South{}:
      Empty.absurd(Yes(Nat.is_le(9n, 9n)), A.false_true(y))
    case False{} False{} True{} True{} Game.East{}:
      Empty.absurd(Yes(Nat.is_le(6n, 9n)), A.false_true(y))
    case False{} False{} True{} True{} Game.North{}:
      Empty.absurd(Yes(Nat.is_le(6n, 9n)), A.false_true(y))
    case False{} False{} True{} True{} Game.West{}:
      {==}
    case False{} False{} True{} True{} Game.South{}:
      {==}
    case False{} False{} True{} False{} Game.East{}:
      Empty.absurd(Yes(Nat.is_le(9n, 9n)), A.false_true(y))
    case False{} False{} True{} False{} Game.North{}:
      Empty.absurd(Yes(Nat.is_le(9n, 9n)), A.false_true(y))
    case False{} False{} True{} False{} Game.West{}:
      {==}
    case False{} False{} True{} False{} Game.South{}:
      Empty.absurd(Yes(Nat.is_le(9n, 9n)), A.false_true(y))
    case False{} False{} False{} True{} Game.East{}:
      Empty.absurd(Yes(Nat.is_le(9n, 9n)), A.false_true(y))
    case False{} False{} False{} True{} Game.North{}:
      Empty.absurd(Yes(Nat.is_le(9n, 9n)), A.false_true(y))
    case False{} False{} False{} True{} Game.West{}:
      Empty.absurd(Yes(Nat.is_le(9n, 9n)), A.false_true(y))
    case False{} False{} False{} True{} Game.South{}:
      {==}
    case False{} False{} False{} False{} Game.East{}:
      Empty.absurd(Yes(Nat.is_le(12n, 9n)), A.false_true(y))
    case False{} False{} False{} False{} Game.North{}:
      Empty.absurd(Yes(Nat.is_le(12n, 9n)), A.false_true(y))
    case False{} False{} False{} False{} Game.West{}:
      Empty.absurd(Yes(Nat.is_le(12n, 9n)), A.false_true(y))
    case False{} False{} False{} False{} Game.South{}:
      Empty.absurd(Yes(Nat.is_le(12n, 9n)), A.false_true(y))

def comes_i(w: Maybe<&2, B.Way>, +i: Nat, y: Yes(beamed(w, i))) -> &d:Game.Rot -> Yes(B.comes(w, i, d)):
  match w:
    case None{}:
      Empty.absurd(&d:Game.Rot -> Yes(False{}), A.false_true(y))
    case Some{B.Way{+k, +e}}:
      (B.back(e), Pl.and_i(Nat.is_eq(k, i), P.same_rot(B.back(e), B.back(e)), y, same_rot_refl(B.back(e))))

def any_at(ts: +List<B.Tile>, +all: +List<B.Tile>, +i: Nat, +d: Game.Rot, j: Nat, +t: B.Tile, h: Here(ts, j, t), y: Yes(B.comes(B.link_way(all, t), i, d))) -> Yes(B.any_comes(ts, all, i, d)):
  match ts j:
    case Nil{} j:
      Empty.absurd(Yes(False{}), none_some(t, h))
    case Con{+u, +r} 0n:
      O.or_l(B.comes(B.link_way(all, u), i, d), B.any_comes(r, all, i, d), (%Equal.sym(B.Tile, u, t, some_is(u, t, h)) : Yes(B.comes(B.link_way(all, _), i, d))
        y))
    case Con{+u, +r} 1n+k:
      O.or_r(B.comes(B.link_way(all, u), i, d), B.any_comes(r, all, i, d), any_at(r, all, i, d, k, t, h, y))

def comp_any(+all: +List<B.Tile>, +i: Nat, d: Game.Rot, y: Yes(B.any_comes(all, all, i, d))) ->
    Yes(comp(B.any_comes(all, all, i, Game.East{}), B.any_comes(all, all, i, Game.North{}), B.any_comes(all, all, i, Game.West{}), B.any_comes(all, all, i, Game.South{}), d)):
  match d:
    case Game.East{}:
      y
    case Game.North{}:
      y
    case Game.West{}:
      y
    case Game.South{}:
      y

def shut_two(+all: +List<B.Tile>, +i: Nat, +j: Nat, +t: B.Tile, h: Here(all, j, t), c: &d:Game.Rot -> Yes(B.comes(B.link_way(all, t), i, d))) -> Yes(Nat.is_le(caps_all(shut(B.open_sides(all, i))), 9n)):
  (+d, y) = c
  shut_nine(B.any_comes(all, all, i, Game.East{}), B.any_comes(all, all, i, Game.North{}), B.any_comes(all, all, i, Game.West{}), B.any_comes(all, all, i, Game.South{}), d,
    comp_any(all, i, d, any_at(all, all, i, d, j, t, h, y)))

def shut_one(m: Site, +i: Nat, f: Found(~Target, ~linked, Target{m, i}, all_of(m))) -> Yes(Nat.is_le(caps_all(shut(open_at(m, i))), 9n)):
  match m:
    case Site{+all, ds}:
      (+j, x) = f
      (+t, z) = x
      (h, y) = z
      shut_two(all, i, j, t, h, comes_i(B.link_way(all, t), i, y))

def end_go(fe: Bool, +m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +cr: Nat, +gr: Grown(True{}, m, n, rs, cr), +cl: Nat, +gl: Grown(False{}, m, n, ls, cl), +ap: Yes(B.apart(all_of(m))), +s1: {B.size(B.block_of(p)) == 1n : Nat}, +sd: Yes(Bool.not(seed(m, n, i, p))), +ek: {kd(m, i, p) == End{} : Role}, +e: {fed(m, i) == fe : Bool}) -> Yes(Nat.is_le(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 9n)):
  match fe:
    case False{}:
      take_ok(m, n, rs, ls, i, p, a, cr, gr, cl, gl, ap, s1, sd, (%Equal.sym(Bool, fed(m, i), False{}, e) : Yes(Bool.not(_))
        {==}), O.or_r(Bool.not(pos(rk(ls, i))), deaf(kd(m, i, p)), (%Equal.sym(Role, kd(m, i, p), End{}, ek) : Yes(deaf(_))
        {==})))
    case True{}:
      drop_e(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 0n, caps_all(shut(open_at(m, i))), 9n, (%A.mul_one(caps_all(shut(open_at(m, i)))) : Yes(Nat.is_le(Nat.add(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 0n), _))
        %s1 : Yes(Nat.is_le(Nat.add(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 0n), Nat.mul(caps_all(shut(open_at(m, i))), _)))
        end_hung(m, n, rs, ls, i, p, a, ek, ap, (%Equal.sym(Nat, B.size(B.block_of(p)), 1n, s1) : Yes(Nat.is_le(_, 2n))
          {==}))), shut_one(m, i, some_e(~Target, ~linked, Target{m, i}, all_of(m), all_of(m), 0n, {==}, e)))

def end_ok(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +cr: Nat, +gr: Grown(True{}, m, n, rs, cr), +cl: Nat, +gl: Grown(False{}, m, n, ls, cl), +ap: Yes(B.apart(all_of(m))), +s1: {B.size(B.block_of(p)) == 1n : Nat}, +sd: Yes(Bool.not(seed(m, n, i, p))), +ek: {kd(m, i, p) == End{} : Role}) -> Yes(Nat.is_le(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 9n)):
  end_go(fed(m, i), m, n, rs, ls, i, p, a, cr, gr, cl, gl, ap, s1, sd, ek, {==})

def wide_ok(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +ap: Yes(B.apart(all_of(m))), +s2: {B.size(B.block_of(p)) == 2n : Nat}) -> Yes(Nat.is_le(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 36n)):
  drop_e(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 0n, 32n, 36n, (%s2 : Yes(Nat.is_le(Nat.add(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 0n), Nat.mul(16n, _)))
    wide_hung(m, n, rs, ls, i, p, a, ap, (%Equal.sym(Nat, B.size(B.block_of(p)), 2n, s2) : Yes(Nat.is_le(_, 2n))
      {==}))), {==})

# ---- Nothing hangs on a smelter, a node or a driver ----

def zero_most(kq: Role, a: Bool, b: Bool, na: Yes(is_oven(kq)) -> Yes(a) -> Empty, nb: Yes(heavy(kq)) -> Yes(b) -> Empty) -> {weight(kq, a, b) == 0n : Nat}:
  match kq a b:
    case Belt{} a b:
      {==}
    case Beam{} a b:
      {==}
    case End{} a b:
      {==}
    case Load{} a b:
      {==}
    case Haul{} a b:
      {==}
    case Drop{} a b:
      {==}
    case Sink{} a b:
      {==}
    case Dead{} a b:
      {==}
    case Oven{} a True{}:
      Empty.absurd({weight(Oven{}, a, True{}) == 0n : Nat}, nb({==}, {==}))
    case Oven{} True{} False{}:
      Empty.absurd({3n == 0n : Nat}, na({==}, {==}))
    case Oven{} False{} False{}:
      {==}
    case Open{} a True{}:
      Empty.absurd({weight(Open{}, a, True{}) == 0n : Nat}, nb({==}, {==}))
    case Open{} True{} False{}:
      {==}
    case Open{} False{} False{}:
      {==}

def oven_heavy(k: Role, y: Yes(is_oven(k))) -> Yes(heavy(k)):
  match k:
    case Oven{}:
      {==}
    case Belt{}:
      y
    case Open{}:
      {==}
    case Beam{}:
      y
    case End{}:
      y
    case Load{}:
      y
    case Haul{}:
      y
    case Drop{}:
      y
    case Sink{}:
      y
    case Dead{}:
      y

def two_no(+a: Bool, +b: Bool, n: Yes(Bool.not(a && b)), x: Yes(a), y: Yes(b)) -> Empty:
  yes_no(a && b, Pl.and_i(a, b, x, y), n)

# Nothing: the block is a smelter, or it neither gives nor takes.
def idle(k: Role) -> Bool:
  match k:
    case Oven{}:
      True{}
    case Dead{}:
      True{}
    case o:
      False{}

def idle_out(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +j: Nat, +q: B.Tile, +b: Here(all_of(m), j, q), +k: Role, +ek: {kd(m, i, p) == k : Role}, +h: Yes(is_oven(kd(m, j, q))), +y: Yes(is_it(source(World{m, n, rs, ls}, j, q), i)), l: Yes(is_oven(k)) | Yes(mute(k))) -> Empty:
  match l:
    case Inl{o}:
      two_no(is_oven(kd(m, i, p)), is_oven(kd(m, j, q)), Pl.and_r(hands(m, i, p, j, q), Bool.not(is_oven(kd(m, i, p)) && is_oven(kd(m, j, q))),
        leads_edge(True{}, m, rs, rk(rs, j), j, q, i, p, source_e(m, n, rs, ls, i, p, j, q, a, y))), (%Equal.sym(Role, kd(m, i, p), k, ek) : Yes(is_oven(_))
        o), h)
    case Inr{o}:
      no_out(m, n, rs, ls, i, p, a, j, q, b, oven_heavy(kd(m, j, q), h), y, Inr{(%Equal.sym(Role, kd(m, i, p), k, ek) : Yes(mute(_))
        o)})

def idle_in(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +j: Nat, +q: B.Tile, +k: Role, +ek: {kd(m, i, p) == k : Role}, +h: Yes(heavy(kd(m, j, q))), +y: Yes(is_it(way_out(World{m, n, rs, ls}, j, q), i)), l: Yes(is_oven(k)) | Yes(deaf(k))) -> Empty:
  match l:
    case Inl{o}:
      yes_no(is_oven(kd(m, i, p)), (%Equal.sym(Role, kd(m, i, p), k, ek) : Yes(is_oven(_))
        o), or_left(Bool.not(is_oven(kd(m, i, p))), is_tray(kd(m, j, q)), Pl.and_r(hands(m, j, q, i, p), Bool.not(is_oven(kd(m, i, p))) || is_tray(kd(m, j, q)),
        leads_edge(False{}, m, ls, rk(ls, j), j, q, i, p, way_out_e(m, n, rs, ls, i, p, j, q, a, y))), heavy_tray(kd(m, j, q), h)))
    case Inr{o}:
      no_in(m, n, rs, ls, i, p, a, j, q, h, y, Inr{(%Equal.sym(Role, kd(m, i, p), k, ek) : Yes(deaf(_))
        o)})

def idle_sum(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +k0: Role, +ek: {kd(m, i, p) == k0 : Role}, +o1: Yes(is_oven(k0) || mute(k0)), +o2: Yes(is_oven(k0) || deaf(k0)), ts: +List<B.Tile>, +k: Nat, +s: {O.from(all_of(m), k) == ts : +List<B.Tile>}) ->
    {hung(World{m, n, rs, ls}, i, ts, k) == 0n : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      +b = {O.here(all_of(m), k, q, r, s) : Here(all_of(m), k, q)}
      %Equal.sym(Nat, wt(World{m, n, rs, ls}, i, k, q), 0n, zero_most(kd(m, k, q), is_it(source(World{m, n, rs, ls}, k, q), i), is_it(way_out(World{m, n, rs, ls}, k, q), i),
        h => y => idle_out(m, n, rs, ls, i, p, a, k, q, b, k0, ek, h, y, O.or_e(is_oven(k0), mute(k0), o1)), h => y => idle_in(m, n, rs, ls, i, p, a, k, q, k0, ek, h, y, O.or_e(is_oven(k0), deaf(k0), o2)))) :
        {Nat.add(_, hung(World{m, n, rs, ls}, i, r, 1n+k)) == 0n : Nat}
      idle_sum(m, n, rs, ls, i, p, a, k0, ek, o1, o2, r, 1n+k, O.next(all_of(m), k, q, r, s))

# ---- Block by block ----

def not_or(a: Bool, b: Bool, x: Yes(Bool.not(a)), y: Yes(Bool.not(b))) -> Yes(Bool.not(a || b)):
  match a b:
    case True{} b:
      x
    case False{} True{}:
      y
    case False{} False{}:
      {==}

def not_seed(+n: Nat, +i: Nat, k: Role, l: Yes(Nat.is_lt(i, n)), b: Yes(Bool.not(is_belt(k)))) -> Yes(Bool.not(Nat.is_le(n, i) || is_belt(k))):
  not_or(Nat.is_le(n, i), is_belt(k), not_i(Nat.is_le(n, i), y => A.false_true(Equal.trans(Bool, False{}, Nat.is_lt(i, i), True{}, Equal.sym(Bool, Nat.is_lt(i, i), False{}, A.lt_irrefl(i)),
    A.lt_le_trans(i, n, i, l, y)))), b)

def mover(t: B.Tile) -> Bool:
  +u = t
  Bool.not(O.sm(u) || (O.nd(u) || is_driver(B.block_of(u))))

def quota(+w: World, +i: Nat, +t: B.Tile) -> Nat:
  Nat.mul(9n, F.gate(mover(t), O.tiles4(t)))

# A block that hangs on one block with its raw items and its silicon.
def leaf(+w: World, +i: Nat, +t: B.Tile) -> Nat:
  Nat.mul(3n, O.bit(is_open(kd(site_in(w), i, t)) && meet(way_out(w, i, t), source(w, i, t))))

def none_all(+h: Nat, +c: Nat, e: {h == 0n : Nat}) -> Yes(Nat.is_le(h, c)):
  %Equal.sym(Nat, h, 0n, e) : Yes(Nat.is_le(_, c))
  A.zero_le(c)

def dock_ok(w: B.Dock, +all: +List<B.Tile>, +ds: +List<B.Dock>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +lk: +List<Game.Link>, +a: Here(all, i, B.Tile{B.Plastanium{}, x, y, r, it, to, lk}), +cr: Nat, +gr: Grown(True{}, Site{all, ds}, n, rs, cr), +cl: Nat, +gl: Grown(False{}, Site{all, ds}, n, ls, cl), +ap: Yes(B.apart(all)), +sd: Yes(Nat.is_lt(i, n)), +e: {B.dock_at(ds, Some{i}) == w : B.Dock}) -> Yes(Nat.is_le(hung(World{Site{all, ds}, n, rs, ls}, i, all, 0n), 9n)):
  match w:
    case B.Loads{}:
      on_load_ok(Site{all, ds}, n, rs, ls, i, B.Tile{B.Plastanium{}, x, y, r, it, to, lk}, a, ap, {==}, Equal.cong(B.Dock, Role, d => kind_dock(d), B.dock_at(ds, Some{i}), B.Loads{}, e))
    case B.Hauls{}:
      on_haul_ok(Site{all, ds}, n, rs, ls, i, B.Tile{B.Plastanium{}, x, y, r, it, to, lk}, a, ap, {==}, Equal.cong(B.Dock, Role, d => kind_dock(d), B.dock_at(ds, Some{i}), B.Hauls{}, e))
    case B.Unloads{}:
      +ek = {Equal.cong(B.Dock, Role, d => kind_dock(d), B.dock_at(ds, Some{i}), B.Unloads{}, e) : {kd(Site{all, ds}, i, B.Tile{B.Plastanium{}, x, y, r, it, to, lk}) == Drop{} : Role}}
      take_ok(Site{all, ds}, n, rs, ls, i, B.Tile{B.Plastanium{}, x, y, r, it, to, lk}, a, cr, gr, cl, gl, ap, {==}, not_seed(n, i, kd(Site{all, ds}, i, B.Tile{B.Plastanium{}, x, y, r, it, to, lk}), sd, (%Equal.sym(Role, kd(Site{all, ds}, i, B.Tile{B.Plastanium{}, x, y, r, it, to, lk}), Drop{}, ek) : Yes(Bool.not(is_belt(_)))
        {==})), unfed(Site{all, ds}, i, B.Tile{B.Plastanium{}, x, y, r, it, to, lk}, a, {==}), O.or_r(Bool.not(pos(rk(ls, i))), deaf(kd(Site{all, ds}, i, B.Tile{B.Plastanium{}, x, y, r, it, to, lk})), (%Equal.sym(Role, kd(Site{all, ds}, i, B.Tile{B.Plastanium{}, x, y, r, it, to, lk}), Drop{}, ek) : Yes(deaf(_))
        {==})))

def bridge_ok(w: Maybe<&2, B.Way>, +all: +List<B.Tile>, +ds: +List<B.Dock>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +lk: +List<Game.Link>, +a: Here(all, i, B.Tile{B.Bridge{}, x, y, r, it, to, lk}), +cr: Nat, +gr: Grown(True{}, Site{all, ds}, n, rs, cr), +cl: Nat, +gl: Grown(False{}, Site{all, ds}, n, ls, cl), +ap: Yes(B.apart(all)), +sd: Yes(Nat.is_lt(i, n)), +e: {B.link_way(all, B.Tile{B.Bridge{}, x, y, r, it, to, lk}) == w : Maybe<&2, B.Way>}) -> Yes(Nat.is_le(hung(World{Site{all, ds}, n, rs, ls}, i, all, 0n), 9n)):
  match w:
    case Some{+v}:
      +ek = {Equal.cong(Maybe<&2, B.Way>, Role, d => kind_link(d), B.link_way(all, B.Tile{B.Bridge{}, x, y, r, it, to, lk}), Some{v}, e) : {kd(Site{all, ds}, i, B.Tile{B.Bridge{}, x, y, r, it, to, lk}) == Beam{} : Role}}
      out_ok(Site{all, ds}, n, rs, ls, i, B.Tile{B.Bridge{}, x, y, r, it, to, lk}, a, ap, {==}, O.or_r(Bool.not(pos(rk(rs, i))), mute(kd(Site{all, ds}, i, B.Tile{B.Bridge{}, x, y, r, it, to, lk})), (%Equal.sym(Role, kd(Site{all, ds}, i, B.Tile{B.Bridge{}, x, y, r, it, to, lk}), Beam{}, ek) : Yes(mute(_))
        {==})))
    case None{}:
      +ek = {Equal.cong(Maybe<&2, B.Way>, Role, d => kind_link(d), B.link_way(all, B.Tile{B.Bridge{}, x, y, r, it, to, lk}), None{}, e) : {kd(Site{all, ds}, i, B.Tile{B.Bridge{}, x, y, r, it, to, lk}) == End{} : Role}}
      end_ok(Site{all, ds}, n, rs, ls, i, B.Tile{B.Bridge{}, x, y, r, it, to, lk}, a, cr, gr, cl, gl, ap, {==}, not_seed(n, i, kd(Site{all, ds}, i, B.Tile{B.Bridge{}, x, y, r, it, to, lk}), sd, (%Equal.sym(Role, kd(Site{all, ds}, i, B.Tile{B.Bridge{}, x, y, r, it, to, lk}), End{}, ek) : Yes(Bool.not(is_belt(_)))
        {==})), ek)

def phase_ok(w: Maybe<&2, B.Way>, +all: +List<B.Tile>, +ds: +List<B.Dock>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +lk: +List<Game.Link>, +a: Here(all, i, B.Tile{B.Phase{}, x, y, r, it, to, lk}), +cr: Nat, +gr: Grown(True{}, Site{all, ds}, n, rs, cr), +cl: Nat, +gl: Grown(False{}, Site{all, ds}, n, ls, cl), +ap: Yes(B.apart(all)), +sd: Yes(Nat.is_lt(i, n)), +e: {B.link_way(all, B.Tile{B.Phase{}, x, y, r, it, to, lk}) == w : Maybe<&2, B.Way>}) -> Yes(Nat.is_le(hung(World{Site{all, ds}, n, rs, ls}, i, all, 0n), 9n)):
  match w:
    case Some{+v}:
      +ek = {Equal.cong(Maybe<&2, B.Way>, Role, d => kind_link(d), B.link_way(all, B.Tile{B.Phase{}, x, y, r, it, to, lk}), Some{v}, e) : {kd(Site{all, ds}, i, B.Tile{B.Phase{}, x, y, r, it, to, lk}) == Beam{} : Role}}
      out_ok(Site{all, ds}, n, rs, ls, i, B.Tile{B.Phase{}, x, y, r, it, to, lk}, a, ap, {==}, O.or_r(Bool.not(pos(rk(rs, i))), mute(kd(Site{all, ds}, i, B.Tile{B.Phase{}, x, y, r, it, to, lk})), (%Equal.sym(Role, kd(Site{all, ds}, i, B.Tile{B.Phase{}, x, y, r, it, to, lk}), Beam{}, ek) : Yes(mute(_))
        {==})))
    case None{}:
      +ek = {Equal.cong(Maybe<&2, B.Way>, Role, d => kind_link(d), B.link_way(all, B.Tile{B.Phase{}, x, y, r, it, to, lk}), None{}, e) : {kd(Site{all, ds}, i, B.Tile{B.Phase{}, x, y, r, it, to, lk}) == End{} : Role}}
      end_ok(Site{all, ds}, n, rs, ls, i, B.Tile{B.Phase{}, x, y, r, it, to, lk}, a, cr, gr, cl, gl, ap, {==}, not_seed(n, i, kd(Site{all, ds}, i, B.Tile{B.Phase{}, x, y, r, it, to, lk}), sd, (%Equal.sym(Role, kd(Site{all, ds}, i, B.Tile{B.Phase{}, x, y, r, it, to, lk}), End{}, ek) : Yes(Bool.not(is_belt(_)))
        {==})), ek)

def block_ok(m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, p: B.Tile, +a: Here(all_of(m), i, p), +cr: Nat, +gr: Grown(True{}, m, n, rs, cr), +cl: Nat, +gl: Grown(False{}, m, n, ls, cl),
    +ap: Yes(B.apart(all_of(m))), +sd: Yes(Nat.is_lt(i, n))) -> Yes(Nat.is_le(hung(World{m, n, rs, ls}, i, all_of(m), 0n), Nat.add(quota(World{m, n, rs, ls}, i, p), leaf(World{m, n, rs, ls}, i, p)))):
  match m:
    case Site{+all, +ds}:
      match p:
        case B.Tile{b, +x, +y, +r, +it, +to, +lk}:
          match b:
            case B.Smelter{}:
              none_all(hung(World{Site{all, ds}, n, rs, ls}, i, all, 0n), Nat.add(quota(World{Site{all, ds}, n, rs, ls}, i, B.Tile{B.Smelter{}, x, y, r, it, to, lk}), leaf(World{Site{all, ds}, n, rs, ls}, i, B.Tile{B.Smelter{}, x, y, r, it, to, lk})), idle_sum(Site{all, ds}, n, rs, ls, i, B.Tile{B.Smelter{}, x, y, r, it, to, lk}, a, Oven{}, {==}, {==}, {==}, all, 0n, {==}))
            case B.Node{}:
              none_all(hung(World{Site{all, ds}, n, rs, ls}, i, all, 0n), Nat.add(quota(World{Site{all, ds}, n, rs, ls}, i, B.Tile{B.Node{}, x, y, r, it, to, lk}), leaf(World{Site{all, ds}, n, rs, ls}, i, B.Tile{B.Node{}, x, y, r, it, to, lk})), idle_sum(Site{all, ds}, n, rs, ls, i, B.Tile{B.Node{}, x, y, r, it, to, lk}, a, Dead{}, {==}, {==}, {==}, all, 0n, {==}))
            case B.Driver{}:
              none_all(hung(World{Site{all, ds}, n, rs, ls}, i, all, 0n), Nat.add(quota(World{Site{all, ds}, n, rs, ls}, i, B.Tile{B.Driver{}, x, y, r, it, to, lk}), leaf(World{Site{all, ds}, n, rs, ls}, i, B.Tile{B.Driver{}, x, y, r, it, to, lk})), idle_sum(Site{all, ds}, n, rs, ls, i, B.Tile{B.Driver{}, x, y, r, it, to, lk}, a, Dead{}, {==}, {==}, {==}, all, 0n, {==}))
            case B.Conveyor{}:
              nine_more(hung(World{Site{all, ds}, n, rs, ls}, i, all, 0n), leaf(World{Site{all, ds}, n, rs, ls}, i, B.Tile{B.Conveyor{}, x, y, r, it, to, lk}), on_belt_ok(Site{all, ds}, n, rs, ls, i, B.Tile{B.Conveyor{}, x, y, r, it, to, lk}, a, ap, {==}, {==}))
            case B.Titanium{}:
              nine_more(hung(World{Site{all, ds}, n, rs, ls}, i, all, 0n), leaf(World{Site{all, ds}, n, rs, ls}, i, B.Tile{B.Titanium{}, x, y, r, it, to, lk}), on_belt_ok(Site{all, ds}, n, rs, ls, i, B.Tile{B.Titanium{}, x, y, r, it, to, lk}, a, ap, {==}, {==}))
            case B.Armored{}:
              nine_more(hung(World{Site{all, ds}, n, rs, ls}, i, all, 0n), leaf(World{Site{all, ds}, n, rs, ls}, i, B.Tile{B.Armored{}, x, y, r, it, to, lk}), on_belt_ok(Site{all, ds}, n, rs, ls, i, B.Tile{B.Armored{}, x, y, r, it, to, lk}, a, ap, {==}, {==}))
            case B.Junction{}:
              open_ok(Site{all, ds}, n, rs, ls, i, B.Tile{B.Junction{}, x, y, r, it, to, lk}, a, cr, gr, cl, gl, ap, {==}, not_seed(n, i, kd(Site{all, ds}, i, B.Tile{B.Junction{}, x, y, r, it, to, lk}), sd, {==}), {==}, {==})
            case B.Sorter{}:
              open_ok(Site{all, ds}, n, rs, ls, i, B.Tile{B.Sorter{}, x, y, r, it, to, lk}, a, cr, gr, cl, gl, ap, {==}, not_seed(n, i, kd(Site{all, ds}, i, B.Tile{B.Sorter{}, x, y, r, it, to, lk}), sd, {==}), {==}, {==})
            case B.Inverted{}:
              open_ok(Site{all, ds}, n, rs, ls, i, B.Tile{B.Inverted{}, x, y, r, it, to, lk}, a, cr, gr, cl, gl, ap, {==}, not_seed(n, i, kd(Site{all, ds}, i, B.Tile{B.Inverted{}, x, y, r, it, to, lk}), sd, {==}), {==}, {==})
            case B.Router{}:
              open_ok(Site{all, ds}, n, rs, ls, i, B.Tile{B.Router{}, x, y, r, it, to, lk}, a, cr, gr, cl, gl, ap, {==}, not_seed(n, i, kd(Site{all, ds}, i, B.Tile{B.Router{}, x, y, r, it, to, lk}), sd, {==}), {==}, {==})
            case B.Overflow{}:
              open_ok(Site{all, ds}, n, rs, ls, i, B.Tile{B.Overflow{}, x, y, r, it, to, lk}, a, cr, gr, cl, gl, ap, {==}, not_seed(n, i, kd(Site{all, ds}, i, B.Tile{B.Overflow{}, x, y, r, it, to, lk}), sd, {==}), {==}, {==})
            case B.Underflow{}:
              open_ok(Site{all, ds}, n, rs, ls, i, B.Tile{B.Underflow{}, x, y, r, it, to, lk}, a, cr, gr, cl, gl, ap, {==}, not_seed(n, i, kd(Site{all, ds}, i, B.Tile{B.Underflow{}, x, y, r, it, to, lk}), sd, {==}), {==}, {==})
            case B.Unloader{}:
              open_ok(Site{all, ds}, n, rs, ls, i, B.Tile{B.Unloader{}, x, y, r, it, to, lk}, a, cr, gr, cl, gl, ap, {==}, not_seed(n, i, kd(Site{all, ds}, i, B.Tile{B.Unloader{}, x, y, r, it, to, lk}), sd, {==}), {==}, {==})
            case B.Distributor{}:
              A.le_trans(hung(World{Site{all, ds}, n, rs, ls}, i, all, 0n), 36n, Nat.add(36n, leaf(World{Site{all, ds}, n, rs, ls}, i, B.Tile{B.Distributor{}, x, y, r, it, to, lk})), wide_ok(Site{all, ds}, n, rs, ls, i, B.Tile{B.Distributor{}, x, y, r, it, to, lk}, a, ap, {==}), A.le_add_r(36n, leaf(World{Site{all, ds}, n, rs, ls}, i, B.Tile{B.Distributor{}, x, y, r, it, to, lk})))
            case B.Void{}:
              nine_more(hung(World{Site{all, ds}, n, rs, ls}, i, all, 0n), leaf(World{Site{all, ds}, n, rs, ls}, i, B.Tile{B.Void{}, x, y, r, it, to, lk}), out_ok(Site{all, ds}, n, rs, ls, i, B.Tile{B.Void{}, x, y, r, it, to, lk}, a, ap, {==}, O.or_r(Bool.not(pos(rk(rs, i))), True{}, {==})))
            case B.Plastanium{}:
              nine_more(hung(World{Site{all, ds}, n, rs, ls}, i, all, 0n), leaf(World{Site{all, ds}, n, rs, ls}, i, B.Tile{B.Plastanium{}, x, y, r, it, to, lk}), dock_ok(B.dock_at(ds, Some{i}), all, ds, n, rs, ls, i, x, y, r, it, to, lk, a, cr, gr, cl, gl, ap, sd, {==}))
            case B.Bridge{}:
              nine_more(hung(World{Site{all, ds}, n, rs, ls}, i, all, 0n), leaf(World{Site{all, ds}, n, rs, ls}, i, B.Tile{B.Bridge{}, x, y, r, it, to, lk}), bridge_ok(B.link_way(all, B.Tile{B.Bridge{}, x, y, r, it, to, lk}), all, ds, n, rs, ls, i, x, y, r, it, to, lk, a, cr, gr, cl, gl, ap, sd, {==}))
            case B.Phase{}:
              nine_more(hung(World{Site{all, ds}, n, rs, ls}, i, all, 0n), leaf(World{Site{all, ds}, n, rs, ls}, i, B.Tile{B.Phase{}, x, y, r, it, to, lk}), phase_ok(B.link_way(all, B.Tile{B.Phase{}, x, y, r, it, to, lk}), all, ds, n, rs, ls, i, x, y, r, it, to, lk, a, cr, gr, cl, gl, ap, sd, {==}))

# ---- Counting twice ----

# All that block j hangs on the blocks of a list.
def rise(+w: World, +j: Nat, +q: B.Tile, ts: +List<B.Tile>, +k: Nat) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(wt(w, k, j, q), rise(w, j, q, r, 1n+k))

def by_top(+w: World, +js: +List<B.Tile>, ts: +List<B.Tile>, +k: Nat) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(hung(w, k, js, 0n), by_top(w, js, r, 1n+k))

def by_foot(+w: World, js: +List<B.Tile>, +kj: Nat, +ts: +List<B.Tile>, +k: Nat) -> Nat:
  match js:
    case Nil{}:
      0n
    case Con{+q, r}:
      Nat.add(rise(w, kj, q, ts, k), by_foot(w, r, 1n+kj, ts, k))

def foot_nil(+w: World, js: +List<B.Tile>, +kj: Nat, +k: Nat) -> {by_foot(w, js, kj, Nil{}, k) == 0n : Nat}:
  match js:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      foot_nil(w, r, 1n+kj, k)

def foot_con(+w: World, js: +List<B.Tile>, +kj: Nat, +t: B.Tile, +r: +List<B.Tile>, +k: Nat) ->
    {by_foot(w, js, kj, t <> r, k) == Nat.add(hung(w, k, js, kj), by_foot(w, js, kj, r, 1n+k)) : Nat}:
  match js:
    case Nil{}:
      {==}
    case Con{+q, +l}:
      %Pl.swap4(wt(w, k, kj, q), rise(w, kj, q, r, 1n+k), hung(w, k, l, 1n+kj), by_foot(w, l, 1n+kj, r, 1n+k)) :
        {Nat.add(Nat.add(wt(w, k, kj, q), rise(w, kj, q, r, 1n+k)), by_foot(w, l, 1n+kj, t <> r, k)) == _ : Nat}
      Equal.cong(Nat, Nat, x => Nat.add(Nat.add(wt(w, k, kj, q), rise(w, kj, q, r, 1n+k)), x), by_foot(w, l, 1n+kj, t <> r, k),
        Nat.add(hung(w, k, l, 1n+kj), by_foot(w, l, 1n+kj, r, 1n+k)), foot_con(w, l, 1n+kj, t, r, k))

def twice(+w: World, +js: +List<B.Tile>, ts: +List<B.Tile>, +k: Nat) -> {by_foot(w, js, 0n, ts, k) == by_top(w, js, ts, k) : Nat}:
  match ts:
    case Nil{}:
      foot_nil(w, js, 0n, k)
    case Con{+t, +r}:
      Equal.trans(Nat, by_foot(w, js, 0n, t <> r, k), Nat.add(hung(w, k, js, 0n), by_foot(w, js, 0n, r, 1n+k)), Nat.add(hung(w, k, js, 0n), by_top(w, js, r, 1n+k)),
        foot_con(w, js, 0n, t, r, k), Equal.cong(Nat, Nat, x => Nat.add(hung(w, k, js, 0n), x), by_foot(w, js, 0n, r, 1n+k), by_top(w, js, r, 1n+k), twice(w, js, r, 1n+k)))

# What a block needs from the ones it hangs on.
def fine(+w: World, +j: Nat, +q: B.Tile) -> Bool:
  is_oven(kd(site_in(w), j, q)) && (got(source(w, j, q)) && got(way_out(w, j, q)))

def need(+w: World, +j: Nat, +q: B.Tile) -> Nat:
  Nat.add(Nat.mul(4n, O.bit(fine(w, j, q))), leaf(w, j, q))

def oven_split(a: Bool, b: Bool) -> {weight(Oven{}, a, b) == Nat.add(F.gate(a, 3n), F.gate(b, 1n)) : Nat}:
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def open_split(a: Bool) -> {weight(Open{}, a, a) == F.gate(a, 3n) : Nat}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def rise_oven(+w: World, +j: Nat, +q: B.Tile, +e: {kd(site_in(w), j, q) == Oven{} : Role}, ts: +List<B.Tile>, +k: Nat) ->
    {rise(w, j, q, ts, k) == Nat.add(named(ts, k, source(w, j, q), 3n), named(ts, k, way_out(w, j, q), 1n)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +a = {is_it(source(w, j, q), k) : Bool}
      +b = {is_it(way_out(w, j, q), k) : Bool}
      %Pl.swap4(F.gate(a, 3n), F.gate(b, 1n), named(r, 1n+k, source(w, j, q), 3n), named(r, 1n+k, way_out(w, j, q), 1n)) :
        {Nat.add(wt(w, k, j, q), rise(w, j, q, r, 1n+k)) == _ : Nat}
      %rise_oven(w, j, q, e, r, 1n+k) : {Nat.add(wt(w, k, j, q), rise(w, j, q, r, 1n+k)) == Nat.add(Nat.add(F.gate(a, 3n), F.gate(b, 1n)), _) : Nat}
      %oven_split(a, b) : {Nat.add(wt(w, k, j, q), rise(w, j, q, r, 1n+k)) == Nat.add(_, rise(w, j, q, r, 1n+k)) : Nat}
      Equal.cong(Role, Nat, x => Nat.add(weight(x, a, b), rise(w, j, q, r, 1n+k)), kd(site_in(w), j, q), Oven{}, e)

def rise_open(+w: World, +j: Nat, +q: B.Tile, +e: {kd(site_in(w), j, q) == Open{} : Role}, +s: {way_out(w, j, q) == source(w, j, q) : Maybe<&2, Nat>}, ts: +List<B.Tile>, +k: Nat) ->
    {rise(w, j, q, ts, k) == named(ts, k, source(w, j, q), 3n) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +a = {is_it(source(w, j, q), k) : Bool}
      %rise_open(w, j, q, e, s, r, 1n+k) : {Nat.add(wt(w, k, j, q), rise(w, j, q, r, 1n+k)) == Nat.add(F.gate(a, 3n), _) : Nat}
      %open_split(a) : {Nat.add(wt(w, k, j, q), rise(w, j, q, r, 1n+k)) == Nat.add(_, rise(w, j, q, r, 1n+k)) : Nat}
      %s : {Nat.add(wt(w, k, j, q), rise(w, j, q, r, 1n+k)) == Nat.add(weight(Open{}, a, is_it(_, k)), rise(w, j, q, r, 1n+k)) : Nat}
      Equal.cong(Role, Nat, x => Nat.add(weight(x, a, is_it(way_out(w, j, q), k)), rise(w, j, q, r, 1n+k)), kd(site_in(w), j, q), Open{}, e)

def meet_same(x: Maybe<&2, Nat>, z: Maybe<&2, Nat>, y: Yes(meet(x, z))) -> {x == z : Maybe<&2, Nat>}:
  match x z:
    case None{} z:
      Empty.absurd({None{} == z : Maybe<&2, Nat>}, A.false_true(y))
    case Some{u} None{}:
      Empty.absurd({Some{u} == None{} : Maybe<&2, Nat>}, A.false_true(y))
    case Some{+u} Some{+v}:
      Equal.cong(Nat, Maybe<&2, Nat>, t => Some{t}, u, v, O.same_nat(u, v, y))

def meet_got2(x: Maybe<&2, Nat>, z: Maybe<&2, Nat>, y: Yes(meet(x, z))) -> Yes(got(z)):
  match x z:
    case None{} z:
      Empty.absurd(Yes(got(z)), A.false_true(y))
    case Some{u} None{}:
      y
    case Some{u} Some{v}:
      {==}

def source_there(w: World, +j: Nat, +q: B.Tile) -> Yes(there(places(w), source(w, j, q))):
  match w:
    case World{+m, +n, +rs, +ls}:
      there_i(~Goal, ~leads, Goal{True{}, m, rs, rk(rs, j), j, q}, all_of(m), source(World{m, n, rs, ls}, j, q), pick_ok(~Goal, ~leads, Goal{True{}, m, rs, rk(rs, j), j, q}, all_of(m), all_of(m), 0n, {==}))

def way_there(w: World, +j: Nat, +q: B.Tile) -> Yes(there(places(w), way_out(w, j, q))):
  match w:
    case World{+m, +n, +rs, +ls}:
      there_i(~Goal, ~leads, Goal{False{}, m, ls, rk(ls, j), j, q}, all_of(m), way_out(World{m, n, rs, ls}, j, q), pick_ok(~Goal, ~leads, Goal{False{}, m, ls, rk(ls, j), j, q}, all_of(m), all_of(m), 0n, {==}))

def need_oven(gs: Bool, gw: Bool) -> Yes(Nat.is_le(Nat.add(Nat.mul(4n, O.bit(gs && gw)), 0n), Nat.add(F.gate(gs, 3n), F.gate(gw, 1n)))):
  match gs gw:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def need_open(b: Bool, +w: World, +j: Nat, +q: B.Tile, +ek: {kd(site_in(w), j, q) == Open{} : Role}, +e: {meet(way_out(w, j, q), source(w, j, q)) == b : Bool}) ->
    Yes(Nat.is_le(Nat.mul(3n, O.bit(b)), rise(w, j, q, places(w), 0n))):
  match b:
    case False{}:
      A.zero_le(rise(w, j, q, places(w), 0n))
    case True{}:
      %Equal.sym(Nat, rise(w, j, q, places(w), 0n), named(places(w), 0n, source(w, j, q), 3n), rise_open(w, j, q, ek, meet_same(way_out(w, j, q), source(w, j, q), e), places(w), 0n)) : Yes(Nat.is_le(3n, _))
      (%Equal.sym(Bool, True{}, got(source(w, j, q)), Equal.sym(Bool, got(source(w, j, q)), True{}, meet_got2(way_out(w, j, q), source(w, j, q), e))) : Yes(Nat.is_le(F.gate(_, 3n), named(places(w), 0n, source(w, j, q), 3n)))
       named_all(places(w), source(w, j, q), 3n, source_there(w, j, q)))

def need_go(k: Role, +w: World, +j: Nat, +q: B.Tile, +e: {kd(site_in(w), j, q) == k : Role}) ->
    Yes(Nat.is_le(Nat.add(Nat.mul(4n, O.bit(is_oven(k) && (got(source(w, j, q)) && got(way_out(w, j, q))))), Nat.mul(3n, O.bit(is_open(k) && meet(way_out(w, j, q), source(w, j, q))))), rise(w, j, q, places(w), 0n))):
  match k:
    case Belt{}:
      A.zero_le(rise(w, j, q, places(w), 0n))
    case Beam{}:
      A.zero_le(rise(w, j, q, places(w), 0n))
    case End{}:
      A.zero_le(rise(w, j, q, places(w), 0n))
    case Load{}:
      A.zero_le(rise(w, j, q, places(w), 0n))
    case Haul{}:
      A.zero_le(rise(w, j, q, places(w), 0n))
    case Drop{}:
      A.zero_le(rise(w, j, q, places(w), 0n))
    case Sink{}:
      A.zero_le(rise(w, j, q, places(w), 0n))
    case Dead{}:
      A.zero_le(rise(w, j, q, places(w), 0n))
    case Open{}:
      need_open(meet(way_out(w, j, q), source(w, j, q)), w, j, q, e, {==})
    case Oven{}:
      %Equal.sym(Nat, rise(w, j, q, places(w), 0n), Nat.add(named(places(w), 0n, source(w, j, q), 3n), named(places(w), 0n, way_out(w, j, q), 1n)), rise_oven(w, j, q, e, places(w), 0n)) :
        Yes(Nat.is_le(Nat.add(Nat.mul(4n, O.bit(got(source(w, j, q)) && got(way_out(w, j, q)))), 0n), _))
      A.le_trans(Nat.add(Nat.mul(4n, O.bit(got(source(w, j, q)) && got(way_out(w, j, q)))), 0n), Nat.add(F.gate(got(source(w, j, q)), 3n), F.gate(got(way_out(w, j, q)), 1n)),
        Nat.add(named(places(w), 0n, source(w, j, q), 3n), named(places(w), 0n, way_out(w, j, q), 1n)), need_oven(got(source(w, j, q)), got(way_out(w, j, q))),
        A.add_le_add(F.gate(got(source(w, j, q)), 3n), named(places(w), 0n, source(w, j, q), 3n), F.gate(got(way_out(w, j, q)), 1n), named(places(w), 0n, way_out(w, j, q), 1n),
          named_all(places(w), source(w, j, q), 3n, source_there(w, j, q)), named_all(places(w), way_out(w, j, q), 1n, way_there(w, j, q))))

def need_met(+w: World, +j: Nat, +q: B.Tile) -> Yes(Nat.is_le(need(w, j, q), rise(w, j, q, places(w), 0n))):
  need_go(kd(site_in(w), j, q), w, j, q, {==})

def needs_met(+w: World, js: +List<B.Tile>, +kj: Nat) -> Yes(Nat.is_le(sum(~World, ~need, w, js, kj), by_foot(w, js, kj, places(w), 0n))):
  match js:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      A.add_le_add(need(w, kj, q), rise(w, kj, q, places(w), 0n), sum(~World, ~need, w, r, 1n+kj), by_foot(w, r, 1n+kj, places(w), 0n), need_met(w, kj, q), needs_met(w, r, 1n+kj))

# The tiles that count: only those of the print.
def size_in(w: World) -> Nat:
  match w:
    case World{m, n, rs, ls}:
      n

def boxed(+w: World, +i: Nat, +p: B.Tile) -> Nat:
  F.gate(Nat.is_lt(i, size_in(w)), quota(w, i, p))

def grant(+w: World, +i: Nat, +p: B.Tile) -> Nat:
  Nat.add(boxed(w, i, p), leaf(w, i, p))

def fines(+w: World, +i: Nat, +p: B.Tile) -> Nat:
  Nat.mul(4n, O.bit(fine(w, i, p)))

# No outside block carries anything.
def bare(+w: World, +i: Nat, +p: B.Tile) -> Bool:
  Nat.is_lt(i, size_in(w)) || Nat.is_eq(hung(w, i, places(w), 0n), 0n)

def grant_one(b: Bool, +m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(all_of(m), i, p), +cr: Nat, +gr: Grown(True{}, m, n, rs, cr), +cl: Nat, +gl: Grown(False{}, m, n, ls, cl),
    +ap: Yes(B.apart(all_of(m))), +o: Yes(b || Nat.is_eq(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 0n)), +e: {Nat.is_lt(i, n) == b : Bool}) ->
    Yes(Nat.is_le(hung(World{m, n, rs, ls}, i, all_of(m), 0n), Nat.add(F.gate(b, quota(World{m, n, rs, ls}, i, p)), leaf(World{m, n, rs, ls}, i, p)))):
  match b:
    case True{}:
      block_ok(m, n, rs, ls, i, p, a, cr, gr, cl, gl, ap, e)
    case False{}:
      none_all(hung(World{m, n, rs, ls}, i, all_of(m), 0n), leaf(World{m, n, rs, ls}, i, p), O.same_nat(hung(World{m, n, rs, ls}, i, all_of(m), 0n), 0n, o))

def grants(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, m, n, rs, cr), +cl: Nat, +gl: Grown(False{}, m, n, ls, cl),
    +ap: Yes(B.apart(all_of(m))), +o: Yes(each(~World, ~bare, World{m, n, rs, ls}, all_of(m), 0n)), ts: +List<B.Tile>, +k: Nat, +s: {O.from(all_of(m), k) == ts : +List<B.Tile>}) ->
    Yes(Nat.is_le(by_top(World{m, n, rs, ls}, all_of(m), ts, k), sum(~World, ~grant, World{m, n, rs, ls}, ts, k))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +w = {World{m, n, rs, ls} : World}
      +a = {O.here(all_of(m), k, t, r, s) : Here(all_of(m), k, t)}
      A.add_le_add(hung(w, k, all_of(m), 0n), grant(w, k, t), by_top(w, all_of(m), r, 1n+k), sum(~World, ~grant, w, r, 1n+k),
        grant_one(Nat.is_lt(k, n), m, n, rs, ls, k, t, a, cr, gr, cl, gl, ap, each_at(~World, ~bare, w, all_of(m), k, t, a, o), {==}),
        grants(m, n, rs, ls, cr, gr, cl, gl, ap, o, r, 1n+k, O.next(all_of(m), k, t, r, s)))

def cancel(+a: Nat, +b: Nat, +c: Nat, h: Yes(Nat.is_le(Nat.add(a, c), Nat.add(b, c)))) -> Yes(Nat.is_le(a, b)):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{1n}, T.V{2n}}}], [a, b, c], (h, Unit{}), {==})

def sum_need(+w: World, ts: +List<B.Tile>, +k: Nat) -> {sum(~World, ~need, w, ts, k) == Nat.add(sum(~World, ~fines, w, ts, k), sum(~World, ~leaf, w, ts, k)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %Equal.sym(Nat, sum(~World, ~need, w, r, 1n+k), Nat.add(sum(~World, ~fines, w, r, 1n+k), sum(~World, ~leaf, w, r, 1n+k)), sum_need(w, r, 1n+k)) :
        {Nat.add(need(w, k, t), _) == Nat.add(Nat.add(fines(w, k, t), sum(~World, ~fines, w, r, 1n+k)), Nat.add(leaf(w, k, t), sum(~World, ~leaf, w, r, 1n+k))) : Nat}
      Pl.swap4(fines(w, k, t), leaf(w, k, t), sum(~World, ~fines, w, r, 1n+k), sum(~World, ~leaf, w, r, 1n+k))

def sum_grant(+w: World, ts: +List<B.Tile>, +k: Nat) -> {sum(~World, ~grant, w, ts, k) == Nat.add(sum(~World, ~boxed, w, ts, k), sum(~World, ~leaf, w, ts, k)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %Equal.sym(Nat, sum(~World, ~grant, w, r, 1n+k), Nat.add(sum(~World, ~boxed, w, r, 1n+k), sum(~World, ~leaf, w, r, 1n+k)), sum_grant(w, r, 1n+k)) :
        {Nat.add(grant(w, k, t), _) == Nat.add(Nat.add(boxed(w, k, t), sum(~World, ~boxed, w, r, 1n+k)), Nat.add(leaf(w, k, t), sum(~World, ~leaf, w, r, 1n+k))) : Nat}
      Pl.swap4(boxed(w, k, t), leaf(w, k, t), sum(~World, ~boxed, w, r, 1n+k), sum(~World, ~leaf, w, r, 1n+k))

# Four for each smelter that has both, nine for each tile of a mover.
def four_nine(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, m, n, rs, cr), +cl: Nat, +gl: Grown(False{}, m, n, ls, cl),
    +ap: Yes(B.apart(all_of(m))), +o: Yes(each(~World, ~bare, World{m, n, rs, ls}, all_of(m), 0n))) ->
    Yes(Nat.is_le(sum(~World, ~fines, World{m, n, rs, ls}, all_of(m), 0n), sum(~World, ~boxed, World{m, n, rs, ls}, all_of(m), 0n))):
  +w = {World{m, n, rs, ls} : World}
  +all = {all_of(m) : +List<B.Tile>}
  cancel(sum(~World, ~fines, w, all, 0n), sum(~World, ~boxed, w, all, 0n), sum(~World, ~leaf, w, all, 0n),
    (%sum_need(w, all, 0n) : Yes(Nat.is_le(_, Nat.add(sum(~World, ~boxed, w, all, 0n), sum(~World, ~leaf, w, all, 0n))))
     %sum_grant(w, all, 0n) : Yes(Nat.is_le(sum(~World, ~need, w, all, 0n), _))
     A.le_trans(sum(~World, ~need, w, all, 0n), by_foot(w, all, 0n, all, 0n), sum(~World, ~grant, w, all, 0n), needs_met(w, all, 0n),
       (%Equal.sym(Nat, by_foot(w, all, 0n, all, 0n), by_top(w, all, all, 0n), twice(w, all, all, 0n)) : Yes(Nat.is_le(_, sum(~World, ~grant, w, all, 0n)))
        grants(m, n, rs, ls, cr, gr, cl, gl, ap, o, all, 0n, {==})))))

# ---- The blocks outside the print ----

# No smelter of the list covers the cell.
def free(ts: +List<B.Tile>, +x: Nat, +y: Nat) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{+t, r}:
      Bool.not(O.sm(t) && B.covers(t, x, y)) && free(r, x, y)

def free_step(+t: B.Tile, +r: +List<B.Tile>, +x: Nat, +y: Nat, c: Bool, +h: {B.covers(t, x, y) == c : Bool}, +e: {Nat.add(O.bit(c), O.cover(r, x, y)) == 0n : Nat},
    more: {O.cover(r, x, y) == 0n : Nat} -> Yes(free(r, x, y))) -> Yes(Bool.not(O.sm(t) && B.covers(t, x, y)) && free(r, x, y)):
  match c:
    case True{}:
      Empty.absurd(Yes(Bool.not(O.sm(t) && B.covers(t, x, y)) && free(r, x, y)), A.succ_zero(O.cover(r, x, y), e))
    case False{}:
      Pl.and_i(Bool.not(O.sm(t) && B.covers(t, x, y)), free(r, x, y), not_i(O.sm(t) && B.covers(t, x, y), z => A.false_true(Equal.trans(Bool, False{}, B.covers(t, x, y), True{},
        Equal.sym(Bool, B.covers(t, x, y), False{}, h), Pl.and_r(O.sm(t), B.covers(t, x, y), z)))), more(e))

def free_none(ts: +List<B.Tile>, +x: Nat, +y: Nat, +e: {O.cover(ts, x, y) == 0n : Nat}) -> Yes(free(ts, x, y)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      free_step(t, r, x, y, B.covers(t, x, y), {==}, e, z => free_none(r, x, y, z))

# The tiles by one test each, on a cell.
def smelter_size(b: B.Block, y: Yes(O.smelts(b))) -> {B.size(b) == Game.size(O.wide(b)) : Nat}:
  match b:
    case B.Node{}:
      Empty.absurd({B.size(B.Node{}) == Game.size(O.wide(B.Node{})) : Nat}, A.false_true(y))
    case B.Conveyor{}:
      Empty.absurd({B.size(B.Conveyor{}) == Game.size(O.wide(B.Conveyor{})) : Nat}, A.false_true(y))
    case B.Titanium{}:
      Empty.absurd({B.size(B.Titanium{}) == Game.size(O.wide(B.Titanium{})) : Nat}, A.false_true(y))
    case B.Armored{}:
      Empty.absurd({B.size(B.Armored{}) == Game.size(O.wide(B.Armored{})) : Nat}, A.false_true(y))
    case B.Plastanium{}:
      Empty.absurd({B.size(B.Plastanium{}) == Game.size(O.wide(B.Plastanium{})) : Nat}, A.false_true(y))
    case B.Junction{}:
      Empty.absurd({B.size(B.Junction{}) == Game.size(O.wide(B.Junction{})) : Nat}, A.false_true(y))
    case B.Bridge{}:
      Empty.absurd({B.size(B.Bridge{}) == Game.size(O.wide(B.Bridge{})) : Nat}, A.false_true(y))
    case B.Phase{}:
      Empty.absurd({B.size(B.Phase{}) == Game.size(O.wide(B.Phase{})) : Nat}, A.false_true(y))
    case B.Sorter{}:
      Empty.absurd({B.size(B.Sorter{}) == Game.size(O.wide(B.Sorter{})) : Nat}, A.false_true(y))
    case B.Inverted{}:
      Empty.absurd({B.size(B.Inverted{}) == Game.size(O.wide(B.Inverted{})) : Nat}, A.false_true(y))
    case B.Router{}:
      Empty.absurd({B.size(B.Router{}) == Game.size(O.wide(B.Router{})) : Nat}, A.false_true(y))
    case B.Distributor{}:
      Empty.absurd({B.size(B.Distributor{}) == Game.size(O.wide(B.Distributor{})) : Nat}, A.false_true(y))
    case B.Overflow{}:
      Empty.absurd({B.size(B.Overflow{}) == Game.size(O.wide(B.Overflow{})) : Nat}, A.false_true(y))
    case B.Underflow{}:
      Empty.absurd({B.size(B.Underflow{}) == Game.size(O.wide(B.Underflow{})) : Nat}, A.false_true(y))
    case B.Unloader{}:
      Empty.absurd({B.size(B.Unloader{}) == Game.size(O.wide(B.Unloader{})) : Nat}, A.false_true(y))
    case B.Driver{}:
      Empty.absurd({B.size(B.Driver{}) == Game.size(O.wide(B.Driver{})) : Nat}, A.false_true(y))
    case B.Void{}:
      Empty.absurd({B.size(B.Void{}) == Game.size(O.wide(B.Void{})) : Nat}, A.false_true(y))
    case B.Smelter{}:
      {==}

def port_plain(b: B.Block, y: Yes(B.is_port(b))) -> Yes(Bool.not(O.smelts(b))):
  match b:
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}
    case B.Smelter{}:
      y

# The block that find gives is a port.
def port_spot(s: Maybe<&2, B.Spot>) -> Bool:
  match s:
    case None{}:
      False{}
    case Some{B.Spot{k, t}}:
      B.is_port(B.block_of(t))

def sm_shift(t: B.Tile) -> B.Tile:
  match t:
    case B.Tile{b, x, y, r, i, o, ls}:
      B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(o), B.shift_links(ls)}

def port_step(c: Bool, +rest: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat, +t: B.Tile, +h: {B.covers(sm_shift(t), 4n+x, 4n+y) == c : Bool}, +cl: Yes(B.clear_of(B.shift(rest), sm_shift(t))),
    +e: Yes(port_spot(B.hit(c, k, t, u => B.find(rest, 1n+k, x, y)))), +sk: {O.sm(sm_shift(t)) == O.sm(t) : Bool},
    more: Yes(port_spot(B.find(rest, 1n+k, x, y))) -> Yes(free(B.shift(rest), 4n+x, 4n+y))) ->
    Yes(Bool.not(O.sm(sm_shift(t)) && B.covers(sm_shift(t), 4n+x, 4n+y)) && free(B.shift(rest), 4n+x, 4n+y)):
  match c:
    case True{}:
      Pl.and_i(Bool.not(O.sm(sm_shift(t)) && B.covers(sm_shift(t), 4n+x, 4n+y)), free(B.shift(rest), 4n+x, 4n+y), not_i(O.sm(sm_shift(t)) && B.covers(sm_shift(t), 4n+x, 4n+y), z => yes_no(O.sm(t), O.to(O.sm(sm_shift(t)), O.sm(t), sk, Pl.and_l(O.sm(sm_shift(t)), B.covers(sm_shift(t), 4n+x, 4n+y), z)), port_plain(B.block_of(t), e))),
        free_none(B.shift(rest), 4n+x, 4n+y, O.cover_none(B.shift(rest), sm_shift(t), 4n+x, 4n+y, cl, h)))
    case False{}:
      Pl.and_i(Bool.not(O.sm(sm_shift(t)) && B.covers(sm_shift(t), 4n+x, 4n+y)), free(B.shift(rest), 4n+x, 4n+y), not_i(O.sm(sm_shift(t)) && B.covers(sm_shift(t), 4n+x, 4n+y), z => A.false_true(Equal.trans(Bool, False{}, B.covers(sm_shift(t), 4n+x, 4n+y), True{},
        Equal.sym(Bool, B.covers(sm_shift(t), 4n+x, 4n+y), False{}, h), Pl.and_r(O.sm(sm_shift(t)), B.covers(sm_shift(t), 4n+x, 4n+y), z)))), more(e))

def port_free(ts: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat, +ap: Yes(B.apart(B.shift(ts))), h: Yes(port_spot(B.find(ts, k, x, y)))) -> Yes(free(B.shift(ts), 4n+x, 4n+y)):
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +tx, +ty, +r, +i, +o, +ls}, +rest}:
      +t = {B.Tile{b, tx, ty, r, i, o, ls} : B.Tile}
      port_step(B.covers(t, x, y), rest, k, x, y, t, {==}, Pl.and_l(B.clear_of(B.shift(rest), sm_shift(t)), B.apart(B.shift(rest)), ap), h, {==},
        z => port_free(rest, 1n+k, x, y, Pl.and_r(B.clear_of(B.shift(rest), sm_shift(t)), B.apart(B.shift(rest)), ap), z))

# ---- Cells off the box ----

# In the shifted frame: at or past side d of the box.
def far(b: B.Bounds, d: Game.Rot, x: Nat, y: Nat) -> Bool:
  match b:
    case B.Bounds{l, o, r, t}:
      match d:
        case Game.East{}:
          Nat.is_le(4n+r, x)
        case Game.North{}:
          Nat.is_le(4n+t, y)
        case Game.West{}:
          Nat.is_lt(x, 4n+l)
        case Game.South{}:
          Nat.is_lt(y, 4n+o)

def Walls(+b: B.Bounds, +x: Nat, +y: Nat, +s: Nat) -> Data:
  Yes((Nat.is_le(O.lo(Pl.X{}, b), x) && Nat.is_le(Nat.add(x, s), O.hi(Pl.X{}, b))) && (Nat.is_le(O.lo(Pl.Y{}, b), y) && Nat.is_le(Nat.add(y, s), O.hi(Pl.Y{}, b))))

def past_wall(+q: Nat, +s: Nat, +r: Nat, +c: Nat, a: Yes(Nat.is_le(Nat.add(q, s), r)), f: Yes(Nat.is_le(4n+r, c)), g: Yes(Nat.is_lt(c, 4n+Nat.add(q, s)))) -> Empty:
  A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.Plus{T.K{4n}, T.V{1n}}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.Plus{T.K{4n}, T.V{0n}}}],
    [Nat.add(q, s), r, c], (a, (f, (A.succ_le_of_lt(c, 4n+Nat.add(q, s), g), Unit{}))), {==}))

def low_wall(+q: Nat, +l: Nat, +c: Nat, a: Yes(Nat.is_le(l, q)), f: Yes(Nat.is_lt(c, 4n+l)), g: Yes(Nat.is_le(4n+q, c))) -> Empty:
  A.false_true(T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.V{1n}, T.V{0n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.Plus{T.K{4n}, T.V{1n}}}, T.Claim{T.Plus{T.K{4n}, T.V{0n}}, T.V{2n}}],
    [q, l, c], (a, (A.succ_le_of_lt(c, 4n+l, f), (g, Unit{}))), {==}))

def far_go(+l: Nat, +o: Nat, +r: Nat, +t: Nat, d: Game.Rot, +x: Nat, +y: Nat, +s: Nat, +cx: Nat, +cy: Nat, wx: Yes(Nat.is_le(l, x) && Nat.is_le(Nat.add(x, s), r)), wy: Yes(Nat.is_le(o, y) && Nat.is_le(Nat.add(y, s), t)),
    f: Yes(far(B.Bounds{l, o, r, t}, d, cx, cy)), vx: Yes(M.inside(cx, 4n+x, s)), vy: Yes(M.inside(cy, 4n+y, s))) -> Empty:
  match d:
    case Game.East{}:
      past_wall(x, s, r, cx, Pl.and_r(Nat.is_le(l, x), Nat.is_le(Nat.add(x, s), r), wx), f, Pl.and_r(Nat.is_le(4n+x, cx), Nat.is_lt(cx, Nat.add(4n+x, s)), vx))
    case Game.North{}:
      past_wall(y, s, t, cy, Pl.and_r(Nat.is_le(o, y), Nat.is_le(Nat.add(y, s), t), wy), f, Pl.and_r(Nat.is_le(4n+y, cy), Nat.is_lt(cy, Nat.add(4n+y, s)), vy))
    case Game.West{}:
      low_wall(x, l, cx, Pl.and_l(Nat.is_le(l, x), Nat.is_le(Nat.add(x, s), r), wx), f, Pl.and_l(Nat.is_le(4n+x, cx), Nat.is_lt(cx, Nat.add(4n+x, s)), vx))
    case Game.South{}:
      low_wall(y, o, cy, Pl.and_l(Nat.is_le(o, y), Nat.is_le(Nat.add(y, s), t), wy), f, Pl.and_l(Nat.is_le(4n+y, cy), Nat.is_lt(cy, Nat.add(4n+y, s)), vy))

def far_cell(b: B.Bounds, d: Game.Rot, +x: Nat, +y: Nat, +s: Nat, +cx: Nat, +cy: Nat, +w: Walls(b, x, y, s), +f: Yes(far(b, d, cx, cy)), +v: Yes(M.inside(cx, 4n+x, s) && M.inside(cy, 4n+y, s))) -> Empty:
  match b:
    case B.Bounds{+l, +o, +r, +t}:
      +wx = {Pl.and_l(Nat.is_le(l, x) && Nat.is_le(Nat.add(x, s), r), Nat.is_le(o, y) && Nat.is_le(Nat.add(y, s), t), w) : Yes(Nat.is_le(l, x) && Nat.is_le(Nat.add(x, s), r))}
      +wy = {Pl.and_r(Nat.is_le(l, x) && Nat.is_le(Nat.add(x, s), r), Nat.is_le(o, y) && Nat.is_le(Nat.add(y, s), t), w) : Yes(Nat.is_le(o, y) && Nat.is_le(Nat.add(y, s), t))}
      +vx = {Pl.and_l(M.inside(cx, 4n+x, s), M.inside(cy, 4n+y, s), v) : Yes(M.inside(cx, 4n+x, s))}
      +vy = {Pl.and_r(M.inside(cx, 4n+x, s), M.inside(cy, 4n+y, s), v) : Yes(M.inside(cy, 4n+y, s))}
      far_go(l, o, r, t, d, x, y, s, cx, cy, wx, wy, f, vx, vy)

def walls_at(+b: B.Bounds, +x: Nat, +y: Nat, +s: Nat, fx: Yes(Nat.is_le(O.lo(Pl.X{}, b), x)), rx: Yes(Nat.is_le(Nat.add(x, s), O.hi(Pl.X{}, b))), fy: Yes(Nat.is_le(O.lo(Pl.Y{}, b), y)), ry: Yes(Nat.is_le(Nat.add(y, s), O.hi(Pl.Y{}, b)))) -> Walls(b, x, y, s):
  Pl.and_i(Nat.is_le(O.lo(Pl.X{}, b), x) && Nat.is_le(Nat.add(x, s), O.hi(Pl.X{}, b)), Nat.is_le(O.lo(Pl.Y{}, b), y) && Nat.is_le(Nat.add(y, s), O.hi(Pl.Y{}, b)),
    Pl.and_i(Nat.is_le(O.lo(Pl.X{}, b), x), Nat.is_le(Nat.add(x, s), O.hi(Pl.X{}, b)), fx, rx), Pl.and_i(Nat.is_le(O.lo(Pl.Y{}, b), y), Nat.is_le(Nat.add(y, s), O.hi(Pl.Y{}, b)), fy, ry))

def far_smelter(+c: B.Block, +b: B.Bounds, +d: Game.Rot, +x: Nat, +y: Nat, +cx: Nat, +cy: Nat, +w: Walls(b, x, y, Game.size(O.wide(c))), +f: Yes(far(b, d, cx, cy)),
    +z: Yes(O.smelts(c) && (M.inside(cx, 4n+x, B.size(c)) && M.inside(cy, 4n+y, B.size(c))))) -> Empty:
  +v = {M.inside(cx, 4n+x, B.size(c)) && M.inside(cy, 4n+y, B.size(c)) : Bool}
  far_cell(b, d, x, y, Game.size(O.wide(c)), cx, cy, w, f, (%smelter_size(c, Pl.and_l(O.smelts(c), v, z)) : Yes(M.inside(cx, 4n+x, _) && M.inside(cy, 4n+y, _))
    Pl.and_r(O.smelts(c), v, z)))

def far_free(ts: +List<B.Tile>, +b: B.Bounds, +d: Game.Rot, +cx: Nat, +cy: Nat, +f: Yes(far(b, d, cx, cy)),
    +fx: Yes(Pl.floor(O.shapes(ts), Pl.X{}, O.lo(Pl.X{}, b))), +fy: Yes(Pl.floor(O.shapes(ts), Pl.Y{}, O.lo(Pl.Y{}, b))),
    +rx: Yes(Pl.roof(O.shapes(ts), Pl.X{}, O.hi(Pl.X{}, b))), +ry: Yes(Pl.roof(O.shapes(ts), Pl.Y{}, O.hi(Pl.Y{}, b)))) -> Yes(free(B.shift(ts), cx, cy)):
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+c, +x, +y, +r, +i, +o, +ls}, +rest}:
      +g = {Game.size(O.wide(c)) : Nat}
      +gs = {O.shapes(rest) : +List<Game.Tile>}
      Pl.and_i(Bool.not(O.smelts(c) && (M.inside(cx, 4n+x, B.size(c)) && M.inside(cy, 4n+y, B.size(c)))), free(B.shift(rest), cx, cy),
        not_i(O.smelts(c) && (M.inside(cx, 4n+x, B.size(c)) && M.inside(cy, 4n+y, B.size(c))), z =>
          far_smelter(c, b, d, x, y, cx, cy, walls_at(b, x, y, g,
            Pl.and_l(Nat.is_le(O.lo(Pl.X{}, b), x), Pl.floor(gs, Pl.X{}, O.lo(Pl.X{}, b)), fx), Pl.and_l(Nat.is_le(Nat.add(x, g), O.hi(Pl.X{}, b)), Pl.roof(gs, Pl.X{}, O.hi(Pl.X{}, b)), rx),
            Pl.and_l(Nat.is_le(O.lo(Pl.Y{}, b), y), Pl.floor(gs, Pl.Y{}, O.lo(Pl.Y{}, b)), fy), Pl.and_l(Nat.is_le(Nat.add(y, g), O.hi(Pl.Y{}, b)), Pl.roof(gs, Pl.Y{}, O.hi(Pl.Y{}, b)), ry)), f, z)),
        far_free(rest, b, d, cx, cy, f, Pl.and_r(Nat.is_le(O.lo(Pl.X{}, b), x), Pl.floor(gs, Pl.X{}, O.lo(Pl.X{}, b)), fx), Pl.and_r(Nat.is_le(O.lo(Pl.Y{}, b), y), Pl.floor(gs, Pl.Y{}, O.lo(Pl.Y{}, b)), fy),
          Pl.and_r(Nat.is_le(Nat.add(x, g), O.hi(Pl.X{}, b)), Pl.roof(gs, Pl.X{}, O.hi(Pl.X{}, b)), rx), Pl.and_r(Nat.is_le(Nat.add(y, g), O.hi(Pl.Y{}, b)), Pl.roof(gs, Pl.Y{}, O.hi(Pl.Y{}, b)), ry)))

def off_box(+ts: +List<B.Tile>, +d: Game.Rot, +cx: Nat, +cy: Nat, +f: Yes(far(B.bounds(ts), d, cx, cy))) -> Yes(free(B.shift(ts), cx, cy)):
  far_free(ts, B.bounds(ts), d, cx, cy, f, O.box_floor(ts, Pl.X{}), O.box_floor(ts, Pl.Y{}), O.box_roof(ts, Pl.X{}), O.box_roof(ts, Pl.Y{}))

# ---- The cells around a place outside a port ----

def ring(+ts: +List<B.Tile>, at: Game.Link) -> Bool:
  match at:
    case Game.Link{+x, +y}:
      (free(ts, Nat.add(x, 1n), y) && free(ts, x, Nat.add(y, 1n))) && (free(ts, A.pred(x), y) && free(ts, x, A.pred(y)))

def ring_east1(+ts: +List<B.Tile>, +l: Nat, +o: Nat, +r: Nat, +t: Nat, +eb: {B.bounds(ts) == B.Bounds{l, o, r, t} : B.Bounds}, +x: Nat, +y: Nat, +f: Yes(B.looks_out(B.Bounds{l, o, r, t}, x, y, Game.East{})), +p: Yes(free(B.shift(ts), 4n+x, 4n+y))) ->
    Yes(ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.East{}, 1n))):
  Pl.and_i(free(B.shift(ts), Nat.add(5n+x, 1n), 4n+y) && free(B.shift(ts), 5n+x, Nat.add(4n+y, 1n)), free(B.shift(ts), 4n+x, 4n+y) && free(B.shift(ts), 5n+x, 3n+y),
    Pl.and_i(free(B.shift(ts), Nat.add(5n+x, 1n), 4n+y), free(B.shift(ts), 5n+x, Nat.add(4n+y, 1n)), off_box(ts, Game.East{}, Nat.add(5n+x, 1n), 4n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.East{}, Nat.add(5n+x, 1n), 4n+y))
      T.lin(T.Claim{T.Plus{T.K{4n}, T.V{0n}}, T.Plus{T.Plus{T.K{5n}, T.V{1n}}, T.K{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [r, x], (f, Unit{}), {==}))),
      off_box(ts, Game.East{}, 5n+x, Nat.add(4n+y, 1n), (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.East{}, 5n+x, Nat.add(4n+y, 1n)))
      T.lin(T.Claim{T.Plus{T.K{4n}, T.V{0n}}, T.Plus{T.K{5n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [r, x], (f, Unit{}), {==})))),
    Pl.and_i(free(B.shift(ts), 4n+x, 4n+y), free(B.shift(ts), 5n+x, 3n+y), p,
      off_box(ts, Game.East{}, 5n+x, 3n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.East{}, 5n+x, 3n+y))
      T.lin(T.Claim{T.Plus{T.K{4n}, T.V{0n}}, T.Plus{T.K{5n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [r, x], (f, Unit{}), {==})))))

def ring_east2(+ts: +List<B.Tile>, +l: Nat, +o: Nat, +r: Nat, +t: Nat, +eb: {B.bounds(ts) == B.Bounds{l, o, r, t} : B.Bounds}, +x: Nat, +y: Nat, +f: Yes(B.looks_out(B.Bounds{l, o, r, t}, x, y, Game.East{})), +p: Yes(free(B.shift(ts), 4n+x, 4n+y))) ->
    Yes(ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.East{}, 2n))):
  Pl.and_i(free(B.shift(ts), Nat.add(6n+x, 1n), 4n+y) && free(B.shift(ts), 6n+x, Nat.add(4n+y, 1n)), free(B.shift(ts), 5n+x, 4n+y) && free(B.shift(ts), 6n+x, 3n+y),
    Pl.and_i(free(B.shift(ts), Nat.add(6n+x, 1n), 4n+y), free(B.shift(ts), 6n+x, Nat.add(4n+y, 1n)), off_box(ts, Game.East{}, Nat.add(6n+x, 1n), 4n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.East{}, Nat.add(6n+x, 1n), 4n+y))
      T.lin(T.Claim{T.Plus{T.K{4n}, T.V{0n}}, T.Plus{T.Plus{T.K{6n}, T.V{1n}}, T.K{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [r, x], (f, Unit{}), {==}))),
      off_box(ts, Game.East{}, 6n+x, Nat.add(4n+y, 1n), (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.East{}, 6n+x, Nat.add(4n+y, 1n)))
      T.lin(T.Claim{T.Plus{T.K{4n}, T.V{0n}}, T.Plus{T.K{6n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [r, x], (f, Unit{}), {==})))),
    Pl.and_i(free(B.shift(ts), 5n+x, 4n+y), free(B.shift(ts), 6n+x, 3n+y), off_box(ts, Game.East{}, 5n+x, 4n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.East{}, 5n+x, 4n+y))
      T.lin(T.Claim{T.Plus{T.K{4n}, T.V{0n}}, T.Plus{T.K{5n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [r, x], (f, Unit{}), {==}))),
      off_box(ts, Game.East{}, 6n+x, 3n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.East{}, 6n+x, 3n+y))
      T.lin(T.Claim{T.Plus{T.K{4n}, T.V{0n}}, T.Plus{T.K{6n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [r, x], (f, Unit{}), {==})))))

def ring_east3(+ts: +List<B.Tile>, +l: Nat, +o: Nat, +r: Nat, +t: Nat, +eb: {B.bounds(ts) == B.Bounds{l, o, r, t} : B.Bounds}, +x: Nat, +y: Nat, +f: Yes(B.looks_out(B.Bounds{l, o, r, t}, x, y, Game.East{})), +p: Yes(free(B.shift(ts), 4n+x, 4n+y))) ->
    Yes(ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.East{}, 3n))):
  Pl.and_i(free(B.shift(ts), Nat.add(7n+x, 1n), 4n+y) && free(B.shift(ts), 7n+x, Nat.add(4n+y, 1n)), free(B.shift(ts), 6n+x, 4n+y) && free(B.shift(ts), 7n+x, 3n+y),
    Pl.and_i(free(B.shift(ts), Nat.add(7n+x, 1n), 4n+y), free(B.shift(ts), 7n+x, Nat.add(4n+y, 1n)), off_box(ts, Game.East{}, Nat.add(7n+x, 1n), 4n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.East{}, Nat.add(7n+x, 1n), 4n+y))
      T.lin(T.Claim{T.Plus{T.K{4n}, T.V{0n}}, T.Plus{T.Plus{T.K{7n}, T.V{1n}}, T.K{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [r, x], (f, Unit{}), {==}))),
      off_box(ts, Game.East{}, 7n+x, Nat.add(4n+y, 1n), (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.East{}, 7n+x, Nat.add(4n+y, 1n)))
      T.lin(T.Claim{T.Plus{T.K{4n}, T.V{0n}}, T.Plus{T.K{7n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [r, x], (f, Unit{}), {==})))),
    Pl.and_i(free(B.shift(ts), 6n+x, 4n+y), free(B.shift(ts), 7n+x, 3n+y), off_box(ts, Game.East{}, 6n+x, 4n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.East{}, 6n+x, 4n+y))
      T.lin(T.Claim{T.Plus{T.K{4n}, T.V{0n}}, T.Plus{T.K{6n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [r, x], (f, Unit{}), {==}))),
      off_box(ts, Game.East{}, 7n+x, 3n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.East{}, 7n+x, 3n+y))
      T.lin(T.Claim{T.Plus{T.K{4n}, T.V{0n}}, T.Plus{T.K{7n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [r, x], (f, Unit{}), {==})))))

def ring_north1(+ts: +List<B.Tile>, +l: Nat, +o: Nat, +r: Nat, +t: Nat, +eb: {B.bounds(ts) == B.Bounds{l, o, r, t} : B.Bounds}, +x: Nat, +y: Nat, +f: Yes(B.looks_out(B.Bounds{l, o, r, t}, x, y, Game.North{})), +p: Yes(free(B.shift(ts), 4n+x, 4n+y))) ->
    Yes(ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.North{}, 1n))):
  Pl.and_i(free(B.shift(ts), Nat.add(4n+x, 1n), 5n+y) && free(B.shift(ts), 4n+x, Nat.add(5n+y, 1n)), free(B.shift(ts), 3n+x, 5n+y) && free(B.shift(ts), 4n+x, 4n+y),
    Pl.and_i(free(B.shift(ts), Nat.add(4n+x, 1n), 5n+y), free(B.shift(ts), 4n+x, Nat.add(5n+y, 1n)), off_box(ts, Game.North{}, Nat.add(4n+x, 1n), 5n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.North{}, Nat.add(4n+x, 1n), 5n+y))
      T.lin(T.Claim{T.Plus{T.K{4n}, T.V{0n}}, T.Plus{T.K{5n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [t, y], (f, Unit{}), {==}))),
      off_box(ts, Game.North{}, 4n+x, Nat.add(5n+y, 1n), (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.North{}, 4n+x, Nat.add(5n+y, 1n)))
      T.lin(T.Claim{T.Plus{T.K{4n}, T.V{0n}}, T.Plus{T.Plus{T.K{5n}, T.V{1n}}, T.K{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [t, y], (f, Unit{}), {==})))),
    Pl.and_i(free(B.shift(ts), 3n+x, 5n+y), free(B.shift(ts), 4n+x, 4n+y), off_box(ts, Game.North{}, 3n+x, 5n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.North{}, 3n+x, 5n+y))
      T.lin(T.Claim{T.Plus{T.K{4n}, T.V{0n}}, T.Plus{T.K{5n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [t, y], (f, Unit{}), {==}))),
      p))

def ring_north2(+ts: +List<B.Tile>, +l: Nat, +o: Nat, +r: Nat, +t: Nat, +eb: {B.bounds(ts) == B.Bounds{l, o, r, t} : B.Bounds}, +x: Nat, +y: Nat, +f: Yes(B.looks_out(B.Bounds{l, o, r, t}, x, y, Game.North{})), +p: Yes(free(B.shift(ts), 4n+x, 4n+y))) ->
    Yes(ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.North{}, 2n))):
  Pl.and_i(free(B.shift(ts), Nat.add(4n+x, 1n), 6n+y) && free(B.shift(ts), 4n+x, Nat.add(6n+y, 1n)), free(B.shift(ts), 3n+x, 6n+y) && free(B.shift(ts), 4n+x, 5n+y),
    Pl.and_i(free(B.shift(ts), Nat.add(4n+x, 1n), 6n+y), free(B.shift(ts), 4n+x, Nat.add(6n+y, 1n)), off_box(ts, Game.North{}, Nat.add(4n+x, 1n), 6n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.North{}, Nat.add(4n+x, 1n), 6n+y))
      T.lin(T.Claim{T.Plus{T.K{4n}, T.V{0n}}, T.Plus{T.K{6n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [t, y], (f, Unit{}), {==}))),
      off_box(ts, Game.North{}, 4n+x, Nat.add(6n+y, 1n), (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.North{}, 4n+x, Nat.add(6n+y, 1n)))
      T.lin(T.Claim{T.Plus{T.K{4n}, T.V{0n}}, T.Plus{T.Plus{T.K{6n}, T.V{1n}}, T.K{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [t, y], (f, Unit{}), {==})))),
    Pl.and_i(free(B.shift(ts), 3n+x, 6n+y), free(B.shift(ts), 4n+x, 5n+y), off_box(ts, Game.North{}, 3n+x, 6n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.North{}, 3n+x, 6n+y))
      T.lin(T.Claim{T.Plus{T.K{4n}, T.V{0n}}, T.Plus{T.K{6n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [t, y], (f, Unit{}), {==}))),
      off_box(ts, Game.North{}, 4n+x, 5n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.North{}, 4n+x, 5n+y))
      T.lin(T.Claim{T.Plus{T.K{4n}, T.V{0n}}, T.Plus{T.K{5n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [t, y], (f, Unit{}), {==})))))

def ring_north3(+ts: +List<B.Tile>, +l: Nat, +o: Nat, +r: Nat, +t: Nat, +eb: {B.bounds(ts) == B.Bounds{l, o, r, t} : B.Bounds}, +x: Nat, +y: Nat, +f: Yes(B.looks_out(B.Bounds{l, o, r, t}, x, y, Game.North{})), +p: Yes(free(B.shift(ts), 4n+x, 4n+y))) ->
    Yes(ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.North{}, 3n))):
  Pl.and_i(free(B.shift(ts), Nat.add(4n+x, 1n), 7n+y) && free(B.shift(ts), 4n+x, Nat.add(7n+y, 1n)), free(B.shift(ts), 3n+x, 7n+y) && free(B.shift(ts), 4n+x, 6n+y),
    Pl.and_i(free(B.shift(ts), Nat.add(4n+x, 1n), 7n+y), free(B.shift(ts), 4n+x, Nat.add(7n+y, 1n)), off_box(ts, Game.North{}, Nat.add(4n+x, 1n), 7n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.North{}, Nat.add(4n+x, 1n), 7n+y))
      T.lin(T.Claim{T.Plus{T.K{4n}, T.V{0n}}, T.Plus{T.K{7n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [t, y], (f, Unit{}), {==}))),
      off_box(ts, Game.North{}, 4n+x, Nat.add(7n+y, 1n), (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.North{}, 4n+x, Nat.add(7n+y, 1n)))
      T.lin(T.Claim{T.Plus{T.K{4n}, T.V{0n}}, T.Plus{T.Plus{T.K{7n}, T.V{1n}}, T.K{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [t, y], (f, Unit{}), {==})))),
    Pl.and_i(free(B.shift(ts), 3n+x, 7n+y), free(B.shift(ts), 4n+x, 6n+y), off_box(ts, Game.North{}, 3n+x, 7n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.North{}, 3n+x, 7n+y))
      T.lin(T.Claim{T.Plus{T.K{4n}, T.V{0n}}, T.Plus{T.K{7n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [t, y], (f, Unit{}), {==}))),
      off_box(ts, Game.North{}, 4n+x, 6n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.North{}, 4n+x, 6n+y))
      T.lin(T.Claim{T.Plus{T.K{4n}, T.V{0n}}, T.Plus{T.K{6n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}], [t, y], (f, Unit{}), {==})))))

def ring_west1(+ts: +List<B.Tile>, +l: Nat, +o: Nat, +r: Nat, +t: Nat, +eb: {B.bounds(ts) == B.Bounds{l, o, r, t} : B.Bounds}, +x: Nat, +y: Nat, +f: Yes(B.looks_out(B.Bounds{l, o, r, t}, x, y, Game.West{})), +p: Yes(free(B.shift(ts), 4n+x, 4n+y))) ->
    Yes(ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.West{}, 1n))):
  Pl.and_i(free(B.shift(ts), Nat.add(3n+x, 1n), 4n+y) && free(B.shift(ts), 3n+x, Nat.add(4n+y, 1n)), free(B.shift(ts), 2n+x, 4n+y) && free(B.shift(ts), 3n+x, 3n+y),
    Pl.and_i(free(B.shift(ts), Nat.add(3n+x, 1n), 4n+y), free(B.shift(ts), 3n+x, Nat.add(4n+y, 1n)), (%A.add_comm(1n, 3n+x) : Yes(free(B.shift(ts), _, 4n+y))
      p),
      off_box(ts, Game.West{}, 3n+x, Nat.add(4n+y, 1n), (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.West{}, 3n+x, Nat.add(4n+y, 1n)))
      A.lt_of_succ_le(3n+x, 4n+l, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.K{3n}, T.V{1n}}}, T.Plus{T.K{4n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{0n}}], [l, x], (f, Unit{}), {==}))))),
    Pl.and_i(free(B.shift(ts), 2n+x, 4n+y), free(B.shift(ts), 3n+x, 3n+y), off_box(ts, Game.West{}, 2n+x, 4n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.West{}, 2n+x, 4n+y))
      A.lt_of_succ_le(2n+x, 4n+l, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.K{2n}, T.V{1n}}}, T.Plus{T.K{4n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{0n}}], [l, x], (f, Unit{}), {==})))),
      off_box(ts, Game.West{}, 3n+x, 3n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.West{}, 3n+x, 3n+y))
      A.lt_of_succ_le(3n+x, 4n+l, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.K{3n}, T.V{1n}}}, T.Plus{T.K{4n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{0n}}], [l, x], (f, Unit{}), {==}))))))

def ring_west2(+ts: +List<B.Tile>, +l: Nat, +o: Nat, +r: Nat, +t: Nat, +eb: {B.bounds(ts) == B.Bounds{l, o, r, t} : B.Bounds}, +x: Nat, +y: Nat, +f: Yes(B.looks_out(B.Bounds{l, o, r, t}, x, y, Game.West{})), +p: Yes(free(B.shift(ts), 4n+x, 4n+y))) ->
    Yes(ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.West{}, 2n))):
  Pl.and_i(free(B.shift(ts), Nat.add(2n+x, 1n), 4n+y) && free(B.shift(ts), 2n+x, Nat.add(4n+y, 1n)), free(B.shift(ts), 1n+x, 4n+y) && free(B.shift(ts), 2n+x, 3n+y),
    Pl.and_i(free(B.shift(ts), Nat.add(2n+x, 1n), 4n+y), free(B.shift(ts), 2n+x, Nat.add(4n+y, 1n)), off_box(ts, Game.West{}, Nat.add(2n+x, 1n), 4n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.West{}, Nat.add(2n+x, 1n), 4n+y))
      A.lt_of_succ_le(Nat.add(2n+x, 1n), 4n+l, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.Plus{T.K{2n}, T.V{1n}}, T.K{1n}}}, T.Plus{T.K{4n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{0n}}], [l, x], (f, Unit{}), {==})))),
      off_box(ts, Game.West{}, 2n+x, Nat.add(4n+y, 1n), (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.West{}, 2n+x, Nat.add(4n+y, 1n)))
      A.lt_of_succ_le(2n+x, 4n+l, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.K{2n}, T.V{1n}}}, T.Plus{T.K{4n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{0n}}], [l, x], (f, Unit{}), {==}))))),
    Pl.and_i(free(B.shift(ts), 1n+x, 4n+y), free(B.shift(ts), 2n+x, 3n+y), off_box(ts, Game.West{}, 1n+x, 4n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.West{}, 1n+x, 4n+y))
      A.lt_of_succ_le(1n+x, 4n+l, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{4n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{0n}}], [l, x], (f, Unit{}), {==})))),
      off_box(ts, Game.West{}, 2n+x, 3n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.West{}, 2n+x, 3n+y))
      A.lt_of_succ_le(2n+x, 4n+l, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.K{2n}, T.V{1n}}}, T.Plus{T.K{4n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{0n}}], [l, x], (f, Unit{}), {==}))))))

def ring_west3(+ts: +List<B.Tile>, +l: Nat, +o: Nat, +r: Nat, +t: Nat, +eb: {B.bounds(ts) == B.Bounds{l, o, r, t} : B.Bounds}, +x: Nat, +y: Nat, +f: Yes(B.looks_out(B.Bounds{l, o, r, t}, x, y, Game.West{})), +p: Yes(free(B.shift(ts), 4n+x, 4n+y))) ->
    Yes(ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.West{}, 3n))):
  Pl.and_i(free(B.shift(ts), Nat.add(1n+x, 1n), 4n+y) && free(B.shift(ts), 1n+x, Nat.add(4n+y, 1n)), free(B.shift(ts), x, 4n+y) && free(B.shift(ts), 1n+x, 3n+y),
    Pl.and_i(free(B.shift(ts), Nat.add(1n+x, 1n), 4n+y), free(B.shift(ts), 1n+x, Nat.add(4n+y, 1n)), off_box(ts, Game.West{}, Nat.add(1n+x, 1n), 4n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.West{}, Nat.add(1n+x, 1n), 4n+y))
      A.lt_of_succ_le(Nat.add(1n+x, 1n), 4n+l, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.K{1n}}}, T.Plus{T.K{4n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{0n}}], [l, x], (f, Unit{}), {==})))),
      off_box(ts, Game.West{}, 1n+x, Nat.add(4n+y, 1n), (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.West{}, 1n+x, Nat.add(4n+y, 1n)))
      A.lt_of_succ_le(1n+x, 4n+l, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{4n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{0n}}], [l, x], (f, Unit{}), {==}))))),
    Pl.and_i(free(B.shift(ts), x, 4n+y), free(B.shift(ts), 1n+x, 3n+y), off_box(ts, Game.West{}, x, 4n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.West{}, x, 4n+y))
      A.lt_of_succ_le(x, 4n+l, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.K{0n}, T.V{1n}}}, T.Plus{T.K{4n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{0n}}], [l, x], (f, Unit{}), {==})))),
      off_box(ts, Game.West{}, 1n+x, 3n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.West{}, 1n+x, 3n+y))
      A.lt_of_succ_le(1n+x, 4n+l, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{4n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{0n}}], [l, x], (f, Unit{}), {==}))))))

def ring_south1(+ts: +List<B.Tile>, +l: Nat, +o: Nat, +r: Nat, +t: Nat, +eb: {B.bounds(ts) == B.Bounds{l, o, r, t} : B.Bounds}, +x: Nat, +y: Nat, +f: Yes(B.looks_out(B.Bounds{l, o, r, t}, x, y, Game.South{})), +p: Yes(free(B.shift(ts), 4n+x, 4n+y))) ->
    Yes(ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.South{}, 1n))):
  Pl.and_i(free(B.shift(ts), Nat.add(4n+x, 1n), 3n+y) && free(B.shift(ts), 4n+x, Nat.add(3n+y, 1n)), free(B.shift(ts), 3n+x, 3n+y) && free(B.shift(ts), 4n+x, 2n+y),
    Pl.and_i(free(B.shift(ts), Nat.add(4n+x, 1n), 3n+y), free(B.shift(ts), 4n+x, Nat.add(3n+y, 1n)), off_box(ts, Game.South{}, Nat.add(4n+x, 1n), 3n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.South{}, Nat.add(4n+x, 1n), 3n+y))
      A.lt_of_succ_le(3n+y, 4n+o, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.K{3n}, T.V{1n}}}, T.Plus{T.K{4n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{0n}}], [o, y], (f, Unit{}), {==})))),
      (%A.add_comm(1n, 3n+y) : Yes(free(B.shift(ts), 4n+x, _))
      p)),
    Pl.and_i(free(B.shift(ts), 3n+x, 3n+y), free(B.shift(ts), 4n+x, 2n+y), off_box(ts, Game.South{}, 3n+x, 3n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.South{}, 3n+x, 3n+y))
      A.lt_of_succ_le(3n+y, 4n+o, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.K{3n}, T.V{1n}}}, T.Plus{T.K{4n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{0n}}], [o, y], (f, Unit{}), {==})))),
      off_box(ts, Game.South{}, 4n+x, 2n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.South{}, 4n+x, 2n+y))
      A.lt_of_succ_le(2n+y, 4n+o, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.K{2n}, T.V{1n}}}, T.Plus{T.K{4n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{0n}}], [o, y], (f, Unit{}), {==}))))))

def ring_south2(+ts: +List<B.Tile>, +l: Nat, +o: Nat, +r: Nat, +t: Nat, +eb: {B.bounds(ts) == B.Bounds{l, o, r, t} : B.Bounds}, +x: Nat, +y: Nat, +f: Yes(B.looks_out(B.Bounds{l, o, r, t}, x, y, Game.South{})), +p: Yes(free(B.shift(ts), 4n+x, 4n+y))) ->
    Yes(ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.South{}, 2n))):
  Pl.and_i(free(B.shift(ts), Nat.add(4n+x, 1n), 2n+y) && free(B.shift(ts), 4n+x, Nat.add(2n+y, 1n)), free(B.shift(ts), 3n+x, 2n+y) && free(B.shift(ts), 4n+x, 1n+y),
    Pl.and_i(free(B.shift(ts), Nat.add(4n+x, 1n), 2n+y), free(B.shift(ts), 4n+x, Nat.add(2n+y, 1n)), off_box(ts, Game.South{}, Nat.add(4n+x, 1n), 2n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.South{}, Nat.add(4n+x, 1n), 2n+y))
      A.lt_of_succ_le(2n+y, 4n+o, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.K{2n}, T.V{1n}}}, T.Plus{T.K{4n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{0n}}], [o, y], (f, Unit{}), {==})))),
      off_box(ts, Game.South{}, 4n+x, Nat.add(2n+y, 1n), (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.South{}, 4n+x, Nat.add(2n+y, 1n)))
      A.lt_of_succ_le(Nat.add(2n+y, 1n), 4n+o, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.Plus{T.K{2n}, T.V{1n}}, T.K{1n}}}, T.Plus{T.K{4n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{0n}}], [o, y], (f, Unit{}), {==}))))),
    Pl.and_i(free(B.shift(ts), 3n+x, 2n+y), free(B.shift(ts), 4n+x, 1n+y), off_box(ts, Game.South{}, 3n+x, 2n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.South{}, 3n+x, 2n+y))
      A.lt_of_succ_le(2n+y, 4n+o, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.K{2n}, T.V{1n}}}, T.Plus{T.K{4n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{0n}}], [o, y], (f, Unit{}), {==})))),
      off_box(ts, Game.South{}, 4n+x, 1n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.South{}, 4n+x, 1n+y))
      A.lt_of_succ_le(1n+y, 4n+o, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{4n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{0n}}], [o, y], (f, Unit{}), {==}))))))

def ring_south3(+ts: +List<B.Tile>, +l: Nat, +o: Nat, +r: Nat, +t: Nat, +eb: {B.bounds(ts) == B.Bounds{l, o, r, t} : B.Bounds}, +x: Nat, +y: Nat, +f: Yes(B.looks_out(B.Bounds{l, o, r, t}, x, y, Game.South{})), +p: Yes(free(B.shift(ts), 4n+x, 4n+y))) ->
    Yes(ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.South{}, 3n))):
  Pl.and_i(free(B.shift(ts), Nat.add(4n+x, 1n), 1n+y) && free(B.shift(ts), 4n+x, Nat.add(1n+y, 1n)), free(B.shift(ts), 3n+x, 1n+y) && free(B.shift(ts), 4n+x, y),
    Pl.and_i(free(B.shift(ts), Nat.add(4n+x, 1n), 1n+y), free(B.shift(ts), 4n+x, Nat.add(1n+y, 1n)), off_box(ts, Game.South{}, Nat.add(4n+x, 1n), 1n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.South{}, Nat.add(4n+x, 1n), 1n+y))
      A.lt_of_succ_le(1n+y, 4n+o, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{4n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{0n}}], [o, y], (f, Unit{}), {==})))),
      off_box(ts, Game.South{}, 4n+x, Nat.add(1n+y, 1n), (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.South{}, 4n+x, Nat.add(1n+y, 1n)))
      A.lt_of_succ_le(Nat.add(1n+y, 1n), 4n+o, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.K{1n}}}, T.Plus{T.K{4n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{0n}}], [o, y], (f, Unit{}), {==}))))),
    Pl.and_i(free(B.shift(ts), 3n+x, 1n+y), free(B.shift(ts), 4n+x, y), off_box(ts, Game.South{}, 3n+x, 1n+y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.South{}, 3n+x, 1n+y))
      A.lt_of_succ_le(1n+y, 4n+o, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{4n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{0n}}], [o, y], (f, Unit{}), {==})))),
      off_box(ts, Game.South{}, 4n+x, y, (%Equal.sym(B.Bounds, B.bounds(ts), B.Bounds{l, o, r, t}, eb) : Yes(far(_, Game.South{}, 4n+x, y))
      A.lt_of_succ_le(y, 4n+o, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.K{0n}, T.V{1n}}}, T.Plus{T.K{4n}, T.V{0n}}}, [T.Claim{T.V{1n}, T.V{0n}}], [o, y], (f, Unit{}), {==}))))))


# ---- Every outside block stands so ----

def ringed(+ts: +List<B.Tile>, +x: Nat, +y: Nat, +d: Game.Rot) -> Bool:
  ring(ts, B.ahead(x, y, d, 1n)) && (ring(ts, B.ahead(x, y, d, 2n)) && ring(ts, B.ahead(x, y, d, 3n)))

def ringed_go(b: B.Bounds, d: Game.Rot, +ts: +List<B.Tile>, +x: Nat, +y: Nat, +eb: {B.bounds(ts) == b : B.Bounds}, +f: Yes(B.looks_out(b, x, y, d)), +p: Yes(free(B.shift(ts), 4n+x, 4n+y))) -> Yes(ringed(B.shift(ts), 4n+x, 4n+y, d)):
  match b:
    case B.Bounds{+l, +o, +r, +t}:
      match d:
        case Game.East{}:
          Pl.and_i(ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.East{}, 1n)), ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.East{}, 2n)) && ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.East{}, 3n)), ring_east1(ts, l, o, r, t, eb, x, y, f, p), Pl.and_i(ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.East{}, 2n)), ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.East{}, 3n)), ring_east2(ts, l, o, r, t, eb, x, y, f, p), ring_east3(ts, l, o, r, t, eb, x, y, f, p)))
        case Game.North{}:
          Pl.and_i(ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.North{}, 1n)), ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.North{}, 2n)) && ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.North{}, 3n)), ring_north1(ts, l, o, r, t, eb, x, y, f, p), Pl.and_i(ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.North{}, 2n)), ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.North{}, 3n)), ring_north2(ts, l, o, r, t, eb, x, y, f, p), ring_north3(ts, l, o, r, t, eb, x, y, f, p)))
        case Game.West{}:
          Pl.and_i(ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.West{}, 1n)), ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.West{}, 2n)) && ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.West{}, 3n)), ring_west1(ts, l, o, r, t, eb, x, y, f, p), Pl.and_i(ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.West{}, 2n)), ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.West{}, 3n)), ring_west2(ts, l, o, r, t, eb, x, y, f, p), ring_west3(ts, l, o, r, t, eb, x, y, f, p)))
        case Game.South{}:
          Pl.and_i(ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.South{}, 1n)), ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.South{}, 2n)) && ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.South{}, 3n)), ring_south1(ts, l, o, r, t, eb, x, y, f, p), Pl.and_i(ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.South{}, 2n)), ring(B.shift(ts), B.ahead(4n+x, 4n+y, Game.South{}, 3n)), ring_south2(ts, l, o, r, t, eb, x, y, f, p), ring_south3(ts, l, o, r, t, eb, x, y, f, p)))

def seen(+s: Maybe<&2, B.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +d: Game.Rot) -> Bool:
  port_spot(s) && B.looks_out(b, x, y, d)

def seen_in(s: Maybe<&2, B.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +d: Game.Rot, +i: M.Item, +q: Rate.Rate, +ok: Yes(B.inlet_at(s, b, x, y, d, i, q))) -> Yes(seen(s, b, x, y, d)):
  match s:
    case None{}:
      ok
    case Some{B.Spot{k, B.Tile{+c, u, v, r, set, o, ls}}}:
      +z = {B.is_input(i) && Rate.is_le(q, B.carries(c)) : Bool}
      Pl.and_i(B.is_port(c), B.looks_out(b, x, y, d), Pl.and_l(B.is_port(c), B.looks_out(b, x, y, d) && z, ok), Pl.and_l(B.looks_out(b, x, y, d), z, Pl.and_r(B.is_port(c), B.looks_out(b, x, y, d) && z, ok)))

def seen_out(s: Maybe<&2, B.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +d: Game.Rot, +ok: Yes(B.outlet_at(s, b, x, y, d))) -> Yes(seen(s, b, x, y, d)):
  match s:
    case None{}:
      ok
    case Some{B.Spot{k, B.Tile{+c, u, v, +r, set, o, ls}}}:
      +z = {Bool.not(B.is_belt(c)) || P.same_rot(r, d) : Bool}
      Pl.and_i(B.is_port(c), B.looks_out(b, x, y, d), Pl.and_l(B.is_port(c), B.looks_out(b, x, y, d) && z, ok), Pl.and_l(B.looks_out(b, x, y, d), z, Pl.and_r(B.is_port(c), B.looks_out(b, x, y, d) && z, ok)))

def seen_ring(+ts: +List<B.Tile>, +x: Nat, +y: Nat, +d: Game.Rot, +ap: Yes(B.apart(B.shift(ts))), +h: Yes(seen(B.find(ts, 0n, x, y), B.bounds(ts), x, y, d))) -> Yes(ringed(B.shift(ts), 4n+x, 4n+y, d)):
  ringed_go(B.bounds(ts), d, ts, x, y, {==}, Pl.and_r(port_spot(B.find(ts, 0n, x, y)), B.looks_out(B.bounds(ts), x, y, d), h),
    port_free(ts, 0n, x, y, ap, Pl.and_l(port_spot(B.find(ts, 0n, x, y)), B.looks_out(B.bounds(ts), x, y, d), h)))

def odd(b: B.Block) -> Bool:
  match b:
    case B.Conveyor{}:
      True{}
    case B.Titanium{}:
      True{}
    case B.Armored{}:
      True{}
    case B.Bridge{}:
      True{}
    case B.Phase{}:
      True{}
    case B.Void{}:
      True{}
    case o:
      False{}

def spot(t: B.Tile) -> Game.Link:
  match t:
    case B.Tile{b, x, y, r, i, o, ls}:
      Game.Link{x, y}

def lone(+ts: +List<B.Tile>, +t: B.Tile) -> Bool:
  odd(B.block_of(t)) && ring(ts, spot(t))

def lones(us: +List<B.Tile>, +ts: +List<B.Tile>) -> Bool:
  match us:
    case Nil{}:
      True{}
    case Con{+u, r}:
      lone(ts, u) && lones(r, ts)

def lone_i(b: B.Block, at: Game.Link, r: Game.Rot, o: Maybe<&2, Game.Link>, +ts: +List<B.Tile>, a: Yes(odd(b)), c: Yes(ring(ts, at))) -> Yes(lone(ts, B.outside(b, at, r, o))):
  match at:
    case Game.Link{+x, +y}:
      +d = b
      Pl.and_i(odd(d), ring(ts, Game.Link{x, y}), a, c)

def lones_plus(us: +List<B.Tile>, +vs: +List<B.Tile>, +ts: +List<B.Tile>, +a: Yes(lones(us, ts)), +b: Yes(lones(vs, ts))) -> Yes(lones(O.plus(us, vs), ts)):
  match us:
    case Nil{}:
      b
    case Con{+u, +r}:
      Pl.and_i(lone(ts, u), lones(O.plus(r, vs), ts), Pl.and_l(lone(ts, u), lones(r, ts), a), lones_plus(r, vs, ts, Pl.and_r(lone(ts, u), lones(r, ts), a), b))

def entry_odd(e: B.Entry) -> Bool:
  match e:
    case B.Direct{}:
      True{}
    case B.Pushed{b}:
      odd(b)
    case B.Beamed{b}:
      odd(b)

def belt_entry_odd(a: Bool, +b: B.Block, y: Yes(odd(b))) -> Yes(entry_odd(B.belt_entry(a, b))):
  match a:
    case True{}:
      {==}
    case False{}:
      y

def bridge_entry_odd(a: Bool, +b: B.Block, y: Yes(odd(b))) -> Yes(entry_odd(B.bridge_entry(a, b))):
  match a:
    case True{}:
      y
    case False{}:
      {==}

def entry_of_odd(b: B.Block, a: Bool, +w: Bool, +f: Bool) -> Yes(entry_odd(B.entry_of(b, a, w, f))):
  match b:
    case B.Conveyor{}:
      belt_entry_odd(a, B.Conveyor{}, {==})
    case B.Titanium{}:
      belt_entry_odd(a, B.Titanium{}, {==})
    case B.Armored{}:
      belt_entry_odd(a, B.Armored{}, {==})
    case B.Phase{}:
      bridge_entry_odd(Bool.or(w, f), B.Phase{}, {==})
    case B.Bridge{}:
      bridge_entry_odd(w, B.Bridge{}, {==})
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def entry_kind_odd(s: Maybe<&2, B.Spot>, d: Game.Rot, q: Rate.Rate) -> Yes(entry_odd(B.entry_kind(s, d, q))):
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{b, x, y, r, i, o, ls}}}:
      entry_of_odd(b, P.same_rot(r, B.back(d)), B.no_link(o), B.fast(q))

def one_lone(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{t}:
      lone(ts, t)

def ring1(+ts: +List<B.Tile>, +x: Nat, +y: Nat, +d: Game.Rot, h: Yes(ringed(ts, x, y, d))) -> Yes(ring(ts, B.ahead(x, y, d, 1n))):
  Pl.and_l(ring(ts, B.ahead(x, y, d, 1n)), ring(ts, B.ahead(x, y, d, 2n)) && ring(ts, B.ahead(x, y, d, 3n)), h)

def ring2(+ts: +List<B.Tile>, +x: Nat, +y: Nat, +d: Game.Rot, h: Yes(ringed(ts, x, y, d))) -> Yes(ring(ts, B.ahead(x, y, d, 2n))):
  Pl.and_l(ring(ts, B.ahead(x, y, d, 2n)), ring(ts, B.ahead(x, y, d, 3n)), Pl.and_r(ring(ts, B.ahead(x, y, d, 1n)), ring(ts, B.ahead(x, y, d, 2n)) && ring(ts, B.ahead(x, y, d, 3n)), h))

def ring3(+ts: +List<B.Tile>, +x: Nat, +y: Nat, +d: Game.Rot, h: Yes(ringed(ts, x, y, d))) -> Yes(ring(ts, B.ahead(x, y, d, 3n))):
  Pl.and_r(ring(ts, B.ahead(x, y, d, 2n)), ring(ts, B.ahead(x, y, d, 3n)), Pl.and_r(ring(ts, B.ahead(x, y, d, 1n)), ring(ts, B.ahead(x, y, d, 2n)) && ring(ts, B.ahead(x, y, d, 3n)), h))

def led_lone(e: B.Entry, -s: Maybe<&2, B.Spot>, -k: Nat, +x: Nat, +y: Nat, +d: Game.Rot, -i: M.Item, -q: Rate.Rate, +ts: +List<B.Tile>, h: Yes(entry_odd(e)), +g: Yes(ringed(ts, x, y, d))) ->
    Yes(one_lone(O.led_extra(B.led(e, s, k, x, y, d, i, q)), ts)):
  match e:
    case B.Direct{}:
      {==}
    case B.Pushed{+b}:
      lone_i(b, B.ahead(x, y, d, 1n), B.back(d), None{}, ts, h, ring1(ts, x, y, d, g))
    case B.Beamed{+b}:
      lone_i(b, B.ahead(x, y, d, 2n), B.back(d), Some{Game.Link{x, y}}, ts, h, ring2(ts, x, y, d, g))

def lead_ring(l: B.Lead, +ts: +List<B.Tile>) -> Bool:
  match l:
    case B.Lead{i, e, at, d, q}:
      ring(ts, at)

def led_ring(e: B.Entry, -s: Maybe<&2, B.Spot>, -k: Nat, +x: Nat, +y: Nat, +d: Game.Rot, -i: M.Item, -q: Rate.Rate, +ts: +List<B.Tile>, +g: Yes(ringed(ts, x, y, d))) ->
    Yes(lead_ring(O.led_lead(B.led(e, s, k, x, y, d, i, q)), ts)):
  match e:
    case B.Direct{}:
      ring1(ts, x, y, d, g)
    case B.Pushed{b}:
      ring2(ts, x, y, d, g)
    case B.Beamed{b}:
      ring3(ts, x, y, d, g)

def lones_cons(m: Maybe<&2, B.Tile>, +us: +List<B.Tile>, +ts: +List<B.Tile>, a: Yes(one_lone(m, ts)), b: Yes(lones(us, ts))) -> Yes(lones(B.cons_tile(m, us), ts)):
  match m:
    case None{}:
      b
    case Some{+t}:
      Pl.and_i(lone(ts, t), lones(us, ts), a, b)

def lead_rings(ls: +List<B.Lead>, +ts: +List<B.Tile>) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case Con{l, r}:
      lead_ring(l, ts) && lead_rings(r, ts)

# All inlets, all outlets.
def in_seen(ins: +List<P.Inlet>, +ps: +List<B.Tile>) -> Bool:
  match ins:
    case Nil{}:
      True{}
    case Con{P.Inlet{+x, +y, +d, i, q}, r}:
      ringed(B.shift(ps), 4n+x, 4n+y, d) && in_seen(r, ps)

def out_seen(os: +List<P.Outlet>, +ps: +List<B.Tile>) -> Bool:
  match os:
    case Nil{}:
      True{}
    case Con{P.Outlet{+x, +y, +d}, r}:
      ringed(B.shift(ps), 4n+x, 4n+y, d) && out_seen(r, ps)

def inlets_seen(ins: +List<P.Inlet>, +ps: +List<B.Tile>, +ap: Yes(B.apart(B.shift(ps))), +ok: Yes(B.inlets_ok(ins, ps, B.bounds(ps)))) -> Yes(in_seen(ins, ps)):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +d, +i, +q}, +r}:
      +b = {B.bounds(ps) : B.Bounds}
      +s = {B.find(ps, 0n, x, y) : Maybe<&2, B.Spot>}
      Pl.and_i(ringed(B.shift(ps), 4n+x, 4n+y, d), in_seen(r, ps),
        seen_ring(ps, x, y, d, ap, seen_in(s, b, x, y, d, i, q, Pl.and_l(B.inlet_at(s, b, x, y, d, i, q), B.inlets_ok(r, ps, b), ok))),
        inlets_seen(r, ps, ap, Pl.and_r(B.inlet_at(s, b, x, y, d, i, q), B.inlets_ok(r, ps, b), ok)))

def outlets_seen(os: +List<P.Outlet>, +ps: +List<B.Tile>, +ap: Yes(B.apart(B.shift(ps))), +ok: Yes(B.outlets_ok(os, ps, B.bounds(ps)))) -> Yes(out_seen(os, ps)):
  match os:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +d}, +r}:
      +b = {B.bounds(ps) : B.Bounds}
      +s = {B.find(ps, 0n, x, y) : Maybe<&2, B.Spot>}
      Pl.and_i(ringed(B.shift(ps), 4n+x, 4n+y, d), out_seen(r, ps),
        seen_ring(ps, x, y, d, ap, seen_out(s, b, x, y, d, Pl.and_l(B.outlet_at(s, b, x, y, d), B.outlets_ok(r, ps, b), ok))),
        outlets_seen(r, ps, ap, Pl.and_r(B.outlet_at(s, b, x, y, d), B.outlets_ok(r, ps, b), ok)))

def extra_lone(ins: +List<P.Inlet>, +ps: +List<B.Tile>, +k: Nat, +h: Yes(in_seen(ins, ps))) -> Yes(lones(B.extra_of(B.leads(ins, B.shift(ps), k)), B.shift(ps))):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +d, +i, +q}, +r}:
      +ts = {B.shift(ps) : +List<B.Tile>}
      +l = {O.lead1(ts, k, x, y, d, i, q) : B.Led}
      %Equal.sym(+List<B.Tile>, B.extra_of(B.join(l, k, B.leads(r, ts, B.next(l, k)))), B.cons_tile(O.led_extra(l), B.extra_of(B.leads(r, ts, B.next(l, k)))),
        O.join_extra(l, k, B.leads(r, ts, B.next(l, k)))) : Yes(lones(_, ts))
      lones_cons(O.led_extra(l), B.extra_of(B.leads(r, ts, B.next(l, k))), ts,
        led_lone(B.entry_kind(B.find(ts, 0n, 4n+x, 4n+y), d, q), B.find(ts, 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, d, i, q, ts,
          entry_kind_odd(B.find(ts, 0n, 4n+x, 4n+y), d, q), Pl.and_l(ringed(ts, 4n+x, 4n+y, d), in_seen(r, ps), h)),
        extra_lone(r, ps, B.next(l, k), Pl.and_r(ringed(ts, 4n+x, 4n+y, d), in_seen(r, ps), h)))

def leads_ring(ins: +List<P.Inlet>, +ps: +List<B.Tile>, +k: Nat, +h: Yes(in_seen(ins, ps))) -> Yes(lead_rings(B.leads_of(B.leads(ins, B.shift(ps), k)), B.shift(ps))):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +d, +i, +q}, +r}:
      +ts = {B.shift(ps) : +List<B.Tile>}
      +l = {O.lead1(ts, k, x, y, d, i, q) : B.Led}
      %Equal.sym(+List<B.Lead>, B.leads_of(B.join(l, k, B.leads(r, ts, B.next(l, k)))), O.led_lead(l) <> B.leads_of(B.leads(r, ts, B.next(l, k))),
        O.join_leads(l, k, B.leads(r, ts, B.next(l, k)))) : Yes(lead_rings(_, ts))
      Pl.and_i(lead_ring(O.led_lead(l), ts), lead_rings(B.leads_of(B.leads(r, ts, B.next(l, k))), ts),
        led_ring(B.entry_kind(B.find(ts, 0n, 4n+x, 4n+y), d, q), B.find(ts, 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, d, i, q, ts, Pl.and_l(ringed(ts, 4n+x, 4n+y, d), in_seen(r, ps), h)),
        leads_ring(r, ps, B.next(l, k), Pl.and_r(ringed(ts, 4n+x, 4n+y, d), in_seen(r, ps), h)))

def keep_ring(b: Bool, +l: B.Lead, +r: +List<B.Lead>, +ts: +List<B.Tile>, a: Yes(lead_ring(l, ts)), c: Yes(lead_rings(r, ts))) -> Yes(lead_rings(B.keep(b, l, r), ts)):
  match b:
    case True{}:
      Pl.and_i(lead_ring(l, ts), lead_rings(r, ts), a, c)
    case False{}:
      c

def group_ring(ls: +List<B.Lead>, +i: M.Item, +w: Bool, +ts: +List<B.Tile>, +h: Yes(lead_rings(ls, ts))) -> Yes(lead_rings(B.group(ls, i, w), ts)):
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +r}:
      keep_ring(Bool.not(Bool.xor(M.same_item(B.lead_item(l), i), w)), l, B.group(r, i, w), ts, Pl.and_l(lead_ring(l, ts), lead_rings(r, ts), h),
        group_ring(r, i, w, ts, Pl.and_r(lead_ring(l, ts), lead_rings(r, ts), h)))

def append_ring(ls: +List<B.Lead>, +ms: +List<B.Lead>, +ts: +List<B.Tile>, +a: Yes(lead_rings(ls, ts)), b: Yes(lead_rings(ms, ts))) -> Yes(lead_rings(List.append(&2, B.Lead, ls, ms), ts)):
  match ls:
    case Nil{}:
      b
    case Con{+l, +r}:
      Pl.and_i(lead_ring(l, ts), lead_rings(List.append(&2, B.Lead, r, ms), ts), Pl.and_l(lead_ring(l, ts), lead_rings(r, ts), a),
        append_ring(r, ms, ts, Pl.and_r(lead_ring(l, ts), lead_rings(r, ts), a), b))

def grouped_ring(+ls: +List<B.Lead>, +ts: +List<B.Tile>, +h: Yes(lead_rings(ls, ts))) -> Yes(lead_rings(B.grouped(ls), ts)):
  append_ring(B.group(ls, B.first_item(ls), True{}), B.group(ls, B.first_item(ls), False{}), ts, group_ring(ls, B.first_item(ls), True{}, ts, h), group_ring(ls, B.first_item(ls), False{}, ts, h))

def backs_lone(ls: +List<B.Lead>, +ts: +List<B.Tile>, +h: Yes(lead_rings(ls, ts))) -> Yes(lones(B.backs(ls), ts)):
  match ls:
    case Nil{}:
      {==}
    case Con{B.Lead{i, e, +at, +d, q}, +r}:
      Pl.and_i(lone(ts, B.outside(B.Conveyor{}, at, d, None{})), lones(B.backs(r), ts), lone_i(B.Conveyor{}, at, d, None{}, ts, {==}, Pl.and_l(ring(ts, at), lead_rings(r, ts), h)),
        backs_lone(r, ts, Pl.and_r(ring(ts, at), lead_rings(r, ts), h)))

def drain_lone(b: Bool, +x: Nat, +y: Nat, +d: Game.Rot, r: B.Drains, +ts: +List<B.Tile>, +g: Yes(ringed(ts, x, y, d)), a: Yes(lones(B.drain_extra(r), ts))) -> Yes(lones(B.drain_extra(B.drain(b, x, y, d, r)), ts)):
  match b r:
    case True{} B.Drains{es, vs}:
      a
    case False{} B.Drains{+es, vs}:
      Pl.and_i(lone(ts, B.outside(B.Conveyor{}, B.ahead(x, y, d, 1n), d, None{})), lones(es, ts), lone_i(B.Conveyor{}, B.ahead(x, y, d, 1n), d, None{}, ts, {==}, ring1(ts, x, y, d, g)), a)

def void_lone(b: Bool, +x: Nat, +y: Nat, +d: Game.Rot, r: B.Drains, +ts: +List<B.Tile>, +g: Yes(ringed(ts, x, y, d)), a: Yes(lones(B.voids_of(r), ts))) -> Yes(lones(B.voids_of(B.drain(b, x, y, d, r)), ts)):
  match b r:
    case True{} B.Drains{es, +vs}:
      Pl.and_i(lone(ts, B.outside(B.Void{}, B.ahead(x, y, d, 1n), d, None{})), lones(vs, ts), lone_i(B.Void{}, B.ahead(x, y, d, 1n), d, None{}, ts, {==}, ring1(ts, x, y, d, g)), a)
    case False{} B.Drains{es, +vs}:
      Pl.and_i(lone(ts, B.outside(B.Void{}, B.ahead(x, y, d, 2n), d, None{})), lones(vs, ts), lone_i(B.Void{}, B.ahead(x, y, d, 2n), d, None{}, ts, {==}, ring2(ts, x, y, d, g)), a)

def drains_lone(os: +List<P.Outlet>, +ps: +List<B.Tile>, +h: Yes(out_seen(os, ps))) -> Yes(lones(B.drain_extra(B.drains(os, B.shift(ps))), B.shift(ps))):
  match os:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +d}, +r}:
      +ts = {B.shift(ps) : +List<B.Tile>}
      drain_lone(B.faces_out(B.find(ts, 0n, 4n+x, 4n+y), d), 4n+x, 4n+y, d, B.drains(r, ts), ts, Pl.and_l(ringed(ts, 4n+x, 4n+y, d), out_seen(r, ps), h),
        drains_lone(r, ps, Pl.and_r(ringed(ts, 4n+x, 4n+y, d), out_seen(r, ps), h)))

def voids_lone(os: +List<P.Outlet>, +ps: +List<B.Tile>, +h: Yes(out_seen(os, ps))) -> Yes(lones(B.voids_of(B.drains(os, B.shift(ps))), B.shift(ps))):
  match os:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +d}, +r}:
      +ts = {B.shift(ps) : +List<B.Tile>}
      void_lone(B.faces_out(B.find(ts, 0n, 4n+x, 4n+y), d), 4n+x, 4n+y, d, B.drains(r, ts), ts, Pl.and_l(ringed(ts, 4n+x, 4n+y, d), out_seen(r, ps), h),
        voids_lone(r, ps, Pl.and_r(ringed(ts, 4n+x, 4n+y, d), out_seen(r, ps), h)))

def outer_lone(+ins: +List<P.Inlet>, +os: +List<P.Outlet>, +ps: +List<B.Tile>, +a: Yes(in_seen(ins, ps)), +b: Yes(out_seen(os, ps))) -> Yes(lones(O.outer(ins, os, B.shift(ps)), B.shift(ps))):
  +ts = {B.shift(ps) : +List<B.Tile>}
  +ld = {B.leads(ins, ts, B.tlen(ts)) : B.Leads}
  +bs = {B.backs(B.grouped(B.leads_of(ld))) : +List<B.Tile>}
  +vs = {B.voids_of(B.drains(os, ts)) : +List<B.Tile>}
  +ds = {B.drain_extra(B.drains(os, ts)) : +List<B.Tile>}
  lones_plus(B.extra_of(ld), O.plus(ds, O.plus(bs, vs)), ts, extra_lone(ins, ps, B.tlen(ts), a),
    lones_plus(ds, O.plus(bs, vs), ts, drains_lone(os, ps, b),
      lones_plus(bs, vs, ts, backs_lone(B.grouped(B.leads_of(ld)), ts, grouped_ring(B.leads_of(ld), ts, leads_ring(ins, ps, B.tlen(ts), a))), voids_lone(os, ps, b))))

# ---- No outside block carries anything ----

def odd_role(k: Role) -> Bool:
  match k:
    case Belt{}:
      True{}
    case Beam{}:
      True{}
    case End{}:
      True{}
    case Sink{}:
      True{}
    case o:
      False{}

def odd_link(w: Maybe<&2, B.Way>) -> Yes(odd_role(kind_link(w))):
  match w:
    case None{}:
      {==}
    case Some{x}:
      {==}

def odd_kind(b: B.Block, d: B.Dock, w: Maybe<&2, B.Way>, y: Yes(odd(b))) -> Yes(odd_role(role(b, d, w))):
  match b:
    case B.Smelter{}:
      Empty.absurd(Yes(odd_role(role(B.Smelter{}, d, w))), A.false_true(y))
    case B.Node{}:
      Empty.absurd(Yes(odd_role(role(B.Node{}, d, w))), A.false_true(y))
    case B.Plastanium{}:
      Empty.absurd(Yes(odd_role(role(B.Plastanium{}, d, w))), A.false_true(y))
    case B.Junction{}:
      Empty.absurd(Yes(odd_role(role(B.Junction{}, d, w))), A.false_true(y))
    case B.Sorter{}:
      Empty.absurd(Yes(odd_role(role(B.Sorter{}, d, w))), A.false_true(y))
    case B.Inverted{}:
      Empty.absurd(Yes(odd_role(role(B.Inverted{}, d, w))), A.false_true(y))
    case B.Router{}:
      Empty.absurd(Yes(odd_role(role(B.Router{}, d, w))), A.false_true(y))
    case B.Distributor{}:
      Empty.absurd(Yes(odd_role(role(B.Distributor{}, d, w))), A.false_true(y))
    case B.Overflow{}:
      Empty.absurd(Yes(odd_role(role(B.Overflow{}, d, w))), A.false_true(y))
    case B.Underflow{}:
      Empty.absurd(Yes(odd_role(role(B.Underflow{}, d, w))), A.false_true(y))
    case B.Unloader{}:
      Empty.absurd(Yes(odd_role(role(B.Unloader{}, d, w))), A.false_true(y))
    case B.Driver{}:
      Empty.absurd(Yes(odd_role(role(B.Driver{}, d, w))), A.false_true(y))
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Void{}:
      {==}
    case B.Bridge{}:
      odd_link(w)
    case B.Phase{}:
      odd_link(w)

def odd_kd(m: Site, +i: Nat, +p: B.Tile, y: Yes(odd(B.block_of(p)))) -> Yes(odd_role(kd(m, i, p))):
  match m:
    case Site{+all, ds}:
      odd_kind(B.block_of(p), B.dock_at(ds, Some{i}), B.link_way(all, p), y)

def odd_size(b: B.Block, y: Yes(odd(b))) -> {B.size(b) == 1n : Nat}:
  match b:
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Void{}:
      {==}
    case B.Smelter{}:
      Empty.absurd({2n == 1n : Nat}, A.false_true(y))
    case B.Distributor{}:
      Empty.absurd({2n == 1n : Nat}, A.false_true(y))
    case B.Driver{}:
      Empty.absurd({3n == 1n : Nat}, A.false_true(y))

def odd_plain(b: B.Block, y: Yes(odd(b))) -> Yes(Bool.not(O.smelts(b))):
  match b:
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}
    case B.Smelter{}:
      y

# Nothing can both take raw items from such a block and hand silicon to it.
def once(k: Role, r: Game.Rot, o: B.Sides, u: Bool, m: Maybe<&2, Game.Rot>, e: Yes(odd_role(k)), a: Yes(out(k, r, o, u, m)), b: Yes(inn(k, r, m))) -> Empty:
  match k r m:
    case Belt{} r None{}:
      A.false_true(a)
    case Belt{} Game.East{} Some{Game.East{}}:
      A.false_true(b)
    case Belt{} Game.East{} Some{Game.North{}}:
      A.false_true(a)
    case Belt{} Game.East{} Some{Game.West{}}:
      A.false_true(a)
    case Belt{} Game.East{} Some{Game.South{}}:
      A.false_true(a)
    case Belt{} Game.North{} Some{Game.East{}}:
      A.false_true(a)
    case Belt{} Game.North{} Some{Game.North{}}:
      A.false_true(b)
    case Belt{} Game.North{} Some{Game.West{}}:
      A.false_true(a)
    case Belt{} Game.North{} Some{Game.South{}}:
      A.false_true(a)
    case Belt{} Game.West{} Some{Game.East{}}:
      A.false_true(a)
    case Belt{} Game.West{} Some{Game.North{}}:
      A.false_true(a)
    case Belt{} Game.West{} Some{Game.West{}}:
      A.false_true(b)
    case Belt{} Game.West{} Some{Game.South{}}:
      A.false_true(a)
    case Belt{} Game.South{} Some{Game.East{}}:
      A.false_true(a)
    case Belt{} Game.South{} Some{Game.North{}}:
      A.false_true(a)
    case Belt{} Game.South{} Some{Game.West{}}:
      A.false_true(a)
    case Belt{} Game.South{} Some{Game.South{}}:
      A.false_true(b)
    case Oven{} r m:
      A.false_true(e)
    case Open{} r m:
      A.false_true(e)
    case Beam{} r None{}:
      A.false_true(a)
    case Beam{} r Some{d}:
      A.false_true(a)
    case End{} r None{}:
      A.false_true(b)
    case End{} r Some{d}:
      A.false_true(b)
    case Load{} r m:
      A.false_true(e)
    case Haul{} r m:
      A.false_true(e)
    case Drop{} r m:
      A.false_true(e)
    case Sink{} r None{}:
      A.false_true(a)
    case Sink{} r Some{d}:
      A.false_true(a)
    case Dead{} r m:
      A.false_true(e)

def none_most(kq: Role, a: Bool, b: Bool, na: Yes(is_oven(kq)) -> Yes(a) -> Empty, nb: Yes(is_oven(kq)) -> Yes(b) -> Empty, no: Yes(is_open(kq)) -> Yes(a) -> Yes(b) -> Empty) -> {weight(kq, a, b) == 0n : Nat}:
  match kq a b:
    case Belt{} a b:
      {==}
    case Beam{} a b:
      {==}
    case End{} a b:
      {==}
    case Load{} a b:
      {==}
    case Haul{} a b:
      {==}
    case Drop{} a b:
      {==}
    case Sink{} a b:
      {==}
    case Dead{} a b:
      {==}
    case Oven{} a True{}:
      Empty.absurd({weight(Oven{}, a, True{}) == 0n : Nat}, nb({==}, {==}))
    case Oven{} True{} False{}:
      Empty.absurd({3n == 0n : Nat}, na({==}, {==}))
    case Oven{} False{} False{}:
      {==}
    case Open{} True{} True{}:
      Empty.absurd({3n == 0n : Nat}, no({==}, {==}, {==}))
    case Open{} True{} False{}:
      {==}
    case Open{} False{} True{}:
      {==}
    case Open{} False{} False{}:
      {==}

def oven_sm(b: B.Block, +d: B.Dock, +w: Maybe<&2, B.Way>, y: Yes(is_oven(role(b, d, w)))) -> Yes(O.smelts(b)):
  match b:
    case B.Node{}:
      Empty.absurd(Yes(O.smelts(B.Node{})), A.false_true(y))
    case B.Conveyor{}:
      Empty.absurd(Yes(O.smelts(B.Conveyor{})), A.false_true(y))
    case B.Titanium{}:
      Empty.absurd(Yes(O.smelts(B.Titanium{})), A.false_true(y))
    case B.Armored{}:
      Empty.absurd(Yes(O.smelts(B.Armored{})), A.false_true(y))
    case B.Junction{}:
      Empty.absurd(Yes(O.smelts(B.Junction{})), A.false_true(y))
    case B.Sorter{}:
      Empty.absurd(Yes(O.smelts(B.Sorter{})), A.false_true(y))
    case B.Inverted{}:
      Empty.absurd(Yes(O.smelts(B.Inverted{})), A.false_true(y))
    case B.Router{}:
      Empty.absurd(Yes(O.smelts(B.Router{})), A.false_true(y))
    case B.Distributor{}:
      Empty.absurd(Yes(O.smelts(B.Distributor{})), A.false_true(y))
    case B.Overflow{}:
      Empty.absurd(Yes(O.smelts(B.Overflow{})), A.false_true(y))
    case B.Underflow{}:
      Empty.absurd(Yes(O.smelts(B.Underflow{})), A.false_true(y))
    case B.Unloader{}:
      Empty.absurd(Yes(O.smelts(B.Unloader{})), A.false_true(y))
    case B.Driver{}:
      Empty.absurd(Yes(O.smelts(B.Driver{})), A.false_true(y))
    case B.Void{}:
      Empty.absurd(Yes(O.smelts(B.Void{})), A.false_true(y))
    case B.Smelter{}:
      {==}
    case B.Bridge{}:
      Empty.absurd(Yes(False{}), yes_no(heavy(kind_link(w)), oven_heavy(kind_link(w), y), light_link(w)))
    case B.Phase{}:
      Empty.absurd(Yes(False{}), yes_no(heavy(kind_link(w)), oven_heavy(kind_link(w), y), light_link(w)))
    case B.Plastanium{}:
      Empty.absurd(Yes(False{}), yes_no(heavy(kind_dock(d)), oven_heavy(kind_dock(d), y), light_dock(d)))

def kd_sm(m: Site, +j: Nat, +q: B.Tile, y: Yes(is_oven(kd(m, j, q)))) -> Yes(O.sm(q)):
  match m:
    case Site{+all, ds}:
      oven_sm(B.block_of(q), B.dock_at(ds, Some{j}), B.link_way(all, q), y)

def not_lt_go(+i: Nat, +n: Nat, e: {Nat.is_lt(i, n) == False{} : Bool}, c: Yes(Nat.is_le(n, i)) | Yes(Nat.is_lt(i, n))) -> Yes(Nat.is_le(n, i)):
  match c:
    case Inl{y}:
      y
    case Inr{y}:
      Empty.absurd(Yes(Nat.is_le(n, i)), A.false_true(Equal.trans(Bool, False{}, Nat.is_lt(i, n), True{}, Equal.sym(Bool, Nat.is_lt(i, n), False{}, e), y)))

def open_heavy(k: Role, y: Yes(is_open(k))) -> Yes(heavy(k)):
  match k:
    case Belt{}:
      y
    case Oven{}:
      {==}
    case Open{}:
      {==}
    case Beam{}:
      y
    case End{}:
      y
    case Load{}:
      y
    case Haul{}:
      y
    case Drop{}:
      y
    case Sink{}:
      y
    case Dead{}:
      y

def not_lt(+i: Nat, +n: Nat, e: {Nat.is_lt(i, n) == False{} : Bool}) -> Yes(Nat.is_le(n, i)):
  not_lt_go(i, n, e, A.le_or_gt(n, i))

def lone_at(us: +List<B.Tile>, +ts: +List<B.Tile>, j: Nat, +q: B.Tile, h: Here(us, j, q), +a: Yes(lones(us, ts))) -> Yes(lone(ts, q)):
  match us j:
    case Nil{} j:
      Empty.absurd(Yes(lone(ts, q)), none_some(q, h))
    case Con{+u, +r} 0n:
      %some_is(u, q, h) : Yes(lone(ts, _))
      Pl.and_l(lone(ts, u), lones(r, ts), a)
    case Con{+u, +r} 1n+k:
      lone_at(r, ts, k, q, h, Pl.and_r(lone(ts, u), lones(r, ts), a))

# A block of the whole list: a smelter of it is one of the print.
def off_at(ts: +List<B.Tile>, +us: +List<B.Tile>, +ps: +List<B.Tile>, j: Nat, +q: B.Tile, +x: Nat, +y: Nat, h: Here(O.plus(ts, us), j, q), +a: Yes(lones(us, ps)), +f: Yes(free(ts, x, y))) -> Yes(Bool.not(O.sm(q) && B.covers(q, x, y))):
  match ts j:
    case Nil{} j:
      not_i(O.sm(q) && B.covers(q, x, y), z => yes_no(O.sm(q), Pl.and_l(O.sm(q), B.covers(q, x, y), z),
        odd_plain(B.block_of(q), Pl.and_l(odd(B.block_of(q)), ring(ps, spot(q)), lone_at(us, ps, j, q, h, a)))))
    case Con{+t, +r} 0n:
      %some_is(t, q, h) : Yes(Bool.not(O.sm(_) && B.covers(_, x, y)))
      Pl.and_l(Bool.not(O.sm(t) && B.covers(t, x, y)), free(r, x, y), f)
    case Con{+t, +r} 1n+k:
      off_at(r, us, ps, k, q, x, y, h, a, Pl.and_r(Bool.not(O.sm(t) && B.covers(t, x, y)), free(r, x, y), f))

def late(ts: +List<B.Tile>, +us: +List<B.Tile>, +ps: +List<B.Tile>, i: Nat, +p: B.Tile, h: Here(O.plus(ts, us), i, p), +a: Yes(lones(us, ps)), l: Yes(Nat.is_le(B.tlen(ts), i))) -> Yes(lone(ps, p)):
  match ts i:
    case Nil{} i:
      lone_at(us, ps, i, p, h, a)
    case Con{t, r} 0n:
      Empty.absurd(Yes(lone(ps, p)), A.false_true(l))
    case Con{t, r} 1n+k:
      late(r, us, ps, k, p, h, a, l)

# The four cells around an outside block.
def ring_go(+ts: +List<B.Tile>, +x: Nat, +y: Nat, d: Game.Rot, a: Yes(free(ts, Nat.add(x, 1n), y)), b: Yes(free(ts, x, Nat.add(y, 1n))), c: Yes(free(ts, A.pred(x), y)), e: Yes(free(ts, x, A.pred(y)))) -> Yes(free(ts, cx(d, x, 1n, 0n), cy(d, y, 1n, 0n))):
  match d:
    case Game.East{}:
      a
    case Game.North{}:
      b
    case Game.West{}:
      c
    case Game.South{}:
      e

def ring_cell(+ts: +List<B.Tile>, +x: Nat, +y: Nat, d: Game.Rot, +h: Yes(ring(ts, Game.Link{x, y}))) -> Yes(free(ts, cx(d, x, 1n, 0n), cy(d, y, 1n, 0n))):
  +a = {free(ts, Nat.add(x, 1n), y) : Bool}
  +b = {free(ts, x, Nat.add(y, 1n)) : Bool}
  +c = {free(ts, A.pred(x), y) : Bool}
  +e = {free(ts, x, A.pred(y)) : Bool}
  ring_go(ts, x, y, d, Pl.and_l(a, b, Pl.and_l(a && b, c && e, h)), Pl.and_r(a, b, Pl.and_l(a && b, c && e, h)), Pl.and_l(c, e, Pl.and_r(a && b, c && e, h)), Pl.and_r(c, e, Pl.and_r(a && b, c && e, h)))

def cells_first(-d: Game.Rot, -px: Nat, -py: Nat, -qx: Nat, -qy: Nat, -r: Nat, c: Cells(d, px, py, 1n, qx, qy, r)) -> Yes(cell_in(qx, qy, r, cx(d, px, 1n, 0n), cy(d, py, 1n, 0n))):
  match c:
    case Inl{y}:
      y
    case Inr{(k, y)}:
      Empty.absurd(Yes(cell_in(qx, qy, r, cx(d, px, 1n, 0n), cy(d, py, 1n, 0n))), A.false_true(k))

def a_dir(m: Maybe<&2, Game.Rot>, y: Yes(B.is_side(m))) -> &d:Game.Rot -> Yes(is_dir(m, d)):
  match m:
    case None{}:
      Empty.absurd(&d:Game.Rot -> Yes(False{}), A.false_true(y))
    case Some{+d}:
      (d, same_rot_refl(d))

def touch_cell(+px: Nat, +py: Nat, +s: Nat, +e: {s == 1n : Nat}, +qx: Nat, +qy: Nat, +r: Nat, +zr: Yes(Nat.is_lt(0n, r)), z: &d:Game.Rot -> Yes(is_dir(side_of(px, py, s, qx, qy, r), d))) ->
    &d:Game.Rot -> Yes(cell_in(qx, qy, r, cx(d, px, 1n, 0n), cy(d, py, 1n, 0n))):
  (+d, y) = z
  (d, cells_first(d, px, py, qx, qy, r, cells_of(px, py, 1n, qx, qy, r, zr, {==}, d, (%e : Yes(is_dir(side_of(px, py, _, qx, qy, r), d))
    y))))

def cell_clash(+ts: +List<B.Tile>, +us: +List<B.Tile>, +px: Nat, +py: Nat, +j: Nat, +qb: B.Block, +qx: Nat, +qy: Nat, +qr: Game.Rot, +qi: Maybe<&2, M.Item>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>,
    +h: Here(O.plus(ts, us), j, B.Tile{qb, qx, qy, qr, qi, qt, ql}), +a: Yes(lones(us, ts)), +g: Yes(ring(ts, Game.Link{px, py})), +sq: Yes(O.smelts(qb)), z: &d:Game.Rot -> Yes(cell_in(qx, qy, B.size(qb), cx(d, px, 1n, 0n), cy(d, py, 1n, 0n)))) -> Empty:
  (+d, y) = z
  +q = {B.Tile{qb, qx, qy, qr, qi, qt, ql} : B.Tile}
  yes_no(O.sm(q) && B.covers(q, cx(d, px, 1n, 0n), cy(d, py, 1n, 0n)), Pl.and_i(O.sm(q), B.covers(q, cx(d, px, 1n, 0n), cy(d, py, 1n, 0n)), sq, y),
    off_at(ts, us, ts, j, q, cx(d, px, 1n, 0n), cy(d, py, 1n, 0n), h, a, ring_cell(ts, px, py, d, g)))

def no_touch(+ts: +List<B.Tile>, +us: +List<B.Tile>, p: B.Tile, +j: Nat, q: B.Tile, +h: Here(O.plus(ts, us), j, q), +a: Yes(lones(us, ts)), +l: Yes(lone(ts, p)), +sq: Yes(O.sm(q)), +y: Yes(O.side(p, q))) -> Empty:
  match p:
    case B.Tile{+pb, +px, +py, pr, pi, pt, pl}:
      match q:
        case B.Tile{+qb, +qx, +qy, +qr, +qi, +qt, +ql}:
          cell_clash(ts, us, px, py, j, qb, qx, qy, qr, qi, qt, ql, h, a, Pl.and_r(odd(pb), ring(ts, Game.Link{px, py}), l), sq,
            touch_cell(px, py, B.size(pb), odd_size(pb, Pl.and_l(odd(pb), ring(ts, Game.Link{px, py}), l)), qx, qy, B.size(qb), O.size_pos(qb), a_dir(side_of(px, py, B.size(pb), qx, qy, B.size(qb)), y)))

def raw_touch(+ts: +List<B.Tile>, +us: +List<B.Tile>, +ds: +List<B.Dock>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(O.plus(ts, us), i, p), +o: Yes(lones(us, ts)), +l: Yes(lone(ts, p)), +k: Nat, +q: B.Tile, +b: Here(O.plus(ts, us), k, q), +h: Yes(is_oven(kd(Site{O.plus(ts, us), ds}, k, q))), y: Yes(is_it(source(World{Site{O.plus(ts, us), ds}, n, rs, ls}, k, q), i))) -> Empty:
  +m = {Site{O.plus(ts, us), ds} : Site}
  no_touch(ts, us, p, k, q, b, o, l, kd_sm(m, k, q, h), out_side(kd(m, i, p), B.rot_of(p), open_at(m, i), is_unl(B.block_of(q)), B.touching(p, q), out_step(m, n, rs, ls, i, p, a, k, q, b, oven_heavy(kd(m, k, q), h), y)))

def way_touch(+ts: +List<B.Tile>, +us: +List<B.Tile>, +ds: +List<B.Dock>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(O.plus(ts, us), i, p), +o: Yes(lones(us, ts)), +l: Yes(lone(ts, p)), +k: Nat, +q: B.Tile, +b: Here(O.plus(ts, us), k, q), +h: Yes(is_oven(kd(Site{O.plus(ts, us), ds}, k, q))), y: Yes(is_it(way_out(World{Site{O.plus(ts, us), ds}, n, rs, ls}, k, q), i))) -> Empty:
  +m = {Site{O.plus(ts, us), ds} : Site}
  no_touch(ts, us, p, k, q, b, o, l, kd_sm(m, k, q, h), inn_side(kd(m, i, p), B.rot_of(p), B.touching(p, q), in_step(m, n, rs, ls, i, p, a, k, q, oven_heavy(kd(m, k, q), h), y)))

def both_touch(+ts: +List<B.Tile>, +us: +List<B.Tile>, +ds: +List<B.Dock>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(O.plus(ts, us), i, p), +o: Yes(lones(us, ts)), +l: Yes(lone(ts, p)), +k: Nat, +q: B.Tile, +b: Here(O.plus(ts, us), k, q), +h: Yes(is_open(kd(Site{O.plus(ts, us), ds}, k, q))), y: Yes(is_it(source(World{Site{O.plus(ts, us), ds}, n, rs, ls}, k, q), i)), z: Yes(is_it(way_out(World{Site{O.plus(ts, us), ds}, n, rs, ls}, k, q), i))) -> Empty:
  +m = {Site{O.plus(ts, us), ds} : Site}
  once(kd(m, i, p), B.rot_of(p), open_at(m, i), is_unl(B.block_of(q)), B.touching(p, q), odd_kd(m, i, p, Pl.and_l(odd(B.block_of(p)), ring(ts, spot(p)), l)), out_step(m, n, rs, ls, i, p, a, k, q, b, open_heavy(kd(m, k, q), h), y),
    in_step(m, n, rs, ls, i, p, a, k, q, open_heavy(kd(m, k, q), h), z))

def stray_sum(+ts: +List<B.Tile>, +us: +List<B.Tile>, +ds: +List<B.Dock>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(O.plus(ts, us), i, p), +o: Yes(lones(us, ts)), +l: Yes(lone(ts, p)),
    js: +List<B.Tile>, +k: Nat, +s: {O.from(O.plus(ts, us), k) == js : +List<B.Tile>}) -> {hung(World{Site{O.plus(ts, us), ds}, n, rs, ls}, i, js, k) == 0n : Nat}:
  match js:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      +m = {Site{O.plus(ts, us), ds} : Site}
      +b = {O.here(O.plus(ts, us), k, q, r, s) : Here(O.plus(ts, us), k, q)}
      %Equal.sym(Nat, wt(World{Site{O.plus(ts, us), ds}, n, rs, ls}, i, k, q), 0n, none_most(kd(m, k, q), is_it(source(World{Site{O.plus(ts, us), ds}, n, rs, ls}, k, q), i), is_it(way_out(World{Site{O.plus(ts, us), ds}, n, rs, ls}, k, q), i),
        h => y => raw_touch(ts, us, ds, n, rs, ls, i, p, a, o, l, k, q, b, h, y), h => y => way_touch(ts, us, ds, n, rs, ls, i, p, a, o, l, k, q, b, h, y), h => y => z => both_touch(ts, us, ds, n, rs, ls, i, p, a, o, l, k, q, b, h, y, z))) : {Nat.add(_, hung(World{Site{O.plus(ts, us), ds}, n, rs, ls}, i, r, 1n+k)) == 0n : Nat}
      stray_sum(ts, us, ds, n, rs, ls, i, p, a, o, l, r, 1n+k, O.next(O.plus(ts, us), k, q, r, s))

def bare_one(b: Bool, +ts: +List<B.Tile>, +us: +List<B.Tile>, +ds: +List<B.Dock>, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +p: B.Tile, +a: Here(O.plus(ts, us), i, p), +o: Yes(lones(us, ts)), +e: {Nat.is_lt(i, B.tlen(ts)) == b : Bool}) ->
    Yes(b || Nat.is_eq(hung(World{Site{O.plus(ts, us), ds}, B.tlen(ts), rs, ls}, i, O.plus(ts, us), 0n), 0n)):
  match b:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Nat, hung(World{Site{O.plus(ts, us), ds}, B.tlen(ts), rs, ls}, i, O.plus(ts, us), 0n), 0n, stray_sum(ts, us, ds, B.tlen(ts), rs, ls, i, p, a, o, late(ts, us, ts, i, p, a, o, not_lt(i, B.tlen(ts), e)), O.plus(ts, us), 0n, {==})) : Yes(Nat.is_eq(_, 0n))
      {==}

def all_bare(+ts: +List<B.Tile>, +us: +List<B.Tile>, +ds: +List<B.Dock>, +rs: +List<Nat>, +ls: +List<Nat>, +o: Yes(lones(us, ts)), ks: +List<B.Tile>, +k: Nat, +s: {O.from(O.plus(ts, us), k) == ks : +List<B.Tile>}) ->
    Yes(each(~World, ~bare, World{Site{O.plus(ts, us), ds}, B.tlen(ts), rs, ls}, ks, k)):
  match ks:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      Pl.and_i(bare(World{Site{O.plus(ts, us), ds}, B.tlen(ts), rs, ls}, k, t), each(~World, ~bare, World{Site{O.plus(ts, us), ds}, B.tlen(ts), rs, ls}, r, 1n+k), bare_one(Nat.is_lt(k, B.tlen(ts)), ts, us, ds, rs, ls, k, t, O.here(O.plus(ts, us), k, t, r, s), o, {==}),
        all_bare(ts, us, ds, rs, ls, o, r, 1n+k, O.next(O.plus(ts, us), k, t, r, s)))
# ---- The parts of the machine and their marks ----

def nom() -> M.Timing:
  M.Nominal{}

# Block i's part, before the plastanium conveyors are put in.
def part0(+pl: +List<B.Tile>, +on: +List<Bool>, +os: +List<B.Row>, +i: Nat, +t: B.Tile) -> B.Part:
  B.part_of(B.block_of(t), B.rot_of(t), B.set_of(t), t, M.Nominal{}, pl, i, B.bool_at(on, i), B.permute(B.row_at(os, i), B.near(pl, 0n, t)))

def rings0(+pl: +List<B.Tile>, +os: +List<B.Row>) -> +List<B.Ring>:
  B.rings(pl, 0n, pl, os)

def docks0(+pl: +List<B.Tile>, +os: +List<B.Row>) -> +List<B.Dock>:
  B.docks_of(B.docks(pl, os))

def part1(+pl: +List<B.Tile>, +os: +List<B.Row>, +i: Nat, p: B.Part) -> B.Part:
  B.stacked(B.is_tray(pl, Some{i}), p, B.dock_at(docks0(pl, os), Some{i}), B.pick4(B.four(B.ring_at(rings0(pl, os), i)), B.rot_at(pl, Some{i})), B.ring_at(rings0(pl, os), i))

def piece(any: Bool, +pl: +List<B.Tile>, +os: +List<B.Row>, +i: Nat, p: B.Part) -> B.Part:
  match any:
    case True{}:
      part1(pl, os, i, p)
    case False{}:
      p

def get_part(ps: +List<B.Tile>, +k: Nat, +pl: +List<B.Tile>, +on: +List<Bool>, +os: +List<B.Row>, i: Nat, +t: B.Tile, h: Here(ps, i, t)) ->
    {List.get(&2, B.Part, B.parts(ps, k, pl, M.Nominal{}, on, os), i) == Some{part0(pl, on, os, Nat.add(i, k), t)} : Maybe<&2, B.Part>}:
  match ps i:
    case Nil{} i:
      Empty.absurd({None{} == Some{part0(pl, on, os, Nat.add(i, k), t)} : Maybe<&2, B.Part>}, none_some(t, h))
    case Con{+u, +r} 0n:
      %some_is(u, t, h) : {List.get(&2, B.Part, B.parts(u <> r, k, pl, M.Nominal{}, on, os), 0n) == Some{part0(pl, on, os, k, _)} : Maybe<&2, B.Part>}
      {==}
    case Con{+u, +r} 1n++p:
      %A.add_succ(p, k) : {List.get(&2, B.Part, B.parts(u <> r, k, pl, M.Nominal{}, on, os), 1n+p) == Some{part0(pl, on, os, _, t)} : Maybe<&2, B.Part>}
      get_part(r, 1n+k, pl, on, os, p, t, h)

def no_some(m: Maybe<&2, B.Part>) -> Type:
  match m:
    case None{}:
      Unit
    case Some{x}:
      Empty

def part_map(m: Maybe<&2, B.Part>, +pl: +List<B.Tile>, +os: +List<B.Row>, +k: Nat) -> Maybe<&2, B.Part>:
  match m:
    case None{}:
      None{}
    case Some{p}:
      Some{part1(pl, os, k, p)}

def no_part(-p: B.Part, e: {None{} == Some{p} : Maybe<&2, B.Part>}) -> Empty:
  %e : no_some(_)
  Unit{}

def get_stack(ps: +List<B.Part>, +k: Nat, +pl: +List<B.Tile>, +os: +List<B.Row>, i: Nat, +p: B.Part, h: {List.get(&2, B.Part, ps, i) == Some{p} : Maybe<&2, B.Part>}) ->
    {List.get(&2, B.Part, B.stacks(ps, k, pl, rings0(pl, os), docks0(pl, os)), i) == Some{part1(pl, os, Nat.add(i, k), p)} : Maybe<&2, B.Part>}:
  match ps i:
    case Nil{} i:
      Empty.absurd({None{} == Some{part1(pl, os, Nat.add(i, k), p)} : Maybe<&2, B.Part>}, no_part(p, h))
    case Con{+u, +r} 0n:
      Equal.cong(Maybe<&2, B.Part>, Maybe<&2, B.Part>, m => part_map(m, pl, os, k), Some{u}, Some{p}, h)
    case Con{+u, +r} 1n++q:
      %A.add_succ(q, k) : {List.get(&2, B.Part, B.stacks(u <> r, k, pl, rings0(pl, os), docks0(pl, os)), 1n+q) == Some{part1(pl, os, _, p)} : Maybe<&2, B.Part>}
      get_stack(r, 1n+k, pl, os, q, p, h)

def get_tray(any: Bool, +ps: +List<B.Part>, +pl: +List<B.Tile>, +os: +List<B.Row>, +i: Nat, +p: B.Part, h: {List.get(&2, B.Part, ps, i) == Some{p} : Maybe<&2, B.Part>}) ->
    {List.get(&2, B.Part, B.trays(any, ps, pl, os), i) == Some{piece(any, pl, os, i, p)} : Maybe<&2, B.Part>}:
  match any:
    case True{}:
      %A.add_zero(i) : {List.get(&2, B.Part, B.stacks(ps, 0n, pl, rings0(pl, os), docks0(pl, os)), i) == Some{part1(pl, os, _, p)} : Maybe<&2, B.Part>}
      get_stack(ps, 0n, pl, os, i, p, h)
    case False{}:
      h

def rig(+pl: +List<B.Tile>, +on: +List<Bool>, +os: +List<B.Row>) -> +List<B.Part>:
  B.trays(B.has_tray(pl), B.parts(pl, 0n, pl, M.Nominal{}, on, os), pl, os)

def part_i(+pl: +List<B.Tile>, +on: +List<Bool>, +os: +List<B.Row>, +i: Nat, +t: B.Tile) -> B.Part:
  piece(B.has_tray(pl), pl, os, i, part0(pl, on, os, i, t))

def get_rig(+pl: +List<B.Tile>, +on: +List<Bool>, +os: +List<B.Row>, +i: Nat, +t: B.Tile, h: Here(pl, i, t)) ->
    {List.get(&2, B.Part, rig(pl, on, os), i) == Some{part_i(pl, on, os, i, t)} : Maybe<&2, B.Part>}:
  get_tray(B.has_tray(pl), B.parts(pl, 0n, pl, M.Nominal{}, on, os), pl, os, i, part0(pl, on, os, i, t),
    (%A.add_zero(i) : {List.get(&2, B.Part, B.parts(pl, 0n, pl, M.Nominal{}, on, os), i) == Some{part0(pl, on, os, _, t)} : Maybe<&2, B.Part>}
     get_part(pl, 0n, pl, on, os, i, t, h)))

def mark_i(+rs: +List<Nat>, +ls: +List<Nat>, +i: Nat) -> H.Mark:
  mark(pos(rk(rs, i)), pos(rk(ls, i)))

def get_mark(ps: +List<B.Tile>, +k: Nat, +rs: +List<Nat>, +ls: +List<Nat>, i: Nat, +t: B.Tile, h: Here(ps, i, t)) ->
    {List.get(&2, H.Mark, marks_go(ps, k, rs, ls), i) == Some{mark_i(rs, ls, Nat.add(i, k))} : Maybe<&2, H.Mark>}:
  match ps i:
    case Nil{} i:
      Empty.absurd({None{} == Some{mark_i(rs, ls, Nat.add(i, k))} : Maybe<&2, H.Mark>}, none_some(t, h))
    case Con{+u, +r} 0n:
      {==}
    case Con{+u, +r} 1n++p:
      %A.add_succ(p, k) : {List.get(&2, H.Mark, marks_go(u <> r, k, rs, ls), 1n+p) == Some{mark_i(rs, ls, _)} : Maybe<&2, H.Mark>}
      get_mark(r, 1n+k, rs, ls, p, t, h)

def get_mark0(+pl: +List<B.Tile>, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +t: B.Tile, h: Here(pl, i, t)) ->
    {List.get(&2, H.Mark, marks_go(pl, 0n, rs, ls), i) == Some{mark_i(rs, ls, i)} : Maybe<&2, H.Mark>}:
  %A.add_zero(i) : {List.get(&2, H.Mark, marks_go(pl, 0n, rs, ls), i) == Some{mark_i(rs, ls, _)} : Maybe<&2, H.Mark>}
  get_mark(pl, 0n, rs, ls, i, t, h)

# ---- What the updates can add ----

def busy(on: Bool, sm: Bool, r: Bool, l: Bool) -> Bool:
  (on && sm) && (r && l)

def pay_part(b: B.Block, -r: Game.Rot, -i: Maybe<&2, M.Item>, -t: B.Tile, -pl: +List<B.Tile>, -k: Nat, on: Bool, -ws: +List<B.Way>, up: Bool, out: Bool) ->
    Yes(Nat.is_le(H.pay(B.part_of(b, r, i, t, M.Nominal{}, pl, k, on, ws), mark(up, out)), O.bit(busy(on, O.smelts(b), up, out)))):
  match b on up out:
    case B.Smelter{} True{} True{} True{}:
      {==}
    case B.Smelter{} True{} True{} False{}:
      {==}
    case B.Smelter{} True{} False{} True{}:
      {==}
    case B.Smelter{} True{} False{} False{}:
      {==}
    case B.Smelter{} False{} True{} True{}:
      {==}
    case B.Smelter{} False{} True{} False{}:
      {==}
    case B.Smelter{} False{} False{} True{}:
      {==}
    case B.Smelter{} False{} False{} False{}:
      {==}
    case B.Node{} +on +up +out:
      A.zero_le(O.bit(busy(on, False{}, up, out)))
    case B.Conveyor{} +on +up +out:
      A.zero_le(O.bit(busy(on, False{}, up, out)))
    case B.Titanium{} +on +up +out:
      A.zero_le(O.bit(busy(on, False{}, up, out)))
    case B.Armored{} +on +up +out:
      A.zero_le(O.bit(busy(on, False{}, up, out)))
    case B.Plastanium{} +on +up +out:
      A.zero_le(O.bit(busy(on, False{}, up, out)))
    case B.Junction{} +on +up +out:
      A.zero_le(O.bit(busy(on, False{}, up, out)))
    case B.Bridge{} +on +up +out:
      A.zero_le(O.bit(busy(on, False{}, up, out)))
    case B.Phase{} +on +up +out:
      A.zero_le(O.bit(busy(on, False{}, up, out)))
    case B.Sorter{} +on +up +out:
      A.zero_le(O.bit(busy(on, False{}, up, out)))
    case B.Inverted{} +on +up +out:
      A.zero_le(O.bit(busy(on, False{}, up, out)))
    case B.Router{} +on +up +out:
      A.zero_le(O.bit(busy(on, False{}, up, out)))
    case B.Distributor{} +on +up +out:
      A.zero_le(O.bit(busy(on, False{}, up, out)))
    case B.Overflow{} +on +up +out:
      A.zero_le(O.bit(busy(on, False{}, up, out)))
    case B.Underflow{} +on +up +out:
      A.zero_le(O.bit(busy(on, False{}, up, out)))
    case B.Unloader{} +on +up +out:
      A.zero_le(O.bit(busy(on, False{}, up, out)))
    case B.Driver{} +on +up +out:
      A.zero_le(O.bit(busy(on, False{}, up, out)))
    case B.Void{} +on +up +out:
      A.zero_le(O.bit(busy(on, False{}, up, out)))

def pay_stack(tray: Bool, -d: B.Dock, -f: Maybe<&2, Nat>, -ws: +List<B.Way>, -p: B.Part, -m: H.Mark, +n: Nat, h: Yes(Nat.is_le(H.pay(p, m), n))) ->
    Yes(Nat.is_le(H.pay(B.stacked(tray, p, d, f, ws), m), n)):
  match tray:
    case True{}:
      A.zero_le(n)
    case False{}:
      h

def pay_piece(any: Bool, +pl: +List<B.Tile>, +os: +List<B.Row>, +i: Nat, -p: B.Part, -m: H.Mark, +n: Nat, h: Yes(Nat.is_le(H.pay(p, m), n))) ->
    Yes(Nat.is_le(H.pay(piece(any, pl, os, i, p), m), n)):
  match any:
    case True{}:
      pay_stack(B.is_tray(pl, Some{i}), B.dock_at(docks0(pl, os), Some{i}), B.pick4(B.four(B.ring_at(rings0(pl, os), i)), B.rot_at(pl, Some{i})), B.ring_at(rings0(pl, os), i), p, m, n, h)
    case False{}:
      h

# The power and the ranks of a site.
type Crew is Data:
  Crew{on: +List<Bool>, rs: +List<Nat>, ls: +List<Nat>}

def keen(c: Crew, +i: Nat, +t: B.Tile) -> Bool:
  match c:
    case Crew{on, rs, ls}:
      busy(B.bool_at(on, i), O.sm(t), pos(rk(rs, i)), pos(rk(ls, i)))

def keens(+c: Crew, +i: Nat, +t: B.Tile) -> Nat:
  O.bit(keen(c, i, t))

def due_le(+pl: +List<B.Tile>, +on: +List<Bool>, +os: +List<B.Row>, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +t: B.Tile, +h: Here(pl, i, t)) ->
    Yes(Nat.is_le(H.due_of(List.get(&2, B.Part, rig(pl, on, os), i), List.get(&2, H.Mark, marks_go(pl, 0n, rs, ls), i)), keens(Crew{on, rs, ls}, i, t))):
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, rig(pl, on, os), i), Some{part_i(pl, on, os, i, t)}, get_rig(pl, on, os, i, t, h)) :
    Yes(Nat.is_le(H.due_of(_, List.get(&2, H.Mark, marks_go(pl, 0n, rs, ls), i)), keens(Crew{on, rs, ls}, i, t)))
  %Equal.sym(Maybe<&2, H.Mark>, List.get(&2, H.Mark, marks_go(pl, 0n, rs, ls), i), Some{mark_i(rs, ls, i)}, get_mark0(pl, rs, ls, i, t, h)) :
    Yes(Nat.is_le(H.due_of(Some{part_i(pl, on, os, i, t)}, _), keens(Crew{on, rs, ls}, i, t)))
  pay_piece(B.has_tray(pl), pl, os, i, part0(pl, on, os, i, t), mark_i(rs, ls, i), keens(Crew{on, rs, ls}, i, t),
    pay_part(B.block_of(t), B.rot_of(t), B.set_of(t), t, pl, i, B.bool_at(on, i), B.permute(B.row_at(os, i), B.near(pl, 0n, t)), pos(rk(rs, i)), pos(rk(ls, i))))

def cons_tally(yes: Bool, +k: Nat, +ks: +List<Nat>, +parts: +List<B.Part>, +ms: +List<H.Mark>, +x: Nat, +c: Nat,
    y: Yes(Nat.is_le(H.due_of(List.get(&2, B.Part, parts, k), List.get(&2, H.Mark, ms, k)), x)), +z: Yes(Nat.is_le(H.tally(ks, parts, ms), c))) ->
    Yes(Nat.is_le(H.tally(B.cons_nat(yes, k, ks), parts, ms), Nat.add(x, c))):
  match yes:
    case True{}:
      A.add_le_add(H.due_of(List.get(&2, B.Part, parts, k), List.get(&2, H.Mark, ms, k)), x, H.tally(ks, parts, ms), c, y, z)
    case False{}:
      A.le_trans(H.tally(ks, parts, ms), c, Nat.add(x, c), z, A.le_add_l(x, c))

def tally_le(+pl: +List<B.Tile>, +on: +List<Bool>, +os: +List<B.Row>, +rs: +List<Nat>, +ls: +List<Nat>, ks: +List<B.Tile>, +k: Nat, +s: {O.from(pl, k) == ks : +List<B.Tile>}) ->
    Yes(Nat.is_le(H.tally(B.order(ks, k), rig(pl, on, os), marks_go(pl, 0n, rs, ls)), sum(~Crew, ~keens, Crew{on, rs, ls}, ks, k))):
  match ks:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      cons_tally(B.updates(B.block_of(t)), k, B.order(r, 1n+k), rig(pl, on, os), marks_go(pl, 0n, rs, ls), keens(Crew{on, rs, ls}, k, t), sum(~Crew, ~keens, Crew{on, rs, ls}, r, 1n+k),
        due_le(pl, on, os, rs, ls, k, t, O.here(pl, k, t, r, s)), tally_le(pl, on, os, rs, ls, r, 1n+k, O.next(pl, k, t, r, s)))

# ---- A smelter that counts has a source and a way out ----

def bit_mono(a: Bool, b: Bool, f: Yes(a) -> Yes(b)) -> Yes(Nat.is_le(O.bit(a), O.bit(b))):
  match a:
    case True{}:
      %Equal.sym(Bool, b, True{}, f({==})) : Yes(Nat.is_le(1n, O.bit(_)))
      {==}
    case False{}:
      A.zero_le(O.bit(b))

def keens_lit(+on: +List<Bool>, +rs: +List<Nat>, +ls: +List<Nat>, ks: +List<B.Tile>, +k: Nat) -> Yes(Nat.is_le(sum(~Crew, ~keens, Crew{on, rs, ls}, ks, k), O.lights(ks, k, on))):
  match ks:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      A.add_le_add(keens(Crew{on, rs, ls}, k, t), O.bit(B.bool_at(on, k) && O.sm(t)), sum(~Crew, ~keens, Crew{on, rs, ls}, r, 1n+k), O.lights(r, 1n+k, on),
        bit_mono(keen(Crew{on, rs, ls}, k, t), B.bool_at(on, k) && O.sm(t), y => Pl.and_l(B.bool_at(on, k) && O.sm(t), pos(rk(rs, k)) && pos(rk(ls, k)), y)),
        keens_lit(on, rs, ls, r, 1n+k))

def sm_oven(b: B.Block, +d: B.Dock, +w: Maybe<&2, B.Way>, y: Yes(O.smelts(b))) -> {role(b, d, w) == Oven{} : Role}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      Empty.absurd({role(B.Node{}, d, w) == Oven{} : Role}, A.false_true(y))
    case B.Conveyor{}:
      Empty.absurd({role(B.Conveyor{}, d, w) == Oven{} : Role}, A.false_true(y))
    case B.Titanium{}:
      Empty.absurd({role(B.Titanium{}, d, w) == Oven{} : Role}, A.false_true(y))
    case B.Armored{}:
      Empty.absurd({role(B.Armored{}, d, w) == Oven{} : Role}, A.false_true(y))
    case B.Plastanium{}:
      Empty.absurd({role(B.Plastanium{}, d, w) == Oven{} : Role}, A.false_true(y))
    case B.Junction{}:
      Empty.absurd({role(B.Junction{}, d, w) == Oven{} : Role}, A.false_true(y))
    case B.Bridge{}:
      Empty.absurd({role(B.Bridge{}, d, w) == Oven{} : Role}, A.false_true(y))
    case B.Phase{}:
      Empty.absurd({role(B.Phase{}, d, w) == Oven{} : Role}, A.false_true(y))
    case B.Sorter{}:
      Empty.absurd({role(B.Sorter{}, d, w) == Oven{} : Role}, A.false_true(y))
    case B.Inverted{}:
      Empty.absurd({role(B.Inverted{}, d, w) == Oven{} : Role}, A.false_true(y))
    case B.Router{}:
      Empty.absurd({role(B.Router{}, d, w) == Oven{} : Role}, A.false_true(y))
    case B.Distributor{}:
      Empty.absurd({role(B.Distributor{}, d, w) == Oven{} : Role}, A.false_true(y))
    case B.Overflow{}:
      Empty.absurd({role(B.Overflow{}, d, w) == Oven{} : Role}, A.false_true(y))
    case B.Underflow{}:
      Empty.absurd({role(B.Underflow{}, d, w) == Oven{} : Role}, A.false_true(y))
    case B.Unloader{}:
      Empty.absurd({role(B.Unloader{}, d, w) == Oven{} : Role}, A.false_true(y))
    case B.Driver{}:
      Empty.absurd({role(B.Driver{}, d, w) == Oven{} : Role}, A.false_true(y))
    case B.Void{}:
      Empty.absurd({role(B.Void{}, d, w) == Oven{} : Role}, A.false_true(y))

def sm_kd(m: Site, +j: Nat, +q: B.Tile, y: Yes(O.sm(q))) -> {kd(m, j, q) == Oven{} : Role}:
  match m:
    case Site{+all, ds}:
      sm_oven(B.block_of(q), B.dock_at(ds, Some{j}), B.link_way(all, q), y)

def in_print(b: Bool, +ts: +List<B.Tile>, +us: +List<B.Tile>, +i: Nat, +p: B.Tile, +a: Here(O.plus(ts, us), i, p), +o: Yes(lones(us, ts)), y: Yes(O.sm(p)), +e: {Nat.is_lt(i, B.tlen(ts)) == b : Bool}) -> Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{}), yes_no(O.sm(p), y, odd_plain(B.block_of(p), Pl.and_l(odd(B.block_of(p)), ring(ts, spot(p)), late(ts, us, ts, i, p, a, o, not_lt(i, B.tlen(ts), e))))))

def keen_seed(+ts: +List<B.Tile>, +us: +List<B.Tile>, +ds: +List<B.Dock>, +i: Nat, +p: B.Tile, +a: Here(O.plus(ts, us), i, p), +o: Yes(lones(us, ts)), +y: Yes(O.sm(p))) ->
    Yes(Bool.not(seed(Site{O.plus(ts, us), ds}, B.tlen(ts), i, p))):
  not_seed(B.tlen(ts), i, kd(Site{O.plus(ts, us), ds}, i, p), in_print(Nat.is_lt(i, B.tlen(ts)), ts, us, i, p, a, o, y, {==}),
    (%Equal.sym(Role, kd(Site{O.plus(ts, us), ds}, i, p), Oven{}, sm_kd(Site{O.plus(ts, us), ds}, i, p, y)) : Yes(Bool.not(is_belt(_)))
     {==}))

def keen_fine(+ts: +List<B.Tile>, +us: +List<B.Tile>, +ds: +List<B.Dock>, +on: +List<Bool>, +rs: +List<Nat>, +ls: +List<Nat>,
    +cr: Nat, +gr: Grown(True{}, Site{O.plus(ts, us), ds}, B.tlen(ts), rs, cr), +cl: Nat, +gl: Grown(False{}, Site{O.plus(ts, us), ds}, B.tlen(ts), ls, cl),
    +o: Yes(lones(us, ts)), +i: Nat, +p: B.Tile, +a: Here(O.plus(ts, us), i, p), +y: Yes(keen(Crew{on, rs, ls}, i, p))) ->
    Yes(fine(World{Site{O.plus(ts, us), ds}, B.tlen(ts), rs, ls}, i, p)):
  +m = {Site{O.plus(ts, us), ds} : Site}
  +w = {World{m, B.tlen(ts), rs, ls} : World}
  +s = {Pl.and_r(B.bool_at(on, i), O.sm(p), Pl.and_l(B.bool_at(on, i) && O.sm(p), pos(rk(rs, i)) && pos(rk(ls, i)), y)) : Yes(O.sm(p))}
  +z = {Pl.and_r(B.bool_at(on, i) && O.sm(p), pos(rk(rs, i)) && pos(rk(ls, i)), y) : Yes(pos(rk(rs, i)) && pos(rk(ls, i)))}
  +n = {keen_seed(ts, us, ds, i, p, a, o, s) : Yes(Bool.not(seed(m, B.tlen(ts), i, p)))}
  Pl.and_i(is_oven(kd(m, i, p)), got(source(w, i, p)) && got(way_out(w, i, p)),
    (%Equal.sym(Role, kd(m, i, p), Oven{}, sm_kd(m, i, p, s)) : Yes(is_oven(_))
     {==}),
    Pl.and_i(got(source(w, i, p)), got(way_out(w, i, p)),
      rooted_e(True{}, m, B.tlen(ts), rs, cr, gr, i, p, a, Pl.and_l(pos(rk(rs, i)), pos(rk(ls, i)), z), n),
      rooted_e(False{}, m, B.tlen(ts), ls, cl, gl, i, p, a, Pl.and_r(pos(rk(rs, i)), pos(rk(ls, i)), z), n)))

def four_more(+a: Nat, +b: Nat, +c: Nat, +d: Nat, x: Yes(Nat.is_le(a, c)), y: Yes(Nat.is_le(Nat.mul(4n, b), d))) -> Yes(Nat.is_le(Nat.mul(4n, Nat.add(a, b)), Nat.add(Nat.mul(4n, c), d))):
  %Equal.sym(Nat, Nat.mul(4n, Nat.add(a, b)), Nat.add(Nat.mul(4n, a), Nat.mul(4n, b)), A.mul_add(4n, a, b)) : Yes(Nat.is_le(_, Nat.add(Nat.mul(4n, c), d)))
  A.add_le_add(Nat.mul(4n, a), Nat.mul(4n, c), Nat.mul(4n, b), d, A.mul_le_mul_l(4n, a, c, x), y)

def keens_fine(+ts: +List<B.Tile>, +us: +List<B.Tile>, +ds: +List<B.Dock>, +on: +List<Bool>, +rs: +List<Nat>, +ls: +List<Nat>,
    +cr: Nat, +gr: Grown(True{}, Site{O.plus(ts, us), ds}, B.tlen(ts), rs, cr), +cl: Nat, +gl: Grown(False{}, Site{O.plus(ts, us), ds}, B.tlen(ts), ls, cl),
    +o: Yes(lones(us, ts)), ks: +List<B.Tile>, +k: Nat, +s: {O.from(O.plus(ts, us), k) == ks : +List<B.Tile>}) ->
    Yes(Nat.is_le(Nat.mul(4n, sum(~Crew, ~keens, Crew{on, rs, ls}, ks, k)), sum(~World, ~fines, World{Site{O.plus(ts, us), ds}, B.tlen(ts), rs, ls}, ks, k))):
  match ks:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +w = {World{Site{O.plus(ts, us), ds}, B.tlen(ts), rs, ls} : World}
      four_more(keens(Crew{on, rs, ls}, k, t), sum(~Crew, ~keens, Crew{on, rs, ls}, r, 1n+k), O.bit(fine(w, k, t)), sum(~World, ~fines, w, r, 1n+k),
        bit_mono(keen(Crew{on, rs, ls}, k, t), fine(w, k, t), y => keen_fine(ts, us, ds, on, rs, ls, cr, gr, cl, gl, o, k, t, O.here(O.plus(ts, us), k, t, r, s), y)),
        keens_fine(ts, us, ds, on, rs, ls, cr, gr, cl, gl, o, r, 1n+k, O.next(O.plus(ts, us), k, t, r, s)))

# ---- The tiles of the movers ----

def gate_none(b: Bool, +k: Nat, +n: Nat, +q: Nat, +l: Yes(Nat.is_le(n, k)), +e: {Nat.is_lt(k, n) == b : Bool}) -> Yes(Nat.is_le(F.gate(b, q), 0n)):
  match b:
    case True{}:
      Empty.absurd(Yes(Nat.is_le(q, 0n)), A.false_true(Equal.trans(Bool, False{}, Nat.is_lt(k, k), True{}, Equal.sym(Bool, Nat.is_lt(k, k), False{}, A.lt_irrefl(k)), A.lt_le_trans(k, n, k, e, l))))
    case False{}:
      {==}

def box_out(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, us: +List<B.Tile>, +k: Nat, +l: Yes(Nat.is_le(n, k))) -> Yes(Nat.is_le(sum(~World, ~boxed, World{m, n, rs, ls}, us, k), 0n)):
  match us:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +w = {World{m, n, rs, ls} : World}
      A.add_le_add(boxed(w, k, t), 0n, sum(~World, ~boxed, w, r, 1n+k), 0n, gate_none(Nat.is_lt(k, n), k, n, quota(w, k, t), l, {==}),
        box_out(m, n, rs, ls, r, 1n+k, A.le_trans(n, k, 1n+k, l, A.le_succ(k))))

def nine_plus(+w: World, +k: Nat, +t: B.Tile, +y: Nat, +z: Nat, h: Yes(Nat.is_le(y, Nat.mul(9n, z)))) ->
    Yes(Nat.is_le(Nat.add(boxed(w, k, t), y), Nat.mul(9n, Nat.add(F.gate(mover(t), O.tiles4(t)), z)))):
  %Equal.sym(Nat, Nat.mul(9n, Nat.add(F.gate(mover(t), O.tiles4(t)), z)), Nat.add(quota(w, k, t), Nat.mul(9n, z)), A.mul_add(9n, F.gate(mover(t), O.tiles4(t)), z)) :
    Yes(Nat.is_le(Nat.add(boxed(w, k, t), y), _))
  A.add_le_add(boxed(w, k, t), quota(w, k, t), y, Nat.mul(9n, z), F.gate_below(Nat.is_lt(k, size_in(w)), quota(w, k, t)), h)

def box_in(+m: Site, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, ts: +List<B.Tile>, +us: +List<B.Tile>, +k: Nat, +l: Yes(Nat.is_le(n, Nat.add(B.tlen(ts), k)))) ->
    Yes(Nat.is_le(sum(~World, ~boxed, World{m, n, rs, ls}, O.plus(ts, us), k), Nat.mul(9n, movers(ts)))):
  match ts:
    case Nil{}:
      box_out(m, n, rs, ls, us, k, l)
    case Con{+t, +r}:
      nine_plus(World{m, n, rs, ls}, k, t, sum(~World, ~boxed, World{m, n, rs, ls}, O.plus(r, us), 1n+k), movers(r),
        box_in(m, n, rs, ls, r, us, 1n+k,
          (%Equal.sym(Nat, Nat.add(B.tlen(r), 1n+k), 1n+Nat.add(B.tlen(r), k), A.add_succ(B.tlen(r), k)) : Yes(Nat.is_le(n, _))
           l)))

def movers_shift(ts: +List<B.Tile>) -> {movers(B.shift(ts)) == movers(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +x, +y, +r, +i, +o, +ls}, +rest}:
      Equal.cong(Nat, Nat, z => Nat.add(F.gate(mover(B.Tile{b, x, y, r, i, o, ls}), O.tiles4(B.Tile{b, x, y, r, i, o, ls})), z), movers(B.shift(rest)), movers(rest), movers_shift(rest))

def len_shift(ts: +List<B.Tile>) -> {B.tlen(B.shift(ts)) == B.tlen(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{b, x, y, r, i, o, ls}, +rest}:
      Equal.cong(Nat, Nat, z => 1n+z, B.tlen(B.shift(rest)), B.tlen(rest), len_shift(rest))

# A block is a smelter, a mover, a node or a mass driver.
def split_one(b: B.Block, -x: Nat, -y: Nat, -r: Game.Rot, -i: Maybe<&2, M.Item>, -o: Maybe<&2, Game.Link>, -ls: +List<Game.Link>) ->
    Yes(Nat.is_le(Nat.add(Nat.mul(4n, O.bit(O.smelts(b))), Nat.add(F.gate(mover(B.Tile{b, x, y, r, i, o, ls}), O.tiles4(B.Tile{b, x, y, r, i, o, ls})), O.bit(B.is_node(b)))),
      Nat.mul(Pl.extent(Game.Tile{O.wide(b), x, y, Game.East{}, Nil{}}), Pl.extent(Game.Tile{O.wide(b), x, y, Game.East{}, Nil{}})))):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def split_all(ts: +List<B.Tile>) -> Yes(Nat.is_le(Nat.add(O.ovens4(ts), Nat.add(movers(ts), O.nodes(ts))), Pl.area_sum(O.shapes(ts)))):
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +x, +y, +r, +i, +o, +ls}, +rest}:
      +t = {B.Tile{b, x, y, r, i, o, ls} : B.Tile}
      +g = {Game.Tile{O.wide(b), x, y, Game.East{}, Nil{}} : Game.Tile}
      %O.three_swap(Nat.mul(4n, O.bit(O.sm(t))), F.gate(mover(t), O.tiles4(t)), O.bit(O.nd(t)), O.ovens4(rest), movers(rest), O.nodes(rest)) :
        Yes(Nat.is_le(_, Nat.add(Nat.mul(Pl.extent(g), Pl.extent(g)), Pl.area_sum(O.shapes(rest)))))
      A.add_le_add(Nat.add(Nat.mul(4n, O.bit(O.sm(t))), Nat.add(F.gate(mover(t), O.tiles4(t)), O.bit(O.nd(t)))), Nat.mul(Pl.extent(g), Pl.extent(g)),
        Nat.add(O.ovens4(rest), Nat.add(movers(rest), O.nodes(rest))), Pl.area_sum(O.shapes(rest)), split_one(b, x, y, r, i, o, ls), split_all(rest))

# ---- The limit ----

# 4 u + (4 u / 9 rounded up) + ((u + 1) / 14 rounded up).
def ninths(+u: Nat) -> Nat:
  F.groups(Nat.mul(4n, u), 8n, 0n)

def limit(+u: Nat) -> Nat:
  Nat.add(Nat.mul(4n, u), Nat.add(ninths(u), F.poles(u)))

def ninths_le(+u: Nat, +v: Nat, h: Yes(Nat.is_le(Nat.mul(4n, u), Nat.mul(9n, v)))) -> Yes(Nat.is_le(ninths(u), v)):
  F.groups_le(Nat.mul(4n, u), 8n, 0n, v,
    (%Equal.sym(Nat, Nat.add(Nat.mul(v, 9n), 0n), Nat.mul(v, 9n), A.add_zero(Nat.mul(v, 9n))) : Yes(Nat.is_le(Nat.mul(4n, u), _))
     %A.mul_comm(9n, v) : Yes(Nat.is_le(Nat.mul(4n, u), _))
     h))

def ground0(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>) -> +List<B.Tile>:
  O.plus(B.shift(tiles), O.outer(ins, os, B.shift(tiles)))

def site0(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>) -> Site:
  Site{ground0(tiles, ins, os), docks0(ground0(tiles, ins, os), Nil{})}

def power0(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>) -> +List<Bool>:
  O.current(ground0(tiles, ins, os), B.grid_nodes(grid, B.shift(tiles)), B.grid_of(B.leads(ins, B.shift(tiles), B.tlen(B.shift(tiles)))))

def raws(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>) -> +List<Nat>:
  ranks(True{}, site0(tiles, ins, os), B.tlen(B.shift(tiles)))

def outs(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>) -> +List<Nat>:
  ranks(False{}, site0(tiles, ins, os), B.tlen(B.shift(tiles)))

def count0(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>) -> Nat:
  sum(~Crew, ~keens, Crew{power0(tiles, ins, os, grid), raws(tiles, ins, os), outs(tiles, ins, os)}, ground0(tiles, ins, os), 0n)

def usable_le(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>) ->
    Yes(Nat.is_le(usable(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), count0(tiles, ins, os, grid))):
  +pl = {ground0(tiles, ins, os) : +List<B.Tile>}
  +on = {power0(tiles, ins, os, grid) : +List<Bool>}
  +m = {site0(tiles, ins, os) : Site}
  %len_shift(tiles) : Yes(Nat.is_le(H.tally(B.order(pl, 0n), rig(pl, on, Nil{}), marks_in(m, _)), count0(tiles, ins, os, grid)))
  tally_le(pl, on, Nil{}, raws(tiles, ins, os), outs(tiles, ins, os), pl, 0n, {==})

# Four for each counted smelter, nine for each tile of a mover.
def count_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +a: Yes(B.apart(ground0(tiles, ins, os))), +o: Yes(lones(O.outer(ins, os, B.shift(tiles)), B.shift(tiles))),
    +cr: Nat, +gr: Grown(True{}, site0(tiles, ins, os), B.tlen(B.shift(tiles)), raws(tiles, ins, os), cr), +cl: Nat, +gl: Grown(False{}, site0(tiles, ins, os), B.tlen(B.shift(tiles)), outs(tiles, ins, os), cl)) ->
    Yes(Nat.is_le(Nat.mul(4n, count0(tiles, ins, os, grid)), Nat.mul(9n, movers(tiles)))):
  +ts = {B.shift(tiles) : +List<B.Tile>}
  +us = {O.outer(ins, os, ts) : +List<B.Tile>}
  +pl = {ground0(tiles, ins, os) : +List<B.Tile>}
  +ds = {docks0(pl, Nil{}) : +List<B.Dock>}
  +m = {site0(tiles, ins, os) : Site}
  +n = {B.tlen(ts) : Nat}
  +rs = {raws(tiles, ins, os) : +List<Nat>}
  +ls = {outs(tiles, ins, os) : +List<Nat>}
  +wd = {World{m, n, rs, ls} : World}
  %movers_shift(tiles) : Yes(Nat.is_le(Nat.mul(4n, count0(tiles, ins, os, grid)), Nat.mul(9n, _)))
  A.le_trans(Nat.mul(4n, count0(tiles, ins, os, grid)), sum(~World, ~fines, wd, pl, 0n), Nat.mul(9n, movers(ts)),
    keens_fine(ts, us, ds, power0(tiles, ins, os, grid), rs, ls, cr, gr, cl, gl, o, pl, 0n, {==}),
    A.le_trans(sum(~World, ~fines, wd, pl, 0n), sum(~World, ~boxed, wd, pl, 0n), Nat.mul(9n, movers(ts)),
      four_nine(m, n, rs, ls, cr, gr, cl, gl, a, all_bare(ts, us, ds, rs, ls, o, pl, 0n, {==})),
      box_in(m, n, rs, ls, ts, us, 0n, (%Equal.sym(Nat, Nat.add(n, 0n), n, A.add_zero(n)) : Yes(Nat.is_le(n, _)) A.le_refl(n)))))

def count_left(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +a: Yes(B.apart(ground0(tiles, ins, os))), +o: Yes(lones(O.outer(ins, os, B.shift(tiles)), B.shift(tiles))),
    +cr: Nat, +gr: Grown(True{}, site0(tiles, ins, os), B.tlen(B.shift(tiles)), raws(tiles, ins, os), cr), fl: Forest(False{}, site0(tiles, ins, os), B.tlen(B.shift(tiles)), outs(tiles, ins, os))) ->
    Yes(Nat.is_le(Nat.mul(4n, count0(tiles, ins, os, grid)), Nat.mul(9n, movers(tiles)))):
  (cl, gl) = fl
  count_go(tiles, ins, os, grid, a, o, cr, gr, cl, gl)

def count_movers(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +a: Yes(B.apart(ground0(tiles, ins, os))), +o: Yes(lones(O.outer(ins, os, B.shift(tiles)), B.shift(tiles))),
    fr: Forest(True{}, site0(tiles, ins, os), B.tlen(B.shift(tiles)), raws(tiles, ins, os)), fl: Forest(False{}, site0(tiles, ins, os), B.tlen(B.shift(tiles)), outs(tiles, ins, os))) ->
    Yes(Nat.is_le(Nat.mul(4n, count0(tiles, ins, os, grid)), Nat.mul(9n, movers(tiles)))):
  (cr, gr) = fr
  count_left(tiles, ins, os, grid, a, o, cr, gr, fl)

def room_go(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>,
    +a: Yes(B.apart(ground0(tiles, ins, os))), +t: Yes(O.tiled(tiles)), +i: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +z: Yes(B.outlets_ok(os, tiles, B.bounds(tiles))),
    +m: Yes(Nat.is_lt(0n, usable(B.Design{B.Layout{w, h, tiles}, ins, os, grid})))) -> Yes(Nat.is_le(limit(usable(B.Design{B.Layout{w, h, tiles}, ins, os, grid})), O.area_of(B.bounds(tiles)))):
  +ts = {B.shift(tiles) : +List<B.Tile>}
  +us = {O.outer(ins, os, ts) : +List<B.Tile>}
  +ns = {B.grid_nodes(grid, ts) : +List<Nat>}
  +own = {B.grid_of(B.leads(ins, ts, B.tlen(ts))) : +List<Nat>}
  +p = {usable(B.Design{B.Layout{w, h, tiles}, ins, os, grid}) : Nat}
  +c = {count0(tiles, ins, os, grid) : Nat}
  +l = {O.lit_up(tiles, ins, os, grid) : Nat}
  +pc = {usable_le(w, h, tiles, ins, os, grid) : Yes(Nat.is_le(p, c))}
  +pl = {A.le_trans(p, c, l, pc, keens_lit(power0(tiles, ins, os, grid), raws(tiles, ins, os), outs(tiles, ins, os), ground0(tiles, ins, os), 0n)) : Yes(Nat.is_le(p, l))}
  +dark = {O.outer_light(ins, os, ts) : Yes(O.light(us))}
  +at = {O.apart_pre(ts, us, a) : Yes(B.apart(ts))}
  +ap = {A.le_trans(Nat.mul(4n, p), Nat.mul(4n, c), Nat.mul(9n, movers(tiles)), A.mul_le_mul_l(4n, p, c, pc),
    count_movers(tiles, ins, os, grid, a, outer_lone(ins, os, tiles, inlets_seen(ins, tiles, at, i), outlets_seen(os, tiles, at, z)),
      forest(True{}, site0(tiles, ins, os), B.tlen(ts)), forest(False{}, site0(tiles, ins, os), B.tlen(ts)))) : Yes(Nat.is_le(Nat.mul(4n, p), Nat.mul(9n, movers(tiles))))}
  A.le_trans(limit(p), Nat.add(O.ovens4(tiles), Nat.add(movers(tiles), O.nodes(tiles))), O.area_of(B.bounds(tiles)),
    A.add_le_add(Nat.mul(4n, p), O.ovens4(tiles), Nat.add(ninths(p), F.poles(p)), Nat.add(movers(tiles), O.nodes(tiles)),
      (%O.ovens_shift(tiles) : Yes(Nat.is_le(Nat.mul(4n, p), _))
       A.le_trans(Nat.mul(4n, p), Nat.mul(4n, l), O.ovens4(ts), A.mul_le_mul_l(4n, p, l, pl), O.lights4(ts, us, 0n, O.current(O.plus(ts, us), ns, own), dark))),
      A.add_le_add(ninths(p), movers(tiles), F.poles(p), O.nodes(tiles), ninths_le(p, movers(tiles), ap),
        (%O.nodes_shift(tiles) : Yes(Nat.is_le(F.poles(p), _))
         %O.nodes_plus(ts, us, dark) : Yes(Nat.is_le(F.poles(p), _))
         O.poles_up(p, l, O.nodes(O.plus(ts, us)), pl, O.reach_most(O.plus(ts, us), ns, own, a, O.grid_nodes_ok(grid, ts, us),
           O.own_light(ins, ts, B.tlen(ts), us, dark, A.le_refl(B.tlen(ts))), O.one_le(l, A.lt_le_trans(0n, p, l, m, pl))))))),
    A.le_trans(Nat.add(O.ovens4(tiles), Nat.add(movers(tiles), O.nodes(tiles))), Pl.area_sum(O.shapes(tiles)), O.area_of(B.bounds(tiles)),
      split_all(tiles), O.packed_box(tiles, t, at)))

def fit_go(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, q: Rate.Request,
    +a: Yes(B.apart(ground0(tiles, ins, os))), +y0: Yes(B.ports_ok(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q)), +m: Yes(Nat.is_lt(0n, usable(B.Design{B.Layout{w, h, tiles}, ins, os, grid})))) -> Yes(Nat.is_le(limit(usable(B.Design{B.Layout{w, h, tiles}, ins, os, grid})), O.area_of(B.bounds(tiles)))):
  match q:
    case Rate.Request{wanted, +coal, +sand}:
      +y1 = {Pl.and_r(B.box_ok(B.bounds(tiles)), (Nat.is_lt(0n, B.smelters(tiles)) && (B.some_outlet(os) && (B.inlets_ok(ins, tiles, B.bounds(tiles)) && (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles))))))))))), y0) : Yes((Nat.is_lt(0n, B.smelters(tiles)) && (B.some_outlet(os) && (B.inlets_ok(ins, tiles, B.bounds(tiles)) && (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles))))))))))))}
      +y2 = {Pl.and_r(Nat.is_lt(0n, B.smelters(tiles)), (B.some_outlet(os) && (B.inlets_ok(ins, tiles, B.bounds(tiles)) && (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles)))))))))), y1) : Yes((B.some_outlet(os) && (B.inlets_ok(ins, tiles, B.bounds(tiles)) && (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles)))))))))))}
      +y3 = {Pl.and_r(B.some_outlet(os), (B.inlets_ok(ins, tiles, B.bounds(tiles)) && (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles))))))))), y2) : Yes((B.inlets_ok(ins, tiles, B.bounds(tiles)) && (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles))))))))))}
      +y4 = {Pl.and_r(B.inlets_ok(ins, tiles, B.bounds(tiles)), (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles)))))))), y3) : Yes((B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles)))))))))}
      room_go(w, h, tiles, ins, os, grid, a, O.smelt_some(tiles, Pl.and_l(Nat.is_lt(0n, B.smelters(tiles)), (B.some_outlet(os) && (B.inlets_ok(ins, tiles, B.bounds(tiles)) && (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles)))))))))), y1)), Pl.and_l(B.inlets_ok(ins, tiles, B.bounds(tiles)), (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles)))))))), y3), Pl.and_l(B.outlets_ok(os, tiles, B.bounds(tiles)), (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles))))))), y4), m)

# From B.legal alone: a print with u usable smelters covers at least limit(u) tiles.
def fits_legal(+d: B.Design, +q: Rate.Request, +m: Yes(Nat.is_lt(0n, usable(d))), +y: Yes(B.legal(d, q))) -> Yes(Nat.is_le(limit(usable(d)), O.area(d))):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +os, +grid}:
      fit_go(w, h, tiles, ins, os, grid, q,
        Pl.and_r(B.all_modelled(tiles), B.apart(ground0(tiles, ins, os)), Pl.and_l(B.placed(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), B.ports_ok(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q), y)),
        Pl.and_r(B.placed(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), B.ports_ok(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q), y), m)

# The area law: 4 + 1/14 + 4/9 tiles for each smelter that can work for ever.
def area_law(+q: Rate.Request, +d: B.Design, +n: Nat, w: L.works(q, d, n), +m: Yes(Nat.is_lt(0n, usable(d)))) -> Yes(Nat.is_le(limit(usable(d)), O.area(d))):
  fits_legal(d, M.split(q, Nat.sub(n, 1n)), m, O.works_legal(q, d, n, w))

# ---- The marks are a certificate ----

def keep_pos(r: Nat, -y: Bool, -c: Nat, h: Yes(pos(r))) -> Yes(pos(new_rank(r, y, c))):
  match r:
    case 0n:
      Empty.absurd(Yes(pos(new_rank(0n, y, c))), A.false_true(h))
    case 1n+p:
      {==}

def hunt_keeps(fuel: Nat, done: Bool, +up: Bool, +m: Site, +n: Nat, +xs: +List<Nat>, +c: Nat, +i: Nat, +q: B.Tile, +a: Here(all_of(m), i, q), +y: Yes(pos(rk(xs, i)))) ->
    Yes(pos(rk(hunt(fuel, done, Hunt{up, m, n, xs, c}, all_of(m)), i))):
  match fuel done:
    case 0n True{}:
      y
    case 0n False{}:
      y
    case 1n+f True{}:
      y
    case 1n+f False{}:
      +h = {Hunt{up, m, n, xs, c} : Hunt}
      hunt_keeps(f, stop(after(h, all_of(m)), all_of(m)), up, m, n, turn(all_of(m), 0n, h), 1n+c, i, q, a,
        (%Equal.sym(Nat, rk(turn(all_of(m), 0n, h), i), new_rank(rk(xs, i), led_to(h, i, q), c), turn_at(all_of(m), h, i, q, a)) : Yes(pos(_))
         keep_pos(rk(xs, i), led_to(h, i, q), c, y)))

# A seed keeps its rank.
def seed_pos(+up: Bool, +m: Site, +n: Nat, +i: Nat, +q: B.Tile, +a: Here(all_of(m), i, q), +y: Yes(seed(m, n, i, q))) -> Yes(pos(rk(ranks(up, m, n), i))):
  hunt_keeps(B.tlen(all_of(m)), stop(first(up, m, n), all_of(m)), up, m, n, begin(all_of(m), 0n, m, n), 2n, i, q, a,
    (%Equal.sym(Nat, rk(begin(all_of(m), 0n, m, n), i), O.bit(seed(m, n, i, q)), begin_at(all_of(m), m, n, i, q, a)) : Yes(pos(_))
     %Equal.sym(Bool, seed(m, n, i, q), True{}, y) : Yes(pos(O.bit(_)))
     {==}))

# ---- The machine's parts as one list ----

def ways(+pl: +List<B.Tile>, +i: Nat, +t: B.Tile) -> +List<B.Way>:
  B.permute(B.row_at(Nil{}, i), B.near(pl, 0n, t))

# Block i's part, for its kind b. any: whether the site has a plastanium conveyor.
def look(b: B.Block, any: Bool, +pl: +List<B.Tile>, +on: +List<Bool>, +i: Nat, +t: B.Tile) -> B.Part:
  match b any:
    case B.Plastanium{} True{}:
      B.Stack{B.dock_at(docks0(pl, Nil{}), Some{i}), B.pick4(B.four(ways(pl, i, t)), B.rot_of(t)), ways(pl, i, t)}
    case B.Plastanium{} False{}:
      B.Fixed{}
    case B.Smelter{} any:
      B.part_of(B.Smelter{}, B.rot_of(t), B.set_of(t), t, M.Nominal{}, pl, i, B.bool_at(on, i), ways(pl, i, t))
    case B.Node{} any:
      B.part_of(B.Node{}, B.rot_of(t), B.set_of(t), t, M.Nominal{}, pl, i, B.bool_at(on, i), ways(pl, i, t))
    case B.Conveyor{} any:
      B.part_of(B.Conveyor{}, B.rot_of(t), B.set_of(t), t, M.Nominal{}, pl, i, B.bool_at(on, i), ways(pl, i, t))
    case B.Titanium{} any:
      B.part_of(B.Titanium{}, B.rot_of(t), B.set_of(t), t, M.Nominal{}, pl, i, B.bool_at(on, i), ways(pl, i, t))
    case B.Armored{} any:
      B.part_of(B.Armored{}, B.rot_of(t), B.set_of(t), t, M.Nominal{}, pl, i, B.bool_at(on, i), ways(pl, i, t))
    case B.Junction{} any:
      B.part_of(B.Junction{}, B.rot_of(t), B.set_of(t), t, M.Nominal{}, pl, i, B.bool_at(on, i), ways(pl, i, t))
    case B.Bridge{} any:
      B.part_of(B.Bridge{}, B.rot_of(t), B.set_of(t), t, M.Nominal{}, pl, i, B.bool_at(on, i), ways(pl, i, t))
    case B.Phase{} any:
      B.part_of(B.Phase{}, B.rot_of(t), B.set_of(t), t, M.Nominal{}, pl, i, B.bool_at(on, i), ways(pl, i, t))
    case B.Sorter{} any:
      B.part_of(B.Sorter{}, B.rot_of(t), B.set_of(t), t, M.Nominal{}, pl, i, B.bool_at(on, i), ways(pl, i, t))
    case B.Inverted{} any:
      B.part_of(B.Inverted{}, B.rot_of(t), B.set_of(t), t, M.Nominal{}, pl, i, B.bool_at(on, i), ways(pl, i, t))
    case B.Router{} any:
      B.part_of(B.Router{}, B.rot_of(t), B.set_of(t), t, M.Nominal{}, pl, i, B.bool_at(on, i), ways(pl, i, t))
    case B.Distributor{} any:
      B.part_of(B.Distributor{}, B.rot_of(t), B.set_of(t), t, M.Nominal{}, pl, i, B.bool_at(on, i), ways(pl, i, t))
    case B.Overflow{} any:
      B.part_of(B.Overflow{}, B.rot_of(t), B.set_of(t), t, M.Nominal{}, pl, i, B.bool_at(on, i), ways(pl, i, t))
    case B.Underflow{} any:
      B.part_of(B.Underflow{}, B.rot_of(t), B.set_of(t), t, M.Nominal{}, pl, i, B.bool_at(on, i), ways(pl, i, t))
    case B.Unloader{} any:
      B.part_of(B.Unloader{}, B.rot_of(t), B.set_of(t), t, M.Nominal{}, pl, i, B.bool_at(on, i), ways(pl, i, t))
    case B.Driver{} any:
      B.part_of(B.Driver{}, B.rot_of(t), B.set_of(t), t, M.Nominal{}, pl, i, B.bool_at(on, i), ways(pl, i, t))
    case B.Void{} any:
      B.part_of(B.Void{}, B.rot_of(t), B.set_of(t), t, M.Nominal{}, pl, i, B.bool_at(on, i), ways(pl, i, t))

def looks(ts: +List<B.Tile>, +k: Nat, +pl: +List<B.Tile>, +on: +List<Bool>) -> +List<B.Part>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{+t, r}:
      look(B.block_of(t), B.has_tray(pl), pl, on, k, t) <> looks(r, 1n+k, pl, on)

def ring_get(ps: +List<B.Tile>, +k: Nat, +pl: +List<B.Tile>, i: Nat, +t: B.Tile, h: Here(ps, i, t)) -> {B.ring_at(B.rings(ps, k, pl, Nil{}), i) == ways(pl, Nat.add(i, k), t) : +List<B.Way>}:
  match ps i:
    case Nil{} i:
      Empty.absurd({B.ring_at(Nil{}, i) == ways(pl, Nat.add(i, k), t) : +List<B.Way>}, none_some(t, h))
    case Con{+u, +r} 0n:
      %some_is(u, t, h) : {ways(pl, k, u) == ways(pl, k, _) : +List<B.Way>}
      {==}
    case Con{+u, +r} 1n++p:
      %A.add_succ(p, k) : {B.ring_at(B.rings(u <> r, k, pl, Nil{}), 1n+p) == ways(pl, _, t) : +List<B.Way>}
      ring_get(r, 1n+k, pl, p, t, h)

def ring_here(+pl: +List<B.Tile>, +i: Nat, +t: B.Tile, h: Here(pl, i, t)) -> {B.ring_at(rings0(pl, Nil{}), i) == ways(pl, i, t) : +List<B.Way>}:
  %A.add_zero(i) : {B.ring_at(rings0(pl, Nil{}), i) == ways(pl, _, t) : +List<B.Way>}
  ring_get(pl, 0n, pl, i, t, h)

def tray_here(+pl: +List<B.Tile>, +i: Nat, +t: B.Tile, h: Here(pl, i, t)) -> {B.is_tray(pl, Some{i}) == B.tray_tile(Some{t}) : Bool}:
  Equal.cong(Maybe<&2, B.Tile>, Bool, m => B.tray_tile(m), O.at(pl, i), Some{t}, h)

def rot_here(+pl: +List<B.Tile>, +i: Nat, +t: B.Tile, h: Here(pl, i, t)) -> {B.rot_at(pl, Some{i}) == B.rot_get(Some{t}) : Game.Rot}:
  Equal.cong(Maybe<&2, B.Tile>, Game.Rot, m => B.rot_get(m), O.at(pl, i), Some{t}, h)

def stack_look(b: B.Block, +pl: +List<B.Tile>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +lk: +List<Game.Link>) ->
    {B.stacked(B.stack_block(b), B.part_of(b, r, it, B.Tile{b, x, y, r, it, to, lk}, M.Nominal{}, pl, i, B.bool_at(on, i), ways(pl, i, B.Tile{b, x, y, r, it, to, lk})),
      B.dock_at(docks0(pl, Nil{}), Some{i}), B.pick4(B.four(ways(pl, i, B.Tile{b, x, y, r, it, to, lk})), r), ways(pl, i, B.Tile{b, x, y, r, it, to, lk})) == look(b, True{}, pl, on, i, B.Tile{b, x, y, r, it, to, lk}) : B.Part}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def plain_look(b: B.Block, +pl: +List<B.Tile>, +on: +List<Bool>, +i: Nat, +x: Nat, +y: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +lk: +List<Game.Link>) ->
    {B.part_of(b, r, it, B.Tile{b, x, y, r, it, to, lk}, M.Nominal{}, pl, i, B.bool_at(on, i), ways(pl, i, B.Tile{b, x, y, r, it, to, lk})) == look(b, False{}, pl, on, i, B.Tile{b, x, y, r, it, to, lk}) : B.Part}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def tray_look(+pl: +List<B.Tile>, +on: +List<Bool>, +i: Nat, t: B.Tile, +h: Here(pl, i, t)) -> {part1(pl, Nil{}, i, part0(pl, on, Nil{}, i, t)) == look(B.block_of(t), True{}, pl, on, i, t) : B.Part}:
  match t:
    case B.Tile{+b, +x, +y, +r, +it, +to, +lk}:
      +t = {B.Tile{b, x, y, r, it, to, lk} : B.Tile}
      +p = {part0(pl, on, Nil{}, i, t) : B.Part}
      +w = {B.ring_at(rings0(pl, Nil{}), i) : +List<B.Way>}
      %Equal.sym(Bool, B.is_tray(pl, Some{i}), B.stack_block(b), tray_here(pl, i, t, h)) :
        {B.stacked(_, p, B.dock_at(docks0(pl, Nil{}), Some{i}), B.pick4(B.four(w), B.rot_at(pl, Some{i})), w) == look(b, True{}, pl, on, i, t) : B.Part}
      %Equal.sym(Game.Rot, B.rot_at(pl, Some{i}), r, rot_here(pl, i, t, h)) :
        {B.stacked(B.stack_block(b), p, B.dock_at(docks0(pl, Nil{}), Some{i}), B.pick4(B.four(w), _), w) == look(b, True{}, pl, on, i, t) : B.Part}
      %Equal.sym(+List<B.Way>, w, ways(pl, i, t), ring_here(pl, i, t, h)) :
        {B.stacked(B.stack_block(b), p, B.dock_at(docks0(pl, Nil{}), Some{i}), B.pick4(B.four(_), r), _) == look(b, True{}, pl, on, i, t) : B.Part}
      stack_look(b, pl, on, i, x, y, r, it, to, lk)

def bare_look(+pl: +List<B.Tile>, +on: +List<Bool>, +i: Nat, t: B.Tile) -> {part0(pl, on, Nil{}, i, t) == look(B.block_of(t), False{}, pl, on, i, t) : B.Part}:
  match t:
    case B.Tile{+b, +x, +y, +r, +it, +to, +lk}:
      plain_look(b, pl, on, i, x, y, r, it, to, lk)

def looks_in(ts: +List<B.Tile>, +k: Nat, +any: Bool, +pl: +List<B.Tile>, +on: +List<Bool>) -> +List<B.Part>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{+t, r}:
      look(B.block_of(t), any, pl, on, k, t) <> looks_in(r, 1n+k, any, pl, on)

def looks_is(ts: +List<B.Tile>, +k: Nat, +pl: +List<B.Tile>, +on: +List<Bool>) -> {looks_in(ts, k, B.has_tray(pl), pl, on) == looks(ts, k, pl, on) : +List<B.Part>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      Equal.cong(+List<B.Part>, +List<B.Part>, z => look(B.block_of(t), B.has_tray(pl), pl, on, k, t) <> z, looks_in(r, 1n+k, B.has_tray(pl), pl, on), looks(r, 1n+k, pl, on), looks_is(r, 1n+k, pl, on))

def bare_rig(ts: +List<B.Tile>, +k: Nat, +pl: +List<B.Tile>, +on: +List<Bool>) -> {B.parts(ts, k, pl, M.Nominal{}, on, Nil{}) == looks_in(ts, k, False{}, pl, on) : +List<B.Part>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %bare_look(pl, on, k, t) : {B.parts(t <> r, k, pl, M.Nominal{}, on, Nil{}) == Con{_, looks_in(r, 1n+k, False{}, pl, on)} : +List<B.Part>}
      %bare_rig(r, 1n+k, pl, on) : {B.parts(t <> r, k, pl, M.Nominal{}, on, Nil{}) == Con{part0(pl, on, Nil{}, k, t), _} : +List<B.Part>}
      {==}

def tray_rig(ts: +List<B.Tile>, +k: Nat, +pl: +List<B.Tile>, +on: +List<Bool>, +s: {O.from(pl, k) == ts : +List<B.Tile>}) ->
    {B.stacks(B.parts(ts, k, pl, M.Nominal{}, on, Nil{}), k, pl, rings0(pl, Nil{}), docks0(pl, Nil{})) == looks_in(ts, k, True{}, pl, on) : +List<B.Part>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %tray_look(pl, on, k, t, O.here(pl, k, t, r, s)) :
        {B.stacks(B.parts(t <> r, k, pl, M.Nominal{}, on, Nil{}), k, pl, rings0(pl, Nil{}), docks0(pl, Nil{})) == Con{_, looks_in(r, 1n+k, True{}, pl, on)} : +List<B.Part>}
      %tray_rig(r, 1n+k, pl, on, O.next(pl, k, t, r, s)) :
        {B.stacks(B.parts(t <> r, k, pl, M.Nominal{}, on, Nil{}), k, pl, rings0(pl, Nil{}), docks0(pl, Nil{})) == Con{part1(pl, Nil{}, k, part0(pl, on, Nil{}, k, t)), _} : +List<B.Part>}
      {==}

def rig_go(any: Bool, +pl: +List<B.Tile>, +on: +List<Bool>) -> {B.trays(any, B.parts(pl, 0n, pl, M.Nominal{}, on, Nil{}), pl, Nil{}) == looks_in(pl, 0n, any, pl, on) : +List<B.Part>}:
  match any:
    case True{}:
      tray_rig(pl, 0n, pl, on, {==})
    case False{}:
      bare_rig(pl, 0n, pl, on)

# The machine of a site, without luck.
def rig_is(+pl: +List<B.Tile>, +on: +List<Bool>) -> {rig(pl, on, Nil{}) == looks(pl, 0n, pl, on) : +List<B.Part>}:
  %looks_is(pl, 0n, pl, on) : {rig(pl, on, Nil{}) == _ : +List<B.Part>}
  rig_go(B.has_tray(pl), pl, on)

def look_get(ts: +List<B.Tile>, +k: Nat, +pl: +List<B.Tile>, +on: +List<Bool>, i: Nat, +t: B.Tile, h: Here(ts, i, t)) ->
    {List.get(&2, B.Part, looks(ts, k, pl, on), i) == Some{look(B.block_of(t), B.has_tray(pl), pl, on, Nat.add(i, k), t)} : Maybe<&2, B.Part>}:
  match ts i:
    case Nil{} i:
      Empty.absurd({None{} == Some{look(B.block_of(t), B.has_tray(pl), pl, on, Nat.add(i, k), t)} : Maybe<&2, B.Part>}, none_some(t, h))
    case Con{+u, +r} 0n:
      %some_is(u, t, h) : {List.get(&2, B.Part, looks(u <> r, k, pl, on), 0n) == Some{look(B.block_of(_), B.has_tray(pl), pl, on, k, _)} : Maybe<&2, B.Part>}
      {==}
    case Con{+u, +r} 1n++p:
      %A.add_succ(p, k) : {List.get(&2, B.Part, looks(u <> r, k, pl, on), 1n+p) == Some{look(B.block_of(t), B.has_tray(pl), pl, on, _, t)} : Maybe<&2, B.Part>}
      look_get(r, 1n+k, pl, on, p, t, h)

def look_at(+pl: +List<B.Tile>, +on: +List<Bool>, +i: Nat, +t: B.Tile, h: Here(pl, i, t)) ->
    {List.get(&2, B.Part, looks(pl, 0n, pl, on), i) == Some{look(B.block_of(t), B.has_tray(pl), pl, on, i, t)} : Maybe<&2, B.Part>}:
  %A.add_zero(i) : {List.get(&2, B.Part, looks(pl, 0n, pl, on), i) == Some{look(B.block_of(t), B.has_tray(pl), pl, on, _, t)} : Maybe<&2, B.Part>}
  look_get(pl, 0n, pl, on, i, t, h)

def look_none(ts: +List<B.Tile>, +k: Nat, +pl: +List<B.Tile>, +on: +List<Bool>, i: Nat, h: {O.at(ts, i) == None{} : Maybe<&2, B.Tile>}) ->
    {List.get(&2, B.Part, looks(ts, k, pl, on), i) == None{} : Maybe<&2, B.Part>}:
  match ts i:
    case Nil{} i:
      {==}
    case Con{+u, +r} 0n:
      Empty.absurd({List.get(&2, B.Part, looks(u <> r, k, pl, on), 0n) == None{} : Maybe<&2, B.Part>}, none_some(u, Equal.sym(Maybe<&2, B.Tile>, Some{u}, None{}, h)))
    case Con{+u, +r} 1n+p:
      look_none(r, 1n+k, pl, on, p, h)

# ---- One step ----

# The item may stand on a block with these marks, coming from where silicon is worth c.
def okay(r: Bool, l: Bool, item: M.Item, +c: Nat) -> Bool:
  match item:
    case M.Coal{}:
      r
    case M.Sand{}:
      r
    case M.Silicon{}:
      Nat.is_le(M.ones(l), c)

def okay_land(r: Bool, l: Bool, d: Game.Rot, item: M.Item, +c: Nat, +y: Yes(okay(r, l, item, c))) -> Yes(H.land(H.slot(mark(r, l), d), item, c)):
  match r l d item:
    case True{} True{} Game.East{} M.Coal{}:
      A.zero_le(c)
    case True{} True{} Game.East{} M.Sand{}:
      A.zero_le(c)
    case True{} True{} Game.East{} M.Silicon{}:
      y
    case True{} True{} Game.North{} M.Coal{}:
      A.zero_le(c)
    case True{} True{} Game.North{} M.Sand{}:
      A.zero_le(c)
    case True{} True{} Game.North{} M.Silicon{}:
      y
    case True{} True{} Game.West{} M.Coal{}:
      A.zero_le(c)
    case True{} True{} Game.West{} M.Sand{}:
      A.zero_le(c)
    case True{} True{} Game.West{} M.Silicon{}:
      y
    case True{} True{} Game.South{} M.Coal{}:
      A.zero_le(c)
    case True{} True{} Game.South{} M.Sand{}:
      A.zero_le(c)
    case True{} True{} Game.South{} M.Silicon{}:
      y
    case True{} False{} Game.East{} M.Coal{}:
      A.zero_le(c)
    case True{} False{} Game.East{} M.Sand{}:
      A.zero_le(c)
    case True{} False{} Game.East{} M.Silicon{}:
      y
    case True{} False{} Game.North{} M.Coal{}:
      A.zero_le(c)
    case True{} False{} Game.North{} M.Sand{}:
      A.zero_le(c)
    case True{} False{} Game.North{} M.Silicon{}:
      y
    case True{} False{} Game.West{} M.Coal{}:
      A.zero_le(c)
    case True{} False{} Game.West{} M.Sand{}:
      A.zero_le(c)
    case True{} False{} Game.West{} M.Silicon{}:
      y
    case True{} False{} Game.South{} M.Coal{}:
      A.zero_le(c)
    case True{} False{} Game.South{} M.Sand{}:
      A.zero_le(c)
    case True{} False{} Game.South{} M.Silicon{}:
      y
    case False{} True{} Game.East{} M.Coal{}:
      y
    case False{} True{} Game.East{} M.Sand{}:
      y
    case False{} True{} Game.East{} M.Silicon{}:
      y
    case False{} True{} Game.North{} M.Coal{}:
      y
    case False{} True{} Game.North{} M.Sand{}:
      y
    case False{} True{} Game.North{} M.Silicon{}:
      y
    case False{} True{} Game.West{} M.Coal{}:
      y
    case False{} True{} Game.West{} M.Sand{}:
      y
    case False{} True{} Game.West{} M.Silicon{}:
      y
    case False{} True{} Game.South{} M.Coal{}:
      y
    case False{} True{} Game.South{} M.Sand{}:
      y
    case False{} True{} Game.South{} M.Silicon{}:
      y
    case False{} False{} Game.East{} M.Coal{}:
      y
    case False{} False{} Game.East{} M.Sand{}:
      y
    case False{} False{} Game.East{} M.Silicon{}:
      y
    case False{} False{} Game.North{} M.Coal{}:
      y
    case False{} False{} Game.North{} M.Sand{}:
      y
    case False{} False{} Game.North{} M.Silicon{}:
      y
    case False{} False{} Game.West{} M.Coal{}:
      y
    case False{} False{} Game.West{} M.Sand{}:
      y
    case False{} False{} Game.West{} M.Silicon{}:
      y
    case False{} False{} Game.South{} M.Coal{}:
      y
    case False{} False{} Game.South{} M.Sand{}:
      y
    case False{} False{} Game.South{} M.Silicon{}:
      y

def okay_at(+rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +item: M.Item, +c: Nat) -> Bool:
  okay(pos(rk(rs, i)), pos(rk(ls, i)), item, c)

def lands_ok(+pl: +List<B.Tile>, +rs: +List<Nat>, +ls: +List<Nat>, +i: Nat, +t: B.Tile, +a: Here(pl, i, t), +d: Game.Rot, +item: M.Item, +c: Nat, +y: Yes(okay_at(rs, ls, i, item, c))) ->
    Yes(H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{i}), d, item, c)):
  %Equal.sym(Maybe<&2, H.Mark>, List.get(&2, H.Mark, marks_go(pl, 0n, rs, ls), i), Some{mark_i(rs, ls, i)}, get_mark0(pl, rs, ls, i, t, a)) : Yes(H.lands(_, d, item, c))
  okay_land(pos(rk(rs, i)), pos(rk(ls, i)), d, item, c, y)

def sof(+pl: +List<B.Tile>) -> Site:
  Site{pl, docks0(pl, Nil{})}

# A smelter hands no raw items to a smelter; silicon goes into a smelter only as a pushed stack.
def fair(+oi: Bool, +oj: Bool, +ti: Bool, item: M.Item) -> Bool:
  match item:
    case M.Coal{}:
      Bool.not(oi && oj)
    case M.Sand{}:
      Bool.not(oi && oj)
    case M.Silicon{}:
      Bool.not(oj) || ti

def silicon_step(b: Bool, a: Bool, +c: Nat, f: Yes(b) -> Yes(a), +y: Yes(Nat.is_le(M.ones(a), c))) -> Yes(Nat.is_le(M.ones(b), c)):
  match b a:
    case False{} True{}:
      A.zero_le(c)
    case False{} False{}:
      A.zero_le(c)
    case True{} True{}:
      y
    case True{} False{}:
      Empty.absurd(Yes(Nat.is_le(1n, c)), A.false_true(f({==})))

def passes(item: M.Item, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl),
    +i: Nat, +p: B.Tile, +a: Here(pl, i, p), +j: Nat, +q: B.Tile, +b: Here(pl, j, q), +c: Nat, +o: Yes(okay_at(rs, ls, i, item, c)), +h: Yes(hands(sof(pl), i, p, j, q)),
    +x: Yes(fair(is_oven(kd(sof(pl), i, p)), is_oven(kd(sof(pl), j, q)), is_tray(kd(sof(pl), i, p)), item))) -> Yes(okay_at(rs, ls, j, item, c)):
  match item:
    case M.Coal{}:
      grows(True{}, sof(pl), n, rs, cr, gr, i, p, j, q, a, b, o, Pl.and_i(hands(sof(pl), i, p, j, q), Bool.not(is_oven(kd(sof(pl), i, p)) && is_oven(kd(sof(pl), j, q))), h, x))
    case M.Sand{}:
      grows(True{}, sof(pl), n, rs, cr, gr, i, p, j, q, a, b, o, Pl.and_i(hands(sof(pl), i, p, j, q), Bool.not(is_oven(kd(sof(pl), i, p)) && is_oven(kd(sof(pl), j, q))), h, x))
    case M.Silicon{}:
      silicon_step(pos(rk(ls, j)), pos(rk(ls, i)), c, y => grows(False{}, sof(pl), n, ls, cl, gl, j, q, i, p, b, a, y,
        Pl.and_i(hands(sof(pl), i, p, j, q), Bool.not(is_oven(kd(sof(pl), j, q))) || is_tray(kd(sof(pl), i, p)), h, x)), o)

# Every sink of the outside is reached.
def is_void(b: B.Block) -> Bool:
  match b:
    case B.Void{}:
      True{}
    case o:
      False{}

type Reach is Data:
  Reach{ls: +List<Nat>}

def drained(+e: Reach, +i: Nat, +t: B.Tile) -> Bool:
  match e:
    case Reach{ls}:
      Bool.not(is_void(B.block_of(t))) || pos(rk(ls, i))

def voids(+pl: +List<B.Tile>, +ls: +List<Nat>) -> Bool:
  each(~Reach, ~drained, Reach{ls}, pl, 0n)

# Whether a block can get the item at all.
def arrive(+k: Role, r: Game.Rot, +d: Game.Rot, f: B.From, item: M.Item) -> Bool:
  (takes(k, d, r) || B.link_of(f)) && (Bool.not(is_oven(k)) || H.raw(item))

def belt_adm(d: Game.Rot, r: Game.Rot, -a: Bool, -b: Bool, -l: Bool, y: Yes(H.enters(M.meet(0n, d, r), a, b))) -> Yes((Bool.not(P.same_rot(r, B.back(d))) || l) && True{}):
  match d r:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      {==}
    case Game.East{} Game.West{}:
      Empty.absurd(Yes((False{} || l) && True{}), A.false_true(y))
    case Game.East{} Game.South{}:
      {==}
    case Game.North{} Game.East{}:
      {==}
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      {==}
    case Game.North{} Game.South{}:
      Empty.absurd(Yes((False{} || l) && True{}), A.false_true(y))
    case Game.West{} Game.East{}:
      Empty.absurd(Yes((False{} || l) && True{}), A.false_true(y))
    case Game.West{} Game.North{}:
      {==}
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      {==}
    case Game.South{} Game.East{}:
      {==}
    case Game.South{} Game.North{}:
      Empty.absurd(Yes((False{} || l) && True{}), A.false_true(y))
    case Game.South{} Game.West{}:
      {==}
    case Game.South{} Game.South{}:
      {==}


def and_true(b: Bool, y: Yes(b)) -> Yes(b && True{}):
  match b:
    case True{}:
      y
    case False{}:
      y

def oven_adm(b: Bool, y: Yes(b)) -> Yes(b):
  y

def span_adm(w: Maybe<&2, B.Way>, +r: Game.Rot, +d: Game.Rot, +f: B.From, +item: M.Item, y: Yes(B.link_of(f) || B.not_ahead(w, d))) -> Yes(arrive(kind_link(w), r, d, f, item)):
  match w:
    case None{}:
      and_true(B.link_of(f), or_false(B.link_of(f), y))
    case Some{v}:
      {==}

def tray_adm(k: B.Dock, +r: Game.Rot, +d: Game.Rot, +f: B.From, +item: M.Item, -o: Bool, y: Yes(B.loads(k) && o)) -> Yes(arrive(kind_dock(k), r, d, f, item)):
  match k:
    case B.Loads{}:
      {==}
    case B.Hauls{}:
      Empty.absurd(Yes(arrive(Haul{}, r, d, f, item)), A.false_true(y))
    case B.Unloads{}:
      Empty.absurd(Yes(arrive(Drop{}, r, d, f, item)), A.false_true(y))

# What a block other than a sorter or gate admits, arrives.
def adm(b: B.Block, any: Bool, +pl: +List<B.Tile>, +on: +List<Bool>, +j: Nat, +x: Nat, +y0: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +lk: +List<Game.Link>, +d: Game.Rot, +f: B.From, item: M.Item,
    y: Yes(H.admits(Some{look(b, any, pl, on, j, B.Tile{b, x, y0, r, it, to, lk})}, d, f, item))) -> Yes(arrive(kd(sof(pl), j, B.Tile{b, x, y0, r, it, to, lk}), r, d, f, item)):
  match b any:
    case B.Smelter{} any:
      y
    case B.Node{} any:
      Empty.absurd(Yes(arrive(kd(sof(pl), j, B.Tile{B.Node{}, x, y0, r, it, to, lk}), r, d, f, item)), A.false_true(y))
    case B.Conveyor{} any:
      belt_adm(d, r, False{}, B.belt_of(f), B.link_of(f), y)
    case B.Titanium{} any:
      belt_adm(d, r, False{}, B.belt_of(f), B.link_of(f), y)
    case B.Armored{} any:
      belt_adm(d, r, True{}, B.belt_of(f), B.link_of(f), y)
    case B.Plastanium{} True{}:
      tray_adm(B.dock_at(docks0(pl, Nil{}), Some{j}), r, d, f, item, Bool.not(B.is_place(B.pick4(B.four(ways(pl, j, B.Tile{B.Plastanium{}, x, y0, r, it, to, lk})), r), B.index_of(f))), y)
    case B.Plastanium{} False{}:
      Empty.absurd(Yes(arrive(kd(sof(pl), j, B.Tile{B.Plastanium{}, x, y0, r, it, to, lk}), r, d, f, item)), A.false_true(y))
    case B.Junction{} any:
      {==}
    case B.Bridge{} any:
      span_adm(B.link_way(pl, B.Tile{B.Bridge{}, x, y0, r, it, to, lk}), r, d, f, item, y)
    case B.Phase{} any:
      span_adm(B.link_way(pl, B.Tile{B.Phase{}, x, y0, r, it, to, lk}), r, d, f, item, y)
    case B.Sorter{} any:
      Empty.absurd(Yes(arrive(kd(sof(pl), j, B.Tile{B.Sorter{}, x, y0, r, it, to, lk}), r, d, f, item)), A.false_true(y))
    case B.Inverted{} any:
      Empty.absurd(Yes(arrive(kd(sof(pl), j, B.Tile{B.Inverted{}, x, y0, r, it, to, lk}), r, d, f, item)), A.false_true(y))
    case B.Router{} any:
      {==}
    case B.Distributor{} any:
      {==}
    case B.Overflow{} any:
      Empty.absurd(Yes(arrive(kd(sof(pl), j, B.Tile{B.Overflow{}, x, y0, r, it, to, lk}), r, d, f, item)), A.false_true(y))
    case B.Underflow{} any:
      Empty.absurd(Yes(arrive(kd(sof(pl), j, B.Tile{B.Underflow{}, x, y0, r, it, to, lk}), r, d, f, item)), A.false_true(y))
    case B.Unloader{} any:
      Empty.absurd(Yes(arrive(kd(sof(pl), j, B.Tile{B.Unloader{}, x, y0, r, it, to, lk}), r, d, f, item)), A.false_true(y))
    case B.Driver{} any:
      Empty.absurd(Yes(arrive(kd(sof(pl), j, B.Tile{B.Driver{}, x, y0, r, it, to, lk}), r, d, f, item)), A.false_true(y))
    case B.Void{} any:
      Empty.absurd(Yes(arrive(kd(sof(pl), j, B.Tile{B.Void{}, x, y0, r, it, to, lk}), r, d, f, item)), A.false_true(y))

def not_or_fn(a: Bool, -b: Bool, g: Yes(a) -> Yes(b)) -> Yes(Bool.not(a) || b):
  match a:
    case True{}:
      g({==})
    case False{}:
      {==}

def gate_all(k: B.Valve, s: Bool, +a: Bool, +b: Bool, +c: Bool, +x: Yes(a), +y: Yes(b), +z: Yes(c)) -> Yes(H.gate_ways(k, s, a, b, c)):
  match k s:
    case B.Over{} s:
      Pl.and_i(a, b && c, x, Pl.and_i(b, c, y, z))
    case B.Under{} s:
      Pl.and_i(a, b && c, x, Pl.and_i(b, c, y, z))
    case B.Sort{} True{}:
      x
    case B.Sort{} False{}:
      Pl.and_i(b, c, y, z)
    case B.Invert{} True{}:
      x
    case B.Invert{} False{}:
      Pl.and_i(b, c, y, z)

# ---- From a block to one that touches it ----

# The sender is a smelter only for silicon.
def tame(o: Bool, item: M.Item) -> Bool:
  match item:
    case M.Coal{}:
      Bool.not(o)
    case M.Sand{}:
      Bool.not(o)
    case M.Silicon{}:
      True{}

def not_and(a: Bool, b: Bool, y: Yes(Bool.not(a))) -> Yes(Bool.not(a && b)):
  match a:
    case True{}:
      Empty.absurd(Yes(Bool.not(b)), A.false_true(y))
    case False{}:
      {==}

def not_and_r(a: Bool, b: Bool, y: Yes(Bool.not(b))) -> Yes(Bool.not(a && b)):
  match a:
    case True{}:
      y
    case False{}:
      {==}

def hop_fair(item: M.Item, +oi: Bool, +oj: Bool, +ti: Bool, v: Yes(tame(oi, item)), z: Yes(Bool.not(oj) || H.raw(item))) -> Yes(fair(oi, oj, ti, item)):
  match item:
    case M.Coal{}:
      not_and(oi, oj, v)
    case M.Sand{}:
      not_and(oi, oj, v)
    case M.Silicon{}:
      O.or_l(Bool.not(oj), ti, or_false(Bool.not(oj), z))

def gives_any(k: Role, +d: Game.Rot, +r: Game.Rot, +o: B.Sides, +u: Bool, y: Yes(gives(k, d, r, o, False{}))) -> Yes(gives(k, d, r, o, u)):
  match k:
    case Haul{}:
      O.or_r(u, P.same_rot(r, d), y)
    case Belt{}:
      y
    case Oven{}:
      y
    case Open{}:
      y
    case Beam{}:
      y
    case End{}:
      y
    case Load{}:
      y
    case Drop{}:
      y
    case Sink{}:
      y
    case Dead{}:
      y


def hop_aside(m: Maybe<&2, Game.Rot>, +d: Game.Rot, +kp: Role, +rp: Game.Rot, +o: B.Sides, +kq: Role, +rq: Game.Rot, +u: Bool, s: Yes(H.on_side(m, d)), g: Yes(gives(kp, d, rp, o, u)), t: Yes(takes(kq, d, rq))) ->
    Yes(aside(m, kp, rp, o, kq, rq, u)):
  match m:
    case None{}:
      Empty.absurd(Yes(False{}), A.false_true(s))
    case Some{+e}:
      %Equal.sym(Game.Rot, e, d, same_rot_e(e, d, s)) : Yes((gives(kp, _, rp, o, u) && takes(kq, _, rq)) || shoves(kp, _, rp))
      O.or_l(gives(kp, d, rp, o, u) && takes(kq, d, rq), shoves(kp, d, rp), Pl.and_i(gives(kp, d, rp, o, u), takes(kq, d, rq), g, t))

def hop(+pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +p: B.Tile, +a: Here(pl, i, p), +k: Nat, +t: B.Tile, +b: Here(pl, k, t), +d: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, +o: Yes(okay_at(rs, ls, i, item, c)),
    +v: Yes(tame(is_oven(kd(sof(pl), i, p)), item)), +g: Yes(gives(kd(sof(pl), i, p), d, B.rot_of(p), open_at(sof(pl), i), False{})), +nl: {B.link_of(f) == False{} : Bool}, +s: Yes(H.touches(Some{t}, p, d)),
    +y: Yes(arrive(kd(sof(pl), k, t), B.rot_of(t), d, f, item))) -> Yes(okay_at(rs, ls, k, item, c)):
  +ta = {takes(kd(sof(pl), k, t), d, B.rot_of(t)) : Bool}
  +en = {Bool.not(is_oven(kd(sof(pl), k, t))) || H.raw(item) : Bool}
  +tk = {or_false(ta, (%nl : Yes(ta || _) Pl.and_l(ta || B.link_of(f), en, y))) : Yes(ta)}
  passes(item, pl, on, n, rs, ls, cr, gr, cl, gl, i, p, a, k, t, b, c, o,
    O.or_l(aside(B.touching(p, t), kd(sof(pl), i, p), B.rot_of(p), open_at(sof(pl), i), kd(sof(pl), k, t), B.rot_of(t), is_unl(B.block_of(t))), beamed(link(sof(pl), p), k),
      hop_aside(B.touching(p, t), d, kd(sof(pl), i, p), B.rot_of(p), open_at(sof(pl), i), kd(sof(pl), k, t), B.rot_of(t), is_unl(B.block_of(t)), s,
        gives_any(kd(sof(pl), i, p), d, B.rot_of(p), open_at(sof(pl), i), is_unl(B.block_of(t)), g), tk)),
    hop_fair(item, is_oven(kd(sof(pl), i, p)), is_oven(kd(sof(pl), k, t)), is_tray(kd(sof(pl), i, p)), v, Pl.and_r(ta || B.link_of(f), en, y)))

def ways_beside(+pl: +List<B.Tile>, +i: Nat, +p: B.Tile) -> Yes(H.beside(ways(pl, i, p), pl, p)):
  H.permute_beside(B.row_at(Nil{}, i), B.near(pl, 0n, p), pl, p, H.near_touches(pl, p))

def gate_tame(item: M.Item) -> Yes(tame(False{}, item)):
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      {==}

def sink_ok(item: M.Item, r: Bool, l: Bool, +c: Nat, v: Yes(l), o: Yes(okay(r, l, item, c))) -> Yes(H.raw(item) || Nat.is_le(1n, c)):
  match item l:
    case M.Coal{} l:
      {==}
    case M.Sand{} l:
      {==}
    case M.Silicon{} True{}:
      o
    case M.Silicon{} False{}:
      Empty.absurd(Yes(Nat.is_le(1n, c)), A.false_true(v))

def spill_0(+j: Nat, +q: B.Tile, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +a: Here(pl, j, q), +d: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, arr: Yes(arrive(kd(sof(pl), j, q), B.rot_of(q), d, f, item)) -> Yes(okay_at(rs, ls, j, item, c))) ->
    Yes(H.spill(0n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{j}, B.part_at(looks(pl, 0n, pl, on), Some{j}), d, f, item, c)):
  {==}

def side_0(m: Maybe<&2, B.Tile>, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +p: B.Tile, +a: Here(pl, i, p), +k: Nat, +d: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, +o: Yes(okay_at(rs, ls, i, item, c)), +v: Yes(tame(is_oven(kd(sof(pl), i, p)), item)), +g: Yes(gives(kd(sof(pl), i, p), d, B.rot_of(p), open_at(sof(pl), i), False{})), +nl: {B.link_of(f) == False{} : Bool}, +e: {O.at(pl, k) == m : Maybe<&2, B.Tile>}, +s: Yes(H.touches(m, p, d))) ->
    Yes(H.spill(0n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{k}, B.part_at(looks(pl, 0n, pl, on), Some{k}), d, f, item, c)):
  match m:
    case None{}:
      Empty.absurd(Yes(H.spill(0n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{k}, B.part_at(looks(pl, 0n, pl, on), Some{k}), d, f, item, c)), A.false_true(s))
    case Some{+t}:
      spill_0(k, t, pl, on, n, rs, ls, cr, gr, cl, gl, vo, e, d, f, item, c, y => hop(pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, k, t, e, d, f, item, c, o, v, g, nl, s, y))

def way_0(k: Maybe<&2, Nat>, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +p: B.Tile, +a: Here(pl, i, p), +d: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, +o: Yes(okay_at(rs, ls, i, item, c)), +v: Yes(tame(is_oven(kd(sof(pl), i, p)), item)), +g: Yes(gives(kd(sof(pl), i, p), d, B.rot_of(p), open_at(sof(pl), i), False{})), +nl: {B.link_of(f) == False{} : Bool}, s: Yes(H.side_ok(k, d, pl, p))) ->
    Yes(H.spill(0n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), k, B.part_at(looks(pl, 0n, pl, on), k), d, f, item, c)):
  match k:
    case None{}:
      {==}
    case Some{+k}:
      side_0(O.at(pl, k), pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, k, d, f, item, c, o, v, g, nl, {==}, s)

def go_1(b: B.Block, +any: Bool, +x: Nat, +y0: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +lk: +List<Game.Link>, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +j: Nat, +a: Here(pl, j, B.Tile{b, x, y0, r, it, to, lk}), +d: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, arr: Yes(arrive(kd(sof(pl), j, B.Tile{b, x, y0, r, it, to, lk}), r, d, f, item)) -> Yes(okay_at(rs, ls, j, item, c))) ->
    Yes(H.spill(1n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{j}, Some{look(b, any, pl, on, j, B.Tile{b, x, y0, r, it, to, lk})}, d, f, item, c)):
  match b any:
    case B.Smelter{} any:
      +q = {B.Tile{B.Smelter{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Smelter{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Smelter{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Node{} any:
      +q = {B.Tile{B.Node{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Node{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Node{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Conveyor{} any:
      +q = {B.Tile{B.Conveyor{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Conveyor{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Conveyor{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Titanium{} any:
      +q = {B.Tile{B.Titanium{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Titanium{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Titanium{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Armored{} any:
      +q = {B.Tile{B.Armored{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Armored{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Armored{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Plastanium{} True{}:
      +q = {B.Tile{B.Plastanium{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Plastanium{}, True{}, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Plastanium{}, True{}, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Plastanium{} False{}:
      +q = {B.Tile{B.Plastanium{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Plastanium{}, False{}, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Plastanium{}, False{}, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Junction{} any:
      +q = {B.Tile{B.Junction{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Junction{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Junction{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Bridge{} any:
      +q = {B.Tile{B.Bridge{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Bridge{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Bridge{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Phase{} any:
      +q = {B.Tile{B.Phase{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Phase{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Phase{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Sorter{} any:
      +q = {B.Tile{B.Sorter{}, x, y0, r, it, to, lk} : B.Tile}
      +o = {arr({==}) : Yes(okay_at(rs, ls, j, item, c))}
      +v = {gate_tame(item) : Yes(tame(False{}, item))}
      +z = {ways_beside(pl, j, q) : Yes(H.beside(ways(pl, j, q), pl, q))}
      gate_all(B.Sort{}, B.straight(B.Sort{}, it, item), H.spill(0n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Sorter{}, x, y0, r, it, to, lk})), d), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Sorter{}, x, y0, r, it, to, lk})), d)), d, B.onward(Some{j}, B.Sort{}, f), item, c), H.spill(0n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Sorter{}, x, y0, r, it, to, lk})), B.right(d)), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Sorter{}, x, y0, r, it, to, lk})), B.right(d))), B.right(d), B.onward(Some{j}, B.Sort{}, f), item, c), H.spill(0n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Sorter{}, x, y0, r, it, to, lk})), B.left(d)), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Sorter{}, x, y0, r, it, to, lk})), B.left(d))), B.left(d), B.onward(Some{j}, B.Sort{}, f), item, c),
        way_0(B.pick4(B.four(ways(pl, j, q)), d), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, d, B.onward(Some{j}, B.Sort{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), d, pl, q, z)),
        way_0(B.pick4(B.four(ways(pl, j, q)), B.right(d)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, B.right(d), B.onward(Some{j}, B.Sort{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), B.right(d), pl, q, z)),
        way_0(B.pick4(B.four(ways(pl, j, q)), B.left(d)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, B.left(d), B.onward(Some{j}, B.Sort{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), B.left(d), pl, q, z)))
    case B.Inverted{} any:
      +q = {B.Tile{B.Inverted{}, x, y0, r, it, to, lk} : B.Tile}
      +o = {arr({==}) : Yes(okay_at(rs, ls, j, item, c))}
      +v = {gate_tame(item) : Yes(tame(False{}, item))}
      +z = {ways_beside(pl, j, q) : Yes(H.beside(ways(pl, j, q), pl, q))}
      gate_all(B.Invert{}, B.straight(B.Invert{}, it, item), H.spill(0n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Inverted{}, x, y0, r, it, to, lk})), d), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Inverted{}, x, y0, r, it, to, lk})), d)), d, B.onward(Some{j}, B.Invert{}, f), item, c), H.spill(0n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Inverted{}, x, y0, r, it, to, lk})), B.right(d)), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Inverted{}, x, y0, r, it, to, lk})), B.right(d))), B.right(d), B.onward(Some{j}, B.Invert{}, f), item, c), H.spill(0n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Inverted{}, x, y0, r, it, to, lk})), B.left(d)), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Inverted{}, x, y0, r, it, to, lk})), B.left(d))), B.left(d), B.onward(Some{j}, B.Invert{}, f), item, c),
        way_0(B.pick4(B.four(ways(pl, j, q)), d), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, d, B.onward(Some{j}, B.Invert{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), d, pl, q, z)),
        way_0(B.pick4(B.four(ways(pl, j, q)), B.right(d)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, B.right(d), B.onward(Some{j}, B.Invert{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), B.right(d), pl, q, z)),
        way_0(B.pick4(B.four(ways(pl, j, q)), B.left(d)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, B.left(d), B.onward(Some{j}, B.Invert{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), B.left(d), pl, q, z)))
    case B.Router{} any:
      +q = {B.Tile{B.Router{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Router{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Router{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Distributor{} any:
      +q = {B.Tile{B.Distributor{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Distributor{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Distributor{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Overflow{} any:
      +q = {B.Tile{B.Overflow{}, x, y0, r, it, to, lk} : B.Tile}
      +o = {arr({==}) : Yes(okay_at(rs, ls, j, item, c))}
      +v = {gate_tame(item) : Yes(tame(False{}, item))}
      +z = {ways_beside(pl, j, q) : Yes(H.beside(ways(pl, j, q), pl, q))}
      gate_all(B.Over{}, B.straight(B.Over{}, it, item), H.spill(0n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Overflow{}, x, y0, r, it, to, lk})), d), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Overflow{}, x, y0, r, it, to, lk})), d)), d, B.onward(Some{j}, B.Over{}, f), item, c), H.spill(0n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Overflow{}, x, y0, r, it, to, lk})), B.right(d)), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Overflow{}, x, y0, r, it, to, lk})), B.right(d))), B.right(d), B.onward(Some{j}, B.Over{}, f), item, c), H.spill(0n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Overflow{}, x, y0, r, it, to, lk})), B.left(d)), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Overflow{}, x, y0, r, it, to, lk})), B.left(d))), B.left(d), B.onward(Some{j}, B.Over{}, f), item, c),
        way_0(B.pick4(B.four(ways(pl, j, q)), d), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, d, B.onward(Some{j}, B.Over{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), d, pl, q, z)),
        way_0(B.pick4(B.four(ways(pl, j, q)), B.right(d)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, B.right(d), B.onward(Some{j}, B.Over{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), B.right(d), pl, q, z)),
        way_0(B.pick4(B.four(ways(pl, j, q)), B.left(d)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, B.left(d), B.onward(Some{j}, B.Over{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), B.left(d), pl, q, z)))
    case B.Underflow{} any:
      +q = {B.Tile{B.Underflow{}, x, y0, r, it, to, lk} : B.Tile}
      +o = {arr({==}) : Yes(okay_at(rs, ls, j, item, c))}
      +v = {gate_tame(item) : Yes(tame(False{}, item))}
      +z = {ways_beside(pl, j, q) : Yes(H.beside(ways(pl, j, q), pl, q))}
      gate_all(B.Under{}, B.straight(B.Under{}, it, item), H.spill(0n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Underflow{}, x, y0, r, it, to, lk})), d), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Underflow{}, x, y0, r, it, to, lk})), d)), d, B.onward(Some{j}, B.Under{}, f), item, c), H.spill(0n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Underflow{}, x, y0, r, it, to, lk})), B.right(d)), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Underflow{}, x, y0, r, it, to, lk})), B.right(d))), B.right(d), B.onward(Some{j}, B.Under{}, f), item, c), H.spill(0n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Underflow{}, x, y0, r, it, to, lk})), B.left(d)), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Underflow{}, x, y0, r, it, to, lk})), B.left(d))), B.left(d), B.onward(Some{j}, B.Under{}, f), item, c),
        way_0(B.pick4(B.four(ways(pl, j, q)), d), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, d, B.onward(Some{j}, B.Under{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), d, pl, q, z)),
        way_0(B.pick4(B.four(ways(pl, j, q)), B.right(d)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, B.right(d), B.onward(Some{j}, B.Under{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), B.right(d), pl, q, z)),
        way_0(B.pick4(B.four(ways(pl, j, q)), B.left(d)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, B.left(d), B.onward(Some{j}, B.Under{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), B.left(d), pl, q, z)))
    case B.Unloader{} any:
      +q = {B.Tile{B.Unloader{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Unloader{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Unloader{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Driver{} any:
      +q = {B.Tile{B.Driver{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Driver{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Driver{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Void{} any:
      +o = {arr({==}) : Yes(okay_at(rs, ls, j, item, c))}
      Pl.and_i(H.raw(item) || Nat.is_le(1n, c), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), Game.East{}, item, c),
        sink_ok(item, pos(rk(rs, j)), pos(rk(ls, j)), c, each_at(~Reach, ~drained, Reach{ls}, pl, j, B.Tile{B.Void{}, x, y0, r, it, to, lk}, a, vo), o),
        lands_ok(pl, rs, ls, j, B.Tile{B.Void{}, x, y0, r, it, to, lk}, a, Game.East{}, item, c, o))

# With fuel 1, whatever arrives lands on a mark.
def spill_1(+j: Nat, q: B.Tile, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +a: Here(pl, j, q), +d: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, arr: Yes(arrive(kd(sof(pl), j, q), B.rot_of(q), d, f, item)) -> Yes(okay_at(rs, ls, j, item, c))) ->
    Yes(H.spill(1n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{j}, B.part_at(looks(pl, 0n, pl, on), Some{j}), d, f, item, c)):
  match q:
    case B.Tile{+b, +x, +y0, +r, +it, +to, +lk}:
      %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, looks(pl, 0n, pl, on), j), Some{look(b, B.has_tray(pl), pl, on, j, B.Tile{b, x, y0, r, it, to, lk})}, look_at(pl, on, j, B.Tile{b, x, y0, r, it, to, lk}, a)) :
        Yes(H.spill(1n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{j}, _, d, f, item, c))
      go_1(b, B.has_tray(pl), x, y0, r, it, to, lk, pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, a, d, f, item, c, arr)

def side_1(m: Maybe<&2, B.Tile>, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +p: B.Tile, +a: Here(pl, i, p), +k: Nat, +d: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, +o: Yes(okay_at(rs, ls, i, item, c)), +v: Yes(tame(is_oven(kd(sof(pl), i, p)), item)), +g: Yes(gives(kd(sof(pl), i, p), d, B.rot_of(p), open_at(sof(pl), i), False{})), +nl: {B.link_of(f) == False{} : Bool}, +e: {O.at(pl, k) == m : Maybe<&2, B.Tile>}, +s: Yes(H.touches(m, p, d))) ->
    Yes(H.spill(1n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{k}, B.part_at(looks(pl, 0n, pl, on), Some{k}), d, f, item, c)):
  match m:
    case None{}:
      Empty.absurd(Yes(H.spill(1n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{k}, B.part_at(looks(pl, 0n, pl, on), Some{k}), d, f, item, c)), A.false_true(s))
    case Some{+t}:
      spill_1(k, t, pl, on, n, rs, ls, cr, gr, cl, gl, vo, e, d, f, item, c, y => hop(pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, k, t, e, d, f, item, c, o, v, g, nl, s, y))

def way_1(k: Maybe<&2, Nat>, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +p: B.Tile, +a: Here(pl, i, p), +d: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, +o: Yes(okay_at(rs, ls, i, item, c)), +v: Yes(tame(is_oven(kd(sof(pl), i, p)), item)), +g: Yes(gives(kd(sof(pl), i, p), d, B.rot_of(p), open_at(sof(pl), i), False{})), +nl: {B.link_of(f) == False{} : Bool}, s: Yes(H.side_ok(k, d, pl, p))) ->
    Yes(H.spill(1n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), k, B.part_at(looks(pl, 0n, pl, on), k), d, f, item, c)):
  match k:
    case None{}:
      {==}
    case Some{+k}:
      side_1(O.at(pl, k), pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, k, d, f, item, c, o, v, g, nl, {==}, s)

def go_2(b: B.Block, +any: Bool, +x: Nat, +y0: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +lk: +List<Game.Link>, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +j: Nat, +a: Here(pl, j, B.Tile{b, x, y0, r, it, to, lk}), +d: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, arr: Yes(arrive(kd(sof(pl), j, B.Tile{b, x, y0, r, it, to, lk}), r, d, f, item)) -> Yes(okay_at(rs, ls, j, item, c))) ->
    Yes(H.spill(2n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{j}, Some{look(b, any, pl, on, j, B.Tile{b, x, y0, r, it, to, lk})}, d, f, item, c)):
  match b any:
    case B.Smelter{} any:
      +q = {B.Tile{B.Smelter{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Smelter{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Smelter{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Node{} any:
      +q = {B.Tile{B.Node{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Node{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Node{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Conveyor{} any:
      +q = {B.Tile{B.Conveyor{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Conveyor{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Conveyor{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Titanium{} any:
      +q = {B.Tile{B.Titanium{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Titanium{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Titanium{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Armored{} any:
      +q = {B.Tile{B.Armored{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Armored{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Armored{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Plastanium{} True{}:
      +q = {B.Tile{B.Plastanium{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Plastanium{}, True{}, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Plastanium{}, True{}, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Plastanium{} False{}:
      +q = {B.Tile{B.Plastanium{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Plastanium{}, False{}, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Plastanium{}, False{}, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Junction{} any:
      +q = {B.Tile{B.Junction{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Junction{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Junction{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Bridge{} any:
      +q = {B.Tile{B.Bridge{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Bridge{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Bridge{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Phase{} any:
      +q = {B.Tile{B.Phase{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Phase{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Phase{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Sorter{} any:
      +q = {B.Tile{B.Sorter{}, x, y0, r, it, to, lk} : B.Tile}
      +o = {arr({==}) : Yes(okay_at(rs, ls, j, item, c))}
      +v = {gate_tame(item) : Yes(tame(False{}, item))}
      +z = {ways_beside(pl, j, q) : Yes(H.beside(ways(pl, j, q), pl, q))}
      gate_all(B.Sort{}, B.straight(B.Sort{}, it, item), H.spill(1n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Sorter{}, x, y0, r, it, to, lk})), d), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Sorter{}, x, y0, r, it, to, lk})), d)), d, B.onward(Some{j}, B.Sort{}, f), item, c), H.spill(1n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Sorter{}, x, y0, r, it, to, lk})), B.right(d)), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Sorter{}, x, y0, r, it, to, lk})), B.right(d))), B.right(d), B.onward(Some{j}, B.Sort{}, f), item, c), H.spill(1n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Sorter{}, x, y0, r, it, to, lk})), B.left(d)), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Sorter{}, x, y0, r, it, to, lk})), B.left(d))), B.left(d), B.onward(Some{j}, B.Sort{}, f), item, c),
        way_1(B.pick4(B.four(ways(pl, j, q)), d), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, d, B.onward(Some{j}, B.Sort{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), d, pl, q, z)),
        way_1(B.pick4(B.four(ways(pl, j, q)), B.right(d)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, B.right(d), B.onward(Some{j}, B.Sort{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), B.right(d), pl, q, z)),
        way_1(B.pick4(B.four(ways(pl, j, q)), B.left(d)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, B.left(d), B.onward(Some{j}, B.Sort{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), B.left(d), pl, q, z)))
    case B.Inverted{} any:
      +q = {B.Tile{B.Inverted{}, x, y0, r, it, to, lk} : B.Tile}
      +o = {arr({==}) : Yes(okay_at(rs, ls, j, item, c))}
      +v = {gate_tame(item) : Yes(tame(False{}, item))}
      +z = {ways_beside(pl, j, q) : Yes(H.beside(ways(pl, j, q), pl, q))}
      gate_all(B.Invert{}, B.straight(B.Invert{}, it, item), H.spill(1n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Inverted{}, x, y0, r, it, to, lk})), d), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Inverted{}, x, y0, r, it, to, lk})), d)), d, B.onward(Some{j}, B.Invert{}, f), item, c), H.spill(1n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Inverted{}, x, y0, r, it, to, lk})), B.right(d)), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Inverted{}, x, y0, r, it, to, lk})), B.right(d))), B.right(d), B.onward(Some{j}, B.Invert{}, f), item, c), H.spill(1n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Inverted{}, x, y0, r, it, to, lk})), B.left(d)), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Inverted{}, x, y0, r, it, to, lk})), B.left(d))), B.left(d), B.onward(Some{j}, B.Invert{}, f), item, c),
        way_1(B.pick4(B.four(ways(pl, j, q)), d), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, d, B.onward(Some{j}, B.Invert{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), d, pl, q, z)),
        way_1(B.pick4(B.four(ways(pl, j, q)), B.right(d)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, B.right(d), B.onward(Some{j}, B.Invert{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), B.right(d), pl, q, z)),
        way_1(B.pick4(B.four(ways(pl, j, q)), B.left(d)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, B.left(d), B.onward(Some{j}, B.Invert{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), B.left(d), pl, q, z)))
    case B.Router{} any:
      +q = {B.Tile{B.Router{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Router{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Router{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Distributor{} any:
      +q = {B.Tile{B.Distributor{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Distributor{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Distributor{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Overflow{} any:
      +q = {B.Tile{B.Overflow{}, x, y0, r, it, to, lk} : B.Tile}
      +o = {arr({==}) : Yes(okay_at(rs, ls, j, item, c))}
      +v = {gate_tame(item) : Yes(tame(False{}, item))}
      +z = {ways_beside(pl, j, q) : Yes(H.beside(ways(pl, j, q), pl, q))}
      gate_all(B.Over{}, B.straight(B.Over{}, it, item), H.spill(1n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Overflow{}, x, y0, r, it, to, lk})), d), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Overflow{}, x, y0, r, it, to, lk})), d)), d, B.onward(Some{j}, B.Over{}, f), item, c), H.spill(1n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Overflow{}, x, y0, r, it, to, lk})), B.right(d)), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Overflow{}, x, y0, r, it, to, lk})), B.right(d))), B.right(d), B.onward(Some{j}, B.Over{}, f), item, c), H.spill(1n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Overflow{}, x, y0, r, it, to, lk})), B.left(d)), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Overflow{}, x, y0, r, it, to, lk})), B.left(d))), B.left(d), B.onward(Some{j}, B.Over{}, f), item, c),
        way_1(B.pick4(B.four(ways(pl, j, q)), d), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, d, B.onward(Some{j}, B.Over{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), d, pl, q, z)),
        way_1(B.pick4(B.four(ways(pl, j, q)), B.right(d)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, B.right(d), B.onward(Some{j}, B.Over{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), B.right(d), pl, q, z)),
        way_1(B.pick4(B.four(ways(pl, j, q)), B.left(d)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, B.left(d), B.onward(Some{j}, B.Over{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), B.left(d), pl, q, z)))
    case B.Underflow{} any:
      +q = {B.Tile{B.Underflow{}, x, y0, r, it, to, lk} : B.Tile}
      +o = {arr({==}) : Yes(okay_at(rs, ls, j, item, c))}
      +v = {gate_tame(item) : Yes(tame(False{}, item))}
      +z = {ways_beside(pl, j, q) : Yes(H.beside(ways(pl, j, q), pl, q))}
      gate_all(B.Under{}, B.straight(B.Under{}, it, item), H.spill(1n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Underflow{}, x, y0, r, it, to, lk})), d), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Underflow{}, x, y0, r, it, to, lk})), d)), d, B.onward(Some{j}, B.Under{}, f), item, c), H.spill(1n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Underflow{}, x, y0, r, it, to, lk})), B.right(d)), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Underflow{}, x, y0, r, it, to, lk})), B.right(d))), B.right(d), B.onward(Some{j}, B.Under{}, f), item, c), H.spill(1n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Underflow{}, x, y0, r, it, to, lk})), B.left(d)), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Underflow{}, x, y0, r, it, to, lk})), B.left(d))), B.left(d), B.onward(Some{j}, B.Under{}, f), item, c),
        way_1(B.pick4(B.four(ways(pl, j, q)), d), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, d, B.onward(Some{j}, B.Under{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), d, pl, q, z)),
        way_1(B.pick4(B.four(ways(pl, j, q)), B.right(d)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, B.right(d), B.onward(Some{j}, B.Under{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), B.right(d), pl, q, z)),
        way_1(B.pick4(B.four(ways(pl, j, q)), B.left(d)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, B.left(d), B.onward(Some{j}, B.Under{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), B.left(d), pl, q, z)))
    case B.Unloader{} any:
      +q = {B.Tile{B.Unloader{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Unloader{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Unloader{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Driver{} any:
      +q = {B.Tile{B.Driver{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Driver{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Driver{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Void{} any:
      +o = {arr({==}) : Yes(okay_at(rs, ls, j, item, c))}
      Pl.and_i(H.raw(item) || Nat.is_le(1n, c), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), Game.East{}, item, c),
        sink_ok(item, pos(rk(rs, j)), pos(rk(ls, j)), c, each_at(~Reach, ~drained, Reach{ls}, pl, j, B.Tile{B.Void{}, x, y0, r, it, to, lk}, a, vo), o),
        lands_ok(pl, rs, ls, j, B.Tile{B.Void{}, x, y0, r, it, to, lk}, a, Game.East{}, item, c, o))

# With fuel 2, whatever arrives lands on a mark.
def spill_2(+j: Nat, q: B.Tile, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +a: Here(pl, j, q), +d: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, arr: Yes(arrive(kd(sof(pl), j, q), B.rot_of(q), d, f, item)) -> Yes(okay_at(rs, ls, j, item, c))) ->
    Yes(H.spill(2n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{j}, B.part_at(looks(pl, 0n, pl, on), Some{j}), d, f, item, c)):
  match q:
    case B.Tile{+b, +x, +y0, +r, +it, +to, +lk}:
      %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, looks(pl, 0n, pl, on), j), Some{look(b, B.has_tray(pl), pl, on, j, B.Tile{b, x, y0, r, it, to, lk})}, look_at(pl, on, j, B.Tile{b, x, y0, r, it, to, lk}, a)) :
        Yes(H.spill(2n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{j}, _, d, f, item, c))
      go_2(b, B.has_tray(pl), x, y0, r, it, to, lk, pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, a, d, f, item, c, arr)

def side_2(m: Maybe<&2, B.Tile>, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +p: B.Tile, +a: Here(pl, i, p), +k: Nat, +d: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, +o: Yes(okay_at(rs, ls, i, item, c)), +v: Yes(tame(is_oven(kd(sof(pl), i, p)), item)), +g: Yes(gives(kd(sof(pl), i, p), d, B.rot_of(p), open_at(sof(pl), i), False{})), +nl: {B.link_of(f) == False{} : Bool}, +e: {O.at(pl, k) == m : Maybe<&2, B.Tile>}, +s: Yes(H.touches(m, p, d))) ->
    Yes(H.spill(2n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{k}, B.part_at(looks(pl, 0n, pl, on), Some{k}), d, f, item, c)):
  match m:
    case None{}:
      Empty.absurd(Yes(H.spill(2n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{k}, B.part_at(looks(pl, 0n, pl, on), Some{k}), d, f, item, c)), A.false_true(s))
    case Some{+t}:
      spill_2(k, t, pl, on, n, rs, ls, cr, gr, cl, gl, vo, e, d, f, item, c, y => hop(pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, k, t, e, d, f, item, c, o, v, g, nl, s, y))

def way_2(k: Maybe<&2, Nat>, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +p: B.Tile, +a: Here(pl, i, p), +d: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, +o: Yes(okay_at(rs, ls, i, item, c)), +v: Yes(tame(is_oven(kd(sof(pl), i, p)), item)), +g: Yes(gives(kd(sof(pl), i, p), d, B.rot_of(p), open_at(sof(pl), i), False{})), +nl: {B.link_of(f) == False{} : Bool}, s: Yes(H.side_ok(k, d, pl, p))) ->
    Yes(H.spill(2n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), k, B.part_at(looks(pl, 0n, pl, on), k), d, f, item, c)):
  match k:
    case None{}:
      {==}
    case Some{+k}:
      side_2(O.at(pl, k), pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, k, d, f, item, c, o, v, g, nl, {==}, s)

def go_3(b: B.Block, +any: Bool, +x: Nat, +y0: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +lk: +List<Game.Link>, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +j: Nat, +a: Here(pl, j, B.Tile{b, x, y0, r, it, to, lk}), +d: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, arr: Yes(arrive(kd(sof(pl), j, B.Tile{b, x, y0, r, it, to, lk}), r, d, f, item)) -> Yes(okay_at(rs, ls, j, item, c))) ->
    Yes(H.spill(3n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{j}, Some{look(b, any, pl, on, j, B.Tile{b, x, y0, r, it, to, lk})}, d, f, item, c)):
  match b any:
    case B.Smelter{} any:
      +q = {B.Tile{B.Smelter{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Smelter{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Smelter{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Node{} any:
      +q = {B.Tile{B.Node{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Node{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Node{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Conveyor{} any:
      +q = {B.Tile{B.Conveyor{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Conveyor{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Conveyor{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Titanium{} any:
      +q = {B.Tile{B.Titanium{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Titanium{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Titanium{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Armored{} any:
      +q = {B.Tile{B.Armored{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Armored{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Armored{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Plastanium{} True{}:
      +q = {B.Tile{B.Plastanium{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Plastanium{}, True{}, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Plastanium{}, True{}, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Plastanium{} False{}:
      +q = {B.Tile{B.Plastanium{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Plastanium{}, False{}, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Plastanium{}, False{}, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Junction{} any:
      +q = {B.Tile{B.Junction{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Junction{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Junction{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Bridge{} any:
      +q = {B.Tile{B.Bridge{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Bridge{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Bridge{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Phase{} any:
      +q = {B.Tile{B.Phase{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Phase{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Phase{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Sorter{} any:
      +q = {B.Tile{B.Sorter{}, x, y0, r, it, to, lk} : B.Tile}
      +o = {arr({==}) : Yes(okay_at(rs, ls, j, item, c))}
      +v = {gate_tame(item) : Yes(tame(False{}, item))}
      +z = {ways_beside(pl, j, q) : Yes(H.beside(ways(pl, j, q), pl, q))}
      gate_all(B.Sort{}, B.straight(B.Sort{}, it, item), H.spill(2n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Sorter{}, x, y0, r, it, to, lk})), d), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Sorter{}, x, y0, r, it, to, lk})), d)), d, B.onward(Some{j}, B.Sort{}, f), item, c), H.spill(2n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Sorter{}, x, y0, r, it, to, lk})), B.right(d)), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Sorter{}, x, y0, r, it, to, lk})), B.right(d))), B.right(d), B.onward(Some{j}, B.Sort{}, f), item, c), H.spill(2n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Sorter{}, x, y0, r, it, to, lk})), B.left(d)), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Sorter{}, x, y0, r, it, to, lk})), B.left(d))), B.left(d), B.onward(Some{j}, B.Sort{}, f), item, c),
        way_2(B.pick4(B.four(ways(pl, j, q)), d), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, d, B.onward(Some{j}, B.Sort{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), d, pl, q, z)),
        way_2(B.pick4(B.four(ways(pl, j, q)), B.right(d)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, B.right(d), B.onward(Some{j}, B.Sort{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), B.right(d), pl, q, z)),
        way_2(B.pick4(B.four(ways(pl, j, q)), B.left(d)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, B.left(d), B.onward(Some{j}, B.Sort{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), B.left(d), pl, q, z)))
    case B.Inverted{} any:
      +q = {B.Tile{B.Inverted{}, x, y0, r, it, to, lk} : B.Tile}
      +o = {arr({==}) : Yes(okay_at(rs, ls, j, item, c))}
      +v = {gate_tame(item) : Yes(tame(False{}, item))}
      +z = {ways_beside(pl, j, q) : Yes(H.beside(ways(pl, j, q), pl, q))}
      gate_all(B.Invert{}, B.straight(B.Invert{}, it, item), H.spill(2n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Inverted{}, x, y0, r, it, to, lk})), d), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Inverted{}, x, y0, r, it, to, lk})), d)), d, B.onward(Some{j}, B.Invert{}, f), item, c), H.spill(2n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Inverted{}, x, y0, r, it, to, lk})), B.right(d)), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Inverted{}, x, y0, r, it, to, lk})), B.right(d))), B.right(d), B.onward(Some{j}, B.Invert{}, f), item, c), H.spill(2n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Inverted{}, x, y0, r, it, to, lk})), B.left(d)), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Inverted{}, x, y0, r, it, to, lk})), B.left(d))), B.left(d), B.onward(Some{j}, B.Invert{}, f), item, c),
        way_2(B.pick4(B.four(ways(pl, j, q)), d), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, d, B.onward(Some{j}, B.Invert{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), d, pl, q, z)),
        way_2(B.pick4(B.four(ways(pl, j, q)), B.right(d)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, B.right(d), B.onward(Some{j}, B.Invert{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), B.right(d), pl, q, z)),
        way_2(B.pick4(B.four(ways(pl, j, q)), B.left(d)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, B.left(d), B.onward(Some{j}, B.Invert{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), B.left(d), pl, q, z)))
    case B.Router{} any:
      +q = {B.Tile{B.Router{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Router{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Router{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Distributor{} any:
      +q = {B.Tile{B.Distributor{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Distributor{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Distributor{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Overflow{} any:
      +q = {B.Tile{B.Overflow{}, x, y0, r, it, to, lk} : B.Tile}
      +o = {arr({==}) : Yes(okay_at(rs, ls, j, item, c))}
      +v = {gate_tame(item) : Yes(tame(False{}, item))}
      +z = {ways_beside(pl, j, q) : Yes(H.beside(ways(pl, j, q), pl, q))}
      gate_all(B.Over{}, B.straight(B.Over{}, it, item), H.spill(2n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Overflow{}, x, y0, r, it, to, lk})), d), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Overflow{}, x, y0, r, it, to, lk})), d)), d, B.onward(Some{j}, B.Over{}, f), item, c), H.spill(2n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Overflow{}, x, y0, r, it, to, lk})), B.right(d)), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Overflow{}, x, y0, r, it, to, lk})), B.right(d))), B.right(d), B.onward(Some{j}, B.Over{}, f), item, c), H.spill(2n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Overflow{}, x, y0, r, it, to, lk})), B.left(d)), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Overflow{}, x, y0, r, it, to, lk})), B.left(d))), B.left(d), B.onward(Some{j}, B.Over{}, f), item, c),
        way_2(B.pick4(B.four(ways(pl, j, q)), d), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, d, B.onward(Some{j}, B.Over{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), d, pl, q, z)),
        way_2(B.pick4(B.four(ways(pl, j, q)), B.right(d)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, B.right(d), B.onward(Some{j}, B.Over{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), B.right(d), pl, q, z)),
        way_2(B.pick4(B.four(ways(pl, j, q)), B.left(d)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, B.left(d), B.onward(Some{j}, B.Over{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), B.left(d), pl, q, z)))
    case B.Underflow{} any:
      +q = {B.Tile{B.Underflow{}, x, y0, r, it, to, lk} : B.Tile}
      +o = {arr({==}) : Yes(okay_at(rs, ls, j, item, c))}
      +v = {gate_tame(item) : Yes(tame(False{}, item))}
      +z = {ways_beside(pl, j, q) : Yes(H.beside(ways(pl, j, q), pl, q))}
      gate_all(B.Under{}, B.straight(B.Under{}, it, item), H.spill(2n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Underflow{}, x, y0, r, it, to, lk})), d), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Underflow{}, x, y0, r, it, to, lk})), d)), d, B.onward(Some{j}, B.Under{}, f), item, c), H.spill(2n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Underflow{}, x, y0, r, it, to, lk})), B.right(d)), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Underflow{}, x, y0, r, it, to, lk})), B.right(d))), B.right(d), B.onward(Some{j}, B.Under{}, f), item, c), H.spill(2n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), B.pick4(B.four(ways(pl, j, B.Tile{B.Underflow{}, x, y0, r, it, to, lk})), B.left(d)), B.part_at(looks(pl, 0n, pl, on), B.pick4(B.four(ways(pl, j, B.Tile{B.Underflow{}, x, y0, r, it, to, lk})), B.left(d))), B.left(d), B.onward(Some{j}, B.Under{}, f), item, c),
        way_2(B.pick4(B.four(ways(pl, j, q)), d), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, d, B.onward(Some{j}, B.Under{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), d, pl, q, z)),
        way_2(B.pick4(B.four(ways(pl, j, q)), B.right(d)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, B.right(d), B.onward(Some{j}, B.Under{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), B.right(d), pl, q, z)),
        way_2(B.pick4(B.four(ways(pl, j, q)), B.left(d)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, q, a, B.left(d), B.onward(Some{j}, B.Under{}, f), item, c, o, v, {==}, {==}, H.four_ok(ways(pl, j, q), B.left(d), pl, q, z)))
    case B.Unloader{} any:
      +q = {B.Tile{B.Unloader{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Unloader{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Unloader{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Driver{} any:
      +q = {B.Tile{B.Driver{}, x, y0, r, it, to, lk} : B.Tile}
      +w = {look(B.Driver{}, any, pl, on, j, q) : B.Part}
      not_or_fn(H.admits(Some{w}, d, f, item), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), H.lane_of(Some{w}, d), item, c),
        y => lands_ok(pl, rs, ls, j, q, a, H.lane_of(Some{w}, d), item, c, arr(adm(B.Driver{}, any, pl, on, j, x, y0, r, it, to, lk, d, f, item, y))))
    case B.Void{} any:
      +o = {arr({==}) : Yes(okay_at(rs, ls, j, item, c))}
      Pl.and_i(H.raw(item) || Nat.is_le(1n, c), H.lands(H.mark_at(marks_go(pl, 0n, rs, ls), Some{j}), Game.East{}, item, c),
        sink_ok(item, pos(rk(rs, j)), pos(rk(ls, j)), c, each_at(~Reach, ~drained, Reach{ls}, pl, j, B.Tile{B.Void{}, x, y0, r, it, to, lk}, a, vo), o),
        lands_ok(pl, rs, ls, j, B.Tile{B.Void{}, x, y0, r, it, to, lk}, a, Game.East{}, item, c, o))

# With fuel 3, whatever arrives lands on a mark.
def spill_3(+j: Nat, q: B.Tile, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +a: Here(pl, j, q), +d: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, arr: Yes(arrive(kd(sof(pl), j, q), B.rot_of(q), d, f, item)) -> Yes(okay_at(rs, ls, j, item, c))) ->
    Yes(H.spill(3n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{j}, B.part_at(looks(pl, 0n, pl, on), Some{j}), d, f, item, c)):
  match q:
    case B.Tile{+b, +x, +y0, +r, +it, +to, +lk}:
      %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, looks(pl, 0n, pl, on), j), Some{look(b, B.has_tray(pl), pl, on, j, B.Tile{b, x, y0, r, it, to, lk})}, look_at(pl, on, j, B.Tile{b, x, y0, r, it, to, lk}, a)) :
        Yes(H.spill(3n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{j}, _, d, f, item, c))
      go_3(b, B.has_tray(pl), x, y0, r, it, to, lk, pl, on, n, rs, ls, cr, gr, cl, gl, vo, j, a, d, f, item, c, arr)

def side_3(m: Maybe<&2, B.Tile>, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +p: B.Tile, +a: Here(pl, i, p), +k: Nat, +d: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, +o: Yes(okay_at(rs, ls, i, item, c)), +v: Yes(tame(is_oven(kd(sof(pl), i, p)), item)), +g: Yes(gives(kd(sof(pl), i, p), d, B.rot_of(p), open_at(sof(pl), i), False{})), +nl: {B.link_of(f) == False{} : Bool}, +e: {O.at(pl, k) == m : Maybe<&2, B.Tile>}, +s: Yes(H.touches(m, p, d))) ->
    Yes(H.spill(3n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{k}, B.part_at(looks(pl, 0n, pl, on), Some{k}), d, f, item, c)):
  match m:
    case None{}:
      Empty.absurd(Yes(H.spill(3n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{k}, B.part_at(looks(pl, 0n, pl, on), Some{k}), d, f, item, c)), A.false_true(s))
    case Some{+t}:
      spill_3(k, t, pl, on, n, rs, ls, cr, gr, cl, gl, vo, e, d, f, item, c, y => hop(pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, k, t, e, d, f, item, c, o, v, g, nl, s, y))

def way_3(k: Maybe<&2, Nat>, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +p: B.Tile, +a: Here(pl, i, p), +d: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, +o: Yes(okay_at(rs, ls, i, item, c)), +v: Yes(tame(is_oven(kd(sof(pl), i, p)), item)), +g: Yes(gives(kd(sof(pl), i, p), d, B.rot_of(p), open_at(sof(pl), i), False{})), +nl: {B.link_of(f) == False{} : Bool}, s: Yes(H.side_ok(k, d, pl, p))) ->
    Yes(H.spill(3n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), k, B.part_at(looks(pl, 0n, pl, on), k), d, f, item, c)):
  match k:
    case None{}:
      {==}
    case Some{+k}:
      side_3(O.at(pl, k), pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, k, d, f, item, c, o, v, g, nl, {==}, s)

# ---- What a block sends ----

# raws: whether it hands out raw items.
def kk(+raws: Bool, l: Bool) -> H.Kinds:
  H.Kinds{raws, raws, True{}, Bool.not(l)}

def same_ones(l: Bool) -> Yes(Nat.is_le(M.ones(l), M.ones(Bool.not(Bool.not(l))))):
  match l:
    case True{}:
      {==}
    case False{}:
      {==}

def flow_raw(+pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +p: B.Tile, +a: Here(pl, i, p), +to: Maybe<&2, Nat>, +d: Game.Rot, +f: B.From, +g: Yes(gives(kd(sof(pl), i, p), d, B.rot_of(p), open_at(sof(pl), i), False{})),
    +nl: {B.link_of(f) == False{} : Bool}, +s: Yes(H.side_ok(to, d, pl, p)), +z: Yes(pos(rk(rs, i)) && Bool.not(is_oven(kd(sof(pl), i, p))))) ->
    Yes(H.spill(3n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), to, B.part_at(looks(pl, 0n, pl, on), to), d, f, M.Coal{}, 0n) && H.spill(3n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), to, B.part_at(looks(pl, 0n, pl, on), to), d, f, M.Sand{}, 0n)):
  +r = {Pl.and_l(pos(rk(rs, i)), Bool.not(is_oven(kd(sof(pl), i, p))), z) : Yes(pos(rk(rs, i)))}
  +v = {Pl.and_r(pos(rk(rs, i)), Bool.not(is_oven(kd(sof(pl), i, p))), z) : Yes(Bool.not(is_oven(kd(sof(pl), i, p))))}
  Pl.and_i(H.spill(3n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), to, B.part_at(looks(pl, 0n, pl, on), to), d, f, M.Coal{}, 0n), H.spill(3n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), to, B.part_at(looks(pl, 0n, pl, on), to), d, f, M.Sand{}, 0n),
    way_3(to, pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, d, f, M.Coal{}, 0n, r, v, g, nl, s), way_3(to, pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, d, f, M.Sand{}, 0n, r, v, g, nl, s))

def two_go(+a: Bool, +b: Bool, +c: Bool, +y: Yes(a && b), z: Yes(c)) -> Yes(a && (b && c)):
  Pl.and_i(a, b && c, Pl.and_l(a, b, y), Pl.and_i(b, c, Pl.and_r(a, b, y), z))

def flow_two(raws: Bool, +a: Bool, +b: Bool, +c: Bool, +h: Bool, x: Yes(H.imp(raws, h)), f: Yes(h) -> Yes(a && b), z: Yes(c)) -> Yes(H.imp(raws, a) && (H.imp(raws, b) && c)):
  match raws:
    case True{}:
      two_go(a, b, c, f(x), z)
    case False{}:
      z

def flowing(+raws: Bool, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +p: B.Tile, +a: Here(pl, i, p), +to: Maybe<&2, Nat>, +d: Game.Rot, +f: B.From, +hr: Yes(H.imp(raws, pos(rk(rs, i)) && Bool.not(is_oven(kd(sof(pl), i, p))))),
    +g: Yes(gives(kd(sof(pl), i, p), d, B.rot_of(p), open_at(sof(pl), i), False{})), +nl: {B.link_of(f) == False{} : Bool}, +s: Yes(H.side_ok(to, d, pl, p))) ->
    Yes(H.flow(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), kk(raws, pos(rk(ls, i))), to, d, f)):
  +c = {M.ones(Bool.not(Bool.not(pos(rk(ls, i))))) : Nat}
  flow_two(raws, H.spill(3n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), to, B.part_at(looks(pl, 0n, pl, on), to), d, f, M.Coal{}, 0n), H.spill(3n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), to, B.part_at(looks(pl, 0n, pl, on), to), d, f, M.Sand{}, 0n),
    H.spill(3n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), to, B.part_at(looks(pl, 0n, pl, on), to), d, f, M.Silicon{}, c), pos(rk(rs, i)) && Bool.not(is_oven(kd(sof(pl), i, p))), hr,
    z => flow_raw(pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, to, d, f, g, nl, s, z),
    way_3(to, pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, d, f, M.Silicon{}, c, same_ones(pos(rk(ls, i))), {==}, g, nl, s))

# The block gives on every side that is open.
def side_gives(+o: B.Sides, +k: Role, +r: Game.Rot, +w: B.Sides, +d: Game.Rot) -> Bool:
  H.imp(B.bit(o, d), gives(k, d, r, w, False{}))

def all_gives(+o: B.Sides, +k: Role, +r: Game.Rot, +w: B.Sides) -> Bool:
  side_gives(o, k, r, w, Game.East{}) && (side_gives(o, k, r, w, Game.North{}) && (side_gives(o, k, r, w, Game.West{}) && side_gives(o, k, r, w, Game.South{})))

def gives_go(d: Game.Rot, -o: B.Sides, -k: Role, -r: Game.Rot, -w: B.Sides, e: Yes(side_gives(o, k, r, w, Game.East{})), n: Yes(side_gives(o, k, r, w, Game.North{})),
    v: Yes(side_gives(o, k, r, w, Game.West{})), s: Yes(side_gives(o, k, r, w, Game.South{}))) -> Yes(side_gives(o, k, r, w, d)):
  match d:
    case Game.East{}:
      e
    case Game.North{}:
      n
    case Game.West{}:
      v
    case Game.South{}:
      s

def gives_get(d: Game.Rot, +o: B.Sides, +k: Role, +r: Game.Rot, +w: B.Sides, +y: Yes(all_gives(o, k, r, w))) -> Yes(side_gives(o, k, r, w, d)):
  +e = {side_gives(o, k, r, w, Game.East{}) : Bool}
  +n = {side_gives(o, k, r, w, Game.North{}) : Bool}
  +v = {side_gives(o, k, r, w, Game.West{}) : Bool}
  +s = {side_gives(o, k, r, w, Game.South{}) : Bool}
  gives_go(d, o, k, r, w, Pl.and_l(e, n && (v && s), y), Pl.and_l(n, v && s, Pl.and_r(e, n && (v && s), y)), Pl.and_l(v, s, Pl.and_r(n, v && s, Pl.and_r(e, n && (v && s), y))),
    Pl.and_r(v, s, Pl.and_r(n, v && s, Pl.and_r(e, n && (v && s), y))))

def around_ok(ws: +List<B.Way>, +raws: Bool, +open: B.Sides, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +p: B.Tile, +a: Here(pl, i, p), +f: B.From, +hr: Yes(H.imp(raws, pos(rk(rs, i)) && Bool.not(is_oven(kd(sof(pl), i, p))))),
    +g: Yes(all_gives(open, kd(sof(pl), i, p), B.rot_of(p), open_at(sof(pl), i))), +nl: {B.link_of(f) == False{} : Bool}, +bs: Yes(H.beside(ws, pl, p))) ->
    Yes(H.around(ws, open, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), kk(raws, pos(rk(ls, i))), f)):
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+to, +d}, +rest}:
      Pl.and_i(H.imp(B.bit(open, d), H.flow(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), kk(raws, pos(rk(ls, i))), Some{to}, d, f)), H.around(rest, open, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), kk(raws, pos(rk(ls, i))), f),
        H.imp_fn(B.bit(open, d), H.flow(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), kk(raws, pos(rk(ls, i))), Some{to}, d, f), y =>
          flowing(raws, pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, Some{to}, d, f, hr,
            H.imp_get(B.bit(open, d), gives(kd(sof(pl), i, p), d, B.rot_of(p), open_at(sof(pl), i), False{}), gives_get(d, open, kd(sof(pl), i, p), B.rot_of(p), open_at(sof(pl), i), g), y),
            nl, Pl.and_l(H.touches(O.at(pl, to), p, d), H.beside(rest, pl, p), bs))),
        around_ok(rest, raws, open, pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, f, hr, g, nl, Pl.and_r(H.touches(O.at(pl, to), p, d), H.beside(rest, pl, p), bs)))

# ---- Along a link ----

def light_oven(k: Role, y: Yes(Bool.not(heavy(k)))) -> Yes(Bool.not(is_oven(k))):
  match k:
    case Belt{}:
      {==}
    case Oven{}:
      y
    case Open{}:
      {==}
    case Beam{}:
      {==}
    case End{}:
      {==}
    case Load{}:
      {==}
    case Haul{}:
      {==}
    case Drop{}:
      {==}
    case Sink{}:
      {==}
    case Dead{}:
      {==}


def link_fair(item: M.Item, +oi: Bool, +oj: Bool, +ti: Bool, v: Yes(Bool.not(oj))) -> Yes(fair(oi, oj, ti, item)):
  match item:
    case M.Coal{}:
      not_and_r(oi, oj, v)
    case M.Sand{}:
      not_and_r(oi, oj, v)
    case M.Silicon{}:
      O.or_l(Bool.not(oj), ti, v)

def eq_self(k: Nat) -> Yes(Nat.is_eq(k, k)):
  match k:
    case 0n:
      {==}
    case 1n+p:
      eq_self(p)

def beam_self(+pl: +List<B.Tile>, +p: B.Tile, +k: Nat, +d: Game.Rot, +e: {B.link_way(pl, p) == Some{B.Way{k, d}} : Maybe<&2, B.Way>}) -> Yes(beamed(link(sof(pl), p), k)):
  %Equal.sym(Maybe<&2, B.Way>, B.link_way(pl, p), Some{B.Way{k, d}}, e) : Yes(beamed(_, k))
  eq_self(k)

def link_step(+pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +p: B.Tile, +a: Here(pl, i, p), +k: Nat, +t: B.Tile, +b: Here(pl, k, t), +d: Game.Rot, +item: M.Item, +c: Nat, +o: Yes(okay_at(rs, ls, i, item, c)),
    +e: {B.link_way(pl, p) == Some{B.Way{k, d}} : Maybe<&2, B.Way>}) -> Yes(okay_at(rs, ls, k, item, c)):
  +y = {beam_self(pl, p, k, d, e) : Yes(beamed(link(sof(pl), p), k))}
  passes(item, pl, on, n, rs, ls, cr, gr, cl, gl, i, p, a, k, t, b, c, o,
    O.or_r(aside(B.touching(p, t), kd(sof(pl), i, p), B.rot_of(p), open_at(sof(pl), i), kd(sof(pl), k, t), B.rot_of(t), is_unl(B.block_of(t))), beamed(link(sof(pl), p), k), y),
    link_fair(item, is_oven(kd(sof(pl), i, p)), is_oven(kd(sof(pl), k, t)), is_tray(kd(sof(pl), i, p)),
      light_oven(kd(sof(pl), k, t), kd_span(sof(pl), k, t, Pl.and_r(is_span(B.block_of(p)), is_span(B.block_of(t)), link_span(sof(pl), p, k, t, b, y))))))

def link_go(m: Maybe<&2, B.Tile>, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +p: B.Tile, +a: Here(pl, i, p), +k: Nat, +d: Game.Rot, +f: B.From, +item: M.Item, +c: Nat, +o: Yes(okay_at(rs, ls, i, item, c)),
    +e: {B.link_way(pl, p) == Some{B.Way{k, d}} : Maybe<&2, B.Way>}, +h: {O.at(pl, k) == m : Maybe<&2, B.Tile>}) ->
    Yes(H.spill(3n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{k}, B.part_at(looks(pl, 0n, pl, on), Some{k}), d, f, item, c)):
  match m:
    case None{}:
      %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, looks(pl, 0n, pl, on), k), None{}, look_none(pl, 0n, pl, on, k, h)) : Yes(H.spill(3n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{k}, _, d, f, item, c))
      {==}
    case Some{+t}:
      spill_3(k, t, pl, on, n, rs, ls, cr, gr, cl, gl, vo, h, d, f, item, c, y => link_step(pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, k, t, h, d, item, c, o, e))

def link_raw(+pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +p: B.Tile, +a: Here(pl, i, p), +k: Nat, +d: Game.Rot, +f: B.From, +e: {B.link_way(pl, p) == Some{B.Way{k, d}} : Maybe<&2, B.Way>}, +r: Yes(pos(rk(rs, i)))) ->
    Yes(H.spill(3n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{k}, B.part_at(looks(pl, 0n, pl, on), Some{k}), d, f, M.Coal{}, 0n) && H.spill(3n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{k}, B.part_at(looks(pl, 0n, pl, on), Some{k}), d, f, M.Sand{}, 0n)):
  Pl.and_i(H.spill(3n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{k}, B.part_at(looks(pl, 0n, pl, on), Some{k}), d, f, M.Coal{}, 0n), H.spill(3n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{k}, B.part_at(looks(pl, 0n, pl, on), Some{k}), d, f, M.Sand{}, 0n),
    link_go(O.at(pl, k), pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, k, d, f, M.Coal{}, 0n, r, e, {==}), link_go(O.at(pl, k), pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, k, d, f, M.Sand{}, 0n, r, e, {==}))

def imp_self(r: Bool) -> Yes(H.imp(r, r)):
  match r:
    case True{}:
      {==}
    case False{}:
      {==}

def imp_yes(r: Bool, -b: Bool, y: Yes(b)) -> Yes(H.imp(r, b)):
  match r:
    case True{}:
      y
    case False{}:
      {==}

def imp_two(r: Bool, +b: Bool, y: Yes(b)) -> Yes(H.imp(r, r && b)):
  match r:
    case True{}:
      y
    case False{}:
      {==}

def link_flow(+pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +p: B.Tile, +a: Here(pl, i, p), +k: Nat, +d: Game.Rot, +f: B.From, +e: {B.link_way(pl, p) == Some{B.Way{k, d}} : Maybe<&2, B.Way>}) ->
    Yes(H.flow(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), kk(pos(rk(rs, i)), pos(rk(ls, i))), Some{k}, d, f)):
  +c = {M.ones(Bool.not(Bool.not(pos(rk(ls, i))))) : Nat}
  flow_two(pos(rk(rs, i)), H.spill(3n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{k}, B.part_at(looks(pl, 0n, pl, on), Some{k}), d, f, M.Coal{}, 0n), H.spill(3n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{k}, B.part_at(looks(pl, 0n, pl, on), Some{k}), d, f, M.Sand{}, 0n),
    H.spill(3n, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), Some{k}, B.part_at(looks(pl, 0n, pl, on), Some{k}), d, f, M.Silicon{}, c), pos(rk(rs, i)), imp_self(pos(rk(rs, i))),
    r => link_raw(pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, k, d, f, e, r),
    link_go(O.at(pl, k), pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, k, d, f, M.Silicon{}, c, same_ones(pos(rk(ls, i))), e, {==}))

# ---- Plastanium conveyors: the stack goes on ----

def shove_aside(m: Maybe<&2, Game.Rot>, +d: Game.Rot, +kp: Role, +o: B.Sides, +kq: Role, +rq: Game.Rot, +u: Bool, s: Yes(H.on_side(m, d)), g: Yes(is_tray(kp))) -> Yes(aside(m, kp, d, o, kq, rq, u)):
  match m:
    case None{}:
      Empty.absurd(Yes(False{}), A.false_true(s))
    case Some{+e}:
      %Equal.sym(Game.Rot, e, d, same_rot_e(e, d, s)) : Yes((gives(kp, _, d, o, u) && takes(kq, _, rq)) || (is_tray(kp) && P.same_rot(d, _)))
      O.or_r(gives(kp, d, d, o, u) && takes(kq, d, rq), is_tray(kp) && P.same_rot(d, d), Pl.and_i(is_tray(kp), P.same_rot(d, d), g, same_rot_refl(d)))

def shove_fair(item: M.Item, +oi: Bool, +oj: Bool, +ti: Bool, +v: Yes(Bool.not(oi)), g: Yes(ti)) -> Yes(fair(oi, oj, ti, item)):
  match item:
    case M.Coal{}:
      not_and(oi, oj, v)
    case M.Sand{}:
      not_and(oi, oj, v)
    case M.Silicon{}:
      O.or_r(Bool.not(oj), ti, g)

def shove(+pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +p: B.Tile, +a: Here(pl, i, p), +k: Nat, +t: B.Tile, +b: Here(pl, k, t), +item: M.Item, +c: Nat, +o: Yes(okay_at(rs, ls, i, item, c)), +g: Yes(is_tray(kd(sof(pl), i, p))), +v: Yes(Bool.not(is_oven(kd(sof(pl), i, p)))),
    +s: Yes(H.touches(Some{t}, p, B.rot_of(p)))) -> Yes(okay_at(rs, ls, k, item, c)):
  passes(item, pl, on, n, rs, ls, cr, gr, cl, gl, i, p, a, k, t, b, c, o,
    O.or_l(aside(B.touching(p, t), kd(sof(pl), i, p), B.rot_of(p), open_at(sof(pl), i), kd(sof(pl), k, t), B.rot_of(t), is_unl(B.block_of(t))), beamed(link(sof(pl), p), k),
      shove_aside(B.touching(p, t), B.rot_of(p), kd(sof(pl), i, p), open_at(sof(pl), i), kd(sof(pl), k, t), B.rot_of(t), is_unl(B.block_of(t)), s, g)),
    shove_fair(item, is_oven(kd(sof(pl), i, p)), is_oven(kd(sof(pl), k, t)), is_tray(kd(sof(pl), i, p)), v, g))

def shunt_raw(+pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +p: B.Tile, +a: Here(pl, i, p), +k: Nat, +t: B.Tile, +h: Here(pl, k, t), +g: Yes(is_tray(kd(sof(pl), i, p))), +v: Yes(Bool.not(is_oven(kd(sof(pl), i, p)))), +s: Yes(H.touches(Some{t}, p, B.rot_of(p))), +r: Yes(pos(rk(rs, i)))) ->
    Yes(H.land(kk(pos(rk(rs, k)), pos(rk(ls, k))), M.Coal{}, 0n) && H.land(kk(pos(rk(rs, k)), pos(rk(ls, k))), M.Sand{}, 0n)):
  Pl.and_i(H.land(kk(pos(rk(rs, k)), pos(rk(ls, k))), M.Coal{}, 0n), H.land(kk(pos(rk(rs, k)), pos(rk(ls, k))), M.Sand{}, 0n),
    okay_land(pos(rk(rs, k)), pos(rk(ls, k)), Game.East{}, M.Coal{}, 0n, shove(pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, k, t, h, M.Coal{}, 0n, r, g, v, s)),
    okay_land(pos(rk(rs, k)), pos(rk(ls, k)), Game.East{}, M.Sand{}, 0n, shove(pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, k, t, h, M.Sand{}, 0n, r, g, v, s)))

def shunt_go(m: Maybe<&2, B.Tile>, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +p: B.Tile, +a: Here(pl, i, p), +k: Nat, +g: Yes(is_tray(kd(sof(pl), i, p))), +v: Yes(Bool.not(is_oven(kd(sof(pl), i, p)))), +h: {O.at(pl, k) == m : Maybe<&2, B.Tile>}, +s: Yes(H.touches(m, p, B.rot_of(p)))) ->
    Yes(H.shunt(kk(pos(rk(rs, i)), pos(rk(ls, i))), H.mark_at(marks_go(pl, 0n, rs, ls), Some{k}))):
  match m:
    case None{}:
      Empty.absurd(Yes(H.shunt(kk(pos(rk(rs, i)), pos(rk(ls, i))), H.mark_at(marks_go(pl, 0n, rs, ls), Some{k}))), A.false_true(s))
    case Some{+t}:
      +c = {M.ones(Bool.not(Bool.not(pos(rk(ls, i))))) : Nat}
      +kj = {kk(pos(rk(rs, k)), pos(rk(ls, k))) : H.Kinds}
      %Equal.sym(Maybe<&2, H.Mark>, List.get(&2, H.Mark, marks_go(pl, 0n, rs, ls), k), Some{mark_i(rs, ls, k)}, get_mark0(pl, rs, ls, k, t, h)) : Yes(H.shunt(kk(pos(rk(rs, i)), pos(rk(ls, i))), _))
      flow_two(pos(rk(rs, i)), H.land(kj, M.Coal{}, 0n), H.land(kj, M.Sand{}, 0n), H.land(kj, M.Silicon{}, c), pos(rk(rs, i)), imp_self(pos(rk(rs, i))),
        r => shunt_raw(pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, k, t, h, g, v, s, r),
        okay_land(pos(rk(rs, k)), pos(rk(ls, k)), Game.East{}, M.Silicon{}, c, shove(pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, k, t, h, M.Silicon{}, c, same_ones(pos(rk(ls, i))), g, v, s)))

def shunt_ok(k: Maybe<&2, Nat>, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +p: B.Tile, +a: Here(pl, i, p), +g: Yes(is_tray(kd(sof(pl), i, p))), +v: Yes(Bool.not(is_oven(kd(sof(pl), i, p)))), s: Yes(H.side_ok(k, B.rot_of(p), pl, p))) ->
    Yes(H.shunt(kk(pos(rk(rs, i)), pos(rk(ls, i))), H.mark_at(marks_go(pl, 0n, rs, ls), k))):
  match k:
    case None{}:
      {==}
    case Some{+k}:
      shunt_go(O.at(pl, k), pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, k, g, v, {==}, s)

# ---- Every block sends to marks ----

def end_gives(o: B.Sides, +r: Game.Rot) -> Yes(all_gives(o, End{}, r, o)):
  match o:
    case B.Sides{+e, +n, +w, +s}:
      Pl.and_i(H.imp(e, e), H.imp(n, n) && (H.imp(w, w) && H.imp(s, s)), imp_self(e), Pl.and_i(H.imp(n, n), H.imp(w, w) && H.imp(s, s), imp_self(n), Pl.and_i(H.imp(w, w), H.imp(s, s), imp_self(w), imp_self(s))))

def send_Bridge(w: Maybe<&2, B.Way>, +x: Nat, +y0: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +lk: +List<Game.Link>, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +a: Here(pl, i, B.Tile{B.Bridge{}, x, y0, r, it, to, lk}), +e: {B.link_way(pl, B.Tile{B.Bridge{}, x, y0, r, it, to, lk}) == w : Maybe<&2, B.Way>}) ->
    Yes(H.sends(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), i, B.Span{False{}, B.bool_at(on, i), w, B.open_sides(pl, i), ways(pl, i, B.Tile{B.Bridge{}, x, y0, r, it, to, lk})}, mark_i(rs, ls, i))):
  match w:
    case Some{B.Way{+k, +d}}:
      link_flow(pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, B.Tile{B.Bridge{}, x, y0, r, it, to, lk}, a, k, d, B.linked(i), e)
    case None{}:
      +p = {B.Tile{B.Bridge{}, x, y0, r, it, to, lk} : B.Tile}
      around_ok(ways(pl, i, p), pos(rk(rs, i)), B.open_sides(pl, i), pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, B.plain(i),
        (%Equal.sym(Maybe<&2, B.Way>, B.link_way(pl, p), None{}, e) : Yes(H.imp(pos(rk(rs, i)), pos(rk(rs, i)) && Bool.not(is_oven(kind_link(_)))))
         imp_two(pos(rk(rs, i)), True{}, {==})),
        (%Equal.sym(Maybe<&2, B.Way>, B.link_way(pl, p), None{}, e) : Yes(all_gives(B.open_sides(pl, i), kind_link(_), r, B.open_sides(pl, i)))
         end_gives(B.open_sides(pl, i), r)), {==}, ways_beside(pl, i, p))

def send_Phase(w: Maybe<&2, B.Way>, +x: Nat, +y0: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +lk: +List<Game.Link>, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +a: Here(pl, i, B.Tile{B.Phase{}, x, y0, r, it, to, lk}), +e: {B.link_way(pl, B.Tile{B.Phase{}, x, y0, r, it, to, lk}) == w : Maybe<&2, B.Way>}) ->
    Yes(H.sends(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), i, B.Span{True{}, B.bool_at(on, i), w, B.open_sides(pl, i), ways(pl, i, B.Tile{B.Phase{}, x, y0, r, it, to, lk})}, mark_i(rs, ls, i))):
  match w:
    case Some{B.Way{+k, +d}}:
      link_flow(pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, B.Tile{B.Phase{}, x, y0, r, it, to, lk}, a, k, d, B.linked(i), e)
    case None{}:
      +p = {B.Tile{B.Phase{}, x, y0, r, it, to, lk} : B.Tile}
      around_ok(ways(pl, i, p), pos(rk(rs, i)), B.open_sides(pl, i), pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, B.plain(i),
        (%Equal.sym(Maybe<&2, B.Way>, B.link_way(pl, p), None{}, e) : Yes(H.imp(pos(rk(rs, i)), pos(rk(rs, i)) && Bool.not(is_oven(kind_link(_)))))
         imp_two(pos(rk(rs, i)), True{}, {==})),
        (%Equal.sym(Maybe<&2, B.Way>, B.link_way(pl, p), None{}, e) : Yes(all_gives(B.open_sides(pl, i), kind_link(_), r, B.open_sides(pl, i)))
         end_gives(B.open_sides(pl, i), r)), {==}, ways_beside(pl, i, p))

def send_tray(k: B.Dock, +x: Nat, +y0: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +lk: +List<Game.Link>, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +a: Here(pl, i, B.Tile{B.Plastanium{}, x, y0, r, it, to, lk}), +e: {B.dock_at(docks0(pl, Nil{}), Some{i}) == k : B.Dock}) ->
    Yes(H.sends(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), i, B.Stack{k, B.pick4(B.four(ways(pl, i, B.Tile{B.Plastanium{}, x, y0, r, it, to, lk})), r), ways(pl, i, B.Tile{B.Plastanium{}, x, y0, r, it, to, lk})}, mark_i(rs, ls, i))):
  match k:
    case B.Unloads{}:
      +p = {B.Tile{B.Plastanium{}, x, y0, r, it, to, lk} : B.Tile}
      Pl.and_i(H.around(ways(pl, i, p), B.all_sides(), looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), kk(pos(rk(rs, i)), pos(rk(ls, i))), B.plain(i)), True{},
        around_ok(ways(pl, i, p), pos(rk(rs, i)), B.all_sides(), pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, B.plain(i),
          (%Equal.sym(B.Dock, B.dock_at(docks0(pl, Nil{}), Some{i}), B.Unloads{}, e) : Yes(H.imp(pos(rk(rs, i)), pos(rk(rs, i)) && Bool.not(is_oven(kind_dock(_)))))
           imp_two(pos(rk(rs, i)), True{}, {==})),
          (%Equal.sym(B.Dock, B.dock_at(docks0(pl, Nil{}), Some{i}), B.Unloads{}, e) : Yes(all_gives(B.all_sides(), kind_dock(_), r, B.open_sides(pl, i)))
           {==}), {==}, ways_beside(pl, i, p)), {==})
    case B.Loads{}:
      +p = {B.Tile{B.Plastanium{}, x, y0, r, it, to, lk} : B.Tile}
      shunt_ok(B.pick4(B.four(ways(pl, i, p)), r), pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a,
        (%Equal.sym(B.Dock, B.dock_at(docks0(pl, Nil{}), Some{i}), B.Loads{}, e) : Yes(is_tray(kind_dock(_)))
         {==}),
        (%Equal.sym(B.Dock, B.dock_at(docks0(pl, Nil{}), Some{i}), B.Loads{}, e) : Yes(Bool.not(is_oven(kind_dock(_))))
         {==}),
        H.four_ok(ways(pl, i, p), r, pl, p, ways_beside(pl, i, p)))
    case B.Hauls{}:
      +p = {B.Tile{B.Plastanium{}, x, y0, r, it, to, lk} : B.Tile}
      shunt_ok(B.pick4(B.four(ways(pl, i, p)), r), pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a,
        (%Equal.sym(B.Dock, B.dock_at(docks0(pl, Nil{}), Some{i}), B.Hauls{}, e) : Yes(is_tray(kind_dock(_)))
         {==}),
        (%Equal.sym(B.Dock, B.dock_at(docks0(pl, Nil{}), Some{i}), B.Hauls{}, e) : Yes(Bool.not(is_oven(kind_dock(_))))
         {==}),
        H.four_ok(ways(pl, i, p), r, pl, p, ways_beside(pl, i, p)))

def send_look(b: B.Block, any: Bool, +x: Nat, +y0: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +lk: +List<Game.Link>, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +a: Here(pl, i, B.Tile{b, x, y0, r, it, to, lk})) -> Yes(H.sends(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), i, look(b, any, pl, on, i, B.Tile{b, x, y0, r, it, to, lk}), mark_i(rs, ls, i))):
  match b any:
    case B.Smelter{} any:
      +p = {B.Tile{B.Smelter{}, x, y0, r, it, to, lk} : B.Tile}
      Pl.and_i(H.imp(H.fed(B.bool_at(on, i), kk(pos(rk(rs, i)), pos(rk(ls, i)))), True{}), H.around(ways(pl, i, p), B.all_sides(), looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), kk(False{}, pos(rk(ls, i))), B.plain(i)), imp_yes(H.fed(B.bool_at(on, i), kk(pos(rk(rs, i)), pos(rk(ls, i)))), True{}, {==}),
        around_ok(ways(pl, i, p), False{}, B.all_sides(), pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, B.plain(i), {==}, {==}, {==}, ways_beside(pl, i, p)))
    case B.Node{} any:
      {==}
    case B.Conveyor{} any:
      +p = {B.Tile{B.Conveyor{}, x, y0, r, it, to, lk} : B.Tile}
      flowing(pos(rk(rs, i)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, B.pick4(B.four(ways(pl, i, p)), r), r, B.From{i, True{}, False{}, False{}, False{}, False{}}, imp_two(pos(rk(rs, i)), True{}, {==}), same_rot_refl(r), {==}, H.four_ok(ways(pl, i, p), r, pl, p, ways_beside(pl, i, p)))
    case B.Titanium{} any:
      +p = {B.Tile{B.Titanium{}, x, y0, r, it, to, lk} : B.Tile}
      flowing(pos(rk(rs, i)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, B.pick4(B.four(ways(pl, i, p)), r), r, B.From{i, True{}, False{}, False{}, False{}, False{}}, imp_two(pos(rk(rs, i)), True{}, {==}), same_rot_refl(r), {==}, H.four_ok(ways(pl, i, p), r, pl, p, ways_beside(pl, i, p)))
    case B.Armored{} any:
      +p = {B.Tile{B.Armored{}, x, y0, r, it, to, lk} : B.Tile}
      flowing(pos(rk(rs, i)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, B.pick4(B.four(ways(pl, i, p)), r), r, B.From{i, True{}, False{}, False{}, False{}, False{}}, imp_two(pos(rk(rs, i)), True{}, {==}), same_rot_refl(r), {==}, H.four_ok(ways(pl, i, p), r, pl, p, ways_beside(pl, i, p)))
    case B.Plastanium{} True{}:
      send_tray(B.dock_at(docks0(pl, Nil{}), Some{i}), x, y0, r, it, to, lk, pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, a, {==})
    case B.Plastanium{} False{}:
      {==}
    case B.Junction{} any:
      +p = {B.Tile{B.Junction{}, x, y0, r, it, to, lk} : B.Tile}
      Pl.and_i(H.flow(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), kk(pos(rk(rs, i)), pos(rk(ls, i))), B.pick4(B.four(ways(pl, i, p)), Game.East{}), Game.East{}, B.plain(i)), H.flow(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), kk(pos(rk(rs, i)), pos(rk(ls, i))), B.pick4(B.four(ways(pl, i, p)), Game.North{}), Game.North{}, B.plain(i)) && (H.flow(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), kk(pos(rk(rs, i)), pos(rk(ls, i))), B.pick4(B.four(ways(pl, i, p)), Game.West{}), Game.West{}, B.plain(i)) && H.flow(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), kk(pos(rk(rs, i)), pos(rk(ls, i))), B.pick4(B.four(ways(pl, i, p)), Game.South{}), Game.South{}, B.plain(i))), flowing(pos(rk(rs, i)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, B.pick4(B.four(ways(pl, i, p)), Game.East{}), Game.East{}, B.plain(i), imp_two(pos(rk(rs, i)), True{}, {==}), {==}, {==}, H.four_ok(ways(pl, i, p), Game.East{}, pl, p, ways_beside(pl, i, p))),
        Pl.and_i(H.flow(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), kk(pos(rk(rs, i)), pos(rk(ls, i))), B.pick4(B.four(ways(pl, i, p)), Game.North{}), Game.North{}, B.plain(i)), H.flow(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), kk(pos(rk(rs, i)), pos(rk(ls, i))), B.pick4(B.four(ways(pl, i, p)), Game.West{}), Game.West{}, B.plain(i)) && H.flow(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), kk(pos(rk(rs, i)), pos(rk(ls, i))), B.pick4(B.four(ways(pl, i, p)), Game.South{}), Game.South{}, B.plain(i)), flowing(pos(rk(rs, i)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, B.pick4(B.four(ways(pl, i, p)), Game.North{}), Game.North{}, B.plain(i), imp_two(pos(rk(rs, i)), True{}, {==}), {==}, {==}, H.four_ok(ways(pl, i, p), Game.North{}, pl, p, ways_beside(pl, i, p))),
        Pl.and_i(H.flow(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), kk(pos(rk(rs, i)), pos(rk(ls, i))), B.pick4(B.four(ways(pl, i, p)), Game.West{}), Game.West{}, B.plain(i)), H.flow(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), kk(pos(rk(rs, i)), pos(rk(ls, i))), B.pick4(B.four(ways(pl, i, p)), Game.South{}), Game.South{}, B.plain(i)), flowing(pos(rk(rs, i)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, B.pick4(B.four(ways(pl, i, p)), Game.West{}), Game.West{}, B.plain(i), imp_two(pos(rk(rs, i)), True{}, {==}), {==}, {==}, H.four_ok(ways(pl, i, p), Game.West{}, pl, p, ways_beside(pl, i, p))), flowing(pos(rk(rs, i)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, B.pick4(B.four(ways(pl, i, p)), Game.South{}), Game.South{}, B.plain(i), imp_two(pos(rk(rs, i)), True{}, {==}), {==}, {==}, H.four_ok(ways(pl, i, p), Game.South{}, pl, p, ways_beside(pl, i, p))))))
    case B.Bridge{} any:
      send_Bridge(B.link_way(pl, B.Tile{B.Bridge{}, x, y0, r, it, to, lk}), x, y0, r, it, to, lk, pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, a, {==})
    case B.Phase{} any:
      send_Phase(B.link_way(pl, B.Tile{B.Phase{}, x, y0, r, it, to, lk}), x, y0, r, it, to, lk, pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, a, {==})
    case B.Sorter{} any:
      {==}
    case B.Inverted{} any:
      {==}
    case B.Router{} any:
      +p = {B.Tile{B.Router{}, x, y0, r, it, to, lk} : B.Tile}
      around_ok(ways(pl, i, p), pos(rk(rs, i)), B.all_sides(), pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, B.plain(i), imp_two(pos(rk(rs, i)), True{}, {==}), {==}, {==}, ways_beside(pl, i, p))
    case B.Distributor{} any:
      +p = {B.Tile{B.Distributor{}, x, y0, r, it, to, lk} : B.Tile}
      around_ok(ways(pl, i, p), pos(rk(rs, i)), B.all_sides(), pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, B.plain(i), imp_two(pos(rk(rs, i)), True{}, {==}), {==}, {==}, ways_beside(pl, i, p))
    case B.Overflow{} any:
      {==}
    case B.Underflow{} any:
      {==}
    case B.Unloader{} any:
      {==}
    case B.Driver{} any:
      {==}
    case B.Void{} any:
      {==}

def send_tile(t: B.Tile, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +a: Here(pl, i, t)) -> Yes(H.sends(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), i, look(B.block_of(t), B.has_tray(pl), pl, on, i, t), mark_i(rs, ls, i))):
  match t:
    case B.Tile{+b, +x, +y0, +r, +it, +to, +lk}:
      send_look(b, B.has_tray(pl), x, y0, r, it, to, lk, pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, a)

def sends_all(ts: +List<B.Tile>, +k: Nat, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +e: {O.from(pl, k) == ts : +List<B.Tile>}) ->
    Yes(H.all_send(looks(ts, k, pl, on), marks_go(ts, k, rs, ls), k, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +l}:
      Pl.and_i(H.sends(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), k, look(B.block_of(t), B.has_tray(pl), pl, on, k, t), mark_i(rs, ls, k)), H.all_send(looks(l, 1n+k, pl, on), marks_go(l, 1n+k, rs, ls), 1n+k, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls)),
        send_tile(t, pl, on, n, rs, ls, cr, gr, cl, gl, vo, k, O.here(pl, k, t, l, e)), sends_all(l, 1n+k, pl, on, n, rs, ls, cr, gr, cl, gl, vo, O.next(pl, k, t, l, e)))

# ---- The first state is marked ----

# An unloader takes from its neighbour t only what may stand on it.
def src_dock(k: B.Dock, +d: Game.Rot, +r: Game.Rot, +o: B.Sides, y: Yes(Bool.not(B.loads(k)))) -> Yes(gives(kind_dock(k), d, r, o, True{})):
  match k:
    case B.Loads{}:
      Empty.absurd(Yes(gives(Load{}, d, r, o, True{})), A.false_true(y))
    case B.Hauls{}:
      {==}
    case B.Unloads{}:
      {==}

def src(b: B.Block, any: Bool, +pl: +List<B.Tile>, +on: +List<Bool>, +j: Nat, +x: Nat, +y0: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +lk: +List<Game.Link>, +d: Game.Rot, +o: B.Sides,
    y: Yes(H.source(Some{look(b, any, pl, on, j, B.Tile{b, x, y0, r, it, to, lk})}))) -> Yes(gives(kd(sof(pl), j, B.Tile{b, x, y0, r, it, to, lk}), d, r, o, True{})):
  match b any:
    case B.Smelter{} any:
      {==}
    case B.Node{} any:
      Empty.absurd(Yes(gives(kd(sof(pl), j, B.Tile{B.Node{}, x, y0, r, it, to, lk}), d, r, o, True{})), A.false_true(y))
    case B.Conveyor{} any:
      Empty.absurd(Yes(gives(kd(sof(pl), j, B.Tile{B.Conveyor{}, x, y0, r, it, to, lk}), d, r, o, True{})), A.false_true(y))
    case B.Titanium{} any:
      Empty.absurd(Yes(gives(kd(sof(pl), j, B.Tile{B.Titanium{}, x, y0, r, it, to, lk}), d, r, o, True{})), A.false_true(y))
    case B.Armored{} any:
      Empty.absurd(Yes(gives(kd(sof(pl), j, B.Tile{B.Armored{}, x, y0, r, it, to, lk}), d, r, o, True{})), A.false_true(y))
    case B.Plastanium{} True{}:
      src_dock(B.dock_at(docks0(pl, Nil{}), Some{j}), d, r, o, y)
    case B.Plastanium{} False{}:
      Empty.absurd(Yes(gives(kd(sof(pl), j, B.Tile{B.Plastanium{}, x, y0, r, it, to, lk}), d, r, o, True{})), A.false_true(y))
    case B.Junction{} any:
      Empty.absurd(Yes(gives(kd(sof(pl), j, B.Tile{B.Junction{}, x, y0, r, it, to, lk}), d, r, o, True{})), A.false_true(y))
    case B.Bridge{} any:
      Empty.absurd(Yes(gives(kd(sof(pl), j, B.Tile{B.Bridge{}, x, y0, r, it, to, lk}), d, r, o, True{})), A.false_true(y))
    case B.Phase{} any:
      Empty.absurd(Yes(gives(kd(sof(pl), j, B.Tile{B.Phase{}, x, y0, r, it, to, lk}), d, r, o, True{})), A.false_true(y))
    case B.Sorter{} any:
      Empty.absurd(Yes(gives(kd(sof(pl), j, B.Tile{B.Sorter{}, x, y0, r, it, to, lk}), d, r, o, True{})), A.false_true(y))
    case B.Inverted{} any:
      Empty.absurd(Yes(gives(kd(sof(pl), j, B.Tile{B.Inverted{}, x, y0, r, it, to, lk}), d, r, o, True{})), A.false_true(y))
    case B.Router{} any:
      Empty.absurd(Yes(gives(kd(sof(pl), j, B.Tile{B.Router{}, x, y0, r, it, to, lk}), d, r, o, True{})), A.false_true(y))
    case B.Distributor{} any:
      Empty.absurd(Yes(gives(kd(sof(pl), j, B.Tile{B.Distributor{}, x, y0, r, it, to, lk}), d, r, o, True{})), A.false_true(y))
    case B.Overflow{} any:
      Empty.absurd(Yes(gives(kd(sof(pl), j, B.Tile{B.Overflow{}, x, y0, r, it, to, lk}), d, r, o, True{})), A.false_true(y))
    case B.Underflow{} any:
      Empty.absurd(Yes(gives(kd(sof(pl), j, B.Tile{B.Underflow{}, x, y0, r, it, to, lk}), d, r, o, True{})), A.false_true(y))
    case B.Unloader{} any:
      Empty.absurd(Yes(gives(kd(sof(pl), j, B.Tile{B.Unloader{}, x, y0, r, it, to, lk}), d, r, o, True{})), A.false_true(y))
    case B.Driver{} any:
      Empty.absurd(Yes(gives(kd(sof(pl), j, B.Tile{B.Driver{}, x, y0, r, it, to, lk}), d, r, o, True{})), A.false_true(y))
    case B.Void{} any:
      Empty.absurd(Yes(gives(kd(sof(pl), j, B.Tile{B.Void{}, x, y0, r, it, to, lk}), d, r, o, True{})), A.false_true(y))

def src_tile(t: B.Tile, any: Bool, +pl: +List<B.Tile>, +on: +List<Bool>, +j: Nat, +d: Game.Rot, +o: B.Sides, y: Yes(H.source(Some{look(B.block_of(t), any, pl, on, j, t)}))) ->
    Yes(gives(kd(sof(pl), j, t), d, B.rot_of(t), o, True{})):
  match t:
    case B.Tile{+b, +x, +y0, +r, +it, +to, +lk}:
      src(b, any, pl, on, j, x, y0, r, it, to, lk, d, o, y)

def pull_aside(m: Maybe<&2, Game.Rot>, w: Maybe<&2, Game.Rot>, +d: Game.Rot, +kt: Role, +rt: Game.Rot, +o: B.Sides, +rp: Game.Rot, e: {w == mback(m) : Maybe<&2, Game.Rot>}, s: Yes(H.on_side(m, d)),
    g: @e:Game.Rot -> Yes(gives(kt, e, rt, o, True{}))) -> Yes(aside(w, kt, rt, o, Open{}, rp, True{})):
  match m:
    case None{}:
      Empty.absurd(Yes(aside(w, kt, rt, o, Open{}, rp, True{})), A.false_true(s))
    case Some{+f}:
      %Equal.sym(Maybe<&2, Game.Rot>, w, Some{B.back(f)}, e) : Yes(aside(_, kt, rt, o, Open{}, rp, True{}))
      O.or_l(gives(kt, B.back(f), rt, o, True{}) && True{}, shoves(kt, B.back(f), rt), Pl.and_i(gives(kt, B.back(f), rt, o, True{}), True{}, g(B.back(f)), {==}))

def worth_kk(item: M.Item, +r: Bool, +l: Bool, y: Yes(H.allow(kk(r, l), item))) -> Yes(okay(r, l, item, H.worth(kk(r, l), item))):
  match item:
    case M.Coal{}:
      y
    case M.Sand{}:
      y
    case M.Silicon{}:
      same_ones(l)

def pull_step(+x: Nat, +y0: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +lk: +List<Game.Link>, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +a: Here(pl, i, B.Tile{B.Unloader{}, x, y0, r, it, to, lk}), +k: Nat, +t: B.Tile, +h: Here(pl, k, t), +d: Game.Rot, +item: M.Item, +s: Yes(H.touches(Some{t}, B.Tile{B.Unloader{}, x, y0, r, it, to, lk}, d)),
    +y: Yes(H.source(Some{look(B.block_of(t), B.has_tray(pl), pl, on, k, t)})), +c: Nat, +z: Yes(okay_at(rs, ls, k, item, c))) -> Yes(okay_at(rs, ls, i, item, c)):
  +p = {B.Tile{B.Unloader{}, x, y0, r, it, to, lk} : B.Tile}
  passes(item, pl, on, n, rs, ls, cr, gr, cl, gl, k, t, h, i, p, a, c, z,
    O.or_l(aside(B.touching(t, p), kd(sof(pl), k, t), B.rot_of(t), open_at(sof(pl), k), Open{}, r, True{}), beamed(link(sof(pl), t), i),
      pull_aside(B.touching(p, t), B.touching(t, p), d, kd(sof(pl), k, t), B.rot_of(t), open_at(sof(pl), k), r, back_touch(p, t), s,
        f => src_tile(t, B.has_tray(pl), pl, on, k, f, open_at(sof(pl), k), y))),
    link_fair(item, is_oven(kd(sof(pl), k, t)), False{}, is_tray(kd(sof(pl), k, t)), {==}))

def pull_two(+x: Nat, +y0: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +lk: +List<Game.Link>, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +a: Here(pl, i, B.Tile{B.Unloader{}, x, y0, r, it, to, lk}), +k: Nat, +t: B.Tile, +h: Here(pl, k, t), +d: Game.Rot, +item: M.Item, +s: Yes(H.touches(Some{t}, B.Tile{B.Unloader{}, x, y0, r, it, to, lk}, d)),
    +y: Yes(H.source(Some{look(B.block_of(t), B.has_tray(pl), pl, on, k, t)}))) -> Yes(H.drawn(Some{mark_i(rs, ls, k)}, kk(pos(rk(rs, i)), pos(rk(ls, i))), item)):
  +c = {H.worth(kk(pos(rk(rs, k)), pos(rk(ls, k))), item) : Nat}
  H.imp_fn(H.allow(kk(pos(rk(rs, k)), pos(rk(ls, k))), item), H.land(kk(pos(rk(rs, i)), pos(rk(ls, i))), item, c), z =>
    okay_land(pos(rk(rs, i)), pos(rk(ls, i)), Game.East{}, item, c, pull_step(x, y0, r, it, to, lk, pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, a, k, t, h, d, item, s, y, c, worth_kk(item, pos(rk(rs, k)), pos(rk(ls, k)), z))))

def pull_one(m: Maybe<&2, B.Tile>, +x: Nat, +y0: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +lk: +List<Game.Link>, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +a: Here(pl, i, B.Tile{B.Unloader{}, x, y0, r, it, to, lk}), +k: Nat, +d: Game.Rot, +item: M.Item, +h: {O.at(pl, k) == m : Maybe<&2, B.Tile>}, +s: Yes(H.touches(m, B.Tile{B.Unloader{}, x, y0, r, it, to, lk}, d))) ->
    Yes(H.pulls(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), it, kk(pos(rk(rs, i)), pos(rk(ls, i))), k, item)):
  match m:
    case None{}:
      Empty.absurd(Yes(H.pulls(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), it, kk(pos(rk(rs, i)), pos(rk(ls, i))), k, item)), A.false_true(s))
    case Some{+t}:
      +w = {look(B.block_of(t), B.has_tray(pl), pl, on, k, t) : B.Part}
      %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, looks(pl, 0n, pl, on), k), Some{w}, look_at(pl, on, k, t, h)) :
        Yes(H.imp(H.lets(it, item) && H.source(_), H.drawn(List.get(&2, H.Mark, marks_go(pl, 0n, rs, ls), k), kk(pos(rk(rs, i)), pos(rk(ls, i))), item)))
      %Equal.sym(Maybe<&2, H.Mark>, List.get(&2, H.Mark, marks_go(pl, 0n, rs, ls), k), Some{mark_i(rs, ls, k)}, get_mark0(pl, rs, ls, k, t, h)) :
        Yes(H.imp(H.lets(it, item) && H.source(Some{w}), H.drawn(_, kk(pos(rk(rs, i)), pos(rk(ls, i))), item)))
      H.imp_fn(H.lets(it, item) && H.source(Some{w}), H.drawn(Some{mark_i(rs, ls, k)}, kk(pos(rk(rs, i)), pos(rk(ls, i))), item), y =>
        pull_two(x, y0, r, it, to, lk, pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, a, k, t, h, d, item, s, Pl.and_r(H.lets(it, item), H.source(Some{w}), y)))

def ranked(ws: +List<B.Way>, +used: +List<Nat>, +all: +List<B.Partner>, +x: Nat, +y0: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +lk: +List<Game.Link>, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +a: Here(pl, i, B.Tile{B.Unloader{}, x, y0, r, it, to, lk}), +bs: Yes(H.beside(ws, pl, B.Tile{B.Unloader{}, x, y0, r, it, to, lk}))) ->
    Yes(H.partners_ok(B.ranks.go(B.partners(ws, used), all), looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), i, it, kk(pos(rk(rs, i)), pos(rk(ls, i))))):
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+k, +d}, +l}:
      +p = {B.Tile{B.Unloader{}, x, y0, r, it, to, lk} : B.Tile}
      +s = {Pl.and_l(H.touches(O.at(pl, k), p, d), H.beside(l, pl, p), bs) : Yes(H.touches(O.at(pl, k), p, d))}
      +pc = {H.pulls(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), it, kk(pos(rk(rs, i)), pos(rk(ls, i))), k, M.Coal{}) : Bool}
      +ps = {H.pulls(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), it, kk(pos(rk(rs, i)), pos(rk(ls, i))), k, M.Sand{}) : Bool}
      +pi = {H.pulls(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), it, kk(pos(rk(rs, i)), pos(rk(ls, i))), k, M.Silicon{}) : Bool}
      +fl = {H.flow(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), kk(pos(rk(rs, i)), pos(rk(ls, i))), Some{k}, d, B.plain(i)) : Bool}
      Pl.and_i((pc && (ps && pi)) && fl, H.partners_ok(B.ranks.go(B.partners(l, P.tail0(used)), all), looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), i, it, kk(pos(rk(rs, i)), pos(rk(ls, i)))),
        Pl.and_i(pc && (ps && pi), fl, Pl.and_i(pc, ps && pi, pull_one(O.at(pl, k), x, y0, r, it, to, lk, pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, a, k, d, M.Coal{}, {==}, s),
          Pl.and_i(ps, pi, pull_one(O.at(pl, k), x, y0, r, it, to, lk, pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, a, k, d, M.Sand{}, {==}, s), pull_one(O.at(pl, k), x, y0, r, it, to, lk, pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, a, k, d, M.Silicon{}, {==}, s))),
          flowing(pos(rk(rs, i)), pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, p, a, Some{k}, d, B.plain(i), imp_two(pos(rk(rs, i)), True{}, {==}), {==}, {==}, s)),
        ranked(l, P.tail0(used), all, x, y0, r, it, to, lk, pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, a, Pl.and_r(H.touches(O.at(pl, k), p, d), H.beside(l, pl, p), bs)))

def flips_hold(r: Game.Rot, +parts: +List<B.Part>, +ms: +List<H.Mark>, +i: Nat, +p: B.Part, +m: H.Mark) -> Yes(H.hold(parts, ms, i, p, m, B.flips_of(r))):
  match r:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def hold_look(b: B.Block, any: Bool, +x: Nat, +y0: Nat, +r: Game.Rot, +it: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +lk: +List<Game.Link>, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +a: Here(pl, i, B.Tile{b, x, y0, r, it, to, lk})) -> Yes(H.hold(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), i, look(b, any, pl, on, i, B.Tile{b, x, y0, r, it, to, lk}), mark_i(rs, ls, i), B.fresh(b, r, ways(pl, i, B.Tile{b, x, y0, r, it, to, lk}), B.row_at(Nil{}, i)))):
  match b any:
    case B.Smelter{} any:
      {==}
    case B.Node{} any:
      {==}
    case B.Conveyor{} any:
      {==}
    case B.Titanium{} any:
      {==}
    case B.Armored{} any:
      {==}
    case B.Plastanium{} True{}:
      {==}
    case B.Plastanium{} False{}:
      {==}
    case B.Junction{} any:
      {==}
    case B.Bridge{} any:
      {==}
    case B.Phase{} any:
      {==}
    case B.Sorter{} any:
      flips_hold(r, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), i, look(B.Sorter{}, any, pl, on, i, B.Tile{B.Sorter{}, x, y0, r, it, to, lk}), mark_i(rs, ls, i))
    case B.Inverted{} any:
      flips_hold(r, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), i, look(B.Inverted{}, any, pl, on, i, B.Tile{B.Inverted{}, x, y0, r, it, to, lk}), mark_i(rs, ls, i))
    case B.Router{} any:
      {==}
    case B.Distributor{} any:
      {==}
    case B.Overflow{} any:
      flips_hold(r, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), i, look(B.Overflow{}, any, pl, on, i, B.Tile{B.Overflow{}, x, y0, r, it, to, lk}), mark_i(rs, ls, i))
    case B.Underflow{} any:
      flips_hold(r, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), i, look(B.Underflow{}, any, pl, on, i, B.Tile{B.Underflow{}, x, y0, r, it, to, lk}), mark_i(rs, ls, i))
    case B.Unloader{} any:
      +p = {B.Tile{B.Unloader{}, x, y0, r, it, to, lk} : B.Tile}
      ranked(ways(pl, i, p), B.row_at(Nil{}, i), B.partners(ways(pl, i, p), B.row_at(Nil{}, i)), x, y0, r, it, to, lk, pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, a, ways_beside(pl, i, p))
    case B.Driver{} any:
      {==}
    case B.Void{} any:
      {==}

def hold_tile(t: B.Tile, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +i: Nat, +a: Here(pl, i, t)) ->
    Yes(H.hold(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), i, look(B.block_of(t), B.has_tray(pl), pl, on, i, t), mark_i(rs, ls, i), B.fresh(B.block_of(t), B.rot_of(t), ways(pl, i, t), B.row_at(Nil{}, i)))):
  match t:
    case B.Tile{+b, +x, +y0, +r, +it, +to, +lk}:
      hold_look(b, B.has_tray(pl), x, y0, r, it, to, lk, pl, on, n, rs, ls, cr, gr, cl, gl, vo, i, a)

def holds_all(ts: +List<B.Tile>, +k: Nat, +pl: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +rs: +List<Nat>, +ls: +List<Nat>, +cr: Nat, +gr: Grown(True{}, sof(pl), n, rs, cr), +cl: Nat, +gl: Grown(False{}, sof(pl), n, ls, cl), +vo: Yes(voids(pl, ls)), +e: {O.from(pl, k) == ts : +List<B.Tile>}) ->
    Yes(H.holds(looks(ts, k, pl, on), marks_go(ts, k, rs, ls), B.cells(ts, k, pl, Nil{}, Nil{}), k, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +l}:
      Pl.and_i(H.hold(looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls), k, look(B.block_of(t), B.has_tray(pl), pl, on, k, t), mark_i(rs, ls, k), B.fresh(B.block_of(t), B.rot_of(t), ways(pl, k, t), B.row_at(Nil{}, k))),
        H.holds(looks(l, 1n+k, pl, on), marks_go(l, 1n+k, rs, ls), B.cells(l, 1n+k, pl, Nil{}, Nil{}), 1n+k, looks(pl, 0n, pl, on), marks_go(pl, 0n, rs, ls)),
        hold_tile(t, pl, on, n, rs, ls, cr, gr, cl, gl, vo, k, O.here(pl, k, t, l, e)), holds_all(l, 1n+k, pl, on, n, rs, ls, cr, gr, cl, gl, vo, O.next(pl, k, t, l, e)))

# ---- What the outside feeds ----

def belt_block(b: B.Block) -> Bool:
  match b:
    case B.Conveyor{}:
      True{}
    case B.Titanium{}:
      True{}
    case B.Armored{}:
      True{}
    case o:
      False{}

def belt_there(m: Maybe<&2, B.Tile>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{t}:
      belt_block(B.block_of(t))

# A feed hands to a block of the outside, or to a belt.
def entry_fine(+ts: +List<B.Tile>, +n: Nat, e: Maybe<&2, Nat>) -> Bool:
  match e:
    case None{}:
      True{}
    case Some{+k}:
      Nat.is_le(n, k) || belt_there(O.at(ts, k))

def lead_fine(+ts: +List<B.Tile>, +n: Nat, l: B.Lead) -> Bool:
  match l:
    case B.Lead{item, entry, at, dir, rate}:
      H.raw(item) && entry_fine(ts, n, entry)

def leads_fine(+ts: +List<B.Tile>, +n: Nat, ls: +List<B.Lead>) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case Con{l, r}:
      lead_fine(ts, n, l) && leads_fine(ts, n, r)

def lead_in(l: B.Led) -> B.Lead:
  match l:
    case B.Led{x, lead, own}:
      lead

def is_direct(e: B.Entry) -> Bool:
  match e:
    case B.Direct{}:
      True{}
    case o:
      False{}

def led_fine(e: B.Entry, +s: Maybe<&2, B.Spot>, +ts: +List<B.Tile>, +n: Nat, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate,
    +l: Yes(Nat.is_le(n, k)), +i: Yes(H.raw(item)), +h: Yes(H.imp(is_direct(e), entry_fine(ts, n, B.spot_index(s))))) -> Yes(lead_fine(ts, n, lead_in(B.led(e, s, k, x, y, from, item, rate)))):
  match e:
    case B.Direct{}:
      Pl.and_i(H.raw(item), entry_fine(ts, n, B.spot_index(s)), i, h)
    case B.Pushed{b}:
      Pl.and_i(H.raw(item), entry_fine(ts, n, Some{k}), i, O.or_l(Nat.is_le(n, k), belt_there(O.at(ts, k)), l))
    case B.Beamed{b}:
      Pl.and_i(H.raw(item), entry_fine(ts, n, Some{k}), i, O.or_l(Nat.is_le(n, k), belt_there(O.at(ts, k)), l))

def not_direct(beam: Bool, +b: B.Block, -z: Bool) -> Yes(H.imp(is_direct(B.bridge_entry(beam, b)), z)):
  match beam:
    case True{}:
      {==}
    case False{}:
      {==}

def belt_kind(al: Bool, +b: B.Block, -z: Bool, h: Yes(z)) -> Yes(H.imp(is_direct(B.belt_entry(al, b)), z)):
  match al:
    case True{}:
      h
    case False{}:
      {==}

def or_imp(a: Bool, b: Bool) -> Yes(H.imp(a, b || a)):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} b:
      {==}

def kind_go(b: B.Block, +al: Bool, +bare: Bool, +fast: Bool, +z: Bool, h: Yes(H.imp(belt_block(b), z))) -> Yes(H.imp(is_direct(B.entry_of(b, al, bare, fast)), z)):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      belt_kind(al, B.Conveyor{}, z, h)
    case B.Titanium{}:
      belt_kind(al, B.Titanium{}, z, h)
    case B.Armored{}:
      belt_kind(al, B.Armored{}, z, h)
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      not_direct(bare, B.Bridge{}, z)
    case B.Phase{}:
      not_direct(bare || fast, B.Phase{}, z)
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}


def kind_fine(s: Maybe<&2, B.Spot>, +ts: +List<B.Tile>, +n: Nat, -x: Nat, -y: Nat, +from: Game.Rot, +rate: Rate.Rate, f: O.Found(ts, s, x, y)) ->
    Yes(H.imp(is_direct(B.entry_kind(s, from, rate)), entry_fine(ts, n, B.spot_index(s)))):
  match s:
    case None{}:
      {==}
    case Some{B.Spot{+k, B.Tile{+b, +u, +v, +rot, +set, +to, +links}}}:
      (h, c) = f
      kind_go(b, P.same_rot(rot, B.back(from)), B.no_link(to), B.fast(rate), Nat.is_le(n, k) || belt_there(O.at(ts, k)),
        (%Equal.sym(Maybe<&2, B.Tile>, O.at(ts, k), Some{B.Tile{b, u, v, rot, set, to, links}}, h) : Yes(H.imp(belt_block(b), Nat.is_le(n, k) || belt_there(_)))
         or_imp(belt_block(b), Nat.is_le(n, k))))

def raw_in(item: M.Item, y: Yes(B.is_input(item))) -> Yes(H.raw(item)):
  match item:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      y

def inlet_raw(s: Maybe<&2, B.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate, +ok: Yes(B.inlet_at(s, b, x, y, from, item, rate))) -> Yes(H.raw(item)):
  match s:
    case None{}:
      Empty.absurd(Yes(H.raw(item)), A.false_true(ok))
    case Some{B.Spot{k, B.Tile{+c, u, v, r, set, o, ls}}}:
      +rk0 = {B.is_input(item) && Rate.is_le(rate, B.carries(c)) : Bool}
      raw_in(item, Pl.and_l(B.is_input(item), Rate.is_le(rate, B.carries(c)), Pl.and_r(B.looks_out(b, x, y, from), rk0, Pl.and_r(B.is_port(c), B.looks_out(b, x, y, from) && rk0, ok))))

def next_le(l: B.Led, +n: Nat, +k: Nat, h: Yes(Nat.is_le(n, k))) -> Yes(Nat.is_le(n, B.next(l, k))):
  match l:
    case B.Led{None{}, lead, own}:
      h
    case B.Led{Some{t}, lead, own}:
      A.le_trans(n, k, 1n+k, h, A.le_succ(k))

def join_fine(l: B.Led, +ts: +List<B.Tile>, +n: Nat, -k: Nat, r: B.Leads, a: Yes(lead_fine(ts, n, lead_in(l))), b: Yes(leads_fine(ts, n, B.leads_of(r)))) ->
    Yes(leads_fine(ts, n, B.leads_of(B.join(l, k, r)))):
  match l r:
    case B.Led{x, +lead, own} B.Leads{es, +ls, gs}:
      Pl.and_i(lead_fine(ts, n, lead), leads_fine(ts, n, ls), a, b)

def all_fine(ins: +List<P.Inlet>, +tiles: +List<B.Tile>, +n: Nat, +k: Nat, +l: Yes(Nat.is_le(n, k)), +ok: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles)))) ->
    Yes(leads_fine(B.shift(tiles), n, B.leads_of(B.leads(ins, B.shift(tiles), k)))):
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +rest}:
      +ts = {B.shift(tiles) : +List<B.Tile>}
      +s = {B.find(ts, 0n, 4n+x, 4n+y) : Maybe<&2, B.Spot>}
      +e = {B.entry_kind(s, from, rate) : B.Entry}
      +d = {B.led(e, s, k, 4n+x, 4n+y, from, item, rate) : B.Led}
      +bd = {B.bounds(tiles) : B.Bounds}
      +o1 = {B.inlet_at(B.find(tiles, 0n, x, y), bd, x, y, from, item, rate) : Bool}
      join_fine(d, ts, n, k, B.leads(rest, ts, B.next(d, k)),
        led_fine(e, s, ts, n, k, 4n+x, 4n+y, from, item, rate, l, inlet_raw(B.find(tiles, 0n, x, y), bd, x, y, from, item, rate, Pl.and_l(o1, B.inlets_ok(rest, tiles, bd), ok)),
          kind_fine(s, ts, n, 4n+x, 4n+y, from, rate, O.found(ts, 0n, ts, 4n+x, 4n+y, {==}))),
        all_fine(rest, tiles, n, B.next(d, k), next_le(d, n, k, l), Pl.and_r(o1, B.inlets_ok(rest, tiles, bd), ok)))

def keep_fine(b: Bool, +l: B.Lead, +ts: +List<B.Tile>, +n: Nat, +r: +List<B.Lead>, a: Yes(lead_fine(ts, n, l)), y: Yes(leads_fine(ts, n, r))) -> Yes(leads_fine(ts, n, B.keep(b, l, r))):
  match b:
    case True{}:
      Pl.and_i(lead_fine(ts, n, l), leads_fine(ts, n, r), a, y)
    case False{}:
      y

def group_fine(ls: +List<B.Lead>, +item: M.Item, +want: Bool, +ts: +List<B.Tile>, +n: Nat, +y: Yes(leads_fine(ts, n, ls))) -> Yes(leads_fine(ts, n, B.group(ls, item, want))):
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +r}:
      keep_fine(Bool.not(Bool.xor(M.same_item(B.lead_item(l), item), want)), l, ts, n, B.group(r, item, want), Pl.and_l(lead_fine(ts, n, l), leads_fine(ts, n, r), y),
        group_fine(r, item, want, ts, n, Pl.and_r(lead_fine(ts, n, l), leads_fine(ts, n, r), y)))

def join_leads(ls: +List<B.Lead>, +ks: +List<B.Lead>, +ts: +List<B.Tile>, +n: Nat, +y: Yes(leads_fine(ts, n, ls)), +z: Yes(leads_fine(ts, n, ks))) ->
    Yes(leads_fine(ts, n, List.append(&2, B.Lead, ls, ks))):
  match ls:
    case Nil{}:
      z
    case Con{+l, +r}:
      Pl.and_i(lead_fine(ts, n, l), leads_fine(ts, n, List.append(&2, B.Lead, r, ks)), Pl.and_l(lead_fine(ts, n, l), leads_fine(ts, n, r), y),
        join_leads(r, ks, ts, n, Pl.and_r(lead_fine(ts, n, l), leads_fine(ts, n, r), y), z))

def grouped_fine(+ls: +List<B.Lead>, +ts: +List<B.Tile>, +n: Nat, +y: Yes(leads_fine(ts, n, ls))) -> Yes(leads_fine(ts, n, B.grouped(ls))):
  join_leads(B.group(ls, B.first_item(ls), True{}), B.group(ls, B.first_item(ls), False{}), ts, n, group_fine(ls, B.first_item(ls), True{}, ts, n, y), group_fine(ls, B.first_item(ls), False{}, ts, n, y))

def at_pre(ts: +List<B.Tile>, +us: +List<B.Tile>, k: Nat, +t: B.Tile, h: Here(ts, k, t)) -> Here(O.plus(ts, us), k, t):
  match ts k:
    case Nil{} k:
      Empty.absurd(Here(us, k, t), none_some(t, h))
    case Con{u, r} 0n:
      h
    case Con{u, r} 1n+p:
      at_pre(r, us, p, t, h)

def belt_role_go(b: B.Block, +d: B.Dock, +w: Maybe<&2, B.Way>, y: Yes(belt_block(b))) -> Yes(is_belt(role(b, d, w))):
  match b:
    case B.Smelter{}:
      Empty.absurd(Yes(is_belt(role(B.Smelter{}, d, w))), A.false_true(y))
    case B.Node{}:
      Empty.absurd(Yes(is_belt(role(B.Node{}, d, w))), A.false_true(y))
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      Empty.absurd(Yes(is_belt(role(B.Plastanium{}, d, w))), A.false_true(y))
    case B.Junction{}:
      Empty.absurd(Yes(is_belt(role(B.Junction{}, d, w))), A.false_true(y))
    case B.Bridge{}:
      Empty.absurd(Yes(is_belt(role(B.Bridge{}, d, w))), A.false_true(y))
    case B.Phase{}:
      Empty.absurd(Yes(is_belt(role(B.Phase{}, d, w))), A.false_true(y))
    case B.Sorter{}:
      Empty.absurd(Yes(is_belt(role(B.Sorter{}, d, w))), A.false_true(y))
    case B.Inverted{}:
      Empty.absurd(Yes(is_belt(role(B.Inverted{}, d, w))), A.false_true(y))
    case B.Router{}:
      Empty.absurd(Yes(is_belt(role(B.Router{}, d, w))), A.false_true(y))
    case B.Distributor{}:
      Empty.absurd(Yes(is_belt(role(B.Distributor{}, d, w))), A.false_true(y))
    case B.Overflow{}:
      Empty.absurd(Yes(is_belt(role(B.Overflow{}, d, w))), A.false_true(y))
    case B.Underflow{}:
      Empty.absurd(Yes(is_belt(role(B.Underflow{}, d, w))), A.false_true(y))
    case B.Unloader{}:
      Empty.absurd(Yes(is_belt(role(B.Unloader{}, d, w))), A.false_true(y))
    case B.Driver{}:
      Empty.absurd(Yes(is_belt(role(B.Driver{}, d, w))), A.false_true(y))
    case B.Void{}:
      Empty.absurd(Yes(is_belt(role(B.Void{}, d, w))), A.false_true(y))

def belt_role(t: B.Tile, +pl: +List<B.Tile>, +k: Nat, y: Yes(belt_block(B.block_of(t)))) -> Yes(is_belt(kd(sof(pl), k, t))):
  match t:
    case B.Tile{+b, +x, +y0, +r, +it, +to, +lk}:
      belt_role_go(b, B.dock_at(docks0(pl, Nil{}), Some{k}), B.link_way(pl, B.Tile{b, x, y0, r, it, to, lk}), y)

def belt_seed(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +us: +List<B.Tile>, +k: Nat, +q: B.Tile, +a: Here(O.plus(ts, us), k, q), +e: {O.at(ts, k) == m : Maybe<&2, B.Tile>}, +y: Yes(belt_there(m))) ->
    Yes(is_belt(kd(sof(O.plus(ts, us)), k, q))):
  match m:
    case None{}:
      Empty.absurd(Yes(is_belt(kd(sof(O.plus(ts, us)), k, q))), A.false_true(y))
    case Some{+u}:
      %some_is(u, q, Equal.trans(Maybe<&2, B.Tile>, Some{u}, O.at(O.plus(ts, us), k), Some{q}, Equal.sym(Maybe<&2, B.Tile>, O.at(O.plus(ts, us), k), Some{u}, at_pre(ts, us, k, u, e)), a)) :
        Yes(is_belt(kd(sof(O.plus(ts, us)), k, _)))
      belt_role(u, O.plus(ts, us), k, y)

def entry_seed(+ts: +List<B.Tile>, +us: +List<B.Tile>, +n: Nat, +k: Nat, +q: B.Tile, +a: Here(O.plus(ts, us), k, q), y: Yes(Nat.is_le(n, k)) | Yes(belt_there(O.at(ts, k)))) ->
    Yes(seed(sof(O.plus(ts, us)), n, k, q)):
  match y:
    case Inl{l}:
      O.or_l(Nat.is_le(n, k), is_belt(kd(sof(O.plus(ts, us)), k, q)), l)
    case Inr{b}:
      O.or_r(Nat.is_le(n, k), is_belt(kd(sof(O.plus(ts, us)), k, q)), belt_seed(O.at(ts, k), ts, us, k, q, a, {==}, b))

def raw_okay(item: M.Item, r: Bool, -l: Bool, +c: Nat, i: Yes(H.raw(item)), y: Yes(r)) -> Yes(okay(r, l, item, c)):
  match item:
    case M.Coal{}:
      y
    case M.Sand{}:
      y
    case M.Silicon{}:
      Empty.absurd(Yes(okay(r, l, M.Silicon{}, c)), A.false_true(i))

def feed_at(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +us: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +cr: Nat, +gr: Grown(True{}, sof(O.plus(ts, us)), n, ranks(True{}, sof(O.plus(ts, us)), n), cr), +cl: Nat, +gl: Grown(False{}, sof(O.plus(ts, us)), n, ranks(False{}, sof(O.plus(ts, us)), n), cl), +vo: Yes(voids(O.plus(ts, us), ranks(False{}, sof(O.plus(ts, us)), n))), +k: Nat, +d: Game.Rot, +f: B.From, +item: M.Item, +i: Yes(H.raw(item)), +h: {O.at(O.plus(ts, us), k) == m : Maybe<&2, B.Tile>}, +y: Yes(entry_fine(ts, n, Some{k}))) ->
    Yes(H.spill(3n, looks(O.plus(ts, us), 0n, O.plus(ts, us), on), marks_go(O.plus(ts, us), 0n, ranks(True{}, sof(O.plus(ts, us)), n), ranks(False{}, sof(O.plus(ts, us)), n)), Some{k}, B.part_at(looks(O.plus(ts, us), 0n, O.plus(ts, us), on), Some{k}), d, f, item, 0n)):
  match m:
    case None{}:
      %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, looks(O.plus(ts, us), 0n, O.plus(ts, us), on), k), None{}, look_none(O.plus(ts, us), 0n, O.plus(ts, us), on, k, h)) : Yes(H.spill(3n, looks(O.plus(ts, us), 0n, O.plus(ts, us), on), marks_go(O.plus(ts, us), 0n, ranks(True{}, sof(O.plus(ts, us)), n), ranks(False{}, sof(O.plus(ts, us)), n)), Some{k}, _, d, f, item, 0n))
      {==}
    case Some{+q}:
      spill_3(k, q, O.plus(ts, us), on, n, ranks(True{}, sof(O.plus(ts, us)), n), ranks(False{}, sof(O.plus(ts, us)), n), cr, gr, cl, gl, vo, h, d, f, item, 0n, z =>
        raw_okay(item, pos(rk(ranks(True{}, sof(O.plus(ts, us)), n), k)), pos(rk(ranks(False{}, sof(O.plus(ts, us)), n), k)), 0n, i,
          seed_pos(True{}, sof(O.plus(ts, us)), n, k, q, h, entry_seed(ts, us, n, k, q, h, O.or_e(Nat.is_le(n, k), belt_there(O.at(ts, k)), y)))))

def feed_one(e: Maybe<&2, Nat>, +ts: +List<B.Tile>, +us: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +cr: Nat, +gr: Grown(True{}, sof(O.plus(ts, us)), n, ranks(True{}, sof(O.plus(ts, us)), n), cr), +cl: Nat, +gl: Grown(False{}, sof(O.plus(ts, us)), n, ranks(False{}, sof(O.plus(ts, us)), n), cl), +vo: Yes(voids(O.plus(ts, us), ranks(False{}, sof(O.plus(ts, us)), n))), +d: Game.Rot, +f: B.From, +item: M.Item, +i: Yes(H.raw(item)), +y: Yes(entry_fine(ts, n, e))) ->
    Yes(H.spill(3n, looks(O.plus(ts, us), 0n, O.plus(ts, us), on), marks_go(O.plus(ts, us), 0n, ranks(True{}, sof(O.plus(ts, us)), n), ranks(False{}, sof(O.plus(ts, us)), n)), e, B.part_at(looks(O.plus(ts, us), 0n, O.plus(ts, us), on), e), d, f, item, 0n)):
  match e:
    case None{}:
      {==}
    case Some{+k}:
      feed_at(O.at(O.plus(ts, us), k), ts, us, on, n, cr, gr, cl, gl, vo, k, d, f, item, i, {==}, y)

def feeds_all(fs: +List<B.Lead>, +k: Nat, +ts: +List<B.Tile>, +us: +List<B.Tile>, +on: +List<Bool>, +n: Nat, +cr: Nat, +gr: Grown(True{}, sof(O.plus(ts, us)), n, ranks(True{}, sof(O.plus(ts, us)), n), cr), +cl: Nat, +gl: Grown(False{}, sof(O.plus(ts, us)), n, ranks(False{}, sof(O.plus(ts, us)), n), cl), +vo: Yes(voids(O.plus(ts, us), ranks(False{}, sof(O.plus(ts, us)), n))), +y: Yes(leads_fine(ts, n, fs))) -> Yes(H.feeds_in(B.feeds_of(fs, k), looks(O.plus(ts, us), 0n, O.plus(ts, us), on), marks_go(O.plus(ts, us), 0n, ranks(True{}, sof(O.plus(ts, us)), n), ranks(False{}, sof(O.plus(ts, us)), n)))):
  match fs:
    case Nil{}:
      {==}
    case Con{B.Lead{+item, +entry, at, +dir, rate}, +r}:
      +lf = {H.raw(item) && entry_fine(ts, n, entry) : Bool}
      Pl.and_i(H.spill(3n, looks(O.plus(ts, us), 0n, O.plus(ts, us), on), marks_go(O.plus(ts, us), 0n, ranks(True{}, sof(O.plus(ts, us)), n), ranks(False{}, sof(O.plus(ts, us)), n)), entry, B.part_at(looks(O.plus(ts, us), 0n, O.plus(ts, us), on), entry), dir, B.supply(k), item, 0n), H.feeds_in(B.feeds_of(r, 1n+k), looks(O.plus(ts, us), 0n, O.plus(ts, us), on), marks_go(O.plus(ts, us), 0n, ranks(True{}, sof(O.plus(ts, us)), n), ranks(False{}, sof(O.plus(ts, us)), n))),
        feed_one(entry, ts, us, on, n, cr, gr, cl, gl, vo, dir, B.supply(k), item, Pl.and_l(H.raw(item), entry_fine(ts, n, entry), Pl.and_l(lf, leads_fine(ts, n, r), y)),
          Pl.and_r(H.raw(item), entry_fine(ts, n, entry), Pl.and_l(lf, leads_fine(ts, n, r), y))),
        feeds_all(r, 1n+k, ts, us, on, n, cr, gr, cl, gl, vo, Pl.and_r(lf, leads_fine(ts, n, r), y)))

# ---- Every sink is one of the outside ----

def no_void(b: B.Block, +to: Maybe<&2, Game.Link>, y: Yes(B.modelled(b) || B.unlinked(b, to))) -> Yes(Bool.not(is_void(b))):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      y


def void_out(vs: +List<B.Tile>, +k: Nat, +pl: +List<B.Tile>, +n: Nat, +l: Yes(Nat.is_le(n, k)), +e: {O.from(pl, k) == vs : +List<B.Tile>}) ->
    Yes(each(~Reach, ~drained, Reach{ranks(False{}, sof(pl), n)}, vs, k)):
  match vs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +w = {Reach{ranks(False{}, sof(pl), n)} : Reach}
      Pl.and_i(drained(w, k, t), each(~Reach, ~drained, w, r, 1n+k),
        O.or_r(Bool.not(is_void(B.block_of(t))), pos(rk(ranks(False{}, sof(pl), n), k)),
          seed_pos(False{}, sof(pl), n, k, t, O.here(pl, k, t, r, e), O.or_l(Nat.is_le(n, k), is_belt(kd(sof(pl), k, t)), l))),
        void_out(r, 1n+k, pl, n, A.le_trans(n, k, 1n+k, l, A.le_succ(k)), O.next(pl, k, t, r, e)))

def void_in(ts: +List<B.Tile>, +us: +List<B.Tile>, +k: Nat, +pl: +List<B.Tile>, +n: Nat, +l: Yes(Nat.is_le(n, Nat.add(B.tlen(ts), k))), +m: Yes(B.all_modelled(ts)),
    +e: {O.from(pl, k) == O.plus(B.shift(ts), us) : +List<B.Tile>}) -> Yes(each(~Reach, ~drained, Reach{ranks(False{}, sof(pl), n)}, O.plus(B.shift(ts), us), k)):
  match ts:
    case Nil{}:
      void_out(us, k, pl, n, l, e)
    case Con{B.Tile{+b, +x, +y, +rot, +it, +to, +lk}, +r}:
      +w = {Reach{ranks(False{}, sof(pl), n)} : Reach}
      +t = {B.Tile{b, 4n+x, 4n+y, rot, it, B.shift_to(to), B.shift_links(lk)} : B.Tile}
      +mb = {B.modelled(b) || B.unlinked(b, to) : Bool}
      Pl.and_i(drained(w, k, t), each(~Reach, ~drained, w, O.plus(B.shift(r), us), 1n+k),
        O.or_l(Bool.not(is_void(b)), pos(rk(ranks(False{}, sof(pl), n), k)), no_void(b, to, Pl.and_l(mb, B.all_modelled(r), m))),
        void_in(r, us, 1n+k, pl, n,
          (%Equal.sym(Nat, Nat.add(B.tlen(r), 1n+k), 1n+Nat.add(B.tlen(r), k), A.add_succ(B.tlen(r), k)) : Yes(Nat.is_le(n, _))
           l), Pl.and_r(mb, B.all_modelled(r), m), O.next(pl, k, t, O.plus(B.shift(r), us), e)))

# ---- The certificate ----

def cert_go(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +m: Yes(B.all_modelled(tiles)), +i: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +cr: Nat, +gr: Grown(True{}, site0(tiles, ins, os), B.tlen(B.shift(tiles)), raws(tiles, ins, os), cr), +cl: Nat, +gl: Grown(False{}, site0(tiles, ins, os), B.tlen(B.shift(tiles)), outs(tiles, ins, os), cl)) ->
    Yes((H.all_send(looks(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), power0(tiles, ins, os, grid)), marks_go(ground0(tiles, ins, os), 0n, raws(tiles, ins, os), outs(tiles, ins, os)), 0n, looks(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), power0(tiles, ins, os, grid)), marks_go(ground0(tiles, ins, os), 0n, raws(tiles, ins, os), outs(tiles, ins, os))) && H.feeds_in(B.feeds_of(B.grouped(B.leads_of(B.leads(ins, B.shift(tiles), B.tlen(B.shift(tiles))))), Nat.add(B.tlen(B.shift(tiles)), Nat.add(B.tlen(B.extra_of(B.leads(ins, B.shift(tiles), B.tlen(B.shift(tiles))))), B.tlen(B.drain_extra(B.drains(os, B.shift(tiles))))))), looks(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), power0(tiles, ins, os, grid)), marks_go(ground0(tiles, ins, os), 0n, raws(tiles, ins, os), outs(tiles, ins, os)))) && H.holds(looks(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), power0(tiles, ins, os, grid)), marks_go(ground0(tiles, ins, os), 0n, raws(tiles, ins, os), outs(tiles, ins, os)), B.cells(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), Nil{}, Nil{}), 0n, looks(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), power0(tiles, ins, os, grid)), marks_go(ground0(tiles, ins, os), 0n, raws(tiles, ins, os), outs(tiles, ins, os)))):
  +vo = {void_in(tiles, O.outer(ins, os, B.shift(tiles)), 0n, ground0(tiles, ins, os), B.tlen(B.shift(tiles)),
    (%Equal.sym(Nat, Nat.add(B.tlen(tiles), 0n), B.tlen(tiles), A.add_zero(B.tlen(tiles))) : Yes(Nat.is_le(B.tlen(B.shift(tiles)), _))
     %len_shift(tiles) : Yes(Nat.is_le(B.tlen(B.shift(tiles)), _))
     A.le_refl(B.tlen(B.shift(tiles)))), m, {==}) : Yes(voids(ground0(tiles, ins, os), outs(tiles, ins, os)))}
  +ss = {H.all_send(looks(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), power0(tiles, ins, os, grid)), marks_go(ground0(tiles, ins, os), 0n, raws(tiles, ins, os), outs(tiles, ins, os)), 0n, looks(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), power0(tiles, ins, os, grid)), marks_go(ground0(tiles, ins, os), 0n, raws(tiles, ins, os), outs(tiles, ins, os))) : Bool}
  +fs = {H.feeds_in(B.feeds_of(B.grouped(B.leads_of(B.leads(ins, B.shift(tiles), B.tlen(B.shift(tiles))))), Nat.add(B.tlen(B.shift(tiles)), Nat.add(B.tlen(B.extra_of(B.leads(ins, B.shift(tiles), B.tlen(B.shift(tiles))))), B.tlen(B.drain_extra(B.drains(os, B.shift(tiles))))))), looks(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), power0(tiles, ins, os, grid)), marks_go(ground0(tiles, ins, os), 0n, raws(tiles, ins, os), outs(tiles, ins, os))) : Bool}
  Pl.and_i(ss && fs, H.holds(looks(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), power0(tiles, ins, os, grid)), marks_go(ground0(tiles, ins, os), 0n, raws(tiles, ins, os), outs(tiles, ins, os)), B.cells(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), Nil{}, Nil{}), 0n, looks(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), power0(tiles, ins, os, grid)), marks_go(ground0(tiles, ins, os), 0n, raws(tiles, ins, os), outs(tiles, ins, os))),
    Pl.and_i(ss, fs, sends_all(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), power0(tiles, ins, os, grid), B.tlen(B.shift(tiles)), raws(tiles, ins, os), outs(tiles, ins, os), cr, gr, cl, gl, vo, {==}),
      feeds_all(B.grouped(B.leads_of(B.leads(ins, B.shift(tiles), B.tlen(B.shift(tiles))))), Nat.add(B.tlen(B.shift(tiles)), Nat.add(B.tlen(B.extra_of(B.leads(ins, B.shift(tiles), B.tlen(B.shift(tiles))))), B.tlen(B.drain_extra(B.drains(os, B.shift(tiles)))))), B.shift(tiles), O.outer(ins, os, B.shift(tiles)), power0(tiles, ins, os, grid), B.tlen(B.shift(tiles)), cr, gr, cl, gl, vo,
        grouped_fine(B.leads_of(B.leads(ins, B.shift(tiles), B.tlen(B.shift(tiles)))), B.shift(tiles), B.tlen(B.shift(tiles)), all_fine(ins, tiles, B.tlen(B.shift(tiles)), B.tlen(B.shift(tiles)), A.le_refl(B.tlen(B.shift(tiles))), i)))),
    holds_all(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), power0(tiles, ins, os, grid), B.tlen(B.shift(tiles)), raws(tiles, ins, os), outs(tiles, ins, os), cr, gr, cl, gl, vo, {==}))

def cert_left(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +m: Yes(B.all_modelled(tiles)), +i: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), +cr: Nat, +gr: Grown(True{}, site0(tiles, ins, os), B.tlen(B.shift(tiles)), raws(tiles, ins, os), cr), fl: Forest(False{}, site0(tiles, ins, os), B.tlen(B.shift(tiles)), outs(tiles, ins, os))) -> Yes((H.all_send(looks(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), power0(tiles, ins, os, grid)), marks_go(ground0(tiles, ins, os), 0n, raws(tiles, ins, os), outs(tiles, ins, os)), 0n, looks(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), power0(tiles, ins, os, grid)), marks_go(ground0(tiles, ins, os), 0n, raws(tiles, ins, os), outs(tiles, ins, os))) && H.feeds_in(B.feeds_of(B.grouped(B.leads_of(B.leads(ins, B.shift(tiles), B.tlen(B.shift(tiles))))), Nat.add(B.tlen(B.shift(tiles)), Nat.add(B.tlen(B.extra_of(B.leads(ins, B.shift(tiles), B.tlen(B.shift(tiles))))), B.tlen(B.drain_extra(B.drains(os, B.shift(tiles))))))), looks(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), power0(tiles, ins, os, grid)), marks_go(ground0(tiles, ins, os), 0n, raws(tiles, ins, os), outs(tiles, ins, os)))) && H.holds(looks(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), power0(tiles, ins, os, grid)), marks_go(ground0(tiles, ins, os), 0n, raws(tiles, ins, os), outs(tiles, ins, os)), B.cells(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), Nil{}, Nil{}), 0n, looks(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), power0(tiles, ins, os, grid)), marks_go(ground0(tiles, ins, os), 0n, raws(tiles, ins, os), outs(tiles, ins, os)))):
  (cl, gl) = fl
  cert_go(tiles, ins, os, grid, m, i, cr, gr, cl, gl)

def cert_both(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +m: Yes(B.all_modelled(tiles)), +i: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles))), fr: Forest(True{}, site0(tiles, ins, os), B.tlen(B.shift(tiles)), raws(tiles, ins, os)), fl: Forest(False{}, site0(tiles, ins, os), B.tlen(B.shift(tiles)), outs(tiles, ins, os))) -> Yes((H.all_send(looks(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), power0(tiles, ins, os, grid)), marks_go(ground0(tiles, ins, os), 0n, raws(tiles, ins, os), outs(tiles, ins, os)), 0n, looks(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), power0(tiles, ins, os, grid)), marks_go(ground0(tiles, ins, os), 0n, raws(tiles, ins, os), outs(tiles, ins, os))) && H.feeds_in(B.feeds_of(B.grouped(B.leads_of(B.leads(ins, B.shift(tiles), B.tlen(B.shift(tiles))))), Nat.add(B.tlen(B.shift(tiles)), Nat.add(B.tlen(B.extra_of(B.leads(ins, B.shift(tiles), B.tlen(B.shift(tiles))))), B.tlen(B.drain_extra(B.drains(os, B.shift(tiles))))))), looks(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), power0(tiles, ins, os, grid)), marks_go(ground0(tiles, ins, os), 0n, raws(tiles, ins, os), outs(tiles, ins, os)))) && H.holds(looks(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), power0(tiles, ins, os, grid)), marks_go(ground0(tiles, ins, os), 0n, raws(tiles, ins, os), outs(tiles, ins, os)), B.cells(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), Nil{}, Nil{}), 0n, looks(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), power0(tiles, ins, os, grid)), marks_go(ground0(tiles, ins, os), 0n, raws(tiles, ins, os), outs(tiles, ins, os)))):
  (cr, gr) = fr
  cert_left(tiles, ins, os, grid, m, i, cr, gr, fl)

def cert_site(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +m: Yes(B.all_modelled(tiles)), +i: Yes(B.inlets_ok(ins, tiles, B.bounds(tiles)))) -> Yes(H.certifies(B.init(B.job(B.Design{B.Layout{w, h, tiles}, ins, os, grid})), marks(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))):
  %len_shift(tiles) : Yes(H.certifies(B.init(B.job(B.Design{B.Layout{w, h, tiles}, ins, os, grid})), marks_in(site0(tiles, ins, os), _)))
  %Equal.sym(+List<B.Part>, rig(ground0(tiles, ins, os), power0(tiles, ins, os, grid), Nil{}), looks(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), power0(tiles, ins, os, grid)), rig_is(ground0(tiles, ins, os), power0(tiles, ins, os, grid))) :
    Yes((H.all_send(_, marks_go(ground0(tiles, ins, os), 0n, raws(tiles, ins, os), outs(tiles, ins, os)), 0n, _, marks_go(ground0(tiles, ins, os), 0n, raws(tiles, ins, os), outs(tiles, ins, os))) && H.feeds_in(B.feeds_of(B.grouped(B.leads_of(B.leads(ins, B.shift(tiles), B.tlen(B.shift(tiles))))), Nat.add(B.tlen(B.shift(tiles)), Nat.add(B.tlen(B.extra_of(B.leads(ins, B.shift(tiles), B.tlen(B.shift(tiles))))), B.tlen(B.drain_extra(B.drains(os, B.shift(tiles))))))), _, marks_go(ground0(tiles, ins, os), 0n, raws(tiles, ins, os), outs(tiles, ins, os)))) && H.holds(_, marks_go(ground0(tiles, ins, os), 0n, raws(tiles, ins, os), outs(tiles, ins, os)), B.cells(ground0(tiles, ins, os), 0n, ground0(tiles, ins, os), Nil{}, Nil{}), 0n, _, marks_go(ground0(tiles, ins, os), 0n, raws(tiles, ins, os), outs(tiles, ins, os))))
  cert_both(tiles, ins, os, grid, m, i, forest(True{}, site0(tiles, ins, os), B.tlen(B.shift(tiles))), forest(False{}, site0(tiles, ins, os), B.tlen(B.shift(tiles))))

def cert_ports(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, q: Rate.Request, +m: Yes(B.all_modelled(tiles)), +y0: Yes(B.ports_ok(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q))) ->
    Yes(H.certifies(B.init(B.job(B.Design{B.Layout{w, h, tiles}, ins, os, grid})), marks(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))):
  match q:
    case Rate.Request{wanted, +coal, +sand}:
      +y1 = {Pl.and_r(B.box_ok(B.bounds(tiles)), (Nat.is_lt(0n, B.smelters(tiles)) && (B.some_outlet(os) && (B.inlets_ok(ins, tiles, B.bounds(tiles)) && (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles))))))))))), y0) : Yes((Nat.is_lt(0n, B.smelters(tiles)) && (B.some_outlet(os) && (B.inlets_ok(ins, tiles, B.bounds(tiles)) && (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles))))))))))))}
      +y2 = {Pl.and_r(Nat.is_lt(0n, B.smelters(tiles)), (B.some_outlet(os) && (B.inlets_ok(ins, tiles, B.bounds(tiles)) && (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles)))))))))), y1) : Yes((B.some_outlet(os) && (B.inlets_ok(ins, tiles, B.bounds(tiles)) && (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles)))))))))))}
      +y3 = {Pl.and_r(B.some_outlet(os), (B.inlets_ok(ins, tiles, B.bounds(tiles)) && (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles))))))))), y2) : Yes((B.inlets_ok(ins, tiles, B.bounds(tiles)) && (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles))))))))))}
      +y4 = {Pl.and_r(B.inlets_ok(ins, tiles, B.bounds(tiles)), (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles)))))))), y3) : Yes((B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles)))))))))}
      cert_site(w, h, tiles, ins, os, grid, m, Pl.and_l(B.inlets_ok(ins, tiles, B.bounds(tiles)), (B.outlets_ok(os, tiles, B.bounds(tiles)) && (Rate.is_le(P.total(ins, M.Coal{}), coal) && (Rate.is_le(P.total(ins, M.Sand{}), sand) && (B.minimal(B.inlets_of(ins, M.Coal{}), coal) && (B.minimal(B.inlets_of(ins, M.Sand{}), sand) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, tiles)))))))), y3))

# The marks are a certificate for every legal print: from Handover's laws, only the
# usable smelters make silicon that counts.
def certified(+d: B.Design, +q: Rate.Request, +y: Yes(B.legal(d, q))) -> Yes(H.certifies(B.init(B.job(d)), marks(d))):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +os, +grid}:
      cert_ports(w, h, tiles, ins, os, grid, q,
        Pl.and_l(B.all_modelled(tiles), B.apart(ground0(tiles, ins, os)), Pl.and_l(B.placed(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), B.ports_ok(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q), y)),
        Pl.and_r(B.placed(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), B.ports_ok(B.Design{B.Layout{w, h, tiles}, ins, os, grid}, q), y))


# ---- Two tiles for the ports, when few smelters ask for less ----

def oven_glow(o: Bool, -n: Nat, -m: Nat, -ws: +List<B.Way>, +r: +List<B.Part>, h: Yes(Nat.is_le(n, O.lit_ovens(r)))) -> Yes(Nat.is_le(Nat.add(O.bit(Bool.and(o, True{})), n), O.lit_ovens(B.oven(M.Nominal{}, o, ws) <> r))):
  match o:
    case True{}:
      h
    case False{}:
      h

def no_glow(o: Bool, -n: Nat, -m: Nat, h: Yes(Nat.is_le(n, m))) -> Yes(Nat.is_le(Nat.add(O.bit(Bool.and(o, False{})), n), m)):
  match o:
    case True{}:
      h
    case False{}:
      h

def look_glow(b: B.Block, any: Bool, +pl: +List<B.Tile>, +on: +List<Bool>, +i: Nat, +t: B.Tile, -n: Nat, +r: +List<B.Part>, h: Yes(Nat.is_le(n, O.lit_ovens(r)))) ->
    Yes(Nat.is_le(Nat.add(O.bit(Bool.and(B.bool_at(on, i), O.smelts(b))), n), O.lit_ovens(look(b, any, pl, on, i, t) <> r))):
  match b any:
    case B.Smelter{} any:
      oven_glow(B.bool_at(on, i), n, n, ways(pl, i, t), r, h)
    case B.Node{} any:
      no_glow(B.bool_at(on, i), n, O.lit_ovens(r), h)
    case B.Conveyor{} any:
      no_glow(B.bool_at(on, i), n, O.lit_ovens(r), h)
    case B.Titanium{} any:
      no_glow(B.bool_at(on, i), n, O.lit_ovens(r), h)
    case B.Armored{} any:
      no_glow(B.bool_at(on, i), n, O.lit_ovens(r), h)
    case B.Plastanium{} True{}:
      no_glow(B.bool_at(on, i), n, O.lit_ovens(r), h)
    case B.Plastanium{} False{}:
      no_glow(B.bool_at(on, i), n, O.lit_ovens(r), h)
    case B.Junction{} any:
      no_glow(B.bool_at(on, i), n, O.lit_ovens(r), h)
    case B.Bridge{} any:
      no_glow(B.bool_at(on, i), n, O.lit_ovens(r), h)
    case B.Phase{} any:
      no_glow(B.bool_at(on, i), n, O.lit_ovens(r), h)
    case B.Sorter{} any:
      no_glow(B.bool_at(on, i), n, O.lit_ovens(r), h)
    case B.Inverted{} any:
      no_glow(B.bool_at(on, i), n, O.lit_ovens(r), h)
    case B.Router{} any:
      no_glow(B.bool_at(on, i), n, O.lit_ovens(r), h)
    case B.Distributor{} any:
      no_glow(B.bool_at(on, i), n, O.lit_ovens(r), h)
    case B.Overflow{} any:
      no_glow(B.bool_at(on, i), n, O.lit_ovens(r), h)
    case B.Underflow{} any:
      no_glow(B.bool_at(on, i), n, O.lit_ovens(r), h)
    case B.Unloader{} any:
      no_glow(B.bool_at(on, i), n, O.lit_ovens(r), h)
    case B.Driver{} any:
      no_glow(B.bool_at(on, i), n, O.lit_ovens(r), h)
    case B.Void{} any:
      no_glow(B.bool_at(on, i), n, O.lit_ovens(r), h)

def looks_glow(ts: +List<B.Tile>, +k: Nat, +pl: +List<B.Tile>, +on: +List<Bool>) -> Yes(Nat.is_le(O.lights(ts, k, on), O.lit_ovens(looks(ts, k, pl, on)))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      look_glow(B.block_of(t), B.has_tray(pl), pl, on, k, t, O.lights(r, 1n+k, on), looks(r, 1n+k, pl, on), looks_glow(r, 1n+k, pl, on))

def lit_powered(+tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +grid: +List<Game.Link>, +w: Nat, +h: Nat) ->
    Yes(Nat.is_le(O.lit_up(tiles, ins, os, grid), O.powered(B.Design{B.Layout{w, h, tiles}, ins, os, grid}))):
  +pl = {ground0(tiles, ins, os) : +List<B.Tile>}
  +on = {power0(tiles, ins, os, grid) : +List<Bool>}
  %Equal.sym(+List<B.Part>, rig(pl, on, Nil{}), looks(pl, 0n, pl, on), rig_is(pl, on)) : Yes(Nat.is_le(O.lit_up(tiles, ins, os, grid), O.lit_ovens(_)))
  looks_glow(pl, 0n, pl, on)

def usable_powered(d: B.Design) -> Yes(Nat.is_le(usable(d), O.powered(d))):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +os, +grid}:
      +c = {count0(tiles, ins, os, grid) : Nat}
      A.le_trans(usable(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), O.lit_up(tiles, ins, os, grid), O.powered(B.Design{B.Layout{w, h, tiles}, ins, os, grid}),
        A.le_trans(usable(B.Design{B.Layout{w, h, tiles}, ins, os, grid}), c, O.lit_up(tiles, ins, os, grid), usable_le(w, h, tiles, ins, os, grid),
        keens_lit(power0(tiles, ins, os, grid), raws(tiles, ins, os), outs(tiles, ins, os), ground0(tiles, ins, os), 0n)),
        lit_powered(tiles, ins, os, grid, w, h))

def most(b: Bool, x: Nat, y: Nat) -> Nat:
  match b:
    case True{}:
      y
    case False{}:
      x

# The tiles beside smelters and nodes: ceil(4 u / 9), and two at least.
def spare(+u: Nat) -> Nat:
  most(Nat.is_le(ninths(u), 2n), ninths(u), 2n)

# 4 u + max(2, ceil(4 u / 9)) + ceil((u + 1) / 14)
def best_limit(u: Nat) -> Nat:
  +k = u
  Nat.add(Nat.mul(4n, k), Nat.add(spare(k), F.poles(k)))

def spare_go(b: Bool, +u: Nat, -a: Nat, x: Yes(Nat.is_le(limit(u), a)), y: Yes(Nat.is_le(O.floor(u, 2n), a))) ->
    Yes(Nat.is_le(Nat.add(Nat.mul(4n, u), Nat.add(most(b, ninths(u), 2n), F.poles(u))), a)):
  match b:
    case True{}:
      y
    case False{}:
      x

def groups_up(+a: Nat, +b: Nat, +d: Nat, h: Yes(Nat.is_le(a, b))) -> Yes(Nat.is_le(F.groups(a, d, 0n), F.groups(b, d, 0n))):
  F.groups_le(a, d, 0n, F.groups(b, d, 0n), A.le_trans(a, b, Nat.add(Nat.mul(F.groups(b, d, 0n), 1n+d), 0n), h, O.groups_enough(b, d, 0n)))

def floor_up(+u: Nat, +p: Nat, +h: Yes(Nat.is_le(u, p))) -> Yes(Nat.is_le(O.floor(u, 2n), O.floor(p, 2n))):
  A.add_le_add(Nat.mul(4n, u), Nat.mul(4n, p), Nat.add(2n, F.poles(u)), Nat.add(2n, F.poles(p)), A.mul_le_mul_l(4n, u, p, h),
    A.add_le_add_l(2n, F.poles(u), F.poles(p), groups_up(1n+u, 1n+p, 13n, h)))

# From B.legal alone.
def best_legal(+d: B.Design, +q: Rate.Request, +m: Yes(Nat.is_lt(0n, usable(d))), +y: Yes(B.legal(d, q))) -> Yes(Nat.is_le(best_limit(usable(d)), O.area(d))):
  +u = {usable(d) : Nat}
  +p = {O.powered(d) : Nat}
  +h = {usable_powered(d) : Yes(Nat.is_le(u, p))}
  spare_go(Nat.is_le(ninths(u), 2n), u, O.area(d), fits_legal(d, q, m, y),
    A.le_trans(O.floor(u, 2n), O.floor(p, 2n), O.area(d), floor_up(u, p, h), O.second_law(d, O.laws(d, q, A.lt_le_trans(0n, u, p, m, h), y))))

# The best law here: for every design that works.
def best_law(+q: Rate.Request, +d: B.Design, +n: Nat, w: L.works(q, d, n), +m: Yes(Nat.is_lt(0n, usable(d)))) -> Yes(Nat.is_le(best_limit(usable(d)), O.area(d))):
  best_legal(d, M.split(q, Nat.sub(n, 1n)), m, O.works_legal(q, d, n, w))
# ---- What the final theorem takes ----

def ample_go(+q: Rate.Request, +d: B.Design, +n: Nat, w: L.works1(q, d, n)) -> Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, usable(d))):
  (+ok, all) = w
  +x = {B.init(B.job(d)) : B.Live}
  +r = {Rate.per_tick(T.wanted_of(q)) : Rate.Rate}
  H.delivers_ample(x, marks(d), r, n, certified(d, M.split(q, Nat.sub(n, 1n)), ok),
    Service.one_delivers(~B.Live, ~B.step, ~B.silicon, r, x, n, H.nominal(q, d, n, all(B.no_luck()))))

# n copies of a print that works hold enough usable smelters.
def usable_ample(+q: Rate.Request, +d: B.Design, +n: Nat, w: L.works(q, d, n)) -> Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, usable(d))):
  ample_go(q, d, n, L.works_works1(q, d, n, w))

def turned(+a: Nat, +n: Nat, +u: Nat, +b: Nat, y: Yes(Nat.is_le(a, Nat.mul(Nat.mul(b, n), u)))) -> Yes(Nat.is_le(a, Nat.mul(Nat.mul(n, u), b))):
  %A.mul_comm(b, Nat.mul(n, u)) : Yes(Nat.is_le(a, _))
  %A.mul_assoc(b, n, u) : Yes(Nat.is_le(a, _))
  y

def enough_go(q: Rate.Request, +n: Nat, +u: Nat, y: Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, u))) -> Y.Enough(q, Nat.mul(n, u)):
  match q:
    case Rate.Request{+w, +c, +s}:
      +r = {Rate.per_tick(w) : Rate.Rate}
      turned(Nat.mul(Rate.num(r), 40n), n, u, Rate.den(r), y)

def area_box(b: B.Bounds) -> {O.area_of(b) == Fin.area_of(b) : Nat}:
  match b:
    case B.Bounds{l, r, t, m}:
      {==}

def area_same(d: B.Design) -> {O.area(d) == Fin.area(d) : Nat}:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, os, grid}:
      area_box(B.bounds(tiles))

# best_limit rises.
def two_most(b: Nat) -> Yes(Nat.is_le(2n, most(Nat.is_le(b, 2n), b, 2n))):
  match b:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n+y:
      A.zero_le(1n+y)

def two_up(a: Nat, b: Nat, h: Yes(Nat.is_le(a, b))) -> Yes(Nat.is_le(most(Nat.is_le(a, 2n), a, 2n), most(Nat.is_le(b, 2n), b, 2n))):
  match a b:
    case 0n b:
      two_most(b)
    case 1n b:
      two_most(b)
    case 2n b:
      two_most(b)
    case 3n+x 0n:
      h
    case 3n+x 1n:
      h
    case 3n+x 2n:
      h
    case 3n+x 3n+y:
      h

def limit_rises(m: Nat) -> Yes(Nat.is_le(best_limit(m), best_limit(1n+m))):
  +k = m
  +h = {A.mul_le_mul_l(4n, k, 1n+k, A.le_succ(k)) : Yes(Nat.is_le(Nat.mul(4n, k), Nat.mul(4n, 1n+k)))}
  A.add_le_add(Nat.mul(4n, k), Nat.mul(4n, 1n+k), Nat.add(spare(k), F.poles(k)), Nat.add(spare(1n+k), F.poles(1n+k)), h,
    A.add_le_add(spare(k), spare(1n+k), F.poles(k), F.poles(1n+k), two_up(ninths(k), ninths(1n+k), groups_up(Nat.mul(4n, k), Nat.mul(4n, 1n+k), 8n, h)), groups_up(1n+k, 2n+k, 13n, A.le_succ(k))))

# ---- The limit for one copy's share ----

# What one use of L.works gives: the print is legal, and n copies hold enough usable smelters.
def both_go(+q: Rate.Request, +d: B.Design, +n: Nat, w: L.works1(q, d, n)) -> Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) & Y.Enough(q, Nat.mul(n, usable(d))):
  (+ok, all) = w
  (ok, enough_go(q, n, usable(d), ample_go(q, d, n, (ok, all))))

def share_go(+a: Nat, +p: Nat, +cb: Rate.Rate, +sb: Rate.Rate, +k: Nat, +u: Nat, e: Y.Enough(Fin.ask(a, p, cb, sb), Nat.mul(1n+k, u))) -> Yes(Nat.is_le(Fin.share_needs(Fin.ask(a, p, cb, sb), 1n+k), u)):
  +K = {Fin.needed(Fin.ask(a, p, cb, sb)) : Nat}
  %Equal.sym(Nat, Fin.share_needs(Fin.ask(a, p, cb, sb), 1n+k), Fin.ceil(K, k), Fin.share_exact(a, p, cb, sb, k)) : Yes(Nat.is_le(_, u))
  Fin.ceil_least(K, k, u, Fin.hold_of(a, p, cb, sb, u, 1n+k, e))

def share_most(q: Rate.Request, n: Nat, +u: Nat, want: Y.Wants(q), pn: Yes(Nat.is_lt(0n, n)), e: Y.Enough(q, Nat.mul(n, u))) -> Yes(Nat.is_le(Fin.share_needs(q, n), u)):
  match q n:
    case Rate.Request{Rate.Rate{0n, +p}, +cb, +sb} +n:
      Empty.absurd(Yes(Nat.is_le(Fin.share_needs(Rate.Request{Rate.Rate{0n, p}, cb, sb}, n), u)), A.false_true(want))
    case Rate.Request{Rate.Rate{1n++a, +p}, +cb, +sb} 0n:
      Empty.absurd(Yes(Nat.is_le(Fin.share_needs(Fin.ask(a, p, cb, sb), 0n), u)), A.false_true(pn))
    case Rate.Request{Rate.Rate{1n++a, +p}, +cb, +sb} 1n++k:
      share_go(a, p, cb, sb, k, u, e)

# A print that serves q in n copies has at least the usable smelters one copy's share needs.
def share_usable(+q: Rate.Request, +d: B.Design, +n: Nat, want: Y.Wants(q), pn: Yes(Nat.is_lt(0n, n)), w: L.works(q, d, n)) -> Yes(Nat.is_le(Fin.share_needs(q, n), usable(d))):
  share_most(q, n, usable(d), want, pn, enough_go(q, n, usable(d), usable_ample(q, d, n, w)))

def needed_pos(q: Rate.Request, want: Y.Wants(q)) -> Yes(Nat.is_lt(0n, Fin.needed(q))):
  match q:
    case Rate.Request{Rate.Rate{0n, +p}, +cb, +sb}:
      {==}
    case Rate.Request{Rate.Rate{1n++a, +p}, +cb, +sb}:
      Fin.ceil_pos(Nat.mul(1n+a, 40n), Fin.tick(p), {==})

def split_wants(q: Rate.Request, -k: Nat, want: Y.Wants(q)) -> Y.Wants(M.split(q, k)):
  match q:
    case Rate.Request{Rate.Rate{a, p}, cb, sb}:
      want

def size_go(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), pn: Yes(Nat.is_lt(0n, n)), f: Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))) & Y.Enough(q, Nat.mul(n, usable(d)))) ->
    Yes(Nat.is_le(best_limit(Fin.share_needs(q, n)), Fin.area(d))):
  (+ok, +e) = f
  +r = {M.split(q, Nat.sub(n, 1n)) : Rate.Request}
  +u = {usable(d) : Nat}
  +h = {share_most(q, n, u, want, pn, e) : Yes(Nat.is_le(Fin.share_needs(q, n), u))}
  A.le_trans(best_limit(Fin.share_needs(q, n)), best_limit(u), Fin.area(d), Fin.rises_le(~best_limit, ~limit_rises, Fin.share_needs(q, n), u, h),
    (%area_same(d) : Yes(Nat.is_le(best_limit(u), _))
     best_legal(d, r, A.lt_le_trans(0n, Fin.share_needs(q, n), u, needed_pos(r, split_wants(q, Nat.sub(n, 1n), want)), h), ok)))

# Final.Size, for the law itself.
def size_share() -> Fin.Size(Fin.loose, best_limit):
  +q => +d => +n => want => pn => w => size_go(q, d, n, want, pn, both_go(q, d, n, L.works_works1(q, d, n, w)))

# ---- The larger of this limit and Final.tight ----

def larger(+a: Nat, +b: Nat) -> Nat:
  most(Nat.is_le(a, b), a, b)

def larger_le(b: Bool, -x: Nat, -y: Nat, -c: Nat, f: Yes(Nat.is_le(x, c)), g: Yes(Nat.is_le(y, c))) -> Yes(Nat.is_le(most(b, x, y), c)):
  match b:
    case True{}:
      g
    case False{}:
      f

def larger_l(b: Bool, +x: Nat, +y: Nat, e: {Nat.is_le(x, y) == b : Bool}) -> Yes(Nat.is_le(x, most(b, x, y))):
  match b:
    case True{}:
      e
    case False{}:
      A.le_refl(x)

def not_le(+x: Nat, +y: Nat, e: {Nat.is_le(x, y) == False{} : Bool}, o: Yes(Nat.is_le(x, y)) | Yes(Nat.is_lt(y, x))) -> Yes(Nat.is_lt(y, x)):
  match o:
    case Inl{h}:
      Empty.absurd(Yes(Nat.is_lt(y, x)), A.true_false(Equal.trans(Bool, True{}, Nat.is_le(x, y), False{}, Equal.sym(Bool, Nat.is_le(x, y), True{}, h), e)))
    case Inr{g}:
      g

def larger_r(b: Bool, +x: Nat, +y: Nat, e: {Nat.is_le(x, y) == b : Bool}) -> Yes(Nat.is_le(y, most(b, x, y))):
  match b:
    case True{}:
      A.le_refl(y)
    case False{}:
      A.lt_le(y, x, not_le(x, y, e, A.le_or_gt(x, y)))

# 8, 12, 15, 19, 24, 28, 33, 37, 41, 46 tiles for 1 to 10 smelters' work.
def top_limit(m: Nat) -> Nat:
  +k = m
  larger(best_limit(k), Fin.tight(k))

def top_rises(m: Nat) -> Yes(Nat.is_le(top_limit(m), top_limit(1n+m))):
  +k = m
  +a = {best_limit(1n+k) : Nat}
  +b = {Fin.tight(1n+k) : Nat}
  larger_le(Nat.is_le(best_limit(k), Fin.tight(k)), best_limit(k), Fin.tight(k), larger(a, b),
    A.le_trans(best_limit(k), a, larger(a, b), limit_rises(k), larger_l(Nat.is_le(a, b), a, b, {==})),
    A.le_trans(Fin.tight(k), b, larger(a, b), Fin.tight_rises(k), larger_r(Nat.is_le(a, b), a, b, {==})))

def top_least(m: Nat) -> Yes(Nat.is_le(top_limit(1n), top_limit(1n+m))):
  +k = m
  Fin.rises_le(~top_limit, ~top_rises, 1n, 1n+k, A.zero_le(k))

def pick_size(b: Bool, +q: Rate.Request, +d: B.Design, +n: Nat, want: Y.Wants(q), pn: Yes(Nat.is_lt(0n, n)), w: L.works(q, d, n)) ->
    Yes(Nat.is_le(most(b, best_limit(Fin.share_needs(q, n)), Fin.tight(Fin.share_needs(q, n))), Fin.area(d))):
  match b:
    case True{}:
      Fin.tight_size()(q, d, n, want, pn, w)
    case False{}:
      size_share()(q, d, n, want, pn, w)

def size_top() -> Fin.Size(Fin.loose, top_limit):
  +q => +d => +n => want => pn => w => pick_size(Nat.is_le(best_limit(Fin.share_needs(q, n)), Fin.tight(Fin.share_needs(q, n))), q, d, n, want, pn, w)

# The final theorem with this limit, for Law.works itself. It takes the table of prints.
def best_usable(+q: Rate.Request, +rows: +List<Fin.Row>, serve: Y.Wants(q) -> Supply.Fits(q) -> Fin.Serves(Fin.loose, q, rows)) -> Fin.Verdict(Fin.loose, q):
  Fin.answer(~top_limit, ~top_least, Fin.loose, Fin.loose_strict(), size_top(), q, rows, want => fit => Fin.chosen_of(Fin.loose, q, rows, serve(want, fit)))

# ---- A limit by the rate one copy is asked for ----

# x / (1 + t) at most y / (1 + v) gives as many whole parts at most.
def ceil_ratio(+x: Nat, +t: Nat, +y: Nat, +v: Nat, h: Yes(Nat.is_le(Nat.mul(x, 1n+v), Nat.mul(y, 1n+t)))) -> Yes(Nat.is_le(Fin.ceil(x, t), Fin.ceil(y, v))):
  +c = {Fin.ceil(y, v) : Nat}
  Fin.ceil_least(x, t, c, Rate.le_mul_cancel(x, Nat.mul(c, 1n+t), v,
    A.le_trans(Nat.mul(x, 1n+v), Nat.mul(y, 1n+t), Nat.mul(Nat.mul(c, 1n+t), 1n+v), h,
      (%Rate.mul_right(c, 1n+v, 1n+t) : Yes(Nat.is_le(Nat.mul(y, 1n+t), _))
       Rate.le_mul_right(1n+t, y, Nat.mul(c, 1n+v), Fin.ceil_enough(y, v))))))

def sixty(+p: Nat) -> {1n+Fin.tick(p) == Nat.mul(60n, 1n+p) : Nat}:
  {==}

# (a 40) (60 r) = (a r) (40 60)
def swapped(+a: Nat, +r: Nat) -> {Nat.mul(Nat.mul(a, r), Nat.mul(40n, 60n)) == Nat.mul(Nat.mul(a, 40n), Nat.mul(60n, r)) : Nat}:
  %A.mul_comm(r, 60n) : {Nat.mul(Nat.mul(a, r), Nat.mul(40n, 60n)) == Nat.mul(Nat.mul(a, 40n), _) : Nat}
  Rate.mul_mid(a, r, 40n, 60n)

# a / (1 + p) <= b / (1 + r), both times 40 / 60.
def scaled(+a: Nat, +p: Nat, +b: Nat, +r: Nat, +h: Yes(Nat.is_le(Nat.mul(a, 1n+r), Nat.mul(b, 1n+p)))) ->
    Yes(Nat.is_le(Nat.mul(Nat.mul(a, 40n), 1n+Fin.tick(r)), Nat.mul(Nat.mul(b, 40n), 1n+Fin.tick(p)))):
  %Equal.sym(Nat, 1n+Fin.tick(r), Nat.mul(60n, 1n+r), sixty(r)) : Yes(Nat.is_le(Nat.mul(Nat.mul(a, 40n), _), Nat.mul(Nat.mul(b, 40n), 1n+Fin.tick(p))))
  %Equal.sym(Nat, 1n+Fin.tick(p), Nat.mul(60n, 1n+p), sixty(p)) : Yes(Nat.is_le(Nat.mul(Nat.mul(a, 40n), Nat.mul(60n, 1n+r)), Nat.mul(Nat.mul(b, 40n), _)))
  %swapped(a, 1n+r) : Yes(Nat.is_le(_, Nat.mul(Nat.mul(b, 40n), Nat.mul(60n, 1n+p))))
  %swapped(b, 1n+p) : Yes(Nat.is_le(Nat.mul(Nat.mul(a, 1n+r), Nat.mul(40n, 60n)), _))
  Rate.le_mul_right(Nat.mul(40n, 60n), Nat.mul(a, 1n+r), Nat.mul(b, 1n+p), h)

# The smelters that r silicon a second keeps busy: r / 1.5, rounded up.
def work_of(r: Rate.Rate) -> Nat:
  match r:
    case Rate.Rate{0n, p}:
      0n
    case Rate.Rate{1n+a, +p}:
      Fin.ceil(Nat.mul(1n+a, 40n), Fin.tick(p))

def work_rises(r: Rate.Rate, s: Rate.Rate, h: Yes(Rate.is_le(r, s))) -> Yes(Nat.is_le(work_of(r), work_of(s))):
  match r s:
    case Rate.Rate{0n, p} Rate.Rate{0n, u}:
      {==}
    case Rate.Rate{0n, p} Rate.Rate{1n++b, +u}:
      A.zero_le(Fin.ceil(Nat.mul(1n+b, 40n), Fin.tick(u)))
    case Rate.Rate{1n++a, +p} Rate.Rate{0n, +u}:
      Empty.absurd(Yes(Nat.is_le(work_of(Rate.Rate{1n+a, p}), 0n)), A.false_true(h))
    case Rate.Rate{1n++a, +p} Rate.Rate{1n++b, +u}:
      ceil_ratio(Nat.mul(1n+a, 40n), Fin.tick(p), Nat.mul(1n+b, 40n), Fin.tick(u), scaled(1n+a, p, 1n+b, u, h))

# The least area of a print asked for r silicon a second.
def rate_limit(r: Rate.Rate) -> Nat:
  top_limit(work_of(r))

def rate_rises(+r: Rate.Rate, +s: Rate.Rate, h: Yes(Rate.is_le(r, s))) -> Yes(Nat.is_le(rate_limit(r), rate_limit(s))):
  Fin.rises_le(~top_limit, ~top_rises, work_of(r), work_of(s), work_rises(r, s, h))

# What one of n copies is asked for.
def share_rate(q: Rate.Request, +n: Nat) -> Rate.Rate:
  Y.wanted(M.split(q, Nat.sub(n, 1n)))

def work_share(q: Rate.Request, +n: Nat, want: Y.Wants(q)) -> {Fin.share_needs(q, n) == work_of(share_rate(q, n)) : Nat}:
  match q:
    case Rate.Request{Rate.Rate{0n, p}, cb, sb}:
      Empty.absurd({Fin.share_needs(Rate.Request{Rate.Rate{0n, p}, cb, sb}, n) == work_of(share_rate(Rate.Request{Rate.Rate{0n, p}, cb, sb}, n)) : Nat}, A.false_true(want))
    case Rate.Request{Rate.Rate{1n+a, p}, cb, sb}:
      {==}

# Law.works: a print that serves q in n copies covers rate_limit of its share.
def rate_law(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), pn: Yes(Nat.is_lt(0n, n)), w: L.works(q, d, n)) -> Yes(Nat.is_le(rate_limit(share_rate(q, n)), Fin.area(d))):
  %work_share(q, n, want) : Yes(Nat.is_le(top_limit(_), Fin.area(d)))
  size_top()(q, d, n, want, pn, w)

# ---- What an unloader passes in n ticks ----

def timer_of(c: B.Cell) -> U32:
  match c:
    case B.Lift{timer, last, ps}:
      timer
    case o:
      0

def last_of(c: B.Cell) -> M.Item:
  match c:
    case B.Lift{timer, last, ps}:
      last
    case o:
      M.Silicon{}

def near_of(c: B.Cell) -> +List<B.Partner>:
  match c:
    case B.Lift{timer, last, ps}:
      ps
    case o:
      Nil{}

def cell_out(o: B.Moved) -> B.Cell:
  match o:
    case B.Moved{c, w}:
      c

def work_out(o: B.Moved) -> B.Work:
  match o:
    case B.Moved{c, w}:
      w

# Whether an update changed what stands in any block.
def stirred(w: B.Work, o: B.Moved) -> Bool:
  Bool.not(B.same_cells(B.cells_of(w), B.cells_of(work_out(o))))

# full for a change, and the timer after it, are at most the timer after the tick.
def Paid(+full: U32, +now: U32, +w: B.Work, +o: B.Moved) -> Data:
  T.Le(Nat.add(Nat.mul(T.val(full), M.ones(stirred(w, o))), T.val(timer_of(cell_out(o)))), T.val(now))

def Fair(+full: U32, +now: U32, +w: B.Work, +o: B.Moved) -> Type:
  Paid(full, now, w, o) & T.Below(timer_of(cell_out(o)), full)

def still_paid(+full: U32, +now: U32, +w: B.Work, +c: B.Cell, +v: B.Work, +e: {B.cells_of(w) == B.cells_of(v) : +List<B.Cell>}, +t: T.Below(timer_of(c), now), f: T.Below(timer_of(c), full)) ->
    Fair(full, now, w, B.Moved{c, v}):
  ((%e : T.Le(Nat.add(Nat.mul(T.val(full), M.ones(Bool.not(B.same_cells(B.cells_of(w), _)))), T.val(timer_of(c))), T.val(now))
    %Equal.sym(Bool, B.same_cells(B.cells_of(w), B.cells_of(w)), True{}, B.cells_same(B.cells_of(w))) : T.Le(Nat.add(Nat.mul(T.val(full), M.ones(Bool.not(_))), T.val(timer_of(c))), T.val(now))
    %Equal.sym(Nat, Nat.mul(T.val(full), 0n), 0n, Rate.mul_zero(T.val(full))) : T.Le(Nat.add(_, T.val(timer_of(c))), T.val(now))
    T.le_val(timer_of(c), now, t)), f)

def lost_same(w: B.Work) -> {B.cells_of(w) == B.cells_of(B.lose(w)) : +List<B.Cell>}:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def lower_first(b: Bool, +full: U32, +now: U32, +e: {U32.is_lt(full, now) == b : Bool}) -> T.Below(M.pick(b, full, now), now):
  match b:
    case True{}:
      T.lt_le(full, now, e)
    case False{}:
      T.val_le(now, now, A.le_refl(T.val(now)))

def lower_last(b: Bool, +full: U32, +now: U32, +e: {U32.is_lt(full, now) == b : Bool}) -> T.Below(M.pick(b, full, now), full):
  match b:
    case True{}:
      T.val_le(full, full, A.le_refl(T.val(full)))
    case False{}:
      T.val_le(now, full, T.nlt_val(full, now, e))

def rests(+full: U32, +now: U32, +w: B.Work, +item: M.Item, +ps: +List<B.Partner>, +v: B.Work, +e: {B.cells_of(w) == B.cells_of(v) : +List<B.Cell>}) ->
    Fair(full, now, w, B.Moved{B.Lift{M.lower(now, full), item, ps}, v}):
  still_paid(full, now, w, B.Lift{M.lower(now, full), item, ps}, v, e, lower_first(U32.is_lt(full, now), full, now, {==}), lower_last(U32.is_lt(full, now), full, now, {==}))

def one_most(b: Bool, +f: Nat, +t: Nat, +n: Nat, h: T.Le(Nat.add(t, f), n)) -> T.Le(Nat.add(Nat.mul(f, M.ones(b)), t), n):
  match b:
    case True{}:
      %Equal.sym(Nat, Nat.mul(f, 1n), f, A.mul_one(f)) : T.Le(Nat.add(_, t), n)
      %A.add_comm(t, f) : T.Le(_, n)
      h
    case False{}:
      %Equal.sym(Nat, Nat.mul(f, 0n), 0n, Rate.mul_zero(f)) : T.Le(Nat.add(_, t), n)
      A.le_trans(t, Nat.add(t, f), n, A.le_add_r(t, f), h)

def lifted_fair(got: Maybe<&2, B.Work>, +from: Nat, +to: Nat, +item: M.Item, +ss: +List<B.Stat>, +now: U32, +full: U32, +w: B.Work,
    +due: T.Below(full, now), +cap: T.Below((now - full : U32), full)) -> Fair(full, now, w, B.lifted(got, from, to, item, ss, now, full, w)):
  match got:
    case None{}:
      rests(full, now, w, item, B.ranks(B.kept(ss, None{}, None{})), B.lose(w), lost_same(w))
    case Some{+v}:
      (one_most(stirred(w, B.lifted(Some{v}, from, to, item, ss, now, full, w)), T.val(full), T.val((now - full : U32)), T.val(now), T.sub_val(now, full, T.le_val(full, now, due))), cap)

def moving_fair(yes: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: M.Item, +ss: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work,
    +due: T.Below(full, now), +cap: T.Below((now - full : U32), full)) -> Fair(full, now, w, B.moving(yes, to, dir, from, item, ss, now, full, parts, t, me, w)):
  match yes:
    case True{}:
      lifted_fair(B.give(parts, t, Some{to}, dir, B.plain(me), item, w), from, to, item, ss, now, full, w, due, cap)
    case False{}:
      rests(full, now, w, item, B.ranks(B.kept(ss, None{}, None{})), w, {==})

def move_fair(to: Maybe<&2, B.Stat>, from: Maybe<&2, B.Stat>, +item: M.Item, +ss: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work,
    +due: T.Below(full, now), +cap: T.Below((now - full : U32), full)) -> Fair(full, now, w, B.move(to, from, item, ss, now, full, parts, t, me, w)):
  match to from:
    case Some{B.Stat{+tk, +td, +tu, +tl, +tg, +tt}} Some{B.Stat{+fk, +fd, +fu, +fl, +fg, +ft}}:
      moving_fair(Bool.not(Nat.is_eq(fl, tl)) || Bool.not(ft), tk, td, fk, item, ss, now, full, parts, t, me, w, due, cap)
    case None{} from:
      rests(full, now, w, item, B.ranks(B.kept(ss, None{}, None{})), w, {==})
    case Some{B.Stat{+tk, +td, +tu, +tl, +tg, +tt}} None{}:
      rests(full, now, w, item, B.ranks(B.kept(ss, None{}, None{})), w, {==})

def act_fair(c: Maybe<&2, B.Chosen>, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work,
    +due: T.Below(full, now), +cap: T.Below((now - full : U32), full)) -> Fair(full, now, w, B.act(c, now, full, last, ps, parts, t, me, w)):
  match c:
    case None{}:
      rests(full, now, w, last, ps, w, {==})
    case Some{B.Chosen{+item, +ss}}:
      +so = {B.sort(B.bump(ss), Nil{}) : +List<B.Stat>}
      move_fair(B.first_taker(so), B.last_giver(so), item, so, now, full, parts, t, me, w, due, cap)

# What is asked of an unloader's constants: no sum overflows, and one tick is less than a turn.
def sane_lift(+unit: U32, +full: U32) -> Bool:
  Bool.not(T.tall32(unit)) && (Bool.not(T.tall32(full)) && U32.is_le(unit, full))

def lifting_fair(few: Bool, wait: Bool, +set: Maybe<&2, M.Item>, +timer: U32, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work,
    +e: {U32.is_lt(now, full) == wait : Bool}, +up: T.Below(timer, now), +old: T.Below(timer, full), cap: T.Below(full, now) -> T.Below((now - full : U32), full)) -> Fair(full, now, w, B.lifting(few, wait, set, timer, now, full, last, ps, parts, t, me, w)):
  match few wait:
    case True{} wait:
      still_paid(full, now, w, B.Lift{timer, last, ps}, w, {==}, up, old)
    case False{} True{}:
      still_paid(full, now, w, B.Lift{now, last, ps}, w, {==}, T.val_le(now, now, A.le_refl(T.val(now))), T.lt_le(now, full, e))
    case False{} False{}:
      +due = {T.val_le(full, now, T.nlt_val(now, full, e)) : T.Below(full, now)}
      act_fair(B.choose(set, last, ps, parts, B.cells_of(w), me), now, full, last, ps, parts, t, me, w, due, cap(due))

def not_no(b: Bool, y: Yes(Bool.not(b))) -> M.No(b):
  match b:
    case True{}:
      Empty.absurd(M.No(True{}), A.false_true(y))
    case False{}:
      {==}

# One tick: a change costs full, a tick brings unit, and the timer never passes full.
def Turned(+unit: U32, +full: U32, +timer: U32, +w: B.Work, +o: B.Moved) -> Type:
  T.Le(Nat.add(Nat.mul(T.val(full), M.ones(stirred(w, o))), T.val(timer_of(cell_out(o)))), Nat.add(T.val(timer), T.val(unit))) & T.Below(timer_of(cell_out(o)), full)

def turned_go(+unit: U32, +full: U32, +timer: U32, +now: U32, +w: B.Work, +o: B.Moved, +n: T.Le(T.val(now), Nat.add(T.val(timer), T.val(unit))), f: Fair(full, now, w, o)) -> Turned(unit, full, timer, w, o):
  (p, b) = f
  (A.le_trans(Nat.add(Nat.mul(T.val(full), M.ones(stirred(w, o))), T.val(timer_of(cell_out(o)))), T.val(now), Nat.add(T.val(timer), T.val(unit)), p, n), b)

# now - full <= unit <= full
def capped(+unit: U32, +full: U32, +timer: U32, +now: U32, +n: T.Le(T.val(now), Nat.add(T.val(timer), T.val(unit))), +old: T.Below(timer, full), +uf: T.Below(unit, full), +due: T.Below(full, now)) ->
    T.Below((now - full : U32), full):
  T.val_le((now - full : U32), full,
    T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}, T.Claim{T.V{3n}, T.V{1n}}, T.Claim{T.V{4n}, T.V{1n}}],
      [T.val((now - full : U32)), T.val(full), T.val(now), T.val(timer), T.val(unit)],
      (T.sub_val(now, full, T.le_val(full, now, due)), (n, (T.le_val(timer, full, old), (T.le_val(unit, full, uf), Unit{})))), {==}))

# Every update of an unloader, set or not, whatever the plant and its state.
def lifter_turned(+set: Maybe<&2, M.Item>, +unit: U32, +full: U32, +timer: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work,
    +s: Yes(sane_lift(unit, full)), +old: T.Below(timer, full)) -> Turned(unit, full, timer, w, B.lifter(set, unit, full, timer, last, ps, parts, t, me, w)):
  +now = (timer + unit : U32)
  +r = {Bool.not(T.tall32(full)) && U32.is_le(unit, full) : Bool}
  +tu = {not_no(T.tall32(unit), Pl.and_l(Bool.not(T.tall32(unit)), r, s)) : M.No(T.tall32(unit))}
  +tf = {not_no(T.tall32(full), Pl.and_l(Bool.not(T.tall32(full)), U32.is_le(unit, full), Pl.and_r(Bool.not(T.tall32(unit)), r, s))) : M.No(T.tall32(full))}
  +uf = {Pl.and_r(Bool.not(T.tall32(full)), U32.is_le(unit, full), Pl.and_r(Bool.not(T.tall32(unit)), r, s)) : T.Below(unit, full)}
  +tt = {T.small(timer, full, old, tf) : M.No(T.tall32(timer))}
  +n = {T.add_most(timer, unit, tt, tu) : T.Le(T.val(now), Nat.add(T.val(timer), T.val(unit)))}
  +g = {T.add_least(timer, unit, tt, tu) : T.Le(Nat.add(T.val(timer), T.val(unit)), T.val(now))}
  turned_go(unit, full, timer, now, w, B.lifter(set, unit, full, timer, last, ps, parts, t, me, w), n,
    lifting_fair(Nat.is_lt(List.length(&2, B.Partner, ps), 2n), U32.is_lt(now, full), set, timer, now, full, last, ps, parts, t, me, w, {==},
      T.val_le(timer, now, A.le_trans(T.val(timer), Nat.add(T.val(timer), T.val(unit)), T.val(now), A.le_add_r(T.val(timer), T.val(unit)), g)), old,
      due => capped(unit, full, timer, now, n, old, uf, due)))

# What the unloader finds at one of its updates: the rest of the plant may have done anything.
type Visit is Data:
  Visit{t: B.Tick, w: B.Work}

# The updates that moved something, of a run of them.
def pass_count(vs: +List<Visit>, +set: Maybe<&2, M.Item>, +unit: U32, +full: U32, +parts: +List<B.Part>, +me: Nat, +c: B.Cell) -> Nat:
  match vs:
    case Nil{}:
      0n
    case Con{Visit{+t, +w}, r}:
      +o = B.lifter(set, unit, full, timer_of(c), last_of(c), near_of(c), parts, t, me, w)
      Nat.add(M.ones(stirred(w, o)), pass_count(r, set, unit, full, parts, me, cell_out(o)))

def visits(vs: +List<Visit>) -> Nat:
  match vs:
    case Nil{}:
      0n
    case Con{v, r}:
      1n+visits(r)

def pass_step(+unit: U32, +full: U32, +timer: U32, +w: B.Work, +o: B.Moved, +m: Nat, +n: Nat, f: Turned(unit, full, timer, w, o),
    ih: T.Below(timer_of(cell_out(o)), full) -> T.Le(Nat.mul(T.val(full), m), Nat.add(T.val(timer_of(cell_out(o))), Nat.mul(T.val(unit), n)))) ->
    T.Le(Nat.mul(T.val(full), Nat.add(M.ones(stirred(w, o)), m)), Nat.add(T.val(timer), Nat.mul(T.val(unit), 1n+n))):
  (p, b) = f
  %Equal.sym(Nat, Nat.mul(T.val(full), Nat.add(M.ones(stirred(w, o)), m)), Nat.add(Nat.mul(T.val(full), M.ones(stirred(w, o))), Nat.mul(T.val(full), m)), A.mul_add(T.val(full), M.ones(stirred(w, o)), m)) :
    T.Le(_, Nat.add(T.val(timer), Nat.mul(T.val(unit), 1n+n)))
  %Equal.sym(Nat, Nat.mul(T.val(unit), 1n+n), Nat.add(T.val(unit), Nat.mul(T.val(unit), n)), A.mul_succ(T.val(unit), n)) :
    T.Le(Nat.add(Nat.mul(T.val(full), M.ones(stirred(w, o))), Nat.mul(T.val(full), m)), Nat.add(T.val(timer), _))
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}},
    [T.Claim{T.Plus{T.V{0n}, T.V{5n}}, T.Plus{T.V{2n}, T.V{3n}}}, T.Claim{T.V{1n}, T.Plus{T.V{5n}, T.V{4n}}}],
    [Nat.mul(T.val(full), M.ones(stirred(w, o))), Nat.mul(T.val(full), m), T.val(timer), T.val(unit), Nat.mul(T.val(unit), n), T.val(timer_of(cell_out(o)))],
    (p, (ih(b), Unit{})), {==})

# In n updates an unloader moves at most (unit n + timer) / full items.
def pass_most(vs: +List<Visit>, +set: Maybe<&2, M.Item>, +unit: U32, +full: U32, +parts: +List<B.Part>, +me: Nat, +c: B.Cell, +s: Yes(sane_lift(unit, full)), +old: T.Below(timer_of(c), full)) ->
    T.Le(Nat.mul(T.val(full), pass_count(vs, set, unit, full, parts, me, c)), Nat.add(T.val(timer_of(c)), Nat.mul(T.val(unit), visits(vs)))):
  match vs:
    case Nil{}:
      %Equal.sym(Nat, Nat.mul(T.val(full), 0n), 0n, Rate.mul_zero(T.val(full))) : T.Le(_, Nat.add(T.val(timer_of(c)), Nat.mul(T.val(unit), 0n)))
      A.zero_le(Nat.add(T.val(timer_of(c)), Nat.mul(T.val(unit), 0n)))
    case Con{Visit{+t, +w}, +r}:
      +o = {B.lifter(set, unit, full, timer_of(c), last_of(c), near_of(c), parts, t, me, w) : B.Moved}
      pass_step(unit, full, timer_of(c), w, o, pass_count(r, set, unit, full, parts, me, cell_out(o)), visits(r),
        lifter_turned(set, unit, full, timer_of(c), last_of(c), near_of(c), parts, t, me, w, s, old),
        b => pass_most(r, set, unit, full, parts, me, cell_out(o), s, b))

def zero_first(+z: Nat, +a: Nat, +b: Nat, ez: {z == 0n : Nat}, h: T.Le(a, Nat.add(z, b))) -> T.Le(a, b):
  A.le_trans(a, Nat.add(z, b), b, h, A.le_of_eq(Nat.add(z, b), b, Equal.cong(Nat, Nat, x => Nat.add(x, b), z, 0n, ez)))

def in_numbers(+f: Nat, +g: Nat, +u: Nat, +v: Nat, +z: Nat, +m: Nat, +n: Nat, ef: {f == g : Nat}, eu: {u == v : Nat}, ez: {z == 0n : Nat}, h: T.Le(Nat.mul(f, m), Nat.add(z, Nat.mul(u, n)))) ->
    T.Le(Nat.mul(g, m), Nat.mul(v, n)):
  %ef : T.Le(Nat.mul(_, m), Nat.mul(v, n))
  %eu : T.Le(Nat.mul(f, m), Nat.mul(_, n))
  zero_first(z, Nat.mul(f, m), Nat.mul(u, n), ez, h)

def sixty_is() -> {T.val(60) == 60n : Nat}:
  {==}

def eleven_is() -> {T.val(11) == 11n : Nat}:
  {==}

def turn_in(+vs: +List<Visit>, +set: Maybe<&2, M.Item>, +unit: U32, +full: U32, +parts: +List<B.Part>, +me: Nat, +c: B.Cell, +g: Nat, +v: Nat, +s: Yes(sane_lift(unit, full)), +old: T.Below(timer_of(c), full),
    ef: {T.val(full) == g : Nat}, eu: {T.val(unit) == v : Nat}, ez: {T.val(timer_of(c)) == 0n : Nat}) -> T.Le(Nat.mul(pass_count(vs, set, unit, full, parts, me, c), g), Nat.mul(visits(vs), v)):
  %A.mul_comm(g, pass_count(vs, set, unit, full, parts, me, c)) : T.Le(_, Nat.mul(visits(vs), v))
  %A.mul_comm(v, visits(vs)) : T.Le(Nat.mul(g, pass_count(vs, set, unit, full, parts, me, c)), _)
  in_numbers(T.val(full), g, T.val(unit), v, T.val(timer_of(c)), pass_count(vs, set, unit, full, parts, me, c), visits(vs), ef, eu, ez,
    pass_most(vs, set, unit, full, parts, me, c, s, old))

def sane_nominal() -> Yes(sane_lift(11, 60)):
  {==}

def fresh_low(+x: U32, +f: U32, +e: {T.val(x) == 0n : Nat}) -> T.Below(x, f):
  T.val_le(x, f, (%Equal.sym(Nat, T.val(x), 0n, e) : T.Le(_, T.val(f))
    A.zero_le(T.val(f))))

# Nominal timing, for an unloader whose timer is 0, as in the first state: 60 for each item, 11 for each tick.
# So at most 11 items in 60 ticks, on average.
def eleven(+vs: +List<Visit>, +set: Maybe<&2, M.Item>, +parts: +List<B.Part>, +me: Nat, +c: B.Cell, +e: {T.val(timer_of(c)) == 0n : Nat}) ->
    T.Le(Nat.mul(pass_count(vs, set, 11, 60, parts, me, c), 60n), Nat.mul(visits(vs), 11n)):
  turn_in(vs, set, 11, 60, parts, me, c, 60n, 11n, sane_nominal(), fresh_low(timer_of(c), 60, e), sixty_is(), eleven_is(), e)

# The same with the constants of the Float timing.
def eleven_float(+vs: +List<Visit>, +set: Maybe<&2, M.Item>, +parts: +List<B.Part>, +me: Nat, +c: B.Cell, +old: T.Below(timer_of(c), 11439011)) ->
    T.Le(Nat.mul(T.val(11439011), pass_count(vs, set, 2097152, 11439011, parts, me, c)), Nat.add(T.val(timer_of(c)), Nat.mul(T.val(2097152), visits(vs)))):
  pass_most(vs, set, 2097152, 11439011, parts, me, c, {==}, old)
