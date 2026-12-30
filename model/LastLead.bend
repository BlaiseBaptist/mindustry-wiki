import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastFrame.bend as W
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# LastFrame for a trail of blocks: what an update of one block leaves alone in another.
#
# Block j is watched. An eye says what is looked for in its cell: that a block of the trail has handed
# nothing out yet (Unused), that it also has an item and hands it on within 1 + k of its own updates
# (Bearing), or that a smelter is at most n steps into its craft (Young). Whatever another block does, in
# whatever order, what was seen is still there after it (visit_seen). The place of block j in the order
# is counted as well: it stands there once, so it is updated once a tick.

# ---- What is watched ----

type Eye is Data:
  # kind: of the cell (kind_of). speed: of a belt. skip: the block that a router hands to first; it never leaves that one out.
  Unused{kind: Nat, k: Nat, speed: U32, skip: Nat}
  Bearing{kind: Nat, k: Nat, speed: U32, skip: Nat}
  Young{n: Nat}
  # A sorter or gate is there, with its flip bits, whatever they are.
  Turns{}

# The first item of the belt is at its end within 1 + k updates.
def nears(l: M.Load, k: Nat, +speed: U32) -> Bool:
  match l:
    case M.Empty{}:
      False{}
    case M.One{a, p}:
      W.soon(k, speed, p)
    case M.Two{a, p, b, q}:
      W.soon(k, speed, p)
    case M.Three{a, p, b, q, c, r}:
      W.soon(k, speed, p)

def bare(l: M.Load, +low: U32) -> Bool:
  match l:
    case M.Empty{}:
      M.open(low, False{}) && M.open(low, True{})
    case o:
      False{}

def belt_eye(y: Eye, +load: M.Load, +low: U32, +nap: Nat) -> Bool:
  match y:
    case Unused{kind, k, speed, skip}:
      bare(load, low) || (Nat.is_eq(nap, 0n) && nears(load, k, speed))
    case Bearing{kind, k, speed, skip}:
      Nat.is_eq(nap, 0n) && nears(load, k, speed)
    case Young{n}:
      False{}
    case Turns{}:
      False{}

def loaded(sand: Nat, coal: Nat) -> Bool:
  H.some(sand) || H.some(coal)

# count and had: a linked phase conveyor sends when the count comes to two.
def stock_eye(y: Eye, +sand: Nat, +coal: Nat, +turn: Nat, +count: Nat, +had: Bool) -> Bool:
  match y:
    case Unused{kind, k, speed, skip}:
      Nat.is_eq(turn, 0n)
    case Bearing{kind, k, speed, skip}:
      Nat.is_eq(turn, 0n) && (loaded(sand, coal) && Nat.is_le(2n, Nat.add(k, Nat.add(count, M.ones(had)))))
    case Young{n}:
      False{}
    case Turns{}:
      False{}

def unturned(+from: Nat, +gate: Bool, +sand: Nat, +coal: Nat, +skip: Nat) -> Bool:
  (Nat.is_eq(sand, 0n) && Nat.is_eq(coal, 0n)) && Bool.not(gate && Nat.is_eq(from, skip))

def held_some(h: Maybe<&2, M.Item>) -> Bool:
  match h:
    case Some{i}:
      True{}
    case None{}:
      False{}

def held_eye(y: Eye, +held: Maybe<&2, M.Item>, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat) -> Bool:
  match y:
    case Unused{kind, k, speed, skip}:
      unturned(from, gate, sand, coal, skip)
    case Bearing{kind, k, speed, skip}:
      unturned(from, gate, sand, coal, skip) && (held_some(held) && Nat.is_le(7n, Nat.add(k, age)))
    case Young{n}:
      False{}
    case Turns{}:
      False{}

def smelt_eye(y: Eye, +progress: U32) -> Bool:
  match y:
    case Young{n}:
      H.seated(1n+n, progress)
    case o:
      False{}

def turns(y: Eye) -> Bool:
  match y:
    case Turns{}:
      True{}
    case o:
      False{}

def view(+y: Eye, c: Maybe<&2, B.Cell>) -> Bool:
  match c:
    case Some{B.Flips{e, n, w, s}}:
      turns(y)
    case Some{B.Belt{+load, +low, +nap}}:
      belt_eye(y, load, low, nap)
    case Some{B.Stock{+sand, +coal, silicon, take, +turn, buffer, +count, +had}}:
      stock_eye(y, sand, coal, turn, count, had)
    case Some{B.Held{+held, +from, +gate, +age, +sand, +coal, silicon}}:
      held_eye(y, held, from, gate, age, sand, coal)
    case Some{B.Smelt{coal, sand, made, +progress, turn}}:
      smelt_eye(y, progress)
    case o:
      False{}

# Belts, bridges and phase conveyors, routers; anything else.
def kind_of(c: Maybe<&2, B.Cell>) -> Nat:
  match c:
    case Some{B.Belt{load, low, nap}}:
      0n
    case Some{B.Stock{sand, coal, silicon, take, turn, buffer, count, had}}:
      1n
    case Some{B.Held{held, from, gate, age, sand, coal, silicon}}:
      2n
    case o:
      3n

def fit(y: Eye, +n: Nat) -> Bool:
  match y:
    case Unused{kind, k, speed, skip}:
      Nat.is_eq(kind, n)
    case Bearing{kind, k, speed, skip}:
      Nat.is_eq(kind, n)
    case Young{n}:
      True{}
    case Turns{}:
      True{}

def eye(+y: Eye, +c: Maybe<&2, B.Cell>) -> Bool:
  fit(y, kind_of(c)) && view(y, c)

# ---- What has to be true of the print and of the giver ----

def overflow(p: Maybe<&2, B.Part>) -> Bool:
  match p:
    case Some{B.Gate{+kind, item, near}}:
      B.is_over(kind)
    case o:
      False{}

def quick(+k: Nat, +speed: U32) -> Bool:
  W.soon(k, speed, M.entry(False{})) && W.soon(k, speed, M.entry(True{}))

# An item put on an empty belt anywhere is at its end in time.
def swift(y: Eye) -> Bool:
  match y:
    case Unused{kind, +k, speed, skip}:
      quick(k, speed)
    case Bearing{kind, k, speed, skip}:
      True{}
    case Young{n}:
      True{}
    case Turns{}:
      True{}

def skip_of(y: Eye) -> Maybe<&2, Nat>:
  match y:
    case Unused{kind, k, speed, skip}:
      Some{skip}
    case Bearing{kind, k, speed, skip}:
      Some{skip}
    case Young{n}:
      None{}
    case Turns{}:
      None{}

def clear(+parts: +List<B.Part>, +y: Eye) -> Bool:
  Bool.not(overflow(B.part_at(parts, skip_of(y)))) && swift(y)

# The giver is not the overflow gate that a watched router would leave out.
def fair(+y: Eye, +f: B.From) -> Bool:
  Bool.not(B.over_of(f) && B.is_at(skip_of(y), B.index_of(f)))

def not_and(b: Bool, a: M.Yes(b), n: M.Yes(Bool.not(b))) -> Empty:
  match b:
    case True{}:
      M.clash(n)
    case False{}:
      M.clash(a)

def over_there(+parts: +List<B.Part>, me: Maybe<&2, Nat>, s: Maybe<&2, Nat>, +e: M.Yes(overflow(B.part_at(parts, me))), +n: M.Yes(Bool.not(overflow(B.part_at(parts, s)))), +h: M.Yes(B.is_at(s, B.or0(me)))) -> Empty:
  match me s:
    case None{} s:
      M.clash(e)
    case Some{+i} None{}:
      M.clash(h)
    case Some{+i} Some{+k}:
      not_and(overflow(List.get(&2, B.Part, parts, i)), e, (%M.nat_sound(k, i, h) : M.Yes(Bool.not(overflow(List.get(&2, B.Part, parts, _))))
        n))

def not_is(b: Bool, no: M.Yes(b) -> Empty) -> M.Yes(Bool.not(b)):
  match b:
    case True{}:
      Empty.absurd(M.Yes(False{}), no({==}))
    case False{}:
      {==}

# A gate that hands on looks like itself to the next block.
def fair_on(kind: B.Valve, +me: Maybe<&2, Nat>, +parts: +List<B.Part>, +f: B.From, +y: Eye, +set: Maybe<&2, M.Item>, +near: B.Four,
  +ep: {Some{B.Gate{kind, set, near}} == B.part_at(parts, me) : Maybe<&2, B.Part>}, +np: M.Yes(clear(parts, y))) -> M.Yes(fair(y, B.onward(me, kind, f))):
  match kind:
    case B.Over{}:
      not_is(B.is_at(skip_of(y), B.or0(me)), +h => over_there(parts, me, skip_of(y), (%ep : M.Yes(overflow(_))
        {==}), M.left(Bool.not(overflow(B.part_at(parts, skip_of(y)))), swift(y), np), h))
    case B.Under{}:
      {==}
    case B.Sort{}:
      {==}
    case B.Invert{}:
      {==}

# ---- The place in the order ----

def tally(xs: +List<Nat>, +j: Nat) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, rest}:
      Nat.add(M.ones(Nat.is_eq(x, j)), tally(rest, j))

# Block j waits for its update (Awaits), was updated this tick (Updated), is being updated (Midway), or
# stands somewhere in the order or sleeps outside it (Somewhere).
type Line is Data:
  Awaits{}
  Updated{}
  Midway{}
  Somewhere{}

# s: it sleeps. a: how often it stands among the done. b: among those still to come.
def lined(l: Line, +s: Bool, +a: Nat, +b: Nat) -> Bool:
  match l:
    case Awaits{}:
      Nat.is_eq(b, 1n) && Nat.is_eq(Nat.add(M.ones(s), a), 0n)
    case Updated{}:
      Nat.is_eq(Nat.add(M.ones(s), b), 0n) && Nat.is_eq(a, 1n)
    case Midway{}:
      Nat.is_eq(Nat.add(M.ones(s), Nat.add(a, b)), 0n)
    case Somewhere{}:
      Nat.is_eq(Nat.add(M.ones(s), Nat.add(a, b)), 1n)

def placed(+l: Line, +y: Eye, +j: Nat, w: B.Work) -> Bool:
  match w:
    case B.Work{+cells, done, todo, sold, wrong, lost}:
      eye(y, List.get(&2, B.Cell, cells, j)) && lined(l, B.asleep(List.get(&2, B.Cell, cells, j)), tally(done, j), tally(todo, j))

