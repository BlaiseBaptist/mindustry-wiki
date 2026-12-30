import Base
import ./Arith.bend as A
import ./AnySupply.bend as S
import ./Blocks.bend as B
import ./FloorRoom.bend as R
import ./FloorTouch.bend as T
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# What holds of every cell of a plant under Nominal timing (GenBlocks), if all
# its machines are of one kind: a machine's progress is a whole number of ticks
# below its craft time, and a plastanium conveyor that isn't ready is empty.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# The kind of machine: what it makes, how many at a time, the ticks of a craft
# and the bound of its progress.
type Orb is Data:
  Orb{goal: Nat, count: Nat, ticks: Nat, whole: U32}

# p is one of the numbers below n.
def among(n: Nat, +p: U32) -> Bool:
  match n:
    case 0n:
      False{}
    case 1n++m:
      Bool.or(U32.is_eq(p, U32.from_nat(m)), among(m, p))

def is_kind(m: G.Maker, k: Orb) -> Bool:
  match m k:
    case G.Maker{name, size, cost, power, tk, gain, wh, cap, fill, needs, makes, cn} Orb{goal, count, ticks, whole}:
          Bool.and(Nat.is_eq(makes, goal), Bool.and(Nat.is_eq(cn, count), U32.is_eq(wh, whole)))

def in_time(k: Orb, +p: U32) -> Bool:
  match k:
    case Orb{goal, count, +ticks, whole}:
      among(ticks, p)

def fine(c: G.Cell, +k: Orb) -> Bool:
  match c:
    case G.Craft{m, held, p, turn}:
      Bool.and(is_kind(m, k), in_time(k, p))
    case G.Tray{last, count, full, cool, warm, turn}:
      Bool.or(full, Nat.is_eq(count, 0n))
    case o:
      True{}

def clean(cs: +List<G.Cell>, +k: Orb) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{c, r}:
      Bool.and(fine(c, k), clean(r, k))

def Fit(+w: G.Work, +k: Orb) -> Data:
  Yes(clean(G.cells_of(w), k))

def fits(+i: Maybe<&2, Nat>, c: G.Cell, +k: Orb) -> Bool:
  fine(c, k)

def fits_at(+i: Maybe<&2, Nat>, c: Maybe<&2, G.Cell>, +k: Orb) -> Bool:
  match c:
    case None{}:
      True{}
    case Some{d}:
      fine(d, k)

def okay(+i: Maybe<&2, Nat>, +k: Orb) -> Yes(True{}):
  {==}

def seen_any(cs: +List<G.Cell>, j: Nat, +i: Maybe<&2, Nat>, +k: Orb, +y: Yes(clean(cs, k))) -> Yes(fits_at(i, List.get(&2, G.Cell, cs, j), k)):
  match cs j:
    case Nil{} j:
      {==}
    case Con{+c, +r} 0n:
      R.and_l(fine(c, k), clean(r, k), y)
    case Con{+c, +r} 1n+p:
      seen_any(r, p, i, k, R.and_r(fine(c, k), clean(r, k), y))

def seen_at(+cs: +List<G.Cell>, +j: Nat, +k: Orb, +y: Yes(clean(cs, k))) -> Yes(fits_at(Some{j}, List.get(&2, G.Cell, cs, j), k)):
  seen_any(cs, j, Some{j}, k, y)

def seen(+cs: +List<G.Cell>, i: Maybe<&2, Nat>, +k: Orb, y: Yes(clean(cs, k))) -> Yes(fits_at(i, G.cell_at(cs, i), k)):
  match i:
    case None{}:
      {==}
    case Some{+j}:
      seen_at(cs, j, k, y)

def set_clean(cs: +List<G.Cell>, i: Nat, +k: Orb, +c: G.Cell, +y: Yes(clean(cs, k)), +o: Yes(fine(c, k))) -> Yes(clean(List.set(&2, G.Cell, cs, i, c), k)):
  match cs i:
    case Nil{} i:
      y
    case Con{+d, +r} 0n:
      R.and_i(fine(c, k), clean(r, k), o, R.and_r(fine(d, k), clean(r, k), y))
    case Con{+d, +r} 1n+p:
      R.and_i(fine(d, k), clean(List.set(&2, G.Cell, r, p, c), k), R.and_l(fine(d, k), clean(r, k), y), set_clean(r, p, k, c, R.and_r(fine(d, k), clean(r, k), y), o))

# ---- The clock of a craft ----

def next(+p: U32) -> U32:
  M.rounded((p + 1 : U32))

# After a tick's work the progress is below the craft time again.
def goes_on(under: Bool, +q: U32, +full: U32, +ticks: Nat, +whole: U32) -> Bool:
  match under:
    case True{}:
      among(ticks, M.lower(q, whole))
    case False{}:
      among(ticks, M.lower((q - full : U32), whole))

def clock_go(n: Nat, +ticks: Nat, +whole: U32) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      Bool.and(goes_on(U32.is_lt(next(U32.from_nat(m)), U32.from_nat(ticks)), next(U32.from_nat(m)), U32.from_nat(ticks), ticks, whole), clock_go(m, ticks, whole))

def clock(k: Orb) -> Bool:
  match k:
    case Orb{goal, count, +ticks, +whole}:
      clock_go(ticks, ticks, whole)

def clock_at(n: Nat, +p: U32, +ticks: Nat, +whole: U32, h: Yes(among(n, p)), +y: Yes(clock_go(n, ticks, whole))) -> Yes(goes_on(U32.is_lt(next(p), U32.from_nat(ticks)), next(p), U32.from_nat(ticks), ticks, whole)):
  match n:
    case 0n:
      Empty.absurd(Yes(goes_on(U32.is_lt(next(p), U32.from_nat(ticks)), next(p), U32.from_nat(ticks), ticks, whole)), M.clash(h))
    case 1n++m:
      +q = {U32.from_nat(m) : U32}
      +a = {goes_on(U32.is_lt(next(q), U32.from_nat(ticks)), next(q), U32.from_nat(ticks), ticks, whole) : Bool}
      T.either(U32.is_eq(p, q), among(m, p), Yes(goes_on(U32.is_lt(next(p), U32.from_nat(ticks)), next(p), U32.from_nat(ticks), ticks, whole)), h,
        e => %Equal.sym(U32, p, q, M.u32_sound(p, q, e)) : Yes(goes_on(U32.is_lt(next(_), U32.from_nat(ticks)), next(_), U32.from_nat(ticks), ticks, whole))
          R.and_l(a, clock_go(m, ticks, whole), y),
        z => clock_at(m, p, ticks, whole, z, R.and_r(a, clock_go(m, ticks, whole), y)))

# The machine's own speed is one step a tick, for as many steps as a craft has.
# What stands outside takes what the machine makes.
def timed(p: Maybe<&2, G.Part>, +k: Orb) -> Bool:
  match p:
    case Some{G.Oven{powered, late, gain, full, near}}:
      match k:
        case Orb{goal, count, ticks, whole}:
          Bool.and(U32.is_eq(gain, 1), U32.is_eq(full, U32.from_nat(ticks)))
    case Some{G.Sink{want}}:
      match k:
        case Orb{goal, count, ticks, whole}:
          Nat.is_eq(want, goal)
    case o:
      True{}

def all_timed(ps: +List<G.Part>, +k: Orb) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, r}:
      Bool.and(timed(Some{p}, k), all_timed(r, k))

def timed_at(ps: +List<G.Part>, i: Nat, +k: Orb, +y: Yes(all_timed(ps, k))) -> Yes(timed(List.get(&2, G.Part, ps, i), k)):
  match ps i:
    case Nil{} i:
      {==}
    case Con{+p, +r} 0n:
      R.and_l(timed(Some{p}, k), all_timed(r, k), y)
    case Con{+p, +r} 1n+j:
      timed_at(r, j, k, R.and_r(timed(Some{p}, k), all_timed(r, k), y))

def whole_kind(m: G.Maker, +goal: Nat, +count: Nat, +ticks: Nat, +whole: U32, +y: Yes(is_kind(m, Orb{goal, count, ticks, whole}))) -> {G.whole_of(m) == whole : U32}:
  match m:
    case G.Maker{name, size, cost, power, tk, gain, +wh, cap, fill, needs, +makes, +cn}:
      M.u32_sound(wh, whole, R.and_r(Nat.is_eq(cn, count), U32.is_eq(wh, whole), R.and_r(Nat.is_eq(makes, goal), Bool.and(Nat.is_eq(cn, count), U32.is_eq(wh, whole)), y)))

def makes_kind(m: G.Maker, +goal: Nat, +count: Nat, +ticks: Nat, +whole: U32, +y: Yes(is_kind(m, Orb{goal, count, ticks, whole}))) -> {G.makes_of(m) == goal : Nat}:
  match m:
    case G.Maker{name, size, cost, power, tk, gain, +wh, cap, fill, needs, +makes, +cn}:
      A.eq_of_is_eq(makes, goal, R.and_l(Nat.is_eq(makes, goal), Bool.and(Nat.is_eq(cn, count), U32.is_eq(wh, whole)), y))

def count_kind(m: G.Maker, +goal: Nat, +count: Nat, +ticks: Nat, +whole: U32, +y: Yes(is_kind(m, Orb{goal, count, ticks, whole}))) -> {G.count_of(m) == count : Nat}:
  match m:
    case G.Maker{name, size, cost, power, tk, gain, +wh, cap, fill, needs, +makes, +cn}:
      A.eq_of_is_eq(cn, count, R.and_l(Nat.is_eq(cn, count), U32.is_eq(wh, whole), R.and_r(Nat.is_eq(makes, goal), Bool.and(Nat.is_eq(cn, count), U32.is_eq(wh, whole)), y)))

