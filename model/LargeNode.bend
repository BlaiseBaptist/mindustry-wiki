import Base
import ./AnySupply.bend as S
import ./Blocks.bend as B
import ./Final.bend as F
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Place.bend as Pl
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Rule.bend as Rule
import ./RuleTop.bend as Top
import ./SharedSize.bend as S2
import ./Timing.bend as T

# The official law (Rule.works) for designs that may also have large power
# nodes and surge towers. Blocks and Law know one node, the small one; here the
# old law stands unchanged and this one stands beside it.
#
# Both blocks are 2x2 and hold no items, so for the items they are four walls.
# A design with one is written as a Wide: the old kind of design, in which the
# block is drawn as four Node tiles without links of their own, and a list that
# says which 2x2 squares are one block, of what kind, and what it links to. Then
# the box, the ports and the movement of items are read by the old functions, and
# only the power is new (`power_of`). The rules are in model/NODES.md.
#
#   lasers     a large node reaches less than 15 tiles from its own middle to the
#              nearest edge of the target, a surge tower less than 40, a small
#              node less than 6. Two of them are linked if either reaches.
#   links      at most 15, 2 and 10.
#   touch      a node shares power with what it touches. The four Node tiles
#              touch each other, so Blocks.near_power needs no change.
#
# `works_none`, `none_works`: with an empty list this law is Rule.works, both ways.

type Make is Data:
  Large{}
  Tower{}

# x, y: the lower left tile, as in the layout. links: tiles, as in the layout.
type Big is Data:
  Big{x: Nat, y: Nat, kind: Make, links: +List<Game.Link>}

type Wide is Data:
  Wide{bigs: +List<Big>, design: B.Design}

def design_in(w: Wide) -> B.Design:
  match w:
    case Wide{bigs, d}:
      d

# ---- Which tiles are one block ----

def none_left(s: Maybe<&2, B.Tile>) -> Bool:
  match s:
    case Some{B.Tile{B.Node{}, x, y, rot, item, to, Nil{}}}:
      True{}
    case o:
      False{}

def tile_there(s: Maybe<&2, B.Spot>) -> Maybe<&2, B.Tile>:
  match s:
    case None{}:
      None{}
    case Some{B.Spot{k, t}}:
      Some{t}

# A Node tile stands here.
def node_here(+tiles: +List<B.Tile>, +x: Nat, +y: Nat) -> Bool:
  S2.on_k(tiles, True{}, x, y)

# A Node tile without links of its own.
def bare_here(+tiles: +List<B.Tile>, +x: Nat, +y: Nat) -> Bool:
  none_left(tile_there(B.find(tiles, 0n, x, y)))

def square_ok(+tiles: +List<B.Tile>, b: Big) -> Bool:
  match b:
    case Big{+x, +y, kind, links}:
      (node_here(tiles, x, y) && (node_here(tiles, 1n+x, y) && (node_here(tiles, x, 1n+y) && node_here(tiles, 1n+x, 1n+y)))) &&
        (bare_here(tiles, x, y) && (bare_here(tiles, 1n+x, y) && (bare_here(tiles, x, 1n+y) && bare_here(tiles, 1n+x, 1n+y))))

def overlap(b: Big, c: Big) -> Bool:
  match b c:
    case Big{x, y, k, l} Big{u, v, j, m}:
      S2.crossing(S2.Cell{x, y}, S2.Cell{u, v})

def clear_of(bs: +List<Big>, +c: Big) -> Bool:
  match bs:
    case Nil{}:
      True{}
    case Con{b, r}:
      Bool.not(overlap(b, c)) && clear_of(r, c)

def squares_ok(bs: +List<Big>, +tiles: +List<B.Tile>) -> Bool:
  match bs:
    case Nil{}:
      True{}
    case Con{+b, +r}:
      square_ok(tiles, b) && (clear_of(r, b) && squares_ok(r, tiles))

# ---- Power ----

# On the site everything stands 4 tiles further right and up (Blocks.shift).
def holds_spot(b: Big, +x: Nat, +y: Nat) -> Bool:
  match b:
    case Big{u, v, kind, links}:
      M.inside(x, 4n+u, 2n) && M.inside(y, 4n+v, 2n)

def pick_big(yes: Bool, b: Big, rest: Maybe<&2, Big>) -> Maybe<&2, Big>:
  match yes:
    case True{}:
      Some{b}
    case False{}:
      rest

def big_at(bs: +List<Big>, +x: Nat, +y: Nat) -> Maybe<&2, Big>:
  match bs:
    case Nil{}:
      None{}
    case Con{+b, r}:
      pick_big(holds_spot(b, x, y), b, big_at(r, x, y))