def tally_append(xs: +List<Nat>, +i: Nat, +j: Nat) -> {tally(List.append(&2, Nat, xs, [i]), j) == Nat.add(M.ones(Nat.is_eq(i, j)), tally(xs, j)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      +p = M.ones(Nat.is_eq(x, j))
      +q = M.ones(Nat.is_eq(i, j))
      Equal.trans(Nat, Nat.add(p, tally(List.append(&2, Nat, r, [i]), j)), Nat.add(p, Nat.add(q, tally(r, j))), Nat.add(q, Nat.add(p, tally(r, j))),
        Equal.cong(Nat, Nat, z => Nat.add(p, z), tally(List.append(&2, Nat, r, [i]), j), Nat.add(q, tally(r, j)), tally_append(r, i, j)),
        A.add_left_comm(p, q, tally(r, j)))

def tally_rev(xs: +List<Nat>, +ys: +List<Nat>, +j: Nat) -> {tally(List.reverse.go(&2, Nat, xs, ys), j) == Nat.add(tally(xs, j), tally(ys, j)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      +p = M.ones(Nat.is_eq(x, j))
      Equal.trans(Nat, tally(List.reverse.go(&2, Nat, r, x <> ys), j), Nat.add(tally(r, j), Nat.add(p, tally(ys, j))), Nat.add(Nat.add(p, tally(r, j)), tally(ys, j)),
        tally_rev(r, x <> ys, j),
        Equal.trans(Nat, Nat.add(tally(r, j), Nat.add(p, tally(ys, j))), Nat.add(p, Nat.add(tally(r, j), tally(ys, j))), Nat.add(Nat.add(p, tally(r, j)), tally(ys, j)),
          A.add_left_comm(tally(r, j), p, tally(ys, j)), Equal.sym(Nat, Nat.add(Nat.add(p, tally(r, j)), tally(ys, j)), Nat.add(p, Nat.add(tally(r, j), tally(ys, j))), A.add_assoc(p, tally(r, j), tally(ys, j)))))

def tally_swap_go(ts: +List<Nat>, +h: Nat, +acc: +List<Nat>, +j: Nat) -> {tally(M.swap.go(ts, h, acc), j) == Nat.add(Nat.add(M.ones(Nat.is_eq(h, j)), tally(ts, j)), tally(acc, j)) : Nat}:
  match ts:
    case Nil{}:
      +p = M.ones(Nat.is_eq(h, j))
      Equal.trans(Nat, Nat.add(p, tally(List.reverse(&2, Nat, acc), j)), Nat.add(p, tally(acc, j)), Nat.add(Nat.add(p, 0n), tally(acc, j)),
        Equal.cong(Nat, Nat, z => Nat.add(p, z), tally(List.reverse(&2, Nat, acc), j), tally(acc, j),
          Equal.trans(Nat, tally(List.reverse(&2, Nat, acc), j), Nat.add(tally(acc, j), 0n), tally(acc, j), tally_rev(acc, Nil{}, j), A.add_zero(tally(acc, j)))),
        Equal.cong(Nat, Nat, z => Nat.add(z, tally(acc, j)), p, Nat.add(p, 0n), Equal.sym(Nat, Nat.add(p, 0n), p, A.add_zero(p))))
    case Con{+x, +r}:
      +p = M.ones(Nat.is_eq(h, j))
      +q = {tally(x <> r, j) : Nat}
      Equal.trans(Nat, tally(M.swap.go(r, x, h <> acc), j), Nat.add(q, Nat.add(p, tally(acc, j))), Nat.add(Nat.add(p, q), tally(acc, j)), tally_swap_go(r, x, h <> acc, j),
        Equal.trans(Nat, Nat.add(q, Nat.add(p, tally(acc, j))), Nat.add(p, Nat.add(q, tally(acc, j))), Nat.add(Nat.add(p, q), tally(acc, j)),
          A.add_left_comm(q, p, tally(acc, j)), Equal.sym(Nat, Nat.add(Nat.add(p, q), tally(acc, j)), Nat.add(p, Nat.add(q, tally(acc, j))), A.add_assoc(p, q, tally(acc, j)))))

def tally_swap(ts: +List<Nat>, +j: Nat) -> {tally(M.swap(ts), j) == tally(ts, j) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{+h, +r}:
      Equal.trans(Nat, tally(M.swap.go(r, h, Nil{}), j), Nat.add(tally(h <> r, j), 0n), tally(h <> r, j), tally_swap_go(r, h, Nil{}, j), A.add_zero(tally(h <> r, j)))

def tally_other(+i: Nat, +xs: +List<Nat>, +j: Nat, +ne: {Nat.is_eq(i, j) == False{} : Bool}) -> {tally(i <> xs, j) == tally(xs, j) : Nat}:
  %Equal.sym(Bool, Nat.is_eq(i, j), False{}, ne) : {Nat.add(M.ones(_), tally(xs, j)) == tally(xs, j) : Nat}
  {==}

def tally_wake(woke: Bool, +todo: +List<Nat>, +i: Nat, +j: Nat) -> {tally(M.wake(woke, i, todo), j) == Nat.add(M.ones(woke && Nat.is_eq(i, j)), tally(todo, j)) : Nat}:
  match woke:
    case True{}:
      tally_append(todo, i, j)
    case False{}:
      {==}

# The block is woken: it no longer sleeps and stands in the order once.
def line_woke(l: Line, s: Bool, +a: Nat, +b: Nat, +h: M.Yes(lined(l, s, a, b))) -> M.Yes(lined(l, False{}, a, Nat.add(M.ones(s), b))):
  match l s:
    case _ False{}:
      h
    case Awaits{} True{}:
      H.no_yes(M.Yes(lined(Awaits{}, False{}, a, 1n+b)), M.right(Nat.is_eq(b, 1n), False{}, h))
    case Updated{} True{}:
      H.no_yes(M.Yes(lined(Updated{}, False{}, a, 1n+b)), h)
    case Midway{} True{}:
      H.no_yes(M.Yes(lined(Midway{}, False{}, a, 1n+b)), h)
    case Somewhere{} True{}:
      %Equal.sym(Nat, Nat.add(a, 1n+b), 1n+Nat.add(a, b), A.add_succ(a, b)) : M.Yes(Nat.is_eq(_, 1n))
      h

# ---- Lists and truth values ----

def get_other(cs: +List<B.Cell>, i: Nat, +d: B.Cell, j: Nat, +ne: {Nat.is_eq(i, j) == False{} : Bool}) ->
    {List.get(&2, B.Cell, List.set(&2, B.Cell, cs, i, d), j) == List.get(&2, B.Cell, cs, j) : Maybe<&2, B.Cell>}:
  W.get_other(cs, i, d, j, ne)

def get_same(cs: +List<B.Cell>, i: Nat, +d: B.Cell, j: Nat, +e: M.Yes(Nat.is_eq(i, j)), +y: Eye, +h: M.Yes(eye(y, List.get(&2, B.Cell, cs, j)))) ->
    {List.get(&2, B.Cell, List.set(&2, B.Cell, cs, i, d), j) == Some{d} : Maybe<&2, B.Cell>}:
  match cs i j:
    case Nil{} i j:
      H.no_yes({List.get(&2, B.Cell, List.set(&2, B.Cell, Nil{}, i, d), j) == Some{d} : Maybe<&2, B.Cell>}, M.right(fit(y, 3n), False{}, h))
    case Con{+c, +r} 0n 0n:
      {==}
    case Con{+c, +r} 0n 1n++j:
      H.no_yes({List.get(&2, B.Cell, r, j) == Some{d} : Maybe<&2, B.Cell>}, e)
    case Con{+c, +r} 1n++i 0n:
      H.no_yes({Some{c} == Some{d} : Maybe<&2, B.Cell>}, e)
    case Con{+c, +r} 1n++i 1n++j:
      get_same(r, i, d, j, e, y, h)

def broken(w: B.Work) -> Bool:
  W.broken(w)

# What is kept: that something went wrong, or what is seen in one block.
type Mode is Data:
  Fault{}
  Sits{line: Line}

def seen(m: Mode, +y: Eye, +j: Nat, +w: B.Work) -> Bool:
  match m:
    case Fault{}:
      broken(w)
    case Sits{+now}:
      placed(now, y, j, w)

# ---- One cell changes ----

# What the new cell of block i = j has to show: the same, and that it is awake, woken if it slept.
def Shows(+y: Eye, +d: B.Cell, +woke: Bool, +c: Maybe<&2, B.Cell>) -> Data:
  M.Both(M.Yes(eye(y, Some{d})), M.Both({B.asleep(Some{d}) == False{} : Bool}, {woke == B.asleep(c) : Bool}))

def and_false(b: Bool) -> {(b && False{}) == False{} : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def and_true(b: Bool) -> {(b && True{}) == b : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def put_mine(+cells: +List<B.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +l: Line, +y: Eye, +i: Nat, +d: B.Cell, +woke: Bool, +j: Nat, +e: {Nat.is_eq(i, j) == True{} : Bool},
  +he: M.Yes(eye(y, List.get(&2, B.Cell, cells, j))), +hl: M.Yes(lined(l, B.asleep(List.get(&2, B.Cell, cells, j)), tally(done, j), tally(todo, j))),
  n: Shows(y, d, woke, List.get(&2, B.Cell, cells, j))) ->
    M.Yes(eye(y, List.get(&2, B.Cell, List.set(&2, B.Cell, cells, i, d), j)) &&
      lined(l, B.asleep(List.get(&2, B.Cell, List.set(&2, B.Cell, cells, i, d), j)), tally(done, j), tally(M.wake(woke, i, todo), j))):
  (+n1, n2) = n
  (+n3, n4) = n2
  +c = List.get(&2, B.Cell, cells, j)
  %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, List.set(&2, B.Cell, cells, i, d), j), Some{d}, get_same(cells, i, d, j, e, y, he)) :
    M.Yes(eye(y, _) && lined(l, B.asleep(_), tally(done, j), tally(M.wake(woke, i, todo), j)))
  %Equal.sym(Nat, tally(M.wake(woke, i, todo), j), Nat.add(M.ones(woke && Nat.is_eq(i, j)), tally(todo, j)), tally_wake(woke, todo, i, j)) :
    M.Yes(eye(y, Some{d}) && lined(l, B.asleep(Some{d}), tally(done, j), _))
  %Equal.sym(Bool, Nat.is_eq(i, j), True{}, e) : M.Yes(eye(y, Some{d}) && lined(l, B.asleep(Some{d}), tally(done, j), Nat.add(M.ones(woke && _), tally(todo, j))))
  %Equal.sym(Bool, woke && True{}, woke, and_true(woke)) : M.Yes(eye(y, Some{d}) && lined(l, B.asleep(Some{d}), tally(done, j), Nat.add(M.ones(_), tally(todo, j))))
  %Equal.sym(Bool, woke, B.asleep(c), n4) : M.Yes(eye(y, Some{d}) && lined(l, B.asleep(Some{d}), tally(done, j), Nat.add(M.ones(_), tally(todo, j))))
  %Equal.sym(Bool, B.asleep(Some{d}), False{}, n3) : M.Yes(eye(y, Some{d}) && lined(l, _, tally(done, j), Nat.add(M.ones(B.asleep(c)), tally(todo, j))))
  M.joined(eye(y, Some{d}), lined(l, False{}, tally(done, j), Nat.add(M.ones(B.asleep(c)), tally(todo, j))), n1, line_woke(l, B.asleep(c), tally(done, j), tally(todo, j), hl))

def put_line(same: Bool, +cells: +List<B.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +l: Line, +y: Eye, +i: Nat, +d: B.Cell, +woke: Bool, +j: Nat, +e: {Nat.is_eq(i, j) == same : Bool},
  +he: M.Yes(eye(y, List.get(&2, B.Cell, cells, j))), +hl: M.Yes(lined(l, B.asleep(List.get(&2, B.Cell, cells, j)), tally(done, j), tally(todo, j))),
  n: M.Yes(same) -> Shows(y, d, woke, List.get(&2, B.Cell, cells, j))) ->
    M.Yes(eye(y, List.get(&2, B.Cell, List.set(&2, B.Cell, cells, i, d), j)) &&
      lined(l, B.asleep(List.get(&2, B.Cell, List.set(&2, B.Cell, cells, i, d), j)), tally(done, j), tally(M.wake(woke, i, todo), j))):
  match same:
    case False{}:
      +c = List.get(&2, B.Cell, cells, j)
      %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, List.set(&2, B.Cell, cells, i, d), j), c, get_other(cells, i, d, j, e)) :
        M.Yes(eye(y, _) && lined(l, B.asleep(_), tally(done, j), tally(M.wake(woke, i, todo), j)))
      %Equal.sym(Nat, tally(M.wake(woke, i, todo), j), Nat.add(M.ones(woke && Nat.is_eq(i, j)), tally(todo, j)), tally_wake(woke, todo, i, j)) :
        M.Yes(eye(y, c) && lined(l, B.asleep(c), tally(done, j), _))
      %Equal.sym(Bool, Nat.is_eq(i, j), False{}, e) : M.Yes(eye(y, c) && lined(l, B.asleep(c), tally(done, j), Nat.add(M.ones(woke && _), tally(todo, j))))
      %Equal.sym(Bool, woke && False{}, False{}, and_false(woke)) : M.Yes(eye(y, c) && lined(l, B.asleep(c), tally(done, j), Nat.add(M.ones(_), tally(todo, j))))
      M.joined(eye(y, c), lined(l, B.asleep(c), tally(done, j), tally(todo, j)), he, hl)
    case True{}:
      put_mine(cells, done, todo, l, y, i, d, woke, j, e, he, hl, n({==}))

def put_placed(w: B.Work, +now: Line, +y: Eye, +i: Nat, +d: B.Cell, +woke: Bool, +j: Nat, +h: M.Yes(placed(now, y, j, w)),
  n: M.Yes(Nat.is_eq(i, j)) -> Shows(y, d, woke, List.get(&2, B.Cell, B.cells_of(w), j))) ->
    M.Yes(placed(now, y, j, B.put(i, d, woke, w))):
  match w:
    case B.Work{+cells, +done, +todo, sold, wrong, lost}:
      +c = List.get(&2, B.Cell, cells, j)
      put_line(Nat.is_eq(i, j), cells, done, todo, now, y, i, d, woke, j, {==}, M.left(eye(y, c), lined(now, B.asleep(c), tally(done, j), tally(todo, j)), h),
        M.right(eye(y, c), lined(now, B.asleep(c), tally(done, j), tally(todo, j)), h), n)

# The cell at j is one that shows y.
def placed_eye(w: B.Work, +now: Line, +y: Eye, +j: Nat, +h: M.Yes(placed(now, y, j, w))) -> M.Yes(eye(y, List.get(&2, B.Cell, B.cells_of(w), j))):
  match w:
    case B.Work{+cells, +done, +todo, sold, wrong, lost}:
      M.left(eye(y, List.get(&2, B.Cell, cells, j)), lined(now, B.asleep(List.get(&2, B.Cell, cells, j)), tally(done, j), tally(todo, j)), h)

def at_other(+cell: Maybe<&2, B.Cell>, +cells: +List<B.Cell>, +i: Nat, +j: Nat, +ec: {cell == List.get(&2, B.Cell, cells, i) : Maybe<&2, B.Cell>}, +e: M.Yes(Nat.is_eq(i, j))) ->
    {cell == List.get(&2, B.Cell, cells, j) : Maybe<&2, B.Cell>}:
  %M.nat_sound(i, j, e) : {cell == List.get(&2, B.Cell, cells, _) : Maybe<&2, B.Cell>}
  ec

# An awake cell can be replaced by another that shows the same.
def dull_placed(+w: B.Work, +now: Line, +y: Eye, +i: Nat, +c: B.Cell, +d: B.Cell, +j: Nat, +h: M.Yes(placed(now, y, j, w)),
  +ec: {Some{c} == List.get(&2, B.Cell, B.cells_of(w), i) : Maybe<&2, B.Cell>}, no: M.Yes(eye(y, Some{c})) -> M.Yes(eye(y, Some{d})), +ac: {False{} == B.asleep(Some{c}) : Bool}, +ad: {B.asleep(Some{d}) == False{} : Bool}) ->
    M.Yes(placed(now, y, j, B.put(i, d, False{}, w))):
  put_placed(w, now, y, i, d, False{}, j, h, +e =>
    +q = at_other(Some{c}, B.cells_of(w), i, j, ec, e)
    (no((%Equal.sym(Maybe<&2, B.Cell>, Some{c}, List.get(&2, B.Cell, B.cells_of(w), j), q) : M.Yes(eye(y, _))
      placed_eye(w, now, y, j, h))), (ad, (%q : {False{} == B.asleep(_) : Bool}
      ac))))
def lose_placed(w: B.Work, +now: Line, +y: Eye, +j: Nat, h: M.Yes(placed(now, y, j, w))) -> M.Yes(placed(now, y, j, B.lose(w))):
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      h

def ship_placed(it: M.Item, w: B.Work, +now: Line, +y: Eye, +j: Nat, h: M.Yes(placed(now, y, j, w))) -> M.Yes(placed(now, y, j, B.ship(it, w))):
  match it w:
    case M.Coal{} B.Work{cells, done, todo, sold, wrong, lost}:
      h
    case M.Sand{} B.Work{cells, done, todo, sold, wrong, lost}:
      h
    case M.Silicon{} B.Work{cells, done, todo, sold, wrong, lost}:
      h

def lose_seen(+w: B.Work, now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> M.Yes(seen(now, y, j, B.lose(w))):
  match now:
    case Fault{}:
      W.lose_broken(w)
    case Sits{+now}:
      lose_placed(w, now, y, j, h)

def ship_seen(+it: M.Item, +w: B.Work, now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w))) -> M.Yes(seen(now, y, j, B.ship(it, w))):
  match now:
    case Fault{}:
      W.ship_broken(it, w, h)
    case Sits{+now}:
      ship_placed(it, w, now, y, j, h)

def dull_seen(+w: B.Work, now: Mode, +y: Eye, +i: Nat, +c: B.Cell, +d: B.Cell, +j: Nat, +h: M.Yes(seen(now, y, j, w)),
  +ec: {Some{c} == List.get(&2, B.Cell, B.cells_of(w), i) : Maybe<&2, B.Cell>}, no: M.Yes(eye(y, Some{c})) -> M.Yes(eye(y, Some{d})), +ac: {False{} == B.asleep(Some{c}) : Bool}, +ad: {B.asleep(Some{d}) == False{} : Bool}) ->
    M.Yes(seen(now, y, j, B.put(i, d, False{}, w))):
  match now:
    case Fault{}:
      W.put_broken(w, i, d, False{}, h)
    case Sits{+now}:
      dull_placed(w, now, y, i, c, d, j, h, ec, no, ac, ad)

# ---- A block takes an item ----

def Views(got: Maybe<&2, B.Cell>, +y: Eye) -> Data:
  match got:
    case None{}:
      Unit
    case Some{+d}:
      M.Both(M.Yes(view(y, Some{d})), {B.asleep(Some{d}) == False{} : Bool})

def entry_soon(side: Bool, +k: Nat, +speed: U32, +q: M.Yes(quick(k, speed))) -> M.Yes(W.soon(k, speed, M.entry(side))):
  match side:
    case False{}:
      M.left(W.soon(k, speed, M.entry(False{})), W.soon(k, speed, M.entry(True{})), q)
    case True{}:
      M.right(W.soon(k, speed, M.entry(False{})), W.soon(k, speed, M.entry(True{})), q)

def pushed_eye(load: M.Load, +it: M.Item, +side: Bool, +low: U32, +nap: Nat, y: Eye, +h: M.Yes(belt_eye(y, load, low, nap)), +q: M.Yes(swift(y))) -> Views(B.belted(M.push(load, it, M.entry(side)), low), y):
  match load y:
    case +load Young{+n}:
      H.no_yes(Views(B.belted(M.push(load, it, M.entry(side)), low), Young{n}), h)
    case +load Turns{}:
      H.no_yes(Views(B.belted(M.push(load, it, M.entry(side)), low), Turns{}), h)
    case M.Empty{} Unused{+kind, +k, +speed, +skip}:
      (W.or_right(bare(M.One{it, M.entry(side)}, low), W.soon(k, speed, M.entry(side)), entry_soon(side, k, speed, q)), {==})
    case M.Empty{} Bearing{+kind, +k, +speed, +skip}:
      H.no_yes(Views(B.belted(M.push(M.Empty{}, it, M.entry(side)), low), Bearing{kind, k, speed, skip}), M.right(Nat.is_eq(nap, 0n), False{}, h))
    case M.One{+a, +p} Unused{+kind, +k, +speed, +skip}:
      (M.right(Nat.is_eq(nap, 0n), W.soon(k, speed, p), h), {==})
    case M.One{+a, +p} Bearing{+kind, +k, +speed, +skip}:
      (M.right(Nat.is_eq(nap, 0n), W.soon(k, speed, p), h), {==})
    case M.Two{+a, +p, +b, +r} Unused{+kind, +k, +speed, +skip}:
      (M.right(Nat.is_eq(nap, 0n), W.soon(k, speed, p), h), {==})
    case M.Two{+a, +p, +b, +r} Bearing{+kind, +k, +speed, +skip}:
      (M.right(Nat.is_eq(nap, 0n), W.soon(k, speed, p), h), {==})
    case M.Three{+a, +p, +b, +r, +c, +s} Unused{+kind, +k, +speed, +skip}:
      Unit{}
    case M.Three{+a, +p, +b, +r, +c, +s} Bearing{+kind, +k, +speed, +skip}:
      Unit{}

def belt_in_eye(free: Bool, +load: M.Load, +it: M.Item, +side: Bool, +low: U32, +nap: Nat, +y: Eye, +h: M.Yes(belt_eye(y, load, low, nap)), +q: M.Yes(swift(y))) -> Views(B.belt_in(free, load, it, M.entry(side), low), y):
  match free:
    case False{}:
      Unit{}
    case True{}:
      pushed_eye(load, it, side, low, nap, y, h, q)

def belt_take_eye(e: M.Exit, +armored: Bool, +belt: Bool, +load: M.Load, +it: M.Item, +low: U32, +nap: Nat, +y: Eye, +h: M.Yes(belt_eye(y, load, low, nap)), +q: M.Yes(swift(y))) ->
    Views(B.belt_take(e, armored, belt, load, it, low), y):
  match e:
    case M.Into{k, +side}:
      belt_in_eye(M.open(low, side) && (Bool.not(armored) || (belt || Bool.not(side))), load, it, side, low, nap, y, h, q)
    case M.Wall{}:
      Unit{}
    case M.Sink{}:
      Unit{}

def more_loaded(sand: Nat, +coal: Nat, +h: M.Yes(loaded(sand, coal))) -> M.Yes(loaded(sand, 1n+coal)):
  match sand:
    case 0n:
      {==}
    case 1n+n:
      {==}

# An item more.
def stock_more(it: M.Item, y: Eye, +sand: Nat, +coal: Nat, +silicon: Nat, +tk: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool,
  +h: M.Yes(stock_eye(y, sand, coal, turn, count, had))) -> M.Yes(view(y, Some{B.stock_add(it, sand, coal, silicon, tk, turn, buffer, count, had)})):
  match it y:
    case M.Silicon{} +y:
      h
    case M.Sand{} Unused{+kind, +k, +speed, +skip}:
      h
    case M.Coal{} Unused{+kind, +k, +speed, +skip}:
      h
    case M.Sand{} Young{+n}:
      h
    case M.Coal{} Young{+n}:
      h
    case M.Sand{} Turns{}:
      h
    case M.Coal{} Turns{}:
      h
    case M.Sand{} Bearing{+kind, +k, +speed, +skip}:
      +t = {Nat.is_eq(turn, 0n) : Bool}
      +c = {Nat.is_le(2n, Nat.add(k, Nat.add(count, M.ones(had)))) : Bool}
      M.joined(t, c, M.left(t, loaded(sand, coal) && c, h), M.right(loaded(sand, coal), c, M.right(t, loaded(sand, coal) && c, h)))
    case M.Coal{} Bearing{+kind, +k, +speed, +skip}:
      +t = {Nat.is_eq(turn, 0n) : Bool}
      +c = {Nat.is_le(2n, Nat.add(k, Nat.add(count, M.ones(had)))) : Bool}
      +g = {M.right(t, loaded(sand, coal) && c, h) : M.Yes(loaded(sand, coal) && c)}
      M.joined(t, loaded(sand, 1n+coal) && c, M.left(t, loaded(sand, coal) && c, h),
        M.joined(loaded(sand, 1n+coal), c, more_loaded(sand, coal, M.left(loaded(sand, coal), c, g)), M.right(loaded(sand, coal), c, g)))

def awake_more(it: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +tk: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool) ->
    {B.asleep(Some{B.stock_add(it, sand, coal, silicon, tk, turn, buffer, count, had)}) == False{} : Bool}:
  match it:
    case M.Sand{}:
      {==}
    case M.Coal{}:
      {==}
    case M.Silicon{}:
      {==}

def guard_eye(ok: Bool, +it: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +tk: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +y: Eye,
  +h: M.Yes(stock_eye(y, sand, coal, turn, count, had))) -> Views(B.guard(ok, B.stock_add(it, sand, coal, silicon, tk, turn, buffer, count, had)), y):
  match ok:
    case False{}:
      Unit{}
    case True{}:
      (stock_more(it, y, sand, coal, silicon, tk, turn, buffer, count, had, h), awake_more(it, sand, coal, silicon, tk, turn, buffer, count, had))

def guard_smelt(ok: Bool, +coal: Nat, +sand: Nat, +made: Nat, +p: U32, +turn: Nat, +y: Eye, +h: M.Yes(smelt_eye(y, p))) -> Views(B.guard(ok, B.Smelt{coal, sand, made, p, turn}), y):
  match ok:
    case True{}:
      (h, {==})
    case False{}:
      Unit{}

# A smelter takes an item in; its clock stands.
def oven_eye(it: M.Item, +coal: Nat, +sand: Nat, +made: Nat, +p: U32, +turn: Nat, +y: Eye, +h: M.Yes(smelt_eye(y, p))) -> Views(B.oven_take(coal, sand, made, p, turn, it), y):
  match it:
    case M.Coal{}:
      guard_smelt(Nat.is_lt(coal, 10n), 1n+coal, sand, made, p, turn, y, h)
    case M.Sand{}:
      guard_smelt(Nat.is_lt(sand, 10n), coal, 1n+sand, made, p, turn, y, h)
    case M.Silicon{}:
      Unit{}

def eq_flip(a: Nat, b: Nat) -> {Nat.is_eq(a, b) == Nat.is_eq(b, a) : Bool}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+b:
      {==}
    case 1n+a 0n:
      {==}
    case 1n+a 1n+b:
      eq_flip(a, b)

def flip_eq(+o: Bool, +a: Nat, +b: Nat, +h: M.Yes(Bool.not(o && Nat.is_eq(a, b)))) -> M.Yes(Bool.not(o && Nat.is_eq(b, a))):
  %eq_flip(a, b) : M.Yes(Bool.not(o && _))
  h

# A router takes an item only while it holds none.
def hub_eye(held: Maybe<&2, M.Item>, +f: B.From, +it: M.Item, y: Eye, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat,
  +h: M.Yes(held_eye(y, held, from, gate, age, sand, coal)), +cf: M.Yes(fair(y, f))) -> Views(B.hub_take(held, f, it, sand, coal, silicon), y):
  match held y:
    case Some{+i} +y:
      Unit{}
    case None{} Unused{+kind, +k, +speed, +skip}:
      +z = {Nat.is_eq(sand, 0n) && Nat.is_eq(coal, 0n) : Bool}
      (M.joined(z, Bool.not(B.over_of(f) && Nat.is_eq(B.index_of(f), skip)), M.left(z, Bool.not(gate && Nat.is_eq(from, skip)), h), flip_eq(B.over_of(f), skip, B.index_of(f), cf)), {==})
    case None{} Bearing{+kind, +k, +speed, +skip}:
      H.no_yes(Views(B.hub_take(None{}, f, it, sand, coal, silicon), Bearing{kind, k, speed, skip}), M.right(unturned(from, gate, sand, coal, skip), False{}, h))
    case None{} Young{+n}:
      H.no_yes(Views(B.hub_take(None{}, f, it, sand, coal, silicon), Young{n}), h)
    case None{} Turns{}:
      H.no_yes(Views(B.hub_take(None{}, f, it, sand, coal, silicon), Turns{}), h)

def take_view(cell: Maybe<&2, B.Cell>, part: Maybe<&2, B.Part>, +dir: Game.Rot, +f: B.From, +it: M.Item, +tock: Bool, +y: Eye, +h: M.Yes(view(y, cell)), +q: M.Yes(swift(y)), +cf: M.Yes(fair(y, f))) ->
    Views(B.take(part, cell, dir, f, it, tock), y):
  match cell:
    case None{}:
      H.no_yes(Views(B.take(part, None{}, dir, f, it, tock), y), h)
    case Some{B.Belt{+z0, +z1, +z2}}:
      match part:
        case None{}:
          Unit{}
        case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
          belt_take_eye(M.meet(0n, dir, q2), q1, B.belt_of(f), z0, it, z1, z2, y, h, q)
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
      match part:
        case None{}:
          Unit{}
        case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
          Unit{}
        case Some{B.Oven{+q0, +q1, +q2, +q3}}:
          oven_eye(it, z0, z1, z2, z3, z4, y, h)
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
    case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
      match part:
        case None{}:
          Unit{}
        case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
          Unit{}
        case Some{B.Oven{+q0, +q1, +q2, +q3}}:
          Unit{}
        case Some{B.Hub{+q0}}:
          hub_eye(z0, f, it, y, z1, z2, z3, z4, z5, z6, h, cf)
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
    case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(Views(B.take(part, Some{B.Lanes{z0, z1, z2, z3, z4}}, dir, f, it, tock), y), h)
    case Some{B.Lift{+z0, +z1, +z2}}:
      H.no_yes(Views(B.take(part, Some{B.Lift{z0, z1, z2}}, dir, f, it, tock), y), h)
    case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
      H.no_yes(Views(B.take(part, Some{B.Tray{z0, z1, z2, z3, z4, z5}}, dir, f, it, tock), y), h)
    case Some{B.Still{}}:
      H.no_yes(Views(B.take(part, Some{B.Still{}}, dir, f, it, tock), y), h)

def Looks(got: Maybe<&2, B.Cell>, +y: Eye) -> Data:
  match got:
    case None{}:
      Unit
    case Some{+d}:
      M.Both(M.Yes(eye(y, Some{d})), {B.asleep(Some{d}) == False{} : Bool})

# A block that takes an item keeps its kind.
def Kinded(got: Maybe<&2, B.Cell>, +n: Nat) -> Data:
  match got:
    case None{}:
      Unit
    case Some{+d}:
      {n == kind_of(Some{d}) : Nat}

def belt_in_kind(free: Bool, load: M.Load, +it: M.Item, +at: U32, +low: U32) -> Kinded(B.belt_in(free, load, it, at, low), 0n):
  match free load:
    case False{} load:
      Unit{}
    case True{} M.Empty{}:
      {==}
    case True{} M.One{a, p}:
      {==}
    case True{} M.Two{a, p, b, q}:
      {==}
    case True{} M.Three{a, p, b, q, c, r}:
      Unit{}

def belt_kind(e: M.Exit, +armored: Bool, +belt: Bool, load: M.Load, +it: M.Item, +low: U32) -> Kinded(B.belt_take(e, armored, belt, load, it, low), 0n):
  match e:
    case M.Into{k, +side}:
      belt_in_kind(M.open(low, side) && (Bool.not(armored) || (belt || Bool.not(side))), load, it, M.entry(side), low)
    case M.Wall{}:
      Unit{}
    case M.Sink{}:
      Unit{}

def stock_kind(ok: Bool, it: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +tk: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool) -> Kinded(B.guard(ok, B.stock_add(it, sand, coal, silicon, tk, turn, buffer, count, had)), 1n):
  match ok it:
    case False{} it:
      Unit{}
    case True{} M.Sand{}:
      {==}
    case True{} M.Coal{}:
      {==}
    case True{} M.Silicon{}:
      {==}

def hub_kind(held: Maybe<&2, M.Item>, +f: B.From, +it: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat) -> Kinded(B.hub_take(held, f, it, sand, coal, silicon), 2n):
  match held:
    case None{}:
      {==}
    case Some{i}:
      Unit{}

def guard_kind(ok: Bool, +coal: Nat, +sand: Nat, +made: Nat, +p: U32, +turn: Nat) -> Kinded(B.guard(ok, B.Smelt{coal, sand, made, p, turn}), 3n):
  match ok:
    case True{}:
      {==}
    case False{}:
      Unit{}

def oven_kind(it: M.Item, +coal: Nat, +sand: Nat, +made: Nat, +p: U32, +turn: Nat) -> Kinded(B.oven_take(coal, sand, made, p, turn, it), 3n):
  match it:
    case M.Coal{}:
      guard_kind(Nat.is_lt(coal, 10n), 1n+coal, sand, made, p, turn)
    case M.Sand{}:
      guard_kind(Nat.is_lt(sand, 10n), coal, 1n+sand, made, p, turn)
    case M.Silicon{}:
      Unit{}

def take_kind(cell: Maybe<&2, B.Cell>, part: Maybe<&2, B.Part>, +dir: Game.Rot, +f: B.From, +it: M.Item, +tock: Bool, +y: Eye, +h: M.Yes(view(y, cell))) -> Kinded(B.take(part, cell, dir, f, it, tock), kind_of(cell)):
  match cell:
    case None{}:
      H.no_yes(Kinded(B.take(part, None{}, dir, f, it, tock), 3n), h)
    case Some{B.Belt{+z0, +z1, +z2}}:
      match part:
        case None{}:
          Unit{}
        case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
          belt_kind(M.meet(0n, dir, q2), q1, B.belt_of(f), z0, it, z1)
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
      match part:
        case None{}:
          Unit{}
        case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
          Unit{}
        case Some{B.Oven{+q0, +q1, +q2, +q3}}:
          oven_kind(it, z0, z1, z2, z3, z4)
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
    case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
      match part:
        case None{}:
          Unit{}
        case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
          Unit{}
        case Some{B.Oven{+q0, +q1, +q2, +q3}}:
          Unit{}
        case Some{B.Hub{+q0}}:
          hub_kind(z0, f, it, z4, z5, z6)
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
          stock_kind(Nat.is_lt(Nat.add(z0, Nat.add(z1, z2)), 10n) && (B.link_of(f) || B.not_ahead(q2, dir)), it, z0, z1, z2, z3, z4, z5, z6, z7)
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
    case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(Kinded(B.take(part, Some{B.Lanes{z0, z1, z2, z3, z4}}, dir, f, it, tock), 3n), h)
    case Some{B.Flips{+z0, +z1, +z2, +z3}}:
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
    case Some{B.Lift{+z0, +z1, +z2}}:
      H.no_yes(Kinded(B.take(part, Some{B.Lift{z0, z1, z2}}, dir, f, it, tock), 3n), h)
    case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
      H.no_yes(Kinded(B.take(part, Some{B.Tray{z0, z1, z2, z3, z4, z5}}, dir, f, it, tock), 3n), h)
    case Some{B.Still{}}:
      H.no_yes(Kinded(B.take(part, Some{B.Still{}}, dir, f, it, tock), 3n), h)

def looked(got: Maybe<&2, B.Cell>, +n: Nat, +y: Eye, +f: M.Yes(fit(y, n)), k: Kinded(got, n), v: Views(got, y)) -> Looks(got, y):
  match got:
    case None{}:
      Unit{}
    case Some{+d}:
      (a, b) = v
      (M.joined(fit(y, kind_of(Some{d})), view(y, Some{d}), (%k : M.Yes(fit(y, _))
        f), a), b)

def take_eye(+cell: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>, +dir: Game.Rot, +f: B.From, +it: M.Item, +tock: Bool, +y: Eye, +h: M.Yes(eye(y, cell)), +q: M.Yes(swift(y)), +cf: M.Yes(fair(y, f))) ->
    Looks(B.take(part, cell, dir, f, it, tock), y):
  +hv = {M.right(fit(y, kind_of(cell)), view(y, cell), h) : M.Yes(view(y, cell))}
  looked(B.take(part, cell, dir, f, it, tock), kind_of(cell), y, M.left(fit(y, kind_of(cell)), view(y, cell), h), take_kind(cell, part, dir, f, it, tock, y, hv), take_view(cell, part, dir, f, it, tock, y, hv, q, cf))

def got_shows(+cell: Maybe<&2, B.Cell>, +c: Maybe<&2, B.Cell>, +d: B.Cell, +y: Eye, +e: {cell == c : Maybe<&2, B.Cell>}, g: Looks(Some{d}, y)) -> Shows(y, d, B.asleep(cell), c):
  (a, b) = g
  (a, (b, Equal.cong(Maybe<&2, B.Cell>, Bool, z => B.asleep(z), cell, c, e)))

def got_placed(got: Maybe<&2, B.Cell>, +w: B.Work, +i: Nat, +cell: Maybe<&2, B.Cell>, +now: Line, +y: Eye, +j: Nat, +h: M.Yes(placed(now, y, j, w)),
  +ec: {cell == List.get(&2, B.Cell, B.cells_of(w), i) : Maybe<&2, B.Cell>}, g: M.Yes(Nat.is_eq(i, j)) -> Looks(got, y)) ->
    M.Yes(placed(now, y, j, B.stored(got, B.asleep(cell), Some{i}, w))):
  match got:
    case None{}:
      lose_placed(w, now, y, j, h)
    case Some{+d}:
      put_placed(w, now, y, i, d, B.asleep(cell), j, h, +e => got_shows(cell, List.get(&2, B.Cell, B.cells_of(w), j), d, y, at_other(cell, B.cells_of(w), i, j, ec, e), g(e)))

def nowhere_placed(got: Maybe<&2, B.Cell>, +woke: Bool, +w: B.Work, +now: Line, +y: Eye, +j: Nat, +h: M.Yes(placed(now, y, j, w))) ->
    M.Yes(placed(now, y, j, B.stored(got, woke, None{}, w))):
  match got:
    case None{}:
      lose_placed(w, now, y, j, h)
    case Some{+d}:
      lose_placed(w, now, y, j, h)

def final_placed(me: Maybe<&2, Nat>, +w: B.Work, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +tock: Bool,
  +now: Line, +y: Eye, +j: Nat, +sw: M.Yes(swift(y)), +cf: M.Yes(fair(y, f)), +h: M.Yes(placed(now, y, j, w)), +ec: {cell == B.cell_at(B.cells_of(w), me) : Maybe<&2, B.Cell>}) ->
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
          placed_eye(w, now, y, j, h)), sw, cf))