def then_go(under: Bool, +q: U32, +full: U32, k: Orb, m: G.Maker) -> Bool:
  match under:
    case True{}:
      in_time(k, M.lower(q, G.whole_of(m)))
    case False{}:
      in_time(k, M.lower((q - full : U32), G.whole_of(m)))

def same_go(under: Bool, +q: U32, +full: U32, +goal: Nat, +count: Nat, +ticks: Nat, +whole: U32, +m: G.Maker, e: {G.whole_of(m) == whole : U32}, y: Yes(goes_on(under, q, full, ticks, whole))) -> Yes(then_go(under, q, full, Orb{goal, count, ticks, whole}, m)):
  match under:
    case True{}:
      %Equal.sym(U32, G.whole_of(m), whole, e) : Yes(among(ticks, M.lower(q, _)))
      y
    case False{}:
      %Equal.sym(U32, G.whole_of(m), whole, e) : Yes(among(ticks, M.lower((q - full : U32), _)))
      y

def full_at(k: Orb) -> U32:
  match k:
    case Orb{goal, count, ticks, whole}:
      U32.from_nat(ticks)

# A tick of craft keeps the clock.
def tick_time(k: Orb, +m: G.Maker, +p: U32, +gain: U32, +full: U32, +ck: Yes(clock(k)), +km: Yes(is_kind(m, k)), +kp: Yes(in_time(k, p)), +g: {gain == 1 : U32}, +f: {full == full_at(k) : U32}) ->
    Yes(then_go(U32.is_lt(M.rounded((p + gain : U32)), full), M.rounded((p + gain : U32)), full, k, m)):
  match k:
    case Orb{+goal, +count, +ticks, +whole}:
      +k = {Orb{goal, count, ticks, whole} : Orb}
      %Equal.sym(U32, gain, 1, g) : Yes(then_go(U32.is_lt(M.rounded((p + _ : U32)), full), M.rounded((p + _ : U32)), full, k, m))
      %Equal.sym(U32, full, U32.from_nat(ticks), f) : Yes(then_go(U32.is_lt(next(p), _), next(p), _, k, m))
      same_go(U32.is_lt(next(p), U32.from_nat(ticks)), next(p), U32.from_nat(ticks), goal, count, ticks, whole, m, whole_kind(m, goal, count, ticks, whole, km), clock_at(ticks, p, ticks, whole, kp, ck))

def lose_ok(w: G.Work, +k: Orb, y: Fit(w, k)) -> Fit(G.lose(w), k):
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      y

def put_ok(+i: Nat, +c: G.Cell, +woke: Bool, w: G.Work, +k: Orb, y: Fit(w, k), f: Yes(fits(Some{i}, c, k))) -> Fit(G.put(i, c, woke, w), k):
  match w:
    case G.Work{+cells, done, todo, sold, wrong, lost}:
      set_clean(cells, i, k, c, y, f)

def stored_ok(got: Maybe<&2, G.Cell>, +woke: Bool, me: Maybe<&2, Nat>, +w: G.Work, +k: Orb, y: Fit(w, k), f: Yes(fits_at(me, got, k))) -> Fit(G.stored(got, woke, me, w), k):
  match got me:
    case None{} me:
      lose_ok(w, k, y)
    case Some{c} None{}:
      lose_ok(w, k, y)
    case Some{+c} Some{+i}:
      put_ok(i, c, woke, w, k, y, f)

def ship_ok(goal: Bool, w: G.Work, +k: Orb, y: Fit(w, k)) -> Fit(G.ship(goal, w), k):
  match goal w:
    case True{} G.Work{cells, done, todo, sold, wrong, lost}:
      y
    case False{} G.Work{cells, done, todo, sold, wrong, lost}:
      y

# ---- Taking in ----

def guard_ok(ok: Bool, +me: Maybe<&2, Nat>, +c: G.Cell, +k: Orb, f: Yes(fits(me, c, k))) -> Yes(fits_at(me, G.guard(ok, c), k)):
  match ok:
    case True{}:
      f
    case False{}:
      {==}

def belted_ok(l: Maybe<&2, G.Load>, +low: U32, +me: Maybe<&2, Nat>, +k: Orb) -> Yes(fits_at(me, G.belted(l, low), k)):
  match l:
    case None{}:
      {==}
    case Some{v}:
      okay(me, k)

def belt_in_ok(free: Bool, +load: G.Load, +item: Nat, +y: U32, +low: U32, +me: Maybe<&2, Nat>, +k: Orb) -> Yes(fits_at(me, G.belt_in(free, load, item, y, low), k)):
  match free:
    case False{}:
      {==}
    case True{}:
      belted_ok(G.push(load, item, y), low, me, k)

def belt_take_ok(e: M.Exit, +armored: Bool, +belt: Bool, +load: G.Load, +item: Nat, +low: U32, +me: Maybe<&2, Nat>, +k: Orb) -> Yes(fits_at(me, G.belt_take(e, armored, belt, load, item, low), k)):
  match e:
    case M.Into{i, +side}:
      belt_in_ok(Bool.and(M.open(low, side), Bool.or(Bool.not(armored), Bool.or(belt, Bool.not(side)))), load, item, M.entry(side), low, me, k)
    case M.Wall{}:
      {==}
    case M.Sink{}:
      {==}

def hub_take_ok(held: Maybe<&2, Nat>, +f: B.From, +item: Nat, +turns: +List<Nat>, +me: Maybe<&2, Nat>, +k: Orb) -> Yes(fits_at(me, G.hub_take(held, f, item, turns), k)):
  match held:
    case None{}:
      okay(me, k)
    case Some{i}:
      {==}

def cross_take_ok(+near: B.Four, +sn: Bool, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, dir: Game.Rot, +item: Nat, +tock: Bool, +me: Maybe<&2, Nat>, +k: Orb) ->
    Yes(fits_at(me, G.cross_take(near, sn, e, n, w, s, dir, item, tock), k)):
  match dir:
    case Game.East{}:
      guard_ok(G.lane_ok(e, B.pick4(near, Game.East{})), me, G.Lanes{sn, G.add(e, item, B.fresh_age(sn, tock)), n, w, s}, k, okay(me, k))
    case Game.North{}:
      guard_ok(G.lane_ok(n, B.pick4(near, Game.North{})), me, G.Lanes{sn, e, G.add(n, item, B.fresh_age(sn, tock)), w, s}, k, okay(me, k))
    case Game.West{}:
      guard_ok(G.lane_ok(w, B.pick4(near, Game.West{})), me, G.Lanes{sn, e, n, G.add(w, item, B.fresh_age(sn, tock)), s}, k, okay(me, k))
    case Game.South{}:
      guard_ok(G.lane_ok(s, B.pick4(near, Game.South{})), me, G.Lanes{sn, e, n, w, G.add(s, item, B.fresh_age(sn, tock))}, k, okay(me, k))

def tray_ok(ok: Bool, +item: Nat, +count: Nat, +cool: Nat, +warm: Nat, +turn: Nat, +me: Maybe<&2, Nat>, +k: Orb) -> Yes(fits_at(me, G.tray_in(ok, item, count, cool, warm, turn), k)):
  match ok:
    case True{}:
      okay(me, k)
    case False{}:
      {==}

def take_ok(part: Maybe<&2, G.Part>, cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool, +me: Maybe<&2, Nat>, +k: Orb, h: Yes(fits_at(me, cell, k))) -> Yes(fits_at(me, G.take(part, cell, dir, f, item, tock), k)):
  match part:
    case Some{G.Track{speed, +armored, +rot, front, aligned}}:
      match cell:
        case Some{G.Belt{+load, +low, nap}}:
          belt_take_ok(M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low, me, k)
        case None{}:
          {==}
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          {==}
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          {==}
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          {==}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Lift{+tm, +ls, +pp}}:
          {==}
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          {==}
        case Some{G.Still{}}:
          {==}
    case Some{G.Oven{powered, late, gain, full, near}}:
      match cell:
        case Some{G.Craft{+m, +held, +p, +turn}}:
          guard_ok(Bool.and(G.needed(G.nth0(G.needs_of(m), item)), Nat.is_lt(G.nth0(held, item), G.cap_of(m))), me, G.Craft{m, G.more_at(held, item), p, turn}, k, h)
        case None{}:
          {==}
        case Some{G.Belt{+load, +low, +nap}}:
          {==}
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          {==}
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          {==}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Lift{+tm, +ls, +pp}}:
          {==}
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          {==}
        case Some{G.Still{}}:
          {==}
    case Some{G.Hub{near}}:
      match cell:
        case Some{G.Held{+held, from, gate, age, +turns}}:
          hub_take_ok(held, f, item, turns, me, k)
        case None{}:
          {==}
        case Some{G.Belt{+load, +low, +nap}}:
          {==}
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          {==}
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          {==}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Lift{+tm, +ls, +pp}}:
          {==}
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          {==}
        case Some{G.Still{}}:
          {==}
    case Some{G.Cross{+near}}:
      match cell:
        case Some{G.Lanes{+sn, +e, +n, +w, +s2}}:
          cross_take_ok(near, sn, e, n, w, s2, dir, item, tock, me, k)
        case None{}:
          {==}
        case Some{G.Belt{+load, +low, +nap}}:
          {==}
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          {==}
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          {==}
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          {==}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Lift{+tm, +ls, +pp}}:
          {==}
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          {==}
        case Some{G.Still{}}:
          {==}
    case Some{G.Span{phase, powered, +to, open, near}}:
      match cell:
        case Some{G.Stock{+held, +tk, +turn, +buffer, +count, +had}}:
          guard_ok(Bool.and(Nat.is_lt(G.sum(held), 10n), Bool.or(B.link_of(f), B.not_ahead(to, dir))), me, G.Stock{G.more_at(held, item), tk, turn, buffer, count, had}, k, okay(me, k))
        case None{}:
          {==}
        case Some{G.Belt{+load, +low, +nap}}:
          {==}
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          {==}
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          {==}
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Lift{+tm, +ls, +pp}}:
          {==}
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          {==}
        case Some{G.Still{}}:
          {==}
    case Some{G.Stack{+dock, +front, near}}:
      match cell:
        case Some{G.Tray{+last, +count, full, +cool, +warm, +turn}}:
          tray_ok(Bool.and(B.loads(dock), Bool.and(Nat.is_eq(warm, 0n), Bool.and(Bool.or(Nat.is_eq(count, 0n), G.is_item(last, item)), Bool.and(Nat.is_lt(count, 10n), Bool.not(B.is_place(front, B.index_of(f))))))),
            item, count, cool, warm, turn, me, k)
        case None{}:
          {==}
        case Some{G.Belt{+load, +low, +nap}}:
          {==}
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          {==}
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          {==}
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          {==}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          {==}
        case Some{G.Lift{+tm, +ls, +pp}}:
          {==}
        case Some{G.Still{}}:
          {==}
    case None{}:
      {==}
    case Some{G.Gate{+kd, +it, +nr}}:
      {==}
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
      {==}
    case Some{G.Sink{+gl}}:
      {==}
    case Some{G.Fixed{}}:
      {==}

