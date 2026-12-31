import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorFine.bend as FF
import ./FloorHand.bend as H
import ./FloorMade.bend as D
import ./FloorRoom.bend as R
import ./FloorSums.bend as U
import ./FloorTake.bend as K
import ./FloorTouch.bend as T
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M

# An update of any block of GenBlocks adds nothing to the count of FloorMade but
# a tick of a machine's progress.
#
# a: what else has to fit in the box o.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

def Ok(r: G.Moved, +o: D.Box, +a: Nat) -> Data:
  match r:
    case G.Moved{c, +v}:
      D.Fits(o, v, Nat.add(D.mass(D.orb(o), c), a))

def pass(+o: D.Box, +w: G.Work, +v: G.Work, +a: Nat, +c: Nat, +d: Nat, y: D.Fits(o, w, d), l: Le(Nat.add(a, c), d), z: Yes(D.step(D.orb(o), D.crew(o), D.left_out(o), v, w, a))) -> D.Fits(o, v, c):
  D.on(o, w, v, a, c, D.shift(o, w, d, Nat.add(a, c), y, l), z)

def ease(r: G.Moved, +o: D.Box, +a: Nat, +c: Nat, y: Ok(r, o, a), +l: Le(c, a)) -> Ok(r, o, c):
  match r:
    case G.Moved{+d, +v}:
      D.shift(o, v, Nat.add(D.mass(D.orb(o), d), a), Nat.add(D.mass(D.orb(o), d), c), y, A.add_le_add_l(D.mass(D.orb(o), d), c, a, l))

# ---- Belts ----

def exits_step(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, end: Bool, ln: B.Lane, +item: Nat, +w: G.Work) -> Yes(H.gone(D.orb(o), D.crew(o), D.left_out(o), G.exits(end, D.parts_of(D.crew(o)), t, ln, item, w), w, D.wt(D.orb(o), item))):
  match end ln:
    case True{} B.Lane{+me, +front, +rot}:
      H.give_step(D.orb(o), D.crew(o), D.left_out(o), tm, t, front, rot, B.From{me, True{}, False{}, False{}, False{}, False{}}, item, w)
    case False{} ln:
      {==}

def leave_step(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, +p: U32, +ln: B.Lane, +item: Nat, +w: G.Work) -> Yes(H.gone(D.orb(o), D.crew(o), D.left_out(o), G.leave(p, D.parts_of(D.crew(o)), t, ln, item, w), w, D.wt(D.orb(o), item))):
  exits_step(o, tm, t, U32.is_le(M.one(), p), ln, item, w)

def one_ok(+o: D.Box, got: Maybe<&2, G.Work>, +b: Nat, +p: U32, +w: G.Work, +a: Nat, y: D.Fits(o, w, Nat.add(D.wt(D.orb(o), b), a)), z: Yes(H.gone(D.orb(o), D.crew(o), D.left_out(o), got, w, D.wt(D.orb(o), b)))) -> Ok(G.one.go(got, b, p, w), o, a):
  match got:
    case Some{+v}:
      D.on(o, w, v, D.wt(D.orb(o), b), a, y, z)
    case None{}:
      y

def move1_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, +b: Nat, +p: U32, +ln: B.Lane, +w: G.Work, +a: Nat, y: D.Fits(o, w, Nat.add(D.wt(D.orb(o), b), a))) -> Ok(G.move1(b, p, D.parts_of(D.crew(o)), t, ln, w), o, a):
  one_ok(o, G.leave(p, D.parts_of(D.crew(o)), t, ln, b, w), b, p, w, a, y, leave_step(o, tm, t, p, ln, b, w))

def two_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, got: Maybe<&2, G.Work>, +b: Nat, +p: U32, +c: Nat, +q: U32, +speed: U32, +lim: U32, +ln: B.Lane, +w: G.Work, +a: Nat, y: D.Fits(o, w, Nat.add(Nat.add(D.wt(D.orb(o), b), D.wt(D.orb(o), c)), a)), z: Yes(H.gone(D.orb(o), D.crew(o), D.left_out(o), got, w, D.wt(D.orb(o), b)))) ->
    Ok(G.two.go(got, b, p, c, q, speed, lim, D.parts_of(D.crew(o)), t, ln, w), o, a):
  match got:
    case Some{+v}:
      move1_ok(o, tm, t, c, M.lead(q, speed, lim), ln, v, a, pass(o, w, v, D.wt(D.orb(o), b), Nat.add(D.wt(D.orb(o), c), a), Nat.add(Nat.add(D.wt(D.orb(o), b), D.wt(D.orb(o), c)), a), y,
        U.plain([D.wt(D.orb(o), b), D.wt(D.orb(o), c), a], U.P{U.V{0n}, U.P{U.V{1n}, U.V{2n}}}, U.P{U.P{U.V{0n}, U.V{1n}}, U.V{2n}}, {==}), z))
    case None{}:
      y

