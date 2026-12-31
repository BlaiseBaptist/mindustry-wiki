import Base
import ./AnySupply.bend as S
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R

# The official law for prints whose makers drink a liquid from outside: GenLaw.works
# for the items, and a condition on the pipes that a computation settles (laid
# and enough).
#
# What is taken for granted: a maker that a source reaches always has enough of
# its liquid. The game's float amounts aren't in here. So these prints still
# have to be run in the game or a simulator of it. A phase conduit is taken to
# have its power.

# ---- Pipes ----

# Near: bridge-conduit. Far: phase-conduit. Hub: liquid-router. Box: liquid-container.
# Tank: liquid-tank. Cross: liquid-junction.
type Pipe is Data:
  Conduit{}
  Pulse{}
  Plated{}
  Hub{}
  Box{}
  Tank{}
  Cross{}
  Near{}
  Far{}

# x, y is the lower left tile, to the absolute target of a bridge.
type Pipes is Data:
  Laid{pipe: Pipe, x: Nat, y: Nat, rot: Game.Rot, to: Maybe<&2, Game.Link>}

# Where a liquid comes in, from an outside conduit on that side. Units a second.
type Source is Data:
  Source{x: Nat, y: Nat, from: Game.Rot, rate: R.Rate}

# A block of the same size, for where pipes stand.
def foot_block(k: Pipe) -> G.Block:
  match k:
    case Box{}:
      G.Large{}
    case Tank{}:
      G.Driver{}
    case o:
      G.Node{}

# Build cost, summed over item types (explore/facts/facts.json).
def pipe_cost(k: Pipe) -> Nat:
  match k:
    case Conduit{}:
      1n
    case Pulse{}:
      3n
    case Plated{}:
      4n
    case Hub{}:
      6n
    case Box{}:
      25n
    case Tank{}:
      70n
    case Cross{}:
      12n
    case Near{}:
      12n
    case Far{}:
      42n

def foot(p: Pipes) -> G.Tile:
  match p:
    case Laid{k, x, y, rot, to}:
      G.Tile{foot_block(k), x, y, rot, None{}, None{}, []}

def feet(ps: +List<Pipes>) -> +List<G.Tile>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{p, r}:
      foot(p) <> feet(r)

# ---- Where a liquid gets ----

# What sends a liquid into a tile. Sealed: a plated conduit, which doesn't leak.
type Giver is Data:
  ByConduit{}
  BySealed{}
  ByCross{}
  BySpan{}
  ByOther{}

# A liquid going into the tile x - 1, y - 1 in this direction. The places are one
# more than the tiles', so that one left of the print has a place too.
type Jet is Data:
  Jet{x: Nat, y: Nat, dir: Game.Rot, by: Giver}

def ahead(+x: Nat, +y: Nat, +dir: Game.Rot, by: Giver) -> Jet:
  match dir:
    case Game.East{}:
      Jet{1n+x, y, Game.East{}, by}
    case Game.North{}:
      Jet{x, 1n+y, Game.North{}, by}
    case Game.West{}:
      Jet{Nat.sub(x, 1n), y, Game.West{}, by}
    case Game.South{}:
      Jet{x, Nat.sub(y, 1n), Game.South{}, by}

# All the tiles beside a square of side s whose lower left place is x, y.
def around(n: Nat, +x: Nat, +y: Nat, +s: Nat) -> +List<Jet>:
  match n:
    case 0n:
      Nil{}
    case 1n++i:
      Jet{Nat.add(x, s), Nat.add(y, i), Game.East{}, ByOther{}} <> (Jet{Nat.add(x, i), Nat.add(y, s), Game.North{}, ByOther{}} <>
        (Jet{Nat.sub(x, 1n), Nat.add(y, i), Game.West{}, ByOther{}} <> (Jet{Nat.add(x, i), Nat.sub(y, 1n), Game.South{}, ByOther{}} <> around(i, x, y, s))))