# The block a tile of the site belongs to.
def big_of(+bs: +List<Big>, t: B.Tile) -> Maybe<&2, Big>:
  match t:
    case B.Tile{B.Node{}, x, y, rot, item, to, links}:
      big_at(bs, x, y)
    case o:
      None{}

def spot_index(s: Maybe<&2, B.Spot>, k: Nat) -> Nat:
  match s:
    case None{}:
      k
    case Some{B.Spot{j, t}}:
      j

# A large block has the links of its lower left tile: the index of that tile.
def lead(m: Maybe<&2, Big>, +places: +List<B.Tile>, k: Nat) -> Nat:
  match m:
    case None{}:
      k
    case Some{Big{x, y, kind, links}}:
      spot_index(B.find(places, 0n, 4n+x, 4n+y), k)

def cap(m: Maybe<&2, Big>) -> Nat:
  match m:
    case None{}:
      10n
    case Some{Big{x, y, Large{}, links}}:
      15n
    case Some{Big{x, y, Tower{}, links}}:
      2n

# The square of the range, in half tiles.
def range_of(m: Maybe<&2, Big>) -> Nat:
  match m:
    case None{}:
      144n
    case Some{Big{x, y, Large{}, links}}:
      900n
    case Some{Big{x, y, Tower{}, links}}:
      6400n

type Body is Data:
  Body{x: Nat, y: Nat, size: Nat}

# The square a tile of the site, or the block it belongs to, covers.
def body_of(m: Maybe<&2, Big>, t: B.Tile) -> Body:
  match m t:
    case None{} B.Tile{b, x, y, rot, item, to, links}:
      Body{x, y, B.size(b)}
    case Some{Big{x, y, kind, links}} t:
      Body{4n+x, 4n+y, 2n}

# PowerNode.overlaps, as Blocks.laser: from the middle of p to the nearest edge of q.
def beam(p: Body, q: Body, r: Nat) -> Bool:
  match p q:
    case Body{x, y, +n} Body{u, v, +m}:
      Nat.is_lt(Nat.add(B.square(B.gap(Nat.add(Nat.mul(2n, x), n), u, m)), B.square(B.gap(Nat.add(Nat.mul(2n, y), n), v, m))), r)

def tile_or(m: Maybe<&2, B.Tile>, t: B.Tile) -> B.Tile:
  match m:
    case None{}:
      t
    case Some{u}:
      u

# As Blocks.relink. a: the index the node's links are kept at, p: its block.
def relink(hit: Maybe<&2, B.Spot>, +bs: +List<Big>, +places: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +pm: Maybe<&2, Big>, +pa: B.Tile, +tx: Nat, +ty: Nat) -> +List<B.Row>:
  match hit:
    case None{}:
      rs
    case Some{B.Spot{+k, +q}}:
      +qm = big_of(bs, q)
      +b = lead(qm, places, k)
      +node = B.is_node(B.block_of(q))
      B.toggle_go(B.own_tile(tile_or(List.get(&2, B.Tile, places, b), q), tx, ty) && B.has_nat(B.row_at(rs, a), b),
        Bool.not(Nat.is_eq(a, b)) && (B.has_power(B.block_of(q)) &&
          ((beam(body_of(pm, pa), body_of(qm, q), range_of(pm)) || (node && beam(body_of(qm, q), body_of(pm, pa), range_of(qm)))) &&
          ((Bool.not(node) || (Nat.is_lt(B.rlen(B.row_at(rs, b)), cap(qm)) || B.has_nat(B.row_at(rs, b), a))) &&
          Nat.is_lt(B.rlen(B.row_at(rs, a)), cap(pm))))),
        rs, a, b)

def node_links(ks: +List<Game.Link>, +bs: +List<Big>, +places: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +pm: Maybe<&2, Big>, +pa: B.Tile) -> +List<B.Row>:
  match ks:
    case Nil{}:
      rs
    case Con{Game.Link{+tx, +ty}, rest}:
      node_links(rest, bs, places, relink(B.find(places, 0n, tx, ty), bs, places, rs, a, pm, pa, tx, ty), a, pm, pa)

def own_links(m: Maybe<&2, Big>, first: Bool, t: B.Tile) -> Maybe<&2, +List<Game.Link>>:
  match m first:
    case None{} first:
      B.node_of(t)
    case Some{Big{x, y, kind, links}} True{}:
      Some{B.shift_links(links)}
    case Some{b} False{}:
      None{}

