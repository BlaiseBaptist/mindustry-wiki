import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/GenBare.bend as Ba
import ../../model/GenBlocks.bend as G
import ../../model/GenCopies.bend as C
import ../../model/GenCrowd.bend as Cr
import ../../model/GenLaw.bend as L
import ../../model/GenLinks.bend as K
import ../../model/GenLit.bend as Li
import ../../model/GenMore.bend as Mo
import ../../model/GenPaste.bend as Pa
import ../../model/GenRecipes.bend as Rs
import ../../model/GenRelink.bend as Re
import ../../model/GenShare.bend as Sh
import ../../model/GenUp.bend as U
import ../../model/GenWired.bend as W
import ../../model/KilnAny.bend as Any
import ../../model/KilnBest.bend as Best
import ../../model/Machine.bend as M
import ../../model/Rate.bend as R

# Which links a paste gives, when more links do harm and when they don't.
# explore/recipe/paste/harm.mjs does the crowded cases in the real game.

def tile(b: G.Block, x: Nat, y: Nat, links: +List<Game.Link>) -> G.Tile:
  G.Tile{b, x, y, Game.East{}, None{}, None{}, links}

def kiln(x: Nat, y: Nat) -> G.Tile:
  tile(G.Factory{Rs.kiln()}, x, y, [])

def no_ports(w: Nat, h: Nat, ts: +List<G.Tile>, gs: +List<Game.Link>) -> G.Design:
  Re.mk(w, h, ts, [], [], gs)

# The first n of these places, each with a phase conveyor.
def phases(n: Nat, at: +List<Game.Link>) -> +List<G.Tile>:
  match n at:
    case 1n+k Con{Game.Link{x, y}, r}:
      tile(G.Phase{}, x, y, []) <> phases(k, r)
    case _ _:
      Nil{}

def row(n: Nat, +x: Nat, +y: Nat) -> +List<Game.Link>:
  match n:
    case 0n:
      Nil{}
    case 1n+k:
      Game.Link{x, y} <> row(k, 1n+x, y)

def two_rows() -> +List<Game.Link>:
  List.append(&2, Game.Link, row(8n, 7n, 15n), row(8n, 7n, 17n))

# n users of power, numbered from 2, in range of the node of a print whose first two
# blocks are a kiln and that node. Is the kiln on in the end, if the grid has the node?
def up_to(n: Nat, +from: Nat) -> +List<Nat>:
  match n:
    case 0n:
      Nil{}
    case 1n+k:
      from <> up_to(k, 1n+from)

def crowd(node: G.Block, +n: Nat) -> +List<G.Tile>:
  kiln(10n, 9n) <> (tile(node, 10n, 12n, [Game.Link{10n, 9n}]) <> phases(n, two_rows()))

def kiln_on(+ps: +List<G.Tile>, order: +List<Nat>, +ties: +List<Nat>) -> Bool:
  B.bool_at(Cr.powered_by(ps, [False{}, True{}], K.links_made(order, ties, 15n, ps)), 0n)

def node_first(+node: G.Block, +n: Nat) -> Bool:
  kiln_on(crowd(node, n), 1n <> List.append(&2, Nat, up_to(n, 2n), [0n]), up_to(2n+n, 0n))

def node_last(+node: G.Block, +n: Nat) -> Bool:
  kiln_on(crowd(node, n), 0n <> List.append(&2, Nat, up_to(n, 2n), [1n]), up_to(2n+n, 0n))

# The file is fine: with the grid at the node, `pasted` holds for it if it works.
def fine_file() -> {Cr.paste_ok(no_ports(3n, 4n, [kiln(0n, 0n), tile(G.Node{}, 0n, 3n, [Game.Link{0n, 0n}])], [Game.Link{0n, 3n}])) == True{} : Bool}:
  {==}

# Harm 1, a node that is full. If a node of the print is finished before the block it
# feeds, users of power near it take its slots: with 10 of them a small node has none
# left, with 15 a large one. One fewer does no harm, and none does if the node is
# finished last, as the game queues it.
def small_full() -> {(node_first(G.Node{}, 9n), node_first(G.Node{}, 10n)) == (True{}, False{}) : (Bool & Bool)}:
  {==}

