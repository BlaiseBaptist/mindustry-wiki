import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./LastCanon.bend as K
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# What the stored links of a print do: they say which bridge or phase conveyor is linked to which, and what has power. So two prints with
# the same blocks, the same ports and the same linked pairs start and run alike once the power is given, whatever else their links say
# (a link that leads nowhere, a link kept by a gate or a router, the links of the nodes). For prints without plastanium conveyors.

def Yes(b: Bool) -> Data:
  M.Yes(b)

# The tile without its links.
def cut(t: B.Tile) -> B.Tile:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      B.Tile{b, x, y, r, i, None{}, Nil{}}

def cuts(ts: +List<B.Tile>) -> +List<B.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      cut(t) <> cuts(r)

def cut_spot(s: Maybe<&2, B.Spot>) -> Maybe<&2, B.Spot>:
  match s:
    case None{}:
      None{}
    case Some{B.Spot{k, t}}:
      Some{B.Spot{k, cut(t)}}

def cut_maybe(t: Maybe<&2, B.Tile>) -> Maybe<&2, B.Tile>:
  match t:
    case None{}:
      None{}
    case Some{u}:
      Some{cut(u)}

# ---- What looks at blocks and places only ----

def covers_cut(t: B.Tile, +x: Nat, +y: Nat) -> {B.covers(t, x, y) == B.covers(cut(t), x, y) : Bool}:
  match t:
    case B.Tile{b, tx, ty, r, i, to, ls}:
      {==}

