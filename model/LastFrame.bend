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

# j is in xs or in ys.
def has_rev(xs: +List<Nat>, +ys: +List<Nat>, +j: Nat, +e: M.Yes(B.has_nat(xs, j) || B.has_nat(ys, j))) -> M.Yes(B.has_nat(List.reverse.go(&2, Nat, xs, ys), j)):
  match xs:
    case Nil{}:
      e
    case Con{+x, +r}:
      has_rev(r, x <> ys, j, or_turn(Nat.is_eq(x, j), B.has_nat(r, j), B.has_nat(ys, j), e))

def or_drop(a: Bool, -c: Bool, e: M.Yes((a || False{}) || c)) -> M.Yes(a || c):
  match a:
    case True{}:
      {==}
    case False{}:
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

def take_eye(cell: Maybe<&2, B.Cell>, part: Maybe<&2, B.Part>, +dir: Game.Rot, +f: B.From, +it: M.Item, +tock: Bool, +y: Eye, +h: M.Yes(eye(y, cell))) ->
    Looks(B.take(part, cell, dir, f, it, tock), y):
  match cell:
    case None{}:
      H.no_yes(Looks(B.take(part, None{}, dir, f, it, tock), y), h)
    case Some{B.Belt{+z0, +z1, +z2}}:
      match part:
        case None{}:
          Unit{}
        case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
          belt_take_eye(M.meet(0n, dir, q2), q1, B.belt_of(f), z0, it, z1, z2, y, h)
        case Some{B.Oven{+q0, +q1, +q2, +q3}}:
          Unit{}
        case Some{B.Hub{+q0}}:
          Unit{}
        case Some{B.Cross{+q0}}:
          Unit{}
        case Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
          Unit{}
        case Some{B.Gate{+q0, +q1, +q2}}:
          Unit{}
        case Some{B.Lifter{+q0, +q1, +q2}}:
          Unit{}
        case Some{B.Stack{+q0, +q1, +q2}}:
          Unit{}
        case Some{B.Sink{}}:
          Unit{}
        case Some{B.Fixed{}}:
          Unit{}
    case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(Looks(B.take(part, Some{B.Smelt{z0, z1, z2, z3, z4}}, dir, f, it, tock), y), h)
    case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
      H.no_yes(Looks(B.take(part, Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}, dir, f, it, tock), y), h)
    case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(Looks(B.take(part, Some{B.Lanes{z0, z1, z2, z3, z4}}, dir, f, it, tock), y), h)
    case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
      match part:
        case None{}:
          Unit{}
        case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
          Unit{}
        case Some{B.Oven{+q0, +q1, +q2, +q3}}:
          Unit{}
        case Some{B.Hub{+q0}}:
          Unit{}
        case Some{B.Cross{+q0}}:
          Unit{}
        case Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
          guard_eye(Nat.is_lt(Nat.add(z0, Nat.add(z1, z2)), 10n) && (B.link_of(f) || B.not_ahead(q2, dir)), it, z0, z1, z2, z3, z4, z5, z6, z7, y, h)
        case Some{B.Gate{+q0, +q1, +q2}}:
          Unit{}
        case Some{B.Lifter{+q0, +q1, +q2}}:
          Unit{}
        case Some{B.Stack{+q0, +q1, +q2}}:
          Unit{}
        case Some{B.Sink{}}:
          Unit{}
        case Some{B.Fixed{}}:
          Unit{}
    case Some{B.Flips{+z0, +z1, +z2, +z3}}:
      H.no_yes(Looks(B.take(part, Some{B.Flips{z0, z1, z2, z3}}, dir, f, it, tock), y), h)
    case Some{B.Lift{+z0, +z1, +z2}}:
      H.no_yes(Looks(B.take(part, Some{B.Lift{z0, z1, z2}}, dir, f, it, tock), y), h)
    case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
      H.no_yes(Looks(B.take(part, Some{B.Tray{z0, z1, z2, z3, z4, z5}}, dir, f, it, tock), y), h)
    case Some{B.Still{}}:
      H.no_yes(Looks(B.take(part, Some{B.Still{}}, dir, f, it, tock), y), h)

def at_other(+cell: Maybe<&2, B.Cell>, +cells: +List<B.Cell>, +i: Nat, +j: Nat, +ec: {cell == List.get(&2, B.Cell, cells, i) : Maybe<&2, B.Cell>}, +e: M.Yes(Nat.is_eq(i, j))) ->
    {cell == List.get(&2, B.Cell, cells, j) : Maybe<&2, B.Cell>}:
  %M.nat_sound(i, j, e) : {cell == List.get(&2, B.Cell, cells, _) : Maybe<&2, B.Cell>}
  ec

def got_placed(got: Maybe<&2, B.Cell>, +w: B.Work, +i: Nat, +cell: Maybe<&2, B.Cell>, +now: Bool, +y: Eye, +j: Nat, +h: M.Yes(placed(now, y, j, w)),
  +ec: {cell == List.get(&2, B.Cell, B.cells_of(w), i) : Maybe<&2, B.Cell>}, g: M.Yes(Nat.is_eq(i, j)) -> Looks(got, y)) ->
    M.Yes(placed(now, y, j, B.stored(got, B.asleep(cell), Some{i}, w))):
  match got:
    case None{}:
      lose_placed(w, now, y, j, h)
    case Some{+d}:
      +awake = {Bool.not(B.asleep(List.get(&2, B.Cell, B.cells_of(w), j))) || B.asleep(cell) : Bool}
      put_placed(w, now, y, i, d, B.asleep(cell), j, h, H.imp_fn(Nat.is_eq(i, j), eye(y, Some{d}) && awake, +e =>
        M.joined(eye(y, Some{d}), awake, g(e),
          (%at_other(cell, B.cells_of(w), i, j, ec, e) : M.Yes(Bool.not(B.asleep(_)) || B.asleep(cell))
          not_or(B.asleep(cell))))))

def nowhere_placed(got: Maybe<&2, B.Cell>, +woke: Bool, +w: B.Work, +now: Bool, +y: Eye, +j: Nat, +h: M.Yes(placed(now, y, j, w))) ->
    M.Yes(placed(now, y, j, B.stored(got, woke, None{}, w))):
  match got:
    case None{}:
      lose_placed(w, now, y, j, h)
    case Some{+d}:
      lose_placed(w, now, y, j, h)