def move2_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, +b: Nat, +p: U32, +c: Nat, +q: U32, +speed: U32, +lim: U32, +ln: B.Lane, +w: G.Work, +a: Nat, y: D.Fits(o, w, Nat.add(Nat.add(D.wt(D.orb(o), b), D.wt(D.orb(o), c)), a))) ->
    Ok(G.move2(b, p, c, q, speed, lim, D.parts_of(D.crew(o)), t, ln, w), o, a):
  two_ok(o, tm, t, G.leave(p, D.parts_of(D.crew(o)), t, ln, b, w), b, p, c, q, speed, lim, ln, w, a, y, leave_step(o, tm, t, p, ln, b, w))

def three_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, got: Maybe<&2, G.Work>, +b: Nat, +p: U32, +c: Nat, +q: U32, +d: Nat, +r: U32, +speed: U32, +lim: U32, +ln: B.Lane, +w: G.Work, +a: Nat,
  y: D.Fits(o, w, Nat.add(Nat.add(D.wt(D.orb(o), b), Nat.add(D.wt(D.orb(o), c), D.wt(D.orb(o), d))), a)), z: Yes(H.gone(D.orb(o), D.crew(o), D.left_out(o), got, w, D.wt(D.orb(o), b)))) ->
    Ok(G.three.go(got, b, p, c, q, d, r, speed, lim, D.parts_of(D.crew(o)), t, ln, w), o, a):
  match got:
    case Some{+v}:
      move2_ok(o, tm, t, c, M.lead(q, speed, lim), d, r, speed, lim, ln, v, a, pass(o, w, v, D.wt(D.orb(o), b), Nat.add(Nat.add(D.wt(D.orb(o), c), D.wt(D.orb(o), d)), a), Nat.add(Nat.add(D.wt(D.orb(o), b), Nat.add(D.wt(D.orb(o), c), D.wt(D.orb(o), d))), a), y,
        U.plain([D.wt(D.orb(o), b), D.wt(D.orb(o), c), D.wt(D.orb(o), d), a], U.P{U.V{0n}, U.P{U.P{U.V{1n}, U.V{2n}}, U.V{3n}}}, U.P{U.P{U.V{0n}, U.P{U.V{1n}, U.V{2n}}}, U.V{3n}}, {==}), z))
    case None{}:
      y

def move3_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, +b: Nat, +p: U32, +c: Nat, +q: U32, +d: Nat, +r: U32, +speed: U32, +lim: U32, +ln: B.Lane, +w: G.Work, +a: Nat,
  y: D.Fits(o, w, Nat.add(Nat.add(D.wt(D.orb(o), b), Nat.add(D.wt(D.orb(o), c), D.wt(D.orb(o), d))), a))) -> Ok(G.move3(b, p, c, q, d, r, speed, lim, D.parts_of(D.crew(o)), t, ln, w), o, a):
  three_ok(o, tm, t, G.leave(p, D.parts_of(D.crew(o)), t, ln, b, w), b, p, c, q, d, r, speed, lim, ln, w, a, y, leave_step(o, tm, t, p, ln, b, w))

def roll_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, load: G.Load, +nap: Nat, +speed: U32, +lim: U32, +ln: B.Lane, +w: G.Work, +a: Nat, y: D.Fits(o, w, Nat.add(D.in_load(D.orb(o), load), a))) -> Ok(G.roll(load, nap, speed, lim, D.parts_of(D.crew(o)), t, ln, w), o, a):
  match load:
    case G.Empty{}:
      y
    case G.One{+b, +p}:
      move1_ok(o, tm, t, b, M.lead(p, speed, lim), ln, w, a, y)
    case G.Two{+b, +p, +c, +q}:
      move2_ok(o, tm, t, b, M.lead(p, speed, lim), c, q, speed, lim, ln, w, a, y)
    case G.Three{+b, +p, +c, +q, +d, +r}:
      move3_ok(o, tm, t, b, M.lead(p, speed, lim), c, q, d, r, speed, lim, ln, w, a, y)

# ---- Machines ----

def pay_le(yes: Bool, +n: Nat) -> Le(D.pay(yes, n), n):
  match yes:
    case True{}:
      A.le_refl(n)
    case False{}:
      A.zero_le(n)

def wt_le(+k: FF.Orb, +item: Nat) -> Le(D.wt(k, item), D.ticks(k)):
  pay_le(Nat.is_eq(item, D.goal(k)), D.ticks(k))

def pay_all(yes: Bool, +n: Nat, y: Yes(yes)) -> Le(n, D.pay(yes, n)):
  match yes:
    case True{}:
      A.le_refl(n)
    case False{}:
      Empty.absurd(Le(n, 0n), M.clash(y))

# The machine of r, if any, makes the goal.
def right(r: G.Moved, +k: FF.Orb) -> Bool:
  match r:
    case G.Moved{G.Craft{m, held, p, turn}, v}:
      Nat.is_eq(G.makes_of(m), D.goal(k))
    case G.Moved{c, v}:
      True{}

