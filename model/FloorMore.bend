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

# WHAT OTHERS DO TO A MACHINE. Unless it is an unloader's, another block's update
# leaves machine j, which holds none of the product, as far in its craft as it was, with at
# least what it held. The walk through all updates is that of FloorFine.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# j: the machine watched. mk: its kind. held, p: what it held, and its progress. go: the product.
type Watch is Data:
  Watch{j: Nat, mk: G.Maker, held: +List<Nat>, p: U32, go: Nat}

def place(k: Watch) -> Nat:
  match k:
    case Watch{j, mk, held, p, go}:
      j

# As much as old of everything.
def covers(held: +List<Nat>, old: +List<Nat>) -> Bool:
  match held old:
    case Con{x, r} Con{y, s}:
      Bool.and(Nat.is_le(y, x), covers(r, s))
    case Nil{} Nil{}:
      True{}
    case _ _:
      False{}

def stands(+m: G.Maker, +held: +List<Nat>, q: U32, k: Watch) -> Bool:
  match k:
    case Watch{j, mk, old, p, +go}:
      Bool.and(Bool.and(L.same_maker(m, mk), Bool.not(G.needed(G.nth0(G.needs_of(m), go)))), Bool.and(U32.is_eq(q, p), Bool.and(covers(held, old), Nat.is_eq(G.nth0(held, go), 0n))))

def holds(c: G.Cell, +k: Watch) -> Bool:
  match c:
    case G.Craft{+m, +held, q, turn}:
      stands(m, held, q, k)
    case o:
      False{}

def holds_at(c: Maybe<&2, G.Cell>, +k: Watch) -> Bool:
  match c:
    case None{}:
      False{}
    case Some{d}:
      holds(d, k)

def line(w: G.Work, +k: Watch) -> Bool:
  holds_at(List.get(&2, G.Cell, G.cells_of(w), place(k)), k)

def Fit(+w: G.Work, +k: Watch) -> Data:
  Yes(line(w, k))

def apart(me: Maybe<&2, Nat>, +k: Watch) -> Bool:
  match me:
    case None{}:
      True{}
    case Some{i}:
      Bool.not(Nat.is_eq(i, place(k)))

def fits(+me: Maybe<&2, Nat>, c: G.Cell, +k: Watch) -> Bool:
  Bool.or(apart(me, k), holds(c, k))

def fits_at(+me: Maybe<&2, Nat>, c: Maybe<&2, G.Cell>, +k: Watch) -> Bool:
  match c:
    case None{}:
      True{}
    case Some{d}:
      Bool.or(apart(me, k), holds(d, k))

def is_lift(p: Maybe<&2, G.Part>) -> Bool:
  match p:
    case Some{G.Lifter{item, kinds, grain, unit, full}}:
      True{}
    case o:
      False{}

def okay(+me: Maybe<&2, Nat>, +k: Watch, +c: G.Cell, +n: Yes(apart(me, k))) -> Yes(fits(me, c, k)):
  T.or_l(apart(me, k), holds(c, k), n)

# A cell that isn't a machine's isn't the watched one.
def off(+me: Maybe<&2, Nat>, +c: G.Cell, +k: Watch, z: {holds(c, k) == False{} : Bool}, y: Yes(fits(me, c, k))) -> Yes(apart(me, k)):
  T.either(apart(me, k), holds(c, k), Yes(apart(me, k)), y, a => a, b => Empty.absurd(Yes(apart(me, k)), M.clash(Equal.trans(Bool, False{}, holds(c, k), True{}, Equal.sym(Bool, holds(c, k), False{}, z), b))))

def some_holds(c: Maybe<&2, G.Cell>, +k: Watch, +me: Maybe<&2, Nat>, y: Yes(holds_at(c, k))) -> Yes(fits_at(me, c, k)):
  match c:
    case None{}:
      {==}
    case Some{+d}:
      T.or_r(apart(me, k), holds(d, k), y)

def far_fits(c: Maybe<&2, G.Cell>, +k: Watch, +me: Maybe<&2, Nat>, y: Yes(apart(me, k))) -> Yes(fits_at(me, c, k)):
  match c:
    case None{}:
      {==}
    case Some{+d}:
      T.or_l(apart(me, k), holds(d, k), y)

def seen_go(b: Bool, +cs: +List<G.Cell>, +i: Nat, +k: Watch, +e: {Nat.is_eq(i, place(k)) == b : Bool}, +y: Yes(holds_at(List.get(&2, G.Cell, cs, place(k)), k))) -> Yes(fits_at(Some{i}, List.get(&2, G.Cell, cs, i), k)):
  match b:
    case True{}:
      some_holds(List.get(&2, G.Cell, cs, i), k, Some{i}, (%Equal.sym(Nat, i, place(k), A.eq_of_is_eq(i, place(k), e)) : Yes(holds_at(List.get(&2, G.Cell, cs, _), k)); y))
    case False{}:
      far_fits(List.get(&2, G.Cell, cs, i), k, Some{i}, (%Equal.sym(Bool, Nat.is_eq(i, place(k)), False{}, e) : Yes(Bool.not(_)); {==}))

def seen_at(+cs: +List<G.Cell>, +i: Nat, +k: Watch, +y: Yes(holds_at(List.get(&2, G.Cell, cs, place(k)), k))) -> Yes(fits_at(Some{i}, List.get(&2, G.Cell, cs, i), k)):
  seen_go(Nat.is_eq(i, place(k)), cs, i, k, {==}, y)

def seen(+cs: +List<G.Cell>, i: Maybe<&2, Nat>, +k: Watch, y: Yes(holds_at(List.get(&2, G.Cell, cs, place(k)), k))) -> Yes(fits_at(i, G.cell_at(cs, i), k)):
  match i:
    case None{}:
      {==}
    case Some{+j}:
      seen_at(cs, j, k, y)

def set_line(cs: +List<G.Cell>, i: Nat, j: Nat, +k: Watch, +c: G.Cell, y: Yes(holds_at(List.get(&2, G.Cell, cs, j), k)), f: Yes(Bool.or(Bool.not(Nat.is_eq(i, j)), holds(c, k)))) -> Yes(holds_at(List.get(&2, G.Cell, List.set(&2, G.Cell, cs, i, c), j), k)):
  match cs i j:
    case Nil{} i j:
      y
    case Con{d, r} 0n 0n:
      f
    case Con{d, r} 0n 1n+q:
      y
    case Con{d, r} 1n+p 0n:
      y
    case Con{d, r} 1n+p 1n+q:
      set_line(r, p, q, k, c, y, f)

def set_clean(+cs: +List<G.Cell>, +i: Nat, +k: Watch, +c: G.Cell, +y: Yes(holds_at(List.get(&2, G.Cell, cs, place(k)), k)), +f: Yes(fits(Some{i}, c, k))) -> Yes(holds_at(List.get(&2, G.Cell, List.set(&2, G.Cell, cs, i, c), place(k)), k)):
  set_line(cs, i, place(k), k, c, y, f)

# ---- One item more ----

def covers_more(held: +List<Nat>, old: +List<Nat>, i: Nat, +y: Yes(covers(held, old))) -> Yes(covers(G.more_at(held, i), old)):
  match held old i:
    case Nil{} old i:
      y
    case Con{+x, +r} Nil{} +i:
      Empty.absurd(Yes(covers(G.more_at(x <> r, i), Nil{})), M.clash(y))
    case Con{+x, +r} Con{+z, +s} 0n:
      R.and_i(Nat.is_le(z, 1n+x), covers(r, s), A.le_trans(z, x, 1n+x, R.and_l(Nat.is_le(z, x), covers(r, s), y), A.le_succ(x)), R.and_r(Nat.is_le(z, x), covers(r, s), y))
    case Con{+x, +r} Con{+z, +s} 1n+p:
      R.and_i(Nat.is_le(z, x), covers(G.more_at(r, p), s), R.and_l(Nat.is_le(z, x), covers(r, s), y), covers_more(r, s, p, R.and_r(Nat.is_le(z, x), covers(r, s), y)))

def other_more(held: +List<Nat>, i: Nat, g: Nat, n: Yes(Bool.not(Nat.is_eq(i, g)))) -> {G.nth0(G.more_at(held, i), g) == G.nth0(held, g) : Nat}:
  match held i g:
    case Nil{} i g:
      {==}
    case Con{x, r} 0n 0n:
      Empty.absurd({1n+x == x : Nat}, M.clash(n))
    case Con{x, r} 0n 1n+q:
      {==}
    case Con{x, r} 1n+p 0n:
      {==}
    case Con{x, r} 1n+p 1n+q:
      other_more(r, p, q, n)

# What a machine needs isn't what it makes.
def unlike(b: Bool, +m: G.Maker, +i: Nat, +g: Nat, +e: {Nat.is_eq(i, g) == b : Bool}, +a: Yes(G.needed(G.nth0(G.needs_of(m), i))), +n: Yes(Bool.not(G.needed(G.nth0(G.needs_of(m), g))))) -> Yes(Bool.not(b)):
  match b:
    case True{}:
      Empty.absurd(Yes(False{}), R.not_both(G.needed(G.nth0(G.needs_of(m), g)), (%A.eq_of_is_eq(i, g, e) : Yes(G.needed(G.nth0(G.needs_of(m), _))); a), n))
    case False{}:
      {==}

