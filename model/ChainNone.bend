import Base
import ./Arith.bend as A
import ./AnySupply.bend as S
import ./Blocks.bend as B
import ./FloorRoom.bend as R
import ./FloorTick.bend as K
import ./FloorTouch.bend as T
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# NOTHING COMES FROM NOTHING. k: an item. If no machine of a print makes k, no inlet
# brings it, and none is inside, then none is inside after a tick, and none has left
# (step_none), whatever comes in, under any timing (GenBlocks). So a print that
# delivers something has a machine that makes it (never).
# Written by explore/chains2/none.py; the walk is that of FloorKind.bend.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- Where k may not be ----

def off(i: Nat, k: Nat) -> Bool:
  Bool.not(Nat.is_eq(i, k))

def off_may(i: Maybe<&2, Nat>, k: Nat) -> Bool:
  match i:
    case None{}:
      True{}
    case Some{j}:
      off(j, k)

def off_all(xs: +List<Nat>, +k: Nat) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      Bool.and(off(x, k), off_all(r, k))

# Amounts of the items from j on: none of k.
def absent(xs: +List<Nat>, +j: Nat, +k: Nat) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      Bool.and(Bool.or(off(j, k), Nat.is_eq(x, 0n)), absent(r, 1n+j, k))

def load_off(l: G.Load, +k: Nat) -> Bool:
  match l:
    case G.Empty{}:
      True{}
    case G.One{a, p}:
      off(a, k)
    case G.Two{a, p, b, q}:
      Bool.and(off(a, k), off(b, k))
    case G.Three{a, p, b, q, c, r}:
      Bool.and(off(a, k), Bool.and(off(b, k), off(c, k)))

def queue_off(q: +List<G.Parcel>, +k: Nat) -> Bool:
  match q:
    case Nil{}:
      True{}
    case Con{G.Parcel{item, age}, r}:
      Bool.and(off(item, k), queue_off(r, k))

def bare(c: G.Cell, +k: Nat) -> Bool:
  match c:
    case G.Belt{load, low, nap}:
      load_off(load, k)
    case G.Craft{m, held, p, turn}:
      Bool.and(off(G.makes_of(m), k), absent(held, 0n, k))
    case G.Held{item, from, gate, age, turns}:
      off_may(item, k)
    case G.Lanes{sn, e, n, w, s}:
      Bool.and(Bool.and(queue_off(e, k), queue_off(n, k)), Bool.and(queue_off(w, k), queue_off(s, k)))
    case G.Stock{held, take, turn, buffer, count, had}:
      Bool.and(absent(held, 0n, k), queue_off(buffer, k))
    case G.Flips{e, n, w, s}:
      True{}
    case G.Lift{timer, last, ps}:
      True{}
    case G.Tray{last, count, full, cool, warm, turn}:
      off_may(last, k)
    case G.Still{}:
      True{}

def clean(cs: +List<G.Cell>, +k: Nat) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{c, r}:
      Bool.and(bare(c, k), clean(r, k))

# None inside and none gone.
def fit(w: G.Work, +k: Nat) -> Bool:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      Bool.and(clean(cells, k), Nat.is_eq(sold, 0n))

def Fit(+w: G.Work, +k: Nat) -> Data:
  Yes(fit(w, k))

def look(c: Maybe<&2, G.Cell>, +k: Nat) -> Bool:
  match c:
    case None{}:
      True{}
    case Some{d}:
      bare(d, k)

# What takes the goal takes k.
def sink(p: Maybe<&2, G.Part>, +k: Nat) -> Bool:
  match p:
    case Some{G.Sink{want}}:
      Nat.is_eq(want, k)
    case o:
      True{}

def sinks(xs: +List<G.Part>, +k: Nat) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{p, r}:
      Bool.and(sink(Some{p}, k), sinks(r, k))

def sink_at(xs: +List<G.Part>, i: Nat, +k: Nat, +y: Yes(sinks(xs, k))) -> Yes(sink(List.get(&2, G.Part, xs, i), k)):
  match xs i:
    case Nil{} i:
      {==}
    case Con{+p, +r} 0n:
      R.and_l(sink(Some{p}, k), sinks(r, k), y)
    case Con{+p, +r} 1n+j:
      sink_at(r, j, k, R.and_r(sink(Some{p}, k), sinks(r, k), y))

def sink_of(+xs: +List<G.Part>, i: Maybe<&2, Nat>, +k: Nat, +y: Yes(sinks(xs, k))) -> Yes(sink(G.part_at(xs, i), k)):
  match i:
    case None{}:
      {==}
    case Some{j}:
      sink_at(xs, j, k, y)

# ---- Small facts ----

def or_map(+a: Bool, +b: Bool, +c: Bool, y: Yes(Bool.or(a, b)), f: Yes(b) -> Yes(c)) -> Yes(Bool.or(a, c)):
  T.either(a, b, Yes(Bool.or(a, c)), y, e => T.or_l(a, c, e), e => T.or_r(a, c, f(e)))

# If b gives a: a, or not b.
def or_not(a: Bool, b: Bool, f: Yes(b) -> Yes(a)) -> Yes(Bool.or(a, Bool.not(b))):
  match a b:
    case True{} b:
      {==}
    case False{} True{}:
      f({==})
    case False{} False{}:
      {==}

def zero_less(x: Nat, n: Nat, y: Yes(Nat.is_eq(x, 0n))) -> Yes(Nat.is_eq(Nat.sub(x, n), 0n)):
  match x n:
    case 0n 0n:
      {==}
    case 0n 1n+n:
      {==}
    case 1n+x n:
      Empty.absurd(Yes(Nat.is_eq(Nat.sub(1n+x, n), 0n)), M.clash(y))

def zero_needed(x: Nat, y: Yes(Nat.is_eq(x, 0n)), n: Yes(G.needed(x))) -> Empty:
  match x:
    case 0n:
      M.clash(n)
    case 1n+x:
      M.clash(y)

def absent_more(xs: +List<Nat>, i: Nat, +j: Nat, +k: Nat, +y: Yes(absent(xs, j, k)), ne: Yes(off(Nat.add(j, i), k))) -> Yes(absent(G.more_at(xs, i), j, k)):
  match xs i:
    case Nil{} i:
      {==}
    case Con{+x, +r} 0n:
      R.and_i(Bool.or(off(j, k), Nat.is_eq(1n+x, 0n)), absent(r, 1n+j, k),
        T.or_l(off(j, k), Nat.is_eq(1n+x, 0n), (%A.add_zero(j) : Yes(off(_, k)); ne)), R.and_r(Bool.or(off(j, k), Nat.is_eq(x, 0n)), absent(r, 1n+j, k), y))
    case Con{+x, +r} 1n+p:
      R.and_i(Bool.or(off(j, k), Nat.is_eq(x, 0n)), absent(G.more_at(r, p), 1n+j, k), R.and_l(Bool.or(off(j, k), Nat.is_eq(x, 0n)), absent(r, 1n+j, k), y),
        absent_more(r, p, 1n+j, k, R.and_r(Bool.or(off(j, k), Nat.is_eq(x, 0n)), absent(r, 1n+j, k), y), (%A.add_succ(j, p) : Yes(off(_, k)); ne)))

def absent_less(xs: +List<Nat>, i: Nat, +j: Nat, +k: Nat, +y: Yes(absent(xs, j, k))) -> Yes(absent(G.less_at(xs, i), j, k)):
  match xs i:
    case Nil{} i:
      {==}
    case Con{+x, +r} 0n:
      R.and_i(Bool.or(off(j, k), Nat.is_eq(Nat.sub(x, 1n), 0n)), absent(r, 1n+j, k),
        or_map(off(j, k), Nat.is_eq(x, 0n), Nat.is_eq(Nat.sub(x, 1n), 0n), R.and_l(Bool.or(off(j, k), Nat.is_eq(x, 0n)), absent(r, 1n+j, k), y), e => zero_less(x, 1n, e)),
        R.and_r(Bool.or(off(j, k), Nat.is_eq(x, 0n)), absent(r, 1n+j, k), y))
    case Con{+x, +r} 1n+p:
      R.and_i(Bool.or(off(j, k), Nat.is_eq(x, 0n)), absent(G.less_at(r, p), 1n+j, k), R.and_l(Bool.or(off(j, k), Nat.is_eq(x, 0n)), absent(r, 1n+j, k), y),
        absent_less(r, p, 1n+j, k, R.and_r(Bool.or(off(j, k), Nat.is_eq(x, 0n)), absent(r, 1n+j, k), y)))

def absent_paid(xs: +List<Nat>, ns: +List<Nat>, +j: Nat, +k: Nat, +y: Yes(absent(xs, j, k))) -> Yes(absent(G.paid(xs, ns), j, k)):
  match xs ns:
    case Nil{} ns:
      {==}
    case Con{+x, +r} Nil{}:
      y
    case Con{+x, +r} Con{+n, +s}:
      R.and_i(Bool.or(off(j, k), Nat.is_eq(Nat.sub(x, n), 0n)), absent(G.paid(r, s), 1n+j, k),
        or_map(off(j, k), Nat.is_eq(x, 0n), Nat.is_eq(Nat.sub(x, n), 0n), R.and_l(Bool.or(off(j, k), Nat.is_eq(x, 0n)), absent(r, 1n+j, k), y), e => zero_less(x, n, e)),
        absent_paid(r, s, 1n+j, k, R.and_r(Bool.or(off(j, k), Nat.is_eq(x, 0n)), absent(r, 1n+j, k), y)))

# What there is of something isn't k.
def absent_nth(xs: +List<Nat>, i: Nat, +j: Nat, +k: Nat, +y: Yes(absent(xs, j, k)), n: Yes(Bool.not(Nat.is_eq(G.nth0(xs, i), 0n)))) -> Yes(off(Nat.add(j, i), k)):
  match xs i:
    case Nil{} i:
      Empty.absurd(Yes(off(Nat.add(j, i), k)), M.clash(n))
    case Con{+x, +r} 0n:
      %Equal.sym(Nat, Nat.add(j, 0n), j, A.add_zero(j)) : Yes(off(_, k))
      T.either(off(j, k), Nat.is_eq(x, 0n), Yes(off(j, k)), R.and_l(Bool.or(off(j, k), Nat.is_eq(x, 0n)), absent(r, 1n+j, k), y), e => e,
        e => Empty.absurd(Yes(off(j, k)), R.not_both(Nat.is_eq(x, 0n), e, n)))
    case Con{+x, +r} 1n+p:
      %Equal.sym(Nat, Nat.add(j, 1n+p), 1n+Nat.add(j, p), A.add_succ(j, p)) : Yes(off(_, k))
      absent_nth(r, p, 1n+j, k, R.and_r(Bool.or(off(j, k), Nat.is_eq(x, 0n)), absent(r, 1n+j, k), y), n)

def held_or_off(yes: Bool, +j: Nat, rest: Unit -> Maybe<&2, Nat>, +k: Nat, a: Yes(yes) -> Yes(off(j, k)), b: Yes(off_may(rest(Unit{}), k))) -> Yes(off_may(G.held_or(yes, j, rest), k)):
  match yes:
    case True{}:
      a({==})
    case False{}:
      b

def next_off(xs: +List<Nat>, +j: Nat, +start: Nat, +late: Bool, +k: Nat, +y: Yes(absent(xs, j, k))) -> Yes(off_may(G.next_held(xs, j, start, late), k)):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      +z = {Bool.not(Bool.xor(Nat.is_le(start, j), late)) : Bool}
      held_or_off(Bool.and(G.needed(x), z), j, u => G.next_held(r, 1n+j, start, late), k,
        n => T.either(off(j, k), Nat.is_eq(x, 0n), Yes(off(j, k)), R.and_l(Bool.or(off(j, k), Nat.is_eq(x, 0n)), absent(r, 1n+j, k), y), e => e,
          e => Empty.absurd(Yes(off(j, k)), zero_needed(x, e, R.and_l(G.needed(x), z, n)))),
        next_off(r, 1n+j, start, late, k, R.and_r(Bool.or(off(j, k), Nat.is_eq(x, 0n)), absent(r, 1n+j, k), y)))

def taken_off(x: G.Taken, +k: Nat) -> Bool:
  match x:
    case G.Taken{item, held, take}:
      Bool.and(off_may(item, k), absent(held, 0n, k))

def taken_at_off(got: Maybe<&2, Nat>, +held: +List<Nat>, +take: Nat, +k: Nat, a: Yes(off_may(got, k)), b: Yes(absent(held, 0n, k))) -> Yes(taken_off(G.taken_at(got, held, take), k)):
  match got:
    case None{}:
      b
    case Some{+i}:
      R.and_i(off(i, k), absent(G.less_at(held, i), 0n, k), a, absent_less(held, i, 0n, k, b))

def or_before_off(got: Maybe<&2, Nat>, +held: +List<Nat>, +start: Nat, +k: Nat, a: Yes(off_may(got, k)), b: Yes(absent(held, 0n, k))) -> Yes(off_may(G.or_before(got, held, start), k)):
  match got:
    case Some{i}:
      a
    case None{}:
      next_off(held, 0n, start, False{}, k, b)

def take_next_off(+take: Nat, +held: +List<Nat>, +k: Nat, +y: Yes(absent(held, 0n, k))) -> Yes(taken_off(G.take_next(take, held), k)):
  taken_at_off(G.or_before(G.next_held(held, 0n, take, True{}), held, take), held, take, k,
    or_before_off(G.next_held(held, 0n, take, True{}), held, take, k, next_off(held, 0n, take, True{}, k, y), y), y)

