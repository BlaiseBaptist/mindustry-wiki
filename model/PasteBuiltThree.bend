import Base
import ./BlockPlace.bend as Pl
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./PasteAny.bend as An
import ./PasteThree.bend as X
import ./PasteEnd.bend as En
import ./PasteGame.bend as G
import ./PasteOrder.bend as Or
import ./PasteStands.bend as Sd
import ./PasteStar.bend as St
import ./Rate.bend as Rate
import ./Rule.bend as Rule

# The 6x3, pasted by a player or by builder units with nothing else near: in
# whatever order its 8 buildings are finished and whatever the game links by
# itself (PasteGame.stands), it does what the file's print does.
#
# order names each building once, by its place in the list of tiles; ties is the
# order in which the game looks at equally near ones and has to name the node.

def the_end(+order: +List<Nat>, +ties: +List<Nat>, +ti: M.Yes(B.has_nat(ties, 5n)), +r: M.Yes(Or.runs(order, 8n, G.none_there(X.three_tiles())))) ->
    En.Done(G.links_made(order, ties, X.three_tiles()), X.three_tiles(), 5n):
  En.any_order(order, ties, X.three_tiles(), 5n, [Game.Link{4n, 0n}, Game.Link{2n, 1n}], [3n, 4n], [True{}, False{}, False{}, True{}, True{}, False{}, False{}, False{}], {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, ti, r)

# Nothing of the file is dropped or replaced.
def all_placed() -> {Pl.settled(Pl.survivors(X.three_tiles())) == X.three_tiles() : +List<B.Tile>}:
  {==}

def written(+rs: +List<B.Row>) -> {G.rewired(X.three_tiles(), 0n, X.three_tiles(), rs) == An.relit(X.three_tiles(), B.row_at(rs, 5n)) : +List<B.Tile>}:
  {==}

def with_these(+rs: +List<B.Row>, +q: Rate.Request, +n: Nat, +c: Rate.Rate, +s: Rate.Rate, d: En.Done(rs, X.three_tiles(), 5n), k: Rule.works(q, X.three_with(X.three_tiles(), c, s), n)) -> Rule.works(q, B.Design{B.Layout{6n, 3n, G.rewired(X.three_tiles(), 0n, X.three_tiles(), rs)}, X.three_ins(c, s), X.three_outs(), X.three_grid()}, n):
  (+xs, two) = d
  (+e, +ok) = two
  %Equal.sym(+List<B.Row>, rs, St.star(8n, 5n, xs), e) : Rule.works(q, X.three_with(G.rewired(X.three_tiles(), 0n, X.three_tiles(), _), c, s), n)
  %Equal.sym(+List<B.Tile>, G.rewired(X.three_tiles(), 0n, X.three_tiles(), St.star(8n, 5n, xs)), An.relit(X.three_tiles(), B.row_at(St.star(8n, 5n, xs), 5n)), written(St.star(8n, 5n, xs))) : Rule.works(q, X.three_with(_, c, s), n)
  %Equal.sym(+List<Nat>, B.row_at(St.star(8n, 5n, xs), 5n), xs, St.own_row(8n, 5n, xs, xs, {==})) : Rule.works(q, X.three_with(An.relit(X.three_tiles(), _), c, s), n)
  X.three_any(q, n, c, s, xs, ok, k)

law three_pasted:
  for +q: Rate.Request
  for +n: Nat
  for +c: Rate.Rate
  for +s: Rate.Rate
  for +order: +List<Nat>
  for +ties: +List<Nat>
  for +ti: M.Yes(B.has_nat(ties, 5n))
  for +r: M.Yes(Or.runs(order, 8n, G.none_there(X.three_tiles())))
  for k: Rule.works(q, X.three_with(X.three_tiles(), c, s), n)
  Rule.works(q, B.Design{G.stands(order, ties, B.Layout{6n, 3n, X.three_tiles()}), X.three_ins(c, s), X.three_outs(), X.three_grid()}, n)

def three_pasted(q, n, c, s, order, ties, ti, r, k):
  %Equal.sym(B.Layout, G.stands(order, ties, B.Layout{6n, 3n, X.three_tiles()}), B.Layout{6n, 3n, G.rewired(X.three_tiles(), 0n, X.three_tiles(), G.links_made(order, ties, X.three_tiles()))}, Sd.stands_is(order, ties, 6n, 3n, X.three_tiles(), all_placed())) :
    Rule.works(q, B.Design{_, X.three_ins(c, s), X.three_outs(), X.three_grid()}, n)
  with_these(G.links_made(order, ties, X.three_tiles()), q, n, c, s, the_end(order, ties, ti, r), k)