def stands_more(+m: G.Maker, +held: +List<Nat>, +q: U32, k: Watch, +i: Nat, +a: Yes(G.needed(G.nth0(G.needs_of(m), i))), +y: Yes(stands(m, held, q, k))) -> Yes(stands(m, G.more_at(held, i), q, k)):
  match k:
    case Watch{+j, +mk, +old, +p, +go}:
      +n = {Bool.not(G.needed(G.nth0(G.needs_of(m), go))) : Bool}
      +b1 = {Bool.and(L.same_maker(m, mk), n) : Bool}
      +b2 = {U32.is_eq(q, p) : Bool}
      +b3 = {covers(held, old) : Bool}
      +b4 = {Nat.is_eq(G.nth0(held, go), 0n) : Bool}
      +y1 = {R.and_l(b1, Bool.and(b2, Bool.and(b3, b4)), y) : Yes(b1)}
      +y2 = {R.and_r(b1, Bool.and(b2, Bool.and(b3, b4)), y) : Yes(Bool.and(b2, Bool.and(b3, b4)))}
      +y3 = {R.and_r(b2, Bool.and(b3, b4), y2) : Yes(Bool.and(b3, b4))}
      +h2 = {G.more_at(held, i) : +List<Nat>}
      +c4 = {Nat.is_eq(G.nth0(h2, go), 0n) : Bool}
      R.and_i(b1, Bool.and(b2, Bool.and(covers(h2, old), c4)), y1, R.and_i(b2, Bool.and(covers(h2, old), c4), R.and_l(b2, Bool.and(b3, b4), y2), R.and_i(covers(h2, old), c4, covers_more(held, old, i, R.and_l(b3, b4, y3)),
        (%Equal.sym(Nat, G.nth0(h2, go), G.nth0(held, go), other_more(held, i, go, unlike(Nat.is_eq(i, go), m, i, go, {==}, a, R.and_r(L.same_maker(m, mk), n, y1)))) : Yes(Nat.is_eq(_, 0n)); R.and_r(b3, b4, y3)))))

def bake_ok(ok: Bool, +me: Maybe<&2, Nat>, +k: Watch, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +i: Nat, +e: {Bool.and(G.needed(G.nth0(G.needs_of(m), i)), Nat.is_lt(G.nth0(held, i), G.cap_of(m))) == ok : Bool}, +h: Yes(fits(me, G.Craft{m, held, p, turn}, k))) -> Yes(fits_at(me, G.guard(ok, G.Craft{m, G.more_at(held, i), p, turn}), k)):
  match ok:
    case False{}:
      {==}
    case True{}:
      T.either(apart(me, k), stands(m, held, p, k), Yes(fits(me, G.Craft{m, G.more_at(held, i), p, turn}, k)), h, z => T.or_l(apart(me, k), stands(m, G.more_at(held, i), p, k), z),
        z => T.or_r(apart(me, k), stands(m, G.more_at(held, i), p, k), stands_more(m, held, p, k, i, R.and_l(G.needed(G.nth0(G.needs_of(m), i)), Nat.is_lt(G.nth0(held, i), G.cap_of(m)), e), z)))

def lose_ok(w: G.Work, +k: Watch, y: Fit(w, k)) -> Fit(G.lose(w), k):
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      y

def put_ok(+i: Nat, +c: G.Cell, +woke: Bool, w: G.Work, +k: Watch, y: Fit(w, k), f: Yes(fits(Some{i}, c, k))) -> Fit(G.put(i, c, woke, w), k):
  match w:
    case G.Work{+cells, done, todo, sold, wrong, lost}:
      set_clean(cells, i, k, c, y, f)

def stored_ok(got: Maybe<&2, G.Cell>, +woke: Bool, me: Maybe<&2, Nat>, +w: G.Work, +k: Watch, y: Fit(w, k), f: Yes(fits_at(me, got, k))) -> Fit(G.stored(got, woke, me, w), k):
  match got me:
    case None{} me:
      lose_ok(w, k, y)
    case Some{c} None{}:
      lose_ok(w, k, y)
    case Some{+c} Some{+i}:
      put_ok(i, c, woke, w, k, y, f)

def ship_ok(goal: Bool, w: G.Work, +k: Watch, y: Fit(w, k)) -> Fit(G.ship(goal, w), k):
  match goal w:
    case True{} G.Work{cells, done, todo, sold, wrong, lost}:
      y
    case False{} G.Work{cells, done, todo, sold, wrong, lost}:
      y

# ---- Taking in ----

def guard_ok(ok: Bool, +me: Maybe<&2, Nat>, +c: G.Cell, +k: Watch, f: Yes(fits(me, c, k))) -> Yes(fits_at(me, G.guard(ok, c), k)):
  match ok:
    case True{}:
      f
    case False{}:
      {==}

def belted_ok(l: Maybe<&2, G.Load>, +low: U32, +me: Maybe<&2, Nat>, +k: Watch, +n: Yes(apart(me, k))) -> Yes(fits_at(me, G.belted(l, low), k)):
  match l:
    case None{}:
      {==}
    case Some{+v}:
      T.or_l(apart(me, k), False{}, n)

def belt_in_ok(free: Bool, +load: G.Load, +item: Nat, +y: U32, +low: U32, +me: Maybe<&2, Nat>, +k: Watch, +n: Yes(apart(me, k))) -> Yes(fits_at(me, G.belt_in(free, load, item, y, low), k)):
  match free:
    case False{}:
      {==}
    case True{}:
      belted_ok(G.push(load, item, y), low, me, k, n)

def belt_take_ok(e: M.Exit, +armored: Bool, +belt: Bool, +load: G.Load, +item: Nat, +low: U32, +me: Maybe<&2, Nat>, +k: Watch, +n: Yes(apart(me, k))) -> Yes(fits_at(me, G.belt_take(e, armored, belt, load, item, low), k)):
  match e:
    case M.Into{i, +side}:
      belt_in_ok(Bool.and(M.open(low, side), Bool.or(Bool.not(armored), Bool.or(belt, Bool.not(side)))), load, item, M.entry(side), low, me, k, n)
    case M.Wall{}:
      {==}
    case M.Sink{}:
      {==}

def hub_take_ok(held: Maybe<&2, Nat>, +f: B.From, +item: Nat, +turns: +List<Nat>, +me: Maybe<&2, Nat>, +k: Watch, +n: Yes(apart(me, k))) -> Yes(fits_at(me, G.hub_take(held, f, item, turns), k)):
  match held:
    case None{}:
      T.or_l(apart(me, k), False{}, n)
    case Some{i}:
      {==}

def cross_take_ok(+near: B.Four, +sn: Bool, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, dir: Game.Rot, +item: Nat, +tock: Bool, +me: Maybe<&2, Nat>, +k: Watch, +na: Yes(apart(me, k))) ->
    Yes(fits_at(me, G.cross_take(near, sn, e, n, w, s, dir, item, tock), k)):
  match dir:
    case Game.East{}:
      guard_ok(G.lane_ok(e, B.pick4(near, Game.East{})), me, G.Lanes{sn, G.add(e, item, B.fresh_age(sn, tock)), n, w, s}, k, okay(me, k, G.Lanes{sn, G.add(e, item, B.fresh_age(sn, tock)), n, w, s}, na))
    case Game.North{}:
      guard_ok(G.lane_ok(n, B.pick4(near, Game.North{})), me, G.Lanes{sn, e, G.add(n, item, B.fresh_age(sn, tock)), w, s}, k, okay(me, k, G.Lanes{sn, e, G.add(n, item, B.fresh_age(sn, tock)), w, s}, na))
    case Game.West{}:
      guard_ok(G.lane_ok(w, B.pick4(near, Game.West{})), me, G.Lanes{sn, e, n, G.add(w, item, B.fresh_age(sn, tock)), s}, k, okay(me, k, G.Lanes{sn, e, n, G.add(w, item, B.fresh_age(sn, tock)), s}, na))
    case Game.South{}:
      guard_ok(G.lane_ok(s, B.pick4(near, Game.South{})), me, G.Lanes{sn, e, n, w, G.add(s, item, B.fresh_age(sn, tock))}, k, okay(me, k, G.Lanes{sn, e, n, w, G.add(s, item, B.fresh_age(sn, tock))}, na))

def tray_ok(ok: Bool, +item: Nat, +count: Nat, +cool: Nat, +warm: Nat, +turn: Nat, +me: Maybe<&2, Nat>, +k: Watch, +n: Yes(apart(me, k))) -> Yes(fits_at(me, G.tray_in(ok, item, count, cool, warm, turn), k)):
  match ok:
    case True{}:
      T.or_l(apart(me, k), False{}, n)
    case False{}:
      {==}

def take_ok(part: Maybe<&2, G.Part>, cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool, +me: Maybe<&2, Nat>, +k: Watch, h: Yes(fits_at(me, cell, k))) -> Yes(fits_at(me, G.take(part, cell, dir, f, item, tock), k)):
  match part:
    case Some{G.Track{speed, +armored, +rot, front, aligned}}:
      match cell:
        case Some{G.Belt{+load, +low, +nap}}:
          belt_take_ok(M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low, me, k, off(me, G.Belt{load, low, nap}, k, {==}, h))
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
          bake_ok(Bool.and(G.needed(G.nth0(G.needs_of(m), item)), Nat.is_lt(G.nth0(held, item), G.cap_of(m))), me, k, m, held, p, turn, item, {==}, h)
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
        case Some{G.Held{+held, +from, +gate, +age, +turns}}:
          hub_take_ok(held, f, item, turns, me, k, off(me, G.Held{held, from, gate, age, turns}, k, {==}, h))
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
          cross_take_ok(near, sn, e, n, w, s2, dir, item, tock, me, k, off(me, G.Lanes{sn, e, n, w, s2}, k, {==}, h))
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
          guard_ok(Bool.and(Nat.is_lt(G.sum(held), 10n), Bool.or(B.link_of(f), B.not_ahead(to, dir))), me, G.Stock{G.more_at(held, item), tk, turn, buffer, count, had}, k, okay(me, k, G.Stock{G.more_at(held, item), tk, turn, buffer, count, had}, off(me, G.Stock{held, tk, turn, buffer, count, had}, k, {==}, h)))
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
        case Some{G.Tray{+last, +count, +full, +cool, +warm, +turn}}:
          tray_ok(Bool.and(B.loads(dock), Bool.and(Nat.is_eq(warm, 0n), Bool.and(Bool.or(Nat.is_eq(count, 0n), G.is_item(last, item)), Bool.and(Nat.is_lt(count, 10n), Bool.not(B.is_place(front, B.index_of(f))))))),
            item, count, cool, warm, turn, me, k, off(me, G.Tray{last, count, full, cool, warm, turn}, k, {==}, h))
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

