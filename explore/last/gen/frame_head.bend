import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Handover.bend as H
import ./Machine.bend as M

# What an update of one block leaves alone in another.
#
# Block j is watched. An eye says what is looked for in its cell: that a bridge end has not handed
# anything out yet, that a belt has room or holds something, or that coal or sand is at the head of a
# belt. Whatever another block does, in whatever order, what was seen is still there after it, and
# block j is still waiting for its own update (visit_seen).

# ---- What is watched ----

type Eye is Data:
  # The next search of the neighbours starts at the first one.
  Turn{}
  # A belt that is empty with room at its start, or not empty.
  Room{}
  # Coal or sand at the head of an awake belt, at its end within k updates at this speed.
  Lead{k: Nat, speed: U32}

# An item at p is at the end of the belt within 1 + k updates, if nothing is in its way.
def soon(k: Nat, +speed: U32, +p: U32) -> Bool:
  match k:
    case 0n:
      U32.is_le(M.one(), M.lead(p, speed, M.one()))
    case 1n+j:
      U32.is_le(M.one(), M.lead(p, speed, M.one())) || soon(j, speed, M.lead(p, speed, M.one()))

def heads(l: M.Load, k: Nat, +speed: U32) -> Bool:
  match l:
    case M.Empty{}:
      False{}
    case M.One{a, p}:
      H.raw(a) && soon(k, speed, p)
    case M.Two{a, p, b, q}:
      H.raw(a) && soon(k, speed, p)
    case M.Three{a, p, b, q, c, r}:
      H.raw(a) && soon(k, speed, p)

def roomy(l: M.Load, +low: U32) -> Bool:
  match l:
    case M.Empty{}:
      M.open(low, False{}) && M.open(low, True{})
    case o:
      True{}

def belt_eye(y: Eye, load: M.Load, +low: U32, nap: Nat) -> Bool:
  match y:
    case Turn{}:
      False{}
    case Room{}:
      roomy(load, low)
    case Lead{k, speed}:
      Nat.is_eq(nap, 0n) && heads(load, k, speed)

def stock_eye(y: Eye, turn: Nat) -> Bool:
  match y:
    case Turn{}:
      Nat.is_eq(turn, 0n)
    case o:
      False{}

def eye(+y: Eye, c: Maybe<&2, B.Cell>) -> Bool:
  match c:
    case Some{B.Belt{load, +low, nap}}:
      belt_eye(y, load, low, nap)
    case Some{B.Stock{sand, coal, silicon, take, turn, buffer, count, had}}:
      stock_eye(y, turn)
    case o:
      False{}

# Block j is still in the order of this tick (now), or in it, done with, or asleep.
def lined(now: Bool, +j: Nat, c: Maybe<&2, B.Cell>, done: +List<Nat>, todo: +List<Nat>) -> Bool:
  B.has_nat(todo, j) || (Bool.not(now) && (B.asleep(c) || B.has_nat(done, j)))

def placed(now: Bool, +y: Eye, +j: Nat, w: B.Work) -> Bool:
  match w:
    case B.Work{+cells, done, todo, sold, wrong, lost}:
      eye(y, List.get(&2, B.Cell, cells, j)) && lined(now, j, List.get(&2, B.Cell, cells, j), done, todo)

# ---- Lists and truth values ----

def or_left(a: Bool, -b: Bool, e: M.Yes(a)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(b), M.clash(e))