def crafted_ok(+o: D.Box, out: Maybe<&2, G.Sent>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work, +a: Nat, y: D.Fits(o, w, Nat.add(D.mass(D.orb(o), G.Craft{m, held, p, turn}), Nat.add(D.ticks(D.orb(o)), a))), z: Yes(H.off_to(D.orb(o), D.crew(o), D.left_out(o), out, w))) ->
    Ok(G.crafted(out, m, held, p, turn, w), o, a):
  match out:
    case Some{G.Sent{j, +item, +v}}:
      +h = {D.mass(D.orb(o), G.Craft{m, held, p, turn}) : Nat}
      pass(o, w, v, D.wt(D.orb(o), item), Nat.add(h, a), Nat.add(h, Nat.add(D.ticks(D.orb(o)), a)), y,
        U.by([D.wt(D.orb(o), item), D.ticks(D.orb(o)), h, a], U.P{U.V{0n}, U.P{U.V{2n}, U.V{3n}}}, U.P{U.V{2n}, U.P{U.V{1n}, U.V{3n}}}, U.V{0n}, U.V{1n}, {==}, wt_le(D.orb(o), item)), z)
    case None{}:
      +i = {G.makes_of(m) : Nat}
      +s = {D.in_store(D.orb(o), held) : Nat}
      +s2 = {D.in_store(D.orb(o), G.more_at(held, i)) : Nat}
      D.shift(o, w, Nat.add(D.mass(D.orb(o), G.Craft{m, held, p, turn}), Nat.add(D.ticks(D.orb(o)), a)), Nat.add(D.mass(D.orb(o), G.Craft{m, G.more_at(held, i), p, turn}), a), y,
        U.by([s2, s, D.ticks(D.orb(o)), D.made(D.orb(o), p), a], U.P{U.P{U.V{0n}, U.V{3n}}, U.V{4n}}, U.P{U.P{U.V{1n}, U.V{3n}}, U.P{U.V{2n}, U.V{4n}}}, U.V{0n}, U.P{U.V{1n}, U.V{2n}}, {==},
          A.le_trans(s2, Nat.add(s, D.wt(D.orb(o), i)), Nat.add(s, D.ticks(D.orb(o))), K.more(D.orb(o), held, i), A.add_le_add_l(s, D.wt(D.orb(o), i), D.ticks(D.orb(o)), wt_le(D.orb(o), i)))))

def crafted_right(out: Maybe<&2, G.Sent>, +k: FF.Orb, +m: G.Maker, held: +List<Nat>, p: U32, turn: Nat, w: G.Work, y: Yes(Nat.is_eq(G.makes_of(m), D.goal(k)))) -> Yes(right(G.crafted(out, m, held, p, turn, w), k)):
  match out:
    case Some{G.Sent{j, item, v}}:
      y
    case None{}:
      y

def off_one(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, +i: Nat, +near: +List<B.Way>, r: G.Moved, +a: Nat, y: Ok(r, o, Nat.add(D.ticks(D.orb(o)), a))) -> Ok(G.offload_one(D.parts_of(D.crew(o)), t, i, near, r), o, a):
  match r:
    case G.Moved{G.Craft{+m, +held, +p, +turn}, +w}:
      +of = {G.only(G.makes_of(m), None{}) : G.Offer}
      crafted_ok(o, G.unload(D.parts_of(D.crew(o)), t, i, near, turn, of, w), m, held, p, turn, w, a, y, H.unload_step(D.orb(o), D.crew(o), D.left_out(o), tm, t, i, near, turn, of, w))
    case G.Moved{G.Belt{+load, +low, +nap} +w}:
      ease(G.Moved{G.Belt{load, low, nap}, w}, o, Nat.add(D.ticks(D.orb(o)), a), a, y, A.le_add_l(D.ticks(D.orb(o)), a))
    case G.Moved{G.Held{+it, +fr, +gt, +ag, +ts} +w}:
      ease(G.Moved{G.Held{it, fr, gt, ag, ts}, w}, o, Nat.add(D.ticks(D.orb(o)), a), a, y, A.le_add_l(D.ticks(D.orb(o)), a))
    case G.Moved{G.Lanes{+sn, +e1, +n1, +w1, +s1} +w}:
      ease(G.Moved{G.Lanes{sn, e1, n1, w1, s1}, w}, o, Nat.add(D.ticks(D.orb(o)), a), a, y, A.le_add_l(D.ticks(D.orb(o)), a))
    case G.Moved{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} +w}:
      ease(G.Moved{G.Stock{hd, tk, tn, bf, ct, hh}, w}, o, Nat.add(D.ticks(D.orb(o)), a), a, y, A.le_add_l(D.ticks(D.orb(o)), a))
    case G.Moved{G.Flips{+e1, +n1, +w1, +s1} +w}:
      ease(G.Moved{G.Flips{e1, n1, w1, s1}, w}, o, Nat.add(D.ticks(D.orb(o)), a), a, y, A.le_add_l(D.ticks(D.orb(o)), a))
    case G.Moved{G.Lift{+tm, +ls, +pp} +w}:
      ease(G.Moved{G.Lift{tm, ls, pp}, w}, o, Nat.add(D.ticks(D.orb(o)), a), a, y, A.le_add_l(D.ticks(D.orb(o)), a))
    case G.Moved{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} +w}:
      ease(G.Moved{G.Tray{ls, ct, fl, cl, wm, tn}, w}, o, Nat.add(D.ticks(D.orb(o)), a), a, y, A.le_add_l(D.ticks(D.orb(o)), a))
    case G.Moved{G.Still{} +w}:
      ease(G.Moved{G.Still{}, w}, o, Nat.add(D.ticks(D.orb(o)), a), a, y, A.le_add_l(D.ticks(D.orb(o)), a))

