import Base
import ./Game.bend as Game
import ./Machine.bend as M
import ./Rate.bend as Rate
import ./Service.bend as Service
import ./Timing.bend as T
import ./Ports.bend as Ports
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Law.bend as L


# ---- Moving a print by one tile ----
#
# up(bx, x) is x + 1 or x. Every comparison in the model subtracts the ones
# from both sides by computing, so one step at a time is the short way; any
# number of steps follows at the end. Lemmas read {before == after}.

def up(b: Bool, x: Nat) -> Nat:
  match b:
    case True{}:
      1n+x
    case False{}:
      x

def up_link(k: Game.Link, +bx: Bool, +by: Bool) -> Game.Link:
  match k:
    case Game.Link{x, y}:
      Game.Link{up(bx, x), up(by, y)}

def up_links(ks: +List<Game.Link>, +bx: Bool, +by: Bool) -> +List<Game.Link>:
  match ks:
    case Nil{}:
      Nil{}
    case Con{k, r}:
      up_link(k, bx, by) <> up_links(r, bx, by)

def up_to(to: Maybe<&2, Game.Link>, +bx: Bool, +by: Bool) -> Maybe<&2, Game.Link>:
  match to:
    case None{}:
      None{}
    case Some{k}:
      Some{up_link(k, bx, by)}

def up_tile(t: B.Tile, +bx: Bool, +by: Bool) -> B.Tile:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      B.Tile{b, up(bx, x), up(by, y), rot, item, up_to(to, bx, by), up_links(links, bx, by)}

def up_tiles(ts: +List<B.Tile>, +bx: Bool, +by: Bool) -> +List<B.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      up_tile(t, bx, by) <> up_tiles(r, bx, by)

def up_ins(ins: +List<Ports.Inlet>, +bx: Bool, +by: Bool) -> +List<Ports.Inlet>:
  match ins:
    case Nil{}:
      Nil{}
    case Con{Ports.Inlet{x, y, from, item, rate}, r}:
      Ports.Inlet{up(bx, x), up(by, y), from, item, rate} <> up_ins(r, bx, by)

def up_outs(os: +List<Ports.Outlet>, +bx: Bool, +by: Bool) -> +List<Ports.Outlet>:
  match os:
    case Nil{}:
      Nil{}
    case Con{Ports.Outlet{x, y, dir}, r}:
      Ports.Outlet{up(bx, x), up(by, y), dir} <> up_outs(r, bx, by)

def up_design(d: B.Design, +bx: Bool, +by: Bool) -> B.Design:
  match d:
    case B.Design{B.Layout{w, h, ts}, ins, os, gs}:
      B.Design{B.Layout{w, h, up_tiles(ts, bx, by)}, up_ins(ins, bx, by), up_outs(os, bx, by), up_links(gs, bx, by)}

# ---- The site moves along ----

def up4(b: Bool, x: Nat) -> {up(b, 4n+x) == 4n+up(b, x) : Nat}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def shift_link_up(k: Game.Link, bx: Bool, by: Bool) ->
    {up_link(B.shift_link(k), bx, by) == B.shift_link(up_link(k, bx, by)) : Game.Link}:
  match k bx by:
    case Game.Link{x, y} True{} True{}:
      {==}
    case Game.Link{x, y} True{} False{}:
      {==}
    case Game.Link{x, y} False{} True{}:
      {==}
    case Game.Link{x, y} False{} False{}:
      {==}

def shift_links_up(ks: +List<Game.Link>, +bx: Bool, +by: Bool) ->
    {up_links(B.shift_links(ks), bx, by) == B.shift_links(up_links(ks, bx, by)) : +List<Game.Link>}:
  match ks:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      %shift_link_up(k, bx, by) :
        {up_links(B.shift_links(k <> r), bx, by) == _ <> B.shift_links(up_links(r, bx, by)) : +List<Game.Link>}
      %shift_links_up(r, bx, by) :
        {up_links(B.shift_links(k <> r), bx, by) == up_link(B.shift_link(k), bx, by) <> _ : +List<Game.Link>}
      {==}

def shift_to_up(to: Maybe<&2, Game.Link>, +bx: Bool, +by: Bool) ->
    {up_to(B.shift_to(to), bx, by) == B.shift_to(up_to(to, bx, by)) : Maybe<&2, Game.Link>}:
  match to:
    case None{}:
      {==}
    case Some{+k}:
      %shift_link_up(k, bx, by) : {Some{up_link(B.shift_link(k), bx, by)} == Some{_} : Maybe<&2, Game.Link>}
      {==}

def shift_up(ts: +List<B.Tile>, +bx: Bool, +by: Bool) ->
    {up_tiles(B.shift(ts), bx, by) == B.shift(up_tiles(ts, bx, by)) : +List<B.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +x, +y, +rot, +item, +to, +links}, +r}:
      +was = up_tiles(B.shift(B.Tile{b, x, y, rot, item, to, links} <> r), bx, by)
      %up4(bx, x) : {was == B.Tile{b, _, 4n+up(by, y), rot, item, B.shift_to(up_to(to, bx, by)),
        B.shift_links(up_links(links, bx, by))} <> B.shift(up_tiles(r, bx, by)) : +List<B.Tile>}
      %up4(by, y) : {was == B.Tile{b, up(bx, 4n+x), _, rot, item, B.shift_to(up_to(to, bx, by)),
        B.shift_links(up_links(links, bx, by))} <> B.shift(up_tiles(r, bx, by)) : +List<B.Tile>}
      %shift_to_up(to, bx, by) : {was == B.Tile{b, up(bx, 4n+x), up(by, 4n+y), rot, item, _,
        B.shift_links(up_links(links, bx, by))} <> B.shift(up_tiles(r, bx, by)) : +List<B.Tile>}
      %shift_links_up(links, bx, by) : {was == B.Tile{b, up(bx, 4n+x), up(by, 4n+y), rot, item,
        up_to(B.shift_to(to), bx, by), _} <> B.shift(up_tiles(r, bx, by)) : +List<B.Tile>}
      %shift_up(r, bx, by) : {was == B.Tile{b, up(bx, 4n+x), up(by, 4n+y), rot, item,
        up_to(B.shift_to(to), bx, by), up_links(B.shift_links(links), bx, by)} <> _ : +List<B.Tile>}
      {==}

def up_spot(s: Maybe<&2, B.Spot>, +bx: Bool, +by: Bool) -> Maybe<&2, B.Spot>:
  match s:
    case None{}:
      None{}
    case Some{B.Spot{k, t}}:
      Some{B.Spot{k, up_tile(t, bx, by)}}

def inside_up(b: Bool, x: Nat, tx: Nat, s: Nat) ->
    {M.inside(x, tx, s) == M.inside(up(b, x), up(b, tx), s) : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def covers_up(t: B.Tile, +x: Nat, +y: Nat, +bx: Bool, +by: Bool) ->
    {B.covers(t, x, y) == B.covers(up_tile(t, bx, by), up(bx, x), up(by, y)) : Bool}:
  match t:
    case B.Tile{+b, +tx, +ty, rot, item, to, links}:
      %inside_up(bx, x, tx, B.size(b)) : {Bool.and(M.inside(x, tx, B.size(b)), M.inside(y, ty, B.size(b))) ==
        Bool.and(_, M.inside(up(by, y), up(by, ty), B.size(b))) : Bool}
      %inside_up(by, y, ty, B.size(b)) : {Bool.and(M.inside(x, tx, B.size(b)), M.inside(y, ty, B.size(b))) ==
        Bool.and(M.inside(x, tx, B.size(b)), _) : Bool}
      {==}

def hit_up(yes: Bool, k: Nat, t: B.Tile, -f: Maybe<&2, B.Spot>, -g: Maybe<&2, B.Spot>, +bx: Bool, +by: Bool,
  e: {up_spot(f, bx, by) == g : Maybe<&2, B.Spot>}) ->
    {up_spot(B.hit(yes, k, t, u => f), bx, by) == B.hit(yes, k, up_tile(t, bx, by), u => g) : Maybe<&2, B.Spot>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      e

def find_up(ts: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat, +bx: Bool, +by: Bool) ->
    {up_spot(B.find(ts, k, x, y), bx, by) == B.find(up_tiles(ts, bx, by), k, up(bx, x), up(by, y)) :
      Maybe<&2, B.Spot>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %covers_up(t, x, y, bx, by) : {up_spot(B.find(t <> r, k, x, y), bx, by) == B.hit(_, k, up_tile(t, bx, by),
        u => B.find(up_tiles(r, bx, by), 1n+k, up(bx, x), up(by, y))) : Maybe<&2, B.Spot>}
      hit_up(B.covers(t, x, y), k, t, B.find(r, 1n+k, x, y), B.find(up_tiles(r, bx, by), 1n+k, up(bx, x), up(by, y)),
        bx, by, find_up(r, 1n+k, x, y, bx, by))

def find4_up(+ts: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat, +bx: Bool, +by: Bool) ->
    {up_spot(B.find(ts, k, 4n+x, 4n+y), bx, by) ==
      B.find(up_tiles(ts, bx, by), k, 4n+up(bx, x), 4n+up(by, y)) : Maybe<&2, B.Spot>}:
  +was = up_spot(B.find(ts, k, 4n+x, 4n+y), bx, by)
  %up4(bx, x) : {was == B.find(up_tiles(ts, bx, by), k, _, 4n+up(by, y)) : Maybe<&2, B.Spot>}
  %up4(by, y) : {was == B.find(up_tiles(ts, bx, by), k, up(bx, 4n+x), _) : Maybe<&2, B.Spot>}
  find_up(ts, k, 4n+x, 4n+y, bx, by)


# One, two or three tiles from a port. The site's margin of 4 keeps the
# subtractions exact.
def ahead1_up(d: Game.Rot, x: Nat, y: Nat, bx: Bool, by: Bool) ->
    {up_link(B.ahead(4n+x, 4n+y, d, 1n), bx, by) == B.ahead(4n+up(bx, x), 4n+up(by, y), d, 1n) : Game.Link}:
  match d bx by:
    case Game.East{} True{} True{}:
      {==}
    case Game.East{} True{} False{}:
      {==}
    case Game.East{} False{} True{}:
      {==}
    case Game.East{} False{} False{}:
      {==}
    case Game.North{} True{} True{}:
      {==}
    case Game.North{} True{} False{}:
      {==}
    case Game.North{} False{} True{}:
      {==}
    case Game.North{} False{} False{}:
      {==}
    case Game.West{} True{} True{}:
      {==}
    case Game.West{} True{} False{}:
      {==}
    case Game.West{} False{} True{}:
      {==}
    case Game.West{} False{} False{}:
      {==}
    case Game.South{} True{} True{}:
      {==}
    case Game.South{} True{} False{}:
      {==}
    case Game.South{} False{} True{}:
      {==}
    case Game.South{} False{} False{}:
      {==}

def ahead2_up(d: Game.Rot, x: Nat, y: Nat, bx: Bool, by: Bool) ->
    {up_link(B.ahead(4n+x, 4n+y, d, 2n), bx, by) == B.ahead(4n+up(bx, x), 4n+up(by, y), d, 2n) : Game.Link}:
  match d bx by:
    case Game.East{} True{} True{}:
      {==}
    case Game.East{} True{} False{}:
      {==}
    case Game.East{} False{} True{}:
      {==}
    case Game.East{} False{} False{}:
      {==}
    case Game.North{} True{} True{}:
      {==}
    case Game.North{} True{} False{}:
      {==}
    case Game.North{} False{} True{}:
      {==}
    case Game.North{} False{} False{}:
      {==}
    case Game.West{} True{} True{}:
      {==}
    case Game.West{} True{} False{}:
      {==}
    case Game.West{} False{} True{}:
      {==}
    case Game.West{} False{} False{}:
      {==}
    case Game.South{} True{} True{}:
      {==}
    case Game.South{} True{} False{}:
      {==}
    case Game.South{} False{} True{}:
      {==}
    case Game.South{} False{} False{}:
      {==}

def ahead3_up(d: Game.Rot, x: Nat, y: Nat, bx: Bool, by: Bool) ->
    {up_link(B.ahead(4n+x, 4n+y, d, 3n), bx, by) == B.ahead(4n+up(bx, x), 4n+up(by, y), d, 3n) : Game.Link}:
  match d bx by:
    case Game.East{} True{} True{}:
      {==}
    case Game.East{} True{} False{}:
      {==}
    case Game.East{} False{} True{}:
      {==}
    case Game.East{} False{} False{}:
      {==}
    case Game.North{} True{} True{}:
      {==}
    case Game.North{} True{} False{}:
      {==}
    case Game.North{} False{} True{}:
      {==}
    case Game.North{} False{} False{}:
      {==}
    case Game.West{} True{} True{}:
      {==}
    case Game.West{} True{} False{}:
      {==}
    case Game.West{} False{} True{}:
      {==}
    case Game.West{} False{} False{}:
      {==}
    case Game.South{} True{} True{}:
      {==}
    case Game.South{} True{} False{}:
      {==}
    case Game.South{} False{} True{}:
      {==}
    case Game.South{} False{} False{}:
      {==}

def outside_up(b: B.Block, at: Game.Link, rot: Game.Rot, to: Maybe<&2, Game.Link>, +bx: Bool, +by: Bool) ->
    {up_tile(B.outside(b, at, rot, to), bx, by) == B.outside(b, up_link(at, bx, by), rot, up_to(to, bx, by)) : B.Tile}:
  match at:
    case Game.Link{x, y}:
      {==}

def up_maybe(t: Maybe<&2, B.Tile>, +bx: Bool, +by: Bool) -> Maybe<&2, B.Tile>:
  match t:
    case None{}:
      None{}
    case Some{x}:
      Some{up_tile(x, bx, by)}

def up_lead(l: B.Lead, +bx: Bool, +by: Bool) -> B.Lead:
  match l:
    case B.Lead{item, entry, at, dir, rate}:
      B.Lead{item, entry, up_link(at, bx, by), dir, rate}

def up_led(l: B.Led, +bx: Bool, +by: Bool) -> B.Led:
  match l:
    case B.Led{extra, lead, own}:
      B.Led{up_maybe(extra, bx, by), up_lead(lead, bx, by), own}

def up_leads(ls: +List<B.Lead>, +bx: Bool, +by: Bool) -> +List<B.Lead>:
  match ls:
    case Nil{}:
      Nil{}
    case Con{l, r}:
      up_lead(l, bx, by) <> up_leads(r, bx, by)

def up_all(l: B.Leads, +bx: Bool, +by: Bool) -> B.Leads:
  match l:
    case B.Leads{es, ls, gs}:
      B.Leads{up_tiles(es, bx, by), up_leads(ls, bx, by), gs}

def kind_up(s: Maybe<&2, B.Spot>, from: Game.Rot, rate: Rate.Rate, +bx: Bool, +by: Bool) ->
    {B.entry_kind(s, from, rate) == B.entry_kind(up_spot(s, bx, by), from, rate) : B.Entry}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{b, x, y, rot, item, to, links}}}:
      {==}

def index_up(s: Maybe<&2, B.Spot>, +bx: Bool, +by: Bool) ->
    {B.spot_index(s) == B.spot_index(up_spot(s, bx, by)) : Maybe<&2, Nat>}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, t}}:
      {==}

def led_up(e: B.Entry, +s: Maybe<&2, B.Spot>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item,
  +rate: Rate.Rate, +bx: Bool, +by: Bool) ->
    {up_led(B.led(e, s, k, 4n+x, 4n+y, from, item, rate), bx, by) ==
      B.led(e, up_spot(s, bx, by), k, 4n+up(bx, x), 4n+up(by, y), from, item, rate) : B.Led}:
  match e:
    case B.Direct{}:
      +was = up_led(B.led(B.Direct{}, s, k, 4n+x, 4n+y, from, item, rate), bx, by)
      %index_up(s, bx, by) : {was == B.Led{None{}, B.Lead{item, _,
        B.ahead(4n+up(bx, x), 4n+up(by, y), from, 1n), B.back(from), rate}, False{}} : B.Led}
      %ahead1_up(from, x, y, bx, by) :
        {was == B.Led{None{}, B.Lead{item, B.spot_index(s), _, B.back(from), rate}, False{}} : B.Led}
      {==}
    case B.Pushed{+b}:
      +was = up_led(B.led(B.Pushed{b}, s, k, 4n+x, 4n+y, from, item, rate), bx, by)
      %ahead1_up(from, x, y, bx, by) : {was == B.Led{Some{B.outside(b, _, B.back(from), None{})},
        B.Lead{item, Some{k}, B.ahead(4n+up(bx, x), 4n+up(by, y), from, 2n), B.back(from), rate}, False{}} : B.Led}
      %ahead2_up(from, x, y, bx, by) :
        {was == B.Led{Some{B.outside(b, up_link(B.ahead(4n+x, 4n+y, from, 1n), bx, by), B.back(from), None{})},
        B.Lead{item, Some{k}, _, B.back(from), rate}, False{}} : B.Led}
      %outside_up(b, B.ahead(4n+x, 4n+y, from, 1n), B.back(from), None{}, bx, by) :
        {was == B.Led{Some{_},
        B.Lead{item, Some{k}, up_link(B.ahead(4n+x, 4n+y, from, 2n), bx, by), B.back(from), rate}, False{}} : B.Led}
      {==}
    case B.Beamed{}:
      +was = up_led(B.led(B.Beamed{}, s, k, 4n+x, 4n+y, from, item, rate), bx, by)
      %ahead2_up(from, x, y, bx, by) : {was == B.Led{Some{B.outside(B.Phase{}, _, B.back(from),
          Some{Game.Link{4n+up(bx, x), 4n+up(by, y)}})},
        B.Lead{item, Some{k}, B.ahead(4n+up(bx, x), 4n+up(by, y), from, 3n), B.back(from), rate}, True{}} : B.Led}
      %ahead3_up(from, x, y, bx, by) :
        {was == B.Led{Some{B.outside(B.Phase{}, up_link(B.ahead(4n+x, 4n+y, from, 2n), bx, by), B.back(from),
          Some{Game.Link{4n+up(bx, x), 4n+up(by, y)}})},
        B.Lead{item, Some{k}, _, B.back(from), rate}, True{}} : B.Led}
      %up4(bx, x) :
        {was == B.Led{Some{B.outside(B.Phase{}, up_link(B.ahead(4n+x, 4n+y, from, 2n), bx, by), B.back(from),
          Some{Game.Link{_, 4n+up(by, y)}})},
        B.Lead{item, Some{k}, up_link(B.ahead(4n+x, 4n+y, from, 3n), bx, by), B.back(from), rate}, True{}} : B.Led}
      %up4(by, y) :
        {was == B.Led{Some{B.outside(B.Phase{}, up_link(B.ahead(4n+x, 4n+y, from, 2n), bx, by), B.back(from),
          Some{Game.Link{up(bx, 4n+x), _}})},
        B.Lead{item, Some{k}, up_link(B.ahead(4n+x, 4n+y, from, 3n), bx, by), B.back(from), rate}, True{}} : B.Led}
      %outside_up(B.Phase{}, B.ahead(4n+x, 4n+y, from, 2n), B.back(from), Some{Game.Link{4n+x, 4n+y}}, bx, by) :
        {was == B.Led{Some{_},
        B.Lead{item, Some{k}, up_link(B.ahead(4n+x, 4n+y, from, 3n), bx, by), B.back(from), rate}, True{}} : B.Led}
      {==}

def next_up(l: B.Led, k: Nat, +bx: Bool, +by: Bool) -> {B.next(l, k) == B.next(up_led(l, bx, by), k) : Nat}:
  match l:
    case B.Led{None{}, lead, own}:
      {==}
    case B.Led{Some{t}, lead, own}:
      {==}

def join_up(l: B.Led, k: Nat, rest: B.Leads, +bx: Bool, +by: Bool) ->
    {up_all(B.join(l, k, rest), bx, by) == B.join(up_led(l, bx, by), k, up_all(rest, bx, by)) : B.Leads}:
  match l:
    case B.Led{None{}, lead, own}:
      match rest:
        case B.Leads{es, ls, gs}:
          {==}
    case B.Led{Some{t}, lead, own}:
      match rest:
        case B.Leads{es, ls, gs}:
          {==}

