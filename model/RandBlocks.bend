import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R

# The tick model of GenBlocks.bend with makers that draw what they make at random:
# separator and disassembler (Separator.java, v160.9; explore/random/FACTS.md has the
# lines). A draw is not a probability here but an input, like the items at the inlets: a
# number for each place and tick, so a law can speak of all draws there are.
#
# What such a maker does in a tick:
# - It works if it has power and what a craft needs, and holds fewer than its capacity of
#   what it doesn't need, all items together (shouldConsume).
# - At the end of a craft it draws an item. One that it holds the full capacity of is thrown away
#   (updateTile); else the item goes to a neighbour that takes it, or into the store (offload).
# - Every 5 ticks it offers what it holds, but nothing it needs: the first neighbour from its turn on
#   that takes one of the items gets the first one it takes (dump, canDump).
# All else is GenBlocks. What it calls a sink is a jar here: it takes any item, and what it
# got in the tick is seen and taken out, so that one can tell what each outlet carries.

# ---- Draws ----

# name: of the makers (GenBlocks.Maker) this is about. outs: the item for each number that can
# be drawn, each number as likely as any other.
type Mix is Data:
  Mix{name: Nat, outs: +List<Nat>}

# The n-th of xs and after its end of all, again and again.
def cycle(n: Nat, xs: +List<Nat>, +all: +List<Nat>) -> Nat:
  match n xs:
    case 0n Nil{}:
      G.nth0(all, 0n)
    case 0n Con{x, r}:
      x
    case 1n+k Nil{}:
      cycle(k, P.tail0(all), all)
    case 1n+k Con{x, r}:
      cycle(k, r, all)

# What the number n means: every number is a draw.
def drawn(+outs: +List<Nat>, n: Nat) -> Nat:
  cycle(n, outs, outs)

def outs_if(yes: Bool, outs: +List<Nat>, rest: Unit -> +List<Nat>) -> +List<Nat>:
  match yes:
    case True{}:
      outs
    case False{}:
      rest(Unit{})

def outs_of(ms: +List<Mix>, +name: Nat) -> +List<Nat>:
  match ms:
    case Nil{}:
      Nil{}
    case Con{Mix{n, outs}, rest}:
      outs_if(Nat.is_eq(n, name), outs, u => outs_of(rest, name))

def tile_outs(t: G.Tile, +ms: +List<Mix>) -> +List<Nat>:
  match t:
    case G.Tile{G.Factory{k}, x, y, rot, item, to, links}:
      outs_of(ms, G.name_of(k))
    case o:
      Nil{}

# For each place what is drawn from there; nothing where no maker draws.
def draws_of(ts: +List<G.Tile>, +ms: +List<Mix>) -> +List<+List<Nat>>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      tile_outs(t, ms) <> draws_of(r, ms)

def deal(outs: +List<Nat>, roll: Nat) -> Maybe<&2, Nat>:
  match outs:
    case Nil{}:
      None{}
    case Con{+x, +r}:
      Some{drawn(x <> r, roll)}

# The item for each place in a tick. rolls: a number for each place; those of blocks that don't
# draw mean nothing.
def dealt(draws: +List<+List<Nat>>, +rolls: +List<Nat>) -> +List<Maybe<&2, Nat>>:
  match draws:
    case Nil{}:
      Nil{}
    case Con{o, r}:
      deal(o, P.head0(rolls)) <> dealt(r, P.tail0(rolls))

def item_at(items: +List<Maybe<&2, Nat>>, i: Nat) -> Maybe<&2, Nat>:
  match items i:
    case Nil{} _:
      None{}
    case Con{x, r} 0n:
      x
    case Con{x, r} 1n+k:
      item_at(r, k)

# ---- A maker that draws ----

# How much it holds of what it doesn't need.
def wares(held: +List<Nat>, needs: +List<Nat>) -> Nat:
  match held needs:
    case Con{h, hs} Con{0n, ns}:
      Nat.add(h, wares(hs, ns))
    case Con{h, hs} Con{1n+n, ns}:
      wares(hs, ns)
    case _ _:
      0n