def off_right(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, +i: Nat, +near: +List<B.Way>, r: G.Moved, y: Yes(right(r, D.orb(o)))) -> Yes(right(G.offload_one(D.parts_of(D.crew(o)), t, i, near, r), D.orb(o))):
  match r:
    case G.Moved{G.Craft{+m, +held, +p, +turn}, +w}:
      crafted_right(G.unload(D.parts_of(D.crew(o)), t, i, near, turn, G.only(G.makes_of(m), None{}), w), D.orb(o), m, held, p, turn, w, y)
    case G.Moved{G.Belt{+load, +low, +nap} w}:
      {==}
    case G.Moved{G.Held{+it, +fr, +gt, +ag, +ts} w}:
      {==}
    case G.Moved{G.Lanes{+sn, +e1, +n1, +w1, +s1} w}:
      {==}
    case G.Moved{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} w}:
      {==}
    case G.Moved{G.Flips{+e1, +n1, +w1, +s1} w}:
      {==}
    case G.Moved{G.Lift{+tm, +ls, +pp} w}:
      {==}
    case G.Moved{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} w}:
      {==}
    case G.Moved{G.Still{} w}:
      {==}

def offload_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, n: Nat, +i: Nat, +near: +List<B.Way>, +r: G.Moved, +a: Nat, y: Ok(r, o, Nat.add(Nat.mul(n, D.ticks(D.orb(o))), a))) -> Ok(G.offload(n, D.parts_of(D.crew(o)), t, i, near, r), o, a):
  match n:
    case 0n:
      y
    case 1n++m:
      offload_ok(o, tm, t, m, i, near, G.offload_one(D.parts_of(D.crew(o)), t, i, near, r), a, off_one(o, tm, t, i, near, r, Nat.add(Nat.mul(m, D.ticks(D.orb(o))), a),
        ease(r, o, Nat.add(Nat.add(D.ticks(D.orb(o)), Nat.mul(m, D.ticks(D.orb(o)))), a), Nat.add(D.ticks(D.orb(o)), Nat.add(Nat.mul(m, D.ticks(D.orb(o))), a)), y,
          U.plain([D.ticks(D.orb(o)), Nat.mul(m, D.ticks(D.orb(o))), a], U.P{U.V{0n}, U.P{U.V{1n}, U.V{2n}}}, U.P{U.P{U.V{0n}, U.V{1n}}, U.V{2n}}, {==}))))

def offload_right(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, n: Nat, +i: Nat, +near: +List<B.Way>, +r: G.Moved, y: Yes(right(r, D.orb(o)))) -> Yes(right(G.offload(n, D.parts_of(D.crew(o)), t, i, near, r), D.orb(o))):
  match n:
    case 0n:
      y
    case 1n+m:
      offload_right(o, tm, t, m, i, near, G.offload_one(D.parts_of(D.crew(o)), t, i, near, r), off_right(o, tm, t, i, near, r, y))

# Every step of the clock adds at most one, and the step that ends a craft pays for it.
def adds_one(under: Bool, +q: U32, +full: U32, +ticks: Nat, +whole: U32, +n: Nat) -> Bool:
  match under:
    case True{}:
      Nat.is_le(D.place(ticks, M.lower(q, whole)), 1n+n)
    case False{}:
      Nat.is_le(Nat.add(D.place(ticks, M.lower((q - full : U32), whole)), ticks), 1n+n)

def even_go(n: Nat, +ticks: Nat, +whole: U32) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++m:
      +p = {U32.from_nat(m) : U32}
      Bool.and(adds_one(U32.is_lt(FF.next(p), U32.from_nat(ticks)), FF.next(p), U32.from_nat(ticks), ticks, whole, D.place(ticks, p)), even_go(m, ticks, whole))

def even(k: FF.Orb) -> Bool:
  match k:
    case FF.Orb{g, c, +ticks, +whole}:
      even_go(ticks, ticks, whole)