def final_seen(+me: Maybe<&2, Nat>, +w: B.Work, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item, +tock: Bool,
  now: Mode, +y: Eye, +j: Nat, +sw: M.Yes(swift(y)), +cf: M.Yes(fair(y, f)), +h: M.Yes(seen(now, y, j, w)), +ec: {cell == B.cell_at(B.cells_of(w), me) : Maybe<&2, B.Cell>}) ->
    M.Yes(seen(now, y, j, B.stored(B.take(part, cell, dir, f, it, tock), B.asleep(cell), me, w))):
  match now:
    case Fault{}:
      W.stored_broken(B.take(part, cell, dir, f, it, tock), B.asleep(cell), me, w, h)
    case Sits{+now}:
      final_placed(me, w, part, cell, dir, f, it, tock, now, y, j, sw, cf, h, ec)

def toggle_awake(f: B.Sides, d: Game.Rot) -> {B.asleep(Some{B.toggle(f, d)}) == False{} : Bool}:
  match f d:
    case B.Sides{e, n, w, s} Game.East{}:
      {==}
    case B.Sides{e, n, w, s} Game.North{}:
      {==}
    case B.Sides{e, n, w, s} Game.West{}:
      {==}
    case B.Sides{e, n, w, s} Game.South{}:
      {==}

