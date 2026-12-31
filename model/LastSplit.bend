import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Handover.bend as H
import ./Last.bend as Last
import ./LastFrame.bend as W
import ./Machine.bend as M
import ./Rate.bend as Rate

# How the last case is split: the designs that let a raw item out before the first silicon exists.
#
# A smelter crafts at its 40th update with coal and sand, so in the first 39 ticks there is no silicon
# anywhere and whatever reaches an outlet is coal or sand. Family(d) names a trail: an inlet and the
# blocks one after another from there to an outlet, each with the next one first among its neighbours.
# The furthest block of the trail that has got an item hands it to the next one after a known number of
# its own updates. Every block is updated once a tick, in whatever order, so the order of the tiles
# does not matter: it only decides which numbers the trail has.
#
# Everything is asked of the compiled print at the named places alone.

# luck: the start that puts the next block first. feed: which inlet. path: the blocks by their numbers
# in the compiled print, from the block the inlet hands to up to the outlet's belt (or what lies behind it).
type Trail is Data:
  Trail{luck: B.Luck, feed: Nat, path: +List<Nat>}

# How far ahead one looks for the end of a belt (60 updates, more than there are). The laws hold for any
# number here, so that nobody has to work out 60 updates of a belt whose speed is not known.
# end: the block is the last one of its trail.
type Pace is Data:
  Pace{end: Bool, far: Nat}

# ---- Where a handed item comes to rest ----

def is_sink(p: Maybe<&2, B.Part>) -> Bool:
  match p:
    case Some{B.Sink{}}:
      True{}
    case o:
      False{}

def is_over(p: Maybe<&2, B.Part>) -> Bool:
  match p:
    case Some{B.Gate{B.Over{}, item, near}}:
      True{}
    case o:
      False{}

# An item put on this belt, at its start or in the middle, is at its end within 1 + k updates.
def quick(+k: Nat, +speed: U32) -> Bool:
  W.soon(k, speed, M.entry(False{})) && W.soon(k, speed, M.entry(True{}))

def or_next(yes: Bool, more: Nat) -> Nat:
  match yes:
    case True{}:
      0n
    case False{}:
      1n+more

# The least such k, counted from k on.
def soonest(fuel: Nat, +k: Nat, +speed: U32) -> Nat:
  match fuel:
    case 0n:
      0n
    case 1n+n:
      or_next(quick(k, speed), soonest(n, 1n+k, speed))

# A belt that takes a neighbour's item from this side.
def entered(p: Maybe<&2, B.Part>, +dir: Game.Rot) -> Bool:
  match p:
    case Some{B.Track{+speed, armored, rot, front, False{}}}:
      Last.enters(M.meet(0n, dir, rot), armored, 60n, speed)
    case o:
      False{}

# The last belt of a trail: what is at its end is out.
def way_out(+far: Nat, +parts: +List<B.Part>, p: Maybe<&2, B.Part>) -> Bool:
  match p:
    case Some{B.Track{+speed, armored, rot, Some{v}, False{}}}:
      quick(far, speed) && is_sink(List.get(&2, B.Part, parts, v))
    case Some{B.Sink{}}:
      True{}
    case o:
      False{}

# The block at `to` keeps an item that comes from f in this direction, if it holds nothing yet.
def rests(p: Maybe<&2, B.Part>, +dir: Game.Rot, f: B.From) -> Bool:
  match p:
    case Some{B.Hub{near}}:
      True{}
    case Some{B.Span{phase, powered, to, open, near}}:
      B.link_of(f) || B.not_ahead(to, dir)
    case Some{B.Sink{}}:
      True{}
    case o:
      entered(o, dir)

def meets(x: M.Exit) -> Bool:
  match x:
    case M.Into{k, side}:
      True{}
    case o:
      False{}

# No item that a gate or sorter passes on in this direction is ever taken here.
def shuts(p: Maybe<&2, B.Part>, +dir: Game.Rot) -> Bool:
  match p:
    case Some{B.Track{speed, armored, rot, front, aligned}}:
      Bool.not(meets(M.meet(0n, dir, rot)))
    case Some{B.Span{phase, powered, to, open, near}}:
      Bool.not(B.not_ahead(to, dir))
    case Some{B.Lifter{set, unit, full}}:
      True{}
    case Some{B.Fixed{}}:
      True{}
    case None{}:
      True{}
    case o:
      False{}

