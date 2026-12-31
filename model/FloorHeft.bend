import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorFine.bend as FF
import ./FloorMade.bend as D
import ./FloorRoom.bend as R
import ./FloorSums.bend as U
import ./FloorTouch.bend as T
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M

# What a cell counts of the goal (FloorMade.mass) never gets less by what the block
# is handed.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# As FloorMade.mass, but a plastanium conveyor that isn't full counts nothing. Such a
# one is empty in every print (FloorFine.fine).
def heft(+k: FF.Orb, c: G.Cell) -> Nat:
  match c:
    case G.Tray{last, n, full, cool, warm, turn}:
      D.pay(full, D.in_stack(k, last, n))
    case G.Belt{+load, +low, +nap}:
      D.mass(k, G.Belt{load, low, nap})
    case G.Craft{+mk, +hd, +pg, +tn}:
      D.mass(k, G.Craft{mk, hd, pg, tn})
    case G.Held{+it, +fr, +gt, +ag, +ts}:
      D.mass(k, G.Held{it, fr, gt, ag, ts})
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      D.mass(k, G.Lanes{sn, e1, n1, w1, s1})
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      D.mass(k, G.Stock{hd, tk, tn, bf, ct, hh})
    case G.Flips{+e1, +n1, +w1, +s1}:
      D.mass(k, G.Flips{e1, n1, w1, s1})
    case G.Lift{+tm, +ls, +pp}:
      D.mass(k, G.Lift{tm, ls, pp})
    case G.Still{}:
      D.mass(k, G.Still{})

# The cell counts v or more.
def AtLeast(+k: FF.Orb, +v: Nat, c: Maybe<&2, G.Cell>) -> Data:
  match c:
    case None{}:
      Unit
    case Some{+d}:
      Le(v, heft(k, d))

def pay_le(yes: Bool, +n: Nat) -> Le(D.pay(yes, n), n):
  match yes:
    case True{}:
      A.le_refl(n)
    case False{}:
      A.zero_le(n)

def heft_le(+k: FF.Orb, c: G.Cell) -> Le(heft(k, c), D.mass(k, c)):
  match c:
    case G.Tray{+last, +n, +full, cool, warm, turn}:
      pay_le(full, D.in_stack(k, last, n))
    case G.Belt{+qload, +qlow, +qnap}:
      A.le_refl(D.mass(k, G.Belt{qload, qlow, qnap}))
    case G.Craft{+qmk, +qhd, +qpg, +qtn}:
      A.le_refl(D.mass(k, G.Craft{qmk, qhd, qpg, qtn}))
    case G.Held{+qit, +qfr, +qgt, +qag, +qts}:
      A.le_refl(D.mass(k, G.Held{qit, qfr, qgt, qag, qts}))
    case G.Lanes{+qsn, +qe1, +qn1, +qw1, +qs1}:
      A.le_refl(D.mass(k, G.Lanes{qsn, qe1, qn1, qw1, qs1}))
    case G.Stock{+qhd, +qtk, +qtn, +qbf, +qct, +qhh}:
      A.le_refl(D.mass(k, G.Stock{qhd, qtk, qtn, qbf, qct, qhh}))
    case G.Flips{+qe1, +qn1, +qw1, +qs1}:
      A.le_refl(D.mass(k, G.Flips{qe1, qn1, qw1, qs1}))
    case G.Lift{+qtm, +qls, +qpp}:
      A.le_refl(D.mass(k, G.Lift{qtm, qls, qpp}))
    case G.Still{}:
      A.le_refl(D.mass(k, G.Still{}))

def stack_zero(+k: FF.Orb, last: Maybe<&2, Nat>, n: Nat, y: Yes(Nat.is_eq(n, 0n))) -> {0n == D.in_stack(k, last, n) : Nat}:
  match last n:
    case None{} n:
      {==}
    case Some{i} 0n:
      {==}
    case Some{+i} 1n++p:
      Empty.absurd({0n == D.in_stack(k, Some{i}, 1n+p) : Nat}, M.clash(y))