# ---- Handing over ----

def toggle_ok(f: B.Sides, d: Game.Rot, +me: Maybe<&2, Nat>, +k: Orb) -> Yes(fits(me, G.toggle(f, d), k)):
  match f d:
    case B.Sides{e, n, w, s} Game.East{}:
      okay(me, k)
    case B.Sides{e, n, w, s} Game.North{}:
      okay(me, k)
    case B.Sides{e, n, w, s} Game.West{}:
      okay(me, k)
    case B.Sides{e, n, w, s} Game.South{}:
      okay(me, k)

def flip_ok(+me: Maybe<&2, Nat>, p: B.Pick, +f: B.Sides, +w: G.Work, +k: Orb, y: Fit(w, k)) -> Fit(G.flip(me, p, f, w), k):
  match p:
    case B.Go{turn, Some{+d}}:
      stored_ok(Some{G.toggle(f, d)}, False{}, me, w, k, y, toggle_ok(f, d, me, k))
    case B.Go{turn, None{}}:
      y
    case B.Stay{}:
      y

def hand_ok(fuel: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, part: Maybe<&2, G.Part>, +cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Orb, +h: Yes(fits_at(me, cell, k)), +y: Fit(w, k)) ->
    Fit(G.hand(fuel, parts, t, me, part, cell, dir, f, item, w), k):
  match fuel:
    case 0n:
      lose_ok(w, k, y)
    case 1n++p:
      match part:
        case Some{G.Gate{+kind, +set, +near}}:
          match cell:
            case Some{G.Flips{+e, +n, +w2, +s2}}:
              +cs = {G.cells_of(w) : +List<G.Cell>}
              +on = {B.onward(me, kind, f) : B.From}
              +pick = {B.plan(kind, G.straight(kind, set, item), dir,
                G.accepts(p, parts, cs, B.pick4(near, dir), G.part_at(parts, B.pick4(near, dir)), G.cell_at(cs, B.pick4(near, dir)), dir, on, item),
                G.accepts(p, parts, cs, B.pick4(near, B.right(dir)), G.part_at(parts, B.pick4(near, B.right(dir))), G.cell_at(cs, B.pick4(near, B.right(dir))), B.right(dir), on, item),
                G.accepts(p, parts, cs, B.pick4(near, B.left(dir)), G.part_at(parts, B.pick4(near, B.left(dir))), G.cell_at(cs, B.pick4(near, B.left(dir))), B.left(dir), on, item),
                B.Sides{e, n, w2, s2}) : B.Pick}
              +v = {G.flip(me, pick, B.Sides{e, n, w2, s2}, w) : G.Work}
              +to = {B.target(near, pick) : Maybe<&2, Nat>}
              +z = {flip_ok(me, pick, B.Sides{e, n, w2, s2}, w, k, y) : Fit(v, k)}
              hand_ok(p, parts, t, to, G.part_at(parts, to), G.cell_at(G.cells_of(v), to), B.heading(pick, dir), on, item, v, k, seen(G.cells_of(v), to, k, z), z)
            case None{}:
              lose_ok(w, k, y)
            case Some{G.Belt{+load, +low, +nap}}:
              lose_ok(w, k, y)
            case Some{G.Craft{+mk, +hd, +pg, +tn}}:
              lose_ok(w, k, y)
            case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
              lose_ok(w, k, y)
            case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
              lose_ok(w, k, y)
            case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
              lose_ok(w, k, y)
            case Some{G.Lift{+tm, +ls, +pp}}:
              lose_ok(w, k, y)
            case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
              lose_ok(w, k, y)
            case Some{G.Still{}}:
              lose_ok(w, k, y)
        case Some{G.Sink{goal}}:
          ship_ok(Nat.is_eq(item, goal), w, k, y)
        case None{}:
          stored_ok(G.take(None{}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y, take_ok(None{}, cell, dir, f, item, B.tock_of(t), me, k, h))
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          stored_ok(G.take(Some{G.Track{sp, ar, ro, fr, al}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y, take_ok(Some{G.Track{sp, ar, ro, fr, al}}, cell, dir, f, item, B.tock_of(t), me, k, h))
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          stored_ok(G.take(Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y, take_ok(Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, B.tock_of(t), me, k, h))
        case Some{G.Hub{+nr}}:
          stored_ok(G.take(Some{G.Hub{nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y, take_ok(Some{G.Hub{nr}}, cell, dir, f, item, B.tock_of(t), me, k, h))
        case Some{G.Cross{+nr}}:
          stored_ok(G.take(Some{G.Cross{nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y, take_ok(Some{G.Cross{nr}}, cell, dir, f, item, B.tock_of(t), me, k, h))
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          stored_ok(G.take(Some{G.Span{ph, pw, tt, op, nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y, take_ok(Some{G.Span{ph, pw, tt, op, nr}}, cell, dir, f, item, B.tock_of(t), me, k, h))
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          stored_ok(G.take(Some{G.Lifter{it, ks, gr, un, fu}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y, take_ok(Some{G.Lifter{it, ks, gr, un, fu}}, cell, dir, f, item, B.tock_of(t), me, k, h))
        case Some{G.Stack{+dk, +fr, +nr}}:
          stored_ok(G.take(Some{G.Stack{dk, fr, nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y, take_ok(Some{G.Stack{dk, fr, nr}}, cell, dir, f, item, B.tock_of(t), me, k, h))
        case Some{G.Fixed{}}:
          stored_ok(G.take(Some{G.Fixed{}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y, take_ok(Some{G.Fixed{}}, cell, dir, f, item, B.tock_of(t), me, k, h))

def ok_work(w: Maybe<&2, G.Work>, +k: Orb) -> Bool:
  match w:
    case None{}:
      True{}
    case Some{v}:
      clean(G.cells_of(v), k)

def ok_sent(x: Maybe<&2, G.Sent>, +k: Orb) -> Bool:
  match x:
    case None{}:
      True{}
    case Some{G.Sent{turn, item, v}}:
      clean(G.cells_of(v), k)

def ok_passed(x: G.Passed, +k: Orb) -> Bool:
  match x:
    case G.Passed{rest, v}:
      clean(G.cells_of(v), k)

def ok(r: G.Moved, +i: Nat, +k: Orb) -> Bool:
  match r:
    case G.Moved{c, v}:
      Bool.and(clean(G.cells_of(v), k), fits(Some{i}, c, k))

def moved(+c: G.Cell, +v: G.Work, +i: Nat, +k: Orb, y: Fit(v, k), f: Yes(fits(Some{i}, c, k))) -> Yes(ok(G.Moved{c, v}, i, k)):
  R.and_i(clean(G.cells_of(v), k), fits(Some{i}, c, k), y, f)

def sent_ok(yes: Bool, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Orb, +y: Fit(w, k)) -> Yes(ok_work(G.sent(yes, parts, t, to, dir, f, item, w), k)):
  match yes:
    case True{}:
      hand_ok(3n, parts, t, to, G.part_at(parts, to), G.cell_at(G.cells_of(w), to), dir, f, item, w, k, seen(G.cells_of(w), to, k, y), y)
    case False{}:
      {==}

def give_ok(+parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Orb, +y: Fit(w, k)) -> Yes(ok_work(G.give(parts, t, to, dir, f, item, w), k)):
  sent_ok(G.accepts(3n, parts, G.cells_of(w), to, G.part_at(parts, to), G.cell_at(G.cells_of(w), to), dir, f, item), parts, t, to, dir, f, item, w, k, y)

# ---- Belts ----

def exits_ok(end: Bool, +parts: +List<G.Part>, +t: B.Tick, ln: B.Lane, +item: Nat, +w: G.Work, +k: Orb, +y: Fit(w, k)) -> Yes(ok_work(G.exits(end, parts, t, ln, item, w), k)):
  match end ln:
    case True{} B.Lane{+me, +front, +rot}:
      give_ok(parts, t, front, rot, B.From{me, True{}, False{}, False{}, False{}, False{}}, item, w, k, y)
    case False{} ln:
      {==}

def leave_ok(+p: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +item: Nat, +w: G.Work, +k: Orb, +y: Fit(w, k)) -> Yes(ok_work(G.leave(p, parts, t, ln, item, w), k)):
  exits_ok(U32.is_le(M.one(), p), parts, t, ln, item, w, k, y)

def one_ok(gone: Maybe<&2, G.Work>, +a: Nat, +p: U32, +w: G.Work, +i: Nat, +k: Orb, +y: Fit(w, k), z: Yes(ok_work(gone, k))) -> Yes(ok(G.one.go(gone, a, p, w), i, k)):
  match gone:
    case Some{+v}:
      moved(G.Belt{G.Empty{}, M.one(), 0n}, v, i, k, z, okay(Some{i}, k))
    case None{}:
      moved(G.Belt{G.One{a, p}, p, 0n}, w, i, k, y, okay(Some{i}, k))

def move1_ok(+a: Nat, +p: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Orb, +y: Fit(w, k)) -> Yes(ok(G.move1(a, p, parts, t, ln, w), i, k)):
  one_ok(G.leave(p, parts, t, ln, a, w), a, p, w, i, k, y, leave_ok(p, parts, t, ln, a, w, k, y))

def two_ok(gone: Maybe<&2, G.Work>, +a: Nat, +p: U32, +b: Nat, +q: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Orb, +y: Fit(w, k), +z: Yes(ok_work(gone, k))) ->
    Yes(ok(G.two.go(gone, a, p, b, q, speed, lim, parts, t, ln, w), i, k)):
  match gone:
    case Some{+v}:
      move1_ok(b, M.lead(q, speed, lim), parts, t, ln, v, i, k, z)
    case None{}:
      moved(G.Belt{G.Two{a, p, b, M.follow(q, p, speed, lim)}, M.lower(p, M.follow(q, p, speed, lim)), 0n}, w, i, k, y, okay(Some{i}, k))

def move2_ok(+a: Nat, +p: U32, +b: Nat, +q: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Orb, +y: Fit(w, k)) -> Yes(ok(G.move2(a, p, b, q, speed, lim, parts, t, ln, w), i, k)):
  two_ok(G.leave(p, parts, t, ln, a, w), a, p, b, q, speed, lim, parts, t, ln, w, i, k, y, leave_ok(p, parts, t, ln, a, w, k, y))

def three_ok(gone: Maybe<&2, G.Work>, +a: Nat, +p: U32, +b: Nat, +q: U32, +c: Nat, +r: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Orb, +y: Fit(w, k), +z: Yes(ok_work(gone, k))) ->
    Yes(ok(G.three.go(gone, a, p, b, q, c, r, speed, lim, parts, t, ln, w), i, k)):
  match gone:
    case Some{+v}:
      move2_ok(b, M.lead(q, speed, lim), c, r, speed, lim, parts, t, ln, v, i, k, z)
    case None{}:
      +q1 = {M.follow(q, p, speed, lim) : U32}
      +r1 = {M.follow(r, q1, speed, lim) : U32}
      moved(G.Belt{G.Three{a, p, b, q1, c, r1}, M.lower(M.lower(p, q1), r1), 0n}, w, i, k, y, okay(Some{i}, k))

def move3_ok(+a: Nat, +p: U32, +b: Nat, +q: U32, +c: Nat, +r: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Orb, +y: Fit(w, k)) -> Yes(ok(G.move3(a, p, b, q, c, r, speed, lim, parts, t, ln, w), i, k)):
  three_ok(G.leave(p, parts, t, ln, a, w), a, p, b, q, c, r, speed, lim, parts, t, ln, w, i, k, y, leave_ok(p, parts, t, ln, a, w, k, y))

def roll_ok(load: G.Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Orb, +y: Fit(w, k)) -> Yes(ok(G.roll(load, nap, speed, lim, parts, t, ln, w), i, k)):
  match load:
    case G.Empty{}:
      moved(G.Belt{G.Empty{}, M.one(), M.doze(Nat.is_lt(nap, 60n), nap)}, w, i, k, y, okay(Some{i}, k))
    case G.One{+a, +p}:
      move1_ok(a, M.lead(p, speed, lim), parts, t, ln, w, i, k, y)
    case G.Two{+a, +p, +b, +q}:
      move2_ok(a, M.lead(p, speed, lim), b, q, speed, lim, parts, t, ln, w, i, k, y)
    case G.Three{+a, +p, +b, +q, +c, +r}:
      move3_ok(a, M.lead(p, speed, lim), b, q, c, r, speed, lim, parts, t, ln, w, i, k, y)

# ---- Offering ----

def to_ok(+parts: +List<G.Part>, +t: B.Tick, +to: Nat, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Orb, +y: Fit(w, k)) ->
    Fit(G.hand(3n, parts, t, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, f, item, w), k):
  hand_ok(3n, parts, t, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, f, item, w, k, seen_at(G.cells_of(w), to, k, y), y)

def emit_ok(got: Maybe<&2, G.Found>, +parts: +List<G.Part>, +t: B.Tick, +f: B.From, +w: G.Work, +k: Orb, +y: Fit(w, k)) -> Yes(ok_sent(G.emit(got, parts, t, f, w), k)):
  match got:
    case None{}:
      {==}
    case Some{G.Found{n, +to, +dir, +item}}:
      to_ok(parts, t, to, dir, f, item, w, k, y)

def unload_ok(+parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +turn: Nat, +o: G.Offer, +w: G.Work, +k: Orb, +y: Fit(w, k)) -> Yes(ok_sent(G.unload(parts, t, me, near, turn, o, w), k)):
  emit_ok(G.scan(near, turn, parts, G.cells_of(w), B.plain(me), o), parts, t, B.plain(me), w, k, y)

# ---- Machines: e says that i isn't k ----

def crafted_ok(out: Maybe<&2, G.Sent>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work, +i: Nat, +k: Orb, +e: Yes(Bool.and(is_kind(m, k), in_time(k, p))), +y: Fit(w, k), z: Yes(ok_sent(out, k))) -> Yes(ok(G.crafted(out, m, held, p, turn, w), i, k)):
  match out:
    case Some{G.Sent{+j, item, +v}}:
      moved(G.Craft{m, held, p, j}, v, i, k, z, e)
    case None{}:
      moved(G.Craft{m, G.more_at(held, G.makes_of(m)), p, turn}, w, i, k, y, e)

def offload_one_ok(+parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, r: G.Moved, +k: Orb, +z: Yes(ok(r, i, k))) -> Yes(ok(G.offload_one(parts, t, i, near, r), i, k)):
  match r:
    case G.Moved{G.Craft{+m, +held, +p, +turn}, +w}:
      +y = {R.and_l(clean(G.cells_of(w), k), fits(Some{i}, G.Craft{m, held, p, turn}, k), z) : Fit(w, k)}
      crafted_ok(G.unload(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w), m, held, p, turn, w, i, k, R.and_r(clean(G.cells_of(w), k), fits(Some{i}, G.Craft{m, held, p, turn}, k), z), y,
        unload_ok(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w, k, y))
    case G.Moved{G.Belt{+load, +low, +nap} w}:
      z
    case G.Moved{G.Held{+it, +fr, +gt, +ag, +ts} w}:
      z
    case G.Moved{G.Lanes{+sn, +e1, +n1, +w1, +s1} w}:
      z
    case G.Moved{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} w}:
      z
    case G.Moved{G.Flips{+e1, +n1, +w1, +s1} w}:
      z
    case G.Moved{G.Lift{+tm, +ls, +pp} w}:
      z
    case G.Moved{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} w}:
      z
    case G.Moved{G.Still{} w}:
      z

def offload_ok(n: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +r: G.Moved, +k: Orb, +z: Yes(ok(r, i, k))) -> Yes(ok(G.offload(n, parts, t, i, near, r), i, k)):
  match n:
    case 0n:
      z
    case 1n+m:
      offload_ok(m, parts, t, i, near, G.offload_one(parts, t, i, near, r), k, offload_one_ok(parts, t, i, near, r, k, z))

def heat_ok(unfinished: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +full: U32, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Orb, +km: Yes(is_kind(m, k)), +e: Yes(then_go(unfinished, p, full, k, m)), +y: Fit(w, k)) ->
    Yes(ok(G.heat(unfinished, m, held, p, full, turn, parts, t, i, near, w), i, k)):
  match unfinished:
    case True{}:
      moved(G.Craft{m, held, M.lower(p, G.whole_of(m)), turn}, w, i, k, y, R.and_i(is_kind(m, k), in_time(k, M.lower(p, G.whole_of(m))), km, e))
    case False{}:
      +c = {G.Craft{m, G.paid(held, G.needs_of(m)), M.lower((p - full : U32), G.whole_of(m)), turn} : G.Cell}
      offload_ok(G.count_of(m), parts, t, i, near, G.Moved{c, w}, k, moved(c, w, i, k, y, R.and_i(is_kind(m, k), in_time(k, M.lower((p - full : U32), G.whole_of(m))), km, e)))

def cook_ok(ready: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +gain: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Orb, +ck: Yes(clock(k)), +g: {gain == 1 : U32}, +f: {full == full_at(k) : U32}, +e: Yes(Bool.and(is_kind(m, k), in_time(k, p))), +y: Fit(w, k)) ->
    Yes(ok(G.cook(ready, m, held, p, turn, gain, full, parts, t, i, near, w), i, k)):
  match ready:
    case True{}:
      +q = {M.rounded((p + gain : U32)) : U32}
      heat_ok(U32.is_lt(q, full), m, held, q, full, turn, parts, t, i, near, w, k, R.and_l(is_kind(m, k), in_time(k, p), e), tick_time(k, m, p, gain, full, ck, R.and_l(is_kind(m, k), in_time(k, p), e), R.and_r(is_kind(m, k), in_time(k, p), e), g, f), y)
    case False{}:
      moved(G.Craft{m, held, p, turn}, w, i, k, y, e)

def dumped_ok(out: Maybe<&2, G.Sent>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work, +i: Nat, +k: Orb, +e: Yes(Bool.and(is_kind(m, k), in_time(k, p))), +y: Fit(w, k), z: Yes(ok_sent(out, k))) -> Yes(ok(G.dumped(out, m, held, p, turn, w), i, k)):
  match out:
    case Some{G.Sent{+j, item, +v}}:
      moved(G.Craft{m, G.less_at(held, G.makes_of(m)), p, j}, v, i, k, z, e)
    case None{}:
      moved(G.Craft{m, held, p, turn}, w, i, k, y, e)

def dump_if_ok(some: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Orb, +e: Yes(Bool.and(is_kind(m, k), in_time(k, p))), +y: Fit(w, k)) ->
    Yes(ok(G.dump_if(some, m, held, p, turn, parts, t, i, near, w), i, k)):
  match some:
    case True{}:
      dumped_ok(G.unload(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w), m, held, p, turn, w, i, k, e, y, unload_ok(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w, k, y))
    case False{}:
      moved(G.Craft{m, held, p, turn}, w, i, k, y, e)

def dump_one_ok(+parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, r: G.Moved, +k: Orb, +z: Yes(ok(r, i, k))) -> Yes(ok(G.dump_one(parts, t, i, near, r), i, k)):
  match r:
    case G.Moved{G.Craft{+m, +held, +p, +turn}, +w}:
      dump_if_ok(G.needed(G.nth0(held, G.makes_of(m))), m, held, p, turn, parts, t, i, near, w, k, R.and_r(clean(G.cells_of(w), k), fits(Some{i}, G.Craft{m, held, p, turn}, k), z), R.and_l(clean(G.cells_of(w), k), fits(Some{i}, G.Craft{m, held, p, turn}, k), z))
    case G.Moved{G.Belt{+load, +low, +nap} w}:
      z
    case G.Moved{G.Held{+it, +fr, +gt, +ag, +ts} w}:
      z
    case G.Moved{G.Lanes{+sn, +e1, +n1, +w1, +s1} w}:
      z
    case G.Moved{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} w}:
      z
    case G.Moved{G.Flips{+e1, +n1, +w1, +s1} w}:
      z
    case G.Moved{G.Lift{+tm, +ls, +pp} w}:
      z
    case G.Moved{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} w}:
      z
    case G.Moved{G.Still{} w}:
      z

def dump_all_ok(n: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +r: G.Moved, +k: Orb, +z: Yes(ok(r, i, k))) -> Yes(ok(G.dump_all(n, parts, t, i, near, r), i, k)):
  match n:
    case 0n:
      z
    case 1n+m:
      dump_all_ok(m, parts, t, i, near, G.dump_one(parts, t, i, near, r), k, dump_one_ok(parts, t, i, near, r, k, z))

def dump_ok(fire: Bool, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +r: G.Moved, +k: Orb, +z: Yes(ok(r, i, k))) -> Yes(ok(G.dump(fire, parts, t, i, near, r), i, k)):
  match fire:
    case False{}:
      z
    case True{}:
      dump_all_ok(G.moved_count(r), parts, t, i, near, r, k, z)

# ---- Routers and junctions ----

def hub_send_ok(go: Bool, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +item: Nat, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +j: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Orb, +y: Fit(w, k)) ->
    Yes(ok(G.hub_send(go, parts, t, i, item, from, gate, age, turns, j, to, dir, w), i, k)):
  match go:
    case True{}:
      moved(G.emptied(item, 1n+j, turns), G.hand(3n, parts, t, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, B.plain(i), item, w), i, k, to_ok(parts, t, to, dir, B.plain(i), item, w, k, y), okay(Some{i}, k))
    case False{}:
      moved(G.Held{Some{item}, from, gate, age, turns}, w, i, k, y, okay(Some{i}, k))

def hub_go_ok(got: Maybe<&2, G.Found>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +item: Nat, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +w: G.Work, +k: Orb, +y: Fit(w, k)) -> Yes(ok(G.hub_go(got, parts, t, i, item, from, gate, age, turns, w), i, k)):
  match got:
    case None{}:
      moved(G.Held{Some{item}, from, gate, age, turns}, w, i, k, y, okay(Some{i}, k))
    case Some{G.Found{+j, +to, +dir, it}}:
      hub_send_ok(Bool.or(Nat.is_le(8n, age), Bool.not(G.slow(List.get(&2, G.Part, parts, to)))), parts, t, i, item, from, gate, age, turns, j, to, dir, w, k, y)

def hub_ok(held: Maybe<&2, Nat>, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Orb, +y: Fit(w, k)) -> Yes(ok(G.hub(held, from, gate, age, turns, parts, t, i, near, w), i, k)):
  match held:
    case None{}:
      moved(G.Held{None{}, from, gate, age, turns}, w, i, k, y, okay(Some{i}, k))
    case Some{+it}:
      hub_go_ok(G.scan(near, G.nth0(turns, it), parts, G.cells_of(w), B.plain(i), G.only(it, B.skip_if(gate, from))), parts, t, i, it, from, gate, Nat.min(8n, 1n+age), turns, w, k, y)

def ripe_ok(ripe: Bool, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Orb, +y: Fit(w, k)) -> Yes(ok_work(G.ripe_give(ripe, parts, t, to, dir, f, item, w), k)):
  match ripe:
    case True{}:
      give_ok(parts, t, to, dir, f, item, w, k, y)
    case False{}:
      {==}

def lane_go_ok(got: Maybe<&2, G.Work>, +item: Nat, +age: Nat, +rest: +List<G.Parcel>, +w: G.Work, +k: Orb, y: Fit(w, k), z: Yes(ok_work(got, k))) -> Yes(ok_passed(G.lane_go(got, item, age, rest, w), k)):
  match got:
    case Some{v}:
      z
    case None{}:
      y

def lane_ok(q: +List<G.Parcel>, +wait: Nat, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +w: G.Work, +k: Orb, +y: Fit(w, k)) -> Yes(ok_passed(G.lane(q, wait, parts, t, to, dir, f, w), k)):
  match q:
    case Nil{}:
      y
    case Con{G.Parcel{+item, +age}, +rest}:
      lane_go_ok(G.ripe_give(Nat.is_le(wait, age), parts, t, to, dir, f, item, w), item, age, rest, w, k, y, ripe_ok(Nat.is_le(wait, age), parts, t, to, dir, f, item, w, k, y))

def cross_s_ok(x: G.Passed, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +t: B.Tick, +i: Nat, +k: Orb, y: Yes(ok_passed(x, k))) -> Yes(ok(G.cross_s(x, e, n, w, t), i, k)):
  match x:
    case G.Passed{+s, +v}:
      moved(G.Lanes{B.tock_of(t), G.older(e, 26n), G.older(n, 26n), G.older(w, 26n), G.older(s, 26n)}, v, i, k, y, okay(Some{i}, k))

def cross_w_ok(x: G.Passed, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +k: Orb, +y: Yes(ok_passed(x, k))) -> Yes(ok(G.cross_w(x, e, n, s, parts, t, i, near), i, k)):
  match x:
    case G.Passed{+w, +v}:
      cross_s_ok(G.lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(i), v), e, n, w, t, i, k, lane_ok(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(i), v, k, y))

def cross_n_ok(x: G.Passed, +e: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +k: Orb, +y: Yes(ok_passed(x, k))) -> Yes(ok(G.cross_n(x, e, w, s, parts, t, i, near), i, k)):
  match x:
    case G.Passed{+n, +v}:
      cross_w_ok(G.lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(i), v), e, n, s, parts, t, i, near, k, lane_ok(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(i), v, k, y))

def cross_e_ok(x: G.Passed, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +k: Orb, +y: Yes(ok_passed(x, k))) -> Yes(ok(G.cross_e(x, n, w, s, parts, t, i, near), i, k)):
  match x:
    case G.Passed{+e, +v}:
      cross_n_ok(G.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(i), v), e, w, s, parts, t, i, near, k, lane_ok(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(i), v, k, y))

def cross_ok(+e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +v: G.Work, +k: Orb, +y: Fit(v, k)) -> Yes(ok(G.cross(e, n, w, s, parts, t, i, near, v), i, k)):
  cross_e_ok(G.lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(i), v), n, w, s, parts, t, i, near, k, lane_ok(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(i), v, k, y))

# ---- Bridges ----

def bridge_out_ok(beat: Bool, +q: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Orb, +y: Fit(w, k)) -> Yes(ok_passed(G.bridge_out(beat, q, parts, t, i, to, dir, w), k)):
  match beat:
    case True{}:
      lane_ok(q, 74n, parts, t, Some{to}, dir, B.linked(i), w, k, y)
    case False{}:
      y

def bridge_done_ok(x: G.Passed, +held: +List<Nat>, +take: Nat, +turn: Nat, +i: Nat, +k: Orb, y: Yes(ok_passed(x, k))) -> Yes(ok(G.bridge_done(x, held, take, turn), i, k)):
  match x:
    case G.Passed{+rest, +v}:
      moved(G.Stock{held, take, turn, rest, 0n, False{}}, v, i, k, y, okay(Some{i}, k))

def bridge_ok(tk: G.Taken, +buffer: +List<G.Parcel>, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Orb, +y: Fit(w, k)) -> Yes(ok(G.bridge(tk, buffer, turn, parts, t, i, to, dir, w), i, k)):
  match tk:
    case G.Taken{+item, +held, +take}:
      bridge_done_ok(G.bridge_out(B.beat_of(t), G.pushed(item, buffer), parts, t, i, to, dir, w), held, take, turn, i, k, bridge_out_ok(B.beat_of(t), G.pushed(item, buffer), parts, t, i, to, dir, w, k, y))

def phase_back_ok(got: Maybe<&2, G.Work>, +it: Nat, +held: +List<Nat>, +take: Nat, +turn: Nat, +count: Nat, +w: G.Work, +i: Nat, +k: Orb, y: Fit(w, k), z: Yes(ok_work(got, k))) -> Yes(ok(G.phase_back(got, it, held, take, turn, count, w), i, k)):
  match got:
    case Some{+v}:
      moved(G.Stock{held, take, turn, Nil{}, count, True{}}, v, i, k, z, okay(Some{i}, k))
    case None{}:
      moved(G.Stock{G.more_at(held, it), take, turn, Nil{}, count, True{}}, w, i, k, y, okay(Some{i}, k))

def phase_sent_ok(tk: G.Taken, +count: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Orb, +y: Fit(w, k)) -> Yes(ok(G.phase_sent(tk, count, turn, parts, t, i, to, dir, w), i, k)):
  match tk:
    case G.Taken{None{}, +held, +take}:
      moved(G.Stock{held, take, turn, Nil{}, count, True{}}, w, i, k, y, okay(Some{i}, k))
    case G.Taken{Some{+it}, +held, +take}:
      phase_back_ok(G.give(parts, t, Some{to}, dir, B.linked(i), it, w), it, held, take, turn, count, w, i, k, y, give_ok(parts, t, Some{to}, dir, B.linked(i), it, w, k, y))

def phase_go_ok(now: Bool, +count: Nat, +take: Nat, +held: +List<Nat>, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Orb, +y: Fit(w, k)) -> Yes(ok(G.phase_go(now, count, take, held, turn, parts, t, i, to, dir, w), i, k)):
  match now:
    case False{}:
      moved(G.Stock{held, take, turn, Nil{}, count, True{}}, w, i, k, y, okay(Some{i}, k))
    case True{}:
      phase_sent_ok(G.take_next(take, held), Nat.sub(count, 2n), turn, parts, t, i, to, dir, w, k, y)

def out_go_ok(x: Maybe<&2, G.Sent>, +held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +w: G.Work, +i: Nat, +k: Orb, y: Fit(w, k), z: Yes(ok_sent(x, k))) -> Yes(ok(G.out_go(x, held, take, turn, buffer, count, w), i, k)):
  match x:
    case None{}:
      moved(G.Stock{held, take, turn, buffer, count, False{}}, w, i, k, y, okay(Some{i}, k))
    case Some{G.Sent{+j, +item, +v}}:
      moved(G.stock_less(item, held, take, j, buffer, count), v, i, k, z, okay(Some{i}, k))

def hand_out_ok(+held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +open: B.Sides, +near: +List<B.Way>, +w: G.Work, +k: Orb, +y: Fit(w, k)) ->
    Yes(ok(G.hand_out(held, take, turn, buffer, count, parts, t, i, open, near, w), i, k)):
  +got = {G.scan(near, turn, parts, G.cells_of(w), B.plain(i), G.Offer{G.held_items(held, 0n), open, None{}}) : Maybe<&2, G.Found>}
  out_go_ok(G.emit(got, parts, t, B.plain(i), w), held, take, turn, buffer, count, w, i, k, y, emit_ok(got, parts, t, B.plain(i), w, k, y))

def span_ok(to: Maybe<&2, B.Way>, phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +had: Bool, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Orb, +y: Fit(w, k)) ->
    Yes(ok(G.span(to, phase, powered, open, near, held, take, turn, buffer, count, had, parts, t, i, w), i, k)):
  match to phase:
    case None{} phase:
      hand_out_ok(held, take, turn, buffer, count, parts, t, i, open, near, w, k, y)
    case Some{B.Way{+j, +d}} False{}:
      bridge_ok(G.room_take(Nat.is_lt(G.qlen(buffer), 14n), take, held), G.older(buffer, 74n), turn, parts, t, i, j, d, w, k, y)
    case Some{B.Way{+j, +d}} True{}:
      +c = {Nat.add(count, M.ones(Bool.and(B.warm_of(t), Bool.and(powered, had)))) : Nat}
      phase_go_ok(Nat.is_le(2n, c), c, take, held, turn, parts, t, i, j, d, w, k, y)

# ---- Unloaders ----

def less_tray(count: Nat) -> Yes(Bool.or(Nat.is_lt(1n, count), Nat.is_eq(Nat.sub(count, 1n), 0n))):
  match count:
    case 0n:
      {==}
    case 1n+0n:
      {==}
    case 2n+p:
      {==}

def less_ok(c: Maybe<&2, G.Cell>, +item: Nat, +from: Nat, +k: Orb, y: Yes(fits_at(Some{from}, c, k))) -> Yes(fits_at(Some{from}, G.less_one(c, item), k)):
  match c:
    case Some{G.Craft{+m, +held, +p, +turn}}:
      y
    case Some{G.Tray{last, count, full, cool, warm, turn}}:
      less_tray(count)
    case None{}:
      {==}
    case Some{G.Belt{+load, +low, +nap}}:
      {==}
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      {==}
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      {==}
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      {==}
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      {==}
    case Some{G.Lift{+tm, +ls, +pp}}:
      {==}
    case Some{G.Still{}}:
      {==}

def lifted_ok(got: Maybe<&2, G.Work>, +from: Nat, +to: Nat, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +w: G.Work, +i: Nat, +k: Orb, +y: Fit(w, k), +z: Yes(ok_work(got, k))) -> Yes(ok(G.lifted(got, from, to, item, ss, now, full, w), i, k)):
  match got:
    case None{}:
      moved(G.Lift{M.lower(now, full), item, B.ranks(B.kept(ss, None{}, None{}))}, G.lose(w), i, k, lose_ok(w, k, y), okay(Some{i}, k))
    case Some{+v}:
      +c = {G.less_one(G.cell_at(G.cells_of(v), Some{from}), item) : Maybe<&2, G.Cell>}
      moved(G.Lift{(now - full : U32), item, B.ranks(B.kept(ss, Some{from}, Some{to}))}, G.stored(c, False{}, Some{from}, v), i, k,
        stored_ok(c, False{}, Some{from}, v, k, z, less_ok(G.cell_at(G.cells_of(v), Some{from}), item, from, k, seen(G.cells_of(v), Some{from}, k, z))), okay(Some{i}, k))

def moving_ok(yes: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Orb, +y: Fit(w, k)) -> Yes(ok(G.moving(yes, to, dir, from, item, ss, now, full, parts, t, i, w), i, k)):
  match yes:
    case True{}:
      lifted_ok(G.give(parts, t, Some{to}, dir, B.plain(i), item, w), from, to, item, ss, now, full, w, i, k, y, give_ok(parts, t, Some{to}, dir, B.plain(i), item, w, k, y))
    case False{}:
      moved(G.Lift{M.lower(now, full), item, B.ranks(B.kept(ss, None{}, None{}))}, w, i, k, y, okay(Some{i}, k))

def move_ok(to: Maybe<&2, B.Stat>, from: Maybe<&2, B.Stat>, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Orb, +y: Fit(w, k)) -> Yes(ok(G.move(to, from, item, ss, now, full, parts, t, i, w), i, k)):
  match to from:
    case Some{B.Stat{+tk, +td, tu, +tl, tg, tt}} Some{B.Stat{+fk, fd, fu, +fl, fg, +ft}}:
      moving_ok(Bool.or(Bool.not(Nat.is_eq(fl, tl)), Bool.not(ft)), tk, td, fk, item, ss, now, full, parts, t, i, w, k, y)
    case None{} from:
      moved(G.Lift{M.lower(now, full), item, B.ranks(B.kept(ss, None{}, None{}))}, w, i, k, y, okay(Some{i}, k))
    case Some{B.Stat{tk, td, tu, tl, tg, tt}} None{}:
      moved(G.Lift{M.lower(now, full), item, B.ranks(B.kept(ss, None{}, None{}))}, w, i, k, y, okay(Some{i}, k))

def act_ok(c: Maybe<&2, G.Chosen>, +gr: G.Grain, +now: U32, +full: U32, +last: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Orb, +y: Fit(w, k)) -> Yes(ok(G.act(c, gr, now, full, last, ps, parts, t, i, w), i, k)):
  match c:
    case None{}:
      moved(G.Lift{M.lower(now, full), last, ps}, w, i, k, y, okay(Some{i}, k))
    case Some{G.Chosen{+item, +ss}}:
      +so = {G.sort(G.full_of(gr), B.bump(ss), Nil{}) : +List<B.Stat>}
      move_ok(B.first_taker(so), B.last_giver(so), item, so, now, full, parts, t, i, w, k, y)

def lifting_ok(few: Bool, wait: Bool, +set: Maybe<&2, Nat>, +kinds: Nat, +gr: G.Grain, +timer: U32, +now: U32, +full: U32, +last: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Orb, +y: Fit(w, k)) ->
    Yes(ok(G.lifting(few, wait, set, kinds, gr, timer, now, full, last, ps, parts, t, i, w), i, k)):
  match few wait:
    case True{} wait:
      moved(G.Lift{timer, last, ps}, w, i, k, y, okay(Some{i}, k))
    case False{} True{}:
      moved(G.Lift{now, last, ps}, w, i, k, y, okay(Some{i}, k))
    case False{} False{}:
      act_ok(G.choose(set, last, kinds, ps, parts, G.cells_of(w), i, gr), gr, now, full, last, ps, parts, t, i, w, k, y)

# ---- Plastanium conveyors ----

def tray_at(+last: Maybe<&2, Nat>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +w: G.Work, +i: Nat, +k: Orb, y: Fit(w, k), h: Yes(Bool.or(full, Nat.is_eq(count, 0n)))) -> Yes(ok(G.Moved{G.Tray{last, count, full, cool, warm, turn}, w}, i, k)):
  moved(G.Tray{last, count, full, cool, warm, turn}, w, i, k, y, h)

def tray_done_ok(done: Bool, +j: Nat, +v: G.Work, more: Nat -> G.Work -> G.Moved, +i: Nat, +k: Orb, y: Fit(v, k), z: Yes(ok(more(j, v), i, k))) -> Yes(ok(G.tray_done(done, j, v, more), i, k)):
  match done:
    case True{}:
      tray_at(None{}, 0n, False{}, 0n, 0n, j, v, i, k, y, {==})
    case False{}:
      z

def poured_ok(out: Maybe<&2, G.Sent>, +last: Maybe<&2, Nat>, +count: Nat, +turn: Nat, +w: G.Work, more: Nat -> G.Work -> G.Moved, +i: Nat, +k: Orb, +y: Fit(w, k), +z: Yes(ok_sent(out, k)), f: @+j:Nat -> @+v:G.Work -> Fit(v, k) -> Yes(ok(more(j, v), i, k))) ->
    Yes(ok(G.poured(out, last, count, turn, w, more), i, k)):
  match out:
    case None{}:
      tray_at(last, count, True{}, 0n, 0n, turn, w, i, k, y, {==})
    case Some{G.Sent{+j, item, +v}}:
      tray_done_ok(Nat.is_eq(count, 1n), j, v, more, i, k, z, f(j, v, z))

def pour_out_ok(fuel: Nat, +last: Maybe<&2, Nat>, +count: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Orb, +y: Fit(w, k)) -> Yes(ok(G.pour_out(fuel, last, count, turn, parts, t, i, near, w), i, k)):
  match fuel:
    case 0n:
      tray_at(last, count, True{}, 0n, 0n, turn, w, i, k, y, {==})
    case 1n++p:
      poured_ok(G.unload(parts, t, i, near, turn, G.tray_offer(last), w), last, count, turn, w, j => v => G.pour_out(p, last, Nat.sub(count, 1n), j, parts, t, i, near, v), i, k, y,
        unload_ok(parts, t, i, near, turn, G.tray_offer(last), w, k, y), +j => +v => +z => pour_out_ok(p, last, Nat.sub(count, 1n), j, parts, t, i, near, v, k, z))

def pass_to_ok(front: Maybe<&2, Nat>, part: Maybe<&2, G.Part>, cell: Maybe<&2, G.Cell>, +last: Maybe<&2, Nat>, +count: Nat, +warm: Nat, +turn: Nat, +w: G.Work, +i: Nat, +k: Orb, +y: Fit(w, k)) -> Yes(ok(G.pass_to(front, part, cell, last, count, warm, turn, w), i, k)):
  match front:
    case None{}:
      tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y, {==})
    case Some{+j}:
      match part:
        case Some{G.Stack{d2, f2, n2}}:
          match cell:
            case Some{G.Tray{l2, +c2, True{}, cool2, warm2, +t2}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y, {==})
            case Some{G.Tray{l2, +c2, False{}, cool2, warm2, +t2}}:
              +c = {G.Tray{last, Nat.add(c2, count), True{}, 16n, 0n, t2} : G.Cell}
              tray_at(last, 0n, False{}, 30n, 15n, turn, G.put(j, c, False{}, w), i, k, put_ok(j, c, False{}, w, k, y, okay(Some{j}, k)), {==})
            case None{}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y, {==})
            case Some{G.Belt{+load, +low, +nap}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y, {==})
            case Some{G.Craft{+mk, +hd, +pg, +tn}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y, {==})
            case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y, {==})
            case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y, {==})
            case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y, {==})
            case Some{G.Flips{+e1, +n1, +w1, +s1}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y, {==})
            case Some{G.Lift{+tm, +ls, +pp}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y, {==})
            case Some{G.Still{}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y, {==})
        case None{}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y, {==})
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y, {==})
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y, {==})
        case Some{G.Hub{+nr}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y, {==})
        case Some{G.Cross{+nr}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y, {==})
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y, {==})
        case Some{G.Gate{+kd, +it, +nr}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y, {==})
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y, {==})
        case Some{G.Sink{+gl}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y, {==})
        case Some{G.Fixed{}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y, {==})

def pass_on_ok(go: Bool, +front: Maybe<&2, Nat>, +last: Maybe<&2, Nat>, +count: Nat, +warm: Nat, +turn: Nat, +parts: +List<G.Part>, +w: G.Work, +i: Nat, +k: Orb, +y: Fit(w, k)) -> Yes(ok(G.pass_on(go, front, last, count, warm, turn, parts, w), i, k)):
  match go:
    case False{}:
      tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y, {==})
    case True{}:
      pass_to_ok(front, G.part_at(parts, front), G.cell_at(G.cells_of(w), front), last, count, warm, turn, w, i, k, y)

def hauling_ok(go: Bool, dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, Nat>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Orb, +y: Fit(w, k), +h: Yes(Bool.or(full, Nat.is_eq(count, 0n)))) ->
    Yes(ok(G.hauling(go, dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w), i, k)):
  match go dock:
    case False{} dock:
      tray_at(last, count, full, cool, warm, turn, w, i, k, y, h)
    case True{} B.Unloads{}:
      pour_out_ok(count, last, count, turn, parts, t, i, near, w, k, y)
    case True{} B.Loads{}:
      pass_on_ok(Nat.is_lt(9n, count), front, last, count, warm, turn, parts, w, i, k, y)
    case True{} B.Hauls{}:
      pass_on_ok(True{}, front, last, count, warm, turn, parts, w, i, k, y)

# ---- Every update, and a tick ----

def gain_one(k: Orb, +powered: Bool, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +y: Yes(timed(Some{G.Oven{powered, late, gain, full, near}}, k))) -> {gain == 1 : U32}:
  match k:
    case Orb{goal, count, +ticks, whole}:
      M.u32_sound(gain, 1, R.and_l(U32.is_eq(gain, 1), U32.is_eq(full, U32.from_nat(ticks)), y))

def full_all(k: Orb, +powered: Bool, +late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +y: Yes(timed(Some{G.Oven{powered, late, gain, full, near}}, k))) -> {full == full_at(k) : U32}:
  match k:
    case Orb{goal, count, +ticks, whole}:
      M.u32_sound(full, U32.from_nat(ticks), R.and_r(U32.is_eq(gain, 1), U32.is_eq(full, U32.from_nat(ticks)), y))

def update_ok(part: Maybe<&2, G.Part>, c: G.Cell, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Orb, +ck: Yes(clock(k)), +tm: Yes(timed(part, k)), +h: Yes(fits(Some{i}, c, k)), +y: Fit(w, k)) -> Yes(ok(G.update(part, c, parts, t, i, w), i, k)):
  match part:
    case None{}:
      moved(c, w, i, k, y, h)
    case Some{G.Track{+speed, armored, +rot, +front, +aligned}}:
      match c:
        case G.Belt{+load, +low, +nap}:
          roll_ok(load, nap, speed, G.limit(aligned, front, G.cells_of(w)), parts, t, B.Lane{i, front, rot}, w, i, k, y)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, i, k, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, i, k, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, i, k, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, i, k, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, i, k, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, i, k, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, y, h)
    case Some{G.Oven{+powered, +late, +gain, +full, +near}}:
      match c:
        case G.Craft{+m, +held, +p, +turn}:
          +r = {Bool.and(Bool.and(powered, Bool.and(Bool.or(Bool.not(late), B.warm_of(t)), G.has_room(m, G.nth0(held, G.makes_of(m))))), G.affords(held, G.needs_of(m))) : Bool}
          dump_ok(B.fire_of(t), parts, t, i, near, G.cook(r, m, held, p, turn, gain, full, parts, t, i, near, w), k, cook_ok(r, m, held, p, turn, gain, full, parts, t, i, near, w, k, ck, gain_one(k, powered, late, gain, full, near, tm), full_all(k, powered, late, gain, full, near, tm), h, y))
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, i, k, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, i, k, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, i, k, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, i, k, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, i, k, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, i, k, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, y, h)
    case Some{G.Hub{+near}}:
      match c:
        case G.Held{+held, +from, +gate, +age, +turns}:
          hub_ok(held, from, gate, age, turns, parts, t, i, near, w, k, y)
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, i, k, y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, i, k, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, i, k, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, i, k, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, i, k, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, i, k, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, y, h)
    case Some{G.Cross{+near}}:
      match c:
        case G.Lanes{+sn, +e, +n, +w2, +s}:
          cross_ok(e, n, w2, s, parts, t, i, near, w, k, y)
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, i, k, y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, i, k, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, i, k, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, i, k, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, i, k, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, i, k, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, y, h)
    case Some{G.Span{+phase, +powered, +to, +open, +near}}:
      match c:
        case G.Stock{+held, +take, +turn, +buffer, +count, +had}:
          span_ok(to, phase, powered, open, near, held, take, turn, buffer, count, had, parts, t, i, w, k, y)
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, i, k, y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, i, k, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, i, k, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, i, k, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, i, k, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, i, k, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, y, h)
    case Some{G.Lifter{+set, +kinds, +grain, +unit, +full}}:
      match c:
        case G.Lift{+timer, +last, +ps}:
          +now = {(timer + unit : U32) : U32}
          lifting_ok(Nat.is_lt(List.length(&2, B.Partner, ps), 2n), U32.is_lt(now, full), set, kinds, grain, timer, now, full, last, ps, parts, t, i, w, k, y)
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, i, k, y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, i, k, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, i, k, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, i, k, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, i, k, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, i, k, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, y, h)
    case Some{G.Stack{+dock, +front, +near}}:
      match c:
        case G.Tray{+last, +count, +full, +cool, +warm, +turn}:
          hauling_ok(Bool.and(full, Nat.is_eq(Nat.sub(cool, 1n), 0n)), dock, front, near, last, count, full, Nat.sub(cool, 1n), Nat.sub(warm, 1n), turn, parts, t, i, w, k, y, h)
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, i, k, y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, i, k, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, i, k, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, i, k, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, i, k, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, i, k, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, y, h)
    case None{}:
      moved(c, w, i, k, y, h)
    case Some{G.Gate{+kd, +it, +nr}}:
      moved(c, w, i, k, y, h)
    case Some{G.Sink{+gl}}:
      moved(c, w, i, k, y, h)
    case Some{G.Fixed{}}:
      moved(c, w, i, k, y, h)