def either(b: Bool, x: Game.Rot, y: Game.Rot) -> Game.Rot:
  match b:
    case True{}:
      x
    case False{}:
      y

# The direction from one tile to another in its row or column.
def bearing(+x: Nat, +y: Nat, +u: Nat, +v: Nat) -> Game.Rot:
  either(Nat.is_eq(y, v), either(Nat.is_lt(x, u), Game.East{}, Game.West{}), either(Nat.is_lt(y, v), Game.North{}, Game.South{}))

# Conduits give forward, the others all round, a linked bridge to its end. The
# end of a bridge doesn't give to the side the bridge comes from; that is left out.
def mouths(p: Pipes) -> +List<Jet>:
  match p:
    case Laid{k, +x, +y, +rot, to}:
      match k:
        case Conduit{}:
          [ahead(1n+x, 1n+y, rot, ByConduit{})]
        case Pulse{}:
          [ahead(1n+x, 1n+y, rot, ByConduit{})]
        case Plated{}:
          [ahead(1n+x, 1n+y, rot, BySealed{})]
        case Cross{}:
          Nil{}
        case Hub{}:
          around(1n, 1n+x, 1n+y, 1n)
        case Box{}:
          around(2n, 1n+x, 1n+y, 2n)
        case Tank{}:
          around(3n, 1n+x, 1n+y, 3n)
        case bridge:
          match to:
            case None{}:
              around(1n, 1n+x, 1n+y, 1n)
            case Some{Game.Link{+u, +v}}:
              [Jet{1n+u, 1n+v, bearing(x, y, u, v), BySpan{}}]

def spans(g: Giver) -> Bool:
  match g:
    case BySpan{}:
      True{}
    case o:
      False{}

def piped(g: Giver) -> Bool:
  match g:
    case ByConduit{}:
      True{}
    case BySealed{}:
      True{}
    case ByCross{}:
      True{}
    case o:
      False{}

def leaks(g: Giver) -> Bool:
  match g:
    case ByConduit{}:
      True{}
    case o:
      False{}

# acceptLiquid by where it comes from. A conduit takes nothing from in front, a
# plated one only from pipes or from behind, and a bridge only over its link or if
# it is linked itself, and then not from the side of its link.
def lets_in(p: Pipes, +dir: Game.Rot, +by: Giver) -> Bool:
  match p:
    case Laid{k, +x, +y, +rot, to}:
      match k:
        case Conduit{}:
          Bool.not(spans(by)) && Bool.not(P.same_rot(dir, B.back(rot)))
        case Pulse{}:
          Bool.not(spans(by)) && Bool.not(P.same_rot(dir, B.back(rot)))
        case Plated{}:
          Bool.not(spans(by)) && (Bool.not(P.same_rot(dir, B.back(rot))) && (piped(by) || P.same_rot(dir, rot)))
        case Hub{}:
          Bool.not(spans(by))
        case Box{}:
          Bool.not(spans(by))
        case Tank{}:
          Bool.not(spans(by))
        case Cross{}:
          Bool.not(spans(by))
        case bridge:
          match to:
            case None{}:
              spans(by)
            case Some{Game.Link{u, v}}:
              spans(by) || Bool.not(P.same_rot(dir, B.back(bearing(x, y, u, v))))

def is_cross(k: Pipe) -> Bool:
  match k:
    case Cross{}:
      True{}
    case o:
      False{}

type Found is Data:
  Nothing{}
  Here{index: Nat, pipe: Pipes}

def pick_found(b: Bool, k: Nat, p: Pipes, rest: Unit -> Found) -> Found:
  match b:
    case True{}:
      Here{k, p}
    case False{}:
      rest(Unit{})

# The tile t covers the place x, y.
def on(t: G.Tile, +x: Nat, +y: Nat) -> Bool:
  match t:
    case G.Tile{+b, +tx, +ty, rot, item, to, links}:
      ((Nat.is_lt(tx, x) && Nat.is_le(x, Nat.add(tx, G.size(b)))) && (Nat.is_lt(ty, y) && Nat.is_le(y, Nat.add(ty, G.size(b)))))

