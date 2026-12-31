import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenAutoCert.bend as C
import ./GenBlocks.bend as G
import ./Machine.bend as M

# Where an item can end, for GenBlocks: Moves.outs and the tests of AutoDoor and AutoPlan. A sorter or gate holds
# nothing, so an item given to one ends in a block behind it. Which blocks these can be never changes.

# part: the block numbered to. dir and from: how the item gets there.
type Door is Data:
  Door{to: Maybe<&2, Nat>, dir: Game.Rot, from: B.From, part: Maybe<&2, G.Part>}

def through(third: Bool, kind: B.Valve, straight: Bool, front: +List<Door>, right: +List<Door>, left: +List<Door>) -> +List<Door>:
  match third:
    case True{}:
      Nil{}
    case False{}:
      match kind:
        case B.Over{}:
          List.append(&2, Door, front, List.append(&2, Door, right, left))
        case B.Under{}:
          List.append(&2, Door, front, List.append(&2, Door, right, left))
        case o:
          match straight:
            case True{}:
              front
            case False{}:
              List.append(&2, Door, right, left)

# Where an item can end that is given to block `me` in direction dir.
def outs(fuel: Nat, +parts: +List<G.Part>, +me: Maybe<&2, Nat>, part: Maybe<&2, G.Part>, +dir: Game.Rot, +f: B.From, +item: Nat) -> +List<Door>:
  match fuel:
    case 0n:
      Nil{}
    case 1n++p:
      match part:
        case Some{G.Gate{+kind, set, +near}}:
          through(B.third_of(f), kind, G.straight(kind, set, item),
            outs(p, parts, B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), dir, B.onward(me, kind, f), item),
            outs(p, parts, B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item),
            outs(p, parts, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item))
        case o:
          [Door{me, dir, f, o}]

def ends(+ps: +List<G.Part>, +me: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat) -> +List<Door>:
  outs(3n, ps, me, G.part_at(ps, me), dir, f, item)

# ---- One end ----

def to_of(e: Door) -> Maybe<&2, Nat>:
  match e:
    case Door{to, dir, f, part}:
      to

def part_in(e: Door) -> Maybe<&2, G.Part>:
  match e:
    case Door{to, dir, f, part}:
      part

# How an item gets onto a belt: None if never, else whether from the side.
def way_in(e: M.Exit, armored: Bool, belt: Bool) -> Maybe<&2, Bool>:
  match e:
    case M.Into{k, side}:
      match side:
        case False{}:
          Some{False{}}
        case True{}:
          match armored:
            case False{}:
              Some{True{}}
            case True{}:
              match belt:
                case True{}:
                  Some{True{}}
                case False{}:
                  None{}
    case o:
      None{}

def way_of(e: Door) -> Maybe<&2, Bool>:
  match e:
    case Door{to, +dir, +f, Some{G.Track{speed, armored, +rot, front, aligned}}}:
      way_in(M.meet(0n, dir, rot), armored, B.belt_of(f))
    case o:
      None{}

def none_in(x: Maybe<&2, Bool>) -> Bool:
  match x:
    case None{}:
      True{}
    case Some{s}:
      False{}

def no_link(to: Maybe<&2, B.Way>) -> Bool:
  match to:
    case None{}:
      True{}
    case Some{w}:
      False{}

def is_oven(p: Maybe<&2, G.Part>) -> Bool:
  match p:
    case Some{G.Oven{powered, late, gain, full, near}}:
      True{}
    case o:
      False{}

def is_sink(p: Maybe<&2, G.Part>, +goal: Nat) -> Bool:
  match p:
    case Some{G.Sink{g}}:
      Nat.is_eq(g, goal)
    case o:
      False{}

# It never takes the item. used: the makers need it.
def dead_part(part: Maybe<&2, G.Part>, +dir: Game.Rot, +f: B.From, used: Bool) -> Bool:
  match part:
    case None{}:
      True{}
    case Some{G.Track{speed, armored, +rot, front, aligned}}:
      none_in(way_in(M.meet(0n, dir, rot), armored, B.belt_of(f)))
    case Some{G.Oven{powered, late, gain, full, near}}:
      Bool.not(used)
    case Some{G.Span{phase, powered, to, open, near}}:
      no_link(to) && Bool.not(B.link_of(f))
    case Some{G.Fixed{}}:
      True{}
    case o:
      False{}

def dead(+used: Bool, e: Door) -> Bool:
  match e:
    case Door{to, +dir, +f, part}:
      dead_part(part, dir, f, used)