def requeue_ok(gone: Bool, +c: G.Cell, +i: Nat, w: G.Work, +k: Orb, h: Yes(fits(Some{i}, c, k)), y: Fit(w, k)) -> Fit(G.requeue(gone, c, i, w), k):
  match gone w:
    case True{} G.Work{+cells, done, todo, sold, wrong, lost}:
      set_clean(cells, i, k, c, y, h)
    case False{} G.Work{+cells, done, todo, sold, wrong, lost}:
      set_clean(cells, i, k, c, y, h)

def settle_ok(+i: Nat, r: G.Moved, +k: Orb, +z: Yes(ok(r, i, k))) -> Fit(G.settle(i, r), k):
  match r:
    case G.Moved{+c, +w}:
      requeue_ok(G.cell_asleep(c), c, i, w, k, R.and_r(clean(G.cells_of(w), k), fits(Some{i}, c, k), z), R.and_l(clean(G.cells_of(w), k), fits(Some{i}, c, k), z))

def visit_ok(cell: Maybe<&2, G.Cell>, +part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, w: G.Work, +k: Orb, +ck: Yes(clock(k)), +tm: Yes(timed(part, k)), +h: Yes(fits_at(Some{i}, cell, k)), +y: Fit(w, k)) -> Fit(G.visit(cell, part, parts, t, i, w), k):
  match cell w:
    case None{} G.Work{cells, done, todo, sold, wrong, lost}:
      y
    case Some{+c} +w:
      settle_ok(i, G.update(part, c, parts, t, i, w), k, update_ok(part, c, parts, t, i, w, k, ck, tm, h, y))