def room_take_off(room: Bool, +take: Nat, +held: +List<Nat>, +k: Nat, +y: Yes(absent(held, 0n, k))) -> Yes(taken_off(G.room_take(room, take, held), k)):
  match room:
    case True{}:
      take_next_off(take, held, k, y)
    case False{}:
      y

def item_if_off(yes: Bool, +j: Nat, +rest: +List<Nat>, +k: Nat, a: Yes(yes) -> Yes(off(j, k)), b: Yes(off_all(rest, k))) -> Yes(off_all(G.item_if(yes, j, rest), k)):
  match yes:
    case True{}:
      R.and_i(off(j, k), off_all(rest, k), a({==}), b)
    case False{}:
      b

def zero_has(x: Nat, y: Yes(Nat.is_eq(x, 0n)), n: Yes(B.has(x))) -> Empty:
  match x:
    case 0n:
      M.clash(n)
    case 1n+x:
      M.clash(y)

def items_off(xs: +List<Nat>, +j: Nat, +k: Nat, +y: Yes(absent(xs, j, k))) -> Yes(off_all(G.held_items(xs, j), k)):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      item_if_off(B.has(x), j, G.held_items(r, 1n+j), k,
        n => T.either(off(j, k), Nat.is_eq(x, 0n), Yes(off(j, k)), R.and_l(Bool.or(off(j, k), Nat.is_eq(x, 0n)), absent(r, 1n+j, k), y), e => e,
          e => Empty.absurd(Yes(off(j, k)), zero_has(x, e, n))),
        items_off(r, 1n+j, k, R.and_r(Bool.or(off(j, k), Nat.is_eq(x, 0n)), absent(r, 1n+j, k), y)))

def add_off(q: +List<G.Parcel>, +item: Nat, +age: Nat, +k: Nat, +y: Yes(queue_off(q, k)), +ne: Yes(off(item, k))) -> Yes(queue_off(G.add(q, item, age), k)):
  match q:
    case Nil{}:
      R.and_i(off(item, k), True{}, ne, {==})
    case Con{G.Parcel{+i, +a}, +r}:
      R.and_i(off(i, k), queue_off(G.add(r, item, age), k), R.and_l(off(i, k), queue_off(r, k), y), add_off(r, item, age, k, R.and_r(off(i, k), queue_off(r, k), y), ne))

def older_off(q: +List<G.Parcel>, +cap: Nat, +k: Nat, +y: Yes(queue_off(q, k))) -> Yes(queue_off(G.older(q, cap), k)):
  match q:
    case Nil{}:
      {==}
    case Con{G.Parcel{+i, +a}, +r}:
      R.and_i(off(i, k), queue_off(G.older(r, cap), k), R.and_l(off(i, k), queue_off(r, k), y), older_off(r, cap, k, R.and_r(off(i, k), queue_off(r, k), y)))

def pushed_off(item: Maybe<&2, Nat>, +q: +List<G.Parcel>, +k: Nat, a: Yes(off_may(item, k)), y: Yes(queue_off(q, k))) -> Yes(queue_off(G.pushed(item, q), k)):
  match item:
    case None{}:
      y
    case Some{+i}:
      add_off(q, i, 0n, k, y, a)

# ---- The cells of a plant ----

def cells_ok(w: G.Work, +k: Nat, y: Fit(w, k)) -> Yes(clean(G.cells_of(w), k)):
  match w:
    case G.Work{+cells, done, todo, +sold, wrong, lost}:
      R.and_l(clean(cells, k), Nat.is_eq(sold, 0n), y)

def seen_at(cs: +List<G.Cell>, j: Nat, +k: Nat, +y: Yes(clean(cs, k))) -> Yes(look(List.get(&2, G.Cell, cs, j), k)):
  match cs j:
    case Nil{} j:
      {==}
    case Con{+c, +r} 0n:
      R.and_l(bare(c, k), clean(r, k), y)
    case Con{+c, +r} 1n+p:
      seen_at(r, p, k, R.and_r(bare(c, k), clean(r, k), y))

def seen(+cs: +List<G.Cell>, i: Maybe<&2, Nat>, +k: Nat, y: Yes(clean(cs, k))) -> Yes(look(G.cell_at(cs, i), k)):
  match i:
    case None{}:
      {==}
    case Some{+j}:
      seen_at(cs, j, k, y)

def set_clean(cs: +List<G.Cell>, i: Nat, +k: Nat, +c: G.Cell, +y: Yes(clean(cs, k)), +o: Yes(bare(c, k))) -> Yes(clean(List.set(&2, G.Cell, cs, i, c), k)):
  match cs i:
    case Nil{} i:
      {==}
    case Con{+d, +r} 0n:
      R.and_i(bare(c, k), clean(r, k), o, R.and_r(bare(d, k), clean(r, k), y))
    case Con{+d, +r} 1n+p:
      R.and_i(bare(d, k), clean(List.set(&2, G.Cell, r, p, c), k), R.and_l(bare(d, k), clean(r, k), y), set_clean(r, p, k, c, R.and_r(bare(d, k), clean(r, k), y), o))

def lose_ok(w: G.Work, +k: Nat, y: Fit(w, k)) -> Fit(G.lose(w), k):
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      y

def put_ok(+i: Nat, +c: G.Cell, +woke: Bool, w: G.Work, +k: Nat, +y: Fit(w, k), f: Yes(bare(c, k))) -> Fit(G.put(i, c, woke, w), k):
  match w:
    case G.Work{+cells, done, todo, +sold, wrong, lost}:
      R.and_i(clean(List.set(&2, G.Cell, cells, i, c), k), Nat.is_eq(sold, 0n), set_clean(cells, i, k, c, R.and_l(clean(cells, k), Nat.is_eq(sold, 0n), y), f), R.and_r(clean(cells, k), Nat.is_eq(sold, 0n), y))

def stored_ok(got: Maybe<&2, G.Cell>, +woke: Bool, me: Maybe<&2, Nat>, +w: G.Work, +k: Nat, y: Fit(w, k), f: Yes(look(got, k))) -> Fit(G.stored(got, woke, me, w), k):
  match got me:
    case None{} me:
      lose_ok(w, k, y)
    case Some{c} None{}:
      lose_ok(w, k, y)
    case Some{+c} Some{+i}:
      put_ok(i, c, woke, w, k, y, f)

def ship_go(goal: Bool, w: G.Work, +k: Nat, n: Yes(Bool.not(goal)), y: Fit(w, k)) -> Fit(G.ship(goal, w), k):
  match goal w:
    case True{} +w:
      Empty.absurd(Fit(G.ship(True{}, w), k), M.clash(n))
    case False{} G.Work{cells, done, todo, sold, wrong, lost}:
      y

def ship_ok(+want: Nat, +item: Nat, +w: G.Work, +k: Nat, g: Yes(Nat.is_eq(want, k)), +ne: Yes(off(item, k)), y: Fit(w, k)) -> Fit(G.ship(Nat.is_eq(item, want), w), k):
  ship_go(Nat.is_eq(item, want), w, k, (%Equal.sym(Nat, want, k, A.eq_of_is_eq(want, k, g)) : Yes(Bool.not(Nat.is_eq(item, _))); ne), y)

# ---- Taking in ----

def guard_ok(ok: Bool, +c: G.Cell, +k: Nat, f: Yes(bare(c, k))) -> Yes(look(G.guard(ok, c), k)):
  match ok:
    case True{}:
      f
    case False{}:
      {==}

def belted_ok(free: Bool, load: G.Load, +item: Nat, +y: U32, +low: U32, +k: Nat, +ne: Yes(off(item, k)), h: Yes(load_off(load, k))) -> Yes(look(G.belt_in(free, load, item, y, low), k)):
  match free load:
    case False{} load:
      {==}
    case True{} G.Empty{}:
      ne
    case True{} G.One{+a, p}:
      R.and_i(off(a, k), off(item, k), h, ne)
    case True{} G.Two{+a, p, +b, q}:
      +x = {h : Yes(Bool.and(off(a, k), off(b, k)))}
      R.and_i(off(a, k), Bool.and(off(b, k), off(item, k)), R.and_l(off(a, k), off(b, k), x), R.and_i(off(b, k), off(item, k), R.and_r(off(a, k), off(b, k), x), ne))
    case True{} G.Three{a, p, b, q, c, r}:
      {==}

def belt_take_ok(e: M.Exit, +armored: Bool, +belt: Bool, +load: G.Load, +item: Nat, +low: U32, +k: Nat, +ne: Yes(off(item, k)), h: Yes(load_off(load, k))) -> Yes(look(G.belt_take(e, armored, belt, load, item, low), k)):
  match e:
    case M.Into{i, +side}:
      belted_ok(Bool.and(M.open(low, side), Bool.or(Bool.not(armored), Bool.or(belt, Bool.not(side)))), load, item, M.entry(side), low, k, ne, h)
    case M.Wall{}:
      {==}
    case M.Sink{}:
      {==}

def hub_take_ok(held: Maybe<&2, Nat>, +f: B.From, +item: Nat, +turns: +List<Nat>, +k: Nat, +ne: Yes(off(item, k))) -> Yes(look(G.hub_take(held, f, item, turns), k)):
  match held:
    case None{}:
      ne
    case Some{i}:
      {==}

def lanes_ok(+sn: Bool, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +k: Nat, a: Yes(queue_off(e, k)), b: Yes(queue_off(n, k)), c: Yes(queue_off(w, k)), d: Yes(queue_off(s, k))) -> Yes(bare(G.Lanes{sn, e, n, w, s}, k)):
  R.and_i(Bool.and(queue_off(e, k), queue_off(n, k)), Bool.and(queue_off(w, k), queue_off(s, k)), R.and_i(queue_off(e, k), queue_off(n, k), a, b), R.and_i(queue_off(w, k), queue_off(s, k), c, d))

def cross_go(+near: B.Four, +sn: Bool, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, dir: Game.Rot, +item: Nat, +tock: Bool, +k: Nat, +ne: Yes(off(item, k)),
  +a: Yes(queue_off(e, k)), +b: Yes(queue_off(n, k)), +c: Yes(queue_off(w, k)), +d: Yes(queue_off(s, k))) -> Yes(look(G.cross_take(near, sn, e, n, w, s, dir, item, tock), k)):
  match dir:
    case Game.East{}:
      guard_ok(G.lane_ok(e, B.pick4(near, Game.East{})), G.Lanes{sn, G.add(e, item, B.fresh_age(sn, tock)), n, w, s}, k,
        lanes_ok(sn, G.add(e, item, B.fresh_age(sn, tock)), n, w, s, k, add_off(e, item, B.fresh_age(sn, tock), k, a, ne), b, c, d))
    case Game.North{}:
      guard_ok(G.lane_ok(n, B.pick4(near, Game.North{})), G.Lanes{sn, e, G.add(n, item, B.fresh_age(sn, tock)), w, s}, k,
        lanes_ok(sn, e, G.add(n, item, B.fresh_age(sn, tock)), w, s, k, a, add_off(n, item, B.fresh_age(sn, tock), k, b, ne), c, d))
    case Game.West{}:
      guard_ok(G.lane_ok(w, B.pick4(near, Game.West{})), G.Lanes{sn, e, n, G.add(w, item, B.fresh_age(sn, tock)), s}, k,
        lanes_ok(sn, e, n, G.add(w, item, B.fresh_age(sn, tock)), s, k, a, b, add_off(w, item, B.fresh_age(sn, tock), k, c, ne), d))
    case Game.South{}:
      guard_ok(G.lane_ok(s, B.pick4(near, Game.South{})), G.Lanes{sn, e, n, w, G.add(s, item, B.fresh_age(sn, tock))}, k,
        lanes_ok(sn, e, n, w, G.add(s, item, B.fresh_age(sn, tock)), k, a, b, c, add_off(s, item, B.fresh_age(sn, tock), k, d, ne)))

def cross_take_ok(+near: B.Four, +sn: Bool, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, dir: Game.Rot, +item: Nat, +tock: Bool, +k: Nat, +ne: Yes(off(item, k)), +h: Yes(bare(G.Lanes{sn, e, n, w, s}, k))) ->
    Yes(look(G.cross_take(near, sn, e, n, w, s, dir, item, tock), k)):
  +en = {Bool.and(queue_off(e, k), queue_off(n, k)) : Bool}
  +ws = {Bool.and(queue_off(w, k), queue_off(s, k)) : Bool}
  +a = {R.and_l(queue_off(e, k), queue_off(n, k), R.and_l(en, ws, h)) : Yes(queue_off(e, k))}
  +b = {R.and_r(queue_off(e, k), queue_off(n, k), R.and_l(en, ws, h)) : Yes(queue_off(n, k))}
  +c = {R.and_l(queue_off(w, k), queue_off(s, k), R.and_r(en, ws, h)) : Yes(queue_off(w, k))}
  +d = {R.and_r(queue_off(w, k), queue_off(s, k), R.and_r(en, ws, h)) : Yes(queue_off(s, k))}
  cross_go(near, sn, e, n, w, s, dir, item, tock, k, ne, a, b, c, d)

def tray_ok(ok: Bool, +item: Nat, +count: Nat, +cool: Nat, +warm: Nat, +turn: Nat, +k: Nat, +ne: Yes(off(item, k))) -> Yes(look(G.tray_in(ok, item, count, cool, warm, turn), k)):
  match ok:
    case True{}:
      ne
    case False{}:
      {==}