def flips_awake(f: B.Sides) -> {False{} == B.asleep(Some{H.flips_cell(f)}) : Bool}:
  match f:
    case B.Sides{e, n, w, s}:
      {==}

def flips_blind(f: B.Sides, d: Game.Rot, +y: Eye, +h: M.Yes(eye(y, Some{H.flips_cell(f)}))) -> M.Yes(eye(y, Some{B.toggle(f, d)})):
  match f d:
    case B.Sides{e, n, w, s} Game.East{}:
      h
    case B.Sides{e, n, w, s} Game.North{}:
      h
    case B.Sides{e, n, w, s} Game.West{}:
      h
    case B.Sides{e, n, w, s} Game.South{}:
      h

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
      dull_seen(w, now, y, i, H.flips_cell(f), B.toggle(f, d), j, h, ec, +e => flips_blind(f, d, y, e), flips_awake(f), toggle_awake(f, d))

# ---- Handing over ----

def hand_seen(fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +it: M.Item,
  +w: B.Work, +q: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +cf: M.Yes(fair(y, f)), +h: M.Yes(seen(q, y, j, w)), +ec: {cell == B.cell_at(B.cells_of(w), me) : Maybe<&2, B.Cell>}, +ep: {part == B.part_at(parts, me) : Maybe<&2, B.Part>}) ->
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
                B.cell_at(B.cells_of(v), B.target(near, pick)), B.heading(pick, dir), g, it, v, q, y, j, np, fair_on(kind, me, parts, f, y, set, near, ep, np),
                flip_seen(me, pick, B.Sides{e, n, w2, s}, w, q, y, j, h, ec), {==}, {==})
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
          final_seen(me, w, None{}, cell, dir, f, it, B.tock_of(t), q, y, j, M.right(Bool.not(overflow(B.part_at(parts, skip_of(y)))), swift(y), np), cf, h, ec)
        case Some{B.Track{+z0, +z1, +z2, +z3, +z4}}:
          final_seen(me, w, Some{B.Track{z0, z1, z2, z3, z4}}, cell, dir, f, it, B.tock_of(t), q, y, j, M.right(Bool.not(overflow(B.part_at(parts, skip_of(y)))), swift(y), np), cf, h, ec)
        case Some{B.Oven{+z0, +z1, +z2, +z3}}:
          final_seen(me, w, Some{B.Oven{z0, z1, z2, z3}}, cell, dir, f, it, B.tock_of(t), q, y, j, M.right(Bool.not(overflow(B.part_at(parts, skip_of(y)))), swift(y), np), cf, h, ec)
        case Some{B.Hub{+z0}}:
          final_seen(me, w, Some{B.Hub{z0}}, cell, dir, f, it, B.tock_of(t), q, y, j, M.right(Bool.not(overflow(B.part_at(parts, skip_of(y)))), swift(y), np), cf, h, ec)
        case Some{B.Cross{+z0}}:
          final_seen(me, w, Some{B.Cross{z0}}, cell, dir, f, it, B.tock_of(t), q, y, j, M.right(Bool.not(overflow(B.part_at(parts, skip_of(y)))), swift(y), np), cf, h, ec)
        case Some{B.Span{+z0, +z1, +z2, +z3, +z4}}:
          final_seen(me, w, Some{B.Span{z0, z1, z2, z3, z4}}, cell, dir, f, it, B.tock_of(t), q, y, j, M.right(Bool.not(overflow(B.part_at(parts, skip_of(y)))), swift(y), np), cf, h, ec)
        case Some{B.Lifter{+z0, +z1, +z2}}:
          final_seen(me, w, Some{B.Lifter{z0, z1, z2}}, cell, dir, f, it, B.tock_of(t), q, y, j, M.right(Bool.not(overflow(B.part_at(parts, skip_of(y)))), swift(y), np), cf, h, ec)
        case Some{B.Stack{+z0, +z1, +z2}}:
          final_seen(me, w, Some{B.Stack{z0, z1, z2}}, cell, dir, f, it, B.tock_of(t), q, y, j, M.right(Bool.not(overflow(B.part_at(parts, skip_of(y)))), swift(y), np), cf, h, ec)
        case Some{B.Fixed{}}:
          final_seen(me, w, Some{B.Fixed{}}, cell, dir, f, it, B.tock_of(t), q, y, j, M.right(Bool.not(overflow(B.part_at(parts, skip_of(y)))), swift(y), np), cf, h, ec)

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
  +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +cf: M.Yes(fair(y, f)), +h: M.Yes(seen(now, y, j, w))) -> Maybe_seen(B.sent(ok, parts, t, to, dir, f, it, w), now, y, j):
  match ok:
    case True{}:
      hand_seen(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, it, w, now, y, j, np, cf, h, {==}, {==})
    case False{}:
      Unit{}

