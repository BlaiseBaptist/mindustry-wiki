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

import ./Place.bend as P
import ./Overlap.bend as O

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

def no_link_up(to: Maybe<&2, Game.Link>, +bx: Bool, +by: Bool) -> {B.no_link(to) == B.no_link(up_to(to, bx, by)) : Bool}:
  match to:
    case None{}:
      {==}
    case Some{k}:
      {==}

def kind_up(s: Maybe<&2, B.Spot>, +from: Game.Rot, +rate: Rate.Rate, +bx: Bool, +by: Bool) ->
    {B.entry_kind(s, from, rate) == B.entry_kind(up_spot(s, bx, by), from, rate) : B.Entry}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{+b, x, y, +rot, item, +to, links}}}:
      %no_link_up(to, bx, by) : {B.entry_of(b, Ports.same_rot(rot, B.back(from)), B.no_link(to), B.fast(rate)) ==
        B.entry_of(b, Ports.same_rot(rot, B.back(from)), _, B.fast(rate)) : B.Entry}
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
    case B.Beamed{+b}:
      +was = up_led(B.led(B.Beamed{b}, s, k, 4n+x, 4n+y, from, item, rate), bx, by)
      %ahead2_up(from, x, y, bx, by) : {was == B.Led{Some{B.outside(b, _, B.back(from),
          Some{Game.Link{4n+up(bx, x), 4n+up(by, y)}})},
        B.Lead{item, Some{k}, B.ahead(4n+up(bx, x), 4n+up(by, y), from, 3n), B.back(from), rate}, B.is_phase(b)} : B.Led}
      %ahead3_up(from, x, y, bx, by) :
        {was == B.Led{Some{B.outside(b, up_link(B.ahead(4n+x, 4n+y, from, 2n), bx, by), B.back(from),
          Some{Game.Link{4n+up(bx, x), 4n+up(by, y)}})},
        B.Lead{item, Some{k}, _, B.back(from), rate}, B.is_phase(b)} : B.Led}
      %up4(bx, x) :
        {was == B.Led{Some{B.outside(b, up_link(B.ahead(4n+x, 4n+y, from, 2n), bx, by), B.back(from),
          Some{Game.Link{_, 4n+up(by, y)}})},
        B.Lead{item, Some{k}, up_link(B.ahead(4n+x, 4n+y, from, 3n), bx, by), B.back(from), rate}, B.is_phase(b)} : B.Led}
      %up4(by, y) :
        {was == B.Led{Some{B.outside(b, up_link(B.ahead(4n+x, 4n+y, from, 2n), bx, by), B.back(from),
          Some{Game.Link{up(bx, 4n+x), _}})},
        B.Lead{item, Some{k}, up_link(B.ahead(4n+x, 4n+y, from, 3n), bx, by), B.back(from), rate}, B.is_phase(b)} : B.Led}
      %outside_up(b, B.ahead(4n+x, 4n+y, from, 2n), B.back(from), Some{Game.Link{4n+x, 4n+y}}, bx, by) :
        {was == B.Led{Some{_},
        B.Lead{item, Some{k}, up_link(B.ahead(4n+x, 4n+y, from, 3n), bx, by), B.back(from), rate}, B.is_phase(b)} : B.Led}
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

def start_same(o: L.Order, +a: B.Job, +b: B.Job, e: {B.init(a) == B.init(b) : B.Live}) ->
    {L.start(o, a) == L.start(o, b) : B.Live}:
  match o:
    case L.Filed{}:
      e
    case L.Built{+ks}:
      %Equal.sym(B.Live, B.init(a), B.init(b), e) : {L.reorder(_, ks) == L.reorder(B.init(b), ks) : B.Live}
      {==}

def own_run(+o: L.Order, +q: Rate.Request, +n: Nat, +a: B.Job, +b: B.Job, +a2: B.Job, +b2: B.Job,
  e: {B.init(a2) == B.init(a) : B.Live}, f: {B.init(b2) == B.init(b) : B.Live},
  w: L.serves(L.start(o, a), q, n) & L.busy(L.start(o, b), q, n)) ->
    L.serves(L.start(o, a2), q, n) & L.busy(L.start(o, b2), q, n):
  (x, y) = w
  (%Equal.sym(B.Live, L.start(o, a2), L.start(o, a), start_same(o, a2, a, e)) : L.serves(_, q, n)
    x,
   %Equal.sym(B.Live, L.start(o, b2), L.start(o, b), start_same(o, b2, b, f)) : L.busy(_, q, n)
    y)

def any_run(+o: L.Order, +q: Rate.Request, +n: Nat, +a: B.Job, +b: B.Job, +a2: B.Job, +b2: B.Job,
  e: {B.init(a2) == B.init(a) : B.Live}, f: {B.init(b2) == B.init(b) : B.Live},
  w: L.delivers(L.start(o, a), q, n) & L.busy(L.start(o, b), q, n)) ->
    L.delivers(L.start(o, a2), q, n) & L.busy(L.start(o, b2), q, n):
  (x, y) = w
  (%Equal.sym(B.Live, L.start(o, a2), L.start(o, a), start_same(o, a2, a, e)) : L.delivers(_, q, n)
    x,
   %Equal.sym(B.Live, L.start(o, b2), L.start(o, b), start_same(o, b2, b, f)) : L.busy(_, q, n)
    y)

# Two designs that are alike in everything L.works_in asks: its rules, its
# first states, the rates the outside may offer, and the first states at those.
def alike(+o: L.Order, +q: Rate.Request, +d: B.Design, +e: B.Design, +n: Nat,
  le: @r:Rate.Request -> {L.legal(e, r) == L.legal(d, r) : Bool},
  nominal: @l:B.Luck -> {B.init(B.Job{e, M.Nominal{}, l}) == B.init(B.Job{d, M.Nominal{}, l}) : B.Live},
  float: @l:B.Luck -> {B.init(B.Job{e, M.Float{}, l}) == B.init(B.Job{d, M.Float{}, l}) : B.Live},
  of: @rs:+List<Rate.Rate> -> @r:Rate.Request -> {L.offers(d, rs, r) == L.offers(e, rs, r) : Bool},
  nominals: @rs:+List<Rate.Rate> -> @l:B.Luck ->
    {B.init(B.Job{L.supplied(e, rs), M.Nominal{}, l}) == B.init(B.Job{L.supplied(d, rs), M.Nominal{}, l}) : B.Live},
  floats: @rs:+List<Rate.Rate> -> @l:B.Luck ->
    {B.init(B.Job{L.supplied(e, rs), M.Float{}, l}) == B.init(B.Job{L.supplied(d, rs), M.Float{}, l}) : B.Live},
  w: L.works_in(o, q, d, n)) -> L.works_in(o, q, e, n):
  (ok, more) = w
  (own, any) = more
  +s = M.split(q, Nat.sub(n, 1n))
  (%Equal.sym(Bool, L.legal(e, s), L.legal(d, s), le(s)) : M.Yes(_)
    ok,
   (+l => own_run(o, q, n, B.Job{d, M.Nominal{}, l}, B.Job{d, M.Float{}, l}, B.Job{e, M.Nominal{}, l},
      B.Job{e, M.Float{}, l}, nominal(l), float(l), own(l)),
    +rs => off => +l => any_run(o, q, n, B.Job{L.supplied(d, rs), M.Nominal{}, l}, B.Job{L.supplied(d, rs), M.Float{}, l},
      B.Job{L.supplied(e, rs), M.Nominal{}, l}, B.Job{L.supplied(e, rs), M.Float{}, l}, nominals(rs, l), floats(rs, l),
      any(rs, (%Equal.sym(Bool, L.offers(d, rs, s), L.offers(e, rs, s), of(rs, s)) : M.Yes(_)
        off), l))))

# The rates of the inlets change nothing about where they are.
def refit_up(ins: +List<Ports.Inlet>, rs: +List<Rate.Rate>, +bx: Bool, +by: Bool) ->
    {up_ins(L.refit(ins, rs), bx, by) == L.refit(up_ins(ins, bx, by), rs) : +List<Ports.Inlet>}:
  match ins rs:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{r, more}:
      {==}
    case Con{Ports.Inlet{x, y, from, item, old}, rest} Nil{}:
      {==}
    case Con{Ports.Inlet{+x, +y, +from, +item, old}, +rest} Con{+r, +more}:
      %refit_up(rest, more, bx, by) : {Ports.Inlet{up(bx, x), up(by, y), from, item, r} <>
        up_ins(L.refit(rest, more), bx, by) == Ports.Inlet{up(bx, x), up(by, y), from, item, r} <> _ :
          +List<Ports.Inlet>}
      {==}

def supplied_up(d: B.Design, +rs: +List<Rate.Rate>, +bx: Bool, +by: Bool) ->
    {up_design(L.supplied(d, rs), bx, by) == L.supplied(up_design(d, bx, by), rs) : B.Design}:
  match d:
    case B.Design{B.Layout{+w, +h, +ts}, +ins, +os, +gs}:
      %refit_up(ins, rs, bx, by) : {B.Design{B.Layout{w, h, up_tiles(ts, bx, by)}, up_ins(L.refit(ins, rs), bx, by),
        up_outs(os, bx, by), up_links(gs, bx, by)} == B.Design{B.Layout{w, h, up_tiles(ts, bx, by)}, _,
        up_outs(os, bx, by), up_links(gs, bx, by)} : B.Design}
      {==}

def offered_up(+d: B.Design, +rs: +List<Rate.Rate>, +t: M.Timing, +l: B.Luck, +bx: Bool, +by: Bool) ->
    {B.init(B.Job{L.supplied(d, rs), t, l}) == B.init(B.Job{L.supplied(up_design(d, bx, by), rs), t, l}) : B.Live}:
  %supplied_up(d, rs, bx, by) : {B.init(B.Job{L.supplied(d, rs), t, l}) == B.init(B.Job{_, t, l}) : B.Live}
  init_up(L.supplied(d, rs), t, l, bx, by)

def takes_up(s: Maybe<&2, B.Spot>, +r: Rate.Rate, +bx: Bool, +by: Bool) ->
    {L.takes(s, r) == L.takes(up_spot(s, bx, by), r) : Bool}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{b, x, y, rot, item, to, links}}}:
      {==}

def cat_ins(as: +List<Ports.Inlet>, bs: +List<Ports.Inlet>, +bx: Bool, +by: Bool) ->
    {up_ins(List.append(&2, Ports.Inlet, as, bs), bx, by) ==
      List.append(&2, Ports.Inlet, up_ins(as, bx, by), up_ins(bs, bx, by)) : +List<Ports.Inlet>}:
  match as:
    case Nil{}:
      {==}
    case Con{Ports.Inlet{+x, +y, +from, +item, +rate}, +r}:
      %cat_ins(r, bs, bx, by) : {Ports.Inlet{up(bx, x), up(by, y), from, item, rate} <>
        up_ins(List.append(&2, Ports.Inlet, r, bs), bx, by) ==
          Ports.Inlet{up(bx, x), up(by, y), from, item, rate} <> _ : +List<Ports.Inlet>}
      {==}

def offer_up(ins: +List<Ports.Inlet>, rs: +List<Rate.Rate>, +before: +List<Ports.Inlet>, +ts: +List<B.Tile>,
  +q: Rate.Request, +bx: Bool, +by: Bool) -> {L.offer(ins, rs, before, ts, q) ==
    L.offer(up_ins(ins, bx, by), rs, up_ins(before, bx, by), up_tiles(ts, bx, by), q) : Bool}:
  match ins rs:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{r, more}:
      {==}
    case Con{Ports.Inlet{x, y, from, item, old}, rest} Nil{}:
      {==}
    case Con{Ports.Inlet{+x, +y, +from, +item, +old}, +rest} Con{+r, +more}:
      +i = {Ports.Inlet{x, y, from, item, old} : Ports.Inlet}
      +was = L.offer(i <> rest, r <> more, before, ts, q)
      +us = up_tiles(ts, bx, by)
      +all = {Ports.Inlet{x, y, from, item, r} <> List.append(&2, Ports.Inlet, before, rest) : +List<Ports.Inlet>}
      +next = L.offer(up_ins(rest, bx, by), more, up_ins(i <> before, bx, by), us, q)
      %cat_ins(before, rest, bx, by) : {was == Bool.and(L.takes(B.find(us, 0n, up(bx, x), up(by, y)), r),
        Bool.and(Bool.or(Rate.is_le(old, r), Rate.is_le(L.use(q, item),
          Ports.total(Ports.Inlet{up(bx, x), up(by, y), from, item, r} <> _, item))), next)) : Bool}
      %total_up(all, item, bx, by) : {was == Bool.and(L.takes(B.find(us, 0n, up(bx, x), up(by, y)), r),
        Bool.and(Bool.or(Rate.is_le(old, r), Rate.is_le(L.use(q, item), _)), next)) : Bool}
      +mid = Bool.or(Rate.is_le(old, r), Rate.is_le(L.use(q, item), Ports.total(all, item)))
      %find_up(ts, 0n, x, y, bx, by) : {was == Bool.and(L.takes(_, r), Bool.and(mid, next)) : Bool}
      %takes_up(B.find(ts, 0n, x, y), r, bx, by) : {was == Bool.and(_, Bool.and(mid, next)) : Bool}
      %offer_up(rest, more, i <> before, ts, q, bx, by) :
        {was == Bool.and(L.takes(B.find(ts, 0n, x, y), r), Bool.and(mid, _)) : Bool}
      {==}

def offers_up(d: B.Design, +rs: +List<Rate.Rate>, +q: Rate.Request, +bx: Bool, +by: Bool) ->
    {L.offers(d, rs, q) == L.offers(up_design(d, bx, by), rs, q) : Bool}:
  match d:
    case B.Design{B.Layout{w, h, +ts}, +ins, os, gs}:
      offer_up(ins, rs, Nil{}, ts, q, bx, by)

def slack_up(ins: +List<Ports.Inlet>, +item: M.Item, +bx: Bool, +by: Bool) ->
    {L.slack(ins, item) == L.slack(up_ins(ins, bx, by), item) : Nat}:
  match ins:
    case Nil{}:
      {==}
    case Con{Ports.Inlet{x, y, from, +i, +rate}, +r}:
      +one = M.ones(Bool.and(M.same_item(i, item), Bool.not(L.full(rate))))
      %slack_up(r, item, bx, by) : {Nat.add(one, L.slack(r, item)) == Nat.add(one, _) : Nat}
      {==}

def enough_with(+u: Rate.Rate, +t: Rate.Rate, +k: Nat, +s: Nat) -> Bool:
  Rate.is_le(u, t) && (B.minimal(k, u) && Nat.is_le(s, 1n))

def enough_up(+ins: +List<Ports.Inlet>, +item: M.Item, +u: Rate.Rate, +bx: Bool, +by: Bool) ->
    {L.enough(ins, item, u) == L.enough(up_ins(ins, bx, by), item, u) : Bool}:
  +us = up_ins(ins, bx, by)
  %total_up(ins, item, bx, by) :
    {L.enough(ins, item, u) == enough_with(u, _, B.inlets_of(us, item), L.slack(us, item)) : Bool}
  %count_up(ins, item, bx, by) :
    {L.enough(ins, item, u) == enough_with(u, Ports.total(ins, item), _, L.slack(us, item)) : Bool}
  %slack_up(ins, item, bx, by) :
    {L.enough(ins, item, u) == enough_with(u, Ports.total(ins, item), B.inlets_of(ins, item), _) : Bool}
  {==}

def inlets_up(d: B.Design, +bx: Bool, +by: Bool) ->
    {up_ins(L.inlets(d), bx, by) == L.inlets(up_design(d, bx, by)) : +List<Ports.Inlet>}:
  match d:
    case B.Design{B.Layout{w, h, ts}, ins, os, gs}:
      {==}

def rules_up(+d: B.Design, +q: Rate.Request, +bx: Bool, +by: Bool) ->
    {L.legal(d, q) == L.legal(up_design(d, bx, by), q) : Bool}:
  +e = up_design(d, bx, by)
  +was = L.legal(d, q)
  +uc = L.use(q, M.Coal{})
  +us = L.use(q, M.Sand{})
  +mv = up_ins(L.inlets(d), bx, by)
  %inlets_up(d, bx, by) : {was == Bool.and(B.legal(e, q), Bool.and(L.enough(_, M.Coal{}, uc),
    L.enough(_, M.Sand{}, us))) : Bool}
  %legal_up(d, q, bx, by) : {was == Bool.and(_, Bool.and(L.enough(mv, M.Coal{}, uc),
    L.enough(mv, M.Sand{}, us))) : Bool}
  %enough_up(L.inlets(d), M.Coal{}, uc, bx, by) : {was == Bool.and(B.legal(d, q), Bool.and(_,
    L.enough(mv, M.Sand{}, us))) : Bool}
  %enough_up(L.inlets(d), M.Sand{}, us, bx, by) : {was == Bool.and(B.legal(d, q),
    Bool.and(L.enough(L.inlets(d), M.Coal{}, uc), _)) : Bool}
  {==}

def works_up(+o: L.Order, +q: Rate.Request, +d: B.Design, +n: Nat, +bx: Bool, +by: Bool,
  w: L.works_in(o, q, d, n)) -> L.works_in(o, q, up_design(d, bx, by), n):
  alike(o, q, d, up_design(d, bx, by), n,
    +r => Equal.sym(Bool, L.legal(d, r), L.legal(up_design(d, bx, by), r), rules_up(d, r, bx, by)),
    +l => Equal.sym(B.Live, B.init(B.Job{d, M.Nominal{}, l}), B.init(B.Job{up_design(d, bx, by), M.Nominal{}, l}),
      init_up(d, M.Nominal{}, l, bx, by)),
    +l => Equal.sym(B.Live, B.init(B.Job{d, M.Float{}, l}), B.init(B.Job{up_design(d, bx, by), M.Float{}, l}),
      init_up(d, M.Float{}, l, bx, by)),
    +rs => +r => offers_up(d, rs, r, bx, by),
    +rs => +l => Equal.sym(B.Live, B.init(B.Job{L.supplied(d, rs), M.Nominal{}, l}),
      B.init(B.Job{L.supplied(up_design(d, bx, by), rs), M.Nominal{}, l}), offered_up(d, rs, M.Nominal{}, l, bx,
      by)),
    +rs => +l => Equal.sym(B.Live, B.init(B.Job{L.supplied(d, rs), M.Float{}, l}),
      B.init(B.Job{L.supplied(up_design(d, bx, by), rs), M.Float{}, l}), offered_up(d, rs, M.Float{}, l, bx, by)), w)

def works_down(+o: L.Order, +q: Rate.Request, +d: B.Design, +n: Nat, +bx: Bool, +by: Bool,
  w: L.works_in(o, q, up_design(d, bx, by), n)) -> L.works_in(o, q, d, n):
  alike(o, q, up_design(d, bx, by), d, n,
    +r => rules_up(d, r, bx, by),
    +l => init_up(d, M.Nominal{}, l, bx, by),
    +l => init_up(d, M.Float{}, l, bx, by),
    +rs => +r => Equal.sym(Bool, L.offers(d, rs, r), L.offers(up_design(d, bx, by), rs, r), offers_up(d, rs, r, bx,
      by)),
    +rs => +l => offered_up(d, rs, M.Nominal{}, l, bx, by),
    +rs => +l => offered_up(d, rs, M.Float{}, l, bx, by), w)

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