def take_ok(part: Maybe<&2, G.Part>, cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +tock: Bool, +k: Nat, +ne: Yes(off(item, k)), +h: Yes(look(cell, k))) -> Yes(look(G.take(part, cell, dir, f, item, tock), k)):
  match part:
    case Some{G.Track{speed, +armored, +rot, front, aligned}}:
      match cell:
        case Some{G.Belt{+load, +low, nap}}:
          belt_take_ok(M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low, k, ne, h)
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
          guard_ok(Bool.and(G.needed(G.nth0(G.needs_of(m), item)), Nat.is_lt(G.nth0(held, item), G.cap_of(m))), G.Craft{m, G.more_at(held, item), p, turn}, k,
            R.and_i(off(G.makes_of(m), k), absent(G.more_at(held, item), 0n, k), R.and_l(off(G.makes_of(m), k), absent(held, 0n, k), h),
              absent_more(held, item, 0n, k, R.and_r(off(G.makes_of(m), k), absent(held, 0n, k), h), ne)))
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
          hub_take_ok(held, f, item, turns, k, ne)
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
        case Some{G.Lanes{+sn, +e, +n, +w, +s}}:
          cross_take_ok(near, sn, e, n, w, s, dir, item, tock, k, ne, h)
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
          guard_ok(Bool.and(Nat.is_lt(G.sum(held), 10n), Bool.or(B.link_of(f), B.not_ahead(to, dir))), G.Stock{G.more_at(held, item), tk, turn, buffer, count, had}, k,
            R.and_i(absent(G.more_at(held, item), 0n, k), queue_off(buffer, k), absent_more(held, item, 0n, k, R.and_l(absent(held, 0n, k), queue_off(buffer, k), h), ne), R.and_r(absent(held, 0n, k), queue_off(buffer, k), h)))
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
            item, count, cool, warm, turn, k, ne)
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

def toggle_ok(f: B.Sides, d: Game.Rot, +k: Nat) -> Yes(bare(G.toggle(f, d), k)):
  match f d:
    case B.Sides{e, n, w, s} Game.East{}:
      {==}
    case B.Sides{e, n, w, s} Game.North{}:
      {==}
    case B.Sides{e, n, w, s} Game.West{}:
      {==}
    case B.Sides{e, n, w, s} Game.South{}:
      {==}

def flip_ok(+me: Maybe<&2, Nat>, p: B.Pick, +f: B.Sides, +w: G.Work, +k: Nat, y: Fit(w, k)) -> Fit(G.flip(me, p, f, w), k):
  match p:
    case B.Go{turn, Some{+d}}:
      stored_ok(Some{G.toggle(f, d)}, False{}, me, w, k, y, toggle_ok(f, d, k))
    case B.Go{turn, None{}}:
      y
    case B.Stay{}:
      y

