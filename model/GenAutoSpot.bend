import Base
import ./Arith.bend as A
import ./AutoLine.bend as Li
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./GenAutoCert.bend as C
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Law.bend as Lw
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# What is known of every block during a tick, for any recipe: AutoSpot over GenBlocks. Fit says it for one spot and
# its cell, Good for all blocks. Definitions only.

# ---- What doesn't change while the print runs ----

# o, gap: the end of a belt and the gap between two items (variables for the checker). vq, vs: a step of a quick and
# of a slow belt. m: the scale of the rates. owed: a tick's use is owed / m crafts' steps. now: the tick.
type Rule is Data:
  Rule{t: M.Timing, mk: G.Maker, short: Nat, late: Nat, o: U32, gap: U32, vq: Nat, vs: Nat, m: Nat, owed: Nat, now: Nat}

def r_t(e: Rule) -> M.Timing:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now}:
      t

def r_mk(e: Rule) -> G.Maker:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now}:
      mk

def r_short(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now}:
      short

def r_o(e: Rule) -> U32:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now}:
      o

def r_v(e: Rule, quick: Bool) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now}:
      C.by(quick, vq, vs)

def r_m(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now}:
      m

def r_owed(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now}:
      owed

def r_now(e: Rule) -> Nat:
  match e:
    case Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now}:
      now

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
def Timed(+t: M.Timing, +mk: G.Maker, +steps: Nat, +p: U32) -> Data:
  M.Both(T.Le(T.val(C.after(steps, gain(t, mk), 0)), T.val(p)), T.Le(T.val(p), T.val(C.after(steps, gain(t, mk), C.left(gain(t, mk), full(t, mk))))))

# The clock after a tick in which the maker worked or not.
def moved(did: Bool, +t: M.Timing, +mk: G.Maker, +p: U32) -> U32:
  match did:
    case True{}:
      L.paced(gain(t, mk), full(t, mk), p)
    case False{}:
      p

# ---- Reading parts and cells ----

def clock_of(c: G.Cell) -> U32:
  match c:
    case G.Craft{mk, held, p, turn}:
      p
    case o:
      0

def turn_of(c: G.Cell) -> Nat:
  match c:
    case G.Craft{mk, held, p, turn}:
      turn
    case o:
      0n

def is_craft(c: G.Cell) -> Bool:
  match c:
    case G.Craft{mk, held, p, turn}:
      True{}
    case o:
      False{}

def load_of(c: G.Cell) -> G.Load:
  match c:
    case G.Belt{load, low, nap}:
      load
    case o:
      G.Empty{}

def low_of(c: G.Cell) -> U32:
  match c:
    case G.Belt{load, low, nap}:
      low
    case o:
      0

def nap_of(c: G.Cell) -> Nat:
  match c:
    case G.Belt{load, low, nap}:
      nap
    case o:
      0n

def near_of(p: G.Part) -> +List<B.Way>:
  match p:
    case G.Oven{powered, late, g, f, near}:
      near
    case G.Span{phase, powered, to, open, near}:
      near
    case o:
      Nil{}

def armored_of(p: G.Part) -> Bool:
  match p:
    case G.Track{speed, armored, rot, front, aligned}:
      armored
    case o:
      False{}

def rot_of(p: G.Part) -> Game.Rot:
  match p:
    case G.Track{speed, armored, rot, front, aligned}:
      rot
    case o:
      Game.East{}

def front_of(p: G.Part) -> Maybe<&2, Nat>:
  match p:
    case G.Track{speed, armored, rot, front, aligned}:
      front
    case o:
      None{}

def is_track(p: G.Part) -> Bool:
  match p:
    case G.Track{speed, armored, rot, front, aligned}:
      True{}
    case o:
      False{}

def is_end(p: G.Part) -> Bool:
  match p:
    case G.Sink{goal}:
      True{}
    case G.Fixed{}:
      True{}
    case o:
      False{}

# late: whether it waits for power in the first tick, as GenBlocks.oven sets it.
def oven_part(+t: M.Timing, +mk: G.Maker, +p: G.Part) -> G.Part:
  G.Oven{True{}, G.power_of(mk), gain(t, mk), full(t, mk), near_of(p)}

def belt_part(+quick: Bool, +p: G.Part) -> G.Part:
  G.Track{C.speed(quick), armored_of(p), rot_of(p), front_of(p), False{}}