def wire_one(ks: Maybe<&2, +List<Game.Link>>, +bs: +List<Big>, +places: +List<B.Tile>, +rs: +List<B.Row>, +k: Nat, +m: Maybe<&2, Big>, +t: B.Tile) -> +List<B.Row>:
  match ks:
    case None{}:
      rs
    case Some{links}:
      node_links(links, bs, places, B.clear(B.row_at(rs, k), rs, k), k, m, t)

# The nodes' configurations in placement order; a large block's comes at its lower left tile.
def wire(ps: +List<B.Tile>, +bs: +List<Big>, +k: Nat, +places: +List<B.Tile>, +rs: +List<B.Row>) -> +List<B.Row>:
  match ps:
    case Nil{}:
      rs
    case Con{+t, rest}:
      +m = big_of(bs, t)
      wire(rest, bs, 1n+k, places, wire_one(own_links(m, Nat.is_eq(lead(m, places, k), k), t), bs, places, rs, k, m, t))

def lead_at(m: Maybe<&2, B.Tile>, +bs: +List<Big>, +places: +List<B.Tile>, k: Nat) -> Nat:
  match m:
    case None{}:
      k
    case Some{t}:
      lead(big_of(bs, t), places, k)

# The nodes the grid links to, as indices that hold links.
def leads_of(ks: +List<Nat>, +bs: +List<Big>, +places: +List<B.Tile>) -> +List<Nat>:
  match ks:
    case Nil{}:
      Nil{}
    case Con{+k, r}:
      lead_at(List.get(&2, B.Tile, places, k), bs, places, k) <> leads_of(r, bs, places)

# As Blocks.lit_first: the grid's link needs a free slot.
def lit_first(ps: +List<B.Tile>, +bs: +List<Big>, +k: Nat, +nodes: +List<Nat>, +own: +List<Nat>, +rs: +List<B.Row>) -> +List<Bool>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{t, rest}:
      ((B.has_nat(nodes, k) && Nat.is_lt(B.rlen(B.row_at(rs, k)), cap(big_of(bs, t)))) || B.has_nat(own, k)) <>
        lit_first(rest, bs, 1n+k, nodes, own, rs)

# Which tiles have power.
def power_of(bigs: +List<Big>, +places: +List<B.Tile>, nodes: +List<Nat>, own: +List<Nat>) -> +List<Bool>:
  match bigs:
    case Nil{}:
      B.power(places, nodes, own)
    case Con{b, r}:
      +bs = {b <> r : +List<Big>}
      +rs = wire(places, bs, 0n, places, B.no_rows(places))
      B.spread(B.members(places), places, rs, lit_first(places, bs, 0n, leads_of(nodes, bs, places), own, rs))

# ---- The machine ----

# Blocks.plant_of with power_of in the place of power.
def plant_of(+bs: +List<Big>, s: B.Site, t: M.Timing, l: B.Luck) -> B.Plant:
  match s l:
    case B.Site{+places, feeds, nodes, own} B.Luck{+orders, used}:
      B.Plant{B.trays(B.has_tray(places), B.parts(places, 0n, places, t, power_of(bs, places, nodes, own), orders), places, orders), feeds}

# Blocks.init with that plant.
def init(+bs: +List<Big>, +d: B.Design, t: M.Timing, +l: B.Luck) -> B.Live:
  B.Live{plant_of(bs, B.site(d), t, l), B.start(B.site(d), l, Bool.not(B.placed(d)) || B.dock_short(B.site(d), l))}

# ---- The law ----

def tiles_in(d: B.Design) -> +List<B.Tile>:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, outs, grid}:
      tiles

# AnySupply.holds for the order of the file.
def holds(+bs: +List<Big>, +q: Rate.Request, +n: Nat, +d: B.Design, +gs: +List<Rate.Rate>, +l: B.Luck) -> Type:
  S.sure_from(~B.silicon, Rate.per_tick(T.wanted_of(q)), n, gs, init(bs, d, M.Nominal{}, l)) &
    S.sure_from(~(x => T.work_on(~B.Live, ~B.step, ~L.dial, x)), Rate.per_tick(T.labour(T.wanted_of(q))), n, gs, init(bs, d, M.Float{}, l))