def hand_ok(fuel: Nat, +parts: +List<G.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, part: Maybe<&2, G.Part>, +cell: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +ne: Yes(off(item, k)), +pp: Yes(sink(part, k)), +h: Yes(look(cell, k)), +y: Fit(w, k)) ->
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
              hand_ok(p, parts, t, to, G.part_at(parts, to), G.cell_at(G.cells_of(v), to), B.heading(pick, dir), on, item, v, k, ps, ne, sink_of(parts, to, k, ps), seen(G.cells_of(v), to, k, cells_ok(v, k, z)), z)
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
        case Some{G.Sink{+goal}}:
          ship_ok(goal, item, w, k, pp, ne, y)
        case None{}:
          stored_ok(G.take(None{}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y, take_ok(None{}, cell, dir, f, item, B.tock_of(t), k, ne, h))
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          stored_ok(G.take(Some{G.Track{sp, ar, ro, fr, al}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y, take_ok(Some{G.Track{sp, ar, ro, fr, al}}, cell, dir, f, item, B.tock_of(t), k, ne, h))
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          stored_ok(G.take(Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y, take_ok(Some{G.Oven{pw, lt, gn, fu, nr}}, cell, dir, f, item, B.tock_of(t), k, ne, h))
        case Some{G.Hub{+nr}}:
          stored_ok(G.take(Some{G.Hub{nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y, take_ok(Some{G.Hub{nr}}, cell, dir, f, item, B.tock_of(t), k, ne, h))
        case Some{G.Cross{+nr}}:
          stored_ok(G.take(Some{G.Cross{nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y, take_ok(Some{G.Cross{nr}}, cell, dir, f, item, B.tock_of(t), k, ne, h))
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          stored_ok(G.take(Some{G.Span{ph, pw, tt, op, nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y, take_ok(Some{G.Span{ph, pw, tt, op, nr}}, cell, dir, f, item, B.tock_of(t), k, ne, h))
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          stored_ok(G.take(Some{G.Lifter{it, ks, gr, un, fu}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y, take_ok(Some{G.Lifter{it, ks, gr, un, fu}}, cell, dir, f, item, B.tock_of(t), k, ne, h))
        case Some{G.Stack{+dk, +fr, +nr}}:
          stored_ok(G.take(Some{G.Stack{dk, fr, nr}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y, take_ok(Some{G.Stack{dk, fr, nr}}, cell, dir, f, item, B.tock_of(t), k, ne, h))
        case Some{G.Fixed{}}:
          stored_ok(G.take(Some{G.Fixed{}}, cell, dir, f, item, B.tock_of(t)), G.asleep(cell), me, w, k, y, take_ok(Some{G.Fixed{}}, cell, dir, f, item, B.tock_of(t), k, ne, h))

def ok_work(w: Maybe<&2, G.Work>, +k: Nat) -> Bool:
  match w:
    case None{}:
      True{}
    case Some{v}:
      fit(v, k)

def ok_sent(x: Maybe<&2, G.Sent>, +k: Nat) -> Bool:
  match x:
    case None{}:
      True{}
    case Some{G.Sent{turn, item, v}}:
      fit(v, k)

def ok_passed(x: G.Passed, +k: Nat) -> Bool:
  match x:
    case G.Passed{rest, v}:
      Bool.and(queue_off(rest, k), fit(v, k))

def ok(r: G.Moved, +k: Nat) -> Bool:
  match r:
    case G.Moved{c, v}:
      Bool.and(fit(v, k), bare(c, k))

def moved(+c: G.Cell, +v: G.Work, +k: Nat, y: Fit(v, k), f: Yes(bare(c, k))) -> Yes(ok(G.Moved{c, v}, k)):
  R.and_i(fit(v, k), bare(c, k), y, f)

def sent_ok(yes: Bool, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +ne: Yes(off(item, k)), +y: Fit(w, k)) -> Yes(ok_work(G.sent(yes, parts, t, to, dir, f, item, w), k)):
  match yes:
    case True{}:
      hand_ok(3n, parts, t, to, G.part_at(parts, to), G.cell_at(G.cells_of(w), to), dir, f, item, w, k, ps, ne, sink_of(parts, to, k, ps), seen(G.cells_of(w), to, k, cells_ok(w, k, y)), y)
    case False{}:
      {==}

def give_ok(+parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +ne: Yes(off(item, k)), +y: Fit(w, k)) -> Yes(ok_work(G.give(parts, t, to, dir, f, item, w), k)):
  sent_ok(G.accepts(3n, parts, G.cells_of(w), to, G.part_at(parts, to), G.cell_at(G.cells_of(w), to), dir, f, item), parts, t, to, dir, f, item, w, k, ps, ne, y)

# ---- Belts ----

def exits_ok(end: Bool, +parts: +List<G.Part>, +t: B.Tick, ln: B.Lane, +item: Nat, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +ne: Yes(off(item, k)), +y: Fit(w, k)) -> Yes(ok_work(G.exits(end, parts, t, ln, item, w), k)):
  match end ln:
    case True{} B.Lane{+me, +front, +rot}:
      give_ok(parts, t, front, rot, B.From{me, True{}, False{}, False{}, False{}, False{}}, item, w, k, ps, ne, y)
    case False{} ln:
      {==}

def leave_ok(+p: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +item: Nat, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +ne: Yes(off(item, k)), +y: Fit(w, k)) -> Yes(ok_work(G.leave(p, parts, t, ln, item, w), k)):
  exits_ok(U32.is_le(M.one(), p), parts, t, ln, item, w, k, ps, ne, y)

def one_ok(gone: Maybe<&2, G.Work>, +a: Nat, +p: U32, +w: G.Work, +k: Nat, +y: Fit(w, k), h: Yes(off(a, k)), z: Yes(ok_work(gone, k))) -> Yes(ok(G.one.go(gone, a, p, w), k)):
  match gone:
    case Some{+v}:
      moved(G.Belt{G.Empty{}, M.one(), 0n}, v, k, z, {==})
    case None{}:
      moved(G.Belt{G.One{a, p}, p, 0n}, w, k, y, h)

def move1_ok(+a: Nat, +p: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +h: Yes(off(a, k)), +y: Fit(w, k)) -> Yes(ok(G.move1(a, p, parts, t, ln, w), k)):
  one_ok(G.leave(p, parts, t, ln, a, w), a, p, w, k, y, h, leave_ok(p, parts, t, ln, a, w, k, ps, h, y))

def two_ok(gone: Maybe<&2, G.Work>, +a: Nat, +p: U32, +b: Nat, +q: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +h: Yes(load_off(G.Two{a, p, b, q}, k)), +y: Fit(w, k), +z: Yes(ok_work(gone, k))) ->
    Yes(ok(G.two.go(gone, a, p, b, q, speed, lim, parts, t, ln, w), k)):
  match gone:
    case Some{+v}:
      move1_ok(b, M.lead(q, speed, lim), parts, t, ln, v, k, ps, R.and_r(off(a, k), off(b, k), h), z)
    case None{}:
      moved(G.Belt{G.Two{a, p, b, M.follow(q, p, speed, lim)}, M.lower(p, M.follow(q, p, speed, lim)), 0n}, w, k, y, h)

def move2_ok(+a: Nat, +p: U32, +b: Nat, +q: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +h: Yes(load_off(G.Two{a, p, b, q}, k)), +y: Fit(w, k)) -> Yes(ok(G.move2(a, p, b, q, speed, lim, parts, t, ln, w), k)):
  two_ok(G.leave(p, parts, t, ln, a, w), a, p, b, q, speed, lim, parts, t, ln, w, k, ps, h, y, leave_ok(p, parts, t, ln, a, w, k, ps, R.and_l(off(a, k), off(b, k), h), y))

def three_ok(gone: Maybe<&2, G.Work>, +a: Nat, +p: U32, +b: Nat, +q: U32, +c: Nat, +r: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +h: Yes(load_off(G.Three{a, p, b, q, c, r}, k)), +y: Fit(w, k), +z: Yes(ok_work(gone, k))) ->
    Yes(ok(G.three.go(gone, a, p, b, q, c, r, speed, lim, parts, t, ln, w), k)):
  match gone:
    case Some{+v}:
      move2_ok(b, M.lead(q, speed, lim), c, r, speed, lim, parts, t, ln, v, k, ps, R.and_r(off(a, k), Bool.and(off(b, k), off(c, k)), h), z)
    case None{}:
      +q1 = {M.follow(q, p, speed, lim) : U32}
      +r1 = {M.follow(r, q1, speed, lim) : U32}
      moved(G.Belt{G.Three{a, p, b, q1, c, r1}, M.lower(M.lower(p, q1), r1), 0n}, w, k, y, h)

def move3_ok(+a: Nat, +p: U32, +b: Nat, +q: U32, +c: Nat, +r: U32, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +h: Yes(load_off(G.Three{a, p, b, q, c, r}, k)), +y: Fit(w, k)) -> Yes(ok(G.move3(a, p, b, q, c, r, speed, lim, parts, t, ln, w), k)):
  three_ok(G.leave(p, parts, t, ln, a, w), a, p, b, q, c, r, speed, lim, parts, t, ln, w, k, ps, h, y, leave_ok(p, parts, t, ln, a, w, k, ps, R.and_l(off(a, k), Bool.and(off(b, k), off(c, k)), h), y))

def roll_ok(load: G.Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +h: Yes(load_off(load, k)), +y: Fit(w, k)) -> Yes(ok(G.roll(load, nap, speed, lim, parts, t, ln, w), k)):
  match load:
    case G.Empty{}:
      moved(G.Belt{G.Empty{}, M.one(), M.doze(Nat.is_lt(nap, 60n), nap)}, w, k, y, {==})
    case G.One{+a, +p}:
      move1_ok(a, M.lead(p, speed, lim), parts, t, ln, w, k, ps, h, y)
    case G.Two{+a, +p, +b, +q}:
      move2_ok(a, M.lead(p, speed, lim), b, q, speed, lim, parts, t, ln, w, k, ps, h, y)
    case G.Three{+a, +p, +b, +q, +c, +r}:
      move3_ok(a, M.lead(p, speed, lim), b, q, c, r, speed, lim, parts, t, ln, w, k, ps, h, y)

# ---- Offering ----

def offer_off(o: G.Offer, +k: Nat) -> Bool:
  match o:
    case G.Offer{items, open, skip}:
      off_all(items, k)

def found_off(x: Maybe<&2, G.Found>, +k: Nat) -> Bool:
  match x:
    case None{}:
      True{}
    case Some{G.Found{n, to, dir, item}}:
      off(item, k)

def first_taken_off(yes: Bool, +i: Nat, rest: Unit -> Maybe<&2, Nat>, +k: Nat, a: Yes(off(i, k)), b: Yes(off_may(rest(Unit{}), k))) -> Yes(off_may(G.first_taken(yes, i, rest), k)):
  match yes:
    case True{}:
      a
    case False{}:
      b

def wanted_off(items: +List<Nat>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +to: Nat, +dir: Game.Rot, +k: Nat, +y: Yes(off_all(items, k))) -> Yes(off_may(G.wanted_one(items, parts, cells, f, to, dir), k)):
  match items:
    case Nil{}:
      {==}
    case Con{+i, +r}:
      first_taken_off(G.accepts(3n, parts, cells, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cells, to), dir, f, i), i, u => G.wanted_one(r, parts, cells, f, to, dir), k,
        R.and_l(off(i, k), off_all(r, k), y), wanted_off(r, parts, cells, f, to, dir, k, R.and_r(off(i, k), off_all(r, k), y)))

def wants_if_off(yes: Bool, +items: +List<Nat>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +to: Nat, +dir: Game.Rot, +k: Nat, +y: Yes(off_all(items, k))) -> Yes(off_may(G.wants_if(yes, items, parts, cells, f, to, dir), k)):
  match yes:
    case True{}:
      wanted_off(items, parts, cells, f, to, dir, k, y)
    case False{}:
      {==}

def due_off(now: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, o: G.Offer, way: B.Way, +k: Nat, +y: Yes(offer_off(o, k))) -> Yes(off_may(G.due(now, parts, cells, f, o, way), k)):
  match now o way:
    case True{} G.Offer{+items, +open, +skip} B.Way{+to, +dir}:
      wants_if_off(Bool.and(B.bit(open, dir), Bool.not(B.skipped(skip, to))), items, parts, cells, f, to, dir, k, y)
    case False{} o way:
      {==}

def found_go(item: Maybe<&2, Nat>, way: B.Way, +n: Nat, rest: Unit -> Maybe<&2, G.Found>, +k: Nat, a: Yes(off_may(item, k)), b: Yes(found_off(rest(Unit{}), k))) -> Yes(found_off(G.found(item, way, n, rest), k)):
  match item way:
    case Some{i} B.Way{to, dir}:
      a
    case None{} way:
      b

def seek_off(ways: +List<B.Way>, +n: Nat, +turn: Nat, +late: Bool, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +k: Nat, +y: Yes(offer_off(o, k))) -> Yes(found_off(G.seek(ways, n, turn, late, parts, cells, f, o), k)):
  match ways:
    case Nil{}:
      {==}
    case Con{+way, +r}:
      +now = {Bool.not(Bool.xor(Nat.is_le(turn, n), late)) : Bool}
      found_go(G.due(now, parts, cells, f, o, way), way, n, u => G.seek(r, 1n+n, turn, late, parts, cells, f, o), k, due_off(now, parts, cells, f, o, way, k, y), seek_off(r, 1n+n, turn, late, parts, cells, f, o, k, y))

def or_early_off(got: Maybe<&2, G.Found>, +ways: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +k: Nat, +y: Yes(offer_off(o, k)), z: Yes(found_off(got, k))) -> Yes(found_off(G.or_early(got, ways, turn, parts, cells, f, o), k)):
  match got:
    case Some{x}:
      z
    case None{}:
      seek_off(ways, 0n, turn, False{}, parts, cells, f, o, k, y)

def scan_off(+ways: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +k: Nat, +y: Yes(offer_off(o, k))) -> Yes(found_off(G.scan(ways, turn, parts, cells, f, o), k)):
  or_early_off(G.seek(ways, 0n, turn, True{}, parts, cells, f, o), ways, turn, parts, cells, f, o, k, y, seek_off(ways, 0n, turn, True{}, parts, cells, f, o, k, y))

def only_off(+item: Nat, +skip: Maybe<&2, Nat>, +k: Nat, +ne: Yes(off(item, k))) -> Yes(offer_off(G.only(item, skip), k)):
  R.and_i(off(item, k), True{}, ne, {==})

def to_ok(+parts: +List<G.Part>, +t: B.Tick, +to: Nat, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +ne: Yes(off(item, k)), +y: Fit(w, k)) ->
    Fit(G.hand(3n, parts, t, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, f, item, w), k):
  hand_ok(3n, parts, t, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, f, item, w, k, ps, ne, sink_at(parts, to, k, ps), seen_at(G.cells_of(w), to, k, cells_ok(w, k, y)), y)

def emit_ok(got: Maybe<&2, G.Found>, +parts: +List<G.Part>, +t: B.Tick, +f: B.From, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +y: Fit(w, k), z: Yes(found_off(got, k))) -> Yes(ok_sent(G.emit(got, parts, t, f, w), k)):
  match got:
    case None{}:
      {==}
    case Some{G.Found{n, +to, +dir, +item}}:
      to_ok(parts, t, to, dir, f, item, w, k, ps, z, y)

def unload_ok(+parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +turn: Nat, +o: G.Offer, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +u: Yes(offer_off(o, k)), +y: Fit(w, k)) -> Yes(ok_sent(G.unload(parts, t, me, near, turn, o, w), k)):
  emit_ok(G.scan(near, turn, parts, G.cells_of(w), B.plain(me), o), parts, t, B.plain(me), w, k, ps, y, scan_off(near, turn, parts, G.cells_of(w), B.plain(me), o, k, u))

# ---- Machines ----

def craft_off(+m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +k: Nat, a: Yes(off(G.makes_of(m), k)), b: Yes(absent(held, 0n, k))) -> Yes(bare(G.Craft{m, held, p, turn}, k)):
  R.and_i(off(G.makes_of(m), k), absent(held, 0n, k), a, b)

def crafted_ok(out: Maybe<&2, G.Sent>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work, +k: Nat, +a: Yes(off(G.makes_of(m), k)), +b: Yes(absent(held, 0n, k)), +y: Fit(w, k), z: Yes(ok_sent(out, k))) -> Yes(ok(G.crafted(out, m, held, p, turn, w), k)):
  match out:
    case Some{G.Sent{+j, item, +v}}:
      moved(G.Craft{m, held, p, j}, v, k, z, craft_off(m, held, p, j, k, a, b))
    case None{}:
      moved(G.Craft{m, G.more_at(held, G.makes_of(m)), p, turn}, w, k, y, craft_off(m, G.more_at(held, G.makes_of(m)), p, turn, k, a, absent_more(held, G.makes_of(m), 0n, k, b, a)))

def offload_one_ok(+parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, r: G.Moved, +k: Nat, +ps: Yes(sinks(parts, k)), +z: Yes(ok(r, k))) -> Yes(ok(G.offload_one(parts, t, i, near, r), k)):
  match r:
    case G.Moved{G.Craft{+m, +held, +p, +turn}, +w}:
      +y = {R.and_l(fit(w, k), bare(G.Craft{m, held, p, turn}, k), z) : Fit(w, k)}
      +c = {R.and_r(fit(w, k), bare(G.Craft{m, held, p, turn}, k), z) : Yes(Bool.and(off(G.makes_of(m), k), absent(held, 0n, k)))}
      +a = {R.and_l(off(G.makes_of(m), k), absent(held, 0n, k), c) : Yes(off(G.makes_of(m), k))}
      crafted_ok(G.unload(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w), m, held, p, turn, w, k, a, R.and_r(off(G.makes_of(m), k), absent(held, 0n, k), c), y,
        unload_ok(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w, k, ps, only_off(G.makes_of(m), None{}, k, a), y))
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

def offload_ok(n: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +r: G.Moved, +k: Nat, +ps: Yes(sinks(parts, k)), +z: Yes(ok(r, k))) -> Yes(ok(G.offload(n, parts, t, i, near, r), k)):
  match n:
    case 0n:
      z
    case 1n+m:
      offload_ok(m, parts, t, i, near, G.offload_one(parts, t, i, near, r), k, ps, offload_one_ok(parts, t, i, near, r, k, ps, z))

def heat_ok(unfinished: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +full: U32, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +a: Yes(off(G.makes_of(m), k)), +b: Yes(absent(held, 0n, k)), +y: Fit(w, k)) ->
    Yes(ok(G.heat(unfinished, m, held, p, full, turn, parts, t, i, near, w), k)):
  match unfinished:
    case True{}:
      moved(G.Craft{m, held, M.lower(p, G.whole_of(m)), turn}, w, k, y, craft_off(m, held, M.lower(p, G.whole_of(m)), turn, k, a, b))
    case False{}:
      +h2 = {G.paid(held, G.needs_of(m)) : +List<Nat>}
      +p2 = {M.lower((p - full : U32), G.whole_of(m)) : U32}
      +c = {G.Craft{m, h2, p2, turn} : G.Cell}
      offload_ok(G.count_of(m), parts, t, i, near, G.Moved{c, w}, k, ps, moved(c, w, k, y, craft_off(m, h2, p2, turn, k, a, absent_paid(held, G.needs_of(m), 0n, k, b))))

def cook_ok(ready: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +gain: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +a: Yes(off(G.makes_of(m), k)), +b: Yes(absent(held, 0n, k)), +y: Fit(w, k)) ->
    Yes(ok(G.cook(ready, m, held, p, turn, gain, full, parts, t, i, near, w), k)):
  match ready:
    case True{}:
      +q = {M.rounded((p + gain : U32)) : U32}
      heat_ok(U32.is_lt(q, full), m, held, q, full, turn, parts, t, i, near, w, k, ps, a, b, y)
    case False{}:
      moved(G.Craft{m, held, p, turn}, w, k, y, craft_off(m, held, p, turn, k, a, b))

def dumped_ok(out: Maybe<&2, G.Sent>, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work, +k: Nat, +a: Yes(off(G.makes_of(m), k)), +b: Yes(absent(held, 0n, k)), +y: Fit(w, k), z: Yes(ok_sent(out, k))) -> Yes(ok(G.dumped(out, m, held, p, turn, w), k)):
  match out:
    case Some{G.Sent{+j, item, +v}}:
      moved(G.Craft{m, G.less_at(held, G.makes_of(m)), p, j}, v, k, z, craft_off(m, G.less_at(held, G.makes_of(m)), p, j, k, a, absent_less(held, G.makes_of(m), 0n, k, b)))
    case None{}:
      moved(G.Craft{m, held, p, turn}, w, k, y, craft_off(m, held, p, turn, k, a, b))

def dump_if_ok(some: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +a: Yes(off(G.makes_of(m), k)), +b: Yes(absent(held, 0n, k)), +y: Fit(w, k)) ->
    Yes(ok(G.dump_if(some, m, held, p, turn, parts, t, i, near, w), k)):
  match some:
    case True{}:
      dumped_ok(G.unload(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w), m, held, p, turn, w, k, a, b, y, unload_ok(parts, t, i, near, turn, G.only(G.makes_of(m), None{}), w, k, ps, only_off(G.makes_of(m), None{}, k, a), y))
    case False{}:
      moved(G.Craft{m, held, p, turn}, w, k, y, craft_off(m, held, p, turn, k, a, b))

def dump_one_ok(+parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, r: G.Moved, +k: Nat, +ps: Yes(sinks(parts, k)), +z: Yes(ok(r, k))) -> Yes(ok(G.dump_one(parts, t, i, near, r), k)):
  match r:
    case G.Moved{G.Craft{+m, +held, +p, +turn}, +w}:
      +c = {R.and_r(fit(w, k), bare(G.Craft{m, held, p, turn}, k), z) : Yes(Bool.and(off(G.makes_of(m), k), absent(held, 0n, k)))}
      dump_if_ok(G.needed(G.nth0(held, G.makes_of(m))), m, held, p, turn, parts, t, i, near, w, k, ps, R.and_l(off(G.makes_of(m), k), absent(held, 0n, k), c), R.and_r(off(G.makes_of(m), k), absent(held, 0n, k), c),
        R.and_l(fit(w, k), bare(G.Craft{m, held, p, turn}, k), z))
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

def dump_all_ok(n: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +r: G.Moved, +k: Nat, +ps: Yes(sinks(parts, k)), +z: Yes(ok(r, k))) -> Yes(ok(G.dump_all(n, parts, t, i, near, r), k)):
  match n:
    case 0n:
      z
    case 1n+m:
      dump_all_ok(m, parts, t, i, near, G.dump_one(parts, t, i, near, r), k, ps, dump_one_ok(parts, t, i, near, r, k, ps, z))

def dump_ok(fire: Bool, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +r: G.Moved, +k: Nat, +ps: Yes(sinks(parts, k)), +z: Yes(ok(r, k))) -> Yes(ok(G.dump(fire, parts, t, i, near, r), k)):
  match fire:
    case False{}:
      z
    case True{}:
      dump_all_ok(G.moved_count(r), parts, t, i, near, r, k, ps, z)

# ---- Routers and junctions ----

def hub_send_ok(go: Bool, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +item: Nat, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +j: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +ne: Yes(off(item, k)), +y: Fit(w, k)) ->
    Yes(ok(G.hub_send(go, parts, t, i, item, from, gate, age, turns, j, to, dir, w), k)):
  match go:
    case True{}:
      moved(G.emptied(item, 1n+j, turns), G.hand(3n, parts, t, Some{to}, List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, B.plain(i), item, w), k, to_ok(parts, t, to, dir, B.plain(i), item, w, k, ps, ne, y), {==})
    case False{}:
      moved(G.Held{Some{item}, from, gate, age, turns}, w, k, y, ne)

def hub_go_ok(got: Maybe<&2, G.Found>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +item: Nat, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +ne: Yes(off(item, k)), +y: Fit(w, k)) -> Yes(ok(G.hub_go(got, parts, t, i, item, from, gate, age, turns, w), k)):
  match got:
    case None{}:
      moved(G.Held{Some{item}, from, gate, age, turns}, w, k, y, ne)
    case Some{G.Found{+j, +to, +dir, it}}:
      hub_send_ok(Bool.or(Nat.is_le(8n, age), Bool.not(G.slow(List.get(&2, G.Part, parts, to)))), parts, t, i, item, from, gate, age, turns, j, to, dir, w, k, ps, ne, y)

def hub_ok(held: Maybe<&2, Nat>, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), h: Yes(off_may(held, k)), +y: Fit(w, k)) -> Yes(ok(G.hub(held, from, gate, age, turns, parts, t, i, near, w), k)):
  match held:
    case None{}:
      moved(G.Held{None{}, from, gate, age, turns}, w, k, y, {==})
    case Some{+it}:
      hub_go_ok(G.scan(near, G.nth0(turns, it), parts, G.cells_of(w), B.plain(i), G.only(it, B.skip_if(gate, from))), parts, t, i, it, from, gate, Nat.min(8n, 1n+age), turns, w, k, ps, h, y)

def ripe_ok(ripe: Bool, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +ne: Yes(off(item, k)), +y: Fit(w, k)) -> Yes(ok_work(G.ripe_give(ripe, parts, t, to, dir, f, item, w), k)):
  match ripe:
    case True{}:
      give_ok(parts, t, to, dir, f, item, w, k, ps, ne, y)
    case False{}:
      {==}

def lane_go_ok(got: Maybe<&2, G.Work>, +item: Nat, +age: Nat, +rest: +List<G.Parcel>, +w: G.Work, +k: Nat, y: Fit(w, k), +h: Yes(Bool.and(off(item, k), queue_off(rest, k))), z: Yes(ok_work(got, k))) -> Yes(ok_passed(G.lane_go(got, item, age, rest, w), k)):
  match got:
    case Some{+v}:
      R.and_i(queue_off(rest, k), fit(v, k), R.and_r(off(item, k), queue_off(rest, k), h), z)
    case None{}:
      R.and_i(Bool.and(off(item, k), queue_off(rest, k)), fit(w, k), h, y)

def lane_ok(q: +List<G.Parcel>, +wait: Nat, +parts: +List<G.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +h: Yes(queue_off(q, k)), +y: Fit(w, k)) -> Yes(ok_passed(G.lane(q, wait, parts, t, to, dir, f, w), k)):
  match q:
    case Nil{}:
      y
    case Con{G.Parcel{+item, +age}, +rest}:
      lane_go_ok(G.ripe_give(Nat.is_le(wait, age), parts, t, to, dir, f, item, w), item, age, rest, w, k, y, h, ripe_ok(Nat.is_le(wait, age), parts, t, to, dir, f, item, w, k, ps, R.and_l(off(item, k), queue_off(rest, k), h), y))

def cross_s_ok(x: G.Passed, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +t: B.Tick, +k: Nat, a: Yes(queue_off(e, k)), b: Yes(queue_off(n, k)), c: Yes(queue_off(w, k)), +y: Yes(ok_passed(x, k))) -> Yes(ok(G.cross_s(x, e, n, w, t), k)):
  match x:
    case G.Passed{+s, +v}:
      moved(G.Lanes{B.tock_of(t), G.older(e, 26n), G.older(n, 26n), G.older(w, 26n), G.older(s, 26n)}, v, k, R.and_r(queue_off(s, k), fit(v, k), y),
        lanes_ok(B.tock_of(t), G.older(e, 26n), G.older(n, 26n), G.older(w, 26n), G.older(s, 26n), k, older_off(e, 26n, k, a), older_off(n, 26n, k, b), older_off(w, 26n, k, c), older_off(s, 26n, k, R.and_l(queue_off(s, k), fit(v, k), y))))

def cross_w_ok(x: G.Passed, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +k: Nat, +ps: Yes(sinks(parts, k)), a: Yes(queue_off(e, k)), b: Yes(queue_off(n, k)), d: Yes(queue_off(s, k)), +y: Yes(ok_passed(x, k))) -> Yes(ok(G.cross_w(x, e, n, s, parts, t, i, near), k)):
  match x:
    case G.Passed{+w, +v}:
      cross_s_ok(G.lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(i), v), e, n, w, t, k, a, b, R.and_l(queue_off(w, k), fit(v, k), y),
        lane_ok(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(i), v, k, ps, d, R.and_r(queue_off(w, k), fit(v, k), y)))

def cross_n_ok(x: G.Passed, +e: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +k: Nat, +ps: Yes(sinks(parts, k)), a: Yes(queue_off(e, k)), c: Yes(queue_off(w, k)), d: Yes(queue_off(s, k)), +y: Yes(ok_passed(x, k))) -> Yes(ok(G.cross_n(x, e, w, s, parts, t, i, near), k)):
  match x:
    case G.Passed{+n, +v}:
      cross_w_ok(G.lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(i), v), e, n, s, parts, t, i, near, k, ps, a, R.and_l(queue_off(n, k), fit(v, k), y), d,
        lane_ok(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(i), v, k, ps, c, R.and_r(queue_off(n, k), fit(v, k), y)))

def cross_e_ok(x: G.Passed, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +k: Nat, +ps: Yes(sinks(parts, k)), b: Yes(queue_off(n, k)), c: Yes(queue_off(w, k)), d: Yes(queue_off(s, k)), +y: Yes(ok_passed(x, k))) -> Yes(ok(G.cross_e(x, n, w, s, parts, t, i, near), k)):
  match x:
    case G.Passed{+e, +v}:
      cross_n_ok(G.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(i), v), e, w, s, parts, t, i, near, k, ps, R.and_l(queue_off(e, k), fit(v, k), y), c, d,
        lane_ok(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(i), v, k, ps, b, R.and_r(queue_off(e, k), fit(v, k), y)))

def cross_ok(+sn: Bool, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: B.Four, +v: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +h: Yes(bare(G.Lanes{sn, e, n, w, s}, k)), +y: Fit(v, k)) -> Yes(ok(G.cross(e, n, w, s, parts, t, i, near, v), k)):
  +en = {Bool.and(queue_off(e, k), queue_off(n, k)) : Bool}
  +ws = {Bool.and(queue_off(w, k), queue_off(s, k)) : Bool}
  cross_e_ok(G.lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(i), v), n, w, s, parts, t, i, near, k, ps, R.and_r(queue_off(e, k), queue_off(n, k), R.and_l(en, ws, h)),
    R.and_l(queue_off(w, k), queue_off(s, k), R.and_r(en, ws, h)), R.and_r(queue_off(w, k), queue_off(s, k), R.and_r(en, ws, h)),
    lane_ok(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(i), v, k, ps, R.and_l(queue_off(e, k), queue_off(n, k), R.and_l(en, ws, h)), y))

# ---- Bridges ----

def stock_off(+held: +List<Nat>, +take: Nat, +turn: Nat, +q: +List<G.Parcel>, +count: Nat, +had: Bool, +k: Nat, a: Yes(absent(held, 0n, k)), b: Yes(queue_off(q, k))) -> Yes(bare(G.Stock{held, take, turn, q, count, had}, k)):
  R.and_i(absent(held, 0n, k), queue_off(q, k), a, b)

def bridge_out_ok(beat: Bool, +q: +List<G.Parcel>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +h: Yes(queue_off(q, k)), +y: Fit(w, k)) -> Yes(ok_passed(G.bridge_out(beat, q, parts, t, i, to, dir, w), k)):
  match beat:
    case True{}:
      lane_ok(q, 74n, parts, t, Some{to}, dir, B.linked(i), w, k, ps, h, y)
    case False{}:
      R.and_i(queue_off(q, k), fit(w, k), h, y)

def bridge_done_ok(x: G.Passed, +held: +List<Nat>, +take: Nat, +turn: Nat, +k: Nat, a: Yes(absent(held, 0n, k)), +y: Yes(ok_passed(x, k))) -> Yes(ok(G.bridge_done(x, held, take, turn), k)):
  match x:
    case G.Passed{+rest, +v}:
      moved(G.Stock{held, take, turn, rest, 0n, False{}}, v, k, R.and_r(queue_off(rest, k), fit(v, k), y), stock_off(held, take, turn, rest, 0n, False{}, k, a, R.and_l(queue_off(rest, k), fit(v, k), y)))

def bridge_ok(tk: G.Taken, +buffer: +List<G.Parcel>, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +a: Yes(taken_off(tk, k)), b: Yes(queue_off(buffer, k)), +y: Fit(w, k)) -> Yes(ok(G.bridge(tk, buffer, turn, parts, t, i, to, dir, w), k)):
  match tk:
    case G.Taken{+item, +held, +take}:
      bridge_done_ok(G.bridge_out(B.beat_of(t), G.pushed(item, buffer), parts, t, i, to, dir, w), held, take, turn, k, R.and_r(off_may(item, k), absent(held, 0n, k), a),
        bridge_out_ok(B.beat_of(t), G.pushed(item, buffer), parts, t, i, to, dir, w, k, ps, pushed_off(item, buffer, k, R.and_l(off_may(item, k), absent(held, 0n, k), a), b), y))

def phase_back_ok(got: Maybe<&2, G.Work>, +it: Nat, +held: +List<Nat>, +take: Nat, +turn: Nat, +count: Nat, +w: G.Work, +k: Nat, h: Yes(off(it, k)), +a: Yes(absent(held, 0n, k)), y: Fit(w, k), z: Yes(ok_work(got, k))) -> Yes(ok(G.phase_back(got, it, held, take, turn, count, w), k)):
  match got:
    case Some{+v}:
      moved(G.Stock{held, take, turn, Nil{}, count, True{}}, v, k, z, stock_off(held, take, turn, Nil{}, count, True{}, k, a, {==}))
    case None{}:
      moved(G.Stock{G.more_at(held, it), take, turn, Nil{}, count, True{}}, w, k, y, stock_off(G.more_at(held, it), take, turn, Nil{}, count, True{}, k, absent_more(held, it, 0n, k, a, h), {==}))

def phase_sent_ok(tk: G.Taken, +count: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +a: Yes(taken_off(tk, k)), +y: Fit(w, k)) -> Yes(ok(G.phase_sent(tk, count, turn, parts, t, i, to, dir, w), k)):
  match tk:
    case G.Taken{None{}, +held, +take}:
      moved(G.Stock{held, take, turn, Nil{}, count, True{}}, w, k, y, stock_off(held, take, turn, Nil{}, count, True{}, k, a, {==}))
    case G.Taken{Some{+it}, +held, +take}:
      +h = {R.and_l(off(it, k), absent(held, 0n, k), a) : Yes(off(it, k))}
      phase_back_ok(G.give(parts, t, Some{to}, dir, B.linked(i), it, w), it, held, take, turn, count, w, k, h, R.and_r(off(it, k), absent(held, 0n, k), a), y, give_ok(parts, t, Some{to}, dir, B.linked(i), it, w, k, ps, h, y))

def phase_go_ok(now: Bool, +count: Nat, +take: Nat, +held: +List<Nat>, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +a: Yes(absent(held, 0n, k)), +y: Fit(w, k)) -> Yes(ok(G.phase_go(now, count, take, held, turn, parts, t, i, to, dir, w), k)):
  match now:
    case False{}:
      moved(G.Stock{held, take, turn, Nil{}, count, True{}}, w, k, y, stock_off(held, take, turn, Nil{}, count, True{}, k, a, {==}))
    case True{}:
      phase_sent_ok(G.take_next(take, held), Nat.sub(count, 2n), turn, parts, t, i, to, dir, w, k, ps, take_next_off(take, held, k, a), y)

def out_go_ok(x: Maybe<&2, G.Sent>, +held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +w: G.Work, +k: Nat, +a: Yes(absent(held, 0n, k)), +b: Yes(queue_off(buffer, k)), y: Fit(w, k), z: Yes(ok_sent(x, k))) -> Yes(ok(G.out_go(x, held, take, turn, buffer, count, w), k)):
  match x:
    case None{}:
      moved(G.Stock{held, take, turn, buffer, count, False{}}, w, k, y, stock_off(held, take, turn, buffer, count, False{}, k, a, b))
    case Some{G.Sent{+j, +item, +v}}:
      moved(G.stock_less(item, held, take, j, buffer, count), v, k, z, stock_off(G.less_at(held, item), take, j, buffer, count, False{}, k, absent_less(held, item, 0n, k, a), b))

def hand_out_ok(+held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +open: B.Sides, +near: +List<B.Way>, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +a: Yes(absent(held, 0n, k)), +b: Yes(queue_off(buffer, k)), +y: Fit(w, k)) ->
    Yes(ok(G.hand_out(held, take, turn, buffer, count, parts, t, i, open, near, w), k)):
  +o = {G.Offer{G.held_items(held, 0n), open, None{}} : G.Offer}
  +got = {G.scan(near, turn, parts, G.cells_of(w), B.plain(i), o) : Maybe<&2, G.Found>}
  out_go_ok(G.emit(got, parts, t, B.plain(i), w), held, take, turn, buffer, count, w, k, a, b, y, emit_ok(got, parts, t, B.plain(i), w, k, ps, y, scan_off(near, turn, parts, G.cells_of(w), B.plain(i), o, k, items_off(held, 0n, k, a))))

def span_ok(to: Maybe<&2, B.Way>, phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +had: Bool, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +a: Yes(absent(held, 0n, k)), +b: Yes(queue_off(buffer, k)), +y: Fit(w, k)) ->
    Yes(ok(G.span(to, phase, powered, open, near, held, take, turn, buffer, count, had, parts, t, i, w), k)):
  match to phase:
    case None{} phase:
      hand_out_ok(held, take, turn, buffer, count, parts, t, i, open, near, w, k, ps, a, b, y)
    case Some{B.Way{+j, +d}} False{}:
      bridge_ok(G.room_take(Nat.is_lt(G.qlen(buffer), 14n), take, held), G.older(buffer, 74n), turn, parts, t, i, j, d, w, k, ps, room_take_off(Nat.is_lt(G.qlen(buffer), 14n), take, held, k, a), older_off(buffer, 74n, k, b), y)
    case Some{B.Way{+j, +d}} True{}:
      +c = {Nat.add(count, M.ones(Bool.and(B.warm_of(t), Bool.and(powered, had)))) : Nat}
      phase_go_ok(Nat.is_le(2n, c), c, take, held, turn, parts, t, i, j, d, w, k, ps, a, y)

# ---- Unloaders: whoever gives something that is k has none ----

def gives_of(s: B.Stat) -> Bool:
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      gives

def fair(s: B.Stat, +item: Nat, +k: Nat) -> Bool:
  Bool.or(off(item, k), Bool.not(gives_of(s)))

def fair_all(ss: +List<B.Stat>, +item: Nat, +k: Nat) -> Bool:
  match ss:
    case Nil{}:
      True{}
    case Con{s, r}:
      Bool.and(fair(s, item, k), fair_all(r, item, k))

def eq_flip(+i: Nat, +j: Nat, +k: Nat, e: Yes(Nat.is_eq(i, j)), o: Yes(off(i, k))) -> Yes(off(j, k)):
  %A.eq_of_is_eq(i, j, e) : Yes(off(_, k))
  o

def counted(yes: Bool, +n: Nat, e: Yes(Bool.not(Nat.is_eq(B.count_if(yes, n), 0n)))) -> Yes(yes):
  match yes:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{}), M.clash(e))

def last_same(last: Maybe<&2, Nat>, +item: Nat, +k: Nat, e: Yes(G.is_item(last, item)), o: Yes(off_may(last, k))) -> Yes(off(item, k)):
  match last:
    case None{}:
      Empty.absurd(Yes(off(item, k)), M.clash(e))
    case Some{+i}:
      eq_flip(i, item, k, e, o)

def gives_off(c: Maybe<&2, G.Cell>, +item: Nat, +k: Nat, +h: Yes(look(c, k)), n: Yes(G.gives(c, item))) -> Yes(off(item, k)):
  match c:
    case Some{G.Craft{+m, +held, p, turn}}:
      absent_nth(held, item, 0n, k, R.and_r(off(G.makes_of(m), k), absent(held, 0n, k), h), n)
    case None{}:
      Empty.absurd(Yes(off(item, k)), M.clash(n))
    case Some{G.Belt{+load, +low, +nap}}:
      Empty.absurd(Yes(off(item, k)), M.clash(n))
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      Empty.absurd(Yes(off(item, k)), M.clash(n))
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(off(item, k)), M.clash(n))
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      Empty.absurd(Yes(off(item, k)), M.clash(n))
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(off(item, k)), M.clash(n))
    case Some{G.Lift{+tm, +ls, +pp}}:
      Empty.absurd(Yes(off(item, k)), M.clash(n))
    case Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      Empty.absurd(Yes(off(item, k)), M.clash(n))
    case Some{G.Still{}}:
      Empty.absurd(Yes(off(item, k)), M.clash(n))

def gives_at_off(p: Maybe<&2, G.Part>, +c: Maybe<&2, G.Cell>, +item: Nat, +k: Nat, +h: Yes(look(c, k)), n: Yes(G.gives_at(p, c, item))) -> Yes(off(item, k)):
  match p:
    case Some{G.Stack{+dock, front, near}}:
      match c:
        case Some{G.Tray{+last, +count, full, cool, warm, turn}}:
          last_same(last, item, k, counted(G.is_item(last, item), count, R.and_r(Bool.not(B.loads(dock)), Bool.not(Nat.is_eq(G.tray_count(last, count, item), 0n)), n)), h)
        case None{}:
          Empty.absurd(Yes(off(item, k)), M.clash(n))
        case Some{G.Belt{+load, +low, +nap}}:
          Empty.absurd(Yes(off(item, k)), M.clash(n))
        case Some{G.Craft{+mk, +hd, +pg, +tn}}:
          Empty.absurd(Yes(off(item, k)), M.clash(n))
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          Empty.absurd(Yes(off(item, k)), M.clash(n))
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          Empty.absurd(Yes(off(item, k)), M.clash(n))
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          Empty.absurd(Yes(off(item, k)), M.clash(n))
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          Empty.absurd(Yes(off(item, k)), M.clash(n))
        case Some{G.Lift{+tm, +ls, +pp}}:
          Empty.absurd(Yes(off(item, k)), M.clash(n))
        case Some{G.Still{}}:
          Empty.absurd(Yes(off(item, k)), M.clash(n))
    case None{}:
      gives_off(c, item, k, h, n)
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
      gives_off(c, item, k, h, n)
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
      gives_off(c, item, k, h, n)
    case Some{G.Hub{+nr}}:
      gives_off(c, item, k, h, n)
    case Some{G.Cross{+nr}}:
      gives_off(c, item, k, h, n)
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
      gives_off(c, item, k, h, n)
    case Some{G.Gate{+kd, +it, +nr}}:
      gives_off(c, item, k, h, n)
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
      gives_off(c, item, k, h, n)
    case Some{G.Sink{+gl}}:
      gives_off(c, item, k, h, n)
    case Some{G.Fixed{}}:
      gives_off(c, item, k, h, n)

def stats_fair(qs: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +item: Nat, +g: G.Grain, +k: Nat, +y: Yes(clean(cells, k))) -> Yes(fair_all(G.stats(qs, parts, cells, me, item, g), item, k)):
  match qs:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, used}, +r}:
      +p = {List.get(&2, G.Part, parts, to) : Maybe<&2, G.Part>}
      +c = {List.get(&2, G.Cell, cells, to) : Maybe<&2, G.Cell>}
      R.and_i(Bool.or(off(item, k), Bool.not(G.gives_at(p, c, item))), fair_all(G.stats(r, parts, cells, me, item, g), item, k),
        or_not(off(item, k), G.gives_at(p, c, item), n => gives_at_off(p, c, item, k, seen_at(cells, to, k, y), n)), stats_fair(r, parts, cells, me, item, g, k, y))

def chosen_fair(c: Maybe<&2, G.Chosen>, +k: Nat) -> Bool:
  match c:
    case None{}:
      True{}
    case Some{G.Chosen{+item, ss}}:
      fair_all(ss, item, k)

def chosen_go(yes: Bool, +item: Nat, +ss: +List<B.Stat>, +k: Nat, y: Yes(fair_all(ss, item, k))) -> Yes(chosen_fair(G.chosen(yes, item, ss), k)):
  match yes:
    case True{}:
      y
    case False{}:
      {==}

def try_fair(+qs: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +item: Nat, +g: G.Grain, +k: Nat, +y: Yes(clean(cells, k))) -> Yes(chosen_fair(G.try(qs, parts, cells, me, item, g), k)):
  +ss = {G.stats(qs, parts, cells, me, item, g) : +List<B.Stat>}
  chosen_go(B.distinct(ss, False{}, False{}), item, ss, k, stats_fair(qs, parts, cells, me, item, g, k, y))

def or_try_fair(a: Maybe<&2, G.Chosen>, b: Unit -> Maybe<&2, G.Chosen>, +k: Nat, x: Yes(chosen_fair(a, k)), y: Yes(chosen_fair(b(Unit{}), k))) -> Yes(chosen_fair(G.or_try(a, b), k)):
  match a:
    case Some{c}:
      x
    case None{}:
      y

def seek_two(a: Maybe<&2, G.Chosen>, +m: Nat, +j: Nat, +kinds: Nat, +qs: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +g: G.Grain, +k: Nat, x: Yes(chosen_fair(a, k)), y: Yes(chosen_fair(G.seek_item(m, j, kinds, qs, parts, cells, me, g), k))) ->
    Yes(chosen_fair(G.or_try(a, u => G.seek_item(m, j, kinds, qs, parts, cells, me, g)), k)):
  or_try_fair(a, u => G.seek_item(m, j, kinds, qs, parts, cells, me, g), k, x, y)

def seek_fair(n: Nat, +i: Nat, +kinds: Nat, +qs: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +g: G.Grain, +k: Nat, +y: Yes(clean(cells, k))) -> Yes(chosen_fair(G.seek_item(n, i, kinds, qs, parts, cells, me, g), k)):
  match n:
    case 0n:
      {==}
    case 1n++m:
      +j = {G.wrapped(i, kinds) : Nat}
      seek_two(G.try(qs, parts, cells, me, i, g), m, j, kinds, qs, parts, cells, me, g, k, try_fair(qs, parts, cells, me, i, g, k, y), seek_fair(m, j, kinds, qs, parts, cells, me, g, k, y))

def choose_fair(set: Maybe<&2, Nat>, +last: Nat, +kinds: Nat, +qs: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +g: G.Grain, +k: Nat, +y: Yes(clean(cells, k))) -> Yes(chosen_fair(G.choose(set, last, kinds, qs, parts, cells, me, g), k)):
  match set:
    case Some{+item}:
      try_fair(qs, parts, cells, me, item, g, k, y)
    case None{}:
      seek_fair(kinds, G.wrapped(last, kinds), kinds, qs, parts, cells, me, g, k, y)

def bump_fair(ss: +List<B.Stat>, +item: Nat, +k: Nat, +y: Yes(fair_all(ss, item, k))) -> Yes(fair_all(B.bump(ss), item, k)):
  match ss:
    case Nil{}:
      {==}
    case Con{B.Stat{+to, +dir, +used, +load, +gives, +takes}, +r}:
      +a = {Bool.or(off(item, k), Bool.not(gives)) : Bool}
      R.and_i(a, fair_all(B.bump(r), item, k), R.and_l(a, fair_all(r, item, k), y), bump_fair(r, item, k, R.and_r(a, fair_all(r, item, k), y)))

def ins_fair(yes: Bool, +x: B.Stat, +e: B.Stat, +rest: +List<B.Stat>, more: Unit -> +List<B.Stat>, +item: Nat, +k: Nat, a: Yes(fair(x, item, k)), +b: Yes(fair(e, item, k)), c: Yes(fair_all(rest, item, k)), d: Yes(fair_all(more(Unit{}), item, k))) ->
    Yes(fair_all(B.ins(yes, x, e, rest, more), item, k)):
  match yes:
    case True{}:
      R.and_i(fair(x, item, k), Bool.and(fair(e, item, k), fair_all(rest, item, k)), a, R.and_i(fair(e, item, k), fair_all(rest, item, k), b, c))
    case False{}:
      R.and_i(fair(e, item, k), fair_all(more(Unit{}), item, k), b, d)

def insert_fair(+full: Nat, +x: B.Stat, sorted: +List<B.Stat>, +item: Nat, +k: Nat, +a: Yes(fair(x, item, k)), +y: Yes(fair_all(sorted, item, k))) -> Yes(fair_all(G.insert(full, x, sorted), item, k)):
  match sorted:
    case Nil{}:
      R.and_i(fair(x, item, k), True{}, a, {==})
    case Con{+e, +rest}:
      +b = {R.and_l(fair(e, item, k), fair_all(rest, item, k), y) : Yes(fair(e, item, k))}
      +c = {R.and_r(fair(e, item, k), fair_all(rest, item, k), y) : Yes(fair_all(rest, item, k))}
      ins_fair(G.before(full, x, e), x, e, rest, u => G.insert(full, x, rest), item, k, a, b, c, insert_fair(full, x, rest, item, k, a, c))

def sort_fair(+full: Nat, ss: +List<B.Stat>, +acc: +List<B.Stat>, +item: Nat, +k: Nat, +y: Yes(fair_all(ss, item, k)), z: Yes(fair_all(acc, item, k))) -> Yes(fair_all(G.sort(full, ss, acc), item, k)):
  match ss:
    case Nil{}:
      z
    case Con{+s, +r}:
      sort_fair(full, r, G.insert(full, s, acc), item, k, R.and_r(fair(s, item, k), fair_all(r, item, k), y), insert_fair(full, s, acc, item, k, R.and_l(fair(s, item, k), fair_all(r, item, k), y), z))

# Whoever is there to give, gives something else.
def giver(s: Maybe<&2, B.Stat>, +item: Nat, +k: Nat) -> Bool:
  match s:
    case None{}:
      True{}
    case Some{x}:
      off(item, k)

def last_if_ok(later: Maybe<&2, B.Stat>, yes: Bool, +s: B.Stat, +item: Nat, +k: Nat, a: Yes(giver(later, item, k)), b: Yes(Bool.or(off(item, k), Bool.not(yes)))) -> Yes(giver(B.last_if(later, yes, s), item, k)):
  match later yes:
    case Some{x} yes:
      a
    case None{} True{}:
      T.either(off(item, k), False{}, Yes(off(item, k)), b, e => e, e => Empty.absurd(Yes(off(item, k)), M.clash(e)))
    case None{} False{}:
      {==}

def last_giver_ok(ss: +List<B.Stat>, +item: Nat, +k: Nat, +y: Yes(fair_all(ss, item, k))) -> Yes(giver(B.last_giver(ss), item, k)):
  match ss:
    case Nil{}:
      {==}
    case Con{B.Stat{+to, +dir, +used, +load, +gives, +takes}, +r}:
      +a = {Bool.or(off(item, k), Bool.not(gives)) : Bool}
      last_if_ok(B.last_giver(r), gives, B.Stat{to, dir, used, load, gives, takes}, item, k, last_giver_ok(r, item, k, R.and_r(a, fair_all(r, item, k), y)), R.and_l(a, fair_all(r, item, k), y))

def less_ok(c: Maybe<&2, G.Cell>, +item: Nat, +k: Nat, +y: Yes(look(c, k))) -> Yes(look(G.less_one(c, item), k)):
  match c:
    case Some{G.Craft{+m, +held, +p, +turn}}:
      craft_off(m, G.less_at(held, item), p, turn, k, R.and_l(off(G.makes_of(m), k), absent(held, 0n, k), y), absent_less(held, item, 0n, k, R.and_r(off(G.makes_of(m), k), absent(held, 0n, k), y)))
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

def lifted_ok(got: Maybe<&2, G.Work>, +from: Nat, +to: Nat, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +w: G.Work, +k: Nat, +y: Fit(w, k), +z: Yes(ok_work(got, k))) -> Yes(ok(G.lifted(got, from, to, item, ss, now, full, w), k)):
  match got:
    case None{}:
      moved(G.Lift{M.lower(now, full), item, B.ranks(B.kept(ss, None{}, None{}))}, G.lose(w), k, lose_ok(w, k, y), {==})
    case Some{+v}:
      +c = {G.less_one(G.cell_at(G.cells_of(v), Some{from}), item) : Maybe<&2, G.Cell>}
      moved(G.Lift{(now - full : U32), item, B.ranks(B.kept(ss, Some{from}, Some{to}))}, G.stored(c, False{}, Some{from}, v), k,
        stored_ok(c, False{}, Some{from}, v, k, z, less_ok(G.cell_at(G.cells_of(v), Some{from}), item, k, seen(G.cells_of(v), Some{from}, k, cells_ok(v, k, z)))), {==})

def moving_ok(yes: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +ne: Yes(off(item, k)), +y: Fit(w, k)) -> Yes(ok(G.moving(yes, to, dir, from, item, ss, now, full, parts, t, i, w), k)):
  match yes:
    case True{}:
      lifted_ok(G.give(parts, t, Some{to}, dir, B.plain(i), item, w), from, to, item, ss, now, full, w, k, y, give_ok(parts, t, Some{to}, dir, B.plain(i), item, w, k, ps, ne, y))
    case False{}:
      moved(G.Lift{M.lower(now, full), item, B.ranks(B.kept(ss, None{}, None{}))}, w, k, y, {==})

def move_ok(to: Maybe<&2, B.Stat>, from: Maybe<&2, B.Stat>, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), h: Yes(giver(from, item, k)), +y: Fit(w, k)) -> Yes(ok(G.move(to, from, item, ss, now, full, parts, t, i, w), k)):
  match to from:
    case Some{B.Stat{+tk, +td, tu, +tl, tg, tt}} Some{B.Stat{+fk, fd, fu, +fl, fg, +ft}}:
      moving_ok(Bool.or(Bool.not(Nat.is_eq(fl, tl)), Bool.not(ft)), tk, td, fk, item, ss, now, full, parts, t, i, w, k, ps, h, y)
    case None{} from:
      moved(G.Lift{M.lower(now, full), item, B.ranks(B.kept(ss, None{}, None{}))}, w, k, y, {==})
    case Some{B.Stat{tk, td, tu, tl, tg, tt}} None{}:
      moved(G.Lift{M.lower(now, full), item, B.ranks(B.kept(ss, None{}, None{}))}, w, k, y, {==})

def act_ok(c: Maybe<&2, G.Chosen>, +gr: G.Grain, +now: U32, +full: U32, +last: Nat, +qs: +List<B.Partner>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), h: Yes(chosen_fair(c, k)), +y: Fit(w, k)) -> Yes(ok(G.act(c, gr, now, full, last, qs, parts, t, i, w), k)):
  match c:
    case None{}:
      moved(G.Lift{M.lower(now, full), last, qs}, w, k, y, {==})
    case Some{G.Chosen{+item, +ss}}:
      +so = {G.sort(G.full_of(gr), B.bump(ss), Nil{}) : +List<B.Stat>}
      move_ok(B.first_taker(so), B.last_giver(so), item, so, now, full, parts, t, i, w, k, ps, last_giver_ok(so, item, k, sort_fair(G.full_of(gr), B.bump(ss), Nil{}, item, k, bump_fair(ss, item, k, h), {==})), y)

def lifting_ok(few: Bool, wait: Bool, +set: Maybe<&2, Nat>, +kinds: Nat, +gr: G.Grain, +timer: U32, +now: U32, +full: U32, +last: Nat, +qs: +List<B.Partner>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +y: Fit(w, k)) ->
    Yes(ok(G.lifting(few, wait, set, kinds, gr, timer, now, full, last, qs, parts, t, i, w), k)):
  match few wait:
    case True{} wait:
      moved(G.Lift{timer, last, qs}, w, k, y, {==})
    case False{} True{}:
      moved(G.Lift{now, last, qs}, w, k, y, {==})
    case False{} False{}:
      act_ok(G.choose(set, last, kinds, qs, parts, G.cells_of(w), i, gr), gr, now, full, last, qs, parts, t, i, w, k, ps, choose_fair(set, last, kinds, qs, parts, G.cells_of(w), i, gr, k, cells_ok(w, k, y)), y)

# ---- Plastanium conveyors ----

def tray_at(+last: Maybe<&2, Nat>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +w: G.Work, +k: Nat, h: Yes(off_may(last, k)), y: Fit(w, k)) -> Yes(ok(G.Moved{G.Tray{last, count, full, cool, warm, turn}, w}, k)):
  moved(G.Tray{last, count, full, cool, warm, turn}, w, k, y, h)

def tray_offer_off(last: Maybe<&2, Nat>, +k: Nat, h: Yes(off_may(last, k))) -> Yes(offer_off(G.tray_offer(last), k)):
  match last:
    case None{}:
      {==}
    case Some{+i}:
      only_off(i, None{}, k, h)

def tray_done_ok(done: Bool, +j: Nat, +v: G.Work, more: Nat -> G.Work -> G.Moved, +k: Nat, y: Fit(v, k), z: Yes(ok(more(j, v), k))) -> Yes(ok(G.tray_done(done, j, v, more), k)):
  match done:
    case True{}:
      tray_at(None{}, 0n, False{}, 0n, 0n, j, v, k, {==}, y)
    case False{}:
      z

def poured_ok(out: Maybe<&2, G.Sent>, +last: Maybe<&2, Nat>, +count: Nat, +turn: Nat, +w: G.Work, more: Nat -> G.Work -> G.Moved, +k: Nat, h: Yes(off_may(last, k)), +y: Fit(w, k), +z: Yes(ok_sent(out, k)), f: @+j:Nat -> @+v:G.Work -> Fit(v, k) -> Yes(ok(more(j, v), k))) ->
    Yes(ok(G.poured(out, last, count, turn, w, more), k)):
  match out:
    case None{}:
      tray_at(last, count, True{}, 0n, 0n, turn, w, k, h, y)
    case Some{G.Sent{+j, item, +v}}:
      tray_done_ok(Nat.is_eq(count, 1n), j, v, more, k, z, f(j, v, z))

def pour_out_ok(fuel: Nat, +last: Maybe<&2, Nat>, +count: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +h: Yes(off_may(last, k)), +y: Fit(w, k)) -> Yes(ok(G.pour_out(fuel, last, count, turn, parts, t, i, near, w), k)):
  match fuel:
    case 0n:
      tray_at(last, count, True{}, 0n, 0n, turn, w, k, h, y)
    case 1n++p:
      poured_ok(G.unload(parts, t, i, near, turn, G.tray_offer(last), w), last, count, turn, w, j => v => G.pour_out(p, last, Nat.sub(count, 1n), j, parts, t, i, near, v), k, h, y,
        unload_ok(parts, t, i, near, turn, G.tray_offer(last), w, k, ps, tray_offer_off(last, k, h), y), +j => +v => +z => pour_out_ok(p, last, Nat.sub(count, 1n), j, parts, t, i, near, v, k, ps, h, z))

def pass_to_ok(front: Maybe<&2, Nat>, part: Maybe<&2, G.Part>, cell: Maybe<&2, G.Cell>, +last: Maybe<&2, Nat>, +count: Nat, +warm: Nat, +turn: Nat, +w: G.Work, +k: Nat, +h: Yes(off_may(last, k)), +y: Fit(w, k)) -> Yes(ok(G.pass_to(front, part, cell, last, count, warm, turn, w), k)):
  match front:
    case None{}:
      tray_at(last, count, True{}, 0n, warm, turn, w, k, h, y)
    case Some{+j}:
      match part:
        case Some{G.Stack{d2, f2, n2}}:
          match cell:
            case Some{G.Tray{l2, +c2, True{}, cool2, warm2, +t2}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, k, h, y)
            case Some{G.Tray{l2, +c2, False{}, cool2, warm2, +t2}}:
              +c = {G.Tray{last, Nat.add(c2, count), True{}, 16n, 0n, t2} : G.Cell}
              tray_at(last, 0n, False{}, 30n, 15n, turn, G.put(j, c, False{}, w), k, h, put_ok(j, c, False{}, w, k, y, h))
            case None{}:
              tray_at(last, count, True{}, 0n, warm, turn, w, k, h, y)
            case Some{G.Belt{+load, +low, +nap}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, k, h, y)
            case Some{G.Craft{+mk, +hd, +pg, +tn}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, k, h, y)
            case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, k, h, y)
            case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, k, h, y)
            case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, k, h, y)
            case Some{G.Flips{+e1, +n1, +w1, +s1}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, k, h, y)
            case Some{G.Lift{+tm, +ls, +pp}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, k, h, y)
            case Some{G.Still{}}:
              tray_at(last, count, True{}, 0n, warm, turn, w, k, h, y)
        case None{}:
          tray_at(last, count, True{}, 0n, warm, turn, w, k, h, y)
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, k, h, y)
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, k, h, y)
        case Some{G.Hub{+nr}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, k, h, y)
        case Some{G.Cross{+nr}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, k, h, y)
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, k, h, y)
        case Some{G.Gate{+kd, +it, +nr}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, k, h, y)
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, k, h, y)
        case Some{G.Sink{+gl}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, k, h, y)
        case Some{G.Fixed{}}:
          tray_at(last, count, True{}, 0n, warm, turn, w, k, h, y)

