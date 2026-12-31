import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorRoom.bend as R
import ./FloorTouch.bend as T
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./AnySupply.bend as S

# A machine that no carrying block hands to or takes from never works, for any
# recipe (GenBlocks). k: the machine's place in the plant. g: the item that all
# machines of the print make, which this one doesn't need.
#
# good: no unloader has the machine at k among its partners, and the machine at k
# lacks something for a craft and hasn't begun one. `step_good` proves that a tick
# keeps this true if no part but a machine has k among the blocks it hands to
# (`lone`): whatever another machine offers it is the product, which it refuses.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- Parts that leave the machine at k alone ----

def off(+k: Nat, m: Maybe<&2, Nat>) -> Bool:
  Bool.not(B.is_place(m, k))

def off_ways(ws: +List<B.Way>, +k: Nat) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{B.Way{to, dir}, r}:
      Bool.and(off(k, Some{to}), off_ways(r, k))

def off_four(f: B.Four, +k: Nat) -> Bool:
  match f:
    case B.Four{e, n, w, s}:
      Bool.and(Bool.and(off(k, e), off(k, n)), Bool.and(off(k, w), off(k, s)))

def off_link(to: Maybe<&2, B.Way>, near: +List<B.Way>, +k: Nat) -> Bool:
  match to:
    case None{}:
      off_ways(near, k)
    case Some{B.Way{j, dir}}:
      off(k, Some{j})

def avoids(p: G.Part, +k: Nat) -> Bool:
  match p:
    case G.Track{speed, armored, rot, front, aligned}:
      off(k, front)
    case G.Hub{near}:
      off_ways(near, k)
    case G.Cross{near}:
      off_four(near, k)
    case G.Gate{kind, item, near}:
      off_four(near, k)
    case G.Span{phase, powered, to, open, near}:
      off_link(to, near, k)
    case G.Stack{dock, front, near}:
      Bool.and(off(k, front), off_ways(near, k))
    case o:
      True{}

def lone(ps: +List<G.Part>, +k: Nat) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, r}:
      Bool.and(avoids(p, k), lone(r, k))

def avoids_at(p: Maybe<&2, G.Part>, +k: Nat) -> Bool:
  match p:
    case None{}:
      True{}
    case Some{q}:
      avoids(q, k)

def off_feeds(fs: +List<G.Feed>, +k: Nat) -> Bool:
  match fs:
    case Nil{}:
      True{}
    case Con{G.Feed{entry, dir, back, item, rate}, r}:
      Bool.and(off(k, entry), off_feeds(r, k))

# ---- Cells ----

def off_partners(ps: +List<B.Partner>, +k: Nat) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{B.Partner{to, dir, used}, r}:
      Bool.and(off(k, Some{to}), off_partners(r, k))

def fine(c: G.Cell, +k: Nat, +g: Nat) -> Bool:
  match c:
    case G.Craft{m, held, p, turn}:
      Nat.is_eq(G.makes_of(m), g)
    case G.Lift{timer, last, ps}:
      off_partners(ps, k)
    case o:
      True{}

def all_fine(cs: +List<G.Cell>, +k: Nat, +g: Nat) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{c, r}:
      Bool.and(fine(c, k, g), all_fine(r, k, g))

# The craft hasn't begun, and a full step from there would show.
def unmoved(m: G.Maker, p: U32) -> Bool:
  match m:
    case +m:
      Bool.and(U32.is_eq(p, 0), Bool.not(U32.is_eq(0, L.paced(G.gain_of(m), G.whole_of(m), 0))))

def waits(c: G.Cell, +g: Nat) -> Bool:
  match c:
    case G.Craft{+m, held, p, turn}:
      Bool.and(Bool.and(Bool.not(G.needed(G.nth0(G.needs_of(m), g))), Bool.not(G.affords(held, G.needs_of(m)))), unmoved(m, p))
    case o:
      False{}

def waits_at(c: Maybe<&2, G.Cell>, +g: Nat) -> Bool:
  match c:
    case None{}:
      False{}
    case Some{d}:
      waits(d, g)

def good(+cs: +List<G.Cell>, +k: Nat, +g: Nat) -> Bool:
  Bool.and(all_fine(cs, k, g), waits_at(List.get(&2, G.Cell, cs, k), g))

def Fit(+w: G.Work, +k: Nat, +g: Nat) -> Data:
  Yes(good(G.cells_of(w), k, g))

# A cell that may stand at place i.
def own(+i: Maybe<&2, Nat>, c: G.Cell, +k: Nat, +g: Nat) -> Bool:
  Bool.or(off(k, i), waits(c, g))

def fits(+i: Maybe<&2, Nat>, +c: G.Cell, +k: Nat, +g: Nat) -> Bool:
  Bool.and(fine(c, k, g), own(i, c, k, g))

def fits_at(+i: Maybe<&2, Nat>, c: Maybe<&2, G.Cell>, +k: Nat, +g: Nat) -> Bool:
  match c:
    case None{}:
      True{}
    case Some{+d}:
      fits(i, d, k, g)

# ---- Small facts ----

def off_eq(+i: Nat, +k: Nat, +y: Yes(Nat.is_eq(i, k))) -> {k == i : Nat}:
  Equal.sym(Nat, i, k, A.eq_of_is_eq(i, k, y))

def lone_at(ps: +List<G.Part>, i: Nat, +k: Nat, +y: Yes(lone(ps, k))) -> Yes(avoids_at(List.get(&2, G.Part, ps, i), k)):
  match ps i:
    case Nil{} i:
      {==}
    case Con{p, +r} 0n:
      R.and_l(avoids(p, k), lone(r, k), y)
    case Con{+p, +r} 1n+j:
      lone_at(r, j, k, R.and_r(avoids(p, k), lone(r, k), y))

def lone_part(+ps: +List<G.Part>, i: Maybe<&2, Nat>, +k: Nat, +y: Yes(lone(ps, k))) -> Yes(avoids_at(G.part_at(ps, i), k)):
  match i:
    case None{}:
      {==}
    case Some{j}:
      lone_at(ps, j, k, y)

def fine_get(cs: +List<G.Cell>, i: Nat, +j: Nat, +k: Nat, +g: Nat, +y: Yes(all_fine(cs, k, g)), h: Yes(Bool.or(off(k, Some{j}), waits_at(List.get(&2, G.Cell, cs, i), g)))) ->
    Yes(fits_at(Some{j}, List.get(&2, G.Cell, cs, i), k, g)):
  match cs i:
    case Nil{} i:
      {==}
    case Con{+c, +r} 0n:
      R.and_i(fine(c, k, g), own(Some{j}, c, k, g), R.and_l(fine(c, k, g), all_fine(r, k, g), y), h)
    case Con{+c, +r} 1n+p:
      fine_get(r, p, j, k, g, R.and_r(fine(c, k, g), all_fine(r, k, g), y), h)

def at_own(b: Bool, +j: Nat, +k: Nat, +g: Nat, +cs: +List<G.Cell>, e: {Nat.is_eq(j, k) == b : Bool}, y: Yes(waits_at(List.get(&2, G.Cell, cs, k), g))) ->
    Yes(Bool.or(Bool.not(b), waits_at(List.get(&2, G.Cell, cs, j), g))):
  match b:
    case True{}:
      %off_eq(j, k, e) : Yes(waits_at(List.get(&2, G.Cell, cs, _), g))
      y
    case False{}:
      {==}

def seen_at(+cs: +List<G.Cell>, +j: Nat, +k: Nat, +g: Nat, +y: Yes(good(cs, k, g))) -> Yes(fits_at(Some{j}, List.get(&2, G.Cell, cs, j), k, g)):
  +a = {all_fine(cs, k, g) : Bool}
  +b = {waits_at(List.get(&2, G.Cell, cs, k), g) : Bool}
  fine_get(cs, j, j, k, g, R.and_l(a, b, y), at_own(Nat.is_eq(j, k), j, k, g, cs, {==}, R.and_r(a, b, y)))

# What stands at i in a good state.
def seen(+cs: +List<G.Cell>, i: Maybe<&2, Nat>, +k: Nat, +g: Nat, +y: Yes(good(cs, k, g))) -> Yes(fits_at(i, G.cell_at(cs, i), k, g)):
  match i:
    case None{}:
      {==}
    case Some{+j}:
      seen_at(cs, j, k, g, y)

def fine_set(cs: +List<G.Cell>, i: Nat, +c: G.Cell, +k: Nat, +g: Nat, +y: Yes(all_fine(cs, k, g)), +f: Yes(fine(c, k, g))) -> Yes(all_fine(List.set(&2, G.Cell, cs, i, c), k, g)):
  match cs i:
    case Nil{} i:
      {==}
    case Con{+d, +r} 0n:
      R.and_i(fine(c, k, g), all_fine(r, k, g), f, R.and_r(fine(d, k, g), all_fine(r, k, g), y))
    case Con{+d, +r} 1n+p:
      R.and_i(fine(d, k, g), all_fine(List.set(&2, G.Cell, r, p, c), k, g), R.and_l(fine(d, k, g), all_fine(r, k, g), y), fine_set(r, p, c, k, g, R.and_r(fine(d, k, g), all_fine(r, k, g), y), f))

def waits_set(cs: +List<G.Cell>, i: Nat, k: Nat, +c: G.Cell, +g: Nat, y: Yes(waits_at(List.get(&2, G.Cell, cs, k), g)), +o: Yes(Bool.or(Bool.not(Nat.is_eq(i, k)), waits(c, g)))) ->
    Yes(waits_at(List.get(&2, G.Cell, List.set(&2, G.Cell, cs, i, c), k), g)):
  match cs i k:
    case Nil{} i k:
      y
    case Con{+d, +r} 0n 0n:
      o
    case Con{+d, +r} 0n 1n+q:
      y
    case Con{+d, +r} 1n+p 0n:
      y
    case Con{+d, +r} 1n+p 1n+q:
      waits_set(r, p, q, c, g, y, o)

def good_set(+cs: +List<G.Cell>, +i: Nat, +c: G.Cell, +k: Nat, +g: Nat, +y: Yes(good(cs, k, g)), +f: Yes(fits(Some{i}, c, k, g))) -> Yes(good(List.set(&2, G.Cell, cs, i, c), k, g)):
  +a = {all_fine(cs, k, g) : Bool}
  +b = {waits_at(List.get(&2, G.Cell, cs, k), g) : Bool}
  +u = {fine(c, k, g) : Bool}
  +v = {own(Some{i}, c, k, g) : Bool}
  R.and_i(all_fine(List.set(&2, G.Cell, cs, i, c), k, g), waits_at(List.get(&2, G.Cell, List.set(&2, G.Cell, cs, i, c), k), g),
    fine_set(cs, i, c, k, g, R.and_l(a, b, y), R.and_l(u, v, f)), waits_set(cs, i, k, c, g, R.and_r(a, b, y), R.and_r(u, v, f)))

# ---- One block's cell changes ----

def lose_good(w: G.Work, +k: Nat, +g: Nat, y: Fit(w, k, g)) -> Fit(G.lose(w), k, g):
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      y

def put_good(+i: Nat, +c: G.Cell, +woke: Bool, w: G.Work, +k: Nat, +g: Nat, +y: Fit(w, k, g), +f: Yes(fits(Some{i}, c, k, g))) -> Fit(G.put(i, c, woke, w), k, g):
  match w:
    case G.Work{+cells, done, todo, sold, wrong, lost}:
      good_set(cells, i, c, k, g, y, f)

def stored_good(got: Maybe<&2, G.Cell>, +woke: Bool, me: Maybe<&2, Nat>, +w: G.Work, +k: Nat, +g: Nat, +y: Fit(w, k, g), +f: Yes(fits_at(me, got, k, g))) -> Fit(G.stored(got, woke, me, w), k, g):
  match got me:
    case None{} me:
      lose_good(w, k, g, y)
    case Some{c} None{}:
      lose_good(w, k, g, y)
    case Some{+c} Some{+i}:
      put_good(i, c, woke, w, k, g, y, f)

def ship_good(goal: Bool, w: G.Work, +k: Nat, +g: Nat, y: Fit(w, k, g)) -> Fit(G.ship(goal, w), k, g):
  match goal w:
    case True{} G.Work{cells, done, todo, sold, wrong, lost}:
      y
    case False{} G.Work{cells, done, todo, sold, wrong, lost}:
      y

# ---- Taking an item in ----

# Something may be handed to block `me`: it isn't k, or what comes is the product.
def safe(+me: Maybe<&2, Nat>, +item: Nat, +k: Nat, +g: Nat) -> Bool:
  Bool.or(off(k, me), Nat.is_eq(item, g))

# A cell that is no machine stands elsewhere.
def elsewhere(-b: Bool, a: Bool, y: Yes(Bool.or(a, False{}))) -> Yes(Bool.or(a, b)):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(b), A.false_true(y))

def only_off(a: Bool, y: Yes(Bool.or(a, False{}))) -> Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      y

def guard_fits(ok: Bool, +me: Maybe<&2, Nat>, +c: G.Cell, +k: Nat, +g: Nat, f: Yes(ok) -> Yes(fits(me, c, k, g))) -> Yes(fits_at(me, G.guard(ok, c), k, g)):
  match ok:
    case True{}:
      f({==})
    case False{}:
      {==}

def belt_fits(l: Maybe<&2, G.Load>, +low: U32, +me: Maybe<&2, Nat>, +k: Nat, +g: Nat, o: Yes(off(k, me))) -> Yes(fits_at(me, G.belted(l, low), k, g)):
  match l:
    case None{}:
      {==}
    case Some{v}:
      T.or_l(off(k, me), False{}, o)

def belt_in_fits(free: Bool, +load: G.Load, +item: Nat, +y: U32, +low: U32, +me: Maybe<&2, Nat>, +k: Nat, +g: Nat, o: Yes(off(k, me))) -> Yes(fits_at(me, G.belt_in(free, load, item, y, low), k, g)):
  match free:
    case False{}:
      {==}
    case True{}:
      belt_fits(G.push(load, item, y), low, me, k, g, o)