def final_placed(me: Maybe<&2, Nat>, +w: B.Work, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +tock: Bool,
  +now: Bool, +y: Eye, +j: Nat, +h: M.Yes(placed(now, y, j, w)), +ec: {cell == B.cell_at(B.cells_of(w), me) : Maybe<&2, B.Cell>}) ->
    M.Yes(placed(now, y, j, B.stored(B.take(part, cell, dir, f, it, tock), B.asleep(cell), me, w))):
  match me:
    case None{}:
      nowhere_placed(B.take(part, cell, dir, f, it, tock), B.asleep(cell), w, now, y, j, h)
    case Some{+i}:
      got_placed(B.take(part, cell, dir, f, it, tock), w, i, cell, now, y, j, h, ec, +e =>
        take_eye(cell, part, dir, f, it, tock, y,
          (%Equal.sym(Maybe<&2, B.Cell>, cell, List.get(&2, B.Cell, B.cells_of(w), j),
            (%M.nat_sound(i, j, e) : {cell == List.get(&2, B.Cell, B.cells_of(w), _) : Maybe<&2, B.Cell>}
            ec)) : M.Yes(eye(y, _))
          placed_eye(w, now, y, j, h))))

def final_seen(+me: Maybe<&2, Nat>, +w: B.Work, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +tock: Bool,
  now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)), +ec: {cell == B.cell_at(B.cells_of(w), me) : Maybe<&2, B.Cell>}) ->
    M.Yes(seen(now, y, j, B.stored(B.take(part, cell, dir, f, it, tock), B.asleep(cell), me, w))):
  match now:
    case Broken{}:
      stored_broken(B.take(part, cell, dir, f, it, tock), B.asleep(cell), me, w, h)
    case Place{+now}:
      final_placed(me, w, part, cell, dir, f, it, tock, now, y, j, h, ec)

def flips_dull(f: B.Sides, +y: Eye) -> {eye(y, Some{H.flips_cell(f)}) == False{} : Bool}:
  match f:
    case B.Sides{e, n, w, s}:
      {==}

def flip_seen(me: Maybe<&2, Nat>, p: B.Pick, +f: B.Sides, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)),
  +ec: {Some{H.flips_cell(f)} == B.cell_at(B.cells_of(w), me) : Maybe<&2, B.Cell>}) -> M.Yes(seen(now, y, j, B.flip(me, p, f, w))):
  match me p:
    case me B.Stay{}:
      h
    case me B.Go{turn, None{}}:
      h
    case None{} B.Go{turn, Some{+d}}:
      lose_seen(w, now, y, j, h)
    case Some{+i} B.Go{turn, Some{+d}}:
      dull_seen(w, now, y, i, H.flips_cell(f), B.toggle(f, d), j, h, ec, flips_dull(f, y))

# ---- Handing over ----

def hand_seen(fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item,
  +w: B.Work, +q: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(q, y, j, w)), +ec: {cell == B.cell_at(B.cells_of(w), me) : Maybe<&2, B.Cell>}) ->
    M.Yes(seen(q, y, j, B.hand(fuel, parts, t, me, part, cell, dir, f, it, w))):
  match fuel:
    case 0n:
      lose_seen(w, q, y, j, h)
    case 1n++p:
      match part:
        case Some{B.Gate{+kind, +set, +near}}:
          match cell:
            case Some{B.Flips{+e, +n, +w2, +s}}:
              +g = B.onward(me, kind, f)
              +pick = B.plan(kind, B.straight(kind, set, it), dir,
                B.accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)),
                  B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, g, it),
                B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))),
                  B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), g, it),
                B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))),
                  B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), g, it),
                B.Sides{e, n, w2, s})
              +v = B.flip(me, pick, B.Sides{e, n, w2, s}, w)
              hand_seen(p, parts, t, B.target(near, pick), B.part_at(parts, B.target(near, pick)),
                B.cell_at(B.cells_of(v), B.target(near, pick)), B.heading(pick, dir), g, it, v, q, y, j,
                flip_seen(me, pick, B.Sides{e, n, w2, s}, w, q, y, j, h, ec), {==})
            case None{}:
              lose_seen(w, q, y, j, h)
            case Some{B.Belt{+z0, +z1, +z2}}:
              lose_seen(w, q, y, j, h)
            case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
              lose_seen(w, q, y, j, h)
            case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
              lose_seen(w, q, y, j, h)
            case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
              lose_seen(w, q, y, j, h)
            case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
              lose_seen(w, q, y, j, h)
            case Some{B.Lift{+z0, +z1, +z2}}:
              lose_seen(w, q, y, j, h)
            case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
              lose_seen(w, q, y, j, h)
            case Some{B.Still{}}:
              lose_seen(w, q, y, j, h)
        case Some{B.Sink{}}:
          ship_seen(it, w, q, y, j, h)
        case None{}:
          final_seen(me, w, None{}, cell, dir, f, it, B.tock_of(t), q, y, j, h, ec)
        case Some{B.Track{+z0, +z1, +z2, +z3, +z4}}:
          final_seen(me, w, Some{B.Track{z0, z1, z2, z3, z4}}, cell, dir, f, it, B.tock_of(t), q, y, j, h, ec)
        case Some{B.Oven{+z0, +z1, +z2, +z3}}:
          final_seen(me, w, Some{B.Oven{z0, z1, z2, z3}}, cell, dir, f, it, B.tock_of(t), q, y, j, h, ec)
        case Some{B.Hub{+z0}}:
          final_seen(me, w, Some{B.Hub{z0}}, cell, dir, f, it, B.tock_of(t), q, y, j, h, ec)
        case Some{B.Cross{+z0}}:
          final_seen(me, w, Some{B.Cross{z0}}, cell, dir, f, it, B.tock_of(t), q, y, j, h, ec)
        case Some{B.Span{+z0, +z1, +z2, +z3, +z4}}:
          final_seen(me, w, Some{B.Span{z0, z1, z2, z3, z4}}, cell, dir, f, it, B.tock_of(t), q, y, j, h, ec)
        case Some{B.Lifter{+z0, +z1, +z2}}:
          final_seen(me, w, Some{B.Lifter{z0, z1, z2}}, cell, dir, f, it, B.tock_of(t), q, y, j, h, ec)
        case Some{B.Stack{+z0, +z1, +z2}}:
          final_seen(me, w, Some{B.Stack{z0, z1, z2}}, cell, dir, f, it, B.tock_of(t), q, y, j, h, ec)
        case Some{B.Fixed{}}:
          final_seen(me, w, Some{B.Fixed{}}, cell, dir, f, it, B.tock_of(t), q, y, j, h, ec)