def pass_on_ok(go: Bool, +front: Maybe<&2, Nat>, +last: Maybe<&2, Nat>, +count: Nat, +warm: Nat, +turn: Nat, +parts: +List<G.Part>, +w: G.Work, +k: Nat, +h: Yes(off_may(last, k)), +y: Fit(w, k)) -> Yes(ok(G.pass_on(go, front, last, count, warm, turn, parts, w), k)):
  match go:
    case False{}:
      tray_at(last, count, True{}, 0n, warm, turn, w, k, h, y)
    case True{}:
      pass_to_ok(front, G.part_at(parts, front), G.cell_at(G.cells_of(w), front), last, count, warm, turn, w, k, h, y)

def hauling_ok(go: Bool, dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, Nat>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +h: Yes(off_may(last, k)), +y: Fit(w, k)) ->
    Yes(ok(G.hauling(go, dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w), k)):
  match go dock:
    case False{} dock:
      tray_at(last, count, full, cool, warm, turn, w, k, h, y)
    case True{} B.Unloads{}:
      pour_out_ok(count, last, count, turn, parts, t, i, near, w, k, ps, h, y)
    case True{} B.Loads{}:
      pass_on_ok(Nat.is_lt(9n, count), front, last, count, warm, turn, parts, w, k, h, y)
    case True{} B.Hauls{}:
      pass_on_ok(True{}, front, last, count, warm, turn, parts, w, k, h, y)

