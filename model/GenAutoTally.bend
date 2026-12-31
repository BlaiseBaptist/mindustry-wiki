import Base
import ./Drift.bend as Dr
import ./GenAutoCert.bend as C
import ./GenAutoSpot.bend as Sp
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The books of a print: sums over its spots, and the limit on what waits before an outlet. AutoTally for any recipe.
# Definitions only.

# mk: the maker. InLine: the stock of an item, m (T held + n rest) in a maker and m T an item on its line, with the
#   line's credit. Yet: makers still to be updated. Did: makers that worked in this tick.
# Worth: T made + c steps in a maker, T for each item on an outlet: what was made and is not sold yet.
# Pot, Adds, Own, Waits: of the makers at the outlet b, what waits there and the step to come, times 5 g; the most a
#   tick adds; and the items that wait in makers already updated.
# A STOCK THAT MAKERS SHARE THROUGH AN UNLOADER (claude/bend2-genunload) would be a Sel of its own.
type Sel is Data:
  InLine{item: Nat, m: Nat}
  Yet{}
  Did{}
  Worth{}
  Pot{b: Nat}
  Adds{b: Nat}
  Own{b: Nat}
  Waits{b: Nat}

# A maker and its short: the constants of the sums.
type Of is Data:
  Of{mk: G.Maker, short: Nat}

def made(+mk: G.Maker, +held: +List<Nat>) -> Nat:
  G.nth0(held, G.makes_of(mk))

# T held + n rest: what a maker has of an item. rest is T - steps.
def stock(+mk: G.Maker, +item: Nat, +held: +List<Nat>, +rest: Nat) -> Nat:
  Nat.add(Nat.mul(G.ticks_of(mk), G.nth0(held, item)), Nat.mul(C.need(mk, item), rest))

def pot(+mk: G.Maker, +short: Nat, +g: Nat, +held: +List<Nat>, +steps: Nat) -> Nat:
  Nat.mul(Nat.mul(5n, g), Nat.add(Nat.mul(C.pace(mk, short), made(mk, held)), Nat.mul(G.count_of(mk), steps)))

def val(q: Of, k: Sel, x: C.Spot) -> Nat:
  match q k x:
    case Of{+mk, +short} InLine{+item, +m} C.Make{fresh, did, out, +g, +held, +steps, +rest}:
      Nat.mul(m, stock(mk, item, held, rest))
    case Of{+mk, +short} InLine{+item, +m} C.Head{fresh, +it, quick, due, h}:
      C.when(Nat.is_eq(it, item), Nat.add(Nat.mul(Nat.mul(m, G.ticks_of(mk)), Dr.many(due)), h))
    case Of{+mk, +short} InLine{+item, +m} C.Link{fresh, +it, +n, odd, had, far}:
      C.when(Nat.is_eq(it, item), Nat.mul(Nat.mul(m, G.ticks_of(mk)), n))
    case Of{+mk, +short} InLine{+item, +m} C.Tail{fresh, +it, +n, r, h, from, side}:
      C.when(Nat.is_eq(it, item), Nat.add(Nat.mul(Nat.mul(m, G.ticks_of(mk)), n), h))
    case Of{+mk, +short} Yet{} C.Make{fresh, did, out, +g, +held, +steps, +rest}:
      M.ones(fresh)
    case Of{+mk, +short} Did{} C.Make{fresh, did, out, +g, +held, +steps, +rest}:
      M.ones(did)
    case Of{+mk, +short} Worth{} C.Make{fresh, did, out, +g, +held, +steps, +rest}:
      Nat.add(Nat.mul(G.ticks_of(mk), made(mk, held)), Nat.mul(G.count_of(mk), steps))
    case Of{+mk, +short} Worth{} C.Drain{fresh, quick, side, due, s}:
      Nat.mul(G.ticks_of(mk), Dr.many(due))
    case Of{+mk, +short} Pot{+b} C.Make{fresh, did, out, +g, +held, +steps, +rest}:
      C.when(Nat.is_eq(out, b), pot(mk, short, g, held, steps))
    case Of{+mk, +short} Adds{+b} C.Make{fresh, did, out, +g, +held, +steps, +rest}:
      C.when(Nat.is_eq(out, b), C.when(fresh, Nat.mul(Nat.mul(5n, g), G.count_of(mk))))
    case Of{+mk, +short} Own{+b} C.Make{fresh, did, out, +g, +held, +steps, +rest}:
      C.when(Nat.is_eq(out, b), Nat.mul(Nat.mul(5n, g), G.count_of(mk)))
    case Of{+mk, +short} Waits{+b} C.Make{fresh, did, out, +g, +held, +steps, +rest}:
      C.when(Nat.is_eq(out, b), C.when(Bool.not(fresh), made(mk, held)))
    case _ _ _:
      0n

def sum(+q: Of, xs: +List<C.Spot>, +k: Sel) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, r}:
      Nat.add(val(q, k, x), sum(q, r, k))

# ---- Outlets ----

def pace_of(q: Of) -> Nat:
  match q:
    case Of{+mk, +short}:
      C.pace(mk, short)

def limit_of(q: Of) -> Nat:
  match q:
    case Of{+mk, +short}:
      C.limit(mk, short)

def s_of(x: Maybe<&2, C.Spot>) -> Nat:
  match x:
    case Some{C.Drain{fresh, quick, side, due, s}}:
      s
    case o:
      0n

# In how many ticks the outlet b is open again.
def open_in(+xs: +List<C.Spot>, +b: Nat) -> Nat:
  s_of(List.get(&2, C.Spot, xs, b))

# extra: what a maker gave to b in the update under way. If b is open, nothing waits that had its turn.
def Outlet(+q: Of, +xs: +List<C.Spot>, +b: Nat, +extra: Nat) -> Data:
  M.Both(T.Le(Nat.add(Nat.add(sum(q, xs, Pot{b}), sum(q, xs, Adds{b})), Nat.mul(pace_of(q), open_in(xs, b))), Nat.add(limit_of(q), extra)),
    St.OneOf(T.Le(1n, open_in(xs, b)), {sum(q, xs, Waits{b}) == 0n : Nat}))

# own: the outlet with the extra.
def Owes(+q: Of, bs: +List<Nat>, +xs: +List<C.Spot>, +own: Nat, +extra: Nat) -> Data:
  match bs:
    case Nil{}:
      Unit
    case Con{+b, r}:
      M.Both(Outlet(q, xs, b, C.when(Nat.is_eq(own, b), extra)), Owes(q, r, xs, own, extra))

# The outlets, and that every phase conveyor is in step with its end.
def Outlets(+q: Of, +bs: +List<Nat>, +xs: +List<C.Spot>, +own: Nat, +extra: Nat) -> Data:
  M.Both(Owes(q, bs, xs, own, extra), Sp.Ties(xs, xs, 0n))
