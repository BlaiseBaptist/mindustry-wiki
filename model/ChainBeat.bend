import Base
import ./Arith.bend as A
import ./GenAutoRound.bend as Ro
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Timing.bend as T

# The clock of a craft, for every maker that passes clock_ok and both timings: a craft that goes on has
# one step more, and one that ends took pace ticks or more. Nothing here depends on the recipe.

# Written by explore/chains2/clock.py from GenAutoClock.bend, GenAutoCert.bend and GenAutoSpot.bend of
# claude/bend2-genauto f686e02e (session recipe).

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

# With the game's floats, and by the nominal count. Where the law asks for the goal itself (a recipe without toils)
# late is 0.
def clock_ok(+mk: G.Maker, +short: Nat, +late: Nat) -> Bool:
  (Nat.is_le(short, 1n) && U32.is_le(U32.from_nat(G.ticks_of(mk)), G.whole_of(mk))) && (beat_ok(G.gain_of(mk), G.whole_of(mk), pace(mk, short), Nat.add(late, G.ticks_of(mk))) &&
    beat_ok(1, U32.from_nat(G.ticks_of(mk)), pace(mk, short), Nat.add(late, G.ticks_of(mk))))

# What is known of every block during a tick, for any recipe: AutoSpot over GenBlocks. Fit says it for one spot and
# its cell, Good for all blocks. Definitions only.

# ---- What doesn't change while the print runs ----

# o, gap: the end of a belt and the gap between two items (variables for the checker). vq, vs: a step of a quick and
# of a slow belt. m: the scale of the rates. owed: a tick's use is owed / m crafts' steps. now: the tick.
# cap: how much credit a line may have in the middle of a tick: any, or at most what the list says for its item.
type Caps is Data:
  Free{}
  Tied{most: +List<Nat>}

type Rule is Data:
  Rule{t: M.Timing, mk: G.Maker, short: Nat, late: Nat, o: U32, gap: U32, vq: Nat, vs: Nat, m: Nat, owed: Nat, now: Nat, cap: Caps}

def r_t(e: Rule) -> M.Timing:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      t

def r_mk(e: Rule) -> G.Maker:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      mk

