import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Timing.bend as T

# How much of an item a print can hand out, for every recipe and block of the general
# model (GenBlocks), as Yield.bend does it for silicon: one budget is followed through a
# tick. It weighs every item in the print, what has left, how far each craft is, and the
# turns the makers still have in this tick. This file: what a cell weighs, and that a
# block that takes an item in gets no heavier than by that item.
# Written by explore/metaglass/gen/port.py from Yield.bend and port.src.

# Count: each item weighs what the list says, and a craft in progress a mark a tick.
# Bad: makers whose progress is past a full craft, or whose product weighs more than a
# craft has ticks: there are none. Turn: turns of powered makers, used and unused.
type Weight is Data:
  Count{}
  Bad{}
  Turn{}

# worth: what an item of each kind weighs. goal: the item that is asked for.
# full: the ticks of a craft.
type Kit is Data:
  Kit{worth: +List<Nat>, goal: Nat, full: U32}

type Side is Data:
  Side{kit: Kit, kind: Weight}

def worth_of(t: Kit) -> +List<Nat>:
  match t:
    case Kit{v, go, f}:
      v

def goal_of(t: Kit) -> Nat:
  match t:
    case Kit{v, go, f}:
      go

def full_of(t: Kit) -> U32:
  match t:
    case Kit{v, go, f}:
      f

def kit_of(g: Side) -> Kit:
  match g:
    case Side{t, k}:
      t

def kind_of(g: Side) -> Weight:
  match g:
    case Side{t, k}:
      k

def of_kind(k: Weight, v: +List<Nat>) -> +List<Nat>:
  match k:
    case Count{}:
      v
    case Bad{}:
      Nil{}
    case Turn{}:
      Nil{}

def vec(+g: Side) -> +List<Nat>:
  of_kind(kind_of(g), worth_of(kit_of(g)))

def iw(+g: Side, i: Nat) -> Nat:
  G.nth0(vec(g), i)

# What a craft makes weighs no more than its ticks.
def pays(+t: Kit, +mk: G.Maker) -> Bool:
  Nat.is_le(Nat.mul(G.count_of(mk), G.nth0(worth_of(t), G.makes_of(mk))), T.val(full_of(t)))

def fine(+t: Kit, +mk: G.Maker, +p: U32) -> Bool:
  pays(t, mk) && U32.is_lt(p, full_of(t))

def craft_weight(w: Weight, +t: Kit, +mk: G.Maker, +p: U32) -> Nat:
  match w:
    case Count{}:
      T.val(p)
    case Bad{}:
      M.ones(Bool.not(fine(t, mk, p)))
    case Turn{}:
      0n

def rk(+g: Side, +mk: G.Maker, +p: U32) -> Nat:
  craft_weight(kind_of(g), kit_of(g), mk, p)

def turn_todo(k: Weight) -> Nat:
  match k:
    case Count{}:
      1n
    case Bad{}:
      0n
    case Turn{}:
      1n

def turn_done(k: Weight) -> Nat:
  match k:
    case Count{}:
      0n
    case Bad{}:
      0n
    case Turn{}:
      1n

def turn_gain(k: Weight) -> Nat:
  match k:
    case Count{}:
      1n
    case Bad{}:
      0n
    case Turn{}:
      0n

def todo_w(+g: Side) -> Nat:
  turn_todo(kind_of(g))

def done_w(+g: Side) -> Nat:
  turn_done(kind_of(g))

def gain_w(+g: Side) -> Nat:
  turn_gain(kind_of(g))

def lw(+g: Side, l: G.Load) -> Nat:
  match l:
    case G.Empty{}:
      0n
    case G.One{a, p}:
      iw(g, a)
    case G.Two{a, p, b, q}:
      Nat.add(iw(g, a), iw(g, b))
    case G.Three{a, p, b, q, c, r}:
      Nat.add(iw(g, a), Nat.add(iw(g, b), iw(g, c)))

def pw(+g: Side, q: +List<G.Parcel>) -> Nat:
  match q:
    case Nil{}:
      0n
    case Con{G.Parcel{i, age}, r}:
      Nat.add(iw(g, i), pw(g, r))

def hw(+g: Side, i: Maybe<&2, Nat>) -> Nat:
  match i:
    case None{}:
      0n
    case Some{i}:
      iw(g, i)

