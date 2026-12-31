import Base
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Rate.bend as R
import ./Timing.bend as T

# The certificate of a print, for GenAutoOk.ok, and the sums it has to pass.
# explore/genauto/DESIGN.md explains all of it. Items are places in the recipe's list.
#
# T: ticks of a craft, C: itemCapacity, a craft takes n of an item and makes c, k: makers.

# ---- Belts: updates ----

# quick: a titanium or armored belt, else a conveyor.
def by(quick: Bool, a: Nat, b: Nat) -> Nat:
  match quick:
    case True{}:
      a
    case False{}:
      b

# Updates between two items.
def apart(quick: Bool) -> Nat:
  by(quick, 5n, 12n)

# An item is through after 1 + this many updates: from the start, from the middle.
def whole(quick: Bool) -> Nat:
  by(quick, 12n, 28n)

def half(quick: Bool) -> Nat:
  by(quick, 6n, 14n)

# With no more updates than this to go an item leaves room behind it, or at the side.
def room(quick: Bool, side: Bool) -> Nat:
  match side:
    case False{}:
      by(quick, 7n, 17n)
    case True{}:
      by(quick, 3n, 8n)

def speed(quick: Bool) -> U32:
  match quick:
    case True{}:
      43003360
    case False{}:
      18790482

# ---- What each block is for ----

# fresh: still to be updated in this tick. did: it worked in this tick.
# Make: a maker. out: its outlet, g: how many 5-tick rounds an item of it takes there. held: as in its cell.
#   steps: ticks spent on the craft. rest: T - steps.
# Head: the last block of a supply line, a belt. h: the line's credit. due: when its items are through.
# Drain: an outlet. side: it has room at the side again after s ticks, else behind (counted from the last tick's end).
# Link, Tail: a linked phase conveyor with n items and its end, as in AutoSpot. The link comes to the end from side.
# Idle: updated, but does nothing. Rest: never updated.
type Spot is Data:
  Make{fresh: Bool, did: Bool, out: Nat, g: Nat, held: +List<Nat>, steps: Nat, rest: Nat}
  Head{fresh: Bool, item: Nat, quick: Bool, due: Dr.Due, h: Nat}
  Drain{fresh: Bool, quick: Bool, side: Bool, due: Dr.Due, s: Nat}
  Link{fresh: Bool, item: Nat, n: Nat, odd: Bool, had: Bool, far: Nat}
  Tail{fresh: Bool, item: Nat, n: Nat, r: Nat, h: Nat, from: Nat, side: Game.Rot}
  Idle{fresh: Bool}
  Rest{}

# How the first block of a line is met: a belt, or a phase conveyor whose end is the block far.
type Lip is Data:
  Onto{quick: Bool}
  Thru{far: Nat}

# The way of an item from the outside belt to the makers: the blocks that hold it, in order. The last one
# (Head or Tail) reaches every maker and has the credit. Today `ok` wants one block, or a phase conveyor and its end.
type Line is Data:
  Line{item: Nat, blocks: +List<Nat>, lip: Lip}

# spots: what each block of the site is for, as a print at rest. lines: one for each feed, in the order of the feeds.
# outs: the outlets. k: the makers. top: one less than the blocks that update.
# short: 1 if with the game's floats a craft may take only T - 1 ticks, else 0.
type Cert is Data:
  Cert{spots: +List<Spot>, lines: +List<Line>, outs: +List<Nat>, k: Nat, top: Nat, short: Nat}

# ---- A maker's numbers ----

def need(+mk: G.Maker, +item: Nat) -> Nat:
  G.nth0(G.needs_of(mk), item)

# The least number of ticks between two crafts.
def pace(+mk: G.Maker, +short: Nat) -> Nat:
  Nat.sub(G.ticks_of(mk), short)

# The progress p after n more ticks, if no craft ends.
def after(n: Nat, +gain: U32, +p: U32) -> U32:
  match n:
    case 0n:
      p
    case 1n+r:
      after(r, gain, M.rounded((p + gain : U32)))

# The most that is left of the progress when a craft ends.
def left(+gain: U32, +whole: U32) -> U32:
  (M.rounded(((whole - 1 : U32) + gain : U32)) - whole : U32)

# n more ticks, and no sum gets as large as 2^31.
def quiet(n: Nat, +gain: U32, +p: U32) -> Bool:
  match n:
    case 0n:
      Bool.not(T.tall32(p))
    case 1n+r:
      Bool.not(T.tall32(p)) && (Bool.not(T.tall32((p + gain : U32))) && quiet(r, gain, M.rounded((p + gain : U32))))

# The craft isn't over now, nor in the next n ticks.
def unripe(n: Nat, +gain: U32, +whole: U32, +p: U32) -> Bool:
  match n:
    case 0n:
      U32.is_lt(p, whole)
    case 1n+r:
      U32.is_lt(p, whole) && unripe(r, gain, whole, M.rounded((p + gain : U32)))

# A craft takes least ticks or more, and at most `most`.
def beat_ok(+gain: U32, +whole: U32, +least: Nat, +most: Nat) -> Bool:
  +l = {left(gain, whole) : U32}
  +s = {((whole - 1 : U32) + gain : U32) : U32}
  (Bool.not(T.tall32(gain)) && (Bool.not(T.tall32(s)) && (U32.is_lt(0, whole) && (Bool.not(T.tall32(whole)) && U32.is_le(whole, M.rounded(s)))))) &&
    (U32.is_lt(l, whole) && (quiet(most, gain, l) && (unripe(Nat.sub(least, 1n), gain, whole, l) && U32.is_le(whole, after(most, gain, 0)))))

def gain(t: M.Timing, mk: G.Maker) -> U32:
  match t:
    case M.Float{}:
      G.gain_of(mk)
    case M.Nominal{}:
      1

