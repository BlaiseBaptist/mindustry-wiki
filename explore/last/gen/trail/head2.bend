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

def held_some(h: Maybe<&2, M.Item>) -> Bool:
  match h:
    case Some{i}:
      True{}
    case None{}:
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

def not_is(b: Bool, no: M.Yes(b) -> Empty) -> M.Yes(Bool.not(b)):
  match b:
    case True{}:
      Empty.absurd(M.Yes(False{}), no({==}))
    case False{}:
      {==}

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