def Maybe_seen(got: Maybe<&2, B.Work>, +now: Mode, +y: Eye, +j: Nat) -> Data:
  match got:
    case None{}:
      Unit
    case Some{+v}:
      M.Yes(seen(now, y, j, v))

def Moved_seen(r: B.Moved, +now: Mode, +y: Eye, +j: Nat) -> Data:
  match r:
    case B.Moved{c, +v}:
      M.Yes(seen(now, y, j, v))

def Sent_seen(got: Maybe<&2, B.Sent>, +now: Mode, +y: Eye, +j: Nat) -> Data:
  match got:
    case None{}:
      Unit
    case Some{B.Sent{turn, item, +v}}:
      M.Yes(seen(now, y, j, v))

def Passed_seen(r: B.Passed, +now: Mode, +y: Eye, +j: Nat) -> Data:
  match r:
    case B.Passed{rest, +v}:
      M.Yes(seen(now, y, j, v))

def sent_seen(ok: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +it: M.Item, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Maybe_seen(B.sent(ok, parts, t, to, dir, f, it, w), now, y, j):
  match ok:
    case True{}:
      hand_seen(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, it, w, now, y, j, h, {==})
    case False{}:
      Unit{}

def give_seen(+parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +it: M.Item, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Maybe_seen(B.give(parts, t, to, dir, f, it, w), now, y, j):
  sent_seen(B.accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, it), parts, t, to, dir, f, it, w, now, y, j, h)

def emit_seen(got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +f: B.From, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) ->
    Sent_seen(B.emit(got, parts, t, f, w), now, y, j):
  match got:
    case None{}:
      Unit{}
    case Some{B.Found{+k, +to, +dir, +item}}:
      hand_seen(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, f, item, w, now, y, j, h, {==})

def unload_seen(+parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +turn: Nat, +o: B.Offer, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) ->
    Sent_seen(B.unload(parts, t, me, near, turn, o, w), now, y, j):
  emit_seen(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), o), parts, t, B.plain(me), w, now, y, j, h)

# ---- Belts ----

def exits_seen(end: Bool, +parts: +List<B.Part>, +t: B.Tick, ln: B.Lane, +it: M.Item, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) ->
    Maybe_seen(B.exits(end, parts, t, ln, it, w), now, y, j):
  match end:
    case True{}:
      match ln:
        case B.Lane{+me, +front, +rot}:
          give_seen(parts, t, front, rot, B.From{me, True{}, False{}, False{}, False{}, False{}}, it, w, now, y, j, h)
    case False{}:
      Unit{}

def one_seen(gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)), g: Maybe_seen(gone, now, y, j)) ->
    Moved_seen(B.one.go(gone, a, p, w), now, y, j):
  match gone:
    case Some{+v}:
      g
    case None{}:
      h

def move1_seen(+a: M.Item, +p: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) ->
    Moved_seen(B.move1(a, p, parts, t, ln, w), now, y, j):
  one_seen(B.leave(p, parts, t, ln, a, w), a, p, w, now, y, j, h, exits_seen(U32.is_le(M.one(), p), parts, t, ln, a, w, now, y, j, h))

def two_seen(gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)), +g: Maybe_seen(gone, now, y, j)) -> Moved_seen(B.two.go(gone, a, p, b, q, speed, lim, parts, t, ln, w), now, y, j):
  match gone:
    case Some{+v}:
      move1_seen(b, M.lead(q, speed, lim), parts, t, ln, v, now, y, j, g)
    case None{}:
      h

def move2_seen(+a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.move2(a, p, b, q, speed, lim, parts, t, ln, w), now, y, j):
  two_seen(B.leave(p, parts, t, ln, a, w), a, p, b, q, speed, lim, parts, t, ln, w, now, y, j, h, exits_seen(U32.is_le(M.one(), p), parts, t, ln, a, w, now, y, j, h))

def three_seen(gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)), +g: Maybe_seen(gone, now, y, j)) -> Moved_seen(B.three.go(gone, a, p, b, q, c, r, speed, lim, parts, t, ln, w), now, y, j):
  match gone:
    case Some{+v}:
      move2_seen(b, M.lead(q, speed, lim), c, r, speed, lim, parts, t, ln, v, now, y, j, g)
    case None{}:
      h

def roll_seen(load: M.Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) ->
    Moved_seen(B.roll(load, nap, speed, lim, parts, t, ln, w), now, y, j):
  match load:
    case M.Empty{}:
      h
    case M.One{+a, +p}:
      move1_seen(a, M.lead(p, speed, lim), parts, t, ln, w, now, y, j, h)
    case M.Two{+a, +p, +b, +q}:
      move2_seen(a, M.lead(p, speed, lim), b, q, speed, lim, parts, t, ln, w, now, y, j, h)
    case M.Three{+a, +p, +b, +q, +c, +r}:
      +p2 = M.lead(p, speed, lim)
      three_seen(B.leave(p2, parts, t, ln, a, w), a, p2, b, q, c, r, speed, lim, parts, t, ln, w, now, y, j, h, exits_seen(U32.is_le(M.one(), p2), parts, t, ln, a, w, now, y, j, h))

# ---- Smelters ----

def crafted_seen(out: Maybe<&2, B.Sent>, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)),
  g: Sent_seen(out, now, y, j)) -> Moved_seen(B.crafted(out, coal, sand, made, progress, turn, w), now, y, j):
  match out:
    case Some{B.Sent{k, item, +v}}:
      g
    case None{}:
      h

def heat_seen(unfinished: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +full: U32, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.heat(unfinished, coal, sand, made, progress, full, turn, parts, t, me, near, w), now, y, j):
  match unfinished:
    case True{}:
      h
    case False{}:
      crafted_seen(B.unload(parts, t, me, near, turn, B.silicon_only(), w), coal, sand, made, M.within((progress - full : U32)), turn, w, now, y, j, h,
        unload_seen(parts, t, me, near, turn, B.silicon_only(), w, now, y, j, h))

def cook_seen(ready: Bool, coal: Nat, sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +gain: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.cook(ready, coal, sand, made, progress, turn, gain, full, parts, t, me, near, w), now, y, j):
  match ready coal sand:
    case True{} 0n s:
      h
    case True{} 1n+c 0n:
      h
    case True{} 1n+c 1n:
      h
    case True{} 1n++c 2n++s:
      +p = M.rounded((progress + gain : U32))
      heat_seen(U32.is_lt(p, full), c, s, made, p, full, turn, parts, t, me, near, w, now, y, j, h)
    case False{} c s:
      h