def side(r: Bool, l: Bool, +dir: Game.Rot) -> Maybe<&2, Game.Rot>:
  match r l:
    case True{} _:
      Some{B.left(dir)}
    case False{} True{}:
      Some{B.right(dir)}
    case False{} False{}:
      None{}

def shut_at(+parts: +List<B.Part>, near: B.Four, +dir: Game.Rot) -> Bool:
  shuts(B.part_at(parts, B.pick4(near, dir)), dir)

# Which way a gate or sorter sends every item for sure while the block there takes it: an overflow gate
# and an unset inverted sorter straight on, an underflow gate and an unset sorter to the only side that takes.
def way(kind: B.Valve, item: Maybe<&2, M.Item>, +parts: +List<B.Part>, +near: B.Four, +dir: Game.Rot) -> Maybe<&2, Game.Rot>:
  match kind item:
    case B.Over{} i:
      Some{dir}
    case B.Invert{} None{}:
      Some{dir}
    case B.Under{} i:
      side(shut_at(parts, near, B.right(dir)), shut_at(parts, near, B.left(dir)), dir)
    case B.Sort{} None{}:
      side(shut_at(parts, near, B.right(dir)), shut_at(parts, near, B.left(dir)), dir)
    case B.Invert{} Some{i}:
      None{}
    case B.Sort{} Some{i}:
      None{}

def turns(w: Maybe<&2, Game.Rot>, go: @+d:Game.Rot -> Bool) -> Bool:
  match w:
    case Some{+d}:
      go(d)
    case None{}:
      False{}

# An item handed to `to` comes to rest in block `end`: that is `to` itself, or behind at most two gates or
# sorters, which hold nothing.
def lands(fuel: Nat, +parts: +List<B.Part>, to: Maybe<&2, Nat>, p: Maybe<&2, B.Part>, +dir: Game.Rot, +f: B.From, +end: Nat) -> Bool:
  match fuel to p:
    case 1n+n Some{+k} Some{B.Gate{+kind, item, +near}}:
      Bool.not(B.third_of(f)) && turns(way(kind, item, parts, near, dir), +d => lands(n, parts, B.pick4(near, d), B.part_at(parts, B.pick4(near, d)), d, B.onward(Some{k}, kind, f), end))
    case 1n+n Some{+k} +o:
      Nat.is_eq(k, end) && rests(o, dir, f)
    case _ _ _:
      False{}

# Block i hands its first item on to block `end`.
def hands(+far: Nat, +parts: +List<B.Part>, p: Maybe<&2, B.Part>, +i: Nat, +end: Nat) -> Bool:
  match p:
    case Some{B.Track{+speed, armored, rot, Some{+to}, False{}}}:
      quick(soonest(far, 0n, speed), speed) && lands(3n, parts, Some{to}, List.get(&2, B.Part, parts, to), rot, B.supply(i), end)
    case Some{B.Hub{Con{B.Way{+to, +dir}, more}}}:
      Bool.not(is_over(List.get(&2, B.Part, parts, to))) && lands(3n, parts, Some{to}, List.get(&2, B.Part, parts, to), dir, B.plain(i), end)
    case Some{B.Span{True{}, True{}, Some{B.Way{+to, dir}}, open, near}}:
      lands(3n, parts, Some{to}, List.get(&2, B.Part, parts, to), dir, B.linked(i), end)
    case Some{B.Span{phase, powered, None{}, open, Con{B.Way{+to, +dir}, more}}}:
      B.bit(open, dir) && lands(3n, parts, Some{to}, List.get(&2, B.Part, parts, to), dir, B.plain(i), end)
    case o:
      False{}

def eight(slow: Bool) -> Nat:
  match slow:
    case True{}:
      8n
    case False{}:
      1n