# ---- Every update, and a tick ----

def update_ok(part: Maybe<&2, G.Part>, c: G.Cell, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +h: Yes(bare(c, k)), +y: Fit(w, k)) -> Yes(ok(G.update(part, c, parts, t, i, w), k)):
  match part:
    case Some{G.Track{+speed, armored, +rot, +front, +aligned}}:
      match c:
        case G.Belt{+load, +low, +nap}:
          roll_ok(load, nap, speed, G.limit(aligned, front, G.cells_of(w)), parts, t, B.Lane{i, front, rot}, w, k, ps, h, y)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, k, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, k, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, k, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, k, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, k, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, k, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, k, y, h)
        case G.Still{}:
          moved(G.Still{}, w, k, y, h)
    case Some{G.Oven{+powered, +late, +gain, +full, +near}}:
      match c:
        case G.Craft{+m, +held, +p, +turn}:
          +r = {Bool.and(Bool.and(powered, Bool.and(Bool.or(Bool.not(late), B.warm_of(t)), G.has_room(m, G.nth0(held, G.makes_of(m))))), G.affords(held, G.needs_of(m))) : Bool}
          dump_ok(B.fire_of(t), parts, t, i, near, G.cook(r, m, held, p, turn, gain, full, parts, t, i, near, w), k, ps,
            cook_ok(r, m, held, p, turn, gain, full, parts, t, i, near, w, k, ps, R.and_l(off(G.makes_of(m), k), absent(held, 0n, k), h), R.and_r(off(G.makes_of(m), k), absent(held, 0n, k), h), y))
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, k, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, k, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, k, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, k, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, k, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, k, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, k, y, h)
        case G.Still{}:
          moved(G.Still{}, w, k, y, h)
    case Some{G.Hub{+near}}:
      match c:
        case G.Held{+held, +from, +gate, +age, +turns}:
          hub_ok(held, from, gate, age, turns, parts, t, i, near, w, k, ps, h, y)
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, k, y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, k, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, k, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, k, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, k, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, k, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, k, y, h)
        case G.Still{}:
          moved(G.Still{}, w, k, y, h)
    case Some{G.Cross{+near}}:
      match c:
        case G.Lanes{+sn, +e, +n, +w2, +s}:
          cross_ok(sn, e, n, w2, s, parts, t, i, near, w, k, ps, h, y)
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, k, y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, k, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, k, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, k, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, k, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, k, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, k, y, h)
        case G.Still{}:
          moved(G.Still{}, w, k, y, h)
    case Some{G.Span{+phase, +powered, +to, +open, +near}}:
      match c:
        case G.Stock{+held, +take, +turn, +buffer, +count, +had}:
          span_ok(to, phase, powered, open, near, held, take, turn, buffer, count, had, parts, t, i, w, k, ps, R.and_l(absent(held, 0n, k), queue_off(buffer, k), h), R.and_r(absent(held, 0n, k), queue_off(buffer, k), h), y)
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, k, y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, k, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, k, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, k, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, k, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, k, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, k, y, h)
        case G.Still{}:
          moved(G.Still{}, w, k, y, h)
    case Some{G.Lifter{+set, +kinds, +grain, +unit, +full}}:
      match c:
        case G.Lift{+timer, +last, +qs}:
          lifting_ok(Nat.is_lt(List.length(&2, B.Partner, qs), 2n), U32.is_lt((timer + unit : U32), full), set, kinds, grain, timer, (timer + unit : U32), full, last, qs, parts, t, i, w, k, ps, y)
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, k, y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, k, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, k, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, k, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, k, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, k, y, h)
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          moved(G.Tray{ls, ct, fl, cl, wm, tn}, w, k, y, h)
        case G.Still{}:
          moved(G.Still{}, w, k, y, h)
    case Some{G.Stack{+dock, +front, +near}}:
      match c:
        case G.Tray{+last, +count, +full, +cool, +warm, +turn}:
          hauling_ok(Bool.and(full, Nat.is_eq(Nat.sub(cool, 1n), 0n)), dock, front, near, last, count, full, Nat.sub(cool, 1n), Nat.sub(warm, 1n), turn, parts, t, i, w, k, ps, h, y)
        case G.Belt{+load, +low, +nap}:
          moved(G.Belt{load, low, nap}, w, k, y, h)
        case G.Craft{+mk, +hd, +pg, +tn}:
          moved(G.Craft{mk, hd, pg, tn}, w, k, y, h)
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          moved(G.Held{it, fr, gt, ag, ts}, w, k, y, h)
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          moved(G.Lanes{sn, e1, n1, w1, s1}, w, k, y, h)
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          moved(G.Stock{hd, tk, tn, bf, ct, hh}, w, k, y, h)
        case G.Flips{+e1, +n1, +w1, +s1}:
          moved(G.Flips{e1, n1, w1, s1}, w, k, y, h)
        case G.Lift{+tm, +ls, +pp}:
          moved(G.Lift{tm, ls, pp}, w, k, y, h)
        case G.Still{}:
          moved(G.Still{}, w, k, y, h)
    case None{}:
      moved(c, w, k, y, h)
    case Some{G.Gate{+kd, +it, +nr}}:
      moved(c, w, k, y, h)
    case Some{G.Sink{+gl}}:
      moved(c, w, k, y, h)
    case Some{G.Fixed{}}:
      moved(c, w, k, y, h)

