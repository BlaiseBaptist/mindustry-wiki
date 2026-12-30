import Base
import ./BlockPlace.bend as Pl
import ./Blocks.bend as B
import ./Game.bend as Game

# The power links that stand after a blueprint is pasted (Mindustry v160.9).
#
# Buildings are finished one after another. Each does this when it is finished
# (ConstructBlock.constructed, then Building.placed):
#
# - A node applies the links of the file, as far as their targets stand by then
#   (PowerNode.config). If it has no link after that, it links itself, to one
#   building of every power graph in range that it isn't part of yet, nodes
#   first and near ones first, at most 10 (PowerNode.getPotentialLinks).
# - A building that uses power is linked from one node of every graph in range
#   that it isn't part of, if that node has a link free (PowerNode.getNodeLinks).
#
# Neither links to a building that touches, and no link is ever removed.
#
# A player's paste queues the nodes last (schematicPriority -10) and everything
# else in the file's order: `queued`. Plans that lack items are put back, so any
# other order can happen too. `ties` is the order in which buildings that are
# equally near are looked at; the game leaves it to its quadtree.
#
# explore/paste compares `links_made` with the game.

def ghost(yes: Bool, t: B.Tile) -> B.Tile:
  match yes:
    case True{}:
      t
    case False{}:
      match t:
        case B.Tile{b, x, y, rot, item, to, links}:
          B.Tile{B.Void{}, x, y, rot, None{}, None{}, Nil{}}

# What stands while only some are built; the others are blocks without power.
def so_far(ps: +List<B.Tile>, there: +List<Bool>) -> +List<B.Tile>:
  match ps there:
    case Con{t, r} Con{yes, s}:
      ghost(yes, t) <> so_far(r, s)
    case _ _:
      Nil{}

def finished(there: +List<Bool>, k: Nat) -> +List<Bool>:
  match there:
    case Nil{}:
      Nil{}
    case Con{b, r}:
      match k:
        case 0n:
          True{} <> r
        case 1n+j:
          b <> finished(r, j)

def none_there(ps: +List<B.Tile>) -> +List<Bool>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      False{} <> none_there(r)

def only(ps: +List<B.Tile>, +k: Nat, +a: Nat) -> +List<Bool>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      Nat.is_eq(k, a) <> only(r, 1n+k, a)

# a and b are in one power graph.
def joined(+ps: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +b: Nat) -> Bool:
  B.bool_at(B.spread(B.members(ps), ps, rs, only(ps, 0n, a)), b)

def tile_or(t: Maybe<&2, B.Tile>) -> B.Tile:
  match t:
    case None{}:
      B.Tile{B.Void{}, 0n, 0n, Game.East{}, None{}, None{}, Nil{}}
    case Some{x}:
      x

def at(ps: +List<B.Tile>, k: Nat) -> B.Tile:
  tile_or(List.get(&2, B.Tile, ps, k))

def is_node_tile(t: B.Tile) -> Bool:
  B.is_node(B.block_of(t))

# A node's links are counted; a smelter takes any number.
def free(t: B.Tile, +rs: +List<B.Row>, +k: Nat) -> Bool:
  Bool.or(Bool.not(is_node_tile(t)), Nat.is_lt(B.rlen(B.row_at(rs, k)), 10n))

# The range is the node's; of two nodes, that of the one just finished.
# The tile a building is placed on: the middle of a 3x3 block, else the lower left.
def base(b: B.Block, x: Nat) -> Nat:
  match b:
    case B.Driver{}:
      1n+x
    case o:
      x

# getNodeLinks looks for nodes only in a box of 6 tiles around that tile (more
# once a larger kind of node was seen), so a node may reach a 2x2 block that
# doesn't find it.
def in_box(p: B.Tile, q: B.Tile) -> Bool:
  match p q:
    case B.Tile{+b, x, y, rot, item, to, links} B.Tile{c, u, v, r, i, t, l}:
      Bool.and(Nat.is_le(B.dist(base(b, x), u), 6n), Nat.is_le(B.dist(base(b, y), v), 6n))

def reach_from(node: Bool, +p: B.Tile, +q: B.Tile) -> Bool:
  match node:
    case True{}:
      B.laser(p, q)
    case False{}:
      Bool.and(is_node_tile(q), Bool.and(in_box(p, q), B.laser(q, p)))

def reaches(+p: B.Tile, +q: B.Tile) -> Bool:
  reach_from(is_node_tile(p), p, q)

# Whether k, just finished, gets a link with j by itself.
def links_to(+ps: +List<B.Tile>, +rs: +List<B.Row>, +k: Nat, +p: B.Tile, +j: Nat, +q: B.Tile) -> Bool:
  Bool.and(Bool.not(Nat.is_eq(k, j)), Bool.and(B.has_power(B.block_of(q)), Bool.and(reaches(p, q),
    Bool.and(Bool.not(B.is_side(B.touching(p, q))), Bool.and(free(p, rs, k), Bool.and(free(q, rs, j),
      Bool.not(joined(ps, rs, k, j))))))))

def link_if(yes: Bool, +rs: +List<B.Row>, +k: Nat, +j: Nat) -> +List<B.Row>:
  match yes:
    case True{}:
      B.link(rs, k, j)
    case False{}:
      rs

def auto(js: +List<Nat>, +ps: +List<B.Tile>, +rs: +List<B.Row>, +k: Nat, +p: B.Tile) -> +List<B.Row>:
  match js:
    case Nil{}:
      rs
    case Con{+j, rest}:
      auto(rest, ps, link_if(links_to(ps, rs, k, p, j, at(ps, j)), rs, k, j), k, p)

# ---- Nodes first, near ones first ----