# The items it can give away, from place k on.
def offers(held: +List<Nat>, needs: +List<Nat>, +k: Nat) -> +List<Nat>:
  match held needs:
    case Con{1n+h, hs} Con{0n, ns}:
      k <> offers(hs, ns, 1n+k)
    case Con{h, hs} Con{n, ns}:
      offers(hs, ns, 1n+k)
    case _ _:
      Nil{}

def came(out: Maybe<&2, G.Sent>, +item: Nat, k: G.Maker, held: +List<Nat>, progress: U32, turn: Nat, w: G.Work) -> G.Moved:
  match out:
    case Some{G.Sent{j, i, v}}:
      G.Moved{G.Craft{k, held, progress, j}, v}
    case None{}:
      G.Moved{G.Craft{k, G.more_at(held, item), progress, turn}, w}

# The item just drawn.
def make(room: Bool, +item: Nat, +k: G.Maker, +held: +List<Nat>, +progress: U32, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick,
  +me: Nat, near: +List<B.Way>, +w: G.Work) -> G.Moved:
  match room:
    case True{}:
      came(G.unload(parts, t, me, near, turn, G.only(item, None{}), w), item, k, held, progress, turn, w)
    case False{}:
      G.Moved{G.Craft{k, held, progress, turn}, w}

def heat(unfinished: Bool, +item: Nat, +k: G.Maker, +held: +List<Nat>, +progress: U32, full: U32, +turn: Nat, +parts: +List<G.Part>,
  +t: B.Tick, +me: Nat, near: +List<B.Way>, +w: G.Work) -> G.Moved:
  match unfinished:
    case True{}:
      G.Moved{G.Craft{k, held, M.lower(progress, G.whole_of(k)), turn}, w}
    case False{}:
      +left = G.paid(held, G.needs_of(k))
      make(Nat.is_lt(G.nth0(left, item), G.cap_of(k)), item, k, left, M.lower((progress - full : U32), G.whole_of(k)), turn, parts, t, me, near, w)

def cook(ready: Bool, item: Nat, +k: G.Maker, +held: +List<Nat>, +progress: U32, turn: Nat, gain: U32, +full: U32,
  +parts: +List<G.Part>, +t: B.Tick, +me: Nat, near: +List<B.Way>, w: G.Work) -> G.Moved:
  match ready:
    case True{}:
      +p = M.rounded((progress + gain : U32))
      heat(U32.is_lt(p, full), item, k, held, p, full, turn, parts, t, me, near, w)
    case False{}:
      G.Moved{G.Craft{k, held, progress, turn}, w}

def gone(out: Maybe<&2, G.Sent>, +k: G.Maker, held: +List<Nat>, progress: U32, turn: Nat, w: G.Work) -> G.Moved:
  match out:
    case Some{G.Sent{j, item, v}}:
      G.Moved{G.Craft{k, G.less_at(held, item), progress, j}, v}
    case None{}:
      G.Moved{G.Craft{k, held, progress, turn}, w}

def dump_some(items: +List<Nat>, +k: G.Maker, +held: +List<Nat>, +progress: U32, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick,
  +me: Nat, near: +List<B.Way>, +w: G.Work) -> G.Moved:
  match items:
    case Nil{}:
      G.Moved{G.Craft{k, held, progress, turn}, w}
    case Con{i, rest}:
      gone(G.unload(parts, t, me, near, turn, G.Offer{i <> rest, B.all_sides(), None{}}, w), k, held, progress, turn, w)

def dump(fire: Bool, +parts: +List<G.Part>, +t: B.Tick, +me: Nat, near: +List<B.Way>, r: G.Moved) -> G.Moved:
  match fire:
    case False{}:
      r
    case True{}:
      match r:
        case G.Moved{G.Craft{+k, +held, progress, turn}, w}:
          dump_some(offers(held, G.needs_of(k), 0n), k, held, progress, turn, parts, t, me, near, w)
        case G.Moved{c, w}:
          G.Moved{c, w}