def requeue_ok(gone: Bool, +c: G.Cell, +i: Nat, w: G.Work, +k: Nat, h: Yes(bare(c, k)), +y: Fit(w, k)) -> Fit(G.requeue(gone, c, i, w), k):
  match gone w:
    case True{} G.Work{+cells, done, todo, +sold, wrong, lost}:
      R.and_i(clean(List.set(&2, G.Cell, cells, i, c), k), Nat.is_eq(sold, 0n), set_clean(cells, i, k, c, R.and_l(clean(cells, k), Nat.is_eq(sold, 0n), y), h), R.and_r(clean(cells, k), Nat.is_eq(sold, 0n), y))
    case False{} G.Work{+cells, done, todo, +sold, wrong, lost}:
      R.and_i(clean(List.set(&2, G.Cell, cells, i, c), k), Nat.is_eq(sold, 0n), set_clean(cells, i, k, c, R.and_l(clean(cells, k), Nat.is_eq(sold, 0n), y), h), R.and_r(clean(cells, k), Nat.is_eq(sold, 0n), y))

def settle_ok(+i: Nat, r: G.Moved, +k: Nat, +z: Yes(ok(r, k))) -> Fit(G.settle(i, r), k):
  match r:
    case G.Moved{+c, +w}:
      requeue_ok(G.cell_asleep(c), c, i, w, k, R.and_r(fit(w, k), bare(c, k), z), R.and_l(fit(w, k), bare(c, k), z))