def moved(+dx: Nat, +dy: Nat, +o: L.Order, +q: Rate.Request, +d: B.Design, +n: Nat, w: L.works_in(o, q, d, n)) ->
    L.works_in(o, q, move(d, dx, dy), n):
  match dx:
    case 0n:
      match dy:
        case 0n:
          %Equal.sym(B.Design, move(d, 0n, 0n), d, z_design(d)) : L.works_in(o, q, _, n)
          w
        case 1n++p:
          %y_design(d, p) : L.works_in(o, q, _, n)
          works_up(o, q, move(d, 0n, p), n, False{}, True{}, moved(0n, p, o, q, d, n, w))
    case 1n++p:
      %x_design(d, p, dy) : L.works_in(o, q, _, n)
      works_up(o, q, move(d, p, dy), n, True{}, False{}, moved(p, dy, o, q, d, n, w))

def moved_back(+dx: Nat, +dy: Nat, +o: L.Order, +q: Rate.Request, +d: B.Design, +n: Nat, w: L.works_in(o, q, move(d, dx, dy), n)) ->
    L.works_in(o, q, d, n):
  match dx:
    case 0n:
      match dy:
        case 0n:
          %z_design(d) : L.works_in(o, q, _, n)
          w
        case 1n++p:
          moved_back(0n, p, o, q, d, n, works_down(o, q, move(d, 0n, p), n, False{}, True{},
            %Equal.sym(B.Design, up_design(move(d, 0n, p), False{}, True{}), move(d, 0n, 1n+p), y_design(d, p)) :
              L.works_in(o, q, _, n)
            w))
    case 1n++p:
      moved_back(p, dy, o, q, d, n, works_down(o, q, move(d, p, dy), n, True{}, False{},
        %Equal.sym(B.Design, up_design(move(d, p, dy), True{}, False{}), move(d, 1n+p, dy), x_design(d, p, dy)) :
          L.works_in(o, q, _, n)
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


# ---- What a player gets from a file ----
#
# From Mindustry v160.9, for a paste on clear ground with desktop controls:
# - Schematics.toPlans sorts the plans by schematicPriority. The sort is stable
#   and only nodes have a lower priority, so they go last.
# - InputHandler.flushPlans takes the plans in that order and checks each one
#   against the plans already queued, before anything is built (validPlace).
#   A plan that overlaps a queued one is skipped, unless its block can replace
#   the other's and both have the same position. A mass driver's position in
#   the game is its middle; nothing replaces it and it replaces nothing.
# - BuilderComp.addBuild then removes the queued plan at that position.

def Yes(b: Bool) -> Data:
  P.Yes(b)

def filled(ts: +List<B.Tile>) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case Con{t, r}:
      True{}

def put(b: Bool, t: B.Tile, ts: +List<B.Tile>) -> +List<B.Tile>:
  match b:
    case False{}:
      ts
    case True{}:
      t <> ts

# In the transportation group. Overlap.bend had only the two belts of these.
def carries(b: B.Block) -> Bool:
  match b:
    case B.Smelter{}:
      False{}
    case B.Node{}:
      False{}
    case B.Driver{}:
      False{}
    case B.Void{}:
      False{}
    case o:
      True{}

# The blocks with a rotation. For them alone quickRotate lets a block replace
# its own kind, whatever the two rotations.
def turns(b: B.Block) -> Bool:
  match b:
    case B.Conveyor{}:
      True{}
    case B.Titanium{}:
      True{}
    case B.Armored{}:
      True{}
    case B.Plastanium{}:
      True{}
    case o:
      False{}

def is_plain(b: B.Block) -> Bool:
  match b:
    case B.Conveyor{}:
      True{}
    case B.Titanium{}:
      True{}
    case B.Armored{}:
      True{}
    case o:
      False{}

def is_tray(b: B.Block) -> Bool:
  match b:
    case B.Plastanium{}:
      True{}
    case o:
      False{}

def kin(a: B.Block, b: B.Block) -> Bool:
  match a b:
    case B.Smelter{} B.Smelter{}:
      True{}
    case B.Node{} B.Node{}:
      True{}
    case B.Conveyor{} B.Conveyor{}:
      True{}
    case B.Titanium{} B.Titanium{}:
      True{}
    case B.Armored{} B.Armored{}:
      True{}
    case B.Plastanium{} B.Plastanium{}:
      True{}
    case B.Junction{} B.Junction{}:
      True{}
    case B.Bridge{} B.Bridge{}:
      True{}
    case B.Phase{} B.Phase{}:
      True{}
    case B.Sorter{} B.Sorter{}:
      True{}
    case B.Inverted{} B.Inverted{}:
      True{}
    case B.Router{} B.Router{}:
      True{}
    case B.Distributor{} B.Distributor{}:
      True{}
    case B.Overflow{} B.Overflow{}:
      True{}
    case B.Underflow{} B.Underflow{}:
      True{}
    case B.Unloader{} B.Unloader{}:
      True{}
    case B.Driver{} B.Driver{}:
      True{}
    case B.Void{} B.Void{}:
      True{}
    case _ _:
      False{}

# Block.canReplace(other), here for a over b: both in the transportation group;
# a at least as large (the group has anyReplace); not a's own kind, unless it
# rotates; and Conveyor.canReplace refuses a plastanium conveyor.
def can_replace(+a: B.Block, +b: B.Block) -> Bool:
  (carries(a) && carries(b)) && (Nat.is_le(B.size(b), B.size(a)) &&
    ((Bool.not(kin(a, b)) || turns(a)) && Bool.not(is_plain(a) && is_tray(b))))

def is_node(t: B.Tile) -> Bool:
  B.is_node(B.block_of(t))

def replaces(t: B.Tile, u: B.Tile) -> Bool:
  can_replace(B.block_of(t), B.block_of(u))

def tx(t: B.Tile) -> Nat:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      x

def ty(t: B.Tile) -> Nat:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      y

def same_place(+t: B.Tile, +u: B.Tile) -> Bool:
  Bool.and(Nat.is_eq(tx(t), tx(u)), Nat.is_eq(ty(t), ty(u)))

# validPlace for t against one queued plan u.
def lands(+t: B.Tile, +u: B.Tile) -> Bool:
  Bool.or(Bool.not(B.overlap(t, u)), Bool.and(replaces(t, u), same_place(t, u)))

def fits(queue: +List<B.Tile>, +t: B.Tile) -> Bool:
  match queue:
    case Nil{}:
      True{}
    case +u <> us:
      Bool.and(lands(t, u), fits(us, t))

# Everything but nodes, which are queued last.
def early(ts: +List<B.Tile>) -> +List<B.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case +t <> us:
      put(Bool.not(is_node(t)), t, early(us))

# Whether a later early plan took the position of t.
def replaced(us: +List<B.Tile>, +t: B.Tile) -> Bool:
  match us:
    case Nil{}:
      False{}
    case +u <> r:
      Bool.or(Bool.and(Bool.not(is_node(u)), same_place(u, t)), replaced(r, t))

def queued(+t: B.Tile, +queue: +List<B.Tile>) -> Bool:
  Bool.and(Bool.not(is_node(t)), fits(queue, t))

def stays(+t: B.Tile, queue: +List<B.Tile>, rest: +List<B.Tile>) -> Bool:
  Bool.or(is_node(t), Bool.and(fits(queue, t), Bool.not(replaced(rest, t))))

def close(+t: B.Tile, queue: +List<B.Tile>, +rest: +List<B.Tile>) -> +List<B.Tile>:
  put(stays(t, queue, rest), t, rest)

# The early plans that survive. Nodes wait in their list positions. The queue
# keeps replaced plans, as the game's plan tree does: a conveyor can't follow a
# sorter that replaced a plastanium conveyor.
def first(ts: +List<B.Tile>, +queue: +List<B.Tile>) -> +List<B.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case +t <> us:
      close(t, queue, first(us, put(queued(t, queue), t, queue)))

# Early tiles stay. A node stays if it clears everything kept before it and
# every early tile after it, since those were queued before any node.
def clears(+t: B.Tile, queue: +List<B.Tile>, us: +List<B.Tile>) -> Bool:
  Bool.or(Bool.not(is_node(t)), Bool.and(B.clear_of(queue, t), B.clear_of(early(us), t)))

def second(ts: +List<B.Tile>, +queue: +List<B.Tile>) -> +List<B.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case +t <> +us:
      put(clears(t, queue, us), t, second(us, put(clears(t, queue, us), t, queue)))

def survivors(ts: +List<B.Tile>) -> +List<B.Tile>:
  second(first(ts, Nil{}), Nil{})

# Overlaps go both ways, and tiles at one position overlap.

def cross_comm(+p: Nat, +s: Nat, +q: Nat, +r: Nat) ->
    {Bool.and(Nat.is_lt(p, Nat.add(q, r)), Nat.is_lt(q, Nat.add(p, s))) ==
      Bool.and(Nat.is_lt(q, Nat.add(p, s)), Nat.is_lt(p, Nat.add(q, r))) : Bool}:
  O.and_comm(Nat.is_lt(p, Nat.add(q, r)), Nat.is_lt(q, Nat.add(p, s)))

def overlap_comm(t: B.Tile, u: B.Tile) -> {B.overlap(t, u) == B.overlap(u, t) : Bool}:
  match t:
    case B.Tile{+a, +x, +y, r1, i1, t1, l1}:
      match u:
        case B.Tile{+b, +v, +w, r2, i2, t2, l2}:
          +sx = Bool.and(Nat.is_lt(x, Nat.add(v, B.size(b))), Nat.is_lt(v, Nat.add(x, B.size(a))))
          +sy = Bool.and(Nat.is_lt(y, Nat.add(w, B.size(b))), Nat.is_lt(w, Nat.add(y, B.size(a))))
          %cross_comm(x, B.size(a), v, B.size(b)) : {Bool.and(sx, sy) == Bool.and(_,
            Bool.and(Nat.is_lt(w, Nat.add(y, B.size(a))), Nat.is_lt(y, Nat.add(w, B.size(b))))) : Bool}
          %cross_comm(y, B.size(a), w, B.size(b)) : {Bool.and(sx, sy) == Bool.and(sx, _) : Bool}
          {==}

def flip(+t: B.Tile, +u: B.Tile, e: Yes(Bool.not(B.overlap(t, u)))) -> Yes(Bool.not(B.overlap(u, t))):
  %overlap_comm(t, u) : {Bool.not(_) == True{} : Bool}
  e

def meet(+p: Nat, +q: Nat, +s: Nat, +r: Nat, +e: {p == q : Nat}, ps: Yes(Nat.is_lt(0n, s)),
    pr: Yes(Nat.is_lt(0n, r))) -> Yes(Bool.and(Nat.is_lt(p, Nat.add(q, r)), Nat.is_lt(q, Nat.add(p, s)))):
  %e : {Bool.and(Nat.is_lt(p, Nat.add(_, r)), Nat.is_lt(_, Nat.add(p, s))) == True{} : Bool}
  P.and_i(Nat.is_lt(p, Nat.add(p, r)), Nat.is_lt(p, Nat.add(p, s)), P.add_pos(p, r, pr), P.add_pos(p, s, ps))

def size_pos(b: B.Block) -> Yes(Nat.is_lt(0n, B.size(b))):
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

def place_overlap(t: B.Tile, u: B.Tile, +e: Yes(same_place(t, u))) -> Yes(B.overlap(t, u)):
  match t:
    case B.Tile{+a, +x, +y, r1, i1, t1, l1}:
      match u:
        case B.Tile{+b, +v, +w, r2, i2, t2, l2}:
          P.and_i(Bool.and(Nat.is_lt(x, Nat.add(v, B.size(b))), Nat.is_lt(v, Nat.add(x, B.size(a)))),
            Bool.and(Nat.is_lt(y, Nat.add(w, B.size(b))), Nat.is_lt(w, Nat.add(y, B.size(a)))),
            meet(x, v, B.size(a), B.size(b), A.eq_of_is_eq(x, v, P.and_l(Nat.is_eq(x, v), Nat.is_eq(y, w), e)),
              size_pos(a), size_pos(b)),
            meet(y, w, B.size(a), B.size(b), A.eq_of_is_eq(y, w, P.and_r(Nat.is_eq(x, v), Nat.is_eq(y, w), e)),
              size_pos(a), size_pos(b)))

# Part of a print: some tiles left out, the rest in order. Every way to place
# a print yields a part of it, so these bounds don't depend on built.

def Part(ts: +List<B.Tile>, us: +List<B.Tile>) -> Type:
  match ts:
    case Nil{}:
      {us == Nil{} : +List<B.Tile>}
    case t <> r:
      Part(r, us) | (&vs: +List<B.Tile> -> ({us == t <> vs : +List<B.Tile>} & Part(r, vs)))

def part_put(b: Bool, -t: B.Tile, -ts: +List<B.Tile>, us: +List<B.Tile>,
    p: Part(ts, us)) -> Part(t <> ts, put(b, t, us)):
  match b:
    case False{}:
      Inl{p}
    case True{}:
      Inr{(us, ({==}, p))}

def part_cons(-t: B.Tile, -r: +List<B.Tile>, -ws: +List<B.Tile>, -vs: +List<B.Tile>,
    q: Part(t <> ws, vs), k: @-ys:+List<B.Tile> -> Part(ws, ys) -> Part(r, ys)) ->
    Part(t <> r, vs):
  match q:
    case Inl{y}:
      Inl{k(vs, y)}
    case Inr{(ys, e, y)}:
      Inr{(ys, (e, k(ys, y)))}

def part_trans(ts: +List<B.Tile>, -us: +List<B.Tile>, -vs: +List<B.Tile>, p: Part(ts, us),
    q: Part(us, vs)) -> Part(ts, vs):
  match ts:
    case Nil{}:
      %p : Part(_, vs)
      q
    case t <> +r:
      match p:
        case Inl{x}:
          Inl{part_trans(r, us, vs, x, q)}
        case Inr{(ws, e, x)}:
          part_cons(t, r, ws, vs, (%e : Part(_, vs); q), ys => y => part_trans(r, ws, ys, x, y))

def first_part(ts: +List<B.Tile>, +queue: +List<B.Tile>) -> Part(ts, first(ts, queue)):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      part_put(stays(t, queue, first(us, put(queued(t, queue), t, queue))), t, us,
        first(us, put(queued(t, queue), t, queue)),
        first_part(us, put(queued(t, queue), t, queue)))

def second_part(ts: +List<B.Tile>, +queue: +List<B.Tile>) -> Part(ts, second(ts, queue)):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      part_put(clears(t, queue, us), t, us, second(us, put(clears(t, queue, us), t, queue)),
        second_part(us, put(clears(t, queue, us), t, queue)))

def survivors_part(+ts: +List<B.Tile>) -> Part(ts, survivors(ts)):
  part_trans(ts, first(ts, Nil{}), survivors(ts), first_part(ts, Nil{}),
    second_part(first(ts, Nil{}), Nil{}))

# No overlap among the early survivors

# Every tile of us was accepted by a queue that held t.
def past(us: +List<B.Tile>, +t: B.Tile) -> Bool:
  match us:
    case Nil{}:
      True{}
    case +u <> r:
      Bool.and(lands(u, t), past(r, t))

def all_fit(us: +List<B.Tile>, +queue: +List<B.Tile>) -> Bool:
  match us:
    case Nil{}:
      True{}
    case +u <> r:
      Bool.and(fits(queue, u), all_fit(r, queue))

def fit_old(us: +List<B.Tile>, +t: B.Tile, +queue: +List<B.Tile>,
    +e: Yes(all_fit(us, t <> queue))) -> Yes(all_fit(us, queue)):
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      P.and_i(fits(queue, u), all_fit(r, queue),
        P.and_r(lands(u, t), fits(queue, u),
          P.and_l(fits(t <> queue, u), all_fit(r, t <> queue), e)),
        fit_old(r, t, queue, P.and_r(fits(t <> queue, u), all_fit(r, t <> queue), e)))

def fit_new(us: +List<B.Tile>, +t: B.Tile, +queue: +List<B.Tile>,
    +e: Yes(all_fit(us, t <> queue))) -> Yes(past(us, t)):
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      P.and_i(lands(u, t), past(r, t),
        P.and_l(lands(u, t), fits(queue, u),
          P.and_l(fits(t <> queue, u), all_fit(r, t <> queue), e)),
        fit_new(r, t, queue, P.and_r(fits(t <> queue, u), all_fit(r, t <> queue), e)))

def apart_step(node: Bool, +u: B.Tile, +r: +List<B.Tile>, +t: B.Tile,
    +e: Yes(past(put(Bool.not(node), u, early(r)), t)),
    +n: Yes(Bool.not(Bool.or(Bool.and(Bool.not(node), same_place(u, t)), replaced(r, t)))),
    ih: Yes(past(early(r), t)) -> Yes(Bool.not(replaced(r, t))) -> Yes(B.clear_of(early(r), t))) ->
    Yes(B.clear_of(put(Bool.not(node), u, early(r)), t)):
  match node:
    case True{}:
      ih(e, n)
    case False{}:
      P.and_i(Bool.not(B.overlap(t, u)), B.clear_of(early(r), t),
        flip(u, t, O.beside(Bool.not(B.overlap(u, t)), replaces(u, t), same_place(u, t),
          P.and_l(lands(u, t), past(early(r), t), e),
          O.nor_l(same_place(u, t), replaced(r, t), n))),
        ih(P.and_r(lands(u, t), past(early(r), t), e), O.nor_r(same_place(u, t), replaced(r, t), n)))

def past_apart(us: +List<B.Tile>, +t: B.Tile, +e: Yes(past(early(us), t)),
    +n: Yes(Bool.not(replaced(us, t)))) -> Yes(B.clear_of(early(us), t)):
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      apart_step(is_node(u), u, r, t, e, n, x => y => past_apart(r, t, x, y))

def early_put(b: Bool, +t: B.Tile, -us: +List<B.Tile>) ->
    {early(put(b, t, us)) == put(Bool.and(b, Bool.not(is_node(t))), t, early(us)) :
      +List<B.Tile>}:
  match b:
    case False{}:
      {==}
    case True{}:
      {==}

def First(+us: +List<B.Tile>, +queue: +List<B.Tile>) -> Data:
  Yes(Bool.and(all_fit(us, queue), B.apart(us)))

# node, fit and gone stand for is_node(t), fits(queue, t) and replaced(rest, t).
def first_step(node: Bool, fit: Bool, gone: Bool, +t: B.Tile, +queue: +List<B.Tile>,
    +us: +List<B.Tile>, f: {fits(queue, t) == fit : Bool},
    +ih: First(us, put(Bool.and(Bool.not(node), fit), t, queue)),
    ap: Yes(past(us, t)) -> Yes(Bool.not(gone)) -> Yes(B.clear_of(us, t))) ->
    First(put(Bool.and(Bool.or(node, Bool.and(fit, Bool.not(gone))), Bool.not(node)), t, us),
      queue):
  match node fit gone:
    case True{} _ _:
      ih
    case False{} False{} _:
      ih
    case False{} True{} True{}:
      P.and_i(all_fit(us, queue), B.apart(us),
        fit_old(us, t, queue, P.and_l(all_fit(us, t <> queue), B.apart(us), ih)),
        P.and_r(all_fit(us, t <> queue), B.apart(us), ih))
    case False{} True{} False{}:
      P.and_i(Bool.and(fits(queue, t), all_fit(us, queue)),
        Bool.and(B.clear_of(us, t), B.apart(us)),
        P.and_i(fits(queue, t), all_fit(us, queue), f,
          fit_old(us, t, queue, P.and_l(all_fit(us, t <> queue), B.apart(us), ih))),
        P.and_i(B.clear_of(us, t), B.apart(us),
          ap(fit_new(us, t, queue, P.and_l(all_fit(us, t <> queue), B.apart(us), ih)), {==}),
          P.and_r(all_fit(us, t <> queue), B.apart(us), ih)))

def first_ok(ts: +List<B.Tile>, +queue: +List<B.Tile>) ->
    First(early(first(ts, queue)), queue):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      +rest = first(us, put(queued(t, queue), t, queue))
      %Equal.sym(+List<B.Tile>, early(put(stays(t, queue, rest), t, rest)),
        put(Bool.and(stays(t, queue, rest), Bool.not(is_node(t))), t, early(rest)),
        early_put(stays(t, queue, rest), t, rest)) : First(_, queue)
      first_step(is_node(t), fits(queue, t), replaced(rest, t), t, queue, early(rest), {==},
        first_ok(us, put(queued(t, queue), t, queue)), x => y => past_apart(rest, t, x, y))

# No overlap once the nodes are placed

def all_clear(us: +List<B.Tile>, +queue: +List<B.Tile>) -> Bool:
  match us:
    case Nil{}:
      True{}
    case +u <> r:
      Bool.and(B.clear_of(queue, u), all_clear(r, queue))

def clear_push(us: +List<B.Tile>, +t: B.Tile, +queue: +List<B.Tile>,
    +x: Yes(B.clear_of(us, t)), +e: Yes(all_clear(us, queue))) -> Yes(all_clear(us, t <> queue)):
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      P.and_i(B.clear_of(t <> queue, u), all_clear(r, t <> queue),
        P.and_i(Bool.not(B.overlap(u, t)), B.clear_of(queue, u),
          flip(t, u, P.and_l(Bool.not(B.overlap(t, u)), B.clear_of(r, t), x)),
          P.and_l(B.clear_of(queue, u), all_clear(r, queue), e)),
        clear_push(r, t, queue, P.and_r(Bool.not(B.overlap(t, u)), B.clear_of(r, t), x),
          P.and_r(B.clear_of(queue, u), all_clear(r, queue), e)))

def clear_new(us: +List<B.Tile>, +t: B.Tile, +queue: +List<B.Tile>,
    +e: Yes(all_clear(us, t <> queue))) -> Yes(B.clear_of(us, t)):
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      P.and_i(Bool.not(B.overlap(t, u)), B.clear_of(r, t),
        flip(u, t, P.and_l(Bool.not(B.overlap(u, t)), B.clear_of(queue, u),
          P.and_l(B.clear_of(t <> queue, u), all_clear(r, t <> queue), e))),
        clear_new(r, t, queue, P.and_r(B.clear_of(t <> queue, u), all_clear(r, t <> queue), e)))

def clear_old(us: +List<B.Tile>, +t: B.Tile, +queue: +List<B.Tile>,
    +e: Yes(all_clear(us, t <> queue))) -> Yes(all_clear(us, queue)):
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      P.and_i(B.clear_of(queue, u), all_clear(r, queue),
        P.and_r(Bool.not(B.overlap(u, t)), B.clear_of(queue, u),
          P.and_l(B.clear_of(t <> queue, u), all_clear(r, t <> queue), e)),
        clear_old(r, t, queue, P.and_r(B.clear_of(t <> queue, u), all_clear(r, t <> queue), e)))

def tail_sep(b: Bool, +t: B.Tile, +us: +List<B.Tile>, e: Yes(B.apart(put(b, t, us)))) ->
    Yes(B.apart(us)):
  match b:
    case False{}:
      e
    case True{}:
      P.and_r(B.clear_of(us, t), B.apart(us), e)

def tail_clear(b: Bool, +t: B.Tile, +us: +List<B.Tile>, +queue: +List<B.Tile>,
    e: Yes(all_clear(put(b, t, us), queue))) -> Yes(all_clear(us, queue)):
  match b:
    case False{}:
      e
    case True{}:
      P.and_r(B.clear_of(queue, t), all_clear(us, queue), e)

# A tile that stays clears both the queue and the early tiles after it.
def kept_clear(node: Bool, +t: B.Tile, +us: +List<B.Tile>, +queue: +List<B.Tile>,
    s: Yes(B.apart(put(Bool.not(node), t, us))),
    c: Yes(all_clear(put(Bool.not(node), t, us), queue)),
    k: Yes(Bool.or(Bool.not(node), Bool.and(B.clear_of(queue, t), B.clear_of(us, t))))) ->
    Yes(Bool.and(B.clear_of(queue, t), B.clear_of(us, t))):
  match node:
    case True{}:
      k
    case False{}:
      P.and_i(B.clear_of(queue, t), B.clear_of(us, t),
        P.and_l(B.clear_of(queue, t), all_clear(us, queue), c),
        P.and_l(B.clear_of(us, t), B.apart(us), s))

def next_clear(b: Bool, +t: B.Tile, +us: +List<B.Tile>, +queue: +List<B.Tile>,
    c: Yes(all_clear(us, queue)), k: Yes(b) -> Yes(Bool.and(B.clear_of(queue, t), B.clear_of(us, t)))) ->
    Yes(all_clear(us, put(b, t, queue))):
  match b:
    case False{}:
      c
    case True{}:
      clear_push(us, t, queue, P.and_r(B.clear_of(queue, t), B.clear_of(us, t), k({==})), c)

def Second(+us: +List<B.Tile>, +queue: +List<B.Tile>) -> Data:
  Yes(Bool.and(all_clear(us, queue), B.apart(us)))

def second_step(b: Bool, +t: B.Tile, +us: +List<B.Tile>, +queue: +List<B.Tile>,
    -x: Bool, k: Yes(b) -> Yes(Bool.and(B.clear_of(queue, t), x)),
    +ih: Second(us, put(b, t, queue))) -> Second(put(b, t, us), queue):
  match b:
    case False{}:
      ih
    case True{}:
      P.and_i(Bool.and(B.clear_of(queue, t), all_clear(us, queue)),
        Bool.and(B.clear_of(us, t), B.apart(us)),
        P.and_i(B.clear_of(queue, t), all_clear(us, queue), P.and_l(B.clear_of(queue, t), x, k({==})),
          clear_old(us, t, queue, P.and_l(all_clear(us, t <> queue), B.apart(us), ih))),
        P.and_i(B.clear_of(us, t), B.apart(us),
          clear_new(us, t, queue, P.and_l(all_clear(us, t <> queue), B.apart(us), ih)),
          P.and_r(all_clear(us, t <> queue), B.apart(us), ih)))

def second_ok(ts: +List<B.Tile>, +queue: +List<B.Tile>, +s: Yes(B.apart(early(ts))),
    +c: Yes(all_clear(early(ts), queue))) -> Second(second(ts, queue), queue):
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      second_step(clears(t, queue, us), t, second(us, put(clears(t, queue, us), t, queue)), queue,
        B.clear_of(early(us), t), k => kept_clear(is_node(t), t, early(us), queue, s, c, k),
        second_ok(us, put(clears(t, queue, us), t, queue),
          tail_sep(Bool.not(is_node(t)), t, early(us), s),
          next_clear(clears(t, queue, us), t, early(us), queue,
            tail_clear(Bool.not(is_node(t)), t, early(us), queue, c),
            k => kept_clear(is_node(t), t, early(us), queue, s, c, k))))

def clear_nil(us: +List<B.Tile>) -> Yes(all_clear(us, Nil{})):
  match us:
    case Nil{}:
      {==}
    case u <> r:
      clear_nil(r)

def survivors_separate(+ts: +List<B.Tile>) -> Yes(B.apart(survivors(ts))):
  P.and_r(all_clear(survivors(ts), Nil{}), B.apart(survivors(ts)),
    second_ok(first(ts, Nil{}), Nil{},
      P.and_r(all_fit(early(first(ts, Nil{})), Nil{}), B.apart(early(first(ts, Nil{}))),
        first_ok(ts, Nil{})),
      clear_nil(early(first(ts, Nil{})))))

# A print without overlaps is built as it is.

def apart_fits(queue: +List<B.Tile>, +t: B.Tile, +e: Yes(B.clear_of(queue, t))) ->
    Yes(fits(queue, t)):
  match queue:
    case Nil{}:
      {==}
    case +u <> +us:
      P.and_i(lands(t, u), fits(us, t),
        O.or_l(Bool.not(B.overlap(t, u)), Bool.and(replaces(t, u), same_place(t, u)),
          P.and_l(Bool.not(B.overlap(t, u)), B.clear_of(us, t), e)),
        apart_fits(us, t, P.and_r(Bool.not(B.overlap(t, u)), B.clear_of(us, t), e)))

def apart_unreplaced(us: +List<B.Tile>, +t: B.Tile, +e: Yes(B.clear_of(us, t))) ->
    Yes(Bool.not(replaced(us, t))):
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      O.nor_i(Bool.and(Bool.not(is_node(u)), same_place(u, t)), replaced(r, t),
        P.not_i(Bool.and(Bool.not(is_node(u)), same_place(u, t)), y =>
          P.not_yes(B.overlap(u, t),
            flip(t, u, P.and_l(Bool.not(B.overlap(t, u)), B.clear_of(r, t), e)),
            place_overlap(u, t, P.and_r(Bool.not(is_node(u)), same_place(u, t), y)))),
        apart_unreplaced(r, t, P.and_r(Bool.not(B.overlap(t, u)), B.clear_of(r, t), e)))

def early_apart_step(b: Bool, +u: B.Tile, +us: +List<B.Tile>, +t: B.Tile,
    x: Yes(Bool.not(B.overlap(t, u))), y: Yes(B.clear_of(us, t))) -> Yes(B.clear_of(put(b, u, us), t)):
  match b:
    case False{}:
      y
    case True{}:
      P.and_i(Bool.not(B.overlap(t, u)), B.clear_of(us, t), x, y)

def early_apart(us: +List<B.Tile>, +t: B.Tile, +e: Yes(B.clear_of(us, t))) ->
    Yes(B.clear_of(early(us), t)):
  match us:
    case Nil{}:
      {==}
    case +u <> +r:
      early_apart_step(Bool.not(is_node(u)), u, early(r), t,
        P.and_l(Bool.not(B.overlap(t, u)), B.clear_of(r, t), e),
        early_apart(r, t, P.and_r(Bool.not(B.overlap(t, u)), B.clear_of(r, t), e)))

def put_clear(b: Bool, +t: B.Tile, +us: +List<B.Tile>, +queue: +List<B.Tile>,
    x: Yes(B.clear_of(us, t)), c: Yes(all_clear(us, queue))) -> Yes(all_clear(us, put(b, t, queue))):
  match b:
    case False{}:
      c
    case True{}:
      clear_push(us, t, queue, x, c)

def put_yes(b: Bool, -t: B.Tile, -us: +List<B.Tile>, e: Yes(b)) ->
    {put(b, t, us) == t <> us : +List<B.Tile>}:
  match b:
    case False{}:
      Empty.absurd({us == t <> us : +List<B.Tile>}, A.false_true(e))
    case True{}:
      {==}

def first_same(ts: +List<B.Tile>, +queue: +List<B.Tile>, +s: Yes(B.apart(ts)),
    +c: Yes(all_clear(ts, queue))) -> {first(ts, queue) == ts : +List<B.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      %Equal.sym(+List<B.Tile>, first(us, put(queued(t, queue), t, queue)), us,
        first_same(us, put(queued(t, queue), t, queue), P.and_r(B.clear_of(us, t), B.apart(us), s),
          put_clear(queued(t, queue), t, us, queue, P.and_l(B.clear_of(us, t), B.apart(us), s),
            P.and_r(B.clear_of(queue, t), all_clear(us, queue), c)))) :
        {close(t, queue, _) == t <> us : +List<B.Tile>}
      put_yes(stays(t, queue, us), t, us,
        O.or_r(is_node(t), Bool.and(fits(queue, t), Bool.not(replaced(us, t))),
          P.and_i(fits(queue, t), Bool.not(replaced(us, t)),
            apart_fits(queue, t, P.and_l(B.clear_of(queue, t), all_clear(us, queue), c)),
            apart_unreplaced(us, t, P.and_l(B.clear_of(us, t), B.apart(us), s)))))

def second_same(ts: +List<B.Tile>, +queue: +List<B.Tile>, +s: Yes(B.apart(ts)),
    +c: Yes(all_clear(ts, queue))) -> {second(ts, queue) == ts : +List<B.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case +t <> +us:
      %Equal.sym(+List<B.Tile>, second(us, put(clears(t, queue, us), t, queue)), us,
        second_same(us, put(clears(t, queue, us), t, queue),
          P.and_r(B.clear_of(us, t), B.apart(us), s),
          put_clear(clears(t, queue, us), t, us, queue, P.and_l(B.clear_of(us, t), B.apart(us), s),
            P.and_r(B.clear_of(queue, t), all_clear(us, queue), c)))) :
        {put(clears(t, queue, us), t, _) == t <> us : +List<B.Tile>}
      put_yes(clears(t, queue, us), t, us,
        O.or_r(Bool.not(is_node(t)), Bool.and(B.clear_of(queue, t), B.clear_of(early(us), t)),
          P.and_i(B.clear_of(queue, t), B.clear_of(early(us), t),
            P.and_l(B.clear_of(queue, t), all_clear(us, queue), c),
            early_apart(us, t, P.and_l(B.clear_of(us, t), B.apart(us), s)))))

def survivors_same(+ts: +List<B.Tile>, +s: Yes(B.apart(ts))) ->
    {survivors(ts) == ts : +List<B.Tile>}:
  %Equal.sym(+List<B.Tile>, first(ts, Nil{}), ts, first_same(ts, Nil{}, s, clear_nil(ts))) :
    {second(_, Nil{}) == ts : +List<B.Tile>}
  second_same(ts, Nil{}, s, clear_nil(ts))

# Something is always built.

def put_filled(b: Bool, -t: B.Tile, -us: +List<B.Tile>, f: Yes(filled(us))) ->
    Yes(filled(put(b, t, us))):
  match b:
    case False{}:
      f
    case True{}:
      {==}

def first_filled_step(node: Bool, +t: B.Tile, us: +List<B.Tile>) ->
    Yes(filled(put(Bool.or(node, Bool.not(replaced(us, t))), t, us))):
  match node us:
    case True{} _:
      {==}
    case False{} Nil{}:
      {==}
    case False{} Con{+u, +r}:
      put_filled(Bool.not(replaced(u <> r, t)), t, u <> r, {==})

def first_filled(ts: +List<B.Tile>, f: Yes(filled(ts))) -> Yes(filled(first(ts, Nil{}))):
  match ts:
    case Nil{}:
      f
    case +t <> +us:
      first_filled_step(is_node(t), t, first(us, put(queued(t, Nil{}), t, Nil{})))

def early_filled_step(node: Bool, -t: B.Tile, -us: +List<B.Tile>, -out: +List<B.Tile>,
    x: Bool, f: Yes(filled(put(Bool.not(node), t, us))),
    ih: Yes(filled(us)) -> Yes(filled(out))) ->
    Yes(filled(put(Bool.or(Bool.not(node), x), t, out))):
  match node:
    case True{}:
      put_filled(x, t, out, ih(f))
    case False{}:
      {==}

def early_filled(ts: +List<B.Tile>, +queue: +List<B.Tile>, f: Yes(filled(early(ts)))) ->
    Yes(filled(second(ts, queue))):
  match ts:
    case Nil{}:
      f
    case +t <> +us:
      early_filled_step(is_node(t), t, early(us),
        second(us, put(clears(t, queue, us), t, queue)),
        Bool.and(B.clear_of(queue, t), B.clear_of(early(us), t)), f,
        x => early_filled(us, put(clears(t, queue, us), t, queue), x))

# With nothing queued, a node is skipped only for an early tile, which stays.
def second_filled_step(node: Bool, +t: B.Tile, us: +List<B.Tile>, -out: +List<B.Tile>,
    ih: Yes(filled(us)) -> Yes(filled(out))) ->
    Yes(filled(put(Bool.or(Bool.not(node), B.clear_of(us, t)), t, out))):
  match node us:
    case False{} _:
      {==}
    case True{} Nil{}:
      {==}
    case True{} Con{+u, +r}:
      put_filled(B.clear_of(u <> r, t), t, out, ih({==}))

def second_filled(ts: +List<B.Tile>, f: Yes(filled(ts))) -> Yes(filled(second(ts, Nil{}))):
  match ts:
    case Nil{}:
      f
    case +t <> +us:
      second_filled_step(is_node(t), t, early(us), second(us, put(clears(t, Nil{}, us), t, Nil{})),
        x => early_filled(us, put(clears(t, Nil{}, us), t, Nil{}), x))


# ---- Boxes and cost ----

def join(b: B.Bounds, c: B.Bounds) -> B.Bounds:
  match b:
    case B.Bounds{l, d, r, u}:
      match c:
        case B.Bounds{l2, d2, r2, u2}:
          B.Bounds{Nat.min(l, l2), Nat.min(d, d2), Nat.max(r, r2), Nat.max(u, u2)}

def tile_box(t: B.Tile) -> B.Bounds:
  match t:
    case B.Tile{+b, +x, +y, rot, item, to, links}:
      B.Bounds{x, y, Nat.add(x, B.size(b)), Nat.add(y, B.size(b))}

def four(a: Bool, b: Bool, c: Bool, d: Bool) -> Bool:
  Bool.and(Bool.and(a, b), Bool.and(c, d))

# b lies in c.
def within(b: B.Bounds, c: B.Bounds) -> Bool:
  match b:
    case B.Bounds{l, d, r, u}:
      match c:
        case B.Bounds{l2, d2, r2, u2}:
          four(Nat.is_le(l2, l), Nat.is_le(d2, d), Nat.is_le(r, r2), Nat.is_le(u, u2))

def all_in(ts: +List<B.Tile>, +c: B.Bounds) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      Bool.and(within(tile_box(t), c), all_in(r, c))

def four_i(a: Bool, b: Bool, c: Bool, d: Bool, x: Yes(a), y: Yes(b), z: Yes(c), w: Yes(d)) -> Yes(four(a, b, c, d)):
  match a b c d:
    case True{} True{} True{} True{}:
      {==}
    case False{} _ _ _:
      x
    case True{} False{} _ _:
      y
    case True{} True{} False{} _:
      z
    case True{} True{} True{} False{}:
      w

def four_1(+a: Bool, +b: Bool, +c: Bool, +d: Bool, e: Yes(four(a, b, c, d))) -> Yes(a):
  P.and_l(a, b, P.and_l(Bool.and(a, b), Bool.and(c, d), e))

def four_2(+a: Bool, +b: Bool, +c: Bool, +d: Bool, e: Yes(four(a, b, c, d))) -> Yes(b):
  P.and_r(a, b, P.and_l(Bool.and(a, b), Bool.and(c, d), e))

def four_3(+a: Bool, +b: Bool, +c: Bool, +d: Bool, e: Yes(four(a, b, c, d))) -> Yes(c):
  P.and_l(c, d, P.and_r(Bool.and(a, b), Bool.and(c, d), e))

def four_4(+a: Bool, +b: Bool, +c: Bool, +d: Bool, e: Yes(four(a, b, c, d))) -> Yes(d):
  P.and_r(c, d, P.and_r(Bool.and(a, b), Bool.and(c, d), e))

def pick_least(-m: Nat, -a: Nat, -b: Nat, -d: Nat, c: {m == a : Nat} | {m == b : Nat}, x: Yes(Nat.is_le(d, a)),
  y: Yes(Nat.is_le(d, b))) -> Yes(Nat.is_le(d, m)):
  match c:
    case Inl{e}:
      %Equal.sym(Nat, m, a, e) : {Nat.is_le(d, _) == True{} : Bool}
      x
    case Inr{e}:
      %Equal.sym(Nat, m, b, e) : {Nat.is_le(d, _) == True{} : Bool}
      y

def le_min(-d: Nat, +a: Nat, +b: Nat, x: Yes(Nat.is_le(d, a)), y: Yes(Nat.is_le(d, b))) ->
    Yes(Nat.is_le(d, Nat.min(a, b))):
  pick_least(Nat.min(a, b), a, b, d, P.min_is(a, b), x, y)

def within_refl(b: B.Bounds) -> Yes(within(b, b)):
  match b:
    case B.Bounds{+l, +d, +r, +u}:
      four_i(Nat.is_le(l, l), Nat.is_le(d, d), Nat.is_le(r, r), Nat.is_le(u, u), A.le_refl(l), A.le_refl(d),
        A.le_refl(r), A.le_refl(u))

def within_trans(b: B.Bounds, c: B.Bounds, e: B.Bounds, +x: Yes(within(b, c)), +y: Yes(within(c, e))) ->
    Yes(within(b, e)):
  match b:
    case B.Bounds{+l, +d, +r, +u}:
      match c:
        case B.Bounds{+l2, +d2, +r2, +u2}:
          match e:
            case B.Bounds{+l3, +d3, +r3, +u3}:
              +a1 = Nat.is_le(l2, l)
              +a2 = Nat.is_le(d2, d)
              +a3 = Nat.is_le(r, r2)
              +a4 = Nat.is_le(u, u2)
              +b1 = Nat.is_le(l3, l2)
              +b2 = Nat.is_le(d3, d2)
              +b3 = Nat.is_le(r2, r3)
              +b4 = Nat.is_le(u2, u3)
              four_i(Nat.is_le(l3, l), Nat.is_le(d3, d), Nat.is_le(r, r3), Nat.is_le(u, u3),
                A.le_trans(l3, l2, l, four_1(b1, b2, b3, b4, y), four_1(a1, a2, a3, a4, x)),
                A.le_trans(d3, d2, d, four_2(b1, b2, b3, b4, y), four_2(a1, a2, a3, a4, x)),
                A.le_trans(r, r2, r3, four_3(a1, a2, a3, a4, x), four_3(b1, b2, b3, b4, y)),
                A.le_trans(u, u2, u3, four_4(a1, a2, a3, a4, x), four_4(b1, b2, b3, b4, y)))

def join_l(b: B.Bounds, c: B.Bounds) -> Yes(within(b, join(b, c))):
  match b:
    case B.Bounds{+l, +d, +r, +u}:
      match c:
        case B.Bounds{+l2, +d2, +r2, +u2}:
          four_i(Nat.is_le(Nat.min(l, l2), l), Nat.is_le(Nat.min(d, d2), d), Nat.is_le(r, Nat.max(r, r2)),
            Nat.is_le(u, Nat.max(u, u2)), P.min_le_l(l, l2), P.min_le_l(d, d2), P.max_ge_l(r, r2), P.max_ge_l(u, u2))

def join_r(b: B.Bounds, c: B.Bounds) -> Yes(within(c, join(b, c))):
  match b:
    case B.Bounds{+l, +d, +r, +u}:
      match c:
        case B.Bounds{+l2, +d2, +r2, +u2}:
          four_i(Nat.is_le(Nat.min(l, l2), l2), Nat.is_le(Nat.min(d, d2), d2), Nat.is_le(r2, Nat.max(r, r2)),
            Nat.is_le(u2, Nat.max(u, u2)), P.min_le_r(l, l2), P.min_le_r(d, d2), P.max_ge_r(r, r2), P.max_ge_r(u, u2))

def join_least(b: B.Bounds, c: B.Bounds, e: B.Bounds, +x: Yes(within(b, e)), +y: Yes(within(c, e))) ->
    Yes(within(join(b, c), e)):
  match b:
    case B.Bounds{+l, +d, +r, +u}:
      match c:
        case B.Bounds{+l2, +d2, +r2, +u2}:
          match e:
            case B.Bounds{+l3, +d3, +r3, +u3}:
              +a1 = Nat.is_le(l3, l)
              +a2 = Nat.is_le(d3, d)
              +a3 = Nat.is_le(r, r3)
              +a4 = Nat.is_le(u, u3)
              +b1 = Nat.is_le(l3, l2)
              +b2 = Nat.is_le(d3, d2)
              +b3 = Nat.is_le(r2, r3)
              +b4 = Nat.is_le(u2, u3)
              four_i(Nat.is_le(l3, Nat.min(l, l2)), Nat.is_le(d3, Nat.min(d, d2)), Nat.is_le(Nat.max(r, r2), r3),
                Nat.is_le(Nat.max(u, u2), u3),
                le_min(l3, l, l2, four_1(a1, a2, a3, a4, x), four_1(b1, b2, b3, b4, y)),
                le_min(d3, d, d2, four_2(a1, a2, a3, a4, x), four_2(b1, b2, b3, b4, y)),
                P.max_le(r, r2, r3, four_3(a1, a2, a3, a4, x), four_3(b1, b2, b3, b4, y)),
                P.max_le(u, u2, u3, four_4(a1, a2, a3, a4, x), four_4(b1, b2, b3, b4, y)))

def widen_join(b: B.Bounds, x: Nat, y: Nat, s: Nat) ->
    {B.widen(b, x, y, s) == join(b, B.Bounds{x, y, Nat.add(x, s), Nat.add(y, s)}) : B.Bounds}:
  match b:
    case B.Bounds{l, d, r, u}:
      {==}

def bounds_cons(t: B.Tile, u: B.Tile, r: +List<B.Tile>) ->
    {B.bounds(t <> u <> r) == join(B.bounds(u <> r), tile_box(t)) : B.Bounds}:
  match t:
    case B.Tile{+b, x, y, rot, item, to, links}:
      widen_join(B.bounds(u <> r), x, y, B.size(b))

def bounds_one(t: B.Tile) -> {B.bounds(t <> Nil{}) == tile_box(t) : B.Bounds}:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      {==}

def all_wider(ts: +List<B.Tile>, +c: B.Bounds, +e: B.Bounds, +x: Yes(all_in(ts, c)), +y: Yes(within(c, e))) ->
    Yes(all_in(ts, e)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      P.and_i(within(tile_box(t), e), all_in(r, e),
        within_trans(tile_box(t), c, e, P.and_l(within(tile_box(t), c), all_in(r, c), x), y),
        all_wider(r, c, e, P.and_r(within(tile_box(t), c), all_in(r, c), x), y))

# The box read from the tiles holds them all,
def bounds_hold(ts: +List<B.Tile>) -> Yes(all_in(ts, B.bounds(ts))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, r}:
      match r:
        case Nil{}:
          %Equal.sym(B.Bounds, B.bounds(t <> Nil{}), tile_box(t), bounds_one(t)) :
            {Bool.and(within(tile_box(t), _), True{}) == True{} : Bool}
          P.and_i(within(tile_box(t), tile_box(t)), True{}, within_refl(tile_box(t)), {==})
        case Con{+u, +s}:
          +b = B.bounds(u <> s)
          %Equal.sym(B.Bounds, B.bounds(t <> u <> s), join(b, tile_box(t)), bounds_cons(t, u, s)) :
            {all_in(t <> u <> s, _) == True{} : Bool}
          P.and_i(within(tile_box(t), join(b, tile_box(t))), all_in(u <> s, join(b, tile_box(t))),
            join_r(b, tile_box(t)), all_wider(u <> s, b, join(b, tile_box(t)), bounds_hold(u <> s), join_l(b, tile_box(t))))

# and is the smallest that does.
def bounds_least(ts: +List<B.Tile>, +c: B.Bounds, f: Yes(filled(ts)), +x: Yes(all_in(ts, c))) ->
    Yes(within(B.bounds(ts), c)):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(within(B.Bounds{0n, 0n, 0n, 0n}, c)), A.false_true(f))
    case Con{+t, r}:
      match r:
        case Nil{}:
          %Equal.sym(B.Bounds, B.bounds(t <> Nil{}), tile_box(t), bounds_one(t)) : {within(_, c) == True{} : Bool}
          P.and_l(within(tile_box(t), c), True{}, x)
        case Con{+u, +s}:
          %Equal.sym(B.Bounds, B.bounds(t <> u <> s), join(B.bounds(u <> s), tile_box(t)), bounds_cons(t, u, s)) :
            {within(_, c) == True{} : Bool}
          join_least(B.bounds(u <> s), tile_box(t), c,
            bounds_least(u <> s, c, {==}, P.and_r(within(tile_box(t), c), all_in(u <> s, c), x)),
            P.and_l(within(tile_box(t), c), all_in(u <> s, c), x))

def box_area(b: B.Bounds) -> Nat:
  match b:
    case B.Bounds{left, bottom, right, top}:
      Nat.mul(Nat.sub(right, left), Nat.sub(top, bottom))

# The area of the tiles' own box. The layout's width and height don't count.
def area(l: B.Layout) -> Nat:
  match l:
    case B.Layout{w, h, ts}:
      box_area(B.bounds(ts))

def cost_sum(ts: +List<B.Tile>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(B.cost(B.block_of(t)), cost_sum(r))

def cost(l: B.Layout) -> Nat:
  match l:
    case B.Layout{w, h, ts}:
      cost_sum(ts)

def tiles(l: B.Layout) -> +List<B.Tile>:
  match l:
    case B.Layout{w, h, ts}:
      ts

def area_within(b: B.Bounds, c: B.Bounds, +e: Yes(within(b, c))) -> Yes(Nat.is_le(box_area(b), box_area(c))):
  match b:
    case B.Bounds{+l, +d, +r, +u}:
      match c:
        case B.Bounds{+l2, +d2, +r2, +u2}:
          +a1 = Nat.is_le(l2, l)
          +a2 = Nat.is_le(d2, d)
          +a3 = Nat.is_le(r, r2)
          +a4 = Nat.is_le(u, u2)
          A.mul_le_mul(Nat.sub(r, l), Nat.sub(r2, l2), Nat.sub(u, d), Nat.sub(u2, d2),
            O.sub_mono(l2, l, r, r2, four_1(a1, a2, a3, a4, e), four_3(a1, a2, a3, a4, e)),
            O.sub_mono(d2, d, u, u2, four_2(a1, a2, a3, a4, e), four_4(a1, a2, a3, a4, e)))

# ---- What a tile is, without its rotation, setting and links ----

def bare(t: B.Tile) -> B.Tile:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      B.Tile{b, x, y, Game.East{}, None{}, None{}, Nil{}}

def bares(ts: +List<B.Tile>) -> +List<B.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      bare(t) <> bares(r)

def box_bare(t: B.Tile) -> {tile_box(t) == tile_box(bare(t)) : B.Bounds}:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      {==}

def block_bare(t: B.Tile) -> {B.block_of(t) == B.block_of(bare(t)) : B.Block}:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      {==}

def overlap_bare(t: B.Tile, u: B.Tile) -> {B.overlap(t, u) == B.overlap(bare(t), bare(u)) : Bool}:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      match u:
        case B.Tile{b2, x2, y2, rot2, item2, to2, links2}:
          {==}

def clear_bare(ts: +List<B.Tile>, +t: B.Tile) -> {B.clear_of(ts, t) == B.clear_of(bares(ts), bare(t)) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{+u, +r}:
      %overlap_bare(t, u) : {B.clear_of(u <> r, t) == Bool.and(Bool.not(_), B.clear_of(bares(r), bare(t))) : Bool}
      %clear_bare(r, t) : {B.clear_of(u <> r, t) == Bool.and(Bool.not(B.overlap(t, u)), _) : Bool}
      {==}

def apart_bare(ts: +List<B.Tile>) -> {B.apart(ts) == B.apart(bares(ts)) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %clear_bare(r, t) : {B.apart(t <> r) == Bool.and(_, B.apart(bares(r))) : Bool}
      %apart_bare(r) : {B.apart(t <> r) == Bool.and(B.clear_of(r, t), _) : Bool}
      {==}

def bounds_bare(ts: +List<B.Tile>) -> {B.bounds(ts) == B.bounds(bares(ts)) : B.Bounds}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, r}:
      match r:
        case Nil{}:
          %Equal.sym(B.Bounds, B.bounds(t <> Nil{}), tile_box(t), bounds_one(t)) :
            {_ == B.bounds(bare(t) <> Nil{}) : B.Bounds}
          %Equal.sym(B.Bounds, B.bounds(bare(t) <> Nil{}), tile_box(bare(t)), bounds_one(bare(t))) :
            {tile_box(t) == _ : B.Bounds}
          box_bare(t)
        case Con{+u, +s}:
          %Equal.sym(B.Bounds, B.bounds(t <> u <> s), join(B.bounds(u <> s), tile_box(t)), bounds_cons(t, u, s)) :
            {_ == B.bounds(bare(t) <> bare(u) <> bares(s)) : B.Bounds}
          %Equal.sym(B.Bounds, B.bounds(bare(t) <> bare(u) <> bares(s)),
            join(B.bounds(bare(u) <> bares(s)), tile_box(bare(t))), bounds_cons(bare(t), bare(u), bares(s))) :
            {join(B.bounds(u <> s), tile_box(t)) == _ : B.Bounds}
          %box_bare(t) : {join(B.bounds(u <> s), tile_box(t)) == join(B.bounds(bare(u) <> bares(s)), _) : B.Bounds}
          %bounds_bare(u <> s) : {join(B.bounds(u <> s), tile_box(t)) == join(_, tile_box(t)) : B.Bounds}
          {==}

def cost_bare(ts: +List<B.Tile>) -> {cost_sum(ts) == cost_sum(bares(ts)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %block_bare(t) : {cost_sum(t <> r) == Nat.add(B.cost(_), cost_sum(bares(r))) : Nat}
      %cost_bare(r) : {cost_sum(t <> r) == Nat.add(B.cost(B.block_of(t)), _) : Nat}
      {==}

# ---- A choice of a file's tiles is no larger and costs no more ----

def part_in(ts: +List<B.Tile>, -us: +List<B.Tile>, +c: B.Bounds, p: Part(ts, us), +f: Yes(all_in(ts, c))) ->
    Yes(all_in(us, c)):
  match ts:
    case Nil{}:
      %Equal.sym(+List<B.Tile>, us, Nil{}, p) : {all_in(_, c) == True{} : Bool}
      {==}
    case Con{+t, +r}:
      match p:
        case Inl{q}:
          part_in(r, us, c, q, P.and_r(within(tile_box(t), c), all_in(r, c), f))
        case Inr{(vs, e, q)}:
          %Equal.sym(+List<B.Tile>, us, t <> vs, e) : {all_in(_, c) == True{} : Bool}
          P.and_i(within(tile_box(t), c), all_in(vs, c), P.and_l(within(tile_box(t), c), all_in(r, c), f),
            part_in(r, vs, c, q, P.and_r(within(tile_box(t), c), all_in(r, c), f)))

def part_cost(ts: +List<B.Tile>, +us: +List<B.Tile>, p: Part(ts, us)) -> Yes(Nat.is_le(cost_sum(us), cost_sum(ts))):
  match ts:
    case Nil{}:
      %Equal.sym(+List<B.Tile>, us, Nil{}, p) : {Nat.is_le(cost_sum(_), 0n) == True{} : Bool}
      {==}
    case Con{+t, +r}:
      match p:
        case Inl{q}:
          A.le_trans(cost_sum(us), cost_sum(r), cost_sum(t <> r), part_cost(r, us, q),
            A.le_add_l(B.cost(B.block_of(t)), cost_sum(r)))
        case Inr{(+vs, e, q)}:
          %Equal.sym(+List<B.Tile>, us, t <> vs, e) : {Nat.is_le(cost_sum(_), cost_sum(t <> r)) == True{} : Bool}
          A.add_le_add_l(B.cost(B.block_of(t)), cost_sum(vs), cost_sum(r), part_cost(r, vs, q))

def part_box(+ts: +List<B.Tile>, +us: +List<B.Tile>, p: Part(ts, us), f: Yes(filled(us))) ->
    Yes(within(B.bounds(us), B.bounds(ts))):
  bounds_least(us, B.bounds(ts), f, part_in(ts, us, B.bounds(ts), p, bounds_hold(ts)))

def part_area(+ts: +List<B.Tile>, us: +List<B.Tile>, p: Part(ts, us)) ->
    Yes(Nat.is_le(box_area(B.bounds(us)), box_area(B.bounds(ts)))):
  match us:
    case Nil{}:
      A.zero_le(box_area(B.bounds(ts)))
    case Con{+u, +r}:
      area_within(B.bounds(u <> r), B.bounds(ts), part_box(ts, u <> r, p, {==}))

# us holds some of the file's tiles, in order, with any rotations, settings and
# links. However a player's game picks and links them, these two hold: on a
# phone, with nodes linked by hand, or half built.
def Drawn(+ts: +List<B.Tile>, +us: +List<B.Tile>) -> Type:
  Part(bares(ts), bares(us))

def drawn_area(+ts: +List<B.Tile>, +us: +List<B.Tile>, p: Drawn(ts, us)) ->
    Yes(Nat.is_le(box_area(B.bounds(us)), box_area(B.bounds(ts)))):
  %Equal.sym(B.Bounds, B.bounds(us), B.bounds(bares(us)), bounds_bare(us)) :
    {Nat.is_le(box_area(_), box_area(B.bounds(ts))) == True{} : Bool}
  %Equal.sym(B.Bounds, B.bounds(ts), B.bounds(bares(ts)), bounds_bare(ts)) :
    {Nat.is_le(box_area(B.bounds(bares(us))), box_area(_)) == True{} : Bool}
  part_area(bares(ts), bares(us), p)

def drawn_cost(+ts: +List<B.Tile>, +us: +List<B.Tile>, p: Drawn(ts, us)) ->
    Yes(Nat.is_le(cost_sum(us), cost_sum(ts))):
  %Equal.sym(Nat, cost_sum(us), cost_sum(bares(us)), cost_bare(us)) :
    {Nat.is_le(_, cost_sum(ts)) == True{} : Bool}
  %Equal.sym(Nat, cost_sum(ts), cost_sum(bares(ts)), cost_bare(ts)) :
    {Nat.is_le(cost_sum(bares(us)), _) == True{} : Bool}
  part_cost(bares(ts), bares(us), p)

def part_bare(ts: +List<B.Tile>, -us: +List<B.Tile>, p: Part(ts, us)) -> Part(bares(ts), bares(us)):
  match ts:
    case Nil{}:
      %Equal.sym(+List<B.Tile>, us, Nil{}, p) : {bares(_) == Nil{} : +List<B.Tile>}
      {==}
    case Con{t, +r}:
      match p:
        case Inl{q}:
          Inl{part_bare(r, us, q)}
        case Inr{(vs, e, q)}:
          %Equal.sym(+List<B.Tile>, us, t <> vs, e) : Part(bare(t) <> bares(r), bares(_))
          Inr{(bares(vs), ({==}, part_bare(r, vs, q)))}


# ---- Rotations and links of what gets built ----

# BuildPlan drops the rotation of a block that doesn't rotate: it starts at
# East, the value a file holds for it when the game wrote the file.
def face(b: B.Block, rot: Game.Rot) -> Game.Rot:
  match b:
    case B.Conveyor{}:
      rot
    case B.Titanium{}:
      rot
    case B.Armored{}:
      rot
    case B.Plastanium{}:
      rot
    case o:
      Game.East{}

def span_or(yes: Bool, t: B.Tile, rest: Unit -> Maybe<&2, B.Tile>) -> Maybe<&2, B.Tile>:
  match yes:
    case True{}:
      Some{t}
    case False{}:
      rest(Unit{})

# The next bridge of the same kind to be built.
def next_span(+b: B.Block, ts: +List<B.Tile>) -> Maybe<&2, B.Tile>:
  match ts:
    case Nil{}:
      None{}
    case Con{+t, r}:
      span_or(B.same_span(b, B.block_of(t)), t, u => next_span(b, r))

# ItemBridge.playerPlaced: a bridge just built is linked from the bridge of its
# kind built before it, if that one has no link, is in line and in range but
# not next to it, and isn't what the new one links to. The game stores a bridge
# without a link as a link to nowhere, not as none, so this happens only to
# files that hold no link at all for it.
def hooks(b: B.Block, +x: Nat, +y: Nat, u: B.Tile) -> Bool:
  match u:
    case B.Tile{k, +ux, +uy, rot, item, to, links}:
      Bool.and(Bool.or(Nat.is_eq(x, ux), Nat.is_eq(y, uy)),
        Bool.and(Nat.is_le(Nat.add(B.dist(x, ux), B.dist(y, uy)), B.reach(b)),
          Bool.and(Nat.is_lt(1n, Nat.add(B.dist(x, ux), B.dist(y, uy))), Bool.not(B.points_at(to, x, y)))))

def spot_of(t: B.Tile) -> Game.Link:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      Game.Link{x, y}

def hook(yes: Bool, u: B.Tile) -> Maybe<&2, Game.Link>:
  match yes:
    case True{}:
      Some{spot_of(u)}
    case False{}:
      None{}

def aim(to: Maybe<&2, Game.Link>, +b: B.Block, +x: Nat, +y: Nat, next: Maybe<&2, B.Tile>) -> Maybe<&2, Game.Link>:
  match to:
    case Some{k}:
      Some{k}
    case None{}:
      match next:
        case None{}:
          None{}
        case Some{+u}:
          hook(hooks(b, x, y, u), u)

# Whether a building stands there. A tile that was skipped or replaced doesn't.
def covered(ts: +List<B.Tile>, +x: Nat, +y: Nat) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case Con{t, r}:
      Bool.or(B.covers(t, x, y), covered(r, x, y))

def lands_on(+ks: +List<B.Tile>, k: Game.Link) -> Bool:
  match k:
    case Game.Link{x, y}:
      covered(ks, x, y)

def keep_link(yes: Bool, k: Game.Link, r: +List<Game.Link>) -> +List<Game.Link>:
  match yes:
    case True{}:
      k <> r
    case False{}:
      r

# A node skips a link to nothing, and a bridge or driver whose link leads to
# nothing works as one without a link.
def cut_links(links: +List<Game.Link>, +ks: +List<B.Tile>) -> +List<Game.Link>:
  match links:
    case Nil{}:
      Nil{}
    case Con{+k, r}:
      keep_link(lands_on(ks, k), k, cut_links(r, ks))

def keep_to(yes: Bool, k: Game.Link) -> Maybe<&2, Game.Link>:
  match yes:
    case True{}:
      Some{k}
    case False{}:
      None{}

def cut_to(to: Maybe<&2, Game.Link>, +ks: +List<B.Tile>) -> Maybe<&2, Game.Link>:
  match to:
    case None{}:
      None{}
    case Some{+k}:
      keep_to(lands_on(ks, k), k)

def finish(t: B.Tile, +r: +List<B.Tile>, +ks: +List<B.Tile>) -> B.Tile:
  match t:
    case B.Tile{+b, +x, +y, rot, item, to, links}:
      B.Tile{b, x, y, face(b, rot), item, cut_to(aim(to, b, x, y, next_span(b, r)), ks), cut_links(links, ks)}

def settle(ts: +List<B.Tile>, +ks: +List<B.Tile>) -> +List<B.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, +r}:
      finish(t, r, ks) <> settle(r, ks)

def settled(+ks: +List<B.Tile>) -> +List<B.Tile>:
  settle(ks, ks)

# What a player gets from a file, in the file's order.
def built(l: B.Layout) -> B.Layout:
  match l:
    case B.Layout{w, h, ts}:
      B.Layout{w, h, settled(survivors(ts))}

# Settling moves nothing

def finish_bare(t: B.Tile, +r: +List<B.Tile>, +ks: +List<B.Tile>) -> {bare(finish(t, r, ks)) == bare(t) : B.Tile}:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      {==}

def settle_bare(ts: +List<B.Tile>, +ks: +List<B.Tile>) -> {bares(settle(ts, ks)) == bares(ts) : +List<B.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %Equal.sym(B.Tile, bare(finish(t, r, ks)), bare(t), finish_bare(t, r, ks)) :
        {_ <> bares(settle(r, ks)) == bare(t) <> bares(r) : +List<B.Tile>}
      %Equal.sym(+List<B.Tile>, bares(settle(r, ks)), bares(r), settle_bare(r, ks)) :
        {bare(t) <> _ == bare(t) <> bares(r) : +List<B.Tile>}
      {==}

def tiles_built(l: B.Layout) -> {tiles(built(l)) == settled(survivors(tiles(l))) : +List<B.Tile>}:
  match l:
    case B.Layout{w, h, ts}:
      {==}

def built_bare(+l: B.Layout) -> {bares(tiles(built(l))) == bares(survivors(tiles(l))) : +List<B.Tile>}:
  %Equal.sym(+List<B.Tile>, tiles(built(l)), settled(survivors(tiles(l))), tiles_built(l)) :
    {bares(_) == bares(survivors(tiles(l))) : +List<B.Tile>}
  settle_bare(survivors(tiles(l)), survivors(tiles(l)))

def built_drawn(+l: B.Layout) -> Drawn(tiles(l), tiles(built(l))):
  %Equal.sym(+List<B.Tile>, bares(tiles(built(l))), bares(survivors(tiles(l))), built_bare(l)) :
    Part(bares(tiles(l)), _)
  part_bare(tiles(l), survivors(tiles(l)), survivors_part(tiles(l)))

# What a player gets never overlaps.
law built_apart:
  for +l: B.Layout
  Yes(B.apart(tiles(built(l))))

def built_apart(l):
  %Equal.sym(Bool, B.apart(tiles(built(l))), B.apart(bares(tiles(built(l)))), apart_bare(tiles(built(l)))) :
    {_ == True{} : Bool}
  %Equal.sym(+List<B.Tile>, bares(tiles(built(l))), bares(survivors(tiles(l))), built_bare(l)) :
    {B.apart(_) == True{} : Bool}
  %apart_bare(survivors(tiles(l))) : {_ == True{} : Bool}
  survivors_separate(tiles(l))

def area_of(l: B.Layout) -> {area(l) == box_area(B.bounds(tiles(l))) : Nat}:
  match l:
    case B.Layout{w, h, ts}:
      {==}

def cost_of(l: B.Layout) -> {cost(l) == cost_sum(tiles(l)) : Nat}:
  match l:
    case B.Layout{w, h, ts}:
      {==}

# Its own box has no more area than the box of the file's tiles,
law built_area:
  for +l: B.Layout
  Yes(Nat.is_le(area(built(l)), area(l)))

def built_area(l):
  %Equal.sym(Nat, area(built(l)), box_area(B.bounds(tiles(built(l)))), area_of(built(l))) :
    {Nat.is_le(_, area(l)) == True{} : Bool}
  %Equal.sym(Nat, area(l), box_area(B.bounds(tiles(l))), area_of(l)) :
    {Nat.is_le(box_area(B.bounds(tiles(built(l)))), _) == True{} : Bool}
  drawn_area(tiles(l), tiles(built(l)), built_drawn(l))

# and it costs no more.
law built_cost:
  for +l: B.Layout
  Yes(Nat.is_le(cost(built(l)), cost(l)))

def built_cost(l):
  %Equal.sym(Nat, cost(built(l)), cost_sum(tiles(built(l))), cost_of(built(l))) :
    {Nat.is_le(_, cost(l)) == True{} : Bool}
  %Equal.sym(Nat, cost(l), cost_sum(tiles(l)), cost_of(l)) :
    {Nat.is_le(cost_sum(tiles(built(l))), _) == True{} : Bool}
  drawn_cost(tiles(l), tiles(built(l)), built_drawn(l))

def filled_bare(ts: +List<B.Tile>) -> {filled(ts) == filled(bares(ts)) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{t, r}:
      {==}

# Something is always built,
law built_filled:
  for +l: B.Layout
  for f: Yes(filled(tiles(l)))
  Yes(filled(tiles(built(l))))

def built_filled(l, f):
  %Equal.sym(Bool, filled(tiles(built(l))), filled(bares(tiles(built(l)))), filled_bare(tiles(built(l)))) :
    {_ == True{} : Bool}
  %Equal.sym(+List<B.Tile>, bares(tiles(built(l))), bares(survivors(tiles(l))), built_bare(l)) :
    {filled(_) == True{} : Bool}
  %filled_bare(survivors(tiles(l))) : {_ == True{} : Bool}
  second_filled(first(tiles(l), Nil{}), first_filled(tiles(l), f))

# inside the box of the file's tiles.
law built_within:
  for +l: B.Layout
  for f: Yes(filled(tiles(l)))
  Yes(within(B.bounds(tiles(built(l))), B.bounds(tiles(l))))

def built_within(l, f):
  +us = tiles(built(l))
  %Equal.sym(B.Bounds, B.bounds(us), B.bounds(bares(us)), bounds_bare(us)) :
    {within(_, B.bounds(tiles(l))) == True{} : Bool}
  %Equal.sym(B.Bounds, B.bounds(tiles(l)), B.bounds(bares(tiles(l))), bounds_bare(tiles(l))) :
    {within(B.bounds(bares(us)), _) == True{} : Bool}
  part_box(bares(tiles(l)), bares(us), built_drawn(l), %filled_bare(us) : {_ == True{} : Bool}
    built_filled(l, f))

# ---- A clean file is built as it is ----

def all_land(links: +List<Game.Link>, +ks: +List<B.Tile>) -> Bool:
  match links:
    case Nil{}:
      True{}
    case Con{k, r}:
      Bool.and(lands_on(ks, k), all_land(r, ks))

def to_lands(to: Maybe<&2, Game.Link>, +ks: +List<B.Tile>) -> Bool:
  match to:
    case None{}:
      True{}
    case Some{k}:
      lands_on(ks, k)

# Every link of the tile leads to a building.
def linked(t: B.Tile, +ks: +List<B.Tile>) -> Bool:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      Bool.and(to_lands(to, ks), all_land(links, ks))

def all_linked(ts: +List<B.Tile>, +ks: +List<B.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      Bool.and(linked(t, ks), all_linked(r, ks))

# No bridge gets linked by the way it is built.
def stays_open(to: Maybe<&2, Game.Link>, b: B.Block, +x: Nat, +y: Nat, next: Maybe<&2, B.Tile>) -> Bool:
  match to:
    case Some{k}:
      True{}
    case None{}:
      match next:
        case None{}:
          True{}
        case Some{u}:
          Bool.not(hooks(b, x, y, u))

# It has the rotation it is built with, and doesn't get linked.
def steady(t: B.Tile, +r: +List<B.Tile>) -> Bool:
  match t:
    case B.Tile{+b, x, y, +rot, item, to, links}:
      Bool.and(Ports.same_rot(face(b, rot), rot), stays_open(to, b, x, y, next_span(b, r)))

def all_steady(ts: +List<B.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, +r}:
      Bool.and(steady(t, r), all_steady(r))

# No overlap, links that lead somewhere, rotations only where they mean
# something, and no bridge that waits for a link.
def clean(l: B.Layout) -> Bool:
  match l:
    case B.Layout{w, h, +ts}:
      Bool.and(B.apart(ts), Bool.and(all_linked(ts, ts), all_steady(ts)))

def rot_eq(a: Game.Rot, b: Game.Rot, e: Yes(Ports.same_rot(a, b))) -> {a == b : Game.Rot}:
  match a b:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      Empty.absurd({Game.East{} == Game.North{} : Game.Rot}, A.false_true(e))
    case Game.East{} Game.West{}:
      Empty.absurd({Game.East{} == Game.West{} : Game.Rot}, A.false_true(e))
    case Game.East{} Game.South{}:
      Empty.absurd({Game.East{} == Game.South{} : Game.Rot}, A.false_true(e))
    case Game.North{} Game.East{}:
      Empty.absurd({Game.North{} == Game.East{} : Game.Rot}, A.false_true(e))
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      Empty.absurd({Game.North{} == Game.West{} : Game.Rot}, A.false_true(e))
    case Game.North{} Game.South{}:
      Empty.absurd({Game.North{} == Game.South{} : Game.Rot}, A.false_true(e))
    case Game.West{} Game.East{}:
      Empty.absurd({Game.West{} == Game.East{} : Game.Rot}, A.false_true(e))
    case Game.West{} Game.North{}:
      Empty.absurd({Game.West{} == Game.North{} : Game.Rot}, A.false_true(e))
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      Empty.absurd({Game.West{} == Game.South{} : Game.Rot}, A.false_true(e))
    case Game.South{} Game.East{}:
      Empty.absurd({Game.South{} == Game.East{} : Game.Rot}, A.false_true(e))
    case Game.South{} Game.North{}:
      Empty.absurd({Game.South{} == Game.North{} : Game.Rot}, A.false_true(e))
    case Game.South{} Game.West{}:
      Empty.absurd({Game.South{} == Game.West{} : Game.Rot}, A.false_true(e))
    case Game.South{} Game.South{}:
      {==}

def no_hook(yes: Bool, u: B.Tile, e: Yes(Bool.not(yes))) -> {hook(yes, u) == None{} : Maybe<&2, Game.Link>}:
  match yes:
    case True{}:
      Empty.absurd({hook(True{}, u) == None{} : Maybe<&2, Game.Link>}, A.false_true(e))
    case False{}:
      {==}

def aim_same(to: Maybe<&2, Game.Link>, b: B.Block, +x: Nat, +y: Nat, next: Maybe<&2, B.Tile>,
  e: Yes(stays_open(to, b, x, y, next))) -> {aim(to, b, x, y, next) == to : Maybe<&2, Game.Link>}:
  match to:
    case Some{k}:
      {==}
    case None{}:
      match next:
        case None{}:
          {==}
        case Some{+u}:
          no_hook(hooks(b, x, y, u), u, e)

def keep_to_same(yes: Bool, k: Game.Link, e: Yes(yes)) -> {keep_to(yes, k) == Some{k} : Maybe<&2, Game.Link>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({keep_to(False{}, k) == Some{k} : Maybe<&2, Game.Link>}, A.false_true(e))

def keep_link_same(yes: Bool, k: Game.Link, r: +List<Game.Link>, e: Yes(yes)) ->
    {keep_link(yes, k, r) == k <> r : +List<Game.Link>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({keep_link(False{}, k, r) == k <> r : +List<Game.Link>}, A.false_true(e))

def cut_to_same(to: Maybe<&2, Game.Link>, +ks: +List<B.Tile>, e: Yes(to_lands(to, ks))) ->
    {cut_to(to, ks) == to : Maybe<&2, Game.Link>}:
  match to:
    case None{}:
      {==}
    case Some{+k}:
      keep_to_same(lands_on(ks, k), k, e)

def cut_links_same(links: +List<Game.Link>, +ks: +List<B.Tile>, +e: Yes(all_land(links, ks))) ->
    {cut_links(links, ks) == links : +List<Game.Link>}:
  match links:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      %Equal.sym(+List<Game.Link>, cut_links(r, ks), r, cut_links_same(r, ks, P.and_r(lands_on(ks, k), all_land(r, ks),
        e))) : {keep_link(lands_on(ks, k), k, _) == k <> r : +List<Game.Link>}
      keep_link_same(lands_on(ks, k), k, r, P.and_l(lands_on(ks, k), all_land(r, ks), e))

def finish_same(t: B.Tile, +r: +List<B.Tile>, +ks: +List<B.Tile>, +x: Yes(linked(t, ks)), +y: Yes(steady(t, r))) ->
    {finish(t, r, ks) == t : B.Tile}:
  match t:
    case B.Tile{+b, +px, +py, +rot, +item, +to, +links}:
      +t = {B.Tile{b, px, py, rot, item, to, links} : B.Tile}
      +open = stays_open(to, b, px, py, next_span(b, r))
      %Equal.sym(Maybe<&2, Game.Link>, aim(to, b, px, py, next_span(b, r)), to,
        aim_same(to, b, px, py, next_span(b, r), P.and_r(Ports.same_rot(face(b, rot), rot), open, y))) :
        {B.Tile{b, px, py, face(b, rot), item, cut_to(_, ks), cut_links(links, ks)} == t : B.Tile}
      %Equal.sym(Maybe<&2, Game.Link>, cut_to(to, ks), to, cut_to_same(to, ks,
        P.and_l(to_lands(to, ks), all_land(links, ks), x))) :
        {B.Tile{b, px, py, face(b, rot), item, _, cut_links(links, ks)} == t : B.Tile}
      %Equal.sym(+List<Game.Link>, cut_links(links, ks), links, cut_links_same(links, ks,
        P.and_r(to_lands(to, ks), all_land(links, ks), x))) :
        {B.Tile{b, px, py, face(b, rot), item, to, _} == t : B.Tile}
      %Equal.sym(Game.Rot, face(b, rot), rot, rot_eq(face(b, rot), rot, P.and_l(Ports.same_rot(face(b, rot), rot), open,
        y))) : {B.Tile{b, px, py, _, item, to, links} == t : B.Tile}
      {==}

def settle_same(ts: +List<B.Tile>, +ks: +List<B.Tile>, +x: Yes(all_linked(ts, ks)), +y: Yes(all_steady(ts))) ->
    {settle(ts, ks) == ts : +List<B.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %Equal.sym(B.Tile, finish(t, r, ks), t, finish_same(t, r, ks, P.and_l(linked(t, ks), all_linked(r, ks), x),
        P.and_l(steady(t, r), all_steady(r), y))) : {_ <> settle(r, ks) == t <> r : +List<B.Tile>}
      %Equal.sym(+List<B.Tile>, settle(r, ks), r, settle_same(r, ks, P.and_r(linked(t, ks), all_linked(r, ks), x),
        P.and_r(steady(t, r), all_steady(r), y))) : {t <> _ == t <> r : +List<B.Tile>}
      {==}

law built_same:
  for l: B.Layout
  for +c: Yes(clean(l))
  {built(l) == l : B.Layout}

def built_same(l, c):
  match l:
    case B.Layout{w, h, +ts}:
      +ap = B.apart(ts)
      +li = all_linked(ts, ts)
      %Equal.sym(+List<B.Tile>, survivors(ts), ts, survivors_same(ts, P.and_l(ap, Bool.and(li, all_steady(ts)), c))) :
        {B.Layout{w, h, settled(_)} == B.Layout{w, h, ts} : B.Layout}
      %Equal.sym(+List<B.Tile>, settled(ts), ts, settle_same(ts, ts,
        P.and_l(li, all_steady(ts), P.and_r(ap, Bool.and(li, all_steady(ts)), c)),
        P.and_r(li, all_steady(ts), P.and_r(ap, Bool.and(li, all_steady(ts)), c)))) :
        {B.Layout{w, h, _} == B.Layout{w, h, ts} : B.Layout}
      {==}

# ---- Every link in what gets built leads to a building ----

def covers_bare(t: B.Tile, +x: Nat, +y: Nat) -> {B.covers(t, x, y) == B.covers(bare(t), x, y) : Bool}:
  match t:
    case B.Tile{b, tx, ty, rot, item, to, links}:
      {==}

def covered_bare(ts: +List<B.Tile>, +x: Nat, +y: Nat) -> {covered(ts, x, y) == covered(bares(ts), x, y) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %covers_bare(t, x, y) : {covered(t <> r, x, y) == Bool.or(_, covered(bares(r), x, y)) : Bool}
      %covered_bare(r, x, y) : {covered(t <> r, x, y) == Bool.or(B.covers(t, x, y), _) : Bool}
      {==}

def lands_same(k: Game.Link, +ks: +List<B.Tile>, +us: +List<B.Tile>, e: {bares(us) == bares(ks) : +List<B.Tile>}) ->
    {lands_on(us, k) == lands_on(ks, k) : Bool}:
  match k:
    case Game.Link{+x, +y}:
      %Equal.sym(Bool, covered(us, x, y), covered(bares(us), x, y), covered_bare(us, x, y)) :
        {_ == covered(ks, x, y) : Bool}
      %Equal.sym(Bool, covered(ks, x, y), covered(bares(ks), x, y), covered_bare(ks, x, y)) :
        {covered(bares(us), x, y) == _ : Bool}
      %Equal.sym(+List<B.Tile>, bares(us), bares(ks), e) : {covered(_, x, y) == covered(bares(ks), x, y) : Bool}
      {==}

def keep_to_lands(+yes: Bool, +k: Game.Link, +us: +List<B.Tile>, e: {lands_on(us, k) == yes : Bool}) ->
    Yes(to_lands(keep_to(yes, k), us)):
  match yes:
    case True{}:
      e
    case False{}:
      {==}

def cut_to_lands(to: Maybe<&2, Game.Link>, +ks: +List<B.Tile>, +us: +List<B.Tile>,
  +e: {bares(us) == bares(ks) : +List<B.Tile>}) -> Yes(to_lands(cut_to(to, ks), us)):
  match to:
    case None{}:
      {==}
    case Some{+k}:
      keep_to_lands(lands_on(ks, k), k, us, lands_same(k, ks, us, e))

def keep_link_lands(yes: Bool, +k: Game.Link, +r: +List<Game.Link>, +us: +List<B.Tile>,
  e: {lands_on(us, k) == yes : Bool}, x: Yes(all_land(r, us))) -> Yes(all_land(keep_link(yes, k, r), us)):
  match yes:
    case True{}:
      P.and_i(lands_on(us, k), all_land(r, us), e, x)
    case False{}:
      x

def cut_links_land(links: +List<Game.Link>, +ks: +List<B.Tile>, +us: +List<B.Tile>,
  +e: {bares(us) == bares(ks) : +List<B.Tile>}) -> Yes(all_land(cut_links(links, ks), us)):
  match links:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      keep_link_lands(lands_on(ks, k), k, cut_links(r, ks), us, lands_same(k, ks, us, e), cut_links_land(r, ks, us, e))

def finish_linked(t: B.Tile, +r: +List<B.Tile>, +ks: +List<B.Tile>, +us: +List<B.Tile>,
  +e: {bares(us) == bares(ks) : +List<B.Tile>}) -> Yes(linked(finish(t, r, ks), us)):
  match t:
    case B.Tile{+b, +x, +y, rot, item, +to, +links}:
      P.and_i(to_lands(cut_to(aim(to, b, x, y, next_span(b, r)), ks), us), all_land(cut_links(links, ks), us),
        cut_to_lands(aim(to, b, x, y, next_span(b, r)), ks, us, e), cut_links_land(links, ks, us, e))

def settle_linked(ts: +List<B.Tile>, +ks: +List<B.Tile>, +us: +List<B.Tile>,
  +e: {bares(us) == bares(ks) : +List<B.Tile>}) -> Yes(all_linked(settle(ts, ks), us)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      P.and_i(linked(finish(t, r, ks), us), all_linked(settle(r, ks), us), finish_linked(t, r, ks, us, e),
        settle_linked(r, ks, us, e))

law built_linked:
  for +l: B.Layout
  Yes(all_linked(tiles(built(l)), tiles(built(l))))

def built_linked(l):
  +ks = survivors(tiles(l))
  %Equal.sym(+List<B.Tile>, tiles(built(l)), settled(ks), tiles_built(l)) : {all_linked(_, _) == True{} : Bool}
  settle_linked(ks, ks, settled(ks), settle_bare(ks, ks))


# ---- Area and cost of a moved design ----

def bounds_up(ts: +List<B.Tile>, +bx: Bool, +by: Bool, f: Yes(filled(ts))) ->
    {up_bounds(B.bounds(ts), bx, by) == B.bounds(up_tiles(ts, bx, by)) : B.Bounds}:
  match ts:
    case Nil{}:
      Empty.absurd({up_bounds(B.Bounds{0n, 0n, 0n, 0n}, bx, by) == B.Bounds{0n, 0n, 0n, 0n} : B.Bounds}, A.false_true(f))
    case Con{t, r}:
      cons_up(r, t, bx, by)

def box_area_up(b: B.Bounds, bx: Bool, by: Bool) -> {box_area(b) == box_area(up_bounds(b, bx, by)) : Nat}:
  match b bx by:
    case B.Bounds{l, d, r, u} True{} True{}:
      {==}
    case B.Bounds{l, d, r, u} True{} False{}:
      {==}
    case B.Bounds{l, d, r, u} False{} True{}:
      {==}
    case B.Bounds{l, d, r, u} False{} False{}:
      {==}

def tiles_area_up(ts: +List<B.Tile>, +bx: Bool, +by: Bool) ->
    {box_area(B.bounds(ts)) == box_area(B.bounds(up_tiles(ts, bx, by))) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %cons_up(r, t, bx, by) : {box_area(B.bounds(t <> r)) == box_area(_) : Nat}
      box_area_up(B.bounds(t <> r), bx, by)

def move_tiles_area(+dx: Nat, +dy: Nat, +ts: +List<B.Tile>) ->
    {box_area(B.bounds(ts)) == box_area(B.bounds(move_tiles(ts, dx, dy))) : Nat}:
  match dx:
    case 0n:
      match dy:
        case 0n:
          %Equal.sym(+List<B.Tile>, move_tiles(ts, 0n, 0n), ts, z_tiles(ts)) :
            {box_area(B.bounds(ts)) == box_area(B.bounds(_)) : Nat}
          {==}
        case 1n++p:
          %y_tiles(ts, p) : {box_area(B.bounds(ts)) == box_area(B.bounds(_)) : Nat}
          %tiles_area_up(move_tiles(ts, 0n, p), False{}, True{}) : {box_area(B.bounds(ts)) == _ : Nat}
          move_tiles_area(0n, p, ts)
    case 1n++p:
      %x_tiles(ts, p, dy) : {box_area(B.bounds(ts)) == box_area(B.bounds(_)) : Nat}
      %tiles_area_up(move_tiles(ts, p, dy), True{}, False{}) : {box_area(B.bounds(ts)) == _ : Nat}
      move_tiles_area(p, dy, ts)

def move_block(t: B.Tile, +dx: Nat, +dy: Nat) -> {B.block_of(t) == B.block_of(move_tile(t, dx, dy)) : B.Block}:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      {==}

def move_tiles_cost(ts: +List<B.Tile>, +dx: Nat, +dy: Nat) -> {cost_sum(ts) == cost_sum(move_tiles(ts, dx, dy)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %move_block(t, dx, dy) :
        {cost_sum(t <> r) == Nat.add(B.cost(_), cost_sum(move_tiles(r, dx, dy))) : Nat}
      %move_tiles_cost(r, dx, dy) : {cost_sum(t <> r) == Nat.add(B.cost(B.block_of(t)), _) : Nat}
      {==}

def layout(d: B.Design) -> B.Layout:
  match d:
    case B.Design{l, ins, outs, grid}:
      l

law move_area:
  for +dx: Nat
  for +dy: Nat
  for d: B.Design
  {area(layout(d)) == area(layout(move(d, dx, dy))) : Nat}

def move_area(dx, dy, d):
  match d:
    case B.Design{B.Layout{w, h, +ts}, ins, outs, grid}:
      move_tiles_area(dx, dy, ts)

law move_cost:
  for +dx: Nat
  for +dy: Nat
  for d: B.Design
  {cost(layout(d)) == cost(layout(move(d, dx, dy))) : Nat}

def move_cost(dx, dy, d):
  match d:
    case B.Design{B.Layout{w, h, +ts}, ins, outs, grid}:
      move_tiles_cost(ts, dx, dy)

# ---- To the origin ----

def inlets(d: B.Design) -> +List<Ports.Inlet>:
  match d:
    case B.Design{l, ins, os, gs}:
      ins

def outlets(d: B.Design) -> +List<Ports.Outlet>:
  match d:
    case B.Design{l, ins, os, gs}:
      os

def grid(d: B.Design) -> +List<Game.Link>:
  match d:
    case B.Design{l, ins, os, gs}:
      gs

def back_link(k: Game.Link, dx: Nat, dy: Nat) -> Game.Link:
  match k:
    case Game.Link{x, y}:
      Game.Link{Nat.sub(x, dx), Nat.sub(y, dy)}

def back_links(ks: +List<Game.Link>, +dx: Nat, +dy: Nat) -> +List<Game.Link>:
  match ks:
    case Nil{}:
      Nil{}
    case Con{k, r}:
      back_link(k, dx, dy) <> back_links(r, dx, dy)

def back_to(to: Maybe<&2, Game.Link>, dx: Nat, dy: Nat) -> Maybe<&2, Game.Link>:
  match to:
    case None{}:
      None{}
    case Some{k}:
      Some{back_link(k, dx, dy)}

def back_tile(t: B.Tile, +dx: Nat, +dy: Nat) -> B.Tile:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      B.Tile{b, Nat.sub(x, dx), Nat.sub(y, dy), rot, item, back_to(to, dx, dy), back_links(links, dx, dy)}

def back_tiles(ts: +List<B.Tile>, +dx: Nat, +dy: Nat) -> +List<B.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      back_tile(t, dx, dy) <> back_tiles(r, dx, dy)

def back_ins(ins: +List<Ports.Inlet>, +dx: Nat, +dy: Nat) -> +List<Ports.Inlet>:
  match ins:
    case Nil{}:
      Nil{}
    case Con{Ports.Inlet{x, y, from, item, rate}, r}:
      Ports.Inlet{Nat.sub(x, dx), Nat.sub(y, dy), from, item, rate} <> back_ins(r, dx, dy)

def back_outs(os: +List<Ports.Outlet>, +dx: Nat, +dy: Nat) -> +List<Ports.Outlet>:
  match os:
    case Nil{}:
      Nil{}
    case Con{Ports.Outlet{x, y, dir}, r}:
      Ports.Outlet{Nat.sub(x, dx), Nat.sub(y, dy), dir} <> back_outs(r, dx, dy)

# Every position moves left by dx and down by dy.
def back(d: B.Design, +dx: Nat, +dy: Nat) -> B.Design:
  match d:
    case B.Design{B.Layout{w, h, ts}, ins, os, gs}:
      B.Design{B.Layout{w, h, back_tiles(ts, dx, dy)}, back_ins(ins, dx, dy), back_outs(os, dx, dy),
        back_links(gs, dx, dy)}

def left(b: B.Bounds) -> Nat:
  match b:
    case B.Bounds{l, d, r, u}:
      l

def bottom(b: B.Bounds) -> Nat:
  match b:
    case B.Bounds{l, d, r, u}:
      d

# The design with the lower left corner of its tiles' box at (0, 0).
def to_origin(+d: B.Design) -> B.Design:
  back(d, left(B.bounds(B.tiles_of(d))), bottom(B.bounds(B.tiles_of(d))))

# No position lies left of dx or below dy.
def past_corner(+dx: Nat, +dy: Nat, x: Nat, y: Nat) -> Bool:
  Bool.and(Nat.is_le(dx, x), Nat.is_le(dy, y))

def link_past(k: Game.Link, +dx: Nat, +dy: Nat) -> Bool:
  match k:
    case Game.Link{x, y}:
      past_corner(dx, dy, x, y)

def links_past(ks: +List<Game.Link>, +dx: Nat, +dy: Nat) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{k, r}:
      Bool.and(link_past(k, dx, dy), links_past(r, dx, dy))

def to_past(to: Maybe<&2, Game.Link>, +dx: Nat, +dy: Nat) -> Bool:
  match to:
    case None{}:
      True{}
    case Some{k}:
      link_past(k, dx, dy)

def tile_past(t: B.Tile, +dx: Nat, +dy: Nat) -> Bool:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      Bool.and(past_corner(dx, dy, x, y), Bool.and(to_past(to, dx, dy), links_past(links, dx, dy)))

def tiles_past(ts: +List<B.Tile>, +dx: Nat, +dy: Nat) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      Bool.and(tile_past(t, dx, dy), tiles_past(r, dx, dy))

def ins_past(ins: +List<Ports.Inlet>, +dx: Nat, +dy: Nat) -> Bool:
  match ins:
    case Nil{}:
      True{}
    case Con{Ports.Inlet{x, y, from, item, rate}, r}:
      Bool.and(past_corner(dx, dy, x, y), ins_past(r, dx, dy))

def outs_past(os: +List<Ports.Outlet>, +dx: Nat, +dy: Nat) -> Bool:
  match os:
    case Nil{}:
      True{}
    case Con{Ports.Outlet{x, y, dir}, r}:
      Bool.and(past_corner(dx, dy, x, y), outs_past(r, dx, dy))

# Moving back and then forth again

def fro_x(+dx: Nat, +dy: Nat, +x: Nat, +y: Nat, e: Yes(past_corner(dx, dy, x, y))) ->
    {Nat.add(dx, Nat.sub(x, dx)) == x : Nat}:
  A.add_sub_of_le(dx, x, P.and_l(Nat.is_le(dx, x), Nat.is_le(dy, y), e))

def fro_y(+dx: Nat, +dy: Nat, +x: Nat, +y: Nat, e: Yes(past_corner(dx, dy, x, y))) ->
    {Nat.add(dy, Nat.sub(y, dy)) == y : Nat}:
  A.add_sub_of_le(dy, y, P.and_r(Nat.is_le(dx, x), Nat.is_le(dy, y), e))

def fro(+dx: Nat, +dy: Nat, +x: Nat, +y: Nat, +e: Yes(past_corner(dx, dy, x, y))) ->
    {Game.Link{Nat.add(dx, Nat.sub(x, dx)), Nat.add(dy, Nat.sub(y, dy))} == Game.Link{x, y} : Game.Link}:
  %Equal.sym(Nat, Nat.add(dx, Nat.sub(x, dx)), x, A.add_sub_of_le(dx, x, P.and_l(Nat.is_le(dx, x), Nat.is_le(dy, y),
    e))) : {Game.Link{_, Nat.add(dy, Nat.sub(y, dy))} == Game.Link{x, y} : Game.Link}
  %Equal.sym(Nat, Nat.add(dy, Nat.sub(y, dy)), y, A.add_sub_of_le(dy, y, P.and_r(Nat.is_le(dx, x), Nat.is_le(dy, y),
    e))) : {Game.Link{x, _} == Game.Link{x, y} : Game.Link}
  {==}

def fro_links(ks: +List<Game.Link>, +dx: Nat, +dy: Nat, +e: Yes(links_past(ks, dx, dy))) ->
    {move_links(back_links(ks, dx, dy), dx, dy) == ks : +List<Game.Link>}:
  match ks:
    case Nil{}:
      {==}
    case Con{Game.Link{+x, +y}, +r}:
      +h = past_corner(dx, dy, x, y)
      %Equal.sym(+List<Game.Link>, move_links(back_links(r, dx, dy), dx, dy), r, fro_links(r, dx, dy,
        P.and_r(h, links_past(r, dx, dy), e))) :
        {Game.Link{Nat.add(dx, Nat.sub(x, dx)), Nat.add(dy, Nat.sub(y, dy))} <> _ == Game.Link{x, y} <> r :
          +List<Game.Link>}
      %Equal.sym(Game.Link, Game.Link{Nat.add(dx, Nat.sub(x, dx)), Nat.add(dy, Nat.sub(y, dy))}, Game.Link{x, y},
        fro(dx, dy, x, y, P.and_l(h, links_past(r, dx, dy), e))) : {_ <> r == Game.Link{x, y} <> r : +List<Game.Link>}
      {==}

def fro_to(to: Maybe<&2, Game.Link>, +dx: Nat, +dy: Nat, +e: Yes(to_past(to, dx, dy))) ->
    {move_to(back_to(to, dx, dy), dx, dy) == to : Maybe<&2, Game.Link>}:
  match to:
    case None{}:
      {==}
    case Some{Game.Link{+x, +y}}:
      %Equal.sym(Game.Link, Game.Link{Nat.add(dx, Nat.sub(x, dx)), Nat.add(dy, Nat.sub(y, dy))}, Game.Link{x, y},
        fro(dx, dy, x, y, e)) : {Some{_} == Some{Game.Link{x, y}} : Maybe<&2, Game.Link>}
      {==}

def fro_tile(t: B.Tile, +dx: Nat, +dy: Nat, +e: Yes(tile_past(t, dx, dy))) ->
    {move_tile(back_tile(t, dx, dy), dx, dy) == t : B.Tile}:
  match t:
    case B.Tile{+b, +x, +y, +rot, +item, +to, +links}:
      +t = {B.Tile{b, x, y, rot, item, to, links} : B.Tile}
      +h = past_corner(dx, dy, x, y)
      +g = Bool.and(to_past(to, dx, dy), links_past(links, dx, dy))
      +xx = Nat.add(dx, Nat.sub(x, dx))
      +yy = Nat.add(dy, Nat.sub(y, dy))
      %Equal.sym(Maybe<&2, Game.Link>, move_to(back_to(to, dx, dy), dx, dy), to, fro_to(to, dx, dy,
        P.and_l(to_past(to, dx, dy), links_past(links, dx, dy), P.and_r(h, g, e)))) :
        {B.Tile{b, xx, yy, rot, item, _, move_links(back_links(links, dx, dy), dx, dy)} == t : B.Tile}
      %Equal.sym(+List<Game.Link>, move_links(back_links(links, dx, dy), dx, dy), links, fro_links(links, dx, dy,
        P.and_r(to_past(to, dx, dy), links_past(links, dx, dy), P.and_r(h, g, e)))) :
        {B.Tile{b, xx, yy, rot, item, to, _} == t : B.Tile}
      %Equal.sym(Nat, xx, x, fro_x(dx, dy, x, y, P.and_l(h, g, e))) :
        {B.Tile{b, _, yy, rot, item, to, links} == t : B.Tile}
      %Equal.sym(Nat, yy, y, fro_y(dx, dy, x, y, P.and_l(h, g, e))) :
        {B.Tile{b, x, _, rot, item, to, links} == t : B.Tile}
      {==}

def fro_tiles(ts: +List<B.Tile>, +dx: Nat, +dy: Nat, +e: Yes(tiles_past(ts, dx, dy))) ->
    {move_tiles(back_tiles(ts, dx, dy), dx, dy) == ts : +List<B.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %Equal.sym(B.Tile, move_tile(back_tile(t, dx, dy), dx, dy), t, fro_tile(t, dx, dy,
        P.and_l(tile_past(t, dx, dy), tiles_past(r, dx, dy), e))) :
        {_ <> move_tiles(back_tiles(r, dx, dy), dx, dy) == t <> r : +List<B.Tile>}
      %Equal.sym(+List<B.Tile>, move_tiles(back_tiles(r, dx, dy), dx, dy), r, fro_tiles(r, dx, dy,
        P.and_r(tile_past(t, dx, dy), tiles_past(r, dx, dy), e))) : {t <> _ == t <> r : +List<B.Tile>}
      {==}

def fro_ins(ps: +List<Ports.Inlet>, +dx: Nat, +dy: Nat, +e: Yes(ins_past(ps, dx, dy))) ->
    {move_ins(back_ins(ps, dx, dy), dx, dy) == ps : +List<Ports.Inlet>}:
  match ps:
    case Nil{}:
      {==}
    case Con{Ports.Inlet{+x, +y, +from, +item, +rate}, +r}:
      +h = past_corner(dx, dy, x, y)
      %Equal.sym(+List<Ports.Inlet>, move_ins(back_ins(r, dx, dy), dx, dy), r, fro_ins(r, dx, dy,
        P.and_r(h, ins_past(r, dx, dy), e))) :
        {Ports.Inlet{Nat.add(dx, Nat.sub(x, dx)), Nat.add(dy, Nat.sub(y, dy)), from, item, rate} <> _ ==
          Ports.Inlet{x, y, from, item, rate} <> r : +List<Ports.Inlet>}
      %Equal.sym(Nat, Nat.add(dx, Nat.sub(x, dx)), x, fro_x(dx, dy, x, y, P.and_l(h, ins_past(r, dx, dy), e))) :
        {Ports.Inlet{_, Nat.add(dy, Nat.sub(y, dy)), from, item, rate} <> r == Ports.Inlet{x, y, from, item, rate} <> r : +List<Ports.Inlet>}
      %Equal.sym(Nat, Nat.add(dy, Nat.sub(y, dy)), y, fro_y(dx, dy, x, y, P.and_l(h, ins_past(r, dx, dy), e))) :
        {Ports.Inlet{x, _, from, item, rate} <> r == Ports.Inlet{x, y, from, item, rate} <> r : +List<Ports.Inlet>}
      {==}

def fro_outs(ps: +List<Ports.Outlet>, +dx: Nat, +dy: Nat, +e: Yes(outs_past(ps, dx, dy))) ->
    {move_outs(back_outs(ps, dx, dy), dx, dy) == ps : +List<Ports.Outlet>}:
  match ps:
    case Nil{}:
      {==}
    case Con{Ports.Outlet{+x, +y, +dir}, +r}:
      +h = past_corner(dx, dy, x, y)
      %Equal.sym(+List<Ports.Outlet>, move_outs(back_outs(r, dx, dy), dx, dy), r, fro_outs(r, dx, dy,
        P.and_r(h, outs_past(r, dx, dy), e))) :
        {Ports.Outlet{Nat.add(dx, Nat.sub(x, dx)), Nat.add(dy, Nat.sub(y, dy)), dir} <> _ ==
          Ports.Outlet{x, y, dir} <> r : +List<Ports.Outlet>}
      %Equal.sym(Nat, Nat.add(dx, Nat.sub(x, dx)), x, fro_x(dx, dy, x, y, P.and_l(h, outs_past(r, dx, dy), e))) :
        {Ports.Outlet{_, Nat.add(dy, Nat.sub(y, dy)), dir} <> r == Ports.Outlet{x, y, dir} <> r : +List<Ports.Outlet>}
      %Equal.sym(Nat, Nat.add(dy, Nat.sub(y, dy)), y, fro_y(dx, dy, x, y, P.and_l(h, outs_past(r, dx, dy), e))) :
        {Ports.Outlet{x, _, dir} <> r == Ports.Outlet{x, y, dir} <> r : +List<Ports.Outlet>}
      {==}

def fro_design(d: B.Design, +dx: Nat, +dy: Nat, +a: Yes(tiles_past(B.tiles_of(d), dx, dy)),
  +b: Yes(ins_past(inlets(d), dx, dy)), +c: Yes(outs_past(outlets(d), dx, dy)),
  +g: Yes(links_past(grid(d), dx, dy))) -> {move(back(d, dx, dy), dx, dy) == d : B.Design}:
  match d:
    case B.Design{B.Layout{+w, +h, +ts}, +ins, +os, +gs}:
      +d = {B.Design{B.Layout{w, h, ts}, ins, os, gs} : B.Design}
      +i2 = move_ins(back_ins(ins, dx, dy), dx, dy)
      +o2 = move_outs(back_outs(os, dx, dy), dx, dy)
      +g2 = move_links(back_links(gs, dx, dy), dx, dy)
      %Equal.sym(+List<B.Tile>, move_tiles(back_tiles(ts, dx, dy), dx, dy), ts, fro_tiles(ts, dx, dy, a)) :
        {B.Design{B.Layout{w, h, _}, i2, o2, g2} == d : B.Design}
      %Equal.sym(+List<Ports.Inlet>, i2, ins, fro_ins(ins, dx, dy, b)) :
        {B.Design{B.Layout{w, h, ts}, _, o2, g2} == d : B.Design}
      %Equal.sym(+List<Ports.Outlet>, o2, os, fro_outs(os, dx, dy, c)) :
        {B.Design{B.Layout{w, h, ts}, ins, _, g2} == d : B.Design}
      %Equal.sym(+List<Game.Link>, g2, gs, fro_links(gs, dx, dy, g)) :
        {B.Design{B.Layout{w, h, ts}, ins, os, _} == d : B.Design}
      {==}

# A position on a tile lies in the box

def in_corner(b: B.Bounds, c: B.Bounds, +e: Yes(within(b, c))) ->
    Yes(past_corner(left(c), bottom(c), left(b), bottom(b))):
  match b:
    case B.Bounds{+l, +d, +r, +u}:
      match c:
        case B.Bounds{+l2, +d2, +r2, +u2}:
          P.and_l(Bool.and(Nat.is_le(l2, l), Nat.is_le(d2, d)), Bool.and(Nat.is_le(r, r2), Nat.is_le(u, u2)), e)

def past_trans(+dx: Nat, +dy: Nat, +x: Nat, +y: Nat, +u: Nat, +v: Nat, +e: Yes(past_corner(dx, dy, x, y)),
  +f: Yes(past_corner(x, y, u, v))) -> Yes(past_corner(dx, dy, u, v)):
  P.and_i(Nat.is_le(dx, u), Nat.is_le(dy, v),
    A.le_trans(dx, x, u, P.and_l(Nat.is_le(dx, x), Nat.is_le(dy, y), e), P.and_l(Nat.is_le(x, u), Nat.is_le(y, v), f)),
    A.le_trans(dy, y, v, P.and_r(Nat.is_le(dx, x), Nat.is_le(dy, y), e), P.and_r(Nat.is_le(x, u), Nat.is_le(y, v), f)))

def covers_past(t: B.Tile, +c: B.Bounds, +x: Nat, +y: Nat, +e: Yes(within(tile_box(t), c)), +f: Yes(B.covers(t, x, y))) ->
    Yes(past_corner(left(c), bottom(c), x, y)):
  match t:
    case B.Tile{+b, +tx, +ty, rot, item, to, links}:
      +s = B.size(b)
      +ix = Bool.and(Nat.is_le(tx, x), Nat.is_lt(x, Nat.add(tx, s)))
      +iy = Bool.and(Nat.is_le(ty, y), Nat.is_lt(y, Nat.add(ty, s)))
      past_trans(left(c), bottom(c), tx, ty, x, y,
        in_corner(B.Bounds{tx, ty, Nat.add(tx, s), Nat.add(ty, s)}, c, e),
        P.and_i(Nat.is_le(tx, x), Nat.is_le(ty, y),
          P.and_l(Nat.is_le(tx, x), Nat.is_lt(x, Nat.add(tx, s)), P.and_l(ix, iy, f)),
          P.and_l(Nat.is_le(ty, y), Nat.is_lt(y, Nat.add(ty, s)), P.and_r(ix, iy, f))))

def or_yes(+a: Bool, b: Bool, -c: Bool, e: Yes(Bool.or(a, b)), x: Yes(a) -> Yes(c), y: Yes(b) -> Yes(c)) -> Yes(c):
  match a:
    case True{}:
      x({==})
    case False{}:
      y(e)

def covered_past(ts: +List<B.Tile>, +c: B.Bounds, +x: Nat, +y: Nat, +e: Yes(all_in(ts, c)),
  +f: Yes(covered(ts, x, y))) -> Yes(past_corner(left(c), bottom(c), x, y)):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(past_corner(left(c), bottom(c), x, y)), A.false_true(f))
    case Con{+t, +r}:
      or_yes(B.covers(t, x, y), covered(r, x, y), past_corner(left(c), bottom(c), x, y), f,
        +z => covers_past(t, c, x, y, P.and_l(within(tile_box(t), c), all_in(r, c), e), z),
        +z => covered_past(r, c, x, y, P.and_r(within(tile_box(t), c), all_in(r, c), e), z))

def land_past(k: Game.Link, +ks: +List<B.Tile>, +c: B.Bounds, +e: Yes(all_in(ks, c)), +f: Yes(lands_on(ks, k))) ->
    Yes(link_past(k, left(c), bottom(c))):
  match k:
    case Game.Link{+x, +y}:
      covered_past(ks, c, x, y, e, f)

def all_land_past(links: +List<Game.Link>, +ks: +List<B.Tile>, +c: B.Bounds, +e: Yes(all_in(ks, c)),
  +f: Yes(all_land(links, ks))) -> Yes(links_past(links, left(c), bottom(c))):
  match links:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      P.and_i(link_past(k, left(c), bottom(c)), links_past(r, left(c), bottom(c)),
        land_past(k, ks, c, e, P.and_l(lands_on(ks, k), all_land(r, ks), f)),
        all_land_past(r, ks, c, e, P.and_r(lands_on(ks, k), all_land(r, ks), f)))

def to_land_past(to: Maybe<&2, Game.Link>, +ks: +List<B.Tile>, +c: B.Bounds, +e: Yes(all_in(ks, c)),
  +f: Yes(to_lands(to, ks))) -> Yes(to_past(to, left(c), bottom(c))):
  match to:
    case None{}:
      {==}
    case Some{+k}:
      land_past(k, ks, c, e, f)

def tile_land_past(t: B.Tile, +ks: +List<B.Tile>, +c: B.Bounds, +i: Yes(within(tile_box(t), c)),
  +e: Yes(all_in(ks, c)), +f: Yes(linked(t, ks))) -> Yes(tile_past(t, left(c), bottom(c))):
  match t:
    case B.Tile{+b, +x, +y, rot, item, +to, +links}:
      +dx = left(c)
      +dy = bottom(c)
      P.and_i(past_corner(dx, dy, x, y), Bool.and(to_past(to, dx, dy), links_past(links, dx, dy)),
        in_corner(B.Bounds{x, y, Nat.add(x, B.size(b)), Nat.add(y, B.size(b))}, c, i),
        P.and_i(to_past(to, dx, dy), links_past(links, dx, dy),
          to_land_past(to, ks, c, e, P.and_l(to_lands(to, ks), all_land(links, ks), f)),
          all_land_past(links, ks, c, e, P.and_r(to_lands(to, ks), all_land(links, ks), f))))

def tiles_land_past(ts: +List<B.Tile>, +ks: +List<B.Tile>, +c: B.Bounds, +i: Yes(all_in(ts, c)),
  +e: Yes(all_in(ks, c)), +f: Yes(all_linked(ts, ks))) -> Yes(tiles_past(ts, left(c), bottom(c))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      P.and_i(tile_past(t, left(c), bottom(c)), tiles_past(r, left(c), bottom(c)),
        tile_land_past(t, ks, c, P.and_l(within(tile_box(t), c), all_in(r, c), i), e,
          P.and_l(linked(t, ks), all_linked(r, ks), f)),
        tiles_land_past(r, ks, c, P.and_r(within(tile_box(t), c), all_in(r, c), i), e,
          P.and_r(linked(t, ks), all_linked(r, ks), f)))

# Legal ports and grid nodes stand on tiles

def some_spot(s: Maybe<&2, B.Spot>) -> Bool:
  match s:
    case None{}:
      False{}
    case Some{x}:
      True{}

def hit_covered(yes: Bool, k: Nat, t: B.Tile, r: +List<B.Tile>, +j: Nat, +x: Nat, +y: Nat,
  ih: {some_spot(B.find(r, j, x, y)) == covered(r, x, y) : Bool}) ->
    {some_spot(B.hit(yes, k, t, u => B.find(r, j, x, y))) == Bool.or(yes, covered(r, x, y)) : Bool}:
  match yes:
    case True{}:
      {==}
    case False{}:
      ih

def find_covered(ts: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat) ->
    {some_spot(B.find(ts, k, x, y)) == covered(ts, x, y) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      hit_covered(B.covers(t, x, y), k, t, r, 1n+k, x, y, find_covered(r, 1n+k, x, y))

def found(+ts: +List<B.Tile>, +x: Nat, +y: Nat, e: Yes(some_spot(B.find(ts, 0n, x, y)))) -> Yes(covered(ts, x, y)):
  %find_covered(ts, 0n, x, y) : {_ == True{} : Bool}
  e

def inlet_spot(s: Maybe<&2, B.Spot>, +b: B.Bounds, x: Nat, y: Nat, from: Game.Rot, item: M.Item, rate: Rate.Rate,
  e: Yes(B.inlet_at(s, b, x, y, from, item, rate))) -> Yes(some_spot(s)):
  match s:
    case None{}:
      e
    case Some{t}:
      {==}

def outlet_spot(s: Maybe<&2, B.Spot>, +b: B.Bounds, x: Nat, y: Nat, dir: Game.Rot,
  e: Yes(B.outlet_at(s, b, x, y, dir))) -> Yes(some_spot(s)):
  match s:
    case None{}:
      e
    case Some{t}:
      {==}

def node_spot(s: Maybe<&2, B.Spot>, e: Yes(B.is_some(B.is_node_spot(s)))) -> Yes(some_spot(s)):
  match s:
    case None{}:
      e
    case Some{t}:
      {==}

def ins_land(ins: +List<Ports.Inlet>, +ts: +List<B.Tile>, +b: B.Bounds, +c: B.Bounds, +i: Yes(all_in(ts, c)),
  +e: Yes(B.inlets_ok(ins, ts, b))) -> Yes(ins_past(ins, left(c), bottom(c))):
  match ins:
    case Nil{}:
      {==}
    case Con{Ports.Inlet{+x, +y, +from, +item, +rate}, +r}:
      +s = B.find(ts, 0n, x, y)
      +h = B.inlet_at(s, b, x, y, from, item, rate)
      P.and_i(past_corner(left(c), bottom(c), x, y), ins_past(r, left(c), bottom(c)),
        covered_past(ts, c, x, y, i, found(ts, x, y, inlet_spot(s, b, x, y, from, item, rate,
          P.and_l(h, B.inlets_ok(r, ts, b), e)))),
        ins_land(r, ts, b, c, i, P.and_r(h, B.inlets_ok(r, ts, b), e)))

def outs_land(os: +List<Ports.Outlet>, +ts: +List<B.Tile>, +b: B.Bounds, +c: B.Bounds, +i: Yes(all_in(ts, c)),
  +e: Yes(B.outlets_ok(os, ts, b))) -> Yes(outs_past(os, left(c), bottom(c))):
  match os:
    case Nil{}:
      {==}
    case Con{Ports.Outlet{+x, +y, +dir}, +r}:
      +s = B.find(ts, 0n, x, y)
      +h = B.outlet_at(s, b, x, y, dir)
      P.and_i(past_corner(left(c), bottom(c), x, y), outs_past(r, left(c), bottom(c)),
        covered_past(ts, c, x, y, i, found(ts, x, y, outlet_spot(s, b, x, y, dir,
          P.and_l(h, B.outlets_ok(r, ts, b), e)))),
        outs_land(r, ts, b, c, i, P.and_r(h, B.outlets_ok(r, ts, b), e)))

def grid_land(gs: +List<Game.Link>, +ts: +List<B.Tile>, +c: B.Bounds, +i: Yes(all_in(ts, c)),
  +e: Yes(B.all_nodes(gs, ts))) -> Yes(links_past(gs, left(c), bottom(c))):
  match gs:
    case Nil{}:
      {==}
    case Con{Game.Link{+x, +y}, +r}:
      +s = B.find(ts, 0n, x, y)
      +h = B.is_some(B.is_node_spot(s))
      P.and_i(past_corner(left(c), bottom(c), x, y), links_past(r, left(c), bottom(c)),
        covered_past(ts, c, x, y, i, found(ts, x, y, node_spot(s, P.and_l(h, B.all_nodes(r, ts), e)))),
        grid_land(r, ts, c, i, P.and_r(h, B.all_nodes(r, ts), e)))

# Three terms of a long and
def skip3(a: Bool, b: Bool, c: Bool, -r: Bool, e: Yes(Bool.and(a, Bool.and(b, Bool.and(c, r))))) -> Yes(r):
  match a b c:
    case True{} True{} True{}:
      e
    case False{} _ _:
      Empty.absurd(Yes(r), A.false_true(e))
    case True{} False{} _:
      Empty.absurd(Yes(r), A.false_true(e))
    case True{} True{} False{}:
      Empty.absurd(Yes(r), A.false_true(e))

def Stands(+d: B.Design, +c: B.Bounds) -> Data:
  Yes(Bool.and(ins_past(inlets(d), left(c), bottom(c)), Bool.and(outs_past(outlets(d), left(c), bottom(c)),
    links_past(grid(d), left(c), bottom(c)))))

def ports_stand(d: B.Design, q: Rate.Request, +e: Yes(B.ports_ok(d, q))) -> Stands(d, B.bounds(B.tiles_of(d))):
  match d:
    case B.Design{B.Layout{w, h, +ts}, +ins, +os, +gs}:
      match q:
        case Rate.Request{wanted, +coal, +sand}:
          +b = B.bounds(ts)
          +dx = left(b)
          +dy = bottom(b)
          +a4 = B.inlets_ok(ins, ts, b)
          +a5 = B.outlets_ok(os, ts, b)
          +r9 = Bool.and(B.some_link(gs), Bool.and(Ports.distinct(gs), B.all_nodes(gs, ts)))
          +r6 = Bool.and(B.minimal(B.inlets_of(ins, M.Sand{}), sand), r9)
          +r5 = Bool.and(Rate.is_le(Ports.total(ins, M.Coal{}), coal), Bool.and(Rate.is_le(Ports.total(ins, M.Sand{}),
            sand), Bool.and(B.minimal(B.inlets_of(ins, M.Coal{}), coal), r6)))
          +p = {skip3(B.box_ok(b), Nat.is_lt(0n, B.smelters(ts)), B.some_outlet(os), Bool.and(a4, Bool.and(a5, r5)), e) :
            Yes(Bool.and(a4, Bool.and(a5, r5)))}
          +p5 = {P.and_r(a5, r5, P.and_r(a4, Bool.and(a5, r5), p)) : Yes(r5)}
          +p6 = {skip3(Rate.is_le(Ports.total(ins, M.Coal{}), coal), Rate.is_le(Ports.total(ins, M.Sand{}), sand),
            B.minimal(B.inlets_of(ins, M.Coal{}), coal), r6, p5) : Yes(r6)}
          +p11 = {skip3(B.minimal(B.inlets_of(ins, M.Sand{}), sand), B.some_link(gs), Ports.distinct(gs),
            B.all_nodes(gs, ts), p6) : Yes(B.all_nodes(gs, ts))}
          P.and_i(ins_past(ins, dx, dy), Bool.and(outs_past(os, dx, dy), links_past(gs, dx, dy)),
            ins_land(ins, ts, b, b, bounds_hold(ts), P.and_l(a4, Bool.and(a5, r5), p)),
            P.and_i(outs_past(os, dx, dy), links_past(gs, dx, dy),
              outs_land(os, ts, b, b, bounds_hold(ts), P.and_l(a5, r5, P.and_r(a4, Bool.and(a5, r5), p))),
              grid_land(gs, ts, b, bounds_hold(ts), p11)))

# A design with legal ports whose links all lead to its tiles is its copy at
# the origin, moved.
def origin_back(+d: B.Design, q: Rate.Request, +e: Yes(B.ports_ok(d, q)),
  +f: Yes(all_linked(B.tiles_of(d), B.tiles_of(d)))) ->
    {move(to_origin(d), left(B.bounds(B.tiles_of(d))), bottom(B.bounds(B.tiles_of(d)))) == d : B.Design}:
  +ts = B.tiles_of(d)
  +b = B.bounds(ts)
  +dx = left(b)
  +dy = bottom(b)
  +s = {ports_stand(d, q, e) : Stands(d, b)}
  +i = ins_past(inlets(d), dx, dy)
  +o = outs_past(outlets(d), dx, dy)
  +g = links_past(grid(d), dx, dy)
  fro_design(d, dx, dy, tiles_land_past(ts, ts, b, bounds_hold(ts), bounds_hold(ts), f),
    P.and_l(i, Bool.and(o, g), s), P.and_l(o, g, P.and_r(i, Bool.and(o, g), s)),
    P.and_r(o, g, P.and_r(i, Bool.and(o, g), s)))


# ---- The laws ----

# A design works exactly when its moved copy does.
law works_moved:
  for +dx: Nat
  for +dy: Nat
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  (L.works(q, d, n) -> L.works(q, move(d, dx, dy), n)) & (L.works(q, move(d, dx, dy), n) -> L.works(q, d, n))

def works_moved(dx, dy, q, d, n):
  (w => moved(dx, dy, L.Filed{}, q, d, n, w), w => moved_back(dx, dy, L.Filed{}, q, d, n, w))

def order_moved(o: L.Order, +dx: Nat, +dy: Nat, +d: B.Design) ->
    {L.is_order(o, B.job(d)) == L.is_order(o, B.job(move(d, dx, dy))) : Bool}:
  match o:
    case L.Filed{}:
      {==}
    case L.Built{+ks}:
      %move_init(dx, dy, d, M.Nominal{}, B.no_luck()) : {L.is_order(L.Built{ks}, B.job(d)) ==
        L.shuffled(ks, L.filed_order(_)) : Bool}
      {==}

# The same for the stronger law, over every order of building.
law built_works_moved:
  for +dx: Nat
  for +dy: Nat
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  (L.works_built(q, d, n) -> L.works_built(q, move(d, dx, dy), n)) &
    (L.works_built(q, move(d, dx, dy), n) -> L.works_built(q, d, n))

def built_works_moved(dx, dy, q, d, n):
  (w => +o => h => moved(dx, dy, o, q, d, n, w(o,
     (%Equal.sym(Bool, L.is_order(o, B.job(d)), L.is_order(o, B.job(move(d, dx, dy))), order_moved(o, dx, dy, d)) :
        M.Yes(_)
      h))),
   w => +o => h => moved_back(dx, dy, o, q, d, n, w(o,
     (%order_moved(o, dx, dy, d) : M.Yes(_)
      h))))

def corner_x(+d: B.Design) -> Nat:
  left(B.bounds(B.tiles_of(d)))

def corner_y(+d: B.Design) -> Nat:
  bottom(B.bounds(B.tiles_of(d)))

def legal_ports(+d: B.Design, +r: Rate.Request, ok: Yes(L.legal(d, r))) -> Yes(B.ports_ok(d, r)):
  P.and_r(B.placed(d), B.ports_ok(d, r), P.and_l(B.legal(d, r),
    Bool.and(L.enough(L.inlets(d), M.Coal{}, L.use(r, M.Coal{})), L.enough(L.inlets(d), M.Sand{}, L.use(r, M.Sand{}))),
    ok))

# If every link leads to a tile, the copy at the origin works just as well.
law origin_works:
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for f: Yes(all_linked(B.tiles_of(d), B.tiles_of(d)))
  for w: L.works(q, d, n)
  L.works(q, to_origin(d), n)

def origin_works(q, d, n, f, w):
  (+ok, all) = w
  +r = M.split(q, Nat.sub(n, 1n))
  moved_back(corner_x(d), corner_y(d), L.Filed{}, q, to_origin(d), n,
    %Equal.sym(B.Design, move(to_origin(d), corner_x(d), corner_y(d)), d,
        origin_back(d, r, legal_ports(d, r, ok), f)) : L.works(q, _, n)
      (ok, all))

# The other way needs the same two facts about d, not about its copy.
law origin_works_back:
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for e: Yes(B.ports_ok(d, q))
  for f: Yes(all_linked(B.tiles_of(d), B.tiles_of(d)))
  for w: L.works(q, to_origin(d), n)
  L.works(q, d, n)

def origin_works_back(q, d, n, e, f, w):
  %origin_back(d, q, e, f) : L.works(q, _, n)
  moved(corner_x(d), corner_y(d), L.Filed{}, q, to_origin(d), n, w)

def move_bare(t: B.Tile, +c: B.Bounds, +e: Yes(within(tile_box(t), c))) ->
    {bare(move_tile(back_tile(t, left(c), bottom(c)), left(c), bottom(c))) == bare(t) : B.Tile}:
  match t:
    case B.Tile{+b, +x, +y, rot, item, to, links}:
      +h = {in_corner(B.Bounds{x, y, Nat.add(x, B.size(b)), Nat.add(y, B.size(b))}, c, e) :
        Yes(past_corner(left(c), bottom(c), x, y))}
      +yy = Nat.add(bottom(c), Nat.sub(y, bottom(c)))
      %Equal.sym(Nat, Nat.add(left(c), Nat.sub(x, left(c))), x, fro_x(left(c), bottom(c), x, y, h)) :
        {B.Tile{b, _, yy, Game.East{}, None{}, None{}, Nil{}} ==
          B.Tile{b, x, y, Game.East{}, None{}, None{}, Nil{}} : B.Tile}
      %Equal.sym(Nat, yy, y, fro_y(left(c), bottom(c), x, y, h)) :
        {B.Tile{b, x, _, Game.East{}, None{}, None{}, Nil{}} ==
          B.Tile{b, x, y, Game.East{}, None{}, None{}, Nil{}} : B.Tile}
      {==}

def move_bares(ts: +List<B.Tile>, +c: B.Bounds, +e: Yes(all_in(ts, c))) ->
    {bares(move_tiles(back_tiles(ts, left(c), bottom(c)), left(c), bottom(c))) == bares(ts) : +List<B.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +w = within(tile_box(t), c)
      %Equal.sym(B.Tile, bare(move_tile(back_tile(t, left(c), bottom(c)), left(c), bottom(c))), bare(t),
        move_bare(t, c, P.and_l(w, all_in(r, c), e))) :
        {_ <> bares(move_tiles(back_tiles(r, left(c), bottom(c)), left(c), bottom(c))) == bare(t) <> bares(r) :
          +List<B.Tile>}
      %Equal.sym(+List<B.Tile>, bares(move_tiles(back_tiles(r, left(c), bottom(c)), left(c), bottom(c))), bares(r),
        move_bares(r, c, P.and_r(w, all_in(r, c), e))) : {bare(t) <> _ == bare(t) <> bares(r) : +List<B.Tile>}
      {==}

def back_area(+ts: +List<B.Tile>, +c: B.Bounds, e: Yes(all_in(ts, c))) ->
    {box_area(B.bounds(back_tiles(ts, left(c), bottom(c)))) == box_area(B.bounds(ts)) : Nat}:
  +us = back_tiles(ts, left(c), bottom(c))
  +vs = move_tiles(us, left(c), bottom(c))
  %Equal.sym(Nat, box_area(B.bounds(us)), box_area(B.bounds(vs)), move_tiles_area(left(c), bottom(c), us)) :
    {_ == box_area(B.bounds(ts)) : Nat}
  %Equal.sym(B.Bounds, B.bounds(vs), B.bounds(bares(vs)), bounds_bare(vs)) :
    {box_area(_) == box_area(B.bounds(ts)) : Nat}
  %Equal.sym(+List<B.Tile>, bares(vs), bares(ts), move_bares(ts, c, e)) :
    {box_area(B.bounds(_)) == box_area(B.bounds(ts)) : Nat}
  %bounds_bare(ts) : {box_area(_) == box_area(B.bounds(ts)) : Nat}
  {==}

def back_cost(ts: +List<B.Tile>, +dx: Nat, +dy: Nat) -> {cost_sum(back_tiles(ts, dx, dy)) == cost_sum(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, x, y, rot, item, to, links}, +r}:
      %Equal.sym(Nat, cost_sum(back_tiles(r, dx, dy)), cost_sum(r), back_cost(r, dx, dy)) :
        {Nat.add(B.cost(b), _) == Nat.add(B.cost(b), cost_sum(r)) : Nat}
      {==}

# Area and cost are the same whatever the links and ports.
law origin_area:
  for d: B.Design
  {area(layout(to_origin(d))) == area(layout(d)) : Nat}

def origin_area(d):
  match d:
    case B.Design{B.Layout{w, h, +ts}, ins, os, gs}:
      back_area(ts, B.bounds(ts), bounds_hold(ts))

law origin_cost:
  for d: B.Design
  {cost(layout(to_origin(d))) == cost(layout(d)) : Nat}

def origin_cost(d):
  match d:
    case B.Design{B.Layout{w, h, +ts}, ins, os, gs}:
      back_cost(ts, left(B.bounds(ts)), bottom(B.bounds(ts)))

# The copy's box starts at (0, 0)

def left_up(b: B.Bounds, +bx: Bool, +by: Bool) -> {left(up_bounds(b, bx, by)) == up(bx, left(b)) : Nat}:
  match b:
    case B.Bounds{l, d, r, u}:
      {==}

def bottom_up(b: B.Bounds, +bx: Bool, +by: Bool) -> {bottom(up_bounds(b, bx, by)) == up(by, bottom(b)) : Nat}:
  match b:
    case B.Bounds{l, d, r, u}:
      {==}

def move_filled(ts: +List<B.Tile>, +dx: Nat, +dy: Nat, f: Yes(filled(ts))) -> Yes(filled(move_tiles(ts, dx, dy))):
  match ts:
    case Nil{}:
      f
    case Con{t, r}:
      {==}

def move_left(+dx: Nat, +dy: Nat, +ts: +List<B.Tile>, +f: Yes(filled(ts))) ->
    {left(B.bounds(move_tiles(ts, dx, dy))) == Nat.add(dx, left(B.bounds(ts))) : Nat}:
  match dx:
    case 0n:
      match dy:
        case 0n:
          %Equal.sym(+List<B.Tile>, move_tiles(ts, 0n, 0n), ts, z_tiles(ts)) :
            {left(B.bounds(_)) == left(B.bounds(ts)) : Nat}
          {==}
        case 1n++p:
          +us = move_tiles(ts, 0n, p)
          +to = {Nat.add(0n, left(B.bounds(ts))) : Nat}
          %y_tiles(ts, p) : {left(B.bounds(_)) == to : Nat}
          %bounds_up(us, False{}, True{}, move_filled(ts, 0n, p, f)) : {left(_) == to : Nat}
          %Equal.sym(Nat, left(up_bounds(B.bounds(us), False{}, True{})), left(B.bounds(us)),
            left_up(B.bounds(us), False{}, True{})) : {_ == to : Nat}
          %Equal.sym(Nat, left(B.bounds(us)), Nat.add(0n, left(B.bounds(ts))), move_left(0n, p, ts, f)) :
            {_ == to : Nat}
          {==}
    case 1n++p:
      +us = move_tiles(ts, p, dy)
      +to = {1n+Nat.add(p, left(B.bounds(ts))) : Nat}
      %x_tiles(ts, p, dy) : {left(B.bounds(_)) == to : Nat}
      %bounds_up(us, True{}, False{}, move_filled(ts, p, dy, f)) : {left(_) == to : Nat}
      %Equal.sym(Nat, left(up_bounds(B.bounds(us), True{}, False{})), 1n+left(B.bounds(us)),
        left_up(B.bounds(us), True{}, False{})) : {_ == to : Nat}
      %Equal.sym(Nat, left(B.bounds(us)), Nat.add(p, left(B.bounds(ts))), move_left(p, dy, ts, f)) :
        {1n+_ == to : Nat}
      {==}

def move_bottom(+dx: Nat, +dy: Nat, +ts: +List<B.Tile>, +f: Yes(filled(ts))) ->
    {bottom(B.bounds(move_tiles(ts, dx, dy))) == Nat.add(dy, bottom(B.bounds(ts))) : Nat}:
  match dx:
    case 0n:
      match dy:
        case 0n:
          %Equal.sym(+List<B.Tile>, move_tiles(ts, 0n, 0n), ts, z_tiles(ts)) :
            {bottom(B.bounds(_)) == bottom(B.bounds(ts)) : Nat}
          {==}
        case 1n++p:
          +us = move_tiles(ts, 0n, p)
          +to = {1n+Nat.add(p, bottom(B.bounds(ts))) : Nat}
          %y_tiles(ts, p) : {bottom(B.bounds(_)) == to : Nat}
          %bounds_up(us, False{}, True{}, move_filled(ts, 0n, p, f)) : {bottom(_) == to : Nat}
          %Equal.sym(Nat, bottom(up_bounds(B.bounds(us), False{}, True{})), 1n+bottom(B.bounds(us)),
            bottom_up(B.bounds(us), False{}, True{})) : {_ == to : Nat}
          %Equal.sym(Nat, bottom(B.bounds(us)), Nat.add(p, bottom(B.bounds(ts))), move_bottom(0n, p, ts, f)) :
            {1n+_ == to : Nat}
          {==}
    case 1n++p:
      +us = move_tiles(ts, p, dy)
      +to = {Nat.add(dy, bottom(B.bounds(ts))) : Nat}
      %x_tiles(ts, p, dy) : {bottom(B.bounds(_)) == to : Nat}
      %bounds_up(us, True{}, False{}, move_filled(ts, p, dy, f)) : {bottom(_) == to : Nat}
      %Equal.sym(Nat, bottom(up_bounds(B.bounds(us), True{}, False{})), bottom(B.bounds(us)),
        bottom_up(B.bounds(us), True{}, False{})) : {_ == to : Nat}
      %Equal.sym(Nat, bottom(B.bounds(us)), Nat.add(dy, bottom(B.bounds(ts))), move_bottom(p, dy, ts, f)) :
        {_ == to : Nat}
      {==}

def cancel(+a: Nat, -b: Nat, e: {a == Nat.add(a, b) : Nat}) -> {b == 0n : Nat}:
  Equal.sym(Nat, 0n, b, A.add_cancel_l(a, 0n, b,
    %Equal.sym(Nat, Nat.add(a, 0n), a, A.add_zero(a)) : {_ == Nat.add(a, b) : Nat}
    e))

def tiles_filled(d: B.Design, q: Rate.Request, e: Yes(B.ports_ok(d, q))) -> Yes(filled(B.tiles_of(d))):
  match d:
    case B.Design{B.Layout{+w, +h, ts}, +ins, +os, +gs}:
      match ts:
        case Nil{}:
          %ports_nil(w, h, ins, os, gs, q) : {_ == True{} : Bool}
          e
        case Con{t, r}:
          {==}

def back_filled(ts: +List<B.Tile>, +dx: Nat, +dy: Nat, f: Yes(filled(ts))) -> Yes(filled(back_tiles(ts, dx, dy))):
  match ts:
    case Nil{}:
      f
    case Con{t, r}:
      {==}

def origin_filled(d: B.Design, +dx: Nat, +dy: Nat, f: Yes(filled(B.tiles_of(d)))) ->
    Yes(filled(B.tiles_of(back(d, dx, dy)))):
  match d:
    case B.Design{B.Layout{w, h, ts}, ins, os, gs}:
      back_filled(ts, dx, dy, f)

def tiles_move(d: B.Design, +dx: Nat, +dy: Nat) ->
    {B.tiles_of(move(d, dx, dy)) == move_tiles(B.tiles_of(d), dx, dy) : +List<B.Tile>}:
  match d:
    case B.Design{B.Layout{w, h, ts}, ins, os, gs}:
      {==}

law origin_corner:
  for +d: B.Design
  for +q: Rate.Request
  for +e: Yes(B.ports_ok(d, q))
  for +f: Yes(all_linked(B.tiles_of(d), B.tiles_of(d)))
  {corner_x(to_origin(d)) == 0n : Nat} & {corner_y(to_origin(d)) == 0n : Nat}

def origin_corner(d, q, e, f):
  +o = to_origin(d)
  +dx = corner_x(d)
  +dy = corner_y(d)
  +fo = {origin_filled(d, dx, dy, tiles_filled(d, q, e)) : Yes(filled(B.tiles_of(o)))}
  (cancel(dx, corner_x(o),
     %move_left(dx, dy, B.tiles_of(o), fo) : {dx == _ : Nat}
     %tiles_move(o, dx, dy) : {dx == left(B.bounds(_)) : Nat}
     %Equal.sym(B.Design, move(o, dx, dy), d, origin_back(d, q, e, f)) : {dx == corner_x(_) : Nat}
     {==}),
   cancel(dy, corner_y(o),
     %move_bottom(dx, dy, B.tiles_of(o), fo) : {dy == _ : Nat}
     %tiles_move(o, dx, dy) : {dy == bottom(B.bounds(_)) : Nat}
     %Equal.sym(B.Design, move(o, dx, dy), d, origin_back(d, q, e, f)) : {dy == corner_y(_) : Nat}
     {==}))

# ---- Any file, at the origin ----

# What the player builds from file l, with ports and grid chosen for it.
def pasted(l: B.Layout, ins: +List<Ports.Inlet>, os: +List<Ports.Outlet>, gs: +List<Game.Link>) -> B.Design:
  B.Design{built(l), ins, os, gs}

def pasted_tiles(l: B.Layout, ins: +List<Ports.Inlet>, os: +List<Ports.Outlet>, gs: +List<Game.Link>) ->
    {B.tiles_of(pasted(l, ins, os, gs)) == tiles(built(l)) : +List<B.Tile>}:
  match l:
    case B.Layout{w, h, ts}:
      {==}

def pasted_linked(+l: B.Layout, +ins: +List<Ports.Inlet>, +os: +List<Ports.Outlet>, +gs: +List<Game.Link>) ->
    Yes(all_linked(B.tiles_of(pasted(l, ins, os, gs)), B.tiles_of(pasted(l, ins, os, gs)))):
  %Equal.sym(+List<B.Tile>, B.tiles_of(pasted(l, ins, os, gs)), tiles(built(l)), pasted_tiles(l, ins, os, gs)) :
    {all_linked(_, _) == True{} : Bool}
  built_linked(l)

# So a rival's file, however it overlaps and wherever it lies, can be taken to
# stand at the origin.
law pasted_works:
  for +q: Rate.Request
  for +l: B.Layout
  for +ins: +List<Ports.Inlet>
  for +os: +List<Ports.Outlet>
  for +gs: +List<Game.Link>
  for +n: Nat
  for w: L.works(q, pasted(l, ins, os, gs), n)
  L.works(q, to_origin(pasted(l, ins, os, gs)), n)

def pasted_works(q, l, ins, os, gs, n, w):
  origin_works(q, pasted(l, ins, os, gs), n, pasted_linked(l, ins, os, gs), w)

law pasted_area:
  for +l: B.Layout
  for +ins: +List<Ports.Inlet>
  for +os: +List<Ports.Outlet>
  for +gs: +List<Game.Link>
  Yes(Nat.is_le(area(layout(to_origin(pasted(l, ins, os, gs)))), area(l)))

def pasted_area(l, ins, os, gs):
  +d = pasted(l, ins, os, gs)
  %Equal.sym(Nat, area(layout(to_origin(d))), area(built(l)), origin_area(d)) :
    {Nat.is_le(_, area(l)) == True{} : Bool}
  built_area(l)

law pasted_cost:
  for +l: B.Layout
  for +ins: +List<Ports.Inlet>
  for +os: +List<Ports.Outlet>
  for +gs: +List<Game.Link>
  Yes(Nat.is_le(cost(layout(to_origin(pasted(l, ins, os, gs)))), cost(l)))

def pasted_cost(l, ins, os, gs):
  +d = pasted(l, ins, os, gs)
  %Equal.sym(Nat, cost(layout(to_origin(d))), cost(built(l)), origin_cost(d)) :
    {Nat.is_le(_, cost(l)) == True{} : Bool}
  built_cost(l)