def run_ok(fuel: Nat, +parts: +List<G.Part>, +t: B.Tick, w: G.Work, +k: Orb, +ck: Yes(clock(k)), +tm: Yes(all_timed(parts, k)), +y: Fit(w, k)) -> Fit(G.run(fuel, parts, t, w), k):
  match fuel w:
    case 0n G.Work{cells, done, Nil{}, sold, wrong, lost}:
      y
    case 0n G.Work{cells, done, Con{i, r}, sold, wrong, lost}:
      y
    case 1n+f G.Work{cells, done, Nil{}, sold, wrong, lost}:
      y
    case 1n+f G.Work{+cells, +done, Con{+i, +r}, +sold, +wrong, +lost}:
      +v = {G.Work{cells, done, r, sold, wrong, lost} : G.Work}
      run_ok(f, parts, t, G.visit(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, v), k, ck, tm, visit_ok(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, v, k, ck, timed_at(parts, i, k, tm), seen_at(cells, i, k, y), y))

def ok_fill(f: G.Fill, +k: Orb) -> Bool:
  match f:
    case G.Fill{level, count, w}:
      clean(G.cells_of(w), k)

def fed_ok(took: Maybe<&2, G.Work>, +level: Nat, +unit: Nat, +count: Nat, +w: G.Work, +k: Orb, y: Fit(w, k), z: Yes(ok_work(took, k))) -> Yes(ok_fill(G.fed(took, level, unit, count, w), k)):
  match took:
    case Some{v}:
      z
    case None{}:
      y