def belt_take_fits(e: M.Exit, +armored: Bool, +belt: Bool, +load: G.Load, +item: Nat, +low: U32, +me: Maybe<&2, Nat>, +k: Nat, +g: Nat, o: Yes(off(k, me))) ->
    Yes(fits_at(me, G.belt_take(e, armored, belt, load, item, low), k, g)):
  match e:
    case M.Into{i, +side}:
      belt_in_fits(Bool.and(M.open(low, side), Bool.or(Bool.not(armored), Bool.or(belt, Bool.not(side)))), load, item, M.entry(side), low, me, k, g, o)
    case M.Wall{}:
      {==}
    case M.Sink{}:
      {==}

def hub_take_fits(held: Maybe<&2, Nat>, +f: B.From, +item: Nat, +turns: +List<Nat>, +me: Maybe<&2, Nat>, +k: Nat, +g: Nat, o: Yes(off(k, me))) -> Yes(fits_at(me, G.hub_take(held, f, item, turns), k, g)):
  match held:
    case None{}:
      T.or_l(off(k, me), False{}, o)
    case Some{i}:
      {==}

def cross_take_fits(+near: B.Four, +seen: Bool, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, dir: Game.Rot, +item: Nat, +tock: Bool, +me: Maybe<&2, Nat>, +k: Nat, +g: Nat,
    +o: Yes(off(k, me))) -> Yes(fits_at(me, G.cross_take(near, seen, e, n, w, s, dir, item, tock), k, g)):
  match dir:
    case Game.East{}:
      guard_fits(G.lane_ok(e, B.pick4(near, Game.East{})), me, G.Lanes{seen, G.add(e, item, B.fresh_age(seen, tock)), n, w, s}, k, g, y => T.or_l(off(k, me), False{}, o))
    case Game.North{}:
      guard_fits(G.lane_ok(n, B.pick4(near, Game.North{})), me, G.Lanes{seen, e, G.add(n, item, B.fresh_age(seen, tock)), w, s}, k, g, y => T.or_l(off(k, me), False{}, o))
    case Game.West{}:
      guard_fits(G.lane_ok(w, B.pick4(near, Game.West{})), me, G.Lanes{seen, e, n, G.add(w, item, B.fresh_age(seen, tock)), s}, k, g, y => T.or_l(off(k, me), False{}, o))
    case Game.South{}:
      guard_fits(G.lane_ok(s, B.pick4(near, Game.South{})), me, G.Lanes{seen, e, n, w, G.add(s, item, B.fresh_age(seen, tock))}, k, g, y => T.or_l(off(k, me), False{}, o))

def tray_fits(ok: Bool, +item: Nat, +count: Nat, +cool: Nat, +warm: Nat, +turn: Nat, +me: Maybe<&2, Nat>, +k: Nat, +g: Nat, o: Yes(off(k, me))) -> Yes(fits_at(me, G.tray_in(ok, item, count, cool, warm, turn), k, g)):
  match ok:
    case True{}:
      T.or_l(off(k, me), False{}, o)
    case False{}:
      {==}

# The machine at k refuses the product; elsewhere an item more does no harm.
def more_own(a: Bool, +b: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +item: Nat, +g: Nat, +h: Yes(Bool.or(a, waits(G.Craft{m, held, p, turn}, g))), s: Yes(Bool.or(a, Nat.is_eq(item, g))),
    n: Yes(Bool.and(G.needed(G.nth0(G.needs_of(m), item)), b))) -> Yes(Bool.or(a, waits(G.Craft{m, G.more_at(held, item), p, turn}, g))):
  match a:
    case True{}:
      {==}
    case False{}:
      +x = {G.needed(G.nth0(G.needs_of(m), g)) : Bool}
      +y = {Bool.not(G.affords(held, G.needs_of(m))) : Bool}
      Empty.absurd(Yes(waits(G.Craft{m, G.more_at(held, item), p, turn}, g)),
        R.not_both(x, (%A.eq_of_is_eq(item, g, s) : Yes(G.needed(G.nth0(G.needs_of(m), _))) R.and_l(G.needed(G.nth0(G.needs_of(m), item)), b, n)),
          R.and_l(Bool.not(x), y, R.and_l(Bool.and(Bool.not(x), y), unmoved(m, p), h))))

def take_fits(part: Maybe<&2, G.Part>, cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool, +me: Maybe<&2, Nat>, +k: Nat, +g: Nat, +h: Yes(fits_at(me, cell, k, g)), +s: Yes(safe(me, item, k, g))) ->
    Yes(fits_at(me, G.take(part, cell, dir, f, item, tock), k, g)):
  match part:
    case Some{G.Track{speed, +armored, +rot, front, aligned}}:
      match cell:
        case Some{G.Belt{+load, +low, nap}}:
          belt_take_fits(M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low, me, k, g, only_off(off(k, me), h))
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
        case Some{G.Craft{+m, +held, +progress, +turn}}:
          +a = {fine(G.Craft{m, held, progress, turn}, k, g) : Bool}
          +b = {own(me, G.Craft{m, held, progress, turn}, k, g) : Bool}
          +c = {G.Craft{m, G.more_at(held, item), progress, turn} : G.Cell}
          guard_fits(Bool.and(G.needed(G.nth0(G.needs_of(m), item)), Nat.is_lt(G.nth0(held, item), G.cap_of(m))), me, c, k, g,
            n => R.and_i(fine(c, k, g), own(me, c, k, g), R.and_l(a, b, h),
              more_own(off(k, me), Nat.is_lt(G.nth0(held, item), G.cap_of(m)), m, held, progress, turn, item, g, R.and_r(a, b, h), s, n)))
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
          hub_take_fits(held, f, item, turns, me, k, g, only_off(off(k, me), h))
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
          cross_take_fits(near, sn, e, n, w, s2, dir, item, tock, me, k, g, only_off(off(k, me), h))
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
          guard_fits(Bool.and(Nat.is_lt(G.sum(held), 10n), Bool.or(B.link_of(f), B.not_ahead(to, dir))), me, G.Stock{G.more_at(held, item), tk, turn, buffer, count, had}, k, g, y => h)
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
          tray_fits(Bool.and(B.loads(dock), Bool.and(Nat.is_eq(warm, 0n), Bool.and(Bool.or(Nat.is_eq(count, 0n), G.is_item(last, item)), Bool.and(Nat.is_lt(count, 10n), Bool.not(B.is_place(front, B.index_of(f))))))),
            item, count, cool, warm, turn, me, k, g, only_off(off(k, me), h))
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

def off_pick(near: B.Four, d: Game.Rot, +k: Nat, +y: Yes(off_four(near, k))) -> Yes(off(k, B.pick4(near, d))):
  match near d:
    case B.Four{+e, +n, +w, +s} Game.East{}:
      R.and_l(off(k, e), off(k, n), R.and_l(Bool.and(off(k, e), off(k, n)), Bool.and(off(k, w), off(k, s)), y))
    case B.Four{+e, +n, +w, +s} Game.North{}:
      R.and_r(off(k, e), off(k, n), R.and_l(Bool.and(off(k, e), off(k, n)), Bool.and(off(k, w), off(k, s)), y))
    case B.Four{+e, +n, +w, +s} Game.West{}:
      R.and_l(off(k, w), off(k, s), R.and_r(Bool.and(off(k, e), off(k, n)), Bool.and(off(k, w), off(k, s)), y))
    case B.Four{+e, +n, +w, +s} Game.South{}:
      R.and_r(off(k, w), off(k, s), R.and_r(Bool.and(off(k, e), off(k, n)), Bool.and(off(k, w), off(k, s)), y))

def off_target(+near: B.Four, p: B.Pick, +k: Nat, +y: Yes(off_four(near, k))) -> Yes(off(k, B.target(near, p))):
  match p:
    case B.Stay{}:
      {==}
    case B.Go{turn, flip}:
      off_pick(near, turn, k, y)

def toggle_fits(f: B.Sides, d: Game.Rot, +me: Maybe<&2, Nat>, +k: Nat, +g: Nat, o: Yes(off(k, me))) -> Yes(fits(me, G.toggle(f, d), k, g)):
  match f:
    case B.Sides{e, n, w, s}:
      match d:
        case Game.East{}:
          T.or_l(off(k, me), False{}, o)
        case Game.North{}:
          T.or_l(off(k, me), False{}, o)
        case Game.West{}:
          T.or_l(off(k, me), False{}, o)
        case Game.South{}:
          T.or_l(off(k, me), False{}, o)

def flip_good(+me: Maybe<&2, Nat>, p: B.Pick, +f: B.Sides, +w: G.Work, +k: Nat, +g: Nat, +o: Yes(off(k, me)), +y: Fit(w, k, g)) -> Fit(G.flip(me, p, f, w), k, g):
  match p:
    case B.Go{turn, Some{+d}}:
      stored_good(Some{G.toggle(f, d)}, False{}, me, w, k, g, y, toggle_fits(f, d, me, k, g, o))
    case B.Go{turn, None{}}:
      y
    case B.Stay{}:
      y

def safe_off(+me: Maybe<&2, Nat>, +item: Nat, +k: Nat, +g: Nat, o: Yes(off(k, me))) -> Yes(safe(me, item, k, g)):
  T.or_l(off(k, me), Nat.is_eq(item, g), o)