def or_right(a: Bool, -b: Bool, e: M.Yes(b)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      e

def or_else(a: Bool, -b: Bool, -P: Data, e: M.Yes(a || b), f: M.Yes(a) -> P, g: M.Yes(b) -> P) -> P:
  match a:
    case True{}:
      f({==})
    case False{}:
      g(e)

def not_or(b: Bool) -> M.Yes(Bool.not(b) || b):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def or_yes(b: Bool, -c: Bool, a: M.Yes(b), e: M.Yes(Bool.not(b) || c)) -> M.Yes(c):
  match b:
    case True{}:
      e
    case False{}:
      Empty.absurd(M.Yes(c), M.clash(a))

def imp_left(a: Bool, +b: Bool, -c: Bool, e: M.Yes(H.imp(a, b && c))) -> M.Yes(H.imp(a, b)):
  match a:
    case True{}:
      M.left(b, c, e)
    case False{}:
      {==}

def has_add(xs: +List<Nat>, +i: Nat, +j: Nat, e: M.Yes(B.has_nat(xs, j))) -> M.Yes(B.has_nat(List.append(&2, Nat, xs, [i]), j)):
  match xs:
    case Nil{}:
      Empty.absurd(M.Yes(B.has_nat([i], j)), M.clash(e))
    case Con{+x, +r}:
      or_else(Nat.is_eq(x, j), B.has_nat(r, j), M.Yes(Nat.is_eq(x, j) || B.has_nat(List.append(&2, Nat, r, [i]), j)), e,
        a => or_left(Nat.is_eq(x, j), B.has_nat(List.append(&2, Nat, r, [i]), j), a),
        b => or_right(Nat.is_eq(x, j), B.has_nat(List.append(&2, Nat, r, [i]), j), has_add(r, i, j, b)))

def has_end(xs: +List<Nat>, +i: Nat, +j: Nat, +e: M.Yes(Nat.is_eq(i, j))) -> M.Yes(B.has_nat(List.append(&2, Nat, xs, [i]), j)):
  match xs:
    case Nil{}:
      or_left(Nat.is_eq(i, j), False{}, e)
    case Con{+x, +r}:
      or_right(Nat.is_eq(x, j), B.has_nat(List.append(&2, Nat, r, [i]), j), has_end(r, i, j, e))

def has_wake(woke: Bool, +todo: +List<Nat>, +i: Nat, +j: Nat, e: M.Yes(B.has_nat(todo, j))) -> M.Yes(B.has_nat(M.wake(woke, i, todo), j)):
  match woke:
    case True{}:
      has_add(todo, i, j, e)
    case False{}:
      e

def woke_has(woke: Bool, +todo: +List<Nat>, +i: Nat, +j: Nat, +w: M.Yes(woke), +e: M.Yes(Nat.is_eq(i, j))) -> M.Yes(B.has_nat(M.wake(woke, i, todo), j)):
  match woke:
    case True{}:
      has_end(todo, i, j, e)
    case False{}:
      Empty.absurd(M.Yes(B.has_nat(todo, j)), M.clash(w))

# j is in xs or in ys.
def has_rev(xs: +List<Nat>, +ys: +List<Nat>, +j: Nat, +e: M.Yes(B.has_nat(xs, j) || B.has_nat(ys, j))) -> M.Yes(B.has_nat(List.reverse.go(&2, Nat, xs, ys), j)):
  match xs:
    case Nil{}:
      e
    case Con{+x, +r}:
      has_rev(r, x <> ys, j, or_turn(Nat.is_eq(x, j), B.has_nat(r, j), B.has_nat(ys, j), e))

def or_turn(a: Bool, b: Bool, -c: Bool, e: M.Yes((a || b) || c)) -> M.Yes(b || (a || c)):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      e

def has_swap_go(ts: +List<Nat>, +h: Nat, +acc: +List<Nat>, +j: Nat, +e: M.Yes((Nat.is_eq(h, j) || B.has_nat(ts, j)) || B.has_nat(acc, j))) ->
    M.Yes(B.has_nat(M.swap.go(ts, h, acc), j)):
  match ts:
    case Nil{}:
      or_else(Nat.is_eq(h, j), B.has_nat(acc, j), M.Yes(Nat.is_eq(h, j) || B.has_nat(List.reverse(&2, Nat, acc), j)), or_drop(Nat.is_eq(h, j), B.has_nat(acc, j), e),
        a => or_left(Nat.is_eq(h, j), B.has_nat(List.reverse(&2, Nat, acc), j), a),
        b => or_right(Nat.is_eq(h, j), B.has_nat(List.reverse(&2, Nat, acc), j), has_rev(acc, Nil{}, j, or_left(B.has_nat(acc, j), False{}, b))))
    case Con{+x, +r}:
      has_swap_go(r, x, h <> acc, j, or_turn(Nat.is_eq(h, j), Nat.is_eq(x, j) || B.has_nat(r, j), B.has_nat(acc, j), e))

def or_drop(a: Bool, -c: Bool, e: M.Yes((a || False{}) || c)) -> M.Yes(a || c):
  match a:
    case True{}:
      {==}
    case False{}:
      e

def has_swap(ts: +List<Nat>, +j: Nat, +e: M.Yes(B.has_nat(ts, j))) -> M.Yes(B.has_nat(M.swap(ts), j)):
  match ts:
    case Nil{}:
      e
    case Con{+h, +r}:
      has_swap_go(r, h, Nil{}, j, or_left(Nat.is_eq(h, j) || B.has_nat(r, j), False{}, e))

def get_other(cs: +List<B.Cell>, i: Nat, +d: B.Cell, j: Nat, +ne: {Nat.is_eq(i, j) == False{} : Bool}) ->
    {List.get(&2, B.Cell, List.set(&2, B.Cell, cs, i, d), j) == List.get(&2, B.Cell, cs, j) : Maybe<&2, B.Cell>}:
  match cs i j:
    case Nil{} i j:
      {==}
    case Con{+c, +r} 0n 0n:
      Empty.absurd({Some{d} == Some{c} : Maybe<&2, B.Cell>}, M.clash(Equal.sym(Bool, True{}, False{}, ne)))
    case Con{+c, +r} 0n 1n++j:
      {==}
    case Con{+c, +r} 1n++i 0n:
      {==}
    case Con{+c, +r} 1n++i 1n++j:
      get_other(r, i, d, j, ne)

# Setting the cell at i keeps what is seen at j if the new cell shows it too.
def set_eye(cs: +List<B.Cell>, i: Nat, +d: B.Cell, j: Nat, +y: Eye, +h: M.Yes(eye(y, List.get(&2, B.Cell, cs, j))),
  +n: M.Yes(H.imp(Nat.is_eq(i, j), eye(y, Some{d})))) -> M.Yes(eye(y, List.get(&2, B.Cell, List.set(&2, B.Cell, cs, i, d), j))):
  match cs i j:
    case Nil{} i j:
      h
    case Con{+c, +r} 0n 0n:
      n
    case Con{+c, +r} 0n 1n++j:
      h
    case Con{+c, +r} 1n++i 0n:
      h
    case Con{+c, +r} 1n++i 1n++j:
      set_eye(r, i, d, j, y, h, n)

# ---- One cell changes ----

def line_set(same: Bool, now: Bool, +cells: +List<B.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +i: Nat, +d: B.Cell, +woke: Bool, +j: Nat,
  +e: {Nat.is_eq(i, j) == same : Bool}, +h: M.Yes(lined(now, j, List.get(&2, B.Cell, cells, j), done, todo)),
  +n: M.Yes(H.imp(same, Bool.not(B.asleep(List.get(&2, B.Cell, cells, j))) || woke))) ->
    M.Yes(lined(now, j, List.get(&2, B.Cell, List.set(&2, B.Cell, cells, i, d), j), done, M.wake(woke, i, todo))):
  match same now:
    case False{} +now:
      +c = List.get(&2, B.Cell, cells, j)
      %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, List.set(&2, B.Cell, cells, i, d), j), c, get_other(cells, i, d, j, e)) :
        M.Yes(lined(now, j, _, done, M.wake(woke, i, todo)))
      +rest = {Bool.not(now) && (B.asleep(c) || B.has_nat(done, j)) : Bool}
      or_else(B.has_nat(todo, j), rest, M.Yes(lined(now, j, c, done, M.wake(woke, i, todo))), h,
        a => or_left(B.has_nat(M.wake(woke, i, todo), j), rest, has_wake(woke, todo, i, j, a)),
        b => or_right(B.has_nat(M.wake(woke, i, todo), j), rest, b))
    case True{} True{}:
      or_else(B.has_nat(todo, j), False{}, M.Yes(B.has_nat(M.wake(woke, i, todo), j) || False{}), h,
        a => or_left(B.has_nat(M.wake(woke, i, todo), j), False{}, has_wake(woke, todo, i, j, a)),
        b => H.no_yes(M.Yes(B.has_nat(M.wake(woke, i, todo), j) || False{}), b))
    case True{} False{}:
      +c = List.get(&2, B.Cell, cells, j)
      +c2 = List.get(&2, B.Cell, List.set(&2, B.Cell, cells, i, d), j)
      +new = B.has_nat(M.wake(woke, i, todo), j)
      +rest = {B.asleep(c2) || B.has_nat(done, j) : Bool}
      or_else(B.has_nat(todo, j), B.asleep(c) || B.has_nat(done, j), M.Yes(new || rest), h,
        a => or_left(new, rest, has_wake(woke, todo, i, j, a)),
        b => or_else(B.asleep(c), B.has_nat(done, j), M.Yes(new || rest), b,
          s => or_left(new, rest, woke_has(woke, todo, i, j, or_yes(B.asleep(c), woke, s, n), e)),
          r => or_right(new, rest, or_right(B.asleep(c2), B.has_nat(done, j), r))))