def fill_go_ok(n: Nat, +parts: +List<G.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: Nat, f: G.Fill, +k: Orb, +y: Yes(ok_fill(f, k))) -> Yes(ok_fill(G.fill.go(n, parts, t, entry, dir, back, unit, item, f), k)):
  match n f:
    case 0n f:
      y
    case 1n+p G.Fill{+level, +count, +w}:
      +got = {G.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w) : Maybe<&2, G.Work>}
      fill_go_ok(p, parts, t, entry, dir, back, unit, item, G.fed(got, level, unit, count, w), k, fed_ok(got, level, unit, count, w, k, y, ripe_ok(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w, k, y)))

def capped_ok(+unit: Nat, f: G.Fill, +k: Orb, y: Yes(ok_fill(f, k))) -> Yes(ok_fill(G.capped(unit, f), k)):
  match f:
    case G.Fill{level, count, w}:
      y

def fill_ok(f: G.Feed, +parts: +List<G.Part>, +t: B.Tick, +level: Nat, +w: G.Work, +k: Orb, +y: Fit(w, k)) -> Yes(ok_fill(G.fill(f, parts, t, level, w), k)):
  match f:
    case G.Feed{+entry, +dir, +back, +item, +rate}:
      +f0 = {G.Fill{Nat.add(Rate.num(rate), level), 0n, w} : G.Fill}
      capped_ok(Rate.den(rate), G.fill.go(6n, parts, t, entry, dir, back, Rate.den(rate), item, f0), k, fill_go_ok(6n, parts, t, entry, dir, back, Rate.den(rate), item, f0, k, y))

