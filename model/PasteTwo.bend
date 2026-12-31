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

# The 2x6 with any links that its node can have: whatever it does with the
# file's links it does with these, for any request and number of copies
# (`two_any`). xs are places in the list of tiles; see PasteAny.

def two_tiles() -> +List<B.Tile>:
  [B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 0n, 4n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Sorter{}, 0n, 2n, Game.East{}, Some{M.Sand{}}, None{}, []},
    B.Tile{B.Conveyor{}, 1n, 2n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Inverted{}, 0n, 3n, Game.East{}, Some{M.Sand{}}, None{}, []},
    B.Tile{B.Node{}, 1n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}]}]

def two_ins(+c: Rate.Rate, +s: Rate.Rate) -> +List<P.Inlet>:
  [P.Inlet{0n, 2n, Game.West{}, M.Coal{}, c}, P.Inlet{0n, 3n, Game.West{}, M.Sand{}, s}]

def two_outs() -> +List<P.Outlet>:
  [P.Outlet{1n, 2n, Game.East{}}]

def two_grid() -> +List<Game.Link>:
  [Game.Link{1n, 3n}]

def two_with(+ts: +List<B.Tile>, +c: Rate.Rate, +s: Rate.Rate) -> B.Design:
  H.mk(2n, 6n, ts, two_ins(c, s), two_outs(), two_grid())

def two_ready(+c: Rate.Rate, +s: Rate.Rate, +xs: +List<Nat>) -> M.Yes(An.ready(two_tiles(), An.relit(two_tiles(), xs), two_ins(c, s), two_outs(), two_grid(), 5n)):
  {==}

def two_zero(+c: Rate.Rate, +s: Rate.Rate, +xs: +List<Nat>) -> {B.row_at(B.no_rows(H.standing(An.relit(two_tiles(), xs), two_ins(c, s), two_outs())), 5n) == Nil{} : +List<Nat>}:
  {==}

def two_wires(+c: Rate.Rate, +s: Rate.Rate, +xs: +List<Nat>) ->
    {B.node_links(B.shift_links(G.places_of(xs, two_tiles())), H.standing(An.relit(two_tiles(), xs), two_ins(c, s), two_outs()), B.no_rows(H.standing(An.relit(two_tiles(), xs), two_ins(c, s), two_outs())), 5n, G.at(H.standing(An.relit(two_tiles(), xs), two_ins(c, s), two_outs()), 5n)) == H.wires(H.standing(An.relit(two_tiles(), xs), two_ins(c, s), two_outs())) : +List<B.Row>}:
  {==}

def two_reach(+c: Rate.Rate, +s: Rate.Rate, +xs: +List<Nat>) ->
    {Li.reached(two_tiles(), H.ways(two_tiles(), two_tiles()), 0n, two_tiles(), 5n, Nil{}, xs) ==
      Li.reached(Sa.all_of(H.skels(B.shift(An.relit(two_tiles(), xs))), two_ins(c, s), two_outs()), H.ways(H.standing(An.relit(two_tiles(), xs), two_ins(c, s), two_outs()), H.standing(An.relit(two_tiles(), xs), two_ins(c, s), two_outs())), 0n, Sa.all_of(H.skels(B.shift(An.relit(two_tiles(), xs))), two_ins(c, s), two_outs()), 5n, B.grid_of(H.leads_in(H.skels(B.shift(An.relit(two_tiles(), xs))), two_ins(c, s))), xs) : Bool}:
  {==}

def two_lit(+c: Rate.Rate, +s: Rate.Rate, +xs: +List<Nat>, +ok: An.Allowed(two_tiles(), 5n, xs)) -> K.All_lit(An.relit(two_tiles(), xs), two_ins(c, s), two_outs(), two_grid()):
  An.lit_any(two_tiles(), two_ins(c, s), two_outs(), two_grid(), 5n, xs, ok, two_ready(c, s, xs), two_zero(c, s, xs), two_wires(c, s, xs), two_reach(c, s, xs))

def two_rates(+c: Rate.Rate, +s: Rate.Rate, +xs: +List<Nat>, +ok: An.Allowed(two_tiles(), 5n, xs), rs: +List<Rate.Rate>) ->
    K.All_lit(An.relit(two_tiles(), xs), L.refit(two_ins(c, s), rs), two_outs(), two_grid()):
  match rs:
    case Nil{}:
      %Equal.sym(+List<P.Inlet>, L.refit(two_ins(c, s), Nil{}), two_ins(c, s), {==}) : K.All_lit(An.relit(two_tiles(), xs), _, two_outs(), two_grid())
      two_lit(c, s, xs, ok)
    case Con{+r, more}:
      match more:
        case Nil{}:
          %Equal.sym(+List<P.Inlet>, L.refit(two_ins(c, s), r <> Nil{}), two_ins(r, s), {==}) : K.All_lit(An.relit(two_tiles(), xs), _, two_outs(), two_grid())
          two_lit(r, s, xs, ok)
        case Con{+t, +rest}:
          %Equal.sym(+List<P.Inlet>, L.refit(two_ins(c, s), r <> (t <> rest)), two_ins(r, t), {==}) : K.All_lit(An.relit(two_tiles(), xs), _, two_outs(), two_grid())
          two_lit(r, t, xs, ok)

# The file's own links are such a list.
def two_own() -> An.Allowed(two_tiles(), 5n, [0n]):
  {==}

def two_file() -> {two_tiles() == An.relit(two_tiles(), [0n]) : +List<B.Tile>}:
  {==}

def two_plain(+xs: +List<Nat>) -> K.Plain_same(An.relit(two_tiles(), [0n]), An.relit(two_tiles(), xs)):
  {==}

law two_any:
  for +q: Rate.Request
  for +n: Nat
  for +c: Rate.Rate
  for +s: Rate.Rate
  for +xs: +List<Nat>
  for +ok: An.Allowed(two_tiles(), 5n, xs)
  for k: Rule.works(q, two_with(two_tiles(), c, s), n)
  Rule.works(q, two_with(An.relit(two_tiles(), xs), c, s), n)

def two_any(q, n, c, s, xs, ok, k):
  K.all_lit(q, n, 2n, 6n, An.relit(two_tiles(), [0n]), An.relit(two_tiles(), xs), two_ins(c, s), two_outs(), two_grid(), two_plain(xs),
    +rs => two_rates(c, s, [0n], two_own(), rs), +rs => two_rates(c, s, xs, ok, rs),
    (%two_file() : Rule.works(q, two_with(_, c, s), n)
     k))