def give_seen(+parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +it: M.Item, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +cf: M.Yes(fair(y, f)), +h: M.Yes(seen(now, y, j, w))) -> Maybe_seen(B.give(parts, t, to, dir, f, it, w), now, y, j):
  sent_seen(B.accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, it), parts, t, to, dir, f, it, w, now, y, j, np, cf, h)

def emit_seen(got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +f: B.From, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +cf: M.Yes(fair(y, f)), +h: M.Yes(seen(now, y, j, w))) ->
    Sent_seen(B.emit(got, parts, t, f, w), now, y, j):
  match got:
    case None{}:
      Unit{}
    case Some{B.Found{+k, +to, +dir, +item}}:
      hand_seen(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, f, item, w, now, y, j, np, cf, h, {==}, {==})

def unload_seen(+parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +turn: Nat, +o: B.Offer, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(now, y, j, w))) ->
    Sent_seen(B.unload(parts, t, me, near, turn, o, w), now, y, j):
  emit_seen(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), o), parts, t, B.plain(me), w, now, y, j, np, {==}, h)

# ---- Belts ----

def exits_seen(end: Bool, +parts: +List<B.Part>, +t: B.Tick, ln: B.Lane, +it: M.Item, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(now, y, j, w))) ->
    Maybe_seen(B.exits(end, parts, t, ln, it, w), now, y, j):
  match end:
    case True{}:
      match ln:
        case B.Lane{+me, +front, +rot}:
          give_seen(parts, t, front, rot, B.From{me, True{}, False{}, False{}, False{}, False{}}, it, w, now, y, j, np, {==}, h)
    case False{}:
      Unit{}