def even_at(n: Nat, +p: U32, +ticks: Nat, +whole: U32, h: Yes(FF.among(n, p)), +y: Yes(even_go(n, ticks, whole))) -> Yes(adds_one(U32.is_lt(FF.next(p), U32.from_nat(ticks)), FF.next(p), U32.from_nat(ticks), ticks, whole, D.place(ticks, p))):
  match n:
    case 0n:
      Empty.absurd(Yes(adds_one(U32.is_lt(FF.next(p), U32.from_nat(ticks)), FF.next(p), U32.from_nat(ticks), ticks, whole, D.place(ticks, p))), M.clash(h))
    case 1n++m:
      +q = {U32.from_nat(m) : U32}
      +b = {adds_one(U32.is_lt(FF.next(q), U32.from_nat(ticks)), FF.next(q), U32.from_nat(ticks), ticks, whole, D.place(ticks, q)) : Bool}
      T.either(U32.is_eq(p, q), FF.among(m, p), Yes(adds_one(U32.is_lt(FF.next(p), U32.from_nat(ticks)), FF.next(p), U32.from_nat(ticks), ticks, whole, D.place(ticks, p))), h,
        e => %Equal.sym(U32, p, q, M.u32_sound(p, q, e)) : Yes(adds_one(U32.is_lt(FF.next(_), U32.from_nat(ticks)), FF.next(_), U32.from_nat(ticks), ticks, whole, D.place(ticks, _)))
          R.and_l(b, even_go(m, ticks, whole), y),
        z => even_at(m, p, ticks, whole, z, R.and_r(b, even_go(m, ticks, whole), y)))

# The same for a machine of this kind.
def beat(under: Bool, +q: U32, +full: U32, +k: FF.Orb, +m: G.Maker, +n: Nat) -> Bool:
  match under:
    case True{}:
      Nat.is_le(D.place(D.ticks(k), M.lower(q, G.whole_of(m))), 1n+n)
    case False{}:
      Nat.is_le(Nat.add(D.place(D.ticks(k), M.lower((q - full : U32), G.whole_of(m))), D.ticks(k)), 1n+n)

def beat_go(under: Bool, +q: U32, +full: U32, +g: Nat, +c: Nat, +ticks: Nat, +whole: U32, +m: G.Maker, +n: Nat, e: {G.whole_of(m) == whole : U32}, y: Yes(adds_one(under, q, full, ticks, whole, n))) -> Yes(beat(under, q, full, FF.Orb{g, c, ticks, whole}, m, n)):
  match under:
    case True{}:
      %Equal.sym(U32, G.whole_of(m), whole, e) : Yes(Nat.is_le(D.place(ticks, M.lower(q, _)), 1n+n))
      y
    case False{}:
      %Equal.sym(U32, G.whole_of(m), whole, e) : Yes(Nat.is_le(Nat.add(D.place(ticks, M.lower((q - full : U32), _)), ticks), 1n+n))
      y

def beats(k: FF.Orb, +m: G.Maker, +p: U32, +gain: U32, +full: U32, +ev: Yes(even(k)), +km: Yes(FF.is_kind(m, k)), +kp: Yes(FF.in_time(k, p)), +g: {gain == 1 : U32}, +f: {full == FF.full_at(k) : U32}) ->
    Yes(beat(U32.is_lt(M.rounded((p + gain : U32)), full), M.rounded((p + gain : U32)), full, k, m, D.place(D.ticks(k), p))):
  match k:
    case FF.Orb{+goal, +count, +ticks, +whole}:
      +k = {FF.Orb{goal, count, ticks, whole} : FF.Orb}
      %Equal.sym(U32, gain, 1, g) : Yes(beat(U32.is_lt(M.rounded((p + _ : U32)), full), M.rounded((p + _ : U32)), full, k, m, D.place(ticks, p)))
      %Equal.sym(U32, full, U32.from_nat(ticks), f) : Yes(beat(U32.is_lt(FF.next(p), _), FF.next(p), _, k, m, D.place(ticks, p)))
      beat_go(U32.is_lt(FF.next(p), U32.from_nat(ticks)), FF.next(p), U32.from_nat(ticks), goal, count, ticks, whole, m, D.place(ticks, p), FF.whole_kind(m, goal, count, ticks, whole, km), even_at(ticks, p, ticks, whole, kp, ev))

def kind_makes(k: FF.Orb, +m: G.Maker, km: Yes(FF.is_kind(m, k))) -> {G.makes_of(m) == D.goal(k) : Nat}:
  match k:
    case FF.Orb{+goal, +count, +ticks, +whole}:
      FF.makes_kind(m, goal, count, ticks, whole, km)

def kind_count(k: FF.Orb, +m: G.Maker, km: Yes(FF.is_kind(m, k))) -> {G.count_of(m) == D.count(k) : Nat}:
  match k:
    case FF.Orb{+goal, +count, +ticks, +whole}:
      FF.count_kind(m, goal, count, ticks, whole, km)

def sub_le(a: Nat, b: Nat) -> Le(Nat.sub(a, b), a):
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+q:
      {==}
    case 1n++p 0n:
      A.le_refl(p)
    case 1n++p 1n++q:
      A.le_trans(Nat.sub(p, q), p, 1n+p, sub_le(p, q), A.le_add_l(1n, p))