def dots(v: +List<Nat>, h: +List<Nat>) -> Nat:
  match v h:
    case Con{x, r} Con{n, t}:
      Nat.add(Nat.mul(n, x), dots(r, t))
    case _ _:
      0n

def dot(+g: Side, held: +List<Nat>) -> Nat:
  dots(vec(g), held)

def total(v: +List<Nat>) -> Nat:
  match v:
    case Nil{}:
      0n
    case Con{x, r}:
      Nat.add(x, total(r))

def most(+g: Side) -> Nat:
  total(vec(g))

def kindw(+g: Side, i: Maybe<&2, Nat>) -> Nat:
  match i:
    case None{}:
      most(g)
    case Some{i}:
      iw(g, i)

# A stack that isn't marked full is empty in every run. Weighing it as if it
# were of the heaviest kind saves proving that.
def stackw(+g: Side, full: Bool, last: Maybe<&2, Nat>, count: Nat) -> Nat:
  match full:
    case True{}:
      Nat.mul(count, kindw(g, last))
    case False{}:
      Nat.mul(count, most(g))

def cw(+g: Side, c: G.Cell) -> Nat:
  match c:
    case G.Belt{load, low, nap}:
      lw(g, load)
    case G.Craft{k, held, progress, turn}:
      Nat.add(dot(g, held), rk(g, k, progress))
    case G.Held{item, from, gate, age, turns}:
      hw(g, item)
    case G.Lanes{seen, e, n, w, s}:
      Nat.add(pw(g, e), Nat.add(pw(g, n), Nat.add(pw(g, w), pw(g, s))))
    case G.Stock{held, take, turn, buffer, count, had}:
      Nat.add(dot(g, held), pw(g, buffer))
    case G.Flips{e, n, w, s}:
      0n
    case G.Lift{timer, last, partners}:
      0n
    case G.Tray{last, count, full, cool, warm, turn}:
      stackw(g, full, last, count)
    case G.Still{}:
      0n

def cwm(+g: Side, c: Maybe<&2, G.Cell>) -> Nat:
  match c:
    case None{}:
      0n
    case Some{x}:
      cw(g, x)

# The new cell weighs at most the old one and the item.
def Recv(+g: Side, got: Maybe<&2, G.Cell>, k: Nat, old: Nat) -> Data:
  match got:
    case None{}:
      Unit
    case Some{r}:
      T.Le(cw(g, r), Nat.add(k, old))

def push_ok(+g: Side, l: G.Load, +item: Nat, +y: U32, +low: U32) ->
    Recv(g, G.belted(G.push(l, item, y), low), iw(g, item), lw(g, l)):
  match l:
    case G.Empty{}:
      A.le_add_r(iw(g, item), 0n)
    case G.One{+a, +p}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{1n}, T.V{0n}}},
    [],
    [iw(g, a),
     iw(g, item)],
    Unit{}, {==})
    case G.Two{+a, +p, +b, +q}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.V{1n}}}},
    [],
    [iw(g, a),
     iw(g, b),
     iw(g, item)],
    Unit{}, {==})
    case G.Three{a, p, b, q, c, r}:
      Unit{}

def belt_in_ok(+g: Side, free: Bool, l: G.Load, +item: Nat, +y: U32, +low: U32) ->
    Recv(g, G.belt_in(free, l, item, y, low), iw(g, item), lw(g, l)):
  match free:
    case True{}:
      push_ok(g, l, item, y, low)
    case False{}:
      Unit{}

def belt_take_ok(+g: Side, e: M.Exit, +armored: Bool, +belt: Bool, l: G.Load, +item: Nat, +low: U32) ->
    Recv(g, G.belt_take(e, armored, belt, l, item, low), iw(g, item), lw(g, l)):
  match e:
    case M.Into{k, +side}:
      belt_in_ok(g, M.open(low, side) && (Bool.not(armored) || (belt || Bool.not(side))), l, item, M.entry(side), low)
    case M.Wall{}:
      Unit{}
    case M.Sink{}:
      Unit{}

def guard_ok(+g: Side, ok: Bool, +c: G.Cell, +k: Nat, +old: Nat, h: T.Le(cw(g, c), Nat.add(k, old))) ->
    Recv(g, G.guard(ok, c), k, old):
  match ok:
    case True{}:
      h
    case False{}:
      Unit{}

