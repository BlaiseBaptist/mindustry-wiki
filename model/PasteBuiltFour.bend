import Base
import ./BlockPlace.bend as Pl
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./PasteAny.bend as An
import ./PasteFour.bend as X
import ./PasteEnd.bend as En
import ./PasteGame.bend as G
import ./PasteOrder.bend as Or
import ./PasteStands.bend as Sd
import ./PasteStar.bend as St
import ./Rate.bend as Rate
import ./Rule.bend as Rule

# The 6x4, pasted by a player or by builder units with nothing else near: in
# whatever order its 11 buildings are finished and whatever the game links by
# itself (PasteGame.stands), it does what the file's print does.
#
# order names each building once, by its place in the list of tiles; ties is the
# order in which the game looks at equally near ones and has to name the node.

def the_end(+order: +List<Nat>, +ties: +List<Nat>, +ti: M.Yes(B.has_nat(ties, 10n)), +r: M.Yes(Or.runs(order, 11n, G.none_there(X.four_tiles())))) ->
    En.Done(G.links_made(order, ties, X.four_tiles()), X.four_tiles(), 10n):
  En.any_order(order, ties, X.four_tiles(), 10n, [Game.Link{0n, 0n}, Game.Link{4n, 0n}, Game.Link{3n, 2n}], [0n, 2n, 3n], [True{}, True{}, True{}, True{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}], {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, ti, r)

# Nothing of the file is dropped or replaced.
def all_placed() -> {Pl.settled(Pl.survivors(X.four_tiles())) == X.four_tiles() : +List<B.Tile>}:
  {==}

def written(+rs: +List<B.Row>) -> {G.rewired(X.four_tiles(), 0n, X.four_tiles(), rs) == An.relit(X.four_tiles(), B.row_at(rs, 10n)) : +List<B.Tile>}:
  {==}

def with_these(+rs: +List<B.Row>, +q: Rate.Request, +n: Nat, +c: Rate.Rate, +s: Rate.Rate, d: En.Done(rs, X.four_tiles(), 10n), k: Rule.works(q, X.four_with(X.four_tiles(), c, s), n)) -> Rule.works(q, B.Design{B.Layout{6n, 4n, G.rewired(X.four_tiles(), 0n, X.four_tiles(), rs)}, X.four_ins(c, s), X.four_outs(), X.four_grid()}, n):
  (+xs, two) = d
  (+e, +ok) = two
  %Equal.sym(+List<B.Row>, rs, St.star(11n, 10n, xs), e) : Rule.works(q, X.four_with(G.rewired(X.four_tiles(), 0n, X.four_tiles(), _), c, s), n)
  %Equal.sym(+List<B.Tile>, G.rewired(X.four_tiles(), 0n, X.four_tiles(), St.star(11n, 10n, xs)), An.relit(X.four_tiles(), B.row_at(St.star(11n, 10n, xs), 10n)), written(St.star(11n, 10n, xs))) : Rule.works(q, X.four_with(_, c, s), n)
  %Equal.sym(+List<Nat>, B.row_at(St.star(11n, 10n, xs), 10n), xs, St.own_row(11n, 10n, xs, xs, {==})) : Rule.works(q, X.four_with(An.relit(X.four_tiles(), _), c, s), n)
  X.four_any(q, n, c, s, xs, ok, k)

law four_pasted:
  for +q: Rate.Request
  for +n: Nat
  for +c: Rate.Rate
  for +s: Rate.Rate
  for +order: +List<Nat>
  for +ties: +List<Nat>
  for +ti: M.Yes(B.has_nat(ties, 10n))
  for +r: M.Yes(Or.runs(order, 11n, G.none_there(X.four_tiles())))
  for k: Rule.works(q, X.four_with(X.four_tiles(), c, s), n)
  Rule.works(q, B.Design{G.stands(order, ties, B.Layout{6n, 4n, X.four_tiles()}), X.four_ins(c, s), X.four_outs(), X.four_grid()}, n)

def four_pasted(q, n, c, s, order, ties, ti, r, k):
  %Equal.sym(B.Layout, G.stands(order, ties, B.Layout{6n, 4n, X.four_tiles()}), B.Layout{6n, 4n, G.rewired(X.four_tiles(), 0n, X.four_tiles(), G.links_made(order, ties, X.four_tiles()))}, Sd.stands_is(order, ties, 6n, 4n, X.four_tiles(), all_placed())) :
    Rule.works(q, B.Design{_, X.four_ins(c, s), X.four_outs(), X.four_grid()}, n)
  with_these(G.links_made(order, ties, X.four_tiles()), q, n, c, s, the_end(order, ties, ti, r), k)