def dumped_seen(out: Maybe<&2, B.Sent>, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)),
  g: Sent_seen(out, now, y, j)) -> Moved_seen(B.dumped(out, coal, sand, made, progress, turn, w), now, y, j):
  match out:
    case Some{B.Sent{k, item, +v}}:
      g
    case None{}:
      h

def dump_seen(fire: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, r: B.Moved, +now: Mode, +y: Eye, +j: Nat, +h: Moved_seen(r, now, y, j)) ->
    Moved_seen(B.dump(fire, parts, t, me, near, r), now, y, j):
  match fire:
    case False{}:
      h
    case True{}:
      match r:
        case B.Moved{B.Smelt{+coal, +sand, 1n++made, +progress, +turn}, +w}:
          dumped_seen(B.unload(parts, t, me, near, turn, B.silicon_only(), w), coal, sand, made, progress, turn, w, now, y, j, h,
            unload_seen(parts, t, me, near, turn, B.silicon_only(), w, now, y, j, h))
        case B.Moved{B.Smelt{coal, sand, 0n, progress, turn}, w}:
          h
        case B.Moved{B.Belt{z0, z1, z2}, w}:
          h
        case B.Moved{B.Held{z0, z1, z2, z3, z4, z5, z6}, w}:
          h
        case B.Moved{B.Lanes{z0, z1, z2, z3, z4}, w}:
          h
        case B.Moved{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}, w}:
          h
        case B.Moved{B.Flips{z0, z1, z2, z3}, w}:
          h
        case B.Moved{B.Lift{z0, z1, z2}, w}:
          h
        case B.Moved{B.Tray{z0, z1, z2, z3, z4, z5}, w}:
          h
        case B.Moved{B.Still{}, w}:
          h

# ---- Routers, junctions, bridges ----

def hub_send_seen(go: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +k: Nat, +to: Nat,
  +dir: Game.Rot, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) ->
    Moved_seen(B.hub_send(go, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w), now, y, j):
  match go:
    case True{}:
      hand_seen(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(me), item, w, now, y, j, h, {==})
    case False{}:
      h

def hub_go_seen(got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.hub_go(got, parts, t, me, item, from, gate, age, sand, coal, silicon, w), now, y, j):
  match got:
    case None{}:
      h
    case Some{B.Found{+k, +to, +dir, it}}:
      hub_send_seen(Nat.is_le(8n, age) || Bool.not(B.slow(List.get(&2, B.Part, parts, to))), parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w, now, y, j, h)

def hub_seen(held: Maybe<&2, M.Item>, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.hub(held, from, gate, age, sand, coal, silicon, parts, t, me, near, w), now, y, j):
  match held:
    case None{}:
      h
    case Some{+i}:
      hub_go_seen(B.scan(near, B.cycle(i, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(i, B.skip_if(gate, from))),
        parts, t, me, i, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, w, now, y, j, h)

def ripe_seen(ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) ->
    Maybe_seen(B.ripe_give(ripe, parts, t, to, dir, f, item, w), now, y, j):
  match ripe:
    case True{}:
      give_seen(parts, t, to, dir, f, item, w, now, y, j, h)
    case False{}:
      Unit{}

def lane_go_seen(got: Maybe<&2, B.Work>, +item: M.Item, +age: Nat, +rest: +List<B.Parcel>, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)), g: Maybe_seen(got, now, y, j)) ->
    Passed_seen(B.lane_go(got, item, age, rest, w), now, y, j):
  match got:
    case Some{+v}:
      g
    case None{}:
      h

def lane_seen(l: +List<B.Parcel>, +wait: Nat, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) ->
    Passed_seen(B.lane(l, wait, parts, t, to, dir, f, w), now, y, j):
  match l:
    case Nil{}:
      h
    case Con{B.Parcel{+item, +age}, +rest}:
      lane_go_seen(B.ripe_give(Nat.is_le(wait, age), parts, t, to, dir, f, item, w), item, age, rest, w, now, y, j, h, ripe_seen(Nat.is_le(wait, age), parts, t, to, dir, f, item, w, now, y, j, h))

def cross_s_seen(ps: B.Passed, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +t: B.Tick, +now: Mode, +y: Eye, +j: Nat, h: Passed_seen(ps, now, y, j)) ->
    Moved_seen(B.cross_s(ps, e, n, w, t), now, y, j):
  match ps:
    case B.Passed{s, +v}:
      h

def cross_w_seen(ps: B.Passed, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +now: Mode, +y: Eye, +j: Nat, +h: Passed_seen(ps, now, y, j)) ->
    Moved_seen(B.cross_w(ps, e, n, s, parts, t, me, near), now, y, j):
  match ps:
    case B.Passed{+w, +v}:
      cross_s_seen(B.lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), v), e, n, w, t, now, y, j,
        lane_seen(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), v, now, y, j, h))

def cross_n_seen(ps: B.Passed, +e: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +now: Mode, +y: Eye, +j: Nat, +h: Passed_seen(ps, now, y, j)) ->
    Moved_seen(B.cross_n(ps, e, w, s, parts, t, me, near), now, y, j):
  match ps:
    case B.Passed{+n, +v}:
      cross_w_seen(B.lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), v), e, n, s, parts, t, me, near, now, y, j,
        lane_seen(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), v, now, y, j, h))

def cross_e_seen(ps: B.Passed, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +now: Mode, +y: Eye, +j: Nat, +h: Passed_seen(ps, now, y, j)) ->
    Moved_seen(B.cross_e(ps, n, w, s, parts, t, me, near), now, y, j):
  match ps:
    case B.Passed{+e, +v}:
      cross_n_seen(B.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), v), e, w, s, parts, t, me, near, now, y, j,
        lane_seen(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), v, now, y, j, h))

def cross_seen(+e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +v: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, v))) ->
    Moved_seen(B.cross(e, n, w, s, parts, t, me, near, v), now, y, j):
  cross_e_seen(B.lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v), n, w, s, parts, t, me, near, now, y, j,
    lane_seen(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v, now, y, j, h))

def bridge_out_seen(beat: Bool, +l: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) ->
    Passed_seen(B.bridge_out(beat, l, parts, t, me, to, dir, w), now, y, j):
  match beat:
    case True{}:
      lane_seen(l, 74n, parts, t, Some{to}, dir, B.linked(me), w, now, y, j, h)
    case False{}:
      h