def hand_good(fuel: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, part: Maybe<&2, G.Part>, +cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Nat, +g: Nat,
    +lo: Yes(lone(parts, k)), +a: Yes(avoids_at(part, k)), +h: Yes(fits_at(me, cell, k, g)), +s: Yes(safe(me, item, k, g)), +y: Fit(w, k, g)) -> Fit(G.hand(fuel, parts, t, me, part, cell, dir, f, item, w), k, g):
  match fuel:
    case 0n:
      lose_good(w, k, g, y)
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
              +z = {flip_good(me, pick, B.Sides{e, n, w2, s2}, w, k, g, only_off(off(k, me), h), y) : Fit(v, k, g)}
              hand_good(p, parts, t, to, G.part_at(parts, to), G.cell_at(G.cells_of(v), to), B.heading(pick, dir), on, item, v, k, g, lo,
                lone_part(parts, to, k, lo), seen(G.cells_of(v), to, k, g, z), safe_off(to, item, k, g, off_target(near, pick, k, a)), z)
            case None{}:
              lose_good(w, k, g, y)
            case Some{G.Belt{+load, +low, +nap}}:
              lose_good(w, k, g, y)
            case Some{G.Craft{+mk, +hd, +pg, +tn}}:
              lose_good(w, k, g, y)
            case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
              lose_good(w, k, g, y)
            case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
              lose_good(w, k, g, y)
            case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
              lose_good(w, k, g, y)
            case Some{G.Lift{+tm, +ls, +pp}}:
              lose_good(w, k, g, y)
            case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
              lose_good(w, k, g, y)
            case Some{G.Still{}}:
              lose_good(w, k, g, y)
        case Some{G.Sink{goal}}:
          ship_good(Nat.is_eq(item, goal), w, k, g, y)
        case None{}:
          stored_good(G.take(None{}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, g, y, take_fits(None{}, cell, dir, f, item, B.tock_of(t), me, k, g, h, s))
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          stored_good(G.take(Some{G.Track{sp, ar, ro, fr, al}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, g, y, take_fits(Some{G.Track{sp, ar, ro, fr, al}}, cell, dir, f, item, B.tock_of(t), me, k, g, h, s))
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          stored_good(G.take(Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, g, y, take_fits(Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, B.tock_of(t), me, k, g, h, s))
        case Some{G.Hub{+nr}}:
          stored_good(G.take(Some{G.Hub{nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, g, y, take_fits(Some{G.Hub{nr}}, cell, dir, f, item, B.tock_of(t), me, k, g, h, s))
        case Some{G.Cross{+nr}}:
          stored_good(G.take(Some{G.Cross{nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, g, y, take_fits(Some{G.Cross{nr}}, cell, dir, f, item, B.tock_of(t), me, k, g, h, s))
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          stored_good(G.take(Some{G.Span{ph, pw, tt, op, nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, g, y, take_fits(Some{G.Span{ph, pw, tt, op, nr}}, cell, dir, f, item, B.tock_of(t), me, k, g, h, s))
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          stored_good(G.take(Some{G.Lifter{it, ks, gr, un, fu}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, g, y, take_fits(Some{G.Lifter{it, ks, gr, un, fu}}, cell, dir, f, item, B.tock_of(t), me, k, g, h, s))
        case Some{G.Stack{+dk, +fr, +nr}}:
          stored_good(G.take(Some{G.Stack{dk, fr, nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, g, y, take_fits(Some{G.Stack{dk, fr, nr}}, cell, dir, f, item, B.tock_of(t), me, k, g, h, s))
        case Some{G.Fixed{}}:
          stored_good(G.take(Some{G.Fixed{}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, g, y, take_fits(Some{G.Fixed{}}, cell, dir, f, item, B.tock_of(t), me, k, g, h, s))

# ---- What an update gives back ----

def ok_work(w: Maybe<&2, G.Work>, +k: Nat, +g: Nat) -> Bool:
  match w:
    case None{}:
      True{}
    case Some{v}:
      good(G.cells_of(v), k, g)

def ok_sent(x: Maybe<&2, G.Sent>, +k: Nat, +g: Nat) -> Bool:
  match x:
    case None{}:
      True{}
    case Some{G.Sent{turn, item, v}}:
      good(G.cells_of(v), k, g)

def ok_passed(x: G.Passed, +k: Nat, +g: Nat) -> Bool:
  match x:
    case G.Passed{rest, v}:
      good(G.cells_of(v), k, g)

def ok_found(x: Maybe<&2, G.Found>, +k: Nat, +g: Nat) -> Bool:
  match x:
    case None{}:
      True{}
    case Some{G.Found{n, to, dir, item}}:
      safe(Some{to}, item, k, g)

# r: what the update of block i gives.
def ok(r: G.Moved, +i: Nat, +k: Nat, +g: Nat) -> Bool:
  match r:
    case G.Moved{c, v}:
      Bool.and(good(G.cells_of(v), k, g), fits(Some{i}, c, k, g))

def moved(+c: G.Cell, +v: G.Work, +i: Nat, +k: Nat, +g: Nat, y: Fit(v, k, g), f: Yes(fits(Some{i}, c, k, g))) -> Yes(ok(G.Moved{c, v}, i, k, g)):
  R.and_i(good(G.cells_of(v), k, g), fits(Some{i}, c, k, g), y, f)

# A block other than k gets a cell that is neither a machine nor an unloader.
def plain(+i: Nat, +k: Nat, o: Yes(off(k, Some{i}))) -> Yes(Bool.or(off(k, Some{i}), False{})):
  T.or_l(off(k, Some{i}), False{}, o)

def sent_good(yes: Bool, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +s: Yes(safe(to, item, k, g)), +y: Fit(w, k, g)) ->
    Yes(ok_work(G.sent(yes, parts, t, to, dir, f, item, w), k, g)):
  match yes:
    case True{}:
      hand_good(3n, parts, t, to, G.part_at(parts, to), G.cell_at(G.cells_of(w), to), dir, f, item, w, k, g, lo, lone_part(parts, to, k, lo), seen(G.cells_of(w), to, k, g, y), s, y)
    case False{}:
      {==}

def give_good(+parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +s: Yes(safe(to, item, k, g)), +y: Fit(w, k, g)) ->
    Yes(ok_work(G.give(parts, t, to, dir, f, item, w), k, g)):
  sent_good(G.accepts(3n, parts, G.cells_of(w), to, G.part_at(parts, to), G.cell_at(G.cells_of(w), to), dir, f, item), parts, t, to, dir, f, item, w, k, g, lo, s, y)

# ---- Belts ----

def ahead(ln: B.Lane) -> Maybe<&2, Nat>:
  match ln:
    case B.Lane{me, front, rot}:
      front

def exits_good(end: Bool, +parts: +List<G.Part>, +t: B.Tick, ln: B.Lane, +item: Nat, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, ahead(ln))), +y: Fit(w, k, g)) ->
    Yes(ok_work(G.exits(end, parts, t, ln, item, w), k, g)):
  match end:
    case True{}:
      match ln:
        case B.Lane{+me, +front, +rot}:
          give_good(parts, t, front, rot, B.From{me, True{}, False{}, False{}, False{}, False{}}, item, w, k, g, lo, safe_off(front, item, k, g, o), y)
    case False{}:
      {==}

def leave_good(+p: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +item: Nat, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, ahead(ln))), +y: Fit(w, k, g)) ->
    Yes(ok_work(G.leave(p, parts, t, ln, item, w), k, g)):
  exits_good(U32.is_le(M.one(), p), parts, t, ln, item, w, k, g, lo, o, y)

def one_good(gone: Maybe<&2, G.Work>, +a: Nat, +p: U32, +w: G.Work, +i: Nat, +k: Nat, +g: Nat, +n: Yes(off(k, Some{i})), +y: Fit(w, k, g), z: Yes(ok_work(gone, k, g))) -> Yes(ok(G.one.go(gone, a, p, w), i, k, g)):
  match gone:
    case Some{+v}:
      moved(G.Belt{G.Empty{}, M.one(), 0n}, v, i, k, g, z, plain(i, k, n))
    case None{}:
      moved(G.Belt{G.One{a, p}, p, 0n}, w, i, k, g, y, plain(i, k, n))

def move1_good(+a: Nat, +p: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Nat, +g: Nat, +n: Yes(off(k, Some{i})), +lo: Yes(lone(parts, k)), +o: Yes(off(k, ahead(ln))), +y: Fit(w, k, g)) ->
    Yes(ok(G.move1(a, p, parts, t, ln, w), i, k, g)):
  one_good(G.leave(p, parts, t, ln, a, w), a, p, w, i, k, g, n, y, leave_good(p, parts, t, ln, a, w, k, g, lo, o, y))

def two_good(gone: Maybe<&2, G.Work>, +a: Nat, +p: U32, +b: Nat, +q: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Nat, +g: Nat, +n: Yes(off(k, Some{i})), +lo: Yes(lone(parts, k)),
    +o: Yes(off(k, ahead(ln))), +y: Fit(w, k, g), +z: Yes(ok_work(gone, k, g))) -> Yes(ok(G.two.go(gone, a, p, b, q, speed, lim, parts, t, ln, w), i, k, g)):
  match gone:
    case Some{+v}:
      move1_good(b, M.lead(q, speed, lim), parts, t, ln, v, i, k, g, n, lo, o, z)
    case None{}:
      moved(G.Belt{G.Two{a, p, b, M.follow(q, p, speed, lim)}, M.lower(p, M.follow(q, p, speed, lim)), 0n}, w, i, k, g, y, plain(i, k, n))

def move2_good(+a: Nat, +p: U32, +b: Nat, +q: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Nat, +g: Nat, +n: Yes(off(k, Some{i})), +lo: Yes(lone(parts, k)),
    +o: Yes(off(k, ahead(ln))), +y: Fit(w, k, g)) -> Yes(ok(G.move2(a, p, b, q, speed, lim, parts, t, ln, w), i, k, g)):
  two_good(G.leave(p, parts, t, ln, a, w), a, p, b, q, speed, lim, parts, t, ln, w, i, k, g, n, lo, o, y, leave_good(p, parts, t, ln, a, w, k, g, lo, o, y))

def three_good(gone: Maybe<&2, G.Work>, +a: Nat, +p: U32, +b: Nat, +q: U32, +c: Nat, +r: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Nat, +g: Nat, +n: Yes(off(k, Some{i})), +lo: Yes(lone(parts, k)),
    +o: Yes(off(k, ahead(ln))), +y: Fit(w, k, g), +z: Yes(ok_work(gone, k, g))) -> Yes(ok(G.three.go(gone, a, p, b, q, c, r, speed, lim, parts, t, ln, w), i, k, g)):
  match gone:
    case Some{+v}:
      move2_good(b, M.lead(q, speed, lim), c, r, speed, lim, parts, t, ln, v, i, k, g, n, lo, o, z)
    case None{}:
      +q1 = {M.follow(q, p, speed, lim) : U32}
      +r1 = {M.follow(r, q1, speed, lim) : U32}
      moved(G.Belt{G.Three{a, p, b, q1, c, r1}, M.lower(M.lower(p, q1), r1), 0n}, w, i, k, g, y, plain(i, k, n))

def move3_good(+a: Nat, +p: U32, +b: Nat, +q: U32, +c: Nat, +r: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Nat, +g: Nat, +n: Yes(off(k, Some{i})), +lo: Yes(lone(parts, k)),
    +o: Yes(off(k, ahead(ln))), +y: Fit(w, k, g)) -> Yes(ok(G.move3(a, p, b, q, c, r, speed, lim, parts, t, ln, w), i, k, g)):
  three_good(G.leave(p, parts, t, ln, a, w), a, p, b, q, c, r, speed, lim, parts, t, ln, w, i, k, g, n, lo, o, y, leave_good(p, parts, t, ln, a, w, k, g, lo, o, y))

def roll_good(load: G.Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Nat, +g: Nat, +n: Yes(off(k, Some{i})), +lo: Yes(lone(parts, k)),
    +o: Yes(off(k, ahead(ln))), +y: Fit(w, k, g)) -> Yes(ok(G.roll(load, nap, speed, lim, parts, t, ln, w), i, k, g)):
  match load:
    case G.Empty{}:
      moved(G.Belt{G.Empty{}, M.one(), M.doze(Nat.is_lt(nap, 60n), nap)}, w, i, k, g, y, plain(i, k, n))
    case G.One{+a, +p}:
      move1_good(a, M.lead(p, speed, lim), parts, t, ln, w, i, k, g, n, lo, o, y)
    case G.Two{+a, +p, +b, +q}:
      move2_good(a, M.lead(p, speed, lim), b, q, speed, lim, parts, t, ln, w, i, k, g, n, lo, o, y)
    case G.Three{+a, +p, +b, +q, +c, +r}:
      move3_good(a, M.lead(p, speed, lim), b, q, c, r, speed, lim, parts, t, ln, w, i, k, g, n, lo, o, y)

# ---- Offering to the neighbours ----

def all_g(items: +List<Nat>, +g: Nat) -> Bool:
  match items:
    case Nil{}:
      True{}
    case Con{i, r}:
      Bool.and(Nat.is_eq(i, g), all_g(r, g))

def items_of(o: G.Offer) -> +List<Nat>:
  match o:
    case G.Offer{items, open, skip}:
      items

# Either k isn't among the neighbours, or only the product is on offer.
def fair(+ws: +List<B.Way>, +o: G.Offer, +k: Nat, +g: Nat) -> Bool:
  Bool.or(off_ways(ws, k), all_g(items_of(o), g))

def got_g(m: Maybe<&2, Nat>, +g: Nat) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{i}:
      Nat.is_eq(i, g)

def first_g(yes: Bool, +item: Nat, rest: Unit -> Maybe<&2, Nat>, +g: Nat, a: Yes(Nat.is_eq(item, g)), b: Yes(got_g(rest(Unit{}), g))) -> Yes(got_g(G.first_taken(yes, item, rest), g)):
  match yes:
    case True{}:
      a
    case False{}:
      b

def wanted_g(items: +List<Nat>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +to: Nat, +dir: Game.Rot, +g: Nat, +y: Yes(all_g(items, g))) -> Yes(got_g(G.wanted_one(items, parts, cells, f, to, dir), g)):
  match items:
    case Nil{}:
      {==}
    case Con{+i, +r}:
      first_g(G.accepts(3n, parts, cells, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cells, to), dir, f, i), i, u => G.wanted_one(r, parts, cells, f, to, dir), g,
        R.and_l(Nat.is_eq(i, g), all_g(r, g), y), wanted_g(r, parts, cells, f, to, dir, g, R.and_r(Nat.is_eq(i, g), all_g(r, g), y)))

def wants_if_g(yes: Bool, +items: +List<Nat>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +to: Nat, +dir: Game.Rot, +g: Nat, +y: Yes(all_g(items, g))) -> Yes(got_g(G.wants_if(yes, items, parts, cells, f, to, dir), g)):
  match yes:
    case True{}:
      wanted_g(items, parts, cells, f, to, dir, g, y)
    case False{}:
      {==}

def wants_g(+parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, o: G.Offer, way: B.Way, +g: Nat, +y: Yes(all_g(items_of(o), g))) -> Yes(got_g(G.wants(parts, cells, f, o, way), g)):
  match o way:
    case G.Offer{+items, +open, +skip} B.Way{+to, +dir}:
      wants_if_g(Bool.and(B.bit(open, dir), Bool.not(B.skipped(skip, to))), items, parts, cells, f, to, dir, g, y)

def due_g(now: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +way: B.Way, +g: Nat, +y: Yes(all_g(items_of(o), g))) -> Yes(got_g(G.due(now, parts, cells, f, o, way), g)):
  match now:
    case True{}:
      wants_g(parts, cells, f, o, way, g, y)
    case False{}:
      {==}

def found_off(item: Maybe<&2, Nat>, way: B.Way, +n: Nat, rest: Unit -> Maybe<&2, G.Found>, +ws: +List<B.Way>, +k: Nat, +g: Nat, +y: Yes(off_ways(way <> ws, k)), z: Yes(ok_found(rest(Unit{}), k, g))) ->
    Yes(ok_found(G.found(item, way, n, rest), k, g)):
  match item way:
    case Some{+i} B.Way{+to, dir}:
      safe_off(Some{to}, i, k, g, R.and_l(off(k, Some{to}), off_ways(ws, k), y))
    case None{} way:
      z

def rest_off(way: B.Way, +ws: +List<B.Way>, +k: Nat, +y: Yes(off_ways(way <> ws, k))) -> Yes(off_ways(ws, k)):
  match way:
    case B.Way{+to, dir}:
      R.and_r(off(k, Some{to}), off_ways(ws, k), y)

def found_g(item: Maybe<&2, Nat>, way: B.Way, +n: Nat, rest: Unit -> Maybe<&2, G.Found>, +k: Nat, +g: Nat, y: Yes(got_g(item, g)), z: Yes(ok_found(rest(Unit{}), k, g))) -> Yes(ok_found(G.found(item, way, n, rest), k, g)):
  match item way:
    case Some{+i} B.Way{+to, dir}:
      T.or_r(off(k, Some{to}), Nat.is_eq(i, g), y)
    case None{} way:
      z

def seek_off(ws: +List<B.Way>, +n: Nat, +turn: Nat, +late: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +k: Nat, +g: Nat, +y: Yes(off_ways(ws, k))) -> Yes(ok_found(G.seek(ws, n, turn, late, parts, cells, f, o), k, g)):
  match ws:
    case Nil{}:
      {==}
    case Con{+way, +r}:
      found_off(G.due(Bool.not(Bool.xor(Nat.is_le(turn, n), late)), parts, cells, f, o, way), way, n, u => G.seek(r, 1n+n, turn, late, parts, cells, f, o), r, k, g, y,
        seek_off(r, 1n+n, turn, late, parts, cells, f, o, k, g, rest_off(way, r, k, y)))

def seek_g(ws: +List<B.Way>, +n: Nat, +turn: Nat, +late: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +k: Nat, +g: Nat, +y: Yes(all_g(items_of(o), g))) -> Yes(ok_found(G.seek(ws, n, turn, late, parts, cells, f, o), k, g)):
  match ws:
    case Nil{}:
      {==}
    case Con{+way, +r}:
      +b = {Bool.not(Bool.xor(Nat.is_le(turn, n), late)) : Bool}
      found_g(G.due(b, parts, cells, f, o, way), way, n, u => G.seek(r, 1n+n, turn, late, parts, cells, f, o), k, g, due_g(b, parts, cells, f, o, way, g, y),
        seek_g(r, 1n+n, turn, late, parts, cells, f, o, k, g, y))

def seek_fair(+ws: +List<B.Way>, +n: Nat, +turn: Nat, +late: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +k: Nat, +g: Nat, +y: Yes(fair(ws, o, k, g))) -> Yes(ok_found(G.seek(ws, n, turn, late, parts, cells, f, o), k, g)):
  T.either(off_ways(ws, k), all_g(items_of(o), g), Yes(ok_found(G.seek(ws, n, turn, late, parts, cells, f, o), k, g)), y,
    z => seek_off(ws, n, turn, late, parts, cells, f, o, k, g, z), z => seek_g(ws, n, turn, late, parts, cells, f, o, k, g, z))

def early_fair(got: Maybe<&2, G.Found>, +ws: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +k: Nat, +g: Nat, +y: Yes(fair(ws, o, k, g)), z: Yes(ok_found(got, k, g))) ->
    Yes(ok_found(G.or_early(got, ws, turn, parts, cells, f, o), k, g)):
  match got:
    case Some{x}:
      z
    case None{}:
      seek_fair(ws, 0n, turn, False{}, parts, cells, f, o, k, g, y)

def scan_fair(+ws: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +k: Nat, +g: Nat, +y: Yes(fair(ws, o, k, g))) -> Yes(ok_found(G.scan(ws, turn, parts, cells, f, o), k, g)):
  early_fair(G.seek(ws, 0n, turn, True{}, parts, cells, f, o), ws, turn, parts, cells, f, o, k, g, y, seek_fair(ws, 0n, turn, True{}, parts, cells, f, o, k, g, y))

# Something is handed to the neighbour that was found.
def to_found(+parts: +List<G.Part>, +t: B.Tick, +to: Nat, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +s: Yes(safe(Some{to}, item, k, g)), +y: Fit(w, k, g)) ->
    Fit(G.hand(3n, parts, t, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, f, item, w), k, g):
  hand_good(3n, parts, t, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, f, item, w, k, g, lo, lone_at(parts, to, k, lo), seen_at(G.cells_of(w), to, k, g, y), s, y)

def emit_good(got: Maybe<&2, G.Found>, +parts: +List<G.Part>, +t: B.Tick, +f: B.From, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +y: Fit(w, k, g), +z: Yes(ok_found(got, k, g))) -> Yes(ok_sent(G.emit(got, parts, t, f, w), k, g)):
  match got:
    case None{}:
      {==}
    case Some{G.Found{n, +to, +dir, +item}}:
      to_found(parts, t, to, dir, f, item, w, k, g, lo, z, y)

def unload_good(+parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +turn: Nat, +o: G.Offer, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +y: Fit(w, k, g), +z: Yes(fair(near, o, k, g))) ->
    Yes(ok_sent(G.unload(parts, t, me, near, turn, o, w), k, g)):
  emit_good(G.scan(near, turn, parts, G.cells_of(w), B.plain(me), o), parts, t, B.plain(me), w, k, g, lo, y, scan_fair(near, turn, parts, G.cells_of(w), B.plain(me), o, k, g, z))

# ---- Machines ----

def makes_g(+near: +List<B.Way>, +m: G.Maker, +k: Nat, +g: Nat, +y: Yes(Nat.is_eq(G.makes_of(m), g))) -> Yes(fair(near, G.only(G.makes_of(m), None{}), k, g)):
  T.or_r(off_ways(near, k), Bool.and(Nat.is_eq(G.makes_of(m), g), True{}), R.and_i(Nat.is_eq(G.makes_of(m), g), True{}, y, {==}))

# Another machine's cell: whatever it holds.
def other(+m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +i: Nat, +k: Nat, +g: Nat, +n: Yes(off(k, Some{i})), +e: Yes(Nat.is_eq(G.makes_of(m), g))) -> Yes(fits(Some{i}, G.Craft{m, held, p, turn}, k, g)):
  R.and_i(Nat.is_eq(G.makes_of(m), g), own(Some{i}, G.Craft{m, held, p, turn}, k, g), e, T.or_l(off(k, Some{i}), waits(G.Craft{m, held, p, turn}, g), n))

def crafted_good(out: Maybe<&2, G.Sent>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work, +i: Nat, +k: Nat, +g: Nat, +n: Yes(off(k, Some{i})), +e: Yes(Nat.is_eq(G.makes_of(m), g)), +y: Fit(w, k, g), +z: Yes(ok_sent(out, k, g))) ->
    Yes(ok(G.crafted(out, m, held, p, turn, w), i, k, g)):
  match out:
    case Some{G.Sent{+j, item, +v}}:
      moved(G.Craft{m, held, p, j}, v, i, k, g, z, other(m, held, p, j, i, k, g, n, e))
    case None{}:
      moved(G.Craft{m, G.more_at(held, G.makes_of(m)), p, turn}, w, i, k, g, y, other(m, G.more_at(held, G.makes_of(m)), p, turn, i, k, g, n, e))

def offload_one_good(+parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, r: G.Moved, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +n: Yes(off(k, Some{i})), +z: Yes(ok(r, i, k, g))) -> Yes(ok(G.offload_one(parts, t, i, near, r), i, k, g)):
  match r:
    case G.Moved{G.Craft{+m, +held, +p, +turn}, +w}:
      +c = {G.Craft{m, held, p, turn} : G.Cell}
      +y = {R.and_l(good(G.cells_of(w), k, g), fits(Some{i}, c, k, g), z) : Fit(w, k, g)}
      +e = {R.and_l(Nat.is_eq(G.makes_of(m), g), own(Some{i}, c, k, g), R.and_r(good(G.cells_of(w), k, g), fits(Some{i}, c, k, g), z)) : Yes(Nat.is_eq(G.makes_of(m), g))}
      crafted_good(G.unload(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w), m, held, p, turn, w, i, k, g, n, e, y,
        unload_good(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w, k, g, lo, y, makes_g(near, m, k, g, e)))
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

def offload_good(n: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +r: G.Moved, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +z: Yes(ok(r, i, k, g))) -> Yes(ok(G.offload(n, parts, t, i, near, r), i, k, g)):
  match n:
    case 0n:
      z
    case 1n+m:
      offload_good(m, parts, t, i, near, G.offload_one(parts, t, i, near, r), k, g, lo, o, offload_one_good(parts, t, i, near, r, k, g, lo, o, z))

def heat_good(unfinished: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +full: U32, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})),
    +e: Yes(Nat.is_eq(G.makes_of(m), g)), +y: Fit(w, k, g)) -> Yes(ok(G.heat(unfinished, m, held, p, full, turn, parts, t, i, near, w), i, k, g)):
  match unfinished:
    case True{}:
      moved(G.Craft{m, held, M.lower(p, G.whole_of(m)), turn}, w, i, k, g, y, other(m, held, M.lower(p, G.whole_of(m)), turn, i, k, g, o, e))
    case False{}:
      +c = {G.Craft{m, G.paid(held, G.needs_of(m)), M.lower((p - full : U32), G.whole_of(m)), turn} : G.Cell}
      offload_good(G.count_of(m), parts, t, i, near, G.Moved{c, w}, k, g, lo, o, moved(c, w, i, k, g, y, other(m, G.paid(held, G.needs_of(m)), M.lower((p - full : U32), G.whole_of(m)), turn, i, k, g, o, e)))

def cook_good(ready: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +gain: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)),
    +c: Yes(fits(Some{i}, G.Craft{m, held, p, turn}, k, g)), +y: Fit(w, k, g), o: Yes(Bool.or(off(k, Some{i}), Bool.not(ready)))) -> Yes(ok(G.cook(ready, m, held, p, turn, gain, full, parts, t, i, near, w), i, k, g)):
  match ready:
    case True{}:
      +q = {M.rounded((p + gain : U32)) : U32}
      heat_good(U32.is_lt(q, full), m, held, q, full, turn, parts, t, i, near, w, k, g, lo, only_off(off(k, Some{i}), o),
        R.and_l(Nat.is_eq(G.makes_of(m), g), own(Some{i}, G.Craft{m, held, p, turn}, k, g), c), y)
    case False{}:
      moved(G.Craft{m, held, p, turn}, w, i, k, g, y, c)

def sub_le(h: Nat) -> Yes(Nat.is_le(Nat.sub(h, 1n), h)):
  match h:
    case 0n:
      {==}
    case 1n++p:
      (%T.sub_zero(p) : Yes(Nat.is_le(_, 1n+p)) A.le_succ(p))

# With less in store no more can be paid.
def affords_more(held: +List<Nat>, i: Nat, needs: +List<Nat>, +y: Yes(G.affords(G.less_at(held, i), needs))) -> Yes(G.affords(held, needs)):
  match held i needs:
    case Nil{} i needs:
      y
    case Con{h, r} 0n Nil{}:
      {==}
    case Con{h, r} 1n+j Nil{}:
      {==}
    case Con{+h, +r} 0n Con{+n, +ns}:
      R.and_i(Nat.is_le(n, h), G.affords(r, ns), A.le_trans(n, Nat.sub(h, 1n), h, R.and_l(Nat.is_le(n, Nat.sub(h, 1n)), G.affords(r, ns), y), sub_le(h)), R.and_r(Nat.is_le(n, Nat.sub(h, 1n)), G.affords(r, ns), y))
    case Con{+h, +r} 1n+j Con{+n, +ns}:
      R.and_i(Nat.is_le(n, h), G.affords(r, ns), R.and_l(Nat.is_le(n, h), G.affords(G.less_at(r, j), ns), y), affords_more(r, j, ns, R.and_r(Nat.is_le(n, h), G.affords(G.less_at(r, j), ns), y)))

def less_waits(+m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +j: Nat, +u: Nat, +g: Nat, +y: Yes(waits(G.Craft{m, held, p, turn}, g))) -> Yes(waits(G.Craft{m, G.less_at(held, u), p, j}, g)):
  +a = {Bool.not(G.needed(G.nth0(G.needs_of(m), g))) : Bool}
  +b = {Bool.not(G.affords(held, G.needs_of(m))) : Bool}
  +b2 = {Bool.not(G.affords(G.less_at(held, u), G.needs_of(m))) : Bool}
  +z = {R.and_l(Bool.and(a, b), unmoved(m, p), y) : Yes(Bool.and(a, b))}
  R.and_i(Bool.and(a, b2), unmoved(m, p), R.and_i(a, b2, R.and_l(a, b, z), T.not_i(G.affords(G.less_at(held, u), G.needs_of(m)), x => R.not_both(G.affords(held, G.needs_of(m)), affords_more(held, u, G.needs_of(m), x), R.and_r(a, b, z)))),
    R.and_r(Bool.and(a, b), unmoved(m, p), y))

def less_fits(+m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +j: Nat, +u: Nat, +i: Nat, +k: Nat, +g: Nat, +c: Yes(fits(Some{i}, G.Craft{m, held, p, turn}, k, g))) -> Yes(fits(Some{i}, G.Craft{m, G.less_at(held, u), p, j}, k, g)):
  +e = {Nat.is_eq(G.makes_of(m), g) : Bool}
  +c2 = {G.Craft{m, G.less_at(held, u), p, j} : G.Cell}
  R.and_i(e, own(Some{i}, c2, k, g), R.and_l(e, own(Some{i}, G.Craft{m, held, p, turn}, k, g), c),
    T.either(off(k, Some{i}), waits(G.Craft{m, held, p, turn}, g), Yes(own(Some{i}, c2, k, g)), R.and_r(e, own(Some{i}, G.Craft{m, held, p, turn}, k, g), c),
      z => T.or_l(off(k, Some{i}), waits(c2, g), z), z => T.or_r(off(k, Some{i}), waits(c2, g), less_waits(m, held, p, turn, j, u, g, z))))

def dumped_good(out: Maybe<&2, G.Sent>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work, +i: Nat, +k: Nat, +g: Nat, +c: Yes(fits(Some{i}, G.Craft{m, held, p, turn}, k, g)), +y: Fit(w, k, g), +z: Yes(ok_sent(out, k, g))) ->
    Yes(ok(G.dumped(out, m, held, p, turn, w), i, k, g)):
  match out:
    case Some{G.Sent{+j, item, +v}}:
      moved(G.Craft{m, G.less_at(held, G.makes_of(m)), p, j}, v, i, k, g, z, less_fits(m, held, p, turn, j, G.makes_of(m), i, k, g, c))
    case None{}:
      moved(G.Craft{m, held, p, turn}, w, i, k, g, y, c)

def dump_if_good(some: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)),
    +c: Yes(fits(Some{i}, G.Craft{m, held, p, turn}, k, g)), +y: Fit(w, k, g)) -> Yes(ok(G.dump_if(some, m, held, p, turn, parts, t, i, near, w), i, k, g)):
  match some:
    case True{}:
      dumped_good(G.unload(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w), m, held, p, turn, w, i, k, g, c, y,
        unload_good(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w, k, g, lo, y, makes_g(near, m, k, g, R.and_l(Nat.is_eq(G.makes_of(m), g), own(Some{i}, G.Craft{m, held, p, turn}, k, g), c))))
    case False{}:
      moved(G.Craft{m, held, p, turn}, w, i, k, g, y, c)

def dump_one_good(+parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, r: G.Moved, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +z: Yes(ok(r, i, k, g))) -> Yes(ok(G.dump_one(parts, t, i, near, r), i, k, g)):
  match r:
    case G.Moved{G.Craft{+m, +held, +p, +turn}, +w}:
      +c = {G.Craft{m, held, p, turn} : G.Cell}
      dump_if_good(G.needed(G.nth0(held, G.makes_of(m))), m, held, p, turn, parts, t, i, near, w, k, g, lo, R.and_r(good(G.cells_of(w), k, g), fits(Some{i}, c, k, g), z), R.and_l(good(G.cells_of(w), k, g), fits(Some{i}, c, k, g), z))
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

def dump_all_good(n: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +r: G.Moved, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +z: Yes(ok(r, i, k, g))) -> Yes(ok(G.dump_all(n, parts, t, i, near, r), i, k, g)):
  match n:
    case 0n:
      z
    case 1n+m:
      dump_all_good(m, parts, t, i, near, G.dump_one(parts, t, i, near, r), k, g, lo, dump_one_good(parts, t, i, near, r, k, g, lo, z))

def dump_good(fire: Bool, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +r: G.Moved, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +z: Yes(ok(r, i, k, g))) -> Yes(ok(G.dump(fire, parts, t, i, near, r), i, k, g)):
  match fire:
    case False{}:
      z
    case True{}:
      dump_all_good(G.moved_count(r), parts, t, i, near, r, k, g, lo, z)

def not_and(a: Bool, b: Bool, y: Yes(Bool.not(b))) -> Yes(Bool.not(Bool.and(a, b))):
  match a:
    case True{}:
      y
    case False{}:
      {==}

def not_ready(+a: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +i: Nat, +k: Nat, +g: Nat, y: Yes(own(Some{i}, G.Craft{m, held, p, turn}, k, g))) -> Yes(Bool.or(off(k, Some{i}), Bool.not(Bool.and(a, G.affords(held, G.needs_of(m)))))):
  +n = {Bool.not(G.needed(G.nth0(G.needs_of(m), g))) : Bool}
  +b = {Bool.not(G.affords(held, G.needs_of(m))) : Bool}
  +c = {Bool.not(Bool.and(a, G.affords(held, G.needs_of(m)))) : Bool}
  T.either(off(k, Some{i}), waits(G.Craft{m, held, p, turn}, g), Yes(Bool.or(off(k, Some{i}), c)), y, z => T.or_l(off(k, Some{i}), c, z),
    z => T.or_r(off(k, Some{i}), c, not_and(a, G.affords(held, G.needs_of(m)), R.and_r(n, b, R.and_l(Bool.and(n, b), unmoved(m, p), z)))))

# ---- Routers and distributors ----

def fair_off(+ws: +List<B.Way>, +o: G.Offer, +k: Nat, +g: Nat, y: Yes(off_ways(ws, k))) -> Yes(fair(ws, o, k, g)):
  T.or_l(off_ways(ws, k), all_g(items_of(o), g), y)

def hub_send_good(go: Bool, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +item: Nat, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +j: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})),
    +s: Yes(safe(Some{to}, item, k, g)), +y: Fit(w, k, g)) -> Yes(ok(G.hub_send(go, parts, t, i, item, from, gate, age, turns, j, to, dir, w), i, k, g)):
  match go:
    case True{}:
      moved(G.emptied(item, 1n+j, turns), G.hand(3n, parts, t, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, B.plain(i), item, w), i, k, g,
        to_found(parts, t, to, dir, B.plain(i), item, w, k, g, lo, s, y), plain(i, k, o))
    case False{}:
      moved(G.Held{Some{item}, from, gate, age, turns}, w, i, k, g, y, plain(i, k, o))

# What a hub hands on goes to a neighbour, whatever it is.
def off_found(x: Maybe<&2, G.Found>, +k: Nat) -> Bool:
  match x:
    case None{}:
      True{}
    case Some{G.Found{n, to, dir, item}}:
      off(k, Some{to})

def find_off(item: Maybe<&2, Nat>, way: B.Way, +n: Nat, rest: Unit -> Maybe<&2, G.Found>, +ws: +List<B.Way>, +k: Nat, +y: Yes(off_ways(way <> ws, k)), z: Yes(off_found(rest(Unit{}), k))) -> Yes(off_found(G.found(item, way, n, rest), k)):
  match item way:
    case Some{+i} B.Way{+to, dir}:
      R.and_l(off(k, Some{to}), off_ways(ws, k), y)
    case None{} way:
      z

def look_off(ws: +List<B.Way>, +n: Nat, +turn: Nat, +late: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +k: Nat, +y: Yes(off_ways(ws, k))) -> Yes(off_found(G.seek(ws, n, turn, late, parts, cells, f, o), k)):
  match ws:
    case Nil{}:
      {==}
    case Con{+way, +r}:
      find_off(G.due(Bool.not(Bool.xor(Nat.is_le(turn, n), late)), parts, cells, f, o, way), way, n, u => G.seek(r, 1n+n, turn, late, parts, cells, f, o), r, k, y,
        look_off(r, 1n+n, turn, late, parts, cells, f, o, k, rest_off(way, r, k, y)))

def early_off(got: Maybe<&2, G.Found>, +ws: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +k: Nat, +y: Yes(off_ways(ws, k)), z: Yes(off_found(got, k))) ->
    Yes(off_found(G.or_early(got, ws, turn, parts, cells, f, o), k)):
  match got:
    case Some{x}:
      z
    case None{}:
      look_off(ws, 0n, turn, False{}, parts, cells, f, o, k, y)

def scan_off(+ws: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +k: Nat, +y: Yes(off_ways(ws, k))) -> Yes(off_found(G.scan(ws, turn, parts, cells, f, o), k)):
  early_off(G.seek(ws, 0n, turn, True{}, parts, cells, f, o), ws, turn, parts, cells, f, o, k, y, look_off(ws, 0n, turn, True{}, parts, cells, f, o, k, y))

def hub_go_good(got: Maybe<&2, G.Found>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +item: Nat, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +y: Fit(w, k, g),
    +z: Yes(off_found(got, k))) -> Yes(ok(G.hub_go(got, parts, t, i, item, from, gate, age, turns, w), i, k, g)):
  match got:
    case None{}:
      moved(G.Held{Some{item}, from, gate, age, turns}, w, i, k, g, y, plain(i, k, o))
    case Some{G.Found{+j, +to, +dir, it}}:
      hub_send_good(Bool.or(Nat.is_le(8n, age), Bool.not(G.slow(List.get(&2, G.Part, parts, to)))), parts, t, i, item, from, gate, age, turns, j, to, dir, w, k, g, lo, o, safe_off(Some{to}, item, k, g, z), y)

def hub_good(held: Maybe<&2, Nat>, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})),
    +a: Yes(off_ways(near, k)), +y: Fit(w, k, g)) -> Yes(ok(G.hub(held, from, gate, age, turns, parts, t, i, near, w), i, k, g)):
  match held:
    case None{}:
      moved(G.Held{None{}, from, gate, age, turns}, w, i, k, g, y, plain(i, k, o))
    case Some{+it}:
      +of = {G.only(it, B.skip_if(gate, from)) : G.Offer}
      hub_go_good(G.scan(near, G.nth0(turns, it), parts, G.cells_of(w), B.plain(i), of), parts, t, i, it, from, gate, Nat.min(8n, 1n+age), turns, w, k, g, lo, o, y,
        scan_off(near, G.nth0(turns, it), parts, G.cells_of(w), B.plain(i), of, k, a))

# ---- Junctions ----

def ripe_good(ripe: Bool, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +s: Yes(safe(to, item, k, g)), +y: Fit(w, k, g)) ->
    Yes(ok_work(G.ripe_give(ripe, parts, t, to, dir, f, item, w), k, g)):
  match ripe:
    case True{}:
      give_good(parts, t, to, dir, f, item, w, k, g, lo, s, y)
    case False{}:
      {==}

def lane_go_good(got: Maybe<&2, G.Work>, +item: Nat, +age: Nat, +rest: +List<G.Parcel>, +w: G.Work, +k: Nat, +g: Nat, y: Fit(w, k, g), z: Yes(ok_work(got, k, g))) -> Yes(ok_passed(G.lane_go(got, item, age, rest, w), k, g)):
  match got:
    case Some{v}:
      z
    case None{}:
      y

def lane_good(q: +List<G.Parcel>, +wait: Nat, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, to)), +y: Fit(w, k, g)) ->
    Yes(ok_passed(G.lane(q, wait, parts, t, to, dir, f, w), k, g)):
  match q:
    case Nil{}:
      y
    case Con{G.Parcel{+item, +age}, +rest}:
      lane_go_good(G.ripe_give(Nat.is_le(wait, age), parts, t, to, dir, f, item, w), item, age, rest, w, k, g, y,
        ripe_good(Nat.is_le(wait, age), parts, t, to, dir, f, item, w, k, g, lo, safe_off(to, item, k, g, o), y))