def pipe_at(ps: +List<Pipes>, +k: Nat, +x: Nat, +y: Nat) -> Found:
  match ps:
    case Nil{}:
      Nothing{}
    case Con{+p, rest}:
      pick_found(on(foot(p), x, y), k, p, u => pipe_at(rest, 1n+k, x, y))

def among(xs: +List<Nat>, +i: Nat) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{x, r}:
      Nat.is_eq(x, i) || among(r, i)

# After a jet has met pipe i: what it opens, and the pipes that are full by now.
type Wash is Data:
  Wash{open: +List<Jet>, full: +List<Nat>}

def opened(go: Bool, cross: Bool, +i: Nat, p: Pipes, x: Nat, y: Nat, dir: Game.Rot, +full: +List<Nat>, rest: +List<Jet>) -> Wash:
  match go cross:
    case False{} _:
      Wash{rest, full}
    case True{} True{}:
      Wash{ahead(x, y, dir, ByCross{}) <> rest, full}
    case True{} False{}:
      Wash{List.append(&2, Jet, mouths(p), rest), i <> full}

def meets(f: Found, j: Jet, +full: +List<Nat>, rest: +List<Jet>) -> Wash:
  match f j:
    case Nothing{} _:
      Wash{rest, full}
    case Here{+i, Laid{+k, +px, +py, +rot, +to}} Jet{+x, +y, +dir, +by}:
      opened(lets_in(Laid{k, px, py, rot, to}, dir, by) && Bool.not(among(full, i)), is_cross(k), i, Laid{k, px, py, rot, to}, x, y, dir, full, rest)

# All jets there will be, those of w first.
def flood(fuel: Nat, w: Wash, +ps: +List<Pipes>, done: +List<Jet>) -> +List<Jet>:
  match fuel:
    case 0n:
      done
    case 1n+f:
      match w:
        case Wash{Nil{}, full}:
          done
        case Wash{Con{Jet{+x, +y, +dir, +by}, rest}, +full}:
          flood(f, meets(pipe_at(ps, 0n, x, y), Jet{x, y, dir, by}, full, rest), ps, Jet{x, y, dir, by} <> done)

def into(s: Source) -> Jet:
  match s:
    case Source{x, y, from, rate}:
      Jet{1n+x, 1n+y, B.back(from), ByConduit{}}

# A pipe opens at most 12 jets, once, and a jet goes through each junction once.
def fuel_for(+n: Nat) -> Nat:
  Nat.mul(1n+n, 1n+Nat.mul(12n, n))

def jets(+ps: +List<Pipes>, s: Source) -> +List<Jet>:
  flood(fuel_for(List.length(&2, Pipes, ps)), Wash{[into(s)], Nil{}}, ps, Nil{})

# ---- What a maker drinks ----

# liquid: the game's id. per: units for one item of the goal. names: the makers that drink it.
type Drink is Data:
  Drink{liquid: Nat, per: R.Rate, names: +List<Nat>}

# A request for a recipe with liquids. drinks belongs to the recipe; there: how
# much of each liquid there is to take, units a second, in the order of drinks.
type Order is Data:
  Order{request: L.Request, drinks: +List<Drink>, there: +List<R.Rate>}

# An item print and its pipes. One source for each drink, in that order.
type Wet is Data:
  Wet{dry: G.Design, pipes: +List<Pipes>, sources: +List<Source>}

def dry_of(w: Wet) -> G.Design:
  match w:
    case Wet{d, ps, ss}:
      d

# ---- The pipes are in order ----

# The box around the pipes and the box b.
def around_all(ps: +List<Pipes>, b: B.Bounds) -> B.Bounds:
  match ps:
    case Nil{}:
      b
    case Con{Laid{+k, x, y, rot, to}, r}:
      B.widen(around_all(r, b), x, y, G.size(foot_block(k)))

