import Base
import ./AnySupply.bend as S
import ./Arrive.bend as Arr
import ./AutoLine.bend as Li
import ./AutoSums.bend as Su
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./GenAutoCert.bend as C
import ./GenAutoOk.bend as Ok
import ./GenAutoSpot.bend as Sp
import ./GenAutoTally.bend as Ta
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenPhaseLag.bend as Lg
import ./GenUp.bend as U
import ./Machine.bend as M
import ./Rate.bend as R
import ./Timing.bend as T

# What a checked print keeps from tick to tick (Inv), and the law that is to follow (Sound). AutoMorn and AutoRide for
# any recipe and any number of lines. Definitions only: nothing is proved here, and no law may use Sound.

# ---- What never changes ----

# r: the rule of the run (GenAutoSpot). p: the plan with this run's own parts and neighbour orders, so that GenAutoOk's
# tests are said of the blocks that really run. top: one less than the blocks that update.
type Aim is Data:
  Aim{p: Ok.Plan, r: Sp.Rule, feeds: +List<G.Feed>, lines: +List<C.Line>, top: Nat}

def kind_of(e: Sp.Rule) -> Ta.Of:
  match e:
    case Sp.Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      Ta.Of{mk, short}

# The rule at the tick now.
def at(e: Sp.Rule, +now: Nat) -> Sp.Rule:
  match e:
    case Sp.Rule{t, mk, short, late, o, gap, vq, vs, m, owed, n, cap}:
      Sp.Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}

def Speeds(e: Sp.Rule) -> Data:
  match e:
    case Sp.Rule{+t, +mk, short, late, +o, +gap, +vq, +vs, m, owed, now, cap}:
      M.Both(Dr.Speed(o, gap, C.speed(True{}), vq, C.apart(True{})), Dr.Speed(o, gap, C.speed(False{}), vs, C.apart(False{})))

def Clock(e: Sp.Rule) -> Data:
  match e:
    case Sp.Rule{+t, +mk, +short, +late, o, gap, vq, vs, m, owed, now, cap}:
      M.Yes(C.clock_for(t, mk, short, late))

# The makers use at most what all of them can.
def Ask(e: Sp.Rule, +k: Nat) -> Data:
  match e:
    case Sp.Rule{t, mk, short, late, o, gap, vq, vs, +m, +owed, now, cap}:
      M.Both(T.Le(1n, m), T.Le(owed, Nat.mul(m, k)))

def Fixed(a: Aim) -> Data:
  match a:
    case Aim{Ok.Plan{+mk, +parts, +near, +kinds, +outs, +k, +short}, +r, +feeds, +lines, +top}:
      +p = {Ok.Plan{mk, parts, near, kinds, outs, k, short} : Ok.Plan}
      M.Both(M.Both(Speeds(r), M.Both(Clock(r), Ask(r, k))),
        M.Both(M.Both(M.Yes(Ok.fit_all(p, parts, near, kinds, 0n)), M.Yes(Ok.drains_ok(outs, kinds))),
          M.Both(M.Both(M.Yes(Ok.lines_ok(p, feeds, lines)), M.Yes(Ok.lined(M.len(G.needs_of(mk)), 0n, mk, lines))),
            M.Both({Ok.makers_in(kinds) == k : Nat}, T.Le(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, G.Part, parts)))))))

# ---- The start of a line ----

# Between two ticks: the credit g of the line, and that its first block has room again before five items wait.
# A LONGER LINE (claude/bend2-genlines) needs its own case here: the credit has to last until the block that the feed
# gives to has room, not only the head.
def Front(+e: Sp.Rule, +xs: +List<C.Spot>, x: C.Line, +g: Nat) -> Data:
  match x:
    case C.Line{+item, Con{+j, Nil{}}, C.Onto{+quick}}:
      Sigma<&2, &2, Bool, +fresh => Sigma<&2, &2, Dr.Due, +due => M.Both({List.get(&2, C.Spot, xs, j) == Some{C.Head{fresh, item, quick, due, g}} : Maybe<&2, C.Spot>},
        Li.Calm(g, Sp.item_owed(e, item), Sp.item_worth(e), C.room(quick, False{}), 0n, Dr.rear(due)))>>
    case C.Line{+item, Con{+j, Con{+f, Nil{}}}, C.Thru{+far}}:
      M.Both({f == far : Nat}, Sigma<&2, &2, Nat, +n => Sigma<&2, &2, Bool, +odd => Sigma<&2, &2, Bool, +had => Sigma<&2, &2, Nat, +n2 => Sigma<&2, &2, Nat, +r => Sigma<&2, &2, Game.Rot, +side =>
        M.Both({List.get(&2, C.Spot, xs, j) == Some{C.Link{True{}, item, n, odd, had, far}} : Maybe<&2, C.Spot>}, M.Both({List.get(&2, C.Spot, xs, far) == Some{C.Tail{True{}, item, n2, r, g, j, side}} : Maybe<&2, C.Spot>},
          M.Both(T.Le(Lg.lag_of(Nat.is_lt(n, 10n), 1n+Lg.lag(True{}, had, odd, Lg.is_full(n2), True{})), r), T.Le(Nat.add(g, Nat.mul(r, Sp.item_owed(e, item))), Nat.mul(5n, Sp.item_worth(e))))))>>>>>>)
    case o:
      Empty