def cross_s_good(x: G.Passed, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +t: B.Tick, +i: Nat, +k: Nat, +g: Nat, +o: Yes(off(k, Some{i})), y: Yes(ok_passed(x, k, g))) -> Yes(ok(G.cross_s(x, e, n, w, t), i, k, g)):
  match x:
    case G.Passed{+s, +v}:
      moved(G.Lanes{B.tock_of(t), G.older(e, 26n), G.older(n, 26n), G.older(w, 26n), G.older(s, 26n)}, v, i, k, g, y, plain(i, k, o))

def cross_w_good(x: G.Passed, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +a: Yes(off_four(near, k)),
    +y: Yes(ok_passed(x, k, g))) -> Yes(ok(G.cross_w(x, e, n, s, parts, t, i, near), i, k, g)):
  match x:
    case G.Passed{+w, +v}:
      cross_s_good(G.lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(i), v), e, n, w, t, i, k, g, o,
        lane_good(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(i), v, k, g, lo, off_pick(near, Game.South{}, k, a), y))

def cross_n_good(x: G.Passed, +e: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +a: Yes(off_four(near, k)),
    +y: Yes(ok_passed(x, k, g))) -> Yes(ok(G.cross_n(x, e, w, s, parts, t, i, near), i, k, g)):
  match x:
    case G.Passed{+n, +v}:
      cross_w_good(G.lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(i), v), e, n, s, parts, t, i, near, k, g, lo, o, a,
        lane_good(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(i), v, k, g, lo, off_pick(near, Game.West{}, k, a), y))

