import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Machine.bend as M
import ./Place.bend as Place
import ./Rate.bend as Rate
import ./Repeat.bend as Rep
import ./Runs.bend as Runs
import ./Service.bend as Service

# The tick model under the port rules (PORTS.md): any number of coal inlets,
# sand inlets and silicon outlets, each with its own place and rate, and any
# number of power nodes. Belts, smelters, unloading, update order, rounding
# and the update loop are Machine.bend's own definitions, imported, not copied.
# Only the parts that the old trial fixed are new: the feeds, the sinks, the
# power network, and the state's feed backlogs, now one per inlet.

# ---- Designs ----

# An inlet: the belt at x, y (lower left origin, as in the layout) takes one
# item type from outside the print. from is the direction the items travel as
# they enter, so the feeder stands on the tile before x, y in that direction.
# rate is in items per second, exact.
type Inlet is Data:
  Inlet{x: Nat, y: Nat, from: Game.Rot, item: M.Item, rate: Rate.Rate}

# An outlet: the belt at x, y, pointing dir, out of the print.
type Outlet is Data:
  Outlet{x: Nat, y: Nat, dir: Game.Rot}

# A layout and its ports. grid lists the nodes the outside grid links to.
type Design is Data:
  Design{layout: Game.Layout, inlets: +List<Inlet>, outlets: +List<Outlet>, grid: +List<Game.Link>}

# What a machine is built from.
type Job is Data:
  Job{design: Design, timing: M.Timing}

# ---- The compiled machine ----

# A feed puts its item on belt cell port; side: it enters that belt from the side.
# rate is per tick.
type Feed is Data:
  Feed{port: Maybe<&2, Nat>, side: Bool, item: M.Item, rate: Rate.Rate}

type Plant is Data:
  Plant{parts: +List<M.Part>, feeds: +List<Feed>}

# As Machine's State, with one backlog per feed, in the feeds' order.
type State is Data:
  State{cells: +List<M.Cell>, order: +List<Nat>, levels: +List<Nat>, clock: Nat, fault: Bool}

type After is Data:
  After{state: State, report: M.Report}

type Live is Data:
  Live{plant: Plant, state: State}

# ---- Feeding ----

# Machine's fill, entering from behind or from the side.
def fill.go(n: Nat, +port: Nat, +side: Bool, +unit: Nat, +item: M.Item, f: M.Fill) -> M.Fill:
  match n:
    case 0n:
      f
    case 1n+p:
      match f:
        case M.Fill{+level, count, +w}:
          fill.go(p, port, side, unit, item, M.fed(M.exits(Nat.is_le(unit, level), M.Into{port, side}, item, w),
            level, unit, count, w))

def fill(f: Feed, level: Nat, w: M.Work) -> M.Fill:
  match f:
    case Feed{None{}, side, item, +rate}:
      M.capped(Rate.den(rate), M.Fill{Nat.add(Rate.num(rate), level), 0n, w})
    case Feed{Some{i}, side, item, +rate}:
      M.capped(Rate.den(rate), fill.go(3n, i, side, Rate.den(rate), item,
        M.Fill{Nat.add(Rate.num(rate), level), 0n, w}))

# The feeds so far: their new backlogs, the coal and sand they placed, the work.
type Pour is Data:
  Pour{levels: +List<Nat>, coal: Nat, sand: Nat, work: M.Work}

# a + b, by recursion on b, so that plus(a, 0n) is a.
def plus(a: Nat, b: Nat) -> Nat:
  match b:
    case 0n:
      a
    case 1n+p:
      1n+plus(a, p)

def absorb(f: M.Fill, acc: Pour, item: M.Item) -> Pour:
  match f:
    case M.Fill{level, count, w}:
      match acc:
        case Pour{levels, coal, sand, old}:
          match item:
            case M.Coal{}:
              Pour{List.append(&2, Nat, levels, [level]), plus(count, coal), sand, w}
            case M.Sand{}:
              Pour{List.append(&2, Nat, levels, [level]), coal, plus(count, sand), w}
            case M.Silicon{}:
              Pour{List.append(&2, Nat, levels, [level]), coal, sand, w}