# gs: the credits, one for each line.
def Fronts(+e: Sp.Rule, +xs: +List<C.Spot>, ls: +List<C.Line>, gs: +List<Nat>) -> Data:
  match ls gs:
    case Nil{} Nil{}:
      Unit
    case Con{x, r} Con{+g, s}:
      M.Both(Front(e, xs, x, g), Fronts(e, xs, r, s))
    case _ _:
      Empty

# ---- The blocks between two ticks ----

# What a spot is for, without what it holds.
def kind(x: C.Spot) -> C.Spot:
  match x:
    case C.Make{fresh, did, out, g, held, steps, rest}:
      C.Make{False{}, False{}, out, g, Nil{}, 0n, 0n}
    case C.Head{fresh, item, quick, due, h}:
      C.Head{False{}, item, quick, Dr.D0{}, 0n}
    case C.Drain{fresh, quick, side, due, s}:
      C.Drain{False{}, quick, side, Dr.D0{}, 0n}
    case C.Link{fresh, item, n, odd, had, far}:
      C.Link{False{}, item, 0n, False{}, False{}, far}
    case C.Tail{fresh, item, n, r, h, from, side}:
      C.Tail{False{}, item, 0n, 0n, 0n, from, side}
    case C.Idle{fresh}:
      C.Idle{False{}}
    case C.Rest{}:
      C.Rest{}

def kinds_of(xs: +List<C.Spot>) -> +List<C.Spot>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      kind(x) <> kinds_of(r)

# Belts that sleep: they aren't listed, but may be woken once more. One that is only on its way to sleep is still listed.
def nap(c: G.Cell) -> Nat:
  M.ones(G.cell_asleep(c))

def naps(cells: +List<G.Cell>) -> Nat:
  Su.tot(~G.Cell, ~(c => nap(c)), cells)

# Enough updates are allowed for all of the tick.
def Size(+n: Nat, +top: Nat, +cells: +List<G.Cell>, +todo: +List<Nat>, +done: +List<Nat>) -> Data:
  M.Both(T.Le(Nat.add(Nat.mul(3n, M.len(todo)), Nat.mul(2n, naps(cells))), n), T.Le(Nat.add(Nat.add(M.len(todo), M.len(done)), naps(cells)), top))

# now: the tick to come. Every block that is awake is due, no maker has worked yet.
def Morn(a: Aim, +now: Nat, +cells: +List<G.Cell>, +order: +List<Nat>, +xs: +List<C.Spot>, +gs: +List<Nat>) -> Data:
  match a:
    case Aim{Ok.Plan{mk, +parts, near, +kinds, +outs, +k, short}, +r, feeds, +lines, +top}:
      +q = {kind_of(r) : Ta.Of}
      M.Both(M.Both(Sp.Good(parts, xs, cells, cells, at(r, now), order, Nil{}, 0n), {kinds_of(xs) == kinds_of(kinds) : +List<C.Spot>}),
        M.Both(Ta.Outlets(q, outs, xs, 0n, 0n), M.Both(Size(Nat.mul(3n, 1n+top), 1n+top, cells, order, Nil{}),
          M.Both(M.Both({Ta.sum(q, xs, Ta.Yet{}) == k : Nat}, {Ta.sum(q, xs, Ta.Did{}) == 0n : Nat}), Fronts(r, xs, lines, gs)))))

# ---- The supply so far ----

# One inlet of the rate n / (1+p) a tick: its credit g pays for what waits (l items) and what the inlet still owes (d),
# and the rate covers the use. q: an item's worth, owed: the use in a tick. ThreeRide.Side.
def Side(+owed: Nat, +q: Nat, +n: Nat, +p: Nat, +g: Nat, +l: Nat, +d: Nat, +log: +List<S.Seen>) -> Data:
  M.Both(T.Le(n, p), M.Both(T.Le(Nat.mul(owed, 1n+p), Nat.mul(q, n)), M.Both(Arr.Covered(g, q, 1n+p, Nat.add(Nat.mul(l, 1n+p), d)), M.Both(T.Le(d, p), M.Yes(S.settles(log, R.Rate{n, p}, d))))))