def one_seen(gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)), g: Maybe_seen(gone, now, y, j)) ->
    Moved_seen(B.one.go(gone, a, p, w), now, y, j):
  match gone:
    case Some{+v}:
      g
    case None{}:
      h

def move1_seen(+a: M.Item, +p: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(now, y, j, w))) ->
    Moved_seen(B.move1(a, p, parts, t, ln, w), now, y, j):
  one_seen(B.leave(p, parts, t, ln, a, w), a, p, w, now, y, j, h, exits_seen(U32.is_le(M.one(), p), parts, t, ln, a, w, now, y, j, np, h))

def two_seen(gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(now, y, j, w)), +g: Maybe_seen(gone, now, y, j)) -> Moved_seen(B.two.go(gone, a, p, b, q, speed, lim, parts, t, ln, w), now, y, j):
  match gone:
    case Some{+v}:
      move1_seen(b, M.lead(q, speed, lim), parts, t, ln, v, now, y, j, np, g)
    case None{}:
      h

def move2_seen(+a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.move2(a, p, b, q, speed, lim, parts, t, ln, w), now, y, j):
  two_seen(B.leave(p, parts, t, ln, a, w), a, p, b, q, speed, lim, parts, t, ln, w, now, y, j, np, h, exits_seen(U32.is_le(M.one(), p), parts, t, ln, a, w, now, y, j, np, h))

def three_seen(gone: Maybe<&2, B.Work>, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(now, y, j, w)), +g: Maybe_seen(gone, now, y, j)) -> Moved_seen(B.three.go(gone, a, p, b, q, c, r, speed, lim, parts, t, ln, w), now, y, j):
  match gone:
    case Some{+v}:
      move2_seen(b, M.lead(q, speed, lim), c, r, speed, lim, parts, t, ln, v, now, y, j, np, g)
    case None{}:
      h

def roll_seen(load: M.Load, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(now, y, j, w))) ->
    Moved_seen(B.roll(load, nap, speed, lim, parts, t, ln, w), now, y, j):
  match load:
    case M.Empty{}:
      h
    case M.One{+a, +p}:
      move1_seen(a, M.lead(p, speed, lim), parts, t, ln, w, now, y, j, np, h)
    case M.Two{+a, +p, +b, +q}:
      move2_seen(a, M.lead(p, speed, lim), b, q, speed, lim, parts, t, ln, w, now, y, j, np, h)
    case M.Three{+a, +p, +b, +q, +c, +r}:
      +p2 = M.lead(p, speed, lim)
      three_seen(B.leave(p2, parts, t, ln, a, w), a, p2, b, q, c, r, speed, lim, parts, t, ln, w, now, y, j, np, h, exits_seen(U32.is_le(M.one(), p2), parts, t, ln, a, w, now, y, j, np, h))

# ---- Smelters ----

def crafted_seen(out: Maybe<&2, B.Sent>, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)),
  g: Sent_seen(out, now, y, j)) -> Moved_seen(B.crafted(out, coal, sand, made, progress, turn, w), now, y, j):
  match out:
    case Some{B.Sent{k, item, +v}}:
      g
    case None{}:
      h

def heat_seen(unfinished: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +full: U32, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.heat(unfinished, coal, sand, made, progress, full, turn, parts, t, me, near, w), now, y, j):
  match unfinished:
    case True{}:
      h
    case False{}:
      crafted_seen(B.unload(parts, t, me, near, turn, B.silicon_only(), w), coal, sand, made, M.within((progress - full : U32)), turn, w, now, y, j, h,
        unload_seen(parts, t, me, near, turn, B.silicon_only(), w, now, y, j, np, h))

def cook_seen(ready: Bool, coal: Nat, sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +gain: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.cook(ready, coal, sand, made, progress, turn, gain, full, parts, t, me, near, w), now, y, j):
  match ready coal sand:
    case True{} 0n s:
      h
    case True{} 1n+c 0n:
      h
    case True{} 1n+c 1n:
      h
    case True{} 1n++c 2n++s:
      +p = M.rounded((progress + gain : U32))
      heat_seen(U32.is_lt(p, full), c, s, made, p, full, turn, parts, t, me, near, w, now, y, j, np, h)
    case False{} c s:
      h

def dumped_seen(out: Maybe<&2, B.Sent>, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)),
  g: Sent_seen(out, now, y, j)) -> Moved_seen(B.dumped(out, coal, sand, made, progress, turn, w), now, y, j):
  match out:
    case Some{B.Sent{k, item, +v}}:
      g
    case None{}:
      h

def dump_seen(fire: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, r: B.Moved, +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: Moved_seen(r, now, y, j)) ->
    Moved_seen(B.dump(fire, parts, t, me, near, r), now, y, j):
  match fire:
    case False{}:
      h
    case True{}:
      match r:
        case B.Moved{B.Smelt{+coal, +sand, 1n++made, +progress, +turn}, +w}:
          dumped_seen(B.unload(parts, t, me, near, turn, B.silicon_only(), w), coal, sand, made, progress, turn, w, now, y, j, h,
            unload_seen(parts, t, me, near, turn, B.silicon_only(), w, now, y, j, np, h))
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
  +dir: Game.Rot, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(now, y, j, w))) ->
    Moved_seen(B.hub_send(go, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w), now, y, j):
  match go:
    case True{}:
      hand_seen(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, B.plain(me), item, w, now, y, j, np, {==}, h, {==}, {==})
    case False{}:
      h

def hub_go_seen(got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.hub_go(got, parts, t, me, item, from, gate, age, sand, coal, silicon, w), now, y, j):
  match got:
    case None{}:
      h
    case Some{B.Found{+k, +to, +dir, it}}:
      hub_send_seen(Nat.is_le(8n, age) || Bool.not(B.slow(List.get(&2, B.Part, parts, to))), parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w, now, y, j, np, h)

def hub_seen(held: Maybe<&2, M.Item>, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.hub(held, from, gate, age, sand, coal, silicon, parts, t, me, near, w), now, y, j):
  match held:
    case None{}:
      h
    case Some{+i}:
      hub_go_seen(B.scan(near, B.cycle(i, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(i, B.skip_if(gate, from))),
        parts, t, me, i, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, w, now, y, j, np, h)

def ripe_seen(ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +cf: M.Yes(fair(y, f)), +h: M.Yes(seen(now, y, j, w))) ->
    Maybe_seen(B.ripe_give(ripe, parts, t, to, dir, f, item, w), now, y, j):
  match ripe:
    case True{}:
      give_seen(parts, t, to, dir, f, item, w, now, y, j, np, cf, h)
    case False{}:
      Unit{}

def lane_go_seen(got: Maybe<&2, B.Work>, +item: M.Item, +age: Nat, +rest: +List<B.Parcel>, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)), g: Maybe_seen(got, now, y, j)) ->
    Passed_seen(B.lane_go(got, item, age, rest, w), now, y, j):
  match got:
    case Some{+v}:
      g
    case None{}:
      h

def lane_seen(l: +List<B.Parcel>, +wait: Nat, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +cf: M.Yes(fair(y, f)), +h: M.Yes(seen(now, y, j, w))) ->
    Passed_seen(B.lane(l, wait, parts, t, to, dir, f, w), now, y, j):
  match l:
    case Nil{}:
      h
    case Con{B.Parcel{+item, +age}, +rest}:
      lane_go_seen(B.ripe_give(Nat.is_le(wait, age), parts, t, to, dir, f, item, w), item, age, rest, w, now, y, j, h, ripe_seen(Nat.is_le(wait, age), parts, t, to, dir, f, item, w, now, y, j, np, cf, h))

def cross_s_seen(ps: B.Passed, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +t: B.Tick, +now: Mode, +y: Eye, +j: Nat, h: Passed_seen(ps, now, y, j)) ->
    Moved_seen(B.cross_s(ps, e, n, w, t), now, y, j):
  match ps:
    case B.Passed{s, +v}:
      h

def cross_w_seen(ps: B.Passed, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: Passed_seen(ps, now, y, j)) ->
    Moved_seen(B.cross_w(ps, e, n, s, parts, t, me, near), now, y, j):
  match ps:
    case B.Passed{+w, +v}:
      cross_s_seen(B.lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), v), e, n, w, t, now, y, j,
        lane_seen(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), v, now, y, j, np, {==}, h))

def cross_n_seen(ps: B.Passed, +e: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: Passed_seen(ps, now, y, j)) ->
    Moved_seen(B.cross_n(ps, e, w, s, parts, t, me, near), now, y, j):
  match ps:
    case B.Passed{+n, +v}:
      cross_w_seen(B.lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), v), e, n, s, parts, t, me, near, now, y, j, np,
        lane_seen(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), v, now, y, j, np, {==}, h))

def cross_e_seen(ps: B.Passed, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: Passed_seen(ps, now, y, j)) ->
    Moved_seen(B.cross_e(ps, n, w, s, parts, t, me, near), now, y, j):
  match ps:
    case B.Passed{+e, +v}:
      cross_n_seen(B.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), v), e, w, s, parts, t, me, near, now, y, j, np,
        lane_seen(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), v, now, y, j, np, {==}, h))