def paid_go(h: +List<Nat>, n: +List<Nat>, g: Nat, +t: Nat) -> Le(Nat.mul(G.nth0(G.paid(h, n), g), t), Nat.mul(G.nth0(h, g), t)):
  match h n g:
    case Nil{} n g:
      {==}
    case Con{+x, r} Nil{} 0n:
      A.le_refl(Nat.mul(x, t))
    case Con{x, +r} Nil{} 1n++q:
      A.le_refl(Nat.mul(G.nth0(r, q), t))
    case Con{+x, r} Con{+z, s} 0n:
      A.mul_le_mul_r(Nat.sub(x, z), x, t, sub_le(x, z))
    case Con{x, r} Con{z, s} 1n+q:
      paid_go(r, s, q, t)

def paid_le(+k: FF.Orb, +h: +List<Nat>, +n: +List<Nat>) -> Le(D.in_store(k, G.paid(h, n)), D.in_store(k, h)):
  paid_go(h, n, D.goal(k), D.ticks(k))

# count times "at most one more".
def times(+c: Nat, +a: Nat, +n: Nat, +l: Le(a, 1n+n)) -> Le(Nat.mul(c, a), Nat.add(c, Nat.mul(c, n))):
  %A.mul_succ(c, n) : Le(Nat.mul(c, a), _)
  A.mul_le_mul_l(c, a, 1n+n, l)

def heat_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, unfinished: Bool, +m: G.Maker, +held: +List<Nat>, +p0: U32, +q: U32, +full: U32, +turn: Nat, +i: Nat, +near: +List<B.Way>, +w: G.Work, +a: Nat, y: D.Fits(o, w, Nat.add(D.mass(D.orb(o), G.Craft{m, held, p0, turn}), Nat.add(D.count(D.orb(o)), a))),
  +l: Yes(beat(unfinished, q, full, D.orb(o), m, D.place(D.ticks(D.orb(o)), p0))), +e: {G.count_of(m) == D.count(D.orb(o)) : Nat}) -> Ok(G.heat(unfinished, m, held, q, full, turn, D.parts_of(D.crew(o)), t, i, near, w), o, a):
  match unfinished:
    case True{}:
      +p1 = {M.lower(q, G.whole_of(m)) : U32}
      D.shift(o, w, Nat.add(D.mass(D.orb(o), G.Craft{m, held, p0, turn}), Nat.add(D.count(D.orb(o)), a)), Nat.add(D.mass(D.orb(o), G.Craft{m, held, p1, turn}), a), y,
        U.by([D.in_store(D.orb(o), held), D.made(D.orb(o), p0), D.made(D.orb(o), p1), D.count(D.orb(o)), a], U.P{U.P{U.V{0n}, U.V{2n}}, U.V{4n}}, U.P{U.P{U.V{0n}, U.V{1n}}, U.P{U.V{3n}, U.V{4n}}}, U.V{2n}, U.P{U.V{3n}, U.V{1n}}, {==},
          times(D.count(D.orb(o)), D.place(D.ticks(D.orb(o)), p1), D.place(D.ticks(D.orb(o)), p0), l)))
    case False{}:
      +p1 = {M.lower((q - full : U32), G.whole_of(m)) : U32}
      +h2 = {G.paid(held, G.needs_of(m)) : +List<Nat>}
      +c = {D.count(D.orb(o)) : Nat}
      +n1 = {D.place(D.ticks(D.orb(o)), p1) : Nat}
      +ct = {Nat.mul(c, D.ticks(D.orb(o))) : Nat}
      offload_ok(o, tm, t, G.count_of(m), i, near, G.Moved{G.Craft{m, h2, p1, turn}, w}, a,
        (%Equal.sym(Nat, G.count_of(m), c, e) : D.Fits(o, w, Nat.add(D.mass(D.orb(o), G.Craft{m, h2, p1, turn}), Nat.add(Nat.mul(_, D.ticks(D.orb(o))), a)));
        D.shift(o, w, Nat.add(D.mass(D.orb(o), G.Craft{m, held, p0, turn}), Nat.add(c, a)), Nat.add(D.mass(D.orb(o), G.Craft{m, h2, p1, turn}), Nat.add(ct, a)), y,
          U.by([D.in_store(D.orb(o), held), D.in_store(D.orb(o), h2), D.made(D.orb(o), p0), D.made(D.orb(o), p1), c, a, ct], U.P{U.P{U.V{1n}, U.V{3n}}, U.P{U.V{6n}, U.V{5n}}}, U.P{U.P{U.V{0n}, U.V{2n}}, U.P{U.V{4n}, U.V{5n}}},
            U.P{U.V{1n}, U.P{U.V{3n}, U.V{6n}}}, U.P{U.V{0n}, U.P{U.V{4n}, U.V{2n}}}, {==},
            A.add_le_add(D.in_store(D.orb(o), h2), D.in_store(D.orb(o), held), Nat.add(D.made(D.orb(o), p1), ct), Nat.add(c, D.made(D.orb(o), p0)), paid_le(D.orb(o), held, G.needs_of(m)),
              (%A.mul_add(c, n1, D.ticks(D.orb(o))) : Le(_, Nat.add(c, D.made(D.orb(o), p0))); times(c, Nat.add(n1, D.ticks(D.orb(o))), D.place(D.ticks(D.orb(o)), p0), l)))))))