# What one inlet adds.
def one(+tiles: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, item: M.Item, +rate: Rate.Rate) -> B.Led:
  B.led(B.entry_kind(B.find(tiles, 0n, 4n+x, 4n+y), from, rate), B.find(tiles, 0n, 4n+x, 4n+y), k, 4n+x, 4n+y, from,
    item, rate)

def one_up(+tiles: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate,
  +bx: Bool, +by: Bool) -> {up_led(one(tiles, k, x, y, from, item, rate), bx, by) ==
    one(up_tiles(tiles, bx, by), k, up(bx, x), up(by, y), from, item, rate) : B.Led}:
  +s = B.find(tiles, 0n, 4n+x, 4n+y)
  +was = up_led(one(tiles, k, x, y, from, item, rate), bx, by)
  %find4_up(tiles, 0n, x, y, bx, by) : {was == B.led(B.entry_kind(_, from, rate), _, k, 4n+up(bx, x), 4n+up(by, y),
    from, item, rate) : B.Led}
  %kind_up(s, from, rate, bx, by) : {was == B.led(_, up_spot(s, bx, by), k, 4n+up(bx, x), 4n+up(by, y), from, item,
    rate) : B.Led}
  led_up(B.entry_kind(s, from, rate), s, k, x, y, from, item, rate, bx, by)

def leads_up(ins: +List<Ports.Inlet>, +tiles: +List<B.Tile>, +k: Nat, +bx: Bool, +by: Bool) ->
    {up_all(B.leads(ins, tiles, k), bx, by) == B.leads(up_ins(ins, bx, by), up_tiles(tiles, bx, by), k) : B.Leads}:
  match ins:
    case Nil{}:
      {==}
    case Con{Ports.Inlet{+x, +y, +from, +item, +rate}, +r}:
      +l = one(tiles, k, x, y, from, item, rate)
      +was = up_all(B.join(l, k, B.leads(r, tiles, B.next(l, k))), bx, by)
      %one_up(tiles, k, x, y, from, item, rate, bx, by) : {was == B.join(_, k,
        B.leads(up_ins(r, bx, by), up_tiles(tiles, bx, by), B.next(_, k))) : B.Leads}
      %next_up(l, k, bx, by) : {was == B.join(up_led(l, bx, by), k,
        B.leads(up_ins(r, bx, by), up_tiles(tiles, bx, by), _)) : B.Leads}
      %leads_up(r, tiles, B.next(l, k), bx, by) : {was == B.join(up_led(l, bx, by), k, _) : B.Leads}
      join_up(l, k, B.leads(r, tiles, B.next(l, k)), bx, by)

def up_drains(d: B.Drains, +bx: Bool, +by: Bool) -> B.Drains:
  match d:
    case B.Drains{es, vs}:
      B.Drains{up_tiles(es, bx, by), up_tiles(vs, bx, by)}

def faces_up(s: Maybe<&2, B.Spot>, dir: Game.Rot, +bx: Bool, +by: Bool) ->
    {B.faces_out(s, dir) == B.faces_out(up_spot(s, bx, by), dir) : Bool}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{b, x, y, rot, item, to, links}}}:
      {==}

def drain_up(direct: Bool, +x: Nat, +y: Nat, +dir: Game.Rot, rest: B.Drains, +bx: Bool, +by: Bool) ->
    {up_drains(B.drain(direct, 4n+x, 4n+y, dir, rest), bx, by) ==
      B.drain(direct, 4n+up(bx, x), 4n+up(by, y), dir, up_drains(rest, bx, by)) : B.Drains}:
  match direct:
    case True{}:
      match rest:
        case B.Drains{+es, +vs}:
          +was = up_drains(B.drain(True{}, 4n+x, 4n+y, dir, B.Drains{es, vs}), bx, by)
          %ahead1_up(dir, x, y, bx, by) : {was == B.Drains{up_tiles(es, bx, by),
            B.outside(B.Void{}, _, dir, None{}) <> up_tiles(vs, bx, by)} : B.Drains}
          %outside_up(B.Void{}, B.ahead(4n+x, 4n+y, dir, 1n), dir, None{}, bx, by) :
            {was == B.Drains{up_tiles(es, bx, by), _ <> up_tiles(vs, bx, by)} : B.Drains}
          {==}
    case False{}:
      match rest:
        case B.Drains{+es, +vs}:
          +was = up_drains(B.drain(False{}, 4n+x, 4n+y, dir, B.Drains{es, vs}), bx, by)
          %ahead1_up(dir, x, y, bx, by) : {was == B.Drains{
            B.outside(B.Conveyor{}, _, dir, None{}) <> up_tiles(es, bx, by),
            B.outside(B.Void{}, B.ahead(4n+up(bx, x), 4n+up(by, y), dir, 2n), dir, None{}) <> up_tiles(vs, bx, by)} :
              B.Drains}
          %outside_up(B.Conveyor{}, B.ahead(4n+x, 4n+y, dir, 1n), dir, None{}, bx, by) :
            {was == B.Drains{_ <> up_tiles(es, bx, by),
            B.outside(B.Void{}, B.ahead(4n+up(bx, x), 4n+up(by, y), dir, 2n), dir, None{}) <> up_tiles(vs, bx, by)} :
              B.Drains}
          %ahead2_up(dir, x, y, bx, by) :
            {was == B.Drains{up_tile(B.outside(B.Conveyor{}, B.ahead(4n+x, 4n+y, dir, 1n), dir, None{}), bx, by) <>
              up_tiles(es, bx, by), B.outside(B.Void{}, _, dir, None{}) <> up_tiles(vs, bx, by)} : B.Drains}
          %outside_up(B.Void{}, B.ahead(4n+x, 4n+y, dir, 2n), dir, None{}, bx, by) :
            {was == B.Drains{up_tile(B.outside(B.Conveyor{}, B.ahead(4n+x, 4n+y, dir, 1n), dir, None{}), bx, by) <>
              up_tiles(es, bx, by), _ <> up_tiles(vs, bx, by)} : B.Drains}
          {==}

def drains_up(outs: +List<Ports.Outlet>, +tiles: +List<B.Tile>, +bx: Bool, +by: Bool) ->
    {up_drains(B.drains(outs, tiles), bx, by) == B.drains(up_outs(outs, bx, by), up_tiles(tiles, bx, by)) : B.Drains}:
  match outs:
    case Nil{}:
      {==}
    case Con{Ports.Outlet{+x, +y, +dir}, +r}:
      +s = B.find(tiles, 0n, 4n+x, 4n+y)
      +was = up_drains(B.drain(B.faces_out(s, dir), 4n+x, 4n+y, dir, B.drains(r, tiles)), bx, by)
      %find4_up(tiles, 0n, x, y, bx, by) : {was == B.drain(B.faces_out(_, dir), 4n+up(bx, x), 4n+up(by, y), dir,
        B.drains(up_outs(r, bx, by), up_tiles(tiles, bx, by))) : B.Drains}
      %faces_up(s, dir, bx, by) : {was == B.drain(_, 4n+up(bx, x), 4n+up(by, y), dir,
        B.drains(up_outs(r, bx, by), up_tiles(tiles, bx, by))) : B.Drains}
      %drains_up(r, tiles, bx, by) :
        {was == B.drain(B.faces_out(s, dir), 4n+up(bx, x), 4n+up(by, y), dir, _) : B.Drains}
      drain_up(B.faces_out(s, dir), x, y, dir, B.drains(r, tiles), bx, by)

def keep_up(yes: Bool, l: B.Lead, rest: +List<B.Lead>, +bx: Bool, +by: Bool) ->
    {up_leads(B.keep(yes, l, rest), bx, by) == B.keep(yes, up_lead(l, bx, by), up_leads(rest, bx, by)) :
      +List<B.Lead>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      {==}

def item_up(l: B.Lead, +bx: Bool, +by: Bool) -> {B.lead_item(l) == B.lead_item(up_lead(l, bx, by)) : M.Item}:
  match l:
    case B.Lead{item, entry, at, dir, rate}:
      {==}

def group_up(ls: +List<B.Lead>, +item: M.Item, +want: Bool, +bx: Bool, +by: Bool) ->
    {up_leads(B.group(ls, item, want), bx, by) == B.group(up_leads(ls, bx, by), item, want) : +List<B.Lead>}:
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +r}:
      +was = up_leads(B.group(l <> r, item, want), bx, by)
      %item_up(l, bx, by) : {was == B.keep(Bool.not(Bool.xor(M.same_item(_, item), want)), up_lead(l, bx, by),
        B.group(up_leads(r, bx, by), item, want)) : +List<B.Lead>}
      %group_up(r, item, want, bx, by) : {was == B.keep(Bool.not(Bool.xor(M.same_item(B.lead_item(l), item), want)),
        up_lead(l, bx, by), _) : +List<B.Lead>}
      keep_up(Bool.not(Bool.xor(M.same_item(B.lead_item(l), item), want)), l, B.group(r, item, want), bx, by)

def first_item_up(ls: +List<B.Lead>, +bx: Bool, +by: Bool) ->
    {B.first_item(ls) == B.first_item(up_leads(ls, bx, by)) : M.Item}:
  match ls:
    case Nil{}:
      {==}
    case Con{l, r}:
      item_up(l, bx, by)

def cat_leads(as: +List<B.Lead>, bs: +List<B.Lead>, +bx: Bool, +by: Bool) ->
    {up_leads(List.append(&2, B.Lead, as, bs), bx, by) ==
      List.append(&2, B.Lead, up_leads(as, bx, by), up_leads(bs, bx, by)) : +List<B.Lead>}:
  match as:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      %cat_leads(r, bs, bx, by) : {up_lead(a, bx, by) <> up_leads(List.append(&2, B.Lead, r, bs), bx, by) ==
        up_lead(a, bx, by) <> _ : +List<B.Lead>}
      {==}

def cat(as: +List<B.Tile>, bs: +List<B.Tile>, +bx: Bool, +by: Bool) ->
    {up_tiles(List.append(&2, B.Tile, as, bs), bx, by) ==
      List.append(&2, B.Tile, up_tiles(as, bx, by), up_tiles(bs, bx, by)) : +List<B.Tile>}:
  match as:
    case Nil{}:
      {==}
    case Con{+a, +r}:
      %cat(r, bs, bx, by) : {up_tile(a, bx, by) <> up_tiles(List.append(&2, B.Tile, r, bs), bx, by) ==
        up_tile(a, bx, by) <> _ : +List<B.Tile>}
      {==}

def grouped_up(+ls: +List<B.Lead>, +bx: Bool, +by: Bool) ->
    {up_leads(B.grouped(ls), bx, by) == B.grouped(up_leads(ls, bx, by)) : +List<B.Lead>}:
  +was = up_leads(B.grouped(ls), bx, by)
  %first_item_up(ls, bx, by) : {was == List.append(&2, B.Lead, B.group(up_leads(ls, bx, by), _, True{}),
    B.group(up_leads(ls, bx, by), _, False{})) : +List<B.Lead>}
  %group_up(ls, B.first_item(ls), True{}, bx, by) : {was == List.append(&2, B.Lead, _,
    B.group(up_leads(ls, bx, by), B.first_item(ls), False{})) : +List<B.Lead>}
  %group_up(ls, B.first_item(ls), False{}, bx, by) : {was == List.append(&2, B.Lead,
    up_leads(B.group(ls, B.first_item(ls), True{}), bx, by), _) : +List<B.Lead>}
  cat_leads(B.group(ls, B.first_item(ls), True{}), B.group(ls, B.first_item(ls), False{}), bx, by)

def backs_up(ls: +List<B.Lead>, +bx: Bool, +by: Bool) ->
    {up_tiles(B.backs(ls), bx, by) == B.backs(up_leads(ls, bx, by)) : +List<B.Tile>}:
  match ls:
    case Nil{}:
      {==}
    case Con{B.Lead{+item, +entry, +at, +dir, +rate}, +r}:
      +was = up_tiles(B.outside(B.Conveyor{}, at, dir, None{}) <> B.backs(r), bx, by)
      %outside_up(B.Conveyor{}, at, dir, None{}, bx, by) : {was == _ <> B.backs(up_leads(r, bx, by)) : +List<B.Tile>}
      %backs_up(r, bx, by) :
        {was == up_tile(B.outside(B.Conveyor{}, at, dir, None{}), bx, by) <> _ : +List<B.Tile>}
      {==}

def feeds_up(ls: +List<B.Lead>, +k: Nat, +bx: Bool, +by: Bool) ->
    {B.feeds_of(ls, k) == B.feeds_of(up_leads(ls, bx, by), k) : +List<B.Feed>}:
  match ls:
    case Nil{}:
      {==}
    case Con{B.Lead{+item, +entry, at, +dir, +rate}, +r}:
      %feeds_up(r, 1n+k, bx, by) : {B.Feed{entry, dir, k, item, Rate.per_tick(rate)} <> B.feeds_of(r, 1n+k) ==
        B.Feed{entry, dir, k, item, Rate.per_tick(rate)} <> _ : +List<B.Feed>}
      {==}

def node_spot_up(s: Maybe<&2, B.Spot>, +bx: Bool, +by: Bool) ->
    {B.is_node_spot(s) == B.is_node_spot(up_spot(s, bx, by)) : Maybe<&2, Nat>}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{b, x, y, rot, item, to, links}}}:
      match b:
        case B.Smelter{}:
          {==}
        case B.Node{}:
          {==}
        case B.Conveyor{}:
          {==}
        case B.Titanium{}:
          {==}
        case B.Armored{}:
          {==}
        case B.Plastanium{}:
          {==}
        case B.Junction{}:
          {==}
        case B.Bridge{}:
          {==}
        case B.Phase{}:
          {==}
        case B.Sorter{}:
          {==}
        case B.Inverted{}:
          {==}
        case B.Router{}:
          {==}
        case B.Distributor{}:
          {==}
        case B.Overflow{}:
          {==}
        case B.Underflow{}:
          {==}
        case B.Unloader{}:
          {==}
        case B.Driver{}:
          {==}
        case B.Void{}:
          {==}

def grid_up(gs: +List<Game.Link>, +tiles: +List<B.Tile>, +bx: Bool, +by: Bool) ->
    {B.grid_nodes(gs, tiles) == B.grid_nodes(up_links(gs, bx, by), up_tiles(tiles, bx, by)) : +List<Nat>}:
  match gs:
    case Nil{}:
      {==}
    case Con{Game.Link{+x, +y}, +r}:
      +was = B.grid_nodes(Game.Link{x, y} <> r, tiles)
      %find4_up(tiles, 0n, x, y, bx, by) : {was == B.cons_some(B.is_node_spot(_),
        B.grid_nodes(up_links(r, bx, by), up_tiles(tiles, bx, by))) : +List<Nat>}
      %node_spot_up(B.find(tiles, 0n, 4n+x, 4n+y), bx, by) : {was == B.cons_some(_,
        B.grid_nodes(up_links(r, bx, by), up_tiles(tiles, bx, by))) : +List<Nat>}
      %grid_up(r, tiles, bx, by) : {was == B.cons_some(B.is_node_spot(B.find(tiles, 0n, 4n+x, 4n+y)), _) : +List<Nat>}
      {==}