def cross_seen(+e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: B.Four, +v: B.Work, +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(now, y, j, v))) ->
    Moved_seen(B.cross(e, n, w, s, parts, t, me, near, v), now, y, j):
  cross_e_seen(B.lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v), n, w, s, parts, t, me, near, now, y, j, np,
    lane_seen(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v, now, y, j, np, {==}, h))

def bridge_out_seen(beat: Bool, +l: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(now, y, j, w))) ->
    Passed_seen(B.bridge_out(beat, l, parts, t, me, to, dir, w), now, y, j):
  match beat:
    case True{}:
      lane_seen(l, 74n, parts, t, Some{to}, dir, B.linked(me), w, now, y, j, np, {==}, h)
    case False{}:
      h

def bridge_done_seen(ps: B.Passed, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +now: Mode, +y: Eye, +j: Nat, h: Passed_seen(ps, now, y, j)) ->
    Moved_seen(B.bridge_done(ps, sand, coal, silicon, take, turn), now, y, j):
  match ps:
    case B.Passed{rest, +v}:
      h

def bridge_seen(tk: B.Taken, +buffer: +List<B.Parcel>, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(now, y, j, w))) ->
    Moved_seen(B.bridge(tk, buffer, turn, parts, t, me, to, dir, w), now, y, j):
  match tk:
    case B.Taken{+item, +sand, +coal, +silicon, +take}:
      bridge_done_seen(B.bridge_out(B.beat_of(t), B.pushed(item, buffer), parts, t, me, to, dir, w), sand, coal, silicon, take, turn, now, y, j,
        bridge_out_seen(B.beat_of(t), B.pushed(item, buffer), parts, t, me, to, dir, w, now, y, j, np, h))

def phase_back_seen(got: Maybe<&2, B.Work>, +i: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +count: Nat, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)),
  g: Maybe_seen(got, now, y, j)) -> Moved_seen(B.phase_back(got, i, sand, coal, silicon, take, turn, count, w), now, y, j):
  match got:
    case Some{+v}:
      g
    case None{}:
      h

def phase_sent_seen(tk: B.Taken, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(now, y, j, w))) ->
    Moved_seen(B.phase_sent(tk, count, turn, parts, t, me, to, dir, w), now, y, j):
  match tk:
    case B.Taken{item, +sand, +coal, +silicon, +take}:
      match item:
        case None{}:
          h
        case Some{+i}:
          phase_back_seen(B.give(parts, t, Some{to}, dir, B.linked(me), i, w), i, sand, coal, silicon, take, turn, count, w, now, y, j, h,
            give_seen(parts, t, Some{to}, dir, B.linked(me), i, w, now, y, j, np, {==}, h))

def phase_go_seen(go: Bool, +count: Nat, +take: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.phase_go(go, count, take, sand, coal, silicon, turn, parts, t, me, to, dir, w), now, y, j):
  match go:
    case False{}:
      h
    case True{}:
      phase_sent_seen(B.take3(take, sand, coal, silicon), Nat.sub(count, 2n), turn, parts, t, me, to, dir, w, now, y, j, np, h)

def out_go_seen(s: Maybe<&2, B.Sent>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)),
  g: Sent_seen(s, now, y, j)) -> Moved_seen(B.out_go(s, sand, coal, silicon, take, turn, buffer, count, w), now, y, j):
  match s:
    case None{}:
      h
    case Some{B.Sent{k, item, +v}}:
      g

def span_seen(to: Maybe<&2, B.Way>, phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool,
  +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(now, y, j, w))) ->
    Moved_seen(B.span(to, phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w), now, y, j):
  match to:
    case None{}:
      +o = {B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}} : B.Offer}
      out_go_seen(B.unload(parts, t, me, near, turn, o, w), sand, coal, silicon, take, turn, buffer, count, w, now, y, j, h, unload_seen(parts, t, me, near, turn, o, w, now, y, j, np, h))
    case Some{B.Way{+k, +d}}:
      match phase:
        case False{}:
          bridge_seen(B.room_take(Nat.is_lt(B.qlen(buffer), 14n), take, sand, coal, silicon), B.older(buffer, 74n), turn, parts, t, me, k, d, w, now, y, j, np, h)
        case True{}:
          +n = {Nat.add(count, M.ones(B.warm_of(t) && (powered && had))) : Nat}
          phase_go_seen(Nat.is_le(2n, n), n, take, sand, coal, silicon, turn, parts, t, me, k, d, w, now, y, j, np, h)

# ---- Unloaders ----

# What an unloader takes from is no belt and no bridge.
def less_seen(cell: Maybe<&2, B.Cell>, +item: M.Item, +v: B.Work, +from: Nat, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, v)),
  +ec: {cell == List.get(&2, B.Cell, B.cells_of(v), from) : Maybe<&2, B.Cell>}) -> M.Yes(seen(now, y, j, B.stored(B.less_one(cell, item), False{}, Some{from}, v))):
  match cell:
    case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
      match item:
        case M.Coal{}:
          dull_seen(v, now, y, from, B.Smelt{z0, z1, z2, z3, z4}, B.Smelt{Nat.sub(z0, 1n), z1, z2, z3, z4}, j, h, ec, e => e, {==}, {==})
        case M.Sand{}:
          dull_seen(v, now, y, from, B.Smelt{z0, z1, z2, z3, z4}, B.Smelt{z0, Nat.sub(z1, 1n), z2, z3, z4}, j, h, ec, e => e, {==}, {==})
        case M.Silicon{}:
          dull_seen(v, now, y, from, B.Smelt{z0, z1, z2, z3, z4}, B.Smelt{z0, z1, Nat.sub(z2, 1n), z3, z4}, j, h, ec, e => e, {==}, {==})
    case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
      dull_seen(v, now, y, from, B.Tray{z0, z1, z2, z3, z4, z5}, B.Tray{z0, Nat.sub(z1, 1n), Nat.is_lt(1n, z1), z3, z4, z5}, j, h, ec, e => e, {==}, {==})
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
  +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.moving(yes, to, dir, from, item, sorted, at, full, parts, t, me, w), now, y, j):
  match yes:
    case True{}:
      lifted_seen(B.give(parts, t, Some{to}, dir, B.plain(me), item, w), from, to, item, sorted, at, full, w, now, y, j, h, give_seen(parts, t, Some{to}, dir, B.plain(me), item, w, now, y, j, np, {==}, h))
    case False{}:
      h

def move_seen(to: Maybe<&2, B.Stat>, from: Maybe<&2, B.Stat>, +item: M.Item, +sorted: +List<B.Stat>, +at: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.move(to, from, item, sorted, at, full, parts, t, me, w), now, y, j):
  match to from:
    case Some{B.Stat{+tk, +td, tu, +tl, tg, tt}} Some{B.Stat{+fk, fd, fu, +fl, fg, +ft}}:
      moving_seen(Bool.not(Nat.is_eq(fl, tl)) || Bool.not(ft), tk, td, fk, item, sorted, at, full, parts, t, me, w, now, y, j, np, h)
    case None{} from:
      h
    case Some{B.Stat{a, b, c, d, e, f}} None{}:
      h

def act_seen(c: Maybe<&2, B.Chosen>, +at: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.act(c, at, full, last, ps, parts, t, me, w), now, y, j):
  match c:
    case None{}:
      h
    case Some{B.Chosen{+item, +ss}}:
      +sorted = B.sort(B.bump(ss), Nil{})
      move_seen(B.first_taker(sorted), B.last_giver(sorted), item, sorted, at, full, parts, t, me, w, now, y, j, np, h)

def lifting_seen(few: Bool, wait: Bool, +set: Maybe<&2, M.Item>, +timer: U32, +at: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.lifting(few, wait, set, timer, at, full, last, ps, parts, t, me, w), now, y, j):
  match few wait:
    case True{} wait:
      h
    case False{} True{}:
      h
    case False{} False{}:
      act_seen(B.choose(set, last, ps, parts, B.cells_of(w), me), at, full, last, ps, parts, t, me, w, now, y, j, np, h)

def lifter_seen(+set: Maybe<&2, M.Item>, +unit: U32, +full: U32, +timer: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.lifter(set, unit, full, timer, last, ps, parts, t, me, w), now, y, j):
  +at = {(timer + unit : U32) : U32}
  lifting_seen(Nat.is_lt(List.length(&2, B.Partner, ps), 2n), U32.is_lt(at, full), set, timer, at, full, last, ps, parts, t, me, w, now, y, j, np, h)

# ---- Plastanium conveyors ----

def tray_done_seen(done: Bool, +last: Maybe<&2, M.Item>, +left: Nat, +k: Nat, +v: B.Work, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +p: Nat, +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)),
  +g: M.Yes(seen(now, y, j, v)), more: @k2:Nat -> @v2:B.Work -> M.Yes(seen(now, y, j, v2)) -> Moved_seen(B.pour_out(p, last, left, k2, parts, t, i, near, v2), now, y, j)) ->
    Moved_seen(B.tray_done(done, k, v, k2 => v2 => B.pour_out(p, last, left, k2, parts, t, i, near, v2)), now, y, j):
  match done:
    case True{}:
      g
    case False{}:
      more(k, v, g)

def poured_seen(out: Maybe<&2, B.Sent>, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +w: B.Work, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +p: Nat, +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)),
  +h: M.Yes(seen(now, y, j, w)), +g: Sent_seen(out, now, y, j),
  more: @k2:Nat -> @v2:B.Work -> M.Yes(seen(now, y, j, v2)) -> Moved_seen(B.pour_out(p, last, Nat.sub(count, 1n), k2, parts, t, i, near, v2), now, y, j)) ->
    Moved_seen(B.poured(out, last, count, turn, w, k2 => v2 => B.pour_out(p, last, Nat.sub(count, 1n), k2, parts, t, i, near, v2)), now, y, j):
  match out:
    case None{}:
      h
    case Some{B.Sent{+k, item, +v}}:
      tray_done_seen(Nat.is_eq(count, 1n), last, Nat.sub(count, 1n), k, v, parts, t, i, near, p, now, y, j, np, g, more)

def pour_out_seen(fuel: Nat, +last: Maybe<&2, M.Item>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y))) ->
    @count:Nat -> @turn:Nat -> @w:B.Work -> M.Yes(seen(now, y, j, w)) -> Moved_seen(B.pour_out(fuel, last, count, turn, parts, t, i, near, w), now, y, j):
  match fuel:
    case 0n:
      count => turn => w => h => h
    case 1n++p:
      +count => +turn => +w => +h => poured_seen(B.unload(parts, t, i, near, turn, B.tray_offer(last), w), last, count, turn, w, parts, t, i, near, p, now, y, j, np, h,
        unload_seen(parts, t, i, near, turn, B.tray_offer(last), w, now, y, j, np, h), pour_out_seen(p, last, parts, t, i, near, now, y, j, np, Nat.sub(count, 1n)))