# Between the middles, in half tiles, squared.
def far(p: B.Tile, q: B.Tile) -> Nat:
  match p q:
    case B.Tile{+b, x, y, rot, item, to, links} B.Tile{+c, u, v, r, i, t, l}:
      Nat.add(B.square(B.dist(Nat.add(Nat.mul(2n, x), B.size(b)), Nat.add(Nat.mul(2n, u), B.size(c)))),
        B.square(B.dist(Nat.add(Nat.mul(2n, y), B.size(b)), Nat.add(Nat.mul(2n, v), B.size(c)))))

def sooner(+p: B.Tile, +a: B.Tile, +b: B.Tile) -> Bool:
  Bool.or(Bool.and(is_node_tile(a), Bool.not(is_node_tile(b))),
    Bool.and(Bool.not(Bool.xor(is_node_tile(a), is_node_tile(b))), Nat.is_lt(far(p, a), far(p, b))))

def insert_if(yes: Bool, j: Nat, i: Nat, rest: +List<Nat>, more: Unit -> +List<Nat>) -> +List<Nat>:
  match yes:
    case True{}:
      j <> (i <> rest)
    case False{}:
      i <> more(Unit{})

# j comes before what is not sooner than it.
def insert(+j: Nat, js: +List<Nat>, +ps: +List<B.Tile>, +p: B.Tile) -> +List<Nat>:
  match js:
    case Nil{}:
      [j]
    case Con{+i, +rest}:
      insert_if(Bool.not(sooner(p, at(ps, i), at(ps, j))), j, i, rest, u => insert(j, rest, ps, p))

def by_distance(js: +List<Nat>, +ps: +List<B.Tile>, +p: B.Tile) -> +List<Nat>:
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

def auto_if(yes: Bool, +ties: +List<Nat>, +ps: +List<B.Tile>, +rs: +List<B.Row>, +k: Nat, +p: B.Tile) -> +List<B.Row>:
  match yes:
    case True{}:
      auto(by_distance(ties, ps, p), ps, rs, k, p)
    case False{}:
      rs

# A node applied its links; it looks for others only if none holds.
def after_config(+ties: +List<Nat>, +ps: +List<B.Tile>, +rs: +List<B.Row>, +k: Nat, +p: B.Tile) -> +List<B.Row>:
  auto_if(linkless(B.row_at(rs, k)), ties, ps, rs, k, p)

def finish_one(ks: Maybe<&2, +List<Game.Link>>, +ties: +List<Nat>, +ps: +List<B.Tile>, +rs: +List<B.Row>, +k: Nat, +p: B.Tile) ->
    +List<B.Row>:
  match ks:
    case Some{links}:
      after_config(ties, ps, B.node_links(links, ps, rs, k, p), k, p)
    case None{}:
      auto_if(B.uses_power(B.block_of(p)), ties, ps, rs, k, p)

def build(order: +List<Nat>, +ties: +List<Nat>, +ps: +List<B.Tile>, +there: +List<Bool>, +rs: +List<B.Row>) -> +List<B.Row>:
  match order:
    case Nil{}:
      rs
    case Con{+k, rest}:
      +now = finished(there, k)
      build(rest, ties, ps, now, finish_one(B.node_of(at(ps, k)), ties, so_far(ps, now), rs, k, at(ps, k)))

# The links between ps, built in this order.
def links_made(+order: +List<Nat>, +ties: +List<Nat>, +ps: +List<B.Tile>) -> +List<B.Row>:
  build(order, ties, ps, none_there(ps), B.no_rows(ps))

# ---- The order a paste is queued in ----

def those(ps: +List<B.Tile>, +k: Nat, +nodes: Bool) -> +List<Nat>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      B.cons_nat(Bool.not(Bool.xor(is_node_tile(t), nodes)), k, those(r, 1n+k, nodes))

def queued(+ps: +List<B.Tile>) -> +List<Nat>:
  List.append(&2, Nat, those(ps, 0n, False{}), those(ps, 0n, True{}))

# ---- What stands, written as a design again ----

def own_place(t: B.Tile) -> Game.Link:
  match t:
    case B.Tile{B.Driver{}, x, y, rot, item, to, links}:
      Game.Link{1n+x, 1n+y}
    case B.Tile{b, x, y, rot, item, to, links}:
      Game.Link{x, y}

def places_of(js: +List<Nat>, +ps: +List<B.Tile>) -> +List<Game.Link>:
  match js:
    case Nil{}:
      Nil{}
    case Con{j, r}:
      own_place(at(ps, j)) <> places_of(r, ps)

def with_links(t: B.Tile, links: +List<Game.Link>) -> B.Tile:
  match t:
    case B.Tile{B.Node{}, x, y, rot, item, to, old}:
      B.Tile{B.Node{}, x, y, rot, item, to, links}
    case B.Tile{b, x, y, rot, item, to, old}:
      B.Tile{b, x, y, rot, item, to, old}

# Every node holds all its links, as PowerNodeBuild.config saves them.
def rewired(ts: +List<B.Tile>, +k: Nat, +ps: +List<B.Tile>, +rs: +List<B.Row>) -> +List<B.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      with_links(t, places_of(B.row_at(rs, k), ps)) <> rewired(r, 1n+k, ps, rs)

def relinked(+order: +List<Nat>, +ties: +List<Nat>, +ts: +List<B.Tile>) -> +List<B.Tile>:
  rewired(ts, 0n, ts, links_made(order, ties, ts))

# What a player gets from the file l, power links included.
def stands(+order: +List<Nat>, +ties: +List<Nat>, l: B.Layout) -> B.Layout:
  match l:
    case B.Layout{w, h, ts}:
      B.Layout{w, h, relinked(order, ties, Pl.settled(Pl.survivors(ts)))}
