import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorFine.bend as FF
import ./FloorMade.bend as D
import ./FloorRoom.bend as R
import ./FloorSums.bend as U
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M

# Handing an item over adds that item to the count of FloorMade, and no more.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# ---- Stores ----

def ones(yes: Bool, +t: Nat) -> {Nat.mul(M.ones(yes), t) == D.pay(yes, t) : Nat}:
  match yes:
    case True{}:
      A.add_zero(t)
    case False{}:
      {==}

def more_go(h: +List<Nat>, i: Nat, g: Nat, +t: Nat) -> Le(Nat.mul(G.nth0(G.more_at(h, i), g), t), Nat.add(Nat.mul(G.nth0(h, g), t), D.pay(Nat.is_eq(i, g), t))):
  match h i g:
    case Nil{} +i +g:
      A.zero_le(D.pay(Nat.is_eq(i, g), t))
    case Con{+x, r} 0n 0n:
      U.plain([t, Nat.mul(x, t)], U.P{U.V{0n}, U.V{1n}}, U.P{U.V{1n}, U.V{0n}}, {==})
    case Con{x, +r} 0n 1n++q:
      A.le_add_r(Nat.mul(G.nth0(r, q), t), 0n)
    case Con{+x, r} 1n+p 0n:
      A.le_add_r(Nat.mul(x, t), 0n)
    case Con{x, r} 1n+p 1n+q:
      more_go(r, p, q, t)

def more(+k: FF.Orb, +h: +List<Nat>, +i: Nat) -> Le(D.in_store(k, G.more_at(h, i)), Nat.add(D.in_store(k, h), D.wt(k, i))):
  more_go(h, i, D.goal(k), D.ticks(k))