# AnySupply.keeps_any, word for word.
def keeps_any(+bs: +List<Big>, +q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  @rs:+List<Rate.Rate> -> @gs:+List<Rate.Rate> ->
    M.Yes(L.offers(d, rs, M.split(q, Nat.sub(n, 1n)))) -> M.Yes(L.offers(d, gs, M.split(q, Nat.sub(n, 1n)))) ->
    M.Yes(S.suits(L.inlets(L.supplied(d, rs)), L.inlets(L.supplied(d, gs)))) -> @l:B.Luck ->
      holds(bs, q, n, L.supplied(d, rs), S.asked(L.supplied(d, gs)), l)

def works_in(+bs: +List<Big>, +q: Rate.Request, +d: B.Design, +n: Nat) -> Type:
  M.Yes(squares_ok(bs, tiles_in(d))) & (M.Yes(L.legal(d, M.split(q, Nat.sub(n, 1n)))) & keeps_any(bs, q, d, n))

# Rule.works for a Wide.
def works(+q: Rate.Request, w: Wide, +n: Nat) -> Type:
  match w:
    case Wide{+bs, +d}:
      works_in(bs, q, d, n)

# ---- Without large blocks it is the old law ----

def plant_none(s: B.Site, +t: M.Timing, l: B.Luck) -> {plant_of(Nil{}, s, t, l) == B.plant_of(s, t, l) : B.Plant}:
  match s l:
    case B.Site{places, feeds, nodes, own} B.Luck{orders, used}:
      {==}

def init_none(+d: B.Design, +t: M.Timing, +l: B.Luck) -> {init(Nil{}, d, t, l) == L.start(L.Filed{}, B.Job{d, t, l}) : B.Live}:
  Equal.cong(B.Plant, B.Live, m => B.Live{m, B.start(B.site(d), l, Bool.not(B.placed(d)) || B.dock_short(B.site(d), l))},
    plant_of(Nil{}, B.site(d), t, l), B.plant_of(B.site(d), t, l), plant_none(B.site(d), t, l))

def holds_old(+q: Rate.Request, +n: Nat, +d: B.Design, +gs: +List<Rate.Rate>, +l: B.Luck, h: holds(Nil{}, q, n, d, gs, l)) -> S.holds(L.Filed{}, q, n, d, gs, l):
  (a, b) = h
  ((%init_none(d, M.Nominal{}, l) : S.sure_from(~B.silicon, Rate.per_tick(T.wanted_of(q)), n, gs, _) a),
    (%init_none(d, M.Float{}, l) : S.sure_from(~(x => T.work_on(~B.Live, ~B.step, ~L.dial, x)), Rate.per_tick(T.labour(T.wanted_of(q))), n, gs, _) b))

def old_holds(+q: Rate.Request, +n: Nat, +d: B.Design, +gs: +List<Rate.Rate>, +l: B.Luck, h: S.holds(L.Filed{}, q, n, d, gs, l)) -> holds(Nil{}, q, n, d, gs, l):
  (a, b) = h
  ((%Equal.sym(B.Live, init(Nil{}, d, M.Nominal{}, l), L.start(L.Filed{}, B.Job{d, M.Nominal{}, l}), init_none(d, M.Nominal{}, l)) :
      S.sure_from(~B.silicon, Rate.per_tick(T.wanted_of(q)), n, gs, _) a),
    (%Equal.sym(B.Live, init(Nil{}, d, M.Float{}, l), L.start(L.Filed{}, B.Job{d, M.Float{}, l}), init_none(d, M.Float{}, l)) :
      S.sure_from(~(x => T.work_on(~B.Live, ~B.step, ~L.dial, x)), Rate.per_tick(T.labour(T.wanted_of(q))), n, gs, _) b))

law works_none:
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for h: works(q, Wide{Nil{}, d}, n)
  Rule.works(q, d, n)

def works_none(q, d, n, h):
  (z, more) = h
  (ok, k) = more
  (ok, +rs => +gs => a => b => c => +l => holds_old(q, n, L.supplied(d, rs), S.asked(L.supplied(d, gs)), l, k(rs, gs, a, b, c, l)))

law none_works:
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for h: Rule.works(q, d, n)
  works(q, Wide{Nil{}, d}, n)

def none_works(q, d, n, h):
  (ok, k) = h
  ({==}, (ok, +rs => +gs => a => b => c => +l => old_holds(q, n, L.supplied(d, rs), S.asked(L.supplied(d, gs)), l, k(rs, gs, a, b, c, l))))

# ---- The best among all these designs ----

# No design with any nodes, in any number of copies, scores lower than p.
def Floor(+q: Rate.Request, +p: F.Plan) -> Type:
  @w:Wide -> @c:Nat -> M.Yes(Nat.is_lt(0n, c)) -> works(q, w, c) -> F.Beats(p, F.Plan{F.area(design_in(w)), c})

# As RuleNamed.Best: w in n copies serves q on a tiles each, and nothing beats that.
def Best(+q: Rate.Request, +w: Wide, +a: Nat, +n: Nat) -> Type:
  works(q, w, n) & ({F.area(design_in(w)) == a : Nat} & Floor(q, F.Plan{a, n}))