def flat_ok(f: B.Sides, d: Game.Rot, +me: Maybe<&2, Nat>, +k: Watch, +n: Yes(apart(me, k))) -> Yes(fits(me, G.toggle(f, d), k)):
  match f d:
    case B.Sides{e, n1, w, s} Game.East{}:
      T.or_l(apart(me, k), False{}, n)
    case B.Sides{e, n1, w, s} Game.North{}:
      T.or_l(apart(me, k), False{}, n)
    case B.Sides{e, n1, w, s} Game.West{}:
      T.or_l(apart(me, k), False{}, n)
    case B.Sides{e, n1, w, s} Game.South{}:
      T.or_l(apart(me, k), False{}, n)

def flip_ok(+me: Maybe<&2, Nat>, p: B.Pick, +f: B.Sides, +w: G.Work, +k: Watch, +n: Yes(apart(me, k)), y: Fit(w, k)) -> Fit(G.flip(me, p, f, w), k):
  match p:
    case B.Go{turn, Some{+d}}:
      stored_ok(Some{G.toggle(f, d)}, False{}, me, w, k, y, flat_ok(f, d, me, k, n))
    case B.Go{turn, None{}}:
      y
    case B.Stay{}:
      y

def hand_ok(fuel: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, part: Maybe<&2, G.Part>, +cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Watch, +h: Yes(fits_at(me, cell, k)), +y: Fit(w, k)) ->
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
              +z = {flip_ok(me, pick, B.Sides{e, n, w2, s2}, w, k, off(me, G.Flips{e, n, w2, s2}, k, {==}, h), y) : Fit(v, k)}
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

def ok_work(w: Maybe<&2, G.Work>, +k: Watch) -> Bool:
  match w:
    case None{}:
      True{}
    case Some{v}:
      line(v, k)

def ok_sent(x: Maybe<&2, G.Sent>, +k: Watch) -> Bool:
  match x:
    case None{}:
      True{}
    case Some{G.Sent{turn, item, v}}:
      line(v, k)

def ok_passed(x: G.Passed, +k: Watch) -> Bool:
  match x:
    case G.Passed{rest, v}:
      line(v, k)

def ok(r: G.Moved, +i: Nat, +k: Watch) -> Bool:
  match r:
    case G.Moved{c, v}:
      line(v, k)

def moved(+c: G.Cell, +v: G.Work, +i: Nat, +k: Watch, y: Fit(v, k)) -> Yes(ok(G.Moved{c, v}, i, k)):
  y

def sent_ok(yes: Bool, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Watch, +y: Fit(w, k)) -> Yes(ok_work(G.sent(yes, parts, t, to, dir, f, item, w), k)):
  match yes:
    case True{}:
      hand_ok(3n, parts, t, to, G.part_at(parts, to), G.cell_at(G.cells_of(w), to), dir, f, item, w, k, seen(G.cells_of(w), to, k, y), y)
    case False{}:
      {==}

def give_ok(+parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Watch, +y: Fit(w, k)) -> Yes(ok_work(G.give(parts, t, to, dir, f, item, w), k)):
  sent_ok(G.accepts(3n, parts, G.cells_of(w), to, G.part_at(parts, to), G.cell_at(G.cells_of(w), to), dir, f, item), parts, t, to, dir, f, item, w, k, y)

# ---- Belts ----

def exits_ok(end: Bool, +parts: +List<G.Part>, +t: B.Tick, ln: B.Lane, +item: Nat, +w: G.Work, +k: Watch, +y: Fit(w, k)) -> Yes(ok_work(G.exits(end, parts, t, ln, item, w), k)):
  match end ln:
    case True{} B.Lane{+me, +front, +rot}:
      give_ok(parts, t, front, rot, B.From{me, True{}, False{}, False{}, False{}, False{}}, item, w, k, y)
    case False{} ln:
      {==}

def leave_ok(+p: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +item: Nat, +w: G.Work, +k: Watch, +y: Fit(w, k)) -> Yes(ok_work(G.leave(p, parts, t, ln, item, w), k)):
  exits_ok(U32.is_le(M.one(), p), parts, t, ln, item, w, k, y)

def one_ok(gone: Maybe<&2, G.Work>, +a: Nat, +p: U32, +w: G.Work, +i: Nat, +k: Watch, +y: Fit(w, k), z: Yes(ok_work(gone, k))) -> Yes(ok(G.one.go(gone, a, p, w), i, k)):
  match gone:
    case Some{+v}:
      moved(G.Belt{G.Empty{}, M.one(), 0n}, v, i, k, z)
    case None{}:
      moved(G.Belt{G.One{a, p}, p, 0n}, w, i, k, y)

def move1_ok(+a: Nat, +p: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Watch, +y: Fit(w, k)) -> Yes(ok(G.move1(a, p, parts, t, ln, w), i, k)):
  one_ok(G.leave(p, parts, t, ln, a, w), a, p, w, i, k, y, leave_ok(p, parts, t, ln, a, w, k, y))

def two_ok(gone: Maybe<&2, G.Work>, +a: Nat, +p: U32, +b: Nat, +q: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Watch, +y: Fit(w, k), +z: Yes(ok_work(gone, k))) ->
    Yes(ok(G.two.go(gone, a, p, b, q, speed, lim, parts, t, ln, w), i, k)):
  match gone:
    case Some{+v}:
      move1_ok(b, M.lead(q, speed, lim), parts, t, ln, v, i, k, z)
    case None{}:
      moved(G.Belt{G.Two{a, p, b, M.follow(q, p, speed, lim)}, M.lower(p, M.follow(q, p, speed, lim)), 0n}, w, i, k, y)

def move2_ok(+a: Nat, +p: U32, +b: Nat, +q: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Watch, +y: Fit(w, k)) -> Yes(ok(G.move2(a, p, b, q, speed, lim, parts, t, ln, w), i, k)):
  two_ok(G.leave(p, parts, t, ln, a, w), a, p, b, q, speed, lim, parts, t, ln, w, i, k, y, leave_ok(p, parts, t, ln, a, w, k, y))

def three_ok(gone: Maybe<&2, G.Work>, +a: Nat, +p: U32, +b: Nat, +q: U32, +c: Nat, +r: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Watch, +y: Fit(w, k), +z: Yes(ok_work(gone, k))) ->
    Yes(ok(G.three.go(gone, a, p, b, q, c, r, speed, lim, parts, t, ln, w), i, k)):
  match gone:
    case Some{+v}:
      move2_ok(b, M.lead(q, speed, lim), c, r, speed, lim, parts, t, ln, v, i, k, z)
    case None{}:
      +q1 = {M.follow(q, p, speed, lim) : U32}
      +r1 = {M.follow(r, q1, speed, lim) : U32}
      moved(G.Belt{G.Three{a, p, b, q1, c, r1}, M.lower(M.lower(p, q1), r1), 0n}, w, i, k, y)

def move3_ok(+a: Nat, +p: U32, +b: Nat, +q: U32, +c: Nat, +r: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Watch, +y: Fit(w, k)) -> Yes(ok(G.move3(a, p, b, q, c, r, speed, lim, parts, t, ln, w), i, k)):
  three_ok(G.leave(p, parts, t, ln, a, w), a, p, b, q, c, r, speed, lim, parts, t, ln, w, i, k, y, leave_ok(p, parts, t, ln, a, w, k, y))

def roll_ok(load: G.Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +i: Nat, +k: Watch, +y: Fit(w, k)) -> Yes(ok(G.roll(load, nap, speed, lim, parts, t, ln, w), i, k)):
  match load:
    case G.Empty{}:
      moved(G.Belt{G.Empty{}, M.one(), M.doze(Nat.is_lt(nap, 60n), nap)}, w, i, k, y)
    case G.One{+a, +p}:
      move1_ok(a, M.lead(p, speed, lim), parts, t, ln, w, i, k, y)
    case G.Two{+a, +p, +b, +q}:
      move2_ok(a, M.lead(p, speed, lim), b, q, speed, lim, parts, t, ln, w, i, k, y)
    case G.Three{+a, +p, +b, +q, +c, +r}:
      move3_ok(a, M.lead(p, speed, lim), b, q, c, r, speed, lim, parts, t, ln, w, i, k, y)

# ---- Offering ----

def to_ok(+parts: +List<G.Part>, +t: B.Tick, +to: Nat, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Watch, +y: Fit(w, k)) ->
    Fit(G.hand(3n, parts, t, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, f, item, w), k):
  hand_ok(3n, parts, t, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, f, item, w, k, seen_at(G.cells_of(w), to, k, y), y)

def emit_ok(got: Maybe<&2, G.Found>, +parts: +List<G.Part>, +t: B.Tick, +f: B.From, +w: G.Work, +k: Watch, +y: Fit(w, k)) -> Yes(ok_sent(G.emit(got, parts, t, f, w), k)):
  match got:
    case None{}:
      {==}
    case Some{G.Found{n, +to, +dir, +item}}:
      to_ok(parts, t, to, dir, f, item, w, k, y)