def small_last() -> {node_last(G.Node{}, 10n) == True{} : Bool}:
  {==}

def large_full() -> {(node_first(G.Large{}, 14n), node_first(G.Large{}, 15n)) == (True{}, False{}) : (Bool & Bool)}:
  {==}

def large_last() -> {node_last(G.Large{}, 15n) == True{} : Bool}:
  {==}

# Harm 2, two nodes that have only each other in the file: the first is finished when
# the second isn't there, finds nothing and links itself to what is near. So it can be
# full when the second comes. The test of the file, queue_ok, refuses that. The file as
# such is lit, from the grid at the second node.
def pair(more: +List<Game.Link>) -> +List<G.Tile>:
  [kiln(10n, 6n), tile(G.Node{}, 12n, 6n, Game.Link{18n, 6n} <> more), tile(G.Node{}, 18n, 6n, [Game.Link{12n, 6n}])]

def pair_lit() -> {(Re.powered(no_ports(19n, 8n, pair([]), [Game.Link{18n, 6n}])), Pa.queue_ok(pair([]))) == (True{}, False{}) : (Bool & Bool)}:
  {==}

def beside() -> +List<Game.Link>:
  List.append(&2, Game.Link, row(5n, 7n, 4n), row(5n, 7n, 9n))

# The grid is at the second node.
def pair_on(n: Nat) -> Bool:
  +m = n
  +ps = List.append(&2, G.Tile, pair([]), phases(m, beside()))
  B.bool_at(Cr.powered_by(ps, [False{}, False{}, True{}], K.links_made(K.queued(ps), up_to(3n+m, 0n), 6n, ps)), 0n)

def pair_starves() -> {(pair_on(9n), pair_on(10n)) == (True{}, False{}) : (Bool & Bool)}:
  {==}

# Such a file is mended by one link to a block that stands by then.
def pair_mended() -> {Pa.queue_ok([kiln(9n, 6n), tile(G.Node{}, 12n, 6n, [Game.Link{18n, 6n}, Game.Link{9n, 6n}]), tile(G.Node{}, 18n, 6n, [Game.Link{12n, 6n}])]) == True{} : Bool}:
  {==}

# Harm 3, no slot for the grid: a small node with 10 links in the file has none left
# for the link that brings the power, a large one has five.
def ten(node: G.Block) -> +List<G.Tile>:
  tile(node, 11n, 11n, List.append(&2, Game.Link, row(5n, 9n, 9n), row(5n, 9n, 14n))) <> phases(10n, List.append(&2, Game.Link, row(5n, 9n, 9n), row(5n, 9n, 14n)))

def ends(ts: +List<G.Tile>) -> +List<G.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{G.Tile{b, x, y, r, i, t, l}, s}:
      G.Tile{b, x, y, r, i, Some{Game.Link{40n, 40n}}, l} <> ends(s)

def grid_slot() -> {(Re.powered(no_ports(20n, 20n, ends(ten(G.Node{})), [Game.Link{11n, 11n}])), Re.powered(no_ports(20n, 20n, ends(ten(G.Large{})), [Game.Link{11n, 11n}]))) == (False{}, True{}) : (Bool & Bool)}:
  {==}

# Harm 4, a joined network that makes too little: a print that uses 36 of its 40, and a
# neighbour that lacks 36, or 4.
def shared() -> {(Sh.enough(Nat.add(40n, 0n), Nat.add(36n, 36n)), Sh.enough(Nat.add(40n, 32n), Nat.add(36n, 36n))) == (False{}, True{}) : (Bool & Bool)}:
  {==}

def shared_law() -> {Sh.enough(Nat.add(Nat.add(36n, 4n), 32n), Nat.add(36n, Nat.add(32n, 4n))) == Nat.is_le(4n, 4n) : Bool}:
  Sh.spare_covers(36n, 4n, 32n, 4n)