def box(w: Wet) -> B.Bounds:
  match w:
    case Wet{d, ps, ss}:
      around_all(ps, L.bounds(G.tiles_of(d)))

def ins_out(ins: +List<G.Inlet>, +b: B.Bounds) -> Bool:
  match ins:
    case Nil{}:
      True{}
    case Con{G.Inlet{x, y, from, item, rate}, r}:
      B.looks_out(b, x, y, from) && ins_out(r, b)

def outs_out(outs: +List<P.Outlet>, +b: B.Bounds) -> Bool:
  match outs:
    case Nil{}:
      True{}
    case Con{P.Outlet{x, y, dir}, r}:
      B.looks_out(b, x, y, dir) && outs_out(r, b)

# The item ports look out of the whole print.
def ports_out(d: G.Design, +b: B.Bounds) -> Bool:
  match d:
    case G.Design{layout, ins, outs, grid}:
      ins_out(ins, b) && outs_out(outs, b)

def reach_of(k: Pipe) -> Nat:
  match k:
    case Near{}:
      4n
    case Far{}:
      12n
    case o:
      0n

def same_bridge(a: Pipe, b: Pipe) -> Bool:
  match a b:
    case Near{} Near{}:
      True{}
    case Far{} Far{}:
      True{}
    case _ _:
      False{}

def gap(+a: Nat, +b: Nat) -> Nat:
  Nat.add(Nat.sub(a, b), Nat.sub(b, a))

def ends_at(ps: +List<Pipes>, +k: Pipe, +x: Nat, +y: Nat) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{Laid{j, u, v, rot, to}, r}:
      (same_bridge(k, j) && (Nat.is_eq(u, x) && Nat.is_eq(v, y))) || ends_at(r, k, x, y)

# A link goes to a bridge of the same kind in the row or column, within the range.
def link_ok(p: Pipes, +ps: +List<Pipes>) -> Bool:
  match p:
    case Laid{+k, +x, +y, rot, to}:
      match to:
        case None{}:
          True{}
        case Some{Game.Link{+u, +v}}:
          ends_at(ps, k, u, v) && ((Nat.is_eq(x, u) || Nat.is_eq(y, v)) &&
            (Nat.is_lt(0n, Nat.add(gap(x, u), gap(y, v))) && Nat.is_le(Nat.add(gap(x, u), gap(y, v)), reach_of(k))))

def links_ok(ls: +List<Pipes>, +ps: +List<Pipes>) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case Con{p, r}:
      link_ok(p, ps) && links_ok(r, ps)

def any_on(ts: +List<G.Tile>, +x: Nat, +y: Nat) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case Con{t, r}:
      on(t, x, y) || any_on(r, x, y)

# No conduit pours onto open ground: its jet goes into something of the print. A
# junction with nothing behind it only refuses.
def tight(js: +List<Jet>, +solid: +List<G.Tile>) -> Bool:
  match js:
    case Nil{}:
      True{}
    case Con{Jet{+x, +y, dir, by}, r}:
      (Bool.not(leaks(by)) || any_on(solid, x, y)) && tight(r, solid)

# A jet that isn't a bridge's goes into the tile.
def met(js: +List<Jet>, +t: G.Tile) -> Bool:
  match js:
    case Nil{}:
      False{}
    case Con{Jet{+x, +y, dir, by}, r}:
      (Bool.not(spans(by)) && on(t, x, y)) || met(r, t)

def drinks_here(b: G.Block, +names: +List<Nat>) -> Bool:
  match b:
    case G.Factory{k}:
      among(names, G.name_of(k))
    case o:
      False{}