def dots_more(v: +List<Nat>, h: +List<Nat>, i: Nat) -> T.Le(dots(v, G.more_at(h, i)), Nat.add(G.nth0(v, i), dots(v, h))):
  match v h i:
    case Nil{} h i:
      {==}
    case Con{+x, +r} Nil{} +i:
      A.zero_le(Nat.add(G.nth0(x <> r, i), 0n))
    case Con{+x, +r} Con{+n, +t} 0n:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}}, [], [x, Nat.mul(n, x), dots(r, t)], Unit{}, {==})
    case Con{+x, +r} Con{+n, +t} 1n++j:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.V{3n}}}}, [T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}], [Nat.mul(n, x), dots(r, G.more_at(t, j)), G.nth0(r, j), dots(r, t)], (dots_more(r, t, j), Unit{}), {==})

def one_less(n: Nat, +x: Nat, e: M.Yes(Nat.is_lt(0n, n))) -> T.Le(Nat.add(x, Nat.mul(Nat.sub(n, 1n), x)), Nat.mul(n, x)):
  match n:
    case 0n:
      Empty.absurd(T.Le(Nat.add(x, Nat.mul(0n, x)), 0n), M.clash(e))
    case 1n:
      A.le_refl(Nat.add(x, 0n))
    case 2n++m:
      A.le_refl(Nat.add(x, Nat.mul(1n+m, x)))

def dots_less(v: +List<Nat>, h: +List<Nat>, i: Nat, e: M.Yes(Nat.is_lt(0n, G.nth0(h, i)))) -> T.Le(Nat.add(G.nth0(v, i), dots(v, G.less_at(h, i))), dots(v, h)):
  match v h i:
    case Nil{} h i:
      {==}
    case Con{+x, +r} Nil{} +i:
      Empty.absurd(T.Le(Nat.add(G.nth0(x <> r, i), 0n), 0n), M.clash(e))
    case Con{+x, +r} Con{+n, +t} 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}], [x, Nat.mul(Nat.sub(n, 1n), x), dots(r, t), Nat.mul(n, x)], (one_less(n, x, e), Unit{}), {==})
    case Con{+x, +r} Con{+n, +t} 1n++j:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{1n}, T.V{3n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}], [G.nth0(r, j), Nat.mul(n, x), dots(r, G.less_at(t, j)), dots(r, t)], (dots_less(r, t, j, e), Unit{}), {==})

def sub_le(a: Nat, b: Nat) -> T.Le(Nat.sub(a, b), a):
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+q:
      {==}
    case 1n++p 0n:
      A.le_refl(1n+p)
    case 1n++p 1n++q:
      A.le_trans(Nat.sub(p, q), p, 1n+p, sub_le(p, q), A.le_add_l(1n, p))

def dots_paid(v: +List<Nat>, h: +List<Nat>, n: +List<Nat>) -> T.Le(dots(v, G.paid(h, n)), dots(v, h)):
  match v h n:
    case Nil{} h n:
      {==}
    case Con{+x, +r} Nil{} n:
      {==}
    case Con{+x, +r} Con{+a, +t} Nil{}:
      A.le_refl(Nat.add(Nat.mul(a, x), dots(r, t)))
    case Con{+x, +r} Con{+a, +t} Con{+b, +s}:
      A.add_le_add(Nat.mul(Nat.sub(a, b), x), Nat.mul(a, x), dots(r, G.paid(t, s)), dots(r, t), A.mul_le_mul_r(Nat.sub(a, b), a, x, sub_le(a, b)), dots_paid(r, t, s))

def more_ok(+g: Side, +held: +List<Nat>, +item: Nat, +x: Nat) -> T.Le(Nat.add(dot(g, G.more_at(held, item)), x), Nat.add(iw(g, item), Nat.add(dot(g, held), x))):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{1n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}], [dot(g, G.more_at(held, item)), x, iw(g, item), dot(g, held)], (dots_more(vec(g), held, item), Unit{}), {==})

def out_ok(+g: Side, +held: +List<Nat>, +item: Nat, +x: Nat, +e: M.Yes(Nat.is_lt(0n, G.nth0(held, item)))) -> T.Le(Nat.add(iw(g, item), Nat.add(dot(g, G.less_at(held, item)), x)), Nat.add(dot(g, held), x)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{3n}}], [iw(g, item), dot(g, G.less_at(held, item)), x, dot(g, held)], (dots_less(vec(g), held, item, e), Unit{}), {==})