def absorb_ok(f: G.Fill, acc: G.Pour, +k: Orb, y: Yes(ok_fill(f, k))) -> Fit(G.work_of(G.absorb(f, acc)), k):
  match f acc:
    case G.Fill{level, count, w} G.Pour{levels, old}:
      y

def pour_ok(fs: +List<G.Feed>, +parts: +List<G.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: G.Pour, +k: Orb, +y: Fit(G.work_of(acc), k)) -> Fit(G.work_of(G.pour(fs, parts, t, levels, acc)), k):
  match fs:
    case Nil{}:
      y
    case Con{+f, +r}:
      +z = {G.fill(f, parts, t, P.head0(levels), G.work_of(acc)) : G.Fill}
      pour_ok(r, parts, t, P.tail0(levels), G.absorb(z, acc), k, absorb_ok(z, acc, k, fill_ok(f, parts, t, P.head0(levels), G.work_of(acc), k, y)))

def ran_ok(+parts: +List<G.Part>, +t: B.Tick, p: G.Pour, +k: Orb, +ck: Yes(clock(k)), +tm: Yes(all_timed(parts, k)), +y: Fit(G.work_of(p), k)) -> Fit(G.work_of(G.ran(parts, t, p)), k):
  match p:
    case G.Pour{levels, +w}:
      run_ok(Nat.mul(4n, List.length(&2, G.Part, parts)), parts, t, w, k, ck, tm, y)