def brew(powered: Bool, late: Bool, gain: U32, full: U32, +near: +List<B.Way>, item: Nat, +k: G.Maker, +held: +List<Nat>, progress: U32,
  turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, w: G.Work) -> G.Moved:
  dump(B.fire_of(t), parts, t, i, near, cook((powered && ((Bool.not(late) || B.warm_of(t)) && Nat.is_lt(wares(held, G.needs_of(k)), G.cap_of(k)))) &&
    G.affords(held, G.needs_of(k)), item, k, held, progress, turn, gain, full, parts, t, i, near, w))

# item: what is drawn here in this tick if a craft ends; None: a block that doesn't draw.
def update(item: Maybe<&2, Nat>, part: Maybe<&2, G.Part>, c: G.Cell, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, w: G.Work) -> G.Moved:
  match item:
    case None{}:
      G.update(part, c, parts, t, i, w)
    case Some{it}:
      match part:
        case Some{G.Oven{powered, late, gain, full, near}}:
          match c:
            case G.Craft{k, held, progress, turn}:
              brew(powered, late, gain, full, near, it, k, held, progress, turn, parts, t, i, w)
            case o:
              G.Moved{o, w}
        case o:
          G.Moved{c, w}

# ---- One tick ----

def visit(item: Maybe<&2, Nat>, cell: Maybe<&2, G.Cell>, part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, w: G.Work) -> G.Work:
  match cell:
    case None{}:
      match w:
        case G.Work{cells, done, todo, sold, wrong, lost}:
          G.Work{cells, i <> done, todo, sold, wrong, True{}}
    case Some{c}:
      G.settle(i, update(item, part, c, parts, t, i, w))

# As GenBlocks.run.
def run(fuel: Nat, +items: +List<Maybe<&2, Nat>>, +parts: +List<G.Part>, +t: B.Tick, w: G.Work) -> G.Work:
  match fuel:
    case 0n:
      match w:
        case G.Work{cells, done, Nil{}, sold, wrong, lost}:
          G.Work{cells, done, Nil{}, sold, wrong, lost}
        case G.Work{cells, done, todo, sold, wrong, lost}:
          G.Work{cells, done, todo, sold, wrong, True{}}
    case 1n+f:
      match w:
        case G.Work{cells, done, Nil{}, sold, wrong, lost}:
          G.Work{cells, done, Nil{}, sold, wrong, lost}
        case G.Work{+cells, done, Con{+i, rest}, sold, wrong, lost}:
          run(f, items, parts, t, visit(item_at(items, i), List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i,
            G.Work{cells, done, rest, sold, wrong, lost}))

# ---- Jars: what stands behind the outlets ----

def ones(n: Nat) -> +List<Nat>:
  match n:
    case 0n:
      Nil{}
    case 1n+k:
      1n <> ones(k)

# A block that takes 9 of each item and makes nothing; it is emptied after each tick. No maker
# has its name (there are fewer than 30 in facts.json).
def jar(+kinds: Nat) -> G.Maker:
  G.Maker{30n, 1n, 0n, False{}, 1n, 0, 1, 9n, 0n, ones(kinds), kinds, 0n}

def jar_part(p: G.Part) -> G.Part:
  match p:
    case G.Sink{goal}:
      G.Oven{False{}, False{}, 0, 1, Nil{}}
    case o:
      o

def jar_parts(ps: +List<G.Part>) -> +List<G.Part>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{p, r}:
      jar_part(p) <> jar_parts(r)

def jar_cell(p: Maybe<&2, G.Part>, c: G.Cell, +kinds: Nat) -> G.Cell:
  match p:
    case Some{G.Sink{goal}}:
      G.Craft{jar(kinds), G.zeros0(kinds), 0, 0n}
    case o:
      c

def jar_cells(ps: +List<G.Part>, cs: +List<G.Cell>, +kinds: Nat) -> +List<G.Cell>:
  match ps cs:
    case Con{p, r} Con{c, s}:
      jar_cell(Some{p}, c, kinds) <> jar_cells(r, s, kinds)
    case _ cs:
      cs

# What a jar got, and the jar empty.
type Shelf is Data:
  Shelf{got: +List<+List<Nat>>, cells: +List<G.Cell>}