def heft_same(+k: FF.Orb, c: G.Cell, y: Yes(FF.fine(c, k))) -> {heft(k, c) == D.mass(k, c) : Nat}:
  match c:
    case G.Tray{+last, +n, True{}, cool, warm, turn}:
      {==}
    case G.Tray{+last, +n, False{}, cool, warm, turn}:
      stack_zero(k, last, n, y)
    case G.Belt{+load, +low, +nap}:
      {==}
    case G.Craft{+mk, +hd, +pg, +tn}:
      {==}
    case G.Held{+it, +fr, +gt, +ag, +ts}:
      {==}
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      {==}
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      {==}
    case G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case G.Lift{+tm, +ls, +pp}:
      {==}
    case G.Still{}:
      {==}

def guard_more(+k: FF.Orb, +v: Nat, ok: Bool, +c: G.Cell, y: Le(v, heft(k, c))) -> AtLeast(k, v, G.guard(ok, c)):
  match ok:
    case True{}:
      y
    case False{}:
      Unit{}

def more_go(h: +List<Nat>, i: Nat, g: Nat) -> Le(G.nth0(h, g), G.nth0(G.more_at(h, i), g)):
  match h i g:
    case Nil{} i g:
      {==}
    case Con{+x, r} 0n 0n:
      A.le_add_l(1n, x)
    case Con{+x, +r} 0n 1n++q:
      A.le_refl(G.nth0(r, q))
    case Con{+x, r} 1n+p 0n:
      A.le_refl(x)
    case Con{x, r} 1n+p 1n+q:
      more_go(r, p, q)

def store_more(+k: FF.Orb, +h: +List<Nat>, +i: Nat) -> Le(D.in_store(k, h), D.in_store(k, G.more_at(h, i))):
  A.mul_le_mul_r(G.nth0(h, D.goal(k)), G.nth0(G.more_at(h, i), D.goal(k)), D.ticks(k), more_go(h, i, D.goal(k)))

def queue_more(+k: FF.Orb, q: +List<G.Parcel>, +item: Nat, +age: Nat) -> Le(D.in_queue(k, q), D.in_queue(k, G.add(q, item, age))):
  match q:
    case Nil{}:
      A.zero_le(D.in_queue(k, G.add(Nil{}, item, age)))
    case Con{G.Parcel{+i, +a}, +r}:
      A.add_le_add_l(D.wt(k, i), D.in_queue(k, r), D.in_queue(k, G.add(r, item, age)), queue_more(k, r, item, age))

def push_more(+k: FF.Orb, +v: Nat, load: G.Load, +item: Nat, +y: U32, +low: U32, h: Le(v, D.in_load(k, load))) -> AtLeast(k, v, G.belted(G.push(load, item, y), low)):
  match load:
    case G.Empty{}:
      A.le_trans(v, 0n, D.wt(k, item), h, A.zero_le(D.wt(k, item)))
    case G.One{+a, p}:
      A.le_trans(v, D.wt(k, a), Nat.add(D.wt(k, a), D.wt(k, item)), h, A.le_add_r(D.wt(k, a), D.wt(k, item)))
    case G.Two{+a, p, +b, q}:
      A.le_trans(v, Nat.add(D.wt(k, a), D.wt(k, b)), Nat.add(D.wt(k, a), Nat.add(D.wt(k, b), D.wt(k, item))), h,
        U.plain([D.wt(k, a), D.wt(k, b), D.wt(k, item)], U.P{U.V{0n}, U.V{1n}}, U.P{U.V{0n}, U.P{U.V{1n}, U.V{2n}}}, {==}))
    case G.Three{a, p, b, q, c, r}:
      Unit{}

def belt_in_more(+k: FF.Orb, +v: Nat, free: Bool, +load: G.Load, +item: Nat, +y: U32, +low: U32, h: Le(v, D.in_load(k, load))) -> AtLeast(k, v, G.belt_in(free, load, item, y, low)):
  match free:
    case False{}:
      Unit{}
    case True{}:
      push_more(k, v, load, item, y, low, h)

def belt_more(+k: FF.Orb, +v: Nat, e: M.Exit, +armored: Bool, +belt: Bool, +load: G.Load, +item: Nat, +low: U32, h: Le(v, D.in_load(k, load))) -> AtLeast(k, v, G.belt_take(e, armored, belt, load, item, low)):
  match e:
    case M.Into{i, +side}:
      belt_in_more(k, v, Bool.and(M.open(low, side), Bool.or(Bool.not(armored), Bool.or(belt, Bool.not(side)))), load, item, M.entry(side), low, h)
    case M.Wall{}:
      Unit{}
    case M.Sink{}:
      Unit{}