# Every maker with one of these names is reached.
def all_wet(ts: +List<G.Tile>, +names: +List<Nat>, +js: +List<Jet>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{G.Tile{+b, +x, +y, +rot, +item, +to, +links}, r}:
      (Bool.not(drinks_here(b, names)) || met(js, G.Tile{b, x, y, rot, item, to, links})) && all_wet(r, names, js)

# As for items: the source is at a pipe on the edge that takes it.
def source_in(f: Found, s: Source, +b: B.Bounds) -> Bool:
  match f s:
    case Nothing{} _:
      False{}
    case Here{i, p} Source{x, y, +from, rate}:
      B.looks_out(b, x, y, from) && lets_in(p, B.back(from), ByConduit{})

def source_ok(s: Source, +ps: +List<Pipes>, +b: B.Bounds) -> Bool:
  match s:
    case Source{+x, +y, +from, +rate}:
      source_in(pipe_at(ps, 0n, 1n+x, 1n+y), Source{x, y, from, rate}, b)

def served(+js: +List<Jet>, +names: +List<Nat>, +tiles: +List<G.Tile>, +ps: +List<Pipes>) -> Bool:
  tight(js, List.append(&2, G.Tile, feet(ps), tiles)) && all_wet(tiles, names, js)

# One source for each drink, and it serves all that need it. The rates don't matter.
def drinks_ok(ds: +List<Drink>, ss: +List<Source>, +ps: +List<Pipes>, +tiles: +List<G.Tile>, +b: B.Bounds) -> Bool:
  match ds ss:
    case Nil{} Nil{}:
      True{}
    case Con{Drink{liquid, per, +names}, more} Con{+s, rest}:
      (source_ok(s, ps, b) && served(jets(ps, s), names, tiles, ps)) && drinks_ok(more, rest, ps, tiles, b)
    case _ _:
      False{}

# G.site moves the print by 4 tiles (G.shift), so the pipes have to move along.
def in_order(+d: G.Design, +ps: +List<Pipes>, ss: +List<Source>, ds: +List<Drink>, +b: B.Bounds) -> Bool:
  (B.box_ok(b) && ports_out(d, b)) && ((G.apart(List.append(&2, G.Tile, G.shift(feet(ps)), G.places_of(G.site(d)))) && links_ok(ps, ps)) &&
    drinks_ok(ds, ss, ps, G.tiles_of(d), b))

def laid(ds: +List<Drink>, w: Wet) -> Bool:
  match w:
    case Wet{+d, +ps, ss}:
      in_order(d, ps, ss, ds, around_all(ps, L.bounds(G.tiles_of(d))))

# ---- Supply ----

# What one outside conduit is taken to bring at most (PIPE_MAX_EXTERNAL of the planner).
def most() -> R.Rate:
  R.Rate{600n, 0n}

# w: what a copy is asked for. b: a copy's part of what there is.
def brings(d: Drink, s: Source, +w: R.Rate, b: R.Rate) -> Bool:
  match d s:
    case Drink{liquid, per, names} Source{x, y, from, +rate}:
      R.is_le(L.times(per, w), rate) && (R.is_le(rate, b) && R.is_le(rate, most()))

# extra: the copies beyond the first.
def enough(ds: +List<Drink>, ss: +List<Source>, bs: +List<R.Rate>, +w: R.Rate, +extra: Nat) -> Bool:
  match ds ss bs:
    case Nil{} _ _:
      True{}
    case Con{d, more} Con{s, rest} Con{b, left}:
      brings(d, s, w, M.share(b, extra)) && enough(more, rest, left, w, extra)
    case _ _ _:
      False{}

# ---- The law ----

def plumbed(o: Order, w: Wet, +n: Nat) -> Bool:
  match o w:
    case Order{L.Request{r, want, bs}, +ds, there} Wet{+d, +ps, +ss}:
      laid(ds, Wet{d, ps, ss}) && enough(ds, ss, there, M.share(want, Nat.sub(n, 1n)), Nat.sub(n, 1n))

def request_of(o: Order) -> L.Request:
  match o:
    case Order{q, ds, there}:
      q

def drinks_of(o: Order) -> +List<Drink>:
  match o:
    case Order{q, ds, there}:
      ds

# n copies of w keep the order o.
def works(+o: Order, +w: Wet, +n: Nat) -> Type:
  M.Yes(plumbed(o, w, n)) & L.works(request_of(o), dry_of(w), n)