# ---- What a print asks of its ends ----

def is_make(x: Maybe<&2, C.Spot>) -> Bool:
  match x:
    case Some{C.Make{fresh, did, out, g, held, steps, rest}}:
      True{}
    case o:
      False{}

def make_at(+xs: +List<C.Spot>, to: Maybe<&2, Nat>) -> Bool:
  match to:
    case None{}:
      False{}
    case Some{k}:
      is_make(List.get(&2, C.Spot, xs, k))

# An entry of this kind takes the outlet no more than g rounds.
def fits(+g: Nat, +quick: Bool, +side: Bool, w: Maybe<&2, Bool>) -> Bool:
  match w:
    case None{}:
      False{}
    case Some{False{}}:
      Nat.is_le(2n+C.whole(quick), Nat.add(C.room(quick, side), Nat.mul(5n, g))) && Nat.is_le(C.apart(quick), Nat.mul(5n, g))
    case Some{True{}}:
      Nat.is_le(2n+C.half(quick), Nat.add(C.room(quick, side), Nat.mul(5n, g))) && Nat.is_le(C.apart(quick), Nat.mul(5n, g))

# It has room there if the belt has room of this kind.
def ready(side: Bool, w: Maybe<&2, Bool>) -> Bool:
  match side w:
    case s None{}:
      False{}
    case s Some{False{}}:
      True{}
    case True{} Some{True{}}:
      True{}
    case False{} Some{True{}}:
      False{}

def behind(w: Maybe<&2, Bool>) -> Bool:
  match w:
    case Some{False{}}:
      True{}
    case o:
      False{}

# Makes: only into makers. Drops: only on the outlet `out`. Feeds: only on the belt j, from behind. Sells: only into
# a sink for the goal. Opens: into belt j where it has room first. Mouth: into the maker j. The first three allow dead ends.
type Test is Data:
  Makes{xs: +List<C.Spot>, used: Bool}
  Drops{out: Nat, g: Nat, quick: Bool, side: Bool}
  Feeds{j: Nat}
  Sells{goal: Nat}
  Opens{j: Nat, side: Bool}
  Mouth{j: Nat}

def passes(q: Test, +e: Door) -> Bool:
  match q:
    case Makes{xs, used}:
      dead(used, e) || (is_oven(part_in(e)) && make_at(xs, to_of(e)))
    case Drops{out, g, quick, side}:
      dead(False{}, e) || (B.is_place(to_of(e), out) && fits(g, quick, side, way_of(e)))
    case Feeds{j}:
      dead(True{}, e) || (B.is_place(to_of(e), j) && behind(way_of(e)))
    case Sells{goal}:
      is_sink(part_in(e), goal)
    case Opens{j, side}:
      B.is_place(to_of(e), j) && ready(side, way_of(e))
    case Mouth{j}:
      B.is_place(to_of(e), j) && is_oven(part_in(e))

def every(+q: Test, es: +List<Door>) -> Bool:
  match es:
    case Nil{}:
      True{}
    case Con{+e, r}:
      passes(q, e) && every(q, r)

def some(+q: Test, es: +List<Door>) -> Bool:
  match es:
    case Nil{}:
      False{}
    case Con{+e, r}:
      passes(q, e) || some(q, r)

# Where an item of the block i ends that it offers to a neighbour.
def beyond(+ps: +List<G.Part>, +i: Nat, item: Nat, w: B.Way) -> +List<Door>:
  match w:
    case B.Way{to, +dir}:
      ends(ps, Some{to}, dir, B.plain(i), item)

def all_ways(ws: +List<B.Way>, +q: Test, +ps: +List<G.Part>, +i: Nat, +item: Nat) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{w, r}:
      every(q, beyond(ps, i, item, w)) && all_ways(r, q, ps, i, item)

def some_way(ws: +List<B.Way>, +q: Test, +ps: +List<G.Part>, +i: Nat, +item: Nat) -> Bool:
  match ws:
    case Nil{}:
      False{}
    case Con{w, r}:
      some(q, beyond(ps, i, item, w)) || some_way(r, q, ps, i, item)

# As the belt i hands on.
def on_belt(i: Nat) -> B.From:
  B.From{i, True{}, False{}, False{}, False{}, False{}}

# Every maker has an end of its own in the list.
def reaches(xs: +List<C.Spot>, +k: Nat, +es: +List<Door>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      (Bool.not(is_make(Some{x})) || some(Mouth{k}, es)) && reaches(r, 1n+k, es)