# i: the number of the first inlet. gs, ls, ds: credits, items that wait, and debts, an entry for each inlet.
def Sides(+e: Sp.Rule, xs: +List<C.Line>, rates: +List<R.Rate>, gs: +List<Nat>, ls: +List<Nat>, ds: +List<Nat>, +w: +List<S.Haul>, +pl: G.Plant, +s: G.State, +i: Nat) -> Data:
  match xs rates gs ls ds:
    case Nil{} Nil{} Nil{} Nil{} Nil{}:
      Unit
    case Con{C.Line{+item, blocks, lip}, xr} Con{R.Rate{+n, +p}, rr} Con{+g, gr} Con{+l, lr} Con{+d, dr}:
      M.Both(Side(Sp.item_owed(e, item), Sp.item_worth(e), n, p, g, l, d, L.seen(w, i, pl, s)), Sides(e, xr, rr, gr, lr, dr, w, pl, s, 1n+i))
    case _ _ _ _ _:
      Empty

# Before the first tick nothing counts.
def start(warm: Bool, +s: Nat) -> Nat:
  match warm:
    case True{}:
      s
    case False{}:
      0n

# What went over a line's credit while its first block was only busy: it pays for items to come. A line of one block, or
# of a phase conveyor and its end, has none. A LONGER LINE (claude/bend2-genlines, GenLineBank) says here how much it may be.
def Bank(x: C.Line, +b: Nat) -> Data:
  match x:
    case C.Line{item, Con{j, Nil{}}, lip}:
      {b == 0n : Nat}
    case C.Line{item, Con{j, Con{f, Nil{}}}, C.Thru{far}}:
      {b == 0n : Nat}
    case o:
      Empty

# ns: for each line a bound below its stock (GenAutoTally.InLine, the credit included) and its bank, which the proof lets
# fall by the work that is missing. bs: the banks.
def Stocks(+e: Sp.Rule, +warm: Bool, +xs: +List<C.Spot>, ls: +List<C.Line>, ns: +List<Nat>, bs: +List<Nat>) -> Data:
  match ls ns bs:
    case Nil{} Nil{} Nil{}:
      Unit
    case Con{C.Line{+item, +blocks, +lip}, r} Con{+n, s} Con{+b, q}:
      M.Both(M.Both(T.Le(n, start(warm, Nat.add(Ta.sum(kind_of(e), xs, Ta.InLine{item, Sp.r_m(e)}), b))), Bank(C.Line{item, blocks, lip}, b)), Stocks(e, warm, xs, r, s, q))
    case _ _ _:
      Empty

# ---- The invariant ----

# The feeds without what they bring in this tick.
def mute(fs: +List<G.Feed>) -> +List<G.Feed>:
  match fs:
    case Nil{}:
      Nil{}
    case Con{G.Feed{entry, dir, back, item, rate}, r}:
      G.Feed{entry, dir, back, item, R.Rate{0n, 0n}} <> mute(r)

def Runner(pl: G.Plant, +parts: +List<G.Part>, +feeds: +List<G.Feed>) -> Data:
  match pl:
    case G.Plant{ps, fs, gauge}:
      M.Both({ps == parts : +List<G.Part>}, {mute(fs) == mute(feeds) : +List<G.Feed>})

# w: the arrivals still to come. bs: the banks of the lines.
def Inv(+a: Aim, +rates: +List<R.Rate>, s: G.State, +w: +List<S.Haul>, +pl: G.Plant, +xs: +List<C.Spot>, +gs: +List<Nat>, +ds: +List<Nat>, +ns: +List<Nat>, +bs: +List<Nat>) -> Data:
  match a s:
    case Aim{Ok.Plan{+mk, +parts, +near, +kinds, +outs, +k, +short}, +r, +feeds, +lines, +top} G.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +b = {Aim{Ok.Plan{mk, parts, near, kinds, outs, k, short}, r, feeds, lines, top} : Aim}
      M.Both(M.Both(Runner(pl, parts, feeds), M.Both(M.No(fault), T.Le(clock, 19n))),
        M.Both(Fixed(b), M.Both(Morn(b, B.later(clock), cells, order, xs, gs),
          M.Both(Stocks(r, warm, xs, lines, ns, bs), Sides(r, lines, rates, gs, levels, ds, w, pl, G.State{cells, order, levels, clock, warm, fault}, 0n)))))

# ---- The law ----

def makers(c: C.Cert) -> Nat:
  match c:
    case C.Cert{spots, lines, outs, k, top, short}:
      k

# For every recipe, print and certificate that pass `ok`: the print keeps up at every rate its makers can make, for
# every neighbour order and both timings.
def Sound() -> Type:
  @+rec:G.Recipe -> @+p:U.Print -> @+c:C.Cert -> @+h:M.Yes(Ok.ok(rec, p, c)) -> U.AnyUp(rec, p, C.top_rate(Ok.the_maker(rec), makers(c)))