def cross_e_good(x: G.Passed, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +a: Yes(off_four(near, k)),
    +y: Yes(ok_passed(x, k, g))) -> Yes(ok(G.cross_e(x, n, w, s, parts, t, i, near), i, k, g)):
  match x:
    case G.Passed{+e, +v}:
      cross_n_good(G.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(i), v), e, w, s, parts, t, i, near, k, g, lo, o, a,
        lane_good(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(i), v, k, g, lo, off_pick(near, Game.North{}, k, a), y))

def cross_good(+e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +v: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +a: Yes(off_four(near, k)),
    +y: Fit(v, k, g)) -> Yes(ok(G.cross(e, n, w, s, parts, t, i, near, v), i, k, g)):
  cross_e_good(G.lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(i), v), n, w, s, parts, t, i, near, k, g, lo, o, a,
    lane_good(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(i), v, k, g, lo, off_pick(near, Game.East{}, k, a), y))

# ---- Bridges and phase conveyors ----

def bridge_out_good(beat: Bool, +q: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +a: Yes(off(k, Some{to})), +y: Fit(w, k, g)) ->
    Yes(ok_passed(G.bridge_out(beat, q, parts, t, i, to, dir, w), k, g)):
  match beat:
    case True{}:
      lane_good(q, 74n, parts, t, Some{to}, dir, B.linked(i), w, k, g, lo, a, y)
    case False{}:
      y

def bridge_done_good(x: G.Passed, +held: +List<Nat>, +take: Nat, +turn: Nat, +i: Nat, +k: Nat, +g: Nat, +o: Yes(off(k, Some{i})), y: Yes(ok_passed(x, k, g))) -> Yes(ok(G.bridge_done(x, held, take, turn), i, k, g)):
  match x:
    case G.Passed{+rest, +v}:
      moved(G.Stock{held, take, turn, rest, 0n, False{}}, v, i, k, g, y, plain(i, k, o))

def bridge_good(tk: G.Taken, +buffer: +List<G.Parcel>, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +a: Yes(off(k, Some{to})),
    +y: Fit(w, k, g)) -> Yes(ok(G.bridge(tk, buffer, turn, parts, t, i, to, dir, w), i, k, g)):
  match tk:
    case G.Taken{+item, +held, +take}:
      bridge_done_good(G.bridge_out(B.beat_of(t), G.pushed(item, buffer), parts, t, i, to, dir, w), held, take, turn, i, k, g, o,
        bridge_out_good(B.beat_of(t), G.pushed(item, buffer), parts, t, i, to, dir, w, k, g, lo, a, y))

def phase_back_good(got: Maybe<&2, G.Work>, +it: Nat, +held: +List<Nat>, +take: Nat, +turn: Nat, +count: Nat, +w: G.Work, +i: Nat, +k: Nat, +g: Nat, +o: Yes(off(k, Some{i})), +y: Fit(w, k, g), z: Yes(ok_work(got, k, g))) ->
    Yes(ok(G.phase_back(got, it, held, take, turn, count, w), i, k, g)):
  match got:
    case Some{+v}:
      moved(G.Stock{held, take, turn, Nil{}, count, True{}}, v, i, k, g, z, plain(i, k, o))
    case None{}:
      moved(G.Stock{G.more_at(held, it), take, turn, Nil{}, count, True{}}, w, i, k, g, y, plain(i, k, o))

def phase_sent_good(tk: G.Taken, +count: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +a: Yes(off(k, Some{to})), +y: Fit(w, k, g)) ->
    Yes(ok(G.phase_sent(tk, count, turn, parts, t, i, to, dir, w), i, k, g)):
  match tk:
    case G.Taken{None{}, +held, +take}:
      moved(G.Stock{held, take, turn, Nil{}, count, True{}}, w, i, k, g, y, plain(i, k, o))
    case G.Taken{Some{+it}, +held, +take}:
      phase_back_good(G.give(parts, t, Some{to}, dir, B.linked(i), it, w), it, held, take, turn, count, w, i, k, g, o, y, give_good(parts, t, Some{to}, dir, B.linked(i), it, w, k, g, lo, safe_off(Some{to}, it, k, g, a), y))

def phase_go_good(now: Bool, +count: Nat, +take: Nat, +held: +List<Nat>, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})),
    +a: Yes(off(k, Some{to})), +y: Fit(w, k, g)) -> Yes(ok(G.phase_go(now, count, take, held, turn, parts, t, i, to, dir, w), i, k, g)):
  match now:
    case False{}:
      moved(G.Stock{held, take, turn, Nil{}, count, True{}}, w, i, k, g, y, plain(i, k, o))
    case True{}:
      phase_sent_good(G.take_next(take, held), Nat.sub(count, 2n), turn, parts, t, i, to, dir, w, k, g, lo, o, a, y)

def out_go_good(x: Maybe<&2, G.Sent>, +held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +w: G.Work, +i: Nat, +k: Nat, +g: Nat, +o: Yes(off(k, Some{i})), +y: Fit(w, k, g), z: Yes(ok_sent(x, k, g))) ->
    Yes(ok(G.out_go(x, held, take, turn, buffer, count, w), i, k, g)):
  match x:
    case None{}:
      moved(G.Stock{held, take, turn, buffer, count, False{}}, w, i, k, g, y, plain(i, k, o))
    case Some{G.Sent{+j, +item, +v}}:
      moved(G.stock_less(item, held, take, j, buffer, count), v, i, k, g, z, plain(i, k, o))