# Within how many of its own updates.
def wait(+far: Nat, +parts: +List<B.Part>, p: Maybe<&2, B.Part>) -> Nat:
  match p:
    case Some{B.Track{+speed, armored, rot, front, aligned}}:
      1n+soonest(far, 0n, speed)
    case Some{B.Hub{Con{B.Way{to, dir}, more}}}:
      eight(B.slow(List.get(&2, B.Part, parts, to)))
    case Some{B.Span{phase, powered, Some{w}, open, near}}:
      3n
    case o:
      1n

# ---- The trail ----

# Each block of the path hands on to the next; a way out ends it.
def leads(path: +List<Nat>, +far: Nat, +parts: +List<B.Part>) -> Bool:
  match path:
    case Nil{}:
      False{}
    case Con{+i, Nil{}}:
      way_out(far, parts, List.get(&2, B.Part, parts, i))
    case Con{+i, Con{+j, rest}}:
      hands(far, parts, List.get(&2, B.Part, parts, i), i, j) && leads(j <> rest, far, parts)

def waits(path: +List<Nat>, +far: Nat, +parts: +List<B.Part>) -> Nat:
  match path:
    case Nil{}:
      0n
    case Con{+i, Nil{}}:
      0n
    case Con{+i, Con{j, rest}}:
      Nat.add(wait(far, parts, List.get(&2, B.Part, parts, i)), waits(j <> rest, far, parts))

def distinct(path: +List<Nat>) -> Bool:
  match path:
    case Nil{}:
      True{}
    case Con{+i, +rest}:
      Bool.not(B.has_nat(rest, i)) && distinct(rest)

def head_of(path: +List<Nat>) -> Nat:
  match path:
    case Nil{}:
      0n
    case Con{i, rest}:
      i

# The inlet's backlog has reached a whole item after n ticks.
def due_by(n: Nat, +r: Rate.Rate) -> Bool:
  Nat.is_lt(0n, Rate.den(r)) && Nat.is_le(Rate.den(r), Nat.mul(n, Rate.num(r)))

def fed_first(f: Maybe<&2, B.Feed>, +parts: +List<B.Part>, +n: Nat, +end: Nat) -> Bool:
  match f:
    case Some{B.Feed{+entry, +dir, back, item, +rate}}:
      H.raw(item) && (due_by(n, rate) && lands(3n, parts, entry, B.part_at(parts, entry), dir, B.supply(back), end))
    case None{}:
      False{}

def parts_of(m: B.Plant) -> +List<B.Part>:
  match m:
    case B.Plant{parts, feeds}:
      parts

def feeds_of(m: B.Plant) -> +List<B.Feed>:
  match m:
    case B.Plant{parts, feeds}:
      feeds

# The inlets give as much as they carry (Last.filled), at the start `luck`.
def job_of(+d: B.Design, +l: B.Luck) -> B.Job:
  B.Job{Last.filled(d), M.Nominal{}, l}

# A smelter on Nominal timing: one step a tick, 40 to a craft.
def even(p: B.Part) -> Bool:
  match p:
    case B.Oven{on, gain, full, near}:
      U32.is_eq(gain, 1) && U32.is_eq(full, 40)
    case o:
      True{}

def rushes(+far: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, t: Trail) -> Bool:
  match t:
    case Trail{l, +k, +path}:
      (leads(path, far, parts) && distinct(path)) && fed_first(List.get(&2, B.Feed, feeds, k), parts, Nat.sub(39n, waits(path, far, parts)), head_of(path))

def luck_of(t: Trail) -> B.Luck:
  match t:
    case Trail{l, k, path}:
      l

def rushed(+d: B.Design, +t: Trail) -> Bool:
  +m = B.compile(job_of(d, luck_of(t)))
  rushes(60n, parts_of(m), feeds_of(m), t)

# The seam: `last` refutes these designs for every order of their tiles, `search` shows that the other
# legal listed ones are starved or leaky. This file only states it; family_fails is still to come. It may get wider later (more kinds of trail), never narrower.
def Family(+d: B.Design) -> Type:
  &t:Trail -> M.Yes(rushed(d, t))