def full(t: M.Timing, mk: G.Maker) -> U32:
  match t:
    case M.Float{}:
      G.whole_of(mk)
    case M.Nominal{}:
      U32.from_nat(G.ticks_of(mk))

# A craft takes T - short to T + late ticks, and not both: where the goal counts, a longer craft gives too little, and
# where ticks of work count, a shorter one does.
def clock_for(+t: M.Timing, +mk: G.Maker, +short: Nat, +late: Nat) -> Bool:
  (Nat.is_le(Nat.add(short, late), 1n) && U32.is_le(full(t, mk), G.whole_of(mk))) && beat_ok(gain(t, mk), full(t, mk), pace(mk, short), Nat.add(late, G.ticks_of(mk)))

# With the game's floats, and by the nominal count, where a craft is never longer. late is 0 for a recipe without
# toils: there the law asks for the goal under both.
def clock_ok(+mk: G.Maker, +short: Nat, +late: Nat) -> Bool:
  clock_for(M.Float{}, mk, short, late) && clock_for(M.Nominal{}, mk, short, 0n)

# ---- The sums of a supply line ----
#
# The stock of an item is counted so that an item is T and a step of a craft n: whole numbers for every recipe.

# How many items a line holds with the credit.
def hoard(lip: Lip) -> Nat:
  match lip:
    case Onto{quick}:
      8n
    case Thru{far}:
      25n

# If the stock is this or more no maker lacks the item: a maker without it has at most n - 1, the others C.
def brim(+mk: G.Maker, +k: Nat, +item: Nat, +lip: Lip) -> Nat:
  +t = {G.ticks_of(mk) : Nat}
  +n = {need(mk, item) : Nat}
  1n+Nat.add(Nat.mul(Nat.sub(k, 1n), Nat.mul(t, Nat.add(G.cap_of(mk), n))), Nat.mul(t, Nat.add(Nat.sub(Nat.add(n, n), 1n), hoard(lip))))

# steps ticks of all makers use no more than y items.
def spare(+mk: G.Maker, +k: Nat, +item: Nat, +steps: Nat, +y: Nat) -> Bool:
  Nat.is_le(Nat.mul(steps, Nat.mul(k, need(mk, item))), Nat.mul(y, G.ticks_of(mk)))

# The makers are full of the item, and x more ticks go by and then the rest of this one, in which a craft that ends a tick
# early counts twice: with y items on the line and as
# credit it is still brim.
def plenty(+mk: G.Maker, +k: Nat, +short: Nat, +item: Nat, +lip: Lip, +x: Nat, +y: Nat) -> Bool:
  +t = {G.ticks_of(mk) : Nat}
  Nat.is_le(Nat.add(brim(mk, k, item, lip), Nat.mul(Nat.add(1n+short, x), Nat.mul(k, need(mk, item)))), Nat.mul(t, Nat.add(Nat.mul(G.cap_of(mk), k), y)))

# SHARPER SUMS for the supply go here (claude/bend2-gensums): only this decides whether a line brings enough.
def line_ok(+mk: G.Maker, +k: Nat, +short: Nat, +item: Nat, +lip: Lip) -> Bool:
  match lip:
    case Onto{+quick}:
      +c = {apart(quick) : Nat}
      +j = {whole(quick) : Nat}
      +z = {room(quick, False{}) : Nat}
      spare(mk, k, item, c, 1n) && (spare(mk, k, item, Nat.sub(1n+j, z), 1n) && (spare(mk, k, item, Nat.sub(1n+Nat.add(j, Nat.add(c, c)), z), 4n) &&
        (plenty(mk, k, short, item, Onto{quick}, Nat.sub(j, z), 7n) && plenty(mk, k, short, item, Onto{quick}, Nat.sub(Nat.add(j, c), z), 8n))))
    case Thru{+far}:
      spare(mk, k, item, 4n, 1n) && plenty(mk, k, short, item, Thru{far}, 3n, 25n)

# ---- The sums of an outlet ----
#
# An item counts P = pace, a step of the craft c. What its makers hold, times 5 g, and P for each tick until it is open
# again: never more than P (P + 4).

def limit(+mk: G.Maker, +short: Nat) -> Nat:
  Nat.mul(pace(mk, short), Nat.add(pace(mk, short), 4n))

def when(b: Bool, n: Nat) -> Nat:
  match b:
    case True{}:
      n
    case False{}:
      0n

# What the makers at the outlet b add in a tick.
def share(xs: +List<Spot>, +b: Nat, +c: Nat) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{Make{fresh, did, out, +g, held, steps, rest}, r}:
      Nat.add(when(Nat.is_eq(out, b), Nat.mul(Nat.mul(5n, g), c)), share(r, b, c))
    case Con{o, r}:
      share(r, b, c)

# SHARPER SUMS for an outlet go here: whether the outlet b is open often enough.
def out_ok(+mk: G.Maker, +short: Nat, +xs: +List<Spot>, +b: Nat) -> Bool:
  Nat.is_le(share(xs, b, G.count_of(mk)), pace(mk, short))

# A maker whose items take g rounds never has too many to go on.
def small(+mk: G.Maker, +short: Nat, +g: Nat) -> Bool:
  Nat.is_le(1n, g) && Nat.is_lt(Nat.add(pace(mk, short), 4n), Nat.mul(Nat.mul(5n, g), Nat.sub(1n+G.cap_of(mk), G.count_of(mk))))

# ---- The rate ----

# What k makers make a second.
def top_rate(+mk: G.Maker, +k: Nat) -> R.Rate:
  R.Rate{Nat.mul(Nat.mul(60n, G.count_of(mk)), k), Nat.sub(G.ticks_of(mk), 1n)}
