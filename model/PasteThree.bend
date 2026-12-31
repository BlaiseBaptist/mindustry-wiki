import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Home.bend as H
import ./Law.bend as L
import ./Machine.bend as M
import ./PasteAny.bend as An
import ./PasteGame.bend as G
import ./PasteLight.bend as Li
import ./PasteLinks.bend as K
import ./PasteSame.bend as Sa
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Rule.bend as Rule
import ./Table.bend as Tb
import ./ThreeGood.bend as Three

# The 6x3 with any links that its node can have: whatever it does with the
# file's links it does with these, for any request and number of copies
# (`three_any`). xs are places in the list of tiles; see PasteAny.

def three_tiles() -> +List<B.Tile>:
  [B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Underflow{}, 2n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Underflow{}, 3n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Node{}, 0n, 2n, Game.East{}, None{}, None{}, [Game.Link{4n, 0n}, Game.Link{2n, 1n}]},
    B.Tile{B.Titanium{}, 1n, 2n, Game.North{}, None{}, None{}, []},
    B.Tile{B.Inverted{}, 4n, 2n, Game.East{}, None{}, None{}, []}]

def three_ins(+c: Rate.Rate, +s: Rate.Rate) -> +List<P.Inlet>:
  [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, c}, P.Inlet{3n, 0n, Game.South{}, M.Sand{}, s}]

def three_outs() -> +List<P.Outlet>:
  [P.Outlet{1n, 2n, Game.North{}}, P.Outlet{4n, 2n, Game.North{}}]

def three_grid() -> +List<Game.Link>:
  [Game.Link{0n, 2n}]

def three_with(+ts: +List<B.Tile>, +c: Rate.Rate, +s: Rate.Rate) -> B.Design:
  H.mk(6n, 3n, ts, three_ins(c, s), three_outs(), three_grid())

def three_ready(+c: Rate.Rate, +s: Rate.Rate, +xs: +List<Nat>) -> M.Yes(An.ready(three_tiles(), An.relit(three_tiles(), xs), three_ins(c, s), three_outs(), three_grid(), 5n)):
  {==}

def three_zero(+c: Rate.Rate, +s: Rate.Rate, +xs: +List<Nat>) -> {B.row_at(B.no_rows(H.standing(An.relit(three_tiles(), xs), three_ins(c, s), three_outs())), 5n) == Nil{} : +List<Nat>}:
  {==}

def three_wires(+c: Rate.Rate, +s: Rate.Rate, +xs: +List<Nat>) ->
    {B.node_links(B.shift_links(G.places_of(xs, three_tiles())), H.standing(An.relit(three_tiles(), xs), three_ins(c, s), three_outs()), B.no_rows(H.standing(An.relit(three_tiles(), xs), three_ins(c, s), three_outs())), 5n, G.at(H.standing(An.relit(three_tiles(), xs), three_ins(c, s), three_outs()), 5n)) == H.wires(H.standing(An.relit(three_tiles(), xs), three_ins(c, s), three_outs())) : +List<B.Row>}:
  {==}

def three_reach(+c: Rate.Rate, +s: Rate.Rate, +xs: +List<Nat>) ->
    {Li.reached(three_tiles(), H.ways(three_tiles(), three_tiles()), 0n, three_tiles(), 5n, Nil{}, xs) ==
      Li.reached(Sa.all_of(H.skels(B.shift(An.relit(three_tiles(), xs))), three_ins(c, s), three_outs()), H.ways(H.standing(An.relit(three_tiles(), xs), three_ins(c, s), three_outs()), H.standing(An.relit(three_tiles(), xs), three_ins(c, s), three_outs())), 0n, Sa.all_of(H.skels(B.shift(An.relit(three_tiles(), xs))), three_ins(c, s), three_outs()), 5n, B.grid_of(H.leads_in(H.skels(B.shift(An.relit(three_tiles(), xs))), three_ins(c, s))), xs) : Bool}:
  {==}

def three_lit(+c: Rate.Rate, +s: Rate.Rate, +xs: +List<Nat>, +ok: An.Allowed(three_tiles(), 5n, xs)) -> K.All_lit(An.relit(three_tiles(), xs), three_ins(c, s), three_outs(), three_grid()):
  An.lit_any(three_tiles(), three_ins(c, s), three_outs(), three_grid(), 5n, xs, ok, three_ready(c, s, xs), three_zero(c, s, xs), three_wires(c, s, xs), three_reach(c, s, xs))

def three_rates(+c: Rate.Rate, +s: Rate.Rate, +xs: +List<Nat>, +ok: An.Allowed(three_tiles(), 5n, xs), rs: +List<Rate.Rate>) ->
    K.All_lit(An.relit(three_tiles(), xs), L.refit(three_ins(c, s), rs), three_outs(), three_grid()):
  match rs:
    case Nil{}:
      %Equal.sym(+List<P.Inlet>, L.refit(three_ins(c, s), Nil{}), three_ins(c, s), {==}) : K.All_lit(An.relit(three_tiles(), xs), _, three_outs(), three_grid())
      three_lit(c, s, xs, ok)
    case Con{+r, more}:
      match more:
        case Nil{}:
          %Equal.sym(+List<P.Inlet>, L.refit(three_ins(c, s), r <> Nil{}), three_ins(r, s), {==}) : K.All_lit(An.relit(three_tiles(), xs), _, three_outs(), three_grid())
          three_lit(r, s, xs, ok)
        case Con{+t, +rest}:
          %Equal.sym(+List<P.Inlet>, L.refit(three_ins(c, s), r <> (t <> rest)), three_ins(r, t), {==}) : K.All_lit(An.relit(three_tiles(), xs), _, three_outs(), three_grid())
          three_lit(r, t, xs, ok)

# The file's own links are such a list.
def three_own() -> An.Allowed(three_tiles(), 5n, [3n, 4n]):
  {==}

def three_file() -> {three_tiles() == An.relit(three_tiles(), [3n, 4n]) : +List<B.Tile>}:
  {==}

def three_plain(+xs: +List<Nat>) -> K.Plain_same(An.relit(three_tiles(), [3n, 4n]), An.relit(three_tiles(), xs)):
  {==}

law three_any:
  for +q: Rate.Request
  for +n: Nat
  for +c: Rate.Rate
  for +s: Rate.Rate
  for +xs: +List<Nat>
  for +ok: An.Allowed(three_tiles(), 5n, xs)
  for k: Rule.works(q, three_with(three_tiles(), c, s), n)
  Rule.works(q, three_with(An.relit(three_tiles(), xs), c, s), n)

def three_any(q, n, c, s, xs, ok, k):
  K.all_lit(q, n, 6n, 3n, An.relit(three_tiles(), [3n, 4n]), An.relit(three_tiles(), xs), three_ins(c, s), three_outs(), three_grid(), three_plain(xs),
    +rs => three_rates(c, s, [3n, 4n], three_own(), rs), +rs => three_rates(c, s, xs, ok, rs),
    (%three_file() : Rule.works(q, three_with(_, c, s), n)
     k))

# It is the print.
def three_is() -> {Tb.Print{18n, 192n, three_with(three_tiles(), Rate.Rate{0n, 0n}, Rate.Rate{0n, 0n})} == Three.three() : Tb.Print}:
  {==}