def oven_take_ok(+g: Side, +k: G.Maker, +held: +List<Nat>, +progress: U32, +turn: Nat, +item: Nat) ->
    Recv(g, G.oven_take(k, held, progress, turn, item), iw(g, item), Nat.add(dot(g, held), rk(g, k, progress))):
  guard_ok(g, G.needed(G.nth0(G.needs_of(k), item)) && Nat.is_lt(G.nth0(held, item), G.cap_of(k)), G.Craft{k, G.more_at(held, item), progress, turn}, iw(g, item),
    Nat.add(dot(g, held), rk(g, k, progress)), more_ok(g, held, item, rk(g, k, progress)))

def hub_take_ok(+g: Side, held: Maybe<&2, Nat>, +f: B.From, +item: Nat, +turns: +List<Nat>) ->
    Recv(g, G.hub_take(held, f, item, turns), iw(g, item), hw(g, held)):
  match held:
    case None{}:
      A.le_add_r(iw(g, item), 0n)
    case Some{i}:
      Unit{}

def add_ok(+g: Side, q: +List<G.Parcel>, +item: Nat, +age: Nat) ->
    T.Le(pw(g, G.add(q, item, age)), Nat.add(iw(g, item), pw(g, q))):
  match q:
    case Nil{}:
      A.le_refl(Nat.add(iw(g, item), 0n))
    case Con{G.Parcel{+j, +a}, +r}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.V{3n}}}},
    [T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}],
    [iw(g, j),
     pw(g, G.add(r, item, age)),
     iw(g, item),
     pw(g, r)],
    (add_ok(g, r, item, age), Unit{}), {==})

def cross_take_ok(+g: Side, +near: B.Four, +seen: Bool, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>,
  +s: +List<G.Parcel>, dir: Game.Rot, +item: Nat, +tock: Bool) ->
    Recv(g, G.cross_take(near, seen, e, n, w, s, dir, item, tock), iw(g, item),
      Nat.add(pw(g, e), Nat.add(pw(g, n), Nat.add(pw(g, w), pw(g, s))))):
  match dir:
    case Game.East{}:
      guard_ok(g, G.lane_ok(e, B.pick4(near, Game.East{})), G.Lanes{seen, G.add(e, item, B.fresh_age(seen, tock)), n, w, s}, iw(g, item),
        Nat.add(pw(g, e), Nat.add(pw(g, n), Nat.add(pw(g, w), pw(g, s)))),
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.V{1n}}}],
    [pw(g, G.add(e, item, B.fresh_age(seen, tock))),
     pw(g, e),
     pw(g, n),
     pw(g, w),
     pw(g, s),
     iw(g, item)],
    (add_ok(g, e, item, B.fresh_age(seen, tock)), Unit{}), {==}))
    case Game.North{}:
      guard_ok(g, G.lane_ok(n, B.pick4(near, Game.North{})), G.Lanes{seen, e, G.add(n, item, B.fresh_age(seen, tock)), w, s}, iw(g, item),
        Nat.add(pw(g, e), Nat.add(pw(g, n), Nat.add(pw(g, w), pw(g, s)))),
        T.lin(T.Claim{T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.Plus{T.V{3n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.V{2n}}}],
    [pw(g, G.add(n, item, B.fresh_age(seen, tock))),
     pw(g, e),
     pw(g, n),
     pw(g, w),
     pw(g, s),
     iw(g, item)],
    (add_ok(g, n, item, B.fresh_age(seen, tock)), Unit{}), {==}))
    case Game.West{}:
      guard_ok(g, G.lane_ok(w, B.pick4(near, Game.West{})), G.Lanes{seen, e, n, G.add(w, item, B.fresh_age(seen, tock)), s}, iw(g, item),
        Nat.add(pw(g, e), Nat.add(pw(g, n), Nat.add(pw(g, w), pw(g, s)))),
        T.lin(T.Claim{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{0n}, T.V{4n}}}}, T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.V{3n}}}],
    [pw(g, G.add(w, item, B.fresh_age(seen, tock))),
     pw(g, e),
     pw(g, n),
     pw(g, w),
     pw(g, s),
     iw(g, item)],
    (add_ok(g, w, item, B.fresh_age(seen, tock)), Unit{}), {==}))
    case Game.South{}:
      guard_ok(g, G.lane_ok(s, B.pick4(near, Game.South{})), G.Lanes{seen, e, n, w, G.add(s, item, B.fresh_age(seen, tock))}, iw(g, item),
        Nat.add(pw(g, e), Nat.add(pw(g, n), Nat.add(pw(g, w), pw(g, s)))),
        T.lin(T.Claim{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{0n}}}}, T.Plus{T.V{5n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{5n}, T.V{4n}}}],
    [pw(g, G.add(s, item, B.fresh_age(seen, tock))),
     pw(g, e),
     pw(g, n),
     pw(g, w),
     pw(g, s),
     iw(g, item)],
    (add_ok(g, s, item, B.fresh_age(seen, tock)), Unit{}), {==}))