def imp_right(a: Bool, b: Bool, -c: Bool, e: M.Yes(H.imp(a, b && c))) -> M.Yes(H.imp(a, c)):
  match a:
    case True{}:
      M.right(b, c, e)
    case False{}:
      {==}

def broken(w: B.Work) -> Bool:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      lost || wrong

# What is kept: that something went wrong, or what is seen in one block.
type Mode is Data:
  Broken{}
  Place{now: Bool}

def seen(m: Mode, +y: Eye, +j: Nat, +w: B.Work) -> Bool:
  match m:
    case Broken{}:
      broken(w)
    case Place{now}:
      placed(now, y, j, w)

def put_placed(w: B.Work, +now: Bool, +y: Eye, +i: Nat, +d: B.Cell, +woke: Bool, +j: Nat, +h: M.Yes(placed(now, y, j, w)),
  +n: M.Yes(H.imp(Nat.is_eq(i, j), eye(y, Some{d}) && (Bool.not(B.asleep(List.get(&2, B.Cell, B.cells_of(w), j))) || woke)))) ->
    M.Yes(placed(now, y, j, B.put(i, d, woke, w))):
  match w:
    case B.Work{+cells, +done, +todo, sold, wrong, lost}:
      +c = List.get(&2, B.Cell, cells, j)
      +new = List.get(&2, B.Cell, List.set(&2, B.Cell, cells, i, d), j)
      +awake = {Bool.not(B.asleep(c)) || woke : Bool}
      M.joined(eye(y, new), lined(now, j, new, done, M.wake(woke, i, todo)),
        set_eye(cells, i, d, j, y, M.left(eye(y, c), lined(now, j, c, done, todo), h), imp_left(Nat.is_eq(i, j), eye(y, Some{d}), awake, n)),
        line_set(Nat.is_eq(i, j), now, cells, done, todo, i, d, woke, j, {==}, M.right(eye(y, c), lined(now, j, c, done, todo), h),
          imp_right(Nat.is_eq(i, j), eye(y, Some{d}), awake, n)))