def cook_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, ready: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +gain: U32, +full: U32, +i: Nat, +near: +List<B.Way>, +w: G.Work, +a: Nat, y: D.Fits(o, w, Nat.add(D.mass(D.orb(o), G.Craft{m, held, p, turn}), Nat.add(D.count(D.orb(o)), a))),
  +l: Yes(beat(U32.is_lt(M.rounded((p + gain : U32)), full), M.rounded((p + gain : U32)), full, D.orb(o), m, D.place(D.ticks(D.orb(o)), p))), +e: {G.count_of(m) == D.count(D.orb(o)) : Nat}) -> Ok(G.cook(ready, m, held, p, turn, gain, full, D.parts_of(D.crew(o)), t, i, near, w), o, a):
  match ready:
    case True{}:
      +q = {M.rounded((p + gain : U32)) : U32}
      heat_ok(o, tm, t, U32.is_lt(q, full), m, held, p, q, full, turn, i, near, w, a, y, l, e)
    case False{}:
      ease(G.Moved{G.Craft{m, held, p, turn}, w}, o, Nat.add(D.count(D.orb(o)), a), a, y, A.le_add_l(D.count(D.orb(o)), a))

def heat_right(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, unfinished: Bool, +m: G.Maker, +held: +List<Nat>, +q: U32, +full: U32, +turn: Nat, +i: Nat, +near: +List<B.Way>, +w: G.Work, +y: Yes(Nat.is_eq(G.makes_of(m), D.goal(D.orb(o))))) -> Yes(right(G.heat(unfinished, m, held, q, full, turn, D.parts_of(D.crew(o)), t, i, near, w), D.orb(o))):
  match unfinished:
    case True{}:
      y
    case False{}:
      offload_right(o, tm, t, G.count_of(m), i, near, G.Moved{G.Craft{m, G.paid(held, G.needs_of(m)), M.lower((q - full : U32), G.whole_of(m)), turn}, w}, y)

def cook_right(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, ready: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +gain: U32, +full: U32, +i: Nat, +near: +List<B.Way>, +w: G.Work, +y: Yes(Nat.is_eq(G.makes_of(m), D.goal(D.orb(o))))) -> Yes(right(G.cook(ready, m, held, p, turn, gain, full, D.parts_of(D.crew(o)), t, i, near, w), D.orb(o))):
  match ready:
    case True{}:
      +q = {M.rounded((p + gain : U32)) : U32}
      heat_right(o, tm, t, U32.is_lt(q, full), m, held, q, full, turn, i, near, w, y)
    case False{}:
      y

def dumped_ok(+o: D.Box, out: Maybe<&2, G.Sent>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work, +a: Nat, y: D.Fits(o, w, Nat.add(D.mass(D.orb(o), G.Craft{m, held, p, turn}), a)), z: Yes(H.off_to(D.orb(o), D.crew(o), D.left_out(o), out, w)),
  +n: Yes(G.needed(G.nth0(held, G.makes_of(m)))), +g: Yes(Nat.is_eq(G.makes_of(m), D.goal(D.orb(o))))) -> Ok(G.dumped(out, m, held, p, turn, w), o, a):
  match out:
    case Some{G.Sent{j, +item, +v}}:
      +i = {G.makes_of(m) : Nat}
      +s = {D.in_store(D.orb(o), held) : Nat}
      +s2 = {D.in_store(D.orb(o), G.less_at(held, i)) : Nat}
      pass(o, w, v, D.wt(D.orb(o), item), Nat.add(D.mass(D.orb(o), G.Craft{m, G.less_at(held, i), p, j}), a), Nat.add(D.mass(D.orb(o), G.Craft{m, held, p, turn}), a), y,
        U.by([D.wt(D.orb(o), item), s2, s, D.made(D.orb(o), p), a], U.P{U.V{0n}, U.P{U.P{U.V{1n}, U.V{3n}}, U.V{4n}}}, U.P{U.P{U.V{2n}, U.V{3n}}, U.V{4n}}, U.P{U.V{1n}, U.V{0n}}, U.V{2n}, {==},
          A.le_trans(Nat.add(s2, D.wt(D.orb(o), item)), Nat.add(s2, D.wt(D.orb(o), i)), s,
            A.add_le_add_l(s2, D.wt(D.orb(o), item), D.wt(D.orb(o), i), A.le_trans(D.wt(D.orb(o), item), D.ticks(D.orb(o)), D.wt(D.orb(o), i), wt_le(D.orb(o), item), pay_all(Nat.is_eq(i, D.goal(D.orb(o))), D.ticks(D.orb(o)), g))), K.less(D.orb(o), held, i, n))), z)
    case None{}:
      y

def dumped_right(out: Maybe<&2, G.Sent>, +k: FF.Orb, +m: G.Maker, held: +List<Nat>, p: U32, turn: Nat, w: G.Work, y: Yes(Nat.is_eq(G.makes_of(m), D.goal(k)))) -> Yes(right(G.dumped(out, m, held, p, turn, w), k)):
  match out:
    case Some{G.Sent{j, item, v}}:
      y
    case None{}:
      y