def len_up(ts: +List<B.Tile>, +bx: Bool, +by: Bool) -> {B.tlen(ts) == B.tlen(up_tiles(ts, bx, by)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{t, +r}:
      %len_up(r, bx, by) : {1n+B.tlen(r) == 1n+_ : Nat}
      {==}

def up_site(s: B.Site, +bx: Bool, +by: Bool) -> B.Site:
  match s:
    case B.Site{places, feeds, nodes, own}:
      B.Site{up_tiles(places, bx, by), feeds, nodes, own}

def cat5(+a: +List<B.Tile>, +b: +List<B.Tile>, +c: +List<B.Tile>, +d: +List<B.Tile>, +e: +List<B.Tile>) ->
    +List<B.Tile>:
  List.append(&2, B.Tile, a, List.append(&2, B.Tile, b, List.append(&2, B.Tile, c, List.append(&2, B.Tile, d, e))))

def cat5_up(+a: +List<B.Tile>, +b: +List<B.Tile>, +c: +List<B.Tile>, +d: +List<B.Tile>, +e: +List<B.Tile>, +bx: Bool,
  +by: Bool) -> {up_tiles(cat5(a, b, c, d, e), bx, by) == cat5(up_tiles(a, bx, by), up_tiles(b, bx, by),
    up_tiles(c, bx, by), up_tiles(d, bx, by), up_tiles(e, bx, by)) : +List<B.Tile>}:
  +was = up_tiles(cat5(a, b, c, d, e), bx, by)
  +de = List.append(&2, B.Tile, d, e)
  +cde = List.append(&2, B.Tile, c, de)
  +bcde = List.append(&2, B.Tile, b, cde)
  %cat(d, e, bx, by) : {was == List.append(&2, B.Tile, up_tiles(a, bx, by), List.append(&2, B.Tile,
    up_tiles(b, bx, by), List.append(&2, B.Tile, up_tiles(c, bx, by), _))) : +List<B.Tile>}
  %cat(c, de, bx, by) : {was == List.append(&2, B.Tile, up_tiles(a, bx, by), List.append(&2, B.Tile,
    up_tiles(b, bx, by), _)) : +List<B.Tile>}
  %cat(b, cde, bx, by) : {was == List.append(&2, B.Tile, up_tiles(a, bx, by), _) : +List<B.Tile>}
  cat(a, bcde, bx, by)

# Taking the leads and drains apart gives plain lists.
def site_split(+ts: +List<B.Tile>, l: B.Leads, d: B.Drains, +grid: +List<Game.Link>, +bx: Bool, +by: Bool) ->
    {up_site(B.site_of(ts, l, d, grid), bx, by) == B.site_of(up_tiles(ts, bx, by), up_all(l, bx, by),
      up_drains(d, bx, by), up_links(grid, bx, by)) : B.Site}:
  match l:
    case B.Leads{+es, +ls, +gs}:
      match d:
        case B.Drains{+ds, +vs}:
          +was = up_site(B.site_of(ts, B.Leads{es, ls, gs}, B.Drains{ds, vs}, grid), bx, by)
          +k = Nat.add(B.tlen(ts), Nat.add(B.tlen(es), B.tlen(ds)))
          %grouped_up(ls, bx, by) : {was == B.Site{cat5(up_tiles(ts, bx, by), up_tiles(es, bx, by),
              up_tiles(ds, bx, by), B.backs(_), up_tiles(vs, bx, by)), B.feeds_of(_, Nat.add(B.tlen(up_tiles(ts, bx, by)),
              Nat.add(B.tlen(up_tiles(es, bx, by)), B.tlen(up_tiles(ds, bx, by))))),
              B.grid_nodes(up_links(grid, bx, by), up_tiles(ts, bx, by)), gs} : B.Site}
          %backs_up(B.grouped(ls), bx, by) : {was == B.Site{cat5(up_tiles(ts, bx, by), up_tiles(es, bx, by),
              up_tiles(ds, bx, by), _, up_tiles(vs, bx, by)), B.feeds_of(up_leads(B.grouped(ls), bx, by),
              Nat.add(B.tlen(up_tiles(ts, bx, by)), Nat.add(B.tlen(up_tiles(es, bx, by)), B.tlen(up_tiles(ds, bx, by))))),
              B.grid_nodes(up_links(grid, bx, by), up_tiles(ts, bx, by)), gs} : B.Site}
          %cat5_up(ts, es, ds, B.backs(B.grouped(ls)), vs, bx, by) : {was == B.Site{_,
              B.feeds_of(up_leads(B.grouped(ls), bx, by),
              Nat.add(B.tlen(up_tiles(ts, bx, by)), Nat.add(B.tlen(up_tiles(es, bx, by)), B.tlen(up_tiles(ds, bx, by))))),
              B.grid_nodes(up_links(grid, bx, by), up_tiles(ts, bx, by)), gs} : B.Site}
          +ps = up_tiles(cat5(ts, es, ds, B.backs(B.grouped(ls)), vs), bx, by)
          %grid_up(grid, ts, bx, by) : {was == B.Site{ps, B.feeds_of(up_leads(B.grouped(ls), bx, by),
              Nat.add(B.tlen(up_tiles(ts, bx, by)), Nat.add(B.tlen(up_tiles(es, bx, by)), B.tlen(up_tiles(ds, bx, by))))),
              _, gs} : B.Site}
          %len_up(ts, bx, by) : {was == B.Site{ps, B.feeds_of(up_leads(B.grouped(ls), bx, by),
              Nat.add(_, Nat.add(B.tlen(up_tiles(es, bx, by)), B.tlen(up_tiles(ds, bx, by))))),
              B.grid_nodes(grid, ts), gs} : B.Site}
          %len_up(es, bx, by) : {was == B.Site{ps, B.feeds_of(up_leads(B.grouped(ls), bx, by),
              Nat.add(B.tlen(ts), Nat.add(_, B.tlen(up_tiles(ds, bx, by))))), B.grid_nodes(grid, ts), gs} : B.Site}
          %len_up(ds, bx, by) : {was == B.Site{ps, B.feeds_of(up_leads(B.grouped(ls), bx, by),
              Nat.add(B.tlen(ts), Nat.add(B.tlen(es), _))), B.grid_nodes(grid, ts), gs} : B.Site}
          %feeds_up(B.grouped(ls), k, bx, by) : {was == B.Site{ps, _, B.grid_nodes(grid, ts), gs} : B.Site}
          {==}

def site_up(d: B.Design, +bx: Bool, +by: Bool) ->
    {up_site(B.site(d), bx, by) == B.site(up_design(d, bx, by)) : B.Site}:
  match d:
    case B.Design{B.Layout{w, h, +tiles}, +ins, +outs, +grid}:
      +ts = B.shift(tiles)
      +was = up_site(B.site_of(ts, B.leads(ins, ts, B.tlen(ts)), B.drains(outs, ts), grid), bx, by)
      %shift_up(tiles, bx, by) : {was == B.site_of(_, B.leads(up_ins(ins, bx, by), _, B.tlen(_)),
        B.drains(up_outs(outs, bx, by), _), up_links(grid, bx, by)) : B.Site}
      +us = up_tiles(ts, bx, by)
      %len_up(ts, bx, by) : {was == B.site_of(us, B.leads(up_ins(ins, bx, by), us, _),
        B.drains(up_outs(outs, bx, by), us), up_links(grid, bx, by)) : B.Site}
      %leads_up(ins, ts, B.tlen(ts), bx, by) : {was == B.site_of(us, _, B.drains(up_outs(outs, bx, by), us),
        up_links(grid, bx, by)) : B.Site}
      %drains_up(outs, ts, bx, by) : {was == B.site_of(us, up_all(B.leads(ins, ts, B.tlen(ts)), bx, by), _,
        up_links(grid, bx, by)) : B.Site}
      site_split(ts, B.leads(ins, ts, B.tlen(ts)), B.drains(outs, ts), grid, bx, by)


# ---- The machine built from a moved site is the same ----

def side_up(b: Bool, +p: Nat, +s: Nat, +q: Nat, +r: Nat) ->
    {Bool.and(Nat.is_lt(p, Nat.add(q, r)), Nat.is_lt(q, Nat.add(p, s))) ==
      Bool.and(Nat.is_lt(up(b, p), Nat.add(up(b, q), r)), Nat.is_lt(up(b, q), Nat.add(up(b, p), s))) : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def eq_up(b: Bool, p: Nat, q: Nat) -> {Nat.is_eq(p, q) == Nat.is_eq(up(b, p), up(b, q)) : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def lt_up(b: Bool, p: Nat, q: Nat) -> {Nat.is_lt(p, q) == Nat.is_lt(up(b, p), up(b, q)) : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

# touching for blocks of any two sizes.
def sides(+px: Nat, +py: Nat, +ps: Nat, +qx: Nat, +qy: Nat, +qs: Nat) -> Maybe<&2, Game.Rot>:
  +ox = Nat.is_lt(px, Nat.add(qx, qs)) && Nat.is_lt(qx, Nat.add(px, ps))
  +oy = Nat.is_lt(py, Nat.add(qy, qs)) && Nat.is_lt(qy, Nat.add(py, ps))
  M.toward(oy && Nat.is_eq(qx, Nat.add(px, ps)), ox && Nat.is_eq(qy, Nat.add(py, ps)),
    oy && Nat.is_eq(Nat.add(qx, qs), px), ox && Nat.is_eq(Nat.add(qy, qs), py))

def sides_up(+px: Nat, +py: Nat, +ps: Nat, +qx: Nat, +qy: Nat, +qs: Nat, bx: Bool, by: Bool) ->
    {sides(px, py, ps, qx, qy, qs) == sides(up(bx, px), up(by, py), ps, up(bx, qx), up(by, qy), qs) :
      Maybe<&2, Game.Rot>}:
  match bx by:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def touching_up(p: B.Tile, q: B.Tile, +bx: Bool, +by: Bool) ->
    {B.touching(p, q) == B.touching(up_tile(p, bx, by), up_tile(q, bx, by)) : Maybe<&2, Game.Rot>}:
  match p:
    case B.Tile{+pb, +px, +py, pr, pi, pt, pl}:
      match q:
        case B.Tile{+qb, +qx, +qy, qr, qi, qt, ql}:
          sides_up(px, py, B.size(pb), qx, qy, B.size(qb), bx, by)

def near_up(qs: +List<B.Tile>, +k: Nat, +p: B.Tile, +bx: Bool, +by: Bool) ->
    {B.near(qs, k, p) == B.near(up_tiles(qs, bx, by), k, up_tile(p, bx, by)) : +List<B.Way>}:
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      +was = B.near(q <> r, k, p)
      %touching_up(p, q, bx, by) :
        {was == B.way_if(_, k, B.near(up_tiles(r, bx, by), 1n+k, up_tile(p, bx, by))) : +List<B.Way>}
      %near_up(r, 1n+k, p, bx, by) : {was == B.way_if(B.touching(p, q), k, _) : +List<B.Way>}
      {==}

# Bridge links

def points_up(to: Maybe<&2, Game.Link>, +x: Nat, +y: Nat, +bx: Bool, +by: Bool) ->
    {B.points_at(to, x, y) == B.points_at(up_to(to, bx, by), up(bx, x), up(by, y)) : Bool}:
  match to:
    case None{}:
      {==}
    case Some{Game.Link{+a, +b}}:
      %eq_up(bx, a, x) : {Bool.and(Nat.is_eq(a, x), Nat.is_eq(b, y)) ==
        Bool.and(_, Nat.is_eq(up(by, b), up(by, y))) : Bool}
      %eq_up(by, b, y) : {Bool.and(Nat.is_eq(a, x), Nat.is_eq(b, y)) == Bool.and(Nat.is_eq(a, x), _) : Bool}
      {==}

# link_hit with the way back already looked up.
def link_at(+back: Bool, +k: Nat, +kind: Bool, +far: Nat, +qx: Nat, +qy: Nat, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat) ->
    Maybe<&2, B.Way>:
  B.way_or(kind && (Nat.is_eq(qx, tx) && (Nat.is_eq(qy, ty) &&
    ((Nat.is_eq(x, tx) || Nat.is_eq(y, ty)) && (Nat.is_le(B.dist(x, tx), far) &&
    (Nat.is_le(B.dist(y, ty), far) && Bool.not(back)))))), B.Way{k, B.link_dir(x, y, tx, ty)})

def link_at_up(+back: Bool, +k: Nat, +kind: Bool, +far: Nat, +qx: Nat, +qy: Nat, +x: Nat, +y: Nat, +tx: Nat,
  +ty: Nat, bx: Bool, by: Bool) -> {link_at(back, k, kind, far, qx, qy, x, y, tx, ty) ==
    link_at(back, k, kind, far, up(bx, qx), up(by, qy), up(bx, x), up(by, y), up(bx, tx), up(by, ty)) :
      Maybe<&2, B.Way>}:
  match bx by:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def link_hit_up(s: Maybe<&2, B.Spot>, +b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat, +bx: Bool, +by: Bool) ->
    {B.link_hit(s, b, x, y, tx, ty) ==
      B.link_hit(up_spot(s, bx, by), b, up(bx, x), up(by, y), up(bx, tx), up(by, ty)) : Maybe<&2, B.Way>}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{+k, B.Tile{+qb, +qx, +qy, qrot, qitem, +qto, qlinks}}}:
      %points_up(qto, x, y, bx, by) : {link_at(B.points_at(qto, x, y), k, B.same_span(b, qb), B.reach(b), qx, qy, x, y,
        tx, ty) == link_at(_, k, B.same_span(b, qb), B.reach(b), up(bx, qx), up(by, qy), up(bx, x), up(by, y),
        up(bx, tx), up(by, ty)) : Maybe<&2, B.Way>}
      link_at_up(B.points_at(qto, x, y), k, B.same_span(b, qb), B.reach(b), qx, qy, x, y, tx, ty, bx, by)

def link_way_up(+ps: +List<B.Tile>, t: B.Tile, +bx: Bool, +by: Bool) ->
    {B.link_way(ps, t) == B.link_way(up_tiles(ps, bx, by), up_tile(t, bx, by)) : Maybe<&2, B.Way>}:
  match t:
    case B.Tile{+b, +x, +y, rot, item, to, links}:
      match to:
        case None{}:
          {==}
        case Some{Game.Link{+tx, +ty}}:
          %find_up(ps, 0n, tx, ty, bx, by) : {B.link_hit(B.find(ps, 0n, tx, ty), b, x, y, tx, ty) ==
            B.link_hit(_, b, up(bx, x), up(by, y), up(bx, tx), up(by, ty)) : Maybe<&2, B.Way>}
          link_hit_up(B.find(ps, 0n, tx, ty), b, x, y, tx, ty, bx, by)

def comes_up(ps: +List<B.Tile>, +places: +List<B.Tile>, +i: Nat, +d: Game.Rot, +bx: Bool, +by: Bool) ->
    {B.any_comes(ps, places, i, d) == B.any_comes(up_tiles(ps, bx, by), up_tiles(places, bx, by), i, d) : Bool}:
  match ps:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      +was = B.any_comes(p <> r, places, i, d)
      %link_way_up(places, p, bx, by) : {was == Bool.or(B.comes(_, i, d),
        B.any_comes(up_tiles(r, bx, by), up_tiles(places, bx, by), i, d)) : Bool}
      %comes_up(r, places, i, d, bx, by) : {was == Bool.or(B.comes(B.link_way(places, p), i, d), _) : Bool}
      {==}

def open_up(+ps: +List<B.Tile>, +i: Nat, +bx: Bool, +by: Bool) ->
    {B.open_sides(ps, i) == B.open_sides(up_tiles(ps, bx, by), i) : B.Sides}:
  +us = up_tiles(ps, bx, by)
  +was = B.open_sides(ps, i)
  %comes_up(ps, ps, i, Game.East{}, bx, by) : {was == B.Sides{Bool.not(_), Bool.not(B.any_comes(us, us, i, Game.North{})),
    Bool.not(B.any_comes(us, us, i, Game.West{})), Bool.not(B.any_comes(us, us, i, Game.South{}))} : B.Sides}
  %comes_up(ps, ps, i, Game.North{}, bx, by) : {was == B.Sides{Bool.not(B.any_comes(ps, ps, i, Game.East{})), Bool.not(_),
    Bool.not(B.any_comes(us, us, i, Game.West{})), Bool.not(B.any_comes(us, us, i, Game.South{}))} : B.Sides}
  %comes_up(ps, ps, i, Game.West{}, bx, by) : {was == B.Sides{Bool.not(B.any_comes(ps, ps, i, Game.East{})),
    Bool.not(B.any_comes(ps, ps, i, Game.North{})), Bool.not(_), Bool.not(B.any_comes(us, us, i, Game.South{}))} : B.Sides}
  %comes_up(ps, ps, i, Game.South{}, bx, by) : {was == B.Sides{Bool.not(B.any_comes(ps, ps, i, Game.East{})),
    Bool.not(B.any_comes(ps, ps, i, Game.North{})), Bool.not(B.any_comes(ps, ps, i, Game.West{})), Bool.not(_)} : B.Sides}
  {==}

# Power

def block_up(t: B.Tile, +bx: Bool, +by: Bool) -> {B.block_of(t) == B.block_of(up_tile(t, bx, by)) : B.Block}:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      {==}

def rot_up(t: B.Tile, +bx: Bool, +by: Bool) -> {B.rot_of(t) == B.rot_of(up_tile(t, bx, by)) : Game.Rot}:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      {==}

def set_up(t: B.Tile, +bx: Bool, +by: Bool) -> {B.set_of(t) == B.set_of(up_tile(t, bx, by)) : Maybe<&2, M.Item>}:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      {==}

def two_up(+n: Nat) -> {2n+Nat.mul(2n, n) == Nat.mul(2n, 1n+n) : Nat}:
  %Equal.sym(Nat, Nat.add(n, 1n+Nat.add(n, 0n)), 1n+Nat.add(n, Nat.add(n, 0n)), A.add_succ(n, Nat.add(n, 0n))) :
    {2n+Nat.add(n, Nat.add(n, 0n)) == 1n+_ : Nat}
  {==}

def gap_up(b: Bool, +n: Nat, +s: Nat, +lo: Nat, +r: Nat) -> {B.gap(Nat.add(Nat.mul(2n, n), s), lo, r) ==
    B.gap(Nat.add(Nat.mul(2n, up(b, n)), s), up(b, lo), r) : Nat}:
  match b:
    case True{}:
      +was = B.gap(Nat.add(Nat.mul(2n, n), s), lo, r)
      %two_up(n) : {was == Nat.add(Nat.sub(Nat.mul(2n, 1n+lo), Nat.add(_, s)),
        Nat.sub(Nat.add(_, s), Nat.mul(2n, 1n+Nat.add(lo, r)))) : Nat}
      %two_up(lo) : {was == Nat.add(Nat.sub(_, Nat.add(2n+Nat.mul(2n, n), s)),
        Nat.sub(Nat.add(2n+Nat.mul(2n, n), s), Nat.mul(2n, 1n+Nat.add(lo, r)))) : Nat}
      %two_up(Nat.add(lo, r)) : {was == Nat.add(Nat.sub(Nat.mul(2n, lo), Nat.add(Nat.mul(2n, n), s)),
        Nat.sub(Nat.add(2n+Nat.mul(2n, n), s), _)) : Nat}
      {==}
    case False{}:
      {==}

def laser_up(p: B.Tile, q: B.Tile, +bx: Bool, +by: Bool) ->
    {B.laser(p, q) == B.laser(up_tile(p, bx, by), up_tile(q, bx, by)) : Bool}:
  match p:
    case B.Tile{+nb, +nx, +ny, nr, ni, nt, nl}:
      match q:
        case B.Tile{+ob, +ox, +oy, orr, oi, ot, ol}:
          +gx = B.gap(Nat.add(Nat.mul(2n, nx), B.size(nb)), ox, B.size(ob))
          +gy = B.gap(Nat.add(Nat.mul(2n, ny), B.size(nb)), oy, B.size(ob))
          %gap_up(bx, nx, B.size(nb), ox, B.size(ob)) : {Nat.is_lt(Nat.add(B.square(gx), B.square(gy)), 144n) ==
            Nat.is_lt(Nat.add(B.square(_), B.square(B.gap(Nat.add(Nat.mul(2n, up(by, ny)), B.size(nb)), up(by, oy),
              B.size(ob)))), 144n) : Bool}
          %gap_up(by, ny, B.size(nb), oy, B.size(ob)) : {Nat.is_lt(Nat.add(B.square(gx), B.square(gy)), 144n) ==
            Nat.is_lt(Nat.add(B.square(gx), B.square(_)), 144n) : Bool}
          {==}

def and_eq_up(+x: Nat, +y: Nat, +tx: Nat, +ty: Nat, bx: Bool, by: Bool) ->
    {Bool.and(Nat.is_eq(x, tx), Nat.is_eq(y, ty)) ==
      Bool.and(Nat.is_eq(up(bx, x), up(bx, tx)), Nat.is_eq(up(by, y), up(by, ty))) : Bool}:
  match bx by:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def middle_up(+x: Nat, +y: Nat, +tx: Nat, +ty: Nat, bx: Bool, by: Bool) ->
    {Bool.and(Nat.is_eq(1n+x, tx), Nat.is_eq(1n+y, ty)) ==
      Bool.and(Nat.is_eq(1n+up(bx, x), up(bx, tx)), Nat.is_eq(1n+up(by, y), up(by, ty))) : Bool}:
  match bx by:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def own_up(t: B.Tile, +tx: Nat, +ty: Nat, +bx: Bool, +by: Bool) ->
    {B.own_tile(t, tx, ty) == B.own_tile(up_tile(t, bx, by), up(bx, tx), up(by, ty)) : Bool}:
  match t:
    case B.Tile{b, +x, +y, rot, item, to, links}:
      match b:
        case B.Driver{}:
          middle_up(x, y, tx, ty, bx, by)
        case B.Smelter{}:
          and_eq_up(x, y, tx, ty, bx, by)
        case B.Node{}:
          and_eq_up(x, y, tx, ty, bx, by)
        case B.Conveyor{}:
          and_eq_up(x, y, tx, ty, bx, by)
        case B.Titanium{}:
          and_eq_up(x, y, tx, ty, bx, by)
        case B.Armored{}:
          and_eq_up(x, y, tx, ty, bx, by)
        case B.Plastanium{}:
          and_eq_up(x, y, tx, ty, bx, by)
        case B.Junction{}:
          and_eq_up(x, y, tx, ty, bx, by)
        case B.Bridge{}:
          and_eq_up(x, y, tx, ty, bx, by)
        case B.Phase{}:
          and_eq_up(x, y, tx, ty, bx, by)
        case B.Sorter{}:
          and_eq_up(x, y, tx, ty, bx, by)
        case B.Inverted{}:
          and_eq_up(x, y, tx, ty, bx, by)
        case B.Router{}:
          and_eq_up(x, y, tx, ty, bx, by)
        case B.Distributor{}:
          and_eq_up(x, y, tx, ty, bx, by)
        case B.Overflow{}:
          and_eq_up(x, y, tx, ty, bx, by)
        case B.Underflow{}:
          and_eq_up(x, y, tx, ty, bx, by)
        case B.Unloader{}:
          and_eq_up(x, y, tx, ty, bx, by)
        case B.Void{}:
          and_eq_up(x, y, tx, ty, bx, by)

# relink with the geometry already worked out: own, near, far for the target's own tile, the
# laser from here, and the laser from there.
def relink_with(+own: Bool, +near: Bool, +far: Bool, +qb: B.Block, +rs: +List<B.Row>, +a: Nat, +b: Nat) ->
    +List<B.Row>:
  B.toggle_go(own && B.has_nat(B.row_at(rs, a), b),
    Bool.not(Nat.is_eq(a, b)) && (B.has_power(qb) && ((near || (B.is_node(qb) && far)) &&
      ((Bool.not(B.is_node(qb)) || (Nat.is_lt(B.rlen(B.row_at(rs, b)), 10n) || B.has_nat(B.row_at(rs, b), a))) &&
      Nat.is_lt(B.rlen(B.row_at(rs, a)), 10n)))), rs, a, b)

def relink_up(hit: Maybe<&2, B.Spot>, +rs: +List<B.Row>, +a: Nat, +pa: B.Tile, +tx: Nat, +ty: Nat, +bx: Bool,
  +by: Bool) -> {B.relink(hit, rs, a, pa, tx, ty) ==
    B.relink(up_spot(hit, bx, by), rs, a, up_tile(pa, bx, by), up(bx, tx), up(by, ty)) : +List<B.Row>}:
  match hit:
    case None{}:
      {==}
    case Some{B.Spot{+b, +q}}:
      +qu = up_tile(q, bx, by)
      +pu = up_tile(pa, bx, by)
      +was = B.relink(Some{B.Spot{b, q}}, rs, a, pa, tx, ty)
      %block_up(q, bx, by) : {was == relink_with(B.own_tile(qu, up(bx, tx), up(by, ty)), B.laser(pu, qu), B.laser(qu, pu),
        _, rs, a, b) : +List<B.Row>}
      %own_up(q, tx, ty, bx, by) :
        {was == relink_with(_, B.laser(pu, qu), B.laser(qu, pu), B.block_of(q), rs, a, b) : +List<B.Row>}
      %laser_up(pa, q, bx, by) :
        {was == relink_with(B.own_tile(q, tx, ty), _, B.laser(qu, pu), B.block_of(q), rs, a, b) : +List<B.Row>}
      %laser_up(q, pa, bx, by) :
        {was == relink_with(B.own_tile(q, tx, ty), B.laser(pa, q), _, B.block_of(q), rs, a, b) : +List<B.Row>}
      {==}

def node_links_up(ks: +List<Game.Link>, +ps: +List<B.Tile>, +rs: +List<B.Row>, +a: Nat, +pa: B.Tile, +bx: Bool,
  +by: Bool) -> {B.node_links(ks, ps, rs, a, pa) ==
    B.node_links(up_links(ks, bx, by), up_tiles(ps, bx, by), rs, a, up_tile(pa, bx, by)) : +List<B.Row>}:
  match ks:
    case Nil{}:
      {==}
    case Con{Game.Link{+tx, +ty}, +r}:
      +was = B.node_links(Game.Link{tx, ty} <> r, ps, rs, a, pa)
      %find_up(ps, 0n, tx, ty, bx, by) : {was == B.node_links(up_links(r, bx, by), up_tiles(ps, bx, by),
        B.relink(_, rs, a, up_tile(pa, bx, by), up(bx, tx), up(by, ty)), a, up_tile(pa, bx, by)) : +List<B.Row>}
      %relink_up(B.find(ps, 0n, tx, ty), rs, a, pa, tx, ty, bx, by) : {was == B.node_links(up_links(r, bx, by),
        up_tiles(ps, bx, by), _, a, up_tile(pa, bx, by)) : +List<B.Row>}
      node_links_up(r, ps, B.relink(B.find(ps, 0n, tx, ty), rs, a, pa, tx, ty), a, pa, bx, by)

def up_some(ks: Maybe<&2, +List<Game.Link>>, +bx: Bool, +by: Bool) -> Maybe<&2, +List<Game.Link>>:
  match ks:
    case None{}:
      None{}
    case Some{l}:
      Some{up_links(l, bx, by)}

def node_of_up(t: B.Tile, +bx: Bool, +by: Bool) ->
    {up_some(B.node_of(t), bx, by) == B.node_of(up_tile(t, bx, by)) : Maybe<&2, +List<Game.Link>>}:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      match b:
        case B.Smelter{}:
          {==}
        case B.Node{}:
          {==}
        case B.Conveyor{}:
          {==}
        case B.Titanium{}:
          {==}
        case B.Armored{}:
          {==}
        case B.Plastanium{}:
          {==}
        case B.Junction{}:
          {==}
        case B.Bridge{}:
          {==}
        case B.Phase{}:
          {==}
        case B.Sorter{}:
          {==}
        case B.Inverted{}:
          {==}
        case B.Router{}:
          {==}
        case B.Distributor{}:
          {==}
        case B.Overflow{}:
          {==}
        case B.Underflow{}:
          {==}
        case B.Unloader{}:
          {==}
        case B.Driver{}:
          {==}
        case B.Void{}:
          {==}

def wire_one_up(ks: Maybe<&2, +List<Game.Link>>, +ps: +List<B.Tile>, +rs: +List<B.Row>, +k: Nat, +t: B.Tile, +bx: Bool,
  +by: Bool) -> {B.wire_one(ks, ps, rs, k, t) ==
    B.wire_one(up_some(ks, bx, by), up_tiles(ps, bx, by), rs, k, up_tile(t, bx, by)) : +List<B.Row>}:
  match ks:
    case None{}:
      {==}
    case Some{+links}:
      node_links_up(links, ps, B.clear(B.row_at(rs, k), rs, k), k, t, bx, by)

def wire_up(qs: +List<B.Tile>, +k: Nat, +ps: +List<B.Tile>, +rs: +List<B.Row>, +bx: Bool, +by: Bool) ->
    {B.wire(qs, k, ps, rs) == B.wire(up_tiles(qs, bx, by), k, up_tiles(ps, bx, by), rs) : +List<B.Row>}:
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +was = B.wire(t <> r, k, ps, rs)
      %node_of_up(t, bx, by) : {was == B.wire(up_tiles(r, bx, by), 1n+k, up_tiles(ps, bx, by),
        B.wire_one(_, up_tiles(ps, bx, by), rs, k, up_tile(t, bx, by))) : +List<B.Row>}
      %wire_one_up(B.node_of(t), ps, rs, k, t, bx, by) : {was == B.wire(up_tiles(r, bx, by), 1n+k, up_tiles(ps, bx, by), _) :
        +List<B.Row>}
      wire_up(r, 1n+k, ps, B.wire_one(B.node_of(t), ps, rs, k, t), bx, by)

def no_rows_up(ps: +List<B.Tile>, +bx: Bool, +by: Bool) ->
    {B.no_rows(ps) == B.no_rows(up_tiles(ps, bx, by)) : +List<B.Row>}:
  match ps:
    case Nil{}:
      {==}
    case Con{t, +r}:
      %no_rows_up(r, bx, by) : {B.Row{Nil{}} <> B.no_rows(r) == B.Row{Nil{}} <> _ : +List<B.Row>}
      {==}

def near_with(+side: Maybe<&2, Game.Rot>, +p: B.Block, +q: B.Block) -> Bool:
  B.is_side(side) && (B.has_power(p) && (B.has_power(q) && (B.is_node(p) || B.is_node(q))))

def near_power_up(+p: B.Tile, +q: B.Tile, +bx: Bool, +by: Bool) ->
    {B.near_power(p, q) == B.near_power(up_tile(p, bx, by), up_tile(q, bx, by)) : Bool}:
  +was = B.near_power(p, q)
  %touching_up(p, q, bx, by) :
    {was == near_with(_, B.block_of(up_tile(p, bx, by)), B.block_of(up_tile(q, bx, by))) : Bool}
  %block_up(p, bx, by) : {was == near_with(B.touching(p, q), _, B.block_of(up_tile(q, bx, by))) : Bool}
  %block_up(q, bx, by) : {was == near_with(B.touching(p, q), B.block_of(p), _) : Bool}
  {==}

def any_on_up(ps: +List<B.Tile>, on: +List<Bool>, +k: Nat, +pi: B.Tile, +mine: +List<Nat>, +bx: Bool, +by: Bool) ->
    {B.any_on(ps, on, k, pi, mine) == B.any_on(up_tiles(ps, bx, by), on, k, up_tile(pi, bx, by), mine) : Bool}:
  match ps on:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{o, os}:
      {==}
    case Con{pj, r} Nil{}:
      {==}
    case Con{+pj, +r} Con{+o, +os}:
      +was = B.any_on(pj <> r, o <> os, k, pi, mine)
      %near_power_up(pi, pj, bx, by) : {was == Bool.or(Bool.and(o, Bool.or(B.has_nat(mine, k), _)),
        B.any_on(up_tiles(r, bx, by), os, 1n+k, up_tile(pi, bx, by), mine)) : Bool}
      %any_on_up(r, os, 1n+k, pi, mine, bx, by) :
        {was == Bool.or(Bool.and(o, Bool.or(B.has_nat(mine, k), B.near_power(pi, pj))), _) : Bool}
      {==}

def round_up(qs: +List<B.Tile>, old: +List<Bool>, +k: Nat, +ps: +List<B.Tile>, +on: +List<Bool>, +rs: +List<B.Row>,
  +bx: Bool, +by: Bool) -> {B.round(qs, old, k, ps, on, rs) ==
    B.round(up_tiles(qs, bx, by), old, k, up_tiles(ps, bx, by), on, rs) : +List<Bool>}:
  match qs old:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{o, os}:
      {==}
    case Con{p, r} Nil{}:
      {==}
    case Con{+p, +r} Con{+o, +os}:
      +was = B.round(p <> r, o <> os, k, ps, on, rs)
      %any_on_up(ps, on, 0n, p, B.row_at(rs, k), bx, by) :
        {was == Bool.or(o, _) <> B.round(up_tiles(r, bx, by), os, 1n+k, up_tiles(ps, bx, by), on, rs) : +List<Bool>}
      %round_up(r, os, 1n+k, ps, on, rs, bx, by) :
        {was == Bool.or(o, B.any_on(ps, on, 0n, p, B.row_at(rs, k))) <> _ : +List<Bool>}
      {==}

def spread_up(fuel: Nat, +ps: +List<B.Tile>, +rs: +List<B.Row>, +on: +List<Bool>, +bx: Bool, +by: Bool) ->
    {B.spread(fuel, ps, rs, on) == B.spread(fuel, up_tiles(ps, bx, by), rs, on) : +List<Bool>}:
  match fuel:
    case 0n:
      {==}
    case 1n++f:
      %round_up(ps, on, 0n, ps, on, rs, bx, by) :
        {B.spread(1n+f, ps, rs, on) == B.spread(f, up_tiles(ps, bx, by), rs, _) : +List<Bool>}
      spread_up(f, ps, rs, B.round(ps, on, 0n, ps, on, rs), bx, by)

def members_up(ps: +List<B.Tile>, +bx: Bool, +by: Bool) -> {B.members(ps) == B.members(up_tiles(ps, bx, by)) : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %block_up(t, bx, by) :
        {B.members(t <> r) == Nat.add(M.ones(B.has_power(_)), B.members(up_tiles(r, bx, by))) : Nat}
      %members_up(r, bx, by) : {B.members(t <> r) == Nat.add(M.ones(B.has_power(B.block_of(t))), _) : Nat}
      {==}

def lit_up(ps: +List<B.Tile>, +k: Nat, +nodes: +List<Nat>, +own: +List<Nat>, +rs: +List<B.Row>, +bx: Bool, +by: Bool) ->
    {B.lit_first(ps, k, nodes, own, rs) == B.lit_first(up_tiles(ps, bx, by), k, nodes, own, rs) : +List<Bool>}:
  match ps:
    case Nil{}:
      {==}
    case Con{t, +r}:
      +on = (B.has_nat(nodes, k) && Nat.is_lt(B.rlen(B.row_at(rs, k)), 10n)) || B.has_nat(own, k)
      %lit_up(r, 1n+k, nodes, own, rs, bx, by) : {on <> B.lit_first(r, 1n+k, nodes, own, rs) == on <> _ : +List<Bool>}
      {==}

def power_with(+ps: +List<B.Tile>, +nodes: +List<Nat>, +own: +List<Nat>, +rs: +List<B.Row>) -> +List<Bool>:
  B.spread(B.members(ps), ps, rs, B.lit_first(ps, 0n, nodes, own, rs))

def power_with_up(+ps: +List<B.Tile>, +nodes: +List<Nat>, +own: +List<Nat>, +rs: +List<B.Row>, +bx: Bool, +by: Bool) ->
    {power_with(ps, nodes, own, rs) == power_with(up_tiles(ps, bx, by), nodes, own, rs) : +List<Bool>}:
  +us = up_tiles(ps, bx, by)
  %members_up(ps, bx, by) : {power_with(ps, nodes, own, rs) == B.spread(_, us, rs, B.lit_first(us, 0n, nodes, own, rs)) :
    +List<Bool>}
  %lit_up(ps, 0n, nodes, own, rs, bx, by) :
    {power_with(ps, nodes, own, rs) == B.spread(B.members(ps), us, rs, _) : +List<Bool>}
  spread_up(B.members(ps), ps, rs, B.lit_first(ps, 0n, nodes, own, rs), bx, by)

# Which buildings have power doesn't change.
def power_up(+ps: +List<B.Tile>, +nodes: +List<Nat>, +own: +List<Nat>, +bx: Bool, +by: Bool) ->
    {B.power(ps, nodes, own) == B.power(up_tiles(ps, bx, by), nodes, own) : +List<Bool>}:
  +us = up_tiles(ps, bx, by)
  %no_rows_up(ps, bx, by) :
    {power_with(ps, nodes, own, B.wire(ps, 0n, ps, B.no_rows(ps))) == power_with(us, nodes, own, B.wire(us, 0n, us, _)) :
      +List<Bool>}
  %wire_up(ps, 0n, ps, B.no_rows(ps), bx, by) :
    {power_with(ps, nodes, own, B.wire(ps, 0n, ps, B.no_rows(ps))) == power_with(us, nodes, own, _) : +List<Bool>}
  power_with_up(ps, nodes, own, B.wire(ps, 0n, ps, B.no_rows(ps)), bx, by)


# Looking up a building

def get_up(ps: +List<B.Tile>, k: Nat, +bx: Bool, +by: Bool) -> {up_maybe(List.get(&2, B.Tile, ps, k), bx, by) ==
    List.get(&2, B.Tile, up_tiles(ps, bx, by), k) : Maybe<&2, B.Tile>}:
  match ps k:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+p:
      {==}
    case Con{t, r} 0n:
      {==}
    case Con{t, r} 1n+p:
      get_up(r, p, bx, by)

def tile_at_up(+ps: +List<B.Tile>, k: Maybe<&2, Nat>, +bx: Bool, +by: Bool) ->
    {up_maybe(B.tile_at(ps, k), bx, by) == B.tile_at(up_tiles(ps, bx, by), k) : Maybe<&2, B.Tile>}:
  match k:
    case None{}:
      {==}
    case Some{i}:
      get_up(ps, i, bx, by)

def facing_up(t: Maybe<&2, B.Tile>, rot: Game.Rot, +bx: Bool, +by: Bool) ->
    {B.belt_facing(t, rot) == B.belt_facing(up_maybe(t, bx, by), rot) : Bool}:
  match t:
    case None{}:
      {==}
    case Some{B.Tile{b, x, y, r, item, to, links}}:
      {==}

def tray_tile_up(t: Maybe<&2, B.Tile>, +bx: Bool, +by: Bool) ->
    {B.tray_tile(t) == B.tray_tile(up_maybe(t, bx, by)) : Bool}:
  match t:
    case None{}:
      {==}
    case Some{B.Tile{b, x, y, r, item, to, links}}:
      {==}

def rot_get_up(t: Maybe<&2, B.Tile>, +bx: Bool, +by: Bool) ->
    {B.rot_get(t) == B.rot_get(up_maybe(t, bx, by)) : Game.Rot}:
  match t:
    case None{}:
      {==}
    case Some{B.Tile{b, x, y, r, item, to, links}}:
      {==}

def is_tray_up(+ps: +List<B.Tile>, +k: Maybe<&2, Nat>, +bx: Bool, +by: Bool) ->
    {B.is_tray(ps, k) == B.is_tray(up_tiles(ps, bx, by), k) : Bool}:
  %tile_at_up(ps, k, bx, by) : {B.is_tray(ps, k) == B.tray_tile(_) : Bool}
  tray_tile_up(B.tile_at(ps, k), bx, by)

def rot_at_up(+ps: +List<B.Tile>, +k: Maybe<&2, Nat>, +bx: Bool, +by: Bool) ->
    {B.rot_at(ps, k) == B.rot_at(up_tiles(ps, bx, by), k) : Game.Rot}:
  %tile_at_up(ps, k, bx, by) : {B.rot_at(ps, k) == B.rot_get(_) : Game.Rot}
  rot_get_up(B.tile_at(ps, k), bx, by)

# Parts, except plastanium conveyors

def track_up(speed: U32, armored: Bool, +rot: Game.Rot, +front: Maybe<&2, Nat>, +ps: +List<B.Tile>, +bx: Bool,
  +by: Bool) -> {B.track(speed, armored, rot, front, ps) == B.track(speed, armored, rot, front, up_tiles(ps, bx, by)) :
    B.Part}:
  +was = B.track(speed, armored, rot, front, ps)
  %tile_at_up(ps, front, bx, by) : {was == B.Track{speed, armored, rot, front, B.belt_facing(_, rot)} : B.Part}
  %facing_up(B.tile_at(ps, front), rot, bx, by) : {was == B.Track{speed, armored, rot, front, _} : B.Part}
  {==}

def span_up(phase: Bool, on: Bool, +ps: +List<B.Tile>, +t: B.Tile, +i: Nat, ws: +List<B.Way>, +bx: Bool, +by: Bool) ->
    {B.Span{phase, on, B.link_way(ps, t), B.open_sides(ps, i), ws} == B.Span{phase, on,
      B.link_way(up_tiles(ps, bx, by), up_tile(t, bx, by)), B.open_sides(up_tiles(ps, bx, by), i), ws} : B.Part}:
  %link_way_up(ps, t, bx, by) : {B.Span{phase, on, B.link_way(ps, t), B.open_sides(ps, i), ws} ==
    B.Span{phase, on, _, B.open_sides(up_tiles(ps, bx, by), i), ws} : B.Part}
  %open_up(ps, i, bx, by) : {B.Span{phase, on, B.link_way(ps, t), B.open_sides(ps, i), ws} ==
    B.Span{phase, on, B.link_way(ps, t), _, ws} : B.Part}
  {==}

def part_of_up(b: B.Block, +rot: Game.Rot, item: Maybe<&2, M.Item>, +t: B.Tile, timing: M.Timing, +ps: +List<B.Tile>,
  +i: Nat, on: Bool, +ws: +List<B.Way>, +bx: Bool, +by: Bool) -> {B.part_of(b, rot, item, t, timing, ps, i, on, ws) ==
    B.part_of(b, rot, item, up_tile(t, bx, by), timing, up_tiles(ps, bx, by), i, on, ws) : B.Part}:
  match b:
    case B.Conveyor{}:
      track_up(18790482, False{}, rot, B.pick4(B.four(ws), rot), ps, bx, by)
    case B.Titanium{}:
      track_up(43003360, False{}, rot, B.pick4(B.four(ws), rot), ps, bx, by)
    case B.Armored{}:
      track_up(43003360, True{}, rot, B.pick4(B.four(ws), rot), ps, bx, by)
    case B.Bridge{}:
      span_up(False{}, on, ps, t, i, ws, bx, by)
    case B.Phase{}:
      span_up(True{}, on, ps, t, i, ws, bx, by)
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def parts_up(qs: +List<B.Tile>, +k: Nat, +ps: +List<B.Tile>, +timing: M.Timing, +on: +List<Bool>,
  +orders: +List<B.Row>, +bx: Bool, +by: Bool) -> {B.parts(qs, k, ps, timing, on, orders) ==
    B.parts(up_tiles(qs, bx, by), k, up_tiles(ps, bx, by), timing, on, orders) : +List<B.Part>}:
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +was = B.parts(t <> r, k, ps, timing, on, orders)
      +us = up_tiles(ps, bx, by)
      +tu = up_tile(t, bx, by)
      +more = B.parts(up_tiles(r, bx, by), 1n+k, us, timing, on, orders)
      %near_up(ps, 0n, t, bx, by) : {was == B.part_of(B.block_of(tu), B.rot_of(tu), B.set_of(tu), tu, timing, us, k,
        B.bool_at(on, k), B.permute(B.row_at(orders, k), _)) <> more : +List<B.Part>}
      +ws = B.permute(B.row_at(orders, k), B.near(ps, 0n, t))
      %block_up(t, bx, by) : {was == B.part_of(_, B.rot_of(tu), B.set_of(tu), tu, timing, us, k,
        B.bool_at(on, k), ws) <> more : +List<B.Part>}
      %rot_up(t, bx, by) : {was == B.part_of(B.block_of(t), _, B.set_of(tu), tu, timing, us, k,
        B.bool_at(on, k), ws) <> more : +List<B.Part>}
      %set_up(t, bx, by) : {was == B.part_of(B.block_of(t), B.rot_of(t), _, tu, timing, us, k,
        B.bool_at(on, k), ws) <> more : +List<B.Part>}
      %part_of_up(B.block_of(t), B.rot_of(t), B.set_of(t), t, timing, ps, k, B.bool_at(on, k), ws, bx, by) :
        {was == _ <> more : +List<B.Part>}
      %parts_up(r, 1n+k, ps, timing, on, orders, bx, by) :
        {was == B.part_of(B.block_of(t), B.rot_of(t), B.set_of(t), t, timing, ps, k, B.bool_at(on, k), ws) <> _ :
          +List<B.Part>}
      {==}

def cells_up(qs: +List<B.Tile>, +k: Nat, +ps: +List<B.Tile>, +orders: +List<B.Row>, +used: +List<B.Row>, +bx: Bool,
  +by: Bool) -> {B.cells(qs, k, ps, orders, used) ==
    B.cells(up_tiles(qs, bx, by), k, up_tiles(ps, bx, by), orders, used) : +List<B.Cell>}:
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +was = B.cells(t <> r, k, ps, orders, used)
      +tu = up_tile(t, bx, by)
      +more = B.cells(up_tiles(r, bx, by), 1n+k, up_tiles(ps, bx, by), orders, used)
      %near_up(ps, 0n, t, bx, by) : {was == B.fresh(B.block_of(tu), B.rot_of(tu), B.permute(B.row_at(orders, k), _),
        B.row_at(used, k)) <> more : +List<B.Cell>}
      +ws = B.permute(B.row_at(orders, k), B.near(ps, 0n, t))
      %block_up(t, bx, by) : {was == B.fresh(_, B.rot_of(tu), ws, B.row_at(used, k)) <> more : +List<B.Cell>}
      %rot_up(t, bx, by) : {was == B.fresh(B.block_of(t), _, ws, B.row_at(used, k)) <> more : +List<B.Cell>}
      %cells_up(r, 1n+k, ps, orders, used, bx, by) :
        {was == B.fresh(B.block_of(t), B.rot_of(t), ws, B.row_at(used, k)) <> _ : +List<B.Cell>}
      {==}

# The update order keeps the tiles' order.
def order_up(ps: +List<B.Tile>, +k: Nat, +bx: Bool, +by: Bool) ->
    {B.order(ps, k) == B.order(up_tiles(ps, bx, by), k) : +List<Nat>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %block_up(t, bx, by) :
        {B.order(t <> r, k) == B.cons_nat(B.updates(_), k, B.order(up_tiles(r, bx, by), 1n+k)) : +List<Nat>}
      %order_up(r, 1n+k, bx, by) :
        {B.order(t <> r, k) == B.cons_nat(B.updates(B.block_of(t)), k, _) : +List<Nat>}
      {==}

# Plastanium conveyors

def rings_up(qs: +List<B.Tile>, +k: Nat, +ps: +List<B.Tile>, +orders: +List<B.Row>, +bx: Bool, +by: Bool) ->
    {B.rings(qs, k, ps, orders) == B.rings(up_tiles(qs, bx, by), k, up_tiles(ps, bx, by), orders) : +List<B.Ring>}:
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %near_up(ps, 0n, t, bx, by) : {B.rings(t <> r, k, ps, orders) == B.Ring{B.permute(B.row_at(orders, k), _)} <>
        B.rings(up_tiles(r, bx, by), 1n+k, up_tiles(ps, bx, by), orders) : +List<B.Ring>}
      %rings_up(r, 1n+k, ps, orders, bx, by) : {B.rings(t <> r, k, ps, orders) ==
        B.Ring{B.permute(B.row_at(orders, k), B.near(ps, 0n, t))} <> _ : +List<B.Ring>}
      {==}

def behind_up(+ps: +List<B.Tile>, +docks: +List<B.Dock>, +o: Maybe<&2, Nat>, +rot: Game.Rot, +bx: Bool, +by: Bool) ->
    {B.blend_back(ps, docks, o, rot) == B.blend_back(up_tiles(ps, bx, by), docks, o, rot) : Bool}:
  +was = B.blend_back(ps, docks, o, rot)
  %is_tray_up(ps, o, bx, by) : {was == Bool.and(_, Bool.or(B.unloads(B.dock_at(docks, o)),
    B.turned(B.rot_at(up_tiles(ps, bx, by), o), rot))) : Bool}
  %rot_at_up(ps, o, bx, by) :
    {was == Bool.and(B.is_tray(ps, o), Bool.or(B.unloads(B.dock_at(docks, o)), B.turned(_, rot))) : Bool}
  {==}

def aside_up(+ps: +List<B.Tile>, +docks: +List<B.Dock>, +o: Maybe<&2, Nat>, +side: Game.Rot, +bx: Bool, +by: Bool) ->
    {B.blend_side(ps, docks, o, side) == B.blend_side(up_tiles(ps, bx, by), docks, o, side) : Bool}:
  +was = B.blend_side(ps, docks, o, side)
  %is_tray_up(ps, o, bx, by) : {was == Bool.and(_, Bool.and(Bool.not(B.unloads(B.dock_at(docks, o))),
    B.turned(B.rot_at(up_tiles(ps, bx, by), o), B.back(side)))) : Bool}
  %rot_at_up(ps, o, bx, by) : {was == Bool.and(B.is_tray(ps, o), Bool.and(Bool.not(B.unloads(B.dock_at(docks, o))),
    B.turned(_, B.back(side)))) : Bool}
  {==}

def faced_up(ws: +List<B.Way>, +ps: +List<B.Tile>, +placed: Nat, +bx: Bool, +by: Bool) ->
    {B.faced(ws, ps, placed) == B.faced(ws, up_tiles(ps, bx, by), placed) : Bool}:
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+to, +dir}, +r}:
      +was = B.faced(B.Way{to, dir} <> r, ps, placed)
      +us = up_tiles(ps, bx, by)
      %is_tray_up(ps, Some{to}, bx, by) : {was == Bool.or(Bool.and(Nat.is_lt(to, placed), Bool.and(_,
        B.turned(B.rot_at(us, Some{to}), B.back(dir)))), B.faced(r, us, placed)) : Bool}
      %rot_at_up(ps, Some{to}, bx, by) : {was == Bool.or(Bool.and(Nat.is_lt(to, placed),
        Bool.and(B.is_tray(ps, Some{to}), B.turned(_, B.back(dir)))), B.faced(r, us, placed)) : Bool}
      %faced_up(r, ps, placed, bx, by) : {was == Bool.or(Bool.and(Nat.is_lt(to, placed),
        Bool.and(B.is_tray(ps, Some{to}), B.turned(B.rot_at(ps, Some{to}), B.back(dir)))), _) : Bool}
      {==}

# new_dock with everything read off the tiles given.
def dock_with(+r: Bool, +l: Bool, +front: Bool, +behind: Bool, +tray: Bool, +out: Bool, +faced: Bool) -> B.Dock:
  B.choose_dock(Bool.not(r) && Bool.not(l), front, behind, (Bool.not(behind) || (tray && out)) && Bool.not(faced))

def new_dock_up(+ps: +List<B.Tile>, +ws: +List<B.Way>, +rot: Game.Rot, +placed: Nat, +docks: +List<B.Dock>, +bx: Bool,
  +by: Bool) -> {B.new_dock(ps, ws, rot, placed, docks) == B.new_dock(up_tiles(ps, bx, by), ws, rot, placed, docks) :
    B.Dock}:
  +was = B.new_dock(ps, ws, rot, placed, docks)
  +us = up_tiles(ps, bx, by)
  +o = B.beside(ws, B.back(rot), placed)
  +fr = B.beside(ws, rot, placed)
  +rr = B.beside(ws, B.right(rot), placed)
  +ll = B.beside(ws, B.left(rot), placed)
  +out = B.unloads(B.dock_at(docks, o))
  %aside_up(ps, docks, rr, B.right(rot), bx, by) : {was == dock_with(_, B.blend_side(us, docks, ll, B.left(rot)),
    B.is_tray(us, fr), B.blend_back(us, docks, o, rot), B.is_tray(us, o), out, B.faced(ws, us, placed)) : B.Dock}
  +r = B.blend_side(ps, docks, rr, B.right(rot))
  %aside_up(ps, docks, ll, B.left(rot), bx, by) : {was == dock_with(r, _,
    B.is_tray(us, fr), B.blend_back(us, docks, o, rot), B.is_tray(us, o), out, B.faced(ws, us, placed)) : B.Dock}
  +l = B.blend_side(ps, docks, ll, B.left(rot))
  %is_tray_up(ps, fr, bx, by) : {was == dock_with(r, l, _, B.blend_back(us, docks, o, rot), B.is_tray(us, o), out,
    B.faced(ws, us, placed)) : B.Dock}
  %behind_up(ps, docks, o, rot, bx, by) : {was == dock_with(r, l, B.is_tray(ps, fr), _, B.is_tray(us, o), out,
    B.faced(ws, us, placed)) : B.Dock}
  %is_tray_up(ps, o, bx, by) : {was == dock_with(r, l, B.is_tray(ps, fr), B.blend_back(ps, docks, o, rot), _, out,
    B.faced(ws, us, placed)) : B.Dock}
  %faced_up(ws, ps, placed, bx, by) : {was == dock_with(r, l, B.is_tray(ps, fr), B.blend_back(ps, docks, o, rot),
    B.is_tray(ps, o), out, _) : B.Dock}
  {==}

def enter_with(+d: B.Dock, +to: Nat, +rings: +List<B.Ring>, stack: +List<B.Frame>, +net: B.Net) -> B.Walk:
  B.entered(Bool.not(B.same_docks(d, B.dock_at(B.docks_of(net), Some{to}))), to, d, B.ring_at(rings, to), stack, net)

def call_up(ok: Bool, +to: Nat, +ps: +List<B.Tile>, +rings: +List<B.Ring>, +placed: Nat, +stack: +List<B.Frame>,
  +net: B.Net, +bx: Bool, +by: Bool) -> {B.call_on(ok, to, ps, rings, placed, stack, net) ==
    B.call_on(ok, to, up_tiles(ps, bx, by), rings, placed, stack, net) : B.Walk}:
  match ok:
    case False{}:
      {==}
    case True{}:
      +was = B.call_on(True{}, to, ps, rings, placed, stack, net)
      %rot_at_up(ps, Some{to}, bx, by) : {was == enter_with(B.new_dock(up_tiles(ps, bx, by), B.ring_at(rings, to), _,
        placed, B.docks_of(net)), to, rings, stack, net) : B.Walk}
      %new_dock_up(ps, B.ring_at(rings, to), B.rot_at(ps, Some{to}), placed, B.docks_of(net), bx, by) :
        {was == enter_with(_, to, rings, stack, net) : B.Walk}
      {==}

def walk_up(fuel: Nat, stack: +List<B.Frame>, +ps: +List<B.Tile>, +rings: +List<B.Ring>, +placed: Nat, +net: B.Net,
  +bx: Bool, +by: Bool) -> {B.walk(fuel, stack, ps, rings, placed, net) ==
    B.walk(fuel, stack, up_tiles(ps, bx, by), rings, placed, net) : B.Net}:
  match fuel:
    case 0n:
      match stack:
        case Nil{}:
          {==}
        case Con{f, more}:
          {==}
    case 1n++p:
      match stack:
        case Nil{}:
          {==}
        case Con{B.Frame{+at, todo}, +more}:
          match todo:
            case Nil{}:
              walk_up(p, more, ps, rings, placed, B.set_busy(net, at, False{}), bx, by)
            case Con{B.Way{+to, +dir}, +rest}:
              +was = B.walk(1n+p, B.Frame{at, B.Way{to, dir} <> rest} <> more, ps, rings, placed, net)
              +us = up_tiles(ps, bx, by)
              +st = {B.Frame{at, rest} <> more : +List<B.Frame>}
              +ok = B.told(to, ps, placed, net)
              %is_tray_up(ps, Some{to}, bx, by) : {was == B.walk(p, B.stack_of(B.call_on(Bool.and(Nat.is_lt(to, placed),
                Bool.and(_, Bool.not(Bool.and(B.bool_at(B.busy_of(net), to),
                  Bool.not(B.unloads(B.dock_at(B.docks_of(net), Some{to}))))))), to, us, rings, placed, st, net)), us,
                  rings, placed, B.net_of(B.call_on(Bool.and(Nat.is_lt(to, placed),
                Bool.and(_, Bool.not(Bool.and(B.bool_at(B.busy_of(net), to),
                  Bool.not(B.unloads(B.dock_at(B.docks_of(net), Some{to}))))))), to, us, rings, placed, st, net))) : B.Net}
              %call_up(ok, to, ps, rings, placed, st, net, bx, by) :
                {was == B.walk(p, B.stack_of(_), us, rings, placed, B.net_of(_)) : B.Net}
              +w = B.call_on(ok, to, ps, rings, placed, st, net)
              walk_up(p, B.stack_of(w), ps, rings, placed, B.net_of(w), bx, by)

def lay_up(qs: +List<B.Tile>, +i: Nat, +ps: +List<B.Tile>, +rings: +List<B.Ring>, +fuel: Nat, +net: B.Net, +bx: Bool,
  +by: Bool) -> {B.lay(qs, i, ps, rings, fuel, net) ==
    B.lay(up_tiles(qs, bx, by), i, up_tiles(ps, bx, by), rings, fuel, net) : B.Net}:
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +st = {[B.Frame{i, B.Way{i, Game.East{}} <> B.ring_at(rings, i)}] : +List<B.Frame>}
      %walk_up(fuel, st, ps, rings, 1n+i, net, bx, by) : {B.lay(t <> r, i, ps, rings, fuel, net) ==
        B.lay(up_tiles(r, bx, by), 1n+i, up_tiles(ps, bx, by), rings, fuel, _) : B.Net}
      lay_up(r, 1n+i, ps, rings, fuel, B.walk(fuel, st, ps, rings, 1n+i, net), bx, by)

def has_tray_up(ps: +List<B.Tile>, +bx: Bool, +by: Bool) -> {B.has_tray(ps) == B.has_tray(up_tiles(ps, bx, by)) : Bool}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %tray_tile_up(Some{t}, bx, by) : {B.has_tray(t <> r) == Bool.or(_, B.has_tray(up_tiles(r, bx, by))) : Bool}
      %has_tray_up(r, bx, by) : {B.has_tray(t <> r) == Bool.or(B.tray_tile(Some{t}), _) : Bool}
      {==}

def hauls_up(ps: +List<B.Tile>, +bx: Bool, +by: Bool) -> {B.hauls(ps) == B.hauls(up_tiles(ps, bx, by)) : +List<B.Dock>}:
  match ps:
    case Nil{}:
      {==}
    case Con{t, +r}:
      %hauls_up(r, bx, by) : {B.Hauls{} <> B.hauls(r) == B.Hauls{} <> _ : +List<B.Dock>}
      {==}

def idle_up(ps: +List<B.Tile>, +bx: Bool, +by: Bool) -> {B.idle(ps) == B.idle(up_tiles(ps, bx, by)) : +List<Bool>}:
  match ps:
    case Nil{}:
      {==}
    case Con{t, +r}:
      %idle_up(r, bx, by) : {False{} <> B.idle(r) == False{} <> _ : +List<Bool>}
      {==}

def docked_up(any: Bool, +ps: +List<B.Tile>, +orders: +List<B.Row>, +bx: Bool, +by: Bool) ->
    {B.docked(any, ps, orders) == B.docked(any, up_tiles(ps, bx, by), orders) : B.Net}:
  match any:
    case False{}:
      {==}
    case True{}:
      +was = B.docked(True{}, ps, orders)
      +us = up_tiles(ps, bx, by)
      +rs = B.rings(ps, 0n, ps, orders)
      +fuel = Nat.mul(64n, 1n+B.tlen(ps))
      %rings_up(ps, 0n, ps, orders, bx, by) : {was == B.lay(us, 0n, us, _, Nat.mul(64n, 1n+B.tlen(us)),
        B.Net{B.hauls(us), B.idle(us), False{}}) : B.Net}
      %len_up(ps, bx, by) : {was == B.lay(us, 0n, us, rs, Nat.mul(64n, 1n+_),
        B.Net{B.hauls(us), B.idle(us), False{}}) : B.Net}
      %hauls_up(ps, bx, by) : {was == B.lay(us, 0n, us, rs, fuel, B.Net{_, B.idle(us), False{}}) : B.Net}
      %idle_up(ps, bx, by) : {was == B.lay(us, 0n, us, rs, fuel, B.Net{B.hauls(ps), _, False{}}) : B.Net}
      lay_up(ps, 0n, ps, rs, fuel, B.Net{B.hauls(ps), B.idle(ps), False{}}, bx, by)

def docks_up(+ps: +List<B.Tile>, +orders: +List<B.Row>, +bx: Bool, +by: Bool) ->
    {B.docks(ps, orders) == B.docks(up_tiles(ps, bx, by), orders) : B.Net}:
  %has_tray_up(ps, bx, by) : {B.docks(ps, orders) == B.docked(_, up_tiles(ps, bx, by), orders) : B.Net}
  docked_up(B.has_tray(ps), ps, orders, bx, by)

def stacks_up(qs: +List<B.Part>, +k: Nat, +ps: +List<B.Tile>, +rings: +List<B.Ring>, +ds: +List<B.Dock>, +bx: Bool,
  +by: Bool) -> {B.stacks(qs, k, ps, rings, ds) == B.stacks(qs, k, up_tiles(ps, bx, by), rings, ds) : +List<B.Part>}:
  match qs:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      +was = B.stacks(p <> r, k, ps, rings, ds)
      +us = up_tiles(ps, bx, by)
      +ws = B.ring_at(rings, k)
      +d = B.dock_at(ds, Some{k})
      %is_tray_up(ps, Some{k}, bx, by) : {was == B.stacked(_, p, d, B.pick4(B.four(ws), B.rot_at(us, Some{k})), ws) <>
        B.stacks(r, 1n+k, us, rings, ds) : +List<B.Part>}
      %rot_at_up(ps, Some{k}, bx, by) : {was == B.stacked(B.is_tray(ps, Some{k}), p, d, B.pick4(B.four(ws), _), ws) <>
        B.stacks(r, 1n+k, us, rings, ds) : +List<B.Part>}
      %stacks_up(r, 1n+k, ps, rings, ds, bx, by) : {was == B.stacked(B.is_tray(ps, Some{k}), p, d, B.pick4(B.four(ws),
        B.rot_at(ps, Some{k})), ws) <> _ : +List<B.Part>}
      {==}

def trays_up(any: Bool, +qs: +List<B.Part>, +ps: +List<B.Tile>, +orders: +List<B.Row>, +bx: Bool, +by: Bool) ->
    {B.trays(any, qs, ps, orders) == B.trays(any, qs, up_tiles(ps, bx, by), orders) : +List<B.Part>}:
  match any:
    case False{}:
      {==}
    case True{}:
      +was = B.trays(True{}, qs, ps, orders)
      +us = up_tiles(ps, bx, by)
      %rings_up(ps, 0n, ps, orders, bx, by) :
        {was == B.stacks(qs, 0n, us, _, B.docks_of(B.docks(us, orders))) : +List<B.Part>}
      %docks_up(ps, orders, bx, by) :
        {was == B.stacks(qs, 0n, us, B.rings(ps, 0n, ps, orders), B.docks_of(_)) : +List<B.Part>}
      stacks_up(qs, 0n, ps, B.rings(ps, 0n, ps, orders), B.docks_of(B.docks(ps, orders)), bx, by)

# From the site to the plant and its first state

def plant_up(s: B.Site, +timing: M.Timing, luck: B.Luck, +bx: Bool, +by: Bool) ->
    {B.plant_of(s, timing, luck) == B.plant_of(up_site(s, bx, by), timing, luck) : B.Plant}:
  match s:
    case B.Site{+ps, +feeds, +nodes, +own}:
      match luck:
        case B.Luck{+orders, +used}:
          +was = B.plant_of(B.Site{ps, feeds, nodes, own}, timing, B.Luck{orders, used})
          +us = up_tiles(ps, bx, by)
          +on = B.power(ps, nodes, own)
          %has_tray_up(ps, bx, by) : {was == B.Plant{B.trays(_,
            B.parts(us, 0n, us, timing, B.power(us, nodes, own), orders), us, orders), feeds} : B.Plant}
          %power_up(ps, nodes, own, bx, by) : {was == B.Plant{B.trays(B.has_tray(ps),
            B.parts(us, 0n, us, timing, _, orders), us, orders), feeds} : B.Plant}
          %parts_up(ps, 0n, ps, timing, on, orders, bx, by) :
            {was == B.Plant{B.trays(B.has_tray(ps), _, us, orders), feeds} : B.Plant}
          %trays_up(B.has_tray(ps), B.parts(ps, 0n, ps, timing, on, orders), ps, orders, bx, by) :
            {was == B.Plant{_, feeds} : B.Plant}
          {==}

def start_up(s: B.Site, luck: B.Luck, +fault: Bool, +bx: Bool, +by: Bool) ->
    {B.start(s, luck, fault) == B.start(up_site(s, bx, by), luck, fault) : B.State}:
  match s:
    case B.Site{+ps, +feeds, +nodes, +own}:
      match luck:
        case B.Luck{+orders, +used}:
          +was = B.start(B.Site{ps, feeds, nodes, own}, B.Luck{orders, used}, fault)
          +us = up_tiles(ps, bx, by)
          %cells_up(ps, 0n, ps, orders, used, bx, by) :
            {was == B.State{_, B.order(us, 0n), B.zeros(feeds), 0n, False{}, fault} : B.State}
          %order_up(ps, 0n, bx, by) :
            {was == B.State{B.cells(ps, 0n, ps, orders, used), _, B.zeros(feeds), 0n, False{}, fault} : B.State}
          {==}

def places_up(s: B.Site, +bx: Bool, +by: Bool) ->
    {up_tiles(B.places_of(s), bx, by) == B.places_of(up_site(s, bx, by)) : +List<B.Tile>}:
  match s:
    case B.Site{ps, feeds, nodes, own}:
      {==}

def short_up(+s: B.Site, +l: B.Luck, +bx: Bool, +by: Bool) ->
    {B.dock_short(s, l) == B.dock_short(up_site(s, bx, by), l) : Bool}:
  %places_up(s, bx, by) : {B.dock_short(s, l) == B.short_of(B.docks(_, B.orders_of(l))) : Bool}
  %docks_up(B.places_of(s), B.orders_of(l), bx, by) : {B.dock_short(s, l) == B.short_of(_) : Bool}
  {==}

# ---- The rules hold for the moved design too ----

def overlap_up(p: B.Tile, q: B.Tile, +bx: Bool, +by: Bool) ->
    {B.overlap(p, q) == B.overlap(up_tile(p, bx, by), up_tile(q, bx, by)) : Bool}:
  match p:
    case B.Tile{+pb, +px, +py, pr, pi, pt, pl}:
      match q:
        case B.Tile{+qb, +qx, +qy, qr, qi, qt, ql}:
          +sx = Bool.and(Nat.is_lt(px, Nat.add(qx, B.size(qb))), Nat.is_lt(qx, Nat.add(px, B.size(pb))))
          +sy = Bool.and(Nat.is_lt(py, Nat.add(qy, B.size(qb))), Nat.is_lt(qy, Nat.add(py, B.size(pb))))
          %side_up(bx, px, B.size(pb), qx, B.size(qb)) : {Bool.and(sx, sy) == Bool.and(_,
            Bool.and(Nat.is_lt(up(by, py), Nat.add(up(by, qy), B.size(qb))),
              Nat.is_lt(up(by, qy), Nat.add(up(by, py), B.size(pb))))) : Bool}
          %side_up(by, py, B.size(pb), qy, B.size(qb)) : {Bool.and(sx, sy) == Bool.and(sx, _) : Bool}
          {==}

def clear_up(qs: +List<B.Tile>, +p: B.Tile, +bx: Bool, +by: Bool) ->
    {B.clear_of(qs, p) == B.clear_of(up_tiles(qs, bx, by), up_tile(p, bx, by)) : Bool}:
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      %overlap_up(p, q, bx, by) : {B.clear_of(q <> r, p) == Bool.and(Bool.not(_),
        B.clear_of(up_tiles(r, bx, by), up_tile(p, bx, by))) : Bool}
      %clear_up(r, p, bx, by) : {B.clear_of(q <> r, p) == Bool.and(Bool.not(B.overlap(p, q)), _) : Bool}
      {==}

def apart_up(ps: +List<B.Tile>, +bx: Bool, +by: Bool) -> {B.apart(ps) == B.apart(up_tiles(ps, bx, by)) : Bool}:
  match ps:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      %clear_up(r, p, bx, by) : {B.apart(p <> r) == Bool.and(_, B.apart(up_tiles(r, bx, by))) : Bool}
      %apart_up(r, bx, by) : {B.apart(p <> r) == Bool.and(B.clear_of(r, p), _) : Bool}
      {==}

def unlinked_up(b: B.Block, to: Maybe<&2, Game.Link>, +bx: Bool, +by: Bool) ->
    {B.unlinked(b, to) == B.unlinked(b, up_to(to, bx, by)) : Bool}:
  match b:
    case B.Driver{}:
      match to:
        case None{}:
          {==}
        case Some{k}:
          {==}
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Void{}:
      {==}

def drivers_up(t: B.Tile, +bx: Bool, +by: Bool) -> {B.idle_driver(t) == B.idle_driver(up_tile(t, bx, by)) : Bool}:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      unlinked_up(b, to, bx, by)

def modelled_up(ts: +List<B.Tile>, +bx: Bool, +by: Bool) ->
    {B.all_modelled(ts) == B.all_modelled(up_tiles(ts, bx, by)) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +was = B.all_modelled(t <> r)
      %block_up(t, bx, by) : {was == Bool.and(Bool.or(B.modelled(_), B.idle_driver(up_tile(t, bx, by))),
        B.all_modelled(up_tiles(r, bx, by))) : Bool}
      %drivers_up(t, bx, by) : {was == Bool.and(Bool.or(B.modelled(B.block_of(t)), _),
        B.all_modelled(up_tiles(r, bx, by))) : Bool}
      %modelled_up(r, bx, by) : {was == Bool.and(Bool.or(B.modelled(B.block_of(t)), B.idle_driver(t)), _) : Bool}
      {==}

def tiles_up(d: B.Design, +bx: Bool, +by: Bool) ->
    {up_tiles(B.tiles_of(d), bx, by) == B.tiles_of(up_design(d, bx, by)) : +List<B.Tile>}:
  match d:
    case B.Design{B.Layout{w, h, ts}, ins, outs, gs}:
      {==}

def placed_up(+d: B.Design, +bx: Bool, +by: Bool) -> {B.placed(d) == B.placed(up_design(d, bx, by)) : Bool}:
  +was = B.placed(d)
  +ps = B.places_of(B.site(d))
  %tiles_up(d, bx, by) : {was == Bool.and(B.all_modelled(_), B.apart(B.places_of(B.site(up_design(d, bx, by))))) : Bool}
  %modelled_up(B.tiles_of(d), bx, by) :
    {was == Bool.and(_, B.apart(B.places_of(B.site(up_design(d, bx, by))))) : Bool}
  %site_up(d, bx, by) : {was == Bool.and(B.all_modelled(B.tiles_of(d)), B.apart(B.places_of(_))) : Bool}
  %places_up(B.site(d), bx, by) : {was == Bool.and(B.all_modelled(B.tiles_of(d)), B.apart(_)) : Bool}
  %apart_up(ps, bx, by) : {was == Bool.and(B.all_modelled(B.tiles_of(d)), _) : Bool}
  {==}

# ---- One step changes nothing ----

def compile_up(+d: B.Design, +t: M.Timing, +l: B.Luck, +bx: Bool, +by: Bool) ->
    {B.compile(B.Job{d, t, l}) == B.compile(B.Job{up_design(d, bx, by), t, l}) : B.Plant}:
  %site_up(d, bx, by) : {B.compile(B.Job{d, t, l}) == B.plant_of(_, t, l) : B.Plant}
  plant_up(B.site(d), t, l, bx, by)

def init_up(+d: B.Design, +t: M.Timing, +l: B.Luck, +bx: Bool, +by: Bool) ->
    {B.init(B.Job{d, t, l}) == B.init(B.Job{up_design(d, bx, by), t, l}) : B.Live}:
  +was = B.init(B.Job{d, t, l})
  +e = up_design(d, bx, by)
  +s = B.site(d)
  %compile_up(d, t, l, bx, by) :
    {was == B.Live{_, B.start(B.site(e), l, Bool.or(Bool.not(B.placed(e)), B.dock_short(B.site(e), l)))} : B.Live}
  %placed_up(d, bx, by) : {was == B.Live{B.compile(B.Job{d, t, l}),
    B.start(B.site(e), l, Bool.or(Bool.not(_), B.dock_short(B.site(e), l)))} : B.Live}
  %site_up(d, bx, by) : {was == B.Live{B.compile(B.Job{d, t, l}),
    B.start(_, l, Bool.or(Bool.not(B.placed(d)), B.dock_short(_, l)))} : B.Live}
  %short_up(s, l, bx, by) : {was == B.Live{B.compile(B.Job{d, t, l}),
    B.start(up_site(s, bx, by), l, Bool.or(Bool.not(B.placed(d)), _))} : B.Live}
  %start_up(s, l, Bool.or(Bool.not(B.placed(d)), B.dock_short(s, l)), bx, by) :
    {was == B.Live{B.compile(B.Job{d, t, l}), _} : B.Live}
  {==}


# The port rules

def up_bounds(b: B.Bounds, +bx: Bool, +by: Bool) -> B.Bounds:
  match b:
    case B.Bounds{left, bottom, right, top}:
      B.Bounds{up(bx, left), up(by, bottom), up(bx, right), up(by, top)}

def widen_up(b: B.Bounds, +x: Nat, +y: Nat, +s: Nat, bx: Bool, by: Bool) ->
    {up_bounds(B.widen(b, x, y, s), bx, by) == B.widen(up_bounds(b, bx, by), up(bx, x), up(by, y), s) : B.Bounds}:
  match b bx by:
    case B.Bounds{left, bottom, right, top} True{} True{}:
      {==}
    case B.Bounds{left, bottom, right, top} True{} False{}:
      {==}
    case B.Bounds{left, bottom, right, top} False{} True{}:
      {==}
    case B.Bounds{left, bottom, right, top} False{} False{}:
      {==}

def first_bounds_up(x: Nat, y: Nat, s: Nat, bx: Bool, by: Bool) ->
    {up_bounds(B.Bounds{x, y, Nat.add(x, s), Nat.add(y, s)}, bx, by) ==
      B.Bounds{up(bx, x), up(by, y), Nat.add(up(bx, x), s), Nat.add(up(by, y), s)} : B.Bounds}:
  match bx by:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def cons_up(ts: +List<B.Tile>, t: B.Tile, +bx: Bool, +by: Bool) -> {up_bounds(B.bounds(t <> ts), bx, by) ==
    B.bounds(up_tiles(t <> ts, bx, by)) : B.Bounds}:
  match ts:
    case Nil{}:
      match t:
        case B.Tile{+b, +x, +y, rot, item, to, links}:
          first_bounds_up(x, y, B.size(b), bx, by)
    case Con{+u, +r}:
      match t:
        case B.Tile{+b, +x, +y, rot, item, to, links}:
          %cons_up(r, u, bx, by) : {up_bounds(B.widen(B.bounds(u <> r), x, y, B.size(b)), bx, by) ==
            B.widen(_, up(bx, x), up(by, y), B.size(b)) : B.Bounds}
          widen_up(B.bounds(u <> r), x, y, B.size(b), bx, by)

def box_up(b: B.Bounds, bx: Bool, by: Bool) -> {B.box_ok(b) == B.box_ok(up_bounds(b, bx, by)) : Bool}:
  match b bx by:
    case B.Bounds{left, bottom, right, top} True{} True{}:
      {==}
    case B.Bounds{left, bottom, right, top} True{} False{}:
      {==}
    case B.Bounds{left, bottom, right, top} False{} True{}:
      {==}
    case B.Bounds{left, bottom, right, top} False{} False{}:
      {==}

def looks(+left: Nat, +bottom: Nat, +right: Nat, +top: Nat, x: Nat, y: Nat, side: Game.Rot, bx: Bool, by: Bool) ->
    {B.looks_out(B.Bounds{left, bottom, right, top}, x, y, side) ==
      B.looks_out(B.Bounds{up(bx, left), up(by, bottom), up(bx, right), up(by, top)}, up(bx, x), up(by, y), side) :
        Bool}:
  match side bx by:
    case Game.East{} True{} True{}:
      {==}
    case Game.East{} True{} False{}:
      {==}
    case Game.East{} False{} True{}:
      {==}
    case Game.East{} False{} False{}:
      {==}
    case Game.North{} True{} True{}:
      {==}
    case Game.North{} True{} False{}:
      {==}
    case Game.North{} False{} True{}:
      {==}
    case Game.North{} False{} False{}:
      {==}
    case Game.West{} True{} True{}:
      {==}
    case Game.West{} True{} False{}:
      {==}
    case Game.West{} False{} True{}:
      {==}
    case Game.West{} False{} False{}:
      {==}
    case Game.South{} True{} True{}:
      {==}
    case Game.South{} True{} False{}:
      {==}
    case Game.South{} False{} True{}:
      {==}
    case Game.South{} False{} False{}:
      {==}

def looks_up(b: B.Bounds, x: Nat, y: Nat, side: Game.Rot, +bx: Bool, +by: Bool) ->
    {B.looks_out(b, x, y, side) == B.looks_out(up_bounds(b, bx, by), up(bx, x), up(by, y), side) : Bool}:
  match b:
    case B.Bounds{+left, +bottom, +right, +top}:
      looks(left, bottom, right, top, x, y, side, bx, by)

def inlet_at_up(s: Maybe<&2, B.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate,
  +bx: Bool, +by: Bool) -> {B.inlet_at(s, b, x, y, from, item, rate) ==
    B.inlet_at(up_spot(s, bx, by), up_bounds(b, bx, by), up(bx, x), up(by, y), from, item, rate) : Bool}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{+blk, tx, ty, rot, set, to, links}}}:
      %looks_up(b, x, y, from, bx, by) : {Bool.and(B.is_port(blk), Bool.and(B.looks_out(b, x, y, from),
        Bool.and(B.is_input(item), Rate.is_le(rate, B.carries(blk))))) == Bool.and(B.is_port(blk), Bool.and(_,
        Bool.and(B.is_input(item), Rate.is_le(rate, B.carries(blk))))) : Bool}
      {==}

def outlet_at_up(s: Maybe<&2, B.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +dir: Game.Rot, +bx: Bool, +by: Bool) ->
    {B.outlet_at(s, b, x, y, dir) ==
      B.outlet_at(up_spot(s, bx, by), up_bounds(b, bx, by), up(bx, x), up(by, y), dir) : Bool}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{+blk, tx, ty, +rot, set, to, links}}}:
      %looks_up(b, x, y, dir, bx, by) : {Bool.and(B.is_port(blk), Bool.and(B.looks_out(b, x, y, dir),
        Bool.or(Bool.not(B.is_belt(blk)), Ports.same_rot(rot, dir)))) == Bool.and(B.is_port(blk), Bool.and(_,
        Bool.or(Bool.not(B.is_belt(blk)), Ports.same_rot(rot, dir)))) : Bool}
      {==}

def inlets_ok_up(ins: +List<Ports.Inlet>, +ts: +List<B.Tile>, +b: B.Bounds, +bx: Bool, +by: Bool) ->
    {B.inlets_ok(ins, ts, b) == B.inlets_ok(up_ins(ins, bx, by), up_tiles(ts, bx, by), up_bounds(b, bx, by)) : Bool}:
  match ins:
    case Nil{}:
      {==}
    case Con{Ports.Inlet{+x, +y, +from, +item, +rate}, +r}:
      +was = B.inlets_ok(Ports.Inlet{x, y, from, item, rate} <> r, ts, b)
      +more = B.inlets_ok(up_ins(r, bx, by), up_tiles(ts, bx, by), up_bounds(b, bx, by))
      %find_up(ts, 0n, x, y, bx, by) : {was == Bool.and(B.inlet_at(_, up_bounds(b, bx, by), up(bx, x), up(by, y), from,
        item, rate), more) : Bool}
      %inlet_at_up(B.find(ts, 0n, x, y), b, x, y, from, item, rate, bx, by) : {was == Bool.and(_, more) : Bool}
      %inlets_ok_up(r, ts, b, bx, by) :
        {was == Bool.and(B.inlet_at(B.find(ts, 0n, x, y), b, x, y, from, item, rate), _) : Bool}
      {==}

def outlets_ok_up(outs: +List<Ports.Outlet>, +ts: +List<B.Tile>, +b: B.Bounds, +bx: Bool, +by: Bool) ->
    {B.outlets_ok(outs, ts, b) == B.outlets_ok(up_outs(outs, bx, by), up_tiles(ts, bx, by), up_bounds(b, bx, by)) :
      Bool}:
  match outs:
    case Nil{}:
      {==}
    case Con{Ports.Outlet{+x, +y, +dir}, +r}:
      +was = B.outlets_ok(Ports.Outlet{x, y, dir} <> r, ts, b)
      +more = B.outlets_ok(up_outs(r, bx, by), up_tiles(ts, bx, by), up_bounds(b, bx, by))
      %find_up(ts, 0n, x, y, bx, by) :
        {was == Bool.and(B.outlet_at(_, up_bounds(b, bx, by), up(bx, x), up(by, y), dir), more) : Bool}
      %outlet_at_up(B.find(ts, 0n, x, y), b, x, y, dir, bx, by) : {was == Bool.and(_, more) : Bool}
      %outlets_ok_up(r, ts, b, bx, by) : {was == Bool.and(B.outlet_at(B.find(ts, 0n, x, y), b, x, y, dir), _) : Bool}
      {==}

def total_up(ins: +List<Ports.Inlet>, +item: M.Item, +bx: Bool, +by: Bool) ->
    {Ports.total(ins, item) == Ports.total(up_ins(ins, bx, by), item) : Rate.Rate}:
  match ins:
    case Nil{}:
      {==}
    case Con{Ports.Inlet{x, y, from, +i, +rate}, +r}:
      %total_up(r, item, bx, by) : {Ports.counted(M.same_item(i, item), rate, Ports.total(r, item)) ==
        Ports.counted(M.same_item(i, item), rate, _) : Rate.Rate}
      {==}

def count_up(ins: +List<Ports.Inlet>, +item: M.Item, +bx: Bool, +by: Bool) ->
    {B.inlets_of(ins, item) == B.inlets_of(up_ins(ins, bx, by), item) : Nat}:
  match ins:
    case Nil{}:
      {==}
    case Con{Ports.Inlet{x, y, from, +i, rate}, +r}:
      %count_up(r, item, bx, by) : {Nat.add(M.ones(M.same_item(i, item)), B.inlets_of(r, item)) ==
        Nat.add(M.ones(M.same_item(i, item)), _) : Nat}
      {==}

def smelters_up(ts: +List<B.Tile>, +bx: Bool, +by: Bool) -> {B.smelters(ts) == B.smelters(up_tiles(ts, bx, by)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{b, x, y, rot, item, to, links}, +r}:
      match b:
        case B.Smelter{}:
          %smelters_up(r, bx, by) : {1n+B.smelters(r) == 1n+_ : Nat}
          {==}
        case B.Node{}:
          smelters_up(r, bx, by)
        case B.Conveyor{}:
          smelters_up(r, bx, by)
        case B.Titanium{}:
          smelters_up(r, bx, by)
        case B.Armored{}:
          smelters_up(r, bx, by)
        case B.Plastanium{}:
          smelters_up(r, bx, by)
        case B.Junction{}:
          smelters_up(r, bx, by)
        case B.Bridge{}:
          smelters_up(r, bx, by)
        case B.Phase{}:
          smelters_up(r, bx, by)
        case B.Sorter{}:
          smelters_up(r, bx, by)
        case B.Inverted{}:
          smelters_up(r, bx, by)
        case B.Router{}:
          smelters_up(r, bx, by)
        case B.Distributor{}:
          smelters_up(r, bx, by)
        case B.Overflow{}:
          smelters_up(r, bx, by)
        case B.Underflow{}:
          smelters_up(r, bx, by)
        case B.Unloader{}:
          smelters_up(r, bx, by)
        case B.Driver{}:
          smelters_up(r, bx, by)
        case B.Void{}:
          smelters_up(r, bx, by)

def some_node_up(s: Maybe<&2, B.Spot>, +bx: Bool, +by: Bool) ->
    {B.is_some(B.is_node_spot(s)) == B.is_some(B.is_node_spot(up_spot(s, bx, by))) : Bool}:
  %node_spot_up(s, bx, by) : {B.is_some(B.is_node_spot(s)) == B.is_some(_) : Bool}
  {==}

def all_nodes_up(gs: +List<Game.Link>, +ts: +List<B.Tile>, +bx: Bool, +by: Bool) ->
    {B.all_nodes(gs, ts) == B.all_nodes(up_links(gs, bx, by), up_tiles(ts, bx, by)) : Bool}:
  match gs:
    case Nil{}:
      {==}
    case Con{Game.Link{+x, +y}, +r}:
      +was = B.all_nodes(Game.Link{x, y} <> r, ts)
      %find_up(ts, 0n, x, y, bx, by) : {was == Bool.and(B.is_some(B.is_node_spot(_)),
        B.all_nodes(up_links(r, bx, by), up_tiles(ts, bx, by))) : Bool}
      %node_spot_up(B.find(ts, 0n, x, y), bx, by) : {was == Bool.and(B.is_some(_),
        B.all_nodes(up_links(r, bx, by), up_tiles(ts, bx, by))) : Bool}
      %all_nodes_up(r, ts, bx, by) : {was == Bool.and(B.is_some(B.is_node_spot(B.find(ts, 0n, x, y))), _) : Bool}
      {==}

def some_link_up(gs: +List<Game.Link>, +bx: Bool, +by: Bool) ->
    {B.some_link(gs) == B.some_link(up_links(gs, bx, by)) : Bool}:
  match gs:
    case Nil{}:
      {==}
    case Con{g, r}:
      {==}

def some_outlet_up(os: +List<Ports.Outlet>, +bx: Bool, +by: Bool) ->
    {B.some_outlet(os) == B.some_outlet(up_outs(os, bx, by)) : Bool}:
  match os:
    case Nil{}:
      {==}
    case Con{Ports.Outlet{x, y, dir}, r}:
      {==}

def listed_up(ks: +List<Game.Link>, +x: Nat, +y: Nat, +bx: Bool, +by: Bool) ->
    {Ports.listed(ks, x, y) == Ports.listed(up_links(ks, bx, by), up(bx, x), up(by, y)) : Bool}:
  match ks:
    case Nil{}:
      {==}
    case Con{Game.Link{+a, +b}, +r}:
      %eq_up(bx, x, a) : {Bool.or(Bool.and(Nat.is_eq(x, a), Nat.is_eq(y, b)), Ports.listed(r, x, y)) ==
        Bool.or(Bool.and(_, Nat.is_eq(up(by, y), up(by, b))), Ports.listed(up_links(r, bx, by), up(bx, x), up(by, y))) :
          Bool}
      %eq_up(by, y, b) : {Bool.or(Bool.and(Nat.is_eq(x, a), Nat.is_eq(y, b)), Ports.listed(r, x, y)) ==
        Bool.or(Bool.and(Nat.is_eq(x, a), _), Ports.listed(up_links(r, bx, by), up(bx, x), up(by, y))) : Bool}
      %listed_up(r, x, y, bx, by) : {Bool.or(Bool.and(Nat.is_eq(x, a), Nat.is_eq(y, b)), Ports.listed(r, x, y)) ==
        Bool.or(Bool.and(Nat.is_eq(x, a), Nat.is_eq(y, b)), _) : Bool}
      {==}

def distinct_up(ks: +List<Game.Link>, +bx: Bool, +by: Bool) ->
    {Ports.distinct(ks) == Ports.distinct(up_links(ks, bx, by)) : Bool}:
  match ks:
    case Nil{}:
      {==}
    case Con{Game.Link{+x, +y}, +r}:
      %listed_up(r, x, y, bx, by) : {Ports.distinct(Game.Link{x, y} <> r) ==
        Bool.and(Bool.not(_), Ports.distinct(up_links(r, bx, by))) : Bool}
      %distinct_up(r, bx, by) :
        {Ports.distinct(Game.Link{x, y} <> r) == Bool.and(Bool.not(Ports.listed(r, x, y)), _) : Bool}
      {==}

# ports_ok with each part worked out.
def ports_with(+box: Bool, +sm: Nat, +out: Bool, +iok: Bool, +ook: Bool, +tc: Rate.Rate, +tsd: Rate.Rate, +nc: Nat,
  +ns: Nat, +gl: Bool, +gd: Bool, +gn: Bool, q: Rate.Request) -> Bool:
  match q:
    case Rate.Request{wanted, +coal, +sand}:
      box && (Nat.is_lt(0n, sm) && (out && (iok && (ook && (Rate.is_le(tc, coal) && (Rate.is_le(tsd, sand) &&
        (B.minimal(nc, coal) && (B.minimal(ns, sand) && (gl && (gd && gn))))))))))

def ports_nil(+w: Nat, +h: Nat, +ins: +List<Ports.Inlet>, +outs: +List<Ports.Outlet>, +gs: +List<Game.Link>,
  q: Rate.Request) -> {B.ports_ok(B.Design{B.Layout{w, h, Nil{}}, ins, outs, gs}, q) == False{} : Bool}:
  match q:
    case Rate.Request{wanted, coal, sand}:
      {==}

def ports_cons(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<Ports.Inlet>, +outs: +List<Ports.Outlet>,
  +gs: +List<Game.Link>, q: Rate.Request, +bx: Bool, +by: Bool,
  same: {up_bounds(B.bounds(ts), bx, by) == B.bounds(up_tiles(ts, bx, by)) : B.Bounds}) ->
    {B.ports_ok(B.Design{B.Layout{w, h, ts}, ins, outs, gs}, q) ==
      B.ports_ok(up_design(B.Design{B.Layout{w, h, ts}, ins, outs, gs}, bx, by), q) : Bool}:
  match q:
    case Rate.Request{+wanted, +coal, +sand}:
      +q = {Rate.Request{wanted, coal, sand} : Rate.Request}
      +was = B.ports_ok(B.Design{B.Layout{w, h, ts}, ins, outs, gs}, q)
      +us = up_tiles(ts, bx, by)
      +ins2 = up_ins(ins, bx, by)
      +b = B.bounds(ts)
      %same : {was == ports_with(B.box_ok(_), B.smelters(us), B.some_outlet(up_outs(outs, bx, by)), B.inlets_ok(ins2,
        us, _), B.outlets_ok(up_outs(outs, bx, by), us, _), Ports.total(ins2, M.Coal{}), Ports.total(ins2, M.Sand{}),
        B.inlets_of(ins2, M.Coal{}), B.inlets_of(ins2, M.Sand{}), B.some_link(up_links(gs, bx, by)),
        Ports.distinct(up_links(gs, bx, by)), B.all_nodes(up_links(gs, bx, by), us), q) : Bool}
      %box_up(b, bx, by) : {was == ports_with(_, B.smelters(us), B.some_outlet(up_outs(outs, bx, by)),
        B.inlets_ok(ins2, us, up_bounds(b, bx, by)), B.outlets_ok(up_outs(outs, bx, by), us, up_bounds(b, bx, by)),
        Ports.total(ins2, M.Coal{}), Ports.total(ins2, M.Sand{}), B.inlets_of(ins2, M.Coal{}), B.inlets_of(ins2,
        M.Sand{}), B.some_link(up_links(gs, bx, by)), Ports.distinct(up_links(gs, bx, by)), B.all_nodes(up_links(gs,
        bx, by), us), q) : Bool}
      %smelters_up(ts, bx, by) : {was == ports_with(B.box_ok(b), _, B.some_outlet(up_outs(outs, bx, by)),
        B.inlets_ok(ins2, us, up_bounds(b, bx, by)), B.outlets_ok(up_outs(outs, bx, by), us, up_bounds(b, bx, by)),
        Ports.total(ins2, M.Coal{}), Ports.total(ins2, M.Sand{}), B.inlets_of(ins2, M.Coal{}), B.inlets_of(ins2,
        M.Sand{}), B.some_link(up_links(gs, bx, by)), Ports.distinct(up_links(gs, bx, by)), B.all_nodes(up_links(gs,
        bx, by), us), q) : Bool}
      %some_outlet_up(outs, bx, by) : {was == ports_with(B.box_ok(b), B.smelters(ts), _, B.inlets_ok(ins2, us,
        up_bounds(b, bx, by)), B.outlets_ok(up_outs(outs, bx, by), us, up_bounds(b, bx, by)), Ports.total(ins2,
        M.Coal{}), Ports.total(ins2, M.Sand{}), B.inlets_of(ins2, M.Coal{}), B.inlets_of(ins2, M.Sand{}),
        B.some_link(up_links(gs, bx, by)), Ports.distinct(up_links(gs, bx, by)), B.all_nodes(up_links(gs, bx, by),
        us), q) : Bool}
      %inlets_ok_up(ins, ts, b, bx, by) : {was == ports_with(B.box_ok(b), B.smelters(ts), B.some_outlet(outs), _,
        B.outlets_ok(up_outs(outs, bx, by), us, up_bounds(b, bx, by)), Ports.total(ins2, M.Coal{}), Ports.total(ins2,
        M.Sand{}), B.inlets_of(ins2, M.Coal{}), B.inlets_of(ins2, M.Sand{}), B.some_link(up_links(gs, bx, by)),
        Ports.distinct(up_links(gs, bx, by)), B.all_nodes(up_links(gs, bx, by), us), q) : Bool}
      %outlets_ok_up(outs, ts, b, bx, by) : {was == ports_with(B.box_ok(b), B.smelters(ts), B.some_outlet(outs),
        B.inlets_ok(ins, ts, b), _, Ports.total(ins2, M.Coal{}), Ports.total(ins2, M.Sand{}), B.inlets_of(ins2,
        M.Coal{}), B.inlets_of(ins2, M.Sand{}), B.some_link(up_links(gs, bx, by)), Ports.distinct(up_links(gs, bx,
        by)), B.all_nodes(up_links(gs, bx, by), us), q) : Bool}
      %total_up(ins, M.Coal{}, bx, by) : {was == ports_with(B.box_ok(b), B.smelters(ts), B.some_outlet(outs),
        B.inlets_ok(ins, ts, b), B.outlets_ok(outs, ts, b), _, Ports.total(ins2, M.Sand{}), B.inlets_of(ins2,
        M.Coal{}), B.inlets_of(ins2, M.Sand{}), B.some_link(up_links(gs, bx, by)), Ports.distinct(up_links(gs, bx,
        by)), B.all_nodes(up_links(gs, bx, by), us), q) : Bool}
      %total_up(ins, M.Sand{}, bx, by) : {was == ports_with(B.box_ok(b), B.smelters(ts), B.some_outlet(outs),
        B.inlets_ok(ins, ts, b), B.outlets_ok(outs, ts, b), Ports.total(ins, M.Coal{}), _, B.inlets_of(ins2,
        M.Coal{}), B.inlets_of(ins2, M.Sand{}), B.some_link(up_links(gs, bx, by)), Ports.distinct(up_links(gs, bx,
        by)), B.all_nodes(up_links(gs, bx, by), us), q) : Bool}
      %count_up(ins, M.Coal{}, bx, by) : {was == ports_with(B.box_ok(b), B.smelters(ts), B.some_outlet(outs),
        B.inlets_ok(ins, ts, b), B.outlets_ok(outs, ts, b), Ports.total(ins, M.Coal{}), Ports.total(ins, M.Sand{}), _,
        B.inlets_of(ins2, M.Sand{}), B.some_link(up_links(gs, bx, by)), Ports.distinct(up_links(gs, bx, by)),
        B.all_nodes(up_links(gs, bx, by), us), q) : Bool}
      %count_up(ins, M.Sand{}, bx, by) : {was == ports_with(B.box_ok(b), B.smelters(ts), B.some_outlet(outs),
        B.inlets_ok(ins, ts, b), B.outlets_ok(outs, ts, b), Ports.total(ins, M.Coal{}), Ports.total(ins, M.Sand{}),
        B.inlets_of(ins, M.Coal{}), _, B.some_link(up_links(gs, bx, by)), Ports.distinct(up_links(gs, bx, by)),
        B.all_nodes(up_links(gs, bx, by), us), q) : Bool}
      %some_link_up(gs, bx, by) : {was == ports_with(B.box_ok(b), B.smelters(ts), B.some_outlet(outs),
        B.inlets_ok(ins, ts, b), B.outlets_ok(outs, ts, b), Ports.total(ins, M.Coal{}), Ports.total(ins, M.Sand{}),
        B.inlets_of(ins, M.Coal{}), B.inlets_of(ins, M.Sand{}), _, Ports.distinct(up_links(gs, bx, by)),
        B.all_nodes(up_links(gs, bx, by), us), q) : Bool}
      %distinct_up(gs, bx, by) : {was == ports_with(B.box_ok(b), B.smelters(ts), B.some_outlet(outs), B.inlets_ok(ins,
        ts, b), B.outlets_ok(outs, ts, b), Ports.total(ins, M.Coal{}), Ports.total(ins, M.Sand{}), B.inlets_of(ins,
        M.Coal{}), B.inlets_of(ins, M.Sand{}), B.some_link(gs), _, B.all_nodes(up_links(gs, bx, by), us), q) : Bool}
      %all_nodes_up(gs, ts, bx, by) : {was == ports_with(B.box_ok(b), B.smelters(ts), B.some_outlet(outs),
        B.inlets_ok(ins, ts, b), B.outlets_ok(outs, ts, b), Ports.total(ins, M.Coal{}), Ports.total(ins, M.Sand{}),
        B.inlets_of(ins, M.Coal{}), B.inlets_of(ins, M.Sand{}), B.some_link(gs), Ports.distinct(gs), _, q) : Bool}
      {==}

def ports_up(d: B.Design, +q: Rate.Request, +bx: Bool, +by: Bool) ->
    {B.ports_ok(d, q) == B.ports_ok(up_design(d, bx, by), q) : Bool}:
  match d:
    case B.Design{B.Layout{+w, +h, ts}, +ins, +outs, +gs}:
      match ts:
        case Nil{}:
          %Equal.sym(Bool, B.ports_ok(B.Design{B.Layout{w, h, Nil{}}, up_ins(ins, bx, by), up_outs(outs, bx, by),
            up_links(gs, bx, by)}, q), False{}, ports_nil(w, h, up_ins(ins, bx, by), up_outs(outs, bx, by),
            up_links(gs, bx, by), q)) : {B.ports_ok(B.Design{B.Layout{w, h, Nil{}}, ins, outs, gs}, q) == _ : Bool}
          ports_nil(w, h, ins, outs, gs, q)
        case Con{+t, +r}:
          ports_cons(w, h, t <> r, ins, outs, gs, q, bx, by, cons_up(r, t, bx, by))

def legal_up(+d: B.Design, +q: Rate.Request, +bx: Bool, +by: Bool) ->
    {B.legal(d, q) == B.legal(up_design(d, bx, by), q) : Bool}:
  %placed_up(d, bx, by) : {B.legal(d, q) == Bool.and(_, B.ports_ok(up_design(d, bx, by), q)) : Bool}
  %ports_up(d, q, bx, by) : {B.legal(d, q) == Bool.and(B.placed(d), _) : Bool}
  {==}


# ---- One step, for the law ----

def Serving(+q: Rate.Request, +n: Nat, +x: B.Live, +y: B.Live) -> Type:
  Service.serves(~B.Live, ~B.step, ~B.silicon, ~B.coal, ~B.sand, q, x, n) &
    T.busy_on(~B.Live, ~B.step, ~L.dial, y, q, n)

def serving(+q: Rate.Request, +n: Nat, -x: B.Live, -y: B.Live, -x2: B.Live, -y2: B.Live, e: {x2 == x : B.Live},
  f: {y2 == y : B.Live}, w: Serving(q, n, x, y)) -> Serving(q, n, x2, y2):
  %Equal.sym(B.Live, x2, x, e) : Serving(q, n, _, y2)
  %Equal.sym(B.Live, y2, y, f) : Serving(q, n, x, _)
  w

# Two designs with the same rules and the same first states work alike.
def alike(+q: Rate.Request, -d: B.Design, -e: B.Design, +n: Nat, le: @r:Rate.Request -> {B.legal(e, r) == B.legal(d, r) : Bool},
  nominal: @l:B.Luck -> {B.init(B.Job{e, M.Nominal{}, l}) == B.init(B.Job{d, M.Nominal{}, l}) : B.Live},
  float: @l:B.Luck -> {B.init(B.Job{e, M.Float{}, l}) == B.init(B.Job{d, M.Float{}, l}) : B.Live},
  w: L.works(q, d, n)) -> L.works(q, e, n):
  (ok, all) = w
  (%Equal.sym(Bool, B.legal(e, M.split(q, Nat.sub(n, 1n))), B.legal(d, M.split(q, Nat.sub(n, 1n))),
      le(M.split(q, Nat.sub(n, 1n)))) : M.Yes(_)
    ok,
   +l => serving(q, n, B.init(B.Job{d, M.Nominal{}, l}), B.init(B.Job{d, M.Float{}, l}), B.init(B.Job{e, M.Nominal{}, l}),
     B.init(B.Job{e, M.Float{}, l}), nominal(l), float(l), all(l)))

def works_up(+q: Rate.Request, +d: B.Design, +n: Nat, +bx: Bool, +by: Bool, w: L.works(q, d, n)) ->
    L.works(q, up_design(d, bx, by), n):
  alike(q, d, up_design(d, bx, by), n,
    +r => Equal.sym(Bool, B.legal(d, r), B.legal(up_design(d, bx, by), r), legal_up(d, r, bx, by)),
    +l => Equal.sym(B.Live, B.init(B.Job{d, M.Nominal{}, l}), B.init(B.Job{up_design(d, bx, by), M.Nominal{}, l}),
      init_up(d, M.Nominal{}, l, bx, by)),
    +l => Equal.sym(B.Live, B.init(B.Job{d, M.Float{}, l}), B.init(B.Job{up_design(d, bx, by), M.Float{}, l}),
      init_up(d, M.Float{}, l, bx, by)), w)

def works_down(+q: Rate.Request, +d: B.Design, +n: Nat, +bx: Bool, +by: Bool, w: L.works(q, up_design(d, bx, by), n)) ->
    L.works(q, d, n):
  alike(q, up_design(d, bx, by), d, n, +r => legal_up(d, r, bx, by),
    +l => init_up(d, M.Nominal{}, l, bx, by), +l => init_up(d, M.Float{}, l, bx, by), w)

# ---- Moving by any amount ----

def move_link(k: Game.Link, dx: Nat, dy: Nat) -> Game.Link:
  match k:
    case Game.Link{x, y}:
      Game.Link{Nat.add(dx, x), Nat.add(dy, y)}

def move_links(ks: +List<Game.Link>, +dx: Nat, +dy: Nat) -> +List<Game.Link>:
  match ks:
    case Nil{}:
      Nil{}
    case Con{k, r}:
      move_link(k, dx, dy) <> move_links(r, dx, dy)

def move_to(to: Maybe<&2, Game.Link>, dx: Nat, dy: Nat) -> Maybe<&2, Game.Link>:
  match to:
    case None{}:
      None{}
    case Some{k}:
      Some{move_link(k, dx, dy)}

def move_tile(t: B.Tile, +dx: Nat, +dy: Nat) -> B.Tile:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      B.Tile{b, Nat.add(dx, x), Nat.add(dy, y), rot, item, move_to(to, dx, dy), move_links(links, dx, dy)}

def move_tiles(ts: +List<B.Tile>, +dx: Nat, +dy: Nat) -> +List<B.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      move_tile(t, dx, dy) <> move_tiles(r, dx, dy)

def move_ins(ins: +List<Ports.Inlet>, +dx: Nat, +dy: Nat) -> +List<Ports.Inlet>:
  match ins:
    case Nil{}:
      Nil{}
    case Con{Ports.Inlet{x, y, from, item, rate}, r}:
      Ports.Inlet{Nat.add(dx, x), Nat.add(dy, y), from, item, rate} <> move_ins(r, dx, dy)

def move_outs(os: +List<Ports.Outlet>, +dx: Nat, +dy: Nat) -> +List<Ports.Outlet>:
  match os:
    case Nil{}:
      Nil{}
    case Con{Ports.Outlet{x, y, dir}, r}:
      Ports.Outlet{Nat.add(dx, x), Nat.add(dy, y), dir} <> move_outs(r, dx, dy)

# Every position of a design moves: tiles, bridge targets, node links, ports,
# and the nodes the grid reaches. The tiles keep their order.
def move(d: B.Design, +dx: Nat, +dy: Nat) -> B.Design:
  match d:
    case B.Design{B.Layout{w, h, ts}, ins, os, gs}:
      B.Design{B.Layout{w, h, move_tiles(ts, dx, dy)}, move_ins(ins, dx, dy), move_outs(os, dx, dy),
        move_links(gs, dx, dy)}

# Moving by nothing

def z_links(ks: +List<Game.Link>) -> {move_links(ks, 0n, 0n) == ks : +List<Game.Link>}:
  match ks:
    case Nil{}:
      {==}
    case Con{Game.Link{+x, +y}, +r}:
      %z_links(r) : {move_links({Game.Link{x, y} <> r : +List<Game.Link>}, 0n, 0n) ==
        Game.Link{x, y} <> _ : +List<Game.Link>}
      {==}

def z_to(to: Maybe<&2, Game.Link>) -> {move_to(to, 0n, 0n) == to : Maybe<&2, Game.Link>}:
  match to:
    case None{}:
      {==}
    case Some{Game.Link{x, y}}:
      {==}

def z_tile(t: B.Tile) -> {move_tile(t, 0n, 0n) == t : B.Tile}:
  match t:
    case B.Tile{+b, +x, +y, +rot, +item, +to, +links}:
      +t = {B.Tile{b, x, y, rot, item, to, links} : B.Tile}
      %z_to(to) : {move_tile(t, 0n, 0n) == B.Tile{b, x, y, rot, item, _, links} : B.Tile}
      %z_links(links) : {move_tile(t, 0n, 0n) == B.Tile{b, x, y, rot, item, move_to(to, 0n, 0n), _} : B.Tile}
      {==}

def z_tiles(ts: +List<B.Tile>) -> {move_tiles(ts, 0n, 0n) == ts : +List<B.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %z_tile(t) : {move_tiles({t <> r : +List<B.Tile>}, 0n, 0n) == _ <> r : +List<B.Tile>}
      %z_tiles(r) : {move_tiles({t <> r : +List<B.Tile>}, 0n, 0n) == move_tile(t, 0n, 0n) <> _ : +List<B.Tile>}
      {==}

def z_ins(ps: +List<Ports.Inlet>) -> {move_ins(ps, 0n, 0n) == ps : +List<Ports.Inlet>}:
  match ps:
    case Nil{}:
      {==}
    case Con{Ports.Inlet{+x, +y, +from, +item, +rate}, +r}:
      %z_ins(r) : {move_ins({Ports.Inlet{x, y, from, item, rate} <> r : +List<Ports.Inlet>}, 0n, 0n) ==
        Ports.Inlet{x, y, from, item, rate} <> _ : +List<Ports.Inlet>}
      {==}

def z_outs(ps: +List<Ports.Outlet>) -> {move_outs(ps, 0n, 0n) == ps : +List<Ports.Outlet>}:
  match ps:
    case Nil{}:
      {==}
    case Con{Ports.Outlet{+x, +y, +dir}, +r}:
      %z_outs(r) : {move_outs({Ports.Outlet{x, y, dir} <> r : +List<Ports.Outlet>}, 0n, 0n) ==
        Ports.Outlet{x, y, dir} <> _ : +List<Ports.Outlet>}
      {==}

def z_design(d: B.Design) -> {move(d, 0n, 0n) == d : B.Design}:
  match d:
    case B.Design{B.Layout{+w, +h, +ts}, +ins, +os, +gs}:
      +was = move({B.Design{B.Layout{w, h, ts}, ins, os, gs} : B.Design}, 0n, 0n)
      %z_tiles(ts) : {was == B.Design{B.Layout{w, h, _}, ins, os,
        gs} : B.Design}
      %z_ins(ins) : {was == B.Design{B.Layout{w, h, move_tiles(ts, 0n, 0n)}, _,
        os, gs} : B.Design}
      %z_outs(os) : {was == B.Design{B.Layout{w, h, move_tiles(ts, 0n, 0n)},
        move_ins(ins, 0n, 0n), _, gs} : B.Design}
      %z_links(gs) : {was == B.Design{B.Layout{w, h, move_tiles(ts, 0n, 0n)},
        move_ins(ins, 0n, 0n), move_outs(os, 0n, 0n), _} : B.Design}
      {==}

# One more tile to the right

def x_links(ks: +List<Game.Link>, +dx: Nat, +dy: Nat) -> {up_links(move_links(ks, dx, dy), True{}, False{}) == move_links(ks, 1n+dx, dy) : +List<Game.Link>}:
  match ks:
    case Nil{}:
      {==}
    case Con{Game.Link{+x, +y}, +r}:
      %x_links(r, dx, dy) : {up_links(move_links({Game.Link{x, y} <> r : +List<Game.Link>}, dx, dy), True{}, False{}) ==
        move_link(Game.Link{x, y}, 1n+dx, dy) <> _ : +List<Game.Link>}
      {==}

def x_to(to: Maybe<&2, Game.Link>, +dx: Nat, +dy: Nat) -> {up_to(move_to(to, dx, dy), True{}, False{}) == move_to(to, 1n+dx, dy) : Maybe<&2, Game.Link>}:
  match to:
    case None{}:
      {==}
    case Some{Game.Link{x, y}}:
      {==}

def x_tile(t: B.Tile, +dx: Nat, +dy: Nat) -> {up_tile(move_tile(t, dx, dy), True{}, False{}) == move_tile(t, 1n+dx, dy) : B.Tile}:
  match t:
    case B.Tile{+b, +x, +y, +rot, +item, +to, +links}:
      +t = {B.Tile{b, x, y, rot, item, to, links} : B.Tile}
      %x_to(to, dx, dy) : {up_tile(move_tile(t, dx, dy), True{}, False{}) == B.Tile{b, 1n+Nat.add(dx, x), Nat.add(dy, y), rot, item, _, move_links(links, 1n+dx, dy)} : B.Tile}
      %x_links(links, dx, dy) : {up_tile(move_tile(t, dx, dy), True{}, False{}) == B.Tile{b, 1n+Nat.add(dx, x), Nat.add(dy, y), rot, item, up_to(move_to(to, dx, dy), True{}, False{}), _} : B.Tile}
      {==}

def x_tiles(ts: +List<B.Tile>, +dx: Nat, +dy: Nat) -> {up_tiles(move_tiles(ts, dx, dy), True{}, False{}) == move_tiles(ts, 1n+dx, dy) : +List<B.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %x_tile(t, dx, dy) : {up_tiles(move_tiles({t <> r : +List<B.Tile>}, dx, dy), True{}, False{}) == _ <> move_tiles(r, 1n+dx, dy) : +List<B.Tile>}
      %x_tiles(r, dx, dy) : {up_tiles(move_tiles({t <> r : +List<B.Tile>}, dx, dy), True{}, False{}) == up_tile(move_tile(t, dx, dy), True{}, False{}) <> _ : +List<B.Tile>}
      {==}

def x_ins(ps: +List<Ports.Inlet>, +dx: Nat, +dy: Nat) -> {up_ins(move_ins(ps, dx, dy), True{}, False{}) == move_ins(ps, 1n+dx, dy) : +List<Ports.Inlet>}:
  match ps:
    case Nil{}:
      {==}
    case Con{Ports.Inlet{+x, +y, +from, +item, +rate}, +r}:
      %x_ins(r, dx, dy) : {up_ins(move_ins({Ports.Inlet{x, y, from, item, rate} <> r : +List<Ports.Inlet>}, dx, dy), True{}, False{}) ==
        Ports.Inlet{1n+Nat.add(dx, x), Nat.add(dy, y), from, item, rate} <> _ : +List<Ports.Inlet>}
      {==}

def x_outs(ps: +List<Ports.Outlet>, +dx: Nat, +dy: Nat) -> {up_outs(move_outs(ps, dx, dy), True{}, False{}) == move_outs(ps, 1n+dx, dy) : +List<Ports.Outlet>}:
  match ps:
    case Nil{}:
      {==}
    case Con{Ports.Outlet{+x, +y, +dir}, +r}:
      %x_outs(r, dx, dy) : {up_outs(move_outs({Ports.Outlet{x, y, dir} <> r : +List<Ports.Outlet>}, dx, dy), True{}, False{}) ==
        Ports.Outlet{1n+Nat.add(dx, x), Nat.add(dy, y), dir} <> _ : +List<Ports.Outlet>}
      {==}

def x_design(d: B.Design, +dx: Nat, +dy: Nat) -> {up_design(move(d, dx, dy), True{}, False{}) == move(d, 1n+dx, dy) : B.Design}:
  match d:
    case B.Design{B.Layout{+w, +h, +ts}, +ins, +os, +gs}:
      +was = up_design(move({B.Design{B.Layout{w, h, ts}, ins, os, gs} : B.Design}, dx, dy), True{}, False{})
      %x_tiles(ts, dx, dy) : {was == B.Design{B.Layout{w, h, _}, move_ins(ins, 1n+dx, dy), move_outs(os, 1n+dx, dy),
        move_links(gs, 1n+dx, dy)} : B.Design}
      %x_ins(ins, dx, dy) : {was == B.Design{B.Layout{w, h, up_tiles(move_tiles(ts, dx, dy), True{}, False{})}, _,
        move_outs(os, 1n+dx, dy), move_links(gs, 1n+dx, dy)} : B.Design}
      %x_outs(os, dx, dy) : {was == B.Design{B.Layout{w, h, up_tiles(move_tiles(ts, dx, dy), True{}, False{})},
        up_ins(move_ins(ins, dx, dy), True{}, False{}), _, move_links(gs, 1n+dx, dy)} : B.Design}
      %x_links(gs, dx, dy) : {was == B.Design{B.Layout{w, h, up_tiles(move_tiles(ts, dx, dy), True{}, False{})},
        up_ins(move_ins(ins, dx, dy), True{}, False{}), up_outs(move_outs(os, dx, dy), True{}, False{}), _} : B.Design}
      {==}

# One more tile up

def y_links(ks: +List<Game.Link>, +dy: Nat) -> {up_links(move_links(ks, 0n, dy), False{}, True{}) == move_links(ks, 0n, 1n+dy) : +List<Game.Link>}:
  match ks:
    case Nil{}:
      {==}
    case Con{Game.Link{+x, +y}, +r}:
      %y_links(r, dy) : {up_links(move_links({Game.Link{x, y} <> r : +List<Game.Link>}, 0n, dy), False{}, True{}) ==
        move_link(Game.Link{x, y}, 0n, 1n+dy) <> _ : +List<Game.Link>}
      {==}

def y_to(to: Maybe<&2, Game.Link>, +dy: Nat) -> {up_to(move_to(to, 0n, dy), False{}, True{}) == move_to(to, 0n, 1n+dy) : Maybe<&2, Game.Link>}:
  match to:
    case None{}:
      {==}
    case Some{Game.Link{x, y}}:
      {==}

def y_tile(t: B.Tile, +dy: Nat) -> {up_tile(move_tile(t, 0n, dy), False{}, True{}) == move_tile(t, 0n, 1n+dy) : B.Tile}:
  match t:
    case B.Tile{+b, +x, +y, +rot, +item, +to, +links}:
      +t = {B.Tile{b, x, y, rot, item, to, links} : B.Tile}
      %y_to(to, dy) : {up_tile(move_tile(t, 0n, dy), False{}, True{}) == B.Tile{b, x, 1n+Nat.add(dy, y), rot, item, _, move_links(links, 0n, 1n+dy)} : B.Tile}
      %y_links(links, dy) : {up_tile(move_tile(t, 0n, dy), False{}, True{}) == B.Tile{b, x, 1n+Nat.add(dy, y), rot, item, up_to(move_to(to, 0n, dy), False{}, True{}), _} : B.Tile}
      {==}

def y_tiles(ts: +List<B.Tile>, +dy: Nat) -> {up_tiles(move_tiles(ts, 0n, dy), False{}, True{}) == move_tiles(ts, 0n, 1n+dy) : +List<B.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %y_tile(t, dy) : {up_tiles(move_tiles({t <> r : +List<B.Tile>}, 0n, dy), False{}, True{}) == _ <> move_tiles(r, 0n, 1n+dy) : +List<B.Tile>}
      %y_tiles(r, dy) : {up_tiles(move_tiles({t <> r : +List<B.Tile>}, 0n, dy), False{}, True{}) == up_tile(move_tile(t, 0n, dy), False{}, True{}) <> _ : +List<B.Tile>}
      {==}

def y_ins(ps: +List<Ports.Inlet>, +dy: Nat) -> {up_ins(move_ins(ps, 0n, dy), False{}, True{}) == move_ins(ps, 0n, 1n+dy) : +List<Ports.Inlet>}:
  match ps:
    case Nil{}:
      {==}
    case Con{Ports.Inlet{+x, +y, +from, +item, +rate}, +r}:
      %y_ins(r, dy) : {up_ins(move_ins({Ports.Inlet{x, y, from, item, rate} <> r : +List<Ports.Inlet>}, 0n, dy), False{}, True{}) ==
        Ports.Inlet{x, 1n+Nat.add(dy, y), from, item, rate} <> _ : +List<Ports.Inlet>}
      {==}

def y_outs(ps: +List<Ports.Outlet>, +dy: Nat) -> {up_outs(move_outs(ps, 0n, dy), False{}, True{}) == move_outs(ps, 0n, 1n+dy) : +List<Ports.Outlet>}:
  match ps:
    case Nil{}:
      {==}
    case Con{Ports.Outlet{+x, +y, +dir}, +r}:
      %y_outs(r, dy) : {up_outs(move_outs({Ports.Outlet{x, y, dir} <> r : +List<Ports.Outlet>}, 0n, dy), False{}, True{}) ==
        Ports.Outlet{x, 1n+Nat.add(dy, y), dir} <> _ : +List<Ports.Outlet>}
      {==}

def y_design(d: B.Design, +dy: Nat) -> {up_design(move(d, 0n, dy), False{}, True{}) == move(d, 0n, 1n+dy) : B.Design}:
  match d:
    case B.Design{B.Layout{+w, +h, +ts}, +ins, +os, +gs}:
      +was = up_design(move({B.Design{B.Layout{w, h, ts}, ins, os, gs} : B.Design}, 0n, dy), False{}, True{})
      %y_tiles(ts, dy) : {was == B.Design{B.Layout{w, h, _}, move_ins(ins, 0n, 1n+dy), move_outs(os, 0n, 1n+dy),
        move_links(gs, 0n, 1n+dy)} : B.Design}
      %y_ins(ins, dy) : {was == B.Design{B.Layout{w, h, up_tiles(move_tiles(ts, 0n, dy), False{}, True{})}, _,
        move_outs(os, 0n, 1n+dy), move_links(gs, 0n, 1n+dy)} : B.Design}
      %y_outs(os, dy) : {was == B.Design{B.Layout{w, h, up_tiles(move_tiles(ts, 0n, dy), False{}, True{})},
        up_ins(move_ins(ins, 0n, dy), False{}, True{}), _, move_links(gs, 0n, 1n+dy)} : B.Design}
      %y_links(gs, dy) : {was == B.Design{B.Layout{w, h, up_tiles(move_tiles(ts, 0n, dy), False{}, True{})},
        up_ins(move_ins(ins, 0n, dy), False{}, True{}), up_outs(move_outs(os, 0n, dy), False{}, True{}), _} : B.Design}
      {==}

def moved(+dx: Nat, +dy: Nat, +q: Rate.Request, +d: B.Design, +n: Nat, w: L.works(q, d, n)) ->
    L.works(q, move(d, dx, dy), n):
  match dx:
    case 0n:
      match dy:
        case 0n:
          %Equal.sym(B.Design, move(d, 0n, 0n), d, z_design(d)) : L.works(q, _, n)
          w
        case 1n++p:
          %y_design(d, p) : L.works(q, _, n)
          works_up(q, move(d, 0n, p), n, False{}, True{}, moved(0n, p, q, d, n, w))
    case 1n++p:
      %x_design(d, p, dy) : L.works(q, _, n)
      works_up(q, move(d, p, dy), n, True{}, False{}, moved(p, dy, q, d, n, w))

def moved_back(+dx: Nat, +dy: Nat, +q: Rate.Request, +d: B.Design, +n: Nat, w: L.works(q, move(d, dx, dy), n)) ->
    L.works(q, d, n):
  match dx:
    case 0n:
      match dy:
        case 0n:
          %z_design(d) : L.works(q, _, n)
          w
        case 1n++p:
          moved_back(0n, p, q, d, n, works_down(q, move(d, 0n, p), n, False{}, True{},
            %Equal.sym(B.Design, up_design(move(d, 0n, p), False{}, True{}), move(d, 0n, 1n+p), y_design(d, p)) :
              L.works(q, _, n)
            w))
    case 1n++p:
      moved_back(p, dy, q, d, n, works_down(q, move(d, p, dy), n, True{}, False{},
        %Equal.sym(B.Design, up_design(move(d, p, dy), True{}, False{}), move(d, 1n+p, dy), x_design(d, p, dy)) :
          L.works(q, _, n)
        w))

# The plant itself is the same.
def move_compile(+dx: Nat, +dy: Nat, +d: B.Design, +t: M.Timing, +l: B.Luck) ->
    {B.compile(B.Job{d, t, l}) == B.compile(B.Job{move(d, dx, dy), t, l}) : B.Plant}:
  match dx:
    case 0n:
      match dy:
        case 0n:
          %Equal.sym(B.Design, move(d, 0n, 0n), d, z_design(d)) :
            {B.compile(B.Job{d, t, l}) == B.compile(B.Job{_, t, l}) : B.Plant}
          {==}
        case 1n++p:
          %y_design(d, p) : {B.compile(B.Job{d, t, l}) == B.compile(B.Job{_, t, l}) : B.Plant}
          %compile_up(move(d, 0n, p), t, l, False{}, True{}) : {B.compile(B.Job{d, t, l}) == _ : B.Plant}
          move_compile(0n, p, d, t, l)
    case 1n++p:
      %x_design(d, p, dy) : {B.compile(B.Job{d, t, l}) == B.compile(B.Job{_, t, l}) : B.Plant}
      %compile_up(move(d, p, dy), t, l, True{}, False{}) : {B.compile(B.Job{d, t, l}) == _ : B.Plant}
      move_compile(p, dy, d, t, l)

def move_init(+dx: Nat, +dy: Nat, +d: B.Design, +t: M.Timing, +l: B.Luck) ->
    {B.init(B.Job{d, t, l}) == B.init(B.Job{move(d, dx, dy), t, l}) : B.Live}:
  match dx:
    case 0n:
      match dy:
        case 0n:
          %Equal.sym(B.Design, move(d, 0n, 0n), d, z_design(d)) :
            {B.init(B.Job{d, t, l}) == B.init(B.Job{_, t, l}) : B.Live}
          {==}
        case 1n++p:
          %y_design(d, p) : {B.init(B.Job{d, t, l}) == B.init(B.Job{_, t, l}) : B.Live}
          %init_up(move(d, 0n, p), t, l, False{}, True{}) : {B.init(B.Job{d, t, l}) == _ : B.Live}
          move_init(0n, p, d, t, l)
    case 1n++p:
      %x_design(d, p, dy) : {B.init(B.Job{d, t, l}) == B.init(B.Job{_, t, l}) : B.Live}
      %init_up(move(d, p, dy), t, l, True{}, False{}) : {B.init(B.Job{d, t, l}) == _ : B.Live}
      move_init(p, dy, d, t, l)