def hit_cut(yes: Bool, k: Nat, t: B.Tile, -f: Maybe<&2, B.Spot>, -g: Maybe<&2, B.Spot>, e: {cut_spot(f) == g : Maybe<&2, B.Spot>}) -> {cut_spot(B.hit(yes, k, t, u => f)) == B.hit(yes, k, cut(t), u => g) : Maybe<&2, B.Spot>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      e

def find_cut(ts: +List<B.Tile>, +k: Nat, +x: Nat, +y: Nat) -> {cut_spot(B.find(ts, k, x, y)) == B.find(cuts(ts), k, x, y) : Maybe<&2, B.Spot>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %covers_cut(t, x, y) : {cut_spot(B.find(t <> r, k, x, y)) == B.hit(_, k, cut(t), u => B.find(cuts(r), 1n+k, x, y)) : Maybe<&2, B.Spot>}
      hit_cut(B.covers(t, x, y), k, t, B.find(r, 1n+k, x, y), B.find(cuts(r), 1n+k, x, y), find_cut(r, 1n+k, x, y))

def touching_cut(p: B.Tile, q: B.Tile) -> {B.touching(p, q) == B.touching(cut(p), cut(q)) : Maybe<&2, Game.Rot>}:
  match p q:
    case B.Tile{b, x, y, r, i, to, ls} B.Tile{b2, x2, y2, r2, i2, to2, ls2}:
      {==}

def near_cut(qs: +List<B.Tile>, +k: Nat, +p: B.Tile) -> {B.near(qs, k, p) == B.near(cuts(qs), k, cut(p)) : +List<B.Way>}:
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      %touching_cut(p, q) : {B.near(q <> r, k, p) == B.way_if(_, k, B.near(cuts(r), 1n+k, cut(p))) : +List<B.Way>}
      %near_cut(r, 1n+k, p) : {B.near(q <> r, k, p) == B.way_if(B.touching(p, q), k, _) : +List<B.Way>}
      {==}

def block_cut(t: B.Tile) -> {B.block_of(t) == B.block_of(cut(t)) : B.Block}:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      {==}

def rot_cut(t: B.Tile) -> {B.rot_of(t) == B.rot_of(cut(t)) : Game.Rot}:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      {==}

def set_cut(t: B.Tile) -> {B.set_of(t) == B.set_of(cut(t)) : Maybe<&2, M.Item>}:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      {==}

def cells_cut(qs: +List<B.Tile>, +k: Nat, +ps: +List<B.Tile>, +orders: +List<B.Row>, +used: +List<B.Row>) -> {B.cells(qs, k, ps, orders, used) == B.cells(cuts(qs), k, cuts(ps), orders, used) : +List<B.Cell>}:
  match qs:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +was = B.cells(t <> r, k, ps, orders, used)
      +more = B.cells(cuts(r), 1n+k, cuts(ps), orders, used)
      %near_cut(ps, 0n, t) : {was == B.fresh(B.block_of(cut(t)), B.rot_of(cut(t)), B.permute(B.row_at(orders, k), _), B.row_at(used, k)) <> more : +List<B.Cell>}
      +ws = B.permute(B.row_at(orders, k), B.near(ps, 0n, t))
      %block_cut(t) : {was == B.fresh(_, B.rot_of(cut(t)), ws, B.row_at(used, k)) <> more : +List<B.Cell>}
      %rot_cut(t) : {was == B.fresh(B.block_of(t), _, ws, B.row_at(used, k)) <> more : +List<B.Cell>}
      %cells_cut(r, 1n+k, ps, orders, used) : {was == B.fresh(B.block_of(t), B.rot_of(t), ws, B.row_at(used, k)) <> _ : +List<B.Cell>}
      {==}

def order_cut(ps: +List<B.Tile>, +k: Nat) -> {B.order(ps, k) == B.order(cuts(ps), k) : +List<Nat>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %block_cut(t) : {B.order(t <> r, k) == B.cons_nat(B.updates(_), k, B.order(cuts(r), 1n+k)) : +List<Nat>}
      %order_cut(r, 1n+k) : {B.order(t <> r, k) == B.cons_nat(B.updates(B.block_of(t)), k, _) : +List<Nat>}
      {==}

def tray_tile_cut(t: Maybe<&2, B.Tile>) -> {B.tray_tile(t) == B.tray_tile(cut_maybe(t)) : Bool}:
  match t:
    case None{}:
      {==}
    case Some{B.Tile{b, x, y, r, i, to, ls}}:
      {==}

def has_tray_cut(ps: +List<B.Tile>) -> {B.has_tray(ps) == B.has_tray(cuts(ps)) : Bool}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %tray_tile_cut(Some{t}) : {B.has_tray(t <> r) == Bool.or(_, B.has_tray(cuts(r))) : Bool}
      %has_tray_cut(r) : {B.has_tray(t <> r) == Bool.or(B.tray_tile(Some{t}), _) : Bool}
      {==}

def get_cut(ps: +List<B.Tile>, k: Nat) -> {cut_maybe(List.get(&2, B.Tile, ps, k)) == List.get(&2, B.Tile, cuts(ps), k) : Maybe<&2, B.Tile>}:
  match ps k:
    case Nil{} k:
      {==}
    case Con{t, r} 0n:
      {==}
    case Con{t, r} 1n+p:
      get_cut(r, p)

def tile_at_cut(+ps: +List<B.Tile>, k: Maybe<&2, Nat>) -> {cut_maybe(B.tile_at(ps, k)) == B.tile_at(cuts(ps), k) : Maybe<&2, B.Tile>}:
  match k:
    case None{}:
      {==}
    case Some{i}:
      get_cut(ps, i)

def facing_cut(t: Maybe<&2, B.Tile>, rot: Game.Rot) -> {B.belt_facing(t, rot) == B.belt_facing(cut_maybe(t), rot) : Bool}:
  match t:
    case None{}:
      {==}
    case Some{B.Tile{b, x, y, r, i, to, ls}}:
      {==}

def track_cut(speed: U32, armored: Bool, +rot: Game.Rot, +front: Maybe<&2, Nat>, +ps: +List<B.Tile>) -> {B.track(speed, armored, rot, front, ps) == B.track(speed, armored, rot, front, cuts(ps)) : B.Part}:
  +was = B.track(speed, armored, rot, front, ps)
  %tile_at_cut(ps, front) : {was == B.Track{speed, armored, rot, front, B.belt_facing(_, rot)} : B.Part}
  %facing_cut(B.tile_at(ps, front), rot) : {was == B.Track{speed, armored, rot, front, _} : B.Part}
  {==}

# ---- The blocks compiled, with the linked pairs given ----

# Where each bridge or phase conveyor hands on to.
def ways(ts: +List<B.Tile>, +ps: +List<B.Tile>) -> +List<Maybe<&2, B.Way>>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      B.link_way(ps, t) <> ways(r, ps)

def any_way(vs: +List<Maybe<&2, B.Way>>, +i: Nat, +d: Game.Rot) -> Bool:
  match vs:
    case Nil{}:
      False{}
    case Con{v, r}:
      B.comes(v, i, d) || any_way(r, i, d)

def comes_way(ts: +List<B.Tile>, +ps: +List<B.Tile>, +i: Nat, +d: Game.Rot) -> {B.any_comes(ts, ps, i, d) == any_way(ways(ts, ps), i, d) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      Equal.cong(Bool, Bool, z => B.comes(B.link_way(ps, t), i, d) || z, B.any_comes(r, ps, i, d), any_way(ways(r, ps), i, d), comes_way(r, ps, i, d))

def way_sides(+vs: +List<Maybe<&2, B.Way>>, +i: Nat) -> B.Sides:
  B.Sides{Bool.not(any_way(vs, i, Game.East{})), Bool.not(any_way(vs, i, Game.North{})), Bool.not(any_way(vs, i, Game.West{})), Bool.not(any_way(vs, i, Game.South{}))}

def sides_way(+ps: +List<B.Tile>, +i: Nat) -> {B.open_sides(ps, i) == way_sides(ways(ps, ps), i) : B.Sides}:
  +vs = {ways(ps, ps) : +List<Maybe<&2, B.Way>>}
  +was = B.open_sides(ps, i)
  %comes_way(ps, ps, i, Game.East{}) : {was == B.Sides{Bool.not(_), Bool.not(any_way(vs, i, Game.North{})), Bool.not(any_way(vs, i, Game.West{})), Bool.not(any_way(vs, i, Game.South{}))} : B.Sides}
  %comes_way(ps, ps, i, Game.North{}) : {was == B.Sides{Bool.not(B.any_comes(ps, ps, i, Game.East{})), Bool.not(_), Bool.not(any_way(vs, i, Game.West{})), Bool.not(any_way(vs, i, Game.South{}))} : B.Sides}
  %comes_way(ps, ps, i, Game.West{}) : {was == B.Sides{Bool.not(B.any_comes(ps, ps, i, Game.East{})), Bool.not(B.any_comes(ps, ps, i, Game.North{})), Bool.not(_), Bool.not(any_way(vs, i, Game.South{}))} : B.Sides}
  %comes_way(ps, ps, i, Game.South{}) : {was == B.Sides{Bool.not(B.any_comes(ps, ps, i, Game.East{})), Bool.not(B.any_comes(ps, ps, i, Game.North{})), Bool.not(B.any_comes(ps, ps, i, Game.West{})), Bool.not(_)} : B.Sides}
  {==}

def nobody() -> B.Tile:
  B.Tile{B.Void{}, 0n, 0n, Game.East{}, None{}, None{}, Nil{}}

def part_way(b: B.Block, +rot: Game.Rot, item: Maybe<&2, M.Item>, v: Maybe<&2, B.Way>, +vs: +List<Maybe<&2, B.Way>>, +ps: +List<B.Tile>, +i: Nat, on: Bool, +ws: +List<B.Way>) -> B.Part:
  match b:
    case B.Bridge{}:
      B.Span{False{}, on, v, way_sides(vs, i), ws}
    case B.Phase{}:
      B.Span{True{}, on, v, way_sides(vs, i), ws}
    case +o:
      B.part_of(o, rot, item, nobody(), M.Nominal{}, ps, i, on, ws)

def parts_way(ts: +List<B.Tile>, us: +List<Maybe<&2, B.Way>>, +k: Nat, +ps: +List<B.Tile>, +vs: +List<Maybe<&2, B.Way>>, +on: +List<Bool>, +orders: +List<B.Row>) -> +List<B.Part>:
  match ts us:
    case Con{+t, r} Con{v, s}:
      part_way(B.block_of(t), B.rot_of(t), B.set_of(t), v, vs, ps, k, B.bool_at(on, k), B.permute(B.row_at(orders, k), B.near(ps, 0n, t))) <> parts_way(r, s, 1n+k, ps, vs, on, orders)
    case Nil{} us:
      Nil{}
    case Con{t, r} Nil{}:
      Nil{}

def part_is(b: B.Block, +rot: Game.Rot, +item: Maybe<&2, M.Item>, +t: B.Tile, +ps: +List<B.Tile>, +i: Nat, +on: Bool, +ws: +List<B.Way>) ->
    {B.part_of(b, rot, item, t, M.Nominal{}, ps, i, on, ws) == part_way(b, rot, item, B.link_way(ps, t), ways(ps, ps), cuts(ps), i, on, ws) : B.Part}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      track_cut(18790482, False{}, rot, B.pick4(B.four(ws), rot), ps)
    case B.Titanium{}:
      track_cut(43003360, False{}, rot, B.pick4(B.four(ws), rot), ps)
    case B.Armored{}:
      track_cut(43003360, True{}, rot, B.pick4(B.four(ws), rot), ps)
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      Equal.cong(B.Sides, B.Part, z => B.Span{False{}, on, B.link_way(ps, t), z, ws}, B.open_sides(ps, i), way_sides(ways(ps, ps), i), sides_way(ps, i))
    case B.Phase{}:
      Equal.cong(B.Sides, B.Part, z => B.Span{True{}, on, B.link_way(ps, t), z, ws}, B.open_sides(ps, i), way_sides(ways(ps, ps), i), sides_way(ps, i))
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

def parts_is(ts: +List<B.Tile>, +k: Nat, +ps: +List<B.Tile>, +on: +List<Bool>, +os: +List<B.Row>) -> {B.parts(ts, k, ps, M.Nominal{}, on, os) == parts_way(cuts(ts), ways(ts, ps), k, cuts(ps), ways(ps, ps), on, os) : +List<B.Part>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +was = B.parts(t <> r, k, ps, M.Nominal{}, on, os)
      +cs = {cuts(ps) : +List<B.Tile>}
      +vs = {ways(ps, ps) : +List<Maybe<&2, B.Way>>}
      +v = {B.link_way(ps, t) : Maybe<&2, B.Way>}
      +o = {B.bool_at(on, k) : Bool}
      +more = {parts_way(cuts(r), ways(r, ps), 1n+k, cs, vs, on, os) : +List<B.Part>}
      %near_cut(ps, 0n, t) : {was == part_way(B.block_of(cut(t)), B.rot_of(cut(t)), B.set_of(cut(t)), v, vs, cs, k, o, B.permute(B.row_at(os, k), _)) <> more : +List<B.Part>}
      +ws = {B.permute(B.row_at(os, k), B.near(ps, 0n, t)) : +List<B.Way>}
      %block_cut(t) : {was == part_way(_, B.rot_of(cut(t)), B.set_of(cut(t)), v, vs, cs, k, o, ws) <> more : +List<B.Part>}
      %rot_cut(t) : {was == part_way(B.block_of(t), _, B.set_of(cut(t)), v, vs, cs, k, o, ws) <> more : +List<B.Part>}
      %set_cut(t) : {was == part_way(B.block_of(t), B.rot_of(t), _, v, vs, cs, k, o, ws) <> more : +List<B.Part>}
      %part_is(B.block_of(t), B.rot_of(t), B.set_of(t), t, ps, k, o, ws) : {was == _ <> more : +List<B.Part>}
      %parts_is(r, 1n+k, ps, on, os) : {was == B.part_of(B.block_of(t), B.rot_of(t), B.set_of(t), t, M.Nominal{}, ps, k, o, ws) <> _ : +List<B.Part>}
      {==}

# ---- The whole print ----

# The print at the start from its blocks without links, the linked pairs, the feeds and the power.
def built(+cs: +List<B.Tile>, +vs: +List<Maybe<&2, B.Way>>, +feeds: +List<B.Feed>, +on: +List<Bool>, l: B.Luck) -> B.Live:
  match l:
    case B.Luck{+orders, +used}:
      B.Live{B.Plant{parts_way(cs, vs, 0n, cs, vs, on, orders), feeds}, B.State{B.cells(cs, 0n, cs, orders, used), B.order(cs, 0n), B.zeros(feeds), 0n, False{}, False{}}}

def feeds_in(s: B.Site) -> +List<B.Feed>:
  match s:
    case B.Site{places, feeds, nodes, own}:
      feeds

def trays_none(b: Bool, +e: {b == False{} : Bool}, +ps: +List<B.Part>, +places: +List<B.Tile>, +orders: +List<B.Row>) -> {B.trays(b, ps, places, orders) == ps : +List<B.Part>}:
  match b:
    case True{}:
      Empty.absurd({B.trays(True{}, ps, places, orders) == ps : +List<B.Part>}, K.clash_t(e))
    case False{}:
      {==}

def fresh_built(s: B.Site, +on: +List<Bool>, l: B.Luck, +no: {B.has_tray(B.places_of(s)) == False{} : Bool}) ->
    {B.Live{K.wired(s, on, l), B.start(s, l, False{})} == built(cuts(B.places_of(s)), ways(B.places_of(s), B.places_of(s)), feeds_in(s), on, l) : B.Live}:
  match s l:
    case B.Site{+ps, +feeds, +nodes, +own} B.Luck{+orders, +used}:
      +was = {B.Live{K.wired(B.Site{ps, feeds, nodes, own}, on, B.Luck{orders, used}), B.start(B.Site{ps, feeds, nodes, own}, B.Luck{orders, used}, False{})} : B.Live}
      +cs = {cuts(ps) : +List<B.Tile>}
      %order_cut(ps, 0n) : {was == B.Live{B.Plant{parts_way(cs, ways(ps, ps), 0n, cs, ways(ps, ps), on, orders), feeds}, B.State{B.cells(cs, 0n, cs, orders, used), _, B.zeros(feeds), 0n, False{}, False{}}} : B.Live}
      %cells_cut(ps, 0n, ps, orders, used) : {was == B.Live{B.Plant{parts_way(cs, ways(ps, ps), 0n, cs, ways(ps, ps), on, orders), feeds}, B.State{_, B.order(ps, 0n), B.zeros(feeds), 0n, False{}, False{}}} : B.Live}
      +st = {B.State{B.cells(ps, 0n, ps, orders, used), B.order(ps, 0n), B.zeros(feeds), 0n, False{}, False{}} : B.State}
      %parts_is(ps, 0n, ps, on, orders) : {was == B.Live{B.Plant{_, feeds}, st} : B.Live}
      %Equal.sym(+List<B.Part>, B.parts(ps, 0n, ps, M.Nominal{}, on, orders), K.parts(ps, 0n, ps, on, orders), K.parts_same(ps, 0n, ps, on, orders)) : {was == B.Live{B.Plant{_, feeds}, st} : B.Live}
      Equal.cong(+List<B.Part>, B.Live, z => B.Live{B.Plant{z, feeds}, st}, B.trays(B.has_tray(ps), K.parts(ps, 0n, ps, on, orders), ps, orders), K.parts(ps, 0n, ps, on, orders), trays_none(B.has_tray(ps), no, K.parts(ps, 0n, ps, on, orders), ps, orders))

# ---- The site, from the tiles without links ----

# No inlet enters a bridge or phase conveyor, where a link decides what stands outside.
def dry_spot(s: Maybe<&2, B.Spot>) -> Bool:
  match s:
    case None{}:
      True{}
    case Some{B.Spot{k, t}}:
      Bool.not(K.bridges(B.block_of(t)))

def dry(ins: +List<P.Inlet>, +ts: +List<B.Tile>) -> Bool:
  match ins:
    case Nil{}:
      True{}
    case Con{P.Inlet{x, y, from, item, rate}, r}:
      dry_spot(B.find(ts, 0n, 4n+x, 4n+y)) && dry(r, ts)

def kind_cut(s: Maybe<&2, B.Spot>, +from: Game.Rot, +rate: Rate.Rate, +h: Yes(dry_spot(s))) -> {B.entry_kind(s, from, rate) == B.entry_kind(cut_spot(s), from, rate) : B.Entry}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{+k, B.Tile{b, +x, +y, +r, +i, +to, +ls}}}:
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
          Empty.absurd({B.entry_kind(Some{B.Spot{k, B.Tile{B.Bridge{}, x, y, r, i, to, ls}}}, from, rate) == B.entry_kind(Some{B.Spot{k, B.Tile{B.Bridge{}, x, y, r, i, None{}, Nil{}}}}, from, rate) : B.Entry}, M.clash(h))
        case B.Phase{}:
          Empty.absurd({B.entry_kind(Some{B.Spot{k, B.Tile{B.Phase{}, x, y, r, i, to, ls}}}, from, rate) == B.entry_kind(Some{B.Spot{k, B.Tile{B.Phase{}, x, y, r, i, None{}, Nil{}}}}, from, rate) : B.Entry}, M.clash(h))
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

def index_cut(s: Maybe<&2, B.Spot>) -> {B.spot_index(s) == B.spot_index(cut_spot(s)) : Maybe<&2, Nat>}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, t}}:
      {==}

def led_cut(e: B.Entry, +s: Maybe<&2, B.Spot>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate) -> {B.led(e, s, k, x, y, from, item, rate) == B.led(e, cut_spot(s), k, x, y, from, item, rate) : B.Led}:
  match e:
    case B.Direct{}:
      Equal.cong(Maybe<&2, Nat>, B.Led, z => B.Led{None{}, B.Lead{item, z, B.ahead(x, y, from, 1n), B.back(from), rate}, False{}}, B.spot_index(s), B.spot_index(cut_spot(s)), index_cut(s))
    case B.Pushed{b}:
      {==}
    case B.Beamed{b}:
      {==}

def one(+s: Maybe<&2, B.Spot>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, item: M.Item, +rate: Rate.Rate) -> B.Led:
  B.led(B.entry_kind(s, from, rate), s, k, x, y, from, item, rate)

def one_cut(+s: Maybe<&2, B.Spot>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate, +h: Yes(dry_spot(s))) -> {one(s, k, x, y, from, item, rate) == one(cut_spot(s), k, x, y, from, item, rate) : B.Led}:
  %kind_cut(s, from, rate, h) : {one(s, k, x, y, from, item, rate) == B.led(_, cut_spot(s), k, x, y, from, item, rate) : B.Led}
  led_cut(B.entry_kind(s, from, rate), s, k, x, y, from, item, rate)

def leads_cut(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +k: Nat, +h: Yes(dry(ins, ts))) -> {B.leads(ins, ts, k) == B.leads(ins, cuts(ts), k) : B.Leads}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +r}:
      +s = {B.find(ts, 0n, 4n+x, 4n+y) : Maybe<&2, B.Spot>}
      +was = {B.leads(P.Inlet{x, y, from, item, rate} <> r, ts, k) : B.Leads}
      +cs = {cuts(ts) : +List<B.Tile>}
      %find_cut(ts, 0n, 4n+x, 4n+y) : {was == B.join(one(_, k, 4n+x, 4n+y, from, item, rate), k, B.leads(r, cs, B.next(one(_, k, 4n+x, 4n+y, from, item, rate), k))) : B.Leads}
      %one_cut(s, k, 4n+x, 4n+y, from, item, rate, M.left(dry_spot(s), dry(r, ts), h)) : {was == B.join(_, k, B.leads(r, cs, B.next(_, k))) : B.Leads}
      +l = {one(s, k, 4n+x, 4n+y, from, item, rate) : B.Led}
      %leads_cut(r, ts, B.next(l, k), M.right(dry_spot(s), dry(r, ts), h)) : {was == B.join(l, k, _) : B.Leads}
      {==}

def faces_cut(s: Maybe<&2, B.Spot>, +dir: Game.Rot) -> {B.faces_out(s, dir) == B.faces_out(cut_spot(s), dir) : Bool}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{b, x, y, r, i, to, ls}}}:
      {==}