def bridge_done_seen(ps: B.Passed, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +now: Mode, +y: Eye, +j: Nat, h: Passed_seen(ps, now, y, j)) ->
    Moved_seen(B.bridge_done(ps, sand, coal, silicon, take, turn), now, y, j):
  match ps:
    case B.Passed{rest, +v}:
      h

def bridge_seen(tk: B.Taken, +buffer: +List<B.Parcel>, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) ->
    Moved_seen(B.bridge(tk, buffer, turn, parts, t, me, to, dir, w), now, y, j):
  match tk:
    case B.Taken{+item, +sand, +coal, +silicon, +take}:
      bridge_done_seen(B.bridge_out(B.beat_of(t), B.pushed(item, buffer), parts, t, me, to, dir, w), sand, coal, silicon, take, turn, now, y, j,
        bridge_out_seen(B.beat_of(t), B.pushed(item, buffer), parts, t, me, to, dir, w, now, y, j, h))

def phase_back_seen(got: Maybe<&2, B.Work>, +i: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +count: Nat, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)),
  g: Maybe_seen(got, now, y, j)) -> Moved_seen(B.phase_back(got, i, sand, coal, silicon, take, turn, count, w), now, y, j):
  match got:
    case Some{+v}:
      g
    case None{}:
      h

def phase_sent_seen(tk: B.Taken, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) ->
    Moved_seen(B.phase_sent(tk, count, turn, parts, t, me, to, dir, w), now, y, j):
  match tk:
    case B.Taken{item, +sand, +coal, +silicon, +take}:
      match item:
        case None{}:
          h
        case Some{+i}:
          phase_back_seen(B.give(parts, t, Some{to}, dir, B.linked(me), i, w), i, sand, coal, silicon, take, turn, count, w, now, y, j, h,
            give_seen(parts, t, Some{to}, dir, B.linked(me), i, w, now, y, j, h))

def phase_go_seen(go: Bool, +count: Nat, +take: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.phase_go(go, count, take, sand, coal, silicon, turn, parts, t, me, to, dir, w), now, y, j):
  match go:
    case False{}:
      h
    case True{}:
      phase_sent_seen(B.take3(take, sand, coal, silicon), Nat.sub(count, 2n), turn, parts, t, me, to, dir, w, now, y, j, h)

def out_go_seen(s: Maybe<&2, B.Sent>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)),
  g: Sent_seen(s, now, y, j)) -> Moved_seen(B.out_go(s, sand, coal, silicon, take, turn, buffer, count, w), now, y, j):
  match s:
    case None{}:
      h
    case Some{B.Sent{k, item, +v}}:
      g

def span_seen(to: Maybe<&2, B.Way>, phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool,
  +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) ->
    Moved_seen(B.span(to, phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w), now, y, j):
  match to:
    case None{}:
      +o = {B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}} : B.Offer}
      out_go_seen(B.unload(parts, t, me, near, turn, o, w), sand, coal, silicon, take, turn, buffer, count, w, now, y, j, h, unload_seen(parts, t, me, near, turn, o, w, now, y, j, h))
    case Some{B.Way{+k, +d}}:
      match phase:
        case False{}:
          bridge_seen(B.room_take(Nat.is_lt(B.qlen(buffer), 14n), take, sand, coal, silicon), B.older(buffer, 74n), turn, parts, t, me, k, d, w, now, y, j, h)
        case True{}:
          +n = {Nat.add(count, M.ones(B.warm_of(t) && (powered && had))) : Nat}
          phase_go_seen(Nat.is_le(2n, n), n, take, sand, coal, silicon, turn, parts, t, me, k, d, w, now, y, j, h)

# ---- Unloaders ----

# What an unloader takes from is no belt and no bridge.
def less_seen(cell: Maybe<&2, B.Cell>, +item: M.Item, +v: B.Work, +from: Nat, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, v)),
  +ec: {cell == List.get(&2, B.Cell, B.cells_of(v), from) : Maybe<&2, B.Cell>}) -> M.Yes(seen(now, y, j, B.stored(B.less_one(cell, item), False{}, Some{from}, v))):
  match cell:
    case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
      match item:
        case M.Coal{}:
          dull_seen(v, now, y, from, B.Smelt{z0, z1, z2, z3, z4}, B.Smelt{Nat.sub(z0, 1n), z1, z2, z3, z4}, j, h, ec, {==})
        case M.Sand{}:
          dull_seen(v, now, y, from, B.Smelt{z0, z1, z2, z3, z4}, B.Smelt{z0, Nat.sub(z1, 1n), z2, z3, z4}, j, h, ec, {==})
        case M.Silicon{}:
          dull_seen(v, now, y, from, B.Smelt{z0, z1, z2, z3, z4}, B.Smelt{z0, z1, Nat.sub(z2, 1n), z3, z4}, j, h, ec, {==})
    case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
      dull_seen(v, now, y, from, B.Tray{z0, z1, z2, z3, z4, z5}, B.Tray{z0, Nat.sub(z1, 1n), Nat.is_lt(1n, z1), z3, z4, z5}, j, h, ec, {==})
    case None{}:
      lose_seen(v, now, y, j, h)
    case Some{B.Belt{z0, z1, z2}}:
      lose_seen(v, now, y, j, h)
    case Some{B.Held{z0, z1, z2, z3, z4, z5, z6}}:
      lose_seen(v, now, y, j, h)
    case Some{B.Lanes{z0, z1, z2, z3, z4}}:
      lose_seen(v, now, y, j, h)
    case Some{B.Stock{z0, z1, z2, z3, z4, z5, z6, z7}}:
      lose_seen(v, now, y, j, h)
    case Some{B.Flips{z0, z1, z2, z3}}:
      lose_seen(v, now, y, j, h)
    case Some{B.Lift{z0, z1, z2}}:
      lose_seen(v, now, y, j, h)
    case Some{B.Still{}}:
      lose_seen(v, now, y, j, h)

def lifted_seen(got: Maybe<&2, B.Work>, +from: Nat, +to: Nat, +item: M.Item, +sorted: +List<B.Stat>, +at: U32, +full: U32, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)),
  +g: Maybe_seen(got, now, y, j)) -> Moved_seen(B.lifted(got, from, to, item, sorted, at, full, w), now, y, j):
  match got:
    case None{}:
      lose_seen(w, now, y, j, h)
    case Some{+v}:
      less_seen(List.get(&2, B.Cell, B.cells_of(v), from), item, v, from, now, y, j, g, {==})