def head0(xs: +List<Nat>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{h, t}:
      h

def tail0(xs: +List<Nat>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{h, t}:
      t

def work_of(p: Pour) -> M.Work:
  match p:
    case Pour{levels, coal, sand, w}:
      w

def item_of(f: Feed) -> M.Item:
  match f:
    case Feed{port, side, item, rate}:
      item

# Each feed in turn, as the trial fed coal then sand.
def pour(feeds: +List<Feed>, +levels: +List<Nat>, +acc: Pour) -> Pour:
  match feeds:
    case Nil{}:
      acc
    case Con{+f, rest}:
      pour(rest, tail0(levels), absorb(fill(f, head0(levels), work_of(acc)), acc, item_of(f)))

# ---- One tick ----

# Every inlet belt carries only its own item (PORTS.md, P3).
def pure_all(feeds: +List<Feed>, +cells: +List<M.Cell>) -> Bool:
  match feeds:
    case Nil{}:
      True{}
    case Con{Feed{port, side, item, rate}, Nil{}}:
      M.port_pure(M.Feed{port, rate}, item, cells)
    case Con{Feed{port, side, item, rate}, rest}:
      M.port_pure(M.Feed{port, rate}, item, cells) && pure_all(rest, cells)

def finish(+fault: Bool, cells: +List<M.Cell>, order: +List<Nat>, levels: +List<Nat>, clock: Nat,
  sold: Nat, coal_in: Nat, sand_in: Nat) -> After:
  After{State{cells, order, levels, clock, fault}, M.Report{M.deliver(fault, sold), coal_in, sand_in}}

def close(feeds: +List<Feed>, p: Pour, clock: Nat, fault: Bool) -> After:
  match p:
    case Pour{levels, coal, sand, w}:
      match w:
        case M.Work{+cells, done, todo, sold, wrong, lost}:
          finish(fault || (lost || (wrong || Bool.not(pure_all(feeds, cells)))),
            cells, List.reverse.go(&2, Nat, done, todo), levels, clock, sold, coal, sand)

# The update loop, as in Machine: four updates per part are enough (never_lost).
def ran(+parts: +List<M.Part>, +clock: Nat, p: Pour) -> Pour:
  match p:
    case Pour{levels, coal, sand, w}:
      Pour{levels, coal, sand, M.run(Nat.mul(4n, List.length(&2, M.Part, parts)), parts, Nat.is_eq(clock, 0n), w)}

def tick(+m: Plant, s: State) -> After:
  match m:
    case Plant{+parts, +feeds}:
      match s:
        case State{cells, order, +levels, clock, fault}:
          +now = M.later(clock)
          close(feeds, ran(parts, now, pour(feeds, levels,
            Pour{Nil{}, 0n, 0n, M.Work{cells, Nil{}, order, 0n, False{}, False{}}})), now, fault)

# ---- The tight box ----

type Bounds is Data:
  Bounds{left: Nat, bottom: Nat, right: Nat, top: Nat}

def last(+x: Nat, b: Game.Block) -> Nat:
  Nat.sub(Nat.add(x, Game.size(b)), 1n)

def bounds.go(tiles: +List<Game.Tile>, b: Bounds) -> Bounds:
  match tiles:
    case Nil{}:
      b
    case Con{Game.Tile{+t, +x, +y, rot, links}, rest}:
      match b:
        case Bounds{left, bottom, right, top}:
          bounds.go(rest, Bounds{Nat.min(left, x), Nat.min(bottom, y), Nat.max(right, last(x, t)),
            Nat.max(top, last(y, t))})

def bounds(tiles: +List<Game.Tile>) -> Bounds:
  match tiles:
    case Nil{}:
      Bounds{0n, 0n, 0n, 0n}
    case Con{Game.Tile{+t, +x, +y, rot, links}, rest}:
      bounds.go(rest, Bounds{x, y, last(x, t), last(y, t)})

# ---- Power ----

# A node: its place, its configured links, the smelters those links reach
# (Machine.link_all: in range, at most ten, a repeated entry toggles), and
# whether the outside grid links to it.
type Pole is Data:
  Pole{x: Nat, y: Nat, links: +List<Game.Link>, hubs: +List<M.Hub>, grid: Bool}

def at(+x: Nat, +y: Nat, k: Game.Link) -> Bool:
  match k:
    case Game.Link{a, b}:
      Nat.is_eq(x, a) && Nat.is_eq(y, b)

def listed(ks: +List<Game.Link>, +x: Nat, +y: Nat) -> Bool:
  match ks:
    case Nil{}:
      False{}
    case Con{k, rest}:
      at(x, y, k) || listed(rest, x, y)

def poles(rest: +List<Game.Tile>, +tiles: +List<Game.Tile>, +grid: +List<Game.Link>) -> +List<Pole>:
  match rest:
    case Nil{}:
      Nil{}
    case Con{Game.Tile{Game.Node{}, +x, +y, rot, +links}, more}:
      Pole{x, y, links, M.link_all(links, tiles, x, y, Nil{}), listed(grid, x, y)} <> poles(more, tiles, grid)
    case Con{t, more}:
      poles(more, tiles, grid)

def smelters(tiles: +List<Game.Tile>) -> +List<Game.Link>:
  match tiles:
    case Nil{}:
      Nil{}
    case Con{Game.Tile{Game.Smelter{}, x, y, rot, links}, rest}:
      Game.Link{x, y} <> smelters(rest)
    case Con{t, rest}:
      smelters(rest)

# A node powers a smelter it touches or links to.
def attached(p: Pole, +x: Nat, +y: Nat) -> Bool:
  match p:
    case Pole{px, py, links, hubs, g}:
      Maybe.is_some(&2, Game.Rot, M.touch(x, y, px, py)) || M.linked_at(hubs, x, y)

# A smelter both nodes power joins their networks.
def bridged(sm: +List<Game.Link>, +p: Pole, +q: Pole) -> Bool:
  match sm:
    case Nil{}:
      False{}
    case Con{Game.Link{+x, +y}, rest}:
      (attached(p, x, y) && attached(q, x, y)) || bridged(rest, p, q)

def near(+a: Nat, +b: Nat) -> Bool:
  Nat.is_eq(1n+a, b) || Nat.is_eq(1n+b, a)

# Adjacent nodes share power without a link.
def touching(p: Pole, q: Pole) -> Bool:
  match p q:
    case Pole{+ax, +ay, l1, h1, g1} Pole{+bx, +by, l2, h2, g2}:
      (Nat.is_eq(ax, bx) && near(ay, by)) || (Nat.is_eq(ay, by) && near(ax, bx))

# Laser range from a node's centre to another node's edge, as Machine.in_range
# for a 1x1 target, in half tiles.
def reach1(+n: Nat, +s: Nat) -> Nat:
  Nat.add(Nat.sub(Nat.double(s), 1n+Nat.double(n)), Nat.sub(1n+Nat.double(n), 2n+Nat.double(s)))

def node_range(p: Pole, q: Pole) -> Bool:
  match p q:
    case Pole{+ax, +ay, l1, h1, g1} Pole{+bx, +by, l2, h2, g2}:
      Nat.is_lt(Nat.add(M.square(reach1(ax, bx)), M.square(reach1(ay, by))), 144n)

def names(p: Pole, q: Pole) -> Bool:
  match p q:
    case Pole{ax, ay, +links, h1, g1} Pole{+bx, +by, l2, h2, g2}:
      listed(links, bx, by)

def unlisted(p: Pole) -> Bool:
  match p:
    case Pole{x, y, Nil{}, h, g}:
      True{}
    case o:
      False{}

# A laser link between an earlier node e and a later node l, configured in tile
# order. A configured list replaces the links already made to that node, so the
# link stays when l names e, or when e names l and l has no list at all.
def laser(+e: Pole, +l: Pole) -> Bool:
  node_range(e, l) && (names(l, e) || (names(e, l) && unlisted(l)))

def linked.of(less: Bool, +p: Pole, +q: Pole) -> Bool:
  match less:
    case True{}:
      laser(p, q)
    case False{}:
      laser(q, p)

def wired(+i: Nat, +p: Pole, +j: Nat, +q: Pole) -> Bool:
  linked.of(Nat.is_lt(i, j), p, q)

# Two nodes share a network.
def joins(+sm: +List<Game.Link>, +i: Nat, +p: Pole, +j: Nat, +q: Pole) -> Bool:
  wired(i, p, j, q) || (touching(p, q) || bridged(sm, p, q))

# Laser links between node i and the others; the grid link needs one more slot.
def degree(qs: +List<Pole>, +j: Nat, +i: Nat, +p: Pole) -> Nat:
  match qs:
    case Nil{}:
      0n
    case Con{+q, rest}:
      Nat.add(M.ones(Bool.not(Nat.is_eq(i, j)) && wired(i, p, j, q)), degree(rest, 1n+j, i, p))

def hubs_of(p: Pole) -> +List<M.Hub>:
  match p:
    case Pole{x, y, links, hubs, g}:
      hubs

def grid_of(p: Pole) -> Bool:
  match p:
    case Pole{x, y, links, hubs, g}:
      g

# Nodes the grid powers directly: listed, with a free slot.
def fed(ps: +List<Pole>, +i: Nat, +all: +List<Pole>) -> +List<Bool>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{+p, rest}:
      (grid_of(p) && Nat.is_lt(Nat.add(degree(all, 0n, i, p), List.length(&2, M.Hub, hubs_of(p))), 10n))
        <> fed(rest, 1n+i, all)

# Whether a powered node other than i shares a network with p.
def reached(qs: +List<Pole>, ls: +List<Bool>, +j: Nat, +sm: +List<Game.Link>, +i: Nat, +p: Pole) -> Bool:
  match qs ls:
    case Con{+q, rest} Con{l, more}:
      (Bool.not(Nat.is_eq(i, j)) && (l && joins(sm, i, p, j, q))) || reached(rest, more, 1n+j, sm, i, p)
    case _ _:
      False{}

def round(ps: +List<Pole>, ls: +List<Bool>, +i: Nat, +sm: +List<Game.Link>, +all: +List<Pole>,
  +lit: +List<Bool>) -> +List<Bool>:
  match ps ls:
    case Con{+p, rest} Con{l, more}:
      (l || reached(all, lit, 0n, sm, i, p)) <> round(rest, more, 1n+i, sm, all, lit)
    case _ _:
      Nil{}

# As many rounds as nodes: each round powers a new node or changes nothing.
def spread(fuel: Nat, +sm: +List<Game.Link>, +all: +List<Pole>, +lit: +List<Bool>) -> +List<Bool>:
  match fuel:
    case 0n:
      lit
    case 1n+f:
      spread(f, sm, all, round(all, lit, 0n, sm, all, lit))

type Net is Data:
  Net{poles: +List<Pole>, lit: +List<Bool>}

def network(+sm: +List<Game.Link>, +ps: +List<Pole>) -> Net:
  Net{ps, spread(List.length(&2, Pole, ps), sm, ps, fed(ps, 0n, ps))}

def power(+tiles: +List<Game.Tile>, +grid: +List<Game.Link>) -> Net:
  network(smelters(tiles), poles(tiles, tiles, grid))

def lit_at(ps: +List<Pole>, ls: +List<Bool>, +x: Nat, +y: Nat) -> Bool:
  match ps ls:
    case Con{p, rest} Con{l, more}:
      (l && attached(p, x, y)) || lit_at(rest, more, x, y)
    case _ _:
      False{}

def on(n: Net, +x: Nat, +y: Nat) -> Bool:
  match n:
    case Net{ps, ls}:
      lit_at(ps, ls, x, y)

# ---- Assembly ----

def same_rot(a: Game.Rot, b: Game.Rot) -> Bool:
  match a b:
    case Game.East{} Game.East{}:
      True{}
    case Game.North{} Game.North{}:
      True{}
    case Game.West{} Game.West{}:
      True{}
    case Game.South{} Game.South{}:
      True{}
    case _ _:
      False{}

# The belt at x, y facing rot is an outlet: its items leave the print.
def is_out(outlets: +List<Outlet>, +x: Nat, +y: Nat, +rot: Game.Rot) -> Bool:
  match outlets:
    case Nil{}:
      False{}
    case Con{Outlet{ox, oy, dir}, rest}:
      (same_rot(dir, rot) && (Nat.is_eq(x, ox) && Nat.is_eq(y, oy))) || is_out(rest, x, y, rot)

# The tiles, then one feeder belt per inlet and one sink per outlet, as the
# trial's two feeders and its sink.
def tail(inlets: +List<Inlet>, outlets: +List<Outlet>) -> +List<M.Part>:
  match inlets:
    case Nil{}:
      match outlets:
        case Nil{}:
          Nil{}
        case Con{o, rest}:
          M.Fixed{} <> tail(Nil{}, rest)
    case Con{i, rest}:
      M.Track{18790482, M.Wall{}, False{}} <> tail(rest, outlets)

def parts(rest: +List<Game.Tile>, +tiles: +List<Game.Tile>, +t: M.Timing, +outlets: +List<Outlet>, +net: Net,
  +extra: +List<M.Part>) -> +List<M.Part>:
  match rest:
    case Nil{}:
      extra
    case Con{Game.Tile{block, +x, +y, +rot, links}, more}:
      match block:
        case Game.Smelter{}:
          M.oven(t, on(net, x, y), M.outs(tiles, 0n, x, y)) <> parts(more, tiles, t, outlets, net, extra)
        case Game.Conveyor{}:
          M.port_track(is_out(outlets, x, y, rot), 18790482, rot, tiles, x, y) <>
            parts(more, tiles, t, outlets, net, extra)
        case Game.Titanium{}:
          M.port_track(is_out(outlets, x, y, rot), 43003360, rot, tiles, x, y) <>
            parts(more, tiles, t, outlets, net, extra)
        case Game.Node{}:
          M.Fixed{} <> parts(more, tiles, t, outlets, net, extra)

def entry(e: M.Exit, item: M.Item, rate: Rate.Rate) -> Feed:
  match e:
    case M.Into{k, side}:
      Feed{Some{k}, side, item, rate}
    case o:
      Feed{None{}, False{}, item, rate}

# The belt an inlet feeds; head-on into its front it takes nothing.
def port_feed(s: Maybe<&2, M.Spot>, from: Game.Rot, item: M.Item, rate: Rate.Rate) -> Feed:
  match s:
    case Some{M.Spot{k, Game.Conveyor{}, x, y, facing}}:
      entry(M.meet(k, from, facing), item, rate)
    case Some{M.Spot{k, Game.Titanium{}, x, y, facing}}:
      entry(M.meet(k, from, facing), item, rate)
    case o:
      Feed{None{}, False{}, item, rate}

def feeds(+tiles: +List<Game.Tile>, inlets: +List<Inlet>) -> +List<Feed>:
  match inlets:
    case Nil{}:
      Nil{}
    case Con{Inlet{+x, +y, from, item, rate}, rest}:
      port_feed(M.find(tiles, 0n, 1n+x, 1n+y), from, item, Rate.per_tick(rate)) <> feeds(tiles, rest)

def compile(j: Job) -> Plant:
  match j:
    case Job{Design{Game.Layout{w, h, +tiles}, +inlets, +outlets, grid}, t}:
      Plant{parts(tiles, tiles, t, outlets, power(tiles, grid), tail(inlets, outlets)), feeds(tiles, inlets)}

# ---- Start ----

def count_up(n: Nat, +k: Nat) -> +List<Nat>:
  match n:
    case 0n:
      Nil{}
    case 1n+p:
      k <> count_up(p, 1n+k)

# Nodes never update. The feeders and sinks follow the tiles.
def order(tiles: +List<Game.Tile>, +k: Nat, extra: Nat) -> +List<Nat>:
  match tiles:
    case Nil{}:
      count_up(extra, k)
    case Con{Game.Tile{Game.Node{}, x, y, rot, links}, rest}:
      order(rest, 1n+k, extra)
    case Con{t, rest}:
      k <> order(rest, 1n+k, extra)

def zeros(feeds: +List<Feed>) -> +List<Nat>:
  match feeds:
    case Nil{}:
      Nil{}
    case Con{f, rest}:
      0n <> zeros(rest)

def extra(d: Design) -> Nat:
  match d:
    case Design{l, inlets, outlets, grid}:
      Nat.add(List.length(&2, Inlet, inlets), List.length(&2, Outlet, outlets))

def layout_of(d: Design) -> Game.Layout:
  match d:
    case Design{l, inlets, outlets, grid}:
      l

def design_of(j: Job) -> Design:
  match j:
    case Job{d, t}:
      d

def start(m: Plant) -> +List<M.Cell>:
  match m:
    case Plant{parts, feeds}:
      M.fresh_all(parts)

def levels_of(m: Plant) -> +List<Nat>:
  match m:
    case Plant{parts, feeds}:
      zeros(feeds)

# A layout the game can't place faults from the start; every other rule is
# legal's, checked apart from the ticks.
def boot(+m: Plant, +d: Design) -> Live:
  Live{m, State{start(m), order(Place.tiles(layout_of(d)), 0n, extra(d)), levels_of(m), 0n,
    Bool.not(Place.placeable(layout_of(d)))}}

def init(+j: Job) -> Live:
  boot(compile(j), design_of(j))

def after(m: Plant, r: After) -> Live:
  match r:
    case After{s, report}:
      Live{m, s}

def step(x: Live) -> Live:
  match x:
    case Live{+m, s}:
      after(m, tick(m, s))

def report_of(r: After) -> M.Report:
  match r:
    case After{s, report}:
      report

def report(x: Live) -> M.Report:
  match x:
    case Live{m, s}:
      report_of(tick(m, s))

# What the coming tick delivers, and the coal and sand all inlets place.
def silicon(x: Live) -> Nat:
  M.silicon_in(report(x))

def coal(x: Live) -> Nat:
  M.coal_in(report(x))

def sand(x: Live) -> Nat:
  M.sand_in(report(x))

def tally(m: Plant, r: After) -> Service.Tally<Live>:
  match r:
    case After{s, M.Report{a, b, c}}:
      Service.Tally{a, b, c, Live{m, s}}

def beat(x: Live) -> Service.Tally<Live>:
  match x:
    case Live{+m, s}:
      tally(m, tick(m, s))

# ---- Legality: the port rules ----

def is_belt(s: Maybe<&2, M.Spot>) -> Bool:
  match s:
    case Some{M.Spot{k, Game.Conveyor{}, x, y, r}}:
      True{}
    case Some{M.Spot{k, Game.Titanium{}, x, y, r}}:
      True{}
    case o:
      False{}

def facing_of(s: Maybe<&2, M.Spot>) -> Maybe<&2, Game.Rot>:
  match s:
    case Some{M.Spot{k, b, x, y, r}}:
      Some{r}
    case None{}:
      None{}

# Items per second a belt carries, as the game displays it: 5 and 10.
def carries(s: Maybe<&2, M.Spot>) -> Rate.Rate:
  match s:
    case Some{M.Spot{k, Game.Titanium{}, x, y, r}}:
      Rate.Rate{10n, 0n}
    case o:
      Rate.Rate{5n, 0n}

# x, y lies on the edge the direction d crosses going into the box.
def enters(b: Bounds, +x: Nat, +y: Nat, d: Game.Rot) -> Bool:
  match b:
    case Bounds{left, bottom, right, top}:
      match d:
        case Game.East{}:
          Nat.is_eq(x, left)
        case Game.North{}:
          Nat.is_eq(y, bottom)
        case Game.West{}:
          Nat.is_eq(x, right)
        case Game.South{}:
          Nat.is_eq(y, top)

# x, y lies on the edge the direction d crosses going out of the box.
def leaves(b: Bounds, +x: Nat, +y: Nat, d: Game.Rot) -> Bool:
  match b:
    case Bounds{left, bottom, right, top}:
      match d:
        case Game.East{}:
          Nat.is_eq(x, right)
        case Game.North{}:
          Nat.is_eq(y, top)
        case Game.West{}:
          Nat.is_eq(x, left)
        case Game.South{}:
          Nat.is_eq(y, bottom)

def not_wall(e: M.Exit) -> Bool:
  match e:
    case M.Wall{}:
      False{}
    case o:
      True{}

def not_front(from: Game.Rot, s: Maybe<&2, M.Spot>) -> Bool:
  match s:
    case Some{M.Spot{k, b, x, y, facing}}:
      not_wall(M.meet(0n, from, facing))
    case None{}:
      False{}

def is_input(i: M.Item) -> Bool:
  match i:
    case M.Silicon{}:
      False{}
    case o:
      True{}

def inlet_ok(+tiles: +List<Game.Tile>, +b: Bounds, i: Inlet) -> Bool:
  match i:
    case Inlet{+x, +y, +from, item, +rate}:
      +s = M.find(tiles, 0n, 1n+x, 1n+y)
      is_belt(s) && (enters(b, x, y, from) && (not_front(from, s) && (is_input(item) &&
        Rate.is_le(rate, carries(s)))))

def same_facing(d: Game.Rot, r: Maybe<&2, Game.Rot>) -> Bool:
  match r:
    case Some{f}:
      same_rot(d, f)
    case None{}:
      False{}


def outlet_ok(+tiles: +List<Game.Tile>, +b: Bounds, o: Outlet) -> Bool:
  match o:
    case Outlet{+x, +y, +dir}:
      +s = M.find(tiles, 0n, 1n+x, 1n+y)
      is_belt(s) && (leaves(b, x, y, dir) && same_facing(dir, facing_of(s)))

def inlets_ok(+tiles: +List<Game.Tile>, +b: Bounds, ins: +List<Inlet>) -> Bool:
  match ins:
    case Nil{}:
      True{}
    case Con{i, rest}:
      inlet_ok(tiles, b, i) && inlets_ok(tiles, b, rest)

def outlets_ok(+tiles: +List<Game.Tile>, +b: Bounds, os: +List<Outlet>) -> Bool:
  match os:
    case Nil{}:
      True{}
    case Con{o, rest}:
      outlet_ok(tiles, b, o) && outlets_ok(tiles, b, rest)

def has_item(ins: +List<Inlet>, +item: M.Item) -> Bool:
  match ins:
    case Nil{}:
      False{}
    case Con{Inlet{x, y, from, i, rate}, rest}:
      M.same_item(i, item) || has_item(rest, item)

def counted(hit: Bool, r: Rate.Rate, rest: Rate.Rate) -> Rate.Rate:
  match hit:
    case True{}:
      Rate.add(r, rest)
    case False{}:
      rest

# What the inlets of one item take together, per second.
def total(ins: +List<Inlet>, +item: M.Item) -> Rate.Rate:
  match ins:
    case Nil{}:
      Rate.Rate{0n, 0n}
    case Con{Inlet{x, y, from, i, rate}, rest}:
      counted(M.same_item(i, item), rate, total(rest, item))

def cells(ins: +List<Inlet>, os: +List<Outlet>) -> +List<Game.Link>:
  match ins:
    case Nil{}:
      match os:
        case Nil{}:
          Nil{}
        case Con{Outlet{x, y, d}, rest}:
          Game.Link{x, y} <> cells(Nil{}, rest)
    case Con{Inlet{x, y, from, item, rate}, rest}:
      Game.Link{x, y} <> cells(rest, os)

def distinct(ks: +List<Game.Link>) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{Game.Link{+x, +y}, +rest}:
      Bool.not(listed(rest, x, y)) && distinct(rest)

def is_node(s: Maybe<&2, M.Spot>) -> Bool:
  match s:
    case Some{M.Spot{k, Game.Node{}, x, y, r}}:
      True{}
    case o:
      False{}

def links_name(tiles: +List<Game.Tile>, k: Nat, +nx: Nat, +ny: Nat) -> Bool:
  match tiles k:
    case Con{Game.Tile{b, x, y, r, links}, rest} 0n:
      listed(links, nx, ny)
    case Con{t, rest} 1n+p:
      links_name(rest, p, nx, ny)
    case _ _:
      False{}


def names_back(+tiles: +List<Game.Tile>, +nx: Nat, +ny: Nat, s: Maybe<&2, M.Spot>) -> Bool:
  match s:
    case Some{M.Spot{k, b, x, y, r}}:
      links_name(tiles, k, nx, ny)
    case None{}:
      False{}


# A link names a smelter in range or another node in range that names it back.
def target_ok(+tiles: +List<Game.Tile>, +nx: Nat, +ny: Nat, s: Maybe<&2, M.Spot>) -> Bool:
  match s:
    case Some{M.Spot{k, Game.Smelter{}, 1n++x, 1n++y, r}}:
      M.in_range(nx, ny, x, y)
    case Some{M.Spot{k, Game.Node{}, 1n++x, 1n++y, r}}:
      Bool.not(Nat.is_eq(x, nx) && Nat.is_eq(y, ny)) &&
        (Nat.is_lt(Nat.add(M.square(reach1(nx, x)), M.square(reach1(ny, y))), 144n) &&
          names_back(tiles, nx, ny, M.find(tiles, 0n, 1n+x, 1n+y)))
    case o:
      False{}

def targets_ok(ks: +List<Game.Link>, +tiles: +List<Game.Tile>, +nx: Nat, +ny: Nat) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{Game.Link{+x, +y}, rest}:
      target_ok(tiles, nx, ny, M.find(tiles, 0n, 1n+x, 1n+y)) && targets_ok(rest, tiles, nx, ny)

# Every node: distinct links to legal targets, at most ten with the grid's.
def nodes_ok(rest: +List<Game.Tile>, +tiles: +List<Game.Tile>, +grid: +List<Game.Link>) -> Bool:
  match rest:
    case Nil{}:
      True{}
    case Con{Game.Tile{Game.Node{}, +x, +y, rot, +links}, more}:
      distinct(links) && (targets_ok(links, tiles, x, y) &&
        (Nat.is_le(Nat.add(M.ones(listed(grid, x, y)), List.length(&2, Game.Link, links)), 10n) &&
          nodes_ok(more, tiles, grid)))
    case Con{t, more}:
      nodes_ok(more, tiles, grid)

def grid_ok(gs: +List<Game.Link>, +tiles: +List<Game.Tile>) -> Bool:
  match gs:
    case Nil{}:
      True{}
    case Con{Game.Link{+x, +y}, rest}:
      is_node(M.find(tiles, 0n, 1n+x, 1n+y)) && grid_ok(rest, tiles)

def nonempty(-A: Data, xs: +List<A>) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{h, t}:
      True{}

# P1 to P6 for a design fed from the budget q (the share of one copy).
def legal(+d: Design, +q: Rate.Request) -> Bool:
  match d:
    case Design{+l, +ins, +os, +gs}:
      match q:
        case Rate.Request{wanted, +coal_budget, +sand_budget}:
          +tiles = Place.tiles(l)
          +b = bounds(tiles)
          Place.placeable(l) && (Nat.is_lt(0n, M.count_smelters(tiles)) &&
            (has_item(ins, M.Coal{}) && (has_item(ins, M.Sand{}) && (nonempty(Outlet, os) &&
            (inlets_ok(tiles, b, ins) && (outlets_ok(tiles, b, os) && (distinct(cells(ins, os)) &&
            (Rate.is_le(total(ins, M.Coal{}), coal_budget) && (Rate.is_le(total(ins, M.Sand{}), sand_budget) &&
            (nonempty(Game.Link, gs) && (distinct(gs) && (grid_ok(gs, tiles) &&
              nodes_ok(tiles, tiles, gs)))))))))))))

# ---- Equality ----

def same_feed(x: Feed, y: Feed) -> Bool:
  match x y:
    case Feed{a, b, c, d} Feed{u, v, w, z}:
      M.same_port(a, u) && (M.same_bool(b, v) && (M.same_item(c, w) && M.same_rate(d, z)))

def feed_sound(x: Feed, y: Feed, +ok: M.Yes(same_feed(x, y))) -> {x == y : Feed}:
  match x y:
    case Feed{+a, +b, +c, +d} Feed{+u, +v, +w, +z}:
      s0 = M.left(M.same_port(a, u), M.same_bool(b, v) && (M.same_item(c, w) && M.same_rate(d, z)), ok)
      +r0 = M.right(M.same_port(a, u), M.same_bool(b, v) && (M.same_item(c, w) && M.same_rate(d, z)), ok)
      s1 = M.left(M.same_bool(b, v), M.same_item(c, w) && M.same_rate(d, z), r0)
      +r1 = M.right(M.same_bool(b, v), M.same_item(c, w) && M.same_rate(d, z), r0)
      s2 = M.left(M.same_item(c, w), M.same_rate(d, z), r1)
      r2 = M.right(M.same_item(c, w), M.same_rate(d, z), r1)
      %M.port_sound(a, u, s0) : {Feed{a, b, c, d} == Feed{_, v, w, z} : Feed}
      %M.bool_sound(b, v, s1) : {Feed{a, b, c, d} == Feed{a, _, w, z} : Feed}
      %M.item_sound(c, w, s2) : {Feed{a, b, c, d} == Feed{a, b, _, z} : Feed}
      %M.rate_sound(d, z, r2) : {Feed{a, b, c, d} == Feed{a, b, c, _} : Feed}
      {==}

def feed_same(x: Feed) -> M.Yes(same_feed(x, x)):
  match x:
    case Feed{+a, +b, +c, +d}:
      M.joined(M.same_port(a, a), M.same_bool(b, b) && (M.same_item(c, c) && M.same_rate(d, d)), M.port_same(a),
        M.joined(M.same_bool(b, b), M.same_item(c, c) && M.same_rate(d, d), M.bool_same(b),
          M.joined(M.same_item(c, c), M.same_rate(d, d), M.item_same(c), M.rate_same(d))))

def same_feeds(x: +List<Feed>, y: +List<Feed>) -> Bool:
  match x y:
    case Nil{} Nil{}:
      True{}
    case Con{a, b} Con{u, v}:
      same_feed(a, u) && same_feeds(b, v)
    case _ _:
      False{}

def feeds_sound(x: +List<Feed>, y: +List<Feed>, +ok: M.Yes(same_feeds(x, y))) -> {x == y : +List<Feed>}:
  match x y:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{u, v}:
      Empty.absurd({Nil{} == Con{u, v} : +List<Feed>}, M.clash(ok))
    case Con{a, b} Nil{}:
      Empty.absurd({Con{a, b} == Nil{} : +List<Feed>}, M.clash(ok))
    case Con{+a, +b} Con{+u, +v}:
      s0 = M.left(same_feed(a, u), same_feeds(b, v), ok)
      r0 = M.right(same_feed(a, u), same_feeds(b, v), ok)
      %feed_sound(a, u, s0) : {Con{a, b} == Con{_, v} : +List<Feed>}
      %feeds_sound(b, v, r0) : {Con{a, b} == Con{a, _} : +List<Feed>}
      {==}

def feeds_same(x: +List<Feed>) -> M.Yes(same_feeds(x, x)):
  match x:
    case Nil{}:
      {==}
    case Con{+a, +b}:
      M.joined(same_feed(a, a), same_feeds(b, b), feed_same(a), feeds_same(b))

def same_plant(x: Plant, y: Plant) -> Bool:
  match x y:
    case Plant{a, b} Plant{u, v}:
      M.same_parts(a, u) && same_feeds(b, v)

def plant_sound(x: Plant, y: Plant, +ok: M.Yes(same_plant(x, y))) -> {x == y : Plant}:
  match x y:
    case Plant{+a, +b} Plant{+u, +v}:
      s0 = M.left(M.same_parts(a, u), same_feeds(b, v), ok)
      r0 = M.right(M.same_parts(a, u), same_feeds(b, v), ok)
      %M.parts_sound(a, u, s0) : {Plant{a, b} == Plant{_, v} : Plant}
      %feeds_sound(b, v, r0) : {Plant{a, b} == Plant{a, _} : Plant}
      {==}

def plant_same(x: Plant) -> M.Yes(same_plant(x, x)):
  match x:
    case Plant{+a, +b}:
      M.joined(M.same_parts(a, a), same_feeds(b, b), M.parts_same(a), feeds_same(b))

def same_state(x: State, y: State) -> Bool:
  match x y:
    case State{a, b, c, d, e} State{u, v, w, z, f}:
      M.same_cells(a, u) && (M.same_nats(b, v) && (M.same_nats(c, w) && (Nat.is_eq(d, z) && M.same_bool(e, f))))

law state_sound:
  for x: State
  for y: State
  for +ok: {same_state(x, y) == True{} : Bool}
  {x == y : State}

def state_sound(x, y, ok):
  match x y:
    case State{+a, +b, +c, +d, +e} State{+u, +v, +w, +z, +f}:
      s0 = M.left(M.same_cells(a, u), M.same_nats(b, v) && (M.same_nats(c, w) && (Nat.is_eq(d, z) && M.same_bool(e, f))), ok)
      +r0 = M.right(M.same_cells(a, u), M.same_nats(b, v) && (M.same_nats(c, w) && (Nat.is_eq(d, z) && M.same_bool(e, f))), ok)
      s1 = M.left(M.same_nats(b, v), M.same_nats(c, w) && (Nat.is_eq(d, z) && M.same_bool(e, f)), r0)
      +r1 = M.right(M.same_nats(b, v), M.same_nats(c, w) && (Nat.is_eq(d, z) && M.same_bool(e, f)), r0)
      s2 = M.left(M.same_nats(c, w), Nat.is_eq(d, z) && M.same_bool(e, f), r1)
      +r2 = M.right(M.same_nats(c, w), Nat.is_eq(d, z) && M.same_bool(e, f), r1)
      s3 = M.left(Nat.is_eq(d, z), M.same_bool(e, f), r2)
      r3 = M.right(Nat.is_eq(d, z), M.same_bool(e, f), r2)
      %M.cells_sound(a, u, s0) : {State{a, b, c, d, e} == State{_, v, w, z, f} : State}
      %M.nats_sound(b, v, s1) : {State{a, b, c, d, e} == State{a, _, w, z, f} : State}
      %M.nats_sound(c, w, s2) : {State{a, b, c, d, e} == State{a, b, _, z, f} : State}
      %M.nat_sound(d, z, s3) : {State{a, b, c, d, e} == State{a, b, c, _, f} : State}
      %M.bool_sound(e, f, r3) : {State{a, b, c, d, e} == State{a, b, c, d, _} : State}
      {==}

def state_same(x: State) -> M.Yes(same_state(x, x)):
  match x:
    case State{+a, +b, +c, +d, +e}:
      M.joined(M.same_cells(a, a), M.same_nats(b, b) && (M.same_nats(c, c) && (Nat.is_eq(d, d) && M.same_bool(e, e))),
        M.cells_same(a), M.joined(M.same_nats(b, b), M.same_nats(c, c) && (Nat.is_eq(d, d) && M.same_bool(e, e)),
          M.nats_same(b), M.joined(M.same_nats(c, c), Nat.is_eq(d, d) && M.same_bool(e, e), M.nats_same(c),
            M.joined(Nat.is_eq(d, d), M.same_bool(e, e), M.nat_same(d), M.bool_same(e)))))

def same_live(x: Live, y: Live) -> Bool:
  match x y:
    case Live{a, b} Live{u, v}:
      same_plant(a, u) && same_state(b, v)

law live_sound:
  for x: Live
  for y: Live
  for +ok: {same_live(x, y) == True{} : Bool}
  {x == y : Live}

def live_sound(x, y, ok):
  match x y:
    case Live{+a, +b} Live{+u, +v}:
      s0 = M.left(same_plant(a, u), same_state(b, v), ok)
      r0 = M.right(same_plant(a, u), same_state(b, v), ok)
      %plant_sound(a, u, s0) : {Live{a, b} == Live{_, v} : Live}
      %state_sound(b, v, r0) : {Live{a, b} == Live{a, _} : Live}
      {==}

def live_same(x: Live) -> M.Yes(same_live(x, x)):
  match x:
    case Live{+a, +b}:
      M.joined(same_plant(a, a), same_state(b, b), plant_same(a), state_same(b))

law live_complete:
  for +x: Live
  for y: Live
  for e: {x == y : Live}
  {same_live(x, y) == True{} : Bool}

def live_complete(x, y, e):
  %e : {same_live(x, _) == True{} : Bool}
  live_same(x)

def tally_ok(m: Plant, r: After) -> {tally(m, r) == Service.Tally{M.silicon_in(report_of(r)),
    M.coal_in(report_of(r)), M.sand_in(report_of(r)), after(m, r)} : Service.Tally<Live>}:
  match r:
    case After{s, M.Report{a, b, c}}:
      {==}

law beats:
  for x: Live
  {beat(x) == Service.Tally{silicon(x), coal(x), sand(x), step(x)} : Service.Tally<Live>}

def beats(x):
  match x:
    case Live{+m, +s}:
      tally_ok(m, tick(m, s))

# ---- Safety: what every reachable state keeps ----

def most(f: Feed) -> Nat:
  match f:
    case Feed{port, side, item, rate}:
      Nat.mul(5n, Rate.den(rate))

def filled(+port: Nat, +side: Bool, +unit: Nat, +item: M.Item, +level: Nat, +count: Nat, +w: M.Work, +n: Nat,
  +ok: M.Held(n, 0n, M.tank(n), w)) ->
    M.Filled(n, M.fed(M.exits(Nat.is_le(unit, level), M.Into{port, side}, item, w), level, unit, count, w)):
  M.fed_ok(M.exits(Nat.is_le(unit, level), M.Into{port, side}, item, w), level, unit, count, w, n,
    M.exits_ok(Nat.is_le(unit, level), M.Into{port, side}, item, n, 0n, M.tank(n), w, ok), ok)

def fill_go_ok(r: Nat, +port: Nat, +side: Bool, +unit: Nat, +item: M.Item, f: M.Fill, +n: Nat, ok: M.Filled(n, f)) ->
    M.Filled(n, fill.go(r, port, side, unit, item, f)):
  match r:
    case 0n:
      ok
    case 1n++p:
      match f:
        case M.Fill{+level, +count, +w}:
          fill_go_ok(p, port, side, unit, item,
            M.fed(M.exits(Nat.is_le(unit, level), M.Into{port, side}, item, w), level, unit, count, w), n,
            filled(port, side, unit, item, level, count, w, n, ok))

def fill_ok(f: Feed, +level: Nat, +w: M.Work, +n: Nat, ok: M.Held(n, 0n, M.tank(n), w)) ->
    M.Capped(n, most(f), fill(f, level, w)):
  match f:
    case Feed{None{}, side, item, +rate}:
      M.capped_ok(Rate.den(rate), M.Fill{Nat.add(Rate.num(rate), level), 0n, w}, n, ok)
    case Feed{Some{+i}, +side, +item, +rate}:
      M.capped_ok(Rate.den(rate), fill.go(3n, i, side, Rate.den(rate), item, M.Fill{Nat.add(Rate.num(rate), level), 0n, w}),
        n, fill_go_ok(3n, i, side, Rate.den(rate), item, M.Fill{Nat.add(Rate.num(rate), level), 0n, w}, n, ok))

# Each feed's cap is at most top.
def Under(+top: Nat, fs: +List<Feed>) -> Data:
  match fs:
    case Nil{}:
      Unit
    case Con{f, rest}:
      M.Both(I.covers(most(f), top), Under(top, rest))

def top(fs: +List<Feed>) -> Nat:
  match fs:
    case Nil{}:
      0n
    case Con{f, rest}:
      Nat.add(most(f), top(rest))

def under_more(+a: Nat, +b: Nat, fs: +List<Feed>, u: Under(a, fs)) -> Under(Nat.add(b, a), fs):
  match fs:
    case Nil{}:
      Unit{}
    case Con{+f, +rest}:
      (x, r) = u
      (I.prepend(most(f), b, a, x), under_more(a, b, rest, r))

def under_top(fs: +List<Feed>) -> Under(top(fs), fs):
  match fs:
    case Nil{}:
      Unit{}
    case Con{+f, +rest}:
      (I.base(most(f), top(rest)), under_more(top(rest), most(f), rest, under_top(rest)))

# A pour with feeds fs still to come: backlogs within top, room for the rest
# among k, and the work still Held.
def Poured(+n: Nat, +top: Nat, +k: Nat, fs: +List<Feed>, p: Pour) -> Data:
  match p:
    case Pour{+levels, coal, sand, w}:
      M.Both(M.Listed(1n+top, levels), M.Both(I.covers(Nat.add(M.len(levels), List.length(&2, Feed, fs)), k),
        M.Held(n, 0n, M.tank(n), w)))

def held_of(+n: Nat, +top: Nat, +k: Nat, -fs: +List<Feed>, acc: Pour, ok: Poured(n, top, k, fs, acc)) ->
    M.Held(n, 0n, M.tank(n), work_of(acc)):
  match acc:
    case Pour{levels, coal, sand, w}:
      (ls, rest) = ok
      (room, held) = rest
      held

def grown(+levels: +List<Nat>, +level: Nat, +r: Nat, -k: Nat, room: I.covers(Nat.add(M.len(levels), 1n+r), k)) ->
    I.covers(Nat.add(M.len(List.append(&2, Nat, levels, [level])), r), k):
  %Equal.sym(Nat, M.len(List.append(&2, Nat, levels, [level])), 1n+M.len(levels), M.len_snoc(levels, level)) :
    I.covers(Nat.add(_, r), k)
  %A.add_succ(M.len(levels), r) : I.covers(_, k)
  room

def absorb_ok(f: M.Fill, acc: Pour, item: M.Item, +n: Nat, +top: Nat, +k: Nat, -g: Feed, +rest: +List<Feed>,
  +most_g: Nat, c: M.Capped(n, most_g, f), u: I.covers(most_g, top), ok: Poured(n, top, k, g <> rest, acc)) ->
    Poured(n, top, k, rest, absorb(f, acc, item)):
  match f:
    case M.Fill{+level, count, +w}:
      match acc:
        case Pour{+levels, coal, sand, old}:
          match item:
            case M.Coal{}:
              (lv, held) = c
              (ls, r1) = ok
              (room, h0) = r1
              (M.listed_snoc(1n+top, levels, level, ls, Rep.le_trans(level, most_g, top, lv, u)),
                (grown(levels, level, List.length(&2, Feed, rest), k, room), held))
            case M.Sand{}:
              (lv, held) = c
              (ls, r1) = ok
              (room, h0) = r1
              (M.listed_snoc(1n+top, levels, level, ls, Rep.le_trans(level, most_g, top, lv, u)),
                (grown(levels, level, List.length(&2, Feed, rest), k, room), held))
            case M.Silicon{}:
              (lv, held) = c
              (ls, r1) = ok
              (room, h0) = r1
              (M.listed_snoc(1n+top, levels, level, ls, Rep.le_trans(level, most_g, top, lv, u)),
                (grown(levels, level, List.length(&2, Feed, rest), k, room), held))

def pour_ok(fs: +List<Feed>, +levels: +List<Nat>, +acc: Pour, +n: Nat, +top: Nat, +k: Nat, u: Under(top, fs),
  +ok: Poured(n, top, k, fs, acc)) -> Poured(n, top, k, Nil{}, pour(fs, levels, acc)):
  match fs:
    case Nil{}:
      ok
    case Con{+f, +rest}:
      (uf, ur) = u
      pour_ok(rest, tail0(levels), absorb(fill(f, head0(levels), work_of(acc)), acc, item_of(f)), n, top, k, ur,
        absorb_ok(fill(f, head0(levels), work_of(acc)), acc, item_of(f), n, top, k, f, rest, most(f),
          fill_ok(f, head0(levels), work_of(acc), n, held_of(n, top, k, f <> rest, acc, ok)), uf, ok))

def ran_ok(+parts: +List<M.Part>, +clock: Nat, p: Pour, +top: Nat, +k: Nat,
  ok: Poured(List.length(&2, M.Part, parts), top, k, Nil{}, p)) ->
    Poured(List.length(&2, M.Part, parts), top, k, Nil{}, ran(parts, clock, p)):
  match p:
    case Pour{levels, coal, sand, +w}:
      (ls, r1) = ok
      (room, held) = r1
      (ls, (room, M.run_ok(M.tank(List.length(&2, M.Part, parts)), parts, Nat.is_eq(clock, 0n),
        List.length(&2, M.Part, parts), w, held)))

# The bounds of a state between ticks: Machine's, with k backlogs below top.
def Steady(+n: Nat, +k: Nat, +top: Nat, s: State) -> Data:
  match s:
    case State{+cells, +order, +levels, clock, fault}:
      M.Both(M.Good(n, cells), M.Both(M.Listed(n, order), M.Both(I.covers(Nat.add(M.naps(cells), M.len(order)), n),
        M.Both(M.Listed(1n+top, levels), M.Both(I.covers(M.len(levels), k), I.covers(clock, 4n))))))

def state_after(r: After) -> State:
  match r:
    case After{s, report}:
      s

def close_ok(+feeds: +List<Feed>, p: Pour, +clock: Nat, +fault: Bool, +n: Nat, +top: Nat, +k: Nat,
  z: I.covers(clock, 4n), ok: Poured(n, top, k, Nil{}, p)) ->
    Steady(n, k, top, state_after(close(feeds, p, clock, fault))):
  match p:
    case Pour{+levels, coal, sand, w}:
      match w:
        case M.Work{+cells, +done, +todo, sold, wrong, lost}:
          (ls, r1) = ok
          (lk, held) = r1
          (good, h1) = held
          (ld, h2) = h1
          (lt, h3) = h2
          (room, h4) = h3
          (good, (M.rev_listed(done, n, todo, ld, lt),
            ((%Equal.sym(Nat, M.len(List.reverse.go(&2, Nat, done, todo)), Nat.add(M.len(done), M.len(todo)),
                M.rev_len(done, todo)) : I.covers(Nat.add(M.naps(cells), _), n);
              %A.add_left_comm(M.len(done), M.naps(cells), M.len(todo)) : I.covers(_, n);
              room),
            (ls, ((%A.add_zero(M.len(levels)) : I.covers(_, k); lk), z)))))

def size(m: Plant) -> Nat:
  match m:
    case Plant{parts, feeds}:
      List.length(&2, M.Part, parts)

def fcount(m: Plant) -> Nat:
  match m:
    case Plant{parts, feeds}:
      List.length(&2, Feed, feeds)

def ftop(m: Plant) -> Nat:
  match m:
    case Plant{parts, feeds}:
      top(feeds)

def tick_ok(m: Plant, s: State, ok: Steady(size(m), fcount(m), ftop(m), s)) ->
    Steady(size(m), fcount(m), ftop(m), state_after(tick(m, s))):
  match m:
    case Plant{+parts, +feeds}:
      match s:
        case State{+cells, +order, +levels, +clock, +fault}:
          (good, r1) = ok
          (l, r2) = r1
          (+room, r3) = r2
          (ls, r4) = r3
          (lk, z) = r4
          close_ok(feeds, ran(parts, M.later(clock), pour(feeds, levels, Pour{Nil{}, 0n, 0n, M.Work{cells, Nil{}, order, 0n, False{}, False{}}})), M.later(clock), fault, List.length(&2, M.Part, parts),
            top(feeds), List.length(&2, Feed, feeds), M.later_ok(clock, z),
            ran_ok(parts, M.later(clock), pour(feeds, levels, Pour{Nil{}, 0n, 0n, M.Work{cells, Nil{}, order, 0n, False{}, False{}}}), top(feeds), List.length(&2, Feed, feeds),
              pour_ok(feeds, levels, Pour{Nil{}, 0n, 0n, M.Work{cells, Nil{}, order, 0n, False{}, False{}}}, List.length(&2, M.Part, parts), top(feeds), List.length(&2, Feed, feeds), under_top(feeds),
                (Unit{}, (Rep.le_refl(List.length(&2, Feed, feeds)),
                  M.refuel(List.length(&2, M.Part, parts), 0n, Nat.add(M.len(order), M.triple(M.pending(cells, order))),
                    M.Work{cells, Nil{}, order, 0n, False{}, False{}},
                    (good, (Unit{}, (l, (room, (Rep.le_refl(Nat.add(M.len(order), M.triple(M.pending(cells, order)))),
                      {==})))))))))))

# x is a state of j's plant within every bound. Steps keep it.
def Safe(j: Job, x: Live) -> Data:
  match x:
    case Live{+m, s}:
      M.Both({m == compile(j) : Plant}, Steady(size(m), fcount(m), ftop(m), s))

def after_ok(+j: Job, +m: Plant, r: After, same: {m == compile(j) : Plant},
  ok: Steady(size(m), fcount(m), ftop(m), state_after(r))) -> Safe(j, after(m, r)):
  match r:
    case After{s, report}:
      (same, ok)

law step_safe:
  for +j: Job
  for x: Live
  for ok: Safe(j, x)
  Safe(j, step(x))

def step_safe(j, x, ok):
  match x:
    case Live{+m, +s}:
      (same, steady) = ok
      after_ok(j, m, tick(m, s), same, tick_ok(m, s, steady))

# ---- The first state ----

def ext(tiles: +List<Game.Tile>, e: Nat) -> Nat:
  match tiles:
    case Nil{}:
      e
    case Con{t, rest}:
      1n+ext(rest, e)

def up_listed(e: Nat, +k: Nat, +n: Nat, +le: I.covers(Nat.add(k, e), n)) -> M.Listed(n, count_up(e, k)):
  match e:
    case 0n:
      Unit{}
    case 1n++p:
      (M.entry_below(k, p, n, le), up_listed(p, 1n+k, n, M.next_entry(k, p, n, le)))

def up_len(e: Nat, +k: Nat) -> I.covers(M.len(count_up(e, k)), e):
  match e:
    case 0n:
      Unit{}
    case 1n+p:
      up_len(p, 1n+k)

def order_listed(tiles: +List<Game.Tile>, +k: Nat, +e: Nat, +n: Nat, +le: I.covers(Nat.add(k, ext(tiles, e)), n)) ->
    M.Listed(n, order(tiles, k, e)):
  match tiles:
    case Nil{}:
      up_listed(e, k, n, le)
    case Con{Game.Tile{Game.Node{}, x, y, r, ls}, +rest}:
      order_listed(rest, 1n+k, e, n, M.next_entry(k, ext(rest, e), n, le))
    case Con{Game.Tile{Game.Smelter{}, x, y, r, ls}, +rest}:
      (M.entry_below(k, ext(rest, e), n, le), order_listed(rest, 1n+k, e, n, M.next_entry(k, ext(rest, e), n, le)))
    case Con{Game.Tile{Game.Conveyor{}, x, y, r, ls}, +rest}:
      (M.entry_below(k, ext(rest, e), n, le), order_listed(rest, 1n+k, e, n, M.next_entry(k, ext(rest, e), n, le)))
    case Con{Game.Tile{Game.Titanium{}, x, y, r, ls}, +rest}:
      (M.entry_below(k, ext(rest, e), n, le), order_listed(rest, 1n+k, e, n, M.next_entry(k, ext(rest, e), n, le)))

def order_len(tiles: +List<Game.Tile>, +k: Nat, +e: Nat) -> I.covers(M.len(order(tiles, k, e)), ext(tiles, e)):
  match tiles:
    case Nil{}:
      up_len(e, k)
    case Con{Game.Tile{Game.Node{}, x, y, r, ls}, +rest}:
      I.grow(M.len(order(rest, 1n+k, e)), ext(rest, e), order_len(rest, 1n+k, e))
    case Con{Game.Tile{Game.Smelter{}, x, y, r, ls}, +rest}:
      order_len(rest, 1n+k, e)
    case Con{Game.Tile{Game.Conveyor{}, x, y, r, ls}, +rest}:
      order_len(rest, 1n+k, e)
    case Con{Game.Tile{Game.Titanium{}, x, y, r, ls}, +rest}:
      order_len(rest, 1n+k, e)

def parts_len(rest: +List<Game.Tile>, +tiles: +List<Game.Tile>, +t: M.Timing, +outlets: +List<Outlet>, +net: Net,
  +extra: +List<M.Part>) ->
    {List.length(&2, M.Part, parts(rest, tiles, t, outlets, net, extra)) == ext(rest, List.length(&2, M.Part, extra)) : Nat}:
  match rest:
    case Nil{}:
      {==}
    case Con{Game.Tile{block, x, y, r, ls}, +more}:
      match block:
        case Game.Smelter{}:
          Equal.cong(Nat, Nat, n => 1n+n, List.length(&2, M.Part, parts(more, tiles, t, outlets, net, extra)),
            ext(more, List.length(&2, M.Part, extra)), parts_len(more, tiles, t, outlets, net, extra))
        case Game.Conveyor{}:
          Equal.cong(Nat, Nat, n => 1n+n, List.length(&2, M.Part, parts(more, tiles, t, outlets, net, extra)),
            ext(more, List.length(&2, M.Part, extra)), parts_len(more, tiles, t, outlets, net, extra))
        case Game.Titanium{}:
          Equal.cong(Nat, Nat, n => 1n+n, List.length(&2, M.Part, parts(more, tiles, t, outlets, net, extra)),
            ext(more, List.length(&2, M.Part, extra)), parts_len(more, tiles, t, outlets, net, extra))
        case Game.Node{}:
          Equal.cong(Nat, Nat, n => 1n+n, List.length(&2, M.Part, parts(more, tiles, t, outlets, net, extra)),
            ext(more, List.length(&2, M.Part, extra)), parts_len(more, tiles, t, outlets, net, extra))

def tail_len(ins: +List<Inlet>, outs: +List<Outlet>) ->
    {List.length(&2, M.Part, tail(ins, outs)) == Nat.add(List.length(&2, Inlet, ins), List.length(&2, Outlet, outs)) : Nat}:
  match ins:
    case Nil{}:
      match outs:
        case Nil{}:
          {==}
        case Con{o, +rest}:
          Equal.cong(Nat, Nat, n => 1n+n, List.length(&2, M.Part, tail(Nil{}, rest)),
            List.length(&2, Outlet, rest), tail_len(Nil{}, rest))
    case Con{i, +rest}:
      Equal.cong(Nat, Nat, n => 1n+n, List.length(&2, M.Part, tail(rest, outs)),
        Nat.add(List.length(&2, Inlet, rest), List.length(&2, Outlet, outs)), tail_len(rest, outs))

def zeros_listed(fs: +List<Feed>, +n: Nat) -> M.Listed(1n+n, zeros(fs)):
  match fs:
    case Nil{}:
      Unit{}
    case Con{f, +rest}:
      (Unit{}, zeros_listed(rest, n))

def zeros_len(fs: +List<Feed>) -> I.covers(M.len(zeros(fs)), List.length(&2, Feed, fs)):
  match fs:
    case Nil{}:
      Unit{}
    case Con{f, +rest}:
      zeros_len(rest)

def started(+ps: +List<M.Part>, +fs: +List<Feed>, +tiles: +List<Game.Tile>, +e: Nat, -fault: Bool,
  +long: {List.length(&2, M.Part, ps) == ext(tiles, e) : Nat}) ->
    Steady(List.length(&2, M.Part, ps), List.length(&2, Feed, fs), top(fs),
      State{M.fresh_all(ps), order(tiles, 0n, e), zeros(fs), 0n, fault}):
  (M.fresh_good(ps),
    ((%Equal.sym(Nat, List.length(&2, M.Part, ps), ext(tiles, e), long) : M.Listed(_, order(tiles, 0n, e));
      order_listed(tiles, 0n, e, ext(tiles, e), Rep.le_refl(ext(tiles, e)))),
    ((%Equal.sym(Nat, M.naps(M.fresh_all(ps)), 0n, M.fresh_naps(ps)) :
        I.covers(Nat.add(_, M.len(order(tiles, 0n, e))), List.length(&2, M.Part, ps));
      %Equal.sym(Nat, List.length(&2, M.Part, ps), ext(tiles, e), long) : I.covers(M.len(order(tiles, 0n, e)), _);
      order_len(tiles, 0n, e)),
    (zeros_listed(fs, top(fs)), (zeros_len(fs), Unit{})))))

law init_safe:
  for +j: Job
  Safe(j, init(j))

def init_safe(j):
  match j:
    case Job{Design{Game.Layout{+w, +h, +tiles}, +ins, +outs, +grid}, +t}:
      +ps = parts(tiles, tiles, t, outs, power(tiles, grid), tail(ins, outs))
      ({==}, started(ps, feeds(tiles, ins), tiles,
        Nat.add(List.length(&2, Inlet, ins), List.length(&2, Outlet, outs)),
        Bool.not(Place.placeable(Game.Layout{w, h, tiles})),
        Equal.trans(Nat, List.length(&2, M.Part, ps), ext(tiles, List.length(&2, M.Part, tail(ins, outs))),
          ext(tiles, Nat.add(List.length(&2, Inlet, ins), List.length(&2, Outlet, outs))),
          parts_len(tiles, tiles, t, outs, power(tiles, grid), tail(ins, outs)),
          Equal.cong(Nat, Nat, e => ext(tiles, e), List.length(&2, M.Part, tail(ins, outs)),
            Nat.add(List.length(&2, Inlet, ins), List.length(&2, Outlet, outs)), tail_len(ins, outs)))))

# ---- Codes: states as numbers below 2^bits ----

def put_state(k: State, r: M.Bits()) -> M.Bits():
  match k:
    case State{a, b, c, d, e}:
      M.put_cells(a, M.put_nats(b, M.put_nats(c, M.put_nat(d, M.put_bool(e, r)))))

def state_state_inj(+a: +List<M.Cell>, +b: +List<Nat>, +c: +List<Nat>, +d: Nat, +e: Bool,
  +u: +List<M.Cell>, +v: +List<Nat>, +w: +List<Nat>, +x: Nat, +y: Bool, +r: M.Bits(), +s: M.Bits(),
  +e0: {M.put_cells(a, M.put_nats(b, M.put_nats(c, M.put_nat(d, M.put_bool(e, r))))) ==
    M.put_cells(u, M.put_nats(v, M.put_nats(w, M.put_nat(x, M.put_bool(y, s))))) : M.Bits()}) ->
    {State{a, b, c, d, e} == State{u, v, w, x, y} : State}:
  +p0 = {M.cells_inj(a, u, M.put_nats(b, M.put_nats(c, M.put_nat(d, M.put_bool(e, r)))),
    M.put_nats(v, M.put_nats(w, M.put_nat(x, M.put_bool(y, s)))), e0) :
    M.Same(+List<M.Cell>, a, u, M.put_nats(b, M.put_nats(c, M.put_nat(d, M.put_bool(e, r)))),
      M.put_nats(v, M.put_nats(w, M.put_nat(x, M.put_bool(y, s)))))}
  +e1 = {M.snd({a == u : +List<M.Cell>}, {M.put_nats(b, M.put_nats(c, M.put_nat(d, M.put_bool(e, r)))) ==
    M.put_nats(v, M.put_nats(w, M.put_nat(x, M.put_bool(y, s)))) : M.Bits()}, p0) :
    {M.put_nats(b, M.put_nats(c, M.put_nat(d, M.put_bool(e, r)))) == M.put_nats(v, M.put_nats(w, M.put_nat(x, M.put_bool(y, s)))) : M.Bits()}}
  +p1 = {M.nats_inj(b, v, M.put_nats(c, M.put_nat(d, M.put_bool(e, r))), M.put_nats(w, M.put_nat(x, M.put_bool(y, s))), e1) :
    M.Same(+List<Nat>, b, v, M.put_nats(c, M.put_nat(d, M.put_bool(e, r))), M.put_nats(w, M.put_nat(x, M.put_bool(y, s))))}
  +e2 = {M.snd({b == v : +List<Nat>}, {M.put_nats(c, M.put_nat(d, M.put_bool(e, r))) ==
    M.put_nats(w, M.put_nat(x, M.put_bool(y, s))) : M.Bits()}, p1) :
    {M.put_nats(c, M.put_nat(d, M.put_bool(e, r))) == M.put_nats(w, M.put_nat(x, M.put_bool(y, s))) : M.Bits()}}
  +p2 = {M.nats_inj(c, w, M.put_nat(d, M.put_bool(e, r)), M.put_nat(x, M.put_bool(y, s)), e2) :
    M.Same(+List<Nat>, c, w, M.put_nat(d, M.put_bool(e, r)), M.put_nat(x, M.put_bool(y, s)))}
  +e3 = {M.snd({c == w : +List<Nat>}, {M.put_nat(d, M.put_bool(e, r)) == M.put_nat(x, M.put_bool(y, s)) : M.Bits()}, p2) :
    {M.put_nat(d, M.put_bool(e, r)) == M.put_nat(x, M.put_bool(y, s)) : M.Bits()}}
  +p3 = {M.nat_inj(d, x, M.put_bool(e, r), M.put_bool(y, s), e3) : M.Same(Nat, d, x, M.put_bool(e, r), M.put_bool(y, s))}
  +e4 = {M.snd({d == x : Nat}, {M.put_bool(e, r) == M.put_bool(y, s) : M.Bits()}, p3) :
    {M.put_bool(e, r) == M.put_bool(y, s) : M.Bits()}}
  +p4 = {M.bool_inj(e, y, r, s, e4) : M.Same(Bool, e, y, r, s)}
  %M.fst({a == u : +List<M.Cell>}, {M.put_nats(b, M.put_nats(c, M.put_nat(d, M.put_bool(e, r)))) ==
    M.put_nats(v, M.put_nats(w, M.put_nat(x, M.put_bool(y, s)))) : M.Bits()}, p0) :
    {State{a, b, c, d, e} == State{_, v, w, x, y} : State}
  %M.fst({b == v : +List<Nat>}, {M.put_nats(c, M.put_nat(d, M.put_bool(e, r))) ==
    M.put_nats(w, M.put_nat(x, M.put_bool(y, s))) : M.Bits()}, p1) : {State{a, b, c, d, e} == State{a, _, w, x, y} : State}
  %M.fst({c == w : +List<Nat>}, {M.put_nat(d, M.put_bool(e, r)) == M.put_nat(x, M.put_bool(y, s)) : M.Bits()}, p2) :
    {State{a, b, c, d, e} == State{a, b, _, x, y} : State}
  %M.fst({d == x : Nat}, {M.put_bool(e, r) == M.put_bool(y, s) : M.Bits()}, p3) :
    {State{a, b, c, d, e} == State{a, b, c, _, y} : State}
  %M.fst({e == y : Bool}, {r == s : M.Bits()}, p4) : {State{a, b, c, d, e} == State{a, b, c, d, _} : State}
  {==}

def state_inj(k: State, l: State, +r: M.Bits(), +s: M.Bits(), +ok: {put_state(k, r) == put_state(l, s) : M.Bits()}) ->
    {k == l : State}:
  match k l:
    case State{+a, +b, +c, +d, +e} State{+u, +v, +w, +x, +y}:
      state_state_inj(a, b, c, d, e, u, v, w, x, y, r, s, ok)

# Bits enough for a state with n parts and k backlogs, each at most top.
def width(+n: Nat, +k: Nat, +top: Nat) -> Nat:
  Nat.add(Nat.mul(n, 199n), 1n+Nat.add(Nat.mul(n, 1n+n), 1n+Nat.add(Nat.mul(k, 1n+(1n+top)), 1n+6n)))

def state_len(s: State, +n: Nat, +k: Nat, +top: Nat, ok: Steady(n, k, top, s)) ->
    I.covers(M.blen(put_state(s, Nil{})), width(n, k, top)):
  match s:
    case State{+cells, +order, +levels, +clock, +fault}:
      (good, r1) = ok
      (l, r2) = r1
      (room, r3) = r2
      (ls, r4) = r3
      (lk, z) = r4
      M.cells_len(n, cells, M.put_nats(order, M.put_nats(levels, M.put_nat(clock, [fault]))),
        Nat.add(Nat.mul(n, 1n+n), 1n+Nat.add(Nat.mul(k, 1n+(1n+top)), 1n+6n)), good,
        M.nats_len(n, order, n, M.put_nats(levels, M.put_nat(clock, [fault])), Nat.add(Nat.mul(k, 1n+(1n+top)), 1n+6n),
          M.pending_le(M.naps(cells), 0n, M.len(order), n, room), l,
          M.nats_len(k, levels, 1n+top, M.put_nat(clock, [fault]), 6n, lk, ls, M.nat_len(clock, 4n, [fault], z))))

def state_of(x: Live) -> State:
  match x:
    case Live{m, s}:
      s

def code(j: Job, x: Live) -> Nat:
  M.number(put_state(state_of(x), Nil{}))

def plant_bits(+m: Plant) -> Nat:
  1n+width(size(m), fcount(m), ftop(m))

# Reachable states of j are fewer than 2^bits(j).
def bits(+j: Job) -> Nat:
  plant_bits(compile(j))

def bound(+j: Job) -> Nat:
  Rep.pow2(bits(j))

law coded:
  for +j: Job
  for +x: Live
  for ok: Safe(j, x)
  I.covers(1n+code(j, x), bound(j))

def coded(j, x, ok):
  match x:
    case Live{+m, +s}:
      (same, steady) = ok
      %same : I.covers(1n+M.number(put_state(s, Nil{})), Rep.pow2(plant_bits(_)))
      Rep.le_trans(1n+M.number(put_state(s, Nil{})), Rep.pow2(1n+M.blen(put_state(s, Nil{}))), Rep.pow2(plant_bits(m)),
        M.number_below(put_state(s, Nil{})),
        M.pow2_mono(1n+M.blen(put_state(s, Nil{})), plant_bits(m),
          state_len(s, size(m), fcount(m), ftop(m), steady)))

def live_eq(-m: Plant, -k: Plant, -s: State, -t: State, a: {m == k : Plant}, b: {s == t : State}) ->
    {Live{m, s} == Live{k, t} : Live}:
  %a : {Live{m, s} == Live{_, t} : Live}
  %b : {Live{m, s} == Live{m, _} : Live}
  {==}

law code_inj:
  for +j: Job
  for +x: Live
  for +y: Live
  for a: Safe(j, x)
  for b: Safe(j, y)
  for e: {code(j, x) == code(j, y) : Nat}
  {x == y : Live}

def code_inj(j, x, y, a, b, e):
  match x y:
    case Live{+m, +s} Live{+k, +t}:
      (ma, sa) = a
      (mb, sb) = b
      live_eq(m, k, s, t, Equal.trans(Plant, m, compile(j), k, ma, Equal.sym(Plant, k, compile(j), mb)),
        state_inj(s, t, Nil{}, Nil{}, M.number_inj(put_state(s, Nil{}), put_state(t, Nil{}), e)))

# The first tick a state comes back, and the least period from there.
def repeat(+j: Job) -> Rep.cycle(~Live, ~step, init(j)):
  Rep.first_repeat(~Live, ~step, ~same_live, ~(x => y => +e => live_sound(x, y, e)),
    ~(+x => y => e => live_complete(x, y, e)), ~Job, ~code, ~Safe, ~(+j => bound(j)),
    ~(+j => x => ok => step_safe(j, x, ok)), ~(+j => +x => ok => coded(j, x, ok)),
    ~(+j => +x => +y => a => b => e => code_inj(j, x, y, a, b, e)), ~(+j => bits(j)),
    ~(+j => Rep.le_refl(bound(j))), j, init(j), init_safe(j))

# ---- Old prints ----

# Every node's place: a print legal under the old rule has one, on the grid.
def node_spots(tiles: +List<Game.Tile>) -> +List<Game.Link>:
  match tiles:
    case Nil{}:
      Nil{}
    case Con{Game.Tile{Game.Node{}, x, y, rot, links}, rest}:
      Game.Link{x, y} <> node_spots(rest)
    case Con{t, rest}:
      node_spots(rest)

def old_ports(b: M.Box, +l: Game.Layout, q: Rate.Request, +grid: +List<Game.Link>) -> Design:
  match b:
    case M.Box{+left, +bottom, right}:
      match q:
        case Rate.Request{wanted, coal, sand}:
          Design{l, [Inlet{left, bottom, Game.East{}, M.Coal{}, coal}, Inlet{left, 1n+bottom, Game.East{}, M.Sand{}, sand}],
            [Outlet{right, bottom, Game.East{}}], grid}

# The old rule's ports as a design: coal into the lowest row and sand into the
# row above at the west edge, silicon out of the lowest row at the east edge,
# with q's rates (already the share of one copy).
def old_design(+l: Game.Layout, q: Rate.Request) -> Design:
  match l:
    case Game.Layout{w, h, +tiles}:
      old_ports(M.box_of(tiles), Game.Layout{w, h, tiles}, q, node_spots(tiles))

def job(+d: Design) -> Job:
  Job{d, M.Nominal{}}

# n copies of the design, each fed by its own inlets at the design's rates,
# meet q for ever: silicon at q's rate, coal and sand within q's budgets.
def serves(+j: Job, q: Rate.Request, +n: Nat) -> Type:
  Service.serves(~Live, ~step, ~silicon, ~coal, ~sand, q, init(j), n)

# ---- The old machine inside the new one ----

def lift_feed(f: M.Feed, item: M.Item) -> Feed:
  match f:
    case M.Feed{p, r}:
      Feed{p, False{}, item, r}

def lift_plant(m: M.Machine) -> Plant:
  match m:
    case M.Machine{parts, c, s}:
      Plant{parts, [lift_feed(c, M.Coal{}), lift_feed(s, M.Sand{})]}

def lift_state(s: M.State) -> State:
  match s:
    case M.State{cells, order, coal, sand, clock, fault}:
      State{cells, order, [coal, sand], clock, fault}

def lift_after(r: M.After) -> After:
  match r:
    case M.After{s, report}:
      After{lift_state(s), report}

def lift(x: M.Live) -> Live:
  match x:
    case M.Live{m, s}:
      Live{lift_plant(m), lift_state(s)}

def go_same(n: Nat, +port: Nat, +unit: Nat, +item: M.Item, f: M.Fill) ->
    {fill.go(n, port, False{}, unit, item, f) == M.fill.go(n, port, unit, item, f) : M.Fill}:
  match n:
    case 0n:
      {==}
    case 1n+p:
      match f:
        case M.Fill{+level, count, +w}:
          go_same(p, port, unit, item, M.fed(M.exits(Nat.is_le(unit, level), M.Into{port, False{}}, item, w),
            level, unit, count, w))

def fill_same(port: Maybe<&2, Nat>, +rate: Rate.Rate, +item: M.Item, +level: Nat, +w: M.Work) ->
    {fill(Feed{port, False{}, item, rate}, level, w) == M.fill(M.Feed{port, rate}, item, level, w) : M.Fill}:
  match port:
    case None{}:
      {==}
    case Some{+i}:
      Equal.cong(M.Fill, M.Fill, f => M.capped(Rate.den(rate), f),
        fill.go(3n, i, False{}, Rate.den(rate), item, M.Fill{Nat.add(Rate.num(rate), level), 0n, w}),
        M.fill.go(3n, i, Rate.den(rate), item, M.Fill{Nat.add(Rate.num(rate), level), 0n, w}),
        go_same(3n, i, Rate.den(rate), item, M.Fill{Nat.add(Rate.num(rate), level), 0n, w}))

def after_run(+parts: +List<M.Part>, +cp: Maybe<&2, Nat>, +cr: Rate.Rate, +sp: Maybe<&2, Nat>, +sr: Rate.Rate,
  +c: Nat, +ci: Nat, +s: Nat, +si: Nat, +clock: Nat, +fault: Bool, z: M.Work) ->
    {close([Feed{cp, False{}, M.Coal{}, cr}, Feed{sp, False{}, M.Sand{}, sr}], Pour{[c, s], ci, si, z}, clock, fault) ==
      lift_after(M.close(M.Machine{parts, M.Feed{cp, cr}, M.Feed{sp, sr}}, z, c, ci, s, si, clock, fault)) : After}:
  match z:
    case M.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def after_sand(+parts: +List<M.Part>, +cp: Maybe<&2, Nat>, +cr: Rate.Rate, +sp: Maybe<&2, Nat>, +sr: Rate.Rate,
  +c: Nat, +ci: Nat, +w1: M.Work, +clock: Nat, +fault: Bool, y: M.Fill) ->
    {close([Feed{cp, False{}, M.Coal{}, cr}, Feed{sp, False{}, M.Sand{}, sr}],
        ran(parts, clock, absorb(y, Pour{[c], ci, 0n, w1}, M.Sand{})), clock, fault) ==
      lift_after(M.with_sand(M.Machine{parts, M.Feed{cp, cr}, M.Feed{sp, sr}}, y, c, ci, clock, fault)) : After}:
  match y:
    case M.Fill{+s, +si, +w2}:
      after_run(parts, cp, cr, sp, sr, c, ci, s, si, clock, fault,
        M.run(Nat.mul(4n, List.length(&2, M.Part, parts)), parts, Nat.is_eq(clock, 0n), w2))

def after_coal(+parts: +List<M.Part>, +cp: Maybe<&2, Nat>, +cr: Rate.Rate, +sp: Maybe<&2, Nat>, +sr: Rate.Rate,
  +sand: Nat, +w0: M.Work, +clock: Nat, +fault: Bool, x: M.Fill) ->
    {close([Feed{cp, False{}, M.Coal{}, cr}, Feed{sp, False{}, M.Sand{}, sr}],
        ran(parts, clock, pour([Feed{sp, False{}, M.Sand{}, sr}], [sand], absorb(x, Pour{Nil{}, 0n, 0n, w0}, M.Coal{}))),
        clock, fault) ==
      lift_after(M.with_coal(M.Machine{parts, M.Feed{cp, cr}, M.Feed{sp, sr}}, x, sand, clock, fault)) : After}:
  match x:
    case M.Fill{+c, +ci, +w1}:
      Equal.trans(After,
        close([Feed{cp, False{}, M.Coal{}, cr}, Feed{sp, False{}, M.Sand{}, sr}],
          ran(parts, clock, absorb(fill(Feed{sp, False{}, M.Sand{}, sr}, sand, w1), Pour{[c], ci, 0n, w1}, M.Sand{})),
          clock, fault),
        close([Feed{cp, False{}, M.Coal{}, cr}, Feed{sp, False{}, M.Sand{}, sr}],
          ran(parts, clock, absorb(M.fill(M.Feed{sp, sr}, M.Sand{}, sand, w1), Pour{[c], ci, 0n, w1}, M.Sand{})),
          clock, fault),
        lift_after(M.with_sand(M.Machine{parts, M.Feed{cp, cr}, M.Feed{sp, sr}}, M.fill(M.Feed{sp, sr}, M.Sand{}, sand, w1),
          c, ci, clock, fault)),
        Equal.cong(M.Fill, After, f => close([Feed{cp, False{}, M.Coal{}, cr}, Feed{sp, False{}, M.Sand{}, sr}],
            ran(parts, clock, absorb(f, Pour{[c], ci, 0n, w1}, M.Sand{})), clock, fault),
          fill(Feed{sp, False{}, M.Sand{}, sr}, sand, w1), M.fill(M.Feed{sp, sr}, M.Sand{}, sand, w1),
          fill_same(sp, sr, M.Sand{}, sand, w1)),
        after_sand(parts, cp, cr, sp, sr, c, ci, w1, clock, fault, M.fill(M.Feed{sp, sr}, M.Sand{}, sand, w1)))

law tick_lift:
  for m: M.Machine
  for s: M.State
  {tick(lift_plant(m), lift_state(s)) == lift_after(M.tick(m, s)) : After}

def tick_lift(m, s):
  match m:
    case M.Machine{+parts, M.Feed{+cp, +cr}, M.Feed{+sp, +sr}}:
      match s:
        case M.State{+cells, +order, +coal, +sand, +clock, +fault}:
          +w0 = {M.Work{cells, Nil{}, order, 0n, False{}, False{}} : M.Work}
          Equal.trans(After,
            close([Feed{cp, False{}, M.Coal{}, cr}, Feed{sp, False{}, M.Sand{}, sr}],
              ran(parts, M.later(clock), pour([Feed{sp, False{}, M.Sand{}, sr}], [sand],
                absorb(fill(Feed{cp, False{}, M.Coal{}, cr}, coal, w0), Pour{Nil{}, 0n, 0n, w0}, M.Coal{}))),
              M.later(clock), fault),
            close([Feed{cp, False{}, M.Coal{}, cr}, Feed{sp, False{}, M.Sand{}, sr}],
              ran(parts, M.later(clock), pour([Feed{sp, False{}, M.Sand{}, sr}], [sand],
                absorb(M.fill(M.Feed{cp, cr}, M.Coal{}, coal, w0), Pour{Nil{}, 0n, 0n, w0}, M.Coal{}))),
              M.later(clock), fault),
            lift_after(M.with_coal(M.Machine{parts, M.Feed{cp, cr}, M.Feed{sp, sr}}, M.fill(M.Feed{cp, cr}, M.Coal{}, coal, w0),
              sand, M.later(clock), fault)),
            Equal.cong(M.Fill, After, f => close([Feed{cp, False{}, M.Coal{}, cr}, Feed{sp, False{}, M.Sand{}, sr}],
                ran(parts, M.later(clock), pour([Feed{sp, False{}, M.Sand{}, sr}], [sand],
                  absorb(f, Pour{Nil{}, 0n, 0n, w0}, M.Coal{}))), M.later(clock), fault),
              fill(Feed{cp, False{}, M.Coal{}, cr}, coal, w0), M.fill(M.Feed{cp, cr}, M.Coal{}, coal, w0),
              fill_same(cp, cr, M.Coal{}, coal, w0)),
            after_coal(parts, cp, cr, sp, sr, sand, w0, M.later(clock), fault, M.fill(M.Feed{cp, cr}, M.Coal{}, coal, w0)))

def after_lift(+m: M.Machine, r: M.After) -> {after(lift_plant(m), lift_after(r)) == lift(M.after(m, r)) : Live}:
  match r:
    case M.After{s, report}:
      {==}

def report_lift(r: M.After) -> {report_of(lift_after(r)) == M.report_of(r) : M.Report}:
  match r:
    case M.After{s, report}:
      {==}

law step_lift:
  for x: M.Live
  {step(lift(x)) == lift(M.step(x)) : Live}

def step_lift(x):
  match x:
    case M.Live{+m, +s}:
      Equal.trans(Live, after(lift_plant(m), tick(lift_plant(m), lift_state(s))),
        after(lift_plant(m), lift_after(M.tick(m, s))), lift(M.after(m, M.tick(m, s))),
        Equal.cong(After, Live, r => after(lift_plant(m), r), tick(lift_plant(m), lift_state(s)),
          lift_after(M.tick(m, s)), tick_lift(m, s)),
        after_lift(m, M.tick(m, s)))

def report_same(x: M.Live) -> {report(lift(x)) == M.report(x) : M.Report}:
  match x:
    case M.Live{+m, +s}:
      Equal.trans(M.Report, report_of(tick(lift_plant(m), lift_state(s))), report_of(lift_after(M.tick(m, s))),
        M.report_of(M.tick(m, s)),
        Equal.cong(After, M.Report, r => report_of(r), tick(lift_plant(m), lift_state(s)),
          lift_after(M.tick(m, s)), tick_lift(m, s)),
        report_lift(M.tick(m, s)))

def silicon_lift(+x: M.Live) -> {silicon(lift(x)) == M.silicon(x) : Nat}:
  Equal.cong(M.Report, Nat, r => M.silicon_in(r), report(lift(x)), M.report(x), report_same(x))

def coal_lift(+x: M.Live) -> {coal(lift(x)) == M.coal(x) : Nat}:
  Equal.cong(M.Report, Nat, r => M.coal_in(r), report(lift(x)), M.report(x), report_same(x))

def sand_lift(+x: M.Live) -> {sand(lift(x)) == M.sand(x) : Nat}:
  Equal.cong(M.Report, Nat, r => M.sand_in(r), report(lift(x)), M.report(x), report_same(x))

# A counter that agrees at every state agrees over any horizon.
def made_lift(~out: Live -> Nat, ~old: M.Live -> Nat, ~same: @x:M.Live -> {out(lift(x)) == old(x) : Nat},
  t: Nat, +x: M.Live) ->
    {C.made(~Live, ~step, ~out, t, lift(x)) == C.made(~M.Live, ~M.step, ~old, t, x) : Nat}:
  match t:
    case 0n:
      {==}
    case 1n+p:
      %Equal.sym(Live, step(lift(x)), lift(M.step(x)), step_lift(x)) :
        {Nat.add(out(lift(x)), C.made(~Live, ~step, ~out, p, _)) ==
          Nat.add(old(x), C.made(~M.Live, ~M.step, ~old, p, M.step(x))) : Nat}
      %Equal.sym(Nat, out(lift(x)), old(x), same(x)) :
        {Nat.add(_, C.made(~Live, ~step, ~out, p, lift(M.step(x)))) ==
          Nat.add(old(x), C.made(~M.Live, ~M.step, ~old, p, M.step(x))) : Nat}
      Equal.cong(Nat, Nat, k => Nat.add(old(x), k), C.made(~Live, ~step, ~out, p, lift(M.step(x))),
        C.made(~M.Live, ~M.step, ~old, p, M.step(x)), made_lift(~out, ~old, ~same, p, M.step(x)))

def fleet_lift(~out: Live -> Nat, ~old: M.Live -> Nat, ~same: @x:M.Live -> {out(lift(x)) == old(x) : Nat},
  +t: Nat, +n: Nat, +x: M.Live) ->
    {Service.fleet_made(~Live, ~step, ~out, t, Service.copies(Live, n, lift(x))) ==
      Service.fleet_made(~M.Live, ~M.step, ~old, t, Service.copies(M.Live, n, x)) : Nat}:
  Equal.trans(Nat, Service.fleet_made(~Live, ~step, ~out, t, Service.copies(Live, n, lift(x))),
    Nat.mul(n, C.made(~Live, ~step, ~out, t, lift(x))),
    Service.fleet_made(~M.Live, ~M.step, ~old, t, Service.copies(M.Live, n, x)),
    Service.copies_made(~Live, ~step, ~out, t, n, lift(x)),
    Equal.trans(Nat, Nat.mul(n, C.made(~Live, ~step, ~out, t, lift(x))),
      Nat.mul(n, C.made(~M.Live, ~M.step, ~old, t, x)),
      Service.fleet_made(~M.Live, ~M.step, ~old, t, Service.copies(M.Live, n, x)),
      Equal.cong(Nat, Nat, k => Nat.mul(n, k), C.made(~Live, ~step, ~out, t, lift(x)),
        C.made(~M.Live, ~M.step, ~old, t, x), made_lift(~out, ~old, ~same, t, x)),
      Equal.sym(Nat, Service.fleet_made(~M.Live, ~M.step, ~old, t, Service.copies(M.Live, n, x)),
        Nat.mul(n, C.made(~M.Live, ~M.step, ~old, t, x)), Service.copies_made(~M.Live, ~M.step, ~old, t, n, x))))

def delivers_up(~out: Live -> Nat, ~old: M.Live -> Nat, ~same: @x:M.Live -> {out(lift(x)) == old(x) : Nat},
  +r: Rate.Rate, +x: M.Live, +n: Nat, claim: Service.delivers(~M.Live, ~M.step, ~old, r, x, n)) ->
    Service.delivers(~Live, ~step, ~out, r, lift(x), n):
  (+c, all) = claim
  (c, +t => (%Equal.sym(Nat, Service.fleet_made(~Live, ~step, ~out, t, Service.copies(Live, n, lift(x))),
        Service.fleet_made(~M.Live, ~M.step, ~old, t, Service.copies(M.Live, n, x)), fleet_lift(~out, ~old, ~same, t, n, x)) :
      I.covers(Nat.mul(Rate.num(r), t), Nat.add(Nat.mul(Rate.den(r), _), c));
    all(t)))

def delivers_down(~out: Live -> Nat, ~old: M.Live -> Nat, ~same: @x:M.Live -> {out(lift(x)) == old(x) : Nat},
  +r: Rate.Rate, +x: M.Live, +n: Nat, claim: Service.delivers(~Live, ~step, ~out, r, lift(x), n)) ->
    Service.delivers(~M.Live, ~M.step, ~old, r, x, n):
  (+c, all) = claim
  (c, +t => (%fleet_lift(~out, ~old, ~same, t, n, x) :
      I.covers(Nat.mul(Rate.num(r), t), Nat.add(Nat.mul(Rate.den(r), _), c));
    all(t)))

def draws_up(~out: Live -> Nat, ~old: M.Live -> Nat, ~same: @x:M.Live -> {out(lift(x)) == old(x) : Nat},
  +r: Rate.Rate, +x: M.Live, +n: Nat, claim: Service.draws(~M.Live, ~M.step, ~old, r, x, n)) ->
    Service.draws(~Live, ~step, ~out, r, lift(x), n):
  (+c, all) = claim
  (c, +t => (%Equal.sym(Nat, Service.fleet_made(~Live, ~step, ~out, t, Service.copies(Live, n, lift(x))),
        Service.fleet_made(~M.Live, ~M.step, ~old, t, Service.copies(M.Live, n, x)), fleet_lift(~out, ~old, ~same, t, n, x)) :
      I.covers(Nat.mul(Rate.den(r), _), Nat.add(Nat.mul(Rate.num(r), t), c));
    all(t)))

def draws_down(~out: Live -> Nat, ~old: M.Live -> Nat, ~same: @x:M.Live -> {out(lift(x)) == old(x) : Nat},
  +r: Rate.Rate, +x: M.Live, +n: Nat, claim: Service.draws(~Live, ~step, ~out, r, lift(x), n)) ->
    Service.draws(~M.Live, ~M.step, ~old, r, x, n):
  (+c, all) = claim
  (c, +t => (%fleet_lift(~out, ~old, ~same, t, n, x) :
      I.covers(Nat.mul(Rate.den(r), _), Nat.add(Nat.mul(Rate.num(r), t), c));
    all(t)))

# Any old machine and its lift serve exactly the same requests.
def serves_up(q: Rate.Request, +x: M.Live, +n: Nat,
  claim: Service.serves(~M.Live, ~M.step, ~M.silicon, ~M.coal, ~M.sand, q, x, n)) ->
    Service.serves(~Live, ~step, ~silicon, ~coal, ~sand, q, lift(x), n):
  match q:
    case Rate.Request{+w, +c, +d}:
      (a, rest) = claim
      (b, e) = rest
      (delivers_up(~silicon, ~M.silicon, ~(x => silicon_lift(x)), Rate.per_tick(w), x, n, a),
        (draws_up(~coal, ~M.coal, ~(x => coal_lift(x)), Rate.per_tick(c), x, n, b),
         draws_up(~sand, ~M.sand, ~(x => sand_lift(x)), Rate.per_tick(d), x, n, e)))

def serves_down(q: Rate.Request, +x: M.Live, +n: Nat,
  claim: Service.serves(~Live, ~step, ~silicon, ~coal, ~sand, q, lift(x), n)) ->
    Service.serves(~M.Live, ~M.step, ~M.silicon, ~M.coal, ~M.sand, q, x, n):
  match q:
    case Rate.Request{+w, +c, +d}:
      (a, rest) = claim
      (b, e) = rest
      (delivers_down(~silicon, ~M.silicon, ~(x => silicon_lift(x)), Rate.per_tick(w), x, n, a),
        (draws_down(~coal, ~M.coal, ~(x => coal_lift(x)), Rate.per_tick(c), x, n, b),
         draws_down(~sand, ~M.sand, ~(x => sand_lift(x)), Rate.per_tick(d), x, n, e)))

# ---- An old print's first state ----

def or_false(b: Bool) -> {b || False{} == b : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def order_same(tiles: +List<Game.Tile>, +k: Nat) -> {order(tiles, k, 3n) == M.order(tiles, k) : +List<Nat>}:
  match tiles:
    case Nil{}:
      {==}
    case Con{Game.Tile{Game.Node{}, x, y, r, ls}, +rest}:
      order_same(rest, 1n+k)
    case Con{Game.Tile{Game.Smelter{}, x, y, r, ls}, +rest}:
      Equal.cong(+List<Nat>, +List<Nat>, t => k <> t, order(rest, 1n+k, 3n), M.order(rest, 1n+k), order_same(rest, 1n+k))
    case Con{Game.Tile{Game.Conveyor{}, x, y, r, ls}, +rest}:
      Equal.cong(+List<Nat>, +List<Nat>, t => k <> t, order(rest, 1n+k, 3n), M.order(rest, 1n+k), order_same(rest, 1n+k))
    case Con{Game.Tile{Game.Titanium{}, x, y, r, ls}, +rest}:
      Equal.cong(+List<Nat>, +List<Nat>, t => k <> t, order(rest, 1n+k, 3n), M.order(rest, 1n+k), order_same(rest, 1n+k))

def feed_agree(s: Maybe<&2, M.Spot>, +item: M.Item, +r: Rate.Rate, e: M.Yes(Maybe.is_some(&2, Nat, M.port_of(s)))) ->
    {port_feed(s, Game.East{}, item, r) == Feed{M.port_of(s), False{}, item, r} : Feed}:
  match s:
    case None{}:
      Empty.absurd({port_feed(None{}, Game.East{}, item, r) == Feed{None{}, False{}, item, r} : Feed}, M.clash(e))
    case Some{sp}:
      match sp:
        case M.Spot{k, b, x, y, f}:
          match b:
            case Game.Smelter{}:
              match f:
                case Game.East{}:
                  Empty.absurd({port_feed(Some{M.Spot{k, Game.Smelter{}, x, y, Game.East{}}}, Game.East{}, item, r) == Feed{None{}, False{}, item, r} : Feed}, M.clash(e))
                case Game.North{}:
                  Empty.absurd({port_feed(Some{M.Spot{k, Game.Smelter{}, x, y, Game.North{}}}, Game.East{}, item, r) == Feed{None{}, False{}, item, r} : Feed}, M.clash(e))
                case Game.West{}:
                  Empty.absurd({port_feed(Some{M.Spot{k, Game.Smelter{}, x, y, Game.West{}}}, Game.East{}, item, r) == Feed{None{}, False{}, item, r} : Feed}, M.clash(e))
                case Game.South{}:
                  Empty.absurd({port_feed(Some{M.Spot{k, Game.Smelter{}, x, y, Game.South{}}}, Game.East{}, item, r) == Feed{None{}, False{}, item, r} : Feed}, M.clash(e))
            case Game.Conveyor{}:
              match f:
                case Game.East{}:
                  {==}
                case Game.North{}:
                  Empty.absurd({port_feed(Some{M.Spot{k, Game.Conveyor{}, x, y, Game.North{}}}, Game.East{}, item, r) == Feed{None{}, False{}, item, r} : Feed}, M.clash(e))
                case Game.West{}:
                  Empty.absurd({port_feed(Some{M.Spot{k, Game.Conveyor{}, x, y, Game.West{}}}, Game.East{}, item, r) == Feed{None{}, False{}, item, r} : Feed}, M.clash(e))
                case Game.South{}:
                  Empty.absurd({port_feed(Some{M.Spot{k, Game.Conveyor{}, x, y, Game.South{}}}, Game.East{}, item, r) == Feed{None{}, False{}, item, r} : Feed}, M.clash(e))
            case Game.Titanium{}:
              match f:
                case Game.East{}:
                  {==}
                case Game.North{}:
                  Empty.absurd({port_feed(Some{M.Spot{k, Game.Titanium{}, x, y, Game.North{}}}, Game.East{}, item, r) == Feed{None{}, False{}, item, r} : Feed}, M.clash(e))
                case Game.West{}:
                  Empty.absurd({port_feed(Some{M.Spot{k, Game.Titanium{}, x, y, Game.West{}}}, Game.East{}, item, r) == Feed{None{}, False{}, item, r} : Feed}, M.clash(e))
                case Game.South{}:
                  Empty.absurd({port_feed(Some{M.Spot{k, Game.Titanium{}, x, y, Game.South{}}}, Game.East{}, item, r) == Feed{None{}, False{}, item, r} : Feed}, M.clash(e))
            case Game.Node{}:
              match f:
                case Game.East{}:
                  Empty.absurd({port_feed(Some{M.Spot{k, Game.Node{}, x, y, Game.East{}}}, Game.East{}, item, r) == Feed{None{}, False{}, item, r} : Feed}, M.clash(e))
                case Game.North{}:
                  Empty.absurd({port_feed(Some{M.Spot{k, Game.Node{}, x, y, Game.North{}}}, Game.East{}, item, r) == Feed{None{}, False{}, item, r} : Feed}, M.clash(e))
                case Game.West{}:
                  Empty.absurd({port_feed(Some{M.Spot{k, Game.Node{}, x, y, Game.West{}}}, Game.East{}, item, r) == Feed{None{}, False{}, item, r} : Feed}, M.clash(e))
                case Game.South{}:
                  Empty.absurd({port_feed(Some{M.Spot{k, Game.Node{}, x, y, Game.South{}}}, Game.East{}, item, r) == Feed{None{}, False{}, item, r} : Feed}, M.clash(e))

def sink_same(+x: Nat, +y: Nat, rot: Game.Rot, +left: Nat, +bottom: Nat, +right: Nat) ->
    {is_out([Outlet{right, bottom, Game.East{}}], x, y, rot) == M.is_sink(M.Box{left, bottom, right}, x, y, rot) : Bool}:
  match rot:
    case Game.East{}:
      or_false(Nat.is_eq(x, right) && Nat.is_eq(y, bottom))
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def first_node(rest: +List<Game.Tile>) -> Maybe<&2, Game.Tile>:
  match rest:
    case Nil{}:
      None{}
    case Con{Game.Tile{Game.Node{}, x, y, rot, links}, more}:
      Some{Game.Tile{Game.Node{}, x, y, rot, links}}
    case Con{t, more}:
      first_node(more)

def grid_from(n: Maybe<&2, Game.Tile>, +tiles: +List<Game.Tile>) -> M.Power:
  match n:
    case None{}:
      M.Off{}
    case Some{Game.Tile{b, +x, +y, rot, links}}:
      M.grid.at(M.link_all(links, tiles, x, y, Nil{}), x, y)

def poles_from(n: Maybe<&2, Game.Tile>, +tiles: +List<Game.Tile>, +grid: +List<Game.Link>) -> +List<Pole>:
  match n:
    case None{}:
      Nil{}
    case Some{Game.Tile{b, +x, +y, rot, +links}}:
      [Pole{x, y, links, M.link_all(links, tiles, x, y, Nil{}), listed(grid, x, y)}]

def spots_from(n: Maybe<&2, Game.Tile>) -> +List<Game.Link>:
  match n:
    case None{}:
      Nil{}
    case Some{Game.Tile{b, x, y, rot, links}}:
      [Game.Link{x, y}]

def grid_first(rest: +List<Game.Tile>, +tiles: +List<Game.Tile>) ->
    {M.grid(rest, tiles) == grid_from(first_node(rest), tiles) : M.Power}:
  match rest:
    case Nil{}:
      {==}
    case Con{Game.Tile{Game.Node{}, x, y, r, ls}, +more}:
      {==}
    case Con{Game.Tile{Game.Smelter{}, x, y, r, ls}, +more}:
      grid_first(more, tiles)
    case Con{Game.Tile{Game.Conveyor{}, x, y, r, ls}, +more}:
      grid_first(more, tiles)
    case Con{Game.Tile{Game.Titanium{}, x, y, r, ls}, +more}:
      grid_first(more, tiles)

def no_poles(rest: +List<Game.Tile>, +tiles: +List<Game.Tile>, +grid: +List<Game.Link>,
  e: M.Yes(Nat.is_eq(M.count_nodes(rest), 0n))) -> {poles(rest, tiles, grid) == Nil{} : +List<Pole>}:
  match rest:
    case Nil{}:
      {==}
    case Con{Game.Tile{Game.Node{}, x, y, r, ls}, +more}:
      Empty.absurd({poles(Con{Game.Tile{Game.Node{}, x, y, r, ls}, more}, tiles, grid) == Nil{} : +List<Pole>}, M.clash(e))
    case Con{Game.Tile{Game.Smelter{}, x, y, r, ls}, +more}:
      no_poles(more, tiles, grid, e)
    case Con{Game.Tile{Game.Conveyor{}, x, y, r, ls}, +more}:
      no_poles(more, tiles, grid, e)
    case Con{Game.Tile{Game.Titanium{}, x, y, r, ls}, +more}:
      no_poles(more, tiles, grid, e)

def no_spots(rest: +List<Game.Tile>, e: M.Yes(Nat.is_eq(M.count_nodes(rest), 0n))) ->
    {node_spots(rest) == Nil{} : +List<Game.Link>}:
  match rest:
    case Nil{}:
      {==}
    case Con{Game.Tile{Game.Node{}, x, y, r, ls}, +more}:
      Empty.absurd({node_spots(Con{Game.Tile{Game.Node{}, x, y, r, ls}, more}) == Nil{} : +List<Game.Link>}, M.clash(e))
    case Con{Game.Tile{Game.Smelter{}, x, y, r, ls}, +more}:
      no_spots(more, e)
    case Con{Game.Tile{Game.Conveyor{}, x, y, r, ls}, +more}:
      no_spots(more, e)
    case Con{Game.Tile{Game.Titanium{}, x, y, r, ls}, +more}:
      no_spots(more, e)

def one_pole(rest: +List<Game.Tile>, +tiles: +List<Game.Tile>, +grid: +List<Game.Link>,
  e: M.Yes(Nat.is_eq(M.count_nodes(rest), 1n))) ->
    {poles(rest, tiles, grid) == poles_from(first_node(rest), tiles, grid) : +List<Pole>}:
  match rest:
    case Nil{}:
      Empty.absurd({poles(Nil{}, tiles, grid) == poles_from(first_node(Nil{}), tiles, grid) : +List<Pole>}, M.clash(e))
    case Con{Game.Tile{Game.Node{}, +x, +y, r, +ls}, +more}:
      Equal.cong(+List<Pole>, +List<Pole>, t => Pole{x, y, ls, M.link_all(ls, tiles, x, y, Nil{}), listed(grid, x, y)} <> t,
        poles(more, tiles, grid), Nil{}, no_poles(more, tiles, grid, e))
    case Con{Game.Tile{Game.Smelter{}, x, y, r, ls}, +more}:
      one_pole(more, tiles, grid, e)
    case Con{Game.Tile{Game.Conveyor{}, x, y, r, ls}, +more}:
      one_pole(more, tiles, grid, e)
    case Con{Game.Tile{Game.Titanium{}, x, y, r, ls}, +more}:
      one_pole(more, tiles, grid, e)

def one_spot(rest: +List<Game.Tile>, e: M.Yes(Nat.is_eq(M.count_nodes(rest), 1n))) ->
    {node_spots(rest) == spots_from(first_node(rest)) : +List<Game.Link>}:
  match rest:
    case Nil{}:
      Empty.absurd({node_spots(Nil{}) == spots_from(first_node(Nil{})) : +List<Game.Link>}, M.clash(e))
    case Con{Game.Tile{Game.Node{}, +x, +y, r, ls}, +more}:
      Equal.cong(+List<Game.Link>, +List<Game.Link>, t => Game.Link{x, y} <> t, node_spots(more), Nil{}, no_spots(more, e))
    case Con{Game.Tile{Game.Smelter{}, x, y, r, ls}, +more}:
      one_spot(more, e)
    case Con{Game.Tile{Game.Conveyor{}, x, y, r, ls}, +more}:
      one_spot(more, e)
    case Con{Game.Tile{Game.Titanium{}, x, y, r, ls}, +more}:
      one_spot(more, e)

# With one node the network is Machine's: the grid powers it if it has room.
def power_bool(g: Bool, e: M.Yes(g), room: Bool, +hs: +List<M.Hub>, +nx: Nat, +ny: Nat, +x: Nat, +y: Nat) ->
    {((((g && room) || False{}) && attached(Pole{nx, ny, Nil{}, hs, g}, x, y)) || False{}) ==
      M.powered(M.energise(hs, room, nx, ny), x, y) : Bool}:
  match g:
    case True{}:
      match room:
        case True{}:
          or_false(Maybe.is_some(&2, Game.Rot, M.touch(x, y, nx, ny)) || M.linked_at(hs, x, y))
        case False{}:
          {==}
    case False{}:
      Empty.absurd({((((False{} && room) || False{}) && attached(Pole{nx, ny, Nil{}, hs, False{}}, x, y)) || False{}) ==
        M.powered(M.energise(hs, room, nx, ny), x, y) : Bool}, M.clash(e))

def self_listed(+x: Nat, +y: Nat) -> M.Yes(listed([Game.Link{x, y}], x, y)):
  %Equal.sym(Bool, Nat.is_eq(x, x), True{}, M.nat_same(x)) : M.Yes((_ && Nat.is_eq(y, y)) || False{})
  %Equal.sym(Bool, Nat.is_eq(y, y), True{}, M.nat_same(y)) : M.Yes(_ || False{})
  {==}

def one_power(n: Maybe<&2, Game.Tile>, +tiles: +List<Game.Tile>, +sm: +List<Game.Link>, +x: Nat, +y: Nat) ->
    {on(network(sm, poles_from(n, tiles, spots_from(n))), x, y) == M.powered(grid_from(n, tiles), x, y) : Bool}:
  match n:
    case None{}:
      {==}
    case Some{Game.Tile{b, +nx, +ny, rot, +links}}:
      power_bool(listed([Game.Link{nx, ny}], nx, ny), self_listed(nx, ny),
        Nat.is_lt(List.length(&2, M.Hub, M.link_all(links, tiles, nx, ny, Nil{})), 10n),
        M.link_all(links, tiles, nx, ny, Nil{}), nx, ny, x, y)

law power_same:
  for +tiles: +List<Game.Tile>
  for +e: M.Yes(Nat.is_eq(M.count_nodes(tiles), 1n))
  for +x: Nat
  for +y: Nat
  {on(power(tiles, node_spots(tiles)), x, y) == M.powered(M.grid(tiles, tiles), x, y) : Bool}

def power_same(tiles, e, x, y):
  +f = first_node(tiles)
  +sm = smelters(tiles)
  Equal.trans(Bool, on(network(sm, poles(tiles, tiles, node_spots(tiles))), x, y),
    on(network(sm, poles(tiles, tiles, spots_from(f))), x, y), M.powered(M.grid(tiles, tiles), x, y),
    Equal.cong(+List<Game.Link>, Bool, g => on(network(sm, poles(tiles, tiles, g)), x, y), node_spots(tiles),
      spots_from(f), one_spot(tiles, e)),
    Equal.trans(Bool, on(network(sm, poles(tiles, tiles, spots_from(f))), x, y),
      on(network(sm, poles_from(f, tiles, spots_from(f))), x, y), M.powered(M.grid(tiles, tiles), x, y),
      Equal.cong(+List<Pole>, Bool, ps => on(network(sm, ps), x, y), poles(tiles, tiles, spots_from(f)),
        poles_from(f, tiles, spots_from(f)), one_pole(tiles, tiles, spots_from(f), e)),
      Equal.trans(Bool, on(network(sm, poles_from(f, tiles, spots_from(f))), x, y), M.powered(grid_from(f, tiles), x, y),
        M.powered(M.grid(tiles, tiles), x, y), one_power(f, tiles, sm, x, y),
        Equal.cong(M.Power, Bool, p => M.powered(p, x, y), grid_from(f, tiles), M.grid(tiles, tiles),
          Equal.sym(M.Power, M.grid(tiles, tiles), grid_from(f, tiles), grid_first(tiles, tiles))))))

def cons_eq(-a: M.Part, -b: M.Part, -xs: +List<M.Part>, -ys: +List<M.Part>, e1: {a == b : M.Part},
  e2: {xs == ys : +List<M.Part>}) -> {a <> xs == b <> ys : +List<M.Part>}:
  %e1 : {a <> xs == _ <> ys : +List<M.Part>}
  %e2 : {a <> xs == a <> _ : +List<M.Part>}
  {==}

def old_tail() -> +List<M.Part>:
  [M.Track{18790482, M.Wall{}, False{}}, M.Track{18790482, M.Wall{}, False{}}, M.Fixed{}]

def parts_same(rest: +List<Game.Tile>, +tiles: +List<Game.Tile>, +t: M.Timing, +left: Nat, +bottom: Nat, +right: Nat,
  +e: M.Yes(Nat.is_eq(M.count_nodes(tiles), 1n))) ->
    {parts(rest, tiles, t, [Outlet{right, bottom, Game.East{}}], power(tiles, node_spots(tiles)), old_tail()) ==
      M.parts(rest, tiles, t, M.Box{left, bottom, right}, M.grid(tiles, tiles)) : +List<M.Part>}:
  match rest:
    case Nil{}:
      {==}
    case Con{Game.Tile{block, +x, +y, +rot, links}, +more}:
      match block:
        case Game.Smelter{}:
          cons_eq(M.oven(t, on(power(tiles, node_spots(tiles)), x, y), M.outs(tiles, 0n, x, y)),
            M.oven(t, M.powered(M.grid(tiles, tiles), x, y), M.outs(tiles, 0n, x, y)),
            parts(more, tiles, t, [Outlet{right, bottom, Game.East{}}], power(tiles, node_spots(tiles)), old_tail()),
            M.parts(more, tiles, t, M.Box{left, bottom, right}, M.grid(tiles, tiles)),
            Equal.cong(Bool, M.Part, b => M.oven(t, b, M.outs(tiles, 0n, x, y)), on(power(tiles, node_spots(tiles)), x, y),
              M.powered(M.grid(tiles, tiles), x, y), power_same(tiles, e, x, y)), parts_same(more, tiles, t, left, bottom, right, e))
        case Game.Conveyor{}:
          cons_eq(M.port_track(is_out([Outlet{right, bottom, Game.East{}}], x, y, rot), 18790482, rot, tiles, x, y),
            M.port_track(M.is_sink(M.Box{left, bottom, right}, x, y, rot), 18790482, rot, tiles, x, y),
            parts(more, tiles, t, [Outlet{right, bottom, Game.East{}}], power(tiles, node_spots(tiles)), old_tail()),
            M.parts(more, tiles, t, M.Box{left, bottom, right}, M.grid(tiles, tiles)),
            Equal.cong(Bool, M.Part, b => M.port_track(b, 18790482, rot, tiles, x, y),
              is_out([Outlet{right, bottom, Game.East{}}], x, y, rot), M.is_sink(M.Box{left, bottom, right}, x, y, rot),
              sink_same(x, y, rot, left, bottom, right)), parts_same(more, tiles, t, left, bottom, right, e))
        case Game.Titanium{}:
          cons_eq(M.port_track(is_out([Outlet{right, bottom, Game.East{}}], x, y, rot), 43003360, rot, tiles, x, y),
            M.port_track(M.is_sink(M.Box{left, bottom, right}, x, y, rot), 43003360, rot, tiles, x, y),
            parts(more, tiles, t, [Outlet{right, bottom, Game.East{}}], power(tiles, node_spots(tiles)), old_tail()),
            M.parts(more, tiles, t, M.Box{left, bottom, right}, M.grid(tiles, tiles)),
            Equal.cong(Bool, M.Part, b => M.port_track(b, 43003360, rot, tiles, x, y),
              is_out([Outlet{right, bottom, Game.East{}}], x, y, rot), M.is_sink(M.Box{left, bottom, right}, x, y, rot),
              sink_same(x, y, rot, left, bottom, right)), parts_same(more, tiles, t, left, bottom, right, e))
        case Game.Node{}:
          Equal.cong(+List<M.Part>, +List<M.Part>, ps => M.Fixed{} <> ps,
            parts(more, tiles, t, [Outlet{right, bottom, Game.East{}}], power(tiles, node_spots(tiles)), old_tail()),
            M.parts(more, tiles, t, M.Box{left, bottom, right}, M.grid(tiles, tiles)), parts_same(more, tiles, t, left, bottom, right, e))

def booted(+ps: +List<M.Part>, +f1: Feed, +f2: Feed, +o: +List<Nat>, +fault: Bool) -> Live:
  Live{Plant{ps, [f1, f2]}, State{M.fresh_all(ps), o, [0n, 0n], 0n, fault}}

def booted_eq(-a: +List<M.Part>, -a2: +List<M.Part>, -b: Feed, -b2: Feed, -c: Feed, -c2: Feed,
  -d: +List<Nat>, -d2: +List<Nat>, -f: Bool, -f2: Bool, ea: {a == a2 : +List<M.Part>}, eb: {b == b2 : Feed},
  ec: {c == c2 : Feed}, ed: {d == d2 : +List<Nat>}, ef: {f == f2 : Bool}) ->
    {booted(a, b, c, d, f) == booted(a2, b2, c2, d2, f2) : Live}:
  %ea : {booted(a, b, c, d, f) == booted(_, b2, c2, d2, f2) : Live}
  %eb : {booted(a, b, c, d, f) == booted(a, _, c2, d2, f2) : Live}
  %ec : {booted(a, b, c, d, f) == booted(a, b, _, d2, f2) : Live}
  %ed : {booted(a, b, c, d, f) == booted(a, b, c, _, f2) : Live}
  %ef : {booted(a, b, c, d, f) == booted(a, b, c, d, _) : Live}
  {==}

def not_eq(-a: Bool, -b: Bool, x: M.Yes(a), y: M.Yes(b)) -> {Bool.not(a) == Bool.not(b) : Bool}:
  %Equal.sym(Bool, a, True{}, x) : {Bool.not(_) == Bool.not(b) : Bool}
  %Equal.sym(Bool, b, True{}, y) : {Bool.not(True{}) == Bool.not(_) : Bool}
  {==}

def init_box(+w: Nat, +h: Nat, +tiles: +List<Game.Tile>, b: M.Box, q: Rate.Request,
  +e: M.Yes(Nat.is_eq(M.count_nodes(tiles), 1n)), +pt: M.Yes(M.ports(tiles, b)),
  pl: M.Yes(Place.placeable(Game.Layout{w, h, tiles})), tr: M.Yes(M.trial(Game.Layout{w, h, tiles}))) ->
    {boot(compile(job(old_ports(b, Game.Layout{w, h, tiles}, q, node_spots(tiles)))),
        old_ports(b, Game.Layout{w, h, tiles}, q, node_spots(tiles))) ==
      lift(M.boot(M.assemble(tiles, b, M.Nominal{}, q), Game.Layout{w, h, tiles})) : Live}:
  match b:
    case M.Box{+left, +bottom, +right}:
      match q:
        case Rate.Request{wanted, +coal, +sand}:
          +r0 = M.right(Nat.is_lt(left, right), M.is_port(tiles, left, bottom) &&
            (M.is_port(tiles, left, 1n+bottom) && M.is_port(tiles, right, bottom)), pt)
          +r1 = M.right(M.is_port(tiles, left, bottom), M.is_port(tiles, left, 1n+bottom) && M.is_port(tiles, right, bottom), r0)
          +c0 = M.left(M.is_port(tiles, left, bottom), M.is_port(tiles, left, 1n+bottom) && M.is_port(tiles, right, bottom), r0)
          +s0 = M.left(M.is_port(tiles, left, 1n+bottom), M.is_port(tiles, right, bottom), r1)
          booted_eq(
            parts(tiles, tiles, M.Nominal{}, [Outlet{right, bottom, Game.East{}}], power(tiles, node_spots(tiles)), old_tail()),
            M.parts(tiles, tiles, M.Nominal{}, M.Box{left, bottom, right}, M.grid(tiles, tiles)),
            port_feed(M.find(tiles, 0n, 1n+left, 1n+bottom), Game.East{}, M.Coal{}, Rate.per_tick(coal)),
            Feed{M.port_of(M.find(tiles, 0n, 1n+left, 1n+bottom)), False{}, M.Coal{}, Rate.per_tick(coal)},
            port_feed(M.find(tiles, 0n, 1n+left, 2n+bottom), Game.East{}, M.Sand{}, Rate.per_tick(sand)),
            Feed{M.port_of(M.find(tiles, 0n, 1n+left, 2n+bottom)), False{}, M.Sand{}, Rate.per_tick(sand)},
            order(tiles, 0n, 3n), M.order(tiles, 0n),
            Bool.not(Place.placeable(Game.Layout{w, h, tiles})), Bool.not(M.trial(Game.Layout{w, h, tiles})),
            parts_same(tiles, tiles, M.Nominal{}, left, bottom, right, e),
            feed_agree(M.find(tiles, 0n, 1n+left, 1n+bottom), M.Coal{}, Rate.per_tick(coal), c0),
            feed_agree(M.find(tiles, 0n, 1n+left, 2n+bottom), M.Sand{}, Rate.per_tick(sand), s0),
            order_same(tiles, 0n), not_eq(Place.placeable(Game.Layout{w, h, tiles}), M.trial(Game.Layout{w, h, tiles}), pl, tr))

# A print legal under the old rule, given its old ports, starts as the old machine.
law init_same:
  for +l: Game.Layout
  for +q: Rate.Request
  for +ok: M.Yes(M.trial(l))
  {init(job(old_design(l, q))) == lift(M.init(M.Job{l, q, M.Nominal{}})) : Live}

def init_same(l, q, ok):
  match l:
    case Game.Layout{+w, +h, +tiles}:
      +tt = M.right(Place.placeable(Game.Layout{w, h, tiles}), M.trial.tiles(tiles), ok)
      +r0 = M.right(Nat.is_eq(M.count_nodes(tiles), 1n), Nat.is_lt(0n, M.count_smelters(tiles)) &&
        M.ports(tiles, M.box_of(tiles)), tt)
      init_box(w, h, tiles, M.box_of(tiles), q,
        M.left(Nat.is_eq(M.count_nodes(tiles), 1n), Nat.is_lt(0n, M.count_smelters(tiles)) && M.ports(tiles, M.box_of(tiles)), tt),
        M.right(Nat.is_lt(0n, M.count_smelters(tiles)), M.ports(tiles, M.box_of(tiles)), r0),
        M.left(Place.placeable(Game.Layout{w, h, tiles}), M.trial.tiles(tiles), ok), ok)

# A print legal under the old rule keeps its service when given its old ports:
# n copies of old_design(l, share) serve q exactly when Runs.runs says the old
# model's copies do.
law keeps_service:
  for +q: Rate.Request
  for +l: Game.Layout
  for +n: Nat
  for +ok: M.Yes(M.trial(l))
  for claim: Runs.runs(q, l, n)
  serves(job(old_design(l, M.split(q, Nat.sub(n, 1n)))), q, n)

def keeps_service(q, l, n, ok, claim):
  %Equal.sym(Live, init(job(old_design(l, M.split(q, Nat.sub(n, 1n))))),
    lift(M.init(M.Job{l, M.split(q, Nat.sub(n, 1n)), M.Nominal{}})), init_same(l, M.split(q, Nat.sub(n, 1n)), ok)) :
    Service.serves(~Live, ~step, ~silicon, ~coal, ~sand, q, _, n)
  serves_up(q, M.init(M.Job{l, M.split(q, Nat.sub(n, 1n)), M.Nominal{}}), n, claim)

law loses_nothing:
  for +q: Rate.Request
  for +l: Game.Layout
  for +n: Nat
  for +ok: M.Yes(M.trial(l))
  for claim: serves(job(old_design(l, M.split(q, Nat.sub(n, 1n)))), q, n)
  Runs.runs(q, l, n)

def loses_nothing(q, l, n, ok, claim):
  serves_down(q, M.init(M.Job{l, M.split(q, Nat.sub(n, 1n)), M.Nominal{}}), n,
    (%init_same(l, M.split(q, Nat.sub(n, 1n)), ok) : Service.serves(~Live, ~step, ~silicon, ~coal, ~sand, q, _, n);
      claim))

# ---- Runs ----

# The copies share the request equally: each one's inlets add up to at most
# its share, and the design obeys every port rule (legal).
def runs(+q: Rate.Request, +d: Design, +n: Nat) -> Type:
  M.Yes(legal(d, M.split(q, Nat.sub(n, 1n)))) & serves(job(d), q, n)

def serves_decide(+j: Job, q: Rate.Request, +n: Nat) -> serves(j, q, n) | (serves(j, q, n) -> Empty):
  Service.decide_from(~Live, ~step, ~silicon, ~coal, ~sand, ~beat, ~beats, q, init(j), n, repeat(j))

def fst_of(-A: Type, -B: Type, p: A & B) -> A:
  (a, b) = p
  a

def snd_of(-A: Type, -B: Type, p: A & B) -> B:
  (a, b) = p
  b

def gate(b: Bool, -P: Type, d: P | (P -> Empty)) -> (M.Yes(b) & P) | ((M.Yes(b) & P) -> Empty):
  match b:
    case True{}:
      match d:
        case Inl{p}:
          Inl{({==}, p)}
        case Inr{no}:
          Inr{both => no(snd_of(M.Yes(True{}), P, both))}
    case False{}:
      Inr{both => M.clash(fst_of(M.Yes(False{}), P, both))}

# Always answers: the legality check, then the repeat of one copy.
def decide(+q: Rate.Request, +d: Design, +n: Nat) -> runs(q, d, n) | (runs(q, d, n) -> Empty):
  gate(legal(d, M.split(q, Nat.sub(n, 1n))), serves(job(d), q, n), serves_decide(job(d), q, n))
