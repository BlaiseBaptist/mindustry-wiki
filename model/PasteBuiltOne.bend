import Base
import ./BlockPlace.bend as Pl
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./PasteAny.bend as An
import ./PasteOne.bend as X
import ./PasteEnd.bend as En
import ./PasteGame.bend as G
import ./PasteOrder.bend as Or
import ./PasteStar.bend as St
import ./Rate.bend as Rate
import ./Rule.bend as Rule

# The 4x2, pasted by a player or by builder units with nothing else near: in
# whatever order its 5 buildings are finished and whatever the game links by
# itself (PasteGame.stands), it does what the file's print does.
#
# order names each building once, by its place in the list of tiles; ties is the
# order in which the game looks at equally near ones and has to name the node.

def the_end(+order: +List<Nat>, +ties: +List<Nat>, +ti: M.Yes(B.has_nat(ties, 4n)), +r: M.Yes(Or.runs(order, 5n, G.none_there(X.one_tiles())))) ->
    En.Done(G.links_made(order, ties, X.one_tiles()), X.one_tiles(), 4n):
  En.any_order(order, ties, X.one_tiles(), 4n, [Game.Link{1n, 0n}], [0n], [True{}, False{}, False{}, False{}, False{}], {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, ti, r)

# Nothing of the file is dropped or replaced.
def all_placed() -> {Pl.settled(Pl.survivors(X.one_tiles())) == X.one_tiles() : +List<B.Tile>}:
  {==}

def written(+rs: +List<B.Row>) -> {G.rewired(X.one_tiles(), 0n, X.one_tiles(), rs) == An.relit(X.one_tiles(), B.row_at(rs, 4n)) : +List<B.Tile>}:
  {==}

def with_these(+rs: +List<B.Row>, +q: Rate.Request, +n: Nat, +c: Rate.Rate, +s: Rate.Rate, d: En.Done(rs, X.one_tiles(), 4n), k: Rule.works(q, X.one_with(X.one_tiles(), c, s), n)) -> Rule.works(q, X.one_with(G.rewired(X.one_tiles(), 0n, X.one_tiles(), rs), c, s), n):
  (+xs, two) = d
  (+e, +ok) = two
  %Equal.sym(+List<B.Row>, rs, St.star(5n, 4n, xs), e) : Rule.works(q, X.one_with(G.rewired(X.one_tiles(), 0n, X.one_tiles(), _), c, s), n)
  %Equal.sym(+List<B.Tile>, G.rewired(X.one_tiles(), 0n, X.one_tiles(), St.star(5n, 4n, xs)), An.relit(X.one_tiles(), B.row_at(St.star(5n, 4n, xs), 4n)), written(St.star(5n, 4n, xs))) : Rule.works(q, X.one_with(_, c, s), n)
  %Equal.sym(+List<Nat>, B.row_at(St.star(5n, 4n, xs), 4n), xs, St.own_row(5n, 4n, xs, xs, {==})) : Rule.works(q, X.one_with(An.relit(X.one_tiles(), _), c, s), n)
  X.one_any(q, n, c, s, xs, ok, k)

law one_pasted:
  for +q: Rate.Request
  for +n: Nat
  for +c: Rate.Rate
  for +s: Rate.Rate
  for +order: +List<Nat>
  for +ties: +List<Nat>
  for +ti: M.Yes(B.has_nat(ties, 4n))
  for +r: M.Yes(Or.runs(order, 5n, G.none_there(X.one_tiles())))
  for k: Rule.works(q, X.one_with(X.one_tiles(), c, s), n)
  Rule.works(q, B.Design{G.stands(order, ties, B.Layout{4n, 2n, X.one_tiles()}), X.one_ins(c, s), X.one_outs(), X.one_grid()}, n)

def one_pasted(q, n, c, s, order, ties, ti, r, k):
  %Equal.sym(+List<B.Tile>, Pl.settled(Pl.survivors(X.one_tiles())), X.one_tiles(), all_placed()) : Rule.works(q, X.one_with(G.relinked(order, ties, _), c, s), n)
  with_these(G.links_made(order, ties, X.one_tiles()), q, n, c, s, the_end(order, ties, ti, r), k)
