import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G

# The power links that stand after a blueprint is pasted (Mindustry v160.9), for
# every recipe and for small and large nodes: PasteGame of claude/bend2-paste
# (99a01bc) for GenBlocks.
#
# Buildings are finished one after another. Each does this when it is finished
# (ConstructBlock.constructed, then Building.placed, BuildingComp.java 1361-1371):
#
# - A node applies the links of the file, as far as their targets stand by then
#   (PowerNode.java 97-109). If it has no link after that, it links itself, to one
#   building of every power graph in range that it isn't part of yet, nodes first
#   and near ones first, as long as it has a slot (221-274 and 400-410).
# - A building that uses power is linked from one node of every graph in range that
#   it isn't part of, if that node has a slot (278-329).
#
# Neither links to a building that touches, and no other link is ever removed.
#
# A player's paste queues the nodes last (schematicPriority -10, line 50) and all
# else in the file's order: `queued`. Plans that lack items are put back, so any
# other order can happen too. `ties` is the order in which buildings that are equally
# near are looked at; the game leaves it to its quadtree. `seen` is the largest range
# of all kinds of nodes built since the game was started (maxRange, line 393): 6 with
# small nodes only, 15 after a large one, more after a surge tower.
#
# Not here: insulators (plastanium walls), diodes, and what gives power itself.
#
# explore/recipe/paste/links.mjs compares `links_made` with the game.

# A site that isn't finished: as large, but without power.
def site(s: Nat) -> G.Block:
  G.Factory{G.Maker{0n, s, 0n, False{}, 0n, 0, 0, 0n, 0n, Nil{}, 0n, 0n}}

def ghost(yes: Bool, t: G.Tile) -> G.Tile:
  match yes t:
    case True{} u:
      u
    case False{} G.Tile{b, x, y, rot, item, to, links}:
      G.Tile{site(G.size(b)), x, y, rot, None{}, None{}, Nil{}}

# What stands when those in done are finished. k: the number of the first of ps.
def here(ps: +List<G.Tile>, +k: Nat, +done: +List<Nat>) -> +List<G.Tile>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      ghost(B.has_nat(done, k), t) <> here(r, 1n+k, done)

def only(ps: +List<G.Tile>, +k: Nat, +a: Nat) -> +List<Bool>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      Nat.is_eq(k, a) <> only(r, 1n+k, a)

# a and b are in one power graph.
def joined(+ps: +List<G.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat) -> Bool:
  B.bool_at(G.spread(G.members(ps), ps, rs, only(ps, 0n, a)), b)

def at(ps: +List<G.Tile>, k: Nat) -> G.Tile:
  match ps k:
    case Nil{} _:
      G.Tile{G.Void{}, 0n, 0n, Game.East{}, None{}, None{}, Nil{}}
    case Con{t, r} 0n:
      t
    case Con{t, r} 1n+j:
      at(r, j)

def is_node_tile(t: G.Tile) -> Bool:
  G.is_node(G.block_of(t))

# A node's links are counted; other buildings take any number.
def free(+t: G.Tile, +rs: +List<B.Row>, +k: Nat) -> Bool:
  Bool.not(is_node_tile(t)) || Nat.is_lt(B.rlen(B.row_at(rs, k)), G.slots(G.block_of(t)))

# The tile a building is placed on: the middle, or left and below it.
def base(b: G.Block, x: Nat) -> Nat:
  Nat.add(G.middle(G.size(b)), x)

# From b - r to b + r in the middle of tiles; the other covers s tiles from u.
def crosses(+b: Nat, +r: Nat, +u: Nat, +s: Nat) -> Bool:
  Nat.is_le(u, Nat.add(b, r)) && Nat.is_lt(b, Nat.add(u, Nat.add(s, r)))

# Both searches look in a square around the tile that p is placed on (line 253 and
# 309) before they measure.
def in_square(p: G.Tile, +r: Nat, q: G.Tile) -> Bool:
  match p q:
    case G.Tile{+b, x, y, rot, item, to, links} G.Tile{+c, u, v, ro, i, t, l}:
      crosses(base(b, x), r, u, G.size(c)) && crosses(base(b, y), r, v, G.size(c))

# In tiles: PowerNode.laserRange of a node (Blocks.java).
def range_of(b: G.Block) -> Nat:
  match b:
    case G.Large{}:
      15n
    case o:
      6n

# The range is the node's; of two nodes, that of the one just finished.
def reach_from(node: Bool, +seen: Nat, +p: G.Tile, +q: G.Tile) -> Bool:
  match node:
    case True{}:
      in_square(p, range_of(G.block_of(p)), q) && G.laser(p, q)
    case False{}:
      is_node_tile(q) && (in_square(p, seen, q) && G.laser(q, p))

# Whether k, just finished, gets a link with j by itself.
def links_to(+seen: Nat, +ps: +List<G.Tile>, +rs: +List<B.Row>, +k: Nat, +p: G.Tile, +j: Nat, +q: G.Tile) -> Bool:
  G.has_power(G.block_of(q)) && (Bool.not(Nat.is_eq(k, j)) && (reach_from(is_node_tile(p), seen, p, q) &&
    (Bool.not(B.is_side(G.touching(p, q))) && (free(p, rs, k) && (free(q, rs, j) && Bool.not(joined(ps, rs, j, k)))))))