def both() -> M.Yes(Sh.enough(Nat.add(40n, 40n), Nat.add(36n, 36n))):
  Sh.both_enough(40n, 36n, 40n, 36n, {==}, {==})

# ---- No harm ----

# Two kilns and two nodes; then a link more between the nodes.
def plain() -> +List<G.Tile>:
  [kiln(0n, 0n), kiln(0n, 4n), tile(G.Node{}, 3n, 0n, [Game.Link{0n, 0n}, Game.Link{0n, 4n}]), tile(G.Large{}, 3n, 4n, [Game.Link{0n, 4n}])]

def extra() -> +List<G.Tile>:
  [kiln(0n, 0n), kiln(0n, 4n), tile(G.Node{}, 3n, 0n, [Game.Link{0n, 0n}, Game.Link{0n, 4n}, Game.Link{3n, 4n}]), tile(G.Large{}, 3n, 4n, [Game.Link{0n, 4n}, Game.Link{0n, 0n}, Game.Link{3n, 0n}])]

def extra_adds() -> {(Re.powered(no_ports(5n, 6n, plain(), [Game.Link{3n, 0n}])), Mo.adds(plain(), extra(), [Game.Link{3n, 0n}])) == (True{}, True{}) : (Bool & Bool)}:
  {==}

def plain_lit() -> M.Yes(Re.powered(Re.mk(5n, 6n, plain(), [], [], [Game.Link{3n, 0n}]))):
  {==}

def more_here() -> M.Yes(Mo.adds(plain(), extra(), [Game.Link{3n, 0n}])):
  {==}

def alike() -> Mo.Alike(plain(), extra()):
  {==}

# more_links with everything in it but that the print works, for any prints and then these.
def relinked(+q: L.Request, +us: +List<G.Tile>, +vs: +List<G.Tile>, +gs: +List<Game.Link>, +e: Mo.Alike(us, vs), +p: M.Yes(Re.powered(Re.mk(5n, 6n, us, [], [], gs))), +a: M.Yes(Mo.adds(us, vs, gs)),
  k: L.works(q, Re.mk(5n, 6n, us, [], [], gs), 1n)) -> L.works(q, Re.mk(5n, 6n, vs, [], [], gs), 1n):
  Mo.more_links(q, 1n, 5n, 6n, us, vs, [], [], gs, e, p, a, k)

def extra_works(+q: L.Request) -> L.works(q, Re.mk(5n, 6n, plain(), [], [], [Game.Link{3n, 0n}]), 1n) -> L.works(q, Re.mk(5n, 6n, extra(), [], [], [Game.Link{3n, 0n}]), 1n):
  k => relinked(q, plain(), extra(), [Game.Link{3n, 0n}], alike(), plain_lit(), more_here(), k)

# A link less isn't more.
def fewer_adds() -> {Mo.adds(extra(), plain(), [Game.Link{3n, 0n}]) == False{} : Bool}:
  {==}

def among(+q: L.Request, d: G.Design, +p: M.Yes(Re.powered(d)), +o: M.Yes(Cr.lit_by(d, Pa.file_links(Cr.print_of(d)))), k: L.works(q, d, 1n)) -> Cr.works_among(q, d, 1n, Pa.file_links(Cr.print_of(d))):
  match d:
    case G.Design{G.Layout{+w, +h, +us}, +ins, +outs, +gs}:
      Cr.linked(q, 1n, w, h, us, ins, outs, gs, Pa.file_links(G.shift(us)), p, o, k)

# The best metaglass print in a crowd whose links nobody has thought of: 12 more blocks,
# any links that hold those of the file, and the grid at any further place.
def kiln_among(+w: R.Rate, k: L.works(Best.ask(w, []), U.base_of(Any.chosen()), 1n)) -> Cr.works_among(Best.ask(w, []), U.base_of(Any.chosen()), 1n, Pa.file_links(Cr.print_of(U.base_of(Any.chosen())))):
  among(Best.ask(w, []), U.base_of(Any.chosen()), {==}, {==}, k)