def hand_out_good(+held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +open: B.Sides, +near: +List<B.Way>, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})),
    +a: Yes(off_ways(near, k)), +y: Fit(w, k, g)) -> Yes(ok(G.hand_out(held, take, turn, buffer, count, parts, t, i, open, near, w), i, k, g)):
  +of = {G.Offer{G.held_items(held, 0n), open, None{}} : G.Offer}
  +got = {G.scan(near, turn, parts, G.cells_of(w), B.plain(i), of) : Maybe<&2, G.Found>}
  out_go_good(G.emit(got, parts, t, B.plain(i), w), held, take, turn, buffer, count, w, i, k, g, o, y,
    emit_good(got, parts, t, B.plain(i), w, k, g, lo, y, scan_fair(near, turn, parts, G.cells_of(w), B.plain(i), of, k, g, fair_off(near, of, k, g, a))))

def span_good(to: Maybe<&2, B.Way>, phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +had: Bool, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Nat, +g: Nat,
    +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +a: Yes(off_link(to, near, k)), +y: Fit(w, k, g)) -> Yes(ok(G.span(to, phase, powered, open, near, held, take, turn, buffer, count, had, parts, t, i, w), i, k, g)):
  match to phase:
    case None{} phase:
      hand_out_good(held, take, turn, buffer, count, parts, t, i, open, near, w, k, g, lo, o, a, y)
    case Some{B.Way{+j, +d}} False{}:
      bridge_good(G.room_take(Nat.is_lt(G.qlen(buffer), 14n), take, held), G.older(buffer, 74n), turn, parts, t, i, j, d, w, k, g, lo, o, a, y)
    case Some{B.Way{+j, +d}} True{}:
      +c = {Nat.add(count, M.ones(Bool.and(B.warm_of(t), Bool.and(powered, had)))) : Nat}
      phase_go_good(Nat.is_le(2n, c), c, take, held, turn, parts, t, i, j, d, w, k, g, lo, o, a, y)

# ---- Unloaders ----

def off_stats(ss: +List<B.Stat>, +k: Nat) -> Bool:
  match ss:
    case Nil{}:
      True{}
    case Con{B.Stat{to, dir, used, load, gives, takes}, r}:
      Bool.and(off(k, Some{to}), off_stats(r, k))

def off_stat(s: B.Stat, +k: Nat) -> Bool:
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      off(k, Some{to})

def off_maybe(s: Maybe<&2, B.Stat>, +k: Nat) -> Bool:
  match s:
    case None{}:
      True{}
    case Some{x}:
      off_stat(x, k)

def stat_first(s: B.Stat, +r: +List<B.Stat>, +k: Nat, +y: Yes(off_stats(s <> r, k))) -> Yes(off_stat(s, k)):
  match s:
    case B.Stat{+to, dir, used, load, gives, takes}:
      R.and_l(off(k, Some{to}), off_stats(r, k), y)

def stat_rest(s: B.Stat, +r: +List<B.Stat>, +k: Nat, +y: Yes(off_stats(s <> r, k))) -> Yes(off_stats(r, k)):
  match s:
    case B.Stat{+to, dir, used, load, gives, takes}:
      R.and_r(off(k, Some{to}), off_stats(r, k), y)

def stat_cons(s: B.Stat, +r: +List<B.Stat>, +k: Nat, x: Yes(off_stat(s, k)), y: Yes(off_stats(r, k))) -> Yes(off_stats(s <> r, k)):
  match s:
    case B.Stat{+to, dir, used, load, gives, takes}:
      R.and_i(off(k, Some{to}), off_stats(r, k), x, y)

def stats_off(ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +item: Nat, +gr: G.Grain, +k: Nat, +y: Yes(off_partners(ps, k))) -> Yes(off_stats(G.stats(ps, parts, cells, me, item, gr), k)):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, used}, +r}:
      R.and_i(off(k, Some{to}), off_stats(G.stats(r, parts, cells, me, item, gr), k), R.and_l(off(k, Some{to}), off_partners(r, k), y), stats_off(r, parts, cells, me, item, gr, k, R.and_r(off(k, Some{to}), off_partners(r, k), y)))

def off_chosen(c: Maybe<&2, G.Chosen>, +k: Nat) -> Bool:
  match c:
    case None{}:
      True{}
    case Some{G.Chosen{item, ss}}:
      off_stats(ss, k)

def chosen_off(yes: Bool, +item: Nat, +ss: +List<B.Stat>, +k: Nat, y: Yes(off_stats(ss, k))) -> Yes(off_chosen(G.chosen(yes, item, ss), k)):
  match yes:
    case True{}:
      y
    case False{}:
      {==}

def try_off(+ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +item: Nat, +gr: G.Grain, +k: Nat, +y: Yes(off_partners(ps, k))) -> Yes(off_chosen(G.try(ps, parts, cells, me, item, gr), k)):
  chosen_off(B.distinct(G.stats(ps, parts, cells, me, item, gr), False{}, False{}), item, G.stats(ps, parts, cells, me, item, gr), k, stats_off(ps, parts, cells, me, item, gr, k, y))

def or_try_off(a: Maybe<&2, G.Chosen>, b: Unit -> Maybe<&2, G.Chosen>, +k: Nat, x: Yes(off_chosen(a, k)), y: Yes(off_chosen(b(Unit{}), k))) -> Yes(off_chosen(G.or_try(a, b), k)):
  match a:
    case Some{c}:
      x
    case None{}:
      y

def seek_item_off(n: Nat, +i: Nat, +kinds: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +gr: G.Grain, +k: Nat, +y: Yes(off_partners(ps, k))) -> Yes(off_chosen(G.seek_item(n, i, kinds, ps, parts, cells, me, gr), k)):
  match n:
    case 0n:
      {==}
    case 1n++m:
      or_try_off(G.try(ps, parts, cells, me, i, gr), u => G.seek_item(m, G.wrapped(i, kinds), kinds, ps, parts, cells, me, gr), k, try_off(ps, parts, cells, me, i, gr, k, y), seek_item_off(m, G.wrapped(i, kinds), kinds, ps, parts, cells, me, gr, k, y))

def choose_off(set: Maybe<&2, Nat>, +last: Nat, +kinds: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +gr: G.Grain, +k: Nat, +y: Yes(off_partners(ps, k))) -> Yes(off_chosen(G.choose(set, last, kinds, ps, parts, cells, me, gr), k)):
  match set:
    case Some{+item}:
      try_off(ps, parts, cells, me, item, gr, k, y)
    case None{}:
      seek_item_off(kinds, G.wrapped(last, kinds), kinds, ps, parts, cells, me, gr, k, y)

def bump_off(ss: +List<B.Stat>, +k: Nat, +y: Yes(off_stats(ss, k))) -> Yes(off_stats(B.bump(ss), k)):
  match ss:
    case Nil{}:
      {==}
    case Con{B.Stat{+to, dir, used, load, gives, takes}, +r}:
      R.and_i(off(k, Some{to}), off_stats(B.bump(r), k), R.and_l(off(k, Some{to}), off_stats(r, k), y), bump_off(r, k, R.and_r(off(k, Some{to}), off_stats(r, k), y)))

def ins_off(yes: Bool, +x: B.Stat, +e: B.Stat, +rest: +List<B.Stat>, more: Unit -> +List<B.Stat>, +k: Nat, +a: Yes(off_stat(x, k)), +y: Yes(off_stats(e <> rest, k)), z: Yes(off_stats(more(Unit{}), k))) -> Yes(off_stats(B.ins(yes, x, e, rest, more), k)):
  match yes:
    case True{}:
      stat_cons(x, e <> rest, k, a, y)
    case False{}:
      +m = {more(Unit{}) : +List<B.Stat>}
      stat_cons(e, m, k, stat_first(e, rest, k, y), z)

def insert_off(+full: Nat, +x: B.Stat, ss: +List<B.Stat>, +k: Nat, +a: Yes(off_stat(x, k)), +y: Yes(off_stats(ss, k))) -> Yes(off_stats(G.insert(full, x, ss), k)):
  match ss:
    case Nil{}:
      stat_cons(x, Nil{}, k, a, {==})
    case Con{+e, +r}:
      ins_off(G.before(full, x, e), x, e, r, u => G.insert(full, x, r), k, a, y, insert_off(full, x, r, k, a, stat_rest(e, r, k, y)))

def sort_off(+full: Nat, ss: +List<B.Stat>, +acc: +List<B.Stat>, +k: Nat, +y: Yes(off_stats(ss, k)), +z: Yes(off_stats(acc, k))) -> Yes(off_stats(G.sort(full, ss, acc), k)):
  match ss:
    case Nil{}:
      z
    case Con{+s, +r}:
      sort_off(full, r, G.insert(full, s, acc), k, stat_rest(s, r, k, y), insert_off(full, s, acc, k, stat_first(s, r, k, y), z))

def first_off(yes: Bool, +s: B.Stat, rest: Unit -> Maybe<&2, B.Stat>, +k: Nat, x: Yes(off_stat(s, k)), y: Yes(off_maybe(rest(Unit{}), k))) -> Yes(off_maybe(B.first_if(yes, s, rest), k)):
  match yes:
    case True{}:
      x
    case False{}:
      y

def taker_off(ss: +List<B.Stat>, +k: Nat, +y: Yes(off_stats(ss, k))) -> Yes(off_maybe(B.first_taker(ss), k)):
  match ss:
    case Nil{}:
      {==}
    case Con{+s, +r}:
      first_off(B.takes_of(s), s, u => B.first_taker(r), k, stat_first(s, r, k, y), taker_off(r, k, stat_rest(s, r, k, y)))

def last_off(later: Maybe<&2, B.Stat>, yes: Bool, +s: B.Stat, +k: Nat, x: Yes(off_stat(s, k)), y: Yes(off_maybe(later, k))) -> Yes(off_maybe(B.last_if(later, yes, s), k)):
  match later yes:
    case Some{v} yes:
      y
    case None{} True{}:
      x
    case None{} False{}:
      {==}

def giver_off(ss: +List<B.Stat>, +k: Nat, +y: Yes(off_stats(ss, k))) -> Yes(off_maybe(B.last_giver(ss), k)):
  match ss:
    case Nil{}:
      {==}
    case Con{+s, +r}:
      last_off(B.last_giver(r), B.gives_of(s), s, k, stat_first(s, r, k, y), giver_off(r, k, stat_rest(s, r, k, y)))

def kept_off(ss: +List<B.Stat>, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, +k: Nat, +y: Yes(off_stats(ss, k))) -> Yes(off_partners(B.kept(ss, a, b), k)):
  match ss:
    case Nil{}:
      {==}
    case Con{B.Stat{+to, dir, used, load, gives, takes}, +r}:
      R.and_i(off(k, Some{to}), off_partners(B.kept(r, a, b), k), R.and_l(off(k, Some{to}), off_stats(r, k), y), kept_off(r, a, b, k, R.and_r(off(k, Some{to}), off_stats(r, k), y)))

def ranks_go_off(ps: +List<B.Partner>, +all: +List<B.Partner>, +k: Nat, +y: Yes(off_partners(ps, k))) -> Yes(off_partners(B.ranks.go(ps, all), k)):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, dir, used}, +r}:
      R.and_i(off(k, Some{to}), off_partners(B.ranks.go(r, all), k), R.and_l(off(k, Some{to}), off_partners(r, k), y), ranks_go_off(r, all, k, R.and_r(off(k, Some{to}), off_partners(r, k), y)))

def lift_fits(+timer: U32, +item: Nat, +ps: +List<B.Partner>, +i: Nat, +k: Nat, +g: Nat, +o: Yes(off(k, Some{i})), y: Yes(off_partners(ps, k))) -> Yes(fits(Some{i}, G.Lift{timer, item, ps}, k, g)):
  R.and_i(off_partners(ps, k), Bool.or(off(k, Some{i}), False{}), y, plain(i, k, o))

def kept_fits(+timer: U32, +item: Nat, +ss: +List<B.Stat>, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, +i: Nat, +k: Nat, +g: Nat, +o: Yes(off(k, Some{i})), +y: Yes(off_stats(ss, k))) -> Yes(fits(Some{i}, G.Lift{timer, item, B.ranks(B.kept(ss, a, b))}, k, g)):
  lift_fits(timer, item, B.ranks(B.kept(ss, a, b)), i, k, g, o, ranks_go_off(B.kept(ss, a, b), B.kept(ss, a, b), k, kept_off(ss, a, b, k, y)))

# A block other than k gives an item to an unloader.
def less_one_fits(c: Maybe<&2, G.Cell>, +item: Nat, +from: Nat, +k: Nat, +g: Nat, +o: Yes(off(k, Some{from})), +y: Yes(fits_at(Some{from}, c, k, g))) -> Yes(fits_at(Some{from}, G.less_one(c, item), k, g)):
  match c:
    case Some{G.Craft{+m, +held, +p, +turn}}:
      other(m, G.less_at(held, item), p, turn, from, k, g, o, R.and_l(Nat.is_eq(G.makes_of(m), g), own(Some{from}, G.Craft{m, held, p, turn}, k, g), y))
    case Some{G.Tray{last, count, full, cool, warm, turn}}:
      y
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