def moving_seen(yes: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: M.Item, +sorted: +List<B.Stat>, +at: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.moving(yes, to, dir, from, item, sorted, at, full, parts, t, me, w), now, y, j):
  match yes:
    case True{}:
      lifted_seen(B.give(parts, t, Some{to}, dir, B.plain(me), item, w), from, to, item, sorted, at, full, w, now, y, j, h, give_seen(parts, t, Some{to}, dir, B.plain(me), item, w, now, y, j, h))
    case False{}:
      h

def move_seen(to: Maybe<&2, B.Stat>, from: Maybe<&2, B.Stat>, +item: M.Item, +sorted: +List<B.Stat>, +at: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.move(to, from, item, sorted, at, full, parts, t, me, w), now, y, j):
  match to from:
    case Some{B.Stat{+tk, +td, tu, +tl, tg, tt}} Some{B.Stat{+fk, fd, fu, +fl, fg, +ft}}:
      moving_seen(Bool.not(Nat.is_eq(fl, tl)) || Bool.not(ft), tk, td, fk, item, sorted, at, full, parts, t, me, w, now, y, j, h)
    case None{} from:
      h
    case Some{B.Stat{a, b, c, d, e, f}} None{}:
      h

def act_seen(c: Maybe<&2, B.Chosen>, +at: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.act(c, at, full, last, ps, parts, t, me, w), now, y, j):
  match c:
    case None{}:
      h
    case Some{B.Chosen{+item, +ss}}:
      +sorted = B.sort(B.bump(ss), Nil{})
      move_seen(B.first_taker(sorted), B.last_giver(sorted), item, sorted, at, full, parts, t, me, w, now, y, j, h)

def lifting_seen(few: Bool, wait: Bool, +set: Maybe<&2, M.Item>, +timer: U32, +at: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.lifting(few, wait, set, timer, at, full, last, ps, parts, t, me, w), now, y, j):
  match few wait:
    case True{} wait:
      h
    case False{} True{}:
      h
    case False{} False{}:
      act_seen(B.choose(set, last, ps, parts, B.cells_of(w), me), at, full, last, ps, parts, t, me, w, now, y, j, h)

def lifter_seen(+set: Maybe<&2, M.Item>, +unit: U32, +full: U32, +timer: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.lifter(set, unit, full, timer, last, ps, parts, t, me, w), now, y, j):
  +at = {(timer + unit : U32) : U32}
  lifting_seen(Nat.is_lt(List.length(&2, B.Partner, ps), 2n), U32.is_lt(at, full), set, timer, at, full, last, ps, parts, t, me, w, now, y, j, h)

# ---- Plastanium conveyors ----

def tray_done_seen(done: Bool, +last: Maybe<&2, M.Item>, +left: Nat, +k: Nat, +v: B.Work, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +p: Nat, +now: Mode, +y: Eye, +j: Nat,
  +g: M.Yes(seen(now, y, j, v)), more: @k2:Nat -> @v2:B.Work -> M.Yes(seen(now, y, j, v2)) -> Moved_seen(B.pour_out(p, last, left, k2, parts, t, i, near, v2), now, y, j)) ->
    Moved_seen(B.tray_done(done, k, v, k2 => v2 => B.pour_out(p, last, left, k2, parts, t, i, near, v2)), now, y, j):
  match done:
    case True{}:
      g
    case False{}:
      more(k, v, g)

def poured_seen(out: Maybe<&2, B.Sent>, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +w: B.Work, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +p: Nat, +now: Mode, +y: Eye, +j: Nat,
  +h: M.Yes(seen(now, y, j, w)), +g: Sent_seen(out, now, y, j),
  more: @k2:Nat -> @v2:B.Work -> M.Yes(seen(now, y, j, v2)) -> Moved_seen(B.pour_out(p, last, Nat.sub(count, 1n), k2, parts, t, i, near, v2), now, y, j)) ->
    Moved_seen(B.poured(out, last, count, turn, w, k2 => v2 => B.pour_out(p, last, Nat.sub(count, 1n), k2, parts, t, i, near, v2)), now, y, j):
  match out:
    case None{}:
      h
    case Some{B.Sent{+k, item, +v}}:
      tray_done_seen(Nat.is_eq(count, 1n), last, Nat.sub(count, 1n), k, v, parts, t, i, near, p, now, y, j, g, more)

def pour_out_seen(fuel: Nat, +last: Maybe<&2, M.Item>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +now: Mode, +y: Eye, +j: Nat) ->
    @count:Nat -> @turn:Nat -> @w:B.Work -> M.Yes(seen(now, y, j, w)) -> Moved_seen(B.pour_out(fuel, last, count, turn, parts, t, i, near, w), now, y, j):
  match fuel:
    case 0n:
      count => turn => w => h => h
    case 1n++p:
      +count => +turn => +w => +h => poured_seen(B.unload(parts, t, i, near, turn, B.tray_offer(last), w), last, count, turn, w, parts, t, i, near, p, now, y, j, h,
        unload_seen(parts, t, i, near, turn, B.tray_offer(last), w, now, y, j, h), pour_out_seen(p, last, parts, t, i, near, now, y, j, Nat.sub(count, 1n)))

def tray_seen(full2: Bool, +d2: B.Dock, +f2: Maybe<&2, Nat>, +n2: +List<B.Way>, +k: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +w: B.Work, +l2: Maybe<&2, M.Item>, +c2: Nat, +cool2: Nat, +warm2: Nat, +t2: Nat,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)), +ec: {Some{B.Tray{l2, c2, full2, cool2, warm2, t2}} == List.get(&2, B.Cell, B.cells_of(w), k) : Maybe<&2, B.Cell>}) ->
    Moved_seen(B.pass_to(Some{k}, Some{B.Stack{d2, f2, n2}}, Some{B.Tray{l2, c2, full2, cool2, warm2, t2}}, last, count, warm, turn, w), now, y, j):
  match full2:
    case True{}:
      h
    case False{}:
      dull_seen(w, now, y, k, B.Tray{l2, c2, False{}, cool2, warm2, t2}, B.Tray{last, Nat.add(c2, count), True{}, 16n, 0n, t2}, j, h, ec, {==})