def hub_more(+k: FF.Orb, +v: Nat, held: Maybe<&2, Nat>, +f: B.From, +item: Nat, +turns: +List<Nat>, h: Le(v, D.wts(k, held))) -> AtLeast(k, v, G.hub_take(held, f, item, turns)):
  match held:
    case None{}:
      A.le_trans(v, 0n, D.wt(k, item), h, A.zero_le(D.wt(k, item)))
    case Some{i}:
      Unit{}

def cross_more(+k: FF.Orb, +v: Nat, +near: B.Four, +sn: Bool, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, dir: Game.Rot, +item: Nat, +tock: Bool,
    +h: Le(v, Nat.add(Nat.add(D.in_queue(k, e), D.in_queue(k, n)), Nat.add(D.in_queue(k, w), D.in_queue(k, s))))) -> AtLeast(k, v, G.cross_take(near, sn, e, n, w, s, dir, item, tock)):
  match dir:
    case Game.East{}:
      guard_more(k, v, G.lane_ok(e, B.pick4(near, Game.East{})), G.Lanes{sn, G.add(e, item, B.fresh_age(sn, tock)), n, w, s},
        A.le_trans(v, Nat.add(Nat.add(D.in_queue(k, e), D.in_queue(k, n)), Nat.add(D.in_queue(k, w), D.in_queue(k, s))), Nat.add(Nat.add(D.in_queue(k, G.add(e, item, B.fresh_age(sn, tock))), D.in_queue(k, n)), Nat.add(D.in_queue(k, w), D.in_queue(k, s))), h, U.by([D.in_queue(k, e), D.in_queue(k, n), D.in_queue(k, w), D.in_queue(k, s), D.in_queue(k, G.add(e, item, B.fresh_age(sn, tock)))], U.P{U.P{U.V{0n}, U.V{1n}}, U.P{U.V{2n}, U.V{3n}}}, U.P{U.P{U.V{4n}, U.V{1n}}, U.P{U.V{2n}, U.V{3n}}}, U.V{0n}, U.V{4n}, {==}, queue_more(k, e, item, B.fresh_age(sn, tock)))))
    case Game.North{}:
      guard_more(k, v, G.lane_ok(n, B.pick4(near, Game.North{})), G.Lanes{sn, e, G.add(n, item, B.fresh_age(sn, tock)), w, s},
        A.le_trans(v, Nat.add(Nat.add(D.in_queue(k, e), D.in_queue(k, n)), Nat.add(D.in_queue(k, w), D.in_queue(k, s))), Nat.add(Nat.add(D.in_queue(k, e), D.in_queue(k, G.add(n, item, B.fresh_age(sn, tock)))), Nat.add(D.in_queue(k, w), D.in_queue(k, s))), h, U.by([D.in_queue(k, e), D.in_queue(k, n), D.in_queue(k, w), D.in_queue(k, s), D.in_queue(k, G.add(n, item, B.fresh_age(sn, tock)))], U.P{U.P{U.V{0n}, U.V{1n}}, U.P{U.V{2n}, U.V{3n}}}, U.P{U.P{U.V{0n}, U.V{4n}}, U.P{U.V{2n}, U.V{3n}}}, U.V{1n}, U.V{4n}, {==}, queue_more(k, n, item, B.fresh_age(sn, tock)))))
    case Game.West{}:
      guard_more(k, v, G.lane_ok(w, B.pick4(near, Game.West{})), G.Lanes{sn, e, n, G.add(w, item, B.fresh_age(sn, tock)), s},
        A.le_trans(v, Nat.add(Nat.add(D.in_queue(k, e), D.in_queue(k, n)), Nat.add(D.in_queue(k, w), D.in_queue(k, s))), Nat.add(Nat.add(D.in_queue(k, e), D.in_queue(k, n)), Nat.add(D.in_queue(k, G.add(w, item, B.fresh_age(sn, tock))), D.in_queue(k, s))), h, U.by([D.in_queue(k, e), D.in_queue(k, n), D.in_queue(k, w), D.in_queue(k, s), D.in_queue(k, G.add(w, item, B.fresh_age(sn, tock)))], U.P{U.P{U.V{0n}, U.V{1n}}, U.P{U.V{2n}, U.V{3n}}}, U.P{U.P{U.V{0n}, U.V{1n}}, U.P{U.V{4n}, U.V{3n}}}, U.V{2n}, U.V{4n}, {==}, queue_more(k, w, item, B.fresh_age(sn, tock)))))
    case Game.South{}:
      guard_more(k, v, G.lane_ok(s, B.pick4(near, Game.South{})), G.Lanes{sn, e, n, w, G.add(s, item, B.fresh_age(sn, tock))},
        A.le_trans(v, Nat.add(Nat.add(D.in_queue(k, e), D.in_queue(k, n)), Nat.add(D.in_queue(k, w), D.in_queue(k, s))), Nat.add(Nat.add(D.in_queue(k, e), D.in_queue(k, n)), Nat.add(D.in_queue(k, w), D.in_queue(k, G.add(s, item, B.fresh_age(sn, tock))))), h, U.by([D.in_queue(k, e), D.in_queue(k, n), D.in_queue(k, w), D.in_queue(k, s), D.in_queue(k, G.add(s, item, B.fresh_age(sn, tock)))], U.P{U.P{U.V{0n}, U.V{1n}}, U.P{U.V{2n}, U.V{3n}}}, U.P{U.P{U.V{0n}, U.V{1n}}, U.P{U.V{2n}, U.V{4n}}}, U.V{3n}, U.V{4n}, {==}, queue_more(k, s, item, B.fresh_age(sn, tock)))))