# ---- Items on a belt: Drift.Row for any item ----

def Item(+o: U32, +v: Nat, +it: Nat, +a: Nat, +p: U32, +e: Nat) -> Data:
  M.Both({a == it : Nat}, M.Both(T.Below(p, M.one()), Dr.Near(o, p, Nat.mul(e, v))))

# The items on a belt are all `it`, have these deadlines, and are c apart.
def Row(+o: U32, +v: Nat, +c: Nat, +it: Nat, d: Dr.Due, load: G.Load) -> Data:
  match d load:
    case Dr.D0{} G.Empty{}:
      Unit
    case Dr.D1{+e} G.One{+a, +p}:
      Item(o, v, it, a, p, e)
    case Dr.D2{+e, +f} G.Two{+a, +p, +b, +q}:
      M.Both(Item(o, v, it, a, p, e), M.Both(Item(o, v, it, b, q, f), T.Le(Nat.add(e, c), f)))
    case Dr.D3{+e, +f, +h} G.Three{+a, +p, +b, +q, +k, +r}:
      M.Both(Item(o, v, it, a, p, e), M.Both(Item(o, v, it, b, q, f), M.Both(Item(o, v, it, k, r, h),
        M.Both(T.Le(Nat.add(e, c), f), T.Le(Nat.add(f, c), h)))))
    case _ _:
      Empty

def lowest(load: G.Load) -> U32:
  match load:
    case G.Empty{}:
      M.one()
    case G.One{a, p}:
      p
    case G.Two{a, p, b, q}:
      M.lower(p, q)
    case G.Three{a, p, b, q, k, r}:
      M.lower(M.lower(p, q), r)

# ---- What fits ----

# No more of an item than the maker holds, and nothing of an item it doesn't use. The goal is left out.
def Room(held: +List<Nat>, ns: +List<Nat>, +i: Nat, +goal: Nat, +cap: Nat) -> Data:
  match held ns:
    case Nil{} Nil{}:
      Unit
    case Con{+h, r} Con{+n, s}:
      M.Both(M.Yes(Nat.is_eq(i, goal) || Nat.is_le(h, Nat.mul(cap, M.ones(Nat.is_le(1n, n))))), Room(r, s, 1n+i, goal, cap))
    case _ _:
      Empty

# c0: the cell when the tick began.
def Makes(+e: Rule, +part: G.Part, +cell: G.Cell, +c0: G.Cell, +fresh: Bool, +did: Bool, +held: +List<Nat>, +steps: Nat, +rest: Nat) -> Data:
  +mk = {r_mk(e) : G.Maker}
  M.Both({part == oven_part(r_t(e), mk, part) : G.Part}, M.Both({cell == G.Craft{mk, held, clock_of(cell), turn_of(cell)} : G.Cell},
    M.Both(Room(held, G.needs_of(mk), 0n, G.makes_of(mk), G.cap_of(mk)), M.Both(Timed(r_t(e), mk, steps, clock_of(cell)), M.Both({Nat.add(steps, rest) == G.ticks_of(mk) : Nat},
      M.Both(M.Both(M.Yes(is_craft(c0)), {clock_of(cell) == moved(did, r_t(e), mk, clock_of(c0)) : U32}), M.No(fresh && did)))))))

# A belt with items of one kind and their deadlines. low may be old: it is where the rear item was or ahead of it.
def Runs(+e: Rule, +item: Nat, +quick: Bool, +part: G.Part, +cell: G.Cell, +due: Dr.Due) -> Data:
  M.Both({part == belt_part(quick, part) : G.Part}, M.Both({cell == G.Belt{load_of(cell), low_of(cell), nap_of(cell)} : G.Cell},
    M.Both(Row(r_o(e), r_v(e, quick), C.apart(quick), item, due, load_of(cell)),
      M.Both(T.Le(Dr.rear(due), 1n+Dr.roof(Dr.many(due), C.whole(quick), C.apart(quick))),
        M.Both(T.Le(T.val(lowest(load_of(cell))), T.val(low_of(cell))), St.OneOf({nap_of(cell) == 0n : Nat}, {due == Dr.D0{} : Dr.Due}))))))

# How long the last item has still to go after this tick's update.
def togo(fresh: Bool, r: Nat) -> Nat:
  match fresh:
    case True{}:
      A.pred(r)
    case False{}:
      r