def dump_if_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, some: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +i: Nat, +near: +List<B.Way>, +w: G.Work, +a: Nat, y: D.Fits(o, w, Nat.add(D.mass(D.orb(o), G.Craft{m, held, p, turn}), a)),
  +n: {G.needed(G.nth0(held, G.makes_of(m))) == some : Bool}, +g: Yes(Nat.is_eq(G.makes_of(m), D.goal(D.orb(o))))) -> Ok(G.dump_if(some, m, held, p, turn, D.parts_of(D.crew(o)), t, i, near, w), o, a):
  match some:
    case True{}:
      +of = {G.only(G.makes_of(m), None{}) : G.Offer}
      dumped_ok(o, G.unload(D.parts_of(D.crew(o)), t, i, near, turn, of, w), m, held, p, turn, w, a, y, H.unload_step(D.orb(o), D.crew(o), D.left_out(o), tm, t, i, near, turn, of, w), n, g)
    case False{}:
      y

def dump_if_right(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, some: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +i: Nat, +near: +List<B.Way>, +w: G.Work, +g: Yes(Nat.is_eq(G.makes_of(m), D.goal(D.orb(o))))) -> Yes(right(G.dump_if(some, m, held, p, turn, D.parts_of(D.crew(o)), t, i, near, w), D.orb(o))):
  match some:
    case True{}:
      dumped_right(G.unload(D.parts_of(D.crew(o)), t, i, near, turn, G.only(G.makes_of(m), None{}), w), D.orb(o), m, held, p, turn, w, g)
    case False{}:
      g

def dump_one_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, +i: Nat, +near: +List<B.Way>, r: G.Moved, +a: Nat, y: Ok(r, o, a), g: Yes(right(r, D.orb(o)))) -> Ok(G.dump_one(D.parts_of(D.crew(o)), t, i, near, r), o, a):
  match r:
    case G.Moved{G.Craft{+m, +held, +p, +turn}, +w}:
      dump_if_ok(o, tm, t, G.needed(G.nth0(held, G.makes_of(m))), m, held, p, turn, i, near, w, a, y, {==}, g)
    case G.Moved{G.Belt{+load, +low, +nap} w}:
      y
    case G.Moved{G.Held{+it, +fr, +gt, +ag, +ts} w}:
      y
    case G.Moved{G.Lanes{+sn, +e1, +n1, +w1, +s1} w}:
      y
    case G.Moved{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} w}:
      y
    case G.Moved{G.Flips{+e1, +n1, +w1, +s1} w}:
      y
    case G.Moved{G.Lift{+tm, +ls, +pp} w}:
      y
    case G.Moved{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} w}:
      y
    case G.Moved{G.Still{} w}:
      y

def dump_one_right(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, +i: Nat, +near: +List<B.Way>, r: G.Moved, g: Yes(right(r, D.orb(o)))) -> Yes(right(G.dump_one(D.parts_of(D.crew(o)), t, i, near, r), D.orb(o))):
  match r:
    case G.Moved{G.Craft{+m, +held, +p, +turn}, +w}:
      dump_if_right(o, tm, t, G.needed(G.nth0(held, G.makes_of(m))), m, held, p, turn, i, near, w, g)
    case G.Moved{G.Belt{+load, +low, +nap} w}:
      {==}
    case G.Moved{G.Held{+it, +fr, +gt, +ag, +ts} w}:
      {==}
    case G.Moved{G.Lanes{+sn, +e1, +n1, +w1, +s1} w}:
      {==}
    case G.Moved{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} w}:
      {==}
    case G.Moved{G.Flips{+e1, +n1, +w1, +s1} w}:
      {==}
    case G.Moved{G.Lift{+tm, +ls, +pp} w}:
      {==}
    case G.Moved{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} w}:
      {==}
    case G.Moved{G.Still{} w}:
      {==}

def dump_all_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, n: Nat, +i: Nat, +near: +List<B.Way>, +r: G.Moved, +a: Nat, y: Ok(r, o, a), +g: Yes(right(r, D.orb(o)))) -> Ok(G.dump_all(n, D.parts_of(D.crew(o)), t, i, near, r), o, a):
  match n:
    case 0n:
      y
    case 1n+m:
      dump_all_ok(o, tm, t, m, i, near, G.dump_one(D.parts_of(D.crew(o)), t, i, near, r), a, dump_one_ok(o, tm, t, i, near, r, a, y, g), dump_one_right(o, tm, t, i, near, r, g))

def dump_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, fire: Bool, +i: Nat, +near: +List<B.Way>, +r: G.Moved, +a: Nat, y: Ok(r, o, a), +g: Yes(right(r, D.orb(o)))) -> Ok(G.dump(fire, D.parts_of(D.crew(o)), t, i, near, r), o, a):
  match fire:
    case False{}:
      y
    case True{}:
      dump_all_ok(o, tm, t, G.moved_count(r), i, near, r, a, y, g)
