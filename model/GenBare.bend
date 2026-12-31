import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# Only the power reads the links that a node lists (GenBlocks.wire). bare takes
# them away, and for each other function f of GenBlocks.bend and GenLaw.bend that
# sees the tiles, f_bare says that it does the same with bare tiles.
# explore/recipe/paste/bare.py wrote them from the text of those files, and the
# checker checks each. The last ones are about a whole design.

def bare(t: G.Tile) -> G.Tile:
  match t:
    case G.Tile{b, x, y, rot, item, to, links}:
      G.Tile{b, x, y, rot, item, to, Nil{}}

def bares(ts: +List<G.Tile>) -> +List<G.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      bare(t) <> bares(r)

def barem(t: Maybe<&2, G.Tile>) -> Maybe<&2, G.Tile>:
  match t:
    case None{}:
      None{}
    case Some{x}:
      Some{bare(x)}

def spotm(s: Maybe<&2, G.Spot>) -> Maybe<&2, G.Spot>:
  match s:
    case None{}:
      None{}
    case Some{G.Spot{k, t}}:
      Some{G.Spot{k, bare(t)}}

def get_bare(ts: +List<G.Tile>, k: Nat) -> {List.get(&2, G.Tile, bares(ts), k) == barem(List.get(&2, G.Tile, ts, k)) : Maybe<&2, G.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{t, r}:
      match k:
        case 0n:
          {==}
        case 1n+j:
          get_bare(r, j)

def tile_at_bare(ts: +List<G.Tile>, i: Maybe<&2, Nat>) -> {G.tile_at(bares(ts), i) == barem(G.tile_at(ts, i)) : Maybe<&2, G.Tile>}:
  match i:
    case None{}:
      {==}
    case Some{k}:
      get_bare(ts, k)

def length_bare(ts: +List<G.Tile>) -> {List.length(&2, G.Tile, bares(ts)) == List.length(&2, G.Tile, ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{t, r}:
      %length_bare(r) : {1n+List.length(&2, G.Tile, bares(r)) == 1n+_ : Nat}
      {==}

# ---- The functions, one by one ----

def covers_bare(+t: G.Tile, +x: Nat, +y: Nat) ->
    {G.covers(bare(t), x, y) == G.covers(t, x, y) : Bool}:
  match t:
    case G.Tile{+b, +tx, +ty, +rot, +item, +to, +links}:
      {==}

def hit_bare(yes: Bool, k: Nat, t: G.Tile, -f: Maybe<&2, G.Spot>, -g: Maybe<&2, G.Spot>, h: {f == spotm(g) : Maybe<&2, G.Spot>}) ->
    {G.hit(yes, k, bare(t), u => f) == spotm(G.hit(yes, k, t, u => g)) : Maybe<&2, G.Spot>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      h

def find_bare(ts: +List<G.Tile>, +k: Nat, +x: Nat, +y: Nat) -> {G.find(bares(ts), k, x, y) == spotm(G.find(ts, k, x, y)) : Maybe<&2, G.Spot>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %covers_bare(t, x, y) : {G.find(bares(t <> r), k, x, y) == spotm(G.hit(_, k, t, u => G.find(r, 1n+k, x, y))) : Maybe<&2, G.Spot>}
      hit_bare(G.covers(bare(t), x, y), k, t, G.find(bares(r), 1n+k, x, y), G.find(r, 1n+k, x, y), find_bare(r, 1n+k, x, y))

def entry_kind_bare(+s: Maybe<&2, G.Spot>, +from: Game.Rot, +rate: Rate.Rate) ->
    {G.entry_kind(spotm(s), from, rate) == G.entry_kind(s, from, rate) : G.Entry}:
  match s:
    case None{}:
      {==}
    case Some{G.Spot{+k, G.Tile{+b, +x, +y, +rot, +item, +to, +links}}}:
      {==}

def spot_index_bare(+s: Maybe<&2, G.Spot>) ->
    {G.spot_index(spotm(s)) == G.spot_index(s) : Maybe<&2, Nat>}:
  match s:
    case None{}:
      {==}
    case Some{G.Spot{+k, +t}}:
      {==}

def led_bare(+e: G.Entry, +s: Maybe<&2, G.Spot>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: Nat, +rate: Rate.Rate) ->
    {G.led(e, spotm(s), k, x, y, from, item, rate) == G.led(e, s, k, x, y, from, item, rate) : G.Led}:
  match e:
    case G.Direct{}:
      %spot_index_bare(s) : {G.led(G.Direct{}, spotm(s), k, x, y, from, item, rate) == G.Led{None{}, G.Lead{item, _, B.ahead(x, y, from, 1n), B.back(from), rate}, False{}} : G.Led}
      {==}
    case G.Pushed{+b}:
      {==}
    case G.Beamed{+b}:
      {==}

def leads_bare(+ins: +List<G.Inlet>, +tiles: +List<G.Tile>, +k: Nat) ->
    {G.leads(ins, bares(tiles), k) == G.leads(ins, tiles, k) : G.Leads}:
  match ins:
    case Nil{}:
      {==}
    case Con{G.Inlet{+x, +y, +from, +item, +rate}, +rest}:
      %entry_kind_bare(G.find(tiles, 0n, 4n+x, 4n+y), from, rate) : {G.leads(Con{G.Inlet{x, y, from, item, rate}, rest}, bares(tiles), k) == G.join(G.led(_, G.find(tiles, 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, from, item, rate), k, G.leads(rest, tiles, G.next(G.led(G.entry_kind(G.find(tiles, 0n, 4n+x, 4n+y), from, rate), G.find(tiles, 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, from, item, rate), k))) : G.Leads}
      %find_bare(tiles, 0n, 4n+x, 4n+y) : {G.leads(Con{G.Inlet{x, y, from, item, rate}, rest}, bares(tiles), k) == G.join(G.led(G.entry_kind(_, from, rate), G.find(tiles, 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, from, item, rate), k, G.leads(rest, tiles, G.next(G.led(G.entry_kind(G.find(tiles, 0n, 4n+x, 4n+y), from, rate), G.find(tiles, 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, from, item, rate), k))) : G.Leads}
      %led_bare(G.entry_kind(G.find(bares(tiles), 0n, 4n+x, 4n+y), from, rate), G.find(tiles, 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, from, item, rate) : {G.leads(Con{G.Inlet{x, y, from, item, rate}, rest}, bares(tiles), k) == G.join(_, k, G.leads(rest, tiles, G.next(G.led(G.entry_kind(G.find(tiles, 0n, 4n+x, 4n+y), from, rate), G.find(tiles, 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, from, item, rate), k))) : G.Leads}
      %find_bare(tiles, 0n, 4n+x, 4n+y) : {G.leads(Con{G.Inlet{x, y, from, item, rate}, rest}, bares(tiles), k) == G.join(G.led(G.entry_kind(G.find(bares(tiles), 0n, 4n+x, 4n+y), from, rate), _, k, 4n+x, 4n+y, from, item, rate), k, G.leads(rest, tiles, G.next(G.led(G.entry_kind(G.find(tiles, 0n, 4n+x, 4n+y), from, rate), G.find(tiles, 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, from, item, rate), k))) : G.Leads}
      %entry_kind_bare(G.find(tiles, 0n, 4n+x, 4n+y), from, rate) : {G.leads(Con{G.Inlet{x, y, from, item, rate}, rest}, bares(tiles), k) == G.join(G.led(G.entry_kind(G.find(bares(tiles), 0n, 4n+x, 4n+y), from, rate), G.find(bares(tiles), 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, from, item, rate), k, G.leads(rest, tiles, G.next(G.led(_, G.find(tiles, 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, from, item, rate), k))) : G.Leads}
      %find_bare(tiles, 0n, 4n+x, 4n+y) : {G.leads(Con{G.Inlet{x, y, from, item, rate}, rest}, bares(tiles), k) == G.join(G.led(G.entry_kind(G.find(bares(tiles), 0n, 4n+x, 4n+y), from, rate), G.find(bares(tiles), 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, from, item, rate), k, G.leads(rest, tiles, G.next(G.led(G.entry_kind(_, from, rate), G.find(tiles, 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, from, item, rate), k))) : G.Leads}
      %led_bare(G.entry_kind(G.find(bares(tiles), 0n, 4n+x, 4n+y), from, rate), G.find(tiles, 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, from, item, rate) : {G.leads(Con{G.Inlet{x, y, from, item, rate}, rest}, bares(tiles), k) == G.join(G.led(G.entry_kind(G.find(bares(tiles), 0n, 4n+x, 4n+y), from, rate), G.find(bares(tiles), 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, from, item, rate), k, G.leads(rest, tiles, G.next(_, k))) : G.Leads}
      %find_bare(tiles, 0n, 4n+x, 4n+y) : {G.leads(Con{G.Inlet{x, y, from, item, rate}, rest}, bares(tiles), k) == G.join(G.led(G.entry_kind(G.find(bares(tiles), 0n, 4n+x, 4n+y), from, rate), G.find(bares(tiles), 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, from, item, rate), k, G.leads(rest, tiles, G.next(G.led(G.entry_kind(G.find(bares(tiles), 0n, 4n+x, 4n+y), from, rate), _, k, 4n+x, 4n+y, from, item, rate), k))) : G.Leads}
      %leads_bare(rest, tiles, G.next(G.led(G.entry_kind(G.find(bares(tiles), 0n, 4n+x, 4n+y), from, rate), G.find(bares(tiles), 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, from, item, rate), k)) : {G.leads(Con{G.Inlet{x, y, from, item, rate}, rest}, bares(tiles), k) == G.join(G.led(G.entry_kind(G.find(bares(tiles), 0n, 4n+x, 4n+y), from, rate), G.find(bares(tiles), 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, from, item, rate), k, _) : G.Leads}
      {==}

def faces_out_bare(+s: Maybe<&2, G.Spot>, +dir: Game.Rot) ->
    {G.faces_out(spotm(s), dir) == G.faces_out(s, dir) : Bool}:
  match s:
    case None{}:
      {==}
    case Some{G.Spot{+k, G.Tile{+b, +x, +y, +rot, +item, +to, +links}}}:
      {==}

def drains_bare(+outs: +List<P.Outlet>, +tiles: +List<G.Tile>) ->
    {G.drains(outs, bares(tiles)) == G.drains(outs, tiles) : G.Drains}:
  match outs:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +dir}, +rest}:
      %faces_out_bare(G.find(tiles, 0n, 4n+x, 4n+y), dir) : {G.drains(Con{P.Outlet{x, y, dir}, rest}, bares(tiles)) == G.drain(_, 4n+x, 4n+y, dir, G.drains(rest, tiles)) : G.Drains}
      %find_bare(tiles, 0n, 4n+x, 4n+y) : {G.drains(Con{P.Outlet{x, y, dir}, rest}, bares(tiles)) == G.drain(G.faces_out(_, dir), 4n+x, 4n+y, dir, G.drains(rest, tiles)) : G.Drains}
      %drains_bare(rest, tiles) : {G.drains(Con{P.Outlet{x, y, dir}, rest}, bares(tiles)) == G.drain(G.faces_out(G.find(bares(tiles), 0n, 4n+x, 4n+y), dir), 4n+x, 4n+y, dir, _) : G.Drains}
      {==}

def is_node_spot_bare(+s: Maybe<&2, G.Spot>) ->
    {G.is_node_spot(spotm(s)) == G.is_node_spot(s) : Maybe<&2, Nat>}:
  match s:
    case None{}:
      {==}
    case Some{G.Spot{+k, G.Tile{+b, +x, +y, +rot, +item, +to, +links}}}:
      {==}

def grid_nodes_bare(+gs: +List<Game.Link>, +tiles: +List<G.Tile>) ->
    {G.grid_nodes(gs, bares(tiles)) == G.grid_nodes(gs, tiles) : +List<Nat>}:
  match gs:
    case Nil{}:
      {==}
    case Con{Game.Link{+x, +y}, +rest}:
      %is_node_spot_bare(G.find(tiles, 0n, 4n+x, 4n+y)) : {G.grid_nodes(Con{Game.Link{x, y}, rest}, bares(tiles)) == B.cons_some(_, G.grid_nodes(rest, tiles)) : +List<Nat>}
      %find_bare(tiles, 0n, 4n+x, 4n+y) : {G.grid_nodes(Con{Game.Link{x, y}, rest}, bares(tiles)) == B.cons_some(G.is_node_spot(_), G.grid_nodes(rest, tiles)) : +List<Nat>}
      %grid_nodes_bare(rest, tiles) : {G.grid_nodes(Con{Game.Link{x, y}, rest}, bares(tiles)) == B.cons_some(G.is_node_spot(G.find(bares(tiles), 0n, 4n+x, 4n+y)), _) : +List<Nat>}
      {==}

def tlen_bare(ts: +List<G.Tile>) -> {G.tlen(bares(ts)) == G.tlen(ts) : Nat}:
  length_bare(ts)

def touching_bare(+p: G.Tile, +q: G.Tile) ->
    {G.touching(bare(p), bare(q)) == G.touching(p, q) : Maybe<&2, Game.Rot>}:
  match p:
    case G.Tile{+pb, +px, +py, +pr, +pi, +pt, +pl}:
      match q:
        case G.Tile{+qb, +qx, +qy, +qr, +qi, +qt, +ql}:
          {==}

def near_bare(+qs: +List<G.Tile>, +k: Nat, +p: G.Tile) ->
    {G.near(bares(qs), k, bare(p)) == G.near(qs, k, p) : +List<B.Way>}:
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +rest}:
      %touching_bare(p, q) : {G.near(bares(Con{q, rest}), k, bare(p)) == B.way_if(_, k, G.near(rest, 1n+k, p)) : +List<B.Way>}
      %near_bare(rest, 1n+k, p) : {G.near(bares(Con{q, rest}), k, bare(p)) == B.way_if(G.touching(bare(p), bare(q)), k, _) : +List<B.Way>}
      {==}

def link_hit_bare(+s: Maybe<&2, G.Spot>, +b: G.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat) ->
    {G.link_hit(spotm(s), b, x, y, tx, ty) == G.link_hit(s, b, x, y, tx, ty) : Maybe<&2, B.Way>}:
  match s:
    case None{}:
      {==}
    case Some{G.Spot{+k, G.Tile{+qb, +qx, +qy, +qrot, +qitem, +qto, +qlinks}}}:
      {==}

def link_way_bare(+places: +List<G.Tile>, +t: G.Tile) ->
    {G.link_way(bares(places), bare(t)) == G.link_way(places, t) : Maybe<&2, B.Way>}:
  match t:
    case G.Tile{+b, +x, +y, +rot, +item, +to, +links}:
      match to:
        case None{}:
          {==}
        case Some{Game.Link{+tx, +ty}}:
          %link_hit_bare(G.find(places, 0n, tx, ty), b, x, y, tx, ty) : {G.link_way(bares(places), bare(G.Tile{b, x, y, rot, item, to, links})) == _ : Maybe<&2, B.Way>}
          %find_bare(places, 0n, tx, ty) : {G.link_way(bares(places), bare(G.Tile{b, x, y, rot, item, to, links})) == G.link_hit(_, b, x, y, tx, ty) : Maybe<&2, B.Way>}
          {==}

def any_comes_bare(+ps: +List<G.Tile>, +places: +List<G.Tile>, +i: Nat, +d: Game.Rot) ->
    {G.any_comes(bares(ps), bares(places), i, d) == G.any_comes(ps, places, i, d) : Bool}:
  match ps:
    case Nil{}:
      {==}
    case Con{+p, +rest}:
      %link_way_bare(places, p) : {G.any_comes(bares(Con{p, rest}), bares(places), i, d) == B.comes(_, i, d) || G.any_comes(rest, places, i, d) : Bool}
      %any_comes_bare(rest, places, i, d) : {G.any_comes(bares(Con{p, rest}), bares(places), i, d) == B.comes(G.link_way(bares(places), bare(p)), i, d) || _ : Bool}
      {==}

def open_sides_bare(+places: +List<G.Tile>, +i: Nat) ->
    {G.open_sides(bares(places), i) == G.open_sides(places, i) : B.Sides}:
  %any_comes_bare(places, places, i, Game.East{}) : {G.open_sides(bares(places), i) == B.Sides{Bool.not(_), Bool.not(G.any_comes(places, places, i, Game.North{})), Bool.not(G.any_comes(places, places, i, Game.West{})), Bool.not(G.any_comes(places, places, i, Game.South{}))} : B.Sides}
  %any_comes_bare(places, places, i, Game.North{}) : {G.open_sides(bares(places), i) == B.Sides{Bool.not(G.any_comes(bares(places), bares(places), i, Game.East{})), Bool.not(_), Bool.not(G.any_comes(places, places, i, Game.West{})), Bool.not(G.any_comes(places, places, i, Game.South{}))} : B.Sides}
  %any_comes_bare(places, places, i, Game.West{}) : {G.open_sides(bares(places), i) == B.Sides{Bool.not(G.any_comes(bares(places), bares(places), i, Game.East{})), Bool.not(G.any_comes(bares(places), bares(places), i, Game.North{})), Bool.not(_), Bool.not(G.any_comes(places, places, i, Game.South{}))} : B.Sides}
  %any_comes_bare(places, places, i, Game.South{}) : {G.open_sides(bares(places), i) == B.Sides{Bool.not(G.any_comes(bares(places), bares(places), i, Game.East{})), Bool.not(G.any_comes(bares(places), bares(places), i, Game.North{})), Bool.not(G.any_comes(bares(places), bares(places), i, Game.West{})), Bool.not(_)} : B.Sides}
  {==}

def block_of_bare(+t: G.Tile) ->
    {G.block_of(bare(t)) == G.block_of(t) : G.Block}:
  match t:
    case G.Tile{+b, +x, +y, +rot, +item, +to, +links}:
      {==}

def near_power_bare(+p: G.Tile, +q: G.Tile) ->
    {G.near_power(bare(p), bare(q)) == G.near_power(p, q) : Bool}:
  %touching_bare(p, q) : {G.near_power(bare(p), bare(q)) == B.is_side(_) && (G.has_power(G.block_of(p)) && (G.has_power(G.block_of(q)) && (G.is_node(G.block_of(p)) || G.is_node(G.block_of(q))))) : Bool}
  %block_of_bare(p) : {G.near_power(bare(p), bare(q)) == B.is_side(G.touching(bare(p), bare(q))) && (G.has_power(_) && (G.has_power(G.block_of(q)) && (G.is_node(G.block_of(p)) || G.is_node(G.block_of(q))))) : Bool}
  %block_of_bare(q) : {G.near_power(bare(p), bare(q)) == B.is_side(G.touching(bare(p), bare(q))) && (G.has_power(G.block_of(bare(p))) && (G.has_power(_) && (G.is_node(G.block_of(p)) || G.is_node(G.block_of(q))))) : Bool}
  %block_of_bare(p) : {G.near_power(bare(p), bare(q)) == B.is_side(G.touching(bare(p), bare(q))) && (G.has_power(G.block_of(bare(p))) && (G.has_power(G.block_of(bare(q))) && (G.is_node(_) || G.is_node(G.block_of(q))))) : Bool}
  %block_of_bare(q) : {G.near_power(bare(p), bare(q)) == B.is_side(G.touching(bare(p), bare(q))) && (G.has_power(G.block_of(bare(p))) && (G.has_power(G.block_of(bare(q))) && (G.is_node(G.block_of(bare(p))) || G.is_node(_)))) : Bool}
  {==}

def any_on_bare(+ps: +List<G.Tile>, +on: +List<Bool>, +k: Nat, +pi: G.Tile, +mine: +List<Nat>) ->
    {G.any_on(bares(ps), on, k, bare(pi), mine) == G.any_on(ps, on, k, pi, mine) : Bool}:
  match ps on:
    case Con{+pj, +rest} Con{+o, +os}:
      %near_power_bare(pi, pj) : {G.any_on(bares(Con{pj, rest}), Con{o, os}, k, bare(pi), mine) == (o && (B.has_nat(mine, k) || _)) || G.any_on(rest, os, 1n+k, pi, mine) : Bool}
      %any_on_bare(rest, os, 1n+k, pi, mine) : {G.any_on(bares(Con{pj, rest}), Con{o, os}, k, bare(pi), mine) == (o && (B.has_nat(mine, k) || G.near_power(bare(pi), bare(pj)))) || _ : Bool}
      {==}
    case Nil{} +o:
      {==}
    case Con{+t, +r} Nil{}:
      {==}

def round_bare(+ps: +List<G.Tile>, +old: +List<Bool>, +k: Nat, +places: +List<G.Tile>, +on: +List<Bool>, +rs: +List<B.Row>) ->
    {G.round(bares(ps), old, k, bares(places), on, rs) == G.round(ps, old, k, places, on, rs) : +List<Bool>}:
  match ps old:
    case Con{+p, +rest} Con{+o, +os}:
      %any_on_bare(places, on, 0n, p, B.row_at(rs, k)) : {G.round(bares(Con{p, rest}), Con{o, os}, k, bares(places), on, rs) == (o || _) <> G.round(rest, os, 1n+k, places, on, rs) : +List<Bool>}
      %round_bare(rest, os, 1n+k, places, on, rs) : {G.round(bares(Con{p, rest}), Con{o, os}, k, bares(places), on, rs) == (o || G.any_on(bares(places), on, 0n, bare(p), B.row_at(rs, k))) <> _ : +List<Bool>}
      {==}
    case Nil{} +o:
      {==}
    case Con{+t, +r} Nil{}:
      {==}

def spread_bare(+fuel: Nat, +places: +List<G.Tile>, +rs: +List<B.Row>, +on: +List<Bool>) ->
    {G.spread(fuel, bares(places), rs, on) == G.spread(fuel, places, rs, on) : +List<Bool>}:
  match fuel:
    case 0n:
      {==}
    case 1n+f:
      %round_bare(places, on, 0n, places, on, rs) : {G.spread(1n+f, bares(places), rs, on) == G.spread(f, places, rs, _) : +List<Bool>}
      %spread_bare(f, places, rs, G.round(bares(places), on, 0n, bares(places), on, rs)) : {G.spread(1n+f, bares(places), rs, on) == _ : +List<Bool>}
      {==}

def members_bare(+ps: +List<G.Tile>) ->
    {G.members(bares(ps)) == G.members(ps) : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      %block_of_bare(t) : {G.members(bares(Con{t, rest})) == Nat.add(M.ones(G.has_power(_)), G.members(rest)) : Nat}
      %members_bare(rest) : {G.members(bares(Con{t, rest})) == Nat.add(M.ones(G.has_power(G.block_of(bare(t)))), _) : Nat}
      {==}

def lit_first_bare(+ps: +List<G.Tile>, +k: Nat, +nodes: +List<Nat>, +own: +List<Nat>, +rs: +List<B.Row>) ->
    {G.lit_first(bares(ps), k, nodes, own, rs) == G.lit_first(ps, k, nodes, own, rs) : +List<Bool>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      %block_of_bare(t) : {G.lit_first(bares(Con{t, rest}), k, nodes, own, rs) == ((B.has_nat(nodes, k) && Nat.is_lt(B.rlen(B.row_at(rs, k)), G.slots(_))) || B.has_nat(own, k)) <> G.lit_first(rest, 1n+k, nodes, own, rs) : +List<Bool>}
      %lit_first_bare(rest, 1n+k, nodes, own, rs) : {G.lit_first(bares(Con{t, rest}), k, nodes, own, rs) == ((B.has_nat(nodes, k) && Nat.is_lt(B.rlen(B.row_at(rs, k)), G.slots(G.block_of(bare(t))))) || B.has_nat(own, k)) <> _ : +List<Bool>}
      {==}

def belt_facing_bare(+t: Maybe<&2, G.Tile>, +rot: Game.Rot) ->
    {G.belt_facing(barem(t), rot) == G.belt_facing(t, rot) : Bool}:
  match t:
    case None{}:
      {==}
    case Some{G.Tile{+b, +x, +y, +r, +item, +to, +links}}:
      {==}

def track_bare(+speed: U32, +armored: Bool, +rot: Game.Rot, +front: Maybe<&2, Nat>, +places: +List<G.Tile>) ->
    {G.track(speed, armored, rot, front, bares(places)) == G.track(speed, armored, rot, front, places) : G.Part}:
  %belt_facing_bare(G.tile_at(places, front), rot) : {G.track(speed, armored, rot, front, bares(places)) == G.Track{speed, armored, rot, front, _} : G.Part}
  %tile_at_bare(places, front) : {G.track(speed, armored, rot, front, bares(places)) == G.Track{speed, armored, rot, front, G.belt_facing(_, rot)} : G.Part}
  {==}

def part_of_bare(+b: G.Block, +rot: Game.Rot, +item: Maybe<&2, Nat>, +t: G.Tile, +r: G.Recipe, +timing: M.Timing, +places: +List<G.Tile>, +i: Nat, +on: Bool, +ws: +List<B.Way>) ->
    {G.part_of(b, rot, item, bare(t), r, timing, bares(places), i, on, ws) == G.part_of(b, rot, item, t, r, timing, places, i, on, ws) : G.Part}:
  match b:
    case G.Factory{+k}:
      {==}
    case G.Conveyor{}:
      %track_bare(18790482, False{}, rot, B.pick4(B.four(ws), rot), places) : {G.part_of(G.Conveyor{}, rot, item, bare(t), r, timing, bares(places), i, on, ws) == _ : G.Part}
      {==}
    case G.Titanium{}:
      %track_bare(43003360, False{}, rot, B.pick4(B.four(ws), rot), places) : {G.part_of(G.Titanium{}, rot, item, bare(t), r, timing, bares(places), i, on, ws) == _ : G.Part}
      {==}
    case G.Armored{}:
      %track_bare(43003360, True{}, rot, B.pick4(B.four(ws), rot), places) : {G.part_of(G.Armored{}, rot, item, bare(t), r, timing, bares(places), i, on, ws) == _ : G.Part}
      {==}
    case G.Junction{}:
      {==}
    case G.Bridge{}:
      %link_way_bare(places, t) : {G.part_of(G.Bridge{}, rot, item, bare(t), r, timing, bares(places), i, on, ws) == G.Span{False{}, on, _, G.open_sides(places, i), ws} : G.Part}
      %open_sides_bare(places, i) : {G.part_of(G.Bridge{}, rot, item, bare(t), r, timing, bares(places), i, on, ws) == G.Span{False{}, on, G.link_way(bares(places), bare(t)), _, ws} : G.Part}
      {==}
    case G.Phase{}:
      %link_way_bare(places, t) : {G.part_of(G.Phase{}, rot, item, bare(t), r, timing, bares(places), i, on, ws) == G.Span{True{}, on, _, G.open_sides(places, i), ws} : G.Part}
      %open_sides_bare(places, i) : {G.part_of(G.Phase{}, rot, item, bare(t), r, timing, bares(places), i, on, ws) == G.Span{True{}, on, G.link_way(bares(places), bare(t)), _, ws} : G.Part}
      {==}
    case G.Sorter{}:
      {==}
    case G.Inverted{}:
      {==}
    case G.Overflow{}:
      {==}
    case G.Underflow{}:
      {==}
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Unloader{}:
      {==}
    case G.Void{}:
      {==}
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Plastanium{}:
      {==}
    case G.Driver{}:
      {==}

def rot_of_bare(+t: G.Tile) ->
    {G.rot_of(bare(t)) == G.rot_of(t) : Game.Rot}:
  match t:
    case G.Tile{+b, +x, +y, +rot, +item, +to, +links}:
      {==}

def set_of_bare(+t: G.Tile) ->
    {G.set_of(bare(t)) == G.set_of(t) : Maybe<&2, Nat>}:
  match t:
    case G.Tile{+b, +x, +y, +rot, +item, +to, +links}:
      {==}

def parts_bare(+ps: +List<G.Tile>, +k: Nat, +r: G.Recipe, +places: +List<G.Tile>, +timing: M.Timing, +on: +List<Bool>, +orders: +List<B.Row>) ->
    {G.parts(bares(ps), k, r, bares(places), timing, on, orders) == G.parts(ps, k, r, places, timing, on, orders) : +List<G.Part>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      %block_of_bare(t) : {G.parts(bares(Con{t, rest}), k, r, bares(places), timing, on, orders) == G.part_of(_, G.rot_of(t), G.set_of(t), t, r, timing, places, k, B.bool_at(on, k), B.permute(B.row_at(orders, k), G.near(places, 0n, t))) <> G.parts(rest, 1n+k, r, places, timing, on, orders) : +List<G.Part>}
      %rot_of_bare(t) : {G.parts(bares(Con{t, rest}), k, r, bares(places), timing, on, orders) == G.part_of(G.block_of(bare(t)), _, G.set_of(t), t, r, timing, places, k, B.bool_at(on, k), B.permute(B.row_at(orders, k), G.near(places, 0n, t))) <> G.parts(rest, 1n+k, r, places, timing, on, orders) : +List<G.Part>}
      %set_of_bare(t) : {G.parts(bares(Con{t, rest}), k, r, bares(places), timing, on, orders) == G.part_of(G.block_of(bare(t)), G.rot_of(bare(t)), _, t, r, timing, places, k, B.bool_at(on, k), B.permute(B.row_at(orders, k), G.near(places, 0n, t))) <> G.parts(rest, 1n+k, r, places, timing, on, orders) : +List<G.Part>}
      %near_bare(places, 0n, t) : {G.parts(bares(Con{t, rest}), k, r, bares(places), timing, on, orders) == G.part_of(G.block_of(bare(t)), G.rot_of(bare(t)), G.set_of(bare(t)), t, r, timing, places, k, B.bool_at(on, k), B.permute(B.row_at(orders, k), _)) <> G.parts(rest, 1n+k, r, places, timing, on, orders) : +List<G.Part>}
      %part_of_bare(G.block_of(bare(t)), G.rot_of(bare(t)), G.set_of(bare(t)), t, r, timing, places, k, B.bool_at(on, k), B.permute(B.row_at(orders, k), G.near(bares(places), 0n, bare(t)))) : {G.parts(bares(Con{t, rest}), k, r, bares(places), timing, on, orders) == _ <> G.parts(rest, 1n+k, r, places, timing, on, orders) : +List<G.Part>}
      %parts_bare(rest, 1n+k, r, places, timing, on, orders) : {G.parts(bares(Con{t, rest}), k, r, bares(places), timing, on, orders) == G.part_of(G.block_of(bare(t)), G.rot_of(bare(t)), G.set_of(bare(t)), bare(t), r, timing, bares(places), k, B.bool_at(on, k), B.permute(B.row_at(orders, k), G.near(bares(places), 0n, bare(t)))) <> _ : +List<G.Part>}
      {==}

def cells_bare(+ps: +List<G.Tile>, +k: Nat, +r: G.Recipe, +places: +List<G.Tile>, +orders: +List<B.Row>, +used: +List<B.Row>) ->
    {G.cells(bares(ps), k, r, bares(places), orders, used) == G.cells(ps, k, r, places, orders, used) : +List<G.Cell>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      %block_of_bare(t) : {G.cells(bares(Con{t, rest}), k, r, bares(places), orders, used) == G.fresh(_, G.rot_of(t), r, B.permute(B.row_at(orders, k), G.near(places, 0n, t)), B.row_at(used, k)) <> G.cells(rest, 1n+k, r, places, orders, used) : +List<G.Cell>}
      %rot_of_bare(t) : {G.cells(bares(Con{t, rest}), k, r, bares(places), orders, used) == G.fresh(G.block_of(bare(t)), _, r, B.permute(B.row_at(orders, k), G.near(places, 0n, t)), B.row_at(used, k)) <> G.cells(rest, 1n+k, r, places, orders, used) : +List<G.Cell>}
      %near_bare(places, 0n, t) : {G.cells(bares(Con{t, rest}), k, r, bares(places), orders, used) == G.fresh(G.block_of(bare(t)), G.rot_of(bare(t)), r, B.permute(B.row_at(orders, k), _), B.row_at(used, k)) <> G.cells(rest, 1n+k, r, places, orders, used) : +List<G.Cell>}
      %cells_bare(rest, 1n+k, r, places, orders, used) : {G.cells(bares(Con{t, rest}), k, r, bares(places), orders, used) == G.fresh(G.block_of(bare(t)), G.rot_of(bare(t)), r, B.permute(B.row_at(orders, k), G.near(bares(places), 0n, bare(t))), B.row_at(used, k)) <> _ : +List<G.Cell>}
      {==}

def order_bare(+ps: +List<G.Tile>, +k: Nat) ->
    {G.order(bares(ps), k) == G.order(ps, k) : +List<Nat>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      %block_of_bare(t) : {G.order(bares(Con{t, rest}), k) == B.cons_nat(G.updates(_), k, G.order(rest, 1n+k)) : +List<Nat>}
      %order_bare(rest, 1n+k) : {G.order(bares(Con{t, rest}), k) == B.cons_nat(G.updates(G.block_of(bare(t))), k, _) : +List<Nat>}
      {==}

def overlap_bare(+p: G.Tile, +q: G.Tile) ->
    {G.overlap(bare(p), bare(q)) == G.overlap(p, q) : Bool}:
  match p:
    case G.Tile{+pb, +px, +py, +pr, +pi, +pt, +pl}:
      match q:
        case G.Tile{+qb, +qx, +qy, +qr, +qi, +qt, +ql}:
          {==}

def clear_of_bare(+qs: +List<G.Tile>, +p: G.Tile) ->
    {G.clear_of(bares(qs), bare(p)) == G.clear_of(qs, p) : Bool}:
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +rest}:
      %overlap_bare(p, q) : {G.clear_of(bares(Con{q, rest}), bare(p)) == Bool.not(_) && G.clear_of(rest, p) : Bool}
      %clear_of_bare(rest, p) : {G.clear_of(bares(Con{q, rest}), bare(p)) == Bool.not(G.overlap(bare(p), bare(q))) && _ : Bool}
      {==}

def apart_bare(+ps: +List<G.Tile>) ->
    {G.apart(bares(ps)) == G.apart(ps) : Bool}:
  match ps:
    case Nil{}:
      {==}
    case Con{+p, +rest}:
      %clear_of_bare(rest, p) : {G.apart(bares(Con{p, rest})) == _ && G.apart(rest) : Bool}
      %apart_bare(rest) : {G.apart(bares(Con{p, rest})) == G.clear_of(bares(rest), bare(p)) && _ : Bool}
      {==}

def idle_driver_bare(+t: G.Tile) ->
    {G.idle_driver(bare(t)) == G.idle_driver(t) : Bool}:
  match t:
    case G.Tile{+b, +x, +y, +rot, +item, +to, +links}:
      {==}

def all_modelled_bare(+ts: +List<G.Tile>) ->
    {G.all_modelled(bares(ts)) == G.all_modelled(ts) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      %block_of_bare(t) : {G.all_modelled(bares(Con{t, rest})) == (G.modelled(_) || G.idle_driver(t)) && G.all_modelled(rest) : Bool}
      %idle_driver_bare(t) : {G.all_modelled(bares(Con{t, rest})) == (G.modelled(G.block_of(bare(t))) || _) && G.all_modelled(rest) : Bool}
      %all_modelled_bare(rest) : {G.all_modelled(bares(Con{t, rest})) == (G.modelled(G.block_of(bare(t))) || G.idle_driver(bare(t))) && _ : Bool}
      {==}

def rings_bare(+ps: +List<G.Tile>, +k: Nat, +places: +List<G.Tile>, +orders: +List<B.Row>) ->
    {G.rings(bares(ps), k, bares(places), orders) == G.rings(ps, k, places, orders) : +List<B.Ring>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      %near_bare(places, 0n, t) : {G.rings(bares(Con{t, rest}), k, bares(places), orders) == B.Ring{B.permute(B.row_at(orders, k), _)} <> G.rings(rest, 1n+k, places, orders) : +List<B.Ring>}
      %rings_bare(rest, 1n+k, places, orders) : {G.rings(bares(Con{t, rest}), k, bares(places), orders) == B.Ring{B.permute(B.row_at(orders, k), G.near(bares(places), 0n, bare(t)))} <> _ : +List<B.Ring>}
      {==}

def tray_tile_bare(+t: Maybe<&2, G.Tile>) ->
    {G.tray_tile(barem(t)) == G.tray_tile(t) : Bool}:
  match t:
    case None{}:
      {==}
    case Some{G.Tile{+b, +x, +y, +rot, +item, +to, +links}}:
      {==}

def is_tray_bare(+places: +List<G.Tile>, +k: Maybe<&2, Nat>) ->
    {G.is_tray(bares(places), k) == G.is_tray(places, k) : Bool}:
  %tray_tile_bare(G.tile_at(places, k)) : {G.is_tray(bares(places), k) == _ : Bool}
  %tile_at_bare(places, k) : {G.is_tray(bares(places), k) == G.tray_tile(_) : Bool}
  {==}

def rot_get_bare(+t: Maybe<&2, G.Tile>) ->
    {G.rot_get(barem(t)) == G.rot_get(t) : Game.Rot}:
  match t:
    case None{}:
      {==}
    case Some{G.Tile{+b, +x, +y, +rot, +item, +to, +links}}:
      {==}

def rot_at_bare(+places: +List<G.Tile>, +k: Maybe<&2, Nat>) ->
    {G.rot_at(bares(places), k) == G.rot_at(places, k) : Game.Rot}:
  %rot_get_bare(G.tile_at(places, k)) : {G.rot_at(bares(places), k) == _ : Game.Rot}
  %tile_at_bare(places, k) : {G.rot_at(bares(places), k) == G.rot_get(_) : Game.Rot}
  {==}

def blend_back_bare(+places: +List<G.Tile>, +docks: +List<B.Dock>, +o: Maybe<&2, Nat>, +rot: Game.Rot) ->
    {G.blend_back(bares(places), docks, o, rot) == G.blend_back(places, docks, o, rot) : Bool}:
  %is_tray_bare(places, o) : {G.blend_back(bares(places), docks, o, rot) == _ && (B.unloads(B.dock_at(docks, o)) || B.turned(G.rot_at(places, o), rot)) : Bool}
  %rot_at_bare(places, o) : {G.blend_back(bares(places), docks, o, rot) == G.is_tray(bares(places), o) && (B.unloads(B.dock_at(docks, o)) || B.turned(_, rot)) : Bool}
  {==}

def blend_side_bare(+places: +List<G.Tile>, +docks: +List<B.Dock>, +o: Maybe<&2, Nat>, +side: Game.Rot) ->
    {G.blend_side(bares(places), docks, o, side) == G.blend_side(places, docks, o, side) : Bool}:
  %is_tray_bare(places, o) : {G.blend_side(bares(places), docks, o, side) == _ && (Bool.not(B.unloads(B.dock_at(docks, o))) && B.turned(G.rot_at(places, o), B.back(side))) : Bool}
  %rot_at_bare(places, o) : {G.blend_side(bares(places), docks, o, side) == G.is_tray(bares(places), o) && (Bool.not(B.unloads(B.dock_at(docks, o))) && B.turned(_, B.back(side))) : Bool}
  {==}

def faced_bare(+ws: +List<B.Way>, +places: +List<G.Tile>, +placed: Nat) ->
    {G.faced(ws, bares(places), placed) == G.faced(ws, places, placed) : Bool}:
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+to, +dir}, +rest}:
      %is_tray_bare(places, Some{to}) : {G.faced(Con{B.Way{to, dir}, rest}, bares(places), placed) == (Nat.is_lt(to, placed) && (_ && B.turned(G.rot_at(places, Some{to}), B.back(dir)))) || G.faced(rest, places, placed) : Bool}
      %rot_at_bare(places, Some{to}) : {G.faced(Con{B.Way{to, dir}, rest}, bares(places), placed) == (Nat.is_lt(to, placed) && (G.is_tray(bares(places), Some{to}) && B.turned(_, B.back(dir)))) || G.faced(rest, places, placed) : Bool}
      %faced_bare(rest, places, placed) : {G.faced(Con{B.Way{to, dir}, rest}, bares(places), placed) == (Nat.is_lt(to, placed) && (G.is_tray(bares(places), Some{to}) && B.turned(G.rot_at(bares(places), Some{to}), B.back(dir)))) || _ : Bool}
      {==}

def new_dock_bare(+places: +List<G.Tile>, +ws: +List<B.Way>, +rot: Game.Rot, +placed: Nat, +docks: +List<B.Dock>) ->
    {G.new_dock(bares(places), ws, rot, placed, docks) == G.new_dock(places, ws, rot, placed, docks) : B.Dock}:
  %blend_side_bare(places, docks, B.beside(ws, B.right(rot), placed), B.right(rot)) : {G.new_dock(bares(places), ws, rot, placed, docks) == B.choose_dock(Bool.not(_) && Bool.not(G.blend_side(places, docks, B.beside(ws, B.left(rot), placed), B.left(rot))), G.is_tray(places, B.beside(ws, rot, placed)), G.blend_back(places, docks, B.beside(ws, B.back(rot), placed), rot), (Bool.not(G.blend_back(places, docks, B.beside(ws, B.back(rot), placed), rot)) || (G.is_tray(places, B.beside(ws, B.back(rot), placed)) && B.unloads(B.dock_at(docks, B.beside(ws, B.back(rot), placed))))) && Bool.not(G.faced(ws, places, placed))) : B.Dock}
  %blend_side_bare(places, docks, B.beside(ws, B.left(rot), placed), B.left(rot)) : {G.new_dock(bares(places), ws, rot, placed, docks) == B.choose_dock(Bool.not(G.blend_side(bares(places), docks, B.beside(ws, B.right(rot), placed), B.right(rot))) && Bool.not(_), G.is_tray(places, B.beside(ws, rot, placed)), G.blend_back(places, docks, B.beside(ws, B.back(rot), placed), rot), (Bool.not(G.blend_back(places, docks, B.beside(ws, B.back(rot), placed), rot)) || (G.is_tray(places, B.beside(ws, B.back(rot), placed)) && B.unloads(B.dock_at(docks, B.beside(ws, B.back(rot), placed))))) && Bool.not(G.faced(ws, places, placed))) : B.Dock}
  %is_tray_bare(places, B.beside(ws, rot, placed)) : {G.new_dock(bares(places), ws, rot, placed, docks) == B.choose_dock(Bool.not(G.blend_side(bares(places), docks, B.beside(ws, B.right(rot), placed), B.right(rot))) && Bool.not(G.blend_side(bares(places), docks, B.beside(ws, B.left(rot), placed), B.left(rot))), _, G.blend_back(places, docks, B.beside(ws, B.back(rot), placed), rot), (Bool.not(G.blend_back(places, docks, B.beside(ws, B.back(rot), placed), rot)) || (G.is_tray(places, B.beside(ws, B.back(rot), placed)) && B.unloads(B.dock_at(docks, B.beside(ws, B.back(rot), placed))))) && Bool.not(G.faced(ws, places, placed))) : B.Dock}
  %blend_back_bare(places, docks, B.beside(ws, B.back(rot), placed), rot) : {G.new_dock(bares(places), ws, rot, placed, docks) == B.choose_dock(Bool.not(G.blend_side(bares(places), docks, B.beside(ws, B.right(rot), placed), B.right(rot))) && Bool.not(G.blend_side(bares(places), docks, B.beside(ws, B.left(rot), placed), B.left(rot))), G.is_tray(bares(places), B.beside(ws, rot, placed)), _, (Bool.not(G.blend_back(places, docks, B.beside(ws, B.back(rot), placed), rot)) || (G.is_tray(places, B.beside(ws, B.back(rot), placed)) && B.unloads(B.dock_at(docks, B.beside(ws, B.back(rot), placed))))) && Bool.not(G.faced(ws, places, placed))) : B.Dock}
  %blend_back_bare(places, docks, B.beside(ws, B.back(rot), placed), rot) : {G.new_dock(bares(places), ws, rot, placed, docks) == B.choose_dock(Bool.not(G.blend_side(bares(places), docks, B.beside(ws, B.right(rot), placed), B.right(rot))) && Bool.not(G.blend_side(bares(places), docks, B.beside(ws, B.left(rot), placed), B.left(rot))), G.is_tray(bares(places), B.beside(ws, rot, placed)), G.blend_back(bares(places), docks, B.beside(ws, B.back(rot), placed), rot), (Bool.not(_) || (G.is_tray(places, B.beside(ws, B.back(rot), placed)) && B.unloads(B.dock_at(docks, B.beside(ws, B.back(rot), placed))))) && Bool.not(G.faced(ws, places, placed))) : B.Dock}
  %is_tray_bare(places, B.beside(ws, B.back(rot), placed)) : {G.new_dock(bares(places), ws, rot, placed, docks) == B.choose_dock(Bool.not(G.blend_side(bares(places), docks, B.beside(ws, B.right(rot), placed), B.right(rot))) && Bool.not(G.blend_side(bares(places), docks, B.beside(ws, B.left(rot), placed), B.left(rot))), G.is_tray(bares(places), B.beside(ws, rot, placed)), G.blend_back(bares(places), docks, B.beside(ws, B.back(rot), placed), rot), (Bool.not(G.blend_back(bares(places), docks, B.beside(ws, B.back(rot), placed), rot)) || (_ && B.unloads(B.dock_at(docks, B.beside(ws, B.back(rot), placed))))) && Bool.not(G.faced(ws, places, placed))) : B.Dock}
  %faced_bare(ws, places, placed) : {G.new_dock(bares(places), ws, rot, placed, docks) == B.choose_dock(Bool.not(G.blend_side(bares(places), docks, B.beside(ws, B.right(rot), placed), B.right(rot))) && Bool.not(G.blend_side(bares(places), docks, B.beside(ws, B.left(rot), placed), B.left(rot))), G.is_tray(bares(places), B.beside(ws, rot, placed)), G.blend_back(bares(places), docks, B.beside(ws, B.back(rot), placed), rot), (Bool.not(G.blend_back(bares(places), docks, B.beside(ws, B.back(rot), placed), rot)) || (G.is_tray(bares(places), B.beside(ws, B.back(rot), placed)) && B.unloads(B.dock_at(docks, B.beside(ws, B.back(rot), placed))))) && Bool.not(_)) : B.Dock}
  {==}

def enter_bare(+tray: Bool, +to: Nat, +places: +List<G.Tile>, +rings: +List<B.Ring>, +placed: Nat, +stack: +List<B.Frame>, +net: B.Net) ->
    {G.enter(tray, to, bares(places), rings, placed, stack, net) == G.enter(tray, to, places, rings, placed, stack, net) : B.Walk}:
  match tray:
    case False{}:
      {==}
    case True{}:
      %rot_at_bare(places, Some{to}) : {G.enter(True{}, to, bares(places), rings, placed, stack, net) == B.entered(Bool.not(B.same_docks(G.new_dock(places, B.ring_at(rings, to), _, placed, B.docks_of(net)), B.dock_at(B.docks_of(net), Some{to}))), to, G.new_dock(places, B.ring_at(rings, to), G.rot_at(places, Some{to}), placed, B.docks_of(net)), B.ring_at(rings, to), stack, net) : B.Walk}
      %new_dock_bare(places, B.ring_at(rings, to), G.rot_at(bares(places), Some{to}), placed, B.docks_of(net)) : {G.enter(True{}, to, bares(places), rings, placed, stack, net) == B.entered(Bool.not(B.same_docks(_, B.dock_at(B.docks_of(net), Some{to}))), to, G.new_dock(places, B.ring_at(rings, to), G.rot_at(places, Some{to}), placed, B.docks_of(net)), B.ring_at(rings, to), stack, net) : B.Walk}
      %rot_at_bare(places, Some{to}) : {G.enter(True{}, to, bares(places), rings, placed, stack, net) == B.entered(Bool.not(B.same_docks(G.new_dock(bares(places), B.ring_at(rings, to), G.rot_at(bares(places), Some{to}), placed, B.docks_of(net)), B.dock_at(B.docks_of(net), Some{to}))), to, G.new_dock(places, B.ring_at(rings, to), _, placed, B.docks_of(net)), B.ring_at(rings, to), stack, net) : B.Walk}
      %new_dock_bare(places, B.ring_at(rings, to), G.rot_at(bares(places), Some{to}), placed, B.docks_of(net)) : {G.enter(True{}, to, bares(places), rings, placed, stack, net) == B.entered(Bool.not(B.same_docks(G.new_dock(bares(places), B.ring_at(rings, to), G.rot_at(bares(places), Some{to}), placed, B.docks_of(net)), B.dock_at(B.docks_of(net), Some{to}))), to, _, B.ring_at(rings, to), stack, net) : B.Walk}
      {==}

def call_on_bare(+ok: Bool, +to: Nat, +places: +List<G.Tile>, +rings: +List<B.Ring>, +placed: Nat, +stack: +List<B.Frame>, +net: B.Net) ->
    {G.call_on(ok, to, bares(places), rings, placed, stack, net) == G.call_on(ok, to, places, rings, placed, stack, net) : B.Walk}:
  match ok:
    case False{}:
      {==}
    case True{}:
      %enter_bare(True{}, to, places, rings, placed, stack, net) : {G.call_on(True{}, to, bares(places), rings, placed, stack, net) == _ : B.Walk}
      {==}

def told_bare(+to: Nat, +places: +List<G.Tile>, +placed: Nat, +net: B.Net) ->
    {G.told(to, bares(places), placed, net) == G.told(to, places, placed, net) : Bool}:
  %is_tray_bare(places, Some{to}) : {G.told(to, bares(places), placed, net) == Nat.is_lt(to, placed) && (_ && Bool.not(B.bool_at(B.busy_of(net), to) && Bool.not(B.unloads(B.dock_at(B.docks_of(net), Some{to}))))) : Bool}
  {==}

def walk_bare(+fuel: Nat, +stack: +List<B.Frame>, +places: +List<G.Tile>, +rings: +List<B.Ring>, +placed: Nat, +net: B.Net) ->
    {G.walk(fuel, stack, bares(places), rings, placed, net) == G.walk(fuel, stack, places, rings, placed, net) : B.Net}:
  match fuel:
    case 0n:
      match stack:
        case Nil{}:
          {==}
        case Con{+f, +more}:
          {==}
    case 1n+p:
      match stack:
        case Nil{}:
          {==}
        case Con{B.Frame{+at, +todo}, +more}:
          match todo:
            case Nil{}:
              %walk_bare(p, more, places, rings, placed, B.set_busy(net, at, False{})) : {G.walk(1n+p, Con{B.Frame{at, todo}, more}, bares(places), rings, placed, net) == _ : B.Net}
              {==}
            case Con{B.Way{+to, +dir}, +rest}:
              %told_bare(to, places, placed, net) : {G.walk(1n+p, Con{B.Frame{at, todo}, more}, bares(places), rings, placed, net) == G.walk(p, B.stack_of(G.call_on(_, to, places, rings, placed, B.Frame{at, rest} <> more, net)), places, rings, placed, B.net_of(G.call_on(G.told(to, places, placed, net), to, places, rings, placed, B.Frame{at, rest} <> more, net))) : B.Net}
              %call_on_bare(G.told(to, bares(places), placed, net), to, places, rings, placed, B.Frame{at, rest} <> more, net) : {G.walk(1n+p, Con{B.Frame{at, todo}, more}, bares(places), rings, placed, net) == G.walk(p, B.stack_of(_), places, rings, placed, B.net_of(G.call_on(G.told(to, places, placed, net), to, places, rings, placed, B.Frame{at, rest} <> more, net))) : B.Net}
              %told_bare(to, places, placed, net) : {G.walk(1n+p, Con{B.Frame{at, todo}, more}, bares(places), rings, placed, net) == G.walk(p, B.stack_of(G.call_on(G.told(to, bares(places), placed, net), to, bares(places), rings, placed, B.Frame{at, rest} <> more, net)), places, rings, placed, B.net_of(G.call_on(_, to, places, rings, placed, B.Frame{at, rest} <> more, net))) : B.Net}
              %call_on_bare(G.told(to, bares(places), placed, net), to, places, rings, placed, B.Frame{at, rest} <> more, net) : {G.walk(1n+p, Con{B.Frame{at, todo}, more}, bares(places), rings, placed, net) == G.walk(p, B.stack_of(G.call_on(G.told(to, bares(places), placed, net), to, bares(places), rings, placed, B.Frame{at, rest} <> more, net)), places, rings, placed, B.net_of(_)) : B.Net}
              %walk_bare(p, B.stack_of(G.call_on(G.told(to, bares(places), placed, net), to, bares(places), rings, placed, B.Frame{at, rest} <> more, net)), places, rings, placed, B.net_of(G.call_on(G.told(to, bares(places), placed, net), to, bares(places), rings, placed, B.Frame{at, rest} <> more, net))) : {G.walk(1n+p, Con{B.Frame{at, todo}, more}, bares(places), rings, placed, net) == _ : B.Net}
              {==}

def lay_bare(+ps: +List<G.Tile>, +i: Nat, +places: +List<G.Tile>, +rings: +List<B.Ring>, +fuel: Nat, +net: B.Net) ->
    {G.lay(bares(ps), i, bares(places), rings, fuel, net) == G.lay(ps, i, places, rings, fuel, net) : B.Net}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      %walk_bare(fuel, [B.Frame{i, B.Way{i, Game.East{}} <> B.ring_at(rings, i)}], places, rings, 1n+i, net) : {G.lay(bares(Con{t, rest}), i, bares(places), rings, fuel, net) == G.lay(rest, 1n+i, places, rings, fuel, _) : B.Net}
      %lay_bare(rest, 1n+i, places, rings, fuel, G.walk(fuel, [B.Frame{i, B.Way{i, Game.East{}} <> B.ring_at(rings, i)}], bares(places), rings, 1n+i, net)) : {G.lay(bares(Con{t, rest}), i, bares(places), rings, fuel, net) == _ : B.Net}
      {==}

def has_tray_bare(+ps: +List<G.Tile>) ->
    {G.has_tray(bares(ps)) == G.has_tray(ps) : Bool}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      %tray_tile_bare(Some{t}) : {G.has_tray(bares(Con{t, rest})) == _ || G.has_tray(rest) : Bool}
      %has_tray_bare(rest) : {G.has_tray(bares(Con{t, rest})) == G.tray_tile(barem(Some{t})) || _ : Bool}
      {==}

def hauls_bare(+ps: +List<G.Tile>) ->
    {G.hauls(bares(ps)) == G.hauls(ps) : +List<B.Dock>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      %hauls_bare(rest) : {G.hauls(bares(Con{t, rest})) == B.Hauls{} <> _ : +List<B.Dock>}
      {==}

def idle_bare(+ps: +List<G.Tile>) ->
    {G.idle(bares(ps)) == G.idle(ps) : +List<Bool>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      %idle_bare(rest) : {G.idle(bares(Con{t, rest})) == False{} <> _ : +List<Bool>}
      {==}

def docked_bare(+any: Bool, +places: +List<G.Tile>, +orders: +List<B.Row>) ->
    {G.docked(any, bares(places), orders) == G.docked(any, places, orders) : B.Net}:
  match any:
    case False{}:
      {==}
    case True{}:
      %rings_bare(places, 0n, places, orders) : {G.docked(True{}, bares(places), orders) == G.lay(places, 0n, places, _, Nat.mul(64n, 1n+G.tlen(places)), B.Net{G.hauls(places), G.idle(places), False{}}) : B.Net}
      %tlen_bare(places) : {G.docked(True{}, bares(places), orders) == G.lay(places, 0n, places, G.rings(bares(places), 0n, bares(places), orders), Nat.mul(64n, 1n+_), B.Net{G.hauls(places), G.idle(places), False{}}) : B.Net}
      %hauls_bare(places) : {G.docked(True{}, bares(places), orders) == G.lay(places, 0n, places, G.rings(bares(places), 0n, bares(places), orders), Nat.mul(64n, 1n+G.tlen(bares(places))), B.Net{_, G.idle(places), False{}}) : B.Net}
      %idle_bare(places) : {G.docked(True{}, bares(places), orders) == G.lay(places, 0n, places, G.rings(bares(places), 0n, bares(places), orders), Nat.mul(64n, 1n+G.tlen(bares(places))), B.Net{G.hauls(bares(places)), _, False{}}) : B.Net}
      %lay_bare(places, 0n, places, G.rings(bares(places), 0n, bares(places), orders), Nat.mul(64n, 1n+G.tlen(bares(places))), B.Net{G.hauls(bares(places)), G.idle(bares(places)), False{}}) : {G.docked(True{}, bares(places), orders) == _ : B.Net}
      {==}

def docks_bare(+places: +List<G.Tile>, +orders: +List<B.Row>) ->
    {G.docks(bares(places), orders) == G.docks(places, orders) : B.Net}:
  %has_tray_bare(places) : {G.docks(bares(places), orders) == G.docked(_, places, orders) : B.Net}
  %docked_bare(G.has_tray(bares(places)), places, orders) : {G.docks(bares(places), orders) == _ : B.Net}
  {==}

def stacks_bare(+ps: +List<G.Part>, +k: Nat, +places: +List<G.Tile>, +rings: +List<B.Ring>, +ds: +List<B.Dock>) ->
    {G.stacks(ps, k, bares(places), rings, ds) == G.stacks(ps, k, places, rings, ds) : +List<G.Part>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+p, +rest}:
      %is_tray_bare(places, Some{k}) : {G.stacks(Con{p, rest}, k, bares(places), rings, ds) == G.stacked(_, p, B.dock_at(ds, Some{k}), B.pick4(B.four(B.ring_at(rings, k)), G.rot_at(places, Some{k})), B.ring_at(rings, k)) <> G.stacks(rest, 1n+k, places, rings, ds) : +List<G.Part>}
      %rot_at_bare(places, Some{k}) : {G.stacks(Con{p, rest}, k, bares(places), rings, ds) == G.stacked(G.is_tray(bares(places), Some{k}), p, B.dock_at(ds, Some{k}), B.pick4(B.four(B.ring_at(rings, k)), _), B.ring_at(rings, k)) <> G.stacks(rest, 1n+k, places, rings, ds) : +List<G.Part>}
      %stacks_bare(rest, 1n+k, places, rings, ds) : {G.stacks(Con{p, rest}, k, bares(places), rings, ds) == G.stacked(G.is_tray(bares(places), Some{k}), p, B.dock_at(ds, Some{k}), B.pick4(B.four(B.ring_at(rings, k)), G.rot_at(bares(places), Some{k})), B.ring_at(rings, k)) <> _ : +List<G.Part>}
      {==}

def trays_bare(+any: Bool, +ps: +List<G.Part>, +places: +List<G.Tile>, +orders: +List<B.Row>) ->
    {G.trays(any, ps, bares(places), orders) == G.trays(any, ps, places, orders) : +List<G.Part>}:
  match any:
    case False{}:
      {==}
    case True{}:
      %rings_bare(places, 0n, places, orders) : {G.trays(True{}, ps, bares(places), orders) == G.stacks(ps, 0n, places, _, B.docks_of(G.docks(places, orders))) : +List<G.Part>}
      %docks_bare(places, orders) : {G.trays(True{}, ps, bares(places), orders) == G.stacks(ps, 0n, places, G.rings(bares(places), 0n, bares(places), orders), B.docks_of(_)) : +List<G.Part>}
      %stacks_bare(ps, 0n, places, G.rings(bares(places), 0n, bares(places), orders), B.docks_of(G.docks(bares(places), orders))) : {G.trays(True{}, ps, bares(places), orders) == _ : +List<G.Part>}
      {==}

def law_inlet_at_bare(+s: Maybe<&2, G.Spot>, +r: G.Recipe, +b: B.Bounds, +x: Nat, +y: Nat, +from: Game.Rot, +item: Nat, +rate: Rate.Rate) ->
    {L.inlet_at(spotm(s), r, b, x, y, from, item, rate) == L.inlet_at(s, r, b, x, y, from, item, rate) : Bool}:
  match s:
    case None{}:
      {==}
    case Some{G.Spot{+k, G.Tile{+blk, +tx, +ty, +rot, +set, +to, +links}}}:
      {==}

def law_inlets_ok_bare(+ins: +List<G.Inlet>, +r: G.Recipe, +tiles: +List<G.Tile>, +b: B.Bounds) ->
    {L.inlets_ok(ins, r, bares(tiles), b) == L.inlets_ok(ins, r, tiles, b) : Bool}:
  match ins:
    case Nil{}:
      {==}
    case Con{G.Inlet{+x, +y, +from, +item, +rate}, +rest}:
      %law_inlet_at_bare(G.find(tiles, 0n, x, y), r, b, x, y, from, item, rate) : {L.inlets_ok(Con{G.Inlet{x, y, from, item, rate}, rest}, r, bares(tiles), b) == _ && L.inlets_ok(rest, r, tiles, b) : Bool}
      %find_bare(tiles, 0n, x, y) : {L.inlets_ok(Con{G.Inlet{x, y, from, item, rate}, rest}, r, bares(tiles), b) == L.inlet_at(_, r, b, x, y, from, item, rate) && L.inlets_ok(rest, r, tiles, b) : Bool}
      %law_inlets_ok_bare(rest, r, tiles, b) : {L.inlets_ok(Con{G.Inlet{x, y, from, item, rate}, rest}, r, bares(tiles), b) == L.inlet_at(G.find(bares(tiles), 0n, x, y), r, b, x, y, from, item, rate) && _ : Bool}
      {==}

def law_outlet_at_bare(+s: Maybe<&2, G.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +dir: Game.Rot) ->
    {L.outlet_at(spotm(s), b, x, y, dir) == L.outlet_at(s, b, x, y, dir) : Bool}:
  match s:
    case None{}:
      {==}
    case Some{G.Spot{+k, G.Tile{+blk, +tx, +ty, +rot, +set, +to, +links}}}:
      {==}

def law_outlets_ok_bare(+outs: +List<P.Outlet>, +tiles: +List<G.Tile>, +b: B.Bounds) ->
    {L.outlets_ok(outs, bares(tiles), b) == L.outlets_ok(outs, tiles, b) : Bool}:
  match outs:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +dir}, +rest}:
      %law_outlet_at_bare(G.find(tiles, 0n, x, y), b, x, y, dir) : {L.outlets_ok(Con{P.Outlet{x, y, dir}, rest}, bares(tiles), b) == _ && L.outlets_ok(rest, tiles, b) : Bool}
      %find_bare(tiles, 0n, x, y) : {L.outlets_ok(Con{P.Outlet{x, y, dir}, rest}, bares(tiles), b) == L.outlet_at(_, b, x, y, dir) && L.outlets_ok(rest, tiles, b) : Bool}
      %law_outlets_ok_bare(rest, tiles, b) : {L.outlets_ok(Con{P.Outlet{x, y, dir}, rest}, bares(tiles), b) == L.outlet_at(G.find(bares(tiles), 0n, x, y), b, x, y, dir) && _ : Bool}
      {==}

def law_all_known_bare(+ts: +List<G.Tile>, +r: G.Recipe) ->
    {L.all_known(bares(ts), r) == L.all_known(ts, r) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+b, +x, +y, +rot, +set, +to, +links}, +rest}:
      %law_all_known_bare(rest, r) : {L.all_known(bares(Con{G.Tile{b, x, y, rot, set, to, links}, rest}), r) == (L.known(b, r) && L.set_ok(set, r)) && _ : Bool}
      {==}

def law_makers_bare(ts: +List<G.Tile>) -> {L.makers(bares(ts)) == L.makers(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{G.Factory{k}, x, y, rot, item, to, links}, r}:
      Equal.cong(Nat, Nat, z => 1n+z, L.makers(bares(r)), L.makers(r), law_makers_bare(r))
    case Con{G.Tile{G.Conveyor{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Titanium{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Armored{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Junction{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Bridge{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Phase{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Sorter{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Inverted{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Overflow{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Underflow{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Router{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Distributor{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Unloader{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Void{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Node{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Large{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Driver{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)
    case Con{G.Tile{G.Plastanium{}, x, y, rot, item, to, links}, r}:
      law_makers_bare(r)

def law_needs_power_bare(+ts: +List<G.Tile>) ->
    {L.needs_power(bares(ts)) == L.needs_power(ts) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+b, +x, +y, +rot, +item, +to, +links}, +rest}:
      %law_needs_power_bare(rest) : {L.needs_power(bares(Con{G.Tile{b, x, y, rot, item, to, links}, rest})) == G.uses_power(b) || _ : Bool}
      {==}

def law_all_nodes_bare(+gs: +List<Game.Link>, +tiles: +List<G.Tile>) ->
    {L.all_nodes(gs, bares(tiles)) == L.all_nodes(gs, tiles) : Bool}:
  match gs:
    case Nil{}:
      {==}
    case Con{Game.Link{+x, +y}, +rest}:
      %is_node_spot_bare(G.find(tiles, 0n, x, y)) : {L.all_nodes(Con{Game.Link{x, y}, rest}, bares(tiles)) == B.is_some(_) && L.all_nodes(rest, tiles) : Bool}
      %find_bare(tiles, 0n, x, y) : {L.all_nodes(Con{Game.Link{x, y}, rest}, bares(tiles)) == B.is_some(G.is_node_spot(_)) && L.all_nodes(rest, tiles) : Bool}
      %law_all_nodes_bare(rest, tiles) : {L.all_nodes(Con{Game.Link{x, y}, rest}, bares(tiles)) == B.is_some(G.is_node_spot(G.find(bares(tiles), 0n, x, y))) && _ : Bool}
      {==}

def law_takes_bare(+s: Maybe<&2, G.Spot>, +r: Rate.Rate) ->
    {L.takes(spotm(s), r) == L.takes(s, r) : Bool}:
  match s:
    case None{}:
      {==}
    case Some{G.Spot{+k, G.Tile{+b, +x, +y, +rot, +item, +to, +links}}}:
      {==}

def law_offer_bare(+ins: +List<G.Inlet>, +rs: +List<Rate.Rate>, +before: +List<G.Inlet>, +tiles: +List<G.Tile>, +q: L.Request) ->
    {L.offer(ins, rs, before, bares(tiles), q) == L.offer(ins, rs, before, tiles, q) : Bool}:
  match ins rs:
    case Con{G.Inlet{+x, +y, +from, +item, +old}, +rest} Con{+r, +more}:
      %law_takes_bare(G.find(tiles, 0n, x, y), r) : {L.offer(Con{G.Inlet{x, y, from, item, old}, rest}, Con{r, more}, before, bares(tiles), q) == _ && ((Rate.is_le(old, r) || Rate.is_le(L.use(q, item), L.total(G.Inlet{x, y, from, item, r} <> List.append(&2, G.Inlet, before, rest), item))) && L.offer(rest, more, G.Inlet{x, y, from, item, old} <> before, tiles, q)) : Bool}
      %find_bare(tiles, 0n, x, y) : {L.offer(Con{G.Inlet{x, y, from, item, old}, rest}, Con{r, more}, before, bares(tiles), q) == L.takes(_, r) && ((Rate.is_le(old, r) || Rate.is_le(L.use(q, item), L.total(G.Inlet{x, y, from, item, r} <> List.append(&2, G.Inlet, before, rest), item))) && L.offer(rest, more, G.Inlet{x, y, from, item, old} <> before, tiles, q)) : Bool}
      %law_offer_bare(rest, more, G.Inlet{x, y, from, item, old} <> before, tiles, q) : {L.offer(Con{G.Inlet{x, y, from, item, old}, rest}, Con{r, more}, before, bares(tiles), q) == L.takes(G.find(bares(tiles), 0n, x, y), r) && ((Rate.is_le(old, r) || Rate.is_le(L.use(q, item), L.total(G.Inlet{x, y, from, item, r} <> List.append(&2, G.Inlet, before, rest), item))) && _) : Bool}
      {==}
    case Nil{} +o:
      {==}
    case Con{+t, +r} Nil{}:
      {==}

def law_bounds_bare(ts: +List<G.Tile>) -> {L.bounds(bares(ts)) == L.bounds(ts) : B.Bounds}:
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+b, +x, +y, rot, item, to, links}, Nil{}}:
      {==}
    case Con{G.Tile{+b, +x, +y, rot, item, to, links}, Con{+u, +r}}:
      Equal.cong(B.Bounds, B.Bounds, z => L.widen(z, x, y, G.size(b)), L.bounds(bares(u <> r)), L.bounds(u <> r), law_bounds_bare(u <> r))

# ---- A design ----

def shift_bare(ts: +List<G.Tile>) -> {G.shift(bares(ts)) == bares(G.shift(ts)) : +List<G.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+b, +x, +y, +rot, +item, +to, links}, +r}:
      +one = {G.Tile{b, 4n+x, 4n+y, rot, item, B.shift_to(to), Nil{}} : G.Tile}
      Equal.cong(+List<G.Tile>, +List<G.Tile>, z => one <> z, G.shift(bares(r)), bares(G.shift(r)), shift_bare(r))

def append_bare(as: +List<G.Tile>, +bs: +List<G.Tile>) -> {bares(List.append(&2, G.Tile, as, bs)) == List.append(&2, G.Tile, bares(as), bares(bs)) : +List<G.Tile>}:
  match as:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      Equal.cong(+List<G.Tile>, +List<G.Tile>, z => bare(a) <> z, bares(List.append(&2, G.Tile, r, bs)), List.append(&2, G.Tile, bares(r), bares(bs)), append_bare(r, bs))

def bare_twice(ts: +List<G.Tile>) -> {bares(bares(ts)) == bares(ts) : +List<G.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{+b, +x, +y, +rot, +item, +to, links}, +r}:
      +one = {G.Tile{b, x, y, rot, item, to, Nil{}} : G.Tile}
      Equal.cong(+List<G.Tile>, +List<G.Tile>, z => one <> z, bares(bares(r)), bares(r), bare_twice(r))