def visit_ok(cell: Maybe<&2, G.Cell>, +part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +h: Yes(look(cell, k)), +y: Fit(w, k)) -> Fit(G.visit(cell, part, parts, t, i, w), k):
  match cell w:
    case None{} G.Work{cells, done, todo, sold, wrong, lost}:
      y
    case Some{+c} +w:
      settle_ok(i, G.update(part, c, parts, t, i, w), k, update_ok(part, c, parts, t, i, w, k, ps, h, y))

def run_ok(fuel: Nat, +parts: +List<G.Part>, +t: B.Tick, w: G.Work, +k: Nat, +ps: Yes(sinks(parts, k)), +y: Fit(w, k)) -> Fit(G.run(fuel, parts, t, w), k):
  match fuel w:
    case 0n G.Work{cells, done, Nil{}, sold, wrong, lost}:
      y
    case 0n G.Work{cells, done, Con{i, r}, sold, wrong, lost}:
      y
    case 1n+f G.Work{cells, done, Nil{}, sold, wrong, lost}:
      y
    case 1n+f G.Work{+cells, +done, Con{+i, +r}, +sold, +wrong, +lost}:
      +v = {G.Work{cells, done, r, sold, wrong, lost} : G.Work}
      run_ok(f, parts, t, G.visit(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, v), k, ps,
        visit_ok(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, v, k, ps, seen_at(cells, i, k, R.and_l(clean(cells, k), Nat.is_eq(sold, 0n), y)), y))

def ok_fill(f: G.Fill, +k: Nat) -> Bool:
  match f:
    case G.Fill{level, count, w}:
      fit(w, k)

def fed_ok(took: Maybe<&2, G.Work>, +level: Nat, +unit: Nat, +count: Nat, +w: G.Work, +k: Nat, y: Fit(w, k), z: Yes(ok_work(took, k))) -> Yes(ok_fill(G.fed(took, level, unit, count, w), k)):
  match took:
    case Some{v}:
      z
    case None{}:
      y

def fill_go_ok(n: Nat, +parts: +List<G.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: Nat, f: G.Fill, +k: Nat, +ps: Yes(sinks(parts, k)), +ne: Yes(off(item, k)), +y: Yes(ok_fill(f, k))) -> Yes(ok_fill(G.fill.go(n, parts, t, entry, dir, back, unit, item, f), k)):
  match n f:
    case 0n f:
      y
    case 1n+p G.Fill{+level, +count, +w}:
      +got = {G.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w) : Maybe<&2, G.Work>}
      fill_go_ok(p, parts, t, entry, dir, back, unit, item, G.fed(got, level, unit, count, w), k, ps, ne, fed_ok(got, level, unit, count, w, k, y, ripe_ok(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w, k, ps, ne, y)))

def capped_ok(+unit: Nat, f: G.Fill, +k: Nat, y: Yes(ok_fill(f, k))) -> Yes(ok_fill(G.capped(unit, f), k)):
  match f:
    case G.Fill{level, count, w}:
      y

def absorb_ok(f: G.Fill, acc: G.Pour, +k: Nat, y: Yes(ok_fill(f, k))) -> Fit(G.work_of(G.absorb(f, acc)), k):
  match f acc:
    case G.Fill{level, count, w} G.Pour{levels, old}:
      y

def pour_ok(fs: +List<G.Feed>, +parts: +List<G.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: G.Pour, +k: Nat, +ps: Yes(sinks(parts, k)), +o: Yes(K.others(fs, k)), +y: Fit(G.work_of(acc), k)) -> Fit(G.work_of(G.pour(fs, parts, t, levels, acc)), k):
  match fs:
    case Nil{}:
      y
    case Con{G.Feed{+entry, +dir, +back, +item, +rate}, +r}:
      +f = {G.Feed{entry, dir, back, item, rate} : G.Feed}
      +w = {G.work_of(acc) : G.Work}
      +z = {G.fill(f, parts, t, P.head0(levels), w) : G.Fill}
      +f0 = {G.Fill{Nat.add(Rate.num(rate), P.head0(levels)), 0n, w} : G.Fill}
      pour_ok(r, parts, t, P.tail0(levels), G.absorb(z, acc), k, ps, R.and_r(off(item, k), K.others(r, k), o),
        absorb_ok(z, acc, k, capped_ok(Rate.den(rate), G.fill.go(6n, parts, t, entry, dir, back, Rate.den(rate), item, f0), k, fill_go_ok(6n, parts, t, entry, dir, back, Rate.den(rate), item, f0, k, ps, R.and_l(off(item, k), K.others(r, k), o), y))))

def ran_ok(+parts: +List<G.Part>, +t: B.Tick, p: G.Pour, +k: Nat, +ps: Yes(sinks(parts, k)), +y: Fit(G.work_of(p), k)) -> Fit(G.work_of(G.ran(parts, t, p)), k):
  match p:
    case G.Pour{levels, +w}:
      run_ok(Nat.mul(4n, List.length(&2, G.Part, parts)), parts, t, w, k, ps, y)

def state_cells(s: G.State) -> +List<G.Cell>:
  match s:
    case G.State{cells, order, levels, clock, warm, fault}:
      cells

# After a tick: none inside, none sold.
def ended(r: G.After, +k: Nat) -> Bool:
  match r:
    case G.After{s, sold}:
      Bool.and(clean(state_cells(s), k), Nat.is_eq(sold, 0n))

def deliver_none(f: Bool, sold: Nat, y: Yes(Nat.is_eq(sold, 0n))) -> Yes(Nat.is_eq(M.deliver(f, sold), 0n)):
  match f:
    case True{}:
      {==}
    case False{}:
      y

def close_ok(p: G.Pour, +clock: Nat, +fault: Bool, +k: Nat, +y: Fit(G.work_of(p), k)) -> Yes(ended(G.close(p, clock, fault), k)):
  match p:
    case G.Pour{levels, G.Work{+cells, done, todo, +sold, +wrong, +lost}}:
      +f = {Bool.or(fault, Bool.or(lost, wrong)) : Bool}
      R.and_i(clean(cells, k), Nat.is_eq(M.deliver(f, sold), 0n), R.and_l(clean(cells, k), Nat.is_eq(sold, 0n), y), deliver_none(f, sold, R.and_r(clean(cells, k), Nat.is_eq(sold, 0n), y)))

def tick_ok(+parts: +List<G.Part>, +feeds: +List<G.Feed>, +gauge: Nat, s: G.State, +k: Nat, +ps: Yes(sinks(parts, k)), +o: Yes(K.others(feeds, k)), +y: Yes(clean(state_cells(s), k))) -> Yes(ended(G.tick(G.Plant{parts, feeds, gauge}, s), k)):
  match s:
    case G.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +t = {B.tick_of(B.later(clock), warm) : B.Tick}
      +p0 = {G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}} : G.Pour}
      close_ok(G.ran(parts, t, G.pour(feeds, parts, t, levels, p0)), B.later(clock), fault, k,
        ran_ok(parts, t, G.pour(feeds, parts, t, levels, p0), k, ps, pour_ok(feeds, parts, t, levels, p0, k, ps, o, R.and_i(clean(cells, k), True{}, y, {==}))))

def after_ok(+m: G.Plant, r: G.After, +k: Nat, +y: Yes(ended(r, k))) -> Yes(clean(state_cells(L.live_state(G.after(m, r))), k)):
  match r:
    case G.After{+s, +sold}:
      R.and_l(clean(state_cells(s), k), Nat.is_eq(sold, 0n), y)

def report_none(r: G.After, +k: Nat, +y: Yes(ended(r, k))) -> {G.report_of(r) == 0n : Nat}:
  match r:
    case G.After{+s, +sold}:
      A.eq_of_is_eq(sold, 0n, R.and_r(clean(state_cells(s), k), Nat.is_eq(sold, 0n), y))

# Whatever the inlets bring: no k was sold, in any number of ticks.
law step_none:
  for w: +List<S.Haul>
  for +parts: +List<G.Part>
  for +feeds: +List<G.Feed>
  for +gauge: Nat
  for +s: G.State
  for +k: Nat
  for +ps: Yes(sinks(parts, k))
  for +o: Yes(K.others(feeds, k))
  for +y: Yes(clean(state_cells(s), k))
  {L.gained(~G.report, w, G.Plant{parts, feeds, gauge}, s) == 0n : Nat}

def step_none(w, parts, feeds, gauge, s, k, ps, o, y):
  match w:
    case Nil{}:
      {==}
    case Con{S.Haul{+bs}, +rest}:
      +m = {G.Plant{parts, feeds, gauge} : G.Plant}
      +f2 = {L.loaded(feeds, bs) : +List<G.Feed>}
      +m2 = {G.Plant{parts, f2, gauge} : G.Plant}
      +e = {tick_ok(parts, f2, gauge, s, k, ps, K.loaded_others(feeds, bs, k, o), y) : Yes(ended(G.tick(m2, s), k))}
      %Equal.sym(Nat, G.report_of(G.tick(m2, s)), 0n, report_none(G.tick(m2, s), k, e)) : {Nat.add(_, L.gained(~G.report, rest, m, L.after(m, S.Haul{bs}, s))) == 0n : Nat}
      step_none(rest, parts, feeds, gauge, L.after(m, S.Haul{bs}, s), k, ps, o, after_ok(m2, G.tick(m2, s), k, e))
