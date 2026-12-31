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

# The 4x2 with any links that its node can have: whatever it does with the
# file's links it does with these, for any request and number of copies
# (`one_any`). xs are places in the list of tiles; see PasteAny.

def one_tiles() -> +List<B.Tile>:
  [B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Conveyor{}, 0n, 1n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Conveyor{}, 3n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}]}]

def one_ins(+c: Rate.Rate, +s: Rate.Rate) -> +List<P.Inlet>:
  [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, c}, P.Inlet{0n, 1n, Game.West{}, M.Sand{}, s}]

def one_outs() -> +List<P.Outlet>:
  [P.Outlet{3n, 0n, Game.East{}}]

def one_grid() -> +List<Game.Link>:
  [Game.Link{3n, 1n}]

def one_with(+ts: +List<B.Tile>, +c: Rate.Rate, +s: Rate.Rate) -> B.Design:
  H.mk(4n, 2n, ts, one_ins(c, s), one_outs(), one_grid())

def one_ready(+c: Rate.Rate, +s: Rate.Rate, +xs: +List<Nat>) -> M.Yes(An.ready(one_tiles(), An.relit(one_tiles(), xs), one_ins(c, s), one_outs(), one_grid(), 4n)):
  {==}

def one_zero(+c: Rate.Rate, +s: Rate.Rate, +xs: +List<Nat>) -> {B.row_at(B.no_rows(H.standing(An.relit(one_tiles(), xs), one_ins(c, s), one_outs())), 4n) == Nil{} : +List<Nat>}:
  {==}

def one_wires(+c: Rate.Rate, +s: Rate.Rate, +xs: +List<Nat>) ->
    {B.node_links(B.shift_links(G.places_of(xs, one_tiles())), H.standing(An.relit(one_tiles(), xs), one_ins(c, s), one_outs()), B.no_rows(H.standing(An.relit(one_tiles(), xs), one_ins(c, s), one_outs())), 4n, G.at(H.standing(An.relit(one_tiles(), xs), one_ins(c, s), one_outs()), 4n)) == H.wires(H.standing(An.relit(one_tiles(), xs), one_ins(c, s), one_outs())) : +List<B.Row>}:
  {==}

def one_reach(+c: Rate.Rate, +s: Rate.Rate, +xs: +List<Nat>) ->
    {Li.reached(one_tiles(), H.ways(one_tiles(), one_tiles()), 0n, one_tiles(), 4n, Nil{}, xs) ==
      Li.reached(Sa.all_of(H.skels(B.shift(An.relit(one_tiles(), xs))), one_ins(c, s), one_outs()), H.ways(H.standing(An.relit(one_tiles(), xs), one_ins(c, s), one_outs()), H.standing(An.relit(one_tiles(), xs), one_ins(c, s), one_outs())), 0n, Sa.all_of(H.skels(B.shift(An.relit(one_tiles(), xs))), one_ins(c, s), one_outs()), 4n, B.grid_of(H.leads_in(H.skels(B.shift(An.relit(one_tiles(), xs))), one_ins(c, s))), xs) : Bool}:
  {==}

def one_lit(+c: Rate.Rate, +s: Rate.Rate, +xs: +List<Nat>, +ok: An.Allowed(one_tiles(), 4n, xs)) -> K.All_lit(An.relit(one_tiles(), xs), one_ins(c, s), one_outs(), one_grid()):
  An.lit_any(one_tiles(), one_ins(c, s), one_outs(), one_grid(), 4n, xs, ok, one_ready(c, s, xs), one_zero(c, s, xs), one_wires(c, s, xs), one_reach(c, s, xs))

def one_rates(+c: Rate.Rate, +s: Rate.Rate, +xs: +List<Nat>, +ok: An.Allowed(one_tiles(), 4n, xs), rs: +List<Rate.Rate>) ->
    K.All_lit(An.relit(one_tiles(), xs), L.refit(one_ins(c, s), rs), one_outs(), one_grid()):
  match rs:
    case Nil{}:
      %Equal.sym(+List<P.Inlet>, L.refit(one_ins(c, s), Nil{}), one_ins(c, s), {==}) : K.All_lit(An.relit(one_tiles(), xs), _, one_outs(), one_grid())
      one_lit(c, s, xs, ok)
    case Con{+r, more}:
      match more:
        case Nil{}:
          %Equal.sym(+List<P.Inlet>, L.refit(one_ins(c, s), r <> Nil{}), one_ins(r, s), {==}) : K.All_lit(An.relit(one_tiles(), xs), _, one_outs(), one_grid())
          one_lit(r, s, xs, ok)
        case Con{+t, +rest}:
          %Equal.sym(+List<P.Inlet>, L.refit(one_ins(c, s), r <> (t <> rest)), one_ins(r, t), {==}) : K.All_lit(An.relit(one_tiles(), xs), _, one_outs(), one_grid())
          one_lit(r, t, xs, ok)

# The file's own links are such a list.
def one_own() -> An.Allowed(one_tiles(), 4n, [0n]):
  {==}

def one_file() -> {one_tiles() == An.relit(one_tiles(), [0n]) : +List<B.Tile>}:
  {==}

def one_plain(+xs: +List<Nat>) -> K.Plain_same(An.relit(one_tiles(), [0n]), An.relit(one_tiles(), xs)):
  {==}

law one_any:
  for +q: Rate.Request
  for +n: Nat
  for +c: Rate.Rate
  for +s: Rate.Rate
  for +xs: +List<Nat>
  for +ok: An.Allowed(one_tiles(), 4n, xs)
  for k: Rule.works(q, one_with(one_tiles(), c, s), n)
  Rule.works(q, one_with(An.relit(one_tiles(), xs), c, s), n)

def one_any(q, n, c, s, xs, ok, k):
  K.all_lit(q, n, 4n, 2n, An.relit(one_tiles(), [0n]), An.relit(one_tiles(), xs), one_ins(c, s), one_outs(), one_grid(), one_plain(xs),
    +rs => one_rates(c, s, [0n], one_own(), rs), +rs => one_rates(c, s, xs, ok, rs),
    (%one_file() : Rule.works(q, one_with(_, c, s), n)
     k))