def seen(is_jar: Bool, +held: +List<Nat>, k: G.Maker, progress: U32, turn: Nat, rest: Shelf) -> Shelf:
  match is_jar rest:
    case True{} Shelf{got, cells}:
      Shelf{held <> got, G.Craft{k, G.zeros0(List.length(&2, Nat, held)), progress, turn} <> cells}
    case False{} Shelf{got, cells}:
      Shelf{got, G.Craft{k, held, progress, turn} <> cells}

def keep(c: G.Cell, rest: Shelf) -> Shelf:
  match rest:
    case Shelf{got, cells}:
      Shelf{got, c <> cells}

# The jars stand in the order of the outlets.
def empty_jars(cs: +List<G.Cell>) -> Shelf:
  match cs:
    case Nil{}:
      Shelf{Nil{}, Nil{}}
    case Con{c, r}:
      match c:
        case G.Craft{+k, +held, progress, turn}:
          seen(Nat.is_eq(G.name_of(k), 30n), held, k, progress, turn, empty_jars(r))
        case o:
          keep(o, empty_jars(r))

# ---- A print at work ----

# plant and state: as GenBlocks.Live. got: what each outlet gave in the last tick, a number for each item.
type Live is Data:
  Live{draws: +List<+List<Nat>>, plant: G.Plant, state: G.State, got: +List<+List<Nat>>}

def looked(l: Shelf, ds: +List<+List<Nat>>, m: G.Plant, order: +List<Nat>, levels: +List<Nat>, clock: Nat, fault: Bool) -> Live:
  match l:
    case Shelf{got, cells}:
      Live{ds, m, G.State{cells, order, levels, clock, True{}, fault}, got}

def close(p: G.Pour, ds: +List<+List<Nat>>, m: G.Plant, clock: Nat, fault: Bool) -> Live:
  match p:
    case G.Pour{levels, G.Work{cells, done, todo, sold, wrong, lost}}:
      looked(empty_jars(cells), ds, m, List.reverse.go(&2, Nat, done, todo), levels, clock, fault || (lost || wrong))

def ran(+items: +List<Maybe<&2, Nat>>, +parts: +List<G.Part>, +t: B.Tick, p: G.Pour) -> G.Pour:
  match p:
    case G.Pour{levels, w}:
      G.Pour{levels, run(Nat.mul(4n, List.length(&2, G.Part, parts)), items, parts, t, w)}

# As GenBlocks.tick, with these items for the crafts that end.
def turn(+items: +List<Maybe<&2, Nat>>, x: Live) -> Live:
  match x:
    case Live{ds, G.Plant{+parts, +feeds, +gauge}, s, old}:
      match s:
        case G.State{cells, order, +levels, clock, warm, fault}:
          +now = B.later(clock)
          +t = B.tick_of(now, warm)
          close(ran(items, parts, t, G.pour(feeds, parts, t, levels,
            G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})), ds, G.Plant{parts, feeds, gauge}, now, fault)

def draws_in(x: Live) -> +List<+List<Nat>>:
  match x:
    case Live{ds, m, s, got}:
      ds

# A tick with these numbers.
def step(+rolls: +List<Nat>, +x: Live) -> Live:
  turn(dealt(draws_in(x), rolls), x)

def jarred(m: G.Plant, s: G.State, ds: +List<+List<Nat>>, +kinds: Nat) -> Live:
  match m s:
    case G.Plant{+parts, feeds, gauge} G.State{cells, order, levels, clock, warm, fault}:
      Live{ds, G.Plant{jar_parts(parts), feeds, gauge}, G.State{jar_cells(parts, cells, kinds), order, levels, clock, warm, fault}, Nil{}}

def open(x: G.Live, ds: +List<+List<Nat>>, +kinds: Nat) -> Live:
  match x:
    case G.Live{m, s}:
      jarred(m, s, ds, kinds)

# The start of a print.
def init(+ms: +List<Mix>, +j: G.Job) -> Live:
  open(G.init(j), draws_of(G.places_of(G.site(G.design_of(j))), ms), G.kinds_of(G.recipe_of(j)))