def pass_to_seen(front: Maybe<&2, Nat>, part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +w: B.Work,
  +q: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(q, y, j, w)), +ec: {cell == B.cell_at(B.cells_of(w), front) : Maybe<&2, B.Cell>}) ->
    Moved_seen(B.pass_to(front, part, cell, last, count, warm, turn, w), q, y, j):
  match front:
    case None{}:
      h
    case Some{+k}:
      match part:
        case Some{B.Stack{+d2, +f2, +n2}}:
          match cell:
            case Some{B.Tray{+l2, +c2, +full2, +cool2, +warm2, +t2}}:
              tray_seen(full2, d2, f2, n2, k, last, count, warm, turn, w, l2, c2, cool2, warm2, t2, q, y, j, h, ec)
            case None{}:
              h
            case Some{B.Belt{+z0, +z1, +z2}}:
              h
            case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
              h
            case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
              h
            case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
              h
            case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
              h
            case Some{B.Flips{+z0, +z1, +z2, +z3}}:
              h
            case Some{B.Lift{+z0, +z1, +z2}}:
              h
            case Some{B.Still{}}:
              h
        case None{}:
          h
        case Some{B.Track{+z0, +z1, +z2, +z3, +z4}}:
          h
        case Some{B.Oven{+z0, +z1, +z2, +z3}}:
          h
        case Some{B.Hub{+z0}}:
          h
        case Some{B.Cross{+z0}}:
          h
        case Some{B.Span{+z0, +z1, +z2, +z3, +z4}}:
          h
        case Some{B.Gate{+z0, +z1, +z2}}:
          h
        case Some{B.Lifter{+z0, +z1, +z2}}:
          h
        case Some{B.Sink{}}:
          h
        case Some{B.Fixed{}}:
          h

def pass_on_seen(go: Bool, +front: Maybe<&2, Nat>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) ->
    Moved_seen(B.pass_on(go, front, last, count, warm, turn, parts, w), now, y, j):
  match go:
    case False{}:
      h
    case True{}:
      pass_to_seen(front, B.part_at(parts, front), B.cell_at(B.cells_of(w), front), last, count, warm, turn, w, now, y, j, h, {==})

def hauling_seen(go: Bool, dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, M.Item>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.hauling(go, dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w), now, y, j):
  match go:
    case False{}:
      h
    case True{}:
      match dock:
        case B.Unloads{}:
          pour_out_seen(count, last, parts, t, i, near, now, y, j, count, turn, w, h)
        case B.Loads{}:
          pass_on_seen(Nat.is_lt(9n, count), front, last, count, warm, turn, parts, w, now, y, j, h)
        case B.Hauls{}:
          pass_on_seen(True{}, front, last, count, warm, turn, parts, w, now, y, j, h)

# ---- One update ----


def update_seen(part: Maybe<&2, B.Part>, c: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +q: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(q, y, j, w))) ->
    Moved_seen(B.update(part, c, parts, t, i, w), q, y, j):
  match part:
    case None{}:
      h
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
      match c:
        case B.Belt{+z0, +z1, +z2}:
          roll_seen(z0, z2, q0, B.limit(q4, q3, B.cells_of(w)), parts, t, B.Lane{i, q3, q2}, w, q, y, j, h)
        case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
          h
        case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
          h
        case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
          h
        case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
          h
        case B.Flips{+z0, +z1, +z2, +z3}:
          h
        case B.Lift{+z0, +z1, +z2}:
          h
        case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
          h
        case B.Still{}:
          h
    case Some{B.Oven{+q0, +q1, +q2, +q3}}:
      match c:
        case B.Belt{+z0, +z1, +z2}:
          h
        case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
          dump_seen(B.fire_of(t), parts, t, i, q3, B.cook(q0 && (B.warm_of(t) && Nat.is_lt(z2, 10n)), z0, z1, z2, z3, z4, q1, q2, parts, t, i, q3, w), q, y, j,
            cook_seen(q0 && (B.warm_of(t) && Nat.is_lt(z2, 10n)), z0, z1, z2, z3, z4, q1, q2, parts, t, i, q3, w, q, y, j, h))
        case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
          h
        case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
          h
        case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
          h
        case B.Flips{+z0, +z1, +z2, +z3}:
          h
        case B.Lift{+z0, +z1, +z2}:
          h
        case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
          h
        case B.Still{}:
          h
    case Some{B.Hub{+q0}}:
      match c:
        case B.Belt{+z0, +z1, +z2}:
          h
        case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
          h
        case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
          hub_seen(z0, z1, z2, z3, z4, z5, z6, parts, t, i, q0, w, q, y, j, h)
        case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
          h
        case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
          h
        case B.Flips{+z0, +z1, +z2, +z3}:
          h
        case B.Lift{+z0, +z1, +z2}:
          h
        case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
          h
        case B.Still{}:
          h
    case Some{B.Cross{+q0}}:
      match c:
        case B.Belt{+z0, +z1, +z2}:
          h
        case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
          h
        case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
          h
        case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
          cross_seen(z1, z2, z3, z4, parts, t, i, q0, w, q, y, j, h)
        case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
          h
        case B.Flips{+z0, +z1, +z2, +z3}:
          h
        case B.Lift{+z0, +z1, +z2}:
          h
        case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
          h
        case B.Still{}:
          h
    case Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
      match c:
        case B.Belt{+z0, +z1, +z2}:
          h
        case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
          h
        case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
          h
        case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
          h
        case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
          span_seen(q2, q0, q1, q3, q4, z0, z1, z2, z3, z4, z5, z6, z7, parts, t, i, w, q, y, j, h)
        case B.Flips{+z0, +z1, +z2, +z3}:
          h
        case B.Lift{+z0, +z1, +z2}:
          h
        case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
          h
        case B.Still{}:
          h
    case Some{B.Gate{+q0, +q1, +q2}}:
      h
    case Some{B.Lifter{+q0, +q1, +q2}}:
      match c:
        case B.Belt{+z0, +z1, +z2}:
          h
        case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
          h
        case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
          h
        case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
          h
        case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
          h
        case B.Flips{+z0, +z1, +z2, +z3}:
          h
        case B.Lift{+z0, +z1, +z2}:
          lifter_seen(q0, q1, q2, z0, z1, z2, parts, t, i, w, q, y, j, h)
        case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
          h
        case B.Still{}:
          h
    case Some{B.Stack{+q0, +q1, +q2}}:
      match c:
        case B.Belt{+z0, +z1, +z2}:
          h
        case B.Smelt{+z0, +z1, +z2, +z3, +z4}:
          h
        case B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}:
          h
        case B.Lanes{+z0, +z1, +z2, +z3, +z4}:
          h
        case B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}:
          h
        case B.Flips{+z0, +z1, +z2, +z3}:
          h
        case B.Lift{+z0, +z1, +z2}:
          h
        case B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}:
          hauling_seen(z2 && Nat.is_eq(Nat.sub(z3, 1n), 0n), q0, q1, q2, z0, z1, z2, Nat.sub(z3, 1n), Nat.sub(z4, 1n), z5, parts, t, i, w, q, y, j, h)
        case B.Still{}:
          h
    case Some{B.Sink{}}:
      h
    case Some{B.Fixed{}}:
      h