def lifted_good(got: Maybe<&2, G.Work>, +from: Nat, +to: Nat, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +w: G.Work, +i: Nat, +k: Nat, +g: Nat, +o: Yes(off(k, Some{i})), +a: Yes(off(k, Some{from})), +b: Yes(off_stats(ss, k)), +y: Fit(w, k, g),
    +z: Yes(ok_work(got, k, g))) -> Yes(ok(G.lifted(got, from, to, item, ss, now, full, w), i, k, g)):
  match got:
    case None{}:
      moved(G.Lift{M.lower(now, full), item, B.ranks(B.kept(ss, None{}, None{}))}, G.lose(w), i, k, g, lose_good(w, k, g, y), kept_fits(M.lower(now, full), item, ss, None{}, None{}, i, k, g, o, b))
    case Some{+v}:
      +c = {G.less_one(G.cell_at(G.cells_of(v), Some{from}), item) : Maybe<&2, G.Cell>}
      moved(G.Lift{(now - full : U32), item, B.ranks(B.kept(ss, Some{from}, Some{to}))}, G.stored(c, False{}, Some{from}, v), i, k, g,
        stored_good(c, False{}, Some{from}, v, k, g, z, less_one_fits(G.cell_at(G.cells_of(v), Some{from}), item, from, k, g, a, seen(G.cells_of(v), Some{from}, k, g, z))),
        kept_fits((now - full : U32), item, ss, Some{from}, Some{to}, i, k, g, o, b))

def moving_good(yes: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +c: Yes(off(k, Some{to})),
    +a: Yes(off(k, Some{from})), +b: Yes(off_stats(ss, k)), +y: Fit(w, k, g)) -> Yes(ok(G.moving(yes, to, dir, from, item, ss, now, full, parts, t, i, w), i, k, g)):
  match yes:
    case True{}:
      lifted_good(G.give(parts, t, Some{to}, dir, B.plain(i), item, w), from, to, item, ss, now, full, w, i, k, g, o, a, b, y, give_good(parts, t, Some{to}, dir, B.plain(i), item, w, k, g, lo, safe_off(Some{to}, item, k, g, c), y))
    case False{}:
      moved(G.Lift{M.lower(now, full), item, B.ranks(B.kept(ss, None{}, None{}))}, w, i, k, g, y, kept_fits(M.lower(now, full), item, ss, None{}, None{}, i, k, g, o, b))

def move_good(to: Maybe<&2, B.Stat>, from: Maybe<&2, B.Stat>, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +c: Yes(off_maybe(to, k)),
    +a: Yes(off_maybe(from, k)), +b: Yes(off_stats(ss, k)), +y: Fit(w, k, g)) -> Yes(ok(G.move(to, from, item, ss, now, full, parts, t, i, w), i, k, g)):
  match to from:
    case Some{B.Stat{+tk, +td, tu, +tl, tg, tt}} Some{B.Stat{+fk, fd, fu, +fl, fg, +ft}}:
      moving_good(Bool.or(Bool.not(Nat.is_eq(fl, tl)), Bool.not(ft)), tk, td, fk, item, ss, now, full, parts, t, i, w, k, g, lo, o, c, a, b, y)
    case None{} from:
      moved(G.Lift{M.lower(now, full), item, B.ranks(B.kept(ss, None{}, None{}))}, w, i, k, g, y, kept_fits(M.lower(now, full), item, ss, None{}, None{}, i, k, g, o, b))
    case Some{B.Stat{tk, td, tu, tl, tg, tt}} None{}:
      moved(G.Lift{M.lower(now, full), item, B.ranks(B.kept(ss, None{}, None{}))}, w, i, k, g, y, kept_fits(M.lower(now, full), item, ss, None{}, None{}, i, k, g, o, b))

def act_good(c: Maybe<&2, G.Chosen>, +gr: G.Grain, +now: U32, +full: U32, +last: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +a: Yes(off_partners(ps, k)),
    +b: Yes(off_chosen(c, k)), +y: Fit(w, k, g)) -> Yes(ok(G.act(c, gr, now, full, last, ps, parts, t, i, w), i, k, g)):
  match c:
    case None{}:
      moved(G.Lift{M.lower(now, full), last, ps}, w, i, k, g, y, lift_fits(M.lower(now, full), last, ps, i, k, g, o, a))
    case Some{G.Chosen{+item, +ss}}:
      +so = {G.sort(G.full_of(gr), B.bump(ss), Nil{}) : +List<B.Stat>}
      +z = {sort_off(G.full_of(gr), B.bump(ss), Nil{}, k, bump_off(ss, k, b), {==}) : Yes(off_stats(so, k))}
      move_good(B.first_taker(so), B.last_giver(so), item, so, now, full, parts, t, i, w, k, g, lo, o, taker_off(so, k, z), giver_off(so, k, z), z, y)

def lifting_good(few: Bool, wait: Bool, +set: Maybe<&2, Nat>, +kinds: Nat, +gr: G.Grain, +timer: U32, +now: U32, +full: U32, +last: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)),
    +o: Yes(off(k, Some{i})), +a: Yes(off_partners(ps, k)), +y: Fit(w, k, g)) -> Yes(ok(G.lifting(few, wait, set, kinds, gr, timer, now, full, last, ps, parts, t, i, w), i, k, g)):
  match few wait:
    case True{} wait:
      moved(G.Lift{timer, last, ps}, w, i, k, g, y, lift_fits(timer, last, ps, i, k, g, o, a))
    case False{} True{}:
      moved(G.Lift{now, last, ps}, w, i, k, g, y, lift_fits(now, last, ps, i, k, g, o, a))
    case False{} False{}:
      act_good(G.choose(set, last, kinds, ps, parts, G.cells_of(w), i, gr), gr, now, full, last, ps, parts, t, i, w, k, g, lo, o, a, choose_off(set, last, kinds, ps, parts, G.cells_of(w), i, gr, k, a), y)

# ---- Plastanium conveyors ----

def tray_plain(+last: Maybe<&2, Nat>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +w: G.Work, +i: Nat, +k: Nat, +g: Nat, +o: Yes(off(k, Some{i})), +y: Fit(w, k, g)) -> Yes(ok(G.Moved{G.Tray{last, count, full, cool, warm, turn}, w}, i, k, g)):
  moved(G.Tray{last, count, full, cool, warm, turn}, w, i, k, g, y, plain(i, k, o))

def tray_done_good(done: Bool, +j: Nat, +v: G.Work, more: Nat -> G.Work -> G.Moved, +i: Nat, +k: Nat, +g: Nat, +o: Yes(off(k, Some{i})), +y: Fit(v, k, g), z: Yes(ok(more(j, v), i, k, g))) -> Yes(ok(G.tray_done(done, j, v, more), i, k, g)):
  match done:
    case True{}:
      tray_plain(None{}, 0n, False{}, 0n, 0n, j, v, i, k, g, o, y)
    case False{}:
      z

def poured_good(out: Maybe<&2, G.Sent>, +last: Maybe<&2, Nat>, +count: Nat, +turn: Nat, +w: G.Work, more: Nat -> G.Work -> G.Moved, +i: Nat, +k: Nat, +g: Nat, +o: Yes(off(k, Some{i})), +y: Fit(w, k, g), +z: Yes(ok_sent(out, k, g)),
    f: @+j:Nat -> @+v:G.Work -> Fit(v, k, g) -> Yes(ok(more(j, v), i, k, g))) -> Yes(ok(G.poured(out, last, count, turn, w, more), i, k, g)):
  match out:
    case None{}:
      tray_plain(last, count, True{}, 0n, 0n, turn, w, i, k, g, o, y)
    case Some{G.Sent{+j, item, +v}}:
      tray_done_good(Nat.is_eq(count, 1n), j, v, more, i, k, g, o, z, f(j, v, z))

def pour_out_good(fuel: Nat, +last: Maybe<&2, Nat>, +count: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, Some{i})), +a: Yes(off_ways(near, k)),
    +y: Fit(w, k, g)) -> Yes(ok(G.pour_out(fuel, last, count, turn, parts, t, i, near, w), i, k, g)):
  match fuel:
    case 0n:
      tray_plain(last, count, True{}, 0n, 0n, turn, w, i, k, g, o, y)
    case 1n++p:
      poured_good(G.unload(parts, t, i, near, turn, G.tray_offer(last), w), last, count, turn, w, j => v => G.pour_out(p, last, Nat.sub(count, 1n), j, parts, t, i, near, v), i, k, g, o, y,
        unload_good(parts, t, i, near, turn, G.tray_offer(last), w, k, g, lo, y, fair_off(near, G.tray_offer(last), k, g, a)),
        +j => +v => +z => pour_out_good(p, last, Nat.sub(count, 1n), j, parts, t, i, near, v, k, g, lo, o, a, z))

def pass_to_good(front: Maybe<&2, Nat>, part: Maybe<&2, G.Part>, cell: Maybe<&2, G.Cell>, +last: Maybe<&2, Nat>, +count: Nat, +warm: Nat, +turn: Nat, +w: G.Work, +i: Nat, +k: Nat, +g: Nat, +o: Yes(off(k, Some{i})), +a: Yes(off(k, front)), +y: Fit(w, k, g)) ->
    Yes(ok(G.pass_to(front, part, cell, last, count, warm, turn, w), i, k, g)):
  match front:
    case None{}:
      tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
    case Some{+j}:
      match part:
        case Some{G.Stack{d2, f2, n2}}:
          match cell:
            case Some{G.Tray{l2, +c2, True{}, cool2, warm2, +t2}}:
              tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
            case Some{G.Tray{l2, +c2, False{}, cool2, warm2, +t2}}:
              +c = {G.Tray{last, Nat.add(c2, count), True{}, 16n, 0n, t2} : G.Cell}
              tray_plain(last, 0n, False{}, 30n, 15n, turn, G.put(j, c, False{}, w), i, k, g, o, put_good(j, c, False{}, w, k, g, y, plain(j, k, a)))
            case None{}:
              tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
            case Some{G.Belt{+load, +low, +nap}}:
              tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
            case Some{G.Craft{+mk, +hd, +pg, +tn}}:
              tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
            case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
              tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
            case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
              tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
            case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
              tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
            case Some{G.Flips{+e1, +n1, +w1, +s1}}:
              tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
            case Some{G.Lift{+tm, +ls, +pp}}:
              tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
            case Some{G.Still{}}:
              tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
        case None{}:
          tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
        case Some{G.Hub{+nr}}:
          tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
        case Some{G.Cross{+nr}}:
          tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
        case Some{G.Gate{+kd, +it, +nr}}:
          tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
        case Some{G.Sink{+gl}}:
          tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
        case Some{G.Fixed{}}:
          tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)

def pass_on_good(go: Bool, +front: Maybe<&2, Nat>, +last: Maybe<&2, Nat>, +count: Nat, +warm: Nat, +turn: Nat, +parts: +List<G.Part>, +w: G.Work, +i: Nat, +k: Nat, +g: Nat, +o: Yes(off(k, Some{i})), +a: Yes(off(k, front)), +y: Fit(w, k, g)) ->
    Yes(ok(G.pass_on(go, front, last, count, warm, turn, parts, w), i, k, g)):
  match go:
    case False{}:
      tray_plain(last, count, True{}, 0n, warm, turn, w, i, k, g, o, y)
    case True{}:
      pass_to_good(front, G.part_at(parts, front), G.cell_at(G.cells_of(w), front), last, count, warm, turn, w, i, k, g, o, a, y)

def hauling_good(go: Bool, dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, Nat>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)),
    +o: Yes(off(k, Some{i})), +a: Yes(off(k, front)), +b: Yes(off_ways(near, k)), +y: Fit(w, k, g)) -> Yes(ok(G.hauling(go, dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w), i, k, g)):
  match go dock:
    case False{} dock:
      tray_plain(last, count, full, cool, warm, turn, w, i, k, g, o, y)
    case True{} B.Unloads{}:
      pour_out_good(count, last, count, turn, parts, t, i, near, w, k, g, lo, o, b, y)
    case True{} B.Loads{}:
      pass_on_good(Nat.is_lt(9n, count), front, last, count, warm, turn, parts, w, i, k, g, o, a, y)
    case True{} B.Hauls{}:
      pass_on_good(True{}, front, last, count, warm, turn, parts, w, i, k, g, o, a, y)

# ---- One update of any block ----

def belt_ok(+c: G.Cell, +i: Nat, +k: Nat, +g: Nat, +h: Yes(fits(Some{i}, c, k, g)), e: {waits(c, g) == False{} : Bool}) -> Yes(off(k, Some{i})):
  only_off(off(k, Some{i}), (%e : Yes(Bool.or(off(k, Some{i}), _)) R.and_r(fine(c, k, g), own(Some{i}, c, k, g), h)))