def stock_add_ok(+g: Side, +item: Nat, +held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +had: Bool) ->
    T.Le(cw(g, G.Stock{G.more_at(held, item), take, turn, buffer, count, had}), Nat.add(iw(g, item), Nat.add(dot(g, held), pw(g, buffer)))):
  more_ok(g, held, item, pw(g, buffer))

def nth_total(v: +List<Nat>, i: Nat) -> T.Le(G.nth0(v, i), total(v)):
  match v i:
    case Nil{} _:
      {==}
    case Con{+x, +r} 0n:
      A.le_add_r(x, total(r))
    case Con{+x, +r} 1n++j:
      A.le_trans(G.nth0(r, j), total(r), Nat.add(x, total(r)), nth_total(r, j), A.le_add_l(x, total(r)))

def iw_most(+g: Side, +i: Nat) -> T.Le(iw(g, i), most(g)):
  nth_total(vec(g), i)

def kindw_most(+g: Side, i: Maybe<&2, Nat>) -> T.Le(kindw(g, i), most(g)):
  match i:
    case None{}:
      A.le_refl(most(g))
    case Some{i}:
      iw_most(g, i)

# Marked full or not, a stack weighs at least its items.
def stackw_least(+g: Side, full: Bool, +last: Maybe<&2, Nat>, +count: Nat) ->
    T.Le(Nat.mul(count, kindw(g, last)), stackw(g, full, last, count)):
  match full:
    case True{}:
      A.le_refl(Nat.mul(count, kindw(g, last)))
    case False{}:
      A.mul_le_mul_l(count, kindw(g, last), most(g), kindw_most(g, last))

def is_item_weight(+g: Side, last: Maybe<&2, Nat>, +item: Nat, e: M.Yes(G.is_item(last, item))) ->
    {kindw(g, last) == iw(g, item) : Nat}:
  match last:
    case None{}:
      Empty.absurd({most(g) == iw(g, item) : Nat}, M.clash(e))
    case Some{+i}:
      Equal.cong(Nat, Nat, x => iw(g, x), i, item, M.nat_sound(i, item, e))

def same_kind(+g: Side, empty: Bool, same: Bool, +last: Maybe<&2, Nat>, +item: Nat, +count: Nat, +old: Nat,
  +a: {Nat.is_eq(count, 0n) == empty : Bool}, +b: {G.is_item(last, item) == same : Bool}, ok: M.Yes(empty || same),
  +h: T.Le(Nat.mul(count, kindw(g, last)), old)) -> T.Le(Nat.mul(count, iw(g, item)), old):
  match empty same:
    case True{} s:
      %Equal.sym(Nat, count, 0n, M.nat_sound(count, 0n, a)) : T.Le(Nat.mul(_, iw(g, item)), old)
      A.zero_le(old)
    case False{} True{}:
      %is_item_weight(g, last, item, b) : T.Le(Nat.mul(count, _), old)
      h
    case False{} False{}:
      Empty.absurd(T.Le(Nat.mul(count, iw(g, item)), old), M.clash(ok))

def tray_in_ok(+g: Side, ok: Bool, +item: Nat, +count: Nat, +cool: Nat, +warm: Nat, +turn: Nat, +old: Nat,
  h: M.Yes(ok) -> T.Le(Nat.mul(count, iw(g, item)), old)) ->
    Recv(g, G.tray_in(ok, item, count, cool, warm, turn), iw(g, item), old):
  match ok:
    case True{}:
      A.add_le_add_l(iw(g, item), Nat.mul(count, iw(g, item)), old, h({==}))
    case False{}:
      Unit{}