def drains_cut(outs: +List<P.Outlet>, +ts: +List<B.Tile>) -> {B.drains(outs, ts) == B.drains(outs, cuts(ts)) : B.Drains}:
  match outs:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +dir}, +r}:
      +was = {B.drains(P.Outlet{x, y, dir} <> r, ts) : B.Drains}
      %drains_cut(r, ts) : {was == B.drain(B.faces_out(B.find(cuts(ts), 0n, 4n+x, 4n+y), dir), 4n+x, 4n+y, dir, _) : B.Drains}
      %find_cut(ts, 0n, 4n+x, 4n+y) : {was == B.drain(B.faces_out(_, dir), 4n+x, 4n+y, dir, B.drains(r, ts)) : B.Drains}
      %faces_cut(B.find(ts, 0n, 4n+x, 4n+y), dir) : {was == B.drain(_, 4n+x, 4n+y, dir, B.drains(r, ts)) : B.Drains}
      {==}

def len_cut(ts: +List<B.Tile>) -> {B.tlen(ts) == B.tlen(cuts(ts)) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{t, +r}:
      Equal.cong(Nat, Nat, z => 1n+z, B.tlen(r), B.tlen(cuts(r)), len_cut(r))

def shift_cut(ts: +List<B.Tile>) -> {cuts(B.shift(ts)) == B.shift(cuts(ts)) : +List<B.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +x, +y, +r, +i, +to, +ls}, +s}:
      Equal.cong(+List<B.Tile>, +List<B.Tile>, z => B.Tile{b, 4n+x, 4n+y, r, i, None{}, Nil{}} <> z, cuts(B.shift(s)), B.shift(cuts(s)), shift_cut(s))