def unload_ok(+parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +turn: Nat, +o: G.Offer, +w: G.Work, +k: Watch, +y: Fit(w, k)) -> Yes(ok_sent(G.unload(parts, t, me, near, turn, o, w), k)):
  emit_ok(G.scan(near, turn, parts, G.cells_of(w), B.plain(me), o), parts, t, B.plain(me), w, k, y)

# ---- Machines: e says that i isn't k ----

def crafted_ok(out: Maybe<&2, G.Sent>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work, +i: Nat, +k: Watch, +y: Fit(w, k), z: Yes(ok_sent(out, k))) -> Yes(ok(G.crafted(out, m, held, p, turn, w), i, k)):
  match out:
    case Some{G.Sent{+j, item, +v}}:
      moved(G.Craft{m, held, p, j}, v, i, k, z)
    case None{}:
      moved(G.Craft{m, G.more_at(held, G.makes_of(m)), p, turn}, w, i, k, y)

def offload_one_ok(+parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, r: G.Moved, +k: Watch, +z: Yes(ok(r, i, k))) -> Yes(ok(G.offload_one(parts, t, i, near, r), i, k)):
  match r:
    case G.Moved{G.Craft{+m, +held, +p, +turn}, +w}:
      +y = {z : Fit(w, k)}
      crafted_ok(G.unload(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w), m, held, p, turn, w, i, k, y,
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

def offload_ok(n: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +r: G.Moved, +k: Watch, +z: Yes(ok(r, i, k))) -> Yes(ok(G.offload(n, parts, t, i, near, r), i, k)):
  match n:
    case 0n:
      z
    case 1n+m:
      offload_ok(m, parts, t, i, near, G.offload_one(parts, t, i, near, r), k, offload_one_ok(parts, t, i, near, r, k, z))

def heat_ok(unfinished: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +full: U32, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Watch, +y: Fit(w, k)) ->
    Yes(ok(G.heat(unfinished, m, held, p, full, turn, parts, t, i, near, w), i, k)):
  match unfinished:
    case True{}:
      moved(G.Craft{m, held, M.lower(p, G.whole_of(m)), turn}, w, i, k, y)
    case False{}:
      +c = {G.Craft{m, G.paid(held, G.needs_of(m)), M.lower((p - full : U32), G.whole_of(m)), turn} : G.Cell}
      offload_ok(G.count_of(m), parts, t, i, near, G.Moved{c, w}, k, moved(c, w, i, k, y))

def cook_ok(ready: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +gain: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Watch, +y: Fit(w, k)) ->
    Yes(ok(G.cook(ready, m, held, p, turn, gain, full, parts, t, i, near, w), i, k)):
  match ready:
    case True{}:
      +q = {M.rounded((p + gain : U32)) : U32}
      heat_ok(U32.is_lt(q, full), m, held, q, full, turn, parts, t, i, near, w, k, y)
    case False{}:
      moved(G.Craft{m, held, p, turn}, w, i, k, y)

def dumped_ok(out: Maybe<&2, G.Sent>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work, +i: Nat, +k: Watch, +y: Fit(w, k), z: Yes(ok_sent(out, k))) -> Yes(ok(G.dumped(out, m, held, p, turn, w), i, k)):
  match out:
    case Some{G.Sent{+j, item, +v}}:
      moved(G.Craft{m, G.less_at(held, G.makes_of(m)), p, j}, v, i, k, z)
    case None{}:
      moved(G.Craft{m, held, p, turn}, w, i, k, y)

def dump_if_ok(some: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Watch, +y: Fit(w, k)) ->
    Yes(ok(G.dump_if(some, m, held, p, turn, parts, t, i, near, w), i, k)):
  match some:
    case True{}:
      dumped_ok(G.unload(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w), m, held, p, turn, w, i, k, y, unload_ok(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w, k, y))
    case False{}:
      moved(G.Craft{m, held, p, turn}, w, i, k, y)

def dump_one_ok(+parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, r: G.Moved, +k: Watch, +z: Yes(ok(r, i, k))) -> Yes(ok(G.dump_one(parts, t, i, near, r), i, k)):
  match r:
    case G.Moved{G.Craft{+m, +held, +p, +turn}, +w}:
      dump_if_ok(G.needed(G.nth0(held, G.makes_of(m))), m, held, p, turn, parts, t, i, near, w, k, z)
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

def dump_all_ok(n: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +r: G.Moved, +k: Watch, +z: Yes(ok(r, i, k))) -> Yes(ok(G.dump_all(n, parts, t, i, near, r), i, k)):
  match n:
    case 0n:
      z
    case 1n+m:
      dump_all_ok(m, parts, t, i, near, G.dump_one(parts, t, i, near, r), k, dump_one_ok(parts, t, i, near, r, k, z))

def dump_ok(fire: Bool, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +r: G.Moved, +k: Watch, +z: Yes(ok(r, i, k))) -> Yes(ok(G.dump(fire, parts, t, i, near, r), i, k)):
  match fire:
    case False{}:
      z
    case True{}:
      dump_all_ok(G.moved_count(r), parts, t, i, near, r, k, z)

# ---- Routers and junctions ----

def hub_send_ok(go: Bool, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +item: Nat, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +j: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Watch, +y: Fit(w, k)) ->
    Yes(ok(G.hub_send(go, parts, t, i, item, from, gate, age, turns, j, to, dir, w), i, k)):
  match go:
    case True{}:
      moved(G.emptied(item, 1n+j, turns), G.hand(3n, parts, t, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, B.plain(i), item, w), i, k, to_ok(parts, t, to, dir, B.plain(i), item, w, k, y))
    case False{}:
      moved(G.Held{Some{item}, from, gate, age, turns}, w, i, k, y)

def hub_go_ok(got: Maybe<&2, G.Found>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +item: Nat, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +w: G.Work, +k: Watch, +y: Fit(w, k)) -> Yes(ok(G.hub_go(got, parts, t, i, item, from, gate, age, turns, w), i, k)):
  match got:
    case None{}:
      moved(G.Held{Some{item}, from, gate, age, turns}, w, i, k, y)
    case Some{G.Found{+j, +to, +dir, it}}:
      hub_send_ok(Bool.or(Nat.is_le(8n, age), Bool.not(G.slow(List.get(&2, G.Part, parts, to)))), parts, t, i, item, from, gate, age, turns, j, to, dir, w, k, y)

def hub_ok(held: Maybe<&2, Nat>, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Watch, +y: Fit(w, k)) -> Yes(ok(G.hub(held, from, gate, age, turns, parts, t, i, near, w), i, k)):
  match held:
    case None{}:
      moved(G.Held{None{}, from, gate, age, turns}, w, i, k, y)
    case Some{+it}:
      hub_go_ok(G.scan(near, G.nth0(turns, it), parts, G.cells_of(w), B.plain(i), G.only(it, B.skip_if(gate, from))), parts, t, i, it, from, gate, Nat.min(8n, 1n+age), turns, w, k, y)

def ripe_ok(ripe: Bool, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Watch, +y: Fit(w, k)) -> Yes(ok_work(G.ripe_give(ripe, parts, t, to, dir, f, item, w), k)):
  match ripe:
    case True{}:
      give_ok(parts, t, to, dir, f, item, w, k, y)
    case False{}:
      {==}

def lane_go_ok(got: Maybe<&2, G.Work>, +item: Nat, +age: Nat, +rest: +List<G.Parcel>, +w: G.Work, +k: Watch, y: Fit(w, k), z: Yes(ok_work(got, k))) -> Yes(ok_passed(G.lane_go(got, item, age, rest, w), k)):
  match got:
    case Some{v}:
      z
    case None{}:
      y

def lane_ok(q: +List<G.Parcel>, +wait: Nat, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +w: G.Work, +k: Watch, +y: Fit(w, k)) -> Yes(ok_passed(G.lane(q, wait, parts, t, to, dir, f, w), k)):
  match q:
    case Nil{}:
      y
    case Con{G.Parcel{+item, +age}, +rest}:
      lane_go_ok(G.ripe_give(Nat.is_le(wait, age), parts, t, to, dir, f, item, w), item, age, rest, w, k, y, ripe_ok(Nat.is_le(wait, age), parts, t, to, dir, f, item, w, k, y))

def cross_s_ok(x: G.Passed, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +t: B.Tick, +i: Nat, +k: Watch, y: Yes(ok_passed(x, k))) -> Yes(ok(G.cross_s(x, e, n, w, t), i, k)):
  match x:
    case G.Passed{+s, +v}:
      moved(G.Lanes{B.tock_of(t), G.older(e, 26n), G.older(n, 26n), G.older(w, 26n), G.older(s, 26n)}, v, i, k, y)

def cross_w_ok(x: G.Passed, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +k: Watch, +y: Yes(ok_passed(x, k))) -> Yes(ok(G.cross_w(x, e, n, s, parts, t, i, near), i, k)):
  match x:
    case G.Passed{+w, +v}:
      cross_s_ok(G.lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(i), v), e, n, w, t, i, k, lane_ok(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(i), v, k, y))

def cross_n_ok(x: G.Passed, +e: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +k: Watch, +y: Yes(ok_passed(x, k))) -> Yes(ok(G.cross_n(x, e, w, s, parts, t, i, near), i, k)):
  match x:
    case G.Passed{+n, +v}:
      cross_w_ok(G.lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(i), v), e, n, s, parts, t, i, near, k, lane_ok(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(i), v, k, y))

def cross_e_ok(x: G.Passed, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +k: Watch, +y: Yes(ok_passed(x, k))) -> Yes(ok(G.cross_e(x, n, w, s, parts, t, i, near), i, k)):
  match x:
    case G.Passed{+e, +v}:
      cross_n_ok(G.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(i), v), e, w, s, parts, t, i, near, k, lane_ok(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(i), v, k, y))