def r_short(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      short

def r_late(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      late

def r_o(e: Rule) -> U32:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      o

def r_v(e: Rule, quick: Bool) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      by(quick, vq, vs)

def r_m(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      m

def r_owed(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      owed

def r_now(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      now

def r_cap(e: Rule) -> Caps:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      cap

def Under(a: Caps, +item: Nat, +h: Nat) -> Data:
  match a:
    case Free{}:
      Unit
    case Tied{+most}:
      T.Le(h, G.nth0(most, item))

# ---- The clock of a craft ----

def gain(t: M.Timing, mk: G.Maker) -> U32:
  match t:
    case M.Float{}:
      G.gain_of(mk)
    case M.Nominal{}:
      1

# What is known of every block during a tick, for any recipe: AutoSpot over GenBlocks. Fit says it for one spot and
# its cell, Good for all blocks. Definitions only.

# ---- What doesn't change while the print runs ----

# o, gap: the end of a belt and the gap between two items (variables for the checker). vq, vs: a step of a quick and
# of a slow belt. m: the scale of the rates. owed: a tick's use is owed / m crafts' steps. now: the tick.
# cap: how much credit a line may have in the middle of a tick: any, or at most what the list says for its item.
type Caps is Data:
  Free{}
  Tied{most: +List<Nat>}

type Rule is Data:
  Rule{t: M.Timing, mk: G.Maker, short: Nat, late: Nat, o: U32, gap: U32, vq: Nat, vs: Nat, m: Nat, owed: Nat, now: Nat, cap: Caps}

def r_t(e: Rule) -> M.Timing:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      t

def r_mk(e: Rule) -> G.Maker:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      mk

def r_short(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      short

def r_late(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      late

def r_o(e: Rule) -> U32:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      o

def r_v(e: Rule, quick: Bool) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      by(quick, vq, vs)

def r_m(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      m

def r_owed(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      owed

def r_now(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      now

def r_cap(e: Rule) -> Caps:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      cap

def Under(a: Caps, +item: Nat, +h: Nat) -> Data:
  match a:
    case Free{}:
      Unit
    case Tied{+most}:
      T.Le(h, G.nth0(most, item))

# ---- The clock of a craft ----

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

# What is known of every block during a tick, for any recipe: AutoSpot over GenBlocks. Fit says it for one spot and
# its cell, Good for all blocks. Definitions only.

# ---- What doesn't change while the print runs ----

# o, gap: the end of a belt and the gap between two items (variables for the checker). vq, vs: a step of a quick and
# of a slow belt. m: the scale of the rates. owed: a tick's use is owed / m crafts' steps. now: the tick.
# cap: how much credit a line may have in the middle of a tick: any, or at most what the list says for its item.
type Caps is Data:
  Free{}
  Tied{most: +List<Nat>}

type Rule is Data:
  Rule{t: M.Timing, mk: G.Maker, short: Nat, late: Nat, o: U32, gap: U32, vq: Nat, vs: Nat, m: Nat, owed: Nat, now: Nat, cap: Caps}

def r_t(e: Rule) -> M.Timing:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      t

def r_mk(e: Rule) -> G.Maker:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      mk

def r_short(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      short

def r_late(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      late

def r_o(e: Rule) -> U32:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      o

def r_v(e: Rule, quick: Bool) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      by(quick, vq, vs)

def r_m(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      m

def r_owed(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      owed

def r_now(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      now

def r_cap(e: Rule) -> Caps:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      cap

def Under(a: Caps, +item: Nat, +h: Nat) -> Data:
  match a:
    case Free{}:
      Unit
    case Tied{+most}:
      T.Le(h, G.nth0(most, item))

# ---- The clock of a craft ----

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

# The progress p after `steps` ticks of a craft: between the slowest start, 0, and the most that a craft leaves over.
def Between(+g: U32, +w: U32, +steps: Nat, +p: U32) -> Data:
  M.Both(T.Below(after(steps, g, 0), p), M.Both(T.Below(p, after(steps, g, left(g, w))), T.Under(p, w)))

# What is known of every block during a tick, for any recipe: AutoSpot over GenBlocks. Fit says it for one spot and
# its cell, Good for all blocks. Definitions only.

# ---- What doesn't change while the print runs ----

# o, gap: the end of a belt and the gap between two items (variables for the checker). vq, vs: a step of a quick and
# of a slow belt. m: the scale of the rates. owed: a tick's use is owed / m crafts' steps. now: the tick.
# cap: how much credit a line may have in the middle of a tick: any, or at most what the list says for its item.
type Caps is Data:
  Free{}
  Tied{most: +List<Nat>}

type Rule is Data:
  Rule{t: M.Timing, mk: G.Maker, short: Nat, late: Nat, o: U32, gap: U32, vq: Nat, vs: Nat, m: Nat, owed: Nat, now: Nat, cap: Caps}

def r_t(e: Rule) -> M.Timing:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      t

def r_mk(e: Rule) -> G.Maker:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      mk

def r_short(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      short

def r_late(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      late

def r_o(e: Rule) -> U32:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      o

def r_v(e: Rule, quick: Bool) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      by(quick, vq, vs)

def r_m(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      m

def r_owed(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      owed

def r_now(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      now

def r_cap(e: Rule) -> Caps:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      cap

def Under(a: Caps, +item: Nat, +h: Nat) -> Data:
  match a:
    case Free{}:
      Unit
    case Tied{+most}:
      T.Le(h, G.nth0(most, item))

# ---- The clock of a craft ----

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

# The progress p after `steps` ticks of a craft: between the slowest start, 0, and the most that a craft leaves over.
def Between(+g: U32, +w: U32, +steps: Nat, +p: U32) -> Data:
  M.Both(T.Below(after(steps, g, 0), p), M.Both(T.Below(p, after(steps, g, left(g, w))), T.Under(p, w)))

# The craft isn't over: it takes at most T + late ticks.
def Timed(+t: M.Timing, +mk: G.Maker, +late: Nat, +steps: Nat, +p: U32) -> Data:
  M.Both(Between(gain(t, mk), full(t, mk), steps, p), T.Le(1n+steps, Nat.add(late, G.ticks_of(mk))))

# What is known of every block during a tick, for any recipe: AutoSpot over GenBlocks. Fit says it for one spot and
# its cell, Good for all blocks. Definitions only.

# ---- What doesn't change while the print runs ----

# o, gap: the end of a belt and the gap between two items (variables for the checker). vq, vs: a step of a quick and
# of a slow belt. m: the scale of the rates. owed: a tick's use is owed / m crafts' steps. now: the tick.
# cap: how much credit a line may have in the middle of a tick: any, or at most what the list says for its item.
type Caps is Data:
  Free{}
  Tied{most: +List<Nat>}

type Rule is Data:
  Rule{t: M.Timing, mk: G.Maker, short: Nat, late: Nat, o: U32, gap: U32, vq: Nat, vs: Nat, m: Nat, owed: Nat, now: Nat, cap: Caps}

def r_t(e: Rule) -> M.Timing:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      t

def r_mk(e: Rule) -> G.Maker:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      mk

def r_short(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      short

def r_late(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      late

def r_o(e: Rule) -> U32:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      o

def r_v(e: Rule, quick: Bool) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      by(quick, vq, vs)

def r_m(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      m

def r_owed(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      owed

def r_now(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      now

def r_cap(e: Rule) -> Caps:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      cap

def Under(a: Caps, +item: Nat, +h: Nat) -> Data:
  match a:
    case Free{}:
      Unit
    case Tied{+most}:
      T.Le(h, G.nth0(most, item))

# ---- The clock of a craft ----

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

# The progress p after `steps` ticks of a craft: between the slowest start, 0, and the most that a craft leaves over.
def Between(+g: U32, +w: U32, +steps: Nat, +p: U32) -> Data:
  M.Both(T.Below(after(steps, g, 0), p), M.Both(T.Below(p, after(steps, g, left(g, w))), T.Under(p, w)))

# The craft isn't over: it takes at most T + late ticks.
def Timed(+t: M.Timing, +mk: G.Maker, +late: Nat, +steps: Nat, +p: U32) -> Data:
  M.Both(Between(gain(t, mk), full(t, mk), steps, p), T.Le(1n+steps, Nat.add(late, G.ticks_of(mk))))

# The clock after a tick in which the maker worked or not.
def moved(did: Bool, +t: M.Timing, +mk: G.Maker, +p: U32) -> U32:
  match did:
    case True{}:
      L.paced(gain(t, mk), full(t, mk), p)
    case False{}:
      p

# ---- More ticks ----

def after_more(n: Nat, +g: U32, +p: U32) -> {after(1n+n, g, p) == M.rounded((after(n, g, p) + g : U32)) : U32}:
  match n:
    case 0n:
      {==}
    case 1n+r:
      after_more(r, g, M.rounded((p + g : U32)))

def add_mono(+a: U32, +b: U32, +g: U32, +tb: M.No(T.tall32(b)), +tg: M.No(T.tall32(g)), +ts: M.No(T.tall32((b + g : U32))), +le: T.Below(a, b)) ->
    T.Below(M.rounded((a + g : U32)), M.rounded((b + g : U32))):
  Ro.rounded_mono((a + g : U32), (b + g : U32), ts, T.shift_le(a, b, g, tb, tg, le))

# What quiet says of the tick i.
def quiet_at(n: Nat, i: Nat, +g: U32, +p: U32, +h: M.Yes(quiet(n, g, p)), +le: T.Le(1n+i, n)) -> M.Both(M.No(T.tall32(after(i, g, p))), M.No(T.tall32((after(i, g, p) + g : U32)))):
  match n i:
    case 0n +i:
      Empty.absurd(M.Both(M.No(T.tall32(after(i, g, p))), M.No(T.tall32((after(i, g, p) + g : U32)))), M.clash(le))
    case 1n++r 0n:
      +a = {Bool.not(T.tall32(p)) : Bool}
      +b = {Bool.not(T.tall32((p + g : U32))) : Bool}
      +c = {quiet(r, g, M.rounded((p + g : U32))) : Bool}
      (T.not_no(T.tall32(p), M.left(a, b && c, h)), T.not_no(T.tall32((p + g : U32)), M.left(b, c, M.right(a, b && c, h))))
    case 1n++r 1n++j:
      +a = {Bool.not(T.tall32(p)) : Bool}
      +b = {Bool.not(T.tall32((p + g : U32))) : Bool}
      +c = {quiet(r, g, M.rounded((p + g : U32))) : Bool}
      quiet_at(r, j, g, M.rounded((p + g : U32)), M.right(b, c, M.right(a, b && c, h)), le)

def unripe_at(n: Nat, i: Nat, +g: U32, +w: U32, +p: U32, +h: M.Yes(unripe(n, g, w, p)), +le: T.Le(i, n)) -> T.Under(after(i, g, p), w):
  match n i:
    case 0n 0n:
      h
    case 0n 1n+j:
      Empty.absurd(T.Under(after(1n+j, g, p), w), M.clash(le))
    case 1n++r 0n:
      M.left(U32.is_lt(p, w), unripe(r, g, w, M.rounded((p + g : U32))), h)
    case 1n++r 1n+j:
      unripe_at(r, j, g, w, M.rounded((p + g : U32)), M.right(U32.is_lt(p, w), unripe(r, g, w, M.rounded((p + g : U32))), h), le)

# ---- The facts of a clock ----

def Beat(+g: U32, +w: U32, +least: Nat, +most: Nat) -> Data:
  M.Both(M.Both(M.No(T.tall32(g)), M.Both(M.No(T.tall32(((w - 1 : U32) + g : U32))), M.Both(T.Under(0, w), M.Both(M.No(T.tall32(w)), T.Below(w, M.rounded(((w - 1 : U32) + g : U32))))))),
    M.Both(T.Under(left(g, w), w), M.Both(M.Yes(quiet(most, g, left(g, w))), M.Both(M.Yes(unripe(Nat.sub(least, 1n), g, w, left(g, w))), T.Below(w, after(most, g, 0))))))

def beat_is(+g: U32, +w: U32, +least: Nat, +most: Nat, +h: M.Yes(beat_ok(g, w, least, most))) -> Beat(g, w, least, most):
  +s = {((w - 1 : U32) + g : U32) : U32}
  +l = {left(g, w) : U32}
  +a1 = {Bool.not(T.tall32(g)) : Bool}
  +a2 = {Bool.not(T.tall32(s)) : Bool}
  +a3 = {U32.is_lt(0, w) : Bool}
  +a4 = {Bool.not(T.tall32(w)) : Bool}
  +a5 = {U32.is_le(w, M.rounded(s)) : Bool}
  +b1 = {U32.is_lt(l, w) : Bool}
  +b2 = {quiet(most, g, l) : Bool}
  +b3 = {unripe(Nat.sub(least, 1n), g, w, l) : Bool}
  +b4 = {U32.is_le(w, after(most, g, 0)) : Bool}
  +u = {M.left(a1 && (a2 && (a3 && (a4 && a5))), b1 && (b2 && (b3 && b4)), h) : M.Yes(a1 && (a2 && (a3 && (a4 && a5))))}
  +v = {M.right(a1 && (a2 && (a3 && (a4 && a5))), b1 && (b2 && (b3 && b4)), h) : M.Yes(b1 && (b2 && (b3 && b4)))}
  +u2 = {M.right(a1, a2 && (a3 && (a4 && a5)), u) : M.Yes(a2 && (a3 && (a4 && a5)))}
  +u3 = {M.right(a2, a3 && (a4 && a5), u2) : M.Yes(a3 && (a4 && a5))}
  +u4 = {M.right(a3, a4 && a5, u3) : M.Yes(a4 && a5)}
  +v2 = {M.right(b1, b2 && (b3 && b4), v) : M.Yes(b2 && (b3 && b4))}
  +v3 = {M.right(b2, b3 && b4, v2) : M.Yes(b3 && b4)}
  ((T.not_no(T.tall32(g), M.left(a1, a2 && (a3 && (a4 && a5)), u)), (T.not_no(T.tall32(s), M.left(a2, a3 && (a4 && a5), u2)), (M.left(a3, a4 && a5, u3), (T.not_no(T.tall32(w), M.left(a4, a5, u4)), M.right(a4, a5, u4))))),
    (M.left(b1, b2 && (b3 && b4), v), (M.left(b2, b3 && b4, v2), (M.left(b3, b4, v3), M.right(b3, b4, v3)))))

# The clock of a maker under both timings.
def beats.if(t: M.Timing, +mk: G.Maker, +least: Nat, +most: Nat, +h: M.Yes(beat_ok(G.gain_of(mk), G.whole_of(mk), least, most) && beat_ok(1, U32.from_nat(G.ticks_of(mk)), least, most))) ->
    Beat(gain(t, mk), full(t, mk), least, most):
  match t:
    case M.Float{}:
      beat_is(G.gain_of(mk), G.whole_of(mk), least, most, M.left(beat_ok(G.gain_of(mk), G.whole_of(mk), least, most), beat_ok(1, U32.from_nat(G.ticks_of(mk)), least, most), h))
    case M.Nominal{}:
      beat_is(1, U32.from_nat(G.ticks_of(mk)), least, most, M.right(beat_ok(G.gain_of(mk), G.whole_of(mk), least, most), beat_ok(1, U32.from_nat(G.ticks_of(mk)), least, most), h))

def beats(+t: M.Timing, +mk: G.Maker, +short: Nat, +late: Nat, +h: M.Yes(clock_ok(mk, short, late))) -> Beat(gain(t, mk), full(t, mk), pace(mk, short), Nat.add(late, G.ticks_of(mk))):
  beats.if(t, mk, pace(mk, short), Nat.add(late, G.ticks_of(mk)), M.right(Nat.is_le(short, 1n) && U32.is_le(U32.from_nat(G.ticks_of(mk)), G.whole_of(mk)),
    beat_ok(G.gain_of(mk), G.whole_of(mk), pace(mk, short), Nat.add(late, G.ticks_of(mk))) && beat_ok(1, U32.from_nat(G.ticks_of(mk)), pace(mk, short), Nat.add(late, G.ticks_of(mk))), h))

def full_whole(t: M.Timing, +mk: G.Maker, +e: T.Below(U32.from_nat(G.ticks_of(mk)), G.whole_of(mk))) -> T.Below(full(t, mk), G.whole_of(mk)):
  match t:
    case M.Float{}:
      T.val_le(G.whole_of(mk), G.whole_of(mk), A.le_refl(T.val(G.whole_of(mk))))
    case M.Nominal{}:
      e

# What the makers' own cap does: nothing.
def capped(+t: M.Timing, +mk: G.Maker, +short: Nat, +late: Nat, +h: M.Yes(clock_ok(mk, short, late))) -> T.Below(full(t, mk), G.whole_of(mk)):
  +a = {Nat.is_le(short, 1n) : Bool}
  +b = {U32.is_le(U32.from_nat(G.ticks_of(mk)), G.whole_of(mk)) : Bool}
  full_whole(t, mk, M.right(a, b, M.left(a && b, beat_ok(G.gain_of(mk), G.whole_of(mk), pace(mk, short), Nat.add(late, G.ticks_of(mk))) && beat_ok(1, U32.from_nat(G.ticks_of(mk)), pace(mk, short), Nat.add(late, G.ticks_of(mk))), h)))

# ---- A tick of work ----

def lower_if(b: Bool, +a: U32, +c: U32, +e: {U32.is_lt(c, a) == b : Bool}, +le: T.Below(a, c)) -> {M.pick(b, c, a) == a : U32}:
  match b:
    case True{}:
      Empty.absurd({c == a : U32}, T.apart(T.val(a), T.val(c), T.lt_val(c, a, e), T.le_val(a, c, le)))
    case False{}:
      {==}

def lower_is(+a: U32, +c: U32, +le: T.Below(a, c)) -> {M.lower(a, c) == a : U32}:
  lower_if(U32.is_lt(c, a), a, c, {==}, le)

def not_tall(+p: U32, +w: U32, +lt: T.Under(p, w), +tw: M.No(T.tall32(w))) -> M.No(T.tall32(p)):
  T.small(p, w, T.lt_le(p, w, lt), tw)

def pred_num(+x: Nat, +o: Nat, +w: Nat, +h: T.Le(Nat.add(x, o), w)) -> T.Le(x, w):
  T.lin(T.Claim{T.V{0n}, T.V{2n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}], [x, o, w], (h, Unit{}), {==})

def one_low(+w: U32, +p: U32, +lt: T.Under(p, w)) -> T.Le(T.val(1), T.val(w)):
  A.le_trans(T.val(1), 1n+T.val(p), T.val(w), A.le_trans(T.val(1), 1n, 1n+T.val(p), T.one_least(), A.le_add_r(1n, T.val(p))), T.lt_val(p, w, lt))

def pred_less(+w: U32, +p: U32, +lt: T.Under(p, w)) -> T.Le(T.val((w - 1 : U32)), T.val(w)):
  pred_num(T.val((w - 1 : U32)), T.val(1), T.val(w), T.sub_val(w, 1, one_low(w, p, lt)))

# p + g is at most (w - 1) + g.
def sum_low(+p: U32, +g: U32, +w: U32, +lt: T.Under(p, w), +tg: M.No(T.tall32(g)), +tw: M.No(T.tall32(w))) -> T.Below((p + g : U32), ((w - 1 : U32) + g : U32)):
  T.shift_le(p, (w - 1 : U32), g, T.small((w - 1 : U32), w, T.val_le((w - 1 : U32), w, pred_less(w, p, lt)), tw), tg, T.lt_down(p, w, lt))

def same_top(+a: Nat, +b: Nat, +h: T.Le(a, b), +no: M.No(Nat.is_le(1n+a, b))) -> {a == b : Nat}:
  A.le_antisym(a, b, h, A.succ_le_of_lt(b, 1n+a, A.lt_of_le_false(1n+a, b, no)))

def steps_go(b: Bool, +g: U32, +w: U32, +steps: Nat, +most: Nat, +q: U32, +e: {Nat.is_le(2n+steps, most) == b : Bool}, +le: T.Le(1n+steps, most), +lo: T.Below(after(1n+steps, g, 0), q), +end: T.Below(w, after(most, g, 0)), +lt: T.Under(q, w)) -> M.Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(False{}), T.apart(T.val(w), T.val(q), T.lt_val(q, w, lt),
        T.le_val(w, q, T.below_trans(w, after(most, g, 0), q, end, (%same_top(1n+steps, most, le, e) : T.Below(after(_, g, 0), q)
          lo)))))

# The bounds after one more tick, for any end.
def Grown(+g: U32, +w: U32, +steps: Nat, +q: U32) -> Data:
  M.Both(T.Below(after(1n+steps, g, 0), q), T.Below(q, after(1n+steps, g, left(g, w))))

def grown_go(+g: U32, +w: U32, +steps: Nat, +p: U32, +tg: M.No(T.tall32(g)), +ts: M.No(T.tall32(((w - 1 : U32) + g : U32))), +tw: M.No(T.tall32(w)),
  +tt: M.Both(M.No(T.tall32(after(steps, g, left(g, w)))), M.No(T.tall32((after(steps, g, left(g, w)) + g : U32)))), +h: Between(g, w, steps, p)) -> Grown(g, w, steps, M.rounded((p + g : U32))):
  (+t1, +t2) = tt
  (+lo, +h1) = h
  (+hi, +lt) = h1
  +l = {(%Equal.sym(U32, after(1n+steps, g, 0), M.rounded((after(steps, g, 0) + g : U32)), after_more(steps, g, 0)) : T.Below(_, M.rounded((p + g : U32)))
    add_mono(after(steps, g, 0), p, g, not_tall(p, w, lt, tw), tg, T.small((p + g : U32), ((w - 1 : U32) + g : U32), sum_low(p, g, w, lt, tg, tw), ts), lo)) : T.Below(after(1n+steps, g, 0), M.rounded((p + g : U32)))}
  +u = {(%Equal.sym(U32, after(1n+steps, g, left(g, w)), M.rounded((after(steps, g, left(g, w)) + g : U32)), after_more(steps, g, left(g, w))) : T.Below(M.rounded((p + g : U32)), _)
    add_mono(p, after(steps, g, left(g, w)), g, t1, tg, t2, hi)) : T.Below(M.rounded((p + g : U32)), after(1n+steps, g, left(g, w)))}
  (l, u)

def grown(+g: U32, +w: U32, +least: Nat, +most: Nat, +steps: Nat, +p: U32, +bt: Beat(g, w, least, most), +le: T.Le(1n+steps, most), +h: Between(g, w, steps, p)) -> Grown(g, w, steps, M.rounded((p + g : U32))):
  (+a, +b) = bt
  (+tg, +a1) = a
  (+ts, +a2) = a1
  (+pos, +a3) = a2
  (+tw, +wl) = a3
  (+lw, +b1) = b
  (+qu, +ue) = b1
  grown_go(g, w, steps, p, tg, ts, tw, quiet_at(most, steps, g, left(g, w), qu, le), h)

def low_of(+z: U32, +x: U32, +h: T.Le(T.val(z), 0n)) -> T.Below(z, x):
  T.val_le(z, x, A.le_trans(T.val(z), 0n, T.val(x), h, A.zero_le(T.val(x))))

def zero_val() -> T.Le(T.val(0), 0n):
  {==}

def zero_low(+x: U32) -> T.Below(0, x):
  low_of(0, x, zero_val())

def off_zero(a: Nat) -> {Nat.sub(a, 0n) == a : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+k:
      {==}

def less_one(+a: Nat) -> T.Le(a, Nat.add(Nat.sub(a, 1n), 1n)):
  match a:
    case 0n:
      {==}
    case 1n++k:
      %Equal.sym(Nat, Nat.sub(k, 0n), k, off_zero(k)) : T.Le(1n+k, Nat.add(_, 1n))
      %A.add_comm(1n, k) : T.Le(1n+k, _)
      A.le_refl(1n+k)

# The craft goes on: one step more.
def on_go(+g: U32, +w: U32, +least: Nat, +most: Nat, +steps: Nat, +q: U32, +bt: Beat(g, w, least, most), +le: T.Le(1n+steps, most), +gr: Grown(g, w, steps, q), +lt: T.Under(q, w)) ->
    M.Both(Between(g, w, 1n+steps, q), T.Le(2n+steps, most)):
  (+a, +b) = bt
  (+lw, +b1) = b
  (+qu, +b2) = b1
  (+ur, +end) = b2
  (+lo, +hi) = gr
  ((lo, (hi, lt)), steps_go(Nat.is_le(2n+steps, most), g, w, steps, most, q, {==}, le, lo, end, lt))

# The craft ends: q is w or more, at most `left` stays, and it took least ticks or more.
def least_go(b: Bool, +g: U32, +w: U32, +least: Nat, +steps: Nat, +q: U32, +e: {Nat.is_le(least, 1n+steps) == b : Bool}, +ur: M.Yes(unripe(Nat.sub(least, 1n), g, w, left(g, w))), +hi: T.Below(q, after(1n+steps, g, left(g, w))), +ge: T.Below(w, q)) -> M.Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(False{}), T.apart(T.val(w), T.val(after(1n+steps, g, left(g, w))),
        T.lt_val(after(1n+steps, g, left(g, w)), w, unripe_at(Nat.sub(least, 1n), 1n+steps, g, w, left(g, w), ur, T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}, [T.Claim{T.Plus{T.K{2n}, T.V{0n}}, T.V{1n}}, T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.K{1n}}}], [steps, least, Nat.sub(least, 1n)],
          (A.succ_le_of_lt(1n+steps, least, A.lt_of_le_false(least, 1n+steps, e)), (less_one(least), Unit{})), {==}))),
        T.le_val(w, after(1n+steps, g, left(g, w)), T.below_trans(w, q, after(1n+steps, g, left(g, w)), ge, hi))))

def end_go(+g: U32, +w: U32, +least: Nat, +most: Nat, +steps: Nat, +p: U32, +bt: Beat(g, w, least, most), +le: T.Le(1n+steps, most), +gr: Grown(g, w, steps, M.rounded((p + g : U32))), +lt: T.Under(p, w), +ge: T.Below(w, M.rounded((p + g : U32)))) ->
    M.Both(M.Both(Between(g, w, 0n, (M.rounded((p + g : U32)) - w : U32)), T.Le(1n, most)), T.Le(least, 1n+steps)):
  (+a, +b) = bt
  (+tg, +a1) = a
  (+ts, +a2) = a1
  (+pos, +a3) = a2
  (+tw, +wl) = a3
  (+lw, +b1) = b
  (+qu, +b2) = b1
  (+ur, +end) = b2
  (+lo, +hi) = gr
  +q = {M.rounded((p + g : U32)) : U32}
  +s = {M.rounded(((w - 1 : U32) + g : U32)) : U32}
  +up = {Ro.rounded_mono((p + g : U32), ((w - 1 : U32) + g : U32), ts, sum_low(p, g, w, lt, tg, tw)) : T.Below(q, s)}
  +lf = {T.val_le((q - w : U32), (s - w : U32), T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.Claim{T.V{3n}, T.V{4n}}, T.Claim{T.V{4n}, T.Plus{T.V{1n}, T.V{2n}}}], [T.val((q - w : U32)), T.val((s - w : U32)), T.val(w), T.val(q), T.val(s)],
    (T.sub_val(q, w, T.le_val(w, q, ge)), (T.le_val(q, s, up), (T.sub_keeps(s, w), Unit{}))), {==})) : T.Below((q - w : U32), left(g, w))}
  (((zero_low((q - w : U32)), (lf, T.lt_of((q - w : U32), left(g, w), w, lf, lw))), A.le_trans(1n, 1n+steps, most, A.le_add_r(1n, steps), le)),
    least_go(Nat.is_le(least, 1n+steps), g, w, least, steps, q, {==}, ur, hi, ge))

# ---- For the update of a maker ----

def wound_on(b: Bool, +q: U32, +w: U32, +e: {U32.is_lt(q, w) == b : Bool}, +lt: T.Under(q, w)) -> {M.lower(M.pick(b, q, (q - w : U32)), w) == q : U32}:
  match b:
    case True{}:
      lower_is(q, w, T.lt_le(q, w, lt))
    case False{}:
      Empty.absurd({M.lower((q - w : U32), w) == q : U32}, M.clash(Equal.trans(Bool, False{}, U32.is_lt(q, w), True{}, Equal.sym(Bool, U32.is_lt(q, w), False{}, e), lt)))

def wound_off(b: Bool, +q: U32, +w: U32, +e: {U32.is_lt(q, w) == b : Bool}, +no: M.No(U32.is_lt(q, w)), +le: T.Below((q - w : U32), w)) -> {M.lower(M.pick(b, q, (q - w : U32)), w) == (q - w : U32) : U32}:
  match b:
    case False{}:
      lower_is((q - w : U32), w, le)
    case True{}:
      Empty.absurd({M.lower(q, w) == (q - w : U32) : U32}, A.true_false(Equal.trans(Bool, True{}, U32.is_lt(q, w), False{}, Equal.sym(Bool, U32.is_lt(q, w), True{}, e), no)))

def next(t: M.Timing, mk: G.Maker, p: U32) -> U32:
  M.rounded((p + gain(t, mk) : U32))

# p: the clock before the tick, that is Timed at steps. The three facts each: what Timed says after it, that the maker's
# own cap does nothing, and that GenLaw counts the same.
def Goes(+t: M.Timing, +mk: G.Maker, +late: Nat, +steps: Nat, +p: U32) -> Data:
  +q = {next(t, mk, p) : U32}
  M.Both(Timed(t, mk, late, 1n+steps, q), M.Both({M.lower(q, G.whole_of(mk)) == q : U32}, {moved(True{}, t, mk, p) == q : U32}))

def Ends(+t: M.Timing, +mk: G.Maker, +short: Nat, +late: Nat, +steps: Nat, +p: U32) -> Data:
  +q = {(next(t, mk, p) - full(t, mk) : U32) : U32}
  M.Both(M.Both(Timed(t, mk, late, 0n, q), T.Le(pace(mk, short), 1n+steps)), M.Both({M.lower(q, G.whole_of(mk)) == q : U32}, {moved(True{}, t, mk, p) == q : U32}))

def goes_go(+t: M.Timing, +mk: G.Maker, +late: Nat, +steps: Nat, +p: U32, +cap: T.Below(full(t, mk), G.whole_of(mk)), +lt: T.Under(next(t, mk, p), full(t, mk)),
  +h: M.Both(Between(gain(t, mk), full(t, mk), 1n+steps, next(t, mk, p)), T.Le(2n+steps, Nat.add(late, G.ticks_of(mk))))) -> Goes(t, mk, late, steps, p):
  (h, (lower_is(next(t, mk, p), G.whole_of(mk), T.below_trans(next(t, mk, p), full(t, mk), G.whole_of(mk), T.lt_le(next(t, mk, p), full(t, mk), lt), cap)),
    wound_on(U32.is_lt(next(t, mk, p), full(t, mk)), next(t, mk, p), full(t, mk), {==}, lt)))

law goes:
  for +t: M.Timing
  for +mk: G.Maker
  for +short: Nat
  for +late: Nat
  for +steps: Nat
  for +p: U32
  for +ok: M.Yes(clock_ok(mk, short, late))
  for +h: Timed(t, mk, late, steps, p)
  for +lt: T.Under(next(t, mk, p), full(t, mk))
  Goes(t, mk, late, steps, p)

def goes(t, mk, short, late, steps, p, ok, h, lt):
  (+b, +le) = h
  goes_go(t, mk, late, steps, p, capped(t, mk, short, late, ok), lt, on_go(gain(t, mk), full(t, mk), pace(mk, short), Nat.add(late, G.ticks_of(mk)), steps, next(t, mk, p), beats(t, mk, short, late, ok), le,
    grown(gain(t, mk), full(t, mk), pace(mk, short), Nat.add(late, G.ticks_of(mk)), steps, p, beats(t, mk, short, late, ok), le, b), lt))

def under_of(+g: U32, +w: U32, +steps: Nat, +p: U32, +h: Between(g, w, steps, p)) -> T.Under(p, w):
  (+a, +b) = h
  (+c, +d) = b
  d

def ends_go(+t: M.Timing, +mk: G.Maker, +short: Nat, +late: Nat, +steps: Nat, +p: U32, +cap: T.Below(full(t, mk), G.whole_of(mk)), +no: M.No(U32.is_lt(next(t, mk, p), full(t, mk))),
  +h: M.Both(M.Both(Between(gain(t, mk), full(t, mk), 0n, (next(t, mk, p) - full(t, mk) : U32)), T.Le(1n, Nat.add(late, G.ticks_of(mk)))), T.Le(pace(mk, short), 1n+steps))) -> Ends(t, mk, short, late, steps, p):
  (+a, +l) = h
  (+b, +c) = a
  +q = {(next(t, mk, p) - full(t, mk) : U32) : U32}
  +le = {T.lt_le(q, full(t, mk), under_of(gain(t, mk), full(t, mk), 0n, q, b)) : T.Below(q, full(t, mk))}
  (((b, c), l), (lower_is(q, G.whole_of(mk), T.below_trans(q, full(t, mk), G.whole_of(mk), le, cap)), wound_off(U32.is_lt(next(t, mk, p), full(t, mk)), next(t, mk, p), full(t, mk), {==}, no, le)))

law ends:
  for +t: M.Timing
  for +mk: G.Maker
  for +short: Nat
  for +late: Nat
  for +steps: Nat
  for +p: U32
  for +ok: M.Yes(clock_ok(mk, short, late))
  for +h: Timed(t, mk, late, steps, p)
  for +no: M.No(U32.is_lt(next(t, mk, p), full(t, mk)))
  Ends(t, mk, short, late, steps, p)

def ends(t, mk, short, late, steps, p, ok, h, no):
  (+b, +le) = h
  ends_go(t, mk, short, late, steps, p, capped(t, mk, short, late, ok), no, end_go(gain(t, mk), full(t, mk), pace(mk, short), Nat.add(late, G.ticks_of(mk)), steps, p, beats(t, mk, short, late, ok), le,
    grown(gain(t, mk), full(t, mk), pace(mk, short), Nat.add(late, G.ticks_of(mk)), steps, p, beats(t, mk, short, late, ok), le, b), under_of(gain(t, mk), full(t, mk), steps, p, b),
    Ro.not_less(next(t, mk, p), full(t, mk), no)))
