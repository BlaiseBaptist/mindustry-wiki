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
import ./FourPrint.bend as Four
import ./Table.bend as Tb

# The 6x4 with any links that its node can have: whatever it does with the
# file's links it does with these, for any request and number of copies
# (`four_any`). xs are places in the list of tiles; see PasteAny.

def four_tiles() -> +List<B.Tile>:
  [B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 1n, 2n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Smelter{}, 3n, 2n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Phase{}, 2n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Phase{}, 3n, 0n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Underflow{}, 2n, 1n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Underflow{}, 3n, 1n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Titanium{}, 0n, 2n, Game.West{}, None{}, None{}, []},
    B.Tile{B.Titanium{}, 5n, 2n, Game.East{}, None{}, None{}, []},
    B.Tile{B.Node{}, 0n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{4n, 0n}, Game.Link{3n, 2n}]}]

def four_ins(+c: Rate.Rate, +s: Rate.Rate) -> +List<P.Inlet>:
  [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, c}, P.Inlet{3n, 0n, Game.South{}, M.Sand{}, s}]

def four_outs() -> +List<P.Outlet>:
  [P.Outlet{0n, 2n, Game.West{}}, P.Outlet{5n, 2n, Game.East{}}]

def four_grid() -> +List<Game.Link>:
  [Game.Link{0n, 3n}]

def four_with(+ts: +List<B.Tile>, +c: Rate.Rate, +s: Rate.Rate) -> B.Design:
  H.mk(6n, 4n, ts, four_ins(c, s), four_outs(), four_grid())

def four_ready(+c: Rate.Rate, +s: Rate.Rate, +xs: +List<Nat>) -> M.Yes(An.ready(four_tiles(), An.relit(four_tiles(), xs), four_ins(c, s), four_outs(), four_grid(), 10n)):
  {==}

def four_zero(+c: Rate.Rate, +s: Rate.Rate, +xs: +List<Nat>) -> {B.row_at(B.no_rows(H.standing(An.relit(four_tiles(), xs), four_ins(c, s), four_outs())), 10n) == Nil{} : +List<Nat>}:
  {==}

def four_wires(+c: Rate.Rate, +s: Rate.Rate, +xs: +List<Nat>) ->
    {B.node_links(B.shift_links(G.places_of(xs, four_tiles())), H.standing(An.relit(four_tiles(), xs), four_ins(c, s), four_outs()), B.no_rows(H.standing(An.relit(four_tiles(), xs), four_ins(c, s), four_outs())), 10n, G.at(H.standing(An.relit(four_tiles(), xs), four_ins(c, s), four_outs()), 10n)) == H.wires(H.standing(An.relit(four_tiles(), xs), four_ins(c, s), four_outs())) : +List<B.Row>}:
  {==}

def four_reach(+c: Rate.Rate, +s: Rate.Rate, +xs: +List<Nat>) ->
    {Li.reached(four_tiles(), H.ways(four_tiles(), four_tiles()), 0n, four_tiles(), 10n, Nil{}, xs) ==
      Li.reached(Sa.all_of(H.skels(B.shift(An.relit(four_tiles(), xs))), four_ins(c, s), four_outs()), H.ways(H.standing(An.relit(four_tiles(), xs), four_ins(c, s), four_outs()), H.standing(An.relit(four_tiles(), xs), four_ins(c, s), four_outs())), 0n, Sa.all_of(H.skels(B.shift(An.relit(four_tiles(), xs))), four_ins(c, s), four_outs()), 10n, B.grid_of(H.leads_in(H.skels(B.shift(An.relit(four_tiles(), xs))), four_ins(c, s))), xs) : Bool}:
  {==}

def four_lit(+c: Rate.Rate, +s: Rate.Rate, +xs: +List<Nat>, +ok: An.Allowed(four_tiles(), 10n, xs)) -> K.All_lit(An.relit(four_tiles(), xs), four_ins(c, s), four_outs(), four_grid()):
  An.lit_any(four_tiles(), four_ins(c, s), four_outs(), four_grid(), 10n, xs, ok, four_ready(c, s, xs), four_zero(c, s, xs), four_wires(c, s, xs), four_reach(c, s, xs))

def four_rates(+c: Rate.Rate, +s: Rate.Rate, +xs: +List<Nat>, +ok: An.Allowed(four_tiles(), 10n, xs), rs: +List<Rate.Rate>) ->
    K.All_lit(An.relit(four_tiles(), xs), L.refit(four_ins(c, s), rs), four_outs(), four_grid()):
  match rs:
    case Nil{}:
      %Equal.sym(+List<P.Inlet>, L.refit(four_ins(c, s), Nil{}), four_ins(c, s), {==}) : K.All_lit(An.relit(four_tiles(), xs), _, four_outs(), four_grid())
      four_lit(c, s, xs, ok)
    case Con{+r, more}:
      match more:
        case Nil{}:
          %Equal.sym(+List<P.Inlet>, L.refit(four_ins(c, s), r <> Nil{}), four_ins(r, s), {==}) : K.All_lit(An.relit(four_tiles(), xs), _, four_outs(), four_grid())
          four_lit(r, s, xs, ok)
        case Con{+t, +rest}:
          %Equal.sym(+List<P.Inlet>, L.refit(four_ins(c, s), r <> (t <> rest)), four_ins(r, t), {==}) : K.All_lit(An.relit(four_tiles(), xs), _, four_outs(), four_grid())
          four_lit(r, t, xs, ok)

# The file's own links are such a list.
def four_own() -> An.Allowed(four_tiles(), 10n, [0n, 2n, 3n]):
  {==}

def four_file() -> {four_tiles() == An.relit(four_tiles(), [0n, 2n, 3n]) : +List<B.Tile>}:
  {==}

def four_plain(+xs: +List<Nat>) -> K.Plain_same(An.relit(four_tiles(), [0n, 2n, 3n]), An.relit(four_tiles(), xs)):
  {==}

law four_any:
  for +q: Rate.Request
  for +n: Nat
  for +c: Rate.Rate
  for +s: Rate.Rate
  for +xs: +List<Nat>
  for +ok: An.Allowed(four_tiles(), 10n, xs)
  for k: Rule.works(q, four_with(four_tiles(), c, s), n)
  Rule.works(q, four_with(An.relit(four_tiles(), xs), c, s), n)

def four_any(q, n, c, s, xs, ok, k):
  K.all_lit(q, n, 6n, 4n, An.relit(four_tiles(), [0n, 2n, 3n]), An.relit(four_tiles(), xs), four_ins(c, s), four_outs(), four_grid(), four_plain(xs),
    +rs => four_rates(c, s, [0n, 2n, 3n], four_own(), rs), +rs => four_rates(c, s, xs, ok, rs),
    (%four_file() : Rule.works(q, four_with(_, c, s), n)
     k))

# It is the print.
def four_is() -> {Tb.Print{24n, 310n, four_with(four_tiles(), Rate.Rate{0n, 0n}, Rate.Rate{0n, 0n})} == Four.four() : Tb.Print}:
  {==}