def cat(a: +List<B.Tile>, b: +List<B.Tile>) -> +List<B.Tile>:
  List.append(&2, B.Tile, a, b)

def cat_cut(a: +List<B.Tile>, +b: +List<B.Tile>) -> {cuts(cat(a, b)) == cat(cuts(a), cuts(b)) : +List<B.Tile>}:
  match a:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      Equal.cong(+List<B.Tile>, +List<B.Tile>, z => cut(t) <> z, cuts(cat(r, b)), cat(cuts(r), cuts(b)), cat_cut(r, b))

# The belts and bridges outside.
def outer(+ld: B.Leads, +dr: B.Drains) -> +List<B.Tile>:
  cat(B.extra_of(ld), cat(B.drain_extra(dr), cat(B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr))))

def fed(+n: Nat, +ld: B.Leads, +dr: B.Drains) -> +List<B.Feed>:
  B.feeds_of(B.grouped(B.leads_of(ld)), Nat.add(n, Nat.add(B.tlen(B.extra_of(ld)), B.tlen(B.drain_extra(dr)))))

# cs: the tiles without their links, at their places on the site.
def ground_of(+cs: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> +List<B.Tile>:
  cat(cs, cuts(outer(B.leads(ins, cs, B.tlen(cs)), B.drains(outs, cs))))

def fed_of(+cs: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>) -> +List<B.Feed>:
  fed(B.tlen(cs), B.leads(ins, cs, B.tlen(cs)), B.drains(outs, cs))

def ins_cut(+ins: +List<P.Inlet>, +ts: +List<B.Tile>, +h: Yes(dry(ins, ts))) -> {B.leads(ins, ts, B.tlen(ts)) == B.leads(ins, cuts(ts), B.tlen(cuts(ts))) : B.Leads}:
  %len_cut(ts) : {B.leads(ins, ts, B.tlen(ts)) == B.leads(ins, cuts(ts), _) : B.Leads}
  leads_cut(ins, ts, B.tlen(ts), h)

def places_cut(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gr: +List<Game.Link>, +y: Yes(dry(ins, B.shift(tiles)))) ->
    {cuts(B.places_of(B.site(B.Design{B.Layout{w, h, tiles}, ins, outs, gr}))) == ground_of(B.shift(cuts(tiles)), ins, outs) : +List<B.Tile>}:
  +ts = {B.shift(tiles) : +List<B.Tile>}
  +ld = {B.leads(ins, ts, B.tlen(ts)) : B.Leads}
  +dr = {B.drains(outs, ts) : B.Drains}
  +was = {cuts(B.places_of(B.site(B.Design{B.Layout{w, h, tiles}, ins, outs, gr}))) : +List<B.Tile>}
  %shift_cut(tiles) : {was == ground_of(_, ins, outs) : +List<B.Tile>}
  %ins_cut(ins, ts, y) : {was == cat(cuts(ts), cuts(outer(_, B.drains(outs, cuts(ts))))) : +List<B.Tile>}
  %drains_cut(outs, ts) : {was == cat(cuts(ts), cuts(outer(ld, _))) : +List<B.Tile>}
  cat_cut(ts, outer(ld, dr))

def feeds_cut(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gr: +List<Game.Link>, +y: Yes(dry(ins, B.shift(tiles)))) ->
    {feeds_in(B.site(B.Design{B.Layout{w, h, tiles}, ins, outs, gr})) == fed_of(B.shift(cuts(tiles)), ins, outs) : +List<B.Feed>}:
  +ts = {B.shift(tiles) : +List<B.Tile>}
  +ld = {B.leads(ins, ts, B.tlen(ts)) : B.Leads}
  +was = {feeds_in(B.site(B.Design{B.Layout{w, h, tiles}, ins, outs, gr})) : +List<B.Feed>}
  %shift_cut(tiles) : {was == fed_of(_, ins, outs) : +List<B.Feed>}
  %ins_cut(ins, ts, y) : {was == fed(B.tlen(cuts(ts)), _, B.drains(outs, cuts(ts))) : +List<B.Feed>}
  %drains_cut(outs, ts) : {was == fed(B.tlen(cuts(ts)), ld, _) : +List<B.Feed>}
  %len_cut(ts) : {was == fed(_, ld, B.drains(outs, ts)) : +List<B.Feed>}
  {==}

# The linked pairs of a print.
def pairs(+d: B.Design) -> +List<Maybe<&2, B.Way>>:
  ways(B.places_of(B.site(d)), B.places_of(B.site(d)))

def made(+cs: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +vs: +List<Maybe<&2, B.Way>>, +on: +List<Bool>, +l: B.Luck) -> B.Live:
  built(ground_of(cs, ins, outs), vs, fed_of(cs, ins, outs), on, l)

# A print with that power at the start, from its tiles without links and its linked pairs.
def fresh_made(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gr: +List<Game.Link>, +on: +List<Bool>, +l: B.Luck, +y: Yes(dry(ins, B.shift(tiles))),
    +no: {B.has_tray(ground_of(B.shift(cuts(tiles)), ins, outs)) == False{} : Bool}) ->
    {K.fresh(B.Design{B.Layout{w, h, tiles}, ins, outs, gr}, on, l) == made(B.shift(cuts(tiles)), ins, outs, pairs(B.Design{B.Layout{w, h, tiles}, ins, outs, gr}), on, l) : B.Live}:
  +d = {B.Design{B.Layout{w, h, tiles}, ins, outs, gr} : B.Design}
  +cs = {B.shift(cuts(tiles)) : +List<B.Tile>}
  +ps = {B.places_of(B.site(d)) : +List<B.Tile>}
  +e = {places_cut(w, h, tiles, ins, outs, gr, y) : {cuts(ps) == ground_of(cs, ins, outs) : +List<B.Tile>}}
  %e : {K.fresh(d, on, l) == built(_, pairs(d), fed_of(cs, ins, outs), on, l) : B.Live}
  %feeds_cut(w, h, tiles, ins, outs, gr, y) : {K.fresh(d, on, l) == built(cuts(ps), pairs(d), _, on, l) : B.Live}
  fresh_built(B.site(d), on, l, Equal.trans(Bool, B.has_tray(ps), B.has_tray(cuts(ps)), False{}, has_tray_cut(ps), Equal.trans(Bool, B.has_tray(cuts(ps)), B.has_tray(ground_of(cs, ins, outs)), False{},
    Equal.cong(+List<B.Tile>, Bool, z => B.has_tray(z), cuts(ps), ground_of(cs, ins, outs), e), no)))

# Two prints that differ in their stored links only, and have the same linked pairs, start alike.
law same_start:
  for +w: Nat
  for +h: Nat
  for +tiles: +List<B.Tile>
  for +tiles2: +List<B.Tile>
  for +ins: +List<P.Inlet>
  for +outs: +List<P.Outlet>
  for +gr: +List<Game.Link>
  for +gr2: +List<Game.Link>
  for +on: +List<Bool>
  for +l: B.Luck
  for +y: Yes(dry(ins, B.shift(tiles)))
  for +y2: Yes(dry(ins, B.shift(tiles2)))
  for +no: {B.has_tray(ground_of(B.shift(cuts(tiles2)), ins, outs)) == False{} : Bool}
  for +same: {cuts(tiles) == cuts(tiles2) : +List<B.Tile>}
  for +pair: {pairs(B.Design{B.Layout{w, h, tiles}, ins, outs, gr}) == pairs(B.Design{B.Layout{w, h, tiles2}, ins, outs, gr2}) : +List<Maybe<&2, B.Way>>}
  {K.fresh(B.Design{B.Layout{w, h, tiles}, ins, outs, gr}, on, l) == K.fresh(B.Design{B.Layout{w, h, tiles2}, ins, outs, gr2}, on, l) : B.Live}

def same_start(w, h, tiles, tiles2, ins, outs, gr, gr2, on, l, y, y2, no, same, pair):
  +d = {B.Design{B.Layout{w, h, tiles}, ins, outs, gr} : B.Design}
  +e = {B.Design{B.Layout{w, h, tiles2}, ins, outs, gr2} : B.Design}
  %Equal.sym(B.Live, K.fresh(e, on, l), made(B.shift(cuts(tiles2)), ins, outs, pairs(e), on, l), fresh_made(w, h, tiles2, ins, outs, gr2, on, l, y2, no)) : {K.fresh(d, on, l) == _ : B.Live}
  +no1 = {Equal.trans(Bool, B.has_tray(ground_of(B.shift(cuts(tiles)), ins, outs)), B.has_tray(ground_of(B.shift(cuts(tiles2)), ins, outs)), False{},
    Equal.cong(+List<B.Tile>, Bool, z => B.has_tray(ground_of(B.shift(z), ins, outs)), cuts(tiles), cuts(tiles2), same), no) : {B.has_tray(ground_of(B.shift(cuts(tiles)), ins, outs)) == False{} : Bool}}
  Equal.trans(B.Live, K.fresh(d, on, l), made(B.shift(cuts(tiles)), ins, outs, pairs(d), on, l), made(B.shift(cuts(tiles2)), ins, outs, pairs(e), on, l),
    fresh_made(w, h, tiles, ins, outs, gr, on, l, y, no1),
    Equal.trans(B.Live, made(B.shift(cuts(tiles)), ins, outs, pairs(d), on, l), made(B.shift(cuts(tiles2)), ins, outs, pairs(d), on, l), made(B.shift(cuts(tiles2)), ins, outs, pairs(e), on, l),
      Equal.cong(+List<B.Tile>, B.Live, z => made(B.shift(z), ins, outs, pairs(d), on, l), cuts(tiles), cuts(tiles2), same),
      Equal.cong(+List<Maybe<&2, B.Way>>, B.Live, z => made(B.shift(cuts(tiles2)), ins, outs, z, on, l), pairs(d), pairs(e), pair)))