def tray_take_ok(+g: Side, +dock: B.Dock, +front: Maybe<&2, Nat>, +last: Maybe<&2, Nat>, +count: Nat, +full: Bool,
  +cool: Nat, +warm: Nat, +turn: Nat, +f: B.From, +item: Nat) ->
    Recv(g, G.tray_take(dock, front, last, count, cool, warm, turn, f, item), iw(g, item), stackw(g, full, last, count)):
  +a = {B.loads(dock) : Bool}
  +b = {Nat.is_eq(warm, 0n) : Bool}
  +c = {Nat.is_eq(count, 0n) || G.is_item(last, item) : Bool}
  +d = {Nat.is_lt(count, 10n) && Bool.not(B.is_place(front, B.index_of(f))) : Bool}
  tray_in_ok(g, a && (b && (c && d)), item, count, cool, warm, turn, stackw(g, full, last, count),
    ok => same_kind(g, Nat.is_eq(count, 0n), G.is_item(last, item), last, item, count, stackw(g, full, last, count), {==}, {==},
      M.left(c, d, M.right(b, c && d, M.right(a, b && (c && d), ok))), stackw_least(g, full, last, count)))

# acceptItem and handleItem of every block that holds items.
def take_ok(+g: Side, part: Maybe<&2, G.Part>, cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool) ->
    Recv(g, G.take(part, cell, dir, f, item, tock), iw(g, item), cwm(g, cell)):
  match part:
    case None{}:
      Unit{}
    case Some{G.Track{speed, +armored, +rot, front, aligned}}:
      match cell:
        case None{}:
          Unit{}
        case Some{G.Belt{load, +low, nap}}:
          belt_take_ok(g, M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low)
        case Some{G.Craft{mk, held, progress, turn}}:
          Unit{}
        case Some{G.Held{held, from, gate, age, turns}}:
          Unit{}
        case Some{G.Lanes{seen, e, n, w, s}}:
          Unit{}
        case Some{G.Stock{held, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{G.Flips{e, n, w, s}}:
          Unit{}
        case Some{G.Lift{timer, last, partners}}:
          Unit{}
        case Some{G.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{G.Still{}}:
          Unit{}
    case Some{G.Oven{powered, late, gain, full, near}}:
      match cell:
        case None{}:
          Unit{}
        case Some{G.Belt{load, low, nap}}:
          Unit{}
        case Some{G.Craft{+mk, +held, +progress, +turn}}:
          oven_take_ok(g, mk, held, progress, turn, item)
        case Some{G.Held{held, from, gate, age, turns}}:
          Unit{}
        case Some{G.Lanes{seen, e, n, w, s}}:
          Unit{}
        case Some{G.Stock{held, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{G.Flips{e, n, w, s}}:
          Unit{}
        case Some{G.Lift{timer, last, partners}}:
          Unit{}
        case Some{G.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{G.Still{}}:
          Unit{}
    case Some{G.Hub{near}}:
      match cell:
        case None{}:
          Unit{}
        case Some{G.Belt{load, low, nap}}:
          Unit{}
        case Some{G.Craft{mk, held, progress, turn}}:
          Unit{}
        case Some{G.Held{held, from, gate, age, +turns}}:
          hub_take_ok(g, held, f, item, turns)
        case Some{G.Lanes{seen, e, n, w, s}}:
          Unit{}
        case Some{G.Stock{held, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{G.Flips{e, n, w, s}}:
          Unit{}
        case Some{G.Lift{timer, last, partners}}:
          Unit{}
        case Some{G.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{G.Still{}}:
          Unit{}
    case Some{G.Cross{+near}}:
      match cell:
        case None{}:
          Unit{}
        case Some{G.Belt{load, low, nap}}:
          Unit{}
        case Some{G.Craft{mk, held, progress, turn}}:
          Unit{}
        case Some{G.Held{held, from, gate, age, turns}}:
          Unit{}
        case Some{G.Lanes{+seen, +e, +n, +w, +s}}:
          cross_take_ok(g, near, seen, e, n, w, s, dir, item, tock)
        case Some{G.Stock{held, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{G.Flips{e, n, w, s}}:
          Unit{}
        case Some{G.Lift{timer, last, partners}}:
          Unit{}
        case Some{G.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{G.Still{}}:
          Unit{}
    case Some{G.Span{phase, powered, +to, open, near}}:
      match cell:
        case None{}:
          Unit{}
        case Some{G.Belt{load, low, nap}}:
          Unit{}
        case Some{G.Craft{mk, held, progress, turn}}:
          Unit{}
        case Some{G.Held{held, from, gate, age, turns}}:
          Unit{}
        case Some{G.Lanes{seen, e, n, w, s}}:
          Unit{}
        case Some{G.Stock{+held, +tk, +turn, +buffer, +count, +had}}:
          guard_ok(g, Nat.is_lt(G.sum(held), 10n) && (B.link_of(f) || B.not_ahead(to, dir)),
            G.Stock{G.more_at(held, item), tk, turn, buffer, count, had}, iw(g, item),
            Nat.add(dot(g, held), pw(g, buffer)),
            stock_add_ok(g, item, held, tk, turn, buffer, count, had))
        case Some{G.Flips{e, n, w, s}}:
          Unit{}
        case Some{G.Lift{timer, last, partners}}:
          Unit{}
        case Some{G.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{G.Still{}}:
          Unit{}
    case Some{G.Gate{kind, set, near}}:
      Unit{}
    case Some{G.Lifter{set, kinds, grain, unit, full}}:
      Unit{}
    case Some{G.Stack{+dock, +front, near}}:
      match cell:
        case None{}:
          Unit{}
        case Some{G.Belt{load, low, nap}}:
          Unit{}
        case Some{G.Craft{mk, held, progress, turn}}:
          Unit{}
        case Some{G.Held{held, from, gate, age, turns}}:
          Unit{}
        case Some{G.Lanes{seen, e, n, w, s}}:
          Unit{}
        case Some{G.Stock{held, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{G.Flips{e, n, w, s}}:
          Unit{}
        case Some{G.Lift{timer, last, partners}}:
          Unit{}
        case Some{G.Tray{+last, +count, +full, +cool, +warm, +turn}}:
          tray_take_ok(g, dock, front, last, count, full, cool, warm, turn, f, item)
        case Some{G.Still{}}:
          Unit{}
    case Some{G.Sink{+goal}}:
      Unit{}
    case Some{G.Fixed{}}:
      Unit{}

def least2(a: Nat, b: Nat) -> Nat:
  match a b:
    case 0n b:
      0n
    case 1n+p 0n:
      0n
    case 1n+p 1n+q:
      1n+least2(p, q)

# What a unit of the goal counts for once it has left: as little as the cheapest item a sink counts.
def toll(p: G.Part, +g: Side, x: Nat) -> Nat:
  match p:
    case G.Sink{+goal}:
      least2(iw(g, goal), x)
    case o:
      x

def least(ps: +List<G.Part>, +g: Side) -> Nat:
  match ps:
    case Nil{}:
      iw(g, goal_of(kit_of(g)))
    case Con{p, r}:
      toll(p, g, least(r, g))

def sw(+g: Side, ps: +List<G.Part>) -> Nat:
  least(ps, g)

def oven_on(p: Maybe<&2, G.Part>) -> Nat:
  match p:
    case Some{G.Oven{powered, late, gain, full, near}}:
      M.ones(powered)
    case o:
      0n

def turns(+k: Nat, +ps: +List<G.Part>, xs: +List<Nat>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{i, r}:
      Nat.add(Nat.mul(k, oven_on(List.get(&2, G.Part, ps, i))), turns(k, ps, r))

def tot(+g: Side, cells: +List<G.Cell>) -> Nat:
  match cells:
    case Nil{}:
      0n
    case Con{c, t}:
      Nat.add(cw(g, c), tot(g, t))

# All cells but the i-th.
def ex(+g: Side, cells: +List<G.Cell>, i: Nat) -> Nat:
  match cells:
    case Nil{}:
      0n
    case Con{c, t}:
      match i:
        case 0n:
          tot(g, t)
        case 1n+j:
          Nat.add(cw(g, c), ex(g, t, j))

# All cells, but not the one that is being updated.
def keep(+g: Side, h: Maybe<&2, Nat>, cells: +List<G.Cell>) -> Nat:
  match h:
    case None{}:
      tot(g, cells)
    case Some{i}:
      ex(g, cells, i)

def bud(+g: Side, +ps: +List<G.Part>, h: Maybe<&2, Nat>, w: G.Work) -> Nat:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      Nat.add(Nat.mul(sold, sw(g, ps)), Nat.add(keep(g, h, cells),
        Nat.add(turns(todo_w(g), ps, todo), turns(done_w(g), ps, done))))

def tot_set(+g: Side, xs: +List<G.Cell>, +j: Nat, +r: G.Cell, +k: Nat,
  +hyp: T.Le(cw(g, r), Nat.add(k, cwm(g, List.get(&2, G.Cell, xs, j))))) ->
    T.Le(tot(g, List.set(&2, G.Cell, xs, j, r)), Nat.add(k, tot(g, xs))):
  match xs j:
    case Nil{} _:
      A.zero_le(Nat.add(k, 0n))
    case Con{+x, +t} 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{1n}}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}],
    [cw(g, r),
     tot(g, t),
     k,
     cw(g, x)],
    (hyp, Unit{}), {==})
    case Con{+x, +t} 1n+i:
      T.lin(T.Claim{T.Plus{T.V{3n}, T.V{0n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{1n}}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}],
    [tot(g, List.set(&2, G.Cell, t, i, r)),
     tot(g, t),
     k,
     cw(g, x)],
    (tot_set(g, t, i, r, k, hyp), Unit{}), {==})

def ex_set(+g: Side, xs: +List<G.Cell>, +i: Nat, +j: Nat, +r: G.Cell, +k: Nat,
  +hyp: T.Le(cw(g, r), Nat.add(k, cwm(g, List.get(&2, G.Cell, xs, j))))) ->
    T.Le(ex(g, List.set(&2, G.Cell, xs, j, r), i), Nat.add(k, ex(g, xs, i))):
  match xs i j:
    case Nil{} _ _:
      A.zero_le(Nat.add(k, 0n))
    case Con{+x, +t} 0n 0n:
      A.le_add_l(k, tot(g, t))
    case Con{+x, +t} 0n 1n+j:
      tot_set(g, t, j, r, k, hyp)
    case Con{+x, +t} 1n+i 0n:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{1n}}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}],
    [cw(g, r),
     ex(g, t, i),
     k,
     cw(g, x)],
    (hyp, Unit{}), {==})
    case Con{+x, +t} 1n+i 1n+j:
      T.lin(T.Claim{T.Plus{T.V{3n}, T.V{0n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{1n}}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.V{1n}}}],
    [ex(g, List.set(&2, G.Cell, t, j, r), i),
     ex(g, t, i),
     k,
     cw(g, x)],
    (ex_set(g, t, i, j, r, k, hyp), Unit{}), {==})

def keep_set(+g: Side, h: Maybe<&2, Nat>, +xs: +List<G.Cell>, +j: Nat, +r: G.Cell, +k: Nat,
  +hyp: T.Le(cw(g, r), Nat.add(k, cwm(g, List.get(&2, G.Cell, xs, j))))) ->
    T.Le(keep(g, h, List.set(&2, G.Cell, xs, j, r)), Nat.add(k, keep(g, h, xs))):
  match h:
    case None{}:
      tot_set(g, xs, j, r, k, hyp)
    case Some{+i}:
      ex_set(g, xs, i, j, r, k, hyp)

# The i-th cell and the others.
def parted(+g: Side, xs: +List<G.Cell>, +i: Nat) ->
    T.Le(Nat.add(cwm(g, List.get(&2, G.Cell, xs, i)), ex(g, xs, i)), tot(g, xs)):
  match xs i:
    case Nil{} _:
      {==}
    case Con{+x, +t} 0n:
      A.le_refl(Nat.add(cw(g, x), tot(g, t)))
    case Con{+x, +t} 1n+i:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{1n}, T.V{3n}}},
    [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}],
    [cwm(g, List.get(&2, G.Cell, t, i)),
     cw(g, x),
     ex(g, t, i),
     tot(g, t)],
    (parted(g, t, i), Unit{}), {==})

def refill(+g: Side, xs: +List<G.Cell>, +i: Nat, +c: G.Cell) ->
    T.Le(tot(g, List.set(&2, G.Cell, xs, i, c)), Nat.add(cw(g, c), ex(g, xs, i))):
  match xs i:
    case Nil{} _:
      A.zero_le(Nat.add(cw(g, c), 0n))
    case Con{+x, +t} 0n:
      A.le_refl(Nat.add(cw(g, c), tot(g, t)))
    case Con{+x, +t} 1n+i:
      T.lin(T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.Plus{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{3n}, T.V{2n}}}],
    [tot(g, List.set(&2, G.Cell, t, i, c)),
     cw(g, x),
     ex(g, t, i),
     cw(g, c)],
    (refill(g, t, i, c), Unit{}), {==})