def last_of(+k: FF.Orb, last: Maybe<&2, Nat>, +item: Nat, n: Nat, y: Yes(Bool.or(Nat.is_eq(n, 0n), G.is_item(last, item)))) -> Le(D.in_stack(k, last, n), Nat.mul(n, D.wt(k, item))):
  match last n:
    case None{} n:
      A.zero_le(Nat.mul(n, D.wt(k, item)))
    case Some{+i} 0n:
      {==}
    case Some{+i} 1n++p:
      %A.eq_of_is_eq(i, item, y) : Le(Nat.mul(1n+p, D.wt(k, i)), Nat.mul(1n+p, D.wt(k, _)))
      A.le_refl(Nat.mul(1n+p, D.wt(k, i)))

def tray_in_more(+k: FF.Orb, +v: Nat, a: Bool, b: Bool, same: Bool, d: Bool, +last: Maybe<&2, Nat>, +item: Nat, +n: Nat, +cool: Nat, +warm: Nat, +turn: Nat, f: Yes(same) -> Yes(Bool.or(Nat.is_eq(n, 0n), G.is_item(last, item))), +h: Le(v, D.in_stack(k, last, n))) ->
    AtLeast(k, v, G.tray_in(Bool.and(a, Bool.and(b, Bool.and(same, d))), item, n, cool, warm, turn)):
  match a b same d:
    case False{} b same d:
      Unit{}
    case True{} False{} same d:
      Unit{}
    case True{} True{} False{} d:
      Unit{}
    case True{} True{} True{} False{}:
      Unit{}
    case True{} True{} True{} True{}:
      A.le_trans(v, D.in_stack(k, last, n), Nat.add(D.wt(k, item), Nat.mul(n, D.wt(k, item))), h,
        A.le_trans(D.in_stack(k, last, n), Nat.mul(n, D.wt(k, item)), Nat.add(D.wt(k, item), Nat.mul(n, D.wt(k, item))), last_of(k, last, item, n, f({==})), A.le_add_l(D.wt(k, item), Nat.mul(n, D.wt(k, item)))))