def update_good(part: Maybe<&2, G.Part>, c: G.Cell, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +a: Yes(avoids_at(part, k)), +h: Yes(fits(Some{i}, c, k, g)), +y: Fit(w, k, g)) ->
    Yes(ok(G.update(part, c, parts, t, i, w), i, k, g)):
  match part:
    case None{}:
      moved(c, w, i, k, g, y, h)
    case Some{G.Track{+speed, armored, +rot, +front, +aligned}}:
      match c:
        case G.Belt{+load, +low, +nap}:
          roll_good(load, nap, speed, G.limit(aligned, front, G.cells_of(w)), parts, t, B.Lane{i, front, rot}, w, i, k, g, belt_ok(G.Belt{load, low, nap}, i, k, g, h, {==}), lo, a, y)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, i, k, g, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, i, k, g, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, i, k, g, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, i, k, g, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, g, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, i, k, g, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, i, k, g, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, g, y, h)
    case Some{G.Oven{+powered, +late, +gain, +full, +near}}:
      match c:
        case G.Craft{+m, +held, +p, +turn}:
          +b = {Bool.and(powered, Bool.and(Bool.or(Bool.not(late), B.warm_of(t)), G.has_room(m, G.nth0(held, G.makes_of(m))))) : Bool}
          +r = {Bool.and(b, G.affords(held, G.needs_of(m))) : Bool}
          +cell = {G.Craft{m, held, p, turn} : G.Cell}
          dump_good(B.fire_of(t), parts, t, i, near, G.cook(r, m, held, p, turn, gain, full, parts, t, i, near, w), k, g, lo,
            cook_good(r, m, held, p, turn, gain, full, parts, t, i, near, w, k, g, lo, h, y, not_ready(b, m, held, p, turn, i, k, g, R.and_r(fine(cell, k, g), own(Some{i}, cell, k, g), h))))
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, i, k, g, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, i, k, g, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, i, k, g, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, i, k, g, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, g, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, i, k, g, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, i, k, g, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, g, y, h)
    case Some{G.Hub{+near}}:
      match c:
        case G.Held{+held, +from, +gate, +age, +turns}:
          hub_good(held, from, gate, age, turns, parts, t, i, near, w, k, g, lo, belt_ok(G.Held{held, from, gate, age, turns}, i, k, g, h, {==}), a, y)
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, i, k, g, y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, i, k, g, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, i, k, g, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, i, k, g, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, g, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, i, k, g, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, i, k, g, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, g, y, h)
    case Some{G.Cross{+near}}:
      match c:
        case G.Lanes{+sn, +e, +n, +w2, +s}:
          cross_good(e, n, w2, s, parts, t, i, near, w, k, g, lo, belt_ok(G.Lanes{sn, e, n, w2, s}, i, k, g, h, {==}), a, y)
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, i, k, g, y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, i, k, g, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, i, k, g, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, i, k, g, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, g, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, i, k, g, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, i, k, g, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, g, y, h)
    case Some{G.Span{+phase, +powered, +to, +open, +near}}:
      match c:
        case G.Stock{+held, +take, +turn, +buffer, +count, +had}:
          span_good(to, phase, powered, open, near, held, take, turn, buffer, count, had, parts, t, i, w, k, g, lo, belt_ok(G.Stock{held, take, turn, buffer, count, had}, i, k, g, h, {==}), a, y)
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, i, k, g, y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, i, k, g, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, i, k, g, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, i, k, g, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, g, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, i, k, g, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, i, k, g, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, g, y, h)
    case Some{G.Lifter{+set, +kinds, +grain, +unit, +full}}:
      match c:
        case G.Lift{+timer, +last, +ps}:
          +now = {(timer + unit : U32) : U32}
          lifting_good(Nat.is_lt(List.length(&2, B.Partner, ps), 2n), U32.is_lt(now, full), set, kinds, grain, timer, now, full, last, ps, parts, t, i, w, k, g, lo, belt_ok(G.Lift{timer, last, ps}, i, k, g, h, {==}),
            R.and_l(off_partners(ps, k), Bool.or(off(k, Some{i}), False{}), h), y)
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, i, k, g, y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, i, k, g, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, i, k, g, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, i, k, g, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, i, k, g, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, g, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, i, k, g, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, g, y, h)
    case Some{G.Stack{+dock, +front, +near}}:
      match c:
        case G.Tray{+last, +count, +full, +cool, +warm, +turn}:
          hauling_good(Bool.and(full, Nat.is_eq(Nat.sub(cool, 1n), 0n)), dock, front, near, last, count, full, Nat.sub(cool, 1n), Nat.sub(warm, 1n), turn, parts, t, i, w, k, g, lo, belt_ok(G.Tray{last, count, full, cool, warm, turn}, i, k, g, h, {==}),
            R.and_l(off(k, front), off_ways(near, k), a), R.and_r(off(k, front), off_ways(near, k), a), y)
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, i, k, g, y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, i, k, g, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, i, k, g, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, i, k, g, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, i, k, g, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, i, k, g, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, i, k, g, y, h)
        case G.Still{}:
          moved(G.Still{}, w, i, k, g, y, h)
    case None{}:
      moved(c, w, i, k, g, y, h)
    case Some{G.Gate{+kd, +it, +nr}}:
      moved(c, w, i, k, g, y, h)
    case Some{G.Sink{+gl}}:
      moved(c, w, i, k, g, y, h)
    case Some{G.Fixed{}}:
      moved(c, w, i, k, g, y, h)

# ---- A tick ----

def requeue_good(gone: Bool, +c: G.Cell, +i: Nat, w: G.Work, +k: Nat, +g: Nat, +h: Yes(fits(Some{i}, c, k, g)), +y: Fit(w, k, g)) -> Fit(G.requeue(gone, c, i, w), k, g):
  match gone w:
    case True{} G.Work{+cells, done, todo, sold, wrong, lost}:
      good_set(cells, i, c, k, g, y, h)
    case False{} G.Work{+cells, done, todo, sold, wrong, lost}:
      good_set(cells, i, c, k, g, y, h)

def settle_good(+i: Nat, r: G.Moved, +k: Nat, +g: Nat, +z: Yes(ok(r, i, k, g))) -> Fit(G.settle(i, r), k, g):
  match r:
    case G.Moved{+c, +w}:
      requeue_good(G.cell_asleep(c), c, i, w, k, g, R.and_r(good(G.cells_of(w), k, g), fits(Some{i}, c, k, g), z), R.and_l(good(G.cells_of(w), k, g), fits(Some{i}, c, k, g), z))

def visit_good(cell: Maybe<&2, G.Cell>, +part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +a: Yes(avoids_at(part, k)), +h: Yes(fits_at(Some{i}, cell, k, g)), +y: Fit(w, k, g)) ->
    Fit(G.visit(cell, part, parts, t, i, w), k, g):
  match cell w:
    case None{} G.Work{cells, done, todo, sold, wrong, lost}:
      y
    case Some{+c} +w:
      settle_good(i, G.update(part, c, parts, t, i, w), k, g, update_good(part, c, parts, t, i, w, k, g, lo, a, h, y))

def run_good(fuel: Nat, +parts: +List<G.Part>, +t: B.Tick, w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +y: Fit(w, k, g)) -> Fit(G.run(fuel, parts, t, w), k, g):
  match fuel w:
    case 0n G.Work{cells, done, Nil{}, sold, wrong, lost}:
      y
    case 0n G.Work{cells, done, Con{i, r}, sold, wrong, lost}:
      y
    case 1n+f G.Work{cells, done, Nil{}, sold, wrong, lost}:
      y
    case 1n+f G.Work{+cells, +done, Con{+i, +r}, +sold, +wrong, +lost}:
      +v = {G.Work{cells, done, r, sold, wrong, lost} : G.Work}
      run_good(f, parts, t, G.visit(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, v), k, g, lo,
        visit_good(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, v, k, g, lo, lone_at(parts, i, k, lo), seen_at(cells, i, k, g, y), y))

def ok_fill(f: G.Fill, +k: Nat, +g: Nat) -> Bool:
  match f:
    case G.Fill{level, count, w}:
      good(G.cells_of(w), k, g)

def fed_good(took: Maybe<&2, G.Work>, +level: Nat, +unit: Nat, +count: Nat, +w: G.Work, +k: Nat, +g: Nat, y: Fit(w, k, g), z: Yes(ok_work(took, k, g))) -> Yes(ok_fill(G.fed(took, level, unit, count, w), k, g)):
  match took:
    case Some{v}:
      z
    case None{}:
      y

def fill_go_good(n: Nat, +parts: +List<G.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: Nat, f: G.Fill, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, entry)), +y: Yes(ok_fill(f, k, g))) ->
    Yes(ok_fill(G.fill.go(n, parts, t, entry, dir, back, unit, item, f), k, g)):
  match n f:
    case 0n f:
      y
    case 1n+p G.Fill{+level, +count, +w}:
      +got = {G.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w) : Maybe<&2, G.Work>}
      fill_go_good(p, parts, t, entry, dir, back, unit, item, G.fed(got, level, unit, count, w), k, g, lo, o,
        fed_good(got, level, unit, count, w, k, g, y, ripe_good(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w, k, g, lo, safe_off(entry, item, k, g, o), y)))

def capped_good(+unit: Nat, f: G.Fill, +k: Nat, +g: Nat, y: Yes(ok_fill(f, k, g))) -> Yes(ok_fill(G.capped(unit, f), k, g)):
  match f:
    case G.Fill{level, count, w}:
      y

def entry_of(f: G.Feed) -> Maybe<&2, Nat>:
  match f:
    case G.Feed{entry, dir, back, item, rate}:
      entry

def fill_good(f: G.Feed, +parts: +List<G.Part>, +t: B.Tick, +level: Nat, +w: G.Work, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off(k, entry_of(f))), +y: Fit(w, k, g)) -> Yes(ok_fill(G.fill(f, parts, t, level, w), k, g)):
  match f:
    case G.Feed{+entry, +dir, +back, +item, +rate}:
      +f0 = {G.Fill{Nat.add(Rate.num(rate), level), 0n, w} : G.Fill}
      capped_good(Rate.den(rate), G.fill.go(6n, parts, t, entry, dir, back, Rate.den(rate), item, f0), k, g, fill_go_good(6n, parts, t, entry, dir, back, Rate.den(rate), item, f0, k, g, lo, o, y))

def absorb_good(f: G.Fill, acc: G.Pour, +k: Nat, +g: Nat, y: Yes(ok_fill(f, k, g))) -> Fit(G.work_of(G.absorb(f, acc)), k, g):
  match f acc:
    case G.Fill{level, count, w} G.Pour{levels, old}:
      y

def feed_first(f: G.Feed, +r: +List<G.Feed>, +k: Nat, +y: Yes(off_feeds(f <> r, k))) -> Yes(off(k, entry_of(f))):
  match f:
    case G.Feed{+entry, dir, back, item, rate}:
      R.and_l(off(k, entry), off_feeds(r, k), y)

def feed_rest(f: G.Feed, +r: +List<G.Feed>, +k: Nat, +y: Yes(off_feeds(f <> r, k))) -> Yes(off_feeds(r, k)):
  match f:
    case G.Feed{+entry, dir, back, item, rate}:
      R.and_r(off(k, entry), off_feeds(r, k), y)

def pour_good(fs: +List<G.Feed>, +parts: +List<G.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: G.Pour, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +o: Yes(off_feeds(fs, k)), +y: Fit(G.work_of(acc), k, g)) -> Fit(G.work_of(G.pour(fs, parts, t, levels, acc)), k, g):
  match fs:
    case Nil{}:
      y
    case Con{+f, +r}:
      +z = {G.fill(f, parts, t, P.head0(levels), G.work_of(acc)) : G.Fill}
      pour_good(r, parts, t, P.tail0(levels), G.absorb(z, acc), k, g, lo, feed_rest(f, r, k, o), absorb_good(z, acc, k, g, fill_good(f, parts, t, P.head0(levels), G.work_of(acc), k, g, lo, feed_first(f, r, k, o), y)))

def ran_good(+parts: +List<G.Part>, +t: B.Tick, p: G.Pour, +k: Nat, +g: Nat, +lo: Yes(lone(parts, k)), +y: Fit(G.work_of(p), k, g)) -> Fit(G.work_of(G.ran(parts, t, p)), k, g):
  match p:
    case G.Pour{levels, +w}:
      run_good(Nat.mul(4n, List.length(&2, G.Part, parts)), parts, t, w, k, g, lo, y)

def state_cells(s: G.State) -> +List<G.Cell>:
  match s:
    case G.State{cells, order, levels, clock, warm, fault}:
      cells

def after_state(r: G.After) -> G.State:
  match r:
    case G.After{s, sold}:
      s

def close_good(p: G.Pour, +clock: Nat, +fault: Bool, +k: Nat, +g: Nat, y: Fit(G.work_of(p), k, g)) -> Yes(good(state_cells(after_state(G.close(p, clock, fault))), k, g)):
  match p:
    case G.Pour{levels, G.Work{cells, done, todo, sold, wrong, lost}}:
      y

# k isn't handed anything but products: by no part, and by no feed.
def alone(m: G.Plant, +k: Nat) -> Bool:
  match m:
    case G.Plant{parts, feeds, gauge}:
      Bool.and(lone(parts, k), off_feeds(feeds, k))

def tick_good(m: G.Plant, s: G.State, +k: Nat, +g: Nat, +lo: Yes(alone(m, k)), +y: Yes(good(state_cells(s), k, g))) -> Yes(good(state_cells(after_state(G.tick(m, s))), k, g)):
  match m s:
    case G.Plant{+parts, +feeds, gauge} G.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +t = {B.tick_of(B.later(clock), warm) : B.Tick}
      +l = {R.and_l(lone(parts, k), off_feeds(feeds, k), lo) : Yes(lone(parts, k))}
      +p = {G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}}) : G.Pour}
      close_good(G.ran(parts, t, p), B.later(clock), fault, k, g, ran_good(parts, t, p, k, g, l, pour_good(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}}, k, g, l, R.and_r(lone(parts, k), off_feeds(feeds, k), lo), y)))

def loaded_off(fs: +List<G.Feed>, +bs: +List<Bool>, +k: Nat, +y: Yes(off_feeds(fs, k))) -> Yes(off_feeds(L.loaded(fs, bs), k)):
  match fs:
    case Nil{}:
      {==}
    case Con{G.Feed{+entry, dir, back, item, rate}, +r}:
      R.and_i(off(k, entry), off_feeds(L.loaded(r, S.tail_bool(bs)), k), R.and_l(off(k, entry), off_feeds(r, k), y), loaded_off(r, S.tail_bool(bs), k, R.and_r(off(k, entry), off_feeds(r, k), y)))

def after_good(+m: G.Plant, r: G.After, +k: Nat, +g: Nat, y: Yes(good(state_cells(after_state(r)), k, g))) -> Yes(good(state_cells(L.live_state(G.after(m, r))), k, g)):
  match r:
    case G.After{s, sold}:
      y

# THE MACHINE THAT IS LEFT ALONE. Whatever the inlets bring in a tick (h), it
# still lacks something afterwards and hasn't begun a craft.
law step_good:
  for m: G.Plant
  for h: S.Haul
  for +s: G.State
  for +k: Nat
  for +g: Nat
  for +lo: Yes(alone(m, k))
  for +y: Yes(good(state_cells(s), k, g))
  Yes(good(state_cells(L.after(m, h, s)), k, g))

def step_good(m, h, s, k, g, lo, y):
  match m h:
    case G.Plant{+parts, +feeds, +gauge} S.Haul{+bs}:
      +m2 = {G.Plant{parts, L.loaded(feeds, bs), gauge} : G.Plant}
      after_good(m2, G.tick(m2, s), k, g, tick_good(m2, s, k, g,
        R.and_i(lone(parts, k), off_feeds(L.loaded(feeds, bs), k), R.and_l(lone(parts, k), off_feeds(feeds, k), lo), loaded_off(feeds, bs, k, R.and_r(lone(parts, k), off_feeds(feeds, k), lo))), y))
