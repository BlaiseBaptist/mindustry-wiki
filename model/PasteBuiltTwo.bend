import Base
import ./BlockPlace.bend as Pl
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./PasteAny.bend as An
import ./PasteTwo.bend as X
import ./PasteEnd.bend as En
import ./PasteGame.bend as G
import ./PasteOrder.bend as Or
import ./PasteStar.bend as St
import ./Rate.bend as Rate
import ./Rule.bend as Rule

# The 2x6, pasted by a player or by builder units with nothing else near: in
# whatever order its 6 buildings are finished and whatever the game links by
# itself (PasteGame.stands), it does what the file's print does.
#
# order names each building once, by its place in the list of tiles; ties is the
# order in which the game looks at equally near ones and has to name the node.

def the_end(+order: +List<Nat>, +ties: +List<Nat>, +ti: M.Yes(B.has_nat(ties, 5n)), +r: M.Yes(Or.runs(order, 6n, G.none_there(X.two_tiles())))) ->
    En.Done(G.links_made(order, ties, X.two_tiles()), X.two_tiles(), 5n):
  En.any_order(order, ties, X.two_tiles(), 5n, [Game.Link{0n, 0n}], [0n], [True{}, True{}, False{}, False{}, False{}, False{}], {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, ti, r)

# Nothing of the file is dropped or replaced.
def all_placed() -> {Pl.settled(Pl.survivors(X.two_tiles())) == X.two_tiles() : +List<B.Tile>}:
  {==}

def written(+rs: +List<B.Row>) -> {G.rewired(X.two_tiles(), 0n, X.two_tiles(), rs) == An.relit(X.two_tiles(), B.row_at(rs, 5n)) : +List<B.Tile>}:
  {==}

def with_these(+rs: +List<B.Row>, +q: Rate.Request, +n: Nat, +c: Rate.Rate, +s: Rate.Rate, d: En.Done(rs, X.two_tiles(), 5n), k: Rule.works(q, X.two_with(X.two_tiles(), c, s), n)) -> Rule.works(q, X.two_with(G.rewired(X.two_tiles(), 0n, X.two_tiles(), rs), c, s), n):
  (+xs, two) = d
  (+e, +ok) = two
  %Equal.sym(+List<B.Row>, rs, St.star(6n, 5n, xs), e) : Rule.works(q, X.two_with(G.rewired(X.two_tiles(), 0n, X.two_tiles(), _), c, s), n)
  %Equal.sym(+List<B.Tile>, G.rewired(X.two_tiles(), 0n, X.two_tiles(), St.star(6n, 5n, xs)), An.relit(X.two_tiles(), B.row_at(St.star(6n, 5n, xs), 5n)), written(St.star(6n, 5n, xs))) : Rule.works(q, X.two_with(_, c, s), n)
  %Equal.sym(+List<Nat>, B.row_at(St.star(6n, 5n, xs), 5n), xs, St.own_row(6n, 5n, xs, xs, {==})) : Rule.works(q, X.two_with(An.relit(X.two_tiles(), _), c, s), n)
  X.two_any(q, n, c, s, xs, ok, k)

law two_pasted:
  for +q: Rate.Request
  for +n: Nat
  for +c: Rate.Rate
  for +s: Rate.Rate
  for +order: +List<Nat>
  for +ties: +List<Nat>
  for +ti: M.Yes(B.has_nat(ties, 5n))
  for +r: M.Yes(Or.runs(order, 6n, G.none_there(X.two_tiles())))
  for k: Rule.works(q, X.two_with(X.two_tiles(), c, s), n)
  Rule.works(q, B.Design{G.stands(order, ties, B.Layout{2n, 6n, X.two_tiles()}), X.two_ins(c, s), X.two_outs(), X.two_grid()}, n)

def two_pasted(q, n, c, s, order, ties, ti, r, k):
  %Equal.sym(+List<B.Tile>, Pl.settled(Pl.survivors(X.two_tiles())), X.two_tiles(), all_placed()) : Rule.works(q, X.two_with(G.relinked(order, ties, _), c, s), n)
  with_these(G.links_made(order, ties, X.two_tiles()), q, n, c, s, the_end(order, ties, ti, r), k)