# The cell at j is one that shows y.
def placed_eye(w: B.Work, +now: Bool, +y: Eye, +j: Nat, +h: M.Yes(placed(now, y, j, w))) -> M.Yes(eye(y, List.get(&2, B.Cell, B.cells_of(w), j))):
  match w:
    case B.Work{+cells, +done, +todo, sold, wrong, lost}:
      M.left(eye(y, List.get(&2, B.Cell, cells, j)), lined(now, j, List.get(&2, B.Cell, cells, j), done, todo), h)

def lose_placed(w: B.Work, +now: Bool, +y: Eye, +j: Nat, h: M.Yes(placed(now, y, j, w))) -> M.Yes(placed(now, y, j, B.lose(w))):
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      h

def ship_placed(it: M.Item, w: B.Work, +now: Bool, +y: Eye, +j: Nat, h: M.Yes(placed(now, y, j, w))) -> M.Yes(placed(now, y, j, B.ship(it, w))):
  match it w:
    case M.Coal{} B.Work{cells, done, todo, sold, wrong, lost}:
      h
    case M.Sand{} B.Work{cells, done, todo, sold, wrong, lost}:
      h
    case M.Silicon{} B.Work{cells, done, todo, sold, wrong, lost}:
      h

# A cell that shows nothing can be replaced.
def dull_placed(+w: B.Work, +now: Bool, +y: Eye, +i: Nat, +c: B.Cell, +d: B.Cell, +j: Nat, +h: M.Yes(placed(now, y, j, w)),
  +ec: {Some{c} == List.get(&2, B.Cell, B.cells_of(w), i) : Maybe<&2, B.Cell>}, +no: {eye(y, Some{c}) == False{} : Bool}) ->
    M.Yes(placed(now, y, j, B.put(i, d, False{}, w))):
  +want = {eye(y, Some{d}) && (Bool.not(B.asleep(List.get(&2, B.Cell, B.cells_of(w), j))) || False{}) : Bool}
  put_placed(w, now, y, i, d, False{}, j, h, H.imp_fn(Nat.is_eq(i, j), want, +e =>
    H.no_yes(M.Yes(want), (%no : M.Yes(_)
      %Equal.sym(Maybe<&2, B.Cell>, Some{c}, List.get(&2, B.Cell, B.cells_of(w), j),
        (%M.nat_sound(i, j, e) : {Some{c} == List.get(&2, B.Cell, B.cells_of(w), _) : Maybe<&2, B.Cell>}
        ec)) : M.Yes(eye(y, _))
      placed_eye(w, now, y, j, h)))))