def sub_none(a: Nat) -> {Nat.sub(a, 0n) == a : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+p:
      {==}

def less_go(h: +List<Nat>, i: Nat, g: Nat, +t: Nat, +y: Yes(G.needed(G.nth0(h, i)))) -> Le(Nat.add(Nat.mul(G.nth0(G.less_at(h, i), g), t), D.pay(Nat.is_eq(i, g), t)), Nat.mul(G.nth0(h, g), t)):
  match h i g:
    case Nil{} i g:
      Empty.absurd(Le(Nat.add(Nat.mul(G.nth0(G.less_at(Nil{}, i), g), t), D.pay(Nat.is_eq(i, g), t)), 0n), M.clash(y))
    case Con{0n, r} 0n g:
      Empty.absurd(Le(Nat.add(Nat.mul(G.nth0(0n <> r, g), t), D.pay(Nat.is_eq(0n, g), t)), Nat.mul(G.nth0(0n <> r, g), t)), M.clash(y))
    case Con{1n++x, r} 0n 0n:
      %Equal.sym(Nat, Nat.sub(x, 0n), x, sub_none(x)) : Le(Nat.add(Nat.mul(_, t), t), Nat.add(t, Nat.mul(x, t)))
      U.plain([t, Nat.mul(x, t)], U.P{U.V{1n}, U.V{0n}}, U.P{U.V{0n}, U.V{1n}}, {==})
    case Con{1n+x, +r} 0n 1n++q:
      A.le_of_eq(Nat.add(Nat.mul(G.nth0(r, q), t), 0n), Nat.mul(G.nth0(r, q), t), A.add_zero(Nat.mul(G.nth0(r, q), t)))
    case Con{+x, r} 1n+p 0n:
      A.le_of_eq(Nat.add(Nat.mul(x, t), 0n), Nat.mul(x, t), A.add_zero(Nat.mul(x, t)))
    case Con{x, +r} 1n++p 1n++q:
      less_go(r, p, q, t, y)

def less(+k: FF.Orb, +h: +List<Nat>, +i: Nat, +y: Yes(G.needed(G.nth0(h, i)))) -> Le(Nat.add(D.in_store(k, G.less_at(h, i)), D.wt(k, i)), D.in_store(k, h)):
  less_go(h, i, D.goal(k), D.ticks(k), y)

def sub_one(a: Nat) -> Le(Nat.sub(a, 1n), a):
  match a:
    case 0n:
      {==}
    case 1n++p:
      %Equal.sym(Nat, Nat.sub(p, 0n), p, sub_none(p)) : Le(_, 1n+p)
      A.le_add_l(1n, p)

def less_any_go(h: +List<Nat>, i: Nat, g: Nat, +t: Nat) -> Le(Nat.mul(G.nth0(G.less_at(h, i), g), t), Nat.mul(G.nth0(h, g), t)):
  match h i g:
    case Nil{} i g:
      {==}
    case Con{+x, r} 0n 0n:
      A.mul_le_mul_r(Nat.sub(x, 1n), x, t, sub_one(x))
    case Con{x, +r} 0n 1n++q:
      A.le_refl(Nat.mul(G.nth0(r, q), t))
    case Con{+x, r} 1n+p 0n:
      A.le_refl(Nat.mul(x, t))
    case Con{x, r} 1n+p 1n+q:
      less_any_go(r, p, q, t)

def queue_app(+k: FF.Orb, q: +List<G.Parcel>, +item: Nat, +age: Nat) -> Le(D.in_queue(k, G.add(q, item, age)), Nat.add(D.in_queue(k, q), D.wt(k, item))):
  match q:
    case Nil{}:
      U.plain([D.wt(k, item)], U.P{U.V{0n}, U.O{}}, U.P{U.O{}, U.V{0n}}, {==})
    case Con{G.Parcel{+i, +a}, +r}:
      U.by([D.wt(k, i), D.in_queue(k, G.add(r, item, age)), D.in_queue(k, r), D.wt(k, item)], U.P{U.V{0n}, U.V{1n}}, U.P{U.P{U.V{0n}, U.V{2n}}, U.V{3n}}, U.V{1n}, U.P{U.V{2n}, U.V{3n}}, {==}, queue_app(k, r, item, age))

# ---- Taking in ----

def guard_adds(+k: FF.Orb, ok: Bool, +old: Maybe<&2, G.Cell>, +c: G.Cell, +a: Nat, y: Yes(D.adds(k, old, c, a))) -> Yes(D.all_add(k, old, G.guard(ok, c), a)):
  match ok:
    case True{}:
      y
    case False{}:
      {==}

def push_adds(+k: FF.Orb, load: G.Load, +item: Nat, +y: U32, +low: U32, +low2: U32, +nap: Nat) -> Yes(D.all_add(k, Some{G.Belt{load, low2, nap}}, G.belted(G.push(load, item, y), low), D.wt(k, item))):
  match load:
    case G.Empty{}:
      A.le_refl(D.wt(k, item))
    case G.One{+a, p}:
      A.le_refl(Nat.add(D.wt(k, a), D.wt(k, item)))
    case G.Two{+a, p, +b, q}:
      U.plain([D.wt(k, a), D.wt(k, b), D.wt(k, item)], U.P{U.V{0n}, U.P{U.V{1n}, U.V{2n}}}, U.P{U.P{U.V{0n}, U.V{1n}}, U.V{2n}}, {==})
    case G.Three{a, p, b, q, c, r}:
      {==}

def belt_in_adds(+k: FF.Orb, free: Bool, +load: G.Load, +item: Nat, +y: U32, +low: U32, +nap: Nat) -> Yes(D.all_add(k, Some{G.Belt{load, low, nap}}, G.belt_in(free, load, item, y, low), D.wt(k, item))):
  match free:
    case False{}:
      {==}
    case True{}:
      push_adds(k, load, item, y, low, low, nap)

def belt_adds(+k: FF.Orb, e: M.Exit, +armored: Bool, +belt: Bool, +load: G.Load, +item: Nat, +low: U32, +nap: Nat) -> Yes(D.all_add(k, Some{G.Belt{load, low, nap}}, G.belt_take(e, armored, belt, load, item, low), D.wt(k, item))):
  match e:
    case M.Into{i, +side}:
      belt_in_adds(k, Bool.and(M.open(low, side), Bool.or(Bool.not(armored), Bool.or(belt, Bool.not(side)))), load, item, M.entry(side), low, nap)
    case M.Wall{}:
      {==}
    case M.Sink{}:
      {==}

def hub_adds(+k: FF.Orb, held: Maybe<&2, Nat>, +f: B.From, +item: Nat, +turns: +List<Nat>, +from: Nat, +gate: Bool, +age: Nat) -> Yes(D.all_add(k, Some{G.Held{held, from, gate, age, turns}}, G.hub_take(held, f, item, turns), D.wt(k, item))):
  match held:
    case None{}:
      A.le_refl(D.wt(k, item))
    case Some{i}:
      {==}

def cross_adds(+k: FF.Orb, +near: B.Four, +sn: Bool, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, dir: Game.Rot, +item: Nat, +tock: Bool) ->
    Yes(D.all_add(k, Some{G.Lanes{sn, e, n, w, s}}, G.cross_take(near, sn, e, n, w, s, dir, item, tock), D.wt(k, item))):
  match dir:
    case Game.East{}:
      +xs = {[D.in_queue(k, e), D.in_queue(k, n), D.in_queue(k, w), D.in_queue(k, s), D.wt(k, item), D.in_queue(k, G.add(e, item, B.fresh_age(sn, tock)))] : +List<Nat>}
      guard_adds(k, G.lane_ok(e, B.pick4(near, Game.East{})), Some{G.Lanes{sn, e, n, w, s}}, G.Lanes{sn, G.add(e, item, B.fresh_age(sn, tock)), n, w, s}, D.wt(k, item),
        U.by(xs, U.P{U.P{U.V{5n}, U.V{1n}}, U.P{U.V{2n}, U.V{3n}}}, U.P{U.P{U.P{U.V{0n}, U.V{1n}}, U.P{U.V{2n}, U.V{3n}}}, U.V{4n}}, U.V{5n}, U.P{U.V{0n}, U.V{4n}}, {==}, queue_app(k, e, item, B.fresh_age(sn, tock))))
    case Game.North{}:
      +xs = {[D.in_queue(k, e), D.in_queue(k, n), D.in_queue(k, w), D.in_queue(k, s), D.wt(k, item), D.in_queue(k, G.add(n, item, B.fresh_age(sn, tock)))] : +List<Nat>}
      guard_adds(k, G.lane_ok(n, B.pick4(near, Game.North{})), Some{G.Lanes{sn, e, n, w, s}}, G.Lanes{sn, e, G.add(n, item, B.fresh_age(sn, tock)), w, s}, D.wt(k, item),
        U.by(xs, U.P{U.P{U.V{0n}, U.V{5n}}, U.P{U.V{2n}, U.V{3n}}}, U.P{U.P{U.P{U.V{0n}, U.V{1n}}, U.P{U.V{2n}, U.V{3n}}}, U.V{4n}}, U.V{5n}, U.P{U.V{1n}, U.V{4n}}, {==}, queue_app(k, n, item, B.fresh_age(sn, tock))))
    case Game.West{}:
      +xs = {[D.in_queue(k, e), D.in_queue(k, n), D.in_queue(k, w), D.in_queue(k, s), D.wt(k, item), D.in_queue(k, G.add(w, item, B.fresh_age(sn, tock)))] : +List<Nat>}
      guard_adds(k, G.lane_ok(w, B.pick4(near, Game.West{})), Some{G.Lanes{sn, e, n, w, s}}, G.Lanes{sn, e, n, G.add(w, item, B.fresh_age(sn, tock)), s}, D.wt(k, item),
        U.by(xs, U.P{U.P{U.V{0n}, U.V{1n}}, U.P{U.V{5n}, U.V{3n}}}, U.P{U.P{U.P{U.V{0n}, U.V{1n}}, U.P{U.V{2n}, U.V{3n}}}, U.V{4n}}, U.V{5n}, U.P{U.V{2n}, U.V{4n}}, {==}, queue_app(k, w, item, B.fresh_age(sn, tock))))
    case Game.South{}:
      +xs = {[D.in_queue(k, e), D.in_queue(k, n), D.in_queue(k, w), D.in_queue(k, s), D.wt(k, item), D.in_queue(k, G.add(s, item, B.fresh_age(sn, tock)))] : +List<Nat>}
      guard_adds(k, G.lane_ok(s, B.pick4(near, Game.South{})), Some{G.Lanes{sn, e, n, w, s}}, G.Lanes{sn, e, n, w, G.add(s, item, B.fresh_age(sn, tock))}, D.wt(k, item),
        U.by(xs, U.P{U.P{U.V{0n}, U.V{1n}}, U.P{U.V{2n}, U.V{5n}}}, U.P{U.P{U.P{U.V{0n}, U.V{1n}}, U.P{U.V{2n}, U.V{3n}}}, U.V{4n}}, U.V{5n}, U.P{U.V{3n}, U.V{4n}}, {==}, queue_app(k, s, item, B.fresh_age(sn, tock))))

def same_last(+k: FF.Orb, last: Maybe<&2, Nat>, +item: Nat, +n: Nat, y: Yes(G.is_item(last, item))) -> {D.in_stack(k, last, n) == Nat.mul(n, D.wt(k, item)) : Nat}:
  match last:
    case None{}:
      Empty.absurd({0n == Nat.mul(n, D.wt(k, item)) : Nat}, M.clash(y))
    case Some{+i}:
      Equal.cong(Nat, Nat, z => Nat.mul(n, D.wt(k, z)), i, item, A.eq_of_is_eq(i, item, y))

def stack_adds(+k: FF.Orb, +last: Maybe<&2, Nat>, n: Nat, +item: Nat, y: Yes(Bool.or(Nat.is_eq(n, 0n), G.is_item(last, item)))) -> Le(Nat.add(D.wt(k, item), Nat.mul(n, D.wt(k, item))), Nat.add(D.in_stack(k, last, n), D.wt(k, item))):
  match n:
    case 0n:
      +a = {D.wt(k, item) : Nat}
      A.le_trans(Nat.add(a, 0n), a, Nat.add(D.in_stack(k, last, 0n), a), A.le_of_eq(Nat.add(a, 0n), a, A.add_zero(a)), A.le_add_l(D.in_stack(k, last, 0n), a))
    case 1n++p:
      %Equal.sym(Nat, D.in_stack(k, last, 1n+p), Nat.mul(1n+p, D.wt(k, item)), same_last(k, last, item, 1n+p, y)) : Le(Nat.add(D.wt(k, item), Nat.mul(1n+p, D.wt(k, item))), Nat.add(_, D.wt(k, item)))
      U.plain([D.wt(k, item), Nat.mul(1n+p, D.wt(k, item))], U.P{U.V{0n}, U.V{1n}}, U.P{U.V{1n}, U.V{0n}}, {==})

def tray_adds(+k: FF.Orb, a: Bool, b: Bool, same: Bool, d: Bool, +last: Maybe<&2, Nat>, +item: Nat, +n: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +cool2: Nat, +warm2: Nat, +turn2: Nat, f: Yes(same) -> Yes(Bool.or(Nat.is_eq(n, 0n), G.is_item(last, item)))) ->
    Yes(D.all_add(k, Some{G.Tray{last, n, full, cool, warm, turn}}, G.tray_in(Bool.and(a, Bool.and(b, Bool.and(same, d))), item, n, cool2, warm2, turn2), D.wt(k, item))):
  match a b same d:
    case False{} b same d:
      {==}
    case True{} False{} same d:
      {==}
    case True{} True{} False{} d:
      {==}
    case True{} True{} True{} False{}:
      {==}
    case True{} True{} True{} True{}:
      stack_adds(k, last, n, item, f({==}))

def take_adds(+k: FF.Orb, part: Maybe<&2, G.Part>, cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool) -> Yes(D.all_add(k, cell, G.take(part, cell, dir, f, item, tock), D.wt(k, item))):
  match part:
    case Some{G.Track{speed, +armored, +rot, front, aligned}}:
      match cell:
        case Some{G.Belt{+load, +low, +nap}}:
          belt_adds(k, M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low, nap)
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
          guard_adds(k, Bool.and(G.needed(G.nth0(G.needs_of(m), item)), Nat.is_lt(G.nth0(held, item), G.cap_of(m))), Some{G.Craft{m, held, p, turn}}, G.Craft{m, G.more_at(held, item), p, turn}, D.wt(k, item),
            U.by([D.in_store(k, G.more_at(held, item)), D.in_store(k, held), D.made(k, p), D.wt(k, item)], U.P{U.V{0n}, U.V{2n}}, U.P{U.P{U.V{1n}, U.V{2n}}, U.V{3n}}, U.V{0n}, U.P{U.V{1n}, U.V{3n}}, {==}, more(k, held, item)))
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
          hub_adds(k, held, f, item, turns, from, gate, age)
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
          cross_adds(k, near, sn, e, n, w, s2, dir, item, tock)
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
        case Some{G.Stock{+held, +tk, +turn, +buffer, +ct, +had}}:
          guard_adds(k, Bool.and(Nat.is_lt(G.sum(held), 10n), Bool.or(B.link_of(f), B.not_ahead(to, dir))), Some{G.Stock{held, tk, turn, buffer, ct, had}}, G.Stock{G.more_at(held, item), tk, turn, buffer, ct, had}, D.wt(k, item),
            U.by([D.in_store(k, G.more_at(held, item)), D.in_store(k, held), D.in_queue(k, buffer), D.wt(k, item)], U.P{U.V{0n}, U.V{2n}}, U.P{U.P{U.V{1n}, U.V{2n}}, U.V{3n}}, U.V{0n}, U.P{U.V{1n}, U.V{3n}}, {==}, more(k, held, item)))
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
        case Some{G.Tray{+last, +n, +full, +cool, +warm, +turn}}:
          tray_adds(k, B.loads(dock), Nat.is_eq(warm, 0n), Bool.or(Nat.is_eq(n, 0n), G.is_item(last, item)), Bool.and(Nat.is_lt(n, 10n), Bool.not(B.is_place(front, B.index_of(f)))), last, item, n, full, cool, warm, turn, cool, warm, turn, z => z)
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

# Only a belt wakes.
def awake(got: Maybe<&2, G.Cell>, +part: Maybe<&2, G.Part>) -> Yes(D.hush(part, got, False{})):
  match got:
    case None{}:
      {==}
    case Some{c}:
      {==}

def track_hush(got: Maybe<&2, G.Cell>, woke: Bool, +speed: U32, +armored: Bool, +rot: Game.Rot, +front: Maybe<&2, Nat>, +aligned: Bool) -> Yes(D.hush(Some{G.Track{speed, armored, rot, front, aligned}}, got, woke)):
  match got woke:
    case None{} woke:
      {==}
    case Some{c} False{}:
      {==}
    case Some{c} True{}:
      {==}

def take_hush(part: Maybe<&2, G.Part>, cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool) -> Yes(D.hush(part, G.take(part, cell, dir, f, item, tock), G.asleep(cell))):
  match part:
    case Some{G.Track{+speed, +armored, +rot, +front, +aligned}}:
      match cell:
        case Some{G.Belt{+load, +low, +nap}}:
          track_hush(G.belt_take(M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low), Nat.is_eq(nap, 60n), speed, armored, rot, front, aligned)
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
    case None{}:
      match cell:
        case Some{G.Belt{+load, +low, +nap}}:
          {==}
        case None{}:
          awake(G.take(None{}, None{}, dir, f, item, tock), None{})
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          awake(G.take(None{}, Some{G.Craft{mk, hd, pg, tn}}, dir, f, item, tock), None{})
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          awake(G.take(None{}, Some{G.Held{it, fr, gt, ag, ts}}, dir, f, item, tock), None{})
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          awake(G.take(None{}, Some{G.Lanes{sn, e1, n1, w1, s1}}, dir, f, item, tock), None{})
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          awake(G.take(None{}, Some{G.Stock{hd, tk, tn, bf, ct, hh}}, dir, f, item, tock), None{})
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          awake(G.take(None{}, Some{G.Flips{e1, n1, w1, s1}}, dir, f, item, tock), None{})
        case Some{G.Lift{+tm, +ls, +pp}}:
          awake(G.take(None{}, Some{G.Lift{tm, ls, pp}}, dir, f, item, tock), None{})
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          awake(G.take(None{}, Some{G.Tray{ls, ct, fl, cl, wm, tn}}, dir, f, item, tock), None{})
        case Some{G.Still{}}:
          awake(G.take(None{}, Some{G.Still{}}, dir, f, item, tock), None{})
    case Some{G.Oven{+qpw, +qlt, +qgn, +qfu, +qnr}}:
      match cell:
        case Some{G.Belt{+load, +low, +nap}}:
          {==}
        case None{}:
          awake(G.take(Some{G.Oven{qpw, qlt, qgn, qfu, qnr}}, None{}, dir, f, item, tock), Some{G.Oven{qpw, qlt, qgn, qfu, qnr}})
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          awake(G.take(Some{G.Oven{qpw, qlt, qgn, qfu, qnr}}, Some{G.Craft{mk, hd, pg, tn}}, dir, f, item, tock), Some{G.Oven{qpw, qlt, qgn, qfu, qnr}})
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          awake(G.take(Some{G.Oven{qpw, qlt, qgn, qfu, qnr}}, Some{G.Held{it, fr, gt, ag, ts}}, dir, f, item, tock), Some{G.Oven{qpw, qlt, qgn, qfu, qnr}})
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          awake(G.take(Some{G.Oven{qpw, qlt, qgn, qfu, qnr}}, Some{G.Lanes{sn, e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Oven{qpw, qlt, qgn, qfu, qnr}})
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          awake(G.take(Some{G.Oven{qpw, qlt, qgn, qfu, qnr}}, Some{G.Stock{hd, tk, tn, bf, ct, hh}}, dir, f, item, tock), Some{G.Oven{qpw, qlt, qgn, qfu, qnr}})
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          awake(G.take(Some{G.Oven{qpw, qlt, qgn, qfu, qnr}}, Some{G.Flips{e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Oven{qpw, qlt, qgn, qfu, qnr}})
        case Some{G.Lift{+tm, +ls, +pp}}:
          awake(G.take(Some{G.Oven{qpw, qlt, qgn, qfu, qnr}}, Some{G.Lift{tm, ls, pp}}, dir, f, item, tock), Some{G.Oven{qpw, qlt, qgn, qfu, qnr}})
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          awake(G.take(Some{G.Oven{qpw, qlt, qgn, qfu, qnr}}, Some{G.Tray{ls, ct, fl, cl, wm, tn}}, dir, f, item, tock), Some{G.Oven{qpw, qlt, qgn, qfu, qnr}})
        case Some{G.Still{}}:
          awake(G.take(Some{G.Oven{qpw, qlt, qgn, qfu, qnr}}, Some{G.Still{}}, dir, f, item, tock), Some{G.Oven{qpw, qlt, qgn, qfu, qnr}})
    case Some{G.Hub{+qnr}}:
      match cell:
        case Some{G.Belt{+load, +low, +nap}}:
          {==}
        case None{}:
          awake(G.take(Some{G.Hub{qnr}}, None{}, dir, f, item, tock), Some{G.Hub{qnr}})
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          awake(G.take(Some{G.Hub{qnr}}, Some{G.Craft{mk, hd, pg, tn}}, dir, f, item, tock), Some{G.Hub{qnr}})
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          awake(G.take(Some{G.Hub{qnr}}, Some{G.Held{it, fr, gt, ag, ts}}, dir, f, item, tock), Some{G.Hub{qnr}})
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          awake(G.take(Some{G.Hub{qnr}}, Some{G.Lanes{sn, e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Hub{qnr}})
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          awake(G.take(Some{G.Hub{qnr}}, Some{G.Stock{hd, tk, tn, bf, ct, hh}}, dir, f, item, tock), Some{G.Hub{qnr}})
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          awake(G.take(Some{G.Hub{qnr}}, Some{G.Flips{e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Hub{qnr}})
        case Some{G.Lift{+tm, +ls, +pp}}:
          awake(G.take(Some{G.Hub{qnr}}, Some{G.Lift{tm, ls, pp}}, dir, f, item, tock), Some{G.Hub{qnr}})
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          awake(G.take(Some{G.Hub{qnr}}, Some{G.Tray{ls, ct, fl, cl, wm, tn}}, dir, f, item, tock), Some{G.Hub{qnr}})
        case Some{G.Still{}}:
          awake(G.take(Some{G.Hub{qnr}}, Some{G.Still{}}, dir, f, item, tock), Some{G.Hub{qnr}})
    case Some{G.Cross{+qnr}}:
      match cell:
        case Some{G.Belt{+load, +low, +nap}}:
          {==}
        case None{}:
          awake(G.take(Some{G.Cross{qnr}}, None{}, dir, f, item, tock), Some{G.Cross{qnr}})
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          awake(G.take(Some{G.Cross{qnr}}, Some{G.Craft{mk, hd, pg, tn}}, dir, f, item, tock), Some{G.Cross{qnr}})
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          awake(G.take(Some{G.Cross{qnr}}, Some{G.Held{it, fr, gt, ag, ts}}, dir, f, item, tock), Some{G.Cross{qnr}})
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          awake(G.take(Some{G.Cross{qnr}}, Some{G.Lanes{sn, e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Cross{qnr}})
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          awake(G.take(Some{G.Cross{qnr}}, Some{G.Stock{hd, tk, tn, bf, ct, hh}}, dir, f, item, tock), Some{G.Cross{qnr}})
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          awake(G.take(Some{G.Cross{qnr}}, Some{G.Flips{e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Cross{qnr}})
        case Some{G.Lift{+tm, +ls, +pp}}:
          awake(G.take(Some{G.Cross{qnr}}, Some{G.Lift{tm, ls, pp}}, dir, f, item, tock), Some{G.Cross{qnr}})
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          awake(G.take(Some{G.Cross{qnr}}, Some{G.Tray{ls, ct, fl, cl, wm, tn}}, dir, f, item, tock), Some{G.Cross{qnr}})
        case Some{G.Still{}}:
          awake(G.take(Some{G.Cross{qnr}}, Some{G.Still{}}, dir, f, item, tock), Some{G.Cross{qnr}})
    case Some{G.Span{+qph, +qpw, +qtt, +qop, +qnr}}:
      match cell:
        case Some{G.Belt{+load, +low, +nap}}:
          {==}
        case None{}:
          awake(G.take(Some{G.Span{qph, qpw, qtt, qop, qnr}}, None{}, dir, f, item, tock), Some{G.Span{qph, qpw, qtt, qop, qnr}})
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          awake(G.take(Some{G.Span{qph, qpw, qtt, qop, qnr}}, Some{G.Craft{mk, hd, pg, tn}}, dir, f, item, tock), Some{G.Span{qph, qpw, qtt, qop, qnr}})
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          awake(G.take(Some{G.Span{qph, qpw, qtt, qop, qnr}}, Some{G.Held{it, fr, gt, ag, ts}}, dir, f, item, tock), Some{G.Span{qph, qpw, qtt, qop, qnr}})
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          awake(G.take(Some{G.Span{qph, qpw, qtt, qop, qnr}}, Some{G.Lanes{sn, e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Span{qph, qpw, qtt, qop, qnr}})
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          awake(G.take(Some{G.Span{qph, qpw, qtt, qop, qnr}}, Some{G.Stock{hd, tk, tn, bf, ct, hh}}, dir, f, item, tock), Some{G.Span{qph, qpw, qtt, qop, qnr}})
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          awake(G.take(Some{G.Span{qph, qpw, qtt, qop, qnr}}, Some{G.Flips{e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Span{qph, qpw, qtt, qop, qnr}})
        case Some{G.Lift{+tm, +ls, +pp}}:
          awake(G.take(Some{G.Span{qph, qpw, qtt, qop, qnr}}, Some{G.Lift{tm, ls, pp}}, dir, f, item, tock), Some{G.Span{qph, qpw, qtt, qop, qnr}})
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          awake(G.take(Some{G.Span{qph, qpw, qtt, qop, qnr}}, Some{G.Tray{ls, ct, fl, cl, wm, tn}}, dir, f, item, tock), Some{G.Span{qph, qpw, qtt, qop, qnr}})
        case Some{G.Still{}}:
          awake(G.take(Some{G.Span{qph, qpw, qtt, qop, qnr}}, Some{G.Still{}}, dir, f, item, tock), Some{G.Span{qph, qpw, qtt, qop, qnr}})
    case Some{G.Gate{+qkd, +qit, +qnr}}:
      match cell:
        case Some{G.Belt{+load, +low, +nap}}:
          {==}
        case None{}:
          awake(G.take(Some{G.Gate{qkd, qit, qnr}}, None{}, dir, f, item, tock), Some{G.Gate{qkd, qit, qnr}})
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          awake(G.take(Some{G.Gate{qkd, qit, qnr}}, Some{G.Craft{mk, hd, pg, tn}}, dir, f, item, tock), Some{G.Gate{qkd, qit, qnr}})
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          awake(G.take(Some{G.Gate{qkd, qit, qnr}}, Some{G.Held{it, fr, gt, ag, ts}}, dir, f, item, tock), Some{G.Gate{qkd, qit, qnr}})
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          awake(G.take(Some{G.Gate{qkd, qit, qnr}}, Some{G.Lanes{sn, e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Gate{qkd, qit, qnr}})
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          awake(G.take(Some{G.Gate{qkd, qit, qnr}}, Some{G.Stock{hd, tk, tn, bf, ct, hh}}, dir, f, item, tock), Some{G.Gate{qkd, qit, qnr}})
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          awake(G.take(Some{G.Gate{qkd, qit, qnr}}, Some{G.Flips{e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Gate{qkd, qit, qnr}})
        case Some{G.Lift{+tm, +ls, +pp}}:
          awake(G.take(Some{G.Gate{qkd, qit, qnr}}, Some{G.Lift{tm, ls, pp}}, dir, f, item, tock), Some{G.Gate{qkd, qit, qnr}})
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          awake(G.take(Some{G.Gate{qkd, qit, qnr}}, Some{G.Tray{ls, ct, fl, cl, wm, tn}}, dir, f, item, tock), Some{G.Gate{qkd, qit, qnr}})
        case Some{G.Still{}}:
          awake(G.take(Some{G.Gate{qkd, qit, qnr}}, Some{G.Still{}}, dir, f, item, tock), Some{G.Gate{qkd, qit, qnr}})
    case Some{G.Lifter{+qit, +qks, +qgr, +qun, +qfu}}:
      match cell:
        case Some{G.Belt{+load, +low, +nap}}:
          {==}
        case None{}:
          awake(G.take(Some{G.Lifter{qit, qks, qgr, qun, qfu}}, None{}, dir, f, item, tock), Some{G.Lifter{qit, qks, qgr, qun, qfu}})
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          awake(G.take(Some{G.Lifter{qit, qks, qgr, qun, qfu}}, Some{G.Craft{mk, hd, pg, tn}}, dir, f, item, tock), Some{G.Lifter{qit, qks, qgr, qun, qfu}})
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          awake(G.take(Some{G.Lifter{qit, qks, qgr, qun, qfu}}, Some{G.Held{it, fr, gt, ag, ts}}, dir, f, item, tock), Some{G.Lifter{qit, qks, qgr, qun, qfu}})
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          awake(G.take(Some{G.Lifter{qit, qks, qgr, qun, qfu}}, Some{G.Lanes{sn, e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Lifter{qit, qks, qgr, qun, qfu}})
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          awake(G.take(Some{G.Lifter{qit, qks, qgr, qun, qfu}}, Some{G.Stock{hd, tk, tn, bf, ct, hh}}, dir, f, item, tock), Some{G.Lifter{qit, qks, qgr, qun, qfu}})
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          awake(G.take(Some{G.Lifter{qit, qks, qgr, qun, qfu}}, Some{G.Flips{e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Lifter{qit, qks, qgr, qun, qfu}})
        case Some{G.Lift{+tm, +ls, +pp}}:
          awake(G.take(Some{G.Lifter{qit, qks, qgr, qun, qfu}}, Some{G.Lift{tm, ls, pp}}, dir, f, item, tock), Some{G.Lifter{qit, qks, qgr, qun, qfu}})
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          awake(G.take(Some{G.Lifter{qit, qks, qgr, qun, qfu}}, Some{G.Tray{ls, ct, fl, cl, wm, tn}}, dir, f, item, tock), Some{G.Lifter{qit, qks, qgr, qun, qfu}})
        case Some{G.Still{}}:
          awake(G.take(Some{G.Lifter{qit, qks, qgr, qun, qfu}}, Some{G.Still{}}, dir, f, item, tock), Some{G.Lifter{qit, qks, qgr, qun, qfu}})
    case Some{G.Stack{+qdk, +qfr, +qnr}}:
      match cell:
        case Some{G.Belt{+load, +low, +nap}}:
          {==}
        case None{}:
          awake(G.take(Some{G.Stack{qdk, qfr, qnr}}, None{}, dir, f, item, tock), Some{G.Stack{qdk, qfr, qnr}})
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          awake(G.take(Some{G.Stack{qdk, qfr, qnr}}, Some{G.Craft{mk, hd, pg, tn}}, dir, f, item, tock), Some{G.Stack{qdk, qfr, qnr}})
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          awake(G.take(Some{G.Stack{qdk, qfr, qnr}}, Some{G.Held{it, fr, gt, ag, ts}}, dir, f, item, tock), Some{G.Stack{qdk, qfr, qnr}})
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          awake(G.take(Some{G.Stack{qdk, qfr, qnr}}, Some{G.Lanes{sn, e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Stack{qdk, qfr, qnr}})
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          awake(G.take(Some{G.Stack{qdk, qfr, qnr}}, Some{G.Stock{hd, tk, tn, bf, ct, hh}}, dir, f, item, tock), Some{G.Stack{qdk, qfr, qnr}})
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          awake(G.take(Some{G.Stack{qdk, qfr, qnr}}, Some{G.Flips{e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Stack{qdk, qfr, qnr}})
        case Some{G.Lift{+tm, +ls, +pp}}:
          awake(G.take(Some{G.Stack{qdk, qfr, qnr}}, Some{G.Lift{tm, ls, pp}}, dir, f, item, tock), Some{G.Stack{qdk, qfr, qnr}})
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          awake(G.take(Some{G.Stack{qdk, qfr, qnr}}, Some{G.Tray{ls, ct, fl, cl, wm, tn}}, dir, f, item, tock), Some{G.Stack{qdk, qfr, qnr}})
        case Some{G.Still{}}:
          awake(G.take(Some{G.Stack{qdk, qfr, qnr}}, Some{G.Still{}}, dir, f, item, tock), Some{G.Stack{qdk, qfr, qnr}})
    case Some{G.Sink{+qgl}}:
      match cell:
        case Some{G.Belt{+load, +low, +nap}}:
          {==}
        case None{}:
          awake(G.take(Some{G.Sink{qgl}}, None{}, dir, f, item, tock), Some{G.Sink{qgl}})
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          awake(G.take(Some{G.Sink{qgl}}, Some{G.Craft{mk, hd, pg, tn}}, dir, f, item, tock), Some{G.Sink{qgl}})
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          awake(G.take(Some{G.Sink{qgl}}, Some{G.Held{it, fr, gt, ag, ts}}, dir, f, item, tock), Some{G.Sink{qgl}})
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          awake(G.take(Some{G.Sink{qgl}}, Some{G.Lanes{sn, e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Sink{qgl}})
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          awake(G.take(Some{G.Sink{qgl}}, Some{G.Stock{hd, tk, tn, bf, ct, hh}}, dir, f, item, tock), Some{G.Sink{qgl}})
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          awake(G.take(Some{G.Sink{qgl}}, Some{G.Flips{e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Sink{qgl}})
        case Some{G.Lift{+tm, +ls, +pp}}:
          awake(G.take(Some{G.Sink{qgl}}, Some{G.Lift{tm, ls, pp}}, dir, f, item, tock), Some{G.Sink{qgl}})
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          awake(G.take(Some{G.Sink{qgl}}, Some{G.Tray{ls, ct, fl, cl, wm, tn}}, dir, f, item, tock), Some{G.Sink{qgl}})
        case Some{G.Still{}}:
          awake(G.take(Some{G.Sink{qgl}}, Some{G.Still{}}, dir, f, item, tock), Some{G.Sink{qgl}})
    case Some{G.Fixed{}}:
      match cell:
        case Some{G.Belt{+load, +low, +nap}}:
          {==}
        case None{}:
          awake(G.take(Some{G.Fixed{}}, None{}, dir, f, item, tock), Some{G.Fixed{}})
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          awake(G.take(Some{G.Fixed{}}, Some{G.Craft{mk, hd, pg, tn}}, dir, f, item, tock), Some{G.Fixed{}})
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          awake(G.take(Some{G.Fixed{}}, Some{G.Held{it, fr, gt, ag, ts}}, dir, f, item, tock), Some{G.Fixed{}})
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          awake(G.take(Some{G.Fixed{}}, Some{G.Lanes{sn, e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Fixed{}})
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          awake(G.take(Some{G.Fixed{}}, Some{G.Stock{hd, tk, tn, bf, ct, hh}}, dir, f, item, tock), Some{G.Fixed{}})
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          awake(G.take(Some{G.Fixed{}}, Some{G.Flips{e1, n1, w1, s1}}, dir, f, item, tock), Some{G.Fixed{}})
        case Some{G.Lift{+tm, +ls, +pp}}:
          awake(G.take(Some{G.Fixed{}}, Some{G.Lift{tm, ls, pp}}, dir, f, item, tock), Some{G.Fixed{}})
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          awake(G.take(Some{G.Fixed{}}, Some{G.Tray{ls, ct, fl, cl, wm, tn}}, dir, f, item, tock), Some{G.Fixed{}})
        case Some{G.Still{}}:
          awake(G.take(Some{G.Fixed{}}, Some{G.Still{}}, dir, f, item, tock), Some{G.Fixed{}})