def cross_ok(+e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +v: G.Work, +k: Watch, +y: Fit(v, k)) -> Yes(ok(G.cross(e, n, w, s, parts, t, i, near, v), i, k)):
  cross_e_ok(G.lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(i), v), n, w, s, parts, t, i, near, k, lane_ok(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(i), v, k, y))

# ---- Bridges ----

def bridge_out_ok(beat: Bool, +q: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Watch, +y: Fit(w, k)) -> Yes(ok_passed(G.bridge_out(beat, q, parts, t, i, to, dir, w), k)):
  match beat:
    case True{}:
      lane_ok(q, 74n, parts, t, Some{to}, dir, B.linked(i), w, k, y)
    case False{}:
      y

def bridge_done_ok(x: G.Passed, +held: +List<Nat>, +take: Nat, +turn: Nat, +i: Nat, +k: Watch, y: Yes(ok_passed(x, k))) -> Yes(ok(G.bridge_done(x, held, take, turn), i, k)):
  match x:
    case G.Passed{+rest, +v}:
      moved(G.Stock{held, take, turn, rest, 0n, False{}}, v, i, k, y)

def bridge_ok(tk: G.Taken, +buffer: +List<G.Parcel>, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Watch, +y: Fit(w, k)) -> Yes(ok(G.bridge(tk, buffer, turn, parts, t, i, to, dir, w), i, k)):
  match tk:
    case G.Taken{+item, +held, +take}:
      bridge_done_ok(G.bridge_out(B.beat_of(t), G.pushed(item, buffer), parts, t, i, to, dir, w), held, take, turn, i, k, bridge_out_ok(B.beat_of(t), G.pushed(item, buffer), parts, t, i, to, dir, w, k, y))

def phase_back_ok(got: Maybe<&2, G.Work>, +it: Nat, +held: +List<Nat>, +take: Nat, +turn: Nat, +count: Nat, +w: G.Work, +i: Nat, +k: Watch, y: Fit(w, k), z: Yes(ok_work(got, k))) -> Yes(ok(G.phase_back(got, it, held, take, turn, count, w), i, k)):
  match got:
    case Some{+v}:
      moved(G.Stock{held, take, turn, Nil{}, count, True{}}, v, i, k, z)
    case None{}:
      moved(G.Stock{G.more_at(held, it), take, turn, Nil{}, count, True{}}, w, i, k, y)

def phase_sent_ok(tk: G.Taken, +count: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Watch, +y: Fit(w, k)) -> Yes(ok(G.phase_sent(tk, count, turn, parts, t, i, to, dir, w), i, k)):
  match tk:
    case G.Taken{None{}, +held, +take}:
      moved(G.Stock{held, take, turn, Nil{}, count, True{}}, w, i, k, y)
    case G.Taken{Some{+it}, +held, +take}:
      phase_back_ok(G.give(parts, t, Some{to}, dir, B.linked(i), it, w), it, held, take, turn, count, w, i, k, y, give_ok(parts, t, Some{to}, dir, B.linked(i), it, w, k, y))

def phase_go_ok(now: Bool, +count: Nat, +take: Nat, +held: +List<Nat>, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Watch, +y: Fit(w, k)) -> Yes(ok(G.phase_go(now, count, take, held, turn, parts, t, i, to, dir, w), i, k)):
  match now:
    case False{}:
      moved(G.Stock{held, take, turn, Nil{}, count, True{}}, w, i, k, y)
    case True{}:
      phase_sent_ok(G.take_next(take, held), Nat.sub(count, 2n), turn, parts, t, i, to, dir, w, k, y)

def out_go_ok(x: Maybe<&2, G.Sent>, +held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +w: G.Work, +i: Nat, +k: Watch, y: Fit(w, k), z: Yes(ok_sent(x, k))) -> Yes(ok(G.out_go(x, held, take, turn, buffer, count, w), i, k)):
  match x:
    case None{}:
      moved(G.Stock{held, take, turn, buffer, count, False{}}, w, i, k, y)
    case Some{G.Sent{+j, +item, +v}}:
      moved(G.stock_less(item, held, take, j, buffer, count), v, i, k, z)

def hand_out_ok(+held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +open: B.Sides, +near: +List<B.Way>, +w: G.Work, +k: Watch, +y: Fit(w, k)) ->
    Yes(ok(G.hand_out(held, take, turn, buffer, count, parts, t, i, open, near, w), i, k)):
  +got = {G.scan(near, turn, parts, G.cells_of(w), B.plain(i), G.Offer{G.held_items(held, 0n), open, None{}}) : Maybe<&2, G.Found>}
  out_go_ok(G.emit(got, parts, t, B.plain(i), w), held, take, turn, buffer, count, w, i, k, y, emit_ok(got, parts, t, B.plain(i), w, k, y))

def span_ok(to: Maybe<&2, B.Way>, phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +had: Bool, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Watch, +y: Fit(w, k)) ->
    Yes(ok(G.span(to, phase, powered, open, near, held, take, turn, buffer, count, had, parts, t, i, w), i, k)):
  match to phase:
    case None{} phase:
      hand_out_ok(held, take, turn, buffer, count, parts, t, i, open, near, w, k, y)
    case Some{B.Way{+j, +d}} False{}:
      bridge_ok(G.room_take(Nat.is_lt(G.qlen(buffer), 14n), take, held), G.older(buffer, 74n), turn, parts, t, i, j, d, w, k, y)
    case Some{B.Way{+j, +d}} True{}:
      +c = {Nat.add(count, M.ones(Bool.and(B.warm_of(t), Bool.and(powered, had)))) : Nat}
      phase_go_ok(Nat.is_le(2n, c), c, take, held, turn, parts, t, i, j, d, w, k, y)

# ---- Plastanium conveyors ----

def tray_at(+last: Maybe<&2, Nat>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +w: G.Work, +i: Nat, +k: Watch, y: Fit(w, k)) -> Yes(ok(G.Moved{G.Tray{last, count, full, cool, warm, turn}, w}, i, k)):
  moved(G.Tray{last, count, full, cool, warm, turn}, w, i, k, y)

def tray_done_ok(done: Bool, +j: Nat, +v: G.Work, more: Nat -> G.Work -> G.Moved, +i: Nat, +k: Watch, y: Fit(v, k), z: Yes(ok(more(j, v), i, k))) -> Yes(ok(G.tray_done(done, j, v, more), i, k)):
  match done:
    case True{}:
      tray_at(None{}, 0n, False{}, 0n, 0n, j, v, i, k, y)
    case False{}:
      z

def poured_ok(out: Maybe<&2, G.Sent>, +last: Maybe<&2, Nat>, +count: Nat, +turn: Nat, +w: G.Work, more: Nat -> G.Work -> G.Moved, +i: Nat, +k: Watch, +y: Fit(w, k), +z: Yes(ok_sent(out, k)), f: @+j:Nat -> @+v:G.Work -> Fit(v, k) -> Yes(ok(more(j, v), i, k))) ->
    Yes(ok(G.poured(out, last, count, turn, w, more), i, k)):
  match out:
    case None{}:
      tray_at(last, count, True{}, 0n, 0n, turn, w, i, k, y)
    case Some{G.Sent{+j, item, +v}}:
      tray_done_ok(Nat.is_eq(count, 1n), j, v, more, i, k, z, f(j, v, z))

def pour_out_ok(fuel: Nat, +last: Maybe<&2, Nat>, +count: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Watch, +y: Fit(w, k)) -> Yes(ok(G.pour_out(fuel, last, count, turn, parts, t, i, near, w), i, k)):
  match fuel:
    case 0n:
      tray_at(last, count, True{}, 0n, 0n, turn, w, i, k, y)
    case 1n++p:
      poured_ok(G.unload(parts, t, i, near, turn, G.tray_offer(last), w), last, count, turn, w, j => v => G.pour_out(p, last, Nat.sub(count, 1n), j, parts, t, i, near, v), i, k, y,
        unload_ok(parts, t, i, near, turn, G.tray_offer(last), w, k, y), +j => +v => +z => pour_out_ok(p, last, Nat.sub(count, 1n), j, parts, t, i, near, v, k, z))