def put_broken(w: B.Work, +i: Nat, +d: B.Cell, +woke: Bool, h: M.Yes(broken(w))) -> M.Yes(broken(B.put(i, d, woke, w))):
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      h

def lose_broken(w: B.Work) -> M.Yes(broken(B.lose(w))):
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def ship_broken(it: M.Item, w: B.Work, h: M.Yes(broken(w))) -> M.Yes(broken(B.ship(it, w))):
  match it w:
    case M.Coal{} B.Work{cells, done, todo, sold, wrong, lost}:
      or_right(lost, True{}, {==})
    case M.Sand{} B.Work{cells, done, todo, sold, wrong, lost}:
      or_right(lost, True{}, {==})
    case M.Silicon{} B.Work{cells, done, todo, sold, wrong, lost}:
      h

def stored_broken(got: Maybe<&2, B.Cell>, +woke: Bool, me: Maybe<&2, Nat>, +w: B.Work, +h: M.Yes(broken(w))) -> M.Yes(broken(B.stored(got, woke, me, w))):
  match got me:
    case None{} me:
      lose_broken(w)
    case Some{+d} None{}:
      lose_broken(w)
    case Some{+d} Some{+i}:
      put_broken(w, i, d, woke, h)

def lose_seen(+w: B.Work, now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> M.Yes(seen(now, y, j, B.lose(w))):
  match now:
    case Broken{}:
      lose_broken(w)
    case Place{+now}:
      lose_placed(w, now, y, j, h)

def ship_seen(+it: M.Item, +w: B.Work, now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> M.Yes(seen(now, y, j, B.ship(it, w))):
  match now:
    case Broken{}:
      ship_broken(it, w, h)
    case Place{+now}:
      ship_placed(it, w, now, y, j, h)

def dull_seen(+w: B.Work, now: Mode, +y: Eye, +i: Nat, +c: B.Cell, +d: B.Cell, +j: Nat, +h: M.Yes(seen(now, y, j, w)),
  +ec: {Some{c} == List.get(&2, B.Cell, B.cells_of(w), i) : Maybe<&2, B.Cell>}, +no: {eye(y, Some{c}) == False{} : Bool}) ->
    M.Yes(seen(now, y, j, B.put(i, d, False{}, w))):
  match now:
    case Broken{}:
      put_broken(w, i, d, False{}, h)
    case Place{+now}:
      dull_placed(w, now, y, i, c, d, j, h, ec, no)

# ---- A block takes an item ----

def Looks(got: Maybe<&2, B.Cell>, +y: Eye) -> Data:
  match got:
    case None{}:
      Unit
    case Some{+d}:
      M.Yes(eye(y, Some{d}))

def pushed_eye(load: M.Load, +it: M.Item, +at: U32, +low: U32, +nap: Nat, y: Eye, +h: M.Yes(belt_eye(y, load, low, nap))) -> Looks(B.belted(M.push(load, it, at), low), y):
  match load y:
    case M.Empty{} Turn{}:
      h
    case M.Empty{} Room{}:
      {==}
    case M.Empty{} Lead{+k, +speed}:
      H.no_yes(Looks(B.belted(M.push(M.Empty{}, it, at), low), Lead{k, speed}), M.right(Nat.is_eq(nap, 0n), False{}, h))
    case M.One{+a, +p} Turn{}:
      h
    case M.One{+a, +p} Room{}:
      {==}
    case M.One{+a, +p} Lead{+k, +speed}:
      M.right(Nat.is_eq(nap, 0n), H.raw(a) && soon(k, speed, p), h)
    case M.Two{+a, +p, +b, +q} Turn{}:
      h
    case M.Two{+a, +p, +b, +q} Room{}:
      {==}
    case M.Two{+a, +p, +b, +q} Lead{+k, +speed}:
      M.right(Nat.is_eq(nap, 0n), H.raw(a) && soon(k, speed, p), h)
    case M.Three{+a, +p, +b, +q, +c, +r} +y:
      Unit{}

def belt_in_eye(free: Bool, +load: M.Load, +it: M.Item, +at: U32, +low: U32, +nap: Nat, +y: Eye, +h: M.Yes(belt_eye(y, load, low, nap))) -> Looks(B.belt_in(free, load, it, at, low), y):
  match free:
    case False{}:
      Unit{}
    case True{}:
      pushed_eye(load, it, at, low, nap, y, h)

def belt_take_eye(e: M.Exit, +armored: Bool, +belt: Bool, +load: M.Load, +it: M.Item, +low: U32, +nap: Nat, +y: Eye, +h: M.Yes(belt_eye(y, load, low, nap))) ->
    Looks(B.belt_take(e, armored, belt, load, it, low), y):
  match e:
    case M.Into{k, +side}:
      belt_in_eye(M.open(low, side) && (Bool.not(armored) || (belt || Bool.not(side))), load, it, M.entry(side), low, nap, y, h)
    case M.Wall{}:
      Unit{}
    case M.Sink{}:
      Unit{}

def guard_eye(ok: Bool, it: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +tk: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +y: Eye,
  +h: M.Yes(stock_eye(y, turn))) -> Looks(B.guard(ok, B.stock_add(it, sand, coal, silicon, tk, turn, buffer, count, had)), y):
  match ok it:
    case False{} +it:
      Unit{}
    case True{} M.Coal{}:
      h
    case True{} M.Sand{}:
      h
    case True{} M.Silicon{}:
      h