def state_cells(s: G.State) -> +List<G.Cell>:
  match s:
    case G.State{cells, order, levels, clock, warm, fault}:
      cells

def after_state(r: G.After) -> G.State:
  match r:
    case G.After{s, sold}:
      s

def close_ok(p: G.Pour, +clock: Nat, +fault: Bool, +k: Orb, y: Fit(G.work_of(p), k)) -> Yes(clean(state_cells(after_state(G.close(p, clock, fault))), k)):
  match p:
    case G.Pour{levels, G.Work{cells, done, todo, sold, wrong, lost}}:
      y

def parts_of(m: G.Plant) -> +List<G.Part>:
  match m:
    case G.Plant{parts, feeds, gauge}:
      parts

def tick_ok(m: G.Plant, s: G.State, +k: Orb, +ck: Yes(clock(k)), +tm: Yes(all_timed(parts_of(m), k)), +y: Yes(clean(state_cells(s), k))) -> Yes(clean(state_cells(after_state(G.tick(m, s))), k)):
  match m s:
    case G.Plant{+parts, +feeds, gauge} G.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +t = {B.tick_of(B.later(clock), warm) : B.Tick}
      +p0 = {G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}} : G.Pour}
      close_ok(G.ran(parts, t, G.pour(feeds, parts, t, levels, p0)), B.later(clock), fault, k, ran_ok(parts, t, G.pour(feeds, parts, t, levels, p0), k, ck, tm, pour_ok(feeds, parts, t, levels, p0, k, y)))

def after_ok(+m: G.Plant, r: G.After, +k: Orb, y: Yes(clean(state_cells(after_state(r)), k))) -> Yes(clean(state_cells(L.live_state(G.after(m, r))), k)):
  match r:
    case G.After{s, sold}:
      y

# A tick keeps every cell in order, whatever the inlets bring (h).
law step_fine:
  for m: G.Plant
  for h: S.Haul
  for +s: G.State
  for +k: Orb
  for +ck: Yes(clock(k))
  for +tm: Yes(all_timed(parts_of(m), k))
  for +y: Yes(clean(state_cells(s), k))
  Yes(clean(state_cells(L.after(m, h, s)), k))

def step_fine(m, h, s, k, ck, tm, y):
  match m h:
    case G.Plant{+parts, +feeds, +gauge} S.Haul{+bs}:
      +m2 = {G.Plant{parts, L.loaded(feeds, bs), gauge} : G.Plant}
      after_ok(m2, G.tick(m2, s), k, tick_ok(m2, s, k, ck, tm, y))