def pass_to_ok(front: Maybe<&2, Nat>, part: Maybe<&2, G.Part>, cell: Maybe<&2, G.Cell>, +last: Maybe<&2, Nat>, +count: Nat, +warm: Nat, +turn: Nat, +w: G.Work, +i: Nat, +k: Watch, +h: Yes(fits_at(front, cell, k)), +y: Fit(w, k)) -> Yes(ok(G.pass_to(front, part, cell, last, count, warm, turn, w), i, k)):
  match front:
    case None{}:
      tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
    case Some{+j}:
      match part:
        case Some{G.Stack{d2, f2, n2}}:
          match cell:
            case Some{G.Tray{l2, +c2, True{}, cool2, warm2, +t2}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
            case Some{G.Tray{+l2, +c2, False{}, +cool2, +warm2, +t2}}:
              +c = {G.Tray{last, Nat.add(c2, count), True{}, 16n, 0n, t2} : G.Cell}
              tray_at(last, 0n, False{}, 30n, 15n, turn, G.put(j, c, False{}, w), i, k, put_ok(j, c, False{}, w, k, y, T.or_l(apart(Some{j}, k), False{}, off(Some{j}, G.Tray{l2, c2, False{}, cool2, warm2, t2}, k, {==}, h))))
            case None{}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
            case Some{G.Belt{+load, +low, +nap}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
            case Some{G.Craft{+mk, +hd, +pg, +tn}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
            case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
            case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
            case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
            case Some{G.Flips{+e1, +n1, +w1, +s1}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
            case Some{G.Lift{+tm, +ls, +pp}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
            case Some{G.Still{}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
        case None{}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
        case Some{G.Hub{+nr}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
        case Some{G.Cross{+nr}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
        case Some{G.Gate{+kd, +it, +nr}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
        case Some{G.Sink{+gl}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
        case Some{G.Fixed{}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)

def pass_on_ok(go: Bool, +front: Maybe<&2, Nat>, +last: Maybe<&2, Nat>, +count: Nat, +warm: Nat, +turn: Nat, +parts: +List<G.Part>, +w: G.Work, +i: Nat, +k: Watch, +y: Fit(w, k)) -> Yes(ok(G.pass_on(go, front, last, count, warm, turn, parts, w), i, k)):
  match go:
    case False{}:
      tray_at(last, count, True{}, 0n, warm, turn, w, i, k, y)
    case True{}:
      pass_to_ok(front, G.part_at(parts, front), G.cell_at(G.cells_of(w), front), last, count, warm, turn, w, i, k, seen(G.cells_of(w), front, k, y), y)

def hauling_ok(go: Bool, dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, Nat>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Watch, +y: Fit(w, k)) ->
    Yes(ok(G.hauling(go, dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w), i, k)):
  match go dock:
    case False{} dock:
      tray_at(last, count, full, cool, warm, turn, w, i, k, y)
    case True{} B.Unloads{}:
      pour_out_ok(count, last, count, turn, parts, t, i, near, w, k, y)
    case True{} B.Loads{}:
      pass_on_ok(Nat.is_lt(9n, count), front, last, count, warm, turn, parts, w, i, k, y)
    case True{} B.Hauls{}:
      pass_on_ok(True{}, front, last, count, warm, turn, parts, w, i, k, y)

# ---- Every update, and a tick ----

def update_ok(part: Maybe<&2, G.Part>, c: G.Cell, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Watch, +nl: Yes(Bool.not(is_lift(part))), +y: Fit(w, k)) -> Yes(ok(G.update(part, c, parts, t, i, w), i, k)):
  match part:
    case None{}:
      y
    case Some{G.Track{+speed, armored, +rot, +front, +aligned}}:
      match c:
        case G.Belt{+load, +low, +nap}:
          roll_ok(load, nap, speed, G.limit(aligned, front, G.cells_of(w)), parts, t, B.Lane{i, front, rot}, w, i, k, y)
        case G.Craft{+mk, +hd, +pg, +tn}:
          y
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          y
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          y
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          y
        case G.Flips{+e1, +n1, +w1, +s1}:
          y
        case G.Lift{+tm, +ls, +pp}:
          y
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          y
        case G.Still{}:
          y
    case Some{G.Oven{+powered, +late, +gain, +full, +near}}:
      match c:
        case G.Craft{+m, +held, +p, +turn}:
          +r = {Bool.and(Bool.and(powered, Bool.and(Bool.or(Bool.not(late), B.warm_of(t)), G.has_room(m, G.nth0(held, G.makes_of(m))))), G.affords(held, G.needs_of(m))) : Bool}
          dump_ok(B.fire_of(t), parts, t, i, near, G.cook(r, m, held, p, turn, gain, full, parts, t, i, near, w), k, cook_ok(r, m, held, p, turn, gain, full, parts, t, i, near, w, k, y))
        case G.Belt{+load, +low, +nap}:
          y
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          y
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          y
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          y
        case G.Flips{+e1, +n1, +w1, +s1}:
          y
        case G.Lift{+tm, +ls, +pp}:
          y
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          y
        case G.Still{}:
          y
    case Some{G.Hub{+near}}:
      match c:
        case G.Held{+held, +from, +gate, +age, +turns}:
          hub_ok(held, from, gate, age, turns, parts, t, i, near, w, k, y)
        case G.Belt{+load, +low, +nap}:
          y
        case G.Craft{+mk, +hd, +pg, +tn}:
          y
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          y
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          y
        case G.Flips{+e1, +n1, +w1, +s1}:
          y
        case G.Lift{+tm, +ls, +pp}:
          y
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          y
        case G.Still{}:
          y
    case Some{G.Cross{+near}}:
      match c:
        case G.Lanes{+sn, +e, +n, +w2, +s}:
          cross_ok(e, n, w2, s, parts, t, i, near, w, k, y)
        case G.Belt{+load, +low, +nap}:
          y
        case G.Craft{+mk, +hd, +pg, +tn}:
          y
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          y
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          y
        case G.Flips{+e1, +n1, +w1, +s1}:
          y
        case G.Lift{+tm, +ls, +pp}:
          y
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          y
        case G.Still{}:
          y
    case Some{G.Span{+phase, +powered, +to, +open, +near}}:
      match c:
        case G.Stock{+held, +take, +turn, +buffer, +count, +had}:
          span_ok(to, phase, powered, open, near, held, take, turn, buffer, count, had, parts, t, i, w, k, y)
        case G.Belt{+load, +low, +nap}:
          y
        case G.Craft{+mk, +hd, +pg, +tn}:
          y
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          y
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          y
        case G.Flips{+e1, +n1, +w1, +s1}:
          y
        case G.Lift{+tm, +ls, +pp}:
          y
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          y
        case G.Still{}:
          y
    case Some{G.Lifter{+set, +kinds, +grain, +unit, +full}}:
      Empty.absurd(Yes(ok(G.update(Some{G.Lifter{set, kinds, grain, unit, full}}, c, parts, t, i, w), i, k)), M.clash(nl))
    case Some{G.Stack{+dock, +front, +near}}:
      match c:
        case G.Tray{+last, +count, +full, +cool, +warm, +turn}:
          hauling_ok(Bool.and(full, Nat.is_eq(Nat.sub(cool, 1n), 0n)), dock, front, near, last, count, full, Nat.sub(cool, 1n), Nat.sub(warm, 1n), turn, parts, t, i, w, k, y)
        case G.Belt{+load, +low, +nap}:
          y
        case G.Craft{+mk, +hd, +pg, +tn}:
          y
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          y
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          y
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          y
        case G.Flips{+e1, +n1, +w1, +s1}:
          y
        case G.Lift{+tm, +ls, +pp}:
          y
        case G.Still{}:
          y
    case None{}:
      y
    case Some{G.Gate{+kd, +it, +nr}}:
      y
    case Some{G.Sink{+gl}}:
      y
    case Some{G.Fixed{}}:
      y

def requeue_ok(gone: Bool, +c: G.Cell, +i: Nat, w: G.Work, +k: Watch, h: Yes(fits(Some{i}, c, k)), y: Fit(w, k)) -> Fit(G.requeue(gone, c, i, w), k):
  match gone w:
    case True{} G.Work{+cells, done, todo, sold, wrong, lost}:
      set_clean(cells, i, k, c, y, h)
    case False{} G.Work{+cells, done, todo, sold, wrong, lost}:
      set_clean(cells, i, k, c, y, h)

def settle_ok(+i: Nat, r: G.Moved, +k: Watch, +ne: Yes(apart(Some{i}, k)), +z: Yes(ok(r, i, k))) -> Fit(G.settle(i, r), k):
  match r:
    case G.Moved{+c, +w}:
      requeue_ok(G.cell_asleep(c), c, i, w, k, T.or_l(apart(Some{i}, k), holds(c, k), ne), z)

def visit_ok(cell: Maybe<&2, G.Cell>, +part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, w: G.Work, +k: Watch, +nl: Yes(Bool.not(is_lift(part))), +ne: Yes(apart(Some{i}, k)), +y: Fit(w, k)) -> Fit(G.visit(cell, part, parts, t, i, w), k):
  match cell w:
    case None{} G.Work{cells, done, todo, sold, wrong, lost}:
      y
    case Some{+c} +w:
      settle_ok(i, G.update(part, c, parts, t, i, w), k, ne, update_ok(part, c, parts, t, i, w, k, nl, y))

def ok_fill(f: G.Fill, +k: Watch) -> Bool:
  match f:
    case G.Fill{level, count, w}:
      line(w, k)

def fed_ok(took: Maybe<&2, G.Work>, +level: Nat, +unit: Nat, +count: Nat, +w: G.Work, +k: Watch, y: Fit(w, k), z: Yes(ok_work(took, k))) -> Yes(ok_fill(G.fed(took, level, unit, count, w), k)):
  match took:
    case Some{v}:
      z
    case None{}:
      y

def fill_go_ok(n: Nat, +parts: +List<G.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: Nat, f: G.Fill, +k: Watch, +y: Yes(ok_fill(f, k))) -> Yes(ok_fill(G.fill.go(n, parts, t, entry, dir, back, unit, item, f), k)):
  match n f:
    case 0n f:
      y
    case 1n+p G.Fill{+level, +count, +w}:
      +got = {G.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w) : Maybe<&2, G.Work>}
      fill_go_ok(p, parts, t, entry, dir, back, unit, item, G.fed(got, level, unit, count, w), k, fed_ok(got, level, unit, count, w, k, y, ripe_ok(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w, k, y)))

def capped_ok(+unit: Nat, f: G.Fill, +k: Watch, y: Yes(ok_fill(f, k))) -> Yes(ok_fill(G.capped(unit, f), k)):
  match f:
    case G.Fill{level, count, w}:
      y

def fill_ok(f: G.Feed, +parts: +List<G.Part>, +t: B.Tick, +level: Nat, +w: G.Work, +k: Watch, +y: Fit(w, k)) -> Yes(ok_fill(G.fill(f, parts, t, level, w), k)):
  match f:
    case G.Feed{+entry, +dir, +back, +item, +rate}:
      +f0 = {G.Fill{Nat.add(Rate.num(rate), level), 0n, w} : G.Fill}
      capped_ok(Rate.den(rate), G.fill.go(6n, parts, t, entry, dir, back, Rate.den(rate), item, f0), k, fill_go_ok(6n, parts, t, entry, dir, back, Rate.den(rate), item, f0, k, y))

def absorb_ok(f: G.Fill, acc: G.Pour, +k: Watch, y: Yes(ok_fill(f, k))) -> Fit(G.work_of(G.absorb(f, acc)), k):
  match f acc:
    case G.Fill{level, count, w} G.Pour{levels, old}:
      y

def pour_ok(fs: +List<G.Feed>, +parts: +List<G.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: G.Pour, +k: Watch, +y: Fit(G.work_of(acc), k)) -> Fit(G.work_of(G.pour(fs, parts, t, levels, acc)), k):
  match fs:
    case Nil{}:
      y
    case Con{+f, +r}:
      +z = {G.fill(f, parts, t, P.head0(levels), G.work_of(acc)) : G.Fill}
      pour_ok(r, parts, t, P.tail0(levels), G.absorb(z, acc), k, absorb_ok(z, acc, k, fill_ok(f, parts, t, P.head0(levels), G.work_of(acc), k, y)))

# ---- An unloader's visit ----

# The same machine with one item g less.
def less(k: Watch, +g: Nat) -> Watch:
  match k:
    case Watch{j, mk, held, p, go}:
      Watch{j, mk, G.less_at(held, g), p, go}

def sub_zero(p: Nat) -> {Nat.sub(p, 0n) == p : Nat}:
  match p:
    case 0n:
      {==}
    case 1n+q:
      {==}

def sub_le(x: Nat) -> Yes(Nat.is_le(Nat.sub(x, 1n), x)):
  match x:
    case 0n:
      {==}
    case 1n++p:
      %Equal.sym(Nat, Nat.sub(p, 0n), p, sub_zero(p)) : Yes(Nat.is_le(_, 1n+p))
      A.le_succ(p)

def sub_mono(x: Nat, y: Nat, e: Yes(Nat.is_le(x, y))) -> Yes(Nat.is_le(Nat.sub(x, 1n), Nat.sub(y, 1n))):
  match x y:
    case 0n +y:
      A.zero_le(Nat.sub(y, 1n))
    case 1n++p 0n:
      Empty.absurd(Yes(Nat.is_le(Nat.sub(p, 0n), 0n)), M.clash(e))
    case 1n++p 1n++q:
      %Equal.sym(Nat, Nat.sub(p, 0n), p, sub_zero(p)) : Yes(Nat.is_le(_, Nat.sub(q, 0n)))
      %Equal.sym(Nat, Nat.sub(q, 0n), q, sub_zero(q)) : Yes(Nat.is_le(p, _))
      e

def covers_less(held: +List<Nat>, old: +List<Nat>, g: Nat, +y: Yes(covers(held, old))) -> Yes(covers(held, G.less_at(old, g))):
  match held old g:
    case Nil{} Nil{} g:
      {==}
    case Nil{} Con{+z, +s} +g:
      Empty.absurd(Yes(covers(Nil{}, G.less_at(z <> s, g))), M.clash(y))
    case Con{+x, +r} Nil{} g:
      y
    case Con{+x, +r} Con{+z, +s} 0n:
      R.and_i(Nat.is_le(Nat.sub(z, 1n), x), covers(r, s), A.le_trans(Nat.sub(z, 1n), z, x, sub_le(z), R.and_l(Nat.is_le(z, x), covers(r, s), y)), R.and_r(Nat.is_le(z, x), covers(r, s), y))
    case Con{+x, +r} Con{+z, +s} 1n+p:
      R.and_i(Nat.is_le(z, x), covers(r, G.less_at(s, p)), R.and_l(Nat.is_le(z, x), covers(r, s), y), covers_less(r, s, p, R.and_r(Nat.is_le(z, x), covers(r, s), y)))

def covers_both(held: +List<Nat>, old: +List<Nat>, g: Nat, +y: Yes(covers(held, old))) -> Yes(covers(G.less_at(held, g), G.less_at(old, g))):
  match held old g:
    case Nil{} Nil{} g:
      {==}
    case Nil{} Con{+z, +s} +g:
      Empty.absurd(Yes(covers(Nil{}, G.less_at(z <> s, g))), M.clash(y))
    case Con{+x, +r} Nil{} +g:
      Empty.absurd(Yes(covers(G.less_at(x <> r, g), Nil{})), M.clash(y))
    case Con{+x, +r} Con{+z, +s} 0n:
      R.and_i(Nat.is_le(Nat.sub(z, 1n), Nat.sub(x, 1n)), covers(r, s), sub_mono(z, x, R.and_l(Nat.is_le(z, x), covers(r, s), y)), R.and_r(Nat.is_le(z, x), covers(r, s), y))
    case Con{+x, +r} Con{+z, +s} 1n+p:
      R.and_i(Nat.is_le(z, x), covers(G.less_at(r, p), G.less_at(s, p)), R.and_l(Nat.is_le(z, x), covers(r, s), y), covers_both(r, s, p, R.and_r(Nat.is_le(z, x), covers(r, s), y)))

def none_less(held: +List<Nat>, i: Nat, g: Nat, y: Yes(Nat.is_eq(G.nth0(held, g), 0n))) -> Yes(Nat.is_eq(G.nth0(G.less_at(held, i), g), 0n)):
  match held i g:
    case Nil{} i g:
      {==}
    case Con{+x, r} 0n 0n:
      %Equal.sym(Nat, x, 0n, A.eq_of_is_eq(x, 0n, y)) : Yes(Nat.is_eq(Nat.sub(_, 1n), 0n))
      {==}
    case Con{x, r} 0n 1n+q:
      y
    case Con{x, r} 1n+p 0n:
      y
    case Con{x, r} 1n+p 1n+q:
      none_less(r, p, q, y)

# b: whether the stock too is one less.
def one_less(b: Bool, +held: +List<Nat>, +g: Nat) -> +List<Nat>:
  match b:
    case True{}:
      G.less_at(held, g)
    case False{}:
      held

def covers_if(b: Bool, +held: +List<Nat>, +old: +List<Nat>, +g: Nat, +y: Yes(covers(held, old))) -> Yes(covers(one_less(b, held, g), G.less_at(old, g))):
  match b:
    case True{}:
      covers_both(held, old, g, y)
    case False{}:
      covers_less(held, old, g, y)

def none_if(b: Bool, +held: +List<Nat>, +i: Nat, +g: Nat, +y: Yes(Nat.is_eq(G.nth0(held, g), 0n))) -> Yes(Nat.is_eq(G.nth0(one_less(b, held, i), g), 0n)):
  match b:
    case True{}:
      none_less(held, i, g, y)
    case False{}:
      y

def stands_join(+a: Bool, +b: Bool, +c: Bool, +d: Bool, x: Yes(a), y: Yes(b), z: Yes(c), w: Yes(d)) -> Yes(Bool.and(a, Bool.and(b, Bool.and(c, d)))):
  R.and_i(a, Bool.and(b, Bool.and(c, d)), x, R.and_i(b, Bool.and(c, d), y, R.and_i(c, d, z, w)))

def stands_less(+b: Bool, +m: G.Maker, +held: +List<Nat>, +q: U32, k: Watch, +i: Nat, +y: Yes(stands(m, held, q, k))) -> Yes(stands(m, one_less(b, held, i), q, less(k, i))):
  match k:
    case Watch{+j, +mk, +old, +p, +go}:
      +b1 = {Bool.and(L.same_maker(m, mk), Bool.not(G.needed(G.nth0(G.needs_of(m), go)))) : Bool}
      +b2 = {U32.is_eq(q, p) : Bool}
      +b3 = {covers(held, old) : Bool}
      +b4 = {Nat.is_eq(G.nth0(held, go), 0n) : Bool}
      +y2 = {R.and_r(b1, Bool.and(b2, Bool.and(b3, b4)), y) : Yes(Bool.and(b2, Bool.and(b3, b4)))}
      +y3 = {R.and_r(b2, Bool.and(b3, b4), y2) : Yes(Bool.and(b3, b4))}
      stands_join(b1, b2, covers(one_less(b, held, i), G.less_at(old, i)), Nat.is_eq(G.nth0(one_less(b, held, i), go), 0n), R.and_l(b1, Bool.and(b2, Bool.and(b3, b4)), y), R.and_l(b2, Bool.and(b3, b4), y2),
        covers_if(b, held, old, i, R.and_l(b3, b4, y3)), none_if(b, held, i, go, R.and_r(b3, b4, y3)))

def holds_less(c: Maybe<&2, G.Cell>, +k: Watch, +g: Nat, y: Yes(holds_at(c, k))) -> Yes(holds_at(c, less(k, g))):
  match c:
    case Some{G.Craft{+m, +held, +q, turn}}:
      stands_less(False{}, m, held, q, k, g, y)
    case None{}:
      Empty.absurd(Yes(holds_at(None{}, less(k, g))), M.clash(y))
    case Some{G.Belt{+load, +low, +nap}}:
      Empty.absurd(Yes(holds_at(Some{G.Belt{load, low, nap}}, less(k, g))), M.clash(y))
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      Empty.absurd(Yes(holds_at(Some{G.Held{it, fr, gt, ag, ts}}, less(k, g))), M.clash(y))
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(holds_at(Some{G.Lanes{sn, e1, n1, w1, s1}}, less(k, g))), M.clash(y))
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      Empty.absurd(Yes(holds_at(Some{G.Stock{hd, tk, tn, bf, ct, hh}}, less(k, g))), M.clash(y))
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(holds_at(Some{G.Flips{e1, n1, w1, s1}}, less(k, g))), M.clash(y))
    case Some{G.Lift{+tm, +ls, +pp}}:
      Empty.absurd(Yes(holds_at(Some{G.Lift{tm, ls, pp}}, less(k, g))), M.clash(y))
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      Empty.absurd(Yes(holds_at(Some{G.Tray{ls, ct, fl, cl, wm, tn}}, less(k, g))), M.clash(y))
    case Some{G.Still{}}:
      Empty.absurd(Yes(holds_at(Some{G.Still{}}, less(k, g))), M.clash(y))

def robbed(c: Maybe<&2, G.Cell>, +k: Watch, +g: Nat, +me: Maybe<&2, Nat>, y: Yes(holds_at(c, k))) -> Yes(fits_at(me, G.less_one(c, g), less(k, g))):
  match c:
    case Some{G.Craft{+m, +held, +q, turn}}:
      T.or_r(apart(me, less(k, g)), stands(m, G.less_at(held, g), q, less(k, g)), stands_less(True{}, m, held, q, k, g, y))
    case None{}:
      Empty.absurd(Yes(fits_at(me, G.less_one(None{}, g), less(k, g))), M.clash(y))
    case Some{G.Belt{+load, +low, +nap}}:
      Empty.absurd(Yes(fits_at(me, G.less_one(Some{G.Belt{load, low, nap}}, g), less(k, g))), M.clash(y))
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      Empty.absurd(Yes(fits_at(me, G.less_one(Some{G.Held{it, fr, gt, ag, ts}}, g), less(k, g))), M.clash(y))
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(fits_at(me, G.less_one(Some{G.Lanes{sn, e1, n1, w1, s1}}, g), less(k, g))), M.clash(y))
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      Empty.absurd(Yes(fits_at(me, G.less_one(Some{G.Stock{hd, tk, tn, bf, ct, hh}}, g), less(k, g))), M.clash(y))
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(fits_at(me, G.less_one(Some{G.Flips{e1, n1, w1, s1}}, g), less(k, g))), M.clash(y))
    case Some{G.Lift{+tm, +ls, +pp}}:
      Empty.absurd(Yes(fits_at(me, G.less_one(Some{G.Lift{tm, ls, pp}}, g), less(k, g))), M.clash(y))
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      Empty.absurd(Yes(fits_at(me, G.less_one(Some{G.Tray{ls, ct, fl, cl, wm, tn}}, g), less(k, g))), M.clash(y))
    case Some{G.Still{}}:
      Empty.absurd(Yes(fits_at(me, G.less_one(Some{G.Still{}}, g), less(k, g))), M.clash(y))

def same_place(k: Watch, +g: Nat) -> {place(less(k, g)) == place(k) : Nat}:
  match k:
    case Watch{j, mk, held, p, go}:
      {==}

def line_less(+w: G.Work, +k: Watch, +g: Nat, y: Fit(w, k)) -> Fit(w, less(k, g)):
  %Equal.sym(Nat, place(less(k, g)), place(k), same_place(k, g)) : Yes(holds_at(List.get(&2, G.Cell, G.cells_of(w), _), less(k, g)))
  holds_less(List.get(&2, G.Cell, G.cells_of(w), place(k)), k, g, y)

# What an unloader's visit leaves: it took nothing here, or it was due (tm: its timer
# afterwards) and took one of the item it names from then on.
def took(c: G.Cell, +v: G.Work, +k: Watch, tm: U32) -> Bool:
  match c:
    case G.Lift{timer, +g, ps}:
      Bool.and(U32.is_eq(timer, tm), line(v, less(k, g)))
    case o:
      False{}

def okl(r: G.Moved, +k: Watch, +tm: U32) -> Bool:
  match r:
    case G.Moved{c, +v}:
      Bool.or(line(v, k), took(c, v, k, tm))

def calm(+c: G.Cell, +v: G.Work, +k: Watch, +tm: U32, y: Fit(v, k)) -> Yes(okl(G.Moved{c, v}, k, tm)):
  T.or_l(line(v, k), took(c, v, k, tm), y)

def rob_go(b: Bool, +from: Nat, +item: Nat, +tm: U32, +ps: +List<B.Partner>, +v: G.Work, +k: Watch, +e: {Nat.is_eq(from, place(k)) == b : Bool}, +z: Fit(v, k)) ->
    Yes(okl(G.Moved{G.Lift{tm, item, ps}, G.stored(G.less_one(G.cell_at(G.cells_of(v), Some{from}), item), False{}, Some{from}, v)}, k, tm)):
  match b:
    case True{}:
      +c = {G.less_one(G.cell_at(G.cells_of(v), Some{from}), item) : Maybe<&2, G.Cell>}
      +v2 = {G.stored(c, False{}, Some{from}, v) : G.Work}
      +k2 = {less(k, item) : Watch}
      T.or_r(line(v2, k), took(G.Lift{tm, item, ps}, v2, k, tm), R.and_i(U32.is_eq(tm, tm), line(v2, k2), M.u32_same(tm),
        stored_ok(c, False{}, Some{from}, v, k2, line_less(v, k, item, z), robbed(G.cell_at(G.cells_of(v), Some{from}), k, item, Some{from}, (%Equal.sym(Nat, from, place(k), A.eq_of_is_eq(from, place(k), e)) : Yes(holds_at(List.get(&2, G.Cell, G.cells_of(v), _), k)); z)))))
    case False{}:
      +c = {G.less_one(G.cell_at(G.cells_of(v), Some{from}), item) : Maybe<&2, G.Cell>}
      +v2 = {G.stored(c, False{}, Some{from}, v) : G.Work}
      calm(G.Lift{tm, item, ps}, v2, k, tm, stored_ok(c, False{}, Some{from}, v, k, z, far_fits(c, k, Some{from}, (%Equal.sym(Bool, Nat.is_eq(from, place(k)), False{}, e) : Yes(Bool.not(_)); {==}))))

def lifted_ok(got: Maybe<&2, G.Work>, +from: Nat, +to: Nat, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +w: G.Work, +k: Watch, +y: Fit(w, k), +z: Yes(ok_work(got, k))) -> Yes(okl(G.lifted(got, from, to, item, ss, now, full, w), k, (now - full : U32))):
  match got:
    case None{}:
      calm(G.Lift{M.lower(now, full), item, B.ranks(B.kept(ss, None{}, None{}))}, G.lose(w), k, (now - full : U32), lose_ok(w, k, y))
    case Some{+v}:
      rob_go(Nat.is_eq(from, place(k)), from, item, (now - full : U32), B.ranks(B.kept(ss, Some{from}, Some{to})), v, k, {==}, z)

def moving_ok(yes: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Watch, +y: Fit(w, k)) -> Yes(okl(G.moving(yes, to, dir, from, item, ss, now, full, parts, t, i, w), k, (now - full : U32))):
  match yes:
    case True{}:
      lifted_ok(G.give(parts, t, Some{to}, dir, B.plain(i), item, w), from, to, item, ss, now, full, w, k, y, give_ok(parts, t, Some{to}, dir, B.plain(i), item, w, k, y))
    case False{}:
      calm(G.Lift{M.lower(now, full), item, B.ranks(B.kept(ss, None{}, None{}))}, w, k, (now - full : U32), y)

def move_ok(to: Maybe<&2, B.Stat>, from: Maybe<&2, B.Stat>, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Watch, +y: Fit(w, k)) -> Yes(okl(G.move(to, from, item, ss, now, full, parts, t, i, w), k, (now - full : U32))):
  match to from:
    case Some{B.Stat{+tk, +td, tu, +tl, tg, tt}} Some{B.Stat{+fk, fd, fu, +fl, fg, +ft}}:
      moving_ok(Bool.or(Bool.not(Nat.is_eq(fl, tl)), Bool.not(ft)), tk, td, fk, item, ss, now, full, parts, t, i, w, k, y)
    case None{} from:
      calm(G.Lift{M.lower(now, full), item, B.ranks(B.kept(ss, None{}, None{}))}, w, k, (now - full : U32), y)
    case Some{B.Stat{tk, td, tu, tl, tg, tt}} None{}:
      calm(G.Lift{M.lower(now, full), item, B.ranks(B.kept(ss, None{}, None{}))}, w, k, (now - full : U32), y)

def act_ok(c: Maybe<&2, G.Chosen>, +gr: G.Grain, +now: U32, +full: U32, +last: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Watch, +y: Fit(w, k)) -> Yes(okl(G.act(c, gr, now, full, last, ps, parts, t, i, w), k, (now - full : U32))):
  match c:
    case None{}:
      calm(G.Lift{M.lower(now, full), last, ps}, w, k, (now - full : U32), y)
    case Some{G.Chosen{+item, +ss}}:
      +so = {G.sort(G.full_of(gr), B.bump(ss), Nil{}) : +List<B.Stat>}
      move_ok(B.first_taker(so), B.last_giver(so), item, so, now, full, parts, t, i, w, k, y)

# (An unloader that has to wait: FloorCalm.)
def lifting_ok(few: Bool, +set: Maybe<&2, Nat>, +kinds: Nat, +gr: G.Grain, +timer: U32, +now: U32, +full: U32, +last: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Watch, +y: Fit(w, k)) ->
    Yes(okl(G.lifting(few, False{}, set, kinds, gr, timer, now, full, last, ps, parts, t, i, w), k, (now - full : U32))):
  match few:
    case True{}:
      calm(G.Lift{timer, last, ps}, w, k, (now - full : U32), y)
    case False{}:
      act_ok(G.choose(set, last, kinds, ps, parts, G.cells_of(w), i, gr), gr, now, full, last, ps, parts, t, i, w, k, y)