def tray_seen(full2: Bool, +d2: B.Dock, +f2: Maybe<&2, Nat>, +n2: +List<B.Way>, +k: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +w: B.Work, +l2: Maybe<&2, M.Item>, +c2: Nat, +cool2: Nat, +warm2: Nat, +t2: Nat,
  +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)), +ec: {Some{B.Tray{l2, c2, full2, cool2, warm2, t2}} == List.get(&2, B.Cell, B.cells_of(w), k) : Maybe<&2, B.Cell>}) ->
    Moved_seen(B.pass_to(Some{k}, Some{B.Stack{d2, f2, n2}}, Some{B.Tray{l2, c2, full2, cool2, warm2, t2}}, last, count, warm, turn, w), now, y, j):
  match full2:
    case True{}:
      h
    case False{}:
      dull_seen(w, now, y, k, B.Tray{l2, c2, False{}, cool2, warm2, t2}, B.Tray{last, Nat.add(c2, count), True{}, 16n, 0n, t2}, j, h, ec, e => e, {==}, {==})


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

def pass_on_seen(go: Bool, +front: Maybe<&2, Nat>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(now, y, j, w))) ->
    Moved_seen(B.pass_on(go, front, last, count, warm, turn, parts, w), now, y, j):
  match go:
    case False{}:
      h
    case True{}:
      pass_to_seen(front, B.part_at(parts, front), B.cell_at(B.cells_of(w), front), last, count, warm, turn, w, now, y, j, h, {==})

def hauling_seen(go: Bool, dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, M.Item>, +count: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work,
  +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(now, y, j, w))) -> Moved_seen(B.hauling(go, dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w), now, y, j):
  match go:
    case False{}:
      h
    case True{}:
      match dock:
        case B.Unloads{}:
          pour_out_seen(count, last, parts, t, i, near, now, y, j, np, count, turn, w, h)
        case B.Loads{}:
          pass_on_seen(Nat.is_lt(9n, count), front, last, count, warm, turn, parts, w, now, y, j, np, h)
        case B.Hauls{}:
          pass_on_seen(True{}, front, last, count, warm, turn, parts, w, now, y, j, np, h)

# ---- One update ----


def update_seen(part: Maybe<&2, B.Part>, c: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +q: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(q, y, j, w))) ->
    Moved_seen(B.update(part, c, parts, t, i, w), q, y, j):
  match part:
    case None{}:
      h
    case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
      match c:
        case B.Belt{+z0, +z1, +z2}:
          roll_seen(z0, z2, q0, B.limit(q4, q3, B.cells_of(w)), parts, t, B.Lane{i, q3, q2}, w, q, y, j, np, h)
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
          dump_seen(B.fire_of(t), parts, t, i, q3, B.cook(q0 && (B.warm_of(t) && Nat.is_lt(z2, 10n)), z0, z1, z2, z3, z4, q1, q2, parts, t, i, q3, w), q, y, j, np,
            cook_seen(q0 && (B.warm_of(t) && Nat.is_lt(z2, 10n)), z0, z1, z2, z3, z4, q1, q2, parts, t, i, q3, w, q, y, j, np, h))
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
          hub_seen(z0, z1, z2, z3, z4, z5, z6, parts, t, i, q0, w, q, y, j, np, h)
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
          cross_seen(z1, z2, z3, z4, parts, t, i, q0, w, q, y, j, np, h)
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
          span_seen(q2, q0, q1, q3, q4, z0, z1, z2, z3, z4, z5, z6, z7, parts, t, i, w, q, y, j, np, h)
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
          lifter_seen(q0, q1, q2, z0, z1, z2, parts, t, i, w, q, y, j, np, h)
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
          hauling_seen(z2 && Nat.is_eq(Nat.sub(z3, 1n), 0n), q0, q1, q2, z0, z1, z2, Nat.sub(z3, 1n), Nat.sub(z4, 1n), z5, parts, t, i, w, q, y, j, np, h)
        case B.Still{}:
          h
    case Some{B.Sink{}}:
      h
    case Some{B.Fixed{}}:
      h


# The new cell of block i is stored, and i is queued for the next tick unless it sleeps.
def requeue_placed(gone: Bool, +c: B.Cell, +i: Nat, v: B.Work, +now: Line, +y: Eye, +j: Nat, +ne: {Nat.is_eq(i, j) == False{} : Bool}, +h: M.Yes(placed(now, y, j, v))) ->
    M.Yes(placed(now, y, j, B.requeue(gone, c, i, v))):
  match gone v:
    case True{} B.Work{+cells, +done, +todo, sold, wrong, lost}:
      +a = List.get(&2, B.Cell, cells, j)
      %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, List.set(&2, B.Cell, cells, i, c), j), a, get_other(cells, i, c, j, ne)) :
        M.Yes(eye(y, _) && lined(now, B.asleep(_), tally(done, j), tally(M.swap(todo), j)))
      %Equal.sym(Nat, tally(M.swap(todo), j), tally(todo, j), tally_swap(todo, j)) : M.Yes(eye(y, a) && lined(now, B.asleep(a), tally(done, j), _))
      h
    case False{} B.Work{+cells, +done, +todo, sold, wrong, lost}:
      +a = List.get(&2, B.Cell, cells, j)
      %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, List.set(&2, B.Cell, cells, i, c), j), a, get_other(cells, i, c, j, ne)) :
        M.Yes(eye(y, _) && lined(now, B.asleep(_), tally(i <> done, j), tally(todo, j)))
      %Equal.sym(Nat, tally(i <> done, j), tally(done, j), tally_other(i, done, j, ne)) : M.Yes(eye(y, a) && lined(now, B.asleep(a), _, tally(todo, j)))
      h

def requeue_seen(+gone: Bool, +c: B.Cell, +i: Nat, +v: B.Work, now: Mode, +y: Eye, +j: Nat, +ne: {Nat.is_eq(i, j) == False{} : Bool}, +h: M.Yes(seen(now, y, j, v))) ->
    M.Yes(seen(now, y, j, B.requeue(gone, c, i, v))):
  match now:
    case Fault{}:
      W.requeue_broken(gone, c, i, v, h)
    case Sits{+now}:
      requeue_placed(gone, c, i, v, now, y, j, ne, h)

def settle_seen(r: B.Moved, +i: Nat, +now: Mode, +y: Eye, +j: Nat, +ne: {Nat.is_eq(i, j) == False{} : Bool}, h: Moved_seen(r, now, y, j)) -> M.Yes(seen(now, y, j, B.settle(i, r))):
  match r:
    case B.Moved{+c, +v}:
      requeue_seen(B.cell_asleep(c), c, i, v, now, y, j, ne, h)

def unlisted_seen(w: B.Work, +i: Nat, now: Mode, +y: Eye, +j: Nat, +part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +ne: {Nat.is_eq(i, j) == False{} : Bool}, +h: M.Yes(seen(now, y, j, w))) ->
    M.Yes(seen(now, y, j, B.visit(None{}, part, parts, t, i, w))):
  match w now:
    case B.Work{cells, done, todo, sold, wrong, lost} Fault{}:
      {==}
    case B.Work{+cells, +done, +todo, sold, wrong, lost} Sits{+now}:
      +a = List.get(&2, B.Cell, cells, j)
      %Equal.sym(Nat, tally(i <> done, j), tally(done, j), tally_other(i, done, j, ne)) : M.Yes(eye(y, a) && lined(now, B.asleep(a), _, tally(todo, j)))
      h

# What is seen in block j is still there after the update of any other block i, and j keeps its place.
# Nor does any update undo a fault.
def visit_seen(cell: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)),
  +ne: {Nat.is_eq(i, j) == False{} : Bool}, +h: M.Yes(seen(now, y, j, w))) -> M.Yes(seen(now, y, j, B.visit(cell, part, parts, t, i, w))):
  match cell:
    case None{}:
      unlisted_seen(w, i, now, y, j, part, parts, t, ne, h)
    case Some{+c}:
      settle_seen(B.update(part, c, parts, t, i, w), i, now, y, j, ne, update_seen(part, c, parts, t, i, w, now, y, j, np, h))

# ---- Feeding ----

def Filled_seen(f: B.Fill, +now: Mode, +y: Eye, +j: Nat) -> Data:
  match f:
    case B.Fill{level, count, +w}:
      M.Yes(seen(now, y, j, w))

def fed_seen(got: Maybe<&2, B.Work>, +level: Nat, +unit: Nat, +count: Nat, +w: B.Work, +now: Mode, +y: Eye, +j: Nat, +h: M.Yes(seen(now, y, j, w)), g: Maybe_seen(got, now, y, j)) -> Filled_seen(B.fed(got, level, unit, count, w), now, y, j):
  match got:
    case None{}:
      h
    case Some{+v}:
      g

def fill_seen(n: Nat, f: B.Fill, +parts: +List<B.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item, +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: Filled_seen(f, now, y, j)) ->
    Filled_seen(B.fill.go(n, parts, t, entry, dir, back, unit, item, f), now, y, j):
  match n:
    case 0n:
      h
    case 1n++p:
      match f:
        case B.Fill{+level, +count, +w}:
          +got = B.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w)
          fill_seen(p, B.fed(got, level, unit, count, w), parts, t, entry, dir, back, unit, item, now, y, j, np,
            fed_seen(got, level, unit, count, w, now, y, j, h, ripe_seen(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w, now, y, j, np, {==}, h)))

def capped_seen(f: B.Fill, +unit: Nat, +now: Mode, +y: Eye, +j: Nat, h: Filled_seen(f, now, y, j)) -> Filled_seen(B.capped(unit, f), now, y, j):
  match f:
    case B.Fill{level, count, w}:
      h

def absorb_seen(f: B.Fill, acc: B.Pour, item: M.Item, +now: Mode, +y: Eye, +j: Nat, h: Filled_seen(f, now, y, j)) -> M.Yes(seen(now, y, j, B.work_of(B.absorb(f, acc, item)))):
  match f acc item:
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Coal{}:
      h
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Sand{}:
      h
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Silicon{}:
      h

def pour_seen(fs: +List<B.Feed>, +parts: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour, +now: Mode, +y: Eye, +j: Nat, +np: M.Yes(clear(parts, y)), +h: M.Yes(seen(now, y, j, B.work_of(acc)))) ->
    M.Yes(seen(now, y, j, B.work_of(B.pour(fs, parts, t, levels, acc)))):
  match fs:
    case Nil{}:
      h
    case Con{B.Feed{+entry, +dir, +back, +item, +rate}, +rest}:
      +f = {B.Feed{entry, dir, back, item, rate} : B.Feed}
      +w = B.work_of(acc)
      +begin = {B.Fill{Nat.add(Rate.num(rate), P.head0(levels)), 0n, w} : B.Fill}
      pour_seen(rest, parts, t, P.tail0(levels), B.absorb(B.fill(f, parts, t, P.head0(levels), w), acc, item), now, y, j, np,
        absorb_seen(B.fill(f, parts, t, P.head0(levels), w), acc, item, now, y, j,
          capped_seen(B.fill.go(6n, parts, t, entry, dir, back, Rate.den(rate), item, begin), Rate.den(rate), now, y, j,
            fill_seen(6n, begin, parts, t, entry, dir, back, Rate.den(rate), item, now, y, j, np, h))))

