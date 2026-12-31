import Base
import ./Game.bend as Game

# Six free tiles between four smelters, and what each can be: a finite question about the strips of 11 x 2.
#
# A board has a list of kinds for each tile and a list of ports for each of its open sides: what they may
# still be. A tile's kind is what its block does with items (ChainLoad.takes, Chain.gives, arrive). If every
# list has one entry the board is one design. A tree of cuts (explore/columns/src/bin/ends.rs prints it)
# splits the full board until each leaf is shut: coal or sand has a trail from an inlet to an outlet, or
# some smelter can't be served or lit, or an unloader taps, or a plastanium conveyor loads towards nothing.
# `check` runs the tree; what it proves is in LastCheck.bend.

# ---- Kinds ----

# Inert: a node, nothing, or a block that never passes anything on. Load: a plastanium conveyor that loads,
# with its direction. Tray: any other one; it takes only stacks. End: a bridge or phase conveyor without a link. Link: with one, to tile k, dir d
# (to its own tile if it links to the bridge outside that feeds it: what it takes goes nowhere).
# Sort: which items go straight on (coal, sand, silicon); the others turn. Unl: which items it draws.
type K is Data:
  Inert{}
  Hub{}
  Cross{}
  Gate{}
  Tray{}
  Load{r: Game.Rot}
  End{}
  Belt{r: Game.Rot}
  Arm{r: Game.Rot}
  Sort{c: Bool, s: Bool, x: Bool}
  Unl{c: Bool, s: Bool, x: Bool}
  Link{k: Nat, d: Game.Rot}

type Item is Data:
  Coal{}
  Sand{}
  Sil{}

type Port is Data:
  Shut{}
  In{i: Item}
  Way{}

# At: tile j, direction and gates passed as in Chain.Stop. Oven: smelter q.
type Stop is Data:
  At{j: Nat, d: Game.Rot, n: Nat}
  Oven{q: Nat}

# What lies on a side of a tile.
type Side is Data:
  Rim{}
  By{j: Nat}
  Fire{q: Nat}

type Sides is Data:
  Sides{e: Side, n: Side, w: Side, s: Side}

type Mask is Data:
  Mask{ks: +List<K>, e: +List<Port>, n: +List<Port>, w: +List<Port>, s: +List<Port>}

# ---- Small tests ----

def rot(a: Game.Rot, b: Game.Rot) -> Bool:
  match a b:
    case Game.East{} Game.East{}:
      True{}
    case Game.North{} Game.North{}:
      True{}
    case Game.West{} Game.West{}:
      True{}
    case Game.South{} Game.South{}:
      True{}
    case _ _:
      False{}

def back(a: Game.Rot) -> Game.Rot:
  match a:
    case Game.East{}:
      Game.West{}
    case Game.North{}:
      Game.South{}
    case Game.West{}:
      Game.East{}
    case Game.South{}:
      Game.North{}

# b is to the left or to the right of a.
def turn(a: Game.Rot, b: Game.Rot) -> Bool:
  match a b:
    case Game.East{} Game.North{}:
      True{}
    case Game.East{} Game.South{}:
      True{}
    case Game.West{} Game.North{}:
      True{}
    case Game.West{} Game.South{}:
      True{}
    case Game.North{} Game.East{}:
      True{}
    case Game.North{} Game.West{}:
      True{}
    case Game.South{} Game.East{}:
      True{}
    case Game.South{} Game.West{}:
      True{}
    case _ _:
      False{}