# A belt nobody uses, or a block that does nothing.
def Lazy(+part: G.Part, +cell: G.Cell) -> Data:
  St.OneOf(M.Both(M.Yes(is_track(part)), {cell == G.Belt{G.Empty{}, M.one(), nap_of(cell)} : G.Cell}), M.Both(M.Yes(is_end(part)), {cell == G.Still{} : G.Cell}))

# What an item counts, and what the makers use of it in a tick at the rate asked, in the same measure.
def item_worth(+e: Rule) -> Nat:
  Nat.mul(r_m(e), G.ticks_of(r_mk(e)))

def item_owed(+e: Rule, +item: Nat) -> Nat:
  Nat.mul(C.need(r_mk(e), item), r_owed(e))

# Li.Calm: the credit h plus what the makers use until the belt has room is at most five items.
def Fit(+e: Rule, +part: G.Part, spot: C.Spot, +cell: G.Cell, +c0: G.Cell) -> Data:
  match spot:
    case C.Make{+fresh, +did, out, g, +held, +steps, +rest}:
      Makes(e, part, cell, c0, fresh, did, held, steps, rest)
    case C.Head{+fresh, +item, +quick, +due, +h}:
      M.Both(M.No(is_craft(c0)), M.Both(Runs(e, item, quick, part, cell, due),
        Li.Calm(h, item_owed(e, item), item_worth(e), C.room(quick, False{}), 0n, togo(fresh, Dr.rear(due)))))
    case C.Drain{+fresh, +quick, +side, +due, +s}:
      M.Both(M.No(is_craft(c0)), M.Both(Runs(e, G.makes_of(r_mk(e)), quick, part, cell, due),
        M.Both(T.Le(1n+Dr.rear(due), Nat.add(Nat.add(C.room(quick, side), s), M.ones(fresh))), {B.rem5(Nat.add(s, r_now(e))) == 0n : Nat})))
    case C.Link{fresh, item, n, odd, had, far}:
      Empty
    case C.Tail{fresh, item, n, r, h, from}:
      Empty
    case C.Idle{fresh}:
      M.Both(M.No(is_craft(c0)), Lazy(part, cell))
    case C.Rest{}:
      M.Both(M.No(is_craft(c0)), M.Both(M.No(is_craft(cell)), M.No(G.cell_asleep(cell))))

# ---- Who is still to be updated ----

def fresh_of(x: C.Spot) -> Bool:
  match x:
    case C.Make{fresh, did, out, g, held, steps, rest}:
      fresh
    case C.Head{fresh, item, quick, due, h}:
      fresh
    case C.Drain{fresh, quick, side, due, s}:
      fresh
    case C.Link{fresh, item, n, odd, had, far}:
      fresh
    case C.Tail{fresh, item, n, r, h, from}:
      fresh
    case C.Idle{fresh}:
      fresh
    case C.Rest{}:
      False{}

def live(x: C.Spot) -> Bool:
  match x:
    case C.Rest{}:
      False{}
    case o:
      True{}

# A fresh block is listed once; one that is done is in done, unless it fell asleep.
def Queue(+k: Nat, +x: C.Spot, +cell: G.Cell, +todo: +List<Nat>, +done: +List<Nat>) -> Data:
  M.Both({Lw.count(todo, k) == M.ones(fresh_of(x)) : Nat}, M.Both({Lw.count(done, k) == M.ones(live(x) && (Bool.not(fresh_of(x)) && Bool.not(G.cell_asleep(cell)))) : Nat},
    M.No(fresh_of(x) && G.cell_asleep(cell))))

# All blocks. k: the number of the first.
def Good(parts: +List<G.Part>, spots: +List<C.Spot>, cells: +List<G.Cell>, olds: +List<G.Cell>, +e: Rule, +todo: +List<Nat>, +done: +List<Nat>, +k: Nat) -> Data:
  match parts spots cells olds:
    case Nil{} Nil{} Nil{} Nil{}:
      Unit
    case Con{+p, ps} Con{+x, xs} Con{+c, cs} Con{+c0, os}:
      M.Both(M.Both(Fit(e, p, x, c, c0), Queue(k, x, c, todo, done)), Good(ps, xs, cs, os, e, todo, done, 1n+k))
    case _ _ _ _:
      Empty