def line_done(now: Bool, +a: Maybe<&2, B.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +i: Nat, +j: Nat, +h: M.Yes(lined(now, j, a, done, todo))) -> M.Yes(lined(now, j, a, i <> done, todo)):
  match now:
    case True{}:
      h
    case False{}:
      +new = {B.asleep(a) || (Nat.is_eq(i, j) || B.has_nat(done, j)) : Bool}
      or_else(B.has_nat(todo, j), B.asleep(a) || B.has_nat(done, j), M.Yes(B.has_nat(todo, j) || new), h,
        b => or_left(B.has_nat(todo, j), new, b),
        b => or_right(B.has_nat(todo, j), new, or_else(B.asleep(a), B.has_nat(done, j), M.Yes(new), b,
          s => or_left(B.asleep(a), Nat.is_eq(i, j) || B.has_nat(done, j), s),
          s => or_right(B.asleep(a), Nat.is_eq(i, j) || B.has_nat(done, j), or_right(Nat.is_eq(i, j), B.has_nat(done, j), s)))))

# The new cell of block i is stored, and i is queued for the next tick unless it sleeps.
def requeue_placed(gone: Bool, +c: B.Cell, +i: Nat, v: B.Work, +now: Bool, +y: Eye, +j: Nat, +ne: {Nat.is_eq(i, j) == False{} : Bool}, +h: M.Yes(placed(now, y, j, v))) ->
    M.Yes(placed(now, y, j, B.requeue(gone, c, i, v))):
  match gone v:
    case True{} B.Work{+cells, +done, +todo, sold, wrong, lost}:
      +a = List.get(&2, B.Cell, cells, j)
      %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, List.set(&2, B.Cell, cells, i, c), j), a, get_other(cells, i, c, j, ne)) : M.Yes(eye(y, _) && lined(now, j, _, done, M.swap(todo)))
      +rest = {Bool.not(now) && (B.asleep(a) || B.has_nat(done, j)) : Bool}
      M.joined(eye(y, a), lined(now, j, a, done, M.swap(todo)), M.left(eye(y, a), lined(now, j, a, done, todo), h),
        or_else(B.has_nat(todo, j), rest, M.Yes(B.has_nat(M.swap(todo), j) || rest), M.right(eye(y, a), lined(now, j, a, done, todo), h),
          b => or_left(B.has_nat(M.swap(todo), j), rest, has_swap(todo, j, b)),
          b => or_right(B.has_nat(M.swap(todo), j), rest, b)))
    case False{} B.Work{+cells, +done, +todo, sold, wrong, lost}:
      +a = List.get(&2, B.Cell, cells, j)
      %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, List.set(&2, B.Cell, cells, i, c), j), a, get_other(cells, i, c, j, ne)) : M.Yes(eye(y, _) && lined(now, j, _, i <> done, todo))
      M.joined(eye(y, a), lined(now, j, a, i <> done, todo), M.left(eye(y, a), lined(now, j, a, done, todo), h),
        line_done(now, a, done, todo, i, j, M.right(eye(y, a), lined(now, j, a, done, todo), h)))

def requeue_broken(gone: Bool, +c: B.Cell, +i: Nat, v: B.Work, h: M.Yes(broken(v))) -> M.Yes(broken(B.requeue(gone, c, i, v))):
  match gone v:
    case True{} B.Work{cells, done, todo, sold, wrong, lost}:
      h
    case False{} B.Work{cells, done, todo, sold, wrong, lost}:
      h

def requeue_seen(+gone: Bool, +c: B.Cell, +i: Nat, +v: B.Work, now: Mode, +y: Eye, +j: Nat, +ne: {Nat.is_eq(i, j) == False{} : Bool}, +h: M.Yes(seen(now, y, j, v))) ->
    M.Yes(seen(now, y, j, B.requeue(gone, c, i, v))):
  match now:
    case Broken{}:
      requeue_broken(gone, c, i, v, h)
    case Place{+now}:
      requeue_placed(gone, c, i, v, now, y, j, ne, h)

def settle_seen(r: B.Moved, +i: Nat, +now: Mode, +y: Eye, +j: Nat, +ne: {Nat.is_eq(i, j) == False{} : Bool}, h: Moved_seen(r, now, y, j)) -> M.Yes(seen(now, y, j, B.settle(i, r))):
  match r:
    case B.Moved{+c, +v}:
      requeue_seen(B.cell_asleep(c), c, i, v, now, y, j, ne, h)

def unlisted_seen(w: B.Work, +i: Nat, now: Mode, +y: Eye, +j: Nat, +part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +h: M.Yes(seen(now, y, j, w))) ->
    M.Yes(seen(now, y, j, B.visit(None{}, part, parts, t, i, w))):
  match w now:
    case B.Work{cells, done, todo, sold, wrong, lost} Broken{}:
      {==}
    case B.Work{+cells, +done, +todo, sold, wrong, lost} Place{+now}:
      +a = List.get(&2, B.Cell, cells, j)
      M.joined(eye(y, a), lined(now, j, a, i <> done, todo), M.left(eye(y, a), lined(now, j, a, done, todo), h),
        line_done(now, a, done, todo, i, j, M.right(eye(y, a), lined(now, j, a, done, todo), h)))

# What is seen in block j is still there after the update of any other block i, and j still waits.
# Nor does any update undo a fault.
def visit_seen(cell: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +ne: {Nat.is_eq(i, j) == False{} : Bool},
  +h: M.Yes(seen(now, y, j, w))) -> M.Yes(seen(now, y, j, B.visit(cell, part, parts, t, i, w))):
  match cell:
    case None{}:
      unlisted_seen(w, i, now, y, j, part, parts, t, h)
    case Some{+c}:
      settle_seen(B.update(part, c, parts, t, i, w), i, now, y, j, ne, update_seen(part, c, parts, t, i, w, now, y, j, h))