# What is handed to a cell only adds to it.
def take_more(+k: FF.Orb, +v: Nat, part: Maybe<&2, G.Part>, cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool, +h: AtLeast(k, v, cell)) -> AtLeast(k, v, G.take(part, cell, dir, f, item, tock)):
  match part:
    case Some{G.Track{speed, +armored, +rot, front, aligned}}:
      match cell:
        case Some{G.Belt{+load, +low, +nap}}:
          belt_more(k, v, M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low, h)
        case None{}:
          Unit{}
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          Unit{}
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          Unit{}
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          Unit{}
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          Unit{}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          Unit{}
        case Some{G.Lift{+tm, +ls, +pp}}:
          Unit{}
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          Unit{}
        case Some{G.Still{}}:
          Unit{}
    case Some{G.Oven{powered, late, gain, full, near}}:
      match cell:
        case Some{G.Craft{+m, +held, +p, +turn}}:
          guard_more(k, v, Bool.and(G.needed(G.nth0(G.needs_of(m), item)), Nat.is_lt(G.nth0(held, item), G.cap_of(m))), G.Craft{m, G.more_at(held, item), p, turn},
            A.le_trans(v, Nat.add(D.in_store(k, held), D.made(k, p)), Nat.add(D.in_store(k, G.more_at(held, item)), D.made(k, p)), h, A.add_le_add(D.in_store(k, held), D.in_store(k, G.more_at(held, item)), D.made(k, p), D.made(k, p), store_more(k, held, item), A.le_refl(D.made(k, p)))))
        case None{}:
          Unit{}
        case Some{G.Belt{+load, +low, +nap}}:
          Unit{}
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          Unit{}
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          Unit{}
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          Unit{}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          Unit{}
        case Some{G.Lift{+tm, +ls, +pp}}:
          Unit{}
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          Unit{}
        case Some{G.Still{}}:
          Unit{}
    case Some{G.Hub{near}}:
      match cell:
        case Some{G.Held{+held, +from, +gate, +age, +turns}}:
          hub_more(k, v, held, f, item, turns, h)
        case None{}:
          Unit{}
        case Some{G.Belt{+load, +low, +nap}}:
          Unit{}
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          Unit{}
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          Unit{}
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          Unit{}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          Unit{}
        case Some{G.Lift{+tm, +ls, +pp}}:
          Unit{}
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          Unit{}
        case Some{G.Still{}}:
          Unit{}
    case Some{G.Cross{+near}}:
      match cell:
        case Some{G.Lanes{+sn, +e, +n, +w, +s2}}:
          cross_more(k, v, near, sn, e, n, w, s2, dir, item, tock, h)
        case None{}:
          Unit{}
        case Some{G.Belt{+load, +low, +nap}}:
          Unit{}
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          Unit{}
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          Unit{}
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          Unit{}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          Unit{}
        case Some{G.Lift{+tm, +ls, +pp}}:
          Unit{}
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          Unit{}
        case Some{G.Still{}}:
          Unit{}
    case Some{G.Span{phase, powered, +to, open, near}}:
      match cell:
        case Some{G.Stock{+held, +tk, +turn, +buffer, +ct, +had}}:
          guard_more(k, v, Bool.and(Nat.is_lt(G.sum(held), 10n), Bool.or(B.link_of(f), B.not_ahead(to, dir))), G.Stock{G.more_at(held, item), tk, turn, buffer, ct, had},
            A.le_trans(v, Nat.add(D.in_store(k, held), D.in_queue(k, buffer)), Nat.add(D.in_store(k, G.more_at(held, item)), D.in_queue(k, buffer)), h, A.add_le_add(D.in_store(k, held), D.in_store(k, G.more_at(held, item)), D.in_queue(k, buffer), D.in_queue(k, buffer), store_more(k, held, item), A.le_refl(D.in_queue(k, buffer)))))
        case None{}:
          Unit{}
        case Some{G.Belt{+load, +low, +nap}}:
          Unit{}
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          Unit{}
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          Unit{}
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          Unit{}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          Unit{}
        case Some{G.Lift{+tm, +ls, +pp}}:
          Unit{}
        case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
          Unit{}
        case Some{G.Still{}}:
          Unit{}
    case Some{G.Stack{+dock, +front, near}}:
      match cell:
        case Some{G.Tray{+last, +n, +full, +cool, +warm, +turn}}:
          tray_in_more(k, v, B.loads(dock), Nat.is_eq(warm, 0n), Bool.or(Nat.is_eq(n, 0n), G.is_item(last, item)), Bool.and(Nat.is_lt(n, 10n), Bool.not(B.is_place(front, B.index_of(f)))), last, item, n, cool, warm, turn, z => z,
            A.le_trans(v, D.pay(full, D.in_stack(k, last, n)), D.in_stack(k, last, n), h, pay_le(full, D.in_stack(k, last, n))))
        case None{}:
          Unit{}
        case Some{G.Belt{+load, +low, +nap}}:
          Unit{}
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          Unit{}
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          Unit{}
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          Unit{}
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          Unit{}
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          Unit{}
        case Some{G.Lift{+tm, +ls, +pp}}:
          Unit{}
        case Some{G.Still{}}:
          Unit{}
    case None{}:
      Unit{}
    case Some{G.Gate{+kd, +it, +nr}}:
      Unit{}
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
      Unit{}
    case Some{G.Sink{+gl}}:
      Unit{}
    case Some{G.Fixed{}}:
      Unit{}