def link_if(yes: Bool, +rs: +List<B.Row>, +k: Nat, +j: Nat) -> +List<B.Row>:
  match yes:
    case True{}:
      B.link(rs, k, j)
    case False{}:
      rs

def auto(js: +List<Nat>, +seen: Nat, +ps: +List<G.Tile>, +rs: +List<B.Row>, +k: Nat, +p: G.Tile) -> +List<B.Row>:
  match js:
    case Nil{}:
      rs
    case Con{+j, rest}:
      auto(rest, seen, ps, link_if(links_to(seen, ps, rs, k, p, j, at(ps, j)), rs, k, j), k, p)

# ---- Nodes first, near ones first ----

# Between the middles, in half tiles, squared.
def far(p: G.Tile, q: G.Tile) -> Nat:
  match p q:
    case G.Tile{+b, x, y, rot, item, to, links} G.Tile{+c, u, v, r, i, t, l}:
      Nat.add(B.square(B.dist(Nat.add(Nat.mul(2n, x), G.size(b)), Nat.add(Nat.mul(2n, u), G.size(c)))),
        B.square(B.dist(Nat.add(Nat.mul(2n, y), G.size(b)), Nat.add(Nat.mul(2n, v), G.size(c)))))

def sooner(+p: G.Tile, +a: G.Tile, +b: G.Tile) -> Bool:
  (is_node_tile(a) && Bool.not(is_node_tile(b))) ||
    (Bool.not(Bool.xor(is_node_tile(a), is_node_tile(b))) && Nat.is_lt(far(p, a), far(p, b)))

def insert_if(yes: Bool, j: Nat, i: Nat, rest: +List<Nat>, more: Unit -> +List<Nat>) -> +List<Nat>:
  match yes:
    case True{}:
      j <> (i <> rest)
    case False{}:
      i <> more(Unit{})

# j comes before what is not sooner than it.
def insert(+j: Nat, js: +List<Nat>, +ps: +List<G.Tile>, +p: G.Tile) -> +List<Nat>:
  match js:
    case Nil{}:
      [j]
    case Con{+i, +rest}:
      insert_if(Bool.not(sooner(p, at(ps, i), at(ps, j))), j, i, rest, u => insert(j, rest, ps, p))

def by_distance(js: +List<Nat>, +ps: +List<G.Tile>, +p: G.Tile) -> +List<Nat>:
  match js:
    case Nil{}:
      Nil{}
    case Con{j, rest}:
      insert(j, by_distance(rest, ps, p), ps, p)

# ---- One building after another ----

def linkless(row: +List<Nat>) -> Bool:
  match row:
    case Nil{}:
      True{}
    case Con{j, r}:
      False{}

def auto_if(yes: Bool, +ties: +List<Nat>, +seen: Nat, +ps: +List<G.Tile>, +rs: +List<B.Row>, +k: Nat, +p: G.Tile) -> +List<B.Row>:
  match yes:
    case True{}:
      auto(by_distance(ties, ps, p), seen, ps, rs, k, p)
    case False{}:
      rs

# A node applied its links; it looks for others only if none holds.
def after_config(+ties: +List<Nat>, +seen: Nat, +ps: +List<G.Tile>, +rs: +List<B.Row>, +k: Nat, +p: G.Tile) -> +List<B.Row>:
  auto_if(linkless(B.row_at(rs, k)), ties, seen, ps, rs, k, p)

# ks: the links of the file, if k is a node.
def finish_one(ks: Maybe<&2, +List<Game.Link>>, +ties: +List<Nat>, +seen: Nat, +ps: +List<G.Tile>, +rs: +List<B.Row>, +k: Nat, +p: G.Tile) -> +List<B.Row>:
  match ks:
    case Some{links}:
      after_config(ties, seen, ps, G.node_links(links, ps, rs, k, p), k, p)
    case None{}:
      auto_if(G.uses_power(G.block_of(p)), ties, seen, ps, rs, k, p)

# order: those still to be finished; done: those finished; rs: the links so far.
def build(order: +List<Nat>, +ties: +List<Nat>, +seen: Nat, +ps: +List<G.Tile>, +done: +List<Nat>, +rs: +List<B.Row>) -> +List<B.Row>:
  match order:
    case Nil{}:
      rs
    case Con{+k, rest}:
      +now = {k <> done : +List<Nat>}
      build(rest, ties, seen, ps, now, finish_one(G.node_of(at(ps, k)), ties, seen, here(ps, 0n, now), rs, k, at(ps, k)))

# The links between ps, finished in this order.
def links_made(+order: +List<Nat>, +ties: +List<Nat>, +seen: Nat, +ps: +List<G.Tile>) -> +List<B.Row>:
  build(order, ties, seen, ps, Nil{}, G.no_rows(ps))

# ---- The order a paste is queued in ----

def those(ps: +List<G.Tile>, +k: Nat, +nodes: Bool) -> +List<Nat>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      B.cons_nat(Bool.not(Bool.xor(is_node_tile(t), nodes)), k, those(r, 1n+k, nodes))

def queued(+ps: +List<G.Tile>) -> +List<Nat>:
  List.append(&2, Nat, those(ps, 0n, False{}), those(ps, 0n, True{}))