def zero(n: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n+m:
      False{}

def east(d: Game.Rot, n: Nat) -> Bool:
  match d n:
    case Game.East{} 0n:
      True{}
    case _ _:
      False{}

def pick(i: Item, c: Bool, s: Bool, x: Bool) -> Bool:
  match i:
    case Coal{}:
      c
    case Sand{}:
      s
    case Sil{}:
      x

def item(a: Item, b: Item) -> Bool:
  match a b:
    case Coal{} Coal{}:
      True{}
    case Sand{} Sand{}:
      True{}
    case Sil{} Sil{}:
      True{}
    case _ _:
      False{}

def same(a: Stop, b: Stop) -> Bool:
  match a b:
    case At{i, d, n} At{j, e, m}:
      Nat.is_eq(i, j) && (rot(d, e) && Nat.is_eq(n, m))
    case Oven{p} Oven{q}:
      Nat.is_eq(p, q)
    case _ _:
      False{}

# ---- What a kind does ----

# k can hold an item at a stop with this direction and depth.
def stands(k: K, d: Game.Rot, n: Nat) -> Bool:
  match k:
    case Gate{}:
      Nat.is_lt(n, 3n)
    case Sort{c, s, x}:
      Nat.is_lt(n, 3n)
    case Cross{}:
      zero(n)
    case o:
      east(d, n)

def ahead(yes: Bool, d: Game.Rot, e: Game.Rot) -> Bool:
  match yes:
    case True{}:
      rot(d, e)
    case False{}:
      turn(d, e)

# k hands item i on to side e.
def gives(k: K, i: Item, +d: Game.Rot, +e: Game.Rot) -> Bool:
  match k:
    case Inert{}:
      False{}
    case Link{t, r}:
      False{}
    case Cross{}:
      rot(d, e)
    case Gate{}:
      rot(d, e) || turn(d, e)
    case Belt{r}:
      rot(r, e)
    case Arm{r}:
      rot(r, e)
    case Sort{c, s, x}:
      ahead(pick(i, c, s, x), d, e)
    case o:
      True{}

# k takes an item that moves in direction b. belt: from a conveyor or at an inlet. port: at an inlet.
def takes(k: K, +b: Game.Rot, belt: Bool, port: Bool) -> Bool:
  match k:
    case Inert{}:
      False{}
    case Unl{c, s, x}:
      False{}
    case Tray{}:
      False{}
    case End{}:
      port
    case Link{t, r}:
      port || Bool.not(rot(r, back(b)))
    case Belt{r}:
      Bool.not(rot(r, back(b)))
    case Arm{+r}:
      rot(r, b) || (belt && Bool.not(rot(r, back(b))))
    case o:
      True{}

# Having taken it, with n gates passed before, k holds it at direction d and depth m. No item passes three gates
# in a row.
def holds(k: K, b: Game.Rot, +n: Nat, d: Game.Rot, m: Nat) -> Bool:
  match k:
    case Gate{}:
      rot(b, d) && (Nat.is_lt(n, 2n) && Nat.is_eq(1n+n, m))
    case Sort{c, s, x}:
      rot(b, d) && (Nat.is_lt(n, 2n) && Nat.is_eq(1n+n, m))
    case Cross{}:
      rot(b, d) && zero(m)
    case o:
      east(d, m)

# ---- Questions about a kind ----

type Q is Data:
  Give{i: Item, d: Game.Rot, n: Nat, e: Game.Rot}
  Take{b: Game.Rot, n: Nat, d: Game.Rot, m: Nat}
  Sure{b: Game.Rot, n: Nat, belt: Bool, d: Game.Rot, m: Nat}
  Enter{b: Game.Rot, d: Game.Rot, m: Nat}
  Lets{i: Item}
  Passes{i: Item}
  To{k: Nat}
  From{k: Nat, d: Game.Rot}
  Points{r: Game.Rot}
  Aims{r: Game.Rot}
  Armed{r: Game.Rot}
  Live{}
  Dead{}
  Hubs{}
  Crosses{}
  Overs{}
  Gates{}
  Sorts{}
  Unls{}
  Frees{}
  Ends{}
  Bound{}
  Links{}
  Spans{}
  Belts{}
  Trays{}
  Packs{}
  Loads{}
  Faces{r: Game.Rot}
  Meets{r: Game.Rot}
  Milds{}
  Tracks{}

def is_gate(k: K) -> Bool:
  match k:
    case Gate{}:
      True{}
    case Sort{c, s, x}:
      True{}
    case o:
      False{}

def is_sort(k: K) -> Bool:
  match k:
    case Sort{c, s, x}:
      True{}
    case o:
      False{}

def is_unl(k: K) -> Bool:
  match k:
    case Unl{c, s, x}:
      True{}
    case o:
      False{}

def is_link(k: K) -> Bool:
  match k:
    case Link{t, r}:
      True{}
    case o:
      False{}

def is_end(k: K) -> Bool:
  match k:
    case End{}:
      True{}
    case o:
      False{}

def is_span(k: K) -> Bool:
  match k:
    case Link{t, r}:
      True{}
    case End{}:
      True{}
    case o:
      False{}

def is_belt(k: K) -> Bool:
  match k:
    case Belt{r}:
      True{}
    case Arm{r}:
      True{}
    case o:
      False{}

# Any plastanium conveyor.
def is_tray(k: K) -> Bool:
  match k:
    case Tray{}:
      True{}
    case Load{r}:
      True{}
    case o:
      False{}

def is_pack(k: K) -> Bool:
  match k:
    case Tray{}:
      True{}
    case o:
      False{}

def is_load(k: K) -> Bool:
  match k:
    case Load{r}:
      True{}
    case o:
      False{}

def faces(k: K, r: Game.Rot) -> Bool:
  match k:
    case Load{q}:
      rot(q, r)
    case o:
      False{}

# A plastanium conveyor that does not load towards r.
def meets(k: K, r: Game.Rot) -> Bool:
  match k:
    case Tray{}:
      True{}
    case Load{q}:
      Bool.not(rot(q, r))
    case o:
      False{}

# What a trail may lead over.
def is_mild(k: K) -> Bool:
  match k:
    case Belt{r}:
      True{}
    case Arm{r}:
      True{}
    case Hub{}:
      True{}
    case Gate{}:
      True{}
    case End{}:
      True{}
    case Link{t, r}:
      True{}
    case Sort{True{}, True{}, True{}}:
      True{}
    case Sort{False{}, False{}, False{}}:
      True{}
    case o:
      False{}

def is_track(k: K) -> Bool:
  match k:
    case Tray{}:
      True{}
    case Load{r}:
      True{}
    case Belt{r}:
      True{}
    case Arm{r}:
      True{}
    case o:
      False{}

def is_inert(k: K) -> Bool:
  match k:
    case Inert{}:
      True{}
    case o:
      False{}

def is_hub(k: K) -> Bool:
  match k:
    case Hub{}:
      True{}
    case o:
      False{}

def is_cross(k: K) -> Bool:
  match k:
    case Cross{}:
      True{}
    case o:
      False{}

def is_over(k: K) -> Bool:
  match k:
    case Gate{}:
      True{}
    case o:
      False{}

def lets(k: K, i: Item) -> Bool:
  match k:
    case Unl{c, s, x}:
      pick(i, c, s, x)
    case o:
      False{}

def passes(k: K, i: Item) -> Bool:
  match k:
    case Sort{c, s, x}:
      pick(i, c, s, x)
    case o:
      False{}

def to(k: K, t: Nat) -> Bool:
  match k:
    case Link{u, r}:
      Nat.is_eq(u, t)
    case o:
      False{}

def from(k: K, t: Nat, d: Game.Rot) -> Bool:
  match k:
    case Link{u, r}:
      Nat.is_eq(u, t) && rot(r, d)
    case o:
      False{}

def points(k: K, r: Game.Rot) -> Bool:
  match k:
    case Belt{q}:
      rot(q, r)
    case Arm{q}:
      rot(q, r)
    case o:
      False{}

def aims(k: K, r: Game.Rot) -> Bool:
  match k:
    case Link{u, q}:
      rot(q, r)
    case o:
      False{}

def armed(k: K, r: Game.Rot) -> Bool:
  match k:
    case Arm{q}:
      rot(q, r)
    case o:
      False{}

def is_free(k: K) -> Bool:
  match k:
    case Unl{True{}, True{}, True{}}:
      True{}
    case o:
      False{}

def ask(q: Q, +k: K) -> Bool:
  match q:
    case Give{i, +d, n, +e}:
      gives(k, i, d, e) && stands(k, d, n)
    case Take{+b, n, d, m}:
      takes(k, b, True{}, False{}) && holds(k, b, n, d, m)
    case Sure{+b, n, belt, d, m}:
      takes(k, b, belt, False{}) && holds(k, b, n, d, m)
    case Enter{+b, d, m}:
      takes(k, b, True{}, True{}) && holds(k, b, 0n, d, m)
    case Lets{i}:
      lets(k, i)
    case Passes{i}:
      passes(k, i)
    case To{t}:
      to(k, t)
    case From{t, d}:
      from(k, t, d)
    case Points{r}:
      points(k, r)
    case Aims{r}:
      aims(k, r)
    case Armed{r}:
      armed(k, r)
    case Live{}:
      Bool.not(is_inert(k))
    case Dead{}:
      is_inert(k)
    case Hubs{}:
      is_hub(k)
    case Crosses{}:
      is_cross(k)
    case Overs{}:
      is_over(k)
    case Gates{}:
      is_gate(k)
    case Sorts{}:
      is_sort(k)
    case Unls{}:
      is_unl(k)
    case Frees{}:
      is_free(k)
    case Ends{}:
      is_end(k)
    case Bound{}:
      Bool.not(is_end(k))
    case Links{}:
      is_link(k)
    case Spans{}:
      is_span(k)
    case Belts{}:
      is_belt(k)
    case Trays{}:
      is_tray(k)
    case Packs{}:
      is_pack(k)
    case Loads{}:
      is_load(k)
    case Faces{r}:
      faces(k, r)
    case Meets{r}:
      meets(k, r)
    case Milds{}:
      is_mild(k)
    case Tracks{}:
      is_track(k)

def any(+q: Q, ks: +List<K>) -> Bool:
  match ks:
    case Nil{}:
      False{}
    case Con{+k, r}:
      ask(q, k) || any(q, r)

def all(+q: Q, ks: +List<K>) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{+k, r}:
      ask(q, k) && all(q, r)

# ---- Questions about a side ----

type R is Data:
  Of{i: Item}
  Outs{}
  Shuts{}
  Ins{}

def ask_port(q: R, p: Port) -> Bool:
  match q p:
    case Of{i} In{j}:
      item(i, j)
    case Outs{} Way{}:
      True{}
    case Shuts{} Shut{}:
      True{}
    case Ins{} In{j}:
      True{}
    case _ _:
      False{}

def any_port(+q: R, ps: +List<Port>) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{p, r}:
      ask_port(q, p) || any_port(q, r)

def all_port(+q: R, ps: +List<Port>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, r}:
      ask_port(q, p) && all_port(q, r)

# ---- Looking up ----

def kinds(ms: +List<Mask>, j: Nat) -> +List<K>:
  match ms j:
    case Nil{} j:
      Nil{}
    case Con{Mask{ks, e, n, w, s}, r} 0n:
      ks
    case Con{m, r} 1n+i:
      kinds(r, i)

def port_of(m: Mask, x: Game.Rot) -> +List<Port>:
  match m x:
    case Mask{ks, e, n, w, s} Game.East{}:
      e
    case Mask{ks, e, n, w, s} Game.North{}:
      n
    case Mask{ks, e, n, w, s} Game.West{}:
      w
    case Mask{ks, e, n, w, s} Game.South{}:
      s

def ports(ms: +List<Mask>, j: Nat, x: Game.Rot) -> +List<Port>:
  match ms j:
    case Nil{} j:
      Nil{}
    case Con{m, r} 0n:
      port_of(m, x)
    case Con{m, r} 1n+i:
      ports(r, i, x)

def side_of(s: Sides, x: Game.Rot) -> Side:
  match s x:
    case Sides{e, n, w, s} Game.East{}:
      e
    case Sides{e, n, w, s} Game.North{}:
      n
    case Sides{e, n, w, s} Game.West{}:
      w
    case Sides{e, n, w, s} Game.South{}:
      s

# f: the drawing, the four sides of each tile.
def side(f: +List<Sides>, j: Nat, x: Game.Rot) -> Side:
  match f j:
    case Nil{} j:
      Rim{}
    case Con{s, r} 0n:
      side_of(s, x)
    case Con{s, r} 1n+i:
      side(r, i, x)

# ---- Where an item may have come from, where it may go ----

def put(yes: Bool, s: Stop, rest: +List<Stop>) -> +List<Stop>:
  match yes:
    case True{}:
      s <> rest
    case False{}:
      rest

def one(+ks: +List<K>, +a: Nat, +i: Item, +n: Nat, +e: Game.Rot, +d: Game.Rot, rest: +List<Stop>) -> +List<Stop>:
  put(any(Give{i, d, n, e}, ks), At{a, d, n}, rest)

# The stops of tile a at depth n from which it may give item i to side e.
def four(+ks: +List<K>, +a: Nat, +i: Item, +n: Nat, +e: Game.Rot, rest: +List<Stop>) -> +List<Stop>:
  one(ks, a, i, n, e, Game.East{}, one(ks, a, i, n, e, Game.North{}, one(ks, a, i, n, e, Game.West{}, one(ks, a, i, n, e, Game.South{}, rest))))

def four_if(yes: Bool, +ks: +List<K>, +a: Nat, +i: Item, +n: Nat, +e: Game.Rot, rest: +List<Stop>) -> +List<Stop>:
  match yes:
    case True{}:
      four(ks, a, i, n, e, rest)
    case False{}:
      rest

# From the side x of tile j, where it holds the item at d, n.
def behind(s: Side, +ms: +List<Mask>, +i: Item, +j: Nat, +d: Game.Rot, +n: Nat, +b: Game.Rot, rest: +List<Stop>) -> +List<Stop>:
  match s:
    case Rim{}:
      rest
    case Fire{q}:
      put(east(d, n) && any(Lets{i}, kinds(ms, j)), Oven{q}, rest)
    case By{+a}:
      four_if(any(Take{b, 0n, d, n}, kinds(ms, j)), kinds(ms, a), a, i, 0n, b, four_if(any(Take{b, 1n, d, n}, kinds(ms, j)), kinds(ms, a), a, i, 1n, b,
        four_if(any(Take{b, 2n, d, n}, kinds(ms, j)), kinds(ms, a), a, i, 2n, b,
        put(zero(n) && any(Trays{}, kinds(ms, a)), At{a, Game.East{}, 0n}, rest))))

# Tiles that may link to tile j, from tile a on.
def linkers(ms: +List<Mask>, +a: Nat, +j: Nat, rest: +List<Stop>) -> +List<Stop>:
  match ms:
    case Nil{}:
      rest
    case Con{Mask{ks, e, n, w, s}, r}:
      put(any(To{j}, ks), At{a, Game.East{}, 0n}, linkers(r, 1n+a, j, rest))

def linkers_if(yes: Bool, +ms: +List<Mask>, +j: Nat, rest: +List<Stop>) -> +List<Stop>:
  match yes:
    case True{}:
      linkers(ms, 0n, j, rest)
    case False{}:
      rest

def is_fire(s: Side, q: Nat) -> Bool:
  match s:
    case Fire{p}:
      Nat.is_eq(p, q)
    case o:
      False{}

def feeder(yes: Bool, +ks: +List<K>, +a: Nat, +i: Item, +e: Game.Rot, rest: +List<Stop>) -> +List<Stop>:
  match yes:
    case True{}:
      four(ks, a, i, 0n, e, four(ks, a, i, 1n, e, four(ks, a, i, 2n, e, rest)))
    case False{}:
      rest

# The tiles that touch smelter q, from tile a on.
def feeders(f: +List<Sides>, +ms: +List<Mask>, +a: Nat, +i: Item, +q: Nat) -> +List<Stop>:
  match f:
    case Nil{}:
      Nil{}
    case Con{Sides{e, n, w, s}, r}:
      feeder(is_fire(e, q), kinds(ms, a), a, i, Game.East{}, feeder(is_fire(n, q), kinds(ms, a), a, i, Game.North{},
        feeder(is_fire(w, q), kinds(ms, a), a, i, Game.West{}, feeder(is_fire(s, q), kinds(ms, a), a, i, Game.South{}, feeders(r, ms, 1n+a, i, q)))))

def before(+f: +List<Sides>, +ms: +List<Mask>, +i: Item, t: Stop) -> +List<Stop>:
  match t:
    case Oven{+q}:
      feeders(f, ms, 0n, i, q)
    case At{+j, +d, +n}:
      behind(side(f, j, Game.East{}), ms, i, j, d, n, Game.West{}, behind(side(f, j, Game.North{}), ms, i, j, d, n, Game.South{},
        behind(side(f, j, Game.West{}), ms, i, j, d, n, Game.East{}, behind(side(f, j, Game.South{}), ms, i, j, d, n, Game.North{},
          linkers_if(east(d, n) && any(Spans{}, kinds(ms, j)), ms, j, Nil{})))))

# Tile a, entered in direction b with n gates passed.
def into(+ks: +List<K>, +a: Nat, +b: Game.Rot, +n: Nat, rest: +List<Stop>) -> +List<Stop>:
  put(any(Take{b, n, b, 1n+n}, ks), At{a, b, 1n+n}, put(any(Take{b, n, b, 0n}, ks), At{a, b, 0n}, put(any(Take{b, n, Game.East{}, 0n}, ks), At{a, Game.East{}, 0n}, rest)))

def into_if(yes: Bool, +ks: +List<K>, +a: Nat, +b: Game.Rot, +n: Nat, rest: +List<Stop>) -> +List<Stop>:
  match yes:
    case True{}:
      into(ks, a, b, n, rest)
    case False{}:
      rest

# A stack handed to tile a: a gate, a sorter or a junction may send it on in any direction.
def strew(+yes: Bool, +a: Nat, rest: +List<Stop>) -> +List<Stop>:
  put(yes, At{a, Game.East{}, 0n}, put(yes, At{a, Game.North{}, 0n}, put(yes, At{a, Game.West{}, 0n}, put(yes, At{a, Game.South{}, 0n}, rest))))

# Out of tile j to its side b.
def beyond(s: Side, +ms: +List<Mask>, +j: Nat, +d: Game.Rot, +n: Nat, +b: Game.Rot, rest: +List<Stop>) -> +List<Stop>:
  match s:
    case By{+a}:
      into_if(any(Give{Sil{}, d, n, b}, kinds(ms, j)), kinds(ms, a), a, b, n, strew(east(d, n) && any(Trays{}, kinds(ms, j)), a, rest))
    case Fire{+q}:
      put(east(d, n) && any(Packs{}, kinds(ms, j)), Oven{q}, rest)
    case Rim{}:
      rest

def linked(ms: +List<Mask>, +a: Nat, +ks: +List<K>, rest: +List<Stop>) -> +List<Stop>:
  match ms:
    case Nil{}:
      rest
    case Con{m, r}:
      put(any(To{a}, ks), At{a, Game.East{}, 0n}, linked(r, 1n+a, ks, rest))

def linked_if(yes: Bool, +ms: +List<Mask>, +ks: +List<K>, rest: +List<Stop>) -> +List<Stop>:
  match yes:
    case True{}:
      linked(ms, 0n, ks, rest)
    case False{}:
      rest

def taker(yes: Bool, +ks: +List<K>, +a: Nat, +b: Game.Rot, rest: +List<Stop>) -> +List<Stop>:
  match yes:
    case True{}:
      into(ks, a, b, 0n, put(any(Lets{Sil{}}, ks), At{a, Game.East{}, 0n}, rest))
    case False{}:
      rest

def takers(f: +List<Sides>, +ms: +List<Mask>, +a: Nat, +q: Nat) -> +List<Stop>:
  match f:
    case Nil{}:
      Nil{}
    case Con{Sides{e, n, w, s}, r}:
      taker(is_fire(e, q), kinds(ms, a), a, Game.West{}, taker(is_fire(n, q), kinds(ms, a), a, Game.South{},
        taker(is_fire(w, q), kinds(ms, a), a, Game.East{}, taker(is_fire(s, q), kinds(ms, a), a, Game.North{}, takers(r, ms, 1n+a, q)))))

def after(+f: +List<Sides>, +ms: +List<Mask>, t: Stop) -> +List<Stop>:
  match t:
    case Oven{+q}:
      takers(f, ms, 0n, q)
    case At{+j, +d, +n}:
      beyond(side(f, j, Game.East{}), ms, j, d, n, Game.East{}, beyond(side(f, j, Game.North{}), ms, j, d, n, Game.North{},
        beyond(side(f, j, Game.West{}), ms, j, d, n, Game.West{}, beyond(side(f, j, Game.South{}), ms, j, d, n, Game.South{},
          linked_if(east(d, n), ms, kinds(ms, j), Nil{})))))

# Coal and sand are followed backwards from a smelter, silicon forwards.
def nexts(i: Item, +f: +List<Sides>, +ms: +List<Mask>, t: Stop) -> +List<Stop>:
  match i:
    case Coal{}:
      before(f, ms, Coal{}, t)
    case Sand{}:
      before(f, ms, Sand{}, t)
    case Sil{}:
      after(f, ms, t)

# ---- The ends of a walk ----

def inlet(s: Side, +ms: +List<Mask>, +i: Item, +j: Nat, +d: Game.Rot, +n: Nat, +x: Game.Rot) -> Bool:
  match s:
    case Rim{}:
      any_port(Of{i}, ports(ms, j, x)) && any(Enter{back(x), d, n}, kinds(ms, j))
    case o:
      False{}

def outlet(s: Side, +ms: +List<Mask>, +j: Nat, +d: Game.Rot, +n: Nat, +x: Game.Rot) -> Bool:
  match s:
    case Rim{}:
      any_port(Outs{}, ports(ms, j, x)) && any(Give{Sil{}, d, n, x}, kinds(ms, j))
    case o:
      False{}

def enters(+f: +List<Sides>, +ms: +List<Mask>, +i: Item, t: Stop) -> Bool:
  match t:
    case Oven{q}:
      False{}
    case At{+j, +d, +n}:
      inlet(side(f, j, Game.East{}), ms, i, j, d, n, Game.East{}) || (inlet(side(f, j, Game.North{}), ms, i, j, d, n, Game.North{}) ||
        (inlet(side(f, j, Game.West{}), ms, i, j, d, n, Game.West{}) || inlet(side(f, j, Game.South{}), ms, i, j, d, n, Game.South{})))

def leaves(+f: +List<Sides>, +ms: +List<Mask>, t: Stop) -> Bool:
  match t:
    case Oven{q}:
      False{}
    case At{+j, +d, +n}:
      outlet(side(f, j, Game.East{}), ms, j, d, n, Game.East{}) || (outlet(side(f, j, Game.North{}), ms, j, d, n, Game.North{}) ||
        (outlet(side(f, j, Game.West{}), ms, j, d, n, Game.West{}) || outlet(side(f, j, Game.South{}), ms, j, d, n, Game.South{})))

def ends(i: Item, +f: +List<Sides>, +ms: +List<Mask>, t: Stop) -> Bool:
  match i:
    case Coal{}:
      enters(f, ms, Coal{}, t)
    case Sand{}:
      enters(f, ms, Sand{}, t)
    case Sil{}:
      leaves(f, ms, t)

# ---- No walk ----

def mem(xs: +List<Stop>, +s: Stop) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{+x, r}:
      same(x, s) || mem(r, s)

type Front is Data:
  Front{todo: +List<Stop>, seen: +List<Stop>}

def push_if(old: Bool, +s: Stop, f: Front) -> Front:
  match old f:
    case True{} f:
      f
    case False{} Front{todo, seen}:
      Front{s <> todo, s <> seen}

def seen_of(f: Front) -> +List<Stop>:
  match f:
    case Front{todo, seen}:
      seen

def push(xs: +List<Stop>, +f: Front) -> Front:
  match xs:
    case Nil{}:
      f
    case Con{+x, r}:
      push(r, push_if(mem(seen_of(f), x), x, f))

# Every stop that can be reached is no end.
def shut(fuel: Nat, w: Front, +i: Item, +f: +List<Sides>, +ms: +List<Mask>) -> Bool:
  match fuel w:
    case 0n w:
      False{}
    case 1n+n Front{Nil{}, seen}:
      True{}
    case 1n+n Front{Con{+t, r}, seen}:
      Bool.not(ends(i, f, ms, t)) && shut(n, push(nexts(i, f, ms, t), Front{r, seen}), i, f, ms)

def shut_from(+i: Item, +q: Nat, +f: +List<Sides>, +ms: +List<Mask>) -> Bool:
  shut(80n, Front{[Oven{q}], [Oven{q}]}, i, f, ms)

# ---- A walk out ----

def is_rim(s: Side) -> Bool:
  match s:
    case Rim{}:
      True{}
    case o:
      False{}

def is_by(s: Side, k: Nat) -> Bool:
  match s:
    case By{j}:
      Nat.is_eq(j, k)
    case o:
      False{}

def some_fire(s: Side) -> Bool:
  match s:
    case Fire{q}:
      True{}
    case o:
      False{}

# No tile links to j in direction b.
def none_from(ms: +List<Mask>, +j: Nat, +b: Game.Rot) -> Bool:
  match ms:
    case Nil{}:
      True{}
    case Con{Mask{ks, e, n, w, s}, r}:
      Bool.not(any(From{j, b}, ks)) && none_from(r, j, b)

# An end gives nothing to a side from which a link comes.
def clear(+ms: +List<Mask>, +j: Nat, +x: Game.Rot) -> Bool:
  all(Bound{}, kinds(ms, j)) || none_from(ms, j, back(x))

def hop_side(+f: +List<Sides>, +ms: +List<Mask>, +i: Item, +j: Nat, +d: Game.Rot, +n: Nat, +k: Nat, +e: Game.Rot, +m: Nat, +x: Game.Rot) -> Bool:
  (is_by(side(f, j, x), k) && all(Give{i, d, n, x}, kinds(ms, j))) && (clear(ms, j, x) &&
    (all(Sure{x, n, False{}, e, m}, kinds(ms, k)) || (all(Belts{}, kinds(ms, j)) && all(Sure{x, n, True{}, e, m}, kinds(ms, k)))))

def hop(+f: +List<Sides>, +ms: +List<Mask>, +i: Item, a: Stop, b: Stop) -> Bool:
  match a b:
    case At{+j, +d, +n} At{+k, +e, +m}:
      (hop_side(f, ms, i, j, d, n, k, e, m, Game.East{}) || (hop_side(f, ms, i, j, d, n, k, e, m, Game.North{}) ||
        (hop_side(f, ms, i, j, d, n, k, e, m, Game.West{}) || hop_side(f, ms, i, j, d, n, k, e, m, Game.South{})))) ||
        (east(e, m) && all(To{k}, kinds(ms, j)))
    case _ _:
      False{}

def out_side(+f: +List<Sides>, +ms: +List<Mask>, +i: Item, +j: Nat, +d: Game.Rot, +n: Nat, +x: Game.Rot) -> Bool:
  (is_rim(side(f, j, x)) && all_port(Outs{}, ports(ms, j, x))) && (all(Give{i, d, n, x}, kinds(ms, j)) && clear(ms, j, x))

def in_side(+f: +List<Sides>, +ms: +List<Mask>, +i: Item, +j: Nat, +d: Game.Rot, +n: Nat, +x: Game.Rot) -> Bool:
  is_rim(side(f, j, x)) && (all_port(Of{i}, ports(ms, j, x)) && all(Enter{back(x), d, n}, kinds(ms, j)))

def goes_out(+f: +List<Sides>, +ms: +List<Mask>, +i: Item, a: Stop) -> Bool:
  match a:
    case At{+j, +d, +n}:
      out_side(f, ms, i, j, d, n, Game.East{}) || (out_side(f, ms, i, j, d, n, Game.North{}) || (out_side(f, ms, i, j, d, n, Game.West{}) || out_side(f, ms, i, j, d, n, Game.South{})))
    case Oven{q}:
      False{}

# An inlet hands the item to a.
def comes_in(+f: +List<Sides>, +ms: +List<Mask>, +i: Item, a: Stop) -> Bool:
  match a:
    case At{+j, +d, +n}:
      in_side(f, ms, i, j, d, n, Game.East{}) || (in_side(f, ms, i, j, d, n, Game.North{}) || (in_side(f, ms, i, j, d, n, Game.West{}) || in_side(f, ms, i, j, d, n, Game.South{})))
    case Oven{q}:
      False{}

def along(xs: +List<Stop>, +a: Stop, +f: +List<Sides>, +ms: +List<Mask>, +i: Item) -> Bool:
  match xs:
    case Nil{}:
      goes_out(f, ms, i, a)
    case Con{+b, r}:
      hop(f, ms, i, a, b) && along(r, b, f, ms, i)

def raw(i: Item) -> Bool:
  match i:
    case Sil{}:
      False{}
    case o:
      True{}

def mild(xs: +List<Stop>, +ms: +List<Mask>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{At{j, d, n}, r}:
      all(Milds{}, kinds(ms, j)) && mild(r, ms)
    case Con{Oven{q}, r}:
      False{}

# Item i goes from an inlet over the stops xs, all of them mild, to an outlet.
def leak(xs: +List<Stop>, +f: +List<Sides>, +ms: +List<Mask>, +i: Item) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{+a, +r}:
      raw(i) && ((comes_in(f, ms, i, a) && along(r, a, f, ms, i)) && mild(a <> r, ms))

# ---- A loading conveyor that faces nothing ----

# What tile j faces with side r is, at best, a plastanium conveyor that does not load back at it.
def met(s: Side, +ms: +List<Mask>, +r: Game.Rot) -> Bool:
  match s:
    case By{k}:
      any(Meets{back(r)}, kinds(ms, k))
    case o:
      False{}

def led_by(+f: +List<Sides>, +ms: +List<Mask>, +j: Nat, +r: Game.Rot) -> Bool:
  any(Faces{r}, kinds(ms, j)) && met(side(f, j, r), ms, r)

def lone(+f: +List<Sides>, +ms: +List<Mask>, +j: Nat) -> Bool:
  Nat.is_lt(j, 6n) && (all(Loads{}, kinds(ms, j)) && Bool.not(led_by(f, ms, j, Game.East{}) || (led_by(f, ms, j, Game.North{}) || (led_by(f, ms, j, Game.West{}) || led_by(f, ms, j, Game.South{})))))

# ---- A tap ----

def bit(b: Bool) -> Nat:
  match b:
    case True{}:
      1n
    case False{}:
      0n

def by_fire(s: Sides, +q: Nat) -> Bool:
  match s:
    case Sides{e, n, w, s}:
      is_fire(e, q) || (is_fire(n, q) || (is_fire(w, q) || is_fire(s, q)))

# How many unloaders stand at smelter q, at most.
def drains(f: +List<Sides>, ms: +List<Mask>, +q: Nat) -> Nat:
  match f ms:
    case Con{s, r} Con{Mask{ks, a, b, c, d}, t}:
      Nat.add(bit(by_fire(s, q) && any(Unls{}, ks)), drains(r, t, q))
    case _ _:
      0n

def tap_out(+f: +List<Sides>, +ms: +List<Mask>, +j: Nat, +x: Game.Rot) -> Bool:
  is_rim(side(f, j, x)) && all_port(Outs{}, ports(ms, j, x))

# Beside tile j on this side: no plastanium conveyor, or a smelter with three unloaders at most.
def tap_calm(s: Side, +f: +List<Sides>, +ms: +List<Mask>) -> Bool:
  match s:
    case Rim{}:
      True{}
    case By{k}:
      Bool.not(any(Trays{}, kinds(ms, k)))
    case Fire{q}:
      Nat.is_le(drains(f, ms, q), 3n)

def calm(+f: +List<Sides>, +ms: +List<Mask>, +j: Nat, +x: Game.Rot) -> Bool:
  tap_calm(side(f, j, x), f, ms)

# Tile j is an unloader with no item set, at an outlet and at a smelter.
def tapped(+f: +List<Sides>, +ms: +List<Mask>, +j: Nat) -> Bool:
  all(Frees{}, kinds(ms, j)) && (((tap_out(f, ms, j, Game.East{}) || (tap_out(f, ms, j, Game.North{}) || (tap_out(f, ms, j, Game.West{}) || tap_out(f, ms, j, Game.South{})))) &&
    (some_fire(side(f, j, Game.East{})) || (some_fire(side(f, j, Game.North{})) || (some_fire(side(f, j, Game.West{})) || some_fire(side(f, j, Game.South{})))))) &&
    ((calm(f, ms, j, Game.East{}) && calm(f, ms, j, Game.North{})) && (calm(f, ms, j, Game.West{}) && calm(f, ms, j, Game.South{}))))

# ---- Dark smelters ----

# No tile of js can be a node.
def dark(js: +List<Nat>, +ms: +List<Mask>) -> Bool:
  match js:
    case Nil{}:
      True{}
    case Con{j, r}:
      Bool.not(any(Dead{}, kinds(ms, j))) && dark(r, ms)

# ls: for each smelter the tiles from which a node lights it.
def lamps(ls: +List<+List<Nat>>, q: Nat) -> +List<Nat>:
  match ls q:
    case Nil{} q:
      Nil{}
    case Con{js, r} 0n:
      js
    case Con{js, r} 1n+p:
      lamps(r, p)

# ---- The tree ----

type Tree is Data:
  Leak{i: Item, xs: +List<Stop>}
  Starve{i: Item, q: Nat}
  Tap{j: Nat}
  Lone{j: Nat}
  Dark{q: Nat}
  Rest{n: Nat}
  Cut{j: Nat, q: Q, a: Tree, b: Tree}
  Gap{j: Nat, x: Game.Rot, q: R, a: Tree, b: Tree}
  Sole{j: Nat, x: Game.Rot, i: Item, a: Tree, b: Tree}

# The kinds for which the answer is `yes`.
def part_if(yes: Bool, k: K, r: +List<K>) -> +List<K>:
  match yes:
    case True{}:
      k <> r
    case False{}:
      r

def part(ks: +List<K>, +q: Q, +yes: Bool) -> +List<K>:
  match ks:
    case Nil{}:
      Nil{}
    case Con{+k, r}:
      part_if(Bool.not(Bool.xor(ask(q, k), yes)), k, part(r, q, yes))

def slit_if(yes: Bool, p: Port, r: +List<Port>) -> +List<Port>:
  match yes:
    case True{}:
      p <> r
    case False{}:
      r

def slit(ps: +List<Port>, +q: R, +yes: Bool) -> +List<Port>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{+p, r}:
      slit_if(Bool.not(Bool.xor(ask_port(q, p), yes)), p, slit(r, q, yes))

def cut(ms: +List<Mask>, j: Nat, +q: Q, +yes: Bool) -> +List<Mask>:
  match ms j:
    case Nil{} j:
      Nil{}
    case Con{Mask{ks, e, n, w, s}, r} 0n:
      Mask{part(ks, q, yes), e, n, w, s} <> r
    case Con{m, r} 1n+i:
      m <> cut(r, i, q, yes)

def slit_at(m: Mask, x: Game.Rot, +q: R, +yes: Bool) -> Mask:
  match m x:
    case Mask{ks, e, n, w, s} Game.East{}:
      Mask{ks, slit(e, q, yes), n, w, s}
    case Mask{ks, e, n, w, s} Game.North{}:
      Mask{ks, e, slit(n, q, yes), w, s}
    case Mask{ks, e, n, w, s} Game.West{}:
      Mask{ks, e, n, slit(w, q, yes), s}
    case Mask{ks, e, n, w, s} Game.South{}:
      Mask{ks, e, n, w, slit(s, q, yes)}

def gap(ms: +List<Mask>, j: Nat, x: Game.Rot, +q: R, +yes: Bool) -> +List<Mask>:
  match ms j:
    case Nil{} j:
      Nil{}
    case Con{m, r} 0n:
      slit_at(m, x, q, yes) <> r
    case Con{m, r} 1n+i:
      m <> gap(r, i, x, q, yes)

def slit4(m: Mask, +i: Item, a: Bool, b: Bool, c: Bool, d: Bool) -> Mask:
  match m:
    case Mask{ks, e, n, w, s}:
      Mask{ks, slit(e, Of{i}, a), slit(n, Of{i}, b), slit(w, Of{i}, c), slit(s, Of{i}, d)}

# No side has an inlet for i.
def clean(m: Mask, +i: Item) -> Mask:
  slit4(m, i, False{}, False{}, False{}, False{})

def cleans(ms: +List<Mask>, +i: Item) -> +List<Mask>:
  match ms:
    case Nil{}:
      Nil{}
    case Con{m, r}:
      clean(m, i) <> cleans(r, i)

# Only side x has one.
def only(m: Mask, +x: Game.Rot, +i: Item) -> Mask:
  slit4(m, i, rot(x, Game.East{}), rot(x, Game.North{}), rot(x, Game.West{}), rot(x, Game.South{}))

# The one inlet for i stands at side x of tile j.
def sole(ms: +List<Mask>, j: Nat, +x: Game.Rot, +i: Item) -> +List<Mask>:
  match ms j:
    case Nil{} j:
      Nil{}
    case Con{m, r} 0n:
      only(m, x, i) <> cleans(r, i)
    case Con{m, r} 1n+k:
      clean(m, i) <> sole(r, k, x, i)

# ---- Boxes: what a tree leaves over for the next ----

def rot_code(r: Game.Rot) -> Nat:
  match r:
    case Game.East{}:
      0n
    case Game.North{}:
      1n
    case Game.West{}:
      2n
    case Game.South{}:
      3n

type Code is Data:
  Code{t: Nat, k: Nat, c: Bool, s: Bool, x: Bool}

def code(k: K) -> Code:
  match k:
    case Inert{}:
      Code{0n, 0n, True{}, True{}, True{}}
    case Hub{}:
      Code{1n, 0n, True{}, True{}, True{}}
    case Cross{}:
      Code{2n, 0n, True{}, True{}, True{}}
    case Gate{}:
      Code{3n, 0n, True{}, True{}, True{}}
    case Tray{}:
      Code{4n, 0n, True{}, True{}, True{}}
    case End{}:
      Code{5n, 0n, True{}, True{}, True{}}
    case Load{r}:
      Code{14n, rot_code(r), True{}, True{}, True{}}
    case Belt{r}:
      Code{6n, rot_code(r), True{}, True{}, True{}}
    case Arm{r}:
      Code{7n, rot_code(r), True{}, True{}, True{}}
    case Sort{c, s, x}:
      Code{8n, 0n, c, s, x}
    case Unl{c, s, x}:
      Code{9n, 0n, c, s, x}
    case Link{k, r}:
      Code{Nat.add(10n, rot_code(r)), k, True{}, True{}, True{}}

def both(a: Bool, b: Bool) -> Bool:
  match a b:
    case True{} True{}:
      True{}
    case False{} False{}:
      True{}
    case _ _:
      False{}

def same_code(a: Code, b: Code) -> Bool:
  match a b:
    case Code{t, k, c, s, x} Code{u, l, d, r, y}:
      Nat.is_eq(t, u) && (Nat.is_eq(k, l) && (both(c, d) && (both(s, r) && both(x, y))))

def has(ks: +List<K>, +k: K) -> Bool:
  match ks:
    case Nil{}:
      False{}
    case Con{x, r}:
      same_code(code(x), code(k)) || has(r, k)

def sub(ks: +List<K>, +ls: +List<K>) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{+k, r}:
      has(ls, k) && sub(r, ls)

def port_code(p: Port) -> Nat:
  match p:
    case Shut{}:
      0n
    case Way{}:
      1n
    case In{Coal{}}:
      2n
    case In{Sand{}}:
      3n
    case In{Sil{}}:
      4n

def has_port(ps: +List<Port>, +p: Port) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{x, r}:
      Nat.is_eq(port_code(x), port_code(p)) || has_port(r, p)

def sub_port(ps: +List<Port>, +qs: +List<Port>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{+p, r}:
      has_port(qs, p) && sub_port(r, qs)

def within(ms: +List<Mask>, ns: +List<Mask>) -> Bool:
  match ms ns:
    case Nil{} Nil{}:
      True{}
    case Con{Mask{ks, e, n, w, s}, r} Con{Mask{ls, f, m, v, t}, q}:
      sub(ks, ls) && (sub_port(e, f) && (sub_port(n, m) && (sub_port(w, v) && (sub_port(s, t) && within(r, q)))))
    case _ _:
      False{}

def box(bs: +List<+List<Mask>>, n: Nat) -> +List<Mask>:
  match bs n:
    case Nil{} n:
      Nil{}
    case Con{b, r} 0n:
      b
    case Con{b, r} 1n+m:
      box(r, m)

# Every leaf is shut, or lies in the box it names.
def check(t: Tree, +f: +List<Sides>, +ls: +List<+List<Nat>>, +ms: +List<Mask>, +bs: +List<+List<Mask>>) -> Bool:
  match t:
    case Leak{+i, xs}:
      leak(xs, f, ms, i)
    case Starve{+i, +q}:
      Nat.is_lt(q, 4n) && shut_from(i, q, f, ms)
    case Tap{+j}:
      Nat.is_lt(j, 6n) && tapped(f, ms, j)
    case Lone{j}:
      lone(f, ms, j)
    case Dark{+q}:
      Nat.is_lt(q, 4n) && dark(lamps(ls, q), ms)
    case Rest{n}:
      within(ms, box(bs, n))
    case Cut{+j, +q, a, b}:
      check(a, f, ls, cut(ms, j, q, True{}), bs) && check(b, f, ls, cut(ms, j, q, False{}), bs)
    case Gap{+j, +x, +q, a, b}:
      check(a, f, ls, gap(ms, j, x, q, True{}), bs) && check(b, f, ls, gap(ms, j, x, q, False{}), bs)
    case Sole{+j, +x, +i, a, b}:
      raw(i) && (check(a, f, ls, sole(ms, j, x, i), bs) && check(b, f, ls, gap(ms, j, x, Of{i}, False{}), bs))

# Tiles 0 and 1 as in a, the others as in b.
def meld(a: +List<Mask>, b: +List<Mask>) -> +List<Mask>:
  match a b:
    case Con{m, Con{n, r}} Con{u, Con{v, s}}:
      m <> n <> s
    case _ b:
      b

# One tree for each of the boxes bs, melded into a.
def row(ts: +List<Tree>, +f: +List<Sides>, +ls: +List<+List<Nat>>, +a: +List<Mask>, bs: +List<+List<Mask>>) -> Bool:
  match ts bs:
    case Con{t, r} Con{b, q}:
      check(t, f, ls, meld(a, b), Nil{}) && row(r, f, ls, a, q)
    case Nil{} Nil{}:
      True{}
    case _ _:
      False{}

def rows(tss: +List<+List<Tree>>, +f: +List<Sides>, +ls: +List<+List<Nat>>, as: +List<+List<Mask>>, +bs: +List<+List<Mask>>) -> Bool:
  match tss as:
    case Con{ts, r} Con{+a, q}:
      row(ts, f, ls, a, bs) && rows(r, f, ls, q, bs)
    case Nil{} Nil{}:
      True{}
    case _ _:
      False{}
